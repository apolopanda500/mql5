//+------------------------------------------------------------------+
//| XAI_SignalProbe.mq5 - SONDA DE SINAL (leitura apenas)            |
//| Nao negocia, nao altera ficheiros, nao toca no EA.               |
//| Mede o mesmo que Core/SignalCore.mqh usa para decidir a direcao: |
//|   EMA(FastEMA) e EMA(SlowEMA) no TF do grafico (PERIOD_CURRENT)   |
//|   RSI(RSIPeriod) no TF do grafico                                 |
//|   Confirmacao MTF: EMA(MTF_Fast) x EMA(MTF_Slow) em ConfirmTF1    |
//| Escreve o resultado em Files\\Temp\\sigprobe.txt e no journal.    |
//+------------------------------------------------------------------+
#property version   "1.01"
#property strict

#define PROBE_SYMBOL   "BTCUSD"
#define FAST_EMA       20
#define SLOW_EMA       50
#define RSI_PERIOD     14
#define MTF_FAST       20
#define MTF_SLOW       50
#define MTF_TF         PERIOD_H1
#define RSI_BUY        70.0
#define RSI_SELL       30.0
#define BAR_SHIFT      1

int g_out = INVALID_HANDLE;

//+------------------------------------------------------------------+
void Out(const string line)
  {
   Print(line);

   if(g_out != INVALID_HANDLE)
     {
      FileWrite(g_out, TimeToString(TimeLocal(), TIME_DATE | TIME_SECONDS), line);
      FileFlush(g_out);
     }
  }

//+------------------------------------------------------------------+
bool ReadBuffer(const int handle, double &dst[])
  {
   ArraySetAsSeries(dst, true);
   for(int tent = 0; tent < 40; tent++)
     {
      if(CopyBuffer(handle, 0, 0, 4, dst) > 1)
         return true;
      Sleep(5);
     }
   return false;
  }

//+------------------------------------------------------------------+
void OnStart()
  {
   string s = PROBE_SYMBOL;
   SymbolSelect(s, true);

   g_out = FileOpen("Temp\\sigprobe.txt", FILE_WRITE | FILE_TXT | FILE_ANSI);
   if(g_out == INVALID_HANDLE)
      Print("[SIGPROBE] ficheiro nao abriu | erro=", GetLastError());

   ENUM_TIMEFRAMES tf = (ENUM_TIMEFRAMES)Period();
   int dig = (int)SymbolInfoInteger(s, SYMBOL_DIGITS);
   double bid = SymbolInfoDouble(s, SYMBOL_BID);

   int hf = iMA(s, tf, FAST_EMA, 0, MODE_EMA, PRICE_CLOSE);
   int hs = iMA(s, tf, SLOW_EMA, 0, MODE_EMA, PRICE_CLOSE);
   int hr = iRSI(s, tf, RSI_PERIOD, PRICE_CLOSE);
   int hmf = iMA(s, MTF_TF, MTF_FAST, 0, MODE_EMA, PRICE_CLOSE);
   int hms = iMA(s, MTF_TF, MTF_SLOW, 0, MODE_EMA, PRICE_CLOSE);

   double fast[], slow[], rsi[], mf[], ms[];

   bool okFast = ReadBuffer(hf, fast);
   bool okSlow = ReadBuffer(hs, slow);
   bool okRsi  = ReadBuffer(hr, rsi);
   bool okMf   = ReadBuffer(hmf, mf);
   bool okMs   = ReadBuffer(hms, ms);

   Out("[SIGPROBE] inicio | simbolo=" + s + " | grafico=" + EnumToString(tf)
       + " | bid=" + DoubleToString(bid, dig));

   if(!okFast || !okSlow || !okRsi || !okMf || !okMs)
     {
      Out("[SIGPROBE] LEITURA FALHOU | fast=" + (okFast ? "SIM" : "NAO")
          + " slow=" + (okSlow ? "SIM" : "NAO")
          + " rsi=" + (okRsi ? "SIM" : "NAO")
          + " mtfFast=" + (okMf ? "SIM" : "NAO")
          + " mtfSlow=" + (okMs ? "SIM" : "NAO")
          + " | erro=" + IntegerToString(GetLastError()));

      if(g_out != INVALID_HANDLE)
         FileClose(g_out);
      return;
     }

   Out("[SIGPROBE] GRAFICO | EMA" + IntegerToString(FAST_EMA) + "=" + DoubleToString(fast[BAR_SHIFT], dig)
       + " | EMA" + IntegerToString(SLOW_EMA) + "=" + DoubleToString(slow[BAR_SHIFT], dig)
       + " | tendencia=" + (fast[BAR_SHIFT] > slow[BAR_SHIFT] ? "ALTA" : "BAIXA")
       + " | RSI[1]=" + DoubleToString(rsi[BAR_SHIFT], 2)
       + " RSI[2]=" + DoubleToString(rsi[BAR_SHIFT + 1], 2)
       + " | RSI a subir=" + (rsi[BAR_SHIFT] > rsi[BAR_SHIFT + 1] ? "SIM" : "NAO"));

   Out("[SIGPROBE] MTF | " + EnumToString(MTF_TF)
       + " EMA" + IntegerToString(MTF_FAST) + "=" + DoubleToString(mf[BAR_SHIFT], dig)
       + " | EMA" + IntegerToString(MTF_SLOW) + "=" + DoubleToString(ms[BAR_SHIFT], dig)
       + " | confirmaBUY=" + (mf[BAR_SHIFT] > ms[BAR_SHIFT] ? "SIM" : "NAO")
       + " | confirmaSELL=" + (mf[BAR_SHIFT] < ms[BAR_SHIFT] ? "SIM" : "NAO"));

   // EMA mais rapidas, para simular a troca da referencia de tendencia
   int h20 = iMA(s, tf, 20, 0, MODE_EMA, PRICE_CLOSE);
   int h50 = iMA(s, tf, 50, 0, MODE_EMA, PRICE_CLOSE);
   int h9  = iMA(s, tf, 9,  0, MODE_EMA, PRICE_CLOSE);
   int h21 = iMA(s, tf, 21, 0, MODE_EMA, PRICE_CLOSE);

   double a20[], a50[], a9[], a21[];
   ArraySetAsSeries(a20, true);
   ArraySetAsSeries(a50, true);
   ArraySetAsSeries(a9,  true);
   ArraySetAsSeries(a21, true);

   if(CopyBuffer(h20, 0, 0, 4, a20) > 1 && CopyBuffer(h50, 0, 0, 4, a50) > 1 &&
      CopyBuffer(h9, 0, 0, 4, a9) > 1 && CopyBuffer(h21, 0, 0, 4, a21) > 1)
     {
      Out("[SIGPROBE] ALTERNATIVAS | EMA20=" + DoubleToString(a20[BAR_SHIFT], dig)
          + " EMA50=" + DoubleToString(a50[BAR_SHIFT], dig)
          + " -> " + (a20[BAR_SHIFT] > a50[BAR_SHIFT] ? "ALTA" : "BAIXA")
          + " | EMA9=" + DoubleToString(a9[BAR_SHIFT], dig)
          + " EMA21=" + DoubleToString(a21[BAR_SHIFT], dig)
          + " -> " + (a9[BAR_SHIFT] > a21[BAR_SHIFT] ? "ALTA" : "BAIXA"));
     }

   double meio = (RSI_BUY + RSI_SELL) * 0.5;

   bool buyPull = (fast[BAR_SHIFT] > slow[BAR_SHIFT] && rsi[BAR_SHIFT] < RSI_BUY  && rsi[BAR_SHIFT] > rsi[BAR_SHIFT + 1]);
   bool buyCont = (fast[BAR_SHIFT] > slow[BAR_SHIFT] && rsi[BAR_SHIFT] < meio     && rsi[BAR_SHIFT] > rsi[BAR_SHIFT + 1]);
   bool selPull = (fast[BAR_SHIFT] < slow[BAR_SHIFT] && rsi[BAR_SHIFT] > RSI_SELL && rsi[BAR_SHIFT] < rsi[BAR_SHIFT + 1]);
   bool selCont = (fast[BAR_SHIFT] < slow[BAR_SHIFT] && rsi[BAR_SHIFT] > meio     && rsi[BAR_SHIFT] < rsi[BAR_SHIFT + 1]);

   bool bruto = (buyPull || buyCont || selPull || selCont);
   bool direcao = (buyPull || buyCont);

   Out("[SIGPROBE] REGRAS | BUY_pullback=" + (buyPull ? "SIM" : "NAO")
       + " | BUY_continuacao=" + (buyCont ? "SIM" : "NAO")
       + " | SELL_pullback=" + (selPull ? "SIM" : "NAO")
       + " | SELL_continuacao=" + (selCont ? "SIM" : "NAO")
       + " | sinal bruto=" + (bruto ? (direcao ? "BUY" : "SELL") : "NENHUM"));

   bool mtfOk = (!bruto) ? false : (direcao ? (mf[BAR_SHIFT] > ms[BAR_SHIFT]) : (mf[BAR_SHIFT] < ms[BAR_SHIFT]));

   Out("[SIGPROBE] VEREDICTO | sinal final="
       + (!bruto ? "NEUTRO (regra de RSI/EMA nao dispara)"
                 : (mtfOk ? (direcao ? "BUY" : "SELL") : "MORTO NO MTF (sinal bruto vetado)"))
       + " | meio da banda=" + DoubleToString(meio, 1));

   Out("[SIGPROBE] FIM");

   if(g_out != INVALID_HANDLE)
      FileClose(g_out);
  }
//+------------------------------------------------------------------+
