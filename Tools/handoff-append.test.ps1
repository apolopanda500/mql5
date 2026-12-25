<#
   handoff-append.test.ps1 - banco de ensaios (regressao) do handoff-append.ps1.
   Corre 5 casos sobre um ficheiro descartavel em Files\Temp, imprime uma linha por caso
   e limpa o que criou. Nao toca no HANDOFF real.
   Uso: powershell -NoProfile -ExecutionPolicy Bypass -File Tools\handoff-append.test.ps1
   Criterio de aceitacao: T1=0 T2=0 T3=6 T4=7 T5=0 com LOCK=fail_open.
   Nota: o caso nao-ASCII e injectado por -TextFile (bytes UTF-8), nao por -Text, para
   nao depender da codificacao da linha de argumentos do Windows.
#>
$ErrorActionPreference = 'Continue'
$script = 'C:\Users\Micro\AppData\Roaming\MetaQuotes\Terminal\D0E8209F77C8CF37AD8BF550E51FF075\MQL5\Tools\handoff-append.ps1'
$dir    = 'C:\Users\Micro\AppData\Roaming\MetaQuotes\Terminal\D0E8209F77C8CF37AD8BF550E51FF075\MQL5\Files\Temp'
$t      = Join-Path $dir 'append_test.md'
$enc    = New-Object System.Text.UTF8Encoding($false, $true)
$nl     = [System.Environment]::NewLine

[System.IO.File]::WriteAllText($t, ('# TESTE' + $nl + 'linha semente' + $nl), $enc)

function Invoke-Script([string[]]$ArgList) {
   $pref = $ErrorActionPreference
   $ErrorActionPreference = 'Continue'
   $out = & powershell -NoProfile -ExecutionPolicy Bypass -File $script @ArgList 2>&1
   $code = $LASTEXITCODE
   $ErrorActionPreference = $pref
   $txt = ($out | ForEach-Object { [string]$_ }) -join ' '
   return [pscustomobject]@{ Classe = $txt.Trim(); Codigo = $code }
}

$r1 = Invoke-Script @('-Path', $t, '-Text', ('## T1 bloco um' + $nl + 'MARCADOR_T1'), '-Marcador', 'MARCADOR_T1')
Write-Output ('T1 append_normal :: exit=' + $r1.Codigo + ' :: ' + $r1.Classe)

$r2 = Invoke-Script @('-Path', $t, '-Text', ('## T2 bloco dois' + $nl + 'MARCADOR_T2'), '-Marcador', 'MARCADOR_T2')
Write-Output ('T2 segundo_append :: exit=' + $r2.Codigo + ' :: ' + $r2.Classe)

# T3: ficheiro com byte UTF-8 de 'c-cedilha' -> o guard tem de recusar (exit 6)
$f3 = Join-Path $dir 'append_test_naoascii.txt'
$bytes = [System.Text.Encoding]::ASCII.GetBytes('## T3 acento') + [byte[]]@(0xC3, 0xA7)
[System.IO.File]::WriteAllBytes($f3, $bytes)
$r3 = Invoke-Script @('-Path', $t, '-TextFile', $f3, '-Marcador', 'MARCADOR_T3')
Write-Output ('T3 nao_ascii :: exit=' + $r3.Codigo + ' :: ' + $r3.Classe)
Remove-Item -LiteralPath $f3 -Force -ErrorAction SilentlyContinue

$r4 = Invoke-Script @('-Path', $t, '-Text', ('## T4 duplicado' + $nl + 'MARCADOR_T1'), '-Marcador', 'MARCADOR_T1')
Write-Output ('T4 marcador_duplicado :: exit=' + $r4.Codigo + ' :: ' + $r4.Classe)

# T8: marcador repetido NO TEXTO de entrada -> guarda 2b tem de recusar (exit 8, nada escrito)
$r8 = Invoke-Script @('-Path', $t, '-Text', ('## T8 marcador repetido' + $nl + 'MARCADOR_T8' + $nl + 'fim: MARCADOR_T8'), '-Marcador', 'MARCADOR_T8')
Write-Output ('T8 marcador_no_texto :: exit=' + $r8.Codigo + ' :: ' + $r8.Classe)

$lockPath = $t + '.lock'
$held = [System.IO.File]::Open($lockPath, [System.IO.FileMode]::OpenOrCreate, [System.IO.FileAccess]::ReadWrite, [System.IO.FileShare]::None)
$r5 = Invoke-Script @('-Path', $t, '-Text', ('## T5 lock ocupado' + $nl + 'MARCADOR_T5'), '-Marcador', 'MARCADOR_T5', '-LockTimeoutSec', '2')
$held.Close(); $held.Dispose()
Write-Output ('T5 lock_ocupado :: exit=' + $r5.Codigo + ' :: ' + $r5.Classe)

$todo = [System.IO.File]::ReadAllText($t, $enc)
$bh   = [System.IO.File]::ReadAllBytes($t)
$bomD = 0
if (($bh.Length -ge 3) -and ($bh[0] -eq 0xEF) -and ($bh[1] -eq 0xBB) -and ($bh[2] -eq 0xBF)) { $bomD = 1 }
Write-Output ('FINAL bytes=' + $bh.Length + ' bom=' + $bomD + ' T1=' + ([regex]::Matches($todo,'MARCADOR_T1')).Count + ' T2=' + ([regex]::Matches($todo,'MARCADOR_T2')).Count + ' T5=' + ([regex]::Matches($todo,'MARCADOR_T5')).Count)
Write-Output ('SEED_INTACTO=' + ($todo.StartsWith('# TESTE' + $nl + 'linha semente' + $nl)))
Write-Output ('ORDEM_OK=' + ($todo.IndexOf('MARCADOR_T1') -lt $todo.IndexOf('MARCADOR_T2') -and $todo.IndexOf('MARCADOR_T2') -lt $todo.IndexOf('MARCADOR_T5')))
$veredicto = ($r1.Codigo -eq 0) -and ($r2.Codigo -eq 0) -and ($r3.Codigo -eq 6) -and ($r4.Codigo -eq 7) -and ($r5.Codigo -eq 0) -and ($r5.Classe -match 'LOCK=fail_open') -and ($r8.Codigo -eq 8) -and (([regex]::Matches($todo,'MARCADOR_T8')).Count -eq 0) -and (([regex]::Matches($todo,'MARCADOR_T1')).Count -eq 1) -and ($bomD -eq 0) -and ($todo.StartsWith('# TESTE' + $nl + 'linha semente' + $nl))
Write-Output ('VEREDITO=' + $veredicto)

Remove-Item -LiteralPath $t -Force -ErrorAction SilentlyContinue
Remove-Item -LiteralPath $lockPath -Force -ErrorAction SilentlyContinue
Write-Output 'LIMPO=1'
