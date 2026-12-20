# NOTA DELTA - 13/11/2026 14:58 - o ato unico nao corre hoje, e porque

Resposta a autorizacao do DONO das 14:54 ("autorizado, quero a opcao recomendada
para o estado actual"). Medido entre 14:53:44 e 14:56 neste terminal.

---

## 0. O facto que muda tudo: o fonte esta a ser escrito por outro agente agora

Ficheiros com mtime **posterior** ao `.ex5` declarado (12/11 20:58:47):

```
13/11/2026 14:45:08  Monitoring\EventEmitter.mqh      12 613 B   <- DELTA (identidade)
13/11/2026 14:45:29  XAU_AI_PRO.mqproj                 14 290 B   <- DELTA (identidade)
13/11/2026 14:53:44  Core\EnvironmentManager.mqh        2 298 B   <- OUTRO AGENTE
13/11/2026 14:53:54  Enterprise\VersionManager.mqh    236 337 B   <- OUTRO AGENTE
13/11/2026 14:54:15  Indicators\HandleRegistry.mqh      6 809 B   <- OUTRO AGENTE
13/11/2026 14:54:15  XAU_AI_PRO.mq5                   113 781 B   <- OUTRO AGENTE
```

E o que ja la esta escrito:

```
XAU_AI_PRO.mq5:2                 // XAU_AI_PRO v1.2.211
XAU_AI_PRO.mq5:36                #property version   "1.411"
VersionManager.mqh:14            #define EA_VERSION_STRING "1.2.211"
EnvironmentManager.mqh:12        // v1.2.211 (13/11/2026) - P1.3640: O GUARDA DE CONTA REAL FALHAVA PARA O LADO ...
HandleRegistry.mqh:57            // v1.2.211 (13/11/2026) - P1.3640: A COLISAO DE HANDLE DEIXA DE SER MUDA.
```

Ou seja: o **P1.3640 esta em voo**, com o numero de versao ja movido para 1.2.211
em duas das seis fontes e as duas correccoes a meio. As minhas tres fontes
(`.mqproj` 1.410 / `v1.2.210` e `EV_VERSION_STRING 1.2.210`) ficaram, por isso,
**outra vez atrasadas** - e nao as toco agora, porque o numero pode voltar a
mexer enquanto o P1.3640 nao fechar.

## 1. Ato unico (compile em producao + redeclaracao) - recomendacao: **NAO hoje**

Nao por falta de autorizacao: por causa do que o compile levaria.

- O `.ex5` actual e `befb103da64f0fc04aeed0f4349f3e7d` (1 051 222 B). Um compile
  agora gera um artefacto que inclui **P1.3640 a meio** (EnvironmentManager
  fail-open, HandleRegistry), escrito nos ultimos 2 minutos e **nao medido em
  sandbox nem revisto**.
- O preco pago e o maior que existe: janela de 720 h volta a zero, GATE_REAL
  3 de 11 -> 0 de 11, Forward 4 -> 0 de 30. Ja decorrido: ~13 h 56 (1,9%).
- O ganho seria **cosmetico**: alinhar strings de identidade em tres sitios.

Trocar 720 h de medicao por uma string de log e um mau negocio, e um compile
com codigo alheio a meio e o defeito que a disciplina D-1 existe para evitar.

**Accao tomada:** nada foi compilado em producao, nada foi redeclarado. A
autorizacao fica **registada e em espera** - nao foi gasta.

### Gatilho para executar (ordem fixa, num unico acto)

1. O P1.3640 fecha: os quatro ficheiros acima param de mudar (duas leituras de
   mtime separadas por >=10 min, iguais) e o autor diz que esta fechado.
2. Identidade para 1.2.211 nos **tres** sitios que ficam atras:
   `.mqproj version` -> `1.411`, `.mqproj description` -> `v1.2.211`,
   `Monitoring/EventEmitter.mqh:77 EV_VERSION_STRING` -> `1.2.211`.
   (As outras tres ja estao em 1.211 pelo autor do P1.3640.)
3. **Sandbox primeiro**: copiar a arvore para `MQL5\Files\Temp\build_id211` e
   compilar ai. Exigir **0 errors / 0 warnings**. Sem isso, nao se toca em
   producao. Este passo custou 33 667 ms hoje e nao altera o `.ex5`.
4. Compile em producao (o unico acto que troca o MD5).
5. Reattach dos 15 **sem `expert_parameters`** (D-176).
6. Gate de 5: 15x `[START]`, 15x `[PERM]`, `[RISCO EM VIGOR]` teto=1.00%,
   `EA inicializado ... ONLINE` **lido no CSV** (`Files\Data\forward_test_events.csv`,
   nao no journal - §3 do relatorio de hoje), `[CENARIO] RETRATO` com
   `simbolos <= 14` (ver ponto 3 abaixo; o criterio antigo de 15 e impossivel).
7. `declarar-forward.ps1 -Reancorar`, registo no canal, HANDOFF, largar o LOCK.

## 2. `MaxTotalRiskPercent` = 2.5 com `RiskPerTradePercent` = 0.5 - manter

- 5 x 0,5% = 2,5% e exactamente o envelope; nao ha fuga, ha coerencia.
- Concorrencia maxima medida hoje: **3** posicoes ao mesmo tempo (AUDUSD,
  NZDUSD, USDSGD as 08:31) ~1,5% do saldo. Nunca se aproximou do tecto.
- E input **declarado** (`DECLARADO.json`): mudar agora obriga a redeclarar
  outra vez. Fica como esta.

## 3. EURUSD fora de `Symbols` com grafico aberto - nao e lacuna, nao mexer

- Medido: **cada instancia varre a lista `Symbols` inteira**. O `[CENARIO]`
  publicado pela instancia NZDUSD lista USDCAD, USDJPY, AUDUSD, etc. - o grafico
  EURUSD nao esta ocioso, e um **15.o trabalhador sobre os mesmos 14 simbolos**.
- Consequencia para o gate: `simbolos=` nunca pode dar 15; o maximo e o numero
  de simbolos de `Symbols` **com dado** (hoje 13, porque USDCLP nao tinha).
  O criterio "se vier 14, ABORTA" estava errado e tem de ser **`<= 14`**.
- Acrescentar EURUSD a `Symbols` muda o universo e portanto a medicao. So no
  acto unico, se o DONO quiser 15 simbolos de facto.

## 4. As duas ordens `copilot auto` - tratar como nao autorizadas ate prova

- Sao reais: EURUSD 0,01 comprado 05:02:49 e 05:18:58, fechado por `Mobile`
  as 10:52:18, +0,28 USD. Comentario `copilot auto` e distincto das 8 de
  validacao (liquido -0,09).
- Nao consigo ler o `MT5_ADAPTER_ARM` (fica fora das raizes MQL5) e **nao
  mato processos** - e accao de sistema e exige ordem propria.
- Recomendacao: adaptador **so em dry-run** durante a janela; quem o opera
  confirma o `ARM`; e todos os numeros do forward continuam filtrados por
  `magic == 2026001`, como ja estao.

## 5. A escada - nao alterar durante a janela; os numeros para decidir depois

O que esta medido hoje (18 posicoes do EA, 13/11):

| Item | Valor |
|---|---|
| risco por trade (SL 300 pts) | 64,05 USD |
| TP que a ordem leva | **165 pts** = 31,24 USD (0,27 lote, USDCAD) |
| RR de desenho | **0,55** (`MinRewardRatio`, ExecutionEngine.mqh:382) |
| RR declarado na entrada | 2,00 (`TakeProfitPoints=600`) - **nunca acontece** |
| resultado medio por vitoria | 5,70 USD (18% do TP) |
| taxa de acerto hoje | 87,5% (14/16) |
| equilibrio com RR 0,55 | **64,5%** |
| equilibrio com stop cheio em todas as perdas | 91,8% |
| um stop cheio apaga | **11** vitorias medias |

O `LadderArmUsd=5.00` arma a escada a 5 USD com um stop de 64 USD: arrisca-se
64 para realizar ~5,7. Nao e bug, e desenho - mas e um desenho que so sobrevive
com 64,5% de acerto e **sem** cauda.

**Recomendacao para o estado actual: nao tocar.** Qualquer mudanca de saida a
meio da janela faz os 30 dias medirem dois EAs, e o numero que se ganha hoje
deixa de valer. Antes de decidir, medir: distribuicao das saidas (armada /
stop / manual) e n >= 50 trades.

Se o DONO preferir proteccao a medicao, entao a escolha e **recomecar a janela
de proposito** - nao se faz metade de cada.

---

## Resumo executivo

| Item | Recomendacao | Executado |
|---|---|---|
| Ato unico (compile + redeclarar) | **adiar** ate o P1.3640 fechar + sandbox 0/0 | nao (autorizacao em espera) |
| `MaxTotalRiskPercent` 2.5 | manter | nada |
| EURUSD fora de `Symbols` | manter; corrigir o criterio do gate para `<=14` | nada |
| `copilot auto` | tratar como nao autorizado; adaptador em dry-run | nada |
| Escada (arm 5 / stop 64) | manter durante a janela; decidir com n>=50 | nada |

Nenhum grafico, input, `.chr`, ordem ou processo foi tocado. `.ex5` continua
`befb103da64f0fc04aeed0f4349f3e7d`, 1 051 222 B.
