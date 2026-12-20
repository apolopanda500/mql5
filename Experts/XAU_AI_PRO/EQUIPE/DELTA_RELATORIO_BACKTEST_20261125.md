# Relatorio de backtest - 25/11/2026 (agente DELTA)

Build testado: v1.2.242 -> **v1.2.243 (P1.3674)**. Symbol GOLD, deposito 1000 USD, leverage 500.

## Resultado em uma linha

O EA ABRE ORDENS. Cadeia completa validada: sinal -> validacao -> simulacao -> execucao
-> ordem -> SL/TP -> fecho. O defeito que reduzia o RR de 2.00 para 1.00 foi corrigido e
**provado por medicao** no run 7711994695357910900.

## Provas

| Run | Janela | Config | Deals | Trades | Resultado |
|---|---|---|---|---|---|
| 7711951749316105448 | 10-12/11, m1 ohlc | defaults de producao | 0 | 0 | 0.00 |
| 7711953548721209864 | 10-12/11, m1 ohlc | pos P1.3673 | 0 | 0 | 0.00 |
| 7711957441892323739 | 01-08/10, open prices | contramao=100 | 0 | 0 | 0.00 |
| 7711958352473710049 | 01-08/10, open prices | contramao=100 + prob neutra + TP 900 | 28 | 14 | -29.98 |
| **7711994695357910900** | **01-08/10, open prices** | **v1.2.243, TP 600 / SL 300, prob por confianca, contramao=100** | **14** | **7** | **-13.71** |

## Run 5 (7711994695357910900) - prova do P1.3674

Config usada: `DELTA_G_GOLD_7D.ini` + `DELTA_I_GOLD_7D.set`
(`TakeProfitPoints=600`, `StopLossPoints=300`, `SimulationUseConfidence=true`,
`ScenarioCounterTrendMaxADX=100.0` apenas como override de diagnostico).

Relatorio do tester: 14 deals, 7 trades, 1 ganho / 6 perdas, PF 0.2383,
max DD 1.37%, short 6 / long 1, max perdas consecutivas 4, saldo final 986.29.

Log (corte a partir da linha 42609 do `Tester\logs\20261125.log`):

```
[COST] OK | GOLD | custo=0.55 US$ = 9.2% do alvo | spread=55.0 pts | alvo=600 pts
[RISK] RR da entrada | GOLD | TP=600 pts | SL=300 pts | RR=2.00
[TRADE] OPEN | GOLD | LOT=0.01
```

Contagens da janela: `[TRADE] OPEN` = 7, `SIMULACAO BLOQUEADA` = 38,
`[COST] TP ELEVADO` = 0, `CUSTO BLOQUEADO` = 0, `contramao` = 44.

## Porque o EA nao abria ordens (causa medida, nao suposta)

### 1. Veto de contramao engolia 100% dos sinais
```
[VALIDATION] BLOCK | TREND BUY | GOLD | contramao vetada | tendencia formada | ADX=22.5 >= 22.0
DECISION BLOCKED | VALIDATION | Symbol=GOLD | Signal=1 | Reason=VALIDATION: TREND BUY
```
`SignalCore.mqh` gera BUY quando EMA50>EMA200 **no M5/M15**. `MarketScenario.mqh` mede a
tendencia por outro caminho e conclui TREND_DOWN. Resultado: o sinal nasce "com tendencia"
para o gerador e "contra a tendencia" para o validador. Com ADX>=`ScenarioCounterTrendMaxADX`
(22.0) o veto e total. Nos 2 dias de 10-12/11: 56 sinais, 56 vetados, 0 trades.

Este gate e decisao registada do DONO (Q-079 / D-190, proposta 22.0 -> 26.0 adiada para
17/12/2026). **Nada foi alterado no default.** No teste uso-se `ScenarioCounterTrendMaxADX=100.0`
apenas no `.set`, para medir o que existe do outro lado do gate.

### 2. Depois do veto, a simulacao recusava por esperanca negativa
```
EXECUTION: SIMULACAO BLOQUEADA | GOLD | Razao=Low probability | Prob=0.40 | RR=1.00 | R_sim=300 pts
```
42 de 55 sinais. A recusa esta CORRETA: prob 0.40 com RR 1.00 da EP_R = -0.20, abaixo do
piso de compensacao 0.10 do P1.3673. O defeito estava no `RR=1.00`: o TP nominal do `.set`
era 600 pts contra SL 300 pts (RR 2.0), mas a simulacao recebia **R_sim=300 pts**.

**CORRIGIDO na v1.2.243 (P1.3674)**: em `Core/ExecutionEngine.mqh` o alvo adaptativo
(`tpPontos = slBase * TargetFactorForGrade(conviction)`) passou a ter piso em
`TakeProfitPoints`. Regra simetrica ao P1.3672: o alvo adaptativo e livre de subir quando
vale mais, nunca de descer abaixo do input. `MinTargetPoints` / `MaxTargetPoints` continuam
a mandar depois e o SL nao e tocado.

Prova no run 5: `[RISK] RR da entrada | GOLD | TP=600 pts | SL=300 pts | RR=2.00` e as 7
ordens abriram. **Zero** linhas `RR=1.00` em todo o run.

### 3. O que sobra agora (38 de 45 sinais) - e ARITMETICA CORRETA, nao defeito
```
EXECUTION: SIMULACAO BLOQUEADA | GOLD | Razao=Low probability | Prob=0.35 | RR=2.00 | R_sim=300 pts
```
38 bloqueios, todos com a mesma assinatura: Prob=0.35 com RR=2.00 da EP_R = +0.05, que e
positivo mas fica abaixo de `MinSimulationCompensationEP = 0.10`. A recusa e aritmeticamente
correta e nao deve ser afrouxada.

**Causa estrutural medida**: `Core/ExecutionEngine.mqh` alimenta `SimulationEngine` com
`GetAIConfidence(signal, symbol)`. Dentro do Strategy Tester nao existe
`Data\prediction_<SIMBOLO>.json` (a sandbox do tester e outra pasta e o pipeline Python nao
escreve la), portanto `aiReal=false` e `AI/AIEngine.mqh` aplica o tecto
`AIUnavailableConfidenceCap = 40.0`. A conviccao maxima possivel no backtest e 40, logo a
probabilidade maxima e 0.40 e a EP maxima com RR 2.0 e 0.20. O funil do backtest esta
limitado pelo TECTO DE IA AUSENTE, nao pela estrategia.

Consequencia pratica: **nenhum backtest deste EA pode produzir conviccao alta enquanto a IA
nao tiver modelo publicado.** E a razao tecnica do pedido "modelos reais 10/10": com modelo
publicado (`aiReal=true`) o tecto de 40 desaparece e o mesmo sinal passa a ter probabilidade
acima de 0.3667 (o que a compensacao de 0.10 exige com RR 2.0).

Resto do funil, sem impacto material: `VALIDATION: MTF` 4-5, `VALIDATION: ADX BLOCK` 3,
`VALIDATION: VOLATILITY` 3, `MARKET INTEL: fechamento da sessao em 5 min` 1,
`Score 39.13 < Min 40.00` 1.

## Correcoes de codigo feitas nesta sessao

v1.2.242:
- `Core/Config.mqh`: novo `MinSimulationCompensationEP = 0.10`.
- `Enterprise/SimulationEngine.mqh` (P1.3673): a probabilidade deixa de vetar sozinha.
  `probOk = (prob >= piso) || (EP_R >= MAX(MinSimulationExpectancy, MinSimulationCompensationEP))`.
- `Enterprise/VersionManager.mqh`: EA_VERSION_STRING + changelog.

v1.2.243 (P1.3674):
- `Core/ExecutionEngine.mqh`: piso do alvo adaptativo em `TakeProfitPoints`.
- `Enterprise/VersionManager.mqh`: EA_VERSION_STRING 1.2.243 + changelog.
- Compilacao x64: **0 errors, 0 warnings** (27870 ms, build 6328).

## Limpeza de disco (executada)

| Alvo | Antes | Depois |
|---|---|---|
| `MQL5\Files\Temp` | 2952 ficheiros / 1238.32 MB | 29 / 19.75 MB |
| `*.bak` (varredura em MQL5) | 1388 ficheiros / 200.04 MB | 0 / 0 MB |

Total libertado: ~1.42 GB.

## Configs de teste criadas (MQL5\Profiles\Tester)

- `DELTA_F_GOLD_LONG.ini` / `.set` - 42 dias, open prices, backup desligado.
- `DELTA_G_GOLD_7D.ini` / `.set` - 7 dias, open prices, `ScenarioCounterTrendMaxADX=100`.
- `DELTA_H_GOLD_7D.set` - igual ao G + `SimulationUseConfidence=false` + `TakeProfitPoints=900`.
- `DELTA_I_GOLD_7D.set` - igual ao G + `TakeProfitPoints=600` + `SimulationUseConfidence=true`
  (config do run 5, a que prova o P1.3674).

Estas configs sao de DIAGNOSTICO. Nao substituem os defaults de producao.

## Proximo passo recomendado

1. ~~Corrigir a reducao do TP para 300 pts antes da simulacao~~ - FEITO e medido (P1.3674).
2. Publicar modelo de IA real para que `aiReal=true` e a conviccao deixe de estar capada em
   40. Sem isto o funil do backtest fica preso em Prob<=0.40 e EP<=0.20.
3. Decidir o `ScenarioCounterTrendMaxADX` definitivo (D-190 ja registado, 22 -> 26).
4. Alinhar a definicao de tendencia entre `SignalCore` e `MarketScenario` - e a raiz do
   defeito 1; sem alinhamento, o funil fica estruturalmente estreito.
5. So depois reabrir a janela congelada (D-186) para medicao de forward.

Backtest nao garante resultado futuro. O run positivo de operacao nao e prova de lucro.
