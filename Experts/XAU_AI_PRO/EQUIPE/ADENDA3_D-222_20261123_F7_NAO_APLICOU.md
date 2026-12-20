# ADENDA3 D-222 - 23/11/2026 10:35 - O F7 NAO APLICOU E A IA ESTA AFOGADA

Agente: DELTA | Canal: EQUIPE | Estado: LOCK livre (nenhum .mq5/.mqh alterado, nada compilado)

## 1. Prova de que o pacote D-222 NAO esta em vigor

O DONO disse "ja fiz f7 em todos". A medicao de 10:25-10:35 diz o contrario:

| Evidencia | Leitura |
|---|---|
| Journal terminal 10:10-10:31, filtro `expert XAU_AI_PRO` | 0 registos -> nenhum EA reiniciou, logo nenhum F7 foi confirmado com OK |
| Journal expert, filtro `RISCO EM VIGOR` | ultima linha 10:01:37 (`risco por trade=0.30 USD \| teto 10.00% \| absoluto 1.00`) |
| Journal expert, filtro `CALC USD` | 10:01:33 `Risco=0.30 USD \| Stop=300 pts` (BTCUSD: `Stop=3500 pts \| ValorPorLote=35.00`) |
| `.chr` dos 16 graficos (estado gravado dos inputs) | `RiskPerTradeUsd=0.30`, `MaxRiskPerTradePercentCap=10.0`, `MaxTotalRiskPercent=10.0`, `MaxCorrelatedRiskPercent=3.0`, `GrowthSmallTargetUsd=0.50`, `GrowthMaxCostPctOfTarget=20.0`, `AIPollSeconds=15` |
| `EnableMultiSymbol` | `false` em 5 graficos (BTCUSD, ETHUSD, GOLD, SOLUSD, AAVEUSD), `true` ainda em 11 (chart06..chart16) |

Ou seja: falta aplicar 8 campos em 16 graficos e `EnableMultiSymbol=false` em 11.
O `EnableMultiSymbol=false` que ja existe em 5 graficos NAO veio do F7 de agora: ja estava gravado.

## 2. Correcao de aritmetica (importante - a sessao anterior errou 10x)

`volume_min` real medido agora: **ETHUSD = 0.02** (nao 0.01), BTCUSD = 0.01, contract_size = 1, point = 0.01, tick_value = 0.01.

Valor de 1 ponto por lote = 1.00 USD. Logo:

| Simbolo | Stop (pts) | 1R no lote minimo |
|---|---|---|
| ETHUSD | 1500 (15.00 de preco) | 15.00 x 0.02 = **0.30 USD** |
| BTCUSD | 3500 (35.00 de preco) | 35.00 x 0.01 = **0.35 USD** |
| LINKUSD | 300 | 0.30 USD (o log `Risco=0.30 \| Lot=0.01` confirma) |

Conclusao: **com RiskPerTradeUsd=0.30 o EA ja dimensiona no lote minimo exato**; o valor 3.00 USD
de 1R que a sessao anterior assumiu estava errado por um fator de 10. Portanto **nao e preciso
cortar StopLossPoints** - basta subir o risco autorizado e o teto. Com risco 1.00:

- ETHUSD -> lote 0.06, risco real 0.90 USD
- BTCUSD -> lote 0.02, risco real 0.70 USD
- LINKUSD -> lote 0.03, risco real 0.90 USD

## 3. A IA esta operacional mas afogada (causa dos `transporte 1001`)

Medicao direta ao gateway, 13:26Z:

- 1 pedido isolado: HTTP 200, 1081 B, `inference_ms=1181`, sinal BUY 39.8% -> **gateway bom**
- 3 pedidos em paralelo: **1003 nos tres** -> o gateway nao serve concorrencia

O `XAI_RefreshPredictions` (servico) usa `InpTimeoutMs=20000` e falha em ~2 s por simbolo com
`transporte 1001 (ligacao nao concluida) | corpo=0B`. Nao e timeout do EA (AIRequestTimeoutMs=15000):
e ligacao derrubada. Carga atual = 16 graficos a `AIPollSeconds=15` (~1 pedido/s) + servico a 180 s,
contra capacidade de ~0.8 pedido/s. Resultado medido: `IA(ETHUSD) ... ha 747s` (12 min de idade).

Pacote proposto inclui `AIPollSeconds=15 -> 120`, baixando a procura 8x e deixando o servico
(que escreve o ficheiro partilhado) como fonte primaria.

## 4. Ficheiro para o DONO (2 cliques por grafico, sem escrever numeros)

`MQL5\Presets\XAU_AI_PRO_D222_RISCO.set`

```
RiskPerTradeUsd=1.0
MaxRiskPerTradeUsd=1.1
MaxRiskPerTradePercentCap=30.0
MaxTotalRiskPercent=30.0
MaxCorrelatedRiskPercent=30.0
GrowthSmallTargetUsd=1.0
GrowthMaxCostPctOfTarget=60.0
EnableMultiSymbol=false
AIPollSeconds=120
```

Procedimento: F7 > aba Entradas > botao **Carregar** > `XAU_AI_PRO_D222_RISCO.set` > **OK**.
Repetir nos 16 graficos. Editar inputs por F7 nao apaga "Permitir negociacao algoritmica".

Alvo 1.00 (e nao 0.50) porque o portao de crescimento exige `alvo >= custo/0.60`:
BTCUSD custo 0.40 -> minimo 0.67; LINKUSD 0.52 -> 0.87; UNIUSD 0.70 -> 1.17 (fica fora);
AAVEUSD 1.10 -> 1.83 (fica fora).

## 5. Verificacao a fazer depois do OK

1. 16 linhas novas `[RISCO EM VIGOR] ... risco por trade=1.00 USD (24.2% do saldo) | teto por operacao=30.00% | teto absoluto=1.10`
2. `[RISK] CALC USD ... Lot=0.06` em ETHUSD, `Lot=0.02` em BTCUSD
3. desaparecer `[LOT CAP]` e `[GROWTH] BLOCK`
4. `[REFRESC] ciclo | escritos=16 falhas=0` (sem `transporte 1001`)
