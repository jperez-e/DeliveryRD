class_name Controls
## Entrada unificada: táctil, teclado y mando.
static var t_throttle := 0.0
static var t_brake := 0.0
static var t_steer := 0.0
static var bot := {}      ## las pruebas conducen por aquí
const KEYS := {"acelerar": [KEY_W, KEY_UP], "frenar": [KEY_S, KEY_DOWN, KEY_SPACE], "izquierda": [KEY_A, KEY_LEFT], "derecha": [KEY_D, KEY_RIGHT], "accion": [KEY_E, KEY_ENTER], "bocina": [KEY_H], "camara": [KEY_C], "telefono": [KEY_TAB, KEY_M], "recuperar": [KEY_R], "pausa": [KEY_ESCAPE, KEY_P]}
const PAD := {"accion": JOY_BUTTON_A, "bocina": JOY_BUTTON_LEFT_STICK, "camara": JOY_BUTTON_Y, "telefono": JOY_BUTTON_BACK, "recuperar": JOY_BUTTON_X, "pausa": JOY_BUTTON_START}
const AXIS := {"acelerar": [JOY_AXIS_TRIGGER_RIGHT, 1.0], "frenar": [JOY_AXIS_TRIGGER_LEFT, 1.0], "izquierda": [JOY_AXIS_LEFT_X, -1.0], "derecha": [JOY_AXIS_LEFT_X, 1.0]}

static func setup() -> void:
	for a in KEYS:
		if InputMap.has_action(a): continue
		InputMap.add_action(a, 0.12)
		for k in KEYS[a]: var e := InputEventKey.new(); e.physical_keycode = k; InputMap.action_add_event(a, e)
		if PAD.has(a): var e := InputEventJoypadButton.new(); e.button_index = PAD[a]; InputMap.action_add_event(a, e)
		if AXIS.has(a): var e := InputEventJoypadMotion.new(); e.axis = AXIS[a][0]; e.axis_value = AXIS[a][1]; InputMap.action_add_event(a, e)

static func release() -> void: t_throttle = 0.0; t_brake = 0.0; t_steer = 0.0
static func throttle() -> float: return bot.throttle if not bot.is_empty() else maxf(t_throttle, Input.get_action_strength("acelerar"))
static func brake() -> float: return bot.brake if not bot.is_empty() else maxf(t_brake, Input.get_action_strength("frenar"))
static func steer() -> float:
	if not bot.is_empty(): return bot.steer
	var k := Input.get_axis("izquierda", "derecha")
	return clampf((t_steer if absf(t_steer) > absf(k) else k) * lerpf(0.75, 1.25, Settings.v.steer_sens - 0.5), -1, 1)
