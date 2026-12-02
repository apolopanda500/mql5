// XAU_AI_PRO v1.2.9
#ifndef SIGNALCORE_MQH
#define SIGNALCORE_MQH

#include "../Core/Config.mqh"
#include "../Indicators/SymbolDataReady.mqh"   // v1.2.161 - P1.123

//==================================================
// v1.2.161 (05/11/2026) - P1.123: CACHE DE HANDLES DO SINAL
//
// MEDIDO no journal de 05/11 (v1.2.159), grafico mestre USDCNH, em 24 horas:
//   [TREND] LEITURA SUSPEITA | AUDUSD | EMA=44.60460 | bid=0.69415
//   [TREND] LEITURA SUSPEITA | USDJPY | EMA=44.60460 | bid=157.78500
//   [TREND] LEITURA SUSPEITA | GBPUSD | EMA=44.60460 | bid=1.34477
//   [TREND] LEITURA SUSPEITA | USDCAD | EMA=44.60460 | bid=1.39972
//   [TREND] LEITURA SUSPEITA | EURUSD | EMA=44.60460 | bid=1.12255
// O MESMO valor 44.60460 em cinco simbolos dentro da mesma hora - e a serie
// 26.80 -> 29.23 -> 31.51 -> 33.82 -> 44.60 -> 51.61 ao longo do dia - nao e
// a EMA200 de nenhum par cotado entre 0.69 e 157: e o buffer de OUTRO tipo de
// indicador (familia 0-100, RSI/ADX).
//
// A causa e o churn de handles deste arquivo. Cada chamada de GetSignal cria
// TRES handles (iMA x2 + iRSI) e liberta-os no mesmo instante, para cada um
// dos 11 simbolos, a cada ciclo de scan: ~33 criacoes/destroicoes por ciclo.
// O terminal reaproveita os slots numericos libertados e um handle de vida
// longa (EMA de tendencia, ADX, ATR - todos em cache desde a P1.85/P1.108/
// P1.113) passa a apontar para o slot de um indicador de outro tipo.
//
// Com a EMA de tendencia a devolver lixo, `ScenarioTrendGate` responde
// "contramao" a TODOS os sinais. Medido nas 24 horas: 13 sinais BUY, 28 SELL,
// 60 linhas "[SCANNER] SIGNAL OK" e ZERO entradas.
//
// Correcao: os tres handles do sinal passam a nascer UMA vez por simbolo e a
// ser reutilizados (mesmo desenho que ja funciona no ADX, no ATR e na EMA de
// tendencia), com descarte da entrada quando a copia falhar, para o par sarar
// sozinho. Nenhum limite, regra de entrada/saida, lote, alvo, stop, spread ou
// RR muda: a regra do sinal e exactamente a mesma.
//==================================================
#define SIG_CACHE_MAX 64

string g_sigCacheSymbol[SIG_CACHE_MAX];
int    g_sigCacheFast[SIG_CACHE_MAX];
int    g_sigCacheSlow[SIG_CACHE_MAX];
int    g_sigCacheRsi[SIG_CACHE_MAX];
int    g_sigCacheCount = 0;

bool SignalCacheFind(string symbol, int &idx)
{
   idx = -1;

   for(int i = 0; i < g_sigCacheCount; i++)
      if(g_sigCacheSymbol[i] == symbol)
        {
         idx = i;
         return true;
        }

   return false;
}

// v1.2.230 (24/11/2026) - P1.3661: este cache pede ao terminal o MESMO iRSI
// que Indicators/RSI.mqh (mesmo simbolo, periodo e RSIPeriod), logo recebe o
// MESMO numero. Devolver esse numero ao terminal quando a leitura fica
// suspeita apagava a chave da cache RSI, que passava a recusar o proprio
// handle no ciclo seguinte. As tres libertacoes abaixo passam a
// XAI_HandleReleaseIfUnowned, o mesmo criterio da v1.2.220/221: quem nao e o
// unico dono nao devolve o numero. Nada muda no que se le nem no que se decide.
void SignalCacheDrop(string symbol)
{
   int idx;

   if(!SignalCacheFind(symbol, idx))
      return;

   if(g_sigCacheFast[idx] != INVALID_HANDLE)
      XAI_HandleReleaseIfUnowned(g_sigCacheFast[idx]);

   if(g_sigCacheSlow[idx] != INVALID_HANDLE)
      XAI_HandleReleaseIfUnowned(g_sigCacheSlow[idx]);

   if(g_sigCacheRsi[idx] != INVALID_HANDLE)
      XAI_HandleReleaseIfUnowned(g_sigCacheRsi[idx]);

   for(int j = idx; j < g_sigCacheCount - 1; j++)
     {
      g_sigCacheSymbol[j] = g_sigCacheSymbol[j + 1];
      g_sigCacheFast[j]   = g_sigCacheFast[j + 1];
      g_sigCacheSlow[j]   = g_sigCacheSlow[j + 1];
      g_sigCacheRsi[j]    = g_sigCacheRsi[j + 1];
     }

   g_sigCacheCount--;
   g_sigCacheSymbol[g_sigCacheCount] = "";
   g_sigCacheFast[g_sigCacheCount]   = INVALID_HANDLE;
   g_sigCacheSlow[g_sigCacheCount]   = INVALID_HANDLE;
   g_sigCacheRsi[g_sigCacheCount]    = INVALID_HANDLE;
}

// Cria (uma vez) os tres handles do simbolo. Devolve false se o terminal
// ainda nao conseguiu cria-los: nesse caso nada fica na cache e a leitura
// seguinte tenta outra vez.
bool SignalEnsureHandles(string symbol)
{
   int idx;

   if(SignalCacheFind(symbol, idx))
      return (g_sigCacheFast[idx] != INVALID_HANDLE &&
              g_sigCacheSlow[idx] != INVALID_HANDLE &&
              g_sigCacheRsi[idx]  != INVALID_HANDLE);

   if(g_sigCacheCount >= SIG_CACHE_MAX)
      return false;

   // Handle so nasce com a serie do simbolo provada (padrao P1.113).
   XAI_WaitSeriesReady(symbol, (ENUM_TIMEFRAMES)Period());

   int hFast = iMA(symbol, PERIOD_CURRENT, FastEMA, 0, MODE_EMA, PRICE_CLOSE);
   int hSlow = iMA(symbol, PERIOD_CURRENT, SlowEMA, 0, MODE_EMA, PRICE_CLOSE);
   int hRsi  = iRSI(symbol, PERIOD_CURRENT, RSIPeriod, PRICE_CLOSE);

// REFINE 23/11 (auditoria): estes handles eram criados mas NUNCA registados
// no HandleRegistry. Com 22 instancias a partilhar o espaco de numeros, outra
// instancia libertava o numero -> CopyBuffer 4807 -> 95 SEM LEITURA/dia.
// Chave com ChartID() incluido garante que so esta instancia mexe neles.
   XAI_HandleRegister(hFast, XAI_HandleKey("EMA_FAST", symbol, PERIOD_CURRENT, FastEMA));
   XAI_HandleRegister(hSlow, XAI_HandleKey("EMA_SLOW", symbol, PERIOD_CURRENT, SlowEMA));
   XAI_HandleRegister(hRsi,  XAI_HandleKey("RSI_SIGNAL", symbol, PERIOD_CURRENT, RSIPeriod));

   if(hFast == INVALID_HANDLE || hSlow == INVALID_HANDLE || hRsi == INVALID_HANDLE)
     {
      if(hFast != INVALID_HANDLE) XAI_HandleReleaseIfUnowned(hFast);
      if(hSlow != INVALID_HANDLE) XAI_HandleReleaseIfUnowned(hSlow);
      if(hRsi  != INVALID_HANDLE) XAI_HandleReleaseIfUnowned(hRsi);
      return false;
     }

   idx = g_sigCacheCount;

   g_sigCacheSymbol[idx] = symbol;
   g_sigCacheFast[idx]   = hFast;
   g_sigCacheSlow[idx]   = hSlow;
   g_sigCacheRsi[idx]    = hRsi;
   g_sigCacheCount++;

   return true;
}

//==================================================
// SIGNAL CORE (baseline v1.2.0 restaurado)
// Revertido do backup v1.2.0 (24/08 17:36 -> cache de
// handles causou 'Falha ao copiar RSI' e travou sinais).
// Comportamento restaurado: handles criados, copiados e
// liberados a CADA chamada (como na versao que operava).
// Stubs SignalCoreInit/ReleaseSignalHandles mantidos
// apenas para compatibilidade com OnInit/OnDeinit.
//==================================================

// Chamado no OnInit: o timeframe entra na identidade do handle, logo a cache
// e limpa em toda inicializacao (padrao do ADX desde a P1.85).
void SignalCoreInit()
{
   ReleaseSignalHandles();
}

// Chamado no OnDeinit: liberta os handles que ficaram em cache.
void ReleaseSignalHandles()
{
   for(int i = 0; i < g_sigCacheCount; i++)
     {
      if(g_sigCacheFast[i] != INVALID_HANDLE)
         XAI_HandleRelease(g_sigCacheFast[i]);

      if(g_sigCacheSlow[i] != INVALID_HANDLE)
         XAI_HandleRelease(g_sigCacheSlow[i]);

      if(g_sigCacheRsi[i] != INVALID_HANDLE)
         XAI_HandleRelease(g_sigCacheRsi[i]);
     }

   g_sigCacheCount = 0;
}

//==================================================
// v1.2.195 - P1.3592 (10/11/2026): A EMA RECALCULADA A PARTIR DOS FECHOS
//
// MEDIDO em 10/11/2026 as 14:37, com os dados do proprio terminal, antes de
// escrever uma linha:
//   USDBRL M5  fechos de 5.6267 a 5.6460    (bid 5.63)     e o iMA devolvia
//              1506.32 / 3106.85
//   USDCOP H1  fechos de 3299.87 a 3325.15  (bid 3324.32)  e o iMA devolvia
//              54641.689 / 58284.593
// As SERIES DE PRECO estavam sas; eram os handles do iMA que devolviam lixo.
// A guarda de plausibilidade da v1.2.192 descartava a cache e relia com
// handles NOVOS - que devolviam o mesmo lixo - e o simbolo ficava MUDO PARA
// SEMPRE: negava entrada por um defeito de LEITURA e nao por falta de setup,
// repetindo 1 linha a cada 10 min sem saida nenhuma. Foi o que aconteceu a
// estes dois pares durante toda a tarde de 10/11 (2 de 15 simbolos mortos).
//
// Terceira via: se os FECHOS fechados forem plausiveis contra o bid do
// proprio simbolo, a EMA e recalculada LOCALMENTE a partir deles - mesma
// janela, mesma PRICE_CLOSE, mesmo alisamento da MT5 - e o simbolo volta a
// ser legivel. Se os fechos tambem estiverem fora de escala, nao se inventa
// valor nenhum: continua SEM LEITURA, como antes.
//
// Devolve em vBar1 a vela FECHADA (indice 1, a que a regra usa) e em vBar2 a
// vela anterior, para o [SIGNAL] NEUTRO continuar a publicar os mesmos dois
// numeros.
//==================================================
bool SignalEmaFromCloses(const string symbol, const ENUM_TIMEFRAMES periodo,
                         const int janela, const double bidRef,
                         double &vBar1, double &vBar2)
{
   vBar1 = 0.0;
   vBar2 = 0.0;

   // v1.2.197 - P1.3595 (10/11/2026): PERIOD_CURRENT NAO e um periodo invalido.
   //
   // MEDIDO em 10/11/2026, depois do deploy da v1.2.195: a linha
   // "[SIGNAL] EMA RECALCULADA" NUNCA saiu e USDBRL e USDCOP continuaram
   // mudos - "[SIGNAL] SEM LEITURA | USDBRL | ... series de EMA implausiveis
   // e fechos tambem fora de escala | EMAfast=1390.92508 | EMAslow=3045.43735
   // | bid=5.62300" as 13:13:48, 23:23:49 e 33:33:49, sempre com os MESMOS
   // numeros. A causa nao estava nos fechos: a sonda Scripts/XAI_SeriesProbe
   // (contexto novo, 15:43:19) leu USDBRL M5 fechos 5.6237->5.6182 com bid
   // 5.61820 e USDCOP H1 fechos 3303.15->3312.72 com bid 3312.72, e o iMA(9)
   // devolveu 5.6149 e 3331.20 - series e handles de preco SÃOS. A causa
   // estava na primeira linha desta funcao: os dois unicos chamadores
   // (SignalCore.mqh:535 e :536) passam PERIOD_CURRENT, que vale 0, e o
   // guarda (int)periodo < 2 recusava-o, portanto a terceira via devolvia
   // false SEMPRE - codigo morto que nenhum compilador acusa. PERIOD_CURRENT
   // e um periodo VALIDO e significa "o periodo do grafico" (PERIOD_CURRENT
   // = 0, PERIOD_M1 = 1, PERIOD_M2 = 2...), por isso passa a ser RESOLVIDO
   // para Period() antes do guarda, e e esse o periodo copiado.
   //
   // As tres causas de recusa passam a ser publicadas (1x/10 min por conta e
   // simbolo) para a proxima falha ser MEDIDA e nao adivinhada, que e o que
   // faltou aqui: a v1.2.195 recusava em silencio e o silencio parecia "sem
   // fechos plausiveis".
   ENUM_TIMEFRAMES tfFechos = periodo;

   if(tfFechos == PERIOD_CURRENT)
      tfFechos = (ENUM_TIMEFRAMES)Period();

   if((int)tfFechos < 2 || janela < 2 || bidRef <= 0.0)
     {
      if(AccountLogGatePodeImprimir("sigemaclos_args_" + symbol, 600))
         Print("[SIGNAL] EMA FECHOS RECUSADA | ", symbol, " | quem mediu=", _Symbol,
               " | argumento invalido | periodo=", (int)tfFechos,
               " | janela=", janela, " | bid=", DoubleToString(bidRef, _Digits));

      return(false);
     }

   // EMA200 precisa de aquecimento: 4x a janela, com teto no custo.
   int precisos = janela * 4 + 10;

   if(precisos > 1200)
      precisos = 1200;

   double fechos[];

   ArraySetAsSeries(fechos, false);

   int copiadas = CopyClose(symbol, tfFechos, 0, precisos, fechos);

   if(copiadas < janela + 3 || copiadas > ArraySize(fechos))
     {
      if(AccountLogGatePodeImprimir("sigemaclos_curto_" + symbol, 600))
         Print("[SIGNAL] EMA FECHOS RECUSADA | ", symbol, " | quem mediu=", _Symbol,
               " | fechos insuficientes | copiadas=", copiadas,
               " | precisos=", precisos, " | janela=", janela,
               " | periodo=", (int)tfFechos, " | erro=", GetLastError());

      return(false);
     }

   // v1.2.197 - P1.3596 (10/11/2026): BARRAS CORROMPIDAS NA SERIE DO TERMINAL.
   //
   // MEDIDO em 10/11/2026 as 15:51:20 com a sonda Scripts/XAI_EmaProbe.mq5, na
   // instancia USDSGD - o mesmo caso "quem mediu != simbolo" do EA:
   //   USDBRL | 7 barras de 810 FORA da banda | indices 733..739 |
   //           valores 89657.89780 .. 89658.77740 | bid 5.62110
   //   USDCOP | 7 barras de 810 FORA da banda | indices 758..764 |
   //           valores 2.27000, 1.39000, 8965790.44000, 0.61000, 0.13000 |
   //           bid 3312.72000
   // As 803 barras restantes estao certas e a semente da EMA200 e SANA
   // (USDBRL 5.17614, USDCOP 3675.14030); o valor final saia 3045.43740 e
   // 58284.59990 porque UMA barra corrompida envenena todo o alisamento que
   // vem depois dela. Removidas as 7, a MESMA EMA200 da 5.32403 (desvio 5.28%)
   // e 3221.86273 (desvio 2.74%), que passam a banda de 25%. Logo o defeito
   // nao era a formula, nem o periodo, nem a cache de handles: era a SERIE do
   // proprio simbolo a trazer barras de outra escala, e o calculo a usa-las.
   // Passa a DESCARTAR as barras fora da banda de 25% contra o bid do proprio
   // simbolo (o mesmo criterio da guarda final) e a calcular sobre as que
   // ficam, em ordem cronologica. Nada e inventado: se sobrarem menos de
   // 'janela + 3' barras sas, o simbolo continua SEM LEITURA e a recusa diz
   // quantas sobraram. As barras descartadas passam a ser publicadas.
   double lo = bidRef * 0.75;
   double hi = bidRef * 1.25;
   int sanas = 0;
   int descartadas = 0;
   int primeiroMau = -1;
   int ultimoMau = -1;
   string exemplos = "";

   for(int c = 0; c < copiadas; c++)
     {
      if(fechos[c] < lo || fechos[c] > hi)
        {
         descartadas++;

         if(primeiroMau < 0)
            primeiroMau = c;

         ultimoMau = c;

         if(descartadas <= 4)
            exemplos += "[" + IntegerToString(c) + "]=" + DoubleToString(fechos[c], _Digits) + " ";

         continue;
        }

      fechos[sanas] = fechos[c];
      sanas++;
     }

   if(sanas < janela + 3)
     {
      if(AccountLogGatePodeImprimir("sigemaclos_sanas_" + symbol, 600))
         Print("[SIGNAL] EMA FECHOS RECUSADA | ", symbol, " | quem mediu=", _Symbol,
               " | barras sanas insuficientes | sanas=", sanas,
               " | descartadas=", descartadas, " | copiadas=", copiadas,
               " | janela=", janela, " | bid=", DoubleToString(bidRef, _Digits),
               " | periodo=", (int)tfFechos);

      return(false);
     }

   if(descartadas > 0 && AccountLogGatePodeImprimir("sigemaclos_saneou_" + symbol, 600))
      Print("[SIGNAL] EMA FECHOS SANEADOS | ", symbol, " | quem mediu=", _Symbol,
            " | descartadas=", descartadas, " de ", copiadas,
            " | primeiro=", primeiroMau, " | ultimo=", ultimoMau,
            " | exemplo=", exemplos, " | bid=", DoubleToString(bidRef, _Digits),
            " | periodo=", (int)tfFechos);

   // Semente = media simples das primeiras 'janela' velas (mesmo criterio da
   // MT5), alisamento classico k = 2/(n+1) a partir dai.
   double soma = 0.0;

   // (o teste de "fecho nao positivo" saiu daqui: qualquer valor <= 0.0 e menor
   //  que 'lo' e ja foi descartado no saneamento acima, logo nao sobra nenhum
   //  para testar. A recusa passou a ser "barras sanas insuficientes".)
   for(int c = 0; c < janela; c++)
      soma += fechos[c];

   double k    = 2.0 / (janela + 1.0);
   double ema0 = soma / janela;   // barra 0 - a FORMAR
   double ema1 = ema0;            // barra 1 - FECHADA (a que a regra usa)
   double ema2 = ema0;            // barra 2

   // Alisamento sobre as barras SAS: o limite passa a ser 'sanas' e nao
   // 'copiadas', porque o array foi compactado no saneamento acima.
   for(int c = janela; c < sanas; c++)
     {
      ema2 = ema1;
      ema1 = ema0;
      ema0 = fechos[c] * k + ema0 * (1.0 - k);
     }

   // A mesma banda de 25% da guarda: uma EMA de preco tem de estar perto do
   // bid do proprio simbolo. Se nem os fechos passarem, nao ha leitura.
   if(ema1 <= 0.0 || ema2 <= 0.0 || (MathAbs(ema1 - bidRef) / bidRef) > 0.25)
     {
      if(AccountLogGatePodeImprimir("sigemaclos_banda_" + symbol, 600))
         Print("[SIGNAL] EMA FECHOS RECUSADA | ", symbol, " | quem mediu=", _Symbol,
               " | fora da banda de 25% | ema1=", DoubleToString(ema1, _Digits),
               " | ema2=", DoubleToString(ema2, _Digits),
               " | bid=", DoubleToString(bidRef, _Digits),
               " | janela=", janela, " | copiadas=", copiadas,
               " | periodo=", (int)tfFechos);

      return(false);
     }

   vBar1 = ema1;
   vBar2 = ema2;

   return(true);
}

//==================================================
// v1.2.94 (02/11/2026) - P1.82: DESFECHO DO SINAL
//
// Ate aqui todos os caminhos de GetSignal devolviam o MESMO 0: handle
// invalido, copia falhada, historico vazio e "a regra nao pediu entrada".
// Medido no journal de 02/11: 13 293 varreduras NoSignal no dia, sem uma
// unica pista de qual dos quatro motivos era. Passa a haver dois
// contadores, publicados no [SCANNER] RESUMO:
//   g_sigNoRead  -> nao foi possivel LER (handle/copia/historico)
//   g_sigNeutral -> leu tudo e a REGRA nao pediu entrada
// Sem leitura e mercado sem setup sao doencas diferentes.
//==================================================
int g_sigNoRead  = 0;
int g_sigNeutral = 0;

int SignalNoReadCount()
{
   return g_sigNoRead;
}

int SignalNeutralCount()
{
   return g_sigNeutral;
}

int GetSignal()
{
   return GetSignal(_Symbol);
}

//==================================================
// MULTI SYMBOL
//==================================================

int GetSignal(string symbol)
{
   // v1.2.93 (02/11/2026) - P1.80: MEDIDO no journal de 02/11 as 20:23 - as
   // duas unicas linhas SEM TAG que restavam eram as do sinal ('USDBRL SIGNAL
   // BUY | RSI[1]=37.31'), e o throttle era um static UNICO partilhado por
   // todos os simbolos: o primeiro simbolo que passava gastava a vez do
   // minuto e os outros ficavam invisiveis no journal. Passa a throttle POR
   // SIMBOLO e a tag [SIGNAL], para o journal fechar em 0 linhas anonimas e
   // cada simbolo poder dizer se gerou sinal. Diagnostico apenas: nenhum
   // return, limite, lote, alvo ou regra de entrada muda.
   static string   sigLogSymbols[];
   static datetime sigLogTimes[];
   datetime logNow = TimeCurrent();
   bool logOnce = false;
   int sigIdx = -1;

   for(int si = 0; si < ArraySize(sigLogSymbols); si++)
     {
      if(sigLogSymbols[si] == symbol)
        {
         sigIdx = si;
         break;
        }
     }

   if(sigIdx < 0)
     {
      sigIdx = ArraySize(sigLogSymbols);
      ArrayResize(sigLogSymbols, sigIdx + 1);
      ArrayResize(sigLogTimes, sigIdx + 1);
      sigLogSymbols[sigIdx] = symbol;
      sigLogTimes[sigIdx] = 0;
     }

   if(logNow - sigLogTimes[sigIdx] >= 60)
     {
      sigLogTimes[sigIdx] = logNow;
      logOnce = true;
     }

   if(symbol=="")
      return 0;

   // v1.2.161 - P1.123: handles do sinal em cache por simbolo (uma criacao,
   // nenhuma libertacao durante a sessao). Antes: iMA x2 + iRSI criados e
   // libertados a cada chamada, ~33 slots reciclados por ciclo de scan, o que
   // desalinhava os handles de vida longa (EMA de tendencia, ADX, ATR).
   int sigCacheIdx = -1;

   if(!SignalEnsureHandles(symbol) || !SignalCacheFind(symbol, sigCacheIdx))
   {
      g_sigNoRead++;

      if(logOnce)
         Print("[SIGNAL] SEM LEITURA | ", symbol, " | quem mediu=", _Symbol, " | handles do sinal indisponiveis");

      return 0;
   }

   int emaFastHandle   = g_sigCacheFast[sigCacheIdx];
   int emaSlowHandle   = g_sigCacheSlow[sigCacheIdx];
   int signalRSIHandle = g_sigCacheRsi[sigCacheIdx];

   // Valida handles
   if(emaFastHandle==INVALID_HANDLE || emaSlowHandle==INVALID_HANDLE || signalRSIHandle==INVALID_HANDLE)
   {
      g_sigNoRead++;
      SignalCacheDrop(symbol);

      if(logOnce)
         Print("[SIGNAL] SEM LEITURA | ", symbol, " | quem mediu=", _Symbol, " | handle do sinal invalido");

      return 0;
   }

   double fast[];
   double slow[];
   double rsi[];

   ArrayResize(fast,3);
   ArrayResize(slow,3);
   ArrayResize(rsi,3);

   ArraySetAsSeries(fast,true);
   ArraySetAsSeries(slow,true);
   ArraySetAsSeries(rsi,true);

   // Copiar buffers
   bool copyOK=true;
// REFINE 23/11 (auditoria): declaradas no escopo da funcao para o bloco de
// recriacao (ahaixo) poder diagnosticar 4807/BarsCalc=-1 sem var de escopo.
   int errEmaFast=0, calcEmaFast=0;
   int errEmaSlow=0, calcEmaSlow=0;
   int errRsi=0,    calcRsi=0;

   ResetLastError();

   if(CopyBuffer(emaFastHandle,0,0,3,fast)<=0)
   {
      // P2.17 (03/11/2026): 4022/aquecimento nao e falta de dado. A MT5
      // calcula o indicador de forma assincrona depois de cada reload e o
      // valor sai no ciclo seguinte; a linha passa a dizer qual dos dois
      // casos e, em 1x/hora por CONTA e por simbolo (eram 15 instancias).
      errEmaFast = GetLastError();
      calcEmaFast = BarsCalculated(emaFastHandle);

      if(AccountLogGatePodeImprimir("signosem_" + symbol + "_ema_fast", 3600))
         Print("[SIGNAL] SEM LEITURA | ", symbol, " | quem mediu=", _Symbol, " | ",
               (calcEmaFast < 0 || errEmaFast == 4807 ? "EMA Fast HANDLE INVALIDO (4807) - recriado" :
                (calcEmaFast < 3 ? "EMA Fast em aquecimento (MT5 calcula apos reload)" : "falha ao copiar EMA Fast")),
               " | BarsCalc=", calcEmaFast, " | Error=", errEmaFast,
               " | aviso 1x/hora por conta e simbolo");

      copyOK=false;
   }

   ResetLastError();

   if(CopyBuffer(emaSlowHandle,0,0,3,slow)<=0)
   {
      // P2.17 (03/11/2026): 4022/aquecimento nao e falta de dado. A MT5
      // calcula o indicador de forma assincrona depois de cada reload e o
      // valor sai no ciclo seguinte; a linha passa a dizer qual dos dois
      // casos e, em 1x/hora por CONTA e por simbolo (eram 15 instancias).
      errEmaSlow = GetLastError();
      calcEmaSlow = BarsCalculated(emaSlowHandle);

      if(AccountLogGatePodeImprimir("signosem_" + symbol + "_ema_slow", 3600))
         Print("[SIGNAL] SEM LEITURA | ", symbol, " | quem mediu=", _Symbol, " | ",
               (calcEmaSlow < 0 || errEmaSlow == 4807 ? "EMA Slow HANDLE INVALIDO (4807) - recriado" :
                (calcEmaSlow < 3 ? "EMA Slow em aquecimento (MT5 calcula apos reload)" : "falha ao copiar EMA Slow")),
               " | BarsCalc=", calcEmaSlow, " | Error=", errEmaSlow,
               " | aviso 1x/hora por conta e simbolo");

      copyOK=false;
   }

   ResetLastError();

   if(CopyBuffer(signalRSIHandle,0,0,3,rsi)<=0)
   {
      // P2.17 (03/11/2026): 4022/aquecimento nao e falta de dado. A MT5
      // calcula o indicador de forma assincrona depois de cada reload e o
      // valor sai no ciclo seguinte; a linha passa a dizer qual dos dois
      // casos e, em 1x/hora por CONTA e por simbolo (eram 15 instancias).
      errRsi = GetLastError();
      calcRsi = BarsCalculated(signalRSIHandle);

      if(AccountLogGatePodeImprimir("signosem_" + symbol + "_rsi", 3600))
         Print("[SIGNAL] SEM LEITURA | ", symbol, " | quem mediu=", _Symbol, " | ",
               (calcRsi < 0 || errRsi == 4807 ? "RSI HANDLE INVALIDO (4807) - recriado" :
                (calcRsi < 3 ? "RSI em aquecimento (MT5 calcula apos reload)" : "falha ao copiar RSI")),
               " | BarsCalc=", calcRsi, " | Error=", errRsi,
               " | aviso 1x/hora por conta e simbolo");

      copyOK=false;
   }

   // v1.2.161 - P1.123: os handles NAO sao libertados aqui. Sem leitura, a
   // entrada da cache e descartada para o par sarar na leitura seguinte.
   if(!copyOK)
   {
      // REFINE 23/11 (auditoria): BarsCalc=-1/Error=4807 e HANDLE RECUSADO,
      // nao aquecimento. Recriamos no MESMO ciclo (1x/15min por simbolo) em
      // vez de esperar o proximo scan - antes o par ficava 95x/dia sem leitura.
      bool handleRecusado = (calcEmaFast < 0 || calcEmaSlow < 0 || calcRsi < 0 ||
                             errEmaFast == 4807 || errEmaSlow == 4807 || errRsi == 4807);
      // REFINE 23/11: recriar ANTES de descartar so se a entrada ainda existir;
      // SignalCacheDrop ja liberta os handles, logo tem de vir DEPOIS.
      bool podeTentar = (handleRecusado && AccountLogGatePodeImprimir("sigrecreate_" + symbol, 900));
      SignalCacheDrop(symbol);
      if(podeTentar && SignalEnsureHandles(symbol))
         Print("[SIGNAL] HANDLE RECRIADO | ", symbol, " | grafico=", _Symbol,
               " | acao=copia no proximo ciclo");
      g_sigNoRead++;
      return 0;
   }

   // Logica de sinal v1.21 - vela FECHADA (indice 1) + pullback com reversao
   // BUY: tendencia de alta M15 (EMA50>EMA200) + RSI fechou <45 (pullback) + RSI virando p/ cima
   // SELL: tendencia de baixa M15 (EMA50<EMA200) + RSI fechou >55 (rally) + RSI virando p/ baixo
   // P2.01 (03/11/2026): a MESMA linha era escrita a cada minuto enquanto o
   // sinal persistia - o USDCNH escreveu "[SIGNAL] SELL | RSI[1]=74.26" as
   // 07:03, 07:04, 07:05 e 07:06. O sinal nao mudou, o RSI nao mudou. A
   // classificacao fica identica (o return e o mesmo 1/-1); muda apenas
   // QUANDO a linha vai para o journal: na mudanca de direcao e, no maximo,
   // 1x/hora por CONTA e por simbolo.
   //==================================================
   // v1.2.192 - P1.3515 (09/11/2026): GUARDA DE PLAUSIBILIDADE DO SINAL
   //
   // MEDIDO no backtest do Tester (2026.08.08-2026.11.08, XAUUSD H1):
   //   "[SIGNAL] NEUTRO | XAUUSD | tendencia=ALTA |
   //    EMA50=31.14 EMA200=0.00 | RSI[1]=64.03 RSI[2]=66.78"
   // com XAUUSD a ~4000 USD. CopyBuffer devolvia SUCESSO, mas os handles em
   // cache (v1.2.161) ja nao apontavam para as EMAs do simbolo: a serie lida
   // vinha em escala de oscilador (familia 0-100, RSI/ADX) e a lenta devolvia
   // 0.00. Consequencia: fast[1] > slow[1] sempre verdadeiro -> SELL nunca
   // dispara; RSI nunca abaixo de 45 -> BUY nunca dispara. Medido em 3 meses:
   // 845 varreduras, 845 NoSignal, 0 sinais. Uma EMA de preco tem de estar
   // perto do bid do proprio simbolo; se nao estiver, a cache e descartada e
   // o sinal e relido com handles temporarios. Sem esta guarda o EA fica mudo
   // e nenhuma variante de risco/gate faz o sinal disparar.
   //==================================================
   {
      double bidRef = SymbolInfoDouble(symbol, SYMBOL_BID);

      if(bidRef > 0.0)
      {
         bool fastLixo = (fast[1] <= 0.0 || (MathAbs(fast[1] - bidRef) / bidRef) > 0.25);
         bool slowLixo = (slow[1] <= 0.0 || (MathAbs(slow[1] - bidRef) / bidRef) > 0.25);

         if(fastLixo || slowLixo)
         {
            // Cache suspeita: descartar e reler com handles novos (uma vez).
            SignalCacheDrop(symbol);

            int hFastTmp = iMA(symbol, PERIOD_CURRENT, FastEMA, 0, MODE_EMA, PRICE_CLOSE);
            int hSlowTmp = iMA(symbol, PERIOD_CURRENT, SlowEMA, 0, MODE_EMA, PRICE_CLOSE);

            bool releu = false;

            if(hFastTmp != INVALID_HANDLE && hSlowTmp != INVALID_HANDLE)
            {
               double fTmp[];
               double sTmp[];

               ArrayResize(fTmp, 3);
               ArrayResize(sTmp, 3);
               ArraySetAsSeries(fTmp, true);
               ArraySetAsSeries(sTmp, true);

               if(CopyBuffer(hFastTmp, 0, 0, 3, fTmp) > 0 &&
                  CopyBuffer(hSlowTmp, 0, 0, 3, sTmp) > 0 &&
                  fTmp[1] > 0.0 && sTmp[1] > 0.0 &&
                  (MathAbs(fTmp[1] - bidRef) / bidRef) <= 0.25 &&
                  (MathAbs(sTmp[1] - bidRef) / bidRef) <= 0.25)
               {
                  fast[1] = fTmp[1];
                  fast[2] = fTmp[2];
                  slow[1] = sTmp[1];
                  slow[2] = sTmp[2];
                  releu = true;
               }
            }

            if(hFastTmp != INVALID_HANDLE)
               XAI_HandleReleaseIfUnowned(hFastTmp);

            if(hSlowTmp != INVALID_HANDLE)
               XAI_HandleReleaseIfUnowned(hSlowTmp);

            // v1.2.195 - P1.3592: TERCEIRA VIA. O iMA pode devolver lixo com a
            // serie de preco sa (medido em USDBRL e USDCOP, 10/11/2026): nesse
            // caso os FECHOS sao a unica fonte fiavel e a EMA e recalculada
            // localmente a partir deles. Se passar, o simbolo volta a ter
            // leitura e deixa de negar entrada por defeito de leitura.
            if(!releu)
            {
               double localFast1 = 0.0;
               double localFast2 = 0.0;
               double localSlow1 = 0.0;
               double localSlow2 = 0.0;

               if(SignalEmaFromCloses(symbol, PERIOD_CURRENT, FastEMA, bidRef, localFast1, localFast2) &&
                  SignalEmaFromCloses(symbol, PERIOD_CURRENT, SlowEMA, bidRef, localSlow1, localSlow2))
               {
                  fast[1] = localFast1;
                  fast[2] = localFast2;
                  slow[1] = localSlow1;
                  slow[2] = localSlow2;
                  releu   = true;

                  if(AccountLogGatePodeImprimir("sigemalocal_" + symbol, 3600))
                     Print("[SIGNAL] EMA RECALCULADA | ", symbol, " | quem mediu=", _Symbol,
                           " | o iMA devolveu series fora de escala e a EMA foi recalculada dos fechos",
                           " | EMAfast=", DoubleToString(fast[1], _Digits),
                           " | EMAslow=", DoubleToString(slow[1], _Digits),
                           " | bid=", DoubleToString(bidRef, _Digits),
                           " | aviso 1x/hora por conta e simbolo");
               }
            }

            if(!releu)
            {
               g_sigNoRead++;

               if(AccountLogGatePodeImprimir("signolixo_" + symbol, 600))
                  Print("[SIGNAL] SEM LEITURA | ", symbol, " | quem mediu=", _Symbol,
                        " | series de EMA implausiveis e fechos tambem fora de escala | EMAfast=", DoubleToString(fast[1], _Digits),
                        " | EMAslow=", DoubleToString(slow[1], _Digits),
                        " | bid=", DoubleToString(bidRef, _Digits),
                        " | cache DESCARTADO");

               return 0;
            }
         }
      }
   }

   int sinalLocal = 0;   // D-141: filtro "metade forte" revertido - era impossivel (BUY pedia RSI<45 e >50)

   if(fast[1]>slow[1] && rsi[1]<RSIPullbackBuy && rsi[1]>rsi[2])
      sinalLocal = 1;
   else if(fast[1]<slow[1] && rsi[1]>RSIPullbackSell && rsi[1]<rsi[2])
      sinalLocal = -1;

   // v1.2.244 (25/11/2026) - P1.3675: O SINAL PASSA A PEDIR A MESMA CONFIRMACAO
   // QUE O VALIDADOR VAI EXIGIR (M15).
   // MEDIDO no run 01-08/10/2026 (GOLD M5): 4835 resumos de scanner com
   // "sinais=3 | trades=0 | bloqueios=3 | AllowTrade=3" e 797 linhas
   // "[VALIDATION] BLOCK | MTF | GOLD". O gerador emitia BUY com EMA20>EMA50
   // no M5 enquanto a M15 estava do outro lado, e o sinal nascia condenado:
   // 100% dos sinais morriam numa guarda que o proprio gerador podia ter
   // consultado. Agora a direcao so nasce se a M15 confirmar. A guarda do
   // validador continua ligada (EnableMTFConfirmation) e passa a concordar
   // com o gerador - nada e desligado e nada e afrouxado.
   if(sinalLocal == 1 && !ConfirmBuyMTF(symbol))
      sinalLocal = 0;

   if(sinalLocal == -1 && !ConfirmSellMTF(symbol))
      sinalLocal = 0;

   if(sinalLocal != 0)
   {
      static string   dirSim[64];
      static int      dirVal[64];
      static datetime dirTs[64];
      static int      dirN = 0;

      int idxDir = -1;

      for(int di = 0; di < dirN; di++)
         if(dirSim[di] == symbol)
           {
            idxDir = di;
            break;
           }

      if(idxDir < 0 && dirN < 64)
        {
         idxDir = dirN;
         dirSim[idxDir] = symbol;
         dirVal[idxDir] = 0;
         dirN++;
        }

      bool imprimirSinal = false;

      if(idxDir >= 0)
        {
         datetime agoraSinal = TimeCurrent();

         // P1.3522 (v1.2.193) - MEDIDO em 10/11/2026: dirSim/dirVal/dirTs sao
         // static (RAM) e cada recarga de grafico apaga-os, portanto a leitura
         // antiga volta a parecer NOVA. Foi assim que a mesma linha
         //   [SIGNAL] BUY | XAUUSD | RSI[1]=38.80
         // saiu 8 vezes entre 10:07:57 e 10:48:20 com o RSI identico, contra a
         // regra de 1 linha por hora. A ultima direcao PUBLICADA passa a viver
         // em GlobalVariable por CONTA e simbolo (o mesmo desenho do latch e do
         // cooldown em Core/MarketScanner.mqh), que sobrevive a recarga; o portao
         // persistente AccountLogGatePodeImprimir continua a mandar na repeticao.
         // Nenhuma regra de sinal, lote, alvo, stop ou risco muda: so a mensagem.
         string gvDir  = "XAI_PRO_SIGDIR_" + symbol + "_" +
                         IntegerToString((long)AccountInfoInteger(ACCOUNT_LOGIN));
         bool   temGV  = GlobalVariableCheck(gvDir);
         int    dirPub = temGV ? (int)GlobalVariableGet(gvDir) : 0;
         bool   mudou  = (dirPub != sinalLocal);
         bool   venceu = (!temGV || (agoraSinal - dirTs[idxDir]) >= 3600);

         if(mudou || venceu)
           {
            if(mudou || AccountLogGatePodeImprimir("sig_dir_" + symbol, 3600))
              {
               imprimirSinal = true;
               GlobalVariableSet(gvDir, (double)sinalLocal);
              }
           }

         dirVal[idxDir] = sinalLocal;
         dirTs[idxDir]  = agoraSinal;
        }

      if(logOnce && imprimirSinal)
         Print("[SIGNAL] ", (sinalLocal > 0 ? "BUY" : "SELL"),
               " | ", symbol,
               " | quem mediu=", _Symbol,
               " | RSI[1]=", DoubleToString(rsi[1], 2));

      return sinalLocal;
   }

   //--------------------------------------------------
   // v1.2.94 (02/11/2026) - P1.82: chegou aqui, o simbolo FOI lido e a
   // regra e que nao pediu entrada. 1 linha/15 min por simbolo (11
   // simbolos = 44/hora) para provar leitura viva sem encher o journal.
   //--------------------------------------------------
   g_sigNeutral++;

   static string   neuSim[];
   static datetime neuHora[];

   int nIdx = -1;

   for(int ni = 0; ni < ArraySize(neuSim); ni++)
      if(neuSim[ni] == symbol)
        {
         nIdx = ni;
         break;
        }

   if(nIdx < 0)
     {
      nIdx = ArraySize(neuSim);
      ArrayResize(neuSim, nIdx + 1);
      ArrayResize(neuHora, nIdx + 1);
      neuSim[nIdx]  = symbol;
      neuHora[nIdx] = 0;
     }

   // P2.02: o NEUTRO saia 1x/15 min em CADA grafico, com tendencia, EMA50,
   // EMA200 e RSI iguais nos 15 graficos. Passa a 1x/hora por simbolo e por
   // CONTA (sig_neu_): e estado, nao evento, e o mesmo mercado para todos.
   if(neuHora[nIdx] == 0 || (logNow - neuHora[nIdx]) >= 3600)
     {
      if(!AccountLogGatePodeImprimir("sig_neu_" + symbol, 3600))
         return 0;

      neuHora[nIdx] = logNow;

      int dg = (int)SymbolInfoInteger(symbol, SYMBOL_DIGITS);

      if(dg <= 0)
         dg = 5;

      Print("[SIGNAL] NEUTRO | ", symbol, " | quem mediu=", _Symbol,
            " | tendencia=", (fast[1] > slow[1] ? "ALTA" : "BAIXA"),
            " | EMA50=", DoubleToString(fast[1], dg),
            " EMA200=", DoubleToString(slow[1], dg),
            " | RSI[1]=", DoubleToString(rsi[1], 2),
            " RSI[2]=", DoubleToString(rsi[2], 2),
            " | pede: BUY RSI<", DoubleToString(RSIPullbackBuy, 1), " e a subir",
            " | SELL RSI>", DoubleToString(RSIPullbackSell, 1), " e a descer");
     }

   return 0;
}

#endif
