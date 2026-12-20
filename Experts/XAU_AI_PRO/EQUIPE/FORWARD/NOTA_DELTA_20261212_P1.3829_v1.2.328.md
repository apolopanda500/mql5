# NOTA DELTA - P1.3829 / v1.2.328 - um inserto que falhava na preparacao declarava-se gravado

- **Base:** v1.2.327 (P1.3826 do ALFA) -> **v1.2.328 (P1.3829)**
- **Dono da janela:** DELTA, aberta 12/12/2026 21:48, fechada 12/12/2026 21:51 (dentro do limite de 20 min de R2)
- **Build compilado:** 0 errors, 0 warnings, 29 276 ms, cpu `X64 Regular`
- **Binario:** `XAU_AI_PRO.ex5` 1 342 654 B, md5 `9047D3068AA2048AE33E2D958E6A637B`, mtime 12/12/2026 21:50
- **Setima fonte:** `[START] XAU_AI_PRO v1.2.328` as 21:50:01.732 (BTCUSD) e 21:50:01.828 (ETHUSD), conta demo 1302510369
- **Identidade:** 1.2.328 / 1.528 nas sete fontes
- **Risco:** nenhum limite, lote, alvo, stop, spread, preco, RR, confianca de IA, regra de entrada ou de saida foi alterado

---

## 1. O que mudou, em uma frase

Neste build um INSERT que falhava a preparar deixou de poder dizer que gravou: o valor `0` passou a significar
**exclusivamente sucesso**, e as recusas que nao diziam nada passaram a dizer o ticket.

## 2. O defeito medido (por leitura, antes de tocar em nada)

Fonte: `Monitoring\TradeLoggerSQLite.mqh`, 456 linhas, lidas integralmente as 21:47 de 12/12/2026, com o forward a
correr `v1.2.327` nos dois graficos. Os dois ramos de falha de `InsertTradeOnce` eram identicos:

```mql5
      int e = GetLastError();
      Print("[SQLITE] Erro PREPARE INSERT: erro=", e);
      return(e);
```

e, no `InsertTrade`:

```mql5
      err = InsertTradeOnce(rec);
      if(err == 0)
         return(true);
```

Ou seja: **`0` era, ao mesmo tempo, o codigo de sucesso do chamador e um valor que o ramo de falha podia
produzir** quando `GetLastError()` viesse a zero. Resultado possivel: o trade ficava **dado como gravado sem uma
unica linha escrita**, e o bloco de fecho de deal do `XAU_AI_PRO.mq5` imprimia
`[SQLITE] historico gravado`. E a mentira simetrica do defeito que o P1.3824 corrigiu: la era uma verdade que nao
se via, aqui era uma gravacao que nao existia.

Porque nunca foi visto: o defeito so aparece precisamente quando o `GetLastError()` vem `0` - e nesse caso nao ha
nada para ler no journal. Um defeito que se esconde no silencio que ele proprio produz.

## 3. O que ficou no codigo

- **Constante nova:**
  ```mql5
  #define XAI_DB_ERRO_MUDO         (-1)   // falhou sem codigo - nunca e sucesso
  ```
- **Ramo `PREPARE` (antes devolvia `e` sem guarda):**
  ```mql5
        // P1.3829: 0 NUNCA sai deste ramo - ver XAI_DB_ERRO_MUDO.
        int e = GetLastError();
        if(e == 0)
           e = XAI_DB_ERRO_MUDO;
        Print("[SQLITE] Erro PREPARE INSERT: erro=", e,
              " | ticket=", IntegerToString((long)rec.ticket));
        return(e);
  ```
- **Ramo `BIND`:** identico, mantendo o `DatabaseFinalize(req)` antes do `return(e)`.
- **Recusa muda por base fechada, em `InsertTrade`:** passou a imprimir
  `[SQLITE] INSERT recusado | base nao esta aberta | ticket=... | simbolo=...`.
- **Recusa muda por base fechada, em `GetTradeByTicket`:** passou a imprimir
  `[SQLITE] SELECT recusado | base nao esta aberta | ticket=...`.
- **Falha que nao e contencao em `InsertTrade`:** passou a imprimir
  `[SQLITE] INSERT falhou e NAO e contencao | erro=... | ticket=... | so 5605 e repetido`.
- **F4 no mesmo build:** os 3 LF soltos do `Enterprise\VersionManager.mqh` (entre literais adjacentes do
  changelog) passaram a CRLF, com assercao de **exactamente 3** substituicoes; e o 1 CR solto que existia no
  `XAU_AI_PRO.mq5` (linha em branco do bloco `v1.2.279`) foi limpo. Nenhum byte de codigo mudou por causa disso.
- **Higiene de comentario:** a linha `// // A API publica ficou identica ...` deixou de ter o marcador duplicado.

A API publica nao mudou: `STradeRecord`, `CTradeLoggerSQLite`, `TradeLoggerSQLiteInit/Log/Shutdown`.

## 4. As sete fontes, medidas depois do build

| Fonte | Valor | Ficheiro (bytes / md5 / mtime) |
|---|---|---|
| cabecalho `.mq5` L3 | `// XAU_AI_PRO v1.2.328` | 265 331 / `D239CE814CCC0AFD9FD748B9EDB7977B` / 21:49:29 |
| `#property version` | `"1.528"` (L1331) | idem |
| `.mqproj "version"` | `"1.528"` (L7) | 14 928 / `729569814A1380F89E7D20EFC1D78D34` / 21:49:05 |
| `.mqproj "description"` | `XAU_AI_PRO v1.2.328 - Expert Advisor...` (L8) | idem |
| `EA_VERSION_STRING` | `"1.2.328"` (L14) + entrada nova (L65) | 376 440 / `37A51B94ADE3D946693E8F6A12349C7A` / 21:49:19 |
| `EV_VERSION_STRING` | `"1.2.328"` (L83) | 18 141 / `46CE3546C5014333838D6FD64929640E` / 21:49:05 |
| **binario** | **v1.2.328** (so o journal prova) | 1 342 654 / `9047D3068AA2048AE33E2D958E6A637B` / 21:50 |

`Monitoring\TradeLoggerSQLite.mqh`: 19 292 B, md5 `90771B6ABEF97F8BDD3736766A44D4D0`, 501 linhas (era 456),
ficheiro **todo em LF** como estava - normalizar para CRLF nao foi pedido por nenhuma regra e mexer nos endings
deste ficheiro e trabalho de outra janela.

## 5. Prova de nao-regressao (o que garante que nao estraguei nada)

Backtest igual ao do P1.3824, com o mesmo `.ini` e o mesmo `.set`:

- run **7718584559353191356**, modelo `m1 ohlc`, BTCUSD M15, 2026.12.01 -> 2026.12.02, deposito 10 000
- **7 trades / 14 deals / lucro -4.16 / PF 0.4902 / DD 5.25 (0.05%) / 5 760 ticks / 96 barras**
- resultado **identico** ao run `7718554568501221406` de antes da correccao
- **7 linhas `[SQLITE] historico gravado`**, tickets 3, 5, 7, 9, 11, 13, 15, lucros -0.93, -0.91, -1.07, +4.00,
  -3.11, -1.05, -1.09, `base=MQL5\Files\XAU_AI_PRO.db`
- **zero** `INSERT recusado`, **zero** `SELECT recusado`, **zero** `INSERT falhou`

Havia uma unica linha `[DATABASE] handle=fechado ... DESATIVADA POR BUILD` - e o `Enterprise\DatabaseManager.mqh`,
que continua desligado por macro. Nao e regressao: e o Caminho B por portar.

## 6. Prova no forward, e a duvida do P1.3823/P1.3824 fechada com dados

O forward recarregou uma vez (R6) e arrancou com a versao nova:

```
21:50:01.732  XAU_AI_PRO (BTCUSD,M15)  [START] XAU_AI_PRO v1.2.328 | conta=1302510369 | XM Global Limited/XMGlobal-MT5 6 | simbolo=BTCUSD | saldo=12493.24 | equity=12493.89
21:50:01.828  XAU_AI_PRO (ETHUSD,M15)  [START] XAU_AI_PRO v1.2.328 | conta=1302510369 | XM Global Limited/XMGlobal-MT5 6 | simbolo=ETHUSD | saldo=12493.24 | equity=12493.89
```

E o achado que estava pendente desde o P1.3823: **o ficheiro existe e tem dados**. Lido em modo somente-leitura
(`file:...?mode=ro`) as 21:51:

```
tabela: trades | linhas: 3
ticket     | magic   | origin | time       | symbol | type | volume | price_open | sl | tp       | price_close | profit | details
1097491840 | 2026001 | EA     | 1797124201 | BTCUSD | 0    | 0.02   | 47881.65   | 0  | 48123.25 | 47788.95    | -1.85  | SL=0.00000 TP=48123.25000 AIScore=0.0000
1097494425 | 2026001 | EA     | 1797124569 | BTCUSD | 0    | 0.01   | 47540.25   | 0  | 47931.56 | 47424.05    | -1.16  | SL=0.00000 TP=47931.56000 AIScore=0.0000
1097495055 | 2026001 | EA     | 1797124888 | BTCUSD | 0    | 0.01   | 47561.25   | 0  | 47952.36 | 47436.95    | -1.24  | SL=0.00000 TP=47952.36000 AIScore=0.0000
```

Ficheiro: `MQL5\Files\XAU_AI_PRO.db`, 16 384 B, mtime 12/12 20:21:28. As 3 linhas correspondem, uma por uma, as
3 linhas `[SQLITE] historico gravado` do journal (20:10:01.547, 20:16:09.585, 20:21:28.868), todas com
`base=MQL5\Files\XAU_AI_PRO.db`. **A gravacao no forward esta provada por dados, nao por ausencia de erro** - que
era exactamente o que faltava.

## 7. O que ficou por decidir (nao foi tocado)

1. **As 3 posicoes gravadas dizem `SL=0.00000` com TP preenchido.** O valor vem de
   `HistoryDealGetDouble(deal, DEAL_SL)` no deal de fecho - e leitura do campo, nao defeito do logger. Ou as
   posicoes fecharam sem stop, ou este servidor nao publica `DEAL_SL` no deal de saida. Distinguir as duas
   hipoteses exige ler `DEAL_SL` no deal de **entrada** e `POSITION_SL` antes do fecho: e um teste, nao uma
   correccao. **Qualquer alteracao de stop e materia de risco e exige autorizacao escrita do dono.** Registado
   como Q-239 no `EQUIPE\IDS.md`.
2. **Divida de line endings da arvore**: 117 fontes com endings mistos, continua aberta. Esta janela so fechou os
   dois defeitos que estavam na fila.
3. **Caminho B**: portar `Enterprise\DatabaseManager.mqh` para a API nativa `Database*`, ler o caminho do input
   `DatabasePath`, criar pasta com `FolderCreate` e nunca usar caminho absoluto. Fica para a proxima janela.
4. **Decisoes do dono**: valor definitivo do `ai_floor.txt` (30.0 vs `AIAuthorityMinScore=70.0`), igualar
   `MinAIConfidence` nos dois graficos, e tirar o `CopilotHubToken` do `.chr`.

## 8. O que este acto NAO fez

- Nao alterou nenhum parametro de risco nem nenhum input. Zero linhas de risco tocadas.
- Nao reanexou o EA a grafico nenhum: o reload foi o do proprio terminal ao recompilar (reason=2).
- Nao tocou no `Enterprise\DatabaseManager.mqh` (continua desligado por macro).
- Nao fez commit nem push.
- **Nao escreveu "10/10" em nenhum ponto.** Ver seccao 9.

## 9. Regra do protocolo que continua a mandar

`EQUIPE\PROTOCOLO_CICLO_10_10.md`: **10/10 exige GATE_REAL 11/11 + 30 dias de forward em DEMO + autorizacao
escrita do DONO.** Nada disto mudou neste build. O que este build entrega e uma coisa mais pequena e verificavel:
o caminho de gravacao do historico deixou de poder mentir em silencio, e isso foi provado com dados do forward.

## 10. Estado no fecho da janela (21:51)

- Forward a correr `v1.2.328` nos dois graficos (BTCUSD e ETHUSD), conta demo 1302510369, saldo 12 493.24.
- `EQUIPE\LOCK_CODIGO.md`: estado **LIVRE**, reserva P1.3829 **FECHADO**, seccao 3.2 com a medicao das sete
  fontes e seccao 7 da fila tecnica marcada como aplicada.
- `EQUIPE\IDS.md`: P1.3829, Q-238 e Q-239 registados, e a linha do P1.3827 corrigida para **NUNCA USADO**.
