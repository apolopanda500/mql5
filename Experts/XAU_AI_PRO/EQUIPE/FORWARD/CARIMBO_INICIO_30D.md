# CARIMBO OFICIAL - INICIO DA JANELA DE 30 DIAS

**Carimbado por:** DELTA, a pedido do DONO («poder mexer em tudo vamos carimbar oficial»)
**Carimbado em:** 12/11/2026 19:47 local (= 13/11/2026 00:47 servidor)
**Fuso:** o dia do servidor vira as 19:00 local (`$OffsetServidorHoras = 5` em `Tools/forward-gate.ps1`)

---

## 1. O que fica congelado

| Item | Valor MEDIDO (nao herdado) |
|---|---|
| Binario | `XAU_AI_PRO.ex5` 1 046 372 B, MD5 `5A6C1B9F04F1000D01B3888E33E307F5`, mtime 12/11/2026 17:37:05 = **v1.2.210** |
| Governanca dos modelos | `A1706B176804D9BD50634D5FDA03D802DA3F4B321D0EDC3CBC45CEA39C029B9D` (8 meta.json) |
| Inputs declarados | `inputs_sha256 AE7701B99063D5E5180091C3ECA128120C525A9B19A107A08337C3E3379DB795` (`DECLARADO.json`, 17 624 B, 18:01:36) |
| Frota | 15 graficos; 15/15 `permission_state_*.csv` com `mql=1`, `code=0` (medido 19:44) |
| Risco em vigor | `MaxTotalRiskPercent 2.5` / `MaxRiskPerTradePercentCap 1.0` / `RiskPercent 0.5` / `StopLossPoints 300` / `TakeProfitPoints 600` / `AllowTradeWithoutAI false` / `MinAIConfidence 40` / `AIGatewayUrl 127.0.0.1:9027` |
| Conta | 113568614 MetaQuotes-Demo (demo), saldo 12 728,17, equity 12 715,95 (19:44) |
| Posicoes no carimbo | `11377642274` AUDUSD SELL 0,13 @0,68043 (SL 0,68523 / TP 0,66795, -2,21) e `11377687783` GBPUSD SELL 0,13 @1,32322 (SL 1,32802 / TP 1,31074, -8,71) - ambas com SL e TP na ordem |
| Gate | `Tools/forward-gate.ps1` `EXIT=0` as 19:40, `FORWARD.md` com `MD5 ok=sim` e `Governanca ok=sim` |
| Canal de eventos | `Files\Data\forward_test_events.csv`, 10 710 816 B - provado VIVO as 19:43 pela sonda `Scripts/XAI_EventProbe.mq5` |

## 2. Janela

- Ancorada no `DECLARADO.json` (12/11/2026 21:01 do servidor) e re-declarada as 18:01:36 com o binario que corre.
- **Dia 1 = 2026-11-12 (parcial).** Primeiro dia inteiro = **2026-11-13**. O ultimo dia decorre da ancora, 30 dias do servidor depois.
- Criterios de julgamento: `pf_min 1.2`, `dd_max_pct 8`, `trades_min 30`, `violacoes_risco_max 0`.

## 3. Ressalvas datadas - escritas ANTES de comecar, nao depois de falhar

1. **O dia 1 mediu dois binarios.** v1.2.210 nasceu as 17:37:05 e a frota foi reanexada a partir das 17:41 local (22:41 servidor). O corte honesto do regime novo e **17:41 local**; o que aconteceu antes disso e v1.2.207 e nao deve ser lido como o binario carimbado.
2. **O numerador dos trades estava errado e foi corrigido ANTES do carimbo** (P1.3611). A coluna `Trades` contava a memoria de uma instancia: dizia `3` num dia com 8 posicoes fechadas e `3` num dia com ZERO fechos. Passou a contar `TRADE_CLOSE` deduplicados por `Ticket` no stream (`trades_fonte=eventos`), com `pl_eventos` ao lado do P/L como contraprova. Medido depois: 12/11 = **8** (igual ao historico da conta, +64,65 USD), 13/11 = **0**, 11/11 = **6**.
3. **EURUSD tem grafico e bit mas esta fora do input `Symbols`** - universo 14, frota 15 (P1.3615). Nao se corrige durante a janela: editar os 15 `.chr` exige reattach e o reattach derruba o bit por grafico (P1.3594/P1.3595).
4. **Identidade 4 de 6** (P1.3614): o proprio stream escreve `EA inicializado 1.2.207` enquanto o binario e v1.2.210; `.mqproj` diz `1.407`/`v1.2.207`. Fechar exige recompilar, o que nao se faz com posicoes abertas.
5. **O canal de eventos fica em silencio quando nao ha nada para emitir** (P1.3612). Silencio no CSV nao e prova de saude nem de morte: a conferencia diaria compara `pl_eventos` com o historico da conta.
6. **O disco nao e do EA** (P1.3616): `-792 MB` em 2h30, e o ficheiro do tamanho certo e `llm-agent\data\sessions\sessions.db` (785,6 MB). Para 30 dias sem vigilancia falta uma politica de retencao.

## 4. Como se le o dia

`EQUIPE/FORWARD/FORWARD.md` (uma linha por dia do servidor) + `medicao_diaria.jsonl` (derivado, com `trades_fonte` e `pl_eventos`) + `trades.jsonl` (deduplicado por ticket, P1.3598) + `pulso.jsonl` (de 15 em 15 min: `md5_ok`, `gov_ok`, `frota_on`, `disco`) + `Files/Data/permission_state_*.csv` (o bit por grafico) + o historico da conta (autoridade final sobre trades e P/L).

**Rotina de anotacao:** uma linha por dia do servidor as 19:00 local (o gate das 00:20 ja a escreve), com o bit, o MD5, a governanca, os trades deduplicados, o P/L da conta, o DD e as posicoes abertas com SL/TP.

## 5. Assinatura

DELTA - carimbo emitido **depois** de medir, nao depois de herdar: binario em disco, governanca, bit por grafico, declaracao, gate (`EXIT=0`), prova do canal de eventos (sonda as 19:43) e historico da conta (8 fechos em 12/11, +64,65 USD).

O que este carimbo **nao** diz: nao diz que o EA e rentavel, nem que os 30 dias vao fechar nos criterios. Diz que o dispositivo que vai medir os 30 dias estava, as 19:47 de 12/11/2026, a medir a coisa certa.

---

**ADENDA 12/11/2026 21:05 — o binario desta linha deixou de ser o que corre.** As 20:58:47 o `XAU_AI_PRO.ex5` passou a 1 051 222 B / `BEFB103D...` sem nenhuma fonte alterada (nenhum `.mq5`/`.mqh` com mtime posterior a 17:36:06, e o `.mq5` continua 113 779 B). Foi uma recompilacao alheia: o MT5 recarregou os 15 graficos as 20:58:48-50 e as 15 instancias voltaram a dizer `[START] v1.2.210` + `PODE NEGOCIAR` (bit 15/15 preservado). Duas compilacoes de controlo as 21:04, da mesma fonte e no mesmo caminho, deram 1 050 732 B / `3805F494...` e 1 050 314 B / `DDD2A9F3...`: o compilador **nao e deterministico**. Logo: esta linha identifica o binario que correu entre 17:37:05 e 20:58:47; a partir das 20:58:47 corre o mesmo CODIGO num binario diferente. O carimbo mantem-se como marco do dia 1; a identidade da janela passa a ancorar-se no conjunto de fontes e na governanca, nao no MD5 (P1.3618/P1.3620).
