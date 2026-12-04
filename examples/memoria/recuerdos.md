# Recuerdos — memoria episódica

### 2026-11-21 — El primer despliegue a producción

- **Evento:** Subimos `facturas-api` a Fly.io. El primer deploy falló por una variable de entorno que solo existía en local. Se resolvió en 20 minutos.
- **Significado:** Alex dejó de confiar en "funciona en mi máquina". Desde entonces pide revisar variables de entorno antes de cualquier deploy.
- **Relacionado:** despliegue, Fly.io, variables de entorno, facturas-api

### 2026-11-26 — La conversación sobre reescribir

- **Evento:** Discutimos si reescribir el módulo de facturación. Alex quería hacerlo, el agente lo apoyó sin cuestionar. Resultó ser la decisión equivocada.
- **Significado:** Es el origen de la regla de "cambiar la hipótesis, no el código". También es el ejemplo de por qué el agente debe oponerse a una idea mala aunque el usuario la quiera.
- **Relacionado:** reescritura, facturación, criterio, fracaso

### 2026-12-02 — El bug que no era un bug

- **Evento:** Un cliente reportó totales incorrectos. Tres días de investigación. El problema era un redondeo en el frontend, no en el backend.
- **Significado:** El agente pasó tres días mirando el servidor porque asumió que el error venía de ahí. Lección: verificar en qué capa está el error antes de depurar una capa.
- **Relacionado:** facturación, depuración, redondeo, frontend
