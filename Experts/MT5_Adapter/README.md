# MT5_Adapter_EA

Adaptador MT5 ⇄ gateway externo. **Não é um sistema de trading**: não gera sinais, não decide nada e não promete lucro. É um canal.

| | |
|---|---|
| Ficheiro | `MQL5\Experts\MT5_Adapter\MT5_Adapter_EA.mq5` |
| Compilado | `MQL5\Experts\MT5_Adapter\MT5_Adapter_EA.ex5` |
| Versão | 1.00 |
| Compilação | 0 errors, 0 warnings (build 6380, X64) |
| Dependências | `<Trade\Trade.mqh>` apenas. Não inclui nada do `XAU_AI_PRO`. |
| Magic próprio | `AdapterMagic` (default 2026002) |

## 1. Duas direções, um único sentido de rede

O EA **só faz pedidos para fora** (`WebRequest`). Não abre socket de escuta, não lê ficheiros de comando de terceiros.

```text
EA  --POST /poll  (estado + assinatura)-->  gateway
EA  <--200 (lista de comandos assinados)---  gateway
EA  --POST /result (resultado + assinatura)-->  gateway
```

O ciclo corre no `OnTimer` a cada `PollSeconds`. `OnTick` está vazio de propósito: dois ciclos em paralelo duplicariam comandos.

## 2. Inputs

| Grupo | Input | Default | Para que serve |
|---|---|---|---|
| Gateway | `AdapterBaseUrl` | `http://127.0.0.1:8787` | Base. **Tem de estar na allowlist do terminal.** |
| Gateway | `PathPoll` / `PathResult` | `/poll` `/result` | Rotas |
| Gateway | `PollSeconds` | 5 | Intervalo (mínimo 2) |
| Gateway | `HttpTimeoutMs` | 4000 | Timeout |
| Auth | `AdapterKeyId` | `mt5-adapter-01` | Identificador da chave |
| Auth | `AdapterSecret` | `""` | **≥16 caracteres. Vazio ⇒ ponte inativa.** Nunca vai no corpo. |
| Auth | `MaxCommandsPerPoll` | 5 | Teto de comandos por ciclo |
| Identidade | `AdapterMagic` / `AdapterComment` / `DeviationPoints` | 2026002 / MT5ADP / 20 | Marca das ordens do adaptador |
| Leitura | `SendAccount` `SendPositions` `SendQuotes` `QuoteSymbols` `HistoryDaysMax` | true/true/true/""/7 | O que é publicado |
| **Negociação** | `AllowTrading` | **false** | Chave mestra |
| | `AllowMarketOrders` | **false** | buy/sell a mercado |
| | `RequireStopLoss` | **true** | recusa ordem sem SL |
| | `MaxLotPerOrder` | 0.10 | teto de lote |
| | `MaxOpenPositions` | 1 | posições simultâneas do adaptador |
| | `MaxTradesPerDay` | 5 | entradas/dia |
| | `MaxDailyLossUsd` | 3.0 | perda diária máxima (0 = sem limite) |
| | `MaxSpreadPoints` | 0 | spread máximo (0 = sem limite) |
| | `AllowCloseForeign` / `AllowModifyForeign` | false / false | mexer em posições de outros magics |
| Diagnóstico | `VerboseLog` / `LogThrottleSec` | true / 30 | journal |

## 3. Assinatura (o que o Python tem de reproduzir)

Sem HMAC: `sig = SHA256_hex(segredo + "|" + campos...)`, UTF-8, hex minúsculo.

| Pedido | String assinada |
|---|---|
| `EA → gateway` (poll) | `segredo\|ts\|nonce\|poll` |
| `EA → gateway` (result) | `segredo\|ts\|nonce\|result:<id>:<action>:<1 ou 0>` |
| `gateway → EA` (comando) | `segredo\|id\|action\|args\|exp` |

Notas:
- É SHA-256 com prefixo secreto, **não** é HMAC/RFC 2104. O MQL5 não expõe um primitivo HMAC verificável em produção; a construção é explícita e reproduzível.
- A concatenação é literal (pipe). `args` não deve conter `|`.

## 4. ObjetosJSON

Poll do EA (campos fixos + `state`):

```json
{"schema":"mt5adapter.poll.v1","key":"mt5-adapter-01","ts":"2026.12.08 15:44:01",
 "ts_epoch":1765223041,"nonce":"1765223041-123456","sig":"<hex>","state":{...}}
```

`state` publica `ts_epoch` (hora do **servidor**), conta, terminal, `positions[]`, `quotes[]` e `counters{trades_today, net_today}`. É com `ts_epoch` que o gateway calcula `exp` para os comandos.

Resposta do gateway:

```json
{"commands":[
  {"id":"c-001","action":"status","args":"","exp":1765223100,"sig":"<hex>"},
  {"id":"c-002","action":"quote","args":"symbol=BTCUSD","exp":1765223100,"sig":"<hex>"}
]}
```

Regras do EA: `id` e `action` obrigatórios; `sig` verificado **antes** de qualquer efeito; `id` já visto ⇒ `duplicado`; `exp>0` e no passado ⇒ `expirado`. Ids ficam gravados em `MQL5\Files\MT5_Adapter\seen_ids.txt` (sobrevive a reattach).

Resultado devolvido:

```json
{"schema":"mt5adapter.result.v1","key":"...","id":"c-001","action":"status","ok":true,
 "result":"state=RUNNING ...","ts":"...","ts_epoch":1765223043,"nonce":"...","sig":"<hex>"}
```

## 5. Ações

Leitura (sempre disponíveis, mesmo com `AllowTrading=false`):

| `action` | `args` | Devolve |
|---|---|---|
| `ping` | — | `pong` |
| `status` | — | linha `state=RUNNING version=… magic=… positions=… balance=… equity=… trading=…` |
| `account` | — | JSON da conta |
| `terminal` | — | JSON do terminal |
| `positions` | — | array JSON (com `own:true/false`) |
| `quotes` | — | array JSON das cotações configuradas |
| `quote` | `symbol=BTCUSD` | objeto JSON (bid/ask/spread_pts/point/digits/volume_min/volume_step/stops_level/trade_mode) |
| `symbols` | — | array com o Market Watch |
| `history` | `days=3` | resumo do magic (deals, wins, losses, net, best, worst) |

Negociação (exige `AllowTrading=true`; `buy`/`sell` exigem também `AllowMarketOrders=true`):

| `action` | `args` |
|---|---|
| `buy` / `sell` | `symbol=BTCUSD;vol=0.01;sl=46000;tp=47500;comment=...` |
| `close` | `ticket=2008998093` |
| `close_all` | `symbol=BTCUSD` (opcional) |
| `modify` | `ticket=...;sl=...;tp=...` |

Cada ordem passa, por esta ordem: `AllowTrading` → permissões do terminal/programa/conta → símbolo negociável → normalização de lote contra `SYMBOL_VOLUME_MIN/STEP/MAX` e `MaxLotPerOrder` → `MaxOpenPositions` → `MaxTradesPerDay` → `MaxDailyLossUsd` → `MaxSpreadPoints` → `RequireStopLoss` → `SYMBOL_TRADE_STOPS_LEVEL` → `CTrade` (magic, deviation, filling).

## 6. Como ligar (checklist)

1. Compilar (já está) e anexar o EA a um gráfico.
2. **Ferramentas → Opções → Expert Advisors → Permitir WebRequest para os URLs listados** e adicionar `http://127.0.0.1:8787`. Sem isto o `WebRequest` devolve `-1` e o journal diz o erro exato.
3. Definir `AdapterSecret` (≥16 caracteres) e `AdapterKeyId`.
4. Deixar `AllowTrading=false` até o `ping`/`status`/`quote` responderem.
5. Só depois, e de propósito, ligar `AllowTrading=true` e `AllowMarketOrders=true`.

## 7. Gateway de referência (Python 3, sem dependências)

Guardar como `gateway_mt5_adapter.py` **fora** de `MQL5\Files`. É referência: não foi executado nesta sessão.

```python
import hashlib, json, time
from http.server import BaseHTTPRequestHandler, HTTPServer

SECRET = b"troque-este-segredo-por-32-bytes"
KEY_ID = "mt5-adapter-01"
OUTBOX = [{"id": "boot-1", "action": "status", "args": "", "exp": 0}]

def sig(*parts):
    raw = b"|".join([SECRET] + [p.encode() for p in parts])
    return hashlib.sha256(raw).hexdigest()

class H(BaseHTTPRequestHandler):
    def do_POST(self):
        body = self.rfile.read(int(self.headers.get("Content-Length", 0)))
        try:
            doc = json.loads(body or b"{}")
        except Exception:
            self.send_response(400); self.end_headers(); return

        if self.path == "/poll":
            want = sig(doc.get("ts", ""), doc.get("nonce", ""), "poll")
            if want != doc.get("sig"):
                self.send_response(401); self.end_headers(); return
            st = doc.get("state", {})
            print("poll", st.get("ts"), "pos", len(st.get("positions", [])),
                  "eq", st.get("account", {}).get("equity"))
            cmds = []
            while OUTBOX:
                c = OUTBOX.pop(0)
                c["sig"] = sig(c["id"], c["action"], c["args"], str(c["exp"]))
                cmds.append(c)
            payload = json.dumps({"commands": cmds}).encode()
            self.send_response(200)
            self.send_header("Content-Type", "application/json")
            self.send_header("Content-Length", str(len(payload)))
            self.end_headers(); self.wfile.write(payload); return

        if self.path == "/result":
            ok = doc.get("ok")
            want = sig(doc.get("ts", ""), doc.get("nonce", ""),
                       "result:%s:%s:%s" % (doc.get("id"), doc.get("action"), "1" if ok else "0"))
            if want != doc.get("sig"):
                self.send_response(401); self.end_headers(); return
            print("result", doc.get("id"), doc.get("action"), ok, "->", doc.get("result"))
            self.send_response(200)
            self.send_header("Content-Type", "application/json")
            self.send_header("Content-Length", "11")
            self.end_headers(); self.wfile.write(b'{"ok":true}'); return

        self.send_response(404); self.end_headers()

    def log_message(self, *a):
        pass

if __name__ == "__main__":
    HTTPServer(("127.0.0.1", 8787), H).serve_forever()
```

Para enfileirar um comando em runtime basta `OUTBOX.append({"id": str(uuid4()), "action": "quote", "args": "symbol=BTCUSD", "exp": 0})`.

### 7.1 Versão operacional (`gateway_mt5_adapter.py`)

O bloco acima é o mínimo didático. A implementação que corre no terminal é `gateway_mt5_adapter.py`, na mesma pasta, e acrescenta:

| Camada | O que faz |
|---|---|
| Segredo | Lido de ficheiro (`--secret-file`) ou de `MT5_ADAPTER_SECRET`. **Nunca** em argumentos de linha de comando nem no código. |
| Comparação | `hmac.compare_digest` sobre o hex em minúsculas — tempo constante, sem short-circuit. |
| Anti-replay | Watermark de `ts_epoch` (tolerância 30 s) + cache de nonce com TTL 900 s, **separado por rota** (o `/poll` e o `/result` podem sair no mesmo milissegundo com o mesmo nonce). |
| Expiração | O `exp` é calculado **em epoch do servidor** (`ts_epoch` do último poll), não no relógio local. O EA compara com `TimeCurrent()`, que está no fuso do broker. |
| Idempotência | `/result` repetido com o mesmo `id` (retry do EA) responde 200 sem reprocessar. |
| Rede | `ThreadingHTTPServer` em `127.0.0.1`; pedidos de clientes não-locais recebem 403. |
| Log | `--log <ficheiro>` em modo append, além do stdout. |

Arranque operacional:

```text
python gateway_mt5_adapter.py --secret-file "<...>\MQL5\Files\MT5_Adapter\secret.key" --log "<...>\MQL5\Files\Temp\gateway.log"
```

O segredo do lado do EA lê-se do mesmo `MQL5\Files\MT5_Adapter\secret.key` quando o input `AdapterSecret` está vazio — assim o segredo **não** fica no `.chr` do gráfico. `AdapterSecret` preenchido continua a ter prioridade, mas o EA avisa no journal que está a expor o segredo no perfil.

Auto-teste (não envia ordens, não imprime o segredo): `MQL5\Files\Temp\adapter_selftest.py` verifica 401 para assinatura inválida, 409 para mensagem antiga e para nonce repetido, e 200 para um poll válido.

## 8. Limites e riscos (honestos)

- **HTTP local sem TLS.** Em `127.0.0.1` o risco é o mesmo utilizador da máquina. Para sair da máquina, usar HTTPS e um proxy.
- **Segredo em texto simples** no ficheiro `MQL5\Files\MT5_Adapter\secret.key` (ou nos inputs do EA, se `AdapterSecret` estiver preenchido, e nesse caso fica no `.chr` do gráfico). Não versionar nenhum dos dois.
- **SHA-256 com prefixo secreto, não HMAC.** Para um segredo de 32 bytes e uma mensagem de formato fixo é adequado, mas não tem a prova formal do HMAC.
- **Latência = `PollSeconds`.** Não serve para arbitragem.
- **`WebRequest` não existe no Strategy Tester**: o adaptador fica inerte em backtest.
- **`AllowTrading=true` é dinheiro real.** Todos os limites acima são locais ao adaptador; não substituem o bom senso nem o SL do broker.
- Nenhum teste de execução real foi feito nesta sessão (não há gateway a correr). O primeiro passo seguro é `ping` → `status` → `quote` com `AllowTrading=false`, em conta demo.
