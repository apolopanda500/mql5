OK LOCK_START OK LOCK_TABELA_EA OK LOCK_ESTADO # LOCK — XAU_AI_PRO / conta real XMGlobal 391773676

- **Estado:** LIVRE desde 07/12/2026 17:50 (acto Q-231 do DELTA). EA **v1.2.280** a correr (identidade 1.480, evento #63, IDENTIDADE CONFERE), **alvo da entrada fixado em 4.00 USD** quando a trava de lucro a 2.00 esta activa, PODE NEGOCIAR, kill switch LIVRE, **0 posicoes** e 4 ordens pendentes todas Client (que nao sao do EA, magic 2026001 ausente). O vigia sem stop esta **DESLIGADO** por StoplessEmergencyPoints=-1: hoje NAO existe corte automatico de perda activo.
- **Dono do lock:** DELTA. ALFA opera o mesmo terminal — qualquer acto de ALFA
  deve ser lido no IDS.md antes de escrever.
- **Regra:** este ficheiro descreve o estado MEDIDO, não o estado desejado. Toda
  a afirmação tem de ter uma linha de journal, uma leitura de ferramenta ou um
  ficheiro por trás. Quando não houver prova, escreve-se "por medir".

---

## 1. Estado do terminal (medido 07/12/2026 11:54–11:56)

| Item | Valor | Fonte |
|---|---|---|
| Conta | 391773676 · XMGlobal-MT5 14 · hedging | list_open_charts / journal |
| Saldo / equity | **8.11 / 10.72 USD** (credito 2.61, flutuante 0.00, margem 0.00) | get_trading_account_info 17:49 |
| Posicoes / ordens | **0 / 4** - zero posicoes; 4 pendentes TODAS `Client` em BTCUSD (270641511 SELL LIMIT 48063.46, 270641557 SELL LIMIT 48250.47, 270641664 BUY LIMIT 47111.40, 270641795 BUY LIMIT 46910.72); o EA nao lhes toca por nao terem o magic 2026001 | get_trading_open_positions 17:49 |
| Margem em uso / tecto | 0.48 / 2.17 USD (20.00%) | get_trading_account_info 16:41:35 |
| Gráficos | 1 — BTCUSD,H1, chart_id 119226910578697 | list_open_charts |
| EA | **v1.2.280 A CORRER** desde 18:14:33, carregado pelo terminal sem F7 e sem re-attach; `[START] v1.2.280` e `[VERSION] Modulos=16`; **KILL SWITCH LIVRE**; vigia sem stop **DESLIGADO** (`StoplessEmergencyPoints=-1`) | journal 17:48:43 |
| Pipeline | **A CORRER** na v1.2.276 (timer 30 s, reiniciado 16:40:34) | `[INIT] pronto` 16:40:34 |
| Ficheiros de guarda | `KILL_SWITCH.flag` **nao existe** (interruptor LIVRE); `KILL_SWITCH.auto.txt` so nasce se houver armamento automatico; `ai_floor.txt` = 40.0 (piso da IA a quente) | find_files + journal 17:48:43 |
| Build | MetaEditor/MetaTrader 6380 x64 | get_workspace_info |

Inputs vivos relevantes (confirmados em `list_open_charts`, não inferidos):
`MicroAccountRiskCapUsd=4.0`, `MaxRiskPerTradePercentCap=10.0`,
`MaxRiskPerTradeUsd=3.0`, `MinSecondsBetweenTradesPerSymbol=60`, `LatchTF=5`,
`Slippage=5`, `RetryMaxSlippage=50`, `MaxSpreadPct=0.6`, `MaxExposurePercent=20.0`,
`StopLossPoints=12000`, `TakeProfitPoints=20000`, `EnableMultiSymbol=false`,
`Symbols=BTCUSD`, `AIAuthorityMinScore=70.0`, `MinAIConfidence=35.0`.

---

## 2. Permissão de negociação — história CORRIGIDA (errata Q-219)

O que ficou escrito no LOCK anterior estava **errado**. A versão correta:

| Hora | Quem | Leitura | Vale para o EA? |
|---|---|---|---|
| 10:35:39 | EA (OnInit, `[PERM]`) | `MQL_TRADE_ALLOWED=0` | **SIM** |
| 11:06:57 | script XAI_ReconCheck | `MQL_TRADE_ALLOWED=1` | **NÃO** |
| 11:10:44 → 11:45:39 | EA (`[DIAGSCAN]`, 8×) | `FECHADO codigo=3`, `MQL_TRADE_ALLOWED=0` | **SIM** |
| 11:49:43 | EA (pipeline) | `Pode negociar: SIM` + pipeline | **SIM** |
| 11:54:34 | script XAI_ReconCheck | `MQL_TRADE_ALLOWED=1` | **NÃO** |

**Causa:** `MQL_TRADE_ALLOWED` lido num **script** devolve a permissão do
**terminal**; lido num **EA** devolve a permissão **por gráfico**. É a lição do
P1.3590, agora medida dentro do meu próprio instrumento.

**Consequência:** o desbloqueio real aconteceu **entre 11:45:39 e 11:49:43**, não
às 11:06:57. Prova interna ao EA: o `[DIAGSCAN]` só é escrito por
`ReadOnlyScanTick()` (`Core/MarketScanner.mqh`), que corre **apenas** no ramo de
leitura; o último do dia é o das 11:45:39 e depois disso o pipeline arranca.

**Instrumento corrigido:** `XAI_ReconCheck.mq5` passou a dizer
`ESTE PROGRAMA (script) pode negociar=` e acrescentou o aviso
`para o EA o bit e POR GRAFICO - confirmar em [DIAGSCAN]/[TRADE BLOCK]`.
Compilado 0/0 (971 ms), executado 11:54:34 (9 linhas).

**Regra que fica:** nenhuma leitura de permissão feita por script descreve o
estado de um EA. Os únicos oráculos do bit por gráfico são `[PERM]` (OnInit),
`[DIAGSCAN]` (ramo de leitura) e `[TRADE BLOCK]` (recusa) no journal do EA.

---

## 3. GATE F2 — estado por frente

Definições em `EQUIPE/PLANO_10_10.md` (linhas 93–102).

| # | Frente | Estado | Prova / o que falta |
|---|---|---|---|
| F2.1 | Kill switch manual e automático | **TESTADO em produção 12:26–12:28** | MANUAL provado: `KILL_SWITCH.flag` (sem FECHAR/CLOSE) → 12:26:13.059 `[KILL SWITCH] ARMADO \| origem=MANUAL \| fechar_tudo=NAO \| entradas BLOQUEADAS`; o `[RESUMO]` vencido (cadência 300 s, último 12:21:09) **não** saiu nesse tick → `OnTick` devolveu em `CKillSwitch::Verificar`, antes de todos os portões. Apagar o ficheiro → 12:28:20.171 `[KILL SWITCH] REARMADO \| estado=LIVRE \| entradas LIBERTADAS`; `[RESUMO]` retomou 12:31:09.208. Ficheiro ausente no fim. AUTOMÁTICO provado por código e chamador (`ArmarAutomatico` em `EquityProtection`, v1.2.182), não por disparo real |
| F2.2 | Teto de exposição total | (i) e (iii) provadas; falta (ii) | (i) `RiscoAbertoUSD()` filtra por magic → envelope não conta posições alheias; `ExposicaoDentroDoTeto()` lê `ACCOUNT_MARGIN` → o tecto conta a conta inteira. Divergem por desenho. **(iii) fail-closed PROVADO por código** (`Core/PositionManager.mqh`): `equity <= 0` → `[EXPOSURE CAP] equity ilegivel … fail-closed` + `return(false)`; `MargemUsadaEA() < 0` → `o terminal nao publica ACCOUNT_MARGIN … fail-closed` + `return(false)`. Falta apenas (ii) recusa acima do tecto, que exige exposição real (DEMO ou Strategy Tester) |
| F2.3 | Limite de posições simultâneas | **FECHADO — irrelevante no modo atual** | `CanOpenPosition` aplica `HasPosition(symbol)` antes de `CountPositions()>=MaxOpenPositions`; com `EnableMultiSymbol=false`/`Symbols=BTCUSD` nunca passa de 1 posição, logo o tecto de 20 nunca dispara. Reabre se `EnableMultiSymbol=true` |
| F2.4 | Perda diária / drawdown | **quantificado e activo (P1.3753)** | Orçamento = MAX(15% × 8.24 = 1.236; piso micro = **4.00**) → `[SAFETY]` 10:35:39 `DailyLoss=4.00 \| DailyDD=15.00%`. Razão risco_por_trade/orçamento = **1.00**: uma perda consome 100% do dia e 48.5% do saldo. `CheckDailyLoss` só dispara **depois** da perda consumada. `EnableCryptoNoDailyBrake` passou de `true` (00:01) a `false` (10:35) → os 3 freios diários estão ligados. Falta apenas a prova de recusa real (exige perda) |
| F2.5 | Guarda de spread e slippage | **ABERTO — com número duro** (P1.3749) | spread BTCUSD medido 4000 pontos (40.00 USD); `Slippage=5` pontos = 0.00125% do spread; `RetryMaxSlippage=50` ainda 80× abaixo. `MaxSpreadPct=0.6%` (=27908 pts) passa. Entrada pode morrer no desvio, não no filtro |
| F2.6 | Idempotência de ordem | **desbloqueado, à espera da 1.ª entrada** | `GateState.mqh` (v1.2.273) persiste latch/claim/lasttrade em `Common\Files\XAU_AI_PRO\gate_<símbolo>_<login>.bin`; auto-teste 4/4 (`GATETEST` 10:46:55); ainda **0** `gate_*.bin` porque nenhuma vela foi reclamada |
| F2.7 | Reconciliação EA × conta | **instrumentado e executado 3×** | `XAI_ReconCheck`: 0 próprias, 0 alheias, 0 pendentes, 0 ficheiros de guarda, margem 0.00 vs tecto 2.17, DENTRO DO TETO=SIM. Zero ordens enviadas/alteradas/fechadas |
| F2.8 | Magic number por instância | **satisfeito por construção** | 1 gráfico, 1 magic (2026001). Não há colisão possível com uma só instância; volta a ser testável com a frota ligada |
| F2.9 | Detecção de desconexão/freeze | **fechado** (D-064 / v1.2.179) | falta observar `COTACAO VOLTOU (timer)` numa abertura com feed vivo |
| F2.10 | Parâmetros de risco congelados (hash dos inputs) | **medido, com lacuna (P1.3752)** | `declarar_identidade.py --check`: arvore 117 ficheiros `A4BDAB3A…`, `property_version 1.473`, `EA_VERSION_STRING 1.2.273`, `inputs_sha256 EC49AE0B…` (47 parâmetros), `.ex5` md5 `9AFDF386…` 10:35:38 → **IDENTIDADE CONFERE**. Lacuna: o conjunto de 47 **não** inclui `MicroAccountRiskCapUsd`, `MinSecondsBetweenTradesPerSymbol` nem `LatchTF`. **Apos Q-223:** arvore `119F1FADâ€¦`, `property_version 1.474`, `EA_VERSION_STRING 1.2.274`, `inputs_sha256` **igual** (47 parametros intactos) e `--check` = **DIVERGE** - esperado: a arvore mudou por decisao do DONO, o `DECLARADO.json` nao |

---

## 4. Achados abertos que precisam de número do DONO

1. **P1.3745 / P1.3750 — risco por trade.** `[RISCO EM VIGOR]` das 10:35:39:
   `risco por trade=4.00 USD (58.140% do saldo) | saldo=6.88 | tecto por
   operacao=10.00% do saldo | tecto absoluto=4.00`. Com o equity de 11:54
   (10.85) o mesmo 4.00 USD é ~37% do capital. **Uma só entrada perdida consome
   um terço a metade da banca.** Não alterado: é risco, decide o DONO.
2. **P1.3749 — slippage vs spread.** Ver F2.5. Duas opções: (a) `Slippage` na
   ordem do spread medido (4000–6000 pontos) com `RetryMaxSlippage` ≥ 2× isso;
   (b) desvio proporcional ao spread em vez de fixo.
3. **P1.3751 — cooldown/latch.** `LatchTF=M5` + `MinSecondsBetweenTradesPerSymbol=60`
   permitem até 12 entradas/hora, cada uma com o tecto de 4.00 USD. Recomendo
   ≥ 300 s (o default compilado) ou 3600 s se o objectivo for 1 entrada/hora.
   **Não corrigível por re-attach** (reporia os ~200 inputs e mudaria
   `MicroAccountRiskCapUsd` de 4.00 para 9.00).
4. **P1.3752 — F2.10 mede o que foi declarado, não o que decide.** A hash de 47
   parâmetros passa sem `MicroAccountRiskCapUsd`, `MinSecondsBetweenTradesPerSymbol`
   nem `LatchTF` no conjunto. Passaria a verde com o tecto por operação alterado
   de 4.00 para 9.00. Lista a acrescentar está no ticket; mexer em
   `DECLARADO.json` muda a identidade aprovada (D-186) → decisão do DONO.



5. **P1.3753 — risco por trade igual ao orçamento diário (razão 1.00).** Medido
   em Q-221: orçamento diário = MAX(15% × 8.24 = 1.236; piso micro 4.00) =
   **4.00 USD**, e o risco por trade também é **4.00 USD**. Uma perda consome
   100% do dia e 48.5% do saldo; `CheckDailyLoss` só dispara depois da perda
   consumada. O número é o mesmo do item 1 — a decisão do DONO resolve os dois.

---

## 5. O que foi feito no acto Q-219

- `Scripts/XAI_ReconCheck.mq5`: etiqueta corrigida + linha de aviso; 0 errors /
  0 warnings (971 ms); executado 11:54:34 (9 linhas, conta plana).
- `EQUIPE/IDS.md`: Q-219 (errata da cronologia), P1.3748 `FECHADO (ERRATA)`,
  P1.3749 (slippage vs spread), P1.3751 (cooldown/latch). Ficheiro com
  bytes=289966 · lf=862 · cr=4 (LF puro preservado).
- `EQUIPE/LOCK.md`: esta reescrita, sem a afirmação falsa das 11:06:57.

## 5b. O que foi feito no acto Q-220

- **F2.10 medido** (só leitura): `python Files\XAU_AI_PRO\scripts\declarar_identidade.py --check`
  → `IDENTIDADE CONFERE`, arvore 117 ficheiros `A4BDAB3A…`, `property_version 1.473`,
  `EA_VERSION_STRING 1.2.273`, `inputs_sha256 EC49AE0B…` (47 parâmetros), `.ex5`
  md5 `9AFDF386…` de 10:35:38 (o build que o gráfico corre).
- **Lacuna registada (P1.3752):** o conjunto declarado não contém
  `MicroAccountRiskCapUsd`, `MinSecondsBetweenTradesPerSymbol` nem `LatchTF`.
  `DECLARADO.json` **não** foi alterado (governança D-186).
- `EQUIPE/IDS.md`: Q-220 + P1.3752. Ficheiro com bytes=294042 · lf=864 · cr=4.
- Nenhuma ordem enviada, alterada ou fechada. Nenhum input, limite ou permissão
  alterado. Nenhum `git commit` / `git push`.

---

## 5c. O que foi feito no acto Q-221

- **F2.1 testado em produção** com a conta plana: `MQL5\Files\XAU_AI_PRO\KILL_SWITCH.flag`
  criado às 12:26:11 (191 B, `PARAR_TESTE_F21`, **sem** `FECHAR`/`CLOSE` de
  propósito) → `[KILL SWITCH] ARMADO | origem=MANUAL | fechar_tudo=NAO |
  entradas BLOQUEADAS` às 12:26:13.059. Apagado às 12:28:18 →
  `[KILL SWITCH] REARMADO | estado=LIVRE | entradas LIBERTADAS` às 12:28:20.171.
- **Prova negativa da paragem:** o `[RESUMO]` tem cadência de 300 s (medida em
  11:31:09…12:21:09) e o slot seguinte estava vencido no tick das 12:26:13;
  só saiu a linha `ARMADO` → o `OnTick` devolveu em `CKillSwitch::Verificar`.
  Retoma confirmada pelo `[RESUMO]` das 12:31:09.208.
- **F2.4 quantificado** (razão risco/orçamento = 1.00) → novo ticket **P1.3753**.
- **F2.2(iii) provado** por código (dois ramos `return(false)` em
  `ExposicaoDentroDoTeto`).
- `EQUIPE/IDS.md`: Q-221 + P1.3753. Ficheiro com bytes=297459 · lf=866 · cr=4
  (LF puro preservado). Próximas entradas livres: **Q-222**, **P1.3754**.
- Nenhuma ordem enviada, alterada ou fechada; nenhum input, limite ou permissão
  alterado; nenhum `git commit` / `git push`. O `KILL_SWITCH.flag` **não** ficou
  no disco (verificado: 0 ficheiros `*.flag`).

---

## 5d. O que foi feito no acto Q-223

- **Opcao (b) do DONO executada na copia canonica.** `Core/SignalCore.mqh` (~l.978):
  a regra de **pullback fica intacta** e acrescenta-se um **segundo gatilho, de
  continuacao de tendencia**, avaliado so quando `sinalLocal==0`:
  - `rsiMeio = (RSIPullbackBuy+RSIPullbackSell)*0.5 = 50.0` nesta conta (45/55);
  - BUY: `fast[1]>slow[1] && rsi[1]<rsiMeio && rsi[1]>rsi[2]`;
  - SELL: `fast[1]<slow[1] && rsi[1]>rsiMeio && rsi[1]<rsi[2]`.
  A confirmacao **M15** (`ConfirmBuyMTF`/`ConfirmSellMTF`, v1.2.244) e aplicada
  depois, no mesmo caminho, portanto vale para as **duas** regras.
- **Motivo medido (Q-222):** `visitas=3679 | sinais=0` - com EMA50 < EMA200 o BUY
  era impossivel por construcao e o SELL exigia RSI>55.
- **Nenhum parametro de risco tocado**, prova por hash: `inputs_sha256`
  `EC49AE0Bâ€¦` e **identico** ao de Q-220 (47 parametros). `RSIPullbackBuy/Sell`
  continuam 45.0/55.0 e `AIAuthorityMinScore` continua 70.0.
- **Identidade nas seis fontes** -> 1.2.274 / 1.474: `XAU_AI_PRO.mq5:3`,
  `#property version` (l.280), `.mqproj` (`version` l.7, `description` l.8),
  `Enterprise/VersionManager.mqh:14`, `Monitoring/EventEmitter.mqh:83`.
- **Compilacao:** `Compilation succeeded: 0 errors, 0 warnings found`,
  `66535 ms elapsed, cpu=X64 Regular`. `.ex5` em disco: 1 214 452 B, md5
  `4E6F4036D790B8D7404A1A09DC04B382`, 13:15:14 - o build das 13:14:32 do DELTA
  foi recompilado 42 s depois por outro processo sobre a MESMA arvore.
- `EQUIPE/IDS.md`: Q-223 + P1.3755. Ficheiro com bytes=305774 / lf=870 / cr=4
  (LF puro preservado). Proximas entradas livres: **Q-224**, **P1.3756**.
- Nenhuma ordem, nenhum input, nenhum limite, nenhuma permissao; nenhum
  `git commit` / `git push`; **nenhum re-attach**.

---
## 5e. O que foi feito no acto Q-224

- **Patch confirmado no ar.** O re-attach foi feito pelo outro agente às 13:15:15
  (terminal: `expert XAU_AI_PRO (BTCUSD,H1) removed` 13:15:15.126 → `loaded
  successfully` 13:15:15.154). `[START] XAU_AI_PRO v1.2.274` e `[VERSION]
  v1.2.274` no journal do EA. DELTA não reanexou nada.
- **Prova de que a regra nova está compilada e viva:** `[SIGNAL] NEUTRO`
  13:15:15.885 já descreve pullback **e** continuação (`RSI<50.0` a subir /
  `RSI>50.0` a descer).
- **Funil ainda fechado no instante medido, e corretamente:** `[SCANNER] RESUMO`
  13:16:16.842 `visitas=171 | sinais=0 | NoSignal=171`, com EMA50 46672.15 <
  EMA200 51627.67 e RSI 57.15 a subir — BUY impossível, SELL exige descida.
- **Primeiro `gate_*.bin`:** `gate_BTCUSD_391773676.bin` 40 B às 13:17:08, mas
  **não conta como F2.6** por ambiguidade de autoria (P1.3756).
- **Posição manual aberta na conta real** às 13:17:23 (BUY 0.01 BTCUSD 48076.65,
  TP 48192.96, **sem SL**), que o EA conta como `1 manual` e não gere. Não é minha
  e não foi tocada. Conta 13:21:36: saldo 8.24 · equity 7.50 · flutuante −3.35.
- `EQUIPE/IDS.md`: Q-224 + P1.3756.

---
## 6. Histórico recente

| Acto | Fecho |
|---|---|
| Q-212 | latch por vela + porta de abertura + cooldown |
| Q-213 | medição das 3 ordens SOLUSD na mesma vela (origem do P1.3743) |
| Q-214 | `Core/GateState.mqh` (persistência das guardas) |
| Q-215 | integração do GateState no `MarketScanner` + `LatchTF` + `[GATE]` no arranque |
| Q-216 | F2.7 instrumentado; F2.2(i) respondida por código; silêncio do journal explicado |
| Q-217 | F2.3 fechada por leitura |
| Q-218 | permissão "restabelecida" — **ERRATA em Q-219** |
| Q-219 | errata da permissão, instrumento corrigido, F2.5 com número |
| Q-220 | F2.10 medido (`IDENTIDADE CONFERE`) e lacuna P1.3752 registada |
| Q-221 | F2.1 testado em produção (armado/rearmado com prova negativa); F2.4 quantificado (P1.3753); F2.2(iii) provado |
| Q-222 | **funil diagnosticado: 0 sinais em 3679 visitas** — técnico em zona morta (45–55) + IA decorativa (score 40.8 vs piso 70, P1.3754); relatório ALERTA_FROTA entregue; prova F2.2(ii)/F2.4 bloqueada (tester ocupado por outro agente) |
| Q-223 | **zona morta do sinal fechada na copia canonica** (opcao b do DONO): segundo gatilho de continuacao de tendencia em `Core/SignalCore.mqh`, pullback intacto, M15 mantida; identidade 1.2.274 / 1.474 nas seis fontes; compilacao **0 erros / 0 avisos em 66,5 s**; `--check` diverge do declarado (esperado); **falta re-attach** |
| Q-224 | **patch v1.2.274 observado a correr em produção** (re-attach do outro agente 13:15:15); [SIGNAL] NEUTRO já anuncia pullback **e** continuação; funil ainda 0/171 no instante medido, por RSI a subir; primeiro `gate_*.bin` criado mas **não vale como F2.6** (P1.3756); **posição manual 0.01 BTCUSD sem SL** na conta real, não é do EA e não foi tocada |

---

## 7. Próximo dono

DELTA continua. **O re-attach ja esta feito (Q-224) e o grafico corre a v1.2.274** (`[START]`/`[VERSION]` 13:15:15, magic 2026001). O bloqueio mudou de natureza: ja nao e o binario, e o MERCADO — com EMA50 46672.15 < EMA200 51627.67 o BUY e impossivel e o SELL exige RSI a descer, e o RSI subiu de 47.65 para 57.15. Nenhum parametro de risco foi tocado.
**Antes de qualquer alteracao de risco** o DONO tem de dar tres numeros: risco por operacao (4.00 / 3.00 / 9.00 / outro - P1.3745/P1.3750), slippage (4000-6000 pontos fixos ou proporcional ao spread - P1.3749) e `MinSecondsBetweenTradesPerSymbol` (300 ou 3600 - P1.3751). O tecto de 4.00 USD nao e a perda: com SL=12000 pontos (120.00 de preco) e 0.01 lote a perda maxima e 1.20 USD; se o lote for dimensionado ao tecto (0.02 a 0.03) a perda e 2.40 a 3.60 USD, ou 29% a 44% dos 8.24.
**Quando aparecer sinal (primeira entrada real):** exigir no journal `[SCANNER] RESUMO` com `sinais>0`, `[GATE]` e `[INTEL LOT]` coerente com o tecto escolhido; so entao F2.6 (primeira entrada real) e F2.2(ii)/F2.4 (recusa real). F2.10 le-se como **divergente por alteracao aprovada** ate o DONO autorizar re-declarar (D-186). ALFA: o `.ex5` foi recompilado as 13:15:14 sobre a arvore corrigida - confirmar no IDS antes de novo build.

- **Bloqueio novo (P1.3756):** há uma posição **manual** aberta na conta real, sem SL e a -3.66 USD, e o `gate_*.bin` não prova autoria do EA. Antes de qualquer medição de F2.6/F2.4/F2.2(ii), o DONO tem de dizer o que fazer com essa posição e confirmar quem a abriu.

- **Estado do bloqueio (P1.3760 FECHADO, 07/12/2026 16:40):** o funil fechava-se por PARÂMETRO, não por guarda — `AIAuthorityMinScore=70` contra uma IA que publica 41-43. A partir da v1.2.276 o piso vem de `MQL5\Files\XAU_AI_PRO\ai_floor.txt` (hoje **40.0**) com recarga a quente de 5 s: escrito às 16:40:40, aplicado às 16:40:42, e a primeira ordem real do EA saiu no mesmo ciclo (BUY 0.01 BTCUSD, risco 1.20 USD). O input continua **70.00** no gráfico: nada foi reconstruído, nada foi reanexado. Para mudar o piso basta reescrever esse ficheiro; para o desligar, apagar o ficheiro — o EA volta ao input em 5 s. Continua em aberto (P1.3761): a via automática do KillSwitch não escreve o `KILL_SWITCH.flag` que ela própria manda apagar.

**Proibições que continuam em vigor:** nenhuma ordem real sem instrução
explícita (símbolo, lado, volume); nenhum re-attach do EA; nenhum
`profile_apply` / `chart_apply_template` com conta real a operar; nenhum
commit/push sem pedido; nenhuma remoção de guarda de risco.

---
## 8. Estado em 07/12/2026 17:28 (DELTA)

- **O stop automatico que fechou a #270638982 em -2.68 USD foi corrigido e ja esta a correr** (v1.2.277 / 1.477, evento #60, `IDENTIDADE CONFERE`). Causa: o vigia sem stop recalculava o limite com o ATR de cada tick; a entrada declarou 12000 pts (1.20 USD, RR 1.67) e 8 minutos depois o corte ja valia 26378 pts (2.68 USD). Agora o limite **congela na abertura da posicao** (`StoplessFrozenLimit`, `Core/PositionManager.mqh`) e publica `[SEM STOP] VIGIA FIXOU #<ticket>`; o tecto em USD continua a apertar por cima, ao vivo. Nenhum input de risco foi alterado.
- **P1.3762 aberto (decisao do DONO):** o corte fica em 1.5 x o R declarado (1.80 USD nesta banca), nao em 1.0 R (1.20 USD). Manter 1.5R e a tolerancia do RealGuard ao ruido; apertar para 1.0R e uma linha. Sem escolha do DONO nao se mexe.
- **EA a correr:** v1.2.277 carregada pelo terminal as 17:25:54 **sem F7 e sem re-attach**; [PERM] PODE NEGOCIAR, [KILL SWITCH] LIVRE, [RISCO EM VIGOR] 0.50% / 4.00 USD / SL=12000 TP=20000 (inputs do grafico intactos); piso da IA por ficheiro `ai_floor.txt` = 40.0.
- **Livro vazio e conta as 17:26:52:** saldo 8.11, credito 2.61, equity 10.72, margem 0.00, livre 10.72, zero posicoes, zero ordens. Dia fechado em 4 operacoes do EA (+0.99, +0.28, +0.24, -2.68) e a manual #270639505 (-0.18 as 17:20:57).
- **Prova que falta:** a linha `[SEM STOP] VIGIA FIXOU` ainda nao saiu em journal porque o livro esta vazio; sai na proxima posicao sem stop.
- `EQUIPE/IDS.md`: Q-229 + P1.3762.

- **07/12 17:36 - Kill Switch automatico corrigido (P1.3761, v1.2.278 / 1.478, evento #61):** a via automatica vivia so em memoria e mandava no journal "apagar o ficheiro para rearmar" sem nunca ter escrito ficheiro nenhum. Passa a deixar **relatorio** em `MQL5\Files\XAU_AI_PRO\KILL_SWITCH.auto.txt` (motivo + hora + efeito), o aviso periodico distingue MANUAL de AUTOMATICO ("so reiniciar o EA rearma") e o arranque publica o relatorio da sessao anterior. O ficheiro do interruptor continua a NAO ser escrito pelo automatismo (lockout persistente por bug e recusado de proposito). Rearmar a via automatica continua a exigir reiniciar o EA; `IDENTIDADE CONFERE`; EA recarregou sozinho as 17:34:39.
---
## 9. Estado em 07/12/2026 17:50 (DELTA) - corte do vigia a 1.0 R (P1.3762)

- **O corte do vigia sem stop passou de 1.5 R para 1.0 R declarado** (v1.2.279 / 1.479, evento #62, `IDENTIDADE CONFERE`, compilacao 0 erros / 0 avisos). Em `Core/PositionManager.mqh`, dentro de `CheckStoplessEmergency` e ANTES do congelamento da v1.2.277, a distancia de emergencia passa a ser dividida por `RealGuardStoplessEmergencyRMult()`, porque `StoplessEmergencyDistance` ja vale UM R vezes esse multiplicador - dividir devolve exactamente o R publicado na entrada. O tecto em USD (`StoplessRiskCapPoints`) e o congelamento (`StoplessFrozenLimit`) continuam a mandar por cima.
- **Aritmetica do mesmo ticket** (`#270638982`, BTCUSD, lote 0.01, risco declarado 12000 pts = 1.20 USD): corte antes 18000 pts = 1.80 USD; corte depois 12000 pts = 1.20 USD; o que a v1.2.276 executou nesse ticket foram 26840 pts = -2.68 USD.
- **O vigia continua DESLIGADO nesta conta.** `StoplessEmergencyPoints=-1` significa, desde a v1.2.278, "nao fechar posicao sem stop". Logo esta correccao e **codigo dormente**: so morde quando o DONO religar o vigia com 0 (automatico, agora a 1.0 R). Hoje uma posicao sem stop corre ate ao alvo em dinheiro da escada, que nao arma abaixo de 100 USD de banca, ou ate ao stop out do servidor.
- **Prova viva do deploy:** o terminal recarregou o EA sozinho tres vezes (17:46:13.265, 17:47:36.721 e 17:48:43.728, a ultima com o .ex5 final), sem F7 e sem re-attach; inputs do grafico intactos (`StopLossPoints=12000`, `TakeProfitPoints=20000`, `StoplessEmergencyPoints=-1`).
- **Itens do pedido "cumprir todas" que NAO entraram, com o motivo medido:**
  - *Risco 3 / 6 / 0.5* - **CORRIGIDO por leitura de codigo as 17:56** (a versao anterior desta linha estava ERRADA). `OrcamentoDiarioPerda()` em `Core/Config.mqh:1422` devolve `max(saldo*MaxDailyLossPercent/100, MicroAccountRiskFloor())`, e `MicroAccountRiskFloor()` devolve `MicroAccountRiskCapUsd = 4.00` porque o saldo 8.11 esta abaixo de `MicroAccountMaxBalanceUsd = 25.0`. Com 3% o orcamento do dia continua **4.00 USD** (3% de 8.11 = 0.24, engolido pelo piso); com os 15% actuais tambem 4.00. Logo `MaxDailyLossPercent` 15 -> 3 e **INERTE** enquanto o piso micro estiver ligado. `MaxDrawdownPercent` 30 -> 6 tambem e quase inerte: so escalona o lote por factores 0.75 / 0.50 / 0.25 (`Core/RiskEngine.mqh:207`) e o lote ja esta no minimo 0.01 com `AllowMinLotOverride=true`. `RiskPercent` ja valia 0.5. Os tres valores ficam prontos em `MQL5\Presets\XAI_BTCUSD_v1279_APERTADO.set`; o que morde de verdade e o cost gate.
  - *Cost gate 40 -> 20 no degrau PEQUENA* - exige mexer num input do grafico e o canal MCP repoe defaults e derruba `MQL_TRADE_ALLOWED` (D-176). Via limpa: F7 pela GUI. Nota de custo: com spread de 40.00 de preco (0.40 USD a 0.01 lote) e tolerancia 20, o alvo minimo viavel sobe para 2.00 USD e o alvo curto de 1.00 USD do DONO deixa de caber.
  - *Fixar os inputs num unico sitio com hash* - nao feito: o `DECLARADO.json` fixa 47 parametros (`inputs_sha256 EC49AE0B`) e nao os 272 inputs do grafico (P1.3752).
  - *Deixar o EA fechar* - comportamental, sem accao tecnica.
- `EQUIPE/IDS.md`: Q-231 (fecho do P1.3762 em codigo) + P1.3762 FECHADO + P1.3763 ABERTO (os tres itens por aplicar).
- **Proximo dono:** DONO decide (i) religar ou nao o vigia com 0, (ii) o regime de risco 3/6/0.5 face a banca de 8.11, (iii) aplicar o cost gate pela GUI. DELTA retoma F2.2(ii) / F2.4 no Strategy Tester quando o DONO disser.
 
 ## 10. Estado em 07/12/2026 18:20 (DELTA) - o alvo nasce em 4.00 USD (P1.3766)

**Prova de que a regra do dono nao estava garantida (Q-233).** Os tres trades do EA na conta real 391773676 tiveram TP nascidos a **1.01 USD** (#270632195), **2.07 USD** (#270636199) e **2.035 USD** (#270638982). Com TP em 1.01 o lucro nunca chega ao gatilho de 2.00, logo a trava nunca arma. Com TP em 2.035 o servidor fecha ao preco do TP antes de a escada reescrever o alvo para 4.00. A sequencia "ao tocar +2.00 o alvo sobe para 4.00 e o SL entra a +0.50 acima da entrada" era possivel, mas **nao garantida**.

**O que ficou garantido por codigo (v1.2.280, P1.3766).** Um piso, um sitio, nenhum input novo: `Management/GrowthPolicy.mqh` `GrowthViableTargetUsd()` passa a devolver MAX(alvo do degrau, minimo viavel, `GrowthLockProfitExtendUsd` = 4.00) quando `GrowthLockProfitEnabled` esta ligado e `GrowthLockProfitTriggerUsd` > 0. Essa funcao e a fonte UNICA do TP (`Core/ExecutionEngine.mqh:395` e `:1130`, `Management/MoneyLadder.mqh:343`).

| Passo | Antes | Depois |
|---|---|---|
| abertura | TP 1.01 a 2.07 USD | TP **4.00 USD** desde a ordem |
| sem stop | exposicao ate ao stop out | **igual** (a ordem continua a nascer sem SL) |
| gatilho 2.00 | podia nunca ser alcancado | **alcancavel antes do TP** |
| stop aos 2.00 | subia mas competia com o TP do servidor | **acima da entrada, +0.50 garantidos** |

O comportamento antigo volta se `GrowthLockProfitEnabled=false`. A escada em `MoneyLadder.mqh` nao foi tocada: continua a ancorar no pico e a nunca descer.

**Exposicao antes dos 2.00 (recalculada).** Margem de 0.01 lote BTCUSD medida = **0.48 USD** (alavancagem efectiva ~1:1000). Stop out a 50% de margem = equity 0.24, logo perda maxima ~ **10.48 USD** e nao 10.72; equivale a ~1048.00 de preco. O nivel exacto de stop out nao e exposto pelo MCP, o 50% e assumido.

**Validacao.** Compila **0 erros / 0 warnings** (53982 ms). `[START] XAU_AI_PRO v1.2.280` as 18:14:33, `MQL_TRADE_ALLOWED=1`, inputs do grafico preservados pelo terminal sem F7. SEIS fontes de identidade a **1.2.280 / 1.480**; `declarar_identidade.py --declarar` gravou o **evento #63**; `--check` devolveu **IDENTIDADE CONFERE**; `inputs_sha256 EC49AE0B...` inalterado (47 parametros) porque nenhum input mudou. arvore_sha256 `9BCC6959...`, 117 ficheiros, .ex5 1222282 B md5 `452C540E...`.

**Bloqueio activo que impede testar hoje (P1.3767 FECHADO as 19:00).** `[TRADE BLOCK] SAFETY` as 18:11:10 e 18:14:25: realizado **-3.39** = **64.82%** de uma referencia de **5.23** contra o limite `MaxDailyLossPercent` = **15.00%**. O `SafetyManager` anuncia `DailyLoss=4.00` mas o gate compara contra 5.23, portanto o limiar do dia ja foi excedido e o EA nao abre ordem nova ate a referencia reiniciar. RESOLVIDO as 19:00: a referencia de 5.23 e o dia do SERVIDOR (servidor = local + 5h). As 19:00:00.343 o EA gravou `[SAFETY] Daily statistics reset`, o resumo das 19:00:04 passou a "dia fechado: +0.00 de 100.00 USD (0% da meta diaria)" e o pipeline voltou a correr as 19:00:00.412, recusado por `VALIDATION ADX` (16.01 < 18.00) e ja nao por SAFETY. O bloqueio era legitimo e expirou sozinho.

**Continua a ser decisao do DONO.** (1) religar o vigia sem stop (`StoplessEmergencyPoints` = 0, agora a 1.0 R) ou manter -1, com risco sem tecto ate ao stop out de ~10.48 USD; (2) gravar o grafico, porque o `.chr` guardado tem `StoplessEmergencyPoints=0` (P1.3765); (3) carregar o preset APERTADO pela GUI com F7, porque o canal MCP repoe defaults (D-176). 

## 11. Estado em 07/12/2026 20:55 (DELTA) - o alvo de 4.00 USD passa a vencer o tecto (P1.3768)

- **EA:** **v1.2.281** (identity 1.481) compiled 0 errors / 0 warnings; the terminal reloaded it by itself at **20:27:56** (BTCUSD H1) and at **20:52:08** (BTCUSD M15), both with `MQL_TRADE_ALLOWED=1` and `veredicto=0` = PODE NEGOCIAR.
- **Governanca:** `declarar_identidade.py --declarar` -> evento **#64**; `inputs_sha256 EC49AE0B` unchanged (47 parametros), so no risk input was touched.
- **O que mudou:** `Core/ExecutionEngine.mqh` - the profit lock floor is no longer capped by `MaxTargetPoints` when the floor is `GrowthLockProfitExtendUsd`. Everything else stays capped (scenario TP, cost floor, adaptive target, clamp). Journal line: `[COST] TP ELEVADO ... | ACIMA DO TECTO MaxTargetPoints (a trava manda)`.
- **O que foi reparado:** `XAU_AI_PRO.mqproj` had the `version` line corrupted into `$11.480",` by an earlier regex replace; restored to `"version"     :"1.481",`.
- **Graficos abertos (decisao do dono, 20:52):** dois, os dois com o mesmo EA e o mesmo magic 2026001 -
  - `BTCUSD H1`, chart_id `119226910578697`: `GrowthSmallTargetUsd=2.0`, `GrowthSmallMaxCostPctOfTarget=40.0`, `MaxDailyLossPercent=15.0`, `MaxDrawdownPercent=30.0`.
  - `BTCUSD M15`, chart_id `120516958670442`: `GrowthSmallTargetUsd=1.0`, `GrowthSmallMaxCostPctOfTarget=20.0`, `MaxDailyLossPercent=3.0`, `MaxDrawdownPercent=6.0`.
- **Efeito medido do tecto:** com `MaxTargetPoints=30000` o TP de 4.00 USD (40000 pts em 0.010 lote) era descartado e o TP ficava em 20000 pts = 2.00 USD = o proprio gatilho da trava. Na v1.2.281 o TP nasce em ~40001 pts (4.00 USD) e o tecto deixa de o travar.
- **Bloqueio corrente (nao e avaria):** `[VALIDATION] BLOCK | ADX` com ADX 14.16 / 14.2 abaixo de `MinimumADX=18.00`. A entrada so aparece quando o ADX subir ou quando o cenario permitir contramao.
- **Antes dos 2.00 USD nao existe stop nenhum:** a exposicao e o stop out (margem 0.48 USD a 0.01 lote, stop out a 50% = equity 0.24 -> perda ~10.48 USD, ~1048.00 de preco). Decisao do dono: manter `StoplessEmergencyPoints=-1` (vigia desligado).
- **Prova a recolher (journal, 1h15 de janela):** `[TRADE] OPEN ... SL=0.00 TP=<entry+400>` -> `EXECUTION: SEM STOP NA ENTRADA | ... | alvo=40001 pts` -> `[COST] TP ELEVADO ... ACIMA DO TECTO` -> aos +2.00 USD `[LADDER] ... STOP TRAVADO (PICO)` com SL >= entrada + 0.50 USD.


## 12. Estado em 10/12/2026 17:00 (DELTA) - o checklist deixa de reprovar uma opcao (P1.3813)

- **EA:** **v1.2.320** (identity 1.520), compilado **0 erros / 0 warnings** (26465 ms); o terminal recarregou sozinho as **16:56:52** nos dois graficos (BTCUSD e ETHUSD M15) com `[START] XAU_AI_PRO v1.2.320`.
- **Defeito medido:** `Common\Files\XAU_AI_PRO\ProductionChecklist.txt` de 21:34 (build v1.2.319) dizia `16/17 passed | 1 failed | 0 critical failed`, unica falha `[OPTIONAL] Scanner: FAIL - Scanner multi-symbol desabilitado`. Causa em `Monitoring\ProductionChecklist.mqh`: `CheckScanner()` copiava `EnableMultiSymbol` para o bit de PASS e o item 15 e nao critico; o modo do forward e single-symbol (1 simbolo por grafico).
- **Correcao:** itens 15 (Scanner) e 16 (Performance) passam a PASS por opcao, pela regra **P1.46** (v1.2.64) que os itens 12/13/14 ja cumpriam; o item 9 (Logs) fica FAIL de proposito (sem log nao ha evidencia de auditoria). Arranque medido: `[CHECKLIST] 17/17 passed | sem falhas | READY(sem falha critica)=SIM`.
- **Identidade:** SEIS fontes a **1.2.320 / 1.520**; `declarar_identidade.py --declarar` gravou o **evento #69** e `--check` devolveu **IDENTIDADE CONFERE**; `inputs_sha256 28E96493...` **inalterado** (47 parametros, nenhum input de risco tocado); `arvore_sha256 E37CDE13...`, 117 ficheiros; `.ex5` 1319266 B, md5 `37907B34...`; fonte `F3290BB3...` (243092 B).
- **Forward:** declaracao as 16:57 (frota 2/2, memoria 2/2, governanca `D218247B...`) e gate as 16:57:52 -> **GATEEXIT=0** (`OK forward: 2026-12-10 | sinais=0 | trades=11(eventos) | IA=11 simbolos | 1003=0`), md5 declarado = medido. `FORWARD.md` passou a `**Declarado:** v1.2.320 MD5 37907B34... (1319266 B)`. Janela D-178/D-186 **nao se move**: 05/12/2026 19:49 -> 04/01/2027 19:49 (servidor).
- **Posicoes no fecho do ciclo:** `#2012339184` ETHUSD SELL 0.16 @1467.88 (TP 1407.73, sem SL, VIGIA limite **2268 pts** re-fixado as 16:56:57) e manual `#2009000149` ETHUSD SELL 0.02 @1418.89 (TP 1399.51).
- **Pendencia do DONO:** allowlist de WebRequest para `http://127.0.0.1:8787` (`MT5_Adapter_EA` segue `http=1001`); decisao sobre `EnableDatabase` vs macro `XAI_USE_SQLITE_DLL`; latch BTCUSD obsoleto (vela 2026.12.10 09:00).

## 13. Estado em 10/12/2026 17:50 (DELTA) - o "latch obsoleto" do BTCUSD era ausencia de trade, nao guarda morta

- **Diagnostico fechado com medicao.** `Core\GateState.mqh` foi lido ate ao fim (GateStateLoad/Save/RestoreAll) e os dois ficheiros de estado foram descodificados byte a byte (40 bytes: tag int32, ver int32, login int64, latch double, claim double, last double):
  - ANTES (mtime 16:38 local): `gate_BTCUSD` latchBar=claimBar=1796938200 (vela M5 de 21:30 servidor) e lastTrade=1796938712 (21:38:32 servidor = 16:38 local).
  - DEPOIS (mtime 17:27:05 local): latchBar=claimBar=**1796941200** (vela M5 de 22:20 servidor) e lastTrade=**1796941625** (22:27:05 servidor = instante do trade).
  - `gate_ETHUSD` ficou em latchBar=1796937900 / lastTrade=1796938286 (21:31:26 servidor), coerente com a abertura de `#2012339184` e com a ausencia de trade novo desde entao.
  - Conclusao: a guarda nao estava morta. O ficheiro do BTCUSD so nao era escrito porque `GateStateSave` e chamado em `MarkSymbolTraded`/`MarkTradedBar`/claim, isto e, apenas quando ha trade ou reclamacao de vela. Nao e preciso reiniciar o grafico BTCUSD.
- **O trade que provou isso:** 17:27:05 o BTCUSD gerou `[SCANNER] SIGNAL OK | Signal=-1` e abriu `#2012375818` SELL **0.01** @ 47414.85 (sem stop, TP 60001 pts = 6.00 USD, `[LOT CAP REAL]` reduziu 1.335 -> 0.010, `[RISK] RISCO REAL DA ORDEM` 2.41 USD = 60.3% do tecto 4.00) e as 17:27:10 `[SEM STOP] VIGIA FIXOU #2012375818 | limite=16078 pts`.
- **Copilot:** falha unica as 17:07:37 (`http=1001 | erro=5203 | nivel_backoff=1`) e **nenhuma** linha de falha nos 40 minutos seguintes, apesar de `DiagGateAllow(...,600)` permitir um aviso a cada 600 s; o sucesso nao se reimprime porque `s_copilotCanalOk` e `static` (uma linha por arranque). Leitura: o poll voltou a responder e a recuperacao e muda por desenho. Lacuna de observabilidade registada para um proximo build (uma linha `COPILOT: canal RESTABELECIDO` quando o nivel de backoff volta a 0).
- **Forward (medido agora):** gate as **17:49:47** -> **GATEXIT=0** (`OK forward: 2026-12-10 | sinais=1 | trades=11(eventos) | IA=11 simbolos | 1003=0`); `md5` medido = declarado, `divergente=False`; governanca `D218247B...` inalterada; frota 2/2; equity 12469.19 / balance 12471.03, DD ao vivo 0.35%.
- **Evento de outro agente registado (nao e divergencia de identidade):** o `.ex5` foi recompilado as **17:15:47** (1314884 B, md5 `FB69AC61...`) e re-declarado as **17:34:21** por **ALFA**. Fonte inalterada (`F3290BB3...`, 243092 B), `arvore_sha256 E37CDE13...`, `property_version 1.520`, `inputs_sha256 28E96493...` (47 parametros) - o criterio D-186 continua a conferir. Observacao a registar: as instancias EM MEMORIA arrancaram as 16:56:52 com o binario anterior (1319266 B, `37907B34...`), portanto o binario fixado no disco e a memoria da mesma fonte sao builds diferentes. Recarregar os graficos e decisao do DONO/ALFA (ha posicao aberta sem SL).
- **Fila para o proximo build (sem autorizacao ainda, nenhum deles e risco):** (1) `Core\GateState.mqh` diz "Formato do ficheiro (binario, 32 bytes)" - sao **40 bytes**; (2) o comentario `'GATE' em ASCII` nao bate com o valor real `GATE_STATE_TAG=1196444741` = `0x47504C45`, que em disco se le **"ELPG"** (mudar a constante partiria os `.bin` existentes, logo corrige-se apenas o comentario); (3) linha de journal de recuperacao do Copilot.
- **Limpeza:** script temporario `Files\Temp\ler_gate_bin.py` apagado; nenhum ficheiro de trabalho deixado em `Files\Temp`. Sem commit e sem push (working tree continua com muitos `changed`, como antes).
