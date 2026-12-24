# Estado del proyecto

**Versión 0.1.0 (24-12-2026): completa y probada en PC. Pendiente de validar en teléfono.**

- APK: `builds/DeliveryRD.apk`, paquete `com.deliveryrd.juego`, código 1, ARM64, API 36, permiso único: vibración.
- Windows: `builds/windows/DeliveryRD.exe`.
- Firma: `signing/` (fuera de Git). Certificado SHA-256 `f584e971…4e950b`. **Hacer copia de seguridad.**
- Repositorio privado: https://github.com/jperez-e/DeliveryRD. El APK se distribuye como release en ese mismo repositorio. No hay publicación comercial.

## Para continuar
1. Lee `KNOWN_LIMITATIONS.md` y `TASKS.md`.
2. `./chk.sh` compila; `./probar.sh` prueba; `./exportar.sh` construye.
3. Al publicar una actualización, sube `version/code` y `version/name` en `game/export_presets.cfg` y `config/version` en `game/project.godot`. No cambies el paquete ni la firma.

## Convenciones útiles
- Rumbo: adelante es (-sin yaw, -cos yaw). 1 unidad = 1 metro.
- El contenido `.tres` se genera desde `tools/gen_data.gd`; si editas un `.tres` a mano, no vuelvas a ejecutar el generador sin trasladar el cambio.
- Los scripts con `-s` que no compilan no terminan solos; `g.sh` les pone un límite de tiempo (`LIM`).
- La plantilla de Android Studio de la raíz (`app/`, `gradle/`…) ya existía, no se usa y está ignorada.
