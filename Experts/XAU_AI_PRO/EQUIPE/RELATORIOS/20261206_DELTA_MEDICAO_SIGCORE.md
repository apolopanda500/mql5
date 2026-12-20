# DELTA — Medicao do criterio de 25% no SignalCore (EMA)

Data: 2026-12-06 17:45 (local, UTC-3) · Conta 391773676 · XM Global / XMGlobal-MT5 14
Agente: DELTA (equipe ALFA-DELTA) · Nada foi alterado em SignalCore.mqh. So leitura.

## 1. Porque esta medicao vem antes de qualquer patch

`Core\SignalCore.mqh` usa o mesmo numero (25% contra o bid) do saneamento do ATR,
mas aqui ele aparece em QUATRO sitios e com um efeito pior:

| linha | onde | o que faz |
|---|---|---|
| 309-320 | `SignalEmaFromCloses` | descarta fechos da janela `min(periodo*4+10, 1200)` fora de `bid*[0.75, 1.25]` |
| 331 | idem | se sobram menos de `janela+3` barras, devolve `false` (simbolo SEM LEITURA) |
| 372 | idem | guarda final: `|ema1-bid|/bid > 0.25` => `false` |
| 633-634 / 659-660 | `GetSignal` / releitura com handles novos | cache/`iMA` "lixo" se a EMA estiver a mais de 25% do bid |

A diferenca em relacao ao caso do ATR: no ATR o defeito tornava o valor RUIM; aqui
o defeito pode tornar o valor BONITO E ERRADO — a banda corta a cauda antiga da
serie, a EMA e reconstruida so com o recente, e a guarda final (que compara com o
bid de agora) PASSA. O simbolo deixa de estar mudo e passa a ter uma tendencia
enviesada para o preco de hoje.

## 2. Como foi medido

Sonda de leitura `Scripts\delta_sigcore_measure.mq5` (sem CTrade, sem OrderSend):

- replica o criterio ATUAL: banda global `bid*[0.75, 1.25]` sobre os fechos;
- replica um criterio LOCAL: mediana aparada em 2 passagens, janela 21 fechos
  (`half=10`), `HI_FAC=4.0` / `LO_FAC=0.25` — a mesma forma ja validada em
  `Indicators\VolatilityFilter.mqh`;
- calcula a EMA com a MESMA semente (SMA dos primeiros `janela` fechos) e o
  mesmo `k=2/(n+1)` do `SignalEmaFromCloses`;
- aplica a guarda final de 25% aos dois resultados;
- conta, ao longo da serie, quantas barras teriam a EMA a mais de 25% do fecho
  da propria barra (falso positivo do criterio).

Execucao: `delta_sigcore_measure.ex5` no grafico BTCUSD H1, 0 errors / 0 warnings.
Provas: `20261206_DELTA_PROVA_SIGCORE_EMA.csv` (40 series) e
`20261206_DELTA_PROVA_SIGCORE_GOLD.csv` (8 series, controlo).

## 3. Resultado — crypto (o universo que interessa)

Agregado das 40 series: **10 938 fechos descartados** pelo criterio ATUAL,
**0** pelo LOCAL. Series sem leitura: **14** com o ATUAL, **12** com o LOCAL.
**1 369 barras** (de 21 880 medidas) tiveram a EMA a mais de 25% do fecho da
propria barra.

### 3.1 Series que o EA realmente usa

| serie | papel no EA | ATUAL | LOCAL | delta |
|---|---|---|---|---|
| BTCUSD H1 p=200 | TrendTF (EMA200) | **SEM LEITURA** (705/810 descartados) | 52612.71 = 12.50% do bid | leitura resgatada |
| BTCUSD H4 p=50 | filtro H4 | **SEM LEITURA** (184/210) | 52644.60 = 12.57% | leitura resgatada |
| ETHUSD H4 p=200 | filtro H4 | **SEM LEITURA** (685/810) | 1804.00 = 24.23% | leitura resgatada |
| DOGEUSD H4 p=200 | filtro H4 | **SEM LEITURA** (676/810) | 0.06024 = 23.31% | leitura resgatada |
| XRPUSD H4 p=200 | filtro H4 | **SEM LEITURA** (685/810) | 0.98472 = 26.65% | ainda fora (limite) |
| SOLUSD H4 p=200 | filtro H4 | 70.39 = 13.46% | 75.51 = 21.72% | **+7.28%** |
| BTCUSD H1 p=50 | entrada/MTF | 46076.75 = 1.48% | 45992.20 = 1.66% | -0.18% |
| ETHUSD H1 p=200 | TrendTF | 1544.96 = 6.39% | 1546.08 = 6.47% | +0.07% |

### 3.2 O caso "bonito e errado" (o mais perigoso)

| serie | ATUAL | LOCAL (honesto) | delta |
|---|---|---|---|
| ETHUSD D1 p=50 | 1664.86 = 14.65% do bid [OK] | 1931.54 = **33.01%** [recusada] | **+16.02%** |
| SOLUSD D1 p=50 | 71.03 = 14.50% [OK] | 80.91 = 30.42% [recusada] | +13.90% |
| SOLUSD H4 p=200 | 70.39 = 13.46% [OK] | 75.51 = 21.72% [OK] | +7.28% |

No ETHUSD D1: a banda global cortou 150 dos 210 fechos (os antigos, mais altos),
a EMA50 saiu a 14.65% do bid e passou a guarda; o valor honesto com a serie
inteira e 1931.54 — 16% acima. O filtro de tendencia passa a ver uma tendencia
mais "cola ao preco" do que aquela que existe.

### 3.3 Falso positivo da guarda final de 25% (barras medidas)

| serie | barras com EMA > 25% do fecho da propria barra | max desvio |
|---|---|---|
| DOGEUSD D1 p=200 | 333 / 610 (54.6%) | 90.48% |
| SOLUSD D1 p=200 | 251 / 610 (41.1%) | 93.93% |
| XRPUSD D1 p=200 | 243 / 610 (39.8%) | 91.51% |
| ETHUSD D1 p=200 | 221 / 610 (36.2%) | 89.00% |
| BTCUSD D1 p=200 | 72 / 610 (11.8%) | 67.10% |
| BTCUSD H1 p=200 | 23 / 610 (3.8%) | 34.58% |

Ou seja: em D1 de crypto, a guarda final declararia "lixo" mais de um terco da
historia legitima. Nao e ruido — e o criterio a estar errado para escalas lentas.

## 4. Controlo: GOLD (o defeito e de crypto, nao geral)

| serie | ATUAL | LOCAL | delta |
|---|---|---|---|
| GOLD H1 p=200 | 3669.92 (0 descartes) | 3669.92 | 0.00% |
| GOLD H4 p=200 | 3834.14 (0 descartes) | 3834.14 | 0.00% |
| GOLD D1 p=200 | 4083.19 (385/810) | 4169.18 | +2.11% |
| GOLD D1 p=50 | 3920.85 (32/210) | 3921.12 | +0.01% |
| GOLD M15/M5/H1/H4 p=50 | 0 descartes em todas | identico | 0.00% |

O GOLD tem 0 descartes em todas as series intraday. O defeito e especifico de
instrumentos que em 2026 andaram muito em pouco tempo (crypto), nao do criterio
em abstrato.

## 5. Dois defeitos distintos, duas correcoes distintas

D1 — SANEAMENTO (linhas 309-331): trocar a banda global pela continuidade local
(mediana aparada 2 passagens), exactamente o que ja esta em `VolatilityFilter.mqh`.
Resgata leitura em BTCUSD H1/H4, ETHUSD H4, DOGEUSD H4 e devolve o valor honesto
em ETHUSD/SOLUSD D1.

D2 — GUARDA FINAL (linha 372 e 633-660): o teste "EMA a mais de 25% do bid =
lixo" e falso em TF lentos com tendencia forte (medido: ate 54.6% das barras).
O objectivo original do P1.3515 era detectar serie em ESCALA DE OSCILADOR ou
0.00 — para isso basta comparar a EMA com a MEDIANA DA PROPRIA JANELA na mesma
forma (`[med*0.25, med*4]`), que continua a apanhar os casos medidos em 09/11
(XAUUSD EMA200=0.00 com buffer em escala 0-100) sem recusar tendencia legitima.
MAS: so o D1 pode ir sozinho; o D2 mexe na classificacao de direccao e tem de
ser medido contra o historico antes (quantas vezes a guarda antiga recusou vs a
nova, e o que muda nos sinais).

## 6. Nada foi alterado

`Core\SignalCore.mqh` esta intacto. Nenhuma ordem enviada (0 posicoes, 0 ordens).
Estado dos 5 graficos: `[PERM] MQL_TRADE_ALLOWED=1` confirmado durante toda a
medicao (17:41:03 SOLUSD, 17:41:52 DOGEUSD, 17:41:55 ETHUSD, alem de BTCUSD M5/H1).

Observacao: as instancias reiniciaram com `motivo=1` (REASON_REMOVE) entre
17:41:03 e 17:42 — nao e REASON_RECOMPILE (motivo=2) e nao foi a sonda (scripts
nao removem EAs). Registar para o caso de ser reattach manual do operador.

## 7. Pendente / proximo dono

1. Decisao do dono sobre o DEPLOY do que ja esta validado (ATR + P2).
2. Autorizacao para o D1 do SignalCore (patch pequeno, mesma forma do ATR).
3. Autorizacao + medicao propria para o D2 (afecta regra de ENTRADA).
4. `Config\xai_universe.txt` nao inclui GOLD nem XAUUSD; o simbulo de ouro neste
   broker e `GOLD`. A sonda usou `XAUUSD` por defeito e o simbolo nao existe.
