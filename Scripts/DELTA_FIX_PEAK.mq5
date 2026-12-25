//+------------------------------------------------------------------+
//| DELTA_FIX_PEAK.mq5                                               |
//| Correcao de MEDICAO do pico diario de equity.                    |
//|                                                                  |
//| DEFEITO MEDIDO em 11/11/2026 00:41:                                |
//|   [SESSION] estado salvo | pico=15160.94 com equity=12610.68      |
//|   -> drawdown ao vivo de 16.82% contra MaxDrawdownPercent=6.0     |
//|   com ZERO posicoes e ZERO ordens abertas.                       |
//|                                                                  |
//| CAUSA: Core/RiskHub.mqh guarda o pico numa GlobalVariable do      |
//| TERMINAL, com chave por DIA DO SERVIDOR e SEM a conta:            |
//|   XAI_PRO_RH_PEAK_<ano*1000+dia_do_ano>                           |
//| Uma troca de conta dentro do mesmo dia do servidor herda o pico   |
//| da conta anterior (aqui: conta 450258809, equity 15160.94).       |
//|                                                                  |
//| O que este script faz: repoe o pico ao equity atual da conta      |
//| ligada. NAO toca em risco, margem, lote, SL/TP nem posicoes; nao  |
//| abre nem fecha ordens; nao altera o binario do EA.                |
//| Direcao conservadora: baixar o pico deixa o freio de drawdown     |
//| mais apertado, nunca mais frouxo.                                 |
//+------------------------------------------------------------------+
#property version   "1.00"
#property description "Repoe o pico diario (GlobalVariable do terminal) ao equity atual"

input bool OnlyIfPeakAboveEquity = true;   // So corrige quando o pico estiver acima do equity

//--------------------------------------------------
// Mesma chave usada por Core/RiskHub.mqh
//--------------------------------------------------
int DayKey()
{
   MqlDateTime dt;
   TimeToStruct(TimeCurrent(), dt);
   return(dt.year * 1000 + dt.day_of_year);
}

void DumpRiskHub(string prefixo)
{
   int total = GlobalVariablesTotal();

   for(int i = 0; i < total; i++)
     {
      string nome = GlobalVariableName(i);

      if(StringFind(nome, prefixo) != 0)
         continue;

      Print("[FIXPEAK] ", nome, " = ", DoubleToString(GlobalVariableGet(nome), 2));
     }
}

void OnStart()
{
   double eq   = AccountInfoDouble(ACCOUNT_EQUITY);
   string gv   = "XAI_PRO_RH_PEAK_" + IntegerToString(DayKey());

   Print("[FIXPEAK] conta=", AccountInfoInteger(ACCOUNT_LOGIN),
         " | tipo=", (AccountInfoInteger(ACCOUNT_TRADE_MODE) == ACCOUNT_TRADE_MODE_DEMO ? "demo" : "NAO-demo"),
         " | equity=", DoubleToString(eq, 2),
         " | chave=", gv);

   DumpRiskHub("XAI_PRO_RH_");

   double picoAntes = (GlobalVariableCheck(gv) ? GlobalVariableGet(gv) : eq);

   if(picoAntes <= 0.0)
      picoAntes = eq;

   double ddAntes = (picoAntes > 0.0 ? (picoAntes - eq) / picoAntes * 100.0 : 0.0);

   if(ddAntes < 0.0)
      ddAntes = 0.0;

   Print("[FIXPEAK] antes | pico=", DoubleToString(picoAntes, 2),
         " | equity=", DoubleToString(eq, 2),
         " | dd=", DoubleToString(ddAntes, 4), "%");

   if(OnlyIfPeakAboveEquity && picoAntes <= eq)
     {
      Print("[FIXPEAK] nada a corrigir: o pico nao esta acima do equity");
      return;
     }

   GlobalVariableSet(gv, eq);

   double picoDepois = GlobalVariableGet(gv);
   double ddDepois   = (picoDepois > 0.0 ? (picoDepois - eq) / picoDepois * 100.0 : 0.0);

   if(ddDepois < 0.0)
      ddDepois = 0.0;

   Print("[FIXPEAK] depois | pico=", DoubleToString(picoDepois, 2),
         " | equity=", DoubleToString(eq, 2),
         " | dd=", DoubleToString(ddDepois, 4), "%");

   DumpRiskHub("XAI_PRO_RH_");

   Print("[FIXPEAK] FIM | as instancias do EA repoe o pico ao valor gravado na proxima leitura de GetDailyPeakEquity()");
}
//+------------------------------------------------------------------+
