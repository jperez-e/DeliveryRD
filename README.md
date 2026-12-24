# Delivery RD — «Cada entrega cuenta»

Juego 3D low-poly original de entregas en motocicleta, conducción arcade y gestión de negocio, ambientado en Puerto Caoba, una ciudad ficticia de inspiración dominicana. Hecho con Godot 4.7.2 y GDScript. Funciona sin Internet, sin cuentas, sin anuncios y sin compras.

**Ciclo:** conducir → recoger → entregar → cobrar → mejorar la moto → otra entrega.

| Quiero… | Dónde |
|---|---|
| Instalarlo en el teléfono | `builds/DeliveryRD.apk` y [docs/INSTALACION.md](docs/INSTALACION.md) |
| Jugar en Windows | `builds/windows/DeliveryRD.exe` |
| Aprender a jugar | [docs/MANUAL.md](docs/MANUAL.md) |
| Saber qué falta | [KNOWN_LIMITATIONS.md](KNOWN_LIMITATIONS.md) |

`builds/`, `signing/` y `toolchain/` no están en Git.

## Desarrollo (Git Bash en Windows)
```
./g.sh                    abre el juego
./g.sh -e                 abre el editor
./chk.sh                  importa y compila todos los scripts
./probar.sh               todas las pruebas (resultado en builds/pruebas.txt)
./exportar.sh             APK firmado y ejecutable de Windows
./verificar_apk.sh        permisos, ABI, firma y alineación de 16 KB
```
Tras cambiar `world/city_*.gd` o los comercios: `./g.sh --headless -s res://tools/bake_city.gd`.
Tras cambiar contenido en `tools/gen_data.gd`: `./g.sh --headless -s res://tools/gen_data.gd`.

Para recrear `toolchain/` en otra máquina: Godot 4.7.2 estable para Windows con sus plantillas de exportación en `toolchain/godot/` (con un archivo `_sc_`), JDK 21 y Android build-tools 36.

**Haz una copia privada de `signing/`.** Sin ese almacén y su clave, los teléfonos no aceptarán actualizaciones de la app.

Documentos: [diseño](GAME_DESIGN_DOCUMENT.md) · [arquitectura](ARCHITECTURE.md) · [estado](PROJECT_STATUS.md) · [tareas](TASKS.md) · [pruebas](TEST_REPORT.md) · [rendimiento](BENCHMARKS.md) · [licencias](ASSET_LICENSES.md) · [cambios](CHANGELOG.md) · [evolución](docs/PLAN_EVOLUCION.md)
