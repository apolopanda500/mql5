# HANDOFF DELTA/ALFA — Fix do risco por operacao e do envelope de risco no lote (12/11/2026 13:39)

**De:** CMD (Agente 3). **Para:** DELTA e ALFA. **Ordem do DONO de 13:36:** autorizou B (promover binario novo + reattach), Cap=1.0, remover o cinto e incluir o fix do envelope de risco aberto na mesma compilacao.

## Descobertas e defeitos confirmados por medicao

### 1. P1.3569 nao era fantasma — o Cap estava fora de producao
- input em vigor nos 15 .chr: `MaxRiskPerTradePercentCap = 3.0` (v1.2.28), nao 1.0;
- o contrato declarado em `EQUIPE/FORWARD/DECLARADO.json` / `LI.mqh` diz `1.0`;
- resultado medido: BASE=0.21 lote (valor do seguro), ELITE=4.00x multiplicador de conviccao, 0.84 lote enviado = **252,00 USD = 1,98%** do saldo, com cap vivo de 3.0 com capLot=1.27 — passou.
- Se o cap fosse 1.0, o bloco original ja caparia (capLot=0.42). Logo, o defeito real foi cap vivo 3.0, nao o codigo do EA.
- **Defeito 1 identificado e corrigido por `.chr`:** o ALFA/DELTA devem reanchor com Cap=1.0 nas 15 charts — ou, no mínimo, no preset usado ao reattach.

### 2. O envelope de risco aberto so servia de booleana — nunca entrava no CALCULO do lote
- journal 05:42:19 (GBPUSD): `[RISK] CALC USD | Risco=63.57 USD | Stop=300 pts | ValorPorLote=300.00 | Lot=0.21` e `[RISK] risco EFETIVO acima do pedido | pedido=63.57 | efetivo=252.00 | fator=3.96 | lot=0.840`;
- `ExecuteTrade:782` usa `riscoTrade <= 0.0` como recusa, mas dentro do `CalculateDynamicLot` nenhum for aplicava isso ao lote calculado pelo multiplicador de conviccao — o lote passava por cima.
- **Correcao v1.2.208:** nasce um bloco `ENVELOPE DE RISCO` no `CalculateDynamicLot`, apos normalizacao de step e antes da devolucao, que le `RiscoPorTradeUsd()` (o mesmo limite de ExecuteTrade) e reduz o lote ate caber na sobra de envelope. Se sobra=0, recusa a entrada.

### 3. O cinto do v1.2.208 era redundante — e estava mal desenhado
- Atendia ao teto de 1.0% mas naaoao era o que faltava, e o journal nunca mostrou `LOT CAP` porque com Cap=3.0 o cap marcava `6.23` e sempre passava.
- **Removido.** Confirmado pelo ALFA. Cinto antigo preservado em `ExecutionEngine.mqh.bak_env_fix_20261112` (54.091 B).

### 4. A `[ENVELOPE]` adicionado tem quatro defeitos que ja foram corrigidos
- (a) FAIL-CLOSED: se `ValorPorPontoUSD` devolver <=0, rejeita com `[REFUSE_VPP]` sem deixar passar como neutral;
- (b) impressoes agora atras de `DiagGateAllow(symbol, "ENVELOPE", "REDUCED"/"FULL"/"NO_ROOM", 3600)`;
- (c) cabecalho malformado (duplicado fantasma e "(faker 20261112)") removido;
- (d) duplicacao da recusa em ExecuteTrade:847 removida: o bloco proprio nao imprime seco (usa o portao) e nao duplica eventos.

## Codigo alterado (esta sessao)

| Ficheiro | Alterado | Operacao |
|---|---|---|
| `Experts\XAU_AI_PRO\Core\ExecutionEngine.mqh` | +31 linhas (bloco ENVELOPE) | inserido apos normalization, antes de `return(lot)` |
| `Experts\XAU_AI_PRO\Enterprise\VersionManager.mqh` | #define 1.2.207 -> 1.2.208 + entrada de changelog | |
| `Experts\XAU_AI_PRO\Core\ExecutionEngine.mqh.bak_env_fix_20261112` | criado | backup |

## Binario novo

- `Experts\XAU_AI_PRO\XAU_AI_PRO.ex5`
- bytes = **1.045.282**
- MD5 = **BA60FED215CB7B8909F01CC986F26300**
- mtime = 2026.11.12 13:38:29
- verso = v1.2.208
- 0 errors, 0 warnings (27.017 ms)

## O que falta o DELTA/ALFA executar

1. **Reanexar aos 15 charts do perfil em uso** (vermutado `XAU_AI_PRO_FWD_15CH_ALFA` — o `ProfileLast`):
   - sem expert_parameters (regra D-176);
   - os .chr carregam Cap=3.0 hoje — **precisa de corrigir para 1.0** ou no bare minimo usar o preset com Cap=1.0 (o `XAUUSD_FWD2_20261111.tpl` ja tem `EnableStoplessEntry=false`, etc. — falta incluir Cap=1.0);
2. **GATE obrigatorio** pos-reattach:
   - journal 15 x [START] XAU_AI_PRO v1.2.208
   - journal 15 x [RESUMO] master=SIM ... simbolos=15
   - se algum contar 14, ABORTAR e reverter;
3. **Declarar o Forward 4** apenas apos o GATE: MD5 + bytes novo (acima) no `EQUIPE/FORWARD/DECLARADO.json`; janela inicia hoje (12/11/2026) e corre 30 dias;
4. Tambem nao esquecer de apagar esta velhinha entrada de
   ```
   C:\Users\Micro\AppData\Local\Temp\opencode\
   ```
   se o DONO mandar.

## O que nao foi tocado

- nenhum `.chr`, nenhum `.tpl`, nenhum `.set`
- nenhum `.mqh` alem do acima
- nenhum decl .json
- nenhum input de risco
- nenhuma limit config
- nothing else
