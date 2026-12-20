# NOTA DELTA - P1.3830 - v1.2.329 / 1.529 - o Caminho B

**Data:** 12/12/2026 21:55 - 22:04
**Dono da janela:** DELTA (`EQUIPE\LOCK_CODIGO.md`, janela 21:55 -> 22:04, fechada)
**Entrega:** **P1.3830** - `Enterprise\DatabaseManager.mqh` deixa a DLL e passa a API **nativa** `Database*`
**Base:** v1.2.328 (P1.3829) -> **v1.2.329 (P1.3830)**
**Regra respeitada:** um build = uma entrega com ID distinto; ID reservado antes de tocar em codigo (R1).

---

## 1. O que estava medido antes, sem interpretacao

Leitura integral de `Enterprise\DatabaseManager.mqh` as 21:56, com o forward a correr **v1.2.328**:

| Medida | Valor |
|---|---|
| linhas / bytes | 248 / 14 607 B |
| md5 | `CAC8CFAAF08D20CA5090724A39F2EA7B` |
| line endings | 197 CRLF + **53 LF solto** (divida antiga, nao tocada antes) |
| `#import "sqlite3.dll"` | presente, mas **desligado** por macro comentada desde o P1.3819 |
| caminho da base | montado com `TERMINAL_DATA_PATH` -> **ABSOLUTO** |
| chamadores no `.mq5` | 8 (`Init`, `Connect`, `LogStatus`, `Disconnect`, `InsertTrade`, `UpdateTrade`) |

Duas consequencias medidas, nao supostas:

1. **Com a macro desligada o modulo nunca gravou um byte** - imprimia `[DATABASE] DESATIVADA` e saia.
2. **Com a macro ligada o EA morreu no arranque** (Access violation, run `7718547067531659428`, P1.3819): a ABI x64
   do `#import` nao corresponde a assinatura `sqlite3_open(const char*, sqlite3**)`.
3. Alem disso, a API nativa **recusa caminho absoluto** (`DatabaseOpen` -> erro **5002**), logo nao bastava trocar
   o motor: o caminho tinha de mudar de forma.

Resumo: o modulo era **codigo morto por duas razoes independentes** - a DLL nao carrega e o caminho nao serve.

---

## 2. O que foi feito (oito decisoes de desenho, todas justificadas)

1. **Sai o `#import` e saem as quatro stubs do sqlite3.** Medido antes de remover: **0** referencias a `sqlite3_`
   em codigo fora deste ficheiro (os 4 hits restantes sao literais de changelog, que ficam como historia).
2. **Ligacao pela API nativa**: `DatabaseOpen`, `DatabaseExecute`, `DatabasePrepare`, `DatabaseBind`,
   `DatabaseRead`, `DatabaseFinalize`, `DatabaseClose` - exactamente os idioms ja' provados no
   `Monitoring\TradeLoggerSQLite.mqh` desde o P1.3823, com `DatabaseBind` **zero-based** e `DatabaseRead` a deixar
   **5126** (`XAI_ENT_NO_MORE_DATA`) num INSERT bem sucedido.
3. **Caminho RELATIVO a `MQL5\Files`** e `TERMINAL_DATA_PATH` fora do codigo.
4. **Ficheiro proprio `<DatabasePath>_enterprise.db`.** Motivo medido: a tabela `trades` do enterprise tem **12
   colunas** e a do logger tem **13**. No mesmo ficheiro, `CREATE TABLE IF NOT EXISTS` nao corrigiria nada (a tabela
   ja' existe) e **todos** os INSERT falhariam por contagem de colunas.
5. **O `Connect` respeita o input `EnableDatabase`.** Sem esta guarda, a via nativa passaria a gravar com o
   interruptor em `false` - coisa que nunca aconteceu com a DLL desligada. A guarda mudou de sitio, nao desapareceu.
6. **Sai o guarda `MQL_TESTER`.** Existia porque a DLL nao estava no agente do tester; a API nativa funciona la', e
   o build passa a poder ser provado em backtest em vez de ficar por medir.
7. **INSERT/UPDATE parametrizados com `DatabaseBind`.** Antes o SQL era concatenado: um apostrofo no simbolo ou no
   comentario partia a instrucao.
8. **`PRAGMA busy_timeout=1500`** no arranque, como no P1.3826 - dois graficos abrem o mesmo ficheiro.

`LogStatus()` passou a medir o estado real (handle aberto), em vez de depender de `#ifdef`. `Backup`/`Restore`
continuam codigo morto (0 chamadores) e so' o comentario foi reescrito: nao era o alvo deste acto.

---

## 3. Identidade nas sete fontes

| # | Fonte | Valor medido | Bytes / md5 / mtime |
|---|---|---|---|
| 1 | `XAU_AI_PRO.mq5` L3 | `// XAU_AI_PRO v1.2.329` | 267 373 / `2E926025281ECF5F9E6E68E4B0CC5714` / 21:58:00 |
| 2 | `#property version` | `"1.529"` (L1358) | idem |
| 3 | `.mqproj "version"` | `"1.529"` (L7) | 14 928 / `CD32C4E1E0A27B74FCD33ECAAD744FF5` / 21:58:00 |
| 4 | `.mqproj "description"` | `XAU_AI_PRO v1.2.329 - Expert Advisor...` (L8) | idem |
| 5 | `EA_VERSION_STRING` | `"1.2.329"` (L14) + entrada nova (L65) | 378 085 / `5AB8F09329B5BE8322C3882532F930FB` / 22:00:00 |
| 6 | `EV_VERSION_STRING` | `"1.2.329"` (L83) | 18 141 / `55B7B403BC43FC59BB32E93E0C357C82` / 21:58:00 |
| 7 | `.ex5` (journal) | **`[START] v1.2.329`** | 1 347 464 / `07B89176C9E14F9DBD2932261AA8D4BE` / 22:00:49 |

Line endings dos ficheiros tocados, medidos depois do build: `VersionManager.mqh` **316 CRLF / 0 LF / 0 CR**,
`DatabaseManager.mqh` **457 / 0 / 0**, `.mq5` **5 651 / 0 / 0**, `.mqproj` **643 / 0 / 0**,
`EventEmitter.mqh` **496 / 0 / 0**. O `TradeLoggerSQLite.mqh` continua em LF puro de proposito (nao foi tocado).

---

## 4. Build: o primeiro foi descartado, e isso e' parte da nota

| Build | Hora | Resultado | Destino |
|---|---|---|---|
| 1 | 21:58 | **0 errors, 1 warning** - `'F' - unrecognized character escape sequence`, `VersionManager.mqh(65:836)` | **DESCARTADO** |
| 2 | 22:00:49 | **0 errors, 0 warnings**, 32 311 ms, `X64 Regular` | **entrega** |

Causa do warning, medida e nao suposta: na entrada de changelog do P1.3830 escrevi `MQL5\Files` com **barra simples**
dentro de um literal, e `\F` nao e' escape valido. E' a **mesma classe** de defeito que o P1.3824 ja' tinha
corrigido (4 warnings iguais). Correccao: duplicar a barra (`MQL5\\Files`) na L65, com assercao de uma unica
ocorrencia, e recompilar.

Regra que fica escrita: **um binario com warnings nao e' entrega**, mesmo que exista no disco e mesmo que o EA
carregue. O `.ex5` do build 1 chegou a correr no forward as 21:58:36 (`[START] v1.2.329`), e essa linha e' prova de
que o terminal carrega binarios imperfeitos - nao e' prova de entrega.

---

## 5. Prova no forward, com as linhas reais

```
21:58:36.085  [START] v1.2.329 (build 1, descartado)
22:00:49.851  [DATABASE] Disconnected
22:00:50.127  XAU_AI_PRO (BTCUSD,M15)  [START] XAU_AI_PRO v1.2.329 | conta=1302510369 | XM Global Limited/XMGlobal-MT5 6 | simbolo=BTCUSD | saldo=12493.24 | equity=12493.87
22:00:50.212  XAU_AI_PRO (ETHUSD,M15)  [START] XAU_AI_PRO v1.2.329 | conta=1302510369 | XM Global Limited/XMGlobal-MT5 6 | simbolo=ETHUSD | saldo=12493.24 | equity=12493.87
22:00:50.223  [DATABASE] DatabaseManager inicializado | ficheiro=MQL5\Files\XAU_AI_PRO_enterprise.db | via=NATIVA (Database*), sem DLL
22:00:50.227  [DATABASE] Connected: MQL5\Files\XAU_AI_PRO_enterprise.db
22:00:50.227  [DATABASE] handle=aberto | ficheiro=MQL5\Files\XAU_AI_PRO_enterprise.db | ligada: DatabaseOpen obteve handle (via NATIVA, sem DLL)
```

Ficheiro criado e medido: `MQL5\Files\XAU_AI_PRO_enterprise.db`, **32 768 B**, mtime 22:00:49. Esquema lido em modo
somente-leitura (`mode=ro&immutable=1`):

```
tables: trades (12 colunas), ticks, decisions, errors
indexes: idx_ent_trades_symbol, idx_ent_trades_time
rows em trades: 0
```

**0 linhas e' o resultado esperado e nao um defeito**: nenhuma posicao fechou desde o reload das 22:00:50. O que
esta provado aqui e' `DatabaseOpen` + `CREATE TABLE` + `PRAGMA` pela via nativa, no ficheiro certo.

Forward vivo, medido as 22:02 na conta demo **1302510369**: saldo 12 493.24, equity 12 493.96, uma posicao do EA
aberta (`BTCUSD` buy 0.01, magic `2026001`, comentario `XAI_G1`, SL 47 594.15, TP 47 943.46). **Nenhum EA foi
reanexado**: o reload das 22:00:50 e' o do terminal ao recompilar.

---

## 6. Prova no Strategy Tester, e a duvida do guarda removido

Run **`7718587405899471463`**, `xai_p13823_m1.ini`, modelo `m1 ohlc`, BTCUSD M15, 2026.12.01 - 12.02, deposito
10 000:

| Metrica | v1.2.329 (este acto) | v1.2.328 | v1.2.326 |
|---|---|---|---|
| trades / deals | **7 / 14** | 7 / 14 | 7 / 14 |
| lucro | **-4.16** | -4.16 | -4.16 |
| profit factor | **0.4902** | 0.4902 | 0.4902 |
| drawdown | **5.25 (0.05%)** | 5.25 | 5.25 |
| linhas `[SQLITE] historico gravado` | **7** (tickets 3,5,7,9,11,13,15) | 7 (os mesmos) | 7 (os mesmos) |

E, pela primeira vez **sem DLL no agente do tester**, o modulo trabalhou la':

```
22:01:20.829  [DATABASE] DatabaseManager inicializado | ficheiro=MQL5\Files\XAU_AI_PRO_enterprise.db | via=NATIVA (Database*), sem DLL
22:01:20.829  [DATABASE] Connected: MQL5\Files\XAU_AI_PRO_enterprise.db
22:01:20.829  [DATABASE] handle=aberto | ... | ligada: DatabaseOpen obteve handle (via NATIVA, sem DLL)
22:02:08.937  [DATABASE] Disconnected
```

Era exactamente isto que o guarda `MQL_TESTER` escondia: antes, em backtest o modulo nem tentava. Agora tenta e
fecha limpo.

**Nota de honestidade sobre o que NAO foi medido.** O `MQL5\Files` do agente do tester vive na instancia do agente,
**fora das roots de leitura deste posto** (`Tester\` contem apenas `cache` e `logs`, e a busca por `*.db` sob
`Tester` devolveu "arquivo nao encontrado"). Logo **nao** foi medido quantas linhas o INSERT deixou la'. O que esta
medido e' a abertura, o esquema em producao e o fecho. Quem quiser a contagem tem de a ler no posto do agente.

---

## 7. O que ficou por decidir (nao foi tocado)

- **Q-240 (nova, aberta):** o mesmo trade fechado passa a ser gravado **duas vezes**, em dois ficheiros
  (`XAU_AI_PRO.db` do logger, 13 colunas, e `XAU_AI_PRO_enterprise.db`, 12 colunas), e **ninguem le o segundo** -
  `GetTotalProfit`/`GetTotalTrades`/`GetWinRate` do proprio modulo continuam stubs que devolvem 0. A duplicacao ja'
  estava escrita no codigo; o P1.3830 so' a tornou executavel. Decisao do dono.
- **Q-239 (continua aberta):** o `SL=0.00000` nas linhas gravadas. Um dado novo a favor da leitura "o servidor nao
  publica `DEAL_SL` no deal de saida": a posicao do EA **aberta agora** tem `stop_loss=47594.15` no broker. Nao se
  mexeu em nada - stop e' parametro de risco.
- **Divida de line endings da arvore** (117 fontes com CRLF+LF mistos): continua aberta, trabalho de janela propria.
- **Stubs de estatistica** do `CDatabaseManager`: continuam a devolver 0. Nao foi pedido, nao foi mexido.

---

## 8. O que este acto NAO fez

- **Nao alterou um unico parametro de risco**: nenhum limite, lote, alvo, stop, spread, preco, RR, confianca de IA,
  regra de entrada ou de saida. E' registo de dados.
- **Nao colocou ordem real**, nao fechou nem modificou posicao, nao reanexou EA.
- **Nao fez commit nem push**, nao publicou no CodeBase.
- **Nao escreveu "10/10"** em nota, changelog, log ou resposta.

---

## 9. A regra do protocolo que continua a mandar

`EQUIPE\PROTOCOLO_CICLO_10_10.md`: **10/10 exige GATE_REAL 11/11 + 30 dias de forward em DEMO + autorizacao
escrita do DONO.** Nenhum dos tres esta cumprido. O que este acto entrega e' menor e verificavel: **um modulo que
dizia "desativado" e agora abre uma base de dados a serio, com prova no journal, no ficheiro e no backtest.**
