$p = 'C:\Users\Micro\AppData\Roaming\MetaQuotes\Terminal\D0E8209F77C8CF37AD8BF550E51FF075\MQL5\Tools\HANDOFF.md'
$b = [System.IO.File]::ReadAllBytes($p)
$i = 0
$total = 0
while ($i -lt $b.Length) {
   if ($b[$i] -gt 127) {
      $j = $i
      while ($j -lt $b.Length -and $b[$j] -gt 127) { $j++ }
      $hex = ($b[$i..($j-1)] | ForEach-Object { $_.ToString('X2') }) -join ' '
      $ini = [Math]::Max(0, $i - 42)
      $fim = [Math]::Min($b.Length - 1, $j + 42)
      $ctx = ''
      for ($k = $ini; $k -le $fim; $k++) {
         if ($b[$k] -ge 32 -and $b[$k] -le 126) { $ctx += [char]$b[$k] } else { $ctx += '.' }
      }
      $linha = 1
      for ($k = 0; $k -lt $i; $k++) { if ($b[$k] -eq 10) { $linha++ } }
      Write-Output ('L' + $linha + ' OFF=' + $i + ' LEN=' + ($j - $i) + ' HEX=' + $hex + ' CTX=' + $ctx)
      $total += ($j - $i)
      $i = $j
   }
   else { $i++ }
}
Write-Output ('TOTAL_BYTES_NAO_ASCII=' + $total)
