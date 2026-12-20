# NOTA DELTA - P1.3822 - SONDA DE BASE DE DADOS EM PROCESSO ISOLADO

- Autor: agente DELTA (equipa ALFA-DELTA)
- Data: 12/12/2026, 19:22-19:35 (hora local do terminal)
- Entrega: P1.3822 - SONDA. **NAO e' um build do EA.** Nenhum ficheiro do EA foi
  alterado nesta entrega; a identidade continua a ser a do P1.3821: v1.2.323 /
  1.523 nas seis fontes.
- Alcance: responder, com medida e em processo isolado (Strategy Tester,
  agente 127.0.0.1:3000, build 6380), a' pergunta que ficou aberta no P1.3819:
  **a base de dados do EA pode existir sem DLL?**
- Nada nesta nota declara 10/10. Nada nesta nota autoriza reanexar o EA.

---

## 1. Porque em isolamento

O P1.3819 fechou o crash do v1.2.321 removendo a DLL, mas deixou uma pergunta
sem resposta: se o problema era a ABI do `#import`, entao uma base de dados
nativa (API `Database*` do MQL5) resolveria o assunto sem DLL, sem permissao
de DLL e sem o risco de derrubar o EA. Testar isso no forward nao e' opcao: o
build anterior derrubou as DUAS instancias. Tudo foi medido no agente do
tester, que corre num processo separado do terminal.

A sonda `MQL5\Experts\XAI_SqliteAbiProbe.mq5` **nao negoceia, nao le mercado e
nao toca na base de producao**: usa apenas nomes de ficheiro com sufixo
`_probe`.

---

## 2. Medicoes (todas com o mesmo ini: BTCUSD M15, 2026-12-01 a 2026-12-02)

| # | run_id | versao da sonda | resultado medido |
|---|---|---|---|
| 1 | 7718547067531659428 | v1.00 `#import sqlite3.dll` | `sqlite3_libversion_number() = 3045003` (a DLL carrega e executa) e depois **Access violation at 0x0000000000000000 write to 0x0000000000000000** dentro do `sqlite3_open`, mesmo com o 2o parametro `long &` de 8 bytes |
| 2 | 7718548618693225653 | v1.01 nativa, caminho absoluto | `DatabaseOpen` -> `INVALID_HANDLE`, **erro 5002** (nome de ficheiro invalido). Sem crash: recusa |
| 3 | 7718548951245717920 | v1.02 nativa, nome relativo | `DatabaseOpen` ABRIU; CREATE/INSERT/SELECT OK. **VEREDICTO=NATIVA_OK** |
| 4 | 7718549264814770987 | v1.03 caminhos + esquema real | subpasta OK (mesmo sem existir), raiz `MQL5\Files` OK, **`..\Experts` RECUSADO (5002)**; schema e SQL reais do DatabaseManager OK; base com **24576 bytes** em disco. **VEREDICTO=ESQUEMA_OK** |
| 5 | 7718548461994158408 | EA trivial `XAI_TesterSanity` | `[SANITY] OnInit executou ... | expert=XAI_TesterSanity` e teste concluido: **a infraestrutura do tester esta sa** |
| 6 | 7718549609897580511 | v1.04 com o modulo do projecto | `TradeLoggerSQLiteInit=SIM`, `InsertTrade=SIM`, `GetTradeByTicket(9910001)=SIM` com `BTCUSD 10.00 0.01 PROBE`, `GetTotalTrades()=1`, `GetTotalProfit()=10.00`, 16384 bytes em disco. **VEREDICTO=MODULO_OK** |

Relatorio persistente (sobrevive ao agente):
`Common\Files\xai_sqlite_abi_report.txt`.

### 2.1 Dois runs silenciosos, e o que os explicou

Os runs das 19:27 e das 19:29 devolveram `stopped` mas **nao escreveram uma
unica linha**, nem no journal do tester nem no relatorio: o journal do tester
mostra `connecting` -> `connected` -> `authorized` -> `testing of ...` e logo
`disconnected` / `connection closed`, sem `common synchronization completed`.
Depois do run de sanidade (linha 5 da tabela), **a mesma sonda, sem ser
recompilada, correu por inteiro** (linha 6). Isto e' um facto medido: a
infraestrutura nao estava avariada, o agente e' que vinha num estado mau do
access violation de 19:24. Fica registado sem causa raiz provada: a saida
perdida e' consistente com o agente morrer antes de escoar o buffer, mas nao
foi possivel ler o log do agente (fica fora das raizes permitidas).

---

## 3. O que ficou provado, com numeros

**F1 - A via `#import "sqlite3.dll"` esta' FECHADA com prova.** A DLL carrega
(3045003) e o `sqlite3_open` mata o processo mesmo com o 2o parametro a 8
bytes: o MQL5 entregou NULL como `sqlite3**`. A hipotese do P1.3819 (largura do
parametro) estava **incompleta**. Nao vale a pena insistir nesta via.

**F2 - A API nativa `Database*` funciona neste build, e tem uma regra de
caminho que ninguem tinha medido:** aceita nome **relativo a `MQL5\Files`**
(inclusive subpasta inexistente, que ela propria cria) e **recusa** caminho
absoluto `C:\...` **e** recusa `..\` com **erro 5002**.

**F3 - O DatabaseManager nunca precisou de DLL.** As quatro tabelas e as cinco
instrucoes reais (`InsertTrade`, `UpdateTrade`, `InsertTick`, `InsertDecision`,
`InsertError`) correm sem alteracao na via nativa, com `profit*100` a devolver
1234 para 12.34 e 24576 bytes gravados.

**F4 - O modulo que o projecto ja' escreveu para isto funciona.** O
`Monitoring/TradeLoggerSQLite.mqh` (SQLite nativo, prepared statements,
`DatabaseBind`) compila 0 errors / 0 warnings e faz round-trip completo no
tester. Ele esta' **atras da macro `XAI_USE_TRADELOG_SQLITE`, desligada**, com
o comentario em `XAU_AI_PRO.mq5` (linha ~1347) a dizer *"precisa de Database.mqh,
que nao existe"*. **Esse motivo esta' obsoleto**: e' o proprio cabecalho do
modulo (P2.11, v1.2.121) que declara que o include foi removido e que o SQLite
e' nativo da linguagem. O portao ficou fechado por um motivo que ja' nao existe.

**F5 - Existe um input morto.** `DatabasePath` (declarado em
`Core/Config.mqh:1080`, valor nos dois graficos: `XAU_AI_PRO.db`) **nunca e'
lido**. O `DatabaseManager::Init()` monta o caminho sozinho:
`TERMINAL_DATA_PATH + "\\MQL5\\Experts\\XAU_AI_PRO\\Enterprise\\Data\\xau_ai_pro.db"`.
Duas consequencias medidas: (a) o operador configurou um caminho e o EA ignora-o;
(b) **esse caminho absoluto seria recusado pela via nativa (5002) mesmo com a
ABI corrigida** - a base nunca nasceria em `Enterprise\Data`.

---

## 4. Consequencia: ha' dois caminhos, ambos sem DLL

**Caminho A (menor e ja' provado) - ligar o que existe.**
Remover o portao `#ifdef XAI_USE_TRADELOG_SQLITE` (e o comentario obsoleto) para
o `TradeLoggerSQLite` entrar no build, com o caminho vindo do input
`DatabasePath` (ja' e' relativo, logo a via nativa aceita-o tal como esta').
Nao escreve SQL novo: e' o modulo que acabou de passar o teste 6.

**Caminho B (maior) - portar o `DatabaseManager` para a via nativa.**
Substituir o `#import` e os stubs por `DatabaseOpen/Execute/Prepare/Bind/Read`,
ler o caminho do input `DatabasePath`, criar a pasta por `FolderCreate` e
publicar o erro real (handle e codigo) em vez de "Failed". O SQL ja' esta'
provado (teste 4); o que muda e' o motor por baixo.

Recomendacao: **A primeiro**, numa entrega propria, com o build a compilar 0/0
e um run de tester com o EA real antes de qualquer reanexo; **B depois**, ou no
mesmo ciclo se o dono quiser as duas coisas - mas nunca as duas as cegas.

---

## 5. O que NAO foi feito nesta entrega

- Nenhum ficheiro do EA foi alterado. Nenhum build novo. As seis fontes de
  identidade continuam em v1.2.323 / 1.523 (P1.3821).
- Nenhum parametro de risco, lote, alvo, stop, spread, preco, RR, confianca de
  IA ou regra de entrada/saida foi tocado.
- Nenhuma base de producao foi criada, lida ou apagada. Os ficheiros usados sao
  `xau_ai_probe.db`, `xau_logger_probe.db` e `xai_native_probe.db`, na sandbox
  do agente.
- O EA **nao** foi reanexado aos graficos: `chart_add_expert` sem a lista
  completa repoe os defaults compilados e mudaria os parametros de risco.
- Nao foi criado `Files\XAU_AI_PRO\secrets.d\copilot_token.txt` (passo do dono).
- Nao se declara 10/10 em sitio nenhum.

---

## 6. Estado do forward no fim desta entrega

- Graficos: BTCUSD M15 (chart 120909139546997) e ETHUSD M15 (chart
  120925193295304), perfil `XAI_FWD_BTC_ETH_M15`, EA anexado nos dois com a
  lista completa de inputs afinados (`MagicNumber=2026001`, `RiskPercent=0.5`,
  `MaxDailyLossUsd=5.0`, `StopLossPoints=3500`, `TakeProfitPoints=25000`,
  `MinAIConfidence=35.0`, `AIAuthorityMinScore=70.0`, `EnableDatabase=true`,
  `DatabasePath=XAU_AI_PRO.db`, ...).
- Binario em memoria: v1.2.322 (o v1.2.323 compilado esta' em disco, nao
  carregado). A base de dados continua DESATIVADA por build, o que e' o estado
  que o P1.3819 deixou e o unico seguro ate' a decisao acima.
- O EA nao foi tocado por esta sonda: ela corre no agente do tester.

---

## 7. Ficheiros desta entrega

| Ficheiro | Papel |
|---|---|
| `MQL5\Experts\XAI_SqliteAbiProbe.mq5` | sonda v1.04, 0 errors / 0 warnings, nao negoceia |
| `MQL5\Experts\XAI_SqliteAbiProbe.ex5` | binario da sonda |
| `MQL5\Experts\XAI_TesterSanity.mq5` / `.ex5` | EA trivial que provou que o tester estava sao |
| `MQL5\Profiles\Tester\xai_sqlite_abi_probe.ini` | configuracao do tester |
| `MQL5\Profiles\Tester\xai_tester_sanity.ini` | configuracao do teste de sanidade |
| `Common\Files\xai_sqlite_abi_report.txt` | relatorio acumulado das medicoes |
| esta nota | registo |

---

## 8. Proximo passo proposto (aguarda autorizacao)

P1.3823 - Caminho A: ligar o `TradeLoggerSQLite` (remover o portao obsoleto,
ler o caminho do input `DatabasePath`, publicar origem e erro reais no journal),
compilar 0/0, correr o EA real em tester (backtest curto) e so depois decidir
reanexo. Se o dono preferir, P1.3823 faz A **e** B no mesmo ciclo, com os dois
validados em tester antes de qualquer grafico.

Nada disto avanca sem resposta do dono, e nada disto muda parametros de risco.
