# DELTA - jornal, diarios e travas - 30/11/2026

Sessao de medicao. Agente DELTA. Nada foi alterado no EA, nos inputs, no
binario nem em ordens. LOCK.md estava LIVRE (ultimo dono ALFA, 27/11 05:45).

## 1. O que foi lido

- Jornal do terminal e jornal do especialista, 09:00-09:44 local.
- Jornal do servico `XAI_RefreshPredictions`.
- `FORWARD/FORWARD.md`, `FORWARD/ultima_medicao.log`,
  `FORWARD/ultimas_metricas_g11.log`, `FORWARD/DECLARADO.json`.
- `_SYNC/pulso.jsonl` (ultimas linhas), `_SYNC/ALERTA_FROTA.md`,
  `_SYNC/status.json`.
- `RELATORIOS/20261122.md` (ultimo diario automatico existente - a serie
  automatica para em 22/11).
- `Tools/pulso-forward.ps1` (fonte, para saber exactamente o que `frota_on` mede).

## 2. Estado medido do terminal

| Item | Medido |
|---|---|
| Terminal | MT5 build 6361, x64, MetaQuotes-Demo |
| Conta | 113568614, demo, hedging, USD |
| Balance / Equity | 13260.35 / 13260.35 |
| Posicoes / Ordens | 0 / 0 |
| `experts_trade_allowed` | **true** |
| `experts_dll_allowed` / `mcp_trade_allowed` | true / true |
| EA em graficos | XAU_AI_PRO **v1.2.247** |
| Graficos com EA | EURUSD M5, XAUUSD M5, GBPUSD M5, NZDUSD H1, USDCAD M5 (USDCHF H1 ainda sem EA) |

O EA escreve `[PERM] ... PODE NEGOCIAR nesta instancia` e
`[START] XAU_AI_PRO v1.2.247` em todas as instancias.

## 3. Trava principal: RESOLVIDA (gateway de IA)

Estava em baixo e o EA caia para os ficheiros locais. Medido agora:

```
TCP 127.0.0.1:9027  0.0.0.0:0  LISTENING  13192
PID 13192 = .venv\Scripts\python.exe -m uvicorn backend.fastapi_gateway:app --host 127.0.0.1 --port 9027
```

- `GET /api/ai/predict?symbol=XAUUSD&timeframe=M5` com o token do EA: **HTTP 200**.
- Inferencia **fria 10 959 ms**; **quente 165 ms**.
- `[REFRESC] ciclo | escritos=2 iguais=0 falhas=0` as 09:36:34
  (antes: `falhas=2`, `transporte 1001`).
- `[AI] GATEWAY | GBPUSD | M5 | 1078 bytes | disponivel=true` (09:37:47)
- `[AI] GATEWAY | NZDUSD | H1 | 1080 bytes | disponivel=true` (09:38:11)

Conclusao: a cadeia IA (EA -> 9027 -> modelo) esta a funcionar.

### 3.1 Risco que sobra no gateway (nao e trava hoje, e amanha)

`AIRequestTimeoutMs = 15000` e a inferencia fria leva **10 959 ms**. Sobram
~4 s. As 09:35:46 o EA registou exactamente isso:

```
[AI] GATEWAY RECUPERADO | XAUUSD | M5 | falhas=114 | cego=269s | resposta=141B | sem intervencao
[AI] INDISPONIVEL | XAUUSD | MOTIVO=tempo_limite_do_servidor
```

A primeira chamada depois de o gateway subir paga o carregamento do modelo
(37 MB de pkl). Com dois simbolos em serie o segundo estoura o limite.
Opcoes: subir `AIRequestTimeoutMs` para 30000, ou pre-aquecer o modelo no
arranque do gateway. **Nao foi alterado nada** - e input do EA e exige
reanexar.

## 4. Trava real e aberta: MD5 divergente

| | Declarado (`DECLARADO.json`) | Em disco / em execucao |
|---|---|---|
| Versao | v1.2.214 | **v1.2.247** |
| MD5 | 844081BF2D51D6A4072B150C3DDC6EBD | **7CFE503EDEEBBB0CB68BF46F72356803** |
| Bytes | 1 066 188 | **1 145 734** |

`Tools/pulso-forward.ps1` as 09:38:40:

```
{"t":"2026-11-30 09:38:40","md5_ok":false,"md5":"7CFE503EDEEBBB0CB68BF46F72356803",
 "bytes":1145734,"gov_ok":true,"frota_on":4,"frota_off":0,"sinais":0,"trades":0,
 "dados_resumo":"09:32:15","dados_master":"09:37:41","disco_livre_mb":7710,
 "alerta_frota":true,"frota_esperada":13}
```

Pela regra D-139/D-141 os 30 dias voltam a zero enquanto o binario em disco
nao for o declarado. **Nao forcei `declarar-forward.ps1 -Forcar` (D-168).**
Re-declarar para v1.2.247 e um acto de governanca (o `DECLARADO.json` foi
declarado por ALFA) e move a contagem - decisao do DONO/ALFA, nao minha.

## 5. Trava da frota: 4 de 13

`frota_on` conta `Files\Data\permission_state_*.csv` com menos de 30 min.
O `ALERTA_FROTA.md` das 09:27 dizia `0 de 13` e estava **desactualizado**:
foi gerado 3 minutos ANTES de o terminal recarregar os EAs as 09:30. A
remedicao as 09:38:40 da `4 de 13`, e a frota continua a subir (GBPUSD
09:37:17, NZDUSD, USDCAD, USDCHF). Ficheiros frescos confirmados:
XAUUSD 12:37:33Z, NZDUSD 12:37:40Z, EURUSD 12:38:15Z, GBPUSD 12:38:17Z.

`frota_esperada = 13` vem de `DECLARADO.json` (`frota_ligada_no_declarado: 13`),
com a lista AUDUSD, EURUSD, GBPUSD, NZDUSD, USDBRL, USDCAD, USDCHF, USDCNH,
USDCZK, USDJPY, USDSEK, USDSGD, XAUUSD.

## 6. Porque nao ha trades (nao e trava)

`sinais=0`, `trades=0`. Nao e bloqueio: e ausencia de sinal.

- XAUUSD: sinal tecnico **NEUTRO** - `RSI[1]=46.32`, e a regra pede BUY com
  `RSI<45.0` a subir. `[SCANNER] RESUMO | visitas=26 | sinais=0 | bloqueios=26 | NoSignal=26`.
- IA em XAUUSD: **NEUTRAL**, `prob_buy 0.2584 / prob_sell 0.3707 / prob_neutral 0.3709`,
  `confidence 37.1`, modelo `MULTI_METALS · XAUUSD 5M`. O modelo devolve
  neutro - coerente com o que ja estava medido em `CONVERSA_20261022_MODELOS_SEM_EDGE_MEDIDO.md`.
- EURUSD chegou a ser barrado por `[VALIDATION] BLOCK | VOLATILITY/REGIME | Regime=TREND_DOWN`.
  Filtro a funcionar como desenhado, nao defeito.

## 7. Outros pontos medidos

- `[MCP] desligado | token com 0 caracteres, minimo 8` - `MCPServerToken` vazio.
  Nao impede negociar; e o servidor MCP do EA que nao sobe.
- `[CHECKLIST] 16/17 passed | falhas: AI(critico)` - medido no arranque, com o
  gateway ainda em baixo. Deve passar no proximo arranque com o gateway no ar.
- `[DATABASE] DESATIVADA | build sem sqlite3` - caminho previsto, nao e erro.
- `[EVENT] DROP | lock perdido antes da escrita | FORWARD_TEST_START | EURUSD | total_dropped=1`
  - uma escrita perdida no arranque, quando varias instancias arrancam ao mesmo tempo.
- Duas copias do EA continuam a existir (P1.3634). Os graficos correm a canonica.

## 8. Perguntas para o DONO

1. Re-declarar o forward para **v1.2.247** (MD5 7CFE503E...), aceitando que a
   contagem dos 30 dias recomeca, ou voltar o binario para o v1.2.214 declarado?
2. Abrir os restantes graficos da frota ate 13/13 e confirmar o bit de
   negociacao em cada um (F7 > Comum)? A frota esta a subir mas ainda em 4/13.
3. Subir `AIRequestTimeoutMs` de 15000 para 30000, para a primeira chamada
   fria (10 959 ms) nao ser descartada?
