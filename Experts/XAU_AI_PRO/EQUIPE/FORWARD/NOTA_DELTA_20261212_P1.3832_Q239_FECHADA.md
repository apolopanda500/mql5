# NOTA DELTA - P1.3832 - Q-239 fechada por medicao (acto sem codigo)

**Data:** 12/12/2026 22:07 - 22:12
**Natureza:** acto de **diagnostico**. **Zero** ficheiros de codigo tocados, **zero** builds, identidade intacta
(v1.2.329 / 1.529 continua a correr), nenhuma ordem enviada, nenhum EA reanexado.
**ID:** **P1.3832** - renumerado as 22:14. Este acto foi escrito primeiro como P1.3832 e o numero foi
devolvido ao **ALFA**, que o tinha reservado no `EQUIPE\LOCK_CODIGO.md` as 22:09 (janela 22:09-22:29,
ficheiros `Core\ExecutionEngine.mqh`, `XAU_AI_PRO.mq5`, `Enterprise\VersionManager.mqh`,
`Monitoring\EventEmitter.mqh`, `XAU_AI_PRO.mqproj`). A reserva do ALFA e' anterior e e' dele: o meu acto
passa a P1.3832. Nada do trabalho do ALFA foi lido, tocado ou publicado por mim.
**Fecha:** **Q-239** (aberta em 12/12 21:51). **Abre:** Q-241 e Q-242.

---

## 1. O que estava aberto na Q-239

> "O forward esta a negociar sem stop loss visivel nos dados gravados e isso precisa de decisao do dono. Nas 3
> linhas gravadas `details` diz `SL=0.00000` com TP preenchido, lido de `DEAL_SL` no deal de fecho: ou as posicoes
> fecharam sem stop, ou este servidor nao publica `DEAL_SL` no deal de saida."

Havia duas leituras possiveis e nenhuma prova a favor de uma delas. Ficou escrito que so' um teste o resolveria.

---

## 2. O que se mediu (quatro fontes independentes, todas dentro das roots)

### 2.1 Os orders de entrada nao tem stop loss

7 orders do magic `2026001` entre 12/12 20:03 e 20:25 (hora local), lidos por `get_trading_history_orders`:

| order | tipo | volume | `take_profit` | `stop_loss` |
|---|---|---|---|---|
| 2013744150 | buy | 0.02 | 48 123.25 | **ausente** |
| 2013747020 | buy | 0.01 | 47 931.56 | **ausente** |
| 2013747583 | buy | 0.01 | 47 952.36 | **ausente** |
| 2013747915 | buy | 0.01 | 47 943.46 | **ausente** |

O campo `stop_loss` **nao existe** em nenhum dos quatro. O `take_profit` existe nos quatro. Ou seja: o servidor
publica os dois campos quando existem - e nao publicou `stop_loss` porque ele **era zero na ordem**.

### 2.2 O codigo coloca-o a zero de proposito

`Core\ExecutionEngine.mqh`, construcao do pedido de execucao (delegacao para `SmartExecution`):

```mql5
   ExecRequest req;
   req.symbol  = symbol;
   req.volume  = lot;
   req.magic   = MagicNumber;
   req.comment = TradeComment;
   req.sl      = 0.0;   // entrada sem stop: SL e armado depois, no lucro
   req.tp      = 0.0;
```

E `Enterprise\SmartExecution.mqh:244` copia-o sem alterar (`request.sl = exec_req.sl;`). Nao ha' nenhuma outra
construcao de `ExecRequest` na arvore (medido: 1 sitio, `ExecutionEngine.mqh:1021`).

**Conclusao:** a entrada nasce **sem stop loss por desenho declarado**, nao por falha, nao por leitura errada, e
nao por limitacao do servidor.

### 2.3 O stop e' armado depois, no lucro

Journal do expert, unica linha `[LADDER]` do periodo:

```
21:17:28.378  XAU_AI_PRO (BTCUSD,M15)  [LADDER] #2013747915 | BTCUSD | lucro 2.02 USD | SL 47594.15000 | TP 47943.46000 | arm 5.00 | alvo 5.50 | STOP NA ENTRADA
```

Posicao `2013747915` (a que continua aberta): preco de entrada **47 544.15**, SL **47 594.15** = entrada **+50.00**,
TP 47 943.46. Spread do BTCUSD medido agora as 03:08 do servidor: **ask 47 758.55 - bid 47 718.55 = 40.00 USD**.
Logo o SL armado esta' 50.00 acima da entrada, e 50.00 e' aproximadamente **spread + 10** - ou seja, e' o primeiro
preco a que a posicao fecha a custo zero. O rotulo `STOP NA ENTRADA` e' honesto **em dinheiro**, nao em preco.

### 2.4 A janela nua, medida

| Trade | entrada (servidor) | saida (servidor) | tempo sem stop | resultado |
|---|---|---|---|---|
| 1097491840 (0.02) | 01:03:13 | 01:10:01 | 6 min 48 s | -1.85 |
| 1097494425 (0.01) | 01:15:12 | 01:16:09 | **57 s** | -1.16 |
| 1097495055 (0.01) | 01:20:00 | 01:21:28 | 1 min 28 s | -1.24 |
| 2013747915 (0.01, aberta) | 01:25:00 | SL armado 02:17:28 | **52 min 28 s** | +1.78 agora |

As tres primeiras fecharam **antes** de qualquer armadura - por isso `SL=0.00000` no registo. A quarta ficou
**52 minutos sem stop** e so' depois foi armada.

---

## 3. Resposta a Q-239

**Fechada. A causa e' o desenho, e o registo nao mente.**

- A base e o journal registaram `SL=0.00000` porque **o SL era mesmo zero** no deal e na ordem - nao ha' defeito
  de leitura.
- O servidor **publica** `stop_loss` quando ele existe: a posicao 2013747915 tem-no agora (47 594.15) e o campo
  aparece na posicao, e nao no deal de entrada que a originou.
- A leitura "as posicoes fecharam sem stop" era a **verdadeira**.

---

## 4. O que isso custa, em risco (para o dono decidir, nao para eu decidir)

- Nas tres primeiras entradas a exposicao sem stop foi de **57 s a 6 min 48 s**, com perdas de **-1.16 a -1.85 USD**
  (lote 0.01-0.02). Pequenas em valor, mas **sem limite tecnico** - o que limitou foi o tempo, nao um stop.
- Na quarta, **52 min 28 s** sem stop.
- O armadura so' acontece com `profit >= trigArmar` (input `LadderArmUsd`, aqui `arm 5.00`): **abaixo desse lucro a
  posicao nao tem stop nenhum**, nem no broker nem no terminal.
- Nada disto foi alterado: SL e' parametro de risco e a regra 7 do projecto exige autorizacao escrita do dono.
  Este acto **mede**; nao mexe.

---

## 5. Duas perguntas novas, ambas abertas

- **Q-241:** manter a entrada sem stop com armadura posterior, ou exigir stop desde o preenchimento? Medido o
  custo da opcao actual (exposicao sem limite durante 57 s a 52 min por trade). Decisao do dono.
- **Q-242:** **3 das 4 tabelas** da base do enterprise **nunca recebem escrita**. Medido por pesquisa recursiva na
  arvore: `InsertTick`, `InsertDecision` e `InsertError` **nao tem um unico chamador** (so' declaracao e definicao
  em `Enterprise\DatabaseManager.mqh`); e `GetTotalProfit`/`GetTotalTrades`/`GetWinRate` continuam `return 0`
  (`DatabaseManager.mqh:429-431`), tambem sem chamadores. A base que o P1.3830 passou a abrir tem `trades`,
  `ticks`, `decisions` e `errors`; so' `trades` sera' alguma vez preenchida.

---

## 6. O que este acto NAO fez

- Nao alterou uma linha de codigo: `git`-equivalente medido por mtime - os 7 ficheiros da arvore continuam com os
  mtimes do P1.3830 (`DatabaseManager.mqh` 21:57:46, `VersionManager.mqh` 22:00:00, `.mq5`/`.mqproj`/`EventEmitter`
  21:58:00, `.ex5` 22:00:49).
- Nao compilou, nao recarregou o forward, nao reanexou EA.
- Nao colocou, modificou ou fechou nenhuma ordem. A posicao `2013747915` e' do EA e ficou como estava.
- Nao mexeu em stop, lote, alvo, spread, RR, confianca de IA, nem em regra de entrada ou de saida.
- Nao escreveu "10/10".

---

## 7. Prova crua (para quem quiser reconferir)

```
# orders (extracto, 4 entradas do EA)
2013744150 buy 0.02  tp=48123.25  sl=<ausente>
2013747020 buy 0.01  tp=47931.56  sl=<ausente>
2013747583 buy 0.01  tp=47952.36  sl=<ausente>
2013747915 buy 0.01  tp=47943.46  sl=<ausente>

# posicao aberta (get_trading_open_positions)
2013747915 buy 0.01 BTCUSD magic=2026001 price_open=47544.15 stop_loss=47594.15 take_profit=47943.46 profit=1.78

# codigo
ExecutionEngine.mqh:1021  ExecRequest req;
ExecutionEngine.mqh:1027  req.sl      = 0.0;   // entrada sem stop: SL e armado depois, no lucro
SmartExecution.mqh:244    request.sl = exec_req.sl;

# journal
21:17:28.378  [LADDER] #2013747915 | BTCUSD | lucro 2.02 USD | SL 47594.15000 | TP 47943.46000 | arm 5.00 | alvo 5.50 | STOP NA ENTRADA

# simbolo
BTCUSD digits=2 point=0.01 contract=1 trade_stops_level=0 bid=47718.55 ask=47758.55 spread=40.00
```

---

## 8. Nota de numeracao, escrita depois do facto

Este acto foi escrito as 22:12 com o ID **P1.3831**, escolhido por leitura do `EQUIPE\IDS.md` apenas. As 22:13 o
`EQUIPE\LOCK_CODIGO.md` foi lido de novo e tinha, desde as **22:09**, a janela **P1.3831 do ALFA** (limite 22:29,
com `Core\ExecutionEngine.mqh` na lista de ficheiros). O numero nao era meu.

- **P1.3831 = ALFA** (reserva anterior, no ficheiro de lock).
- **P1.3832 = este acto** (diagnostico, zero ficheiros de codigo).

O que isto ensina, e fica escrito: **o ID nao se escolhe pelo IDS, escolhe-se lendo o LOCK primeiro** - o IDS
regista o que foi usado, o LOCK regista o que esta' a ser usado. Ler so' o IDS produz exactamente a colisao que o
P1.3826 sofreu em 12/12 as 19:58.

E uma segunda consequencia pratica: **nao escrevi a minha linha na tabela de reservas do LOCK** enquanto o ALFA
tem a janela aberta. Acrescentar uma linha exige ler-reescrever o ficheiro inteiro, e fazer isso por cima de quem
esta' a escrever nele e' o defeito que o R5 proibe. A linha do P1.3832 fica **pendente** para o fim da janela do
ALFA (depois das 22:29), ou para quem fechar o lock a seguir.

---

## 9. Revalidacao contra o v1.2.330 (acto P1.3834, 12/12/2026 23:00)

O ALFA entregou o **P1.3831 / v1.2.330** as 22:11:38, depois de esta nota estar escrita. A pergunta que se poe a
qualquer diagnostico e' se ele continua verdadeiro quando o codigo muda debaixo dele. Foi medido, nao suposto:

| Fonte | Medido as 22:50-23:00 | Coerente |
|---|---|---|
| cabecalho `XAU_AI_PRO.mq5` L3 | `// XAU_AI_PRO v1.2.330` | sim |
| `#property version` (directiva real, L1358) | `"1.530"` | sim |
| `XAU_AI_PRO.mqproj` `"version"` | `1.530` | sim |
| `XAU_AI_PRO.mqproj` `"description"` | `XAU_AI_PRO v1.2.330 - ...` | sim |
| `EA_VERSION_STRING` (`Enterprise\VersionManager.mqh`) | `1.2.330` | sim |
| `EV_VERSION_STRING` (`Monitoring\EventEmitter.mqh`) | `1.2.330` | sim |
| binario `.ex5` | 1 350 240 B `E347C2ACCEE84D291D11FC940BA2A661` mtime 22:11:36 | sim |
| journal (setima fonte) | `[START] XAU_AI_PRO v1.2.330` 22:11:38.342 (BTCUSD) e .501 (ETHUSD) | sim |

**Um unico reload** para o v1.2.330 (R6 cumprido pelo ALFA: 4 reloads em 7 minutos foi o que o LOCK nasceu para
travar; desta vez foi 1).

### 9.1 O ponto que importava a esta nota

O `req.sl` que fundamenta a Q-239 **nao mudou de valor**: continua `req.sl = 0.0;` com o mesmo comentario
`// entrada sem stop: SL e armado depois, no lucro`. Mudou de **linha**: era `Core\ExecutionEngine.mqh` **L1027** e
passou a **L1081**, porque o ALFA acrescentou 54 linhas antes dela (ficheiro 78 821 B, mtime 22:09:36, CRLF 1736/0/0).
O ficheiro continua a ter **um unico** `ExecRequest` em codigo (L1076) e **tres** atribuicoes a `req.sl`: a de
entrada a zero (L1081) e as duas de calculo (L1352 e L1363). Logo a conclusao da Q-239 - a entrada nasce sem stop por
desenho declarado - **vale igualmente para o v1.2.330**.

### 9.2 O modulo do P1.3830 sobreviveu ao build do ALFA

Nao era garantido: o ALFA recompilou a arvore inteira, e o `Enterprise\DatabaseManager.mqh` e' chamado pelo
`XAU_AI_PRO.mq5` que ele editou. Medido no journal as 22:11:38.567 / .580 / .917 / .931, nos dois graficos:

```
[DATABASE] DatabaseManager inicializado | ficheiro=MQL5\Files\XAU_AI_PRO_enterprise.db | via=NATIVA (Database*), sem DLL
[DATABASE] Connected: MQL5\Files\XAU_AI_PRO_enterprise.db
[DATABASE] handle=aberto | ... | ligada: DatabaseOpen obteve handle (via NATIVA, sem DLL)
```

O modulo do Caminho B continua ligado e sem DLL depois de um build de outra mao.

### 9.3 O que a Q-241 se tornou

A Q-241 perguntava se se aceita a entrada sem stop. **Deixou de ser pergunta aberta**: o dono ja' decidiu por
escrito em **25/11/2026** e a decisao esta' no codigo, em `Core\Config.mqh` **L1620-1633** -
"*DECISAO DO DONO (delta): estrategia do crescimento sem stop banca abaixo de 100 usd e alvos curtos de 0.50 a 1.00
podendo chegar a 2.00 usd*" - justificada com a operacao real de 25/11 22:48 (GOLD SELL 0.01, ticket 99950877), em
que um SL de entrada de 300 pts valia exactamente os 3.00 USD do risco e gastou o orcamento do dia num trade.

O que essa decisao tem por tras, tambem medido em `Core\Config.mqh`:

- `EnableStoplessEntry = true` (L1634);
- `StoplessEmergencyPoints = 0` = auto, R x `StoplessEmergencyRMult` (L1639);
- `StoplessEmergencyRMult = 1.5` (L1666) - o vigia corta a mercado em 1.5R, e nao em 3xATR como antes (L1657-1663);
- `MaxTotalRiskPercent = 0.50` (L424) e `MaxDailyLossPercent = 60.0` (L159).

O input e' lido em 10 sitios: `Config` L1724, `ExecutionEngine` L199 / L965 / L1293 / L1482 / L1528,
`PositionManager` L1078 / L1220, `BreakEven` L115. Ou seja: nao e' um resto esquecido, e' um caminho com dono.

### 9.4 O que sobra, e e' novo: Q-243

A decisao diz "*banca abaixo de 100 usd*" e o freio diario foi justificado com "*saldo 7.34 -> ~4.40 USD = ~3 perdas
de 1.50*". Medido as 22:59: **nao ha' nenhuma condicional por saldo** no caminho do stopless - a unica baliza de
saldo no `Config.mqh` e' `GrowthStopMinBancaUsd = 100.0` (L2363) e serve para armar a proteccao, nao para escolher o
modo de entrada. A conta do forward e' a demo 1302510369, **demo**, saldo **12 493.24 USD**. Em percentagem,
`MaxDailyLossPercent = 60.0` autoriza **7 495.94 USD/dia**: 2 498x o valor com que foi justificado.

Isso e' materia de risco e nao se toca: **Q-243** ficou aberta com a pergunta escrita, a espera de autorizacao
escrita do dono. Nenhum input foi alterado neste acto.

### 9.5 O que o P1.3834 NAO fez

- Nao tocou em nenhum ficheiro de codigo: `Core\ExecutionEngine.mqh` (22:09:36), `XAU_AI_PRO.mq5`,
  `VersionManager.mqh`, `EventEmitter.mqh` e `.mqproj` tem os mtimes do ALFA, nao os meus.
- Nao compilou, nao provocou reload, nao colocou nem alterou ordem alguma.
- Nao alterou lote, alvo, stop, spread, RR, confianca de IA ou qualquer parametro de risco.
- Nao escreveu "10/10" em lado nenhum: o GATE_REAL e os 30 dias de forward em DEMO continuam por cumprir.
---

## 10. O que se mediu do lado do ALFA depois das 23:00 (facto, sem interpretacao)

Este acto nao julga a janela de outra mao; mede-a, que e' o que o `LOCK_CODIGO.md` manda fazer (R7: "este ficheiro
mede, nao promete"). Enquanto este turno corria, o journal devolveu **tres recargas** do EA nos dois graficos:

| Hora (local) | Versao anunciada | Fonte |
|---|---|---|
| 23:11:08.406 / 23:11:09.035 | `v1.2.330` | `[START]` BTCUSD e ETHUSD |
| 23:20:32.454 / 23:20:33.024 | `v1.2.331` | `[START]` BTCUSD e ETHUSD |
| 23:22:04.335 / 23:22:21.155 | `v1.2.331` | `[START]` BTCUSD e ETHUSD |

Os ficheiros acompanham: `Enterprise\VersionManager.mqh` mtime 23:19 (381 905 B) e `.ex5` mtime 23:20
(1 352 888 B) - logo houve pelo menos **duas** compilacoes depois das 23:00, e a primeira das tres recargas
(23:11) saiu ainda com a identidade `v1.2.330`. Estado medido da janela `P1.3833` do ALFA: aberta as 22:29 com
limite as 22:49, e as 23:25 ainda em curso, com **tres** recargas onde o **R6** pede no maximo **uma** por janela.

Nao ha' aqui nada a corrigir por mim: o `R5` proibe-me de escrever nos ficheiros da janela dele e o fecho da
`P1.3833` e' acto do dono da janela. Fica medido, com hora e linha de journal, para quem fechar a janela o poder
registar.

### 10.1 O forward continua vivo e intacto

A posicao `2013747915` (BTCUSD buy 0.01, magic 2026001, comentario `XAI_G1`, entrada 01:25:00 do servidor,
`price_open` 47 544.15, `stop_loss` 47 594.15, `take_profit` 47 943.46) **continua aberta** as 23:00, com
+2.68 USD. As recargas nao a fecharam nem lhe tocaram: o `stop_loss` que a armadura do `MoneyLadder` pos la' as
02:17:28 do servidor continua no broker. O saldo esta' em 12 493.24 USD e o equity em 12 495.29 USD, e a conta e'
**demo** (`"name": "Demo Account"`, `"type": "demo"`, servidor `XMGlobal-MT5 6`, `margin_mode` hedging).

Consequencia pratica para a verificacao que falta: enquanto esta posicao nao fechar, a tabela `trades` do
`XAU_AI_PRO_enterprise.db` continua com **0 linhas** e o INSERT ponta-a-ponta do P1.3830 continua **por provar por
observacao**. O que ja' esta' provado e' que a ligacao nativa funciona depois de dois builds de outra mao:
`[DATABASE] Connected` e `handle=aberto` nos dois graficos, as 22:11:38 e outra vez a cada `[START]`.

