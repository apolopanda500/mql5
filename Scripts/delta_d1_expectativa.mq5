//+------------------------------------------------------------------+
//| delta_d1_expectativa.mq5                                          |
//| DELTA / ALFA - sonda de EXPECTATIVA. NAO NEGOCIA.                  |
//|                                                                    |
//| Pergunta: as entradas que SO existem por causa do D2' (a guarda    |
//| antiga recusava a leitura da EMA) tem retorno futuro melhor, igual |
//| ou pior do que as entradas que ja existiam com a guarda antiga?    |
//|                                                                    |
//| Retorno medido A FAVOR da direcao do sinal, em % do preco de       |
//| entrada (fecho da barra do sinal). Sem custos, sem spread, sem     |
//| stops: e uma medida BRUTA de expectativa direcional, nao um        |
//| backtest. A confirmacao MTF fica de fora pelo mesmo motivo da      |
//| sonda anterior: nao depende da guarda, so pode cortar dos dois     |
//| lados, logo nao distingue as classes que aqui se comparam.         |
//|                                                                    |
//| Sem CTrade, sem OrderSend, sem estado de conta. So leitura.        |
//+------------------------------------------------------------------+
#property copyright   "XAU_AI_PRO - DELTA"
#property version     "1.00"
#property description "Sonda read-only: retorno futuro das entradas SO-D2' vs entradas comuns."
#property script_show_inputs

input string InpSymbols  = "BTCUSD,ETHUSD,SOLUSD,XRPUSD,DOGEUSD,ADAUSD";
input string InpTf       = "D1";     // timeframe a medir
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
input string InpCsvName  = "Temp\\delta_d1_expectativa.csv";

// Horizontes medidos, em barras do timeframe escolhido.
#define NH 5
int HZ[NH] = {1, 3, 5, 10, 20};

//==================================================
// AMOSTRA GLOBAL (todas as entradas de todas as series)
//==================================================
int    gCount = 0;
int    gCls[];          // 0 = comum (as duas guardas aceitam)  1 = so-nova
int    gDir[];          // +1 BUY  -1 SELL
string gSym[];
string gDat[];
double gPre[];
double gRet[][NH];      // retorno % a favor do sinal; -999 = sem barra futura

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

void InverterDt(const datetime &src[], datetime &dst[], const int n)
{
   ArrayResize(dst, n);

   for(int i = 0; i < n; i++)
      dst[i] = src[n - 1 - i];
}

double Mediana(double &v[], const int qtd)
{
   if(qtd <= 0)
      return(0.0);

   double b[];
   ArrayResize(b, qtd);

   for(int i = 0; i < qtd; i++)
      b[i] = v[i];

   for(int i = 1; i < qtd; i++)
     {
      double x = b[i];
      int    j = i - 1;

      while(j >= 0 && b[j] > x)
        {
         b[j + 1] = b[j];
         j--;
        }

      b[j + 1] = x;
     }

   if((qtd % 2) == 1)
      return(b[qtd / 2]);

   return(0.5 * (b[qtd / 2 - 1] + b[qtd / 2]));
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
// REGISTO DE UMA ENTRADA
//==================================================
void Regista(const string sym, const string dat, const int dir, const int cls,
             const double preco, const double &ret[])
{
   int k = gCount;

   ArrayResize(gCls, k + 1);
   ArrayResize(gDir, k + 1);
   ArrayResize(gSym, k + 1);
   ArrayResize(gDat, k + 1);
   ArrayResize(gPre, k + 1);
   ArrayResize(gRet, k + 1);

   gCls[k] = cls;
   gDir[k] = dir;
   gSym[k] = sym;
   gDat[k] = dat;
   gPre[k] = preco;

   for(int j = 0; j < NH; j++)
      gRet[k][j] = ret[j];

   gCount = k + 1;
}

//==================================================
// AGREGACAO E ESCRITA DE UM BLOCO
//==================================================
void EscreveBloco(int fh, const string symFiltro, const bool filtrar)
{
   string clsNome[2] = {"comum", "so_nova"};

   for(int cl = 0; cl < 2; cl++)
      for(int d = 0; d < 2; d++)
        {
         int dir = (d == 0) ? 1 : -1;

         for(int j = 0; j < NH; j++)
           {
            double vals[];
            int    q      = 0;
            double soma   = 0.0;
            double pior   = 0.0;
            double melhor = 0.0;
            int    ac     = 0;

            for(int k = 0; k < gCount; k++)
              {
               if(gCls[k] != cl || gDir[k] != dir)
                  continue;

               if(filtrar && gSym[k] != symFiltro)
                  continue;

               double v = gRet[k][j];

               if(v <= -900.0)
                  continue;

               ArrayResize(vals, q + 1);
               vals[q] = v;
               q++;

               soma += v;

               if(v > 0.0)
                  ac++;

               if(q == 1)
                 {
                  pior   = v;
                  melhor = v;
                 }
               else
                 {
                  if(v < pior)
                     pior = v;

                  if(v > melhor)
                     melhor = v;
                 }
              }

            if(q <= 0)
               continue;

            double media = soma / q;
            double med   = Mediana(vals, q);
            double acP   = 100.0 * ac / q;

            FileWrite(fh, "AMOSTRA",
                      (filtrar ? symFiltro : "TOTAL"),
                      clsNome[cl],
                      (dir > 0 ? "BUY" : "SELL"),
                      IntegerToString(HZ[j]),
                      IntegerToString(q),
                      DoubleToString(media, 4),
                      DoubleToString(med, 4),
                      DoubleToString(acP, 2),
                      DoubleToString(pior, 4),
                      DoubleToString(melhor, 4));
           }
        }
}

//==================================================
// MAIN
//==================================================
void OnStart()
{
   string simbolos[];
   ENUM_TIMEFRAMES tf = PERIOD_CURRENT;

   if(SplitStr(InpSymbols, ",", simbolos) <= 0)
     {
      Print("[EXPECT] lista de simbolos vazia");
      return;
     }

   if(!TfFromString(InpTf, tf))
     {
      Print("[EXPECT] timeframe invalido | ", InpTf);
      return;
     }

   int fh = FileOpen(InpCsvName, FILE_WRITE | FILE_CSV | FILE_ANSI, ';');

   if(fh == INVALID_HANDLE)
     {
      Print("[EXPECT] ERRO ao abrir CSV | erro=", GetLastError());
      return;
     }

   FileWrite(fh, "bloco", "symbol", "classe", "direcao", "horizonte", "n",
             "media_pct", "mediana_pct", "acerto_pct", "pior_pct", "melhor_pct");

   Print("[EXPECT] inicio | simbolos=", ArraySize(simbolos), " | tf=", InpTf,
         " | barras=", InpBars, " | fast=", InpFast, " | slow=", InpSlow);

   int nSeries = 0;

   for(int s = 0; s < ArraySize(simbolos); s++)
     {
      string sym = simbolos[s];

      if(!SymbolSelect(sym, true))
        {
         Print("[EXPECT] simbolo indisponivel | ", sym);
         continue;
        }

      double cSer[];
      ArraySetAsSeries(cSer, true);

      int nc = CopyClose(sym, tf, 0, InpBars, cSer);

      if(nc < InpSlow + 40)
        {
         Print("[EXPECT] dados curtos | ", sym, " ", InpTf, " | copiadas=", nc);
         continue;
        }

      int hRsi = iRSI(sym, tf, InpRsi, PRICE_CLOSE);

      if(hRsi == INVALID_HANDLE)
        {
         Print("[EXPECT] sem handle RSI | ", sym);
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
         Print("[EXPECT] RSI indisponivel | ", sym, " | copiou=", nr);
         continue;
        }

      datetime tSer[];
      ArraySetAsSeries(tSer, true);

      int nt = CopyTime(sym, tf, 0, InpBars, tSer);

      if(nt <= 0)
        {
         Print("[EXPECT] tempo indisponivel | ", sym, " | copiou=", nt);
         continue;
        }

      int n = (int)MathMin((double)MathMin((double)nc, (double)nr), (double)nt);

      double   c[];
      double   r[];
      datetime t[];

      Inverter(cSer, c, n);
      Inverter(rSer, r, n);
      InverterDt(tSer, t, n);

      double emaF[];
      double emaS[];

      if(!EmaSeries(c, n, InpFast, emaF) || !EmaSeries(c, n, InpSlow, emaS))
        {
         Print("[EXPECT] EMA falhou | ", sym);
         continue;
        }

      int antes = gCount;

      for(int i = InpSlow - 1; i <= n - 2; i++)
        {
         double preco = c[i];

         if(preco <= 0.0)
            continue;

         double medF = MedianaFatia(c, i - InpFast + 1, InpFast);
         double medS = MedianaFatia(c, i - InpSlow + 1, InpSlow);

         bool velhaOK = !(LixoVelha(emaF[i], preco) || LixoVelha(emaS[i], preco));
         bool novaOK  = !(LixoNova(emaF[i], preco, medF) || LixoNova(emaS[i], preco, medS));

         if(!novaOK)
            continue;

         int sl = 0;

         if(emaF[i] > emaS[i] && r[i] < InpRsiBuy && r[i] > r[i - 1])
            sl = 1;
         else
            if(emaF[i] < emaS[i] && r[i] > InpRsiSell && r[i] < r[i - 1])
               sl = -1;

         if(sl == 0)
            continue;

         double ret[NH];

         for(int j = 0; j < NH; j++)
           {
            int k = i + HZ[j];

            if(k > n - 1)
              {
               ret[j] = -999.0;
               continue;
              }

            ret[j] = sl * (c[k] - preco) / preco * 100.0;
           }

         Regista(sym, TimeToString(t[i], TIME_DATE), sl, (velhaOK ? 0 : 1), preco, ret);
        }

      int comuns  = 0;
      int soNovas = 0;

      for(int k = antes; k < gCount; k++)
        {
         if(gCls[k] == 0)
            comuns++;
         else
            soNovas++;
        }

      Print("[EXPECT] ", sym, " ", InpTf,
            " | copiadas=", nc, " | entradas comuns=", comuns,
            " | entradas so-nova=", soNovas);

      nSeries++;
     }

   // Bloco por simbolo, depois o total.
   for(int s = 0; s < ArraySize(simbolos); s++)
      EscreveBloco(fh, simbolos[s], true);

   EscreveBloco(fh, "", false);

   // Detalhe: uma linha por entrada so-nova (as que o D2' trouxe).
   for(int k = 0; k < gCount; k++)
     {
      if(gCls[k] != 1)
         continue;

      string linha = StringFormat("DETALHE;%s;%s;%s;%s;%.8f",
                                  gSym[k], gDat[k],
                                  (gDir[k] > 0 ? "BUY" : "SELL"), "so_nova", gPre[k]);

      for(int j = 0; j < NH; j++)
        {
         if(gRet[k][j] <= -900.0)
            linha += ";";
         else
            linha += ";" + DoubleToString(gRet[k][j], 4);
        }

      FileWrite(fh, linha);
     }

   FileClose(fh);

   int totComuns  = 0;
   int totSoNovas = 0;

   for(int k = 0; k < gCount; k++)
     {
      if(gCls[k] == 0)
         totComuns++;
      else
         totSoNovas++;
     }

   Print("[EXPECT] FIM | series=", nSeries,
         " | entradas comuns=", totComuns,
         " | entradas so-nova=", totSoNovas);
   Print("[EXPECT] CSV=", InpCsvName);
}
//+------------------------------------------------------------------+
