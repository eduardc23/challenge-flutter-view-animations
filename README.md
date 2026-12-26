# Implementación de vistas y animaciones en Flutter

> **[Ver la solución](docs/solucion.md):** demo en iOS y web, qué se hizo en cada fase y cómo ejecutarla.

El objetivo de este reto es profundizar en la creación de interfaces responsivas y adaptativas en Flutter, considerando casos borde para soporte a multiplataformas. Deberás revisar las pantallas para verificar que las medidas estén de acuerdo al diseño, crear pantallas que sirvan para portrait y landscape considerando los cambios en densidades de pantalla diferentes, explicar los principios de animación y interpretar la programación declarativa.

## Informacion General

| Campo | Valor |
|-------|-------|
| **Tema** | Técnicas básicas para implementación de vistas || animaciones |
| **Nivel** | advanced-l2 |
| **Tipo** | practical |
| **Tiempo estimado** | 10 horas |

## Stack

- **Lenguaje:** Dart 3.6
- **Framework:** Flutter 3.27
- **Version:** 3.27

## Fases del Reto

### Fase 0: Configuración del Proyecto

**Objetivo:** Tener el proyecto base del reto funcionando en tu máquina: clonar el repositorio, instalar las herramientas y ejecutar el comando de verificación antes de empezar a practicar.

**Tiempo estimado:** 15-30 minutos

**Instrucciones:**

- Instala las herramientas para ejecutar el proyecto: Flutter/Dart SDK.
- Clona el repositorio del reto (el enlace viene en la entrega del reto y en la sección "Repositorio del Proyecto" del PDF) y ábrelo en tu IDE.
- Instala las dependencias y ejecuta `flutter pub get && flutter analyze` en la raíz del repositorio.
- Si el comando falla, revisa el mensaje: puede deberse a bloques de práctica (`TODO(reto)`) todavía vacíos; el resto del repositorio no debería romperlo.
- Ubica los archivos de práctica: son los que contienen `TODO(reto)` (búscalos en el repositorio). Lee el README.md y el AGENTS.md antes de empezar.

**Entregable:** Ejecuta `flutter pub get && flutter analyze`; debe terminar sin errores. Si falla, revisa el mensaje antes de tocar código.

<details>
<summary>Pistas de conocimiento</summary>

- Los archivos con `TODO(reto)` son el ejercicio: el resto del repositorio ya está resuelto y no hace falta tocarlo.
- Si el comando de verificación falla, revisa la versión de las herramientas instaladas antes de modificar código.
- AGENTS.md describe el reto, el comando de verificación y las reglas del repositorio.

</details>

### Fase 1: Creación de una interfaz responsiva

**Objetivo:** Desarrollar una interfaz que se adapte a diferentes orientaciones y densidades de pantalla.

**Tiempo estimado:** 3 horas

**Instrucciones:**

- Diseña una pantalla que se vea correctamente en portrait y landscape, considerando diferentes densidades de pantalla.
- Verifica que las medidas de la pantalla estén de acuerdo al diseño proporcionado.

**Entregable:** Interfaz de usuario que se adapta a portrait y landscape en diferentes densidades de pantalla.

<details>
<summary>Pistas de conocimiento</summary>

- Utiliza Material Design para garantizar una apariencia consistente.
- Prueba la interfaz en iOS Simulator y Android Emulator.

</details>

### Fase 2: Implementación de animaciones

**Objetivo:** Aplicar principios de animación en la interfaz de usuario.

**Tiempo estimado:** 3 horas

**Instrucciones:**

- Implementa una animación que se active al cambiar de portrait a landscape.
- Explica los principios de animación aplicados en tu implementación.

**Entregable:** Interfaz de usuario con una animación que se activa al cambiar de portrait a landscape.

<details>
<summary>Pistas de conocimiento</summary>

- Utiliza el SDK Flutter para implementar la animación.
- Prueba la animación en Google Chrome y verifica su funcionamiento.

</details>

### Fase 3: Interpretación de la programación declarativa

**Objetivo:** Comprender y aplicar la programación declarativa en Flutter.

**Tiempo estimado:** 2 horas

**Instrucciones:**

- Crea una pantalla que utilice la programación declarativa para construir la interfaz de usuario.
- Explica cómo la programación declarativa mejora la mantenibilidad y escalabilidad del código.

**Entregable:** Interfaz de usuario construida utilizando la programación declarativa en Flutter.

<details>
<summary>Pistas de conocimiento</summary>

- Utiliza Dart para implementar la programación declarativa.
- Prueba la interfaz en iOS Simulator y Android Emulator.

</details>

### Fase 4: Revisión y optimización

**Objetivo:** Revisar y optimizar la interfaz de usuario creada.

**Tiempo estimado:** 2 horas

**Instrucciones:**

- Revisar las piezas implementadas en fases anteriores para identificar oportunidades de optimización.
- Validar que los casos de aceptación de todas las piezas se cumplan en dispositivos reales.
- Documentar los cambios realizados y las métricas de rendimiento antes/después.

**Entregable:** Informe de optimización con métricas de rendimiento y ajustes realizados.

<details>
<summary>Pistas de conocimiento</summary>

- Utiliza Visual Studio Code para revisar y editar el código.
- Prueba la interfaz en iOS Simulator, Android Emulator y Google Chrome.

</details>

## Dimensiones Evaluadas

- **queEs**: ¿Qué es una interfaz responsiva y por qué es importante en el desarrollo de aplicaciones móviles?
- **paraQueSirve**: ¿Para qué sirve la programación declarativa en Flutter y cómo se aplica en la creación de interfaces de usuario?
- **comoSeUsa**: ¿Cómo se utilizan las animaciones en Flutter para mejorar la experiencia del usuario?
- **erroresComunes**: ¿Cuáles son los errores comunes al implementar interfaces responsivas y cómo se pueden evitar?
- **queDecisionesImplica**: ¿Qué decisiones implica la creación de una interfaz responsiva y adaptativa en Flutter?

## Criterios de Evaluacion

- Implementación de una interfaz responsiva que se adapte a diferentes orientaciones y densidades de pantalla.
- Implementación de una animación que se active al cambiar de portrait a landscape.
- Utilización de la programación declarativa para construir la interfaz de usuario.
- Revisión y optimización de la interfaz de usuario creada.

## Mapa de fases

La **Fase 0** es clonar el repositorio, instalar dependencias y correr las pruebas de aceptacion: todas fallan porque la logica de cada pieza esta pendiente.

| Fase | Pieza (skill) | Archivo:simbolo | Criterios | Prueba | Comando |
|------|---------------|-----------------|-----------|--------|---------|
| f1 — Creación de una interfaz responsiva | Cálculo de proporciones responsivas | `lib/core/services/responsive_layout_service.dart:ResponsiveLayoutService` | La interfaz se adapta correctamente a portrait y landscape en diferentes densidades de pantalla.; La interfaz maneja casos borde como dimensiones extremas de pantalla.; Los elementos de la interfaz mantienen proporciones adecuadas en todos los casos. | `test/acceptance/f1_test.dart` | `flutter test test/acceptance/f1_test.dart` |
| f1 — Creación de una interfaz responsiva | Implementación de widgets responsivos | `lib/presentation/widgets/responsive_screen_widget.dart:ResponsiveScreenWidget` | La interfaz se adapta correctamente a portrait y landscape en diferentes densidades de pantalla.; La interfaz maneja casos borde como dimensiones extremas de pantalla.; Los elementos de la interfaz mantienen proporciones adecuadas en todos los casos. | `test/acceptance/f1_test.dart` | `flutter test test/acceptance/f1_test.dart` |
| f2 — Implementación de animaciones | Control de animaciones con principios de timing y fluidez | `lib/core/services/animation_controller_service.dart:AnimationControllerService` | La animación se activa correctamente al cambiar de portrait a landscape.; La animación maneja casos de error como cambios bruscos de orientación.; La animación sigue principios de fluidez y timing adecuados. | `test/acceptance/f2_test.dart` | `flutter test test/acceptance/f2_test.dart` |
| f2 — Implementación de animaciones | Integración de animaciones en widgets responsivos | `lib/presentation/widgets/animated_responsive_screen_widget.dart:AnimatedResponsiveScreenWidget` | La animación se activa correctamente al cambiar de portrait a landscape.; La animación maneja casos de error como cambios bruscos de orientación.; La animación sigue principios de fluidez y timing adecuados. | `test/acceptance/f2_test.dart` | `flutter test test/acceptance/f2_test.dart` |
| f3 — Interpretación de la programación declarativa | Construcción de interfaces declarativas | `lib/core/services/declarative_ui_builder.dart:DeclarativeUIBuilder` | La interfaz está construida utilizando programación declarativa.; Los componentes reaccionan correctamente a cambios de estado.; La estructura declarativa maneja casos de borde como estados inválidos. | `test/acceptance/f3_test.dart` | `flutter test test/acceptance/f3_test.dart` |
| f4 — Revisión y optimización | Registro de métricas de rendimiento | `lib/data/clients/performance_logger.dart:PerformanceLogger` | La interfaz optimizada cumple con todos los casos de aceptación de fases anteriores.; Se documentan las métricas de rendimiento y los ajustes realizados. | `test/acceptance/f4_test.dart` | `flutter test test/acceptance/f4_test.dart` |

## Pruebas de aceptacion

Las pruebas de aceptacion (columna "Prueba" de la tabla) son de **solo lectura**: definen que significa "listo". No las edites, no las borres y no les agregues `skip`; lo que se resuelve es el codigo de cada pieza.

## Restricciones del pedido

| Restriccion | Donde se cumple | Estado |
|-------------|-----------------|--------|
| Profundización en lo creación de interfaces responsivas y adaptativas según sea el caso, considerando casos borde para soporte a multiplataformas. | `test/acceptance/f1_test.dart` > Responsive layout fails gracefully when screen dimensions are extreme (e.g., 0x0) | Sin verificar |

## Herramientas

- **Visual Studio Code**: Depura el componente con la run-config de VS Code (panel Run and Debug, .vscode/launch.json): pone breakpoints donde implementas el reto y arranca en modo debug.
- **iOS Simulator**: Tecnologia pedida para este reto: forma parte del stack con el que se resuelve el ejercicio.
- **Android Emulator**: Tecnologia pedida para este reto: forma parte del stack con el que se resuelve el ejercicio.
- **Dart**: Tecnologia pedida para este reto: forma parte del stack con el que se resuelve el ejercicio.
- **SDK Flutter**: Tecnologia pedida para este reto: forma parte del stack con el que se resuelve el ejercicio.
- **Google Chrome**: Tecnologia pedida para este reto: forma parte del stack con el que se resuelve el ejercicio.
- **Cupertino**: Tecnologia pedida para este reto: forma parte del stack con el que se resuelve el ejercicio.

## Verificacion

Ejecuta este comando; debe terminar sin errores. Si falla, revisa el mensaje antes de tocar codigo:

```bash
flutter pub get && flutter analyze
```

---

*Reto generado automaticamente por Challenge Generator - Pragma*
