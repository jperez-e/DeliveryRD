extends Node3D
## Menú principal sobre la ciudad viva.
var ui := CanvasLayer.new()
var root := UiKit.root()
var page: Control
var cam := Camera3D.new()
var model := MotoModel.new()
var day := DayCycle.new()
var t := 0.0
var overlay: Node

func _ready() -> void:
	name = "Menu"; Controls.setup(); Events.active = []
	if Session.backup.is_empty() and State.mode != "historia": State.mode = "historia"; State.active = false
	var w := World.new(); add_child(w); add_child(day); day.set_meta("h", 17.4)
	cam.fov = 48; cam.far = 1400; add_child(cam); cam.make_current(); add_child(model); model.position = Vector3(-218.4, 0, -36.4); model.rotation.y = 0.35
	var last := Save.latest()
	if not State.active and last > 0: Save.read(last)
	_look(); Bus.look_changed.connect(_look); Bus.vehicle_changed.connect(_look)
	add_child(ui)
	var g := Gradient.new(); g.colors = PackedColorArray([Color(Pal.TINTA, 0.86), Color(Pal.TINTA, 0.6), Color(Pal.TINTA, 0.0)]); g.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	var gt := GradientTexture2D.new(); gt.gradient = g; gt.width = 128; gt.height = 4
	var scrim := TextureRect.new(); scrim.texture = gt; scrim.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE; scrim.set_anchors_preset(Control.PRESET_LEFT_WIDE); scrim.anchor_right = 0.62; ui.add_child(scrim)
	ui.add_child(root); home()
	if Diag.crashed_before and not Content.has_meta("avisado"): Content.set_meta("avisado", 1); _notice("La última vez el juego se cerró de golpe. El registro está guardado en Configuración › Diagnóstico.")

func _look() -> void: model.build(State.bike_def().style, State.look(), true)
func _process(dt: float) -> void:
	t += dt; model.pose(dt, 0, 0, sin(t * 0.5) * 0.35, 0.0, false)
	var a := sin(t * 0.11) * 0.22; cam.position = model.position + Vector3(sin(a + 2.7) * 4.7, 1.35 + sin(t * 0.2) * 0.1, cos(a + 2.7) * 4.7); cam.look_at(model.position + Vector3(0, 0.95, 0) + cam.basis.x * -1.15)
	var keep := State.minute; State.minute = 17.4 * 60; day.update(dt, model.position, cam.position); State.minute = keep

func _show(c: Control) -> void:
	if page: page.queue_free()
	page = c; root.add_child(c)

func _panel(items: Array, w := 400) -> Control:
	var m := UiKit.safe(root); var v := UiKit.col(items, 10); v.custom_minimum_size.x = w; v.set_anchors_preset(Control.PRESET_LEFT_WIDE); v.offset_left = 56 + m.x; v.offset_top = 26; v.offset_bottom = -26; v.offset_right = v.offset_left + w; v.alignment = BoxContainer.ALIGNMENT_CENTER; return v

func home() -> void:
	var title := UiKit.label("DELIVERY RD", 74, Pal.SOL, true); title.add_theme_constant_override("outline_size", 16); title.add_theme_color_override("font_outline_color", Pal.TINTA); var sub := UiKit.label("Cada entrega cuenta", 25, Pal.CREMA, true); sub.add_theme_constant_override("outline_size", 9); sub.add_theme_color_override("font_outline_color", Pal.TINTA)
	var i := [title, sub, UiKit.gap(0, 6)]; var last := Save.latest(); var dark := Pal.MARINO
	if last > 0: i.append(UiKit.button("Continuar · día %d, %s" % [State.day(), Economy.fmt(State.money)] if State.active else "Continuar", _continue.bind(last), Pal.TURQUESA, "acelerar", 66))
	i.append(UiKit.button("Nueva partida" if last > 0 else "Empezar", slots, Pal.TURQUESA if last == 0 else dark, "casco", 66 if last == 0 else 54)); i.append(UiKit.button("Entregas rápidas", quick, Pal.CORAL, "reloj"))
	if last > 0: i.append(UiKit.button("Partidas guardadas", slots.bind(true), dark, "historial")); i.append(UiKit.button("Garaje", garage, dark, "llave"))
	var st := UiKit.button("Configuración", settings, dark, "ajustes"); var cr := UiKit.button("Créditos", credits, dark, "estrella")
	i.append(UiKit.row([UiKit.grow(st), UiKit.grow(cr)], 10)); if not OS.has_feature("mobile"): i.append(UiKit.button("Salir", func() -> void: Flow.quit(), dark, "", 46))
	i.append(UiKit.label("v%s · funciona sin Internet" % Diag.version(), 15, Pal.CREMA)); _show(_panel(i, 430))

func slots(load_only := false) -> void:
	var i := [UiKit.label("Partidas guardadas" if load_only else "Elige una ranura", 36, Pal.SOL, true)]
	for s in range(1, Save.SLOTS + 1):
		var d := Save.peek(s) if Save.exists(s) else {}; var row := []
		if d.is_empty(): row = [UiKit.grow(UiKit.col([UiKit.label("Ranura %d" % s, 20, Pal.CREMA, true), UiKit.label("Vacía" if not Save.exists(s) else "Archivo dañado", 16, Color("b9cfdc"))], 0))]
		else: row = [UiKit.grow(UiKit.col([UiKit.label("Ranura %d · nivel %d" % [s, int(d.data.level)], 20, Pal.CREMA, true), UiKit.label("%s · %d entregas · %s" % [Economy.fmt(int(d.data.money)), int(d.data.stats.get("deliveries", 0)), str(d.when).replace("T", " ").left(16)], 16, Color("b9cfdc"))], 0))]
		if load_only:
			if not d.is_empty(): row.append(UiKit.button("Cargar", func() -> void: if Save.read(s): Flow.play(), Pal.TURQUESA)); row.append(UiKit.button("", func() -> void: _confirm("¿Borrar la partida de la ranura %d? No se puede deshacer." % s, "Borrar", _erase.bind(s)), Pal.CORAL, "cerrar"))
		else: row.append(UiKit.button("Empezar" if d.is_empty() else "Reemplazar", _ask_new.bind(s, d.is_empty()), Pal.TURQUESA if d.is_empty() else Pal.CORAL))
		i.append(UiKit.card(UiKit.row(row), Color(Pal.MARINO, 0.94)))
	i.append(UiKit.button("Volver", home, Pal.MARINO)); _show(_panel(i, 540))

func _new(s: int) -> void:
	Save.erase(s); Save.slot = s; State.reset(); State.active = true
	var e := LineEdit.new(); e.placeholder_text = "Tu nombre o apodo"; e.max_length = 16; e.custom_minimum_size.y = 56
	_show(_panel([UiKit.label("¿Cómo te dicen?", 36, Pal.SOL, true), e, UiKit.button("¡A la calle!", func() -> void:
		if e.text.strip_edges() != "": State.player_name = e.text.strip_edges()
		Flow.play(), Pal.TURQUESA, "acelerar", 66), UiKit.button("Volver", func() -> void: State.active = false; home(), Pal.MARINO)], 440))

var q_sector := "barrio"; var q_vehicle := "guaraguao"
func quick() -> void:
	var i := [UiKit.label("Entregas rápidas", 36, Pal.SOL, true), UiKit.label("Tres minutos, moto prestada. No afecta tu historia.", 17)]; var r1 := HBoxContainer.new(); var r2 := HBoxContainer.new()
	for s in CityLayout.SECTORS: var b := UiKit.button(Content.SECTOR_INFO[s].name.trim_prefix("El ").trim_prefix("Los ").trim_prefix("Zona "), func() -> void: q_sector = s; quick(), Pal.TURQUESA if q_sector == s else Pal.MARINO, "", 48); b.add_theme_font_size_override("font_size", 16); r1.add_child(UiKit.grow(b))
	for v: VehicleDef in Content.list("vehicles"): r2.add_child(UiKit.grow(UiKit.button(v.name.get_slice(" ", 0), func() -> void: q_vehicle = v.id; quick(), Pal.TURQUESA if q_vehicle == v.id else Pal.MARINO, "", 48)))
	i.append_array([r1, r2, UiKit.button("Arrancar · mejor marca %s" % Economy.fmt(int(State.records.get("r_" + q_sector, 0))), func() -> void: Flow.play("rapida", {"mode": "rapida", "sector": q_sector, "vehicle": q_vehicle}), Pal.CORAL, "acelerar", 62), UiKit.label("Desafíos", 26, Pal.SOL, true)])
	var cs := []
	for c: ChallengeDef in Content.list("challenges"):
		var m := int(State.records.get("d_" + c.id, 0)); var tr := []; for k in 3: tr.append(UiKit.pic("trofeo", 22, [Color("c98a55"), Color("cfd8dd"), Pal.SOL][k] if k < m else Color("35546b")))
		cs.append(UiKit.card(UiKit.row([UiKit.grow(UiKit.col([UiKit.row([UiKit.label(c.name, 18, Pal.CREMA, true)] + tr, 5), UiKit.label(c.desc, 15, Color("b9cfdc"), false, true)], 0)), UiKit.button("Jugar", func() -> void: Flow.play("desafio", {"mode": "desafio", "challenge": c.id}), Pal.TURQUESA, "", 48)]), Color(Pal.MARINO, 0.94), 9))
	var sc := UiKit.scroll(UiKit.col(cs, 7)); sc.custom_minimum_size.y = 210; i.append(sc); i.append(UiKit.button("Volver", home, Pal.MARINO, "", 48)); _show(_panel(i, 620))

func garage() -> void: root.visible = false; overlay = load("res://ui/garage.gd").new(); add_child(overlay); overlay.closed.connect(_garage_closed)
func _garage_closed() -> void:
	overlay.queue_free(); overlay = null; root.visible = true
	if State.active: Save.write()
	home()
func _continue(s: int) -> void:
	if not State.active: Save.read(s)
	Flow.play()
func _erase(s: int) -> void:
	Save.erase(s)
	if Save.slot == s: State.reset()
	slots(true)
func _ask_new(s: int, empty: bool) -> void:
	if empty: _new(s)
	else: _confirm("La ranura %d ya tiene una partida. ¿Empezar de nuevo y reemplazarla?" % s, "Reemplazar", _new.bind(s))
func settings() -> void: overlay = load("res://ui/settings_panel.gd").new(); add_child(overlay); overlay.closed.connect(func() -> void: overlay.queue_free(); overlay = null)

func credits() -> void:
	var t := "Diseño, código, modelos, iconos y ciudad: originales de Delivery RD.\n\nMotor: Godot Engine (licencia MIT).\nTipografías: Lilita One y Nunito (SIL OFL 1.1).\nSonidos CC0 de OpenGameArt: domasx2, ezduzziteh, kresiek-the-furry, rubberduck, Kenney, ggbotnet, ignasd, isaiah658, wolfgang y StarNinjas.\n\nPuerto Caoba y todos sus comercios y personajes son ficticios. La economía del juego no representa precios ni salarios reales.\n\nEn la calle de verdad: casco siempre, respeta los semáforos y nunca uses el teléfono al conducir."
	_show(_panel([UiKit.label("Créditos", 36, Pal.SOL, true), UiKit.card(UiKit.label(t, 17, Pal.CREMA, false, true), Color(Pal.MARINO, 0.94)), UiKit.button("Volver", home, Pal.MARINO)], 580))

func _notice(m: String) -> void: _dialog(m, [UiKit.button("Entendido", func() -> void: _close(), Pal.TURQUESA)])
func _confirm(m: String, yes: String, cb: Callable) -> void: _dialog(m, [UiKit.button("Cancelar", func() -> void: _close(), Pal.MARINO.lightened(0.1)), UiKit.button(yes, func() -> void: _close(); cb.call(), Pal.CORAL)])
func _close() -> void: if overlay: overlay.queue_free(); overlay = null
func _dialog(m: String, bs: Array) -> void:
	overlay = CanvasLayer.new(); overlay.layer = 50; add_child(overlay); var d := UiKit.root(0.6); overlay.add_child(d); var c := CenterContainer.new(); c.set_anchors_preset(Control.PRESET_FULL_RECT); d.add_child(c); var h := UiKit.row(bs.map(func(b) -> Control: return UiKit.grow(b))); var p := UiKit.card(UiKit.col([UiKit.label(m, 21, Pal.CREMA, false, true), h], 18), Pal.MARINO, 22); p.custom_minimum_size.x = 520; c.add_child(p)
func _notification(w: int) -> void:
	if w == NOTIFICATION_WM_GO_BACK_REQUEST:
		if overlay and overlay.has_signal("closed"): overlay.closed.emit()
		elif overlay: _close()
		else: home()
