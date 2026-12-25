param(
  [string]$ChartFile = '',           # ex: chart03.chr
  [switch]$Todos,                    # processa os 13
  [string]$Exclude = 'USDRUB,USDCOP,USDCLP',
  [switch]$Simular
)
$Root = 'C:\Users\Micro\AppData\Roaming\MetaQuotes\Terminal\D0E8209F77C8CF37AD8BF550E51FF075\MQL5'
$dir  = Join-Path $Root 'Profiles\Charts\XAU_AI_PRO_FWD_15CH_ALFA'
$tpl  = Join-Path $Root 'Profiles\Templates'

$alvos = @()
if ($Todos) { $alvos = @(Get-ChildItem -Path $dir -Filter '*.chr' | Sort-Object Name | ForEach-Object { $_.Name }) }
elseif ($ChartFile) { $alvos = @($ChartFile) }
else { Write-Output 'ERRO: informe -ChartFile chartNN.chr ou -Todos'; exit 1 }

foreach ($n in $alvos) {
  $src = Join-Path $dir $n
  if (-not (Test-Path -LiteralPath $src)) { Write-Output ("FALTA: {0}" -f $n); continue }
  $txt = [System.IO.File]::ReadAllText($src, [System.Text.Encoding]::Unicode)
  $l = $txt -split "`r`n"

  $sym = ''
  $inExpert = $false
  $emAntes = @()
  $emDepois = @()
  $exAntes = ''
  $nExcl = 0
  for ($i = 0; $i -lt $l.Count; $i++) {
    $ln = $l[$i]
    if ($ln -match '^symbol=') { $sym = ($ln -replace '^symbol=', '').Trim() }
    if ($ln -match '^<expert>') { $inExpert = $true; continue }
    if ($ln -match '^</expert>') { $inExpert = $false; continue }
    if ($ln -match '^expertmode=(\d+)\s*$' -and -not $inExpert) {
      $emAntes += $Matches[1]
      $l[$i] = 'expertmode=1'
      $emDepois += '1'
      continue
    }
    if ($ln -match '^SymbolsExclude=') {
      $exAntes = ($ln -replace '^SymbolsExclude=', '')
      $l[$i] = 'SymbolsExclude=' + $Exclude
      continue
    }
  }
  $saida = [string]::Join("`r`n", $l)
  $destino = Join-Path $tpl ('XAU_AI_PRO_F13_' + $sym + '_20261116.tpl')

  Write-Output ("{0,-14} {1,-7} janela_expertmode {2} -> 1 | SymbolsExclude [{3}] -> [{4}] | destino {5}" -f $n, $sym, ($emAntes -join ','), $exAntes, $Exclude, (Split-Path $destino -Leaf))
  if (-not $Simular) {
    [System.IO.File]::WriteAllText($destino, $saida, (New-Object System.Text.UnicodeEncoding($false, $true)))
  }
}
if ($Simular) { Write-Output 'SIMULACAO: nada gravado' } else { Write-Output 'Templates gravados em Profiles\Templates' }
