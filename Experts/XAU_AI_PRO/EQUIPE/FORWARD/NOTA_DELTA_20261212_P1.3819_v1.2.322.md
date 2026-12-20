# NOTA DELTA — 2026-12-12 — P1.3819 — v1.2.322

**Assunto:** violação de acesso que derrubou o EA no arranque do build v1.2.321;
`XAI_USE_SQLITE_DLL` desligada; identidade sobe para 1.2.322 / 1.522.

**Substitui:** `NOTA_DELTA_20261212_P1.3817_P1.3818_v1.2.321.md` (mantida para
registo, mas o build que ela descreve **não é utilizável**).

---

## 1. O que o dono reportou

```
2026.12.12 06:11:19.349  XAU_AI_PRO (BTCUSD,M15)
Access violation at 0x0000000000000000 write to 0x0000000000000000
```

## 2. O que foi medido (journal do expert e do terminal)

| Instância | START | Última linha útil | Violação |
|---|---|---|---|
| ETHUSD,M15 | 06:11:08.113 | 06:11:08.226 `[DATABASE] DatabaseManager initialized` | 06:11:11.353 |
| BTCUSD,M15 | 06:11:17.589 | 06:11:17.670 `[DATABASE] DatabaseManager initialized` | 06:11:19.349 |

Journal do terminal, para cada gráfico:

```
initializing of XAU_AI_PRO (ETHUSD,M15) failed with code -1
expert XAU_AI_PRO (ETHUSD,M15) removed
initializing of XAU_AI_PRO (BTCUSD,M15) failed with code -1
expert XAU_AI_PRO (BTCUSD,M15) removed
```

As duas instâncias foram removidas dos gráficos. **O forward ficou parado.**

`[START] XAU_AI_PRO v1.2.321` e `[PERM] ... MQL_TRADE_ALLOWED=1 ... PODE NEGOCIAR
nesta instancia` saíram corretamente nas duas — a identidade nova estava certa.

## 3. Prova de onde morreu

A pasta `MQL5\Experts\XAU_AI_PRO\Enterprise\Data`, criada no P1.3817, está
**vazia**: `xau_ai_pro.db` nunca nasceu. O SQLite cria o ficheiro na própria
chamada de `sqlite3_open`, portanto o processo morre **dentro do `sqlite3_open`**,
antes de qualquer `CREATE TABLE`.

A última linha de cada arranque é a do `DatabaseManager` — o caminho que o
P1.3817 passou a compilar.

## 4. Causa

As assinaturas do `#import "sqlite3.dll"` não correspondem à ABI x64:

| Declarado no `.mqh` | ABI real do SQLite |
|---|---|
| `int sqlite3_open(string filename, int &db)` | `int sqlite3_open(const char *filename, sqlite3 **ppDb)` — segundo parâmetro é ponteiro de **8 bytes**, não `int` de 4 |
| `int sqlite3_exec(int db, string sql, int callback, int param, string &errmsg)` | `int sqlite3_exec(sqlite3*, const char*, callback, void*, char **errmsg)` — `errmsg` é `char**` |
| `string sqlite3_errmsg(int db)` | `const char *sqlite3_errmsg(sqlite3*)` — devolve ponteiro, não `string` |

O primeiro argumento devolve um ponteiro de 8 bytes num slot de 4 → escrita fora
do alvo durante a chamada, que é exactamente o sintoma
`write to 0x0000000000000000`.

O P1.58 exigia, para ligar a macro, que a DLL **pudesse carregar**
(`experts_dll_allowed=true`, medido). Cumpria-se essa pré-condição, mas **não se
validaram as assinaturas** — a DLL carrega bem e corrompe a pilha ao primeiro
uso. É a diferença entre "carrega" e "funciona".

## 5. Correção aplicada

`Enterprise/DatabaseManager.mqh`: `#define XAI_USE_SQLITE_DLL` volta a estar
**comentada**. Repõe exactamente o comportamento do P1.58:

- o `#import` não é resolvido (o binário não tem qualquer referência a
  `sqlite3.dll`);
- o ramo `#ifndef` compila os quatro stubs;
- `Connect()` publica 1 linha por sessão a dizer que a base está ausente **por
  decisão de compilação**, com o valor de `EnableDatabase` lido e o caminho que
  seria usado.

O MCP do P1.3818 (token em `Files\XAU_AI_PRO\secrets.d\mcp_token.txt`) **não é
afectado** e continua activo.

Bloco `P1.3819` escrito no ficheiro com o que falta para religar o sqlite:
`m_db` a `long`, `errmsg` a `uchar[]`, `sqlite3_errmsg` a `long` lido para
buffer, e **teste em isolamento** antes de qualquer forward.

## 6. Identidade — as seis fontes

| # | Ficheiro | Antes | Agora |
|---|---|---|---|
| 1 | `XAU_AI_PRO.mq5` cabeçalho (linha 3) | `v1.2.321` | `v1.2.322` |
| 2 | `XAU_AI_PRO.mq5` `#property version` | `"1.521"` | `"1.522"` |
| 3 | `XAU_AI_PRO.mqproj` `"version"` | `1.521` | `1.522` |
| 4 | `XAU_AI_PRO.mqproj` `"description"` | `v1.2.321` | `v1.2.322` |
| 5 | `Enterprise/VersionManager.mqh` `EA_VERSION_STRING` | `1.2.321` | `1.2.322` |
| 6 | `Monitoring/EventEmitter.mqh` `EV_VERSION_STRING` | `1.2.321` | `1.2.322` |

Entrada nova de changelog `v1.2.322 (12/12/2026) - P1.3819` no `VersionManager`.

## 7. Validação

```
Result: 0 errors, 0 warnings, ... cpu='X64 Regular'
```

| Campo | Valor |
|---|---|
| `.ex5` bytes | **1 324 160** |
| `.ex5` MD5 | **B6F5ECB574EFF04BB7B40F03AEE57D7C** |
| mtime | 2026-12-12 06:19:14 |

Build anterior (v1.2.321, o que crashava): 1 327 012 B, MD5
`B9F803B83B859E782CB7B0644A1F0552`. O delta de -2 852 B é coerente com a
remoção das thunks de importação.

## 8. O que falta do lado do dono

Os dois gráficos M15 (`BTCUSD` chart_id `120909139546997`, `ETHUSD` chart_id
`120925193295304`, perfil `XAI_FWD_BTC_ETH_M15`) estão **sem EA**. Para retomar o
forward:

1. Reanexar `XAU_AI_PRO.ex5` (v1.2.322) em cada um dos dois gráficos M15.
2. F7 → Comum → **Permitir negociação algorítmica** em cada gráfico.
3. Confirmar no journal `[START] XAU_AI_PRO v1.2.322` e
   `[PERM] ... PODE NEGOCIAR nesta instancia`.

**Não reanexei por conta própria** porque um `chart_add_expert` sem a lista de
inputs afinados repõe os defaults compilados — e isso mudaria parâmetros de
risco do forward sem autorização.

## 9. Observações que continuam por decidir (não alteradas)

- `Files\XAU_AI_PRO\ai_floor.txt` = 30.0 sobrepõe `AIAuthorityMinScore=70`.
- `MinAIConfidence` divergente entre gráficos (30 no BTCUSD, 35 no ETHUSD).
- `CopilotHubToken` em claro no `.chr`.
- input `DatabasePath` é código morto (o `DatabaseManager` usa caminho próprio).
- `MT5_Adapter_EA` já foi removido do `BTCUSD,M5`.
