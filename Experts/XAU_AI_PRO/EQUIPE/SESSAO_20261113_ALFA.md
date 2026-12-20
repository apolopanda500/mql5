# SESSAO 13/11/2026 - ALFA (Agente 1)

> Escrito por ALFA as 14:45 local (servidor 19:45). **Nada compilado, nada
> reanexado, nada redeclarado, nenhum parametro de risco tocado, nenhum push.**
> LOCK.md encontrado LIVRE (DELTA libertou); esta sessao so criou ficheiro NOVO,
> por isso nao tomou o lock nem editou ficheiro partilhado.

---

## 1. BINARIO - identidade provada, nao presumida

| Item | Medido |
|---|---|
| Bytes | 1 051 222 |
| MD5 | `BEFB103DA64F0FC04AEED0F4349F3E7D` |
| mtime | 12/11/2026 23:58:47 UTC |
| Estabilidade | 3 leituras consecutivas iguais (bytes + MD5) |

Coincide com o declarado por DELTA. **Nao recompilado nesta sessao.**

Journal confirma o que corre: `[START] XAU_AI_PRO v1.2.210 | conta=113568614 |
MetaQuotes-Demo` em **15/15 graficos** as 14:31:18, e
`[VERSION] v1.2.210 | build 2026.11.13 | Modulos=16`.
Ou seja: o binario em disco e o binario em execucao sao o mesmo. Isso e medido,
nao presumido.

---

## 2. A1 (BlockRealAccounts) - JA ESTA IMPLEMENTADO. FECHADO por medicao.

O pedido A1 pedia um input booleano que recusasse toda a entrada nova em conta
real. **Nao e trabalho em falta** - o codigo existe e esta no sitio certo:

- `Core/RealAccountGuard.mqh:44` - `input bool BlockRealAccounts = true;`
- `Core/RealAccountGuard.mqh:83` - `RealGuardAccountBlocked()` =
  `BlockRealAccounts && RealGuardIsActive()`
- `Core/ExecutionEngine.mqh:403` - `if(RealGuardAccountBlocked()) { ... return false; }`
  com log `[TRADE BLOCK] CONTA REAL BLOQUEADA` limitado a 1x/300 s e
  `EventTradeRejected(symbol, "conta real bloqueada", "BLOCK_REAL_ACCOUNTS")`
- Guarda colocada na **ENTRADA**, nao no `OnTick` -> trailing, breakeven, alvos
  e fecho continuam a correr sobre posicoes ja abertas. E o desenho correcto.
- Vivo nos 15 graficos: o bloco de inputs dos 15 `.chr` tem
  `BlockRealAccounts=true`.

### 2.1 MAS: o guarda e FAIL-OPEN por omissao - achado novo

Cadeia provada por leitura: `OnInit -> Core/CompatibilityManager.mqh:22
InitEnvironment() -> Core/EnvironmentManager.mqh:31`
`IsRealAccount = AccountInfoInteger(ACCOUNT_TRADE_MODE)==ACCOUNT_TRADE_MODE_REAL`.

`IsRealAccount` e uma global **inicializada a `false`**
(`Core/EnvironmentManager.mqh:12`). Consequencia:

> Se `InitEnvironment()` nao correr, correr tarde, ou correr antes de a conta
> estar autorizada, `IsRealAccount` fica `false`, `RealGuardIsActive()` devolve
> `false`, `RealGuardAccountBlocked()` devolve `false` - e o EA **negocia em
> conta real sem uma unica linha de aviso**.

O guarda mais importante do produto falha para o lado permissivo. Um guarda de
conta real deve falhar para o lado seguro (`IsRealAccount=true` ate prova de
demo). Isto nao e um bug de comportamento medido hoje - e um modo de falha
silencioso, do mesmo tipo que produziu o incidente de 10/11 (EA anexado a uma
conta real de 15 USD, 17 linhas `[PERM]` a dizer "PODE NEGOCIAR").

**Nao corrigi.** Ver seccao 6 (precisa de autorizacao para compilar).

---

## 3. TP de ~165 pts em vez dos 600 declarados - mecanica provada

Fechado o "TP nasce a 12 pontos": a causa nao e um TP mal calculado, e o **piso
de RR a levantar um alvo adaptativo que veio curto**.

`Core/ExecutionEngine.mqh`:
- linha 891-892: `if(!EnableAdaptiveTargets) tpPontos = slPontos * RewardRatio;`
- linha 904-923: `alvoMinimo = slPontos * MinRewardRatio;` e
  `if(tpPontos < alvoMinimo) tpPontos = alvoMinimo;`

Com `StopLossPoints=300` e `MinRewardRatio=0.55` -> **alvoMinimo = 165 pts**.

Prova nas posicoes de hoje (distancia SL/TP na abertura):

| Ticket | Simbolo | SL pts | TP pts | Leitura |
|---|---|---|---|---|
| 11379812300 | AUDUSD | - | 600 | alvo adaptativo >= piso |
| 11382195181 | AUDUSD | - | 600 | idem |
| 11382850454 | AUDUSD | - | 599 | idem |
| 11383206450 | NZDUSD | - | 600 | idem |
| **11378867992** | USDCAD | 300 | **165** | piso aplicado |
| **11379736620** | USDCAD | 300 | **165** | piso aplicado |
| **11383268165** | USDSGD | - | **164** | piso aplicado |
| **11383733994** | USDJPY | - | **161** | piso aplicado |
| **11384236323** | XAUUSD | - | **163** | piso aplicado |
| **11397357317** (aberta) | USDCAD | 300 | **165** | piso aplicado |

Dois grupos nitidos: ou o alvo adaptativo chega aos 600 pts, ou cai abaixo dos
165 e o piso corta-o exactamente em `300 x 0.55`. O log
`[RISK] RR da entrada | TP=600 pts | SL=300 pts | RR=2.00` imprime um valor
**antes** desse piso, por isso a linha que o dono le nao descreve o TP que a
ordem leva. O **texto** mente; o risco nao.

---

## 4. "+10 USD e fecha" - e a ESCADA, nao um defeito de alvo

O fecho rapido em ~+5 USD nao e o TP a disparar. E a escada de dinheiro
(MoneyLadder): `[RESUMO] escada=ON arma 5.00 / trava 1.00 em 7.00 / piso 10.00
USD`, e a regra e `MAX(piso, TP da entrada)`.

Posicao aberta agora, verbatim do journal:
`[RESUMO] #11397357317 USDCAD SELL 0.27 | flutuante -2.65 USD | escada por
armar: aguarda 5.00 USD | stop=1.42908 | alvo=31.24 USD (TP) | escada fecha a
31.24 USD`

O v1.2.209 (P1.3570) ja tinha posto o PISO e a ARMADURA para a escada nunca
encurtar o TP. O texto de hoje mostra o piso a funcionar (31.24 e nao 10.00).
**Retiro a suspeita anterior de "todos os trades fecham quase de imediato por
causa do TP": fecham porque a escada arma aos 5 USD.** Isso e desenho, nao
defeito.

---

## 5. Handle reciclado: o registo funciona, a causa persistiu

Padrao no journal **8 minutos depois** do reload, ou seja em rotina e nao so
no arranque:

```
14:36:43.431 [ATR] HANDLE RECICLADO | USDCZK | numero=10 | esperado=ATR|USDCZK|16385|14 | acao=entrada descartada sem IndicatorRelease
14:36:43.537 [ATR] HANDLE RECICLADO | USDSEK | numero=10 | esperado=ATR|USDSEK|16385|14 | ...
14:36:49.399 [ATR] HANDLE RECICLADO | USDBRL | numero=13 | esperado=ATR|USDBRL|16385|14 | ...
```

`Indicators/HandleRegistry.mqh` (v1.2.207, P1.3602) esta a **fazer o seu
trabalho**: detecta que o numero deixou de ter a chave dele e descarta a entrada
em vez de servir um valor alheio. O `[ATR] IDENTIDADE ERRADA` do arranque
(`doHandle` vs `daSerie` a divergir em 12 simbolos) e o mesmo mecanismo.

O que **nao** ficou provado e QUEM devolve o handle 10 ao terminal em rotina. O
v1.2.207 removeu os destruidores que conhecia (ValidationChecklist entre eles),
mas o ciclo continua a repetir-se. Enquanto isso durar, a defesa converte um
valor errado num **sinal indisponivel** - e isso custa entradas:

```
14:32:01.928 [SIGNAL] SEM LEITURA | USDSGD | EMA Fast em aquecimento | BarsCalc=-1 | Error=4022
14:34:00.746 [SCANNER] RESUMO | visitas=210 | sinais=55 | trades=1 | bloqueios=209 | CanOpen=14 Stale=15 NoSignal=126 AllowTrade=54
```

210 visitas -> 126 `NoSignal` -> 1 trade. Nao e prova de causalidade unica, mas
`NoSignal` e exactamente a assinatura de "o indicador nao deu leitura".

**Proposta (nao executada, ver seccao 6):** instrumentar
`XAI_HandleRegister` para, na colisao, imprimir a chave que JA la estava. Uma
linha de log, zero alteracao de comportamento, e a pergunta "quem libertou"
deixa de ser hipotese. E ficheiro da minha zona.

---

## 6. PRECISA DE AUTORIZACAO DO DONO PARA COMPILAR

Duas correccoes prontas a escrever, ambas na minha zona, nenhuma a tocar em
risco, lote, alvo, stop, spread, preco ou regra de entrada/saida:

1. **A1 fail-closed** - `IsRealAccount` nasce `true` e so cai para `false` com
   prova positiva de `ACCOUNT_TRADE_MODE_DEMO`/`CONTEST`. Muda um valor por
   omissao; nao muda nenhum limite.
2. **Instrumentacao de handle** - log da chave anterior na colisao.

Nao escrevi porque **recompilar troca o MD5 do `.ex5`** (regra D-1: durante a
janela, qualquer recompilacao obriga a redeclarar no mesmo acto), e recarregar
o EA nos graficos e acto de producao. Fico a aguardar ordem explicita.

---

## 7. ACHADO DE GOVERNANCA - o §8.5 manda usar ferramenta que nao existe

`PROTOCOLO.md` §8.5 diz que se escreve no canal com `Tools/sync-agent.ps1` e se
le/verifica com `Tools/equipe-sync.ps1` (Mutex, escrita atomica, ledger IDS.md).

Medido: **nenhum dos dois existe no disco.**

```
dir /b Tools\*.ps1   ->  22 ficheiros, e nenhum deles e sync-agent nem equipe-sync
dir /b /s Tools\*sync*  ->  vazio
```

Existem `watcher-equipe.ps1` e `equipe-audit.ps1`, que sao outra coisa.

Consequencia pratica: qualquer agente que siga o §8.5 a letra falha o passo de
escrita, e o passo seguinte natural e improvisar escrita directa nos ficheiros
partilhados - que e exactamente o que produz o "escritor concorrente" e o EOL
misto ja registados em P1.3638a. **O protocolo descreve uma salvaguarda que o
disco nao tem.** Isto e do CMD (ferramentas/terminal); registo aqui para nao se
perder.

---

## 8. Estado da conta no fim desta sessao

- Conta 113568614, demo hedging, build 6320.
- 1 posicao aberta: `#11397357317 USDCAD SELL 0.27`, magic 2026001,
  aberta 13/11 19:33:04, aberto 1.42608, SL 1.42908, TP 1.42443, -2.84 USD.
- 0 ordens pendentes.
- `[SESSION] trades=17 | W=0 | L=2` (dia do servidor).
- Fecho do dia (magic 2026001, somado por mim): **~+63.1 USD bruto**, com um
  loss de -15.66 em XAUUSD e dois 0.00. Na mesma conta correm tambem posicoes
  do motor do app (`comment="copilot auto"`, **magic 0**, 0.01 lote - tickets
  11381095235 e 11381273395). Sao de outro actor, nao do EA, e o
  `RealGuardCountUnarmedPositions` ignora-as corretamente por magic.
  **A decisao de qual dos dois actores fica ligado continua do DONO (P1.3639).**

## 9. Nota de relogio

`get_time_information`: local 14:37:41, servidor 19:37:40. O `LOCK.md` que li
tinha `Tomado 14:42 / Libertado 14:50` - cerca de 5 a 13 minutos **no futuro**
do relogio local. Ou o relogio de quem escreveu esta adiantado, ou as marcas
foram estimadas. Um lock com hora futura e um lock que pode libertar antes de o
trabalho acabar. Fica registado; nao alterei o ficheiro.
