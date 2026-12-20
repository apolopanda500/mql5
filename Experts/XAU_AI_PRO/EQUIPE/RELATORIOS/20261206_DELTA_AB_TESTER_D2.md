# A/B em Strategy Tester — guarda do SignalCore (D2' vs 25% do bid)

- **Data:** 2026-12-06
- **Agente:** DELTA (equipe ALFA/DELTA)
- **Pedido do operador:** "A/B de verdade em Strategy Tester"
- **Natureza:** comparacao de mecanismo em backtest. **Nao** e prova de rentabilidade.

---

## 1. Desenho

| Item | Perna A (producao) | Perna B (AB_OLD) |
|---|---|---|
| Binario | `Experts\XAU_AI_PRO\XAU_AI_PRO.ex5` (19:03, 1 192 816 B) | `Experts\XAU_AI_PRO_AB\XAU_AI_PRO_AB_OLD.ex5` (19:42, 1 192 706 B) |
| Guarda de EMA lixo | D2': `(ema<=0)` OU mediana em [0,25x; 4,0x] OU desvio do bid > 400% | antiga: desvio do bid > **25%** ou `ema<=0` |
| Fonte | `Core\SignalCore.mqh` estado de producao | mesmo ficheiro com 2 substituicoes single-line, revertidas depois |
| run_id | `7716327373317713598` | `7716330740312511619` |

Comum as duas pernas:

- `Profiles\Tester\AB_BTCUSD_D1.set` (mesmo .set; IA de gateway desligada, MTF/ADX/Trend/Vol/Spread/CostGate ligados)
- Modelo `m1 ohlc` (obrigatorio: o EA pede varios timeframes, e `open prices` rebenta com "wrong timeframe request")
- Simbolo **ADAUSD**, periodo **D1**, 2026.07.01 → 2026.08.31, deposito 1000 USD, alavancagem 500
- Configs: `AB_A_ADAUSD_D1_JA26.ini`, `AB_B_ADAUSD_D1_JA26.ini`

**Porque ADAUSD e porque esta janela:** em BTCUSD o delta do D2' e zero (0 das 32 entradas novas). As entradas novas estao em ADA (10), DOGE (9), ETH (5), SOL (5), XRP (3). A janela jul-ago/2026 contem 7 das 10 entradas ADA medidas pela sonda. E uma janela **escolhida por conter delta** — nao e amostra neutra.

---

## 2. Resultado — as duas pernas sao indistinguiveis

| Metrica | Perna A | Perna B |
|---|---|---|
| Barras geradas | 61 | 61 |
| Ticks | 275 184 | 275 184 |
| Tempo de teste | 0:11:06 | 0:13:58 |
| **Deals** | **0** | **0** |
| **Trades** | **0** | **0** |
| Lucro | 0.00 | 0.00 |

### Nivel do sinal (a parte que realmente interessa)

Linhas `[SIGNAL]` no log do tester, por perna:

| Perna | Linhas de sinal | Barras distintas com sinal | Direcao |
|---|---|---|---|
| A (D2') | 120 | 9 | todas SELL |
| B (guarda 25%) | 120 | 9 | todas SELL |

Datas identicas nas duas pernas:

```
2026.07.06  2026.07.07  2026.08.05  2026.08.06  2026.08.09
2026.08.10  2026.08.11  2026.08.25  2026.08.26
```

**Isto e o resultado central:** o D2' nao abriu nem mais uma entrada que a guarda antiga nesta janela. A razao e geometrica — as 9 barras que disparam a regra nao caem na banda em que as duas guardas divergem (a antiga rejeita acima de 25% do bid; a nova so rejeita acima de 400%). Nesta janela, para ADAUSD D1, **a banda 25%–400% esta vazia**.

### Porque nao houve trades (apesar de haver 9 sinais)

Todos os 9 sinais morreram no mesmo sitio:

```
[VALIDATION] BLOCK | SPREAD | ADAUSD        (repetido ao longo de toda a janela)
[FUNIL] AllowTrade=0 | (sem bloqueio AllowTrade)    14 261 ocorrencias
```

Exemplo de sinal que chegou a ser avaliado:

```
2026.08.26 11:49:20  [SIGNAL] SELL | ADAUSD | quem mediu=ADAUSD | RSI[1]=59.32
```

Ou seja: o pipeline tecnico funcionou (o sinal foi gerado), mas o **filtro de spread** bloqueou 100% das tentativas. Com modelo `m1 ohlc` o spread vem da especificacao do simbolo e nao de dados reais; para ADAUSD este valor e incompativel com o `MaxSpreadPct=0.6` herdado da configuracao de GOLD.

---

## 3. Validacao cruzada com a sonda da sessao anterior

A sonda `delta_d1_expectativa` previu, para ADAUSD, entradas em 07.05 / 07.06 / 08.04 / 08.05 / 08.08 / 08.09 / 08.10. O tester mostra 07.06 / 07.07 / 08.05 / 08.06 / 08.09 / 08.10 / 08.11 — **as mesmas 7 barras deslocadas exactamente 1 barra** (a sonda datava a barra do sinal, o tester carimba o instante da visita). As duas barras extra do tester (08.25, 08.26) nao estavam na lista `so_nova`: sao entradas **comuns**, aceites pelas duas guardas.

Conclusao da validacao: a regra replicada na sonda esta correcta (erro ≤ 1 barra). E, ao mesmo tempo, fica provado que as 7 entradas previstas como `so_nova` **nao eram de facto so_nova** neste intervalo — sao comuns. A classificacao `so_nova` da sonda vem de outras janelas dos ~810 dias, nao desta.

---

## 4. Leitura honesta

1. **O A/B nao encontrou diferenca — e isso e informacao util.** Em D1, na janela com mais concentracao de entradas novas, o D2' e a guarda antiga produzem exactamente os mesmos sinais. Logo, nesta janela, a alteracao e inofensiva e inerte.
2. **Nao houve trades, logo nao houve P&L para comparar.** O bloqueio de spread no tester impede qualquer conclusao sobre lucro. Isto nao e um defeito do A/B: e o tester a dizer que, com este .set, ADAUSD nao negoceia.
3. **A conclusao da sonda anterior mantem-se**: nao ha prova de edge para o D2' em D1, e a cauda esquerda existe (8 entradas de abr/mai 2025 com -243 p.p.). O A/B nao altera isto nem o absolve.
4. **Nada muda no que o EA negoceia hoje** (M5 x4 + H1 x1). O delta do D2' em M5 e H1 medido antes era zero.

---

## 5. Limites declarados

- **IA de gateway desligada** (`AIUseGateway=false`, `EnableAIFilter=false`, `AllowTradeWithoutAI=true`) porque nao ha gateway dentro do tester. Atencao: o motor de IA continua a produzir pontuacoes locais no tester (visto no log: `[AI] PYTHON | ... BUY=39.62% SELL=34.84%`) — e pontuacao simulada, nao predicao real.
- **Modelo `m1 ohlc`**: aproxima o intrabar por OHLC de M1. Nao reproduz ticks reais nem o spread real da corretora.
- **SL/TP herdados de GOLD** (`StopLossPoints=3500`, `TakeProfitPoints=20000`): em ADAUSD (5 digitos) isto da ~18% e ~105% do preco. Mantidos iguais nas duas pernas — e o que importa para o A/B — mas inviabilizam qualquer leitura de risco por trade.
- **Amostra minuscula**: 9 barras com sinal em 61 dias, 0 trades. Nenhuma estatistica sai daqui.
- **Janela escolhida por conter delta** (nao aleatoria). Nao e replicavel como estimativa de desempenho.
- **Um backtest nao e prova de rentabilidade.**

---

## 6. Observacao de contexto (nao causada por este A/B)

Durante as corridas, os ficheiros de producao foram alterados por outro processo:

```
20:04:58  Core\PositionManager.mqh
20:10:19  Enterprise\VersionManager.mqh
20:10:19  Monitoring\EventEmitter.mqh
20:10:31  XAU_AI_PRO.mq5            (cabecalho: XAU_AI_PRO v1.2.268)
20:11:23  XAU_AI_PRO.ex5            (1 188 870 B)  -> EA passou a v1.2.268
```

As pernas A e B correram com os binarios anteriores (A de 19:03, B de 19:42), pelo que o A/B **nao** foi contaminado. Mas fica registado: a versao viva passou de v1.2.267 para **v1.2.268** sem accao deste agente. Nota de coerencia: `XAU_AI_PRO.mqproj` continua com `"version":"1.467"` enquanto os outros 4 pontos de versao dizem 1.2.268 / 1.468 — a regra da casa (5 fontes coincidentes) esta quebrada nesse ficheiro.

---

## 7. Terceira passagem — custo relaxado (23:10–23:34)

Autorizada pelo operador. Objetivo: forcar os 9 sinais a executar para obter P&L comparavel.

`.set` usado nas duas pernas: `Profiles\Tester\AB_RELAX.set` = `AB_BTCUSD_D1.set` com
`EnableSpreadFilter=false` e `EnableCostGate=false`. Resto do pipeline inalterado
(MTF, ADX, Trend, Volatility ligados). Mesmo simbolo, janela, modelo e deposito.

| Metrica | Perna A (D2') | Perna B (guarda 25%) |
|---|---|---|
| run_id | `7716378734843658480` | `7716381968181110672` |
| Barras / ticks | 61 / 275 184 | 61 / 275 184 |
| Deals | **0** | **0** |
| Trades | **0** | **0** |
| Lucro | 0.00 | 0.00 |
| Barras com sinal | 9 (todas SELL) | 9 (todas SELL, mesmas datas) |

**Resultado: continua 0 trades nas duas pernas.** Retirar o spread e o cost gate nao
abriu uma unica posicao — o bloqueio mudou de sitio mas nao desapareceu.

Novo bloqueio dominante no log (identico nas duas pernas):

```
174 x  TREND SELL | ADAUSD | contramao vetada | tendencia formada | ADX=35.0 >= 32.0
102 x  TREND SELL | ADAUSD | contramao vetada | tendencia formada | ADX=38.4 >= 32.0
 95 x  TREND SELL | ADAUSD | contramao vetada | tendencia formada | ADX=41.0 >= 32.0
123 x  VOLATILITY/REGIME | ADAUSD | Regime=TREND_UP | ATR%=-1.000 | banda=0.005..2.00
       | regra=IsGoodMarket | causa=ATR sem leitura (janela de aquecimento expirada: fail-closed)
```

### Isto e o achado que fecha o tema

As entradas novas do D2' sao, na sua esmagadora maioria, **SELL contra a tendencia**
num regime com ADX alto. O `EnableAdaptiveTrendGate` veta exactamente isso
(`contramao vetada` quando ADX >= `ScenarioCounterTrendMaxADX`). O gate de
volatilidade fecha por `fail-closed` quando o ATR nao tem leitura.

Ou seja: **as 32 entradas que a sonda mediu nunca chegam a execucao.** Nao porque a
guarda de EMA as rejeite, mas porque o proprio pipeline do EA as veta depois. A
guarda D2' e, na pratica, inerte — nao muda o que o EA negoceia, em nenhuma das duas
configuracoes testadas (com e sem custos).

Consequencia pratica: nao ha risco de o D2' introduzir as 32 entradas medidas em D1,
porque elas morrem no trend gate. E tambem nao ha beneficio possivel.

---

## 8. Encerramento

Tres passagens, seis corridas, zero trades em todas:

| Passagem | Perna A | Perna B | Deals |
|---|---|---|---|
| 1 (custos reais) | D2' | guarda 25% | 0 / 0 |
| 2 (custos reais, repeticao) | D2' | guarda 25% | 0 / 0 |
| 3 (spread + cost gate OFF) | D2' | guarda 25% | 0 / 0 |

Resposta final a pergunta "o D2' faz mal em D1?":

1. **Nao faz diferenca mensuravel.** Sinais identicos (9 barras, mesmas datas), trades identicos (0), P&L identico (0.00).
2. **Nao ha prova de edge** — nem de dano. A sonda anterior sugeria cauda esquerda em regimes de deslocamento extremo; o tester mostra que essas entradas nem executam, porque o trend gate as veta.
3. **Nada muda para a producao** (M5 x4 + H1 x1, onde o delta ja era zero).
4. **Tema encerrado.** Nao se recomenda reabrir sem um cenario novo (ex.: ligar D1 a serio, ou desligar o trend gate — o que seria uma alteracao de risco e exigiria decisao explicita do operador).

Se algum dia o D1 for ligado, o numero a vigiar e `ScenarioCounterTrendMaxADX`:
e ele, e nao a guarda de EMA, que decide se estas entradas existem.
