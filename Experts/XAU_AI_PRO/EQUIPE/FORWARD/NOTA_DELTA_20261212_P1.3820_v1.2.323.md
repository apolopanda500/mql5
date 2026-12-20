# NOTA DELTA — P1.3820 / v1.2.323

**Data:** 12/12/2026 19:11 (local, GMT-3)
**Conta medida:** demo 1302510369 — XM Global Limited / XMGlobal-MT5 6
**Binário:** `XAU_AI_PRO.ex5` 1 326 576 B · MD5 `46db4107beb2a30a955658e6373b2ba5` · mtime 12/12/2026 19:11

---

## 1. O que estava errado

O health-check do forward de 19:05–19:12 não tinha ERRO nem AVISO no journal do
expert. O defeito encontrado é de **texto do retrato**, a mesma classe que o
P1.3589 corrigiu: um número que diz o contrário do que o código faz.

Medido, uma vez por gráfico em cada arranque (BTCUSD e ETHUSD, M15, v1.2.322):

```
[GROWTH] degrau=GRANDE | saldo=12497.49 | alvo=5.50 USD |
tecto lote=0.000 | alvo minimo viavel(0.000 lote)=0.00 USD
```

Lido como número, `0.000` anuncia *"nenhum lote permitido"*.

## 2. Prova de que é só texto

- `Management/GrowthPolicy.mqh` → `GrowthLotCeiling()` devolve **0.0 de
  propósito** quando o degrau não tem tecto. `GROWTH_TIER_LARGE` não usa
  `GrowthSmallLotTarget` nem `GrowthMediumLotTarget`; só os degraus PEQUENA e
  MÉDIA têm cap.
- `Core/ExecutionEngine.mqh` (camada *TECTO DE LOTE DO DEGRAU*) aplica a
  cláusula `if(tetoDegrau > 0.0 && lot > tetoDegrau + 1e-8)` — o lote real
  **nunca** é levado a zero por este caminho.
- A coluna seguinte saía sempre `0.00` pela mesma razão:
  `GrowthMinViableTargetUsd(_Symbol, 0.0)` recebe lote 0 e não pode calcular
  custo de spread.

Conclusão: `tecto lote=0.000` significa **SEM TECTO**. Não bloqueia entradas.

## 3. Correção

`Management/MoneyLadder.mqh`, dentro do bloco de diagnóstico `GROWTH_TIER`:

- calcula `tectoDegrauLog` **uma vez** (antes chamava `GrowthLotCeiling()` três
  vezes por linha);
- **com** tecto: a linha mantém exactamente o texto anterior;
- **sem** tecto: publica
  `[GROWTH] degrau=GRANDE | saldo=… | alvo=… USD | tecto lote=SEM TECTO (o degrau GRANDE nao limita lote)`
  e cala a coluna que não descreve nada.

Nenhum limite, lote, alvo, stop, spread, preço, RR, confiança de IA, regra de
entrada ou de saída, ou parâmetro de risco foi alterado.

## 4. Ficheiros tocados

| Ficheiro | Alteração |
|---|---|
| `Management/MoneyLadder.mqh` | bloco P1.3820 (texto do `[GROWTH]` + 1 chamada em vez de 3) |
| `Enterprise/VersionManager.mqh` | `EA_VERSION_STRING` → 1.2.323 + entrada de changelog |
| `Monitoring/EventEmitter.mqh` | `EV_VERSION_STRING` → 1.2.323 |
| `XAU_AI_PRO.mq5` | cabeçalho v1.2.323 + bloco P1.3820 + `#property version "1.523"` |
| `XAU_AI_PRO.mqproj` | `"version"` → 1.523, `"description"` → v1.2.323 |

## 5. Validação

- Compilação real: **0 errors, 0 warnings**, 39 322 ms, `cpu='X64 Regular'`.
  Único `information`: `tester_indicator "KCI_Directional_Matrix" has been
  implicitly added` (propriedade implícita do `iCustom`, já existia antes).
- Delta de binário: 1 324 160 B → **1 326 576 B** (+2 416 B, o bloco de
  diagnóstico e a linha de changelog).
- Forward **não foi recarregado**: as duas instâncias continuam a correr o
  v1.2.322 em memória desde 19:05:08 (journal sem reload, sem crash, sem
  `Access violation`). O `.ex5` novo está em disco à espera de um reload
  controlado.

## 6. O que falta do teu lado (decisão, não código)

1. **Reload controlado do v1.2.323** — remover e reanexar `XAU_AI_PRO.ex5` nos
   dois gráficos, ou reiniciar o terminal numa janela sem notícia. O reload é
   o único passo que valida o novo binário em conta real de demo.
2. `ai_floor.txt = 30.0` continua a sobrepor `AIAuthorityMinScore = 70`
   (`AI/AIEngine.mqh` publica `[AI] PISO … (override)`). Muda o comportamento de
   decisão: só tu podes autorizar.
3. `MinAIConfidence`: verificado nas duas charts — **BTCUSD 35.0 e ETHUSD 35.0**,
   portanto a divergência 30/35 registada antes já não existe no `.chr` vivo.
4. `CopilotHubToken` em claro no `.chr`. O EA já reporta `token=ausente`, logo o
   canal está inactivo — não há exposição efectiva hoje, mas o `.chr` guarda o
   que lá estiver.
5. SQLite: ligar exige `#import` corrigido (`m_db` → `long`, `errmsg` →
   `uchar[]`, `sqlite3_errmsg` → `long`) e teste em isolamento, nunca directo no
   forward (P1.3819).
6. Posição herdada: ETHUSD **sell 0.02 @1418.89**, TP 1399.51, **sem SL**,
   aberta em 08/12, flutuante **−1.00 USD**. `EnableCryptoNoDailyBrake=true`
   desliga os três freios diários nos dois símbolos; a guarda activa é o
   `[SEM STOP] VIGIA ESCOPO`.
