# PROPOSTA DELTA - P1.3840 - congelamento de versao para o G11

**Data:** 13/12/2026, cerca de 06:30 (hora local do posto). Servidor = local + 5 h.
**Autor:** DELTA (Agente 2).
**Natureza:** **proposta**. Nao e decisao, nao e declaracao, nao toca em codigo, configuracoes, graficos ou ordens. So o DONO pode declarar uma data de congelamento.
**Porque existe:** o P1.3837 mediu o `GATE_REAL` pela primeira vez em 16 dias e o P1.3839 provou a vivo o que faltava. Falta uma coisa que nenhum acto de codigo resolve: **tempo continuo no mesmo binario**.

---

## 1. O problema, em aritmetica

O criterio **G11** exige, com o binario final:

| Exigencia | Valor |
|---|---|
| Janela continua em demo | **720 h** (30 dias) |
| Trades fechados | >= 30 |
| Profit factor | >= 1,2 |
| Drawdown | <= 8 % |
| Violacoes de risco | **0** |

**Medido hoje**, pelas sete fontes e pelo journal (13/12 06:23 local):

| Facto | Numero |
|---|---|
| `[START]` nas ultimas 24 h | **46** (23 arranques, dois graficos) |
| Versoes distintas nessas 24 h | **12** (v1.2.321 -> v1.2.332) |
| Versao em voo | **v1.2.332 / 1.532** |
| `.ex5` em voo (medido pelo ALFA em P1.3839) | **1 355 180 B** md5 `8AF7292B94006C17A6D1D7D59AE3C6BD` |
| `.ex5` que o `LOCK_CODIGO.md` declara | 1 354 036 B md5 `FC6462A9035624ED56AE9F38EF9B5596` |
| Arranque actual | 01:45:58 -> **4 h 37 min** de uptime |
| Maior trecho continuo numa so versao, ja medido | **37,24 h** (v1.2.320) = **5,17 %** de 720 h |
| Cobertura acumulada da versao actual | 4,9 h = **0,68 %** |
| Trades do EA hoje (dia servidor 13/12) | **7** (6 perdas, 1 TP: -3,81 USD) |

**Conclusao:** o forward **nao esta lento, esta a ser reiniciado**. Ao ritmo medido de uma versao nova a cada ~4,2 h, os 720 h nunca chegam a 10 %. O que falta nao e codigo: e **um intervalo em que ninguem compile**.

**A boa noticia:** os 30 trades nao sao o obstaculo. A 7 trades/dia, 30 trades fazem-se em ~4,3 dias. O obstaculo e so o relogio.

---

## 2. O que este acto encontrou que tem de ser corrigido ANTES do T0

**2.1 O binario que corre nao e o que o LOCK declara.** `1 355 180 B / 8AF7292B` em voo contra `1 354 036 B / FC6462A9` declarado (P1.3839). Se o T0 for declarado sobre o declarado, o G11 mede o binario errado e a impressao digital nao vale. **Correccao: o `DECLARADO`/`LOCK` passa a citar o md5 medido (`8AF7292B...`), e o T0 cita esse md5, nao um nome de versao.**

**2.2 O `ai_floor.txt` esta a afrouxar o filtro de IA em 40 pontos.** Medido: ficheiro `MQL5\Files\XAU_AI_PRO\ai_floor.txt` = `30.0`, mtime **09/12/2026 22:37:18**, contra `AIAuthorityMinScore=70.00`. Journal: `[AI] PISO | valor=30.00 (override) | input AIAuthorityMinScore=70.00 | delta=-40.00 | direcao=AFROUXA | MinAIConfidence=35.00`. E o registo mostra que este piso **entra em decisoes reais**: `[AI] AUTORIDADE RECUSADA | score=45.80 | piso=30.00` (23:56:07) - com o piso de 70 o mesmo sinal teria sido recusado de outra maneira e a decisao seria outra.

**Facto decisivo medido neste acto:** as 6 linhas `[AI] PISO` aparecem **so** em torno dos `[START]` de 01:29 e 01:45 (01:29:42, 01:29:46, 01:36:01, 01:37:53, 01:46:01, 01:46:02). O ficheiro e lido **no `OnInit`**. Logo **corrigi-lo obriga a um reload** - nao e uma mudanca a quente, nao e de graca. Tem de ser feito **antes** do T0, ou aceite **para todo o T0**.

**2.3 `MinAIConfidence` divergente entre graficos.** O journal de hoje imprime `MinAIConfidence=35.00` nos dois. A divergencia antiga (30 BTC / 35 ETH) **nao se confirma hoje**; fica como divida a rever, nao como bloqueio.

---

## 3. A proposta

### 3.1 T0 (inicio da contagem)

**T0 = o primeiro `[START]` que ocorra depois de o DONO responder aos dois pontos da seccao 4.**
**Prazo proposto para a resposta: 13/12/2026 18:00 do servidor (13:00 local).**
Se nessa hora nao houver resposta, proponho **T0 = 13/12/2026 13:00 local**, com a configuracao que estiver no ar, sem mudar nada.

### 3.2 Binario a congelar

O que estiver anexado no T0, **identificado pelo md5 medido** (hoje: `8AF7292B94006C17A6D1D7D59AE3C6BD`, 1 355 180 B). Nome de versao (`v1.2.332`) e rotulo humano; o md5 e a prova.

### 3.3 Regra de excepcao - quando um build e permitido

Durante as 720 h, **so** se compila se o defeito cair numa destas tres classes, e com autorizacao escrita do DONO registada antes:

| Classe | Definicao | Exemplo |
|---|---|---|
| **E1** | Perda de dinheiro reprodutivel | SL pedido e nao aplicado, lote acima do calculado, alvo invertido |
| **E2** | Violacao de guarda de risco | vigia stopless nao corta, `MaxTotalRiskPercent` excedido |
| **E3** | Defeito que impede **medir** o G11 | contadores mudos, journal sem `[START]`, `.db` sem escrita |

Fora de E1/E2/E3: **nada compila, nada recarrega**. Notas, `IDS`, `LOCK`, `FORWARD` e documentacao continuam **livres** - escrever nao reinicia nada.

**Se houver excepcao:** o relogio **volta a zero** e o T0 e reescrito com a hora e o md5 novos. Assume-se o custo e declara-se. Nao se finge continuidade.

### 3.4 O que fica proibido durante as 720 h

- Compilar e publicar `.ex5` novo (salvo E1/E2/E3 acima).
- `chart_add_expert`, `chart_remove_expert`, `chart_apply_template`, `profile_apply` nos graficos do forward.
- `chart_set_symbol_period` e mudanca de timeframe nos graficos do forward.
- Alterar inputs nos graficos (inclui `AIAuthorityMinScore`, `MinAIConfidence`, `RiskCapPerTradeUsd`, `MaxDailyLossPercent`, `MaxDrawdownPercent`).
- Escrever ou apagar `ai_floor.txt`.
- Tocar em `MQL5\Experts\XAU_AI_PRO\` (fontes) sem janela de excepcao.

### 3.5 O que se mede (e como)

| Metrica | Como se mede | Meta |
|---|---|---|
| Continuidade | contagem de `[START]` no journal entre T0 e T0+720 h | **0** |
| Integridade do binario | md5 do `.ex5` em T0 e em T0+720 h | **igual** |
| Governanca dos modelos | sha256 dos 8 `meta.json` | **igual** |
| Trades | deals do `magic 2026001` fechados na janela | >= 30 |
| Profit factor | soma dos lucros / soma das perdas | >= 1,2 |
| Drawdown | (pico - equity)/pico | <= 8 % |
| Violacoes de risco | linhas de violacao no journal | **0** |

---

## 4. As duas decisoes que so o DONO pode tomar antes do T0

**(A) `ai_floor` = 30.0 ou 70.0?**
- *Se corrigir para 70* (ou apagar o ficheiro): mais selectivo, menos entradas, e **exige um reload agora** - o que e aceitavel porque o T0 ainda nao comecou. Recomendo esta via: o filtro declarado e 70, e medir 30 dias com um limite escondido de 30 e medir outra politica que nao a declarada.
- *Se mantiver 30*: o T0 mede a politica real, e o `DECLARADO` passa a dizer **piso 30**, para o numero nao mentir. Tambem e defensavel - mas tem de estar escrito.

**(B) Aceitar 30 dias com as dividas conhecidas congeladas dentro?**
`enterprise` inerte (0 linhas em tudo), `copilot` sem token (poll parado), `CopilotHubToken` em claro no `.chr`, linha endings mistos. Nenhuma destas toca em dinheiro nem bloqueia a medicao. Proponho **congelar com elas** e trata-las no fim dos 720 h.

---

## 5. O que a proposta NAO e

- **Nao e uma declaracao.** So o DONO declara T0. Eu proponho uma data e um metodo.
- **Nao torna nada verde.** G11 continua **VERMELHO** ate 720 h + 30 trades + PF + DD medidos. G9 continua **VERMELHO 1 de 3**.
- **Nao autoriza nada.** Nao reanexa, nao compila, nao muda input, nao coloca ordem.
- **Nao promete lucro.** Congelar a versao torna a **medicao** possivel; nao melhora a estrategia.

---

## 6. Riscos honestos da proposta

1. **30 dias sem corrigir nada e desconfortavel.** Se aparecer um defeito E1, o relogio volta a zero e perdem-se dias. E o preco de medir; a alternativa e nunca medir.
2. **Um EA parado tambem nao melhora.** Se o forward ficar 720 h sem trades (mercado morto), os 30 trades nao aparecem e o G11 falha por amostra, nao por tempo. Mitigacao: o criterio de 30 trades ja e independente; a 7 trades/dia o risco e baixo.
3. **O binario declarado tem de ser corrigido primeiro** (seccao 2.1), senao os 30 dias medem o alvo errado.
4. **O `ai_floor` decide-se antes, nao a meio.** Mudar a meio e mudar a politica a meio da medicao.

---

## 7. Pre-condicoes medidas para o T0

| # | Pre-condicao | Estado hoje 06:23 local |
|---|---|---|
| 1 | Dois graficos com o EA anexado | **sim** (BTCUSD e ETHUSD, M15) |
| 2 | Conta demo, hedging, `experts_trade_allowed` | **sim** (1302510369, XMGlobal-MT5 6) |
| 3 | Binario identificado por md5 medido | **sim** (`8AF7292B...`), mas **o LOCK diz outro** - corrigir |
| 4 | Sem posicao manual a bloquear simbolo | **sim** - a ETH manual fechou (P1.3839); `CanOpenPosition=false` desapareceu |
| 5 | `ai_floor` coerente com o declarado | **NAO** - 30.0 contra 70.0 (decisao 4.A) |
| 6 | Duas instancias a falar | **sim** - `[START]` de 01:45:58.601 e .902 |
| 7 | Posicao viva no momento da proposta | 1 (`2013800904`, BTCUSD buy 0.01, sem SL, +0.37) - nao impede o T0 |

---

## 8. Uma linha para o dono

> Os 30 dias nunca comecaram porque 12 versoes passaram em 24 h. Proponho **congelar o `8AF7292B...` (v1.2.332)** a partir do primeiro `[START]` depois da sua resposta, com tres excepcoes e mais nenhuma, e decidir **antes** se o piso de IA fica em 30 ou volta a 70.
