# CAMBIOS — bitácora de la memoria

## 2026-11-20 — Creación del sistema

- **Qué:** Se creó la carpeta de memoria con los seis archivos.
- **Motivo:** Cada sesión empezaba con el agente preguntando el sistema operativo y el gestor de paquetes.
- **Evidencia:** Tres sesiones seguidas con la misma pregunta.

## 2026-11-22 — Retiro de una inferencia

- **Qué:** Se retiró `[Método] Prefiere TypeScript sobre JavaScript — estado: semilla | obs: 1`.
- **Motivo:** La evidencia era una sola frase ("mejor en TS, ¿no?") en un contexto donde no había elegido. Después escribió dos servicios en JavaScript puro.
- **Evidencia:** "en este no, es un script de 200 líneas, no vale la pena"

## 2026-11-27 — Refuerzo de una relación

- **Qué:** `[Riesgo] Posponer las pruebas` pasó de `semilla` (obs: 1) a `afianzado` (obs: 3).
- **Motivo:** Tercera vez que el mismo patrón aparece con evidencia distinta.
- **Evidencia:** "las pruebas las hago al final"; "ya sé que está mal, pero primero que funcione"; "el test lo escribo cuando el cliente se queje"

## 2026-11-28 — Corrección de un hecho

- **Qué:** El proyecto pasó de llamarse "invoice-app" a "facturas".
- **Motivo:** El agente inventó el nombre a partir del dominio en inglés.
- **Evidencia:** Corrección explícita: "se llama facturas, no invoice-app"
- **Nota:** El agente había escrito el nombre inventado en `hechos.md` sin que el usuario lo dijera. Violación de la regla de evidencia.

## 2026-12-03 — Retiro de un fósil

- **Qué:** Se retiró `[Método] Prefiere reuniones por la mañana — estado: semilla | obs: 1`.
- **Motivo:** 45 días sin refuerzo. Además, la memoria no debe guardar preferencias de calendario: no cambian cómo actúa el agente.
- **Evidencia:** Ninguna nueva observación desde 2026-10-19.
