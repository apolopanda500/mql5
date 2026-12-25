# NOTA ALFA — R30 / v1.2.359 — a linha NEUTRO passa a dizer porque nao ha sinal

Data: 25/12/2026 18:16 (local, -03:00)
Conta: 1302510369 (demo, XMGlobal-MT5 6)
EA: XAU_AI_PRO v1.2.359 / `#property version "1.559"`
Graficos: BTCUSD M15, ETHUSD M15, GOLD M15 (perfil `XAI_FWD_20261213_PRESNAP`)

## 1. Defeito medido

Journal da conta, 25/12/2026:

```
17:56:49.003  [SIGNAL] NEUTRO | ETHUSD | quem mediu=ETHUSD | tendencia=ALTA
              EMA50=1577.55 EMA200=1560.58 | RSI[1]=47.28 RSI[2]=45.98
              | pede: BUY RSI<50.0 e a subir (pullback) ou RSI>50.0 e a subir (continuacao) ...
17:56:57.431  [SIGNAL] NEUTRO | BTCUSD | ... | RSI[1]=45.19 RSI[2]=42.15 | pede: BUY ...
```

Nas duas linhas o RSI estava **abaixo de 50 e a subir**, que e exactamente a
condicao que a propria linha anuncia como "pede: BUY". Quem zerou foi a
confirmacao M15. O unico rasto desse zero era o `[SIGNAL] MTF ZEROU` do R28,
**limitado a 1x/hora por simbolo** (portao `sig_mtf_zero_`), portanto na
maioria dos `NEUTRO` a explicacao nao existia — e o `NEUTRO` e precisamente a
linha que o operador le (1x/hora por simbolo, por conta).

Defeito: o desfecho (NEUTRO) e publicado, o motivo nao.

## 2. Correcao (`Core/SignalCore.mqh`)

1. `int sinalAntesMTF = sinalLocal;` guardado imediatamente **antes** do bloco
   de confirmacao M15 — a direcao que a regra tecnica pediu deixa de ser
   perdida quando a M15 a zera.
2. A linha `[SIGNAL] NEUTRO` ganha tres campos, calculados so quando ela vai
   mesmo sair (o portao 1x/hora continua a mandar):

```
| regra_tecnica=NEUTRO (a regra tecnica nao pediu entrada)
|              BUY pedido pela regra, ZERADO pela M15
|              SELL pedido pela regra, ZERADO pela M15
| M15=fast=1575.39653 slow=1578.01650   (ou)   M15=SEM LEITURA (fail-closed)
| EnableMTFConfirmation=true|false
```

## 3. Direcao

**So acrescenta observabilidade.** O valor devolvido continua a ser o mesmo `0`
nas mesmas condicoes, a regra de sinal nao muda, o `[SIGNAL] MTF ZEROU`
continua como estava, e nenhum limite, lote, alvo, SL/TP, spread, RR,
confianca de IA, EdgeGate, allowlist ou parametro de risco foi tocado.

## 4. Validacao

- `agent-toolkit.ps1 check`: 119 ficheiros, UTF-8 valido, chaves balanceadas,
  `#include` resolvidos.
- `agent-toolkit.ps1 deploy`: **Result: 0 errors, 0 warnings**;
  `XAU_AI_PRO.ex5` publicado as 18:15:09.
- Reattach por round-trip (`XAI_R30_TMP` criado e apagado): `[START] XAU_AI_PRO
  v1.2.359` as 18:15:14.846 nos tres graficos.
- Seis fontes de identidade em 1.2.359 / 1.559.

## 5. Prova pendente — declarada

O portao `sig_neu_` de 1x/hora e por simbolo **e por conta**: o ultimo NEUTRO
saiu as 17:56:49/17:56:57, portanto o primeiro NEUTRO com os campos novos pode
sair ate cerca de **18:56**. Ate essa linha existir, a correcao esta provada por
leitura de codigo e por compilacao 0 errors / 0 warnings — nao por medicao no
journal. Nao se declara provado o que ainda nao foi medido.

Linha esperada (exemplo do caso medido, se repetir):

```
[SIGNAL] NEUTRO | ETHUSD | quem mediu=ETHUSD | tendencia=ALTA | EMA50=... EMA200=...
 | RSI[1]=... RSI[2]=... | regra_tecnica=BUY pedido pela regra, ZERADO pela M15
 | M15=fast=... slow=... | EnableMTFConfirmation=false | pede: BUY ...
```

## 6. Continua por decidir (dono)

1. **Divergencia R28/R30**: `EnableMTFConfirmation=false` nos graficos BTCUSD e
   ETHUSD, mas o gerador continua a exigir a M15 internamente. Corrigir isso e
   **mudanca de comportamento** (deixaria os BUY das 17:05 e das 17:56 seguir
   para score/custo/IA) e so se faz por ordem explicita.
2. **Piso da IA**: o bloqueio medido depois do afrouxamento R26 e
   `[AI] AUTORIDADE RECUSADA | score=41.10 | piso=45.00` (17:31:03) e
   `score=40.30` (18:01:06). Baixar `AIAuthorityMinScore` e decisao do dono,
   com os numeros de edge do R26 (BTCUSD PF 0.63, ETHUSD PF 0.19, conta PF 0.30).
3. **GOLD**: fora da `TradeSymbolAllowlist` e com o feed parado (97823 s). Nao e
   um defeito de codigo; exige allowlist e feed.
