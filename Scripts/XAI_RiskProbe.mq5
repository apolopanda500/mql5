//+------------------------------------------------------------------+
//| XAI_RiskProbe.mq5 - prova de aceitacao do fix do valor por ponto  |
//|                                                                  |
//| Objetivo: medir, com o CODIGO DO EA (Config.mqh), se o risco em   |
//| dinheiro de uma ordem deixa de ser 10x menor no XAUUSD.           |
//|                                                                  |
//| Criterio de aceitacao (medido, nao aritmetica):                   |
//|   ValorPorPontoUSD(XAUUSD)          == 1.00  (+-2%)               |
//|   RiscoEmDinheiroDaOrdem(XAU,0.26,300) == 78.00 (+-2%)            |
//|   |OrderCalcProfit(0.26, 4000->3997)| == 78.00 (+-2%)             |
//|   e os dois tem de ser IGUAIS entre si.                           |
//| Nos 5 pares Forex o valor por ponto tem de continuar correto.     |
//|                                                                  |
//| Nao abre, altera nem fecha ordens. So le e calcula.               |
//+------------------------------------------------------------------+
#property version   "1.00"
#property description "Prova medida do valor por ponto e do risco em dinheiro (Config.mqh)"

#include "../Experts/XAU_AI_PRO/Indicators/ATR.mqh"

//--- ATR.mqh e so a INTERFACE; a implementacao vive em VolatilityFilter.mqh,
//--- que arrasta os handles e os buffers do filtro. Para medir o valor por
//--- ponto e o risco em dinheiro o ATR nao entra na conta, portanto aqui os
//--- corpos ficam neutros: satisfazem o linker sem tocar no que e medido.
double GetATR()               { return(0.0); }
double GetATR(string symbol)  { return(0.0); }
double GetATRPoints()         { return(0.0); }

#include "../Experts/XAU_AI_PRO/Core/Config.mqh"

//+------------------------------------------------------------------+
//| Valor por ponto medido pelo OrderCalcProfit, independente do EA   |
//+------------------------------------------------------------------+
double VerdadePorPonto(const string simbolo)
{
   double point = SymbolInfoDouble(simbolo, SYMBOL_POINT);
   if(point <= 0.0) return(0.0);

   double preco = SymbolInfoDouble(simbolo, SYMBOL_BID);
   if(preco <= 0.0) preco = SymbolInfoDouble(simbolo, SYMBOL_ASK);
   if(preco <= 0.0) return(0.0);

   double lucro = 0.0;
   if(!OrderCalcProfit(ORDER_TYPE_BUY, simbolo, 1.0, preco, preco + point, lucro))
      return(0.0);

   return(MathAbs(lucro));
}

//+------------------------------------------------------------------+
//| Formula antiga (defeituosa): (tick_value / tick_size) * point     |
//+------------------------------------------------------------------+
double FormulaAntiga(const string simbolo)
{
   double tickValue = SymbolInfoDouble(simbolo, SYMBOL_TRADE_TICK_VALUE);
   double tickSize  = SymbolInfoDouble(simbolo, SYMBOL_TRADE_TICK_SIZE);
   double point     = SymbolInfoDouble(simbolo, SYMBOL_POINT);

   if(tickSize <= 0.0 || point <= 0.0) return(0.0);
   return((tickValue / tickSize) * point);
}

//+------------------------------------------------------------------+
//| Compara duas medidas e devolve APROVADO/REPROVADO                  |
//+------------------------------------------------------------------+
string Julgar(const string rotulo, const double medido, const double esperado, const double toleranciaPct)
{
   double erroPct = (esperado != 0.0) ? MathAbs(medido - esperado) / MathAbs(esperado) * 100.0 : 0.0;
   string veredito = (erroPct <= toleranciaPct) ? "APROVADO" : "REPROVADO";

   PrintFormat("%-46s medido=%.8f esperado=%.8f erro=%.3f%% -> %s",
               rotulo, medido, esperado, erroPct, veredito);

   return(veredito);
}

//+------------------------------------------------------------------+
//| Prova de um simbolo: EA vs verdade do servidor                    |
//+------------------------------------------------------------------+
bool ProvarSimbolo(const string simbolo, const bool exigirUmPonto)
{
   if(!SymbolSelect(simbolo, true))
   {
      PrintFormat("[PROBE] %s | FORA DO MARKET WATCH - nao medido", simbolo);
      return(false);
   }

   double eaHoje    = ValorPorPontoUSD(simbolo);
   double verdade   = VerdadePorPonto(simbolo);
   double antiga    = FormulaAntiga(simbolo);

   PrintFormat("[PROBE] %-8s | EA_HOJE=%.8f | VERDADE=%.8f | FORMULA_ANTIGA=%.8f | tick_value=%.8f tick_size=%.8f contract=%.2f",
               simbolo, eaHoje, verdade, antiga,
               SymbolInfoDouble(simbolo, SYMBOL_TRADE_TICK_VALUE),
               SymbolInfoDouble(simbolo, SYMBOL_TRADE_TICK_SIZE),
               SymbolInfoDouble(simbolo, SYMBOL_TRADE_CONTRACT_SIZE));

   bool ok = (verdade > 0.0) && (MathAbs(eaHoje - verdade) / verdade <= 0.02);

   if(exigirUmPonto)
   {
      string v1 = Julgar(simbolo + " EA == verdade (1 ponto)", eaHoje, verdade, 2.0);
      string v2 = Julgar(simbolo + " valor por ponto == 1.00", eaHoje, 1.0, 2.0);
      ok = (v1 == "APROVADO") && (v2 == "APROVADO");
   }

   return(ok);
}

//+------------------------------------------------------------------+
//| Prova do risco em dinheiro de uma ordem concreta                  |
//+------------------------------------------------------------------+
bool ProvarRiscoDaOrdem(const string simbolo, const double volume, const double pontos)
{
   double riscoEA = RiscoEmDinheiroDaOrdem(simbolo, volume, pontos);

   double point = SymbolInfoDouble(simbolo, SYMBOL_POINT);
   double bid   = SymbolInfoDouble(simbolo, SYMBOL_BID);
   if(point <= 0.0 || bid <= 0.0)
   {
      PrintFormat("[PROBE] %s | sem preco/point - risco nao medido", simbolo);
      return(false);
   }

   // Perda real do servidor para o MESMO volume e a MESMA distancia.
   double lucro = 0.0;
   if(!OrderCalcProfit(ORDER_TYPE_BUY, simbolo, volume, bid, bid - pontos * point, lucro))
   {
      PrintFormat("[PROBE] %s | OrderCalcProfit falhou - risco nao medido", simbolo);
      return(false);
   }

   double perdaServidor = MathAbs(lucro);

   PrintFormat("[PROBE] %-8s | vol=%.2f pts=%.0f | risco_EA=%.2f | perda_servidor=%.2f | diferenca=%.2f",
               simbolo, volume, pontos, riscoEA, perdaServidor, MathAbs(riscoEA - perdaServidor));

   string v = Julgar(simbolo + " risco_EA == perda_servidor", riscoEA, perdaServidor, 2.0);
   return(v == "APROVADO");
}

//+------------------------------------------------------------------+
void OnStart()
{
   PrintFormat("===== XAI_RiskProbe | %s =====", TimeToString(TimeLocal(), TIME_DATE|TIME_SECONDS));
   PrintFormat("[PROBE] conta=%I64d saldo=%.2f moeda=%s",
               AccountInfoInteger(ACCOUNT_LOGIN),
               AccountInfoDouble(ACCOUNT_BALANCE),
               AccountInfoString(ACCOUNT_CURRENCY));

   //--- 1) valor por ponto: o XAUUSD tem de valer 1.00, os pares tem de continuar certos
   bool okXau = ProvarSimbolo("XAUUSD", true);

   string pares[] = {"EURUSD", "USDJPY", "USDCHF", "USDBRL", "USDCLP"};
   int aprovados = 0;
   for(int i = 0; i < ArraySize(pares); i++)
      if(ProvarSimbolo(pares[i], false)) aprovados++;

   //--- 2) risco em dinheiro da ordem concreta (0.26 lotes x 300 pontos)
   bool okRisco = ProvarRiscoDaOrdem("XAUUSD", 0.26, 300.0);

   //--- 3) regua do risco por trade em vigor
   double riscoTrade = RiscoPorTradeUsd();
   double saldo      = AccountInfoDouble(ACCOUNT_BALANCE);
   double pct        = (saldo > 0.0) ? riscoTrade / saldo * 100.0 : 0.0;

   PrintFormat("[PROBE] RiscoPorTradeUsd()=%.2f USD | saldo=%.2f | %.3f%% do saldo | teto absoluto (MaxRiskPerTradeUsd)=%.2f",
               riscoTrade, saldo, pct, MaxRiskPerTradeUsd);
   PrintFormat("[PROBE] inputs em vigor | RiskPercent=%.2f | RiskPerTradePercent=%.2f | MaxTotalRiskPercent=%.2f | MaxTotalRiskOpenUsd=%.2f | MinAIConfidence=%.1f | MaxRiskPerTradePercentCap=%.2f",
               RiskPercent, RiskPerTradePercent, MaxTotalRiskPercent, MaxTotalRiskOpenUsd,
               MinAIConfidence, MaxRiskPerTradePercentCap);

   //--- 4) veredito
   bool ok = okXau && okRisco && (aprovados == ArraySize(pares));

   PrintFormat("===== VEREDITO: %s | XAUUSD=%s | risco da ordem=%s | pares=%d/%d =====",
               (ok ? "APROVADO" : "REPROVADO"),
               (okXau ? "APROVADO" : "REPROVADO"),
               (okRisco ? "APROVADO" : "REPROVADO"),
               aprovados, ArraySize(pares));
}
//+------------------------------------------------------------------+
