# BASELINE FORWARD - 26/11/2026 19:52 - ALFA

Documento de arranque para o forward test na conta demo. Tudo aqui foi MEDIDO
no terminal as 19:50-19:52 de 26/11/2026 (hora local, UTC-3; servidor = local +5h).
Nada foi alterado para produzir este retrato.

## 1. Identidade do binario em execucao

| Item | Valor medido |
|---|---|
| `XAU_AI_PRO.ex5` | 1 145 734 bytes | mtime 2026-11-26 05:38:24 |
| SHA256 do `.ex5` | `73703578179519FEA06CD3D43FB9D29F75EDF1807D3976071AAE341BF23D466B` |
| `XAU_AI_PRO.mq5` | 124 990 bytes | mtime 2026-11-26 05:33:04 |
| `#property version` (mq5:36) | `1.447` |
| `EA_VERSION_STRING` (Enterprise/VersionManager.mqh) | `1.2.247` |
| `EV_VERSION_STRING` (Monitoring/EventEmitter.mqh) | `1.2.247` |
| Runtime | `[VERSION] v1.2.247 | build 2026.11.27` |
| Binario mais novo que o fonte | SIM (05:38 > 05:33) - sem recompilar |

## 2. Conta e estado de partida

| Item | Valor medido |
|---|---|
| Conta | demo `113568614` - MetaQuotes Ltd. / MetaQuotes-Demo - hedging |
| Saldo / equity | 12 968.70 USD / 12 968.70 USD - margem livre 12 968.70 |
| Posicoes / ordens | 0 / 0 |
| Historico 25/11 00:00 -> agora | 0 ordens, 0 deals - baseline limpo |
| Graficos | EURUSD M5 `108460432369808`, GOLD M5 `108462819360849`, XAUUSD M5 `110947606573402` |
| EA nos 3 graficos | `XAU_AI_PRO.ex5` com os mesmos inputs |
| Pipeline | master = XAUUSD (`[PIPELINE] STANDBY` nos outros) |
| `[PERM]` | MQL=1 TERMINAL=1 ACCOUNT=1 EXPERT=1 CONNECTED=1 veredicto=0 -> PODE NEGOCIAR (3/3) |
| `[CHECKLIST]` | EURUSD 17/17 READY=SIM - XAUUSD 17/17 READY=SIM - GOLD 16/17 (Execution critico) |
| IA | `[REFRESC]` 3/3 simbolos, porta 9027, token presente, 2594-3047 ms no pior ciclo |
| Terminal | build 6328, ligacao synchronized, ping 221606 us |
| Ultima milha | `trade_check EURUSD buy 0.01` -> retcode 0 Done, margem 10.97 |

## 3. Marca de corte do log forward (D-051)

`MQL5\Files\Data\forward_test_events.csv`

| Item | Valor medido |
|---|---|
| Bytes no corte | **19 246 378** |
| Linhas (LF) no corte | **82 653** |
| Colunas | Time, Event, Symbol, TF, Ticket, Severity, Module, Message, Value, Status |
| Ultimo evento antes do corte | `2026.11.27 00:22:56 FORWARD_TEST_START XAUUSD PERIOD_M5 ... EA inicializado 1.2.247 mode=live chart=XAUUSD` |
| Hora desse evento | 00:22:56 servidor = **19:22:56 local** |

Regra de leitura do forward: contar SO os eventos com Time > `2026.11.27 00:22:56`
(offset de bytes > 19 246 378). Um novo `FORWARD_TEST_START` por grafico marca
o reinicio da instancia, nao o inicio de uma operacao.

## 4. Universo de simbolos

`Symbols` em vigor = `BTCUSD,ETHUSD,GOLD,Nvidia` - so 2 sobrevivem em cada grafico:

| Simbolo | Existe? | Serve a estrategia? |
|---|---|---|
| XAUUSD | SIM - metal, CFD leverage, contrato 100, min 0.01, tick 0.01 | SIM - mas fechado desde 21:29:59 servidor (16:29 local) |
| GOLD | SIM - accao `Barrick Gold Corporation` (XNYS, exchange stocks) | NAO - min lote 1.0, spread 755.00 vs limite 256.50 |
| EURUSD | SIM - forex, contrato 100000, min 0.01 | SIM - mas mercado muito calmo hoje |
| BTCUSD / ETHUSD / Nvidia | NAO - `Symbol not found` | NAO - poluem o funil |

Custo medido desta lista: `[SCANNER] RESUMO | visitas=749 ... Stale=374` - metade
das visitas do scanner sao o GOLD parado ha mais de 900 s.

## 5. Portoes em vigor (valores medidos, nao supostos)

| Portao | Parametro | Medicao de hoje |
|---|---|---|
| ADX | `MinimumADX=18.0` | EURUSD 15.35 -> 22.30 entre 19:33 e 19:48 (cruzou o limite as ~19:42) |
| Volatilidade | ATR% entre 0.05% e 2.0% (`IsHealthyVolatility`) | EURUSD ATR% = **0.01%** -> BLOCK VOLATILITY/REGIME |
| Contramao | `ScenarioCounterTrendMaxADX=22.0` | `TREND BUY ... contramao vetada | tendencia formada | ADX=22.3 >= 22.0` |
| Spread | `MaxSpreadPct=0.6` | EURUSD `Spread=19.00 | Max=658.21` - passa |
| Cotacao velha | `MaxSymbolTickAgeSec=900` | XAUUSD idade 10108 s, GOLD 91103 s |
| Circuit breaker | spread | GOLD 755.00 vs 256.50 a cada 60 s |
| Risco por trade | `RiskPerTradeUsd=1.0` teto `MaxRiskPerTradeUsd=1.1` | `[RISCO EM VIGOR] regra=ABSOLUTO 1.00 USD (0.008% do saldo)` |
| Travao diario | `MaxDailyLossPercent=100.0` | `[SAFETY] DailyLoss=12968.70 | DailyDD=100.00%` -> **sem travao** |
| Meta diaria | `DailyProfitTargetBalancePct=0.8` | `de 103.75 USD` (0.8% de 12 968.70) |

## 6. Jornal 19:26 -> 19:50 (97 registos)

- EURUSD: o ADX subiu e passou o portao (18.1 as 19:30, 19.05 as 19:43, 21.18 e
  22.30 as 19:48). O bloqueio MUDOU de sitio - deixou de ser ADX e passou a ser
  VOLATILITY/REGIME (ATR% 0.01% contra minimo 0.05%) e, quando o ADX passa de
  22.0, `TREND BUY ... contramao vetada`.
- Funil acumulado: `AllowTrade=315 | VAL_TREND=53 VAL_OUTRO=262` e
  `visitas=749 | sinais=315 | trades=0`.
- GOLD: `SPREAD EXPLOSION 755.00 vs 256.50` a cada 60 s, sem uma unica pausa,
  das 19:15 as 19:50.
- XAUUSD: mudo desde 19:18:27 (`COTACAO VELHA idade=10108s`). Sondas de ticks
  nas janelas servidor `21:30-21:40` e `00:20-01:00` devolvem VAZIO; EURUSD na
  mesma janela devolve ticks. O metal esta fechado.
- IA: 3/3 simbolos, `disponivel=true`, entre 391 ms e 3047 ms por ciclo.
- Sem erro de gateway, sem rejeicao, sem `Abnormal termination`, sem
  `[EVENT] DROP` desde o reinicio das 19:22:56.

## 7. O que falta decidir antes de ligar o forward

1. `MaxDailyLossPercent=100.0` - o travao diario vale 12 968.70 USD, ou seja
   nao trava. Um forward sem travao diario invalida a medicao do DD.
2. `Symbols=BTCUSD,ETHUSD,GOLD,Nvidia` - 3 inexistentes e 1 que nunca pode
   operar. Limpar para os simbolos reais reduz o funil a metade do ruido.
3. GOLD no grafico `108462819360849` - 60 s de log por minuto sem possibilidade
   de operar (spread e lote minimo). Retirar ou aceitar o ruido.
4. `ScenarioCounterTrendMaxADX=22.0` e o minimo de volatilidade 0.05% ficam como
   estao? Sao os dois portoes que hoje decidem tudo no EURUSD.

Nenhuma destas quatro e alteravel por mim sem ordem expressa: sao inputs de
risco / composicao de frota.

---

## ACTUALIZACAO 26/11/2026 20:33 (pos-aplicacao das 4 decisoes)
- Template aplicado em XAUUSD e EURUSD: 358 inputs, base XAI_PRE_FT_20261126_*.tpl + 2 alteracoes (brake 0.08, Symbols=XAUUSD).
- .ex5 NAO recompilado neste ciclo -> binario continua o mesmo.
- | XAU_AI_PRO.ex5 | 1145734 bytes | mtime 2026-11-26 05:38:24 |
- | SHA256 | 73703578179519FEA06CD3D43FB9D29F75EDF1807D3976071AAE341BF23D466B |
- | forward_test_events.csv | bytes=19249588 LF=82668 mtime=2026-11-26 20:25:30 | ultima linha: 2026.11.27 01:25:29,FORWARD_TEST_START,XAUUSD,PERIOD_M5,0,INFO,FT,Forward test iniciado,forward test ativo,ONLINE |
- ATENCAO: o corte anterior (19 246 378 B / 82 653 LF) esta OBSOLETO. Contar forward so depois deste corte novo.
- ERRO A NAO REPETIR: chart_add_expert/template com inputs omitidos repoe defaults; template tambem corta MQL_TRADE_ALLOWED.