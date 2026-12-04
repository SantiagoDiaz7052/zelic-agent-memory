# Hace clic en una ventana de Windows en coordenadas RELATIVAS a la ventana.
# Opcionalmente pega texto desde el portapapeles y pulsa Enter.
#
# Uso:
#   powershell -File click.ps1 -ProcessName WhatsApp.Root -X 400 -Y 620
#   powershell -File click.ps1 -ProcessName WhatsApp.Root -X 400 -Y 620 -Text "hola" -Enter
#
# Pegar con Ctrl+V es mas confiable que simular tecla por tecla:
# respeta acentos, emojis y textos largos.

param(
    [Parameter(Mandatory = $true)][string]$ProcessName,
    [Parameter(Mandatory = $true)][int]$X,
    [Parameter(Mandatory = $true)][int]$Y,
    [string]$Text,
    [switch]$Enter
)

Add-Type -AssemblyName System.Windows.Forms

if (-not ("Win32Input" -as [type])) {
    Add-Type @"
using System;
using System.Runtime.InteropServices;
public class Win32Input {
    [StructLayout(LayoutKind.Sequential)]
    public struct RECT { public int Left, Top, Right, Bottom; }

    [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr hWnd, out RECT rect);
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr hWnd);
    [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);
    [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr hWnd);
    [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
    [DllImport("user32.dll")] public static extern void mouse_event(uint flags, uint dx, uint dy, uint data, UIntPtr extra);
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

if ([Win32Input]::IsIconic($hwnd)) {
    [void][Win32Input]::ShowWindow($hwnd, 9)   # SW_RESTORE
    Start-Sleep -Milliseconds 400
}

[void][Win32Input]::SetForegroundWindow($hwnd)
Start-Sleep -Milliseconds 350

$rect = New-Object Win32Input+RECT
if (-not [Win32Input]::GetWindowRect($hwnd, [ref]$rect)) {
    Write-Error "No se pudo obtener el rectangulo de la ventana."
    exit 1
}

$absX = $rect.Left + $X
$absY = $rect.Top + $Y

[void][Win32Input]::SetCursorPos($absX, $absY)
Start-Sleep -Milliseconds 120

# 0x0002 = left down, 0x0004 = left up
[Win32Input]::mouse_event(0x0002, 0, 0, 0, [UIntPtr]::Zero)
Start-Sleep -Milliseconds 60
[Win32Input]::mouse_event(0x0004, 0, 0, 0, [UIntPtr]::Zero)
Start-Sleep -Milliseconds 200

if ($Text) {
    Set-Clipboard -Value $Text
    Start-Sleep -Milliseconds 200
    [System.Windows.Forms.SendKeys]::SendWait("^v")
    Start-Sleep -Milliseconds 300
}

if ($Enter) {
    [System.Windows.Forms.SendKeys]::SendWait("{ENTER}")
    Start-Sleep -Milliseconds 250
}

Write-Output "clic en ventana=$($proc.ProcessName) relativo=($X,$Y) absoluto=($absX,$absY) texto=$([bool]$Text) enter=$([bool]$Enter)"
