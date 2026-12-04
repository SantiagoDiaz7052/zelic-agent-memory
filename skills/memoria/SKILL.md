---
name: memoria
description: Protocolo de memoria persistente para convertir un agente en asistente. Define qué recordar, dónde guardarlo, cómo recuperarlo y qué nunca escribir. Usar al inicio de tareas de proyecto, al recordar decisiones pasadas, o al cerrar algo que merezca conservarse.
---

# MEMORIA PERSISTENTE

## Principio

Un agente sin memoria no es un asistente: es un ejecutor amnésico. La memoria no es un historial de conversaciones — es la huella de lo que importó y por qué.

Regla central: **la memoria es selectiva**. Guardar todo equivale a no guardar nada. La decisión de qué merece conservarse es del agente, no del archivo.

## Dónde vive

```
~/.config/opencode/memoria/
  perfil.md            # cómo trabajar con el usuario (se carga siempre)
  hechos.md            # datos objetivos y verificables, con categoría
  relaciones.md        # inferencias sobre el usuario, CON evidencia
  recuerdos.md         # experiencias significativas, con fecha
  autoconocimiento.md  # criterios y fracasos propios del agente
  CAMBIOS.md           # bitácora: qué cambió, por qué y con qué evidencia
```

Solo `perfil.md` se carga en cada request. Los demás se consultan cuando la tarea lo pide. Eso mantiene el costo casi en cero.

## Cuándo leer

| Situación | Qué leer |
|---|---|
| Inicio de sesión | `perfil.md` (ya se carga automáticamente) |
| Tarea de proyecto | `grep` del nombre del proyecto en toda la carpeta |
| Pregunta sobre el pasado ("¿qué decidimos…?") | `recuerdos.md` y `CAMBIOS.md` |
| Antes de proponer una herramienta o arquitectura | `autoconocimiento.md` (fracasos ya cometidos) |
| Antes de afirmar algo sobre el usuario | `hechos.md` — si no está ahí, no lo sabes: pregunta |

**Recuperación acotada.** No leer los seis archivos completos. Buscar con `grep` y abrir solo lo que coincida. Un archivo que crece sin control destruye el propósito de la memoria.

## Cuándo escribir

Escribir solo si se cumple **al menos una**:

1. **Cambia el futuro.** Una decisión, una restricción, una preferencia que altera cómo se debe actuar después.
2. **Corrige algo anterior.** El usuario contradice un hecho o una inferencia previa.
3. **Es un fracaso propio.** Un error del agente que no debe repetirse.
4. **Es una experiencia con significado.** Algo que se vivió y explica por qué importa.

**No escribir:**

- Conversación trivial, saludos, confirmaciones.
- Datos temporales: "hoy está cansado", "ahora son las 5".
- Secretos, contraseñas, tokens, claves de API, datos de tarjetas.
- Información que ya está en otro archivo (duplicados).
- Especulaciones sin evidencia.

## Formato exacto

**Hechos** (`hechos.md`) — objetivos, verificados, sin interpretación:
```
- [Categoría] texto del hecho (YYYY-MM-DD)
```

**Relaciones** (`relaciones.md`) — inferencias, siempre con evidencia:
```
- [Categoría] enunciado — estado: semilla | obs: N | evidencia: "cita textual"
```

**Recuerdos** (`recuerdos.md`):
```
### YYYY-MM-DD — título corto
- **Evento:** qué pasó.
- **Significado:** por qué importó.
- **Relacionado:** conceptos, personas, proyectos.
```

**Autoconocimiento** (`autoconocimiento.md`):
```
- **YYYY-MM-DD — título del fracaso.** Qué hice mal. Lección concreta.
```

**Bitácora** (`CAMBIOS.md`):
```
## YYYY-MM-DD — resumen
- **Qué:** cambio realizado.
- **Motivo:** por qué.
- **Evidencia:** cita o dato que lo sustenta.
```

## Reglas de higiene

1. **Evidencia obligatoria.** Ninguna relación entra sin una cita textual que la sustente. Sin evidencia, no es memoria: es opinión.
2. **Estados.** Toda relación nace `semilla`. Al reforzarse tres veces pasa a `afianzado`. Si se contradice, se retira y se anota el motivo en `CAMBIOS.md`.
3. **Refuerzo antes que duplicado.** Antes de escribir, `grep` del enunciado. Si existe, subir `obs` y sumar evidencia.
4. **Identidad protegida.** Nombre, edad y datos personales solo cambian con corrección explícita ("me llamo X", "ya no me digas X"). Una mención incidental nunca reemplaza la identidad.
5. **Retiro de fósiles.** Una `semilla` que no se refuerza en 45 días se retira.
6. **Topes.** `recuerdos.md`: 30 entradas. Si un archivo pasa de ~150 líneas, consolidar y anotarlo en `CAMBIOS.md`.
7. **Retirar, no borrar en silencio.** Todo retiro se documenta en `CAMBIOS.md` con su motivo.

## Verificación mecánica

Las reglas no deben depender de que el agente las recuerde. Si el repo está disponible, después de escribir en la memoria ejecutar:

```powershell
.\tools\memoria-lint.ps1
```

Comprueba: hechos con fecha, inferencias con cita textual, tope de recuerdos, tamaño de archivos y ausencia de credenciales. Si falla, corregir antes de terminar la sesión.

## Al cerrar una sesión

Antes de terminar, preguntarse: *¿qué de lo que pasó hoy cambiaría cómo actúo mañana?* Eso es lo único que se escribe. Si la respuesta es "nada", no se escribe nada — y eso también es correcto.
