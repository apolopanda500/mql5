# delta-perm.ps1 (DELTA) - bit de negociacao por simbolo, ultima linha de cada tipo.
# Le so o journal do dia. Nao altera nada.
param([string]$Ini = '00:00:00', [string]$Log = '')
$ErrorActionPreference = 'Stop'
# v2 (DELTA 03/12): o log estava FIXO em 20261130.log e a janela em 22:30. Uma medicao
# "de hoje" caia no dia 30/11 e devolvia numeros plausiveis do dia errado - o pior tipo
# de erro: nao falha, mente. Agora o log e o do dia corrente e a janela comeca a meia-noite.
if ([string]::IsNullOrWhiteSpace($Log)) {
    $Log = Join-Path 'C:\Users\Micro\AppData\Roaming\MetaQuotes\Terminal\D0E8209F77C8CF37AD8BF550E51FF075\MQL5\Logs' ((Get-Date).ToString('yyyyMMdd') + '.log')
}
if (-not (Test-Path $Log)) { Write-Output ('ERRO: log inexistente: ' + $Log); exit 1 }
$log = $Log
Write-Output ('log = ' + $log)
$linhas = Get-Content $log -Encoding Default | Where-Object {
    $p = $_ -split "`t"
    ($p.Count -ge 5) -and ($p[2] -ge $Ini)
}
$simbolos = 'EURUSD', 'XAUUSD', 'GBPUSD', 'NZDUSD', 'USDCAD', 'USDCHF', 'AUDUSD', 'USDJPY', 'USDSGD', 'USDCNH', 'USDCZK', 'USDBRL', 'USDSEK'
Write-Output ('janela desde ' + $Ini + ' | linhas=' + $linhas.Count)
Write-Output ''
Write-Output 'SYMBOL     | ultimo [PERM] veredicto | hora     | ultimo [STATUS] MQL_TRADE_ALLOWED | hora     | TF do programa'
foreach ($s in $simbolos) {
    $perm = $linhas | Where-Object { $_ -match ('\tXAU_AI_PRO \(' + $s + ',') -and $_ -match '\[PERM\]' } | Select-Object -Last 1
    $stat = $linhas | Where-Object { $_ -match ('\tXAU_AI_PRO \(' + $s + ',') -and $_ -match '\[STATUS\]' } | Select-Object -Last 1
    $vP = '-'; $hP = '-'; $vS = '-'; $hS = '-'; $tf = '-'
    if ($perm) {
        $p = $perm -split "`t"
        $hP = $p[2]
        $tf = [regex]::Match($p[3], '\(([^,]+),').Groups[1].Value
        if ($perm -match 'veredicto=(\d+)') { $vP = [regex]::Match($perm, 'veredicto=(\d+)').Groups[1].Value }
        if ($perm -match 'MQL_TRADE_ALLOWED=(\d)') { $vP = $vP + '/MQL=' + [regex]::Match($perm, 'MQL_TRADE_ALLOWED=(\d)').Groups[1].Value }
    }
    if ($stat) {
        $p = $stat -split "`t"
        $hS = $p[2]
        if ($stat -match 'MQL_TRADE_ALLOWED=(\d)') { $vS = [regex]::Match($stat, 'MQL_TRADE_ALLOWED=(\d)').Groups[1].Value }
        else { $vS = '?' }
    }
    Write-Output ('{0,-10} | {1,-22} | {2,-8} | {3,-32} | {4,-8} | {5}' -f $s, $vP, $hP, $vS, $hS, $tf)
}

Write-Output ''
Write-Output '== REINICIOS ([START]) e verificacoes por simbolo =='
$linhas | Where-Object { $_ -match '\[START\]' } | ForEach-Object {
    $p = $_ -split "`t"
    Write-Output ('{0} | {1}' -f $p[2], $p[3])
}
Write-Output ''
Write-Output '== [PIPELINE] bastao =='
$linhas | Where-Object { $_ -match 'PIPELINE' } | Select-Object -Last 8 | ForEach-Object {
    $s = $_
    if ($s.Length -gt 260) { $s = $s.Substring(0, 260) + '...' }
    Write-Output $s
}
