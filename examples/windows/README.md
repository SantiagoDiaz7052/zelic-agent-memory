# Ejemplos para Windows

Dos scripts de PowerShell sin dependencias externas. Funcionan en Windows 10 y 11 con el PowerShell que ya viene instalado.

| Script | Qué hace |
|---|---|
| `shot.ps1` | Captura una ventana y guarda un PNG. Devuelve la ruta. |
| `click.ps1` | Clic en coordenadas relativas a la ventana, con pegado de texto opcional. |

## Flujo típico

```powershell
# 1. Ver qué ventanas hay
Get-Process | Where-Object { $_.MainWindowHandle -ne 0 } |
  Select-Object ProcessName, MainWindowTitle

# 2. Capturar
powershell -File shot.ps1 -ProcessName WhatsApp.Root
# -> C:\Users\...\Temp\opencode-shots\WhatsApp.Root-20261204-174800.png

# 3. Leer la captura, decidir coordenadas, actuar
powershell -File click.ps1 -ProcessName WhatsApp.Root -X 400 -Y 620 -Text "mensaje" -Enter

# 4. Capturar de nuevo para verificar
powershell -File shot.ps1 -ProcessName WhatsApp.Root
```

## Por qué coordenadas relativas

La ventana puede moverse entre ejecuciones. Las coordenadas absolutas de pantalla dejan de servir; las relativas a la ventana siguen apuntando al mismo control.

## Por qué pegar en vez de escribir

`SendKeys` con texto directo se rompe con acentos, emojis y caracteres especiales. Poner el texto en el portapapeles y pegar con `Ctrl+V` es más confiable, aunque deja el texto en el portapapeles: si era sensible, limpiarlo al terminar.

## Límites

- Requiere que la ventana exista y esté visible. Una ventana minimizada se restaura, pero una ventana en otro escritorio virtual no.
- Si hay escalado de pantalla distinto al 100%, las coordenadas de `GetWindowRect` siguen siendo correctas para `SetCursorPos`; el problema aparece al mezclar APIs con DPI awareness distinto.
- No funciona en sesiones sin escritorio interactivo (servicios, SSH sin sesión gráfica).
