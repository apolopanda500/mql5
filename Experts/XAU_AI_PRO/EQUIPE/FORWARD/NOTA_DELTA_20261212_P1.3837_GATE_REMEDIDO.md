# NOTA DELTA - P1.3837 - o GATE_REAL remedido em 12/12/2026 23:30

**ID:** P1.3837 (acto de medicao e de registo - **zero codigo**, zero build, zero reload provocado)
**Base no ar:** v1.2.331 (P1.3833 do ALFA, `[START]` 23:20:32.454 / 23:22:04 / 23:26:00)
**Conta:** 1302510369, `XMGlobal-MT5 6`, tipo **demo**, saldo 12 493,24 USD, hedging

---

## 1. Porque este acto existe

O `EQUIPE\GATE_REAL.md` foi revisto pela ultima vez a **26/11 21:00** e diz `Estado global: 3 verdes de 12`. De 26/11
ate hoje passaram **16 dias** e o EA andou de `v1.2.191` a `v1.2.331`. Um gate que nao e' remedido deixa de ser
portao e passa a ser arquivo. O protocolo e' claro: **cada linha cita a medicao, a data e a ferramenta**. Este acto
remede o que se pode medir hoje com o terminal ligado, e escreve `por medir` no que nao se pode.

Nao alterei nenhuma cor por opiniao e nao escrevi "10/10" em parte nenhuma.

---

## 2. G9 - VERMELHO medido hoje: **1 de 3** campos

O criterio pede tres valores nomeados: `MaxDailyLossPercent <= 3`, `MaxDrawdownPercent <= 6`, `RiskPercent <= 0.5`.

**Fonte:** `get_expert_journal` 22:11:30-22:12:30, linhas `[CONFIG]` e `[RISCO EM VIGOR]` das **duas** instancias
vivas (BTCUSD e ETHUSD), que leem os inputs EM MEMORIA, nao o default do codigo.

| Campo do criterio | Exigido | **Em vigor hoje** | Fonte | Cor |
|---|---|---|---|---|
| `RiskPercent` | `<= 0.5` | **0.5** | `[CONFIG] ... Risk=0.5%` | **VERDE** |
| `MaxDailyLossPercent` | `<= 3` | **15.0** | `[SAFETY] ... DailyLoss=1873.99 ... DailyDD=15.00%` e 12 493,24 x 15,00% = 1 873,99 | **VERMELHO** (5x o limite) |
| `MaxDrawdownPercent` | `<= 6` | **30.0** | `[CONFIG] ... MaxDD=30.0%` | **VERMELHO** (5x o limite) |

**Resultado: G9 = VERMELHO. 1 de 3.** Comparado com a medicao de 26/11 (100,0 / 30,0), o freio diario melhorou de
100 para 15 - continua 5 vezes acima do que o criterio aceita. O `MaxDrawdownPercent=30.0` **nao mudou** desde 26/11.

### 2.1 O achado que o criterio nao previu: em cripto o freio diario nao se aplica

As duas unicas instancias vivas correm **BTCUSD** e **ETHUSD**, e ambas imprimem no arranque:

```
[SAFETY] SafetyManager initialized | DailyLoss=1873.99 | DailyDD=15.00% | MaxTrades=200 | MinMargin=1.00 |
         ATENCAO: simbolo cripto - DailyLoss/DailyDD/MaxTrades NAO se aplicam (EnableCryptoNoDailyBrake)
[DAILYRISK] Delegating to SafetyManager
```

Ou seja: nos dois simbolos que estao a negociar, **nem o freio diario de 15 % nem o MaxTrades=200 se aplicam** -
por desenho declarado (`EnableCryptoNoDailyBrake`). O que sobra a limitar perda numa serie de trades negativos e':

| Guarda | Valor em vigor | Fonte |
|---|---|---|
| `RiskCapPerTradeUsd` (teto absoluto por operacao) | **3,00 USD** | `[RISCO EM VIGOR] ... teto absoluto=3.00 USD (RiskCapPerTradeUsd)` |
| `MaxRiskPerTradePercentCap` (teto por operacao, % do saldo) | 10,00 % | `[RISCO EM VIGOR] ... teto por operacao=10.00% do saldo` |
| risco por operacao efectivo | **<= 3,00 USD** (o menor dos dois) | `[RISCO EM VIGOR] ... risco REAL por operacao <= 3.00 USD` |
| vigia stopless | corte a **1,5 R** | `Core\Config.mqh` L1666 `StoplessEmergencyRMult = 1.5` |
| envelope de risco aberto | **por medir hoje** | `MaxTotalRiskPercent` nao sai no `[CONFIG] EM VIGOR]` |

A regra de risco por trade esta' **saudavel e apertada**: 3,00 USD por operacao numa conta de 12 493,24 USD e'
**0,024 % do saldo**. O buraco nao esta' no tamanho de cada trade; esta' em **quantos trades negativos seguidos** a
conta aguenta antes de alguem parar, porque o freio diario e' precisamente o que nao actua neste simbolo.

---

## 3. CORRECCAO da minha propria Q-243, escrita 25 minutos antes desta medicao

Na Q-243, registada as 22:59, escrevi que o `MaxDailyLossPercent` **em vigor** era 60,0 e que isso autorizava
7 495,94 USD/dia. **Isso estava errado e fica corrigido aqui:**

- **60,0** e' o **default do codigo** (`Core\Config.mqh` L159, lido no fonte);
- **15,0** e' o valor **em vigor** nos graficos (lido no `[SAFETY]` do EA em memoria, 22:11:38.564 e .894);
- e, em cima disso, em cripto **nao se aplica de todo** (seccao 2.1).

O que a Q-243 tinha de verdadeiro e continua de pe': as percentagens foram afinadas para uma banca de ~7 USD
("*saldo 7.34 -> ~4.40 USD = ~3 perdas de 1.50*") e hoje correm numa conta de 12 493,24 USD, sem nenhuma condicional
por saldo no caminho do stopless. O que estava errado era o **numero**: 15 % (1 873,99 USD/dia), nao 60 % (7 495,94).
A pergunta ao dono fica mais pequena e mais nitida, e a diferenca entre "o default do fonte" e "o que o grafico tem"
e' ela propria um achado: **quem le o `Config.mqh` para saber o risco em vigor le' o numero errado**.

---

## 4. G11 - VERMELHO medido hoje: o forward nao consegue acumular 30 dias

O criterio pede **30 dias** de forward em demo **com o binario final**. Medi as recargas dos ultimos 3 dias no
journal (`[START]`, 62 registos, 10/12 00:00 a 13/12 00:00) e agrupei por versao anunciada:

| Versao | Comecou | Durou |
|---|---|---|
| v1.2.319 | 10/12 16:31:11 | 0,43 h |
| **v1.2.320** | 10/12 16:56:53 | **37,24 h** (a mais longa do periodo) |
| v1.2.321 | 12/12 06:11:08 | 0,25 h |
| v1.2.322 | 12/12 06:26:12 | 12,77 h |
| v1.2.323 | 12/12 19:12:25 | 0,49 h |
| v1.2.324 | 12/12 19:41:42 | 0,18 h |
| v1.2.325 | 12/12 19:52:46 | **0,01 h** (44 s) |
| v1.2.326 | 12/12 19:53:30 | 0,13 h |
| v1.2.327 | 12/12 20:01:12 | 1,81 h |
| v1.2.328 | 12/12 21:50:02 | 0,14 h |
| v1.2.329 | 12/12 21:58:36 | 0,22 h |
| v1.2.330 | 12/12 22:11:38 | 1,15 h |
| v1.2.331 | 12/12 23:20:32 | a correr (recarregada as 23:22:04 e 23:26:00) |

Em numeros:

- **13 versoes** em **54,98 h** (2,29 dias) = **1 versao a cada 4,23 h**;
- **62 `[START]`** (31 recargas) no mesmo periodo;
- maior intervalo continuo numa so' versao: **37,24 h** (v1.2.320);
- exigencia do G11: 30 dias = **720 h** -> o melhor intervalo medido cobre **5,17 %**.

**Consequencia que importa ao 10/10:** o forward nao esta' lento, esta' **a ser reiniciado**. Cada versao nova
recomeca a contagem, e hoje publica-se uma versao a cada ~4 horas. Com este ritmo, os 30 dias nunca chegam -
nao por falta de tempo de calendario, mas porque o relogio nunca corre 720 h seguidas no mesmo binario.

Isto **nao e' culpa de uma mao so'**: o registo mostra entregas do ALFA e do DELTA no mesmo dia (P1.3824 a
P1.3834). E' um problema de **processo**, e a correccao tambem e' de processo: **congelamento de versao** - uma data
a partir da qual so' se mexe em codigo se o forward estiver em risco.

---

## 5. G1 - continua VERMELHO, e deve continuar

O criterio pede conta **live** num broker real, distinta da demo. Medido hoje: `"name": "Demo Account"`,
`"type": "demo"`, servidor `XMGlobal-MT5 6`, login `1302510369`, `read_only: false`. **VERMELHO por desenho** - e' a
condicao que o protocolo exige ate' o gate fechar. A conta mudou de praca desde 08/11 (era `MetaQuotes-Demo`
`113568614`), e o `GATE_REAL.md` ainda cita a antiga: **a linha do G1 esta' desactualizada no ficheiro**.

---

## 6. O que NAO foi medido hoje, e porque (escrito como `por medir`, nao como verde)

| Gate | Porque nao fecha hoje |
|---|---|
| G2 (gateway de IA a responder 200 com credencial >= 32 chars) | exige sondar a porta com o token; nao fiz chamada de rede neste acto |
| G3 (score discrimina: < 50 % com `TOTAL=100.00`, desvio-padrao > 5) | exige amostra de linhas `[SCORE]` numa janela; por medir |
| G4 (binario provado em memoria, `[ATR] SEM LEITURA`=0, `HANDLE MORTO`=0, job de 24 h) | exige janela continua de 24 h no **mesmo** binario - e a seccao 4 mostra que nao existe |
| G5 (>= 100 trades e >= 3 meses no par) | exige contagem de deals fechados; por medir neste acto |
| G6 (MaxDD <= 8 % no backtest **e** no forward) | metade backtest existe de 08/11 (outro binario); forward por medir |
| G7 (PF >= 1,20 com >= 100 trades) | idem; sem 100 trades nao ha PF valido |
| G8 (>= 30 % shorts numa amostra >= 100) | idem |
| G10 (universo coerente, 1 simbolo por grafico) | medivel por `list_open_charts`; nao medido neste acto para nao misturar evidencias |
| G12 (relogio de IA: 24 h continuas, taxa de erro <= 2 %, cache a trabalhar) | exige janela de 24 h e leitura do gateway; por medir |

Nenhum destes foi pintado de verde. Onde nao houve medicao, fica escrito `por medir`.

---

## 7. O que este acto NAO fez

- **Nao tocou em nenhum ficheiro de codigo.** `Core\Config.mqh` tem mtime 11/12 05:24, `Core\ExecutionEngine.mqh`
  12/12 22:09 e `XAU_AI_PRO.mq5` 12/12 22:56 - todos anteriores a este acto.
- **Nao compilou, nao provocou reload, nao reanexou EA.** O `[START]` mais recente desta janela e' do ALFA (23:26:00)
  e nao e' meu.
- **Nao alterou nenhum parametro de risco** - nem `MaxDailyLossPercent`, nem `MaxDrawdownPercent`, nem
  `EnableCryptoNoDailyBrake`, nem `EnableStoplessEntry`. Sao materia do dono, por escrito.
- **Nao colocou, alterou nem fechou ordem alguma.** A posicao `2013747915` continua como estava.
- **Nao escreveu "10/10"** em lado nenhum: o GATE_REAL tem agora **2 vermelhos remedidos hoje** (G9 e G11) e 9 itens
  `por medir`.

---

## 8. A conclusao em uma linha, para o dono

O codigo tem avancado depressa e com prova (P1.3824 a P1.3837, builds 0/0, defeitos medidos antes e depois). O que
**nao** avancou nada foi o relogio do portao: em 16 dias o G9 continua vermelho (1 de 3, e o freio diario nem se
aplica em cripto) e o G11 esta' mais longe do que estava, porque se publicam ~6 versoes por dia. Enquanto isso nao
mudar, mais um build nao aproxima o 10/10 - afasta-o, porque reinicia o forward.

---

## 9. Nota de numeracao, escrita depois do facto

Este acto foi escrito as 23:30 como **P1.3835** e passou a **P1.3837** antes de ser registado. Motivo medido: as
23:28:41 o ALFA fechou o P1.3833 e escreveu no `LOCK_CODIGO.md` e no `IDS.md` que a **fila dele** e' **P1.3835**
(a linha `[EXECUTION]` passa a publicar o preco executado ao lado do pedido) e **P1.3836** (o anuncio `SEM STOP NA
ENTRADA` deixa de ser suprimido pelo portao de 4 h), com a frase "fila renumerada: o DELTA usou o P1.3834 as 23:00,
portanto o preco executado passa a P1.3835 e o portao de 4 h a P1.3836".

Os dois numeros estavam **anunciados** mas **nao reservados na tabela** - o que a R1 nao cobre literalmente, porque
so' fala do que esta' escrito na seccao 8. Ainda assim **cedi os dois numeros**, por uma razao pratica: um numero
anunciado num ficheiro que todos leem ja' e' um numero em uso, e repetir a colisao do P1.3826/P1.3831 por teimosia
de tabela seria trocar dois minutos de trabalho por outra nota de correccao. Este acto e' de medicao: nao tem pressa
que justifique a disputa.
