//+------------------------------------------------------------------+
//|                                          delta_atr_measure.mq5    |
//|  DELTA / equipe ALFA-DELTA - SONDA DE LEITURA                    |
//|                                                                  |
//|  PROVA NUMERICA ANTES DE MEXER NO EA.                             |
//|  Conta, por simbolo e timeframe, quantas barras o criterio ATUAL  |
//|  (banda global ancorada no bid +/- 25%) descarta dentro da janela |
//|  que o ATRFromRates do EA realmente copia (period*20+10 = 290) e  |
//|  quantas o criterio LOCAL (continuidade de vizinhanca) descarta.  |
//|                                                                  |
//|  Calcula tambem o ATR de Wilder sobre as barras que sobrevivem a  |
//|  cada criterio, para provar se a troca muda o VALOR devolvido ou  |
//|  apenas deixa de descartar historia legitima.                     |
//|                                                                  |
//|  SOMENTE LEITURA: sem OrderSend, sem CTrade, sem escrita fora de  |
//|  MQL5\Files\Temp. Nao altera nenhum ficheiro do EA.               |
//+------------------------------------------------------------------+
#property copyright           "equipe ALFA-DELTA"
#property version            "1.00"
#property description        "So leitura: conta descartes do criterio ATUAL (banda bid+-25%) vs criterio LOCAL"
#property description        "por simbolo/timeframe, na janela real do EA (period*20+10). Escreve CSV em MQL5\\Files\\Temp."
#property script_show_inputs

//--- copia exata das constantes do EA (Indicators\VolatilityFilter.mqh)
#define ATR_SERIE_TOL_PCT 25.0

input string InpSymbols   = "BTCUSD,ETHUSD,SOLUSD,XRPUSD,DOGEUSD,XAUUSD"; // simbolos (virgula)
input string InpTfs       = "M5,M15,H1,H4,D1";                            // timeframes (virgula)
input int    InpAtrPeriod = 14;                                           // ATRPeriod do EA
input int    InpLocalHalf = 2;                                            // meia-janela do criterio LOCAL (barras)
input int    InpLocalHiFac = 4;                                           // LOCAL: descarta se high > mediana*fac
input double InpLocalLoFac = 0.25;                                        // LOCAL: descarta se low  < mediana*fac
input bool   InpWriteCsv  = true;                                         // escrever CSV de prova
input string InpCsvName   = "Temp\\delta_atr_measure.csv";                // destino em MQL5\Files

//+------------------------------------------------------------------+
//| Mediana dos fechos na vizinhanca de i (janela clipping nas pontas)|
//+------------------------------------------------------------------+
double MedianaVizinhos(const MqlRates &rates[], const int i, const int copied, const int half)
  {
   double buf[64];
   int n = 0;
   int ini = MathMax(0, i - half);
   int fim = MathMin(copied - 1, i + half);

   for(int k = ini; k <= fim && n < 64; k++)
     {
      buf[n] = rates[k].close;
      n++;
     }

   if(n <= 0)
      return 0.0;

   //--- insercao: n <= 64, custo irrelevante e sem alocacao
   for(int a = 1; a < n; a++)
     {
      double chave = buf[a];
      int b = a - 1;

      while(b >= 0 && buf[b] > chave)
        {
         buf[b + 1] = buf[b];
         b--;
        }

      buf[b + 1] = chave;
     }

   if(n % 2 == 1)
      return buf[n / 2];

   return 0.5 * (buf[n / 2 - 1] + buf[n / 2]);
  }

//+------------------------------------------------------------------+
//| ATR de Wilder sobre series ja saneadas (ordem cronologica)        |
//+------------------------------------------------------------------+
double WilderAtr(const double &hi[], const double &lo[], const double &cl[],
                 const int n, const int period)
  {
   if(n < period + 2 || period < 1)
      return 0.0;

   double soma = 0.0;

   for(int i = 1; i <= period; i++)
     {
      double pc = cl[i - 1];
      double tr = MathMax(hi[i] - lo[i],
                          MathMax(MathAbs(hi[i] - pc), MathAbs(lo[i] - pc)));
      soma += tr;
     }

   double atr = soma / (double)period;

   for(int i = period + 1; i < n; i++)
     {
      double pc = cl[i - 1];
      double tr = MathMax(hi[i] - lo[i],
                          MathMax(MathAbs(hi[i] - pc), MathAbs(lo[i] - pc)));
      atr = (atr * (period - 1) + tr) / (double)period;
     }

   return atr;
  }

//+------------------------------------------------------------------+
//| Timeframes a varrer                                               |
//+------------------------------------------------------------------+
int BuildTfs(const string txt, ENUM_TIMEFRAMES &tfs[])
  {
   string parts[];
   int n = StringSplit(txt, ',', parts);
   int out = 0;

   ArrayResize(tfs, 0);

   for(int i = 0; i < n; i++)
     {
      string t = parts[i];
      StringTrimLeft(t);
      StringTrimRight(t);
      StringToUpper(t);

      ENUM_TIMEFRAMES tf = PERIOD_CURRENT;

      if(t == "M1")       tf = PERIOD_M1;
      else if(t == "M5")  tf = PERIOD_M5;
      else if(t == "M15") tf = PERIOD_M15;
      else if(t == "M30") tf = PERIOD_M30;
      else if(t == "H1")  tf = PERIOD_H1;
      else if(t == "H4")  tf = PERIOD_H4;
      else if(t == "D1")  tf = PERIOD_D1;
      else if(t == "W1")  tf = PERIOD_W1;
      else                continue;

      int sz = ArraySize(tfs);
      ArrayResize(tfs, sz + 1);
      tfs[sz] = tf;
      out++;
     }

   return out;
  }

string TfNome(const ENUM_TIMEFRAMES tf)
  {
   return EnumToString(tf);
  }

//+------------------------------------------------------------------+
//| Sonda principal                                                   |
//+------------------------------------------------------------------+
void OnStart()
  {
   const int period = (InpAtrPeriod < 1 ? 14 : InpAtrPeriod);
   const int need   = period * 20 + 10;   // a MESMA janela do EA
   int half = InpLocalHalf;
   if(half < 1)
      half = 1;

   string sims[];
   int nSim = StringSplit(InpSymbols, ',', sims);

   ENUM_TIMEFRAMES tfs[];
   int nTf = BuildTfs(InpTfs, tfs);

   Print("[DELTA-ATR] INICIO | janela=", need, " barras | period=", period,
         " | banda_atual=bid*(1+-", DoubleToString(ATR_SERIE_TOL_PCT, 2), "%)",
         " | criterio_local: mediana ", (2 * half + 1), " fechos | high>med*",
         IntegerToString(InpLocalHiFac), " ou low<med*", DoubleToString(InpLocalLoFac, 2));

   int fh = INVALID_HANDLE;

   if(InpWriteCsv)
     {
      fh = FileOpen(InpCsvName, FILE_WRITE | FILE_TXT | FILE_ANSI);

      if(fh == INVALID_HANDLE)
         Print("[DELTA-ATR] CSV indisponivel | erro=", GetLastError(), " | segue so journal");
      else
         FileWriteString(fh,
                         "symbol;tf;copied;bid;ref_atual;lo_banda;hi_banda;" +
                         "desc_atual;acima;abaixo;sanas_atual;atr_atual;leitura_atual;" +
                         "desc_local;sanas_local;atr_local;leitura_local;delta_atr_pct\r\n");
     }

   int seriesTotal = 0;
   int seriesSemLeituraAtual = 0;
   int seriesSemLeituraLocal = 0;
   int seriesComDescarteAtual = 0;
   int seriesComDescarteLocal = 0;
   long totalDescAtual = 0;
   long totalDescLocal = 0;

   for(int s = 0; s < nSim; s++)
     {
      string sym = sims[s];
      StringTrimLeft(sym);
      StringTrimRight(sym);

      if(StringLen(sym) == 0)
         continue;

      if(!SymbolSelect(sym, true))
        {
         Print("[DELTA-ATR] SKIP | ", sym, " | fora do Market Watch / sem ficha");
         continue;
        }

      for(int t = 0; t < nTf; t++)
        {
         MqlRates rates[];

         int copied = CopyRates(sym, tfs[t], 0, need, rates);

         if(copied < period + 2)
           {
            Print("[DELTA-ATR] SKIP | ", sym, " ", TfNome(tfs[t]),
                  " | copiadas=", copied, " < ", (period + 2), " | historico insuficiente");
            continue;
           }

         //--- CopyRates sem ArraySetAsSeries: mais antigo -> mais novo (igual ao EA)
         ArraySetAsSeries(rates, false);

         double bid = SymbolInfoDouble(sym, SYMBOL_BID);
         double refAtual = bid;

         if(refAtual <= 0.0)
            refAtual = rates[copied - 1].close;

         double loBanda = refAtual * (1.0 - ATR_SERIE_TOL_PCT / 100.0);
         double hiBanda = refAtual * (1.0 + ATR_SERIE_TOL_PCT / 100.0);

         //--- series compactadas de cada criterio
         double hiA[], loA[], clA[];
         double hiL[], loL[], clL[];
         ArrayResize(hiA, copied); ArrayResize(loA, copied); ArrayResize(clA, copied);
         ArrayResize(hiL, copied); ArrayResize(loL, copied); ArrayResize(clL, copied);

         int sanasA = 0, descA = 0, acima = 0, abaixo = 0;
         int sanasL = 0, descL = 0;

         for(int i = 0; i < copied; i++)
           {
            //================ CRITERIO ATUAL (o que esta no EA hoje) ==========
            bool foraAtual = (rates[i].high < loBanda || rates[i].low > hiBanda ||
                              rates[i].close < loBanda || rates[i].close > hiBanda ||
                              rates[i].high < rates[i].low);

            if(foraAtual)
              {
               descA++;

               if(rates[i].close > hiBanda || rates[i].low > hiBanda)
                  acima++;
               else if(rates[i].close < loBanda || rates[i].high < loBanda)
                  abaixo++;
              }
            else
              {
               hiA[sanasA] = rates[i].high;
               loA[sanasA] = rates[i].low;
               clA[sanasA] = rates[i].close;
               sanasA++;
              }

            //================ CRITERIO LOCAL (o proposto) ====================
            double refLocal = MedianaVizinhos(rates, i, copied, half);

            bool foraLocal = (refLocal <= 0.0 ||
                              rates[i].high <= 0.0 || rates[i].low <= 0.0 || rates[i].close <= 0.0 ||
                              rates[i].high > refLocal * (double)InpLocalHiFac ||
                              rates[i].low  < refLocal * InpLocalLoFac ||
                              rates[i].high < rates[i].low);

            if(foraLocal)
              {
               descL++;
              }
            else
              {
               hiL[sanasL] = rates[i].high;
               loL[sanasL] = rates[i].low;
               clL[sanasL] = rates[i].close;
               sanasL++;
              }
           }

         double atrA = WilderAtr(hiA, loA, clA, sanasA, period);
         double atrL = WilderAtr(hiL, loL, clL, sanasL, period);

         string leitA = (sanasA < period + 2 ? "SEM_LEITURA" : "OK");
         string leitL = (sanasL < period + 2 ? "SEM_LEITURA" : "OK");
         double deltaPct = (atrA > 0.0 ? 100.0 * (atrL - atrA) / atrA : 0.0);

         seriesTotal++;
         totalDescAtual += descA;
         totalDescLocal += descL;

         if(sanasA < period + 2)
            seriesSemLeituraAtual++;
         if(sanasL < period + 2)
            seriesSemLeituraLocal++;
         if(descA > 0)
            seriesComDescarteAtual++;
         if(descL > 0)
            seriesComDescarteLocal++;

         Print("[DELTA-ATR] ", sym, " ", TfNome(tfs[t]),
               " | copiadas=", copied,
               " | ATUAL: desc=", descA, " (acima=", acima, " abaixo=", abaixo, ")",
               " sanas=", sanasA, " atr=", DoubleToString(atrA, 5), " ", leitA,
               " | LOCAL: desc=", descL, " sanas=", sanasL,
               " atr=", DoubleToString(atrL, 5), " ", leitL,
               " | deltaAtr=", DoubleToString(deltaPct, 2), "%");

         if(fh != INVALID_HANDLE)
           {
            int dg = (int)SymbolInfoInteger(sym, SYMBOL_DIGITS);
            if(dg <= 0 || dg > 10)
               dg = 5;

            FileWriteString(fh,
                            sym + ";" + TfNome(tfs[t]) + ";" +
                            IntegerToString(copied) + ";" +
                            DoubleToString(bid, dg) + ";" +
                            DoubleToString(refAtual, dg) + ";" +
                            DoubleToString(loBanda, dg) + ";" +
                            DoubleToString(hiBanda, dg) + ";" +
                            IntegerToString(descA) + ";" +
                            IntegerToString(acima) + ";" +
                            IntegerToString(abaixo) + ";" +
                            IntegerToString(sanasA) + ";" +
                            DoubleToString(atrA, 5) + ";" + leitA + ";" +
                            IntegerToString(descL) + ";" +
                            IntegerToString(sanasL) + ";" +
                            DoubleToString(atrL, 5) + ";" + leitL + ";" +
                            DoubleToString(deltaPct, 2) + "\r\n");
           }
        }
     }

   if(fh != INVALID_HANDLE)
     {
      FileClose(fh);
      Print("[DELTA-ATR] CSV escrito | ", InpCsvName, " | linhas=", seriesTotal);
     }

   Print("[DELTA-ATR] RESUMO | series=", seriesTotal,
         " | ATUAL: series_com_descarte=", seriesComDescarteAtual,
         " barras_descartadas=", totalDescAtual,
         " series_sem_leitura=", seriesSemLeituraAtual,
         " | LOCAL: series_com_descarte=", seriesComDescarteLocal,
         " barras_descartadas=", totalDescLocal,
         " series_sem_leitura=", seriesSemLeituraLocal);

   Print("[DELTA-ATR] FIM | nenhuma ordem enviada, nenhum ficheiro do EA alterado");
  }
//+------------------------------------------------------------------+
