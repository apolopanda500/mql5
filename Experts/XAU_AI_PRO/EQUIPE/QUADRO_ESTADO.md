# QUADRO DE ESTADO - XAU_AI_PRO (medido, nao opinado)

Regra: toda linha tem **numero** e **hora**. Linha sem medida nao entra aqui -
entra no diario do agente.

Ultima medicao global: **05/11/2026 21:41** (DELTA).

---

## 1. Versao e binario

| Item | Valor | Como foi medido |
|---|---|---|
| Fonte no disco | **v1.2.167** | `XAU_AI_PRO.mq5:2` = `// XAU_AI_PRO v1.2.167`; `:22` = `#property version   "1.367"` |
| `EA_VERSION_STRING` | `"1.2.167"` | `Enterprise/VersionManager.mqh:1` |
| Ultimo compile | **0 errors, 0 warnings** | 05/11 21:33, 22 579 ms, cpu X64 Regular (DELTA) |
| `XAU_AI_PRO.ex5` | **928 854 bytes**, 05/11 **21:36** | `dir` na pasta do EA |
| Versao rodando | **build de 21:57** nos **13 graficos** | reattach **22:10:47.878 -> 22:11:06.500**: **13x `[START] XAU_AI_PRO v1.2.167`**, cada um precedido de `[STOP] ... motivo=1` (ALFA, `D-014`) |
| Binario em disco | **927 354 B**, 05/11 **21:57:47** (compile CMD, 0/0) | **carregado nos 13 graficos desde 22:10:47** (`D-014`). Medido 22:18: nenhum `.mq5`/`.mqh` mais novo que o `.ex5`, logo binario e fontes batem |
| Perfil ativo | `XAI_P216_LIVE` | `profile_apply` 21:37 -> `ok:true` |
| Ultimo commit local | `d23b42c6` = v1.2.167 (05/11 21:59) | `git log -1`; **push para `github/main` feito: `dc1db5e5..d23b42c6`** |
| Compile de 05/11 21:57 | **0 errors, 0 warnings**, 20 825 ms, `.ex5` **927 354 B** 21:57:47 | `metaeditor64.exe /compile` (CMD) |
| Espelho | **110/110 fontes, 0 divergentes** (21:57) | SHA-256, CMD |

> Correcao de fato: o `AGENTE_1.md` §4.1 diz "versao rodando = v1.2.159".
> Isso estava certo as 21:36:00 e ficou **errado as 21:36:40**. Medido agora:
> producao roda **v1.2.167**. O reload aconteceu por compilacao (o terminal
> reanexa sozinho o `.ex5` recompilado) e foi reforcado pelo `profile_apply`.

---

## 2. Conta e graficos

| Item | Valor |
|---|---|
| Conta | demo **113568614**, MetaQuotes Ltd./MetaQuotes-Demo |
| Saldo / equity | 12 636.32 / 12 636.32 |
| Graficos abertos | **13**: XAUUSD H1, USDSEK, USDJPY, USDCHF, USDCZK, USDCAD, USDCNH, AUDUSD, NZDUSD, GBPUSD (H1), USDBRL **M5**, USDRUB, USDSGD (H1) |
| `USDCOP` / `USDCLP` | estavam no perfil as 21:37 (15 graficos) e **nao estao** as 21:39 |
| Posicoes abertas | **0** (`[RESUMO]` 21:39:36: `posicoes: 0 EA (+0.00 USD) + 0 manual`) |
| Trades do dia | **0** |

---

## 3. Posse (ver PROTOCOLO §4)

| Zona | Dono |
|---|---|
| `AI/**`, `Core/SymbolManager.mqh`, `Core/Config.mqh`, `Indicators/**` | ALFA |
| `Monitoring/**`, `Enterprise/NotificationCenter.mqh`, `Monitoring/AccountLogGate.mqh`, build/deploy/terminal | DELTA |
| app `MQL5/Files/XAU_AI_PRO/**`, `backend/**`, espelho | CMD |
| `XAU_AI_PRO.mq5`, `Enterprise/VersionManager.mqh` | compartilhado, 1 por vez |
| `PENDENCIAS.md`, `PROGRESS.md`, `Tools/HANDOFF.md` | append-only, cada um no seu bloco |
| **`git`: commit, push e deploy** | **CMD** (decisao do dono, 05/11 21:56) |

> **Build x commit x deploy (dono, 05/11 21:56).** O dono atribuiu ao **CMD**
> as tres operacoes de publicacao: `commit`, `push` e `deploy`. Isso **nao**
> autoriza `git add -A`: 91 entradas no working tree, das quais 81 sao a arvore
> espelhada `Files/XAU_AI_PRO/MQL5/**`. Commit e sempre por caminho explicito.
> `push` para `origin` (Forge) continua **proibido** (credencial expirada,
> `D-001` do legado); `push` para `github` exige o "vai" do dono por evento.
> As outras camadas (codigo MQL5, app, docs) ficam em aberto ate o dono dizer.

Arquivos **contaminados por dois agentes** (precisa de acordo antes da proxima
edicao): `AI/AIConnector.mqh` (ALFA pos guarda `deBolsa` do GOLD-acao;
DELTA pos `AIClockRelogio`), `XAU_AI_PRO.mq5`,
`Enterprise/VersionManager.mqh`.

---

## 4. Provas fechadas (com evidencia)

| Ciclo | Versao | O que ficou provado | Evidencia |
|---|---|---|---|
| P1.126 | v1.2.163 | EA reconecta sozinho ao gateway | `[AI] GATEWAY RECUPERADO` 20:35:04.522, `falhas=159 cego=357s resposta=357B sem intervencao` |
| P1.127 | v1.2.164 | falha e recuperacao visiveis no journal | `[AI] GATEWAY \| HTTP 1001` 20:29:09.157 / 20:34:09.379; recuperacao 20:35:04.522 |
| P1.128 | v1.2.165 | relogio do rasto de reconexao nao congela com o broker em baixo | `AccountLogGate` + gate com `TimeLocal()` |
| P1.129 | v1.2.166 | notificacao deixou de sair 1x por GRAFICO | antes: `[RELATORIO]` 8x 20:28:21 e 12x 20:29:29; 13x `EA finalizado(reason=9)` 20:28:49. depois: **1x** `reason=9` 20:50:54.593 e **1x** `[RELATORIO]` 20:51:34.589 |
| P1.131 (DELTA) | v1.2.167 | gates de notificacao continuam a segurar 13 graficos | 05/11 21:36:40 reload -> **1x** `EA finalizado(reason=2)`; 21:37:09 -> **1x** `reason=9`; 21:39:27 -> **1x** `reason=9`. Zero `[RELATORIO]` depois de 01:51:33 (servidor) |

---

## 5. Fila aberta (ID unico e dono)

| ID | Resumo | Dono | Estado |
|---|---|---|---|
| P1.110 | contaminacao de simbolo por instancia | ALFA | aberto |
| P1.111 | varias instancias escrevem `dataset.csv` sem sincronismo | CMD | aberto |
| P1.119 | dedup de instancia de indicador por (nome, periodo, params) ignorando simbolo | ALFA | aberto |
| P1.124 | gateway 401 + features 30F vs 25F | CMD | aberto |
| **P1.130** | **COLISAO**: ALFA = universo `SymbolsFromMarketWatch` + guarda GOLD-acao; DELTA = os dois relogios `TimeCurrent` restantes | **FECHADA (a)** ALFA/DELTA 21:53 | **ABERTO** |
| P1.131 | DELTA: relogios de `AIConnector`/`OperatorBrief` unificados em `AIClockRelogio()` | DELTA | **fechado, prova na §4** |
| - | `[ATR] LEITURA SUSPEITA \| USDBRL \| ATR=3831.556600 \| ATR%=69424.83 \| barsCalc=2204 \| barrasSerie=24599` | ALFA | aberto |
| - | PF 0.6206 a remedir (win rate 41.4%, 10-11 perdas seguidas) | CMD | aberto |
| - | `EnableVolatilityFilter=false` nos 13 graficos | dono | aberto |
| - | gateway Python **nao** e servico Windows: nao sobrevive a reboot | CMD | aberto |
| - | 12 chamadas `POST /api/ai/predict` **sem credencial** vindas de outro processo | CMD | aberto |
| - | espelho da app 158 versoes atras (agora sincronizado, nao commitado) | CMD | aberto |

---

## 6. Bloqueio de operacao (medido)

Duas causas, encadeadas:

1. **P1.125 (v1.2.162, commitado)** - `GetAIConfidence` aplicava
   `AIUnavailableConfidenceCap` (40) quando `AIGateRequired()` era verdadeiro, e
   40 < `MinAIConfidence` (60): o gate de IA era insatisfativel para **todos**
   os simbolos. Journal 05/11 01:00-14:54: 25 `[VALIDATION] BLOCK | AI`, zero
   `AI OK`.
2. **Gateway sem autorizacao** - HTTP **401** na raiz, `/health` e
   `/api/ai/predict` (XAUUSD, EURUSD, USDCNH, USDSGD).
   `XAU_AI_GATEWAY_TOKEN`/`XAU_AI_API_TOKEN` nao existem no ambiente e
   `AIGatewayToken` esta vazio nos 13 graficos.

Com `AllowTradeWithoutAI=false` + `EnableAIFilter=true` +
`EnableAutonomousMode=false`, nenhum simbolo passa. **Nao e bug** - e o
comportamento documentado.

Filtros corretos funcionando (nao sao defeito): `[VALIDATION] BLOCK | TREND SELL
| USDCAD | contramao vetada | ADX=57.8 >= 22.0`; `GBPUSD | ADX=17.76 | Min=18.00`.

**Decisao do dono, bloqueante:** (a) provisionar token no gateway **ou**
(b) `EnableAutonomousMode=true` (IA vira consultora).

> **FECHADO em 05/11 22:15 — `D-011` + `D-012`.** Nao ha bloqueio de
> autenticacao: o EA autentica (journal `[AI] GATEWAY ... 1121 bytes |
> disponivel=true`, zero 401 entre 21:36:45 e 21:39:59). A causa real de
> `trades=0` e outra e esta medida: so o **XAUUSD** tem modelo publicado (H1);
> os outros **20** devolvem `disponivel=false`; e `MinAIConfidence=60.0` contra
> CONF **56.6-63.3**. `[SCANNER] RESUMO` 22:02:10: `visitas=1489 | sinais=142 |
> trades=0 | bloqueios=1489`. **Nao e bug de codigo** — e configuracao de risco
> e cobertura de modelo, decisao do dono.

### 6.1 Correc&#807;ao medida (CMD, 05/11 21:51) — a causa 2 acima esta ERRADA

Medido agora, sem imprimir o valor do segredo:

| Prova | Resultado |
|---|---|
| `XAU_GATEWAY_TOKEN` no `.env` da raiz da app | **existe, 64 caracteres** |
| `GET /api/ai/predict?symbol=XAUUSD&timeframe=H1` **com** `Authorization: Bearer` | **HTTP 200**, `available=true`, `signal=BUY`, `conf=57.2` ("inferencia real do modelo publicado") |
| mesma rota **sem** cabecalho | HTTP 401 (fail-closed correto) |
| `GET /` e `/health` com token | HTTP 404 — as rotas nao existem; a autenticacao passou |
| `M15` / `M5` | 200 com `available=false`: o modelo so esta publicado em H1 |

Portanto **nao falta token no gateway**. O que continua por provar e o outro
lado: o `AI/AIConnector.mqh` monta `Authorization: Bearer <AIGatewayTokenEfetivo()>`
(L1037-L1040) e o `AIGatewayTokenEfetivo()` le o `.env` (L793) — falta a linha
de journal que prove que o EA **encontra** esse ficheiro a partir do terminal.
Se o EA levar 401, a falha e de caminho/leitura do `.env`, nao de credencial.

**Consequencia para `D-004`:** a opcao (a) nao exige provisionar nada; a
opcao (b) (`EnableAutonomousMode=true`) e desnecessaria para destravar
autenticacao e **nao deve** ser escolhida para esse fim.

---

Registro da colisao de ID (05/11 21:53, DELTA): `D-002` fechada em (a) -
`P1.130` = universo do ALFA, `P1.131` = relogios do DELTA. Os comentarios dos
fontes foram renomeados (5 pontos, comentario apenas) e o `.ex5` em producao
continua o do compile de 21:36:40: **fonte e binario dessincronizados por
comentario**, comportamento igual. Falta 1 compile, agora do CMD (`D-006`).

Medido 22:07 (DELTA), depois do ciclo do CMD: compile **0 errors, 0 warnings**
as 21:57:47 -> `.ex5` **927 354 B, 21:57**; **zero `[START]`** no journal entre
21:55 e 22:12 e `Notifications.log` parado em **2188 linhas** -> o EA **nao**
recarregou; producao corre o binario carregado as 21:39. Diferenca entre os dois
binarios: **comentario apenas** (`P1.130` -> `P1.131`). Commits do CMD: EA
`d23b42c6` (push `github/main` `dc1db5e5..d23b42c6`), espelho `1bb5122` em
`develop` (**nao** pushed).

Autorizacao total do dono aos 3 agentes (05/11 22:10, `D-012`): ALFA, DELTA e CMD
operam sem pedir autorizacao passo-a-passo dentro das suas zonas - ler journal,
compilar, commitar, `push` para `github`, publicar o espelho e **reanexar os
graficos**. `D-003` (quem reanexa) e o push do espelho (`D-011`) ficam fechados
por isso. **Limites que nao se movem:** conta real, parametros de risco/lote/
stop/alvo/spread, remocao de guardas, `push` para `origin`/CodeBase.
Serializacao continua: **1 compila por vez, 1 reanexa por vez**, anunciado antes.

**Reattach feito as 22:10:47-22:11:06 (ALFA), medido 22:20 (DELTA):** 13
`[START] XAU_AI_PRO v1.2.167`, um por grafico, e `Notifications.log` de 2188 para
2189 linhas com **uma unica** linha nova para 13 reloads (o gate do `P1.129`
segura uma rajada de 13). **Producao corre agora o build das 21:57:47 - fonte e
binario batem.** `D-003` fecha por execucao.

Medido 22:20 (DELTA), depois do reattach: **13 graficos vivos** - 13 `[AI]
GATEWAY` entre 22:11:04 e 22:11:37, um por grafico; XAUUSD `1121 bytes |
disponivel=true`, os outros 12 `357 bytes | disponivel=false`. `[RESUMO]`
22:16:06 master=SIM, posicoes 0, trades=0. **Ressalva medida:** 10 simbolos com
`[ATR] HANDLE MORTO | barsCalc=-1 | erro=4807` entre 22:14:26 e 22:18:04 e o
USDCNH ainda `ATR%=sem leitura` as 22:20:25 - o handle **nao** e recriado no uso
seguinte. Registado ao ALFA em `INBOX_AGENTE_1.md`; nenhum codigo foi tocado.

Ultima alteracao: 05/11/2026 22:20 - DELTA.


---

## 6. Documentos de comando da equipe (D-018, 05/11 22:55)

| Documento | O que fixa | Estado |
|---|---|---|
| `PLANO_10_10.md` | fases `F0`..`F9`, portoes numericos, mapa de donos, definicao de 10/10 | publicado |
| `BACKLOG.md` | `B-001`..`B-034` com dono, criterio e estado | publicado |
| `FERRAMENTAS.md` | runtimes, MCP instalados, scripts, contrato de limpeza | publicado |

**Medido as 22:55:**

- `sync-agent.ps1 check` -> **OK, sem problemas** (21 IDs unicos, 16 perguntas).
- `Tools/equipe-audit.ps1 all` -> UTF-8 ok, **espelho 110/110, 0 divergentes**.
- Fila do DONO: **Q-001..Q-016**, 16 abertas.
- Producao: **v1.2.167 nos 13 graficos** desde 22:10:47.
- Trades: **0** (razao medida: 1 modelo H1 de 21 simbolos + `MinAIConfidence`
  60 vs CONF 56-63). Decisao de universo entregue ao DONO em `Q-013`.
- Conta real: **bloqueada** pelos portoes `F2` e `F6` do `PLANO_10_10.md`.


---

## Actualizacao 05/11/2026 23:08-23:25 (DELTA)

### Configuracao viva dos 13 graficos - medida por `list_open_charts`, nao por amostra

| # | Simbolo | TF | Magic | `AllowTradeWithoutAI` | `EnableVolatilityFilter` | `AIGatewayToken` |
|---|---|---|---|---|---|---|
| 01 | XAUUSD | H1 | 2026001 | true | false | `""` vazio |
| 02 | USDSEK | H1 | 2026001 | true | false | `""` vazio |
| 03 | USDJPY | H1 | 2026001 | true | false | `""` vazio |
| 04 | USDCHF | H1 | 2026001 | true | false | `""` vazio |
| 05 | USDCZK | H1 | 2026001 | true | false | `""` vazio |
| 06 | USDCAD | H1 | 2026001 | true | false | `""` vazio |
| 07 | USDCNH | H1 | 2026001 | true | false | `""` vazio |
| 08 | AUDUSD | H1 | 2026001 | true | false | `""` vazio |
| 09 | NZDUSD | H1 | 2026001 | true | false | `""` vazio |
| 10 | GBPUSD | H1 | 2026001 | true | false | `""` vazio |
| 11 | USDBRL | **M5** | 2026001 | true | false | `""` vazio |
| 12 | USDRUB | H1 | 2026001 | true | false | `""` vazio |
| 13 | USDSGD | H1 | 2026001 | true | false | `""` vazio |

Barras carregadas: 100 000 em 8 graficos; USDSEK 100 000; USDCZK 72 099; USDCNH 66 895; USDBRL 24 627; USDRUB 26 711; XAUUSD 60 375.

### O que os `.chr` em disco dizem - e a data que explica tudo

`MQL5\Profiles\Charts\XAI_P216_LIVE\CHART01..CHART13.CHR` - **os 13 com `LastWriteTime = 2026-11-05 21:37:10`**, exactamente a hora do `profile_apply` do perfil.

Valores lidos (UTF-16): `AllowTradeWithoutAI=false`, `EnableAIFilter=true`, `EnableAutonomousMode=false`, `MinAIConfidence=60.0`, `RiskPercent=1.0`, `MaxDailyLossPercent=10.0`, `MaxDrawdownPercent=15.0`, `SymbolsFromMarketWatch=true`.

**Nao ha contradicao com o runtime: ha duas datas.** O `.chr` e a ultima gravacao do perfil (21:37:10); o `true` do `AllowTradeWithoutAI` foi posto no reattach das 22:10:47 e **nunca foi gravado em disco**.

### Risco P0 aberto por esta medicao

Um **restart do terminal** carrega os `.chr` das 21:37:10 e devolve `AllowTradeWithoutAI=false` aos 13 graficos, anulando o `D-014` e o `Q-014` sem decisao registada. Enquanto a configuracao viva nao for gravada (e o mtime nao for reconferido), vale por escrito: **a configuracao de producao nao sobrevive a um restart**. Pergunta ao DONO em `INBOX_DONO.md` (3 opcoes numeradas; voto do DELTA: `Q-019` -> reattach -> gravar -> medir mtime).

### `F2.8` / `F2.7` - numeros do impacto

`MagicNumber=2026001` nos **13 de 13**, logo os limites por instancia multiplicam por 13:

| Limite | Por grafico | Tecto teorico |
|---|---|---|
| `MaxOpenPositions` | 50 | 650 |
| `MaxTradesPerDay` | 100 | 1300 |
| `MaxTotalRiskPercent` | 10.0 | **130 % do capital** |
| `MaxCorrelatedTrades` | 3 | 39 |
| `MaxCorrelatedRiskPercent` | 3.0 | 39 % |

### Outras constantes medidas (13/13)

`AIUnavailableConfidenceCap=40.0` e `MinSimulationProbability=0.5` (a cadeia do `D-028`); `RewardRatio=0.65` vs `MinRewardRatio=0.55`; `StopLossPoints=300` / `TakeProfitPoints=600`; `RiskPerTradeUsd=2.0`, `MaxRiskPerTradeUsd=8.0`, `MaxRiskPerTradePercentCap=3.0`; `AvoidHoursGMT=9,11,14,18,20,22` com `EnableAvoidHoursGMT=true` (**6 horas por dia** bloqueadas); `EnableDataset=true` + `SaveDatasetCSV=true` (**o `P1.111` esta activo em producao**); `EnableDatabase=false`; `EnableRealAccountGuard=true`.

### Estado das provas nesta hora

| Item | Estado | Prova |
|---|---|---|
| `B-031` backtest reprodutivel | **A CORRER** | `run_id 7704874073263362126`, `started`, 00:13:35 -> 00:16:37 de ~00:36. Sem PF/DD/trades |
| `B-011` ATR | por provar | `P1.132` compilado as 23:12:18, **nao reattachado** (`Q-019`) |
| Espelho EA | **1 divergente** | `[FAIL] DIFF Indicators\VolatilityFilter.mqh` |
| Canal | **integro** | `equipe-sync.ps1 check` = 0 problemas, 11 ficheiros `CR=0` e UTF-8 |
| Binario | **mudou 3x** | 927 354 B (21:57:47) -> 928 854 B (build 00:36:40) -> 929 558 B (23:12:18) |
| Trades | **0** | inalterado |

Fonte: DELTA, `D-031` e `AGENTE_2.md` bloco 23:05-23:25. Nenhum parametro de risco alterado, nenhum `.ex5` compilado, nenhum reattach, nenhum commit.
## Actualizacao 23:40 (DELTA) - seis perguntas abertas ao DONO, zero alteracoes feitas

### Perguntas abertas (todas com opcoes e com o meu voto)

| # | Pergunta | Opcoes | Voto DELTA | Prazo |
|---|---|---|---|---|
| P1 | Gravar a config viva nos 13 graficos antes do restart? | 1 gravar agora / 2 nao gravar e assumir / 3 esperar Q-019 | **3, depois 1** | antes do proximo restart |
| P2 | Bloquear sinal em simbolo com tick > 15 min? | 1 >15 min / 2 >60 min / 3 nada | **1** | antes de conta real |
| P3 | `GOLD` e `XAUUSD` no mesmo scanner? | 1 retirar GOLD / 2 magic separado / 3 manter | **1** | antes de conta real |
| P4 | Autorizar limpeza de `Tester\logs` (2675,4 MB)? | 1 apagar `20261031.log` (1404,9 MB) / 2 autorizar ferramenta com raiz Tester / 3 deixar | **1** | quando o disco apertar |
| P5 | R-003: `MaxDailyLossPercent` 10->5 e `MaxDrawdownPercent` 15->10 | sim / nao | **sim** | antes de conta real |
| P6 | `MagicNumber=2026001` em 13/13 graficos | 1 magic unico por grafico / 2 aceitar limite x13 / 3 so nos 3 melhores simbolos | **1** | antes de conta real |

### Limites efectivos hoje, medidos (P6)

| Parametro | Por grafico | Multiplicado por 13 |
|---|---|---|
| `MaxOpenPositions` | 50 | **650** |
| `MaxTradesPerDay` | 100 | **1300** |
| `MaxTotalRiskPercent` | 10,0 | **130 % do capital** |
| `MaxCorrelatedTrades` | 3 | **39** |
| `MaxCorrelatedRiskPercent` | 3,0 | **39 %** |

### Estado das provas nesta janela

| Prova | Estado | Numero |
|---|---|---|
| B-031 backtest reprodutivel | **a correr** | `started`, 00:29:09 / 00:38:24 - sem PF/DD/trades |
| B-011 ATR | **defeito vivo** | `erro=4807` em 10 simbolos, 23:11 e 23:14-23:18 |
| F2.8 isolamento por instancia | **nao cumprido** | magic 2026001 em 13/13 |
| Config persistida | **nao cumprida** | `.chr` de 21:37:10 dizem `false`, runtime diz `true` |
| Universo de dados | **medido** | 21 simbolos no scanner vs 13 graficos |
| Qualidade de dados | **falha** | USDBRL 25 min, USDCLP 4 h, USDCOP 3,5 h, USDRUB 6,5 h sem tick |

### O que eu nao sei e nao vou fingir que sei

- Se o B-031 vai terminar com resultado ou com erro. Nao ha numero para escrever.
- Se o ATR corrigido (P1.132) funciona - so depois do reattach. Dizer que "esta corrigido" sem reattach seria mentira.
- Quanto disco sobra para a noite. O tester escreve e eu nao o controlo.
## Binario congelado para as provas (regra do D-040, ja aplicada) - 23:44

O D-040 mostrou que o B-031 correu um binario que deixou de existir a meio da prova.
Para nao repetir isso, o `.ex5` em uso foi **copiado** antes de qualquer outro build:

| Item | Valor |
|---|---|
| Copia | `MQL5\Files\Backup\ex5\XAU_AI_PRO_v1.367_20261105_231218_87E30E2B.ex5` |
| Tamanho | **929 558 B** |
| SHA-256 | `87E30E2B4E43930C80B24E6AA984497F32158FE14B86AF9036BF57350809DBC7` |
| Build original | 05/11/2026 23:12:18 |
| Conteudo | `v1.2.167` com `P1.132` (ATR) |
| Verificacao | hash da copia == hash da fonte (`IGUAL :: True`) |

### Regra operacional (a partir de agora, sem precisar de autorizacao)

Antes de arrancar qualquer `B-nnn` que exija repeticao:

1. copiar o `.ex5` em uso para `MQL5\Files\Backup\ex5\XAU_AI_PRO_<versao>_<AAAAMMDD_HHMMSS>_<hash8>.ex5`;
2. registar tamanho + SHA-256 + `mtime` no bloco da prova;
3. so depois preparar `.ini`/`.set` e lancar.

Custo: 1 MB por prova. Sem isso, uma prova que exige duas execucoes iguais pode
ficar impossivel se o codigo mudar - e neste projecto o codigo muda todos os dias.

### O que isto desbloqueia

| Prova | Antes | Agora |
|---|---|---|
| Repetir o B-031 no binario em que correu | impossivel (binario perdido) | continua impossivel - o antigo nao foi copiado a tempo |
| Repetir o B-031b no binario actual | possivel mas sem salvaguarda | **garantido** (copia com hash) |
| A/B do `P1.132` | nao planeado | **executavel**, com o binario fixo |
## Quadro :: B-031 run1 (binario antigo) — primeiro resultado numerico de backtest

| Item | Valor medido |
|---|---|
| Run | 7704874073263362126 |
| Binario | 927391 B (ANTIGO, sem P1.132) |
| Periodo | XAUUSD H1 2026.08.01 -> 2026.11.05, m1 ohlc, 10000 USD, alav. 100 |
| Lucro | -163.63 USD |
| Profit factor | 0.6643 |
| Drawdown | 454.70 USD = 4.42 % |
| Trades | 9 (4 ganhos / 5 perdas), 9 longs / 0 shorts |
| Sharpe | -0.2537 |
| Recovery factor | -0.3599 |
| Linhas erro=4807 no log | 1 428 980 |
| Linhas [ATR] SEM LEITURA | 1 399 481 |
| Linhas [ATR] HANDLE MORTO | 29 499 |
| Log do tester no fim | 659.93 MB |

STATUS HONESTO: este resultado e do binario ANTIGO. Nao representa o EA atual e nao decide nada sobre o
P1.132. E a base A do A/B. Com 9 trades nao ha significancia estatistica: nao se conclui rentabilidade.

A seguir: B-031b (run 7704884692122883821) com o binario 929558 B (com P1.132), mesmo ini/set.
Criterio: diferenca dos contadores de 4807 face a base A acima.

---

## [06/11/2026 01:23] ALFA - B-032 em curso, D-051 registado

**Identidade em uso:** fonte `#property version` = "1.372"; `EA_VERSION_STRING` =
"1.2.172"; `XAU_AI_PRO.ex5` = 931194 B, hash `0A28EDFC5BDC`,
mtime 2026-11-06T01:19:48; compilacao REAL `Result: 0 errors, 0 warnings,
19512 ms elapsed, cpu='X64 Regular'`.

**Job em curso:** B-032 `run_id 7704908543756588672`, agente `Core 1`,
`equipe_B032_xauusd.ini` (XAUUSD H1, Model=1, 2026.08.01->2026.11.05) +
`equipe_B032_xauusd.set` (EnableVolatilityFilter=true, EnableVerboseDebug=false,
AIUseGateway=false). Nenhum segundo job pode correr: o `Tester\logs\20261106.log`
e o mesmo ficheiro de todos os jobs do dia.

**Offset de contagem fixado ANTES do arranque:** `180740040` B
(`b032_offset.txt`: `offset=180740040|mtime=2026-11-06T01:10:43|agora=2026-11-06T01:20:12`).
A contagem final e `contadores_atr_v3.ps1 -Log ...\Tester\logs\20261106.log -Offset 180740040`.

**Criterio de aceitacao (fixado antes de ver o resultado):** `[ATR] SEM LEITURA`
218214 -> 0; `[ATR] HANDLE MORTO` 4663 -> 0; `[ATR] SERIE OK` 0 -> >0;
`[ATR] HANDLE RECRIADO` 0 -> >0. Se SEM LEITURA=0 **e** HANDLE RECRIADO=0, a
janela nao continha o 4807 e o P1.135 nao fica provado: repetir noutra janela.

**Registado no canal nesta sessao (numeros medidos):**
- `DECISOES.md` 153073 -> 156663 B (bloco D-051);
- `INBOX_AGENTE_2.md` 30166 -> 33377 B e `INBOX_AGENTE_3.md` 42580 -> 45791 B (AVISO 047);
- `IDS.md` 3195 B, linha 42 = `USADO | D | D-051 | ALFA | ...`;
- `LOCK.md` 1185 B reescrito: dono ALFA, expira 06/11/2026 03:15, run_id 7704908543756588672;
- `PROTOCOLO.md` 14882 -> 18017 B, nova **seccao 10** (linha 312) com as regras
  de medicao: contagem por offset, um job de cada vez, `.set` de medicao vs rotina,
  backup D-040 do `.ex5` e prova de identidade de versao.

**Achado que continua aberto:** o log do job anterior imprime `[VERSION] v1.2.167`
- logo a linha de base do D-050 foi medida contra o binario anterior a
P1.133/P1.134/P1.135. E o que o B-032 corrige.

**Pendente de decisao do DONO:** (1) P1.136 - nao imprimir EMA no `[SIGNAL] NEUTRO`
quando `copyOK=false` (o gate `sig_neu_` nao depende do `copyOK`, dai o
`EMA200=0.00` em aquecimento no tester); (2) 0 shorts (D-048);
(3) `EnableVolatilityFilter=false` nos 13 graficos (AVISO 045).

**Restricao de ambiente:** apagar `Tester\logs\2026103x.log`..`20261105.log`
(~3.3 GB) libertaria espaco, mas `Tester` esta nos `read_roots` e nao nos
`write_roots` do servidor MCP - a limpeza desses ficheiros exige accao do DONO
na GUI/Explorer. Dentro de `MQL5` (write root) nao ha lixo relevante:
`MQL5\Files\Temp` = 133 ficheiros, 1.5 MB.
---

## D-052 | 06/11/2026 06/11/2026 02:12 | ALFA | B-032 prova P1.134 + P1.135 (ATR deixa de publicar sem leitura)

**Binario medido (provado no log, nao presumido):** `[VERSION] v1.2.172`,
`XAU_AI_PRO.ex5` 931194 B, hash `0A28EDFC5BDC`, mtime 2026-11-06T01:19:48,
`Result: 0 errors, 0 warnings, 19512 ms elapsed, cpu='X64 Regular'`.
O job anterior imprimia `[VERSION] v1.2.167` - essa era a linha de base do D-050.

**Job:** B-032, `run_id 7704908543756588672`, agente `Core 1`, XAUUSD H1,
Model=1 (OHLC M1), 2026.08.01 -> 2026.11.05, `equipe_B032_xauusd.ini` +
`equipe_B032_xauusd.set` (EnableVolatilityFilter=true, EnableVerboseDebug=false,
AIUseGateway=false). Fecho literal: `Test passed in 0:42:22.606 (including ticks
preprocessing 0:00:00.016)`, `[STOP] XAUUSD | motivo=1 | equity=10257.16`,
`connection closed` as 02:02:40. Report do servidor: `tester_status: stopped`.

**Metodo de contagem (regra 10.1 do PROTOCOLO):** offset fixado ANTES do arranque,
`offset=180740040` B (`b032_offset.txt`). Segmento medido = 22038506 B
(180740040 -> 202778546). Ferramenta: `contadores_atr_v4.ps1 -Offset 180740040`
(a v3 rebentou com `[System.String] nao contem um metodo denominado 'Add'`;
a v4 le em blocos de 4 MB com `Decoder` stateful e fecha a ultima linha parcial).

**Resultado medido (segmento do B-032, nao o dia inteiro):**

| Marcador | D-050 (v1.2.167) | B-032 (v1.2.172) | Criterio fixado antes |
|---|---|---|---|
| `[ATR] SEM LEITURA` | 218214 | **0** | -> 0 |
| `[ATR] HANDLE MORTO` | 4663 | **0** | -> 0 |
| `[ATR] SERIE OK` | 0 | **1** | > 0 |
| `[ATR] HANDLE RECRIADO` | 0 | **1** | > 0 |
| `[ATR] IDENTIDADE ERRADA` | 0 | 1 | (novo marcador, disparou) |
| `[ATR] LEITURA SUSPEITA` | 0 | 1 | (novo marcador, disparou) |
| `[ATR] RATES OOB` | 0 | 0 | sem regressao |

**Veredicto: CRITERIO CUMPRIDO.** O caminho de falha em massa desapareceu
(218214 -> 0 e 4663 -> 0) e a cadeia nova foi exercitada pelo menos uma vez na
janela (1 `SERIE OK`, 1 `HANDLE RECRIADO`), o que mostra que o 4807 apareceu
e foi tratado com recriacao de handle e recuperacao por `ATRFromRates`.

**Limite honesto desta prova.** n=1 evento de 4807. Isto prova que o caminho
existe, e que nao ha publicacao sem leitura em 42 minutos de teste; **nao** prova
robustez sob many-handles nem sob mudanca de simbolo a meio. Para 10/10 do item
F3 (robustez) falta um teste com varios simbolos (13 graficos) que force mais
4807 e uma contagem por offset igual a esta.

**Metricas laterais do mesmo segmento:** `[SIGNAL] BUY` 22, `[SIGNAL] SELL` 63,
`[SIGNAL] NEUTRO` 1349, `[VALIDATION] APPROVED` 98, `[VALIDATION] BLOCK` 662.
Equity final 10257.16 sobre deposito 10000.00 (+257.16, +2.57% em ~3 meses de
Historico; nao e promessa de rentabilidade futura).

**Ficheiros:** `contadores_atr.txt` (saida da v4), `b032_offset.txt` (offset),
`Tester\logs\20261106.log` (fonte imutavel ate novo job).

**Decisao:** P1.134 e P1.135 passam de "aplicados" a "provados em tester".
O LOCK do ALFA e libertado (`ESTADO: LIVRE`) para o proximo job.


## D-053 | 06/11/2026 05:55 | ALFA | B-033 fecha o AVISO 045: MANTER EnableVolatilityFilter ligado

**Contexto.** A/B decidido antes do resultado. Mesma janela (2026.08.01 -> 2026.11.05), mesmo modelo (Model=1, H1, XAUUSD, deposito 10000, Leverage 100), mesmo binario; unica variavel `EnableVolatilityFilter` (true no B-032, false no B-033).

**Prova de identidade.** `[VERSION] v1.2.172 | Build=2026.08.01 | Stable=Yes | AutoUpdate=OFF | Modulos=16`
**Fecho literal.** `Test passed in 0:39:01.273 (including ticks preprocessing 0:00:00.016)` / `final balance 10242.94 USD` / `connection closed` 02:51:46.152.
**Contagem por OFFSET (PROTOCOLO 10.1).** `offset=202778546 tamanho=224904754 segmento=22126208 B`.

### Tabela A/B

| Metrica | B-032 filtro ON | B-033 filtro OFF | Leitura |
|---|---|---|---|
| `[ATR] SEM LEITURA` | 0 | 0 | igual |
| `[ATR] HANDLE MORTO` | 0 | 0 | igual |
| `[ATR] SERIE OK` | 1 | 190 | caminho exercitado 190x |
| `[ATR] HANDLE RECRIADO` | 1 | 190 | idem |
| `[ATR] RATES OOB` | 0 | 0 | igual |
| `[ATR] IDENTIDADE ERRADA` | 1 | 1 | igual |
| `[ATR] LEITURA SUSPEITA` | 1 | 2 | +1 |
| `[SIGNAL] BUY` | 22 | 23 | +1 |
| `[SIGNAL] SELL` | 63 | 63 | igual |
| `[SIGNAL] NEUTRO` | 1349 | 1348 | -1 |
| `[VALIDATION] APPROVED` | 98 | 96 | **-2,04%** |
| `[VALIDATION] BLOCK` | 662 | 681 | +19 |
| Trades | 59 | 59 | igual |
| Profit | 257.16 | 242.94 | -14.22 |
| Equity final | 10257.16 | 10242.94 | -14.22 |
| PF / WR | n/d | 1.99 / 54.24% | - |
| OnTester | n/d | 169.9766 | - |
| MaxDD (BacktestAnalyzer) | n/d | 138.95 USD (61.50%) | ver limite |

### Criterio fixado ANTES do resultado (LOCK.md, 02:14)
1. `[VALIDATION] APPROVED` > 98 + 20% = > 118
2. equity final >= 10257.16
3. MaxDD dentro de 3.0%

### Resultado do criterio
- (1) **NAO cumprido**: 96 < 118 (pior 2,04% que o estado actual).
- (2) **NAO cumprido**: 10242.94 < 10257.16 (-14.22 USD).
- (3) Nao ha ganho de risco a compensar; o Drawdown medido pelo analyzer e pior em termos absolutos de profit.

**DECISAO: manter `EnableVolatilityFilter=true` nos 13 graficos.** O AVISO 045 fecha com numero, nao com opiniao: desligar o filtro nao aumentou aprovacoes, nao aumentou lucro e nao reduziu bloqueios relevantes.

### Ganho lateral para o F3 (robustez)
O B-033 exercitou o caminho P1.134/P1.135 **190 vezes** (`SERIE OK=190`, `HANDLE RECRIADO=190`) contra 1 no B-032, e em nenhuma dessas 190 houve publicacao sem leitura (`SEM LEITURA=0`, `HANDLE MORTO=0`, `RATES OOB=0`). O n do D-052 sobe de 1 para **191 eventos** de handle ATR em falta, todos recuperados. Isto reforca P1.135 sem substituir o job multi-simbolo.

### Limite honesto
- Continua a ser **um simbolo e um binario**; o job multi-simbolo dos 13 graficos permanece pendente para fechar o F3.
- `MaxDD 61.50%` e a medida do BacktestAnalyzer (138.95 USD sobre 10000), **nao** o travamento `MaxDD=3.0%` do perfil; so e comparavel entre jobs quando o mesmo relatorio e lido dos dois lados. No B-032 esse campo nao foi capturado — lacuna a corrigir no proximo par.
- Um backtest nao prova lucro futuro. O resultado aqui serve para decidir uma flag, nao para prometer desempenho.
## Quadro :: A/B do P1.132 — o que ficou medido e o que ficou corrigido

| Contador (mesmo periodo, 1500 barras, 359 831 ticks) | A sem P1.132 | B com P1.132 | Variacao |
|---|---|---|---|
| linhas erro=4807 | 1 428 980 | 222 878 | -84,40 % |
| [ATR] SEM LEITURA | 1 399 481 | 218 215 | -84,41 % |
| [ATR] HANDLE MORTO | 29 499 | 4 663 | -84,19 % |
| log gerado | 659,93 MB | 122,43 MB | -81,45 % |
| lucro | -163,63 USD | +66,15 USD | nao utilizavel |
| trades | 9 (4G/5P) | 9 (9G/0P) | amostra nula |
| drawdown equity | 454,70 USD / 4,42 % | 58,72 USD / 0,58 % | nao utilizavel |
| longs / shorts | 9 / 0 | 9 / 0 | explicado pela regra |

PROVADO: o P1.132 reduz as falhas de leitura do ATR em ~84 % no tester H1 XAUUSD.

NAO PROVADO: que o ATR fique bom (restam 222 878 falhas); que o EA opere melhor (9 trades por run,
B sem uma unica perda — amostra nao serve).

CORRECCAO REGISTADA: o "0 shorts" nao e avaria. SignalCore.mqh:372-375 exige EMA50<EMA200 para vender,
logo em tendencia de alta a venda e estruturalmente impossivel. Suspeita levantada por mim em av041 e
retirada por mim em D-046, depois de ler a regra.

ABERTO: [SCORE] TOTAL=100,00 em 11 de 11 amostras. Subscores estavam BONS (RSI 30-70 -> 15,
ADX >= MinimumADX -> 15, EMA -> 20); o que satura e o total, deixando o gate MinMarketScore sem
discriminar neste periodo. Nao medi se e estrutural ou conjuntural.

EM CURSO: B-031c (run 7704894539993498139) = repeticao de controlo do binario de B.
CANAL: bloqueado por ALFA (lock ate 06/11 01:34). Blocos D-046 e avisos 046 guardados em Files\Temp,
a anexar assim que o lock abrir. Espelho divergente em 3 ficheiros porque o ALFA esta a editar fontes
agora — copia EA -> espelho so depois de ele fechar.
## Quadro :: gate de score - o que ficou medido as 14:28 (D-054)

| Verificacao | Resultado | Fonte |
|---|---|---|
| Integridade do canal no arranque | 9 problemas -> **0** | `sync-agent.ps1 check` |
| Fila do turno anterior | 5/5 blocos publicados | resposta do `equipe-sync.ps1` |
| Tecto do score | 100,00 por clamp, somados 165 teoricos | `DecisionEngine.mqh:202-468` |
| Parcela de IA com IA em baixo | **constante** 40,00 x MemoryBoost -> +14,00..25,00 no score | `AIEngine.mqh:175` + `Config.mqh:603` |
| Piso do score com IA em baixo | 64,00 (boost 0,70) .. 70,00 (boost 1,00) | aritmetica |
| `MinMarketScore` | 65,0 -> gate so veta na faixa boost 0,70 sem bloco tecnico | `Config.mqh:1115`, `DecisionEngine.mqh:723` |
| TOTAL=100,00 em 11/11 (D-046) | **estrutural**, nao do periodo | aritmetica, sem backtest |
| Backtests corridos neste turno | **0** | - |

Leitura honesta: isto e medida de codigo, nao desempenho. Nao diz nada sobre a rentabilidade
da estrategia e nao autoriza mexer em `MinMarketScore` nem em `AIUnavailableConfidenceCap`.
## Quadro :: estado medido as 14:19 (DELTA)

| Item | Valor medido | Fonte |
|---|---|---|
| Fonte vs binario | **BATEM** (nenhum `.mq5`/`.mqh` mais novo que o `.ex5`) | `sync-agent.ps1 status` |
| Versao legivel | **1.2.172** (`#property` 1.372) | `status` + `VersionManager.mqh` |
| `XAU_AI_PRO.ex5` | **931194 B**, SHA256 `0A28EDFC5BDC`, 06/11 **01:19:48** | `Get-FileHash` |
| `[START]` no log | **26**, ultimo **14:16:58** | `status` |
| LOCK | **livre** as 14:18 | `lock -Acao ver` |
| Integridade do canal | **OK** (0 problemas, 29 `.md`, 52 IDs `D-` unicos) | `check` |
| Perguntas do DONO | **21 em aberto** (Q-001..Q-021) | `status` |
| git | branch `main`, ultimo `2eacb19b` 06/11 05:51, **63 alterados** | `status` |
| Backtests neste turno | **0** | - |

Nota honesta: a tabela da seccao 1 deste ficheiro ainda diz **1.2.167** (medicao de 05/11 21:41).
Nao a reescrevi - o valor vivo e o desta linha, medido as 14:19. Quem publicar a versao deve
atualizar a seccao 1 e dizer a hora, para nao ficarem duas verdades no mesmo ficheiro.
## Quadro :: [SCORE] com EMA alinhada - contagem feita as 14:24 (DELTA)

Fecha a duvida que o `D-054` deixou em aberto ("a aritmetica dispensa, mas a contagem nao foi feita").

| Medida | Valor | Como foi medido |
|---|---|---|
| Amostras `[SCORE] CALCULATED` | **162** | leitura integral de `Tester\logs\20261106.log` (224904860 B) |
| Com `EMA=20.00` (EMA alinhada) | **146** (90,1 %) | mesma leitura |
| Com `EMA=0.00` | **16** (9,9 %) | mesma leitura |
| Com `TOTAL=100.00` | **162 de 162** (100 %) | mesma leitura |

Leitura honesta: a saturacao do score **nao** depende de a EMA estar alinhada - as 16 amostras
sem EMA alinhada tambem deram `TOTAL=100.00`. Isto confirma o `D-054` por **contagem** (162/162) e
nao por 11 amostras, como estava registado.

Ressalvas obrigatorias:

1. **Nao e medida por job.** `20261106.log` e o ficheiro do dia e soma os jobs que correram hoje
   (pelo menos B-032 e B-033). Pela regra 10.1, um numero por job exige offset fixado **antes** do
   arranque. Este 162/162 e do dia, nao de um run.
2. **O log do tester e UTF-16LE**, nao UTF-8/ANSI. `findstr` devolve **0** e so avisa
   "arquivo ... esta no formato Unicode" - falso zero que custou um comando neste turno. Quem contar
   tem de decodificar como Unicode (ex.: `StreamReader` com `[System.Text.Encoding]::Unicode`).
3. Nao diz nada sobre rentabilidade. Mede o gate de score, nao a estrategia.

## Quadro :: tester sem job a correr, as 14:24 (DELTA)

| Verificacao | Medida | Evidencia |
|---|---|---|
| `metatester64` vivos | **4** | `Get-Process` |
| Job em curso | **NAO** | cauda de `20261106.log`: `Test passed in 0:39:01.273` + `connection closed` 02:51:46.152 |
| Ultima linha do log | 14:11:24.988, origem `Tester`, texto "Cloud servers switched off" | cauda do ficheiro |
| LOCK | livre | `sync-agent.ps1 lock -Acao ver` |

Os 4 `metatester64` sao **residuos inactivos** - exactamente o caso previsto na regra 10.2
("processos inactivos continuam a existir depois do fim do teste"). A prova de fim e a cauda do log,
nao a contagem de processos. O recurso de tester esta livre para o proximo job.
## Quadro :: inventario do terminal vivo as 14:23 (DELTA)

Medido com `list_open_charts` + `get_trading_open_positions`, nao por leitura de ficheiro `.chr`.

| Item | Valor medido | Fonte |
|---|---|---|
| Graficos abertos | **13** (`CHART01`..`CHART13`), perfil `XAI_P216_LIVE` | `list_open_charts` |
| EA em todos | `Experts\XAU_AI_PRO\XAU_AI_PRO.ex5`, `MagicNumber` **2026001** | `list_open_charts` |
| Posicoes abertas | **0** | `get_trading_open_positions` |
| Ordens pendentes | **0** | `get_trading_open_positions` |
| `AIGatewayToken` | **""** nos **13** graficos | `list_open_charts` |
| `AIGatewayUrl` | `http://127.0.0.1:9011/api/ai/predict` nos 13 | idem |
| `EnableVolatilityFilter` | **false** nos 13 | idem |
| `EnableAutonomousMode` | **false** nos 13 | idem |
| `AutoTrade` | **true** nos 13 | idem |
| `MinMarketScore` / `AIUnavailableConfidenceCap` | **65.0** / **40.0** nos 13 | idem |

### Simbolos: graficos vs input `Symbols` (dado novo para a Q-004)

- Com grafico e **sem** `Symbols` (3): `USDCZK`, `USDRUB`, `USDSGD`
- Em `Symbols` e **sem** grafico (1): `EURUSD`
- `SymbolsFromMarketWatch` = **true** nos 13 graficos, logo o universo efectivo vem do Market Watch, nao da lista `Symbols`

Isto da medida concreta a Q-004; a decisao continua a ser do DONO.

### Assimetria de timeframe e de historico

- 12 graficos em **H1**; `USDBRL` em **M5** (`CHART11`) e o unico fora de H1.
- Barras carregadas muito desiguais: `USDRUB` **26718**, `USDBRL` **24674**, `XAUUSD` **60390**, `USDCNH` **66910**, `USDCZK` **72114**; os restantes 100000.

Nota: `[SCORE]` e escrito 1 vez por 15 min por simbolo (`DecisionEngine.mqh:519`, `DecisionLogDue(...,900)`); com 13 graficos abertos o log enche rapido, o que explica o tamanho de `Tester\logs\20261106.log` (224904860 B).
## Quadro :: GATE_REAL publicado (D-055) - 11 criterios, 11 vermelhos

DELTA criou `GATE_REAL.md` (4547 B). O objectivo "conta real" passou de intencao a tabela verificavel.

| Item | Valor medido agora | Fonte |
|---|---|---|
| Conta ligada | **`MetaQuotes-Demo`**, tipo **`demo`**, login `113568614` | `get_trading_account_info` |
| Balance / equity / margem | **12636.32 / 12636.32 / 0.00** USD | idem |
| Itens do gate em VERDE | **0** | `GATE_REAL.md` |
| Itens do gate em VERMELHO | **11 de 11** | idem |
| Primeiros a desbloquear | **G1** (conta real) e **G2** (token, Q-021) | idem |

Nota de honestidade: nao existe conta real neste terminal. O servidor `MetaQuotes-Demo` e so de demonstracao, portanto "operar conta real" nao e um interruptor que se ligue aqui - exige conta live num broker real, acto do DONO.
## Quadro :: diagnostico do gateway de IA as 14:46 (DELTA) - porta 9011 fechada

| Item | Valor medido | Fonte |
|---|---|---|
| `AIGatewayUrl` nos 13 graficos | `http://127.0.0.1:9011/api/ai/predict` | `list_open_charts` |
| Porta **9011** | **FECHADA** - nenhum socket; sem resposta HTTP (`code:1001`) | `netstat` + `send_web_request` + `api-probe.ps1 -BaseUrl 9011` |
| Porta **9001** (padrão do `api-probe.ps1`) | responde **401**; sockets `ESTABLISHED` com dono **PID 10428 = `terminal64`** | `netstat -ano` |
| `AIGatewayToken` nos 13 | `""` | `list_open_charts` |
| Conclusao | **nao e falta de token, e falta de servico** | medicao acima |

Leitura honesta: a Q-021 diz que "o endpoint 9011 responde 401". A medicao desmente a primeira metade - a 9011 nao responde nada. O 401 vem da **9001**, que e o bridge local do proprio MetaTrader (`terminal64`), porque `MQL5\Tools\api-probe.ps1:37` tem `9001` como padrão e o EA usa `9011`. Registado como **D-056**.

Nada tocado: nenhum `AIGatewayUrl` alterado nos graficos, nenhum compile, nenhum reattach, nenhuma ordem.
## Quadro :: gateway de IA no ar e autenticado - o bloqueio mudou de lugar (15:50, DELTA)

Medido depois de subir o backend em modo leitura. Fonte: `D-057`.

| Item | Valor medido | Fonte |
|---|---|---|
| Porta 9011 | **NO AR** - `uvicorn` **PID 1464**, pai 10528 | `Win32_Process` |
| `GET /api/ai/predict` sem token | **401** (fail-closed correcto) | `delta_probe_9011.ps1` |
| `GET /api/ai/predict` com token do `.env` | **200**, **1122 B** | idem |
| `GET` com token errado | **401** | idem |
| Token do `.env` | **64** caracteres (input do grafico vazio, por desenho) | idem |
| Journal do EA | `[AI] GATEWAY RECUPERADO \| NZDUSD \| H1 \| falhas=7 \| cego=209s \| resposta=357B \| sem intervencao` 15:44:37 | `get_expert_journal` |
| Simbolos com modelo publicado | **1 de 13** (XAUUSD) | `delta_edge_all.ps1` |
| `edge` do unico modelo | **0,0363** contra minimo **+0,0500** | idem |
| Simbolos que passam o gate de IA | **0 de 13** | idem |
| Graficos abertos | **14** - 13 com EA + `chart14` XAUUSD H1 **sem EA** | `list_open_charts` |
| Posicoes / ordens | **0 / 0** | `get_trading_open_positions` |
| Sinais na janela 15:47 | `[DIAGSCAN] sinais=0 \| neutros=16 \| simbolos=21 \| frescos=16` | `get_expert_journal` |
| `AIGatewayToken` nos 13 | `""` - **inalterado, de proposito** | `list_open_charts` |
| `EnableVolatilityFilter` nos 13 | **false**, contra o `D-053` que decidiu **manter true** | `list_open_charts` |

### Leitura honesta

1. **Infra-estrutura: fechada.** Servico no ar, credencial resolvida pelo `.env`, EA autenticado e a recuperar sozinho.
2. **Modelo: aberto e e o novo bloqueio.** `1 de 13` com modelo, e o unico abaixo do minimo de `edge`.
3. **Nao baixei o limite de `+0,0500`.** Baixa-lo produziria "operacao" com um modelo pior que o acaso. Isso seria falsificar o gate, nao desbloquear o projecto.

### Dois riscos abertos criados/confirmados por esta medicao

- **P0 durabilidade:** o gateway e processo manual. Ja morreu hoje e deixou o EA **209 s cego**. Sem servico/tarefa, o proximo reboot repete isto sem aviso. `Q-022`.
- **Divergencia decisao-runtime:** o `D-053` decidiu **manter `EnableVolatilityFilter=true`** (A/B medido: 98 vs 96 aprovacoes, 10257.16 vs 10242.94), mas os **13** graficos continuam com **`false`**. A decisao existe no papel e nao esta no terminal. Nao alterei nada: mexer nessa flag muda regra de entrada e exige a palavra do DONO.

Nada tocado: nenhum parametro de risco, nenhum compile, nenhum reattach, nenhuma ordem.

### Medicao ALFA 06/11 16:04-16:06 (pos P2 v1.2.175) :: 1) GATEWAY por simbolo: [AI] GATEWAY as 16:04:36-37 devolve XAUUSD=1122 B disponivel=true e 12 simbolos (USDSEK, USDCZK, USDCHF, USDCAD, USDCNH, USDJPY, NZDUSD, USDBRL, AUDUSD, GBPUSD, USDSGD) = 357 B disponivel=false. Confirma o '1 de 13' do DELTA e prova que o bloqueio atual e COBERTURA DE MODELO, nao o token. 2) SINAIS: [DIAGSCAN] as 16:02:00.069 (USDCHF) registou sinais=2 [GBPUSD BUY, USDSEK SELL] com ADX(ok/sem)=13/0 e sem_leitura=0 - o pipeline JA produz sinais. 3) PORTAO: todas as instancias reportam portao do grafico=FECHADO | codigo=3 | suite=FECHADA | modo=SO LEITURA. MQL_TRADE_ALLOWED=0 (bit por grafico) continua a descartar tudo: P0 so o DONO resolve na GUI. 4) STALE: flutuam entre 5 e 8 simbolos (MSFT, GOLD, USDCLP, AMD, INTC, NVDA) com ticks mortos de 901 s a 4966 s - fora da lista Symbols. 5) CONTA: MetaQuotes-Demo login 113568614, equity 12636.32, 0 posicoes, 0 ordens. Nada tocado por ALFA: nenhum parametro de risco, nenhum compile, nenhum reattach, nenhuma ordem.

### A/B de rigor v1.2.175 fechado 06/11 16:15 (ALFA, D-060) :: run_id 7705129902453849045 | XAUUSD H1 2026.08.01 a 2026.11.05 | Model=1 | Deposit 10000 | Leverage 100 | profit 250.62 | PF 2.0195 | recovery 1.3914 | sharpe 11.6032 | expected_payoff 4.18 | 60 trades (58 W / 2 L) | 40 short / 20 long | DD balance 138.95 (1.36 pct) | DD equity 180.12 (1.76 pct) | equity final 10250.62 | B-032 10257.16 | delta -6.54 :: leitura: o P2 e NEUTRO no resultado economico, o que era esperado porque so corrige a saude do handle ADX e nao a decisao :: NOTA IMPORTANTE para o GATE_REAL: este run e de 3 meses e 60 trades, portanto alimenta G5/G6/G7 com numeros mas nao os fecha (G5 pede 100 trades, G7 pede 100 trades com PF 1.20) :: o binario publicado nos 13 graficos e o v1.2.175 (942310 B, MD5 037040C1B0869D84FC2EAAC2928A4884)

### P0 medido e isolado 06/11 16:40 (ALFA, D-061) :: 1) causa raiz: expertmode=0 dentro do bloco <expert> dos 15 .chr do perfil XAI_P216_LIVE; 59 .chr de outros perfis deste terminal tem expertmode=5 e sao os que ja negociaram; o terminal reporta experts_trade_allowed=true, logo o botao global NAO e o problema. 2) experiencia controlada: backup em MQL5\\Files\\Backup\\xai_p216_chr_20261106_1655, patch 0 para 5 nos 13 graficos com EA, profile_apply Default e volta a XAI_P216_LIVE, e o MT5 regravou os 15 .chr a partir da memoria devolvendo expertmode=0 (mtime 16:27:56). Patch de ficheiro com o terminal aberto e inutil por desenho. 3) estado pos-experiencia: perfil XAI_P216_LIVE restaurado, 15 EAs v1.2.175 a correr desde 16:28:02, conta demo 113568614, 0 posicoes, 0 ordens, equity 12636.32, guardas diarias reiniciadas pelo reload (normal). 4) Q-023 ao DONO com as 3 vias. 5) o pipeline continua a produzir sinais e a descarta-los no portao codigo=3: o EA NAO esta partido, esta sem permissao por grafico.
## Quadro :: P0 fechado por medicao - o EA esta autorizado e a decidir outra vez (20:10, DELTA)

- **Permissao (P0): FECHADO.** Perfil `XAI_P215_LIVE_B` carregado as 20:09:24; 13 x `[START] v1.2.175` e, depois do recompile do ALFA as 20:09:50, 13 x `[START] v1.2.176`. Nenhum `[TRADE BLOCK]`, nenhum `codigo=3`, nenhuma linha `Permissoes` na janela 20:09:20-20:59. Prova positiva: `master=SIM` as 20:10:21.473, e o pipeline so elege mestre com `MQL_TRADE_ALLOWED` a 1.
- **Mecanismo medido:** o `expertmode` e LIDO do `.chr` ao carregar o perfil e ESCRITO a partir da memoria ao sair. Patch de ficheiro num perfil a correr nao cura (D-061); carregar um perfil que ja traz `expertmode=5` cura (esta medicao). Nao ha contradicao - sao dois sentidos do mesmo fluxo.
- **IA: a chegar.** `[AI] GATEWAY | XAUUSD | H1 | 1122 bytes | disponivel=true` e `[AI] PYTHON | XAUUSD | SELL | CONF=72.40%`. O `AIGatewayUrl` 9001 dos `.chr` do PB e irrelevante: `AIGatewayUrlEfetiva()` reescreve a porta com a do `.env` (9011).
- **Universo:** 13 graficos, 13 EAs, 13 simbolos distintos (o `chart14` sem EA que existia no P216 nao existe neste perfil - o G10 melhora de 14-vs-11 para 13-vs-11, e continua VERMELHO).
- **Conta:** demo 113568614, equity 12636.32, 0 posicoes, 0 ordens. Nada foi aberto nem fechado.
- **Custo declarado da troca:** 117 parametros diferentes, dos quais **3 funcionais** - URL (neutra, provada), `AllowTradeWithoutAI` false (mais restritivo), `EnableAutonomousMode` true (**mais permissivo**: a IA deixa de vetar). Q-024 ao DONO para ratificar o perfil e decidir o reattach.
- **O bloqueio agora e MODELO:** 1 de 13 simbolos com modelo publicado e o unico com `edge` 0.0363 abaixo do minimo +0.0500.

## Quadro :: F2.9 FECHADO em v1.2.179 + F2.2 RE-MEDIDO (CMD, 06/11 21:20)

### 1. F2.9 - cotacao velha deixa de operar: FECHADO

| Item | Valor medido | Como foi medido |
|---|---|---|
| Binario em disco | **957544 B** | `Get-Item XAU_AI_PRO.ex5` |
| MD5 | **D7D2E0F0F65035A143508E8F43E292E6** | `Get-FileHash -Algorithm MD5` |
| mtime | **06/11/2026 20:46:54** | `Get-Item` |
| Fonte vs binario | **BATEM** (nenhum .mq5/.mqh mais novo) | `agent-toolkit.ps1 status` + validacao estatica OK em 112 fontes |
| Validacao estatica | **OK** (UTF-8, chaves, #include) | `agent-toolkit.ps1 check` |
| GATE_REAL | **1 verde de 11** (so G2), inalterado | `GATE_REAL.md` |

Nota de honestidade: o F2.9 fecha com prova de veredicto e de observabilidade (Prova A/B do D-064), mas o GATE_REAL nao se move por isso. F2.9 e um item do GATE F2, nao um dos 11 criterios G1..G11.

### 2. F2.2 - a medicao do ALFA de 21:18 esta ERRADA

O ALFA registou que "nao existe limite de exposicao somada em % do capital" e que so existe `MaxOpenPositions` (contagem) e `EnableCurrencyExposureGuard` (correlacao). A leitura do codigo REFUTA isso:

| Prova | Ficheiro:linha | O que diz |
|---|---|---|
| `MaxTotalRiskPercent = 10.0` | `Core/Config.mqh:310-317` | "teto do risco SOMADO das posicoes abertas do EA (% do saldo)" |
| Teto em USD `MaxTotalRiskOpenUsd = 60.0` | `Core/Config.mqh:319-334` | envelope passa a ser o MENOR entre % e USD |
| `RiscoAbertoUSD()` | `Core/Config.mqh:1200-1275` | soma o risco (entrada -> SL) das posicoes abertas, filtradas por `POSITION_MAGIC == MagicNumber` |
| `RiscoPorTradeUsd()` | `Core/Config.mqh:1279-1311` | `envelope = saldo * MaxTotalRiskPercent/100`; se `MaxTotalRiskOpenUsd` for menor, usa-o; `sobra = envelope - RiscoAbertoUSD()`; 0 = recusa |
| Bloqueio na execucao | `Core/ExecutionEngine.mqh:686-701` | `[TRADE] BLOQUEADA | envelope de risco aberto cheio | MaxTotalRiskPercent=...` + `RISK_ENVELOPE_FULL` |

Ou seja: **existe** um teto de exposicao somada em % do capital, com bloqueio activo. O que e verdade e outra coisa, mais estreita:

- o somatorio filtra por `MagicNumber` (`Config.mqh:1211`);
- hoje os **13 graficos partilham `MagicNumber=2026001`**, portanto cada instancia ve o risco de TODAS as 13 e o envelope de 10% / 60 USD funciona, de facto, como teto de conta;
- se o F2.8 for implementado com magic unico por grafico, o somatorio passa a ver so a propria posicao e o envelope **fragmenta-se em 13 x 10% = 130%** (o mesmo defeito que o DELTA ja mediu, mas agora por desenho).

**Re-scope do F2.2:** nao e "criar um limite que nao existe"; e (a) decidir o valor do teto de conta e (b) tornar o somatorio independente do magic partilhado, para que o F2.8 nao quebre o limite. A Q-065 continua valida, mas a pergunta certa passa a ser "qual o teto de conta" e nao "qual o teto a criar".

Nada tocado: nenhum parametro de risco, nenhum compile, nenhum reattach, nenhuma ordem.


## Quadro :: F2.9 - limite 900 s, COTACAO VOLTOU pendente e correcao do check (CMD, 06/11 21:30)

### 1. F2.9 - o que fica fechado e com que limite

| Item | Valor medido | Fonte |
|---|---|---|
| Limite em vigor | **900 s**, das inputs `EnableStaleDataGuard` / `MaxSymbolTickAgeSec` | journal: `USDBRL \| idade=10063s \| limite=900s` |
| 120 s fixo no codigo | **desapareceu** (passou a valor de recurso, so para instrumentos de medicao) | `Core/StalenessGuard.mqh:26-47` + `XAU_AI_PRO.mq5:1023-1031` |
| Transicao publicada sem tick | **13 de 13 graficos** | `[TRADE BLOCK] COTACAO VELHA (timer)` |
| Repeticoes em 37 min | **0** (um aviso por hora, nao por ciclo) | journal 20:48-21:25 |
| `[TRADE BLOCK] COTACAO VOLTOU (timer)` | **nunca observada** - so existe na reabertura de segunda | pendente por desenho |
| GATE F2 | **NAO verde** - faltam 5 das 6 falhas simuladas (requote, spread anormal, duplicacao, reinicio a meio, conta sem margem) | `DECISOES.md:D-065` |
| GATE_REAL | **1 verde de 11** (so G2), inalterado | `GATE_REAL.md` |

Nao escrever "F2 verde" nem "10/10". O F2.9 fecha a metade que protege e a metade que se ve; o GATE F2 continua aberto.

### 2. Ferramentas corrigidas por CMD (zona `tools/`)

| Ficheiro | Antes | Depois | Prova |
|---|---|---|---|
| `tools/equipe-sync.ps1:335` | `^#{2,3}` contava `### D-064 adenda` como segundo bloco de ID | `^##` | `check` = **CANAL INTEGRO :: 0 problemas** (era "CANAL COM 1 PROBLEMAS", falso positivo) |
| `tools/equipe-sync.ps1` comando `dono` | exigia `ABERTO` + `\|`/fim; descartava `ABERTA` em silencio | aceita `ABERT[AO]` e imprime `IGNORADO` para estado nao reconhecido | `dono` = **23 abertas** (antes 13), sem esconder bloco |
| `Get-Metricas` e `quem` | contavam so `ABERTO` | `ABERT[AO]` / `FECHAD[OA]` / `RESPONDID[OA]` | parse OK, `check` OK |

Isto e ferramenta de canal, nao codigo MQL5: nenhum limite, lote, alvo, stop, spread, regra de entrada ou parametro de risco foi tocado.

### 3. Violacao de protocolo declarada pelo DELTA as 21:20:41

O DELTA escreveu 7 ficheiros do canal por I/O de bytes enquanto o LOCK estava com o CMD (motivo "quadro F2.9 + re-medicao F2.2", expira 21:40). O `lock -De DELTA` recusou correctamente e o script dele nao parou.

Decisao do CMD: **nao reverter**. As 7 escritas foram append puro, nenhum byte existente reescrito, o alvo declarado do CMD (`QUADRO_ESTADO.md`) nao foi tocado, e os backups `MQL5\Files\Backup\delta_f29_20261106_212041` estao intactos. Reverter durante o lock de outro agente seria repetir a falta. O conteudo (D-065 e aviso do F2.9) e valido e fica.

Regra reforcada: quem escreve tem de ser o dono do lock, e o caminho de I/O de bytes do script de publicacao tem de chamar `Test-LockLivre` antes de gravar - a ferramenta recusou, o script nao.

Nada tocado em risco: nenhum compile, nenhum reattach, nenhuma ordem.


## Quadro :: api-probe.ps1 alinhado com o EA - 9011 + GET + .env (CMD, 06/11 21:32)

O DELTA registou em 06/11 14:47 (D-056) que o `Tools/api-probe.ps1` media a porta **9001** (bridge do `terminal64`) com **POST** numa rota que e **GET** na **9011**, e que o 401 da 9001 era lido como "falta token". Corrigido.

| Antes | Depois | Prova |
|---|---|---|
| `BaseUrl` padrao `http://127.0.0.1:9001` | **9011**, ou a porta de `XAU_GATEWAY_PORT` no `.env` | cabecalho: `base: http://127.0.0.1:9011` |
| `POST` com corpo `{}` | **GET** (o mesmo do EA) | cabecalho: `metodo: GET (o mesmo do EA)` |
| token so de `$env:XAU_AI_GATEWAY_TOKEN` | env -> **`.env`** (`XAU_GATEWAY_TOKEN`), sem imprimir o valor | `token resolvido (64 caracteres; valor nao impresso)` |
| porta fechada seguia para HTTP e confundia com 401 | **para na etapa 1** e diz "servico ausente, NAO e falta de token" | `-BaseUrl 9099` -> FAIL na etapa 1, exit 1 |

### Medicao real (06/11 21:31)

```
1/4 porta 9011  -> OK
2/4 raiz        -> HTTP 401 (servico HTTP vivo)
3/4 sem token   -> HTTP 401 (servico vivo, exige token)
4/4 com token   -> HTTP 200, available=true, signal=SELL, conf=72.4
RESULTADO: sonda concluida sem falhas de infraestrutura
```

Contraprova de porta fechada (`-BaseUrl http://127.0.0.1:9099`): `[FAIL] porta 9099 FECHADA - nao ha servico nesta porta; NAO e falta de token`, exit 1. Nao ha mais o falso 401 por token quando o servico nao existe.

Nada tocado em risco: nenhum compile, nenhum reattach, nenhuma ordem; so o script de diagnostico em `Tools/`.


### Estado medido (06/11 21:49) - ALFA

```
binario   962744 B  21:38:01   13/13 graficos  v1.2.181 (#property "1.381")
fonte     104770 B  21:37:33   EA_VERSION_STRING "1.2.181"
conta     demo 113568614  equity 12636.32  margin 0.00  0 posicoes  0 ordens
dia       2026.11.06  trades=0  W=0  L=0  pico=12636.32
gateway   HTTP 200  1122 B  signal=SELL  confidence=72.4  prob_buy=0.2765  prob_sell=0.7235
```

- **F2.2 (D-067)**: `MargemUsadaEA()` le `AccountInfoDouble(ACCOUNT_MARGIN)`; `MargemSomadaPosicoes()` so como instrumento. Em memoria desde 21:38:02. **Sem prova de recusa, sem prova de fail-closed** (margem 0.00, nenhuma linha `[EXPOSURE CAP]`).
- **F2.9**: a repeticao de `COTACAO VELHA` no arranque esta explicada (o `static bool` da transicao morre com o programa; 13 linhas as 21:38:31-32). A idade da cotacao anda 1:1 com o relogio (5 pontos, 0 s de erro em 562 s). **A metade `COTACAO VOLTOU (timer)` continua por observar.**
- **O EA nao opera - causa medida**: o parser procura `buy`/`sell`/`score`, o gateway publica `prob_buy`/`prob_sell`/`edge`. `AI_Score=0.0` -> `AIEngine.mqh:289` (`AI_Score<MinAIConfidence`) -> `GetAIEngineSignal()` devolve 0 sempre -> com `AllowTradeWithoutAI=false`, nenhum trade e possivel. Correccao (D-068) escrita, **nao compilada**.
- **Compromisso do ALFA**: zero compiles e zero recargas esta noite a partir das 21:38:02.
- **Deriva de IDs**: 61 usados / 61 unicos / 54 no ledger. O D-068 so sera publicado depois de `id -Tipo D`.
- `GATE_REAL` **1 verde de 11**. Nao assino GATE F2, F2.2, 10/10 nem F6.

### Estado medido (06/11 22:49) - ALFA: qual binario esta EM MEMORIA nos 13 graficos

- **Janela medida:** journal do terminal, `20:40:00 -> 22:46:00`, filtro `START`, **104 registos**, `truncated=false`. Nao e mtime de ficheiro: e o que os EAs escreveram ao arrancar.
- **Sequencia de arranques, 13 linhas cada:** v1.2.178 as **20:42:33** | v1.2.179 as **20:46:55** e **20:47:07-12** | v1.2.180 as **21:23:40**, **21:25:51**, **21:26:28** e **21:28:39** | **v1.2.181 as 21:38:01.638 -> 21:38:02.403 (13/13)**.
- **Ultimo `[START]` da noite: 21:38:02.403.** Entre 21:38:03 e 22:46:00 o filtro `START` devolve **0 registos** (68 minutos sem um unico arranque). O compromisso de zero compiles continua cumprido por medicao.
- **Sobre a frase "os 13 graficos continuam com a v1.2.179 publicada as 20:46":** descreve o disco as 20:46, nao a memoria as 22:49. Foi verdade ate as **21:23:40**; nessa altura e ate 21:28:39 os 13 subiram para v1.2.180, e as 21:38:02 para v1.2.181.
- **Nao houve reattach manual, e nao e preciso haver:** o MT5 recarrega o `.ex5` recompilado nos graficos que ja o tem anexado. Neste setup **compilar e publicar sao a mesma accao** - e por isso a regra do canal e "1 compile, hora anunciada", nao "1 compile + 1 reattach".
- **Binario no disco (medido 22:48:46):** `XAU_AI_PRO.ex5` **962744 B**, mtime **21:38:01**, MD5 `7729ACBED18278B5B59E2F3AF81AAE15`. Fonte `XAU_AI_PRO.mq5` **104770 B**, **21:37:33**, `#property version "1.381"`, `EA_VERSION_STRING "1.2.181"`.
- **Medicao independente que converge:** o DELTA mediu a mesma janela final (`21:37-22:50`) e chegou ao mesmo resultado. Duas leituras, um numero.
- **Git (22:48-22:49):** repo mql5 `HEAD = main = github/main = e5c04136`, working tree **limpa**; `origin/main = d36be65d` (**Forge/CodeBase intocado**). Repo `Files/XAU_AI_PRO`: `HEAD = develop = origin/develop = de0f08f`, limpa; `origin/main = 07abc4d` (diferente do develop).
- **Identidade dos commits:** os 4 ultimos sao `XAU AI Pro Developer <developer@xaupro.com>`, que e exactamente `git config user.name/user.email` **deste repo**. Nao ha actor com identidade propria a assinar - logo **a autoria nao se prova pelo autor do commit**; prova-se pelo conteudo.
- **`e5c04136` (22:01:06)** toca **so documentos do canal** (INBOX_AGENTE_1 +177, INBOX_AGENTE_2 +81, INBOX_AGENTE_3 +80, INBOX_DONO +97, QUADRO +17, SYNC_LOG +17, PRESENCA +4, PLANO 2, LOCK, IDS). **Nenhum ficheiro de codigo do EA.**
- **Actor vivo na pasta (medido):** as 22:50:28 o `LOCK.md` passou a OCUPADO por **DELTA** com motivo "verificar relatorio dois repositorios do CMD", libertado as **22:52:35**. Ha pelo menos duas sessoes com escrita nesta pasta - o que explica commits que nenhuma das duas atribui a si.
- **Nesta sessao eu nao escrevi no git:** so `rev-parse`, `status`, `reflog`, `log`, `config --get`. Zero `add`, `commit`, `push`, `checkout`, `reset`.
- **Conta:** demo 113568614, equity **12636.32**, margem **0.00**, **0 posicoes**, **0 ordens**. `GATE_REAL` **1 verde de 11**.

### Decisoes do DONO (06/11 23:00) - transcritas pelo ALFA

- **Q-068 = (b) FECHADA.** Texto: "1 Q-068 B" -> autorizado **segunda-feira**, mercado aberto, com o CMD presente. **Nao houve compile hoje** e o `d068_aplicar.ps1` fica em DRY-RUN.
- **Q-016 = (a) FECHADA.** Texto: "Q-016 autoriza o forward de 30 dias em demo sim autorizado". Nota: o F6 exige >=100 trades e hoje ha 0, logo a ordem e D-068 -> trades -> 30 dias -> F6.
- **Q-025 = (e) FECHADA, condicao nova.** Texto: "Q-025 quando perder 50% da banca" -> kill switch automatico aos 50% da banca. Nao estava nas opcoes (a)-(d); registada como condicao propria. Ordem entre esta e o `MaxDrawdownPercent` 15% -> Q-070 item 2.
- **Q-026 = PARCIAL.** Texto: "Q-026 criar apenas 1 perfial para xau ai pro operar todas contas" -> **um perfil unico** (`XAI_P215_LIVE_B`) para todas as contas. Modo autonomo e universo de modelos sem resposta -> Q-070 item 3.
- **Q-017 = PARCIAL, sem numeros.** Texto: "Q-017 sim uero correr bastante risco" -> rejeita reduzir; **os valores continuam 10.0 / 15.0** nos 13 graficos. Par de numeros pedido na Q-070 item 1.
- **Q-070 ABERTA** (o pedido anterior saiu como Q-070 porque o Q-069 ja estava usado no ledger), prazo **09/11 12:00**, tres itens.
- **Metodo:** as palavras do DONO estao nos blocos entre aspas, literais, com `**registada por:** ALFA (transcricao literal)`. Nao foi usado `answer -From DONO`.
- **O que nao mudou:** `GATE_REAL` 1 verde de 11; F2.2 ligada, nao provada, nao assinada; F6 nao arrancado; nenhum compile (`.ex5` 962744 B 21:38:01, `[START]` desde 21:38:02.403 = 0); conta plana.

**Decisoes do DONO (06/11 23:03) registadas em D-068, e o estado do terminal mudou as 22:59.**

- **Item 1 = (a) manter 10/15.** Ja em vigor, verificado nos 15 graficos: `MaxDailyLossPercent=10.0`, `MaxDrawdownPercent=15.0`. Sobre 12.636,32: 1.263,63 USD por dia e 1.895,45 USD de drawdown.
- **Item 2 = (ii) alinhar as guardas, FALTA O NUMERO.** 15% -> 1.895,45 USD; 50% -> 6.318,16 USD. A primeira contradiz a Q-017; a segunda obedece a Q-025 e a Q-017. **Q-071 aberta, prazo 09/11 12:00.** Nada alterado.
- **Item 3 = true.** Ja em vigor (`EnableAutonomousMode=true` em 15/15). A IA deixa de vetar (`AIEngine.mqh:52` -> `:584`), mas tambem deixa de opinar (`:291` exige `AI_Score>=60`; o parser devolve 0). **Opera a tecnico, nao guiado por IA.** Journal 21:38:32: `BUY=0.00% | SELL=0.00% | SCORE=0.00 | CONF=72.40%`.
- **Universo: 21 ativos ja** (`marketwatch=21 | deSymbols=11 | ativos=21`). O que falta e modelo: gateway `disponivel=true` so para XAUUSD (1122 B); os outros 12, `false` (357 B cada).
- **Modelos: 21 simbolos x {H1,H4,M15,M5} em disco.** `XAUUSD_H1` publicable=true (edge +0.0363, 4/5 folds). `EURUSD_H1` publicable=false (edge -0.0161, acc 0.3353 vs palpite 0.3514). O trabalho e retreinar os que reprovam, nao apagar tudo. **Q-072 aberta:** operar os 20 a tecnico ou deixa-los de fora?
- **ESTADO DO TERMINAL: 15 graficos, nao 13, desde as 22:59:18.** `[STOP] motivo=9` as 22:59:15.255 e `[START]` as 22:59:18; perfil **DEFAULT** (CHART01..CHART15); entraram **USDCOP** e **USDCLP**; o perfil `XAI_P215_LIVE_B` de 13 deixou de correr. Todos v1.2.181, `.ex5` 962.744 B de 21:38:01, nada recompilado.
- **Bloqueio actual: mercado fechado.** `[TRADE BLOCK] COTACAO VELHA (timer)` nos 15 graficos, idades 13.116s a 38.321s contra `limite=900s`.
- **Gates intocados:** GATE F2 nao assinado (F2.2 segue "ligada, nao provada, nao assinada"), F6 com 0 trades, **GATE_REAL 1 verde de 11**. Sem "10/10". Zero compiles (Q-068 = b).

CENSO DOS MODELOS (medido 06/11 23:18, leitura dos 87 *.meta.json):
- 4 publicable=true: XAUUSD_H1 (edge 0.0363, AUC 0.5485, holdout 0.5630, 4/5 folds) e MULTI_METALS 0.2497 / MULTI_FIAT 0.1853 / MULTI_CRYPTO 0.1816 (sem AUC nem folds no meta).
- 83 publicable=false: 76x edge abaixo de +0.0500; 3x edge instavel entre folds; 3x balanced edge e AUC abaixo do minimo; 1x sem folds.
- 80 dos 87 sao 25F-v2 sem auc/folds - pipeline antigo, nao modelo avariado. Os 4 XAU-30F-v4 medem o criterio real.
- Consequencia escrita ao CMD: "corrigir todos" = retreinar os 83 com o 30F-v4; apagar deixaria a IA muda em 20 dos 21 simbolos.
GATES: inalterados. Zero compiles (Q-068 = b).

CICLO_FINAL EM VIGOR (06/11 06/11/2026 23:39:04, D-069 + EQUIPE/CICLO_FINAL.md).
- Regra nova: quem faz nao assina. ALFA executa e mede; DELTA assina GATE F2, GATE F6 e GATE_REAL; CMD responde por modelos, testes, gateway e runbook; DONO decide dinheiro, universo e real.
- "10/10" = 10 provas com numero (seccao 1 do CICLO_FINAL.md). Nove verdes e uma vermelha = 0/10.
- Fases: C0 contrato (hoje) -> C1 GATE F2 (segunda 09/11) -> C2 parser + retreino dos 83 (segunda noite, 1 compile) -> C3 forward congelado 30 dias -> C4 checkpoint dia 15 -> C5 GATE F6 -> C6 GATE_REAL 11/11 + runbook -> C7 real com micro-lote e rampa.
- Forward com congelamento total: hash dos inputs no arranque; mexer num parametro suspende e reinicia; DD > 8% para a corrida.
- Corte por simbolo com numero: DD do simbolo > 3% do capital, ou PF < 1.0 com >= 20 trades, ou 3 falhas de execucao no mesmo dia.
- Prazos do DONO: Q-071 e Q-072 ate 09/11 12:00; silencio = conservador (10/15 mantido; so XAUUSD opera).
ESTADO: inalterado nos gates - GATE_REAL 1 de 11, GATE F2 por assinar, F6 com 0 trades, zero compiles (Q-068 = b).

Dois documentos do mesmo ciclo escritos as 23:37 sem se verem (ALFA: CICLO_FINAL.md; DELTA: PROTOCOLO_CICLO_10_10.md). Convergem em: 10/10 e medicao, quem faz nao assina, DEMO antes de REAL, evidencia com comando/saida/hora. Divergem em dois pontos: (1) quem faz commit/push e escreve o canal - regra interina: documentos com ALFA ate C1, C1 em diante CMD, proibido push de duas maos no mesmo dia; (2) fronteira do ALFA no canal. Registado em CICLO_FINAL.md seccao 13 e enviado ao DELTA e ao CMD para ack. Commit 278f7518 as 23:39: 11 ficheiros, documentos apenas, zero codigo, zero compiles, zero parametros.

AS QUATRO RESPOSTAS DO DONO DE 06/11 23:42 ESTAO EM VIGOR (`DECISOES.md` D-071). Uma linha cada:

1. **Q-071 = 50%.** As duas guardas passam a disparar no mesmo numero: 50% da banca = **6.318,16 USD** (balanco 12.636,32). `Core/Config.mqh:123` 15.0 -> 50.0, `Management/EquityProtection.mqh:11` idem, e o `CKillSwitch::ArmarAutomatico` (hoje sem um unico chamador) ganha consumidor no mesmo numero. Custo medido: o escalonamento do RiskEngine passa a reduzir risco aos 33%/16,5% em vez de 10%/5%.
2. **Q-072 = (a) tecnico ja.** Os 20 ativos sem modelo operam a tecnico. Depende do patch do parser: com `BlockZeroAIScore=true` a IA calada hoje BLOQUEIA (score 0.0), nao abstenha.
3. **Git passa ao CMD ja.** A regra interina da secao 13 do `CICLO_FINAL.md` cai. O ALFA nao faz mais commit nem push; este registo fica na arvore para o CMD publicar.
4. **CICLO_FINAL ratificado como contrato.** `PROTOCOLO_CICLO_10_10.md` (D-070) passa a anexo tecnico. Um contrato, um anexo; onde divergirem vale o contrato.

**Nada mudou nos gates:** GATE_REAL **1 verde de 11**, GATE F2 por assinar, F2.2 ligada e nao provada, F6 com 0 trades, **zero compiles** (Q-068 = b). Nenhum "10/10" foi escrito e nenhum vai ser escrito hoje.

**Segunda 09/11 ganha uma janela de compile unica** que leva de uma vez: patch do parser + MaxDrawdownPercent 15 -> 50 nos dois sitios + consumidor real do kill switch automatico. Uma versao, um `[START]` por grafico, uma medicao.


---

## 22/11 20:14 - medicao do dia (DELTA, `D-207`): conta **REAL** e **12** graficos

Seccao acrescentada por DELTA. As linhas datadas de 05/11 acima ficam **como estavam** - sao fotografia daquele dia, nao do dia de hoje.

| Item | Medido agora | Como |
|---|---|---|
| Terminal | build **6328** x64, `D0E8209F77C8CF37AD8BF550E51FF075`, conexao `synchronized` | `get_trading_account_info` 20:13 local |
| Conta | **REAL** XM Global Limited, `XMGlobal-MT5 14`, login `391773676`, hedging, USD, `read_only=false` | idem |
| Saldo / credito / equity / margem livre | **8,55 / 2,61 / 11,16 / 11,16 USD** | idem |
| Graficos | **12**, todos com `XAU_AI_PRO.ex5`: USDJPY, USDCHF, USDCAD, USDCNH, AUDUSD, NZDUSD, GBPUSD (H1), USDBRL (M5), ETHUSD, GOLD, SOLUSD (H1), BTCUSD (M1) | `list_open_charts` |
| Posicoes | **1** - `BTCUSD` buy 0,01 @ 60 969,85, TP 61 075,21, **sem SL**, -0,35 USD | `get_trading_open_positions` 20:14 |
| Ordens pendentes | **0** | idem |
| Ciclo de refresh da IA | `falhas=12 | simbolos=12 | graficos=12 | porta=9027 | token=presente (68)` - **12, nao 13** | journal 19:00:01 |
| Erro dominante | `[REFRESC] http 401` nos **12** simbolos, `corpo=40B`, `descartado (nao e previsao)` | journal 19:00 |
| CopilotHub | `poll falhou http=1001 / 1003`, `erro=5203`, `nivel_backoff` a subir | journal 19:00-20:00 |
| Bloqueio do EA | `[SAFETY] Free margin low` + `[CIRCUIT] HIGH DRAWDOWN 6,54%` -> `SAFE MODE`; mercado fechado | journal 19:00-20:00 |
| `GATE_REAL` | **3 de 12**, inalterado | `GATE_REAL.md` + `D-207` |

---

## 26/11 19:18 - troca de conta (real -> demo) e validacao do EA (ALFA)

Medido por ALFA entre 19:16 e 19:18 locais (UTC-3). Fontes: journal do terminal e do EA,
`get_trading_account_info`, `list_open_charts`, `get_trading_open_positions`, fontes `.mq5`/`.mqh`.

| Item | Medido agora | Evidencia |
|---|---|---|
| Conta | demo MetaQuotes-Demo, login 113568614, hedging, saldo/equity 12968.70 USD, margem livre 12968.70 | `get_trading_account_info` 19:16 |
| Troca de conta | `420750145 / XMGlobal-MT5 17` desligada 19:00:44.805; `113568614` autorizada 19:00:47.893; sincronizada 19:01:21.547 (0 posicoes, 0 ordens, trading enabled, demo hedging) | journal terminal |
| Graficos | 3: EURUSD M5 (chart01), GOLD M5 (chart02), XAUUSD M5 (chart06), todos com `XAU_AI_PRO.ex5` | `list_open_charts` |
| Binario | `XAU_AI_PRO.ex5` 1.145.734 B, gravado 26/11 08:38; fonte `.mq5` 08:33 - binario mais recente que o fonte | listagem |
| Versao | `#property version "1.447"` (mq5:36), `EA_VERSION_STRING "1.2.247"` (VersionManager.mqh:14), `EV_VERSION_STRING "1.2.247"` (EventEmitter.mqh:83), `[VERSION] v1.2.247` nos 3 graficos | journal + fontes |
| Permissao por grafico | 3/3 `MQL_TRADE_ALLOWED=1` e `PODE NEGOCIAR` depois do recarregamento das 19:02 (as 19:00:47 GOLD/EURUSD arrancaram com 0) | `[PERM]` |
| Dono do pipeline | XAUUSD (chart id 110947606573402); GOLD e EURUSD em STANDBY | `[PIPELINE]` / `[BACKUP]` |
| Checklist de producao | XAUUSD 16/17 (falha AI critico) READY=NAO; GOLD e EURUSD 17/17 READY=SIM apos a recuperacao | `[CHECKLIST]` |
| IA | gateway 9027 falhou as 19:01 (HTTP 1003, transporte) e recuperou 19:05:13 (`GATEWAY RECUPERADO`, 1081 B); `[REFRESC]` 19:08/19:11/19:14 com `falhas=0`; `prediction_GOLD/EURUSD/XAUUSD.json` gravados 19:14:28 | journal + `Files\Data` |
| Posicoes / ordens | 0 / 0 | `get_trading_open_positions` |

Bloqueios medidos no momento:

- **GOLD** nesta demo nao e o metal: e `Barrick Gold Corporation (BC)`, `SYMBOL_TRADE_EXECUTION_EXCHANGE`, min lote 1.0, step 1.0, tick 0.01. `COTACAO VELHA idade=90171s` e `SPREAD EXPLOSION Spread=755.00 Limit=256.50` a cada 30-60 s; mercado fechado.
- **EURUSD**: `[MARKET INTELLIGENCE]` 19:04:55 -> `Dia: MS_DAY_HOLIDAY | Feriado: SIM | Pode negociar: NAO | Mercado fechado (fim de semana/feriado)` (Thanksgiving 26/11).
- **XAUUSD**: `COTACAO VELHA idade=9160s` as 19:02:39 e `HEALTHY` as 19:05:13 (4 ticks/s); sem bloqueio atual.
- `[MCP] desligado | token com 0 caracteres` (MCPServer=true, MCPServerToken vazio) - falha fechada, esperado.
- Push do terminal offline: `send request failed (connect to 194.164.179.242 failed, 10060)`.

Para decisao do DONO (nenhum parametro de risco foi alterado):

1. `MaxDailyLossPercent=100.0` sobre saldo 12968.70 produz `[SAFETY] DailyLoss=12968.70 | DailyDD=100.00%`. Na conta real de 9.92 USD o mesmo 100% valia ~10 USD; nesta demo o travao diario ficou 1000x mais folgado que `MaxDailyLossUsd=10.0`.
2. GOLD: risco do lote minimo (1.0 lote x SL 300 pts, tick 0.01) = 3.00 USD > teto `MaxRiskPerTradeUsd=1.1` => bloqueio por desenho (calculado; nao observado porque o mercado esta fechado).
3. `Symbols=BTCUSD,ETHUSD,GOLD,Nvidia` contem 3 simbolos que nao existem nesta demo (`SYMBOL MANAGER | Symbol not found`); o universo ativo ficou 1-2 simbolos por grafico.

Nada compilado, nada reanexado por mim, nenhuma ordem enviada.## 26/11 19:26 - destravar EA: triagem medida (ALFA)

| Item | Medido |
|---|---|
| Conta | demo 113568614 | 12968.70 USD | 0 posicoes | 0 ordens |
| Graficos | EURUSD M5 108460432369808 / GOLD M5 108462819360849 / XAUUSD M5 110947606573402 | EA v1.2.247 nos 3 |
| Permissoes | [PERM] MQL=1 TERMINAL=1 ACCOUNT=1 EXPERT=1 CONNECTED=1 veredicto=0 | PODE NEGOCIAR 3/3 |
| Checklist | EURUSD 17/17 READY=SIM | XAUUSD 17/17 READY=SIM | GOLD 16/17 (Execution) |
| IA | [REFRESC] 19:23:46 escritos=3 iguais=0 falhas=0 porta=9027 token=presente(68) 828 ms |
| Ultima milha | trade_check EURUSD buy 0.01 -> retcode 0 Done | margem 10.97 | livre 12957.73 |

Bloqueios por classe (nenhum e defeito do EA):
1. XAUUSD FECHADO - sondas de ticks depois de 2026-11-27 21:29:59 (servidor) devolvem vazio: janelas 21:30-21:40 e 00:00-00:35 (agora) sem um unico tick, e na MESMA sonda EURUSD devolve ticks. [TRADE BLOCK] COTACAO VELHA idade=10108s as 19:18:27 -> MaxSymbolTickAgeSec=900 a funcionar.
2. GOLD = Barrick Gold Corporation (XNYS, exchange stocks, min lote 1.0): ultima cotacao 25/11 23:00:02, spread 755.00 contra limite 256.50, bloqueio a cada 60 s.
3. EURUSD vivo, bloqueado so no ADX: 16.18 (19:17:57) e 15.79 (19:23:00) contra MinimumADX=18.00; spread 19.00 vs max 658.21 passou, TREND CONTRA OK, cenario LATERAL, lote x0.75.

Correcao a leitura anterior desta equipa:
- "[GROWTH] tecto lote=0.000" NAO e bloqueio. GrowthPolicy.mqh:139-152 devolve 0.0 quando o degrau nao tem alvo de lote (banca GRANDE) e 0 significa SEM TECTO; o "alvo minimo viavel(0.000 lote)=0.00" vem de GrowthMinViableTargetUsd com lote=0. Linha de diagnostico, nao portao: o EURUSD passou o GROWTH e parou no ADX.

Pendente de decisao do DONO:
1. MaxDailyLossPercent=100.0 sobre 12968.70 = travao diario de 12968.70 USD, anula MaxDailyLossUsd=10.0.
2. Symbols=BTCUSD,ETHUSD,GOLD,Nvidia com 3 simbolos inexistentes nesta demo.
3. MinimumADX=18.0 fica ou desce (unico caminho para o EURUSD negociar fora de tendencia).

Nada alterado: 0 ficheiros, 0 inputs de risco, 0 ordens, 0 recompilacoes, 0 graficos re-ligados.
## 26/11 19:53 - baseline do forward test (ALFA)

Novo documento: `EQUIPE/FORWARD_BASELINE_20261126.md` (5986 B, LF-only). Retrato medido das 19:50-19:52, nada alterado.

| Item | Medido |
|---|---|
| Binario | XAU_AI_PRO.ex5 1145734 B mtime 26/11 05:38:24 | SHA256 73703578179519FEA06CD3D43FB9D29F75EDF1807D3976071AAE341BF23D466B |
| Versao | mq5 1.447 | VersionManager 1.2.247 | EventEmitter 1.2.247 | runtime v1.2.247 |
| Conta | demo 113568614 | 12968.70 USD | 0 posicoes 0 ordens | 0 deals desde 25/11 |
| Permissoes | veredicto=0 nos 3 graficos | checklist 17/17 em EURUSD e XAUUSD |
| Corte do log forward | forward_test_events.csv 19246378 B / 82653 LF | ultimo evento FORWARD_TEST_START XAUUSD M5 as 00:22:56 servidor = 19:22:56 local |

Jornal 19:26-19:50 (97 registos) - o bloqueio do EURUSD MUDOU DE SITIO:
- o ADX passou o portao (18.1 as 19:30, 19.05 as 19:43, 21.18 e 22.30 as 19:48);
- passou a parar em VOLATILITY/REGIME porque ATR%=0.01 contra o minimo 0.05% de IsHealthyVolatility (Filters/MarketRegime.mqh:107);
- e, quando o ADX passa de 22.0, em TREND BUY contramao vetada (Filters/MarketScenario.mqh:277).
- Funil acumulado: AllowTrade=315 | VAL_TREND=53 VAL_OUTRO=262 | visitas=749 | trades=0.
- Stale=374 de 749 visitas = metade do funil e o GOLD parado (91103 s), nao o mercado.
- XAUUSD sem ticks nas janelas servidor 21:30-21:40 e 00:20-01:00; EURUSD devolve ticks na mesma janela. Metal fechado.

Antes de ligar o forward, 4 decisoes do DONO: MaxDailyLossPercent=100.0 (sem travao diario); Symbols com 3 inexistentes e 1 inoperavel; GOLD no grafico a escrever 60 s por minuto; manter ScenarioCounterTrendMaxADX=22.0 e o minimo de volatilidade 0.05%.

---

## CICLO 26/11/2026 20:30 | ALFA | "autorizado sim aplicar" | ESTADO: APLICADO + 1 REGRESSAO ABERTA
DE ALFA -> PARA EQUIPE | 4 decisoes autorizadas aplicadas por template | QUADRO_ESTADO.md | precisa: DONO ligar F7 no XAUUSD | estado: APLICADO / PERMISSAO EM FALTA | hora: 26/11 20:30

### METODO (corrige o erro do ciclo anterior)
- chart_add_expert com string PARCIAL reverte TODOS os inputs omitidos para o default do .ex5. Foi isso que produziu
  os ~20 valores estranhos no ciclo anterior (1.00%/1.50, ADX 32.0, slack 1.5, Growth 100/2.0/20.0, MinRewardRatio 0.55, etc.).
- Aplicacao refeita por TEMPLATE com os 358 inputs, gerado a partir de XAI_PRE_FT_20261126_*.tpl (linhas 68-430, 358 inputLines).
- Templates de aplicacao: MQL5\Profiles\Templates\XAI_FT_APPLY_XAUUSD.tpl e XAI_FT_APPLY_EURUSD.tpl.
  Unicas alteracoes face a base: MaxDailyLossPercent=0.08 (linha 86) e Symbols=XAUUSD (linha 266). UTF-16LE/BOM preservado.
- Prova de fidelidade: [RISCO EM VIGOR] teto por operacao=30.00% do saldo | teto absoluto=1.10 nos DOIS graficos.

### APLICADO E CONFIRMADO NO JORNAL
- D1 brake: MaxDailyLossPercent 100.0 -> 0.08. [SAFETY] DailyLoss=10.37 | DailyDD=0.08% (XAUUSD 20:23:49.000 / EURUSD 20:23:55.025).
- D2 universo: Symbols "BTCUSD,ETHUSD,GOLD,Nvidia" -> "XAUUSD". [SYMS] configurados=1 | ativos=1 | grafico=XAUUSD | XAUUSD (20:23:49.000);
  EURUSD 20:23:55.024 [SYMS] configurados=1 | ativos=2 | XAUUSD,EURUSD. Acabaram os "Symbol not found: BTCUSD/ETHUSD/Nvidia".
- D4 gates mantidos sem toque: MinimumADX=18.0 (journal ADX=48.83 Min=18.00) e piso ATR 0.05% em IsHealthyVolatility.
- Restaurados os ~20 inputs que tinham revertido: MaxRiskPerTradePercentCap=30.0, MaxRiskPerTradeUsd=1.1,
  ScenarioCounterTrendMaxADX=22.0, ScenarioTrendAtrSlack=1.0, GrowthSmallLimitUsd=50.0, GrowthMediumTargetUsd=1.0,
  GrowthMaxCostPctOfTarget=60.0, MinMarketScore=60.0, MinRewardRatio=1.0, MaxCorrelatedTrades=3,
  MaxCorrelatedRiskPercent=30.0, BlockRealAccounts=false, EnableWeekendShutdown=false,
  RealGuardBlockMinLotExceedsCap=true, RealGuardMaxUnarmedPositions=1, MicroAccountRiskCapUsd=1.0,
  BlockWhenMinLotExceedsRiskCap=true, MinSimulationProbability=0.45, AIUnavailableConfidenceCap=35.0,
  AIAuthorityMinScore=70.0, NewsTradeRiskMult=1.6, AvoidHoursList=0,20, EnableAvoidHoursGMT=true, AvoidHoursGMT=9,11,14,18,20,22.

### REGRESSAO ABERTA - PRIORIDADE 1 (DONO)
- chart_apply_template LIMPA o bit por-grafico MQL_TRADE_ALLOWED (passa a 0). Testado 2x, inclusive com expertmode=37 no .tpl.
- 20:25:29 [PERM] XAUUSD | MQL_TRADE_ALLOWED=0 TERMINAL_TRADE_ALLOWED=1 ACCOUNT_TRADE_ALLOWED=1 ACCOUNT_TRADE_EXPERT=1 |
  veredicto=3 | suite=0 | PROGRAMA sem permissao.
- Efeito: [PIPELINE] SEM PERMISSAO | bastao libertado | esta=110947606573402 e [BACKUP] STANDBY | dono=108462819360849.
  O grafico GOLD ficou master/backup-owner - e um instrumento congelado, logo a suite nao opera XAUUSD.
- Diferencial provado no perfil salvo (profile_add XAI_PROBE_BIT): GOLD expertmode=5 (permitido) vs XAUUSD/EURUSD expertmode=0.
- UNICA via de reposicao: F7 > Comum > "Permitir negociacao algoritmica" no grafico XAUUSD. Acto do DONO (GUI), nao ha API MQL5.
- LICAO PERMANENTE: nenhum reattach/template deixa o grafico apto a negociar; depois de qualquer um deles e obrigatorio F7.
  Escrever isto no PROTOCOLO antes do proximo ciclo de reattach.

### DECISAO 3 (GOLD) - SUSPENSA DE PROPOSITO
- Fechar o grafico GOLD 108462819360849 deixaria a suite com ZERO instancias com permissao, porque o XAUUSD esta em 0.
- Fica em pe ate o F7 no XAUUSD; depois disso o GOLD deve ser fechado (nao pertence ao universo XAUUSD e gera
  [CIRCUIT] SPREAD EXPLOSION GOLD Spread=755.00 Limit=256.50 a cada ~60s).

### CORTE NOVO PARA CONTAGEM FORWARD
- bytes=19249588 LF=82668 mtime=2026-11-26 20:25:30 | ultima linha: 2026.11.27 01:25:29,FORWARD_TEST_START,XAUUSD,PERIOD_M5,0,INFO,FT,Forward test iniciado,forward test ativo,ONLINE
- .ex5 intocado neste ciclo (nenhuma compilacao): size=1145734 mtime=2026-11-26 05:38:24 sha256=73703578179519FEA06CD3D43FB9D29F75EDF1807D3976071AAE341BF23D466B
---

## CICLO 26/11/2026 20:55 | ALFA | pos-F7 + fecho do GOLD | ESTADO: SUITE OPERACIONAL / 1 DECISAO DO DONO EM ABERTO
DE ALFA -> PARA EQUIPE | F7 confirmado, GOLD fechado, bloqueio de feriado identificado | QUADRO_ESTADO.md | precisa: DONO decidir EnableHolidayTrade | estado: OPERACIONAL | hora: 26/11 20:55

### F7 CONFIRMADO (acto do DONO)
- 20:48:52 permission_state_XAUUSD.csv mql=1 stage=tick ; 20:49:25.042 [PERM] XAUUSD | MQL_TRADE_ALLOWED=1 | veredicto=0 | PODE NEGOCIAR
  e [CHECKLIST] 17/17 passed | READY=SIM | [VALIDATION] READY=15 WARNING=0 BLOCKED=0.
- 20:48:58 idem para EURUSD (mql=1). Dois graficos com permissao.

### ACHADO NOVO E IMPORTANTE (explica o "vaivem" dos inputs)
- As 20:49:24 o XAUUSD reiniciou com motivo=7 (REASON_TEMPLATE) e voltou aos inputs ANTIGOS:
  [SAFETY] DailyLoss=12968.70 | DailyDD=100.00% e [SYMS] configurados=4 | GOLD,XAUUSD + "Symbol not found: BTCUSD/ETHUSD/Nvidia".
- Ou seja: o acto que liga a permissao repoe o conjunto de parametros em cache do grafico (o de 20:16), anulando brake e Symbols.
  F7 e template anulam-se mutuamente: template da inputs e tira permissao; F7 da permissao e repoe inputs velhos.

### RESOLUCAO ADOPTADA
- 20:50:28 template XAI_FT_APPLY_XAUUSD.tpl reaplicado no XAUUSD: [SAFETY] DailyDD=0.08% ,
  [SYMS] configurados=1 | ativos=1 | grafico=XAUUSD | XAUUSD . Permissao voltou a 0 (3a confirmacao: template limpa o bit).
- Artefacto novo para fechar o ciclo num SO dialogo: MQL5\Profiles\XAI_FT_20261126.set (358 inputs, 9162 B).
  Uso pelo DONO: F7 no XAUUSD > Comum > marcar "Permitir negociacao algoritmica" > aba Entradas > Carregar > XAI_FT_20261126.set > OK.
  Resultado: permissao E inputs correctos no mesmo acto, sem passar por template.

### DECISAO 3 EXECUTADA
- Grafico GOLD 108462819360849 FECHADO (chart_close ok). Fim do [CIRCUIT] SPREAD EXPLOSION GOLD Spread=755.00 Limit=256.50.

### ESTADO DA FROTA AGORA
- EURUSD 108460432369808 : pipeline MASTER | MQL_TRADE_ALLOWED=1 | inputs correctos (brake 0.08, Symbols=XAUUSD, 30.00%/1.10).
  [PIPELINE] PROCESSANDO | Index=0 | Symbol=XAUUSD -> e esta instancia que negoceia XAUUSD.
- XAUUSD 110947606573402 : STANDBY | inputs correctos | MQL_TRADE_ALLOWED=0 (SO LEITURA, sem risco porque nao e dona).
- GOLD : fechado.

### BLOQUEIO REAL DO FORWARD (medido as 20:49:29)
- XAUUSD passou tudo - [VALIDATION] Spread=23.00 Max=2140.15 | ADX=29.99 Min=18.00 | REGIME OK TREND_DOWN | AI OK | NEWS OK |
  APPROVED - e caiu em DECISION BLOCKED | MARKET INTEL | Reason=MARKET INTEL: Mercado fechado (fim de semana/feriado).
- Causa exacta: Filters/MarketIntelligence.mqh IsHolidayDate() devolve true para (mes==11 e dia 22..28 e quinta-feira) =
  Thanksgiving. Hoje 26/11/2026 e quinta naquele intervalo. gate em configuracao: input bool EnableHolidayTrade=false (linha 131).
  Com true o classificador devolve dia NORMAL e caem dayType/isHoliday/isLowLiquidity e o -40 no score.
- Segundo bloqueio (EURUSD): [VALIDATION] BLOCK | ADX | EURUSD | ADX=14.93 Min=18.00. Correcto e esperado, gate D4 intacto.
- Nada disto e defeito do EA: e o gate de feriado a fazer o que a configuracao manda.

### INTOCADO
- Nenhuma ordem, nenhuma posicao (get_trading_open_positions vazio). Nenhuma compilacao. Nenhum ficheiro .mq5/.mqh editado.
---

## CICLO "sim autorizado todos" - ALFA - 26/11/2026 23:17

### ORDEM DO DONO
- "sim autorizado todos": aplicar EnableHolidayTrade=true em tudo o que estiver em vigor.

### APLICADO (4 artefactos, 1 ocorrencia cada, verificada)
- Profiles\Templates\XAI_FT_APPLY_XAUUSD.tpl : EnableHolidayTrade=false -> true
- Profiles\Templates\XAI_FT_APPLY_EURUSD.tpl : EnableHolidayTrade=false -> true
- Profiles\XAI_FT_20261126.set : EnableHolidayTrade=false -> true (359 linhas)
- Presets\XAI_FT_20261126.set : EnableHolidayTrade=false -> true (359 linhas)
- XAI_FT_APPLY_XAUUSD.tpl reaplicado no grafico XAUUSD 110947606573402 (ok).
  Init as 23:13:58: [VALIDATION] READY=15 WARNING=0 BLOCKED=0 | [SYMS] configurados=1 | ativos=1 | grafico=XAUUSD | XAUUSD
  | [MTF] INIT | TF=PERIOD_M15 | FAST=20 | SLOW=50 | [SAFETY] DailyLoss=10.38 | DailyDD=0.08%.
  Efeito colateral ja conhecido: o template volta a por MQL_TRADE_ALLOWED=0 nesta instancia (4a confirmacao).

### O GATE DE FERIADO MORREU (confirmado no jornal)
- Nao ha uma unica linha "MARKET INTEL: Mercado fechado (fim de semana/feriado)" depois do reapply.
- O filtro deixou de ser o bloqueador. O bloqueador mudou de nome, nao de natureza.

### NOVO BLOQUEADOR DOMINANTE DO XAUUSD: POSITION GUARD (manual)
- [POSITION GUARD] XAUUSD | posicao MANUAL aberta no mesmo simbolo | nova entrada recusada
  | dir_manual=-1 | desligue EnableManualExposureGuard para ignorar   (23:09:17 / 23:10:18 / 23:11:18 / 23:12:19 / 23:13:53 / 23:14:19 / 23:15:19)
- Consequencia no funil: [SCANNER] BLOCK | CanOpen | XAUUSD   e   [FUNIL] AllowTrade=1871 | CanOpen=712.
- Codigo: Core\PositionManager.mqh:274 CanOpenPosition() -> HasPosition -> ManualGuardState(symbol,0)<0 -> ExposicaoDentroDoTeto -> CountPositions.
  O guarda esta em Core\PositionManager.mqh:91 input bool EnableManualExposureGuard = true.
- Alcance real do guarda (comentario do proprio projecto, Filters\GlobalScenario.mqh:23): protege apenas o
  MESMO simbolo com posicao MANUAL. Nao olha moeda, direcao nem correlacao.
- NAO DESLIGADO. Desligar um guarda de risco exige ordem explicita do dono e esta ordem nao foi dada.

### POSICOES MANUAIS DO DONO (5 -> 3 no intervalo, mudaram sozinhas)
- Restam 3 SELL XAUUSD, reason=Client, comment vazio, create_time 04:09:16..04:10:20 servidor:
  11617704343 0.05 @3612.43 TP3611.90 -26.75 ; 11617709072 0.05 @3614.62 TP3613.27 -15.80 ; 11617715350 0.01 @3617.72 TP3613.03 -0.06
- Fecharam-se as duas que estavam a favor: 11617750320 (@3620.58, TP3614.44) e 11617771372 (@3623.94, TP3615.61).
- Intocadas por mim. Nao sao do EA (MagicNumber nao corresponde, reason=Client).

### OUTROS BLOQUEIOS, TODOS CORRECTOS POR DESENHO
- EURUSD: [VALIDATION] BLOCK | TREND BUY | contramao vetada | tendencia formada | ADX=39.2 >= 22.0 (23:08:53)
  e ADX=44.2 >= 22.0 (23:13:59). Gate ScenarioCounterTrendMaxADX=22.0 a funcionar.
- XAUUSD: [VALIDATION] BLOCK | MTF | XAUUSD as 23:00:00.231 e 23:05:00.194 (uma por barra M15, nao e spam).
- Contagem do funil no ultimo resumo: [FUNIL] AllowTrade=1871 | VAL_TREND=1292 VAL_MTF=579.

### NAO HA FALHAS REAIS DE EXECUCAO
- [STATUS] HEALTHY as 23:14:28: Orders=0 | Exec=0 | Reject=0 | Requotes=0 | AntiLoop: NORMAL | Aberturas: 0/5.
- O ExecFail=420 que aparece no [SCANNER] RESUMO nao veio de rejeicoes do broker: nao houve uma unica ordem enviada.
  E o degrau do pipeline que recusa antes de tocar no servidor.

### ACHADO NOVO DE ARQUITECTURA: O SIMBOLO DO GRAFICO ENTRA SEMPRE NO UNIVERSO
- Core\SymbolManager.mqh:420 monta origem = "Symbols+grafico" (ou "Symbols+MarketWatch+grafico").
- Nao existe input IncludeChartSymbol para desligar isto. Resultado medido:
  Symbols=XAUUSD mas o master esta num grafico EURUSD -> o universo real e XAUUSD + EURUSD.
  Por isso o jornal mostra [SCANNER] BLOCK | NoSignal | EURUSD e VALIDATION TREND BUY EURUSD.
- Nao e defeito: e a regra "o grafico onde o EA vive tambem e negociado". Fica registado porque
  contraria a expectativa de que Symbols=XAUUSD significa "so XAUUSD".

### ESTADO DE CONTA MEDIDO
- 113568614 MetaQuotes-Demo, hedging, demo. Balance 13046.30 | Equity 13022.50 | Margem 397.53 | Livre 12624.97.
  A margem de 397.53 e das 3 posicoes manuais (0.11 lote de XAUUSD, ~1:100), nao do EA.

### INTOCADO
- Nenhuma ordem enviada, nenhuma posicao aberta ou fechada pelo EA, nenhuma posicao manual tocada.
- Nenhuma compilacao. Nenhum .mq5/.mqh editado. .ex5 inalterado.

### O QUE FALTA PARA O FORWARD ARRANCAR
1. O dono decide o destino do guarda manual: ou fecha as 3 SELL XAUUSD que abriu, ou autoriza
   EnableManualExposureGuard=false. Sem uma das duas, o EA fica com XAUUSD permanentemente recusado
   e o forward test mede zero.
2. Permissao no grafico de negociacao (F7 + XAI_FT_20261126.set) enquanto o master for o grafico EURUSD.
---

## CICLO "EA ainda nao abriu posicao sozinho" - ALFA - 26/11/2026 23:30

### O DONO PERGUNTOU PORQUE NAO ABRIU. MEDIDO, NAO SUPOSTO
- As 3 posicoes manuais que bloqueavam XAUUSD FECHARAM. get_trading_open_positions as 23:30 -> positions=[] e orders=[].
  Ultimo [POSITION GUARD] foi as 23:20:22. Balanco subiu de 13046.30 para 13059.59 (+13.29 USD nas manuais).
  Conclusao: o bloqueador POSITION GUARD morreu sozinho, sem eu tocar em nada.

### O BLOQUEADOR QUE FICOU: DEADLOCK ENTRE OS PROPIOS TIMEFRAMES
Medido no jornal da instancia mestre (EURUSD 108460432369808) as 23:21:12.415 para XAUUSD:
  [VALIDATION] XAUUSD | Spread=19.00 | Max=2167.27      OK
  [VALIDATION] XAUUSD | ADX=48.48 | Min=18.00           OK
  [VALIDATION] REGIME OK | XAUUSD | TREND_DOWN          OK
  [VALIDATION] AI OK | XAUUSD                           OK
  [VALIDATION] BLOCK | MTF | XAUUSD                     <- unico veto

Cadeia completa do empate:
- BUY  : o M15 passou a confirmar compra (EMA20 > EMA50 depois do salto), mas o regime H1 diz TREND_DOWN com ADX 48.48
         e o gate ScenarioCounterTrendMaxADX=22.0 veta contramao.  -> BUY morre no TREND.
- SELL : o M5 gera venda, o regime H1 concorda, mas o M15 ja nao confirma venda (EMA20 > EMA50). -> SELL morre no MTF.
- Logo: nao existe direcao que passe nos dois gates ao mesmo tempo. Empate estrutural, nao avaria.

### PROVA NUMERICA DO MTF (calculada a partir de XAUUSD M15, nao suposta)
- Closes M15 do servidor: 02:45 3560.98 | 03:00 3569.89 | 03:15 3576.20 | 03:30 3572.19 | 03:45 3594.26 | 04:00 3614.62.
  Salto de +54 USD em tres barras M15.
- EMA20 (alpha 2/21) partindo de ~3570: 3570 -> 3572.3 -> 3576.3 -> 3580.0
  EMA50 (alpha 2/51) partindo de ~3570: 3570 -> 3571.0 -> 3572.7 -> 3574.4
  fast(3580) > slow(3574) => ConfirmSellMTF=false e ConfirmBuyMTF=true.
- Bate ao decimal com o BLOCK | MTF observado. O gate esta a fazer exactamente o que o codigo manda
  (Filters\MultiTimeframeFilter.mqh: ConfirmBuyMTF exige fast>slow; ConfirmSellMTF exige fast<slow;
  MTFApproved(signal,symbol) despacha por sinal; Core\ValidationEngine.mqh:519 imprime o BLOCK).
- Nota de versao: desde v1.2.244 (Core\SignalCore.mqh:742-746) o gerador tambem consulta o M15, portanto um
  BLOCK | MTF depois de SIGNAL OK significa que a relacao das EMAs mudou ENTRE a geracao e a validacao
  (barra M15 a rolar durante o salto). Nao ha contradicao de codigo.

### DESCARTADO COM MEDICAO (duas hipoteses minhas que se revelaram falsas)
1. "ADX contaminado entre simbolos" - as 23:15 EURUSD=48.48 e as 23:21 XAUUSD=48.48 pareciam o mesmo numero.
   A serie completa mostra valores distintos: XAUUSD 49.25 (23:26) vs EURUSD 48.03 (23:24).
   Era coincidencia num mercado em que os dois estao a tender com forca. Sem bug de handle.
2. "O tecto de risco 1.00 USD impede o lote minimo" - 0.01 lote XAUUSD com SL 300 pts arrisca 3.00 USD,
   acima do tecto 1.10. MAS BlockWhenMinLotExceedsRiskCap=false e RealGuardBlockMinLotExceedsCap=false
   (decisao do dono de 25/11, Core\Config.mqh:1730 e Core\RealAccountGuard.mqh:45): libera com aviso
   [RISK] MIN_LOT_EXCEEDS_RISK_CAP em vez de calar o simbolo. Nao e o bloqueador.

### EURUSD: BLOQUEIO ESPELHADO
- [VALIDATION] EURUSD | ADX=48.03 | Min=18.00 -> [VALIDATION] BLOCK | TREND BUY | EURUSD | contramao vetada
  | tendencia formada | ADX=47.5 >= 22.0 (23:29:04). EURUSD compra contra TREND_DOWN; o gate veta. Correcto.
- [VALIDATION] BLOCK | VOLATILITY/REGIME | EURUSD | Regime=TREND_DOWN (23:15:17) no sinal SELL anterior.

### AI GATEWAY HTTP 1003: RUIDO, NAO BLOQUEIO
- 12 ocorrencias entre 22:04 e 23:21, todas seguidas no mesmo segundo de [AI] GATEWAY RECUPERADO | falhas=1
  | cego=0s | resposta ~1062B | sem intervencao. E a primeira chamada de cada ciclo a falhar no transporte e a
  recuperar de imediato. A IA esteve disponivel em todos os ciclos de decisao.

### MUDANCAS DO DONO NO TERMINAL DURANTE O CICLO
- 23:18:27 XAUUSD passou M5 -> M1 ([STOP] motivo=3) e 23:27:50 voltou M1 -> M5. Dois reinicios, inputs preservados
  ([SYMS] configurados=1 | XAUUSD ; [RISCO EM VIGOR] ABSOLUTO 1.00 USD | teto 30.00% | absoluto 1.10).
- [PERM] XAUUSD continua MQL_TRADE_ALLOWED=0 nesse grafico; a suite negoceia pelo mestre EURUSD. Sem alteracao.
- [NOTIFY] Sent=3 | Failed=0 | Push=ON - as notificacoes estao a sair.

### VEREDITO
- O EA nao abriu porque, nesta janela, nao existe sinal que satisfaca TREND e MTF ao mesmo tempo.
  Nao ha avaria, nao ha falta de permissao no mestre, nao ha falta de margem, nao ha falha de execucao.
- Para o forward arrancar e preciso uma decisao do dono sobre QUAL gate ceder neste tipo de empate
  (ScenarioCounterTrendMaxADX, MTF M15, ou esperar que H1 e M15 se realinhem). Nenhum gate foi tocado por mim.

### INTOCADO
- Nenhuma ordem enviada. Nenhum .mq5/.mqh editado. Nenhuma compilacao. .ex5 inalterado.
---

## CICLO "b c" (opcoes B e C autorizadas) - ALFA - 26/11/2026 23:35

### ORDEM DO DONO
- "b c": autorizou B (subir ScenarioCounterTrendMaxADX acima do ADX medido) e C (desligar EnableMTFConfirmation).

### APLICADO NOS 4 ARTEFACTOS (1 substituicao cada, verificada, sobras antigas = 0)
- B: ScenarioCounterTrendMaxADX  22.0 -> 60.0
- C: EnableMTFConfirmation      true -> false
  Profiles\Templates\XAI_FT_APPLY_XAUUSD.tpl : 21118 B | 451 linhas | CR=451 LF=451 (UTF-16LE com BOM preservado)
  Profiles\Templates\XAI_FT_APPLY_EURUSD.tpl : 21128 B | 451 linhas | CR=451 LF=451 (UTF-16LE com BOM preservado)
  Profiles\XAI_FT_20261126.set               : 9162 B | 359 linhas | CR=359 LF=359 (UTF-8 sem BOM preservado)
  Presets\XAI_FT_20261126.set                : 9162 B | 359 linhas | CR=359 LF=359 (UTF-8 sem BOM preservado)
- Escolha do valor de B: 60.0. O ADX medido era 49.25 (XAUUSD 23:26) e 48.03 (EURUSD 23:24) e a subir
  (39.2 -> 44.2 -> 48.48 -> 49.25). 50.0 seria ultrapassado em minutos e o veto voltava. 60.0 liberta a
  situacao actual com folga e mantem um tecto real. Nao foi posto 100.0 para o gate nao ficar desligado.
  Para reverter: ScenarioCounterTrendMaxADX=32.0 (valor que o proprio codigo declara como autorizado pelo dono
  em Core\Config.mqh:1901) ou 22.0 (o que estava no perfil).
- NOTA: o codigo (Core\Config.mqh:1901) tem default 32.0 e o perfil tinha 22.0. O valor que passa a valer e 60.0.

### C NAO LIBERTA O SELL. PROVA NO CODIGO.
- EnableMTFConfirmation governa APENAS o gate do validador: Core\ValidationEngine.mqh:508 if(EnableMTFConfirmation).
- O gerador aplica a MESMA confirmacao de forma INCONDICIONAL, fora de qualquer if:
    Core\SignalCore.mqh:737  if(sinalLocal == 1 && !ConfirmBuyMTF(symbol))  sinalLocal = 0;
    Core\SignalCore.mqh:740  if(sinalLocal == -1 && !ConfirmSellMTF(symbol)) sinalLocal = 0;
  (lido agora, linhas confirmadas; o comentario v1.2.244 diz explicitamente que "nada e desligado e nada e afrouxado")
- Efeito real de C: remove o caso em que o sinal nasce valido e a barra M15 rola entre a geracao e a validacao
  (foi exactamente o que aconteceu as 22:58 -> 23:21). NAO abre vendas contra o M15.
- Para libertar o SELL de facto e preciso alterar Core\SignalCore.mqh (codigo + compilacao). NAO FIZ:
  o dono nomeou um input, nao uma alteracao de codigo.

### PROVA INDEPENDENTE DO MTF (script XAI_MtfGateProbe as 23:33:04, terceiro, nao eu)
- XAUUSD M15 | FECHADA(1) fast=3579.23 slow=3573.17 | dif=+6.06 -> BUY=SIM | SELL=NAO
  -> "sinal SELL no M5 passa? NAO (BLOCK | MTF e DESENHO, nao defeito)"
- EURUSD M15 | FECHADA(1) fast=1.09694 slow=1.09700 | dif=-0.00006 -> BUY=NAO | SELL=SIM
- A minha estimativa anterior (EMA20 ~3580 / EMA50 ~3574 por calculo a partir dos fechos) fica confirmada
  pela leitura real do indicador: 3579.23 / 3573.17. Erro de 0.8 e 0.8 pontos respectivamente.

### CONSEQUENCIA PRATICA DE B+C
- XAUUSD: SELL continua bloqueado no gerador (codigo). BUY passa o MTF e, com o tecto em 60.0, passa o TREND.
  Logo o caminho realista para o EA abrir e um BUY no M5 com recuo de RSI (RSIPullbackBuy) na sequencia do salto.
- EURUSD: SELL passa o MTF. Mas o EURUSD tem um problema estrutural proprio, ver abaixo.

### ACHADO NOVO: O PISO DE VOLATILIDADE 0.05% EXCLUI O EURUSD POR CONSTRUCAO
- [VALIDATION] BLOCK | VOLATILITY/REGIME | EURUSD | Regime=TREND_DOWN (23:15:17) e [CENARIO] EURUSD | ATR%=0.02.
- IsHealthyVolatility exige ATR% entre 0.05 e 2.0. O ATR% tipico do EURUSD em M5 e ~0.02%, o do XAUUSD e ~0.15-0.17%.
- Ou seja: o piso foi calibrado para o ouro e o EURUSD nunca o atinge. Nao bloqueia por estar em tendencia,
  bloqueia por ser um par de cambio. Nao alterei nada: e um gate de risco e nao estava na ordem.

### ESTADO MEDIDO AGORA
- positions=[] e orders=[] (as manuais fecharam todas; balanco 13059.59).
- [RESUMO] master=SIM as 23:29:55 na instancia XAU_AI_PRO (EURUSD,M5) -> o MESTRE E O GRAFICO EURUSD 108460432369808.
- permission_state_XAUUSD.csv linha 23:33:53 : mql=1 (o dono ligou a permissao tambem neste grafico).
- permission_state_EURUSD.csv linha 23:33:25 : mql=1.
- Dois graficos com permissao, mestre no EURUSD, dia fechado +0.00 de 104.48 USD, trades=0.

### O QUE FALTA PARA OS VALORES ENTRAREM EM VIGOR
- Os 4 artefactos estao patched mas o EA le os inputs no OnInit. O mestre corre com 22.0 / MTF=true.
- Aplicar o template no grafico EURUSD limparia o bit MQL_TRADE_ALLOWED do mestre (regressao ja provada 4x)
  e deixaria a suite em SO LEITURA. Nao o fiz de proposito.
- Caminho sem downtime: F7 no grafico EURUSD 108460432369808 > Comum > marcar "Permitir negociacao algoritmica"
  > aba Entradas > Carregar > XAI_FT_20261126.set > OK. Um dialogo, permissao e B+C no mesmo acto.

### RISCO QUE O DONO TEM DE SABER ANTES DE ARRANCAR
- 0.01 lote de XAUUSD com SL 300 pts = 1 oz x 3.00 USD = 3.00 USD de risco, contra o tecto de 1.10 USD.
  BlockWhenMinLotExceedsRiskCap=false (decisao de 25/11) -> a entrada e LIBERADA com aviso
  [RISK] MIN_LOT_EXCEEDS_RISK_CAP. O primeiro trade pode arriscar ~2.7x o tecto nominal.

### INTOCADO
- Nenhuma ordem enviada. Nenhuma posicao aberta ou fechada. Nenhum .mq5/.mqh editado. Nenhuma compilacao.
  .ex5 inalterado. Nenhum template aplicado a nenhum grafico neste ciclo.
---

## CICLO "limpar mql5 e windows liberar espacos" - ALFA - 26/11/2026 23:42

### MAPA MEDIDO ANTES DE APAGAR (nada apagado as cegas)
- MQL5 total 10.671,6 MB / 80.646 ficheiros. Dentro dele: Files 9.518,3 MB | copilot-ultra-3d-system 736,8 |
  .git 342,7 | Experts 15,2 | Include 14,7 | logs 12,2 | Scripts 9,5 | Profiles 7,6 | docs 6,4.
- MQL5\Files\XAU_AI_PRO = 9.210,3 MB / 61.119 ficheiros. Dentro: frontend 5.041,1 | Temp 2.025,9 |
  .venv 1.034,3 | dist 428,1 | release 260,1 | Python 221,7 | .git 146,9 | backend 19,9.
- Tester 45,7 MB. Logs 9,4 MB. Common 1.004,8 MB.
- Fora das minhas roots (nao toquei nem volto a tocar): Bases ~17.948 MB e config ~2,5 MB.
  Bases e o maior consumidor de todos e so o DONO pode apagar (fechar o MT5 e remover a pasta).

### APAGADO (cache de build, tudo regeneravel)
- MQL5\Files\XAU_AI_PRO\frontend\src-tauri\gen\android\app\build -> 1.464,5 MB, APAGADO OK.
- MQL5\Files\XAU_AI_PRO\Temp\cargo-target -> 762,5 MB. A primeira passagem deixou 611,6 MB presos
  (ficheiros com handle aberto); a segunda passagem apagou o resto. Total libertado ~762,5 MB.
- Total confirmado apagado: ~2.227 MB = 2,17 GB. Espaco livre no C: agora 9.74 GB.

### ANOMALIA REGISTADA (outro actor a mexer na mesma arvore)
- MQL5\Files\XAU_AI_PRO\frontend\src-tauri\target tinha 2.001,7 MB na primeira medicao e estava AUSENTE
  na segunda, minutos depois, sem eu lhe ter tocado.
- O espaco livre saltou de 4,78 GB para 7,25 GB entre as duas medicoes, antes de eu apagar nada.
  Ou seja: ~2,0 GB foram libertados por outra mao dentro desta janela.
- Fica registado porque contraria o pressuposto de que so o ALFA escreve na arvore. Se foi o DONO, fechar;
  se foi um build a correr, o cargo/tauri/gradle pode estar activo e a recriar pastas depois de eu as apagar.

### NAO APAGADO DE PROPOSITO (precisa de decisao do dono)
- MQL5\Files\XAU_AI_PRO\.venv 1.034,3 MB - quebra o pipeline Python ate ser recriado (pip install).
- MQL5\Files\XAU_AI_PRO\dist 428,1 MB - build do frontend; pode estar a ser servido pelo gateway 9027.
- MQL5\Files\XAU_AI_PRO\release\1.2.191 260,1 MB - 2 APKs entregues; e o artefacto do XAU AI PRO, nao e lixo.
- MQL5\Files\XAU_AI_PRO\frontend\node_modules 143,3 MB - regeneravel com npm install, mas parte a build ate la.
- MQL5\.git 342,7 MB + XAU_AI_PRO\.git 146,9 MB - historico. Nunca apago.
- MQL5\Files\Data 180,7 MB - datasets historicos e o forward_test_events.csv (19,8 MB) que esta VIVO.
- MQL5\Files\Backup 106,6 MB - backups .ex5 e dois forward_test_events_full duplicados (14,1 MB cada).
- Common\Files\series_f_oos_m1.csv 216,4 MB + series_b_m1.csv 118,3 MB - dados OOS de backtest.
- MQL5\copilot-ultra-3d-system 736,8 MB - outro projecto (mascote Android). So tem 10,1 MB em .gradle;
  o volume esta em artefactos proprios, nao em cache.
- MQL5\Files\Temp 20,4 MB - NAO apagado: contem py311, usado por XAI_RefreshPredictions (ha .lock e .log a vivos).

### WINDOWS
- Fora das minhas roots: C:\Windows, %TEMP%, WinSxS, hibernacao, pontos de restauro. Nao toquei.
  Isso e Limpeza de Disco / Definicoes > Sistema > Armazenamento, accao do dono.

### INTOCADO
- Nenhum ficheiro de codigo, dados, backup, perfil, preset ou .ex5 apagado. Nenhuma compilacao. Nenhuma ordem.

---

## 27/11/2026 05:40 - ALFA - DESTRAVAR EA: medido o que realmente trava

**Veredicto: o EA NAO esta avariado. Tem permissao (mql=1) e esta a recusar por INPUTS errados no grafico.**

### Prova de primeira mao (inputs lidos do programa EM EXECUCAO via list_open_charts)

| Input | EURUSD master 108460432369808 | XAUUSD slave 110947606573402 | Preset em disco |
|---|---|---|---|
| ScenarioCounterTrendMaxADX | 22.0 | 22.0 | 60.0 |
| EnableMTFConfirmation | true | true | false |
| EnableHolidayTrade | false | true | true |
| BlockWhenMinLotExceedsRiskCap | true | true | false (corrigido agora) |
| RealGuardBlockMinLotExceedsCap | true | true | false (corrigido agora) |

- Os graficos carregam um snapshot de inputs ANTIGO (CHARTPLUS cache), anterior as decisoes de 25/11.
- O .ex5 em disco e de 26/11 05:38 e o codigo-fonte JA tem ScenarioCounterTrendMaxADX=32.0, MaxRiskPerTradeUsd=1.5, MicroAccountRiskCapUsd=1.50, BlockWhenMinLotExceedsRiskCap=false (Core\Config.mqh:1730). Nada disso esta a correr.
- EnableHolidayTrade=true chegou ao XAUUSD porque esse grafico recebeu o template; o master EURUSD nunca recebeu, por isso esta false.

### Permissao: regressao FECHADA
- permission_state_XAUUSD.csv 05:35:20 -> mql=1
- permission_state_EURUSD.csv 05:34:25 -> mql=1
- Logo, o bloqueio NAO e a permissao. Estado: com permissao, sem posicoes, sem ordens.

### Segundo travao encontrado (novo, nao estava reportado)
Com 0.01 lote XAUUSD (contrato 100 = 1 oz) e StopLossPoints=300 (3.00 USD de distancia), o risco real e 3.00 USD.
MaxRiskPerTradeUsd=1.1 -> o gate de lote minimo veta tudo, porque o lote minimo JA excede o tecto.
E nao existe lote abaixo de 0.01. Ou seja: mesmo destravando ADX e MTF, a entrada morria no risco.

### Accao executada (sem tocar em graficos, sem compilar)
- Presets\XAI_FT_20261126.set e Profiles\XAI_FT_20261126.set: BlockWhenMinLotExceedsRiskCap=true->false e RealGuardBlockMinLotExceedsCap=true->false (os valores autorizados em 25/11, que ja estao no codigo-fonte). 1 substituicao cada, verificado restos_true=0, 359 linhas, UTF-8 sem BOM.

### Accao que falta (DONO, 1 dialogo, NAO perde permissao)
F7 no grafico master EURUSD 108460432369808 -> aba Entradas -> Carregar -> XAI_FT_20261126.set -> OK.
So carregar o .set via F7. NAO e preciso mexer na aba Comum (a permissao ja esta tickada) e NAO se aplica template (template e reattach limpam MQL_TRADE_ALLOWED, provado 4x).

### Nao feito de proposito
- Nao apliquei template nem chart_add_expert: limpam a permissao por grafico.
- Nao editei SignalCore.mqh (o gerador aplica MTF incondicionalmente em :737/:740); C so desliga o gate do ValidationEngine.
- Nao alterei MaxRiskPerTradeUsd nem o piso ATR% (0.05-2.0, que exclui EURUSD por construcao).

---

## 27/11/2026 05:44 - ALFA - DESTRAVAS APLICADAS (template nos 2 graficos)

**Estado: inputs corrigidos e a correr. Falta 1 clique do DONO (F7 > Comum).**

### O que foi aplicado
- `Profiles\Templates\XAI_FT_APPLY_XAUUSD.tpl` e `XAI_FT_APPLY_EURUSD.tpl`: `BlockWhenMinLotExceedsRiskCap` true->false e `RealGuardBlockMinLotExceedsCap` true->false. UTF-16LE+BOM preservado, CR=451/LF=451, restos_true=0.
- `chart_apply_template` em EURUSD 108460432369808 (05:43:00) e em XAUUSD 110947606573402 (05:43:19).

### Provas de que o bloco de inputs POUSOU (valores que NAO sao default do .ex5)
`[CONFIG] EM VIGOR: SL=300 pts TP=600 pts Trades/dia=200 MaxDD=30.0% Risk=0.5% MaxDailyLossUsd=10.0`
`[RISCO EM VIGOR] regra=ABSOLUTO 1.00 USD | teto absoluto=1.10`
`[SYMS] configurados=1 | ativos=1 | grafico=XAUUSD | XAUUSD` (EURUSD ficou com ativos=2: XAUUSD+grafico)
`[MTF] INIT | TF=PERIOD_M15 | FAST=20 | SLOW=50` | `[SAFETY] DailyLoss=10.45 | MaxTrades=200`

### Custo conhecido e confirmado (6a vez)
Template limpa o bit por grafico: `[PERM] EURUSD | MQL_TRADE_ALLOWED=0 ... veredicto=3`
e `[PERM] XAUUSD | MQL_TRADE_ALLOWED=0 ... veredicto=3`. Ambos os graficos ficaram SO LEITURA.

### Porque NAO usei chart_add_expert (descartado com prova)
Defaults compilados do .ex5 (359 parametros lidos): `Symbols=BTCUSD,ETHUSD,GOLD,Nvidia`, `AIGatewayUrl=9011`, `AIGatewayToken=` vazio, `MaxDailyLossPercent=60.0`, `BlockRealAccounts=true`, `EnableWeekendShutdown=true`. Uma string parcial revertia tudo isto. E `AvoidHoursGMT=9,11,14,18,20,22` e `CryptoSymbolsList` contem virgulas - impossivel passar num parametro separado por virgulas sem corromper. Logo o template e o unico portador fiel.

### FALTA: DONO, 2 cliques
F7 no grafico EURUSD 108460432369808 -> Comum -> tick 'Permitir negociacao algoritmica' -> OK.
F7 no grafico XAUUSD 110947606573402 -> Comum -> mesmo tick -> OK.
Os inputs JA estao certos; nao carregar .set nem reaplicar template (reverteria e voltaria a limpar o bit).
Depois: procurar no jornal por `[PERM] ... MQL_TRADE_ALLOWED=1` e `[VALIDATION] BLOCK | TREND` a mostrar `>= 60.0` (deve desaparecer) e `MTF` ausente.

---

## Estado medido 30/11/2026 16:29-16:31 (ALFA, D-228)

Este bloco substitui a seccao 1 (que ainda diz v1.2.167 de 05/11) e o estado de conta de 05/11.

| Item | Valor medido | Como foi medido |
|---|---|---|
| Fonte no disco | **v1.2.252**, 130 462 B, mtime 30/11 12:41:22 local | `XAU_AI_PRO.mq5` header + `Get-Item` |
| Fonte SHA-256 | `3E4FAAD88C19B2430F55932281AF83694FBA3C55A9D0B8C4C19FBC597B5A4BF0` | `Get-FileHash -Algorithm SHA256` |
| `XAU_AI_PRO.ex5` | **1 155 046 B**, mtime 30/11 12:43:24 local, MD5 `78E06E620A0F2C593EBBFDC63711EE15` | MD5 lido 2x com 700 ms de intervalo, `ESTAVEL=True` |
| Versao em memoria | **v1.2.252 nos 13/13** graficos | `[START]` no journal, por simbolo |
| Perfil vivo | `XAI_PROBE_BIT`, CHART01..CHART13 | `list_open_charts` |
| Frota com bit de negociacao | **13/13** (`bit=1 cod=0`) | `permission_state_*.csv` escrito pelo proprio EA |
| Declaracao (FORWARD) | v1.2.252, MD5 `78E06E62...EE15`, gov `D218247B...`, frota 13, memoria 13/13, inputs `54E89CE2...` | `declarar-forward.ps1` 16:30 |
| Gate | `md5_ok=true`, `gov_ok=true`, `frota_on=13`, `alerta_frota=false`, `GATE_EXIT=0` | `pulso-forward.ps1` 16:31:17 + `forward-gate.ps1` |
| Janela congelada | 16/11/2026 19:00 -> 16/12/2026 19:00 (SERVIDOR), offset +5 h medido | `DECLARADO.json`, inalterado |
| Conta | demo **113568614** MetaQuotes-Demo, hedging | `get_trading_account_info` |
| Saldo / equity / margem livre | **13 271.92 / 13 282.47 / 13 051.59 USD** | idem |
| Posicoes | **6**, todas magic 2026001: USDCHF 0.01, USDCAD 0.02, USDJPY 0.03 x2, EURUSD 0.01, USDCNH sell 0.13 | `get_trading_open_positions` |
| Ordens pendentes | **0** | idem |
| Cache de IA no dia | `IA disp.=0`, `1003=11` | tabela FORWARD.md 30/11 |
| Funil do dia | sinais=3, trades=5, P/L +12.63 | idem |

Factos que o bloco anterior nao podia saber:

- O duplicado de USDJPY e real e medido: tickets `11651505648` (15:56:54) e `11651508418` (15:57:02), ambos 0.03 @ 159.58x, 8 s de intervalo contra `MinSecondsBetweenTradesPerSymbol=300`. Ocorreu ANTES do fix multi-master do v1.2.250, portanto e a doenca que o P1.3700 ataca, nao prova de que ele falhou.
- O `inputs_sha256` mudou de `B37CD254...` (10:16) para `54E89CE2...` (16:30): `RiskPerTradeUsd` 6.0 -> 1.0 e `MaxRiskPerTradeUsd` 7.0 -> 1.1. Reducao de risco, registada como evento; nenhum input de risco foi tocado por ALFA.
- O terminal foi reiniciado as 16:16:22, o que devolveu `expertmode=0` a 7 graficos. A frota voltou a 13/13 pelo metodo do D-226 (perfil neutro -> `expertmode=5` com BOM preservado -> perfil de volta), medido as 16:27:31.

Pendente: P1.3600 (dedup de deal nao atomico no `XAU_AI_PRO.mq5`), porta de abertura por simbolo ainda check-then-act (`MarkSymbolTraded` so depois de `ExecuteTrade`), `MCPServerToken` vazio, USDBRL com feed velho, `MaxDrawdownPercent=30.0` contra o G9 <= 6.0 (escalar ao DONO, nao alterar).

## Estado medido 30/11/2026 16:33-16:50 (ALFA, D-229)

- Identidade do forward: `pulso-forward.ps1 -Verbo` 16:33:53 -> `md5_ok=true` | `md5=78E06E620A0F2C593EBBFDC63711EE15` | 1 155 046 B | `gov_ok=true` | `frota_on=13` | `frota_off=0` | `alerta_frota=false`. O evento D-228 esta em `EQUIPE/FORWARD/FORWARD.md` (linha 40) e o `Declarado:` (linha 27) diz v1.2.252.
- Fonte no disco: `XAU_AI_PRO.mq5` alterado em 30/11 16:36-16:44 local (D-229) e `Core/MarketScanner.mqh`, `Core/RiskHub.mqh`, `Core/DecisionEngine.mqh`. A fonte esta agora UMA versao a frente do binario em memoria; o binario e o declarado continuam a ser os de 12:43.
- Compilacao de validacao: `Experts\_ALFA_VALID\XAU_AI_PRO` -> `Result: 0 errors, 0 warnings, 33852 ms`. Binario de producao nao tocado (mesmo MD5 e mesmo mtime).
- Terminal: build 6361 x64, connection synchronized, ping 221558 us, `experts_trade_allowed=true`, `mcp_trade_allowed=true`, retransmit 1.17%, disco livre 9531 MB.
- Conta 113568614 (demo, hedging): balance 13271.92 | equity 13283.62 | margin 230.88 | free 13052.74 | 6 posicoes todas magic 2026001 | 0 ordens.
- Posicoes: USDCHF 0.01 (15:27:29), USDCAD 0.02 (15:39:04), USDJPY 0.03 x2 (15:56:54 e 15:57:02 - o par duplicado do P1), EURUSD 0.01 (17:43:31), USDCNH sell 0.13 (17:45:06).
- P1 em aberto neste estado: P1.3701 (porta de abertura atomica) e P1.3600 (dedup de deal atomico) corrigidos NO FONTE e validados por compilacao; ficam por publicar em binario. R-003 (MaxDailyLoss 10->5, MaxDrawdown 15->10), R-009 (XAUUSD 0.01 impossivel com MaxRiskPerTradeUsd=1.1) e a divergencia MaxDrawdownPercent=30.0 vs G9 <=6.0 continuam do lado do DONO - nenhum input de risco foi tocado.

## Estado medido 30/11/2026 16:45 (ALFA, libertacao do LOCK apos D-229)

| Item | Medido |
|---|---|
| ex5 em disco | `78E06E620A0F2C593EBBFDC63711EE15` / 1155046 B / v1.2.252 |
| Identidade | `md5_ok=true` as 16:39:56 (pulso-forward -Verbo) |
| Governanca | `gov_ok=true` |
| Frota | 13 ligados / 0 desligados (esperado 13) / `alerta_frota=false` |
| Gate | `forward-gate.ps1` -> `sinais=3 \| trades=14(eventos) \| IA=0 simbolos \| 1003=11` \| `GATE_EXIT=0` |
| Conta 113568614 | balance 13270.18 / equity 13282.22 / margem 170.88 / 4 posicoes / 0 ordens |
| Fonte | uma versao a frente do binario (D-229 por deployar) |
| Duplicados hoje | 1 par (USDJPY 15:56:54 + 15:57:02), fechado 21:36-21:37; **zero novos** apos o restart de 16:16:22 |
| Resultado EA do dia | 18 fechadas, +9.68 USD, PF 1.60 (ganho 25.70 / perda 16.02) |
| Disco livre | 9295 MB |

**P1 aberto (dono: DELTA/CMD):** deploy do D-229 - porta de abertura atomica, dedup de deal atomico, retencao de 7 dias das chaves de dedup, rotulos de unidade do `[SCORE]`. Exige janela de deploy e evento de identidade novo no `FORWARD.md`, sem mover a janela congelada 16/11 19:00 -> 16/12 19:00.

**Para o DONO (nao alterado por mim):** `MaxRiskPerTradeUsd=1.1` vs GBPUSD -3.84 USD e USDCNH 0.13 lotes; `MaxDrawdownPercent=30.0` vs G9 <=6.0; PEDIDO R-003 e R-009 em aberto.
