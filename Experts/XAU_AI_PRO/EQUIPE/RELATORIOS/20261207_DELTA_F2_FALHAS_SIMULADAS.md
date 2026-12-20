# F2 - FALHAS SIMULADAS | medicao de 07/12/2026

**Autor:** MetaTrader Assistant (sessao do DONO, autorizada as 08:54 local)
**Build no ar:** v1.2.271 (`#property version 1.471`), `[START]` as 08:33:47.666
**Conta:** XMGlobal-MT5 14 / 391773676 (REAL) | saldo 6.88 | equity 9.49
**Regra seguida:** nenhuma ordem real enviada. Toda a medicao e de leitura,
de calculo de margem ou de recusa do proprio terminal.

---

## 1. F2.6 - IDEMPOTENCIA DE ORDEM (reenvio nao duplica)

### 1.1 Mecanismos medidos por leitura de codigo

| # | Guarda | Fonte | Semantica |
|---|---|---|---|
| 1 | `OpenClaimTake()` - CAS por simbolo+conta | `Core/MarketScanner.mqh:88-158` | chave `XAI_PRO_OPENCLAIM_<symbol>_<login>`, valor = vela reclamada. `GlobalVariableSetOnCondition` e indivisivel. **Quem perde o CAS nao executa** (`SCAN_JA_NEGOCIADO` + `porta tomada`). |
| 2 | `OpenClaimRelease()` | `MarketScanner.mqh:160` | so devolve a porta no ramo de falha (`OpenClaimRelease` na linha 990) e so se a reclamacao ainda for desta tentativa. |
| 3 | Latch por vela | `MarketScanner.mqh:215-226` + `820-830` | `AlreadyTradedThisBar` / `MarkTradedBar` apos sucesso - 1 operacao por vela fechada, chave `XAI_PRO_LATCH_<symbol>_<bar_time>`. |
| 4 | Cooldown por simbolo | `MarketScanner.mqh:179-204` | `MinSecondsBetweenTradesPerSymbol` (input vivo = **60**, default compilado 300) por `TimeCurrent()`, via GlobalVariable. Sobrevive a recarga. |
| 5 | AntiLoop | `Enterprise/AntiLoop.mqh:42-43,92` + `SmartExecution.mqh:284` | `CanTrade()` testado em `ValidateExecution` **antes** de qualquer envio; `RecordOpen()` so depois de `RETRY_SUCCESS`. Tecto 5 aberturas / 60 s. |
| 6 | NO_MONEY nao e retentavel | `Enterprise/OrderRetry.mqh:291` | `TRADE_RETCODE_NO_MONEY` esta na lista `IsInvalidRetcode` => sem retry, sem rajada de reenvios. |

### 1.2 O que a historia prova
O proprio `MarketScanner.mqh:53-72` registra a falha que originou a porta:
**duas ordens reais USDJPY 0.03 do mesmo magic, a 8 s de distancia, em 30/11/2026
15:56:54 e 15:57:02** - o padrao check-then-act de duas instancias a passarem
as duas pela leitura antes de qualquer marcacao. A porta CAS (v1.2.253/P1.3701)
foi escrita para fechar exactamente essa janela, e o P1.3702 (v1.2.254)
corrigiu o trinco permanente que ela introduziu na vela seguinte.

### 1.3 O que NAO fica provado hoje
Nao houve injecao de falha real (duas instancias a disputar a mesma vela com
ordem a serio). Provar isso exige **duas instancias no mesmo simbolo** com
`MQL_TRADE_ALLOWED=1` e volume minimo - o que significa enviar ordens reais.
**F2.6 fica MEDIDO por leitura + arqueologia de incidente, NAO FECHADO por
teste de falha.**

---

## 2. CONTA SEM MARGEM (fail-closed) - ESTA PARTE ESTA PROVADA

Medido agora pelo terminal, sem enviar ordem (`trade_check_market_order`,
`trade_order_calc_margin`):

| Caso | Volume | Margem exigida | Resultado |
|---|---|---|---|
| Dentro do cabedal | 0.01 lote | `trade_order_calc_margin` = 47.70 USD/lote => 0.48 USD | `ok=true`, `retcode=0 Done`, `margin=0.48`, `margin_free` 9.49 -> 9.01, `margin_level=1977.08%` |
| Acima do cabedal | 80.0 lote (maximo do simbolo) | 47.70 x 80 = 3 816 USD | **`ok=false`, `retcode=10019 "No money"`** |

Leitura: o portao de margem do terminal **distingue** os dois casos - aceita o
que cabe e **recusa** o que nao cabe. Como `TRADE_RETCODE_NO_MONEY` esta em
`IsInvalidRetcode` (`OrderRetry.mqh:291`), o EA nao reenvia nesse estado: e
fail-closed dos dois lados (broker + retry).
Complemento medido no journal as 08:33:47.666:
`[RISK EM VIGOR] risco por trade=4.00 USD (58.140% do saldo) | teto por
operacao=10.00% | teto absoluto=4.00` e `[MARGIN] Free: 9.49`.

---

## 3. F2.7 - RECONCILIACAO EA x CONTA

Instrumentada e a publicar os dois lados no MESMO instante
(`[STATUS] ... Positions: 0 total EA (terminal) | PosTerminal=0 |
MargemUsada=0.00 | MargemLivre=9.49 | Equity=9.49`), e o `[RESUMO]` separa
`posicoes: 0 EA + 0 manual`.
**Estado: instrumento existe, divergencia medida = 0 (conta vazia). Teste com
posicao aberta NAO executado** - exige uma posicao real. **ABERTO como prova.**

---

## 4. F2.10 - PARAMETROS DE RISCO CONGELADOS

Bloco de risco em vigor, lido dos inputs do grafico `BTCUSD,H1`
(`chart_id 119226910578697`) as 08:35:

```
RiskPercent=0.5              RiskPerTradeUsd=0.5        RiskPerTradePercent=0.5
MaxRiskPerTradeUsd=3.0       MaxRiskPerTradePercentCap=10.0
MicroAccountRiskCapUsd=4.0   MicroAccountMaxBalanceUsd=25.0
EnableMicroAccountRiskCap=true      BlockWhenMinLotExceedsRiskCap=true
MaxTotalRiskPercent=30.0     MaxTotalRiskOpenUsd=4.0
MaxDailyLossPercent=15.0     MaxDailyLossUsd=5.0        MaxDrawdownPercent=30.0
MaxTradesPerDay=200          MaxOpenPositions=20
EnableExposureCap=true       MaxExposurePercent=20.0
StopLossPoints=3500          TakeProfitPoints=20000     MinFreeMargin=1.0
StoplessEmergencyRMult=1.5   SpreadVsEmergencyRMaxPct=50.0
EnableMTFConfirmation=true   AIHasSignalAuthority=true   AIAuthorityMinScore=70.0
MinAIConfidence=35.0         TradeSymbolAllowlist=BTCUSD
MinSecondsBetweenTradesPerSymbol=60        RequireStopLoss=true
```

**Hash SHA256 deste bloco (30 linhas, ASCII, ordem fixa):**
`5DF0EF2A12994AB670C064BB961B82320D24383408C76A72776E4A97DA77A6A3`

A partir de agora, qualquer alteracao a um destes 30 numeros muda o hash e e
detectavel por medicao, sem leitura de codigo. **E o que o F2.10 pede.**

---

## 5. VEREDICTO HONESTO DO GATE F2

| Sub-item | Estado |
|---|---|
| F2.1 kill switch | instrumentado (`[KILL SWITCH] LIVRE`), **nao testado** |
| F2.2 teto de exposicao | implementado (`ACCOUNT_MARGIN`), sem prova de recusa |
| F2.3 limite de posicoes | `MaxOpenPositions=20` aplicado no codigo |
| F2.4 perda diaria / DD | implementado (`MaxDailyLossUsd=5.0`, `MaxDrawdownPercent=30.0`), sem prova de recusa |
| F2.5 spread/slippage | activo e a bloquear em producao (medido: `[VALIDATION] BLOCK | SPREAD` em versoes anteriores) |
| **F2.6 idempotencia** | **MEDIDO por leitura (CAS + latch + cooldown + AntiLoop); falta teste de falha com 2 instancias** |
| F2.7 reconciliacao | instrumentado; **falta teste com posicao** |
| F2.8 magic por instancia | 1 instancia, 1 magic (`2026001`) - sem risco de colisao hoje |
| F2.9 desconexao/freeze | FECHADO em D-064 (v1.2.179), veredicto 21/21 |
| **F2.10 risco congelado** | **FECHADO hoje por hash** |
| Conta sem margem | **PROVADO hoje (10019 No money, sem ordem enviada)** |

**O GATE F2 continua ABERTO.** Ficaram fechados hoje: o caso "conta sem
margem" e o congelamento do risco (hash). Continuam abertos, por exigirem
ordens reais ou falha injectada: F2.1 (kill switch), F2.6 (duplicacao com
duas instancias), F2.7 (reconciliacao com posicao) e a prova de recusa de
F2.2/F2.4.

Nada aqui autoriza go-live, e nada aqui foi apresentado como fechado sem
numero. Nenhuma ordem real foi enviada nesta medicao; 0 posicoes, 0 ordens.
