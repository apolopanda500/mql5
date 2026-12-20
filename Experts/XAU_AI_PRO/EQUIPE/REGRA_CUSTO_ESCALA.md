# REGRA DE CUSTO E ESCALA — quanto custa abrir e fechar cada simbolo

**Autor:** ALFA  
**Data:** 22/11/2026 20:45 local (= 01:45 servidor, GMT+2)  
**Fonte:** `MQL5` + terminal MT5 build 6328 + conta XMGlobal-MT5 14 / 391773676 (REAL, saldo 8,55 / equity 11,33)  
**Metodo:** `trade_order_calc_profit` real — compra ao ASK e fecha ao BID, com o lote minimo do simbolo. O resultado e o custo de ida-e-volta (spread) em USD, sem comissao (`CommissionPerLotUsd=0`).  
**Porque existe:** o DONO aprovou a escada de alvos 0,50/1,00/1,50/2,00 USD. Um alvo de 0,50 USD so faz sentido se o custo de abrir o trade for uma fatia pequena desse alvo.

---

## 1. Tabela medida (spread em USD, ao lote minimo e ao lote 0,01)

| Simbolo | lote min | step | custo @ lote min | custo @ 0,01 | % de 0,50 USD @ min | CostGate (20%) |
|---|---|---|---|---|---|---|
| GOLD | 0,001 | 0,001 | 0,06 | 0,57 | 12% (@min) / 114% (@0,01) | passa @min, BLOQUEIA @0,01 |
| ETHUSD | 0,02 | 0,01 | 0,06 | n/a | 12% | passa @min |
| BTCUSD | 0,01 | 0,01 | 0,40 | 0,40 | 80% | **BLOQUEIA** |
| SOLUSD | 0,05 | 0,01 | 0,37 | n/a | 74% | **BLOQUEIA** |
| USDCNH | 0,001 | 0,001 | 0,06 | 0,64 | 128% @0,01 | **BLOQUEIA @0,01** |
| USDCHF | 0,001 | 0,001 | 0,03 | 0,34 | 68% @0,01 | **BLOQUEIA @0,01** |
| NZDUSD | 0,001 | 0,001 | 0,03 | 0,32 | 64% @0,01 | **BLOQUEIA @0,01** |
| GBPUSD | 0,001 | 0,001 | 0,03 | 0,26 | 52% @0,01 | **BLOQUEIA @0,01** |
| AUDUSD | 0,001 | 0,001 | 0,02 | 0,24 | 48% @0,01 | **BLOQUEIA @0,01** |
| USDCAD | 0,001 | 0,001 | 0,02 | 0,22 | 44% @0,01 | **BLOQUEIA @0,01** |
| USDJPY | 0,001 | 0,001 | 0,02 | 0,18 | 36% @0,01 | **BLOQUEIA @0,01** |
| USDBRL | 0,001 | 0,001 | — | — | `trade_mode = disabled` | **NAO OPERAVEL** |

Spreads de preco lidos em 20:38 local: BTCUSD 40,00 (=4000 pontos), GOLD 0,57 (=57 pontos), ETHUSD 3,00 (=300 pontos), SOLUSD 0,73 (=73 pontos), USDCNH 0,0043, USDCHF 0,00029, NZDUSD 0,00032, GBPUSD 0,00026, AUDUSD 0,00024, USDCAD 0,00032, USDJPY 0,028.

## 2. O que 0,50 USD significa em movimento de preco

| Simbolo | 0,001 lote | 0,01 lote | 0,05 lote | veredicto para alvo 0,50 |
|---|---|---|---|---|
| GOLD | 5,00 USD de preco (500 pts) | 0,50 USD (50 pts) | — | viavel @0,001 |
| ETHUSD | — (min 0,02) | — | 0,50 USD = 25,00 a 0,02 | viavel @0,02 |
| BTCUSD | — (min 0,01) | 50,00 USD (5000 pts) vs spread 4000 | — | inviavel |
| SOLUSD | — (min 0,05) | — | 1,00 USD (100 pts) vs spread 73 | inviavel |
| GBPUSD | 50 pips | 5 pips | — | viavel @0,001 |
| AUDUSD | 50 pips | 5 pips | — | viavel @0,001 |
| USDJPY | 79 pts | 8 pts | — | viavel @0,001 |

Conclusao dura: **ao lote 0,01 a escada de 0,50 USD e matematica contra o trader** — o spread come 36% a 128% do alvo nas divisas e 80% no BTCUSD. O filtro de custo do proprio EA (`MaxCostPctOfTarget=20`) recusa todas essas entradas.

## 3. Risco por trade ao lote 0,01 com o `StopLossPoints=300` que esta nos 12 graficos

`StopLossPoints` e um valor **global** (nao existe input por simbolo). 300 pontos significam coisas radicalmente diferentes:

| Simbolo | 300 pontos = | risco @0,01 lote | % do capital (8,55) | risco @0,001 |
|---|---|---|---|---|
| GBPUSD | 30 pips | 3,00 USD | 35% | 0,30 USD |
| AUDUSD | 30 pips | 3,00 USD | 35% | 0,30 USD |
| USDJPY | 0,300 JPY | 1,89 USD | 22% | 0,19 USD |
| GOLD | 3,00 USD de ouro | 3,00 USD | 35% | 0,30 USD |
| ETHUSD | 3,00 USD | ≈ igual ao spread (300 pts) | stop invalido | n/a |
| BTCUSD | 3,00 USD | **menor que o spread (4000 pts)** | stop invalido | n/a |

Isto e decisivo: **ao lote 0,01 a conta arrisca 22% a 35% por trade para ganhar 0,50 USD**. Relacao risco/retorno de 1:0,17. Nenhuma gestao de banca sobrevive a isso.

Ao **lote 0,001** (que as 8 divisas e o GOLD permitem) tudo encaixa: risco 0,19-0,30 USD (2%-3,5% do capital), alvo 0,60 USD, custo 6%-12% do risco, RR ≈ 1:2. **Esta e a unica escala coerente com a escada aprovada.**

## 4. Quatro bloqueios mecanicos descobertos (nao sao opiniao)

1. **`Symbols` exclui 4 dos 12 graficos.** Input `Symbols = XAUUSD,USDCLP,USDCOP,USDCZK,USDSGD,GBPUSD,USDJPY,AUDUSD,USDCAD,NZDUSD,USDCHF,USDBRL,USDSEK,USDCNH` com `EnableMultiSymbol=true`. Os graficos **GOLD, BTCUSD, ETHUSD e SOLUSD nao estao na lista** — o EA nesses 4 graficos nunca vai negociar o proprio simbolo, com qualquer input que se meta. `XAUUSD` esta na lista, mas o simbolo real do broker chama-se `GOLD`.
2. **USDBRL esta desligado pelo broker** (`trade_mode=disabled`, ultima cotacao 20/11 20:19). Nao ha o que armar.
3. **Nao ha gateway de IA a escutar.** `netstat`: so o porto **9001** esta LISTENING. O `AIGatewayUrl` aponta para **9011** (nada escuta) e o 9027 tambem recusa. Resultado medido no journal: `[CIRCUIT] AI JSON AUSENTE` + `[RECOVERY] AI FAILED: prediction file missing` em ciclo, ~1000 linhas/min so no GOLD, mais BTCUSD/ETHUSD/SOLUSD em continuo. Isto e a causa real do `FAILURE MODE | State=SAFE_MODE`.
4. **`MinFreeMargin=10,0` vs margem livre 10,72.** Mesmo destravando `BlockRealAccounts`, uma entrada de 0,001 lote em GOLD (~3,58 USD de nocional) nao passa folgada neste filtro.

## 5. Veredicto sobre o acto de 12 reattaches

**Nao executado**, e por tres razoes tecnicas medidas, nao por hesitacao:

- Nao abriria uma unica posicao nova: 4 graficos estao fora da whitelist, USDBRL esta desligado, e os restantes estao presos no custo (ao lote 0,01) ou no `MinFreeMargin`.
- Reiniciava o estado de 12 instancias do EA a meio de uma janela de forward — e a D-186 (congelamento) exige acto escrito separado para ser suspensa.
- A escada de 0,50 USD nao esta afinada para o lote que o EA vai realmente usar. Afinar os alvos sem fixar o lote minimo na escada e construir telhado antes das paredes.

## 6. Configuracao coerente com a palavra do DONO (para autorizacao)

Um so conjunto, aplicado apenas aos graficos onde a matematica fecha (8 divisas + GOLD):

| Input | Valor | Porque |
|---|---|---|
| `BlockRealAccounts` | false | DONO autorizou real a partir das 20:11 |
| `RiskPerTradePercent` | 2,92 | 0,25 USD de risco → cai no lote minimo 0,001 em todos |
| `MaxTotalRiskPercent` | 3,0 | uma so entrada por vez (0,30 USD) |
| `MaxRiskPerTradePercentCap` | 3,0 | teto por trade = 0,25 USD |
| `RiskPerTradeUsd` | 0,0 | tirar o absoluto inerte de 2,0 |
| `MinFreeMargin` | 2,0 | sem isto nada abre (livre 10,72) |
| `MaxDailyLossUsd` | 1,0 | freio diario efectivo = MIN(1,0 ; 8,55×3%) = 0,26 USD |
| `DailyProfitTargetBalancePct` | 25,0 | alvo diario 2,14 USD em vez de 0,0684 USD |
| `LadderArmUsd` / `LockUsd` / `LockTriggerUsd` / `TpUsd` | 0,50 / 0,10 / 0,70 / 2,00 | a escada do DONO |
| `TakeProfitPoints` | 2000 | sem isto o TP de 600 pontos fecha antes da escada armada |
| `StopLossPoints` | 300 | mantem 30 pips / 0,30 USD ao lote 0,001 |
| `Symbols` | acrescentar `GOLD` | sem isto o grafico do ouro nao opera |
| `AIGatewayUrl` | 9011 → porto vivo | enquanto nada escutar, `SAFE_MODE` continua |

Fora da lista: **BTCUSD, ETHUSD, SOLUSD** (lote minimo 0,01/0,02/0,05 transforma o spread em 74%-80% do alvo) e **USDBRL** (desligado pelo broker).

## 7. Pendencia unica do DONO

O freio diario tem tres numeros em disputa: **5,00 USD** (palavra do DONO), **1,00 USD** (recomendacao ALFA, ~12% do capital) e **0,26 USD** (o que esta vivo hoje). Nao executo ate o DONO nomear um. E, antes de qualquer trade real, alguem tem de subir o gateway de IA (porto 9011) — sem ele o EA fica em `SAFE_MODE` para sempre, com `BlockRealAccounts` a false ou a true.

---

*Documento derivado de medicao directa no terminal em 22/11/2026 20:45 local. Nenhuma ordem enviada, nenhum input alterado, nenhum reattach executado, nenhuma compilacao feita. `.ex5` continua MD5 844081BF2D51D6A4072B150C3DDC6EBD, 1 066 188 B.*
