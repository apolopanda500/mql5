<#
=====================================================================
 pulso-forward.ps1 - estado do forward a cada 15 minutos
=====================================================================
 Mede o mesmo que o `forward-gate.ps1` (binario, governanca, frota, funil,
 IA) mas escreve **uma linha compacta** em `_SYNC/pulso.jsonl`. E o
 registo continuo que mostra se o forward esta a andar: quantos graficos
 podem negociar, quantos sinais passam, quantos trades saem.

 E o que responde a "esta a correr?" sem abrir o terminal: um `tail` da
 ultima linha responde.

 Nao escreve nada no canal, nao altera nada, nao toca em ordens.

 USO
   powershell -NoProfile -ExecutionPolicy Bypass -File Tools\pulso-forward.ps1
   powershell -NoProfile -ExecutionPolicy Bypass -File Tools\pulso-forward.ps1 -Verbo
=====================================================================
#>
[CmdletBinding()]
# -FrotaSimulada N: SO para PROVA NEGATIVA do alarme da frota - liga o
# contador a N em vez de o medir. O agendador de 15 minutos NAO passa este
# parametro; sem ele o valor e sempre o medido no disco.
param([switch]$Verbo, [int]$FrotaSimulada = -1)

$ErrorActionPreference = 'Continue'
$Root = Split-Path -Parent $PSScriptRoot
$Root = (Resolve-Path -LiteralPath $Root).Path

$equipe = Join-Path $Root 'Experts\XAU_AI_PRO\EQUIPE'
$fwd    = Join-Path $equipe 'FORWARD'
$ex5    = Join-Path $Root 'Experts\XAU_AI_PRO\XAU_AI_PRO.ex5'
$saida  = Join-Path $equipe '_SYNC\pulso.jsonl'
$decl   = Join-Path $fwd 'DECLARADO.json'

function Get-MD5([string]$Path) {
  $fs = [System.IO.File]::OpenRead($Path)
  try {
    $md5 = [System.Security.Cryptography.MD5]::Create()
    return ([System.BitConverter]::ToString($md5.ComputeHash($fs)) -replace '-', '')
  } finally { $fs.Close() }
}

$agora = Get-Date
$md5 = ''; $bytes = 0
$discoLivreMB = -1
try { $discoLivreMB = [int]((Get-PSDrive C).Free / 1MB) } catch { }
if (Test-Path -LiteralPath $ex5) {
  $i = Get-Item -LiteralPath $ex5
  $md5 = Get-MD5 $ex5
  $bytes = $i.Length
}
$md5Dec = ''; $govDec = ''
if (Test-Path -LiteralPath $decl) {
  try {
    $d = Get-Content -LiteralPath $decl -Raw -Encoding UTF8 | ConvertFrom-Json
    $md5Dec = [string]$d.md5
    $govDec = [string]$d.governanca_sha256
  } catch { }
}

# frota: sonda 0 (o proprio EA escreve) - ausente = binario sem a sonda
$ligados = 0; $desligados = 0; $frotaViva = 0
$dataDir = Join-Path $Root 'Files\Data'
# P1.3598a (medido 25/11/2026 01:20): o corte por frescura e OBRIGATORIO.
# Files\Data tinha 32 permission_state_*.csv e so 5 vivos; os 26 de sessoes
# anteriores ainda tinham mql=1 na ultima linha e faziam este alarme escrever
# "OK: frota completa a negociar" com os 5 graficos vivos todos a mql=0.
# Um alarme que mente e pior do que nenhum alarme.
$limiteFresco = $agora.AddMinutes(-30)
if (Test-Path -LiteralPath $dataDir) {
  foreach ($f in @(Get-ChildItem -LiteralPath $dataDir -Filter 'permission_state_*.csv' -ErrorAction SilentlyContinue)) {
    if ($f.LastWriteTime -lt $limiteFresco) { continue }   # sessao antiga: nao conta para a frota
    $frotaViva++
    try {
      $fs = [System.IO.File]::Open($f.FullName, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, ([System.IO.FileShare]::ReadWrite -bor [System.IO.FileShare]::Delete))
      $sr = New-Object System.IO.StreamReader($fs); $t = $sr.ReadToEnd(); $sr.Close()
      $ls = @($t -split "`r?`n" | Where-Object { $_.Trim() -ne '' })
      if ($ls.Count -ge 2) {
        $c = $ls[$ls.Count - 1] -split ';'
        if ($c.Count -ge 11) { if ($c[4] -eq '1' -and $c[9] -eq '0') { $ligados++ } else { $desligados++ } }
      }
    } catch { }
  }
}

# Gancho de prova: so existe para demonstrar que o alarme dispara. Sem
# -FrotaSimulada o valor usado e o que os ficheiros de permissao dizem.
if ($FrotaSimulada -ge 0) { $ligados = $FrotaSimulada; $desligados = [Math]::Max(0, 15 - $FrotaSimulada) }

# ---------------------------------------------------------------- ALARME DA FROTA (P1.3598)
# PORQUE EXISTE (medido 12/11/2026 19:12): o bit "Permitir negociacao
# algoritmica" NAO sobrevive a um reinicio do terminal e NENHUMA ferramenta o
# repoe - cinco rotas medidas e reprovadas (P1.3595); so a GUI F7 o liga. Sem
# alarme, o forward de 30 dias continua a ser medido com a frota em SO LEITURA
# e o pulso.jsonl mostra frota_on=0 a cada 15 min sem ninguem ver. Este bloco
# NAO liga nada e NAO toca em ordens: so mede e grita, com a acao escrita.
$frotaEsperada = 15
if (Test-Path -LiteralPath $decl) {
  try {
    $d2 = Get-Content -LiteralPath $decl -Raw -Encoding UTF8 | ConvertFrom-Json
    if (($d2.PSObject.Properties.Name -contains 'frota_ligada_no_declarado') -or ($d2.PSObject.Properties.Name -contains 'frota_ligada_no_declaro')) {
      $nEsperado = [int]$(if ($null -ne $d2.frota_ligada_no_declarado) { $d2.frota_ligada_no_declarado } else { $d2.frota_ligada_no_declaro })
      if ($nEsperado -gt 0) { $frotaEsperada = $nEsperado }
    }
  } catch { }
}
$alertaFrota = ($ligados -lt $frotaEsperada)
$sync = Join-Path $equipe '_SYNC'
if (-not (Test-Path -LiteralPath $sync)) { New-Item -ItemType Directory -Path $sync -Force | Out-Null }
$alertaMd  = Join-Path $sync 'ALERTA_FROTA.md'
$alertaLog = Join-Path $sync 'ALERTAS.log'
$anterior = ''
if (Test-Path -LiteralPath $alertaMd) { try { $anterior = [System.IO.File]::ReadAllText($alertaMd) } catch { $anterior = '' } }

$txtAlerta = @()
$txtAlerta += $(if ($alertaFrota) { '# ALARME: FROTA INCOMPLETA - o forward esta a ser medido em SO LEITURA' } else { '# OK: frota completa a negociar' })
$txtAlerta += ''
$txtAlerta += ('Medido: ' + $agora.ToString('yyyy-MM-dd HH:mm:ss') + ' local, por Tools\pulso-forward.ps1')
$txtAlerta += ('Graficos com o bit de negociacao LIGADO: {0} de {1} esperados. DESLIGADOS: {2}.' -f $ligados, $frotaEsperada, $desligados)
$txtAlerta += ('Graficos vivos medidos (sonda com menos de 30 min): {0}. Ficheiros de sessoes antigas ignorados.' -f $frotaViva)
$txtAlerta += ''
if ($alertaFrota) {
  $txtAlerta += 'O que isto significa: os graficos DESLIGADOS nao abrem nem gerem posicoes.'
  $txtAlerta += 'As posicoes abertas ficam protegidas so pelo SL/TP da corretora - break-even,'
  $txtAlerta += 'trailing, fecho parcial e escada ficam mortos enquanto o bit estiver em 0.'
  $txtAlerta += ''
  $txtAlerta += 'Acao do DONO (a unica que repoe o bit, P1.3595): em cada grafico,'
  $txtAlerta += 'F7 > Comum > "Permitir negociacao algoritmica". Nenhuma ferramenta MCP o faz.'
  $txtAlerta += ''
  $txtAlerta += 'Isto NAO deve ser forcado com declarar-forward.ps1 -Forcar (D-168): forcar'
  $txtAlerta += 'faz os 30 dias medirem um universo fechado em silencio.'
} else {
  $txtAlerta += 'Nada a fazer: todos os graficos que o DECLARADO.json declara estao a negociar.'
}
[System.IO.File]::WriteAllText($alertaMd, (($txtAlerta -join "`r`n") + "`r`n"), (New-Object System.Text.UTF8Encoding($false)))
# O log so recebe linha quando o estado MUDA: um alarme por mudanca e sinal,
# o mesmo alarme 96 vezes por dia e ruido que o DONO aprende a ignorar.
$antesIncompleta = $anterior.Contains('FROTA INCOMPLETA')
$linhaAlerta = ''
if ($alertaFrota -and -not $antesIncompleta) {
  $linhaAlerta = ('{0} | ALARME frota_on={1}/{2} desligados={3} vivos={4} -> SO LEITURA. Acao do DONO: F7 > Comum > Permitir negociacao algoritmica em cada grafico.' -f $agora.ToString('yyyy-MM-dd HH:mm:ss'), $ligados, $frotaEsperada, $desligados, $frotaViva)
} elseif ((-not $alertaFrota) -and $antesIncompleta) {
  $linhaAlerta = ('{0} | NORMALIZADO frota_on={1}/{2} - o bit voltou e a frota negocia outra vez.' -f $agora.ToString('yyyy-MM-dd HH:mm:ss'), $ligados, $frotaEsperada)
}
if ($linhaAlerta -ne '') {
  [System.IO.File]::AppendAllText($alertaLog, ($linhaAlerta + "`r`n"), (New-Object System.Text.UTF8Encoding($false)))
  if ($Verbo) { Write-Host $linhaAlerta }
}

# funil: ultima linha [SCANNER] RESUMO do log de hoje
$log = Join-Path (Join-Path $Root 'Logs') ($agora.ToString('yyyyMMdd') + '.log')
$sin = -1; $trd = -1
try {
  $fs = [System.IO.File]::Open($log, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, ([System.IO.FileShare]::ReadWrite -bor [System.IO.FileShare]::Delete))
  $sr = New-Object System.IO.StreamReader($fs, [System.Text.Encoding]::Unicode)
  $txt = $sr.ReadToEnd(); $sr.Close()
  $ult = ''; $ultMaster = ''; $hResumo = ''; $hMaster = ''
  foreach ($l in ($txt -split "`r?`n")) {
    if ($l -match '\[SCANNER\] RESUMO') { $ult = $l }
    if ($l -match '\[RESUMO\] master=') { $ultMaster = $l }
  }
  foreach ($l in ($txt -split "`r?`n")) { if ($l -match '\[SCANNER\] RESUMO') { $ult = $l } }
  if ($ult -match 'sinais=(\d+)') { $sin = [int]$Matches[1] }
  if ($ult -match 'trades=(\d+)') { $trd = [int]$Matches[1] }
  if ($ult -match '(\d\d:\d\d:\d\d)') { $hResumo = $Matches[1] }
  if ($ultMaster) {
    if ($ultMaster -match 'trades=(\d+)') { $trd = [int]$Matches[1] }
    if ($ultMaster -match '(\d\d:\d\d:\d\d)') { $hMaster = $Matches[1] }
  }
} catch { }

$linha = ('{{"t":"{0}","md5_ok":{1},"md5":"{2}","bytes":{3},"gov_ok":{4},"frota_on":{5},"frota_off":{6},"sinais":{7},"trades":{8},"dados_resumo":"{9}","dados_master":"{10}","disco_livre_mb":{11},"alerta_frota":{12},"frota_esperada":{13}}}' -f `
  $agora.ToString('yyyy-MM-dd HH:mm:ss'),
  $(if ($md5Dec -and $md5 -eq $md5Dec) { 'true' } else { 'false' }),
  $md5, $bytes,
  $(if ($govDec -and $govDec -ne '') { 'true' } else { 'false' }),
  $ligados, $desligados, $sin, $trd, $hResumo, $hMaster, $discoLivreMB,
  $(if ($alertaFrota) { 'true' } else { 'false' }), $frotaEsperada)

if (-not (Test-Path -LiteralPath (Split-Path $saida -Parent))) {
  New-Item -ItemType Directory -Path (Split-Path $saida -Parent) -Force | Out-Null
}
[System.IO.File]::AppendAllText($saida, $linha + "`r`n", (New-Object System.Text.UTF8Encoding($false)))
if ($Verbo) { Write-Host $linha }
exit 0
