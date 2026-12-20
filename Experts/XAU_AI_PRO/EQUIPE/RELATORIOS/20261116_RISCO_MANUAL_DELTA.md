# Risco da mesa manual - conta 113568614 (MetaQuotes-Demo)

**Autor:** DELTA · **Data:** 16/11/2026 20:38 (01:38 servidor) · **Ordem:** DONO, "autorizado" apos a resposta D-197
**Fonte:** `get_trading_history_positions` 01/05/2026 -> 17/11/2026 (unica fonte usada) + `trade_order_calc_margin`
**Universo:** posicoes com `open_reason` = `Client` ou `Mobile` (magic ausente/0). As posicoes `Expert` com magic `2026001` ficam fora e sao do EA.

---

## 1. O que a mesa manual fez, medido

| Metrica | Valor medido |
|---|---|
| Posicoes manuais fechadas | **57** (todas XAUUSD) |
| Periodo coberto | 26/10/2026 -> 16/11/2026 (**22 dias**, 11 dias com actividade) |
| Ganhos / perdas | **53 / 4** -> taxa de acerto **92,98 %** |
| Soma dos resultados | **+3 038,14 USD** |
| Bruto ganho | 3 251,02 USD |
| Bruto perda | **212,88 USD** |
| Profit factor | **15,27** |
| Maior ganho | **+949,00 USD** (`11096945106`, 1,0 lote, 26/10) |
| Maior perda | **-137,00 USD** (`11401974092`, 1,0 lote, 16/11 03:29:49 -> 03:30:06, **17 segundos**) |
| Tamanho maximo | **1,0 lote** (7 posicoes), 0,5 lote (6), 0,2 lote (5), 0,1 lote (28), 0,02 -> 0,05 (restantes) |
| **Posicoes SEM stop loss** | **54 de 57 = 94,7 %** |

Sobre a taxa de acerto: 92,98 % com PF 15,27 **nao e' um resultado bom, e' um resultado incompleto**. Um book que ganha 53 vezes e perde 4 nao mostra o risco que corre - mostra o risco que ainda nao correu. O numero que falta (a cauda) e' exactamente o que a ausencia de SL deixa em aberto.

## 2. O risco que a ausencia de SL deixa em aberto - aritmetica, nao opiniao

Medido: `trade_order_calc_margin` XAUUSD 1,0 lote a 3 876,20 = **3 876,20 USD de margem** (contrato de 100 oz).
Logo **1,00 de movimento de preco = 100,00 USD** por lote.

| Cenario | 1,0 lote sem SL | 1,5 lotes (basket de 16/11) | % do saldo actual (13 038,61) |
|---|---|---|---|
| movimento adverso de **13,70** (o do pior trade medido) | -1 370 USD | -2 055 USD | 10,5 % / 15,8 % |
| movimento adverso de **40,00** (rotina em XAUUSD num dia) | **-4 000 USD** | **-6 000 USD** | **30,7 % / 46,0 %** |
| movimento adverso de **100,00** (2,6 %) | -10 000 USD | -15 000 USD | 76,7 % / 115 % (conta negativa) |

O pior trade medido perdeu 1,37 de preco. **XAUUSD faz 40,00 num dia normal.** Com 94,7 % das entradas sem SL e 1,0 lote, o intervalo entre "PF 15,27" e "conta negativa" e' **um dia de 2,6 %**.

## 3. Concentracao simultanea (nao e' trade a trade, e' basket)

- **26/10 03:08:54 -> 03:16:34** - 10 posicoes abertas em 7 min 40 s, fechadas quase todas no mesmo segundo (03:26:22 - 03:26:25). Volume simultaneo **1,9 lotes** = 190 oz = **~758 100 USD de nocional** a 3 990.
- **16/11 03:30:59 -> 03:31:48** - 1,5 lotes simultaneos (`11401992003` 1,0 + `11402004822` 0,5, ambos fechados 03:33:21) = **5 814,30 USD de margem**.

Um basket de 1,9 lotes sem SL nao tem "perda maxima por trade"; tem perda maxima **por direccao**. E os 10 fecharam no mesmo segundo - ou seja, a decisao de sair foi unica, o que tambem significa que a decisao de **nao** sair teria sido unica.

## 4. O que o proprio EA tem e a mesa manual nao tem

Medido nos 13 graficos vivos (`list_open_charts`):

| Guarda | EA (13/13 graficos) | Mesa manual (57 posicoes) |
|---|---|---|
| `RequireStopLoss` | **true** | **3 de 57** tem SL |
| `RiskPercent` | **0,5** (65,19 USD no saldo actual) | **3 876,20 USD** de margem por lote = 59x |
| `MaxDrawdownPercent` | 6,0 | nao existe |
| `MaxDailyLossPercent` / `MaxDailyLossUsd` | 3,0 / 600,0 | nao existe |
| `EnableStreakBrake` (3 perdas -> 240 min) | true | nao existe |
| `MaxOpenPositions` | 50 (declarado) | sem tecto observado |
| `EnableRealAccountGuard` / `BlockRealAccounts` | **true / true** | nao aplicavel |

**A conclusao que interessa:** o EA esta bloqueado de abrir posicoes em conta real por uma guarda que o DONO declarou, e essa guarda recusa precisamente o que a mesa manual faz 54 vezes em 57 - entrar sem stop. Nao e' o EA que esta a ser timido. E' a mesa manual que esta a correr o risco que o gate existe para impedir.

## 5. O que isto NAO prova

- Nao prova que a mesa manual vai perder. Prova que **o ganho medido nao paga o risco medido**, porque a cauda nunca apareceu em 22 dias.
- Nao prova que o EA e' melhor. O EA tem **0 trades abertos dentro da janela** (P1.3677) e PF historico **0,66** contra piso 1,20 (G7). O EA nao esta'provado; esta'**contido**.
- Nao e' recomendacao de operar. E' a medicao que faltava para a pergunta "porque nao posso pôr o EA em real hoje": **porque o gate mede o EA e nao mede a mao, e a mao e' que esta' a arriscar 30 % do saldo por trade.**

## 6. Regra que fica proposta ao DONO

Uma so, e e' a que falta em `GATE_REAL.md`:
> Toda a exposicao em conta real - EA **e** manual - passa pelo mesmo tecto: SL obrigatorio, risco por trade <= 0,5 % do saldo e exposicao simultanea <= `MaxExposurePercent` (20,0). Enquanto o manual estiver fora do gate, o gate mede metade da conta.

**Nao aplicada. E' decisao do DONO.**
