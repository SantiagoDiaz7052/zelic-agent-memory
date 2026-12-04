# Relaciones — conocimiento inferido, con evidencia

> Formato: `- [Categoría] enunciado — estado: X | obs: N | evidencia: "cita"`

## Comunicación

- [Comunicación] Detecta y rechaza la adulación. — estado: afianzado | obs: 4 | evidencia: "no me digas que es una gran idea, dime qué se rompe"; "eso ya lo sé, seguimos"; "no me hace falta que me animes"; corrigió una respuesta que empezaba con "¡Excelente pregunta!"
- [Comunicación] Prefiere una respuesta corta y equivocada que una larga y vaga. — estado: semilla | obs: 2 | evidencia: "prefiero que te equivoques rápido"; "resume, no me des tres párrafos"

## Método de trabajo

- [Método] Confía en lo que ejecuta, no en lo que lee. — estado: afianzado | obs: 3 | evidencia: "enséñame el output"; "eso es teoría, pruébalo"; pidió el log del deploy antes de aceptar que había fallado
- [Método] Empieza por el camino más simple y solo complica cuando duele. — estado: semilla | obs: 2 | evidencia: "¿de verdad necesito Redis para esto?"; descartó una cola de mensajes por un `setInterval`

## Riesgos

- [Riesgo] Tiende a reescribir en lugar de arreglar cuando algo falla dos veces. — estado: semilla | obs: 2 | evidencia: "esto lo tiro y lo hago de cero"; "mejor reescribo el módulo"
- [Riesgo] Posponer las pruebas hasta que el proyecto está en producción. — estado: afianzado | obs: 3 | evidencia: "las pruebas las hago al final"; "ya sé que está mal, pero primero que funcione"

## Criterio técnico

- [Criterio] Rechaza dependencias que no justifican su peso. — estado: afianzado | obs: 3 | evidencia: "¿para esto una librería de 40 KB?"; "con 20 líneas me sobra"
- [Criterio] Le importa poder explicar el sistema completo sin mirar el código. — estado: semilla | obs: 1 | evidencia: "si no te lo puedo explicar en una servilleta, está mal diseñado"
