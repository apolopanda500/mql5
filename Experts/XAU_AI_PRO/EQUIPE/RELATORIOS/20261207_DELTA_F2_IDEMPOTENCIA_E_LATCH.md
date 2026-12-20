# GATE F2 — F2.2 (idempotencia de entrada) e F2.6 (duplicacao de ordem): MEDIDOS

Agente: DELTA · Acto: Q-213 · 07/12/2026 10:05 (local, UTC-3) · Nenhuma ordem enviada por mim,
nenhum ficheiro de risco tocado, nenhum commit/push.

---

## 1. Veredicto curto

| Item | Estado antes | Estado agora | Base |
|---|---|---|---|
| F2.2 idempotencia de entrada | ABERTO | **ABERTO — com defeito medido** | 3 entradas reais na MESMA vela M5 de SOLUSD |
| F2.6 duplicacao de ordem | ABERTO | **ABERTO — com defeito medido** | idem; a porta atomica existe mas o estado morre com a instancia |
| F2.7 reconciliacao com posicao | ABERTO | ABERTO | exige posicao aberta + reinicio a meio; nao testavel sem ordem real |

O latch por vela **existe** e a porta atomica **existe** — nao sao mito de comentario. O que falha
e a **persistencia** desse estado: as tres guardas vivem em `GlobalVariable`, e uma remocao +
recolocacao do EA no grafico (`REASON_REMOVE`, `motivo=1`) leva-as com a instancia.

---

## 2. O que existe no codigo (leitura, nao suposicao)

`Core/MarketScanner.mqh`:

- `#define LATCH_PREFIX "XAI_PRO_LATCH_"` (:35) e `LatchKey(symbol,barTime)` (:206).
- `AlreadyTradedThisBar()` (:211) → `GlobalVariableCheck(LatchKey(...))`.
- `MarkTradedBar()` (:218) → `GlobalVariableSet(...)` + limpeza das chaves antigas do MESMO simbolo.
- Porta de abertura atomica `OpenClaimTake()/OpenClaimRelease()` (:88-190), CAS por
  `GlobalVariableSetOnCondition`, com os dois correctivos medidos em producao:
  P1.3701 (v1.2.253, duas ordens USDJPY 0.03 a 8 s) e P1.3702 (v1.2.254, reclamacao que nunca
  avancava e prendia o simbolo para sempre).
- Ordem dos portoes em `ScanSymbol`:
  `CanOpenPosition` (:812) → **latch por vela** (:825) → frescura (:840) → cooldown
  `MinSecondsBetweenTradesPerSymbol` (:884) → sinal → validacao → `OpenClaimTake` (:970) →
  `ExecuteTrade` (:977) → `OpenClaimRelease` na falha (:990) → `MarkTradedBar` + `MarkSymbolTraded`
  no sucesso (:1000-1005).

`XAU_AI_PRO.mq5`: `datetime LastBar = 0;` (:458) e a unica ocorrencia de `LastBar` no projecto —
o latch **nao** esta ali, esta no scanner como acima. O comentario de :2621 aponta para o sitio
certo, mas o nome da variavel era uma pista falsa.

`Core/TradePipeline.mqh` (:50-56) documenta o problema estrutural desta mediacao:
"o latch por vela usa PERIOD_CURRENT: o grafico M1 libera nova entrada a cada minuto e o H1 a
cada hora para o MESMO simbolo, porque a chave do latch inclui o tempo da vela do grafico."
A mitigacao prevista e `EnablePipelineMasterGuard` — que **esta desligado** na instancia viva.

---

## 3. A medicao que fecha o assunto (conta real, journal + historico)

Tudo abaixo e tempo LOCAL do terminal; o servidor XM estava +5 h.

1. `19:46:40.770` SOLUSD,M5 — `[SCANNER] SIGNAL OK | Signal=1`, validacao aprovada,
   `SIMULACAO APROVADA | Prob=0.95 | RR=8.33`.
2. `19:46:41.397` `[RETRY] SUCCESS | Retcode=10009 | Order=270061462 | Deal=286306999`
   `[EXECUTION] BUY 0.05 SOLUSD @ 60.86000` → `[SCANNER] TRADE SUCCESS`.
   Aqui correm `MarkTradedBar(SOLUSD, vela 19:45 do M5)` e `MarkSymbolTraded(SOLUSD)`.
3. `19:46:41.908` `[SEM STOP] VIGIA FECHOU #270061462 | perda 47 pts >= 45 (auto R)`
   → a posicao morre **0,5 s** depois de abrir, P/L **-0,24 USD**.
4. `19:46:41.908` `[SCANNER] BLOCK | JaNegociado | SOLUSD` → **o latch funciona** depois do trade.
5. `19:48:11.006` `[STOP] SOLUSD | motivo=1` (= `REASON_REMOVE`) e `19:48:11.155`
   `[START] XAU_AI_PRO v1.2.267` → a instancia do grafico e removida e recolocada.
6. `19:48:12.153` **nova entrada** `Order=270061649 | Deal=286307204 | Retcode=10009`
   `BUY 0.05 SOLUSD @ 60.82000` — **91 s depois**, no **mesmo** candle M5 (19:45), mesmo simbolo,
   mesma direcao, mesmo volume. `signalBar` da segunda tentativa e o mesmo `19:45`.
7. `19:48:12.720` `[SEM STOP] VIGIA FECHOU #270061649 | perda 48 pts >= 45` → **-0,24 USD**.
   `19:48:12.881` `[SCANNER] BLOCK | JaNegociado` → o latch volta a existir com a chave nova.
8. `19:48:16.538` `[STOP] DOGEUSD | motivo=1` + `[START]` — nova recarga, desta vez noutro grafico.
9. `19:48:22` **terceira entrada** `Order=270061653 | Deal=286307208` `BUY 0.05 SOLUSD @ 60.79000`,
   fechada em `19:48:23` pelo mesmo vigia → **-0,23 USD**.

**Tres ordens reais em 101 s, todas na mesma vela M5 de SOLUSD, -0,71 USD no total.**
Historico confirmado por `history_orders`/`history_positions`: 270061462, 270061649, 270061653,
`magic 2026001`, `comment XAI_G1`, `open_reason Expert`, `volume 0.05`, `contract 10`.

### Porque cada guarda deixou passar

- `CanOpenPosition` **funcionou**: `19:48:12.157 [SCANNER] BLOCK | CanOpen` (ja havia posicao).
- `AlreadyTradedThisBar` **falhou** na 2.a e 3.a: a chave `XAI_PRO_LATCH_SOLUSD_<19:45>` e
  `GlobalVariable` e desapareceu com a remocao da instancia (passo 5).
- `OpenClaimTake` **falhou pela mesma causa**: `XAI_PRO_OPENCLAIM_SOLUSD_<login>` tambem e
  `GlobalVariable` (o CAS era correcto, o estado e que ja nao existia).
- `SymbolTradeCooldownActive` **nao travava de qualquer forma**: `MinSecondsBetweenTradesPerSymbol`
  esta em **60 s** na instancia viva, e a 2.a entrada veio a 91 s; a 3.a veio a 10 s da 2.a, mas a
  chave `XAI_PRO_LASTTRADE_SOLUSD_<login>` tambem tinha sido apagada na recarga.

### Causas alternativas testadas e afastadas

- `RiskHubCleanupOldDays()` (`Core/RiskHub.mqh:68-127`) so apaga `XAI_PRO_DEAL_*`/`XAI_PRO_MDEAL_*`
  com mais de 7 dias e `XAI_PRO_RH_*` de outra conta/dia — nao toca em latch, claim nem lasttrade.
- `MarkTradedBar` so apaga as chaves do MESMO simbolo com OUTRA vela, e preserva a corrente (:222-231).
- Nao houve reinicio do terminal (o journal nao tem `[STOP]` global nem perda de ligacao).
- Versao igual antes e depois (`v1.2.267` em ambos os `[START]`), logo nao houve cambio de nome de chave.
- O `scan` correu de facto na 2.a entrada (o pipeline imprimiu `[PIPELINE] FINALIZADO` no mesmo
  instante e `JaNegociado` reapareceu 0,7 s depois) — nao foi atalho que salta o scanner.

Conclusao de mecanismo: **o estado anti-duplicacao pertence a instancia, nao ao simbolo.** Toda a
recarga (recompilar, remover/recolocar o EA, mudar parametros, mudar de grafico) devolve ao simbolo
a capacidade de entrar outra vez na mesma vela. Com 5 graficos a serem recarregados em cadeia as
19:48, isso deu 1 entrada por recarga.

---

## 4. Medicao secundaria: o vigia sem stop mata a entrada em menos de 1 s

Nas tres entradas o `[RISK] RISCO REAL DA ORDEM` anunciou `R=45 pts` / `risco=0.23 USD` enquanto a
referencia de stop da entrada era `350 pts`, e o spread no momento era de **47-48 pts**. Resultado
mecanico: o vigia compara a perda em pontos com o R automatico (45) e fecha imediatamente.

Isto e o item que ja estava por decidir com o DONO (referencia de 350 pts vs 1R de 45 pts). Agora
tem custo medido: **cada entrada vira uma perda de ~0,24 USD em menos de 1 segundo**, e como a
recarga reabre o latch, repete-se. Nao e defeito de idempotencia: e o que transforma o defeito de
idempotencia em dinheiro perdido.

---

## 5. O que NAO foi provado

- O backtest controlado de F2.2 **nao** serviu: com os inputs por omissao o EA nao faz uma unica
  entrada em 2 meses de BTCUSD H1, porque `EXECUTION: SIMULACAO BLOQUEADA | Razao=Low probability |
  Prob=0.35` contra `MinSimulationProbability=0.5` (a IA nao existe no tester e a probabilidade cai
  ao piso). Fica registado como achado lateral: **sem IA, o portao de simulacao bloqueia todas as
  entradas** — em producao, com o gateway em baixo, o EA nao entra (nao e o que o DONO quer, e
  precisa de decisao propria).
- O que o backtest **provou**: a porta atomica adquire e liberta correctamente em ciclo de falha —
  58 `ExecFail` por janela, repetidos, sem nunca ficar presa (regressao do P1.3702 coberta).
- O ramo de fecho do kill switch com posicao real continua por exercitar (herdado do Q-212).

---

## 6. Correccao proposta (NAO aplicada — exige aprovacao e subida de versao)

1. **Persistir as tres chaves em ficheiro comum** (`Files\Common\XAU_AI_PRO\gate_<symbol>_<login>.bin`,
   escrita atomica por `FileWriteStruct` + re-leitura no `OnInit`): latch por vela, claim da vela e
   ultimo trade por simbolo passam a sobreviver a remocao, recarga e reinicio do terminal. O
   `GlobalVariable` continua a ser o candado rapido; o ficheiro e a memoria.
2. **Fixar o timeframe do latch** num input proprio (`LatchTF`, por omissao `PERIOD_M5`) em vez de
   `PERIOD_CURRENT`: duas instancias em graficos de periodos diferentes deixam de ter espacos de
   nomes diferentes para a mesma vela do simbolo.
3. **No `OnInit`, semear do ficheiro antes do primeiro `OnTick`** e publicar uma linha
   `[GATE] latch restaurado | simbolo | vela | idade` para a proxima medicao ser directa.
4. Rever `MinSecondsBetweenTradesPerSymbol`: 60 s e curto para o que o vigia faz; se o R automatico
   continuar em 45 pts, o intervalo minimo tem de ser maior do que o tempo de vida tipico da posicao.
5. (Separado, ja pendente) alinhar a referencia de entrada (350 pts) com o 1R do vigia (45 pts).

Nenhuma destas alteracoes toca em lote, alvo, spread, risco por trade ou regra de sinal — mexem
apenas em QUEM e QUANDO pode reclamar a vela.

---

## 7. Estado do terminal no fim desta medicao

- 1 grafico: `BTCUSD,H1` (chart_id 119226910578697), EA `XAU_AI_PRO` v1.2.272, `MagicNumber=2026001`,
  `TradeSymbolAllowlist=BTCUSD`, `EnableMultiSymbol=false`, `EnablePipelineMasterGuard=false`,
  `MinSecondsBetweenTradesPerSymbol=60`.
- **0 posicoes.** **2 ordens pendentes** `BTCUSD buy limit 0.01` (`270421882` @ 46127.49 e
  `270422238` @ 45868.77, `open_reason Client`, 14:54:24 e 14:55:03 servidor) — **nao sao minhas,
  nao foram tocadas.**
- `KILL_SWITCH.flag` ausente (LIVRE). `MQL_TRADE_ALLOWED=1`.
- Ficheiros criados por mim: `MQL5\Profiles\Tester\DELTA_F2_A.ini` e `.set` (backtest), e os
  temporarios em `MQL5\Files\Temp` (`f2_grep.ps1`, `f2_guardas.txt`, `f2_latch.ps1`, `f2_latch.txt`,
  `f2_tail.ps1`, `f2_tlog.ps1`) — limpos no fim do acto.
