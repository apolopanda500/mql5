# MEDIÇÃO — 25/12/2026 — FREQUÊNCIA DO GERADOR DE SINAL

Pergunta: *o gerador de sinal é raro de mais, ou acerta pouco?* A resposta decide
entre dois remédios opostos, e por isso foi medida antes de qualquer mudança.

## 1. Fonte e método

`MQL5\Logs\20261223.log`, `20261224.log`, `20261225.log` — os únicos três dias
que o terminal ainda guarda. Extraí o contador do próprio EA,
`[SCANNER] RESUMO ... sinais=N`, que é reiniciado a cada janela de relatório,
e somei por símbolo/dia. O símbolo vem do campo `source` da linha
(`XAU_AI_PRO (SIMBOLO,M15)`).

**Exclusão declarada:** a instância GOLD não entra nesta conta. As 23 linhas de
`[SCANNER] RESUMO` dela em 23/12 têm 24 720–66 256 *visitas por janela*
(≈37 visitas/segundo) e `sinais` de 1 219 a 16 855 — isso é a **otimização no
Strategy Tester** das 00:01–01:47, não produção. Somá-la dava 178 663 "sinais" e
contaminava o resultado (erro meu na primeira passagem, corrigido aqui).

## 2. Resultado (instâncias de produção)

| Dia | BTCUSD | ETHUSD |
|---|---|---|
| 23/12 | 103 | 79 |
| 24/12 | 154 | 7 |
| 25/12 (até 15:30) | 16 | 14 |

Janelas analisadas: 115 `[SCANNER] RESUMO`.

Controlo independente, linhas `[SIGNAL]` efectivamente impressas nos 3 dias:
`BUY=101`, `SELL=12`, `NEUTRO=280` (a impressão é limitada a 1x/30 min e só na
mudança de estado, por isso serve de ordem de grandeza, não de contagem).

## 3. Conclusão contra a hipótese

**O gerador não é raro.** Em 23 e 24/12 o BTCUSD produziu 103 e 154 sinais por
dia (~4–6 por hora) e o ETHUSD 79 e 7. A hipótese "a regra do RSI quase nunca
dispara" está **refutada por medição**.

Consequência: as ~250 decisões de compra/venda geradas naqueles dois dias
**não viraram ordem nenhuma**, e o bloqueio estava a jusante — IA por classe
(R20), portão de edge (R18/R19), validação/custo. É exactamente esse conjunto
que o dono desligou às 14:30:58.

## 4. O que ainda não está medido (e não pode ser inventado)

O afrouxamento de 14:30 **não foi testado por um sinal**: na janela 14:31–15:45
o gerador deu `sinais=0` em 2 467 visitas, porque nos dois símbolos o RSI estava
abaixo de 50 **e a descer** (37.95 depois de 38.74; 40.58 depois de 42.62), que é
`NEUTRO` pela própria regra.

Portanto a única afirmação honesta hoje é: *o caminho sinal → ordem está agora
sem as duas guardas, mas ainda não passou por ele nenhum sinal*. A verificação
tem de ser feita no primeiro sinal:

```
filtro no journal: [SIGNAL] BUY   (ou SELL)
  -> logo a seguir: [AI] ... / [FUNIL] ... / [COST] ... / [RISK] ...
  -> e então: [EXECUTION] ordem aceite  ou  motivo escrito da recusa
```

## 5. O que isto exclui como próximo passo

- **Não** afrouxar a regra do RSI: ela dispara 100+ vezes/dia. Mexer nela
  aumenta frequência sem tocar na causa.
- **Não** "esperar mais um pouco" sem instrumento: o que falta é a primeira
  passagem sinal → ordem com as guardas novas, não tempo.

## 6. Recomendação registada

Quando o próximo `[SIGNAL] BUY/SELL` aparecer, a cadeia até `[EXECUTION]` tem de
ser lida inteira e comparada com o que acontecia antes de 14:30 (onde 100% era
recusado). Se o sinal passar a ordem, a decisão do dono está a funcionar e a
partir daí o que se mede é dinheiro; se **não** passar, há uma terceira guarda
desconhecida no caminho e é essa que tem de ser nomeada — não afrouxada às cegas.
