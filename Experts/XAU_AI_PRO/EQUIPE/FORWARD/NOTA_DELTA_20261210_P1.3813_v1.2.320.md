# NOTA DELTA — P1.3813 / v1.2.320 (10/12/2026)

Ciclo executado pela equipa ALFA-DELTA (agente DELTA). Regra aplicada: P1.46
(v1.2.64) — desligar uma funcionalidade por opcao e PASS com a marca
`(opcional)`, nao e FAIL. Build declarado segundo D-186 (fonte por SHA256,
binario fixado por MD5+tamanho+mtime, janela que nao se move).

## 1. Estado medido antes do ciclo

- Relatorio de arranque `Common\Files\XAU_AI_PRO\ProductionChecklist.txt`
  (snapshot de init 2026.12.10 21:34, build v1.2.319):
  `16/17 passed | 1 failed | 0 critical failed`, `READY: YES`, unica falha
  `[OPTIONAL] Scanner: FAIL - Scanner multi-symbol desabilitado`.
- Causa, por leitura de codigo em `Monitoring\ProductionChecklist.mqh`:
  `CProductionChecklist::CheckScanner()` copiava `EnableMultiSymbol`
  directamente para o bit de PASS. O item 15 esta declarado NAO critico
  (`m_critical[15] = false`) e o modo do forward e single-symbol (1 simbolo por
  grafico), portanto o item reprovava em todos os arranques.
- Mesmo defeito no item 16 (`m_critical[16] = false`): `CheckPerformance()`
  copiava `EnableBacktestAnalyzer || EnableBenchmark` para o bit de PASS e
  reprovaria com as duas opcoes desligadas.
- Itens 12 (Notificacoes), 13 (Auditoria) e 14 (Dashboard) ja devolviam PASS
  por opcao desde o P1.46 — eram os itens 15 e 16 que faltavam.

## 2. Alteracoes

| Ficheiro | Alteracao |
|---|---|
| `Monitoring\ProductionChecklist.mqh` | `CheckScanner()` e `CheckPerformance()` passam a devolver PASS sempre, com mensagem a indicar habilitado ou `desativado (opcional)`; comentario P1.3813 |
| `XAU_AI_PRO.mq5` | linha 3 -> `// XAU_AI_PRO v1.2.320`; `#property version "1.520"`; entrada de changelog P1.3813 no cabecalho |
| `XAU_AI_PRO.mqproj` | `version` 1.520; `description` v1.2.320 |
| `Enterprise\VersionManager.mqh` | `EA_VERSION_STRING "1.2.320"` + entrada de changelog v1.2.320 |
| `Monitoring\EventEmitter.mqh` | `EV_VERSION_STRING "1.2.320"` |

O item 9 (Logs) fica de proposito como esta: sem log nao ha evidencia de
auditoria, portanto logs desligados continuam a ser FAIL (nao critico, nao
bloqueia). Nenhum limite, regra de entrada ou de saida, lote, alvo, stop,
spread, preco ou parametro de risco foi alterado — muda apenas a classificacao
de dois itens de diagnostico de arranque, e o portao de execucao continua a ser
o `SpreadFilter` por tick (nada consulta `IsReady()`).

## 3. Validacao

- Compilacao `metaeditor5__compile_file` (x64, MetaEditor build 6380):
  **0 errors, 0 warnings**, 26465 ms.
- Binario: `XAU_AI_PRO.ex5` 1319266 B | MD5 `37907B343A1690A7EEECEBD92FEE3EFC`
  | 10/12/2026 16:56:52. Fonte: 243092 B | SHA256
  `F3290BB3C4BFBA52326E262B4036BE6EB977DC3B1D751086353929458F05738A`.
- Journal do arranque (reload automatico do terminal as 16:56:52):
  - `[START] XAU_AI_PRO v1.2.320` em BTCUSD e ETHUSD;
  - `[CHECKLIST] 17/17 passed | sem falhas | READY(sem falha critica)=SIM`;
  - `[OPTIONAL] Scanner: PASS - Multi-symbol desativado (opcional): modo
    single-symbol, 1 simbolo por grafico`;
  - `[SEM STOP] VIGIA FIXOU #2012339184 | limite=2268 pts` (re-fixado pelo
    proprio EA apos o reload).
- `[FAILMODE] Questao nao critica | Init` e a linha normal de init
  (`XAU_AI_PRO.mq5:1760`, `FailureClassify(false, "Init")`), nao e avaria.

## 4. Identidade e forward

- Seis fontes: `XAU_AI_PRO.mq5:3`, `#property version` (1.520),
  `.mqproj` (`version` 1.520 / `description` v1.2.320),
  `Enterprise\VersionManager.mqh:14`, `Monitoring\EventEmitter.mqh:83`.
- `declarar_identidade.py --check` antes -> DIVERGE apenas em `arvore_sha256` e
  `property_version` (esperado). `--declarar` -> **evento #69**. `--check`
  depois -> **IDENTIDADE CONFERE**.
- `inputs_sha256 28E9649350482966C7ED9C8D6090E1A146D925527ECD3440AD21D451180903B0`
  (47 parametros) **inalterado**: nenhum input do grafico foi tocado.
  `arvore_sha256 E37CDE13CF96D6BD86E1EDBD75AE2190C058CAC80597F52CFFD6C59C5408A21B`
  (117 ficheiros).
- `Tools\declarar-forward.ps1 -PerfilCharts XAI_FWD_BTC_ETH_M15 -Agente DELTA`
  -> exit 0: `DECLARADO: v1.2.320 | MD5 37907B34... | frota 2/2 | memoria 2/2 |
  governanca D218247B...`.
- `Tools\forward-gate.ps1` -> **GATEEXIT=0**:
  `OK forward: 2026-12-10 | sinais=0 | trades=11(eventos) | IA=11 simbolos |
  1003=0`; `md5 declarado = medido, divergente=False`; `governanca mudou=False`;
  `frota 2/2 vivas`.
- `FORWARD.md`: `**Declarado:** v1.2.320 MD5 37907B34... (1319266 B)`; linha do
  dia com 7 medicoes, v1.2.320, 11 trades, P/L 0.87, DD 0.35, metodo `nenhum`.
- Janela (D-178/D-186) **nao se move**: 05/12/2026 19:49 (servidor) ->
  04/01/2027 19:49 (servidor). A re-declaracao e o evento, nao um reinicio.

## 5. Estado operacional no fecho do ciclo

- Conta demo 1302510369 XM Global (hedging, USD). Equity ~12469.
- Posicoes: `#2012339184` ETHUSD SELL 0.16 @1467.88 (TP 1407.73, sem SL —
  `EnableStoplessEntry=true`, VIGIA limite 2268 pts) e manual `#2009000149`
  ETHUSD SELL 0.02 @1418.89 (TP 1399.51).
- DD ao vivo 0.35%, `health=SEM_DADO_FRESCO` (status do EA com leitura de
  18:07, nao e falha do build).

## 6. Pendencias que so o DONO resolve

1. Allowlist de WebRequest para `http://127.0.0.1:8787` — `MT5_Adapter_EA
   (BTCUSD,M5)` continua `[ADP] poll sem resposta | http=1001` a cada 5 s.
2. Base de dados: compilar com a macro `XAI_USE_SQLITE_DLL` ou desligar
   `EnableDatabase` (o build actual anuncia `[DATABASE] DESATIVADA | build sem
   sqlite3`; a `sqlite3.dll` existe em `MQL5\Libraries`).
3. Latch BTCUSD obsoleto (vela de 2026.12.10 09:00, idade > 12 h) e o
   `[TRIGGER]`/`[SCANNER] RESUMO` desactualizado no BTCUSD — reiniciar o grafico
   quando nao houver posicao aberta nele.

## 7. Regras aplicadas

P1.46 (opcao desligada = PASS com marca), D-139/D-141 (MD5 declarado), D-162
(governanca), D-168/P1.3592 (frota e versao em memoria), D-178 (a ancora nao se
move; a re-declaracao e um evento) e D-186 (build declarado: fonte por SHA256,
binario fixado, recompilar dentro da janela exigiu autorizacao — dada pelo dono
nesta sessao — e re-declaracao com o MD5 novo).
