# QUADRO DE FECHAMENTO - XAU AI PRO - 17/12/2026 22:20

Regra deste documento: **nenhum item fica "em aberto" sem resposta**. Cada um tem (a) estado,
(b) prova medida ou motivo medido, (c) o que falta e de quem depende. "Nao medido" e resposta
valida; "deve funcionar" nao e.

Conta demo 1302510369 - XMGlobal-MT5 6 - saldo 12 439.12 USD.
Build em disco: **v1.2.340 / 1.540**, `[EX5] 1383032 B | MD5 70E17D37BA9089F4636A6DC6627D73A9`.

---

## A. FECHADOS COM PROVA

| # | Item | Prova |
|---|---|---|
| 1 | Gateway de IA morto desde 05:33 (106 falhas, 656 s cego) | religado as 14:33; `[AI] GATEWAY RECUPERADO ... resposta=1274B`; `prediction_BTCUSD.json` reescrito 14:35:15 com `available=true`, edge_mean 0.0589 |
| 2 | Tarefa agendada do Windows | **decisao do DONO:** nenhuma. Medido: 0 tarefas `XAU_AI_PRO_*` |
| 3 | `[AI] SEM MODELO` afirmava causa que nao mediu | v1.2.337: `[AI] SEM PREDICAO FRESCA \| estado= \| modelo=` |
| 4 | R0 reattach | `[START] v1.2.340 \| BTCUSD` e `\| ETHUSD`, 19:13:53 |
| 5 | R1 edge medido | `[EDGE] conta \| T=102 W=32 WR=31.4% \| PF=0.32 \| EP=-0.68 USD \| DDcum` (19:09) |
| 6 | R3 orcamento = tecto | `[RISCO EM VIGOR] valor da regra=62.20 \| ORCAMENTO=3.00 (=MENOR(regra,tecto))` |
| 7 | R2 gate de expectancia | `[EDGE GATE] ETHUSD ... veredicto=BLOQUEADO` (T=83, PF=0.20) e `[EDGE GATE] BTCUSD ... veredicto=PERMITIDO \| OBSERVACAO amostra 19<30` - **prova positiva e negativa no mesmo build** |
| 8 | Copilot sem token | **por desenho:** `efetivo=NAO`, nenhum poll sai da maquina |
| 9 | Base de dados / MCP | `[DATABASE] Connected` e `[MCP] servidor ativo metodos=7/7 risk=ok` |

## B. COM RESPOSTA E DEPENDENCIA EXTERNA (nao fechaveis por codigo hoje)

| # | Item | Resposta dada |
|---|---|---|
| 10 | **Bits F7 por grafico** (`MQL_TRADE_ALLOWED=0` nos dois) | **So a GUI repoe.** Medido: o apply de template derruba o bit (`motivo=7`), o EA publica o caminho exacto (`F7 > Comum > Permitir negociacao algoritmica`). Nenhuma API/MCP escreve este bit. Enquanto estiver a 0, nada opera - e com o R2 ligado, mesmo religado, ETHUSD continua recusado e BTCUSD so entra em observacao |
| 11 | **R7 janela de 30 dias** | Por definicao de calendario. Criterio de partida: PF >= 1.20 medido. Hoje PF 0.32 - a janela **nao deve** comecar |
| 12 | **R6 regressao no tester** | Tentado hoje 22:16: config gerada, arranque confirmado (`v1.2.340`, deposit 1000, historia 100%, `[CHECKLIST] 14/17`), o run parou **sem janela de resultado** (`tester_list_result_windows` = vazio), logo **nao vale como prova**. Falta: repetir com janela maior/`every tick` e `timeout` superior, e salvar relatorio |
| 13 | **Identidade do FORWARD** | Resposta: a declaracao em `FORWARD.md` (v1.2.320 / MD5 FB69AC61) esta atrasada. A identidade a declarar e **v1.2.340 / 1.540 / MD5 70E17D37BA9089F4636A6DC6627D73A9**. Falta correr `Tools\\forward-gate.ps1` para regenerar a tabela (ferramenta do CMD/DONO, nao do EA) |

## C. ABERTOS COM ESPECIFICACAO FECHADA (trabalho definido, sem pergunta pendente)

| # | Item | Especificacao e criterio de aceitacao |
|---|---|---|
| 14 | **R1b EP em R** | Hoje `EP_R=A_MEDIR` porque o historico de deals nao guarda o risco da entrada. Solucao: gravar `ticket, risco_usd, risco_pontos, atr, regime` no momento do `TRADE_OPEN` (dataset/DB) e ler no fecho; EP_R = lucro/risco. Aceitacao: `[EDGE]` passa a publicar `EP_R=x.xxR` com `risco_carimbado=N de T` (cobertura explicita) |
| 15 | **R4 custo no EV** | Substituir o bloqueio binario (`custo > 60% do alvo`) por EV liquido: `EV = p*alvo - (1-p)*risco - custo`, recusar quando EV <= 0. Aceitacao: `[COST] EV` por entrada; entradas com EV>0 deixam de ser recusadas pelo criterio antigo |
| 16 | **R5 modelo com edge** | Substituir/limitar as regras tecnicas actuais por sinal com expectancia medida. Aceitacao **antes** de ligar entrada: `[EDGE]` do simbolo com `T >= 100` e `PF >= 1.20`. Nenhum simbolo liga sem esse numero. Estado: PF 0.20 (ETHUSD) e 0.82 (BTCUSD, T=19) - **nada qualifica** |

## D. RESPOSTA DIRECTA AS PERGUNTAS QUE EU PROPRIO ABRI

1. *Criar tarefa agendada?* -> **NAO** (decisao do dono, 17/12 15:08). Gateway passa a servico de sessao.
2. *Religar o bit?* -> **F7, nos dois graficos.** Tecnicamente nao e possivel por MCP.
3. *Reattach do ETHUSD?* -> **FEITO** (v1.2.340), custo assumido: bit a 0 ate F7.
4. *R3: 3.00 ou 62.20?* -> **3.00 USD**, orcamento = tecto (feito e medido).
5. *R5 agora ou R1b primeiro?* -> **R1b primeiro**: sem EP em R nao ha como julgar melhoria de modelo; R5 mede-se depois com a mesma regua.

## E. O QUE ESTE DOCUMENTO NAO FAZ

Nao declara 10/10, nao declara "pronto" e nao promete lucro. O sistema hoje:
- compila 0 errors / 0 warnings;
- mede o proprio edge (PF 0.32);
- recusa entrar onde a expectancia medida e negativa;
- nao opera enquanto o bit por grafico estiver a 0.

O que falta para 10/10 e exactamente o que esta em B e C - sem excepcao e sem atalho.

## R1b fechado (17/12/2026 23:16) - EP em R medido

- Causa da quebra anterior: `AI\LearningHistory.mqh` estava truncado com 407 bytes 0x00 a partir do offset 44649, a meio de `AILearningInit` (faltava o fim do `Print` e o `#endif`). O ficheiro foi truncado nesse offset e a cauda foi reescrita.
- `Core\StateMachine.mqh` tinha 2 bytes 0x00 no fim do ficheiro; removidos (classe de corrupcao por bytes).
- R1b ligado: o risco e carimbado na ENTRADA (`Core/EdgeStamp.mqh`) e `[EDGE] conta` passa a publicar `EP_R` medido, com cobertura (`EP_R=%.2f R (cobertura N/T)`). Sem carimbo a linha declara `EP_R=A_MEDIR(sem carimbo de risco na entrada)` em vez de inventar um R. Os dois caminhos (varredura e importacao) usam a mesma regra.
- Build: v1.2.341 / 1.541 | EX5 1384666 B | MD5 C03716D68CE1E773FB463E1B8C6D13C5 | 17/12 23:16:18 | 0 errors, 0 warnings.
- `.mqproj` realinhado (`version` 1.539 -> 1.541); `description` ja dizia v1.2.341.
- Reattach feito por template em BTCUSD (chart 120909139546997) e ETHUSD (chart 120925193295304), inputs preservados: RiskPercent=0.5, MaxRiskPerTradeUsd=3.0, MagicNumber=2026001, TradeSymbolAllowlist=BTCUSD,ETHUSD, EnableEdgeGate=true.
- Prova ao vivo as 23:16:50 (BTCUSD) e 23:16:51 (ETHUSD):
  - `[LEARN] inicializado | restaurados=317 | importados=0 | janela=180 dias | manual=sim | boost=sim | penalidade=sim | penalidade_lote=sim`
  - `[EDGE] conta | T=103 W=32 WR=31.1% | PF=0.31 | EP=-0.70 USD | net=-71.79 | simbolos=2 | EP_R=A_MEDIR(sem carimbo de risco na entrada)`
  - `[EDGE GATE] BTCUSD | T=19 | PF=0.82 | veredicto=PERMITIDO | OBSERVACAO: amostra 19 < minimo 30`
  - `[EDGE GATE] ETHUSD | T=84 | PF=0.19 | veredicto=BLOQUEADO`
  - `[RISCO EM VIGOR] valor da regra=62.18 USD | ORCAMENTO por operacao=3.00 USD (=MENOR(regra,tecto))`
- Pendente do dono (unico passo impossivel por MCP): religar o bit `MQL_TRADE_ALLOWED` nos DOIS graficos (F7 > Comum > Permitir negociacao algoritmica). Medido as 23:16:51: `[PERM] BTCUSD MQL_TRADE_ALLOWED=0` e `[PERM] ETHUSD MQL_TRADE_ALLOWED=0`.
- Nota de leitura: `EP_R` so sai de A_MEDIR depois do primeiro trade fechado com carimbo deste build; antes disso a linha diz que nao mediu, nao estima.

## R4 fechado (17/12/2026 23:30) - o custo passa a ser julgado por EV

- Defeito medido: o portao de custo (v1.2.25) decidia por duas percentagens - `custo/alvo` e `custo/risco` - e nenhuma delas usa a probabilidade de o alvo ser atingido. Uma entrada de expectativa negativa passava enquanto o spread fosse pequeno; uma entrada boa era recusada por o alvo ser curto.
- `Filters/CostGate.mqh`: nova funcao `CostEVUsd(prob, alvoUsd, riscoUsd, custoUsd, &ev)` com `EV = p*alvo - (1-p)*risco - custo`. `p` fora de (0,1) = **nao medido** (devolve false em `medido`), nunca estimado. `CostGateCheck` ganhou o 6.o argumento `prob` (por omissao 0.0, logo os chamadores antigos mantem exactamente o comportamento anterior).
- Decisao: com `p` medivel e `EnableCostEVGate=true`, o veredicto e `EV >= MinCostEVUsd`; sem `p`, cai na regra percentual da v1.2.25 - o portao nunca fica mais frouxo do que ja era. `MinCostEVUsd <= 0` e lido como 0 ("expectativa nao negativa depois do custo"), portanto a direcao do patch e unica: so aperta.
- O portao **mudou de lugar**: saiu de antes da simulacao e passa a correr depois do `[SIMULACAO APROVADA]`, onde `simResult.probability_success` existe. Verificado por leitura que entre os dois pontos nada reatribui `lot`, `tpPontos` ou `slRefPontos`, logo os numeros de custo sao os mesmos - muda o criterio e a ordem no funil, nao a escala.
- Linha de journal: `[COST] OK ... | EV=... US$ (p=..., alvo ..., risco ..., custo ...) | ...` e, quando bloqueia por EV, `[COST] BLOQUEADO | ... | EV ... < minimo ... | limites: EV min ... / alvo ...% / risco ...%`. Quando o EV nao foi medido a linha diz `EV nao medido (simulacao sem probabilidade): regra percentual em vigor`.
- Novos inputs em `Core/Config.mqh`: `EnableCostEVGate=true`, `MinCostEVUsd=0.0`.
- Build: v1.2.342 / 1.542 | EX5 1387870 B | MD5 2F7231E403A34BC39866CB15B7975C1C | 17/12 23:30:31 | 0 errors, 0 warnings. Identidade alinhada nas 5 fontes (`#property version`, `EA_VERSION_STRING`, `EV_VERSION_STRING`, `version` e `description` do .mqproj) + entrada de changelog v1.2.342.
- Reattach feito por template nos dois graficos; `[START] XAU_AI_PRO v1.2.342` e `[VERSION] v1.2.342 | Build=2026.12.18` publicados as 23:30:41 nos dois.
- **O que ainda NAO esta provado**: nesta janela (23:30-23:35) nenhuma entrada chegou ao portao de custo (`[COST]` = 0 registos, `SIMULACAO` = 0 registos). O R4 esta provado por compilacao e por leitura do caminho, nao por uma linha `[COST] EV` em producao. A primeira entrada que passar a simulacao publica o numero; ate la nao se afirma que mediu.
- Pendente do dono (de novo, por causa do reattach): religar o bit `MQL_TRADE_ALLOWED` nos DOIS graficos (F7 > Comum). Medido as 23:30:41: `[PERM] BTCUSD MQL_TRADE_ALLOWED=0` e `[PERM] ETHUSD MQL_TRADE_ALLOWED=0`.

## R6 - primeira regressao COMPLETA (18/12/2026 05:50) e o que ela provou

Run: `XAI_R6_regressao_v12342.ini` - BTCUSD M15, 2026.10.01 a 2026.12.15, modelo m1 OHLC, deposito 1000 USD, build v1.2.342. Terminou (56 min 52 s, 411 898 ticks, 1 264 526 ticks em 4 simbolos, 0 errors).

Resultado medido no log do tester (`Tester\logs\20261218.log`):
`final balance 954.99`, 4 trades (3W/1L, 75%), **PF 0.10**, **expectancia -10.99 USD/trade**, MaxDD 4.90% (48.95 USD), Sharpe -0.87, Avg R -0.25, `[VERSION] v1.2.342`.

Duas conclusoes, ambas por medicao:

1. **O run NAO mediu o perfil vivo.** `[CONFIG] ... EM VIGOR: SL=300 pts TP=600 pts Trades/dia=100 MaxDD=6.0% Risk=0.5%` contra `SL=3500 TP=5200 Trades/dia=200 MaxDD=30.0%` dos graficos. O tester arrancou com os **defaults compilados** (`EnableStoplessEntry=true`, `EnableMultiSymbol=true`), e o journal mostra a consequencia: `EXECUTION: SEM STOP NA ENTRADA | ETHUSD` e `[RESUMO] #8 ETHUSD BUY 0.09 ... stop=sem stop | vigia desta instancia nao olha ETHUSD`. Corrigido por `MQL5\Profiles\Tester\XAI_PERFIL_VIVO_BTC_v12342.set` (379 inputs do CHART01.CHR + 6 inputs novos do R2/R4; cobertura 380/383, faltam 3 legados Banda*Usd).
2. **Kill switch armado sem motivo visivel e sem rearme.** `[EQUITY] KILL SWITCH CONTINUA ARMADO com drawdown NORMAL (0.00%) | ENTRADAS BLOQUEADAS | rearmar exige reiniciar o EA`, repetido ate ao fim. Com 0,00% de drawdown a partir de um certo ponto do run, TODAS as entradas passaram a ser bloqueadas e o resultado dos ultimos dias e zero entradas - nao por regra de mercado, por estado preso. Fica **aberto** (R9): a condicao de armamento e o rearme precisam de ser medidos no codigo, nao supostos.

## R8 fechado (18/12/2026 05:54) - entrada sem stop em simbolo que a instancia nao vigia

- Guarda nova em `Core\ExecutionEngine.mqh`, dentro do bloco de entrada sem stop: se `StoplessGuardOwnSymbolOnly` e `symbol != _Symbol`, a entrada e **recusada** com `EXECUTION: BLOQUEADA | ... | STOPLESS_SEM_VIGIA` (e `EventTradeRejected(..., "STOPLESS_SEM_VIGIA")`).
- Motivo medido: o run do R6 abriu ETHUSD a partir da instancia BTCUSD **sem SL** e **sem vigia** (o vigia e por simbolo do grafico), deixando a posicao a deriva. Sem SL na ordem e sem vigia nao existe stop nenhum.
- A guarda so RESTRINGE: com SL na ordem (`EnableStoplessEntry=false`, o perfil vivo) a mesma entrada continua a passar. Nenhum lote, alvo, stop, spread, RR ou limite de risco foi tocado.
- Build: v1.2.343 / 1.543 | EX5 1388406 B | MD5 9F4B47AC3714DA1087C8E8DE4F3E79B4 | 18/12 05:54:32 | 0 errors, 0 warnings. Identidade alinhada nas 5 fontes + changelog v1.2.343.
- Nao reattachado: os graficos continuam em v1.2.342 e com `MQL_TRADE_ALLOWED=0`. O reattach (e o novo F7) fica para quando o dono religar a permissao, para nao somar mais um round de bit.
