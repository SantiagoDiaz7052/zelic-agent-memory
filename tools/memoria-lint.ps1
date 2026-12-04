#Requires -Version 5.1
<#
.SYNOPSIS
    Validates a memory folder against the protocol rules.

.DESCRIPTION
    Checks that the memory files follow the format the skill requires, so the
    rules do not depend on the agent remembering them.

    Checks:
      1. The six files exist.
      2. Every fact in hechos.md ends with a date (YYYY-MM-DD).
      3. Every inference in relaciones.md has a state and a verbatim quote.
      4. recuerdos.md has at most 30 entries.
      5. No file exceeds 150 lines.
      6. No secrets (tokens, passwords, API keys).

.PARAMETER Path
    Memory folder. Default: %USERPROFILE%\.config\opencode\memoria

.EXAMPLE
    .\memoria-lint.ps1

.EXAMPLE
    .\memoria-lint.ps1 -Path .\examples\memoria
#>
[CmdletBinding()]
param(
    [string]$Path = (Join-Path $env:USERPROFILE ".config\opencode\memoria")
)

$ErrorActionPreference = "Stop"

$errors = 0
$warns = 0

function Fail { param([string]$File, [string]$Message)
    Write-Host "  [error] $File : $Message" -ForegroundColor Red
    $script:errors++
}
function Warn { param([string]$File, [string]$Message)
    Write-Host "  [warn]  $File : $Message" -ForegroundColor Yellow
    $script:warns++
}
function Pass { param([string]$Message)
    Write-Host "  [ok]    $Message" -ForegroundColor Green
}

Write-Host ""
Write-Host "memoria-lint" -ForegroundColor White
Write-Host "path: $Path"
Write-Host ""

if (-not (Test-Path $Path)) {
    Write-Host "ERROR: memory folder not found: $Path" -ForegroundColor Red
    exit 2
}

# --- 1. Required files ------------------------------------------------------

$required = @("perfil.md", "hechos.md", "relaciones.md", "recuerdos.md", "autoconocimiento.md", "CAMBIOS.md")
$missing = @()
foreach ($f in $required) {
    if (-not (Test-Path (Join-Path $Path $f))) { $missing += $f }
}
if ($missing.Count -gt 0) {
    foreach ($f in $missing) { Fail $f "file is missing" }
}
else {
    Pass "all six files present"
}

# --- 2. Facts have dates ----------------------------------------------------

$hechosFile = Join-Path $Path "hechos.md"
if (Test-Path $hechosFile) {
    $n = 0
    $badDate = 0
    foreach ($line in Get-Content $hechosFile -Encoding UTF8) {
        if ($line -notmatch '^\s*-\s+\[') { continue }
        $n++
        if ($line -notmatch '\(\d{4}-\d{2}-\d{2}\)\s*$') {
            $badDate++
            Fail "hechos.md" "fact without a trailing date: $($line.Trim())"
        }
    }
    if ($n -eq 0) { Warn "hechos.md" "no facts yet" }
    elseif ($badDate -eq 0) { Pass "$n facts, all with dates" }
    else { Warn "hechos.md" "$badDate of $n facts without a date" }
}

# --- 3. Inferences have evidence --------------------------------------------

$relFile = Join-Path $Path "relaciones.md"
if (Test-Path $relFile) {
    $n = 0
    $badState = 0
    $badEvidence = 0
    foreach ($line in Get-Content $relFile -Encoding UTF8) {
        if ($line -notmatch '^\s*-\s+\[') { continue }
        $n++

        if ($line -notmatch 'estado:\s*(semilla|afianzado)') {
            $badState++
            Fail "relaciones.md" "inference without a valid state: $($line.Trim())"
        }

        $m = [regex]::Match($line, 'evidencia:\s*"([^"]*)"')
        if (-not $m.Success -or $m.Groups[1].Value.Trim().Length -lt 3) {
            $badEvidence++
            Fail "relaciones.md" "inference without a verbatim quote: $($line.Trim())"
        }
    }
    if ($n -eq 0) { Warn "relaciones.md" "no inferences yet" }
    elseif ($badState -eq 0 -and $badEvidence -eq 0) { Pass "$n inferences, all with state and evidence" }
}

# --- 4. Recuerdos cap -------------------------------------------------------

$recFile = Join-Path $Path "recuerdos.md"
if (Test-Path $recFile) {
    $count = (Select-String -Path $recFile -Pattern '^### ' | Measure-Object).Count
    if ($count -gt 30) {
        Fail "recuerdos.md" "$count entries, cap is 30. Consolidate and log it in CAMBIOS.md"
    }
    else {
        Pass "$count memories (cap 30)"
    }
}

# --- 5. File size -----------------------------------------------------------

foreach ($f in $required) {
    $full = Join-Path $Path $f
    if (-not (Test-Path $full)) { continue }
    $lines = (Get-Content $full -Encoding UTF8).Count
    if ($lines -gt 150) {
        Warn $f "$lines lines, consolidate above 150"
    }
}

# --- 6. No secrets ----------------------------------------------------------

$secretPatterns = @(
    'ghp_[A-Za-z0-9]{20,}',
    'github_pat_[A-Za-z0-9_]{20,}',
    'sk-[A-Za-z0-9]{20,}',
    'AKIA[0-9A-Z]{16}',
    'xox[baprs]-[A-Za-z0-9-]{10,}',
    '(?i)(password|passwd|secret|api[_-]?key|token)\s*[:=]\s*\S{6,}'
)
$secretHits = 0
foreach ($f in $required) {
    $full = Join-Path $Path $f
    if (-not (Test-Path $full)) { continue }
    $content = Get-Content $full -Raw -Encoding UTF8
    if (-not $content) { continue }
    foreach ($p in $secretPatterns) {
        if ($content -match $p) {
            $secretHits++
            Fail $f "possible secret matching /$p/ - memory files must never hold credentials"
        }
    }
}
if ($secretHits -eq 0) { Pass "no secrets detected" }

# --- Summary ----------------------------------------------------------------

Write-Host ""
if ($errors -gt 0) {
    Write-Host "$errors error(s), $warns warning(s)" -ForegroundColor Red
    Write-Host ""
    exit 1
}
elseif ($warns -gt 0) {
    Write-Host "0 errors, $warns warning(s)" -ForegroundColor Yellow
    Write-Host ""
    exit 0
}
else {
    Write-Host "Memory folder is valid." -ForegroundColor Green
    Write-Host ""
    exit 0
}
