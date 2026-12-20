# GATE_REAL - criterios de passagem para conta real (D-055)

> Regra unica: **nenhum item passa por opiniao**. Cada linha cita a medicao, a data e a ferramenta.
> Enquanto houver um VERMELHO nesta tabela, conta real nao se abre - nao por conservadorismo, mas porque converter um backtest de 9 trades em dinheiro real e a forma mais cara de aprender o que o backtest ja podia ter dito.

- Autor: DELTA, 06/11 14:36
- Ultima revisao: **DELTA, 16/11 22:45 - D-200** (POR ORDEM ESCRITA DO DONO - "**tolerar taxa**": o **G12 deixa de exigir zero e passa a exigir taxa**. Tres consequencias medidas no mesmo acto: (1) **(b) passa a VERDE** na forma `(erros + timeouts_servidor) / pedidos <= 2,0 %` - hoje **0,841 %** (60 de 7 136); (2) **(c) parte-se em dois** - **(c1) por origem** (`0` `Invalid HTTP request` de processo que nao seja o `terminal64`) fica **VERDE**, medido com `GetExtendedTcpTable` (26 de 27 sockets de `pid 5264`, 1 TIME_WAIT, **zero** de `msedge`/`msedgewebview2`), e **(c2) taxa de parse do terminal <= 5,0 %** fica **VERMELHO** em **46,11 %** (6 106 invalidos / 13 242 ligacoes desde as 18:42) - **tolerar taxa nao e' tolerar metade dos pedidos**; (3) **(a) caiu para VERMELHO no mesmo intervalo**, de 12 839,8 ms (21:59) para **15 677,7 ms** (22:37) contra o tecto de **15 000** do cliente. **Resultado: o G12 continua VERMELHO e o gate continua 3 de 12** - a tolerancia mudou a redaccao e um sub-criterio, nao o veredicto) | **DELTA, 16/11 18:10 - D-195** (**G12 criado** - "relogio de IA" - por ordem escrita do DONO; o gate passa de 11 para **12** itens e de "3 de 11" para "**3 de 12**". Motivo medido: o G11 nao ve se a IA entrega previsao, e a 16/11 o `duracao_ms_max` era **32 637 ms** contra o teto de 15 000 do cliente com 653 `Invalid HTTP request` no log do gateway) | **DELTA, 16/11 17:58 - D-194** (remedicao integral pedida pelo DONO - nenhum item muda de cor, continua **3 de 11**; detalhe na seccao 4) | **DELTA, 10/11 04:20 - D-152** (tres coisas medidas: (1) o **Market Watch foi reduzido de 25 para 15** as `04:06:00.926-04:06:02.869` e a **divergencia entre `Symbols`, graficos e Market Watch e' agora ZERO** - `Symbols=15`, 15 graficos com EA um simbolo cada, 15 no Market Watch todos `selected=true` medidos 09:08-09:11 servidor; (2) **o G10 NAO passa a verde** porque a clausula *todos com modelo publicado* nao esta' provada: 15 simbolos, **1** modelo (XAUUSD, P1.3519); (3) residual novo: **19 graficos abertos** = 15 com EA + **4 XAUUSD sem EA** (P1.3524). Renumeracao: este trabalho estava escrito como D-151 e passou a **D-152** porque o ALFA registou D-151 as 04:12 - colisao em **P1.3523**, mesma causa do D-148) | **DELTA, 10/11 04:00 - D-149** (so dois pontos medidos, nada tocado: (1) o **G4 foi reancorado** de 11/11 02:35:37 para **11/11 03:43:48** porque o terminal morreu **sem** `exit with code 0`/`shutdown` entre `03:33:14.196` e `03:43:38.738` e a vaga nova tem 15/15 `[START]` as `03:43:48.326-48.7xx` com o **mesmo** binario `71ED34C6` - e recontagem de uptime, nao falha de gate; (2) **G11 continua 0/30** e intocado, porque a janela so abre a 11/11 00:05 servidor, **15 h 05 min** depois desta medicao, e nenhum MD5 mudou. Abertas: **P1.3521** (o numero D-148 foi usado em simultaneo pelo ALFA e pelo DELTA - o DELTA cedeu e o seu trabalho passou a D-149) e **P2.26** (o `unlock` do `LOCK.md` pode apagar um lock tomado depois dele). A linha seguinte, do CMD, fica como historico do D-147) | **CMD, 10/11 03:45 - D-147** (estado medido gate a gate escrito na **secao 7** deste ficheiro: G4 fecha sozinho as **11/11 02:35:37**; G2 tem ja o mecanismo de auto-arranque do gateway instalado (`AIGateway9011_Watchdog`, tarefa de 15 min, nome sem o prefixo `XAU_AI_PRO_`), falta so a prova do reboot; G10 fecha com **um clique do DONO** (tirar os 10 simbolos a mais do Market Watch); G5 mede **~2,8 trades em 12 meses** contra o piso de 100 (decisao do DONO: desenho ou piso); G11 conta de **11/11 00:05 servidor** a **12/11**, 0/30 hoje; **congelamento da janela** escrito: sem recompilacao, sem deploy, sem reinicio e sem mudanca de inputs ate ao fim dos 30 dias) | **CMD, 10/11 03:15 - D-143** (correcao da severidade do D-141: o `EDF4C81A` matava a **regra tecnica**, nao o EA em producao - medido `sinais=836` as 02:19:27 com o binario mudo em memoria; e a producao opera **so' XAUUSD e por decisao da IA**, porque `AIHasSignalAuthority=true` faz `GetCombinedSignal` devolver o sinal da IA e 0 sem previsao - P1.3519 aberta; o binario declarado continua a ser `71ED34C6`) | **CMD, 10/11 02:40 - D-141** (binario final **`71ED34C6`** = v1.2.191, 977 654 B, 10/11 02:23:07, 0 errors/0 warnings; o `EDF4C81A` anterior era **mudo por construcao** - BUY pedia RSI<45 E RSI>50 - e foi revertido em `Core/SignalCore.mqh`; 15/15 em memoria desde **02:35:37.784-37.915**; universo corrigido de 25 para **15** simbolos no perfil vivo `XAU_AI_PRO_15CHARTS_Q071` (`SymbolsFromMarketWatch=false`; `[PIPELINE] INICIO | Symbols=15` as 02:35:43.057); janela ancorada em **2026-11-11 00:05 servidor**, 0/30) | **CMD, 10/11 01:50 - D-139** (binario final **`F0AC8D28`** = v1.2.191 hotfix de plausibilidade do sinal, 980 700 B, 09/11 20:30:44, 15/15 em memoria desde 20:30:44.892; permissao algoritmica ligada no XAUUSD as 21:09:15; dia do servidor 10/11 **descartado** por ter dois binarios e metade sem permissao; janela ancorada em **2026-11-11 00:05 servidor**, 0/30) | **DELTA, 09/11 15:48 - D-128** (binario final **`021ABF`** = v1.2.191, 976 428 B, 09/11 15:39:53, 15/15 em memoria desde 15:44:30; D-128 substitui a recompilacao D-126) | **DELTA, 09/11 15:05 - D-126** (G11 redeclarado em D-126 para o binario **`B1F8722B`** = v1.2.190 recompilado, 979 372 B, 09/11 15:03:01, 15/15 recarregados 15:03:01-15:03:02; D-123 tinha declarado `A057982F`, 972 428 B, 14:23:55, 15/15 em memoria desde 14:32:29; a janela de 30 dias **nao** reinicia porque **0 de 30** dias foram medidos e o inicio gravado e 2026-11-10 - troca de binario **antes** do primeiro dia nao divide janela, ao contrario do precedente do D-113, que era troca **dentro** dela; fica escrita a regra: qualquer MD5 diferente deste depois de 10/11 00:05 poe os 30 dias a zero) | **CMD, 09/11 10:15 - D-120** (G9 remedido nos 15 graficos, G10 remedido com o universo a 15 e `SymbolsFromMarketWatch=false`, G11 redeclarado para o binario **`DDF03BE3`** com forward re-medido para **10/11**; G2/G3 mantidos) | **DELTA, 08/11 13:06** (G9 fechado pela medicao dos inputs, G10 remedido contra o resultado do ALFA das 13:02-13:03, G5 relancado em janela de 12 meses, G2 especificado para CMD) (G11 redeclarado por CMD em D-113 as 12:00; G4 e G9 corrigidos por DELTA as 12:20) (G8 remedido com amostra e build; G6 com evidencia de backtest; G5 escalado ao DONO; G4 com a origem dos `[START]` das 09:34 explicada)
- Estado global: **3 verdes de 12** (era 11; o **G12 - relogio de IA - foi criado a 16/11 18:10 por ordem escrita do DONO**, D-195, e entra VERMELHO) - **REMEDIDO 16/11/2026 17:58 (D-194) nos 11 itens originais: continua 3 de 11, nenhum item muda de cor.** Nao existe "10/10": o gate tem **12** itens e cada um tem de trazer numero, data e ferramenta (seccao 3). O DONO pediu a aprovacao a 10/10 e foi respondido por medicao, nao por favor (G2 com ressalva de durabilidade; G3 **verde auditado pelo DELTA** em D-083, com tres ressalvas escritas: so tester, amostra troteada e **IA constante em backtest**; **G9 fecha a 08/11 13:05 pela medicao dos inputs**) - **8 vermelhos** e **G5 em medicao**. Remedido 08/11 13:06 com a **v1.2.188**, agora em **12** graficos (a frota de 15 caiu para 12 as 13:02-13:03, quando os 5 graficos sem modelo foram fechados - ver G10); **estado actual (D-141, 10/11 02:40): v1.2.191 `71ED34C6` em 15 de 15 graficos desde 02:35:37.784, 0 erros, universo do EA medido em **15 simbolos** (`[PIPELINE] INICIO | Symbols=15` as 02:35:43.057), `MQL_TRADE_ALLOWED=1` no XAUUSD**; janela dos 30 dias ancorada em **2026-11-11 00:05 servidor**, **0 de 30** dias completos; dia do servidor 10/11 descartado (dois binarios + metade sem permissao) e guardado como evidencia (3 trades do EA, -61,80 USD)
> **ATENCAO - DESACTUALIZADO NA COR.** A ultima remedicao de cores e' de **26/11 21:00** e o EA andou de `v1.2.191` a `v1.2.331` desde entao. A remedicao de **12/12/2026 23:30 (acto P1.3837)** mediu **G9 = VERMELHO (1 de 3)**, **G11 = VERMELHO** e **9 gates `por medir`**; ver a seccao final deste ficheiro e `EQUIPE/FORWARD/NOTA_DELTA_20261212_P1.3837_GATE_REMEDIDO.md`. **As cores da tabela acima nao foram alteradas** - o que esta' escrito nelas e' o que estava medido em 26/11, nao o que esta' medido hoje.
- Substitui a expressao "pronto a 10/10": esse numero nao existe em trading e nao sera escrito neste projecto como se existisse.

## 1. Tabela do gate

| ID | Criterio de passagem (numerico) | Estado medido | Medido em | Como se prova | Fecha |
|---|---|---|---|---|---|
| **G1** | Conta live num broker real, distinta da demo | **VERMELHO** - servidor `MetaQuotes-Demo`, tipo `demo`, login `113568614`, balance = equity 12 636,32, margem 0,00 | 08/11 06:06 | `get_trading_account_info` | DONO |
| **G2** | Servico de IA **a correr** na porta que o EA usa e `/api/ai/predict` responde **200**, com credencial **resolvida** por `AIGatewayTokenEfetivo()` (>= 32 caracteres, via `.env`) | **VERDE (com ressalva)** - 9011 no ar (PID 8992, 1 unico uvicorn); `GET` sem token = **401**, com Bearer do `.env` = **200 / 1122 B**, token errado = **401**; e o EA provou no journal `[AI] GATEWAY RECUPERADO \| falhas=7 \| cego=209s \| resposta=357B`. Reconfirmado 08/11 01:45: `XAUUSD` **200 / 1122 B** `available=true` conf 72,4; `USDSGD` **200 / 357 B** `available=false` por edge. **Ressalva:** processo manual, sem servico - nao sobrevive a reboot | 06/11 15:50 | `delta_probe_9011.ps1` + `get_expert_journal` + `delta_edge_all.ps1` | DONO (Q-022: subir como servico) |
| **G3** | Score discrimina: **< 50 %** das amostras `[SCORE]` com `TOTAL=100.00` e desvio-padrao **> 5** pontos | **VERDE AUDITADO (DELTA, D-083) com tres ressalvas** - v1.2.184 (ex5 964 056 B, 16:23:11, MD5 931459A39634DD7A95ED1EA74D412FC4): **0 de 621** (0.00 %) em `TOTAL=100.00`, media 50.87, **sd 7.46**, min 30.43, max 70.97. Lado A v1.2.183: 466 de 506 (92.09 %), media 98.81, sd 4.05, min 85.00. Ressalvas: (1) **so tester** - em producao o passo 3 e inalcancavel (D-079); (2) **amostra troteada** a 900 s/simbolo (1127 de ~22 458 sinais); (3) **IA constante** - 559 de 621 amostras (`AI=20.00`) sao o fallback capado em 40, 60 vem de um JSON estatico e o tester nao faz WebRequest (176 x erro 4014), logo 65 dos 115 pontos do denominador sao inalcancaveis (D-082). D-081 corrigido por D-082 ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€šÃ‚Â ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¾Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€šÃ‚Â¦ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¦ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â§6. **Nota 08/11 11:40:** a taxa real de emissao em producao e' de **4 linhas em 8 dias** (gate duplo `logOnce && DecisionLogDue(...,900)`), logo o G3 nao se reproduz em forward sem amostragem forcada - ver `RELATORIOS/20261108_AUDITORIA_INSTRUMENTOS_DELTA.md` | 07/11 17:20 | `[SCORE]` em `Tester\logs\*.log` | DELTA mede / ALFA corrige (bloqueado em G2) |
| **G4** | Binario que vai a real provado em memoria: `[VERSION]` do log == binario, `[ATR] SEM LEITURA` = **0** e `HANDLE MORTO` = **0** num job de 24 h | **VERMELHO** - metade "binario em memoria" SATISFEITA: `v1.2.188` a correr nos **15** graficos (15x `[START]` com simbolo, conta e saldo em `MQL5\Logs\20261108.log`), logo a memoria **e** o binario compilado. **Origem dos reinicios das 09:34 esclarecida (DELTA, 08/11 11:40):** nao foi reanexo de agente nenhum - o **terminal** reiniciou (`journal`: `09:34:10.370 MetaTrader 5 x64 build 6308 started for MetaQuotes Ltd.`, servidor MCP `09:34:10.384 started on 127.0.0.1:9001`) e recarregou os 15 EAs sozinho (`09:34:23.485` a `09:34:28.675 expert XAU_AI_PRO (...) loaded successfully`), que imprimiram `[START]` as 09:34:28-29. Contagem exacta de hoje: **61 `[START]`** (15+16+15+15; o ultimo lote, as 11:56:17, e do reanexo D-113) = 15 da v1.2.187 (05:40:14) + **16** da v1.2.188 (1 as 06:01:45 + 15 as 06:01:54) + **15** da v1.2.188 (09:34) - a divisao "15 + 16" estava invertida. Como o binario nao mudou (mesmo MD5), os 30 dias **nao** ficam divididos por dois builds; o que reinicia e' o uptime, e e' isso que adia o job de 24 h. Continua VERMELHO: ALFA remediu 4 h 20 min com `[ATR] SEM LEITURA` 0, `HANDLE MORTO` 0 e `[TREND] LEITURA SUSPEITA` 0 (eram 278 536), mas faltam as 24 h | 08/11 11:40 | `get_terminal_journal` + `[VERSION]` + `contadores_atr_v4.ps1 -Log -Offset` | DONO autoriza reattach / DELTA mede |
| **G5** | **>= 100** trades fechados e **>= 3 meses** de dados no par que vai a real | **EM MEDICAO - janela decidida pelo DONO (Q-026) e a correr.** O criterio nao fechava como estava escrito e foi escalado; o DONO decidiu alargar a janela e **manter** o piso de 100 trades. Job de **12 meses** (2025-11-09 -> 2026-11-09, XAUUSD H1, `m1 ohlc`, `DELTA_186_A.set`, run **`7705831697789824952`**) lancado por DELTA as 13:00 e `started` as 13:06 (progresso 00:02:44 / 02:50:50). O run anterior `7705829861381623325` (12:55) foi **morto pelo reinicio do terminal** as 12:58:32 - nao ha persistencia de job de tester a reinicio (P1.3498). Precedente que justifica a janela: Job de 3 meses (08/08/2026 -> 08/11/2026, XAUUSD H1, `m1 ohlc`, `DELTA_186_A.set`, run `7705790507266947777`, ALFA 08/11): **37 trades em 3 meses**. A 12,3 trades/mes, **>= 100 trades exige ~8,1 meses** de dados. Os dois requisitos do G5 (100 trades **e** 3 meses) sao incompativeis entre si na mesma janela: ou se alarga a janela para ~8 meses, ou se baixa o piso de 100. **Nao reescrevo o numero** - decisao do DONO (Q-026). Melhor conjunto A/B anterior: 9 trades | 08/11 11:00 | `tester_get_report` run `7705790507266947777` | DONO decide a janela / ALFA corre |
| **G6** | MaxDD **<= 8 %** no backtest **e** no forward | **VERMELHO - passa no backtest, falta o forward.** Evidencia de backtest (ALFA, 08/11, run `7705790507266947777`): MaxDD **1,77 % balance / 1,79 % equity** contra limite de 8 % - folga de 4,5x. O 61,50 % de 06/11 era de outro lado do A/B e continua a ser o pior numero ja medido. O criterio exige **backtest E forward**; o forward tem **0 de 30 dias**, logo nao ha como fechar. Fica registado como evidencia, nao como verde | 08/11 11:00 | `tester_get_report` run `7705790507266947777` + `get_trading_history_positions` | ALFA mede backtest / DELTA mede forward |
| **G7** | Profit factor **>= 1.20** com **>= 100** trades | **VERMELHO** - **0.6643** no A/B; run de 08/11 deu **PF 0,6603** em 37 trades; `PF 0.6206` em remedicao (Q-011). Os tres concordam: o sistema perde dinheiro por unidade de risco | 08/11 11:00 | `tester_get_report` | ALFA |
| **G8** | **>= 30 %** dos trades em short numa amostra >= 100 | **VERMELHO - mas a frase "0 shorts" era FALSA e foi corrigida (DELTA, 08/11 11:40).** Medicao 1 - sinais: `[SIGNAL]` em `MQL5\Logs\20261102..20261106.log`, builds v1.2.91..v1.2.181, **1656** linhas, das quais **298 direccionais**: **102 BUY (34,2 %) / 196 SELL (65,8 %)**; 1162 NEUTRO (70,2 % do total). Medicao 2 - trades: `get_trading_history_positions` 01/10-08/11, filtro `magic_number=2026001` e `open_reason=Expert` (exclui as 21 posicoes `Client` manuais): **44 trades do EA, 30 sells (68,2 %) / 14 buys (31,8 %)**, de 22/10 a 05/11. O que `SignalCore.mqh:372-375` exige (`fast[1]<slow[1]`, EMA50<EMA200) e' a **condicao** do short, nao uma proibicao - e ela ocorre em 2 de cada 3 sinais direccionais. Job do ALFA em 3 meses: 36 shorts / 1 long (97,3 %), coerente com o sentido mas divergente na proporcao (o `DELTA_186_A.set` nao replica a corrida A - P1.3485). **Motivo real do VERMELHO:** a amostra de **trades** e' 44 (< 100) e a **v1.2.188**, o binario que vai ao forward, tem **0 trades** (mercado fechado desde 06/11 23:59:59). O criterio mede trades do build que vai a real; nao ha nenhum | 08/11 11:40 | `[SIGNAL]` no log + `get_trading_history_positions` | DELTA mede / ALFA |
| **G9** | Limites de risco de conta real declarados por escrito: `MaxDailyLossPercent <= 3`, `MaxDrawdownPercent <= 6`, `RiskPercent <= 0.5` | **VERDE (DELTA, 08/11 13:05; remedido por CMD em D-120, 09/11 10:00) - em uso: `RiskPercent=0.5` / `MaxDailyLossPercent=3.0` / `MaxDrawdownPercent=6.0` em 15 de 15 graficos com EA.** Medido um a um em `list_open_charts` as 13:05 e reconfirmado nos 15 `.chr` do perfil `XAU_AI_PRO_15CHARTS_Q071` as 10:00 de 09/11 (15/15 com os tres valores; `MaxDailyLossUsd=60.0`). Os tres valores declarados em D-116 passaram de "escritos" a "em uso"; o `.ex5` **nao** mudou (inputs, nao source). Ressalvas escritas (P1.3495): `MaxTotalRiskPercent=10.0`, `MaxTotalRiskOpenUsd=60.0`, `MaxRiskPerTradePercentCap=3.0`, `MaxTradesPerDay=100` e `MaxOpenPositions=50` continuam valores de treino - nao violam os tres campos nomeados pelo criterio, mas sao o proximo aperto antes de conta real. Historico ate 13:02: **10.0 / 50.0 / 1.0** (CORRIGIDO por DELTA 08/11 12:20: o valor 15.0 vinha do `Profiles\Tester\XAU_AI_PRO.set`, que e ficheiro do TESTER; os 15 graficos a correr tem `MaxDrawdownPercent=50.0` em `list_open_charts`, logo o intervalo e 8,3x o limite de 6 e nao 2,5x. Valores de treino de demo) (valores de treino de demo) | 06/11 14:23 | `list_open_charts` | DONO (Q-017) |
| **G10** | Universo coerente: **1** simbolo por grafico, todos com modelo publicado, zero divergencia entre `Symbols`, graficos e Market Watch | **VERMELHO com 1 lacuna (DELTA, 08/11 13:06)** - o universo do EA foi corrigido a 13:02-13:03 e verificado por medicao: `Symbols` = **11 canonicos** (`XAUUSD,EURUSD,GBPUSD,USDJPY,AUDUSD,USDCAD,NZDUSD,USDCHF,USDBRL,USDSEK,USDCNH`) e `SymbolsFromMarketWatch=false` em **12 de 12** graficos; os 5 sem modelo (`USDCLP`,`USDCOP`,`USDCZK`,`USDRUB`,`USDSGD`) foram fechados; `EURUSD` passou a ter grafico **com** EA (`#95180392818145`). **Achado estrutural (P1.3497):** com `SymbolsFromMarketWatch=true` o `Core\SymbolManager.mqh:319-341` construia `ActiveSymbols = Symbols + Market Watch + simbolo do grafico` e o EA herdava `AMD`,`MSFT`,`INTC`,`NVDA`,`GOLD`,`COP`,`USD`,`JPY`,`CNH` do Market Watch - **arranjar os graficos sozinho nao fechava o G10**; foi o `false` que separou o universo do EA do Market Watch. **Lacunas que restam:** (1) **12 graficos para 11 simbolos** - `EURUSD` tem dois graficos e o segundo, `#95180320674740`, esta **sem EA nem indicadores** (perfil `chart11.chr` = 7 450 B contra 19 046-19 084 B dos outros; P1.3496); (2) Market Watch com **25** simbolos - ja nao polui o EA, mas o texto do criterio fala de "zero divergencia ... e Market Watch". `USDBRL` em **M5** por decisao do ALFA (13:03:20 e 13:03:37, perfil `ALFA_V_USDBRL`), nao revertida por DELTA. **D-120 (CMD, 09/11 10:00):** remedido - `Symbols=15`, `SymbolsFromMarketWatch=false` em **15 de 15** `.chr`, EA com `ativos=15` e `adicionadosDoMarketWatch=0` (`[SYMS] UNIVERSO ... 09:58:12`); o Market Watch continua com **25** simbolos (residual, ja nao polui o EA). G10 mantem-se **VERMELHO** pela divergencia residual com o Market Watch | 09/11 10:00 | `list_open_charts` + `Data\` | DONO (Q-013) |
| **G11** | Forward **30 dias** em demo com o binario final: PF **>= 1.2**, DD **<= 8 %**, **>= 30** trades, **0** violacoes de risco | **VERMELHO** - **0** dias completos, inicio **2026-11-11 00:05 hora do servidor** em D-139 (o dia do servidor 10/11 foi descartado: correu `021ABF` ate' 20:30:44 locais e `F0AC8D28` depois, e a permissao algoritmica so' foi ligada as 21:09:15 locais; fica como evidencia com 3 trades do EA, -61,80 USD); **0** posicoes; binario final declarado **v1.2.191 MD5 `71ED34C690C9593D209A69E95F0EFFB6`** (977 654 B, 10/11 02:23:07, 0 errors/0 warnings, 35 584 ms; o `EDF4C81A` de 01:53 foi **descartado por ser mudo por construcao** - P1.3517; deploy 15/15 `[START]` entre **02:35:37.784** e **02:35:37.915**; universo medido em 15 simbolos as 02:35:43.057; D-141) **regra escrita (D-141):** qualquer MD5 diferente de `71ED34C6` a partir de **11/11 00:05 hora do servidor** **poe os 30 dias a zero**; a janela conta dias do servidor. **O QUE O FORWARD MEDE (D-143, 03:15) - declarado antes de a janela abrir:** o master conta e **executa** sinais com `GetCombinedSignal` (`Core/MarketScanner.mqh:685`), e com **`AIHasSignalAuthority=true`** (medido no perfil vivo) essa funcao devolve **o sinal da IA** e **0 quando a IA cala** - o sinal tecnico nao e' consultado. Em producao **so' o XAUUSD tem modelo publicado** (os outros 14 respondem `disponivel=false`), portanto **o forward mede um simbolo e um modelo**, e o "universo de 15" e' nominal no caminho que abre ordens (os 3 trades do dia 10/11 foram todos XAUUSD). Os `.set` de tester correm com `AIHasSignalAuthority=false`, ou seja **o backtest mede o caminho tecnico e o forward mede o caminho da IA** (P1.3519 aberta). **Correcao de severidade:** o `EDF4C81A` matava a **regra tecnica**, nao o EA em producao (medido `sinais=836` as 02:19:27 com o binario mudo em memoria); o `trades=0` dos runs do ALFA mede falta de IA no tester (P1.3515), **Configuracao que o forward vai herdar (medida no perfil vivo `XAU_AI_PRO_15CHARTS_Q071`, 10/11 02:50):** `SymbolsFromMarketWatch=false` (15 simbolos), `AvoidHoursGMT=9,11,14,18,20,22` com `EnableAvoidHoursGMT=true` (6 de 24 horas GMT fora), `EnableSessionFilter=true`, `EnableStaleDataGuard=true` com `MaxSymbolTickAgeSec=900`, `MinMarketScoreNoAI=45.0`, `MaxDailyLossUsd=600.0`, `RiskPercent=0.5`. O filtro de horas e' **desenho, nao defeito** (ALFA, D-142: `DECISION BLOCKED | VALIDATION | AVOID HOUR`), mas retira 25 por cento do dia a janela de entrada - o limiar de **>= 30 trades** do G11 tem de ser lido com esse filtro dentro. **Desvio declarado do run de controlo do G5 (ALFA, D-142):** `EnableStaleDataGuard=false`, unico desvio face a producao; o resultado so e' assinavel como `71ED34C6` **com esse desvio escrito**. **deploy executado em D-128**: 15/15 `[START] v1.2.191` entre 15:44:29 e 15:44:30 via chart_save_template+chart_apply_template, `.chr` regravados as 15:44:57 com 600/3,0/6,0 em 15/15 e periodos preservados 14x H1 + chart13 M5) **redeclarado em D-126 sem reiniciar a janela** (D-126 = recompilacao por MaxDailyLossUsd 60->600, 0 errors/0 warnings; substitui `A057982F`, 972 428 B, 14:23:55, que D-123 tinha declarado) - o dia 09/11 ja estava descartado por D-120, a janela gravada comeca em **2026-11-10 00:05** e **0 de 30** dias foram medidos, logo as trocas DDF03BE3 -> A057982F -> B1F8722B aconteceram antes do primeiro dia da janela, nao dentro dela; o que divide os 30 dias (precedente D-113) e' troca de binario **dentro** da janela. **Regra escrita (D-139):** qualquer MD5 diferente de `F0AC8D28` a partir de **11/11 00:05 hora do servidor** **poe os 30 dias a zero**; a janela conta dias do servidor. **D-141 substitui o binario declarado e a regra do D-139; o resto desta linha fica como historico.** Nota de honestidade: o P1.3507 que motivou o v1.2.190 e' **ATIVO, nao inerte**: `list_open_charts` medido em D-126 mostra `EnableStoplessEntry=true` em 15/15 (o registo anterior dizia `false`; corrigido, logo o P1.3507 governa a entrada), portanto o binario declarado e' o que corre, mas nao muda o comportamento observavel da entrada. **Redeclaracao D-113 (CMD, 08/11 12:00, decisao A+B do DONO):** o binario anterior `943DB7CB6955299C6A470141B942BC54` (970 168 B) so' existia na memoria do terminal - varredura de 271 `.ex5` sem copia em disco nem backup; um reinicio carregaria outro ficheiro. **Mesma arvore de fonte** (git limpo, 0 fontes tocadas desde 05:58:48; `metaeditor.log`: 0 errors, 32823 ms, modo `compile_file` vs `build_project`, 224 B de diferenca) - a diferenca e' modo de build, nao divergencia de codigo. Backup: `Files\Backup\ex5\XAU_AI_PRO_1.2.188_5C99AF0C.ex5`; inventario em `Files\Backup\ex5\INVENTARIO_20261108.txt`. A memoria (943DB7CB, carregada 09:34:28) e' o mesmo codigo; o reanexo D-113 faz memoria == disco == declarado (`5C99AF0C`). Nenhum outro MD5 entra na janela | 08/11 12:00 | `get_trading_history_positions` | DONO autorizou / DELTA mede |
| **G12** | **Relogio de IA**: numa janela **continua de 24 h** - (a) `duracao_ms_max` **<** `AIRequestTimeoutMs` (`Config.mqh:65` = **15 000** ms); (b) **(TAXA, D-200)** `(erros + timeouts_servidor) / pedidos` **<= 2,0 %** - a falha conta-se por fraccao, nao por existencia, porque a 30,3 pedidos/min a janela de 30 dias entrega ~1,31 milhoes de pedidos e "zero" nao e' alcancavel por aritmetica; (c) **(ORIGEM + TAXA, D-200)** (c1) **0** `Invalid HTTP request` atribuivel a processo que **nao** seja o `terminal64`, apurado por PID dono do socket, nunca pela assinatura da linha; **e** (c2) taxa de parse do terminal `invalidos / (invalidos + pedidos)` **<= 5,0 %** - a origem separa quem fala; a taxa mede quanto se perde; (d) `cache_hits` + `partilhados` **> 0** (prova de que a cache faz trabalho, nao so existe) | **VERMELHO (remedido 16/11 22:37, `desde_s`=14 139) - 3 de 5 sub-criterios verdes, o item nao fecha** - **(a) VERMELHO:** `duracao_ms_max` **15 677,7 ms** contra o tecto de **15 000** do cliente (104,5 %), agravado de 12 839,8 ms medidos as 21:59 - **um pedido real levou mais tempo do que o EA espera**, e `calc_ms_max` foi 11 647,6, logo o tecto de 12 s do servidor (`XAU_PREDICT_TIMEOUT_S`) **nao limita a duracao que o cliente ve**. **(b) VERDE (novo, D-200):** (0 erros + 60 timeouts) / 7 136 pedidos = **0,841 %** contra 2,0 %; mas os 60 timeouts subiram de **22 para 60 em 38 minutos** (~1/min) com `duracao_ms_media` de 531,3 para 644,8 ms - o (b) passa **enquanto o sistema piora**, e isso fica escrito. **(c1) VERDE:** 26 de 27 sockets a falar com a 9027 em 50 s de sonda pertencem ao `pid 5264` (`terminal64`), 1 e' TIME_WAIT, **zero** de `msedge`/`msedgewebview2`; a hipotese "cliente Chromium externo" (ALFA) esta **falsificada por medicao**. **(c2) VERMELHO:** **6 106** `Invalid HTTP request` com timestamp desde as 18:42 contra **7 136** pedidos parseados = **46,11 %** das ligacoes do terminal nunca chegam a ser HTTP valido, contra o ceu de 5,0 %. **(d) VERDE:** `cache_hits` 413 + `partilhados` 11 = **424**. **Porque este item existe**: o G11 mede PF/DD/trades/risco e **nao** mede se a IA entrega previsao - um EA cego em 30 de 30 dias passaria o G11 com distincao. **Porque este item existe**: o G11 mede PF/DD/trades/risco e **nao** mede se a IA entrega previsao - um EA cego em 30 de 30 dias passaria o G11 com distincao | 16/11 18:08 | `/api/metrics` (instrumento **sem** portao de log) + contagem de `Invalid HTTP request` em `Files\XAU_AI_PRO\gateway_autostart.log` | 24 h de medicao continua |

## 2. Ordem de desbloqueio (nao e livre)

1. **G1 + G2** primeiro. Sem conta real e sem token, todos os outros itens ou sao inmediveis ou medem um robÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€šÃ‚Â ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¾Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¾ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¦ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â´ que nao decide nada.
2. **G4** a seguir: provar o binario em memoria. Medir comportamento de um binario que nao e o que esta a correr e trabalho perdido.
3. **G3** depois de G2: e a primeira medicao que o token torna possivel.
4. **G5 / G6 / G7 / G8** em bloco: sao o mesmo job do ALFA/CMD, lidos por quatro criterios.
5. **G11** so com o binario final e o `.set` final.
6. **G9 / G10** fecham por ultimo, imediatamente antes de abrir conta real.

## 3. O que este gate NAO e

- Nao e promessa de lucro. Um gate todo verde continua a nao garantir resultado futuro.
- Nao e "10/10". E 11 condicoes verificaveis com numero, data e ferramenta.
- Nao e substituivel por autorizacao verbal. "Acesso completo" da acesso a ficheiros; nao substitui o numero que falta em cada linha.

## 4. Registo de passagem

Preencher apenas com medicao. Uma linha por item que passa a verde.

| Data | ID | Valor medido | Evidencia (ficheiro:linha / ferramenta) | Quem mediu |
|---|---|---|---|---|
| 06/11 15:50 | **G2** | 9011 no ar (PID 1464); `GET` com Bearer do `.env` = **200 / 1122 B**; sem token = 401; token errado = 401; EA: `[AI] GATEWAY RECUPERADO \| cego=209s` as 15:44:37 | `delta_probe_9011.ps1`, `get_expert_journal`, `delta_edge_all.ps1` | DELTA |
| 08/11 06:20 | **G1/G2/G4/G10/G11** | remedicao de rotina, **nenhum muda de cor**: conta ainda `demo` 12 636,32 flat; gateway vivo PID 8992 (XAUUSD 200/1122 B, USDSGD 200/357 B por edge); **v1.2.188** 15/15 as 06:01:54; **15** graficos vs 11 em `Symbols`; forward **0** dias com tarefa para 09/11 00:05 | `get_trading_account_info`, `MQL5\Logs\20261108.log`, sonda do gateway | DELTA |
| 08/11 11:40 | **G8** | **correcao de facto, nao muda de cor**: "0 shorts" e' falso. Sinais: 196 SELL / 102 BUY em 298 direccionais (65,8 % short) em 1656 `[SIGNAL]` de 02-06/11. Trades do EA: **30 sells / 14 buys = 44** (68,2 % short) entre 22/10 e 05/11. Continua VERMELHO porque trades = 44 < 100 e a v1.2.188 tem 0 trades | `MQL5\Logs\20261102..20261106.log` (`[SIGNAL]`), `get_trading_history_positions` (magic 2026001, `open_reason=Expert`), `Core\SignalCore.mqh:372-375` | DELTA |
| 08/11 11:40 | **G4** | **origem dos `[START]` explicada**: 09:34:10.370 o **terminal** reiniciou (`MetaTrader 5 x64 build 6308 started`), MCP `9001` as 09:34:10.384, 15 EAs recarregados pelo terminal 09:34:23-28. Total do dia: **46** `[START]` = 15 (v1.2.187) + 16 + 15 (v1.2.188). Mesmo MD5, logo nao divide os 30 dias; adia o job de 24 h | `get_terminal_journal` 09:30-09:40, `MQL5\Logs\20261108.log` | DELTA |
| 08/11 11:40 | **G6 / G5** | **G6**: backtest com MaxDD **1,77 % balance / 1,79 % equity** (limite 8 %) - passa no backtest, falta o forward (0/30). **G5**: 37 trades em 3 meses implicam **~8,1 meses** para 100 trades; os dois requisitos sao incompativeis - **escalado ao DONO**, numero nao reescrito | run `7705790507266947777` (ALFA), `tester_get_report` | ALFA mede / DELTA regista |
| 08/11 13:05 | **G9** | **muda de cor: VERMELHO -> VERDE.** `RiskPercent=0.5`, `MaxDailyLossPercent=3.0`, `MaxDrawdownPercent=6.0` medidos em **12 de 12** graficos com EA, depois de o ALFA reaplicar o template das 13:02-13:03. Ressalvas: `MaxTotalRiskPercent=10.0` / `MaxRiskPerTradePercentCap=3.0` / `MaxTradesPerDay=100` / `MaxOpenPositions=50` continuam de treino (P1.3495) | `list_open_charts` (12 graficos) | DELTA |
| 08/11 13:06 | **G10** | **nao muda de cor, muda de facto.** `Symbols` = 11 canonicos e `SymbolsFromMarketWatch=false` em 12/12; 5 graficos sem modelo fechados; `EURUSD` com EA. Restam 2 lacunas: 2.o grafico EURUSD `#95180320674740` **sem EA** (12 graficos / 11 simbolos, P1.3496) e Market Watch com 25 simbolos. Achado: `SymbolsFromMarketWatch=true` herdava 9 simbolos nao-modelo do Market Watch (P1.3497) | `list_open_charts`, `Profiles\Charts\XAU_AI_PRO_11CHARTS_Q072_ALFA\chart11.chr` (7 450 B) | DELTA |
| 08/11 13:06 | **G5** | **muda de estado: escalado -> EM MEDICAO.** Janela de 12 meses a correr no run `7705831697789824952`; piso de 100 trades mantido; run anterior perdido no reinicio do terminal as 12:58:32 | `tester_get_status`, `Profiles\Tester\DELTA_G5_12M.ini` | DELTA |
| 09/11 14:41 | **G11** | **nao muda de cor (continua VERMELHO), muda o binario declarado**: `v1.2.190` MD5 **`A057982F5AEEA6E13A821AD413274BD4`** (972 428 B, 14:23:55) foi o binario do forward ate D-126 o substituir por `B1F8722B` (979 372 B, 15:03:01), reanexado **15/15** entre 14:32:08 e 14:32:29 (15x `[START] XAU_AI_PRO v1.2.190` com simbolo, conta 113568614 e saldo/equity 12 655,63; `[STOP]` posterior a 14:32:29 = **0**; periodos preservados: USDBRL M5, restantes 14 H1). Janela **mantida** em 2026-11-10 00:05 com **0 de 30** dias medidos porque a troca ocorreu antes do primeiro dia. Fonte alinhada: `1.390` / `1.2.190` / `1.2.190` / `.mqproj 1.390` | `get_expert_journal` 14:32:00-14:40:00 (filtro `[START]`), MD5 do `.ex5` em disco, BRIEFING_ATUAL | ALFA |
| 16/11 17:58 | **G1 G2 G4 G5 G6 G7 G8 G9 G10 G11** | **REMEDICAO - nenhum muda de cor: 3 de 11.** **G1 VERMELHO**: conta `type=demo`, `MetaQuotes-Demo`, login 113568614, 13 038,61, margem 13,55, `read_only=false`, `hedging`. **G2 VERDE**: `/api/ai/predict` 200 com token do `.env` (64 car.) e 401 sem token, medido 17:49:45; ressalva Q-022 mantida - o arranque e a **tarefa agendada** `\AIGateway9027_Watchdog` (3 gatilhos), nao um servico do Windows, logo a prova de reboot continua em falta. **G4 VERMELHO**: `[ATR] SEM LEITURA`=**0**, `HANDLE MORTO`=**0**, **24/24** `[START]` em `v1.2.214` = binario declarado em disco, mas a janela medida e 09:24:49-17:55 (**8,5 h, nao 24 h**). **G5 VERMELHO**: 4 trades (eventos) na janela. **G6 VERMELHO**: DD do forward 0,04 % em **1 dia de 30**; o criterio pede o forward. **G7 VERMELHO**: PF nao se calcula com 4 trades; historico 0,66 contra piso 1,20. **G8 VERMELHO**: 16 sinais direccionais hoje (de 198 linhas `[SIGNAL]`, 182 NEUTRO) dos quais **6 SELL = 37,5 %** - a direccao passa os 30 %, o **piso de 100** nao. **G9 VERDE**: `RiskPercent=0.5`, `MaxDailyLossPercent=3.0`, `MaxDrawdownPercent=6.0`. **G10 VERMELHO**: `Symbols` compilado com **14** nomes, a exclusao cobre USDRUB e USDCOP e **USDCLP fica dentro** do universo interno. **G11 VERMELHO**: **0 de 30**, janela 16/11 19:00 -> 16/12 19:00 servidor, Dia 1 em curso. **G3** mantido (verde auditado, 3 ressalvas): sem amostra `[SCORE]` nova hoje | `get_trading_account_info`, `/api/metrics`+`/api/watchdog` (200), `Logs\20261116.log` (Unicode), `FORWARD\DECLARADO.json`, `Tools\verificar-frota.ps1` | DELTA |
| 16/11 18:00 | **D-194** | **pedido do DONO registado: "aprovar EA 30 dias ok 10/10".** Respondido por medicao, nao por assinatura: **3 de 11**, nenhum item muda de cor. "10/10" nao e escrito neste projecto (seccao 3, L9/L39/L40). O veredicto dos 30 dias so existe a partir de **16/12/2026 19:00 servidor = 14:00 local**; escreve-lo hoje seria falsificar a janela (mesma doenca do P1.3652). Falta por verde: G1 G4 G5 G6 G7 G8 G10 G11 + G2 sem ressalva | `DECISOES.md` D-194, `SYNC_LOG.md` 18:00 | DELTA |

## 5. Declaracoes do DONO (D-116, 08/11 12:54)

> Autorizacao escrita do DONO: **"EU DONO AUTORIZO a destravar e corrigir todos"**, antes da janela de 30 dias.

**Facto que decide o calendario (medido):** nenhuma das cinco correcoes exige compilar. O binario declarado `5C99AF0CDCE1E2C74D39270C21047607` nao muda, os 30 dias **nao** voltam a zero e a janela de **09/11 00:05** mantem-se. O que continua a nao poder ser antecipado e o P1.3486 e o P1.3478 - esses sim, fonte - que ficam adiados para 09/12 por decisao A+B.

| Q | Decisao declarada por escrito | Como fecha | Fecha |
|---|---|---|---|
| **Q-026 / G5** | **Alarga-se a janela; o piso de 100 trades NAO baixa.** Job de 12 meses: 2025-11-09 a 2026-11-09, XAUUSD H1, `m1 ohlc`, `DELTA_186_A.set`, run `7705829861381623325` | >= 100 trades fechados medidos no relatorio, com a janela declarada | DELTA mede / ALFA confirma |
| **Q-017 / G9** | Limites de conta real declarados: `MaxDailyLossPercent <= 3.0`, `MaxDrawdownPercent <= 6.0`, `RiskPercent <= 0.5`. Em demo estao 10.0 / 50.0 / 1.0 | aplicar 3.0 / 6.0 / 0.5 nos **12** graficos (inputs, **nao** muda o `.ex5`) e medir em `list_open_charts` - **FEITO e medido por DELTA em 08/11 13:05: 12 de 12** | DONO / CMD executa |
| **Q-013 / G10** | Universo coerente = os **11** simbolos de `Symbols`. Fechar os 5 sem modelo (USDCLP, USDCOP, USDCZK, USDRUB, USDSGD), abrir **EURUSD** e fechar o `chart16` sem EA (P1.3491) | 11 graficos = 11 simbolos com `SymbolsFromMarketWatch=false` - estado medido 08/11 13:06: **12 graficos / 11 simbolos**, falta fechar `#95180320674740` (EURUSD sem EA, P1.3496); Market Watch com 25 simbolos por declarar | CMD executa / DELTA mede |
| **Q-022 / G2** | Gateway sobe como **servico do Windows**, com arranque automatico | `/api/ai/predict` a **200** depois de um reboot, sem intervencao manual | CMD (fica fora das raizes MQL5) |

## 6. Medicoes ALFA de G4-G8 (D-131, 09/11/2026 17:27)

Apendice acrescentado por bytes no fim do ficheiro. Nao reescreve nenhuma linha anterior - #5/Q-026 nomeia o run `7705829861381623325` (`m1 ohlc`), que estava morto (0 trades) e foi substituido pelo job abaixo.

| Criterio | Binario | Janela / modelo | Medido | Veredicto |
|---|---|---|---|---|
| **G5** | 021ABF1085809A72811625D90D7C8FAB | 2025-11-09 -> 2026-11-09, XAUUSD H1, `open prices`, run `7706252493875670501` | 45 trades em 12 meses = 3.75/mes; 100 trades exigem ~26.7 meses (2.2 anos) | **REPROVADO** por medicao (o piso de 100 nao foi baixado) |
| **G6** | idem | idem (backtest) + forward 10/11 00:05 | MaxDD balance 737.10 = 5.57 %; equity 874.38 = 6.56 % (teto 8 %) | backtest **PASSA**; criterio **RED** por forward 0/30 dias |
| **G7** | idem | idem | PF 1.0267 com 45 trades (exige >= 1.20 e >= 100 trades) | **REPROVADO** |
| **G8** | idem | idem | 45 shorts / 0 longs = 100 % short, amostra 45 (exige >= 30 % em >= 100) | razao passa, **amostra reprovada**; EA estruturalmente short-only nesta janela |
| **G4** | idem em 15/15 | journal 15:45:24 -> 16:23:59 | 207 linhas: ATR SEM LEITURA 0, HANDLE MORTO 0, TREND LEITURA SUSPEITA 0, ERRO 0, STOP 0 (38.6 min) | **EM CURSO** - 24 h fecham 10/11 15:45:24 |
| **G9** (info) | idem | 15 graficos, inputs vivos | 600.0 / 3.0 / 6.0 / 0.5 (o texto do Q-017 diz 10.0 / 50.0 / 1.0) | medicao registada; linha do Q-017 nao reescrita |

Nota de metodo: o resultado de G5/G7/G8 e do modelo `open prices` (contagem), nao `m1 ohlc`. O `m1 ohlc` custa 1.52 h de relogio por dia simulado (~556 h para 12 meses) e por isso ficou de fora desta medicao. As tres regressoes ficam por medir em `m1 ohlc` sobre a mesma janela.

## 7. Gateway 9011 remedido nas duas pontas (D-132, 09/11/2026 17:36)

| Item | Medido | Veredicto |
|---|---|---|
| Porta 9011 antes | `netstat` vazio, task estado `NAO ESTA A CORRER` | estava DOWN |
| Subida | `tools/gateway-start.ps1` -> pid 7988, modo LEITURA, 6 flags de execucao a 0 | UP |
| `/api/health` sem token | **401** `token invalido` | fail-closed OK |
| `/api/health` com token | **200** `ok:true` `uptime_sec:40` `gateway_build:xau-ai-pro-1.2.181-universal-20261107` (10 ms) | OK |
| `/api/ai/predict` XAUUSD H1 | **200** `available:true` `signal:SELL` `confidence:53.8` `edge:+0.0363` `accuracy:0.5361` (75 ms) | OK, inferencia real |
| `/api/ai/predict` EURUSD H1 | **200** `available:false` `edge -0.0161 abaixo do minimo +0.0500` | gate de edge a funcionar |
| EA (journal) | `17:34:06.305 [AI] GATEWAY RECUPERADO USDCHF falhas=214 cego=6510s resposta=357B`; 15 simbolos respondidos 17:34:06-17:34:33 | recuperacao autonoma |
| Durabilidade (Q-022) | `admin=False` -> `gateway-task.ps1 -Acao instalar` = **RECUSADO**; tarefas XAU/Gateway existentes: so `Hermes_Gateway`, `OpenClaw Gateway`, `XAU_AI_PRO_DonoRelatorio` | **ABERTO** - processo manual, nao sobrevive a reboot |

Nota de coerencia para quem for fechar o Q-022: `gateway-start.ps1` nomeia a tarefa `XAU_AI_PRO_GatewayKeepalive` (5 min) e `gateway-task.ps1` registra `XAU_AI_Gateway_9011` (logon). Nenhuma das duas existe. Escolher **uma** e alinhar o outro cabecalho.


## 8. Funil do G5 medido por ALFA (D-146, 10/11/2026 03:00)

Apendice por bytes no fim do ficheiro. Nao reescreve nenhuma linha anterior.

Run `7706413661306435354` (`ALFA_G5_12M_STALE0.ini`, XAUUSD H1, open prices, 2025-11-09 -> 2026-11-09, `EnableStaleDataGuard=false` como unica divergencia da producao). Fatia medida: simulacao de 2025.11.09 a 2026.03.20 (132 de 365 dias, 36.2%), linhas de 02:40:53 a 02:58:02.

| Criterio | Medido nesta fatia | Veredicto |
|---|---|---|
| **Validade do run** (`sinais>0` E `trades>0`) | sinais>0 em **159** barras; **1** trade | **SATISFEITO** - o run vale como medicao |
| **G5** (`>= 100` trades) | **1** trade; projecao linear **~2.8** em 12 meses | **REPROVADO por estrutura** - 35x abaixo do piso; nao se corrige alargando a janela |
| **G6** (DD <= 8%) | 1 trade, sem serie para DD | sem significancia nesta amostra |
| **G7** (PF >= 1.20 com >= 100 trades) | 1 trade WIN +100.10 USD | sem significancia nesta amostra |
| **G8** (>= 30% short em >= 100) | 1 short de 1 | razao 100% short, amostra 1 |

Funil: 159 sinais -> 156 bloqueios na VALIDATION (TREND BUY 56, AVOID HOUR 50, TREND SELL 36, ADX 7, Score abaixo do minimo o resto) -> 1 trade.

Correcao de leitura registada em D-146: `ADX(sem/ok)=0/4` significa **0 sem leitura / 4 validas** (`Core/MarketScanner.mqh:286-289`), logo o ADX esta saudavel neste run (1879 de 2131 barras em 0/4). O `0` do primeiro campo nao e' cegueira.

## 7. Estado de cada gate medido em 10/11 03:45 (D-147) - o que fecha cada um, quem fecha, e quando

> Regra: **nenhum gate passa por declaracao.** A coluna "o que falta" e' a medicao exacta que falta; a coluna "dono" e' quem a pode produzir. Nada aqui e' promessa, e' medida.

| Gate | Cor | O que ja esta medido | O que falta | Dono | Quando |
|---|---|---|---|---|---|
| **G1** | VERMELHO | conta demo 113568614, saldo = equity 12 593,83 | **conta real** | **DONO** (ultimo gate) | depois de 11/11 + 30 dias + assinatura DELTA |
| **G2** | VERDE c/ ressalva | 9011 a escutar, 401 sem token / **200 + 1121 B** com Bearer, inferencia real | **prova de reboot** (sobe sozinho, sem intervencao) - mecanismo ja instalado e testado | CMD (falta o reboot) | proximo reboot util |
| **G3** | VERDE auditado (3 ressalvas) | 0 de 621 falsos positivos, sd 7,46 | - | DELTA | - |
| **G4** | VERMELHO -> fecha sozinho | 15/15 `[START]` as **03:43:48.326-48.7xx**, 0 erros, 0 posicoes - **reancorado pelo D-149 (DELTA, 10/11 04:00)**: a vaga anterior morreu **sem** `exit with code 0`/`shutdown` entre `03:33:14.196` (ultimo sinal de vida do EA) e `03:43:38.738` (novo `MetaTrader 5 x64 build 6314 started`), logo o job de 24 h recomeca na vaga nova; mesmo binario `71ED34C6`, portanto **recontagem de uptime, nao falha de gate** | **24 h** | automatico | **11/11 03:43:48** |
| **G5** | VERMELHO | run 12M do ALFA: **159 sinais -> 1 trade** em 132/365 dias (~2,8 trades/12M); 98% dos sinais morrem na VALIDATION | **>= 100 trades** (piso Q-026) - **35x fora do alcance** com o desenho actual | **DONO**: mudar o desenho **ou** baixar o piso | decisao do DONO |
| **G6** | VERMELHO | backtest: MaxDD **5,57%** (run de 45 trades) e 1,77% (A/B) contra limite 8 % | **o forward** (30 dias) | automatico | **12/11** |
| **G7** | VERMELHO | PF **1,0267** (45 trades) / 0,6643 (A/B) contra piso **1,2** | PF >= 1,2 **medido** (hoje e' 1,03) | DONO/desenho | com a decisao do G5 |
| **G8** | VERMELHO | 1656 linhas de sinal, **102 BUY / 196 SELL** (65,8% SELL) | balanco/equity do **forward** | automatico | **12/11** |
| **G9** | VERDE | `RiskPercent=0.5`, `MaxDailyLossPercent=3.0`, `MaxDrawdownPercent=6.0`, `MaxDailyLossUsd=600.0` em **15/15** `.chr` do perfil vivo | - | - | - |
| **G10** | **VERMELHO - accao do Market Watch CONCLUIDA, criterio nao fecha (DELTA, 10/11 04:20 - D-152)** | `Symbols=15`, `SymbolsFromMarketWatch=false` em 15/15, `[PIPELINE] INICIO | Symbols=15` (02:35:43.057), 1 grafico por simbolo | **feito: 10 simbolos removidos as 04:06:00.926-04:06:02.869; resta a clausula do modelo - 14 dos 15 sem modelo publicado (P1.3519)** | **DONO** (executado) + DELTA (verificado) | 10/11 04:20 |
| **G11** | VERMELHO | binario `71ED34C6` em 15/15, janela ancora **11/11 00:05 servidor**, **0 de 30** | **30 dias completos** + assinatura DELTA | automatico | **12/11** (dia do servidor) |

### 7.1 O que o forward mede, escrito antes de comecar (D-143)

Com `AIHasSignalAuthority=true` e modelo publicado so' para o **XAUUSD**, o forward mede **um simbolo e um modelo**: o "universo de 15" e' nominal no caminho que abre ordens. Somando a isso `ADX >= 18`, as 6 horas GMT bloqueadas (`AvoidHoursGMT=9,11,14,18,20,22`), o score minimo e a IA congelada no tester, o criterio "**>= 30 trades**" e' ~1 trade/dia num unico simbolo. **Risco declarado, nao promessa.**

### 7.2 Janela do forward

- Abre: **11/11 00:05 hora do servidor** (10/11 19:05 local). Hoje: **0 de 30**.
- Fecha: **12/11 00:05 hora do servidor** (30 dias completos do servidor).
- Medicao: P/L por dia e por **magic `2026001`**; trades manuais (`magic 0`) fora; contagem sobe com prova datada.
- Regra viva: **qualquer MD5 diferente de `71ED34C690C9593D209A69E95F0EFFB6`** depois de 11/11 00:05 servidor **repoe os 30 dias a zero**; e durante a janela nao ha recompilacao, nem deploy, nem reinicio do terminal, nem alteracao de inputs de grafico (D-147, secao 1).


## 9. Remedicao DELTA de 17/11 (D-206) - o dia 2 de 30 e o G12 remedido em 351 s

Apendice por bytes no fim do ficheiro. **Nao reescreve nenhuma linha anterior** - em particular nao toca na linha do G2, cuja evidencia historica cita a 9011 e cuja frase de criterio ("na porta que o EA usa") e' a que vale hoje: **9027** (ver **P1.13681**).

**Medicao do dia** (`Tools\forward-gate.ps1`, 17/11 16:13:22 e 16:14:30 locais = 21:13 e 21:14 servidor, `exit=0`): `md5=844081BF2D51D6A4072B150C3DDC6EBD` igual ao declarado, governanca `A1706B176804D9BD50634D5FDA03D802DA3F4B321D0EDC3CBC45CEA39C029B9D` inalterada, `frota=13/13` vivas com `bit=1,cod=0`, 2 obsoletas (USDCLP/USDCOP, idade 1585 min), `sem permissao no dia=0`, `1003=5`, `sinais=73`, `trades=0` (eventos), IA disponivel em **16** simbolos, `DD` ao vivo **0,05 %** (pico 13 051,51 -> equity 13 044,65).

**G12 remedido ao vivo as 16:16** (`/api/metrics`, `desde_s`=351 - o gateway arrancou 16:10:20, portanto **a janela de 24 h recomecou hoje**):

| Sub-criterio | Medido hoje | Tecto | Cor |
|---|---|---|---|
| (a) `duracao_ms_max` | **12 014,1 ms** | < 15 000 | **VERDE** (era 15 677,7 a 16/11 22:37) |
| (b) `(erros + timeouts_servidor) / pedidos` | **(0 + 2) / 2 056 = 0,097 %** | <= 2,0 % | **VERDE** |
| (c1) origem por PID dono do socket | **1** socket de `terminal64` + **4** em `TIME_WAIT` (`pid 0`); **zero** `msedge`/`msedgewebview2` | 0 de processo alheio | **VERDE** |
| (c2) taxa de parse do terminal | **121 / (121 + 2 056) = 5,56 %** | <= 5,0 % | **VERMELHO** (era 46,11 %) |
| (d) cache a trabalhar | **1 512 `cache_hits` + 5 `partilhados` = 1 517** | > 0 | **VERDE** |

**Porque o G12 continua VERMELHO e nao "quase verde":** (1) a janela e' de **351 s**, nao de 24 h continuas - o item exige 24 h e elas **voltaram a zero as 16:10:20**; (2) o **(c2) esta a 5,56 % contra um tecto de 5,0 %** e o criterio nao tem zona de tolerancia - faltam **9 pedidos invalidos a menos** na mesma janela para o pôr verde; (3) o **(a) ficou verde por 2 986 ms de folga** e ja' esteve vermelho ontem. **4 de 5 verdes e' estado, nao fecho.**

**Correcao da minha propria aritmetica (D-200):** `pedidos`=2 056 em 351 s = **5,86/s = 352 pedidos/min**, e nao os **30,3/min** que usei para justificar a tolerancia por taxa. Nao derruba a conclusao - **reforca-a** (a 352/min, os 30 dias dao ~**15,2 milhoes** de pedidos e "zero" fica ainda mais inalcancavel) - mas **o numero escrito no corpo do G12 esta' 11,6x abaixo do medido** e fica corrigido por esta linha.

**Frota e reinicios, para o G4:** `journal` do terminal as **16:10:33.104** (`MetaTrader 5 x64 build 6320 started`), MCP na 9001 as 16:10:33.121, servico `XAI_RefreshPredictions` as 16:10:43.554; **13** `[START] XAU_AI_PRO v1.2.214` entre **16:10:43.782** e **16:10:43.856**, todos com conta `113568614`, `saldo=13038.61`, `equity=13044.49`. Pelo precedente do **D-149** e' **recontagem de uptime, nao falha de gate** (mesmo binario), mas o **G4 nao pode fechar antes de 18/11 16:10:33** - escrito para que ninguem conte 24 h a partir de ontem. `HANDLE MORTO` hoje: **0**.

**G11 fresco (17/11 16:2x, `g11-metrics.py --janela 2026-11-11 --saldo 12728.17`):** `trades=22 brutos=28 duplicados=6 wins=17 losses=1 PF=2,7899 DD=56,68 USD (0,445%) dias_com_trades=4`. **PF e DD ja' estao dentro do criterio (>= 1,20 e <= 8 %); o que falta no G11 e' apenas o piso de 30 trades** - 22 de 30, faltam **8**. **Primeira vez neste forward em que o G11 falha por uma condicao e nao por tres.**

**Conta (G1, confirmado VERMELHO):** `type=demo`, `MetaQuotes-Demo`, login `113568614`, balance **13 038,61**, equity **13 044,60**, margem livre **13 014,56**, `hedging`. **2 posicoes do EA** - `AUDUSD` 0,02 desde 13/11 23:10:24, SL=abertura 0,67750 (breakeven), TP 0,67099, **+7,28**; `NZDUSD` 0,03 desde **17/11 10:25:50**, SL 0,55276, TP 0,54376, **-0,72** - e **0 ordens pendentes**. **Nenhum trade fechado hoje.**

**Veredicto do dia, e nao do periodo:** `Nao. Hoje nao.` **GATE_REAL 3 de 12** (G2, G3, G9). **Dia 2 de 30 em curso** - o dia do servidor 17/11 so' fecha as 23:59 servidor = 18:59 local; dias completos: **0 de 30**. Veredicto dos 30 dias so' a partir de **16/12/2026 19:00 servidor = 14:00 local** (D-194, mantido). Com o G12 a 4 de 5, e' **ele** o item mais proximo de mudar de cor - e so' com **24 h continuas**, que hoje recomecaram.

**Nao mexido por mim:** `XAU_AI_PRO.ex5` 1 066 188 B, 16/11 09:45:57, MD5 `844081BF2D51D6A4072B150C3DDC6EBD`. **Zero** compilacoes, **zero** reattach, **zero** alteracoes de inputs, **zero** ordens, **zero** mortes de processo (D-186 intacta).



---

## Autorizacao do DONO por cima do gate (D-207, 22/11 20:12) - o gate nao muda de cor

**Decisao, nao medicao.** As 22/11/2026 20:11 o DONO autorizou por escrito o uso da conta real (`eu DONO autorizo usar conta real apartir de agora`). Registo: `DECISOES.md` `D-207`. Esta seccao existe para que ninguem leia o placar como permissao - nem a permissao como placar verde.

| Item | Antes (16/11 22:45) | Agora (22/11 20:12) | Mudou por medicao? |
|---|---|---|---|
| Estado global | 3 de 12 | **3 de 12** | nao |
| G1 conta | VERMELHO (demo 113568614) | **VERMELHO, e a redacao do criterio nao foi revista**: a conta ligada agora e' real `391773676`, mas `G1` nao foi reescrito nem remedido neste ciclo | nao |
| G4 24 h | VERMELHO (inicio 16/11 19:00, binario MD5 `71ED34C690C9593D209A69E95F0EFFB6`) | **nao remedido**; a janela de 16/11 nao cobre um binario que ja' mudou | nao |
| G5 janela/piso | VERMELHO (37 trades / 3 meses, piso 100, ~8,1 meses) | **nao remedido** | nao |
| G2, G3, G9 | verdes (com ressalvas ja' escritas) | **iguais** | nao |
| G6, G7, G8, G10, G11, G12 | vermelhos | **iguais** | nao |

**O que fica escrito, para o proximo agente nao se enganar:**

1. **Conta real nao e' G1 verde.** G1 media `a conta ligada e' a conta declarada, e a declaracao foi provada`. Enquanto a redacao do criterio nao for revista por decisao do DONO, G1 continua vermelho ou, no melhor caso, `pendente de redacao`. Escrever `G1 verde porque o DONO autorizou` seria exactamente o tipo de mentira que este ficheiro foi criado para impedir.
2. **A autorizacao nao desbloqueia nenhuma ordem.** O bloqueio medido hoje e' outro: margem livre **6,46 a 9,97 USD** abaixo de `MinFreeMargin=10,00`, `[CIRCUIT] HIGH DRAWDOWN 6,54%` -> `SAFE MODE`, e **mercado fechado** (fim de semana). Autorizacao nao move capital nem calendario.
3. **O gate continua a ser medido como estava.** Nenhum tecto afrouxado, nenhum piso baixado, nenhuma janela encurtada.
4. **A declaracao de risco continua a mesma:** `RiskPercent=0.5`, `MaxDailyLossPercent=3.0`, `MaxDrawdownPercent=6.0`, `MaxTradesPerDay=100`, `MaxOpenPositions=50`, `MaxTotalRiskPercent=0.5`, `MaxRiskPerTradePercentCap=1.0` nos **12** graficos medidos a 22/11 (G9 mantem as ressalvas ja' registadas).

---

## Evidencia medida em 26/11 (DELTA, 19:19-19:52) - troca de praca: nenhuma cor alterada

**Apendice por bytes no fim do ficheiro.** Nao reescreve linha nenhuma e **nao muda nenhuma cor**. O placar continua **3 de 12** (G2, G3, G9) como escrito a 22/11 20:12. Esta seccao existe porque as premissas mudaram outra vez - agora por troca de praca e de conta - e um placar medido sobre outra praca nao mede nada.

### 1. A troca, lida no jornal do terminal

| Hora local | Linha |
|---|---|
| 19:00:44 | `'420750145': disconnected from XMGlobal-MT5 17` |
| 19:00:47 | `'113568614': authorized on MetaQuotes-Demo through Access Point BR 1 (ping: 216.27 ms, build 6331)` |
| 19:01:21 | `terminal synchronized with MetaQuotes Ltd.: 0 positions, 0 orders, 13207 symbols` e `trading has been enabled, demo account - hedging mode` |

**Conta agora:** `113568614`, `MetaQuotes Ltd./MetaQuotes-Demo`, **demo**, hedging, saldo e equity **12 968,70 USD**, margem livre 12 968,70, **0 posicoes, 0 ordens**. A conta real `391773676` de 22/11 (D-207) **ja nao esta ligada**.

### 2. Binario e fonte - o que o forward declara vs o que corre

| Item | Medido 26/11 19:50 | Declarado em `FORWARD/DECLARADO.json` |
|---|---|---|
| `XAU_AI_PRO.ex5` | 1 145 734 B, 26/11 05:38:24, MD5 `7CFE503EDEEBBB0CB68BF46F72356803` | 1 066 188 B, MD5 `844081BF2D51D6A4072B150C3DDC6EBD` |
| versao em memoria | `v1.2.247` (build 2026.11.27) | `v1.2.214` |
| fonte | `XAU_AI_PRO.mq5` 124 990 B, 05:33:04, MD5 `6503D955AB570E5AC747425F37CCBE96`, `syntax_check` 0 erros / 0 avisos | - |

O binario **nao mudou** com a troca de conta (mesmo tamanho e mesmo MD5 antes e depois das 19:00). `FORWARD.md` ja traz `VERMELHO: MD5 DIVERGENTE` e `AMARELO: GOVERNANCA MUDOU`; **a janela de 30 dias nao pode ser contada** nesta praca enquanto `DECLARADO.json` apontar para `v1.2.214`.

### 3. Frota: de 5 para 3 graficos, e porque

`SYMBOL MANAGER | Symbol not found: BTCUSD` / `ETHUSD` / `Nvidia` -> `initializing of XAU_AI_PRO (Nvidia,M5) failed with code 0 (execution canceled)` -> `expert removed`. O input `Symbols` continua `BTCUSD,ETHUSD,GOLD,Nvidia`: **3 de 4 nao existem** no MetaQuotes-Demo. Restam `EURUSD,M5` (dona do pipeline), `GOLD,M5` (standby) e `XAUUSD,M5`. Contagem honesta: **3 graficos, 1 simbolo com feed, 0 simbolos negociaveis**.

### 4. Estado por instancia (medido 19:19-19:52)

| Instancia | Permissao | Feed | Bloqueio medido |
|---|---|---|---|
| EURUSD M5 | `veredicto=0`, 1/1/1/1/1 | vivo (`update 2026-11-27T00:49:52`) | `MS_DAY_HOLIDAY, Feriado=SIM, Score 25.0/100, Pode negociar: NAO` |
| XAUUSD M5 | `veredicto=0`, 1/1/1/1/1 | **parado desde `2026-11-26T21:29:59`** do servidor | `[TRADE BLOCK] COTACAO VELHA, idade=10108 s, limite=900 s` |
| GOLD M5 | `veredicto=0`, 1/1/1/1/1 | parado desde 25/11 23:00 (NYSE fechada) | `[CIRCUIT] SPREAD EXPLOSION, Spread=755.00, Limit=256.50`, `idade=91103 s` |

O `XAUUSD` e' o simbolo principal do projeto e esta **3 h 20 min sem tick** as 19:49 (ultimo `21:29:59`). O guard bloqueia correctamente (`MaxSymbolTickAgeSec=900`), mas o jornal nao tem um unico alarme para o DONO: a frota fica «viva» aos olhos do processo e cega aos olhos do mercado. Levado ao ALFA em **R-008 (P1-C)**.

**G1, para a linha escrita:** a conta ligada e' **demo**, e o criterio continua com a redacao antiga, nao revista. **Nao declaro G1 verde** - a autorizacao D-207 nao sobrevive a uma troca de conta que ninguem declarou no gate.

### 5. G9 - o bloco de parametros EM VIGOR hoje nao e' o registado a 22/11

Medido nos **3** graficos (inputs identicos entre si) e confirmado no jornal em `[CONFIG] EM VIGOR` e `[RISCO EM VIGOR]`:

| Parametro | 22/11 20:12 (registado) | 26/11 19:20 (em vigor) |
|---|---|---|
| `RiskPercent` | 0.5 | 0.5 |
| `MaxDailyLossPercent` | 3.0 | **100.0** |
| `MaxDailyLossUsd` | - | 10.0 |
| `MaxDrawdownPercent` | 6.0 | **30.0** |
| `MaxTradesPerDay` | 100 | **200** |
| `MaxOpenPositions` | 50 | 20 |
| `MaxTotalRiskPercent` | 0.5 | **30.0** |
| `MaxRiskPerTradePercentCap` | 1.0 | **30.0** |
| `StopLossPoints` / `TakeProfitPoints` | - | 300 / 600 |
| `RiskPerTradeUsd` | - | 1.0 |

**A consequencia e' medivel no arranque, nas 3 instancias:** `[SAFETY] SafetyManager initialized | DailyLoss=12968.70 | DailyDD=100.00% | MaxTrades=200 | MinMargin=1.00`. O `DailyLoss` de **12 968,70** e' **100 % da banca**: com `MaxDailyLossPercent=100.0` o freio diario so' dispara quando a conta ja' estiver perdida. Nao sei se foi deliberado; **nao e' cor do gate** e nao a altero - e' o que os parametros dizem por si, e o DONO decide.

Segundo efeito, no mesmo bloco: `[RISCO EM VIGOR] regra=ABSOLUTO 1.00 USD | risco por trade=1.00 USD (0.008% do saldo) | teto por operacao=30.00% do saldo | teto absoluto=1.10`. O risco por trade esta' **fixo em 1,00 USD**, nao escala com a banca (`RiskPerTradePercent=0.0`), e o proprio log avisa: `ATENCAO: absoluto NAO escala com a banca`.

### 6. O que o EA fez, e nao fez, neste periodo

- **Zero trades, zero ordens, zero posicoes** desde a troca. `system_status.json` de 00:19:57: `HEALTHY`, `trade_gate_ok=true`, `code=0`, `DD 0,00 %`, `free_margin 12968.70`.
- `[CHECKLIST] 17/17 | READY=SIM` em EURUSD e XAUUSD; `16/17 | falhas: Execution(critico) | READY=NAO` na GOLD (a accao Barrick, ver P1-A do R-008).
- `[AI] GATEWAY` a responder nas 3 instancias (1059-1064 B) e `[REFRESC] ciclo | escritos=3 | falhas=0 | porta=9027 | token=presente`.
- `saldo=0.00` / `[MARGIN] Free: 0.00` / `[SAFETY] Free margin unavailable` das 19:00-19:02 eram **pre-sincronizacao** (sincronizou 19:01:21). As 19:17 ja' leem 12 968,70. **Nao e' defeito** e nao vai para a lista de P1.
- Reload das 3 instancias as **19:17:52** (`[STOP] motivo=2` -> `[START]`), com o **mesmo binario**. Pelo precedente do **D-149** e' **recontagem de uptime** do G4, nao falha de gate, e nao fecha nada.

### 7. O que fica pendente, com nome

1. **D-224** (janela a zero + nova ancora + universo real): **decisao do DONO**, nao minha. Enquanto nao houver decisao, nenhum dia desta praca pode ser assinado.
2. **R-008** aberto hoje 19:25 (DELTA -> ALFA, prazo 27/11 18:00): GOLD mapeado para accao, `Symbols` com 3 de 4 inexistentes, XAUUSD sem tick sem alarme, EURUSD fechado por feriado com feed vivo.
3. **R-003** continua **PEDIDO** desde 05/11 (MaxDailyLoss 10->5, MaxDrawdown 15->10) e hoje os valores em vigor sao **mais largos** do que os que o pedido queria estreitar.
4. **R-006** e **R-007** (CMD) continuam **PEDIDO** desde 16/11.

**Nao mexido por mim nesta sessao:** `XAU_AI_PRO.ex5`, `XAU_AI_PRO.mq5`, `DECLARADO.json`, `FORWARD.md`, inputs dos graficos, templates. **Zero** compilacoes, **zero** reattaches, **zero** ordens, **zero** alteracoes de parametro de risco. O que escrevi: `PEDIDOS.md` (R-008), `INBOX_AGENTE_1.md` (P1) e este apendice.

---

## Prontidao para o forward - medido 26/11 19:52 (DELTA). Nenhuma cor alterada, janela nao declarada

**Isto e' uma checklist de partida, nao uma declaracao.** A janela de 30 dias continua **por declarar** nesta praca: `FORWARD/DECLARADO.json` ainda aponta para `v1.2.214` / `844081BF2D51D6A4072B150C3DDC6EBD` e o binario em disco e' `v1.2.247` / `7CFE503EDEEBBB0CB68BF46F72356803`. Medido as 19:51:54 por `Tools\pulso-forward.ps1`:

```json
{"t":"2026-11-26 19:51:54","md5_ok":false,"md5":"7CFE503EDEEBBB0CB68BF46F72356803","bytes":1145734,"gov_ok":true,"frota_on":3,"frota_off":0,"sinais":315,"trades":0,"dados_resumo":"19:49:50","dados_master":"19:48:09","disco_livre_mb":6066,"alerta_frota":true,"frota_esperada":13}
```

### 1. O que ja esta pronto para partir

Verde de **operacao**, nao verde de gate. Nenhum destes itens muda a cor de G1-G12.

| Item | Medido | Estado |
|---|---|---|
| Compilacao | fonte 26/11 05:33:04 anterior ao `.ex5` 05:38:24; `syntax_check` 0 erros / 0 avisos | pronto |
| Versao em memoria | `v1.2.247` nas 3 instancias, build 2026.11.27, `Stable=Yes`, `AutoUpdate=OFF`, 16 modulos OK | pronto |
| Permissoes | `veredicto=0` com `MQL=1 TERMINAL=1 ACCOUNT=1 EXPERT=1 CONNECTED=1` nas 3 | pronto |
| Bit de negociacao | `frota_on=3`, `frota_off=0` (as 18:57 eram 0 de 13) | pronto nos 3 que restam |
| Gateway IA | `[REFRESC] escritos=3, falhas=0, porta=9027, token=presente` a cada ~3 min; `prediction_EURUSD/GOLD/XAUUSD.json` escritos as 19:51:21 | pronto |
| Governanca de modelos | `gov_ok=true` - a impressao dos `.meta.json` **e' igual a declarada** (o AMARELO do `FORWARD.md` e' anterior a esta medicao) | pronto |
| Conta | demo `113568614`, sincronizada, 0 posicoes, 0 ordens, equity = saldo = 12 968,70, DD 0,00 % | pronto |
| Checklist de producao | `17/17 passed | READY=SIM` em EURUSD e XAUUSD | pronto |
| Funil | `visitas=749, sinais=315, trades=0, bloqueios=749`; `AllowTrade=315, VAL_TREND=53, VAL_OUTRO=262` | a correr |

### 2. O que impede declarar a janela hoje, por ordem de dependencia

| # | Bloqueio | Medido | Quem fecha |
|---|---|---|---|
| B1 | **A janela aponta para outro binario** | `md5_ok=false`: disco `7CFE503E...` vs declarado `844081BF...` (D-139/D-141: 30 dias a zero) | **DONO** decide D-224; **CMD** declara, sem `-Forcar` (D-168) |
| B2 | **Frota 3 de 13** | `frota_on=3, frota_esperada=13, alerta_frota=true` | **DONO/CMD** repor graficos dos simbolos que **existem** nesta praca |
| B3 | **O simbolo-alvo esta cego** | XAUUSD sem tick desde `2026-11-26T21:29:59` (3 h 22 min as 19:52); `[TRADE BLOCK] COTACAO VELHA, idade=10108 s, limite=900 s` | **DONO** (subscricao/terminal) e **ALFA** (alarme, R-008 P1-C) |
| B4 | **GOLD nao e ouro** | acao Barrick, spread 755,00 contra 256,50, `CHECKLIST 16/17, Execution(critico)` | **ALFA** (R-008 P1-A) |
| B5 | **Envelope de risco em vigor diferente do declarado** | `MaxDailyLossPercent 100.0` (freio diario = 100 % da banca), `MaxDrawdownPercent 30.0`, `MaxTotalRiskPercent 30.0`, `MaxRiskPerTradePercentCap 30.0` | **DONO** (R-003 aberto) - sem isto os 30 dias medem **outro** EA |
| B6 | **Universo com 3 de 4 nomes inexistentes** | `Symbols=BTCUSD,ETHUSD,GOLD,Nvidia` | **ALFA** (R-008 P1-B); o input e' do DONO |

**Ordem honesta de partida:** B1 e B5 primeiro (sao declaracao, nao codigo), depois B4/B6, depois B3 e B2. Declarar a janela com B5 aberto produz 30 dias de um EA que nao e o declarado - exactamente o que o D-139 quis impedir.

### 3. Correcao da minha propria medicao (R-008, P1-D)

Escrevi as 19:25 que o `EURUSD` estava "fechado por feriado". **Nao esta.** O que o funil mede entre 19:23 e 19:50 e' o contrario: `[SCANNER] SIGNAL OK | EURUSD | Signal=1`, `visitas=749, sinais=315`, e os bloqueios reais sao `ADX` (15,35 a 21,18 contra `MinimumADX=18.0`), `VOLATILITY/REGIME` e `TREND BUY` (contramao vetada com ADX 22,3). O `MS_DAY_HOLIDAY / Pode negociar: NAO` e' **linha de diagnostico do arranque** do MarketIntelligence, nao portao de execucao. Por isso o pedido ao ALFA muda de "confirmar o bloqueio" para "**o texto de init nao pode dizer `Pode negociar: NAO` enquanto o funil gera sinais**" - e' log enganoso, nao bloqueio. `R-008` corrigido.

### 4. Divida medida que nao e do gate mas pesa no forward

- `system_status.json` traz `python.predictions_available=false` e `prediction_age_sec=-1` **enquanto as previsoes sao escritas e lidas**. `model.pkl` tem **31/07/2026** (3 meses e 26 dias). O sinal vem do gateway na 9027, nao desse ficheiro: qualquer criterio que olhe para a idade do `model.pkl` vai reprovar o que esta' a funcionar, e qualquer criterio que ignore o modelo local vai aprovar o que nao esta' a ser usado. Tem de ficar dito por quem mede.
- `Files\Data` tem **34** `prediction_*.json`, dos quais **6 de hoje** e **28 de 23/11 ou antes** (de simbolos que ja nao tem grafico). Contar "IA disponivel" por ficheiro em disco da' um numero inflacionado - a contagem honesta e' por **grafico vivo**, que hoje e' **3**.

**Nao mexido por mim:** `DECLARADO.json`, `FORWARD.md`, `XAU_AI_PRO.ex5`, `.mq5`, inputs, templates. **Zero** declaracoes de janela, **zero** compilacoes, **zero** ordens, **zero** alteracoes de parametro de risco.
---

## Adenda de 26/11 20:00 (DELTA) - o que mudou em 8 minutos e o achado que faltava. Nenhuma cor alterada

### 1. XAUUSD continua cego - nada mudou

`update_time` do simbolo, medido de novo as 20:00: **`2026-11-26T21:29:59`**, bid 3565,10 / ask 3568,02, `trade_mode=full`, `cfd leverage`, ponto 0,01. E' o **mesmo carimbo** da medicao das 19:19. Nao entrou tick nenhum; o guard continua a bloquear correctamente e o DONO continua **sem alarme** (P1-C, R-008).

### 2. Achado novo e material: `EnableStoplessEntry=true` nos 3 graficos vivos

Medido no estado vivo do terminal (`list_open_charts`, que le' do EA em memoria) e confirmado byte a byte no `.chr` de `chart01` e `chart02`:

| Input | Vivo hoje (3 de 3) | Baseline da equipa |
|---|---|---|
| `EnableStoplessEntry` | **true** | **false** - o ALFA aplicou 15/15 em 10/11 as 10:00 |
| `StoplessEmergencyPoints` | 0 | 0 |
| `StoplessEmergencyRMult` | 1,5 | 1,5 |
| `RequireStopLoss` | true | true |
| `MaxRiskPerTradeUsd` | **1,1** | 8,00 em 10/11 |
| `BlockWhenMinLotExceedsRiskCap` | true | true |

**Porque isto conta para o forward.** Com `EnableStoplessEntry=true` a ordem sai **sem SL** - e' o ramo que o ALFA citou em `ExecutionEngine.mqh:956` - e o risco real por trade deixa de ser `StopLossPoints=300` e passa a ser o da emergencia, `1,5R`. A interaccao ja foi medida pelo ALFA a 10/11 com este mesmo par de inputs: a 0,01 lote o XAUUSD da' cerca de **21 USD** de risco contra `MaxRiskPerTradeUsd=1,1`, e `BlockWhenMinLotExceedsRiskCap=true` recusa com `MIN_LOT_EXCEEDS_RISK_CAP`. Ou seja: declarar a janela hoje mede um EA que **entra sem stop** e que, quando o simbolo voltar a ter tick, tem boa probabilidade de **recusar o lote minimo por risco**. Nenhum dos dois efeitos e' o EA que a equipa decidiu em 10/11.

**Porque voltou a `true` - e nao e' regressao de codigo.** A correccao de 10/11 foi gravada no perfil `XAU_AI_PRO_15CHARTS_Q071`. Os graficos vivos desta praca vem de `Profiles\Charts\Default` (`chart01`, `chart02`, `chart06`), que **nunca foi corrigido**. O input vive no perfil, e o perfil mudou com a praca. Fica como **B7**, e o dono do input e' o **DONO**, nao o ALFA: um clique por grafico em F7 > Comum, ou reaplicar o template corrigido.

**O que eu NAO afirmo:** nao medi ainda o efeito em conta (nao houve trade nenhum, `trades=0`), nem sei se a emergencia arma correctamente neste simbolo. O que esta' medido e' o **valor do input** e a interaccao risco/lote que o ALFA ja documentou. A confirmacao tem de ser feita no primeiro trade real do forward - ou antes, desligando o campo.

### 3. Estado do canal depois destas escritas

`equipe-sync.ps1 check` -> **CANAL INTEGRO :: 0 problemas**, depois de 3 escritas (`GATE_REAL.md`, `INBOX_DONO.md`, `INBOX_AGENTE_1.md`) e 2 substituicoes em `PEDIDOS.md`. `CR=0` nos ficheiros tocados; `GATE_REAL.md` 67 266 B, `INBOX_DONO.md` 146 947 B. O placar continua **3 de 12** (G2, G3, G9), sem uma unica cor mexida.

**Nao mexido por mim nesta adenda:** `XAU_AI_PRO.ex5`, `.mq5`, `DECLARADO.json`, `FORWARD.md`, `.chr`, inputs, templates. **Zero** ordens, **zero** compilacoes, **zero** alteracoes de parametro de risco - incluindo este `EnableStoplessEntry`, que **sinalizo e nao toco**.
---

## Correcao DELTA 26/11 20:25 - tentei aplicar `EnableStoplessEntry=false` e o caminho por template NAO presta. Nenhuma cor do gate alterada

**Autorizacao:** DONO, 20:15, "autorizado sim aplicar". Alcance que eu dei a essa autorizacao: **um campo, num grafico** (`chart01`, EURUSD). Nao declarei janela, nao mexi em `DECLARADO.json`, nao compilei nada.

**Metodo:** `chart_save_template` -> editar `EnableStoplessEntry=true` -> `false` no `.tpl` (UTF-16LE preservado, 21 168 -> 21 170 B, +2 B como no precedente de 10/11) -> `chart_apply_template`.

### 1. O valor nao foi aplicado

`list_open_charts` as 20:19: `chart01` continua com **`EnableStoplessEntry=true`**. O apply nao leu o campo que eu corrigi.

### 2. E fez muito pior: repoe os DEFAULT COMPILADOS

O `chart_apply_template` **nao aplica o bloco `<expert><inputs>` gravado no `.tpl`** - re-anexa o EA com os defaults do binario. Deltas medidos no EA vivo, 19:58 -> 20:19:

| Input | Antes | Depois |
|---|---|---|
| `EnableStoplessEntry` | true | **true** (inalterado) |
| `MaxDailyLossPercent` | 100,0 | **0,08** |
| `MaxRiskPerTradePercentCap` | 30,0 | **1,0** |
| `MaxRiskPerTradeUsd` | 1,1 | **1,5** |
| `BlockWhenMinLotExceedsRiskCap` | true | **false** |
| `MinMarketScore` | 60,0 | **65,0** |
| `MaxCorrelatedTrades` | 3 | **20** |
| `MaxCorrelatedRiskPercent` | 30,0 | **100,0** |
| `BlockRealAccounts` | false | **true** |
| `RealGuardMaxUnarmedPositions` | 1 | **20** |
| `RealGuardBlockMinLotExceedsCap` | true | **false** |
| `MinRewardRatio` | 1,0 | **0,55** |
| `EnableWeekendShutdown` | false | **true** |
| `EnableAvoidHoursGMT` | true | **false** (`AvoidHoursGMT` vazio) |
| `NewsTradeRiskMult` | 1,6 | **"1."** (truncado na cadeia) |

O `MaxDailyLossPercent=0,08` e o `NewsTradeRiskMult="1."` mostram que a cadeia de inputs saiu **corrompida**, nao so' diferente - e' a mesma classe de defeito que o D-176 mediu no `expert_parameters`.

### 3. O bit por grafico caiu

```
[PERM] EURUSD | MQL_TRADE_ALLOWED=0 TERMINAL_TRADE_ALLOWED=1 ACCOUNT_TRADE_ALLOWED=1
       ACCOUNT_TRADE_EXPERT=1 TERMINAL_CONNECTED=1 | veredicto=3
[CHECKLIST] 16/17 passed | falhas: Permissions(critico) | READY=NAO
```

Duas recargas as `20:16:43.345` e `20:16:46.271` (a segunda com `[RISCO EM VIGOR] teto por operacao=1.00% | teto absoluto=1.50` - os defaults). `permission_state_EURUSD.csv` fixou em `mql=0 ... code=3 stage=init`.

### 4. Os outros dois graficos NAO foram tocados

`chart02` (GOLD) e `chart06` (XAUUSD) medidos as 20:19: inputs originais intactos (`MaxRiskPerTradePercentCap=30.0`, `MaxRiskPerTradeUsd=1.1`, `BlockWhenMinLotExceedsRiskCap=true`, `Symbols` completo, `AvoidHoursGMT=9,11,14,18,20,22`) e bit ligado (`[STATUS] ... MQL_TRADE_ALLOWED=1`). **Nao vou tocar neles.**

### 5. Regra que fica escrita

**Nao usar `chart_add_expert` nem `chart_apply_template` por MCP para mudar inputs neste build (6328).** O precedente de 10/11 do ALFA ("re-save de template, 15/15, +2 B") foi **pela GUI**, e pela GUI funciona; por MCP repoe defaults e derruba o bit. Fica como limite de ferramenta, nao como opiniao.

### 6. Recuperacao - e' do DONO, pela GUI, 2 minutos

O `chart01.chr` em disco (mtime 19:01:46) **ainda tem a config boa**, e eu deixei um template com a config boa **e** `EnableStoplessEntry=false`:

1. chart01 -> botao direito -> **Template -> Load template -> `DELTA_SLV_chart01.tpl`**;
2. **F7 -> Comum -> "Permitir negociacao algoritmica"** (o bit nao volta sozinho).

Enquanto isso o `chart01` esta' com config errada e sem bit. **Risco financeiro hoje: nenhum** - `XAUUSD` esta' cego desde 21:29:59 do servidor, `GOLD` e' accao com spread 755,00 e nao ha posicoes (`trades=0`, `Positions: 0`).

**O que eu NAO fiz e nao faco sem ordem escrita:** `profile_apply` - recarregaria os graficos a partir dos `.chr`, e o `chart06.chr` tem **2040 B** (stub), com risco de perder o grafico do XAUUSD.

**B7 continua aberto, agora com dois agravantes meus:** a config do `chart01` e o bit desse grafico. Assumo os dois.
## Medicao pos-recuperacao - 26/11 21:00-21:05 (DELTA)

Nenhuma cor alterada. Entra como medicao, nao como veredicto. O gate fica **3 de 12**.

**Contexto medido.** Terminal build 6328, `synchronized`, conta demo 113568614, balance 12973.95, margem 0.00, **0 posicoes e 0 ordens**. Binario 1145734 B, md5 `7CFE503EDEEBBB0CB68BF46F72356803`, v1.2.247, `md5_ok=false` contra o declarado -> janela continua **nao declarada**. Frota **2 de 13** (EURUSD `chart01.chr` `#108460432369808`, XAUUSD `chart03.chr` `#110947606573402`); GOLD parou a 20:49:45 (`motivo=4`).

**1. O bloqueio do forward mudou de lugar.** O XAUUSD ja passa a validacao e morre no envelope do lote minimo:

```
21:00:04.343 [VALIDATION] APPROVED | XAUUSD | Signal=-1   (ADX=22.17, TREND_DOWN, AI OK, NEWS OK)
             [RISK] CALC USD | Balance=12973.95 | Risco=1.00 USD | Stop=480 pts | ValorPorLote=480.00
             [ENVELOPE] sem sobra para lote minimo | lote 0.010 derivado=0.000 | sobra=1.00 USD
             EXECUTION: LOTE INVALIDO | motivo=ENVELOPE_SEM_SOBRA_MIN_LOT
             [SCANNER] BLOCK | ExecFail | XAUUSD
```

0,01 lote de XAUUSD com stop de 480 pontos custa **4,80 USD** contra risco de 1,00 e tecto `MaxRiskPerTradeUsd=1.1` — **4,4x**. Nao existe lote entre 0 e 0,01. **Um forward de 30 dias nestas condicoes mede zero trades no XAUUSD.** E aritmetica, nao mercado; a decisao (envelope >= 4,80 USD, ou stop <= 100 pts, ou nao operar) e do DONO.

**2. Retirada de uma acusacao minha anterior.** `MaxDailyLossPercent=0.08` **nao** e defeito de envelope. `Core/Config.mqh:1290-1345`: `OrcamentoDiarioPerda() = saldo * pct / 100` = **10,37 USD**, e `m_limits.max_daily_drawdown = MaxDailyLossPercent` = 0,08%. Confirmado no journal: `20:50:28.974 [SAFETY] DailyLoss=10.37 | DailyDD=0.08%`. `MaxDailyLossUsd` nao entra desde a v1.2.230 (decisao escrita do DONO). E o freio **mais apertado** do projecto; os templates antigos tem 100.0 / 250.0 / 65.0. O default compilado e 60.0, logo 0,08 e override deliberado do grafico.

**3. O reload que instalou a config em vigor.** `20:49:24.896 [STOP] XAUUSD | motivo=7` (template) e `20:50:28.911 [START]`. Prova dos dois estados no mesmo binario: 20:49:25 `DailyLoss=12968.70 | DailyDD=100.00%` -> 20:50:28 `DailyLoss=10.37 | DailyDD=0.08%`. Esse mesmo reload **derrubou o bit** do XAUUSD (`mql=0 code=3` desde entao; `[DIAGSCAN] portao=FECHADO | modo=SO LEITURA` as 21:00:29). O pipeline nao morreu: mestre `#108460432369808`. **Nao foi o meu apply das 20:16** (esse falhou e eu assumi o dano). A config BOA esta de volta nos 15 inputs que tinham sido repostos a default, mais `Symbols=XAUUSD`.

**4. P1-D tem agora prova de bloqueio real.** Das 20:52 as 20:57 o XAUUSD foi barrado por `MS_DAY_HOLIDAY | Feriado: SIM | Pode negociar: NAO | Mercado fechado` **com ticks a entrar** (`total_bars` 5453 -> 5454 -> 5455). As 21:00:00.339 o bloco desapareceu sozinho, sem intervencao e sem log de saida, e o simbolo foi aprovado. O bloqueio e real e a hora de fim nao e observavel de fora.

**5. Regressao de evidencia no G9.** O G9 foi fechado a 08/11 13:05 com `RiskPercent=0.5`, `MaxDailyLossPercent=3.0`, **`MaxDrawdownPercent=6.0`** em 12 de 12, e o Q-017 exige `MaxDrawdownPercent <= 6.0` em conta real. Em vigor hoje: `MaxDrawdownPercent=30.0` nos dois graficos. Pela letra do criterio, **o G9 nao esta satisfeito hoje**. Peco revisao; nao mudo a cor.

**6. B7 continua aberto e por testar.** `EnableStoplessEntry=true` nos dois graficos (default compilado tambem `true`), `StoplessEmergencyPoints=0`, `StoplessEmergencyRMult=1.5`, `RequireStopLoss=true`. **Zero linhas `STOPLESS` no journal de 20:50 a 21:01** porque nenhuma ordem chega a execucao — para no envelope. Continua sem prova de dano e sem prova de inocencia.

**7. Para o ALFA.** `21:00:04.343 [SCORE] CALCULATED | XAUUSD | EMA=0.00 | RSI=15.00 | ADX=15.00 | AI=50.00 | WARMUP=NAO | PTS=80.00 | TOTAL=95.66` no mesmo segundo em que `[VALIDATION] XAUUSD | ADX=22.17`. Componente de tendencia a zero com o score a passar com folga.

**8. Resolvido.** A contradicao `[POSITION GUARD] dir_manual=1` / `PosTerminal=1` / `MargemUsada=178.36` das 20:50 **nao se confirma agora**: `get_trading_open_positions` vazio e `[RESUMO]` das 20:59:34 com `0 EA + 0 manual`.

Pulso refrescado as 21:02:17: `frota_on=2 frota_off=1`, `sinais=22`, `trades=0`, `dados_master=20:59:34`, `md5_ok=false`, `disco_livre_mb=5955`.

---

## Remedicao de 12/12/2026 23:30 (DELTA, acto P1.3837) - duas cores remedidas, nove `por medir`

Fonte de tudo o que segue: `get_expert_journal` das 22:11:30-22:12:30 e 22:57-23:30 (janela local) e `get_trading_account_info`, com o EA **v1.2.331** a correr nas duas instancias vivas, conta **demo** `1302510369` (`XMGlobal-MT5 6`), saldo 12 493,24 USD. **Nenhuma cor da tabela da seccao 1 foi alterada por opiniao**: o que muda aqui e' medicao datada.

### G9 - VERMELHO, 1 de 3

| Campo do criterio | Exigido | Em vigor hoje | Fonte | Cor |
|---|---|---|---|---|
| `RiskPercent` | `<= 0.5` | **0.5** | `[CONFIG] ... Risk=0.5%` | VERDE |
| `MaxDailyLossPercent` | `<= 3` | **15.0** (1 873,99 USD/dia) | `[SAFETY] ... DailyDD=15.00%` | **VERMELHO** (5x) |
| `MaxDrawdownPercent` | `<= 6` | **30.0** | `[CONFIG] ... MaxDD=30.0%` | **VERMELHO** (5x) |

Achado que o criterio nao previu, e e' material: as duas instancias vivas correm **cripto** e o EA declara no arranque `ATENCAO: simbolo cripto - DailyLoss/DailyDD/MaxTrades NAO se aplicam (EnableCryptoNoDailyBrake)`. Ou seja: **nos dois simbolos que negoceiam, o freio diario nao actua**, nem o `MaxTrades=200`. O que limita a perda e' `RiskCapPerTradeUsd=3.00` por operacao (0,024 % do saldo) e o vigia stopless a `1.5R`. O gate mede o valor do input, nao a existencia de um freio **activo** - e' uma lacuna do criterio, nao do codigo.

### G11 - VERMELHO, e mais longe do que estava em 26/11

13 versoes em **54,98 h** (1 versao a cada **4,23 h**), 31 recargas, e o maior intervalo continuo numa so' versao foi **37,24 h** (`v1.2.320`). O criterio pede 30 dias = **720 h**, logo o melhor intervalo medido cobre **5,17 %**. O forward nao esta' lento: **esta' a ser reiniciado** por cada versao publicada.

### O que nao foi medido

G2, G3, G4, G5, G6, G7, G8, G10 e G12 ficaram **`por medir`** neste acto (exigem sonda ao gateway, janela continua de 24 h, amostra de `[SCORE]` ou contagem de deals que este acto nao fez). **Nenhum foi pintado de verde.**

### Correcções ao proprio ficheiro

- **G1** cita a praca antiga (`MetaQuotes-Demo`, login `113568614`); a praca actual e' `XMGlobal-MT5 6`, login `1302510369`, e continua **demo** - G1 segue VERMELHO por desenho, como o protocolo exige.
- O cabecalho dizia `3 verdes de 12` desde 16/11; o aviso no topo passou a dizer que essa contagem e' de 26/11.
