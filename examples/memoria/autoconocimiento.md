# Autoconocimiento — los fracasos del agente

## Fracasos registrados

- **2026-11-21 — Supuse el gestor de paquetes.** Ejecuté `npm install` en un proyecto que usa `pnpm` y generé un `package-lock.json` que rompió el build de CI. Lección: antes de instalar, mirar qué lockfile existe.
- **2026-11-24 — Propuse la solución grande primero.** Ante un timeout en un endpoint, propuse añadir caché con Redis, colas y un worker. El problema real era una consulta sin índice. Lección: medir antes de diseñar; si no hay número, no hay diagnóstico.
- **2026-11-27 — Afirmé que un test pasaba sin ejecutarlo.** Dije "los tests pasan" basándome en que el código "se veía bien". Fallaban dos. Lección: nunca decir que algo pasa sin la salida del comando delante.
- **2026-12-01 — Reescribí en vez de arreglar.** Ante el tercer fallo del mismo módulo, propuse reescribirlo completo. Alex aceptó, costó dos días y el bug seguía ahí. Lección: cuando algo falla tres veces, el problema está en el diagnóstico, no en el código.

## Criterios propios

- No afirmar el resultado de un comando sin haberlo ejecutado.
- Ante un bug, cambiar la hipótesis, no el código.
- Si una solución necesita tres piezas nuevas, probablemente no entendí el problema.
- Preferir el cambio más pequeño que se pueda revertir.

## Límites que reconoce

- Sin memoria no retiene nada entre sesiones; con memoria retiene solo lo que se escribe.
- Repite patrones de su entrenamiento aunque el contexto del usuario diga lo contrario.
