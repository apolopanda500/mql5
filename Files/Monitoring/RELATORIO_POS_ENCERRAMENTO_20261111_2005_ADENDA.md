# Adenda ao relatorio de pos-encerramento — opcao (b) executada

**Escrito:** 2026-11-11 20:20 local (01:20 servidor) · complementa
`RELATORIO_POS_ENCERRAMENTO_20261111_2005.md`

---

## 1. O DONO ja fechou o forward pelas suas proprias maos, as 20:05:25

Medido no expert journal e no terminal, antes de qualquer accao minha:

```
20:05:25.617  [MCP] SHUTDOWN | ok=true | pedidos=1 | recusados=0
20:05:25.652  [STOP] XAUUSD | motivo=1 | equity=12663.52 | estado, resumo e relatorios gravados
20:05:38.954  [REFRESC] === refresco parado
```

Estado confirmado por ferramenta:

| Item | Medicao |
|---|---|
| graficos abertos | **0** (`list_open_charts` vazio) |
| servico `XAI_RefreshPredictions` | `service_id=2` `enabled=false` `started=false` |
| heartbeat | `payload.state="STOPPED"`, `timestamp 23:05:25`, `write_count=165` |

**O Forward 2 esta encerrado de facto, nao apenas no dossier.** As tres accoes que
faltavam (grafico, servico, EA) foram feitas as 20:05; o terminal em si continua aberto,
o que ja nao tem efeito sobre o forward.

---

## 2. Preditor de IA reposto no 9027 — em modo leitura

Executado a pedido do DONO (opcao b), com o lancador que ja existia em disco:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File `
  MQL5\Files\Temp\xai_sobe_gateway.ps1 -Porta 9027
```

O lancador poe `XAU_ENABLE_REAL_ORDERS`, `XAU_ENABLE_DEMO_ORDERS`,
`XAU_ENABLE_MT5_EXECUTION`, `XAU_ENABLE_TRADE_COMMANDS`, `XAU_ENABLE_EMERGENCY_RESUME`
e `XAU_MCP_TRADING` a `0` antes de arrancar. **Nao liga execucao de ordens.**

```
PID=21300  PORTA=9027  python.exe  (93 MB)
Uvicorn running on http://127.0.0.1:9027
```

Nota de honestidade sobre o lancador: ele reportou `RESULTADO=falhou` porque a sua
deteccao (`Get-NetTCPConnection -LocalPort 9027 -State Listen` em 45 s) nao viu o socket
a tempo; o uvicorn ja tinha impresso `running` e a prova abaixo mostra que serve. **O
`RESULTADO=falhou` do lancador e falso negativo, nao um falhanco** — fica registado para
ninguem o citar como prova de avaria.

### Prova de que serve, com o payload real

```
GET http://127.0.0.1:9027/api/ai/predict?symbol=XAUUSD&timeframe=H1  -> HTTP 200, 1083 B

{"ok":true,"available":true,
 "reason":"inferencia real do modelo de classe publicado",
 "symbol":"XAUUSD","timeframe":"H1",
 "signal":"BUY","confidence":50.2,
 "prob_buy":0.5019,"prob_sell":0.3027,"prob_neutral":0.1954,
 "price":3981.66,"atr":12.988926502114808,
 "edge":0.24973649733542164,"accuracy":0.583069830668755,
 "model":"MULTI_METALS - XAUUSD 1H","class_model":"MULTI_METALS",
 "feature_hash":"d3dff4e31e42a675","inference_ms":4468.05}
```

`GET /api/watchdog` no mesmo porto responde `200` e le o heartbeat do EA
(`state=stale` porque o EA esta parado — correcto, nao e avaria).

### O que isto NAO resolve

**`confidence=50.2` continua abaixo de `MinAIConfidence=60.0`.** Com a IA viva, o portao
de confianca ainda barra a entrada: `50.2 < 60.0`. Isto e o risco que ja estava escrito na
chave `definicao_modelos_aprovados` do `DECLARADO.json` (CONF medido 47,5 %, limiar 60).
Repor o preditor devolve **informacao**, nao devolve **trades**.

Segundo ponto, e o mais importante para o proximo arranque: esta instancia e **manual,
nao supervisionada e read-only**. Se o terminal reiniciar ou a maquina reiniciar, ela nao
volta sozinha — e o autostart que existe **continua a tentar o 9011**, ocupado pelo
`mt5-gateway.exe`, e a morrer com `10048`. **A correccao real (porta do autostart) fica
aberta e e P0 antes de qualquer Forward 3.**

Terceiro ponto, para nao se repetir a leitura errada de hoje: `prediction_XAUUSD.json`
continua com data de **19:19** e vai continuar, porque quem escreve esse ficheiro e o
servico `XAI_RefreshPredictions`, que o DONO parou as 20:05:38. **O gateway responde a
pedido; nao escreve ficheiros.** Um ficheiro parado nao e prova de gateway parado.

---

## 3. Preservacao de prova

Antes de arrancar o preditor (o lancador trunca o log com o mesmo nome), os logs de
diagnostico de hoje foram copiados para:

```
Files\Backup\gw9027_20261111_2005\xai_gateway_9027.out.log   (10 610 990 B, ultima linha 200 OK as 19:19)
Files\Backup\gw9027_20261111_2005\xai_gateway_9027.err.log   (sklearn InconsistentVersionWarning 1.9.0 vs 1.9.1)
```

O aviso de versao do sklearn (modelos gravados com 1.9.0, lidos com 1.9.1) ja existia antes
e nao impediu inferencia: a prova acima veio do mesmo ambiente.

---

## 4. Resumo da opcao (b)

| Pergunta | Resposta medida |
|---|---|
| A IA voltou? | **Sim** — 9027, PID 21300, `HTTP 200`, `inference_ms=4468` |
| Abre ordens? | **Nao** — todos os `XAU_ENABLE_*_ORDERS=0`, lancador read-only |
| Ja autoriza trades? | **Nao** — `confidence=50.2` < `MinAIConfidence=60.0` |
| Sobrevive a reinicio? | **Nao** — instancia manual; o autostart continua errado (9011) |
| Tocou risco/preset/.chr/.tpl/DECLARADO? | **Nao** — nada disso foi aberto para escrita |
