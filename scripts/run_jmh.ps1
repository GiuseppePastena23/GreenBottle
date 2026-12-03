<#
.SYNOPSIS
  Compila ed esegue i microbenchmark JMH, salvando l'output grezzo.

.DESCRIPTION
  I benchmark vivono in src/benchmarks/java e si compilano solo con il profilo
  benchmarks. Lo script costruisce il jar dedicato e lancia JMH, scrivendo stdout e
  stderr nel file indicato (per default raw_output.txt della campagna improvements).

.PARAMETER Output
  File di destinazione dell'output grezzo.

.PARAMETER List
  Passa -l a JMH per elencare i benchmark senza eseguirli.

.PARAMETER DryRun
  Stampa i comandi senza eseguirli.

.EXAMPLE
  .\scripts\run_jmh.ps1
#>
[CmdletBinding()]
param(
  [string]$Output,
  [switch]$List,
  [switch]$DryRun
)

$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
if (-not $Output) {
  $Output = Join-Path $root 'sse-reports\sse-improvements\jmh\raw_output.txt'
}

$mvn = Join-Path $root 'mvnw.cmd'
$jar = Join-Path $root 'target\greenbottle-0.0.1-SNAPSHOT-benchmarks.jar'
$build = @('clean', 'package', '-Pbenchmarks', '-DskipTests')
$java = @('-Djmh.ignoreLock=true', '-jar', $jar)
if ($List) { $java += '-l' }

Write-Host "Output: $Output"

if ($DryRun) {
  Write-Host ('[dry-run] ' + $mvn + ' ' + ($build -join ' '))
  Write-Host ('[dry-run] java ' + ($java -join ' '))
  return
}

& $mvn @build
if ($LASTEXITCODE -ne 0) { throw "Maven e' uscito con codice $LASTEXITCODE" }
if (-not (Test-Path -LiteralPath $jar)) { throw "Jar dei benchmark non trovato: $jar" }

if ($List) {
  & java @java
  if ($LASTEXITCODE -ne 0) { throw "JMH e' uscito con codice $LASTEXITCODE" }
  return
}

New-Item -ItemType Directory -Path (Split-Path -Parent $Output) -Force | Out-Null
& java @java 2>&1 | Set-Content -Path $Output -Encoding UTF8
if ($LASTEXITCODE -ne 0) { throw "JMH e' uscito con codice $LASTEXITCODE" }
Write-Host "Fatto: $Output"
