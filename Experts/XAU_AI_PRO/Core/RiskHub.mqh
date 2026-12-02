// XAU_AI_PRO v1.3.0 - RISK HUB (Etapa 3: hierarquia unica de risco)
#ifndef RISKHUB_MQH
#define RISKHUB_MQH

#include "../Core/Config.mqh"

//==================================================
// RISK HUB
// Fonte UNICA das metricas de risco diario.
// Persistencia via GlobalVariable do terminal:
// sobrevive a reinicializacoes do EA (quedas de
// rede nao zeram mais os limites diarios).
//
// Regra da Etapa 3: modulos inferiores CONSUMEM
// estas metricas; nenhum recalcula drawdown ou
// mantem contador proprio.
//==================================================

//--------------------------------------------------
// CHAVE DO DIA (ano*1000 + dia_do_ano)
//--------------------------------------------------

int RiskHubDayKey()
{
   MqlDateTime dt;
   TimeToStruct(TimeCurrent(), dt);
   return(dt.year * 1000 + dt.day_of_year);
}

string RiskHubGVPrefix()
{
   bool rhTester=(MQLInfoInteger(MQL_TESTER)!=0);
   return "XAI_PRO_" + (rhTester ? "T_" : "") + "RH_";
}

// v1.2.216 (23/11/2026): CHAVE COM LOGIN.
// Antes era XAI_PRO_RH_<suffix>_<dia>, sem login: o PEAK/TRADES de uma conta
// contaminava a conta seguinte no mesmo terminal (DD 99.92% -> factor 0.25).
string RiskHubGV(string suffix)
{
   bool rhTester=(MQLInfoInteger(MQL_TESTER)!=0);
   return RiskHubGVPrefix() + IntegerToString((int)AccountInfoInteger(ACCOUNT_LOGIN)) + "_" + suffix + "_" + IntegerToString(RiskHubDayKey());
}

//--------------------------------------------------
// GET/SET GENERICOS
//--------------------------------------------------

double RiskHubGet(string suffix, double def)
{
   string gv = RiskHubGV(suffix);
   if(GlobalVariableCheck(gv))
      return GlobalVariableGet(gv);
   return def;
}

void RiskHubSet(string suffix, double value)
{
   GlobalVariableSet(RiskHubGV(suffix), value);
}

//--------------------------------------------------
// LIMPEZA DE DIAS ANTIGOS (1x por hora)
//--------------------------------------------------

void RiskHubCleanupOldDays()
{
   static datetime lastClean = 0;
   datetime now = TimeCurrent();

   if(lastClean > 0 && now - lastClean < 3600)
      return;

   lastClean = now;

   // v1.2.253 (30/11/2026) - P1.3600: as chaves de dedup de deal nasciam e
   // nunca morriam: uma por deal, para sempre. Sem retencao o armazem de
   // GlobalVariables cresce sem limite e cada GlobalVariablesTotal() (esta
   // limpeza, o MarkTradedBar, o RiskHub) percorre cada vez mais chaves.
   // 7 dias e folgado: um deal ja tratado nao volta a chegar em TRANS_ADD
   // uma semana depois, e o que uma recarga precisa de recordar e o dia.
   for(int dchave = GlobalVariablesTotal() - 1; dchave >= 0; dchave--)
     {
      string dnome = GlobalVariableName(dchave);

      if(StringFind(dnome, "XAI_PRO_DEAL_") != 0 &&
         StringFind(dnome, "XAI_PRO_MDEAL_") != 0)
         continue;

      datetime dcarimbo = GlobalVariableTime(dnome);

      if(dcarimbo > 0 && (now - dcarimbo) > (7 * 86400))
         GlobalVariableDel(dnome);
     }

   string name;

   for(int i = GlobalVariablesTotal()-1; i >= 0; i--)
   {
      name = GlobalVariableName(i);

      string rhPrefix="XAI_PRO_RH_";

      if(MQLInfoInteger(MQL_TESTER)!=0)
         rhPrefix="XAI_PRO_T_RH_";

      // v1.2.216: chaves sem login (formato antigo) ou de outra conta sao apagadas.
      bool chaveDeOutraConta = (StringFind(name, rhPrefix + IntegerToString((int)AccountInfoInteger(ACCOUNT_LOGIN)) + "_") != 0);

      if(chaveDeOutraConta)
         GlobalVariableDel(name);

      if(chaveDeOutraConta || StringFind(name, rhPrefix) != 0)
         continue;

      string parts[];

      if(StringSplit(name, '_', parts) >= 4)
      {
         int key = (int)StringToInteger(parts[ArraySize(parts)-1]);

         if(key != RiskHubDayKey())
            GlobalVariableDel(name);
      }
   }
}

//--------------------------------------------------
// PEAK EQUITY DIARIO (persistente)
//--------------------------------------------------

double GetDailyPeakEquity()
{
   RiskHubCleanupOldDays();

   double eq   = AccountInfoDouble(ACCOUNT_EQUITY);
   double peak = RiskHubGet("PEAK", eq);

   if(eq > peak)
   {
      peak = eq;
      RiskHubSet("PEAK", peak);
   }

   return peak;
}

//--------------------------------------------------
// DRAWDOWN PERCENTUAL UNICO (vs peak diario)
// TODOS os modulos consomem esta funcao.
//--------------------------------------------------

double GetDrawdownPercent()
{
   double peak = GetDailyPeakEquity();

   if(peak <= 0.0)
      return 0.0;

   double eq = AccountInfoDouble(ACCOUNT_EQUITY);
   double dd = (peak - eq) / peak * 100.0;

   return MathMax(dd, 0.0);
}

//--------------------------------------------------
// TRADES DO DIA (persistente)
//--------------------------------------------------

int GetDailyTradesCount()
{
   return (int)RiskHubGet("TRADES", 0);
}

// Conta entradas efetivamente executadas no historico do terminal.
// O contador persistente continua sendo usado para cobrir novas ordens
// antes de o historico ficar imediatamente disponivel.
int GetDailyHistoryTradesCount()
{
   MqlDateTime dt;
   TimeToStruct(TimeCurrent(), dt);
   dt.hour = 0;
   dt.min  = 0;
   dt.sec  = 0;

   datetime dayStart = StructToTime(dt);
   datetime now      = TimeCurrent();

   if(now < dayStart || !HistorySelect(dayStart, now))
      return 0;

   int count = 0;
   int total = HistoryDealsTotal();

   for(int i = 0; i < total; i++)
   {
      ulong deal = HistoryDealGetTicket(i);
      if(deal == 0)
         continue;

      if((long)HistoryDealGetInteger(deal, DEAL_MAGIC) != MagicNumber)
         continue;

      long entry = HistoryDealGetInteger(deal, DEAL_ENTRY);
      if(entry == DEAL_ENTRY_IN || entry == DEAL_ENTRY_INOUT)
         count++;
   }

   return count;
}

int GetEffectiveDailyTradesCount()
{
   return MathMax(GetDailyTradesCount(), GetDailyHistoryTradesCount());
}

void IncrementDailyTrades()
{
   RiskHubSet("TRADES", GetDailyTradesCount() + 1);
}

//--------------------------------------------------
// DETECCAO DE NOVO DIA
//--------------------------------------------------

bool RiskHubNewDay()
{
   bool isNew = !GlobalVariableCheck(RiskHubGV("TRADES"));

   if(isNew)
      RiskHubSet("TRADES", 0);

   if(!GlobalVariableCheck(RiskHubGV("PEAK")))
      RiskHubSet("PEAK", AccountInfoDouble(ACCOUNT_EQUITY));

   return isNew;
}

#endif // RISKHUB_MQH
