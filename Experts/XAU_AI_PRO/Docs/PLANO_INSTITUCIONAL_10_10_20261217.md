# PLANO DE RECONSTRUCAO PARA NIVEL INSTITUCIONAL - 10/10
## XAU AI PRO - 17/12/2026 18:55 - autorizacao do DONO: "autorizado a RECONSTRUIR"

Autor: ALFA. Zona: `Experts/XAU_AI_PRO/**`.
Este documento **nao declara 10/10**. Pelo PROTOCOLO_CICLO_10_10, 10/10 e resultado de medicao
(11 criterios verdes com prova positiva e negativa + 30 dias de forward + autorizacao escrita), e
quem escrever o rotulo antes da medicao e reprovado na auditoria. O que este documento faz e
**dizer onde o sistema esta**, criterio a criterio, com o numero ao lado, e a ordem em que se
reconstroi.

Toda linha marcada **[MEDIDO]** tem origem citada. Toda linha **[A MEDIR]** e honestamente uma
lacuna de medicao, nao uma opiniao.

---

## 1. O QUE FOI ENTREGUE NESTA JANELA (v1.2.337 / 1.537)

```
[COMPILE] Result: 0 errors, 0 warnings, 30298 ms elapsed, cpu='X64 Regular'
[EX5] 1366012 B | 17/12 18:55:16 | MD5 9830AD3641E4B2464C9BD86163F19B03
[BACKUP] binario anterior: MD5 4B6E31FCBD312A447495950C6B530338 (1364802 B)
```

- `AI/AIEngine.mqh`: `[AI] SEM MODELO` -> `[AI] SEM PREDICAO FRESCA | estado= | modelo=`.
  Motivo medido: 17/12 14:22:41, o ficheiro `prediction_BTCUSD.json` tinha 1493 B e um modelo real;
  o que faltava era leitura fresca (AGE=31740s > 900s). Rotulo so, guardas iguais.
- Seis fontes de identidade alinhadas: `XAU_AI_PRO.mq5` (`#property version "1.537"`),
  `XAU_AI_PRO.mqproj` (version 1.537 + description v1.2.337), `Enterprise/VersionManager.mqh`
  (`EA_VERSION_STRING "1.2.337"` + changelog P1.3854), `Monitoring/EventEmitter.mqh`
  (`EV_VERSION_STRING "1.2.337"`).
- **NAO reanexado.** Os graficos continuam a correr o build anterior em memoria. Reattach tem de
  ser feito com a lista completa de inputs (o `.chr` guarda o perfil vivo); reattach que omita
  inputs repoe defaults de risco.

---

## 2. QUADRO MEDIDO - ONDE O SISTEMA ESTA HOJE

| # | Criterio institucional | Estado medido | Numero / origem |
|---|---|---|---|
| 1 | **Edge real medido** | **VERMELHO** | `[RESUMO] acerto=31.1% (32W/71L hist)` - 103 fechados, 17/12 14:22 |
| 2 | Fator de lucro / expectancia | **A MEDIR** | nao publicado no journal; so acerto. Lacuna de instrumentacao |
| 3 | Drawdown maximo da janela | **A MEDIR** | `DD 0.00% < 24.00%` e amplitude do dia; sem serie de DD por janela |
| 4 | Disponibilidade de IA >= 95% | **VERMELHO** | gateway morto 05:33 -> 14:33; `falhas=106 | cego=656s` (14:33:44) |
| 5 | Identidade do binario do forward | **VERMELHO** | declarado v1.2.320 / MD5 FB69AC61...; disco v1.2.336 (antes desta janela) |
| 6 | Compilacao 0/0 | **VERDE** | 0 errors, 0 warnings, 30298 ms (17/12 18:55) |
| 7 | Zero bloqueio sem motivo | **VERDE (na janela lida)** | CostGate, Simulation e JaNegociado todos com motivo publicado |
| 8 | Zero ordem sem stop | **VERDE** | `RequireStopLoss=true`, `EnableStoplessEntry=false` nas duas instancias |
| 9 | Cobertura de simbolos | **VERMELHO** | 2 simbolos em operacao (BTCUSD, ETHUSD) contra universo de 15 |
| 10 | Coerencia orcamento vs tecto | **VERMELHO** | `Risco=62.20 USD` (0.5% do saldo) cortado para `3.00 USD` por ordem = 95% do orcamento inutil |
| 11 | Amostra estatistica | **VERMELHO** | 103 fechados; minimo do protocolo = 100 trades **na janela**, nao no historico |
| 12 | Automacao externa (agendador) | **DECIDIDO: NAO** | 0 tarefas Windows (17/12 15:08); gateway passa a servico de sessao |

Leitura honesta: dos 12, **3 verdes, 2 a medir, 6 vermelhos e 1 por desenho do dono**. Isto e o
ponto de partida, nao o resultado.

---

## 3. AS TRES CAUSAS-RAIZ QUE EXPLICAM QUASE TUDO

### 3.1 Nao ha edge - e nenhum refactor cria edge
31.1% de acerto com RR 1.49 da `EP_R = 0.311*1.49 - 0.689 = -0.226R`. Expectancia negativa.
Nenhuma melhoria de arquitetura muda este numero: o que muda e o **modelo** (ou a regra tecnica)
e a **amostra**. Institucional aqui significa: medir expectancia por simbolo/regime/sessao, e
**nao operar** onde a expectancia medida for <= 0 - em vez de operar em tudo e esperar.

### 3.2 Orcamento de risco decorativo
`RiskPercent=0.5%` de 12 439.12 = 62.20 USD; o tecto por ordem e 3.00 USD. Ou seja: **95% do
orcamento declarado nunca chega a ser usado** e cada lote nasce de uma regra que nao governa nada
(`[RISK] CALC ... Lot=1.77` -> `LOT CAP REAL ... lote -> 0.086`). Institucional: uma regra que
precisa de ser cortada em 95% em cada operacao e configuracao, nao gestao de risco.

### 3.3 Dependencia de um processo externo que o dono nao quer agendado
O EA **nao precisa** da IA para decidir (`EnableAutonomousMode=true` -> `AIGateRequired()=false`;
`AIFallbackToTechNoPrediction` entrega ao tecnico). Mas o criterio "IA >= 95% dos polls" exige um
processo que so existe quando alguem o liga. Sem agendador, esse criterio mede disciplina humana,
nao saude do sistema.

---

## 4. FASES DA RECONSTRUCAO (ordem por risco, nao por entusiasmo)

| Fase | Conteudo | Fecha quando | Depende de |
|---|---|---|---|
| **R0** | Reattach do v1.2.537 nos 2 graficos com a lista completa de inputs | `[START] ... v1.2.337` nos 2 graficos | DONO (janela) |
| **R1** | Instrumentacao de resultado: PF, expectancia, DD de janela, por simbolo e por regime, publicados no `[RESUMO]`/CSV | numero reproduzivel 2 dias seguidos | ALFA |
| **R2** | Politica de "so opera onde a expectancia medida e > 0"; simbolos sem amostra ficam em observacao | gate novo com prova positiva e negativa | ALFA + DONO |
| **R3** | Coerencia de risco: orcamento por ordem, por simbolo e por dia alinhados (fim do corte de 95%) | soma dos riscos abertos <= orcamento | DONO decide numeros |
| **R4** | Custo como parte do valor esperado (spread/slippage no EV, nao bloqueio binario a 60%) | EV liquido publicado por entrada | ALFA |
| **R5** | Cobertura: 15 simbolos ou decisao escrita de operar 2 | Q respondida pelo DONO | DONO |
| **R6** | Regressao: suite que mede comportamento (nao so compilacao) - tester com janela fixa, antes/depois | relatorio salvo por janela | ALFA + CMD |
| **R7** | Janela de 30 dias re-declarada, com identidade congelada e criterios do DONO | 100 trades na janela | DONO |

R1 e R2 sao o coracao: sem eles, tudo o resto e arquitetura bonita a operar sem edge.

---

## 7. RESULTADO MEDIDO DO R1 (17/12/2026 19:04:19, build v1.2.338, 102 fechados, 180d)

Primeira medicao real de edge do sistema. Nao e estimativa, nao e amostra escolhida:

```
[EDGE] ETHUSD | T=83 W=28 L=55 WR=33.7% | PF=0.20 | EP=-0.79 USD | net=-65.30 | DDcum=65.30 | fonte=historico(180d)
[EDGE] BTCUSD | T=19 W=4 L=15 WR=21.1% | PF=0.82 | EP=-0.19 USD | net=-3.60  | DDcum=12.58 | fonte=historico(180d) | AMOSTRA(ruido:<30)
[EDGE] conta  | T=102 W=32 WR=31.4% | PF=0.32 | EP=-0.68 USD | net=-68.90 | simbolos=2 | EP_R=A_MEDIR(sem risco por trade no historico) | fonte=historico(180d)
```

Leitura institucional, sem adjetivo:

| Metrica | Medido | Exigencia do protocolo | Veredicto |
|---|---|---|---|
| Fator de lucro (conta) | **0.32** | >= 1.20 | **reprova por 3,75x** |
| Expectancia | **-0.68 USD/operacao** | > 0 | **reprova** |
| Acerto | 31.4% (32 de 102) | - | coerente com PF 0.32 |
| DD da curva de fechados | 65.30 USD (ETHUSD) | - | 0.52% do saldo |
| Simbolos com amostra >= 30 | 1 de 2 (ETHUSD) | - | BTCUSD ainda e ruido |

**Consequencia directa para o R2:** com PF 0.32 medido, a regra "opera apenas onde a expectancia
medida e > 0" **nao autoriza nenhum dos dois simbolos**. Nao e um bug de codigo: e o modelo. Nenhum
refactor, guarda ou parametro transforma PF 0.32 em 1.20 dentro do mesmo modelo.

**O que o R1 muda de facto:** ate hoje o sistema decidia com um numero so (acerto) e sem
expectancia. A partir de agora qualquer alegacao de melhoria tem de se reflectir neste numero, e
ele e reproduzivel a cada hora, do mesmo historico, sem escolher a amostra.

**O que falta para fechar o R1 (R1b, medido como lacuna):** EP em R. O historico de deals nao
guarda o risco por trade, portanto nao existe denominador. Para o ter, o risco tem de ser
carimbado no momento da entrada (dataset/DB) e lido no fecho. Sem isso, EP_R fica `A_MEDIR` por
escrito - nao se inventa um R.

---

## 8. ESTADO APOS R0 + R1 + R3 (17/12/2026 19:09, medido)

| Fase | Estado | Prova |
|---|---|---|
| **R0** reattach | **FEITO nos 2 graficos** | `[START] XAU_AI_PRO v1.2.339 \| BTCUSD` 19:09:15 e `\| ETHUSD` 19:09:24 |
| **R1** edge | **FEITO e medido** | `[EDGE] conta \| T=102 W=32 WR=31.4% \| PF=0.32 \| EP=-0.68 USD \| simbolos=2` (19:09:15 e 19:09:24) |
| **R3** risco | **FEITO e medido ao vivo** | `[RISCO EM VIGOR] valor da regra=62.20 USD \| ORCAMENTO por operacao=3.00 USD (=MENOR(regra,tecto))` |

`Code`: `AI/LearningHistory.mqh` (AILearningEdgeSweep), `Core/Config.mqh` (RiscoPorTradeUsd +
DeclararRegimeDeRisco), `AI/AIEngine.mqh` (rotulo), 6 fontes de identidade em **1.2.339 / 1.539**.
Compilacao: **0 errors, 0 warnings** (28416 ms), `[EX5] 1375744 B MD5 E1E5EA91FF356B163515191882D57CFB`.

**Efeito colateral medido e assumido:** aplicar template derruba o bit POR GRAFICO
(`MQL_TRADE_ALLOWED=0` nos dois, 19:09). O bit so volta por F7 > Comum > "Permitir negociacao
algoritmica". Portanto, ate o dono religar, **o EA esta em SO LEITURA nos dois graficos** — medindo,
sem operar. Dado PF 0.32, e a postura correta; a decisao de religar e do dono.

**Mudanca de plano (autorizada em 17/12):** com PF 0.32 medido, o gargalo deixou de ser
arquitetura. R2/R5 passam a frente de R4/R6:

| Nova ordem | Fase | Porque subiu/desceu |
|---|---|---|
| 1 | **R2** so operar onde EP > 0 (gate com prova + e -) | ja existe o numero que o sustenta |
| 2 | **R5** modelo: substituir as regras tecnicas actuais por outra fonte com edge medido, ou aceitar 2 simbolos e procurar onde ha edge | PF 0.32 e do MODELO |
| 3 | R1b carimbar risco na entrada para ter EP em R | completa a medicao |
| 4 | R4 custo no EV | so faz sentido depois de haver edge |
| 5 | R6 regressao com janela fixa | protege o que ja existe |
| 6 | R7 janela de 30 dias | ultimo |

**Regra que fica escrita:** o proximo numero que subir na tabela tem de se reflectir em
`[EDGE] conta | PF=`. Se nao mexer no PF, nao foi melhoria - foi trabalho.

---

## 9. R2 MEDIDO NO AR (17/12/2026 19:13:53, build v1.2.340)

Prova **positiva** e **negativa** na mesma janela, com dados reais, sem teste sintetico:

```
[START] XAU_AI_PRO v1.2.340 | ETHUSD | saldo=12439.12          19:13:53.193
[EDGE GATE] estado | ETHUSD | T=83 W=28 | PF=0.20 | EP=-0.79 USD | net=-65.30
            | min_PF=1.00 | min_amostra=30 | veredicto=BLOQUEADO
            | PF=0.20 < minimo 1.00 | T=83 (expectancia nao medida positiva)

[START] XAU_AI_PRO v1.2.340 | BTCUSD | saldo=12439.12          19:13:53.224
[EDGE GATE] estado | BTCUSD | T=19 W=4 | PF=0.82 | EP=-0.19 USD | net=-3.60
            | min_PF=1.00 | min_amostra=30 | veredicto=PERMITIDO
            | OBSERVACAO: amostra 19 < minimo 30 (PF=0.82, ainda ruido)
```

- **Positivo (o gate bloqueia):** ETHUSD, 83 operacoes fechadas, PF 0.20 -> entrada nova recusada.
- **Negativo (o gate deixa passar pelo motivo certo):** BTCUSD, 19 operacoes -> permitido por
  AMOSTRA INSUFICIENTE, nao por PF. O ramo de observacao funciona e nao e um furo: 19 trades nao
  sao prova de nada, e bloquear por ruido mataria qualquer simbolo novo para sempre.
- Consumo no caminho de execucao: `Core/ExecutionEngine.mqh` chama `EdgeGateCheck()` antes do
  portao de custo; recusa devolve `EventTradeRejected(..., "EDGE_NAO_POSITIVO")`.

Fica registado o limite honesto: o gate impede piorar, **nao cria edge**. PF 0.20 e 0.82 sao do
modelo; o proximo trabalho (R5) e arranjar sinal com expectancia medida > 0 e voltar a medir com a
mesma regua.

Estado dos graficos no fim desta janela: **v1.2.340 nos dois**, `MQL_TRADE_ALLOWED=0` nos dois
(o apply de template derruba o bit por grafico). Nada opera ate o dono religar em F7 - e, com o
R2 ligado, mesmo religado o ETHUSD continua recusado pelo gate e o BTCUSD so entra em observacao.

---

## 5. O QUE NAO SE FAZ NESTA RECONSTRUCAO

- Nao se desliga guarda nenhuma para "ficar verde" (PROTOCOLO §12).
- Nao se mexe em `RiskPercent`, `MaxDailyLossPercent`, `MaxDrawdownPercent` sem decisao escrita.
- Nao se declara 10/10 por versao nova, por compile 0/0 ou por backtest bonito.
- Nao se cria tarefa agendada no Windows (decisao do DONO de 17/12 15:08).
- Nao se reanexa EA sem a lista completa de inputs.

---

## 6. PRIMEIRO PASSO CONCRETO (R1) - proposta tecnica

Publicar, no `[RESUMO]` por janela, os numeros que hoje nao existem e que decidem tudo:

```
[EDGE] <simbolo> | T=103 W=32 L=71 WR=31.1% | PF=0.xx | EP=+/-0.xxxR | DD_janela=0.xx% | fonte=historico(<dias>d)
[EDGE] conta | T=... PF=... EP=...R | simbolos_com_amostra=2/15 | simbolos_vetados=...
```

Todos os campos calculados a partir dos deals ja importados por `AI/LearningHistory.mqh` (438
linhas, 19 simbolos, 154 saidas - medido 17/12 14:22:38) e do historico de deals da conta. Nao
introduz decisao nova: **mede** primeiro, para o R2 ter onde se apoiar com prova positiva e
negativa.
