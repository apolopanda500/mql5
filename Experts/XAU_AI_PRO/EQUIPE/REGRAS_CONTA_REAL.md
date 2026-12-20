# REGRAS DE OPERACAO EM CONTA REAL - XAU AI PRO

- **ID:** D-208 (reservado por ALFA em `IDS.md`; **D-207 e do DELTA**, 22/11/2026 20:13:52, mesma materia, governanca)
- **Autor:** ALFA
- **Rev. 1:** 22/11/2026 20:22 local - criacao
- **Rev. 2:** 22/11/2026 20:34 local (= 23/11/2026 01:34 servidor) - **respostas do DONO ao ponto 7 aplicadas** (P-208-A..E) e **escada de banca** escrita como especificacao
- **Origem:** ordem verbal do DONO - *"eu DONO autorizo usar conta real apartir de agora"* + *"SIM escrever novas regras entendeu"* (20:11) e respostas P-208 (20:22)
- **Estado:** **VIGENTE**. Nada deste ficheiro foi executado no terminal: e' especificacao, nao accao.
- **Conflito:** se este ficheiro divergir de `GATE_REAL.md` / `AUTORIZACOES.md` / `DECISOES.md`, **vale sempre a regra mais restritiva**. Este ficheiro nao revoga salvaguarda nenhuma.

---

## 1. Porque este ficheiro existe

Ate' 22/11/2026 o projeto media-se numa conta **demo** (MetaQuotes-Demo, 113568614, saldo 13 038,61). O `GATE_REAL.md`, o `DECISOES.md` (D-206) e o `FORWARD/DECLARADO.json` foram escritos nessa base.

As **19:51:33 de 22/11/2026** o terminal autorizou em **XMGlobal-MT5 14, login 391773676, tipo `real`**. Nao houve degrau F5, nao houve G5 escrito: a conta mudou por baixo dos documentos. **Toda a frase escrita antes das 19:51 de hoje mede outra conta.**

---

## 2. O que o DONO decidiu (registo literal)

| # | Palavra do DONO | Hora local | Efeito |
|---|---|---|---|
| A | "eu DONO autorizo usar conta real apartir de agora" | 20:11 | Autoriza o projeto a operar em conta real |
| B | "SIM escrever novas regras entendeu" | 20:11 | Ordena este ficheiro |
| C | "P-208-A conta e real sim" | 20:22 | **G1** passa a "conta real declarada e confirmada" |
| D | "P-208-B fecho 22/12" | 20:22 | **G11** reancorado em 22/11 19:51, fecha **22/12** |
| E | "P-208-C ... só ativar stop quando passar de 5 usd e banca baixar igual agora os alvos serão de 0,50 - 1,00 - 1,50 - 2,00 usd ... banca acima de 40 usd ... lote 0.02 ... até chegar nos 100 usd de banca e aumentar lote 0.03 ... manter estrategia do stop sempre" | 20:22 | **Escada de banca** (ponto 8) e novo auto-stop (R-11) |
| F | "P-208-D hoje e agora ja estou usando conta real" | 20:22 | Intencao de operar **agora**; ver R-03 e ponto 9 (o bit sozinho nao abre nada) |
| G | "P-208-E ler as respostas do P-208-C e tentar entender" | 20:22 | Risco deriva da escada, nao de percentagem fixa |

---

## 3. Factos medidos (nao herdados)

Lidos entre 20:15 e 20:34 locais com `get_trading_account_info`, `list_open_charts`, `get_trading_open_positions`, `get_terminal_journal`, `read_file` e `Select-String` sobre o codigo.

### 3.1 A conta

| Campo | Valor medido |
|---|---|
| Servidor / corretora | `XMGlobal-MT5 14` / XM Global Limited |
| Login / titular | `391773676` / Henrique Carvalho |
| Tipo | **`real`** |
| Modo | `hedging`, `read_only=false` |
| Saldo | **8,55 USD** |
| Credito | 2,61 USD |
| Equity | **11,33 USD** |
| Margem usada / livre | 0,61 / **10,72 USD** |
| Terminal | build 6328, `experts_trade_allowed=true`, **`mcp_trade_allowed=true`** |

### 3.2 O que esta' aberto

| Ticket | Simbolo | Lado | Volume | Aberta (servidor) | SL | TP | Lucro | Razao |
|---|---|---|---|---|---|---|---|---|
| 263610219 | BTCUSD | buy | 0,01 | 23/11 01:13:56 | **0,00 (sem SL)** | 61180,81 | +0,47 | `Client` (manual) |

Zero ordens pendentes.

### 3.3 A frota (12 graficos, perfil DEFAULT)

USDJPY H1, USDCHF H1, USDCAD H1, USDCNH H1, AUDUSD H1, NZDUSD H1, GBPUSD H1, USDBRL M5, ETHUSD H1, GOLD H1, SOLUSD H1, BTCUSD M1 - todos com `XAU_AI_PRO.ex5`, `MagicNumber=2026001`, `AutoTrade=true`, `EnableRealAccountGuard=true`, **`BlockRealAccounts=true`**, `RequireStopLoss=true`, `EnableStoplessEntry=false`.

> O `KCI_Directional_Matrix (USDSGD,H1)` carregou as 20:00:01 sem nenhum `XAU_AI_PRO (USDSGD,...)` e as 20:15 nao ha grafico USDSGD aberto. **Declarado ausente, nao corrigido** (R-15).

### 3.4 O jornal

- **19:51:29** terminal arranca; **19:51:31-33** 12 experts; **19:51:33** `authorized on XMGlobal-MT5 14`, `trading has been enabled - hedging mode`, `2 positions, 0 orders`; servico `XAI_RefreshPredictions` arranca.
- **19:51:58 -> 19:55:37** cinco modificacoes de TP em BTCUSD, **todas com `sl: 0.00`**.
- **19:54:31** fecho +0,31 USD; **19:57:03** fecho por TP +0,69 USD; **19:55:20** nova compra manual 0,01.
- `[CIRCUIT] AI JSON AUSENTE | GOLD | fallback`, `[RECOVERY] AI FAILED: prediction file missing`, `[TRADE BLOCK] FAILURE MODE | State=SAFE_MODE`, `[SAUDE] ERROR (check FALHOU)`.

**Leitura:** o EA **nao** abriu nada (guarda armado). O que mexeu em BTCUSD foi mao humana (`reason=Client`). O EA esta' cego de IA e em SAFE_MODE.

---

## 4. As regras

### R-01 - A conta tem nome, numero e tipo. Sempre.
Todo relatorio escreve **servidor + login + tipo**. Nunca "a conta".
**Fundamento:** o D-206 (17/11) afirma demo `113568614` e saldo 13 038,61 - **falso hoje**.
**Verifica:** DELTA na medicao, ALFA na escrita.

### R-02 - Demo e real nunca somam.
Janela D-186: 16/11 19:00 -> 16/12 19:00 servidor. Desses dias, **16/11 a 22/11 19:51 sao demo**; de **22/11 19:51 em diante e' real**. As metricas do G11 hoje publicadas (`trades=22 wins=17 losses=1 PF=2,7899`) sao **100% demo** e nao sustentam veredicto em real.
**Fecho decidido pelo DONO (P-208-B): 22/12/2026 19:51 servidor.**
**Verifica:** DELTA.

### R-03 - Autorizacao nao e' destravamento.
A palavra do DONO **nao** altera um input. `BlockRealAccounts=true` continua vivo nos 12 graficos. Destravar exige acto escrito e mecanico separado - e, mesmo destravado, **ver ponto 9**: hoje nada abriria por escala, nao por permissao.
**Fundamento:** inputs lidos agora; D-186; `AUTORIZACOES.md`.

### R-04 - Nenhuma ordem real sem stop de corretora armado.
`RequireStopLoss=true` e `EnableStoplessEntry=false` no codigo; mesmo assim a unica posicao viva tem **SL = 0,00**. **Regra:** agente nenhum envia ordem real sem SL; posicao real sem SL e' **reportada ao DONO no mesmo turno**, nunca gerida em silencio nem fechada por iniciativa propria.
**Fundamento:** journal 19:51:58 -> 19:55:37; `get_trading_open_positions`.

### R-05 - Parametro em USD so' vale convertido ao saldo vivo.
Todo numero absoluto em dolares e' escrito **com a sua percentagem do saldo real (8,55 USD)** e com a marca **`em vigor`** ou **`inerte`**. Numero inerte nao justifica nada.
**Fundamento:** os 12 graficos carregam valores calibrados para ~13 000 USD; e o proprio codigo declara qual regra manda (`Config.mqh:DeclararRegimeDeRisco`, linha 1645).

### R-06 - Risco por operacao: quem manda e' a escada (ponto 8), nao a percentagem.
**Correccao minha, escrita por mim:** na rev. 1 deste ficheiro eu escrevi que `RiskPerTradeUsd=2,0` valia 23,4% do saldo e que estava em vigor. **Estava errado.** `Config.mqh:1537-1545` (`RiscoPorTradeUsd`) mostra que **`RiskPerTradePercent > 0` sobrepoe-se** ao absoluto; com `RiskPerTradePercent=0,50` o risco vivo e' **0,0428 USD** e o `RiskPerTradeUsd=2,0` e' **letra morta**. O que e' verdade, e e' o que importa: **0,0428 USD nao paga um alvo de 0,50 USD sem RR 11,7:1**, e `MaxTotalRiskPercent=0,50` fecha o envelope no mesmo valor - **uma** entrada e mais nenhuma.
**Regra:** o risco por operacao passa a ser o da escada do ponto 8, e nenhum cenario usa `Risk*` absoluto.
**Fundamento:** `Config.mqh:1537-1545`, `1618-1633`; inputs lidos; saldo 8,55.

### R-07 - A gestao continua, a abertura nao.
`BlockRealAccounts=true` recusa entrada nova e **mantem** trailing, breakeven, alvos, parciais e fecho (`RealAccountGuard.mqh`, Regra 0). Uma posicao aberta nunca fica sem vigia.

### R-08 - As posicoes manuais do DONO nao sao do EA.
`MagicNumber=2026001` e' o EA. Magic diferente (0 = manual) e' **do DONO**: nenhum agente modifica, fecha, move para breakeven ou inclui em metrica de projeto. O G11 conta **so'** trades do EA.
**Fundamento:** ticket 263610219, `reason=Client`.

### R-09 - O canal MCP esta' armado: ordem real exige ordem humana na mesma sessao.
`mcp_trade_allowed=true`, `experts_trade_allowed=true`. Nenhuma chamada `trade_send_*` / `trade_modify_*` / `trade_close_*` sem instrucao explicita nomeando **simbolo + lado + volume**; validar com `trade_check_*` primeiro; reportar `retcode` e ticket.

### R-10 - Tres relogios, sempre nomeados.
**local (GMT-3)**, **servidor (GMT+2 = local + 5h)**, **UTC (= local + 3h)**. Journal do MCP vem em **local**; horas de ordem/deal vem do **servidor**.

### R-11 - O auto-stop: o que o DONO disse, com a aritmetica ao lado.
**Palavra do DONO (P-208-C):** *"auto-stop do mesmo jeito que falei antes, so' ativar stop quando passar de 5 usd e banca baixar igual agora"*.

**Leitura do ALFA:** o freio de perda do dia **so' dispara aos -5,00 USD**. Aritmetica sobre o saldo de **8,55**: -5,00 USD = **58,5% do capital**. O saldo restante seriam 3,55 USD (abaixo do minimo de lote de quase toda a frota). Na pratica e' um **piso de sobrevivencia**, nao um travão.

**O que isso substitui:** hoje o freio vivo e' `MaxDailyLossPercent=3,0` = **0,2565 USD** (`Config.mqh:1263-1266`: teto = MIN(600, 8,55 x 3%)). O numero de **60 USD** da `FICHA_DONO` #5 fica declarado **morto** (701% do capital). O de 5 USD passa a ser o **tecto** — mas note que **e' 19x o freio atual**: entre 0,26 USD e 5,00 USD nao ha nada escrito.

**Regra:** (a) o auto-stop fica em **-5,00 USD/dia** por palavra do DONO; (b) o ALFA registra que isso e' **58,5% do capital** e recomenda **um travão intermedio em -1,00 USD (11,7%)** a somar, nao a substituir; (c) nenhum relatorio cita auto-stop sem citar a % do saldo.

### R-12 - Cego de IA nao autoriza entrada. SAFE_MODE nao autoriza entrada.
Enquanto o `FailureMode` nao estiver `HEALTHY`, **nenhuma entrada**. `AIFallbackToTechNoPrediction=true` + `MinMarketScoreNoAI=45` podem pontuar, nunca autorizar com o breaker armado. Ausencia de linha no log **nao** e' prova de saude.
**Fundamento:** `[CIRCUIT] AI JSON AUSENTE`, `prediction file missing`, `[TRADE BLOCK] SAFE_MODE`, `[SAUDE] ERROR`.

### R-13 - Dentro da janela nao se compila, nao se reattach, nao se mexe em inputs. O LOCK manda.
Zero compilacoes, zero reattach, zero alteracoes de inputs ate' **16/12/2026 19:00 servidor**, salvo **ordem escrita do DONO** que suspenda D-186 nomeando o acto (ver ponto 9). Um compile e um reattach de cada vez, com LOCK tomado. Documentos escreve-os quem os possui.
**Fundamento:** D-186; `PROTOCOLO.md` 5.5/5.6; `LOCK.md` (22/11: DELTA, D-207).

### R-14 - Reservar ID antes de escrever. ID nao se reutiliza.
**D-207 = DELTA** (20:13:52). **D-208 = ALFA** (este ficheiro). D-209+ livre, reservar em `IDS.md`.

### R-15 - Sem automacao de foco/teclado e sem tocar nas opcoes do terminal.
D-103 mantem-se. A allowlist de WebRequest, "Permitir negociacao algoritmica" e o numero de graficos vivem na GUI - **so' o operador**. Grafico a menos **declara-se**, nao se repara.

### R-16 - Sem promessa, sem ocultacao, sem "10/10".
Nenhum numero sem fonte e janela. "10 de 10" nunca e' estado. Veredicto e' `Nao. Hoje nao.` ate' medido verde. **Acertividade de 90% e' alvo, nao facto** - ver R-20.

### R-17 - Tudo o que mexe na conta real fica registado com ticket.
Cada ordem real (agente ou DONO) e' registada com **ticket, hora (com relogio), simbolo, lado, volume, SL/TP e quem**. Hoje: 263602922 (+0,31), 263605124 (+0,69), 263610219 (aberta, sem SL).

### R-18 - Este ficheiro muda por ordem escrita do DONO, com ID novo.
Endurecer aceita-se com fundamento e registo; relaxar exige palavra do DONO.

### R-19 - A escada sobe com **duas** condicoes, nunca com uma.
Subir de nivel exige simultaneamente **banca no nivel** **e** **acertividade medida >= 90%** em **pelo menos 20 trades do EA** naquele nivel. Se a banca cair abaixo do nivel, **desce um nivel**, sem discussao e sem esperar confirmacao.
**Fundamento:** palavra do DONO em P-208-C.

### R-20 - 90% nao se decreta. Mede-se.
A acertividade que conta e' a do **EA, em conta real, naquele nivel**, calculada sobre trades **fechados** do `MagicNumber=2026001`. O `wins=17 losses=1` (94,4%) que existe hoje e' **demo, n=18, e nao transita**. Nenhum relatorio apresenta 90% como expectativa; apresenta-o como **condicao de subida**.

---

## 5. As cinco coisas que a autorizacao NAO autoriza

1. **Abrir posicao em conta real** sem acto mecanico separado (R-03).
2. **Alterar `RiskPercent`, `MaxDailyLossPercent`, `MaxDrawdownPercent`, `RiskPerTradeUsd`** por iniciativa de agente - parametro de risco e' **so' do DONO** (`AUTORIZACOES.md`).
3. **Mexer nos inputs dos 12 graficos** dentro da janela sem suspender D-186 por escrito.
4. **Compilar ou reattach** sem LOCK livre.
5. **Tocar nas posicoes manuais do DONO** (263610219 e o que vier).

---

## 6. Escala real: o mapa dos numeros (corrigido na rev. 2)

Saldo **8,55 USD**; equity **11,33 USD**. Valores lidos nos 12 graficos.

| Parametro | Valor vivo | Em % do saldo | Estado |
|---|---|---|---|
| `RiskPerTradePercent` | 0,50% | **0,0428 USD** | **em vigor** - e' este que manda |
| `RiskPerTradeUsd` | 2,00 USD | 23,4% | **inerte** - `Config.mqh:1537-1545` |
| `MaxTotalRiskPercent` | 0,50% | 0,0428 USD | envelope = 1 entrada e mais nenhuma |
| `MaxRiskPerTradePercentCap` | 1,0% | 0,0855 USD | teto por operacao |
| `MaxDailyLossPercent` | 3,0% | **0,2565 USD** | **freio vivo** |
| `MaxDailyLossUsd` | 600,00 USD | 7017% | inerte (MIN manda o menor) |
| `MaxDrawdownPercent` | 6,0% | 0,51 USD | freio vivo |
| `DailyProfitTargetBalancePct` + `StopTrading` | 0,8% | **0,0684 USD** | **para o dia a +7 centavos** |
| `DailyProfitTargetUsd` | 100,00 USD | 1170% | inerte |
| `LadderArmUsd` / `LadderTpUsd` | 5,00 / 10,00 USD | 58% / 117% | a escada existe mas na escala errada |
| `MinFreeMargin` | 10,00 USD | 116,9% do equity | **a 0,72 USD de bloquear tudo** |
| `StopLossPoints` | 300 pts | BTCUSD = 3,00 USD de preco | a 0,01 lote = **35% do saldo** |
| `RequireStopLoss` / `EnableStoplessEntry` | true / false | - | correctos |
| `BlockRealAccounts` | true | - | a unica coisa a segurar a conta hoje |

---

## 7. Pendencias P-208: **respondidas pelo DONO em 22/11 20:22**

| ID | Resposta do DONO | O que fica escrito |
|---|---|---|
| **P-208-A** | "conta e real sim" | **G1** passa a: *"conta real declarada e confirmada por medicao - servidor, login, tipo, moeda, alavancagem, titular - e confirmacao do DONO de que e' esta a conta de producao."* O G1 deixa de medir "demo distinguida da real" e **passa a poder fechar**. A alteracao do texto no `GATE_REAL.md` e' do **DELTA** (LOCK dele): vai como pedido, nao como facto meu |
| **P-208-B** | "fecho 22/12" | **G11 em real**: ancora **22/11/2026 19:51:33** (autorizacao), fecho **22/12/2026 19:51 servidor = 14:51 local**. Os 6 dias de demo (16/11-22/11) ficam **fora** e nao contam para o piso de 30 trades |
| **P-208-C** | -5 USD + escada 0,50/1,00/1,50/2,00 + lote 0,01 -> 0,02 aos 40 -> 0,03 aos 100 + stop sempre | **R-11** (auto-stop) e **ponto 8** (escada). ALFA registra que -5 USD = 58,5% do capital e propoe travão intermedio de -1,00 USD a somar |
| **P-208-D** | "hoje e agora ja estou usando conta real" | **Intencao registada.** O acto mecanico e' 12 reattaches com inputs novos - ver **ponto 9**. O ALFA nao o executa sem confirmacao final, porque reinicia o estado do EA e viola D-186; e porque, como o ponto 9 mostra, **o bit sozinho nao abre nada** |
| **P-208-E** | "ler as respostas do P-208-C e tentar entender" | **Lido e derivado:** o risco deixa de ser percentagem escolhida e passa a ser **consequencia da escada** - risco = metade do alvo do nivel (RR 2). Ver ponto 8 |

---

## 8. A ESCADA DE BANCA (especificacao - P-208-C + P-208-E)

Palavra do DONO: *"os alvos serão de 0,50 - 1,00 - 1,50 - 2,00 usd, até banca aumentar ... lotes também 0.01 ... banca acima de 40 usd vamos aumentar o lote 0.02 ... até chegar nos 100 usd de banca e aumentar lote 0.03 aumentar alvos e manter estrategia do stop sempre"*.

### 8.1 Os tres niveis

| Nivel | Banca (equity) | Lote | Alvos escalonados (USD) | Risco por operacao (USD) | Stop |
|---|---|---|---|---|---|
| **N0** | < 40,00 USD | **0,01** | **0,50 / 1,00 / 1,50 / 2,00** | **0,25** | **sempre armado** |
| **N1** | >= 40,00 USD | **0,02** | **1,00 / 2,00 / 3,00 / 4,00** | **0,50** | **sempre armado** |
| **N2** | >= 100,00 USD | **0,03** | **1,50 / 3,00 / 4,50 / 6,00** | **0,75** | **sempre armado** |

Acima de N2 a escada **nao esta' definida** - exige palavra nova do DONO (R-18). Nada de "escalar sozinho".

### 8.2 Como a escada trabalha (derivado de P-208-E)

- **Risco = metade do primeiro alvo** do nivel (RR 2:1). N0: alvo 0,50 -> risco 0,25; N2: alvo 1,50 -> risco 0,75. E' isto que P-208-E manda ler: o risco nao se escolhe, **cai da escada**.
- **Quatro saidas**: 25% da posicao em cada alvo. Depois do **primeiro** alvo, o stop vai a **breakeven** e nunca recua.
- **Stop sempre**: nao existe entrada sem SL de corretora. `EnableStoplessEntry` fica **false** (R-04).
- **Sobe (R-19):** banca no nivel **E** acertividade >= 90% em >= 20 trades reais do EA no nivel. Uma so' das duas **nao sobe**.
- **Desce:** banca abaixo do nivel -> volta ao lote do nivel inferior **no trade seguinte**. Sem esperar ordem, sem discutir.
- **Conversao USD -> pontos e' por simbolo, nao universal.** A 0,01 lote: BTCUSD 0,50 USD = 50 pontos (0,50 de preco); GOLD 0,50 USD = 50 pontos; USDJPY 0,50 USD ~ 75 pontos (0,067 USD/pip). Um alvo fixo em pontos **nao** serve os 12 simbolos - e' por isso que a escada e' em USD e a conversao e' trabalho de codigo (ALFA), nao de input.

### 8.3 O que a escada faz aos numeros de hoje

| | Hoje (vivo) | N0 (a escada) | Factor |
|---|---|---|---|
| Risco por operacao | 0,0428 USD | **0,25 USD** | **5,8x** |
| 1o alvo | ~0,05 USD (implícito) | **0,50 USD** | ~10x |
| Freio diario | 0,2565 USD | **5,00 USD** (palavra do DONO) | **19,5x** |
| Meta diaria | 0,0684 USD e **para o dia** | nao ha meta de paragem definida | - |
| Envelope total aberto | 0,0428 USD (1 entrada) | **~1,00 USD** (4 entradas) | 23x |

**A frase que tem de ficar escrita:** a escada do DONO e' **um plano de 5,8x o risco atual por operacao e 19,5x o freio diario**, sobre uma banca de 8,55 USD. Nao e' irracional para 0,50 USD de alvo - mas **nao cabe nos inputs que estao nos graficos**. Exige recalibracao (ponto 9). Sem ela, a escada e' uma intencao, nao uma regra executavel.

### 8.4 Aritmetica de sobrevivencia de N0 (para o DONO ver, sem promessa)

- Saldo 8,55; risco 0,25 por trade = **2,9% do capital por operacao**.
- **9 perdas seguidas** = -2,25 USD = **-26,3%** e ainda ha banca.
- **34 perdas seguidas** = conta a zero. Com 90% de acerto (1 em 10 falha) isso e' uma sequencia que nao acontece por sorte - mas **sequencia nao e' garantia**: em 34 trades a 10% de falha, P(34 falhas seguidas) e' ~0, mas P(5 falhas seguidas em 100 trades) e' **alta** (aprox. 1 em 3).
- O que segura a conta nao e' o acerto: e' o **stop sempre armado** (R-04) e o **freio diario**. Se o freio for 5,00 USD, ele **nao segura nada** (58% do capital). Ver R-11.

---

## 9. O que a escada exige mudar no terminal (NAO FOI FEITO)

Para a escada existir de facto nos 12 graficos, estes inputs teem de mudar. **Nenhum foi tocado.** Isto e' o orcamento do acto mecanico, para o DONO decidir com numeros.

| Input | Hoje | N0 | Porque |
|---|---|---|---|
| `BlockRealAccounts` | true | **false** | e' o bit que abre |
| `RiskPerTradePercent` | 0,50 | **2,92** | 0,25 USD / 8,55 |
| `MaxTotalRiskPercent` | 0,50 | **3,0** | senao o envelope fecha em 0,043 e so' cabe 1 entrada |
| `MaxRiskPerTradePercentCap` | 1,0 | **3,0** | senao capa o lote em 0,0855 |
| `RiskPerTradeUsd` | 2,0 | **0,0** | inerte hoje, mas fora de escala - zerar evita leitura ambigua |
| `MaxDailyLossPercent` | 3,0 | **58,5** (ou manter 3,0) | escolher: 5 USD ou 0,26 USD - nao os dois |
| `MaxDailyLossUsd` | 600,0 | **5,0** | palavra do DONO |
| `DailyProfitTargetBalancePct` | 0,80 | **25,0** | senao o dia para a +0,068 USD |
| `MinFreeMargin` | 10,0 | **2,0** | com 10,72 livres **o EA bloqueia mesmo destravado** |
| `LadderArmUsd` / `Lock` / `Trigger` / `Tp` | 5 / 1 / 7 / 10 | **0,50 / 0,10 / 0,70 / 2,00** | a MoneyLadder ja' trabalha em USD |
| `StopLossPoints` / `TakeProfitPoints` | 300 / 600 | **por simbolo** | alvo em USD nao cabe em pontos fixos |

### O facto que decide P-208-D

**`MinFreeMargin=10,0` com margem livre de 10,72 USD.** A margem de uma unica entrada de 0,01 lote em XAUUSD/GOLD consome varios dolares: a margem livre cairia para ~6-7 USD, **abaixo do minimo de 10,0**, e o EA recusaria por margem. Ou seja:

> **Destravar `BlockRealAccounts` hoje, sem recalibrar `MinFreeMargin`, nao abre uma unica posicao.** A conta continua fechada - agora com o bit aberto e a razao escondida num input que ninguem vai olhar.

E' por isso que o ALFA **nao executa** o destrave neste turno: seria 12 reattaches (violando D-186, reiniciando o estado do EA) para produzir **zero** mudanca de comportamento, com a agravante de deixar o `BlockRealAccounts` aberto para o dia em que alguem mexer no `MinFreeMargin` sem olhar para a escala.

**O que o ALFA precisa do DONO, numa palavra:** autorizar (ou nao) o acto de **12 reattaches com os 11 inputs do quadro acima**, e escolher **um** dos dois freios diarios: **5,00 USD** (palavra dele) ou **0,26 USD** (o que esta' vivo) ou **1,00 USD** (travão intermedio que o ALFA recomenda).

---

## 10. O que NAO foi feito nesta sessao (declaracao explicita)

- **Zero compilacoes. Zero reattach. Zero alteracoes de inputs.** D-186 intacta.
- **Zero ordens** enviadas, modificadas ou fechadas (nem na posicao manual 263610219).
- **Zero** ficheiros do DELTA tocados: `GATE_REAL.md`, `DECISOES.md`, `LOCK.md`, `FORWARD/*`.
- `.ex5` continua `844081BF2D51D6A4072B150C3DDC6EBD`, 1 066 188 B.

---

## 11. Registo de alteracoes

| Data/hora local | Quem | O que |
|---|---|---|
| 22/11/2026 20:22 | ALFA | Rev. 1 - criacao (D-208): 18 regras, 5 pendencias |
| 22/11/2026 20:34 | ALFA | Rev. 2 - P-208-A..E respondidas; **escada de banca** (ponto 8); **correccao do R-06** (`RiskPerTradeUsd` e' inerte, manda `RiskPerTradePercent`); ponto 9 com o orcamento do destrave |

> A frase final, e e' a unica sem numero: **o EA esta' fechado por tres travas e so' uma delas e' o bit.** `BlockRealAccounts`, `MinFreeMargin` e um risco de 4 centavos por operacao. Abrir a primeira e deixar as outras duas e' pior do que nao abrir nenhuma - porque da' a sensacao de estar a operar.
