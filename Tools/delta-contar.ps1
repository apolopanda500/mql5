# delta-contar.ps1 (DELTA) - contagens por janela e histograma por minuto.
# Le so o journal de experts do dia. Nao altera nada.
param([string]$Ini = '22:52:00', [string]$Fim = '23:59:59')
$ErrorActionPreference = 'Stop'
$log = 'C:\Users\Micro\AppData\Roaming\MetaQuotes\Terminal\D0E8209F77C8CF37AD8BF550E51FF075\MQL5\Logs\20261130.log'
$linhas = Get-Content $log -Encoding Default | Where-Object {
    $p = $_ -split "`t"
    ($p.Count -ge 5) -and ($p[2] -ge $Ini) -and ($p[2] -le $Fim)
}
Write-Output ('janela {0} -> {1} | linhas={2}' -f $Ini, $Fim, $linhas.Count)
Write-Output ''
$termos = [ordered]@{
    'MQL_TRADE_ALLOWED=0' = 'MQL_TRADE_ALLOWED=0'
    'SEM PERMISSAO'       = 'SEM PERMISSAO'
    '[START]'             = '[START]'
    'ERROR]'              = '[ERROR]'
    'ExecFail'            = 'ExecFail'
    'FORCA LOTE MINIMO'   = 'FORCA LOTE MINIMO'
    'LOTE INVALIDO'       = 'LOTE INVALIDO'
    'ENVELOPE_SEM_SOBRA'  = 'ENVELOPE_SEM_SOBRA'
    'EXECUTION BLOCK'     = 'EXECUTION BLOCK'
    'FREIO'               = 'FREIO'
    'DECISION BLOCKED'    = 'DECISION BLOCKED'
    'NAO-HTTP'            = 'NAO-HTTP'
    'GATEWAY RECUPERADO'  = 'GATEWAY RECUPERADO'
    'EXCEPTION'           = 'EXCEPTION'
    'COTACAO VELHA'       = 'COTACAO VELHA'
    'IDENTIDADE ERRADA'   = 'IDENTIDADE ERRADA'
    'REANIMACAO FALHOU'   = 'REANIMACAO FALHOU'
    'STANDBY'             = 'STANDBY'
    'INICIANDO'           = 'INICIANDO'
}
foreach ($k in $termos.Keys) {
    $n = ($linhas | Select-String -Pattern $termos[$k] -SimpleMatch).Count
    Write-Output ('{0,-20} = {1}' -f $k, $n)
}
Write-Output ''
Write-Output '== histograma por minuto: linhas | MQL0 | START | ERROR =='
$min = @{}
foreach ($l in $linhas) {
    $p = $l -split "`t"
    $m = $p[2].Substring(0, 5)
    if (-not $min.ContainsKey($m)) { $min[$m] = @(0, 0, 0, 0) }
    $min[$m][0]++
    if ($l -match 'MQL_TRADE_ALLOWED=0') { $min[$m][1]++ }
    if ($l -match '\[START\]') { $min[$m][2]++ }
    if ($l -match '\[ERROR\]') { $min[$m][3]++ }
}
foreach ($k in ($min.Keys | Sort-Object)) {
    $v = $min[$k]
    Write-Output ('{0} | {1,5} linhas | MQL0={2,3} | START={3,3} | ERROR={4,3}' -f $k, $v[0], $v[1], $v[2], $v[3])
}
Write-Output ''
Write-Output '== ultima linha do journal =='
$ult = Get-Content $log -Encoding Default -Tail 1
Write-Output $ult
