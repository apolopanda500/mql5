# Setups de Estratégia — XAU_AI_PRO (v1.2.414)

Três presets de parâmetros prontos para o EA `XAU_AI_PRO.mq5`, carregados via
**Propriedades → Load → (.set)** no gráfico. Nenhum compilador extra é necessário.

## 1. XAU_AI_PRO_Tendencia.set — Tendência (Trend Rider)
**Uso:** mercados em TENDÊNCIA forte (gold/BTC/FX), H1 e M30.
- RSI pullback 45/55, EMA 20/100, ADX mínimo 22 – entra na **direção da tendência** nos pullbacks.
- ADX ≥ 35 escala para lote 2x/3x/4x pela convicção (DynLotFactor*; DynConfBase/Clear/Strong/Elite).
- StoplessEntry DESLIGADO; alvos adaptativos (DynTPFactor*) por convicção.
- Sessão ASIA/LONDON/NY com lote por sessão + guarda de exposição por moeda (máx. 3 trades mesma divisa, 2% em dinheiro).
- **Meta diária:** 100 USD fixos ou 0,80% do saldo (o que for MAIOR), teto 200 USD; para de abrir ao bater + protege posições abertas.
- **Freio:** 3 perdas seguidas → pausa 240 min; máximo 2% do saldo em risco total.

## 2. XAU_AI_PRO_Reversal.set — Reversal / Range Rider
**Uso:** lateral (ADX baixo), M15/M30. Opera as bordas do range.
- RSI 35/65 (compra no fundo, venda no topo), ADX mínimo 10 – contra tendência NÃO é vetada em lateral fraca.
- Lote da lateral (0,85) com redução em lateral alta (0,30); alvo curto (mínimo 70 pts).
- Mesmas blindagens de risco: perda máx. 2% do saldo; meta 80 USD fixos ou 0,80% (teto 150 USD); freio 3 perdas → 240 min.

## 3. XAU_AI_PRO_Momentum.set — Momentum Breakout
**Uso:** rompimentos em tendência forte/explosive (gold/BTC), H1.
- ADX mínimo 28 – só entra com força confirmada; contramão SEMPRE vetada (ScenarioCounterTrendMaxADX=30).
- Lote por convicção agressivo (Elite 5x); Semi-stopless (StoplessEntry=true) — entra sem SL e arma stop no lucro.
- Alvo alongado (MaxTargetPoints=3000); breake + trailing pelo motor normal de ladder.
- Freio mais sensível (2 perdas → 120 min) — sem espaço para ego sequências.
- Sessão Asia reduzida; NY/London full.

## Como carregar no MT5
1. Abra o gráfico (XAUUSD M15/H1 ou BTCUSD H1).
2. Arraste `XAU_AI_PRO.mq5` para o gráfico.
3. **Propriedades (F7) → Load → `XAU_AI_PRO_Tendencia.set` / `Reversal.set` / `Momentum.set`**.
4. Confira no log `[RISCO EM VIGOR] ...` e `[CENARIO]` → confirme MagicNumber e modo ativo.

## Regras de segurança (obrigatórias)
- **Nunca** rode Real sem `RealAccountGuard` ativo e apertado.
- Em conta real, use o mesmo ambiente **forward demo** (Demo → conta real só depois de 30 dias verdes).
- Kill switch via telefone: botões do app no Copilot (modo ULTRA no canto + 8 toques selam).
- Meta diária estourando dinheiro: o EA usa `StoplessEmergencyRMult=1.5` e `EnableStreakBrake` como cercas de segurança.

## Escolha por operador
- **Tendência** → gold/BTC em tendência clara (o cenário usual de 11–14/11/2026).
- **Reversal** → sessões 30s M15 de lateral para cima de support/resistance.
- **Momentum** → rompimento de máximas (deixar correr) — backtest obrigatório antes de ligar Real.

> Modo Ultra no app Android autoriza entradas **somente no modo Ultra** (8 toques no canto + selar de volta). Modo Normal nunca abre negociando — isso é por design do dono.
