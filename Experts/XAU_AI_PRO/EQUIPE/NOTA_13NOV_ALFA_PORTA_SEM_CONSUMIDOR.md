# A porta 9011 no `.env` nao tem consumidor — e o que sobrevive a reinstalacao e 9027

ALFA, 13/11/2026 ~21:00 local. Fecha a pergunta em aberto deixada em
`Docs\FINALIZAR_VERSAO_PC_20261113_GRAFICO_TEMA.md`:
*"XAU_GATEWAY_PORT no .env do instalar e INSTALADO PELO APP? Se sim, a proxima
reinstalacao sobrepoe a correcao."*

Resposta medida: **o instalador nao escreve essa chave. O app tambem nao.
Mas o `.env` nao governa a porta em nenhum dos dois lados — entao a "correcao"
registada em 13/11 e um controle sem consumidor, e o valor que sobrevive a
reinstalacao e o da variavel de ambiente do utilizador: 9027.**

## 1. Quem le a porta (medido no fonte, nao por suposicao)

| Lado | Ficheiro | O que faz |
|---|---|---|
| Rust (app) | `frontend\src-tauri\src\main.rs:511` | `porta_gateway()` = `std::env::var("XAU_GATEWAY_PORT")`, default **9001** |
| Rust (app) | `main.rs:107` | `token_do_dotenv()` abre o `.env` e **descarta tudo** o que nao seja `XAU_GATEWAY_TOKEN` (`if chave.trim() != "XAU_GATEWAY_TOKEN" { continue; }`) |
| Python (bridge) | `backend\mt5_gateway.py:79` | `os.environ.get("XAU_GATEWAY_PORT", "")`, default 9001 |
| Python (bridge) | `mt5_gateway.py:154-189` | **sem `python-dotenv`**: o parser caseiro (`_token_do_ambiente_ou_dotenv`) so serve para `XAU_GATEWAY_TOKEN` |

Consequencia de nome: os dois lados leem a **mesma** variavel de processo, e
nenhum dos dois le a porta do `.env`. O `.env` e, para a porta, ficheiro morto.

## 2. Quem escreve a porta (medido)

- `installer\installer.iss`, `installer\build_installer.cmd`,
  `frontend\src-tauri\windows\hooks.nsh`, `frontend\src-tauri\tauri.conf.json`:
  **zero** ocorrencias de `XAU_GATEWAY_PORT`. `hooks.nsh` PREINSTALL apaga so
  `$INSTDIR\{bridge, core, *.exe}`; PREUNINSTALL apaga so o atalho do Desktop.
  Nunca tocam em `%LOCALAPPDATA%\XAU AI PRO`.
- `resources` do bundle = `Python/models/**/*`, `core\xau-ai-pro-core.exe`,
  `bridge/**/*`. Um `.env` nao e recurso empacotado, logo nao e reescrito.
- No Rust, os unicos `fs::write` sao `config.json` (L235) e `auth.json` (L411).
  `set_var` nao existe no ficheiro.
- `XAU_GATEWAY_PORT` aparece em 4 sitios do repo: `main.rs` (leitura),
  `start_gateway.bat`, `start_gateway_autostart.cmd`, `reiniciar_gateway.bat`
  — os tres launchers fazem `set XAU_GATEWAY_PORT=9027` na propria sessao.

## 3. O valor que persiste (medido agora, leitura do registo)

```
reg query "HKCU\Environment" /v XAU_GATEWAY_PORT
    XAU_GATEWAY_PORT    REG_SZ    9027
```

`HKCU\Environment` e a variavel do utilizador: sobrevive a reinstalacao, a
reboot e a atualizacao do app. **Nao e 9011.** O valor 9027 e a porta do
gateway do repositorio (`backend.fastapi_gateway`, tarefa
`AIGateway9027_Watchdog`) — a mesma que o EA le em `/api/ai/predict`.

## 4. O que isto significa para a reinstalacao

1. A reinstalacao **nao apaga** `%LOCALAPPDATA%\XAU AI PRO\.env` (medido: nada
   no instalador toca nessa pasta). A linha `XAU_GATEWAY_PORT=9011` la escrita
   sobrevive — mas nao decide nada.
2. Quem decide a porta e `HKCU\Environment` = **9027**. Um app aberto pelo
   atalho do Menu Iniciar (criado pelo NSIS, sem launcher a reescrever a
   variavel) nasce a apontar para 9027, nao para o bridge proprio em 9011.
3. Portanto a pergunta "a correcao sobrevive?" tem duas respostas distintas e
   e preciso nao as confundir: o **texto** sobrevive; o **efeito** nunca
   existiu. O que o app obedece e 9027.

## 5. O que NAO foi provado aqui

- Nao medi se 9027 serve hoje todas as rotas que o frontend pede. Em 13/11
  05:25 `_universal_candles('mt5','metals','XAUUSD')` em 9027 deu
  `ok=True, count=10`; o 404 antigo era noutra rota (`/api/publico/ohlc`).
  Nao afirmo que o grafico quebra com 9027 — afirmo que **o `.env` nao protege
  nada**, e que a unica ancora real e o registo.
- Nao alterei a variavel de ambiente, nem o `.env`, nem o instalador. Nenhuma
  escrita de configuracao nesta accao: so leitura (`findstr`, `reg query`,
  leitura de fonte).

## 6. Correcao proposta (para o dono decidir, nao aplicada)

Uma porta, um sitio. Tres opcoes, por ordem de robustez:

- **A)** O instalador NSIS (hook POSTINSTALL) grava
  `XAU_GATEWAY_PORT` em `HKCU\Environment` com o valor do bridge empacotado, e
  o app passa a ler so dali. Uma ancora, sobrevive a tudo, visivel no sistema.
- **B)** O app grava a porta no arranque (`config.json`, que ja escreve) e
  `porta_gateway()` passa a ler `config.json` antes do ambiente. Fica dentro do
  app data, sem tocar no registo.
- **C)** Aceitar 9027 como porta unica do produto e remover a linha 9011 do
  `.env` instalado, para o ficheiro nao mentir. Custa: o bridge deixa de ter
  porta propria e passa a depender do gateway do repositorio.

Em qualquer das tres, apagar a linha `XAU_GATEWAY_PORT` do `.env` instalado —
enquanto ela la estiver, o proximo agente volta a acreditar que ela governa a
porta. E o AGENTS.md §9: um controle que nada le e pior que a ausencia dele.

Nota de seguranca, sem valor: `HKCU\Environment` tambem guarda
`XAU_GATEWAY_TOKEN` em texto simples. Nao reproduzo o valor aqui nem em log.
