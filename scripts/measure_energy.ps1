<#
.SYNOPSIS
  Ripete la misura energetica di EnergiBridge sulla campagna indicata.

.DESCRIPTION
  Prima registra la misura di riposo, poi per ogni run avvia EnergiBridge (un campione
  ogni 200 ms), attende l'avvio del generatore, lancia JMeter per la durata di carico e
  chiude la registrazione: il margine copre avvio e chiusura. I JTL restano fuori dal
  versionamento, servono solo a controllare la run.

.PARAMETER Campaign
  Campagna di destinazione: baseline o sse-improvements.

.PARAMETER EnergiBridge
  Percorso di energibridge.exe; se omesso usa $env:ENERGIBRIDGE.

.PARAMETER Jmeter
  Percorso di jmeter.bat; se omesso usa $env:JMETER_HOME\bin\jmeter.bat.

.PARAMETER Runs
  Numero di run di carico (default 5, come nella campagna).

.PARAMETER LoadSeconds
  Durata del carico in secondi (default 60).

.PARAMETER MarginSeconds
  Margine aggiunto alla registrazione per avvio e chiusura (default 12).

.PARAMETER DryRun
  Stampa i comandi senza eseguirli.

.EXAMPLE
  $env:ENERGIBRIDGE = 'C:\tools\energibridge.exe'
  .\scripts\measure_energy.ps1 -Campaign baseline
#>
[CmdletBinding()]
param(
  [Parameter(Mandatory = $true)]
  [ValidateSet('baseline', 'sse-improvements')]
  [string]$Campaign,

  [string]$EnergiBridge,
  [string]$Jmeter,
  [int]$Runs = 5,
  [int]$LoadSeconds = 60,
  [int]$MarginSeconds = 12,
  [switch]$DryRun
)

$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$riposo = 60           # secondi di misura a sistema fermo
$attesaAvvio = 10      # secondi fra l'avvio di EnergiBridge e JMeter
$massimo = $LoadSeconds + $MarginSeconds

$jmx = Join-Path $root 'jmeter\load_testing_2.jmx'
$outDir = Join-Path $root ("sse-reports\$Campaign\energibridge")

if (-not (Test-Path -LiteralPath $jmx)) {
  throw "Piano non trovato: $jmx"
}
if (-not (Test-Path -LiteralPath $outDir)) {
  throw "Cartella di destinazione assente: $outDir"
}
if (-not $EnergiBridge) {
  if ($env:ENERGIBRIDGE) {
    $EnergiBridge = $env:ENERGIBRIDGE
  } else {
    throw 'Imposta ENERGIBRIDGE oppure passa -EnergiBridge con il percorso di energibridge.exe.'
  }
}
if (-not $Jmeter) {
  if ($env:JMETER_HOME) {
    $Jmeter = Join-Path $env:JMETER_HOME 'bin\jmeter.bat'
  } else {
    throw 'Imposta JMETER_HOME oppure passa -Jmeter con il percorso di jmeter.bat.'
  }
}
if (-not $DryRun) {
  if (-not (Test-Path -LiteralPath $EnergiBridge)) { throw "energibridge.exe non trovato: $EnergiBridge" }
  if (-not (Test-Path -LiteralPath $Jmeter)) { throw "jmeter.bat non trovato: $Jmeter" }
}

Write-Host "Campagna: $Campaign  ->  $outDir"
Write-Host "Run: $Runs x $LoadSeconds s (registrazione $massimo s) + $riposo s di riposo"

# --- misura di riposo -------------------------------------------------------
$idle = Join-Path $outDir ('energy-idle-' + (Get-Date -Format 'yyyy-MM-dd_HH-mm-ss') + '.csv')
if ($DryRun) {
  Write-Host "[dry-run] $EnergiBridge -o $idle -m $riposo"
} else {
  & $EnergiBridge '-o' $idle '-m' $riposo
  if ($LASTEXITCODE -ne 0) { throw "EnergiBridge (riposo) e' uscito con codice $LASTEXITCODE" }
}

# --- run di carico ----------------------------------------------------------
for ($i = 1; $i -le $Runs; $i++) {
  $stamp = Get-Date -Format 'yyyy-MM-dd_HH-mm-ss'
  $csv = Join-Path $outDir ('energy-backend-' + $stamp + '.csv')
  # Due run nello stesso secondo (run fallita subito) non devono sovrascriversi.
  if (-not $DryRun -and (Test-Path -LiteralPath $csv)) {
    $csv = Join-Path $outDir ('energy-backend-' + $stamp + '-run' + $i + '.csv')
  }
  $jtl = Join-Path $outDir ('run_' + $i + '.jtl')

  Write-Host "Run $i/$Runs"
  if ($DryRun) {
    Write-Host "[dry-run] $EnergiBridge -o $csv -m $massimo"
    Write-Host "[dry-run] attesa $attesaAvvio s"
    Write-Host "[dry-run] $Jmeter -n -t $jmx -Jduration=$LoadSeconds -l $jtl"
    continue
  }

  $proc = Start-Process -FilePath $EnergiBridge -ArgumentList ('-o "' + $csv + '" -m ' + $massimo) -PassThru -NoNewWindow
  Start-Sleep -Seconds $attesaAvvio

  Push-Location (Join-Path $root 'jmeter')
  try {
    & $Jmeter '-n' '-t' $jmx ('-Jduration=' + $LoadSeconds) '-l' $jtl
  } finally {
    Pop-Location
  }
  if ($LASTEXITCODE -ne 0) { throw "JMeter (run $i) e' uscito con codice $LASTEXITCODE" }

  Wait-Process -Id $proc.Id -ErrorAction SilentlyContinue
  Write-Host "  CSV: $csv"
  Write-Host "  JTL: $jtl (non versionato)"
}

Write-Host ''
Write-Host "Fatto. L'energia e' il delta di CPU_ENERGY fra prima e ultima riga di ogni CSV."
