# Registro de rendimiento

## PC de desarrollo — 24-12-2026
Intel i5-4570S, Intel HD Graphics 4600 (2013) mediante ANGLE, 1280×720, compilación de depuración, sin límite de FPS, con Android Studio y Docker abiertos. Dos corridas por perfil; se muestra el rango.

| Perfil | FPS | Dibujos | Triángulos | Vehículos |
|---|---|---|---|---|
| Baja | 41–43 | 133–148 | 97k–109k | 13–16 |
| Media | 34–36 | 166–193 | 159k–191k | 21–25 |
| Alta | 25–31 | 199–229 | 188k–250k | 25–32 |

Escenas: barrio de día, Centro en hora pico, Centro de noche con lluvia, puente.

**En esta PC no se alcanzan 60 FPS** en ningún perfil.

| Otro dato | Valor |
|---|---|
| Arranque a menú (ejecutable) | 1.2 s |
| Menú a partida jugable | 1.0 s |
| APK | 37.4 MB |
| Coste por paso de física (tráfico) | 1.4 ms, antes 2.3 ms |

## Escalado 3D
Medido en Alta/Baja: reducir la resolución 3D obliga a un búfer intermedio que en esta PC cuesta unos 16 ms (Baja pasó de 26 a 42 FPS al quitarlo). Por eso los perfiles solo lo aplican en móvil: 0.6, 0.8 y 1.0. **Que en el teléfono compense es una suposición por medir.**

## Teléfonos
| Dispositivo | Perfil | FPS | Estado |
|---|---|---|---|
| POCO X7 Pro | – | – | **Sin medir** |
| Gama baja | – | – | **Sin medir** |

Objetivos (no logros): 60 FPS en el POCO X7 Pro y 30 en gama baja. Para medir: Configuración → Gráficos → Mostrar rendimiento, conducir unos minutos por El Centro y exportar el diagnóstico (`Benchmark-Rendimiento.csv`).
