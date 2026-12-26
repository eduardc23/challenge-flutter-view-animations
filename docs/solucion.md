# Solución del reto

Detalle de una ruta de senderismo que se adapta a portrait y landscape, anima el cambio de orientación y muestra en vivo el estado de la pantalla.

| iOS | Web (Chrome) |
|---|---|
| ![La app en iOS al girar el dispositivo](media/demo-ios.gif) | ![La app en Chrome al cambiar el ancho de la ventana](media/demo-web.gif) |

## Capturas

**iOS**

| Portrait | Panel de estado | Landscape |
|---|---|---|
| <img src="media/ios-portrait.jpg" width="200" alt="Detalle de la ruta en portrait"> | <img src="media/ios-panel.jpg" width="200" alt="Panel con el estado de la pantalla"> | <img src="media/ios-landscape.jpg" width="430" alt="Detalle de la ruta en landscape"> |

**Web**

| Ventana estrecha | Ventana ancha | Panel de estado |
|---|---|---|
| <img src="media/web-portrait.jpg" width="200" alt="Detalle de la ruta en una ventana estrecha"> | <img src="media/web-landscape.jpg" width="400" alt="Detalle de la ruta en una ventana ancha"> | <img src="media/web-panel.jpg" width="400" alt="Panel de estado en una ventana ancha"> |

## Qué se hizo en cada fase

| Fase | Resultado | Código principal | Explicación |
|---|---|---|---|
| 1. Interfaz responsiva | En portrait, la foto va sobre el contenido. En landscape, en dos paneles. | [`responsive_layout_service.dart`](../lib/core/services/responsive_layout_service.dart), [`responsive_screen_widget.dart`](../lib/presentation/widgets/responsive_screen_widget.dart) | |
| 2. Animaciones | Al girar, la foto se asienta con un zoom y el contenido entra en cascada. | [`animation_controller_service.dart`](../lib/core/services/animation_controller_service.dart), [`animated_responsive_screen_widget.dart`](../lib/presentation/widgets/animated_responsive_screen_widget.dart) | [Principios de animación](fase-2-animaciones.md) |
| 3. Programación declarativa | Un panel construido por completo a partir de un único objeto de estado. | [`declarative_ui_builder.dart`](../lib/core/services/declarative_ui_builder.dart) | [Mantenibilidad y escalabilidad](fase-3-declarativa.md) |
| 4. Optimización | La foto ocupa un 44 % menos de memoria y su descarga pesa un 37 % menos. | [`performance_logger.dart`](../lib/data/clients/performance_logger.dart) | [Informe con métricas](fase-4-optimizacion.md) |

## Decisiones principales

- **Breakpoints por espacio, no por dispositivo.** Un móvil en landscape puede ser más ancho que una tablet en pantalla dividida. Por eso se usan `medium` y `expanded`, de Material 3, y no `tablet` o `web`.
- **Un solo controlador de animación.** Cada bloque usa un tramo de la misma línea de tiempo, así que todo va sincronizado. Si se gira a mitad de la animación, vuelve a empezar sin acumular otras.
- **El panel es una hoja inferior.** Flutter pausa las animaciones de una pantalla tapada por completo. Así el detalle sigue animándose detrás y el panel refleja el progreso en vivo.
- **Medir antes de optimizar.** Se probaron tres mejoras y solo se conservó la que dio resultado.

## Casos límite

- Ventanas muy pequeñas, incluso de 0 × 0, y pantallas muy grandes.
- Texto del sistema ampliado hasta tres veces.
- Opción "reducir movimiento" del sistema: el contenido cambia sin animación.
- Sin conexión: se muestra un icono en lugar de la foto.
- Fallo de la animación: el contenido se ve igual, con un aviso para reintentar.

## Cómo ejecutarla

**Requisitos**

| Herramienta | Versión |
|---|---|
| Flutter | **3.50.4** (incluye Dart 3.14.4) |
| [FVM](https://fvm.app) | Recomendado: instala esa versión sin cambiar la que ya tengas |
| Xcode | Solo para iOS |
| Google Chrome | Solo para web |

El enunciado menciona Flutter 3.27, pero el proyecto necesita Flutter 3.47 o superior. Se desarrolló y probó con la 3.50.4. Con una versión anterior, `pub get` falla con el mensaje `version solving failed`.

**Con FVM**

```bash
fvm install
fvm flutter pub get
fvm flutter run            # iOS
fvm flutter run -d chrome  # Web: cambia el ancho de la ventana para ver la animación
```

**Sin FVM:** si `flutter --version` muestra 3.50.4, usa los mismos comandos sin `fvm` y omite `fvm install`.

**Para verificarla**

```bash
fvm flutter analyze
fvm flutter test
```

Hay 34 pruebas: las 19 de aceptación del reto y 15 propias, que comprueban el giro, la cascada, el panel en vivo y los estados no válidos.

## Límites conocidos

- **Android no se ha probado.** El proyecto base no incluye los archivos de Gradle. Se generan con `fvm flutter create --platforms=android .`.
- **El rendimiento se midió en Chrome**, no en un móvil real.
- **La ruta es ficticia** y la foto se carga desde Unsplash.
