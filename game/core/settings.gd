extends Node
## Ajustes del dispositivo, independientes de las partidas.
const PATH := "user://ajustes.cfg"
const PRESETS := {
	"bajo": {"scale": 0.6, "shadows": 0, "traffic": 0.5, "effects": 0, "distance": 170.0},
	"medio": {"scale": 0.8, "shadows": 1, "traffic": 0.8, "effects": 1, "distance": 260.0},
	"alto": {"scale": 1.0, "shadows": 2, "traffic": 1.0, "effects": 2, "distance": 380.0}}
var v := {
	"quality": "medio", "scale": 0.85, "shadows": 1, "traffic": 0.8, "effects": 1, "distance": 260.0, "fps": 60,
	"controls": "botones", "steer_sens": 1.0, "ui_size": 1.0, "cam_sens": 1.0, "cam_dist": 1, "cam_calm": false, "assist": true, "auto_action": true, "left_handed": false, "vibration": true, "show_fps": false,
	"vol_General": 0.9, "vol_Motor": 0.55, "vol_Freno": 0.6, "vol_Bocina": 0.8, "vol_Trafico": 0.45, "vol_Lluvia": 0.6, "vol_Notificaciones": 0.8, "vol_Ambiente": 0.5, "vol_Interaccion": 0.7, "vol_Musica": 0.6}

## El escalado 3D exige un búfer intermedio. Medido en la PC de desarrollo cuesta más de lo que ahorra,
## así que los perfiles solo lo aplican en móvil, donde la pantalla nativa pasa de 3 megapíxeles.
static func preset(q: String) -> Dictionary:
	var p: Dictionary = PRESETS[q].duplicate()
	if not OS.has_feature("mobile"): p.scale = 1.0
	return p

func _ready() -> void:
	v.merge(preset("medio"), true)
	var c := ConfigFile.new()
	if c.load(PATH) == OK:
		for k in v:
			var x = c.get_value("a", k, v[k])
			if typeof(x) == typeof(v[k]): v[k] = x
	apply()

func put(k: String, x: Variant) -> void:
	v[k] = x
	if k == "quality" and PRESETS.has(x): v.merge(preset(x), true)
	elif k in ["scale", "shadows", "traffic", "effects", "distance"]: v.quality = "propio"
	store(); apply()

func store() -> void:
	var c := ConfigFile.new()
	for k in v: c.set_value("a", k, v[k])
	c.save(PATH)

func apply() -> void:
	Engine.max_fps = int(v.fps)
	var w := get_window()
	if w:
		w.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
		w.scaling_3d_scale = clampf(v.scale, 0.4, 1.0)
		w.msaa_3d = Viewport.MSAA_4X if v.effects >= 2 else (Viewport.MSAA_2X if v.effects == 1 else Viewport.MSAA_DISABLED)
	for k in v:
		if k.begins_with("vol_"):
			var i := AudioServer.get_bus_index("Master" if k == "vol_General" else k.trim_prefix("vol_"))
			if i >= 0:
				AudioServer.set_bus_volume_db(i, linear_to_db(maxf(0.0001, v[k]))); AudioServer.set_bus_mute(i, v[k] < 0.01)
	Bus.settings_changed.emit()

func buzz(ms: int, strength := 0.5) -> void:
	if v.vibration and OS.has_feature("mobile"): Input.vibrate_handheld(ms, strength)
