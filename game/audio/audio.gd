extends Node
## Canales independientes. Los sonidos son grabaciones CC0 (ver ASSET_LICENSES.md); la música queda sin pistas.
const BUSES := ["Motor", "Freno", "Bocina", "Trafico", "Lluvia", "Notificaciones", "Ambiente", "Interaccion", "Musica"]
const BUS_OF := {"bocina": "Bocina", "arranque": "Motor", "choque": "Interaccion", "agua": "Interaccion", "trueno": "Lluvia", "mensaje": "Notificaciones", "exito": "Notificaciones", "nivel": "Notificaciones", "moneda": "Notificaciones", "error": "Notificaciones"}
var pool: Array[AudioStreamPlayer] = []
var loops := {}
var cache := {}

func _enter_tree() -> void:
	for b in BUSES:
		if AudioServer.get_bus_index(b) < 0:
			AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count - 1, b); AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master")

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	for i in 8:
		var p := AudioStreamPlayer.new(); add_child(p); pool.append(p)
	for l in [["motor", "motor.wav", "Motor"], ["ralenti", "motor_ralenti.mp3", "Motor"], ["derrape", "derrape.ogg", "Freno"], ["lluvia", "lluvia.ogg", "Lluvia"], ["trafico", "trafico.ogg", "Trafico"], ["aves", "aves.ogg", "Ambiente"], ["grillos", "grillos.mp3", "Ambiente"]]:
		var s := _stream(l[1])
		if s == null: continue
		s = s.duplicate()
		if s is AudioStreamWAV: s.loop_mode = AudioStreamWAV.LOOP_FORWARD; s.loop_begin = 0; s.loop_end = int(s.get_length() * s.mix_rate)
		else: s.loop = true
		var p := AudioStreamPlayer.new(); p.stream = s; p.bus = l[2]; p.volume_db = -60; p.process_mode = PROCESS_MODE_PAUSABLE
		add_child(p); loops[l[0]] = p
	Settings.apply()

func _stream(f: String) -> AudioStream:
	if not cache.has(f):
		var p := "res://assets/audio/" + f
		cache[f] = load(p) if ResourceLoader.exists(p) else null
	return cache[f]

func play(n: String, pitch := 1.0, vol := 0.0) -> void:
	var s := _stream(n + ".ogg")
	if s == null: return
	for p in pool:
		if not p.playing:
			p.stream = s; p.bus = BUS_OF.get(n, "Interaccion"); p.pitch_scale = pitch; p.volume_db = vol; p.play(); return

## Nivel 0..1 de un bucle continuo.
func loop(n: String, vol: float, pitch := 1.0) -> void:
	var p: AudioStreamPlayer = loops.get(n)
	if p == null: return
	if vol < 0.01:
		if p.playing: p.stop()
		return
	p.volume_db = linear_to_db(vol); p.pitch_scale = clampf(pitch, 0.1, 4.0)
	if not p.playing: p.play()

func silence() -> void: for n in loops: loop(n, 0.0)
