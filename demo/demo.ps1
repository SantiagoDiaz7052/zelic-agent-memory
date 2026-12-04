#Requires -Version 5.1
<#
.SYNOPSIS
    20-second demo: shows the linter enforcing the memory rules.

.DESCRIPTION
    Copies the example memory folder to a temp directory, validates it, then
    injects three realistic violations and validates again. Nothing outside the
    temp directory is touched.
#>
[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"

$repoRoot = $PSScriptRoot
if (-not $repoRoot) { $repoRoot = (Get-Location).Path }
$repoRoot = Split-Path $repoRoot -Parent

$lint = Join-Path $repoRoot "tools\memoria-lint.ps1"
$sample = Join-Path $repoRoot "examples\memoria"

if (-not (Test-Path $lint)) { Write-Host "ERROR: tools\memoria-lint.ps1 not found" -ForegroundColor Red; exit 1 }
if (-not (Test-Path $sample)) { Write-Host "ERROR: examples\memoria not found" -ForegroundColor Red; exit 1 }

$work = Join-Path $env:TEMP ("memoria-demo-" + [Guid]::NewGuid().ToString("N").Substring(0, 8))
Copy-Item -Path $sample -Destination $work -Recurse -Force

Write-Host ""
Write-Host "==========================================================" -ForegroundColor DarkGray
Write-Host " PART 1 - A healthy memory folder" -ForegroundColor White
Write-Host "==========================================================" -ForegroundColor DarkGray
& $lint -Path $work

Write-Host ""
Write-Host "==========================================================" -ForegroundColor DarkGray
Write-Host " PART 2 - Now inject three realistic mistakes" -ForegroundColor White
Write-Host "==========================================================" -ForegroundColor DarkGray
Write-Host ""
Write-Host "  + an inference with no quote behind it"
Write-Host "  + a fact with no date"
Write-Host "  + a credential pasted into a memory file"
Write-Host ""

Add-Content -Path (Join-Path $work "relaciones.md") -Value '- [Criterio] Prefiere Rust para todo. - estado: semilla | obs: 1 | evidencia: ""'
Add-Content -Path (Join-Path $work "hechos.md") -Value '- [Hardware] Cambio a un portatil nuevo'
Add-Content -Path (Join-Path $work "hechos.md") -Value '- [Entorno] Token de prueba: ghp_1a2b3c4d5e6f7g8h9i0jKLMNOP'

Write-Host "==========================================================" -ForegroundColor DarkGray
Write-Host " PART 3 - The linter catches all three" -ForegroundColor White
Write-Host "==========================================================" -ForegroundColor DarkGray
& $lint -Path $work
$code = $LASTEXITCODE

Remove-Item -Path $work -Recurse -Force

Write-Host ""
Write-Host "Exit code: $code (1 = violations found, which is the point)" -ForegroundColor Cyan
Write-Host ""
Write-Host "The agent is not trusted to follow the rules from memory." -ForegroundColor White
Write-Host "The rules are checked by a script." -ForegroundColor White
Write-Host ""
