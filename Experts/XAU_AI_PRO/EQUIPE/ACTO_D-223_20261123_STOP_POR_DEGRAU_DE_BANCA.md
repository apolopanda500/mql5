# ACTO D-223 - O STOP PASSA A DEPENDER DA BANCA

- **ID:** D-223 (reservado no ledger IDS.md as 10:58:36)
- **Data:** 23/11/2026
- **Agente:** DELTA
- **Versao do EA:** v1.2.220 (marcador em `Core\Config.mqh`, `Management\GrowthPolicy.mqh`, `Management\MoneyLadder.mqh`, `Enterprise\VersionManager.mqh`)
- **Binario:** `XAU_AI_PRO.ex5` 1 082 492 B, 23/11 10:55:04, compilado com 0 errors / 0 warnings (140 487 ms)
- **Conta medida:** 391773676 | XM Global Limited / XMGlobal-MT5 14 | saldo 4.51 | equity 7.81 | 0 posicoes

---

## 1. A instrucao do DONO (verbatim)

> "EA estrategias de crecimentos. conhecimentos de bancas. estrategias de alvos
> por lotes. estrategia do stop aparti so da banca media. banca pequena
> estrategia do crescimento. banca merdia estrategia crecimentos+stop apartir
> de 5 usd de lucro colocar acimar da entrada garantindo os 0.50$. e banca
> grande alvos maiores etc...."

Traduzido em tres regras, e sao estas que estao em vigor:

| Degrau de banca | Regra do DONO | O que o codigo faz |
|---|---|---|
| **PEQUENA** (saldo < `GrowthSmallLimitUsd` = 50) | **so crescimento** | a escada **nao arma e nao trava nada**. Fica so o SL que a entrada trouxe (`EnableStoplessEntry=false` nos 16 graficos). Nao ha stop a subir. |
| **MEDIA** (50 <= saldo < 200) | **crescimento + stop a partir de 5 USD de lucro, colocado ACIMA da entrada, garantindo 0.50 USD** | aos **5.00 USD** de lucro flutuante a posicao recebe stop; o **PISO** desse stop e' entrada +/- a distancia que vale **0.50 USD**, nao a entrada. Acima disso a escada continua a subir ancorada no pico. |
| **GRANDE** (saldo >= 200) | **alvos maiores** | mesmo stop da media (`arma 5.00` / `garante 0.50`) e alvo por operacao maior: `GrowthLargeTargetUsd = 3.00` (antes caia no alvo do degrau pequeno). |

---

## 2. Codigo - o que mudou, ficheiro a ficheiro

### 2.1 `Core\Config.mqh` (1 -> 23 linhas novas, depois de `GrowthMaxCostPctOfTarget`)

```mql5
//--------------------------------------------------
// STOP POR DEGRAU DE BANCA (v1.2.220 - 23/11/2026, D-223)
//--------------------------------------------------
// PEQUENA -> so crescimento: a escada NAO sobe o stop
// MEDIA   -> arma em GrowthStopArmUsd (5.00) e trava ACIMA da entrada garantindo GrowthStopLockUsd (0.50)
// GRANDE  -> alvos maiores (GrowthLargeTargetUsd) com a mesma protecao da media
input bool   GrowthStopEnabled    = true;   // stop por degrau (pequena sem; media/grande com)
input double GrowthStopArmUsd     = 5.00;   // lucro (USD) que arma o stop na banca media/grande
input double GrowthStopLockUsd    = 0.50;   // lucro (USD) que o stop ACIMA da entrada garante
input double GrowthLargeTargetUsd = 3.00;   // alvo por operacao na banca grande (USD; 0 = escada decide)
```

### 2.2 `Management\GrowthPolicy.mqh` (4 funcoes novas + alvo do degrau GRANDE)

```mql5
// v1.2.220 - D-223: banca grande tem alvos MAIORES.
return(GrowthLargeTargetUsd);

bool   GrowthStopGoverned()        { return(EnableGrowthPolicy && GrowthStopEnabled); }
bool   GrowthProtectStopEnabled()  { if(!GrowthStopGoverned()) return(true);
                                     return(GrowthTier() != GROWTH_TIER_SMALL); }
double GrowthTierArmUsd()          { if(!GrowthStopGoverned()) return(0.0); return(GrowthStopArmUsd); }
double GrowthTierLockUsd()         { if(!GrowthStopGoverned()) return(0.0); return(GrowthStopLockUsd); }
```

`GrowthProtectStopEnabled()` devolve `true` quando a governanca esta desligada - preserva o caminho antigo para quem desligar `GrowthStopEnabled`.

### 2.3 `Management\MoneyLadder.mqh` (5 pontos - o centro da regra)

**(a) Bloco de governanca** logo depois do print `[GROWTH] degrau`: quando `GrowthStopGoverned()`, **armar, travar e o gatilho passam a ser os numeros do degrau** (substituem `LadderArmUsd`/`LadderLockUsd` gravados nos `.chr`):

```mql5
bool protectStop = GrowthProtectStopEnabled();

if(GrowthStopGoverned())
{
   double armDegrau  = GrowthTierArmUsd();
   double lockDegrau = GrowthTierLockUsd();
   if(armDegrau  > 0.0){ armUsdBase = armDegrau;  trigUsdBase = armDegrau; }
   if(lockDegrau > 0.0)  lockUsdBase = lockDegrau;
   if(DiagGateAllow(_Symbol, "GROWTH_STOP", GrowthTierName(GrowthTier()), 3600))
      PrintFormat("[GROWTH] stop por degrau | %s | banca=%s | saldo=%.2f | protecao=%s | arma=%.2f USD | garante=%.2f USD", ...);
}
```

**(b) Trava** so com `protectStop`:

```mql5
if(protectStop && profit >= trigUsdBase && dLock > 0.0)
```

**(c) Piso da trava** deixa de ser `openPrice` e passa a ser `openPrice +/- garantia`:

```mql5
double pisoTrava = openPrice;
if(GrowthStopGoverned() && protectStop)
{
   double dGarantia = MoneyToPriceDistance(symbol, volume, lockUsdBase);
   if(dGarantia > 0.0)
      pisoTrava = (type == POSITION_TYPE_BUY) ? (openPrice + dGarantia) : (openPrice - dGarantia);
}
if(type == POSITION_TYPE_BUY  && lockPrice < pisoTrava) lockPrice = pisoTrava;
if(type == POSITION_TYPE_SELL && lockPrice > pisoTrava) lockPrice = pisoTrava;
```

**(d)-(e) Armadura** (o passo "lucro >= arm") tambem respeita `protectStop` e nasce ja com a garantia:

```mql5
if(protectStop && !lockOk && profit >= armUsd)
{
   double bePrice = NormalizeDouble(openPrice, digits);
   if(GrowthStopGoverned())
   {
      double dGarantiaArm = MoneyToPriceDistance(symbol, volume, lockUsdBase);
      if(dGarantiaArm > 0.0)
         bePrice = NormalizeDouble((type == POSITION_TYPE_BUY) ? (openPrice + dGarantiaArm)
                                                               : (openPrice - dGarantiaArm), digits);
   }
}
```

### 2.4 `Monitoring\OperatorBrief.mqh` - o `[RESUMO]` deixou de mentir

O `[RESUMO]` publicava os **inputs** `arma 0.30 / trava 0.10 em 0.20 / piso 0.60`, que depois do D-223 ja nao governam nada. Passa a publicar o **degrau**:

```
escada=ON | banca PEQUENA = CRESCIMENTO: sem stop a subir | inputs: arma 0.30 / trava 0.10 em 0.20 / piso 0.60 USD
```

e, por posicao: `banca PEQUENA: crescimento, sem stop a subir` / `STOP acima da entrada: 0.50 USD garantidos` / `escada por armar: aguarda 5.00 USD`.

### 2.5 `Enterprise\VersionManager.mqh`

`EA_VERSION_STRING "1.2.219"` -> `"1.2.220"` e entrada nova em `m_current.changes` com a regra do DONO e a aritmetica abaixo.

---

## 3. Aritmetica medida (o ponto onde a sessao anterior errou 10x)

Propriedades lidas do simbolo (nao presumidas):

| Simbolo | contract_size | point | tick_value | volume_min | volume_step |
|---|---|---|---|---|---|
| ETHUSD | 1 | 0.01 | 0.01 | **0.02** | 0.01 |
| BTCUSD | 1 | 0.01 | 0.01 | 0.01 | 0.01 |

Consequencia para o degrau MEDIA, ETHUSD a 0.02 lote (1 ponto por lote = 1.00 USD):

- **5.00 USD de lucro = 250.00 de preco** -> e' aqui que o stop arma;
- **0.50 USD = 25.00 de preco** -> o stop nasce 25.00 **acima** da entrada;
- quando o preco esta 250.00 acima da entrada, o piso a 25.00 garante **0.50 USD** e nao o "zero a zero".

Isso e' exactamente a frase do DONO: *"colocar acima da entrada garantindo os 0.50$"*.

### Tabela de viabilidade por degrau PEQUENA (medida as 11:05, saldo 4.51, alvo 1.00 USD)

| Simbolo | tecto de lote do degrau | alvo minimo viavel | dentro do alvo 1.00? |
|---|---|---|---|
| ETHUSD | 0.020 | **0.10 USD** | SIM |
| AVAXUSD | 0.200 | 0.48 USD | SIM |
| SOLUSD | 0.050 | 0.61 USD | SIM |
| BTCUSD | 0.010 | 0.67 USD | SIM |
| BCHUSD | 0.020 | 0.81 USD | SIM |
| GOLD | 0.010 | 0.93 USD | SIM |
| UNIUSD | 0.070 | 1.17 USD | **NAO** |
| AAVEUSD | 0.050 | 1.83 USD | **NAO** |
| NEARUSD | 0.020 | 2.53 USD | **NAO** |
| ZECUSD | 0.020 | 57.57 USD | **NAO** (inviavel por economia) |

O portao `GrowthPolicy` recusa com `GROWTH_TARGET_BELOW_COST` em vez de abrir uma posicao que nao consegue pagar o alvo.

---

## 4. Prova no journal (nao e' intencao, e' o que o terminal escreveu)

`[START] XAU_AI_PRO v1.2.220` em **17 graficos** (16 H1 + 1 BTCUSD M1) entre 10:55:06 e 11:05:09, e 14 linhas de governanca:

```
[GROWTH] stop por degrau | ETHUSD  | banca=PEQUENA | saldo=4.51 | protecao=NAO | arma=5.00 USD | garante=0.50 USD
[GROWTH] stop por degrau | GOLD    | banca=PEQUENA | saldo=4.51 | protecao=NAO | arma=5.00 USD | garante=0.50 USD
[GROWTH] stop por degrau | BTCUSD  | banca=PEQUENA | saldo=4.51 | protecao=NAO | arma=5.00 USD | garante=0.50 USD
[GROWTH] stop por degrau | AVAXUSD | banca=PEQUENA | saldo=4.51 | protecao=NAO | arma=5.00 USD | garante=0.50 USD
[GROWTH] stop por degrau | BCHUSD  | banca=PEQUENA | saldo=4.51 | protecao=NAO | arma=5.00 USD | garante=0.50 USD
[GROWTH] stop por degrau | SOLUSD  | banca=PEQUENA | saldo=4.13 | protecao=NAO | arma=5.00 USD | garante=0.50 USD
[GROWTH] stop por degrau | NEARUSD | banca=PEQUENA | saldo=4.51 | protecao=NAO | arma=5.00 USD | garante=0.50 USD
```

`protecao=NAO` = a banca e' pequena, logo **so crescimento** - a escada nao mexe no stop.

O `[RESUMO]` das 11:05:07 em diante ja diz:

```
[RESUMO] master=SIM | posicoes: 0 EA (+0.00 USD) + 0 manual | dia fechado: +0.00 de 100.00 USD
| flutuante conta: +0.00 | trades=0 | IA(ETHUSD)=BUY 41.4% (ha 0s)
| escada=ON | banca PEQUENA = CRESCIMENTO: sem stop a subir | inputs: arma 0.30 / trava 0.10 em 0.20 / piso 0.60 USD
```

Antes da recompilacao (10:53) o mesmo `[RESUMO]` dizia `escada=ON arma 0.30 / trava 0.10 em 0.20 / piso 0.60 USD` - era o texto antigo.

---

## 5. O que NAO foi tocado (fronteiras do acto)

- `RiskPercent`, `RiskPerTradeUsd` (1.00 USD), `MaxDailyLossPercent`, `MaxDrawdownPercent`, `MaxTradesPerDay`: **intocados**.
- `EnableStoplessEntry=false` mantem-se: a entrada **ja leva SL declarado**; o D-223 so governa o que a escada faz **depois** de a posicao estar aberta.
- Portoes de entrada (spread, ADX, IA, regime, sessao, `AllowTrade`): **intocados**.
- `EnableCryptoNoDailyBrake` (cripto 24/7 sem os 4 freios diarios): **intocado**.
- Nenhuma ordem enviada, nenhum `.ex5` substituido em producao fora da recompilacao normal, nenhum `.chr` reescrito.

---

## 6. Efeito colateral declarado

1. **Banca pequena fica sem protecao a subir.** E' a regra do DONO, mas tem preco: uma posicao vencedora pode devolver todo o lucro ate ao SL original. Com saldo 4.51 o degrau e' PEQUENA, logo **e' este o regime em que a conta esta a operar agora**.
2. **Os 5.00 USD de armar nunca vao ser atingidos com alvo de 1.00 USD em banca pequena.** O `GrowthStopArmUsd` so passa a ser alcancavel depois de o saldo cruzar 50 USD (degrau MEDIA). Nao e' defeito: e' a ordem do DONO (pequena = crescimento, media = crescimento + stop).
3. **A garantia de 0.50 USD consome 25.00 de preco em ETHUSD** a 0.02 lote. Num SL apertado isso pode ficar mais longe do que o adverso original - a escada so coloca o piso quando o lucro ja e' >= 5.00 USD, portanto o piso esta sempre a favor.
4. `LadderArmUsd=0.30 / LadderLockUsd=0.10 / LadderLockTriggerUsd=0.20 / LadderTpUsd=0.60` continuam gravados nos 16 `.chr` mas **deixaram de governar** enquanto `GrowthStopEnabled=true`. Ficam como fallback para quem desligar a governanca.

---

## 7. Pendente deste acto

- **P-223-A:** confirmar em janela de banca MEDIA (saldo >= 50 USD) que o stop nasce 0.50 USD acima da entrada. Hoje nao ha como medir: a conta tem 4.51.
- **P-223-B:** o `LadderTpUsd`/`LadderTpPct` decide o fecho em dinheiro e pode fechar antes dos 5.00 USD de armar. Com `LadderTpPct=0` e o caminho legado, `LadderTpUsd=0.60` nos `.chr` fecha a posicao aos 0.60 USD - **antes** de a protecao existir. Rever se o DONO quiser que a banca media deixe correr ate aos 5.00.
- **P-223-C:** `GrowthLargeTargetUsd=3.00` e' uma escolha de engenharia (3x o alvo da pequena). O DONO disse "alvos maiores" sem numero; confirmar por escrito se 3.00 e' o pretendido.
