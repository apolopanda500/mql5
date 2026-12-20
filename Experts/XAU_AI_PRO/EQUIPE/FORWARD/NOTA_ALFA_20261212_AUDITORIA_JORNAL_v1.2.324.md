# NOTA ALFA - Auditoria do journal - build v1.2.324

Autor: agente ALFA (equipe ALFA-DELTA)
Data: 12/12/2026, 19:50-19:55 (hora local do terminal)
Tipo: medicao read-only. Nenhum ficheiro de codigo e nenhuma instancia alterada.

---

## 1. Estado medido agora

| Facto | Valor medido | Fonte |
|---|---|---|
| Build em vigor | `v1.2.324` nos dois graficos | journal, `[START]` 19:43:10.792 (BTCUSD) e 19:43:10.852 (ETHUSD) |
| Instancias | 2 (BTCUSD M15, ETHUSD M15) | idem |
| Conta | 1302510369 / XMGlobal-MT5 6 / demo | `[START]`, `[ENV] conta_demo=1` |
| Saldo / equity | 12497.49 / 12496.39 | `[START]` |
| Permissao | `PODE NEGOCIAR nesta instancia` nos dois | `[PERM]` veredicto=0 suite=0 |
| Pipeline | correu ate ao MTF nos dois simbolos | `[PIPELINE] FINALIZADO` |
| Motivo de nao-entrada | `MTF contra a IA` (nao e falha) | `[AI] AUTORIDADE RECUSADA` |

O build instalado nao e' o do rollback (`b6f5ecb5...`, v1.2.322): e' o do P1.3823.
Identidade do binario conforme medicao do agente DELTA em
`NOTA_DELTA_20261212_P1.3823_v1.2.324.md` (size 1337118, md5
BDC6A3D7C4E077F4310C2ADC5FD993D0, mtime 19:43:10) - nao remedida por mim.

---

## 2. Correccoes que ficaram PROVADAS a vivo neste build

### 2.1 P1.3820 - tecto de lote

```
[GROWTH] degrau=GRANDE | saldo=12497.49 | alvo=5.50 USD | tecto lote=SEM TECTO (o degrau GRANDE nao limita lote)
```

Antes: `tecto lote=0.000 | alvo minimo viavel(0.000 lote)=0.00 USD`, duas vezes por
arranque. O `0.000` nao significava "nenhum lote permitido" - significava "sem
tecto". A coluna que descrevia o nada desapareceu. **Confirmado nos dois simbolos**
(19:43:12.860 ETHUSD, 19:43:15.795 BTCUSD).

### 2.2 P1.3821 - sentido do piso da IA

```
[AI] PISO | ficheiro=XAU_AI_PRO\ai_floor.txt | valor=30.00 (override) | input AIAuthorityMinScore=70.00
         | delta=-40.00 | direcao=AFROUXA | MinAIConfidence=35.00
```

O journal passa a nomear que o ficheiro **afrouxa** o piso em 40 pontos e publica o
`MinAIConfidence` na mesma linha. **Nota nova:** `MinAIConfidence=35.00` nos DOIS
graficos - a divergencia 30 BTC / 35 ETH que estava no relatorio anterior **ja nao
existe**; convergiu para 35.0 em ambos.

### 2.3 P1.3821 - token do Copilot fora do `.chr`

```
[COPILOT] canal | token=ausente | origem=sem token valido: input com 0 caracteres
          e ficheiro MQL5\Files\XAU_AI_PRO\secrets.d\copilot_token.txt ausente ou ilegivel
          | efetivo=NAO (sem token de 8+ caracteres: nenhum poll sai da maquina)
```

O segredo saiu do `.chr`. O canal esta inativo por ausencia de token - que e' o
estado seguro, nao um defeito.

### 2.4 Servidor MCP - a falha intermitente de 19:05 ja nao se reproduz

No arranque das 19:05 o ETHUSD dizia `[MCP] desligado | token com 0 caracteres`
enquanto o BTCUSD dizia `servidor ativo (40 caracteres)` - mesma maquina, mesmo
ficheiro. Neste arranque (19:43) **as duas instancias** dizem:

```
[MCP] servidor ativo | metodos=7/7 ... | token de ficheiro MQL5\Files\XAU_AI_PRO\secrets.d\mcp_token.txt (40 caracteres)
```

Era corrida de arranque (leitura antes de o ficheiro estar legivel), nao defeito de
logica. Fica registado para nao voltar a ser reportado como avaria.

### 2.5 P1.3823 - mensagem da base de dados

```
[DATABASE] DESATIVADA | build sem sqlite3 (macro XAI_USE_SQLITE_DLL nao definida)
           | input EnableDatabase=true -> PEDIDA: o historico de trades e' gravado
           pelo TradeLoggerSQLite NATIVO em MQL5\Files\XAU_AI_PRO.db;
           ESTE modulo (DLL) continua desligado por build
```

A frase deixou de mentir por omissao: nomeia o logger nativo e distingue os dois
caminhos. O crash do ramo DLL nao voltou (0 crashes, 0 erros no journal).

---

## 3. Suspeitas verificadas que NAO sao defeito

### 3.1 Latch do gate com 37,9 h

```
[GATE] latch restaurado | BTCUSD | vela=2026.12.11 10:20 | idade=136345s | ...
[GATE] estado restaurado | conta=1302510369 | ficheiros=3 | restaurados=2 | expirados=0 | ignorados=0
```

`136345 s = 37,9 h` e `expirados=0`. Verifiquei a regra:
`Core/GateState.mqh:35  #define GATE_STATE_MAX_AGE 172800` (= 48 h).
37,9 h < 48 h, logo **nao expira por desenho**. Nao bloqueou nada: o pipeline
atravessou o gate, mediu sinal e chegou ao MTF. Nao e' defeito.

### 3.2 `MQL5\Files\XAU_AI_PRO.db` nao existe

Listei `MQL5\Files`: existe `trade_history.db` (16 384 B, 03/11/2026) mas **nao**
existe `XAU_AI_PRO.db`. Isto e' **esperado**, nao e' falha: o bloco do P1.3823 so
corre dentro de `OnTradeTransaction`, no fecho de um deal, e desde o deploy do
v1.2.324 **nenhum trade do EA fechou** (0 posicoes EA, 0 entradas hoje). Sem fecho,
nao ha escrita. O ficheiro nasce no primeiro trade fechado - e' essa a prova que
falta, e so um trade a pode dar.

---

## 4. Dois itens de codigo que encontrei e NAO apliquei

Nao os apliquei porque o `XAU_AI_PRO.mq5` tem trabalho em voo de outro agente
(sondas `p13824_c1.py` / `p13824_r2.py` em `Files\Temp`, escritas 19:49-19:50,
a ler cabecalho linhas 1-50, `histPath` e a linha 1233). Editar agora seria
colidir com essa entrega.

### 4.1 `rec.time` grava a hora da escrita, nao a hora do deal

`XAU_AI_PRO.mq5` (bloco P1.3823, ~linha 4487):

```mql5
rec.time = TimeCurrent();
```

A fonte autoritativa do instante do negocio e' o proprio deal. E' o **mesmo tipo
de defeito** que o P1.3823 acabou de corrigir no SL/TP (campo existe, INSERT liga,
preenchimento nao vem da origem).

Patch proposto (1 linha):

```mql5
rec.time = (datetime)HistoryDealGetInteger(deal, DEAL_TIME);
```

Ganho: a linha de historico fica com o instante do negocio e nao com o instante do
processamento. Nao altera lote, alvo, stop, spread, preco, RR nem risco.

### 4.2 Duas instancias a escrever o mesmo `.db`

`DatabasePath` tem por omissao `XAU_AI_PRO.db`, comum aos dois graficos. Cada
instancia faz `TradeLoggerSQLiteInit` / `...Shutdown` por trade, e
`DatabaseOpen(..., DATABASE_OPEN_READWRITE|DATABASE_OPEN_CREATE)` **nao** tem
parametro de busy timeout. Se os dois fecharem um trade no mesmo instante, o
segundo pode receber base ocupada.

Duas saidas, ambas de configuracao, nenhuma delas para eu decidir:
- caminho por instancia (ex.: `XAU_AI_PRO_<simbolo>.db`), ou
- aceitar o risco: a janela e' de milissegundos e o modulo imprime
  `[SQLITE] Falha ao abrir banco: ... erro=` sempre que falha, logo e' observavel.

---

## 5. Continuam por decisao do dono (medido, nao alterado)

| Item | Medicao | Efeito |
|---|---|---|
| `ai_floor.txt` = 30.0 vs `AIAuthorityMinScore` = 70.0 | `delta=-40.00 direcao=AFROUXA` | a IA fala 40 pontos antes do input |
| `MinAIConfidence` | 35.00 nos dois (convergiu) | ja nao diverge |
| Copilot | token ausente | canal inativo, nenhum poll sai da maquina |
| ETHUSD short 0.02 @1418.89 sem SL (herdado, 08/12) | `+1 manual`, flutuante conta -1.06 | com `EnableCryptoNoDailyBrake=true` a unica guarda e' o `[SEM STOP] VIGIA ESCOPO` (piso 30 pts / limite 335 pts ETH / tecto 3.00 USD) |
| Modelo do tester | - | este EA **nao** corre em "open prices" (pede M5 e o modelo so serve o TF do grafico); tem de ser `m1 ohlc`, `every tick` ou `real ticks` |

---

## 6. O que fica em falta para o 10/10

1. **Prova de escrita do `.db` nativo no forward vivo.** Precisa de um trade do EA
   fechado (ou de um grafico de teste isolado). Sem isso, so ha prova no tester.
2. Aplicar 4.1 (`rec.time`) numa entrega que nao colida com o P1.3824.
3. Decidir 4.2 (caminho por instancia vs aceitar risco).
4. As tres decisoes do dono da tabela da seccao 5.
