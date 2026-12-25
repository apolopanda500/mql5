//+------------------------------------------------------------------+
//| XAI_SeriesProbe.mq5                                              |
//| SONDA DE LEITURA. Nao negociа, nao abre ordem, nao altera nada.   |
//| Mede, por simbolo: bid, fechos de H1 e M5 (CopyClose) e a EMA 9   |
//| de H1 (handle iMA). Serve para separar duas causas possiveis da   |
//| linha [SIGNAL] SEM LEITURA: serie do terminal errada ou cache de  |
//| handles do EA.                                                   |
//+------------------------------------------------------------------+
#property script_show_inputs
#property version   "1.00"

input string Symbols = "USDBRL,USDCOP,USDCNH,USDSGD,XAUUSD";

void ProbeTf(const string s, const ENUM_TIMEFRAMES tf)
{
   double cl[];
   ArraySetAsSeries(cl, false);
   ResetLastError();
   int c = CopyClose(s, tf, 0, 5, cl);
   int e = GetLastError();
   int dg = (int)SymbolInfoInteger(s, SYMBOL_DIGITS);
   string txt = "";
   for(int i = 0; i < c; i++)
      txt += DoubleToString(cl[i], dg) + " ";
   PrintFormat("[PROBE] %s | %s | copiadas=%d erro=%d | fechos=%s | bars=%d",
               s, EnumToString(tf), c, e, txt, Bars(s, tf));
}

void ProbeEma(const string s, const ENUM_TIMEFRAMES tf)
{
   int h = iMA(s, tf, 9, 0, MODE_EMA, PRICE_CLOSE);
   double v[];
   ArraySetAsSeries(v, true);
   ResetLastError();
   int c = -1;
   if(h != INVALID_HANDLE)
      c = CopyBuffer(h, 0, 0, 3, v);
   int e = GetLastError();
   int dg = (int)SymbolInfoInteger(s, SYMBOL_DIGITS);
   PrintFormat("[PROBE] %s | iMA %s 9 | handle=%d copiadas=%d v0=%s v1=%s erro=%d",
               s, EnumToString(tf), h, c,
               (c > 0 ? DoubleToString(v[0], dg) : "n/d"),
               (c > 1 ? DoubleToString(v[1], dg) : "n/d"), e);
   if(h != INVALID_HANDLE)
      IndicatorRelease(h);
}

void OnStart()
{
   string lista[];
   int n = StringSplit(Symbols, ',', lista);
   PrintFormat("[PROBE] INICIO | grafico=%s %s | símbolos pedidos=%d",
               _Symbol, EnumToString((ENUM_TIMEFRAMES)Period()), n);

   for(int i = 0; i < n; i++)
   {
      string s = lista[i];
      StringTrimLeft(s);
      StringTrimRight(s);
      if(s == "")
         continue;

      double bid = SymbolInfoDouble(s, SYMBOL_BID);
      PrintFormat("[PROBE] %s | bid=%s | digits=%d | selected=%d",
                  s, DoubleToString(bid, 5), (int)SymbolInfoInteger(s, SYMBOL_DIGITS),
                  (int)SymbolInfoInteger(s, SYMBOL_SELECT));

      ProbeTf(s, PERIOD_H1);
      ProbeTf(s, PERIOD_M5);
      ProbeEma(s, PERIOD_H1);
   }

   PrintFormat("[PROBE] FIM");
}
//+------------------------------------------------------------------+
