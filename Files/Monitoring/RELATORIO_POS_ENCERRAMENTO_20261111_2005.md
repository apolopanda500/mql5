# Pos-encerramento do Forward 2 — medicao independente

**Escrito:** 2026-11-11 20:05 local (01:05 servidor) · **Autor:** DELTA/assistente
**Natureza:** so leitura + escrita em `Files\Monitoring`. Nenhum `.mq5`/`.mqh`/`.ex5`,
preset, `.chr`, `.tpl`, `DECLARADO.json` ou input de risco tocado. Nada commitado, nada publicado.

---

## 1. A previsao falsificavel de 19:47 cumpriu-se ao segundo

A hipotese registada era: *"as 20:00 local (01:00 servidor) o primeiro tick cria a vela
das 01:00, o progresso avanca, o HEALTH volta a OK e o `[PIPELINE] INICIO` reaparece"*.

Medido no expert journal:

```
20:00:00.526  [ATR] HANDLE RECICLADO | XAUUSD | numero=10 | esperado=ATR|XAUUSD|16385|14
20:00:00.755  [TRADE PIPELINE] INICIANDO | XAUUSD PERIOD_H1
20:00:00.755  [PIPELINE] INICIO | Symbols=1
20:00:00.759  [PIPELINE] PROCESSANDO | Index=0 | Symbol=XAUUSD
20:00:00.881  [SIGNAL] NEUTRO | XAUUSD | tendencia=BAIXA | EMA50=4048.32 EMA200=4049.36
              RSI[1]=20.73 RSI[2]=21.06 | pede: BUY RSI<45.0 e a subir
20:00:02.895  [SCANNER] BLOCK | NoSignal | XAUUSD
20:00:02.895  [PIPELINE] FINALIZADO
20:00:25.322  [TRADE BLOCK] COTACAO VOLTOU (timer) | idade=1s | limite=900s
```

**Veredicto: a hipotese estava certa.** O pipeline nao estava morto — estava a esperar
vela. A guarda do `HealthMonitor.mqh:387` (`HealthSymbolSessionOpen()` fail-open) foi
a causa do alarme entre 19:02 e 19:43; o mecanismo de progresso estava correcto.

---

## 2. Achado novo e bloqueante: a IA esta em baixo desde as 19:19

Isto nao tem nada a ver com o encerramento, mas e o que impede qualquer forward futuro.

| Medicao | Resultado |
|---|---|
| `Files\Data\prediction_XAUUSD.json` | ultima escrita **19:19** |
| `Files\Temp\xai_gateway_9027.out.log` | ultima linha = `200 OK` em **19:19** |
| `netstat` para 9027 | **ninguem escuta** — o MT5 (PID 14508) esta em `SYN_SENT` |
| EA, `[AI] GATEWAY` 19:59:58 | `HTTP 1001` (ligacao nao concluida) `corpo=0B` |
| `XAI_RefreshPredictions` 19:55/19:58/20:01 | `transporte 1001 | porta=9027` — 3 ciclos, 3 falhas |
| `http://127.0.0.1:9011/api/ai/predict` | **HTTP 404** |
| `http://127.0.0.1:9011/api/watchdog` | **HTTP 200** (566 B, heartbeat vivo) |
| `http://127.0.0.1:9027/` | sem resposta |

**Ha dois servicos diferentes e so um esta vivo:**

- `mt5-gateway.exe` PID 15448, build `xau-ai-pro-1.2.181-universal-20261107`,
  uptime 35 776 s (arrancou ~10:09 local), porto **9011** → serve `/`, `/api/health`,
  `/api/watchdog`. **E o bridge/MCP, nao tem rota de predicao.**
- `backend.fastapi_gateway:app` (uvicorn) → **o preditor**. Escutava no **9027** e morreu as 19:19.

**Causa do falhanco do autostart, medida em `Files\XAU_AI_PRO\gateway_autostart.log`:**

```
INFO:     Started server process [15484]
INFO:     Application startup complete.
ERROR:    [Errno 10048] error while attempting to bind on address ('127.0.0.1', 9011):
          normalmente e permitida apenas uma utilizacao de cada endereco de soquete
INFO:     Application shutdown complete.
```

O autostart do preditor tenta ligar-se a **9011**, que o `mt5-gateway.exe` ja ocupa,
e morre com `10048` a cada tentativa. Nao e falta de codigo: e **porto errado no arranque**.
O `.env` (`Files\XAU_AI_PRO\.env`) diz `XAU_GATEWAY_PORT=9027`, e o EA le 9027 — mas o
autostart nao usa essa chave, usa 9011.

**Consequencia para o EA:** `AllowTradeWithoutAI=false` + `MinAIConfidence=60.0` +
`AIUnavailableConfidenceCap=40.0` ⇒ com a IA em baixo o teto de confianca desce a 40,
abaixo dos 60 exigidos. **Nenhum trade pode sair enquanto o preditor estiver morto.**
O `[RESUMO]` das 19:58:58 a dizer `IA(XAUUSD)=BUY 47.5% (ha 0s)` esta a ler cache —
47,5 tambem nao passaria os 60.

**Reposicao (nao executada, precisa de ordem):**

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File `
  MQL5\Files\Temp\xai_sobe_gateway.ps1 -Porta 9027
```

Esse lancador (`xai_sobe_gateway.ps1`) poem `XAU_ENABLE_REAL_ORDERS`,
`XAU_ENABLE_DEMO_ORDERS`, `XAU_ENABLE_MT5_EXECUTION`, `XAU_ENABLE_TRADE_COMMANDS`,
`XAU_ENABLE_EMERGENCY_RESUME` e `XAU_MCP_TRADING` a `0` antes de arrancar — sobe o
preditor em **modo leitura**, nao liga execucao de ordens. E reversivel e nao toca em
nenhum parametro de risco. **Nao a executei porque o Forward 2 esta encerrado e repor a
IA nao foi pedido.**

---

## 3. A divida do SL em 0.00 esta FECHADA — a causa nao era o ATR

Era a duvida em aberto: `RequireStopLoss=true` mas a ordem 11353977782 saiu sem SL,
com `[ATR] IDENTIDADE ERRADA` no mesmo segundo.

**Causa real, por leitura do codigo:**

```mql5
// Core\ExecutionEngine.mqh (construcao do pedido)
req.sl      = 0.0;   // entrada sem stop: SL e armado depois, no lucro

// linha 826
if(EnableStoplessEntry)
  {
   slPontos = 0.0;
   ...
   Print("EXECUTION: SEM STOP NA ENTRADA | ", symbol, ...);
  }

// linha 866 (BUY)
if(slPontos > 0.0)
   req.sl = NormalizeDouble(req.price - (slPontos * point), digits);

// linha 981 — a guarda que devia travar
if(RequireStopLoss && req.sl <= 0.0 && !EnableStoplessEntry)
  { ... return false; }
```

Com `EnableStoplessEntry=true`, `slPontos` vai a zero, o `if(slPontos > 0.0)` nunca
escreve o SL e a guarda da linha 981 **nao dispara por desenho**, porque exige
`!EnableStoplessEntry`. `RequireStopLoss=true` nunca foi veto nesse modo. O preset
desse dia tinha `EnableStoplessEntry=true`.

**Prova de tempo que elimina o ATR como causa:**

```
15:13:07.849  [STATE] -> POSITION_OPEN
15:13:07.850  [TRADE] OPEN | XAUUSD | LOT=0.01
15:13:07.851  [ATR] IDENTIDADE ERRADA | doHandle=4053.760000 | daSerie=13.828547
```

O erro de ATR saiu **1 ms DEPOIS** da ordem: nao pode ter produzido a ausencia de SL
numa ordem ja enviada. Corromperia a ARMADURA (a distancia a que a posicao sem stop
passa a proteger-se), nao o SL de entrada. O lote `0.01` tambem e coerente com entrada
sem stop: sem distancia de stop nao ha dimensionamento por risco.

**Estado actual do risco:** `EnableStoplessEntry=false` no `Presets\XAU_AI_PRO.PRO.set`
**e** nos inputs vivos do grafico. Com a entrada classica, `slPontos = StopLossPoints = 300`
e o SL e sempre escrito. O caminho que produziu o `sl=0.00` esta fechado nas duas pontas.

**O defeito do ATR continua a existir, mas agora e apanhado:** o `[ATR] HANDLE RECICLADO`
das 20:00:00.526 traz `acao=entrada descartada sem IndicatorRelease` — e a correccao
v1.2.207 (P1.3602, `Indicators\HandleRegistry.mqh`, tolerancia 25 %→3 %) a fazer o seu
trabalho: detectou o numero de handle reciclado e **descartou a entrada** em vez de
negociar com um ATR alheio. O sintoma aparece; a causa (alguem continua a devolver handles
ao pool no nascimento da vela) ainda esta la. Candidato a P2 do proximo build.

---

## 4. Porque o forward nao ia dar 30 trades mesmo com IA viva

```
20:01:02.041  [SCANNER] RESUMO | visitas=19 | sinais=0 | trades=0 | bloqueios=19
              | NoSignal=19 | ADX(sem/ok)=0/6 | SIG(sem/neutro)=0/19
```

19 visitas, 19 bloqueios, **todos `NoSignal`** — nenhum chegou a ser bloqueado pela IA.
O motivo e o preco, nao o portao: RSI 20,73 a **descer** (21,06 → 20,73) pede SELL pela
tendencia mas a regra exige BUY com RSI<45 **e a subir**. E o risco que ficou escrito na
chave `definicao_modelos_aprovados`: com um simbolo so e uma regra de pullback, os 30
trades de uma janela de 31 dias sao improvaveis.

---

## 5. O que continua por fazer no terminal (as ferramentas existem nesta sessao)

Ao contrario do relatado antes, **esta sessao tem `metatrader5__*`** (pre-flight OK,
build 6314, conta 113568614 demo, 12 663,52 / 12 663,52, 0 posicoes / 0 ordens).
As tres accoes que faltavam podem ser executadas aqui com uma palavra do DONO:

| Accao | Ferramenta | Efeito |
|---|---|---|
| fechar o grafico XAUUSD | `chart_close chart_id=97158819091686` | tira o EA do grafico |
| parar o servico | `service_stop service_id=2` | para o refresco de previsoes |
| fechar o terminal | nao ha ferramenta MCP para isto | so o DONO, ou `taskkill` com autorizacao |

Estado medido agora: servico `service_id=2` `enabled=true` `started=true`
`algo_trading_allowed=true`; grafico unico `XAUUSD,H1` com `XAU_AI_PRO` carregado;
heartbeat `state=RUNNING` `heartbeat_age_sec=3,5` `write_count=158`.

---

## 6. Resumo em uma linha

O encerramento esta registado e o pipeline provou-se vivo as 20:00:00; a IA esta em baixo
desde as 19:19 por porto errado no autostart (`9011` ocupado por `mt5-gateway.exe` →
`10048`), o que sozinho impede qualquer trade; o SL em 0.00 era `EnableStoplessEntry`,
nao o ATR, e esse caminho esta fechado; o forward nao daria 30 trades por `NoSignal`,
nao por portao de IA.
