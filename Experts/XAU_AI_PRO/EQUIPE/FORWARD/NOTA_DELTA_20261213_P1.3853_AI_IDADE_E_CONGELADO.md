# NOTA DELTA - P1.3853 - A IDADE DA IA VINHA DO MOMENTO DA LEITURA, NAO DO DADO

- **Data:** 13/12/2026, janela 19:05-19:25 (hora local do terminal)
- **Dono:** DELTA (equipa ALFA-DELTA)
- **Natureza:** acto de **codigo + build + reload**: 4 ficheiros editados, 1 reparo de build, 1 build (0 erros, 0 warnings), reload em voo de 2 graficos
- **Versao que leva o acto:** `1.2.336` / `.536` (binario `XAU_AI_PRO.ex5`, 13/12 19:23)
- **Pergunta que responde:** "porque e' que o `[RESUMO]` publica `(ha 18s)` e o `[STATUS++]` publica `idade=-1s | SEM_DADO` para o MESMO dado?"

---

## 1. O que estava errado, medido ANTES (3 amostras, mesmo texto)

Journal do expert, grafico `XAU_AI_PRO (BTCUSD,M15)`:

```
19:06:59.303  IA(BTCUSD)=NEUTRAL 39.6% (ha 18s) ...
19:11:59.173  IA(BTCUSD)=NEUTRAL 39.6% (ha 18s) ...
19:16:59.723  IA(BTCUSD)=NEUTRAL 39.6% (ha 18s) ...
```

A idade **nao anda**: 18 s as 19:06, 18 s as 19:11, 18 s as 19:16. Na mesma janela o `[STATUS++]` dizia
`[AI] BTCUSD | idade=-1s | limite=900s | estado=SEM_DADO | modelo=sem_modelo`.

O dado real, no disco:

| Ficheiro | Bytes | mtime |
|---|---|---|
| `MQL5\Files\Data\prediction_BTCUSD.json` | 1 494 | **13/12/2026 15:51** |
| `MQL5\Files\Data\prediction_ETHUSD.json` | 1 494 | **13/12/2026 15:51** |

Ou seja: as 19:16 o EA publicava como fresco um dado com **3 h 25 min** de idade, e as duas linhas do
proprio EA discordavam uma da outra. Nenhuma delas mentia por defeito de calculo - mediam **objectos
diferentes com o mesmo nome**.

## 2. A causa (duas pecas independentes)

1. **`AI_AgeSeconds == -1` era desconhecido, nao era "sem limite".** No caminho do gateway a idade vem do
   campo `timestamp_utc` do JSON. O ficheiro local **nao tem esse campo**, portanto a variavel ficava em
   `-1` e o portao de frescura `MaxPredictionAgeSec=900` **nunca era aplicado ao ficheiro**. O dado
   congelado passava.
2. **O carimbo era da leitura, nao da fonte.** `AIRecordState()` gravava `g_aiStateWhen = AIClockRelogio()`
   (o instante em que o ficheiro foi lido), por isso o `[RESUMO]` media a idade do **carimbo** - sempre
   pequena, sempre a mesma - em vez da idade do **dado**.

Porque o `mtime` e' a idade certa do dado: o servico `Services\XAI_RefreshPredictions.mq5` so reescreve o
ficheiro quando o corpo **difere** (comparacao `MesmoConteudo` + contador `iguais`, e escrita atomica
`tmp`+`FileMove`). Logo `mtime` = data da ultima alteracao **REAL** do dado, nao da ultima tentativa.

## 3. O que mudou

### `AI\AIConnector.mqh`
- `AIRecordState(string symbol, string signal, double conf, datetime quando=0)` - novo parametro opcional;
  grava `quando` quando a fonte o informa, senao mantem o comportamento antigo (`AIClockRelogio()`).
- `ParsePredictionJSON(..., datetime quandoFonte=0)` - propaga a idade da fonte ao carimbo final.
- **Bloco novo** (apos a verja de `timestamp_utc` existente): quando o JSON nao traz timestamp e a fonte
  local informou `quandoFonte`, a idade passa a ser `AIClockRelogio()-quandoFonte` e alimenta o **MESMO**
  portao `MaxPredictionAgeSec`. Quando excede: `AI_IsStale=true`, linha de diagnostico
  `[AI] PREDICAO VENCIDA (ficheiro local) | ... | AGE=Ns > LIMIT=900s | mtime=...` (no maximo 1x/hora) e
  **o estado e' registado com a idade VERDADEIRA antes** do `ResetAIState()`. Assim o `[RESUMO]` continua
  a mostrar o numero real e a decisao continua fail-closed, como no caminho do gateway.
- **Ramo do ficheiro local**: a idade vem de
  `FileGetInteger(fileName, FILE_MODIFY_DATE, (fileRoot==FILE_COMMON))`, medida com `TimeLocal()` (relogio
  da maquina, o mesmo que produz o mtime) e **transportada** para o relogio da IA com
  `quandoFonte = (datetime)((long)AIClockRelogio()-idadeLeitura)` - o que mantem o desenho correcto dentro
  do Strategy Tester, onde `AIClockRelogio()` devolve `TimeCurrent()`.

### `Monitoring\OperatorBrief.mqh`
- Novo marcador na linha do `[RESUMO]`: quando a idade excede `MaxPredictionAgeSec`, acrescenta
  `CONGELADO (limite 900s)`. Um dado vencido deixa de poder ser lido como fresco.

### `XAU_AI_PRO.mq5` / `XAU_AI_PRO.mqproj` / `Enterprise\VersionManager.mqh` / `Monitoring\EventEmitter.mqh`
- Seis fontes de identidade coerentes em **1.2.336 / 1.536** + entrada de changelog deste acto.

## 4. Prova em voo (DEPOIS, mesmo binario reloadado as 19:23:12)

```
19:23:14.809  [AI] PREDICAO VENCIDA (ficheiro local) | BTCUSD | AGE=12734s > LIMIT=900s | mtime=2026.12.13 15:51:00
19:21:44.388  [AI] PREDICAO VENCIDA (ficheiro local) | ETHUSD | AGE=12643s > LIMIT=900s | mtime=2026.12.13 15:51:01
```

```
19:23:14.809  IA(BTCUSD)=NEUTRAL 39.6% (ha 12734s) CONGELADO (limite 900s)
19:23:17.661  IA(ETHUSD)=NEUTRAL 40.7% (ha 12736s) CONGELADO (limite 900s)
```

Antes: `(ha 18s)` com o dado de 15:51. Depois: `(ha 12734s) CONGELADO (limite 900s)` com o **mesmo** dado.
As duas linhas do EA passam a contar a mesma historia, e a linha de diagnostico sai **1 vez** por simbolo
(portao de 3600 s), nao por tick.

## 5. Reparos de build feitos no mesmo acto (declarados, nao escondidos)

1. **`AI\AIConnector.mqh` estava truncado no fim:** faltavam 12 linhas - os ramos `DATASET_VERSION` e
   `MODEL_METRICS` do `GetAIMetaString()`, o `return "";` final, o `}` de fecho e o `#endif` do guarda. O
   compilador acusava `mismatched #ifdef/#endif pair`, `unbalanced parentheses` e `unexpected end of
   program`. Reconstruido a partir do `HEAD` do git, onde o bloco e' **identico ate ao ultimo ramo comum**;
   o ficheiro ficou com 2 237 linhas / 76 559 B. Causa da truncagem **nao determinada**.
2. **`Enterprise\VersionManager.mqh`: entrada de changelog a fechar com `,` em vez de concatenacao**
   (o `m_current.changes` e' uma cadeia de literais adjacentes, nao uma lista). Era o ultimo erro de
   compilacao: `',' - unexpected token` na L64 col. 868. Corrigido para `" `.
3. **Contexto medido, para o registo:** no mesmo intervalo de segundos o worktree recebeu escritas de
   **dois actos** - `pre_p13852_*_20261213_191739.bak` (acto P1.3852) e os meus patches (19:17:17 e
   19:17:42), seguidos de uma reescrita de 4 ficheiros as 19:19:14 (bump para 1.2.335). Um build meu
   chegou a falhar com `file 'Monitoring\EventEmitter.mqh' not found` porque o ficheiro estava a ser
   reescrito nesse instante. Nada disso ficou no binario: o build final e' 0/0.

## 6. O que NAO foi tocado

- Nenhum input de risco: `RiskPercent`, `MaxDailyLossUsd`, `MaxRiskPerTradeUsd`, `MaxDrawdownPercent`,
  `EnableCryptoNoDailyBrake`, `SpreadVsEmergencyRMaxPct`, `StoplessEmergencyRMult` - intactos.
- Nenhuma comparacao, limiar, lote, SL, TP, RR ou regra de entrada/saida.
- `AllowTradeWithoutAI` continua a mandar: **sem IA fresca o EA nao entra** (fail-closed). Prova: as
  `entradas_hoje(conta)=0` e a posicao unica `#2013877454` fechou por take profit (`+3.87 USD` no dia do
  EA), sem ordens novas desde o reload. Carteira actual: **0 posicoes, 0 ordens**.

## 7. BLOQUEIO EXTERNO (nao e' codigo): o gateway de IA esta morto desde as 15:51

| Prova | Medicao (13/12, hora local) |
|---|---|
| `netstat -ano \| findstr :9027` | **nenhum LISTENING**; apenas um `SYN_SENT` de quem tentou ligar |
| `Tools\api-probe.ps1` | `[FAIL] porta 9027 FECHADA - nao ha servico nesta porta; NAO e falta de token` |
| `Files\XAU_AI_PRO\gateway_substituto.out.log` | ultimo `200` em **15:51:01.071** (BTCUSD M5) |
| `prediction_*.json` | congelados as **15:51** desde entao |

Consequencia: `[CHECKLIST] 16/17 passed | falhas: AI(critico) | READY(sem falha critica)=NAO` - e este e'
o **unico** item que impede o 10/10. Nao ha correcao possivel dentro do EA: o EA esta a fazer exactamente
o que deve (recusar dado velho e nao operar).

**Accao que so o operador pode tomar** (nao executei por politica: servicos/daemons exigem pedido
explicito): arrancar o gateway em `MQL5\Files\XAU_AI_PRO\` (`restart_gateway_9027.ps1` ou
`start_gateway.bat`) e confirmar que `Services\XAI_RefreshPredictions` volta a escrever os
`prediction_*.json` com mtime novo. Assim que o mtime ficar fresco, o `CONGELADO` desaparece sozinho e o
`[CHECKLIST]` sobe a 17/17 sem tocar em codigo.

## 8. Riscos operacionais que continuam abertos (nota, nao alteracao)

1. **Os graficos nao tem copia persistida do EA/inputs em disco** (P1.3850): `chart_save_template` nao
   grava `XAU_AI_PRO` nem `MagicNumber=2026001` no `.tpl`, e `chart_add_expert` nao transporta os 4 inputs
   com virgulas. Um restart do terminal **para o forward em silencio**.
2. **`EnableCryptoNoDailyBrake=true`**: cripto corre sem freio diario de perda/DD/trades. O dia anterior
   fechou em `-58.33 USD` contra `MaxDailyLossUsd=5.0`. Mantido por decisao explicita; fica registado.
3. **Ruido do Copilot**: `COPILOT: poll PARADO | sem token valido (copilot_token.txt ausente)` - inofensivo.

## 9. Validacao

- `metaeditor5__compile_file` -> **0 errors, 0 warnings** (2 builds: antes e depois do bump de versao).
- Reload em voo confirmado: `[TRADELOG] inicializado` as `19:23:11.967` (ETHUSD) e `19:23:12.131` (BTCUSD).
- Sem commit/push (o worktree continua por commitar, como estava).

---

## Ficheiros alterados neste acto

| Ficheiro | Alteracao |
|---|---|
| `AI\AIConnector.mqh` | `quando`/`quandoFonte` + idade por `mtime` + portao de frescura na fonte local + reparo das 12 linhas truncadas |
| `Monitoring\OperatorBrief.mqh` | marcador `CONGELADO (limite Ns)` no `[RESUMO]` |
| `XAU_AI_PRO.mq5` | `#property version "1.536"` + cabecalho `v1.2.336` |
| `XAU_AI_PRO.mqproj` | `version 1.536` + `description v1.2.336` |
| `Enterprise\VersionManager.mqh` | `EA_VERSION_STRING "1.2.336"` + entrada de changelog + correcao da L64 |
| `Monitoring\EventEmitter.mqh` | `EV_VERSION_STRING "1.2.336"` |
