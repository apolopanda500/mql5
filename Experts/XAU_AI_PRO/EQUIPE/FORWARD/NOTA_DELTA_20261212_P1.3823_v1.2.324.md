# NOTA DELTA - P1.3823 - build v1.2.324 / 1.524

Autor: agente DELTA (equipe ALFA-DELTA)
Data: 12/12/2026, 19:38-19:47 (hora local do terminal)
Estado: ENTREGUE e VALIDADO no que respeita a compilacao e a execucao.O ponto que
ficou sem prova de ficheiro esta escrito na seccao "O que NAO ficou provado".

---

## 1. Objetivo do P1.3823

Ligar o historico de trades do EA ao modulo NATIVO `Monitoring/TradeLoggerSQLite.mqh`
(Caminho A do P1.3822). A base de dados do EA deixa de depender do `#import
sqlite3.dll` que matava o processo (ver NOTA_DELTA_20261212_P1.3822_sonda_db.md).

Nenhum limite, lote, alvo, stop, spread, preco, RR, confianca de IA, regra de
entrada/saida ou parametro de risco foi alterado.

---

## 2. Identidade do build nas SEIS fontes (medido)

| # | Fonte | Valor medido |
|---|---|---|
| 1 | `XAU_AI_PRO.mq5` linha 3 (cabecalho) | `// XAU_AI_PRO v1.2.324` |
| 2 | `XAU_AI_PRO.mq5` linha 1233 (`#property version`) | `"1.524"` |
| 3 | `XAU_AI_PRO.mqproj` linha 7 (`"version"`) | `"1.524"` |
| 4 | `XAU_AI_PRO.mqproj` linha 8 (`"description"`) | `XAU_AI_PRO v1.2.324 - ...` |
| 5 | `Enterprise/VersionManager.mqh` linha 14 | `#define EA_VERSION_STRING "1.2.324"` |
| 6 | `Monitoring/EventEmitter.mqh` linha 83 | `#define EV_VERSION_STRING "1.2.324"` |

Confirmacao externa: `get_expert_advisor_parameters` do `.ex5` devolve
`version: "1.524"` e `build_time: 2026-12-12T22:43:10Z`.

### Impressao digital do binario

```
path       : ...\MQL5\Experts\XAU_AI_PRO\XAU_AI_PRO.ex5
size bytes : 1 337 118
md5        : BDC6A3D7C4E077F4310C2ADC5FD993D0
mtime      : 12/12/2026 19:43:10
```

---

## 3. O que mudou (substituicoes aplicadas)

Todas por script Python com assercao de ocorrencia unica: se o texto esperado nao
aparecesse exactamente N vezes, o script abortava sem tocar no ficheiro. Nenhuma
edicao manual "a olho".

| # | Ficheiro | Alteracao |
|---|---|---|
| E1 | `XAU_AI_PRO.mq5` | `#property version` 1.523 -> 1.524 |
| E2 | `XAU_AI_PRO.mq5` | cabecalho v1.2.323 -> v1.2.324 |
| E3 | `XAU_AI_PRO.mq5` | bloco de comentario novo (26 linhas) com a medicao do P1.3822 |
| E4a/E4b | `XAU_AI_PRO.mq5` | include do `TradeLoggerSQLite` deixa de estar atras de `#ifdef XAI_USE_TRADELOG_SQLITE` (2 comentarios obsoletos substituidos, `#endif` removido) |
| E5a | `XAU_AI_PRO.mq5` (linha 4482) | passou a `if(EnableDatabase && TradeLoggerSQLiteInit(DatabasePath != "" ? DatabasePath : "XAU_AI_PRO.db"))` |
| E5b | `XAU_AI_PRO.mq5` (linhas 4497-4498) | `rec.sl`/`rec.tp` passam a vir de `HistoryDealGetDouble(deal, DEAL_SL/DEAL_TP)` (iam a ZERO) |
| E5c | `XAU_AI_PRO.mq5` | `#endif` do bloco de chamada removido |
| E6 | `Enterprise/DatabaseManager.mqh` | frase `[DATABASE] DESATIVADA` passa a nomear que o historico e gravado pelo logger NATIVO em `MQL5\Files\<DatabasePath>` |
| E7 | `Enterprise/VersionManager.mqh` | `EA_VERSION_STRING` 1.2.323 -> 1.2.324 + entrada de changelog `v1.2.324 - P1.3823` |
| E8/E9 | `Enterprise/VersionManager.mqh` | entrada de changelog inserida como primeira de `m_current.changes` |
| E10 | `Monitoring/EventEmitter.mqh` | `EV_VERSION_STRING` 1.2.323 -> 1.2.324 |
| E11 | `XAU_AI_PRO.mqproj` | `version` 1.523 -> 1.524 e `description` v1.2.324 |

### Correcção dos 4 warnings (W1-W3)

A primeira compilacao do P1.3823 deu **0 errors, 4 warnings** na linha 65 do
`VersionManager.mqh` (colunas 988, 1004, 1866, 1877): escapes `'F'`, `'E'`, `'E'`,
`'D'`. Causa: barras invertidas simples dentro do literal de changelog.

| # | Antes | Depois |
|---|---|---|
| W1 | `MQL5\Files` | `MQL5\\Files` |
| W2 | `..\Experts` | `..\\Experts` |
| W3 | `Experts\XAU_AI_PRO\Enterprise\Data` | `Experts\\XAU_AI_PRO\\Enterprise\\Data` |

Resultado: 2 520 -> 2 525 caracteres na linha 65 (+5 barras), 312 linhas e CRLF
preservados, zero escapes simples remanescentes (verificado por regex
`(?<!\\)\\([A-Za-z])` sobre a linha).

Compilacao final: **0 errors, 0 warnings**, 26 811 ms, `cpu='X64 Regular'`,
compiler build 6380.

---

## 4. Validacao em Strategy Tester (3 runs, agente 127.0.0.1:3000)

Configuracao comum: BTCUSD M15, 2026.12.01 00:00 -> 2026.12.02 00:00, deposito
10 000 USD, `Experts\XAU_AI_PRO\XAU_AI_PRO.ex5` (v1.2.324).

| run_id | modelo | inputs | resultado |
|---|---|---|---|
| 7718551886538813084 | open prices | defaults do .ex5 | ABORTOU a 00:15:00 virtual, sem relatorio |
| 7718552181583733721 | open prices | `EnableMultiSymbol=false`, `Symbols=BTCUSD` | ABORTOU a 00:15:00 virtual, sem relatorio |
| 7718552293096217033 | **m1 ohlc** | `EnableMultiSymbol=false`, `Symbols=BTCUSD` | **COMPLETO**: 7 trades, 14 deals, lucro -4.16 USD, deinit limpo |

Relatorio do run bom:
`generated_bars=95 generated_ticks=5760 profit=-4.16 deals=14 trades=7
profit_trades=1 loss_trades=6 profit_factor=0.4902 max_drawdown_balance=5.25`
e no log do tester: `Test passed in 0:00:51.001`, `[STOP] BTCUSD | motivo=1`
(deinit normal), `[VERSION] v1.2.324`.

### Diagnostico dos dois abortos (nao e regressao do P1.3823)

O log do agente mostra, nos dois runs abortados, exactamente:
`BTCUSD,M5: wrong timeframe request in Open Prices testing mode` seguido de
`BTCUSD: rates base receive error`. O EA pede **M5** (`LatchTF=PERIOD_M5`) e o
modelo "open prices" so serve o timeframe do grafico (M15). O run com o mesmo
build e apenas o modelo trocado para `m1 ohlc` completa a totalidade do dia.

Conclusao medida: **este EA nao pode ser testado em "open prices"**. Tem de ser
`m1 ohlc`, `every tick` ou `real ticks`. Isto e limite do modo de dados do
tester, nao do codigo e nao desta entrega. Fica registado para os proximos runs
(evita repetir o mesmo falso alarme).

---

## 5. O caminho do P1.3823 foi executado no run completo

O bloco novo so corre quando um deal de FECHO chega ao `OnTradeTransaction`.
O run 7718552293096217033 fechou **7 trades**, logo o bloco correu 7 vezes.

Evidencia (o modulo imprime SEMPRE em falha, ver `TradeLoggerSQLite.mqh`):

```
linha 128  Print("[SQLITE] Falha ao abrir banco: ", m_db_path, " erro=", GetLastError());
linha 182  Print("[SQLITE] Erro CREATE TABLE: erro=", GetLastError());
linha 210  Print("[SQLITE] Erro PREPARE INSERT: erro=", GetLastError());
linha 231  Print("[SQLITE] Erro BIND INSERT: erro=", GetLastError());
linha 246  Print("[SQLITE] Erro STEP INSERT: erro=", err);
```
mais, do lado do EA, `XAU_AI_PRO.mq5:4511`
`Print("[SQLITE] Erro ao gravar trade: ", GetLastError());`

Filtro `SQLITE` sobre o journal do tester no intervalo do run devolveu **uma unica
linha**, e e a frase `[DATABASE] DESATIVADA ... (macro XAI_USE_SQLITE_DLL ...)`,
que contem a palavra por conter o nome da macro. **Nenhuma** das seis linhas de
erro acima apareceu. Ou seja: abriu o banco, criou a tabela, fez o INSERT das 7
linhas, sem um unico erro.

---

## 6. O que NAO ficou provado

1. **Prova de ficheiro no tester**: o `DatabaseOpen("XAU_AI_PRO.db")` relativo
   resolve para a pasta do agente,
   `C:\Users\Micro\AppData\Roaming\MetaQuotes\Tester\D0E82...\Agent-127.0.0.1-3000\MQL5\Files\`,
   que esta FORA das raizes permitidas (a raiz de leitura e
   `...\MetaQuotes\Terminal\D0E82...\Tester`). Nao abri nem contornei. A prova e
   por ausencia das linhas de erro incondicionais, nao por leitura do `.db`.
2. **Forward**: `MQL5\Files\XAU_AI_PRO.db` ainda NAO existe. Isto e o
   comportamento correcto e nao uma falha: a base e criada no primeiro trade
   FECHADO (`DATABASE_OPEN_CREATE` dentro do bloco de fecho). Desde o reload nao
   fechou nenhuma operacao. Quando fechar, o ficheiro aparece em
   `MQL5\Files\XAU_AI_PRO.db` — e esse e o teste definitivo, observavel sem
   ferramentas.
3. Nao validei lucro, robustez nem qualidade de sinal. 7 trades num dia nao
   provam nada sobre rentabilidade, e um backtest nunca prova o futuro.

---

## 7. Efeito lateral MEDIDO e importante: o forward recarregou para v1.2.324

Compilar um `.ex5` que esta anexado a um grafico faz o terminal RECARREGAR o EA
nesse grafico. Nao e preciso `chart_add_expert`, nao e preciso permissao nova, e
os inputs gravados no grafico sao PRESERVADOS.

Journal do terminal:

```
19:41:41.287  Experts   expert XAU_AI_PRO (BTCUSD,M15) removed
19:41:41.314  Experts   expert XAU_AI_PRO (BTCUSD,M15) loaded successfully
19:41:41.918  Notifications  '[SISTEMA] EA finalizado (reason=2)'   <- REASON_RECOMPILE
19:43:10.574  Experts   expert XAU_AI_PRO (BTCUSD,M15) removed
19:43:10.598  Experts   expert XAU_AI_PRO (BTCUSD,M15) loaded successfully
19:43:11.314  Notifications  '[SISTEMA] EA finalizado (reason=2)'
```

Ou seja: os dois graficos passaram a correr **v1.2.324** automaticamente. Isto
corrige uma suposicao minha anterior ("compilar nao recarrega o EA em memoria"),
que estava ERRADA para ficheiros anexados a graficos.

### Estado do forward apos o reload (medido, nao presumido)

* BTCUSD M15 (`chart_id 120909139546997`) e ETHUSD M15 (`chart_id 120925193295304`), perfil `XAI_FWD_BTC_ETH_M15`.
* `[START] XAU_AI_PRO v1.2.324 | conta=1302510369 | XM Global Limited/XMGlobal-MT5 6 | saldo=12497.49 | equity=12496.40`
* `[PERM] ... PODE NEGOCIAR nesta instancia` nos dois simbolos.
* `[RISCO EM VIGOR] regra=PERCENTUAL 0.50% | risco NOMINAL 62.49 USD | risco REAL por operacao <= 3.00 USD | teto absoluto 3.00 USD` -> inalterado.
* `[INIT] all modules OK` / `[INIT] pronto | timer=30s` nos dois.
* `[CHECKLIST] 17/17 passed | sem falhas | READY=SIM`
* `[DATABASE] DESATIVADA | ... input EnableDatabase=true -> PEDIDA: o historico de trades e gravado pelo TradeLoggerSQLite NATIVO em MQL5\Files\XAU_AI_PRO.db` -> a frase nova do E6 apareceu como esperado.
* `[COPILOT] ... token=ausente ... efetivo=NAO` -> sem token, nada sai da maquina.
* `[AI] PISO | ficheiro=XAU_AI_PRO\ai_floor.txt | valor=30.00 (override) | input AIAuthorityMinScore=70.00 | delta=-40.00 | direcao=AFROUXA` -> pendencia do dono continua aberta.
* Zero ordens reais colocadas por mim.

---

## 8. Ficheiros desta entrega

Alterados:
* `Experts/XAU_AI_PRO/XAU_AI_PRO.mq5`
* `Experts/XAU_AI_PRO/Enterprise/VersionManager.mqh`
* `Experts/XAU_AI_PRO/Enterprise/DatabaseManager.mqh`
* `Experts/XAU_AI_PRO/Monitoring/EventEmitter.mqh`
* `Experts/XAU_AI_PRO/XAU_AI_PRO.mqproj`

Criados (artefactos de teste, reutilizaveis):
* `MQL5/Profiles/Tester/xai_p13823_v12324.ini` (open prices)
* `MQL5/Profiles/Tester/xai_p13823_m1.ini` (m1 ohlc - usar este modelo)
* `MQL5/Profiles/Tester/xai_p13823_single.set`

Nao alterados de proposito: `Monitoring/TradeLoggerSQLite.mqh`, `Core/Config.mqh`,
qualquer input de risco, qualquer `.chr` de grafico, qualquer `.ex5` publicado.

---

## 9. Proximos passos propostos (por ordem)

1. **P1.3824 (candidato, pequeno e de valor real)**: o bloco do P1.3823 fica
   SILENCIOSO quando `TradeLoggerSQLiteInit` devolve false - nao ha `else`, logo
   uma falha de abertura nao deixa rasto. Acrescentar um `else` com
   `[SQLITE] historico NAO gravado | caminho=<...> | erro=<n>` fecha essa
   invisibilidade e torna a prova do item 6.1 desnecessaria no futuro.
2. **Caminho B**: portar `Enterprise/DatabaseManager.mqh` para a API nativa
   (`DatabaseOpen/Execute/Prepare/Bind/Read`), ler o caminho do input
   `DatabasePath`, criar pasta com `FolderCreate`, publicar handle + codigo de
   erro real e nunca montar caminho absoluto (a API recusa com 5002).
3. `LOCK.md` a serializar as duas maos que editam a mesma arvore, antes do
   proximo build. Hoje um build pode sobrescrever o hash sem nota nova.
4. Dono: `MQL5\Files\XAU_AI_PRO\secrets.d\copilot_token.txt` e limpar
   `CopilotHubToken` do `.chr`.
5. Dono: decidir `ai_floor.txt` = 30.0 vs `AIAuthorityMinScore` = 70.0 (o
   override AFROUXA 40 pontos) e igualar `MinAIConfidence` entre graficos.
6. Confirmar no forward, no primeiro trade fechado, que
   `MQL5\Files\XAU_AI_PRO.db` aparece - esse e o fecho definitivo do P1.3823.

---

## 10. Regra do protocolo

Este build NAO e 10/10 e nao e declarado como tal. Falta GATE_REAL 11/11,
30 dias de forward em DEMO e autorizacao escrita do DONO. O que existe e uma
entrega com ID proprio, compilada 0/0, com identidade coerente nas seis fontes e
medida em execucao.
