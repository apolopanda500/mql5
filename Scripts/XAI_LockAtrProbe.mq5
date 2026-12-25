//+------------------------------------------------------------------+
//|                                            XAI_LockAtrProbe.mq5  |
//|   Sonda de diagnostico (SOMENTE LEITURA - nao negoceia nada)     |
//|                                                                  |
//|   P1.3662 - responde a duas perguntas de medicao:                |
//|                                                                  |
//|   (1) QUAL RELOGIO USA GlobalVariableTime()?                     |
//|       EventLock.mqh calcula a idade do lock com                   |
//|         TimeCurrent() - GlobalVariableTime(nome) > TTL           |
//|       Se os dois relogios nao forem o MESMO, a idade sai sempre   |
//|       acima do TTL e TODA instancia a espera rouba o lock a quem  |
//|       o detem -> dois escritores no mesmo offset do CSV.          |
//|       Aqui imprimem-se os tres relogios lado a lado.              |
//|                                                                  |
//|   (2) O ATR DO HANDLE E O DA SERIE MEDEM A MESMA COISA?          |
//|       O EA compara CopyBuffer(handle,0,0,1) (barra em formacao)   |
//|       com ATRFromRates (janela de 290 barras terminada na MESMA   |
//|       barra em formacao). Se ambos medirem a mesma barra, o       |
//|       desvio de 12-25% nao pode ser diferenca de shift: e outra   |
//|       coisa. Aqui imprimem-se handle[0..2] e tres variantes do    |
//|       calculo da serie (com formacao, sem formacao, janela        |
//|       so de barras fechadas).                                     |
//|                                                                  |
//|   Nao abre ordens, nao altera inputs, nao escreve ficheiros.      |
//+------------------------------------------------------------------+
#property script_show_inputs
#property version   "1.00"
#property strict

input string InpSymbols = "EURUSD,GOLD,Nvidia,BTCUSD,ETHUSD"; // simbolos a medir (virgula)
input int    InpAtrPeriod = 14;                               // periodo do ATR

//+------------------------------------------------------------------+
// ATR de Wilder sobre a serie do proprio simbolo, replicando
// Indicators/VolatilityFilter.mqh ATRFromRates (saneamento incluido).
// shiftBase = 0 -> inclui a barra em formacao (indice copied-1)
// shiftBase = 1 -> começa na primeira barra fechada
//+------------------------------------------------------------------+
double AtrDaSerie(const string symbol,
                  const ENUM_TIMEFRAMES tf,
                  const int period,
                  const int shiftBase,
                  const double tolPct)
{
   if(period < 1)
      return 0.0;

   int need = period * 20 + 10;

   MqlRates rates[];
   int copied = CopyRates(symbol, tf, shiftBase, need, rates);

   if(copied < period + 2)
      return 0.0;

   double refSaneio = SymbolInfoDouble(symbol, SYMBOL_BID);

   if(refSaneio <= 0.0)
      refSaneio = rates[copied - 1].close;

   double lo = refSaneio * (1.0 - tolPct / 100.0);
   double hi = refSaneio * (1.0 + tolPct / 100.0);

   int sanas = 0;

   for(int i = 0; i < copied; i++)
     {
      if(rates[i].high < lo || rates[i].low > hi ||
         rates[i].close < lo || rates[i].close > hi ||
         rates[i].high < rates[i].low)
         continue;

      rates[sanas].high  = rates[i].high;
      rates[sanas].low   = rates[i].low;
      rates[sanas].close = rates[i].close;
      sanas++;
     }

   if(sanas < period + 2)
      return 0.0;

   double soma = 0.0;

   for(int i = 1; i <= period; i++)
     {
      double fechoAnterior = rates[i - 1].close;
      double tr = MathMax(rates[i].high - rates[i].low,
                          MathMax(MathAbs(rates[i].high - fechoAnterior),
                                  MathAbs(rates[i].low - fechoAnterior)));
      soma += tr;
     }

   double atr = soma / (double)period;

   for(int i = period + 1; i < sanas; i++)
     {
      double fechoAnterior = rates[i - 1].close;
      double tr = MathMax(rates[i].high - rates[i].low,
                          MathMax(MathAbs(rates[i].high - fechoAnterior),
                                  MathAbs(rates[i].low - fechoAnterior)));
      atr = (atr * (period - 1) + tr) / (double)period;
     }

   return atr;
}

//+------------------------------------------------------------------+
void SondaRelogio()
{
   string nome = "XAI_PRO_CLOCK_PROBE_TMP";

   GlobalVariableDel(nome);
   GlobalVariableSet(nome, 12345.0);

   datetime gvt = GlobalVariableTime(nome);
   datetime tc  = TimeCurrent();
   datetime tl  = TimeLocal();

   long dTc = (long)tc - (long)gvt;
   long dTl = (long)tl - (long)gvt;

   string relogio = "NENHUM";

   if(MathAbs(dTc) <= 2)
      relogio = "SERVER(TimeCurrent)";

   if(MathAbs(dTl) <= 2)
      relogio = (relogio == "SERVER(TimeCurrent)" ? "AMBOS" : "LOCAL(TimeLocal)");

   Print("[PROBE-CLOCK] gvt=", TimeToString(gvt, TIME_DATE | TIME_SECONDS),
         " | TimeCurrent=", TimeToString(tc, TIME_DATE | TIME_SECONDS),
         " | TimeLocal=", TimeToString(tl, TIME_DATE | TIME_SECONDS),
         " | TimeCurrent-gvt=", IntegerToString(dTc), "s",
         " | TimeLocal-gvt=", IntegerToString(dTl), "s",
         " | relogio=", relogio,
         " | idade_que_o_EventLock_calcula=", IntegerToString(dTc), "s");

   GlobalVariableDel(nome);
}

//+------------------------------------------------------------------+
void SondaAtr(const string symbol, const int period)
{
   int digits = (int)SymbolInfoInteger(symbol, SYMBOL_DIGITS);

   if(digits <= 0)
      digits = _Digits;

   int handle = iATR(symbol, (ENUM_TIMEFRAMES)Period(), period);

   if(handle == INVALID_HANDLE)
     {
      Print("[PROBE-ATR] ", symbol, " | SEM HANDLE | erro=", IntegerToString(GetLastError()));
      return;
     }

   // deixa aquecer sem bloquear: so tenta ler
   double buf[];
   ArraySetAsSeries(buf, true);
   int copiado = CopyBuffer(handle, 0, 0, 3, buf);

   double h0 = (copiado > 0 ? buf[0] : 0.0);
   double h1 = (copiado > 1 ? buf[1] : 0.0);
   double h2 = (copiado > 2 ? buf[2] : 0.0);

   double serieComFormacao = AtrDaSerie(symbol, (ENUM_TIMEFRAMES)Period(), period, 0, 25.0);
   double serieSemFormacao = AtrDaSerie(symbol, (ENUM_TIMEFRAMES)Period(), period, 1, 25.0);

   double razaoCom  = (serieComFormacao > 0.0 ? h0 / serieComFormacao : 0.0);
   double razaoSem  = (serieSemFormacao > 0.0 ? h0 / serieSemFormacao : 0.0);

   Print("[PROBE-ATR] ", symbol, " | tf=", EnumToString((ENUM_TIMEFRAMES)Period()),
         " | period=", IntegerToString(period),
         " | bid=", DoubleToString(SymbolInfoDouble(symbol, SYMBOL_BID), digits),
         " | barsCalc=", IntegerToString((int)BarsCalculated(handle)),
         " | handle[0]=", DoubleToString(h0, digits),
         " | handle[1]=", DoubleToString(h1, digits),
         " | handle[2]=", DoubleToString(h2, digits),
         " | serie_formacao=", DoubleToString(serieComFormacao, digits),
         " | serie_fechadas=", DoubleToString(serieSemFormacao, digits),
         " | razao_formacao=", DoubleToString(razaoCom, 4),
         " | razao_fechadas=", DoubleToString(razaoSem, 4),
         " | grafico=", _Symbol);

   IndicatorRelease(handle);
}

//+------------------------------------------------------------------+
void OnStart()
{
   SondaRelogio();

   string lista[];
   int n = StringSplit(InpSymbols, (short)',', lista);

   for(int i = 0; i < n; i++)
     {
      string s = lista[i];
      StringTrimLeft(s);
      StringTrimRight(s);

      if(s == "")
         continue;

      if(!SymbolSelect(s, true))
        {
         Print("[PROBE-ATR] ", s, " | simbolo indisponivel no Market Watch");
         continue;
        }

      SondaAtr(s, InpAtrPeriod);
     }

   Print("[PROBE] fim | simbolos=", IntegerToString(n));
}
//+------------------------------------------------------------------+
