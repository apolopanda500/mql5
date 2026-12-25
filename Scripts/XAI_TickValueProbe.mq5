//+------------------------------------------------------------------+
//| XAI_TickValueProbe.mq5                                           |
//| DIAGNOSTICO. SOMENTE LEITURA. Nao negocia, nao altera nada.      |
//|                                                                  |
//| Porque existe: Core/Config.mqh:1130 e :1191 calculam o valor de  |
//| um ponto como (tickValue / tickSize) * point e assumem que       |
//| SYMBOL_TRADE_TICK_VALUE ja vem na moeda da conta. Para o XAUUSD  |
//| deste broker essa assumcao falha por 10x:                        |
//|   ficha  -> tick_value=0.10  tick_size=0.01  contrato=100        |
//|   formula-> (0.10/0.01)*0.01 = 0.10 USD por ponto por lote        |
//|   verdade-> OrderCalcProfit(1.0 lote, 4000 -> 4000.01) = 1.00 USD |
//| Este script mede, no proprio terminal, TODOS os candidatos a     |
//| fonte de verdade, para o build seguinte escolher com numero e    |
//| nao com suposicao.                                               |
//+------------------------------------------------------------------+
#property copyright "XAU_AI_PRO"
#property version   "1.00"
#property script_show_inputs
#property strict

input string InpSymbols = "XAUUSD,EURUSD,USDJPY,USDCHF,USDBRL,USDCLP"; // simbolos a medir
input double InpVolume   = 1.0;                                        // lote de referencia

//+------------------------------------------------------------------+
void OnStart()
{
   string syms[];
   int n = StringSplit(InpSymbols, ',', syms);

   Print("=== XAI_TickValueProbe INICIO === lote de referencia=", DoubleToString(InpVolume, 2));

   for(int i = 0; i < n; i++)
   {
      string s = syms[i];
      StringTrimLeft(s);
      StringTrimRight(s);
      if(StringLen(s) == 0)
         continue;

      bool sel = SymbolSelect(s, true);
      if(!sel)
      {
         PrintFormat("[TVP] %s | NAO DISPONIVEL no Market Watch", s);
         continue;
      }

      double point    = SymbolInfoDouble(s, SYMBOL_POINT);
      double tickSize = SymbolInfoDouble(s, SYMBOL_TRADE_TICK_SIZE);
      double tickVal  = SymbolInfoDouble(s, SYMBOL_TRADE_TICK_VALUE);
      double tvProfit = SymbolInfoDouble(s, SYMBOL_TRADE_TICK_VALUE_PROFIT);
      double tvLoss   = SymbolInfoDouble(s, SYMBOL_TRADE_TICK_VALUE_LOSS);
      double contrato = SymbolInfoDouble(s, SYMBOL_TRADE_CONTRACT_SIZE);
      double bid      = SymbolInfoDouble(s, SYMBOL_BID);

      // Formula que o EA usa hoje (Config.mqh:1130 e :1191).
      double atual = (tickVal > 0.0 && tickSize > 0.0) ? (tickVal / tickSize) * point : 0.0;

      // Verdade do motor de lucro do proprio terminal: 1 ponto de distancia.
      double lucro = 0.0;
      bool ok = false;
      if(bid > 0.0 && point > 0.0)
         ok = OrderCalcProfit(ORDER_TYPE_BUY, s, InpVolume, bid, bid + point, lucro);

      double fator = (ok && lucro != 0.0) ? (atual / lucro) : 0.0;

      PrintFormat("[TVP] %s | point=%.8f tickSize=%.8f contrato=%.2f | tickValue=%.8f tvProfit=%.8f tvLoss=%.8f | bid=%.5f",
                  s, point, tickSize, contrato, tickVal, tvProfit, tvLoss, bid);
      PrintFormat("[TVP] %s | EA_HOJE=%.8f  VERDADE_OrderCalcProfit=%.8f  ok=%d  FATOR=%.4f  (1.0=FY ok, 10.0=defeito 10x)",
                  s, atual, lucro, (int)ok, fator);
   }

   Print("=== XAI_TickValueProbe FIM ===");
}
//+------------------------------------------------------------------+