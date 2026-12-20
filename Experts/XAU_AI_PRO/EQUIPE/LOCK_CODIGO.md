# LOCK DA ARVORE DE CODIGO - XAU_AI_PRO

- **[P1.3846]** (ALFA, 09:15-09:45) ACTO DE MEDICAO, zero codigo, zero builds, zero reloads, zero ordens minhas: o limiar 40.0 do P1.3845 produziu **CHURN DESTRUTIVO** - 10 entradas ETHUSD entre 08:38 e 09:35, **10 perdas**, cada uma fechada pelo VIGIA em 0,2-5 s com `TECTO risco efectivo` (limite EFECTIVO 162-202 pts contra spread de 300 pts), **-14.26 USD** so em ETHUSD e **-17.06 USD** na janela. E' o caso discriminante do **P1.3833** que faltava. Ver `FORWARD\NOTA_ALFA_20261213_P1.3846_CHURN_ETHUSD.md`.
- **[P1.3850]** (ALFA, 15:35-15:55) **FECHADO** - **O KIT DE RECARGA POR FICHEIRO NAO EXISTE** (acto de medicao e de limpeza; **zero ficheiros de codigo, zero builds, zero reloads, zero ordens**). Objectivo: tirar o obstaculo que travou a recarga do v1.2.333 no P1.3848 ("~250 inputs a repetir"). Tentativa 1: `chart_save_template` nos dois graficos -> `.tpl` de **142 738 B**; leitura byte a byte: **0** ocorrencias de `XAU_AI_PRO` e **0** de `2026001` - o template **nao tem o EA nem os inputs**, so as propriedades do grafico. Tentativa 2: `profile_add` (perfil novo `XAI_FWD_20261213_PRESNAP`, gravado as **15:33:21**) -> `chart01.chr` **142 766 B** md5 `209FE7405C03AA6B505467F7B8B8FC80` e `chart02.chr` **228 736 B** md5 `214DD103AE735C6EF7384B0A09D2B6F6`, e a contagem de `2026001` continua **0** nos dois: o attach feito por ferramenta **nao e persistido** no perfil. Consequencia medida: **nao existe em disco nenhuma copia dos ~250 inputs** dos dois graficos; o `profile_apply`/`chart_apply_template` nao servem de plano de recarga, e o `chart_add_expert` nao consegue transportar os **4 inputs com virgula no valor** (`Symbols`, `TradeSymbolAllowlist`, `CryptoSymbolsList`, `AvoidHoursList`) porque o argumento e uma lista separada por virgulas - repor por essa via devolveria esses campos aos defaults **em silencio**. A recarga do v1.2.333 so pode ser feita **pela GUI** (Expert Advisors -> Propriedades -> OK), que preserva os inputs, ou por attach programatico com payload completo e verificacao campo a campo. Risco operacional declarado e NAO testado: se o terminal reiniciar, estes dois graficos abrem **sem EA** (o `.chr` nao o descreve) - o forward pararia sem aviso, mas nao com parametros de risco errados. Limpeza: os dois `.tpl` (`XAI_RECARGA_BTC_20261213` e `XAI_RECARGA_ETH_20261213`) foram **apagados** por nao conterem o EA; o perfil `XAI_FWD_20261213_PRESNAP` foi **mantido** como prova (apaga-lo poderia trocar o perfil activo). Estado do EA enquanto se media: **vivo e a negociar** (`[STATUS] veredicto=PODE NEGOCIAR` as 15:32:05 e `[SCANNER] RESUMO ... trades=1` as 15:33:00), **P/L realizado do dia -55.32 USD | 49/200 trades**. Aviso de infraestrutura medido no journal do terminal: **3 quedas de ligacao** a XMGlobal-MT5 6 entre 15:28:29 e 15:32:09 (ping 204-559 ms). Nota: `FORWARD\NOTA_ALFA_20261213_P1.3850_KIT_RECARGA.md`.
- **[P1.3849]** (ALFA, 14:30-14:45) **FECHADO** - **O CHURN CONTINUA PORQUE A CORRECCAO NAO ESTA EM VOO, E O PORTAO DE SPREAD LE 1R ANTES DO TECTO** (acto de **medicao**, zero ficheiros de codigo, zero builds, zero reloads, zero ordens). MEDIDO as 14:30 (servidor 19:30), 1 h 45 min depois do build do P1.3848: `[START]` de v1.2.333 entre 12:40 e 15:00 = **0 registos**, e a linha `[RISK] CALC USD` de 13:46:23 sai **sem o campo `TetoPorOperacao`** que o P1.3848 acrescentou - ou seja, o binario **em voo** e ainda **v1.2.332** (`8AF7292B94006C17A6D1D7D59AE3C6BD`). Consequencia medida no dinheiro: entre 18:32:51 e 19:30:02 do servidor fecharam-se **9 posicoes ETHUSD, todas no 1o segundo e todas em perda** (-1.48, -1.60, -0.98, -1.34, -1.15, -1.22, -1.33, -1.18, -1.31 = **-11.59 USD**) contra **1 TP de BTCUSD +4.06 USD**: liquido **-7.53 USD** numa janela de ~57 min. PROVA VIVA do defeito (b) do P1.3847, agora com os dois numeros lado a lado no journal: `#2013865621` **VIGIA FIXOU limite EFECTIVO=264 pts | TECTO risco efectivo | R da abertura=467 pts** e `#2013865969` **282 pts | R=478** - nos dois casos o tecto ficou **abaixo do spread de 300 pts** e o vigia fechou em **0.16 s** (309 pts) e **0.29 s** (292 pts). RESPOSTA AO "PORQUE O PORTAO `SpreadVsEmergencyRMaxPct=50.0` NAO DISPAROU" (pergunta 4 do P1.3848), provada por leitura de codigo e por aritmetica com os numeros do proprio journal: o portao (`Core\ExecutionEngine.mqh` L1404-1425) compara o spread com `StoplessRiskDistancePoints()`, que e o **1R ANTES do tecto** - `[RISK] RISCO REAL DA ORDEM` publica **R=718 pts** a 0.410 lotes (risco 2.94 USD, 98.1% do tecto). O limiar de bloqueio e 50% de 718 = **359 pts**; o spread era **300 pts** -> passou por **59 pts de margem imaginaria**, porque a distancia que o VIGIA aplica nao e 718 mas `min(478, tecto 282) = 282 pts`, e o spread 300 **e 106% dessa**. O portao mede a distancia errada: guarda o R de dimensionamento, nao o R que fecha a posicao. NAO foi tocado neste acto (medicao); fica como candidato com a correccao ja em disco do P1.3848 (alvo do tecto = max(spread x 1.5, 1R) = 450 pts). EFEITO PREVISTO do binario novo, com os numeros de hoje: 0.49 lotes -> tecto 162 (reprovado); ~0.33 lotes -> tecto **459 pts** e o mesmo trade deixa de nascer morto. **POR MEDIR**: a recarga (decisao do DONO), o primeiro `[RISCO] LOTE REDUZIDO PELO TECTO` e a mortalidade ETHUSD depois dela. Nota: `FORWARD\NOTA_ALFA_20261213_P1.3849_CHURN_E_PORTAO.md`.
- **[P1.3848]** (ALFA, 11:55-12:45) **FECHADO** - **A ENTRADA QUE NAO CABE NO PROPRIO TECTO** (opcao **b** do P1.3847, autorizada pelo DONO). MEDIDO antes de tocar em codigo: `RiskCapPerTradeUsd()` = **3.00 USD** (`[RISCO EM VIGOR]` de 13/12 01:19), o lote de ETHUSD era dimensionado para **62.49 USD** de orcamento e o VIGIA cortava a **162 pts** contra um spread de **300 pts** - o tecto gastava **2.21 USD** dos 3.00 na reserva de saida (spread x 1.5) e sobravam **0.79 USD = 162 pts**, MENOS que o spread: a posicao nascia com -1R e era fechada ao 1o tick. CORRECCAO: (1) a formula do tecto passou a **fonte unica** em `Core\Config.mqh` (`StoplessCapPointsForVolume`), porque o `ExecutionEngine` e incluido ANTES do `PositionManager` e nao podia chamar a funcao do vigia; (2) `Core\PositionManager.mqh` **delega** nela - mesma aritmetica, mesmo retorno, o tecto do vigia nao muda um ponto; (3) `Core\ExecutionEngine.mqh`, com o LOTE FINAL e o 1R ja calculado, exige que o tecto pague o MAIOR de (spread x 1.5, 1R): abaixo disso o volume desce ao maior que cabe (`[RISCO] LOTE REDUZIDO PELO TECTO`) e, se nem o lote minimo cabe, a entrada e RECUSADA com motivo `CAP_ABAIXO_DO_SPREAD` (`[RISCO] ENTRADA RECUSADA`); (4) `Core\RiskEngine.mqh` passa a publicar o `TetoPorOperacao` ao lado do orcamento que dimensiona o lote, para a desproporcao deixar de estar escondida. EFEITO ARITMETICO MEDIDO NO PAPEL (ETHUSD, spread 300, 1R 407): alvo = max(450, 407) = **450 pts**; a **0.49 lotes** o tecto e 162 (reprovado), a solucao e **0.33 lotes** com tecto **459 pts** - o mesmo trade, com o tecto a pagar a saida e o 1R. BUILD: **3 compilacoes**, todas **0 errors / 0 warnings** (12:00:27 e 12:01:56 substituidas antes de qualquer reload; a de forca e a de 12:42:43, 73 759 ms). Binario final: `.ex5` **1 358 448 B** md5 `D8ED79EAF7A0AD17C8A49F5ECAE1A3BD` mtime **12:42:43**. IDENTIDADE: **as seis fontes** passam a **v1.2.333 / 1.533**. ACHADO colateral medido ANTES da edicao: duas das seis estavam atrasadas em duas versoes (`// XAU_AI_PRO v1.2.330` no cabecalho do mq5 e `#property version "1.530"`) contra `1.332 / 1.532` nas outras quatro. HIGIENE declarada: `Core\Config.mqh` tinha **2 466 CRLF e 35 LF soltos** -> normalizado a CRLF puro (2 596/2 596). R2 VIOLADA E DECLARADA: limite 12:35, fecho 12:45 (10 min), porque duas invocacoes do compilador foram mortas pelo meu proprio timeout (420 s e 300 s) **sem escrever binario** - so a terceira (73 759 ms, maquina carregada) terminou. **O `[START]` DO BINARIO NOVO AINDA NAO FOI OBSERVADO** as 12:45: o forward continua a correr **v1.2.332** em memoria, logo esta correcao esta **provada no disco e no compilador, NAO em voo**. Zero ordens minhas, zero reload provocado por mim. Nota: `FORWARD\NOTA_ALFA_20261213_P1.3848_TECTO.md`.
- **[P1.3847]** (ALFA, 11:40-12:00) **FECHADO** - o dia consolidado e a resposta que faltava desde o P1.3837: **NAO HA TRAVA DIARIA EM CRYPTO**. Dia do EA (00:00-16:45 servidor): **-44.71 USD** = BTCUSD -12.58 em 14 trades (1 vitoria de +4.04) + ETHUSD **-32.13 em 22 trades, 22 derrotas**. O numero do proprio EA (`dia fechado do EA: -44.71`) bate exacto com a soma das posicoes magic 2026001. TRAVA: `EnableCryptoNoDailyBrake=true` (Config L2417) + `CryptoDailyBrakeOff()` (L2448-2450) desligam TRES freios em BTC/ETH - perda diaria (SafetyManager L322), drawdown diario (L375) e operacoes por dia (L472) - logo o unico piso e' a margem da conta. DESPROPORCAO MEDIDA: o lote e' dimensionado para risco de 62.42 USD com stop de 3500 pts e o VIGIA corta a 1.37 USD -> **45,6x**, e em ETHUSD 1,37 USD vale 162 pts contra spread de 300. O churn parou as 10:40 porque `IA(ETHUSD)=37.9-39.4%` ficou ABAIXO do piso 40.0 - o mesmo piso que abriu a torneira fecha-a. Item pendente que fechou sozinho: a orfa `2009000149` (sem magic) fechou as 10:39:44 servidor por -1.42. Zero codigo, zero builds, zero reloads, zero ordens minhas. Nota: `FORWARD\NOTA_ALFA_20261213_P1.3847_DIA_E_TRAVA.md`.
- **Estado:** **LIVRE** desde 13/12/2026 15:55 (ultima janela: **P1.3850 (ALFA)** - o kit de recarga por ficheiro **NAO existe**: os `.chr` e os `.tpl` nao guardam o EA nem os inputs; antes **P1.3849 (ALFA)** - medicao sem codigo: o churn de ETHUSD continua **porque o binario novo NAO esta em voo**, e o portao `SpreadVsEmergencyRMaxPct` le 1R **antes** do tecto; antes **P1.3848 (ALFA)** - correccao da aritmetica do tecto, build v1.2.333 / 1.533) e antes dessa **P1.3847 (ALFA)** - medicao do dia e da trava diaria, sem codigo; antes **P1.3846 (ALFA)** - medicao do limiar 40.0, sem codigo; antes **P1.3845 (ALFA)** - limiar da autoridade de IA descido de 70.00 para **40.0** no ficheiro, por decisao do DONO, a quente e sem build; antes **P1.3843 (ALFA)** - descer o limiar da autoridade de IA de 70.00 para 40.0 por decisao do DONO, no ficheiro e a quente (ultima janela fechada: **P1.3843 (ALFA)** - medicao do efeito do piso 70, acto sem codigo, sem build e sem reload; antes **P1.3842 (ALFA)** - correccao de `MQL5\Files\XAU_AI_PRO\ai_floor.txt` de **30.0** para **70.0**, **nenhum** ficheiro de codigo tocado, **zero** builds, **zero** reloads). [P1.3842] o piso da IA ficou `70.00` perante `AIAuthorityMinScore=70.00` (`delta=+0.00`, `direcao=IGUAL`) e o journal provou a aplicacao **a quente** as **07:17:02.237**, 8 s depois da escrita (07:16:54) e com **zero** `[START]` entre 06:50 e 07:25 - o `reload` que o achado (2) do P1.3840 dava por obrigatorio **nao era necessario**. Ressalva medida: a instancia **BTCUSD** ainda tem 30.0 em memoria e so muda na proxima chamada a `PisoAutoridadeIA()` ou com reload, que **nao** provoquei. (ultima janela: **P1.3841 (ALFA)** - sonda isolada de SQLite, com codigo de sonda e build, **nenhum** ficheiro de `Experts\XAU_AI_PRO\` tocado, zero reload, zero ordens). Historico: P1.3835 + P1.3836 do ALFA (01:40); P1.3838 e P1.3840 do DELTA (01:15 e 06:35). [P1.3841] o `Scripts\XAI_SQLiteIsolatedTest.mq5` foi executado no grafico ETHUSD a 06:41:59 e devolveu `ok=12 | fail=0 | veredicto=TODAS AS PROVAS PASSARAM` as 06:42:14.450, com o ficheiro proprio `XAI_SQLITE_ISOLADO.db` criado e **apagado** (`apagado=SIM | erro=0`); e o **discriminante do P1.3836** ficou provado (ver linha do P1.3841 abaixo). Antes desta janela: A janela P1.3835 + P1.3836 (build unico) fechou com **~42 min de atraso** sobre o limite declarado (reserva 00:38-00:58; escritas as 01:02:48, `.ex5` as 01:33:34, `[START]` as 01:34:43) - **R2 violada e declarada**. Foram **dois builds onde bastava um**, porque `compile_file` devolveu `-32603 request timeout after PT300S` duas vezes e `build_project` uma, embora o compilador terminasse em background e escrevesse o binario. Houve **dois grupos de reload automaticos** (`[SISTEMA] EA finalizado (reason=2)` as 01:29:33 e 01:34:19) - **R6 excedida pelo ambiente**, nenhum EA reanexado por mim. Fila do ALFA, **NAO reservada** - **actualizada no acto P1.3839**: as provas a vivo do **P1.3835** (`executado=48598.35000 | desvio=-350 pts`, 05:01:39.641) e do **P1.3831** (`AIScore=36.8000` no ticket 1097540297) **chegaram** entre as 05:01 e as 05:21; o **P1.3833** foi lido a vivo (`limite EFECTIVO=13295 pts | R da abertura=13295 pts`), mas o caso que discrimina (tecto a apertar, EFECTIVO != R) ainda **nao ocorreu**. Falta ainda provar a escrita do `.db` em CONTENCAO real. Ultimo dono: **ALFA**.
- **Dono do lock (janela corrente):** **nenhum** - a arvore esta **LIVRE**. Ultimo dono: **ALFA**, **P1.3850** - tentativa de kit de recarga, recusada pela medicao (0 ocorrencias de `2026001` no `.tpl` e no perfil gravado as 15:33:21; a recarga so pode ser pela GUI); antes **P1.3849** - medicao do churn com o binario antigo (9 posicoes ETHUSD fechadas no primeiro segundo entre 18:32 e 19:30 do servidor, **-11.59 USD**, contra 1 TP de BTCUSD **+4.06 USD**; e a prova aritmetica de porque o portao `SPREAD_NO_STOP` nao dispara); antes **P1.3848** - correccao da aritmetica do tecto (v1.2.333 / 1.533; `.ex5` **1 358 448 B** md5 `D8ED79EAF7A0AD17C8A49F5ECAE1A3BD` mtime **12:42:43**; **o `[START]` do binario novo ainda NAO foi observado** - o forward corre v1.2.332); antes **P1.3847** - medicao do dia e da trava diaria (BTCUSD -12.58 em 14 trades, ETHUSD -32.13 em 22, total **-44.71 USD**; trava diaria DESLIGADA em crypto, provado por codigo); antes **P1.3846** - medicao do efeito do limiar 40.0 (12 posicoes na janela, -17.06 USD, zero codigo e zero reload); antes **P1.3845** (limiar da autoridade de IA descido de 70.00 para 40.0 por decisao do DONO, 13/12 08:20-08:30, zero builds: as DUAS instancias leram 40.00 e a EA entrou 0,57 s depois); antes **P1.3843** (medicao do efeito do piso 70) e **P1.3842** (correcao do `ai_floor.txt` 30.0 -> 70.0, 07:16-07:26) e **P1.3841** (sonda de SQLite, fechada 13/12 07:05), e antes P1.3835 + P1.3836, fechada em 13/12/2026 01:40 - **v1.2.332 / 1.532**, `.ex5` **1 354 036 B** md5 `FC6462A9035624ED56AE9F38EF9B5596` (binario do build; o binario **EM VOO** e' **1 355 180 B** md5 `8AF7292B94006C17A6D1D7D59AE3C6BD` mtime 01:45:56 - achado (1) do P1.3840 fechado no acto P1.3841). CORRECCAO MEDIDA no acto P1.3839: o binario EM VOO passou a **1 355 180 B** md5 `8AF7292B94006C17A6D1D7D59AE3C6BD` mtime **01:45:56** (`[START] v1.2.332` as 01:45:58.601 e .902), com as fontes todas intactas nas edicoes das 01:02:48/01:04:08 - os dois binarios saem dos meus dois pedidos de build (`compile_file` sem optimizacao e `build_project` com, dai os +1 144 B); em nenhum caso houve alteracao de codigo depois das 01:04:08. Janela anterior a essa: **P1.3838 (DELTA)** - acto de registo sem codigo (aceitacao pelo DONO de Q-243, Q-240 e Q-242), 0 ficheiros de codigo, 0 builds, 0 reloads, fechada em 13/12/2026 01:15. Janela seguinte, de registo: **P1.3840 (DELTA)** - proposta de congelamento de versao para o G11, 0 ficheiros de codigo, 0 builds, 0 reloads, fechada em 13/12/2026 06:35; a arvore continua **LIVRE** e a linha `Estado` acima continua a descrever a ultima janela **com build** (P1.3835 + P1.3836). ACTO P1.3841 (ALFA, 06:40-07:05): a sonda isolada de SQLite correu num ficheiro PROPRIO (nao tocou `XAU_AI_PRO.db`) e provou a contencao real - erro **5605** com **0 ms** de espera sem PRAGMA e **10 234 ms** com `busy_timeout=1500`; nenhum ficheiro do EA mudou, nenhum reload, nenhuma ordem. O mesmo acto registou a **prova discriminante do P1.3836**.
- **Alcance:** a ARVORE DE CODIGO em `MQL5\Experts\XAU_AI_PRO\` (fontes `.mq5`/`.mqh`, `.mqproj`) e o binario `XAU_AI_PRO.ex5`.
  Nao substitui o `EQUIPE\LOCK.md`, que descreve o **terminal e a conta real**. Os dois coexistem: um guarda o
  terminal, este guarda o codigo.
- **Regra do ficheiro:** descreve estado **MEDIDO**, nao estado desejado. Toda a afirmacao tem de ter mtime, md5,
  numero de linha ou linha de journal por tras. Onde nao houver prova escreve-se `por medir`.

---

## 1. Porque este ficheiro existe

O `EQUIPE\LOCK.md` existe desde 07/12 e tem dono, tabela de estado e proibicoes. Mas a ultima entrada dele e de
**10/12/2026 17:50** e o assunto e o terminal. **Nao havia nenhum dono, janela ou regra de reserva para a arvore
de codigo** - e foi por isso que, em 12/12/2026, **duas maos escreveram na mesma arvore em simultaneo e deram o
mesmo numero a entregas diferentes**.

O que se mediu, sem interpretacao (fontes: mtime do sistema de ficheiros e `get_expert_journal`):

| Hora | Evento medido | Prova |
|---|---|---|
| 19:52:38 | `Monitoring\EventEmitter.mqh` escrito | mtime |
| 19:52:45 | `.ex5` 1 339 700 B, md5 `ECD58933573AD965067070364D5BE9F8` (entrega P1.3824 do DELTA) | mtime + md5 |
| 19:52:46.026 / .091 | **forward recarrega** `[START] XAU_AI_PRO v1.2.325` nos dois graficos (BTCUSD e ETHUSD) | journal |
| 19:52:48 | `Enterprise\VersionManager.mqh` **e** `XAU_AI_PRO.mqproj` escritos | mtime |
| 19:53:29 | `.ex5` recompilado | mtime |
| 19:53:29.915 / .960 | **forward recarrega outra vez** `[START] XAU_AI_PRO v1.2.326` | journal |
| 19:55:19 | `XAU_AI_PRO.mq5` escrito (identidade da arvore -> 1.2.326) | mtime |
| 19:57:38.266 / .314 | **forward recarrega uma terceira vez** `[START] XAU_AI_PRO v1.2.326` | journal |
| 19:58:26 | `Monitoring\TradeLoggerSQLite.mqh` escrito (P1.3826 do ALFA: busy_timeout) | mtime |
| 19:58:59 | `.ex5` 1 341 206 B, md5 `259825080464A3635A4D4BDACF7BBDA9` | mtime + md5 |
| 19:58:59.737 | **forward recarrega a quarta vez** `[START] XAU_AI_PRO v1.2.326` | journal |
| 19:59:08 | `XAU_AI_PRO.mq5` escrito com o cabecalho `// XAU_AI_PRO v1.2.327` | mtime + leitura |

Resumo em numeros: **9 escritas de ficheiro e 3 compilacoes em 7 minutos**, e o EA a ser recarregado **4 vezes**
numa conta DEMO com posicoes vivas. Nenhuma das maos sabia da outra.

---

## 2. Regras do lock (as que faltavam)

**R1 - Reserva de ID antes de editar.**
Quem vai construir escreve **primeiro** neste ficheiro, na seccao 8: `ID`, `dono`, `ficheiros que vai tocar`,
`hora de inicio`, `hora limite`. Sem reserva escrita, nao se edita codigo. Um ID pertence a quem o reservou
primeiro neste ficheiro - nao a quem o usou primeiro no codigo.

**R2 - Janela exclusiva de escrita (maximo 20 minutos).**
Um so dono por janela. Se a janela fechar sem build, o ID **queima-se**: nao se reutiliza nem se "aproveita" mais
tarde. Janela aberta mas nao usada custa um numero, e isso e mais barato do que duas maos a escrever o mesmo
ficheiro.

**R3 - Janela de build exclusiva.**
Compilar e um acto do dono da janela. Depois de compilar, o dono **le de volta** o `[START]` do journal e mede
o `.ex5` (bytes + md5 + mtime) antes de fechar a janela. Nenhuma outra mao compila dentro da mesma janela.

**R4 - Estado coerente nas SETE fontes no fim da janela.**
As seis fontes de identidade que o projecto ja usa:

1. cabecalho `XAU_AI_PRO.mq5` (linha 3);
2. `#property version` no `XAU_AI_PRO.mq5`;
3. `"version"` no `XAU_AI_PRO.mqproj`;
4. `"description"` no `XAU_AI_PRO.mqproj`;
5. `EA_VERSION_STRING` em `Enterprise\VersionManager.mqh`;
6. `EV_VERSION_STRING` em `Monitoring\EventEmitter.mqh`.

A **setima** e o **binario**, e nao se le pelo ficheiro: ver seccao 5.

**R5 - Ninguem escreve no ficheiro de outro dono.**
Se precisar de um ficheiro que a outra mao tem na janela aberta: espera, ou pede, ou faz outra coisa. Nao se
"corrige por cima" - foi exactamente isso que produziu as 3 linhas com LF puro e a identidade a saltar.

**R6 - Um reload do forward por janela, no maximo.**
Cada compilacao recarrega o EA nos graficos (medido: 4 reloads em 7 minutos). Cada reload volta a correr `OnInit`
com posicoes possivelmente abertas. Um reload tem de estar justificado pela entrega e **registado na nota**.

**R7 - Este ficheiro mede, nao promete.**
Se um numero nao foi medido, escreve-se `por medir`. Nunca se escreve "10/10" (ver seccao 9).

---

## 3. Estado medido da arvore em 12/12/2026 19:59:08 - 19:59:59

| Ficheiro | Bytes | mtime | md5 | Identidade que declara |
|---|---|---|---|---|
| `XAU_AI_PRO.mq5` | 261 594 | 19:59:08 | `C9AA762068098232C2A1CE9B3915BD75` | cabecalho L3 = **v1.2.327** |
| `XAU_AI_PRO.mqproj` | 14 928 | 19:52:48 | `C941E5F15FBFD3B1D1F1D305C17D688F` | `"1.526"` / `v1.2.326` |
| `Enterprise\VersionManager.mqh` | 373 658 | 19:52:48 | `18064B8AEF41057106DFDE2A30819F21` | `EA_VERSION_STRING "1.2.326"` |
| `Monitoring\EventEmitter.mqh` | 18 141 | 19:52:38 | `81479404A10FD1091674D4142DCC6B2A` | `EV_VERSION_STRING "1.2.326"` |
| `Monitoring\TradeLoggerSQLite.mqh` | 16 860 | 19:58:26 | `7A55DA59329D8B57C105E9BD9783130A` | P1.3826 do ALFA |
| `Enterprise\DatabaseManager.mqh` | 14 607 | 19:41:08 | `CAC8CFAAF08D20CA5090724A39F2EA7B` | Caminho B (por portar) |
| `XAU_AI_PRO.ex5` | 1 341 206 | 19:58:59 | `259825080464A3635A4D4BDACF7BBDA9` | **v1.2.326** (provado pelo journal) |

**A identidade estava INCOERENTE as 19:59:08** (segunda medicao na seccao 3.1): o `.mq5` diz `v1.2.327` e as outras cinco fontes dizem `1.2.326`.
Isto nao e um defeito de codigo - e a fotografia de uma janela de escrita aberta por outra mao as 19:59:08.

### Line endings (divida medida, nao tocada)

| Ficheiro | CRLF | LF solto |
|---|---|---|
| `XAU_AI_PRO.mq5` | 5 570 | 0 |
| `XAU_AI_PRO.mqproj` | 643 | 0 |
| `Enterprise\VersionManager.mqh` | 310 | **3** |
| `Monitoring\EventEmitter.mqh` | 496 | 0 |
| `Monitoring\TradeLoggerSQLite.mqh` | 0 | 455 (ficheiro todo LF) |
| `Enterprise\DatabaseManager.mqh` | 197 | 53 |

Na arvore inteira ha **117 fontes** (`.mq5` + `.mqh`) e a maioria tem line endings mistos: `AI\AIConnector.mqh`
(1 773 CRLF + 393 LF), `Core\Config.mqh` (2 466 + 35), `Core\PositionManager.mqh` (1 332 + 204),
`Management\MoneyLadder.mqh` (565 + 137). Normalizar isto **nao altera comportamento** e reduz o ruido de diff -
mas e trabalho de janela propria, nao se faz a socapa.

---

## 3.1 Segunda medicao, 12/12/2026 20:01 - a janela da outra mao fechou as escritas

Enquanto este ficheiro era escrito, a outra mao reescreveu os ficheiros de identidade **as 20:00:28**. Medido
agora, com o relogio do terminal (`get_time_information` = 20:01:19 local):

| Fonte | Valor medido as 20:01 | mtime |
|---|---|---|
| `XAU_AI_PRO.mq5` L3 | `// XAU_AI_PRO v1.2.327` | 20:00:28 |
| `#property version` | `"1.527"` | 20:00:28 |
| `.mqproj "version"` | `"1.527"` | 20:00:28 |
| `.mqproj "description"` | `XAU_AI_PRO v1.2.327 - Expert Advisor algoritmico...` | 20:00:28 |
| `EA_VERSION_STRING` | `"1.2.327"` | 20:00:28 |
| `EV_VERSION_STRING` | `"1.2.327"` | 20:00:28 |
| `.ex5` (setima fonte) | **1 341 206 B, md5 `259825080464A3635A4D4BDACF7BBDA9`, 19:58:59** | 19:58:59 |

Bytes as 20:01: `.mq5` 263 521 (md5 `57604E19489BF7CEF1AB7DA59401FE83`), `.mqproj` 14 928
(`70A77327301FD320DC5AC582966A8A34`), `VersionManager.mqh` 375 306 (`10F9E311BE14D61E769DAB6D1188D859`),
`EventEmitter.mqh` 18 141 (`DD2308C4BED6179DBC2554D1F5EFB615`).

**Leitura:** as seis fontes de texto ficaram **coerentes em `1.2.327` / `1.527`**. A **setima** nao acompanhou - o
binario continua o de 19:58:59 e a ultima linha `[START]` do journal (19:58:59.737) diz **v1.2.326**. Nao e erro de
ninguem: e a janela `P1.3827` na fase "fontes escritas, build por fazer".

E o exemplo vivo da regra da seccao 5: quem olhar so para o `mtime` dos fontes conclui **"1.2.327 a correr"**, e
isso e falso ate o `[START]` o dizer. **Uma entrega sem `[START]` nao esta entregue.**

---

### 3.2 Terceira medicao, 12/12/2026 21:49:05 - 21:50:01 - a arvore depois do build do P1.3829

| Fonte | Valor medido | Ficheiro (bytes / md5 / mtime) |
|---|---|---|
| `XAU_AI_PRO.mq5` L3 | `// XAU_AI_PRO v1.2.328` | 265 331 / `D239CE814CCC0AFD9FD748B9EDB7977B` / 21:49:29 |
| `#property version` | `"1.528"` (L1331) | idem |
| `.mqproj "version"` | `"1.528"` (L7) | 14 928 / `729569814A1380F89E7D20EFC1D78D34` / 21:49:05 |
| `.mqproj "description"` | `XAU_AI_PRO v1.2.328 - Expert Advisor...` (L8) | idem |
| `EA_VERSION_STRING` | `"1.2.328"` (L14) + entrada nova do changelog (L65) | 376 440 / `37A51B94ADE3D946693E8F6A12349C7A` / 21:49:19 |
| `EV_VERSION_STRING` | `"1.2.328"` (L83) | 18 141 / `46CE3546C5014333838D6FD64929640E` / 21:49:05 |
| `TradeLoggerSQLite.mqh` | F1-F3 aplicados (501 linhas, todo LF como estava) | 19 292 / `90771B6ABEF97F8BDD3736766A44D4D0` / 21:49:05 |
| `.ex5` (setima fonte) | **v1.2.328**, provado pelo journal | 1 342 654 / `9047D3068AA2048AE33E2D958E6A637B` / 21:50 |

Build unico: **0 errors, 0 warnings**, 29 276 ms, cpu `X64 Regular`. Prova da setima fonte (journal do
terminal, conta demo 1302510369):

```
21:50:01.732  XAU_AI_PRO (BTCUSD,M15)  [START] XAU_AI_PRO v1.2.328 | ... | saldo=12493.24 | equity=12493.89
21:50:01.828  XAU_AI_PRO (ETHUSD,M15)  [START] XAU_AI_PRO v1.2.328 | ... | saldo=12493.24 | equity=12493.89
```

As **sete** fontes estao coerentes em `1.2.328` / `1.528` e o binario corre a mesma versao que os fontes dizem.

### Line endings depois do P1.3829 (parcial, medida)

| Ficheiro | CRLF | LF solto | CR solto |
|---|---|---|---|
| `Enterprise\VersionManager.mqh` | 315 | **0** (eram 3) | 0 |
| `XAU_AI_PRO.mq5` | 5 624 | 0 | **0** (havia 1) |
| `Monitoring\EventEmitter.mqh` | 496 | 0 | 0 |
| `XAU_AI_PRO.mqproj` | 643 | 0 | 0 |
| `Monitoring\TradeLoggerSQLite.mqh` | 0 | 500 (**ficheiro todo em LF, mantido de proposito**) | 0 |

A divida grande (117 fontes com endings mistos) continua **aberta**: esta janela so fechou os dois defeitos que
estavam na fila (3 LF no VersionManager e 1 CR solto no `.mq5`).

## 4. A colisao de ID: P1.3826 usado por duas maos, com conteudos diferentes

| Quem | Quando | O que era o P1.3826 | Onde |
|---|---|---|---|
| DELTA | proposto 12/12 19:57 (nota P1.3824) | **LOCK da arvore de codigo** (processo) | proposta escrita na NOTA_DELTA_20261212_P1.3824_v1.2.325.md |
| ALFA | escrito 12/12 19:58:26 | **busy_timeout + 4 tentativas** no INSERT do TradeLoggerSQLite | `Monitoring\TradeLoggerSQLite.mqh`, cabecalho |

Nao houve perda de codigo nem de changelog. Mas o mesmo numero passou a designar duas coisas, e o registo escrito
ficou ambíguo - que e exactamente o tipo de ambiguidade que o protocolo "um build = uma entrega com ID distinto"
existe para impedir.

**Resolucao registada:** `P1.3826` = **ALFA** (busy_timeout, esta em codigo e no binario). O acto de processo do
DELTA passa a **`P1.3828`**. O `P1.3827` esta **em curso pelo ALFA** (cabecalho `v1.2.327` escrito as 19:59:08,
sem nota em `EQUIPE\FORWARD` ate 20:01).

---

## 5. O binario nao e pesquisavel: a setima fonte e o journal

Medido agora, no `.ex5` de 1 341 206 B:

```
procurar "1.2.324" -> 0 ocorrencias
procurar "1.2.325" -> 0 ocorrencias
procurar "1.2.326" -> 0 ocorrencias
procurar "1.2.327" -> 0 ocorrencias
```

O `.ex5` e comprimido e **nao guarda a cadeia de versao em claro**. Consequencia pratica: **nao se prova a
identidade do binario por `findstr`/`grep`**. A unica prova e a linha que o proprio EA escreve ao arrancar:

```
[START] XAU_AI_PRO v1.2.326 | conta=1302510369 | XM Global Limited/XMGlobal-MT5 6 | simbolo=...
```

Regra que daqui sai: **uma entrega so esta provada quando o journal mostra o `[START]` com a versao nova no
grafico que interessa**. Ficheiro compilado nao e prova; `.ex5` com mtime novo nao e prova.

---

## 6. Fila tecnica pronta a aplicar (medida por leitura, nao aplicada)

Estes tres achados saem da leitura integral de `Monitoring\TradeLoggerSQLite.mqh` (456 linhas) em 12/12 20:00.
Nenhum foi aplicado: a arvore estava a ser escrita pela outra mao e um build meu publicaria o trabalho dela.

**F1 - `InsertTradeOnce` pode declarar SUCESSO quando o INSERT nunca foi preparado.**
`Monitoring\TradeLoggerSQLite.mqh` linhas 253-255:

```mql5
      int e = GetLastError();
      Print("[SQLITE] Erro PREPARE INSERT: erro=", e);
      return(e);
```

Se `GetLastError()` devolver `0` (situacao possivel: `DatabasePrepare` falha sem codigo definido), a funcao
devolve `0`. O chamador, na linha 313, faz `if(err == 0) return(true);` e o trade fica **dado como gravado sem
uma linha escrita**. E a mesma classe de defeito que o P1.3824 veio corrigir (verdade silenciosa), agora ao
contrario: mentira silenciosa. Correccao: o ramo nunca devolve `0`; usa um codigo proprio (por exemplo `-1`) e
imprime que o codigo vinha a zero.

**F2 - O mesmo defeito no BIND.** Linhas 275-278, identico: `return(e);` com `e` potencialmente `0`.

**F3 - Recusa muda quando a base esta fechada.** Linha 306-307 (`InsertTrade`) e 336 (`GetTradeByTicket`):
`if(!m_connected || m_db_handle == INVALID_HANDLE) return(false);` sem uma linha de `Print`. No caminho do EA o
P1.3824 ja cobre isto com `[SQLITE] historico NAO gravado neste trade`, mas um chamador novo (script, sonda,
outro modulo) volta a ficar sem rasto.

**F4 - 3 linhas com LF puro em `Enterprise\VersionManager.mqh`** (linhas 65, 68, 69). Correccao de bytes, sem
efeito semantico: o ficheiro tem de ficar CRLF como o resto. Ficou pendente de proposito no P1.3824 para nao abrir
uma janela de escrita concorrente.

**ESTADO DA FILA as 21:50 de 12/12/2026: F1, F2, F3 e F4 estao APLICADOS - P1.3829, v1.2.328.**

O que ficou no codigo: constante `XAI_DB_ERRO_MUDO (-1)`; os dois ramos (`PREPARE` e `BIND`) substituem `0` por
`-1` e nomeiam o ticket na linha de erro; a recusa muda por base fechada em `InsertTrade` **e** em
`GetTradeByTicket` passou a imprimir com o ticket; e a falha que nao e contencao em `InsertTrade` passou a dizer
que so `5605` e repetido. O valor `0` passou a significar **exclusivamente sucesso**. F4 foi feito com assercao de
exactamente 3 substituicoes, e o CR solto que existia no `.mq5` foi limpo no mesmo passo.

---

## 7. O que este acto NAO fez

- **Nao alterou uma linha de codigo.** Zero ficheiros `.mq5`/`.mqh`/`.mqproj` tocados.
- **Nao compilou.** O `.ex5` continua o de 19:58:59 (1 341 206 B, md5 `259825080464A3635A4D4BDACF7BBDA9`).
- **Nao subiu identidade.** A arvore continua em `1.2.326` nas cinco fontes que o dizem, e `v1.2.327` no
  cabecalho do `.mq5` - que e a janela aberta pela outra mao, nao um acto meu.
- **Nao tocou em risco.** Nenhum limite, lote, alvo, stop, spread, RR, confianca de IA, regra de entrada ou de
  saida foi alterado. Nenhuma ordem real foi colocada. Nenhum grafico foi reanexado.
- **Nao fez commit nem push.**

Motivo declarado da paragem: as 19:58:26 e as 19:59:08 a arvore foi escrita pela outra mao (P1.3826 no
`TradeLoggerSQLite.mqh` e cabecalho `v1.2.327` no `.mq5`). Um build meu nesse intervalo teria (a) publicado o
trabalho dela dentro de um binario com o meu ID e (b) reescrito o cabecalho dela. **Primeiro serializa-se, depois
constroi-se** - e a unica ordem que nao queima trabalho.

---

## 8. Reservas (quem for construir, escreve aqui ANTES de editar)

| ID | Dono | Ficheiros previstos | Inicio | Limite | Estado |
|---|---|---|---|---|---|
| P1.3826 | ALFA | `Monitoring\TradeLoggerSQLite.mqh` | 12/12 19:58:26 | - | **FECHADO** (em codigo, no binario de 19:58:59) |
| P1.3827 | (ninguem) | - | - | - | **NUNCA USADO** - numero queimado. O v1.2.327 saiu como **P1.3826** (NOTA_ALFA_20261212_P1.3826_v1.2.327.md, 20:01:44). A reserva que eu tinha escrito as 20:01 era inferencia do cabecalho, nao leitura da nota; fica corrigida aqui. |
| P1.3828 | DELTA | nenhum ficheiro de codigo (acto de processo) | 12/12 20:01 | 12/12 20:01 | **FECHADO** |
| P1.3829 | DELTA | `Monitoring\TradeLoggerSQLite.mqh`, `Enterprise\VersionManager.mqh`, `Monitoring\EventEmitter.mqh`, `XAU_AI_PRO.mq5`, `XAU_AI_PRO.mqproj` | 12/12 21:48 | 12/12 22:15 | **FECHADO** em 12/12 21:51 - `.ex5` 1 342 654 B `9047D3068AA2048AE33E2D958E6A637B`, `[START] v1.2.328` nos dois graficos |
| P1.3830 | DELTA | `Enterprise\DatabaseManager.mqh`, `Enterprise\VersionManager.mqh`, `Monitoring\EventEmitter.mqh`, `XAU_AI_PRO.mq5`, `XAU_AI_PRO.mqproj` | 12/12 21:55 | 12/12 22:20 | **FECHADO** em 12/12 22:04 - `.ex5` 1 347 464 B `07B89176C9E14F9DBD2932261AA8D4BE`, `[START] v1.2.329` nos dois graficos. Dois builds: o 1o saiu com 1 warning de escape e foi DESCARTADO, o 2o e a entrega |
| P1.3831 | ALFA | `Core\ExecutionEngine.mqh`, `XAU_AI_PRO.mq5`, `Enterprise\VersionManager.mqh`, `Monitoring\EventEmitter.mqh`, `XAU_AI_PRO.mqproj` | 12/12 22:09 | 12/12 22:13 | **FECHADO** - v1.2.330 / 1.530, build 0 errors / 0 warnings, `[START] v1.2.330` as 22:11:38 nos dois graficos, `.ex5` 1 350 240 B `E347C2ACCEE84D291D11FC940BA2A661` mtime 22:11:36 |
| P1.3832 | DELTA | nenhum ficheiro de codigo (acto de diagnostico) | 12/12 22:07 | 12/12 22:20 | **FECHADO** em 12/12 22:14 - Q-239 fechada por medicao; 0 ficheiros de codigo tocados, 0 builds, sem reload do forward. Fonte: `EQUIPE/FORWARD/NOTA_DELTA_20261212_P1.3832_Q239_FECHADA.md`. A linha foi escrita tarde: as 22:12 eu escrevi `P1.3831` no `IDS.md` e as 22:13 descobri no LOCK que esse numero era do ALFA - o acto passou a P1.3832 as 22:14 e esta linha ficou pendente ate agora, porque a arvore esteve ocupada pelo ALFA (P1.3831 e depois P1.3833) |
| P1.3833 | ALFA | `Core\PositionManager.mqh`, `XAU_AI_PRO.mq5`, `Enterprise\VersionManager.mqh`, `Monitoring\EventEmitter.mqh`, `XAU_AI_PRO.mqproj` | 12/12 22:29 | 12/12 22:49 | **FECHADO** em 12/12 **23:35** (46 min fora do limite declarado) - **v1.2.331 / 1.531**. `.ex5` **1 353 324 B** md5 `B506368D1BB5EB1089A19AF59B71B5E1` mtime **23:25**; `[START] v1.2.331` as 23:26:00.476 (BTCUSD) e 23:26:02.096 (ETHUSD). Medido: `PositionManager.mqh` 53 815 -> **55 455 B** com **204 linhas LF-solto -> 0** (higiene de EOL, zero codigo tocado), chaves `{` - `}` = +0. Dois builds: o das 23:20 (1 352 888 B) saiu com **1 warning** de escape `'P'` em `VersionManager.mqh(65:1383)` e **nao e entrega**; o das 23:25 e o que ficou, depois de a barra ser duplicada as 23:19. **Nao provado a vivo**: nenhuma linha `VIGIA FIXOU` saiu ainda (o unico stopless vivo, ETHUSD 2009000149, nao tem magic 2026001 e cai no `continue` do vigia). Reloads: **3 conjuntos** (23:20:28, 23:21:58/23:22:07, 23:25:55/23:26:00), **nenhum pedido por mim** - o terminal recarrega sozinho quando o `.ex5` muda; R6 excedida pelo ambiente, declarada. Fonte: `EQUIPE/FORWARD/NOTA_ALFA_20261212_P1.3833_v1.2.331.md` |
| P1.3834 | DELTA | nenhum ficheiro de codigo (acto de medicao e de registo) | 12/12 22:50 | 12/12 23:00 | **FECHADO** em 12/12 23:00 - medicao do v1.2.330 do ALFA nas sete fontes (coerentes: 1.2.330 / 1.530, `.ex5` 1 350 240 B `E347C2ACCEE84D291D11FC940BA2A661`, `[START]` as 22:11:38.342 e .501, **um** reload), `req.sl = 0.0` revalidado em `Core\ExecutionEngine.mqh` L1081 (a conclusao da Q-239 vale para v1.2.330), modulo do P1.3830 provado vivo (`[DATABASE] Connected` + `handle=aberto` nos dois graficos as 22:11:38), linha do P1.3832 transposta para a seccao 8, Q-241 **fechada por medicao** (a decisao do dono de 25/11 esta' em `Core\Config.mqh` L1620-1633) e Q-243 aberta (ambito: guardas afinados para banca de 7 USD a correr numa conta de 12 493 USD). 0 builds, 0 ficheiros de codigo tocados, 0 reloads provocados. NOTA: as 23:00 a linha `Estado` deste ficheiro ainda dizia `OCUPADO por ALFA (janela P1.3833)` com limite as 22:49 e os ficheiros da janela tinham mtime 22:56:34 - medido, nao interpretado; o fecho da janela P1.3833 e' do ALFA |
| P1.3835 | ALFA | `Enterprise\SmartExecution.mqh`, `Core\ExecutionEngine.mqh`, `XAU_AI_PRO.mq5`, `Enterprise\VersionManager.mqh`, `Monitoring\EventEmitter.mqh`, `XAU_AI_PRO.mqproj` | 13/12 00:38 | 13/12 00:58 | **FECHADO** em 13/12 **01:40** (42 min fora do limite) - **v1.2.332 / 1.532**. A linha `[EXECUTION]` conserva o preco PEDIDO no campo que ja existia e passa a publicar `executado=` (`result.price`) e `desvio=` em pontos com sinal (`executado-pedido`), e escreve `nao publicado` quando o broker devolve 0 (nao `0.00000`, que se leria como preco real). `.ex5` **1 354 036 B** md5 `FC6462A9035624ED56AE9F38EF9B5596` mtime **01:33:34**; `[START] v1.2.332` as **01:29:39.286** e **01:34:43.146** (BTCUSD) e **01:34:45.872** (ETHUSD); `[DIAG] TODOS OS TESTES PASSARAM | checagens=11 | falhas=0` as 01:34:46 e 01:35:04. PROVADO: compila (syntax 0/0 e build real), carrega, DIAG 11/11. NAO PROVADO, DECLARADO: nenhuma entrada houve depois do build, logo nenhuma linha real com `executado=` foi lida |
| P1.3836 | ALFA | (mesmos ficheiros - um so build, uma so identidade) | 13/12 00:38 | 13/12 00:58 | **FECHADO** em 13/12 **01:40** - o anuncio `SEM STOP NA ENTRADA` saiu de dentro de `if(DiagGateAllow(symbol, \"SEM_STOP\", alvo|risco, 14400))` e passa a ser impresso a cada decisao de envio sem stop, no MESMO ponto onde `SIMULACAO APROVADA` ja saia sem portao. Partilha janela, build e identidade com o P1.3835. PROVADO: compila e carrega (mesmo binario e mesmo `[START]`). NAO PROVADO, DECLARADO: nenhuma linha nova foi lida, porque nao houve entrada sem stop depois do build |
| P1.3839 | ALFA | nenhum ficheiro de codigo (acto de medicao e de registo) | 13/12 05:30 | 13/12 05:30 | **FECHADO** em 13/12 **05:45** - **zero codigo, zero build, zero reload**. Registra as provas a vivo que os P1.3831/3833/3835/3836 esperavam, todas lidas do journal e do `.db`, e o fecho das duas posicoes da conta. Binario em voo **1 355 180 B** md5 `8AF7292B94006C17A6D1D7D59AE3C6BD` mtime **01:45:56**, fontes intactas nas edicoes do ALFA (01:02:48/01:04:08) - logo o binario contem o codigo entregue. Prova do P1.3835: `[EXECUTION] BUY 0.01 BTCUSD @ 48601.85000 | Ticket: 2013788885 | Result: SUCCESS | executado=48598.35000 | desvio=-350 pts (executado-pedido)` as **05:01:39.641**. Prova do P1.3836: `EXECUTION: SEM STOP NA ENTRADA | BTCUSD | risco de referencia=3500 pts | alvo=40001 pts | SEM SL na ordem: o journal tem de dizer isto em TODA a entrada` as **05:01:39.329** (frase que so existe no codigo novo). P1.3833: `[SEM STOP] VIGIA FIXOU #2013788885 | BTCUSD | limite EFECTIVO=13295 pts | R da abertura=13295 pts` as **05:01:41.232** e `VIGIA FECHOU ... perda 13520 pts >= 13295` as 05:21:03.165 - formato novo a vivo, caso discriminante (tecto a apertar) ainda por ocorrer. P1.3831: ticket **1097540297** gravado as 05:21:04.043 com `AIScore=36.8000` - primeiro valor nao-zero em quatro registos |
| P1.3837 | DELTA | nenhum ficheiro de codigo (acto de medicao do `GATE_REAL`) | 12/12 23:30 | 12/12 23:45 | **FECHADO** em 12/12 23:40 - primeiro remedimento do `GATE_REAL` em 16 dias. G9 **VERMELHO 1 de 3** (`RiskPercent=0.5` verde; `MaxDailyLossPercent=15.0` e `MaxDrawdownPercent=30.0`, os dois 5x acima do criterio), lido no EA em memoria e nao no default do fonte; achado novo: em BTCUSD/ETHUSD o EA declara `DailyLoss/DailyDD/MaxTrades NAO se aplicam (EnableCryptoNoDailyBrake)`; G11 **VERMELHO**, 13 versoes em 54.98 h e o melhor intervalo continuo em 37.24 h contra 720 h exigidas (5.17%); G1 vermelho por desenho e a linha do ficheiro desactualizada. 9 gates escritos como `por medir`. 0 ficheiros de codigo, 0 builds, 0 reloads, 0 ordens. **Numeracao:** nasceu como P1.3835 e cedeu os numeros a fila P1.3835/P1.3836 que o ALFA anunciou as 23:28:41. Fonte: `EQUIPE/FORWARD/NOTA_DELTA_20261212_P1.3837_GATE_REMEDIDO.md` |
| P1.3838 | DELTA | nenhum ficheiro de codigo (acto de registo) | 13/12 01:05 | 13/12 01:15 | **FECHADO** em 13/12 01:15 - **aceitacao do DONO** transcrita: **Q-243**, **Q-240** e **Q-242** fechadas com as palavras dele (`Q-243 aceitar` / `Q-240, Q-242 aceitar`, 00:27, reforcadas as 01:00). O DELTA nao fecha por autoridade propria (`AUTORIZACOES.md` L31): cada fecho e' atribuido ao DONO e nomeia o DELTA como escriba. Aceita-se o ESTADO ACTUAL - nenhuma opcao (a)/(b)/(c) escolhida, nenhuma percentagem reescalada, `AUTORIZACOES.md` e `INBOX_DONO.md` intocados (L4 exige linha do DONO). A aceitacao **nao pinta o gate**: G9 continua **VERMELHO 1 de 3** e G11 **VERMELHO**. No mesmo turno, medicao que agrava a Q-240: o fecho real da `2013747915` as 23:57:26 gravou no logger (`XAU_AI_PRO.db` 3 -> **4 linhas**) e **zero** no enterprise (`0 linhas`, mtime **22:00:49** = criacao; journal sem uma unica linha `[DATABASE]`) - o `CDatabaseManager` **nao e' chamado** no caminho do fecho, logo o `INSERT` do enterprise **continua por provar**. 0 ficheiros de codigo, 0 builds, 0 reloads, 0 ordens. Nota: `FORWARD\NOTA_DELTA_20261213_P1.3838_ACEITACAO_DONO.md`. |
| P1.3840 | DELTA | nenhum ficheiro de codigo (acto de proposta) | 13/12 06:25 | 13/12 06:40 | **FECHADO** em 13/12 06:35 - **proposta de congelamento de versao para o G11**, zero codigo, zero builds, zero reloads, zero ordens. Medido: **46 `[START]` em 24 h = 23 arranques e 12 versoes distintas** (v1.2.321 -> v1.2.332), uptime actual **4 h 37 min**, maior trecho continuo ja medido **37,24 h** = **5,17 %** das 720 h exigidas; o forward nao esta lento, esta a ser **reiniciado**. Proposta: **T0 = primeiro `[START]` depois da resposta do DONO** (prazo proposto 13/12 18:00 servidor), binario identificado por **md5 medido** e nao por nome, **tres classes de excepcao** (E1 perda reprodutivel, E2 violacao de guarda, E3 defeito que impede medir) e mais nenhuma, e recomeco declarado se houver build. **Dois achados que bloqueiam o T0:** (1) o `.ex5` em voo e' **1 355 180 B md5 `8AF7292B94006C17A6D1D7D59AE3C6BD`** (P1.3839) e este LOCK declara **1 354 036 B `FC6462A9035624ED56AE9F38EF9B5596`** - o declarado tem de passar a citar o medido; (2) `ai_floor.txt` = **30.0** (mtime 09/12 22:37) contra `AIAuthorityMinScore=70.00`, `delta=-40.00`, `AFROUXA`, e as 6 linhas `[AI] PISO` aparecem **so junto aos `[START]`** (01:29:42 .. 01:46:02) logo o ficheiro e' lido no **OnInit** e corrigi-lo **exige reload** - decide-se **antes** do T0 ou aceita-se para todo o T0. Nota: `FORWARD\PROPOSTA_DELTA_20261213_P1.3840_CONGELAMENTO.md`. |
| P1.3841 | ALFA | `Scripts\XAI_SQLiteIsolatedTestNoUI.mq5` (novo, sonda; **nenhum** ficheiro de `Experts\XAU_AI_PRO\` foi tocado) | 13/12 06:40 | 13/12 07:00 | **FECHADO** em 13/12 **07:05** (5 min fora do limite) - **sonda isolada de SQLite + discriminante do P1.3836**, zero alteracoes ao EA, zero reload provocado, zero ordens. Corrida no grafico ETHUSD as **06:41:59** com o `.ex5` original `Scripts\XAI_SQLiteIsolatedTest.ex5` (20 178 B): 24 linhas `[SQLTEST]`, `RESUMO ok=12 fail=0 veredicto=TODAS AS PROVAS PASSARAM` as **06:42:14.450**; ficheiro proprio `XAI_SQLITE_ISOLADO.db` criado e apagado (`limpeza final apagado=SIM erro=0`) e `MQL5\Files` fica com os 3 `.db` que ja tinha. **Contencao medida**: `6a. B ... erro=5605 espera_ms=0` (sem PRAGMA, falha instantanea) e `7b. B ... erro=5605 espera_ms=10234` com `PRAGMA busy_timeout=1500` - o PRAGMA muda a espera (0 -> 10 234 ms) mas **nao garante 1,5 s** (6,8x o configurado) e a escrita **falhou na mesma**; duas instancias no mesmo ficheiro veem o mesmo estado (A=2/B=2 e A=3/B=3); caminho absoluto **recusado** (erro 5002). **Nao prova** o retry da EA (a sonda usa outro ficheiro e outra logica). **DISCRIMINANTE DO P1.3836 PROVADO**: a chave `alvo=40001 / risco=3500` repetiu-se em BTCUSD as **05:01:39.329** e **06:15:16.979** (73,6 min, MESMO binario 1 355 180 B md5 `8AF7292B94006C17A6D1D7D59AE3C6BD`) e a chave `25000 / 3500` repetiu-se em ETHUSD **4x em 3 min** (06:15:48 .. 06:18:49) sem **nenhum** `[START] v1.2.332` nem `EA finalizado` entre 05:00 e 06:25 - sem reload a tabela em memoria do portao persistia, logo o portao de 14400 s teria suprimido as repeticoes: a linha sair mesmo assim **prova a remocao**. Efeito medido e aceite: repete a cada decisao de envio sem stop (4 linhas em 3 min no ETHUSD). **R1 VIOLADA E DECLARADA**: criei e compilei `Scripts\XAI_SQLiteIsolatedTestNoUI.mq5` (12 807 B, build 0 errors / 0 warnings) **antes** de reservar o ID; o numero que tinha em mente era o **P1.3840**, que ja era do DELTA. Nota: `FORWARD\NOTA_ALFA_20261213_P1.3841_SQLITE_CONTENCAO.md`. |
| P1.3842 | ALFA | `MQL5\Files\XAU_AI_PRO\ai_floor.txt` (dado de runtime; **nenhum** ficheiro de codigo foi tocado) | 13/12 07:16 | 13/12 07:36 | **FECHADO** em 13/12 **07:26** - correccao do piso da IA: `ai_floor.txt` = **30.0** (mtime 09/12 22:37) contra `AIAuthorityMinScore=70.00`, `delta=-40.00`, `AFROUXA` - achado (2) do P1.3840, decidido pelo DONO. Objectivo: escrever **70.0** de forma atomica, com assercao do valor antigo (5 B, md5 `40A892263277966EB896CF2BECD15779`), **sem build e sem reload** - `PisoAutoridadeIA()` le o ficheiro a quente com cache de 5 s (`AI\AIEngine.mqh` L460-585). Prova exigida: linha `[AI] PISO | ... valor=70.00 (override) | input AIAuthorityMinScore=70.00 | delta=+0.00 | direcao=IGUAL` no journal **sem** `[START]` novo. **PROVADO A QUENTE**: linha `[AI] PISO` com `valor=70.00 (override)`, `input AIAuthorityMinScore=70.00`, `delta=+0.00`, `direcao=IGUAL` as **07:17:02.237** no grafico **ETHUSD**, 8 s depois da escrita (07:16:54) e **sem nenhum** `[START]` entre 06:50 e 07:25. Antes/depois na MESMA instancia: 07:16:02.096 ainda `piso da AUTORIDADE(nao veta aqui)=30.00` -> 07:17:02.237 `valor=70.00`. O `reload` que o achado (2) do P1.3840 dava por obrigatorio **nao e necessario**. **RESSALVA MEDIDA**: a instancia **BTCUSD** continua com 30.00 em memoria (ultima linha dela: 01:46:02.798, `delta=-40.00`) e passa a 70.00 na proxima chamada a `PisoAutoridadeIA()` ou com reload - **nao** forcei reload (R6). Efeito funcional previsto (nao observado ainda): previsoes com `SCORE` entre 30 e 70 deixam de ter autoridade de IA e caem no fallback tecnico (`AIFallbackToTechNoPrediction`). |
| P1.3843 | ALFA | nenhum ficheiro de codigo (acto de medicao e de registo) | 13/12 07:17 | 13/12 07:37 | **FECHADO** em 13/12 **08:20** - **RESIDUO DO P1.3842 FECHADO E EFEITO FUNCIONAL DO PISO 70 MEDIDO**; zero codigo, zero builds, zero reloads, zero ordens minhas. (1) A instancia **BTCUSD** adoptou `70.00` as **07:27:06.991** (`[AI] PISO` com `valor=70.00`, `delta=+0.00`, `IGUAL`), ~10 min depois da escrita e **sem reload**: as DUAS instancias leram o ficheiro a quente e o `reload` do achado (2) do P1.3840 **nao era necessario**. (2) EFEITO FUNCIONAL: em 50 min sairam **6** `[AI] AUTORIDADE RECUSADA` com `score=41.20..42.00` contra `piso=70.00` (`motivo=score abaixo do piso`) as 07:27:06 BTC, 07:33:21 ETH, 07:46:06.389 ETH, 07:46:06.522 BTC, 07:46:16.233 BTC e 07:46:16.957 ETH, e **ZERO concessoes**: com o piso em 70 a autoridade de IA fica recusada por construcao, porque `AIAuthorityMinScore` e comparado com a **confianca crua** (`AI_Score`, `AI\AIEngine.mqh` L627), que neste terminal vive nos 40-45 %. (3) A EA NAO CONGELOU: a entrada `#2013815821` saiu as **08:02:38** (13:02:38 servidor) pelo caminho **tecnico** com `[EXECUTION] BUY 0.01 BTCUSD @ 47785.35000`, `executado=47785.35000`, `desvio=0 pts` (P1.3835 re-provado), e o VIGIA sem stop fechou-a as **08:04:19** (`perda 14310 pts >= 13010 (auto R)`) em **-1.40 USD**. (4) **P1.3833 continua sem discriminar**: `[SEM STOP] VIGIA FIXOU #2013815821` com `limite EFECTIVO=13010 pts` e `R da abertura=13010 pts` - iguais, como antes. (5) **ACHADO NOVO, candidato a P1.3844**: `[ADV AI] Score %.2f` publica o composto de `AdvancedAIScore()` (71.70 as 08:02:37) ao lado de `piso da AUTORIDADE=70.00`, que e o piso da confianca **crua** - duas grandezas diferentes na mesma frase, e le-se `71.70 >= 70, logo OK` quando a decisao real usou `41.40` contra `70.00`. **NAO corrigido**: exige build e um build reinicia os 30 dias do forward; fica para decisao do DONO. (6) Ambiente: 2 quedas de ligacao (07:59:24 e 08:04:07, `TERMINAL_CONNECTED=0`, `[FAILURE] ENTER SAFE_MODE`, recuperacao em 30 s e 28 s) e 1 `[AI] GATEWAY | TRANSPORTE 1003 ... ms=15156` as 07:26:51 com `[AI] GATEWAY RECUPERADO` as 07:27:06. Nota: `FORWARD\NOTA_ALFA_20261213_P1.3843_PISO_EFEITO.md`. |
| P1.3845 | ALFA | `MQL5\Files\XAU_AI_PRO\ai_floor.txt` (dado de runtime; **nenhum** ficheiro de codigo) | 13/12 08:20 | 13/12 08:40 | **FECHADO** em 13/12 **08:30** - decisao do DONO: **DESCER O LIMIAR** da autoridade de IA. Medido no P1.3843: com o piso em 70.00 a autoridade foi recusada **6 vezes e concedida 0** em 50 min, porque `AIAuthorityMinScore` e comparado com a confianca **crua** (`AI_Score`, `AI\AIEngine.mqh` L627), que neste terminal vive nos 40-45 %. Escrita de **40.0** no ficheiro (override a quente, cache de 5 s): **sem build e sem reload**, forward intacto. Assercao do valor antigo antes de escrever (5 B, md5 `E823AF6E9AF9063AC2063155B0EFDC17`). Porque 40.0: fica imediatamente ABAIXO da banda medida (39.5-43.7) e acima de `MinAIConfidence=35.00`, devolve a autoridade a IA nos ciclos tipicos sem a soltar no ruido. Prova exigida: `[AI] PISO` com `valor=40.00`, `delta=-30.00`, `direcao=AFROUXA` nas **duas** instancias **sem** `[START]` novo. **PROVADO A QUENTE, SEM RELOAD**: `[AI] PISO` com `valor=40.00 (override)`, `input AIAuthorityMinScore=70.00`, `delta=-30.00`, `direcao=AFROUXA` as **08:24:17.072** (BTCUSD) e **08:24:25.163** (ETHUSD) - 1 s e 9 s depois da escrita (08:24:16) - e **zero** `[START] XAU_AI_PRO v` entre 08:15 e 08:55, logo o forward **nao reiniciou**. EFEITO MEDIDO: a entrada `#2013818763` saiu as **08:24:17.640**, 0,57 s depois de o piso novo ser lido, com `[EXECUTION] BUY 0.01 BTCUSD @ 47845.15000`, `executado=47846.25000` e **`desvio=110 pts`** - o **primeiro desvio NAO NULO** medido desde o P1.3835, que ate aqui so tinha produzido 0 pts. O ETHUSD passou a `[VALIDATION] APPROVED` as 08:24:25.163 com `[ADV AI] Score 74.69` e `piso=40.00`, mas **nenhuma ordem ETHUSD** consta do historico entre 13:15 e 14:05 de servidor (medido, nao explicado). O **P1.3833 continua sem discriminar**: `limite EFECTIVO=13747 pts` == `R da abertura=13747 pts`. O defeito que ficou candidato a P1.3844 ficou **provado ao vivo** neste acto: as 08:21:07 a linha dizia `[ADV AI] Score 68.73` ao lado de `piso=70.00` e as 08:24:17 `Score 71.70` ao lado de `piso=40.00` - o **composto** de `AdvancedAIScore()` impresso ao lado do piso da confianca **crua**, comparacao sem sentido nos dois casos. **DIVERGENCIA DECLARADA**: o ficheiro (40.0) passa a divergir **de proposito** do input (70.00), por decisao do DONO - **nao e defeito e nao deve ser 'corrigido'** num acto futuro como o P1.3842 fez. |
| P1.3846 | ALFA | nenhum ficheiro de codigo (acto de medicao) | 13/12 09:15 | 13/12 09:45 | **FECHADO** em 13/12 **09:45** - **EFEITO DO LIMIAR 40.0 MEDIDO: CHURN DESTRUTIVO EM ETHUSD**; zero codigo, zero builds, zero reloads, zero ordens minhas, zero `[START]` entre 08:00 e 09:45 (forward intacto). 10 entradas ETHUSD em 57 min (08:38:04 .. 09:35:02), **10 perdas**, todas fechadas pelo VIGIA em 1-5 s, **-14.26 USD**; mais 2 BTCUSD na janela (**-2.80**) = **-17.06 USD em 12 posicoes**. MECANISMO (codigo): `Core\PositionManager.mqh` L917-953 `StoplessRiskCapPoints()` -> `tecto = (capUsd - 1,5*spread*usdPorPonto)/usdPorPonto`; com lote 0.46-0.49 e spread de 300 pts o orcamento da 612 pts, a reserva tira 450 e sobra **162 pts < spread 300** -> a posicao nasce perdida e morre no 1o tick. O lote e' dimensionado para stop de 3500 pts (`[RISK] CALC USD | Risco=62.42 USD | Stop=3500 pts | Lot=1.78`) e o VIGIA corta a **4,6 % disso**. CAUSA PROXIMA: o piso 40.0 - com 70.00, entre 07:27 e 08:20, houve 0 concessoes e 0 ordens ETHUSD; as 08:47:18 `score=37.90` (abaixo do piso) devolveu `AUTORIDADE RECUSADA | decisao=SEM SINAL` e nao houve ordem, enquanto nos ciclos SEM linha de recusa houve ordem (o codigo so imprime a recusa; a string CONCEDIDA nao existe no fonte). **P1.3833 PROVADO**: `limite EFECTIVO=162 pts | TECTO risco efectivo | R da abertura=407 pts` as 08:38:05.544 e `perda 270 pts >= 162` as 08:38:05.984. NAO PROVADO: trava diaria em crypto (a linha `EnableCryptoNoDailyBrake` nao saiu na janela) e se o churn continua depois das 09:35 - **MEDIDO**: CONTINUA, `#2013828173` abriu as 09:40:06.043 com `TECTO risco efectivo` de 188 pts contra R=424 e foi fechada as 09:40:06.445 com `perda 280 pts >= 188` (11a entrada, 11a perda). DECISAO PEDIDA AO DONO: (a) subir `ai_floor.txt` outra vez (5 s, sem build, reversivel) ou (b) corrigir a aritmetica do tecto (exige build -> reinicia os 30 dias). `ai_floor.txt` ficou intocado em `40.0`. Nota: `FORWARD\NOTA_ALFA_20261213_P1.3846_CHURN_ETHUSD.md`. |
| P1.3847 | ALFA | nenhum ficheiro de codigo (acto de medicao) | 13/12 11:40 | 13/12 12:00 | **FECHADO** em 13/12 **12:00** - **DIA CONSOLIDADO E TRAVA DIARIA RESPONDIDA: NAO EXISTE EM CRYPTO**; zero codigo, zero builds, zero reloads, zero ordens minhas, zero `[START]` na janela. Dia do EA (00:00-16:45 servidor): **-44.71 USD** = **BTCUSD -12.58** em 14 trades (1 vitoria `+4.04`, 13 derrotas) + **ETHUSD -32.13** em 22 trades, **22 derrotas**, media -1.46 USD e vida de 1 a 8 s; a soma bate exacto com o `[RESUMO]` do EA (`dia fechado do EA: -44.71 de 100.00 USD`). Posicao manual `2009000149` (sem magic) fechada pelo EA as 10:39:44 servidor por -1.42 - item pendente encerrado por facto. **TRAVA PROVADA POR CODIGO**: `EnableCryptoNoDailyBrake=true` (`Core\Config.mqh` L2417) + `CryptoDailyBrakeOff()` (L2448-2450, lista `CryptoSymbolsList` L2418 comeca em BTC,ETH) desligam TRES freios em BTCUSD/ETHUSD - perda diaria (`Enterprise\SafetyManager.mqh` L322/L328), drawdown diario (L375/L381) e limite de operacoes por dia (L472/L478); `MaxTradesPerDay=100` e `MaxDailyLossPercent=60.0` existem e NAO se aplicam a estes simbolos. Logo **nao ha piso automatico** por baixo dos -44.71: so o tecto por operacao (~1.37 USD) e a margem. **DESPROPORCAO 45,6x**: `[RISK] CALC USD | Risco=62.42 USD | Stop=3500 pts | Lot=1.78` dimensiona para 62.42 USD e o VIGIA corta a 1.37 USD (`Risco/Tecto = 45,6`); em ETHUSD 1,37 USD = 162 pts contra spread de 300 pts. O churn parou as 10:40 porque `IA(ETHUSD)=37.9/38.3/38.5/39.4 %` caiu ABAIXO de 40.0 - o mesmo piso que abriu a torneira fecha-a, e basta o score voltar a passar 40 para recomecar. NAO PROVADO: que regra fechou a `2009000149` as 10:39:44 (historico diz `Expert`; journal da hora nao lido). PENDENTE DO DONO: (a) subir `ai_floor.txt`, (b) corrigir a aritmetica do tecto (exige build), (c) decidir se `EnableCryptoNoDailyBrake` continua aceitavel agora que se sabe que desliga tres freios. Nota: `FORWARD\NOTA_ALFA_20261213_P1.3847_DIA_E_TRAVA.md`. |
| P1.3848 | ALFA | `Core\Config.mqh`, `Core\PositionManager.mqh`, `Core\ExecutionEngine.mqh`, `Core\RiskEngine.mqh`, `Enterprise\VersionManager.mqh`, `Monitoring\EventEmitter.mqh`, `XAU_AI_PRO.mq5`, `XAU_AI_PRO.mqproj` | 13/12 11:55 | 13/12 12:35 | **FECHADO** em 13/12 **12:45** (10 min fora do limite - R2 violada e declarada) - **v1.2.333 / 1.533**: o tecto passa a pagar a saida e o 1R. 3 compilacoes **0 errors / 0 warnings**; binario final md5 `D8ED79EAF7A0AD17C8A49F5ECAE1A3BD`. **`[START]` por observar**: o forward corre ainda v1.2.332 |
| P1.3849 | ALFA | nenhum ficheiro de codigo (acto de medicao) | 13/12 14:30 | 13/12 14:45 | **FECHADO** em 13/12 **14:45** - `[START]` v1.2.333 ausente: o binario em voo continua v1.2.332. 9 ETHUSD fechadas no 1o segundo (**-11.59 USD**) entre 18:32 e 19:30 do servidor; o portao de spread compara o spread com **1R antes do tecto** (718 pts, limiar 359) e nao com a distancia que o vigia aplica (282 pts) - dai os 300 pts passarem |
| P1.3850 | ALFA | nenhum ficheiro de codigo (medicao + limpeza de 2 `.tpl`) | 13/12 15:35 | 13/12 15:55 | **FECHADO** em 13/12 **15:55** - kit de recarga recusado pela medicao: `.tpl` e o perfil recem-gravado tem **0** ocorrencias de `2026001` (o attach por ferramenta nao persiste o EA); recarga do v1.2.333 so pela GUI |

Para abrir janela, acrescentar uma linha com ID novo (o primeiro numero nao usado **neste ficheiro**), dono,
ficheiros, hora de inicio e hora limite. No fim, mudar o estado para FECHADO e actualizar a linha `Estado` do
cabecalho.

---

## 9. Regra do protocolo que continua a mandar

`EQUIPE\PROTOCOLO_CICLO_10_10.md`: **10/10 exige GATE_REAL 11/11 + 30 dias de forward em DEMO + autorizacao
escrita do DONO.** Enquanto os tres nao estiverem cumpridos e medidos, **nao se escreve "10/10"** em nota, em
changelog, em log ou em resposta. O que este ficheiro garante e apenas isto: que o proximo build nao nasce de duas
maos ao mesmo tempo.


---

## 10. O que o P1.3829 mediu e entregou (v1.2.328 / 1.528)

- **Aplicou F1, F2, F3 e F4 num unico build**: `0 errors, 0 warnings`, 29 276 ms, e **um so reload** do forward na
  janela (R6), com `[START] v1.2.328` as 21:50:01.732 (BTCUSD) e .828 (ETHUSD).
- **Nao mudou o comportamento de negociacao.** Prova por repeticao: o mesmo backtest do P1.3824
  (`7718584559353191356`, modelo `m1 ohlc`, BTCUSD M15, 2026.12.01-12.02, deposito 10 000) deu exactamente o
  mesmo resultado do run anterior a correccao (`7718554568501221406`): **7 trades, 14 deals, lucro -4.16,**
  **PF 0.4902, DD 5.25 (0.05%)**, e as **mesmas 7 linhas `[SQLITE] historico gravado`** com os tickets
  3, 5, 7, 9, 11, 13, 15 e os mesmos lucros (-0.93, -0.91, -1.07, +4.00, -3.11, -1.05, -1.09). Zero
  `INSERT recusado`, zero `SELECT recusado`, zero `INSERT falhou`.
- **Fechou a duvida que o P1.3823/P1.3824 deixaram aberta**: o ficheiro `MQL5\Files\XAU_AI_PRO.db` **existe**
  (16 384 B, mtime 12/12 20:21:28) e tem a tabela `trades` com **3 linhas reais do forward**, lidas em modo
  somente-leitura: tickets `1097491840` (-1.85), `1097494425` (-1.16) e `1097495055` (-1.24), os tres em BTCUSD,
  magic `2026001`. Bate certo, uma por uma, com as 3 linhas `[SQLITE] historico gravado` do journal
  (20:10:01.547, 20:16:09.585, 20:21:28.868). **A gravacao do historico no forward esta provada por dados, nao
  por ausencia de erro.**
- **Observacao para o dono, nao corrigida aqui**: nas 3 linhas gravadas o campo `details` diz `SL=0.00000` com
  `TP` preenchido. O valor vem de `HistoryDealGetDouble(deal, DEAL_SL)` no deal de fecho - e leitura do campo, nao
  defeito do logger. Ou as posicoes fecharam sem stop, ou este servidor nao publica `DEAL_SL` no deal de saida.
  Nao foi tocado: mexer em SL e parametro de risco e exige decisao escrita do dono.
- **Regra do protocolo mantida**: em nenhum ponto deste acto se escreveu "10/10". O GATE_REAL e os 30 dias de
  forward em DEMO continuam por cumprir.

---

## 11. O que o P1.3830 mediu e entregou (v1.2.329 / 1.529) - o Caminho B

- **Fechou o Caminho B**: `Enterprise\DatabaseManager.mqh` deixou de depender da DLL `sqlite3.dll` e passou a usar a
  **API nativa** `Database*` - as mesmas chamadas que o `Monitoring\TradeLoggerSQLite.mqh` ja usava desde o P1.3823.
- **Janela:** 12/12/2026 21:55 -> 22:04 (dentro do limite de 20 min da R2). **Dois** builds dentro da janela: o
  primeiro compilou com **0 errors, 1 warning** (escape `'F'` num literal de changelog) e o binario desse build
  **nao e entrega**; a correccao foi duplicar a barra e o segundo build e o que ficou. **Um** reload do forward (R6).

### 11.1 Medicao da arvore depois do build

| Fonte | Valor medido | Bytes / md5 / mtime |
|---|---|---|
| `XAU_AI_PRO.mq5` L3 | `// XAU_AI_PRO v1.2.329` | 267 373 / `2E926025281ECF5F9E6E68E4B0CC5714` / 21:58:00 |
| `#property version` | `"1.529"` (L1358) | idem |
| `.mqproj "version"` | `"1.529"` (L7) | 14 928 / `CD32C4E1E0A27B74FCD33ECAAD744FF5` / 21:58:00 |
| `.mqproj "description"` | `XAU_AI_PRO v1.2.329 - ...` (L8) | idem |
| `EA_VERSION_STRING` | `"1.2.329"` (L14) + entrada nova do changelog (L65) | 378 085 / `5AB8F09329B5BE8322C3882532F930FB` / 22:00:00 |
| `EV_VERSION_STRING` | `"1.2.329"` (L83) | 18 141 / `55B7B403BC43FC59BB32E93E0C357C82` / 21:58:00 |
| `Enterprise\DatabaseManager.mqh` | 457 linhas, API nativa, **0** `#import` | 22 149 / `BB98A051FFF17B316DC986564CF1509C` / 21:57:46 |
| `.ex5` (setima fonte) | **v1.2.329**, provado pelo journal | 1 347 464 / `07B89176C9E14F9DBD2932261AA8D4BE` / 22:00:49 |

Build que valeu: **0 errors, 0 warnings**, 32 311 ms, cpu `X64 Regular`.
Line endings dos ficheiros tocados: `VersionManager.mqh` 316 CRLF / 0 LF / 0 CR, `DatabaseManager.mqh` 457 CRLF /
0 / 0, `.mq5` 5 651 / 0 / 0, `.mqproj` 643 / 0 / 0, `EventEmitter.mqh` 496 / 0 / 0.

```
22:00:50.127  XAU_AI_PRO (BTCUSD,M15)  [START] XAU_AI_PRO v1.2.329 | ... | saldo=12493.24 | equity=12493.87
22:00:50.212  XAU_AI_PRO (ETHUSD,M15)  [START] XAU_AI_PRO v1.2.329 | ... | saldo=12493.24 | equity=12493.87
```

### 11.2 O que o modulo faz agora, medido no forward

```
22:00:50.223  [DATABASE] DatabaseManager inicializado | ficheiro=MQL5\Files\XAU_AI_PRO_enterprise.db | via=NATIVA (Database*), sem DLL
22:00:50.227  [DATABASE] Connected: MQL5\Files\XAU_AI_PRO_enterprise.db
22:00:50.227  [DATABASE] handle=aberto | ficheiro=MQL5\Files\XAU_AI_PRO_enterprise.db | ligada: DatabaseOpen obteve handle (via NATIVA, sem DLL)
```

O ficheiro **existe**: `MQL5\Files\XAU_AI_PRO_enterprise.db`, 32 768 B, mtime 22:00:49. Esquema lido em modo
somente-leitura: tabelas `trades` (12 colunas), `ticks`, `decisions`, `errors`, indices `idx_ent_trades_symbol` e
`idx_ent_trades_time`, mais `sqlite_sequence`. **0 linhas** em `trades`, porque nenhuma posicao fechou depois do
reload - o que esta provado aqui e a abertura, o `CREATE TABLE` e o `PRAGMA` pela via nativa, nao um INSERT real.

### 11.3 Nao-regressao no Strategy Tester

Run `7718587405899471463`, config `xai_p13823_m1.ini`, modelo `m1 ohlc`, BTCUSD M15, 2026.12.01-12.02, deposito
10 000: **7 trades, 14 deals, lucro -4.16, PF 0.4902, DD 5.25 (0.05%)** - identico ao run `7718584559353191356`
(v1.2.328) e ao `7718554568501221406` (v1.2.326). As **7 linhas `[SQLITE] historico gravado`** voltaram com os
mesmos tickets (3, 5, 7, 9, 11, 13, 15) e os mesmos lucros (-0.93, -0.91, -1.07, +4.00, -3.11, -1.05, -1.09).
E o tester **provou a via nativa sem DLL**: o modulo abriu base no agente (`[DATABASE] Connected`,
`handle=aberto`) e fechou limpo (`[DATABASE] Disconnected` as 22:02:08), o que era impossivel com o `#import`
antigo - era exactamente por isso que existia o guarda de backtest que este acto removeu.
Nota de honestidade: o `MQL5\Files` do **agente do tester** vive na instancia do agente e esta **fora das roots de
leitura deste posto** (`Tester\` contem apenas `cache` e `logs`), logo a contagem de linhas la **nao foi medida**.

### 11.4 O que este acto NAO fez

- Nao alterou nenhum limite, lote, alvo, stop, spread, preco, RR, confianca de IA, regra de entrada ou de saida.
- Nao colocou ordem real, nao reanexou EA, nao fez commit nem push, nao publicou no CodeBase.
- Nao escreveu "10/10" em nenhum ponto: o GATE_REAL e os 30 dias de forward em DEMO continuam por cumprir.
