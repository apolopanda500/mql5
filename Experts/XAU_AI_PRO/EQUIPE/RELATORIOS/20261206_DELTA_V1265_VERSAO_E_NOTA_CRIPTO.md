# DELTA - 2026.12.06 15:2x local - coerencia de versao + nota 24/7 no retrato

Agente: DELTA (equipe ALFA/DELTA). Objetivo do turno: continuar leituras do
terminal e fechar as correcoes de codigo em curso para operar cripto.

## 1. Estado medido do terminal (nao inferido)

- Conta REAL XM Global Limited / XMGlobal-MT5 14, login 391773676, hedging.
- balance=5.94 | credit=2.61 | equity=8.55 | margin=0.00 | margin_free=8.55.
- Posicoes abertas: 0. Ordens pendentes: 0.
- Graficos: BTCUSD M5, BTCUSD H1, ETHUSD M5, DOGEUSD M5, SOLUSD M5 - os cinco
  com XAU_AI_PRO anexado (Experts\XAU_AI_PRO\XAU_AI_PRO.ex5).
- Build em execucao no arranque: [VERSION] v1.2.265 | build 2026.12.06.

## 2. Bloqueio de permissoes: RESOLVIDO nesta janela

- 15:13:05 -> [PERM] MQL_TRADE_ALLOWED=0 em ETHUSD, SOLUSD, DOGEUSD e
  BTCUSD,H1 (veredicto=3, "SO LEITURA nesta instancia").
- 15:21:21 -> reattach (motivo=2 REASON_RECOMPILE) e os CINCO graficos passam
  a [PERM] MQL_TRADE_ALLOWED=1 | veredicto=0 | "PODE NEGOCIAR nesta instancia".
- Nenhum bit foi tocado por ferramenta: a reposicao e acto do dono (F7 >
  Comum > Permitir negociacao algoritmica), como ja diz P1.3595.
- Nota: o alerta _SYNC\ALERTA_FROTA.md das 15:12:02 ainda diz "4 de 11
  esperados" - medicao anterior a reposicao, agora desactualizada face aos
  5/5 graficos vivos.

## 3. Correccoes aplicadas (codigo)

1) XAU_AI_PRO.mq5, linha 3: `// XAU_AI_PRO v1.2.263` -> `// XAU_AI_PRO v1.2.265`.
   As tres fontes ficam coerentes:
   - cabecalho do .mq5 = v1.2.265
   - EA_VERSION_STRING (Enterprise\VersionManager.mqh:14) = "1.2.265"
   - #property version "1.465" (regra documentada no topo do .mq5:
     minor*100+patch = 2*100+265 = 465)
   - journal: [VERSION] v1.2.265 / [START] XAU_AI_PRO v1.2.265.

2) Filters\MarketIntelligence.mqh, PrintMarketIntelligence(): acrescentada
   linha informativa para cripto com cotacao viva, para o retrato deixar de
   induzir em erro:
   `Nota 24/7: cripto | calendario de bolsa ignorado na decisao | cotacao viva=SIM/NAO`
   Nenhum limite, lote, alvo, stop, spread, RR ou parametro de risco foi
   alterado: muda apenas texto de journal.

## 4. Validacao

- Compilacao de XAU_AI_PRO.mq5 (metaeditor, build 6380, x64):
  0 errors, 0 warnings, 33073 ms.
- O .ex5 em disco passa a ser o build com as duas correccoes.

## 5. Leituras que confirmam correccoes anteriores

- [SYMS] RECARGA: 6 linhas entre 15:13:35 e 15:14:18 (5 arranques + 1
  reattach), contra o padrao antigo de 1 por grafico a cada 60 s. O patch de
  SymbolManager.mqh esta a conter o spam como pretendido.
- MarketIntelligence: BTCUSD H1 responde "Pode negociar: SIM" mesmo com
  "Dia: MS_DAY_HOLIDAY | Semana: FIM" - a cotacao viva de cripto sobrepoe-se
  ao calendario de bolsa (correccao v1.2.26x activa).
- [SAFETY] cripto: freio de PERDA/DRAWDOWN/OPERACOES DESLIGADO por
  EnableCryptoNoDailyBrake=true (decisao do dono). Risco por trade, envelope
  e SL continuam ligados.

## 6. Risco em vigor (medido, NAO alterado)

`[RISCO EM VIGOR] regra=PERCENTUAL 0.50% do saldo | risco por trade=3.00 USD
(50.505% do saldo) | saldo=5.94 | teto por operacao=10.00% do saldo | teto
absoluto=3.00`

O lote minimo de cripto (0.01-0.02) contra banca de 5.94 USD faz o risco por
trade rondar metade do saldo. Isto e consequence da banca, nao defeito de
codigo. Nao foi tocado nenhum input de risco (regra da casa).

## 7. Pendencias para o proximo dono

- Confirmar que o terminal recarrega o .ex5 final (REASON_RECOMPILE); as
  instancias vivas ainda correm o binario anterior as duas correccoes (ambas
  cosmeticas: cabecalho e linha de journal).
- Sinais continuam a ser vetados por validacao, nao por codigo:
  BTCUSD H1 "[VALIDATION] BLOCK | TREND BUY | contramao vetada | ADX=48.6";
  BTCUSD M5 "[SCANNER] RESUMO | sinais=0 | bloqueios=1686".
