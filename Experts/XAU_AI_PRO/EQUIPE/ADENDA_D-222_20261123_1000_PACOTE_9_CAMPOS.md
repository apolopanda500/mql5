# ADENDA AO ACTO D-222 — DECISAO DO DONO AS 10:00 (PACOTE FECHADO, 9 CAMPOS)

- **Data:** 23/11/2026 10:00 (local)
- **Agente:** DELTA
- **Acto pai:** `ACTO_D-222_20261123_OPCAO_B_RISCO_E_LOTE_MINIMO.md`
- **Palavras do DONO:** *"pra mim 0.50$ centavos ja esta bom e sim pode
  liberar 1 usd para comecar operar"*

## 1. O que ficou decidido

| Item | Decisao do DONO |
|---|---|
| Risco por operacao | **1,00 USD** (autorizado explicitamente) |
| Alvo minimo do degrau | **0,50 USD** (mantem a regra PEQUENA) |
| Auto-stop | **5,00 USD** de perda (`MaxDailyLossUsd`, nao muda) |

A lista da seccao 3 do D-222 fica **revista**: o alvo do degrau NAO sobe
para 2,00 USD; o que sobe e a tolerancia ao spread
(`GrowthMaxCostPctOfTarget` 20 → 50).

## 2. Pacote final — 9 campos em F7 > Inputs

| # | Input | Hoje | Novo | Porque |
|---|---|---|---|---|
| 1 | `StopLossPoints` | 300 | **100** | 1R no lote minimo: 3,00 → **1,00 USD** |
| 2 | `TakeProfitPoints` | 600 | **100** | lucro de 1,00 USD por acerto |
| 3 | `RewardRatio` | 2.0 | **1.0** | impede o alvo adaptativo de voltar a 2x o stop |
| 4 | `RiskPerTradeUsd` | 0.30 | **1.00** | risco autorizado pelo DONO |
| 5 | `MaxRiskPerTradeUsd` | 1.00 | **1.10** | tecto absoluto com 10% de folga |
| 6 | `MaxRiskPerTradePercentCap` | 10.0 | **30.0** | 30% x 4,13 = 1,24 USD ≥ 1,00 |
| 7 | `MaxTotalRiskPercent` | 10.0 | **30.0** | envelope igual ao tecto por operacao |
| 8 | `MaxCorrelatedRiskPercent` | 3.0 | **30.0** | sem isto o guarda de correlacao veta (0,124 < 1,00) |
| 9 | `GrowthMaxCostPctOfTarget` | 20.0 | **50.0** | alvo de 0,50 passa a tolerar spread ate 0,25 USD |

**Nao mudam:** `GrowthSmallTargetUsd` (0.50), `GrowthSmallLotTarget` (0.01),
`MaxDailyLossUsd` (5.00), `MaxDailyLossPercent` (30.0), `MaxDrawdownPercent`
(30.0), `MinRewardRatio` (1.0), `MinAIConfidence` (35.0),
`AIUnavailableConfidenceCap` (35.0), `EnableRealAccountGuard` (true),
`BlockRealAccounts` (false), `AIGatewayUrl` (9027) e `AIGatewayToken`.

## 3. Simbolos que passam a operar

| Simbolo | Custo spread 0,01 lote | 50% de 0,50 | Passa? | Risco real no lote minimo |
|---|---|---|---|---|
| ETHUSD | 0,06 | 0,25 | **SIM** | ~0,03 USD (mas barrado por ADX 15,34 < 18,00) |
| ETCUSD | 0,22 | 0,25 | **SIM** | ~0,35 USD |
| GBPUSD | 0,23 | 0,25 | **SIM** | 1,00 USD |
| AUDUSD | 0,23 | 0,25 | **SIM** | 1,00 USD |
| NZDUSD | 0,30 | 0,25 | nao (precisa 60%) | — |
| AVAXUSD | 0,286 | 0,25 | nao (precisa 58%) | — |
| LTCUSD | 0,322 | 0,25 | nao (precisa 65%) | — |
| BTCUSD | 0,40 | 0,25 | nao (precisa 80%) | — |
| GOLD | 0,55 | 0,25 | nao (precisa 110%) | — |

## 4. A conta que o DONO tem de ver antes do passo final

Com alvo de 0,50 USD e risco de 1,00 USD, cada acerto paga 0,50 e cada
erro custa 1,00. Descontado o spread de 0,23 no GBPUSD, o acerto liquido
e ~0,27 USD:

```
RR 0,50 bruto   -> precisa 66,7% de acerto so para empatar
RR 0,27 liquido -> precisa 78,7% de acerto so para empatar
```

Por isso os campos 2 e 3 levam o alvo real da ordem para **1,00 USD**
(RR 1,00 bruto / 0,77 liquido → 57% de acerto para empatar). O degrau
continua a medir 0,50 USD porque esse e o piso definido pelo DONO; o alvo
que a ordem leva e 1,00 USD.

Se o DONO quiser mesmo o fecho aos 0,50 USD, usar `TakeProfitPoints = 50`
e `RewardRatio = 0.5` — e entao a taxa de acerto exigida sobe para 79%.

## 5. Como aplicar

1. Grafico **GBPUSD** → F7 → Inputs → os 9 campos → OK → separador
   **Comum** → confirmar "Permitir negociacao algoritmica" marcado → OK.
2. DELTA le o journal e confirma:
   - `[RISCO EM VIGOR] ... risco por trade=1.00 USD (24.2% do saldo) ... teto por operacao=30.00% ... teto absoluto=1.10`
   - `[RISK] CALC USD | ... Stop=100 pts | ValorPorLote=100.00 | ... Lot=0.01`
   - ausencia de `[LOT CAP]`, `[GROWTH] BLOCK` e `DECISION BLOCKED | CORRELACAO` no GBPUSD.
3. So depois repetir nos outros 15 graficos.

Nao usar `chart_add_expert` com `ExpertParameters` nem `chart_apply_template`:
os dois repostam `MQL_TRADE_ALLOWED=0` (motivo=7, REASON_TEMPLATE).

## 6. Riscos assumidos por escrito

- 1,00 USD por operacao sobre 4,13 USD = **24,2% do saldo por trade**.
  Duas perdas seguidas = -2,00 USD (48% da banca).
- `MaxDailyLossUsd=5.00` continua a travar o dia; com 1,00 USD por trade o
  auto-stop passa finalmente a ser alcancavel (com 3,00 USD nunca era).
- Nada aqui promete lucro: o pacote remove bloqueios aritmeticos e deixa o
  EA a operar com o risco que o DONO autorizou.
