# delta-medir.ps1 (DELTA) - medicao cega do estado do pipeline XAU_AI_PRO.
# Nao escreve nada fora de sitio: so le .chr/.tpl/.set/.log/csv e conta.
# Uso: powershell -NoProfile -ExecutionPolicy Bypass -File Tools\delta-medir.ps1 [-Ini HH:MM:SS]
param([string]$Ini = '21:18:00')
$ErrorActionPreference = 'Stop'
$raiz   = 'C:\Users\Micro\AppData\Roaming\MetaQuotes\Terminal\D0E8209F77C8CF37AD8BF550E51FF075'
$perfil = Join-Path $raiz 'MQL5\Profiles\Charts\XAI_DELTA_7USD'
$tplDir = Join-Path $raiz 'MQL5\Profiles\Templates'
$preset = Join-Path $raiz 'MQL5\Presets\XAU_AI_PRO_FORWARD_DELTA_7USD.set'
$log    = Join-Path $raiz 'MQL5\Logs\20261130.log'
$csv    = Join-Path $raiz 'MQL5\Files\Data\forward_test_events.csv'

Write-Output '== BACKUPS DE RISCO =='
foreach ($b in @('tpl_risk_20261130', 'chr_risk_20261130', 'tpl_reinit_20261130')) {
    $p = Join-Path $raiz ('MQL5\Files\Backup\' + $b)
    if (Test-Path $p) {
        $n  = (Get-ChildItem $p -File).Count
        $mt = (Get-Item $p).LastWriteTime.ToString('dd/MM HH:mm:ss')
        Write-Output ('{0,-20} | EXISTE | ficheiros={1} | {2}' -f $b, $n, $mt)
    } else { Write-Output ('{0,-20} | NAO EXISTE' -f $b) }
}

function Campos([string]$t) {
    $em = ''
    $m = [regex]::Match($t, '(?s)<expert>.*?(?=\r?\n<inputs>)')
    if ($m.Success) { $em = [regex]::Match($m.Value, 'expertmode=(\d+)').Groups[1].Value }
    return [pscustomobject]@{
        em  = $em
        rp  = [regex]::Match($t, 'RiskPerTradeUsd=([0-9.]+)').Groups[1].Value
        mrp = [regex]::Match($t, 'MaxRiskPerTradeUsd=([0-9.]+)').Groups[1].Value
        pct = [regex]::Match($t, 'MaxDailyLossPercent=([0-9.]+)').Groups[1].Value
        usd = [regex]::Match($t, 'MaxDailyLossUsd=([0-9.]+)').Groups[1].Value
        exc = [regex]::Match($t, 'SymbolsExclude=([^\r\n]*)').Groups[1].Value
    }
}

Write-Output ''
Write-Output '== CHR (perfil ativo XAI_DELTA_7USD) =='
$semBit = 0
Get-ChildItem $perfil -Filter *.chr | Sort-Object Name | ForEach-Object {
    $t = [System.IO.File]::ReadAllText($_.FullName, [System.Text.Encoding]::Unicode)
    $c = Campos $t
    if ($c.em -ne '5') { $semBit++ }
    Write-Output ('{0,-11} | em={1} | risco={2}/{3} | dia {4}% / {5} USD | excl={6} | {7}' -f `
            $_.Name, $c.em, $c.rp, $c.mrp, $c.pct, $c.usd, $c.exc, $_.LastWriteTime.ToString('HH:mm:ss'))
}
Write-Output ('CHR com expertmode!=5 : {0}' -f $semBit)

Write-Output ''
Write-Output '== TPL (xai_delta_*.tpl) =='
Get-ChildItem $tplDir -Filter 'xai_delta_*.tpl' | Sort-Object Name | ForEach-Object {
    $t = [System.IO.File]::ReadAllText($_.FullName, [System.Text.Encoding]::Unicode)
    $c = Campos $t
    Write-Output ('{0,-22} | em={1} | dia {2}% / {3} USD | excl={4} | {5}' -f `
            $_.Name, $c.em, $c.pct, $c.usd, $c.exc, $_.LastWriteTime.ToString('HH:mm:ss'))
}

Write-Output ''
if (Test-Path $preset) {
    $p = [System.IO.File]::ReadAllText($preset, [System.Text.Encoding]::ASCII)
    Write-Output ('== PRESET == dia {0}% / {1} USD | risco={2} | {3}' -f `
        [regex]::Match($p, 'MaxDailyLossPercent=([0-9.]+)').Groups[1].Value, `
        [regex]::Match($p, 'MaxDailyLossUsd=([0-9.]+)').Groups[1].Value, `
        [regex]::Match($p, 'RiskPerTradeUsd=([0-9.]+)').Groups[1].Value, `
        (Get-Item $preset).LastWriteTime.ToString('HH:mm:ss'))
}

Write-Output ''
Write-Output ('== JOURNAL ' + $Ini + ' -> agora ==')
$linhas = Get-Content $log -Encoding Default | Where-Object {
    $p = $_ -split "`t"
    ($p.Count -ge 4) -and ($p[2] -ge $Ini)
}
Write-Output ('linhas na janela: ' + $linhas.Count)
$termos = [ordered]@{
    'FORCA LOTE MINIMO' = 'FORCA LOTE MINIMO'
    'LOTE MINIMO (ok)'  = 'EXECUTION: LOTE MINIMO'
    'LOTE INVALIDO'     = 'LOTE INVALIDO'
    'ENVELOPE_SEM_SOBRA' = 'ENVELOPE_SEM_SOBRA'
    'EXECUTION BLOCK'   = 'EXECUTION BLOCK'
    'MQL_TRADE_ALLOWED=0' = 'MQL_TRADE_ALLOWED=0'
    'SEM PERMISSAO'     = 'SEM PERMISSAO'
    'TRADE BLOCK'       = 'TRADE BLOCK'
    'ExecFail'          = 'ExecFail'
    'EXCEPTION'         = 'EXCEPTION'
    'NAO-HTTP'          = 'NAO-HTTP'
    'GATEWAY RECUPERADO' = 'GATEWAY RECUPERADO'
    'DECISION BLOCKED'  = 'DECISION BLOCKED'
    '[START]'           = '[START]'
    'ERROR]'            = '[ERROR]'
    'COTACAO VELHA'     = 'COTACAO VELHA'
    'REANIMACAO FALHOU' = 'REANIMACAO FALHOU'
    'FREIO'             = 'FREIO'
}
foreach ($k in $termos.Keys) {
    $n = ($linhas | Select-String -Pattern $termos[$k] -SimpleMatch).Count
    Write-Output ('{0,-20} = {1}' -f $k, $n)
}

Write-Output ''
Write-Output '== ULTIMA OCORRENCIA DE CADA TERMO =='
foreach ($k in @('MQL_TRADE_ALLOWED=0', 'PERM', '[STATUS]', 'RISCO EM VIGOR', 'FREIO', 'LOTE MINIMO', 'ExecFail', 'GATEWAY RECUPERADO')) {
    $l = $linhas | Select-String -Pattern $k -SimpleMatch | Select-Object -Last 1
    if ($l) {
        $s = $l.Line
        if ($s.Length -gt 320) { $s = $s.Substring(0, 320) + '...' }
        Write-Output ('[{0}] {1}' -f $k, $s)
    } else { Write-Output ('[{0}] (nenhuma)' -f $k) }
}

Write-Output ''
Write-Output '== FORWARD CSV =='
if (Test-Path $csv) {
    $todas = Get-Content $csv
    Write-Output ('linhas={0} | mtime={1}' -f $todas.Count, (Get-Item $csv).LastWriteTime.ToString('dd/MM HH:mm:ss'))
    Write-Output ('cabecalho: ' + $todas[0])
    $todas | Select-Object -Last 2 | ForEach-Object { Write-Output $_ }
}
