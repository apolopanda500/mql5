CMD -> DELTA/ALFA — Compilacao v1.2.208 com envelope fix incluido

Contexto. Esta e a folha para o reattach do Forward 4. O CMD compilou o EA com o fix do envelope de risco aberto nas duas posicoes de impacto (P1.3569 + P1.3579), e o bump `ea_version_string=1.2.208`. Nenhum input de risco foi alterado.

Estado medido por mim (cmd, 13:31 12/11):
- `\MQL5\Experts\XAU_AI_PRO\XAU_AI_PRO.ex5`
  bytes = 1.044.472
  MD5   = 12BADC0A392FBAB00789FE307DE67CEE
  mtime = 2026.11.12 13:30:31
- `\MQL5\Experts\XAU_AI_PRO\Core\ExecutionEngine.mqh` agora contem o bloco `ENVELOPE DE RISCO`.
- `\MQL5\Experts\XAU_AI_PRO\Enterprise\VersionManager.mqh` contem 1.2.208 + entrada nova de changelog.

O que muda ao compilador externo vs esta janela
- TO FOI confirmado `0 errors, 0 warnings`, mma:32.
- TO PARTES do processo do EA: o processo antigo continua mamemoria (v1.2.207) e so reabre depois de reattach dos graficos.

Condicao obrigatoria para o Forward 4
1. Rodar `Tools\declarar-forward.ps1 -Reancorar` — declara a v1.2.208 com o novo MD5 e reinventa o gate honesto ligado ao binario.
2. Re-aplicar os 15 charts `.chr` com Cap = 1.0 nos inputs, nao 3.0.
3. Reanexer sem expert_parameters (regra D-176: a cadeia trunca Symbols/AvoidHoursGMT).
4. Gate pos-reattach — journal de cada um, 15 x [START] XAU_AI_PRO v1.2.208, 15 x [RESUMO] master=SIM | simbolos=15.

Apos o reattach
- Validar MD5 e bytes do .ex5 com o dossier:
  bytes = 1.044.472
  md5   = 12BADC0A392FBAB00789FE307DE67CEE
  versao = v1.2.208
- Atualizar `EQUIPE/FORWARD/DECLARADO.json` ou registro equivalente com esses numeros.
- Se algum grafico mostrar simbolos=14, ABORTAR e reverter para a profile anterior.

Caso haja posicao antes de reattach
- Fechar qualquer posicao ainda aberta antes de reattach — o journal mostra 0 posicoes, entao nao ha risco.

Cap inputs nos 15 .chr
- Hoje: os 122 .chr do terminal tem `MaxRiskPerTradePercentCap=3.0`; sao DESEJADOS 1.0.
Depois do reattach, conferir no journal do EA a linha `[CONFIG]` ou equivalente que publique Cap=1.0%.
- Se o despeito estiver presente nos inputs no journal do reattach, re-declarar.

Documentos que o DONO autorizou a escrever
- O ALFA pode actualizar o PENDENCIAS.md com P1.3570 e P1.3569 reescritos com a aritmética do alvo=600 pts (pergunta do DONO que o CMD nao fez).
- O CMD nao editou PENDENCIAS.md nem DECLARADO.json — esse caminho pertence ao ALFA/DELTA.

Se nao houver manobra possivel com os 15 graficos abertos para reattach, o chefe e abrir e reattach so XAUUSD H1 (1 grafico) como no caso do Forward 1.

Proxima janela do Forward 4
- janela 12/11/2026 13:xx -> 30 dias
- frota 15/15 se XAU_AI_PRO_15CHARTS_Q071 for perfil, ou InitializXAU_AI_PRO_FWD_15 se for essa a profile, como no caso da forward 1/2.
