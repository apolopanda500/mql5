<#
=====================================================================
 retomar-forward.ps1 - fecha a cadeia de deploy quando o bit voltar
=====================================================================
 PORQUE EXISTE (medido 12/11/2026, 17:41-17:48)
   O deploy de v1.2.210 foi feito por template (o profile_apply devolve
   ok=false neste terminal). Ao reatar, o template DERRUBOU o bit de
   negociacao POR GRAFICO: as 15 instancias passaram a publicar
   mql=0 nos seus permission_state_<SIMBOLO>.csv e o proprio EA escreve
   no jornal:
     [PERM] USDCZK | MQL_TRADE_ALLOWED=0 TERMINAL_TRADE_ALLOWED=1
            ACCOUNT_TRADE_ALLOWED=1 ACCOUNT_TRADE_EXPERT=1
            PROGRAMA sem permissao: MQL_TRADE_ALLOWED=0 (bit POR GRAFICO)
            Religar em F7 > Comum > 'Permitir negociacao algoritmica'
   Sem esse bit nada entra e o declarar-forward.ps1 recusa abrir a
   janela de 30 dias (exit 3, regra D-168: mediria um universo fechado).
   O bit NAO e gravavel por nenhuma ferramenta MCP: foram medidos dois
   caminhos de reattach e os dois deixam mql=0 --
     chart_apply_template (template com expertmode=1) -> mql=0
     chart_add_expert                                -> mql=0
   e o .chr em disco tem expertmode=1 mesmo com o bit a 0, portanto o
   campo do ficheiro nao e a permissao. So a GUI o repoe (P1.62).

 O QUE ESTE SCRIPT FAZ
   Fica a espera, em intervalos, de os 15 graficos do perfil publicarem
   mql=1 nos seus permission_state_<SIMBOLO>.csv (escritos pelo PROPRIO
   EA, um por grafico). Mal os 15 estao LIGADOS e frescos, corre:
     1) Tools\declarar-forward.ps1 -Agente <nome>
     2) Tools\forward-gate.ps1
   e termina com 0. Nao negocia nada, nao altera graficos, nao toca no
   EA, nao mexe no perfil.

 GUARDAS
   - O MD5 e o tamanho do .ex5 sao capturados no arranque e reconferidos
     ANTES de declarar: se o binario mudar entretanto, aborta com 5 em
     vez de declarar um alvo que nao era o combinado.
   - Exige ficheiros de estado frescos (idade <= MaxIdadeSeg).
   - Timeout: se o bit nao voltar, sai com 1 e nao escreve nada.
   - -Simular: mede e relata, nao declara.

 CODIGOS DE SAIDA
   0 cadeia fechada (declarado + gate corrido)
   1 timeout sem bit
   2 declarar-forward.ps1 falhou
   3 forward-gate.ps1 falhou
   4 perfil sem graficos legiveis
   5 binario mudou durante a espera
=====================================================================
#>
param(
  [string]$Root = '',
  [string]$Perfil = 'XAU_AI_PRO_FWD_15CH_ALFA',
  [string]$Agente = 'ALFA',
  [string]$Ex5 = 'Experts\XAU_AI_PRO\XAU_AI_PRO.ex5',
  [int]$TimeoutMin = 360,
  [int]$IntervaloSeg = 20,
  [int]$MaxIdadeSeg = 300,
  [switch]$Simular
)

$ErrorActionPreference = 'Stop'

if ($Root -eq '') { $Root = Split-Path -Parent $PSScriptRoot }
$Root = (Resolve-Path -LiteralPath $Root).Path

$DataDir  = Join-Path $Root 'Files\Data'
$ChartsDir = Join-Path $Root ('Profiles\Charts\' + $Perfil)
$ToolsDir = Join-Path $Root 'Tools'
$LogPath  = Join-Path $DataDir 'retomar_forward.log'
$BinPath  = Join-Path $Root $Ex5

# ---------------------------------------------------------------------
# log
# ---------------------------------------------------------------------
function Logar([string]$Texto) {
  $linha = ((Get-Date).ToString('yyyy-MM-dd HH:mm:ss') + ' | ' + $Texto)
  Write-Host $linha
  try { Add-Content -LiteralPath $LogPath -Value $linha -Encoding UTF8 } catch { }
}

Logar '==== retomar-forward.ps1 ARRANCOU ===='
Logar ("Root=" + $Root + " | Perfil=" + $Perfil + " | Agente=" + $Agente + " | TimeoutMin=" + $TimeoutMin + " | Simular=" + [bool]$Simular)

# ---------------------------------------------------------------------
# 1) binario de referencia (alvo que aceitamos declarar)
# ---------------------------------------------------------------------
if (-not (Test-Path -LiteralPath $BinPath)) { Logar ("ERRO: ex5 nao existe: " + $BinPath); exit 5 }
$binRef  = Get-Item -LiteralPath $BinPath
$md5Ref  = (Get-FileHash -LiteralPath $BinPath -Algorithm MD5).Hash
$lenRef  = $binRef.Length
Logar ("binario de referencia: " + $md5Ref + " | " + $lenRef + " B | mtime=" + $binRef.LastWriteTime)

# ---------------------------------------------------------------------
# 2) simbolos da frota, lidos dos .chr do perfil (nao de lista a mao)
# ---------------------------------------------------------------------
if (-not (Test-Path -LiteralPath $ChartsDir)) { Logar ("ERRO: pasta de graficos nao existe: " + $ChartsDir); exit 4 }

$enc = New-Object System.Text.UnicodeEncoding($false, $true)
$simbolos = New-Object System.Collections.Generic.List[string]
$chrFiles = Get-ChildItem -LiteralPath $ChartsDir -Filter 'chart*.chr' -File | Sort-Object Name
foreach ($f in $chrFiles) {
  try {
    $bytes = [System.IO.File]::ReadAllBytes($f.FullName)
    $txt = $enc.GetString($bytes)
    if ($txt.Length -gt 0 -and $txt[0] -eq [char]0xFEFF) { $txt = $txt.Substring(1) }
    foreach ($l in ($txt -split "`r`n")) {
      if ($l.StartsWith('symbol=')) {
        $s = $l.Substring(7).Trim()
        if ($s -ne '' -and -not $simbolos.Contains($s)) { $simbolos.Add($s) }
        break
      }
    }
  } catch { Logar ("aviso: nao consegui ler " + $f.Name) }
}
if ($simbolos.Count -eq 0) { Logar 'ERRO: nenhum simbolo lido do perfil'; exit 4 }
Logar ("frota esperada (" + $simbolos.Count + "): " + ($simbolos -join ','))

# ---------------------------------------------------------------------
# 3) sonda: le os permission_state e devolve os que estao LIGADOS e frescos
# ---------------------------------------------------------------------
function MedirFrota {
  $ligados = New-Object System.Collections.Generic.List[string]
  $detalhe = @{}
  foreach ($s in $simbolos) {
    $p = Join-Path $DataDir ('permission_state_' + $s + '.csv')
    $estado = 'ausente'
    if (Test-Path -LiteralPath $p) {
      try {
        $fi = Get-Item -LiteralPath $p
        $idade = [int]((Get-Date) - $fi.LastWriteTime).TotalSeconds
        $linhas = Get-Content -LiteralPath $p
        $ultima = $linhas | Select-Object -Last 1
        if ($ultima) {
          $c = $ultima -split ';'
          # server_time;local_time;symbol;login;mql;terminal;account;expert;connected;code;stage
          if ($c.Count -ge 11) {
            $mql = $c[4]; $term = $c[5]; $cod = $c[9]
            $estado = ('mql=' + $mql + ' code=' + $cod + ' idade=' + $idade + 's')
            if ($mql -eq '1' -and $term -eq '1' -and $idade -le $MaxIdadeSeg) { $ligados.Add($s); $estado = 'LIGADO ' + $estado }
          }
        }
      } catch { $estado = 'erro de leitura' }
    }
    $detalhe[$s] = $estado
  }
  return @{ Ligados = $ligados; Detalhe = $detalhe }
}

$limite = (Get-Date).AddMinutes($TimeoutMin)
$volta = 0
while ($true) {
  $volta++
  $m = MedirFrota
  $n = $m.Ligados.Count
  $total = $simbolos.Count
  $faltam = @()
  foreach ($s in $simbolos) { if (-not $m.Ligados.Contains($s)) { $faltam += ($s + '[' + $m.Detalhe[$s] + ']') } }
  Logar ("amostra " + $volta + ": " + $n + "/" + $total + " LIGADO" + $(if ($faltam.Count -gt 0) { ' | falta: ' + ($faltam -join ' ') } else { '' }))

  if ($n -ge $total -and $total -gt 0) { Logar 'bit de negociacao de volta em toda a frota'; break }

  if ((Get-Date) -ge $limite) {
    Logar ("TIMEOUT: passaram " + $TimeoutMin + " min sem o bit voltar. Nada foi declarado.")
    exit 1
  }
  Start-Sleep -Seconds $IntervaloSeg
}

$binAgora = Get-ChildItem -LiteralPath $BinPath
$md5Agora = (Get-FileHash -LiteralPath $BinPath -Algorithm MD5).Hash
if ($md5Agora -ne $md5Ref -or $binAgora.Length -ne $lenRef) {
  Logar ("ABORTA: o binario mudou durante a espera. ref=" + $md5Ref + "/" + $lenRef + " agora=" + $md5Agora + "/" + $binAgora.Length)
  exit 5
}
Logar 'binario inalterado desde o arranque (alvo seguro para declarar)'

if ($Simular) { Logar 'SIMULAR: condicoes satisfeitas, nada foi executado'; exit 0 }

# ---------------------------------------------------------------------
# 4) declarar (o proprio script tem os portoes 3 e 4: frota ligada e memoria)
# ---------------------------------------------------------------------
$decl = Join-Path $ToolsDir 'declarar-forward.ps1'
if (-not (Test-Path -LiteralPath $decl)) { Logar ('ERRO: nao existe ' + $decl); exit 2 }
Logar ('a correr declarar-forward.ps1 -Agente ' + $Agente)
& powershell -NoProfile -ExecutionPolicy Bypass -File $decl -Root $Root -Agente $Agente -PerfilCharts $Perfil 2>&1 | ForEach-Object { Logar ('  [declarar] ' + $_) }
$rcD = $LASTEXITCODE
Logar ('declarar-forward.ps1 EXIT=' + $rcD)
if ($rcD -ne 0) { Logar 'declaracao NAO escrita. Ver a mensagem acima.'; exit 2 }

# ---------------------------------------------------------------------
# 5) gate
# ---------------------------------------------------------------------
$gate = Join-Path $ToolsDir 'forward-gate.ps1'
if (-not (Test-Path -LiteralPath $gate)) { Logar ('ERRO: nao existe ' + $gate); exit 3 }
Logar 'a correr forward-gate.ps1'
& powershell -NoProfile -ExecutionPolicy Bypass -File $gate 2>&1 | ForEach-Object { Logar ('  [gate] ' + $_) }
$rcG = $LASTEXITCODE
Logar ('forward-gate.ps1 EXIT=' + $rcG)
if ($rcG -ne 0) { Logar 'gate nao fechou em verde'; exit 3 }

Logar '==== CADEIA FECHADA: declarado + gate em verde ===='
exit 0