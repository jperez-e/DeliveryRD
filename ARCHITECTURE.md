# Arquitectura

Godot 4.7.2, GDScript, renderizador Compatibility (OpenGL ES 3), sin complementos ni código nativo propio.

```
core/        Bus (señales), Settings, Content (registro de datos), State (partida), Flow (escenas)
data/        Contenido editable .tres; clases en data/defs/
world/       Ciudad: layout (grafo) → builder (mallas y colisiones horneadas); Game orquesta la partida
physics/     MotoSim: simulación pura de la moto, sin nodos
vehicles/    Moto del jugador y modelos
traffic/     Semáforos, vehículos sobre carriles, peatones
navigation/  Rutas A* sobre el grafo real de calles
orders/      Generador, estados y evaluación de pedidos
economy/ progression/ business/   Reglas, sin interfaz
time/ weather/   Ciclo de día y eventos
input/ camera/ ui/ audio/ save/ diagnostics/
tools/ tests/    No se incluyen en el APK
```

## Decisiones
- **La ciudad es dato, no escena.** `CityLayout` define nudos, tramos y solares. De ahí salen malla, colisiones, minimapa, navegación, tráfico y direcciones, así que no pueden contradecirse. `tools/bake_city.gd` la guarda en `assets/ciudad.res`.
- **Un material para todo el mundo.** Color por vértice en bloques de 80 m; el canal alfa indica luces nocturnas. Mantiene unas 200 llamadas de dibujo.
- **Altura y tipo de suelo analíticos.** Se consultan al layout, no con rayos físicos.
- **La moto es una función del tiempo.** `MotoSim.step()` no depende de nodos; por eso se prueba a paso fijo y se ajusta con datos.
- **Tráfico sobre carriles**, con seguimiento, reserva de cruces y semáforos. Los lejanos deciden menos veces, y los vehículos se reciclan alrededor del jugador.
- **Repartidores simulados por hora**, no físicamente.
- **Contenido en Resources.** Añadir un comercio, pedido, moto, mejora o misión no requiere tocar reglas.

## Guardado
JSON con versión y suma SHA-256: se escribe a un temporal, se verifica releyendo, se rota la copia `.bak` y se reemplaza. Al cargar un archivo dañado se usa la copia. `Save.migrate()` convierte formatos antiguos. Se guarda cada minuto, al pausar, al entregar el sistema la app a segundo plano y al salir.

## Diagnóstico
`Diag` registra etapas de arranque, errores y muestras de rendimiento en local. Si la sesión no se cerró bien, el siguiente arranque lo avisa y conserva el registro. Nada se envía a ningún sitio.

## Pruebas
Las pruebas instancian las escenas reales. `tests/bot.gd` conduce por la misma entrada que el jugador.
