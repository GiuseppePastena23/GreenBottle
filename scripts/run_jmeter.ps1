<#
.SYNOPSIS
  Esegue uno scenario JMeter della campagna SSE e genera il report HTML.

.DESCRIPTION
  Lancia JMeter in modalita' non grafica dalla cartella jmeter/ (il CSV Data Set usa
  un percorso relativo), scrive il JTL accanto ai risultati e genera la dashboard con
  -e -o. Il JTL non e' versionato: serve a produrre statistics.json e report/.

.PARAMETER Scenario
  Piano da eseguire: load_test, soak_test, spike_test, stress_test.

.PARAMETER Campaign
  Campagna di destinazione: baseline o sse-improvements.

.PARAMETER Jmeter
  Percorso di jmeter.bat; se omesso usa $env:JMETER_HOME\bin\jmeter.bat.

.PARAMETER DryRun
  Stampa il comando senza eseguirlo.

.EXAMPLE
  .\scripts\run_jmeter.ps1 -Scenario load_test -Campaign baseline
#>
[CmdletBinding()]
param(
  [Parameter(Mandatory = $true)]
  [ValidateSet('load_test', 'soak_test', 'spike_test', 'stress_test')]
  [string]$Scenario,

  [Parameter(Mandatory = $true)]
  [ValidateSet('baseline', 'sse-improvements')]
  [string]$Campaign,

  [string]$Jmeter,
  [switch]$DryRun
)

$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot

# I nomi dei piani non derivano dal nome dello scenario: load_test -> load_testing_2.jmx.
$piani = @{
  load_test   = 'load_testing_2.jmx'
  soak_test   = 'soak_testing_2.jmx'
  spike_test  = 'spike_testing_2.jmx'
  stress_test = 'stress_testing_2.jmx'
}
$jmx = Join-Path $root ('jmeter\' + $piani[$Scenario])
$outDir = Join-Path $root ("sse-reports\$Campaign\jmeter\$Scenario")
$report = Join-Path $outDir 'report'
$jtl = Join-Path $outDir 'results.jtl'

if (-not (Test-Path -LiteralPath $jmx)) {
  throw "Piano non trovato: $jmx"
}
if (-not $Jmeter) {
  if ($env:JMETER_HOME) {
    $Jmeter = Join-Path $env:JMETER_HOME 'bin\jmeter.bat'
  } else {
    throw 'Imposta JMETER_HOME oppure passa -Jmeter con il percorso di jmeter.bat.'
  }
}
if (-not (Test-Path -LiteralPath $Jmeter)) {
  throw "jmeter.bat non trovato: $Jmeter"
}

$argomenti = @('-n', '-t', $jmx, '-l', $jtl, '-e', '-o', $report)

Write-Host "Piano : $jmx"
Write-Host "JTL   : $jtl (non versionato)"
Write-Host "Report: $report"

if (Test-Path -LiteralPath $report) {
  if ($DryRun) {
    Write-Host "[dry-run] rimuoverei $report (JMeter non sovrascrive una dashboard esistente)"
  } else {
    Remove-Item -LiteralPath $report -Recurse -Force
  }
}

if ($DryRun) {
  Write-Host ('[dry-run] ' + $Jmeter + ' ' + ($argomenti -join ' '))
  return
}

Push-Location (Join-Path $root 'jmeter')
try {
  & $Jmeter @argomenti
} finally {
  Pop-Location
}

if ($LASTEXITCODE -ne 0) {
  throw "JMeter e' uscito con codice $LASTEXITCODE"
}
Write-Host ('Fatto. Dashboard: ' + (Join-Path $report 'index.html'))
