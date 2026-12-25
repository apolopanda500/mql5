<#
.SYNOPSIS
   Batimento do gateway de IA do XAU_AI_PRO: mede /api/health e repoe o
   gateway quando ele morre. O EA NAO depende disto para continuar a operar
   (cai no fallback local, score capado em AIUnavailableConfidenceCap); isto
   devolve a IA real em minutos em vez de horas.

.DESCRIPTION
   Respira de 5 em 5 minutos (tarefa agendada) ou em laco (-Laco).

   O que MEDE, por HTTP, com o token do .env (o valor nunca e impresso):
     OK              HTTP 200 -> gateway a servir a IA
     TOKEN_RECUSADO  HTTP 401/403 -> servico VIVO, credencial divergente
                      (reiniciar NAO cura: o token vem do mesmo .env)
     VIVO            HTTP 2xx-4xx -> servico a responder fora do contrato
     MORTO           sem resposta, ligacao recusada ou HTTP 5xx

   O que FAZ quando MORTO:
     1. limite de reinicios por hora (MaxReiniciosHora) - nunca entra em laco
     2. mata o listener da porta SOMENTE se for python* (uvicorn). Um
        terminal64, mt5-gateway.exe ou qualquer outro dono NAO e tocado: o
        script para e regista NAO_MATO
     3. chama Tools\gateway-substituto.ps1 -Porta <porta> (modo leitura, todos
        os gates XAU_ENABLE_*_ORDERS a 0), que sobe o uvicorn e espera prova
        de vida
     4. volta a medir e regista RESULTADO=

   Nunca toca em ordens, risco, preset, .chr, .tpl, .ex5 ou forward.

.PARAMETER Port
   Porta do gateway. 0 = ler XAU_GATEWAY_PORT do .env (hoje 9027).

.PARAMETER Once
   Um ciclo e sai (modo da tarefa agendada).

.PARAMETER Laco
   Corre indefinidamente, um ciclo a cada IntervaloSeg segundos.

.EXAMPLE
   powershell -NoProfile -ExecutionPolicy Bypass -File Tools\gateway-heartbeat.ps1 -Once

.EXAMPLE
   powershell -NoProfile -ExecutionPolicy Bypass -File Tools\gateway-heartbeat.ps1 -Laco -IntervaloSeg 120
#>
[CmdletBinding()]
param(
   [int]$Port              = 0,
   [switch]$Once,
   [switch]$Laco,
   [int]$IntervaloSeg      = 120,
   [int]$MaxReiniciosHora  = 6,
   [int]$TimeoutSeg        = 5
)

$ErrorActionPreference = 'Continue'

# ---------------------------------------------------------------- 0. caminhos
$Proj = Join-Path (Split-Path -Parent $PSScriptRoot) 'Files\XAU_AI_PRO'
if(-not (Test-Path -LiteralPath $Proj)) {
   Write-Output "ERRO: projeto do gateway nao encontrado em $Proj"
   exit 1
}
$envFile = Join-Path $Proj '.env'
$Log     = Join-Path $Proj 'gateway_heartbeat.log'
$Substituto = Join-Path $PSScriptRoot 'gateway-substituto.ps1'

# ---------------------------------------------------------------- 1. configuracao
$token = ''
if(Test-Path -LiteralPath $envFile) {
   foreach($linha in Get-Content -LiteralPath $envFile -Encoding UTF8) {
      if($linha -match '^\s*XAU_GATEWAY_TOKEN\s*=\s*(.+)$') {
         $token = $Matches[1].Trim().Trim('"').Trim("'")
      } elseif($Port -le 0 -and $linha -match '^\s*XAU_GATEWAY_PORT\s*=\s*(\d+)') {
         $Port = [int]$Matches[1]
      }
   }
   if($Port -le 0 -and $token -eq '') {
      # segunda passagem: a porta pode vir antes do token
      foreach($linha in Get-Content -LiteralPath $envFile -Encoding UTF8) {
         if($Port -le 0 -and $linha -match '^\s*XAU_GATEWAY_PORT\s*=\s*(\d+)') { $Port = [int]$Matches[1] }
      }
   }
}
if($Port -le 0) { $Port = 9027 }

# ---------------------------------------------------------------- 2. log
function Write-Log([string]$linha) {
   Add-Content -LiteralPath $Log -Value $linha -Encoding UTF8
}

function Get-UltimoRegisto {
   if(-not (Test-Path -LiteralPath $Log)) { return $null }
   $ult = Get-Content -LiteralPath $Log -Tail 1 -ErrorAction SilentlyContinue
   if(-not $ult) { return $null }
   if($ult -match '^(\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}) \| .*ESTADO=([A-Z_]+)') {
      return [pscustomobject]@{ Quando = [datetime]::ParseExact($Matches[1], 'yyyy-MM-dd HH:mm:ss', $null); Estado = $Matches[2] }
   }
   return $null
}

function Get-ReiniciosUltimaHora {
   if(-not (Test-Path -LiteralPath $Log)) { return 0 }
   $limite = (Get-Date).AddHours(-1)
   $n = 0
   foreach($linha in (Get-Content -LiteralPath $Log -Tail 400 -ErrorAction SilentlyContinue)) {
      if($linha -match '^(\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}) \|') {
         $q = [datetime]::ParseExact($Matches[1], 'yyyy-MM-dd HH:mm:ss', $null)
         if($q -ge $limite -and $linha -match 'ACAO=REINICIO[ |]') { $n++ }
      }
   }
   return $n
}

# ---------------------------------------------------------------- 3. sonda
function Get-EstadoGateway {
   param([int]$p, [string]$tok)

   $url = "http://127.0.0.1:$p/api/health"
   $rp  = @{ Uri = $url; Method = 'GET'; TimeoutSec = $TimeoutSeg; UseBasicParsing = $true }
   if($tok) { $rp.Headers = @{ Authorization = "Bearer $tok" } }

   try {
      $r = Invoke-WebRequest @rp
      $code = [int]$r.StatusCode
      if($code -eq 200) { return [pscustomobject]@{ Estado = 'OK'; Http = $code; Nota = 'health 200' } }
      if($code -ge 500) { return [pscustomobject]@{ Estado = 'MORTO'; Http = $code; Nota = "health $code" } }
      return [pscustomobject]@{ Estado = 'VIVO'; Http = $code; Nota = "health $code fora do contrato" }
   } catch {
      $resp = $_.Exception.Response
      if($resp) {
         $c = 0
         try { $c = [int]$resp.StatusCode } catch { }
         if($c -eq 401 -or $c -eq 403) { return [pscustomobject]@{ Estado = 'TOKEN_RECUSADO'; Http = $c; Nota = "token do .env nao confere ($c)" } }
         if($c -ge 500) { return [pscustomobject]@{ Estado = 'MORTO'; Http = $c; Nota = "health $c" } }
         if($c -gt 0) { return [pscustomobject]@{ Estado = 'VIVO'; Http = $c; Nota = "health $c" } }
      }
      return [pscustomobject]@{ Estado = 'MORTO'; Http = 0; Nota = 'sem resposta' }
   }
}

# ---------------------------------------------------------------- 4. matar listener (so python)
function Stop-ListenerPython([int]$p) {
   $conns = @(Get-NetTCPConnection -LocalPort $p -State Listen -ErrorAction SilentlyContinue)
   if($conns.Count -eq 0) { return 'SEM_LISTENER' }
   $names = @()
   foreach($c in $conns) {
      $proc = Get-Process -Id $c.OwningProcess -ErrorAction SilentlyContinue
      if($proc) { $names += $proc.ProcessName } else { $names += '?' }
   }
   $suspeitos = @($conns | Where-Object {
      $pr = Get-Process -Id $_.OwningProcess -ErrorAction SilentlyContinue
      $pr -and $pr.ProcessName -like 'python*'
   })
   if($suspeitos.Count -eq 0) { return ('NAO_MATO:' + ($names -join ',')) }
   foreach($c in $suspeitos) { Stop-Process -Id $c.OwningProcess -Force -ErrorAction SilentlyContinue }
   Start-Sleep -Seconds 2
   $ainda = @(Get-NetTCPConnection -LocalPort $p -State Listen -ErrorAction SilentlyContinue)
   if($ainda.Count -gt 0) { return 'MATEI_MAS_PORTA_OCUPADA' }
   return 'MATO_PYTHON'
}

# ---------------------------------------------------------------- 5. ciclo
function Invoke-Ciclo {
   $agora  = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
   $sonda  = Get-EstadoGateway -p $Port -tok $token
   $acao   = 'NENHUMA'
   $extra  = ''
   $saida  = 0

   switch($sonda.Estado) {
      'OK' {
         $saida = 0
      }
      'VIVO' {
         # responde mas fora do contrato: nao se reinicia o que responde
         $acao  = 'NENHUMA'
         $extra = 'nota=' + $sonda.Nota
         $saida = 0
      }
      'TOKEN_RECUSADO' {
         # reiniciar nao cura credencial: o token vem do mesmo .env que o
         # gateway le. Fica registado com nome proprio para o operador.
         $acao  = 'NAO_REINICIO'
         $extra = 'nota=token_divergente_nao_cura_com_restart'
         $saida = 2
      }
      'MORTO' {
         $usados = Get-ReiniciosUltimaHora
         if($usados -ge $MaxReiniciosHora) {
            $acao  = 'REINICIO_BLOQUEADO'
            $extra = "nota=limite_de_${MaxReiniciosHora}_por_hora_atingido(usados=$usados)"
            $saida = 4
         } elseif(-not (Test-Path -LiteralPath $Substituto)) {
            $acao  = 'FALHOU'
            $extra = 'nota=gateway-substituto.ps1_ausente'
            $saida = 3
         } else {
            $morte = Stop-ListenerPython $Port
            if($morte -like 'NAO_MATO:*') {
               # porta ocupada por outro dono (terminal64, mt5-gateway.exe...):
               # nao se derruba o que nao se conhece
               $acao  = 'NAO_MATO'
               $extra = 'nota=porta_ocupada_por_' + ($morte -replace '^NAO_MATO:','')
               $saida = 3
            } else {
               $acao = 'REINICIO'
               # v1: NAO usar '& powershell -File ...' aqui. Medido em 30/11/2026:
               # o uvicorn arrancado pelo substituto HERDA o handle de saida do
               # processo pai, e o '&' fica a espera do fim do fluxo (nunca chega)
               # mesmo com o gateway ja a servir - o batimento travava e nunca
               # escrevia a linha no log. Trocado por Start-Process com
               # WaitForExit(ms): espera SO este processo, com teto, e a saida vai
               # para ficheiro (nao ha fluxo para o uvicorn segurar).
               $outSub = Join-Path $Proj 'gateway_heartbeat_substituto.out.txt'
               $errSub = Join-Path $Proj 'gateway_heartbeat_substituto.err.txt'
               $ps = $null
               try {
                  $ps = Start-Process -FilePath 'powershell.exe' `
                     -ArgumentList @('-NoProfile','-ExecutionPolicy','Bypass','-File',('"' + $Substituto + '"'),'-Porta',"$Port",'-Espera','45') `
                     -WindowStyle Hidden -PassThru `
                     -RedirectStandardOutput $outSub -RedirectStandardError $errSub
               } catch {
                  $acao  = 'REINICIO_FALHOU'
                  $extra = 'nota=start_process_falhou:' + $_.Exception.Message
                  $saida = 3
               }

               if($ps -ne $null) {
                  $saiu = $ps.WaitForExit(120000)
                  $texto = ''
                  if(Test-Path -LiteralPath $outSub) {
                     $texto = ((Get-Content -LiteralPath $outSub -Tail 3 -ErrorAction SilentlyContinue) -join ' ') -replace '\s+',' '
                  }
                  if($texto.Length -gt 200) { $texto = $texto.Substring(0,200) }
                  $extra = 'substituto=[' + $texto + '] kill=' + $morte

                  if(-not $saiu) {
                     $acao  = 'REINICIO_TIMEOUT'
                     $saida = 3
                  } else {
                     $depois = Get-EstadoGateway -p $Port -tok $token
                     if($depois.Estado -eq 'OK') { $saida = 0; $extra = $extra + ' depois=OK' }
                     else { $saida = 3; $acao = 'REINICIO_FALHOU'; $extra = $extra + ' depois=' + $depois.Estado }
                  }
               }
            }
         }
      }
   }

   # ------------------------------------------------ escrita: so quando muda
   $ultimo = Get-UltimoRegisto
   $mudou  = ($null -eq $ultimo) -or ($ultimo.Estado -ne $sonda.Estado)
   $hora   = ($null -eq $ultimo) -or ((Get-Date) - $ultimo.Quando).TotalSeconds -ge 3600
   $relevante = ($acao -ne 'NENHUMA')

   if($mudou -or $hora -or $relevante) {
      $linha = "$agora | PORTA=$Port | ESTADO=$($sonda.Estado) | HTTP=$($sonda.Http) | ACAO=$acao"
      if($extra) { $linha = $linha + ' | ' + $extra }
      Write-Log $linha
   }

   # saida para consola (a tarefa agendada nao mostra, mas -Laco e manual);
   # Write-Host e nao Write-Output, para o valor de retorno continuar a ser o
   # codigo de saida inteiro e nunca um array
   Write-Host "$agora PORTA=$Port ESTADO=$($sonda.Estado) HTTP=$($sonda.Http) ACAO=$acao $extra"
   return [int]$saida
}

# ---------------------------------------------------------------- 6. modo
if($Laco) {
   while($true) {
      $null = Invoke-Ciclo
      Start-Sleep -Seconds $IntervaloSeg
   }
}

$rc = Invoke-Ciclo
exit $rc