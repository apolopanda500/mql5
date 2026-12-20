# REINICIO_TERMINAL — estado medido e checklist de religação

Documento operacional para o DONO reiniciar o terminal MetaTrader 5 **sem
perder a janela de 30 dias** do forward test.

- **Escrito por:** agente ALFA
- **Ultima medicao:** 12/11/2026 21:00 local (= 2026-11-13 02:00 no SERVIDOR)
- **Regra deste documento:** so entra aqui o que foi LIDO do disco ou do
  terminal. Nada foi presumido. Onde nao medi, esta escrito "nao medido".

---

## 0. LEIA ISTO PRIMEIRO — o binario mudou as 20:58:47

| Item | Declarado (`DECLARADO.json`) | Medido no disco agora | Divergente |
|---|---|---|---|
| bytes | 1046372 | **1051222** | sim (+4850 B) |
| MD5 | `5A6C1B9F04F1000D01B3888E33E307F5` | **`BEFB103DA64F0FC04AEED0F4349F3E7D`** | **SIM** |
| mtime | 12/11/2026 17:37:05 | **12/11/2026 20:58:47** | sim |

**O gate confirma, na sua propria medicao das 20:59:38:**

```
md5=BEFB103DA64F0FC04AEED0F4349F3E7D (declarado 5A6C1B9F..., divergente=True)
```

**O que aconteceu (medido, nao inferido):**

1. `XAU_AI_PRO.ex5` foi **RECOMPILADO as 20:58:47**.
2. As 20:58:48.063 o journal mostra `[AI] Client shutdown` em XAUUSD e, em
   seguida, **15 linhas `[START] XAU_AI_PRO v1.2.210`** entre 20:58:48.483 e
   20:58:50.583. Isto e a assinatura do MT5 a recarregar o EA em todos os
   graficos quando o `.ex5` e recompilado. **Nao foi o DONO a reiniciar nada.**
3. **O codigo-fonte NAO mudou:** `XAU_AI_PRO.mq5` = 113779 B, mtime
   12/11/2026 17:36:06; `Enterprise\VersionManager.mqh` = 236337 B, mtime
   17:36:06 — ambos anteriores ao binario declarado das 17:37:05.
4. O que mudou no binario e a **data de compilacao embutida**: o journal
   antigo dizia `[VERSION] v1.2.210 | Build=2026.11.12` e o novo diz
   `[VERSION] v1.2.210 | build 2026.11.13`. Essa string entra nos bytes e
   muda o MD5 mesmo com fonte identica.

**Consequencia honesta:** a *identidade declarada da janela* quebrou. A
*logica em execucao* nao mudou. Pela regra do `DECLARADO.json`
("qualquer um deles mudar durante a janela e um evento registado"), isto e um
**evento a registar**, nao um reinicio automatico da janela. **A decisao e do
DONO** (ver decisao D-1 no fim).

**O binario declarado nao existe mais no disco.** Varri toda a arvore `MQL5`
por `XAU_AI_PRO*.ex5`: 44 ficheiros, nenhum com 1046372 B nem com o MD5
declarado. Reverter por copia **nao e possivel** sem o git/backup externo.

---

## 1. O que ESTA a correr agora (medido as 21:00 local)

| Item | Valor |
|---|---|
| Conta | 113568614 @ MetaQuotes Ltd./MetaQuotes-Demo |
| Balance | 12728.17 USD |
| Equity | 12736.78 USD |
| Versao em memoria | v1.2.210, 15/15 simbolos com `[START]` as 20:58:48-50 |
| Permissao de negociacao | **15/15 `MQL_TRADE_ALLOWED=1`, veredicto=0** (lido dos 15 `[PERM]` do arranque) |
| Frota (sensor do EA) | 15/15 vivas, 0 obsoletas, 0 sem permissao |
| Perfil de graficos | `XAU_AI_PRO_FWD_15CH_ALFA` (`chart01..chart15.chr`) |
| Timeframe | H1 em todos os 15 |
| Modelos/IA | governanca `A1706B17...9DB9D`, `mudou=False` |
| Gateway IA | disponivel, 16 simbolos |
| Health | HEALTHY, gate=True |
| Disco C: | 9275 MB livres |

**Janela:** aberta `12/11/2026 21:01` (hora do SERVIDOR) → fecha
`12/12/2026 21:01` (servidor). Sao 30 dias. O dia do servidor vira as
**19:00 locais** (offset +5h).

**Os 15 simbolos, por chart:** chart01 XAUUSD, chart02 USDBRL, chart03 EURUSD,
chart04 USDCOP, chart05 USDCLP, chart06 USDJPY, chart07 USDSEK,
chart08 USDCZK, chart09 USDCHF, chart10 USDCAD, chart11 AUDUSD,
chart12 USDCNH, chart13 GBPUSD, chart14 USDSGD, chart15 NZDUSD.

**Posicoes abertas (3, as 21:00):**

| Ticket | Simbolo | Lado | Lote | Abertura | SL | TP | Swap | Flutuante |
|---|---|---|---|---|---|---|---|---|
| 11377642274 | AUDUSD | SELL | 0.13 | 0.68043 | 0.68523 | 0.66795 | -1.92 | **-1.95** |
| 11377687783 | GBPUSD | SELL | 0.13 | 1.32322 | 1.32802 | 1.31074 | -0.29 | **+3.64** |
| 11378867992 | USDCAD | BUY | 0.21 | 1.42553 | 1.42582 | 1.42718 | 0.00 | **+18.10** |

Flutuante total: **+19.79 USD**. Ordens pendentes: **zero**.
O USDCAD esta com a escada **TRAVADA: 1.00 USD garantidos** (lido do
`[RESUMO]`), ou seja ja passou dos 5.00 USD de armamento.

> **As 3 posicoes tem SL no servidor.** Um reinicio do terminal NAO as fecha e
> NAO as deixa sem protecao. Isto foi verificado por SL preenchido nos 3 casos.

**Cotacoes mortas no ultimo ciclo (medido 20:58:52-54):**

| Simbolo | Idade do ultimo tick |
|---|---|
| USDCLP | 23643 s |
| USDCOP | 21565 s |
| USDBRL | 10735 s |

Sao 3, nao 2. O `DECLARADO.json` regista 2 (USDCLP/USDCOP); o USDBRL passou a
stale depois. O EA bloqueia-os sozinho (`[TRADE BLOCK] COTACAO VELHA`), mas
**conta como 3 simbolos que nao contribuem para o G11**.

---

## 2. Tarefas agendadas (medido)

| Tarefa | Resultado | Ultimo inicio | Proximo |
|---|---|---|---|
| `XAU_AI_PRO Forward Gate` | 0 | 12/11/2026 19:39:57 | 13/11/2026 00:20:00 |
| `XAU_AI_PRO Forward Pulso` | 0 | 12/11/2026 20:57:02 | a cada 15 min |
| `XAU_AI_PRO_DonoRelatorio` | 0 | 11/11/2026 23:50:01 | 12/11/2026 23:50:00 |

As tres sobrevivem a um reinicio do terminal (sao tarefas do Windows, nao do
MT5). O que NAO sobrevive e o bit de negociacao (ver secao 3).

---

## 3. O que um reinicio do terminal DESTROI

**Um unico item: o bit "Permitir negociacao algoritmica" (F7 > Comum).**

Foi medido 5 vezes (P1.3595): **nenhuma ferramenta MCP o repoe.** Nem
`chart_add_expert`, nem `profile_apply`, nem `chart_apply_template`. Só a GUI.
Sem o bit, os 15 graficos ficam em **SO LEITURA**: o EA arranca, calcula,
escreve logs e *nao envia ordem nenhuma*.

Nao sobrevivem tambem, por serem estado de sessao: a ligacao ao gateway IA
volta sozinha em ~30 s, e o `session.csv` e recarregado pelo EA.

Sobrevivem: os graficos e os inputs (estao no perfil `XAU_AI_PRO_FWD_15CH_ALFA`),
as posicoes (estao no servidor), os ficheiros de estado em `EQUIPE\`.

---

## 4. CHECKLIST DE RELIGACAO (por ordem)

### Antes de fechar o terminal

1. Nada a fazer. **Nao** feche posicoes para "limpar": as 3 tem SL e o reinicio
   nao as afecta. Fechar a mao contamina a medicao.

### Depois de abrir o terminal

2. **Confirme o perfil.** Deve abrir `XAU_AI_PRO_FWD_15CH_ALFA` com 15
   graficos. Se abrir outro perfil, aplique-o pelo menu Perfis (isto NAO
   repoe o bit).
3. **LIGUE O BIT NOS 15 GRAFICOS.** Para cada grafico: `F7` > aba `Comum` >
   marcar **"Permitir negociacao algoritmica"** > OK. Sao 15 vezes. Um
   reinicio NAO o faz por si e nenhuma ferramenta deste ambiente o faz.
4. **Confirme o bit por medicao**, nao por olho. Duas provas independentes:
   - no journal, procure `[PERM]` e exija `MQL_TRADE_ALLOWED=1` nos 15;
   - no disco, `EQUIPE\...\permission_state_*.csv` deve ter 15 ficheiros com
     `mql=1 code=0`.
5. **Rode o pulso e leia a frota:**
   `powershell -NoProfile -ExecutionPolicy Bypass -File Tools\pulso-forward.ps1`
   Exija `frota_on=15`, `frota_off=0`, `alerta_frota=false`.
6. **Leia o alarme** `EQUIPE\_SYNC\ALERTA_FROTA.md`. A primeira linha tem de
   dizer `# OK: frota completa a negociar`. Se disser `# ALARME`, o passo 3
   falhou em algum grafico — o ficheiro diz quantos e a accao.
7. **Reancore a declaracao** (a janela NAO se move; isto so regista o evento):
   `Tools\declarar-forward.ps1 -Agente ALFA`
   seguido de `call Tools\forward-gate.cmd`.
8. **Exija `divergente=False`** no `EQUIPE\FORWARD\ultima_medicao.log`. Se
   continuar `True`, o `.ex5` foi recompilado outra vez — ver decisao D-1.
9. **Confirme que as 3 posicoes continuam la** com SL preenchido.

**Criterio de fecho:** passos 4, 5, 6 e 8 todos verdes. Se qualquer um falhar,
o terminal esta a correr mas **nao esta a medir** e os dias contam na mesma.

---

## 5. O que continua EM ABERTO (nao e problema de reinicio)

| # | Pendencia | Estado |
|---|---|---|
| P1.3595 | bit nao repoe por ferramenta; so GUI. Nada o restaura automaticamente | **ABERTA** — risco #1 |
| P1.3591 | decisao de nucleo: manter so regras de TP com a escada a proteger, ou repor fecho por dinheiro | **DONO decide** |
| P1.3570 | escada ARMADA nunca testemunhada em v1.2.210 (o USDCAD esta travado agora = 1a oportunidade real) | **ABERTA** |
| P1.3574 | USDCLP/USDCOP/USDBRL com cotacao morta | **ABERTA** |
| P1.3598 | fonte do P/L escolhida por string HH:MM:SS: pode escolher o master de ontem na viragem da meia-noite | **ABERTA**, criterio escrito |
| P1.3611 | dedup do stream (autor: DELTA) | registada por DELTA |
| — | PF ainda sem valor honesto: 14 fechos, **zero perdas** → `pf: null`. `pf_min=1.2` so mede depois da 1a perda | **espera dado** |
| — | commit/push de 47 ficheiros + ~120 novos de multiagentes | **so com ordem explicita do DONO** |

---

## 6. DECISOES QUE SO O DONO PODE TOMAR

**D-1 (urgente) — o binario das 20:58:47.**
Tres caminhos, com o custo de cada um:

- **(a) Re-declarar o binario novo** (`BEFB103D...`), registando que a fonte
  nao mudou e que so a data embutida mudou. *Custo:* a janela continua a
  contar; fica registado que houve recompilacao no dia 1. *Risco:* baixo, mas
  e preciso que o DONO aceite que o MD5 declarado muda a meio.
- **(b) Reverter para o binario declarado.** *Impossivel por copia local:* o
  ficheiro `5A6C1B9F...` nao existe em disco (44 `.ex5` varridos). So via
  git/backup externo, e depois seria preciso recompilar — o que **volta a
  mudar o MD5** pela data embutida. Este caminho nao fecha.
- **(c) Reiniciar os 30 dias.** *Custo:* perdem-se os 14 fechos e a janela
  reancora. Nao recomendado: a logica em execucao e a mesma.

**Recomendacao do ALFA: (a)**, com uma linha no `DECLARADO.json` a dizer
`motivo: recompilacao 20:58:47 sem alteracao de fonte; mudou apenas a data
de build embutida`. Nao executo isto sem a sua palavra.

**D-2 — o watcher do bit (P1.3595).** O alarme existe e dispara em 15 min
(`ALERTA_FROTA.md` + linha em `ALERTAS.log` quando o estado muda). **Nada
repoe o bit.** Recomendo: aceitar que o reinicio exige a GUI (nada a fazer) e
usar o alarme como aviso de que algo se desligou. A alternativa (um watcher
que reenvia o bit) esbarra na mesma limitacao: nenhuma API expoe o bit.

**D-3 — commit.** Ha 47 ficheiros modificados e ~120 novos de varios agentes.
O ALFA **nao declara autoria** do que nao escreveu e **nao commita** sem ordem
explicita.

---

## 7. Comandos uteis (todos dentro de `MQL5`)

```powershell
# medir o binario (bytes + MD5 + mtime) sem tocar nele
powershell -NoProfile -ExecutionPolicy Bypass -File Files\Temp\medir_ex5_2100.ps1

# pulso da frota (liga/desliga detectado, alarme em _SYNC)
powershell -NoProfile -ExecutionPolicy Bypass -File Tools\pulso-forward.ps1 -Verbo

# medicao do dia (o wrapper tem de ser chamado com call, nao com -File)
call Tools\forward-gate.cmd
```

Sinais a exigir no `ultima_medicao.log`:
`divergente=False` | `frota=15/15` | `gate=True` | `health=HEALTHY` |
`sem permissao no dia=0` | `1003=0`.

---

## 8. Ficheiros de referencia

| Ficheiro | Para que serve |
|---|---|
| `EQUIPE\FORWARD\DECLARADO.json` | identidade da janela (MD5, inputs, frota, datas) |
| `EQUIPE\FORWARD\FORWARD.md` | tabela dia-a-dia do forward |
| `EQUIPE\FORWARD\ultima_medicao.log` | ultima medicao do gate |
| `EQUIPE\FORWARD\medicao.jsonl` | historico append-only das medicoes |
| `EQUIPE\FORWARD\trades.jsonl` | G11 (trades deduplicados por deal) |
| `EQUIPE\_SYNC\ALERTA_FROTA.md` | **estado da frota em 1 ficheiro** |
| `EQUIPE\_SYNC\ALERTAS.log` | mudancas de estado da frota |
| `EQUIPE\MANDATO_ATIVO.json` | mandato: 30 dias, limite de perda diaria |
| `Tools\HANDOFF.md` | handoff tecnico entre agentes |
| `Tools\AGENT_COMMANDS.md` | manual operacional dos agentes |

Limite de perda diaria em vigor: **600.00 USD**, capado a 3% = **379.67 USD**.
