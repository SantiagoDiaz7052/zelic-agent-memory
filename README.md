# zelic-memoria-asistente

Dos skills para convertir un agente de código en un asistente que recuerda y que actúa.

Nacieron de un problema concreto: cada sesión nueva empezaba desde cero, y el agente solo sabía tocar archivos. Ahora recuerda lo que importó y puede operar el escritorio.

## Las dos skills

| Skill | Qué resuelve | Dónde funciona |
|---|---|---|
| **`memoria`** | Retener decisiones, hechos, inferencias con evidencia y fracasos propios entre sesiones. Sin base de datos, sin dependencias. | Cualquier harness, cualquier SO |
| **`asistente`** | Abrir aplicaciones nativas, interactuar con ellas, verificar con capturas y exponer el agente al celular. | Windows (PowerShell + UI Automation) |

Se mantienen separadas a propósito. Alguien que quiere memoria no necesita automatización de Windows, y alguien que quiere controlar apps no necesita un protocolo de memoria. Una skill, un trabajo.

## Origen: Zelic

El protocolo de memoria no salió de una idea bonita. Sale de **Zelic**, un proyecto personal de asistente con arquitectura de memoria propia que ya lleva meses en desarrollo.

Zelic guarda cuatro almacenes separados en SQLite — `hechos`, `relaciones`, `perfil`, `recuerdos` — y una bitácora de cada cambio. Su pipeline es de cinco etapas: *interpretar → relacionar → consolidar → reevaluar → utilizar*. Y la decisión de qué merece recordarse la toma su capa de conciencia, no el módulo de almacenamiento.

De ahí se portaron las reglas, no el código:

| Portado | No portado |
|---|---|
| Evidencia obligatoria en cada inferencia | SQLite y el pipeline de cinco etapas |
| Estados `semilla` / `afianzado` con refuerzo | La conciencia que decide en tiempo real |
| Retiro de fósiles por antigüedad | Embeddings y búsqueda vectorial |
| Identidad protegida contra menciones incidentales | Sincronización con Supabase |
| Recuperación acotada por topes | Interfaz y voz |

La versión de este repo es deliberadamente más simple: archivos Markdown y una convención escrita. Funciona en cualquier harness porque no depende de Zelic para nada.

## Instalación

Copia cada carpeta a la carpeta de skills de tu agente:

```powershell
Copy-Item -Recurse skills\memoria   "$env:USERPROFILE\.config\opencode\skills\"
Copy-Item -Recurse skills\asistente "$env:USERPROFILE\.config\opencode\skills\"
```

Y crea la carpeta de memoria con los seis archivos descritos en `skills/memoria/SKILL.md`.

Añade una línea a tu `AGENTS.md` para que el agente sepa que existen:

```markdown
- La memoria vive en `~/.config/opencode/memoria/`. La skill `memoria` define el protocolo.
- Para operar el escritorio, usa la skill `asistente`.
```

## La idea detrás de `memoria`

La memoria no es un historial de conversaciones. Es la huella de lo que importó y por qué.

Cinco reglas que hacen la diferencia:

1. **Evidencia obligatoria.** Ninguna inferencia sobre el usuario entra sin una cita textual que la sustente. Sin evidencia no es memoria: es opinión.
2. **Estados de confianza.** Toda inferencia nace `semilla`; al reforzarse tres veces pasa a `afianzado`.
3. **Retiro de fósiles.** Una semilla que nadie vuelve a observar en 45 días se retira.
4. **Identidad protegida.** El nombre y los datos personales solo cambian con corrección explícita. Una mención incidental nunca reemplaza la identidad.
5. **Memoria de fracasos.** El agente registra sus propios errores. Un agente que no anota lo que hizo mal lo repite.

## La idea detrás de `asistente`

Un agente que dice "listo" sin evidencia genera confianza falsa. Aquí toda acción sobre el sistema termina en una verificación visible: captura, salida de consola o estado consultado.

Incluye:

- Orden de preferencia de herramientas (API > DOM > UI Automation > píxeles).
- Cómo tratar aplicaciones WebView2, que no exponen árbol de accesibilidad.
- Scripts listos en `examples/windows/` para capturar una ventana y hacer clic/pegar por coordenadas.
- Cómo exponer el agente al celular por túnel con contraseña.
- Reglas de seguridad para acciones irreversibles.

## Advertencia honesta

`asistente` es específica de **Windows**. Es plomería útil, no innovación portable. En Linux o macOS los comandos no aplican.

`memoria` sí es portable: son archivos Markdown y una convención.

## Licencia

MIT. Ver `LICENSE`.
