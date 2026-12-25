# NOTA ALFA / DELTA — 25/12/2026 — R27 — CANAL COPILOT ARMADO SEM CREDENCIAL

Item escolhido pelo dono: o ruído recorrente do Copilot.

## 1. O estado medido antes

`secrets.d` **não existe** (`Arquivo não encontrado`) e o input
`CopilotHubToken` está vazio, mas o canal estava **armado** nos dois gráficos:

```
chart01 (BTCUSD) EnableCopilotHub=true
chart02 (ETHUSD) EnableCopilotHub=true
chart03 (GOLD)   EnableCopilotHub=false
```

Resultado no journal: a cada ciclo, por instância,

```
COPILOT: poll PARADO | sem token valido: input com 0 caracteres e ficheiro
MQL5\Files\XAU_AI_PRO\secrets.d\copilot_token.txt ausente ou ilegivel |
o canal so consulta a fila com token de 8+ caracteres
```

Ou seja: um canal **anunciado como ligado** (`input EnableCopilotHub=SIM`) que não
pode puxar nada, a repetir o motivo indefinidamente. É a mesma família do P1.3786
e do P1.3785 — uma linha que afirma mais do que mede.

## 2. O que foi feito

`EnableCopilotHub` passa a `false` nos gráficos onde estava `true` (chart01 e
chart02; o chart03 já estava `false` e foi deixado como estava). Patch literal
dos `.chr` (UTF-16LE, 1 ocorrência por ficheiro, contada antes e depois), com o
caminho declarado no `HANDOFF`: `profile_add` de temporário (`XAI_R27_TMP`) →
patch → `profile_apply` do `XAI_FWD_20261213_PRESNAP` → `profile_delete`.
Backup dos `.chr` em `Files\Backup\XAI_R27_20261225\`.

## 3. Por que isto não é "esconder" nada

- O canal **nunca autenticou**: sem token de 8+ caracteres não sai um único
  `WebRequest`. Nada de funcional foi perdido.
- A linha de arranque continua a dizer a **verdade completa** sobre a ausência do
  token — o que muda é que deixa de prometer um canal ligado:

```
[COPILOT] canal | input EnableCopilotHub=NAO | token=ausente | origem=sem token
valido: input com 0 caracteres e ficheiro ... ausente ou ilegivel |
efetivo=NAO (input desligado: nada e puxado) | acoes=BUY,SELL,AI_ENTRY,CLOSE_ALL,PING,STATUS
```

- O `COPILOT: poll PARADO` **não pode** voltar a sair: `CopilotHubPoll()`
  (XAU_AI_PRO.mq5:3369) devolve `false` na primeira linha do corpo,
  `if(!EnableCopilotHub) return(false);` (3371-3374), antes do teste de token e
  antes de qualquer impressão.
- Direção: **diminui** superfície. O canal aceita `BUY, SELL, AI_ENTRY,
  CLOSE_ALL, PING, STATUS` — desligá-lo retira um caminho de comando remoto que
  não tinha credencial, incluindo `CLOSE_ALL`. Nenhuma guarda de risco foi
  tocada e nenhum limite, lote, alvo, SL/TP, spread, RR ou confiança de IA mudou.

## 4. O que fica pendente (decisão do dono)

Para ter o Copilot de volta são precisos **dois** passos, nesta ordem:

1. criar `MQL5\Files\XAU_AI_PRO\secrets.d\copilot_token.txt` com uma linha de
   8+ caracteres (pasta privada, listada no `.gitignore`; o segredo é do dono e
   o agente não inventa credencial);
2. repor `EnableCopilotHub=true` nos gráficos desejados.

Enquanto o ficheiro não existir, ligar o input reproduz o mesmo ruído — e agora
o journal diria `input EnableCopilotHub=SIM | efetivo=NAO`, sem ambiguidade.

## 5. Efeito medido

```
16:12:40.980 [COPILOT] canal | input EnableCopilotHub=NAO | ... | efetivo=NAO (input desligado: nada e puxado)
16:12:41.425 [COPILOT] canal | ... GOLD
16:12:41.425 [COPILOT] canal | ... ETHUSD
```

Conta no mesmo instante: 12 429,03 USD, 0 posições, 0 ordens.
