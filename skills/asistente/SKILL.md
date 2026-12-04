---
name: asistente
description: Control real del escritorio Windows y del navegador desde un agente. Abrir aplicaciones nativas, interactuar por UI Automation o por clic, verificar con capturas y exponer el agente al celular. Usar cuando la tarea requiere tocar el sistema operativo, no solo archivos.
---

# ASISTENTE: MANOS EN EL ESCRITORIO

## Principio

Un agente que dice "listo" sin evidencia produce confianza falsa. Aquí toda acción sobre el sistema termina en una verificación visible: captura, salida de consola o estado consultado.

"Funciona" no vale. "Aquí está la captura" sí.

## Orden de preferencia

Siempre de arriba hacia abajo. Bajar de nivel es aceptar más fragilidad.

1. **API o CLI oficial.** Estable, sin interfaz. Si existe, es la respuesta.
2. **DOM del navegador.** Selectores reales, no coordenadas.
3. **UI Automation.** Árbol de accesibilidad: nombres de controles, no posiciones.
4. **Píxeles.** Captura + coordenadas + teclado simulado. Último recurso.

Automatizar por píxeles cuando había DOM es un error de criterio, no de herramienta.

## Aplicaciones WebView2: el caso especial

WhatsApp Desktop, Teams, Slack, Spotify, Discord, Notion y compañía envuelven una web en WebView2 y **no exponen árbol de accesibilidad**. La UI Automation devuelve vacío.

Para estas aplicaciones hay que ir por píxeles:

1. Traer la ventana al frente.
2. Capturar.
3. Leer la captura y decidir coordenadas.
4. Hacer clic o pegar.
5. Capturar otra vez para verificar.

Los scripts de `examples/windows/` hacen los pasos 1, 2 y 4.

## Recetas

### Encontrar la ventana

```powershell
Get-Process | Where-Object { $_.MainWindowHandle -ne 0 } |
  Select-Object ProcessName, MainWindowTitle
```

Si la ventana está minimizada, `MainWindowHandle` puede seguir existiendo pero no es capturable: hay que restaurarla primero.

### Capturar y verificar

```powershell
powershell -File examples\windows\shot.ps1 -ProcessName WhatsApp.Root
```

Devuelve la ruta del PNG. Leer esa imagen antes de afirmar que algo funcionó.

### Clic y pegado

```powershell
powershell -File examples\windows\click.ps1 -ProcessName WhatsApp.Root -X 400 -Y 620 -Text "mensaje" -Enter
```

Las coordenadas son **relativas a la ventana**, no a la pantalla. Pegar con `Ctrl+V` es más confiable que simular tecla por tecla, sobre todo con acentos y emojis.

### Escribir sin teclado físico

Poner el texto en el portapapeles y pegar. `SendKeys` se rompe con caracteres especiales; el portapapeles no.

## Navegador real

Preferir siempre el DOM:

- Navegar, leer el contenido, buscar por texto o selector.
- Actuar sobre elementos por referencia, no por coordenadas.
- Capturar solo para verificar el resultado visual.

Las capturas sirven como evidencia, no como método de navegación.

## Acceso desde el celular

Patrón que funciona cuando la app oficial no es compatible (Android viejo, por ejemplo):

1. El agente corre en el PC y sirve una interfaz web.
2. Un túnel expone esa interfaz con HTTPS.
3. Autenticación por contraseña en la propia interfaz.
4. El celular abre la URL en el navegador.

Dos advertencias que cuestan horas si se descubren tarde:

- Los **enlaces de emparejamiento son de un solo uso**. Una vista previa de WhatsApp o recargar la página los consume. Si el enlace "expira en segundos", casi siempre fue eso.
- Una contraseña larga generada automáticamente es imposible de teclear en un celular. Preferir una corta y memorable, y evaluar el riesgo después.

## Reglas de seguridad

**Confirmar antes de:**

- Enviar dinero o ejecutar pagos.
- Publicar en nombre del usuario (redes, correo, mensajes a terceros).
- Borrar archivos o datos que no se crearon en esta sesión.
- Cambiar contraseñas, permisos o configuraciones de seguridad.

**Nunca:**

- Guardar credenciales, tokens o claves en archivos del proyecto.
- Repetir un intento fallido más de dos veces: cambiar de estrategia.
- Dejar abiertas las ventanas o pestañas que se abrieron para una prueba.
- Afirmar que una acción funcionó sin haberla verificado.

## Fracasos típicos

- Decir "no está instalado" sin revisar comandos, skills, plugins y `PATH`. Estaba instalado.
- Culpar a la elección del usuario antes de revisar el entorno: versión del sistema, permisos, ventana minimizada, app equivocada.
- Automatizar por píxeles una interfaz que tenía DOM.
- Verificar con la memoria de lo que se hizo en vez de con una captura nueva.

## Cierre

Al terminar: cerrar lo que se abrió, dejar el portapapeles limpio si tenía datos sensibles, y reportar qué se verificó y con qué evidencia.
