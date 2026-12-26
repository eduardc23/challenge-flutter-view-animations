# Fase 2: animación al cambiar de orientación

Al girar el dispositivo, la foto se asienta con un zoom suave mientras el contenido entra en cascada: título, ubicación, datos, descripción e itinerario. Se activa en ambos sentidos: de portrait a landscape y al revés.

## Principios aplicados

| Principio | Cómo se aplica |
|---|---|
| **Propósito** | La animación suaviza el salto entre dos distribuciones distintas. No se anima al abrir la pantalla ni al redimensionar sin girar, porque ahí no hay ningún cambio que explicar. |
| **Timing** | Dura 800 ms en total, para que siga visible cuando el sistema termina su propio giro. Cada bloque tarda 360 ms, así que ninguno se siente lento. |
| **Aceleración (easing)** | Cada movimiento usa `easeOutCubic`: empieza rápido y frena al llegar, como un objeto real que se detiene. Un movimiento lineal se ve mecánico. |
| **Escalonado** | Cada bloque empieza unos 50 ms después del anterior. La vista sigue un recorrido en vez de recibir todo a la vez. |
| **Jerarquía** | La foto aparece primero, porque da el contexto. Después entra el contenido de más a menos importante. |
| **Dirección** | El contenido entra desde la derecha en landscape y desde abajo en portrait, siguiendo el eje largo de cada orientación. |
| **Sutileza** | El contenido se desplaza solo 48 px y la foto empieza ampliada un 25 %. Todo comparte un controlador, así que va siempre sincronizado. |
| **Accesibilidad** | Si el sistema tiene activado "reducir movimiento", el contenido cambia sin animación. |

## Fluidez

- Un solo `AnimationController` mueve todos los bloques. Cada uno usa un `Interval`, es decir, un tramo de la línea de tiempo.
- En cada frame solo cambian la opacidad, la posición y la escala. Los textos y la foto no se reconstruyen.
- `vsync` sincroniza la animación con el refresco de la pantalla y la detiene cuando no está visible.

## Casos de error

- **Giros bruscos:** si el usuario gira a mitad de la animación, esta vuelve a empezar con el mismo controlador. No se acumulan animaciones.
- **Fallo al animar:** el contenido se muestra igualmente, sin animación, con un aviso para reintentar. El error se reporta con `FlutterError.reportError`.
- **Salir a mitad de la animación:** el controlador se libera en `dispose`.

## Dónde está

- `lib/core/services/animation_controller_service.dart`: crea, controla y libera las animaciones.
- `lib/presentation/widgets/animated_responsive_screen_widget.dart`: detecta el giro y lanza la animación.
- `lib/presentation/widgets/trail/staggered_entrance.dart`: la entrada escalonada de cada bloque.
- `lib/presentation/widgets/trail/trail_hero.dart`: el zoom de la foto.
- `test/presentation/animated_responsive_screen_widget_test.dart`: comprueba el giro, la cascada, los giros bruscos, el fallo y la accesibilidad.
