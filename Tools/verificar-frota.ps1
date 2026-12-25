# verificar-frota.ps1
# Confere, pela SONDA 0 (permission_state_*.csv publicado pelo proprio EA),
# se a frota do perfil vivo esta' com o bit de negociacao algoritmica LIGADO.
#
# Uso:
#   powershell -NoProfile -ExecutionPolicy Bypass -File Tools\verificar-frota.ps1
#   powershell ... -File Tools\verificar-frota.ps1 -PerfilCharts XAU_AI_PRO_FWD_15CH_ALFA -MaxIdadeMin 10
#
# Exit: 0 = frota toda LIGADA e fresca | 3 = falta ligar bit / sensor velho | 1 = erro
param(
   [string]$Root = '',
   [string]$PerfilCharts = 'XAU_AI_PRO_FWD_15CH_ALFA',
   [int]$MaxIdadeMin = 10
)

if ([string]::IsNullOrWhiteSpace($Root)) {
   $Root = Split-Path -Parent (Split-Path -Parent $PSCommandPath)
}
$dados   = Join-Path $Root 'Files\Data'
$perfil  = Join-Path $Root ('Profiles\Charts\' + $PerfilCharts)
if (-not (Test-Path -LiteralPath $perfil)) { "ERRO: perfil nao encontrado: $perfil"; exit 1 }

# simbolos da frota = os .chr do perfil vivo (fonte unica, D-168)
$simbolos = @()
foreach ($cf in @(Get-ChildItem -LiteralPath $perfil -Filter '*.chr' -ErrorAction SilentlyContinue)) {
   $bytes = [System.IO.File]::ReadAllBytes($cf.FullName)
   if ($bytes.Length -ge 2 -and $bytes[0] -eq 0xFF -and $bytes[1] -eq 0xFE) {
      $txt = [System.Text.Encoding]::Unicode.GetString($bytes)
   } else {
      $txt = [System.Text.Encoding]::UTF8.GetString($bytes)
   }
   $mm = [regex]::Match($txt, '(?m)^symbol=(\S+)')
   if ($mm.Success) { $simbolos += $mm.Groups[1].Value }
}
if ($simbolos.Count -eq 0) { "ERRO: nenhum symbol= nos .chr de $perfil"; exit 1 }

$agora = Get-Date
$ligados = 0
$velhos  = 0
$semSonda = 0
foreach ($s in $simbolos) {
   $f = Join-Path $dados ('permission_state_' + $s + '.csv')
   if (-not (Test-Path -LiteralPath $f)) {
      $semSonda++
      '{0,-10} SEM SONDA' -f $s
      continue
   }
   $linhas = Get-Content -LiteralPath $f
   if ($linhas.Count -lt 2) { $semSonda++; '{0,-10} SONDA VAZIA' -f $s; continue }
   $p     = $linhas[1] -split ';'
   $bit   = $p[4]
   $cod   = $p[9]
   $stage = $p[10]
   $idade = [int]($agora - (Get-Item -LiteralPath $f).LastWriteTime).TotalMinutes
   if ($bit -eq '1') { $ligados++ }
   if ($idade -gt $MaxIdadeMin) { $velhos++ }
   '{0,-10} bit={1} code={2} stage={3,-5} idade={4,3}min' -f $s, $bit, $cod, $stage, $idade
}

''
"frota: {0} simbolos | LIGADOS={1} | sensor velho(>{2}min)={3} | sem sonda={4}" -f $simbolos.Count, $ligados, $MaxIdadeMin, $velhos, $semSonda

if ($ligados -eq $simbolos.Count -and $velhos -eq 0) {
   ''
   'OK: frota toda LIGADA e com sensor fresco. Pode declarar a janela:'
   '  powershell ... -File Tools\declarar-forward.ps1 -Motivo "inicio forward 3 dias"'
   exit 0
}

''
"BLOQUEADO: {0}/{1} com o bit de negociacao." -f $ligados, $simbolos.Count
'Ligar por grafico: clique direito no grafico > Expert Advisors > Propriedades (F7) > aba Comum > "Permitir negociacao algoritmica" > OK.'
exit 3
