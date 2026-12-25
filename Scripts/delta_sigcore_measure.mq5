//+------------------------------------------------------------------+
//|                                    delta_sigcore_measure.mq5     |
//|                                       equipe ALFA-DELTA (DELTA)  |
//|                                                                  |
//| SO LEITURA. Nao envia, altera nem fecha ordens (sem CTrade).     |
//|                                                                  |
//| Mede, por simbolo e timeframe, o que o criterio de plausibilidade |
//| de 25% contra o BID (Core\SignalCore.mqh, P1.3515 / P1.3596)     |
//| faz com a serie de fechos e com a EMA que sai dela:               |
//|   - quantos fechos da janela (min(periodo*4+10,1200)) ele descarta |
//|   - se a EMA resultante passa ou nao na banda final              |
//|   - qual seria a EMA com criterio LOCAL (mediana aparada 2 passos)|
//|   - quantas barras da historia teriam a EMA a mais de 25% do      |
//|     fecho da propria barra (falso positivo do criterio)           |
//+------------------------------------------------------------------+
#property copyright "equipe ALFA-DELTA"
#property version    "1.00"
#property description "Sonda de leitura do saneamento da EMA (banda global 25% do bid)"

#define SIG_TOL_PCT     25.0   // o mesmo 0.25 da guarda do SignalCore
#define SIG_REF_HI_FAC   4.0   // high > mediana local * 4 => outra escala
#define SIG_REF_LO_FAC  0.25   // low  < mediana local * 0.25 => outra escala

input string InpSymbols   = "BTCUSD,ETHUSD,SOLUSD,XRPUSD,DOGEUSD,XAUUSD";
input string InpTfs       = "M15,H1,H4,D1";
input int    InpFast      = 50;
input int    InpSlow      = 200;
input int    InpLocalHalf = 10;
input bool   InpWriteCsv  = true;
input string InpCsvName   = "Temp\\delta_sigcore_measure.csv";

//+------------------------------------------------------------------+
//| Nome -> periodo                                                  |
//+------------------------------------------------------------------+
ENUM_TIMEFRAMES TfDeNome(const string t)
{
   if(t == "M1")  return(PERIOD_M1);
   if(t == "M5")  return(PERIOD_M5);
   if(t == "M15") return(PERIOD_M15);
   if(t == "M30") return(PERIOD_M30);
   if(t == "H1")  return(PERIOD_H1);
   if(t == "H4")  return(PERIOD_H4);
   if(t == "D1")  return(PERIOD_D1);
   if(t == "W1")  return(PERIOD_W1);
   return(PERIOD_CURRENT);
}

//+------------------------------------------------------------------+
//| Mediana (copia local; nao toca no array do chamador)             |
//+------------------------------------------------------------------+
double SigMedianaDe(double &v[], const int n)
{
   if(n <= 0)
      return(0.0);

   double a[];
   ArrayResize(a, n);

   for(int i = 0; i < n; i++)
      a[i] = v[i];

   for(int i = 1; i < n; i++)
     {
      double x = a[i];
      int j = i - 1;

      while(j >= 0 && a[j] > x)
        {
         a[j + 1] = a[j];
         j--;
        }

      a[j + 1] = x;
     }

   if((n % 2) == 1)
      return(a[n / 2]);

   return(0.5 * (a[n / 2 - 1] + a[n / 2]));
}

//+------------------------------------------------------------------+
//| Referencia LOCAL: mediana aparada em 2 passagens                 |
//+------------------------------------------------------------------+
double SigRefLocal(double &fechos[], const int i, const int n, const int half)
{
   if(half <= 0 || n <= 0)
      return(0.0);

   int ini = i - half;
   int fim = i + half;

   if(ini < 0)
      ini = 0;

   if(fim > n - 1)
      fim = n - 1;

   int m = fim - ini + 1;

   if(m <= 0)
      return(0.0);

   double buf[];
   ArrayResize(buf, m);

   int cnt = 0;

   for(int k = ini; k <= fim; k++)
      if(fechos[k] > 0.0)
        {
         buf[cnt] = fechos[k];
         cnt++;
        }

   if(cnt <= 0)
      return(0.0);

   double med0  = SigMedianaDe(buf, cnt);
   double loRef = med0 * SIG_REF_LO_FAC;
   double hiRef = med0 * SIG_REF_HI_FAC;
   int    m2    = 0;

   for(int k = 0; k < cnt; k++)
      if(buf[k] >= loRef && buf[k] <= hiRef)
        {
         buf[m2] = buf[k];
         m2++;
        }

   if(m2 <= 0)
      return(med0);

   return(SigMedianaDe(buf, m2));
}

//+------------------------------------------------------------------+
//| Criterio ATUAL: banda global ancorada no bid de agora            |
//+------------------------------------------------------------------+
int SigSaneaGlobal(double &fechos[], const int n, const double bid, double &out[])
{
   double lo = bid * (1.0 - SIG_TOL_PCT / 100.0);
   double hi = bid * (1.0 + SIG_TOL_PCT / 100.0);

   ArrayResize(out, n);

   int sanas = 0;

   for(int c = 0; c < n; c++)
     {
      if(fechos[c] <= 0.0)
         continue;

      if(fechos[c] < lo || fechos[c] > hi)
         continue;

      out[sanas] = fechos[c];
      sanas++;
     }

   return(sanas);
}

//+------------------------------------------------------------------+
//| Criterio LOCAL: julga sobre a serie ORIGINAL, compacta depois    |
//+------------------------------------------------------------------+
int SigSaneaLocal(double &fechos[], const int n, const int half, double &out[])
{
   bool manter[];
   ArrayResize(manter, n);

   for(int c = 0; c < n; c++)
      manter[c] = false;

   for(int c = 0; c < n; c++)
     {
      if(fechos[c] <= 0.0)
         continue;

      double ref = SigRefLocal(fechos, c, n, half);

      if(ref <= 0.0)
         continue;

      if(fechos[c] < ref * SIG_REF_LO_FAC || fechos[c] > ref * SIG_REF_HI_FAC)
         continue;

      manter[c] = true;
     }

   ArrayResize(out, n);

   int sanas = 0;

   for(int c = 0; c < n; c++)
     {
      if(!manter[c])
         continue;

      out[sanas] = fechos[c];
      sanas++;
     }

   return(sanas);
}

//+------------------------------------------------------------------+
//| EMA com a mesma semente e o mesmo k do SignalEmaFromCloses       |
//+------------------------------------------------------------------+
bool SigEma(double &serie[], const int sanas, const int janela,
            double &emaFechada, double &emaFormando)
{
   emaFechada  = 0.0;
   emaFormando = 0.0;

   if(janela <= 1 || sanas < janela + 3)
      return(false);

   double soma = 0.0;

   for(int c = 0; c < janela; c++)
      soma += serie[c];

   double k    = 2.0 / (janela + 1.0);
   double ema0 = soma / janela;
   double ema1 = ema0;
   double ema2 = ema0;

   for(int c = janela; c < sanas; c++)
     {
      ema2 = ema1;
      ema1 = ema0;
      ema0 = serie[c] * k + ema0 * (1.0 - k);
     }

   emaFechada  = ema1;
   emaFormando = ema0;

   return(true);
}

//+------------------------------------------------------------------+
//| Quantas barras teriam a EMA a mais de 25% do fecho da propria    |
//| barra - e o falso positivo do criterio ao longo da historia      |
//+------------------------------------------------------------------+
int SigBarrasForaBanda(double &serie[], const int sanas, const int janela,
                       int &total, double &maxDevPct)
{
   total     = 0;
   maxDevPct = 0.0;

   if(janela <= 1 || sanas < janela + 3)
      return(0);

   double soma = 0.0;

   for(int c = 0; c < janela; c++)
      soma += serie[c];

   double k = 2.0 / (janela + 1.0);
   double e = soma / janela;
   int    fora = 0;

   for(int c = janela; c < sanas; c++)
     {
      e = serie[c] * k + e * (1.0 - k);

      if(serie[c] <= 0.0)
         continue;

      double dev = MathAbs(e - serie[c]) / serie[c] * 100.0;

      total++;

      if(dev > maxDevPct)
         maxDevPct = dev;

      if(dev > SIG_TOL_PCT)
         fora++;
     }

   return(fora);
}

//+------------------------------------------------------------------+
//| Linha CSV                                                       |
//+------------------------------------------------------------------+
string LinhaCsv(const string symbol, const string tfnome, const int periodo,
                const int copied, const double bid,
                const int descGlob, const int sanasGlob, const int descLoc, const int sanasLoc,
                const double emaGlob, const double emaLoc,
                const double devGlob, const double devLoc, const double deltaPct,
                const int foraBanda, const int totalBarras, const double maxDevPct,
                const string verGlob, const string verLoc)
{
   return(symbol + ";" + tfnome + ";" + IntegerToString(periodo) + ";" +
          IntegerToString(copied) + ";" + DoubleToString(bid, 5) + ";" +
          IntegerToString(descGlob) + ";" + IntegerToString(sanasGlob) + ";" +
          IntegerToString(descLoc) + ";" + IntegerToString(sanasLoc) + ";" +
          DoubleToString(emaGlob, 5) + ";" + DoubleToString(emaLoc, 5) + ";" +
          DoubleToString(devGlob, 2) + ";" + DoubleToString(devLoc, 2) + ";" +
          DoubleToString(deltaPct, 2) + ";" +
          IntegerToString(foraBanda) + ";" + IntegerToString(totalBarras) + ";" +
          DoubleToString(maxDevPct, 2) + ";" + verGlob + ";" + verLoc);
}

//+------------------------------------------------------------------+
//| OnStart                                                         |
//+------------------------------------------------------------------+
void OnStart()
{
   // Perimetro medido: a banda de 25% escapou por cima no caso do ATR. Aqui
   // a mesma banda e aplicada aos FECHOS da janela longa da EMA, logo o
   // risco e o mesmo: historia legitima acima de bid*1.25 e descartada e a
   // EMA e reconstruida so com a cauda recente. Medir antes de mexer.
   string syms[];
   string tfs[];
   ushort sep = ',';
   int    nS  = StringSplit(InpSymbols, sep, syms);
   int    nT  = StringSplit(InpTfs, sep, tfs);

   if(nS <= 0 || nT <= 0)
     {
      Print("[MED] parametros vazios | symbols=", nS, " | tfs=", nT);
      return;
     }

   int    h    = INVALID_HANDLE;
   bool   hOk  = false;

   if(InpWriteCsv)
     {
      FileDelete(InpCsvName);
      h = FileOpen(InpCsvName, FILE_WRITE | FILE_TXT | FILE_ANSI);

      if(h != INVALID_HANDLE)
        {
         hOk = true;
         FileWrite(h, "symbol;tf;periodo;copied;bid;desc_glob;sanas_glob;desc_loc;sanas_loc;" +
                      "ema_glob;ema_loc;dev_glob_pct;dev_loc_pct;delta_pct;" +
                      "barras_fora_25;total_barras;max_dev_pct;veredicto_glob;veredicto_loc");
        }
      else
         Print("[MED] CSV nao abriu | erro=", GetLastError());
     }

   int    linhas     = 0;
   int    muteisGlob = 0;
   int    muteisLoc  = 0;
   int    descGlobTot = 0;
   int    descLocTot  = 0;
   int    foraTot     = 0;
   double piorDelta   = 0.0;
   string piorSerie  = "";

   for(int si = 0; si < nS; si++)
     {
      string symbol = syms[si];

      if(symbol == "")
         continue;

      double bid = SymbolInfoDouble(symbol, SYMBOL_BID);

      if(bid <= 0.0)
        {
         Print("[MED] SEM BID | ", symbol);
         continue;
        }

      for(int ti = 0; ti < nT; ti++)
        {
         string tfnome = tfs[ti];

         if(tfnome == "")
            continue;

         ENUM_TIMEFRAMES tf = TfDeNome(tfnome);

         int    periodos[2];
         periodos[0] = InpFast;
         periodos[1] = InpSlow;

         for(int pi = 0; pi < 2; pi++)
           {
            int periodo = periodos[pi];

            if(periodo <= 1)
               continue;

            int janela   = periodo;
            int precisos = janela * 4 + 10;

            if(precisos > 1200)
               precisos = 1200;

            double fechos[];
            ArraySetAsSeries(fechos, false);

            int copied = CopyClose(symbol, tf, 0, precisos, fechos);

            if(copied < janela + 3)
              {
               Print("[MED] CURTO | ", symbol, " ", tfnome, " p=", periodo,
                     " | copied=", copied, " | erro=", GetLastError());
               continue;
              }

            double sGlob[];
            double sLoc[];

            int sanasGlob = SigSaneaGlobal(fechos, copied, bid, sGlob);
            int sanasLoc  = SigSaneaLocal(fechos, copied, InpLocalHalf, sLoc);
            int descGlob  = copied - sanasGlob;
            int descLoc   = copied - sanasLoc;

            double emaGlob = 0.0, emaFormG = 0.0;
            double emaLoc  = 0.0, emaFormL = 0.0;

            bool okGlob = SigEma(sGlob, sanasGlob, janela, emaGlob, emaFormG);
            bool okLoc  = SigEma(sLoc, sanasLoc, janela, emaLoc, emaFormL);

            double devGlob = 0.0, devLoc = 0.0;

            if(okGlob && emaGlob > 0.0)
               devGlob = MathAbs(emaGlob - bid) / bid * 100.0;

            if(okLoc && emaLoc > 0.0)
               devLoc = MathAbs(emaLoc - bid) / bid * 100.0;

            // Veredicto replica a guarda final: EMA tem de estar a menos de
            // 25% do bid do proprio simbolo.
            string verGlob = "SEM_LEITURA";
            string verLoc  = "SEM_LEITURA";

            if(okGlob && emaGlob > 0.0 && devGlob <= SIG_TOL_PCT)
               verGlob = "OK";

            if(okLoc && emaLoc > 0.0 && devLoc <= SIG_TOL_PCT)
               verLoc = "OK";

            double deltaPct = 0.0;

            if(okGlob && okLoc && emaGlob > 0.0)
               deltaPct = (emaLoc - emaGlob) / emaGlob * 100.0;

            int    totalBarras = 0;
            double maxDevPct   = 0.0;
            int    foraBanda   = SigBarrasForaBanda(sLoc, sanasLoc, janela, totalBarras, maxDevPct);

            linhas++;
            descGlobTot += descGlob;
            descLocTot  += descLoc;
            foraTot     += foraBanda;

            if(verGlob != "OK")
               muteisGlob++;

            if(verLoc != "OK")
               muteisLoc++;

            if(MathAbs(deltaPct) > MathAbs(piorDelta))
              {
               piorDelta = deltaPct;
               piorSerie = symbol + " " + tfnome + " p=" + IntegerToString(periodo);
              }

            if(hOk)
               FileWrite(h, LinhaCsv(symbol, tfnome, periodo, copied, bid,
                                     descGlob, sanasGlob, descLoc, sanasLoc,
                                     emaGlob, emaLoc, devGlob, devLoc, deltaPct,
                                     foraBanda, totalBarras, maxDevPct, verGlob, verLoc));

            if(descGlob > 0 || descLoc > 0 || foraBanda > 0)
               Print("[MED] ", symbol, " ", tfnome, " p=", periodo,
                     " | copied=", copied,
                     " | ATUAL desc=", descGlob, "/", copied,
                     " ema=", DoubleToString(emaGlob, 5), " dev=", DoubleToString(devGlob, 2), "% [", verGlob, "]",
                     " | LOCAL desc=", descLoc, " ema=", DoubleToString(emaLoc, 5),
                     " dev=", DoubleToString(devLoc, 2), "% [", verLoc, "]",
                     " | delta=", DoubleToString(deltaPct, 2), "%",
                     " | barras com EMA fora da banda=", foraBanda, "/", totalBarras,
                     " | maxdev=", DoubleToString(maxDevPct, 2), "%");
           }
        }
     }

   if(hOk)
     {
      FileClose(h);
      Print("[MED] CSV escrito | ", InpCsvName);
     }

   Print("[MED] RESUMO | linhas=", linhas,
         " | descartes criterio ATUAL=", descGlobTot,
         " | descartes criterio LOCAL=", descLocTot,
         " | sem leitura ATUAL=", muteisGlob,
         " | sem leitura LOCAL=", muteisLoc,
         " | barras com EMA fora da banda=", foraTot,
         " | pior delta=", DoubleToString(piorDelta, 2), "% em ", piorSerie,
         " | grafico=", _Symbol);
  }
//+------------------------------------------------------------------+
