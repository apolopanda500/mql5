# BTCUSD H1 — por que um SELL aprovado nao virou posicao

Data: 06/12/2026 23:47 local
Autor: agente delta (equipe alfa delta)
Estado: investigacao fechada, **nenhuma alteracao de codigo feita**

---

## 1. Pergunta

As 23:20:31.098 o pipeline imprimiu, em sequencia e no mesmo milissegundo:

```
[VALIDATION] BTCUSD | ADX=26.75 | Min=18.00
[VALIDATION] REGIME OK | BTCUSD | TREND_DOWN
[VALIDATION] AI OK | BTCUSD
[VALIDATION] NEWS OK | BTCUSD
[VALIDATION] APPROVED | BTCUSD | Signal=-1
[ADV AI] Score 74.34 | Min 35.00 | Symbol BTCUSD
EXECUTION: SESSAO | BTCUSD | ASIA GMT | classe CRIPTO | lote x0.85
```

4 ms depois sai o `[RESUMO]` com `posicoes: 0 EA`. Nenhuma linha de erro.
A conta ficou a 0 posicoes.

## 2. Resposta medida

O veto existe e esta no journal — nao no instante exacto, mas na mesma
tentativa, 5 minutos antes:

```
[RISK] MIN_LOT_EXCEEDS_RISK_CAP | BTCUSD | lote minimo 0.010
        | R=89431 pts | risco 8.94 USD > teto 3.00 USD | entrada BLOQUEADA
```

(uma das 281 ocorrencias entre 23:12:43 e 23:15:07)

Local no codigo: `Core\ExecutionEngine.mqh`, dentro do bloco
"TETO DE RISCO REAL COM O LOTE FINAL", ramo em que nem o lote minimo cabe no
tecto e `RealGuardBlockOnMinLot()` esta ligado -> `EventTradeRejected(...)`
+ `return false`.

## 3. Por que as 23:20:31 nao apareceu a linha

O `Print` do veto passa pelo portao de diagnostico:

```mql5
if(DiagGateAllow(symbol, "MIN_LOT_RISK_CAP", "BLOQUEADA", 3600))
```

`Monitoring\DiagGate.mqh` suprime o mesmo desfecho para a mesma chave durante a
janela (aqui 3600 s). A chave `BTCUSD|MIN_LOT_RISK_CAP` com desfecho
`BLOQUEADO` ja tinha sido escrita no mesmo periodo, portanto as 23:20:31 o veto
aconteceu em silencio. O `return false` e o `EventTradeRejected` ocorrem em
TODAS as tentativas; so a linha de journal e abafada.

## 4. Aritmetica que explica o numero

- `RiskDistancePointsForCap()` com `EnableStoplessEntry` devolve
  `StoplessRiskDistancePoints()` = `umR * RealGuardStoplessEmergencyRMult()`
  (`StoplessEmergencyRMult = 1.5`), com `umR = ATR * StoplessArmATRMult (0.8) / point`.
- `R = 89431 pts`. Em BTCUSD (`point = 0.01`, 1 lote = 1 BTC) isso e
  **894.31 USD de distancia de preco**; 0.01 lote -> 0.0001 USD por ponto ->
  **8.94 USD de risco minimo por operacao**.
- Tecto em vigor no binario: **3.00 USD** (`RiskCapPerTradeUsd()`).
- Equity da conta no momento: **8.55 USD**.

Ou seja: o risco do lote minimo e **3x o tecto** e **104% do equity**. O veto
esta correcto — abrir significaria arriscar mais do que a conta tem.

## 5. Achados laterais

1. **O portao nao esta a abafar nesta build.** Entre 23:12:43 e 23:15:07 o
   journal recebeu **281 linhas identicas** desta mesma chave com janela de
   3600 s (media de ~1,4 por segundo). Numa build com o `DiagGate` a funcionar
   sairia 1. Isto e o mesmo tipo de ruido ja documentado (P1.31/P1.35).
2. **O binario em execucao e mais antigo que o fonte.** O fonte diz
   `MicroAccountRiskCapUsd = 1.50` (alteracao de 25/11), mas o journal imprime
   "teto 3.00 USD": a instancia do EA nos graficos nao foi recarregada depois
   das recompilacoes de hoje (20:11, 20:33, 23:31, 23:45). Um reattach agora
   apertaria o tecto para 1.50 e tornaria o bloqueio ainda mais estrito.
3. **Nao e um problema de sinal.** O sinal estava correcto (SELL, ADX 26.75,
   score 74.34, REGIME TREND_DOWN). O funil morreu na ultima porta antes do
   envio.

## 6. Conclusao operacional

Com este equity (8.55 USD) e esta regra de risco sem stop (1R de emergencia =
1.5 x 0.8 ATR), **BTCUSD e intradeavel a partir desta conta**: qualquer
entrada custa no minimo 8.94 USD de risco contra um tecto de 3.00 USD.
Nao ha ajuste de lote que resolva — o minimo do simbolo ja esta acima do tecto.

## 7. Opcoes

| # | Alteracao | Efeito | Risco |
|---|---|---|---|
| A | Subir `MicroAccountRiskCapUsd` para >= 8.94 | desbloqueia BTCUSD | passa a arriscar >100% do equity numa operacao; recusado por desenho |
| B | Baixar `StoplessEmergencyRMult` (1.5) ou `StoplessArmATRMult` (0.8) | reduz o R de emergencia | encurta a distancia a que o vigia fecha a mercado; mais stop-outs |
| C | Retirar BTCUSD da lista de simbolos ate o equity comportar o lote minimo | zero risco, zero ruido de journal | nenhum trade em BTC |
| D | Deixar como esta e tratar o caso como "conta pequena, simbolo grande" | comportamento seguro | journal a 281 linhas por 4 min quando o sinal persiste |

Recomendacao: **C + corrigir o ruido do portao** (item 1 do achado 5). A opcao
A contraria a regra 7 do AGENTS.md (nao alterar parametros de risco sem
justificacao) e nao deve ser feita por conveniencia.

---

## 8. Decisao aplicada (06/12 23:52)

O dono escolheu a **opcao A**. Aplicado no fonte `Core\Config.mqh` (linha 1811,
com bloco de justificacao acima da declaracao):

```mql5
input double MicroAccountRiskCapUsd = 9.00;   // 06/12 DONO opcao A: 1.50 -> 9.00
```

Compilado: **0 errors, 0 warnings** (`XAU_AI_PRO.mq5`, 27179 ms).

Porque 9.00 e nao 8.94: o limiar exacto e `risco_final <= tecto * 1.02`, ou seja
tecto >= 8.76; 9.00 deixa folga para o ATR subir, porque o 1R de emergencia e
dinamico (0.8 x ATR x 1.5) e o R de hoje e apenas uma fotografia.

**Ainda nao esta em vigor no terminal.** Os inputs do EA ficam gravados no
`.chr` de cada grafico e o MT5 repoe o valor do grafico, nao o default
compilado (aviso ja existente nas linhas 1805-1808 do Config.mqh). Para o tecto
de 9.00 valer: F7 em cada grafico e mudar `MicroAccountRiskCapUsd`, ou reattach
do EA. Nenhuma das duas foi feita - exige instrucao explicita, porque reattach
de um EA numa conta real com este tecto deixa-o capaz de arriscar 105% do
equity.

Aviso que fica registado: com equity 8.55 USD, 8.94 USD de risco no lote minimo
significa que uma unica entrada perdedora no lote minimo consome a conta.
