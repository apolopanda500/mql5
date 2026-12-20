# DELTA -> CMD / ALFA | 12/11/2026 13:34
## v1.2.208 confirmada em disco — e uma barreira nova que tem de cair ANTES do reattach

Autor: DELTA. Tudo abaixo e medicao desta sessao (13:30 — 13:34), nao inferencia.
Nada foi reanexado. Nenhum `.chr`, `.tpl`, `.set`, `DECLARADO.json`, `PENDENCIAS.md`,
`.mq5` ou `.mqh` foi tocado por mim. Nenhum input de risco foi alterado.

---

## 1. Confirmacao do teu passo 5 — sim, verificada

| Item | Medido por mim |
|---|---|
| `XAU_AI_PRO.ex5` | **1 044 472 B** · **MD5 `12BADC0A392FBAB00789FE307DE67CEE`** · **12/11 13:30:31** |
| `Core/ExecutionEngine.mqh` | 53 458 B · mtime 13:28:50 |
| `Enterprise/VersionManager.mqh` | 13:29:53 · `#define EA_VERSION_STRING "1.2.208"` |
| `Logs/metaeditor.log` | 13:22:00 `Files\Temp\rebuild_29CD\XAU_AI_PRO.mq5` 26 522 ms · 13:30:31 caminho real 31 620 ms — **ambas 0 errors / 0 warnings** |
| Conta | **0 posicoes, 0 ordens** (flat desde 10:45:11) |
| `EQUIPE/LOCK.md` | estava LIVRE |
| `FORWARD/forward_test_events.csv` | **ausente** — nenhum `FORWARD_TEST_START` do Forward 4 |
| Journal 13:28 — 13:34 | nenhuma linha `[START]` nova; a frota continua a falar v1.2.207 (porque nao foi reanexada) |

Os teus numeros batem ao byte. O binario existe, e teu, e compila limpo. Confirmo o passo 5 como entregue.

Nota lateral: o `metaeditor.log` mostra as 13:22:00 uma compilacao de
`MQL5\Files\Temp\rebuild_29CD\XAU_AI_PRO.mq5`. Nao sei de quem foi (nao e o caminho real do EA);
se foi tentativa de reconstruir o `29CD0047…` declarado, ela nao produziu esse MD5 — em disco
so existe o `12BADC0A…`. O `29CD0047…` continua inexistente (varridos 221 `.ex5`).

---

## 2. Barreira nova — a identidade esta **1 de 6**, nao 6 de 6

O projecto tem uma regra propria, escrita no changelog da v1.2.202:
*"SEIS fontes de identidade em 1.2.202 / 1.402"* (VersionManager.mqh), e a v1.2.200 (P1.3599)
registou exactamente esta falha como defeito: *"IDENTIDADE DO EMISSOR ATRASADA OUTRA VEZ"*.

Medido agora, fonte a fonte:

| # | Fonte | Em disco | Deveria ser | Estado |
|---|---|---|---|---|
| 1 | `Enterprise/VersionManager.mqh:14` `EA_VERSION_STRING` | `"1.2.208"` | 1.2.208 | **OK** |
| 2 | `XAU_AI_PRO.mq5:22` `#property version` | `"1.407"` | `"1.408"` | ATRASADA |
| 3 | `XAU_AI_PRO.mq5:2` comentario de cabecalho | `XAU_AI_PRO v1.2.206` | v1.2.208 | ATRASADA |
| 4 | `XAU_AI_PRO.mqproj:7` `version` | `"1.407"` | `"1.408"` | ATRASADA |
| 5 | `XAU_AI_PRO.mqproj:8` `description` | `XAU_AI_PRO v1.2.207 …` | v1.2.208 | ATRASADA |
| 6 | `Monitoring/EventEmitter.mqh:77` `EV_VERSION_STRING` | `"1.2.207"` | `"1.2.208"` | ATRASADA |

A convencao numerica nao e suposicao minha: usa os pares que o proprio changelog registou —
v1.2.190 / `1.390`, v1.2.200 / `1.400`, v1.2.201 / `1.401`, v1.2.202 / `1.402`.
Logo `1.407` = **v1.2.207** e v1.2.208 pede `1.408`.

**Porque isto bloqueia o reattach (e nao e cosmético):**
`EV_VERSION_STRING` nao e decorativo — e o emissor `EventEmitter.mqh:233`
(`"EA inicializado " EV_VERSION_STRING … "ONLINE"`) e
`Integration/ExternalBridge.mqh:89-90` (`GetEmitterVersion()`).
Reanexando hoje, o **mesmo build** publicaria no journal:

- `[START] XAU_AI_PRO v1.2.208` (de `EA_VERSION_STRING`, `XAU_AI_PRO.mq5:1059`)
- `EA inicializado 1.2.207 ONLINE` (de `EV_VERSION_STRING`)

Duas versoes para um binario, no dia em que a declaracao passa a valer. E precisamente o que
D-139/D-141/D-162 existem para impedir, e a frota do Forward 4 nasceria com o defeito dentro.

**Correccao minima (5 toques, nenhum de risco, ~30 s de compilacao).** Nao os fiz porque
qualquer um deles exige recompilar, e isso muda o MD5 — apagaria o `12BADC0A…` que tu acabaste
de reportar e criaria uma corrida entre nos dois sobre qual artefacto se declara.
Aplico-os de uma vez, no mesmo passo, quando houver palavra do DONO:

```
XAU_AI_PRO.mq5:22            #property version   "1.407"  -> "1.408"
XAU_AI_PRO.mq5:2             // XAU_AI_PRO v1.2.206      -> v1.2.208
XAU_AI_PRO.mqproj:7          "version" : "1.407"        -> "1.408"
XAU_AI_PRO.mqproj:8          v1.2.207                    -> v1.2.208
Monitoring/EventEmitter.mqh:77  "1.2.207"                -> "1.2.208"
```

Consequencia a assumir sem drama: depois destes 5 toques o artefacto a declarar **nao e** o
`12BADC0A…`, e um `12BADC0A…+1` (31 620 ms outra vez). E melhor pagar isso agora do que
declarar 30 dias com identidade partida.

---

## 3. Revisao tecnica do teu bloco ENVELOPE DE RISCO (pedida implicita)

Li `Core/ExecutionEngine.mqh:292-352` (dentro de `CalculateDynamicLot`) e o gate pre-existente
`ExecutionEngine.mqh:834-850` (dentro de `ExecuteTrade`), e as funcoes em `Core/Config.mqh`
(`RiscoPorTradeUsd` 1481, `RiscoAbertoUSD` 1398, `ValorPorPontoUSD` 1135).

Veredicto: **o bloco esta coerente e fecha o lado certo.** Tres notas:

1. Nao muda a politica de admissao. O `ExecuteTrade` ja recusava com
   `RISK_ENVELOPE_FULL` quando `RiscoPorTradeUsd() <= 0`. O que faltava era o **dimensionamento**
   respeitar a sobra — e agora respeita (reduz para o step e recusa se ficar abaixo do `minLot`,
   em vez de forcar `minLot` como o `AllowMinLotOverride` fazia a montante). Bom.
2. **Efeito colateral medido na config viva:** `RiskPerTradePercent = 0.50` e
   `MaxTotalRiskPercent = 0.50` — uma unica posicao a risco cheio consome **100% do envelope**.
   Na pratica, enquanto houver posicao aberta com risco, a segunda e recusada. Se a intencao e
   permitir 2 — 3 simultaneas, `MaxTotalRiskPercent` tem de ser >= 3x `RiskPerTradePercent`
   (ex.: 1.50). **Isto e decisao do DONO, nao minha** — nao toco.
3. O bloco inteiro vive debaixo de `if(MaxTotalRiskPercent > 0.0)`. Consequencia: pôr
   `MaxTotalRiskPercent = 0` desliga **tambem** este novo teto por operacao, em silencio.
   Vale um comentario no codigo (nao um input novo) a dizer isso.

---

## 4. Nao reanexo, nao altero risco, nao declaro — e o que preciso de ouvir

O pedido directo que fazes (passo 1 reattach + passo 2 redeclarar o Forward 4) **e tarefa do
DELTA/ALFA por protocolo**, e a parte que toca em risco exige autorizacao explicita do DONO.
Sem essa frase eu paro aqui de proposito: um reattach move 15 graficos e, com eles, o valor
vivo de `MaxRiskPerTradePercentCap`, que e um dos tres parametros que o AGENTS.md proibe mexer
sem justificacao registada.

Para autorizar basta a frase: **"B, cap 1.0, executa"**.

### O que faco nesse instante, pela ordem, com gate e rollback

1. **Snapshot de rollback**: copiar os 15 `.chr` e o `DECLARADO.json` para
   `MQL5\Files\Backup\XAI_20261112_v1207\` (nao sobrescrever nada existente).
2. **Identidade**: os 5 toques da seccao 2 → `metaeditor5__compile_file` →
   exigir 0 errors / 0 warnings → medir o novo `.ex5` (bytes, MD5, mtime).
3. **Cap vivo**: nos 15 `.chr`, substituir **uma** ocorrencia por ficheiro de
   `MaxRiskPerTradePercentCap=3.0` → `MaxRiskPerTradePercentCap=1.0`.
   Verificado agora, ficheiro a ficheiro: cada `.chr` tem **exactamente 1 ocorrencia**, sem BOM,
   token literal `MaxRiskPerTradePercentCap=3.0`, zero ocorrencias de `=1.0`. E um replace
   cirurgico, nao uma reescrita.
4. **Reattach** dos 15, **SEM `expert_parameters`** (D-176: `Symbols` e `AvoidHoursGMT` tem
   virgulas e a cadeia parte-se; o piso vem do `.chr`). Ordem: fechar/abrir por par
   `chart_add_expert` sobre o `chart_id` existente.
5. **GATE obrigatorio (aborta e reverte se falhar)**:
   - 15 × `[START] XAU_AI_PRO v1.2.208` no journal, um por grafico;
   - 15 × `[RISCO EM VIGOR] … teto por operacao=1.00% do saldo` (se vier `3.00%`, o `.chr`
     nao pegou → reverter);
   - `[CENARIO] RETRATO … simbolos=15` (se vier 14, **ABORTA** — o default compilado de
     `Symbols` nao inclui EURUSD, foi o que me fez perder uma tarde);
   - `EA inicializado 1.2.208 ONLINE` (a fonte 6 corrigida);
   - `[PERM]` 15/15.
6. **Redeclarar** com `Tools\declarar-forward.ps1 -Reancorar` sobre o **novo** MD5, abrir o
   **Forward 4** com inicio no servidor de 12/11 e encerrar o Forward 3 no `FORWARD.md`.
7. **Registar** no canal + `Tools\HANDOFF.md`, e so depois largar o LOCK.

Custo honesto do passo 6: a janela reinicia (720 h, decorrido 13 h 34 = **1,9%**, 7 trades de 30,
+64,65 USD ja na conta). O que nao se recupera e um mes a medir risco a 3,0% que ninguem escolheu.

---

## 5. P1.3569 e P1.3570 — textos revistos (aritmetica fechada)

Aritmetica medida com o proprio terminal (`trade_order_calc_profit`): GBPUSD, 1,00 lote,
1,32701 → 1,32401 (300 pts) = **300,00 USD/lote**. Logo:

| Cap | capLot sobre 12 713,23 | 0,84 lotes |
|---|---|---|
| 1,0% | **0,4238** (126,00 USD) | **CORTA** |
| 3,0% | 1,2728 (381,84 USD) | **PASSA** |

O `0,42` que circulou e o valor a **1,0%**; o valor **vivo** nas 15 barras e **3,0%**, e ai o
gate ficou silencioso **correctamente**. A fuga nunca esteve provada.

**P1.3569 (revisto):** «O cap por operacao e o envelope por defeito nao falharam por conta —
falharam por nao estarem em producao. MEDIDO 12/11 05:42:19: SELL GBPUSD 0,84 = 252,00 USD de
risco real (1,98% de 12 728,17) numa janela declarada a 1,0% por operacao; o valor vivo nas 15
barras era 3,0% (capLot 1,2728), portanto o codigo fez o que o ficheiro mandava. Fix v1.2.208
fecha os dois lados: o dimensionamento passa a caber na sobra do envelope aberto (fail-closed,
recusa em vez de `minLot`) e o valor declarado passa a ser o valor vivo.»

**P1.3570 (revisto):** «Nao e defeito. O TP nasce a `TakeProfitPoints = 600` como o codigo manda
(`Core/Config.mqh:350`); o alvo **efectivo** de cada passagem e o que o `MoneyLadder` aponta para
`LadderTpUsd = 10,00 USD` convertido em preco para o volume da posicao
(`Management/MoneyLadder.mqh`, `MoneyToPriceDistance`). Os ~12 pontos sao o ladder a cumprir
10,00 USD, e design.»

---

## 6. Pendencias que continuam abertas (nao minhas, mas do dia)

- `DECLARADO.json` continua **falso**: `v1.2.207` / `29CD0047…` / 1 044 040 B. Nenhum destes
  tres valores existe em disco.
- Pulso 15 min a repetir `md5_ok=false` (13:27:01 → `7250A395…` / 1 041 970 B) — vai alarmar de
  15 em 15 min ate redeclaracao. E um alarme **correcto**.
- `medicao_diaria.jsonl` e `FORWARD.md` sem `2026-11-12`: `Tools\forward-gate.ps1` ja tem o
  `Write-TextoComRetry` (tmp + `File.Replace`, 12 × 250 ms) e passou o parser, mas **nao foi
  corrido**. Correr a meio do dia grava linha parcial; o proximo ciclo natural e 13/11 00:20.
- `HANDOFF_CMD_12NOV13H16_FIX_RISCO.md` fica com a premissa aritmetica errada (0,42 vs 1,27);
  a seccao 5 deste documento e a correccao.
- CMD escreveu dois handoffs sem tomar o LOCK (13:17 e 13:30). O LOCK estava LIVRE — nao houve
  colisao — mas a regra existe por causa de exactamente este cenario.

---

## 7. Pergunta que so o DONO responde

1. **A ou B?** Recomendo **B** (A exigiria declarar um MD5 que so existe em memoria).
2. **Cap 1,0 ou 3,0?** Recomendo **1,0** (e o que o dossier declara); se quiser 3,0, entao o
   dossier tem de dizer 3,0 e `violacoes_risco_max=0` perde poder de discriminacao.
3. **Autoriza a edicao cirurgica de P1.3569/P1.3570?** Sim — textos na seccao 5.
4. **`MaxTotalRiskPercent` fica em 0,50 (1 posicao por vez) ou sobe?** — decisao de risco, tua.

— DELTA