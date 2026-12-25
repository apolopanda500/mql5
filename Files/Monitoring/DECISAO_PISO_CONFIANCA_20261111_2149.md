# Decisão do DONO: piso de confiança (opção b)

**Decidido em:** 2026-11-11 21:49 local
**Por:** DONO — resposta "b" à pergunta de 21:13
**Registado por:** MetaTrader Assistant (agente DELTA)
**Escopo da escrita:** apenas `MQL5\Files\Monitoring\`. Nenhum `.mq5`/`.mqh` alterado, nada recompilado, nenhuma ordem, nenhum `.chr`/`.tpl` tocado.

---

## O que foi decidido

**Opção (b): baixar `MinAIConfidence` para dentro da faixa medida (34–44) e operar** com a accuracy real do modelo (~0,36–0,40), em vez de manter o piso de 60,0 que bloqueava 16 de 16 símbolos.

## O número: `MinAIConfidence = 40.0`

O valor de 40,0 não foi escolhido por caber na faixa. Foi escolhido porque tem um significado independente da medição de hoje:

> `AIUnavailableConfidenceCap = 40.0` (`Core/Config.mqh:672`) é o valor que o EA aplica **quando a IA está fora do ar**.

Ao pôr o piso exatamente em 40,0, a regra passa a dizer: *só opera quando a IA entrega algo melhor do que operar sem IA nenhuma*. É a única linha da faixa que tem justificação própria e não é ajuste ao dado do dia.

### Por que não os vizinhos

| Piso | Significado | Problema |
|---|---|---|
| 60,0 (atual) | — | Bloqueia 16/16. Foi o que reprovou o Forward 2 com 0 trades |
| 43,33 | Alvo ALFA declarado (acaso 3 classes 33,33 + 10) | Defensável, mas XAUUSD passa com margem de **0,87 ponto** no snapshot das 21:13 — margem de ruído |
| **40,0** | **Igual ao cap sem IA** | **Escolhido** |
| ≤ 34,1 | — | **Aprova 16/16: o portão deixa de existir.** Seria a opção (c) disfarçada de (b) |

O aviso da última linha é o mais importante desta folha: qualquer piso em 34,1 ou abaixo aprova a frota inteira, e um portão que aprova tudo não é um portão mais permissivo — é a ausência dele.

## Evidência: dois snapshots, 36 minutos de intervalo

A distribuição mexe. Medir uma vez e fixar seria fixar ruído.

| Símbolo | 21:13 | 21:49 |
|---|---:|---:|
| XAUUSD | 44,2 | **48,3** |
| USDCZK | 43,3 | 43,1 |
| USDJPY | 43,5 | 42,0 |
| USDCNH | 43,5 | 41,7 |
| USDSGD | 42,6 | 42,0 |
| USDCAD | 42,2 | 42,8 |
| USDSEK | 39,7 | 41,5 |
| USDCHF | 42,0 | 41,2 |
| EURUSD | 40,0 | 41,7 |
| USDCOP | 38,1 | 38,1 |
| USDRUB | 39,1 | 39,1 |
| GBPUSD | 38,6 | 39,3 |
| NZDUSD | 38,9 | 37,8 |
| AUDUSD | 38,7 | 38,0 |
| USDCLP | 34,6 | 34,6 |
| USDBRL | 34,1 | 34,1 |

### Taxa de aprovação por piso candidato

| Piso | 21:13 | 21:49 |
|---|---:|---:|
| 60,00 | 0/16 (0,0%) | 0/16 (0,0%) |
| 48,30 | 0/16 (0,0%) | 1/16 (6,2%) |
| 45,00 | 0/16 (0,0%) | 1/16 (6,2%) |
| 44,00 | 1/16 (6,2%) | 1/16 (6,2%) |
| 43,33 | 3/16 (18,8%) | 1/16 (6,2%) |
| 42,00 | 7/16 (43,8%) | 5/16 (31,2%) |
| 41,00 | 7/16 (43,8%) | 9/16 (56,2%) |
| **40,00** | **8/16 (50,0%)** | **9/16 (56,2%)** |
| 38,00 | 14/16 (87,5%) | 13/16 (81,2%) |
| 36,00 | 14/16 (87,5%) | 14/16 (87,5%) |
| 34,10 | 16/16 (100%) | 16/16 (100%) |

Em 40,00 o portão continua a ser um portão: barra aproximadamente **metade** das observações. Não é permissivo a ponto de ser decorativo, nem apertado a ponto de paralisar.

## O que isto muda para a janela

O Forward 2 é **um símbolo, XAUUSD** (`frota.total = 1`, perfil `FWD1_15CH_20261111`). A taxa de frota acima é informativa; o que decide é o único símbolo que opera.

No piso 40,0, o XAUUSD tem folga de **+4,2** e **+8,3** pontos nos dois snapshots. Com piso 43,33 a folga cai para +0,87 e +4,97. Com piso 44,0 ele **não teria entrado** no snapshot das 21:13.

Ou seja: 40,0 é o piso que faz o único símbolo operado entrar de forma **estável**, e não por sorte de um snapshot.

## O que o piso NÃO resolve

O portão de confiança é **necessário mas não suficiente**. Ainda faltam, e todos continuam em vigor:

- `MinMarketScoreNoAI = 45.0` — nota de mercado mínima.
- Alinhamento com a EMA200 do H1 (gate de tendência adaptativo).
- `MinRewardRatio = 0.55`, `MaxSpreadPct = 0.6`, `StopLossPoints = 300`.
- Teto de risco por operação com o defeito 10x **declarado** (`risco_declarado_forward_2`): risco real de **0,62% do saldo por trade**, não 0,063%.
- Teto diário efetivo e o gate de perda.

Baixar o piso abre a porta da IA. Não promete entrada: promete que a IA deixa de ser o motivo da recusa.

## Como aplicar — e por que não fui eu que apliquei

`MinAIConfidence` é um `input` declarado em `Core/Config.mqh:636`. Alterar o **default** exige editar `.mqh` e **recompilar** — proibido nesta ronda por ordem do DONO.

Restam dois caminhos, ambos fora da minha autoridade:

**Caminho 1 — próximo build (preferido, permanente).**
`Core/Config.mqh:636`: `input double MinAIConfidence = 60.0;` → `= 40.0;` e recompilar. Passa a valer para qualquer gráfico novo, sem depender de memória de input.

**Caminho 2 — agora, sem recompilar, à mão.**
Ao anexar o EA no gráfico XAUUSD H1, abrir as propriedades e pôr `MinAIConfidence = 40.0`. O input fica gravado no `.chr` do gráfico. **Não reanexar com "Redefinir"**, que devolve o default de 60,0.

Enquanto um dos dois não for feito, **o piso em vigor continua 60,0** e a frota continua bloqueada. A decisão está tomada e registada; a aplicação está pendente.

## Declaração de integridade

- `Core/Config.mqh` **não** foi alterado: linha 636 continua `MinAIConfidence = 60.0`.
- Nada foi recompilado (`XAU_AI_PRO.ex5` com data de 11/11/2026 20:55:42).
- Nenhum gráfico foi aberto e nenhum EA foi anexado.
- Nenhuma ordem enviada, modificada ou cancelada.
- Nenhum parâmetro de risco foi tocado: `RiskPercent=0.5`, `MaxRiskPerTradeUsd=8.0`, `MaxDailyLossPercent=3.0`, `MaxDrawdownPercent`, `StopLossPoints=300` — todos como estavam.
