# NOTA DELTA - P1.3814 / P1.3815 (11/12/2026)

Build publicado: **11/12/2026 05:41:13** | versao declarada **v1.2.320** (identity 1.520, sem bump)
`.ex5` **1 317 870 B**, MD5 **407D1B009ECCF4D9F320F536557DFE04** (o build de 00:20 era `D9C06E6EBEE0DD1ACAF4873E245607D7`)
Compilacao: **0 erros / 0 warnings**, 26 806 ms, X64 Regular.
`[START]` nos dois graficos: BTCUSD 05:41:13.897 | ETHUSD 05:41:13.962.

---

## 1. P1.3814 - modificar SL/TP por ticket, nunca por simbolo

### Defeito medido (journal do TERMINAL, canal Trades, dois dias seguidos)

```
10/12/2026 05:13:32.762  failed modify #0 buy 0  sl: 0.00, tp: 0.00 -> sl: 48499.39, tp: 48259.94 [Position doesn't exist]
11/12/2026 04:51:28.292  failed modify #0 buy 0  sl: 0.00, tp: 0.00 -> sl: 46491.67, tp: 46264.14 [Position doesn't exist]
```

Nas duas vezes o pedido saiu no **mesmo segundo** em que a posicao fechou por take profit
(10/12: deal `#1095132460` a 48259.75; 11/12: posicao `2012699538` fechou as 04:51:28).

Causa: `CTrade::PositionModify(symbol, ...)` resolve a posicao por `PositionSelect(symbol)`
**dentro** do pedido. Sem posicao selecionavel, o campo `position` do pedido vai a 0 e o
servidor recusa com ticket `#0` - a assinatura exacta das duas linhas acima.

### Correcao

`Core/PositionManager.mqh` - nova funcao antes de `TrailingStopATR`:

```mql5
bool ModifyPositionByTicket(ulong ticket, string symbol, double sl, double tp)
{
   if(ticket == 0) return false;
   if(!PositionSelectByTicket(ticket)) return false;   // ja fechou: nada a proteger
   ...
   if(MathAbs(sl - slAtual) < point * 0.5 && MathAbs(tp - tpAtual) < point * 0.5)
      return true;                                     // evita 10025 "no changes"
   return trade.PositionModify(ticket, sl, tp);
}
```

Quatro chamadas convertidas:

| Sítio | Antes | Depois |
|---|---|---|
| `Core/PositionManager.mqh:566` (`TrailingStopATR`) | `trade.PositionModify(symbol,newSL,tp)` | `ModifyPositionByTicket(ticket, symbol, newSL, tp)` |
| `Core/PositionManager.mqh:716` (`ApproxTakeProfit`) | idem por simbolo | idem por ticket |
| `Core/PositionManager.mqh:1288` (`ProtectPositionsOnDailyTarget`) | idem por simbolo | idem por ticket |
| `Management/BreakEven.mqh:220` | `trade.PositionModify(symbol, newSL, currentTP)` | `trade.PositionModify(ticket, newSL, currentTP)` |

Nenhum calculo de stop, alvo, lote, spread, RR, confianca de IA ou regra de entrada/saida
foi alterado. Muda apenas **como** o stop ja calculado chega ao servidor.

### Validacao

- Compilacao: 0 erros / 0 warnings.
- Reload: as duas instancias `[START] v1.2.320` as 05:41:13.
- **Pendente e decisiva:** so o primeiro fecho de posicao depois deste build prova que a
  linha `failed modify #0` desapareceu. Ate as 05:42 nao houve nenhuma modificacao pos-build
  no journal (`filter=modify` -> 0 registos).

### Erro de metodo do proprio agente, corrigido

A primeira aplicacao (05:30) ficou **incompleta**: duas edicoes ao mesmo ficheiro foram
enviadas em paralelo, a segunda escrita anulou a primeira, e a chamada do trailing em `:566`
continuou a ser `trade.PositionModify(symbol,...)`. So `:716` e `:1288` estavam convertidas.
Reconferido por leitura as 05:38:45 e corrigido antes deste build.

---

## 2. P1.3815 - tres baldes de posicoes no `[RESUMO]`

Medido as 05:31:06 no grafico ETHUSD: `posicoes: 0 EA (+0.00 USD) + 2 manual` quando a conta
tinha **uma** manual (ETHUSD 0.02, `reason=Client`) e **uma** do outro EA (BTCUSD 0.01,
magic 2026003). O contador somava em "manual" tudo o que nao tinha o magic desta instancia.

`Monitoring/OperatorBrief.mqh` passa a contar `EA` (magic desta instancia), `manual`
(magic 0) e `outro EA`.

Prova no journal do build de 05:41:

```
05:41:44.534 BTCUSD  posicoes: 1 EA (-1.39 USD) + 1 manual + 0 outro EA
05:41:44.629 ETHUSD  posicoes: 0 EA (+0.00 USD) + 1 manual + 1 outro EA
```

---

## 3. Numeracao e etiqueta de versao (correcao de rotulos)

| Item | Estava | Ficou | Motivo medido |
|---|---|---|---|
| ID do fix do modify | `P1.3806` (provisorio) | **`P1.3814`** | `P1.3806` ja era o portao de custo de 09/12 (`ExecutionEngine.mqh:1312`, `VersionManager.mqh:72`, v1.2.313). Primeiro livre na serie 38xx: maximo anterior = `P1.3813` |
| ID do fix do OperatorBrief | `P1.3806` | **`P1.3815`** | mesma colisao |
| Etiqueta de versao | `v1.2.322` / `v1.2.321` | **`v1.2.320 build 11/12/2026`** | versao declarada nao foi bumpada: `EA_VERSION_STRING 1.2.320`, `mqproj version 1.520`; o binario diz `[START] v1.2.320` |

Nao houve bump de versao nem re-declaracao de identidade (`DECLARADO.json` continua `v1.2.320`),
portanto **o binario de 05:41 e v1.2.320 com MD5 diferente do de 00:20**. Quem compara versao
declarada com comportamento tem aqui um caso em que o numero nao distingue os dois builds;
o discriminador honesto e o MD5. Se o dono quiser que o numero distinga, o caminho e o bump
formal (seis fontes) e a re-declaracao, nao esta nota.

---

## 4. Estado do terminal depois do build (bloqueio aberto - P1.3816)

```
05:41:13.962 [PERM] ETHUSD | MQL_TRADE_ALLOWED=0 TERMINAL_TRADE_ALLOWED=1 ACCOUNT_TRADE_ALLOWED=1 ACCOUNT_TRADE_EXPERT=1 TERMINAL_CONNECTED=1 | veredicto=3
05:41:14.008 [PERM] BTCUSD | MQL_TRADE_ALLOWED=0 ... | veredicto=3
05:41:14.xxx [ERROR] Diagnostico: FALHAS DETECTADAS | checagens=11 | falhas=1 | reprovou: Permissoes(codigo=3)
```

Antes do reload, as 05:29:00 o BTCUSD negociou com retcode 10009 - o bit estava ligado. O
`[STOP] BTCUSD motivo=7` (REASON_TEMPLATE) as 05:30:13 mostra que o reload veio por
reaplicacao de template, que **nao** guarda a permissao por grafico.

Efeito: a posicao `2012836826` BTCUSD SELL 0.01 (aberta 10:29 do servidor) esta **sem stop
loss no broker** (limite virtual do VIGIA a 16085 pts), TP 45955.14, a -1.62 USD as 05:42, e
o EA **nao pode** modificar nem proteger - a modificacao tambem exige o bit.

Accao necessaria do dono, na GUI, nos dois graficos: **F7 > Comum > "Permitir negociacao
algoritmica"**. Nao existe ferramenta MCP para escrever essa permissao (D-176).

---

## 5. O que esta nota NAO afirma

- Nao afirma que a correcao elimina o erro em producao: afirma que a causa medida foi removida
  e que a prova e o proximo fecho de posicao.
- Nao afirma que o build de 05:41 e melhor ou pior em resultado: nao houve trade novo depois dele.
- Nao afirma que `P1.3805` (passo minimo do trailing, `TrailingStepATRFraction=0.20`) esta
  validado: esta **embutido** neste mesmo binario e visivel nos inputs do grafico, mas a
  primeira avaliacao de efeito (menos `modify #` por posicao) ainda nao foi medida num dia completo.
- Um backtest nao e prova de rentabilidade; nenhum resultado de lucro e prometido aqui.
