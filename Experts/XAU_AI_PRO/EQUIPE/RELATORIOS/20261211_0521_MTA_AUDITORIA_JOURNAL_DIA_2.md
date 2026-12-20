# 2026-12-11 05:21 — JOURNAL DIA 2 (20261211): O QUE PERSISTE E O QUE MELHOROU

**Fonte:** `MQL5\Logs\20261211.log` (1 317 linhas, 00:00→05:21 local) e `Logs\20261211.log` (970 linhas).
**Continuação de:** `20261210_2326_MTA_AUDITORIA_JOURNAL_15_MENTIRAS.md` (mesmos IDs A-*).
**Leitura:** audit de leitura. Nada foi alterado.

---

## 0. Correção da minha própria leitura de ontem (obrigatória)

Ontem escrevi que as entradas ficavam «sem SL no broker». **Está errado.** O histórico
de posições de hoje mostra que **todas** as 9 posições fechadas do EA tinham `stop_loss`
preenchido e `close_reason: "Stop loss"`. O `stop=sem stop` do `[RESUMO]` é verdade
apenas **no instante** anterior ao `[SEM STOP] VIGIA` armar — não é a vida da posição.

Prova (posições do EA, magic 2026001/2026003, hoje):

| Ticket | Símbolo | Abriu | Fechou | `close_reason` | SL | P/L |
|---|---|---|---|---|---|---|
| 2012339184 | ETHUSD | 10/12 21:31 | 11/12 02:37 | Stop loss | 1454.95 | +2.22 |
| 2012375818 | BTCUSD | 10/12 22:27 | 11/12 01:00 | Take profit | — | +6.12 |
| 2012476957 | ETHUSD | 11/12 02:51 | 11/12 04:19 | Stop loss | 1458.62 | +0.40 |
| 2012484327 | BTCUSD | 11/12 02:59 | 11/12 04:27 | Stop loss | 47171.52 | +1.26 |
| 2012551350 | ETHUSD | 11/12 04:32 | 11/12 05:07 | Stop loss | 1450.12 | +0.66 |
| 2012553490 | BTCUSD | 11/12 04:35 | 11/12 05:07 | Stop loss | 46751.09 | +1.22 |
| 2012589566 | ETHUSD | 11/12 05:44 | 11/12 10:08 | Stop loss | 1438.34 | +1.19 |
| 2012604305 | BTCUSD | 11/12 06:12 | 11/12 08:32 | Stop loss | 46749.43 | +1.47 |
| 2012699538 | BTCUSD | 11/12 08:43 | 11/12 09:51 | Take profit | 46503.93 | +6.01 |

**9 fechamentos, 9 positivos, +20.55 USD.** Os 7 «Stop loss» fecharam **em lucro**: o
`[SEM STOP] VIGIA` move o SL para dentro do ganho antes de o preço voltar. O mecanismo
funciona; o que mente é o rótulo do `[RESUMO]`.

---

## 1. O que PERSISTE (mesmos IDs de ontem)

| ID | Medição de hoje | Ontem |
|---|---|---|
| severidade | `ERRO`=0, `FALHA`=0, `critical`=0, `REJEIT`=0, `WARNING`=0 (case-sensitive) | igual |
| A-01 | `[ADP] poll sem resposta \| http=1001 \| erros=0` — **644×** em 5 h | 470× em 24 h |
| A-02 | `[DATABASE] DESATIVADA … nada e gravado na base` — 5× | 19× |
| A-08 | `EXECUTION: SIMULACAO APROVADA \| Prob=0.95` — 3× | 9× |
| A-09 | `EXECUTION: SIMULACAO APROVADA \| BTCUSD \| Prob=0.95 \| RR=17.14` (01:12:48) | 9× |
| A-13 | `[AI] AUTORIDADE RECUSADA \| … score=41.70 \| piso=30.00 \| motivo=MTF contra a IA` — 7× | 13× |
| A-15 | `entradas_hoje(conta)=N` continua com valor por magic | igual |
| A-16 | `[no changes]` — 8× (ETH #2012551350 às 00:01:02 e 00:01:03, 1 s de intervalo) | 13× |
| A-19 | `stop=sem stop` no `[RESUMO]` — 77× | idem |

## 2. O que MELHOROU

- `[AI] INDISPONIVEL` = **0** hoje (ontem 2); `GATEWAY` só 5 linhas.
- `[MCP]` = **0** ocorrências hoje (o EA não voltou a imprimir `nao arrancou` nesta janela).
- `[DATABASE] DatabaseManager initialized` não voltou a aparecer (A-02 metade desapareceu: só sai a linha honesta).
- `[VIGIA FECHOU]` = 0 e 9 fechos por SL/TP: o vigia passou a **ser** o stop, não a anunciá-lo.

## 3. DEFEITO REPRODUZIDO NO 2.º DIA — a única falha de negociação

```
ontem  05:13:32.762  failed modify #0 buy 0  sl: 0.00, tp: 0.00 -> sl: 48499.39, tp: 48259.94 [Position doesn't exist]
hoje   04:51:28.292  failed modify #0 buy 0  sl: 0.00, tp: 0.00 -> sl: 46491.67, tp: 46264.14 [Position doesn't exist]
```

Nas duas ocorrências a modificação foi enviada **no mesmo segundo** em que a posição
fechou (hoje: `2012699538` fechou por TP às 09:51:28 server = 04:51:28 local). Não é azar:
é uma corrida entre o `PositionModify` e o fecho. Assinatura idêntica, ticket `#0`, SL/TP
da posição já morta. Merece ID próprio — é o único erro de negociação em dois dias.

## 4. Conclusão do dia 2

- O EA **opera e ganha** nesta amostra (9/9, +20.55 USD), mas continua a **descrever-se
  mal**: 77 linhas a dizer «sem stop» em posições que tinham stop, RR=17.14 numa entrada
  cujo SL real é o vigia, e `erros=0` num poll que falhou 644 vezes.
- O journal dos programas **não tem uma única tag de erro** — a ausência de erros no log
  não é prova de ausência de erros; é prova de que o log não os classifica.
- Uma amostra de um dia não é prova de rentabilidade. O que aqui se mede é o **log**, não a estratégia.
