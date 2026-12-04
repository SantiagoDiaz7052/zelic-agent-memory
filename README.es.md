# zelic-agent-memory

**Tu agente olvida todo entre sesiones. Esto lo arregla con archivos, no con una base de datos.**

Dos skills, cero dependencias, cero costo:

- **`memoria`** — memoria persistente que cita su evidencia
- **`asistente`** — manos en el escritorio de Windows: apps nativas, capturas, verificación

> La mayoría de sistemas de memoria guardan todo. Este se niega a guardar nada sin evidencia.

## El problema

Cada sesión empieza en cero. Vuelves a explicar tu entorno. El agente te recomienda una herramienta que ya descartaste la semana pasada. Te pregunta el sistema operativo por tercera vez.

La respuesta habitual es una base de datos vectorial, un modelo de embeddings y quince herramientas MCP inyectadas en cada request. Eso funciona para un corpus de miles de notas. Es absurdo para los 50 hechos que de verdad cambian cómo se comporta un agente.

Aquí va al revés: **seis archivos Markdown y una convención escrita.** Puedes leer cada recuerdo. Puedes editarlo. Puedes borrarlo. Y puedes auditar por qué el agente cree lo que cree.

## Demo — salida real, no un montaje

Tomado tal cual de la máquina del autor, 2026-12-04. El agente arranca una sesión sin historial.

**Sesión 1** — el usuario menciona un dato de hardware. El agente lo escribe:

```bash
$ grep "Teléfono" ~/.config/opencode/memoria/hechos.md
- [Hardware] Teléfono: Xiaomi Redmi Note 8, Android 10 máximo oficial (2026-12-04)
```

**Sesión 2** — sesión nueva, contexto vacío:

```
> ¿qué celular tengo?
  grep memoria/hechos.md
  → Xiaomi Redmi Note 8, Android 10 (2026-12-04)
```

Sin volver a explicar. Sin adivinar. La respuesta lleva su fecha, así que se puede verificar.

**Sesión 3** — el usuario pregunta si instalar un MCP de memoria:

```
> ¿instalamos un MCP para memoria?
  grep memoria/autoconocimiento.md
  → 2026-12-04 - Recomendé complejidad innecesaria.
    Propuse revisar sistemas MCP cuando archivos y una skill
    ya resolvían la necesidad real.
    Lección: medir el problema antes de buscar la herramienta.
```

Ese segundo caso es la parte que casi nadie implementa: **el agente citándose su propio error pasado.**

Los sistemas de memoria guardan hechos sobre el usuario. Muy pocos guardan los fracasos del agente. Un sistema que solo recuerda lo que sabe repetirá sin problema lo que hizo mal.

## Qué contiene

| Skill | Qué resuelve | Dónde corre |
|---|---|---|
| **`memoria`** | Retener decisiones, hechos, inferencias con evidencia y los fracasos del agente entre sesiones | Cualquier harness, cualquier SO |
| **`asistente`** | Manejar apps nativas, verificar con capturas, exponer el agente al celular | Windows (PowerShell + UI Automation) |

Separadas a propósito. Quien quiere memoria no necesita automatización de Windows, y quien quiere controlar apps no necesita un protocolo de memoria. Una skill, un trabajo.

## Instalación

```powershell
git clone https://github.com/SantiagoDiaz7052/zelic-agent-memory.git
cd zelic-agent-memory
.\install.ps1
```

El instalador:

1. Copia `memoria` (y `asistente` en Windows) a tu carpeta de skills de OpenCode.
2. Crea los seis archivos de memoria desde `templates/`, sin sobrescribir tus datos.
3. Añade `perfil.md` al array `instructions` de `opencode.jsonc`.
4. Añade las reglas de memoria a `AGENTS.md`.

Todo archivo que toca queda respaldado antes. Ejecutarlo dos veces es seguro: la segunda no cambia nada.

```
.\install.ps1 -Force        # reemplaza skills y archivos existentes (con respaldo)
.\install.ps1 -SkipWiring   # solo copia archivos, no toca tu configuración
```

Después abre `~/.config/opencode/memoria/perfil.md` y escribe quién eres. Ese es el archivo que se carga en cada request.

## Cómo funciona

| Archivo | Contiene | Costo por request |
|---|---|---|
| `perfil.md` | Cómo trabajar contigo | **~500 tokens, siempre** |
| `hechos.md` | Datos objetivos y verificables | 0 hasta que se busca |
| `relaciones.md` | Inferencias sobre ti, con citas | 0 hasta que se busca |
| `recuerdos.md` | Experiencias significativas | 0 hasta que se busca |
| `autoconocimiento.md` | Los fracasos del agente | 0 hasta que se busca |
| `CAMBIOS.md` | Bitácora: qué cambió y por qué | 0 hasta que se busca |

Costo fijo total: unos 500 tokens por request. Compáralo con un servidor MCP que inyecta una docena de definiciones de herramientas en cada mensaje.

## Las cinco reglas

Son lo que convierte esto en memoria y no en ficción:

1. **Evidencia obligatoria.** Ninguna inferencia sobre el usuario entra sin una cita textual que la sustente. Sin evidencia no es memoria: es opinión.
2. **La confianza tiene estados.** Toda inferencia nace `semilla`. Tres refuerzos y pasa a `afianzado`. Si se contradice, se retira y se registra el motivo.
3. **Los fósiles se retiran.** Una semilla que nadie refuerza en 45 días se borra. Una memoria que solo crece se vuelve un basurero.
4. **La identidad está protegida.** Tu nombre y tus datos personales cambian solo con corrección explícita ("me llamo X", "ya no me digas X"). Una mención incidental nunca sobrescribe la identidad.
5. **Los fracasos se registran.** El agente anota sus propios errores, con la lección. Esta es la regla que de verdad cambia el comportamiento.

## Cuándo esta herramienta no sirve

Siendo honesto:

- **Tienes miles de notas y necesitas búsqueda semántica.** Usa [basic-memory](https://github.com/basicmachines-co/basic-memory). Indexa Markdown con embeddings y grafo de conocimiento. Esto no hace búsqueda semántica: hace `grep`.
- **Necesitas memoria multiusuario para producción.** Usa [mem0](https://github.com/mem0ai/mem0) o Zep. Esto es de un solo usuario y una sola máquina.
- **Quieres cero configuración y una interfaz gráfica.** Esto son archivos Markdown y un script de PowerShell.

Este proyecto es para el caso que todos los demás optimizan hasta desaparecer: **pocos hechos que deben ser correctos, con la capacidad de auditar por qué el agente cree en ellos.**

## Origen: Zelic

El protocolo no se inventó para un README. Se portó desde **Zelic**, un proyecto personal de asistente con arquitectura de memoria propia, funcionando desde hace meses.

→ **[zelic.onrender.com](https://zelic.onrender.com/)** — demo gratis. Puede tardar ~50 segundos en despertar, y habla español.

Zelic guarda cuatro almacenes separados en SQLite — `hechos`, `relaciones`, `perfil`, `recuerdos` — más una bitácora de cada cambio. Su pipeline tiene cinco etapas: *interpretar → relacionar → consolidar → reevaluar → utilizar*. Y lo importante: la decisión de qué merece recordarse es de su capa de conciencia, no del módulo de almacenamiento.

| Portado | No portado |
|---|---|
| Evidencia obligatoria en cada inferencia | SQLite y el pipeline de cinco etapas |
| Estados `semilla` / `afianzado` con refuerzo | La conciencia que decide en tiempo real |
| Retiro de fósiles por antigüedad | Embeddings y búsqueda vectorial |
| Identidad protegida contra menciones incidentales | Sincronización con Supabase |
| Recuperación acotada con topes | Interfaz y voz |

La versión de este repo es deliberadamente más simple: archivos Markdown y una convención escrita. Funciona en cualquier harness porque no depende de Zelic para nada.

Si esto te sirve, lo que vale la pena mirar es Zelic.

## Requisitos

- **`memoria`** — cualquier SO. Nada más que un editor de texto y un agente que lea archivos.
- **`asistente`** — Windows 10/11, PowerShell 5.1+. Usa UI Automation y captura de pantalla. Sin instalaciones ni dependencias.
- **El instalador** — PowerShell 5.1+. Hecho para OpenCode; la estructura de la carpeta de skills es lo único específico de OpenCode.

## English

[Read this in English](README.md).

## Licencia

MIT. Ver [LICENSE](LICENSE).
