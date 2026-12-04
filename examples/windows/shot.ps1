# Captura una ventana de Windows y guarda un PNG.
#
# Uso:
#   powershell -File shot.ps1 -ProcessName WhatsApp.Root
#   powershell -File shot.ps1 -ProcessName chrome -OutFile C:\temp\chrome.png
#
# Devuelve la ruta del PNG generado. Lee esa imagen antes de afirmar
# que una accion funciono.

param(
    [Parameter(Mandatory = $true)][string]$ProcessName,
    [string]$OutFile
)

Add-Type -AssemblyName System.Drawing

if (-not ("Win32Window" -as [type])) {
    Add-Type @"
using System;
using System.Runtime.InteropServices;
public class Win32Window {
    [StructLayout(LayoutKind.Sequential)]
    public struct RECT { public int Left, Top, Right, Bottom; }

    [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr hWnd, out RECT rect);
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr hWnd);
    [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);
    [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr hWnd);
}
"@
}

function Find-TargetWindow {
    param([string]$Name)

    $procs = Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 }

    $byName = $procs | Where-Object { $_.ProcessName -like "*$Name*" } | Select-Object -First 1
    if ($byName) { return $byName }

    $byTitle = $procs | Where-Object { $_.MainWindowTitle -like "*$Name*" } | Select-Object -First 1
    if ($byTitle) { return $byTitle }

    return $null
}

$proc = Find-TargetWindow -Name $ProcessName
if (-not $proc) {
    Write-Error "No hay ninguna ventana visible para '$ProcessName'."
    exit 1
}

$hwnd = $proc.MainWindowHandle

if ([Win32Window]::IsIconic($hwnd)) {
    [void][Win32Window]::ShowWindow($hwnd, 9)   # SW_RESTORE
    Start-Sleep -Milliseconds 400
}

[void][Win32Window]::SetForegroundWindow($hwnd)
Start-Sleep -Milliseconds 350

$rect = New-Object Win32Window+RECT
if (-not [Win32Window]::GetWindowRect($hwnd, [ref]$rect)) {
    Write-Error "No se pudo obtener el rectangulo de la ventana."
    exit 1
}

$width = $rect.Right - $rect.Left
$height = $rect.Bottom - $rect.Top
if ($width -le 0 -or $height -le 0) {
    Write-Error "La ventana tiene tamano invalido ($width x $height). Probablemente esta minimizada."
    exit 1
}

if (-not $OutFile) {
    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $dir = Join-Path $env:TEMP "opencode-shots"
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null }
    $OutFile = Join-Path $dir "$($proc.ProcessName)-$stamp.png"
}

$bmp = New-Object System.Drawing.Bitmap $width, $height
$gfx = [System.Drawing.Graphics]::FromImage($bmp)
$gfx.CopyFromScreen($rect.Left, $rect.Top, 0, 0, $bmp.Size)
$gfx.Dispose()
$bmp.Save($OutFile, [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()

Write-Output $OutFile
