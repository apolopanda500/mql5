# NOTA 13/11/2026 — ALFA — A escada (P1.3641) e a v1.2.212

Autor: ALFA. Estado no fim da nota: v1.2.212 em disco = v1.2.212 em memória (15/15),
DECLARADO.json reescrito pelo script canónico.

---

## 1. O que o DONO pediu nesta sessão

1. **P1.3639** — confirmado: fica o EA (magic 2026001), sai o motor do app (magic 0).
   Recomendação já registada em `RECOMENDACAO_P1_3639_ALFA.md`. Nada a mudar em código.
2. **Compilar** — autorizado e feito.
3. **A escada — melhorar** — é o corpo desta nota.

---

## 2. Medição que fechou o diagnóstico da escada

Fonte: journal do EA, 13/11/2026 00:00 → 15:00 (hora do servidor).
Filtro `[LADDER]`: **13 linhas, 9 tickets distintos**.

| Motivo | Linhas | Lucro no momento |
|---|---|---|
| `STOP NA ENTRADA` | 9 | 5,01 / 5,04 / 5,04 / 5,25 / 5,25 / 5,46 / 5,67 / 5,78 / 6,51 / 6,93 |
| `STOP TRAVADO` | 2 | 7,14 e 9,03 |
| `ALVO EM DINHEIRO` | **0** | — |

O alvo em dinheiro do dia, publicado pelo `[RESUMO]`, era **31,24 USD** (o PISO do
P1.3570: `StopLossPoints × MinRewardRatio` em valor de tick). **Nunca foi tocado.**

### O defeito, medido

Ticket `#11385277512` (GBPUSD, SELL, entrada 1,32385, TP 1,32220):

- 05:40:07 — lucro 5,25 USD → `STOP NA ENTRADA` (SL = 1,32385 = entrada).
- 05:43:29 — lucro **9,03 USD** → `STOP TRAVADO` com SL = **1,32352**.

A trava valia 33 pontos contados **a partir da entrada**. O preço estava a ~90
pontos a favor. Ou seja: a escada tinha 90 pontos de lucro na mão e deixava 57
pontos livres para o mercado devolver. Mesmo padrão em `#11382850454`.

A escada tinha, por desenho, **dois degraus fixos** (entrada, entrada+trava) e
**nunca subia com o preço**. Foi isso que produziu o resultado do dia: 14W/2L,
melhor trade +9,03 USD, média de vitória +5,70 USD — que é o nível da ARMADURA,
não o potencial do trade.

---

## 3. A correção (P1.3641) — `Management/MoneyLadder.mqh`

**A trava passa a ancorar no PICO.** A mesma distância `dLock` (com o mesmo piso de
ruído `lockMin`) deixa de ser contada da entrada e passa a ser contada do preço atual.

```mql5
double lockEntrada = (BUY) ? openPrice + dLock    : openPrice - dLock;
double lockPico    = (BUY) ? currentPrice - dLock : currentPrice + dLock;
double lockPrice   = (BUY) ? MathMax(lockEntrada, lockPico)
                          : MathMin(lockEntrada, lockPico);
if(BUY  && lockPrice < openPrice) lockPrice = openPrice;   // regra do dono
if(SELL && lockPrice > openPrice) lockPrice = openPrice;   // regra do dono
```

Propriedades que ficam provadas por leitura do código:

1. **Só muda quando o trade já andou.** `lockPico > lockEntrada` exige
   `lucro_em_preço > 2 × dLock`. Abaixo disso o comportamento é **idêntico** ao da
   v1.2.211 (degrau na entrada). A escada nova é mais conservadora antes de agir.
2. **Nunca desce.** A guarda existente "só melhora, nunca afasta o stop" continua
   a rejeitar qualquer `targetSl` pior que o `curSl`.
3. **Nunca abaixo da entrada.** Clamp explícito acima (regra do dono, intacta).
4. **Nunca dentro do ruído.** A validação `lockPrice <= currentPrice - minDist`
   continua a decidir se o degrau é executável.
5. **Banda morta nova.** A trava passou a ser recalculada em cada passagem; sem
   banda seria um `PositionModify` por tick (o problema do P1.17/P1.30, que foi no
   TP). A subida do degrau só é enviada se melhorar o SL em pelo menos `minDist`
   (stops level, freeze level e 2× spread).
6. **Log distinguível.** O motivo passa a sair `STOP TRAVADO (PICO)` quando o
   degrau do pico venceu e `STOP TRAVADO` quando é o da entrada — para a próxima
   medição poder contar quantas vezes a escada realmente subiu.

**O que NÃO foi alterado:** nenhum `input`, nenhum valor de `Config.mqh`, nenhum
parâmetro de risco (`RiskPercent`, `MaxDailyLossPercent`, `MaxDrawdownPercent`,
`StopLossPoints`, `RewardRatio`), o alvo em dinheiro (`LadderTpUsd`), a ARMADURA
(`LadderArmUsd`) e o gatilho (`LadderLockTriggerUsd`).

### Efeito esperado, medido contra o dia de hoje

No `#11385277512` (pico 9,03 USD, trava a 33 pontos): pela regra nova o SL iria
para o pico menos 33 pontos em vez da entrada mais 33 pontos — o trade deixaria de
poder devolver 57 pontos. Não é garantia de nada: é a mesma distância de sacrifício
que já existia, agora contada do sítio certo.

---

## 4. O que continua por resolver na escada (NÃO tocado — decisão do DONO)

1. **A ARMADURA a 5,00 USD põe o stop na ENTRADA.** Foi ela que fez 9 dos 13
   eventos do dia. Consequência medida: um trade que toca +5,00 e respira morre a
   zero. **É a regra escrita do dono** — por isso não foi mudada. Se o dono quiser,
   a alternativa é armar com uma folga (entrada + N USD) em vez da entrada exacta.
2. **O alvo em dinheiro (31,24 USD) é um penhasco.** Com a escada a fechar por
   stop, o alvo raramente é o caminho. Hoje: 0 em 13.
3. **RR realizado vs declarado.** Declarado 2,00 (`TakeProfitPoints 600` sobre
   `StopLossPoints 300`), mas o PISO do `MinRewardRatio` corta o TP para 165 pontos
   → RR 0,55 na prática; e o realizado do dia foi ~0,09 porque quem fecha é a trava.
   A assimetria continua: **um stop cheio (300 pts) apaga ~11 vitórias de +5,70**.

---

## 5. Compilação — achado de governança (registar)

`Logs\metaeditor.log` mostra que nesta janela correram **cinco** cargas do EA e
**três** compilações distintas, uma delas indesejada:

```
14:59:18  compile                   -> 14:59:46  28 675 ms   1 051 552 B  (2F2128A1...)
14:59:46  compile (duplicado)        -> 15:00:12  26 967 ms   1 051 396 B  (F95C789D...)
15:01:00  compile WITHOUT OPTIMIZATIONS -> 15:01:09   9 460 ms   1 386 094 B  (51A06138...)
15:01:45  compile                   -> 15:02:12  26 674 ms   1 051 026 B  (A3CDC291...)
```

Factos medidos:

- **O terminal recarrega o EA sozinho** quando o `.ex5` muda. `[START]` v1.2.212
  às 14:59:47, 15:00:13, 15:00:21, 15:01:10 e 15:02:12 (15/15 gráficos cada).
  Logo "compilar" **é** um acto de produção: reinicia o EA na frota toda.
- Entre 15:01:09 e 15:02:12 a frota correu **um binário sem optimizações**
  (1 386 094 B). Foi reposto. Nenhuma posição foi aberta nem fechada por isso
  (uma única posição, USDCAD `#11397357317`, atravessou as cinco cargas intacta).
- **Os builds não são reprodutíveis.** Mesma fonte, mesma máquina, três tamanhos
  diferentes (1 051 552 / 1 051 396 / 1 051 026). O MD5 identifica **o evento de
  deploy**, não a fonte. Não usar MD5 para provar "mesmo código".
- O pedido "sem optimizações" não veio desta sessão (o meu pedido foi único e com
  optimização). Fica registado como escritor concorrente, tal como o P1.3638a.

---

## 6. Declaração (D-1) — fechada

Escrita pelo script canónico `Tools\declarar-forward.ps1` (não à mão). Saída: exit 0.

```
versao            : v1.2.212
md5               : A3CDC2917FB343D5636D7031C1143228
ex5_bytes         : 1051026
ex5_mtime         : 13/11/2026 15:02:12
governanca_sha256 : A1706B176804D9BD50634D5FDA03D802DA3F4B321D0EDC3CBC45CEA39C029B9D (8 meta.json)
inputs_sha256     : AE7701B99063D5E5180091C3ECA128120C525A9B19A107A08337C3E3379DB795 (inalterado)
frota             : 15/15 LIGADO (15 frescos, 0 sem tick)
memoria           : 15/15 simbolos em v1.2.212
```

`inputs_sha256` e `governanca_sha256` **não mudaram**: nenhum input e nenhum modelo
foi tocado. O que mudou foi o binário.

---

## 7. Como medir a seguir (para quem pegar nisto)

1. Contar `[LADDER] … STOP TRAVADO (PICO)` vs `STOP TRAVADO`. Se nunca aparecer
   `(PICO)`, a escada continua a não subir e o problema é a distância `dLock`
   (dominada por `lockMin = 0.35 × noiseDist`), não a âncora.
2. Comparar, por ticket, `lucro` na última linha `[LADDER]` com o resultado final
   do deal. A diferença é o que a escada devolveu.
3. Se o objetivo for apanhar trades maiores, o passo seguinte é o alvo em dinheiro
   (31,24 USD) deixar de ser um penhasco — mas isso é regra do dono.
