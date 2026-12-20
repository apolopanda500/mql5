# REGRA D-217 — REGIME DE MERCADO, BANDAS AUTOMATICAS E PORTA DE 90 %

- **Acto:** `D-217`
- **Autor:** DELTA (Agente 2)
- **Data:** 23/11/2026 08:2x (-03:00)
- **Estado:** regra escrita. **Codigo por implementar** (ver seccao 4) — o binario em vigor `v1.414`
  **nao** sabe detetar bandas de banca.
- **Complementa:** `D-216` (escala de crescimento). Onde houver conflito, **`D-217` manda**, porque e'
  posterior e' a palavra directa do DONO.

---

## 0. O que o DONO acrescentou

> "o limite diario em criptos bem longe, no caso nao ha' sem limites para operar criptos mercado 24/7
> ja outros ativos mais pra frente vamos ter que saber horarios certos, estrategias com noticias e os
> dias dos mercados abertos 24/5 etc.... a meta sempre vai ser alcancar o crescimento primeiro caso o
> usuario comecar banca baixar, O EA precisar saber tudo sempre banca baixar banca media e banca
> grande. novas estrategias sempre, exemplo banca baixar hoje a meta e' alcancar os 50 usd, sendo que
> vou comecar com 10 usd, ok vai ser dificil mas ter precisao e calma nas operacoes, alvos de 0.50$
> sem limites de operacao mas sempre com 90% de acertividade para nao quebrar, por isso operar sempre
> quando for certo bater no minimo 0.50$ centavos em cada operacao."

Traduzido em 6 regras:

| # | Regra do DONO | Como se cumpre |
|---|---|---|
| 1 | Cripto 24/7 sem limites de horario | desligar filtro de sessao e de horas no que e' cripto |
| 2 | 24/5 e noticias ficam para depois, mas o EA tem de saber | filtros de sessao/noticias **ligados** nos metais e no forex |
| 3 | O EA tem de saber sempre a **banca baixa / media / grande** | detecao automatica por equity (seccao 4) |
| 4 | Banca baixa -> a meta e' **chegar aos 50 USD** | banda A com R de 0,30 e alvo 0,50–1,00 |
| 5 | Sem limites de operacao, mas **calma e precisao** | sem tecto de trades nem de lucro diario; selectividade sobe para 90 % |
| 6 | Alvo **minimo 0,50 USD** em cada operacao | piso do TP; abaixo de 0,50 a operacao **nao existe** |

---

## 1. Regime de mercado (quem opera quando)

| Classe | Horario real | Inputs no EA | Notas |
|---|---|---|---|
| **Cripto** — BTCUSD, ETHUSD, SOLUSD | **24/7**, inclusive sabado e domingo | `EnableSessionFilter=false`, `EnableAvoidHoursGMT=false`, `AvoidHoursGMT=""`, `TradeStartHour=0`, `TradeEndHour=24`, **`EnableWeekendShutdown=false`** | e' o unico grupo sem horario. Nao ha' "limite diario" de horario; ha' apenas o stop de perda |
| **Metais** — GOLD (XAUUSD) | **24/5**, com 1 h de pausa diaria; fecha sexta ~17:00 NY, abre domingo ~18:00 NY | `EnableSessionFilter=true`, janela Londres+Nova Iorque, `EnableWeekendShutdown=true` | o `GOLD` e' CFD; o metal real negocia quase 23 h |
| **Forex** — pares | **24/5**, idem | idem + `AvoidHoursGMT` | domingo de noite e' raso; `SessionLotLate` fica a 1,0 para nao multiplicar lote (ver 6) |
| **Noticias** — NFP, CPI, FOMC | datas marcadas | `EnableNewsFilter=true`, `BlockHighImpactNewsMin=15`, **`EnableNewsTrading=false`** na banda A | "estrategia com noticias" fica para quando houver banca >= 50 USD |

Consequencia pratica: **o mesmo payload nao serve para cripto e para metais.** Em cripto o
`EnableWeekendShutdown` tem de estar **false**, senao o EA desliga-se ao sabado a meio da operacao — e
foi exactamente ao fim de semana que a conta real foi liquidada a 22/11.

---

## 2. "Sem limites de operacao" — o que se remove e o que NUNCA se remove

### 2.1 Remove-se (so' em cripto, banda A)

| Input | Antes | Agora | Porque |
|---|---|---|---|
| `MaxTradesPerDay` | 20 | **100** | na pratica sem limite diario |
| `EnableDailyProfitTarget` | true | **false** | sem tecto de lucro: o DONO quer operar enquanto for certo |
| `MaxOpenPositions` | 2 | **2** | mantem-se: "calma" = no maximo 2 ao mesmo tempo |
| `MinSecondsBetweenTradesPerSymbol` | 300 | **600** | 10 min de respiro no mesmo simbolo (ritmo, nao limite de operacoes) |

### 2.2 NUNCA se remove — nem com "sem limites"

| Guarda | Valor | Porque fica |
|---|---|---|
| `RequireStopLoss` | **true** | 22/11: 4 h de BTCUSD com `sl: 0.00` liquidaram a conta por stop out |
| `MaxDailyLossUsd` + `MaxDailyLossPercent` | **5,00 USD** e **20 %** | o proprio stop do DONO. Efectivo = `MIN(5,00 ; 20 % do equity)` |
| `EnableStreakBrake` | 3 perdas -> 240 min | e' a "calma" mecanizada |
| `EnableCostGate` | true (20 % do alvo / 40 % do risco) | impede operar onde o spread come o alvo (ver `D-216` 2.1) |
| `EnableRealAccountGuard` | true | as 3 regras de endurecimento continuam |

> **Nota dura:** "sem limites" nao pode significar "sem stop". O stop de 5,00 USD **e'** a unica coisa
> que separa "crescer aos poucos" de "repetir 22/11".

---

## 3. A porta de 90 % — como se escreve em inputs que existem

Nao existe no binario um input "probabilidade de acerto". O que existe sao **filtros**. A porta de
90 % monta-se com cinco deles, todos ao mesmo tempo:

| Input | Valor | O que filtra |
|---|---|---|
| `MinSimulationProbability` | **0,90** | probabilidade minima da simulacao do trade |
| `MinSimulationExpectancy` | **0,5** | esperanca minima simulada (em R) |
| `MinAIConfidence` | **85,0** | confianca minima da IA |
| `MinMarketScore` | **85,0** | score minimo de mercado |
| `MinMarketScoreNoAI` | **85,0** | idem quando nao ha' IA |
| `AIAuthorityMinScore` | **90,0** | acima de 90 a IA tem autoridade de sinal |
| `AIUnavailableConfidenceCap` | **0,0** | sem IA, confianca cai a zero -> nao entra |
| `AllowTradeWithoutAI` | **false** | sem IA nao ha' trade |
| `BlockZeroAIScore` | **true** | score 0 = nao entra |

**Efeito esperado e desejado:** o EA passa a operar **poucas vezes**. Se ele nao encontrar 90 %, nao
opera — e isso e' cumprir a regra, nao falhar a regra.

**Aviso honesto:** estes filtros sao a *condicao de entrada*, nao a *prova* de 90 % de acerto. A
acertividade real mede-se depois, com **>= 30 trades fechados** e Profit Factor >= 1,20 (mantido do
`D-209`). O forward em demo fechou 17W/1L = 94,4 % em 22 trades (`D-206`) — 22 trades nao provam nada.

---

## 4. Banca baixa / media / grande — o que o EA sabe hoje e o que falta

### 4.1 Estado real do binario (`v1.414`)

**Nao existe** nenhuma funcao de banda de banca. Procurei em todo o `Experts/XAU_AI_PRO` por
`Banda|Faixa|Band|Tier` + `Banca|Saldo|Equity`: **0 resultados**. O que existe e' o `LadderBalanceRefUsd`
(10000 USD) que faz a escada de lucro escalar **linearmente** com `saldo/referencia` — progressivo, nao
em bandas. Logo: **o "O EA precisa saber tudo sempre" ainda nao esta' no codigo.**

### 4.2 Especificacao para implementar (proximo acto de codigo)

```mql5
// Core/Config.mqh
enum EBandaBanca { BANDA_BAIXA, BANDA_MEDIA, BANDA_GRANDE, BANDA_LIVRE };

input double BandaBaixaAteUsd  = 50.0;   // acima disto e' banda media
input double BandaMediaAteUsd  = 100.0;  // acima disto e' banda grande
input double BandaGrandeAteUsd = 200.0;  // acima disto e' livre (DONO decide)

EBandaBanca BandaDaBanca(double equity)
  {
   if(equity <= 0.0)                 return(BANDA_BAIXA);
   if(equity <  BandaBaixaAteUsd)    return(BANDA_BAIXA);
   if(equity <  BandaMediaAteUsd)    return(BANDA_MEDIA);
   if(equity <  BandaGrandeAteUsd)   return(BANDA_GRANDE);
   return(BANDA_LIVRE);
  }

// risco em USD por banda; BANDA_LIVRE devolve o input do DONO
double RiscoDaBanda(EBandaBanca b)
  {
   switch(b)
     {
      case BANDA_BAIXA:  return(0.30);
      case BANDA_MEDIA:  return(0.60);
      case BANDA_GRANDE: return(1.50);
     }
   return(RiskPerTradeUsd);
  }
```

E em `Core/ExecutionEngine.mqh` o lote passa a sair do risco, nunca do input de lote:

```mql5
// lote = R / (SL_pontos x tick_value); arredonda para volume_step; recusa se > volume_max
double loteDoRisco = RiscoDaBanda(BandaDaBanca(AccountInfoDouble(ACCOUNT_EQUITY)))
                     / (slPontos * SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE));
```
e `DeclararRegimeDeRisco()` passa a imprimir `[RISCO EM VIGOR] banda=BAIXA | R=0.30 | alvo=0.60`.

### 4.3 Tabela que o codigo tem de reproduzir

| Banda | Equity | R | Alvo (2R) | GOLD lot (SL 300) | ETHUSD lot (SL 1500) |
|---|---|---|---|---|---|
| **BAIXA** | 0 – 49,99 | **0,30 USD** | **0,60** | 0,001 | 0,02 |
| **MEDIA** | 50 – 99,99 | **0,60 USD** | **1,20** | 0,002 | 0,04 |
| **GRANDE** | 100 – 199,99 | **1,50 USD** | **3,00** | 0,005 | 0,10 |
| **LIVRE** | >= 200 | input do DONO | 2R | 0,010 | 0,20 |

Enquanto isto nao estiver compilado, a banda aplica-se **a mao**, por reattach (e' o que o `D-216`
seccao 4 descreve).

---

## 5. A meta com 10 USD — a matematica sem optimismo

Cenario do DONO: comecar com **10 USD**, banda BAIXA, R 0,30 / alvo 0,60.

| Verificacao | Valor | Passa? |
|---|---|---|
| Risco do GOLD 0,001 com SL 300 pts | 0,30 USD = **3,0 %** do equity | OK (tecto 6 %) |
| Margem do GOLD 0,001 | 0,36 USD | OK |
| Custo do spread / alvo minimo de 0,50 | 0,056 / 0,50 = **11,2 %** | OK (< 20 %) |
| Stop diario efectivo `MIN(5,00 ; 20 % de 10)` | **2,00 USD** | 6,6 perdas antes do stop |
| Travão de sequencia | 3 perdas -> 4 h parado | nunca se chega ao stop diario |

Esperanca por trade a R:R 1:2, descontando o custo:

| Acertividade | Ganho medio / trade | Trades para 10 -> 50 USD (+40) |
|---|---|---|
| 90 % | **+0,51 USD** | **~78 trades** |
| 80 % | +0,42 USD | ~95 |
| 70 % | +0,33 USD | ~121 |
| 60 % | +0,24 USD | ~167 |
| 50 % | +0,15 USD | ~267 |
| **< 33 %** | **negativo** | **a conta derrete** |

A 2 trades bons por dia (que e' o que a porta de 90 % permite), sao **~40 sessoes**, ou **~6 semanas**
com cripto a 24/7. Nao e' 2 dias. Dizer o contrario seria mentir ao DONO.

---

## 6. Armadilha medida: tres multiplicadores de lote escondidos

O EA tem **tres** familias de inputs que multiplicam o lote **depois** do calculo do risco. Com uma
banca de 10 USD qualquer delas rebenta o R:

| Familia | Defaults | O que faz |
|---|---|---|
| `DynLotFactorMin/Base/Clear/Strong/Elite` | 0,25 / 1,0 / 2,0 / 3,0 / **4,0** | a 90 % de confianca multiplica o lote por **4** -> risco de 1,20 USD numa banca de 10 |
| `ScenarioLotStrong/Weak/Ranging/Volatile` | 1,0 / 0,9 / 0,75 / 0,6 | ajusta por cenario |
| `SessionLotAsia/London/NY/Late/Closed/ExoticOffHours` + `SessionLotFloor` | 0,85 / 1,0 / 1,0 / 0,7 / 0,5 / 0,75 / 0,35 | ajusta por sessao |
| `LearningPenaltyLotFactor` / `HardLotFactor` | 0,6 / 0,45 | corta lote por historico |
| `NewsTradeLotFactor` / `LowIntelLotFactor` / `PulseFastLotFactor` | 0,35 / 0,5 / 0,8 | corta lote por contexto |

**Regra:** na banda BAIXA e MEDIA **todos** estes ficam a **1,0**. O lote e' controlado **so'** pelo R.
Um "elite" de 90 % nao pode significar 4x de risco numa conta de 10 USD. A tabela completa de valores a
gravar esta' na seccao 7.

---

## 7. Payload da banda BAIXA (cripto), pronto a gravar

| Input | BTCUSD | ETHUSD | SOLUSD | Nota |
|---|---|---|---|---|
| `AutoTrade` | true | true | true | 24/7 |
| `EnableWeekendShutdown` | **false** | **false** | **false** | cripto nao fecha |
| `EnableSessionFilter` | **false** | **false** | **false** | 24/7 |
| `EnableAvoidHoursGMT` | **false** | **false** | **false** | — |
| `AvoidHoursGMT` | **(vazio)** | (vazio) | (vazio) | — |
| `AvoidHoursList` | **(vazio)** | (vazio) | (vazio) | — |
| `TradeStartHour` / `TradeEndHour` | 0 / 24 | 0 / 24 | 0 / 24 | — |
| `MaxTradesPerDay` | **100** | 100 | 100 | sem limite pratico |
| `MaxOpenPositions` | 2 | 2 | 2 | calma |
| `MinSecondsBetweenTradesPerSymbol` | **600** | 600 | 600 | ritmo |
| `EnableDailyProfitTarget` | **false** | false | false | sem tecto de lucro |
| `RiskPerTradeUsd` | **0,30** | 0,30 | 0,30 | = R da banda BAIXA |
| `RiskPerTradePercent` | **0,0** | 0,0 | 0,0 | R e' absoluto |
| `MaxRiskPerTradeUsd` | 0,35 | 0,35 | 0,35 | tolerancia |
| `StopLossPoints` | 3500 (=0,35) | 1500 (=0,30) | 700 (=0,35) | 1R |
| `TakeProfitPoints` | 7000 (=0,70) | 3000 (=0,60) | 1400 (=0,70) | 2R |
| `RewardRatio` / `MinRewardRatio` | **2,0 / 1,0** | 2,0 / 1,0 | 2,0 / 1,0 | era 0,65 / 0,55 |
| `MinTargetPoints` | **5000** (=0,50) | **2500** (=0,50) | **1000** (=0,50) | **piso de 0,50 USD do DONO** |
| `MaxTargetPoints` | **10000** (=1,00) | **5000** (=1,00) | **2000** (=1,00) | tecto da janela |
| `MinSimulationProbability` | **0,90** | 0,90 | 0,90 | porta de 90 % |
| `MinSimulationExpectancy` | **0,5** | 0,5 | 0,5 | idem |
| `MinAIConfidence` | **85,0** | 85,0 | 85,0 | idem |
| `MinMarketScore` / `MinMarketScoreNoAI` | **85,0 / 85,0** | idem | idem | idem |
| `AIAuthorityMinScore` | **90,0** | 90,0 | 90,0 | idem |
| `AIUnavailableConfidenceCap` | **0,0** | 0,0 | 0,0 | sem IA = nao entra |
| `AllowTradeWithoutAI` | **false** | false | false | idem |
| `DynLotFactor*` (5) | **1,0** | 1,0 | 1,0 | secao 6 |
| `ScenarioLot*` (4) | **1,0** | 1,0 | 1,0 | secao 6 |
| `SessionLot*` (7) | **1,0** | 1,0 | 1,0 | secao 6 |
| `LearningPenaltyLotFactor` / `HardLotFactor` | **1,0 / 1,0** | idem | idem | secao 6 |
| `NewsTradeLotFactor` / `LowIntelLotFactor` / `PulseFastLotFactor` | **1,0** | 1,0 | 1,0 | secao 6 |
| `MaxDailyLossUsd` / `MaxDailyLossPercent` | **5,0 / 20,0** | idem | idem | stop do DONO |
| `RequireStopLoss` | **true** | true | true | nunca sem SL |
| `LadderArmUsd/Lock/Trigger/Tp` | 0,30 / 0,10 / 0,20 / 0,60 | idem | idem | alinhado a 1R/2R |
| `AIGatewayUrl` / `AIGatewayToken` | `http://127.0.0.1:9027/api/ai/pre…` + token | idem | idem | a 9011 esta' morta |

GOLD: mesma tabela, com `StopLossPoints=300`, `TakeProfitPoints=600`, `MinTargetPoints=500`,
`MaxTargetPoints=1000`, e `EnableWeekendShutdown=true` / `EnableSessionFilter=true` (metal 24/5).

---

## 8. O que fica pendente (ordem de execucao)

| # | Pendencia | Tipo | Bloqueia |
|---|---|---|---|
| P1 | `BandaDaBanca()` + lote pelo R (seccao 4.2) | **codigo + compilar** | a automacao das bandas |
| P2 | Token da porta 9027 nos graficos | reattach | **toda a entrada** (IA em 401 hoje) |
| P3 | Gravar o payload da banda BAIXA | reattach | a estrategia nova |
| P4 | ATR (Q-001) — handle reciclado a descartar entradas | codigo | entrada valida |
| P5 | Confirmar stop de 5,00 USD = perda diaria (a) ou piso de lucro (b) | **palavra do DONO** (`Q-210`) | nada, mas calibra o resto |
| P6 | Estrategia de noticias (NFP/CPI/FOMC) | regra nova | so' faz sentido com banca >= 50 |
| P7 | Horarios 24/5 detalhados por classe + feriados | regra nova | so' faz sentido com metal/forex |

---

## 9. Uma linha

> Cripto 24/7 sem tecto de operacoes nem de lucro; metal e forex com sessao e 24/5; o EA tem de saber
> sempre em que banda de banca esta' (BAIXA < 50, MEDIA < 100, GRANDE < 200, LIVRE >= 200), calcular o
> lote pelo risco da banda e nao pelo input; alvo minimo **0,50 USD** em cada operacao e porta de
> entrada a **90 %**; SL sempre, stop diario 5,00 USD limitado a 20 % do saldo.
