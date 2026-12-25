//+------------------------------------------------------------------+
//| XAI_MtfGateProbe.mq5 - SONDA DE MEDICAO do portao MTF             |
//|                                                                  |
//| Nao negocia, nao altera ficheiros, nao toca no EA.               |
//| Replica o que Filters/MultiTimeframeFilter.mqh faz:               |
//|   iMA(symbol, ConfirmTF1, MTF_FastEMA, 0, MODE_EMA, PRICE_CLOSE)  |
//|   iMA(symbol, ConfirmTF1, MTF_SlowEMA, 0, MODE_EMA, PRICE_CLOSE)  |
//| e diz, com numero, se o "[VALIDATION] BLOCK | MTF" e               |
//|   (A) DESENHO  -> fast >= slow (M15 contra o sinal),              |
//|   (B) DEFEITO  -> handles sem leitura (BarsCalculated/CopyBuffer).  |
//+------------------------------------------------------------------+
#property script_show_inputs
#property version   "1.00"

input string          ProbeSymbols = "XAUUSD,EURUSD";
input ENUM_TIMEFRAMES ProbeTF      = PERIOD_M15;   // = ConfirmTF1 do EA
input int             FastEMA      = 20;           // = MTF_FastEMA
input int             SlowEMA      = 50;           // = MTF_SlowEMA
input int             ReadyTries   = 40;           // = MTF_READY_TRIES
input int             ReadySleep   = 5;            // = MTF_READY_SLEEP

//+------------------------------------------------------------------+
void MedirSimbolo(const string s)
  {
   if(!SymbolSelect(s, true))
     {
      Print("[MTFGATE] ", s, " | SYMBOL SELECT FALHOU");
      return;
     }

   int hf = iMA(s, ProbeTF, FastEMA, 0, MODE_EMA, PRICE_CLOSE);
   int hs = iMA(s, ProbeTF, SlowEMA, 0, MODE_EMA, PRICE_CLOSE);

   if(hf == INVALID_HANDLE || hs == INVALID_HANDLE)
     {
      Print("[MTFGATE] ", s, " | HANDLE ERROR | fast=", hf, " | slow=", hs,
            " | erro=", GetLastError());
      return;
     }

   double f[], sl[];
   ArraySetAsSeries(f, true);
   ArraySetAsSeries(sl, true);

   int cf = 0, cs = 0;
   int tentativas = 0;

   for(tentativas = 1; tentativas <= ReadyTries; tentativas++)
     {
      cf = CopyBuffer(hf, 0, 0, 3, f);
      cs = CopyBuffer(hs, 0, 0, 3, sl);

      if(cf > 1 && cs > 1)
         break;

      Sleep(ReadySleep);
     }

   double bid = SymbolInfoDouble(s, SYMBOL_BID);
   int dig    = (int)SymbolInfoInteger(s, SYMBOL_DIGITS);

   Print("[MTFGATE] ", s, " | TF=", EnumToString(ProbeTF),
         " | FAST=", FastEMA, " | SLOW=", SlowEMA,
         " | barsFast=", BarsCalculated(hf), " | barsSlow=", BarsCalculated(hs),
         " | copiadas fast=", cf, " slow=", cs,
         " | tentativas=", tentativas,
         " | bid=", DoubleToString(bid, dig),
         " | bars serie=", Bars(s, ProbeTF));

   if(cf <= 1 || cs <= 1)
     {
      Print("[MTFGATE] ", s, " | LEITURA FALHOU -> MTFApproved devolve FALSE sempre (DEFEITO)");
      return;
     }

   // shift 1 = ultima vela FECHADA (MTFUseClosedCandle = true); shift 0 = em curso
   Print("[MTFGATE] ", s, " | FECHADA(1) fast=", DoubleToString(f[1], dig),
         " slow=", DoubleToString(sl[1], dig),
         " | dif=", DoubleToString(f[1] - sl[1], dig),
         " | ABERTA(0) fast=", DoubleToString(f[0], dig),
         " slow=", DoubleToString(sl[0], dig),
         " | dif=", DoubleToString(f[0] - sl[0], dig));

   bool buy  = (f[1] > sl[1]);
   bool sell = (f[1] < sl[1]);

   Print("[MTFGATE] ", s, " | VEREDICTO fechada | BUY(fast>slow)=", (buy ? "SIM" : "NAO"),
         " | SELL(fast<slow)=", (sell ? "SIM" : "NAO"),
         " | => sinal SELL no M5 passa? ", (sell ? "SIM" : "NAO (BLOCK | MTF e DESENHO, nao defeito)"));
  }

//+------------------------------------------------------------------+
void OnStart()
  {
   Print("[MTFGATE] inicio | quem mediu=", _Symbol, " | grafico=", (int)Period());

   string parts[];
   int n = StringSplit(ProbeSymbols, ',', parts);

   for(int i = 0; i < n; i++)
     {
      string s = parts[i];
      StringTrimLeft(s);
      StringTrimRight(s);
      if(s == "")
         continue;
      MedirSimbolo(s);
     }

   Print("[MTFGATE] FIM");
  }
//+------------------------------------------------------------------+
