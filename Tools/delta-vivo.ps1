# delta-vivo.ps1 (DELTA) - prova de vida por simbolo (journal + forward CSV).
# So leitura.
param([string]$Ini = '23:01:00')
$ErrorActionPreference = 'Stop'
$raiz = 'C:\Users\Micro\AppData\Roaming\MetaQuotes\Terminal\D0E8209F77C8CF37AD8BF550E51FF075'
$log  = Join-Path $raiz 'MQL5\Logs\20261130.log'
$csv  = Join-Path $raiz 'MQL5\Files\Data\forward_test_events.csv'

$linhas = Get-Content $log -Encoding Default | Where-Object {
    $p = $_ -split "`t"
    ($p.Count -ge 5) -and ($p[2] -ge $Ini)
}
$simbolos = 'EURUSD', 'XAUUSD', 'GBPUSD', 'NZDUSD', 'USDCAD', 'USDCHF', 'AUDUSD', 'USDJPY', 'USDSGD', 'USDCNH', 'USDCZK', 'USDBRL', 'USDSEK'
Write-Output ('janela desde ' + $Ini + ' | linhas=' + $linhas.Count)
Write-Output ''
Write-Output 'SYMBOL   | linhas | ultima linha do journal | estado'
foreach ($s in $simbolos) {
    $meu = $linhas | Where-Object { $_ -match ('\tXAU_AI_PRO \(' + $s + ',') }
    $n = $meu.Count
    $h = '-'
    $ult = '-'
    if ($n -gt 0) {
        $p = ($meu | Select-Object -Last 1) -split "`t"
        $h = $p[2]
        $ult = $p[4]
        if ($ult.Length -gt 60) { $ult = $ult.Substring(0, 60) + '...' }
    }
    Write-Output ('{0,-8} | {1,6} | {2,-23} | {3}' -f $s, $n, $h, $ult)
}

Write-Output ''
Write-Output '== [STATUS] (health) =='
$st = $linhas | Select-String -Pattern '[STATUS]' -SimpleMatch
Write-Output ('linhas STATUS na janela = ' + $st.Count)
if ($st.Count -gt 0) {
    ($st | Select-Object -Last 1).Line.Substring(0, [Math]::Min(300, ($st | Select-Object -Last 1).Line.Length)) | ForEach-Object { Write-Output $_ }
}

Write-Output ''
Write-Output '== IDENTIDADE ERRADA / ATR =='
$id = $linhas | Select-String -Pattern 'IDENTIDADE' -SimpleMatch
foreach ($x in $id) { Write-Output $x.Line }

Write-Output ''
Write-Output '== GATEWAY: ultimos NAO-HTTP e RECUPERADO =='
foreach ($k in @('NAO-HTTP', 'GATEWAY RECUPERADO', 'GATEWAY OK')) {
    $l = $linhas | Select-String -Pattern $k -SimpleMatch | Select-Object -Last 1
    if ($l) {
        $s = $l.Line
        if ($s.Length -gt 210) { $s = $s.Substring(0, 210) + '...' }
        Write-Output ('[{0}] {1}' -f $k, $s)
    } else { Write-Output ('[{0}] (nenhum)' -f $k) }
}

Write-Output ''
Write-Output '== FORWARD CSV por simbolo (heartbeat mais recente) =='
$f = Get-Item $csv
$idade = [int]((Get-Date) - $f.LastWriteTime).TotalSeconds
Write-Output ('mtime={0} | idade={1}s | bytes={2}' -f $f.LastWriteTime.ToString('HH:mm:ss'), $idade, $f.Length)
$c = Get-Content $csv
foreach ($s in $simbolos) {
    $l = $c | Where-Object { $_ -match (',' + $s + ',PERIOD_M5,') } | Select-Object -Last 1
    if ($l) {
        $campos = $l -split ','
        Write-Output ('{0,-8} | {1} | {2}' -f $s, $campos[0], $campos[1])
    } else { Write-Output ('{0,-8} | SEM LINHA M5' -f $s) }
}
