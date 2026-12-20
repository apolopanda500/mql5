# NOTA ALFA - 17/12/2026 14:35 - LEITURA DO JOURNAL, GATEWAY DE IA E IDENTIDADE DO FORWARD

Autor: ALFA (dono do codigo do EA). Zona: `Experts/XAU_AI_PRO/**`.
Janela de journal lida: 17/12/2026 12:00:00 -> 14:34:27 (local). 290 registos.
Conta: demo 1302510369 - XM Global Limited / XMGlobal-MT5 6 - saldo 12439.12 USD.
Instancias: BTCUSD M15 e ETHUSD M15, magic 2026001, build v1.2.336.

**Regra cumprida:** nenhum numero abaixo foi inferido. Cada linha traz valor + hora + origem
(journal do expert, journal do terminal, `prediction_*.json`, `schtasks`, `compile-ea.ps1`,
`gateway-start.ps1`). Nenhum input de risco, lote, SL, TP, spread, RR, confianca de IA ou regra
de entrada/saida foi alterado nesta janela.

---

## 1. DEFEITO MEDIDO E CORRIGIDO NESTA JANELA: O GATEWAY DE IA ESTAVA MORTO E NADA O RELIGAVA

Sequencia medida, na ordem em que o journal a publicou:

| Hora | Linha (fonte) | Leitura |
|---|---|---|
| 14:22:41.087 | `[AI] GATEWAY | TRANSPORTE 1001 | http://127.0.0.1:9027/api/ai/predict?... | ligacao fechada sem resposta | ms=2016 | corpo=0B` (BTCUSD) | nenhum byte de resposta |
| 14:27:42.207 | idem, ETHUSD | mesma falha |
| 14:22:45.260 | `[REFRESC] ciclo | escritos=0 iguais=0 falhas=2 | porta=9027 | token=presente (68 caracteres) | 8906 ms` | o token existe; o servico e que nao responde |
| 14:25:55.000 / 14:29:04.746 | mesmos `falhas=2` | 3 ciclos consecutivos sem escrita |
| 14:22:41.087 | `[AI] PREDICAO VENCIDA (ficheiro local) | BTCUSD | AGE=31740s > LIMIT=900s | mtime=2026.12.17 05:33:41` | fallback local tambem vencido |
| 14:22:46.147 | `[CHECKLIST] 16/17 passed | falhas: AI(critico) | READY(sem falha critica)=NAO` | consequencia, nao causa |

**CAUSA RAIZ, medida fora do EA:** a tarefa agendada que mantem o servico vivo **nao existe**
neste terminal.

```
schtasks /query /tn XAU_AI_PRO_GatewayKeepalive
ERRO: O sistema nao pode encontrar o arquivo especificado.
```

O `gateway-start.ps1` (projecto) documenta que essa tarefa devia correr a cada 5 minutos. Sem ela,
o processo Python caiu por volta das **05:33** (ultima escrita de previsao) e ficou 9 horas em baixo:
duas instancias a falhar em cada ciclo, 106 falhas acumuladas.

**CORRECAO APLICADA (operacional, sem tocar em codigo):** executado o proprio script do projecto

```
powershell -NoProfile -ExecutionPolicy Bypass -File EQUIPE\tools\gateway-start.ps1
OK: gateway a responder na porta 9027 (pid 3256, modo LEITURA).
```

Confirmacao pelo lado do EA, **sem reattach e sem intervencao manual** (14:33:44.273):

```
[AI] GATEWAY RECUPERADO | ETHUSD | M15 | falhas=106 | cego=656s | resposta=1274B | sem intervencao
[AI] AUTORIDADE RECUSADA | ETHUSD | ai=1 | score=40.20 | piso=70.00 | decisao=SEM SINAL
[AI] AUTORIDADE RECUSADA | BTCUSD | ai=1 | score=39.20 | piso=70.00 | decisao=TECNICO
```

Confirmacao ponta-a-ponta pelo pipeline (`Files\Data\prediction_BTCUSD.json`):

```
mtime 17/12/2026 14:35:15  (era 17/12/2026 05:33:41)  | 1497 B
{"ok":true,"available":true, ... "signal":"NEUTRAL","confidence":38.9,
 "edge_mean":0.058921,"folds_positivos":5,"folds_total":5,
 "model":"MULTI_CRYPTO - BTCUSD 5M","inference_ms":140.96}
```

`GET /api/health` responde **401** sem token: e o fail-closed correcto do gateway, nao defeito.

**O QUE ISSO VALE PARA O FORWARD:** 656 s cego + 106 falhas + 9 h sem previsao nova reprovam o
criterio *"disponibilidade de IA >= 95% dos polls"* (PROTOCOLO_CICLO_10_10, regra 10) para o dia
17/12. Enquanto a tarefa agendada nao existir, o defeito **repete em cada queda do processo**.

---

## 2. FUNIL DO DIA: ZERO TRADES, COM MOTIVO PUBLICADO (guardas a funcionar)

`[SCANNER] RESUMO | visitas_simbolo=120 | sinais=1 | trades=0 | JaNegociado=119 ExecFail=1` (14:23:45, BTCUSD).

| Simbolo | Bloqueio | Numero medido | Veredicto |
|---|---|---|---|
| BTCUSD | CostGate | `custo 2.40 US$ = 57.7% do alvo (4.16 US$) e 85.7% do risco (2.80 US$) | spread=3000.0 pts | lote=0.080` | recusa CORRECTA: custo acima do limite de risco 40% |
| ETHUSD | SimulationEngine | `SIMULACAO BLOQUEADA | Prob=0.35 | RR_sim=1.49` (piso 0.45) | recusa CORRECTA: EP_R negativo |
| ambos | JaNegociado | 119 de 120 visitas | latch por vela a funcionar |

Nenhum bloqueio sem motivo no journal nesta janela: o criterio *"zero bloqueio sem motivo
publicado"* esta satisfeito no periodo lido. Dia fechado do EA: **-2.86 USD**, 1 entrada,
0 posicoes, 0 ordens.

Nota de estrategia (nao e defeito de codigo): `acerto=31.1% (32W/71L hist)` no `[RESUMO]`.
Com RR ~1.5 isso e expectancia negativa: e o tema conhecido dos documentos de 22/10
("modelos sem edge medido"), nao um bug desta janela.

---

## 3. COMPILACAO MEDIDA (fonte intacta)

```
[BACKUP] XAU_AI_PRO_v12336_20261217_143531.ex5 (1364836 B) MD5 657AD16974E39FB63350344CDC579B0B
[COMPILE] Result: 0 errors, 0 warnings, 31812 ms elapsed, cpu='X64 Regular'
[EX5] 1364802 B | 17/12 14:36:03 | MD5 4B6E31FCBD312A447495950C6B530338
```

**Nenhuma linha de codigo foi alterada nesta janela.** O `.mq5` e o mesmo que gerou o build das
20:50:48 de 16/12; o binario saiu de outro MD5 porque, como o protocolo ja registou (§5.4), o
`.ex5` **nao e reprodutivel** por MD5 entre duas compilacoes do mesmo fonte.

---

## 4. FORWARD: A IDENTIDADE JA ESTAVA DIVERGENTE ANTES DESTA JANELA

`EQUIPE/FORWARD/FORWARD.md` declara:

```
Declarado: v1.2.320 MD5 FB69AC6105BA6E1C9A4338703F4F5FDC (1314884 B)
VERMELHO: MD5 DIVERGENTE. O binario em disco NAO e o declarado. Pela regra D-139/D-141 os 30 dias voltam a zero.
```

Medido antes de eu compilar (backup automatico do `compile-ea.ps1`): o binario em disco era
**657AD16974E39FB63350344CDC579B0B, 1364836 B, build v1.2.336**. Portanto a divergencia do
FORWARD **existe desde a subida de versao para 1.2.32x/1.2.33x** e nao foi criada por esta nota.
Somando a isso o dia sem IA (item 1), a janela de 30 dias tem duas reprovacoes medidas hoje.

---

## 5. DEFEITO DE JOURNAL ENCONTRADO E **NAO** APLICADO (proposta pronta, exige janela declarada)

Classe do §6 do AGENTS.md: *linha que afirma mais do que mediu*.

```
14:22:41.087 [AI] LOAD | SYMBOL=BTCUSD | ROOT=LOCAL | FILE=Data\prediction_BTCUSD.json
14:22:41.087 [AI] PREDICAO VENCIDA (ficheiro local) | BTCUSD | AGE=31740s > LIMIT=900s
14:22:48.192 [AI] SEM MODELO | BTCUSD | IA nao opina: tecnico decide | Signal=1
```

O ficheiro **existia** (1493 B, modelo real): o que faltava era **precisao fresca**. A condicao no
codigo e `AISemPrevisao()`, que cobre TRES causas (available=false, ficheiro ausente, previsao
vencida) e publica-as todas com o mesmo rotulo. Patch proposto, **so texto**, em
`AI/AIEngine.mqh` (bloco de `GetCombinedSignal`, ramo `AIFallbackToTechNoPrediction`):

```mql5
PrintFormat("[AI] SEM PREDICAO FRESCA | %s | estado=%s | modelo=%s | IA nao opina: tecnico decide | Signal=%d",
            symbol,
            (AI_Signal == "" ? "sem leitura" : AI_Signal),
            (AI_ModelVersion == "" ? "sem modelo declarado" : AI_ModelVersion),
            tech);
```

Nada mais muda: a condicao, o throttle `ai_tech_nopred_<symbol>` (3600 s), o valor devolvido e
todas as guardas ficam iguais. **Nao foi aplicado** porque muda o fonte sem janela de versao
declarada e sem reattach: pelo PROTOCOLO §8/§10 isso obriga a nova versao nas SEIS fontes de
identidade e a reanexar os graficos, e o forward tem de ser re-declarado de qualquer forma
(item 4). Fica pronto para a proxima janela, junto com o bump v1.2.337 / 1.537.

---

## 6. PENDENCIAS MEDIDAS QUE FICAM ABERTAS

1. **Tarefa `XAU_AI_PRO_GatewayKeepalive` inexistente** (medido acima). Sem ela o gateway volta a
   cair e a IA volta a desaparecer. Criar a tarefa e acao de sistema: **so o dono**.
2. **Identidade do FORWARD divergente** (declarado v1.2.320 / MD5 FB69AC... vs disco v1.2.336).
   Decidir: re-declarar a versao vigente e reiniciar a contagem, ou republicar o binario declarado.
3. **Copilot sem token** (`14:22:37.966 [COPILOT] canal | token=ausente ... efetivo=NAO`) - por
   desenho, nenhum poll sai da maquina. Nao e defeito.
4. **`[EVENT] REPETIR | posse do lock caiu antes de escrever | FORWARD_TEST_START | ETHUSD |
   tentativa=1/3 | contention=1`** (14:22:38.780) - o retry resolveu; fica registado como
   contencao de lock entre as duas instancias, nao como perda de marcador.
5. **`[GATE] latch restaurado | ETHUSD | vela=02:15 | idade=61658s | expirados=1`** - o latch de
   17 h do BTCUSD expirou e o do ETHUSD foi re-semeado: comportamento previsto
   (`GATE_STATE_MAX_AGE=172800`).
6. **`[RESUMO] acerto=31.1% (32W/71L)`** - tema de estrategia/modelo, nao desta correcao.

---

## 7. DECISAO DO DONO (17/12/2026 15:08): NADA AGENDADO NO WINDOWS

Pedido verbatim: *"eu nao quero mais nada programado no windows"*.
Consequencia: a **tarefa `XAU_AI_PRO_GatewayKeepalive` NAO sera criada**. Nenhuma tarefa agendada,
servico do Windows, tarefa de logon ou `Register-ScheduledTask` sera registado por este agente.

**Medido (somente leitura) no estado atual:**

```
Get-ScheduledTask -TaskName 'XAU_AI_PRO_*'        -> 0 tarefas
tarefas relacionadas (XAU|XAI|MT5|Gateway)        -> 0
python em execucao                                -> pid 3256, arrancado 17/12 14:33:12 (manual)
```

Ou seja: **hoje nao existe nenhuma automacao Windows deste projecto** e assim fica.

### O que isso obriga no desenho (sem agendador)

1. **O gateway passa a ser um servico de sessao, ligado a mao.** Arranque:
   `EQUIPE\tools\gateway-start.ps1` (ou o `.cmd` do projecto). Sem nada agendado, se o processo
   cair ou a maquina reiniciar, a IA fica OFF ate o dono voltar a ligar. A janela de hoje e a
   prova: 05:33 -> 14:33 sem IA (656 s cego, 106 falhas) e o EA continuou a decidir sozinho.
2. **O EA nao depende da IA para operar** - e isto ja esta medido no codigo: com
   `EnableAutonomousMode=true`, `AIGateRequired()` devolve false (`AI/AIEngine.mqh`), e em
   `GetCombinedSignal` o ramo `AIFallbackToTechNoPrediction && AISemPrevisao()` entrega a decisao
   ao tecnico. Foi exactamente o que o journal mostrou com o gateway morto: sinais gerados,
   `[VALIDATION] APPROVED`, e o funil a parar so no custo/simulacao.
3. **O criterio "disponibilidade de IA >= 95% dos polls" deixa de ser alcancavel por construcao.**
   Sem agendador, a disponibilidade mede o tempo em que o dono manteve o gateway ligado, nao a
   saude do EA. Este criterio tem de ser renegociado pelo DONO (regra 10 do protocolo: o numero e
   dele) antes de a janela de 30 dias voltar a contar. **Nao foi alterado nenhum criterio** - fica
   como pergunta aberta.
4. **`[CHECKLIST] 16/17 | falhas: AI(critico) | READY(sem falha critica)=NAO`** passa a ser o
   estado normal quando a IA esta desligada. Classificar a IA como item CRITICO de um EA que foi
   desenhado para decidir sem ela e uma afirmacao a mais do que a medicao: o item deveria ser
   critico apenas quando `AIGateRequired()` for verdadeiro. **Patch proposto, nao aplicado**
   (`Monitoring/ProductionChecklist.mqh`, severidade do item AI) - exige janela de versao como o
   patch do item 5.

### Alternativas que NAO usam o agendador do Windows (decisao do dono, nenhuma aplicada)

| Opcao | Como | Custo |
|---|---|---|
| A. Manual (estado atual) | dono liga o gateway quando comeca a sessao | IA OFF quando esquece/cai |
| B. Auto-arranque pelo proprio MT5 | `Services/` MQL5 a chamar `ShellExecuteW` por `#import` (`experts_dll_allowed=true`) | codigo novo, DLL, e continua a ser "programado" |
| C. Gateway dentro do EA | porta a inferencia para MQL5 | inviavel: o modelo e `.pkl` Python |

Enquanto o dono nao escolher, fica a **A**: nada agendado, gateway ligado a mao, EA a decidir sem IA.

