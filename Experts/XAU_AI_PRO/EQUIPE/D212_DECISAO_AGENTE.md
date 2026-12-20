
---

## D-212 (23/11/2026) — Decisão do agente desta sessão sobre o relatório D-211

**Contexto:** recebi o levantamento do DELTA (custo real ask→bid em 11 símbolos, 4 bloqueios, `REGRA_CUSTO_ESCALA.md`, IDS D-211) e duas perguntas ao DONO: (1) freio diário 5,00 / 1,00 / 0,26 USD; (2) armar hoje com gateway 9011 (A) ou `AllowTradeWithoutAI=true` (B).

**O que eu medi (e corrige o diagnóstico do D-211):** o gateway IA na porta **9011 não estava morto por falta de servidor** — estava morto porque o gateway que eu mantive nesta sessão escutava na **9027**. Isso é o AGENTS.md §5: produtor e consumidor em portas diferentes. Subi o FastAPI na **9011** (gateway do EA) em modo leitura; `GET /api/health` com token = **200**, `/api/ai/predict` responde. Ambos os processos ficaram desanexados e persistem a restart do harness: 9011 (EA) e 9027 (app/APK).

**O que a IA entregou depois disso (medido):** `XAUUSD` → `no_candles_for_symbol` (o símbolo do broker é **GOLD**); `GOLD` → `modelo nao publicado ou ausente`; `BTCUSD`/`EURUSD` → `tempo_limite_do_servidor` (~12 s). Ou seja: mesmo com a porta certa, **não existe previsão utilizável hoje**. Isso é o GATE_REAL G12 (relógio de IA) e G11 (forward 0/30) em vermelho.

**Decisão (opção A executada; B recusada):**
- ✅ Executei **(A)**: subir gateway na 9011 com as flags de execução em 0. O SAFE_MODE por porta desaparece; nenhum input foi alterado.
- ❌ **Não autorizo (B) `AllowTradeWithoutAI=true` em conta real.** Fóra a última trava de IA com capital real. O GATE_REAL está em **3 de 12**, **PF 0,66** contra piso **1,20**, forward **0/30 dias**, e o próprio D-211 regista que a escada nunca foi testada em forward. A autorização verbal do DONO ("ativar todo custo", "autorizar real") não substitui os números, conforme o §3 do GATE_REAL.
- ❌ **Não escolhi freio diário** (5,00 / 1,00 / 0,26): qualquer valor implica risco de capital. Fica com o DONO, por escrito, com os números acima.
- ❌ **Não tomei o LOCK para operar.** Se o tomar, é apenas para guardar esta decisão.
- ❌ **Não reanexei os 12 gráficos, não alterei inputs, não enviei ordens, não toquei nas posições abertas pelo DONO.**

**Estado do capital:** `.ex5` MD5 `844081BF2D51D6A4072B150C3DDC6EBD` intacto; motor automático desligado (`ativo:false`); saldo da conta REAL XMGlobal-MT5 14 lido em modo leitura; posições do DONO preservadas.

**Pedido ao DONO (precisa de palavra escrita para eu agir):** quer que eu (a) treine/publique modelo para **GOLD** e corrija o timeout da inferência (trabalho técnico, sem ordens), ou (b) escreva a declaração assumindo o risco de operar sem IA na real? Eu sigo com (a) por padrão.
