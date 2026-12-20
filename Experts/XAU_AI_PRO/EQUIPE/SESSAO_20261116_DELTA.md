# SESSAO 16/11/2026 - DELTA (turno de retomada)

> Regra que governa este ficheiro: onde houver numero, ha hora e origem. O que
> nao foi medido diz-se que nao foi medido.

## 0. Escopo do turno

Retomar o turno DELTA: ler o jornal, medir o estado vivo, registar. **Nao**
compilei, **nao** reancorei a declaracao, **nao** reanexei graficos, **nao** toquei
em ordens nem em parametros de risco.

## 1. Jornal lido (para o proximo agente nao repetir)

| Fonte | Estado lido |
|---|---|
| `Tools/HANDOFF.md` | 11 183 B, estado de 13/11 00:33 + anexo ALFA 05:25 |
| `Docs/STATUS_ATUAL.md` | 17 787 B, inclui anexo "Instalacao 1.2.191 concluida pelo CMD" |
| `EQUIPE/BRIEFING_ATUAL.md` | 2 198 B, gerado 09/11 18:53 (desactualizado) |
| `EQUIPE/FORWARD/FORWARD.md` | 4 002 B, 16/11 00:20, **VERMELHO por MD5** |
| `EQUIPE/FORWARD/medicao.jsonl` | 58 linhas, 16/11 00:20:09 |
| `EQUIPE/FORWARD/ultima_medicao.log` | 869 B, 16/11 00:20:12 |
| `EQUIPE/_SYNC/ALERTA_FROTA.md` | 258 B, 16/11 09:27:02, 15/15 a negociar |
| `EQUIPE/LOCK.md` | LIVRE desde 13/11 20:36 (DELTA) |
| `EQUIPE/MANDATO_ATIVO.json` | D-095 ATIVO, ZERO_INTERRUPCOES, GATE 3/11 |
| `EQUIPE/FORWARD/DECLARADO.json` | hist 22, ultima 13/11 20:33:15, B380E640 |
| `EQUIPE/SYNC_LOG.md` | 101 549 B / 316 linhas, ultima escrita 13/11 20:35 |
| `EQUIPE/SESSAO_20261113_DELTA.md` | 38 663 B, 19 secoes (§19.5 = o desvio de 13/11) |
| `EQUIPE/DECISOES.md` | 711 663 B / 210 linhas, **termina a 10/11 10:33** |
| `EQUIPE/INBOX_DONO.md`, `INBOX_AGENTE_3.md`, `QUADRO_ESTADO.md` (05/11), `RELATORIOS/20261115.md` | lidos |

Nao existe nenhum ficheiro chamado "jornal". O jornal da equipa e a arvore
`EQUIPE/` mais os journals do terminal e do EA.

## 2. Estado medido (16/11 09:26-09:31 local / 14:26-14:31 servidor)

| Item | Valor medido |
|---|---|
| Conta | 113568614 MetaQuotes-Demo, demo hedging, `read_only=false` |
| Saldo / equity | 12 905,20 / 12 534,18 USD |
| Margem / livre | 3 884,57 / 8 649,61 USD |
| Build / ping | 6320 / 218,9 ms, ligacao `synchronized` |
| `experts_trade_allowed` | true (bit do terminal LIGADO) |
| Disco livre | 1 274 MB |
| Frota | 15/15 graficos com bit de negociacao, 15/15 `[START] v1.2.214` |
| Cotacao morta | 0 na sonda de 09:30 (era 2 em 13/11: USDCLP, USDCOP) |
| Governanca | A1706B17...29B9D, 8 `meta.json`, **inalterada** |
| `inputs_sha256` | CF3ECFCB...4738, **inalterado** |
| Gateway 9011 | respondeu (`[AI] GATEWAY disponivel=true` nos 15) |

Posicoes abertas (2):

| Ticket | Simbolo | Lado | Lote | Magic | SL | TP | P/L |
|---|---|---|---|---|---|---|---|
| 11399784597 | AUDUSD | sell | 0,02 | 2026001 `XAU_AI_PRO` | 0,68051 | 0,67151 | **+4,28** |
| 11414108296 | XAUUSD | sell | **1,00** | **ausente** | **0,00** | 3 870,02 | **-375,00** |

## 3. O achado que manda em tudo: a janela mede um binario nao declarado

| Lado | Versao | MD5 | Bytes | mtime |
|---|---|---|---|---|
| `DECLARADO.json` (13/11 20:33) | v1.2.214 | `B380E6401247CAF3083F48218DFB5C68` | 1 053 740 | 13/11 20:25:36 |
| Disco e memoria (medido 16/11 09:28) | v1.2.214 | `FF54C8B7039892BEB6821589085DBB3C` | **1 412 516** | **15/11 11:06:15** |

E nao e uma troca, sao **duas**, ambas dentro da janela:

| Quando (mtime do .ex5) | MD5 | Bytes | Fonte do dado |
|---|---|---|---|
| 13/11 23:51:58 | `8CBF3C5C61F3182CBB4FC97AE02DF0BC` | 1 067 256 | `medicao.jsonl` 14/11 00:21 |
| 15/11 11:06:15 | `FF54C8B7...` | 1 412 516 | `medicao.jsonl` 16/11 00:20 |

O que **nao** mudou: a governanca dos modelos e os 15 inputs criticos
(`CF3ECFCB...`), medidos com `Tools/declarar-forward.ps1 -Simular` as 09:30 —
simulacao, nada escrito.

O 15/11 nao tem fonte que o justifique: nenhum `.mq5`/`.mqh` foi escrito depois
de **13/11 23:51:31** (`XAU_AI_PRO.mq5` 121 173 B; `Core/Config.mqh` 13/11
23:31:26). Mesmo codigo, binario **34 % maior** (1 067 256 → 1 412 516). Isso
e assinatura de compile noutro modo (por exemplo sem optimizacao), nao de
correcao de codigo.

## 4. Porque nao re-declarei hoje

O precedente e meu: 13/11 19:00 reancorei `DECLARADO.json` para `3CCEBC86` e
depois para `B380E640`, com `-Simular` antes e backup, **porque o compile tinha
ordem do DONO** ("esta ultima por ordem do DONO e registada na declaracao").

Hoje nao ha autor nem ordem registada. Re-declarar agora faria o registo
afirmar um evento que eu nao sei atribuir — e, pior, transformaria um desvio
nao registado em estado legitimo. A regra D-139/D-141 diz o que diz: binario
diferente do declarado → os 30 dias voltam a zero. Quem decide entre (A)
re-declarar e manter a ancora, (B) reiniciar a janela a partir de um build
declarado e reproduzivel, ou (C) manter o vermelho e parar a contagem e o DONO.
Item aberto em `INBOX_DONO.md`.

## 5. Reattach massivo de 15/11 sem uma linha no canal

Medido no journal do terminal:

- 15/11 **10:55:43 → 11:02:13**: `expert XAU_AI_PRO (X,H1) removed` + `loaded
  successfully` nos 15 simbolos, um a um (USDCLP, USDCOP, EURUSD, XAUUSD,
  USDBRL, USDJPY, USDSEK, USDCZK, USDCHF, USDCAD, AUDUSD, USDCNH, GBPUSD,
  USDSGD, NZDUSD), com `[SISTEMA] EA finalizado (reason=5)` no inicio e
  `reason=1` pelo meio;
- 15/11 **11:06:28.382 → .491**: os 15 `[START] XAU_AI_PRO v1.2.214` no mesmo
  segundo — recarga do `.ex5` recompilado as **11:06:15**.

O `SYNC_LOG.md` nao tem uma unica linha depois de 13/11 20:35 e o `LOCK.md`
nao foi tomado. Ou seja: houve reattach e compile em producao a meio da janela
**sem registo**. E o P1.3644.

## 6. Posicao XAUUSD 1,00 sem stop (P1.3645)

Sequencia, medida no journal do terminal:

| Hora local | Linha |
|---|---|
| 09:24:50.496 | notification `[SISTEMA] EA finalizado (reason=3)` |
| 09:24:52.940 → 53.163 | `market sell 1 XAUUSD`, deal #11173631589 a 3 871,02, ordem #11414108296 |
| 09:25:08.968 | `modify ... sl: 0.00, tp: 0.00 -> sl: 0.00, tp: 3870.02` |
| 09:25:09 | aceite, `done` em 221,8 ms |
| 09:25:16 | `[SAUDE] Falha detectada ... Status: ERROR` |

`reason=Client`, sem magic, sem `comment`: nao foi o EA. O SL nunca foi posto.
Com 1,00 lote de XAUUSD a 3 871,02 e sem stop, **nao ha limite de perda definido
pelo sistema** — quem fecha e o DONO.

Consequencia provavel e **nao medida** (hipotese, a confirmar no proximo
`[ENVELOPE]`/`[RESUMO]`): com `MaxTotalRiskPercent=0.5` o envelope e ~64 USD e
esta posicao, sem SL, nao e contabilizavel pelo guard de exposicao manual — pode
consumir o envelope inteiro e bloquear entradas do EA. Fica como hipotese ate
haver uma linha medida.

## 7. P1 deste turno

- **P1.3643** — binario mudou 2x dentro da janela (13/11 23:51:58, 15/11
  11:06:15) sem re-declaracao. FORWARD vermelho.
- **P1.3644** — reattach 15/11 10:55-11:02 + compile 11:06:15 sem linha no
  `SYNC_LOG` e sem LOCK.
- **P1.3645** — posicao XAUUSD 1,00, sem SL, `reason=Client`, 388 USD de
  margem, aberta 46 s depois do EA ser finalizado.
- Herdados e nao fechados: P1.3633/P1.3635 (tkinter, 10 pontos de teste, sem
  xfail), P1.3634 (duas copias do EA), P1.3636 (instalador provado por hash e
  nao instalado), P1.3595 (bit de negociacao), P1.3620 (`fonte_sha256`),
  P1.3630 (`/api/universal`), P1.3639 (dois atores na mesma conta).

## 8. O que este turno NAO fez

Nenhum compile, nenhum reattach, nenhuma alteracao de input, nenhuma ordem,
nenhuma re-declaracao, nenhum `git add`/commit/push. So leitura, medicao e
append no canal (9 linhas em `SYNC_LOG.md`, com backup automatico
`SYNC_LOG.20261116_093054.bak`).

---

## §9 Opcao B do DONO - execucao e ratificacao (16/11/2026 10:29-10:47)

O DONO respondeu B a Q-179: reiniciar a janela a partir de um build declarado e
reproduzivel. O ALFA executou as 10:29:10 e 10:29:28 (historico 22->24) e o DELTA
ratificou as 10:33:14 (historico 25) **sem mover a ancora**, pela regra D-178.

| Campo | Valor medido |
|---|---|
| `declarado_por` / `declarado_em` | DELTA / 16/11/2026 10:33 |
| `md5` | `844081BF2D51D6A4072B150C3DDC6EBD` |
| `ex5_bytes` / `ex5_mtime` | 1 066 188 / 16/11/2026 09:45:57 |
| `janela_inicio_servidor` | 16/11/2026 15:29 (local 10:29, offset MEDIDO 5 h) |
| `janela_fim` | 16/12/2026 15:29 (servidor) |
| `janela_congelada` | true |
| `versao_em_memoria` | 15/15 |
| `frota_ligada_no_declaro` | 15 |
| `governanca_sha256` | `A1706B17...29B9D` (8 meta.json, inalterada) |
| `inputs_sha256` | `CF3ECFCB...4738` (inalterado) |
| `historico_declaracoes` | 25 registos |
| ficheiro | 23 848 B, mtime 16/11/2026 10:33:16 |

Escolha do binario: **opcao (a), risco zero**. O disco as 10:32 tinha o
`844081BF` de 09:45:57 e a memoria tinha 15/15 `[START]` v1.2.214 entre
09:45:58.199 e 09:45:59.390 - o mesmo binario. Nao houve reattach nenhum, o que
importa porque um reattach reinicia os guardas de perda diaria.

## §10 O que "reproduzivel" passa a significar (prova do ALFA)

Dois compiles limpos do mesmo fonte congelado (via `tools\compile-ea.ps1`, 0/0):

| compile | MD5 | bytes | ms |
|---|---|---|---|
| #1 | `2BAFB164...` | 1 062 470 | 24 736 |
| #2 | `0BF589E5...` | 1 063 564 | 23 011 |

4 164 e depois 4 230 faixas de diferenca, primeiro byte diferente sempre no
offset 32. O MetaEditor build 6320 nao e byte-deterministico: exigir MD5 igual
em dois compiles e impossivel. A regra que substitui isso esta registada no
`SYNC_LOG.md` de hoje: fonte por `SOURCE_SHA256` + binario pinado (MD5+tamanho+
mtime) + proibicao de recompilar dentro da janela + autor e ordem no canal antes
de cada compile.

## §11 Gateway 9011 - estava DOWN, voltou em MODO LEITURA

Medido as 10:33:49 pelo `dono-mandato.ps1 relatorio`: DOWN. Reiniciado as 10:36
com `tools\gateway-start.ps1`: pid 15468, a responder, 6 flags de execucao a 0.
Sem o gateway o EA cai no piso sem IA (45,0) e os 30 dias mediam pouco.

Relatorio do DONO depois disso: `GATE 3/11 | forward 4/30 | gateway OK |
binario BATEM`.

## §12 P1 abertos hoje pelo DELTA

- **P1.3646** - `dono-mandato.ps1` conta o forward pelo numero de ficheiros em
  `RELATORIOS/*.md`, nao pelos dias do G11: dizia "3 de 30, inicio 2026-11-11"
  com a janela ja reancorada em 16/11, e passou a "4 de 30" so porque nasceu
  mais um relatorio.
- **P1.3647** - `-Simular` do `declarar-forward.ps1` imprime
  `janela_congelada=false`; o ficheiro real grava `true`.
- **P1.3648** - contagem de ficheiros-fonte divergente entre agentes (115 no
  fingerprint do DELTA, 116 no do ALFA) com o mesmo `XAU_AI_PRO.mq5` inalterado.

## §13 O que este turno NAO fez

- Nao recompilou nada (proibido dentro da janela; e o binario declarado e o que
  ja estava em disco e em memoria).
- Nao tocou em graficos, inputs, conta, ordens, parametros de risco nem guardas.
- Nao escreveu em `DECISOES.md` (fica para o proximo turno: o ficheiro ja tem
  um CR=81 pre-existente que o `check` acusa).
- Nao fez commit nem push (nao autorizado nesta sessao).

## 14 Adenda 10:52 - o que a §13 dizia que faltava, ja foi feito

A §13 fechou com "Nao escreveu em `DECISOES.md` (fica para o proximo turno)".
Este e o proximo turno, e ficou feito:

- **D-186 escrita** em `DECISOES.md` (717 233 B, CR=0, LF=10 051). Define
  "build declarado e reproduzivel" em quatro partes: fonte por SHA256, binario
  por MD5+tamanho+mtime, proibicao de recompilar dentro da janela, e compile
  fora da janela so com autor+ordem no canal antes e re-declaracao com o MD5
  novo. Inclui a lista do que a decisao **nao** autoriza.
- **CR=81 corrigido**: `DECISOES.md` passou a LF puro. A conversao foi feita em
  ISO-8859-1 (lido e reescrito como latin1, nao como UTF-8) para nao corromper
  acentos. Backup do original exacto antes de tocar:
  `MQL5\Files\Backup\DECISOES_20261116_preLF.md` (711 663 B).
- **`check` passou a `CANAL INTEGRO :: 0 problemas`** - era a unica falha.
- **`IDS.md` voltou a ser escrito** com `D-186` e `Q-180`. Fica registado que
  `D-179`..`D-185` e `Q-179` nao tem linha propria (lacuna pre-existente, P1);
  nao foram backfilled para nao inventar datas de registo.

O que continua exactamente como estava: nada foi compilado, nenhum grafico
tocado, nenhuma ordem enviada, nenhum parametro de risco ou guarda alterado, e
a conta real continua bloqueada.
