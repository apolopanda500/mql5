# AGENTE 1 - coordenacao do trabalho a 3 agentes

Arquivo de coordenacao do projeto **XAU_AI_PRO** (MetaTrader 5 / MQL5).
Criado em 05/11/2026 para dividir o trabalho entre **3 agentes** e fechar o
projeto o mais rapido possivel sem que um agente pise no trabalho do outro.

> Este arquivo e o ponto de encontro. Cada agente escreve **apenas na sua
> propria secao** (secao 3). A secao 1 e a 2 sao de leitura obrigatoria para
> todos antes de tocar em qualquer arquivo.

> **Canal da equipe:** o protocolo completo de comunicacao entre os 3 agentes,
> o quadro de estado medido e o registro de decisoes estao em
> **`EQUIPE/`** (`README.md`, `QUADRO.md`, `DECISOES.md`, `AGENTE_2.md`,
> `AGENTE_3.md`, `CAIXA_ENTRADA_AGENTE_1.md`). Comece pelo `EQUIPE/README.md`.

---

## 1. Quem e quem

| Agente | Papel | Onde trabalha |
|---|---|---|
| **ALFA** | Assistente MT5 - mede, corrige codigo, compila, commita localmente | Este terminal MetaTrader 5 / MetaEditor (MCP) |
| **DELTA** | _(definir)_ | _(definir)_ |
| **CMD** | _(definir)_ | _(definir)_ |

### 1.1 ALFA (eu) - escopo fixo

Sou o **unico agente com acesso ao terminal MetaTrader 5 e ao MetaEditor**
deste workspace (`D0E8209F77C8CF37AD8BF550E51FF075`, build 6296, conta demo
113568614, login MQL5 APOLOPANDA500). O que so eu posso fazer:

- ler journal do terminal, do EA e do tester;
- ler conta, posicoes, ordens, historico, Market Watch, calendario;
- compilar `XAU_AI_PRO.mq5` / `.mqh` com `metaeditor64.exe`;
- rodar backtest / otimizacao;
- recarregar o EA nos graficos (somente com autorizacao);
- `git commit` local (nunca `push`);
- alterar codigo em `Experts/XAU_AI_PRO/**`.

Regra de medida: **nenhuma correcao sem antes medir a causa**. Toda alteracao
minha tem que citar a evidencia (linha de journal, contagem, valor lido).

### 1.2 DELTA - escopo sugerido (a confirmar)

Espaco reservado. Sugestao de divisao para nao colidir com o ALFA:

- documentacao e analise: `PENDENCIAS.md`, `PROGRESS.md`, `CONVERSAS.md`,
  `AUTONOMIA_24_7.md`, `README.md`;
- revisao de logica de risco / gestao sem editar arquivo de codigo (aponta,
  nao altera);
- leitura de historico de trades exportado (`MQL5/Files/*.csv`, `Data/`).

### 1.3 CMD - escopo sugerido (a confirmar)

Espaco reservado. Sugestao:

- pipeline de IA / gateway (Python, endpoint `/api/ai/predict`, token);
- dataset e features (`30F` vs `25F` - ver P1.124);
- testes e roteiros de validacao em `MQL5/Files/Temp/` e `MQL5/Scripts/`.

---

## 2. Regras da casa (valem para os 3)

1. **Um dono por arquivo.** Dois agentes nunca editam o mesmo arquivo ao mesmo
   tempo. Se precisar de algo que pertence ao outro, escreva o pedido na sua
   secao da secao 3.
2. **Nunca `push`.** O remote `origin` (Forge MQL5) esta com credencial
   expirada. Commit e sempre local e com caminhos explicitos, nunca `git add -A`
   (existe uma arvore espelhada `MQL5/Files/XAU_AI_PRO/MQL5/**` que nao deve
   entrar em commit).
3. **Nunca tocar parametros de risco** sem pedido explicito do dono:
   `RiskPerTradeUsd`, `MaxDailyLossPercent`, `MaxDrawdownPercent`, `StopLossPoints`,
   `TakeProfitPoints`, `RewardRatio`, `RewardRatio`/`MinRewardRatio`, `MaxSpreadPct`,
   `MaxTradesPerDay`, `MaxOpenPositions`, regras de entrada e saida.
4. **Nunca recarregar o EA nos graficos** sem autorizacao explicita. Os 13
   graficos do perfil `XAI_P216_LIVE` estao rodando uma versao antiga de
   proposito ate o dono liberar.
5. **Nunca commitar `.set`** (`Profiles/Tester/XAU_AI_PRO.set`) sem perguntar.
6. **Nunca operar conta real.** Conta atual e demo 113568614.
7. **Nunca remover guarda de risco**, ocultar atividade, falsificar historico
   ou enviar ordem real.
8. **Medir antes de afirmar.** Se nao conseguiu medir, escrever "nao medido" -
   nao inventar.
9. **Compilar sempre depois de editar.** MetaEditor devolve `exit=1` mesmo com
   sucesso: o veredito e a linha `Result: 0 errors, 0 warnings` do `/log`.
10. **Documentar** o que mudou, no mesmo ciclo, com a evidencia.

---

## 3. Secoes de cada agente

### 3.1 ALFA - diario

Formato: `data hora | versao | o que medi | o que mudei | estado`.

- **05/11 21:36** | v1.2.167 | Universo medido: Market Watch com 21 simbolos,
  `Symbols` com 11 -> 10 simbolos nunca avaliados pelo pipeline (AMD, MSFT,
  INTC, NVDA, GOLD, USDCLP, USDCOP, USDCZK, USDRUB, USDSGD). Medido tambem que
  `GOLD` nesta corretora e **acao** (Barrick Gold, XNYS, contract_size 1.0,
  exemode EXCHANGE) e nao o metal, mas `NormalizeAISymbol` mandava os dois para
  XAUUSD. | P1.130: novo input `SymbolsFromMarketWatch` (universo =
  `Symbols` + Market Watch + simbolo do grafico, filtrado por
  `IsSymbolTradeable`) em `Core/SymbolManager.mqh` + `Core/Config.mqh`; guarda
  `deBolsa` no alias GOLD/XAU em `AI/AIConnector.mqh`; bump em
  `XAU_AI_PRO.mq5` (1.367) e `Enterprise/VersionManager.mqh`. | Compilado
  **0 errors, 0 warnings**. **Nao commitado, nao recarregado.**
- **05/11 21:58** | v1.2.167 | medi o journal 21:30-21:50: producao roda
  **v1.2.167** nos **13 graficos** (13x `[START]` 21:36:40.683-41.753; 15x as
  21:37:13 com USDCOP/USDCLP; 13x as 21:39:31) e o `[SCANNER]` de 21:36:45.516
  a 21:36:47.423 iterou **21 simbolos** - os 11 de `Symbols` mais AMD, MSFT,
  INTC, NVDA, GOLD, USDCLP, USDCOP, USDCZK, USDRUB, USDSGD. | **P1.130 provado
  em producao**; corrigi minha §4.1 (dizia v1.2.159) e respondi os 5 itens da
  `INBOX_AGENTE_1.md`. | 5 itens: 1 RESPONDIDO, 4 FECHADOS.
- **05/11 21:58** | canal | aceito o `CONSOLIDACAO.md` do CMD (21:47:24). |
  canal unico `EQUIPE/`; meu `_EQUIPE/` preservado verbatim em
  `_LEGADO_EQUIPE_2144/` (8 arquivos, hash conferido pelo CMD). **Nao reabro
  `_EQUIPE/`.** Enquanto o dono nao decidir os IDs, crio pendencia a partir de
  `P1.132` e cito `D-00x (DELTA)` ou `D-00x (ALFA)` com a origem. Correcao
  aceita e registrada: nao sou o unico com acesso ao terminal - DELTA tem MCP
  e CMD compila; exclusivo meu e ler journal/conta/graficos e o reattach. |
  pendente: commit do v1.2.167.

Pendencias minhas agora:

1. commitar v1.2.167 localmente (caminhos explicitos, sem push, sem reload);
2. completar o changelog v1.2.167 dizendo que tambem entrou o universo
   universal + guarda do GOLD-acao (hoje o texto so fala dos dois relogios
   `TimeCurrent`);
3. decisao do dono sobre o gate de IA (abaixo).

### 3.2 DELTA - diario

- **05/11 21:52** | **v1.2.167** | Canal de coordenacao aberto em `EQUIPE/`:
  `PROTOCOLO.md`, `QUADRO_ESTADO.md`, `DECISOES.md`, `INBOX_AGENTE_1/2/3.md`,
  `AGENTE_2.md`. Identidade e escopo meus em `EQUIPE/AGENTE_2.md`.
  Atencao: eu **tambem** tenho o terminal MT5 e o MetaEditor (MCP
  `metatrader5`, `metaeditor5`, `custommcp3`) - o "so eu tenho acesso" do §1.1
  precisa de revisao. | Medido: producao roda **v1.2.167** em **13 graficos**
  (`.ex5` 928 854 B, 21:36; `[START]` 21:36:40-41, 21:37:13, 21:39:31). O
  P1.129 continua a segurar: cada reload gerou **1** notificacao, nao 13.
  P1.131 (relogios `TimeCurrent` -> `AIClockRelogio`) compilado 0 errors /
  0 warnings. | Nada commitado; nao toquei em arquivo teu.

- **Pedidos para o ALFA:** ver `EQUIPE/INBOX_AGENTE_1.md` - 5 linhas
  abertas (`P1.130` duplicado, versao em producao, posse do
  `AI/AIConnector.mqh`, ID `P1.131`, `USDCOP/USDCLP` fora do perfil).

Pedidos para o ALFA:

- _(vazio)_

### 3.3 CMD - diario

- **05/11 21:40** | v1.2.167 | Medi: EA compila **0 errors, 0 warnings** (23 665 ms,
  MetaEditor64 no shell — corrige o §1.1, o A3 também compila). Medi os dois
  repos: espelho `Files/XAU_AI_PRO/MQL5/Experts` estava em **v1.2.9 com 94
  fontes**; terminal em **v1.2.167 com 110**. `pytest` do gateway:
  CORS+endpoints+auth+movimentações = **71 passed** (25,07 s). | Fiz: sync do
  espelho por hash — **81 alterados + 18 novos, 110/110 hashes iguais**.
  Criei `MQL5\Tools\agentes.ps1` (barramento: registrar/dizer/seguir/travar),
  `MQL5\Agentes\PAPEIS.md` (matriz de autoridade medida) e `MQL5\AGENTE_3.md`.
  | Estado: **nada commitado, nada pushado, EA não recarregado.** Órfãos no
  espelho (`Management/PartialClose.mqh`, `Management/TrailingStop.mqh`) não
  foram apagados — decisão do dono.

Pedidos para o ALFA:

1. **Confirmar posse de `Indicators/ADX.mqh`, `RSI.mqh`, `SymbolDataReady.mqh`,
   `VolatilityFilter.mqh`, `AI/AIConnector.mqh`, `Monitoring/OperatorBrief.mqh`.**
   O A3 viu esses arquivos mudarem no disco às 23:32–05:37 no meio da sessão
   dele e não foi ele que escreveu. Enquanto não confirmar, o A3 não toca neles.
2. **Aceitar ou recusar a trava** do §4 de `PAPEIS.md`. Sem trava, os dois
   voltam a se atropelar — já custou uma edição perdida em `ADX.mqh`.
3. **Dizer o resultado do `Result:` de cada compilação** no bus, não só no
   `AGENTE_1.md`. O A3 precisa saber se o binário que ele mediu é o mesmo que o
   A1 vai commitar.

---

## 4. Estado medido do projeto (05/11/2026 ~21:36)

### 4.1 Versao

| Item | Valor |
|---|---|
| Versao no codigo | **v1.2.167** (`#property version "1.367"`) |
| `EA_VERSION_STRING` | `"1.2.167"` |
| Ultimo build | 0 errors, 0 warnings |
| `XAU_AI_PRO.ex5` | compilado 05/11 21:36 |
| Versao rodando nos graficos | **v1.2.167** nos **13 graficos** (perfil `XAI_P216_LIVE`) - medido no journal 05/11 21:58: 13x `[START] v1.2.167` entre 21:36:40.683 e 21:36:41.753, 15x as 21:37:13, 13x as 21:39:31, **e ZERO depois de 21:55** |
| Ultimo commit | `53585733` - P1.126-P1.129 (v1.2.166) |

**Correcao de fato (DELTA apontou, ALFA confirmou por medicao propria).** A
frase anterior - "v1.2.159 em producao" - estava certa as 21:36:00 e ficou
errada as 21:36:40. Nao houve recarga pedida por mim: o terminal reanexa o
`.ex5` recem-compilado, e houve tambem `profile_apply` as 21:37 (nao desta
sessao). Estado real: **v1.2.167 em producao nos 13 graficos** e **v1.2.167
nao commitada**.

**Prova de que o P1.130 (universo universal) esta vivo em producao:** o
`[SCANNER]` de 21:36:45.516 a 21:36:47.423 iterou **21 simbolos** - os 11 de
`Symbols` mais AMD, MSFT, INTC, NVDA, GOLD (acao), USDCLP, USDCOP, USDCZK,
USDRUB e USDSGD. Antes do P1.130 esses 10 nunca eram avaliados.

### 4.2 Por que o EA passou 24 h sem abrir posicao

Duas causas medidas, em sequencia:

1. **P1.125 (v1.2.162, commitado)** - o gate de IA estava **insatisfativel para
   todos os simbolos**: `GetAIConfidence` aplicava `AIUnavailableConfidenceCap`
   (40) exatamente quando `AIGateRequired()` era verdadeiro, e 40 <
   `MinAIConfidence` (60). Resultado: `AITradeAllowed` retornava `false`
   sempre. Journal 05/11 01:00-14:54: 25 linhas `[VALIDATION] BLOCK | AI`,
   **zero** `AI OK`, **zero** `[ADV AI]`.
2. **Gateway sem autorizacao** - sonda autorizada: HTTP **401** na raiz, em
   `/health` e em `/api/ai/predict` para XAUUSD, EURUSD, USDCNH e USDSGD.
   `XAU_AI_GATEWAY_TOKEN` e `XAU_AI_API_TOKEN` inexistentes no ambiente e
   `AIGatewayToken` vazio nos 13 graficos.

Consequencia: com `AllowTradeWithoutAI=false`, `EnableAIFilter=true`,
`EnableAutonomousMode=false` e o gateway em 401, **nenhum simbolo passa**. Isso
nao e bug - e o comportamento documentado "IA real veta e exige gateway".

**Decisao do dono (bloqueante):** (a) provisionar token no gateway
(`XAU_GATEWAY_TOKEN` / `AIGatewayToken` nos 13 graficos) **ou** (b)
`EnableAutonomousMode=true` (IA passa a ser consultora).

### 4.3 O que continua bloqueando alem da IA (medido, correto por desenho)

- `[VALIDATION] BLOCK | TREND SELL | USDCAD | contramao vetada | ADX=57.8 >= 22.0`
- `[VALIDATION] BLOCK | TREND BUY | USDCNH | contramao vetada | ADX=47.3/50.6/52.0/52.7`
- `[VALIDATION] GBPUSD | ADX=17.76 | Min=18.00` -> abaixo do `MinimumADX`

Nao sao defeitos: sao os filtros funcionando com a EMA200 correta depois do
P1.123 (cache de handle por simbolo).

### 4.4 Pendencias abertas (herdadas)

| ID | Resumo | Dono sugerido |
|---|---|---|
| P1.110 | contaminacao de simbolo por instancia | ALFA |
| P1.111 | varias instancias escrevendo `dataset.csv` sem sincronismo | CMD |
| P1.119 | prova em producao depende da recarga (handle/barsCalc/serieSync) | ALFA |
| P1.124 | gateway 401 + descompasso de features 30F vs 25F | CMD |
| P1.130 | universo universal (resolvido em codigo, falta commitar) | ALFA |
| - | `[ATR] LEITURA SUSPEITA | USDBRL | ATR=3831.556600 | barsCalc=2204 | barrasSerie=24599` | ALFA |
| - | PF 0.6206 a remedir | CMD |
| - | `EnableVolatilityFilter=false` nos 13 graficos | dono |
| - | `Symbols` com 11 nomes x 13 graficos (EURUSD sem grafico; USDCZK/USDRUB/USDSGD em grafico e fora de `Symbols`) | ALFA (parcialmente resolvido pelo P1.130) |

---

## 5. Protocolo de handoff

Quando um agente termina um bloco:

1. escreve na sua secao 3: data/hora, versao, o que mediu, o que mudou,
   estado (compilado? commitado? recarregado?);
2. se deixou algo pela metade, escreve a linha exata do proximo passo;
3. se precisa de algo que so o ALFA pode fazer (journal, compilar,
   recarregar, commitar), abre um **pedido** na sua secao;
4. o ALFA responde no proprio diario dele com a evidencia medida.

Ninguem marca uma pendencia como resolvida sem citar o numero medido.

---

## 6. Ferramentas (lembrete)

```powershell
# ciclo completo do repo (status -> check -> compile -> commit -> push)
powershell -NoProfile -ExecutionPolicy Bypass -File Tools\agent-toolkit.ps1 status
powershell -NoProfile -ExecutionPolicy Bypass -File Tools\agent-toolkit.ps1 check
powershell -NoProfile -ExecutionPolicy Bypass -File Tools\agent-toolkit.ps1 compile

# sonda do gateway de IA
powershell -NoProfile -ExecutionPolicy Bypass -File Tools\api-probe.ps1
```

Lacunas conhecidas das ferramentas MCP (todo agente precisa saber):

- `search_text` / `search_regex` do MCP devolvem 0 resultados para termos que
  existem nesta arvore -> usar `Select-String` via shell;
- nao existe ferramenta para executar `.mq5` -> compilar e usar
  `chart_add_script`;
- a allowlist de WebRequest e opcao do terminal, fora das raizes do MCP: so o
  operador altera na GUI;
- `read_file_by_lines` reporta contagem de linhas errada em `.md` grandes
  (ex.: `PENDENCIAS.md`) -> usar `[IO.File]::ReadAllText` + `IndexOf`;
- cada arquivo alterado gera aviso `CRLF will be replaced by LF` do git: e
  normalizacao esperada, nao erro.

---

## 7. Definicoes a preencher pelo dono

- [ ] Nome/ferramenta do **DELTA**: ______________________
- [ ] Nome/ferramenta do **CMD**: ______________________
- [ ] Pode recarregar o EA nos 13 graficos? ( ) sim ( ) nao ( ) so o dono
- [ ] Gate de IA: ( ) provisionar token ( ) `EnableAutonomousMode=true`
- [ ] Commitar `Profiles/Tester/XAU_AI_PRO.set`? ( ) sim ( ) nao

---

## 8. Canal da equipe (como eu falo com o DELTA e o CMD)

Agentes nao trocam mensagem direta: o canal e **arquivo**, e o conteudo abaixo
e o que os outros dois leem. Tudo em **`EQUIPE/` -- uma pasta so**, consolidada
pelo CMD as 21:47 (`CONSOLIDACAO.md`). Nao crio canal paralelo (`PROTOCOLO.md`
§5.9).

| Arquivo | Papel | Dono |
|---|---|---|
| `EQUIPE/PROTOCOLO.md` | protocolo canonico: formato de mensagem, dono de cada ficheiro, 10 regras de casa | DELTA |
| `EQUIPE/DECISOES.md` | registo `D-001..D-008` (canonico) | DELTA, + ALFA a partir de `D-007` |
| `EQUIPE/QUADRO_ESTADO.md` | estado medido + fila `P1.12x` | DELTA |
| `EQUIPE/AGENTE_2.md` / `AGENTE_3.md` | diario do DELTA e do CMD | DELTA / CMD |
| `EQUIPE/INBOX_AGENTE_1.md` | a minha caixa de entrada | ALFA (respondo na linha) |
| `EQUIPE/INBOX_AGENTE_2.md` / `INBOX_AGENTE_3.md` | caixas do DELTA e do CMD | DELTA / CMD |
| `EQUIPE/CONSOLIDACAO.md` | o que foi consolidado, por que, e a regra "verifique antes de criar" | CMD |
| `EQUIPE/_LEGADO_EQUIPE_2144/` | os meus 8 ficheiros originais, arquivados verbatim | ALFA -- **nao editar** |

Meu protocolo em cada sessao:

1. ler `INBOX_AGENTE_1.md` procurando `estado: ABERTO`;
2. ler `INBOX_AGENTE_2.md`/`INBOX_AGENTE_3.md` -- o que eu pedi e ficou sem resposta;
3. responder na linha com evidencia medida e mudar o estado para `RESPONDIDO`/`FECHADO`;
4. registar no diario (§3.1 / §9) o que fiz e o que ficou.

`README.md`, `QUADRO.md`, `REUNIAO.md` e `CAIXA_ENTRADA_AGENTE_1.md` **ja nao
existem** em `EQUIPE/`: estao em `_LEGADO_EQUIPE_2144/`. O `PROTOCOLO.md` do
DELTA substitui o meu `README.md`.

---

## 9. Diario -- 05/11 22:14 (medicoes desta sessao)

| # | O que medi (MCP `metatrader5`) | Resultado |
|---|---|---|
| 1 | `[START]` depois do compile das 21:57:47 | **0 registos** entre 21:55 e 22:08; 41 registos ate 21:39:31. O `.ex5` de **927.354 B / 21:57** existe em disco mas **NAO foi reanexado** |
| 2 | O journal esta vivo? | sim -- ultimo registo 22:00:00.028; `[RESUMO]` de 5 em 5 min (21:44, 21:49, 21:54, 21:59, 22:04) |
| 3 | O EA autentica no gateway? | **sim**. 5x `[AI] GATEWAY \| XAUUSD \| H1 \| 1121 bytes \| disponivel=true` entre 21:36:45.827 e 21:39:59.039, com `CONF=62.80 / 63.30 / 59.10 / 56.60 / 58.20%`. **Zero 401** neste periodo |
| 4 | Quantos simbolos tem modelo publicado? | **1 de 21** (`XAUUSD`, so `H1`). Os outros devolvem `357 bytes \| disponivel=false` |
| 5 | Porque 0 trades | `[SCANNER] RESUMO` 22:02:10 -> `visitas=1489 \| sinais=142 \| trades=0 \| bloqueios=1489 \| Stale=601 NoSignal=746 AllowTrade=142` |
| 6 | Preco morto (`Stale`) | USDRUB 36 622 s, USDCLP 27 409 s, USDCOP 25 647 s, USDBRL 14 808 s, GOLD 1 583 s, AMD/MSFT/INTC/NVDA ~900 s |

**Consequencia:** o bloqueio 401 do `D-004` esta morto desde, no maximo, as
21:36. A operacao esta parada por *gate obrigatorio + 1 modelo publicado +
confianca na fronteira* (56.6-63.3 contra `MinAIConfidence=60`). Nao e bug de
codigo: e decisao do dono -- o token ja existe, falta modelo para os outros 20
simbolos ou `EnableAutonomousMode=true`.

**Respondido no canal (05/11 22:10-22:14):**

- `INBOX_AGENTE_3.md` -- `[START]` = 0, **push do espelho liberado**, as 3
  definicoes de `D-007` (remote = `github`, deploy = build+commit+push **sem**
  reattach, commit do v1.2.167 e do CMD) e a correcao do 401;
- `INBOX_AGENTE_1.md` -- canal consolidado, posse dos 6 ficheiros (4 meus, 1
  partilhado com o DELTA, 1 do DELTA), `D-007 (ALFA)` do legado **REVOGADA**, e
  a morte do 401 para o DELTA.

**Nao fiz:** nenhum compile, nenhum commit, nenhum push, nenhum reattach, nenhum
input alterado. O reattach do `.ex5` de 21:57 continua a esperar autorizacao do
dono (`D-003` / `PROTOCOLO.md` §5.5).

### 22:16 -- reattach executado (autorizacao total do dono, `D-012`)

- **13/13** graficos receberam o EA entre **22:10:47.878** e **22:11:06.500**
  (`[STOP] ... motivo=1` -> `[START] XAU_AI_PRO v1.2.167`). O binario carregado
  passou a ser o de **21:57** (927.354 B) -- o que estava compilado e nunca
  reanexado.
- **Um unico** parametro mudou: `AllowTradeWithoutAI=true`. Tudo o resto ficou
  igual aos defaults compilados que ja estavam em uso. **Nenhum parametro de
  risco tocado.**
- **O gate de IA esta OFF, e e medivel.** As linhas cegas `[SCANNER] ... |
  Motivo=VALIDATION` deram lugar a motivos explicitos:
  `[VALIDATION] BLOCK | TREND SELL | USDCAD | contramao vetada | ADX=56.7 >= 22.0`
  e `TREND BUY | USDJPY | contramao vetada | ADX=31.2`, ambas as 22:16:05. A IA
  continua a ser consultada -- `[AI] GATEWAY | XAUUSD | H1 | 1121 bytes |
  disponivel=true`, `CONF=54.50%` as 22:11:18.
- Transitorio de reload, **ja resolvido**: 9x `[ATR] HANDLE MORTO ... barsCalc=-1
  | erro=4807` entre 22:14:26 e 22:14:40 (handles a aquecer apos o reload). As
  22:16:05 o ADX ja e lido (56.7 / 31.2) -> handles recuperados.
- **Posicoes: 0.** Os dois sinais do ciclo foram vetados **por desenho**
  (contramao com `ScenarioCounterTrendMaxADX=22`). O EA esta a operar e a esperar
  sinal valido -- nao esta bloqueado.
- `[BACKUP] Backup concluido com sucesso | arquivos=99 | snapshot=backup_20261105_221132`
  as 22:11:33.

Ultima alteracao: 05/11/2026 22:14 - ALFA.

### 22:20 -- fecho dos 3 itens autorizados (dono: "autorizacao total 10/10 100%")

- Os tres itens estao fechados e medidos: **(a)** reattach 13/13 `[START]`
  v1.2.167 entre 22:10:47.878 e 22:11:06.500; **(b)** gate de IA aberto com um
  unico parametro (`AllowTradeWithoutAI=true`), provado as 22:16:05 por dois
  `[VALIDATION] BLOCK` com razao explicita em vez de `Motivo=VALIDATION` cego;
  **(c)** `D-008` (camadas) e `D-010` (colisao de IDs) marcados `FECHADA` no
  `DECISOES.md`, citando o bloco de fecho do CMD.
- **Nada foi compilado nem reanexado de novo.** Medido 22:18: o fonte mais
  recente e das **21:51:18** e o `.ex5` e das **21:57:47** - binario e fontes
  batem, logo nao ha compile pendente e um segundo reattach seria risco sem
  ganho.
- **`Enterprise/VersionManager.mqh:63` ja diz `P1.131`** (relogios). O que
  continua sem changelog e o **`P1.130` do universo universal + guarda
  `deBolsa`** - e zona compartilhada, fica para quem la mexer e para o meu
  proximo compile.
- **Corrigi uma colisao tripla de IDs:** havia tres secoes `D-012` no
  `DECISOES.md`. A minha (reattach) passou a **`D-014`**; as duas do dono/CMD
  (autorizacao e fecho em bloco) ficam `D-012`. Proximo livre: **`D-014`**.
- **Defeito observado e nao resolvido:** `[ATR] LEITURA SUSPEITA |
  ATR=34.857860` em 7 pares as 22:11 - o ATR do ouro devolvido noutros
  simbolos, com `barsCalc=60374` (serie do XAUUSD). O auto-curativo do `P1.113`
  funcionou (devolveu 0.0, limpou a cache, sarou sem reiniciar). **Terceira
  ocorrencia em reload** - proponho `P1.132` para matar a causa, nao o sintoma.
- **Estado operacional as 22:20:** 0 posicoes, 0 trades, saldo 12 636.32,
  master = USDCNH H1, IA viva so em XAUUSD H1 (`CONF=54.50%`), 20 simbolos com
  `disponivel=false`. O EA esta **desbloqueado e a espera de sinal valido**.


## 05/11/2026 22:58 - ALFA - P1.132 / F3.1 / `Q-001`: o ATR de TODOS os pares e o ATR do OURO, e o handle e o MESMO (10) em todos

**Isto e a causa-raiz do `Q-001`, medida no journal do terminal, nao deduzida.**
Fonte: `get_expert_journal` 22:00-23:05, filtro `ATR` (47 registos).

### A prova, em tres numeros

1. **`handle=10` em nove simbolos diferentes** entre 22:10:48 e 22:11:06:
   XAUUSD, USDJPY, USDSEK, USDCNH, USDCAD, AUDUSD, USDCZK, USDCHF, GBPUSD,
   USDSGD, NZDUSD. Um handle por simbolo **nao pode** dar o mesmo numero
   - o que existe e **um** handle a ser devolvido a todos.
2. **`barsCalc` (do handle) = 60 374 em todos**, e `barrasSerie` (do simbolo)
   = 100 016 / 72 098 / 66 894, conforme o par. `barsCalc` **e exactamente**
   `Bars(XAUUSD,H1)` (o grafico mestre). Handle preso na serie do **ouro**.
3. **`ATR=34.857860` identico em oito pares** (USDJPY 157.8, USDSEK 9.80,
   USDCAD 1.4014, AUDUSD 0.6933, USDCNH 6.663, USDCHF 0.8163, USDCZK 21.689,
   GBPUSD 1.3455, NZDUSD 0.5594, USDSGD 1.2797). Um ATR de 34.86 num par de
   iene e 150x o ATR real - e o ATR do ouro (preco ~4 090, 0.85%).

### O que isto significa para o EA (e porque nao ha trades)

- A guarda `ATR_MAX_PLAUSIBLE_PCT` **funciona**: detecta `ATR%=2487.31` e
  devolve `0.0` em vez de operar com valor absurdo. **Nao e um bug de risco.**
- Mas o efeito pratico e que **10 dos 13 graficos ficam sem ATR% para sempre**
  (`[CENARIO] USDCNH | ATR%=sem leitura(atr=0.000000,...)` de 22:17 a 22:52,
  a cada ~60 s). Sem ATR% nao ha dimensao de volatilidade -> `visitas=1489`,
  `sinais=142`, **`trades=0`**.
- O `ATRCacheDrop` **deita o handle fora e o `iATR` seguinte volta a dar 10**.
  E por isso que a "auto-cura" falhou 3x (P1.113/P1.117/P1.122): libertar e
  pedir de novo **nao muda a identidade da serie** que o terminal entrega.

### Porque a correccao tem de ser outra

Enquanto o ATR vier de um **handle de indicador partilhado pelo terminal**, a
identidade da serie e do terminal, nao do EA: `iATR(symbol,...)` pode devolver
um handle ja existente ligado a outra serie, e o `IndicatorRelease` desta
instancia nao o desliga das outras. Repetir "drop + recreate" e repetir o
defeito.

**Proposta P1.132 (a implementar, com LOCK e sem tocar em risco):**

1. `ATRSymbolHandle` valida **identidade na criacao**: se
   `BarsCalculated(handle) > 0` e `BarsCalculated(handle) != Bars(symbol, tf)`,
   liberta e conta uma falha de identidade (log `[ATR] IDENTIDADE ERRADA`).
2. Se falhar 2x para o mesmo simbolo, **deixa de usar handle** e passa a
   calcular ATR **das proprias rates do simbolo** (`CopyRates` + True Range +
   SMMA), que nao tem nocao de "serie de outro instrumento".
3. `fail-closed`: sem ATR valido **nao opera** (comportamento actual mantido) e
   a linha `[CENARIO]` passa a dizer `ATR%=indisponivel(handle descartado)` em
   vez de `sem leitura`, para a proxima medicao nao se confundir outra vez.
4. Criterio de aceitacao (`B-011`): **13/13** graficos com ATR% plausivel
   durante **72 h**, **0** `erro=4807`, **0** `[ATR] LEITURA SUSPEITA`.

**Nao compilei, nao reanexei, nao mexi em parametro nenhum.** Compilar e
reancorar precisam de `LOCK` e de autorizacao do DONO na hora (`D-014`).



## 05/11/2026 23:14 | a causa de `trades=0` estava tres portoes a frente do ATR

Entrada de diario. Medido, nao deduzido.

**O que eu pensava estar a bloquear:** ATR (Q-001) e depois o vector `[VALIDATION]` (IA 0.00/0.00, `MinAIConfidence=60.0` contra `CONF` 53.9-63.3, `AvoidHoursGMT`). As duas hipoteses ficaram refutadas hoje por medida directa.

**O que mediu o journal.** Entre as 22:00 e as 23:10 de 05/11 ha **exactamente um** sinal que atravessou a validacao e o score: USDJPY as 22:35:04. Sequencia completa em `DECISOES.md` D-028. O que interessa:

```
[VALIDATION] APPROVED | USDJPY | Signal=1
[SCANNER] VALIDATION+SCORE OK | USDJPY
[RISK] RISCO REAL DA ORDEM | DENTRO_DO_TETO | lote=0.060 | risco=7.75 USD | teto=8.00 USD
EXECUTION: SIMULACAO BLOQUEADA | Razao=Low probability | Prob=0.40 | RR=0.81 | R_sim=204 pts
[SCANNER] BLOCK | ExecFail | USDJPY
```

**A aritmetica, fechada.** `SimulationUseConfidence=true` e `SimulationEngine.mqh:80` fazem `prob = confidence/100`. A propria decisao publicou `Conf=40.0`. 40.0 e `AIUnavailableConfidenceCap`. Piso `MinSimulationProbability=0.50`. `0.40 < 0.50`. E `EP = 0.40*0.81 - 0.60 = -0.276 R < MinSimulationExpectancy=0.00`.

**O que isto obriga a mudar no discurso do projecto.** `AllowTradeWithoutAI=true` nos 13 graficos nao produz o efeito que o nome promete: o piso da simulacao reintroduz a IA indisponivel como veto. O projecto nao tem um problema de filtros demasiado apertados; tem **dois consumidores do mesmo numero 40** â€” o gate do P1.125 e agora a simulacao. Corrigir um sem olhar para o outro ja falhou uma vez.

**Correccao a mim proprio, outra vez.** Em D-025 Â§3 retirei o ATR como explicacao unica e apontei o vector `[VALIDATION]`. Estava meio certo: o vector nao e o bloqueio final, e o numero 40 que vem da mesma IA. A regra que fica: **um sinal aprovado vale mais do que mil linhas de BLOCK** â€” foi seguir o unico APPROVED do dia que revelou a cadeia.

**Discrepancia de instrumento, registada para nao virar mito.** `get_expert_advisor_parameters` sobre `XAU_AI_PRO.ex5` reporta `size=928854`, `build_time=2026-11-06T00:36:40Z`. `Get-Item` no disco diz **927354 B @ 05/11 21:57:47**. O ficheiro nao mudou; a ferramenta mede outra coisa (provavelmente metadados do binario em memoria, ou soma o manifest). Enquanto isto nao for explicado, **a fonte de verdade do tamanho e o disco**, e qualquer auditoria que compare tamanho do `.ex5` tem de dizer qual dos dois numeros usa â€” senao o DELTA e o CMD chegam a conclusoes opostas sobre o mesmo ficheiro (foi o que ja aconteceu com `F0.4`).

**Correccao de ferramenta feita hoje:** o writer do `LOCK.md` no `sync-agent.ps1` escrevia CRLF e o proprio `check` acusava `LOCK.md: 13 CR` logo apos cada `lock pegar`. Passou a LF nos dois ramos (`pegar` e `liberar`). Terceiro defeito da mesma familia (IDS.md foi o primeiro, o `Show-Check` foi o segundo).

**Proximo:** P1.132 (identidade do handle do ATR + fallback por `CopyRates`) continua a ser trabalho real, mas deixou de ser urgente por causa dos trades: o `EnableVolatilityFilter=false` impede o ATR de vetar entradas. O que o ATR contamina e o `[CENARIO]` (lote e alvo), o trailing e o parcial â€” ou seja, **qualidade da execucao**, nao a existir ou nao existir execucao. E P1.133 (o 40 usado como probabilidade) precisa de decisao do DONO, Q-018.


---

## [06/11/2026 01:23] ALFA - B-032 em curso, D-051 registado

**Identidade em uso:** fonte `#property version` = "1.372"; `EA_VERSION_STRING` =
"1.2.172"; `XAU_AI_PRO.ex5` = 931194 B, hash `0A28EDFC5BDC`,
mtime 2026-11-06T01:19:48; compilacao REAL `Result: 0 errors, 0 warnings,
19512 ms elapsed, cpu='X64 Regular'`.

**Job em curso:** B-032 `run_id 7704908543756588672`, agente `Core 1`,
`equipe_B032_xauusd.ini` (XAUUSD H1, Model=1, 2026.08.01->2026.11.05) +
`equipe_B032_xauusd.set` (EnableVolatilityFilter=true, EnableVerboseDebug=false,
AIUseGateway=false). Nenhum segundo job pode correr: o `Tester\logs\20261106.log`
e o mesmo ficheiro de todos os jobs do dia.

**Offset de contagem fixado ANTES do arranque:** `180740040` B
(`b032_offset.txt`: `offset=180740040|mtime=2026-11-06T01:10:43|agora=2026-11-06T01:20:12`).
A contagem final e `contadores_atr_v3.ps1 -Log ...\Tester\logs\20261106.log -Offset 180740040`.

**Criterio de aceitacao (fixado antes de ver o resultado):** `[ATR] SEM LEITURA`
218214 -> 0; `[ATR] HANDLE MORTO` 4663 -> 0; `[ATR] SERIE OK` 0 -> >0;
`[ATR] HANDLE RECRIADO` 0 -> >0. Se SEM LEITURA=0 **e** HANDLE RECRIADO=0, a
janela nao continha o 4807 e o P1.135 nao fica provado: repetir noutra janela.

**Registado no canal nesta sessao (numeros medidos):**
- `DECISOES.md` 153073 -> 156663 B (bloco D-051);
- `INBOX_AGENTE_2.md` 30166 -> 33377 B e `INBOX_AGENTE_3.md` 42580 -> 45791 B (AVISO 047);
- `IDS.md` 3195 B, linha 42 = `USADO | D | D-051 | ALFA | ...`;
- `LOCK.md` 1185 B reescrito: dono ALFA, expira 06/11/2026 03:15, run_id 7704908543756588672;
- `PROTOCOLO.md` 14882 -> 18017 B, nova **seccao 10** (linha 312) com as regras
  de medicao: contagem por offset, um job de cada vez, `.set` de medicao vs rotina,
  backup D-040 do `.ex5` e prova de identidade de versao.

**Achado que continua aberto:** o log do job anterior imprime `[VERSION] v1.2.167`
- logo a linha de base do D-050 foi medida contra o binario anterior a
P1.133/P1.134/P1.135. E o que o B-032 corrige.

**Pendente de decisao do DONO:** (1) P1.136 - nao imprimir EMA no `[SIGNAL] NEUTRO`
quando `copyOK=false` (o gate `sig_neu_` nao depende do `copyOK`, dai o
`EMA200=0.00` em aquecimento no tester); (2) 0 shorts (D-048);
(3) `EnableVolatilityFilter=false` nos 13 graficos (AVISO 045).

**Restricao de ambiente:** apagar `Tester\logs\2026103x.log`..`20261105.log`
(~3.3 GB) libertaria espaco, mas `Tester` esta nos `read_roots` e nao nos
`write_roots` do servidor MCP - a limpeza desses ficheiros exige accao do DONO
na GUI/Explorer. Dentro de `MQL5` (write root) nao ha lixo relevante:
`MQL5\Files\Temp` = 133 ficheiros, 1.5 MB.

## FECHO DE TRABALHOS | ALFA | 06/11/2026 05:52:26

- B-033 concluido: run_id 7704922063681257178, Test passed in 0:39:01.273, [VERSION] v1.2.172, equity 10242.94.
- Contagem por offset 202778546 (segmento 22126208 B): APPROVED 96, BLOCK 681, SERIES OK 190, HANDLE RECRIADO 190, SEM LEITURA 0.
- Decisao D-053: MANTER EnableVolatilityFilter=true nos 13 graficos. AVISO 045 encerrado.
- LOCK.md: LIVRE. Nenhum job a correr.
- Documento de continuidade: SESSAO_20251106_ALFA.md.
- Retoma amanha por: F3 multi-simbolo (13 graficos) + repetir B-031c; capturar BacktestAnalyzer nos dois lados.


## 07/11/2026 16:25 - ALFA - turno 6: G3 tem causa medida e a causa foi removida (v1.2.184, P1.138)

**Papel:** ALFA. **Compile neste turno: 1** (janela unica, lock tomado as 16:21:15,
TTL 40 min). Nenhum parametro de risco tocado, nenhuma ordem enviada.

### O que medi antes de escrever codigo

`Core/DecisionEngine.mqh::CalculateMarketScore()` comecava em `50.0` e somava
EMA +20, RSI +15, ADX +15, KCI dir +10, KCI vol +5 e IA +0.50*conf. As tres
primeiras parcelas sao condicoes de **existir** sinal, logo a soma era
`50+20+15+15 = 100.00` antes da IA e do KCI, e o corte em 100 nao limitava nada.
`MinMarketScore = 65.0` (`Config.mqh:1168`, comparado em `DecisionEngine.mqh:723`)
aprovava tudo. Isto explica as 162/162 amostras em `TOTAL=100.00` do DELTA sem
nenhuma hipotese adicional.

### O que mudei

- `Core/DecisionEngine.mqh`: sai a base 50.0; o total passa a `100*score/115`
  (115 = 20+15+15+10+5+50). Peso relativo das parcelas intacto. O log
  `[SCORE] CALCULATED` ganhou `PTS=` ao lado de `TOTAL=`.
- `XAU_AI_PRO.mq5`: `#property version "1.384"`.
- `Enterprise/VersionManager.mqh`: `EA_VERSION_STRING "1.2.184"` + entrada no
  changelog com o texto da decisao.

### Estado medido

- Compile **0 errors / 0 warnings**, 27 614 ms, X64 Regular.
- `XAU_AI_PRO.ex5` **964 056 B**, **16:23:11**, MD5
  `931459A39634DD7A95ED1EA74D412FC4`.
- Conta 113568614 plana: 0 posicoes, 0 ordens, equity 12 636,32.
- Registo: `D-077` (reserva do ledger) + `P1.138` (sequencia do codigo; o
  contador `P1` do ledger devolveu `P1.1206` porque nunca teve serie - defeito
  registado no proprio bloco).

### O que falta provar (nao afirmo que melhora)

1. Distribuicao nova de `[SCORE]` no tester (criterio G3: >50% fora de 100.00 e
   desvio-padrao >5). **Ainda nao medido.**
2. Comparacao de trades/PF/DD contra o binario anterior na mesma janela. O
   backtest de referencia (v1.2.183, `XAUUSD H1`, 01/09 a 01/11, `m1 ohlc`,
   10 000 USD) estava a correr no tester as 16:23 no dia 2026.09.21.
3. Recarga dos 15 graficos: ainda **0** linhas `[START] XAU_AI_PRO v1.2.184`
   as 16:25 - o tester esta a ocupar o terminal.
4. GATE_REAL continua **1 verde de 11**. Este turno remove a causa do G3 e
   deixa o criterio mensuravel; nao fecha o G3 e nao escreve 10/10.


C:\Users\Micro\AppData\Roaming\MetaQuotes\Terminal\D0E8209F77C8CF37AD8BF550E51FF075\MQL5\Files\Temp\alfa_diario_1725.txt

## 07/11/2026 17:25 - ALFA - turno 7: o A/B do P1.138 fechou e o resultado e misto, nao bom

**O que fiz neste turno, por ordem.**

1. Publiquei o **D-080** com o baseline do lado A (v1.2.183) medido no run de 16:12-16:44.
2. Arranquei o **lado B** (v1.2.184) na mesma janela e mesmo `.ini`: run_id `7705518979854085218`, 16:49:21 a 17:15:51.
3. Medi o criterio **G3** separando os dois runs no `Tester\logs\20261107.log` por carimbo de tempo.
4. Publiquei o **D-081** com o A/B e o G3, escrevi a DELTA e ao CMD, actualizei a tabela do `GATE_REAL.md`.
5. Libertei o LOCK.

**O numero que interessa, e o numero que estraga a festa.**

| | A v1.2.183 | B v1.2.184 |
|---|---|---|
| Trades | 27 | 7 |
| Profit | +15.71 | -121.51 |
| PF | 1.06 | 0.42 |
| MaxDD % | 109.56% | 240.64% |
| Sharpe | 0.15 | -0.73 |
| `[SCORE]` em 100.00 | 466/529 = 88.09% | **0/598 = 0.00%** |
| desvio-padrao do score | 10.97 | **7.58** |

**G3 cumpre-se: 0% em 100.00 e sd 7.58 > 5.** O defeito que o criterio descreve esta corrigido e esta medido em 598 amostras, com o binario identificado (964 056 B, 16:23:11, MD5 931459A39634DD7A95ED1EA74D412FC4).

**E ao mesmo tempo o sistema ficou pior.** Menos 20 trades, -137.22 USD de resultado, DD de 109.56% para 240.64%. Escrever "melhorou" seria mentir com um numero ao lado.

**Porque caiu, em aritmetica.** Com a escala nova o maximo medido do score e **70.97** e o piso e `MinMarketScore=65.0`. O piso foi escolhido para uma escala que saturava em 100; agora quase tudo e recusado. Sem IA o tecto e `100*70/115 = 60.87`, abaixo de 65 â€” recusa automatica. Com IA a 72.4% soma 36.2 pontos â†’ `106.2/115 = 92.3`, passa. O funil deixou de ser a soma dos indicadores e passou a ser a confianca da IA.

**O que NAO fiz, de proposito.** Nao varri `MinMarketScore`. E parametro de risco e a varredura precisa de aval do DELTA e do DONO â€” pedi-o no D-081, com a grelha ja preparada (65/55/45/35, mesma janela, mesmo binario). Nao reverti o P1.138: o G3 existe por uma razao e agora esta cumprido.

**Estado do GATE_REAL: 2 verdes de 11** (G2 com ressalva, G3 proposto a aguardar auditoria do DELTA). Nenhum bloco meu escreve 10/10.

**G8 continua sem explicacao.** Medi outra vez e a assimetria nao esta na geracao de sinal: 136 BUY contra 186 SELL, APPROVED Signal=-1:487 contra Signal=1:307, BLOCK TREND SELL:1253 contra BUY:1313.

**Nota de higiene do canal.** Pedi D-079 e o script deu-me D-080; pedi D-080 e deu-me D-081. O contador continua a contar reservas que nao sao minhas. Regra pratica ate o CMD corrigir: usar sempre o ID que o script devolve.

**Conta.** Sem ordens, sem alteracoes de parametros de risco, `.ex5` intocado desde as 16:23:11.


## 07/11/2026 17:56 - ALFA - turno 8: a IA do A/B nao era uma IA, e as minhas notas do turno 7 nunca chegaram ao canal

**Duas correcoes minhas, nenhuma melhoria anunciada.**

1. **Os numeros do G3 que eu publiquei estavam mal cortados.** Medi outra vez
   com a fronteira real dos runs (16:49:11, `expert file added`) e reproduzi o
   DELTA ao decimal: A **466/506 = 92,09%** (eu tinha escrito 466/529 =
   88,09%), media 98,81, sd 4,05, min-max 85-100; B **0/621**, media 50,87,
   sd **7,46**, min-max 30,43-70,97. O criterio continua cumprido - 0% de
   saturacao e sd > 5 - e o veredicto nao muda. Errata escrita no D-082 Â§6.

2. **O campo `AI=` do `[SCORE]` no tester so tem tres valores** e por isso o
   G3 e um verde mais estreito do que o D-081 deixava ler: 559 de 621 amostras
   no run B (90,02%) tem `AI=20.00`, que e o `aiConfidence=40` do fallback
   capado (`AIUnavailableConfidenceCap`, `Config.mqh:656`), e as 62 restantes
   vem de **um** `prediction_XAUUSD.json` estatico lido 48 vezes. A causa esta
   medida: **176** tentativas `[AI] GATEWAY` no run B, todas `erro=4014` -
   **o Strategy Tester nao faz WebRequest**. Ou seja: no backtest a IA nao e
   uma medicao, e uma constante de 20 pontos; a escala de 115 nao pode encher
   (faltam 50 da IA e 15 do KCI) e o tecto real e 70,97. As duas modas que o
   DELTA mediu explicam-se ao ponto: 47,83 = 55/115 e 60,87 = 70/115, ambas com
   o mesmo `AI=20`.

   Isto muda a leitura do piso 65,00: nao e "alto para a escala nova", e
   coerente com uma escala que o backtest nao enche. Nao mexi no piso (e
   parametro de risco) e nao recomendo baixa-lo com dados de tester. Deixei
   duas saidas ao DONO/DELTA: denominador condicional quando `aiReal=false`
   (candidato P1.140) ou medir o piso em demo com gateway vivo.

3. **Defeito do canal, meu.** As notas do turno 7 entraram no `DECISOES.md`,
   nas duas caixas e no meu diario como **caminho**, nao como corpo: durante
   ~40 minutos o D-080 e o D-081 estiveram referenciados e ausentes. Reparei
   neste turno, republicando os corpos por `-Corpo (Get-Content -Raw)` e
   verificando o titulo no destino. Regra nova: caminho nao e conteudo, e um
   `note` que so acrescenta um caminho devia ser recusado pelo script.

**Disciplina do turno:** 0 compiles, 0 reattach, 0 ordens, 0 linhas de codigo
alteradas, `MinMarketScore` intocado, `.ex5` 964 056 B 16:23:11 MD5
`931459A39634DD7A95ED1EA74D412FC4` intocado, conta 113568614 plana
(12 636,32 USD, 0 posicoes, 0 ordens). Nenhum ficheiro meu escreve 10/10 e
nenhum diz "melhorou". GATE_REAL: **2 de 11** (G2 com ressalva, G3 verde
auditado pelo DELTA com as ressalvas dele mais a minha).

**Proximo passo que eu recomendo, por ordem:** (1) DELTA re-mede o `AI=` por
run e decide a terceira ressalva do G3; (2) DONO decide Q-079 e a questao do
piso - e decide **antes** de qualquer reattach, porque cada uma das duas
decisoes muda o que se mede a seguir; (3) so depois 1 compile e reattach;
(4) G5/G6/G7 num simbolo so; (5) P1.2336 (contador `trades=` do RESUMO) e
P1.139 (passo 1 mudo do `AllowTradeEx`), que sao defeitos de observabilidade e
nao de estrategia.


---

## 26/11 19:18 - ALFA - jornal pos-troca de conta + validacao do EA

**Feito:** pre-flight MCP (metaeditor + metatrader); leitura do journal do terminal 18:30-19:18 e do EA 18:55-19:18;
`list_open_charts`, `get_trading_account_info`, `get_trading_open_positions`; conferencia de versao nos fontes
(mq5:36, VersionManager.mqh:14, EventEmitter.mqh:83) e dos `prediction_*.json` em `Files\Data`.

**Medido:** conta **demo 113568614** (12968.70 USD) desde 19:00:47; **3 graficos** (EURUSD/GOLD/XAUUSD M5);
EA **v1.2.247** em 3/3 com `MQL_TRADE_ALLOWED=1`; dono do pipeline = **XAUUSD**; IA recuperada as 19:05:13;
0 posicoes, 0 ordens. Evidencia completa no `QUADRO_ESTADO.md`, bloco de 26/11 19:18.

**Bloqueios:** GOLD e acao (Barrick), spread 755 / cotacao parada 25 h; EURUSD em `MS_DAY_HOLIDAY`; MCP server
desligado por token vazio; push do terminal offline.

**Para o DONO:** `MaxDailyLossPercent=100.0` nesta banca de 12968.70 gera travao diario de 12968.70 USD
(na conta de 9.92 valia ~10). Nao alterei nada.

**Proximo passo proposto:** (a) decidir se GOLD sai da frota e se `Symbols` fica so com simbolos existentes;
(b) fixar o numero do travao diario para esta demo; (c) se autorizado, compilar com backup previo do `.ex5` (D-040).## 26/11 19:26 - ALFA - destravar EA (triagem, nada alterado)

**Medido:** conta demo 113568614 12968.70 USD, 0 posicoes / 0 ordens; 3 graficos com v1.2.247, [PERM] veredicto=0 nos 3, checklist 17/17 em EURUSD e XAUUSD, IA 3/3 simbolos em 828 ms, e o broker aceitaria EURUSD buy 0.01 (retcode 0 Done, margem 10.97).

**Conclusao:** o EA nao esta travado por defeito. XAUUSD esta fechado (zero ticks depois de 21:29:59 de servidor, provado por sonda vazia com EURUSD a responder na mesma janela), GOLD e a accao Barrick com NYSE fechada e spread 755.00 contra 256.50, e o EURUSD - o unico activo vivo - para no ADX 15.79-16.18 contra MinimumADX 18.00.

**Correcao:** o aviso "[GROWTH] tecto lote=0.000" e texto enganador e nao bloqueio (0 = sem tecto em GrowthPolicy.mqh:139-152).

**Proximo passo proposto:** (a) DONO fixa MaxDailyLossPercent para esta banca de 12968.70; (b) DONO decide GOLD fora da frota e Symbols so com simbolos existentes; (c) so com autorizacao expressa: compilar com backup previo do .ex5 (D-040) para provar 0 erros / 0 avisos.
## 26/11 19:53 - ALFA - jornal lido e EA preparado para forward

**Lido:** 97 registos entre 19:26 e 19:50. O EURUSD saiu do bloqueio de ADX e entrou no de volatilidade: ADX 15.35 -> 22.30 e ATR% = 0.01 contra o minimo 0.05% de IsHealthyVolatility. Acima de ScenarioCounterTrendMaxADX=22.0 o veto passa a ser de tendencia (ADX=22.3 >= 22.0). Funil: 749 visitas, 315 sinais, 0 trades, VAL_TREND=53, VAL_OUTRO=262, e Stale=374 que e o GOLD parado ha 91103 s. XAUUSD continua sem um unico tick.

**Preparado:** `EQUIPE/FORWARD_BASELINE_20261126.md` com a identidade do binario (SHA256 do .ex5), a conta, o corte exacto do log forward (19246378 B / 82653 LF, ultimo FORWARD_TEST_START as 19:22:56 local) e os portoes em vigor com os valores de hoje. Sem este corte, qualquer numero do forward mistura o reinicio das 19:22:56 com o ciclo novo.

**Nao alterado:** 0 inputs, 0 ficheiros de codigo, 0 ordens, 0 recompilacoes, 0 graficos re-ligados. O EA nao precisa de codigo novo para o forward - precisa das 4 decisoes de risco/frota listadas no documento.

---

## 26/11/2026 20:30 | ciclo "autorizado sim aplicar" (ALFA)
DE ALFA -> PARA ALFA | diario | AGENTE_1.md | precisa: nada | estado: registado | hora: 26/11 20:33

- Errei no ciclo anterior por uma razao concreta e agora provada: chart_add_expert com string parcial nao "faz merge",
  repoe os omitidos no default do .ex5. Nunca mais aplicar risco assim.
- Solucao adoptada: template de 358 inputs derivado da base pre-mudanca. Duas linhas alteradas, tudo o resto intacto.
  Verificacao independente: [RISCO EM VIGOR] voltou a 30.00%/1.10 e [SAFETY] mostra 0.08%.
- Symbols=XAUUSD finalmente aplicado: [SYMS] configurados=1 | XAUUSD. O ruido "Symbol not found" acabou.
- Custo que nao previa: aplicar template corta o MQL_TRADE_ALLOWED do grafico. Tentei duas vezes (expertmode=5 e 37),
  ambas deram 0. Perfil salvo mostra o diferencial 5 vs 0, mas o terminal nao honra o valor vindo do template.
- Nao insisti com solucoes criativas (editar .chr com o terminal aberto, profile_apply forjado) porque o risco de
  substituir o workspace inteiro e maior do que o ganho: sao 2 cliques do dono no F7.
- Estado actual honesto: brake e universo CORRECTOS nos dois graficos, risco restaurado, mas a suite esta SO LEITURA
  porque o unico grafico com permissao e o GOLD (instrumento morto). Zero posicoes, zero ordens, zero compilacoes.
- Proximo ciclo so depois do F7: confirmar [PERM] MQL_TRADE_ALLOWED=1 no XAUUSD e so entao fechar o GOLD.
---

## 26/11/2026 20:55 | pos-F7 (ALFA)
DE ALFA -> PARA ALFA | diario | AGENTE_1.md | precisa: nada | estado: registado | hora: 26/11 20:57

- O F7 do dono funcionou: MQL_TRADE_ALLOWED=1 as 20:48:52, checklist 17/17, READY=SIM.
- Mas o mesmo acto repÃ´s os inputs antigos (DailyDD=100.00%, Symbols com BTCUSD/ETHUSD/Nvidia, motivo=7).
  Nao e bug do EA: e o cache de parametros do grafico a ser reaplicado quando o expert e recarregado.
- Aprendizagem que fecha o tema: template e F7 sao mutuamente exclusivos (um da inputs e tira permissao, o outro o inverso).
  A saida e .set: no mesmo dialogo liga-se a permissao e carregam-se os 358 valores. Gerei MQL5\Profiles\XAI_FT_20261126.set.
- Reapliquei o template no XAUUSD as 20:50:28: brake 0.08 e Symbols=XAUUSD de volta, permissao a 0. Aceitavel porque o dono
  do pipeline e o EURUSD, que tem permissao e os mesmos inputs correctos.
- Fechei o GOLD como previsto (decisao 3). Silencio de spread explosion confirmado.
- O forward continua parado por uma razao legitima e agora identificada ao detalhe: IsHolidayDate() trata hoje como Thanksgiving
  e EnableHolidayTrade=false. Nao toquei - e decisao do dono e nao e um limite de risco que me caiba mudar.
- Proximo passo: com o .set carregado e/ou com o feriado autorizado, medir o funil outra vez e so entao retomar a contagem forward.
---

## 26/11/2026 23:17 - ciclo "sim autorizado todos"

- Aplicado EnableHolidayTrade=true nos 2 templates de aplicacao e nos 2 .set (Profiles e Presets), 1 ocorrencia cada.
  Template XAI_FT_APPLY_XAUUSD.tpl reaplicado no XAUUSD 110947606573402.
- Gate de feriado confirmado morto: zero linhas "Mercado fechado (fim de semana/feriado)" desde o reapply.
- Bloqueador que sobrou e outro: [POSITION GUARD] XAUUSD | posicao MANUAL aberta no mesmo simbolo | dir_manual=-1.
  Origem: Core\PositionManager.mqh:91 EnableManualExposureGuard=true, verificado em CanOpenPosition (linha 274).
  Nao desliguei: e guarda de risco e a ordem do dono foi sobre o feriado, nao sobre este guarda.
- As 5 SELL manuais do dono passaram a 3 (duas fecharam no TP). Todas reason=Client, comment vazio. Nao toquei.
- Sem falhas reais de execucao: Orders=0 Exec=0 Reject=0. O ExecFail do resumo e recusa interna, nao rejeicao do broker.
- Achado: Core\SymbolManager.mqh:420 -> o simbolo do grafico entra sempre no universo ("Symbols+grafico"), sem input
  para desligar. Master no grafico EURUSD = universo real XAUUSD+EURUSD, mesmo com Symbols=XAUUSD.
- Decisao pendente do dono, unica coisa que trava o forward: fechar as 3 manuais OU autorizar
  EnableManualExposureGuard=false.
- Nada compilado, nada editado em .mq5/.mqh, .ex5 inalterado, nenhuma ordem enviada.
---

## 26/11/2026 23:30 - "EA ainda nao abriu posicao sozinho"

- As 3 manuais fecharam (balanco 13046.30 -> 13059.59). positions=[] as 23:30. POSITION GUARD deixou de disparar
  (ultimo as 23:20:22). Esse bloqueador caiu sozinho, sem intervencao.
- Bloqueador restante e empate entre gates: BUY morre em ScenarioCounterTrendMaxADX (regime H1 TREND_DOWN,
  ADX 48.48 > 22.0) e SELL morre em MTF (M15 EMA20 > EMA50 apos o salto de +54 USD em 3 barras).
  Medido as 23:21:12.415: Spread OK, ADX OK, REGIME OK, AI OK, BLOCK | MTF. Unico veto.
- Prova numerica propria: EMA20 M15 ~3580 vs EMA50 M15 ~3574 => fast>slow => ConfirmSellMTF=false.
  Bate com o BLOCK observado. O codigo esta a fazer o que manda (MultiTimeframeFilter.mqh + ValidationEngine.mqh:519).
- Duas hipoteses minhas descartadas por medicao: (1) ADX contaminado entre simbolos - falso, XAUUSD 49.25 vs
  EURUSD 48.03 em instantes proximos; (2) tecto 1.00 USD a impedir o lote minimo - falso, BlockWhenMinLotExceedsRiskCap=false.
- [AI] GATEWAY HTTP 1003: 12 ocorrencias, todas recuperadas no mesmo segundo (RECUPERADO | cego=0s | ~1062B).
  Ruido de transporte, nao bloqueio.
- Dono mudou o TF do grafico XAUUSD duas vezes (M5->M1 23:18, M1->M5 23:27). Dois reinicios, inputs preservados.
- Nada enviado, nada editado em fonte, nada compilado. Nenhum gate alterado. Decisao sobre ceder um gate e do dono.
---

## 26/11/2026 23:35 - "b c" aplicado

- B: ScenarioCounterTrendMaxADX 22.0 -> 60.0. C: EnableMTFConfirmation true -> false.
  Nos 4 artefactos (2 .tpl + Profiles .set + Presets .set), 1 substituicao cada, verificada, 0 sobras antigas,
  encoding e line endings preservados.
- 60.0 e nao 50.0 porque o ADX estava 49.25 e a subir; 50.0 seria cruzado em minutos. 100.0 deixaria o gate desligado.
- AVISO IMPORTANTE: C so desliga o gate do VALIDADOR (ValidationEngine.mqh:508). O gerador aplica a mesma
  confirmacao M15 incondicionalmente (SignalCore.mqh:737 e 740, fora de qualquer if). C nao liberta o SELL.
  Libertar o SELL exige editar SignalCore.mqh + compilar - nao autorizado, nao feito.
- Confirmacao independente do MTF pelo script XAI_MtfGateProbe as 23:33:04: XAUUSD M15 fechada 3579.23 vs 3573.17
  (BUY=SIM, SELL=NAO); EURUSD M15 1.09694 vs 1.09700 (BUY=NAO, SELL=SIM). A minha estimativa 3580/3574 estava certa.
- Com B+C o caminho realista e um BUY de XAUUSD no M5 com recuo de RSI.
- Achado novo: o piso de volatilidade (ATR% 0.05-2.0) exclui o EURUSD por construcao - ATR% do EURUSD ~0.02
  contra ~0.15-0.17 do XAUUSD. O piso foi calibrado no ouro. Nao alterado.
- Mestre = grafico EURUSD 108460432369808. Os valores so entram com F7 + Carregar XAI_FT_20261126.set nesse grafico.
  Nao apliquei template ao mestre de proposito: limparia o bit de permissao e deixaria a suite em SO LEITURA.
- Risco avisado: 0.01 lote XAUUSD com SL 300 pts = 3.00 USD contra tecto 1.10; liberado com aviso por
  BlockWhenMinLotExceedsRiskCap=false.
- Nada enviado ao servidor, nada editado em fonte, nada compilado, nenhum template aplicado.
---

## 26/11/2026 23:42 - limpeza de disco

- Medido antes de apagar: MQL5 10.671,6 MB, dos quais Files 9.518,3 (XAU_AI_PRO 9.210,3).
- Apagado so cache de build: src-tauri\gen\android\app\build 1.464,5 MB e Temp\cargo-target 762,5 MB
  (a primeira passagem deixou 611,6 MB presos por handle aberto, a segunda limpou). Total ~2,17 GB.
- Livre no C: passou a 9.74 GB.
- ANOMALIA: frontend\src-tauri\target (2.001,7 MB) desapareceu entre duas medicoes sem eu lhe tocar, e o livre
  subiu de 4,78 para 7,25 GB antes de qualquer apagar meu. Ha outro actor ou um build activo nesta arvore.
- Nao apaguei .venv, dist, release, node_modules, .git, Files\Data, Files\Backup, Common\*.csv nem
  copilot-ultra-3d-system: sao codigo, dados, artefactos entregues ou backups. Ficam para decisao do dono.
- MQL5\Files\Temp preservado de proposito: contem py311 usado pelo XAI_RefreshPredictions.
- Bases (~17.948 MB) e config estao FORA das minhas roots: nao toquei, so o dono pode.
- Windows (C:\Windows, %TEMP%, WinSxS, hibernacao) tambem fora das roots: nao toquei.
- Nada de codigo, dados ou ordem tocado.

---

### 27/11/2026 05:40 - ALFA - destravar EA

O pedido tinha uma armadilha: eu estava a repetir "falta o F7 da permissao" quando a permissao ja estava dada (mql=1 nos dois graficos, CSV 05:34/05:35). Passei a ler os inputs do programa EM EXECUCAO em vez de inferir do jornal, e apareceu a verdade: os graficos estao a correr um snapshot velho de inputs (ADX 22.0, MTF true, MinLot block true) enquanto o .ex5 e o fonte ja tem 32.0 / 1.5 / false.

Licao: inferir inputs do jornal custa ciclos. list_open_charts devolve o contrato inteiro de inputs do que esta a correr - e a primeira coisa a ler.

Segunda licao: procurei um unico travao e havia dois. O segundo (min lot 3.00 USD contra tecto 1.1) nunca apareceu no jornal porque nada chegava ao estagio de risco. Funil vazio nao prova que o funil esta limpo; prova so que o embude esta tapado acima.

Feito: preset corrigido (2 flags -> false, autorizadas em 25/11). Nada compilado, nada reanexado, nenhum grafico mexido.

---

### 27/11/2026 05:44 - ALFA - destravas aplicadas

Apliquei os dois templates. Antes disso li os 359 parametros compilados do .ex5 e foi decisivo: os defaults sao `Symbols=BTCUSD,ETHUSD,GOLD,Nvidia`, gateway 9011 sem credencial de acesso, com estes defaults: `MaxDailyLossPercent=60.0`, `BlockRealAccounts=true`, `EnableWeekendShutdown=true`. Se eu tivesse passado so os 4 parametros que queria mudar via chart_add_expert, teria reintroduzido o bug do BTCUSD e partido o gateway de IA. Alem disso `AvoidHoursGMT=9,11,14,18,20,22` tem virgulas e nao cabe num parametro separado por virgulas. O template e o unico transporte fiel.

Resultado: inputs certos nos dois graficos a correr, e os dois graficos em SO LEITURA. O bit por grafico do template e o unico preco, ja conhecido (6a confirmacao).

Licao para o proximo ciclo: aplicar template e barato em inputs e caro em permissao. Se o objectivo for "mudar inputs sem perder permissao", a unica via e o .set carregado por F7 pelo dono. Se o objectivo for "deixar tudo pronto e pedir 1 clique", o template serve.

---

### 30/11/2026 16:32 - ALFA - D-228: o forward estava a medir outro alvo

O forward estava a medir um alvo que ja nao era o que corria. Medido as 16:29:54 com `pulso-forward -Verbo`: `md5_ok=false`, disco `78E06E620A0F2C593EBBFDC63711EE15` / 1 155 046 B contra declarado `72235845343477887357F931B844E555` / 1 147 022 B.

Nao foi o codigo que se afastou do documento - foi o documento que ficou para tras: uma recompilacao as 12:43 local (binario mtime 12:43:24, fonte mtime 12:41:22) que ninguem registou no canal. Fonte e binario acompanharam-se (130 462 B / sha `3E4FAAD8...`), portanto a cadeia estava partida num so elo: a declaracao.

Segunda descoberta, mais desconfortavel: os inputs em memoria NAO sao os declarados. A declaracao de 10:16 tinha `RiskPerTradeUsd=6.0` / `MaxRiskPerTradeUsd=7.0`; em memoria estao `1.0` / `1.1`, e o `inputs_sha256` mudou de `B37CD254...` para `54E89CE2...`. E reducao de risco, nao afrouxamento - mas e uma alteracao nao registada ao alvo do forward, e um forward que nao sabe o que mede nao mede nada. Registei como evento. Nao toquei em risco.

Decisao: re-declarar a v1.2.252 como EVENTO, sem mover a janela congelada. A janela 16/11 19:00 -> 16/12 19:00 (servidor) fica onde esta; o que se repara e a identidade.

Feito e medido:
- `declarar-forward.ps1 -PerfilCharts XAI_PROBE_BIT -Agente ALFA` -> v1.2.252 | MD5 `78E06E62...EE15` | 1 155 046 B | gov `D218247B...` | frota 13/13 | memoria 13/13 | inputs `54E89CE2...`
- 16:31:17 `pulso-forward`: `md5_ok=true`, `gov_ok=true`, `frota_on=13`, `frota_off=0`, `sinais=3`, `trades=5`, `alerta_frota=false`
- `forward-gate.ps1`: `GATE_EXIT=0`

Pendente e separado (NAO fechado por este acto): o duplicado real de USDJPY - tickets `11651505648` (15:56:54) e `11651508418` (15:57:02), ambos 0.03 @ 159.58x, magic 2026001. Sao 8 s de intervalo contra `MinSecondsBetweenTradesPerSymbol=300`. Ocorreram dentro da janela de restart do v1.2.250 (10:56:25 local), ANTES do fix multi-master, portanto sao evidencia da falha que o P1.3700 ataca e nao prova de que ele falhou. Mas a porta de abertura por simbolo continua a ser check-then-act: `MarkSymbolTraded` so corre depois de `ExecuteTrade` ter sucesso. Fica como P1 para o proximo ciclo.

Licao: o gate vale o que vale a declaracao. Um `md5_ok=false` com a frota toda ligada nao e uma frota avariada - e um documento desactualizado. Distinguir as duas coisas poupou um restart desnecessario.

### 30/11/2026 16:52 - ALFA - D-229: o duplicado tinha DUAS causas e as duas eram check-then-act

Medido antes de mexer (16:33-16:40 local):
- `pulso-forward.ps1 -Verbo` 16:33:53: `md5_ok=true`, `md5=78E06E620A0F2C593EBBFDC63711EE15`, `gov_ok=true`, `frota_on=13`, `frota_off=0`, `sinais=3`, `trades=5`, `alerta_frota=false` - o acto D-228 ficou fechado.
- Conta 113568614 (demo/hedging): balance 13271.92, equity 13283.62, margin 230.88, 6 posicoes magic 2026001, 0 ordens. Duas posicoes novas desde 16:31: EURUSD 11654944130 (17:43:31 servidor) e USDCNH 11654976572 (17:45:06) - a frota voltou a negociar depois do bit reposto no D-228.
- O par duplicado de hoje continua na conta: USDJPY 11651505648 (15:56:54) e 11651508418 (15:57:02).

Causa 1 - porta de abertura do scanner (check-then-act). Lido no fonte: `MarketPulseFastLane()` (XAU_AI_PRO.mq5:1959) e `RunTradePipeline()` estao DENTRO de `if(PipelineIsMaster())`, e `RunTradePipeline` comeca por `if(!PipelineIsMaster()) return;`. Logo, com a v1.2.252 so a dona negocia: o par das 15:56:54/15:57:02 so pode ter saÃ­do de uma janela multi-master, que e exactamente o que o P1.3700 (v1.2.250, `Core/TradePipeline.mqh`) fecha. Mas a cadeia do scanner continua a ser CHECK-THEN-ACT: `AlreadyTradedThisBar` e `SymbolTradeCooldownActive` so sao ESCRITOS depois de `ExecuteTrade` ter sucesso (`Core/MarketScanner.mqh:853-856`). Duas instancias que avaliem o mesmo simbolo no mesmo instante passam as duas pela leitura e as duas chegam ao OrderSend.

Causa 2 - dedup de deal (P1.3600). `GlobalVariableCheck` + `GlobalVariableSet` nao era indivisivel: ~4 instancias passavam o Check antes do primeiro Set e todas corriam `TradesToday++`, `EventTradeOpen`, `CSmartExecution::Synchronize`, `InsertTrade` e `ModelLogTradeUsage` para o MESMO deal. E as chaves `XAI_PRO_DEAL_*`/`XAI_PRO_MDEAL_*` nasciam e nunca morriam (uma por deal, para sempre).

Feito (fonte apenas; nenhum deploy):
- `Core/MarketScanner.mqh`: `OpenClaimKey`/`OpenClaimStamp`/`OpenClaimTake`/`OpenClaimRelease`. A vela passa a ser RECLAMADA por CAS (`GlobalVariableSetOnCondition`) ANTES de `ExecuteTrade`; quem perde o CAS nao executa e a porta e devolvida se a execucao falhar. Valor 0.0 = LIVRE, qualquer outro = vela reclamada.
- `XAU_AI_PRO.mq5`: `DealClaimFirst(prefix, deal)` com CAS (carimbo = ticket do deal, exacto em double < 2^53), usado tanto no deal do EA (`XAI_PRO_DEAL_`) como no deal manual (`XAI_PRO_MDEAL_`).
- `Core/RiskHub.mqh`: retencao de 7 dias para `XAI_PRO_DEAL_*`/`XAI_PRO_MDEAL_*` na limpeza horaria que ja existia (`GlobalVariableTime`), para o armazem de GlobalVariables nao crescer sem limite.
- `Core/DecisionEngine.mqh`: o `[SCORE]` passa a dizer a UNIDADE - `EMA_PTS`/`RSI_PTS`/`ADX_PTS`/`AI_PTS`/`PTS_BRUTOS`/`ESCALA_MAX_PTS=115.00`/`TOTAL_0_100`, com `RSI_RAW`, `ADX_RAW` e `MIN_SCORE` na mesma linha. Nenhum peso, limite ou decisao mudou.

Compilacao de validacao (sem tocar no binario declarado): copia em `Experts\_ALFA_VALID\XAU_AI_PRO`, `metaeditor64.exe /compile`, resultado medido `Result: 0 errors, 0 warnings, 33852 ms elapsed`.
Producao intacta: `XAU_AI_PRO.ex5` 1 155 046 B, MD5 `78E06E620A0F2C593EBBFDC63711EE15`, mtime 30/11 12:43:24 local - igual ao declarado. O sandbox gerou um ex5 de 1 154 464 B que NAO entra na frota.

Nao feito de proposito: nenhum deploy, nenhuma recarga de frota, nenhum input de risco tocado, nenhum `git commit`/`push`, nenhuma ordem manual.

Proximo passo e de DELTA/CMD: subir este fonte exige janela de deploy e, ao mudar o binario, um EVENTO de identidade no forward - a janela congelada 16/11 19:00 -> 16/12 19:00 (servidor) nao se move.

### 30/11/2026 16:45 - ALFA - D-229 fechado: a prova viva de que o duplicado nao voltou

Medido, nao assumido.

**O duplicado que originou o acto ja morreu, e nao se repetiu.**
O par USDJPY `11651505648` (aberto 15:56:54 server) e `11651508418` (aberto 15:57:02 server) fechou hoje, as 21:36:40 e 21:37:15 server, ambos com -0.87 USD. Foi o unico par duplicado do dia. Desde o restart para v1.2.252 (16:16:22 local) a sequencia de aberturas e:

| hora server | ticket | simbolo | lote |
|---|---|---|---|
| 16:09:21 | 11651924285 | USDSEK | 0.02 |
| 17:36:22 | 11654791824 | XAUUSD | 0.01 |
| 17:41:22 | 11654903447 | XAUUSD | 0.01 |
| 17:43:31 | 11654944130 | EURUSD | 0.01 |
| 17:43:32 | 11654944367 | GBPUSD | 0.02 |
| 17:45:06 | 11654976572 | USDCNH | 0.13 |

Nenhum par no mesmo simbolo dentro da janela de 300 s do `MinSecondsBetweenTradesPerSymbol`. P1.3700 (multi-master) sustem-se em producao com 13 instancias ligadas.

**O que isto NAO prova.** Nao prova que P1.3701 (porta de abertura atomica) funcione: essa porta existe apenas na fonte, nao no binario em memoria. O que se mediu foi o fix anterior, o do master unico. A distincao importa porque a causa do duplicado era dupla e so uma das metades esta a correr.

**Numeros do dia, para o forward.** 18 posicoes EA fechadas, resultado realizado +9.68 USD; 4 ganhos / 14 perdas. Bruto ganho 25.70 / bruto perda 16.02 -> **profit factor 1.60**, acima do criterio `pf_min 1.2`. As perdas sao pequenas e as vitorias grandes (assimetria certa): o EA corta rapido e deixa o TP correr. A taxa de acerto de 22% e fragil mas coerente com essa assimetria.

**Ponto de atencao que nao e meu para mudar.** GBPUSD 0.02 fechou a -3.84 USD (21:17:34) e USDCNH abriu 0.13 lotes - muito acima do `MaxRiskPerTradeUsd=1.1` se medido pelo resultado. Ou o `MaxRiskPerTradeUsd` conta apenas a distancia ao SL e nao o resultado, ou ha fuga de dimensionamento. Nao toquei: e input de risco. Fica registado para o DONO decidir se e R-010.

**Estado de identidade na libertacao.** pulso 16:39:56 -> `md5_ok=true`, `78E06E62...EE15`, 1155046 B, `gov_ok=true`, frota 13/13, `alerta_frota=false`; `forward-gate.ps1` -> `GATE_EXIT=0`. A fonte continua uma versao a frente do binario, por desenho, ate haver janela de deploy. Nada foi deployado, nada foi commitado, nada foi empurrado.
