# ESTADO DO PROJETO — LEITURAS (2026-11-11 22:12)

Apenas medições. Nenhuma decisão foi tomada; nada foi alterado. Recolhido por CMD.

## Relógio e ambiente
- agora_local: 2026.11.11 22:11:19
- plataforma: MetaQuotes Terminal (id D0E8209F77C8CF37AD8BF550E51FF075)
- disco D (já não reservado) — C livre: 1,02 GB

## Processos vivos
```
Id     ProcessName     MemMB   StartTime
15448  mt5-gateway       140   11/11/2026 10:08:55
21156  python            116   11/11/2026 21:03:47   (preditor 9027)
14508  terminal64        278   10/11/2026 19:36:09
14196  XAU AI PRO         29   11/11/2026 10:03:06
10848  xau-ai-pro-core    23   11/11/2026 10:03:07
```

## Rede / gateways
```
HTTP 9027 /api/health  -> 401 (servido, fail-closed correto)
HTTP 9011 /api/health  -> 401 (servido, fail-closed correto)
```

## Gateway python (preditor) — `AIGateway9027_Watchdog`
```
TaskName : AIGateway9027_Watchdog
State    : Ready
LastRun  : 2026.11.11 22:01   Result=0
Next     : 2026.11.11 22:16
Executável: C:\...\MQL5\Files\XAU_AI_PRO\start_gateway_autostart.cmd
Tarefa:\ ... executar a cada 15 minutos
10048 / startup / shutdown no log: 36 / 45 / 35 — inalterado desde 21:22
PID 21156, 57+ min sem reiniciar
```

## Watchdog (gateway + indicador MT5)
```
/api/watchdog  -> state=stale, heartbeat_age_sec=7559.9 (~2h6m), ttl 120s
   payload: state=STOPPED, symbol XAUUSD H1, autotrading=true,
            balance 12.663,52, equity 12.663,52, positions 0, write_count 165
/api/health    -> 200, gateway_build=xau-ai-pro-1.2.181-universal-20261107,
                   uptime_sec=43349
```
**Comentário:** o heartbeat do EA parou (o EA foi retirado do gráfico às 20:05). O watchdog já reflete a fronteira — não é um erro novo; é o relatório do estado depois do encerramento do Forward 2.

## .ex5 em uso vs declaração EQUIPE
```
EX5 (Experts\XAU_AI_PRO\XAU_AI_PRO.ex5):
  bytes = 1.043.630
  MD5   = 655529609BE4A2421A5DD63E6EA023AD
  mtime = 2026.11.11 22:09:15

DECLARADO (EQUIPE\FORWARD\DECLARADO.json):
  ex5_bytes = 1.025.548
  md5       = 74110D1B49C8282AF652C1C2F309531E
  versao    = v1.2.205
```
**Comentário:** o .ex5 mudou depois do último registo de declaração. A declaração está desatualizada; o EA em uso não é o que está declarado.

## Roster de gráficos (.chr) em Profiles/Charts
```
Default                            15 .chr, último 15:57:09
XAU_AI_PRE196_1511                 15 .chr, último 15:10:50
XAU_AI_PRO_15CHARTS_Q071           16 .chr, último 23:18:32   <-- a mexer agora
XAU_AI_PRO_ANTES_1505              15 .chr, último 15:04:00
XAU_AI_PRO_FWD_15                  16 .chr, último 23:17:43   <-- a mexer agora
XAU_AI_PRO_FWD_15CH_ALFA           15 .chr, último 15:04:03
FWD1_15CH_20261111                  0 .chr                     <-- vazio (o perfil do Forward 2)
```

## Previsões (Data/prediction_*.json) — idades de leitura
```
ITEPREDICTION (freshness)
prediction_XAUUSD.json   ~172 min  (10:?? local)
prediction_USDCNH.json   ~382 min
prediction_USDSEK.json   ~382 min
prediction_USDBRL.json   ~382 min
prediction_USDCHF.json   ~382 min
prediction_NZDUSD.json   ~382 min
```
(Todos congelados; o serviço XAI_RefreshPredictions está parado.)

## Arquitectura / árvore de repositórios
```
Repositório git topo: ...\MetaTrader 5 Terminal\...\MQL5\  (branch main)
  Files/XAU_AI_PRO        -> repo interno (Files\XAU_AI_PRO\.git) com remotes origin (github) + gitlab
  Experts\XAU_AI_PRO      -> dentro dos pacotes MetaTrader (não é repo git por si)
  Working tree: 153 ficheiros com alteração pendente (maioria de outras sessões)
```

## Conta (último ticket observado)
```
master=SIM | posicoes: 0 EA (+0.00 USD) + 0 manual | dia fechado: +0.00 de 40.00 (0%)
```

## Tarefas agendadas relevantes
```
AIGateway9027_Watchdog   | State=Ready | Last=2026.11.11 22:01, rc=0 | Next=22:16
XAU_AI_PRO Forward Gate  | State=Ready | Last=2026.11.11 00:20, rc=1 | Next=2026.11.12 00:20
XAU_AI_PRO Forward Pulso | State=Ready | Last=2026.11.11 21:57, rc=0 | Next=22:12
XAU_AI_PRO_DonoRelatorio | State=Ready | Last=2026.11.10 23:50, rc=0 | Next=2026.11.11 23:50
```

## Monitoring — ficheiros novos hoje
```
CONTRATO_ACEITACAO_ALFA_20261111.txt                 7503
CONTRATO_OPCAO_C.md                                  8414
DECISAO_PISO_CONFIANCA_20261111_2149.md              5651
DIAG_ATR_IDENTIDADE_20261111.txt                    10030
DIAG_COMPILACAO_UTF16_20261111.txt                  10746
NOTA_RECONCILIACAO_ENCERRAMENTO_20261111_2000.txt    9198
P0_ADENDA_BANCA_20261111_2202.md                     6236
P0_PROVA_PRODUCAO_10X_20261111_2158.md               4215
P0_PROXIMO_BUILD_SPEC_20261111_2155.md              11741
RELATORIO_CMD_20261111_1557.md                       8806
RELATORIO_ENCERRAMENTO_FORWARD_2_20261111_1957.md    5321
RELATORIO_ESTADO_20261111_1558.txt                   4398
RELATORIO_POS_ENCERRAMENTO_20261111_2005_ADENDA.md   4913
RELATORIO_POS_ENCERRAMENTO_20261111_2005.md          8606
XAI_REFRESCO_ATIVOS_20261111.md                      2737
ZERAGEM_PENDENCIAS_20261111_2113.md                 13255
```

## Pontos em aberto observados (sem comentário decisório)
1. .ex5 em uso não é o declarado (745 B de diferença; MD5 divergente).
2. Forward 2 (janela iniciada no 2026-11-11T20:05:12 servidor) não teve trades do EA; janela encerrada explicitamente pelo DONO antes do fim planeado.
3. XAI_RefreshPredictions v1.1 (service_id=2) parado (serviço desativado às ~20:05).
4. Preview estático de gráficos: `Default` e `XAU_AI_PRO_15CHARTS_Q071` e `XAU_AI_PRO_FWD_15` com .chr alterados às ~23:17-23:18 (um agente ou EA os escreveu agora).
5. `Default` também a mecher às 15:57 (quando opens/close de gráficos foram feitos).
6. Declaração `74110D1B...` (v1.2.205) continua a ser a versão que o `Files\XAU_AI_PRO` tem no repositório `1.2.205.exe` com MD5 igual — a Divergência É papel do terminal, não do repositório.
7. Conta 113568614: 0 posições, 0 ordens; dia fechou às 20:03 com meta não batida nodia.

## Declaração
Este ficheiro contém medições, sem decisões nem acionamentos. Nada foi alterado, recompilado ou agendado nesta recolha.
