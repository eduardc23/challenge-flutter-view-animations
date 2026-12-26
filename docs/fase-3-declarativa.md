# Fase 3: programación declarativa

El botón de información sobre la foto abre un panel con la orientación, el tamaño, la proporción y el progreso de la animación. Todo el panel se construye a partir de un único objeto, `AppState`.

## La idea

**La interfaz es una función del estado:** `UI = f(estado)`. En el proyecto es literal: `buildFromState(state)` recibe el estado y devuelve la interfaz.

| Imperativo | Declarativo |
|---|---|
| "Busca el texto y cámbialo a Landscape. Ahora mueve la barra." | "Con este estado, la pantalla es así." |
| Hay que programar cada transición entre estados. | Solo se describe cada estado. Flutter calcula qué cambia. |

## El recorrido de un giro

1. El usuario gira el dispositivo.
2. `AnimatedResponsiveScreenWidget` lo detecta, lanza la animación y actualiza `AppState`.
3. `AppState` avisa con `notifyListeners()`.
4. `StatePanelSheet` escucha con `context.watch` y vuelve a llamar a `buildFromState`.

El panel no sabe quién cambió el estado, y quien lo cambia no sabe que existe el panel.

## Por qué mejora la mantenibilidad

- **Una sola fuente de verdad:** los datos viven en `AppState`. No hay textos o barras que se queden desactualizados.
- **Fácil de razonar:** con el mismo estado se obtiene siempre la misma interfaz. Para entender un error basta con mirar el estado.
- **Fácil de probar:** los tests crean un estado y comprueban el resultado, sin simular giros.

## Por qué mejora la escalabilidad

- **Añadir un dato es local:** se agrega un campo al estado y su elemento en el panel. No se toca el resto.
- **Se puede reutilizar el estado:** otra pantalla puede escuchar `AppState` sin cambiar nada de lo que ya existe.
- **Piezas pequeñas:** la interfaz se compone de widgets independientes que se pueden mover o reemplazar.

## Estados no válidos

Si el tamaño es cero, negativo o infinito, o el progreso no es un número, el panel muestra "No hay datos de la pantalla". Es un estado más que se describe, no un caso especial que se parchea después.

## Decisiones

- **Hoja inferior en lugar de pantalla completa:** Flutter pausa las animaciones de una pantalla tapada por completo. Con la hoja, la animación sigue y el panel la refleja en vivo.
- **El estado se actualiza después de dibujar el frame:** Flutter no permite notificar cambios mientras construye la interfaz.
