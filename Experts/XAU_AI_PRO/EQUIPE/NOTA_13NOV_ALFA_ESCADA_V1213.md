# NOTA 13/11/2026 — ALFA — ESCADA v1.2.213 (escala pela banca)

Registo do acto que fechou o pedido do DONO sobre a ARMADURA. Complementa
`NOTA_13NOV_ALFA_ESCADA_V1212.md` (que descreve a v1.2.212, trava ancorada no pico).

---

## 1. Pedido do DONO (literal)

> "sim aramar stop na entrada quando alvos passar de 5 usd mais dependendo da banca"

Lido como: a armadura continua a existir e a pôr o stop na entrada (regra escrita,
não se mexe), mas o Gatilho em USD deixa de ser um número fixo e passa a acompanhar
a banca.

## 2. Porque é que "5 USD fixos" estava errado (medido, não teórico)

Com `RiskPercent=0.5%` o lote cresce com o saldo. Logo, 5,00 USD valem cada vez
MENOS pontos de preço. Na banca de hoje (12 810,96 USD) a armadura dispara dentro
do ruído do símbolo — o mesmo defeito que já tinha aparecido no v1.2.16 (GBPUSD 0,41)
e no P1.55 (armadura a 1R). Um gatilho em dinheiro só é comparável entre contas se
for lido em função da banca.

## 3. O que foi feito (v1.2.213 / P1.3642)

Escala, não mudança de valor configurado:

- `Core/Config.mqh`: novo input `LadderBalanceRefUsd = 10000.0` — "banca de
  referencia (USD); 0 = escada fixa".
- `Management/MoneyLadder.mqh`: nova função `LadderBalanceScale()` =
  `clamp(saldo / LadderBalanceRefUsd, 1.0, 10.0)`, devolve `1.0` se a referência
  for `<= 0` ou o saldo ilegível. Calculada uma vez por passagem (não por posição).
- Os quatro degraus passam a valer `input × escala`:
  `armUsd`, `dLock`, `LadderLockTriggerUsd` e `alvoUsd`.

Propriedades do desenho:

| Propriedade | Efeito |
|---|---|
| `LadderBalanceRefUsd <= 0` | devolve exactamente o comportamento anterior (escada fixa) |
| banca menor que a referência | escala = 1,0 — nunca APERTA a escada |
| tecto 10× | impede que uma banca enorme transforme o degrau num alvo absurdo |
| geometria em preço | constante em qualquer saldo (é o que o mercado mede) |

Números na banca de hoje (12 810,96 / 10 000 = **escala 1,2811**):

| Degrau | Configurado | Efectivo agora |
|---|---|---|
| armadura (stop na entrada) | 5,00 USD | **6,41 USD** |
| lucro travado | 1,00 USD | **1,28 USD** |
| gatilho da trava | 7,00 USD | **8,97 USD** |
| alvo em dinheiro (piso) | 10,00 USD | **12,81 USD** |

## 4. Defeito encontrado e corrigido no caminho

A primeira compilação da v1.2.213 falhou com:

```
error: mismatched #ifdef/#endif pair, Management\MoneyLadder.mqh(2:1)
```

Causa: uma das edições por substituição de texto engoliu o `#endif` final do
include guard — o ficheiro terminava no `}` de `CheckMoneyLadder` e os últimos
bytes eram `0D 0A 7D 0D 0A 0D` (CRLF truncado a meio). Corrigido repondo
`#endif` como última linha, sem BOM, CRLF e UTF-8. Estado verificado:
1 `#ifndef` / 1 `#endif`, 495 linhas.

Lição de ferramenta: `replace_text_in_file` com âncora multi-linha é pouco fiável
em CRLF — ancorar SEMPRE por uma única linha, e depois verificar a cauda do
ficheiro antes de compilar.

## 5. Compilação e identidade do binário

| Campo | Valor |
|---|---|
| compilação | 0 errors, 0 warnings, 27 518 ms, cpu X64 Regular |
| ficheiro | `XAU_AI_PRO.ex5` |
| bytes | 1 051 574 |
| MD5 | `D1033EF3794DF4B827B00B809992FA0A` |
| mtime | 13/11/2026 15:56:49 |
| estabilidade | 3 leituras iguais (Get-FileHash + certutil) |
| rollback | `XAU_AI_PRO.ex5.bak_v1212_20261113` (a3cdc2917fb343d5636d7031c1143228) |

O terminal recarregou a frota sozinho às 15:56:51 → **15/15 em v1.2.213**
(medido por `[START]` no journal, 15 registos, 0 noutra versão).

## 6. Declaração (D-1)

`Tools/declarar-forward.ps1 -Agente ALFA` → EXITCODE=0, histórico com 19 entradas.

- versão `v1.2.213`, MD5 `D1033EF3794DF4B827B00B809992FA0A`, 1 051 574 B
- governança `A1706B…` (8 meta.json) — inalterada
- frota 15/15 LIGADO (15 frescos, 0 sem tick, 2 com cotação morta: USDCLP 12 677 s, USDCOP 10 599 s)
- memória 15/15 em v1.2.213
- `offset_servidor_h = 5` (desvio medido: local 15:57 = servidor 20:57)

### ACHADO de governança — o `inputs_sha256` NÃO mudou

`inputs_sha256` continua `AE7701B9…`, exactamente igual à v1.2.212, apesar de
esta versão acrescentar um input novo (`LadderBalanceRefUsd`). Motivo: o
fingerprint é lido do bloco `<inputs>` do `chart01.chr`, e esse bloco não tem a
chave nova — o EA corre com o DEFAULT compilado (10000.0), que é o desejado,
mas o papel não o registra.

Consequência: **acrescentar um input não deixa rasto no DECLARADO**. Não é
bloqueante (o default é o pretendido), mas é o A2 a manifestar-se de forma
concreta. Quem quiser fechar isto tem de fazer o fingerprint incluir os defaults
compilados, não só o `.chr`.

## 7. O que NÃO foi tocado

- `LadderArmUsd`, `LadderLockUsd`, `LadderLockTriggerUsd`, `LadderTpUsd` — valores
  configurados intactos; só passaram a ser lidos através da escala.
- Qualquer parâmetro de risco (`RiskPercent`, `MaxDailyLossPercent`,
  `MaxDrawdownPercent`, `MaxRiskPerTradePercentCap`, …).
- `MaxTotalRiskPercent`: o DECLARADO registra `2.5` (lido dos `.chr`) mas a frota
  em memória corre `0.5` (default de `Config.mqh:386`), como já estava assinalado
  no `LOCK.md`. NÃO corrigido — é ordem do DONO.
- Nenhum gráfico reanexado à mão, nenhuma ordem enviada.

## 8. Como medir o efeito a seguir

Sem `[LADDER]` desde o reload (15:56:40 → 16:01:00 devolveu 0 registos: a única
posição, USDCAD #11397357317, estava a −12,30 USD, longe dos 6,41 USD de armadura).

Quando houver eventos, comparar com a linha de base de hoje:

| Métrica | Antes (v1.2.212 e anteriores) |
|---|---|
| `[LADDER]` no dia | 13 linhas, 9 tickets |
| "STOP NA ENTRADA" | 9 (lucro 5,01 a 6,93 USD) |
| "STOP TRAVADO" | 2 (7,14 e 9,03 USD) |
| "ALVO EM DINHEIRO" | 0 |
| alvo em dinheiro publicado | 31,24 USD (piso do P1.3570) |

O que se espera ver: os "STOP NA ENTRADA" a aparecerem mais tarde (≥ 6,41 USD em
vez de 5,00) e o `[LADDER]` a distinguir `STOP TRAVADO` de `STOP TRAVADO (PICO)`
(P1.3641).

## 9. Continua por resolver (decisão do DONO)

1. **O penhasco do alvo.** 31,24 USD de alvo num trade cujo melhor resultado do
   dia foi +9,03. Zero alvos atingidos em 13 eventos. O P1.3570 fez do
   `LadderTpUsd` um PISO; com o TP declarado de 600 pts o piso sobe muito acima
   do que o preço faz. Mérito: o alvo nunca corta um trade bom. Custo: nunca fecha
   nada. A escala nova empurra o piso para 12,81 USD, mas quem manda continua a
   ser o `tpDeclUsd` do TP de 600 pontos.
2. **RR realizado ~0,09 contra 2,00 declarado** (0,55 efectivo pelo piso
   `MinRewardRatio`). Um stop cheio de 300 pts apaga ~11 vitórias de +5,70.
3. **Valor da referência da escala.** Hoje 10 000 USD dá escala 1,2811. Se o DONO
   preferir que a armadura valha exactamente os 5 USD na banca actual, a
   referência tem de ser ~12 810 (ou então `LadderBalanceRefUsd = 0` para voltar
   ao fixo).

---

*Registado por ALFA, 13/11/2026 15:57–16:01. LOCK estava LIVRE. Nenhum push,
nenhuma conta real, nenhum parâmetro de risco alterado.*
