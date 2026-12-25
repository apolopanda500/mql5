# delta-auditar-staging.ps1 (DELTA) - auditoria independente do staging P1a/P1b/P2.
# So leitura. Nao compila, nao copia, nao toca na fonte viva.
$ErrorActionPreference = 'Stop'
$mql5  = 'C:\Users\Micro\AppData\Roaming\MetaQuotes\Terminal\D0E8209F77C8CF37AD8BF550E51FF075\MQL5'
$vivo  = Join-Path $mql5 'Experts\XAU_AI_PRO'
$stage = Join-Path $mql5 'Experts\_STAGE_P1_2350'
$stEa  = Join-Path $stage 'XAU_AI_PRO'
$orig  = Join-Path $stage '_orig'

function Hash12([string]$p) {
    if (-not (Test-Path $p)) { return 'AUSENTE' }
    $h = (Get-FileHash $p -Algorithm SHA256).Hash
    return $h.Substring(0, 12)
}
function Tam([string]$p) { if (Test-Path $p) { (Get-Item $p).Length } else { -1 } }
function Mtime([string]$p) { if (Test-Path $p) { (Get-Item $p).LastWriteTime.ToString('dd/MM HH:mm:ss') } else { '-' } }

$alvos = 'XAU_AI_PRO.mq5', 'Core\TradePipeline.mqh', 'Monitoring\ForwardTestRunner.mqh'

Write-Output '== FONTE VIVA =='
foreach ($a in $alvos) {
    Write-Output ('{0,-34} | SHA {1} | {2,8} B | {3}' -f $a, (Hash12 (Join-Path $vivo $a)), (Tam (Join-Path $vivo $a)), (Mtime (Join-Path $vivo $a)))
}
Write-Output ''
Write-Output '== _orig (deve ser identico a viva) =='
foreach ($a in $alvos) {
    $hv = Hash12 (Join-Path $vivo $a); $ho = Hash12 (Join-Path $orig $a)
    $r = if ($hv -eq $ho) { 'IGUAL' } else { 'DIFERENTE' }
    Write-Output ('{0,-34} | SHA {1} | vs viva: {2} {3}' -f $a, $ho, $hv, $r)
}
Write-Output ''
Write-Output '== BINARIOS =='
$vivoEx5 = Join-Path $vivo 'XAU_AI_PRO.ex5'
if (Test-Path $vivoEx5) {
    Write-Output ('VIVO  : {0} | {1} B | {2}' -f (Get-FileHash $vivoEx5 -Algorithm MD5).Hash, (Get-Item $vivoEx5).Length, (Get-Item $vivoEx5).LastWriteTime.ToString('dd/MM HH:mm:ss'))
} else { Write-Output 'VIVO  : AUSENTE (a pasta sempre compilou para .ex5?)' }
$stEx5 = Get-ChildItem -Path $stage -Filter '*.ex5' -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
if ($stEx5) {
    Write-Output ('STAGE : {0} | {1} B | {2}' -f (Get-FileHash $stEx5.FullName -Algorithm MD5).Hash, $stEx5.Length, $stEx5.LastWriteTime.ToString('dd/MM HH:mm:ss'))
} else { Write-Output 'STAGE : nenhum .ex5 encontrado' }
Write-Output ''
Write-Output '== STAGING =='
$cod = Get-ChildItem -Path $stEa -Recurse -File -Include *.mq5, *.mqh -ErrorAction SilentlyContinue
Write-Output ('ficheiros de codigo no staging = {0}' -f $cod.Count)
$diff = Join-Path $stage 'P1_PATCH.diff'
Write-Output ('P1_PATCH.diff = {0} B' -f (Tam $diff))
$log = Get-ChildItem -Path $stage -Filter 'compile_stage.log' -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
if ($log) {
    Write-Output ('compile_stage.log = {0} B | {1}' -f $log.Length, $log.LastWriteTime.ToString('dd/MM HH:mm:ss'))
    Get-Content $log.FullName -Tail 12 | ForEach-Object { '  | ' + $_ }
} else { Write-Output 'compile_stage.log : AUSENTE' }
Write-Output ''
Write-Output '== HANDOFF.md =='
$h = Join-Path $mql5 'Tools\HANDOFF.md'
Write-Output ('{0} B | {1}' -f (Tam $h), (Mtime $h))
Write-Output ''
Write-Output '== P1_PATCH.diff (integral) =='
if (Test-Path $diff) {
    $i = 0
    Get-Content $diff | ForEach-Object { $i++; '{0,4}| {1}' -f $i, $_ }
}
