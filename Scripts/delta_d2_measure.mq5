//+------------------------------------------------------------------+
//| delta_d2_measure.mq5                                             |
//| EQUIPE ALFA/DELTA - sonda de LEITURA (nao negocia, nao altera EA)|
//|                                                                  |
//| Mede a guarda D2 do Core/SignalCore.mqh: a comparacao            |
//|   |EMA - bid| / bid > 0.25   => "SEM LEITURA"                    |
//|                                                                  |
//| Pergunta: quantas barras LEGITIMAS essa guarda recusa, e se a    |
//| alternativa proposta (EMA contra a MEDIANA DA PROPRIA JANELA em  |
//| [med*0.25, med*4]) continua a apanhar o caso de escala errada.   |
//|                                                                  |
//| Nao abre ordem, nao toca em ficheiros do EA. Escreve um CSV.     |
//+------------------------------------------------------------------+
#property copyright "equipe ALFA-DELTA"
#property version   "1.00"
#property description "Sonda D2: guarda 25% contra o bid vs mediana da janela"

input string InpSymbols = "BTCUSD,ETHUSD,SOLUSD,XRPUSD,DOGEUSD,ADAUSD,GOLD";
input string InpTfs     = "M15,H1,H4,D1";
input string InpPeriods = "50,200";
input double InpTolFac  = 0.25;   // guarda A: |EMA-bid|/bid > 25%
input double InpMedLo   = 0.25;   // guarda B: EMA < mediana * 0.25
input double InpMedHi   = 4.0;    // guarda B: EMA > mediana * 4.0
input int    InjBars    = 7;      // barras contiguas corrompidas no teste
input double InjFac     = 1000.0; // fator da corrupcao injetada
input string InpCsvName = "Temp\\delta_d2_measure.csv";

//--- utilitarios ---------------------------------------------------
double MedianaDe(double &v[], const int n)
  {
   if(n <= 0)
      return(0.0);

   double b[];
   ArrayResize(b, n);
   for(int i = 0; i < n; i++)
      b[i] = v[i];

   // insertion sort (n <= 200)
   for(int i = 1; i < n; i++)
     {
      double x = b[i];
      int j = i - 1;
      while(j >= 0 && b[j] > x)
        {
         b[j + 1] = b[j];
         j--;
        }
      b[j + 1] = x;
     }

   if((n % 2) == 1)
      return(b[n / 2]);

   return(0.5 * (b[n / 2 - 1] + b[n / 2]));
  }

//--- EMA com semente SMA, devolve todas as barras em ema[] ----------
bool EmaSobre(double &fechos[], const int n, const int periodo, double &ema[])
  {
   if(n < periodo + 1 || periodo < 2)
      return(false);

   ArrayResize(ema, n);
   for(int i = 0; i < n; i++)
      ema[i] = 0.0;

   double soma = 0.0;
   for(int i = 0; i < periodo; i++)
      soma += fechos[i];
   double prev = soma / periodo;
   ema[periodo - 1] = prev;

   double k = 2.0 / (periodo + 1.0);
   for(int i = periodo; i < n; i++)
     {
      prev = fechos[i] * k + prev * (1.0 - k);
      ema[i] = prev;
     }

   return(true);
  }

int TfDe(const string s)
  {
   if(s == "M1")  return(PERIOD_M1);
   if(s == "M5")  return(PERIOD_M5);
   if(s == "M15") return(PERIOD_M15);
   if(s == "M30") return(PERIOD_M30);
   if(s == "H1")  return(PERIOD_H1);
   if(s == "H4")  return(PERIOD_H4);
   if(s == "D1")  return(PERIOD_D1);
   if(s == "W1")  return(PERIOD_W1);
   return(0);
  }

//+------------------------------------------------------------------+
void OnStart()
  {
   string simb[];
   int nS = StringSplit(InpSymbols, ',', simb);

   string tfs[];
   int nT = StringSplit(InpTfs, ',', tfs);

   string pers[];
   int nP = StringSplit(InpPeriods, ',', pers);

   int h = FileOpen(InpCsvName, FILE_WRITE | FILE_TXT | FILE_ANSI);
   if(h == INVALID_HANDLE)
     {
      Print("[D2] CSV RECUSADO | erro=", GetLastError());
      return;
     }

   FileWrite(h, "symbol;tf;periodo;copiadas;barras;bid;ema_last;med_last;dev_bid_pct;dev_med_pct;"
                "fora_A;fora_B;fora_ambos;fora_so_A;fora_so_B;inj_A;inj_B;veredicto");

   int totForaA = 0, totForaB = 0, totBarras = 0;
   int totInjA  = 0, totInjB  = 0, totSeries = 0;
   int seriesA_ok = 0, seriesB_ok = 0;

   for(int s = 0; s < nS; s++)
     {
      string sym = simb[s];
      if(!SymbolSelect(sym, true))
        {
         Print("[D2] simbolo indisponivel | ", sym);
         continue;
        }

      for(int t = 0; t < nT; t++)
        {
         ENUM_TIMEFRAMES tf = (ENUM_TIMEFRAMES)TfDe(tfs[t]);
         if(tf == 0)
            continue;

         for(int p = 0; p < nP; p++)
           {
            int periodo = (int)StringToInteger(pers[p]);
            if(periodo < 2)
               continue;

            int precisos = periodo * 4 + 10;
            if(precisos > 1200)
               precisos = 1200;

            double fechos[];
            ArraySetAsSeries(fechos, false);
            int copiadas = CopyClose(sym, tf, 0, precisos, fechos);

            if(copiadas < periodo + 3)
              {
               Print("[D2] serie curta | ", sym, " ", tfs[t], " p=", periodo, " copiadas=", copiadas);
               continue;
              }

            double ema[];
            if(!EmaSobre(fechos, copiadas, periodo, ema))
               continue;

            double bid = SymbolInfoDouble(sym, SYMBOL_BID);
            if(bid <= 0.0)
               bid = fechos[copiadas - 1];

            int foraA = 0, foraB = 0, ambos = 0, soA = 0, soB = 0;
            int barras = 0;

            double janela[];
            ArrayResize(janela, periodo);

            for(int c = periodo - 1; c < copiadas; c++)
              {
               if(ema[c] <= 0.0 || fechos[c] <= 0.0)
                  continue;

               // mediana da janela que termina nesta barra
               for(int j = 0; j < periodo; j++)
                  janela[j] = fechos[c - periodo + 1 + j];
               double med = MedianaDe(janela, periodo);
               if(med <= 0.0)
                  continue;

               barras++;

               bool a = (MathAbs(ema[c] - fechos[c]) / fechos[c]) > InpTolFac;
               bool b = (ema[c] < med * InpMedLo) || (ema[c] > med * InpMedHi);

               if(a) foraA++;
               if(b) foraB++;
               if(a && b) ambos++;
               if(a && !b) soA++;
               if(!a && b) soB++;
              }

            //--- teste de injecao: bloco contiguo corrompido dentro da janela
            double corr[];
            ArrayResize(corr, copiadas);
            for(int i = 0; i < copiadas; i++)
               corr[i] = fechos[i];

            int fimInj = copiadas - 4;
            int iniInj = fimInj - InjBars + 1;
            if(iniInj < copiadas - periodo)
               iniInj = copiadas - periodo;
            for(int i = iniInj; i <= fimInj && i < copiadas; i++)
               corr[i] = corr[i] * InjFac;

            double emaCorr[];
            bool injA = false, injB = false;

            if(EmaSobre(corr, copiadas, periodo, emaCorr))
              {
               double emaC = emaCorr[copiadas - 1];
               double real = fechos[copiadas - 1];

               for(int j = 0; j < periodo; j++)
                  janela[j] = corr[copiadas - periodo + j];
               double medCorr = MedianaDe(janela, periodo);

               injA = (emaC <= 0.0 || real <= 0.0 || (MathAbs(emaC - real) / real) > InpTolFac);
               injB = (emaC <= 0.0 || medCorr <= 0.0 || emaC < medCorr * InpMedLo || emaC > medCorr * InpMedHi);
              }

            //--- mediana de referencia da ultima barra
            for(int j = 0; j < periodo; j++)
               janela[j] = fechos[copiadas - periodo + j];
            double medLast = MedianaDe(janela, periodo);
            double emaLast = ema[copiadas - 1];
            double realLast = fechos[copiadas - 1];

            double devBid = (realLast > 0.0) ? 100.0 * (emaLast - realLast) / realLast : 0.0;
            double devMed = (medLast > 0.0) ? 100.0 * (emaLast - medLast) / medLast : 0.0;

            string veredicto = "OK";
            if(emaLast <= 0.0 || (MathAbs(emaLast - realLast) / realLast) > InpTolFac)
               veredicto = "BLOQUEIA";

            FileWrite(h, sym + ";" + tfs[t] + ";" + IntegerToString(periodo) + ";" +
                      IntegerToString(copiadas) + ";" + IntegerToString(barras) + ";" +
                      DoubleToString(bid, 5) + ";" + DoubleToString(emaLast, 5) + ";" +
                      DoubleToString(medLast, 5) + ";" + DoubleToString(devBid, 2) + ";" +
                      DoubleToString(devMed, 2) + ";" +
                      IntegerToString(foraA) + ";" + IntegerToString(foraB) + ";" +
                      IntegerToString(ambos) + ";" + IntegerToString(soA) + ";" +
                      IntegerToString(soB) + ";" +
                      (injA ? "1" : "0") + ";" + (injB ? "1" : "0") + ";" + veredicto);

            totForaA += foraA;
            totForaB += foraB;
            totBarras += barras;
            totSeries++;
            if(injA) totInjA++;
            if(injB) totInjB++;
            if(barras > 0 && foraA == 0) seriesA_ok++;
            if(barras > 0 && foraB == 0) seriesB_ok++;
           }
        }
     }

   FileWrite(h, "TOTAL;;;;" + IntegerToString(totBarras) + ";;;;;;;" +
             IntegerToString(totForaA) + ";" + IntegerToString(totForaB) + ";;;;" +
             IntegerToString(totInjA) + ";" + IntegerToString(totInjB) + ";series=" + IntegerToString(totSeries));

   FileClose(h);

   Print("[D2] FIM | series=", totSeries,
         " | barras=", totBarras,
         " | fora_A=", totForaA,
         " | fora_B=", totForaB,
         " | injecao_apanhada_A=", totInjA,
         " | injecao_apanhada_B=", totInjB,
         " | series_sem_A=", seriesA_ok,
         " | series_sem_B=", seriesB_ok);
  }
//+------------------------------------------------------------------+
