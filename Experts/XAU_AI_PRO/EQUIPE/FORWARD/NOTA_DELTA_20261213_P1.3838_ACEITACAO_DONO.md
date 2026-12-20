# NOTA DELTA - acto P1.3838 - a aceitacao do DONO sobre Q-243, Q-240 e Q-242

**Data do acto:** 13/12/2026, cerca de 01:00 (hora local do posto).
**Autor:** DELTA (Agente 2).
**Natureza:** acto de **registo**. Zero ficheiros de codigo tocados, zero builds, zero reloads, zero ordens, zero parametros de risco alterados.
**Ficheiros escritos por este acto:** `EQUIPE\IDS.md` (4 linhas), `EQUIPE\LOCK_CODIGO.md` (1 linha de tabela + 2 notas de cabecalho), esta nota, e uma seccao de remissao na `NOTA_DELTA_20261212_P1.3837_GATE_REMEDIDO.md`.
**Ficheiros deliberadamente NAO escritos:** `EQUIPE\AUTORIZACOES.md`, `EQUIPE\INBOX_DONO.md`, `EQUIPE\GATE_REAL.md` e toda a arvore de codigo. Ver seccao 7.

---

## 1. A instrucao que este acto transcreve

O DONO escreveu, no canal de conversa, em 13/12/2026 00:27 e reforcou as 01:00:

> **"Q-243 aceitar"**
> **"Q-240, Q-242 aceitar"**
> **"fechar tudo autorizado proximo e pronto"**

Traducao operacional, e a unica que este acto executa: **as tres perguntas fecham, aceitando-se o ESTADO ACTUAL do sistema.** Nao ha escolha de opcao (a)/(b)/(c), nao ha valor novo de percentagem, nao ha alteracao de codigo. A aceitacao e do dono; a transcricao e minha.

---

## 2. Quem tem autoridade para fechar uma `Q` (e porque sou apenas o escriba)

`EQUIPE\AUTORIZACOES.md`, medido neste turno (4 732 B, md5 `0297CDE092DF1274D8AFD99D02344A58`, mtime 22/11/2026 20:16:24, 65 LF / 0 CRLF), diz em duas linhas:

| Linha | Conteudo |
|---|---|
| L28 | `Alterar parametro de risco` -> **so o DONO** |
| L31 | `Fechar uma pergunta Q-nnn do dono` -> **so o DONO** (ALFA, DELTA e CMD = **nao**) |
| L4 | "Alteracoes exigem linha do DONO no `INBOX_DONO.md`" |

Logo, o DELTA **nao fecha nenhuma Q por autoridade propria**. O que este acto faz e transcrever, com data e palavras exactas, uma decisao que o DONO tomou por escrito. No `IDS.md` cada fecho fica atribuido ao DONO e nomeia o DELTA como escriba. Se o dono entender que a transcricao excedeu o que autorizou, o fecho reverte-se com uma linha dele.

---

## 3. Q-243 - FECHADA: aceita-se o estado actual, sem reescalar percentagens

**O que a Q-243 perguntava:** as percentagens afinadas para uma banca de 7 USD continuam a valer numa banca de 12 497 USD, e aceita-se que em cripto nao haja freio diario?

**O que o dono respondeu:** `aceitar`. Lido a letra: aceita **os dois** factos tal como estao.

**O que fica em vigor (medido, nao copiado do fonte):**

| Parametro | Valor em vigor | Fonte da medicao | Limite do G9 | Estado |
|---|---|---|---|---|
| `RiskPercent` | **0.50** | `[CONFIG] Risk=0.5%` | `<= 0.5` | **VERDE** |
| `MaxDailyLossPercent` | **15.0** (1 873,99 USD/dia) | `[SAFETY] DailyDD=15.00%` | `<= 3` | **VERMELHO (5x)** |
| `MaxDrawdownPercent` | **30.0** | `[CONFIG] MaxDD=30.0%` | `<= 6` | **VERMELHO (5x)** |
| Freio em cripto | **desligado** | `[SAFETY] EnableCryptoNoDailyBrake - DailyLoss/DailyDD/MaxTrades NAO se aplicam` | - | aceite |
| Travão real por operacao | **3.00 USD** | `RiskCapPerTradeUsd` | - | em vigor |

**Consequencia que a aceitacao NAO apaga:** os dois simbolos vivos (BTCUSD e ETHUSD) sao cripto, portanto o freio diario **nao actua**. O unico limite da perda continua a ser 3.00 USD por operacao (0.024 % do saldo) mais o vigia stopless a 1.5 R. A aceitacao torna isto **politica**, nao o torna seguro nem verde: G9 continua **VERMELHO 1 de 3** e o `GATE_REAL` continua a medir, nao a prometer.

**O que continua em divida:** se o dono quiser apertar, tem de dizer o numero. Nenhum valor foi tocado neste acto.

---

## 4. Q-240 - FECHADA: aceita-se a gravacao em dois ficheiros

**O que a Q-240 descrevia:** o mesmo trade fechado e gravado duas vezes, em `XAU_AI_PRO.db` (13 colunas, TradeLoggerSQLite) e em `XAU_AI_PRO_enterprise.db` (12 colunas, CDatabaseManager), e o segundo ficheiro nao e lido por ninguem; estatisticas do enterprise sao `return 0`.

**O dono respondeu:** `aceitar`. As tres saidas propostas ((a) unificar, (b) fazer as estatisticas lerem, (c) desligar `EnableDatabase`) **nao foram escolhidas**. Fica o estado como esta: dois ficheiros, o segundo inerte.

### 4.1 A MEDICAO DESTE TURNO AGRAVA A Q-240 (e o dono deve sabê-lo)

Este acto mediu o fecho real da posicao `2013747915`, que aconteceu **depois** do P1.3830 estar vivo:

| Medicao | Resultado |
|---|---|
| `XAU_AI_PRO.db` | **4 linhas** (era 3). Ultima: ticket `1097506266`, `profit 4.04`, `price_close 47948.05`, `sl 47594.15`, mtime **12/12 23:57:29** |
| `XAU_AI_PRO_enterprise.db` | **0 linhas** em `trades`, `ticks`, `decisions`, `errors`; mtime **12/12 22:00:49** = a hora de **criacao**, nunca reescrita |
| Journal no fecho (23:57:29.529) | `[SQLITE] historico gravado \| ticket=1097506266 \| base=MQL5\Files\XAU_AI_PRO.db` |
| Journal no fecho | **zero** linhas `[DATABASE]`, `[ENT]` ou equivalentes |

**Causa medida, nao suposta:** o `CDatabaseManager` **nao e chamado no caminho do fecho**. O `TradeLoggerSQLite` e o dono desse caminho. A base do enterprise abre no `OnInit` (o P1.3830 mediu `[DATABASE] Connected`), mas nada a escreve. Nao e um bug de `INSERT`: e ausencia de chamada. Isto torna a Q-240 mais precisa do que quando foi escrita - e a Q-242 mais grave do que a Q-242 dizia (ver seccao 5).

**O que fica aceite:** a duplicacao permanece no codigo como divida declarada, e o segundo ficheiro continua a custar disco sem servir ninguem.
**O que NAO fica provado:** que o `INSERT` do enterprise funcione. **Continua por provar**, porque nunca foi executado a serio.

---

## 5. Q-242 - FECHADA: aceitam-se as tabelas vazias e as estatisticas em stub

**O que a Q-242 descrevia:** tres das quatro tabelas do enterprise nunca recebem escrita (`ticks`, `decisions`, `errors`), e `GetTotalProfit` / `GetTotalTrades` / `GetWinRate` sao `return 0` sem um unico chamador.

**O dono respondeu:** `aceitar`. Nao se liga quem le, nao se remove o `CREATE TABLE` das tres tabelas mortas. Ficam como estao.

**Medicao deste turno, que confirma a Q-242 na totalidade:** das quatro tabelas, **quatro** tem 0 linhas - incluindo `trades`, que a Q-242 supunha poder chegar a ser diferente de zero. Com 4 posicoes fechadas hoje e uma delas fechada ja com o modulo novo vivo, o resultado e 0. Aceita-se assim mesmo, com a nota de que a dívida e maior do que estava escrita.

---

## 6. O que este acto encontrou de bom, e que nao e pergunta nenhuma

A mesma medicao que agrava a Q-240 prova que o mecanismo central do EA **funciona ponta-a-ponta**. A posicao `2013747915` (BTCUSD buy 0.01, magic 2026001, comentario `XAI_G1`):

| Fase | Prova medida |
|---|---|
| Entrada | aberta 01:25:00 do servidor, `price_open 47544.15`, **sem `stop_loss`** (a entrada sem stop e desenho declarado - Q-239 fechada em P1.3832) |
| Armadura | `[RESUMO] stop garantido: 0.50 USD acima da entrada \| stop=47594.15` - o stop ficou **50 pontos acima** da entrada, ou seja lucro travado |
| Saida | `close_reason: "Take profit"`, `close_price 47948.05`, **profit +4.04** |
| Registo | `[SQLITE] historico gravado` e `[STATISTICS] ... WIN \| 4.04` |

Ciclo do dia nas quatro entradas do magic 2026001: **-1.85, -1.16, -1.24, +4.04** = **-0.21 USD**. Saldo **12 493,24 -> 12 497,28**. Dia fechado do EA: `-0.21 de 100.00 USD (-0%)`, acerto historico **55.6 % (25W/20L)**.

Tambem medido e ficando registado sem correccao: `[AI] PISO | ficheiro=XAU_AI_PRO\ai_floor.txt | valor=30.00 (override) | input AIAuthorityMinScore=70.00 | delta=-40.00 | direcao=AFROUXA | MinAIConfidence=35.00`. A divida antiga do piso **esta viva e a afrouxar o filtro em 40 pontos**; nao foi tocada por este acto (seria input de risco).

---

## 7. Onde a autorizacao do dono NAO foi escrita - e porque

O dono falou no canal de conversa, nao no canal do projecto. A regra L4 da matriz exige **linha do DONO no `INBOX_DONO.md`** para alterar `AUTORIZACOES.md`. **Nao escrevi no `INBOX_DONO.md`**: esse ficheiro e o canal do dono, e escrever nele por ele seria falsificar a fonte. Estado medido neste turno, intocado:

| Ficheiro | Tamanho | md5 | mtime |
|---|---|---|---|
| `AUTORIZACOES.md` | 4 732 B | `0297CDE092DF1274D8AFD99D02344A58` | 22/11/2026 20:16:24 |
| `INBOX_DONO.md` | 169 411 B | `5C98C91E9AD436F3E6C4402073A57D3D` | 26/11/2026 23:16:42 |

**Se o dono quiser que a matriz mude** (por exemplo delegar no DELTA o fecho de `Q` de rotina, ou fixar por escrito os valores de risco), tem de escrever ele a linha no `INBOX_DONO.md`. A aceitacao de hoje **nao** muda a matriz: muda o estado das tres perguntas.

---

## 8. O que continua em divida depois desta aceitacao

1. **`INSERT` do enterprise por provar.** Nunca executou. A base esta inerte por ausencia de chamada (seccao 4.1).
2. **`ai_floor.txt` = 30.00 contra `AIAuthorityMinScore` = 70.00** - em vigor, `AFROUXA` 40 pontos.
3. **`MinAIConfidence` divergente** entre graficos (35 BTC / 35 ETH medidos agora - a divergencia antiga era 30/35).
4. **`copilot_token.txt` ausente** - journal: `COPILOT: poll PARADO | sem token valido` de 5 em 5 minutos nos dois graficos. E o input `CopilotHubToken` em claro no `.chr` continua por limpar.
5. **GATE_REAL 3 de 12**, com G9 = VERMELHO 1 de 3, G11 = VERMELHO e **9 gates por medir** (P1.3837).
6. **Forward a reiniciar**: `FORWARD.md` regenerado as 00:20:51 pelo `Tools\forward-gate.ps1` mostra o dia servidor 2026-12-13 com `MD5 ok = NAO` e o rodape **"VERMELHO: MD5 DIVERGENTE - o binario em disco NAO e o declarado"** (declarado v1.2.320 `FB69AC61...`). O proprio medidor automatico ja registou o efeito do reinicio de versoes. Falta a decisao de processo: **data de congelamento de versao**.
7. **Line endings mistos** em 117 fontes `.mq5`/`.mqh`.

---

## 9. O que este acto NAO fez

- Nao alterou nenhum limite, lote, alvo, stop, spread, preco, RR, confianca de IA, regra de entrada ou de saida.
- Nao tocou em `.mq5`, `.mqh`, `.mqproj` nem no `.ex5`: `XAU_AI_PRO.mq5` continua com mtime 22:56 e o `.ex5` com 1 353 324 B, mtime 23:25 (build do ALFA).
- Nao compilou, nao reanexou, nao provocou reload nenhum. A hora deste acto o forward seguia em **v1.2.331 / 1.531** nas duas instancias, com o `[START]` de 23:26:00.476 / 23:26:02.096.
- **Actualizacao posterior a este acto (medida as 01:42):** o ALFA entregou **P1.3835 + P1.3836** num build unico - **v1.2.332 / 1.532**, `.ex5` **1 354 036 B** md5 `FC6462A9035624ED56AE9F38EF9B5596`, `[START]` as 01:34, janela fechada as 01:40 (42 min fora do limite, declarado por ele no `LOCK_CODIGO.md`). As afirmacoes acima sobre o v1.2.331 valem para a hora deste acto (01:05) e ficaram desactualizadas 35 min depois, por mao do ALFA - nao por este acto.
- Nao colocou ordem, nao fechou posicao, nao fez commit nem push, nao publicou no CodeBase.
- Nao pintou G9 nem G11 de verde. A aceitacao do dono **nao e medicao**: o gate mede, nao promete (precedente D-207).
- Nao escreveu "10/10" em nenhum ponto: os 30 dias de forward em DEMO continuam por cumprir.
