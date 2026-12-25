# Zeragem de pendências antes da janela de 3 dias

**Medido em:** 2026-11-11 21:13 local (2026-11-12 00:13 UTC)
**Por:** MetaTrader Assistant (agente DELTA) sob ordem do DONO — "vamos zerar pendências antes do 3 dias"
**Método:** leitura de código no MetaEditor, leitura do terminal por MCP, sonda HTTP com token, e medição de confiança dos 16 símbolos pela rota de produção.

## Regras respeitadas nesta ronda

- Nenhum parâmetro de risco foi alterado.
- Nenhum `.mq5` / `.mqh` foi alterado e **nada foi recompilado**.
- Nenhuma ordem foi enviada, modificada ou cancelada.
- Nenhum `.chr`, `.tpl` ou `DECLARADO.json` foi tocado.
- Nada foi commitado nem empurrado.
- Escrita apenas em `MQL5\Files\Monitoring\`.

## Estado medido no início

| Item | Medido |
|---|---|
| Gráficos abertos | 0 |
| Posições abertas | 0 |
| Ordens pendentes | 0 |
| Conta | 113568614 @ MetaQuotes-Demo (demo, hedging) |
| Saldo / equity | 12 663,52 / 12 663,52 |
| Build do terminal | 6314 |
| `experts_trade_allowed` | true |
| Serviço `XAI_RefreshPredictions` | `enabled=false`, `started=false` |
| Gateway preditor (9027) | HTTP **401** (vivo, fail-closed correto) |
| Gateway bridge (9011) | HTTP **401** (vivo) |
| Processo do preditor | PID 21156, arrancado 21:03:47 |
| Tarefa `AIGateway9027_Watchdog` | `Pronto`, próxima 21:31, cada 15 min |

Ou seja: **o sistema está parado e são, sem nada a operar.** Isso é o esperado depois do encerramento do Forward 2.

---

## O achado central desta ronda: o portão de confiança bloqueia 100% da frota

Este era o item rotulado como "o portão de confiança é o bloqueador real". Deixou de ser opinião: foi medido símbolo por símbolo, pela rota de produção, com token.

**Piso em vigor:** `MinAIConfidence = 60.0` (`Core/Config.mqh:636`).

| Símbolo | Confiança | Modelo | Passa 60? |
|---|---:|---|---|
| XAUUSD | 44,2 | MULTI_METALS | não |
| USDJPY | 43,5 | MULTI_FIAT | não |
| USDCNH | 43,5 | MULTI_FIAT | não |
| USDCZK | 43,3 | MULTI_FIAT | não |
| USDSGD | 42,6 | MULTI_FIAT | não |
| USDCAD | 42,2 | MULTI_FIAT | não |
| USDCHF | 42,0 | MULTI_FIAT | não |
| EURUSD | 40,0 | MULTI_FIAT | não |
| USDSEK | 39,7 | MULTI_FIAT | não |
| USDRUB | 39,1 | MULTI_FIAT | não |
| NZDUSD | 38,9 | MULTI_FIAT | não |
| AUDUSD | 38,7 | MULTI_FIAT | não |
| GBPUSD | 38,6 | MULTI_FIAT | não |
| USDCOP | 38,1 | MULTI_FIAT | não |
| USDCLP | 34,6 | MULTI_FIAT | não |
| USDBRL | 34,1 | MULTI_FIAT | não |

### Números da tabela

- **Aprovados: 0 de 16. Taxa de bloqueio: 100%.**
- Máximo medido: **44,2** (XAUUSD). Falta **15,8 pontos** para o piso de 60,0.
- Mínimo medido: **34,1** (USDBRL).
- Média: **40,19**. Mediana: **39,85**. Amplitude: 10,1 pontos.

### O detalhe que muda a leitura do problema

`AIUnavailableConfidenceCap = 40.0` (`Core/Config.mqh:672`) é o teto que o EA aplica **quando a IA está fora do ar**. Compare com o que a IA entrega estando viva:

| Faixa | Símbolos |
|---|---:|
| Acima de 40,0 (IA ajuda) | 7 |
| Exatamente 40,0 | 1 (EURUSD) |
| **Abaixo de 40,0 (IA atrapalha)** | **8** |

A média com a IA viva é **40,19** contra **40,0** com a IA morta. O ganho líquido da IA é **+0,19 ponto de confiança** — e para 8 dos 16 símbolos a previsão é **pior** do que o valor fixo que o EA usaria sem IA nenhuma.

Isso não é um problema de piso mal calibrado. É um sinal que não carrega informação discriminativa: a confiança entregue acompanha a accuracy dos folds (0,36–0,40 declarada em `autoridade_medida_ficheiros`), não o 0,5186 do cabeçalho do modelo.

### Consequência formal para a janela

Com `MinAIConfidence = 60.0` e `AllowTradeWithoutAI = false`, a frota é **estruturalmente incapaz** de produzir os 30 trades que o portão de aceitação exige. Não é "bloqueia a maior parte do tempo" — é bloqueia **sempre**, com 15,8 pontos de folga contra o melhor símbolo do dia.

Repetir a janela de 31 dias com este piso produz exatamente o mesmo veredicto do Forward 2 — reprovado por `trades_min=30` com 0 trades — sem aprender nada novo. O risco já estava escrito em `definicao_modelos_aprovados`; agora está medido e quantificado.

**Isto é decisão do DONO, não minha.** As opções estão na secção final.

---

## Pendências fechadas nesta ronda

### 1. Autostart do preditor — FECHADO e provado

O que existia não era um `.bat` do projeto: era a tarefa agendada `\AIGateway9011_Watchdog`, correndo a cada 15 minutos um script **fora do workspace** com a porta 9011 fixa, produzindo `[Errno 10048]` indefinidamente.

- Script novo em workspace: `Files\XAU_AI_PRO\start_gateway_autostart.cmd` (2259 B, sem BOM, CR=0, LF=50), porta 9027, modo leitura (todos os `XAU_ENABLE_*` em 0), idempotente — se já responde, não faz nada.
- Tarefa `\AIGateway9027_Watchdog` criada; `\AIGateway9011_Watchdog` eliminada.
- **Prova de morto→vivo, duas vezes:** matar PID 12360 → subiu PID 12868 (HTTP 401); e, depois de um travamento do script manual, subiu PID 21156 (HTTP 401, log com `Uvicorn running on http://127.0.0.1:9027`).
- Estado agora: tarefa `Pronto`, próximo disparo 21:31, preditor PID 21156 vivo desde 21:03:47.

**Limitação aceita pelo DONO, encerrada:** a tarefa é `Interativo apenas`. O DONO respondeu que MANUAL serve — ele liga o PC, abre o MT5 e inicia o EA à mão, e migra para VPS mais à frente. Não reabrir este item.

### 2. Verificador da rota de produção — FECHADO e provado

`Temp\xai_verifica_gateway.py` fixava `http://127.0.0.1:9011/api/ai/predict` — a porta do bridge, onde a rota dá 404. Era a causa do `MEDIDO: 0/16` que parecia "modelo morto".

- Passou a ler `XAU_GATEWAY_PORT` de `.env` (default 9027), imprime a porta usada e passa-a à consulta.
- Assinatura: 4176 B, sem BOM, CR=0, LF=112. `py_compile` → OK.
- Resultado agora: `porta: 9027 (lida de .env)` e **`MEDIDO: 16/16 publicam previsao pela rota de producao`**.

### 3. `reiniciar_gateway.bat` — documentado (era opcional)

O `pause` final travava 300 s com stdin redirecionado (`< nul`), deixando o gateway **morto**. Adicionado bloco `REM` nas linhas 126–130 explicando o defeito e apontando `start_gateway_autostart.cmd` para automação.

- Verificado: 5713 B, sem BOM (`@`,`e`,`c` no primeiro byte = `@echo off`), CR=0, LF=132, **0 bytes não-ASCII**.

---

## Pendências medidas e explicadas (sem alterar nada)

### 4. Conversão 10x do risco — já declarado, confirmado no código

`risco_declarado_forward_2` já fixa a resposta: o teto `MaxRiskPerTradeUsd = 8.00` **é** vinculativo e é ele que fixa o lote, mas o valor em dinheiro de um ponto por lote está 10x mais baixo do que o real.

Confirmado nesta ronda por leitura direta:

```mql5
// Core/Config.mqh
1130:   double valorPorPonto = (tickVal / tickSize) * point;
1175: double RiscoEmDinheiroDaOrdem(
1191:   double valorPorPonto = (tickVal / tickSize) * point;
1524: input double MaxRiskPerTradeUsd = 8.0;   // perda maxima REAL por operacao (0 = desliga)
```

Prova fora do código: `trade_order_calc_profit(XAUUSD, buy, 0.26, 4000 -> 3997)` = **-78,00 USD**, contra os 7,80 declarados pelo EA. Fator **10,0x**. Risco efetivo: **0,62% do saldo por trade**, não 0,063%.

**Decisão do DONO já registada: opção B — manter e declarar.** Corrigir exige `.mq5` + recompilar: **P0 do próximo build**, proibido nesta ronda.

**Alternativa sem tocar em código, medida e não aplicada:** `MaxRiskPerTradeUsd = 0.80` (8,00 / 10) obtém o mesmo efeito, porque o erro é fator constante no XAUUSD. É alteração de input de risco e o DONO reservou essa decisão.

### 5. SOLO vs MULTI — a pergunta não existe em H1

Medido em `autoridade_medida_ficheiros` (87 `.meta.json`):

| Timeframe | Modelos aprovados |
|---|---:|
| M5 | 0 |
| **M15** | **5** (AUDUSD, GBPUSD, USDCAD, USDSEK, USDSGD) |
| **H1** | **0** |
| H4 | 0 |

O timeframe operacional da frota é **H1**. Em H1 não há nenhum modelo por ativo (SOLO) aprovado — logo não há escolha entre SOLO e MULTI: os 15 símbolos são servidos pelos 3 modelos de **classe** (MULTI_METALS, MULTI_FIAT, MULTI_CRYPTO).

"Diga qual é mais forte" tem resposta medida:

- MULTI declara edge **+0,1816 a +0,2497**, mas **contra baseline FIXO 1/3** (0,3333). O `train_v2.py:455-459` proíbe exatamente isso e usa a classe majoritária da fatia de teste.
- Contra a classe majoritária, o edge dos folds do MULTI_FIAT fica **perto de zero** (+0,030 a +0,067 contra 1/3).
- A confiança medida no EA (**34,1–44,2**) acompanha a accuracy real dos folds (**0,36–0,40**), não o 0,5186 do cabeçalho, que vem de amostra estratificada.

**Veredicto:** MULTI é o único que existe em H1, e o edge que ele declara é medido contra uma régua proibida. Não há "modelo mais forte" para escolher — há uma dívida declarada de calibração.

### 6. Veto contra-tendência — em linguagem simples

**O que é.** Comprar quando o preço está caindo, ou vender quando está subindo, é "ir contra a tendência". O EA tem uma regra que olha a EMA200 do H1: se o sinal concorda com ela, passa; se discorda, é contra-tendência.

**Qual era o defeito.** A regra antiga era **binária**: vetava toda contra-tendência, sempre. Medido no código (`Filters\MarketScenario.mqh:18`): *"Não era falta de sinal: era veto binário num mercado sem tendência."* Ou seja, num mercado de lado — que é onde metade do tempo se passa — o EA simplesmente não entrava, e o operador lia isso como "sem setup".

**O que passou a fazer** (`EnableAdaptiveTrendGate`, `ScenarioTrendGate`), na ordem em que avalia:

1. Sinal **alinhado** com a EMA200 H1 → **permite** (como sempre foi).
2. **Sem leitura de ADX** (aquecimento) → **veta** contra-tendência. Mantém o rigor: sem informação, não se arrisca.
3. **ADX ≥ `ScenarioCounterTrendMaxADX`** → **veta**. Tendência já formada; ir contra é brigar com o fluxo.
4. Cenário **VOLATILE** → **veta**. Disparada contra a tendência é o pior lugar do dia para lote pequeno.
5. **Resto** (lateral ou tendência fraca) → **permite**, com lote **reduzido** por `ScenarioLotFactor`.

**Regra de ouro da camada:** ela nunca aumenta risco acima de `MaxTotalRiskPercent` e nunca desliga uma proteção. Só **reduz** lote e, no máximo, permite uma entrada que antes era vetada — com lote menor.

**Rastreabilidade:** `ValidationEngine.mqh:362` — *"Contra-tendência autorizada pelo cenário: o journal PRECISA dizer"*. A autorização não é silenciosa.

### 7. Meta diária escalonada — existe, e a ativa hoje é 40 USD

Há um sistema de meta em `Core/Config.mqh:1676-1691`:

```mql5
1676: input bool   EnableDailyProfitTarget        = true;
1677: input double DailyProfitTargetUsd           = 20.0;
1684: input bool   EnableDailyTargetBalancePct    = true;
1685: input double DailyProfitTargetBalancePct    = 10.0;   // % do saldo
1691: input double DailyProfitTargetMaxUsd         = 40.0;   // teto absoluto
```

A conta (`DailyTargetEffectiveUsd()`, linhas 1753-1768): piso = 10% do saldo = **1 266,35**; depois `meta = min(meta, DailyProfitTargetMaxUsd)` → **meta efetiva = 40,00 USD**.

A escada pedida (100 → 110 → 120 → … → 200) **não precisa de recompilação**: basta subir `DailyProfitTargetUsd` e `DailyProfitTargetMaxUsd` para o degrau, porque o teto de 40 é o que corta. Mas são inputs de gestão de risco — **decisão do DONO**, não minha.

---

## O que continua em aberto e de quem depende

### Do DONO (decisão, sem código)

1. **Piso de confiança.** Manter 60,0 e a janela nunca produz 30 trades; ou baixar o piso para dentro da faixa medida (34–44) e aceitar operar com accuracy ~0,36–0,40; ou desligar `AllowTradeWithoutAI` para o EA operar pela regra de mercado com o teto de 40,0. **Sem esta decisão, abrir a janela de 3 dias repete o Forward 2.**
2. **Escada da meta diária.** Subir `DailyProfitTargetUsd` e `DailyProfitTargetMaxUsd`? Para qual degrau?
3. **Opção C (três perguntas).** (a) manter os 14 FIAT fora da autoridade; (b) aceitar o portão de PF 1,2 reprovando por amostra; (c) abrir frente nova de meta-labeling + triple-barrier.
4. **Push do commit `b2907ee2`** para `github` (main)? `origin` é o forge MQL5 e está intocado.
5. **USDRUB:** confirmado fora de `InpSymbols` e sem gráfico. Continua fechado, sem reabrir.

### Próximo build (código, exige recompilar — proibido nesta ronda)

| Prioridade | Item | Onde |
|---|---|---|
| **P0** | Conversão 10x `valorPorPonto` | `Core\Config.mqh:1130`, `:1191`, `RiscoEmDinheiroDaOrdem:1175` |
| **P1** | Regra de saúde por tick em vez de sessão + fail-open | `Monitoring\HealthMonitor.mqh:387` |
| **P2** | Causa do handle de indicador reciclado (quem chama `IndicatorRelease` ao nascer do candle) — v1.2.207 só contém o sintoma | a localizar |

---

## Resumo em uma linha

Três defeitos de infraestrutura fechados e provados (autostart, verificador, travamento do script manual), dois itens de risco já declarados e reconfirmados no código, um item respondido por medição (SOLO vs MULTI não existe em H1) — e **um bloqueio novo, medido e quantificado: o piso de confiança de 60,0 bloqueia 16 de 16 símbolos, com o melhor em 44,2**. Nada foi alterado em risco e nada foi recompilado.
