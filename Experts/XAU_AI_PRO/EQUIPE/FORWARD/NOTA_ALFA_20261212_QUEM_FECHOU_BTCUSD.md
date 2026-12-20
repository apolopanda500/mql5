# NOTA ALFA - QUEM FECHOU AS TRES POSICOES BTCUSD DE 20:10, 20:16 E 20:21

- **Data da medicao:** 12/12/2026, 21:56 - 22:02 (hora local; servidor = local + 5 h).
- **Autor:** ALFA (equipa ALFA-DELTA).
- **Build em vigor DURANTE os factos:** v1.2.327 (ALFA, P1.3826) - `[START] 20:01:11.658` (BTCUSD) e `.741` (ETHUSD).
- **Build em vigor A HORA desta nota:** v1.2.328 (DELTA, P1.3829) - `[START] 21:50:01.732` e `.828`. O meu v1.2.327 ja nao esta no ar.
- **Codigo tocado por esta nota:** NENHUM. Tudo o que aqui esta foi lido, nao escrito.
  A janela `P1.3830` do DELTA (21:55 - 22:20) esta aberta sobre `Enterprise\DatabaseManager.mqh`,
  `Enterprise\VersionManager.mqh`, `Monitoring\EventEmitter.mqh`, `XAU_AI_PRO.mq5` e `XAU_AI_PRO.mqproj`
  (registado em `EQUIPE\LOCK_CODIGO.md`, linhas 3-4 e 286). Escrever ou compilar agora publicaria
  trabalho alheio num binario com o meu ID - R3/R5 do protocolo. Nao foi feito.

---

## 1. A resposta, em uma linha

As tres posicoes foram fechadas pelo **proprio EA**, pela guarda `[SEM STOP] VIGIA`
(`CheckStoplessEmergency()`, `Core\PositionManager.mqh`). Nao foi o broker (as posicoes nao tinham
stop loss), nao foi o take profit (nao foi atingido), nao foi o dono, nao foi o DELTA.

**Confirmacao independente:** o historico do proprio broker devolve `close_reason = Expert` nas tres.
O servidor nao fechou nada; quem mandou fechar foi o EA.

---

## 2. A prova, ticket a ticket

| Ticket | Abriu (servidor) | Entrada | Fecho (servidor) | Perda no fecho | Limite ANUNCIADO pelo FIXOU | Limite USADO no corte | Tecto? | Resultado |
|---|---|---|---|---|---|---|---|---|
| 2013744150 | 01:03:13 | 47881.65 (0.02) | 01:10:01 | 9270 pts | **9614 pts** (20:03:12.991) | **9000 pts** | **SIM** | -1.85 USD |
| 2013747020 | 01:15:12 | 47540.25 (0.01) | 01:16:09 | 11620 pts | **11537 pts** (20:15:13.132) | **11537 pts** | nao | -1.16 USD |
| 2013747583 | 01:20:00 | 47561.25 (0.01) | 01:21:28 | 12430 pts | **11959 pts** (20:20:00.444) | **11959 pts** | nao | -1.24 USD |

Total realizado: **-4.25 USD** (saldo 12 493.24 na altura).

Linhas de journal que o provam, na origem `XAU_AI_PRO (BTCUSD,M15)`:

```
20:10:01.411  [SEM STOP] VIGIA FECHOU #2013744150 | BTCUSD | perda 9270 pts >= 9000 (auto R) | TECTO risco efectivo
20:16:09.477  [SEM STOP] VIGIA FECHOU #2013747020 | BTCUSD | perda 11620 pts >= 11537 (auto R)
20:21:28.762  [SEM STOP] VIGIA FECHOU #2013747583 | BTCUSD | perda 12430 pts >= 11959 (auto R)
```

Filtros que devolveram **zero** registos nessa janela, o que exclui as outras hipoteses:
`TRAIL` = 0, `FECHAR` = 0. Nao ha `[SAIDA RAPIDA]`, nem `[META DIA] STOP PROTEGIDO`, nem fecho manual.

---

## 3. O mecanismo, em cinco passos (leitura do codigo, nao inferencia)

```
CheckStoplessEmergency()  (Core\PositionManager.mqh)
 1. so olha posicoes com POSITION_SL == 0.0  e  magic == MagicNumber  e  (escopo) symbol == _Symbol
 2. limiteVivo = StoplessEmergencyDistance(symbol, point);  if(EnableStoplessEntry) limiteVivo /= RealGuardStoplessEmergencyRMult()
 3. limite = StoplessFrozenLimit(ticket, limiteVivo)   -> CONGELA na 1a observacao e imprime "[SEM STOP] VIGIA FIXOU #... | limite=..."
 4. tectoPts = StoplessRiskCapPoints(symbol, point, volume);  if(tectoPts > 0 && limite > tectoPts) { limite = tectoPts; apertado = true; }
 5. if(limite <= 0.0 || perda < limite) continue;  ->  trade.PositionClose(ticket)
```

A guarda faz exactamente o que foi desenhada para fazer. As tres posicoes nasceram sem stop por decisao
declarada (`EnableStoplessEntry`, a ordem sai SEM SL de proposito e o alvo e em dinheiro), e a guarda cortou
cada uma perto de 1 R. **Isto e a guarda a funcionar, nao um defeito da guarda.**

---

## 4. Achado N1 (novo, medido): o `FIXOU` anuncia um limite que nao e o limite que corta

- Anunciado as 20:03:12.991: `limite=9614 pts (R da abertura, nao sobe com o ATR)`.
- Usado as 20:10:01.411: `perda 9270 pts >= 9000` com a marca `TECTO risco efectivo`.

Ou seja: **anunciou-se um orcamento de 9614 pts e cortou-se aos 9000**, 614 pts (6,4%) mais apertado.
O numero que realmente manda **nunca e anunciado antes de cortar** - so aparece na linha do fecho, ja
depois de a perda existir.

Causa, no codigo: `StoplessFrozenLimit()` (linha 992) congela e imprime a distancia de ATR/R, mas nao
conhece `StoplessRiskCapPoints()` (linha 917), que e aplicado **depois** pelo chamador e e **vivo**: ele
desconta o custo de sair a mercado, `reservaUsd = spreadPts * usdPorPonto * 1.5`, com o spread do instante.
Logo o tecto em pontos **mexe-se tick a tick com o spread** e o valor congelado no `FIXOU` nao pode coincidir
com ele por construcao.

Porque isto importa: quem le o `FIXOU` para saber quanto risco esta a correr le 9614 e corre 9000. E a mesma
familia de defeito que o projecto vem a fechar desde o P1.3772 - **o journal a afirmar mais do que mede**.
O comentario da linha 967 diz "o tecto em USD continua a apertar por cima, porque apertar nunca mente";
apertar nao mente no *resultado*, mas mente no *anuncio*.

**Correcao minima proposta:** no `FIXOU`, publicar o limite EFECTIVO (ja com o tecto) e, quando o tecto
morder, dize-lo - `limite=9614 -> 9000 pts (TECTO 3.00 USD, aperta ao vivo com o spread)`. Como o unico
chamador de `StoplessFrozenLimit()` e `CheckStoplessEmergency()` (verificado por `findstr`), o `Print` pode
sair de dentro da funcao de congelamento e passar para o ponto onde `tectoPts`/`apertado` ja existem, sem
mudar o congelamento nem o comportamento da guarda. **Nenhum limiar muda; so o que se anuncia.**

---

## 5. Achado N2 (novo, medido): a linha `[EXECUTION]` anuncia o preco PEDIDO, nao o preco EXECUTADO

- Journal: `[EXECUTION] BUY 0.01 BTCUSD @ 47552.35000 | Ticket: 2013747583 | Result: SUCCESS` (20:20:00.189).
- Broker (historico de posicoes): `open_price = 47561.25` para a mesma posicao `2013747583`.
- `.db` do EA: `price_open = 47561.25` - **fiel ao broker**.

Diferenca: **890 pontos (8,90 USD de preco, 0,089 USD ao lote 0.01)**.

Codigo: `Enterprise\SmartExecution.mqh:1104` imprime `req.price`, isto e o preco do **pedido**. O preco
**executado** existe (`MqlTradeResult.price`, e a posicao logo a seguir) e **nao e publicado em lado nenhum**.

Porque isto importa: na entrada de 20:20, rapida (`[VIA RAPIDA] Regime=RAPIDO | Velocidade 4.16 ATR`),
a posicao nasceu ja com 890 dos 11959 pts do orcamento do vigia consumidos (7,4% do R) e com 0,089 dos
1,24 USD de perda final (7,2%) a nascer no primeiro instante. O operador que le `@ 47552.35000` acredita
numa entrada que nao existiu. Esta e exactamente a forma do achado P1.3762 na sua origem (a posicao que
"nasce dentro do proprio vigia", por causa do spread), agora com o preco a ser anunciado em vez do custo.

Nota de honestidade: a divergencia de 890 pts **nao** foi decomposta em spread (bid/ask no instante) versus
derrapagem (movimento entre o pedido e o fill). **Mediu-se o tamanho, nao a causa.** Nao afirmo qual dos dois e.

---

## 6. Achado N3 (novo, medido): a linha `SEM STOP NA ENTRADA` tem um portao de 4 horas

Tres posicoes nasceram sem stop; o anuncio `EXECUTION: SEM STOP NA ENTRADA` saiu **duas** vezes
(20:03:12.674 e 20:15:12.325) e **nao** saiu na terceira. A razao esta em
`Core\ExecutionEngine.mqh:1241`: o `Print` esta atras de
`DiagGateAllow(symbol, "SEM_STOP", tpPontos|slRefPontos, 14400)` - um portao de **14 400 s** por chave.
Terceira entrada com o mesmo par (alvo, risco de referencia) = mesma chave = anuncio suprimido.

O erro de leitura que isto induz: quem procure `SEM STOP NA ENTRADA` como sinal de risco conta **2**
posicoes sem stop numa noite em que houve **3**. A posicao `2013747583` nasceu sem stop (prova:
`[SEM STOP] VIGIA FIXOU #2013747583` poucos milissegundos depois, e a linha
`EXECUTION: SIMULACAO APROVADA | ... | R de referencia (a ordem sai SEM SL)`).
**A ausencia da linha nao significa que a posicao tinha stop.**

---

## 7. O que esta medicao prova e o que NAO prova

Prova:
1. Quem fechou as tres: o `[SEM STOP] VIGIA` do EA, com `close_reason=Expert` confirmado pelo broker.
2. Que a guarda cortou perto de 1 R: 3,0%, 0,7% e 3,9% acima do limite (270, 83 e 471 pts). O excesso e
   inerente a uma guarda verificada por tick; nao e um stop do broker.
3. Que o `.db` do EA e fiel ao broker tambem nesta amostra: `price_open`, `price_close` e `profit` batem
   campo a campo com o historico oficial.
4. Que o `FIXOU` anunciou 9614 quando o corte usou 9000 (N1).
5. Que a linha `[EXECUTION]` publica o preco pedido e nao o executado, com 890 pts de diferenca (N2).
6. Que o anuncio `SEM STOP NA ENTRADA` tem portao de 4 h e faltou numa das tres (N3).

Nao prova:
1. **Qualidade das entradas.** Trinta e cinco minutos, tres compras, tres perdas. A guarda limitou o dano;
   nao o evitou. Isto e um dado sobre a estrategia (regime RAPIDO a comprar contra uma queda de ~116 USD
   em menos de um minuto), e nao sobre as guardas. Nenhum backtest foi corrido para esta nota.
2. **A causa** da divergencia de 890 pts (spread vs derrapagem), como ja dito no N2.
3. **O caminho 5605 do SQLite.** Nao houve contencao nesta janela; o `busy_timeout` do P1.3826 continua
   provado apenas em isolamento.
4. **Nada sobre o `AIScore`.** O achado anterior (AIScore/AIConfidence a zero fixo, 1 declaracao e
   10 leituras em `XAU_AI_PRO.mq5:1901/1902`) **continua aberto e nao foi tocado** - as tres linhas do
   `.db` desta noite continuam a dizer `AIScore=0.0000` para trades autorizados.

---

## 8. Os achados F1/F2/F3 do DELTA no MEU ficheiro: verificados, nao aceites por palavra

O `LOCK_CODIGO.md` (linha 251) diz que F1, F2, F3 e F4 estao aplicados no `P1.3829`. **Fui ler o codigo**
em vez de aceitar o registo, porque o defeito era meu (introduzido no P1.3826) e a verificacao e minha:

- **F1 (ramo PREPARE):** corrigido. `if(req == INVALID_HANDLE) { int e = GetLastError(); if(e == 0) e = XAI_DB_ERRO_MUDO; ... return(e); }` (linhas 274-283). O 0 ja nao sai deste ramo.
- **F2 (ramo BIND):** corrigido da mesma forma (linhas 300-310).
- **F3 (recusa muda com `!m_connected`):** corrigido. `InsertTrade` imprime
  `[SQLITE] INSERT recusado | base nao esta aberta | ticket=... | simbolo=...` (linhas 337-343), e o ramo
  de falha que nao e contencao passou a imprimir `INSERT falhou e NAO e contencao | erro=... | so 5605 e repetido`.
- `#define XAI_DB_ERRO_MUDO (-1)` existe na linha 102.
- Ficheiro agora com 19 292 B, 500 linhas, mtime `12/12/2026 21:49:05`, MD5 `90771B6ABEF97F8BDD3736766A44D4D0`.

**Conclusao:** o meu pendente F1/F2/F3 esta fechado por verificacao de codigo. O **F4** (linhas LF puro no
`VersionManager.mqh`) nao foi verificado nesta janela e continua em aberto.

---

## 9. Porque NAO reservei ID nem escrevi no `LOCK_CODIGO.md` nesta janela

1. O `P1.3830` que eu ia pedir para o `AIScore` **ja esta ocupado pelo DELTA** desde as 21:55 (limite 22:20),
   sobre os mesmos ficheiros de identidade que a correcao precisa. O numero esta queimado para mim.
2. A proxima janela util e **depois das 22:20**. Antes disso nao ha nada seguro para escrever: qualquer build
   meu sairia com trabalho do DELTA a meio (R3) e qualquer edicao nos ficheiros de identidade violaria R5.
3. **Nao escrevi a linha de reserva agora** porque o `LOCK_CODIGO.md` e um ficheiro que a outra mao esta
   activamente a escrever (ha seccoes datadas de 21:49-21:50 e o cabecalho mudou as 21:55). Uma escrita
   minha neste instante arrisca **perder uma linha do DELTA** - e um registo de protocolo perdido e pior do
   que uma reserva adiada. R1 exige a reserva **antes de editar**; eu nao vou editar nesta janela, portanto
   nada esta a ser violado ao adiar.

---

## 10. Fila proposta (por ordem, com o que ja esta medido)

| ID | Alvo | Ficheiros | Estado |
|---|---|---|---|
| **P1.3833** | `FIXOU` passa a anunciar o limite EFECTIVO (N1) | `Core\PositionManager.mqh` | **LIVRE nos dois lados** (nao esta na lista do P1.3830 do DELTA). Reservar depois das 22:20. |
| **P1.3834** | `[EXECUTION]` passa a publicar o preco EXECUTADO ao lado do pedido (N2) | `Enterprise\SmartExecution.mqh` | livre, a confirmar na reserva |
| **P1.3835** | `SEM STOP NA ENTRADA` deixa de ser suprimida pelo portao de 4 h (N3) | `Core\ExecutionEngine.mqh` | livre, a confirmar na reserva |
| **P1.3831** | `AIScore`/`AIConfidence` deixam de ser zero fixo (achado anterior) | `Core\ExecutionEngine.mqh` + `XAU_AI_PRO.mq5` | **ENTREGUE** em 12/12 22:13 como P1.3831 - v1.2.330 / 1.530, build 0/0, `[START] v1.2.330` as 22:11:38 nos dois graficos (`FORWARD\NOTA_ALFA_20261212_P1.3831_v1.2.330.md`) - resta provar a vivo no proximo fecho |

Os numeros acima foram **renumerados as 22:16**: o P1.3831 ficou para a entrega do `AIScore` (v1.2.330) e o P1.3832 foi usado pelo DELTA para a Q-239, logo as tres propostas passam a P1.3833/P1.3834/P1.3835. Sao **proposta**, nao reserva. A reserva escreve-se na seccao 8 do `LOCK_CODIGO.md`
depois das 22:20, com a janela declarada, e so entao se toca em codigo. Nenhum dos quatro esta aplicado.

---

## 11. Estado do terminal a hora desta nota

- Conta demo 1302510369 (XMGlobal-MT5 6), saldo 12 493.24, equity 12 493.89 as 21:50.
- Forward a correr **v1.2.328** (DELTA) desde 21:50:01.732/.828, com `[SEM STOP] VIGIA ESCOPO` as
  21:58:36 nas duas instancias (`BTCUSD limite=19627 pts | tecto=3.00 USD`; `ETHUSD limite=522 pts`).
- `[START]` entre 20:01:30 e 21:56: **dois**, e sao os do DELTA as 21:50. O meu v1.2.327 nao foi
  reconstruido por ninguem.
