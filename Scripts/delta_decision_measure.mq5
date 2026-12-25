//+------------------------------------------------------------------+
//| delta_decision_measure.mq5                                       |
//| DELTA / ALFA - sonda de LEITURA + DECISAO. NAO NEGOCIA.           |
//|                                                                  |
//| Compara, barra fechada a barra fechada, o que a guarda D2 antiga  |
//| (|EMA - preco| / preco > 25%) e a guarda D2' (mediana da janela   |
//| em [0,25x ; 4x] + bid com folga de 4x) fazem a DECISAO da regra:  |
//|   BUY  : fast[1] > slow[1] && rsi[1] < 45 && rsi[1] > rsi[2]      |
//|   SELL : fast[1] < slow[1] && rsi[1] > 55 && rsi[1] < rsi[2]      |
//|                                                                  |
//| Sem CTrade, sem OrderSend, sem estado de conta. So leitura.       |
//| A decisao e contada ANTES da confirmacao MTF (M15 EMA20/EMA50),   |
//| porque a MTF nao depende da guarda: o delta aqui medido e o       |
//| MAXIMO possivel, e a MTF so pode reduzir os dois lados.           |
//+------------------------------------------------------------------+
#property copyright   "XAU_AI_PRO - DELTA"
#property version     "1.00"
#property description "Sonda de LEITURA + DECISAO (read-only): D2 (25% do bid) vs D2' (mediana + bid 4x)."
#property script_show_inputs

input string InpSymbols  = "BTCUSD,ETHUSD,SOLUSD,XRPUSD,DOGEUSD,ADAUSD,GOLD";
input string InpTfs      = "M15,H1,H4,D1";
input int    InpBars     = 810;      // barras pedidas ao terminal
input int    InpFast     = 50;       // FastEMA do EA
input int    InpSlow     = 200;      // SlowEMA do EA
input int    InpRsi      = 14;       // RSIPeriod do EA
input double InpRsiBuy   = 45.0;     // RSIPullbackBuy
input double InpRsiSell  = 55.0;     // RSIPullbackSell
input double InpVelhaTol = 0.25;     // guarda D2 antiga: |EMA-preco|/preco
input double InpNovoLo   = 0.25;     // guarda D2': EMA < 0,25x mediana
input double InpNovoHi   = 4.0;      // guarda D2': EMA > 4x mediana
input double InpNovoBid  = 4.0;      // guarda D2': EMA a mais de 4x do preco
input string InpCsvName  = "Temp\\delta_decision_measure.csv";

//==================================================
// UTILITARIOS
//==================================================
int SplitStr(const string s, const string sep, string &out[])
{
   ArrayResize(out, 0);

   string t = s;
   int    p = 0;
   int    n = 0;

   while(true)
     {
      int    idx  = StringFind(t, sep, p);
      string part = (idx < 0) ? StringSubstr(t, p) : StringSubstr(t, p, idx - p);

      StringTrimLeft(part);
      StringTrimRight(part);

      if(StringLen(part) > 0)
        {
         ArrayResize(out, n + 1);
         out[n] = part;
         n++;
        }

      if(idx < 0)
         break;

      p = idx + StringLen(sep);
     }

   return(n);
}

bool TfFromString(const string s, ENUM_TIMEFRAMES &tf)
{
   if(s == "M1")  { tf = PERIOD_M1;  return(true); }
   if(s == "M5")  { tf = PERIOD_M5;  return(true); }
   if(s == "M15") { tf = PERIOD_M15; return(true); }
   if(s == "M30") { tf = PERIOD_M30; return(true); }
   if(s == "H1")  { tf = PERIOD_H1;  return(true); }
   if(s == "H4")  { tf = PERIOD_H4;  return(true); }
   if(s == "D1")  { tf = PERIOD_D1;  return(true); }
   if(s == "W1")  { tf = PERIOD_W1;  return(true); }

   return(false);
}

void Inverter(const double &src[], double &dst[], const int n)
{
   ArrayResize(dst, n);

   for(int i = 0; i < n; i++)
      dst[i] = src[n - 1 - i];
}

//==================================================
// MEDIANA POR FATIA  (a mesma forma do P1.3736)
//==================================================
double MedianaFatia(double &v[], const int ini, const int qtd)
{
   if(qtd <= 0 || ini < 0)
      return(0.0);

   int total = ArraySize(v);

   if(ini + qtd > total)
      return(0.0);

   double buf[];
   ArrayResize(buf, qtd);

   int cnt = 0;

   for(int k = ini; k < ini + qtd; k++)
      if(v[k] > 0.0)
        {
         buf[cnt] = v[k];
         cnt++;
        }

   if(cnt <= 0)
      return(0.0);

   for(int i = 1; i < cnt; i++)
     {
      double x = buf[i];
      int    j = i - 1;

      while(j >= 0 && buf[j] > x)
        {
         buf[j + 1] = buf[j];
         j--;
        }

      buf[j + 1] = x;
     }

   if((cnt % 2) == 1)
      return(buf[cnt / 2]);

   return(0.5 * (buf[cnt / 2 - 1] + buf[cnt / 2]));
}

//==================================================
// EMA  (semente SMA das primeiras 'periodo' velas, k = 2/(n+1))
//==================================================
bool EmaSeries(double &fechos[], const int n, const int periodo, double &ema[])
{
   if(n <= periodo || periodo < 2)
      return(false);

   ArrayResize(ema, n);
   ArrayInitialize(ema, 0.0);

   double soma = 0.0;

   for(int c = 0; c < periodo; c++)
      soma += fechos[c];

   double k = 2.0 / (periodo + 1.0);
   double v = soma / periodo;

   ema[periodo - 1] = v;

   for(int c = periodo; c < n; c++)
     {
      v = fechos[c] * k + v * (1.0 - k);
      ema[c] = v;
     }

   return(true);
}

//==================================================
// AS DUAS GUARDAS
//==================================================
bool LixoVelha(const double ema, const double preco)
{
   if(ema <= 0.0 || preco <= 0.0)
      return(true);

   return((MathAbs(ema - preco) / preco) > InpVelhaTol);
}

bool LixoNova(const double ema, const double preco, const double med)
{
   if(ema <= 0.0)
      return(true);

   if(med > 0.0 && (ema < med * InpNovoLo || ema > med * InpNovoHi))
      return(true);

   if(preco > 0.0 && (MathAbs(ema - preco) / preco) > InpNovoBid)
      return(true);

   return(false);
}

//==================================================
// MAIN
//==================================================
void OnStart()
{
   string simbolos[];
   string tfs[];

   if(SplitStr(InpSymbols, ",", simbolos) <= 0)
     {
      Print("[SONDA] lista de simbolos vazia");
      return;
     }

   if(SplitStr(InpTfs, ",", tfs) <= 0)
     {
      Print("[SONDA] lista de timeframes vazia");
      return;
     }

   int fh = FileOpen(InpCsvName, FILE_WRITE | FILE_CSV | FILE_ANSI, ';');

   if(fh == INVALID_HANDLE)
     {
      Print("[SONDA] ERRO ao abrir CSV | erro=", GetLastError());
      return;
     }

   FileWrite(fh,
             "symbol", "tf", "copiadas", "avaliadas",
             "velha_sem_leitura", "nova_sem_leitura", "so_nova_recusa",
             "buy_velha", "sell_velha", "buy_nova", "sell_nova",
             "entradas_velha", "entradas_nova", "delta_entradas", "veredicto");

   long totCop     = 0;
   long totAval    = 0;
   long totVelhaSL = 0;
   long totNovaSL  = 0;
   long totSoNova  = 0;
   long totBuyV    = 0;
   long totSellV   = 0;
   long totBuyN    = 0;
   long totSellN   = 0;
   int  nSeries    = 0;

   Print("[SONDA] inicio | simbolos=", ArraySize(simbolos), " | tfs=", ArraySize(tfs),
         " | fast=", InpFast, " | slow=", InpSlow, " | rsi=", InpRsi);

   for(int s = 0; s < ArraySize(simbolos); s++)
     {
      string sym = simbolos[s];

      if(!SymbolSelect(sym, true))
        {
         Print("[SONDA] simbolo indisponivel | ", sym);
         continue;
        }

      for(int t = 0; t < ArraySize(tfs); t++)
        {
         ENUM_TIMEFRAMES tf = PERIOD_CURRENT;

         if(!TfFromString(tfs[t], tf))
           {
            Print("[SONDA] tf invalido | ", tfs[t]);
            continue;
           }

         double cSer[];
         ArraySetAsSeries(cSer, true);

         int nc = CopyClose(sym, tf, 0, InpBars, cSer);

         if(nc < InpSlow + 40)
           {
            Print("[SONDA] dados curtos | ", sym, " ", tfs[t], " | copiadas=", nc);
            continue;
           }

         int hRsi = iRSI(sym, tf, InpRsi, PRICE_CLOSE);

         if(hRsi == INVALID_HANDLE)
           {
            Print("[SONDA] sem handle RSI | ", sym, " ", tfs[t]);
            continue;
           }

         double rSer[];
         ArraySetAsSeries(rSer, true);

         int nr = -1;

         for(int tenta = 0; tenta < 40; tenta++)
           {
            nr = CopyBuffer(hRsi, 0, 0, InpBars, rSer);

            if(nr > 0)
               break;

            Sleep(50);
           }

         IndicatorRelease(hRsi);

         if(nr <= 0)
           {
            Print("[SONDA] RSI indisponivel | ", sym, " ", tfs[t], " | copiou=", nr);
            continue;
           }

         int n = (int)MathMin((double)nc, (double)nr);

         double c[];
         double r[];

         Inverter(cSer, c, n);
         Inverter(rSer, r, n);

         double emaF[];
         double emaS[];

         if(!EmaSeries(c, n, InpFast, emaF) || !EmaSeries(c, n, InpSlow, emaS))
           {
            Print("[SONDA] EMA falhou | ", sym, " ", tfs[t]);
            continue;
           }

         // Barra 0 (serie) = a formar. Em ordem cronologica o ultimo indice
         // (n-1) e a barra a formar; a ultima FECHADA e n-2.
         int i0 = InpSlow - 1;

         long avaliadas  = 0;
         long velhaSL    = 0;
         long novaSL     = 0;
         long soNova     = 0;
         long buyV       = 0;
         long sellV      = 0;
         long buyN       = 0;
         long sellN      = 0;
         long neutrasV   = 0;
         long neutrasN   = 0;

         for(int i = i0; i <= n - 2; i++)
           {
            double preco = c[i];

            if(preco <= 0.0)
               continue;

            avaliadas++;

            double medF = MedianaFatia(c, i - InpFast + 1, InpFast);
            double medS = MedianaFatia(c, i - InpSlow + 1, InpSlow);

            bool vFast = LixoVelha(emaF[i], preco);
            bool vSlow = LixoVelha(emaS[i], preco);
            bool nFast = LixoNova(emaF[i], preco, medF);
            bool nSlow = LixoNova(emaS[i], preco, medS);

            bool velhaOK = !(vFast || vSlow);
            bool novaOK  = !(nFast || nSlow);

            if(!velhaOK)
               velhaSL++;

            if(!novaOK)
               novaSL++;

            if(!novaOK && velhaOK)
               soNova++;

            if(velhaOK)
              {
               int sl = 0;

               if(emaF[i] > emaS[i] && r[i] < InpRsiBuy && r[i] > r[i - 1])
                  sl = 1;
               else
                  if(emaF[i] < emaS[i] && r[i] > InpRsiSell && r[i] < r[i - 1])
                     sl = -1;

               if(sl == 1)
                  buyV++;
               else
                  if(sl == -1)
                     sellV++;
                  else
                     neutrasV++;
              }

            if(novaOK)
              {
               int sl = 0;

               if(emaF[i] > emaS[i] && r[i] < InpRsiBuy && r[i] > r[i - 1])
                  sl = 1;
               else
                  if(emaF[i] < emaS[i] && r[i] > InpRsiSell && r[i] < r[i - 1])
                     sl = -1;

               if(sl == 1)
                  buyN++;
               else
                  if(sl == -1)
                     sellN++;
               else
                  neutrasN++;
              }
           }

         long entV = buyV + sellV;
         long entN = buyN + sellN;
         long delta = entN - entV;

         string veredicto = "IGUAL";

         if(delta != 0)
            veredicto = "MUDA_ENTRADAS";
         else
            if(novaSL < velhaSL)
               veredicto = "SO_LEITURA";

         FileWrite(fh,
                   sym, tfs[t],
                   IntegerToString(nc), IntegerToString(avaliadas),
                   IntegerToString(velhaSL), IntegerToString(novaSL), IntegerToString(soNova),
                   IntegerToString(buyV), IntegerToString(sellV),
                   IntegerToString(buyN), IntegerToString(sellN),
                   IntegerToString(entV), IntegerToString(entN),
                   IntegerToString(delta), veredicto);

         Print("[SONDA] ", sym, " ", tfs[t],
               " | copiadas=", nc, " | avaliadas=", avaliadas,
               " | semLeitura velha=", velhaSL, " nova=", novaSL,
               " | soNovaRecusa=", soNova,
               " | entradas velha=", entV, " (B", buyV, "/S", sellV, ")",
               " nova=", entN, " (B", buyN, "/S", sellN, ")",
               " | delta=", delta, " | ", veredicto);

         totCop     += nc;
         totAval    += avaliadas;
         totVelhaSL += velhaSL;
         totNovaSL  += novaSL;
         totSoNova  += soNova;
         totBuyV    += buyV;
         totSellV   += sellV;
         totBuyN    += buyN;
         totSellN   += sellN;
         nSeries++;
        }
     }

   long totEntV = totBuyV + totSellV;
   long totEntN = totBuyN + totSellN;

   FileWrite(fh,
             "TOTAL", "", "", IntegerToString(totAval),
             IntegerToString(totVelhaSL), IntegerToString(totNovaSL), IntegerToString(totSoNova),
             IntegerToString(totBuyV), IntegerToString(totSellV),
             IntegerToString(totBuyN), IntegerToString(totSellN),
             IntegerToString(totEntV), IntegerToString(totEntN),
             IntegerToString(totEntN - totEntV), "series=" + IntegerToString(nSeries));

   FileClose(fh);

   Print("[SONDA] FIM | series=", nSeries,
         " | barras=", totAval,
         " | semLeitura velha=", totVelhaSL, " nova=", totNovaSL,
         " | soNovaRecusa=", totSoNova,
         " | entradas velha=", totEntV, " (B", totBuyV, "/S", totSellV, ")",
         " nova=", totEntN, " (B", totBuyN, "/S", totSellN, ")",
         " | delta=", totEntN - totEntV);
   Print("[SONDA] CSV=", InpCsvName);
}
//+------------------------------------------------------------------+
