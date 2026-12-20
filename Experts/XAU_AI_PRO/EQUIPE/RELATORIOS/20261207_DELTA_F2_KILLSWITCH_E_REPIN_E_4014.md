# DELTA F2 — kill switch medido, re-pin v1.2.272, diagnostico do erro 4014

Data: 07/12/2026 (local, UTC-3) · Terminal: D0E8209F77C8CF37AD8BF550E51FF075 · Conta: 391773676 XM Global (REAL, hedging)
Agente: DELTA (o terminal partilha com o agente ALFA; este acto e do DELTA - ver errata P1.3742 em `EQUIPE/IDS.md`) · Acto: Q-212 · Nenhuma ordem enviada, nenhum ficheiro de risco tocado, nenhum commit/push.

---

## 1. (A) KILL SWITCH F2.1 — MEDIDO E FECHADO

Ficheiro-sinal: `MQL5\Files\XAU_AI_PRO\KILL_SWITCH.flag`. Gate unico: `Core/KillSwitch.mqh` → `CKillSwitch::Verificar()` chamado em `XAU_AI_PRO.mq5:2322` (OnTick, primeiro statement util) e `:3426` (OnTimer), **antes** de `CTradeGate::Evaluate`.

### 1.1 Transicoes observadas no journal do EA (fonte `XAU_AI_PRO (BTCUSD,H1)`)

```
09:03:38.014  [KILL SWITCH] ARMADO | ficheiro=XAU_AI_PRO\KILL_SWITCH.flag | origem=MANUAL | fechar_tudo=SIM | entradas BLOQUEADAS (apagar o ficheiro para rearmar)
09:04:41.431  [KILL SWITCH] REARMADO | ficheiro=XAU_AI_PRO\KILL_SWITCH.flag | estado=LIVRE | entradas LIBERTADAS
09:05:43.616  [KILL SWITCH] estado no arranque | LIVRE (sem XAU_AI_PRO\KILL_SWITCH.flag)
09:06:05.908  [KILL SWITCH] ARMADO | ficheiro=XAU_AI_PRO\KILL_SWITCH.flag | origem=MANUAL | fechar_tudo=NAO | entradas BLOQUEADAS (apagar o ficheiro para rearmar)
09:09:34.234  [KILL SWITCH] REARMADO | ficheiro=XAU_AI_PRO\KILL_SWITCH.flag | estado=LIVRE | entradas LIBERTADAS
09:11:17.244  [KILL SWITCH] ARMADO | ficheiro=XAU_AI_PRO\KILL_SWITCH.flag | origem=MANUAL | fechar_tudo=SIM | entradas BLOQUEADAS (apagar o ficheiro para rearmar)
09:12:13.414  [KILL SWITCH] REARMADO | ficheiro=XAU_AI_PRO\KILL_SWITCH.flag | estado=LIVRE | entradas LIBERTADAS
```

Cobertura: as duas variantes semanticas do parser (`fechar_tudo=SIM` e `fechar_tudo=NAO`), o arranque a quente (deinit=2 por recompilacao) e o rearranque. `KILL_SWITCH.flag` confirmado AUSENTE no fim (`dir /b`) → estado de producao e LIVRE/ARMADILHA-LIVRE, entradas desbloqueadas.

Nota de medicao: o parser faz `StringToUpper` + `StringFind` por `FECHAR`/`CLOSE` em TODO o texto. O 1o ficheiro dizia literalmente "Sem FECHAR e sem CLOSE" e por isso publicou `fechar_tudo=SIM` — comportamento correcto face ao codigo, mas armadilha de operacao: o ficheiro-sinal nunca deve conter essas palavras quando se quer parar sem fechar.

### 1.2 Prova de bloqueio de entradas

| Janela | Linhas | FUNIL | SIGNAL | SCANNER | TRADE | VALIDATION |
|---|---|---|---|---|---|---|
| BASE 09:04:30–09:06:04 (livre) | — | — | 1 (`[SIGNAL]`) | 1 (`BLOCK NoSignal`) | 0 | 0 |
| ARMADO 09:06:06–09:11:59 | 7 | 1 | 0 | 1 (so o `RESUMO` das 09:09:34, ja depois de outro agente apagar o ficheiro) | 0 | 0 |
| ARMADO 09:06:06–09:06:14 (inicio) | 10 | 0 | 0 | 0 | 0 | 0 |

O silencio de sinal e estrutural, nao probabilistico: o `return` do kill switch precede `CTradeGate::Evaluate`, portanto com ficheiro presente nao ha scanner, sinal, validacao nem execucao.

### 1.3 Fecho de posicoes

`fechar_tudo=SIM` foi publicado 2x com 0 posicoes abertas (verificado por MCP antes e depois: 0 positions, 0 orders). Nao houve linha `POSICAO FECHADA` nem `FALHA AO FECHAR` — nada a fechar. **O ramo de fecho com posicao real continua NAO exercitado** (implicaria ordem real); fica registado como tal, nao como fechado.

---

## 2. (B) RE-PIN DO DECLARADO + RE-BASELINE DO ALARME DE FROTA

### 2.1 Identidade declarada (`EQUIPE\FORWARD\DECLARADO.json`, evento #53)

| Campo | Valor medido |
|---|---|
| ea_version_string | v1.2.272 |
| md5 (.ex5, observacao) | 1F9B7801F5175C523375BAE6AC5159D5 |
| ex5_bytes | 1 206 668 |
| fonte (SHA256, 166 865 B) | 8B89FBC156F318C6CC62553F1D5B9953923F6D957DCD61F7E65FBB009E65F183 |
| arvore_sha256 | E7B459E8DC84198356830E87050C600EF33509133F236BE6BA5000573080FCB2 |
| arvore_ficheiros | 116 |
| property_version | 1.472 |
| inputs_sha256 | EC49AE0B4BA5AD347A2521BF456E22F8505EAFDF0CD9DD38DBB6F98E6A9C3220 (47 parametros) |
| conta | 391773676 @ XM Global Limited / XMGlobal-MT5 14 |
| janela forward | 05/12/2026 19:49 → 04/01/2027 19:49 (servidor) — **NAO movida** |
| frota_ligada_no_declarado | 1 |

Antes: v1.2.265 / 72FEB3FB, frota 11, conta DEMO 113568614 (`MetaQuotes-Demo`).
Depois: v1.2.272 / 1F9B7801, frota 1, conta REAL 391773676 (XM).

Dois passos foram necessarios: `Tools\declarar-forward.ps1` preserva os campos de identidade do JSON anterior, logo nao os recalcula; a actualizacao veio de `Files\XAU_AI_PRO\scripts\declarar_identidade.py --declarar --motivo`. Sem `-Forcar` (D-168 respeitado); o portao da frota passou por o criterio ser `ligados -eq ficheiros` e existir 1/1 vivo.

Verificacao final: `declarar_identidade.py --check` →
`IDENTIDADE CONFERE: arvore, ficheiros, versao e parametros batem com o declarado`.

### 2.2 Alarme de frota re-baselinado

`Tools\pulso-forward.ps1 -Verbo`:

```
2026-12-07 09:15:26 | NORMALIZADO frota_on=1/1 - o bit voltou e a frota negocia outra vez.
{"md5_ok":true,"md5":"1F9B7801F5175C523375BAE6AC5159D5","bytes":1206668,"gov_ok":true,
 "frota_on":1,"frota_off":0,"sinais":0,"trades":2,"dados_resumo":"09:09:34",
 "dados_master":"09:10:44","disco_livre_mb":10164,"alerta_frota":false,"frota_esperada":1}
```

`frota_esperada` deixou de ser 11 e passou a derivar do declarado (1). Unico `permission_state` fresco: BTCUSD (161 B, 09:12:43). Perfil vivo `XAI_TMP_D226` tem apenas `chart01.chr` — coerente com um unico grafico BTCUSD H1.

---

## 3. (C) ERRO 4014 DO COPILOT — DIAGNOSTICADO, NAO E FALHA DE PRODUCAO

Linha reportada:

```
2026.12.07 09:11:15.706  Core 1  2026.09.01 18:22:00
COPILOT: poll falhou | http=-1 | erro=4014 | nivel_backoff=8 | 401=token nao bate | 4060=URL fora da allowlist WebRequest do terminal
```

O prefixo `Core 1` e o timestamp `2026.09.01 18:22:00` identificam a origem: **journal do Strategy Tester**, nao o EA em producao. Prova recolhida no journal do tester (mesmo `Core 1`, mesma execucao, hora real 09:10:26–09:10:45):

```
2026.09.01 00:00:00  [NEWS] Calendario indisponivel no Strategy Tester (erro 4014 ERR_FUNCTION_NOT_ALLOWED) - filtro de noticias em fail-open
2026.09.01 00:00:00  [AI] GATEWAY falhou | erro=4014 | http://127.0.0.1:9027/api/ai/predict?symbol=BTCUSD&timeframe=H1 | NAO PERMITIDO (URL fora da lista, ou checkbox 'Allow WebRequest' desligado)
2026.09.01 00:00:30  COPILOT: poll falhou | http=-1 | erro=4014 | nivel_backoff=1 | ...
2026.09.01 00:12:00  COPILOT: poll falhou | http=-1 | erro=4014 | nivel_backoff=7 | ...
2026.09.01 00:22:00 (e seguintes, de 10 em 10 min)  ... nivel_backoff=8 ...
```

Conclusao: `4014` = `ERR_FUNCTION_NOT_ALLOWED`. O EA ja o descodifica correctamente nas mensagens `[NEWS]` e `[AI] GATEWAY`; so a linha do `[COPILOT]` tem legenda incompleta (401 e 4060). **`WebRequest` e proibido no Strategy Tester**, logo toda a chamada devolve `-1` + `4014` — independentemente de token, allowlist ou rede. Nao ha defeito no canal em producao.

Contraprova no journal de producao (08:00–09:30, mesma janela): zero falhas. Linhas `COPILOT: canal OK | http=200` as 08:29:29.126, 08:34:18.736, 09:01:28.946 e 09:06:14.027; `[COPILOT] canal | ligado=SIM | token=presente(32)` as 08:31:08, 08:33:47, 08:55:02, 08:55:58 e 09:05:43.

### Recomendacao (nao aplicada nesta sessao)

1. Curto-circuito no `MQL_TESTER`: nao chamar `WebRequest` do COPILOT (nem o gateway de IA local) quando `MQLInfoInteger(MQL_TESTER) != 0`; registar uma unica linha `[COPILOT] desactivado no Strategy Tester` no arranque. Beneficio medido: elimina ~1 linha/10 min de tempo simulado e o ciclo perdido ate `nivel_backoff=8`.
2. Acrescentar `4014=ERR_FUNCTION_NOT_ALLOWED (proibido no Strategy Tester)` a legenda da linha `[COPILOT]` (`XAU_AI_PRO.mq5:2165`).
3. Nao fazer bump de versao so por isto: aplicar na proxima versao com motivo funcional, para nao obrigar a nova re-pinagem (custo de governanca ja pago hoje).

---

## 4. ESTADO DO GATE F2

| Item | Estado | Evidencia |
|---|---|---|
| F2.1 kill switch | **FECHADO (sem posicao)** | 7 transicoes + prova de bloqueio; ramo de fecho com posicao real por exercitar |
| F2.2 idempotencia de entrada | ABERTO | exige duas instancias/sinais a disputar a mesma vela |
| F2.4 recusa com motivo | PARCIAL | `conta sem margem` provada (retcode 10019 'No money', 80 lotes BTCUSD; margem 1 lote = 47.70 USD) |
| F2.6 duplicacao de ordem | ABERTO | exige ordem real repetida + verificacao de ticket unico |
| F2.7 reconciliacao com posicao | ABERTO | exige posicao aberta e reinicio do EA a meio |
| F2.10 congelamento de risco | FECHADO (por hash) | bloco de 30 inputs: SHA256 `5DF0EF2A12994AB670C064BB961B82320D24383408C76A72776E4A97DA77A6A3` |

F2.6 e F2.7 implicam ordens reais: so com instrucao explicita do DONO (simbolo, lado, volume) e com `TradeSymbolAllowlist=BTCUSD` e risco actual (1 lote ≈ 47.70 USD de margem, saldo 6.88 / equity 9.49) a operacao minima ja excede o razoavel sem decisao humana.

---

## 5. RISCOS OPERACIONAIS OBSERVADOS

1. **Compilacao concorrente:** as 09:05:42.993 o EA fez `[STOP] motivo=2` e as 09:05:43.234 arrancou `v1.2.272` — outro processo substituiu o binario v1.2.271 desta sessao. O `.ex5` mudou v1.2.266→272 em poucas horas.
2. **Segundo agente no mesmo working tree:** um cliente MCP de `127.0.0.1` leu o `KILL_SWITCH.flag` as 09:09:24 e apagou-o as 09:09:32, gerando `REARMADO` a meio do teste. Coordenacao obrigatoria via `EQUIPE\LOCK.md`.
3. **`declarar-forward.ps1` nao recalcula identidade:** exige sempre o par com `declarar_identidade.py`; caso contrario o JSON fica com hash de .ex5 novo e arvore antiga.
4. **Ficheiro-sinal e prosa:** qualquer texto com `FECHAR`/`CLOSE` arma o fecho total. Documentar aos operadores.

---

## 6. Ficheiros tocados neste acto

- `EQUIPE/FORWARD/DECLARADO.json` — re-pin (evento #53).
- `EQUIPE/RELATORIOS/20261207_DELTA_F2_KILLSWITCH_E_REPIN_E_4014.md` — este relatorio.
- `EQUIPE/LOCK.md` — registo do acto Q-212.
- Nenhum ficheiro de codigo, nenhum input de risco, nenhuma ordem, nenhum `git commit`/`push`.
