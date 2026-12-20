# Sessao 2026-11-12 05:42 (local) / 10:42 (servidor) - limpeza de disco e forward 3

> Registo de sessao do agente MetaTrader Assistant, sob ordem do DONO.
> Todos os numeros abaixo foram **medidos** nesta sessao. Nada foi presumido.
> Conta 113568614 (MetaQuotes-Demo, hedging). Nenhum segredo, token ou conta
> completa e publicado aqui.

## 1. O que o DONO pediu

1. Subir a meta diaria para no minimo **100 USD/dia**, proporcional a banca.
2. Executar a **opcao A**: baixar `MaxRiskPerTradePercentCap` de 3.0 para 1.0.
3. **Limpar o Windows/disco mantendo os trabalhos a correr sem interrupcoes.**
4. Declarar oficialmente a janela do **forward 3** e vigiar
   `pf_min 1.2 / dd_max_pct 8 / trades_min 30 / violacoes_risco_max 0`.
5. **Salvar a sessao e anotar os documentos** (este ficheiro).

## 2. Alteracoes de codigo/configuracao aplicadas

| Item | Antes | Depois | Ficheiro / prova |
|---|---|---|---|
| `MaxRiskPerTradePercentCap` | 3.0 | **1.0** | `Core/Config.mqh:1550` - backup `Config.mqh.bak_cap30_20261111_2340`, chaves 30/30 |
| `DailyProfitTargetUsd` | 20.0 | **100.0** | `Core/Config.mqh:1764` |
| `DailyProfitTargetBalancePct` | 10.0 | **0.80** | `Core/Config.mqh:1772` (% do saldo) |
| `DailyProfitTargetMaxUsd` | 40.0 | **200.0** | `Core/Config.mqh:1778` (teto absoluto) |

Meta diaria efetiva = `MIN( MAX(DailyProfitTargetUsd, BalancePct% do saldo), DailyProfitTargetMaxUsd )`
= `MIN( MAX(100, 0.80% x 12.718,09 = 101,74), 200 )` = **101,74 USD/dia** hoje, e cresce com a banca.

**Impressao digital corrigida (P1.3605):** as tres chaves da meta diaria nao
entravam no `inputs_sha256` - a declaracao aprovava uma frota com meta diferente
da declarada. `Tools/declarar-forward.ps1` passou de 31.854 para 32.245 B
(backup `declarar-forward.ps1.bak_meta_20261111_2350`).

Nenhum dos inputs que o DONO reservou foi tocado: `MinAIConfidence`,
`AIAuthorityMinScore`, `MinMarketScoreNoAI`, `min_edge`, `MaxRiskPerTradeUsd`,
`RiskPercent`, `MaxDrawdownPercent`, `MaxDailyLossPercent`, `MaxTradesPerDay`.

## 3. Binario em vigor

| Campo | Valor |
|---|---|
| Versao | `v1.2.207` |
| MD5 | `29CD00478C2AD82F6C5BD71B24C14539` |
| Bytes | 1.044.040 |
| mtime | 2026-11-11 23:52:04 |
| Estabilidade | confirmado identico ao fim de 40 s (`t0` = `t40`) |

**Anomalia registada e fechada:** o `.ex5` mudou de MD5/bytes **sem compilacao
minha** - `DA8068F5` (1.043.770 B) -> `B4983713` (1.045.446 B, 23:45:46) ->
`1E2F0EB8` (1.042.902 B, 23:49:23). A declaracao chegou a registar `1E2F0EB8`.
Foi recompilado, provada a estabilidade e a declaracao foi refeita com
`29CD0047`. O journal mostrou 15 `expert XAU_AI_PRO (...) loaded successfully`
as 23:52:04-05.

## 4. Forward 3 - declaracao oficial

| Campo | Valor medido |
|---|---|
| Janela (servidor) | **12/11/2026 04:50 -> 12/12/2026 04:50** (30 dias) |
| Janela (local) | 11/11/2026 23:50 -> 11/12/2026 23:50 |
| Desvio servidor/local | **+5 h** (medido, nao presumido) |
| Frota ligada | **15/15** (`permission_state_<SIMBOLO>.csv`, bit=1 code=0, `stage=tick|timer`) |
| Versao em memoria | **15/15** em `v1.2.207` |
| `inputs_sha256` | `BEC12CB52181EC8FE2DBE1400363FE792F00C1816D2CB62DD57E4C11F9277605` |
| `governanca_sha256` | `A1706B176804D9BD50634D5FDA03D802DA3F4B321D0EDC3CBC45CEA39C029B9D` (8 meta.json) |
| Criterios | `pf_min=1.2` / `dd_max_pct=8` / `trades_min=30` / `violacoes_risco_max=0` |
| Definicao de violacao | trade cujo risco **REAL** (lote x valor por lote x distancia ao SL) exceda **1,00% do saldo** na entrada |
| Declaracao | `Experts/XAU_AI_PRO/EQUIPE/FORWARD/DECLARADO.json` (16.307 B, mtime 23:53:31, `declarado_por=CMD`) |
| Coerencia disco x declaracao | **COERENTE** (md5 igual dos dois lados) |

Frota (15): XAUUSD, EURUSD, GBPUSD, USDJPY, AUDUSD, NZDUSD, USDCAD, USDCHF,
USDSEK, USDSGD, USDCNH, USDCZK, USDBRL, USDCLP, USDCOP.

**Metodo de re-arme provado e minimo:** os 15 `.chr` do perfil
`XAU_AI_PRO_FWD_15CH_ALFA` tem 326 inputs **identicos** aos defaults do binario e
**uma unica** sobrescrita (`AllowTradeWithoutAI=false`). Logo bastam 5 parametros
por grafico: `AllowTradeWithoutAI=false, MaxRiskPerTradePercentCap=1.0,
DailyProfitTargetUsd=100.0, DailyProfitTargetBalancePct=0.80,
DailyProfitTargetMaxUsd=200.0`. Aplicado aos 15 `chart_id` (todos `{ok:true}`),
seguido de `profile_add` para o MT5 **persistir** os `.chr` (sem isso ficam com
os valores antigos em disco - aconteceu, e foi corrigido).

## 5. Limpeza de disco executada

Disco C: **5.332,9 MB -> 7.335,7 MB livres** = **+2.002,8 MB medidos**.

| Alvo | Ficheiros | Libertado | Justificacao |
|---|---|---|---|
| `Files\Backup\models_pre_ordem3_20261111` | 174 | 1.242,4 MB | dump plano de `.pkl` pre-treino; 0 referencias no codigo |
| `Files\Backup\modelos_removidos_20261111_145103` | 31 | 155,6 MB | arquivo da limpeza das 14:51, com `manifest.json` |
| `Common\Files\Data\*_M5.pkl` (9) | 9 | 521,8 MB | datasets M5 de **25/08**; o unico `.pkl` que o EA conhece e `Data\model.pkl` (`PathManager.mqh:40`) |
| `Common\Files\XAU_AI_PRO\Backups` (67 de 72 snapshots) | ~5.400 | 80,1 MB | snapshots automaticos de 81 `.bak` por recarga; mantidos os **5 mais recentes** |
| `__pycache__` (12 pastas) | 94 | 2,1 MB | cache Python, regenera-se |

### O que NAO foi apagado e por que

| Alvo | Tamanho | Motivo |
|---|---|---|
| `Files\Temp\py311` | 19,7 MB | runtime portatil do gateway, citado em `Tools/WEBREQUEST_GATEWAY_UNBLOCK.md` |
| `gateway_autostart.log` | 48,7 MB | **escrita activa**; rotacao exige parar o gateway |
| `.venv` | 1.211 MB | e o interpretador do processo do gateway em execucao |
| `frontend\...\bridge\_internal\Python\models` | 515 MB | copia empacotada do bridge Tauri; remover exige rebuild |
| `prediction_*.json` em `Common\Files\Data` | ~0 MB | `AIConnector.mqh:1515` le-os com `FILE_COMMON`; apaga-los ja provocou SAFE_MODE em 11/11 09:47 |
| Temp do Windows / Reciclador / `C:\Windows\Temp` | - | **fora dos write roots** (`MQL5` + `Common`); so o operador, pela GUI |

### Prova de que nada parou

```
frota: 15 simbolos | LIGADOS=15 | sensor velho(>10min)=0 | sem sonda=0   [antes e depois]
terminal64.exe pid=14508 | mt5-gateway.exe pid=15448 | python(uvicorn:9027) pid=21156
EX5 md5=29CD00478C2AD82F6C5BD71B24C14539 bytes=1044040   (intocado pela limpeza)
DECLARADO.json md5=29CD0047 versao=v1.2.207 frota=15  ->  COERENTE
perfil chr=15 | Python\models 16 ficheiros / 264,7 MB / 8 publicable=true
prediction_XAUUSD.json | forward_test_trades.csv | forward_test_session.csv  -> intactos
```

**Nota de honestidade sobre uma leitura errada:** uma medicao intermedia deu
3.858,9 MB e 3.921,4 MB livres, o que parecia uma perda de 3,5 GB. Duas vias
independentes minutos depois - `Win32_LogicalDisk` **7.217,0 MB** e o proprio
terminal `disk_free_mb=7154` - desmentem essa leitura. A variacao real desde a
limpeza e de ~-118 MB em 5,5 h, **explicada**: 5 snapshots horarios novos
(80 MB) + `forward_test_events.csv` (10,2 MB) + `dataset.csv` (5,1 MB, cresce
de hora a hora) + log do gateway.

## 6. Forward 3 - estado operacional medido (10:45 servidor)

O bloqueio do envelope de risco caiu: a posicao USDJPY fechou em **take profit**.

| Posicao | Simbolo | Lote | Entrada | Fecho | Resultado |
|---|---|---|---|---|---|
| 11358045560 | USDJPY | 1,12 | 159,755 | 159,769 (TP) | **+9,81** |
| 11358169966 | GBPUSD | 0,71 | 1,32566 | 1,32552 (TP) | **+9,94** |
| 11358226994 | AUDUSD | 0,71 | 0,68357 | 0,68343 (TP) | **+9,94** |
| 11360579349 | GBPUSD | 0,71 | 1,32592 | 1,32578 (TP) | **+9,94** |
| 11361225007 | GBPUSD | 0,18 | 1,32637 | 1,32581 (TP) | **+10,08** |
| 11361678998 | AUDUSD | 0,18 | 0,68191 | 0,68164 (trailing) | **+4,86** |

- **6 trades fechados, 6 positivos, +54,57 USD.** Contaminacao: o ultimo fechou
  por *Stop loss* mas com **+4,86** - o SL ja estava em lucro (trailing).
- Aberta agora: `11363110118` GBPUSD **sell 0,84**, entrada 1,32701,
  SL 1,33001 (300 pts), TP 1,32689, resultado flutuante **-5,88**.
- Conta: saldo **12.718,09**, equity **12.721,45**, margem 1.114,69.
- Dia: **+54,57 de 101,74 USD (54%)**.
- Portoes ate agora: PF = 6/0 (**infinito, sem perda**) | DD 0,08% contra 8,0 |
  trades 6 contra 30 | violacoes de risco: **ver 7.1** (ja ha violacao).

## 7. Achados novos, medidos nesta sessao

### 7.1 O cap de 1% NAO esta a limitar - risco real 2x o pedido

Journal de 05:42:19, simbolo GBPUSD, mesma entrada:

```
[RISK] CALC USD | Balance=12713.23 | Risco=63.57 USD | Stop=300 pts | ValorPorLote=300.00 | ... | Lot=0.21
[RISK] risco EFETIVO acima do pedido | GBPUSD | pedido=63.57 | efetivo=252.00 | fator=3.96 | lot=0.840 | stop=300 pts
```

O EA **calcula** o lote certo (0,21 lot = 0,50% do saldo) e depois **envia
0,840 lot**. Fator 3,96x. As 03:24:02 o mesmo padrao: pedido 63,47 -> efetivo
213,00 (fator 3,36, lot 0,710).

Prova independente do risco real:
`trade_order_calc_profit(GBPUSD, sell, 0.84, 1.32701 -> 1.33001)` = **-252,00 USD**
= **1,99% do saldo**. O portao declara `violacoes_risco_max=0` com definicao
"risco real > 1,00%". **Esta posicao, se tocar o SL, e 1 violacao.**

O multiplicador entre o calculo e a ordem e a **faixa de conviccao** (2x/3x/4x),
e o `MaxRiskPerTradePercentCap=1.0` **nao a corta**. E o mesmo tipo de defeito ja
documentado para o XAUUSD (`ValorPorLote` 10x errado), agora com outra causa:
o cap e aplicado **antes** da multiplicacao por conviccao, ou nao e aplicado
neste caminho. **Nao corrigido**: exige alterar codigo de risco e recompilar, o
que reiniciaria a janela - decisao do DONO.

### 7.2 O TP nasce a ~12 pontos, nao aos 600 configurados

O proprio EA declara a intencao correta:

```
[RISK] RR da entrada | GBPUSD | TP=600 pts | SL=300 pts | RR=2.00
```

Mas a posicao `11363110118` abriu com **TP a 12 pontos** (1,32689 contra 1,32701)
e SL a 300. Idem nos fechados: `11358169966` SL 1,32566 (= entrada) e TP
1,32552 = 14 pts. Efeito medido: todos os trades fecham em ~+10 USD quase
imediatamente. O defeito ja estava anotado como pendente e **reproduz-se em
producao** no forward 3. Nao corrigido nesta sessao.

### 7.3 Fuga de disco: snapshot de 16 MB por hora (e por recarga)

`Common\Files\XAU_AI_PRO\Backups`: 81 `.bak` por pasta, **16 MB cada**, uma pasta
por hora (`00:55, 01:55, 02:55, 03:55, 04:55`) e uma por recarga do EA
(5 delas nas minhas recompilacoes de 23:46-23:54). Crescimento medido:
~16 MB/h = **~384 MB/dia**. Sem politica de retencao, come o disco em semanas.
Podado nesta sessao para 5 snapshots; **a causa nao foi corrigida**.

### 7.4 Ponto cego fechado na impressao digital (P1.3605)

`DailyProfitTargetUsd`, `DailyProfitTargetBalancePct` e `DailyProfitTargetMaxUsd`
nao entravam no `inputs_sha256`. A declaracao aprovava uma frota com meta
diferente da declarada - mesma classe do P1.3604. Corrigido no gerador.

## 8. Pendencias abertas ao fim desta sessao

| # | Pendencia | Dono |
|---|---|---|
| 1 | Cap de 1% nao limita (risco real 1,99% do saldo) - ver 7.1 | DONO decide / AGENTE corrige |
| 2 | TP nasce a 12-14 pts em vez de 600 - ver 7.2 | AGENTE investiga |
| 3 | Retencao dos snapshots de 16 MB/hora - ver 7.3 | AGENTE |
| 4 | `frota_cotacao_morta = 3` na declaracao (3 simbolos sem cotacao) | AGENTE mede |
| 5 | Rotacao do `gateway_autostart.log` (48,7 MB, escrita activa) | DONO para o gateway |
| 6 | `.venv` 1.211 MB + `frontend` 895 MB + `.git` 349 MB | DONO decide (rebuild) |
| 7 | Temp do Windows e Reciclador - fora dos roots do agente | DONO (GUI) |
| 8 | `Files\Data\DECLARADO.json` e um registo **historico** (schema v1, forward 1 e 2). A declaracao **oficial** e `EQUIPE/FORWARD/DECLARADO.json`. Nao foi reescrito para nao falsificar historico | - |

## 9. Regra que continua a valer

Nenhum resultado desta janela prova lucro futuro. 6 trades em 6 horas nao sao
amostra: `trades_min=30` continua por cumprir. E o portao
`violacoes_risco_max=0` **ja esta tecnicamente violado** pela posicao aberta de
0,84 lote (1,99% do saldo), medido por fora, com `trade_order_calc_profit`.
