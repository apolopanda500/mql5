<#
  limpar-mql5.ps1 - limpeza de lixo REGENERAVEL (MQL5 + caches do user)
  =====================================================================
  REGENERAVEL = o que o Windows / o build / o npm refaz sozinho.

  NUNCA TOCA EM:
    - Files\Data\*.csv e Files\Data\*.pkl        (dados e modelos do forward)
    - Python\models\ e src-tauri\Python\models\  (modelos .pkl)
    - bridge\_internal e src-tauri\core\*.exe     (resources do app em runtime)
    - .ex5 (em uso ou em Backup), Profiles\, .git, .env, .venv
    - node_modules (esta a ser usado pelo dev server)
    - logs do MT5 de hoje e de ontem (o forward mede o journal)

  USO:
    powershell -NoProfile -ExecutionPolicy Bypass -File Tools\limpar-mql5.ps1
    powershell ... -DryRun        (so mede, nao apaga - e o default seguro)
    powershell ... -IncluirCaches (limpa tambem npm/pip/playwright)
#>
[CmdletBinding()]
param(
  [switch]$DryRun,
  [switch]$IncluirCaches
)

$ErrorActionPreference = 'Continue'
$MQL5 = 'C:\Users\Micro\AppData\Roaming\MetaQuotes\Terminal\D0E8209F77C8CF37AD8BF550E51FF075\MQL5'
$APP  = Join-Path $MQL5 'Files\XAU_AI_PRO'
$antes = [int64](Get-PSDrive C).Free
$registo = @()

function Sz([string]$p) {
  if (-not (Test-Path -LiteralPath $p)) { return 0 }
  [int64]((Get-ChildItem -LiteralPath $p -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum)
}

function Apagar([string]$rotulo, [string[]]$itens) {
  $total = 0
  foreach ($i in $itens) {
    if (-not $i) { continue }
    if (-not (Test-Path -LiteralPath $i)) { continue }
    $s = Sz $i
    $total += $s
    if (-not $DryRun) { Remove-Item -LiteralPath $i -Recurse -Force -ErrorAction SilentlyContinue }
  }
  if ($total -gt 0) {
    $script:registo += ('{0} {1,-50} {2,8} MB' -f $(if ($DryRun) { '[DRY]' } else { '[OK] ' }), $rotulo, [math]::Round($total / 1MB, 1))
  }
}

Write-Host ("livre ANTES : {0} MB" -f [math]::Round((Get-PSDrive C).Free / 1MB, 0)) -ForegroundColor Cyan

# 1. cache de build Rust do crate `core` (refaz com `cargo build`)
Apagar 'cache de build Rust (core/target)' @((Join-Path $APP 'core\target'))

# 2. logs da app que nao estao a ser escritos (o vivo e gateway_autostart.log)
$logApp = Join-Path $APP 'Logs'
if (Test-Path -LiteralPath $logApp) {
  Apagar 'logs antigos da app (Files\XAU_AI_PRO\Logs)' @(
    Get-ChildItem -LiteralPath $logApp -File -Force -ErrorAction SilentlyContinue |
      Where-Object { $_.Name -ne 'gateway_autostart.log' } |
      ForEach-Object { $_.FullName })
}

# 3. scratch em Files\Temp: logs de gateway, respostas MCP grandes, pastas .tmp*
$tempApp = Join-Path $APP 'Temp'
if (Test-Path -LiteralPath $tempApp) {
  Apagar 'scratch: logs/respostas MCP em Files\Temp' @(
    Get-ChildItem -LiteralPath $tempApp -File -Force -ErrorAction SilentlyContinue |
      Where-Object { $_.Extension -in '.log', '.txt' -and $_.Length -gt 200KB } |
      ForEach-Object { $_.FullName })
  Apagar 'scratch: pastas .tmp* em Files\Temp' @(
    Get-ChildItem -LiteralPath $tempApp -Directory -Force -ErrorAction SilentlyContinue |
      Where-Object { $_.Name -like '.tmp*' } |
      ForEach-Object { $_.FullName })
}

# 3b. scratch grande na raiz de Files\Temp (respostas MCP, logs antigos)
$tempRaiz = Join-Path $MQL5 'Files\Temp'
if (Test-Path -LiteralPath $tempRaiz) {
  Apagar 'scratch grande em Files\Temp (raiz)' @(
    Get-ChildItem -LiteralPath $tempRaiz -File -Force -ErrorAction SilentlyContinue |
      Where-Object { $_.Extension -in '.log', '.txt' -and $_.Length -gt 1MB } |
      ForEach-Object { $_.FullName })
}

# 4. pytest: base temp + cache (regeneravel)
Apagar 'pytest (base-temp + cache)' @(
  (Join-Path $APP '.pytest-tmp-basetemp'),
  (Join-Path $APP '.pytest_cache'))

# 5. __pycache__ dentro do projeto (regeneravel)
Apagar '__pycache__ do projeto' @(
  Get-ChildItem -LiteralPath $APP -Recurse -Directory -Filter '__pycache__' -Force -ErrorAction SilentlyContinue |
    Where-Object { $_.FullName -notmatch '\\\.venv\\|node_modules' } |
    ForEach-Object { $_.FullName })

# 6. logs do MT5: so os que tem mais de 2 dias (hoje+ontem ficam - o forward mede o journal)
$logsMql = Join-Path $MQL5 'Logs'
if (Test-Path -LiteralPath $logsMql) {
  $limite = (Get-Date).AddDays(-2)
  Apagar 'logs do MT5 com mais de 2 dias' @(
    Get-ChildItem -LiteralPath $logsMql -File -Force -ErrorAction SilentlyContinue |
      Where-Object { $_.LastWriteTime -lt $limite } |
      ForEach-Object { $_.FullName })
}

# 7. vite: bundle antigo (refaz com `npm run build`)
Apagar 'vite: dist antigo' @((Join-Path $APP 'frontend\dist'))

# 8. caches de ferramentas (regeneravel) - so com -IncluirCaches
if ($IncluirCaches) {
  Apagar 'pip: temporarios de instalacao' @(
    Get-ChildItem -LiteralPath 'C:\Users\Micro\AppData\Local\Temp' -Directory -Force -ErrorAction SilentlyContinue |
      Where-Object { $_.Name -like 'pip-install-*' -or $_.Name -like 'pip-build-env-*' } |
      ForEach-Object { $_.FullName })
  Apagar 'npm: cache de downloads' @(
    (Join-Path $env:LOCALAPPDATA 'npm-cache\_cacache'))
  Apagar 'npm: pacotes npx temporarios' @(
    (Join-Path $env:LOCALAPPDATA 'npm-cache\_npx'))
  Apagar 'pip: cache de wheels' @((Join-Path $env:LOCALAPPDATA 'pip\Cache'))
  Apagar 'playwright: chromium headless shell (redundante)' @(
    (Join-Path $env:LOCALAPPDATA 'ms-playwright\chromium_headless_shell-1254'))
}

Write-Host ''
$registo | ForEach-Object { Write-Host ('  ' + $_) }
$depois = [int64](Get-PSDrive C).Free
Write-Host ''
Write-Host ("livre DEPOIS : {0} MB  (ganho {1} MB)" -f [math]::Round($depois / 1MB, 0), [math]::Round(($depois - $antes) / 1MB, 0)) -ForegroundColor Green
Write-Host 'NAO foi tocado: Data\*.csv, Data\*.pkl, Python\models, src-tauri\Python\models, bridge\_internal, .ex5, Profiles, .git, .env, .venv, node_modules, logs de hoje/ontem, cargo registry (o build precisa dele).' -ForegroundColor DarkGray
exit 0
