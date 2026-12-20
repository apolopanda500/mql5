# RELATORIO DE ACTO - DESTRAVE DO FORWARD

**Autor:** DELTA
**Data:** 30/11/2026, 09:41 -> 09:56 (hora local, servidor = local + 5 h)
**Ordem do DONO:** "eu dono ueero destravar e deixar forwared radonado agora" (09:41 local)
**Decisao:** D-226 em `EQUIPE\DECISOES.md`

---

## 1. Resultado em uma linha

Forward destravado e a medir: **v1.2.247 declarado** (MD5 `7CFE503EDEEBBB0CB68BF46F72356803`),
**frota 13/13 com o bit de negociacao LIGADO**, `md5_ok=true`, `alerta_frota=false`,
linha de 30/11 escrita em `FORWARD.md`. **A janela dos 30 dias nao se moveu.**

---

## 2. As tres travas que existiam

| # | Trava | Medicao antes | Estado |
|---|---|---|---|
| 1 | MD5 divergente (D-139/D-141) | declarado v1.2.214 / `844081BF...` / 1066188 B vs disco+memoria v1.2.247 / `7CFE503E...` / 1145734 B | RESOLVIDA (re-declaracao por script) |
| 2 | Frota incompleta | 4/13 frescos na sonda; 28/32 no portao do script | RESOLVIDA (13/13) |
| 3 | Denominador contaminado | 32 `permission_state_*.csv` de contas antigas (BTCUSD, ETHUSD, Nvidia com bit=0) bloqueavam o portao para sempre | RESOLVIDA (perfil `XAI_FROTA13` com os 13 declarados) |

---

## 3. Facto novo: o bit por grafico e destravavel SEM a GUI

O `P1.3595` dizia que o bit de negociacao por grafico so se repunha com
`F7 > Comum > Permitir negociacao algoritmica`, 15 cliques a mao. **Nao e verdade
neste terminal.** Foi medido o seguinte:

1. `chart_open` + `chart_apply_template` cria o grafico com `<expert> expertmode=0`.
   O template guardado de um grafico que negociava (`expertmode=5`) **nao** transporta
   a autorizacao: os 7 graficos novos nasceram com `bit=0 cod=3`.
2. Editar o `.chr` com os graficos **abertos** nao serve: ao aplicar outro perfil, o
   terminal regrava o ficheiro com o valor **em memoria**. Medido as 09:46:37: os 7
   ficheiros editados voltaram a `expertmode=0`.
3. A sequencia que funciona:
   - `profile_apply` de **outro** perfil (fecha os graficos e grava o estado em disco);
   - editar `<expert> expertmode=5` nos `.chr` **com os graficos fechados**;
   - `profile_apply` do perfil alvo (carrega do disco).
   Resultado: **13/13 com `bit=1 cod=0`** em menos de 60 s, sem um unico clique.

`expertmode=5` e o valor que os 6 graficos que ja negociavam tinham no ficheiro;
`expertmode=0` e o que o terminal escreve nos graficos novos.

---

## 4. Frota: perfil XAI_FROTA13

Criado `MQL5\Profiles\Charts\XAI_FROTA13` com os 13 simbolos declarados
(AUDUSD, EURUSD, GBPUSD, NZDUSD, USDBRL, USDCAD, USDCHF, USDCNH, USDCZK, USDJPY,
USDSEK, USDSGD, XAUUSD) e usado como `-PerfilCharts` na declaracao.

Sem isso, `declarar-forward.ps1` cai no denominador de 32 ficheiros e o portao
`$ligados -eq $ficheiros` nunca fecha, por causa de simbolos de contas que ja
sairam do terminal (BTCUSD, ETHUSD, Nvidia: `bit=0 cod=3`, sondas de 24/11).

---

## 5. Declaracao (por script, nunca a mao)

```
Tools\declarar-forward.ps1 -PerfilCharts XAI_FROTA13 -Agente DELTA -Motivo "..."
-> exit 0
```

| Campo | Valor |
|---|---|
| versao | v1.2.247 |
| md5 | 7CFE503EDEEBBB0CB68BF46F72356803 |
| ex5_bytes | 1145734 |
| fonte_sha256 | DFF3DA9980EF46BC5660F58A221A580D2B1D325C7AFEE6B881D4158C2FF67ABB (124990 B) |
| governanca_sha256 | D218247B752F2B86655608E84C51328633F098DB333259ACD414884A2AFCB352 (8 meta.json) |
| inputs_sha256 | 54E89CE2F0487022A0AD46DE2AB42D93FB75CA17C46DB90E31CA710A71066969 |
| frota_ligada_no_declarado | 13 |
| versao_em_memoria | 13/13 |
| historico_declaracoes | 29 entradas |

**A janela nao se moveu:** ancora `16/11/2026 19:00` (servidor) -> `16/12/2026 19:00`
(servidor), `janela_congelada=true`. A re-declaracao e o **evento** registado no
historico, nao um reinicio dos 30 dias. Os dias ja medidos nao se perdem.

---

## 6. Medicao imediata (provas)

`Tools\pulso-forward.ps1 -Verbo` (09:50:16):

```json
{"t":"2026-11-30 09:50:16","md5_ok":true,"md5":"7CFE503EDEEBBB0CB68BF46F72356803",
 "bytes":1145734,"gov_ok":true,"frota_on":14,"frota_off":0,"sinais":0,"trades":0,
 "dados_resumo":"09:47:47","dados_master":"09:48:25","disco_livre_mb":7708,
 "alerta_frota":false,"frota_esperada":13}
```

`Tools\forward-gate.ps1` -> exit 0:

```
OK forward: 2026-11-30 | sinais=118 | trades=0(eventos) | IA=16 simbolos | 1003=1
```

Linha publicada em `EQUIPE\FORWARD\FORWARD.md`:
`| 2026-11-30 | 2 | ... 09:50:37 | sim | sim | 14/14 | v1.2.247 | ... | IA 16 | ... |`

Cadeia de IA ponta-a-ponta em todos os 13 simbolos (jornal, 09:47:16-09:47:18):
`[AI] GATEWAY | <SYM> | M5 | ~1077 bytes | disponivel=true` seguido de
`[AI] PYTHON | <SYM> | BUY/SELL/NEUTRAL | SCORE=...`.

---

## 7. Nao alterado

- Nenhum input de risco (`RiskPercent`, `MaxDailyLossPercent`, `MaxDrawdownPercent`,
  `MaxRiskPerTradeUsd`, `MaxTotalRiskPercent` intactos).
- Nenhuma fonte `.mq5`/`.mqh` tocada e **nenhuma recompilacao** (D-186: o binario
  fixa-se por MD5+tamanho+mtime; recompilar dentro da janela e um evento).
- Nenhuma ordem enviada, modificada ou fechada.

---

## 8. Trava que resta - precisa de decisao do DONO

Existe uma **posicao MANUAL** em XAUUSD:

| ticket | tipo | volume | abertura | preco | TP | P/L |
|---|---|---|---|---|---|---|
| 11649400325 | buy | 0.05 | 14:39:55 (servidor) | 3652.45 | 3654.60 | -3.20 |

Sem `magic` e sem `comment` -> o EA classifica-a como manual e o
`[POSITION GUARD]` recusa novas entradas em XAUUSD
(`EnableManualExposureGuard=true`):

```
[POSITION GUARD] XAUUSD | posicao MANUAL aberta no mesmo simbolo | nova entrada recusada
| dir_manual=1 | desligue EnableManualExposureGuard para ignorar
```

Enquanto ela existir, o forward mede **12 simbolos efectivos em XAUUSD**. Nao foi
fechada: fechar posicao exige ordem explicita do DONO.

---

## 9. Pendencias menores (nao bloqueiam a medicao)

1. `MCPServerToken` vazio -> `[MCP] nao arrancou | token com 0 caracteres, minimo 8`.
2. Inferencia fria do gateway ~10 959 ms vs `AIRequestTimeoutMs=15000`: a primeira
   chamada em serie estoura e sai `[AI] INDISPONIVEL | MOTIVO=tempo_limite_do_servidor`
   (quente = 165 ms). Proposta: 30000 ms ou pre-aquecer o modelo no arranque.
3. Varias instancias disputam o pipeline (`[PIPELINE] STANDBY`) - por desenho, so
   uma e dona. Nao e erro.
4. `[TRADE BLOCK] COTACAO VELHA (timer) | USDBRL | idade=229641s` - simbolo sem tick;
   o EA bloqueia correctamente (P1.3593). O sensor do USDBRL fica velho por desenho.
5. `P1.3595` e `Tools\HANDOFF.md` devem ser corrigidos: o bit por grafico **e**
   reponivel por ficheiro + `profile_apply`, sem GUI (ver seccao 3).

---

## 10. Monitorizacao pos-destrave (10:05 local)

**Forward:** pulso 10:05:05 -> md5_ok=true, gov_ok=true, frota_on=14, frota_off=0,
alerta_frota=false, sinais=2574, trades=0. Nenhum `[AI] INDISPONIVEL` entre 09:52 e 10:05
(o gateway esta quente: a inferencia fria de ~10 959 ms so morde no primeiro pedido).

**Porque trades=0 (medido, nao suposto):** todos os sinais morrem na VALIDATION.

```
[FUNIL] AllowTrade=2574 | VAL_OUTRO=2574
[VALIDATION] USDCAD | ADX=27.27 | Min=18.00
[VALIDATION] BLOCK | VOLATILITY/REGIME | USDCAD | Regime=TREND_UP
```

O filtro de VOLATILITY/REGIME fecha 100 por cento dos sinais enquanto o regime for
TREND_UP (antes era TREND_DOWN no EURUSD). O ADX passa (27,27 >= 18,00): o bloqueio
e o regime, nao a forca da tendencia. Isto e o desenho a funcionar, nao uma avaria.
Mexer nisto e alterar input e, com isso, o `inputs_sha256` declarado - evento a
declarar, decisao do DONO.

**XAUUSD tem um segundo bloqueio:** `[POSITION GUARD] XAUUSD | posicao MANUAL aberta
no mesmo simbolo | nova entrada recusada` - dispara a cada 60 s, na instancia dona do
pipeline (USDCAD). Enquanto o ticket 11649400325 existir, XAUUSD nao abre pelo EA.
Ordem do DONO as 10:04: nao mexer na posicao.

**Conta:** balance 13 260,35 | equity 13 209,10 | flutuante -51,25 (so a posicao manual)
| margem 364,83 | margem livre 12 844,27. Terminal sincronizado, ping 221 ms,
retransmit 0,30 por cento, `experts_trade_allowed=true`.

**Disco:** 7 262 MB livres, a cair (7 708 as 09:50 -> 7 262 as 10:05). Causa provavel:
descarregamento de historico dos 13 simbolos ao abrir o perfil novo (fora das raizes
MQL5, nao medivel por aqui). `Files\XAU_AI_PRO` = 3,58 GB em 48 316 ficheiros.
Vigiar: a este ritmo ha horas de margem, mas o declive e constante.

**Nada foi alterado nesta janela:** nenhuma ordem, nenhum input, nenhuma fonte,
nenhum grafico. So leitura e medicao.