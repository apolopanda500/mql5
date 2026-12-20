# DELTA - Medicao da DECISAO: D2 (25% do bid) vs D2' (mediana + bid 4x)

Data: 06/12/2026, 19:30-19:35 (local)
Sonda: `Scripts/delta_decision_measure.mq5` (read-only, sem `CTrade`)
Build em execucao: **v1.2.267 / "1.467"** (D2' = P1.3736)
Amostra: 810 barras pedidas por serie, **610 barras fechadas avaliadas** por serie

---

## 1. Que pergunta responde

O `20261206_DELTA_MEDICAO_D2.md` mediu **barras com leitura recusada**. Isso nao
responde ao que interessa ao operador: **quantos sinais mudam**. Esta sonda
avalia, barra fechada a barra fechada, a regra **real** do `SignalCore`:

```
BUY  : fast[1] > slow[1] && rsi[1] < 45 && rsi[1] > rsi[2]
SELL : fast[1] < slow[1] && rsi[1] > 55 && rsi[1] < rsi[2]
```

com os parametros reais do EA (`FastEMA=50`, `SlowEMA=200`, `RSIPeriod=14`,
`RSIPullbackBuy=45`, `RSIPullbackSell=55`), duas vezes: uma com a guarda antiga
(`|EMA-preco|/preco > 25%`), outra com a guarda D2' (`ema<=0` ou EMA fora de
`[0,25x;4x]` da mediana da janela ou a mais de 4x do preco).

Conta tres coisas por serie: barras **sem leitura**, barras com **BUY**, barras
com **SELL**.

---

## 2. Resultado agregado - 28 series (7 simbolos x M15/H1/H4/D1)

| Metrica | Guarda D2 (25% bid) | Guarda D2' (mediana + 4x) | Delta |
|---|---|---|---|
| Barras avaliadas | 17 080 | 17 080 | - |
| Barras SEM LEITURA | **1 686** (9,9%) | **0** | **-1 686** |
| Barras em que D2' recusa e D2 aceitava | - | **0** | **0** |
| Entradas BUY | 581 | 581 | **0** |
| Entradas SELL | 889 | 921 | **+32** |
| Entradas totais | 1 470 | 1 502 | **+32** |

Duas leituras imediatas e importantes:

1. **Zero regressoes.** Em 17 080 barras nao houve uma unica em que a guarda nova
   recusasse o que a antiga aceitava (`so_nova_recusa = 0`). O D2' e uma
   relaxacao limpa, nao uma troca de risco por outro.
2. **Delta de entradas = +32, todo do lado SELL, todo em cripto D1.** O BUY nao
   muda em serie nenhuma.

### As 5 series onde a decisao muda

| Serie | Sem leitura (D2 -> D2') | BUY | SELL | Delta |
|---|---|---|---|---|
| ADAUSD D1 | 335 -> 0 | 10 -> 10 | 23 -> 33 | **+10** |
| DOGEUSD D1 | 338 -> 0 | 8 -> 8 | 40 -> 49 | **+9** |
| ETHUSD D1 | 222 -> 0 | 29 -> 29 | 40 -> 45 | **+5** |
| SOLUSD D1 | 253 -> 0 | 29 -> 29 | 46 -> 51 | **+5** |
| XRPUSD D1 | 245 -> 0 | 26 -> 26 | 21 -> 24 | **+3** |
| **TOTAL (5 series)** | 1 393 -> 0 | 102 -> 102 | 170 -> 202 | **+32** |

As outras 23 series fecham `SO_LEITURA` (perdem recusas, nao mudam entradas) ou
`IGUAL`. `BTCUSD H4`, `SOLUSD H4`, `ADAUSD H4`, `DOGEUSD H4` e `XRPUSD H4`
recuperam 20-42 barras de leitura **sem** mudar uma unica entrada.

### Controlo GOLD

| Serie | Sem leitura (D2 -> D2') | BUY | SELL |
|---|---|---|---|
| GOLD M15 / H1 / H4 | 0 -> 0 | 36/21/20 | 27/45/33 |
| GOLD D1 | 3 -> 0 | 27 -> 27 | 5 -> 5 |

0 mudancas. O problema sempre foi cripto, e o D2' nao mexe no que estava bem.

---

## 3. Resultado no timeframe que o EA negoceia - M5

Os 5 graficos correm **M5 x4 (BTCUSD, ETHUSD, DOGEUSD, SOLUSD) + H1 x1 (BTCUSD)**.
Segundo passe da sonda com `InpTfs=M5`:

| Serie | Sem leitura (D2 -> D2') | Entradas (D2 -> D2') | Delta |
|---|---|---|---|
| BTCUSD M5 | 0 -> 0 | 54 -> 54 | 0 |
| ETHUSD M5 | 0 -> 0 | 42 -> 42 | 0 |
| SOLUSD M5 | 0 -> 0 | 51 -> 51 | 0 |
| XRPUSD M5 | 0 -> 0 | 55 -> 55 | 0 |
| DOGEUSD M5 | 0 -> 0 | 40 -> 40 | 0 |
| ADAUSD M5 | 0 -> 0 | 45 -> 45 | 0 |
| GOLD M5 | 0 -> 0 | 55 -> 55 | 0 |
| **TOTAL** | 4 270 barras, **0** recusas nas duas guardas | 342 -> 342 | **0** |

E a serie H1 do unico grafico H1 (BTCUSD, `PERIOD_CURRENT`): 23 barras recusadas
pela guarda antiga, 0 pela nova, **51 entradas nas duas** - delta 0.

---

## 4. Conclusao honesta

**O D2' nao altera uma unica entrada na configuracao que o EA corre hoje.**
Delta medido no M5: **0 em 4 270 barras**. Delta no H1: **0**. As +32 entradas
que ele produz existem **so em D1 de cripto**, timeframe em que nenhuma das 5
instancias negoceia.

O que o D2' faz hoje e outra coisa, igualmente verificavel: **tira a guarda do
caminho**. Em M15/H4/D1 de cripto, 1 686 barras deixam de ser declaradas
ilegiveis - 1 393 delas concentradas nas 5 series D1 onde antes a leitura
simplesmente nao existia. Ou seja: o simbolo deixa de estar mudo por defeito de
medicao. Se algum dia o EA correr D1 de cripto (ou se uma serie colapsar como a
USDBRL de 09/11), a leitura esta la.

E importante dizer o que isto **nao** prova:

- **Nao prova que as 32 entradas novas sejam boas.** Sao 32 SELL em D1 de cripto
  em tendencia de baixa - plausiveis pela regra, nao validadas por resultado.
- **Nao e um backtest.** A sonda replica a guarda e a regra de entrada, nao o
  ADX, o filtro de tendencia, o MTF, o score, a IA, o custo, o spread nem o
  risco. A confirmacao MTF (M15 EMA20/50) foi deliberadamente deixada de fora:
  nao depende da guarda, e como so pode cortar dos dois lados, o delta aqui
  medido e o **maximo** possivel.
- **O preco de referencia e o fecho da barra**, nao o bid vivo. E o analogo
  honesto para uma barra fechada, mas nao e a mesma grandeza.
- **A amostra e a historia que o terminal tem em cache** (810 barras por serie),
  nao a historia completa do simbolo.

---

## 5. Ficheiros

| Ficheiro | Conteudo |
|---|---|
| `Scripts/delta_decision_measure.mq5` | sonda (read-only), compilada 0 errors / 0 warnings |
| `EQUIPE/RELATORIOS/20261206_DELTA_PROVA_DECISAO.csv` | 28 series x M15/H1/H4/D1 + TOTAL |
| `EQUIPE/RELATORIOS/20261206_DELTA_PROVA_DECISAO_M5.csv` | 7 series x M5 + TOTAL |

Estado: 0 posicoes, 0 ordens, equity 8.55. Nenhum commit, nenhum push.
