# ACTO D-222 — OPCAO B DO DONO: RISCO POR OPERACAO CABER NO LOTE MINIMO

- **Data:** 23/11/2026 09:48 (local)
- **Agente:** DELTA (Agente 2) — LOCK tomado as 09:47 para 'edit'
- **Decisao do DONO:** resposta `b` a tabela de decisao do ACTO D-221
  (23/11/2026), ou seja **OPCAO B — baixar/ajustar o risco por operacao
  para caber no lote minimo do broker**.
- **Estado da conta no momento:** login 391773676 (XMGlobal-MT5 14, REAL,
  hedging), balance 4,13 USD, credit 3,30 USD, equity 7,43 USD, 0 posicoes,
  0 ordens.
- **Versao em vigor:** XAU_AI_PRO v1.2.217 nos 16 graficos, portao
  MQL_TRADE_ALLOWED=1 nos 16.

---

## 1. O que o journal MEDIU (nao e hipotese)

```
09:23:14.242 [RISCO EM VIGOR] regra=ABSOLUTO 0.30 USD | risco por trade=0.30 USD
             (7.264% do saldo) | saldo=4.13 | equity=7.43
             | teto por operacao=10.00% do saldo | teto absoluto=1.00

09:25:38.968 [RISK] CALC USD | Balance=4.13 | Risco=0.30 USD | Stop=300 pts
             | ValorPorLote=300.00 | DD=10.59% | Fator=0.75 | Lot=0.01

09:26:07.909 [RISK] CALC USD | Balance=4.13 | Risco=0.30 USD | Stop=3500 pts
             | ValorPorLote=35.00 | DD=10.59% | Fator=0.75 | Lot=0.01   (BTCUSD)
```

`ValorPorLote` e o valor em USD de 1,00 lote na distancia do stop. Com
`StopLossPoints = 300`, um lote minimo de 0,01 arrisca:

```
1R(lote minimo) = ValorPorLote x 0.01 = 300.00 x 0.01 = 3.00 USD
3.00 / 4.13 = 72.6% do saldo por operacao
```

Tecto autorizado hoje: `MaxRiskPerTradePercentCap = 10%` → 0,413 USD.
`3.00 / 0.413 = 7.3x` acima do tecto → o lote derivado cai a 0,001, fica
abaixo de `SYMBOL_VOLUME_MIN = 0.01` e `RealGuardBlockMinLotExceedsCap=true`
recusa. E o `[LOT CAP]` medido as 09:30:42 (GBPUSD), 09:30:44 (AUDUSD) e
09:30:16 (NZDUSD).

## 2. A correcao de leitura que a opcao B exige

A frase "baixar o risco por operacao" nao pode ser tomada ao pe da letra:
**baixar** o risco torna o bloqueio pior, porque o lote minimo ja custa
3,00 USD. O que a opcao B exige e uma de duas coisas, e so uma delas e
defensavel:

| Variante | O que muda | Risco por trade | Veredicto |
|---|---|---|---|
| B-300 (literal) | sobe os tectos para 80% e aceita o stop de 300 pts | **3,00 USD = 73% do saldo** | recusada: 2 perdas seguidas apagam a conta e o auto-stop de 5,00 USD nunca chega a agir |
| **B-100 (proposta)** | encurta o stop para 100 pts e sobe os tectos para 30% | **1,00 USD = 24% do saldo** | **aceite** — cabe no lote minimo com risco que a banca ainda suporta |

O risco em USD no lote minimo e exactamente `StopLossPoints x 0.01` para
qualquer simbolo deste broker (porque `ValorPorLote ≈ StopLossPoints` para
os 16). Logo o unico botao que reduz o risco **sem** impedir o lote minimo
e o `StopLossPoints`.

## 3. Pacote B-100 — 8 inputs, mais nada

Aplicar em F7 > Inputs de cada grafico (o bit `MQL_TRADE_ALLOWED` do
grafico **nao** e afectado por editar inputs; so `chart_add_expert`,
`chart_apply_template` ou reattach o repoem a 0 — ver P1.3520).

| # | Input | Hoje | Novo | Porque |
|---|---|---|---|---|
| 1 | `StopLossPoints` | 300 | **100** | 1R no lote minimo: 3,00 → **1,00 USD** |
| 2 | `TakeProfitPoints` | 600 | **200** | mantem RR 2,00 (alvo 2,00 USD) |
| 3 | `RiskPerTradeUsd` | 0.30 | **1.00** | passa a igualar o que o lote minimo custa |
| 4 | `MaxRiskPerTradeUsd` | 1.00 | **1.10** | tecto absoluto com folga de 10% |
| 5 | `MaxRiskPerTradePercentCap` | 10.0 | **30.0** | 30% x 4,13 = 1,24 USD ≥ 1,00 |
| 6 | `MaxTotalRiskPercent` | 10.0 | **30.0** | envelope igual ao tecto por operacao |
| 7 | `MaxCorrelatedRiskPercent` | 3.0 | **30.0** | sem isto o guarda de correlacao veta (0,124 < 1,00) |
| 8 | `GrowthMaxCostPctOfTarget` | 20.0 | **40.0** | alvo do degrau (0,60) passa a tolerar o spread real |

`GrowthSmallTargetUsd` (0,50), `GrowthSmallLotTarget` (0,01),
`MaxDailyLossUsd` (5,00), `MaxDailyLossPercent` (30), `MinAIConfidence`
(35), `AIUnavailableConfidenceCap` (35), `EnableRealAccountGuard` (true) e
`BlockRealAccounts` (false) **nao mudam** — a regra de auto-stop do DONO
(so activa acima de 5,00 USD de perda) fica intacta.

### 3.1 Efeito por simbolo com o pacote B-100

Custo do spread no lote minimo medido no D-221 (custo = alvo minimo viavel x 0,20):

| Simbolo | Custo spread 0,01 lote | 40% de 0,60 | Passa? | 1R no lote minimo |
|---|---|---|---|---|
| ETHUSD | 0,06 | 0,24 | **SIM** | ~0,03 USD |
| ETCUSD | 0,22 | 0,24 | **SIM** | ~0,35 USD |
| GBPUSD | 0,23 | 0,24 | **SIM** | 1,00 USD |
| AUDUSD | 0,23 | 0,24 | **SIM** | 1,00 USD |
| AVAXUSD | 0,286 | 0,24 | nao (precisa 48%) | ~0,35 USD |
| NZDUSD | 0,30 | 0,24 | nao (precisa 50%) | 1,00 USD |
| LTCUSD | 0,322 | 0,24 | nao (precisa 54%) | ~0,35 USD |
| BTCUSD | 0,40 | 0,24 | nao (precisa 67%) | 0,01 USD |
| GOLD | 0,55 | 0,24 | nao (precisa 92%) | 1,00 USD |
| LINKUSD | 0,522 | 0,24 | nao | ~0,35 USD |
| UNIUSD | 0,70 | 0,24 | nao | ~0,35 USD |
| AAVEUSD | 1,10 | 0,24 | nao | ~0,35 USD |

Se o DONO aceitar tolerar 50% em vez de 40% (`GrowthMaxCostPctOfTarget=50`),
entram tambem NZDUSD, AVAXUSD e LTCUSD; GOLD e BTCUSD continuam fora porque
o spread consome 92% e 67% do alvo de 0,60.

**Nota importante:** o GOLD fica bloqueado por ECONOMIA, nao por defeito —
0,55 USD de spread para um alvo de 0,60 USD. Nenhum ajuste de risco resolve
isso; so um alvo maior ou uma banca maior.

### 3.2 ETHUSD — o unico que ja passava o risco

ETHUSD nunca esteve bloqueado pelo tecto (1R ~0,03 USD). Esta bloqueado
pelo portao de ADX: `09:30:36.066 [VALIDATION] ETHUSD | ADX=15.34 |
Min=18.00`. O pacote B-100 nao o desbloqueia. Isto fica registado como
assunto separado (flexibilizar `MinimumADX` em cenario LATERAL exige
decisao escrita do DONO + LOCK + compilar).

## 4. Como aplicar sem perder o portao

1. **Um grafico primeiro** (recomendado: GBPUSD). F7 > Inputs > aplicar os
   8 campos > OK > separador Comum > confirmar "Permitir negociacao
   algoritmica" marcado > OK.
2. Ler o journal e confirmar as tres linhas:
   - `[RISCO EM VIGOR] ... risco por trade=1.00 USD (24.2% do saldo) ... teto por operacao=30.00% ... teto absoluto=1.10`
   - `[RISK] CALC USD | ... Stop=100 pts | ValorPorLote=100.00 | ... Lot=0.01`
   - ausencia de `[LOT CAP]` e de `[GROWTH] BLOCK` para esse simbolo.
3. So depois repetir nos restantes 15 graficos.

**Nao usar** `chart_add_expert` com `ExpertParameters` nem
`chart_apply_template` para isto: os dois repostam `MQL_TRADE_ALLOWED=0`
(motivo=7, REASON_TEMPLATE) e obrigam a remarcar F7 nos 16. Recompilar o
`.ex5` **nao** apaga o bit (motivo=2, REASON_RECOMPILE).

## 5. Riscos assumidos por escrito

- 1,00 USD de risco por operacao sobre 4,13 USD = **24,2% do saldo por
  trade**. Duas perdas seguidas = -2,00 USD (48% da banca).
- `MaxDailyLossUsd=5.00` continua a ser o travão do DONO: 5 perdas no dia
  param a operacao. Com 1,00 USD por trade o auto-stop passa a ser
  alcancavel, o que **nao** acontecia com 3,00 USD por trade.
- Alvo de 2,00 USD (TP 200 pts) contra risco de 1,00 USD = RR 2,00. Isto
  **excede** a faixa de 0,50-1,00 USD pedida pelo DONO; e deliberado: um
  alvo de 0,60 contra risco de 1,00 seria RR 0,60 e exigiria 62% de
  acerto so para empatar.
- O spread consome 23% do alvo no GBPUSD/AUDUSD. Um acerto de 90% nao
  anula esse custo; so o reduz.
- Nada aqui promete lucro. O pacote apenas remove bloqueios aritmeticos e
  deixa o EA com risco que a banca ainda aguenta.

## 6. O que NAO foi feito neste acto

- **Nenhum ficheiro de codigo foi alterado.** Nenhum `.mqh`/`.mq5` tocado,
  nada recompilado.
- **Nenhum grafico foi reattachado.** O bit `MQL_TRADE_ALLOWED=1` dos 16
  continua como o DONO o deixou.
- Os 8 inputs tem de ser aplicados pelo DONO em F7 (passo 4). Nao existe
  caminho por API que os mude sem repor o bit a 0.

## 7. Pendencias que este acto abre

- Confirmar em journal, apos o passo 4, que `[LOT CAP]` desaparece em
  GBPUSD/AUDUSD e que o `[GROWTH] BLOCK` desaparece em GBPUSD/AUDUSD/
  ETCUSD/ETHUSD.
- Decidir `GrowthMaxCostPctOfTarget` 40 (4 simbolos) ou 50 (7 simbolos).
- Decidir o ADX do ETHUSD (15,34 contra 18,00) — separado, exige codigo.
- Os actos D-219/D-220/D-221 estavam por registar; os IDs foram reservados
  no ledger nesta sessao (D-219, D-220, D-221, D-222).
