# Refresco de previsoes so nos graficos ABERTOS — 11/11/2026 15:50

**Alteracao:** `MQL5\Services\XAI_RefreshPredictions.mq5` (servico, v1.0 -> v1.1).
O ciclo deixou de percorrer a lista fixa `InpSymbols` (15 simbolos) e passa a
pedir ao gateway apenas os simbolos dos graficos ABERTOS, lidos com
`ChartFirst()` / `ChartNext()` / `ChartSymbol()`.

**Porque:** com 1 grafico aberto (XAUUSD) o servico escrevia 15/15
`Data\prediction_<SIMBOLO>.json` por ciclo, dos quais 14 nao tinham consumidor —
o EA corre com `Symbols=XAUUSD`. Era trabalho, latencia e log a mais.

## O que foi mudado

| Ponto | Antes | Depois |
|---|---|---|
| Fonte da lista | `InpSymbols` (15 fixos) | `ListaSimbolosDosGraficos()` — `ChartFirst/ChartNext` + `ChartSymbol`, sem repetidos |
| Input novo | — | `InpOnlyActiveCharts = true` (false repoe a lista fixa) |
| Fallback | — | sem graficos abertos -> usa `InpSymbols` (nao fica cego) |
| Log do ciclo | `simbolos=N` | `simbolos=N | graficos=N | origem=GRAFICOS|INPSYMBOLS` |
| Log de arranque | `simbolos=N` | idem + `graficos` + `origem` |
| `InpSymbols` | "universo efectivo do EA" | lista fixa, so quando `InpOnlyActiveCharts=false` |

Nota de topologia: `ChartFirst/ChartNext/ChartSymbol` funcionam num
**Servico** (o compilador aceita e o runtime devolve os graficos) — medido,
nao suposto, ver abaixo.

## Medicao (antes / depois)

```
15:49:14 | [SVC] ciclo | escritos=15 iguais=0 falhas=0 | simbolos=15 | 2829 ms | porta=9027
15:50:49 | [SVC] ciclo | escritos=1 iguais=0 falhas=0 | simbolos=1 | graficos=1 | origem=GRAFICOS | 94 ms | porta=9027
```

- 15 pedidos HTTP -> 1 pedido HTTP; 2829 ms -> 94 ms por ciclo (30x menos trabalho).
- `Data\` no mesmo instante: `prediction_XAUUSD.json` 15:50:49 (fresco);
  `prediction_EURUSD.json` 15:49:11, `prediction_GBPUSD.json` 15:49:13,
  `prediction_USDCLP.json` 15:49:12 — congelados no ultimo ciclo da build antiga.

## Como reverter

`InpOnlyActiveCharts = false` no servico (F4 -> Servicos -> propriedades), ou
repor o `.mq5` anterior. Nao exige .chr, .tpl nem recompilar o EA.

## Limite conhecido

Se o EA passar a operar um simbolo que **nao** tenha grafico aberto (scanner
interno com `Symbols=<varios>` e menos graficos que simbolos), o
`prediction_<simbolo>.json` desse simbolo deixa de ser renovado. Nesse caso:
abrir grafico do simbolo, ou `InpOnlyActiveCharts=false`.

## Validacao

- Compilacao: 0 errors, 0 warnings (`metaeditor5__compile_file`, build 6314).
- Servico: `service_id=2`, parado e arrancado; `=== refresco iniciado |
  simbolos=1 | graficos=1 | origem=GRAFICOS`; lock unico, sem espera de 600 s.
- Nada tocado em: `Experts\XAU_AI_PRO\**`, inputs de risco, `.chr`, `.tpl`,
  `DECLARADO.json`. Nenhuma ordem enviada.