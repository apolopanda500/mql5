//+------------------------------------------------------------------+
//| RiskWatch.mq5                                                    |
//| Alertas dinamicos de risco para MetaTrader 5.                    |
//|                                                                  |
//| NAO NEGOCIA. Nao envia, modifica, move nem fecha ordens.          |
//| Le conta e posicoes e avisa quando o risco muda de patamar.       |
//|                                                                  |
//| Nao existe preco fixo nem nivel travado. Todos os limiares sao    |
//| relativos: multiplos de ATR (volatilidade actual), percentagem do |
//| balance, nivel de margem e preco estimado de liquidez. Se o       |
//| mercado muda de regime, o alerta acompanha sozinho.               |
//|                                                                  |
//| Camadas de alerta:                                               |
//|   1) Conta      - perda flutuante % do balance, margin level.     |
//|   2) Simbolo    - exposicao, break-even do cluster, preco de      |
//|                   liquidez (stop out) em ATR.                      |
//|   3) Posicao    - distancia adversa em ATR, posicao sem SL.       |
//|   4) Toque      - som no instante em que o preco toca a linha.    |
//|                   Por omissao vigia SO as linhas horizontais      |
//|                   desenhadas no grafico; as camadas 1-3 estao     |
//|                   desligadas (RiskAlerts=false).                  |
//|   5) Fecho      - som quando uma posicao fecha (CloseAlerts, off por    |
//|                   omissao: por omissao so o toque na linha interrompe). |
//|                                                                  |
//| Robustez: ATR recalculado no maximo uma vez por barra, cooldown   |
//| por chave persistido em GlobalVariable (sobrevive a reinicio),    |
//| avaliacao throttled e reavaliacao imediata em OnTradeTransaction.  |
//|                                                                  |
//| Para usar dentro do XAU_AI_PRO (sem runner separado):             |
//|   #include <RiskWatch\RiskAlertManager.mqh>                       |
//|   CRiskAlertManager g_risk;                                       |
//|   OnInit  -> g_risk.Init(...);                                    |
//|   OnTick  -> g_risk.Evaluate();                                   |
//|   OnDeinit-> g_risk.Deinit();                                     |
//+------------------------------------------------------------------+
#property copyright "RiskWatch"
#property version   "1.00"
#property description "Alertas dinamicos de risco (ATR, % do balance, margem, break-even, liquidez). Nao negocia."

#include <RiskWatch\RiskAlertManager.mqh>

//--- filtros de posicoes
input string          SymbolFilter      = "";              // Simbolos a vigiar (CSV, vazio = todos)
input long            MagicFilter       = 0;               // Magic a vigiar (0 = qualquer)
input bool            OnlyManual        = false;           // Apenas posicoes manuais (magic 0)

//--- volatilidade (limiar relativo)
input ENUM_TIMEFRAMES ATRTimeframe      = PERIOD_H1;       // Timeframe do ATR
input int             ATRPeriod         = 14;              // Periodo do ATR
input double          WarnATR           = 1.0;             // Aviso: distancia adversa em ATR
input double          CritATR           = 2.0;             // Critico: distancia adversa em ATR
input bool            WarnNoSL          = true;            // Avisar posicao sem Stop Loss

//--- conta
input double          LossWarnPct       = 3.0;             // Aviso: perda flutuante % do balance
input double          LossCritPct       = 6.0;             // Critico: perda flutuante % do balance
input double          MarginWarn        = 300.0;           // Aviso: margin level %
input double          MarginCrit        = 150.0;           // Critico: margin level %
input double          StopOutLevel      = 20.0;            // Stop out do broker % (para preco de liquidez)
input double          StopoutWarnATR    = 6.0;             // Aviso: liquidez (posicoes+pendentes) a menos de N ATR
input double          StopoutCritATR    = 3.0;             // Critico: liquidez (posicoes+pendentes) a menos de N ATR

//--- ritmo e notificacao
input int             EvalSeconds       = 2;               // Intervalo minimo entre avaliacoes (s)
input int             TimerSeconds      = 2;               // Periodo do timer (s)
input int             CooldownSec       = 1800;            // Cooldown por alerta (s)
input bool            TouchAlerts       = true;            // Tocar som quando o preco toca o nivel (linha)
input double          TouchRearmATR     = 0.20;            // Rearme do toque: distancia (x ATR) para voltar a poder tocar
input bool            WatchChartLines   = true;            // Vigiar tambem as linhas horizontais do grafico
input string          ChartLinePrefix   = "";              // So linhas com este prefixo (vazio = todas)
input bool            RiskAlerts        = false;           // Alertas calculados (ATR, % balance, margem, exposicao)
input bool            CloseAlerts       = false;           // Avisar (com som) quando uma posicao fecha (evento, nao repeticao)
input bool            ExposureAlerts    = true;            // Avisar exposicao de ordens pendentes (valor de face)
input double          ExposureWarnPct   = 15.0;            // Aviso: perda com movimento adverso de 1% (% do equity)
input double          ExposureCritPct   = 40.0;            // Critico: perda com movimento adverso de 1% (% do equity)
input bool            InfoAlerts        = false;           // Alertar tambem informativos (break-even/liquidez)
input bool            Push              = false;           // Enviar push para o telemovel
input bool            Sound             = true;            // Tocar som no alerta
input bool            AlertPopup        = false;           // Mostrar janela Alert() (popup) alem do som e do log
input string          SoundFile         = "alert2.wav";    // Ficheiro de som (MQL5\Files ou Sounds)
input bool            Draw              = true;            // Desenhar linhas no grafico
input bool            ShowComment       = true;            // Mostrar resumo no canto do grafico
input bool            Verbose           = false;           // Log detalhado

//--- estado
CRiskAlertManager     g_risk;
bool                  g_ready      = false;
ulong                 g_lastEvalMs = 0;
int                   g_intervalMs = 2000;

//+------------------------------------------------------------------+
//| Reavalia com throttle. Chamado por OnTick, OnTimer e transaccoes. |
//+------------------------------------------------------------------+
void RunEvaluate()
  {
   if(!g_ready)
      return;

   const ulong nowMs = GetTickCount();

   if(g_lastEvalMs != 0 && (nowMs - g_lastEvalMs) < (ulong)g_intervalMs)
      return;

   g_lastEvalMs = nowMs;

   g_risk.Evaluate();

   if(ShowComment)
      Comment(g_risk.Summary());
  }

//+------------------------------------------------------------------+
int OnInit()
  {
   int secs = EvalSeconds;

   if(secs < 1)
      secs = 1;

   g_intervalMs = secs * 1000;

   int timerSecs = TimerSeconds;

   if(timerSecs < 1)
      timerSecs = 1;

   const bool ok = g_risk.Init(SymbolFilter, MagicFilter, OnlyManual,
                               ATRTimeframe, ATRPeriod,
                               WarnATR, CritATR,
                               LossWarnPct, LossCritPct,
                               MarginWarn, MarginCrit, StopOutLevel,
                               WarnNoSL, CooldownSec,
                               Push, Sound, SoundFile,
                               Draw, Verbose, InfoAlerts, StopoutWarnATR, StopoutCritATR,
                               TouchAlerts, WatchChartLines, ChartLinePrefix,
                               RiskAlerts, CloseAlerts);

   if(!ok)
     {
      Print("[RW] falha ao iniciar o gestor de alertas");
      return INIT_FAILED;
     }

   g_ready = true;

   // Camada estrutural (pendentes): independente de ATR e de % do balance,
   // por isso fica ligada mesmo com RiskAlerts=false.
   g_risk.SetExposureAlerts(ExposureAlerts, ExposureWarnPct, ExposureCritPct);
   g_risk.SetPopupAlerts(AlertPopup);
   g_risk.SetTouchRearm(TouchRearmATR);

   if(!EventSetTimer(timerSecs))
      PrintFormat("[RW] EventSetTimer falhou | erro=%d (segue apenas por OnTick)", GetLastError());

   // Os avisos do journal/som nao dependem da permissao de trading do terminal
   // (essa permissao so diz se ordens podem sair). Anuncia-se o canal pedido,
   // em vez de dizer "alertas=terminal permite" com base no trading.
   string canais = "journal";

   if(Sound)
      canais = canais + "+som";

   if(AlertPopup)
      canais = canais + "+janela";

   if(Push)
      canais = canais + "+push";

   PrintFormat("[RW] RiskWatch activo | simbolo do grafico=%s | avaliacao a cada %ds | timer=%ds | canais=%s",
               _Symbol, secs, timerSecs, canais);

   // Primeira passagem imediata: nao espera pelo primeiro tick/timer.
   RunEvaluate();

   return INIT_SUCCEEDED;
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();

   if(g_ready)
     {
      g_risk.Deinit();
      g_ready = false;
     }

   Comment("");
   PrintFormat("[RW] RiskWatch removido | motivo=%d", reason);
  }

//+------------------------------------------------------------------+
void OnTick()
  {
   RunEvaluate();

   // Toque no nivel: verificado em cada tick, sem throttle, para o som sair
   // no instante em que o preco cruza a linha e nao ate 2s depois.
   if(g_ready)
      g_risk.TouchCheck();
  }

//+------------------------------------------------------------------+
void OnTimer()
  {
   RunEvaluate();

   if(g_ready)
      g_risk.TouchCheck();
  }

//+------------------------------------------------------------------+
//| Posicao aberta, fechada ou alterada: reavalia de imediato.        |
//+------------------------------------------------------------------+
void OnTradeTransaction(const MqlTradeTransaction &trans,
                        const MqlTradeRequest &request,
                        const MqlTradeResult &result)
  {
   // Fecho (total ou parcial) de posicao: avisa com som.
   if(trans.type == TRADE_TRANSACTION_DEAL_ADD && trans.deal != 0 && g_ready)
      g_risk.DealClosed(trans.deal);

   g_lastEvalMs = 0;
   RunEvaluate();
  }
//+------------------------------------------------------------------+