#!/usr/bin/env python3
"""Gateway do MT5_Adapter_EA - versao operacional.

Nao e um sistema de trading. Recebe o estado publicado pelo EA e devolve
comandos assinados. Nao decide nada, nao guarda posicoes, nao sabe operar.

Garantias que este ficheiro tenta dar:
  * segredo nunca no codigo nem em argumentos de linha de comando;
  * comparacao de assinatura em tempo constante (hmac.compare_digest);
  * anti-replay por watermark de ts_epoch + cache de nonce;
  * comandos com expiracao para nao serem executados horas depois;
  * escuta apenas em 127.0.0.1 e recusa clientes nao locais;
  * thread por pedido, para um pedido lento nao bloquear o /poll seguinte.

O que NAO faz e nao promete: TLS, autenticacao de processo, persistencia
de comandos, lucro.

Arranque:
    python gateway_mt5_adapter.py --secret-file "C:\\...\\MQL5\\Files\\MT5_Adapter\\secret.key"
    python gateway_mt5_adapter.py            # usa a variavel MT5_ADAPTER_SECRET

Comandos pelo stdin, uma linha cada:
    status
    quote symbol=BTCUSD
    positions
    quit
"""

import argparse
import hashlib
import hmac
import json
import os
import sys
import threading
import time
import uuid
from collections import deque
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

HOST = "127.0.0.1"
PORT = 8787

# Uma mensagem mais velha que isto (em relacao ao maior ts_epoch ja visto)
# e tratada como replay. Nao usa o relogio local: o EA publica TimeCurrent(),
# que e o horario do servidor do broker e pode estar horas fora do local.
WATERMARK_SLACK_SEC = 30
NONCE_TTL_SEC = 900
COMMAND_TTL_SEC = 120

SECRET = b""
KEY_ID = "mt5-adapter-01"
LOG_PATH = None

_state_lock = threading.Lock()
_outbox_lock = threading.Lock()
_nonce_lock = threading.Lock()

OUTBOX = []
_last_ts_epoch = 0
_last_state = {"ts": None, "ts_epoch": None, "equity": None, "positions": None}
_nonces = {}
_nonce_order = deque()
_processed_results = {}


# ---------------------------------------------------------------- utilidades
def sig(*parts):
    """sha256_hex(segredo|p1|p2|...) em UTF-8, hex minusculo. Igual ao MQL5."""
    raw = b"|".join([SECRET] + [p.encode("utf-8") for p in parts])
    return hashlib.sha256(raw).hexdigest()


def sig_ok(expected, received):
    if not isinstance(received, str):
        return False
    return hmac.compare_digest(expected, received.strip().lower())


def log(msg):
    line = time.strftime("[%H:%M:%S] ") + msg
    print(line, flush=True)
    if LOG_PATH:
        try:
            with open(LOG_PATH, "a", encoding="utf-8") as fh:
                fh.write(time.strftime("%Y-%m-%d %H:%M:%S ") + msg + "\n")
        except OSError:
            pass


def check_freshness(ts_epoch, nonce, scope):
    """True se a mensagem nao e replay. Atualiza watermark e cache de nonce.

    O cache e separado por rota: um /poll e o /result seguinte podem ser
    gerados no mesmo milissegundo e partilhar o nonce sem serem replay.
    """
    global _last_ts_epoch

    try:
        ts_epoch = int(ts_epoch)
    except (TypeError, ValueError):
        return False, "ts_epoch invalido"

    with _nonce_lock:
        now = time.time()

        while _nonce_order and (now - _nonce_order[0][1]) > NONCE_TTL_SEC:
            old, _ = _nonce_order.popleft()
            _nonces.pop(old, None)

        key = "%s:%s" % (scope, str(nonce or ""))
        if key in _nonces:
            return False, "nonce repetido"

        if ts_epoch < (_last_ts_epoch - WATERMARK_SLACK_SEC):
            return False, "mensagem mais antiga que o watermark (replay)"

        if ts_epoch > _last_ts_epoch:
            _last_ts_epoch = ts_epoch

        _nonces[key] = now
        _nonce_order.append((key, now))

    return True, ""


def enqueue(action, args="", ttl=COMMAND_TTL_SEC):
    """Enfileira um comando. O exp so e calculado na entrega, em epoch do
    servidor (o EA compara com TimeCurrent(), nao com o relogio local)."""
    with _outbox_lock:
        OUTBOX.append({
            "id": str(uuid.uuid4()),
            "action": action,
            "args": args,
            "queued": time.time(),
            "ttl": int(ttl),
        })
    log("[out] enfileirado %s %s (ttl=%ss)" % (action, args, ttl))


# ---------------------------------------------------------------- HTTP
class Handler(BaseHTTPRequestHandler):
    server_version = "MT5AdapterGateway/2.0"
    protocol_version = "HTTP/1.1"

    def _reply(self, code, payload=None):
        body = b"" if payload is None else payload
        self.send_response(code)
        if payload is not None:
            self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        if body:
            self.wfile.write(body)

    def _local_only(self):
        peer = self.client_address[0] if self.client_address else ""
        if peer not in ("127.0.0.1", "::1"):
            log("[warn] cliente recusado | %s" % peer)
            self._reply(403)
            return False
        return True

    def do_GET(self):
        if not self._local_only():
            return
        if self.path == "/health":
            with _state_lock:
                snapshot = dict(_last_state)
            self._reply(200, json.dumps({
                "ok": True,
                "key_id": KEY_ID,
                "last_poll": snapshot["ts"],
                "watermark": _last_ts_epoch,
            }).encode())
            return
        self._reply(404)

    def do_POST(self):
        if not self._local_only():
            return

        try:
            length = int(self.headers.get("Content-Length", "0"))
        except ValueError:
            self._reply(400)
            return

        raw = self.rfile.read(length) if length > 0 else b""

        try:
            doc = json.loads(raw or b"{}")
        except Exception as exc:
            log("[warn] JSON invalido em %s: %s" % (self.path, exc))
            self._reply(400)
            return

        if self.path == "/poll":
            self._handle_poll(doc)
        elif self.path == "/result":
            self._handle_result(doc)
        else:
            self._reply(404)

    def _handle_poll(self, doc):
        if not sig_ok(sig(doc.get("ts", ""), doc.get("nonce", ""), "poll"), doc.get("sig")):
            log("[warn] assinatura invalida no /poll")
            self._reply(401)
            return

        fresh, why = check_freshness(doc.get("ts_epoch"), doc.get("nonce"), "poll")
        if not fresh:
            log("[warn] /poll recusado: %s" % why)
            self._reply(409)
            return

        state = doc.get("state", {}) or {}
        account = state.get("account", {}) or {}
        positions = state.get("positions", []) or []

        with _state_lock:
            _last_state["ts"] = state.get("ts")
            _last_state["ts_epoch"] = state.get("ts_epoch")
            _last_state["equity"] = account.get("equity")
            _last_state["positions"] = len(positions)

        log("[poll] ts=%s equity=%s positions=%d quotes=%d"
            % (state.get("ts"), account.get("equity"), len(positions),
               len(state.get("quotes", []) or []) or 0))

        now = time.time()

        # ts_epoch do EA vem de TimeCurrent() (horario do servidor). O exp dos
        # comandos tem de estar no mesmo relogio, senao o EA recusa por expiracao.
        try:
            server_now = int(state.get("ts_epoch") or _last_ts_epoch or 0)
        except (TypeError, ValueError):
            server_now = int(_last_ts_epoch or 0)

        commands = []
        with _outbox_lock:
            pending = OUTBOX[:]
            del OUTBOX[:]

        for cmd in pending:
            age = now - cmd.get("queued", now)
            if age > cmd.get("ttl", COMMAND_TTL_SEC):
                log("[out] descartado por expiracao %s %s" % (cmd["action"], cmd["id"]))
                continue
            remaining = max(30, int(cmd.get("ttl", COMMAND_TTL_SEC) - age))
            exp = server_now + remaining
            commands.append({
                "id": cmd["id"],
                "action": cmd["action"],
                "args": cmd["args"],
                "exp": exp,
                "sig": sig(cmd["id"], cmd["action"], cmd["args"], str(exp)),
            })

        self._reply(200, json.dumps({"commands": commands}).encode())

    def _handle_result(self, doc):
        ok = bool(doc.get("ok"))
        want = sig(doc.get("ts", ""), doc.get("nonce", ""),
                   "result:%s:%s:%s" % (doc.get("id"), doc.get("action"),
                                        "1" if ok else "0"))
        if not sig_ok(want, doc.get("sig")):
            log("[warn] assinatura invalida no /result")
            self._reply(401)
            return
        # Retry legitimo do EA: se o id ja foi processado, e o mesmo resultado
        # outra vez, nao e ataque. Confirma-se e responde-se 200.
        rid = str(doc.get("id") or "")
        if rid:
            with _state_lock:
                if rid in _processed_results:
                    log("[result] %s repetido (retry do EA) - confirmado sem reprocessar" % rid)
                    self._reply(200, b'{"ok":true}')
                    return

        fresh, why = check_freshness(doc.get("ts_epoch"), doc.get("nonce"), "result")
        if not fresh:
            log("[warn] /result recusado: %s" % why)
            self._reply(409)
            return

        if rid:
            with _state_lock:
                now = time.time()
                _processed_results[rid] = now
                for old_id in [k for k, v in _processed_results.items()
                               if (now - v) > COMMAND_TTL_SEC * 30]:
                    _processed_results.pop(old_id, None)

        log("[result] %s %s ok=%s -> %s"
            % (doc.get("id"), doc.get("action"), ok, doc.get("result")))
        self._reply(200, b'{"ok":true}')

    def log_message(self, *args):
        pass


# ---------------------------------------------------------------- segredo
def read_secret_file(path):
    with open(path, "rb") as fh:
        raw = fh.read(1024)
    cleaned = bytes(b for b in raw if b not in (13, 10, 32, 9, 0))
    return cleaned


def load_secret(args):
    if args.secret_file:
        return read_secret_file(args.secret_file)
    return os.environ.get("MT5_ADAPTER_SECRET", "").encode("utf-8")


# ---------------------------------------------------------------- stdin
def stdin_loop():
    for line in sys.stdin:
        line = line.strip()
        if not line:
            continue
        if line in ("quit", "exit"):
            log("[out] a sair por pedido no stdin")
            os._exit(0)
        parts = line.split(" ", 1)
        enqueue(parts[0], parts[1] if len(parts) > 1 else "")


def main():
    global SECRET, KEY_ID, LOG_PATH

    ap = argparse.ArgumentParser()
    ap.add_argument("--secret-file", help="ficheiro com o segredo (tem prioridade sobre o ambiente)")
    ap.add_argument("--key-id", default="mt5-adapter-01")
    ap.add_argument("--port", type=int, default=PORT)
    ap.add_argument("--log", help="ficheiro de log (append)")
    ap.add_argument("--no-stdin", action="store_true", help="nao ler comandos do stdin")
    args = ap.parse_args()

    SECRET = load_secret(args)
    KEY_ID = args.key_id
    LOG_PATH = args.log

    if len(SECRET) < 16:
        sys.stderr.write("Segredo ausente ou com menos de 16 caracteres.\n")
        raise SystemExit(2)

    if len(SECRET) < 32:
        log("[warn] segredo com %d caracteres; recomendado >=32" % len(SECRET))

    log("[out] gateway em http://%s:%d | key_id=%s | segredo=%d bytes"
        % (HOST, args.port, KEY_ID, len(SECRET)))

    if not args.no_stdin:
        log("[out] comandos pelo stdin: status | quote symbol=BTCUSD | positions | quit")
        threading.Thread(target=stdin_loop, daemon=True).start()

    enqueue("status")

    try:
        ThreadingHTTPServer((HOST, args.port), Handler).serve_forever()
    except KeyboardInterrupt:
        log("[out] interrompido pelo utilizador")


if __name__ == "__main__":
    main()
