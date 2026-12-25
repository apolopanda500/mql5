# NOTA ALFA / DELTA — 25/12/2026 — R28 — O ZERO DO GERADOR PASSA A TER NOME

## 1. O que se viu e o que se suspeitou

Journal de 25/12, conta 1302510369, `v1.2.356`:

```
16:56:49 ETHUSD | tendencia=ALTA | EMA50=1578.12 EMA200=1560.02 | RSI[1]=47.82 RSI[2]=46.24 | -> NEUTRO
16:56:55 BTCUSD | tendencia=ALTA | EMA50=49568.18 EMA200=48781.01 | RSI[1]=45.82 RSI[2]=43.41 | -> NEUTRO
```

Nos dois o RSI estava **abaixo de 50 e a subir**, que é literalmente o que a
mesma linha publica como `pede: BUY RSI<50.0 e a subir (pullback)`. A regra de
pullback (`Core/SignalCore.mqh`) deu 1. Quem zerou foi a confirmação M15
(P1.3675 / v1.2.244), que exige `EMA20>EMA50` no `ConfirmTF1` - e que **não
consulta** o input `EnableMTFConfirmation`. Pior: `ConfirmBuyMTF` devolve `false`
tanto quando a M15 está contra como quando **não há leitura** - dois factos
distintos, o mesmo desfecho, zero rasto.

## 2. Correção (só observabilidade)

`Core/SignalCore.mqh`: o zero do gerador passa a imprimir

```
[SIGNAL] MTF ZEROU | simbolo | sinal=BUY|SELL | RSI[1]= | M15 lido|M15 SEM LEITURA (fail-closed)
                   | fast= | slow= | EnableMTFConfirmation=true|false | decisao=SEM SINAL
```

1x/hora por símbolo (`AccountLogGatePodeImprimir("sig_mtf_zero_"+simbolo, 3600)`).
O valor devolvido continua a ser exactamente o mesmo (0) nas mesmas condições.
Nenhuma regra, limite, lote, alvo, SL/TP, spread, RR, confiança de IA ou
parâmetro de risco foi tocado.

## 3. Prova, na primeira avaliação depois do reload (17:05:21)

```
17:05:21.940 ETHUSD | sinal=BUY | RSI[1]=48.31 | M15 lido | fast=1575.39653
                    | slow=1578.01650 | EnableMTFConfirmation=false | decisao=SEM SINAL
17:05:22.052 BTCUSD | sinal=BUY | RSI[1]=46.06 | M15 lido | fast=49473.37828
                    | slow=49563.29511 | EnableMTFConfirmation=false | decisao=SEM SINAL
```

Três factos medidos numa linha:

1. a regra de pullback **deu BUY** nos dois símbolos (o sinal existia);
2. a M15 está **contra** (`fast<slow` nos dois: 1575.40<1578.02 e 49473.38<49563.30);
3. `EnableMTFConfirmation=false` — **o operador tem a MTF desligada e o gerador
   aplica-a de qualquer maneira**.

Foi por isto que o afrouxamento do R26 (14:30:58) não produziu uma única ordem:
o caminho nunca chegava à IA nem ao portão de edge.

## 4. A divergência fica registada, não corrigida

`EnableMTFConfirmation` governa a guarda do **validador** (`2f` do inventário),
não a exigência interna do gerador. Hoje são dois interruptores com o mesmo nome
e alcances diferentes — a mesma família do `volume`/`quantity` do `AGENTS.md`.
Mexer no gerador é mudar **comportamento** (mais sinais, e com o validador
também desligado, entram sem confirmação de timeframe nenhuma). Isso é decisão do
dono, com estes números em cima da mesa:

- com o gerador a respeitar o input, os dois BUY de 17:05 teriam passado à fase
  seguinte (IA/score/custo) e não sabemos ainda se virariam ordem;
- com o comportamento actual, o EA só entra quando a M15 alinhar com a M5/M15 de
  entrada — e isso pode ser raro em tendência lateral.

## 5. Estado

`v1.2.357` / `1.557` nos três gráficos (reload 17:05:21, perfil
`XAI_FWD_20261213_PRESNAP`, temporário `XAI_R28_TMP` apagado). Compilação
**0 errors, 0 warnings**. Conta: 12 429,03 USD, 0 posições, 0 ordens.
