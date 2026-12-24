extends Node
## Diagnóstico sin ADB: etapas de arranque, errores, rendimiento y exportación.
const STAGES := "user://diagnostico/arranque.log"
const ERRORS := "user://diagnostico/errores.txt"
const FLAG := "user://diagnostico/sesion_abierta"
var crashed_before := false
var previous_log := ""
var load_ms := 0
var samples: Array = []      ## [segundo, fps, ms medio, ms máx, memoria MB, draw calls, triángulos, escena]
var errors := 0
var fps_avg := 0.0
var _t := 0.0
var _n := 0
var _worst := 0.0
var _boot := Time.get_ticks_msec()
var _logger: Watcher

class Watcher extends Logger:
	var owner: WeakRef
	var _busy := false
	func _log_error(function: String, file: String, line: int, code: String, rationale: String, _notify: bool, type: int, _bt: Array[ScriptBacktrace]) -> void:
		if _busy or type == ERROR_TYPE_WARNING: return
		_busy = true
		var o = owner.get_ref()
		if o: o.call_deferred("error", "%s:%d %s %s" % [file.get_file(), line, function, rationale if rationale != "" else code])
		_busy = false

func _enter_tree() -> void:
	DirAccess.make_dir_recursive_absolute("user://diagnostico")
	crashed_before = FileAccess.file_exists(FLAG)
	if FileAccess.file_exists(STAGES): previous_log = FileAccess.get_file_as_string(STAGES)
	if crashed_before: _append(ERRORS, "[%s] La sesión anterior no se cerró bien. Última etapa:\n%s\n" % [Time.get_datetime_string_from_system(), previous_log.right(600)])
	var f := FileAccess.open(STAGES, FileAccess.WRITE)
	if f: f.store_line("sesión %s v%s" % [Time.get_datetime_string_from_system(), version()])
	f = FileAccess.open(FLAG, FileAccess.WRITE)
	if f: f.store_line("1")
	_logger = Watcher.new(); _logger.owner = weakref(self); OS.add_logger(_logger)
	stage("motor %s, %s" % [Engine.get_version_info().string, RenderingServer.get_current_rendering_method()])

func _exit_tree() -> void:
	if _logger: OS.remove_logger(_logger)

func version() -> String: return ProjectSettings.get_setting("application/config/version")

func stage(t: String) -> void: _append(STAGES, "%6d ms  %s" % [Time.get_ticks_msec() - _boot, t])

func error(t: String) -> void:
	errors += 1
	if errors < 200: _append(ERRORS, "[%s] %s" % [Time.get_datetime_string_from_system(), t])

func _append(p: String, t: String) -> void:
	var f := FileAccess.open(p, FileAccess.READ_WRITE if FileAccess.file_exists(p) else FileAccess.WRITE)
	if f == null: return
	if f.get_length() > 200000: f.close(); f = FileAccess.open(p, FileAccess.WRITE)
	f.seek_end(); f.store_line(t); f.close()

func close_session() -> void:
	if FileAccess.file_exists(FLAG): DirAccess.remove_absolute(FLAG)

func _notification(w: int) -> void:
	# En Android el sistema puede matar la app en segundo plano: eso no es un fallo.
	if w == NOTIFICATION_APPLICATION_PAUSED: stage("en segundo plano"); close_session()
	elif w == NOTIFICATION_APPLICATION_RESUMED:
		stage("reanudado")
		var f := FileAccess.open(FLAG, FileAccess.WRITE)
		if f: f.store_line("1")

func _process(dt: float) -> void:
	_t += dt; _n += 1; _worst = maxf(_worst, dt)
	if _t >= 1.0:
		var fps := _n / _t
		fps_avg = fps if fps_avg == 0.0 else lerpf(fps_avg, fps, 0.05)
		var sc := get_tree().current_scene
		samples.append([Time.get_ticks_msec() / 1000, snappedf(fps, 0.1), snappedf(_t / _n * 1000, 0.01), snappedf(_worst * 1000, 0.01), snappedf(Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, 0.1), int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)), int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)), sc.name if sc else ""])
		if samples.size() > 3600: samples.pop_front()
		_t = 0.0; _n = 0; _worst = 0.0

func info() -> Dictionary:
	var mem := OS.get_memory_info()
	var last: Array = samples.back() if not samples.is_empty() else [0, 0, 0, 0, 0, 0, 0, ""]
	return {"juego": "Delivery RD " + version(), "sistema": "%s %s" % [OS.get_name(), OS.get_version()], "modelo": OS.get_model_name(), "arquitectura": Engine.get_architecture_name(),
		"procesador": OS.get_processor_name(), "nucleos": OS.get_processor_count(), "renderizador": RenderingServer.get_current_rendering_method(), "gpu": RenderingServer.get_video_adapter_name(), "api_grafica": RenderingServer.get_video_adapter_api_version(),
		"pantalla": str(DisplayServer.screen_get_size()), "hz": snappedf(DisplayServer.screen_get_refresh_rate(), 0.1), "memoria_total_mb": int(mem.get("physical", 0) / 1048576), "memoria_juego_mb": last[4], "memoria_video_mb": snappedf(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0, 0.1),
		"fps": last[1], "fps_promedio": snappedf(fps_avg, 0.1), "ms_fotograma": last[2], "ms_peor": last[3], "llamadas_dibujo": last[5], "triangulos": last[6],
		"carga_ms": load_ms, "errores_sesion": errors, "cierre_anterior_correcto": not crashed_before, "guardado": Save.last_status, "calidad": Settings.v.quality}

## Métricas locales de prueba, sin datos personales.
func metrics() -> Dictionary:
	return {"minutos_jugados": snappedf(State.playtime / 60.0, 0.1), "nivel": State.level, "entregas": State.metric("deliveries"), "perfectas": State.metric("perfect"), "fallidas": State.metric("failed"), "caidas": State.metric("crashes"), "dinero_ganado": State.metric("money_earned"), "mision": State.mission, "sectores": State.sectors.size()}

func self_test() -> Dictionary:
	var r := {}
	r.contenido = Content.DIRS.all(func(d) -> bool: return not Content.all[d].is_empty())
	r.ciudad = Content.layout.lots.size() > 100
	var p := "user://diagnostico/prueba.tmp"
	var f := FileAccess.open(p, FileAccess.WRITE)
	if f: f.store_string("ok"); f.close()
	r.escritura = FileAccess.file_exists(p) and FileAccess.get_file_as_string(p) == "ok"
	if FileAccess.file_exists(p): DirAccess.remove_absolute(p)
	r.arquitectura_64 = OS.has_feature("64")
	r.tactil = DisplayServer.is_touchscreen_available()
	var ok := true
	for s in range(1, 4): if Save.exists(s) and Save.peek(s).is_empty(): ok = false
	r.partidas_legibles = ok
	return r

func files() -> Dictionary:
	var csv := "segundo,fps,ms_medio,ms_peor,memoria_mb,llamadas_dibujo,triangulos,escena\n"
	for s in samples: csv += ",".join(PackedStringArray(s.map(func(x) -> String: return str(x)))) + "\n"
	var err := "Etapas de esta sesión:\n%s\nSesión anterior:\n%s\nErrores:\n%s" % [FileAccess.get_file_as_string(STAGES), previous_log, FileAccess.get_file_as_string(ERRORS) if FileAccess.file_exists(ERRORS) else "ninguno"]
	return {"Diagnostico-Dispositivo.json": JSON.stringify(info(), "  "), "Benchmark-Rendimiento.csv": csv, "Registro-Errores.txt": err, "Resultados-Pruebas.json": JSON.stringify({"autoprueba": self_test(), "metricas_locales": metrics()}, "  ")}

## Exporta a Descargas; si el sistema no lo permite, a la carpeta del juego. Verifica releyendo.
var only_internal := false ## las pruebas no escriben en Descargas
func export_all() -> Dictionary:
	var fs := files()
	var dirs := ["" if only_internal else OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS), "" if only_internal else OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS), ProjectSettings.globalize_path("user://")]
	for d: String in dirs:
		if d == "": continue
		var folder := d.path_join("DeliveryRD-Diagnostico")
		if DirAccess.make_dir_recursive_absolute(folder) != OK and not DirAccess.dir_exists_absolute(folder): continue
		var ok := true
		for n in fs:
			var f := FileAccess.open(folder.path_join(n), FileAccess.WRITE)
			if f == null: ok = false; break
			f.store_string(fs[n]); f.close()
			if FileAccess.get_file_as_string(folder.path_join(n)) != fs[n]: ok = false; break
		if ok: return {"ok": true, "path": folder, "shared": d != dirs[2]}
	return {"ok": false, "path": "", "shared": false}
