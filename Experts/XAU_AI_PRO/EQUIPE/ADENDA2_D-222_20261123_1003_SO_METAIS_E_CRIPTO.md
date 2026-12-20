# ADENDA 2 AO ACTO D-222 — 10:03: SO METAIS E CRIPTO, SEM FOREX

- **Data:** 23/11/2026 10:03 (local)
- **Agente:** DELTA
- **Palavra do DONO:** *"nao colocar forex agora so metals e criptos"*
- **Substitui:** a lista de simbolos da ADENDA de 10:00 (que incluia
  GBPUSD e AUDUSD).

## 1. O que muda na pratica

Os 16 graficos abertos **ja sao** metal + cripto:

```
GOLD
BTCUSD  ETHUSD  SOLUSD  XRPUSD  DOGEUSD  LTCUSD  BCHUSD  DASHUSD
ETCUSD  LINKUSD NEARUSD UNIUSD  AVAXUSD AAVEUSD ZECUSD
```

O forex entra por uma porta lateral: `EnableMultiSymbol = true` em 11
graficos faz cada um deles varrer a lista `Symbols`, que inclui
`GBPUSD, USDJPY, AUDUSD, NZDUSD, USDCHF, USDCAD` e as exoticas. Foi assim
que o journal mediu `[VALIDATION] APPROVED | GBPUSD | Signal=-1` as
09:30:42 e `APPROVED | AUDUSD` as 09:30:44.

**Desligar `EnableMultiSymbol` resolve isto de uma vez**: cada grafico passa
a operar so o proprio simbolo, e todos os 16 sao metal/cripto. Ganhos
laterais medidos no journal: desaparecem os `SYMBOL MANAGER | Symbol not
found: USDCLP/USDCOP/USDCZK`, o `Trade disabled | USDBRL` e os
`[VALIDATION] BLOCK | MTF` de pares forex.

## 2. Pacote final — 9 campos em F7 > Inputs

| # | Input | Hoje | Novo | Porque |
|---|---|---|---|---|
| 1 | `StopLossPoints` | 300 | **100** | 1R no lote minimo: 3,00 → **1,00 USD** |
| 2 | `RiskPerTradeUsd` | 0.30 | **1.00** | risco autorizado pelo DONO |
| 3 | `MaxRiskPerTradeUsd` | 1.00 | **1.10** | tecto absoluto com 10% de folga |
| 4 | `MaxRiskPerTradePercentCap` | 10.0 | **30.0** | 30% x 4,13 = 1,24 USD ≥ 1,00 |
| 5 | `MaxTotalRiskPercent` | 10.0 | **30.0** | envelope igual ao tecto por operacao |
| 6 | `MaxCorrelatedRiskPercent` | 3.0 | **30.0** | sem isto o guarda de correlacao veta |
| 7 | `GrowthSmallTargetUsd` | 0.5 | **1.0** | alvo do degrau passa a igualar o alvo real da ordem |
| 8 | `GrowthMaxCostPctOfTarget` | 20.0 | **60.0** | cripto tem spread de 0,22-0,55 USD no lote minimo |
| 9 | `EnableMultiSymbol` | true (11 graficos) | **false** | corta o forex e o ruido de simbolos estranhos |

**Nao mudam:** `TakeProfitPoints` (600), `RewardRatio` (2.0),
`MinRewardRatio` (1.0), `MaxDailyLossUsd` (5.00), `MaxDailyLossPercent`
(30.0), `MinAIConfidence` (35.0), `EnableRealAccountGuard` (true),
`BlockRealAccounts` (false), `AIGatewayUrl` (9027), `AIGatewayToken`.

O alvo NAO precisa de campo novo: com `RewardRatio = 2.0` o TP segue o
stop (`tpPontos = slPontos x RewardRatio`), logo o alvo efectivo e 2x o
risco — 2,00 USD nos simbolos de ponto caro e 0,70 USD no BTCUSD.

## 3. O que MEDIU o journal sobre o risco real por simbolo

```
09:17:44  BTCUSD   Stop=3500 pts  ValorPorLote=35.00   -> 1R(0.01) = 0.35 USD
09:25:38  LINKUSD  Stop=300 pts   ValorPorLote=300.00  -> 1R(0.01) = 3.00 USD
10:01:33  XRPUSD   Stop=300 pts   ValorPorLote=300.00  -> 1R(0.01) = 3.00 USD
10:01:33  BCHUSD   Stop=300 pts   ValorPorLote=300.00  -> 1R(0.01) = 3.00 USD
10:01:33  ZECUSD   Stop=300 pts   ValorPorLote=300.00  -> 1R(0.01) = 3.00 USD
10:01:39  DOGEUSD  Stop=300 pts   ValorPorLote=300.00  -> 1R(0.01) = 3.00 USD
```

Duas conclusoes que a medicao impoe:

1. **Quase toda a cripto deste broker tem 1,00 USD por ponto por lote**
   (contrato de 100 000 unidades a 5 casas). Só o BTCUSD tem 0,01 USD por
   ponto. Logo `StopLossPoints = 100` da 1,00 USD de risco em todas elas e
   0,01 USD no BTC — mas o BTC tem piso por ATR e continua nos 3500 pts,
   portanto 0,35 USD.
2. **O GOLD nao cabe nesta conta.** O stop real do ouro e ATR-driven
   (~1000 pts com ATR H1 ~10,00), o que da `1R(0,01 lote) ≈ 10,00 USD` =
   **242% da banca de 4,13**. Nenhum pacote de risco resolve isto sem
   reduzir o stop a 100 pts, que seria 1,00 USD de preco num instrumento
   que se move 10-14 USD por hora — stop instantaneo.

## 4. Veredicto por simbolo com o pacote final

| Simbolo | Custo spread 0,01 lote | 60% de 1,00 | Portao de crescimento | Portao de risco | Resultado |
|---|---|---|---|---|---|
| ETHUSD | 0,06 | 0,60 | passa | 1R ~1,00 | **opera** (mas ver ADX) |
| ETCUSD | 0,22 | 0,60 | passa | 1R ~1,00 | **opera** |
| AVAXUSD | 0,286 | 0,60 | passa | 1R ~1,00 | **opera** |
| LTCUSD | 0,322 | 0,60 | passa | 1R ~1,00 | **opera** |
| SOLUSD | 0,366 | 0,60 | passa | 1R ~1,00 | **opera** |
| BTCUSD | 0,40 | 0,60 | passa | 1R 0,35 | **opera** |
| LINKUSD | 0,522 | 0,60 | passa | 1R ~1,00 | **opera** |
| DOGE/XRP/BCH/ZEC/NEAR/DASH | pequeno | 0,60 | passa | 1R ~1,00 | **opera** se o ATR ≤ 110 pts |
| UNIUSD | 0,70 | 0,60 | nao (precisa 70%) | — | bloqueado pelo spread |
| AAVEUSD | 1,10 | 0,60 | nao (precisa 110%) | — | bloqueado pelo spread |
| GOLD | 0,55 | 0,60 | passa | 1R ~10,00 | **bloqueado pelo risco** |

O portao de risco e o que decide no fim: um simbolo cujo stop real (ATR)
passe de 110 pts fica de fora sozinho, com `MIN_LOT_EXCEEDS_RISK_CAP`. Isso
e o comportamento correcto — o lote minimo dele custa mais do que o DONO
autorizou.

## 5. Como aplicar

1. Grafico **ETHUSD** (o de spread mais baixo) → F7 → Inputs → os 9 campos
   → OK → separador **Comum** → confirmar "Permitir negociacao
   algoritmica" marcado → OK.
2. DELTA le o journal e confirma:
   - `[RISCO EM VIGOR] ... risco por trade=1.00 USD (24.2% do saldo) ... teto por operacao=30.00% ... teto absoluto=1.10`
   - `[RISK] CALC USD | ... Stop=100 pts | ValorPorLote=100.00 | ... Lot=0.01`
   - ausencia de `[GROWTH] BLOCK` e de `DECISION BLOCKED | CORRELACAO`.
3. Confirmado, repetir nos outros 15 (nos 11 com `EnableMultiSymbol=true`
   o campo 9 e obrigatorio).

Nao usar `chart_add_expert` com `ExpertParameters` nem `chart_apply_template`:
os dois repostam `MQL_TRADE_ALLOWED=0` (motivo=7, REASON_TEMPLATE).

## 6. Riscos assumidos

- 1,00 USD por operacao sobre 4,13 USD = **24,2% do saldo por trade**.
- Alvo efectivo 2x o risco (RR 2,00): precisa 33,4% de acerto para empatar
  — folga grande face aos 90% que o DONO exige.
- Cripto opera 24/7: nao ha janela de sessao a proteger, o que aumenta o
  numero de ciclos por dia. `MaxTradesPerDay` (200) e `MaxDailyLossUsd`
  (5,00) continuam a ser os travões.
- Nada aqui promete lucro.
