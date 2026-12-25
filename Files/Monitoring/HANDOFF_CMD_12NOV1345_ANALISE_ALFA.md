# Analise ALFA + estado do fonte v1.2.208 (12/11/2026 13:46)

Documento de apoio ao handoff. Escrito por CMD apos revisao do ALFA.

## 1. O que ALFA corrigiu no meu handoff

| Item | Onde | Antes | Depois |
|---|---|---|---|
| Linha do cap publicada | ExecutionEngine->[RISCO EM VIGOR] | [CONFIG] (inexistente) | `Config.mqh:1620 [RISCO EM VIGOR] regra=%s ... teto por operacao=%.2f%% do saldo` |
| Cap em 1.0 vs 3.0 | 15 .chr do terminal | 3.0 (Config.mqh capturado em 11/11, default antigo) | 1.0 (dono autorizou) |
| Gate executivo | gating | [CONFIG] | `[RISCO EM VIGOR] ... teto por operacao=1.00% do saldo` |

## 2. Artefacto actual

- `\Experts\XAU_AI_PRO\XAU_AI_PRO.ex5`:
- bytes = 1.045.282
- MD5 = `BA60FED215CB7B8909F01CC986F26300`
- mtime = 2026.11.12 13:38:29
- versao = v1.2.208
- 0 errors / 0 warnings

## 3. O que ficou clarificado por ALFA

- **O gargalo real do risco aberto ja e o envelope (MaxTotalRiskPercent=0.50)**:
  o journal mediu 0.84 lote -> 252.00 USD contra envelope de 63.57 USD; o cap de 3.0 nao morde, o 1.0 tambem nao — o envelope morde antes.
- **O visual do P1.3570 e esperado**: o TP nasce a 600 pts; o 12-pts observado e o MoneyLadder cumprir LadderTpUsd=10.00 USD em runtime.
- **Cap=3.0 era nao-operante no path de producao** porque `CalculateDynamicLot` retorna antes do portao aplica (timeout nos 15 .chr).

## 4. O que ALFA nao e autorizado a fazer

- Tocar em nenhum `.chr`, `.tpl`, `DECLARADO.json`, `PENDENCIAS.md`, `EA_VERSION_STRING` sem ordem do DONO;
- Reanexar ou reiniciar MT5 sem decisao do DONO;
- Reescrever o PENDENCIAS.md sem autorizacao explicita.

## 5. O que o DELTA/ALFA deve fazer agora

1. Reanexar os 15 charts (ALFA tem ferramentas MCP metatrader5);
2. Confirmar 15 x [START] XAU_AI_PRO v1.2.208 e 15 x [RESUMO master=SIM ... simbolos=15] no journal;
3. Confirmar Cap=1.0 nos [RISCO EM VIGOR] das 15 instancias;
4. So depois declarar via `Tools\declarar-forward.ps1 -Reancorar`.
