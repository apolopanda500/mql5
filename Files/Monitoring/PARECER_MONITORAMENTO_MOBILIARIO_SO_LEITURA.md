# PARECER TÉCNICO — Monitoramento Móvel 100% Somente-Leitura

> **Status:** PROPOSTA PARA AVALIAÇÃO — nothing executado, nada implantado.
> **Elegibilidade de execução:** após o encerramento da janela congelada (16/12/2026 19:00 servidor).
> **Escopo:** consulta de telemetria por celular (Android/PC) sem expor escrita, ordens ou alteração de risco.
> **Regra de ouro:** o EA continua a ser a única fonte de verdade; o gateway apenas **lê** o que o EA já publica.

Escrito em 17/11/2026. Todo número abaixo foi medido neste terminal nesta data;
onde não houve medição, está dito explicitamente.

---

## 1. Por que este parecer existe

O pacote de controle remoto recusado hoje (`CLOSE_ALL_POSITIONS`, `SET_RISK`,
túnel Cloudflare com POST de ordem) foi bloqueado por três fatos medidos:

1. **Janela congelada** (D-139/D-141/D-186, `DECLARADO.json`): `.ex5`
   `844081BF2D51D6A4072B150C3DDC6EBD`, inputs `inputs_sha256 CF3ECFCB…`,
   `RiskPercent 0.5` — integrar um `RemoteCommandReceiver` no `OnTimer()`
   exigiria recompilar e zeraria os 30 dias.
2. **Postura read-only do gateway**: `/api/capabilities` respondeu
   `read_only=true`, `withdrawals_enabled=false`, `real_orders_enabled=false`,
   `live_execution_enabled=false`.
3. **`SECURITY.md` recém-gravado**: comunicação restrita a `127.0.0.1`, sem
   movimentação externa de fundos.

Este parecer responde à pergunta legítima que sobra: *"então como acompanho o
robô pelo celular sem quebrar nada?"*. A resposta é: **lendo, não escrevendo**.

---

## 2. O que já existe hoje (medido) — nenhuma alteração necessária

O EA **já escreve** dois ficheiros de telemetria em locais distintos:

| Ficheiro | Quem escreve (`Code`) | Caminho | Cadência | Conteúdo medido |
|---|---|---|---|---|
| `system_status.json` | `Monitoring/SystemStatus.mqh:250` → `SystemStatusUpdate()`, chamada em `XAU_AI_PRO.mq5:2755` (`OnTick`) | `<terminal>\MQL5\Files\Data\system_status.json` (sem `FILE_COMMON`) | 15 s por instância | 8 blocos: `health`, `trading`, `risk`, `learning`, `ai`, `news`, `python`, `database` |
| `XAU_AI_PRO_heartbeat.json` | `Integration/EAHeartbeat.mqh:23` → `EAHeartbeatWrite()` | `%APPDATA%\MetaQuotes\Terminal\Common\Files\` (`FILE_COMMON`, fora da pasta do terminal) | 1 s, `write_count` monotónico | `ea-heartbeat.v1`: `login=113568614`, `symbol=XAUUSD`, `autotrading`, `terminal_trade_allowed`, `trade_gate_code`, `positions`, `write_count` |

Leitura real de hoje (`system_status.json`, `generated_at 2026.11.18 02:15:56`):
`health.state=HEALTHY`, `trade_gate_ok=true`, `trade_gate_code=0`,
`trading.symbol=USDBRL`, `balance=13038.61`, `equity=13045.82`,
`risk.status=OPEN`, `ai.signal=SELL`, `ai.confidence=34.00`,
`database.dataset_bytes=8300994`.

Rotas do gateway que **já respondem e são GET** (medidas às 16:46 de 17/11):

| Rota | Resposta medida |
|---|---|
| `GET /api/health` | `ok=true`, `gateway_build=xau-ai-pro-1.2.191-universal-20261113` |
| `GET /api/status` | conta `113568614` / `MetaQuotes-Demo`, `balance=13 038,61`, posições com `magic=2026001` |
| `GET /api/watchdog` | `state=alive`, `heartbeat_age_sec=1.1`, `ttl_sec=120`, payload `ea-heartbeat.v1` |
| `GET /api/metrics` | `pedidos=10 046`, `respondidos=10 044`, `cache_hits=6 834`, `duracao_ms_max=12 014,1` |
| `GET /api/ai/predict?symbol=XAUUSD&timeframe=H1` | `available=true`, `signal=BUY`, `confidence=47,0`, `edge=0,2497` |

**Conclusão:** o App já poderia mostrar saúde, posições, risco, IA e watchdog
usando apenas rotas GET existentes. Não é preciso escrever uma linha de MQL5 nem
recompilar o `.ex5`.

---

## 3. Arquitetura proposta (somente leitura)

```
Celular Android / PC
        |  HTTPS (TLS 1.3), Bearer XAU_GATEWAY_TOKEN
        v
Cloudflare Tunnel  ──►  allowlist SOMENTE GET:
                          /api/health
                          /api/status
                          /api/watchdog
                          /api/metrics
                          /api/ai/predict   (opcional, sem efeito de ordem)
        |
        v
Gateway FastAPI 127.0.0.1:9027   (read_only=true, real_orders_enabled=false)
        |
        +── lê  system_status.json        (Files\Data\)
        +── lê  XAU_AI_PRO_heartbeat.json  (Common\Files\)
        +── lê  journal/telemetria via watchdog.py
        |
        v
EA no MT5  ── continua a escrever, nunca a ler comando externo
```

### 3.1 Regras obrigatórias da implantação futura

1. **Allowlist explícita de métodos.** O túnel deve aceitar apenas `GET`.
   Qualquer `POST`/`PUT`/`PATCH`/`DELETE` é recusado na borda (HTTP 405/403)
   antes de chegar ao FastAPI. Isto é mais forte do que depender do
   `confirm=true` do pacote recusado.
2. **Nenhuma rota de comando no contrato.** `POST /api/mobile/command`,
   `CLOSE_ALL_POSITIONS`, `SET_RISK`, `POST /api/trade/*`, `POST /api/real/*`
   **não devem existir** na superfície exposta — nem desligadas por flag.
   Código morto com bandeira é仍然 código que pode ser reativado por engano.
3. **Token rotacionado e fora do repositório.** `XAU_GATEWAY_TOKEN` (64 chars)
   permanece apenas em `.env` local e no cofre do gateway; nunca em `.tpl`,
   `.set`, documentação ou imagem Docker versionada. O gateway já é
   *fail-closed*: sem `Bearer` → 401 (medido na Cycle 91 e mantido).
4. **Sem segundas instâncias do EA.** A migração para a nuvem (Oracle Always
   Free, se um dia acontecer) exige desligar o AutoTrading no PC local primeiro.
   Regra já escrita no `REINICIO_TERMINAL.md` e confirmada pelo DONO.
5. **Homologação em Demo por 48 h** antes de qualquer conversa sobre conta
   real — conforme `GATE_REAL.md` e o `SECURITY.md` recém-aprovado.

### 3.2 O que NÃO muda (prova de que é seguro)

| Item | Estado preservado |
|---|---|
| `.ex5` | `844081BF…`, 1 066 188 B — nenhuma recompilação |
| `inputs_sha256` | `CF3ECFCB…4738` — nenhum input alterado |
| Janela forward | 16/11 19:00 → 16/12 19:00 servidor — continua a medir o mesmo binário |
| Gateway | `real_orders_enabled=false`, `read_only=true` — inalterado |
| EA | não lê ficheiro de comando; `OnTimer()` continua com heartbeat e health |

---

## 4. Limitações honestas (para não vender mais do que o medido)

1. **`system_status.json` é o retrato de uma instância, não da conta.** O
   documento `ARVORE_COMPLETA_20261117.md` §4.1 mediu: 13 instâncias escrevem o
   mesmo ficheiro a cada 15 s, com erro 5004 e retry 3×; o conteúdo final é da
   **última instância que conseguiu escrever** (`symbol=USDBRL` na leitura de
   hoje), enquanto a conta tinha 2 posições EA abertas. Para "a conta inteira",
   usar `GET /api/status` e não esse ficheiro.
2. **O heartbeat mora fora da pasta do terminal.** Busca recursiva em
   `Terminal\D0E8209…` devolve 0 resultados; a pasta comum real é
   `%APPDATA%\MetaQuotes\Terminal\Common\Files\`. Quem procurar o heartbeat
   dentro da instalação conclui, erradamente, que o EA está mudo.
3. **Sentinela não é dado em falta.** `ai.model_version=""`,
   `ai.age_seconds=-1`, `learning.dir_buy_wr=-1.0`,
   `python.predictions_available=false` são valores de "sem amostra/sem
   previsão em ficheiro", não falha a corrigir (§4.2 do mesmo documento).
4. **Bit de negociação não sobrevive a restart do MT5** (P1.3595): nenhuma API
   o repõe, só a GUI F7 → Comum. O túnel de leitura *mostra* o estado
   (`ea_trade_allowed`, `terminal_trade_allowed`); nunca o reativa. Isto é uma
   virtude: o operador vê o alarme e age na GUI.

---

## 5. Recomendação final

| Item | Recomendação |
|---|---|
| Redigir este parecer agora | ✅ feito — documento em `Files\Monitoring\`, não versionado |
| Implantar túnel somente-leitura | ⏸ **após 16/12/2026**, com allowlist `GET` e token rotacionado |
| Controle remoto de ordens / risco | ❌ **fora de escopo permanente** nesta arquitetura |
| Recompilar o EA para suportar monitorização | ❌ desnecessário — o EA já publica tudo pelo par de ficheiros |

Este documento não autoriza nada. É apenas a descrição de uma opção segura,
medida e auditável, deixada pronta para decisão do DONO depois da janela.

---

© 2026 APOLOPANDA500 — parecer técnico interno, fora do controle de versão.
