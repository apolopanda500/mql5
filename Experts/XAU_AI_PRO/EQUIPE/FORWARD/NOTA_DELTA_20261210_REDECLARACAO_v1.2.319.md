# NOTA DELTA — re-declaracao do forward em 10/12/2026 (v1.2.319)

Agente: DELTA (equipe ALFA-DELTA)
Servidor: 10/12/2026 21:37 (local 16:37 + 5 h, desvio MEDIDO)
Conta: 1302510369 @ XM Global Limited / XMGlobal-MT5 6 (demo, hedging, USD)

## 1. Estado medido na abertura

- `forward-gate.ps1` as 16:35:26 → **VERMELHO**: em disco `7CD6A108D184D4F08908A94FFE7FB94D`
  contra o declarado `938271C5BC445FAE5CEC7C2EE54BBDFE` (v1.2.281, declarado em 07/12).
  Causa: o binario em producao subiu para v1.2.319 (build 09/12 23:42:16) sem
  re-declaracao. Nada foi recompilado nesta sessao.
- Frota: 2/2 sensores com bit de negociacao (`BTCUSD`, `ETHUSD`), 0 sem leitura,
  0 sem permissao no dia, 0 erros 1003.
- Memoria: 2/2 simbolos com `[START] XAU_AI_PRO v1.2.319` no journal.
- Governanca dos modelos: `D218247B...A2AFCB352` (8 `meta.json`), `mudou=False`.

## 2. O que foi feito (ordem exata)

| # | Acao | Resultado |
|---|---|---|
| 1 | `Tools\forward-gate.ps1` 16:35:26 | exit **2** (MD5 divergente) — medicao registada |
| 2 | copia de seguranca de `DECLARADO.json` para `MQL5\Files\Backup\DECLARADO_v1.2.281_20261210_1636.json` | sha256 `203FEAD7918B574AF8AC271455BD3CDF6CF9CC32621E3CC9A756C34EBA58987A` |
| 3 | `declarar-forward.ps1 -Simular -PerfilCharts XAI_FWD_BTC_ETH_M15` | exit 0, nada escrito (ensaio) |
| 4 | `declarar-forward.ps1 -PerfilCharts XAI_FWD_BTC_ETH_M15 -Agente DELTA` | exit **0**: `DECLARADO: v1.2.319 | MD5 7CD6A1... | 1317170 B | governanca D218247B... | frota 2/2 | memoria 2/2` |
| 5 | `Tools\forward-gate.ps1` 16:37:42 | exit **0** — `divergente=False` |
| 6 | `declarar_identidade.py --check` (D-186) | **DIVERGE** em `arvore_sha256`, `property_version`, `inputs_sha256` |
| 7 | `declarar_identidade.py --declarar` | `evento #67 gravado; janela intacta (D-186)` |
| 8 | `declarar_identidade.py --check` | **IDENTIDADE CONFERE** |
| 9 | `Tools\forward-gate.ps1` (final) | exit **0** — `OK forward: 2026-12-10 \| sinais=0 \| trades=10(eventos) \| IA=11 simbolos \| 1003=0` |

Passo 6 era necessario: `declarar-forward.ps1` PRESERVA de proposito os campos de
identidade do ficheiro anterior (`P1-E item 2`), portanto depois de uma subida de
codigo o criterio D-186 ficava a divergir ate correr `declarar_identidade.py
--declarar`. Sem o passo 7 a declaracao de frota estaria verde e a identidade
reprovada — os dois portoes tem de ficar verdes ao mesmo tempo.

## 3. Identidade agora declarada

```
arvore_sha256    645D5805FBF71FF6E050ED8FAE4DA1E3A9C2ACFAD3635250C67C1FFDC4A8DCBD
arvore_ficheiros 117
property_version 1.519           (#property version em XAU_AI_PRO.mq5)
EA_VERSION_STRING 1.2.319        (Enterprise/VersionManager.mqh:14)
inputs_sha256    28E9649350482966C7ED9C8D6090E1A146D925527ECD3440AD21D451180903B0 (47 parametros)
.governanca      D218247B752F2B86655608E84C51328633F098DB333259ACD414884A2AFCB352 (8 meta.json)
```

Binario fixado (D-186): `7CD6A108D184D4F08908A94FFE7FB94D`, 1317170 B,
mtime 09/12/2026 23:42:16 — mais novo que todas as fontes (a ultima e o proprio
`.mq5`, 241159 B, sha256 `4F887BF9...CFF7B1E`). Nao houve recompilacao: o `.ex5`
continua exatamente o que estava em disco.

## 4. Janela

A ancora **nao se moveu** (D-178): `janela_inicio_servidor` 05/12/2026 19:49 →
`janela_fim` 04/01/2027 19:49. A re-declaracao e um EVENTO na historia da janela
(entradas #66 no `DECLARADO.json` e #67 na identidade), nao um reinicio. O aviso
"os 30 dias vao a zero" do gate e o estado de divergencia, que ficou fechado.

## 5. Estado operacional no fecho

- Posicao do EA: `#2012339184` ETHUSD SELL 0.16 @ 1467.88, TP 1407.73, **sem SL**
  (`EnableStoplessEntry=true`), vigia re-fixado apos o reload das 16:34:29 com
  limite 2199 pts (R da abertura). Posicao manual `#2009000149` ETHUSD SELL 0.02
  convive com a do EA.
- Risco: teto por operacao 5.50 USD (ETHUSD) / 4.00 USD (BTCUSD); ordem medida em
  94.5% do teto (5.20 USD de 5.50) — DENTRO_DO_TETO.
- `system_status.json` (16:37:59): `HEALTHY`, `trade_gate_ok=true`, equity 12471.33,
  DD 0.33%, pico 12512.43.
- `gate=False | health=SEM_DADO_FRESCO` na linha do gate NAO e falha de sistema: e o
  campo de IA (`[AI] ... estado=SEM_DADO | modelo=sem_modelo`), porque o `model.pkl`
  nao esta carregado; o gateway responde (`[AI] GATEWAY disponivel=true`, IA em 11
  simbolos).

## 6. Pendencias que NAO sao do agente (operador / decisao do dono)

1. **WebRequest** — `MT5_Adapter_EA (BTCUSD,M5)` escreve `[ADP] poll sem resposta |
   http=1001` a cada 5 s: `http://127.0.0.1:8787` fora da allowlist. So se altera em
   Ferramentas > Opcoes > Expert Advisors (GUI). O canal Copilot (https) esta OK
   (`http=200` as 16:32:15).
2. **Base de dados** — `EnableDatabase=true` mas o build nao tem
   `XAI_USE_SQLITE_DLL`: `[DATABASE] DESATIVADA ... nada e gravado na base`. Ou se
   compila com a macro (muda MD5 → evento que exige autor + re-declaracao) ou se
   desliga o input (muda `inputs_sha256` → evento de identidade).
3. **Checklist** — `16/17 passed | falhas: Scanner(opcional)`: item OPCIONAL, nao
   impede operar, mas impede o 17/17.
4. **Latch obsoleto** — `[GATE] latch restaurado | BTCUSD | vela=2026.12.10 09:00 |
   idade=45269s`: o latch do BTCUSD volta do disco com 12 h. Nao bloqueia (o gate
   so limita repeticao por vela), mas e um numero que nao descreve o presente.

## 7. Regras aplicadas

- D-139/D-141 (MD5) — divergencia fechada por declaracao de script, com o MD5 lido
  do disco.
- D-162 — hash de governanca dos modelos declarado junto (nao mudou).
- D-168 / P1.3592 — frota 2/2 e versao em memoria 2/2 verificadas pelo script.
- D-178 — ancora da janela congelada; re-declaracao e evento.
- D-186 — binario fixado por MD5+tamanho+mtime, fonte por SHA256, identidade por
  arvore + property_version + inputs + EA_VERSION_STRING. Proibido recompilar dentro
  da janela sem autor e nova declaracao.
