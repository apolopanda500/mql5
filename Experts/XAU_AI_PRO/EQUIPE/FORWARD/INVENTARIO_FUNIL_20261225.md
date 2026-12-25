# INVENTÁRIO DO FUNIL — 25/12/2026 — O QUE FALTA ENTRE SINAL E ORDEM

Objectivo: depois de desligar `BlockClassModelAI` e `EnableEdgeGate` (R26,
14:30:58), **nomear** as guardas que ainda estão no caminho de um sinal até uma
ordem, com o valor vivo de cada uma nos três gráficos. Sem inventar: cada linha
tem ficheiro e linha de código.

Estado no momento desta nota: `v1.2.356`, 0 posições, 0 ordens, equity 12 429,03.
Último `[SIGNAL] BUY` no journal: nenhum desde 14:31 (o gerador está em `NEUTRO`).

## 1. Ordem real do caminho (lida no código)

`Core/MarketScanner.mqh` → `Core/DecisionEngine.mqh:590 AllowTradeEx` →
claim da vela → `ExecuteTrade`.

| # | Guarda | Onde | Valor vivo |
|---|---|---|---|
| 1 | Gerador de sinal (EMA trend + regra RSI) | `Core/SignalCore.mqh` | `NEUTRO` nos 2 símbolos |
| 2 | `ValidateTrade` | `Core/ValidationEngine.mqh` | passo 1 do `AllowTradeEx` |
| 2a | Spread | `MaxSpreadPct` | 0.6 |
| 2b | Sessão | `EnableSessionFilter` | BTC/ETH `false`, GOLD `true` |
| 2c | Tendência | `EnableTrendFilter` | `true` |
| 2d | Volatilidade/ATR% | `MinHealthyAtrPct`/`MaxHealthyAtrPct` | 0.005 / 2.0 |
| 2e | ADX | `MinimumADX` | 18.0 (medido 40–45, passa) |
| 2f | MTF | `EnableMTFConfirmation` | BTC/ETH `false`, GOLD `true` |
| 2g | Notícias | `EnableNewsFilter`, `+/-30 min` | `true` |
| 2h | Cotação velha | `MaxSymbolTickAgeSec` | 900 |
| 3 | Score de mercado | `MinMarketScore` | **60** BTC/ETH, **65** GOLD |
| 4 | `BlockZeroAIScore` | | `true` |
| 5 | Filtro/Autoridade da IA | `EnableAIFilter`, `AIHasSignalAuthority`, `MinAIConfidence 35`, `AIAuthorityMinScore` | `true`, 45 BTC/ETH, 75 GOLD |
| 6 | Claim da vela + tempo mínimo | `MinSecondsBetweenTradesPerSymbol` | 60 BTC/ETH, 300 GOLD |
| 7 | `ExecuteTrade` → risco | `RiskPercent 0.5`, cap 3.00 USD | inalterado |
| 8 | Portão de custo | `EnableCostGate`, `MaxCostPctOfTarget 20`, `EnableCostEVGate`, `MinCostEVUsd 0` | `true` |
| 9 | Portão de edge | `EnableEdgeGate` | **`false` (R26)** |
| 10 | Guardas de posição/SL | `SL_DENTRO_DO_SPREAD`, `POSITION GUARD` | inalteradas |
| 11 | `OrderCheck`/retry | `Enterprise/OrderRetry.mqh` | inalterado |

## 2. O que este inventário já diz

- As únicas duas peças desligadas são **9** e o ramo de recusa por classe dentro
  de **5**. Tudo o resto continua armado.
- Com a confiança da IA medida hoje (~37–40) e `AIAuthorityMinScore=45`, a IA
  **não** toma a decisão por autoridade; decide o técnico, sujeito a **3** e **8**.
- `MinMarketScore=60` com `BlockZeroAIScore=true` é, na prática, a guarda mais
  provável de barrar a seguir — o score composto terá de passar 60.

## 3. Próxima medição obrigatória (a mesma, agora com instrumento)

No primeiro `[SIGNAL] BUY/SELL`, ler em sequência:

```
[SCANNER] START -> [SIGNAL] -> (ValidateTrade) -> [AI]/[AUTHORITY] -> [COST] -> [RISK] -> [EXECUTION]
```

Se a cadeia parar antes de `[EXECUTION]`, o texto do `ScanBlock` nomeia o balde e
o `allowWhy` nomeia o motivo — é essa a linha que tem de ser lida, e não uma nova
hipótese. Não se afrouxa mais nada antes de a linha existir.
