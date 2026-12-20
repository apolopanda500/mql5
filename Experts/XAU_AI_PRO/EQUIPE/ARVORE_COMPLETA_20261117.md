# XAU_AI_PRO - ARVORE COMPLETA DO PROJETO (EA + APP)

> Documento de apresentacao. Levantado por **DELTA** em **17/11/2026 16:35** lendo a arvore real em disco (`MQL5\Experts\XAU_AI_PRO` e `MQL5\Files\XAU_AI_PRO`) e o cabecalho de cada ficheiro de codigo.
> **Nada aqui e' de memoria:** cada linha "serve para" saiu do cabecalho do proprio ficheiro. Onde o cabecalho nao diz nada, esta escrito `-`.
> Contagem: **115 ficheiros de codigo MQL5** no EA (**1 909 492 B** somados) e **~260 ficheiros de codigo** no app (`app/` 44, `backend/` 56, `core/src` 34, `frontend/src` 243, `Python/` 13, `mcp/` 4).

### Como ler este documento

| Seccao | Responde a |
|---|---|
| **0** | Duas premissas da conversa que o disco desmente (versao e janela) |
| **1** | As cinco camadas e o desenho de comunicacao |
| **2** | **EA, ficheiro a ficheiro**: 115 modulos com bytes, linhas e responsabilidade |
| **3** | **App, pasta a pasta**: `app/`, `backend/`, `core/` Rust, `frontend/`, `Python/`, `mcp/` |
| **4** | O fluxo medido, com o **`system_status.json` campo a campo** (quem escreve, quem le, o que engana) |
| **5** | **15 desvios** entre o que os documentos dizem e o que esta' no disco |
| **6** | O **gateway Python**: porta, autenticacao, ~120 rotas, resposta real de cada uma, onde vivem os modelos |
| **7** | As **regras da IA**: como o score nasce (`GetAIConfidence`), quem decide (`GetCombinedSignal`) e como o aprendizado o multiplica |
| **8** | O **nucleo Rust**: as seis verificacoes de risco e os **tres conjuntos de limites** que convivem |
| **9** | Os **numeros de hoje**: forward, G11, os 12 gates e o que bloqueia cada um dos 9 vermelhos |

---

## 0. Duas premissas a corrigir antes de ler

Duas coisas que circulam na conversa nao batem com o disco hoje. Corrijo antes de apresentar, porque um documento que repete um numero errado nao serve para apresentar:

| Premissa | Medido | Fonte |
|---|---|---|
| "app versao **1.2.9** no `Docs/version.json`" | **`Docs/version.json` diz `"version": "1.2.191"`**, `updated_at` 2026-11-13, `identifier` `com.xau-ai-pro.desktop`, `mainBinaryName` `XAU AI PRO`, `gateway_build_suffix` `universal`. O **`1.2.9` que aparece em quase todos os cabecalhos do EA e' banner congelado de setembro** - o `#define` real do EA e' `EA_VERSION_STRING "1.2.214"` (`Enterprise\VersionManager.mqh:14`) com `#property version "1.414"` (`XAU_AI_PRO.mq5:36`; a formula `#property` e' `minor*100+patch` = 4*100+14). O `1.2.191` do `Docs\version.json` tambem esta' **tres versoes atras** do binario (v. §5, D-04). Ou seja: **1.2.9 e' texto de cabecalho, nao versao de produto.** | `Files\XAU_AI_PRO\Docs\version.json`, `Files\XAU_AI_PRO\Tools\HANDOFF.md` |
| "forward test iniciado em **09/11**" | **Nao.** A janela de 09/11 foi descartada, a de 11/11 tambem, e a **unica valida hoje** e' **16/11/2026 19:00 servidor -> 16/12/2026 19:00 servidor** (19:00 = 14:00 local, offset medido de +5 h; a primeira declaracao, gravada as 10:38, dizia 15:29 e foi **reancorada para 19:00 por D-194**, com Dia 1 = 16/11). Reancorada pela **Opcao B do DONO** (D-178) e ratificada pelo DELTA as 10:33 de 16/11. Hoje corre o **dia 2 de 30**, com **0 dias completos**. | `EQUIPE\FORWARD\DECLARADO.json`, `GATE_REAL.md` sec. 4 e 9 |

---

## 1. O projeto em cinco camadas

| Camada | Onde vive | Linguagem | Papel | Estado |
|---|---|---|---|---|
| **Motor de trading** | `MQL5\Experts\XAU_AI_PRO` | MQL5 | Decide e executa. 115 modulos, 1 EA (`XAU_AI_PRO.mq5`, 2 756 linhas) | **v1.2.214**, MD5 `844081BF...`, 1 066 188 B, 16/11 09:45:57 |
| **Gateway local** | `Files\XAU_AI_PRO\backend` | Python / FastAPI | Serve a IA ao EA e a API ao app. **Escuta em 127.0.0.1:9027** | no ar (pid 1616, `python`), build `xau-ai-pro-1.2.191-universal-20261113` |
| **App desktop** | `Files\XAU_AI_PRO\app` | Python / Tkinter | Interface do operador: 11 abas | 1.2.191 |
| **Core nativo** | `Files\XAU_AI_PRO\core` | Rust | Sessao MT5, WebSocket, risco, backtest, updates | 34 modulos |
| **App web / frontend** | `Files\XAU_AI_PRO\frontend` | TypeScript / React / Vite | UI alternativa e site | ~240 ficheiros em `src` |
| **Pipeline de ML** | `Files\XAU_AI_PRO\Python` | Python | Treino, inferencia, registo de modelos, reconciliacao | 13 ficheiros |

```
Operador
   |  interface
   +--> app/ (Tkinter, 11 abas)  ---> backend/ (FastAPI)
   +--> frontend/ (React)        ---> backend/
                                        |
                                        +--> Python/ (modelos .pkl / registry)
                                        +--> 127.0.0.1:9027  <---- WebRequest ----+
                                        |                                        |
MT5 terminal <--- EA (MQL5) --- WebRequest POST /api/ai/predict?symbol=XAUUSD   |
   |                    |                                                        |
   |                    +--> Files\Data\system_status.json (retrato do EA)       |
   |                    +--> Files\Data\XAU_AI_PRO_heartbeat.json (watchdog)     |
   +-- 13 graficos, 1 EA por grafico, magic 2026001 ----------------------------+
```

---

## 2. EA - `MQL5\Experts\XAU_AI_PRO`

### 2.1 Raiz

| Ficheiro | B | L | Serve para |
|---|---|---|---|
| `XAU_AI_PRO.mq5` | 121 173 | 2 756 | **Entry point do EA.** `OnInit`/`OnTick`/`OnDeinit`/`OnTimer`, inclui todos os modulos, arranca o pipeline. E' o unico ficheiro que se compila |
| `XAU_AI_PRO.mqproj` | 14 290 | 640 | Projeto do MetaEditor: lista de modulos e ordem de inclusao |
| `DiagGateSelfTest.mq5` | 9 067 | 151 | **Script de auto-teste do portao de diagnostico** (`Monitoring/DiagGate.mqh`) |
| `XAU_AI_PRO_Momentum.set` | 2 363 | 92 | Preset de inputs: perfil Momentum |
| `XAU_AI_PRO_Reversal.set` | 2 250 | 86 | Preset de inputs: perfil Reversal |
| `XAU_AI_PRO_Tendencia.set` | 2 411 | 92 | Preset de inputs: perfil Tendencia |
| `XAU_AI_PRO.ex5` | 1 066 188 | - | **Binario declarado na janela** (MD5 `844081BF2D51D6A4072B150C3DDC6EBD`) |

### 2.2 `Core/` - o miolo (32 modulos)

| Ficheiro | B | L | Serve para |
|---|---|---|---|
| `Config.mqh` | 96 715 | 1 742 | **Todos os `input`s do EA.** Aqui vivem `RiskPercent`, `MaxDailyLossPercent`, `MaxDrawdownPercent`, `AIGatewayUrl`, `AIRequestTimeoutMs` (linha 65 = 15 000 ms), `AvoidHoursGMT` |
| `ExecutionEngine.mqh` | 55 742 | 1 157 | Execucao de ordens, com correcoes datadas (v1.2.52) |
| `SignalCore.mqh` | 32 300 | 688 | **Geracao de sinal tecnico v1.** Cache de handles do sinal (P1.123); e' aqui que vive a condicao de short (`fast[1]<slow[1]`, EMA50<EMA200) |
| `SignalCoreV2.mqh` | 13 237 | 341 | **Sinal v2, paralelo ao v1** - hipotese de breakout de tendencia. Nao substitui o v1 |
| `PositionManager.mqh` | 31 118 | 800 | Gestao de posicoes do EA (existe posicao do EA?) |
| `MCPServer.mqh` | 29 174 | 641 | **Serve o EA a agentes de IA via MCP** - expoe funcionalidades do EA por Model Context Protocol |
| `MarketScanner.mqh` | 27 654 | 646 | **Varre todos os simbolos e conta sinais.** E' a fonte do `[SCANNER] RESUMO` que o forward mede; latch global por vela |
| `DecisionEngine.mqh` | 22 959 | 712 | Decisao final; desde v1.2.10 usa a memoria de aprendizado persistente |
| `ValidationEngine.mqh` | 16 823 | 492 | Filtros de validacao (ADX, score, horas); conta bloqueios por motivo |
| `SymbolManager.mqh` | 17 579 | 456 | Universo de simbolos do EA; `SymbolsFromMarketWatch` decide se herda o Market Watch |
| `TradePipeline.mqh` | 12 173 | 282 | **Funil:** scanner -> validacao -> gate -> execucao. Emite `[TRADE PIPELINE]` e `[SCANNER] TRADE SUCCESS` |
| `KillSwitch.mqh` | 11 001 | 241 | **Botao de emergencia** (F2.1 do PLANO_10_10, bloqueante para conta real) |
| `RiskEngine.mqh` | 11 206 | 267 | Normalizacao de volume pelo step do simbolo |
| `TradeGate.mqh` | 9 302 | 180 | **Fonte unica de verdade sobre negociar ou nao** (P1.61) |
| `RealAccountGuard.mqh` | 8 496 | 182 | **Guarda de conta real** (v1.2.37) - impede treino em conta real |
| `StateMachine.mqh` | 6 205 | 177 | Maquina de estados do pipeline (`PipelineState`) |
| `SymbolValidator.mqh` | 5 158 | 169 | Validacao de execucao real por simbolo |
| `SessionState.mqh` | 5 044 | 157 | **Persistencia do estado da sessao** (antes vivia so em memoria) |
| `RiskHub.mqh` | 5 047 | 156 | **Fonte unica das metricas de risco diario**, persistida em GlobalVariable |
| `PermState.mqh` | 4 810 | 83 | Leitura da permissao de negociacao (P1.3590, v1.2.194) |
| `OrderManager.mqh` | 4 497 | 152 | Envio e acompanhamento de ordens |
| `RiskCenter.mqh` | 4 295 | 130 | Fachada unica de decisao de risco para novas entradas (ETAPA 15.5) |
| `StalenessGuard.mqh` | 3 619 | 92 | **Cotacao velha nao opera** (F2.9); `MaxSymbolTickAgeSec` |
| `PerformanceAnalyzer.mqh` | 3 537 | 124 | Metricas de desempenho do EA |
| `EnvironmentManager.mqh` | 2 298 | 65 | Deteta demo/real/contest; v1.2.211 corrigiu o guarda que falhava para o lado perigoso (P1.3640) |
| `BrokerConfig.mqh` | 1 560 | 40 | Parametros por corretora |
| `TradeController.mqh` | 1 501 | 51 | "Pode operar?" |
| `SystemManager.mqh` | 1 452 | 43 | Arranque/estado do sistema |
| `PathManager.mqh` | 1 434 | 57 | Caminhos de ficheiros no sandbox do terminal |
| `CompatibilityManager.mqh` | 1 393 | 36 | Compatibilidade entre versoes/builds |
| `TimeFrameManager.mqh` | 968 | 43 | Resolucao de timeframes |
| `BrokerInfo.mqh` | 1 061 | 45 | Informacao da corretora |

### 2.3 `AI/` - a camada de IA do lado MQL5 (10 modulos)

| Ficheiro | B | L | Serve para |
|---|---|---|---|
| `AIConnector.mqh` | 67 695 | 1 723 | **O cliente HTTP da IA.** Faz o `WebRequest` para `127.0.0.1:9027/api/ai/predict`, trata 1001/1003, cache, timeout e o estado "cego" |
| `LearningHistory.mqh` | 33 990 | 928 | **Aprendizado pelo historico REAL.** Substitui a `AILearningMemory` original, que era volatil (zerava). v1.2.10 |
| `AIEngine.mqh` | 23 887 | 629 | Motor de IA: junta sinal tecnico + previsao, aplica confianca e limiar |
| `DataLogger.mqh` | 12 943 | 450 | Registo de dados por simbolo para o dataset |
| `Dataset.mqh` | 11 643 | 388 | **Ring buffer + export seguro** do dataset de treino (`TradeData`) |
| `ModelGovernance.mqh` | 5 690 | 116 | **Governanca de modelos** (ML Gov E15/E16) - que modelo esta publicado, por simbolo |
| `AILearningMemory.mqh` | 5 019 | 189 | Memoria de aprendizado em RAM (a versao antiga, volatil) |
| `AdaptiveWeights.mqh` | 4 098 | 168 | Pesos adaptativos por desempenho recente |
| `AIClient.mqh` | 3 495 | 139 | Cliente simples de IA (camada fina sobre o AIConnector) |
| `AIMetrics.mqh` | 3 207 | 90 | Accuracy / precision / recall / directional accuracy em memoria |

### 2.4 `Filters/` - o que impede a entrada (10 modulos)

| Ficheiro | B | L | Serve para |
|---|---|---|---|
| `GlobalScenario.mqh` | 24 796 | 635 | Cenario global: classe de ativo, sessao e correlacao |
| `MarketIntelligence.mqh` | 21 075 | 562 | Sistema de inteligencia de mercado v1.1 |
| `MarketScenario.mqh` | 18 456 | 405 | Cenario global (v1.2.21) |
| `TrendFilter.mqh` | 15 856 | 414 | Filtro de tendencia; v1.2.207 corrigiu handle->dono (P1.3602) |
| `NewsFilter.mqh` | 14 273 | 401 | **Filtro de noticias** com calendario nativo do MT5; estados explicitos |
| `CostGate.mqh` | 12 724 | 261 | **Trava de custo por operacao:** spread + comissao vs alvo em US$ |
| `MultiTimeframeFilter.mqh` | 7 623 | 362 | Confirmacao multi-timeframe |
| `MarketRegime.mqh` | 3 699 | 110 | Regime de mercado (substituiu o antigo MarketAnalyzer) |
| `SpreadFilter.mqh` | 3 283 | 134 | Filtro de spread em points |
| `SessionFilter.mqh` | 2 767 | 97 | Horas proibidas (`AvoidHoursGMT`) |

### 2.5 `Indicators/` - leitura de mercado (9 modulos)

| Ficheiro | B | L | Serve para |
|---|---|---|---|
| `VolatilityFilter.mqh` | 53 160 | 1 092 | **ATR real** - aqui vive `GetATR()`; teto de plausibilidade do ATR |
| `ADX.mqh` | 21 782 | 577 | ADX com metricas de leitura valida/indisponivel |
| `RSI.mqh` | 10 333 | 300 | RSI com cache de handle por simbolo (P1.86) |
| `HandleRegistry.mqh` | 6 809 | 152 | **O numero do handle nao diz o que e'** -> registo handle->dono (P1.3602) |
| `SymbolDataReady.mqh` | 5 620 | 122 | Porteiro de serie por simbolo (P1.113) |
| `SeriesIdentity.mqh` | 4 534 | 100 | Identidade julgada nos dados, nao no handle (P1.3597) |
| `MarketPulse.mqh` | 4 408 | 118 | Regime de movimento: volume + velocidade do preco |
| `TrendStrength.mqh` | 3 022 | 124 | Forca de tendencia EMA fast/slow |
| `ATR.mqh` | 1 161 | 23 | Stub que aponta para `VolatilityFilter.mqh` (historico P2.11) |

### 2.6 `Monitoring/` - o que deixa rasto (21 modulos)

| Ficheiro | B | L | Serve para |
|---|---|---|---|
| `HealthMonitor.mqh` | 33 083 | 836 | **Sistema central de saude** - produz o `Overload=RECOVERY_OK` e o `[STATUS] HEALTHY` |
| `ProductionChecklist.mqh` | 28 724 | 660 | Checklist de prontidao para producao (ETAPA 10 v2.0) |
| `ReplayEngine.mqh` | 23 670 | 740 | Reproduz decisoes/eventos historicos |
| `Diagnostics.mqh` | 21 068 | 715 | Diagnostics PRO: multi-simbolo, Python, JSON, dataset |
| `Logger.mqh` | 21 029 | 682 | **Logger enterprise** - formato e destino de todas as linhas do journal |
| `AuditLog.mqh` | 20 851 | 650 | Auditoria: decisoes em CSV |
| `TradeLogger.mqh` | 19 059 | 494 | Registo de trades; guarda o historico do defeito P1.16 |
| `ValidationChecklist.mqh` | 16 041 | 331 | Validacao READY / WARNING / BLOCKED |
| `PerformanceAnalyzer.mqh` | 15 372 | 641 | Analise de desempenho (`TradeRecord`) |
| `Statistics.mqh` | 13 938 | 485 | Estatisticas diarias, semanais e mensais |
| `TradeLoggerSQLite.mqh` | 12 618 | 319 | Trades em SQLite nativo do MQL5 |
| `AccountLogGate.mqh` | 12 556 | 232 | **Portao de log por conta+motivo** (P1.73) - e' a razao de o `1003` ser um PISO e nao um total (max 1 linha / 300 s) |
| `EventEmitter.mqh` | 12 613 | 348 | Event Stream (ETAPA 15.6) - alimenta o `event_reader` do app |
| `SystemStatus.mqh` | 11 352 | 276 | **Gera `Files\Data\system_status.json`** - o retrato usado pelo `forward-gate.ps1` |
| `DiagGate.mqh` | 11 203 | 238 | **Portao de diagnostico do journal** - abafa linhas repetidas |
| `OperatorBrief.mqh` | 10 076 | 212 | Resumo para o operador ("quero entender o que o EA esta fazendo") |
| `BacktestAnalyzer.mqh` | 9 747 | 337 | Cada trade do tester em `BacktestReport.csv` |
| `QuantValidator.mqh` | 9 212 | 270 | Validacao quantitativa (E14) |
| `ForwardTestRunner.mqh` | 9 085 | 239 | **Runner do forward test** (E13) |
| `EventLock.mqh` | 4 048 | 99 | Lock global de escrita (F4) |
| `Dashboard.mqh` | 3 991 | 167 | Objetos de dashboard no grafico |

### 2.7 `Management/` - saida e protecao (5 modulos)

| Ficheiro | B | L | Serve para |
|---|---|---|---|
| `MoneyLadder.mqh` | 24 578 | 438 | **Escada de saida em DINHEIRO**, nao em pontos nem em R (v1.2.214) |
| `BreakEven.mqh` | 7 104 | 183 | Move o stop para o preco de abertura; usa o stop level do broker |
| `PortfolioManager.mqh` | 2 912 | 136 | Visao de carteira entre simbolos |
| `EquityProtection.mqh` | 2 788 | 114 | Protecao por equity |
| `DailyRisk.mqh` | 1 846 | 79 | Risco diario - delega no SafetyManager |

### 2.8 `Enterprise/` - endurecimento (24 modulos)

| Ficheiro | B | L | Serve para |
|---|---|---|---|
| `VersionManager.mqh` | 236 337 | 249 | **Versao padronizada, build date, estado dos modulos.** Sem auto-update: atualizacao so manual/controlada |
| `CircuitBreaker.mqh` | 37 225 | 1 250 | Disjuntor: corta a operacao em falhas repetidas |
| `BackupManager.mqh` | 35 507 | 1 153 | Backup de estado e ficheiros (v2.0) |
| `OrderRetry.mqh` | 21 725 | 806 | Nova tentativa de ordem com politica |
| `SmartExecution.mqh` | 20 643 | 775 | Núcleo da execucao inteligente |
| `SafetyManager.mqh` | 20 415 | 620 | Limites de seguranca globais |
| `NotificationCenter.mqh` | 18 244 | 439 | Notificacoes (push/mail/alertas) |
| `ConfigManager.mqh` | 16 446 | 317 | **Persistencia real de perfis** em `FILE_COMMON\XAU_AI_PRO\Profiles\<nome>.cfg` |
| `MarginChecker.mqh` | 16 626 | 358 | Verificacao de margem antes de enviar |
| `RecoveryManager.mqh` | 16 063 | 585 | Recuperacao apos queda/desconexao |
| `Telemetry.mqh` | 13 392 | 381 | Telemetria do sistema |
| `BenchmarkEngine.mqh` | 12 363 | 330 | Comparacao de estrategias |
| `FailureMode.mqh` | 11 590 | 283 | Modos de falha (Hardening E12) |
| `TradeMonitor.mqh` | 11 357 | 460 | Monitor de trades multi-simbolo |
| `VolumeValidator.mqh` | 11 209 | 391 | Precisao do step de volume |
| `DatabaseManager.mqh` | 9 423 | 156 | Gestor SQLite |
| `ConnectionGuard.mqh` | 7 057 | 169 | Guarda de ligacao (Hardening E12) |
| `SimulationEngine.mqh` | 6 084 | 129 | Simulacao antes da execucao |
| `PositionSynchronizer.mqh` | 5 957 | 175 | Sincronizacao de posicoes com o servidor |
| `BrokerAnalyzer.mqh` | 5 859 | 216 | Analise de condicoes da corretora |
| `Scheduler.mqh` | 4 143 | 139 | Tarefas periodicas do EA |
| `AntiLoop.mqh` | 3 870 | 128 | Impede repeticao da mesma ordem |
| `ExecutionStats.mqh` | 3 779 | 136 | Estatisticas de execucao |
| `ExecutionQuality.mqh` | 3 761 | 91 | Nota de qualidade da execucao |

### 2.9 `Integration/` (2 modulos)

| Ficheiro | B | L | Serve para |
|---|---|---|---|
| `ExternalBridge.mqh` | 12 199 | 288 | Expõe as metricas de IA pela acao `ai` |
| `EAHeartbeat.mqh` | 3 008 | 56 | **Heartbeat somente-leitura** EA -> Gateway -> App. Nao envia ordens, nao altera risco, nao toca no TradePipeline. Gera `XAU_AI_PRO_heartbeat.json` |

### 2.10 O resto da pasta (nao e' codigo)

`PENDENCIAS.md` (294 KB), `PENDENCIAS_20261030.md` (416 KB), `PROGRESS.md` (313 KB), `README.md`, `FORWARD_WINDOW_TRACKER.md` (50 KB), `CONVERSAS.md` (82 KB), `AUTONOMIA_24_7.md` (43 KB), `Docs/` (16 ficheiros de sessao), `EQUIPE/` (o canal da equipa: `DECISOES.md`, `IDS.md`, `PEDIDOS.md`, `GATE_REAL.md`, `FORWARD/`, `tools/`), `Data/` (dataset e `prediction_*.json` por simbolo).

**Lixo que nao devia estar na arvore** (medido): `Core\Config.mqh.bom`, `Core\MarketScanner.mqh.bom`, `Core\SignalCore.mqh.bom`, `Indicators\ADX.mqh.bom`, `XAU_AI_PRO.mq5.bom` (1 byte cada), 3 `.bak` do `ExecutionEngine.mqh`, 3 `.bak` do `VersionManager.mqh`, 3 `.bak` do `.ex5`.

---

## 3. APP - `MQL5\Files\XAU_AI_PRO`

### 3.1 `app/` - a interface desktop (Python / Tkinter, 44 ficheiros)

| Ficheiro | B | Serve para |
|---|---|---|
| `main.py` | - | Arranque da GUI |
| `core.py` | - | Nucleo/estado da aplicacao |
| `login.py` | 3 386 | Autenticacao |
| `mt5_gateway.py` | 5 522 | Gestao do gateway local (porta 9001) |
| `mt5_robot.py` | 16 276 | Controlo do robo |
| `mt5_sync.py` | 11 060 | Sincronizacao terminal <-> app |
| `mt5_lock.py` | 730 | **Serializa o acesso a API nativa do MetaTrader5** |
| `market_data.py` | 16 840 | Dados de mercado |
| `market_store.py` | 7 847 | Persistencia leve de cotacoes |
| `market_symbols.py` | 2 943 | Resolve simbolo/timeframe sem hardcode |
| `event_reader.py` | 8 480 | **Le o Event Stream do EA** (ETAPA 15.6.2/15.6.4) |
| `system_status_reader.py` | 5 444 | **Le o `system_status.json` gerado pelo EA** |
| `learning_engine.py` | 9 504 | Motor de aprendizado do lado do app |
| `ai_client.py` | - | Cliente de IA para o chat (OpenAI-compatible) |
| `ai_memory.py` | - | Memoria + "pensamentos" (raciocinio em camadas) |
| `backend_client.py` | - | Cliente da API do backend (ETAPA 16.4) |
| `integrations_client.py` | 20 092 | GitHub, GitLab, Figma, MCP/Plugins |
| `mcp_tools.py` | 6 382 | Conectores MCP operacionais: TradingView e MT5 Gateway |
| `nocode_rules.py` | 4 360 | **Automacao no-code:** texto PT/EN -> regra estruturada -> config de bot |
| `search_hub.py` | 6 379 | Busca global dentro do app |
| `cpu.py` | 23 262 | Opcoes de CPU/desempenho no Windows |
| `config_manager.py` | - | Gestao de configuracao |
| `runtime_metrics.py` | 325 | Metricas de execucao |
| `updater.py` | 7 503 | Auto-atualizacao via GitHub Releases |
| `tabs\charts.py` | 44 998 | **Aba Grafico** - candles, SMA/EMA/BB/VWAP/RSI/ATR |
| `tabs\integrations.py` | 29 993 | Aba Integracoes |
| `tabs\market.py` | 29 387 | Aba Mercado |
| `tabs\tools.py` | 27 150 | Aba Ferramentas |
| `tabs\robot.py` | 25 613 | **Aba Robo** |
| `tabs\settings.py` | 20 540 | Aba Configuracoes |
| `tabs\dashboard.py` | 19 927 | Aba Dashboard |
| `tabs\strategy_tester.py` | 15 556 | **Strategy Tester visual** |
| `tabs\robot_vision.py` | 14 200 | **Robot Vision** - mostra como o robo "ve" o mercado |
| `tabs\positions.py` | 9 982 | Aba Posicoes |
| `tabs\combined.py` | 3 062 | Aba combinada |
| `components\` (7 ficheiros) | - | Botao PRO, banner, cards, sidebar, topnav, scrollable, fundo animado |
| `data\assets.py` | 31 526 | Base de ativos do mercado global |
| `data\indicators.py` | 19 108 | Indicadores tecnicos avancados |
| `data\learning_history.json` | 20 874 | Historico de aprendizado persistido |
| `theme\mexc.py` | 6 822 | Tema visual |
| `utils\async_ui.py` | 3 334 | Trabalho assincrono thread-safe na GUI |

### 3.2 `backend/` - o gateway e os servicos (56 modulos Python)

**Os tres grandes:**

| Ficheiro | B | Serve para |
|---|---|---|
| `mt5_gateway.py` | **218 274** | MT5 Gateway historico - servico local na porta 9001 (MCP HTTP). **Maior ficheiro do projeto** |
| `fastapi_gateway.py` | **84 755** | **Gateway FastAPI - substituto moderno do `mt5_gateway.py`. E' o que serve a IA na 9027** |
| `auto_engine.py` | **85 127** | **Motor de operacao automatica: inferencia -> decisao -> ordem** |
| `ai_inference.py` | **64 410** | **Servico de inferencia: modelos treinados -> decisao de trading, na CPU** |

**Estado, risco e governanca:**

| Ficheiro | B | Serve para |
|---|---|---|
| `account_mode.py` | 4 895 | Modo da conta MT5 - fonte unica da verdade |
| `risk_gate.py` | 5 072 | **Barreira de risco comum a todos os adaptadores** |
| `plano_gate.py` | 4 073 | Gate de plano: feature <-> entitlement |
| `alvo_risco.py` | 5 731 | Alvo de risco por operacao |
| `guardian_engine.py` | 23 841 | **Guardian Engine** - gestao continua de posicoes |
| `intent_log.py` | 6 108 | Intent Log + reconciliacao (intencao vs observado) |
| `persistent_queue.py` | 8 775 | Fila persistente de comandos |
| `watchdog.py` | 11 135 | **Watchdog do EA + telemetria** - le o heartbeat |
| `reconciliation.py` | 1 140 | Reconciliacao deterministica ordem <-> estado |
| `execution_receipts.py` | 1 966 | Idempotencia por `request_id` |
| `audit_log.py` | 3 441 | Auditoria operacional sem segredos |
| `connection_store.py` | 8 431 | **Credenciais protegidas pelo Windows DPAPI** |
| `connection_service.py` | 11 479 | Cadastro/validacao de conexoes por consultas de LEITURA |
| `remote_auth.py` | 4 033 | Autenticacao multiusuario, sem guardar segredos de corretoras |
| `remote_gateway.py` | 3 472 | Gateway remoto - camada HTTP sem execucao habilitada |

**Roteamento e contratos:**

| Ficheiro | B | Serve para |
|---|---|---|
| `universal_contracts.py` | 14 796 | Contratos universais do gateway |
| `universal_router.py` | 6 669 | Roteamento universal por corretora e mercado |
| `broker_registry.py` | 9 715 | Registo de corretoras |
| `market_access.py` | 6 055 | Acesso por (corretora, mercado, ativo), sem caminho fixo |
| `symbols.py` | 6 826 | Simbolo canonico para todas as corretoras |
| `symbol_aliases.py` | 2 858 | Alias modelo -> simbolo da corretora |
| `asset_classes.py` | 6 385 | Classes de ativo e valido/invalido |
| `asset_registry.py` | 12 338 | Catalogo dinamico de ativos do terminal |
| `exchange_symbols.py` | 7 731 | Normalizacao de par para cripto |
| `trading_mcp.py` | 14 885 | **MCP Server de trading** (stdio, JSON-RPC 2.0, stdlib puro) |

**Execucao por corretora:**

| Ficheiro | B | Serve para |
|---|---|---|
| `mt5_execution.py` | 3 931 | Adaptador MT5 do roteador universal |
| `binance_client.py` / `binance_execution.py` | 12 932 / 3 601 | Binance Spot/Futures: leitura e ordem real |
| `bybit_client.py` / `bybit_execution.py` | 12 184 / 3 657 | Bybit: leitura e ordem real |
| `mexc_client.py` / `mexc_execution.py` | 13 807 / 3 638 | MEXC: leitura e ordem real |
| `okx_client.py` / `okx_execution.py` | 13 293 / 3 680 | OKX: leitura e ordem real |
| `exchange_execution.py` | 6 322 | Envio real comum as cripto |

**EA e graficos:**

| Ficheiro | B | Serve para |
|---|---|---|
| `ea_map.py` | 37 783 | **Mapa do EA para o copiloto** - o "conhecimento" do EA que a IA usa |
| `chart_attach.py` | 20 781 | **Anexar EAs a graficos do terminal** |
| `ea_deploy.py` | 10 523 | Levar o `.ex5` do repositorio para o terminal |
| `ea_manager.py` | 10 346 | Gestao de EAs no terminal |
| `third_party_ea.py` | 12 305 | EAs de terceiros |

**Dados, calendario e produto:**

| Ficheiro | B | Serve para |
|---|---|---|
| `economic_calendar.py` / `economic_calendar_publica.py` | 8 875 / 11 570 | Calendario economico (o segundo sem chave de API) |
| `mercado_publico.py` | 11 360 | Mercado publico |
| `backtest.py` | 13 436 | Backtest |
| `latencia.py` | 4 796 | Latencia ao vivo por corretora |
| `copilot.py` / `copilot_data.py` | 29 861 / 23 792 | **Copiloto**: conversa sobre o EA, o mercado e o codigo |
| `acesso.py` | 7 028 | Fonte unica de acesso: plano + volume |
| `metas_vip.py` | 13 075 | Metas e travas do VIP |
| `vip_progress.py` | 16 362 | Progressao VIP por volume real |
| `subscriptions.py` (e `planos\subscriptions.py`) | 14 211 | Subscricoes |
| `planos\economic_calendar.py`, `planos\social_paper.py`, `planos\caminhos.py` | 8 875 / 3 803 / 2 462 | Submodulos de plano |

**Processo e ponte para o desktop:**

| Ficheiro | B | Serve para |
|---|---|---|
| `server-desktop.cjs` | 19 827 | Servidor local do desktop (Node) |
| `gateway_server.py` | 6 613 | Soquete do gateway local |
| `reconcile.js`, `financial.js`, `integrations.js` | 2 351 / 2 788 / 2 699 | Scripts Node auxiliares |
| `caminhos.py`, `paths.cjs` | 2 462 / 570 | Resolucao de caminhos |

### 3.3 `core/` - o nucleo nativo em Rust (34 modulos)

| Ficheiro | B | Serve para |
|---|---|---|
| `main.rs` | 4 342 | **Entry point** (sessao MT5 + HTTP do EA) |
| `lib.rs` | 1 294 | Exportacoes da biblioteca |
| `config.rs` | 7 188 | Configuracao do Core |
| `protocol/mod.rs` | 9 173 | **Protocolo de comunicacao v1** |
| `eahttp.rs` | 5 539 | **HTTP do EA MT5** |
| `bridge/mod.rs` | 6 834 | **Ponte MT5** |
| `account/mod.rs` | 1 374 | Servico de conta |
| `execution/mod.rs` | 3 061 | Motor de execucao |
| `market/mod.rs` | 3 980 | **Servidor WebSocket (protocolo v1)** |
| `market/handler.rs` | 3 131 | Handlers do protocolo WS (parte 1) |
| `market/dispatch.rs` | 7 506 | Comandos WS v1 (parte 2) |
| `market/service.rs` | 6 238 | Market Data Service |
| `market/state.rs` | 2 488 | Estado compartilhado do servidor WS |
| `market/types.rs` | 427 | Tipos do WS |
| `mt5session/mod.rs` / `manager.rs` / `types.rs` | 382 / 5 913 / 5 512 | **Sessao MT5** (gestor e tipos) |
| `risk/mod.rs` / `config.rs` / `engine.rs` | 4 292 / 3 866 / 7 094 | **Risk Engine** (politica, configuracao, logica) |
| `strategy/mod.rs` / `candles.rs` / `backtest.rs` / `paper.rs` | 6 375 / 5 780 / 5 532 / 10 984 | Estrategia tecnica, candles, backtest walk-forward, paper trading |
| `connectors/mod.rs` / `connector_trait.rs` / `mt5_connector.rs` / `binance.rs` / `rate_limiter.rs` | 401 / 5 393 / 4 069 / 5 943 / 5 165 | **Conectores de corretoras** + trait unificado + token bucket |
| `connectors_mock.rs` | 7 521 | Conectores mock para CI |
| `updates/mod.rs` / `channel.rs` / `rollback.rs` / `version.rs` | 318 / 3 288 / 6 268 / 4 006 | **Atualizacoes versionadas com rollback** |
| `Cargo.toml` | 919 | Dependencias Rust |

### 3.4 `frontend/` - a UI web (TypeScript / React / Vite)

`src` tem **~240 ficheiros**: `components` 106, `lib` 56, `theme` 49, `hooks` 18, `auth` 5, `types` 1, `test` 1, e na raiz `App.tsx`, `main.tsx`, `version.ts` + 4 ficheiros de teste.

| Zona | Serve para |
|---|---|
| `src/App.tsx`, `src/main.tsx` | Montagem da aplicacao e rotas |
| `src/components` (106) | Componentes de UI |
| `src/lib` (56) | Clientes de API, formatadores, utilitarios |
| `src/hooks` (18) | Hooks React |
| `src/auth` (5) | Autenticacao |
| `src/theme` (49) | Tokens e estilos |

Nota de medicao: a pasta `frontend` inteira tem **3 848 ficheiros / 819 MB**, mas a esmagadora maioria sao assets de build e dependencias - o codigo-fonte esta em `src`. Ha ainda `frontend` com testes `vitest` (**83 ficheiros / 1 019 testes** segundo `STATUS_ATUAL.md`).

### 3.5 `Python/` - pipeline de ML (13 ficheiros)

| Ficheiro | B | Serve para |
|---|---|---|
| `pipeline.py` | **56 134** | **Pipeline de treino** - o maior ficheiro de ML |
| `xau_model_tools.py` | **42 113** | Ferramentas de modelo (avaliacao, export, diagnostico) |
| `launcher.py` | 14 034 | Arranque do servico Python |
| `model_registry.py` | 9 727 | **Registo de modelos** - qual modelo esta publicado |
| `financial_reconciliation.py` | 6 527 | Reconciliacao financeira |
| `mt5_bridge.py` | 5 686 | Ponte para o MT5 |
| `prediction_gateway.py` | 4 647 | Porta de entrada das predicoes |
| `integridade_modelo.py` | 3 574 | Verificacao de integridade do modelo |
| `auto_retrain.py` | 2 387 | Re-treino automatico |
| `predict.py` | 2 318 | Inferencia pontual |
| `train.py` | 1 602 | Treino pontual |
| `main.py` | 1 530 | Entry point |
| `test_etapa18.py` | 3 593 | Teste da etapa 18 |

### 3.6 `mcp/`, `Models/`, `scripts/`, `installer/`

| Zona | Serve para |
|---|---|
| `mcp\mt5_assistant_mcp.py` (39 769 B) | **O servidor MCP que este assistente usa** (porta 9001) |
| `mcp\roots.json` | Raizes permitidas do MCP |
| `mcp\servers\mt5_gateway.json`, `tradingview.json` | Definicao de servidores MCP |
| `mcp\subgrp\financial_graph.py` | Grafo financeiro |
| `Models\manifest.json` (3 393 B) | **Manifesto dos modelos publicados** |
| `scripts\` (52 ficheiros) | Utilitarios de build, release, verificacao |
| `installer\` (9 ficheiros) | **Instalador NSIS** (`XAU AI PRO_1.2.191_x64-setup.exe`, 142 121 988 B) |
| `shared\PROTOCOL.md` | Protocolo partilhado entre camadas |
| `site\` | Pagina publica |
| `database\` (4 ficheiros) | Bases locais |
| `Docs\` (137 ficheiros) | Documentacao de produto e sessoes |

---

## 4. Como as pecas conversam (fluxo medido hoje)

1. **13 graficos** no terminal, **1 EA por grafico**, todos `v1.2.214`, `bit=1`, magic `2026001`.
2. Cada instancia faz `WebRequest` **POST** para **`http://127.0.0.1:9027/api/ai/predict?symbol=<S>&timeframe=H1`** com `Bearer` do `.env`.
3. Quem responde e' o **`backend\fastapi_gateway.py`**, que chama **`ai_inference.py`**, que carrega os modelos de **`Python\`** segundo o **`Models\manifest.json`**.
4. O EA cruza previsao + sinal tecnico (`SignalCore.mqh`), passa pelos filtros e pelo `TradeGate.mqh`, e o `TradePipeline.mqh` decide.
5. O EA escreve **`Files\Data\system_status.json`** (retrato), **`Files\Data\XAU_AI_PRO_heartbeat.json`** (watchdog) e o **Event Stream** (lido por `app\event_reader.py`).
6. O app le esses ficheiros (`system_status_reader.py`, `event_reader.py`) e fala com o backend por HTTP.
7. O **`Tools\forward-gate.ps1`** le o journal + `system_status.json` + o `.ex5` e escreve a medicao do forward.

### 4.1 Quem escreve o `system_status.json` - um escritor, treze concorrentes

| Item | Medido em disco |
|---|---|
| Funcao que escreve | `Monitoring\SystemStatus.mqh:250` -> `void SystemStatusUpdate()` |
| Quem a chama | `XAU_AI_PRO.mq5:2755`, dentro do `OnTick` - **uma unica chamada** em 2 756 linhas |
| Cadencia | throttle local `if(lastAttempt>0 && now-lastAttempt<15) return;` -> **1 escrita a cada 15 s por instancia**. Com 13 graficos, ate' 13 escritores no mesmo segundo |
| Caminho | `FileOpen("Data\\system_status.json", FILE_WRITE\|FILE_TXT\|FILE_ANSI\|FILE_SHARE_READ\|FILE_SHARE_WRITE, 0)` -> `<terminal>\MQL5\Files\Data\system_status.json`. **Sem `FILE_COMMON`**: o ficheiro e' do terminal, nao da pasta comum |
| Conflito medido | 13 instancias a abrir o mesmo ficheiro no mesmo ciclo -> erro **5004** (`ERR_CANNOT_WRITE_FILE`). A abertura esta' num `for(tentativa<3)` com `Sleep(20)` entre tentativas |
| Se falhar 3 vezes | `Print("[STATUS] WRITE ERROR | Code=... | aviso 1x/sessao | 5004 = ficheiro de estado ocupado por outra instancia; o retrato e' reescrito no ciclo seguinte")` e `return` |
| Como escreve | `FileWriteString(h,json); FileClose(h);` -> **reescrita inteira, sem append** |

**A consequencia que muda a leitura:** o ficheiro e' sempre o retrato da **ultima instancia que conseguiu escrever**, nao da conta e nao do EA "em geral". Nao ha' id de instancia, nao ha' merge, nao ha' contador de escritores. Quem precisa de "a conta" tem de ir ao gateway (`/api/status`) ou ao journal.

### 4.2 Os 8 blocos, campo a campo (lido do ficheiro as 21:52:14 de 17/11)

| Bloco | Campos | De onde saem | O que significa (e a armadilha) |
|---|---|---|---|
| `health` | `state`, `terminal_connected`, `algo_trading_enabled`, `ea_trade_allowed`, `trade_gate_ok`, `trade_gate_code` | `CTradeGate::Evaluate()` e `TerminalInfoInteger` | Veredicto do portao **desta** instancia. `trade_gate_code=0` = passa; o bit cru do terminal nao esta' aqui (esta' no heartbeat) |
| `trading` | `symbol`, `position`, `floating_pl`, `balance`, `equity` | `_Symbol`, `PositionSelect`, `AccountInfoDouble` | **Armadilha dura:** `symbol` e `position` sao desta instancia, **nao da conta**. Agora: `symbol=EURUSD`, `position=NONE`, enquanto a conta tem 2 posicoes EA abertas (P1.12551) |
| `risk` | `status`, `reason`, `drawdown_pct`, `trades_today`, `daily_loss_pct`, `free_margin` | `RiskModule` / `CircuitBreaker` | `status=OPEN` e' a permissao local; `trades_today=0` e' contagem **em memoria** desta instancia (recomeca a cada reload) |
| `learning` | `enabled`, `symbol`, `trades`, `wins`, `winrate`, `boost`, `dir_buy_wr/n`, `dir_sell_wr/n`, `hour`, `hour_wr`, `hour_n`, `dir_block_enabled`, `summary` | `AI\LearningHistory.mqh` | 13 trades, 7 vitorias, 53,8%, `boost=1.00`; `hour_wr=-1.0` = **sentinela de "sem amostra"**, nao um winrate negativo |
| `ai` | `available`, `signal`, `confidence`, `model_version`, `age_seconds`, `stale` | `AI\AIConnector.mqh` (ficheiro de previsao) | `SELL 35,60`. `model_version=""` e `age_seconds=-1` sao **sentinela**, nao dado em falta a corrigir |
| `news` | `filter_enabled`, `blocked`, `detail` | `Filters\NewsFilter.mqh` | `blocked=false`: nenhum evento de alto impacto a bloquear agora |
| `python` | `predictions_available`, `prediction_age_sec` | leitura do `prediction_<SIMBOLO>.json` | `false` / `-1` = o EA nao tem previsao **em ficheiro** para este simbolo - diferente de a IA estar fora (`ai.available=true`) |
| `database` | `dataset_exists`, `dataset_bytes` | `AI\Dataset*.mqh` | `8 270 376 B` de dataset em disco - e' este campo que a aba Dashboard mostra como "Dataset" |

### 4.3 Quem le o ficheiro (contagem por grep, nao por suposicao)

| Consumidor | Ocorrencias | Para que usa |
|---|---|---|
| `app\system_status_reader.py` | 7 | Leitor oficial do app: resolve candidatos (`Files\Data`, `get_mql_data_path`, espelho), faz `json.loads(errors="replace")` e **injeta** `heartbeat_age_sec`, `ea_online` e `source` |
| `app\mt5_robot.py` | 4 | Aba do robo: cartoes de estado |
| `app\tabs\dashboard.py` | 2 | Aba Dashboard: bloco de saude e dataset |
| `app\tabs\integrations.py` | 1 | Aba de integracoes: "EA ligado?" |
| `backend\ea_map.py` | 3 | `_ler_json("system_status.json")` (:681) e publica-o como chave `system_status` do mapa do EA (:700) |
| `backend\copilot.py` | 1 | Contexto do copilot |
| `scripts\marcar_status_real.py` | 1 | Marca se o retrato e' real ou de teste |
| `Tools\endurance_monitor.py` | 2 | Monitor de endurance |
| `Tools\forward-gate.ps1` | 4 | Sonda do forward: `$ss.trading.position` (linhas 348-356) e a equity ao vivo |

### 4.4 O heartbeat e' outro ficheiro, outro caminho e outra hora

Isto e' onde quase todos os diagnosticos se perdem, porque os dois ficheiros parecem a mesma coisa:

| | `system_status.json` | `XAU_AI_PRO_heartbeat.json` |
|---|---|---|
| Escritor | `Monitoring\SystemStatus.mqh:250` | `Integration\EAHeartbeat.mqh:23` -> `EAHeartbeatWrite(state)` |
| Caminho | `<terminal>\MQL5\Files\Data\` (sem `FILE_COMMON`) | **`%APPDATA%\MetaQuotes\Terminal\Common\Files\`** (`FILE_COMMON`) - pasta **global**, fora da pasta desta instalacao |
| Hora gravada | `TimeCurrent()` (hora do **servidor**) | `TimeGMT()` por P1/v1.2.203: com `TimeCurrent()` (UTC+2) o timestamp nascia **2 h no futuro**, o `max(0.0,...)` do watchdog truncava a idade em 0 e um EA mudo aparecia `alive` |
| Cadencia | 15 s | 1 s (`if(g_heartbeat_last_write == now) return true;`) e `write_count` monotonico |
| Schema | `"1.0"`, 8 blocos | `ea-heartbeat.v1`, 12 campos |
| Quem le | app, backend, Tools (tabela 4.3) | `backend\watchdog.py:27-28` (com override `XAU_HEARTBEAT_FILE`), `backend\mt5_gateway.py` (legado), `scripts\preflight.py`, `tests\test_watchdog_smoke.py` |
| Campo "posso negociar?" | `health.ea_trade_allowed` | `autotrading` = veredicto de `CTradeGate::Ok()`, com `terminal_trade_allowed` (bit cru) e `trade_gate_code` ao lado - correcao do P1.62, que publicava `true` com 16 graficos a imprimir `MQL_TRADE_ALLOWED=0` |

Duas provas de que o par funciona hoje: `/api/watchdog` devolve `state=alive, heartbeat_age_sec=1.1, ttl_sec=120` com `payload ea-heartbeat.v1 login=113568614 symbol=XAUUSD tf=16385 autotrading=true trade_gate_code=0 positions=2 write_count=2096` - ou seja, o heartbeat que o gateway serve e' o da instancia **XAUUSD**, enquanto o `system_status.json` e' o da **EURUSD**. E o ficheiro **nao existe** dentro de `Terminal\D0E8209...`: uma busca recursiva a toda a pasta do terminal devolve 0 resultados, porque a pasta comum real e' irma' da pasta da instalacao.

### 4.5 O que o ficheiro NAO tem - e por isso o app pergunta por HTTP

`system_status.json` nao traz: versao do EA, `inputs_sha256`, lista de posicoes (so' o simbolo e uma string de posicao **desta** instancia), historico de deals, estado das outras 12 instancias, nem qualquer identificador de processo. Tudo o que exige "a conta inteira" vai ao gateway: `/api/status` (conta e posicoes), `/api/journal/audit`, `/api/mt5/*`, `/api/watchdog` (heartbeat).

**Portas em uso hoje (medido):** `9027` gateway da IA (unica a escutar) - `9001` MCP - `9002/9003` core - `9011` **declarada no codigo, mas nao escuta** (ver P1.13681).

---

## 5. O que NAO esta onde os documentos dizem

**Quinze** desvios medidos hoje entre o que os documentos afirmam e o que esta' no disco. A ordem e' deliberada: primeiro os que fazem alguem **diagnosticar mal**, depois os de **versao**, depois os de **inventario**. Cada linha fecha com **Impacto:** - o que muda na pratica para quem le.

| Documento diz | Disco diz |
|---|---|
| **D-01** - `AGENTS.md` cita `Utils.mqh` na raiz do EA | **`Utils.mqh` nao existe** nesta arvore: **0** ficheiros com esse nome entre os 115 `.mq5/.mqh`. **Impacto:** quem o procure perde tempo; os utilitarios reais estao espalhados por `Core\*` |
| **D-02** - `Core\Config.mqh:46` declara `AIGatewayUrl = "http://127.0.0.1:9011/..."` | O EA chama **9027** em 100% dos pedidos; **9011 nao escuta**. O override vive nos inputs dos 13 graficos e **nao esta coberto pelo `inputs_sha256`** ancorado (**P1.13681**). **Impacto:** quem leia o codigo procura o gateway na porta errada; corrigir a *declaracao* dentro da janela exige ordem e re-declaracao (D-186) |
| **D-03** - Cabecalhos dizem `XAU_AI_PRO v1.2.9` em ~90% dos modulos (ex.: `ProductionChecklist.mqh:8` traz `#property version "1.290"` com o comentario "1.2.9 no formato") | Versao real: `Enterprise\VersionManager.mqh:14` -> `#define EA_VERSION_STRING "1.2.214"` e `XAU_AI_PRO.mq5:36` -> `#property version "1.414"` (`minor*100+patch`). **Impacto:** so' o `[VERSION]` do journal prova o binario; o cabecalho e' banner congelado de setembro |
| **D-04** - `Docs\version.json` diz `"version": "1.2.191"`, `updated_at` 2026-11-13 | Binario em **1.2.214**; `/api/health` anuncia `gateway_build: xau-ai-pro-1.2.191-universal-20261113`. **Impacto:** tres versoes a circular no mesmo dia (binario 214, docs+gateway 191, cabecalhos 9) |
| **D-05** - `PENDENCIAS.md` cabecalho: "GATE_REAL **2 de 11**", "v1.2.188 reanexada 15/15", "balance 12 801,65" | `GATE_REAL.md` + `DECISOES.md`: **3 de 12** verdes (G2, G3, G9); declarado **v1.2.214**; conta hoje **13 038,61**. **Impacto:** o cabecalho do PENDENCIAS e' de **08/11 06:20** - ficou nove dias atras |
| **D-06** - `PROGRESS.md` ultima entrada: "Forward 3 declarado: 12/11 04:50 -> 12/12 04:50, frota **15/15**, `inputs_sha256 BEC12CB5...`" | `EQUIPE\FORWARD\DECLARADO.json`: janela **16/11 19:00 -> 16/12 19:00** (servidor), frota **13**, `inputs_sha256 CF3ECFCB...`. **Impacto:** o PROGRESS descreve uma janela ja' substituida duas vezes |
| **D-07** - `Models\manifest.json` declara **12** modelos `_M5`, `total_bytes 928 858 536`, `source github-releases` | `Models\` tem **0 `.pkl`**; os **90** `.pkl` reais estao em `Python\models\` (MULTI_CRYPTO 67 MB, MULTI_FIAT 61,5 MB). **Impacto:** quem procure modelo em `Models\` conclui "nao ha' IA"; a IA esta' noutra pasta |
| **D-08** - Comentario `XAU_AI_PRO.mq5:137`: heartbeat "consumido por `backend/ea_manager.py`" | `backend\ea_manager.py` **nao le** o heartbeat; quem le e' `backend\watchdog.py:27-28`, `backend\mt5_gateway.py` (legado), `scripts\preflight.py`, `tests\test_watchdog_smoke.py`. **Impacto:** o comentario aponta o consumidor errado |
| **D-09** - `AGENTS.md` e o `common_folder` do MCP tratam `Common\Files` como pasta **desta** instalacao | O `FILE_COMMON` real e' `%APPDATA%\MetaQuotes\Terminal\Common\Files`, **fora** de `Terminal\D0E8209...`. Busca recursiva na pasta do terminal -> **0** `XAU_AI_PRO_heartbeat.json`, mas `/api/watchdog` serve-o com `heartbeat_age_sec=1.1`. **Impacto:** quem procure o heartbeat dentro da instalacao conclui que o EA esta' mudo |
| **D-10** - `/api/health` responde `"source": "mt5_gateway"` | `/api/capabilities` responde `"source": "fastapi_gateway"` - **mesmo processo, mesma porta 9027**. **Impacto:** usar `source` para saber "que gateway esta' no ar" escolhe ao acaso |
| **D-11** - `Core\Config.mqh:107` `EnableCopilotHub = false` (omissao do repositorio) | Os **13** graficos tem `EnableCopilotHub=true` com `CopilotHubToken` e `CopilotHubURL` preenchidos (**P1.3676**). **Impacto:** a omissao do codigo nao descreve a producao; o segredo vive nos inputs do grafico |
| **D-12** - `PROGRESS.md` e `PENDENCIAS.md` falam **15/15** e **16** graficos | Hoje **13/13** ligados + **2 obsoletas** (`USDCLP` e `USDCOP`, idade 1585 min). **Impacto:** numeros de frota antigos; a fonte viva e' `medicao.jsonl` |
| **D-13** - Rust `core/src/risk/config.rs`: `max_daily_loss_pct 0.05`, `max_drawdown_pct 0.10`, `max_lot 0.5` | `/api/risk/state` (o que o app mostra) devolve `max_daily_loss_pct 2.0`, `max_drawdown_pct 15.0`, `max_positions 5` - sao os do **`backend\risk_gate.py`**. **Impacto:** as regras apresentadas **nao sao** as do Rust, e o Rust nao corre (9002/9003 nao escutam) |
| **D-14** - `IDS.md` e `sync-agent.ps1` como se houvesse uma serie de IDs | Duas series paralelas: a lida desde 06/11 chega a `P1.3699`; o script emitiu `P1.12551` e `P1.13681`. `PENDENCIAS.md` tem **319** mencoes `P1.`. **Impacto:** dois itens podem partilhar numero em series diferentes |
| **D-15** - Rodape do `PENDENCIAS.md` (08/11): "INSTALADO == DIST = **False** - app no ar 1.2.182 com gateway 1.2.183 vs construido 1.2.191" | O gateway hoje anuncia build `...-1.2.191-...`; **o app instalado nao foi reconferido nesta ronda** (exige fechar a app e correr o instalador - passo do DONO). **Impacto:** "o que corre" e' um quarto numero, e so' uma reinstalacao o fecha |

---

## 6. O gateway Python - o que corre, onde, e o que responde

### 6.1 Um processo, dois nomes, uma porta

| Facto | Valor medido (17/11/2026 16:46) | Como |
|---|---|---|
| Porta que serve a IA | **127.0.0.1:9027** | `/api/health` respondeu |
| Arranque do processo | **16:10:20** de hoje (`uptime_sec`=2 195 as 16:46) | `/api/health` |
| Autenticacao | **Bearer obrigatorio** - sem cabecalho devolve **401** (medido agora) | chamada sem token |
| Token | `XAU_GATEWAY_TOKEN` no `Files\XAU_AI_PRO\.env`, lido a cada chamada por `AIGatewayTokenEfetivo()` | `forward-gate.ps1:444-452` |
| `source` declarado em `/api/health` | **`mt5_gateway`** | resposta real |
| `source` declarado em `/api/capabilities` | **`fastapi_gateway`** | resposta real |
| Build declarado | `xau-ai-pro-1.2.191-universal-20261113` | `/api/health` |

**O processo e' um so'.** Duas rotas do mesmo servidor dizem proveniencias diferentes (`mt5_gateway` / `fastapi_gateway`); qualquer agente que use esse campo para decidir "qual gateway esta no ar" escolhe ao acaso. Registado como divergencia no §9.

### 6.2 Quem expoe HTTP e quem nao expoe

| Ficheiro | Tamanho | Tem rotas FastAPI? | Papel |
|---|---|---|---|
| `backend\fastapi_gateway.py` | 84 755 B | **SIM - ~120 rotas** | O servidor. Importa os motores abaixo e serve-os |
| `backend\ai_inference.py` | 64 410 B | **NAO** (0 `@app.*`) | **Motor de inferencia**: carrega `.pkl` + `.meta.json`, monta features, devolve probabilidades. CPU, 4 threads |
| `backend\auto_engine.py` | 85 127 B | **NAO** | **Motor autonomo**: inferencia -> decisao -> ordem. Exposto por `/api/auto/*` |
| `backend\risk_gate.py` | 5 072 B | **NAO** | **Portao de risco** interno. Exposto por `/api/risk/state` |
| `backend\mt5_gateway.py` | 218 274 B | sim (legado) | Gateway antigo da porta 9001; **nao** serve a IA hoje |
| `backend\watchdog.py` | 11 135 B | NAO | Le o heartbeat e alimenta `/api/watchdog` |

### 6.3 As rotas que importam, com resposta real de hoje

| Rota | Linha em `fastapi_gateway.py` | Resposta medida 16:46 |
|---|---|---|
| `GET /api/health` | 197 | `ok=true, uptime_sec=2195, source=mt5_gateway, gateway_build=xau-ai-pro-1.2.191-universal-20261113` |
| `GET /api/metrics` | 310 | `pedidos=10 046, respondidos=10 044, indisponiveis=2, erros=0`, `calculados=3 187`, `cache_hits=6 834`, `partilhados=23`, `timeouts_servidor=2`, `calc_ms_media=197,4`, `calc_ms_max=6 061,7`, `duracao_ms_media=65,7`, **`duracao_ms_max=12 014,1`**, `maior_intervalo_s=23,1`, `desde_s=2 191` |
| `GET /api/watchdog` | 1 406 | `state=alive`, `heartbeat_age_sec=1,1`, `ttl_sec=120`, ficheiro `Common\Files\XAU_AI_PRO_heartbeat.json`, payload `ea-heartbeat.v1` (`login=113568614`, `symbol=XAUUSD`, `tf=16385`, `autotrading=true`, `trade_gate_code=0`, `positions=2`, `write_count=2 096`) |
| `GET /api/ai/predict?symbol=XAUUSD&timeframe=H1` | 601 | `available=true`, `signal=BUY`, `confidence=47,0`, `prob_buy=0,4703`, `prob_sell=0,3122`, `prob_neutral=0,2175`, `price=3 848,91`, `atr=15,96`, **`edge=0,2497`**, `accuracy=0,5831`, 5 folds (`0,3908 / 0,4010 / 0,4006 / 0,4019 / 0,3935` contra baseline `0,3333`) |
| `GET /api/ai/models` | 578 | lista de artefactos: `AUDUSD_M15.pkl` **STALE**, `GBPUSD_M15.pkl` **STALE**, `MULTI_CRYPTO.pkl` **mismatch** (sem treinado/treinado_timeframe) |
| `GET /api/ai/trained` | 583 | `feature_version=25F-v2`, `feature_hash=27727ee00bc30b7f`, `RandomForestClassifier`, `cpu_threads=4`, `purged=10`, `edge_min=0,02`, `folds` por modelo, `pkl_present=true` |
| `GET /api/risk/state` | 1 430 | `withdrawals_enabled=false`, `open_positions=2`, `daily_trades=2`, `exposure_pct=10,0`, `open_volume=0,05`, `limits: max_volume=0,1 / max_daily_loss_pct=2,0 / max_exposure_pct=100,0 / max_positions=5 / max_daily_trades=20 / max_drawdown_pct=15,0` |
| `GET /api/capabilities` | 1 329 | `read_only=true`, `withdrawals_enabled=false`, `transfers_enabled=false`, **`real_orders_enabled=false`**, `live_execution_enabled=false`, `generic_commands=false` |
| `GET /api/status` | 952 | conta `113568614` / `MetaQuotes-Demo` / `DEMO`, `balance=13 038,61`, `equity=13 045,16`, `margin=30,04`, `margin_level=43 425,97`, `leverage=100`, 2 posicoes (`AUDUSD sell 0,02` +7,66 e `NZDUSD sell 0,03` -0,51, ambas `magic=2026001`) |

### 6.4 Mapa das ~120 rotas por familia (numeros de linha reais)

| Familia | Rotas | Exemplos |
|---|---|---|
| Diagnostico/instrumentacao | 6 | `/api/health` 197, `/api/metrics` 310, `/api/watchdog` 1 406, `/api/telemetry` 1 414, `/api/boot` 1 473, `/api/status` 952 |
| IA | 4 | `/api/ai/models` 578, `/api/ai/trained` 583, `/api/ai/predict` 601, `/api/copilot/*` 755/783 |
| Auth | 6 | `ping` 518, `register` 526, `login` 539, `me` 556, `logout` 567 |
| Auto (motor) | 5 | `state` 891, `config` 897, `start` 909, `stop` 915, `tick` 921 |
| EA / graficos | 8 | `/api/charts` 807, `attach` 813, `/api/eas` 839, `deploy` 856/867, `/api/ea/achados` 783, `/api/ea/status` 1 308, `POST /api/ea/{command}` 1 317 |
| Trade (18 POST) | 18 | `order` 1 563, `close` 1 568, `close-all` 1 573, `modify-position` 1 578, `breakeven` 1 583, `partial-close` 1 593, `set-protection` 1 598 |
| Universal (multibroker) | 18 | `history` 1 646 ... `order` 1 776, `close` 1 783, `emergency-stop` 1 807, `emergency-resume` 1 821 |
| Real (conta real) | 3 | `validate` 1 840, `request` 1 847, `order` 1 870 |
| Mercado | 8 | `/api/market/ticker` 1 067, `/api/market/quotes` 1 101, `/api/mt5/candles` 1 238, `/api/assets/{symbol}/quote` 1 108 |
| Conta/historico/auditoria | 10 | `/api/account` 1 116, `/api/positions` 1 144, `/api/orders` 1 152, `/api/history` 1 295, `/api/audit` 1 207 |
| Config/perfil | 6 | `/api/config` 1 036, `themes` 1 048, `languages` 1 054, `reset` 1 061 |
| Social/planos | 8 | `/api/subscriptions/*` 962-985, `/api/social/*` 994-1 004, `/api/vip/progress` 972 |
| Conexoes (multibroker) | 5 | `/api/connections` 1 885, `{id}/test` 1 890, `{id}/{command}` 1 928 |

### 6.5 Onde vivem os modelos (e o desvio)

- O motor procura `Python\models\<SIMBOLO>_<TF>.pkl` e, se nao houver, `<SIMBOLO>.pkl` (o caso dos `MULTI_*`); nomes fora desse par sao recusados por `_nome_de_artefato` + `_caminho_confinedo` (`ai_inference.py:250-350`).
- Em disco ha **90 `.pkl`** (somando todas as copias: fonte, `dist\`, `bridge\_internal`, `Temp\`). Os maiores: `MULTI_CRYPTO.pkl` **67 MB**, `MULTI_FIAT.pkl` **61,5 MB**.
- `Models\manifest.json` declara **12 modelos `_M5`** (v1.2.0, `source=github-releases`, **928 858 536 B** no total), e **`Models\` tem 0 `.pkl`**. O manifesto descreve um conjunto que nao esta ali.

---

## 7. As regras internas da IA (como o score nasce e como o aprendizado o muda)

### 7.1 Sinal tecnico - `Core\SignalCore.mqh:200-480` (`GetSignal`)

Vela **fechada** (indice 1), sobre `PERIOD_CURRENT`, com handles em cache por simbolo:

```
BUY  : fast[1] > slow[1]  E  RSI[1] < RSIPullbackBuy (45)  E  RSI[1] > RSI[2]   (RSI a virar para cima)
SELL : fast[1] < slow[1]  E  RSI[1] > RSIPullbackSell (55) E  RSI[1] < RSI[2]   (RSI a virar para baixo)
```

- `fast`/`slow` sao `FastEMA`/`SlowEMA` (EMA50/EMA200).
- **Guarda de plausibilidade (v1.2.192, P1.3515):** se `|EMA - bid| / bid > 0,25`, a cache e' descartada e a serie e' relida com handles temporarios; se falhar, a EMA e' **recalculada dos fechos** (`SignalEmaFromCloses`). Racional medido: no tester a cache passou a apontar para series de oscilador e deram **845 varreduras / 0 sinais** em 3 meses - um EA mudo que nenhum ajuste de risco conserta.

### 7.2 Confianca da IA - `AI\AIEngine.mqh:194` (`GetAIConfidence`)

```
score = 50
SE a previsao veio mesmo do modelo (LoadAIPrediction && AI_Signal != "UNAVAILABLE"):
    +20  se a direcao da IA coincide com o sinal pedido
    + AI_Score * 0,40
    + probabilidade_da_direcao * 0,30
SENAO (fallback local, nao e' IA):
    +15  se TrendBuy/TrendSell
    +10  se 30 < RSI < 70
    +10  se ADX >= MinimumADX
se NAO veio do modelo: score = min(score, AIUnavailableConfidenceCap = 40)
score *= MemoryBoost(simbolo)
score = clamp(score, 0, 100)
```

Duas correcoes que estao escritas no proprio codigo: (a) o teto de 40 vale **so** para o fallback - aplicado tambem a leitura real (v1.2.162, P1.125) fechava o gate para sempre, porque `40 < MinAIConfidence 60`; (b) sem o teto, o fallback chegava a **85** com nome de IA.

### 7.3 Quem decide - `GetAIEngineSignal` (:372) e `GetCombinedSignal` (:461)

`GetAIEngineSignal`: sem previsao -> marca `AISemPrevisao()=true` e devolve **0** (ausencia de opiniao, nao veredicto). Com previsao: `AI_Score < MinAIConfidence (40)` -> 0; depois o **texto** manda (`STRONG_BUY`/`STRONG_SELL`), depois `BUY/SELL` com a probabilidade da direcao maior que a oposta, e so no fim as probabilidades com margem > 10 pontos.

`GetCombinedSignal`, com `AIHasSignalAuthority = true` (e' o valor no `Config.mqh:743`):

| Situacao | Resultado |
|---|---|
| IA deu direcao (`ai != 0`) | **devolve a IA** - o tecnico e' apoio |
| IA calada **e** `AIFallbackToTechNoPrediction` **e** sem previsao publicada | **devolve o tecnico** (log `[AI] SEM MODELO`) |
| IA calada com previsao existente | **0** - nao opera |

Sem autoridade (`false`): tecnico == IA -> esse; tecnico 0 e IA com `AI_Score > 75` -> IA; lados opostos -> `AIConflictBlocks` (a IA so cancela se estiver fresca **e** com `AI_Score >= AIConflictMinScore = 80`).

**Aplicado ao numero de hoje:** XAUUSD H1 devolveu `confidence 47,0`. Passa o piso `MinAIConfidence 40` (logo `GetAIEngineSignal` pode dar direcao), mas **nao** chega aos **75** de `AIAuthorityMinScore`. Os dois numeros medem coisas diferentes - "a IA e' confiavel?" e "a IA fala por mim?" - e e' isso que explica uma entrada que existe para um piso e nao para o outro.

### 7.4 Score ponderado - `AdvancedAIScore` (:565)

```
score  = GetAIConfidence(sinal) * ExecutionWeight
       +/- (100 * TrendWeight)      / (-40 * TrendWeight)   se ha/nao tendencia
       +  ADX * StrengthWeight                              (ADX em falta -> 0, neutro)
       +/- (100 * MarketWeight)     / (-60 * MarketWeight)  spread bom/mao
       +/- 8 / -12                                          volatilidade
       +  6                                                 bonus direcional
clamp 0..100
```

### 7.5 Pesos adaptativos - `AI\AdaptiveWeights.mqh`

Base: `Trend 0,30 / Momentum 0,25 / Strength 0,20 / Market 0,15 / Execution 0,10` (soma 1,00).

| Gatilho (`AdjustWeights`) | Ajuste |
|---|---|
| `winRate < 35` | Trend **+0,05**, Execution **+0,03**, Momentum **-0,03** |
| `35 <= winRate < 50` | Trend **+0,02**, Execution **+0,01** |
| `winRate > 70` | Momentum **+0,03**, Strength **+0,02**, Trend **-0,02** |
| `drawdown > 10` | Execution **+0,04**, Market **+0,03**, Momentum **-0,03** |
| `profitFactor > 2` | Strength **+0,02** |
| `slippage > 20` | Execution **+0,03**, Market **+0,02** |
| `volatilityScore > 80` | Market **+0,04**, Execution **+0,02** |

Cada peso e' limitado a **0,05 .. 0,60** (`ClampWeight`) e a soma e' renormalizada (`NormalizeWeights`). Ou seja: o aprendizado **nunca** desliga uma dimensao, so' a comprime ate 5%.

### 7.6 O aprendizado que mexe no score - `AI\LearningHistory.mqh` + `AI\AILearningMemory.mqh`

Fonte: deals reais do historico (`AILearningImportHistory`) e cada deal novo (`AILearningRecordDeal`). Por simbolo mantem `totalTrades/wins/losses/consecutive*` e uma **forca de memoria**:

| Evento | Efeito |
|---|---|
| trade vencedor | `memoryStrength += 1,0` |
| trade perdedor | `memoryStrength -= 1,0` |
| (sempre) | `memoryStrength = ClampMemory(...)`; `learningWeight = 0,70 + winrate * 0,60` |

`MemoryBoost` (traduz a memoria em multiplicador de score):

| `memoryStrength` | Boost |
|---|---|
| `>= 20` | **1,25** |
| `>= 15` | 1,18 |
| `>= 10` | 1,12 |
| `>= 5` | 1,06 |
| entre -5 e +5 | 1,00 |
| `<= -5` | 0,94 |
| `<= -10` | 0,88 |
| `<= -15` | 0,80 |
| `<= -20` | **0,70** |

Vies por **direcao** (`DirBoost`, amostra minima `LearningDirMinTrades`): `WR>=70 -> 1,10`; `>=55 -> 1,05`; `<=30 -> 0,90`; `<=45 -> 0,95`; senao 1,00.
Vies por **hora do servidor** (`HourBoost`, amostra minima `LearningHourMinTrades`): `WR>=70 -> 1,08`; `>=55 -> 1,04`; `<=30 -> 0,92`; `<=45 -> 0,96`; senao 1,00.

Composicao final no score (`LearningAdjustedScore`):

```
score_final = score * MemoryBoost(simbolo) * [DirBoost se LearningDirBoostEnabled] * LearningHourScoreFactor
se boost < 1 e LearningPenaltyEnabled == false -> boost = 1   (por omissao so' INCENTIVA)
LearningHourScoreFactor tem piso LearningHourScoreFloor (0,90)
```

Ha ainda penalizacoes de **lote** separadas do score (`LearningLotPenalty`, `LearningHourLotPenalty`), o que explica o `system_status.json` mostrar `WR=53,8% MEM=1,00 BOOST=1,00` - a memoria ainda nao acumulou forca suficiente para mexer no boost.

### 7.7 O que o EA ve hoje (medido, nao inferido)

| Origem | Valor |
|---|---|
| `Files\Data\system_status.json` 21:17:14 | `learning: T=13 W=7 L=6 WR=53,8% MEM=1,00 BOOST=1,00 BUY=38%(8) SELL=80%(5) MELHOR_HORA=1h(100%)`, `ai: available=true, signal=SELL, confidence=35,10` |
| `/api/ai/predict` XAUUSD H1 16:46 | `BUY`, `confidence 47,0`, `prob_buy 0,4703`, `edge 0,2497`, `accuracy 0,5831` |

Os dois numeros **nao se contradizem**: o `system_status.json` e' o retrato de **uma instancia** (EURUSD), o `/api/ai/predict` foi pedido para **XAUUSD**. Sao dados de simbolos diferentes no mesmo minuto.

---

## 8. O nucleo Rust (`core/src`) - as regras que ele proprio declara

34 modulos em `Files\XAU_AI_PRO\core\src`: `account`, `bridge`, `connectors` (+ `connectors_mock.rs`), `execution`, `market`, `mt5session`, `protocol`, `risk`, `strategy`, `updates`, mais `config.rs`, `eahttp.rs`, `lib.rs` e `main.rs`. Nao e' o motor de decisao do EA - e' a camada nativa que fala com o MT5, faz backtest/paper e aplica risco quando corre.

### 8.1 O motor de risco, regra a regra (`core/src/risk/engine.rs`)

`RiskEngine::evaluate()` corre **seis verificacoes por ordem** e devolve `RiskDecision { approved, reason, code, suggested_lot }`:

| Ordem | Linha | Regra | Constante que a define |
|---|---|---|---|
| 1 | `:116` | **Kill switch** / trading desligado | `trading_enabled` |
| 2 | `:125` | **Spread maximo** (so' quando ha' dados de mercado) | `max_spread_points` = **30** |
| 3 | `:139` | **Lote maximo / minimo** explicito | `max_lot` = **0.5**, `min_lot` = **0.01** |
| 4 | `:155` | **Drawdown maximo** (pico -> equity atual) | `max_drawdown_pct` = **0.10** |
| 5 | `:175` | **Perda diaria maxima**, e so' com baseline do dia valido | `max_daily_loss_pct` = **0.05** |
| 6 | `:186` | Tudo ok -> aprovado | - |

`RiskConfig::default()` ainda define `risk_per_trade_pct = 0.01` (1% da equity por trade) e **`trading_enabled = false`** com o comentario "Fail-closed: uma instalacao nova nunca pode operar sem habilitacao explicita". `calculate_lot()` (`:65`) converte risco + stop em pontos em lote; `reset_daily_if_needed()` (`:84`) roda o contador a meia-noite.

### 8.2 Ha' tres conjuntos de limites ao mesmo tempo - e so' um esta' a valer

Isto e' a regra de negocio mais importante do documento, porque os tres numeros existem em paralelo e divergem:

| Limite | Rust (`core/src/risk/config.rs`) | Python (`/api/risk/state`, `backend\risk_gate.py`) | EA (inputs ancorados em `DECLARADO.json`) |
|---|---|---|---|
| Perda diaria | **5%** (`max_daily_loss_pct 0.05`) | **2,0%** (`max_daily_loss_pct: 2.0`) | **3,0%** (`MaxDailyLossPercent`) |
| Drawdown | **10%** (`max_drawdown_pct 0.10`) | **15,0%** (`max_drawdown_pct: 15.0`) | **6,0%** (`MaxDrawdownPercent`) |
| Risco por trade | **1%** (`risk_per_trade_pct 0.01`) | - | **0,5%** (`RiskPercent` / `RiskPerTradePercent`) |
| Exposicao / posicoes | `max_lot 0.5`, `max_spread_points 30` | `max_positions: 5`, `withdrawals_enabled: false` | `MaxOpenPositions 50`, `MaxExposurePercent 20.0`, `MaxSpreadPct 0.6` |

**Quem manda hoje:** o **EA** (e' ele que abre ordens) e, para o que o app mostra, o **`risk_gate.py`**. O **Rust nao corre** - `9002`/`9003` nao escutam, e `/api/risk/state` responde do processo Python. Ou seja: os 5% / 10% do Rust sao **codigo escrito e nao aplicado**, e o documento nao deve apresenta-los como a politica em vigor.

---

## 9. Os numeros de hoje (medidos, com a fonte ao lado)

### 9.1 Forward - dia 2 de 30

| Facto | Valor (17/11/2026 16:14:30) | Fonte |
|---|---|---|
| Janela | **16/11 19:00 -> 16/12 19:00 servidor** (14:00 local) | `EQUIPE\FORWARD\DECLARADO.json` |
| Dias completos | **0 de 30** (o dia do servidor 17/11 so' fecha as 23:59 servidor = 18:59 local) | `FORWARD.md` |
| Binario | MD5 `844081BF2D51D6A4072B150C3DDC6EBD`, **1 066 188 B**, 16/11 09:45:57 -> `divergente=False` | `ultima_medicao.log` |
| Governanca | `A1706B17...29C029B9D` (8 `meta.json`) -> `mudou=False` | idem |
| Fonte | SHA256 `16FF6BC0...AA74FD6` (121 173 B, 13/11 23:51:31) | `DECLARADO.json` |
| Frota | **13/13** ligados (`bit=1, cod=0`), **2 obsoletas** (`USDCLP`, `USDCOP`, idade 1585 min), **0** sem permissao | `medicao.jsonl` |
| Funil lido | `sinais=73`, `trades=0`, `AllowTrade=73` na instancia USDSEK; intervalo do dia **73..5008** | `ultima_medicao.log` |
| Conta | equity **13 044,65**, balance **13 038,61**, gate `True`, `HEALTHY`, **2 posicoes EA** | idem |
| DD ao vivo | pico 13 051,51 -> equity 13 044,65 = **0,05%** | idem |
| IA | disponivel em **16** simbolos (`ia_sonda_motivo=ok`) | idem |
| `1003` (falha de transporte) | **5** no dia | idem |

Histórico por dia do servidor (de `FORWARD.md`): 10/11 com 23 amostras e frota 15/15; 11/11 e 12/11 com 12 e 11 amostras, `v1.2.205`/`v1.2.210`; **14/11 e 15/11 com 1 amostra e `MD5 ok = NAO`** (o ficheiro de estado nao foi lido nesses dias); 16/11 com 9 amostras e **13/13**; 17/11 com 4 amostras. Nenhum dia tem 30 amostras: a cobertura do proprio forward e' um dado, nao um detalhe.

### 9.2 G11 - a metrica de trade

Medido as 17/11 00:20 (e reconfirmado igual na remediacao): **`trades=22`, brutos 28, duplicados 6, wins 17, losses 1, PF 2,7899, DD 56,68 USD (0,445%), dias_com_trades=4**. Criterios: `pf_min 1.2` (cumprido), `dd_max_pct 8` (cumprido), `trades_min 30` (**22 de 30 - faltam 8**), `violacoes_risco_max 0` (cumprido). Pela primeira vez neste forward o G11 falha por **uma** condicao.

### 9.3 GATE_REAL - 3 verdes de 12, e o que bloqueia cada um dos 9 restantes

| Gate | Medido hoje | Veredicto | O que o bloqueia |
|---|---|---|---|
| **G1** | conta `type=demo`, `MetaQuotes-Demo`, login `113568614` | **VERMELHO** | E' demo. So' muda com conta real, que e' decisao do DONO (e depende de R-003) |
| **G2** | gateway vivo, watchdog a responder, `heartbeat_age_sec=1.1` | **VERDE** c/ ressalva Q-022 | A tarefa `\AIGateway9027_Watchdog` e' **tarefa agendada, nao servico** |
| **G3** | portas coerentes depois da migracao 9011 -> 9027 | **VERDE** | Redacao a corrigir (P1.13681), nao a fonte: D-186 proibe recompilar |
| **G4** | `[START]` 13/13 as 16:10:43.8, `HANDLE MORTO=0`, `[ATR] SEM LEITURA=0` | **VERMELHO** | Precisava de 24 h continuas: **nao fecha antes de 18/11 16:10:33** (reinicio contado como uptime, precedente D-149) |
| **G5** | 4 trades na janela | **VERMELHO** | Amostra minima por gate; o forward nao a produz sem tempo |
| **G6** | DD 0,04% em **1 de 30** dias | **VERMELHO** | Falta a serie de **30 dias** - e' tempo, nao codigo |
| **G7** | PF historico **0,66** | **VERMELHO** | O historico pesa contra; o PF do forward (2,79) ainda nao substitui o historico |
| **G8** | **6 SELL** de 16 direcionais = **37,5%** | **VERMELHO** | Piso de **100** sinais direcionais - e' volume, nao regra |
| **G9** | 0,5 / 3,0 / 6,0 (risco, diario, DD) | **VERDE** | - |
| **G10** | `Symbols=14`, com **USDCLP** dentro | **VERMELHO** | A lista declarada tem **13**; ha' um simbolo a mais na configuracao de mercado |
| **G11** | PF 2,7899, DD 0,445%, **22 de 30** trades | **VERMELHO** | Falta o piso de 30 trades **e** os 30 dias da janela |
| **G12** | (a) 12 014,1 ms **(b)** 0,097% **(c1)** 1 socket `terminal64`, 0 `msedge` **(c2)** **5,56%** **(d)** 1 517 | **VERMELHO** (4 de 5) | So' o **(c2)**: `121/(121+2 056) = 5,56%` contra tecto de **5,0%** - faltam **9 pedidos invalidos** na mesma janela. E precisa de **24 h continuas** |

**Nao existe "10/10".** O pedido do DONO ("aprovar EA 30 dias ok 10/10") foi respondido por medicao: sao **12** condicoes (G1..G12, o G12 nasceu a 16/11 18:10 por D-195 e entrou **vermelho**), e o veredicto dos 30 dias so' existe a partir de **16/12/2026 19:00 servidor = 14:00 local** (D-194).

### 9.4 Os documentos de pendencias, pelo numero

| Documento | Tamanho | Estado medido |
|---|---|---|
| `PENDENCIAS.md` (raiz do EA) | **294 473 B**, **3 148 linhas** | **101** ocorrencias `ABERT`, **109** `FECHAD`, **24** `PENDENTE`, **319** mencoes `P1.`; cabecalho datado de **08/11 06:20** (desatualizado - v. D-05) |
| `PROGRESS.md` | **313 067 B**, **3 927 linhas** | Ultima entrada e' o "Forward 3" de **12/11 04:50 -> 12/12 04:50** (v. D-06); nao cobre a janela de 16/11 |
| `GATE_REAL.md` | **53 007 B** | Fonte dos criterios e das remediacoes; estado **3 de 12** |
| `DECISOES.md` | - | Decisoes ate **D-206**, com a remediacao de 17/11 que sustenta a tabela 9.3 |
| `CONVERSAS.md` | - | Registo append-only de pedidos e medicoes |

**O que isto diz sobre "o que falta":** dos 9 gates vermelhos, **quatro sao tempo** (G4, G6, G11 e a parte de 24 h do G12), **dois sao volume de amostra** (G5, G8), **um e' configuracao** (G10 - USDCLP), **um e' decisao do DONO** (G1 - conta real) e **um e' medida** (G7 - PF historico). O **G12 (c2)** e' o unico a menos de **9 pedidos** de mudar de cor - e continua a ser o mais proximo de fechar.

---

*Levantado por DELTA em 17/11/2026 17:05. Metodo: `Get-ChildItem -Recurse` sobre as duas arvores + leitura do cabecalho de cada ficheiro + `Docs\version.json` + `/api/health` + `/api/metrics` + `/api/watchdog` + `/api/risk/state` + `system_status.json` + `DECLARADO.json` + `medicao.jsonl` + `GATE_REAL.md`/`DECISOES.md`. Nenhum ficheiro de codigo, input, grafico ou ordem foi alterado; este documento e' so' leitura do que existe.*
