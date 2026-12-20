# D-227 - Afrouxamento da banda de volatilidade e destrave do funil

**Data:** 30/11/2026, 10:08-10:22 (local) / 15:08-15:22 (servidor)
**Agente:** DELTA
**Ordem do DONO:** *"sim autorizado reconstruir"* (apos proposta de afrouxar o regime + re-declarar no mesmo acto)
**Binario:** v1.2.247 (`7CFE503E...`, 1 145 734 B) -> **v1.2.248** (`72235845343477887357F931B844E555`, 1 147 022 B)

---

## 1. Resumo em uma linha

O bloqueio que matava 100% dos sinais nao era o **regime** - era o **piso da banda de
volatilidade**, calibrado a 0.05% do preco para ouro em H1, enquanto o ATR de M5 de um par
de FX vive entre 0.02% e 0.04%. Baixado para 0.005% (inputs), o EA saiu de **2 574 sinais
e 0 trades** para **4 posicoes abertas em 56 segundos**.

---

## 2. Como o diagnostico mudou de alvo

A leitura inicial da linha de bloqueio apontava o regime:

```
[VALIDATION] BLOCK | VOLATILITY/REGIME | USDCAD | Regime=TREND_UP
```

Mas a medicao das 09:32-09:49 mostrava o regime **presente e saudavel**:

| simbolo | cenario | ADX | ATR% | regime |
|---|---|---|---|---|
| USDCAD | TENDENCIA_FORTE | 34.2 | 0.02 | TREND_UP |
| GBPUSD | TENDENCIA_FRACA | 21.7 | 0.03 | TREND_DOWN |
| EURUSD | TENDENCIA_FRACA | 22.1 | 0.03 | TREND_DOWN |
| NZDUSD | TENDENCIA_FORTE | 54.5 | 0.04 | TREND_DOWN |
| XAUUSD | TENDENCIA_FORTE | 32.7 | 0.13 | TREND_DOWN |

`ADX=27.27` na USDCAD, acima do minimo 18. O regime nao recusava nada; estava apenas a
ser **publicado** na mesma linha em que o piso recusava. A banda media o **instrumento**
(o ouro em H1), nao o **mercado** em que o EA decide (M5).

Consequencia: `[FUNIL] AllowTrade=2574 | VAL_OUTRO=2574` - o ouro passava a banda, o FX
nao, e o EA parecia parado com o motor a produzir sinais.

---

## 3. Alteracoes

### 3.1 `Core/Config.mqh` - a banda passou a inputs

```mql5
input double MinHealthyAtrPct = 0.005;   // piso ATR% da banda VOLATILITY/REGIME
input double MaxHealthyAtrPct = 2.00;    // teto ATR% da banda
```

- Piso `0.05 -> 0.005` (dez vezes).
- Inputs e nao constantes: o DONO aperta ou afrouxa **sem recompilar**.
- Nenhum limite de risco, lote, alvo, stop, spread, RR ou regra de entrada/saida tocado.

### 3.2 `Core/ValidationEngine.mqh` - a linha deixou de ser muda

```
[VALIDATION] BLOCK | VOLATILITY/REGIME | USDCNH | Regime=TREND_DOWN | ATR%=0.004 | banda=0.005..2.00 | regra=IsGoodMarketTREND_DOWN
```

Publica **ATR%, a banda em vigor e a regra**. Sem estes tres numeros, a proxima
investigacao volta a culpar o regime.

### 3.3 `Core/PositionManager.mqh` - a guarda manual deixou de ser um bloqueio total

```mql5
enum ENUM_MANUAL_GUARD_MODE
  {
   MANUAL_GUARD_BLOCK_ALL = 0,
   MANUAL_GUARD_OPPOSITE  = 1,   // default
   MANUAL_GUARD_OFF       = 2
  };
input ENUM_MANUAL_GUARD_MODE ManualGuardMode = MANUAL_GUARD_OPPOSITE;
```

- Recusava qualquer entrada com posicao manual no simbolo, a cada 60 s - **mesmo a favor**.
- Agora so a direcao **OPOSTA** recusa. `sinal==0` (pre-filtro do scanner) nao bloqueia.
- `ManualGuardAllowSameDirection` marcado **OBSOLETA (nao lida)**. Aviso 60 s -> 300 s.

---

## 4. Recompilacao e re-declaracao

| item | valor |
|---|---|
| compilacao | 0 errors, 0 warnings, 76 820 ms, X64 Regular |
| versao | v1.2.248 |
| MD5 | `72235845343477887357F931B844E555` |
| bytes | 1 147 022 |
| `declarar-forward.ps1` | **exit 0** |
| frota | 13 LIGADO / 0 DESLIGADO |
| memoria | 13/13 em v1.2.248 |
| fonte | 124 990 B, `2971693A...` |
| governanca | `D218247B...` (8 meta.json) |
| inputs | `B37CD254...` |
| janela | 16/11 19:00 -> 16/12 19:00 (servidor), **congelada** |

A re-declaracao e o **evento**, nao um recomeco: a janela de 30 dias nao se moveu.

---

## 5. Prova de operacao

`[START] v1.2.248` nos 13 simbolos as 10:16:38. Primeira entrada as 10:15:47.

| ticket | simbolo | lado | lote | entrada | TP | P/L as 10:19 |
|---|---|---|---|---|---|---|
| 11650201779 | EURUSD | buy | 0.01 | 1.08966 | 1.09566 | +0.58 |
| 11650202740 | GBPUSD | buy | 0.02 | 1.30488 | 1.31089 | +1.06 |
| 11650208688 | AUDUSD | buy | 0.01 | 0.66095 | 0.66695 | +0.12 |
| 11650223291 | USDSEK | buy | 0.14 | 10.30801 | 10.31401 | -4.92 |

`[FUNIL] AllowTrade=0 | (sem bloqueio AllowTrade)` as 10:17:45.

Conta: `balance 13258.58`, `equity 13255.42`, margem 183.61, margem livre 13 071.81.

---

## 6. O que NAO se afrouxa - o USDCNH fica bloqueado

`USDCNH | ATR%=0.004 | banda=0.005..2.00`.

`0.004%` de 7.09 = **0.000284 de preco**, ~3 pontos de 4 casas em M5. Nao e "volatilidade
baixa": e **feed praticamente congelado** - exactamente o dado morto que o P1.82/v1.2.94
(`EnableStaleDataGuard`, `MaxSymbolTickAgeSec=900`) existe para travar.

Baixar o piso para 0.004 implicaria: operar sobre dado morto; pagar spread sem amplitude
que o cubra; e esconder o sintoma verdadeiro, que e o **feed** do USDCNH.

**Decisao: o piso fica em 0.005. Nao ha D-228.** 12 de 13 simbolos operam. O USDCNH
resolve-se na origem.

---

## 7. Dois factos brutos que ficam registados

### 7.1 A frota duplica o sinal (P1.3600)

**25 eventos `[TRADE] OPEN` em 55 s para 4 posicoes vivas.** `EURUSD 0.01` tentado 10 vezes,
`GBPUSD 0.02` cinco, `USDJPY 0.03` quatro. Quem cortou foi o teto de exposicao por simbolo
+ `MaxOpenPositions` - a guarda funcionou.

Mas o ruido e 6x o necessario e a contagem de `[FUNIL]`/`[TRADE]` deixa de coincidir com
posicoes reais, o que **contamina a medicao do forward**. Corrigir elegendo um dono por
simbolo **antes** de abrir, em vez de 13 tentarem e 12 falharem.

### 7.2 O forward nao mede o EA se as posicoes forem fechadas a mao

As 15:17:35-36 (servidor) as duas posicoes **manuais** do DONO foram fechadas ao mesmo
preco com 1 s de diferenca, `close_reason=Client`:

| ticket | lote | entrada | fecho | resultado |
|---|---|---|---|---|
| 11649400325 | 0.05 | 3652.45 | 3648.32 | **-20.65** |
| 11649964137 | 0.05 | 3644.16 | 3648.32 | **+20.80** |

Somadas +0.15. E o `XAUUSD sell 0.01` que o EA abriu as 15:17:38 (`11650248164`) foi
fechado **14 segundos depois** a 3648.99, `-1.21`, tambem `Client`.

**Nada disto foi o DELTA**, e o DONO tinha ordenado *"nao mexer e continuar monitorando"*
o `11649400325`. Fica escrito porque um forward em que se fecham as posicoes do EA a mao
mede a mao, nao o EA. Fecho de contas: `13260.35 -> 13258.58` (-1.77).

---

## 8. Vigilancia a partir de agora

| o que | onde | limite de alarme |
|---|---|---|
| binario e frota | `Tools\pulso-forward.ps1 -Verbo` | `md5_ok=false` ou `frota_on < 13` |
| funil | journal `[FUNIL]` | `AllowTrade` a crescer com `trades=0` |
| bloqueio de banda | journal `[VALIDATION] BLOCK` | novo simbolo alem do USDCNH |
| guarda manual | journal `[POSITION GUARD]` | recusar a direcao **a favor** |
| IA | journal `[AI] INDISPONIVEL` | qualquer ocorrencia em serie |
| disco | `terminal_get_info` | abaixo de 3 GB |
| duplicacao | razao `[TRADE] OPEN` / posicoes novas | > 1.5 |

---

## 9. O que nao foi alterado

`RiskPercent=0.5`, `MaxDailyLossPercent`, `MaxDrawdownPercent=30.0`, `MaxExposurePercent`,
`MaxOpenPositions`, `MinAIConfidence=35.0`, `AIUnavailableConfidenceCap=35.0`,
`EnableStoplessEntry`, `AllowTradeWithoutAI`, `MagicNumber`. A alteracao decide **quando**
se entra (volatilidade legivel) e **se a guarda manual bloqueia uma direcao** - nunca
**quanto** se arrisca.

---

*Anexos:* `EQUIPE\DECISOES.md` (D-227), `Tools\HANDOFF.md` (30/11 10:19),
`EQUIPE\FORWARD\DECLARADO.json`, `EQUIPE\_SYNC\pulso.jsonl`.

## 10. ERRATA - o ponto 7.1 estava errado na causa

### ERRATA (10:28) - o P1.3600 escrito acima nao e o problema real

`25 [TRADE] OPEN` = **6 deals** vistos por ~4 instancias cada. Historico `15:00-15:25`
(servidor): EURUSD 0.01, GBPUSD 0.02, USDJPY 0.03, AUDUSD 0.01, USDSEK 0.14, XAUUSD sell
0.01 - todos `magic 2026001`. **Nao ha ordens a mais** e o teto de exposicao/`MaxOpenPositions`
nunca foi chamado a cortar nada.

**Causa:** a dedup inter-instancia (`XAI_PRO_DEAL_<deal>`, `XAU_AI_PRO.mq5:2078-2081`) e
**check-then-act** sobre um `GlobalVariable`:

```mql5
if(MQLInfoInteger(MQL_TESTER)==0 && GlobalVariableCheck(gvDeal)) return;
if(MQLInfoInteger(MQL_TESTER)==0) GlobalVariableSet(gvDeal, 1.0);
```

13 threads passam o `Check` antes de a primeira fazer o `Set`; varias seguem. MQL5 nao tem
`GlobalVariableSet` atomico com retorno do valor anterior.

**Dano medido (menor do que parecia):**

- `TradesToday` infla, mas **nao existe `MaxDailyTrades`** - so alimenta painel, estado
  persistido e `SendDailyReport`. Nenhum limite de trading o le.
- `EventTradeOpen`, `Synchronize`, `InsertTrade` e `ModelLogTradeUsage` correm N vezes para
  o **mesmo** deal. `InsertTrade` faz `INSERT` sem `UNIQUE` visivel - a base pode duplicar
  linhas por deal, e e essa base que alimenta a estatistica e o aprendizado.
- A contagem `[TRADE]` mede avistamentos, nao trades. O `forward-gate` ja a rotula
  `trades=1(eventos)`.

**P1.3600 REFORMULADO: tornar a dedup de deals atomica.** Nao e afinar o funil - o funil
nao produz sinais a mais, produz deals vistos a mais.

**Gestao viva, medida na mesma janela:** USDJPY (`deal 11422858800`) aberto 15:15:49 e
**fechado pelo proprio EA** as 15:17:16 (`deal 11422896296`, `reason=Expert`, `-0.71`).
A gestao de posicoes age sem intervencao; o que faltava era o funil deixar entrar.
