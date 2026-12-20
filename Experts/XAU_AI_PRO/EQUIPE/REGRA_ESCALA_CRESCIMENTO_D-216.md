# REGRA D-216 — ESCALA DE CRESCIMENTO DA BANCA (ordem directa do DONO)

- **Acto:** `D-216`
- **Autor:** DELTA (Agente 2)
- **Data:** 23/11/2026 08:1x (-03:00)
- **Estado:** regra escrita e registada. **Aplicacao ao terminal: pendente de 1 palavra do DONO** (ver seccao 8).
- **Precede:** `D-209` (escala de risco anterior, 22/11 20:23). O `D-209` fica **substituido** por esta regra.

---

## 0. O que o DONO pediu, palavra por palavra

> "quero estrategia nova focar em crescer banca, abaixo de 50 usd banca. alvos de 0.50 a 1.00$ usd
> e lotes minimos 0.01 . crescer aos poucos a banca ate chegar nos 50 USD$. e aumentar estrategia
> para lote 0.02 e alvos 1.00 a 2.00 etc... sempre focar em crescer a banca quando for abaixo de
> 200USD a banca. acima de 200USD UMA banca podemos operar com menos riscos ou mais riscos ate la
> nao mudar estrategia do crescimento."

Traduzido para regra operacional:

| Banda | Banca | Lote | Alvo por trade | Objectivo |
|---|---|---|---|---|
| A | 0 – 49,99 USD | minimo (0,01 na linguagem do DONO) | 0,50 – 1,00 USD | **crescer** |
| B | 50 – 99,99 USD | 0,02 | 1,00 – 2,00 USD | **crescer** |
| C | 100 – 199,99 USD | acima de 0,02 | alvos maiores | **crescer** |
| D | >= 200 USD | livre | livre (menos ou mais risco) | decidir |

**Regra de ouro do DONO:** abaixo de 200 USD **nao se muda a estrategia de crescimento**. So se
cresce. Acima de 200 USD o DONO decide o regime.

**Stop pedido pelo DONO (repete o `D-209`):** o auto-stop so activa quando a perda passar de
**5,00 USD** e a banca baixar. O stop nunca desaparece.

---

## 1. Factos medidos no terminal (23/11/2026, 08:00–08:10)

### 1.1 Conta

| Item | Valor medido |
|---|---|
| Conta | **REAL** XM Global Limited, `XMGlobal-MT5 14`, login `391773676` |
| Moeda / modo | USD / hedging |
| Balance | **6,57 USD** |
| Credito | 3,30 USD |
| Equity / margem livre | **9,87 / 9,87 USD** |
| Margem em uso | 0,00 USD |
| Posicoes abertas / ordens | **0 / 0** |
| `read_only` / `mcp_trade_allowed` | false / **true** |
| Ligacao | synchronized, `last_authorized_at` 2026-11-23T10:52:05Z |

### 1.2 Custo real do spread e margem no lote executavel (medido, nao estimado)

`USD_por_ponto = tick_value x lote`. `Custo = pontos_de_spread x USD_por_ponto`.

| Simbolo | `volume_min` | tick_value | spread agora | Custo no lote min. | Margem no lote min. |
|---|---|---|---|---|---|
| **GOLD** (XAUUSD) | **0,001** | 1,00 /lote/ponto | 56 pts (0,56 USD) | **0,056 USD** | 0,36 USD (0,01 = **3,62**) |
| **ETHUSD** | **0,02** | 0,01 /lote/ponto | 300 pts (3,00 USD) | **0,060 USD** | 0,03 USD |
| BTCUSD | 0,01 | 0,01 /lote/ponto | 4000 pts (40,00 USD) | **0,400 USD** | 0,61 USD |
| SOLUSD | 0,05 | 0,10 /lote/ponto | 73 pts (0,73 USD) | **0,365 USD** | 0,04 USD |

### 1.3 Duas correccoes de facto (importantes)

1. **O lote minimo deste broker nao e 0,01.** Em GOLD e em todos os pares forex e **0,001**
   (`volume_step 0,001`). O `ACTO_D-212` assumiu 0,01 e concluiu — erradamente — que a conta nao
   conseguia operar. **Consegue**: GOLD 0,001 = 0,36 USD de margem, ETHUSD 0,02 = 0,03 USD.
2. **O GOLD 0,01 passou a custar 3,62 USD de margem** (era 36,05 USD a 22/11). A alavancagem da
   conta subiu para ~1:1000. Logo o "lote 0,01" do DONO **e' executavel hoje** — o problema nao e'
   margem, e' **custo de spread** (ver 2.1).

---

## 2. A regra: primeiro o risco (R), depois o lote

O erro do `D-209` foi escrever o **lote** e o **alvo** e deixar o **risco** sair por conta deles: com
SL de 300 pontos no lote 0,01 o risco era 3,00 USD para um alvo de 0,50 USD (R:R 0,17, equilibrio
em 85,7%). Esta regra inverte a ordem.

**1)** Fixa-se o risco por trade em USD — **R**. E' o unico numero que o DONO escolhe.
**2)** O **lote** sai do R: `lote = R / (pontos_de_SL x tick_value)`.
**3)** O **alvo** sai do lote: `alvo = 2R` (R:R fixo em 1:2, `RewardRatio = 2.0`).
**4)** O lote nunca desce abaixo do `volume_min` nem sobe se o lote minimo obrigar a risco > `R`.

### 2.1 Regra do custo (a que mata os alvos pequenos)

O spread e' custo pago em cada trade. Para o alvo ser real:

```
alvo_minimo (USD) = 5 x custo_de_spread(lote)
```

que e' exactamente o `MaxCostPctOfTarget = 20,0` que o EA ja' aplica (`EnableCostGate = true`).
Consequencia dura e medida:

| Alvo pretendido | GOLD 0,001 | GOLD 0,01 | ETHUSD 0,02 | BTCUSD 0,01 | SOLUSD 0,05 |
|---|---|---|---|---|---|
| 0,50 USD | **9 %** OK | 112 % BLOQUEIA | **12 %** OK | 80 % BLOQUEIA | 73 % BLOQUEIA |
| 1,00 USD | **6 %** OK | 56 % BLOQUEIA | **6 %** OK | 40 % BLOQUEIA | 37 % BLOQUEIA |
| 2,00 USD | **3 %** OK | 28 % BLOQUEIA | **3 %** OK | **20 %** OK | 18 % OK |

Leitura: **o alvo de 0,50–1,00 USD so' e' viavel, ao lote minimo, no GOLD 0,001 e no ETHUSD 0,02.**
No GOLD 0,01 o spread sozinho come 56 % de um alvo de 1,00 USD — abrir aí e' doar dinheiro ao broker.
Por isso o GOLD cresce **primeiro no alvo** (0,50 -> 1,00 -> 2,00 com lote 0,001) e **so' depois no
lote**. E o BTCUSD/SOLUSD ficam **fora da banda A e B** — o lote minimo deles (0,01 / 0,05) ja' custa
0,40 / 0,365 USD.

---

## 3. A escada (bandas por equity, nao por balance)

Usa-se **equity** (balance + credito + flutuante) porque e' o que o servidor usa para o stop out e o
que o EA ja' le nos guardas.

| Banda | Equity | **R (risco/trade)** | **Alvo (2R)** | Janela de alvo do DONO | Risco % do inicio da banda |
|---|---|---|---|---|---|
| **A** | 0 – 49,99 | **0,30 USD** | **0,60 USD** | 0,50 – 1,00 | 4,6 % (em 6,57) |
| **B** | 50 – 99,99 | **0,60 USD** | **1,20 USD** | 1,00 – 2,00 | 1,2 % |
| **C** | 100 – 199,99 | **1,50 USD** | **3,00 USD** | 2,00 – 4,00 | 1,5 % |
| **D** | >= 200 | livre | livre | DONO decide | — |

O risco em percentagem **desce** a cada banda (4,6 % -> 1,2 % -> 1,5 % -> livre) enquanto o valor
absoluto sobe. Isso e' o "crescer aos poucos" do DONO com o travão a apertar, nao a alargar.

### 3.1 Lote por banda e por simbolo (`lote = R / (SL_pts x tick_value)`)

| Banda | GOLD (SL 300 pts) | ETHUSD (SL 1500 pts) | BTCUSD | SOLUSD |
|---|---|---|---|---|
| A (R 0,30) | **0,001** (= min) | **0,02** (= min) | fora | fora |
| B (R 0,60) | **0,002** | **0,04** | fora | fora |
| C (R 1,50) | **0,005** | **0,10** | fora | fora |
| D (R 3,00) | **0,010** (o "0,01" do DONO) | **0,20** | 0,02 (alvo >= 4,00) | 0,10 |

Custo/alvo em todas as celulas activas: **9 % a 12 %** — dentro dos 20 % do `CostGate`.

### 3.2 Matematica da acertividade (honesta)

Com R:R fixo em 1:2 o ponto de equilibrio e' **33,3 %** de acertos:

| Acertividade | Resultado esperado por trade |
|---|---|
| 50 % | +0,50 R |
| 60 % | +0,80 R |
| 70 % | +1,10 R |
| 80 % | +1,40 R |
| 90 % | +1,70 R |

O DONO fala em 90 %. **Nao esta' provado**: o forward em demo fechou 17W/1L = 94,4 % em 22 trades
(`D-206`), que e' 1/4 da amostra minima. Regra de aceitacao mantida do `D-209`: **90 % so' conta com
>= 30 trades fechados em conta real e Profit Factor >= 1,20.** Abaixo disso, o numero e' ruido.

---

## 4. Parametros exactos para a banda A (a que se aplica hoje)

Equity 9,87 -> **banda A**. Valores a gravar nos graficos activos:

| Input | GOLD | ETHUSD | Porque |
|---|---|---|---|
| `AutoTrade` | true | true | activar |
| `BlockRealAccounts` | **false** | **false** | DONO autorizou conta real (`D-207`) |
| `EnableRealAccountGuard` | true | true | guarda continua a actuar nas outras 3 regras |
| `RiskPerTradeUsd` | **0,30** | **0,30** | = R da banda A |
| `RiskPerTradePercent` | **0,0** | **0,0** | desliga o percentual; R e' absoluto |
| `MaxRiskPerTradeUsd` | 0,35 | 0,35 | tolerancia +17 % |
| `MaxRiskPerTradePercentCap` | 6,0 | 6,0 | R = 4,6 % em 6,57 |
| `MaxTotalRiskPercent` | 10,0 | 10,0 | envelope |
| `StopLossPoints` | **300** (= 0,30 USD) | **1500** (= 0,30 USD) | 1R |
| `TakeProfitPoints` | **600** (= 0,60 USD) | **3000** (= 0,60 USD) | 2R |
| `RewardRatio` | **2,0** | **2,0** | TP = 2 x SL (era 0,65) |
| `MinRewardRatio` | **1,0** | **1,0** | nao aceita TP < 1R (era 0,55) |
| `MinTargetPoints` | **300** (= 0,30 USD) | **1500** | piso do TP dinamico |
| `MaxTargetPoints` | **1000** (= 1,00 USD) | **5000** (= 1,00 USD) | tecto do TP dinamico = topo da janela do DONO |
| `MaxDailyLossUsd` | **5,0** | **5,0** | regra do DONO (era 1,0) |
| `MaxDailyLossPercent` | 20,0 | 20,0 | trava: `OrcamentoDiarioPerda = MIN(5,0 ; 20 % do saldo)` |
| `MaxDrawdownPercent` | 20,0 | 20,0 | |
| `MinFreeMargin` | **2,0** | **2,0** | margem livre 9,87 -> passa (era 10,0 em graficos antigos) |
| `MaxTradesPerDay` / `MaxOpenPositions` | 20 / 2 | 20 / 2 | |
| `DailyProfitTargetUsd` | **1,0** | **1,0** | meta diaria da banda A |
| `DailyProfitTargetBalancePct` | **15,0** | **15,0** | (era 0,8 % = parava aos 0,05 USD) |
| `LadderArmUsd` / `Lock` / `Trigger` / `Tp` | 0,30 / 0,10 / 0,20 / 0,60 | idem | escada alinhada a 1R/2R |
| `EnableCostGate` / `MaxCostPctOfTarget` / `MaxCostPctOfRisk` | true / 20,0 / 40,0 | idem | a regra 2.1 |
| `EnableStreakBrake` / `Losses` / `PauseMinutes` | true / 3 / 240 | idem | 3 perdas seguidas param 4 h |
| `RequireStopLoss` | **true** | true | **nunca** sem SL (foi a causa do colapso de 00:20) |
| `AIGatewayUrl` | `http://127.0.0.1:9027/api/ai/predict` | idem | a 9011 esta' morta (ver 5) |
| `AIGatewayToken` | (68 caracteres do `.env`) | idem | sem token = 401 |
| `EnableMultiSymbol` / `Symbols` | false / `GOLD,ETHUSD` | idem | so' os veiculos da banda A |

BTCUSD e SOLUSD: **`AutoTrade = false`** ate' a banda C/D. Nao se fecham os graficos — ficam a
observar e a recolher dataset.

---

## 5. O que ainda BLOQUEIA a banda A de operar (medido agora)

| # | Bloqueio | Estado medido | Efeito |
|---|---|---|---|
| B1 | **Gateway de IA** | `127.0.0.1:9011` -> **1001 (morto)**; `127.0.0.1:9027` -> **401 (vivo, pede token)** | 4 graficos apontam para a 9011 com `AIGatewayToken` **vazio**. `AllowTradeWithoutAI = false` -> **nenhuma entrada** |
| B2 | **ATR (Q-001)** | `[ATR] IDENTIDADE ERRADA` + `HANDLE RECICLADO numero=10` | entradas descartadas sem ATR valido |
| B3 | **Payload inconsistente** | GOLD/ETH/BTC com payload de crescimento; **SOLUSD ainda com o payload antigo** (`BlockRealAccounts=true`, `MaxDailyLossUsd=600`) | um grafico a bloquear, tres a permitir |
| B4 | **`GATE_REAL` 3 de 12** | G1 (conta real nao distinguida da demo) continua vermelho | placar de prontidao, **nao** condicao de permissao: a autorizacao do DONO (`D-207`) prevalece |

Enquanto B1 estiver aberto, aplicar os parametros da seccao 4 **nao abre nenhum trade** — o EA fica
armado e cego. Ou seja: aplicar os parametros e' seguro hoje, mas so' produz efeito quando o token da
9027 entrar nos graficos.

---

## 6. Regras que ficam proibidas (herdadas do colapso de 00:20)

1. **Nunca** abrir posicao sem SL. Em 22/11 as 4 horas de BTCUSD 0,01/0,02 com `sl: 0.00` liquidaram
   a conta por stop out (equity 0,44 USD).
2. **Nunca** aumentar lote para "recuperar" perda. A escada so' sobe com equity, nunca com raiva.
3. **Nunca** contornar o `MaxDailyLossUsd` de 5,00 USD do DONO.
4. O credito de 3,30 USD **nao e' banca**: e' dinheiro do broker, pode ser retirado. A escada le'
   equity, mas o objectivo de 50 / 100 / 200 USD e' medido em **balance**.

---

## 7. Resumo de uma linha

> Risco fixo por banda (0,30 -> 0,60 -> 1,50 USD), lote derivado do risco, alvo = 2R, custo <= 20 %
> do alvo, SL sempre, stop diario 5,00 USD limitado a 20 % do saldo. GOLD e ETHUSD ao lote minimo
> ate' 50 USD; acima de 50 USD sobem os lotes e os alvos; acima de 200 USD o DONO decide.

---

## 8. Falta uma palavra do DONO

Aplicar a seccao 4 exige **1 reattach por grafico** (acto de producao em conta real). Antes disso:

1. **Confirma que quer os parametros da banda A gravados nos 4 graficos agora?** (o EA fica armado;
   nao abre nada enquanto a IA estiver em 401)
2. **Autoriza meter o token da porta 9027 nos graficos?** E' o unico passo que devolve a IA ao EA.
3. O stop de 5,00 USD: confirmar que e' **perda diaria** (a) e nao piso de lucro (b) — a `Q-210`
   continua aberta em `INBOX_DONO.md` sem resposta.

Sem estas tres respostas, esta regra fica escrita e pronta, e o EA fica como esta'.
