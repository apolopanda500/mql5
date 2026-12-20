# P1.3639 - RECOMENDACAO DE ALFA (sincronizada em 13/11/2026 14:50)

> Pedido: DONO disse "P1.3639 recomendado sincronizado".
> Este documento e a recomendacao, com a evidencia que a sustenta.
> **Nada executado.** Nenhuma posicao fechada, nenhum actor desligado, nenhum
> parametro tocado, nada compilado.

---

## 1. A pergunta

Dois actores negociam a MESMA conta demo (113568614):

| Actor | Identificacao | Lote tipico | Rasto |
|---|---|---|---|
| EA XAU_AI_PRO | magic **2026001**, comment `XAU_AI_PRO` | 0,13 - 0,28 | `[START]`/`[RISK]`/`[TRADE]` no journal, SL+TP na ordem |
| Motor do app | magic **0**, comment `copilot auto` / `copilot validacao` / `validacao dry-run` / `exp modify` | 0,01 | sem magic, sem entrada no journal do EA |

## 2. RECOMENDACAO: fica o EA (magic 2026001). O motor do app sai.

Quatro razoes, todas medidas na historia de 13/11:

1. **O motor do app e invisivel a todas as guardas do EA.** Magic 0 significa que
   nao entra em `RealGuardCountUnarmedPositions`, nao entra no envelope de risco
   aberto, nao entra em `MaxOpenPositions`, nao entra no orcamento do dia. O EA
   mede 0 de exposicao enquanto o outro actor tem posicoes abertas.

2. **Contamina qualquer medicao.** Enquanto os dois correrem, PF, DD e
   expectativa lidos ao nivel da CONTA descrevem uma carteira de dois motores,
   nao o produto. O forward-gate le a conta. Um numero assim nao serve para
   decidir nem para declarar.

3. **O motor do app nao dispara so estrategia.** Na historia de hoje ha, com
   magic 0: `copilot validacao` (04:40), `validacao close` (04:43),
   `validacao dry-run` (04:41), `exp modify` (04:43), `copilot auto` (05:02 e
   05:18). Sao ordens de teste e de experiencia a cair na mesma conta que o
   forward mede.

4. **Assimetria de escala de 21x.** 0,01 contra 0,21-0,28. Hoje inofensiva;
   se o motor do app passar a dimensionar por risco, domina a conta de um dia
   para o outro e o EA passa a ser a minoria silenciosa.

**O que isto NAO e:** nao e conclusao de que o EA seja bom. Ver seccao 4.

**O que eu nao faço:** desligar o motor do app. E acto na app, fora da minha
zona e fora do terminal. So o DONO, ou o DELTA com ordem explicita.

## 3. Efeito colateral a declarar antes de qualquer leitura de resultado

A historia de 13/11 entre **04:40 e 10:52** esta contaminada por 9 posicoes de
magic 0 (7 de validacao + 2 `copilot auto`, total ~+0,28 USD). Qualquer PF/DD
calculado sobre esse intervalo mistura os dois motores. Ou se filtra por
`magic==2026001`, ou o numero nao vale.

---

## 4. O ACHADO QUE MANDA MAIS QUE O P1.3639

Somando **so** os trades do EA de hoje (magic 2026001, 18 posicoes fechadas):

```
bruto  = +63,09 USD
swaps  = -2,21 USD  (AUDUSD -1,92 | GBPUSD -0,29)
liquido ~ +60,88 USD
vitorias 14 | perdas 2 (-1,05 e -15,66) | planas 2 (0,00)
melhor trade  +9,03 USD
media vitoria +5,70 USD
media perda   +8,36 USD (nas 2 que houve)
```

Agora o que estava DECLARADO na entrada:

```
StopLossPoints   = 300  -> risco por trade = 64,05 USD (journal, 0,5% de 12 810,96)
TakeProfitPoints = 600  -> alvo em dinheiro ~126 USD num lote de 0,21
RR declarado     = 2,00
```

**Nenhum trade de hoje chegou perto do TP. O melhor ganhou 9,03 USD contra um
alvo de ~126 USD.** O sistema de saida corta a ~7% do alvo declarado.

Isto nao e defeito de calculo - e a escada a funcionar como esta configurada
(`Core/Config.mqh:439-442`): `LadderArmUsd=5.0`, `LadderLockUsd=1.0`,
`LadderLockTriggerUsd=7.0`, `LadderTpUsd=10.0`.

### A conta que importa

Com media de vitoria 5,70 USD e o stop a permitir -64,05 USD:

```
taxa de acerto de equilibrio = 64,05 / (64,05 + 5,70) = 91,8%
```

**O EA precisa de acertar ~92% das vezes so para empatar**, se um unico stop
cheio acontecer. Hoje acertou 14/16 = 87,5% e ainda ganhou - porque as duas
perdas foram pequenas (-1,05 e -15,66) e nao os -64 do stop. Um stop cheio
apaga **11 vitorias**.

O RR realizado hoje e ~0,09. O RR declarado e 2,00. O v1.2.209 (P1.3570) pos o
PISO e a ARMADURA para a escada nunca encurtar o TP abaixo do declarado - e o
`[RESUMO]` da posicao aberta ja mostra `alvo=31,24 USD` em vez dos 10,00. Mas
os fechos observados continuam a acontecer aos ~5 USD. **O piso corrigiu o
texto e o gatilho; nao mudou o resultado.** Isto precisa de medicao propria
antes de se concluir qualquer coisa sobre o motor.

**Nao toquei em nenhum destes valores** - sao parametros de saida e de risco.

---

## 5. O que eu preciso do DONO para seguir

1. **P1.3639 (esta recomendacao):** confirmar "fica o EA, sai o motor do app".
   A execucao e do DONO/DELTA, na app. Eu nao a fago.
2. **Compilar ou nao:** as duas correccoes da sessao de hoje (A1 *fail-closed* e
   o log de colisao de handle) continuam por escrever porque recompilar troca o
   MD5 do `.ex5` e obriga a redeclarar no mesmo acto (D-1).
3. **A escada:** decidir se `LadderArmUsd=5.0` contra um stop de 64 USD e o que
   se quer. Nao e bug; e uma escolha que hoje exige 92% de acerto.
