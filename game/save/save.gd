extends Node
## Tres ranuras con suma de comprobación, copia de seguridad y migraciones.
const SLOTS := 3
var slot := 1
var last_status := "sin partidas"
var _since := 0.0
var dir := "user://partidas"

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(dir)

func path(s: int) -> String: return "%s/partida%d.json" % [dir, s]
func exists(s: int) -> bool: return FileAccess.file_exists(path(s)) or FileAccess.file_exists(path(s) + ".bak")

func write(s := -1) -> bool:
	if s < 0: s = slot
	if State.mode != "historia": return false
	var body := JSON.stringify(State.to_dict())
	var doc := {"version": State.VERSION, "game": ProjectSettings.get_setting("application/config/version"), "when": Time.get_datetime_string_from_system(), "sum": body.sha256_text(), "body": body}
	var tmp := path(s) + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null: return _fail("no se pudo abrir el archivo temporal")
	f.store_string(JSON.stringify(doc)); f.close()
	if _read_file(tmp).is_empty(): return _fail("la verificación del temporal falló")
	if FileAccess.file_exists(path(s)) and not _read_file(path(s)).is_empty():
		DirAccess.rename_absolute(path(s), path(s) + ".bak")
	if DirAccess.rename_absolute(tmp, path(s)) != OK: return _fail("no se pudo reemplazar la partida")
	_since = 0.0
	last_status = "guardado %s" % Time.get_time_string_from_system()
	Bus.saved.emit(true)
	return true

func _fail(why: String) -> bool:
	last_status = "error: " + why
	Diag.error("guardado: " + why); Bus.saved.emit(false)
	return false

func _read_file(p: String) -> Dictionary:
	if not FileAccess.file_exists(p): return {}
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(p)) != OK or not j.data is Dictionary: return {}
	var d: Dictionary = j.data
	if not d.get("body") is String or (d.body as String).sha256_text() != d.get("sum"): return {}
	if j.parse(d.body) != OK or not j.data is Dictionary: return {}
	return {"version": int(d.get("version", 1)), "when": str(d.get("when", "")), "data": j.data}

## Lee la ranura; si el archivo principal está dañado usa la copia.
func peek(s: int) -> Dictionary:
	var d := _read_file(path(s))
	if not d.is_empty(): return d
	d = _read_file(path(s) + ".bak")
	if not d.is_empty():
		d.recovered = true
		Diag.error("partida %d dañada: se recuperó la copia" % s)
	return d

func read(s: int) -> bool:
	var d := peek(s)
	if d.is_empty(): last_status = "ranura %d ilegible" % s; return false
	State.from_dict(migrate(d.data, d.version))
	State.active = true; slot = s
	last_status = "cargada ranura %d%s" % [s, " (copia)" if d.get("recovered", false) else ""]
	return true

## Cada paso lleva de la versión n a la n+1.
func migrate(d: Dictionary, from: int) -> Dictionary:
	if from < 2:
		# v1 guardaba el equipamiento como "equipo"
		if d.has("equipo"): d.gear = d.equipo; d.erase("equipo")
	return d

func erase(s: int) -> void:
	for e in ["", ".bak", ".tmp"]: if FileAccess.file_exists(path(s) + e): DirAccess.remove_absolute(path(s) + e)

func latest() -> int:
	var best := 0; var when := ""
	for s in range(1, SLOTS + 1):
		var d := peek(s)
		if not d.is_empty() and d.when > when: when = d.when; best = s
	return best

func _process(dt: float) -> void:
	if State.active and State.mode == "historia" and not get_tree().paused:
		_since += dt
		if _since > 60.0: write()

func _notification(w: int) -> void:
	if w in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_CLOSE_REQUEST] and State.active: write()
