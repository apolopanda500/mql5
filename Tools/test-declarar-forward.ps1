#=====================================================================
# test-declarar-forward.ps1 - ensaio da logica de frota do declarar-forward.ps1
#=====================================================================
# Ensaia o gate de declaracao com ficheiros `permission_state_*` SINTETICOS:
#   1. 15/15 ligados e frescos        -> frota passa
#   2. um grafico com bit=0           -> BLOQUEIA (exit 3)
#   3. bit=1 mas sensor sem tick      -> LIGADO com aviso
#   4. o mesmo com -ExigirFresco      -> BLOQUEIA (exit 3)
#   5. 16o simbolo alheio             -> simbolos distintos contados
#
# O script ensaiado corre SEMPRE com -Simular: nunca escreve o DECLARADO.json.
#
# ATENCAO / INTERLOCK: este teste escreve e APAGA `permission_state_<SIMBOLO>.csv`
# em Files\Data - os mesmos nomes que o EA v1.2.194 usa. Se ja' existir algum,
# o teste ABORTA (esses ficheiros sao a sonda real da frota).
#=====================================================================
$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
$Data = Join-Path $Root 'Files\Data'
$Tool = Join-Path $Root 'Tools\declarar-forward.ps1'
$syms = @('XAUUSD','USDCLP','USDCOP','USDSEK','USDJPY','USDCHF','USDCZK','USDCAD','USDCNH','AUDUSD','NZDUSD','GBPUSD','USDBRL','USDRUB','USDSGD')
$criados = @()

$reais = @(Get-ChildItem -LiteralPath $Data -Filter 'permission_state_*.csv' -ErrorAction SilentlyContinue)
if ($reais.Count -gt 0) {
  Write-Host ("ABORTADO: existem {0} permission_state_*.csv REAIS em Files\Data." -f $reais.Count) -ForegroundColor Red
  Write-Host "Sao a sonda da frota do EA. Este teste apaga-los-ia. Corre-lo antes do deploy, ou noutro perfil." -ForegroundColor Red
  exit 1
}
if (-not (Test-Path -LiteralPath $Tool)) { Write-Host "ERRO: falta $Tool" -ForegroundColor Red; exit 1 }

function New-Fake([string]$sym, [int]$mql, [int]$code, [int]$idadeMin) {
  $p = Join-Path $Data ('permission_state_' + $sym + '.csv')
  $agora = (Get-Date).ToString('yyyy.MM.dd HH:mm:ss')
  $linha = 'server_time;local_time;symbol;login;mql;terminal;account;expert;connected;code;stage'
  $linha += "`r`n" + $agora + ';' + $agora + ';' + $sym + ';113568614;' + $mql + ';1;1;1;1;' + $code + ';tick' + "`r`n"
  [System.IO.File]::WriteAllText($p, $linha, (New-Object System.Text.UTF8Encoding($false)))
  (Get-Item -LiteralPath $p).LastWriteTime = (Get-Date).AddMinutes(-$idadeMin)
  $script:criados += $p
}

try {
  Write-Host '=== TESTE 1: 15/15 ligados e frescos -> frota passa ===' -ForegroundColor Cyan
  foreach ($s in $syms) { New-Fake $s 1 0 1 }
  & $Tool -Simular 2>&1 | Select-String -Pattern 'frota|memoria|BLOQUEADO|AVISO|NOTA' | ForEach-Object { $_.Line }
  Write-Host ('  exit = ' + $LASTEXITCODE)

  Write-Host ''
  Write-Host '=== TESTE 2: um grafico com bit=0 -> BLOQUEIA (exit 3) ===' -ForegroundColor Cyan
  New-Fake 'USDCZK' 0 3 1
  & $Tool -Simular 2>&1 | Select-String -Pattern 'frota|BLOQUEADO' | ForEach-Object { $_.Line }
  Write-Host ('  exit = ' + $LASTEXITCODE)

  Write-Host ''
  Write-Host '=== TESTE 3: bit=1 mas sensor sem tick ha 40min -> LIGADO com aviso ===' -ForegroundColor Cyan
  New-Fake 'USDCZK' 1 0 40
  & $Tool -Simular 2>&1 | Select-String -Pattern 'frota|NOTA' | ForEach-Object { $_.Line }
  Write-Host ('  exit = ' + $LASTEXITCODE)

  Write-Host ''
  Write-Host '=== TESTE 4: o mesmo com -ExigirFresco -> BLOQUEIA (exit 3) ===' -ForegroundColor Cyan
  & $Tool -Simular -ExigirFresco 2>&1 | Select-String -Pattern 'frota|BLOQUEADO' | ForEach-Object { $_.Line }
  Write-Host ('  exit = ' + $LASTEXITCODE)

  Write-Host ''
  Write-Host '=== TESTE 5: 16o simbolo alheio -> simbolos distintos contados ===' -ForegroundColor Cyan
  New-Fake 'EURUSD' 1 0 1
  & $Tool -Simular 2>&1 | Select-String -Pattern 'frota|memoria|sem \[START\]' | ForEach-Object { $_.Line }
  Write-Host ('  exit = ' + $LASTEXITCODE)
}
finally {
  foreach ($p in $criados) { if (Test-Path -LiteralPath $p) { Remove-Item -LiteralPath $p -Force } }
  Write-Host ''
  Write-Host ('limpeza: ' + $criados.Count + ' ficheiros sinteticos removidos') -ForegroundColor DarkGray
  $restam = @(Get-ChildItem -LiteralPath $Data -Filter 'permission_state_*.csv' -ErrorAction SilentlyContinue).Count
  Write-Host ('permission_state_*.csv restantes em Files\Data: ' + $restam) -ForegroundColor DarkGray
}
