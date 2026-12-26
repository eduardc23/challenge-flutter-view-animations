# Fase 4: informe de optimización

## Resumen

- **La foto ocupa un 44 % menos de memoria** (de 14,65 a 8,24 MB) y **su descarga pesa un 37 % menos** (de 275 a 173 kB), sin diferencia visible en las capturas a tamaño de móvil.
- **La animación ya era fluida y no cambió de forma apreciable.** Construir y dibujar un frame lleva unos 3 ms de media, y a 60 FPS hay 16,7 ms disponibles.
- **Se probaron otras dos optimizaciones y se descartaron**, porque no mejoraron las métricas.

## Cómo se midió

| | |
|---|---|
| Compilación | Flutter 3.50.4 web, modo profile |
| Navegador | Chrome 159 sin ventana, con GPU (Apple M1 Pro) |
| Pantalla simulada | 390 × 844 a densidad 3x, girada a 844 × 390 |
| Prueba | 10 giros con el panel de estado cerrado y 10 con el panel abierto, tras 4 giros de calentamiento |
| Repeticiones | 3 por versión, alternando el orden para no favorecer a ninguna |

Los tiempos los toma `AnimationPerformanceMonitor` en cada animación y los registra `PerformanceLogger`. Solo se activa en modo profile, así que no afecta a la versión final. Para verlos en la consola:

```bash
fvm flutter run --profile -d chrome
```

## Resultados

Cada valor es la mediana de las 3 repeticiones. Los frames perdidos son la suma de todas.

| Métrica | Panel cerrado: antes | Después | Panel abierto: antes | Después |
|---|---|---|---|---|
| Memoria de imágenes | 14,65 MB | **8,24 MB** | 14,65 MB | **8,24 MB** |
| Build promedio | 1,74 ms | 1,79 ms | 2,63 ms | 2,73 ms |
| Build p90 | 3,0 ms | 2,8 ms | 3,0 ms | 4,2 ms |
| Build máximo | 10,7 ms | 11,0 ms | 12,0 ms | 9,0 ms |
| Raster promedio | 0,69 ms | 0,75 ms | 0,66 ms | 0,69 ms |
| Frames perdidos | 15 de 151 | 13 de 150 | 17 de 150 | 11 de 151 |

Cómo leerlos:

- **Build** es el tiempo de preparar un frame, y **raster** el de dibujarlo. El **p90** es el valor que no supera el 90 % de los frames.
- **Un frame se cuenta como perdido** si build y raster suman más de 16,7 ms.
- **Los frames perdidos no demuestran una mejora:** entre repeticiones de una misma versión variaron de 2 a 7, tanto como la diferencia entre versiones.
- **El p90 con el panel abierto subió alrededor de 1 ms** en todas las repeticiones. No se identificó la causa. Sigue muy por debajo de 16,7 ms y el promedio casi no cambia.

## Ajuste realizado

**Foto de 1200 px de ancho en lugar de 1600.** En un móvil de densidad 3x, la foto se muestra con entre 1170 y 1266 px de ancho. Los 1600 px originales se descargaban y se guardaban en memoria sin aportar detalle.

Se cambió el tamaño que se pide al servidor, y no `cacheWidth`, porque así también se reduce la descarga.

## Ajustes descartados

| Prueba | Por qué se descartó |
|---|---|
| Redibujar solo la barra del panel en cada frame, en vez del panel entero | El tiempo promedio no mejoró. El panel es pequeño y el cambio complicaba el código. |
| Aislar cada bloque de la cascada con `RepaintBoundary` | Pareció mejorar en la primera ronda, pero la diferencia desapareció al alternar el orden de las pruebas. |

## Validación de las fases anteriores

Tras los cambios pasan todas las pruebas de aceptación de las fases 1 a 4.

## Límites de estas mediciones

- **Chrome en un ordenador no equivale a un móvil.** Las cifras sirven para comparar versiones entre sí, no para saber cómo rinde la app en un teléfono.
- **Falta medir en un dispositivo real.** El simulador de iOS no admite el modo profile.
- **La memoria es solo la de imágenes**, no la total de la app.

## Siguiente mejora posible

El frame más lento de cada giro ronda los 11 ms de build. Probablemente es el del propio giro, cuando se construye toda la pantalla con la nueva distribución. Es el primer punto que convendría estudiar en un móvil.
