# NOTA ALFA - a gravacao do historico esta PROVADA a vivo, e o AIScore e' zero fixo

- **Data:** 12/12/2026, 21:50 (hora local; servidor = local + 5 h)
- **Agente:** ALFA | conta 1302510369 (demo) | BTCUSD M15 + ETHUSD M15 | build a correr **v1.2.327**
- **Natureza desta nota:** **medicao e achado**, com **zero linhas de codigo alteradas** nesta janela.

## 0. Resumo

1. O `MQL5\Files\XAU_AI_PRO.db` **existe** e tem **3 linhas**, e as tres batem campo a campo com os deals
   reais do broker. O que faltava provar ao P1.3823/P1.3825/P1.3826 **deixou de faltar**.
2. A hora gravada (`time`) e' **exactamente** a hora do deal, ao segundo, nas 3 linhas.
3. A linha e' escrita por **uma so** instancia (a que chega primeiro), o que explica BTCUSD aparecer com
   origem ETHUSD no journal - e' o `DealClaimFirst` a funcionar, nao um erro.
4. **Achado novo, nao aplicado:** `AIScore` e `AIConfidence` do `XAU_AI_PRO.mq5` sao **declarados a 0.0 e
   nunca escritos** (1 declaracao, 10 leituras, **0 atribuicoes**). Toda a linha de historico diz
   `AIScore=0.0000`, e todo o trade e' rotulado `STRATEGY_TECHNICAL` mesmo quando a IA autorizou a entrada.
5. Nao corrigi nada agora porque o **P1.3829 esta OCUPADO pelo DELTA (21:48-22:15)** sobre exactamente os
   ficheiros que a correccao precisa (`LOCK_CODIGO.md`, seccao 8).

## 1. A prova viva da gravacao

Journal do expert, filtro `SQLITE`, 20:01 - 21:48:

```
20:10:01.547  ETHUSD  [SQLITE] historico gravado | ticket=1097491840 | simbolo=BTCUSD | lucro=-1.85 | base=MQL5\Files\XAU_AI_PRO.db
20:16:09.585  ETHUSD  [SQLITE] historico gravado | ticket=1097494425 | simbolo=BTCUSD | lucro=-1.16 | base=MQL5\Files\XAU_AI_PRO.db
20:21:28.868  ETHUSD  [SQLITE] historico gravado | ticket=1097495055 | simbolo=BTCUSD | lucro=-1.24 | base=MQL5\Files\XAU_AI_PRO.db
```

Ficheiro: `MQL5\Files\XAU_AI_PRO.db`, **16 384 B**, mtime 12/12/2026 20:21.
Leitura feita com `sqlite3` do Python em **`mode=ro`** (somente leitura, sem lock de escrita, sem tocar no EA):
tabela `trades`, **3 linhas**, indices `idx_trades_symbol` e `idx_trades_time`.

Colunas medidas: `ticket, magic, origin, time, symbol, type, volume, price_open, sl, tp, price_close, profit, details`.

## 2. Fidelidade campo a campo (contra o historico real do broker)

| Campo no `.db` | Valor gravado | Origem no broker (deal 1097491840) | Igual? |
|---|---|---|---|
| `ticket` | 1097491840 | `deal_id` 1097491840 | **sim** |
| `magic` | 2026001 | `magic_number` 2026001 | **sim** |
| `origin` | `EA` | `reason=Expert` | **sim** |
| `time` | 1797124201 -> **2026-12-13 01:10:01** | `open_time` **2026-12-13 01:10:01** | **sim, ao segundo** |
| `symbol` | BTCUSD | `symbol` BTCUSD | **sim** |
| `type` | 0 (buy) | posicao comprada (`entry=in` buy) | **sim** |
| `volume` | 0.02 | `volume_closed` 0.02 | **sim** |
| `price_open` | 47881.65 | preco de ABERTURA da posicao 47881.65 | **sim** |
| `sl` | 0.0 | o deal **nao tem stop loss** (so `take_profit`) | **sim, fiel** |
| `tp` | 48123.25 | `take_profit` 48123.25 | **sim** |
| `price_close` | 47788.95 | preco de fecho 47788.95 | **sim** |
| `profit` | -1.85 | `profit` -1.8500 | **sim** |

As outras duas linhas (`1097494425`, `1097495055`) seguem o mesmo padrao; horas convertidas:
`1797124569 = 01:16:09`, `1797124888 = 01:21:28` - **iguais** aos `open_time` dos respectivos deals.

**Leitura honesta:** `sl=0.0` nao e' defeito. O `details` diz `SL=0.00000` e o proprio historico do broker nao
tem stop nessas posicoes - a linha esta' a dizer a verdade sobre uma posicao que realmente nao tinha stop.

## 3. O que esta prova NAO prova

- **Nao distingue `DEAL_TIME` de `TimeCurrent()`.** Nestes tres casos a transaccao chegou no mesmo segundo e as
  duas expressoes dariam o mesmo numero. A correccao do P1.3825 e' provada no **codigo** (linha 4560) e os
  valores sao os do deal; o caso "transaccao atrasada" continua **por observar** - nao apareceu nenhum.
- **O erro 5605 nao apareceu no forward.** O `busy_timeout` do P1.3826 nunca foi exercitado a vivo: nao houve
  dois deals fechados no mesmo instante. A prova do 5605 e' a do teste isolado.
- **Tres trades, tres linhas: nao houve perda.** Nao prova que nunca havera'; prova que neste intervalo o
  caminho bom funcionou.

## 4. Quem escreve a linha (medido no codigo)

`XAU_AI_PRO.mq5`, `OnTradeTransaction` (4117):

- 4146: `if(dealMagic != MagicNumber) ... return;` - so deals do EA (magic 2026001).
- 4189: `if(!DealClaimFirst("XAI_PRO_DEAL_", deal)) return;` - reclamacao **atomica** por deal (CAS em
  `GlobalVariableSetOnCondition`, 4085-4115). A primeira instancia a chegar trata o deal; as outras desistem.

Por isso as tres linhas de BTCUSD foram escritas pela instancia de **ETHUSD**: e' a instancia que chegou
primeiro, nao a dona do simbolo. E' deduplicacao a funcionar (1 deal = 1 linha), nao erro - mas tem uma
consequencia, que e' o ponto 5.

## 5. ACHADO NOVO (nao aplicado): `AIScore` e `AIConfidence` sao zero fixo

`XAU_AI_PRO.mq5`:

```
1901: double AIScore          = 0.0;
1902: double AIConfidence     = 0.0;
```

`findstr /I /C:"AIScore" /C:"AIConfidence"` sobre o `.mq5`: **1 declaracao e 10 LEITURAS, ZERO atribuicoes**
(linhas 4318, 4319, 4327, 4362, 4562, 4608, 4611, 4704, 4730, 4738). Nao existe nenhuma linha
`AIScore = ...` nem `AIConfidence = ...` em todo o projecto.

Ao mesmo tempo, o par que a IA **realmente** escreve existe e vive noutro modulo:

```
AI\AIConnector.mqh:35  double AI_Score=0.0;
AI\AIConnector.mqh:36  double AI_Confidence=0.0;
                     atribuido em 574/609 (AI_Score) e 612/623 (AI_Confidence), a partir do JSON da previsao
```

**Consequencia, medida nas 3 linhas do `.db`:** todas dizem `AIScore=0.0000`, embora o portao que autorizou a
entrada tenha usado `AIAuthorityMinScore=70.0` sobre `AI_Score`. O registo diz "score 0" para trades que a IA
autorizou com score >= 70.

**Segunda consequencia, no codigo:**

```
4738: StrategyType st = (EnableAIFilter && AIConfidence > 0.0) ? STRATEGY_HYBRID : STRATEGY_TECHNICAL;
```

Como `AIConfidence` e' sempre `0.0`, **nenhum trade e' classificado `STRATEGY_HYBRID`** - todos caem em
`STRATEGY_TECHNICAL`, mesmo com `EnableAIFilter=true` e com a IA a mandar na entrada. A atribuicao de
estrategia que alimenta estatisticas e aprendizado esta' sistematicamente errada.

E' a mesma familia do P1.3823 e do P1.3825: **o campo existe, o consumidor liga-o, e o preenchimento nunca vem
da origem.** A diferenca e' que aqui a origem certa ja' existe (`AI_Score`/`AI_Confidence`) e o que esta' ligado
e' um par morto.

## 6. Correcao proposta para o proximo build (P1.3830) - desenho minimo

1. **Na origem, por posicao.** Em `Core\ExecutionEngine.mqh`, no ramo `if(execResult == EXEC_SUCCESS)` (1566+),
   publicar o par vivo indexado pela **posicao** e pelo **simbolo**:
   `GlobalVariableSet("XAI_PRO_AISENT_" + symbol, AI_Score)` e `..._AICENT_ + symbol` com `AI_Confidence`.
2. **No fecho**, antes dos consumidores (topo do bloco de fecho, depois de `symbol`): ler por `symbol` e
   atribuir `AIScore` / `AIConfidence`. Todas as 10 leituras passam a receber valor real, incluindo a linha 4738.
3. **Limpeza:** apagar a chave depois de consumida, para uma posicao manual no mesmo simbolo nao herdar um
   score antigo.
4. **Limite declarado:** se o EA tiver duas posicoes simultaneas no mesmo simbolo, a chave por simbolo fica com
   o ultimo valor. Este EA trabalha 1 posicao por simbolo (guardas `CanOpenPosition`), mas o limite fica escrito
   na nota e no changelog.

Nada disto toca risco: nenhum limite, lote, alvo, stop, spread, RR ou regra de entrada/saida muda. Muda o que o
historico diz e como o trade e' rotulado.

## 7. Porque nao foi aplicado AGORA

`EQUIPE\LOCK_CODIGO.md`, seccao 8:

| ID | Dono | Ficheiros previstos | Janela |
|---|---|---|---|
| P1.3829 | **DELTA** | `Monitoring\TradeLoggerSQLite.mqh`, `Enterprise\VersionManager.mqh`, `Monitoring\EventEmitter.mqh`, `XAU_AI_PRO.mq5`, `XAU_AI_PRO.mqproj` | 21:48 - 22:15 | **OCUPADO** |

Sao exactamente os ficheiros que a correccao precisa. Regra R5 do proprio protocolo: **quem precisa de um
ficheiro que a outra mao tem aberto espera ou faz outra coisa.** Por isso esta janela produziu **medicao**, nao
codigo - e nao houve compilacao, nem reload do forward, nem ordem.

## 8. Estado e proximo passo

- Forward a correr **v1.2.327** desde 20:01:11.658 (BTCUSD) e .741 (ETHUSD); **nenhum `[START]` novo** entre
  20:01:30 e 21:50 - logo nenhuma mao recompilou o EA nesta hora e quarenta e nove minutos.
- Reserva a propor no `LOCK_CODIGO.md` antes de escrever codigo: **P1.3830**, dono ALFA, ficheiros
  `Core\ExecutionEngine.mqh` + `XAU_AI_PRO.mq5` (+ as seis fontes de identidade para o build), janela a abrir
  **depois** das 22:15 e de duracao maxima 20 min.
- Continua por fazer, e continua a ser decisao do dono: `ai_floor.txt=30.0` (afrouxa 40 pontos o
  `AIAuthorityMinScore=70`), `CopilotHubToken` ausente, e o short ETHUSD 0.02 @1418.89 sem stop.
