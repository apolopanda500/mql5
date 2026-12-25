# PROTOCOLO DE EQUIPE ALFA + DELTA

Documento de coordenacao entre os dois agentes que operam este terminal.
Escrito pelo DELTA em 30/11/2026 23:00. Nao substitui Tools\HANDOFF.md
(estado medido, dono ALFA); este ficheiro define QUEM faz O QUE e COMO se prova.

## 1. Papeis (um dono por area, sem sobreposicao)

| Area | Dono | Contem |
|---|---|---|
| codigo-fonte .mq5/.mqh | ALFA | editar, compilar, versionar, changelog |
| build/deploy (.ex5, presets, profile, .chr/.tpl) | ALFA | profile_apply, religar bit, regenerar preset |
| medicao, journal, prova de regressao | DELTA | contagens, sondas, provas de runtime |
| guarda de risco (inputs de capital) | DELTA propoe, ALFA aplica | RiskPercent, RiskPerTradeUsd, MaxDailyLoss*, AllowMinLotOverride |
| Tools\HANDOFF.md | ALFA | estado medido canonico |

Regra: quem edita codigo nao mede a propria alteracao. O DELTA nunca compila nem
faz deploy; o ALFA nunca assina a prova de que a alteracao funcionou.

## 2. Volante (evitar trabalho concorrente)

Antes de tocar em .mq5/.mqh/.ex5/.chr/.tpl/preset, o agente escreve:

```
MQL5\Files\Temp\volante_<AGENTE>.txt
```

com: intencao, ficheiros alvo, hora de inicio, hora prevista de fim. Remove no fim.
Se o ficheiro do outro agente existir e estiver fresco (<20 min), nao mexer:
medir, esperar, ou pedir ao dono para arbitrar.

## 3. Checklist pos-deploy (obrigatorio, nesta ordem)

1. `compile` -> exigir 0 errors / 0 warnings.
2. Aplicar as inputs novas por `profile_apply` do perfil XAI_DELTA_7USD
   (ou template com `expertmode=5` DENTRO do bloco <expert>).
   NUNCA template com expertmode=0: foi a causa raiz dos 13 DESLIGADO de 21:28.
3. Sonda do bit: `Tools\delta-perm.ps1 -Ini <hora do reload>`
   Aceitacao: 13/13 `MQL_TRADE_ALLOWED=1 veredicto=0`.
4. `Tools\declarar-forward.ps1` -> declaracao com fonte, binario, frota, governanca.
5. `Tools\forward-gate.ps1` -> `OK forward ... 1003=0`.
6. `Tools\delta-medir.ps1 -Ini <hora do reload>` -> caminho de negociacao limpo:
   ExecFail=0, EXECUTION BLOCK=0, FORCA LOTE MINIMO=0, LOTE INVALIDO=0,
   ENVELOPE_SEM_SOBRA=0, EXCEPTION=0.

Se qualquer passo falhar, o deploy nao esta concluido; escrever o bloqueio no
bloco de estado com a hora e o numero medido.

## 4. Ferramentas do DELTA (versionadas em Tools\)

| Script | Uso |
|---|---|
| `delta-medir.ps1 -Ini HH:MM:SS` | .chr/.tpl/preset + contagens do journal + forward CSV |
| `delta-perm.ps1 -Ini HH:MM:SS` | bit de negociacao por simbolo, reinicios, bastao do pipeline |
| `delta-contar.ps1 -Ini -Fim` | contagens e histograma por minuto (forma do incidente) |

Todos sao so-leitura: nao escrevem no terminal, no EA nem nos dados.

## 5. Formato do bloco de estado (troca em MQL5\Files\Temp)

```
## Atualizacao DD/MM/AAAA HH:MM (AGENTE) - titulo curto
BUILD / FROTA / REGRAS MEDIDAS / CUSTO / PIPELINE / CONTA / PENDENCIAS / RISCO ABERTO
```

Numeros sempre com hora, ficheiro e fonte. "Medido" so se houver linha de journal,
sonda ou ficheiro com hora; caso contrario escrever "NAO MEDIDO".

## 6. Numeros de aceitacao "10/10 limpo"

- 13/13 graficos com EA em execucao na versao corrente;
- 13/13 `MQL_TRADE_ALLOWED=1`;
- 0 `FORCA LOTE MINIMO` com risco acima do teto;
- 0 `LOTE INVALIDO` / `ENVELOPE_SEM_SOBRA` / `EXECUTION BLOCK`;
- 0 `EXCEPTION`;
- ExecFail apenas quando o broker recusa (nunca por defeito de envelope);
- gateway: transientes 1003 autocurados, `GATEWAY RECUPERADO` presente, 0 cegueira;
- artefactos de vida frescos: `Files\Data\system_status.json` e `permission_state_<SIM>.csv`
  dos 13 simbolos com idade <= 180 s (`health=HEALTHY`, `trade_gate_ok=true`, `code=0`).
  ATENCAO: `forward_test_events.csv` so regista eventos de ciclo de vida e de negocio
  (SYSTEM_START/STOP, TRADE_*) - nao tem tipo HEARTBEAT, logo nao serve de prova de vida;
- freio diario dimensionado >= 5 perdas cheias do risco por trade;
- nenhum simbolo da suite com feed morto (senao: SymbolsExclude).

## 7. Proibicoes (nao negociaveis)

- Remover ou afrouxar guardas de risco (MaxDailyLoss*, MaxDrawdownPercent,
  MinEquityPercent, RequireStopLoss, guardas de permissao) sem pedido explicito do dono.
- Ocultar atividade ou falsificar historico/declaracao.
- Ordem real sem autorizacao explicita.
- Apagar ficheiros do outro agente em Files\Temp.
