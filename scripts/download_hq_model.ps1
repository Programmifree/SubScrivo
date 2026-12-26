<#
    download_hq_model.ps1 - Scarica il modello opzionale "Alta qualita'"
    (Cohere Transcribe 2.0, GGUF Q8_0, 2,35 GB) in models\gguf\.

    SubScrivo resta un programma offline: questo script e' l'UNICO punto
    che usa Internet, e solo quando l'utente lo avvia (direttamente, con
    Scarica-Alta-Qualita.cmd, o dal menu Strumenti dell'app, che chiede conferma).

    * Sorgente: huggingface.co/handy-computer/cohere-transcribe-2.0-gguf,
      fissata a una revisione precisa (stesso file per tutti).
    * Il download avviene in un file .part: se si interrompe, rilanciando lo
      script riprende da dove si era fermato.
    * Al termine verifica dimensione e SHA-256; solo allora il file viene
      rinominato e diventa visibile all'app.

    Licenza del modello: Apache-2.0 (Cohere Labs; conversione GGUF handy-computer).
#>

param(
    [string]$Root = (Split-Path -Parent $PSScriptRoot)
)

$ErrorActionPreference = 'Stop'

$FileName = 'cohere-transcribe-2.0-Q8_0.gguf'
$Revision = 'c5ee570b152bafdede71a08da15a10526d889209'
$Url = "https://huggingface.co/handy-computer/cohere-transcribe-2.0-gguf/resolve/$Revision/$FileName"
$Size = 2352361856
$Sha256 = '5541edf296d1c2eac72aa299d653ad750dc1161c8986e1a3df560c3f1507d9ca'

$dir = Join-Path $Root 'models\gguf'
$target = Join-Path $dir $FileName
$part = "$target.part"

function Write-Ok($msg) { Write-Host $msg -ForegroundColor Green }
function Write-Err($msg) { Write-Host $msg -ForegroundColor Red }

Write-Host ''
Write-Host '  SubScrivo - Modello "Alta qualita''" (Cohere Transcribe 2.0)' -ForegroundColor Cyan
Write-Host '  -----------------------------------------------------------'
Write-Host '  Dimensione: 2,35 GB   Licenza: Apache-2.0'
Write-Host "  Destinazione: $target"
Write-Host ''

if (Test-Path -LiteralPath $target) {
    if ((Get-Item -LiteralPath $target).Length -eq $Size) {
        Write-Ok '  Il modello e'' gia'' installato. Niente da fare.'
        exit 0
    }
    Write-Host '  File esistente incompleto o diverso: lo riscarico.'
    Move-Item -LiteralPath $target -Destination $part -Force
}

New-Item -ItemType Directory -Force -Path $dir | Out-Null

# Spazio libero (serve la dimensione del file, meno quanto gia' scaricato).
$already = 0
if (Test-Path -LiteralPath $part) { $already = (Get-Item -LiteralPath $part).Length }
if ($already -gt $Size) {
    Remove-Item -LiteralPath $part -Force
    $already = 0
}
try {
    $drive = (Get-Item -LiteralPath $dir).PSDrive
    $free = (Get-PSDrive -Name $drive.Name).Free
    if ($free -lt ($Size - $already + 100MB)) {
        Write-Err ("  Spazio insufficiente su {0}: servono circa {1:N1} GB liberi." -f $drive.Name, (($Size - $already) / 1GB))
        exit 1
    }
} catch { }

if ($already -gt 0) {
    Write-Host ("  Riprendo il download da {0:N0} MB..." -f ($already / 1MB))
}

$curl = Join-Path $env:SystemRoot 'System32\curl.exe'
if (Test-Path -LiteralPath $curl) {
    # -C - riprende un download interrotto; --fail esce con errore su HTTP 4xx/5xx.
    & $curl -L --fail --retry 5 --retry-delay 5 -C - -o $part $Url
    if ($LASTEXITCODE -ne 0) {
        Write-Err "  Download non riuscito (curl, codice $LASTEXITCODE)."
        Write-Host '  Controlla la connessione e rilancia lo script: ripartira'' da dove si e'' fermato.'
        exit 1
    }
} else {
    Write-Host '  curl.exe non disponibile: uso il trasferimento di Windows (BITS).'
    Import-Module BitsTransfer
    if (Test-Path -LiteralPath $part) { Remove-Item -LiteralPath $part -Force }
    Start-BitsTransfer -Source $Url -Destination $part -DisplayName 'SubScrivo - modello Alta qualita'''
}

Write-Host ''
Write-Host '  Verifica dell''integrita'' del file (puo'' richiedere un minuto)...'
$len = (Get-Item -LiteralPath $part).Length
if ($len -ne $Size) {
    Write-Err ("  Dimensione inattesa: {0:N0} byte invece di {1:N0}." -f $len, $Size)
    Write-Host '  Rilancia lo script per completare il download.'
    exit 1
}
$hash = (Get-FileHash -LiteralPath $part -Algorithm SHA256).Hash.ToLowerInvariant()
if ($hash -ne $Sha256) {
    Write-Err '  Checksum SHA-256 non corrispondente: il file e'' danneggiato e viene eliminato.'
    Remove-Item -LiteralPath $part -Force
    Write-Host '  Rilancia lo script per riscaricarlo.'
    exit 1
}

Move-Item -LiteralPath $part -Destination $target -Force
Write-Host ''
Write-Ok '  Fatto! Il modello "Alta qualita''" e'' installato.'
Write-Host '  In SubScrivo sceglilo dal menu "Modello" (non serve riavviare).'
exit 0
