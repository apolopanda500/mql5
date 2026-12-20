# NOTA 2026-12-07 — DECISAO DO DONO: OPERAR SO BTCUSD, GRAFICO H1

Registo da decisao tomada pelo dono nesta data, para que qualquer agente
seguinte nao volte a perguntar o mesmo.

## Decisao

1. O EA `XAU_AI_PRO` opera **apenas o simbolo BTCUSD**.
2. O unico grafico em producao e **BTCUSD H1** (`chart_id` 119226910577697,
   perfil `XAI_TMP_D226`). Nao abrir BTCUSD M5, nem ETHUSD, SOLUSD, XRPUSD
   ou qualquer outro cripto.
3. Sem mudanca de timeframe: mantem-se H1 como grafico anfitriao. O motor
   continua a decidir em `TrendTF=PERIOD_H1` e `EntryTF=PERIOD_M15`
   (inputs `V2_TrendTF=16385`, `V2_EntryTF=15`), independentemente do
   periodo do grafico.

## Como esta implementado (v1.2.270)

Duas camadas, nenhuma delas depende do grafico:

| Camada | Origem | Efeito |
|---|---|---|
| `EnableMultiSymbol=false` + `Symbols=BTCUSD` | inputs do EA | pipeline so visita 1 simbolo (`[SYMS] universo NAO aplicado`) |
| `TradeSymbolAllowlist="BTCUSD"` | `Core/Config.mqh` + guarda em `Core/ExecutionEngine.mqh` | recusa qualquer `ExecuteTrade` de outro simbolo, inclusive vindo do CopilotHub (BUY/SELL/AI_ENTRY) |

Bloqueio medido no arranque das 07:51:45 (v1.2.270):

```
[START] XAU_AI_PRO v1.2.270 | simbolo=BTCUSD | saldo=6.60 | equity=9.21
[PERM] BTCUSD | MQL_TRADE_ALLOWED=1 ... PODE NEGOCIAR nesta instancia
[SYMS] universo NAO aplicado (EnableMultiSymbol=false) | ativos=1
SYMBOL MANAGER | Single-symbol mode mapped: BTCUSD -> BTCUSD
```

## Porque H1 e nao M5

- H1 foi a escolha do dono (menos ruido de sinal, menos entradas por dia).
- O risco por entrada nao muda com o periodo do grafico: quem dimensiona e
  `StopLossPoints` + teto `MaxRiskPerTradeUsd`, e quem protege sem stop e o
  vigia (`StoplessEmergencyDistance`). Mudar para M5 so aumentaria a
  frequencia de avaliacao, nao a exposicao por trade.
- Nota de risco a manter visivel: o EA usa `EnableStoplessEntry=true`
  (entrada sem SL, protecao pelo vigia). A perda tolerada por trade e
  ~1.5R do vigia, com tecto em `MaxRiskPerTradeUsd=3.00`.

## Consequencias praticas

- SOLUSD e os restantes criptos do `Config\xai_universe.txt` ficam inertes;
  mesmo que alguem os adicione ao Market Watch, `ExecuteTrade` recusa.
- Se um dia o dono quiser outro simbolo, basta editar
  `TradeSymbolAllowlist` (lista separada por virgulas) e reiniciar o EA.
  Nao e preciso recompilar.

## Estado no momento do registo

- 0 posicoes, 0 ordens, 1 grafico (BTCUSD H1), terminal ligado, conta real
  XM Global (login 391773676).
- Nenhuma ordem real enviada, nenhum commit/push feito.
