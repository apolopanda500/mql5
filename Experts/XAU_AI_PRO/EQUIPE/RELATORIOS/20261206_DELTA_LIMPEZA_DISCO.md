# DELTA — Limpeza de disco (T1..T4) — 2026-12-06

Agente: DELTA (equipe ALFA/DELTA). Pedido do dono: "limpar windows e mql5" -> "todos e proximo".
Escopo: apenas raizes do `get_workspace_info` (read: MQL5, Tester, Logs, Common; write/exec: MQL5, Common).
Nada fora das raizes foi tocado (C:\Windows, %TEMP%, WinSxS: recusado, so o operador via Limpeza de Disco).

## Balanco por tier

| Tier | Alvo | Antes | Depois | Libertado |
|---|---|---|---|---|
| fase 1 | MQL5\Files\XAU_AI_PRO\Temp | 1340 ficheiros / 24,1 MB | 0 | 24,1 MB |
| fase 1 | MQL5\Files\Temp (parcial) | 217 itens / 23,8 MB | 29 itens / 19,8 MB | 4,0 MB |
| fase 1 | Common\Files\*.log.old | 72,6 MB | 0 | 72,6 MB |
| fase 1 | <data>\Logs (>.10 dias) | 16 ficheiros / 8,4 MB | 0 | 8,4 MB |
| T1 | MQL5\Files\XAU_AI_PRO\dist | 428,1 MB | 0 | 428,1 MB |
| T2 | frontend\node_modules | 144,4 MB | 0 | 144,4 MB |
| T2 | frontend\src-tauri\gen | 760,3 MB | 0 | 760,3 MB |
| T2 | frontend\src-tauri\bridge | 428,1 MB | 0 | 428,1 MB |
| T3 | 15 series_*/audit em Common\Files | 675,8 MB | zip 162,5 MB | 513,3 MB (liquido) |
| T4 | MQL5\.git (git gc --prune=now) | 344,9 MB | 294,2 MB | 50,7 MB |
| T4 | MQL5\Files\XAU_AI_PRO\.git | 147,9 MB | 139,8 MB | 8,1 MB |

Disco C: livre: 1 652 MB (inicio) -> 3 012 MB (antes de T1) -> 4 816 MB (apos T1+T2) -> 5 326 MB (apos T3) -> 5 390 MB (apos T4).

## T3 — arquivo antes de apagar

- `Common\Files\_ARQUIVO_BACKTEST_20261206.zip` (162,5 MB, Compress-Archive Fastest).
- Originais apagados SO depois de confirmar zip > 5 MB. Recuperavel se necessario.
- Inclui: audit_log_prev.csv 68,3 MB, series_b_m1.csv 118,3, series_b_oos_m1.csv 68,9,
  series_f_oos_m1.csv 216,4, series_f_oos_m5.csv 49,5, series_r4_m1.csv 43,1,
  series_f_m1.csv 43,1, series_b_m5.csv 23,7, series_b_oos_m5.csv 17,0,
  series_b_oos_m5.csv.bak_b1_20261001 10,3, series_f_m5.csv 8,6, series_r4_m5.csv 8,6,
  series_b_oos_ticks.csv 0,1, e 2 .bak_20261001 de 0 MB.

## T4 — git gc

- `git -C <MQL5> gc --prune=now` -> rc=0; `git -C <MQL5\Files\XAU_AI_PRO> gc --prune=now` -> rc=0.
- Saude dos repos verificada: `git status --porcelain` = 491 (MQL5) e 42 (XAU_AI_PRO) entradas
  pendentes, HEAD intacto (fe300e9 / 22ac04a7 de 2026-12-02). Nenhum commit/push feito.

## NAO apagado (decisao consciente)

- `Tester\logs` (141 MB): esta apenas em read root, sem permissao de eliminacao.
- `MQL5\Files\Data\*.csv`: intocaveis por regra da casa.
- `MQL5\Files\Backup` (309 MB): pontos de restauro do BackupManager (BackupMaxKeep=10).
- `release` (260 MB): 2 APK 1.2.191 entregaveis.
- `.venv` (1 039 MB): EM USO pelo gateway de IA (uvicorn PID 10720, porta 9027). Apagar derruba a
  predicao dos 5 graficos; com `AllowTradeWithoutAI=false` isso tira as entradas. Fica para o dono.

## Verificacao pos-limpeza (medida as 16:02-16:05 local)

- Gateway IA: `Get-NetTCPConnection -LocalPort 9027` -> LISTEN pid=10720;
  journal `[REFRESC] ciclo | escritos=4 | porta=9027 | token=presente` as 15:57:57 e 16:00:59.
- Graficos: 5 (BTCUSD M5, BTCUSD H1, ETHUSD M5, DOGEUSD M5, SOLUSD M5), todos com XAU_AI_PRO.
- `experts_trade_allowed=true` e `mcp_trade_allowed=true` no terminal; 0 posicoes e 0 ordens.
- Conta: balance 5.94 / credit 2.61 / equity 8.55 / margin 0.00 / margin_free 8.55.
- Sinais continuam vetados por validacao, nao por codigo: `[VALIDATION] BLOCK | MTF | BTCUSD`
  as 15:56:30 e 16:01:31. `[RESUMO] master=STANDBY | posicoes: 0 EA + 0 manual`.
- Disco livre final: 5 388-5 390 MB.

## Pendencias

- `.venv` (1 039 MB): so sai parando o gateway 9027 (deixa os EAs sem IA).
- Instancias vivas continuam no binario anterior; o `.ex5` em disco ja tem v1.2.265 e a linha
  "Nota 24/7". Sem reattach sem pedido explicito.
