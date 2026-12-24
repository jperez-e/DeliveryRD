class_name TouchPad
extends Control
## Controles táctiles multitoque propios: cada dedo se sigue por separado, así que se puede
## acelerar, girar y tocar otro botón a la vez.
signal tapped(id: String)
var fingers := {}         ## índice -> id de botón, "joy" o "cam"
var joy_from := Vector2.ZERO
var joy := Vector2.ZERO
var cam: CameraRig
var pulse := ""
var action_icon := ""
var action_text := ""
var force_show := false
var _t := 0.0

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE
	Bus.settings_changed.connect(queue_redraw)

func touch() -> bool: return DisplayServer.is_touchscreen_available() or force_show

## id -> [centro, radio, icono, color]
func layout() -> Dictionary:
	var s := size; var k: float = Settings.v.ui_size; var m := UiKit.safe(self)
	var L := m.x + 24.0; var R := s.x - m.z - 24.0; var B := s.y - m.w - 22.0
	var lh: bool = Settings.v.left_handed
	var fx := func(x: float) -> float: return s.x - x if lh else x
	var d := {}
	if touch():
		if Settings.v.controls == "botones":
			d.izq = [Vector2(fx.call(L + 74 * k), B - 74 * k), 72 * k, "izquierda", Pal.MARINO]; d.der = [Vector2(fx.call(L + 234 * k), B - 74 * k), 72 * k, "derecha", Pal.MARINO]
			if lh: d.izq[0].x = s.x - (L + 234 * k); d.der[0].x = s.x - (L + 74 * k)
		d.gas = [Vector2(fx.call(R - 84 * k), B - 84 * k), 84 * k, "acelerar", Pal.TURQUESA]; d.freno = [Vector2(fx.call(R - 244 * k), B - 60 * k), 60 * k, "frenar", Pal.CORAL]
		d.bocina = [Vector2(fx.call(R - 40 * k), B - 222 * k), 38 * k, "bocina", Pal.MARINO]; d.camara = [Vector2(fx.call(R - 128 * k), B - 222 * k), 34 * k, "camara", Pal.MARINO]
	d.telefono = [Vector2(R - 122, m.y + 48), 34, "telefono", Pal.SOL]; d.pausa = [Vector2(R - 36, m.y + 48), 32, "pausa", Pal.MARINO]
	if action_icon != "": d.accion = [Vector2(s.x * 0.5, B - 84), 58, action_icon, Pal.SOL]
	return d

func _hit(p: Vector2) -> String:
	var best := ""; var bd := 1.0
	var l := layout()
	for id in l:
		var r: float = l[id][1] * (1.22 if id in ["gas", "freno", "izq", "der"] else 1.15)
		var q := p.distance_to(l[id][0]) / r
		if q < bd: bd = q; best = id
	return best

func _input(e: InputEvent) -> void:
	if not is_visible_in_tree() or get_tree().paused: return
	if e is InputEventScreenTouch:
		if e.pressed: _down(e.index, e.position)
		else: _up(e.index)
	elif e is InputEventScreenDrag: _move(e.index, e.position, e.relative)
	elif e is InputEventMouseButton and e.device != InputEvent.DEVICE_ID_EMULATION and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed: _down(99, e.position)
		else: _up(99)
	elif e is InputEventMouseMotion and e.device != InputEvent.DEVICE_ID_EMULATION and fingers.has(99): _move(99, e.position, e.relative)

func _down(i: int, p: Vector2) -> void:
	var id := _hit(p)
	if id in ["accion", "bocina", "camara", "telefono", "pausa"]: fingers[i] = id; tapped.emit(id); _apply(); return
	if id == "":
		var left := p.x < size.x * 0.42 if not Settings.v.left_handed else p.x > size.x * 0.58
		if touch() and Settings.v.controls == "joystick" and left and p.y > size.y * 0.32 and not "joy" in fingers.values(): id = "joy"; joy_from = p; joy = Vector2.ZERO
		else: id = "cam"
	fingers[i] = id; _apply()

func _move(i: int, p: Vector2, rel: Vector2) -> void:
	if not fingers.has(i): return
	match fingers[i]:
		"joy": joy = ((p - joy_from) / (90.0 * Settings.v.ui_size)).limit_length(1.0)
		"cam": if cam: cam.drag(rel)
		"izq", "der", "gas", "freno": # deslizar el dedo entre flechas vecinas
			var h := _hit(p)
			if h in ["izq", "der"] and fingers[i] in ["izq", "der"] or h in ["gas", "freno"] and fingers[i] in ["gas", "freno"]: fingers[i] = h
	_apply()

func _up(i: int) -> void:
	if fingers.get(i) == "joy": joy = Vector2.ZERO
	fingers.erase(i); _apply()

func release() -> void: fingers.clear(); joy = Vector2.ZERO; _apply()

func _apply() -> void:
	var f := fingers.values()
	Controls.t_throttle = 1.0 if "gas" in f else 0.0; Controls.t_brake = 1.0 if "freno" in f else 0.0
	Controls.t_steer = (float("der" in f) - float("izq" in f)) if not "joy" in f else signf(joy.x) * pow(absf(joy.x), 1.25)
	queue_redraw()

func _process(dt: float) -> void:
	_t += dt
	if pulse != "" or action_icon != "": queue_redraw()

func _notification(w: int) -> void:
	if w == NOTIFICATION_VISIBILITY_CHANGED and not is_visible_in_tree(): release()

func _draw() -> void:
	var l := layout(); var f := fingers.values()
	for id in l:
		var b: Array = l[id]; var r: float = b[1]; var on: bool = id in f; var c: Color = b[3]
		if pulse == id or id == "accion": r *= 1.0 + 0.07 * sin(_t * 6.0)
		var solid: bool = id in ["telefono", "pausa", "accion"]
		draw_circle(b[0] + Vector2(0, 5), r, Color(0, 0, 0, 0.22), true, -1, true)
		draw_circle(b[0], r, Color(c.lightened(0.2) if on else c, 0.95 if solid else (0.8 if on else 0.52)), true, -1, true)
		draw_circle(b[0], r - 2, Color(1, 1, 1, 0.55 if on else 0.3), false, 3.0, true)
		var s := r * 1.02; draw_texture_rect(UiKit.icon(b[2]), Rect2(b[0] - Vector2(s, s) / 2, Vector2(s, s)), false, Pal.TINTA if c == Pal.SOL else Color.WHITE)
	if l.has("accion"):
		var w := UiKit.TITLE.get_string_size(action_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x; var p: Vector2 = l.accion[0] + Vector2(-w / 2, -74)
		draw_string_outline(UiKit.TITLE, p, action_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, 9, Pal.TINTA); draw_string(UiKit.TITLE, p, action_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Pal.CREMA)
	if touch() and Settings.v.controls == "joystick":
		var k: float = 90.0 * Settings.v.ui_size; var m := UiKit.safe(self)
		var o := joy_from if "joy" in f else Vector2(m.x + 40 + k, size.y - 40 - k - m.w)
		if Settings.v.left_handed and not "joy" in f: o.x = size.x - o.x
		draw_circle(o, k, Color(Pal.MARINO, 0.42), true, -1, true); draw_circle(o, k, Color(1, 1, 1, 0.3), false, 3, true); draw_circle(o + joy * k * 0.75, k * 0.42, Color(Pal.CREMA, 0.8), true, -1, true)
