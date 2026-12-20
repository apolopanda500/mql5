# DELTA - SESSAO 13/11/2026 (continuacao)

Medicao feita com o mercado aberto, 13/11/2026 14:33-14:45 local
(19:33-19:45 servidor). Conta 113568614 MetaQuotes-Demo, 15 graficos do perfil
`XAU_AI_PRO_FWD_15CH_ALFA` a correr XAU_AI_PRO.

**Nada foi compilado, reanexado, redeclarado ou alterado.** Nenhum input de
risco tocado. O procedimento de reattach continua parado a espera da frase do
DONO.

---

## 1. O binario em disco E o declarado (fechado ao byte)

| Medida | Valor |
|---|---|
| `XAU_AI_PRO.ex5` MD5 (certutil) | `befb103da64f0fc04aeed0f4349f3e7d` |
| `XAU_AI_PRO.ex5` bytes | 1 051 222 |
| `XAU_AI_PRO.ex5` mtime | 12/11/2026 20:58 |
| `DECLARADO.json` versao / MD5 / bytes | v1.2.210 / `BEFB103DA64F0FC04AEED0F4349F3E7D` / 1051222 |

Coincide ao byte. A suspeita de "DECLARADO.json falso" pertence a uma iteracao
anterior (v1.2.207) e esta resolvida para v1.2.210.

Nao remedi nesta sessao o `governanca_sha256` (8 meta.json) nem o
`inputs_sha256` declarados; ficam como **declarados**, nao como medidos.

## 2. Identidade: **3 de 6 conformes**, nao 6 de 6

O relatorio de 12/11 media **1 de 6**. O P1.3593 corrigiu as fontes 2 e 3. As
outras tres continuam atrasadas em v1.2.207.

| # | Fonte | Sitio | Valor medido | Veredicto |
|---|---|---|---|---|
| 1 | `EA_VERSION_STRING` | `Enterprise/VersionManager.mqh:14` | `"1.2.210"` | **OK** |
| 2 | `#property version` | `XAU_AI_PRO.mq5:36` | `"1.410"` | **OK** (1.2.210 -> 2*100+210 = 410) |
| 3 | comentario de cabecalho | `XAU_AI_PRO.mq5:2` | `XAU_AI_PRO v1.2.210` | **OK** |
| 4 | `.mqproj` `version` | `XAU_AI_PRO.mqproj:7` | `"1.407"` | **ATRASADO** (v1.2.207) |
| 5 | `.mqproj` `description` | `XAU_AI_PRO.mqproj:8` | `XAU_AI_PRO v1.2.207 - ...` | **ATRASADO** |
| 6 | `EV_VERSION_STRING` | `Monitoring/EventEmitter.mqh:77` | `"1.2.207"` | **ATRASADO** |

Consequencia concreta da fonte 6: e o texto que vai para o CSV de eventos do
Forward (secao 3). O registo do Forward grava hoje, sobre um binario v1.2.210,
a frase "EA inicializado 1.2.207".

Nota adicional (barata de corrigir e que induz erro a quem ler): o comentario
do `XAU_AI_PRO.mq5` (linhas ~28-32) escreve que `"1.407"` "diz v1.2.7". Pela
regra declarada no proprio comentario (minor*100 + patch) `1.407` e
**v1.2.207**. A aritmetica do texto esta invertida; o valor esta certo.

## 3. "EA inicializado ... ONLINE" nao sai no journal - sai no CSV

O filtro `'EA inicializado'` no journal devolve **0 registos**. Nao e falta de
arranque: `EventSystemStart()` (`Monitoring/EventEmitter.mqh:229-233`) chama
`EventEmit()`, que escreve por `FileWrite` em
`MQL5\Files\Data\forward_test_events.csv` e **nao faz `Print`**. O texto nunca
passa pelo journal.

Medido no CSV: **7 080** linhas `EA inicializado` no historico; as ultimas
sao de hoje:

```
50842: 2026.11.13 19:32:57,SYSTEM_START,USDCHF,PERIOD_H1,0,INFO,EA,EA inicializado 1.2.207,mode=live chart=USDCHF,ONLINE
50843: 2026.11.13 19:32:57,SYSTEM_START,USDCAD,PERIOD_H1,0,INFO,EA,EA inicializado 1.2.207,mode=live chart=USDCAD,ONLINE
50844: 2026.11.13 19:32:57,SYSTEM_START,XAUUSD,PERIOD_H1,0,INFO,EA,EA inicializado 1.2.207,mode=live chart=XAUUSD,ONLINE
```

O arranque fica provado no journal por outra via, que e a que existe:
15x `[START]` e 15x `[PERM]` as 19:31:18 e outra vez as 19:32:56.

Consequencia para o proximo gate: **um criterio que procure "EA inicializado"
no journal falha sempre**, mesmo com a frota perfeita. O criterio tem de ler o
CSV (ou trocar-se por `[START]`).

## 4. `[CENARIO] RETRATO`: simbolos=**13**, nao 15

```
2026.11.13 14:34:00.744  XAU_AI_PRO (NZDUSD,H1)
[CENARIO] RETRATO | simbolos=13 | XAUUSD TENDENCIA_FORTE ADX=40.2 ATR%=0.44
TREND_DOWN lote x1.00 alvo x1.00 | USDCOP ... | USDCZK ... | USDSGD ...
GBPUSD ... | USDJPY ... | AUDUSD ...
```

- O input `Symbols` vivo tem **14** entradas e **nao** inclui `EURUSD`.
- Pela ordem da lista (`XAUUSD,USDCLP,USDCOP,USDCZK,USDSGD,GBPUSD,USDJPY,AUDUSD,USDCAD,NZDUSD,USDCHF,USDBRL,USDSEK,USDCNH`) o que falta no retrato e **USDCLP** - sem dado/sessao no momento da foto.
- O criterio do procedimento de 12/11 era "simbolos=15 (se vier 14, ABORTA)". Hoje mede **13**. O gate nao passa, e nao passa por disponibilidade de dados de um simbolo exotico, nao por defeito de inputs.
- EURUSD fora de `Symbols` com um grafico EURUSD aberto e um assunto separado e anterior a esta sessao: reanexar os 15 **nao** resolve, porque o retrato le a lista, nao o grafico.

## 5. Envelope de risco vivo (medido, nao alterado)

`[RISCO EM VIGOR]` (20 registos, truncado) em todas as instancias:

```
regra=PERCENTUAL 0.50% do saldo | risco por trade=64.05 USD (0.500% do saldo)
| saldo=12810.96 | equity=12810.96 | teto por operacao=1.00% do saldo
| teto absoluto=0.00
```

- `MaxRiskPerTradePercentCap` = **1.0 nos 15 .chr**. O relatorio de 12/11 media 3.0. A correcao do cap **foi feita**; nao ha nenhuma ocorrencia de 3.0. Fica assim reconciliado o ponto que estava em aberto.
- `RiskPerTradePercent` = 0.5 e `MaxTotalRiskPercent` = **2.5** -> o envelope admite **5 posicoes cheias** (2.5% do saldo) em simultaneo. O relatorio de 12/11 dizia 0.50/0.50 = 1 posicao; o total subiu depois. Isto e uma decisao de risco e tem de ser vista pelo DONO, nao por mim.

## 6. Separacao manual vs EA - 13/11 (hora de servidor)

Tres origens distintas na conta, todas medidas por `magic`/`comment`/`open_reason`.

| Origem | Posicoes | Resultado |
|---|---|---|
| **EA** (magic `2026001`, comment `XAU_AI_PRO`) | 18 fechadas + 1 aberta | bruto **+63.09**, swaps **-2.21** -> **+60.88**; aberta USDCAD sell 0.27 @1.42608 = **-0.76** |
| **Mao humana** (`open_reason=Mobile`, XAUUSD 0.01 x5, sem SL, TP 3911.x) | 5 fechadas | **+21.72** |
| **Adaptador mascote-copilot** (EURUSD, comments `copilot validacao`, `validacao close`, `validacao dry-run`, `exp modify`, `copilot auto`) | 10 fechadas | **+0.19** |

Detalhe do EA fechado: 14 ganhos, 2 perdas (`AUDUSD -1.05`, `XAUUSD -15.66`),
2 breakeven (SL = preco de entrada). Uma das posicoes do EA foi fechada com
`reason=Client` (GBPUSD 10:43:29, +9.03) - mao humana a fechar posicao do EA.

Conta no momento da medicao: balance **12810.96**, equity **12810.20**, margem
**270.00**, margem livre **12540.20**, 1 posicao, 0 ordens pendentes.

**Alerta de governanca do adaptador (nao e do EA):** duas das dez posicoes do
adaptador tem comment `copilot auto` e sao **ordens reais** de 0.01 lote EURUSD
abertas as 05:02:49 e 05:18:58 e fechadas por `Mobile` as 10:52:18. O
`MT5_ADAPTER.md` declara dry-run por omissao e ordem real apenas com
`MT5_ADAPTER_ARM=1` e autorizacao explicita. Nao toquei em nada; fica registado
para o DONO e para quem opera o adaptador.

## 7. Relogio: `offset_servidor_h` declarado esta desactualizado

Medido: UTC `17:36:21`, local `14:36:21`, servidor `19:36:20`.
Servidor = UTC+2; local = UTC-3; **servidor = local + 5h**.
O `DECLARADO.json` declara `offset_servidor_h: 4`. O campo deve passar a **5**.
(Atencao: a propria ferramenta devolve `local_utc_offset_minutes: 0`, o que
contradiz o `-03:00` do host - nao usar esse campo como prova; a prova e a
diferenca entre `trade_server_last_known_time` e `local_time`.)

## 8. O que NAO foi feito, e porque

- **Nao compilei.** Qualquer `compile` reescreve `XAU_AI_PRO.ex5` e quebra a
  identidade declarada (`BEFB103D...`, 1 051 222 B). Compilar sem intencao de
  redeclarar seria o maior erro possivel nesta janela de 30 dias.
- Nao reanexei os 15 graficos, nao alterei `MaxRiskPerTradePercentCap`, nao
  toquei em `.chr`, nao corri `declarar-forward.ps1`.
- A frase que falta e a do DONO: **"B, cap 1.0, executa"** (opcao B =
  recompilar e redeclarar o novo artefacto).

## 9. Correcao ao procedimento de reattach (antes de ele correr)

O gate de 5 verificacoes do relatorio de 12/11 precisa de duas emendas:

1. **"EA inicializado ... ONLINE" no journal** -> impossivel por desenho (secao
   3). Passa a ler-se no `forward_test_events.csv` ou substitui-se por
   `[START]`.
2. **"[CENARIO] RETRATO simbolos=15"** -> hoje mede 13, com `Symbols` de 14 sem
   EURUSD. Este criterio nao depende do reattach e nao passa. Ou se aceita
   `simbolos >= 13` como "frota a ler o que ha", ou se acrescenta `EURUSD` a
   `Symbols` (muda o alcance da frota e e decisao do DONO), ou o gate fica
   vermelho de forma honesta.

E a lista de toques de identidade desceu de **5 para 3**:

| Toque | De | Para |
|---|---|---|
| `XAU_AI_PRO.mqproj:7` `version` | `"1.407"` | `"1.410"` |
| `XAU_AI_PRO.mqproj:8` `description` | `v1.2.207` | `v1.2.210` |
| `Monitoring/EventEmitter.mqh:77` `EV_VERSION_STRING` | `"1.2.207"` | `"1.2.210"` |

Fontes 1, 2 e 3 ja estao certas e nao se tocam. Extra opcional (cosmetico):
corrigir a aritmetica do comentario das linhas ~28-32 do `.mq5`.

## 10. Pedidos

**Ao CMD** - numeros P1 a atribuir (o ultimo que vi referenciado e P1.3611;
nao invento numeros para nao repetir a colisao do D-148):

- (a) `EV_VERSION_STRING` atrasada => o CSV do Forward grava versao errada;
- (b) `.mqproj` com `version` e `description` atrasados => propriedades do
  produto dizem v1.2.207;
- (c) comentario do `.mq5` com a aritmetica invertida (1.407 != v1.2.7);
- (d) `"EA inicializado"` nao sai no journal => gates que o procuram no journal
  dao 0 por desenho.

**Ao DONO:**

1. A frase de autorizacao ("B, cap 1.0, executa") para arrancar com o
   procedimento - agora com 3 toques de identidade e nao 5.
2. `MaxTotalRiskPercent` = 2.5 com `RiskPerTradePercent` = 0.5 permite 5
   posicoes cheias. Confirmar que e o pretendido.
3. EURUSD esta fora do input `Symbols` mas tem grafico aberto. Entra na lista
   ou o grafico sai da frota?
4. As duas ordens reais `copilot auto` do adaptador (EURUSD 0.01, 13/11
   05:02 e 05:18) - houve `MT5_ADAPTER_ARM=1` e autorizacao, ou foi engano?

## 11. Identidade alinhada no fonte: 6 de 6 — e o `.ex5` declarado intacto

Executado **so o que nao toca no artefacto**:

| Toque | Antes | Depois | Ficheiro |
|---|---|---|---|
| `version` | `1.407` | `1.410` | `XAU_AI_PRO.mqproj:7` |
| `description` | `v1.2.207` | `v1.2.210` | `XAU_AI_PRO.mqproj:8` |
| `EV_VERSION_STRING` | `1.2.207` | `1.2.210` | `Monitoring/EventEmitter.mqh:77` |
| comentario (aritmetica) | `diz v1.2.7` | `diz v1.2.207` | `XAU_AI_PRO.mq5:29` |

Snapshot de rollback: `MQL5\Files\Backup\XAI_20261113_ident\` (`XAU_AI_PRO.mq5` 113 779 B, `XAU_AI_PRO.mqproj` 14 290 B, `Monitoring\EventEmitter.mqh` 12 613 B).

Estado das SEIS fontes no fonte: **6 de 6** em 1.2.210 / 1.410. O `.mqproj` continua UTF-8 sem BOM e com os mesmos 14 290 bytes (207 -> 210 nao muda a largura); os 4 bytes nao-ASCII sao `C3 AD` (i) e `C3 A3` (a).

**Compilacao de validacao feita em SANDBOX**: copia da arvore para `MQL5\Files\Temp\build_id210` e compilacao ai -> **0 errors / 0 warnings** (33 667 ms, cpu X64 Regular). O `.ex5` em producao **nao foi tocado** e continua `befb103da64f0fc04aeed0f4349f3e7d`, 1 051 222 B, verificado por certutil antes e depois da sessao.

Atencao: o artefacto de sandbox tem **1 050 582 B**, ou seja **nao e** o declarado. Nao se implanta, nao substitui nada, e serve apenas como prova de que o fonte compila.

## 12. O TP que vai para a ordem nao e o TP declarado

Medido as 14:33:04.680, na abertura da posicao USDCAD que esta aberta agora:

```
[RISK] alvo elevado para respeitar o RR minimo | USDCAD | RR_min=0.55 | TP=150 -> 165 pts
[COST] OK | USDCAD | custo=0.19 US$ = 0.6% do alvo | spread=1.0 pts | comissao=0.00 US$ | alvo=165 pts
[RISK] RR da entrada | USDCAD | TP=165 pts | SL=300 pts | RR=0.55
```

- Inputs vivos: `TakeProfitPoints=600` (`Core/Config.mqh:350`) e `RewardRatio=0.65` (`Core/Config.mqh:370`).
- Regra que disparou: `MinRewardRatio=0.55` (`Core/ExecutionEngine.mqh:382`, bloco em `:904-920`).
- A ordem nasceu com **TP 165 pts / SL 300 pts = RR 0.55** — nao com 600 pts (RR 2.00) nem com 195 pts (RR 0.65).

Consequencia directa para o P1.3639 do ALFA: o "alvo ~126 USD" **nao existe em nenhuma ordem**. Para 0.27 lote o TP de 165 pts vale **31,24 USD** (165 x 0.27 / 1.4260, porque o USDCAD e cotado em CAD). O `alvo=31,24` que o ALFA leu no `[RESUMO]` esta certo; o que nao existe e o alvo de 126.

A origem dos **150 pts iniciais** nao foi medida (nao deriva de 600 nem de 195). Fica por ler, nao por supor.

## 13. P1.3639 — posicao do DELTA

Confirmo a recomendacao, com a contagem corrigida: sao **10** posicoes de magic 0 hoje (8 de validacao + 2 `copilot auto`), nao 9. Liquido **+0,19**: as duas `copilot auto` valem +0,28 e as oito de validacao -0,09. Fora essa correcao, o argumento do ALFA esta medido e correcto — magic 0 e invisivel a `RealGuardCountUnarmedPositions`, ao envelope de risco aberto, a `MaxOpenPositions` e ao orcamento do dia.

Nao executo o desligar: nao tenho ferramenta de processo, e terminar um processo e accao de sistema que exige ordem explicita do DONO.

## 14. Correcao de aritmetica ao ALFA (91,8% -> 64,5%)

- **91,8%** = 64,05 / (64,05 + 5,70) e o equilibrio *se todas as perdas forem stop cheio*. E o pior caso, nao a taxa operativa.
- Com as perdas realizadas de hoje (media 8,36 USD/trade) o equilibrio e **59,5%** (8,36 / 14,06).
- Com o RR **que as ordens realmente levam** (0,55) o equilibrio e **64,5%** (1 / 1,55) — este e o numero que descreve o desenho.
- O risco de cauda nao desaparece com os 87,5% de hoje: **um** stop cheio (64,05) apaga **11** vitorias medias (5,70).

## 15. Sincronizado

`EQUIPE\SYNC_LOG.md` (4 linhas de DELTA), `EQUIPE\LOCK.md` tomado e libertado, este relatorio.

## 16. Estado final medido (15:05) e a divergencia que o declarador esconde

**O ato unico esta fechado.** Binario de producao `a3cdc2917fb343d5636d7031c1143228`, 1 051 026 B, mtime 13/11 15:02:12. As 15 instancias arrancaram 0,6 s depois (15:02:12.596 a 15:02:14.755), todas a dizer `[START] XAU_AI_PRO v1.2.212`, todas `[PERM] PODE NEGOCIAR`, todas `[RISCO EM VIGOR] regra=PERCENTUAL 0.50% | teto por operacao=1.00%`. O CSV `forward_test_events.csv` grava `EA inicializado 1.2.212 ... ONLINE`. Nada mais escreveu o .ex5 desde entao, logo o que esta em disco e o que esta em memoria.

**A declaracao ja nao e minha.** `DECLARADO.json` foi reancorado por ALFA as 15:02:58: `versao=v1.2.212`, `md5=A3CDC291...`, `ex5_bytes=1051026`, `offset_servidor_h=5` (corrigido de 4 para 5, como o DELTA tinha medido), `frota_ligada_no_declaracoes=15`, `versao_em_memoria=15/15`. Corri `declarar-forward.ps1 -Simular -Reancorar` e o script confirmou o mesmo MD5 e a mesma frota: **nao havia nada a reancorar e eu nao escrevi nada**.

**A divergencia (para decidir, nao para corrigir agora).** O declarador recolhe os inputs dos ficheiros de perfil `.CHR` (`Get-ImpressaoInputs`), e o perfil diz `MaxTotalRiskPercent=2.5`. A frota em memoria corre `0.5`, que e o default compilado de `Core\Config.mqh:386`. A causa e o reattach sem `expert_parameters` (D-176): repoe os defaults do compilado, nao os inputs guardados no perfil. Consequencia: `inputs_sha256=AE7701B9...` descreve o PERFIL, nao a MEMORIA, e ja o fazia desde 12/11 16:01.

Nao toquei em nada, e a direcao do erro e a segura: a frota corre **mais apertada** que o declarado (2.5% de risco aberto total no papel contra 0.5% em execucao), nao mais larga. Hoje o teto que aperta e outro: `MaxCorrelatedRiskPercent=3.0` e `MaxCorrelatedTrades=3`, com 1 posicao aberta (USDCAD sell 0.27, magic 2026001, -5,30 USD). Mudar 0.5 -> 2.5 a meio da janela para "alinhar com o papel" seria subir risco sem ordem e faria os 30 dias medirem outro EA. Fica registado e decide-se no proximo ato de declaracao.

**Estado da frota:** 1 posicao aberta (USDCAD sell 0.27 @1.42608, SL 1.42908, TP 1.42443, magic 2026001), 0 ordens pendentes. Risco por trade recalculado a 7,35 USD (0,057% do saldo) â€” nao e constante, e lote dinamico por cenario. Saldo 12 810,96.

**GATE_REAL: 3 de 11.** Nao e 10/10, nem 11/11: sao 3.

## 17. Correcao do envelope do PERFIL (ordem do DONO, 15:53) e redeclaracao

**O que estava errado.** Os 15 ficheiros de perfil `chart01..15.chr` diziam `MaxTotalRiskPercent=2.5` desde 14:32:02, enquanto a frota em memoria corria `0.5`. Nao era leitura errada do declarador: era divergencia real entre o PAPEL e a EXECUCAO, com causa D-176 (reattach sem `expert_parameters` repoe os defaults de `Core\Config.mqh:386`). O `inputs_sha256 AE7701B9...` descrevia o perfil, nao a memoria.

**O que foi feito.** Ordem (a) do DONO: MANTER os 0.5 em execucao e alinhar o papel por baixo, nunca subir o risco a meio da janela. Os 15 `.chr` passaram de `2.5` para `0.5` as 16:10:58:

| verificacao | resultado |
|---|---|
| ficheiros alterados | 15 de 15 |
| `MaxTotalRiskPercent` | 0.5 em 15/15 (FORA_DE_0.5 = 0) |
| `RiskPerTradePercent` | 0.5 em 15/15 (intacto) |
| `MaxRiskPerTradePercentCap` | 1.0 em 15/15 (intacto) |
| encoding / line endings | UTF-16LE com BOM e CRLF preservados nos 15 |
| tamanho em bytes | identico ao original nos 15 (chart01 = 105 234 B) |
| backup previo | `MQL5\Files\Backup\profile_ALFA_20261113_1555_CHR`, 15 `.chr`, chart01 ainda com 2.5 |

**Porque nao se subiu o risco.** Com risco real de 7,35 USD por trade (0,057% de 12 810,96), 0.5% (~64 USD) ainda acomoda ~8 posicoes deste tamanho - o aperto de hoje nao vem daqui, vem de `MaxCorrelatedRiskPercent=3.0` com `MaxCorrelatedTrades=3`. Subir para 2.5 a meio da janela seria aumentar risco sem ordem e faria os 30 dias medirem outro EA.

**A redeclaracao.** `DECLARADO.json` regravado as **16:12:45** (hist 19), sem compile novo:

- `versao` = v1.2.213, `md5` = `D1033EF3794DF4B827B00B809992FA0A`, `ex5_bytes` = 1 051 574, `ex5_mtime` = 13/11 15:56:49
- `inputs_sha256` = `CF3ECFCB1BB0A002F887F70D2F22FA56F4811CCD5FF13A1D2F66F78CE8DEF738` (era `AE7701B9...`)
- `MaxTotalRiskPercent` = 0.5, `RiskPerTradePercent` = 0.5, `MaxRiskPerTradePercentCap` = 1.0, `MaxTotalRiskOpenUsd` = 0.0
- `governanca_sha256` = `A1706B17...29B9D` (8 meta.json, inalterada) | `frota_ligada_no_declaro` = 15 | `versao_em_memoria` = 15/15 | `offset_servidor_h` = 5 | conta 113568614

**Aviso que fica escrito.** O binario mudou por outro agente a meio desta sessao (v1.2.212 / `a3cdc291` / 15:02:12 -> v1.2.213 / `D1033EF3` / 15:56:49) e foi declarado as 15:57:18 ainda com os inputs antigos. Essa declaracao (hist 18) descrevia o perfil PRE-correcao; a de 16:12:45 e a primeira que descreve o perfil corrigido. Quem ler o historico deve usar a de 16:12:45 para a janela actual.

**Ordem (b) - EURUSD fora de `Symbols`, nada tocado.** O grafico EURUSD nao esta ocioso: cada instancia varre a lista `Symbols` inteira, logo e um 15.o trabalhador sobre os mesmos 14 simbolos. Acrescentar EURUSD mudaria o universo e a medicao. Criterio do gate passa a **simbolos <= 14**.

**Ordem (c) - as duas `copilot auto` ficam como NAO AUTORIZADO.** Prova: tickets **11381095235** (13/11 05:02:49) e **11381273395** (13/11 05:18:58), EURUSD buy 0,01, SL 1.10450, TP 1.10750, `open_reason=Expert`, comment `copilot auto`, fechadas as 10:52:18 com `reason=Mobile` (+0,10 e +0,18 USD). `grep MT5_ADAPTER_ARM` em `Files` e `Common\Files` devolve **zero**: nao ha prova documental de que o adaptador tenha sido armado. Recomendacao mantida: adaptador so em **dry-run** durante a janela, e o DONO confirma explicitamente se armou. Se armou, nao e detalhe de log - e violacao de perimetro ligada ao **P1.3639**: magic 0 e invisivel ao `RealGuardCountUnarmedPositions`, ao envelope de risco aberto e ao `MaxOpenPositions`.

**Sincronizado.** `EQUIPE\SYNC_LOG.md` (7 linhas DELTA 16:10-16:14), `EQUIPE\LOCK.md` tomado as 15:53 e libertado, este Â§17. Nenhum grafico, ordem ou input vivo tocado; nenhum compile novo.

## 18. Adaptador `mascote-copilot\mt5_adapter` - o que esta medido, e porque nao o armo

O DONO respondeu a pergunta do Â§17. Antes de qualquer accao medi o estado real, porque a resposta ("ligar adaptador sim") admite duas leituras - "armei" ou "arma agora" - e em nenhuma delas o estado se presume.

**O adaptador esta a correr.** Quatro processos `C:\Users\Micro\mascote-copilot\mt5_adapter\mcp_server.py` (PIDs 8392, 4912, 4720, 10156), arrancados entre 14:31:34 e 14:33:32, mais o gateway `backend.fastapi_gateway` na porta 9027 (PID 8508). Nao ha portas 8000/8080/3000 em escuta: o caminho e o 9027.

**Nao existe interruptor de armamento dentro das minhas raizes.** `MT5_ADAPTER_ARM`, `MT5_ADAPTER`, `COPILOT_ARM` e `MT5_ADAPTER_DRY_RUN` nao estao definidas em Process, User nem Machine, e o grep na raiz de `MQL5\Files` e `Common` devolve zero. Se o interruptor existe, vive no directoria do app - `C:\Users\Micro\mascote-copilot` - que esta **fora** dos read/write roots que o MCP me autoriza. Nao leio, nao escrevo e nao contorno isso por shell.

**O armamento ja nao e hipotese: ha prova de execucao real.**

| ticket | hora (servidor) | ordem | SL / TP | comment | fecho |
|---|---|---|---|---|---|
| 11381095235 | 05:02:49 | EURUSD buy 0.01 | 1.10450 / 1.10750 | `copilot auto` | 10:52:18 `Mobile` +0,10 |
| 11381273395 | 05:18:58 | EURUSD buy 0.01 | 1.10450 / 1.10750 | `copilot auto` | 10:52:18 `Mobile` +0,18 |

As duas entram com `open_reason=Expert` e **sem `magic_number`** - ou seja magic 0. Depois das 05:18:58 nao ha mais nenhuma ordem de magic 0 na conta; a ultima operacao e a USDCAD sell 0.27 com magic 2026001.

**Porque nao armo.** Dois motivos independentes:

1. **Perimetro.** O adaptador esta fora das minhas raizes (`MQL5`, `Common`). Armar seria escrever em `C:\Users\Micro\mascote-copilot`, e um `permission_denied` de raiz nao se contorna por shell.
2. **Coerencia com a tua propria decisao (c).** Durante a janela o adaptador fica em dry-run. Armar em modo real produz ordens de magic 0 que sao invisiveis ao `RealGuardCountUnarmedPositions`, ao envelope de risco aberto e ao `MaxOpenPositions` - exactamente o P1.3639. Isso nao e um detalhe de log: e risco nao contabilizado a meio de uma medicao de 30 dias.

**O que resolve, sem armar nada.** O que torna o adaptador medivel nao e o armamento, e o **magic proprio** (ex. 2026002). Com `magic != 0` as ordens do adaptador passam a entrar no envelope, no `MaxOpenPositions` e no guard, deixam de se confundir com as do EA, e o `[DIAGSCAN]`/`[RISCO EM VIGOR]` passam a ve-las. Essa mudanca e no app (fora das minhas raizes) e e decisao do DONO.

**Sincronizado.** `EQUIPE\SYNC_LOG.md` (7 linhas DELTA 17:22), `EQUIPE\LOCK.md` tomado as 17:16 e libertado, este Â§18. Nada compilado, nada redeclarado, nenhum grafico, ordem ou input vivo tocado.

## 19. Os quatro pontos das 18:46 - e o desvio do binario que apareceu por baixo

O DONO leu o jornal do dia e autorizou os quatro pontos. O LOCK foi tomado as 18:57. O que segue esta medido, nao planeado.

### 19.1 Item 1 - o log do lote nulo deixou de mentir (P1.3640, na fonte)

O que estava errado **nao era o risco**. O EA recusava o lote porque nao cabia no envelope, e recusava bem. O que estava errado era o **registo**: a causa era impressa uma vez por hora pelo `DiagGate` e o eco repetia `motivo acima (risco/escala)`, a apontar para uma linha que ja nao estava visivel no journal. MEDIDO: 670 linhas iguais entre 18:10:40 e 18:46:36, a ~1/3 s.

A correcao faz o motivo viajar ate a linha de eco, numa variavel de modulo:

| desfecho | quando acontece |
|---|---|
| `LOT_MIN_SEM_OVERRIDE` | o lote derivado ficou abaixo do minimo e `AllowMinLotOverride=false` |
| `ENVELOPE_VPP_DESCONHECIDO` | `valorPorPonto` nao pode ser calculado para o simbolo |
| `ENVELOPE_CHEIO` | as posicoes abertas ja consomem o envelope inteiro |
| `ENVELOPE_SEM_SOBRA_MIN_LOT` | ha sobra, mas nao chega para o lote minimo |
| `NAO_CLASSIFICADO` | nenhum dos anteriores - nao se inventa motivo |

O eco passou pelo `DiagGate` com a tag `LOTE_NULO`, desfecho = motivo, heartbeat de 1 800 s: a mesma recusa nao volta a sair enquanto o desfecho nao mudar, e quando mudar sai com o nome certo.

```text
EXECUTION: LOTE INVALIDO | GBPUSD | motivo=ENVELOPE_SEM_SOBRA_MIN_LOT | valores na 1a linha [ENVELOPE]/[RISK] do simbolo
```

MEDIDO no ficheiro: `Core\ExecutionEngine.mqh` 54 106 -> 55 742 B (delta 1 636), 1 230 linhas, chaves `{` 77 / `}` 77, BOM `False`, linha 1 intacta. Backup previo em `MQL5\Files\Backup\ExecutionEngine_20261113_1857.mqh`.

**Nao compilei de proposito.** Trocar o binario a meio da janela recomecaria a medicao - o proprio defeito que o §19.5 denuncia. A correcao fica na fonte e entra no proximo compile autorizado.

Nota de metodo: a primeira tentativa de patch **contaminou a linha 1** do ficheiro (o output do script foi vertido para dentro do alvo). Detectado pela leitura da linha 1, resolvido restaurando do backup e reaplicando com o log acumulado em `$script:log`. E a razao de a linha 1 ser verificada em todas as accoes seguintes.

### 19.2 Item 2 - os factos medidos ficaram registados

Onze linhas DELTA novas em `EQUIPE\SYNC_LOG.md` (90 616 -> 95 841 B, LF, sem BOM). Incluem o que estava a faltar:

- **ATR 4805 encerrado.** A tempestade `cannot load indicator Average True Range [4805]` devolve **zero** ocorrencias na consulta filtrada 18:00 -> 18:46:30. Era estado do terminal antes do restart, nao defeito do EA.
- **D-176 nao mordeu.** No restart das 17:39:52-17:39:54 (build 6320) os 15 experts recarregaram entre 17:40:02 e 17:40:09 e o `[RISCO EM VIGOR]` voltou a **0.50% nos 15** as 17:40:07-17:40:10: regra=PERCENTUAL 0.50%, risco por trade 7,35 USD (0,057%), saldo 12 810,96, teto por operacao 1,00%, teto absoluto 0,00. **Papel e memoria coincidem.**
- **Envelope saturado, com os numeros.** Envelope 64,05 USD (0,5% de 12 810,96); as 2 posicoes abertas consomem ~62,7 USD; sobra **1,33 USD**; lote minimo 0.01 no GBPUSD com stop de 300 pts arrisca **3,00 USD** -> nao cabe. No inicio do dia, com zero posicoes, a sobra era **63,86 / 63,89 / 64,00 USD**. E a mesma conta, em dois extremos.

### 19.3 Item 3 - a amostra: nao se sobe o risco para a destravar

Com 0,5% e duas posicoes abertas o envelope satura, e **qualquer sinal seguinte e recusado mesmo no lote minimo**. A amostra dos 30 dias cresce devagar e a escada (n>=50) fica mais longe.

A decisao registada e **nao subir o risco**. Subir `MaxTotalRiskPercent` a meio da janela faria os 30 dias medirem **outro EA**, que e exactamente o que a decisao (a) do DONO evita. As duas saidas honestas sao: a USDCAD fechar no stop/piso, ou aceitar a amostra lenta. O numero fica escrito para que a lentidao seja um facto medido, e nao uma surpresa no fim.

### 19.4 Item 4 - o adaptador: auditor read-only, e o interruptor real desarmado

**Auditor.** `MQL5\Scripts\XAU_MagicZeroAudit.mq5` criado e compilado: **0 errors / 0 warnings** (2 280 ms). Le posicoes e ordens, separa magic 0 de magic != 0, escreve `magic_zero_audit.csv` em `MQL5\Files` e imprime um resumo em `[AUDIT]`. Nao chama `OrderSend`, `CTrade`, `PositionClose` nem `OrderDelete`; nao escreve no EA, no `.ex5`, no `DECLARADO.json` nem nos `.chr`. Precisa de correccao na primeira versao porque `ENUM_POSITION_TYPE` e `ENUM_ORDER_TYPE` partilham os valores 0/1 e um `switch` unico da `case value already used` - resolvido com `PositionSideToString` e `OrderSideToString` separados.

Nao foi executado nesta sessao: o numero ja vem do terminal (0 posicoes magic 0 as 18:49 e as 19:00), e anexar um Script a um grafico da frota toca num grafico vivo sem necessidade. Fica pronto para o dia em que o adaptador voltar a enviar.

**Interruptor real.** `MQL5\Files\XAU_AI_PRO\opencode.json`, linha 83: `XAU_MCP_TRADING` `"1"` -> `"0"`, JSON validado por `json.load`. O interruptor de execucao **nao** e nome nenhum de armamento do adaptador - e `backend\trading_mcp.py:101`, cujo default e fail-**OPEN** (`"1"`). Durante a janela fica `"0"`. Proposta mantida ao DONO: mudar o default de `"1"` para `"0"` no fonte.

### 19.5 O desvio que estava por baixo: o binario nao era o declarado

Ao verificar o `.ex5` antes de compilar o auditor, os dois lados discordaram:

| lado | versao | md5 | bytes | mtime |
|---|---|---|---|---|
| `DECLARADO.json` (16:12:45) | v1.2.213 | `D1033EF3794DF4B827B00B809992FA0A` | 1 051 574 | 15:56:49 |
| disco e memoria (medido 18:5x) | **v1.2.214** | **`3CCEBC86CCD8C2EB12BC11E92106DE80`** | **1 054 344** | **16:34:02** |

A memoria confirma o disco: `[START] XAU_AI_PRO v1.2.214` nos **15** simbolos. Ficheiros `.mq*` alterados depois das 16:00: `VersionManager.mqh` 16:31:10 (236 337 B), `XAU_AI_PRO.mq5` 16:31:20 (113 781 B), `Core\Config.mqh` 16:32:13 (97 936 B), `Management\MoneyLadder.mqh` 16:33:16 (24 578 B). Ou seja: **outro agente recompilou 22 minutos depois da declaracao, a meio da janela de 30 dias.**

**O que fiz, e por que nao e mover a ancora.** Corri primeiro `declarar-forward.ps1 -Simular` (nada escrito) para medir o que o script veria. Devolveu `EXITCODE=0`, frota 15/15 fresca, memoria 15/15, governanca `A1706B17...29B9D` inalterada, `inputs_sha256 CF3ECFCB...` inalterado, e - decisivo - a **janela congelada**: `janela_inicio` 13/11 21:12 (servidor), `janela_fim` 13/12 21:12. Re-declarar **regista o evento**; nao move a ancora nem reinicia os 30 dias. Depois disso reancorei de facto (hist 21), com backup previo em `MQL5\Files\Backup\DECLARADO_20261113_1900.json` (20 510 B).

O que **nao** fiz: nao reverti o binario. Voltar ao `D1033EF3` seria trocar um EA que esta a operar por um antigo, a meio da medicao - o mesmo defeito com sinal trocado. A escolha registada e a declaracao passar a dizer a verdade sobre o que corre.

**O que isto custa, dito sem enfeite.** O binario mudou quatro vezes num dia com trabalho de varios agentes (v1.2.212 15:02, v1.2.213 15:56, v1.2.214 16:34). Cada mudanca e um evento registado, mas um EA que muda de codigo a meio da janela mede uma coisa que nunca esteve parada. Os 30 dias continuam a contar; o que fica mais fraco e a afirmacao "foi este binario que produziu estes 30 dias".

### 19.6 Estado medido as 19:00 (local) / 00:00 (servidor)

| item | medido |
|---|---|
| posicoes | 2, ambas magic 2026001 |
| USDCAD | sell 0.27, aberta 19:33:04 servidor, SL 1.42908 / TP 1.42443, **-14,95** |
| AUDUSD | sell 0.02, aberta 23:10:24, SL 0.68051 / TP 0.67151, **+0,66** |
| total aberto | **-14,29 USD** |
| magic 0 | **0 posicoes, 0 ordens** |
| pendentes | 0 |
| mercado | fechado (servidor 14/11 00:00) |
| GATE_REAL | **3 de 11** - o dossie nao se assina |

**Sincronizado.** `EQUIPE\SYNC_LOG.md` (11 linhas DELTA 17:40-19:00), `DECLARADO.json` hist 21, `opencode.json` desarmado, `EQUIPE\LOCK.md` tomado as 18:57 e libertado, este §19. Um Script novo compilado; **nada** compilado em producao; nenhum grafico, ordem ou input vivo tocado.

## 20. P1.3641 + P1.3642 - o falso ERROR de pipeline, o telefone fora de sessao, e o EA limpo (ordem do DONO 20:19)

### 20.1 O pedido

O DONO leu o alerta `[SAUDE] Falha detectada` das 20:02:41 e respondeu as 20:19: autorizou corrigir,
testar, validar e APLICAR; pediu que o `[SAUDE]` deixe de ir para o telefone fora de sessao ("nao
atrapalhar celular"); autorizou a medicao decisiva da tabela de sessoes; e pediu para "rodar EA
limpo". DELTA tomou o LOCK as 20:20. Ordem de trabalho: MEDIR antes de corrigir, porque a correcao
dependia de saber se o sabado nao tem metadados ou se o broker declara sessao aberta.

### 20.2 A medicao decisiva

`Scripts\XAU_SessionDump.mq5` compilado 0 errors / 0 warnings (4 060 ms) e corrido em XAUUSD
(chart 98123044110738) e em EURUSD (chart 98126485944827, via `AlvoSymbol`). Read-only: nao
escreveu nada em disco. Medido com o servidor em 14/11 01:22-01:23, sabado:

| facto medido | XAUUSD | EURUSD |
|---|---|---|
| sabado | TEM metadados 00:00->00:00 (ini_s=0, fim_s=0) | SEM metadados |
| `HealthSymbolSessionOpen()` antigo (fail-open) | FALSE -> a guarda P2.20 disparava | TRUE -> a guarda NUNCA disparava |
| domingo | sem metadados | sem metadados |
| dias com sessao de cotacao | 6 de 7 | 5 de 7 |
| SYMBOL_TRADE_MODE | 4 | 4 |

Isto mata a hipotese "o broker declara sessao aberta no sabado": nao declara. Sao dois caminhos
diferentes para o mesmo alarme falso, e e por isso que uma correcao unica nao chegava.

### 20.3 A prova de que o alarme vinha dos pares SEM linha de sabado

As 111 linhas `HealthMonitor: modulo de pipeline parado` entre 19:43:08.587 e 20:08:40.590 sao
todas de USDBRL, USDCAD, USDCHF, USDCZK, USDCNH, USDSGD, USDJPY, USDSEK, EURUSD, AUDUSD e GBPUSD.
ZERO de XAUUSD. O unico par que tinha linha de sabado era exactamente o unico que nao alarmava.

### 20.4 Terceiro defeito, encontrado na mesma funcao

Nos dias uteis o EURUSD declara 00:00->00:00 com `fim_s=86400`. O calculo antigo `fim % 86400`
colapsava 24:00 em 0, e uma sessao de 24 h passava a parecer FECHADA. Corrigido com
`if(fimRaw >= 86400 && fecha == 0) fecha = 86400;`. Este defeito nao gerava alarme - gerava o
contrario: fechava a porta a um par que estava aberto.

### 20.5 P1.3641 - o que mudou (`Monitoring\HealthMonitor.mqh`, 30 299 -> 33 083 B)

1. Sessao em tres valores: `HEALTH_SESSION_UNKNOWN 0`, `HEALTH_SESSION_OPEN 1`,
   `HEALTH_SESSION_CLOSED 2`, devolvidos por `HealthSymbolSessionState()`. O wrapper
   `HealthSymbolSessionOpen()` ficou mantido (TRUE = ABERTO ou DESCONHECIDO) para o watchdog de
   liveness e para o timeout de tick, que devem continuar fail-open.
2. O ramo de pipeline passa a perdoar apenas CLOSED. DESCONHECIDO nao perdoa.
3. O criterio decisivo deixou de ser a tabela do broker e passou a ser a VELA:
   `iTime(PERIOD_CURRENT,0)` guardado em `g_wdLastBarTime[HEALTH_WD_MODULES]` a cada progresso
   real. Sem vela nova nao havia nada a fazer, por isso nao conta falha e `g_wdProgressFails`
   volta a 0.
4. Os tres `#define` tiveram de ser movidos para junto de `HEALTH_BACKOFF_MAX_LEVEL`: o primeiro
   compile falhou com `undeclared identifier 'HEALTH_SESSION_CLOSED'` na linha 405, porque o
   preprocessador MQL5 exige o `#define` antes do primeiro uso.

### 20.6 P1.3642 - o telefone (`XAU_AI_PRO.mq5`, 113 781 -> 114 714 B)

No ponto de envio do `[SAUDE]` (L2609-2630) o envio so acontece com estado ABERTA. FECHADA e
DESCONHECIDA escrevem uma linha no journal, abafada por
`DiagGateAllow(_Symbol, "SAUDE_FORA_SESSAO", nomeSessao, 900)` - no maximo 1 linha por 15 min por
simbolo e por desfecho. `Enterprise\NotificationCenter.mqh` NAO foi tocado: a correcao e a
montante, no ponto de chamada, para o canal nao passar a ter regras de mercado dentro.

### 20.7 Compilacao, e o que o binario passou a levar

`Compilation succeeded: 0 errors, 0 warnings found.` (26 533 ms, x64, build 6320).
Binario: v1.2.214 | md5 `B380E6401247CAF3083F48218DFB5C68` | 1 053 740 B | mtime 13/11 20:25:36.

Cadeia fonte -> binario fechada por timestamps: `XAU_AI_PRO.mq5` 20:24:35,
`Monitoring\HealthMonitor.mqh` 20:25:04, `.ex5` 20:25:36, recarga do EA 20:25:37.

Com este compile o P1.3640 (`Core\ExecutionEngine.mqh`, escrito as 18:58 e deixado so na fonte)
entrou finalmente no binario. O ponto aberto (a) do LOCK de 19:05 fica FECHADO.

Nota de metodo: tentei provar o conteudo do `.ex5` por procura de literais no binario e o metodo
revelou-se INVALIDO (nem `RISCO EM VIGOR` aparece em ASCII nem em UTF-16LE). Ficou registado para
nao voltar a ser tentado como prova.

### 20.8 "Rodar EA limpo" sem reattach manual - e porque

A recompilacao fez o MT5 recarregar o EA nas 15 abas as 20:25:37-20:25:39, com os inputs intactos.
NAO usei `chart_add_expert`: o `expert_parameters` e separado por VIRGULAS e o valor de `Symbols`
tem 14 virgulas dentro, por isso a cadeia truncaria em `Symbols=XAUUSD` e reporia nos defaults
compilados todos os campos que faltassem (D-176). Um reattach assim colapsava o universo de 15
para 1 sem dar erro nenhum - exactamente o que `Tools\verificar-cadeia.ps1` foi escrito para travar.
Provei o estado vivo em vez de o reconstruir.

Verificacao pos-recarga, medida:

- 15 `[START] XAU_AI_PRO v1.2.214` (20:25:37-20:25:39)
- `[RISCO EM VIGOR] regra=PERCENTUAL 0.50%` nos 15
- `[PERM] MQL_TRADE_ALLOWED=1` nos 15 - o bit de negociacao NAO caiu neste reattach, ao contrario
  do que aconteceu no reattach por template (P1.62)
- 0 linhas `modulo de pipeline parado` e 0 linhas `abafado` entre 20:25 e 20:35
- inputs confirmados no perfil vivo: `MinAIConfidence=40.0`, `MaxTotalRiskPercent=0.5`,
  `RiskPercent=0.5`, `Symbols` com 14 simbolos, `AvoidHoursGMT=9,11,14,18,20,22`

Ressalva honesta: o zero de `pipeline parado` ainda NAO e a prova de campo do P1.3641. A guarda
antiga so falava depois de `2 x PeriodSeconds(H1) = 7 200 s` sem progresso mais 3 checks de 120 s,
ou seja ~2 h 06 min depois do arranque - no incidente anterior o ultimo progresso foi as 17:40:16 e
a primeira linha saiu as 19:43:08. A janela de observacao abre por volta das 22:31 local
(14/11 02:31 servidor). O que esta provado hoje e a medicao da tabela do broker e a logica:
EURUSD no sabado devolve DESCONHECIDO, nao e CLOSED, cai na comparacao da vela, nao ha vela nova,
falhas a 0.

### 20.9 Declaracao (a janela nao se moveu)

`Tools\declarar-forward.ps1 -Simular` primeiro, depois a serio com EXITCODE=0.

v1.2.214 | md5 `B380E6401247CAF3083F48218DFB5C68` | 1 053 740 B | ex5_mtime 13/11 20:25:36 |
`inputs_sha256` `CF3ECFCB1BB0A002F887F70D2F22FA56F4811CCD5FF13A1D2F66F78CE8DEF738` (inalterado) |
`governanca_sha256` `A1706B176804D9BD50634D5FDA03D802DA3F4B321D0EDC3CBC45CEA39C029B9D`
(inalterada, 8 meta.json) | frota 15/15 (0 sem tick) | memoria 15/15 em v1.2.214.

`janela_inicio_servidor` 13/11/2026 21:12 | `janela_fim` 13/12/2026 21:12 |
`janela_congelada` true. Re-declarar e o REGISTO do evento, nao mover a ancora.

### 20.10 Estado da conta no momento ([RESUMO] do EA, 20:26:19)

- USDCAD SELL 0.27 (#11397357317): flutuante -15,03 USD, stop 1.42908, alvo 31,22 USD
- AUDUSD SELL 0.02 (#11399784597): flutuante +0,36 USD, stop 0.68051, alvo 11,98 USD
- dia fechado +5,47 de 102,49 USD (5% da meta diaria), 17 trades
- escada ON: arma 5,00 / trava 1,00 em 7,00 / piso 10,00 USD
- envelope continua saturado: teto 64,05 USD, as 2 posicoes consomem ~62,7. A decisao de NAO
  subir o risco mantem-se
- nesta accao: nenhuma ordem enviada, nenhuma posicao aberta, fechada ou modificada

### 20.11 Pontos que continuam abertos

(a) FECHADO hoje: o P1.3640 entrou no binario.
(b) O binario mudou 4 vezes num dia: v1.2.212 15:02, v1.2.213 15:56, v1.2.214 16:34 e v1.2.214
    20:25. As tres primeiras por outros agentes; esta ultima por ordem do DONO e com o evento
    registado na declaracao.
(c) `backend\trading_mcp.py:101` continua com default fail-OPEN "1" - so o JSON em
    `Files\XAU_AI_PRO\opencode.json` esta a "0". Proposta mantida: inverter o default.
(d) `Scripts\XAU_MagicZeroAudit.mq5` continua compilado 0/0 e nunca executado.
(e) GATE_REAL 3 de 11.
(f) Prova de campo do P1.3641 a partir de ~22:31 local: confirmar ZERO `pipeline parado` no
    journal depois disso.
