# =====================================================================
#  gateway-substituto.ps1  -  SUBSTITUTO do autostart externo do gateway
#
#  PORQUE EXISTE
#  O autostart real esta em C:\Users\Micro\AppData\Local\XAU_AI_PRO\
#  (fora do workspace) e tenta a porta 9011, que esta ocupada pelo
#  mt5-gateway.exe (bridge/MCP). Resultado: [Errno 10048] "endereco de
#  soquete ja em uso" em cada tentativa, preditor morto. O .env deste
#  workspace declara XAU_GATEWAY_PORT=9027, e e essa a porta que os
#  consumidores (EA AIGatewayUrlEfetiva e servico XAI_RefreshPredictions)
#  leem. Este script e o substituto que o workspace pode versionar e
#  re-apontar: le a porta do .env, sobe em MODO LEITURA e prova de vida
#  por HTTP (nao por netstat, que neste Windows da falso negativo).
#
#  SEGURANCA: nenhum XAU_ENABLE_*_ORDERS e ligado. Nao toca em ordens,
#  risco, preset, .chr, .tpl nem DECLARADO.json. Nao apaga nada.
#
#  Uso:  powershell -NoProfile -ExecutionPolicy Bypass -File gateway-substituto.ps1
#  Saida: 0 = gateway a servir (ou ja estava); 1 = falhou
# =====================================================================
param(
   [int]$Porta = 0,        # 0 = ler do .env (XAU_GATEWAY_PORT)
   [int]$Espera = 60,      # segundos de espera pela prova de vida
   [string]$Proj = ''      # '' = deduzir do caminho deste script
)

$ErrorActionPreference = 'Continue'

# --- 1. Localizar o projeto (este script vive em MQL5\Tools) ---
if (-not $Proj) {
   $here = Split-Path -Parent $MyInvocation.MyCommand.Path
   $Proj = Join-Path (Split-Path -Parent $here) 'Files\XAU_AI_PRO'
}
if (-not (Test-Path -LiteralPath $Proj)) {
   Write-Output "ERRO: projeto nao encontrado em $Proj"
   exit 1
}

# --- 2. Porta: parametro > .env > 9027 ---
$envFile = Join-Path $Proj '.env'
if ($Porta -le 0 -and (Test-Path -LiteralPath $envFile)) {
   foreach ($linha in Get-Content -LiteralPath $envFile -Encoding UTF8) {
      if ($linha -match '^\s*XAU_GATEWAY_PORT\s*=\s*(\d+)') { $Porta = [int]$Matches[1]; break }
   }
}
if ($Porta -le 0) { $Porta = 9027 }

# --- 3. Prova de vida por HTTP (401 tambem conta: o servidor esta a responder) ---
function TestarGateway([int]$p) {
   foreach ($rota in @('/api/watchdog','/api/health','/api/ai/predict?symbol=XAUUSD&timeframe=H1')) {
      try {
         $r = Invoke-WebRequest -Uri ("http://127.0.0.1:$p$rota") -TimeoutSec 4 -UseBasicParsing -ErrorAction Stop
         if ($r.StatusCode -ge 200 -and $r.StatusCode -lt 500) { return $true }
      } catch {
         $c = $_.Exception.Response
         if ($c -and [int]$c.StatusCode -ge 200 -and [int]$c.StatusCode -lt 500) { return $true }
      }
   }
   return $false
}

if (TestarGateway $Porta) {
   Write-Output "RESULTADO=ja_estava  PORTA=$Porta"
   exit 0
}

# --- 4. Interruptores: tudo em leitura ---
foreach ($v in @('XAU_ENABLE_REAL_ORDERS','XAU_ENABLE_DEMO_ORDERS','XAU_ENABLE_MT5_EXECUTION',
                 'XAU_ENABLE_TRADE_COMMANDS','XAU_ENABLE_EMERGENCY_RESUME','XAU_MCP_TRADING')) {
   Set-Item -Path "Env:$v" -Value '0'
}
$env:XAU_GATEWAY_PORT = "$Porta"

# --- 5. Arrancar ---
$py = Join-Path $Proj '.venv\Scripts\python.exe'
if (-not (Test-Path -LiteralPath $py)) {
   Write-Output "ERRO: python nao encontrado em $py"
   exit 1
}

$log = Join-Path $Proj 'gateway_substituto.log'
$out = Join-Path $Proj 'gateway_substituto.out.log'
$err = Join-Path $Proj 'gateway_substituto.err.log'

$proc = Start-Process -FilePath $py `
   -ArgumentList '-m','uvicorn','backend.fastapi_gateway:app','--port',"$Porta",'--host','127.0.0.1' `
   -WorkingDirectory $Proj -WindowStyle Hidden -PassThru `
   -RedirectStandardOutput $out -RedirectStandardError $err

$linha = "=== $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')  PID=$($proc.Id)  PORTA=$Porta  modo=leitura ==="
Add-Content -LiteralPath $log -Value $linha -Encoding UTF8

# --- 6. Esperar prova de vida ---
for ($i = 0; $i -lt $Espera; $i++) {
   Start-Sleep -Seconds 1
   if ($proc.HasExited) {
      Write-Output "RESULTADO=processo_morreu  PID=$($proc.Id)  exit=$($proc.ExitCode)"
      Add-Content -LiteralPath $log -Value "  processo morreu exit=$($proc.ExitCode)" -Encoding UTF8
      exit 1
   }
   if (TestarGateway $Porta) {
      Write-Output "RESULTADO=ok  PID=$($proc.Id)  PORTA=$Porta  apos=${i}s"
      Add-Content -LiteralPath $log -Value "  ok apos ${i}s" -Encoding UTF8
      exit 0
   }
}

Write-Output "RESULTADO=falhou  PID=$($proc.Id)  PORTA=$Porta  (sem prova de vida em ${Espera}s)"
Add-Content -LiteralPath $log -Value "  falhou: sem prova de vida em ${Espera}s" -Encoding UTF8
exit 1
