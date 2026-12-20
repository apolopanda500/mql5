# DELTA — Expectativa das entradas que só existem por causa do D2'

**Data:** 06/12/2026 19:37 (local, UTC-3)
**Autor:** agente DELTA (equipa ALFA/DELTA)
**Build em execução:** v1.2.267 / "1.467" (EA não tocado nesta medição)
**Sonda:** `Scripts/delta_d1_expectativa.mq5` (read-only, sem CTrade, sem OrderSend)
**Prova bruta:** `20261206_DELTA_PROVA_EXPECTATIVA_D1.csv`

---

## 1. A pergunta

A medição anterior provou que o D2' (P1.3736) não altera uma única entrada no que o EA
negocia hoje (M5 x4 + H1 x1: delta 0 em 4 270 barras) e que as **+32 entradas** que ele
traz existem **só em D1 de cripto**: ADAUSD +10, DOGEUSD +9, ETHUSD +5, SOLUSD +5,
XRPUSD +3, todas SELL.

Faltava responder à única pergunta que isso levanta:

> Essas 32 entradas têm retorno futuro melhor, igual ou pior do que as entradas que já
> existiam com a guarda antiga?

## 2. O método

A sonda replica, barra fechada a barra fechada, exactamente a decisão do `SignalCore`:

- `FastEMA=50`, `SlowEMA=200`, `RSIPeriod=14`, `RSIPullbackBuy=45.0`, `RSIPullbackSell=55.0`
- **BUY** = `fast > slow && rsi < 45 && rsi > rsi_anterior`
- **SELL** = `fast < slow && rsi > 55 && rsi < rsi_anterior`
- guarda **antiga** = `|EMA - preco| / preco > 25%`  -> sem leitura
- guarda **nova (D2')** = mediana da janela em `[0,25x ; 4x]` + `|EMA - preco|/preco > 4x`

Cada entrada é classificada em:

| classe | significado |
|---|---|
| `comum` | as duas guardas aceitam -> entrada já existia antes do D2' |
| `so_nova` | a guarda antiga recusava, o D2' aceita -> entrada que o D2' introduz |

Retorno medido **a favor da direcção do sinal**, em % do preço de entrada (fecho da barra
do sinal), em 5 horizontes: **1, 3, 5, 10 e 20 barras** do próprio timeframe.

Sem custos, sem spread, sem SL/TP, sem trail, sem break-even, sem confirmação MTF, sem
filtro ADX/tendência/score/IA. É uma medida **bruta de expectativa direccional**, não um
backtest. A MTF fica de fora pelo mesmo motivo da sonda anterior: não depende da guarda e
só pode cortar dos dois lados, logo não distingue as classes que aqui se comparam.

Amostra: 810 barras D1 por símbolo (cache do terminal), 610 barras avaliadas por série
(a partir da barra 200, que é onde a EMA200 existe), 6 símbolos de cripto.

## 3. Resultado agregado — SELL (é onde o D2' mexe)

| Horizonte | comum: n | média | mediana | acerto | so_nova: n | média | mediana | acerto |
|---|---|---|---|---|---|---|---|---|
| 1 barra  | 200 | -0,31% | -0,05% | 48,5% | 32 | **+1,08%** | **+1,42%** | **71,9%** |
| 3 barras | 200 | -0,10% | +0,20% | 52,5% | 32 | **+1,66%** | **+2,17%** | **62,5%** |
| 5 barras | 200 | -0,32% | +0,82% | 56,5% | 32 | +0,16% | -0,23% | 46,9% |
| 10 barras| 200 | -0,42% | -0,34% | 48,0% | 32 | +0,17% | +3,58% | 65,6% |
| 20 barras| 200 | **+2,32%** | +1,15% | 53,0% | 32 | **-5,60%** | -2,49% | 43,8% |

Leitura imediata: nas duas pontas curtas (1 e 3 barras) as entradas novas batem a base
com folga; em 5 e 10 o resultado é instável (a média cai mas a mediana sobe); e em 20
barras o sinal **inverte**.

O `comum` BUY (125 entradas) está no CSV como controlo: não tem nenhuma entrada `so_nova`,
porque o D2' não trouxe um único BUY — coerente com a medição anterior (`buy 581 -> 581`).

## 4. O que está por trás do -5,60% em 20 barras

Não é o D2' a estragar tudo — é **um regime**. Das 32 entradas novas, **8 estão em
abril/maio de 2025**, no rali violento de cripto:

| símbolo | datas | retorno a 20 barras |
|---|---|---|
| ETHUSD | 27/04, 03/05, 04/05/2025 | -38,10% / -38,30% / -39,00% |
| SOLUSD | 20/04, 21/04/2025 | -25,79% / -25,58% |
| DOGEUSD | 26/04, 28/04, 29/04/2025 | -24,38% / -25,15% / -26,74% |

Essas 8 entradas somam **-243 pontos percentuais**; as outras 24 somam **+63,9**, ou seja
**+2,66% de média** — praticamente igual à base `comum` (+2,32%).

E há uma explicação técnica, não uma desculpa: são precisamente as barras em que o preço
se afastou mais de 25% da EMA200 num rali forte. A guarda antiga recusava ler aí — e esse
`recusar` funcionava, de facto, como **filtro de crash/rally**. O D2' passa a ler nesses
regimes, e a regra do EA (RSI>55 + fast<slow) é **contra-tendência**: vende num rali. Em
1 e 3 barras ainda ganha (mean reversion); em 20 barras leva a pancada.

## 5. Concentração — um aviso sobre o +3,58% de mediana a 10 barras

ADAUSD contribui com 10 das 32 entradas e com **todo** o brilho do horizonte 10:

| horizonte | so_nova com ADA (32) | so_nova sem ADA (22) |
|---|---|---|
| 1 barra  | +1,08% (71,9% acerto) | **+0,98% (68,2% acerto)** |
| 3 barras | +1,66% (62,5% acerto) | **+0,78%** |
| 10 barras| +0,17% (65,6% acerto) | **-3,09%** |

Ou seja: a vantagem de 1 e 3 barras é **ampla** (não depende da ADA); a vantagem de 10
barras é **só ADA** e desaparece quando se retira o símbolo. Isso é o padrão clássico de
amostra pequena a fingir de edge.

## 6. Por símbolo (média a 1 / 3 / 20 barras, so_nova)

| símbolo | n | 1 barra | 3 barras | 20 barras |
|---|---|---|---|---|
| ADAUSD | 10 | +1,28% | +3,61% | +3,21% |
| DOGEUSD | 9 | +1,92% | +2,23% | -6,30% |
| XRPUSD | 3 | +0,59% | +2,45% | +2,27% |
| ETHUSD | 5 | +0,86% | +1,59% | **-25,98%** |
| SOLUSD | 5 | -0,34% | -3,63% | -6,30% |
| **TOTAL** | **32** | **+1,08%** | **+1,66%** | **-5,60%** |

## 7. Conclusão honesta

1. **Não há prova de edge.** O sinal do resultado **inverte** entre 3 barras (+1,66%) e 20
   barras (-5,60%), e a vantagem de 10 barras desaparece quando se retira a ADA. Isso é
   ruído com cauda gorda, não uma vantagem estável.
2. **O que o D2' faz está agora caracterizado.** Não é só "rede de segurança que devolve
   leitura": em D1, nos regimes de deslocamento extremo, ele **abre entradas
   contra-tendência** que a guarda antiga bloqueava. Essas entradas têm cauda esquerda
   grande (3 perdas de ~38-39% em ETH).
3. **Não muda nada no que o EA negoceia hoje.** Nenhuma das 5 instâncias opera D1; em M5 e
   H1 o delta medido é 0. O D2' continua a ser, na configuração actual, apenas leitura.
4. **Sinal de alarme para o futuro:** se algum dia se ligar D1 (ou multi-símbolo em D1)
   nesta estratégia, o D2' remove um travão que estava a travar precisamente o pior
   regime para uma regra de pullback contra-tendência. Nesse cenário o D2' precisa de um
   guarda-chuva adicional (ex.: exigir `ADX` alto *a favor* do sinal, ou bloquear leitura
   quando `|EMA200-preco|/preco` está acima de um limite duro), e não do D2' sozinho.

## 8. Limites desta medição

- 32 entradas é **amostra pequena**; um único símbolo (ADA, 10) e um único regime
  (abril/maio 2025, 8) dominam o agregado.
- O preço de entrada é o **fecho da barra**, não o bid vivo com spread; sem comissão, sem
  swap, sem slippage.
- Sem SL/TP/trail/break-even/parciais: mede-se direcção, não a gestão que o EA aplica.
- Sem confirmação MTF, sem ADX, sem tendência, sem score, sem IA — todos cortam dos dois
  lados, mas não estão quantificados aqui.
- Amostra = cache do terminal (810 barras D1 por série), não o histórico completo do
  servidor.
- Múltiplos horizontes testados sem correcção de múltiplas comparações: com 5 horizontes,
  um `p` nominal de 0,013 (teste de sinal a 1 barra, 23/32 acertos) deixa de ser
  convincente.

## 9. Próximo passo proposto

Se se quiser fechar o assunto com prova defensável, o único caminho é o **A/B de verdade
em Strategy Tester**: dois `.ex5` (guarda antiga vs D2') corridos com o mesmo `.set`, no
símbolo e timeframe que interessa, com custos e com a pipeline completa. Tudo o resto é
aproximação — incluindo esta medição.
