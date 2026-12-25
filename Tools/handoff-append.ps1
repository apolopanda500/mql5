<#
   handoff-append.ps1 - append verificado ao HANDOFF (ou a outro log de texto).

   Contrato acordado com o dono (tres condicoes):
     1) lock consultivo FAIL-OPEN: tenta obter o lock, espera no maximo -LockTimeoutSec
        e, se nao conseguir, escreve mesmo assim. Nunca perde a evidencia por causa do lock.
     2) somente append: FileMode::Append. Nunca sobrescreve, nunca trunca, nunca reescreve o passado.
     3) UTF-8 sem BOM. ASCII por convencao do HANDOFF: recusa por omissao; -PermitirNaoAscii abre.

   Verificacao: marcador unico e checado ANTES de escrever (bloco duplicado nunca entra)
   e reconfirmado DEPOIS (exactamente 1 ocorrencia); alem disso tamanho novo =
   tamanho anterior + bytes anexados e cauda do ficheiro igual ao bloco anexado.

   Exit codes:
     0  escrito e verificado
     1  erro de escrita / ficheiro inacessivel / parametros invalidos
     2  verificacao de tamanho ou de cauda falhou
     6  recusado: o texto contem caracteres nao-ASCII
     7  o marcador ja existia no ficheiro (nada escrito) ou nao ficou unico apos a escrita
     8  o marcador aparece mais de uma vez no TEXTO de entrada (nada escrito)
#>
[CmdletBinding()]
param(
   [string]$Text = '',
   [string]$TextFile = '',
   [string]$Path = 'C:\Users\Micro\AppData\Roaming\MetaQuotes\Terminal\D0E8209F77C8CF37AD8BF550E51FF075\MQL5\Tools\HANDOFF.md',
   [string]$Marcador = '',
   [int]$LockTimeoutSec = 10,
   [switch]$PermitirNaoAscii,
   [switch]$SemLock
)

$ErrorActionPreference = 'Stop'
$nl          = [System.Environment]::NewLine
$enc         = New-Object System.Text.UTF8Encoding($false, $true)   # sem BOM
$lockStream  = $null

if (($Text -eq '') -and ($TextFile -eq '')) {
   Write-Output 'ERRO=parametros: precisa de -Text ou -TextFile'
   exit 1
}

if ($TextFile -ne '') {
   if (-not [System.IO.File]::Exists($TextFile)) {
      Write-Output ('ERRO=textfile_inexistente ' + $TextFile)
      exit 1
   }
   $Text = [System.IO.File]::ReadAllText($TextFile, $enc)
}

$Text = $Text.TrimEnd([char]13, [char]10)
if ($Text -eq '') {
   Write-Output 'ERRO=texto_vazio'
   exit 1
}

if (-not $PermitirNaoAscii) {
   $mau = [regex]::Match($Text, '[^\x09\x0A\x0D\x20-\x7E]')
   if ($mau.Success) {
      Write-Output ('RECUSADO=nao_ascii codepoint=U+' + ('{0:X4}' -f [int][char]$mau.Value))
      exit 6
   }
}

if (-not [System.IO.File]::Exists($Path)) {
   Write-Output ('ERRO=destino_inexistente ' + $Path)
   exit 1
}

# ---- 1) lock consultivo (fail-open) -------------------------------------------------
$lockEstado = 'sem_lock'
if (-not $SemLock) {
   $lockPath = $Path + '.lock'
   $relogio  = [System.Diagnostics.Stopwatch]::StartNew()
   while ($relogio.Elapsed.TotalSeconds -lt $LockTimeoutSec) {
      try {
         $lockStream = [System.IO.File]::Open($lockPath,
            [System.IO.FileMode]::OpenOrCreate,
            [System.IO.FileAccess]::ReadWrite,
            [System.IO.FileShare]::None)
         break
      }
      catch {
         Start-Sleep -Milliseconds 250
      }
   }
   if ($null -ne $lockStream) { $lockEstado = 'obtido' } else { $lockEstado = 'fail_open' }
}

try {
   # ---- 2) marcador unico verificado ANTES de escrever ------------------------------
   $antes = ([System.IO.FileInfo]::new($Path)).Length
   if (($Marcador -ne '') -and ($antes -gt 0)) {
      $ja = [System.IO.File]::ReadAllText($Path, $enc)
      $nJa = ([regex]::Matches($ja, [regex]::Escape($Marcador))).Count
      if ($nJa -ne 0) {
         Write-Output ('FALHA=marcador_ja_existe=' + $nJa + ' NADA_ESCRITO=1 marcador=' + $Marcador)
         exit 7
      }
      $ja = $null
   }

   # ---- 2b) o marcador tem de aparecer UMA vez no texto de ENTRADA (ALFA 01/12 13:24) --
   # Sem esta guarda o append era feito e a contagem so era verificada DEPOIS: um texto
   # com o marcador repetido era escrito, o script saia com 7 e o chamador repetia o append.
   # MEDIDO em 01/12/2026 13:21: o HANDOFF foi de 172311 para 175653 B com o bloco das 13:21
   # (marcador no titulo E na frase de abertura) e a repeticao deixou DUAS copias do bloco.
   if ($Marcador -ne '') {
      $nNoTexto = ([regex]::Matches($Text, [regex]::Escape($Marcador))).Count
      if ($nNoTexto -ne 1) {
         Write-Output ('FALHA=marcador_no_texto=' + $nNoTexto + ' NADA_ESCRITO=1 marcador=' + $Marcador)
         exit 8
      }
   }

   # ---- 3) prefixo: garantir terminacao de linha ------------------------------------
   $prefixo = ''
   $caudaOk = $true
   try {
      $fr = [System.IO.File]::Open($Path, [System.IO.FileMode]::Open,
         [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
      $antes = $fr.Length
      if ($antes -gt 0) {
         $fr.Position = $antes - 1
         if ($fr.ReadByte() -ne 10) { $prefixo = $nl }
      }
      $fr.Close()
   }
   catch {
      $caudaOk = $false
      Write-Output ('AVISO=cauda_nao_lida ' + $_.Exception.Message)
   }
   if (-not $caudaOk) { $prefixo = $nl + $nl }

   $bloco = $prefixo + $Text + $nl
   $data  = $enc.GetBytes($bloco)

   # ---- 4) append puro --------------------------------------------------------------
   $tentativa = 0
   while ($true) {
      $tentativa++
      try {
         $fw = [System.IO.File]::Open($Path, [System.IO.FileMode]::Append,
            [System.IO.FileAccess]::Write, [System.IO.FileShare]::ReadWrite)
         $antes = $fw.Length
         $fw.Write($data, 0, $data.Length)
         $fw.Flush()
         $fw.Close()
         break
      }
      catch {
         if ($tentativa -ge 3) {
            Write-Output ('ERRO=escrita ' + $_.Exception.Message)
            exit 1
         }
         Start-Sleep -Milliseconds 300
      }
   }

   # ---- 5) verificacao pos-escrita ---------------------------------------------------
   $fv = [System.IO.File]::Open($Path, [System.IO.FileMode]::Open,
      [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
   $depois = $fv.Length
   $lidos  = 0
   $iguais = $true
   if ($depois -ge $data.Length) {
      $cauda = New-Object byte[] $data.Length
      $fv.Position = $depois - $data.Length
      $lidos = $fv.Read($cauda, 0, $cauda.Length)
      for ($i = 0; $i -lt $data.Length; $i++) {
         if ($cauda[$i] -ne $data[$i]) { $iguais = $false; break }
      }
   }
   $fv.Close()

   if (($depois -ne ($antes + $data.Length)) -or (-not $iguais) -or ($lidos -ne $data.Length)) {
      Write-Output ('FALHA=verificacao antes=' + $antes + ' anexados=' + $data.Length + ' depois=' + $depois + ' cauda_igual=' + $iguais + ' lidos=' + $lidos)
      exit 2
   }

   $nMarc = 'n/a'
   if ($Marcador -ne '') {
      $todo = [System.IO.File]::ReadAllText($Path, $enc)
      $nMarc = ([regex]::Matches($todo, [regex]::Escape($Marcador))).Count
      if ($nMarc -ne 1) {
         Write-Output ('FALHA=marcador_ocorrencias=' + $nMarc + ' marcador=' + $Marcador)
         exit 7
      }
   }

   Write-Output ('OK_APPEND=1 ANTES_B=' + $antes + ' ANEXADOS_B=' + $data.Length + ' DEPOIS_B=' + $depois + ' LOCK=' + $lockEstado + ' MARCADOR_OCORRENCIAS=' + $nMarc + ' PATH=' + $Path)
   exit 0
}
finally {
   if ($null -ne $lockStream) {
      $lockStream.Close()
      $lockStream.Dispose()
   }
}
