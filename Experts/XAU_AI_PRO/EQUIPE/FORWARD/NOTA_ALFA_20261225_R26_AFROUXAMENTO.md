# NOTA ALFA / DELTA — 25/12/2026 — R26 — AFROUXAMENTO DECLARADO PELO DONO

**Natureza deste acto:** não é uma correção de defeito. É uma **decisão do dono**
("afrouxar", 25/12 14:30) que retira duas guardas de entrada. Fica registada com
os números que a decisão atravessa, porque a próxima medição tem de saber que a
amostra a partir das 14:30:58 já corre sem elas.

## 1. O que foi desligado (2 inputs × 3 gráficos)

| Input | Antes | Depois | O que deixa de travar |
|---|---|---|---|
| `BlockClassModelAI` | `true` | **`false`** | R20/v1.2.351: a IA por modelo de classe volta a ter autoridade |
| `EnableEdgeGate` | `true` | **`false`** | R18/R19: a entrada deixa de ser filtrada por expectância medida |

Aplicado pelo caminho declarado no `HANDOFF`: `profile_add` de um temporário
(`XAI_R26_TMP`) para sair do perfil alvo → patch literal dos `.chr` (UTF-16LE,
1 ocorrência por chave, contada antes e depois) → `profile_apply` do perfil
`XAI_FWD_20261213_PRESNAP` → `profile_delete` do temporário. Backup dos três
`.chr` em `Files\Backup\XAI_R26_20261225\`.

## 2. O que a decisão atravessa (medido às 13:27, antes do afrouxamento)

```
[EDGE GATE] estado | BTCUSD | T=35 W=6  | PF=0.63 | EP=-0.29 USD | net=-10.07 | veredicto=BLOQUEADO
[EDGE GATE] estado | ETHUSD | T=85 W=28 | PF=0.19 | EP=-0.81 USD | net=-68.92 | veredicto=BLOQUEADO
[EDGE GATE] estado | GOLD   | T=0  W=0  | PF=0.00 | amostra 0 < 30 | veredicto=PERMITIDO (observacao)
[EDGE] conta | T=120 W=34 WR=28.3% | PF=0.30 | EP=-0.66 USD | net=-78.99 | DDcum
```

Leitura honesta: os dois símbolos autorizados têm **edge medido negativo** e o
fator de lucro da conta nas 120 operações fechadas é **0.30**. Com o portão
desligado o EA volta a poder entrar nesses símbolos, e o desfecho esperado dessa
amostra, se o comportamento se mantiver, é **perder** à mesma taxa. Isto não é
uma previsão: é a estatística do que já aconteceu.

A conta é **demo** (`1302510369`, type=demo), o que limita o dano a amostra.

## 3. O que continua a travar (não foi tocado)

`RiskPercent 0.5` · `RiskPerTradeUsd 0.5/1.5` · `MaxRiskPerTradeUsd 3.0/1.5` ·
`MaxDailyLossUsd 5.0` · `MaxDailyLossPercent 15/60` · `MaxDrawdownPercent 30/6` ·
`MaxTradesPerDay 200/100` · `StopLossPoints` 8000/3500/300 · `TakeProfitPoints`
12000/5200/600 · `RewardRatio` · `MinRewardRatio` · `MaxSpreadPct 0.6` ·
`MinAIConfidence 35` · `AIAuthorityMinScore 45/75` · `MinMarketScore 60/65` ·
`BlockZeroAIScore` · `EnableCostGate` + `EnableCostEVGate` · `RequireStopLoss` ·
`EnableStoplessEntry` · `TradeSymbolAllowlist=BTCUSD,ETHUSD` · `MinSecondsBetween
TradesPerSymbol` · `MaxOpenPositions` · `EnableExposureCap`.

O **código** das duas guardas continua intacto: cada uma volta com um único input
(`BlockClassModelAI=true`, `EnableEdgeGate=true`). Não houve remoção de lógica.

## 4. Efeito medido depois do reload

```
14:30:58.313 [START] XAU_AI_PRO v1.2.356 | simbolo=BTCUSD | saldo=12429.03
14:30:58.313 [EDGE GATE] desligado | EnableEdgeGate=false | nenhuma entrada e filtrada por expectancia
14:30:58.776 [EDGE GATE] desligado | ... GOLD
14:30:58.776 [EDGE GATE] desligado | ... ETHUSD
14:31:29.425 [RESUMO] master=SIM | ... | IA(GOLD)=BUY 37.8% (ha 0s) | escada=ON | ...
```

Dois factos verificados:

1. `[EDGE GATE] desligado` nos três gráficos;
2. o `[RESUMO]` deixou de carregar `SEM MANDATO: modelo por classe ...` — coerente
   com o R24: essa marca existia precisamente porque a IA não tinha mandato.

Estado no fecho desta nota: equity **12 429,03 USD**, 0 posições, 0 ordens,
`entradas_hoje(conta)=0`.

## 5. Reversão (um comando, sem recompilar)

Patchar de volta os três `.chr` com `BlockClassModelAI=true` e
`EnableEdgeGate=true` e recarregar o perfil — os `.chr` originais estão em
`Files\Backup\XAI_R26_20261225\`.

## 6. O que continua aberto e não é afrouxável por mim

O modo de falha real não é o portão: é não existir **modelo por ativo com edge
positivo**. Enquanto o gateway publicar `MULTI_CRYPTO`/`MULTI_METALS` com
`reason = modelo do ativo reprovado` (edge -0.1965 BTCUSD/ETHUSD, -0.0287 GOLD),
a opinião da IA sobre o símbolo continua a ser a da classe. Desligar a guarda não
cria edge; só permite que a ausência dele seja paga em dinheiro.

## 7. Resultado medido 75 min depois (14:30:58 -> 15:45): ZERO operações

O afrouxamento não abriu nada, e a razão é medida, não suposta:

```
0 posições | 0 ordens | 0 posições fechadas na janela | equity 12429.03 (igual ao saldo)
```

Funil na mesma janela (4 janelas de relatório, instância ETHUSD):

```
[SCANNER] RESUMO | visitas_simbolo=598 | sinais=0 | trades=0 | sem_trade=598 | NoSignal=598 | ADX_leituras(sem/ok)=0/1665
[SCANNER] RESUMO | visitas_simbolo=639 | sinais=0 | trades=0 | sem_trade=639 | NoSignal=639 | ADX_leituras(sem/ok)=0/1778
[SCANNER] RESUMO | visitas_simbolo=594 | sinais=0 | trades=0 | sem_trade=594 | NoSignal=594 | ADX_leituras(sem/ok)=0/1783
[SCANNER] RESUMO | visitas_simbolo=636 | sinais=0 | trades=0 | sem_trade=636 | NoSignal=636 | ADX_leituras(sem/ok)=0/1910
[FUNIL] bloqueios_AllowTrade=0 | (nenhum bloqueio por AllowTrade)
```

Leitura: **2 467 visitas a símbolo, 0 sinais**. O pipeline nunca chega à IA
nem ao portão de edge, portanto desligar `BlockClassModelAI` e `EnableEdgeGate`
não alterou o desfecho — não havia decisão para eles julgarem.

A restrição em vigor é o **gerador de sinal técnico**, na regra do RSI:

```
14:56:47 ETHUSD | tendencia=ALTA | EMA50=1579.86 EMA200=1558.90 | RSI[1]=37.95 RSI[2]=38.74
         pede: BUY  RSI<50 e a subir (pullback) ... SELL RSI>50 e a descer
14:56:52 BTCUSD | tendencia=ALTA | EMA50=49623.66 EMA200=48727.74 | RSI[1]=40.58 RSI[2]=42.62
```

Nos dois símbolos o RSI está abaixo de 50 **e a descer** (37.95 depois de 38.74;
40.58 depois de 42.62). A regra só aceita BUY com RSI<50 **a subir** e SELL com
RSI>50 **a descer** — o estado medido não é nenhum dos dois. NEUTRO é o desfecho
correcto do gerador, não uma guarda a mais.

## 8. Portanto, o próximo passo NÃO é afrouxar mais

Desligar a regra do RSI seria mudar a estratégia, não retirar uma guarda de
risco — e nenhuma medição sustenta isso. As opções honestas, em ordem:

1. **Esperar o set-up**: a regra é barata e voltará a dar sinal quando o RSI
   virar no lado certo. Custo zero, amostra lenta.
2. **Medir quantas vezes o gerador deu sinal nos últimos 30 dias** (por símbolo e
   por hora) antes de discutir qualquer mudança de regra. Sem esse número,
   "afrouxar o RSI" é opinião.
3. **Reabrir a discussão do edge** quando existir modelo por ativo com edge
   positivo: é o único caminho que muda o sinal de EP.

O dono decide; o agente não afrouxa a regra de entrada sem ordem explícita para
essa peça concreta.
