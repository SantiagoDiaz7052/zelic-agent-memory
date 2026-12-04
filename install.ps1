#Requires -Version 5.1
<#
.SYNOPSIS
    Installs the memoria and asistente skills into an OpenCode config folder.

.DESCRIPTION
    Copies the skills, creates the memory folder from templates, and wires the
    memory into opencode.jsonc (instructions) and AGENTS.md.

    Every file it modifies is backed up first. Running it twice is safe.

.PARAMETER ConfigRoot
    OpenCode config folder. Default: %USERPROFILE%\.config\opencode

.PARAMETER Force
    Overwrite existing skills and memory files (they are backed up first).

.PARAMETER SkipWiring
    Only copy files. Do not touch opencode.jsonc or AGENTS.md.

.EXAMPLE
    .\install.ps1

.EXAMPLE
    .\install.ps1 -Force
#>
[CmdletBinding()]
param(
    [string]$ConfigRoot = (Join-Path $env:USERPROFILE ".config\opencode"),
    [switch]$Force,
    [switch]$SkipWiring
)

$ErrorActionPreference = "Stop"

function Write-Step { param([string]$Message) Write-Host "  $Message" }
function Write-Ok   { param([string]$Message) Write-Host "  [ok]   $Message" -ForegroundColor Green }
function Write-Warn { param([string]$Message) Write-Host "  [warn] $Message" -ForegroundColor Yellow }
function Write-Info { param([string]$Message) Write-Host "  [info] $Message" -ForegroundColor Cyan }

function Backup-Existing {
    param([string]$Path)
    if (-not (Test-Path $Path)) { return $null }
    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $bak = "$Path.bak-$stamp"
    Copy-Item -Path $Path -Destination $bak -Recurse -Force
    return $bak
}

$repoRoot = $PSScriptRoot
if (-not $repoRoot) { $repoRoot = (Get-Location).Path }

Write-Host ""
Write-Host "zelic-agent-memory installer" -ForegroundColor White
Write-Host "config: $ConfigRoot"
Write-Host ""

# --- 1. Sources -------------------------------------------------------------

$skillSources = @("memoria")
if ($env:OS -eq "Windows_NT") { $skillSources += "asistente" }

foreach ($s in $skillSources) {
    $src = Join-Path $repoRoot "skills\$s"
    if (-not (Test-Path (Join-Path $src "SKILL.md"))) {
        Write-Host "ERROR: skill source not found: $src" -ForegroundColor Red
        Write-Host "Run this script from the repository root." -ForegroundColor Red
        exit 1
    }
}

$templateDir = Join-Path $repoRoot "templates"
if (-not (Test-Path $templateDir)) {
    Write-Host "ERROR: templates folder not found: $templateDir" -ForegroundColor Red
    exit 1
}

# --- 2. Skills --------------------------------------------------------------

Write-Host "Skills"

$skillsDir = Join-Path $ConfigRoot "skills"
if (-not (Test-Path $skillsDir)) { New-Item -ItemType Directory -Path $skillsDir -Force | Out-Null }

foreach ($s in $skillSources) {
    $src = Join-Path $repoRoot "skills\$s"
    $dst = Join-Path $skillsDir $s

    if (Test-Path $dst) {
        if (-not $Force) {
            Write-Warn "$s already installed, skipped (use -Force to replace)"
            continue
        }
        $bak = Backup-Existing -Path $dst
        if ($bak) { Write-Info "$s backed up to $([System.IO.Path]::GetFileName($bak))" }
        Remove-Item -Path $dst -Recurse -Force
    }

    Copy-Item -Path $src -Destination $dst -Recurse -Force
    Write-Ok "$s -> $dst"
}

if ($env:OS -ne "Windows_NT") {
    Write-Info "asistente skipped: it is Windows-only"
}

# --- 3. Memory files --------------------------------------------------------

Write-Host ""
Write-Host "Memory files"

$memDir = Join-Path $ConfigRoot "memoria"
if (-not (Test-Path $memDir)) { New-Item -ItemType Directory -Path $memDir -Force | Out-Null }

$memFiles = @("perfil.md", "hechos.md", "relaciones.md", "recuerdos.md", "autoconocimiento.md", "CAMBIOS.md")

foreach ($f in $memFiles) {
    $src = Join-Path $templateDir $f
    $dst = Join-Path $memDir $f

    if (Test-Path $dst) {
        if (-not $Force) {
            Write-Warn "$f already exists, kept (your data is safe)"
            continue
        }
        $bak = Backup-Existing -Path $dst
        if ($bak) { Write-Info "$f backed up to $([System.IO.Path]::GetFileName($bak))" }
    }

    Copy-Item -Path $src -Destination $dst -Force
    Write-Ok "$f"
}

# --- 4. Wiring --------------------------------------------------------------

if ($SkipWiring) {
    Write-Host ""
    Write-Warn "wiring skipped (-SkipWiring)"
}
else {
    $homeSlash = $env:USERPROFILE.Replace("\", "/")
    $memSlash = $memDir.Replace("\", "/")
    if ($memSlash.StartsWith($homeSlash)) { $memSlash = "~" + $memSlash.Substring($homeSlash.Length) }
    $instructionPath = "$memSlash/perfil.md"

    # 4a. opencode.jsonc -> instructions
    Write-Host ""
    Write-Host "Config"

    $configFile = Join-Path $ConfigRoot "opencode.jsonc"
    if (-not (Test-Path $configFile)) {
        $configFile = Join-Path $ConfigRoot "opencode.json"
    }

    if (-not (Test-Path $configFile)) {
        Write-Warn "no opencode.jsonc found, add this line by hand to your instructions array:"
        Write-Host "        `"$instructionPath`"" -ForegroundColor Cyan
    }
    else {
        $raw = Get-Content -Path $configFile -Raw -Encoding UTF8

        if ($raw.Contains($instructionPath)) {
            Write-Ok "perfil.md already wired in $([System.IO.Path]::GetFileName($configFile))"
        }
        else {
            $pattern = '("instructions"\s*:\s*\[)'
            if ($raw -notmatch $pattern) {
                Write-Warn "no instructions array in $([System.IO.Path]::GetFileName($configFile))"
                Write-Host "        add `"$instructionPath`" manually" -ForegroundColor Cyan
            }
            else {
                $bak = Backup-Existing -Path $configFile
                $newRaw = [regex]::Replace($raw, $pattern, "`$1`r`n    `"$instructionPath`",", 1)
                Set-Content -Path $configFile -Value $newRaw -Encoding UTF8 -NoNewline

                $check = Get-Content -Path $configFile -Raw -Encoding UTF8
                if (-not $check.Contains($instructionPath)) {
                    Copy-Item -Path $bak -Destination $configFile -Force
                    Write-Warn "could not wire $([System.IO.Path]::GetFileName($configFile)), restored backup"
                    Write-Host "        add `"$instructionPath`" manually" -ForegroundColor Cyan
                }
                else {
                    Write-Ok "perfil.md wired into $([System.IO.Path]::GetFileName($configFile))"
                }
            }
        }
    }

    # 4b. AGENTS.md -> memory rules
    $agentsFile = Join-Path $ConfigRoot "AGENTS.md"
    $blockFile = Join-Path $templateDir "AGENTS-memoria.md"
    $block = Get-Content -Path $blockFile -Raw -Encoding UTF8

    if (-not (Test-Path $agentsFile)) {
        $bak = $null
        Set-Content -Path $agentsFile -Value $block -Encoding UTF8
        Write-Ok "AGENTS.md created with the memory rules"
    }
    else {
        $agentsRaw = Get-Content -Path $agentsFile -Raw -Encoding UTF8
        if ($agentsRaw.Contains("## Memoria persistente")) {
            Write-Ok "AGENTS.md already has the memory rules"
        }
        else {
            $bak = Backup-Existing -Path $agentsFile
            $combined = $agentsRaw.TrimEnd() + "`r`n`r`n" + $block
            Set-Content -Path $agentsFile -Value $combined -Encoding UTF8
            Write-Ok "memory rules appended to AGENTS.md"
        }
    }
}

# --- 5. Done ----------------------------------------------------------------

Write-Host ""
Write-Host "Done." -ForegroundColor Green
Write-Host ""
Write-Host "Next:"
Write-Host "  1. Open $memDir\perfil.md and fill in who you are."
Write-Host "  2. Restart OpenCode so it reloads the config."
Write-Host "  3. Work normally. The agent writes memory when something changes the future."
Write-Host ""
Write-Host "Cost per request: about 500 tokens (perfil.md only)."
Write-Host "The other five files cost nothing until the agent greps them."
Write-Host ""
