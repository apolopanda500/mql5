//+------------------------------------------------------------------+
//|                                        XAI_LockClockProbe.mq5    |
//|   Sonda de diagnostico (SOMENTE LEITURA) - corre como SERVICO     |
//+------------------------------------------------------------------+
// P1.3665 - responde, com medida, as perguntas que o journal do EA
// nao responde. Substitui o antigo Scripts\XAI_LockAtrProbe.mq5, que
// nao pode ser executado porque o indice de programas do terminal nao
// o conhece (chart_add_script: "script not found in base"), e evita
// reiniciar o terminal - reiniciar neste momento interromperia o
// forward em curso na conta 420750145.
//
// PERGUNTAS:
//  (1) [PROBE-CLOCK]       Qual relogio usa GlobalVariableTime()?
//                          (hora do servidor, como TimeCurrent, ou hora
//                          local do computador, como TimeLocal?) E esse
//                          desvio que EventLockAgeSec minimiza.
//  (2) [PROBE-SLEEP]       O carimbo temporal avanca so pelo facto de o
//                          tempo passar? (linha de base: tem de dizer 0)
//  (3) [PROBE-REFRESH-GET] Um GlobalVariableGet() repetido actualiza o
//                          carimbo da variavel global? Se SIM, a idade
//                          calculada pelo EventLock nunca cresce
//                          enquanto houver instancias a sondar o lock:
//                          o TTL de 10 s torna-se inalcancavel e um
//                          lock largado sem Release fica PRESO - que e
//                          o unico estado capaz de explicar uma espera
//                          de 12,5 s sem aquisicao em GOLD/BTCUSD.
//  (4) [PROBE-REFRESH-CAS] Um GlobalVariableSetOnCondition() que FALHA
//                          (CAS recusado) tambem actualiza o carimbo?
//                          E exactamente o que o ciclo de espera do
//                          EventLockAcquire faz em cada tentativa.
//  (5) [PROBE-ATR]         handle[0..2] vs. serie de Wilder, com e sem
//                          barra em formacao, nos 5 simbolos do forward
//                          - a identidade que o P1.3662 deixou em aberto.
//
// NAO negoceia, NAO altera inputs, NAO toca no forward_test_events.csv.
// Escreve o resultado em Files\Temp\xai_lockclock_probe.txt e no journal.
#property service
#property copyright "XAU_AI_PRO"
#property version   "1.00"
#property description "Sonda de relogio do lock e de identidade do ATR. Nao negocia."

input string          InpSymbols   = "EURUSD,GOLD,Nvidia,BTCUSD,ETHUSD"; // simbolos a medir
input int             InpAtrPeriod = 14;       // periodo do ATR
input ENUM_TIMEFRAMES InpTF        = PERIOD_M5; // timeframe do ATR
input string          InpOutFile   = "Temp\\xai_lockclock_probe.txt"; // ficheiro de saida

int    g_out = INVALID_HANDLE;

//+------------------------------------------------------------------+
// Saida dupla: journal + ficheiro (o ficheiro sobrevive ao journal e
// pode ser lido sem depender do separador de linhas do Experts tab).
//+------------------------------------------------------------------+
void Emit(const string line)
{
   Print(line);

   if(g_out != INVALID_HANDLE)
     {
      FileWrite(g_out, line);
      FileFlush(g_out);
     }
}

//+------------------------------------------------------------------+
// ATR de Wilder sobre a serie do proprio simbolo, replicando
// Indicators/VolatilityFilter.mqh ATRFromRates (saneamento +/-25%).
// shiftBase = 0 -> inclui a barra em formacao (indice copied-1)
// shiftBase = 1 -> comeca na primeira barra fechada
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
// (1)..(4) Relogio do GlobalVariableTime e refrescamento do carimbo
//+------------------------------------------------------------------+
void SondaRelogio()
{
   string nome = "XAI_PRO_PROBE_VAR";

   GlobalVariableDel(nome);
   GlobalVariableSet(nome, 42.0);

   datetime t0 = GlobalVariableTime(nome);
   datetime tc = TimeCurrent();
   datetime tl = TimeLocal();

   long dServidor = (long)tc - (long)t0;
   long dLocal    = (long)tl - (long)t0;
   long absServ   = (dServidor < 0 ? -dServidor : dServidor);
   long absLocal  = (dLocal    < 0 ? -dLocal    : dLocal);

   string relogio = "NENHUM";

   if(absServ <= 2 && absLocal <= 2)
      relogio = "AMBOS";
   else
      if(absServ <= 2)
         relogio = "SERVIDOR(TimeCurrent)";
      else
         if(absLocal <= 2)
            relogio = "LOCAL(TimeLocal)";

   Emit(StringFormat("[PROBE-CLOCK] gvt=%s | TimeCurrent=%s | TimeLocal=%s | "
                     "TimeCurrent-gvt=%ds | TimeLocal-gvt=%ds | relogio=%s",
                     TimeToString(t0, TIME_DATE | TIME_SECONDS),
                     TimeToString(tc, TIME_DATE | TIME_SECONDS),
                     TimeToString(tl, TIME_DATE | TIME_SECONDS),
                     (int)dServidor, (int)dLocal, relogio));

   //--------------------------------------------------
   // (2) baseline: o carimbo avanca so porque o tempo passa?
   //--------------------------------------------------
   Sleep(3000);

   datetime depoisSleep = GlobalVariableTime(nome);
   long        dSleep   = (long)depoisSleep - (long)t0;

   Emit(StringFormat("[PROBE-SLEEP] apos 3,0 s sem tocar na variavel | t0=%s | agora=%s | "
                     "delta=%ds (0 = o carimbo so muda com acesso)",
                     TimeToString(t0, TIME_DATE | TIME_SECONDS),
                     TimeToString(depoisSleep, TIME_DATE | TIME_SECONDS), (int)dSleep));

   //--------------------------------------------------
   // (3) GET repetido refresca o carimbo?
   //--------------------------------------------------
   datetime antesGet = GlobalVariableTime(nome);
   double   somaGets = 0.0;

   for(int i = 0; i < 300; i++)
     {
      somaGets += GlobalVariableGet(nome);
      Sleep(1);              // ~15,6 ms por volta, como o EventLock
     }

   datetime depoisGet = GlobalVariableTime(nome);
   long        dGet   = (long)depoisGet - (long)antesGet;

   Emit(StringFormat("[PROBE-REFRESH-GET] 300 GlobalVariableGet em ~4,7 s | antes=%s | depois=%s | "
                     "delta=%ds | valor_lido_ok=%s | veredicto=%s",
                     TimeToString(antesGet, TIME_DATE | TIME_SECONDS),
                     TimeToString(depoisGet, TIME_DATE | TIME_SECONDS), (int)dGet,
                     (MathAbs(somaGets / 300.0 - 42.0) < 0.0001 ? "SIM" : "NAO"),
                     (dGet > 2 ? "GET REFRESCA O CARIMBO" : "get nao refresca")));

   //--------------------------------------------------
   // (4) CAS falhado refresca o carimbo?
   //--------------------------------------------------
   Sleep(2000);

   datetime antesCas = GlobalVariableTime(nome);
   int      aceites  = 0;

   for(int i = 0; i < 300; i++)
     {
      // condicao 12345.0 nunca e verdadeira (o valor e 42.0): CAS recusado
      if(GlobalVariableSetOnCondition(nome, 999.0, 12345.0))
         aceites++;

      Sleep(1);
     }

   datetime depoisCas = GlobalVariableTime(nome);
   long        dCas   = (long)depoisCas - (long)antesCas;

   Emit(StringFormat("[PROBE-REFRESH-CAS] 300 SetOnCondition recusados em ~4,7 s | antes=%s | depois=%s | "
                     "delta=%ds | aceites=%d | veredicto=%s",
                     TimeToString(antesCas, TIME_DATE | TIME_SECONDS),
                     TimeToString(depoisCas, TIME_DATE | TIME_SECONDS), (int)dCas,
                     aceites,
                     (dCas > 2 ? "CAS FALHADO REFRESCA O CARIMBO" : "cas falhado nao refresca")));

   //--------------------------------------------------
   // Idade que EventLockAgeSec calcula, com o carimbo deixado em repouso
   //--------------------------------------------------
   Sleep(2000);

   datetime repouso   = GlobalVariableTime(nome);
   long     dS        = (long)TimeCurrent() - (long)repouso;
   long     dL        = (long)TimeLocal()   - (long)repouso;
   long     absS      = (dS < 0 ? -dS : dS);
   long     absL      = (dL < 0 ? -dL : dL);
   long     idade     = (absS < absL ? absS : absL);

   Emit(StringFormat("[PROBE-AGE] carimbo em repouso ha 2,0 s | gvt=%s | TimeCurrent-gvt=%ds | "
                     "TimeLocal-gvt=%ds | idade_que_o_EventLock_calcula=%ds (TTL=10s)",
                     TimeToString(repouso, TIME_DATE | TIME_SECONDS),
                     (int)dS, (int)dL, (int)idade));

   GlobalVariableDel(nome);
}

//+------------------------------------------------------------------+
// (5) ATR do handle vs. ATR da serie
//+------------------------------------------------------------------+
void SondaAtr(const string symbol, const int period)
{
   if(!SymbolSelect(symbol, true))
     {
      Emit("[PROBE-ATR] " + symbol + " | simbolo indisponivel");
      return;
     }

   int digits = (int)SymbolInfoInteger(symbol, SYMBOL_DIGITS);

   if(digits <= 0)
      digits = 2;

   int handle = iATR(symbol, InpTF, period);

   if(handle == INVALID_HANDLE)
     {
      Emit("[PROBE-ATR] " + symbol + " | SEM HANDLE | erro=" + IntegerToString(GetLastError()));
      return;
     }

   double buf[];
   ArraySetAsSeries(buf, true);
   int copiado = CopyBuffer(handle, 0, 0, 3, buf);

   double h0 = (copiado > 0 ? buf[0] : 0.0);
   double h1 = (copiado > 1 ? buf[1] : 0.0);
   double h2 = (copiado > 2 ? buf[2] : 0.0);

   double comFormacao = AtrDaSerie(symbol, InpTF, period, 0, 25.0);
   double semFormacao = AtrDaSerie(symbol, InpTF, period, 1, 25.0);

   double razaoCom = (comFormacao > 0.0 ? h0 / comFormacao : 0.0);
   double razaoSem = (semFormacao > 0.0 ? h0 / semFormacao : 0.0);

   Emit(StringFormat("[PROBE-ATR] %s | tf=%s | period=%d | bid=%s | barsCalc=%d | "
                     "handle[0]=%s | handle[1]=%s | handle[2]=%s | serie_formacao=%s | "
                     "serie_fechadas=%s | razao_formacao=%.4f | razao_fechadas=%.4f",
                     symbol, EnumToString(InpTF), period,
                     DoubleToString(SymbolInfoDouble(symbol, SYMBOL_BID), digits),
                     (int)BarsCalculated(handle),
                     DoubleToString(h0, digits), DoubleToString(h1, digits),
                     DoubleToString(h2, digits),
                     DoubleToString(comFormacao, digits), DoubleToString(semFormacao, digits),
                     razaoCom, razaoSem));

   IndicatorRelease(handle);
}

//+------------------------------------------------------------------+
void OnStart()
{
   g_out = FileOpen(InpOutFile, FILE_WRITE | FILE_TXT | FILE_ANSI | FILE_SHARE_READ | FILE_SHARE_WRITE);

   if(g_out == INVALID_HANDLE)
      Print("[PROBE] aviso: sem ficheiro de saida (erro=", IntegerToString(GetLastError()),
            "), resultado apenas no journal");

   Emit("===== XAI_LockClockProbe v1.00 | " + TimeToString(TimeLocal(), TIME_DATE | TIME_SECONDS) + " local =====");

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

      SondaAtr(s, InpAtrPeriod);
     }

   Emit("[PROBE] fim | simbolos=" + IntegerToString(n));

   if(g_out != INVALID_HANDLE)
     {
      FileFlush(g_out);
      FileClose(g_out);
      g_out = INVALID_HANDLE;
     }
}
//+------------------------------------------------------------------+
