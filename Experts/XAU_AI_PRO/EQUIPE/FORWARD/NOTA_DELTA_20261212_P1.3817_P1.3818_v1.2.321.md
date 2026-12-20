> **SUPERSEDIDA EM 12/12/2026 06:19.** O build v1.2.321 (MD5 B9F803B83B859E782CB7B0644A1F0552) que esta nota descreve CRASHAVA o EA no arranque: `Access violation at 0x0000000000000000` em 06:11:11.353 (ETHUSD) e 06:11:19.349 (BTCUSD), as duas instancias removidas dos graficos. Ver `NOTA_DELTA_20261212_P1.3819_v1.2.322.md`, que documenta a causa (ABI do sqlite3), a reversao da macro e o build valido (1 324 160 B, MD5 B6F5ECB574EFF04BB7B40F03AEE57D7C).

# NOTA DELTA - 12/12/2026 - v1.2.321 (P1.3817 + P1.3818)

Conta demo 1302510369 (hedging) - XMGlobal-MT5 6 - terminal build 6380 X64 Regular.
Binario anterior em producao: v1.2.320, .ex5 1 318 860 B, mtime 11/12/2026 06:03:21.

## Objectivo

Build UNICO que traga o que as charts ja' pediam por input e que nunca existiu no
binario, mais a primeira identidade formal desde 10/12:

- (a) sqlite com a macro definida;
- (b) MCP com token de 8+ caracteres, sem segredo em fonte nem em preset;
- (c) bump formal de versao nas seis fontes de identidade.

Para o dono reanexar e religar o bit `MQL_TRADE_ALLOWED` UMA so' vez.

## Medido ANTES (journal do expert, 12/12/2026 02:57, build v1.2.320)

1. `[DATABASE] DESATIVADA | build sem sqlite3 (macro XAI_USE_SQLITE_DLL nao
   definida) | input EnableDatabase=true -> PEDIDA mas NAO suportada neste build:
   nada e gravado na base | caminho que seria usado=...`
   Nas DUAS charts. O operador pediu a base e o binario nao a tinha.
2. `[MCP] desligado | token com 0 caracteres, minimo 8` e
   `[MCP] nao arrancou | token com 0 caracteres, minimo 8 (input MCPServerToken)`.
   `EnableMCPServer=true` e o token so' podia vir do input, que esta vazio.
3. O checklist de producao dizia 17/17: nenhum item media (1) nem (2).

Pre-condicao do P1.58, medida antes de ligar a macro:
`terminal_get_info` -> `experts_dll_allowed=true`. `MQL5\Libraries\sqlite3.dll`
existe (1 541 992 B). A pasta `Experts\XAU_AI_PRO\Enterprise\Data` NAO existia
(sem ela o `sqlite3_open` devolve `unable to open database file`).

## Alteracoes

| Ficheiro | Alteracao |
|---|---|
| `Enterprise/DatabaseManager.mqh` | `#define XAI_USE_SQLITE_DLL` activa (P1.3817); continua condicional |
| `Enterprise/Data/` | pasta criada (destino do `xau_ai_pro.db`) |
| `Core/MCPServer.mqh` | `MCP_TOKEN_FILE`, `MCPLoadTokenFromFile()`, `MCPResolveToken()` (P1.3818) |
| `XAU_AI_PRO.mq5` | init do MCP usa o resolver e publica a ORIGEM do token, nunca o valor |
| `Enterprise/VersionManager.mqh` | `EA_VERSION_STRING "1.2.321"` + entrada de changelog |
| `Monitoring/EventEmitter.mqh` | `EV_VERSION_STRING "1.2.321"` |
| `XAU_AI_PRO.mqproj` | `"version":"1.521"` + descricao `v1.2.321` |
| `XAU_AI_PRO.mq5` | cabecalho `v1.2.321` + `#property version "1.521"` + nota do ciclo |

Sem qualquer alteracao a limite, lote, alvo, stop, spread, preco, RR, confianca de
IA, regra de entrada ou de saida, ou parametro de risco.

### Token do MCP (P1.3818)

Fonte em ficheiro, padrao `SecretFile` do `MT5_Adapter_EA`:

```
MQL5\Files\XAU_AI_PRO\secrets.d\mcp_token.txt     (uma linha, 8+ caracteres)
```

O nome da pasta foi escolhido de proposito: `Files/XAU_AI_PRO/` e' um repositorio
git ANINHADO e a regra `.gitignore:99: **/secrets.*` ja' existente passa a cobrir
o ficheiro. Provado com `git check-ignore -v` -> `**/secrets.*  secrets.d/mcp_token.txt`
e `git status --porcelain` -> vazio. O segredo NAO e' rastreavel em nenhum dos
dois repositorios. O valor nunca vai para o journal, para presets nem para docs.

Prioridade: input `MCPServerToken` com 8+ caracteres manda; senao vale o ficheiro.
O token literal publico (`xau-mcp-local-2026`) continua recusado como no P2.16.

## Validacao

- Compilacao `metaeditor64.exe /compile` -> **0 errors, 0 warnings**, X64 Regular.
- `.ex5` 1 327 012 B, mtime 12/12/2026 03:46:27, **MD5 B9F803B83B859E782CB7B0644A1F0552**.
- Seis fontes de identidade conferidas: `mq5:3` v1.2.321, `mq5:1118`
  `#property version "1.521"`, `mqproj:7` `"1.521"`, `mqproj:8` descricao
  v1.2.321, `VersionManager.mqh:14` `EA_VERSION_STRING "1.2.321"`,
  `EventEmitter.mqh:83` `EV_VERSION_STRING "1.2.321"`.
- Forward NAO foi tocado: nenhum grafico reanexado, nenhum `MQL_TRADE_ALLOWED`
  derrubado. Posicoes no fim do ciclo: 1 manual ETHUSD SELL 0.02 (magic 0,
  aberta 08/12 17:13:28), 0 ordens.

## Incidente e recuperacao (registado por honestidade de historico)

Durante o ciclo, ao tentar reverter `Enterprise/VersionManager.mqh` com
`git checkout --`, o ficheiro foi reposto ao HEAD do repositorio, que estava em
**v1.2.269** e nao no estado anterior a edicao (a arvore tem 51 versoes de
trabalho nao commitadas). O ficheiro foi reconstruido a partir de
`Files\Backup\P1_3812\VersionManager.mqh` (v1.2.318, 09/12 23:33:45) mais as
entradas v1.2.319 e v1.2.320, transcritas dos registos da sessao.

Verificacao da reconstrucao: **307 linhas**, exactamente as do ficheiro original
(304 do backup + 3 entradas). Delta de bytes face ao original: +1 910, dos quais
1 908 sao a entrada nova; os 2 restantes ficam por conta de duas transcricoes.
Nenhuma linha de codigo de `VersionManager.mqh` foi perdida.

Licao registada: nesta arvore **nunca** usar `git checkout/restore` sobre ficheiros
do EA, porque o HEAD esta dezenas de versoes atras do working tree.

## Pendente para o dono (unico passo manual)

1. Reanexar `XAU_AI_PRO` nos dois graficos M15 (BTCUSD e ETHUSD) para o novo
   `.ex5` entrar em memoria.
2. F7 > Comum > `Permitir negociacao algoritmica` em cada grafico (P1.3816: o
   reload derruba o bit por grafico).
3. Conferir no journal do expert: `[START] XAU_AI_PRO v1.2.321`,
   `[DATABASE] Connected: ...xau_ai_pro.db` e
   `[MCP] servidor ativo | metodos=... | token de ficheiro MQL5\Files\XAU_AI_PRO\secrets.d\mcp_token.txt`.

## Observado, NAO alterado (decisao do dono)

- `Files\XAU_AI_PRO\ai_floor.txt` = `30.0` sobrepoe silenciosamente
  `AIAuthorityMinScore=70.00` (visivel como `[AI] PISO | valor=30.00 (override)`).
- `MinAIConfidence` divergente entre charts (BTCUSD 30 / ETHUSD 35).
- `CopilotHubToken` em texto claro no perfil `.chr`.
- `input string DatabasePath` (`Core/Config.mqh:1080`) nao e' lido pelo
  `DatabaseManager`, que usa um caminho proprio - input morto.
