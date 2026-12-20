# DELTA - saneamento ATR local + P2 lote de sessao em cripto

Data: 06/12/2026 17:33-17:40 (local, UTC-3) | agente DELTA (equipe ALFA/DELTA)
Conta: XMGlobal-MT5 14 | login 391773676 | REAL hedging | balance 5.94 / equity 8.55

Nenhum commit, nenhum push, nenhuma ordem enviada, nenhum reattach. O `.ex5`
em execucao nos cinco graficos continua o build v1.2.265, sem estes patches.

## 1. Prova numerica ANTES de mexer (só medir)

Sonda de leitura criada e compilada: `Scripts\delta_atr_measure.mq5`
(0 errors / 0 warnings). Replica a janela real do EA (`period*20+10` = **290**
barras, `ATR_SERIE_TOL_PCT` = 25%) e conta, por simbolo/timeframe, quantas
barras o criterio ATUAL descarta. Prova em
`EQUIPE\RELATORIOS\20261206_DELTA_PROVA_ATR_SANEAMENTO.csv` (25 series).

| serie | copiadas | descartadas pelo criterio ATUAL | sanas | ATR atual | ATR local | delta |
|---|---|---|---|---|---|---|
| BTCUSD H1 | 290 | **196** | 94 | 884.32 | 883.47 | -0.10% |
| BTCUSD H4 | 290 | **264** | 26 | 2369.18 | 2033.86 | **-14.15%** |
| BTCUSD D1 | 290 | **286** | 4 | 0.00 SEM LEITURA | 3850.20 | n/a |
| ETHUSD D1 | 290 | 229 | 61 | 115.41 | 118.85 | +2.98% |
| SOLUSD D1 | 290 | 197 | 93 | 4.88 | 5.31 | +8.82% |
| DOGEUSD D1 | 290 | 267 | 23 | 0.00417 | 0.00428 | +2.62% |
| XRPUSD H4 | 290 | 164 | 126 | 0.03021 | 0.03021 | 0.00% |
| XRPUSD H1 | 290 | 3 | 287 | 0.01338 | 0.01338 | -0.00% |
| M5/M15 (todas) | 290 | 0 | 290 | identico | identico | 0.00% |

Duas conclusoes medidas:

1. **ZERO barras descartadas por baixo** da banda em todas as 25 series: o
   descarte e todo do lado de CIMA (historia legitima acima de `bid*1.25`). O
   BTC caiu ~33% em 12 dias, logo tudo o que negociou acima de 58471 passou a
   ser "impossivel" para uma banda ancorada no bid de AGORA.
2. **O dano nao e perder barras, e perder aquecimento do Wilder** - o defeito
   que o P1.137 ja tinha corrigido ao passar a janela de 45 para 290 barras.
   Com 26 de semente o residuo e `(13/14)^11 = 46%` e o ATR sai 14% acima do
   convergido, que e o numero do trailing (`ATRMultiplier=1.2`), do alvo
   dinamico e do `armPts`. Com 4 barras nao ha leitura nenhuma (BTCUSD D1).

## 2. Patch aplicado (autorizado pelo dono)

### `Indicators\VolatilityFilter.mqh` (+161 linhas nesta sessao)
O descarte deixa de ser GLOBAL (banda contra o bid) e passa a ser LOCAL
(continuidade com a vizinhanca). Novas constantes e dois helpers:

- `ATR_SAN_REF_HALF = 10` (janela de 21 fechos), `ATR_SAN_REF_HI_FAC = 4.0`,
  `ATR_SAN_REF_LO_FAC = 0.25`;
- `ATRMedianaDe()` - mediana in-place;
- `ATRRefLocal()` - mediana **aparada** em duas passagens, para cobrir blocos
  CONTIGUOS de barras corrompidas (o caso USDBRL media 7 seguidas);
- saneamento em duas passagens (julga sobre a serie ORIGINAL, so depois
  compacta) para que a mediana nunca leia posicoes ja reescritas;
- log `[ATR] BARRAS SANEADAS` passa a dizer `criterio=LOCAL | janela=21 |
  naBandaAntiga=N`.

O caso que a guarda original existia para apanhar continua apanhado: USDBRL
89657 dentro de uma serie de 5.62 (factor 15950), USDCOP 2270000 e 0.61 contra
3312 (factor 685 e 0.0002). A prova de identidade de serie que ja existia
(`XAI_FechoPertenceAoSimbolo`, 20% contra o bid) **nao foi tocada**.

### `Filters\GlobalScenario.mqh` (+46) e `Core\ExecutionEngine.mqh` (1 linha)
P2 - a cripto nao fecha ao fim de semana:

- novo `SessionIsWeekend()`;
- `SessionBucketNow(const string symbol="")` - para `ASSET_CRYPTO` o dia da
  semana deixa de fechar a sessao; a janela e decidida pela HORA GMT. Para as
  outras classes nada muda (continua `SESSION_CLOSED`);
- `SessionLotFactor` limita o fim de semana de cripto a `SessionLotLate`
  (0.7): mercado aberto nao significa a profundidade de um dia util;
- `SessionBucketNow(symbol)` em vez de `SessionBucketNow()` no fator e nos dois
  logs (`[GLOBAL]` e `EXECUTION: SESSAO`) - a sessao passa a ser julgada para o
  simbolo pedido, nao para o `_Symbol` do grafico.

Antes: `[GLOBAL] BTCUSD | classe=CRIPTO | sessao=FECHADO GMT=20:21 | lote x0.50`.
Depois (domingo 20:21 GMT): `sessao=NOVA_IOQUE`, lote x0.70.
Nenhum input novo e nenhum parametro de risco alterado - usa `SessionLotLate`
e `SessionLotFloor`, que ja existiam.

## 3. Validacao

- `metaeditor5__syntax_check` em `XAU_AI_PRO.mq5` (com os dois patches):
  **0 errors, 0 warnings**.
- Escolhido `syntax_check` e nao `compile` de proposito: recompilar o `.ex5`
  dispara reattach `REASON_RECOMPILE` (motivo=2) nos cinco graficos, que e o
  evento que ja repôs `MQL_TRADE_ALLOWED=0` duas vezes hoje.
- Diff contra HEAD (3 ficheiros, inclui o que ja estava por commitar):
  `VolatilityFilter.mqh` 260+, `GlobalScenario.mqh` 46+, `ExecutionEngine.mqh` 2.

## 4. P1 re-verificado - RESOLVIDO pelo operador

- 17:03:22 / 17:04:35-38: DOGEUSD e SOLUSD com `MQL_TRADE_ALLOWED=0`.
- **17:35:37 SOLUSD** e **17:35:49 DOGEUSD**: `MQL_TRADE_ALLOWED=1 |
  veredicto=0 | suite=0 | PODE NEGOCIAR nesta instancia`.
- **17:36:33**: os CINCO graficos (BTCUSD M5, BTCUSD H1, ETHUSD, DOGEUSD,
  SOLUSD) com `MQL_TRADE_ALLOWED=1`. Frota 5/5.

## 5. Pendente / proximo dono

1. **Deploy**: exige `compile` (nao `syntax_check`) -> reattach nos 5 graficos
   -> confirmar `[PERM] MQL_TRADE_ALLOWED=1` em todos depois. Nao feito sem
   pedido explicito.
2. **Versao**: nao bumped nesta sessao de proposito (o binario em execucao
   continua a ser v1.2.265 e a fonte tambem o diz). Ao deployar, subir as
   fontes em conjunto para v1.2.266 (`#property version "1.466"`,
   `EA_VERSION_STRING`, `.mqproj` e `EV_VERSION_STRING`).
3. **SignalCore.mqh**: tem o MESMO criterio de banda 25% sobre os fechos da
   EMA200 e nao foi tocado (mexe em regra de ENTRADA, nao em leitura). Precisa
   de medicao propria e autorizacao separada.
