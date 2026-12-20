# ACTO D-221 — a IA trabalha e manda; quem barra a entrada e a ARITMETICA do lote minimo

- **Agente:** DELTA
- **Data:** 23/11/2026, 09:30 (hora local do terminal; 12:30Z)
- **Build medido:** XAU_AI_PRO v1.2.217, MT5 build 6328, conta 391773676 (XMGlobal-MT5 14, REAL, hedging)
- **LOCK:** nao pegado (LOCK.md LIVRE desde 08:35:20) — registo apenas de leitura/diagnostico, nenhum ficheiro de codigo alterado
- **Pedido do DONO:** "faca tudo para IA funcionar e comandar"

---

## 1. O que esta PROVADO que funciona (medido no journal)

| Prova | Linha literal |
|---|---|
| IA recebe e responde | `[REFRESC] ciclo \| escritos=6 iguais=10 falhas=0 \| simbolos=16 \| graficos=16 \| origem=GRAFICOS \| 735 ms \| porta=9027 \| token=presente (68 caracteres)` 09:29:38 |
| Gateway HTTP 200 | `[AI] GATEWAY \| GOLD \| H1 \| 1074 bytes \| disponivel=true` 09:23:16 |
| IA opina e o EA obedece | `[AI] PYTHON \| GOLD \| BUY \| BUY=46.07% \| SELL=31.43% \| CONF=46.10%` → `[SCANNER] SIGNAL OK \| GOLD \| Signal=1` |
| IA veta quando nao ha modelo | `[AI] INDISPONIVEL \| ZECUSD \| MOTIVO=modelo nao publicado ou ausente` 09:28:37 |
| Portao por grafico aberto | `[PERM] <SIMBOLO> \| MQL_TRADE_ALLOWED=1 ... \| veredicto=0 \| suite=0 \| PODE NEGOCIAR nesta instancia` nos 16 |
| Pipeline corre | `[PIPELINE] INICIO/FINALIZADO` + `[SCANNER] SIGNAL OK` + `[VALIDATION] APPROVED \| GBPUSD \| Signal=-1` 09:30:42 |
| Recompilar NAO apaga o bit | reload de 09:23:13-09:23:19 (`[STOP] motivo=2` nos 16) e `MQL_TRADE_ALLOWED=1` no mesmo segundo |

Conclusao: a IA esta operacional, recebe dos 16 graficos, opina, e o EA consome essa opiniao. Nao ha falha de IA a corrigir.

## 2. O que realmente bloqueia a entrada (medido, causa a causa)

### 2.1 Tecto de risco por operacao < lote minimo do simbolo (bloqueio dominante em FOREX)
```
09:30:42.850 LOT CAP | GBPUSD | teto por operacao 10.00% = 0.001 lotes | faixa pedia 0.010
09:30:44.315 LOT CAP | AUDUSD | teto por operacao 10.00% = 0.001 lotes | faixa pedia 0.010
09:30:16.909 LOT CAP | NZDUSD | teto por operacao 10.00% = 0.001 lotes | faixa pedia 0.006
```
Aritmetica: `MaxRiskPerTradePercentCap=10.00` sobre saldo 4.13 = **0.413 USD** de tecto por operacao.
1R no lote minimo (0.01) de GBPUSD/AUDUSD com StopLoss de 300 pontos = **~3.00 USD**.
3.00 / 0.413 = **7.3x acima do tecto** -> o cap desce a 0.001 (abaixo do minimo 0.01) -> `RealGuardBlockMinLotExceedsCap=true` manda bloquear.
Nao e defeito de codigo: e o lote minimo do broker a pedir 7x o risco que a banca autoriza.

### 2.2 Alvo do degrau vs custo do spread (bloqueio dominante em METAL/CRIPTO)
```
[GROWTH] BLOCK | BTCUSD | alvo 0.60 USD < minimo viavel 2.00 USD | custo do spread 0.40 USD em 0.010 lote
```
Tabela medida (saldo 4.13, degrau PEQUENA, alvo 0.60 USD):

| Simbolo | Lote tecto | Alvo minimo viavel | Viavel com 0.60? |
|---|---|---|---|
| ETHUSD | 0.020 | **0.30 USD** | **SIM** |
| ETCUSD | 0.020 | 1.10 USD | nao |
| AVAXUSD | 0.200 | 1.43 USD | nao |
| NZDUSD | 0.010 | 1.50 USD | nao |
| LTCUSD | 0.070 | 1.61 USD | nao |
| BTCUSD | 0.010 | 2.00 USD | nao |
| LINKUSD | 0.030 | 2.61 USD | nao |
| GOLD | 0.010 | 2.75 USD | nao |
| UNIUSD | 0.070 | 3.50 USD | nao |
| AAVEUSD | 0.050 | 5.50 USD | nao |
| GBPUSD / AUDUSD | 0.010 | 1.15 USD | nao |

GOLD confirmado na ficha ao vivo: `volume_min=0.01`, `volume_step=0.001`, `tick_value=1.00`, `spread 0.55` -> custo 0.55 USD num alvo de 0.60 = **92% do alvo**. Abrir seria perder na saida.

### 2.3 O unico simbolo viavel e barrado pela qualidade do sinal, nao pelo risco
```
09:29:13.109 [SCANNER] SIGNAL OK | ETHUSD | Signal=1
09:29:13.109 [VALIDATION] TREND CONTRA OK | ETHUSD | contramao PERMITIDA | cenario LATERAL | ADX=15.3
09:30:36.066 [VALIDATION] ETHUSD | ADX=15.34 | Min=18.00
09:30:36.066 [VALIDATION] BLOCK | ADX | ETHUSD
```
ETHUSD e o unico com alvo viavel (0.30 < 0.60) e o unico cujo cap de risco tambem cabe. Esta barrado por `ADX 15.34 < 18.00`.
Nota de coerencia (para o DONO decidir, NAO alterada por mim): o filtro de tendencia ja declarou `cenario LATERAL` e permitiu contramao, mas o portao de ADX continua a exigir tendencia formada. Sao dois filtros com regras opostas no mesmo cenario.

### 2.4 Defeito de leitura que descarta entradas (identificado, NAO corrigido)
```
[ATR] HANDLE RECICLADO | GOLD | numero=10 | esperado=ATR|GOLD|16385|14 | acao=entrada descartada sem IndicatorRelease
[TREND] HANDLE RECICLADO | GBPUSD | numero=10 | esperado=EMA|GBPUSD|16385|200 | acao=entrada descartada
[RSI] HANDLE RECICLADO | AUDUSD | numero=59 | esperado=RSI|AUDUSD|16385|14 | acao=entrada descartada
```
O registo de handles recusa o numero (pertence a outra chave) e descarta a entrada desse ciclo. E da mesma familia do P1.3602 (v1.2.207) mas continua a sair em 09:30. Exige LOCK + leitura de `Indicators/HandleRegistry.mqh` + `VolatilityFilter.mqh` + `RSI.mqh` + `TrendFilter.mqh` antes de tocar.

### 2.5 Ruido de configuracao (nao bloqueia, mas gasta o ciclo)
- `EnableMultiSymbol=true` em 11 graficos (AVAX, BCH, DASH, DOGE, ETC, LINK, LTC, NEAR, UNI, XRP, ZEC) varre uma lista de FOREX a partir de graficos de cripto: `SYMBOL MANAGER | Symbol not found: USDCLP/USDCOP/USDCZK`, `Trade disabled | USDBRL`, e os `[VALIDATION] BLOCK | MTF` em GBPUSD/AUDUSD/NZDUSD/USDJPY/USDSGD/BTCUSD.
- `[AI] INDISPONIVEL` em AAVE, AVAX, BCH, DASH, ETC, LINK, LTC, NEAR, UNI, ZEC — 10 simbolos sem modelo no gateway.
- `[CIRCUIT] BROKER INSTAVEL | leituras=1 | histerese | nao bloqueia` nos 16 as 09:29:02-09:29:07 (ligacao a reconstruir: `last_connection_lost_at 12:28:37Z`, `last_authorized_at 12:29:07Z`).

## 3. Conta (medida 12:29:54Z)
`balance 4.13 | credit 3.30 | equity 7.43 | margin 0.00 | margin_free 7.43 | USD` — **0 posicoes, 0 ordens**.

## 4. Decisao que so o DONO pode tomar (nenhuma opcao foi executada)

| Opcao | O que muda | Efeito na viabilidade | Custo |
|---|---|---|---|
| **A. Nao mexer** | nada | 0 trades enquanto o saldo for 4.13 | zero |
| **B. Baixar o risco por operacao para caber no lote minimo** | so inputs (RiskPerTradeUsd/MaxRiskPerTradePercentCap) | aceita ~3.00 USD de risco por trade num saldo de 4.13 = 73% do saldo por operacao | reprovado pela regra do proprio DONO (auto-stop a 5 USD) |
| **C. Subir a banca para >= 10x** | deposito | todos os 16 ficam viaveis com lote minimo e alvo 0.50-0.60 | capital real |
| **D. Operar so ETHUSD e esperar que o ADX passe 18** | nada de codigo | 1 simbolo, alvo 0.60, risco dentro do cap | zero |
| **E. Flexibilizar o ADX em cenario LATERAL** | codigo (`Filters/`) + LOCK + compilar | abriria ETHUSD em lateral | altera estrategia; exige autorizacao escrita |

**Recomendacao DELTA:** C + D. O EA esta correto ao recusar; o problema e economico, nao de IA.

## 5. O que este acto NAO fez
- nao alterou um unico input, lote, risco, alvo, stop, spread ou regra de entrada/saida;
- nao reaplicou templates nem `chart_add_expert` (reporia `MQL_TRADE_ALLOWED=0` nos 16 e obrigaria o DONO a remarcar F7);
- nao alterou codigo nem compilou;
- nao abriu, fechou ou modificou ordens.
