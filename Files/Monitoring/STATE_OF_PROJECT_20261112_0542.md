# STATE OF PROJECT — 12/11/2026 05:42 (local, UTC-3)

Snapshot de fecho de sessao. Todas as grandezas abaixo foram **medidas agora**
(nao herdadas de folhas anteriores). Onde um numero antigo divergiu, a folha
antiga foi corrigida na seccao 7.

- Agente: MetaTrader Assistant, no papel de **DELTA** do XAU_AI_PRO.
- Terminal: build 6314, x64, data path
  `C:\Users\Micro\AppData\Roaming\MetaQuotes\Terminal\D0E8209F77C8CF37AD8BF550E51FF075`.
- Compilador MQL5: build 6314, target x64.
- Hora do servidor (trade server): 2026-11-12T08:42:45Z.

---

## 1. Conta e operacao

| Campo | Valor medido |
|---|---|
| Servidor / broker | MetaQuotes-Demo / MetaQuotes Ltd. |
| Login | 113568614 (demo, hedging, read_only=false) |
| Balance | **12.718,09 USD** |
| Equity | 12.712,21 USD |
| Margem usada / livre | 1.114,69 / 11.597,52 USD |
| Profit flutuante da conta | -5,88 USD |
| Swaps / comissoes | 0,00 / 0,00 |
| Ligacao | synchronized, ping 228.790 us, retransmit 0,01% |
| Permissoes | experts_dll_allowed=true, experts_trade_allowed=true, mcp_trade_allowed=true |

Posicao aberta no momento do snapshot (1):

| Ticket | Simbolo | Lado | Volume | Abertura | SL | TP | P/L | Magic | Comment |
|---|---|---|---|---|---|---|---|---|---|
| 11363110118 | GBPUSD | sell | 0,84 | 1,32701 | 1,33001 | 1,32689 | -6,72 | 2026001 | XAU_AI_PRO |

Leitura: o EA **esta a operar** (magic 2026001, reason=Expert). O Forward deixou
de ser "0 trades".

---

## 2. Meta diaria de lucro (alterada nesta sessao por autorizacao do dono)

Fonte: `Experts\XAU_AI_PRO\Core\Config.mqh` linhas 1763-1789 e
`DailyTargetEffectiveUsd()` em 1840-1857. Continua a ser o que foi gravado
as 23:46:31 (a edicao posterior nao tocou nesta macro).

```
input bool   EnableDailyProfitTarget        = true;
input double DailyProfitTargetUsd           = 100.0;   // meta minima
input double DailyProfitTargetBalancePct    = 0.80;    // piso por % do saldo
input double DailyProfitTargetMaxUsd        = 200.0;   // teto absoluto
input double DailyProfitSlowPercent         = 100.0;
input bool   DailyProfitStopTrading         = true;
input bool   DailyProfitProtectPositions    = true;
```

Formula efectiva:

```
meta = DailyProfitTargetUsd
se EnableDailyTargetBalancePct e pct > 0 -> meta = max(meta, saldo * pct / 100)
se MaxUsd > 0 e meta > MaxUsd           -> meta = MaxUsd
```

Com o saldo de hoje (12.718,09):

```
0,80% do saldo = 101,74 USD
max(100,00 ; 101,74) = 101,74
min(101,74 ; 200,00) = 101,74 USD   <- meta efectiva do dia
```

Antes desta sessao a meta era `min(max(20 ; 10% do saldo) ; 40) = 40,00 USD`
(o **teto** mandava), ou seja 0,31% da banca — menos que um stop. Agora a meta
escala com a banca (0,80%) e o teto de 200 USD e apenas anti-absurdo.

**O teto NAO e limite de risco.** O risco por trade segue em 0,50% do saldo
= **63,59 USD** com o saldo actual. Esta distincao esta escrita em comentario
no proprio `Config.mqh`.

---

## 3. Build actual e declaracao (alinhados)

| Artefacto | Bytes | MD5 | mtime local |
|---|---|---|---|
| `Experts\XAU_AI_PRO\XAU_AI_PRO.ex5` | **1.044.040** | `29CD00478C2AD82F6C5BD71B24C14539` | 2026-11-11 23:52:04 |
| `Experts\XAU_AI_PRO\XAU_AI_PRO.mq5` | 113.313 | — | 2026-11-11 22:06:40 |
| `Experts\XAU_AI_PRO\Core\Config.mqh` | 94.841 | `4B8C06DDF3E256BD80A2A891FC4FA7E8` | 2026-11-11 23:46:31 |
| `Experts\XAU_AI_PRO\EQUIPE\FORWARD\DECLARADO.json` | 16.307 | `9E46F69EEE05384C751BF9425C9D0751` | 2026-11-11 23:53:31 |

`DECLARADO.json` declarado agora:

```
versao                  v1.2.207
md5                     29CD00478C2AD82F6C5BD71B24C14539   (= ex5 em disco)
ex5_bytes               1044040                            (= ex5 em disco)
ex5_mtime               11/11/2026 23:52:04
declarado_por           CMD
declarado_em            11/11/2026 23:53
frota_ligada_no_declaro 15
frota_cotacao_morta     3
```

Conclusao: **a declaracao esta alinhada** com o binario em disco. Nao precisa
ser refeita. Qualquer folha que ainda cite `74110D1B` / 1.025.548 B / v1.2.205,
ou `65552960...` / 1.043.630 B / v1.2.206, esta desactualizada.

Compilacao registada nesta sessao: `XAU_AI_PRO.mq5` -> **0 errors, 0 warnings**
(71.220 ms, cpu X64 Regular), com o aviso informativo de que a propriedade
`tester_indicator "KCI_Directional_Matrix"` e adicionada implicitamente por
uso em `iCustom`.

---

## 4. Frota e perfis de graficos

15 graficos abertos, todos com `XAU_AI_PRO` anexado, `AutoTrade=true`,
`AIGatewayUrl=http://127.0.0.1:9027/api/ai/predict` e a meta nova
(100 / 0,8% / 200). Simbolos: XAUUSD, USDBRL, EURUSD, USDCOP, USDCLP, USDJPY,
USDSEK, USDCZK, USDCHF, USDCAD, AUDUSD, USDCNH, GBPUSD, USDSGD, NZDUSD (H1).

| Perfil | .chr | Soma bytes | mtime max |
|---|---|---|---|
| `XAU_AI_PRO_FWD_15CH_ALFA` (activo) | 15 | 433.896 | 2026-11-11 23:49:48 |
| `FWD1_15CH_20261111` | 15 | 214.891 | 2026-11-11 22:46:57 |
| `FWD3_15CH_20261112` | 15 | 214.891 | 2026-11-11 22:46:57 |

`FWD1` **nao** esta vazio: tem 15 `.chr` byte-a-byte do mesmo tamanho que
`FWD3`. A leitura "0 .chr" das 22:11 estava errada/desactualizada.
`FWD3_15CH_20261112` esta pronto a arrancar (15 `.chr`, mesmos simbolos).

---

## 5. Limpeza de disco desta sessao

Disco no fecho: **3,77 GB livres** de 222,6 GB (o terminal reporta
`disk_free_mb=3863`). Nota: as 23:48 havia 7,67 GB livres — **3,9 GB foram
consumidos por outro processo nas ~6 h seguintes**, fora do meu controlo e sem
relacao com a limpeza abaixo (que so libertou espaco).

Removido (apenas regeneravel):

| Alvo | Antes | Depois |
|---|---|---|
| `MQL5\logs` (logs do terminal com mais de 1 dia) | 20,80 MB | 2,95 MB |
| `Files\XAU_AI_PRO\.pytest-tmp-basetemp` | 3,81 MB | 0 |
| `Files\XAU_AI_PRO\.pytest_cache` | 0,14 MB | 0 |
| `__pycache__` (fora de `.venv` e `node_modules`) | 3,20 MB | 0 |

Ganho medido: **26,7 MB**. Ganho acumulado da campanha: ~0,5 GB.

Preservado de proposito (trabalho vivo ou protocolo):

| Alvo | Tamanho | Porque nao se tocou |
|---|---|---|
| `Files\XAU_AI_PRO\.venv` | 1.211 MB | python do gateway vivo (pid 21156) |
| `Files\XAU_AI_PRO\frontend\node_modules` | 139,8 MB | 19 processos `node` do dev server |
| `Files\XAU_AI_PRO\.git` | 123,2 MB | historico do repo |
| `Files\Backup` | 85,3 MB | contem `pre_cmd_*`, `P0_*`, `charts_P0_*` usados na auditoria |
| `gateway_autostart.log` | 48,67 MB | locked pelo gateway |
| `Files\Temp\py311` | 19,75 MB | **acesso negado** a `libcrypto-3.dll` (DLL carregada) |
| `Tester` | 48,7 MB | raiz so de leitura neste workspace |
| `frontend\src-tauri\bridge\_internal` | 707,5 MB | **nao e duplicado**: 39 `.pkl` (515,1 MB) vs 8 `.pkl` (264,6 MB) em `Python\models` |
| `Python\models_rebuild` | 20,7 MB | conjunto distinto do `models` vivo |

Candidatos a limpeza **a espera de OK do dono** (sao dados, nao caches):

| Alvo | Tamanho | Risco |
|---|---|---|
| `Common\Files\series_{b,f,r4}_*.csv` + `.bak_b1` | ~599 MB | datasets OOS de pesquisa (set-out), regeneraveis mas caros |
| `Common\Files\audit_log_prev.csv` | 68,3 MB | rotacao anterior do audit (30/10) |
| `Common\Files\XAU_AI_PRO_XAUUSD_16385.log.old` | 58,8 MB | log rodado do EA de 10/11 |
| `Files\Data\dataset_{legacy,limpo,mt5_20261022,mt5_20261101}.gz` | ~91 MB | snapshots supersedidos por `dataset_mt5_20261111.csv.gz` |

Fora do alcance desta sessao (raizes autorizadas: `MQL5`, `Tester`,
`Logs`, `Common`): `.android` 14,09 GB, `.gradle` 7,83 GB, `.lmstudio` 7,5 GB,
`Local\XAU AI PRO` 1,24 GB, `copilot` 1,18 GB, `ms-playwright` 0,72 GB, bases
`Headway-Real` 2,27 GB. Sao os maiores ganhos possiveis (~25 GB) e precisam de
autorizacao explicita para ampliar raizes ou de um script corrido pelo dono.

---

## 6. Gateways e servicos

- Gateway AI: pid **21156**, `uvicorn backend.fastapi_gateway:app --port 9027 --host 127.0.0.1`.
- `GET http://127.0.0.1:9027/api/health` sem token devolve **401** — e o
  comportamento fail-closed esperado, nao e falha.
- Tarefas agendadas: `AIGateway9027_Watchdog` (15 min), `XAU_AI_PRO Forward Gate`,
  `Forward Pulso`, `DonoRelatorio`.

---

## 7. Correccoes a folhas anteriores

| Folha antiga dizia | Medido agora |
|---|---|
| EX5 1.043.630 B / `65552960...` / 22:09:15 | 1.044.040 B / `29CD0047...` / 23:52:04 |
| EX5 1.044.098 B / build 02:47:50Z (folha DELTA) | idem binario actual: 1.044.040 B / 23:52:04 (`29CD0047...`) |
| DECLARADO v1.2.205 / `74110D1B` / 1.025.548 B | v1.2.207 / `29CD0047...` / 1.044.040 B, por CMD as 23:53 |
| `FWD1_15CH_20261111` com 0 `.chr` | 15 `.chr`, 214.891 B, 22:46:57 |
| Conta 12.663,52 / dia +52,68 | balance 12.718,09 / equity 12.712,21 / profit aberto -5,88 |
| Disco 1,02 GB livres | 3,77 GB livres |

---

## 8. Pendencias (por ordem de risco)

1. **Defeito 10x de tick value** em `Config.mqh` (~1130, ~1191, ~1429) — faz o
   `RiscoAbertoUSD` medir 10x baixo e o risco efectivo por trade sair 10x do
   alvo. E a pendencia mais grave porque contamina o envelope de risco.
2. Confirmar **no journal do EA** que o primeiro trade real saiu com risco
   ~63,59 USD (0,50%) e que o log mostra a meta **101,74** e nao 40,00.
3. `MaxRiskPerTradeUsd = 8.0` — decidir se fica 0 (desligado) ou um valor coerente
   com 0,50% do saldo.
4. `MinAIConfidence` — o binario por omissao diz 40.0, a frota opera 40.0;
   a pendencia "60.0" das folhas P0 ja nao corresponde ao default.
5. Strategy Tester nao arranca (3 tentativas, status=stopped, zero registos).
   A meta e o risco estao validados por aritmetica ate haver backtest.
6. Verificar o que consumiu 3,9 GB de disco entre as 23:48 e as 05:42.

---

## 9. Como reproduzir estas medicoes

```powershell
$b='C:\Users\Micro\AppData\Roaming\MetaQuotes\Terminal\D0E8209F77C8CF37AD8BF550E51FF075\MQL5'
Get-Item "$b\Experts\XAU_AI_PRO\XAU_AI_PRO.ex5" | Select-Object Length,LastWriteTime
Get-FileHash "$b\Experts\XAU_AI_PRO\XAU_AI_PRO.ex5" -Algorithm MD5
Get-Content "$b\Experts\XAU_AI_PRO\EQUIPE\FORWARD\DECLARADO.json" -Raw | ConvertFrom-Json
Select-String -Path "$b\Experts\XAU_AI_PRO\Core\Config.mqh" -Pattern 'DailyProfitTarget'
(Get-PSDrive C).Free/1GB
```

Regra de leitura: **nenhum numero desta folha e herdado** — se um campo nao
puder ser medido, fica marcado como nao medido em vez de copiado de folha antiga.
