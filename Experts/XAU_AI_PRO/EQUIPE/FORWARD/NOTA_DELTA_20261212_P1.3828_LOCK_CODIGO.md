# NOTA DELTA - P1.3828 - LOCK DA ARVORE DE CODIGO

- **Data/hora:** 12/12/2026 20:01 (local, -03:00)
- **Entrega:** `P1.3828`
- **Tipo:** acto de **processo**. **Sem alteracao de codigo. Sem build. Identidade nao tocada.**
- **Autor:** DELTA
- **Ficheiro novo:** `EQUIPE\LOCK_CODIGO.md` (12 317 B)
- **Ficheiros alterados:** `EQUIPE\IDS.md` (acrescentadas 6 linhas de registo)
- **Binario:** intocado - continua o de **19:58:59**, 1 341 206 B, md5 `259825080464A3635A4D4BDACF7BBDA9`
- **Forward:** nenhum reload provocado por mim

---

## 1. O que o dono autorizou e o que mudou no plano

O passo autorizado era "serializar as duas maos: criar dono/janela de LOCK para a arvore de codigo", proposto
como `P1.3826`. **Ao medir antes de escrever, o plano mudou por duas razoes factuais:**

1. O `P1.3826` **ja nao estava livre**. As 19:58:26 o ALFA escreveu `P1.3826` no cabecalho do
   `Monitoring\TradeLoggerSQLite.mqh` (busy_timeout + 4 tentativas no INSERT). Duas maos deram o mesmo numero a
   entregas diferentes com 6 minutos de intervalo, sem se verem.
2. As 19:59:08 - **enquanto eu media** - o `XAU_AI_PRO.mq5` foi escrito outra vez e o cabecalho passou a
   `// XAU_AI_PRO v1.2.327`. Ou seja: havia uma janela de escrita aberta por outra mao **naquele instante**.

Fazer o lock passou a ser mais urgente e nao menos, e o numero da entrega passou a `P1.3828`.

---

## 2. O que foi medido antes de escrever a primeira linha

Tudo por `mtime` + `md5` do sistema de ficheiros e por `get_expert_journal`. Nada inferido.

| Ficheiro | Bytes | mtime | md5 | Identidade declarada |
|---|---|---|---|---|
| `XAU_AI_PRO.mq5` | 261 594 | 19:59:08 | `C9AA762068098232C2A1CE9B3915BD75` | cabecalho L3 = **v1.2.327** |
| `XAU_AI_PRO.mqproj` | 14 928 | 19:52:48 | `C941E5F15FBFD3B1D1F1D305C17D688F` | `"1.526"` / `v1.2.326` |
| `Enterprise\VersionManager.mqh` | 373 658 | 19:52:48 | `18064B8AEF41057106DFDE2A30819F21` | `EA_VERSION_STRING "1.2.326"` |
| `Monitoring\EventEmitter.mqh` | 18 141 | 19:52:38 | `81479404A10FD1091674D4142DCC6B2A` | `EV_VERSION_STRING "1.2.326"` |
| `Monitoring\TradeLoggerSQLite.mqh` | 16 860 | 19:58:26 | `7A55DA59329D8B57C105E9BD9783130A` | `P1.3826` do ALFA |
| `Enterprise\DatabaseManager.mqh` | 14 607 | 19:41:08 | `CAC8CFAAF08D20CA5090724A39F2EA7B` | Caminho B (por portar) |
| `XAU_AI_PRO.ex5` | 1 341 206 | 19:58:59 | `259825080464A3635A4D4BDACF7BBDA9` | **v1.2.326** (journal) |

**A identidade esta incoerente agora**: 1 fonte em `v1.2.327`, 4 fontes em `1.2.326`, e o binario a correr
`1.2.326`. Isso nao e defeito de codigo - e a fotografia de uma janela aberta.

---

## 3. A linha do tempo que prova o problema

| Hora | O que aconteceu | Prova |
|---|---|---|
| 19:52:38 | `EventEmitter.mqh` escrito | mtime |
| 19:52:45 | `.ex5` 1 339 700 B (entrega **P1.3824** do DELTA) | md5 `ECD58933573AD965067070364D5BE9F8` |
| 19:52:46.026 / .091 | forward recarrega - `[START] XAU_AI_PRO v1.2.325` (BTCUSD e ETHUSD) | journal |
| 19:52:48 | `VersionManager.mqh` **e** `mqproj` escritos | mtime |
| 19:53:29 | `.ex5` recompilado | mtime |
| 19:53:29.915 / .960 | forward recarrega - `[START] v1.2.326` | journal |
| 19:55:19 | `XAU_AI_PRO.mq5` escrito (arvore -> 1.2.326) | mtime |
| 19:57:22 | minha `NOTA_DELTA_20261212_P1.3824_v1.2.325.md` | mtime |
| 19:57:38.266 / .314 | forward recarrega 3.a vez - `[START] v1.2.326` | journal |
| 19:58:26 | `TradeLoggerSQLite.mqh` escrito (**P1.3826** do ALFA) | mtime |
| 19:58:59 | `.ex5` 1 341 206 B | md5 `259825080464A3635A4D4BDACF7BBDA9` |
| 19:58:59.737 | forward recarrega 4.a vez - `[START] v1.2.326` | journal |
| 19:59:08 | `XAU_AI_PRO.mq5` escrito com cabecalho `v1.2.327` (P1.3827 do ALFA, em curso) | mtime + leitura |

**9 escritas de ficheiro e 3 compilacoes em 7 minutos. 4 reloads do EA numa conta DEMO.** Nenhuma das maos sabia
da outra. Nao houve perda de codigo nem de changelog - houve **ambiguidade de registo**, que e o que o protocolo
"um build = uma entrega com ID distinto" existe para impedir.

---

## 4. Achado novo sobre a identidade: o binario nao e pesquisavel

Medido agora, no `.ex5` de 1 341 206 B:

```
procurar "1.2.324" -> 0 ocorrencias
procurar "1.2.325" -> 0 ocorrencias
procurar "1.2.326" -> 0 ocorrencias
procurar "1.2.327" -> 0 ocorrencias
```

O `.ex5` e comprimido e **nao guarda a cadeia de versao em claro**. Consequencia para o protocolo: a verificacao
de identidade do binario nao pode ser feita por `findstr`, por `grep`, nem por "o ficheiro tem mtime novo". **A
unica prova e a linha `[START]` que o EA escreve no journal.** Passa a ser a setima fonte de identidade:

1. cabecalho `XAU_AI_PRO.mq5` (L3)
2. `#property version`
3. `"version"` do `.mqproj`
4. `"description"` do `.mqproj`
5. `EA_VERSION_STRING` (`VersionManager.mqh`)
6. `EV_VERSION_STRING` (`EventEmitter.mqh`)
7. **`[START]`/`[VERSION]` no journal do expert** (o binario)

---

## 5. O que ficou escrito: `EQUIPE\LOCK_CODIGO.md`

Nove seccoes. As regras, que sao a parte que interessa:

- **R1 - Reservar ID antes de editar.** Quem vai construir escreve primeiro no ficheiro: ID, dono, ficheiros,
  hora de inicio, hora limite. Um ID pertence a quem o reservou primeiro **no ficheiro**, nao a quem o usou
  primeiro no codigo.
- **R2 - Janela de escrita exclusiva, maximo 20 minutos.** Se fechar sem build, o ID **queima-se** e nao se
  reaproveita.
- **R3 - Janela de build exclusiva.** Quem compila le de volta o `[START]` e mede bytes+md5+mtime antes de fechar.
- **R4 - Estado coerente nas SETE fontes no fim da janela.**
- **R5 - Ninguem escreve no ficheiro de outro dono.** Espera, pede, ou faz outra coisa.
- **R6 - No maximo um reload do forward por janela**, justificado pela entrega e registado na nota.
- **R7 - O ficheiro mede, nao promete.** Onde nao houver prova escreve-se `por medir`.

O ficheiro tem ainda a tabela de estado medido, a linha do tempo, a seccao de reservas com o estado do lock
(**LIVRE desde 12/12 20:01**) e as proibicoes que continuam em vigor (nenhuma ordem real sem instrucao
explicita, nenhum re-attach, nenhum commit sem pedido, nenhuma remocao de guarda de risco).

Fica separado do `EQUIPE\LOCK.md` de proposito: aquele descreve **o terminal e a conta real** (ultima entrada
10/12 17:50) e este descreve **a arvore de codigo**. Um lock para duas coisas diferentes seria um lock que nao
protege nenhuma.

---

## 6. Fila tecnica registada (medida por leitura, NAO aplicada)

Da leitura integral do `Monitoring\TradeLoggerSQLite.mqh` (456 linhas), quatro achados. Nenhum foi escrito: a
arvore estava a ser editada pela outra mao e um build meu publicaria o trabalho dela com o meu ID.

**F1 - `InsertTradeOnce` pode declarar SUCESSO quando o INSERT nunca foi preparado** (L253-255):
`int e = GetLastError(); ... return(e);` - se `e` vier `0`, o chamador na L313 faz `if(err == 0) return(true);` e
o trade fica dado como gravado **sem uma linha escrita**. E a mesma classe de defeito que o P1.3824 corrigiu
(verdade silenciosa), agora ao contrario: mentira silenciosa. Correccao: o ramo nunca devolve `0`.

**F2 - O mesmo defeito no BIND** (L275-278).

**F3 - Recusa muda quando a base esta fechada** (L306 em `InsertTrade`, L336 em `GetTradeByTicket`): `return(false)`
sem `Print`. No caminho do EA o P1.3824 ja cobre isto; um chamador novo volta a ficar sem rasto.

**F4 - 3 linhas com LF puro no `VersionManager.mqh`** (L65, L68, L69). Correccao de bytes, sem efeito semantico.

E fica registada a divida maior, medida agora: **117 fontes** `.mq5`/`.mqh`, a maioria com line endings mistos
(`AIConnector.mqh` 1 773 CRLF + 393 LF; `Core\Config.mqh` 2 466 + 35; `PositionManager.mqh` 1 332 + 204;
`MoneyLadder.mqh` 565 + 137). Normalizar reduz ruido de diff e **nao altera comportamento** - mas e trabalho de
janela propria.

---

## 7. O que este acto NAO fez (e porque)

- **Nao alterou codigo.** Zero `.mq5`/`.mqh`/`.mqproj` tocados por mim neste turno.
- **Nao compilou.** Motivo declarado: as 19:58:26 e as 19:59:08 a arvore foi escrita pela outra mao. Um build meu
  nesse intervalo teria (a) publicado o `P1.3826`/`v1.2.327` dela dentro de um binario com o **meu** ID e (b)
  reescrito o cabecalho dela. **Primeiro serializa-se, depois constroi-se.**
- **Nao subiu identidade.** A arvore continua com o que a outra mao deixou: `v1.2.327` no cabecalho do `.mq5` e
  `1.2.326` nas restantes cinco fontes. Nao "arrumei" essa incoerencia: arruma-la e acto do dono da janela
  `P1.3827`, e eu nao sou o dono dela.
- **Nao tocou em risco.** Nenhum limite, lote, alvo, stop, spread, RR, confianca de IA, regra de entrada ou saida.
  Nenhuma ordem real. Nenhum grafico reanexado. Nenhum `.chr` alterado.
- **Nao fez commit nem push.**

---

## 8. Proximo passo proposto

**`P1.3829` - fechar a fila tecnica sob o lock, numa so janela.** Ordem: abrir janela em `LOCK_CODIGO.md` com ID
`P1.3829`; aplicar F1 e F2 (o `0` deixa de significar sucesso) e F3 (recusa falante); normalizar F4; subir a
identidade nas seis fontes para `1.2.328`/`1.528`; **uma** compilacao; ler o `[START]` no journal e confirmar
`1.2.328` nos dois graficos; fechar a janela com bytes+md5+mtime na tabela.

Pre-condicao declarada: a janela `P1.3827` do ALFA tem de estar FECHADA (cabecalho `v1.2.327` com as cinco fontes
coerentes e nota escrita). Sem isso, `P1.3829` **nao abre** - foi exactamente esse erro que este turno veio parar.

---

## 9. Regra do protocolo

`EQUIPE\PROTOCOLO_CICLO_10_10.md`: **10/10 exige GATE_REAL 11/11 + 30 dias de forward em DEMO + autorizacao
escrita do DONO.** Nada disto esta cumprido. **Nao se declara "10/10" aqui, nem no changelog, nem na resposta ao
dono.** O que este turno entrega e uma coisa mais pequena e verificavel: a partir de agora, um build deixa de
nascer de duas maos ao mesmo tempo.

---

## 10. Adenda - segunda medicao as 20:01 (depois de escritos os dois ficheiros)

Enquanto esta nota e o `LOCK_CODIGO.md` eram escritos, a outra mao **fechou as escritas da janela dela**: as
20:00:28 os quatro ficheiros de identidade foram reescritos e as **seis fontes de texto passaram a dizer
`1.2.327` / `1.527`**. O binario **nao** foi recompilado.

| Fonte | Valor medido as 20:01 |
|---|---|
| cabecalho `.mq5` L3 | `// XAU_AI_PRO v1.2.327` |
| `#property version` | `"1.527"` |
| `.mqproj "version"` / `"description"` | `"1.527"` / `XAU_AI_PRO v1.2.327 ...` |
| `EA_VERSION_STRING` / `EV_VERSION_STRING` | `"1.2.327"` / `"1.2.327"` |
| `.ex5` (**setima** fonte) | 1 341 206 B, md5 `259825080464A3635A4D4BDACF7BBDA9`, **19:58:59** -> `[START] v1.2.326` |

Bytes medidos as 20:01: `.mq5` 263 521 (`57604E19489BF7CEF1AB7DA59401FE83`), `.mqproj` 14 928
(`70A77327301FD320DC5AC582966A8A34`), `VersionManager.mqh` 375 306 (`10F9E311BE14D61E769DAB6D1188D859`),
`EventEmitter.mqh` 18 141 (`DD2308C4BED6179DBC2554D1F5EFB615`).

A seccao 3 desta nota descreve o instante **19:59:08** e fica como esta: sao medidas, nao previsoes. O que muda e
a frase de estado: **as seis fontes ja estao coerentes; falta o build e a nota do `P1.3827`**. Enquanto o `[START]`
nao disser `1.2.327`, o que corre e `1.2.326` e e isso que se declara ao dono.

Consequencia pratica para o `P1.3829`: a pre-condicao (janela `P1.3827` fechada) fica a **um build e uma nota** de
distancia - nao a uma sessao de trabalho.
