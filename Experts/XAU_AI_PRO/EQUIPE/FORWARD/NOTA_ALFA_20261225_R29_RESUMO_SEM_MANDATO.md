# NOTA ALFA — R29 / v1.2.358 — o [RESUMO] de um simbolo sem mandato

Data: 25/12/2026 18:10 (local, -03:00)
Conta: 1302510369 (demo, XMGlobal-MT5 6)
EA: XAU_AI_PRO v1.2.358 / `#property version "1.558"`
Graficos: BTCUSD M15, ETHUSD M15, GOLD M15 (perfil `XAI_FWD_20261213_PRESNAP`)

## 1. Defeito medido

Journal da conta, grafico GOLD, entre 17:05:21 e 18:05:51: a cada 30 s a mesma
instancia publicava as tres linhas ao mesmo tempo.

```
[ALLOWLIST] simbolo_do_grafico=GOLD | pode_executar=NAO | lista_em_vigor=BTCUSD,ETHUSD
[TRADE BLOCK] COTACAO VELHA (timer, lembrete 1h) | GOLD | idade=97552s | limite=900s | continua sem tick
[RESUMO] master=SIM | ... | IA(GOLD)=BUY 37.8% (ha 0s) | escada=ON | banca GRANDE = ...
```

O operador le, na linha que existe para resumir o estado, um lado e uma
confianca da IA para um simbolo que **nao esta na allowlist** e cujo preco esta
**parado ha 27 horas**. Nenhum dos dois factos aparecia no `[RESUMO]`; ficavam
apenas em linhas tecnicas que aquele resumo existe para condensar.

E a mesma classe do R24 (o resumo a publicar como opiniao o que o motor nao vai
usar) — agora nos outros dois motivos de recusa, `SymbolAllowedToTrade=false`
(R22/R23) e `CStalenessGuard::CotacaoVelha` (F2.9/F2.9b).

## 2. Correcao

`Monitoring/OperatorBrief.mqh`, depois do bloco da IA e antes da escada:

- `#include "../Core/StalenessGuard.mqh"` (guardado por `#ifndef`, sem risco de
  redefinicao);
- `ai += " SEM MANDATO: fora da allowlist (pode_executar=NAO)"` quando
  `SymbolAllowedToTrade(_Symbol)` e falso;
- `ai += " SEM MANDATO: cotacao velha (Xs > Ys)"` quando
  `CStalenessGuard::CotacaoVelha(_Symbol)` e verdadeiro, com a idade medida por
  `IdadeSegundos` (ou `sem leitura de tick` quando devolve -1, fail-closed como
  o proprio guarda).

## 3. Direcao

**SO ACRESCENTA observabilidade.** Nenhum limite, lote, alvo, SL/TP, piso da IA
(`AIAuthorityMinScore`), MTF, EdgeGate, allowlist, guarda de cotacao velha,
regra de entrada ou de saida foi tocado. O EA continua a recusar exactamente o
mesmo que antes; muda so o que a linha diz.

## 4. Validacao

- `Tools\agent-toolkit.ps1 check`: 119 ficheiros, UTF-8 valido, chaves
  balanceadas, `#include` resolvidos.
- `Tools\agent-toolkit.ps1 deploy`: **Result: 0 errors, 0 warnings**;
  `XAU_AI_PRO.ex5` publicado as 18:09:46.
- Reattach por round-trip de perfil (`XAI_R29_TMP` criado e apagado,
  `XAI_FWD_20261213_PRESNAP` aplicado): `[START] XAU_AI_PRO v1.2.358` as
  18:09:51.756 (BTCUSD), 18:09:52.199 (GOLD) e 18:09:52.254 (ETHUSD).
- Seis fontes de identidade em 1.2.358 / 1.558 (cabecalho do `.mq5`,
  `#property version`, `EA_VERSION_STRING`, `EV_VERSION_STRING`, `.mqproj`
  version e description, e a entrada de changelog em `m_current.changes`).

## 5. Prova de ponta a ponta

```
18:10:22.825  XAU_AI_PRO (GOLD,M15)
[RESUMO] master=SIM | ... | IA(GOLD)=BUY 37.8% (ha 0s)
SEM MANDATO: fora da allowlist (pode_executar=NAO)
SEM MANDATO: cotacao velha (97823s > 900s) | escada=ON | ...
```

Os dois motivos aparecem agora na linha do resumo, com o numero medido
(97823 s contra o limite de 900 s).

## 6. O que continua por decidir (dono)

1. **GOLD**: o simbolo esta fora da `TradeSymbolAllowlist` **e** sem feed. Se a
   intencao e opera-lo, a allowlist tem de mudar e o feed voltar; enquanto isso
   o EA recusa-o, como deve.
2. **Piso da IA**: com o afrouxamento R26, o bloqueio medido passou a ser
   `[AI] AUTORIDADE RECUSADA | score=41.10 | piso=45.00 | motivo=score abaixo do
   piso` (17:31:03 e 18:01:03). Nao foi tocado — baixar `AIAuthorityMinScore` e
   uma decisao explicita do dono, com os numeros de edge do R26 em cima da mesa
   (BTCUSD PF 0.63, ETHUSD PF 0.19, conta PF 0.30).
3. **`EnableMTFConfirmation=false` vs exigencia interna do gerador** (R28):
   registado, deliberadamente nao alterado.
