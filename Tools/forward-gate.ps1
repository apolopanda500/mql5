<#
=====================================================================
 forward-gate.ps1 - medicao diaria do forward de 30 dias (G11)
=====================================================================
 SEM DEPENDENCIA DE MODULOS: usa apenas cmdlets do modulo Management
 (Get-Item, Get-ChildItem, Test-Path, Get-Content) e .NET puro. O
 modulo Utility NAO carrega no Windows PowerShell 5.1 desta maquina
 (medido 10/11/2026: `Get-FileHash` nao e reconhecido), por isso o hash
 e calculado com `System.Security.Cryptography.MD5` e nenhuma selecao
 usa `Select-Object`/`Where-Object`/`Measure-Object`.

 O que mede, todos os dias, com numero e hora:
   1. MD5 do .ex5 em disco vs MD5 DECLARADO. Divergencia = janela a zero.
   2. Versoes a correr ([START]) - um build novo divide os 30 dias.
   3. Funil: visitas, sinais, AllowTrade (bloqueios), ExecFail, trades.
   4. Cobertura de IA: simbolos do universo com previsao real.
   5. P/L do dia, trades do dia, PerdaDia %, Amplitude (DD) % do [STATUS].
   6. Traces de execucao e `HTTP 1003`.

 Escreve:
   EQUIPE/FORWARD/medicao.jsonl        (append-only: UMA LINHA POR EXECUCAO,
                                      com `schema` - e a prova de que o dia
                                      foi amostrado N vezes. NAO se deduplica:
                                      a repeticao E a evidencia de cobertura)
   EQUIPE/FORWARD/medicao_diaria.jsonl (DERIVADO: uma linha por dia do
                                      servidor, com amostras_no_dia,
                                      primeira_hora e ultima_hora)
   EQUIPE/FORWARD/FORWARD.md           (tabela viva, legivel pelo DONO)
   EQUIPE/FORWARD/ultima_medicao.log   (o log desta execucao - escrito
                                      AQUI, para nao depender do wrapper:
                                      em 10/11 o gate foi corrido
                                      directamente e o log ficou com o
                                      conteudo do ciclo anterior - R5)

 Saida: 0 = conforme | 2 = MD5 divergiu (janela perdida) | 1 = erro

 USO
   powershell -NoProfile -ExecutionPolicy Bypass -File Tools\forward-gate.ps1
=====================================================================
#>
[CmdletBinding()]
param(
  [string]$Root = '',
  [switch]$Detalhe
)

$ErrorActionPreference = 'Stop'
if ($Root -eq '') { $Root = Split-Path -Parent $PSScriptRoot }
$Root = (Resolve-Path -LiteralPath $Root).Path

$equipe = Join-Path $Root 'Experts\XAU_AI_PRO\EQUIPE'
$fwdDir = Join-Path $equipe 'FORWARD'
$ex5    = Join-Path $Root 'Experts\XAU_AI_PRO\XAU_AI_PRO.ex5'
$logDir = Join-Path $Root 'Logs'
$appDir = Join-Path $Root 'Files\XAU_AI_PRO'
$jsonl  = Join-Path $fwdDir 'medicao.jsonl'
$md     = Join-Path $fwdDir 'FORWARD.md'
$decl   = Join-Path $fwdDir 'DECLARADO.json'

# Servidor = LOCAL + 5 h. MEDIDO em 10/11/2026 de quatro formas
# independentes: get_time_information deu 14:07:51 local e 19:07:51 de
# servidor; o ultimo tick do XAUUSD tinha update_time 19:08:07 com o relogio
# local em 14:08:07; e as sondas escreveram os pares 15:52:10/10:52:10 e
# 17:56:05/12:56:05 em Files\Data\permission_probe_*.csv. O valor anterior
# (+3) punha o dia do servidor a comecar duas horas cedo, portanto a fronteira
# do dia estava errada e as linhas das 19:00-21:00 locais caiam no dia errado.
# Este numero e o VALOR DE RECURSO: sempre que existir uma sonda recente, o
# desvio e MEDIDO do par server_time/local_time do ficheiro (Get-DesvioServidor)
# e o valor fixo nao e usado, o que o torna imune a mudanca de hora no servidor.
$OffsetServidorHoras = 5

#==================================================
# ESCRITA COM RETRY + SUBSTITUICAO ATOMICA (P1.3575, 12/11/2026)
#==================================================
# MEDIDO em 12/11/2026 00:20:01: o gate abortou com
#   "Excecao ao chamar WriteAllLines com 3 argumento(s): O processo nao pode
#    acessar o arquivo '...\EQUIPE\FORWARD\ultima_medicao.log' porque ele
#    esta sendo usado por outro processo."  -> exit=1
# Consequencia medida: o dia 12/11 ficou SEM linha em medicao_diaria.jsonl e
# SEM linha em FORWARD.md, apesar de o medicao.jsonl ter recebido a amostra
# (o AppendAllText da linha 476 corre antes). Ou seja: a medicao foi feita e
# o derivado foi perdido por causa de um lock de leitura.
#
# A causa e concorrencia: o ficheiro e lido por outro processo (editor,
# watcher, ou uma segunda execucao do proprio gate) no instante em que o gate
# o reescreve. WriteAllLines abre o destino com FileShare.None e falha de
# imediato, sem tentar de novo.
#
# Aqui a escrita passa a ser: escrever num .tmp unico -> substituir o destino
# com N tentativas e espera curta. Se todas falharem, cai para a escrita
# directa e, se nem isso, avisa e devolve $false em vez de matar a medicao.
# Nenhum numero medido muda: so o caminho pelo qual ele chega ao disco.
function Write-TextoComRetry {
  param(
    [Parameter(Mandatory=$true)][string]$Caminho,
    # AllowEmptyString MEDIDO em 12/11/2026 16:17: o FORWARD.md tem linhas em
    # branco e o binding do parametro abortava com "Nao e possivel associar o
    # argumento ao parametro 'Linhas' porque ele e uma cadeia de caracteres
    # vazia" DEPOIS de a amostra e os derivados ja estarem no disco -> a tabela
    # viva ficava por actualizar e o gate saia sem codigo. As linhas em branco
    # sao parte legitima da tabela, nao um erro do chamador.
    [Parameter(Mandatory=$true)][AllowEmptyCollection()][AllowEmptyString()][string[]]$Linhas,
    [int]$Tentativas = 12,
    [int]$EsperaMs   = 250
  )

  $enc = New-Object System.Text.UTF8Encoding($false)
  $tmp = $Caminho + '.tmp'

  try {
    [System.IO.File]::WriteAllLines($tmp, $Linhas, $enc)
  } catch {
    Write-Warning ('[GATE] nao foi possivel escrever o temporario ' + $tmp + ': ' + $_.Exception.Message)
    return $false
  }

  for ($i = 1; $i -le $Tentativas; $i++) {
    try {
      if (Test-Path -LiteralPath $Caminho) {
        [System.IO.File]::Replace($tmp, $Caminho, $null)
      } else {
        [System.IO.File]::Move($tmp, $Caminho)
      }
      return $true
    } catch {
      Start-Sleep -Milliseconds $EsperaMs
    }
  }

  # Ultimo recurso: escrita directa, para nao perder a medicao por um lock.
  try {
    [System.IO.File]::WriteAllLines($Caminho, $Linhas, $enc)
    Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue
    return $true
  } catch {
    Write-Warning ('[GATE] nao foi possivel escrever ' + $Caminho + ' apos ' + $Tentativas + ' tentativas: ' + $_.Exception.Message)
    Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue
    return $false
  }
}

function Say($t) { if ($Detalhe) { Write-Host $t } }

function Get-MD5([string]$Path) {
  $fs = [System.IO.File]::OpenRead($Path)
  try {
    $md5 = [System.Security.Cryptography.MD5]::Create()
    $bytes = $md5.ComputeHash($fs)
    return ([System.BitConverter]::ToString($bytes) -replace '-', '')
  } finally { $fs.Close() }
}

# IMPRESSAO DIGITAL DA GOVERNANCA DOS MODELOS.
#
# PORQUE EXISTE (medido 10/11/2026, D-162): o binario esta no MD5, mas o
# CONJUNTO DE MODELOS que o gateway serve NAO esta. O `publicable`, o
# `min_edge` e o `publish_reason` vivem em `Python\models\*.meta.json` - e o
# EA decide com eles. Um reinicio do gateway, ou uma publicacao nova de
# modelos, muda o comportamento do EA **com o mesmo binario**: os 30 dias
# mediam um alvo que se mexe. Por isso o `.ex5` E a governanca entram os dois
# na declaracao, e a mudanca da governanca e registada como evento.
function Get-Governanca([string]$ModelosDir) {
  if (-not (Test-Path -LiteralPath $ModelosDir)) { return @{ sha256 = ''; n = 0 } }
  $nomes = @()
  foreach ($f in @(Get-ChildItem -LiteralPath $ModelosDir -Filter '*.meta.json' -ErrorAction SilentlyContinue)) { $nomes += $f.Name }
  [Array]::Sort($nomes)
  $sb = New-Object System.Text.StringBuilder
  $n = 0
  foreach ($nome in $nomes) {
    $p = Join-Path $ModelosDir $nome
    $null = $sb.Append($nome + ':' + (Get-MD5 $p) + "`n")
    $n++
  }
  $sha = [System.Security.Cryptography.SHA256]::Create()
  $bytes = $sha.ComputeHash([System.Text.Encoding]::UTF8.GetBytes($sb.ToString()))
  return @{ sha256 = ([System.BitConverter]::ToString($bytes) -replace '-', ''); n = $n }
}

function Ler-LogLocal([string]$Path) {
  if (-not (Test-Path -LiteralPath $Path)) { return '' }
  try {
    $fs = [System.IO.File]::Open($Path, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
    $sr = New-Object System.IO.StreamReader($fs, [System.Text.Encoding]::Unicode)
    $t = $sr.ReadToEnd(); $sr.Close(); return $t
  } catch { return '' }
}

# ---------------------------------------------------------------- declaracao
$md5Atual = ''
$ex5Info = $null
if (Test-Path -LiteralPath $ex5) {
  $ex5Info = Get-Item -LiteralPath $ex5
  $md5Atual = Get-MD5 $ex5
}

$declarado = $null
if (Test-Path -LiteralPath $decl) {
  try { $declarado = Get-Content -LiteralPath $decl -Raw -Encoding UTF8 | ConvertFrom-Json } catch { $declarado = $null }
}
$md5Declarado = ''; $versaoDeclarada = ''
if ($declarado) {
  $md5Declarado = [string]$declarado.md5
  $versaoDeclarada = [string]$declarado.versao
}
$divergente = ($md5Declarado -ne '' -and $md5Atual -ne $md5Declarado)

# governanca dos modelos (ver Get-Governanca): o binario esta no MD5, os
# modelos NAO - e o EA decide com os dois.
$gov = Get-Governanca (Join-Path $appDir 'Python\models')
$govDeclarada = ''
if ($declarado -and $declarado.PSObject.Properties.Name -contains 'governanca_sha256') { $govDeclarada = [string]$declarado.governanca_sha256 }
$govMudou = ($govDeclarada -ne '' -and $gov.sha256 -ne $govDeclarada)

# ---------------------------------------------------------------- logs
$serverNow = (Get-Date).AddHours($OffsetServidorHoras)
$serverDate = $serverNow.ToString('yyyy-MM-dd')

$logFiles = @()
if (Test-Path -LiteralPath $logDir) {
  $todos = @(Get-ChildItem -LiteralPath $logDir -Filter '*.log' -ErrorAction SilentlyContinue)
  foreach ($lf in $todos) {
    if ($lf.LastWriteTime -ge (Get-Date).AddDays(-2)) { $logFiles += $lf }
  }
}
$texto = ''
foreach ($lf in $logFiles) { $texto += (Ler-LogLocal $lf.FullName) + "`n" }
$linhas = @($texto -split "`r?`n")
Say ("linhas lidas: " + $linhas.Count)
# Hora da ULTIMA linha de cada tag periodica, lida do proprio log. O log nao
# esta sempre a escrever todas as tags: em 10/11 o [STATUS] HEALTHY saiu UMA
# vez (09:09:35), o [SCANNER] RESUMO parou as 17:10:12 e o [DIAGSCAN] as
# 17:10:50, enquanto o gate carimbava tudo com a hora da execucao (17:45).
# Sem esta hora ao lado do numero, a tabela afirma "17:45" com dados de 17:10
# e o P/L de 09:09 - e o P1.3604 outra vez, agora no relogio.
function Hora-Ultima([string]$tag) {
  $h = ''
  foreach ($x in $linhas) {
    if ($x.Contains($tag) -and $x -match '(\d\d:\d\d:\d\d)') { $h = $Matches[1] }
  }
  return $h
}
$emStatus = Hora-Ultima '[STATUS] HEALTHY'
$emResumo = Hora-Ultima '[SCANNER] RESUMO'
$em1003   = Hora-Ultima 'HTTP 1003'
$emMaster = Hora-Ultima '[RESUMO] master='
$emHealth = Hora-Ultima '[HEALTH] HEALTHY'
Say ("leituras: status=" + $(if ($emStatus) { $emStatus } else { 'nenhuma' }) +
     " | master_ultimo=" + $(if ($emMaster) { $emMaster } else { 'nenhuma' }) +
     " | resumo=" + $(if ($emResumo) { $emResumo } else { 'nenhuma' }) +
     " | 1003=" + $(if ($em1003) { $em1003 } else { 'nenhuma' }))

# [START] por versao - e a versao do ULTIMO arranque (a que esta em memoria),
# nao a mais frequente: hoje houve many [START] do build antigo e o ultimo e
# do novo, e era o novo que estava a correr.
$versoes = @{}
$nStarts = 0
$versaoCorrer = ''
$ultimoStart = ''
foreach ($l in $linhas) {
  if ($l -match '\[START\] XAU_AI_PRO\s+(v[0-9.]+)') {
    $v = $Matches[1]; $nStarts++
    if (-not $versoes.ContainsKey($v)) { $versoes[$v] = 0 }
    $versoes[$v] = $versoes[$v] + 1
    if ($l -match '^\S+\s+\S+\s+(\d\d:\d\d:\d\d)\.\d+') { $ultimoStart = $Matches[1] + ' ' + $v }
  }
}
if ($ultimoStart -ne '') {
  $partes = $ultimoStart -split ' '
  $versaoCorrer = $partes[1]
}

# funil: ultimo [SCANNER] RESUMO
$resumo = ''; $resumoLinhas = @()
foreach ($l in $linhas) { if ($l -match '\[SCANNER\] RESUMO') { $resumoLinhas += $l; $resumo = $l } }
$funil = @{}
# MEDIDO 12/11 16:18: a linha "[SCANNER] RESUMO" pertence a UMA das 15
# instancias e cada uma conta desde o SEU arranque. A mesma frota deu
# sinais=59 as 16:17:29 e sinais=732 as 16:18:17 - nao foram 673 sinais
# novos, foi outra instancia a falar. Sem a fonte e o intervalo, o DONO le
# o contador de 1 grafico como se fosse a frota inteira (classe P1.3604).
$funilFonte = ''; $funilAmostras = $resumoLinhas.Count; $funilSinMin = -1; $funilSinMax = -1; $funilAllMin = -1; $funilAllMax = -1
if ($resumo -match '([A-Za-z0-9_]+)\s*\(([^)]*)\)\s*\[SCANNER\] RESUMO') { $funilFonte = $Matches[1] + ' (' + $Matches[2] + ')' }
foreach ($rl in $resumoLinhas) { if ($rl -match 'sinais=(\d+)') { $v = [int]$Matches[1]; if ($funilSinMin -lt 0 -or $v -lt $funilSinMin) { $funilSinMin = $v }; if ($v -gt $funilSinMax) { $funilSinMax = $v } } }
foreach ($rl in $resumoLinhas) { if ($rl -match 'AllowTrade=(\d+)') { $v = [int]$Matches[1]; if ($funilAllMin -lt 0 -or $v -lt $funilAllMin) { $funilAllMin = $v }; if ($v -gt $funilAllMax) { $funilAllMax = $v } } }
if ($resumo) {
  if ($resumo -match 'visitas=(\d+)') { $funil['visitas'] = [int]$Matches[1] }
  if ($resumo -match 'sinais=(\d+)')  { $funil['sinais'] = [int]$Matches[1] }
  if ($resumo -match 'trades=(\d+)')  { $funil['trades'] = [int]$Matches[1] }
  if ($resumo -match 'bloqueios=(\d+)') { $funil['bloqueios'] = [int]$Matches[1] }
  if ($resumo -match 'AllowTrade=(\d+)') { $funil['allow_trade_bloqueios'] = [int]$Matches[1] }
  if ($resumo -match 'ExecFail=(\d+)') { $funil['exec_fail'] = [int]$Matches[1] }
  if ($resumo -match 'Stale=(\d+)') { $funil['stale'] = [int]$Matches[1] }
  if ($resumo -match 'NoSignal=(\d+)') { $funil['no_signal'] = [int]$Matches[1] }
}

# [STATUS] HEALTHY
$status = ''
foreach ($l in $linhas) { if ($l -match '\[STATUS\] HEALTHY') { $status = $l } }
$conta = @{}
if ($status) {
  if ($status -match 'P/Ldia\(realizado\):\s*([+-]?[0-9.]+)') { $conta['pl_dia'] = [double]$Matches[1] }
  if ($status -match 'Trades:\s*(\d+)/(\d+)') { $conta['trades_dia'] = [int]$Matches[1]; $conta['trades_max'] = [int]$Matches[2] }
  if ($status -match 'PerdaDia:\s*([0-9.]+)%/([0-9.]+)%') { $conta['perda_dia_pct'] = [double]$Matches[1]; $conta['perda_dia_teto_pct'] = [double]$Matches[2] }
  if ($status -match 'Amplitude:\s*([0-9.]+)%') { $conta['amplitude_pct'] = [double]$Matches[1] }
  if ($status -match 'Orders=(\d+)') { $conta['orders'] = [int]$Matches[1] }
  if ($status -match 'Exec=(\d+)') { $conta['exec'] = [int]$Matches[1] }
  if ($status -match 'Reject=(\d+)') { $conta['reject'] = [int]$Matches[1] }
  if ($status -match 'Requotes=(\d+)') { $conta['requotes'] = [int]$Matches[1] }
  if ($status -match 'Positions:\s*(\d+)\s*total EA') { $conta['posicoes_ea'] = [int]$Matches[1] }
  if ($status -match 'Equity=([0-9.]+)') { $conta['equity'] = [double]$Matches[1] }
}

# [RESUMO] master= - a tag que CONTINUA a sair de 5 em 5 minutos depois do
# reload das 17:10 (medido 17:53:41 / 17:58:41 / 18:03:41 / 18:08:41).
# Traz o P/L do dia, os trades e as posicoes do EA. Em 10/11 o gate lia o
# P/L do [STATUS] HEALTHY, que saiu UMA vez (09:09:35), e os trades do
# [SCANNER] RESUMO, que parou as 17:10:12 - ou seja, carimbava numeros de
# 09:09 e de 17:10 com a hora da execucao (P1.3607). A partir daqui cada
# campo vem da fonte MAIS RECENTE e a origem fica escrita ao lado do numero.
# P1.3726: a linha master era escolhida por "a ultima que falou", sem olhar ao
# selo. Medido em 04/12: as 21:51:13 o grafico de TESTE (EURGBP,M5, inputs
# 5.00/1.00/10.00) escreveu "master=STANDBY | posicoes: 0 EA" e passou a mandar
# no P/L e nas posicoes, contra as linhas reais com "master=SIM | posicoes: 4 EA"
# (21:41:30 EURUSD e 21:44:30 GBPUSD). O selo SIM e o dono declarado da conta.
# Sem nenhuma linha SIM, cai para a ULTIMA linha crua e marca ULTIMO_SEM_SIM.
$master = ''; $masterSelo = ''; $masterFonte = ''; $masterLinhas = 0; $masterUltimo = ''
$masterSimbolo = ''
foreach ($l in $linhas) {
  if ($l.Contains('[RESUMO] master=')) {
    $masterLinhas++
    $masterUltimo = $l
    if ($l -match 'master=(SIM|STANDBY)') { $selo = $Matches[1] } else { $selo = '' }
    if ($selo -eq 'SIM') { $master = $l; $masterSelo = 'SIM' }
  }
}
if ($master -eq '' -and $masterUltimo -ne '') { $master = $masterUltimo; $masterSelo = 'ULTIMO_SEM_SIM' }
if ($master -match '([A-Za-z0-9_]+)\s*\(([^)]*)\)\s*\[RESUMO\] master=') { $masterFonte = $Matches[1] + ' (' + $Matches[2] + ')'; $masterSimbolo = ($Matches[2] -split ',')[0].Trim() }
if ($master -match '(\d\d:\d\d:\d\d)') { $emMaster = $Matches[1] }
Say ("master: selo=" + $(if ($masterSelo) { $masterSelo } else { 'nenhuma' }) +
     " | fonte=" + $(if ($masterFonte) { $masterFonte } else { 'nenhuma' }) +
     " | em=" + $(if ($emMaster) { $emMaster } else { 'nenhuma' }) +
     " | linhas=" + $masterLinhas)
$origem = @{}
foreach ($k in @('pl_dia','trades_dia','posicoes_ea')) {
  if ($conta.ContainsKey($k)) { $origem[$k] = 'status' }
}
if ($funil -and $funil.ContainsKey('trades')) { $origem['trades_funil'] = 'scanner' }
$masterManda = ($emMaster -ne '' -and ($emStatus -eq '' -or $emMaster -gt $emStatus))
if ($master -and $masterManda) {
  # P1.3598: o [RESUMO] master= escreve SEMPRE com sinal (medido 12/11: 'dia fechado: +0.00 de
  # 101.83 USD'). Sem o '+' na classe, o sinal positivo nunca casava: a origem ficava 'status' e o P/L do dia
  # herdava o [STATUS] HEALTHY velho (64.65 do dia 12/11 carimbado no dia do servidor 13/11).
  if ($master -match 'dia fechado:\s*([+-]?[0-9.]+)\s*de\s*([0-9.]+)') { $conta['pl_dia'] = [double]$Matches[1]; $conta['meta_dia_usd'] = [double]$Matches[2]; $origem['pl_dia'] = 'master' }
  if ($master -match 'trades=(\d+)') { $conta['trades_dia'] = [int]$Matches[1]; $origem['trades_dia'] = 'master' }
  if ($master -match 'posicoes:\s*(\d+)\s*EA') { $conta['posicoes_ea'] = [int]$Matches[1]; $origem['posicoes_ea'] = 'master' }
}
if ($master) {
  if ($master -match 'flutuante conta:\s*([+-]?[0-9.]+)') { $conta['flutuante_conta'] = [double]$Matches[1] }
  if ($master -match 'IA\((\w+)\)=(\w+)\s*([0-9.]+)%') { $conta['ia_master'] = ($Matches[1] + '=' + $Matches[2] + ' ' + $Matches[3] + '%') }
}

# SISTEMA AO VIVO: `Files\Data\system_status.json` e o retrato que o EA
# escreve de minuto a minuto (campo `generated_at`, em hora do SERVIDOR).
# Em 10/11 o `[STATUS] HEALTHY` saiu UMA vez (09:09:35) e a equity lida do
# jornal era o retrato das 09:09 (12 593,83) enquanto a conta tinha
# 12 610,68 - nao era divergencia, era um retrato velho (P1.3607). O pico
# do dia vem do `[SESSION] estado salvo` (pico=...), que sai com regularidade.
# Nenhum destes campos substitui o P/L: esse vem do `[RESUMO] master=`.
# P1.3726: 15 min e o limite de frescura do retrato (o EA escreve a cada minuto).
$sistemaVivoMin = 15
$sistemaIdade = -1
$sistemaSimbolo = ''
$sistema = Join-Path $Root 'Files\Data\system_status.json'
if (Test-Path -LiteralPath $sistema) {
  try {
    $ss = Get-Content -LiteralPath $sistema -Raw -Encoding UTF8 | ConvertFrom-Json
    # P1.3726: o ficheiro e UNICO para toda a frota (last writer wins) e em 04/12
    # foi escrito pelo grafico de TESTE (EURGBP) as 21:51:13, publicando
    # health=UNAVAILABLE / gate_ok=false / position=NONE como se fosse a conta
    # toda, ja com 76 min. Passa a ser aceite so se for FRESCO e do SIMBOLO do
    # mestre eleito; caso contrario publica SEM_DADO_FRESCO / N/D.
    $sistemaSimbolo = [string]$ss.trading.symbol
    try { $sistemaIdade = [int]((Get-Date) - (Get-Item -LiteralPath $sistema).LastWriteTime).TotalMinutes } catch { $sistemaIdade = -1 }
    $conta['sistema_simbolo'] = $sistemaSimbolo
    $conta['sistema_idade_min'] = $sistemaIdade
    $sistemaAceite = ($sistemaIdade -ge 0 -and $sistemaIdade -le $sistemaVivoMin)
    if ($sistemaAceite -and $masterSimbolo -ne '' -and $sistemaSimbolo -ne $masterSimbolo) { $sistemaAceite = $false }
    # equity e balance sao da CONTA (nao do grafico): ficam sempre, carimbados com a idade
    $conta['equity_live'] = [double]$ss.trading.equity
    $conta['balance'] = [double]$ss.trading.balance
    $conta['sistema_gerado_em'] = [string]$ss.generated_at
    if ($sistemaAceite) {
      $conta['gate_ok'] = [bool]$ss.health.trade_gate_ok
      $conta['health'] = [string]$ss.health.state
      $conta['posicao'] = [string]$ss.trading.position
    } else {
      $conta['gate_ok'] = $false
      $conta['health'] = 'SEM_DADO_FRESCO'
      $conta['posicao'] = 'N/D'
    }
    # P1.3609: o pico do dia vem do FICHEIRO de sessao do EA
    # (Files\Data\XAU_AI_PRO_session.csv) - o estado persistido, reescrito a
    # cada ciclo. O jornal so publica '[SESSION] estado salvo' a cada ~10 min:
    # as 01:19 de 11/11 a ultima linha do jornal ainda era pico=15160.94
    # (01:11:06) quando o ficheiro ja dizia 12610.68. Medir pelo jornal media
    # o PASSADO. O ficheiro so e aceito se o dia dele for o MESMO dia do
    # servidor do system_status.json; caso contrario cai para o jornal.
    $pico = 0.0
    $picoOrigem = 'journal'
    $diaStatus = ''
    if ($conta['sistema_gerado_em'] -match '^(\d{4})\.(\d{2})\.(\d{2})') { $diaStatus = "$($Matches[1])-$($Matches[2])-$($Matches[3])" }
    $sess = Join-Path $Root 'Files\Data\XAU_AI_PRO_session.csv'
    if (Test-Path -LiteralPath $sess) {
      try {
        $linhaSess = (Get-Content -LiteralPath $sess) | Where-Object { $_.Trim() -ne '' } | Select-Object -Last 1
        if ($linhaSess) {
          $cs = $linhaSess.Split(';')
          if ($cs.Count -ge 6) {
            $diaSess = ($cs[1] -replace '\.', '-')
            if ($diaStatus -ne '' -and $diaSess -eq $diaStatus) {
              $p = [double]::Parse($cs[5], [System.Globalization.CultureInfo]::InvariantCulture)
              if ($p -gt 0) { $pico = $p; $picoOrigem = 'session.csv' }
            }
          }
        }
      } catch { }
    }
    if ($pico -le 0) {
      foreach ($l in $linhas) { if ($l.Contains('[SESSION] estado salvo') -and $l -match 'pico=([0-9.]+)') { $pico = [double]$Matches[1] } }
    }
    if ($pico -gt 0 -and $conta['equity_live'] -gt 0) {
      if ($pico -lt $conta['equity_live']) { $pico = $conta['equity_live'] }
      $conta['pico_equity'] = $pico
      $conta['pico_origem'] = $picoOrigem
      $conta['dd_live_pct'] = [math]::Round((($pico - $conta['equity_live']) / $pico) * 100.0, 2)
    }
  } catch { }
}

# Contagem EXATA por dia do SERVIDOR.
#
# O ficheiro de log e nomeado pela data LOCAL (20261110.log) e o dia do
# servidor = local + $OffsetServidorHoras h (medido da sonda quando existe).
# Com +5, o dia do servidor 2026-11-10 comeca as 19:00 do dia local 09
# e acaba as 19:00 do dia local 10: atravessa DOIS ficheiros. Somar os
# ficheiros "de hoje" dava um numero de dois dias.
# Aqui cada linha e colocada no dia do servidor a que pertence.
function Get-DiaServidor([string]$NomeFicheiro, [string]$HoraLinha) {
  if ($NomeFicheiro -notmatch '(\d{8})') { return '' }
  $d = [datetime]::ParseExact($Matches[1], 'yyyyMMdd', $null)
  if ($HoraLinha -match '^(\d\d):(\d\d):(\d\d)') {
    $d = $d.AddHours([int]$Matches[1]).AddMinutes([int]$Matches[2]).AddSeconds([int]$Matches[3])
  }
  return $d.AddHours($OffsetServidorHoras).ToString('yyyy-MM-dd')
}

$diaServidor = $serverDate
$n1003 = 0; $nPipeline = 0; $nSucesso = 0
$nSemPerm = 0; $nBatao = 0
$semPerm = @{}
$iaSimbolos = @{}
foreach ($lf in $logFiles) {
  $nome = $lf.Name
  foreach ($l in (Ler-LogLocal $lf.FullName) -split "`r?`n") {
    $dia = Get-DiaServidor $nome $l
    if ($dia -ne $diaServidor) { continue }
    if ($l -match '\[AI\] PYTHON \| (\w+) \|') { $iaSimbolos[$Matches[1]] = $true }
    if ($l -match 'HTTP 1003') { $n1003++ }
    if ($l -match '\[TRADE PIPELINE\]') { $nPipeline++ }
    if ($l -match '\[SCANNER\] TRADE SUCCESS') { $nSucesso++ }
    # PERMISSAO POR GRAFICO (o "algoritmo desativa-se sozinho"):
    # num reinicio de grafico o MT5 pode arrancar o EA SEM o bit
    # MQL_TRADE_ALLOWED. O EA recusa negociar e passa o bastao do pipeline a
    # outra instancia - mas o simbolo desse grafico fica mudo ate alguem
    # religar o botao. E silencioso: nao e erro, e uma opcao do operador.
    if ($l -match 'TRADE BLOCK\] PROGRAMA sem permissao') {
      $nSemPerm++
      if ($l -match 'XAU_AI_PRO \(([A-Z]+),') { $k = $Matches[1] } else { $k = '?' }
      if (-not $semPerm.ContainsKey($k)) { $semPerm[$k] = 0 }
      $semPerm[$k] = $semPerm[$k] + 1
    }
    if ($l -match 'PIPELINE\] SEM PERMISSAO') { $nBatao++ }
  }
}

# gateway: available=true por simbolo
$token = ''
$envFile = Join-Path $appDir '.env'
if (Test-Path -LiteralPath $envFile) {
  foreach ($l in @(Get-Content -LiteralPath $envFile -Encoding UTF8)) {
    if ($l -match 'XAU_GATEWAY_TOKEN') { $token = ($l -split '=')[1].Trim(); break }
  }
}
$gwDisponiveis = @()
if ($token -ne '') {
  $h = @{ Authorization = "Bearer $token" }
  foreach ($s in @('XAUUSD','EURUSD','GBPUSD','USDJPY','AUDUSD','USDCAD','NZDUSD','USDCHF','USDBRL','USDSEK','USDCNH','USDCZK','USDRUB','USDSGD','USDCLP','USDCOP')) {
    try {
      # MEDIDO em 12/11/2026 16:22: a rota de predicao mudou de 9011 para 9027
      # (mt5-gateway.exe morto; o preditor corre em 127.0.0.1:9027 e responde
      # 401 sem Bearer e 200 available=true com Bearer). A sonda ficou a bater
      # na porta morta e o FORWARD.md imprimia "IA disp. 0" - media o gateway
      # errado e acusava o EA de nao ter IA quando ele a recebia. O token vem
      # do .env e NUNCA e impresso.
      $r = Invoke-WebRequest -Uri "http://127.0.0.1:9027/api/ai/predict?symbol=$s&timeframe=H1" -Headers $h -UseBasicParsing -TimeoutSec 12
      $j = $r.Content | ConvertFrom-Json
      if ($j.available -eq $true) { $gwDisponiveis += $s }
    } catch { }
  }
}

# FROTA: estado do bit POR GRAFICO (sonda 0 = o proprio EA escreve).
#
# MEDIDO em 10/11/2026 (D-168/D-169): o bit `MQL_TRADE_ALLOWED` e estado de
# SESSAO do terminal - nao vive no `.chr` nem no `.tpl`, e cai a cada arranque
# do EA (motivo=7, REASON_TEMPLATE). O v1.2.194 passou a escrever
# `MQL5\Files\Data\permission_state_<SIMBOLO>.csv` com os cinco bits, o
# codigo do portao e a etapa - a SONDÐ 0, a unica autoritativa (num SCRIPT,
# `MQLInfoInteger(MQL_TRADE_ALLOWED)` devolve a permissao do TERMINAL; num EA
# devolve a do GRAFIOCO).
#
# Sem esta leitura, a frota inteira pode estar fechada e o forward medir
# metade do universo sem dar um unico erro.
$permData = Join-Path $Root 'Files\Data'
$permOn = 0; $permOff = 0; $permSem = 0
$permObsoletas = 0
# Um sensor e' VIVO se o EA o escreveu nos ultimos N minutos (o heartbeat
# do forward e' 300 s). Sensor mais velho do que isto pertence a um simbolo
# que ja nao esta na frota: fica no disco, mas NAO conta como LIGADO.
$permVivoMin = 30
$permObsoletaLista = @()
$permLista = @()
if (Test-Path -LiteralPath $permData) {
  foreach ($f in @(Get-ChildItem -LiteralPath $permData -Filter 'permission_state_*.csv' -ErrorAction SilentlyContinue)) {
    $estado = ''
    try {
      $fs2 = [System.IO.File]::Open($f.FullName, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, ([System.IO.FileShare]::ReadWrite -bor [System.IO.FileShare]::Delete))
      $sr2 = New-Object System.IO.StreamReader($fs2)
      $txt2 = $sr2.ReadToEnd(); $sr2.Close()
      $ls = @($txt2 -split "`r?`n" | Where-Object { $_.Trim() -ne '' })
      if ($ls.Count -ge 2) {
        $campos = $ls[$ls.Count - 1] -split ';'
        if ($campos.Count -ge 11) {
          $bit = $campos[4]; $cod = $campos[9]; $etapa = $campos[10]
          $idadeMin = [int]((Get-Date) - $f.LastWriteTime).TotalMinutes
          $vivo = ($idadeMin -le $permVivoMin)
          if (-not $vivo) { $permObsoletaLista += ($campos[2] + ':idade=' + $idadeMin + 'min') }
          if ($bit -eq '1' -and $cod -eq '0') { if ($vivo) { $permOn++ } else { $permObsoletas++ } }
          elseif ($vivo) { $permOff++ }
          if ($vivo) { $permLista += ($campos[2] + ':bit=' + $bit + ',cod=' + $cod + ',' + $etapa) }
        }
      }
    } catch { }
  }
}
if ($permOn -eq 0 -and $permOff -eq 0) { $permSem = 15 }

# ---------------------------------------------------------------- registo
if (-not (Test-Path -LiteralPath $fwdDir)) { New-Item -ItemType Directory -Path $fwdDir -Force | Out-Null }

$iaLista = @()
foreach ($k in $iaSimbolos.Keys) { $iaLista += $k }
[Array]::Sort($iaLista)

$registo = [ordered]@{
  schema             = 2
  server_date       = $serverDate
  medido_local      = (Get-Date).ToString('dd/MM/yyyy HH:mm:ss')
  md5_ex5           = $md5Atual
  md5_declarado     = $md5Declarado
  md5_divergente    = $divergente
  governanca_sha256 = $gov.sha256
  governanca_declarada = $govDeclarada
  governanca_mudou   = $govMudou
  governanca_modelos = $gov.n
  ex5_bytes         = if ($ex5Info) { $ex5Info.Length } else { 0 }
  ex5_mtime         = if ($ex5Info) { $ex5Info.LastWriteTime.ToString('dd/MM HH:mm:ss') } else { '' }
  versao_declarada  = $versaoDeclarada
  versao_em_memoria = $versaoCorrer
  starts_total      = $nStarts
  funil             = $funil
  funil_fonte       = $funilFonte
  funil_amostras    = $funilAmostras
  funil_sinais_min  = $funilSinMin
  funil_sinais_max  = $funilSinMax
  funil_allow_min   = $funilAllMin
  funil_allow_max   = $funilAllMax
  conta             = $conta
  ia_simbolos_log   = $iaLista
  ia_available_gw   = $gwDisponiveis
  ia_disponiveis_n  = $gwDisponiveis.Count
  # Porque e que a sonda deu o que deu: 'sem_token' (nunca tentou),
  # 'zero_com_token' (tentou e falhou) ou 'ok'. Sem isto, um 0 e
  # indistinguivel de "o gateway esta morto" e de "eu nem liguei".
  ia_sonda_motivo   = $(if ($token -eq '') { 'sem_token' } elseif ($gwDisponiveis.Count -eq 0) { 'zero_com_token' } else { 'ok' })
  trade_pipeline    = $nPipeline
  trade_success     = $nSucesso
  sem_permissao     = $nSemPerm
  sem_permissao_simbolos = $semPerm
  pipeline_batao    = $nBatao
  frota_ligada      = $permOn
  frota_desligada   = $permOff
  frota_obsoletas   = $permObsoletas
  frota_vivo_minutos = $permVivoMin
  frota_obsoleta_estado = $permObsoletaLista
  frota_estado      = $permLista
  webrequest_1003   = $n1003
  leitura_status_em  = $emStatus
  leitura_master_em  = $emMaster
  master_fonte       = $masterFonte
  master_selo        = $masterSelo
  master_linhas      = $masterLinhas
  master_simbolo     = $masterSimbolo
  sistema_simbolo    = $(if ($conta.ContainsKey('sistema_simbolo')) { $conta['sistema_simbolo'] } else { '' })
  sistema_idade_min  = $(if ($conta.ContainsKey('sistema_idade_min')) { $conta['sistema_idade_min'] } else { -1 })
  leitura_health_em  = $emHealth
  origem             = $origem
  leitura_resumo_em  = $emResumo
  leitura_1003_em    = $em1003
}

[System.IO.File]::AppendAllText($jsonl, (($registo | ConvertTo-Json -Compress -Depth 6) + "`r`n"), (New-Object System.Text.UTF8Encoding($false)))

# O LOG desta execucao, escrito AQUI (R5): em 10/11 o gate foi corrido
# directamente e o `ultima_medicao.log` ficou com o conteudo do ciclo
# anterior - e eu afirmei no relatorio que tinha sido escrito. Quem escreve
# o log passa a ser o proprio gate, nao o wrapper: deixa de haver um braco
# que pode ser saltado.
$logExec = Join-Path $fwdDir 'ultima_medicao.log'
$linhasLog = @()
$linhasLog += ('=== ' + (Get-Date).ToString('dd/MM/yyyy HH:mm:ss') + ' | server_date ' + $serverDate + ' ===')
$linhasLog += ('md5=' + $md5Atual + ' (declarado ' + $md5Declarado + ', divergente=' + $divergente + ')')
$linhasLog += ('governanca=' + $gov.sha256 + ' | mudou=' + $govMudou)
$linhasLog += ('frota=' + $permOn + '/' + ($permOn + $permOff) + ' vivas (sensor <= ' + $permVivoMin + ' min) | obsoletas=' + $permObsoletas + ' | sem permissao no dia=' + $nSemPerm + ' | 1003=' + $n1003)
$linhasLog += ('funil: ' + $(if ($funil) { 'sinais=' + $funil.sinais + ' trades=' + $funil.trades + ' AllowTrade=' + $funil.allow_trade_bloqueios } else { 'n/d' }))
$linhasLog += ('funil fonte: ' + $(if ($funilFonte) { $funilFonte } else { 'n/d' }) + ' | linhas [SCANNER] RESUMO lidas=' + $funilAmostras + ' | sinais intervalo=' + $funilSinMin + '..' + $funilSinMax + ' (cada instancia conta desde o seu arranque)')
$linhasLog += ('P/L dia: ' + $(if ($conta.ContainsKey('pl_dia')) { [string]$conta['pl_dia'] + ' (origem ' + $(if ($origem.ContainsKey('pl_dia')) { $origem['pl_dia'] } else { '?' }) + ')' } else { 'n/d' }) + ' | trades origem=' + $(if ($origem.ContainsKey('trades_dia')) { $origem['trades_dia'] } else { '?' }))
$linhasLog += ('IA disponivel: ' + $gwDisponiveis.Count + ' simbolos')
$linhasLog += ('sistema: equity=' + $(if ($conta.ContainsKey('equity_live')) { [string]$conta['equity_live'] } else { 'n/d' }) + ' | balance=' + $(if ($conta.ContainsKey('balance')) { [string]$conta['balance'] } else { 'n/d' }) + ' | gate=' + $(if ($conta.ContainsKey('gate_ok')) { [string]$conta['gate_ok'] } else { 'n/d' }) + ' | health=' + $(if ($conta.ContainsKey('health')) { $conta['health'] } else { 'n/d' }) + ' | posicao=' + $(if ($conta.ContainsKey('posicao')) { $conta['posicao'] } else { 'n/d' }) + ' | gerado=' + $(if ($conta.ContainsKey('sistema_gerado_em')) { $conta['sistema_gerado_em'] } else { 'n/d' }))
$linhasLog += ('DD ao vivo: pico=' + $(if ($conta.ContainsKey('pico_equity')) { [string]$conta['pico_equity'] } else { 'n/d' }) + ' -> equity=' + $(if ($conta.ContainsKey('equity_live')) { [string]$conta['equity_live'] } else { 'n/d' }) + ' = ' + $(if ($conta.ContainsKey('dd_live_pct')) { [string]$conta['dd_live_pct'] + '%' } else { 'n/d' }) + ' | pico de ' + $(if ($conta.ContainsKey('pico_origem')) { $conta['pico_origem'] } else { 'n/d' }))
$linhasLog += ('leituras: status=' + $(if ($emStatus) { $emStatus } else { 'nenhuma' }) +
               ' | master=' + $(if ($emMaster) { $emMaster } else { 'nenhuma' }) +
               ' | resumo=' + $(if ($emResumo) { $emResumo } else { 'nenhuma' }) +
               ' | 1003=' + $(if ($em1003) { $em1003 } else { 'nenhuma' }))
[void](Write-TextoComRetry -Caminho $logExec -Linhas $linhasLog)

# Leitura do raw (append-only, uma linha por execucao). Fica ANTES da
# derivacao: a diaria deriva deste array. Em 10/11 17:41 este bloco foi
# apagado por um recorte e a tabela saiu com zero linhas - o gate nao
# falhou, escreveu uma tabela vazia com ar de sucesso.
$mdLines = @()
if (Test-Path -LiteralPath $jsonl) {
  foreach ($linha in @(Get-Content -LiteralPath $jsonl -Encoding UTF8)) {
    if ($linha.Trim() -ne '') { $mdLines += ($linha | ConvertFrom-Json) }
  }
}
# MEDICAO DIARIA DERIVADA (P1.3605) - calculada ANTES da tabela, porque e a
# tabela que o DONO le. Se a tabela sair do raw, um dia amostrado 14 vezes
# parece um forward de 14 dias.
#
# O `medicao.jsonl` e append-only: uma linha por EXECUCAO. Deduplicar apagava
# a unica evidencia de cobertura, e a "tabela de 30 dias" ficava
# indistinguivel de uma tabela lida uma vez por dia. A solucao e DERIVAR: uma
# linha por `server_date`, com quantas amostras houve, a primeira e a ultima
# hora, e quais campos faltavam (schema anterior a v2).
#
# P1.3606 (medido 10/11 17:37): `campos_ausentes` era calculado SO sobre a
# ultima amostra do dia. As 10 primeiras de 14 amostras nao tinham `schema`,
# `governanca_sha256` nem `frota_ligada`, e o ficheiro dizia
# `campos_ausentes: []` - certificava a ausencia de lacunas num dia cheio
# delas. E a mesma classe do P1.3604. Passa a ser a UNIAO sobre todas as
# amostras, com a contagem n/N por campo.
$diario = Join-Path $fwdDir 'medicao_diaria.jsonl'
$porDia = @{}
foreach ($r in $mdLines) {
  $d = [string]$r.server_date
  if (-not $porDia.ContainsKey($d)) { $porDia[$d] = @() }
  $porDia[$d] += $r
}
$tem = { param($o, $k) ($o.PSObject.Properties.Name -contains $k) }
# P1.3611 (12/11/2026 19:45) - MEDIDO: a coluna `Trades` lia um contador EM
# MEMORIA do EA (`[RESUMO] master= ... trades=N` / `[STATUS] Trades: x/y`), que
# recomeca a zero a cada reload. Em 12/11 a conta fechou 8 posicoes (+64.65 USD)
# e a tabela dizia `3`; na linha de 13/11 dizia `3` num dia do servidor com ZERO
# fechos. Hoje houve 153 `SYSTEM_START` no stream - e o numero de vezes que esse
# contador recomecou. A contagem honesta esta no proprio stream,
# `Files\Data\forward_test_events.csv`: `TRADE_CLOSE` deduplicado por `Ticket`
# (o ticket 11120278281 foi escrito 3x as 10:45:11; 403 linhas = 381 tickets).
# `pl_eventos` fica ao lado do P/L como contraprova (bruto do stream, sem
# comissao/swap) - se os dois divergirem, o numero bom e o da conta.
$fechosPorDia = @{}
$fechosLidos = $false
$evStream = Join-Path $Root 'Files\Data\forward_test_events.csv'
if (Test-Path -LiteralPath $evStream) {
  try {
    $ticketsDia = @{}
    foreach ($lnEv in [System.IO.File]::ReadLines($evStream, [System.Text.Encoding]::Unicode)) {
      if ($lnEv -notmatch 'TRADE_CLOSE') { continue }
      $camposEv = $lnEv.Split(',')
      if ($camposEv.Count -lt 9) { continue }
      $diaEv = $camposEv[0].Substring(0, 10)
      $tkEv = $camposEv[4]
      if (-not $tkEv -or $tkEv -eq '0') { $tkEv = 'sem-ticket:' + $camposEv[0] + ':' + $camposEv[2] }
      $chaveEv = $diaEv + '|' + $tkEv
      if ($ticketsDia.ContainsKey($chaveEv)) { continue }
      $plEv = 0.0
      if ($camposEv[8] -match 'profit=([+-]?[0-9.]+)') { $plEv = [double]$Matches[1] }
      $ticketsDia[$chaveEv] = $plEv
    }
    foreach ($chaveEv in $ticketsDia.Keys) {
      $dEv = $chaveEv.Substring(0, 10).Replace('.', '-')
      if (-not $fechosPorDia.ContainsKey($dEv)) { $fechosPorDia[$dEv] = @{ trades = 0; pl = 0.0 } }
      $fechosPorDia[$dEv].trades = $fechosPorDia[$dEv].trades + 1
      $fechosPorDia[$dEv].pl = $fechosPorDia[$dEv].pl + $ticketsDia[$chaveEv]
    }
    $fechosLidos = $true
  } catch {
    $fechosLidos = $false
    $fechosPorDia = @{}
  }
}
$linhasDia = @()
foreach ($d in ($porDia.Keys | Sort-Object)) {
  $amostras = $porDia[$d]
  $ult = $amostras[$amostras.Count - 1]
  $faltam = @()
  foreach ($k in @('schema','md5_ex5','governanca_sha256','frota_ligada','sem_permissao','funil','conta','ia_available_gw')) {
    $n = 0
    foreach ($a in $amostras) { if (-not (& $tem $a $k)) { $n++ } }
    if ($n -gt 0) { $faltam += ($k + '(' + $n + '/' + $amostras.Count + ')') }
  }
  $semSchema = 0
  foreach ($a in $amostras) { if (-not (& $tem $a 'schema')) { $semSchema++ } }
  $f = $ult.funil; $c = $ult.conta
  # P1.3585/P1.3590 (12/11/2026) - MEDIDO: as colunas `Sinais` e
  # `AllowTrade(bloq)` liam o ULTIMO `[SCANNER] RESUMO` do dia, que pertence
  # a UMA das 15 instancias e conta desde o arranque DESSA instancia: na
  # mesma janela de 12/11 houve 112 linhas [SCANNER] RESUMO com sinais de 0 a
  # 2960, a amostra das 16:17:29 gravou 59 e a das 16:18:17 gravou 732. O
  # registo JA trazia `funil_sinais_min/max` ao lado de `funil.sinais` e a
  # tabela ignorava-o. Passa a mostrar a AMPLITUDE do dia com a fonte, que e
  # o unico numero honesto sem somar contadores com origens diferentes.
  #
  # A coluna `Trades` lia `funil.trades` (uma instancia, 0) enquanto o mesmo
  # registo trazia `conta.trades_dia` (master, 2) e a conta tinha 2 posicoes
  # abertas do EA: a linha de 12/11 dizia `Trades=0` num dia com trades.
  $sMin = $null; $sMax = $null; $aMin = $null; $aMax = $null
  $fontes = @()
  foreach ($a in $amostras) {
    if (& $tem $a 'funil_sinais_min') { $v = [int]$a.funil_sinais_min; if ($null -eq $sMin -or $v -lt $sMin) { $sMin = $v } }
    if (& $tem $a 'funil_sinais_max') { $v = [int]$a.funil_sinais_max; if ($null -eq $sMax -or $v -gt $sMax) { $sMax = $v } }
    if (& $tem $a 'funil_allow_min')  { $v = [int]$a.funil_allow_min;  if ($null -eq $aMin -or $v -lt $aMin) { $aMin = $v } }
    if (& $tem $a 'funil_allow_max')  { $v = [int]$a.funil_allow_max;  if ($null -eq $aMax -or $v -gt $aMax) { $aMax = $v } }
    if (& $tem $a 'funil_fonte') { $fo = [string]$a.funil_fonte; if ($fo -ne '' -and ($fontes -notcontains $fo)) { $fontes += $fo } }
  }
  $sinaisTxt = 'n/d'
  if ($null -ne $sMin -and $null -ne $sMax) { $sinaisTxt = ([string]$sMin + '..' + [string]$sMax) }
  elseif ($f) { $sinaisTxt = [string]$f.sinais }
  if ($fontes.Count -gt 0) { $sinaisTxt = $sinaisTxt + ' (' + ($fontes -join ' / ') + ')' }
  $allowTxt = 'n/d'
  if ($null -ne $aMin -and $null -ne $aMax) { $allowTxt = ([string]$aMin + '..' + [string]$aMax) }
  elseif ($f) { $allowTxt = [string]$f.allow_trade_bloqueios }
  $tradesTxt = 'n/d'; $tradesFonteTxt = '?'
  if ($c -and (& $tem $c 'trades_dia')) { $tradesTxt = [string]$c.trades_dia; $tradesFonteTxt = 'conta' }
  elseif ($f) { $tradesTxt = [string]$f.trades; $tradesFonteTxt = 'funil' }
  # P1.3611: quando o stream foi lido, ele MANDA sobre o contador em memoria -
  # inclusive quando o dia tem ZERO fechos (o 0 e informacao, nao ausencia).
  if ($fechosLidos) {
    if ($fechosPorDia.ContainsKey($d)) { $tradesTxt = [string]$fechosPorDia[$d].trades } else { $tradesTxt = '0' }
    $tradesFonteTxt = 'eventos'
  }
  $linhasDia += [ordered]@{
    server_date         = $d
    amostras_no_dia     = $amostras.Count
    amostras_sem_schema = $semSchema
    primeira_hora       = $amostras[0].medido_local
    ultima_hora         = $ult.medido_local
    md5_ex5             = $ult.md5_ex5
    md5_ok              = (-not $ult.md5_divergente)
    governanca          = $ult.governanca_sha256
    governanca_ok       = (-not $ult.governanca_mudou)
    versao_em_memoria   = $ult.versao_em_memoria
    frota_ligada        = $ult.frota_ligada
    frota_desligada     = $(if (& $tem $ult 'frota_desligada') { $ult.frota_desligada } else { $null })
    sem_permissao       = $ult.sem_permissao
    sinais              = $sinaisTxt
    allow_trade_bloq    = $allowTxt
    trades              = $tradesTxt
    trades_fonte        = $tradesFonteTxt
    pl_eventos          = $(if ($fechosLidos -and $fechosPorDia.ContainsKey($d)) { [math]::Round($fechosPorDia[$d].pl, 2) } elseif ($fechosLidos) { 0 } else { $null })
    pl_dia              = $(if ($c) { $c.pl_dia } else { $null })
    dd_pct              = $(if ($c -and (& $tem $c 'dd_live_pct')) { $c.dd_live_pct } elseif ($c) { $c.amplitude_pct } else { $null })
    ia_disponiveis_n    = $ult.ia_disponiveis_n
    webrequest_1003     = $ult.webrequest_1003
    campos_ausentes     = $faltam
    leitura_resumo_em   = $ult.leitura_resumo_em
    leitura_status_em   = $ult.leitura_status_em
    leitura_master_em   = $(if (& $tem $ult 'leitura_master_em') { $ult.leitura_master_em } else { $null })
  }
}
[void](Write-TextoComRetry -Caminho $diario -Linhas @($linhasDia | ForEach-Object { $_ | ConvertTo-Json -Compress -Depth 6 }))

# tabela md - a partir da DIARIA derivada, NAO do raw. E esta a tabela que o
# DONO abre: uma linha por dia do servidor, com o numero de amostras ao lado,
# para nao confundir cobertura com maturidade.
$tabela = @()
$tabela += '# FORWARD 30 DIAS - G11 (medicao diaria automatica)'
$tabela += ''
$tabela += ("Gerado por ``Tools\forward-gate.ps1``. Dia do servidor = local + $OffsetServidorHoras h. Cada linha e um DIA do servidor; a coluna Amostras diz quantas leituras houve nesse dia.")
$tabela += ''
$tabela += '| Dia servidor | Amostras | 1a leitura | Ultima leitura | MD5 ok | Gov. ok | Frota ON | Ver. memoria | Sinais dia (min..max) | AllowTrade bloq (min..max) | Trades (conta) | P/L dia | DD % | IA disp. | 1003 | Bloq. sem permissao no dia | Campos em falta | Dados ate (P/L,funil) |'
$tabela += '|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|'
foreach ($r in $linhasDia) {
  $ok  = if ($r.md5_ok) { 'sim' } else { 'NAO' }
  $gok = if ($r.governanca_ok) { 'sim' } else { 'MUDOU' }
  $frota = 'n/d'
  if ($null -ne $r.frota_desligada) { $frota = ([string]$r.frota_ligada + '/' + ([string]([int]$r.frota_ligada + [int]$r.frota_desligada))) }
  elseif ($null -ne $r.frota_ligada -and [int]$r.frota_ligada -gt 0) { $frota = ([string]$r.frota_ligada + '/?') }
  $falta = 'nenhum'
  if ($r.campos_ausentes -and $r.campos_ausentes.Count -gt 0) { $falta = ($r.campos_ausentes -join ', ') }
  $tabela += ('| ' + $r.server_date + ' | ' + $r.amostras_no_dia + ' | ' + $r.primeira_hora + ' | ' + $r.ultima_hora + ' | ' + $ok +
              ' | ' + $gok + ' | ' + $frota + ' | ' + $r.versao_em_memoria + ' | ' + $r.sinais + ' | ' + $r.allow_trade_bloq + ' | ' + $r.trades +
              ' | ' + $r.pl_dia + ' | ' + $r.dd_pct + ' | ' + $r.ia_disponiveis_n + ' | ' + $r.webrequest_1003 + ' | ' + $r.sem_permissao + ' | ' + $falta + ' | ' + $(if ($r.leitura_master_em) { $r.leitura_master_em } else { 'n/d' }) + ',' + $r.leitura_resumo_em + ' |')
}
$tabela += ''
$tabela += ('**Declarado:** ' + $(if ($declarado) { $declarado.versao + ' MD5 ' + $declarado.md5 + ' (' + $declarado.ex5_bytes + ' B)' } else { 'NADA - ainda nao declarado' }))
$tabela += ''
$tabela += ('**Governanca dos modelos:** ' + $gov.sha256 + ' (' + $gov.n + ' meta.json) - o binario esta no MD5, os modelos NAO: esta impressao e o que impede os 30 dias de medirem um alvo que se mexe.')
$tabela += ''
$tabela += '**Detalhe:** `medicao.jsonl` (append-only, uma linha por execucao, `schema` por linha) e a prova de cobertura; `medicao_diaria.jsonl` e o derivado desta tabela.'
$tabela += ''
$tabela += '**Sinais / AllowTrade / Trades:** `Sinais` e `AllowTrade` deixaram de ser o contador da ULTIMA instancia a falar (P1.3585): passam a `min..max` de todas as leituras do dia, com a fonte entre parenteses, porque as 15 instancias contam desde o seu proprio arranque e somar isso nao da um numero honesto. `Trades` passou a ler `conta.trades_dia` (master) e nao `funil.trades` (uma instancia) (P1.3590): em 12/11 a tabela dizia 0 num dia com 2 trades fechados e 2 posicoes abertas. A partir de 12/11 19:45 (P1.3611) `Trades` passa a ser a contagem de `TRADE_CLOSE` DEDUPLICADOS POR TICKET no stream do dia (`trades_fonte=eventos`): os contadores do EA (`master`/`status`) vivem em memoria e recomecam a cada reload - em 12/11 diziam `3` num dia com 8 posicoes fechadas e na linha de 13/11 diziam `3` num dia com zero fechos. `pl_eventos` (bruto do stream, sem comissao/swap) fica ao lado do P/L como contraprova.'
$tabela += '**Leituras:** a coluna `Dados ate (P/L,funil)` traz a hora da fonte do P/L (master) e do funil (scanner). O `DD %` e `(pico - equity)/pico` do dia, com o pico do `Files\Data\XAU_AI_PRO_session.csv` (o `[SESSION] estado salvo` do jornal so quando o ficheiro nao e do mesmo dia) e a equity do `system_status.json` (ao vivo); quando essa leitura nao existe, cai para a `Amplitude` do `[STATUS] HEALTHY`. As quatro horas (status, master, funil, 1003) e a equity ao vivo estao em `ultima_medicao.log`.'
if ($divergente) {
  $tabela += ''
  $tabela += '> **VERMELHO: MD5 DIVERGENTE.** O binario em disco NAO e o declarado. Pela regra D-139/D-141 os 30 dias voltam a zero.'
}
if ($govMudou) {
  $tabela += ''
  $tabela += '> **AMARELO: GOVERNANCA MUDOU.** O conjunto de .meta.json em vigor ja nao e o declarado. O EA pode estar a decidir com outros modelos COM O MESMO BINARIO. Registar o porque.'
}
[void](Write-TextoComRetry -Caminho $md -Linhas $tabela)

Say ("-> " + $jsonl)
Say ("-> " + $diario)
Say ("-> " + $md)
Say ("-> " + $logExec)

if ($divergente) {
  Write-Host "VERMELHO: MD5 divergente. Em disco=$md5Atual declarado=$md5Declarado. Os 30 dias vao a zero ate novo deploy declarado." -ForegroundColor Red
  exit 2
}
Write-Host ("OK forward: " + $serverDate + " | sinais=" + $(if ($funil) { $funil.sinais } else { '?' }) +
            " | trades=" + $(if ($fechosLidos) { if ($fechosPorDia.ContainsKey($serverDate)) { $fechosPorDia[$serverDate].trades } else { 0 } } elseif ($conta.ContainsKey('trades_dia')) { $conta['trades_dia'] } else { '?' }) + "(" + $(if ($fechosLidos) { 'eventos' } else { 'conta' }) + ")" +
            " | IA=" + $gwDisponiveis.Count + " simbolos | 1003=" + $n1003) -ForegroundColor Green
exit 0
