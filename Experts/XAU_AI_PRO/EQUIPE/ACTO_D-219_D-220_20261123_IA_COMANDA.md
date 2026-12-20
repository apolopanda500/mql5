# ACTO D-219 / D-220 - 23/11/2026 09:20 (hora local do terminal)

Agente: DELTA (Agente 2)
Fonte de todos os dados: journal do expert + journal do terminal + `list_open_charts` +
`get_trading_open_positions` + `get_workspace_info`, medidos entre 09:10 e 09:20 locais.

---

## D-219 - O BIT MQL_TRADE_ALLOWED FOI LIGADO NOS 16 GRAFICOS (estado novo)

O bloqueio que dominou a sessao anterior (16 graficos com `MQL_TRADE_ALLOWED=0`,
`veredicto=3`, `suite=3`) **deixou de existir**. Sequencia medida no journal:

```
09:16:13.617  [PERM] ZECUSD  | MQL_TRADE_ALLOWED=0 ... veredicto=3 | suite=3 | PROGRAMA sem permissao
09:16:28.782  [PERM] ZECUSD  | MQL_TRADE_ALLOWED=1 ... veredicto=0 | suite=0 | PODE NEGOCIAR nesta instancia
09:16:34.797  [PERM] ZECUSD  | MQL_TRADE_ALLOWED=1 ... veredicto=0 | suite=0
09:16:42.635  XRPUSD ... 09:16:46.224 UNIUSD ... 09:16:49.781 NEARUSD ...
09:16:55.205  LTCUSD ... 09:16:58.710 LINKUSD ... 09:17:02.418 ETCUSD ...
09:17:05.745  DOGEUSD ... 09:17:10.379 DASHUSD ... 09:17:13.954 BCHUSD ...
09:17:20.161  AVAXUSD ... 09:17:26.635 AAVEUSD ... 09:17:30.064 SOLUSD ...
09:17:34.080  GOLD ... 09:17:38.996 ETHUSD ... 09:17:43.870 BTCUSD
```

Todos com `MQL_TRADE_ALLOWED=1 TERMINAL_TRADE_ALLOWED=1 ACCOUNT_TRADE_ALLOWED=1
ACCOUNT_TRADE_EXPERT=1 TERMINAL_CONNECTED=1 | veredicto=0 | suite=0`.

Consequencia: `CTradeGate::Evaluate()` (portao local do OnTick) e
`CTradeGate::EvaluateSuite()` passam a devolver `TG_OK` nos 16. O `[TRADE BLOCK]`
desapareceu do journal e o `RunTradePipeline()` passou a correr de facto:
`[SCANNER] START`, `[SCANNER] SIGNAL OK`, `[VALIDATION]`, `[DECISION]`.

**Regra que continua valida:** o bit e POR GRAFICO, nao viaja em `.tpl`/`.chr`,
nao e escrito por API, `chart_open`+`chart_add_expert` nasce com 0 e
`chart_apply_template` APAGA-o (REASON_TEMPLATE, `[STOP] motivo=7`). Logo:
**nao reaplicar templates nos 16 graficos**.

## D-220 - CAUSA-RAIZ DOS ZERO TRADES DEPOIS DE O PORTAO ABRIR (aritmetica medida)

Com o portao aberto, o pipeline corre e e barrado em `[VALIDATION]`, nos filtros.
Os quatro bloqueios observados entre 09:19:33 e 09:19:40, por simbolo:

| Filtro | Evidencia literal | Natureza |
|---|---|---|
| `CORRELACAO` | `[SCANNER] BLOCK \| AllowTrade \| GBPUSD \| Motivo=CORRELACAO \| gbp CURTA risco 0.00 + 0.30 > teto 0.12` (idem AUDUSD, NZDUSD) | **ESTRUTURAL e decisivo** |
| `VALIDATION: MTF` | `[VALIDATION] BLOCK \| MTF \| USDSGD` / `USDJPY` / `USDCHF` / `BTCUSD` | conjuntural (MTF TF15 ainda a aquecer: `BarsCalc=-1`, `Error=4807`) |
| `VALIDATION: TREND SELL/BUY` | `USDCAD` ADX=28.2 >= 22.0, `USDSEK` ADX=23.3, `USDCNH` ADX=31.7 | regra correcta (contramao vetada) |
| `VALIDATION: SPREAD` | `DOGEUSD \| Spread=114.00 \| Max=33.75` | conjuntural de corretora |

**Aritmetica do bloqueio estrutural** (`Core/Config.mqh:1820`,
`input double MaxCorrelatedRiskPercent = 3.0;  // % do balance`):

```
teto de correlacao = 3,0% x balance 4,13 USD = 0,124 USD
risco por trade    = RiskPerTradeUsd = 0,30 USD  (escada 0,30/0,10/0,20/0,60)
0,00 + 0,30 > 0,12  =>  qualquer entrada em simbolo correlacionado ao USD e vetada
```

Isto e, **com a banca actual de 4,13 USD nenhuma entrada de 0,30 USD passa a
guarda de correlacao**, qualquer que seja o simbolo cotado em USD. Para 0,30 USD
passar a 3,0% a banca teria de ser >= 10,00 USD. Explicacao do resultado medido:
`[SCANNER] RESUMO | visitas=316 | sinais=316 | trades=0 | bloqueios=316`.

Duas saidas possiveis (exigem decisao do DONO, porque ambas mexem no risco):

- **(A) parametro**: `MaxCorrelatedRiskPercent 3.0 -> 10.0` (teto 0,41 USD com a
  banca actual) **ou** `RiskPerTradeUsd 0.30 -> 0.10` (2,4% da banca). Alterar
  inputs obriga a `chart_add_expert` com `ExpertParameters`, o que **repõe
  MQL_TRADE_ALLOWED=0** -> o DONO teria de voltar a marcar F7 nos graficos
  alterados.
- **(B) codigo**: piso do teto de correlacao em `1 x risco por trade` quando o
  degrau de crescimento e `PEQUENA` (`Core/GrowthPolicy.mqh`), deixando o teto em
  % mandar a partir de `GrowthSmallLimitUsd=50`. Nao mexe em inputs, mas exige
  LOCK + compilar (recompilar NAO apaga o bit; aplicar template apaga).

## Outros factos medidos nesta janela

- **IA a responder**: `09:16:02.204 web request GET http://127.0.0.1:9027/api/ai/predict?symbol=XAUUSD&timeframe=H1 140 bytes`
  e o mesmo para `symbol=GOLD ... 1077 bytes`, ambos HTTP 200 no journal do
  terminal. O `401` das 09:14:50 ficou sem repeticao -> era pedido de uma origem
  sem o header (sonda/grafico antigo), nao dos 16 graficos.
- **Auto-recuperacao do gateway**: `[AI] GATEWAY | HTTP 1003` as 09:17:50.710
  (codigo de transporte) seguido de `[AI] GATEWAY RECUPERADO | BTCUSD | H1 |
  falhas=1 | cego=0s | resposta=1079B | sem intervencao` as 09:17:50.968.
- **Meta de crescimento ja em codigo**: `EnableGrowthPolicy=true`,
  `GrowthSmallLimitUsd=50.0`, `GrowthMediumLimitUsd=200.0`,
  `GrowthSmallTargetUsd=0.50`, `GrowthMediumTargetUsd=1.00`,
  `GrowthSmallLotTarget=0.01`, `GrowthMediumLotTarget=0.02` em todos os 16.
- **Conta**: 391773676 (XMGlobal-MT5 14, REAL, hedging), balance 4,13,
  credit 3,30, equity 7,43, margin 0,00, **zero posicoes e zero ordens**.
- **Desvios de input que continuam abertos** (nao corrigidos nesta janela, porque
  corrigir apaga o bit): `EnableMultiSymbol=true` em 11 graficos com lista de
  forex (ver `[SCANNER] START USDSGD/GBPUSD/USDJPY/AUDUSD/USDCAD/NZDUSD/USDCHF/
  USDSEK/USDCNH` a correr dentro de DOGEUSD); `EnablePipelineMasterGuard=false`
  em BTCUSD/ETHUSD/GOLD; `EnableDailyProfitTarget=true` +
  `DailyProfitTargetBalancePct=0.8` + `DailyProfitStopTrading=true` nos 12 cripto.
