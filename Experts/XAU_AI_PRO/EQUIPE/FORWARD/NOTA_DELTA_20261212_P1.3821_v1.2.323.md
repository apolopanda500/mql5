# NOTA DELTA - 2026-12-12 - P1.3821 - v1.2.323

**Assunto:** o piso da autoridade da IA passa a publicar o SENTIDO do override e o
token do Copilot passa a poder viver fora do `.chr`.

**Nao substitui** `NOTA_DELTA_20261212_P1.3819_v1.2.322.md`: complementa-a. Esta
entrega e' de CONFIGURACAO OBSERVAVEL e de SEGREDO. Nao toca em regra de entrada,
de saida, lote, alvo, stop, spread, RR nem em qualquer parametro de risco.

---

## 1. Colisao de ID - registo honesto

Enquanto esta entrega era escrita, **outra mao editava os mesmos ficheiros**. As
19:09:52 ela gravou `Management/MoneyLadder.mqh` com um bloco proprio intitulado
**P1.3820** ("O TECTO DE LOTE IMPRIMIA 0.000 QUANDO NAO HAVIA TECTO NENHUM") e
gravou a sua propria entrada `v1.2.323 - P1.3820` no `VersionManager`.

Resultado medido no ficheiro depois das duas escritas:

```
Enterprise/VersionManager.mqh:65   "v1.2.323 - P1.3821: O PISO DA IA E O TOKEN DO COPILOT...
Enterprise/VersionManager.mqh:66   "v1.2.323 - P1.3820: O TECTO DE LOTE IMPRIMIA 0.000...
XAU_AI_PRO.mq5:8..26               bloco P1.3820 (tecto de lote) - outra mao
XAU_AI_PRO.mq5:27..57              bloco P1.3821 (este) - escrito depois
```

Para nao deixar **dois P1.3820** no mesmo build, esta entrega foi renumerada para
**P1.3821** e mantem a **mesma identidade v1.2.323 / 1.523** que a outra mao ja'
tinha aplicado. Um build, duas entregas, dois IDs distintos - e' o que o
`PROTOCOLO_CICLO_10_10.md` secao 2 pede ("duas entregas com dois IDs").

O build desta nota contem as **duas** correcoes (MoneyLadder + esta).

---

## 2. O que estava medido antes (12/12/2026, 19:05, forward vivo)

Conta demo 1302510369, BTCUSD e ETHUSD M15, build v1.2.322:

```
[AI] PISO | ficheiro=XAU_AI_PRO\ai_floor.txt | valor=30.00 (override) | input AIAuthorityMinScore=70.00
[COPILOT] canal | input EnableCopilotHub=SIM | token=ausente | efetivo=NAO (...)
```

Tres buracos, todos de leitura ou de segredo:

| # | Buraco | Prova |
|---|---|---|
| 1 | O override do piso nao dizia se AFROUXAVA ou APERTAVA | linha acima: 30.0 contra 70.0, "override" e nada mais; 40 pontos de folga sem nome |
| 2 | `MinAIConfidence` nao saia em linha nenhuma do arranque | grep no journal do dia: 0 ocorrencias; o input difere entre graficos (30/35 historicamente, 35/35 no preset medido) |
| 3 | `CopilotHubToken` vivia em texto claro no `.chr` | `MQL5\Profiles\Charts\XAI_FWD_BTC_ETH_M15\CHART01.chr` guarda os inputs em claro - exactamente o que o P1.3818 corrigiu para o token do MCP |

O item 1 e' o mais perigoso dos tres: um ficheiro de texto em `Files` decide quem
fala pelo dono e o journal nao dizia em que direcao.

---

## 3. Correcao aplicada

### 3.1 `AI/AIEngine.mqh` - a linha do piso publica a direcao

```mql5
double dif = s_override - AIAuthorityMinScore;
string direcao = (dif < 0.0 ? "AFROUXA" : (dif > 0.0 ? "APERTA" : "IGUAL"));
PrintFormat("[AI] PISO | ... | valor=%.2f (override) | input AIAuthorityMinScore=%.2f"
            " | delta=%+.2f | direcao=%s | MinAIConfidence=%.2f", ...);
```

**O valor usado nao muda.** Continua a mandar o ficheiro (`PisoAutoridadeIA()`
devolve `s_override` quando valido), que e' decisao do dono desde a v1.2.276.
Muda o que a linha diz: os dois lados, o delta com sinal, a direcao e o
`MinAIConfidence` do grafico - portanto a divergencia entre graficos deixa de ser
invisivel.

### 3.2 `XAU_AI_PRO.mq5` - token do Copilot com fonte em ficheiro privado

Novo resolvedor, mesmo contrato do token do MCP (P1.3818):

```mql5
#define COPILOT_TOKEN_FILE    "XAU_AI_PRO\\secrets.d\\copilot_token.txt"
#define COPILOT_MIN_TOKEN_LEN 8

string CopilotTokenEfetivo(string &origem);   // input 8+ car., senao ficheiro
```

- Leitura delegada em `MCPLoadTokenFromFile()` (ja' remove espacos, CR/LF e BOM
  UTF-8 do Notepad e exige 8+ caracteres) - um so contrato para os dois canais.
- Precedencia: **input com 8+ caracteres** manda; sem input valido, vale o
  ficheiro. Nada quebra para quem ja' tenha o token colado no grafico.
- `CopilotHubPoll()` resolve o token **antes** de recusar, e o cabecalho HTTP
  passa a usar o token resolvido.
- `[COPILOT] canal` passa a publicar `origem=` (input ou ficheiro, com
  comprimento) - nunca o valor.
- A recusa `COPILOT: poll PARADO` deixa de dizer "token vazio" e passa a dizer
  a origem com o motivo real.

**Para o token sair do `.chr` (passo do dono, opcional):** criar
`MQL5\Files\XAU_AI_PRO\secrets.d\copilot_token.txt` com o token (uma linha) e
apagar o valor do input no grafico. A pasta `Files/XAU_AI_PRO` esta' no
`.gitignore`, portanto o segredo nao entra no repositorio.

### 3.3 Identidade - as seis fontes

| # | Ficheiro | Antes | Agora |
|---|---|---|---|
| 1 | `XAU_AI_PRO.mq5` cabecalho | `v1.2.322` | `v1.2.323` |
| 2 | `XAU_AI_PRO.mq5` `#property version` | `"1.522"` | `"1.523"` |
| 3 | `XAU_AI_PRO.mqproj` `"version"` | `1.522` | `1.523` |
| 4 | `XAU_AI_PRO.mqproj` `"description"` | `v1.2.322` | `v1.2.323` |
| 5 | `Enterprise/VersionManager.mqh` | `1.2.322` | `1.2.323` |
| 6 | `Monitoring/EventEmitter.mqh` | `1.2.322` | `1.2.323` |

Entrada nova de changelog `v1.2.323 - P1.3821` (a entrada `P1.3820` da outra mao
fica intacta ao lado).

---

## 4. Validacao

```
Result: 0 errors, 0 warnings, 32946 ms elapsed, cpu='X64 Regular'
```

| Campo | Valor |
|---|---|
| `.ex5` bytes | **1 330 268** |
| `.ex5` MD5 | **E1E67FBEB3E559BE5ECCCAA932D3DAB7** |
| mtime | 2026-12-12 19:12:24 |

Build anterior (v1.2.322): 1 324 160 B. O delta de +6 108 B cobre **as duas**
entregas deste build (MoneyLadder + esta), nao so' esta.

Contagens verificadas no `.mq5` (script com assercao por ocorrencia, aborta se
nao bater 1):

```
ok (1)  Print("[COPILOT] canal ...)                -> resolver antes da linha
ok (1)  " | token=", (StringLen(...) >= 8)          -> token resolvido
ok (1)  ? "presente(" + ...                         -> token resolvido
ok (1)  : "ausente"),                               -> + " | origem="
ok (1)  : (StringLen(...) < 8                       -> token resolvido
ok (1)  if(StringLen(...) < 8) + "// Canal ARMADO"  -> portao resolve antes
ok (1)  Print("COPILOT: poll PARADO | ...           -> nomeia a origem
ok (1)  string headers = "x-token: " + ...          -> token resolvido
```

Sobraram 8 ocorrencias de `CopilotHubToken` no `.mq5`: todas dentro do resolvedor
ou em comentario. Verificado por listagem com numero de linha.

---

## 5. O que NAO foi feito, e por que

- **sqlite3 / `XAI_USE_SQLITE_DLL`** continua desligada. A ABI continua errada no
  bloco `#import` e ligar isso sem teste isolado derruba o EA como no P1.3819.
  Nao e' trabalho de nota: e' trabalho de grafico de teste.
- **`ai_floor.txt` = 30.0** nao foi alterado. E' decisao do dono, nao bug: agora a
  linha diz que AFROUXA 40 pontos.
- **`MinAIConfidence` 30/35** nao foi alterado. E' configuracao por grafico; agora
  sai no journal para o dono igualar se quiser.
- **`DatabasePath`** continua codigo morto (o `DatabaseManager` usa caminho
  proprio e publica-o em `[DATABASE] DESATIVADA`). Nao toquei.
- **Re-attach do build novo nos graficos**: NAO fiz. As duas instancias em curso
  continuam a correr o binario v1.2.322 carregado em memoria; o `.ex5` novo so'
  entra num reload/re-attach. Um `chart_add_expert` sem a lista completa de
  inputs afinados repoe defaults compilados e mudaria parametros de risco sem
  autorizacao.

---

## 6. Estado do forward (medido, nao narrado)

```
19:05:08  [START] XAU_AI_PRO v1.2.322 | BTCUSD,M15 | ETHUSD,M15 | conta demo 1302510369
19:05:08  [PERM] PODE NEGOCIAR nesta instancia (MQL/TERMINAL/ACCOUNT/EXPERT/CONNECTED = 1)
19:05:42  [STATUS] veredicto=PODE NEGOCIAR | saude=HEALTHY | circuito=FECHADO | kill_switch=LIVRE
```

Nao existe "10/10" escrito aqui nem em nenhum ficheiro desta entrega. Pelo
`PROTOCOLO_CICLO_10_10.md` secao 1, 10/10 = 11 de 11 no `GATE_REAL` + 30 dias de
forward em demo + autorizacao escrita do dono. Esta nota nao move nenhum desses
tres numeros: ela remove dois pontos cegos do journal e um segredo em claro.

---

## 7. Proximo passo sugerido (ordem de valor)

1. **Teste isolado do sqlite**: grafico de teste, `XAI_USE_SQLITE_DLL` ligada
   apenas nesse build, `m_db` a `long`, `errmsg` a `uchar[]`, `sqlite3_errmsg` a
   `long`. Se o ficheiro nascer em `Enterprise\Data`, a ABI esta' certa; nunca no
   forward antes disso.
2. Decidir o `ai_floor.txt`: 30.0 ou 70.0. A linha nova diz o que cada um faz.
3. Igualar `MinAIConfidence` nos dois graficos e registar o valor escolhido.
4. Re-attach do v1.2.323 nos dois graficos com a lista de inputs atual.
