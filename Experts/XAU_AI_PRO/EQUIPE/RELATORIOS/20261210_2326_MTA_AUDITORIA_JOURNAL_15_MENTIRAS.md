# 2026-12-10 23:26 — AUDITORIA DO JOURNAL: 15 AFIRMAÇÕES NÃO SUSTENTADAS

**Autor:** MetaTrader Assistant (MTA)
**Fonte:** `Logs\20261210.log` (1 580 linhas) e `MQL5\Logs\20261210.log` (2 734 linhas)
**Natureza:** auditoria de leitura. Nenhuma regra de trading, risco, execução ou precificação foi tocada.
**IDs:** A-01…A-15 são provisórios desta auditoria. A numeração `P1.*` pertence ao dono do `IDS.md`; não foi inventada.

---

## 0. Correção de medição (auto-correção)

Um levantamento intermédio apontou «ERRO=472». Era **falso positivo**: captura
*case-insensitive* de `erro` dentro de `erro=5203` e `erros=0`. Medição exata:

```
ERRO        (case-sensitive) = 0
FALHA       (case-sensitive) = 0
CRITICO     (case-sensitive) = 0
critical                     = 0
AVISO                        = 0
WARNING                      = 6   (todas são o texto "WARNING=0" do checklist)
```

**O log dos programas não tem uma única tag de severidade de erro.** As 590 linhas
que casam um filtro amplo de «erro» pertencem a ~12 classes distintas; 470 delas
são a mesma linha `[ADP] poll sem resposta | ... | erros=0`.

---

## 1. Inventário de erros reais (não são mentira: aconteceram)

### 1.1 Terminal — 18 linhas, 9 eventos

| Hora | Evento | Verbatim |
|---|---|---|
| 00:12:53.326 | ligação perdida | `'1302510369': connection to XMGlobal-MT5 6 lost` |
| 00:52:26.265 | ligação perdida | idem |
| 17:30:40.687 | ligação perdida | idem |
| 18:13:26.336 | ligação perdida | idem |
| 17:17:57.541 | rede (cliente ACP) | `ACP JSON-RPC error: -32603 Network error: Could not connect to api2.inferdeck.net` |
| 17:32:21.687 | rede (ACP) | idem + `async promt failed: JSON-RPC error (code=-6, win32=0)` |
| 17:36:06.578 | rede (ACP) | idem |
| 17:49:32.376 | rede (ACP) | idem |
| 05:13:32.762 | **rejeição do broker** | `failed modify #0 buy 0  sl: 0.00, tp: 0.00 -> sl: 48499.39, tp: 48259.94 [Position doesn't exist]` |

O evento das 05:13:32 é o único erro de negociação do dia: 26 ms antes o TP tinha
disparado (`deal #1095132460 buy 0.01 BTCUSD at 48259.75 done`) e o EA enviou na mesma
uma modificação — o broker respondeu com ticket `#0` e `Position doesn't exist`.

### 1.2 Programas — 6 classes

1. Gateway de IA `127.0.0.1:9027`: 11 `TRANSPORTE`, 5 `GATEWAY RECUPERADO`, 2 `INDISPONIVEL`.
2. `XAI_RefreshPredictions`: 4 transportes 1001 em 199 ciclos.
3. Copilot hub: 8 polls falhados (`http=1009`/`1003`, `erro=5203`, `4060=URL fora da allowlist`) antes de estabilizar.
4. `MT5_Adapter_EA`: 471 polls falhados (470× `http=1001`, 1× `http=1003`).
5. `[POSITION GUARD]` + `EXECUTION FAIL` em ETHUSD (2 eventos: 00:22:32 e 00:28:00).
6. `[DATABASE]` base pedida e não suportada pelo build (19 linhas).

---

## 2. As 15 afirmações não sustentadas

Cada item é uma frase **do log**, desmentida por **outra linha do mesmo log**.
Coluna «Sítio» = localização do emissor no código.

| ID | O que o log afirma | O que o log mostra a seguir | Sítio |
|---|---|---|---|
| A-01 | `[ADP] poll sem resposta \| http=1001 \| erros=0` (470×) | o poll falhou 470 vezes; `erros` nunca incrementa | `MT5_Adapter_EA.mq5` |
| A-02 | `[DATABASE] DatabaseManager initialized` | no mesmo milissegundo: `base DESATIVADA POR BUILD ... nenhuma ligacao foi tentada` | `Enterprise\DatabaseManager.mqh:87` |
| A-03 | `[VERSION] ... MCPServer=OK (Model Context Protocol)` | `[MCP] nao arrancou \| token com 0 caracteres` | `Enterprise\VersionManager.mqh` / `XAU_AI_PRO.mq5:1958` |
| A-04 | `[MCP] SHUTDOWN \| ok=true \| pedidos=1 \| recusados=0` (3×) | o servidor nunca arrancou; não pode ter servido 1 pedido | `XAU_AI_PRO.mq5` |
| A-05 | `[STATUS] veredicto=BLOQUEADO ... \| saude=HEALTHY` | o próprio veredicto diz `TERMINAL_CONNECTED=0` | `XAU_AI_PRO.mq5:5073` |
| A-06 | `[VALIDATION] Checklist de init \| READY=15 WARNING=0 BLOCKED=0` | a outra instância, no mesmo minuto: `READY=14 ... BLOCKED=1`; e às 21:03 o gateway estava `INDISPONIVEL` | `Monitoring\ProductionChecklist.mqh` |
| A-07 | `[AI] GATEWAY RECUPERADO \| falhas=8 \| cego=31s` (21:03:09.236) | `[AI] INDISPONIVEL \| MOTIVO=tempo_limite_do_servidor` (21:03:09.236) | `AI\` (gateway) |
| A-08 | `EXECUTION: SIMULACAO APROVADA \| Prob=0.95 \| RR=17.14` (9×) | `Prob=0.95` nunca varia em 20 h e 2 símbolos: é literal, não probabilidade | `Core\ExecutionEngine.mqh:1494,1511` |
| A-09 | `[RISK] RR da entrada \| BTCUSD \| TP=60001 pts \| SL=3500 pts \| RR=17.14` | `[SEM STOP] VIGIA FIXOU #2011154532 \| limite=21511 pts` → RR efetivo ≈ 2.79; e o SL de 3500 pts nunca é colocado | `Core\ExecutionEngine.mqh:1389` |
| A-10 | `RR=1.71` e `RR=2.59` na **mesma** operação, mesmo segundo (00:44:48.545) | duas métricas diferentes com o mesmo nome | `ExecutionEngine.mqh:1389` vs `:1509` |
| A-11 | `[RISK] RISCO REAL DA ORDEM \| DENTRO_DO_TETO \| R=3470 pts \| 94.6% do teto` | `VIGIA FIXOU ... limite=2313 pts`: o teto é certificado contra um R que não é o que pode ser perdido | `Core\ExecutionEngine.mqh:907` |
| A-12 | `[SEM STOP] VIGIA ESCOPO \| limite=3006 pts` | `[SEM STOP] VIGIA FIXOU \| limite=2004 pts` (padrão: 3249→2166, 3299→2199, 3402→2268) | `Core\PositionManager.mqh:980` |
| A-13 | `[AI] AUTORIDADE RECUSADA \| score=40.30 \| piso=30.00 \| motivo=MTF contra a IA` (13×) | score 37–43 **acima** do piso 30: o veto é do MTF, não da autoridade | `AI\AIEngine.mqh:642` |
| A-14 | `EXECUTION FAIL \| CanOpenPosition=false` | `[POSITION GUARD] ... entrada na direcao OPOSTA recusada`: nada falhou no broker, o EA recusou de propósito | `Core\ExecutionEngine.mqh:608` |
| A-15 | `[RESUMO] ... entradas_hoje(conta)=12` (BTC) / `=7` (ETH) no mesmo minuto | rótulo diz «conta», valor é filtrado por magic; `[SESSION] trades=1` na mesma janela | `Monitoring\OperatorBrief.mqh:333` |

### 2.1 Mentiras estruturais (não pontuais, repetem-se todos os dias)

| ID | Fato | Evidência |
|---|---|---|
| A-16 | `[no changes]` apresentado como erro de envio (13×) | `CTrade::OrderSend: modify position #2012339184 ETHUSD (sl: 1457.92, tp: 1407.73) [no changes]` — retcode 10025, nada mudou; esconde o único erro real (`[position closed]` a 05:13:32.762) |
| A-17 | `acerto=` com três universos para o mesmo símbolo | ETH `41.4% (12W/17L)` → `52.8% (19W/17L)`; BTC `0.0% (0W/2L)` → `33.3% (3W/6L)`; `[AI MEMORY] ETHUSD WR=75.0% MEM=2.00` |
| A-18 | `Perfil ativo: Conservative` sem efeito | `Perfil 'Conservative' e CATALOGO de referencia e NAO entra em decisao`; e `freio de PERDA diaria DESLIGADO` + `freio de DRAWDOWN diario DESLIGADO` |
| A-19 | `[NOTIFY] Sent=0 \| Failed=0 \| push_efetivo=ON` congelado no init | o terminal registou pushes reais: `notification 'position sell 0.01 BTCUSD modified...' sent to '7AC1F3B4'` |
| A-20 | Ruído que se faz passar por saúde | 199 ciclos `[REFRESC] ... falhas=0`, o mais lento com `57922 ms` para 2 símbolos |

---

## 3. Remediação proposta (por ordem de risco)

### Grupo 1 — só texto do log, zero impacto na decisão (aplicar primeiro)

| Item | Alteração |
|---|---|
| A-01 | incrementar o contador de erros no ramo `1001`/`1003`; imprimir `erros=N` real |
| A-02 | só imprimir `DatabaseManager initialized` se `Connect()` devolver `true`; caso contrário `DatabaseManager armed (nao ligado)` |
| A-03 | derivar `MCPServer=OK` do arranque efetivo (`m_started`), não do `#define` |
| A-04 | suprimir `[MCP] SHUTDOWN` quando não houve start |
| A-05 | incluir `TERMINAL_CONNECTED` no cálculo de `saude` |
| A-13 | renomear a linha para `[AI] VETO MTF` quando `motivo` contém `MTF` |
| A-14 | `EXECUTION: RECUSADA PELO GUARDIAO` em vez de `EXECUTION FAIL` |
| A-16 | tratar retcode `10025` como no-op silencioso (padrão do P1.18 na MoneyLadder) |
| A-19 | imprimir `[NOTIFY]` periodicamente, não só no init |
| A-15 | renomear para `entradas_hoje(magic)` ou somar todos os magics do EA |

### Grupo 2 — texto que descreve um número errado (mexe no que é impresso, não no que é decidido)

| Item | Alteração |
|---|---|
| A-08 | remover `Prob=0.95` ou imprimir a probabilidade real do modelo; se for constante, dizer `Prob=fixa(0.95)` |
| A-09/A-10 | calcular **um** RR, com o SL efetivamente usado (`vigia` quando não há SL na ordem) e imprimi-lo nas duas linhas |
| A-11 | certificar `DENTRO_DO_TETO` com o limite do vigia, não com o `R` da abertura |
| A-12 | imprimir no `ESCOPO` o limite que será fixado, ou explicar a razão (⅔) na mesma linha |
| A-06 | o checklist tem de testar o gateway de IA; e `BLOCKED=1` não pode conviver com `READY=14` |

### Grupo 3 — não tocar sem decisão do dono

- **A-17** (`acerto`): unificar o universo de histórico muda o valor que a IA usa; é decisão de produto.
- **A-18** (freios OFF + perfil decorativo): desligar/ligar `EnableCryptoNoDailyBrake` altera o risco real da conta. **Não alterar.**
- Piso da IA (`ai_floor.txt` = 30 sobre input 70): o log já imprime o valor **efetivo**, o que está correto; o que falta é um WARNING a dizer que houve override.

---

## 4. Risco operacional de aplicar isto

`XAU_AI_PRO` está **a correr em dois gráficos com posições abertas**
(`#2012339184` ETHUSD e `#2012484327` BTCUSD). Recompilar o `.ex5` faz o MetaTrader
**recarregar o EA nos gráficos** — deinit/init, perda do estado em memória, releitura
do `[SESSION]` e reinstalação do `[SEM STOP] VIGIA`.

Recomendação: aplicar o Grupo 1 numa janela **sem posições abertas**, com
`MetaEditor → Compilar` e verificação imediata de `[SEM STOP] VIGIA FIXOU` e
`[DATABASE]` no journal, um gráfico de cada vez.

---

## 5. O que este relatório NÃO é

- Não é uma lista de bugs de trading: só o evento das 05:13:32 tocou em negociação.
- Não prova má-fé: prova que o log descreve estados que o próprio log contradiz.
- Não substitui o `IDS.md`: os IDs A-* são provisórios.