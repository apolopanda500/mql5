# RiskWatch — alertas dinâmicos de risco (MQL5)

Sistema de alertas de risco para MetaTrader 5 que **não negocia**: lê conta,
posições e ordens pendentes, recalcula os limiares a cada ciclo e avisa quando
o risco muda de patamar.

## Porque não existem preços fixos

Um nível em USD (ex.: "avisa-me se o BTC cair abaixo de 45.000") deixa de
significar risco no instante em que a volatilidade ou a exposição mudam. Aqui
todos os limiares são **relativos**:

| Camada | O que mede | Limiar |
|---|---|---|
| Conta | perda flutuante em % do balance | 3% aviso / 6% crítico |
| Conta | margin level | 300% aviso / 150% crítico |
| Símbolo | break-even do cluster e distância em ATR | informativo |
| Símbolo | preço estimado de liquidez (stop out) | informativo, em ATR |
| Símbolo | **exposição potencial** = posições + pendentes | 6 ATR aviso / 3 ATR crítico |
| Posição | distância adversa em ATR | 1,0 aviso / 2,0 crítico |

O ATR é lido do timeframe escolhido (por omissão H1) e recalculado no máximo
uma vez por barra por símbolo: o alerta acompanha a volatilidade real sem
gastar CPU em cada tick.

## Alerta de toque na linha (som)

Além dos patamares de risco, o preço é comparado com cada nível vigiado e o
alerta com som dispara **no instante em que o preço toca a linha**:

| Linha | Origem |
|---|---|
| `RW_BE_<símbolo>` | break-even do cluster (desenhada no gráfico) |
| `RW_STOPOUT_<símbolo>` | preço estimado de liquidez |
| `RW_ATR_<ticket>` | nível a `WarnATR × ATR` contra a posição |
| qualquer `OBJ_HLINE` do gráfico | linha horizontal desenhada pelo utilizador |
| 2+ `OBJ_HLINE` com o **mesmo nome-base** (`FAIXA1_TOPO`/`FAIXA1_FUNDO`) | faixa (zona) com um só alarme ao entrar |
| 2+ `OBJ_HLINE` com a **mesma Descrição** | faixa (zona) com um só alarme ao entrar |

- a verificação de toque corre em **cada tick** (`TouchCheck`), fora do throttle
  de avaliação: o som sai no tick do cruzamento, não até 2 s depois;
- usa o **Bid**, que é o preço que o gráfico mostra;
- deteta cruzamento (lado anterior ≠ lado atual), por isso não repete enquanto o
  preço ficar do mesmo lado da linha;
- **sem cronómetro**: o alerta não volta por tempo. Depois de tocar, a linha fica
  silenciosa até o preço se afastar `TouchRearmATR × ATR` (0,20 por omissão); se o
  preço ficar a roçar na linha, não há rajada de avisos;
- quando um nível é recalculado (ATR mudou, cluster alterado), a referência é
  rearmada no preço atual, para não inventar um toque que não existiu;
- `WatchChartLines=false` desliga a vigilância das linhas do utilizador;
  `ChartLinePrefix` limita a apenas linhas com esse prefixo (ex.: `NIVEL_`);
- as linhas `RW_*` do próprio EA são ignoradas para não duplicar o alerta.

### Modo "só linhas" (sem ATR, sem % do balance)

`RiskAlerts=false` desliga **todas** as camadas calculadas — perda % do balance,
margin level, exposição, distância em ATR por posição, break-even e liquidez. Ficam
só as linhas horizontais desenhadas por você no gráfico, mais o aviso de fecho.

Cada linha é um alarme independente:

1. desenhe uma linha horizontal no gráfico e ponha-a no preço que quer vigiar;
2. duplo clique na linha → **Descrição** → o texto que deve aparecer no alerta
   (ex.: `Suporte 47450`); se ficar vazio, o alerta usa o nome do objecto;
3. quando o Bid cruzar essa linha, sai `Alert` + som:
   `BTCUSD TOCOU Suporte 47450 | nivel 47450.00 | preco 47449.80 | veio por cima`;
4. mover a linha para outro preço rearma o alarme nesse novo preço.

`ChartLinePrefix` limita o alarme a linhas com esse prefixo no nome (ex.: `NIVEL_`),
útil quando há linhas de outros indicadores no gráfico.

O journal confirma o ciclo de vida de cada alarme, sem precisar de `Verbose`:

```
[RW] alarme armado   | Alarme acima 47530 | nivel 47530.05 | BTCUSD | canais=journal+som
[RW][AVISO] BTCUSD TOCOU Alarme acima 47530 | nivel 47530.05 | preco 47529.15 | veio por cima
[RW] alarme removido | Alarme acima 47530 | a linha ja nao existe no grafico
```

Linhas cujo nome começa por `RW_` são ignoradas de propósito — esse prefixo é
reservado aos níveis que o próprio módulo desenha.

### O journal só afirma o que foi verificado

O journal é prova, não decoração; por isso nenhuma linha promete o que o módulo
não confirmou:

- `canais=` mostra os canais **configurados** (`journal`, `+som`, `+janela`,
  `+push`) — nunca "som" quando `Sound=false`;
- se o som falhar (ficheiro inexistente), sai **uma** linha
  `[RW] som indisponivel | ficheiro=alert2.wav | o alerta segue no journal sem som`
  em vez de deixar o operador à espera de um som que não vem;
- `margin_level=n/a (sem margem usada)` quando não há margem, em vez do falso
  `0.0%` (que parece ruína sem haver posições);
- o motivo da remoção é **verificado no gráfico**: `a linha ja nao existe no
  grafico` só aparece quando a linha desapareceu mesmo; se ela continua lá mas
  passou a fazer parte de uma faixa, o journal diz isso;
- o banner mostra o que foi **pedido**; se o terminal não puder cumprir (push com
  notificações desligadas), sai uma linha a dizer que o push não vai sair;
- o aviso de fecho (`CloseAlerts`) fecha as contas com **taxa** incluída:
  `resultado = bruto + swap + comissão + taxa`, porque um resultado sem a taxa
  anunciaria mais dinheiro do que o que ficou na conta;
- `Comment()` do gráfico usa `flutuante=X (Y% do balance)` com o **sinal do
  próprio resultado** (antes um lucro aparecia como percentagem negativa) e
  `margin=n/a` quando não há margem usada;
- `break-even do cluster` diz `neutro (compras = vendas)` quando não há direção
  líquida — nunca "vendido" por omissão; nesse caso a liquidez **não** é
  estimada (um livro equilibrado não tem lado de liquidação);
- `liquidez a N ATR` acima de 100 ATR diz `preço omitido (longe demais para ser
  útil)` em vez de opinar sobre o tamanho da exposição.

### Faixa entre duas linhas (uma zona, um alarme)

Para vigiar uma **zona de preço** em vez de um nível exato, desenhe as duas
linhas (topo e fundo) e diga ao EA que são a mesma zona. Há **duas formas**, e a
primeira não precisa de escrever Descrição nenhuma.

**Forma 1 — pelo nome do objecto (preferida, sem Descrição):**

1. dê às duas linhas um nome com um prefixo comum terminado em `_`, por exemplo
   `FAIXA1_TOPO` e `FAIXA1_FUNDO` (ou `SUPORTE_A_TOPO` / `SUPORTE_A_FUNDO`);
2. a chave da faixa é o nome **sem o último segmento**: `FAIXA1_TOPO` →
   `FAIXA1`, `FAIXA1_FUNDO` → `FAIXA1`; as duas caem na mesma zona;
3. o journal confirma (o rótulo é a Descrição, se existir, senão a chave):
   `[RW] faixa armada | FAIXA1 | 47615.00 a 47715.00 | BTCUSD | um aviso ao entrar`;
4. quando o Bid **entra** na zona (vem de fora para dentro) sai **um** aviso:
   `[RW][AVISO] BTCUSD ENTROU na faixa FAIXA1 | 47615.00 a 47715.00 | preco 47713.85`;
5. dentro da faixa não há mais avisos — só volta a avisar depois de o preço sair
   da zona com margem `TouchRearmATR × ATR` e voltar a entrar.

**Forma 2 — pela Descrição (quando não quer mexer nos nomes):**

1. duplo clique na linha de cima → **Descrição** → ex.: `Faixa 47300-47400`;
2. duplo clique na linha de baixo → **Descrição** → **o mesmo texto**;
3. o resultado no journal é o mesmo, com a Descrição como rótulo:
   `[RW] faixa armada | Faixa 47300-47400 | 47300.00 a 47400.00 | BTCUSD | um aviso ao entrar`.

**Precedência e regras, sem ambiguidade:**

- o **nome** manda: primeiro o EA agrupa pelo nome-base (`FAIXA1`); só as linhas
  que **não** formaram faixa pelo nome são depois agrupadas pela Descrição igual;
- **2 ou mais** linhas com a mesma chave = uma faixa, com um só alarme; os alarmes
  individuais dessas linhas são removidos (não há aviso duplicado);
- chave **única** (ou nome sem `_`, ou Descrição vazia/única) = alarme de linha
  normal (toque no nível);
- linhas com o **mesmo preço** não formam faixa (a zona tem de ter altura);
- mover uma das linhas recalcula a faixa e rearma no preço atual;
- apagar uma das linhas devolve a outra a alarme de linha normal;
- atenção ao efeito colateral do nome: duas linhas com o mesmo prefixo passam a
  ser a mesma faixa, mesmo que não fosse essa a intenção — `SUPORTE_1` e
  `SUPORTE_2` fundem-se em `SUPORTE` (mesma coisa para `NIVEL_1`/`NIVEL_2`). Se
  quer dois alarmes separados, use nomes sem prefixo comum (`SUPORTE` e
  `RESISTENCIA`) ou prefira a Forma 2 com Descrições diferentes.

### Fecho de posição

`CloseAlerts=true` avisa com som sempre que uma posição fecha,
inclusive fechos parciais. Vem **desligado por omissão** no runner (só o toque
interrompe); ligue-o se quiser também o resultado de cada fecho:

`BTCUSD FECHOU 0.05 lotes | resultado 12.40 (bruto 12.50, swap 0.00, comissao -0.10) | equity 10246.26`

Usa `OnTradeTransaction` → `HistoryDealSelect`, ignora `DEAL_ENTRY_IN` e respeita
`MagicFilter` / `OnlyManual` / `SymbolFilter`.

### Exposição estrutural (ordens pendentes)

`ExposureAlerts=true` (por omissão) responde a uma pergunta que ATR e % do balance
não respondem: **se as ordens pendentes forem executadas, qual passa a ser o valor
de face contra o equity?**

Com alavancagem alta a margem é sempre minúscula (0,15 lotes de BTC consomem ~7 USD),
por isso a métrica não é margem, é valor de face e o custo de um movimento adverso
de 1%:

```
[RW][AVISO] BTCUSD: 3.00 lotes pendentes em 3 ordem(ns) | total 4.15 lotes
  | exposicao 197271 (19.4x o equity) | movimento adverso de 1% custa 1972.71 (19.4% do equity)
```

Limiares: `ExposureWarnPct` (15% do equity num movimento de 1%) e
`ExposureCritPct` (40%). Fica **activa mesmo com `RiskAlerts=false`**, porque não
usa ATR nem percentagem de perda flutuante. Para silenciar: `ExposureAlerts=false`
— que é o valor em uso no runner, porque com as 3 pendentes paradas o aviso
repetia o mesmo texto de 30 em 30 minutos.

## Ficheiros

| Ficheiro | Papel |
|---|---|
| `MQL5\Include\RiskWatch\RiskAlertManager.mqh` | módulo reutilizável (`CRiskAlertManager`) |
| `MQL5\Experts\RiskWatch\RiskWatch.mq5` | runner fino: anexar a um gráfico e esquecer |
| `MQL5\Scripts\RiskWatch\RW_ClearCooldown.mq5` | limpa o cooldown para testar/ouvir alertas já |
| `MQL5\Scripts\RiskWatch\RW_DiagGlobals.mq5` | diagnostica escrita/leitura de GlobalVariable |

## Ritmo e ruído

- avaliação a cada `EvalSeconds` (2 s por omissão), disparada por `OnTick`,
  `OnTimer` e `OnTradeTransaction` (posição aberta/fechada reavalia de imediato);
- **um alerta por chave e por patamar** nas camadas calculadas, com `CooldownSec`
  (1800 s). Enquanto a condição persistir há um lembrete a cada 30 minutos, não
  um alerta por ciclo;
- **o toque na linha não usa esse cronómetro**: é um acontecimento, não um
  lembrete. Dispara no cruzamento e só volta depois de o preço se afastar
  `TouchRearmATR × ATR` do nível;
- histerese: ao entrar em crítico, o patamar de aviso fica marcado, para não
  alternar aviso/crítico a cada oscilação na fronteira do limiar;
- informativos (break-even, liquidez) ficam no log e no gráfico; só interrompem
  com `InfoAlerts=true`;
- cooldown em memória (autoritário) + `GlobalVariable` `RW_cd_*` como
  persistência entre reinícios do terminal.

## Reduzir alertas

Cada passo abaixo corta uma fonte de ruído sem perder o que interessa:

| Passo | Input | Efeito |
|---|---|---|
| 1 | `CooldownSec=1800` | o mesmo alerta volta no máximo 1x a cada 30 min (era 5 min) |
| 2 | `AlertPopup=false` | sem janela `Alert()`; o som e a linha `[RW]` no journal ficam (a janela duplicava cada aviso com uma linha `Alert:`) |
| 3 | `InfoAlerts=false` + `Verbose=false` | break-even, liquidez e resumo por posição não interrompem: ficam no gráfico |
| 4 | `RiskAlerts=false` | desliga ATR, % do balance e margin level |
| 5 | `ExposureAlerts=false` | desliga o aviso de exposição de pendentes, que repetia o mesmo texto de 30 em 30 min |
| 6 | `CloseAlerts=false` | sem aviso de fecho de posição: fica **só** o toque na linha |
| 7 | `TouchRearmATR=0.20` | depois de tocar, a linha só volta a avisar quando o preço se afasta 0,2 ATR (sem cronómetro) |

Configuração mínima — **só o toque na linha**:

```
CooldownSec   = 1800      // só afecta as camadas calculadas (que estão desligadas)
AlertPopup    = false
RiskAlerts    = false     // sem ATR, sem % do balance, sem margem
ExposureAlerts= false     // sem aviso de pendentes
InfoAlerts    = false
Verbose       = false
CloseAlerts   = false     // sem aviso de fecho de posição
TouchAlerts   = true      // som ao tocar nas linhas do grafico
WatchChartLines = true
TouchRearmATR = 0.20      // rearme por distancia, nunca por tempo
```

Fica no journal, para prova de vida e sem interromper:

```
[RW] RiskAlertManager iniciado | ... | cooldown=1800s | push=nao | toque=sim | linhas=sim | risco=nao | fecho=nao | rearme=0.20x
[RW] alarme armado | linha 'Suporte 47500' | nivel 47500.00 | BTCUSD | som ao tocar
```

Para voltar a ver risco calculado (ATR, % do balance, margem, exposição) basta
`RiskAlerts=true` / `ExposureAlerts=true`; o cooldown de 1800 s continua a
impedir repetições.

## Desenho no gráfico

Objetos com prefixo `RW_` no gráfico onde o EA está anexado (apenas o símbolo
desse gráfico, porque linhas pertencem ao gráfico):

- `RW_ATR_<ticket>` — linha a `WarnATR × ATR` contra a posição;
- `RW_STOPOUT_<símbolo>` — preço estimado de liquidez.

Tudo é removido em `OnDeinit`.

## Anexar o runner

1. Compilar `Experts\RiskWatch\RiskWatch.mq5` (0 errors, 0 warnings).
2. Anexar `RiskWatch.ex5` a um gráfico (os alertas cobrem **todos** os símbolos
   com posição; o desenho fica limitado ao símbolo do gráfico).
3. Ajustar inputs se necessário: `WarnATR`, `CritATR`, `LossWarnPct`,
   `LossCritPct`, `MarginWarn`, `MarginCrit`, `StopoutWarnATR`,
   `StopoutCritATR`, `CooldownSec`, `TouchRearmATR`, `CloseAlerts`, `Sound`, `Push`.
4. Para ouvir um alerta imediatamente: correr `RW_ClearCooldown.ex5` no
   gráfico, que apaga as `RW_cd_*` (só as camadas calculadas usam esse
   cooldown; o toque na linha não depende dele).

## Incluir dentro do XAU_AI_PRO (permanente)

Três pontos, sem tocar na lógica do EA:

```mql5
#include <RiskWatch\RiskAlertManager.mqh>

CRiskAlertManager g_risk;

// OnInit
g_risk.Init("", 0, false, PERIOD_H1, 14, 1.0, 2.0, 3.0, 6.0,
            300.0, 150.0, 20.0, true, 1800, false, true, "alert2.wav",
            true, false);

// OnTick (ou OnTimer)
g_risk.Evaluate();
g_risk.TouchCheck();   // toque na linha: som imediato, em cada tick

// OnDeinit
g_risk.Deinit();
```

Para o modo **só linhas** dentro do EA, os últimos argumentos passam a ser
`false, false` (`RiskAlerts=false`, `CloseAlerts=false`), e o rearme por
distância fica explícito:

```mql5
g_risk.Init("", 0, false, PERIOD_H1, 14, 1.0, 2.0, 3.0, 6.0, 300.0, 150.0, 20.0,
            true, 1800, false, true, "alert2.wav", true, false, false,
            6.0, 3.0, true, true, "", false, false);
g_risk.SetTouchRearm(0.20);   // 0 = avisa em cada cruzamento
```

> Recompilar o `XAU_AI_PRO` faz o terminal recarregar o EA nos gráficos onde ele
> está a correr. Com posições abertas, isso reinicia o estado interno do robô —
> por isso esta etapa exige autorização explícita. Enquanto não for feita, o
> runner `RiskWatch` cobre exatamente as mesmas verificações.

## Limites conhecidos

- Não substitui Stop Loss: avisa, não protege. Posição sem SL continua exposta.
- O preço de liquidez é uma estimativa isolada por símbolo (assume que a perda
  vem só dali); com várias posições correlacionadas o número real é pior.
- A exposição potencial usa a margem estimada por `OrderCalcMargin` ao preço
  atual; slippage e alargamento de spread não entram na conta.
- `Alert()`, `PlaySound()` e `SendNotification()` dependem das permissões e das
  opções de notificação do terminal.
- Não é aconselhamento financeiro nem garantia de resultado. Testar em demo.