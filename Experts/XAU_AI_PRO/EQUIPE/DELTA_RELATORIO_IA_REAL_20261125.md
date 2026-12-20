# DELTA — A CADEIA IA -> ORDEM PROVADA, E O NUMERO QUE A BLOQUEIA

**Data:** 25/11/2026 03:50 (local, America/Sao_Paulo)
**Conta:** 420750145 · XM Global Limited · XMGlobal-MT5 17 · **REAL** · saldo 9.92 USD · equity 15.06 USD
**Build medido:** v1.2.243 (P1.3674) · build 6328 · x64
**Autor:** agente DELTA

---

## 1. O QUE ESTAVA ABERTO E O QUE FOI MEDIDO

O ciclo anterior parou em `401` no gateway de IA. A causa era **nome de header errado** —
o mesmo defeito do §5 do AGENTS.md (dois lados do mesmo dado discordando do nome).

| Tentativa | Resultado |
|---|---|
| `X-Gateway-Token: <token do .env>` | `401` |
| `Authorization: Bearer <token do .env>` em `/api/ai/health` | `404` (rota inexistente — **autenticacao PASSOU**) |
| `Authorization: Bearer <token>` em `/api/health` | `200` `{"ok":true,"uptime_sec":29490,"source":"mt5_gateway","gateway_build":"xau-ai-pro-1.2.191-universal-20261113"}` |
| `Authorization: Bearer <token>` em `/api/ai/predict?symbol=GOLD&timeframe=M5` | `200` `{"ok":true,"available":true,...}` |

**Existem dois `.env` com tokens diferentes:** `MQL5\Files\XAU_AI_PRO\.env` (`XAU_GATEWAY_TOKEN=xau_...`,
64 chars) e `MQL5\Files\XAU_AI_PRO\backend\.env` (`XAU_GATEWAY_TOKEN=Lpns...`, 64 chars). O gateway na
porta **9027** aceita o da **raiz**. O do `backend` foi recusado com `401` no mesmo endpoint.
O esquema correto e `Authorization: Bearer`.

O que o chart usa (lido de `list_open_charts`): `AIGatewayUrl=http://127.0.0.1:9027/api/ai/predict`,
`AIGatewayToken=xau_e4d8...` — coerente com a raiz.

---

## 2. A IA VIVA: REAL E RESPONDENDO (journal do terminal, nao sonda)

```
03:33:31.094  [AI] GATEWAY | GOLD | M5 | 1060 bytes | disponivel=true
03:33:31.094  [AI] PYTHON  | GOLD | NEUTRAL | PRICE=3522.57 | BUY=20.80% | SELL=36.76% | SCORE=42.40 | CONF=42.40%
03:33:31.019  [AI] PYTHON  | BTCUSD | NEUTRAL | PRICE=59016.55 | BUY=30.13% | SELL=28.37% | SCORE=41.50 | CONF=41.50%
03:34:47.141  [AI] PYTHON  | ETHUSD | NEUTRAL | PRICE=1654.11 | BUY=29.28% | SELL=29.38% | SCORE=41.30 | CONF=41.30%
03:33:31.025  [AI] INDISPONIVEL | NVIDIA | MOTIVO=MT5 nao devolveu candles para NVIDIA M5 (no_candles_for_symbol)
```

`aiReal = true` em producao. **A IA nao esta em falta.** O que ela entrega e `NEUTRAL` com
`CONF` entre 41.3 e 57.8. Nao ha `[AI] FILE EM FALTA`, nem `JSON INVALIDO`, nem `PREDICAO VENCIDA`.

O arquivo local de GOLD existe e e refrescado a cada ciclo: `Data\prediction_GOLD.json`, 1065 B,
mtime 03:48:08.

`NVIDIA` e um defeito **separado e real**: o gateway responde `140 bytes available=false` com
`no_candles_for_symbol`. Nao e IA, sao candles.

---

## 3. O QUADRO DOS MODELOS PUBLICADOS (`/api/ai/trained`)

O campo que decide nao e `accuracy` — e `edge_folds`, porque o walk-forward e o unico numero
que nao foi optimizado.

| Modelo | accuracy | folds positivos | edge medio | edge std | veredicto |
|---|---|---|---|---|---|
| MULTI_CRYPTO (M5/M15/H1/H4) | 0.515 | **5/5** | **+0.0589** | **0.0084** | o mais estavel que existe |
| MULTI_FIAT (M5..H4) | 0.725 | 4/5 (fold1 -0.003) | +0.0592 | 0.0559 | instavel |
| **MULTI_METALS** (GOLD, em uso) | 0.906 | **3/5** | +0.0955 | **0.1194** | edge decai: +0.276, +0.199, +0.010, **-0.027**, +0.020 |
| AUDUSD/GBPUSD/USDCAD/USDSEK/USDSGD M15 | 0.37–0.39 | 4–5/5 | +0.011..+0.020 | 0.011–0.020 | edge marginal |

**O modelo em uso no GOLD (MULTI_METALS) e o pior dos tres grandes em estabilidade.** Os 90.6% de
accuracy sao de 1982 amostras com um fold seriamente positivo e o fold 4 **negativo**. O fold 5
(fold de validacao mais recente) e +0.0196, praticamente o baseline.

Consequencia directa: a conviccao maxima observada no journal para GOLD e **57.8** (H1) e
**42.4** (M5). Nunca 70.

---

## 4. O EXPERIMENTO CONTROLADO: A CADEIA COMPLETA, COM DEFAULTS DE PRODUCAO

Objectivo: separar "a IA nao tem conviccao" de "o EA nao consegue executar". Para isso o unico
elemento alterado foi a **conviccao da IA**, num backtest, com um estimulo **sintetico e rotulado**.

Metodo, e porque e que nao tocou na conta real:

1. `AIConnector.mqh:1493-1560` procura `Data\prediction_<SYM>.json` no **LOCAL** primeiro e no
   **FILE_COMMON** depois. Dentro do Strategy Tester o LOCAL e o sandbox do agente
   (`Tester\Agent-<ip>-<porta>\MQL5\Files`, inexistente nesta maquina) e o COMMON resolve para a
   pasta comum verdadeira.
2. O EA **vivo** le o LOCAL (`MQL5\Files\Data\prediction_GOLD.json` existe, 1065 B, refrescado
   03:48:08) — logo **nunca** chega ao COMMON. O ficheiro de teste era inalcancavel por producao.
3. Ficheiro escrito: `Common\Files\Data\prediction_GOLD.json`,
   `signal=BUY`, `confidence=85.0`, `prob_buy=0.85`, `price=3520.29`,
   `model=TESTE-CONTROLADO-25F`, `reason=ESTIMULO SINTETICO DE TESTE`.
4. Run: `DELTA_K_GOLD_7D.ini` — GOLD M5, 01/10/2026 a 08/10/2026, open prices, deposito 1000,
   **sem `.set` nenhum** = defaults compilados de producao (`ScenarioCounterTrendMaxADX=22.0`,
   `MinMarketScore=65.0`, `AIUnavailableConfidenceCap=40.0`, `AIHasSignalAuthority=true`,
   `AIAuthorityMinScore=70.0`, `SimulationUseConfidence=true`, `MinSimulationCompensationEP=0.10`).
5. Run `7711997684102047334`.
6. Ficheiro sintetico **apagado** no fim; `find_files_by_glob` confirma 0 ocorrencias de
   `prediction_GOLD.json` em `Common\Files`.

### O log do run, linha por linha

```
[VERSION] v1.2.243 | build 2026.10.01
[AI] LOAD | SYMBOL=GOLD | ROOT=COMMON | FILE=Data\prediction_GOLD.json
[AI] PYTHON | GOLD | BUY | PRICE=3520.29 | BUY=85.00% | SELL=15.00% | SCORE=85.00 | CONF=85.00%
[VALIDATION] TREND CONTRA OK | GOLD | Signal=1 | contramao PERMITIDA | cenario TENDENCIA_FORTA | ADX=25.1 | lote x1.00
[COST] OK | ...
[RISK] RR da entrada | GOLD | TP=600 pts | SL=300 pts | RR=2.00
[TRADE] OPEN | GOLD | LOT=0.02
```

Contagens do run (11 864 linhas novas no log de 25/11): `[AI] PYTHON` **231**, `[TRADE] OPEN` **30**,
`[COST] OK` **30**, `SIMULACAO BLOQUEADA` **0**, `CUSTO BLOQUEADO` **0**, `[COST] TP ELEVADO` **0**.

### Resultado do tester

| Metrica | Valor |
|---|---|
| trades / deals | **30 / 60** |
| lucro | **-4.30** |
| fator de lucro | 0.9488 |
| ganhos / perdas | 10 / 20 |
| long / short | 30 / 0 |
| drawdown maximo (saldo) | 3.41% |
| max perdas consecutivas | 6 |
| Sharpe | -2.2271 |
| payoff esperado | -0.14 |

**O EA opera.** Com conviccao de IA, 30 ordens atravessaram todos os gates de producao. O
resultado negativo e uma medida de *estrategia*, nao de execucao — e e exactamente o que o
modelo sem edge previa.

---

## 5. O NUMERO QUE BLOQUEIA TUDO (o achado deste ciclo)

O run anterior com a IA capada em 0.35-0.40 abriu **7** ordens. Este abriu **30**. A diferenca nao
foi o `ScenarioCounterTrendMaxADX` — foi a **autoridade da IA**.

```
[VALIDATION] TREND CONTRA OK | GOLD | Signal=1 | contramao PERMITIDA | cenario TENDENCIA_FORTA | ADX=25.1
```

ADX **25.1 > 22.0** e a contramao passou. O veto de contramao nao e absoluto: com
`AIHasSignalAuthority=true` e score >= `AIAuthorityMinScore`, a IA sobrepoe-se ao cenario.
`CONTRA-MAO` aparece 1064 vezes no run (logs de diagnostico), mas **nenhuma** delas virou
bloqueio com score 85.

Isso reescreve o diagnostico do ciclo anterior. Em 10-12/11 houve 56 sinais e 56 vetos porque a
IA estava em `UNAVAILABLE`/capada — sem autoridade, o veto aplica-se a 100%. **A raiz do funil
vazio nao e o ADX: e a conviccao da IA.**

E aqui esta o numero exacto:

```
AIAuthorityMinScore = 70.0        (Config.mqh:773-789, autoridade da IA)
conviccao maxima medida do modelo publicado, GOLD:  57.8 % (H1)  ·  42.4 % (M5)
modelo em uso, fold mais recente: edge +0.0196 sobre baseline
```

**Nenhum modelo publicado hoje chega a 70 de conviccao direccional.** Logo nenhuma entrada em
conta real obtem autoridade de IA, logo o veto de contramao aplica-se sempre, logo o EA nao abre
posicao. A conta nao esta travada por risco, spread, custo, lote ou permissao — esta travada por
**calibracao de modelo**.

---

## 6. O QUE ISTO NAO PROVA

- Nao prova lucro. 10 ganhos em 30 e PF 0.9488 e prejuizo.
- Nao prova o lado SELL: o estimulo era BUY, as 30 ordens foram longas.
- Nao prova que um modelo real atinge 70 de conviccao. Prova o contrario: o actual nao atinge.
- Nao prova a cadeia em conta real (por desenho — o estimulo era sintetico e nao foi para producao).
- Um backtest nao e prova de rentabilidade futura.

---

## 7. ACHADOS SECUNDARIOS MEDIDOS NESTE CICLO

1. **`MQL_TRADE_ALLOWED=0` transitorio.** As 03:33:00 (imediatamente apos a re-autorizacao da
   conta as 06:32:59Z) os 5 graficos registaram
   `[PERM] MQL_TRADE_ALLOWED=0 ... PROGRAMA sem permissao`. As 03:34:05 ja estava `=1`.
   O EA arranca **desarmado** e so se arma no ciclo seguinte. Se uma entrada depender desse
   primeiro ciclo, perde-se. Vale medir se o terminal tem "desactivar negociacao algoritmica ao
   mudar de conta" ligado.
2. **`NVIDIA` sem candles** — `no_candles_for_symbol` em todos os ciclos. A IA nunca opina sobre
   NVIDIA, e `Nvidia` esta na lista `Symbols` dos 5 graficos.
3. **5 graficos, o mesmo EA, o mesmo `MagicNumber=2026001` e a mesma lista `Symbols`.** Cada
   instancia percorre os 4 simbolos: o journal mostra `[AI] GATEWAY | BTCUSD` com origem
   `XAU_AI_PRO (GOLD,M5)`. Ha trabalho 5x duplicado por ciclo e risco de entrada duplicada por
   simbolo, contido apenas pelo AntiLoop (`Aberturas: 0/5`).
4. **`AIUnavailableConfidenceCap` divergente:** 35.0 no chart, 40.0 no default do `Config.mqh`.
   O chart manda; o default do codigo e outra coisa.

---

## 8. PROXIMOS PASSOS, POR ORDEM DE VALOR

1. **Modelo com calibracao direccional (o unico caminho honesto para "10/10").** O alvo nao e
   accuracy: e **conviccao calibrada >= 70 em setups direccionais** com edge out-of-fold positivo
   no fold mais recente. O `MULTI_CRYPTO` (5/5 folds, std 0.0084) e a base mais promissora;
   `MULTI_METALS` precisa de mais amostras (1982 e pouco) e de labels que nao sejam 3-classes com
   `neutral` a 48%.
2. **Nao baixar `AIAuthorityMinScore`.** Baixar 70 -> 55 faria o EA operar hoje com um modelo de
   edge ~0.02 — trocaria "nao opera" por "opera a perder". Se o dono quiser essa via, e decisao
   dele, registada e datada, nao um ajuste de agente.
3. **`NVIDIA`: corrigir os candles** antes de voltar a incluir o simbolo na lista.
4. **Decidir se 5 graficos com o mesmo magic fazem sentido** (ou 1 grafico com 4 simbolos).
5. Re-lancar com defaults de producao **depois** de existir modelo calibrado, e comparar com a
   linha de base deste run: 30 ordens, -4.30.

---

## 9. FICHEIROS TOCADOS NESTE CICLO

| Ficheiro | Accao |
|---|---|
| `MQL5\Profiles\Tester\DELTA_K_GOLD_7D.ini` | criado (GOLD M5, 01-08/10/2026, open prices, sem `.set`) |
| `Common\Files\Data\prediction_GOLD.json` | criado como estimulo sintetico e **apagado** no fim |
| `MQL5\Files\Temp\runK.ps1`, `logcount.ps1`, `chk_pred.ps1` | scripts de medicao (Temp) |
| Nenhum `.mq5`/`.mqh` alterado neste ciclo | o build medido e o v1.2.243 do ciclo anterior |
