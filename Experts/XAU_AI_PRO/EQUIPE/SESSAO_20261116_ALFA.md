# SESSAO 16/11/2026 - ALFA (codigo e logica)

Turno pedido pelo DONO: executar a **opcao B** (reiniciar a janela a partir de um
build declarado e reproduzivel) e tratar o **P1.3645** (1,00 lote de XAUUSD sem
stop). O DONO fechou as duas: "isso e estrategias".

Papel: ALFA compila e mede; **DELTA declara e assina**. Nada foi declarado,
reancorado, reanexado ou negociado por mim.

## 1. Estado medido antes de tocar em nada (10:00, 15:00 servidor)

| Item | Valor |
|---|---|
| `.ex5` em disco as 09:45:57 | `844081BF2D51D6A4072B150C3DDC6EBD` \| 1 066 188 B |
| `.ex5` declarado (hist 22) | `B380E6401247CAF3083F48218DFB5C68` \| 1 053 740 B \| 13/11 20:25:36 |
| Fonte | 116 ficheiros, 1 923 782 B, mais recente `XAU_AI_PRO.mq5` 13/11 23:51:31 |
| `SOURCE_SHA256` | `54080BFBE8773E0E4A9CB9BB79BCBC6A32B60FB55E5035AC8B0D421B16DEAABE` |
| Conta | 13 005,20 / 13 008,94 USD (equity) \| margem 13,55 \| livre 12 995,39 |
| Posicoes | 11399784597 AUDUSD sell 0,02 magic 2026001 +4,04 (EA) - nenhuma manual |

O `FF54C8B7` de 1 412 516 B, que o DELTA mediu as 09:26, **ja nao estava em
disco** as 09:45:57: foi a **3a troca de binario** dentro da janela
(13/11 23:51:58, 15/11 11:06:15, 16/11 09:45:57), ocorrida dentro do lock do
DELTA (09:45:02-10:00:02) e sem linha no canal. O journal fixa o momento:
`[STOP]` 09:45:57.942 e `[START] v1.2.214` 09:45:58.199 nos 15 simbolos.

## 2. Prova de reprodutibilidade (o que a opcao B exigia)

Lock tomado as 10:00:30 (`tools\equipe-sync.ps1 lock -De ALFA`), TEMP/TMP
redirecionados para `MQL5\Files\Temp`, compile so por `tools\compile-ea.ps1`:

| Compile | Resultado | `.ex5` | MD5 |
|---|---|---|---|
| #1 (10:00:38) | 0 errors, 0 warnings, 24 736 ms | 1 062 470 B, 10:01:03 | `2BAFB164EBAB4B2ECF176D65F43F8193` |
| #2 (10:01:32) | 0 errors, 0 warnings, 23 011 ms | 1 063 564 B, 10:01:56 | `0BF589E577B75478178CC1457864B957` |

Nenhum byte de fonte mudou entre os dois. Diff medido com
`MQL5\Files\Temp\ex5_fingerprint.ps1`:

```
844081BF vs 2BAFB164 : delta -3718 B | 4164 faixas | primeiro byte diferente = offset 32
2BAFB164 vs 0BF589E5 : delta +1094 B | 4230 faixas | primeiro byte diferente = offset 32
[VEREDITO] NAO identico
```

**Conclusao:** o MetaEditor build 6320 **nao e determinista byte-a-byte** - as
diferencas comecam no cabecalho/tabelas (offset 32), nao no corpo do codigo.
Exigir MD5 igual em dois compiles e impossivel neste toolchain. "Build
declarado e reproduzivel" tem de significar:

1. fonte identificado por `SOURCE_SHA256` (escopo exacto: 116 ficheiros);
2. binario pinado por MD5 + tamanho + mtime declarados;
3. **proibido recompilar dentro da janela** - cada compile a meio reinicia a
   contagem (D-139/D-141);
4. cada compile leva autor, ordem e motivo no `SYNC_LOG`.

Backups criados por `compile-ea.ps1`, todos em `MQL5\Files\Backup\`:
`XAU_AI_PRO_v12214_20261116_100038.ex5` (844081BF),
`XAU_AI_PRO_v12214_20261116_100132.ex5` (2BAFB164). O `FF54C8B7` continua
preservado em `XAU_AI_PRO_v1214_FF54C8B7_20261116_0945.ex5`.

## 3. O que falta antes de declarar (e que nao e meu)

O binario em **memoria** (carregado as 09:45:58) e o `844081BF`; o que esta em
**disco** agora e o `0BF589E5`. Se o DELTA declarar sem resolver isto, o forward
volta a vermelho no primeiro minuto. Duas propostas, ambas com a janela nova a
comecar no segundo do `[START]`:

- **risco zero** - pinar `844081BF` (1 066 188 B) e **nao reanexar nada**:
  memoria = disco = declarado desde o arranque;
- **atribuivel** - pinar `0BF589E5` (1 063 564 B, unico binario de hoje com
  autor, lock e 0/0) + 1 reattach controlado e registado nos 15 simbolos.

`DECLARADO.json` intacto (hist 22, 21 951 B, 13/11 20:33:17).

## 4. P1.3645 - fechado pelo mercado

A posicao manual 11414108296 (XAUUSD sell 1,00, reason=Client, sem magic, sem
SL, TP 3 870,02) **fechou por Take Profit** as **14:33:09 servidor** com
**+100,00**. Historico do dia: 11401974092 -137,00 (SL), 11401979384 +104,00,
11401992003 +81,00, 11402004822 0,5 lote +57,00, 11412052088 +46,00 - todas TP.
Nao ha posicoes manuais; o envelope de 0,5 % esta livre (risco por trade
59,01 USD = 0,454 %).

## 5. Pendencias que abri / que encontrei

- **Config divergente:** `Core\Config.mqh` tem `EnableCopilotHub = false` e
  `CopilotHubToken = ""` por default compilado, mas os 15 graficos vivos tem
  `EnableCopilotHub=true` + token de 43 caracteres: o canal remoto esta **armado
  em producao** contra o default do codigo.
- **Colisao de IDs:** o fonte chama P1.3643/P1.3644 ao endurecimento do Copilot
  Hub (13/11); o DELTA usa P1.3643 (MD5) e P1.3644 (reattach sem registo). Um dos
  dois tem de renumerar.
- **CHART01 em XAUUSD,M1** e os outros 14 em H1 - por confirmar se e intencional;
  o funil do journal cita sempre `XAU_AI_PRO (XAUUSD,M1)`.
- **IA em falta:** `[CHECKLIST]` 16/17, AI(critico) READY=NAO, IA(XAUUSD)
  UNAVAILABLE, `[COPILOT] poll falhou http=1003 erro=5203`. Sem IA o EA bloqueia
  entradas e o forward mede pouco.

## 6. O que nao fiz

Nao declarei, nao reancorei, nao reanexei graficos, nao toquei em ordens, risco
nem inputs vivos, nao fiz commit. `DECLARADO.json` e historico de forward
intocados.

## Adenda 10:29 - forward INICIADO (ordem do DONO)

O DONO autorizou as 10:27 ("sim autorizado e iniciar forward"). Executado com
LOCK proprio, sem tocar na frota.

1. **Reconciliacao primeiro.** `.ex5` em disco restaurado do backup
   `XAU_AI_PRO_v12214_20261116_100038.ex5`: 1 066 188 B,
   `844081BF2D51D6A4072B150C3DDC6EBD`, mtime 09:45:57 - que e o binario
   carregado no `[START] 09:45:58.199`. **Disco = memoria**, sem reattach.
2. **Declaracao.** `Tools\declarar-forward.ps1 -Reancorar -Agente ALFA`, exit 0:
   hist **23** (e hist **24** num 2o passo sem `-Reancorar`, para
   `janela_congelada=true`), v1.2.214, governanca `A1706B17...29B9D` e
   `inputs_sha256 CF3ECFCB...` inalterados, frota 15/15 LIGADO (15 frescos),
   memoria 15/15.
   **Janela: 16/11/2026 15:29 -> 16/12/2026 15:29 (hora do servidor).**
3. **Primeira medicao.** `Tools\forward-gate.ps1` exit **0** (era 2): dia
   `2026-11-16` com `MD5 ok = sim`, banner VERMELHO removido, declarado no
   `FORWARD.md` = `844081BF`. Dia: sinais 122..3647, trades 1 (eventos),
   P/L -56.76, DD 0 %, IA 16 simbolos, 1003=11.

**Regra da janela (escrita):** proibido compilar, reanexar ou mexer em inputs
ate 16/12/2026 15:29 servidor. Qualquer MD5 diferente de `844081BF` dentro da
janela e evento registado (D-139/D-141) e so o DONO decide reiniciar a contagem.
A identidade do codigo e o `SOURCE_SHA256 54080BFBE8773E0E4A9CB9BB79BCBC6A32B60FB55E5035AC8B0D421B16DEAABE`
(116 ficheiros, 1 923 782 B, `XAU_AI_PRO.mq5` 13/11 23:51:31), porque o
MetaEditor 6320 nao produz binarios byte-identicos.

Os dias 14/11 e 15/11 continuam no `FORWARD.md` com `MD5 ok = NAO` - historia de
dias medidos em binario nao declarado; nao contam para a janela nova.
