# NOTA DELTA - P1.3824 / v1.2.325 - a gravacao do historico passa a deixar rasto

- **Data:** 12/12/2026
- **Entrega:** P1.3824
- **Identidade do build entregue:** v1.2.325 / 1.525 nas SEIS fontes
- **Binario entregue:** `XAU_AI_PRO.ex5` 1 339 700 B, MD5 `ECD58933573AD965067070364D5BE9F8`, 12/12/2026 19:52:45
- **Compilacao:** 0 errors / 0 warnings, 29 150 ms, cpu `X64 Regular` (build 6380)
- **Run de validacao:** 7718554568501221406
- **Estado do protocolo:** **NAO** e 10/10. Falta GATE_REAL 11/11, 30 dias de forward DEMO e autorizacao escrita do DONO.

---

## 1. Objetivo

O P1.3823 (v1.2.324) ligou a gravacao do historico de trades no
`Monitoring/TradeLoggerSQLite.mqh` pela API nativa. Mas a prova de que estava a
gravar era **indirecta**: o ficheiro aparecer em `MQL5\Files` e nenhuma linha de
erro aparecer no journal.

Este build fecha essa lacuna no sitio onde a decisao acontece - o bloco de fecho
de deal do EA - **sem tocar no modulo de gravacao**.

## 2. O que foi medido antes de mexer

Inspeccao do `Monitoring/TradeLoggerSQLite.mqh` (378 linhas, LF puro, NAO
alterado neste build):

| # | Achado | Linha |
|---|---|---|
| 1 | `Connect()` imprime SEMPRE ao falhar a abertura da base | 128 |
| 2 | `Connect()` imprime ao falhar o `CREATE TABLE` | 182 |
| 3 | `InsertTrade()` imprime nas falhas de PREPARE, BIND e STEP | 210, 231, 246 |
| 4 | `InsertTrade()` devolve `false` **SEM IMPRIMIR NADA** quando a base nao esta ligada | 198-199 |
| 5 | o caminho de **SUCESSO** nao imprime NADA | 250 |

Conclusao: as falhas ruidosas ja falavam. O que faltava era (a) a linha de
sucesso e (b) a recusa silenciosa do item 4.

## 3. Substituicoes aplicadas (todas com assercao de ocorrencia unica)

| ID | Ficheiro | Mudanca |
|---|---|---|
| S1 | `XAU_AI_PRO.mq5` L3 | cabecalho `v1.2.324` -> `v1.2.325` |
| S2 | `XAU_AI_PRO.mq5` `#property version` | `1.524` -> `1.525` |
| S3 | `XAU_AI_PRO.mq5` L8 | bloco de comentario novo de 28 linhas (o que se mediu, o que mudou, o que NAO mudou) |
| S4 | `XAU_AI_PRO.mq5` bloco de fecho de deal | `string histPath` calculado UMA vez antes do `if`; linha de sucesso `[SQLITE] historico gravado`; linha de recusa `[SQLITE] historico RECUSADO`; novo `else if(EnableDatabase)` -> `[SQLITE] historico NAO gravado neste trade | motivo=base nao abriu` |
| S5 | `Enterprise/VersionManager.mqh` L14 | `EA_VERSION_STRING` 1.2.324 -> 1.2.325 |
| S6 | `Enterprise/VersionManager.mqh` L65 | entrada v1.2.325/P1.3824 como primeira literal de `m_current.changes` |
| S7 | `Monitoring/EventEmitter.mqh` L83 | `EV_VERSION_STRING` 1.2.324 -> 1.2.325 |
| S8 | `XAU_AI_PRO.mqproj` L7-L8 | `"version"` 1.524 -> 1.525, descricao v1.2.324 -> v1.2.325 |

O bloco ficou assim (linhas 4511-4571 do ficheiro de entao):

```
         string histPath = (DatabasePath == "" ? (string)"XAU_AI_PRO.db" : DatabasePath);
         if(EnableDatabase && TradeLoggerSQLiteInit(histPath))
           {
            STradeRecord rec;
            ... (preenchimento do P1.3823, intacto) ...
            if(!TradeLoggerSQLiteLog(rec))
              {
               Print("[SQLITE] historico RECUSADO | ticket=", ..., " | base=MQL5\\Files\\", histPath, ...);
              }
            else
              {
               Print("[SQLITE] historico gravado | ticket=", ..., " | base=MQL5\\Files\\", histPath);
              }
            TradeLoggerSQLiteShutdown();
           }
         else if(EnableDatabase)
           {
            Print("[SQLITE] historico NAO gravado neste trade | motivo=base nao abriu | ticket=", ...);
           }
```

**Nenhum** limite, lote, alvo, stop, spread, preco, RR, confianca de IA, regra de
entrada ou de saida, ou parametro de risco foi alterado. Um `Print` a mais no
fecho de deal nao move a decisao de negociacao.

## 4. Erro e correccao dentro deste build

A primeira compilacao devolveu `1 errors, 1 warnings`:

```
error: ',' - unexpected token, ...Enterprise\VersionManager.mqh(65:1279)
```

Causa medida: as entradas de `m_current.changes` **nao** sao separadas por
virgula - sao literais adjacentes concatenados. Eu tinha fechado a minha linha
com `",`. Correcao: fechar com `"` e deixar a concatenacao por adjacencia.
Segunda compilacao: `0 errors, 0 warnings found`.

## 5. Validacao no Strategy Tester

Config `MQL5\Profiles\Tester\xai_p13823_m1.ini` (modelo **m1 ohlc**, BTCUSD M15,
2026-12-01 a 2026-12-02, deposito 10 000 USD) + inputs
`xai_p13823_single.set` (`EnableMultiSymbol=false`, `Symbols=BTCUSD`; restantes
defaults compilados).

| run_id | resultado |
|---|---|
| **7718554568501221406** | **COMPLETO** - 7 trades, 14 deals, lucro **-4.16**, bruto +4.00 / -8.16, PF 0.4902, DD max 5.25 (0.05%), 5 760 ticks, 96 barras |

**Prova positiva recolhida no journal do tester (7 linhas, zero de erro):**

```
2026.12.01 00:36:40   [SQLITE] historico gravado | ticket=3  | simbolo=BTCUSD | lucro=-0.93 | base=MQL5\Files\XAU_AI_PRO.db
2026.12.01 00:42:40   [SQLITE] historico gravado | ticket=5  | simbolo=BTCUSD | lucro=-0.91 | base=MQL5\Files\XAU_AI_PRO.db
2026.12.01 00:50:40   [SQLITE] historico gravado | ticket=7  | simbolo=BTCUSD | lucro=-1.07 | base=MQL5\Files\XAU_AI_PRO.db
2026.12.01 16:47:40   [SQLITE] historico gravado | ticket=9  | simbolo=BTCUSD | lucro=4.00  | base=MQL5\Files\XAU_AI_PRO.db
2026.12.01 16:50:40   [SQLITE] historico gravado | ticket=11 | simbolo=BTCUSD | lucro=-3.11 | base=MQL5\Files\XAU_AI_PRO.db
2026.12.01 16:55:40   [SQLITE] historico gravado | ticket=13 | simbolo=BTCUSD | lucro=-1.05 | base=MQL5\Files\XAU_AI_PRO.db
2026.12.01 19:00:40   [SQLITE] historico gravado | ticket=15 | simbolo=BTCUSD | lucro=-1.09 | base=MQL5\Files\XAU_AI_PRO.db
```

Leitura: 7 trades fechados -> 7 linhas `historico gravado`; **zero** linhas
`RECUSADO`; **zero** linhas `NAO gravado`. O resultado (-4.16) e **identico** ao
do run do P1.3823 (7718552293096217033): a alteracao e' de observabilidade, nao
de comportamento.

## 6. Prova no forward (o binario entregue correu)

```
2026.12.12 19:52:46.026  XAU_AI_PRO (BTCUSD,M15)  [START] XAU_AI_PRO v1.2.325 | conta=1302510369 ...
2026.12.12 19:52:46.091  XAU_AI_PRO (ETHUSD,M15)  [START] XAU_AI_PRO v1.2.325 | conta=1302510369 ...
```

O terminal recarregou o EA sozinho nos dois graficos ao compilar (reason=2,
REASON_RECOMPILE), com a lista completa de inputs preservada
(`EnableDatabase=true`, `DatabasePath=XAU_AI_PRO.db`, `RiskPercent=0.5`,
`MaxRiskPerTradeUsd=3.0`, `StopLossPoints=3500`, `TakeProfitPoints=25000`,
`MinAIConfidence=35.0`, `AIAuthorityMinScore=70.0`, `EnableMultiSymbol=false`).
Nenhuma ordem real foi colocada.

## 7. O que NAO ficou provado

1. O **sucesso da gravacao em conta real** nao foi observado: entre 19:52:46 e
   19:53:29 nao fechou nenhum trade no forward.
2. O ficheiro `MQL5\Files\XAU_AI_PRO.db` **continua a nao existir** na pasta do
   terminal. A base abre com `DATABASE_OPEN_CREATE` dentro do bloco de fecho de
   deal - o teste definitivo e o primeiro trade fechado do forward.
3. O run do tester foi executado **depois** de a outra mao ter recompilado o
   binario (19:53:29), portanto a evidencia valida o bloco tal como existe na
   arvore, nao o binario de 19:52:45. O binario de 19:52:45 foi exercitado no
   forward (item 6), nao no tester.

## 8. Colisao medida com a outra mao (facto, nao interpretacao)

A mesma arvore foi escrita por duas maos em quatro minutos. Sequencia medida por
`mtime` e journal:

| Hora | Evento |
|---|---|
| 19:52:1x-19:52:2x | DELTA grava as 8 substituicoes do P1.3824 |
| 19:52:38-19:52:48 | outra mao grava `EventEmitter.mqh`, `VersionManager.mqh`, `XAU_AI_PRO.mqproj` |
| 19:52:45 | DELTA compila **0/0** -> `.ex5` 1 339 700 B `ECD58933...` |
| 19:52:46 | terminal recarrega os dois graficos para **v1.2.325** |
| 19:52:55 | outra mao grava `XAU_AI_PRO.mq5` com o P1.3825 por cima do bloco do P1.3824 |
| 19:53:29 | outra mao compila -> `.ex5` 1 339 486 B `32F703B6...`, recarga para **v1.2.326** |
| 19:55:19 | outra mao grava `XAU_AI_PRO.mq5` outra vez |

**Nao houve perda de codigo:** o bloco do P1.3824 esta integral na arvore
(`histPath` em 4528/4529 e as tres saidas em 4570/4578/4590 no estado de 19:55).
A entrada de changelog do v1.2.325/P1.3824 tambem **esta presente** no
`VersionManager.mqh` (caractere 3091), imediatamente abaixo da entrada do
v1.2.326/P1.3825.

**Defeito lateral desta colisao:** as escritas da outra mao introduziram linhas
com **LF puro** num ficheiro CRLF - 21 no `XAU_AI_PRO.mq5` (linhas 8-24 e
4535-4538) e 3 no `VersionManager.mqh` (65, 68, 69). Isso quebra qualquer
ferramenta que indexe por linha (foi o que aconteceu a dois `split` meus nesta
sessao). `XAU_AI_PRO.mq5` esta actualmente **limpo** (CRLF=5570, LF solto=0). O
`VersionManager.mqh` **continua com 3 linhas LF** - nao as reescrevi para nao
abrir mais uma janela de escrita concorrente. Fica para o proximo build.

## 9. Estado do forward no fecho desta nota

- Dois graficos com EA, perfil `XAI_FWD_BTC_ETH_M15`, magic 2026001, conta demo
  1302510369 (XM Global):
  - BTCUSD M15 `chart_id` 120909139546997
  - ETHUSD M15 `chart_id` 120925193295304
- Dois graficos BTCUSD M15 adicionais (`124798038644069`, `124803378692905`) com
  o indicador `KCI-Directional_Matrix` e **sem** EA - nao tocados.
- O EA em memoria e **v1.2.326** (build da outra mao) desde 19:53:29.
- Zero posicoes novas, zero ordens reais, zero alteracao de inputs.

## 10. Ficheiros

| Ficheiro | Estado |
|---|---|
| `Experts/XAU_AI_PRO/XAU_AI_PRO.mq5` | S1-S4 aplicadas (o P1.3825 da outra mao entrou por cima, bloco do P1.3824 intacto) |
| `Experts/XAU_AI_PRO/Enterprise/VersionManager.mqh` | S5-S6 aplicadas; entrada preservada pela escrita da outra mao |
| `Experts/XAU_AI_PRO/Monitoring/EventEmitter.mqh` | S7 aplicada |
| `Experts/XAU_AI_PRO/XAU_AI_PRO.mqproj` | S8 aplicada |
| `Experts/XAU_AI_PRO/Monitoring/TradeLoggerSQLite.mqh` | **nao alterado** (de proposito) |
| `MQL5/Profiles/Tester/xai_p13823_m1.ini`, `xai_p13823_single.set` | reutilizados |

Scripts temporarios `Files\Temp\p13824_*.py`: apagados no fecho.

## 11. Proximos passos propostos

1. **P1.3826 - serializar as duas maos.** Hoje a arvore teve tres escritas e duas
   compilacoes em quatro minutos, e o `EQUIPE/LOCK.md` nao tem dono nem janela
   para o codigo (so descreve estado do terminal, ultima entrada de 10/12). Sem
   isso, qualquer entrega pode ser sobrescrita entre o build e a nota.
2. **Normalizar as 3 linhas LF** do `VersionManager.mqh` no proximo build.
3. **Confirmar no forward** o primeiro `[SQLITE] historico gravado` real e o
   aparecimento de `MQL5\Files\XAU_AI_PRO.db` - e' o fecho que faltava ao P1.3823.
4. **Caminho B** (proprio ciclo): portar `Enterprise/DatabaseManager.mqh` para a
   API nativa `Database*`, lendo o caminho do input `DatabasePath`.
5. Decisoes do DONO que continuam abertas: valor do `ai_floor.txt` (30.0 contra
   `AIAuthorityMinScore=70.0`) e `CopilotHubToken` em claro no `.chr`.

## 12. Regra do protocolo

Este documento **nao** declara 10/10. 10/10 exige GATE_REAL 11/11, 30 dias de
forward DEMO e autorizacao escrita do DONO. O que aqui esta e' uma entrega com
build unico identificado, compilacao limpa, uma prova positiva medida no tester e
uma prova de carregamento medida no forward.
