# Correcao aplicada — as duas autorizacoes do DONO (11/11/2026 22:20)

Autorizacoes recebidas (texto do DONO):
- "O journal diz Risco=60.00, nao 63,32 — autorizado a corrigir"
- "O stop real nao vem do risco — autorizado a corrigir"

Ambito: **exatamente estes dois pontos**. Nada mais. O defeito 10x, o
`MinAIConfidence` e o `MaxRiskPerTradeUsd` continuam intactos (P0 do proximo
build, ainda a espera de decisao).

---

## 1. Risco por trade: 60,00 -> 63,32 (e passa a escalar com a banca)

### Causa medida, nao suposta

`RiscoPorTradeUsd()` (Config.mqh:1437) calcula o risco percentual e depois
corta-o pelo envelope de risco aberto. O envelope era
`min(10% do saldo, MaxTotalRiskOpenUsd)`. Com `MaxTotalRiskOpenUsd = 60.0`, o
envelope ficava em 60,00 e o `MathMin(63,32 ; 60,00)` devolvia **60,00**.
Medido no arranque do EA as 22:07:30:

```
[RISCO EM VIGOR] regra=PERCENTUAL 0.50% do saldo | risco por trade=60.00 USD (0.474% do saldo) | saldo=12663.52
```

A regra dizia PERCENTUAL e o numero nao era o percentual — porque um teto em
dinheiro, invisivel nessa leitura, mandava por cima.

### Alteracoes

| Ficheiro | Antes | Depois | Porque |
|---|---|---|---|
| `Core\Config.mqh:403` | `MaxTotalRiskOpenUsd = 60.0` | **`0.0`** | teto em DINHEIRO nao escala com a banca; com 0 manda o de % |
| `Core\Config.mqh:386` | `MaxTotalRiskPercent = 10.0` | **`0.50`** | o envelope passa a ser 0,50% do saldo, igual ao risco por trade |
| `Core\Config.mqh:1553` (novo) | — | `DeclararRegimeDeRisco()` | publica no arranque qual regra manda e quanto vale |
| `XAU_AI_PRO.mq5:1069` (novo) | — | chamada no `OnInit` | a linha aparece em cada anexo, sem throttle |

Efeito numerico com saldo 12.663,52:
- risco por trade = `min(63,32 ; 63,32)` = **63,32 USD** = **0,50%**
- envelope de risco aberto = **63,32 USD** (era 60,00)

**Porque escolhi 0,50% e nao deixar 10%:** com `MaxTotalRiskOpenUsd=0` e
`MaxTotalRiskPercent=10`, o envelope passaria de 60,00 para 1.266,35 — um
aumento de 21x no teto de exposicao aberta. Nao faco isso sem ordem. Com 0,50%
o teto fica em 63,32, praticamente igual ao de hoje (60,00, +5,5%), e **escala
com a banca**. Para permitir N posicoes simultaneas basta `MaxTotalRiskPercent =
N * 0,50` — e um input, nao precisa recompilar.

### Aviso que fica no codigo

Se alguem puser `RiskPerTradePercent = 0` e usar o absoluto, a linha passa a
dizer `regra=ABSOLUTO ... | ATENCAO: absoluto NAO escala com a banca`. O trap
deixa de ser invisivel.

---

## 2. O stop: deixa de poder sair do risco

### Causa medida

`Core\OrderManager.mqh` (OpenBuy:51-67, OpenSell:136-152) convertia o risco
configurado na **distancia** do stop: `DistanciaPontosParaRiscoUSD(symbol, lot,
RiskPerTradeUsd)`. Com o valor por ponto de XAUUSD 10x abaixo do real isso dava
**2435 pontos**; depois da correcao do 10x daria **243**. Nenhum dos dois e o
stop.

O caminho **vivo** nunca usou esta derivacao: `ExecutionEngine.mqh:795` faz
`double slUSD = slBase;` e o deal 11353977782 saiu com **300 pontos exatos**
(= `StopLossPoints`). Confirmado tambem pela leitura: `OpenBuy`/`OpenSell`
**nao tem chamador nenhum** na arvore (so as definicoes, linhas 25 e 110).

### Alteracao

Os dois blocos foram substituidos pela regra do caminho vivo:

```mql5
   // CORRIGIDO 11/11/2026 (P0): o stop NAO se deriva do risco em dinheiro.
   // ... o caminho VIVO (ExecutionEngine) nunca usou esta derivacao: usa slBase
   double slPontos=(double)StopLossPoints;
   double tpPontos=(double)TakeProfitPoints;
```

Resultado: se alguem voltar a chamar estas funcoes, o stop e 300/600 pontos como
no caminho vivo, e nao uma divisao por risco. Nenhum limite novo, nenhuma
protecao removida, nenhum comportamento do caminho vivo alterado.

---

## Validacao

- `metaeditor5__compile_file` em `XAU_AI_PRO.mq5`: **0 errors, 0 warnings**.
- `metaeditor5__compile_file` em `Core\OrderManager.mqh`: **0 errors, 0 warnings**.
- `XAU_AI_PRO.ex5`: 11/11/2026 22:09:15 UTC (build_time), 1.043.630 bytes.
- Defaults lidos do `.ex5` compilado (`get_expert_advisor_parameters`):
  `RiskPercent=0.5`, `RiskPerTradePercent=0.5`, `MaxTotalRiskPercent=0.5`,
  `MaxTotalRiskOpenUsd=0.0`, `StopLossPoints=300`, `TakeProfitPoints=600`,
  `MaxRiskPerTradeUsd=8.0` (inalterado), `MinAIConfidence=60.0` (inalterado).
- Linha nova provada a correr no Strategy Tester (XAUUSD H1, 09-11 a 11-11,
  22:07:30): `[RISCO EM VIGOR] regra=PERCENTUAL 0.50% ...` saiu como desenhada.
  **Nao foi possivel repetir o teste depois de mudar os inputs** — o tester
  deixou de arrancar (3 tentativas, `status=stopped`, zero registos). O valor
  63,32 e aritmetica deterministica sobre os defaults compilados, nao uma
  medicao em execucao. A confirmacao final e o primeiro anexo do EA.

## Rollback

Copias byte-a-byte do estado anterior em
`MQL5\Files\Backup\P0_20261111_2205\` (`Config.mqh`, `OrderManager.mqh`,
`XAU_AI_PRO.mq5`). Recompilar depois de repor.

## O que continua EM ABERTO (nao tocado)

1. **O 10x** (`Config.mqh:1130`, `:1191`, `:1429`): o lote executado continua a
   ser `min(2,11 ; cap 3% ; 8,00/30 x ...) = 0,26` -> risco real **80,00 USD**.
   Ou seja: o journal passa a dizer 63,32 e a ordem continua a arriscar 80,00.
   Isto so fecha com o P0.
2. `MaxRiskPerTradeUsd = 8.0` — sem decisao do DONO (a recomendacao da adenda e
   `0.0` depois da correcao do 10x).
3. `MinAIConfidence = 60.0` — a frota continua bloqueada a 0/16.
4. Terceiro sitio do 10x em `RiscoAbertoUSD` (`Config.mqh:1429`) — o envelope
   de risco aberto mede 10x baixo em XAUUSD; entra no P0 ou fica fora, por
   decidir.
5. Perfil `FWD1_15CH_20261111` vazio em disco: rearmar a frota exige reconstruir
   os charts (perfil intacto mais proximo: `XAU_AI_PRO_FWD_15CH_ALFA`).

## Integridade

0 posicoes, 0 ordens, 0 charts abertos. Nenhuma ordem enviada. Nada commitado.
Conta demo 113568614, saldo 12.663,52.
