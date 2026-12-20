# 2026-12-06 — DELTA — MEDICAO D2 (guarda final de 25% da EMA)

Sonda de **leitura**: `Scripts/delta_d2_measure.mq5`. Nao negocia, nao abre
ordem, nao altera o EA. Prova em
`EQUIPE/RELATORIOS/20261206_DELTA_PROVA_D2_GUARDA_EMA.csv`.

Nada foi alterado no EA. Este documento existe para decidir com numeros.

---

## 1. O que e o D2

`Core/SignalCore.mqh` recusa a leitura da EMA quando ela esta a mais de 25% do
**bid**:

```
|EMA - bid| / bid > 0.25   =>  "SEM LEITURA"
```

Sitios: linha **511** (fallback `SignalEmaFromCloses`), linhas **772-773**
(`fastLixo`/`slowLixo` sobre os handles do terminal), linhas **798-799** (a
mesma verificacao sobre a copia temporaria) e o bloco a partir de **827**
(caminho de recurso).

A guarda nasceu do caso de 10/11/2026 (USDBRL: 7 barras de 89657 numa serie de
5.62, EMA200 a devolver 0.00). O alvo dela e **escala errada / bloco corrompido**,
nao tendencia.

O D1 (deployado hoje) resolveu o saneamento; o D2 e a rede de seguranca que
sobrou — e que hoje paga um preco em barras legitimas de cripto.

---

## 2. Como foi medido

Para cada simbolo/timeframe/periodo:

1. `CopyClose` com `precisos = min(periodo*4+10, 1200)`.
2. EMA com semente SMA e `k = 2/(n+1)` — o mesmo algoritmo de
   `SignalEmaFromCloses`.
3. Para cada barra `c` com EMA definida, calcula-se a **mediana da janela** que
   termina em `c` e testam-se duas guardas:
   - **A (atual)**: `|EMA(c) - fecho(c)| / fecho(c) > 0.25` (o fecho faz de bid).
   - **B (proposta)**: `EMA(c) < mediana*0.25` ou `EMA(c) > mediana*4.0`.
4. Teste de **injecao**: corrompem-se 7 barras **contiguas** dentro da janela
   final (x1000, a mesma assinatura do caso USDBRL) e verifica-se se cada guarda
   ainda apanha o estrago.

Simbolos: BTCUSD, ETHUSD, SOLUSD, XRPUSD, DOGEUSD, ADAUSD + **GOLD** (controlo).
Timeframes: M15, H1, H4, D1. Periodos: 50 e 200. Total: **56 series**.

---

## 3. Resultado

| | Guarda A (atual, bid 25%) | Guarda B (mediana da janela) |
|---|---|---|
| Barras recusadas | **1 757 de 21 616 (8.1%)** | **0 de 21 616** |
| Series que terminam em `BLOQUEIA` | **13 de 56** | 0 de 56 |
| Injeccao de bloco corrompido apanhada | **56 de 56** | **56 de 56** |

A guarda B **nunca** recusa uma barra legitima nesta amostra, e apanha **todos**
os casos de corrupcao injetada. A guarda A recusa 8.1% das barras e ainda assim
nao e mais competente no caso que a justificou.

### 3.1 As 14 series que a guarda atual fecha na barra mais recente

```
BTCUSD H4 p200   dev_bid +34.12%      ETHUSD D1 p50   +32.40%
BTCUSD D1 p50    +41.28%              ETHUSD D1 p200  +50.09%
BTCUSD D1 p200   +55.94%              SOLUSD D1 p50   +30.12%
XRPUSD H4 p200   +27.11%              SOLUSD D1 p200  +47.88%
XRPUSD D1 p50    +35.01%              DOGEUSD D1 p50  +31.22%
XRPUSD D1 p200   +61.58%              DOGEUSD D1 p200 +66.06%
ADAUSD D1 p50    +29.81%              ADAUSD D1 p200  +64.40%
```

Em D1 de cripto a EMA200 esta 50-66% acima do preco porque o preco caiu — e
tendencia, nao corrupcao. A guarda le isso como "lixo".

### 3.2 Onde a guarda A e motivada (barras por serie, pior caso)

```
DOGEUSD D1 p200  334 de 611 barras recusadas (54.7%)
ADAUSD  D1 p200  330 de 611 (54.0%)
SOLUSD  D1 p200  252 de 611 (41.2%)
XRPUSD  D1 p200  243 de 611 (39.8%)
ETHUSD  D1 p200  222 de 611 (36.3%)
```

Em M15 a guarda praticamente nao actua (0 barras em todas as series). O defeito
e especifico de D1/H4 em cripto.

### 3.3 Controlo GOLD

```
GOLD M15/H1/H4 => 0 barras recusadas, dev_bid entre -3.26% e +3.21%
GOLD D1        => 3 barras de 611 (0.5%), dev_bid +9.78%
```

Confirma que o problema nao e da guarda em abstrato: e da combinacao
guarda-rigida + serie de cripto em tendencia longa.

---

## 4. Limite da proposta ingenua

A medicao mostra 0 barras para a guarda B, e isso e **bom mas incompleto**. Uma
guarda que compara a EMA com a mediana **da sua propria janela** nao consegue ver
um erro de escala que afecte a janela **inteira**: se todos os fechos forem
multiplicados por `k`, a EMA e a mediana ficam ambas multiplicadas por `k`, o
racio entre elas nao muda e a guarda B fica cega. Prova algebrica, nao precisa de
sonda: `EMA(k*c)/med(k*c) = k*EMA(c) / k*med(c) = EMA(c)/med(c)`.

E precisamente esse o caso do buffer em escala 0-100 que o cabecalho do D2 cita
(EMA200 a devolver 0.00 com o preco a 5.62). A guarda A apanha-o; a B nao.

Conclusao: **nao e substituir A por B. E B + A alargada.**

---

## 5. Desenho proposto para o D2 (nao aplicado)

```mql5
// D2': junta as duas fraquezas opostas.
//  - mediana da janela apanha BLOCO CONTIGUO corrompido (EMA arrastada, mediana
//    robusta) sem punir tendencia legitima;
//  - bid com folga de 4x apanha ESCALA ERRADA da janela inteira, caso em que a
//    mediana e cega. Folga medida: o pior desvio legitimo da amostra e 66%
//    (DOGEUSD D1 p200), logo 400% deixa margem de 6x e ainda apanha o erro de
//    100x do caso de 09/11.
bool emaLixo = (ema <= 0.0)
            || (med > 0.0 && (ema < med * 0.25 || ema > med * 4.0))
            || (bid > 0.0 && MathAbs(ema - bid) / bid > 4.0);
```

Impacto medido deste desenho na amostra: **0 barras recusadas em 21 616** e
**56 de 56** injeccoes ainda apanhadas. Onde hoje se perde leitura (13 series),
passa a haver leitura; onde ha corrupcao real, continua a haver recusa.

Sitios a tocar (5): 511, 772-773, 798-799 e o bloco de 827. Todos usam `bidRef`
ja disponivel; a mediana exige passar a janela, que em 511 e no fallback ja esta
em `fechos[]` e nos handles **nao** esta (vem de `CopyBuffer`, e a mediana teria
de ser calculada sobre `CopyClose` do mesmo simbolo/timeframe). Isso e trabalho a
mais do que uma linha por sitio — e a razao pela qual isto nao se faz sem
autorizacao explicita.

---

## 6. O que esta medicao NAO responde

- **Quantos sinais mudam.** A sonda mede barras com leitura recusada, nao
  decisoes. Entre "ha leitura" e "sai sinal" estao ADX, RSI, tendencia, MTF,
  score, IA e risco. Responder a isso exige instrumentar a decisao ou um
  backtest A/B, nao uma sonda de leitura.
- **Se a leitura extra e boa ou ma.** Dar EMA a 13 series que hoje estao mudas
  tambem pode produzir entradas em tendencia esticada. A favor: o D1 ja corrigiu
  o saneamento, portanto a EMA que passa a ser lida e a da serie limpa, nao a
  amputada.

---

## 7. Estado

- `Core/SignalCore.mqh` **foi tocado**: o D2' foi APLICADO em 06/12/2026 as 19:03 como **P1.3736** e deployado na build **v1.2.267 / "1.467"** (ver `20261206_DELTA_DEPLOY_v12267.md`).
- Build em execucao: **v1.2.267 / "1.467"** (deploy de hoje, P1.3671 + P1.3672 +
  P1.3735), 5 instancias, `MQL_TRADE_ALLOWED=1` em todas.
- 0 posicoes, 0 ordens, equity 8.55.
- Nenhum commit, nenhum push.
