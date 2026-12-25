# CONTRATO — OPÇÃO C (ronda de treino por ativo)

**Data:** 2026-11-11 14:45 (hora local)
**Quem mediu:** DELTA (agente de leitura — não alterou fonte, não recompilou, não enviou ordens)
**Estado:** 21 modelos H1 treinados, **0 publicáveis**.

---

## 1. O que foi medido (não é opinião)

Fonte primária: `MQL5\Files\Temp\alfa_modelos.txt` (48 linhas, gerado 2026-11-11 14:40:56),
lido a partir de `MQL5\Files\XAU_AI_PRO\Python\models\*_H1.meta.json`.

| SYM | EDGE | ACC | BASE (palpite) | FOLDS+ | TRAIN | PUB | MIN_EDGE | FV | quando |
|---|---|---|---|---|---|---|---|---|---|
| XAUUSD | +0,0187 | 0,3791 | 0,3604 | 0/5 | 6677 | False | 0,05 | 25F-v2 | 14:33:35 |
| USDRUB | +0,0166 | 0,3819 | 0,3654 | 2/5 | 9937 | False | 0,02 | 25F-v2 | 09:34:15 |
| USDBRL | +0,0161 | 0,4046 | 0,3885 | 1/5 | 1767 | False | 0,05 | 25F-v2 | 14:36:59 |
| SOLUSD | +0,0084 | 0,4670 | 0,4586 | 0/5 | 4328 | False | 0,02 | 25F-v2 | 09:34:15 |
| GBPUSD | +0,0078 | 0,3727 | 0,3649 | 4/5 | 6659 | False | 0,05 | 25F-v2 | 14:35:03 |
| USDSGD | +0,0066 | 0,3552 | 0,3486 | 4/5 | 6660 | False | 0,05 | 25F-v2 | 14:35:59 |
| USDJPY | +0,0054 | 0,3667 | 0,3613 | 1/5 | 6659 | False | 0,05 | 25F-v2 | 14:35:12 |
| USDCZK | −0,0102 | 0,3526 | 0,3629 | 0/5 | 6666 | False | 0,05 | 25F-v2 | 14:36:29 |
| AUDUSD | −0,0115 | 0,3450 | 0,3565 | 2/5 | 6659 | False | 0,05 | 25F-v2 | 14:35:21 |
| DOGEUSD | −0,0130 | 0,4474 | 0,4605 | 1/5 | 4328 | False | 0,02 | 25F-v2 | 09:34:15 |
| USDCLP | −0,0138 | 0,3881 | 0,4019 | 0/5 | 8162 | False | 0,05 | 25F-v2 | 14:36:41 |
| EURUSD | −0,0151 | 0,3384 | 0,3534 | 3/5 | 6662 | False | 0,05 | 25F-v2 | 14:34:53 |
| NZDUSD | −0,0175 | 0,3498 | 0,3673 | 0/5 | 6659 | False | 0,05 | 25F-v2 | 14:35:41 |
| ETHUSD | −0,0177 | 0,4753 | 0,4930 | 2/5 | 4328 | False | 0,02 | 25F-v2 | 09:34:15 |
| USDCHF | −0,0205 | 0,3396 | 0,3601 | 2/5 | 6659 | False | 0,05 | 25F-v2 | 14:35:50 |
| USDCAD | −0,0205 | 0,3432 | 0,3637 | 3/5 | 6659 | False | 0,05 | 25F-v2 | 14:35:31 |
| BTCUSD | −0,0233 | 0,4558 | 0,4791 | 2/5 | 4328 | False | 0,02 | 25F-v2 | 09:34:15 |
| USDSEK | −0,0398 | 0,3271 | 0,3669 | 0/5 | 6666 | False | 0,05 | 25F-v2 | 14:36:19 |
| XRPUSD | −0,0437 | 0,4409 | 0,4847 | 1/5 | 4328 | False | 0,02 | 25F-v2 | 09:34:15 |
| USDCOP | −0,0646 | 0,3349 | 0,3995 | 1/5 | 10058 | False | 0,05 | 25F-v2 | 14:36:54 |
| USDCNH | −0,1073 | 0,2785 | 0,3858 | 1/5 | 6664 | False | 0,05 | 25F-v2 | 14:36:08 |

**TOTAL = 21 | publicáveis = 0**

Leitura honesta:
- **Só 7 modelos têm edge positivo** (XAUUSD +0,0187; USDRUB +0,0166; USDBRL +0,0161;
  SOLUSD +0,0084; GBPUSD +0,0078; USDSGD +0,0066; USDJPY +0,0054).
- **Os 14 restantes têm edge negativo** — pior que o palpite do próprio dataset.
- **Nenhum chega a 0,05.** O melhor é XAUUSD com 0,0187, ou seja **37,4% do mínimo**.
- **Só 2 têm 4/5 folds positivos** (GBPUSD, USDSGD) — mas com edge +0,0078 e +0,0066,
  ou seja, o critério de estabilidade passa e o de margem falha.
- **Nenhum modelo tem 5/5 folds positivos.** O MULTI_* tem 5/5.
- **Nenhum modelo tem edge_estavel=true** (todos False).

### 1.1 O que continua a correr em produção (fallback)

| Modelo | feature_version | feature_hash | edge | accuracy | folds | amostras |
|---|---|---|---|---|---|---|
| MULTI_METALS (XAUUSD) | 25F-est-v1 | d3dff4e31e42a675 | 0,24974 | 0,583 | 5/5 | 149 927 |
| MULTI_FIAT (FIAT) | 25F-est-v1 | d3dff4e31e42a675 | 0,18529 | — | — | — |

**O MULTI_METALS é 13× melhor que o melhor per-asset** (0,2497 vs 0,0187).
O `prediction_XAUUSD.json` vivo confirma-o: `model=MULTI_METALS · XAUUSD 1H`,
`reason=modelo do ativo reprovado: edge +0.0187 abaixo do minimo +0.0500`.

**Consequência dura:** o per-asset não é melhor que o fallback — é pior.
O ALFA treinou 21 modelos e não ganhou um único símbolo.

---

## 2. As duas respostas técnicas

### 2.1 `MaxRiskPerTradeUsd=8.00` é vinculativo? Sim.

Três tetos coexistem em `Core/Config.mqh`:

| Teto | Valor | Em USD (saldo 12 663,36) |
|---|---|---|
| `RiskPercent` (Config.mqh:111) | 0.5 % | 63,32 |
| `MaxRiskPerTradePercentCap` (Config.mqh:1506) | 3.0 % | 379,90 |
| `MaxRiskPerTradeUsd` (Config.mqh:1524) | 8.00 USD | 8,00 |

O menor é o **8,00**. É o `MaxRiskPerTradeUsd` que manda. `RiskPercent=0.5` **não** governa
— é 8× mais folgado.

### 2.2 Onde o cap de 8,00 se perde (não é entre :228 e :613)

`BlockWhenMinLotExceedsRiskCap` **já está `true`** (Config.mqh:1535). O comentário da
linha 1533 diz "false" — está **desatualizado**, não é o comportamento real.

O caso 0.26 lot **não é** o caminho do lote mínimo: com cap 0,03 e `minL` 0,01 o caminho
seria `REDUZIDO` (0,03), nunca `MIN_LOT_LIBERADO`. Logo ligar o bloco **não** corrige
esse caso — o caso não é o que o bloco trata.

O bloco só corre se `MaxRiskPerTradeUsd > 0.0 && oneRDist > 0.0` e `perLot1R > 0.0`
(`Core/ExecutionEngine.mqh:611-617`). E `oneRDist = RiskDistancePointsForCap(symbol, slRefPts)`
(`:128`), que devolve `slRefPts` quando `EnableStoplessEntry=false` e `slRefPts>0`;
senão `NoiseDistancePointsForRisk()` (~0,8 ATR).

Candidatos, por ordem de probabilidade:
1. **`slRefPts` é a distância de ARMADURA, não a do SL final.** Se o SL real é
   2,67-3,00 USD (267-300 pts) e o cap usou ~0,30 USD (30 pts), o cap acha
   0,26 lot dentro do teto e **libera**. O SL real é 10× maior.
2. **`RiscoEmDinheiroDaOrdem` devolve 0** (ficha sem `tick_value`/`tick_size`) → bloco
   saltado. O v1.2.191 já mediu isto em USDCLP e USDRUB.
3. **`MaxRiskPerTradeUsd` está 0 no gráfico vivo** (override do chart).

**Medição que fecha:** uma linha `[RISK] RISCO REAL DA ORDEM` no journal durante um
trade. O journal de 10/11 03:00-04:45 **não tem nenhuma linha `[RISK]`** — mas essa linha
é throttled a 4 h, portanto a ausência **não** prova que o bloco não correu.

---

## 3. Três decisões (recomendação do DELTA)

### Decisão 1 — Opção C: sim, mas como frente de investigação, não como correção

O C é o caminho certo. Mas 21/21 reprovados significa que **não é re-treinar**:
é **reformular**. O que os números mostram:
- 1,4 ano de M5 (~6 660 barras H1) com 22 features não produz 5 pontos de edge.
- O edge medido é 0,0187 — 1,87 pontos acima do palpite, não 5.
- O que sobra é o **meta-labeling/triple-barrier** (reduzir features, mudar o alvo),
  e isso é contrato próprio, não uma ronda.

**Recomendação:** autorizar o C, com o contrato de investigação, e **não** prometer
publicação. O critério de saída do C é "0,05 com 4/5 folds" — e o C não tem de o
cumprir em 1 ronda.

### Decisão 2 — Portão PF 1.2: fechar o forward por amostra, não por PF

9 trades, todos XAUUSD, PF 0,875. O portão 1,2 **não é atingido** — mas o problema
maior é que 9 trades não provam nada. A leitura honesta é: **o forward é reprovado
por amostra, não por mérito**. Fechar como "reprovado por amostra" e **não** o
redeclarar como prova de PF.

### Decisão 3 — 14 FIAT fora da autoridade: sim, e a janela é 1 símbolo

Sem modelo publicado, a janela de 14 FIAT é uma janela de 15 símbolos cegos.
Redeclarar a janela com **XAUUSD** (único com modelo aprovado: MULTI_METALS) e
**manter os 14 FIAT fora da autoridade** até haver modelo publicado.

---

## 4. O que este contrato NÃO autoriza

- Não baixar `min_edge` (0,05) nem `MinAIConfidence` (60) nem `AIAuthorityMinScore` (75)
  sem decisão do DONO.
- Não tocar em `MaxRiskPerTradeUsd`, `RiskPercent`, `MaxRiskPerTradePercentCap`,
  `BlockWhenMinLotExceedsRiskCap`.
- Não tocar em `.chr`/`.tpl`/`DECLARADO.json`.
- Não recompilar o EA, não enviar ordens, não fazer push.

---

## 5. Dívida aberta (para o próximo agente)

1. **Qual variável `AIAuthorityMinScore` compara?** (NÃO VERIFICADO nesta sessão —
   leitura de 5 min pendente.) O input está declarado em `Config.mqh` com 75.0.
   Nos logs `SCORE` e `CONF` saem iguais (78.50/78.50 para XAUUSD; 39.00/39.00% para
   USDCZK), o que não distingue se a autoridade lê o score ou a confiança. Se lê o
   score, o portão efetivo é 75 e o alvo do ALFA sobe para 58,33 % (3-class) ou
   75 % (binário). **Fechar antes de qualquer decisão de piso.**
2. **`oneRDist` do cap** — ver 2.2, candidato 1.
3. **`MAX_RISK` vs `MIN_LOT`** — o bloco `MIN_LOT_EXCEEDS_RISK_CAP` só dispara quando
   `minL` já estoura o teto; não é o caso do 0.26 lot.
