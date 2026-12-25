# P0 do próximo build — spec medida

**Escrito em:** 2026-11-11 21:55 local
**Por:** MetaTrader Assistant (agente DELTA)
**Ordem do DONO:** "sim" — levar `MinAIConfidence = 40.0` para o P0 junto com a correção 10x
**Estado:** ESPECIFICAÇÃO. Nada do EA foi alterado e **nada foi recompilado** nesta ronda.

---

## Item 1 — A conversão 10x não é o que se pensava

### O que estava declarado

`risco_declarado_forward_2` dizia: *"Provável SYMBOL_TRADE_TICK_VALUE aplicado com o tick errado em RiscoEmDinheiroDaOrdem / CalculateDynamicLot"*.

**Essa hipótese está REFUTADA.** O `TICK_VALUE` não está aplicado com o tick errado — ele está **errado na ficha do broker**, e para os outros símbolos está certo.

### A medição, feita no terminal

Sonda `Scripts\XAI_TickValueProbe.mq5` (compilada 0 errors / 0 warnings, somente leitura, nenhuma ordem), executada às 21:52:53 em `XAUUSD,H1`. Compara a fórmula do EA com `OrderCalcProfit` — o motor de lucro do próprio terminal, que é a definição de verdade:

| Símbolo | EA hoje | Verdade (`OrderCalcProfit`) | Fator |
|---|---:|---:|---:|
| **XAUUSD** | **0,10000000** | **1,00000000** | **0,1000** |
| EURUSD | 1,00000000 | 1,00000000 | 1,0000 |
| USDJPY | 0,62649183 | 0,63000000 | 0,9944 |
| USDCHF | 1,20164866 | 1,20000000 | 1,0014 |
| USDBRL | 1,77850499 | 1,78000000 | 0,9992 |
| USDCLP | 0,01014271 | 0,01000000 | 1,0143 |

**O defeito é exclusivo do XAUUSD.** Os cinco pares de Forex estão dentro de ±1,5% — a fórmula `(tickValue/tickSize)*point` está correta para eles.

### A ficha do XAUUSD

```
digits=2  point=0.01000000  tick_size=0.01000000
tick_value=0.10000000  tick_value_profit=0.10000000  tick_value_loss=0.10000000
contract_size=100.0000
```

Os **três** campos de valor de tick dizem 0,10. Não há campo correto para trocar.

Confirmação independente pelo motor do terminal:

```
trade_order_calc_profit(XAUUSD, buy, 1.00 lot, 4000.00 -> 4000.01) = 1.00 USD
```

Um ponto em 1 lote vale **1,00 USD**, não 0,10. O `tick_value` da ficha é **10x menor que o próprio cálculo de lucro do broker**.

### A armadilha: a correção óbvia também está errada

`contract_size × point` dá `100 × 0,01 = 1,00` — **certo para o XAUUSD**. Mas no USDJPY dá `100000 × 0,001 = 100` (iene, não dólar), quando a verdade é 0,63. Foi exatamente por isso que o código em `Config.mqh:1109-1111` escolheu `TICK_VALUE` como primeira fonte:

> *"A fonte correta é a ficha do símbolo: `TICK_VALUE` já vem na MOEDA DA CONTA. O fallback por contrato continua existindo, mas DEPOIS."*

Ou seja: **`TICK_VALUE` está certo para Forex e errado para o ouro; `contract_size` está certo para o ouro e errado para Forex.** Trocar um pelo outro só move o defeito de lugar.

### A única fonte correta para os seis

`OrderCalcProfit`. Por construção — ele é o mesmo motor que paga o lucro. Fator 1,0000 em Forex e a verdade no ouro, porque é a referência.

---

## Item 1 — Patch proposto

### Novo helper (uma fonte, os dois sentidos)

O comentário em `Config.mqh:1092-1094` já fixa a regra: *"Se cada um dividisse por conta própria, um deles acabaria com um numero e o outro com outro"*. Portanto **um** helper, usado por `DistanciaPontosParaRiscoUSD` (:1112) e por `RiscoEmDinheiroDaOrdem` (:1175).

```mql5
//------------------------------------------------------------------
// Valor em moeda da conta de UM ponto, para 1 lote.
//
// Fonte: OrderCalcProfit sobre 1 ponto de distancia. E o mesmo motor
// que calcula o lucro da ordem, portanto nao pode divergir dele.
//
// Porque nao (tickValue/tickSize)*point: MEDIDO em 11/11/2026 com
// Scripts/XAI_TickValueProbe.mq5, a ficha do XAUUSD deste broker
// declara tick_value=0.10 e tick_value_profit=0.10 para um ouro cujo
// contrato de 100 oz vale 1.00 USD por ponto -
// OrderCalcProfit(1.0, 4000.00 -> 4000.01) = 1.00. A formula antiga
// devolvia 0.10 e o teto de MaxRiskPerTradeUsd=8.00 comprava 78.00
// de risco real. Nos cinco pares de Forex medidos a mesma formula
// esta correta (fator 0.99 a 1.02), por isso a troca de fonte precisa
// ser por MEDICAO e nao por simbolo.
//------------------------------------------------------------------
#define XAI_VPP_CACHE_SLOTS 32

double ValorPorPontoUSD(string symbol)
{
   static string cacheSimbolo[XAI_VPP_CACHE_SLOTS];
   static double cacheValor[XAI_VPP_CACHE_SLOTS];
   static int    cacheUsados = 0;

   for(int i = 0; i < cacheUsados; i++)
      if(cacheSimbolo[i] == symbol && cacheValor[i] > 0.0)
         return(cacheValor[i]);

   double point = SymbolInfoDouble(symbol, SYMBOL_POINT);
   if(point <= 0.0)
      return(0.0);

   double valor = 0.0;

   // 1) Fonte autoritativa: o motor de lucro do terminal.
   double preco = SymbolInfoDouble(symbol, SYMBOL_BID);
   if(preco <= 0.0)
      preco = SymbolInfoDouble(symbol, SYMBOL_ASK);

   double volMin = SymbolInfoDouble(symbol, SYMBOL_VOLUME_MIN);
   double volMax = SymbolInfoDouble(symbol, SYMBOL_VOLUME_MAX);
   double vol    = 1.0;
   if(volMin > 0.0 && vol < volMin)
      vol = volMin;
   if(volMax > 0.0 && vol > volMax)
      vol = volMax;

   if(preco > 0.0 && vol > 0.0)
   {
      double lucro = 0.0;
      if(OrderCalcProfit(ORDER_TYPE_BUY, symbol, vol, preco, preco + point, lucro) && lucro != 0.0)
         valor = MathAbs(lucro) / vol;
   }

   // 2) Fallback: formula antiga, que e correta em Forex e errada no ouro.
   if(valor <= 0.0)
   {
      double tickVal  = SymbolInfoDouble(symbol, SYMBOL_TRADE_TICK_VALUE);
      double tickSize = SymbolInfoDouble(symbol, SYMBOL_TRADE_TICK_SIZE);
      if(tickVal > 0.0 && tickSize > 0.0)
         valor = (tickVal / tickSize) * point;
   }

   if(valor <= 0.0)
      return(0.0);

   if(cacheUsados < XAI_VPP_CACHE_SLOTS)
   {
      cacheSimbolo[cacheUsados] = symbol;
      cacheValor[cacheUsados]   = valor;
      cacheUsados++;
   }

   return(valor);
}
```

### Substituições

| Arquivo | Linhas | Antes | Depois |
|---|---|---|---|
| `Core\Config.mqh` | 1128-1136 | `if(tickVal > 0.0 && tickSize > 0.0) { double valorPorPonto = (tickVal/tickSize)*point; ... return(risco_usd/(valorPorPonto*volume)); }` | `double vpp = ValorPorPontoUSD(symbol); if(vpp > 0.0) return(risco_usd/(vpp*volume));` |
| `Core\Config.mqh` | 1188-1196 | `if(point <= 0.0 \|\| tickVal <= 0.0 \|\| tickSize <= 0.0) return(0.0); double valorPorPonto = (tickVal/tickSize)*point; ...` | `double vpp = ValorPorPontoUSD(symbol); if(vpp <= 0.0) return(0.0); return(pontos * vpp * volume);` |

O fallback por `contract_size` (`:1138-1143`) **fica como está**, como terceira via.

### Testes de aceitação — falsificáveis

A sonda `XAI_TickValueProbe.mq5` já está no repositório e é o teste: rodar antes e depois.

| # | Símbolo | Antes (medido) | Depois (exigido) | Tolerância |
|---|---|---:|---:|---|
| T1 | XAUUSD | 0,10000000 | **1,00000000** | ±2% |
| T2 | EURUSD | 1,00000000 | 1,00000000 | ±2% |
| T3 | USDJPY | 0,62649183 | ~0,63 | ±2% |
| T4 | USDCHF | 1,20164866 | ~1,20 | ±2% |
| T5 | USDBRL | 1,77850499 | ~1,78 | ±2% |
| T6 | USDCLP | 0,01014271 | ~0,01 | ±2% |

**Prova negativa obrigatória:** T1 tem de **reprovar no código antigo** (devolve 0,10 contra 1,00 exigido). Um teste que passa nas duas versões não prova nada.

Teste de equivalência final, o que fecha o defeito na prática:

```
RiscoEmDinheiroDaOrdem(XAUUSD, 0.26, 300)  ANTES = 7.80
                                           DEPOIS = 78.00
|trade_order_calc_profit(XAUUSD, buy, 0.26, 4000 -> 3997)| = 78.00
```

Os dois números têm de ser **iguais**. Enquanto não forem, o EA continua a declarar 10x menos do que arrisca.

---

## Item 2 — `MinAIConfidence = 40.0`

| Arquivo | Linha | Antes | Depois |
|---|---|---|---|
| `Core\Config.mqh` | 636 | `input double MinAIConfidence    = 60.0;` | `input double MinAIConfidence    = 40.0;` |

Justificação (detalhe em `DECISAO_PISO_CONFIANCA_20261111_2149.md`): 40,0 é o `AIUnavailableConfidenceCap` (`Config.mqh:672`) — o valor usado **com a IA fora do ar**. Nesse piso a regra passa a significar *"só opera quando a IA entrega algo melhor do que não ter IA"*.

Medido em dois snapshots (21:13 e 21:49): aprova 8/16 e 9/16 símbolos. XAUUSD, o único símbolo da janela, tem folga de +4,2 e +8,3 pontos.

**Não descer para 34,1 ou abaixo:** aprova 16/16 e o portão deixa de existir.

---

## Item 3 — A interação que ninguém pediu para olhar, e que muda a conta

Os dois itens **não são independentes**. Corrigir o 10x encolhe a posição em 13x.

Com `StopLossPoints = 300` e `MaxRiskPerTradeUsd = 8.00`:

| | Hoje (defeito) | Depois do fix |
|---|---:|---:|
| Valor do ponto (XAUUSD) | 0,10 | **1,00** |
| Lote calculado | `8.00 / (0.10 × 300)` = **0,26** | `8.00 / (1.00 × 300)` = **0,0267** → passo 0,01 |
| Lote efetivo | 0,26 | **0,02** |
| Risco real | **78,00 USD** (0,62% do saldo) | **6,00 USD** (0,047% do saldo) |

O lote cai de 0,26 para **0,02**. Um alvo de 300 pontos passa a render **6,00 USD** em vez de 78,00.

**Consequência para a meta diária:** com meta efetiva de 40,00 USD (`DailyProfitTargetMaxUsd`), seriam precisos ~7 alvos cheios por dia só para bater a meta. Com 0,02 lotes isso deixa de ser realista.

### Decisão que o DONO precisa tomar junto com o fix

O fix do 10x é obrigatório — está a arriscar 78,00 declarando 8,00. Mas há duas formas de o aplicar:

- **(i) Honesta e conservadora:** `MaxRiskPerTradeUsd` fica em 8,00 → risco real 6,00/trade. O sistema fica 13x menor do que operou no Forward 2. A escada da meta diária tem de descer para acompanhar, ou será inalcançável.
- **(ii) Honesta e com o mesmo tamanho:** `MaxRiskPerTradeUsd` sobe para **80,00** → lote volta a ~0,26 e o risco real fica **78,00 = 0,62% do saldo**, que é exatamente o que o Forward 2 já praticou e o DONO já declarou como risco normal e aceitável.

As duas corrigem o defeito. A diferença é o tamanho da posição, não a honestidade do número. **(ii)** preserva o comportamento medido; **(i)** reduz o risco para 0,047%/trade, que é abaixo de qualquer noção prática e provavelmente não gera amostra.

**Recomendação:** (ii) — `MaxRiskPerTradeUsd = 80.0` junto com o fix. Mantém o risco que já foi medido e aceite (0,62%), e deixa o número declarado igual ao número real, que era o objetivo do P0.

---

## Ordem de aplicação sugerida

1. `Core\Config.mqh`: helper `ValorPorPontoUSD()` + as duas substituições (Item 1).
2. `Core\Config.mqh:636`: `MinAIConfidence = 40.0` (Item 2).
3. `Core\Config.mqh:1524`: `MaxRiskPerTradeUsd` conforme a decisão do Item 3.
4. Recompilar → **0 errors / 0 warnings**.
5. Rodar `Scripts\XAI_TickValueProbe.ex5` em `XAUUSD,H1` → T1 tem de dar 1,00000000.
6. Conferir `RiscoEmDinheiroDaOrdem` contra `trade_order_calc_profit` (78,00 = 78,00).
7. Reanexar o EA com a lista completa de inputs, sem usar "Redefinir".

---

## Declaração de integridade desta ronda

- `Core\Config.mqh` **não** foi alterado: linha 636 continua `MinAIConfidence = 60.0`, linha 1524 continua `MaxRiskPerTradeUsd = 8.0`.
- O EA **não** foi recompilado: `XAU_AI_PRO.ex5` com data de 11/11/2026 20:55:42.
- Foi criada e compilada **uma sonda de diagnóstico** — `Scripts\XAI_TickValueProbe.mq5` (+.ex5), 0 errors / 0 warnings. É somente leitura: não envia, altera nem cancela ordens, e não toca no EA. É o mesmo padrão das sondas `XAI_EmaProbe.mq5` e `XAI_WebRequestCheck.mq5` já versionadas.
- Gráfico temporário aberto só para correr a sonda e **fechado em seguida** (`chart_close` ok). Workspace de gráficos está vazio como estava.
- Nenhuma ordem enviada, modificada ou cancelada.
- Nenhum `.chr`, `.tpl` ou `DECLARADO.json` tocado.
- Nada commitado, nada empurrado.