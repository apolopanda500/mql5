# ALERTA_FROTA — estado medido do conjunto EA + conta

**Medido:** 07/12/2026 12:24–13:10 (hora local do terminal) · **Agente:** DELTA
**Conta:** 391773676 · XMGlobal-MT5 14 · hedging · **saldo 8.24 / equity 10.85 USD**
**Regra deste relatório:** cada linha tem uma fonte. Onde não há prova, escreve-se *por medir*.

---

## 1. O que está no ar agora

| Item | Valor | Fonte |
|---|---|---|
| Gráficos | **1** (BTCUSD,H1, chart_id 119226910578697) | `list_open_charts` |
| EA | XAU_AI_PRO, `#property version 1.473`, `EA_VERSION_STRING 1.2.273`, magic 2026001 | `[PERM]`/identidade D-186 |
| Build | MetaEditor e MetaTrader 6380 x64 | `get_workspace_info` |
| Posições / ordens | **0 / 0** | `get_trading_open_positions` 12:41 e 13:04 |
| Pipeline | a correr (ciclos de 60 s, `[SCANNER] RESUMO`) | journal 12:31:09 |
| Feed BTCUSD | vivo, mas esparso (update_time 17:30:58 do servidor = 12:30:58) | `get_marketwatch_symbols` |
| Ficheiros de guarda | **0** `gate_*.bin` | `Common\Files\XAU_AI_PRO` |
| Kill switch | **LIVRE**, ficheiro-sinal ausente | Q-221 (armado 12:26:13 → rearmado 12:28:20) |

## 2. O funil, medido — é aqui que o EA está parado

| Contador | Valor | Leitura |
|---|---|---|
| `[SCANNER] RESUMO` 12:20:44 | `visitas=3679 \| sinais=0 \| trades=0 \| bloqueios=3679 \| NoSignal=3679` | **zero sinais em 3679 visitas** |
| `[AI] AUTORIDADE RECUSADA` 12:19:43 | `ai=-1 \| score=40.80 \| piso=70.00 \| mtf=CONTRA \| decisao=SEM SINAL` | a IA não manda porque o score 40.8 está 29 pontos abaixo do piso 70 |
| `[FUNIL]` | `AllowTrade=0 \| (sem bloqueio AllowTrade)` | o bloqueio não é de permissão; é de sinal |

**Conclusão medida: o EA não negoceia porque nenhum dos dois motores produz sinal, não porque um portão esteja fechado.** F2.1/F2.2/F2.4/F2.7 estão a montante disso — guardam uma máquina que não arranca.

## 3. Porque nenhum motor produz sinal

**Motor técnico** (`Core/SignalCore.mqh`, regra única):

```
BUY  = fast[1] > slow[1]  E  rsi[1] < 45.0  E  rsi[1] > rsi[2]   (tendência alta + pullback a subir)
SELL = fast[1] < slow[1]  E  rsi[1] > 55.0  E  rsi[1] < rsi[2]   (tendência baixa + pullback a descer)
+ confirmação M15 nos dois casos (v1.2.244 / P1.3675)
```

No BTCUSD de hoje a tendência é **de baixa** (`EMA50=64985.21 < EMA200=68660.28`). Numa tendência de baixa o BUY é impossível por construção, e o SELL exige RSI>55 — um repique fundo. Com RSI entre 45 e 55 não há sinal nenhum: é uma zona morta estrutural, não uma avaria. O `[SIGNAL] NEUTRO` das 12:19 mostra exactamente isso (RSI 41.55 a descer).

**Motor de IA** (`AI/AIEngine.mqh`): devolve decisão só acima de `AIAuthorityMinScore=70`. O modelo entrega 40–43 % de confiança e score ~40.8. Abaixo do piso, a decisão **desce ao técnico** (v1.2.271/272), que está neutro. Resultado: 100 % de `NoSignal`.

**Prova de que o caminho de execução está vivo:** no run de Strategy Tester de outro agente (12:51:38) o EA chegou a `[INTEL LOT] BTCUSD | fator=0.75 | lote=0.016` — ou seja, quando o sinal nasce, o lote é calculado. O que falta não é execução, é sinal.

## 4. Quatro decisões que só o DONO pode tomar

1. **Piso da IA.** `AIAuthorityMinScore=70` contra um modelo que entrega ~40.8. Duas opções: (a) descer o piso para a banda real do modelo (40) e deixar a IA decidir; (b) manter 70 e a IA nunca decide. **Enquanto for 70, o motor de IA é decorativo.**
2. **Regra técnica.** O SELL exige RSI>55 numa tendência de baixa; o BUY exige RSI<45 numa tendência de alta. É uma regra de pullback fundo. Ou se aceita (o EA entra poucas vezes por mês), ou se alarga a zona (ex. RSI<50 / >50) — e isso é estratégia, não correcção.
3. **Risco por operação.** 4.00 USD sobre saldo 8.24 = 48.5 % do capital por operação (P1.3753). Enquanto o EA não abre, o número não mata; quando abrir, mata.
4. **Slippage.** `Slippage=5` pontos contra um spread medido de **4000 pontos** (P1.3749). A primeira entrada real pode ser recusada por desvio, não por estratégia.

## 5. Riscos que continuam abertos (nenhum deles é o motivo de não operar)

| Frente | Estado |
|---|---|
| F2.5 spread/slippage | **aberto com número** — slippage 800× abaixo do spread |
| F2.10 lacuna (P1.3752) | a hash declarada não cobre 3 parâmetros que decidem (`MicroAccountRiskCapUsd`, `MinSecondsBetweenTradesPerSymbol`, `LatchTF`) |
| F2.2(ii) | recusa acima do tecto **por medir** — exige uma entrada, e não há entradas |
| F2.4 recusa real | **por medir** — exige uma perda, e não há perdas |
| Strategy Tester | **ocupado** por outro trabalho desde 12:51:38; as duas tentativas de run do DELTA (12:52 e 13:05) não arrancaram |

## 6. Meta diária incoerente com a conta (medido, cosmético)

`[RESUMO]` publica `dia fechado: -0.71 de 100.00 USD (-1% da meta diaria)`. A meta de 100 USD é **12×** o saldo de 8.24. Não é limite de perda (esse é 4.00), é meta de lucro; mas lida de fora parece um alvo impossível. Fica registado, não é defeito de código.

---

**Nada foi alterado neste relatório.** Nenhuma ordem, input, limite ou permissão. Nenhum commit/push.
