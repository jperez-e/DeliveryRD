# Reporte de pruebas — 0.1.0 (24-12-2026)

Todo se ejecutó en Godot 4.7.2 sobre Windows (i5-4570S, Intel HD 4600). **No se ha probado en ningún teléfono ni emulador, ni con un mando físico.** `./probar.sh` repite la suite; el detalle queda en `builds/pruebas.txt`.

| Suite | Qué hace | Resultado |
|---|---|---|
| Compilación | 74 scripts | 0 fallos |
| Sistemas | 85 comprobaciones sobre las escenas reales | 85 correctas |
| Piloto automático | Conduce con la entrada del jugador: tutorial, 8 entregas, mejora, guardado | 8 de 8 |
| Flujo | Arranque, menú, partida, menú, rápida ×3, continuar | 0 fallos |
| Azar | Pulsa botones al azar en garaje, ajustes y teléfono, dos semillas | 0 errores |

## Las 25 validaciones del encargo
| # | Validación | Estado | Evidencia |
|---|---|---|---|
| 1 | Inicio | Correcto en Windows | Editor y ejecutable exportado |
| 2 | Creación de partida | Correcto | Flujo |
| 3 | Movimiento | Correcto | 0 a 60 km/h en unos 6 s, frenado de 60 a 0 en 10 m, giro, reversa |
| 4 | Colisiones | Correcto | Golpes a la carga probados; choque y caída contra tráfico vistos en captura |
| 5 | Cámara | Revisión visual | Capturas en las cinco zonas; sin prueba automática |
| 6 | Controles táctiles | **Solo simulados** | Tres dedos a la vez, joystick, zurdo, cuatro proporciones. Falta un teléfono |
| 7 | Generación de pedidos | Correcto | 10 tipos, 120 pedidos |
| 8 | Recogida | Correcto | Sistemas y piloto |
| 9 | Navegación | Correcto | Ruta a los 489 solares; tres modos |
| 10 | Entrega | Correcto | Sistemas y piloto |
| 11 | Recompensas | Correcto | Buena y mala entrega comparadas |
| 12 | Tráfico | Correcto | 8 min simulados: 0 trancados, 0 encimados |
| 13 | Semáforos | Parcial | Las infracciones del jugador se registran (piloto). Que el tráfico respete la luz está programado y sin atascos en 8 min, pero no tiene una comprobación propia |
| 14 | Compra de vehículos | Correcto | Precio exacto, nivel, sin doble cobro |
| 15 | Mejoras | Correcto | Las 7 cambian estadísticas |
| 16 | Progresión | Correcto | 16 misiones completables, habilidades |
| 17 | Guardado | Correcto | Copia, suma y tres ranuras |
| 18 | Carga | Correcto | Truncado, alterado, basura y formato anterior |
| 19 | Pausa y reanudación | Parcial | Pausa y aviso de segundo plano simulados; falta Android real |
| 20 | Configuración gráfica | Correcto | Tres perfiles medidos |
| 21 | Recuperación tras fallo | Correcto en Windows | Proceso matado; el siguiente arranque lo detectó y conservó el registro |
| 22 | Sin conexión | Correcto | No hay código de red; el APK no pide permiso de Internet |
| 23 | Exportación Android | Correcto | APK firmado v2 y v3 |
| 24 | ARM64 | Verificación estática | Solo arm64-v8a; ELF y zip a 16 KB |
| 25 | Sesiones prolongadas | Parcial | 8 min simulados con objetos estables; faltan sesiones largas en teléfono |

## Errores que encontraron las pruebas (corregidos)
- La escena de Entregas rápidas alcanzaba a escribir posición y hora sobre la historia ya restaurada.
- Los desafíos no filtraban el comercio por tipo de pedido.
- Vehículos encimados al cambiar de tramo y trancados detrás de un jugador parado.
- El botón Aceptar del teléfono daba error al llenarse la carga.
- Los perfiles Bajo y Medio rendían peor que Alto en PC.
- Avisos estirados y controles táctiles sin tamaño al inicio, vistos en capturas.

## Aviso conocido
Al cerrar, Godot informa de algunos recursos sin liberar (`ObjectDB instances leaked at exit`). En la prueba de 8 minutos el número de objetos no creció.
