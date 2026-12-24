extends CanvasLayer
## Garaje: moto en 3D, compra, mejoras y personalización con vista previa inmediata.
signal closed
var in_game := false
var root := UiKit.root(1.0)
var vp := SubViewport.new()
var model := MotoModel.new()
var pivot := Node3D.new()
var body := MarginContainer.new()
var tabs := HBoxContainer.new()
var tab := "motos"
var sel := ""
var slot := "pintura"
var title := UiKit.label("", 34, Pal.CREMA, true)
var desc := UiKit.label("", 17, Color("b9cfdc"), false, true)
var cash := UiKit.label("", 26, Pal.SOL, true)
var stats_box := VBoxContainer.new()
var spin := 0.5
var _drag := false
var last_scroll: ScrollContainer

func _ready() -> void:
	layer = 30; process_mode = PROCESS_MODE_ALWAYS; sel = State.current; add_child(root); root.color = Color("123049")
	var m := UiKit.safe(root); var h := HBoxContainer.new(); h.set_anchors_preset(Control.PRESET_FULL_RECT); h.offset_left = m.x; h.offset_right = -m.z - 18; h.offset_top = 14; h.offset_bottom = -14; h.add_theme_constant_override("separation", 16); root.add_child(h)
	var vc := SubViewportContainer.new(); vc.stretch = true; vc.size_flags_horizontal = Control.SIZE_EXPAND_FILL; vc.size_flags_vertical = Control.SIZE_EXPAND_FILL; vp.own_world_3d = true; vp.msaa_3d = Viewport.MSAA_4X; vc.add_child(vp); vc.gui_input.connect(_rot)
	stats_box.add_theme_constant_override("separation", 4); var sp := UiKit.card(stats_box, Color(Pal.TINTA, 0.7), 12); var lc := UiKit.col([UiKit.row([UiKit.gap(16), UiKit.grow(UiKit.col([title, desc], 0))]), vc, UiKit.row([UiKit.gap(6), sp])], 8); lc.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(lc)
	var x := UiKit.button("", func() -> void: closed.emit(), Pal.CORAL, "cerrar", 50); x.custom_minimum_size.x = 60
	tabs.add_theme_constant_override("separation", 8); body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	for t in [["motos", "Motos"], ["mejoras", "Mejoras"], ["estilo", "Estilo"]]: var b := UiKit.button(t[1], func() -> void: tab = t[0]; refresh(), Pal.MARINO, "", 50); b.name = t[0]; tabs.add_child(b)
	var right := UiKit.col([UiKit.row([UiKit.grow(cash), x]), tabs, body], 10); right.custom_minimum_size.x = 590; h.add_child(right)
	RenderingServer.global_shader_parameter_set("noche", 0.0); RenderingServer.global_shader_parameter_set("mojado", 0.0)
	_scene(); refresh()

func _scene() -> void:
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color("123049"); e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color("dbe6f2"); e.environment.ambient_light_energy = 0.8; vp.add_child(e)
	var l := DirectionalLight3D.new(); l.rotation = Vector3(-0.9, 0.7, 0); l.light_energy = 1.25; l.shadow_enabled = true; l.light_color = Color("fff0d8"); vp.add_child(l)
	var k := MeshKit.new(); k.cyl(Vector3(0, -0.22, 0), 2.0, 1.9, 0.2, 32, Pal.TURQUESA.darkened(0.25), true, Color("1d4a68")); k.cyl(Vector3(0, -0.03, 0), 1.75, 1.75, 0.03, 32, Color("245a7c"))
	k.box(Vector3(0, 1.4, 3.2), Vector3(11, 3.4, 0.2), Color("2c6a8c")); for i in 5: k.wheel(Vector3(-3.2 + i * 0.05, 0.1 + i * 0.22, 2.6), 0.42, 0.2, Pal.NEGRO, Pal.METAL)
	k.box(Vector3(2.6, 0.5, 2.7), Vector3(1.6, 1.0, 0.7), Pal.CORAL); for i in 3: k.box(Vector3(2.6, 0.2 + i * 0.3, 2.34), Vector3(1.4, 0.22, 0.03), Pal.CREMA)
	var g := MeshInstance3D.new(); g.mesh = k.commit(); vp.add_child(g); vp.add_child(pivot); pivot.add_child(model); var c := Camera3D.new(); c.position = Vector3(0, 1.45, -4.2); vp.add_child(c); c.look_at(Vector3(0, 0.72, 0)); c.fov = 42; pivot.rotation.y = 0.6

func _rot(e: InputEvent) -> void:
	if e is InputEventMouseButton: _drag = e.pressed
	elif e is InputEventMouseMotion and _drag: pivot.rotation.y += e.relative.x * 0.01; spin = 0.0
func _process(dt: float) -> void: pivot.rotation.y += dt * spin * 0.7; model.pose(dt, 0.0, 0.0, sin(Time.get_ticks_msec() * 0.0006) * 0.4, 0.8, false)
func _unhandled_input(e: InputEvent) -> void: if e.is_action_pressed("pausa"): get_viewport().set_input_as_handled(); closed.emit()

func refresh(preview := "") -> void:
	var keep := last_scroll.scroll_vertical if last_scroll else 0
	cash.text = Economy.fmt(State.money); for b in tabs.get_children(): UiKit.tint(b, Pal.TURQUESA if b.name == tab else Pal.MARINO)
	var d := Content.vehicle(sel); title.text = d.name; desc.text = d.desc
	var look := State.look(sel)
	if preview != "": look = _with(look, Content.get_def("cosmetics", preview))
	model.build(d.style, look, true); UiKit.clear(stats_box)
	var s := State.vehicle_stats(sel, true)
	for q in [["Velocidad", s.top_speed / 31.0, "%d km/h" % int(s.top_speed * 3.6)], ["Aceleración", s.accel / 14.0, ""], ["Frenos", s.brake / 25.0, ""], ["Maniobra", s.handling * s.grip / 1.9, ""], ["Estabilidad", s.stability / 2.3, ""], ["Carga", s.capacity / 6.0, "%d bulto%s" % [s.capacity, "" if s.capacity == 1 else "s"]], ["Rendimiento", 0.55 / s.fuel_use, ""]]: var a := UiKit.label(q[0], 15, Color("b9cfdc")); a.custom_minimum_size.x = 100; var n := UiKit.label(q[2], 14, Pal.CREMA); n.custom_minimum_size.x = 74; stats_box.add_child(UiKit.row([a, UiKit.bar(q[1], 1.0, Pal.SOL, 9), n], 8))
	UiKit.clear(body); call("_" + tab); if keep > 0 and last_scroll: last_scroll.set_deferred("scroll_vertical", keep)

func _with(l: Dictionary, c: CosmeticDef) -> Dictionary:
	match c.slot:
		"pintura": l.paint = c.color if c.id != "pintura_fabrica" else Content.vehicle(sel).paint
		"casco": l.helmet = [c.color, c.color2, c.shape]
		"uniforme": l.shirt = [c.color, c.color2]
		"mochila": l.bag = [c.color, c.color2]
		"caja": l.box = [c.color, c.color2]
		"diseno": l.design = c.shape; l.design_color = c.color; l.design_color2 = c.color2
	return l

func _list(items: Array) -> void: last_scroll = UiKit.scroll(UiKit.col(items, 9)); body.add_child(last_scroll)

func _motos() -> void:
	var items := []
	var vs := Content.list("vehicles"); vs.sort_custom(func(a, b) -> bool: return a.price < b.price)
	for v: VehicleDef in vs:
		var own := State.garage.has(v.id); var b: Button
		if own and State.current == v.id: b = UiKit.button("En uso", func() -> void: pass, Pal.TURQUESA, "check", 50); b.disabled = true
		elif own: b = UiKit.button("Usar", func() -> void: State.current = v.id; sel = v.id; Bus.vehicle_changed.emit(); refresh(), Pal.TURQUESA, "", 50)
		else: b = UiKit.button(Economy.fmt(v.price) if State.level >= v.level else "Nivel %d" % v.level, func() -> void: if Economy.buy_vehicle(v.id): Audio.play("nivel"); sel = v.id; refresh(), Pal.SOL, "", 50); b.disabled = State.level < v.level or not Economy.can(v.price)
		var see := UiKit.button("Ver", func() -> void: sel = v.id; refresh(), Pal.MARINO.lightened(0.1), "", 50)
		items.append(UiKit.card(UiKit.row([UiKit.badge("casco" if v.style != "carga" else "paquete", v.paint, 50), UiKit.grow(UiKit.col([UiKit.label(v.name, 20, Pal.CREMA, true), UiKit.label("%d km/h · %d bulto%s · mantenimiento %s" % [int(v.top_speed * 3.6), v.capacity, "" if v.capacity == 1 else "s", ["bajo", "medio", "alto"][0 if v.upkeep < 70 else (1 if v.upkeep < 100 else 2)]], 15, Color("b9cfdc"))], 0)), see, b]), Color("245374") if sel == v.id else Color("1c4260")))
	if State.garage.has(sel):
		var g: Dictionary = State.garage[sel]; var rc := Economy.repair_cost(sel); var b := UiKit.button("Reparar %s" % Economy.fmt(rc) if rc > 0 else "Como nueva", func() -> void: if Economy.repair(sel) > 0: Audio.play("taller"); Bus.vehicle_changed.emit(); refresh(), Pal.CORAL, "llave", 50); b.disabled = rc <= 0 or State.money <= 0
		items.append(UiKit.card(UiKit.row([UiKit.grow(UiKit.col([UiKit.label("Estado %d %%" % int(g.condition * 100), 18, Pal.CREMA, true), UiKit.bar(g.condition, 1, Pal.CORAL)], 5)), b])))
	_list(items)

func _mejoras() -> void:
	if not State.garage.has(sel): _list([UiKit.label("Compra esta moto para poder mejorarla.", 19, Color("b9cfdc"))]); return
	var items := []
	for u: UpgradeDef in Content.list("upgrades"):
		var n := int(State.garage[sel].up.get(u.id, 0)); var c := Economy.upgrade_cost(sel, u.id); var b := UiKit.button("Máximo" if c < 0 else Economy.fmt(c), func() -> void: if Economy.buy_upgrade(sel, u.id): Audio.play("taller"); refresh(), Pal.SOL, "", 50); b.disabled = c < 0 or not Economy.can(c); b.custom_minimum_size.x = 130
		var dots := []; for i in u.costs.size(): var p := Panel.new(); p.custom_minimum_size = Vector2(34, 9); p.add_theme_stylebox_override("panel", UiKit.box(Pal.TURQUESA if i < n else Color("0f2a3f"), 4, 0)); p.size_flags_vertical = Control.SIZE_SHRINK_CENTER; dots.append(p)
		items.append(UiKit.card(UiKit.row([UiKit.badge(u.icon, Pal.MARINO, 48), UiKit.grow(UiKit.col([UiKit.label(u.name, 19, Pal.CREMA, true), UiKit.label(u.desc, 15, Color("b9cfdc")), UiKit.row(dots, 5)], 2)), b]), Color("1c4260"), 10))
	_list(items)

func _estilo() -> void:
	var sl := HBoxContainer.new(); sl.add_theme_constant_override("separation", 5)
	for s in [["pintura", "Pintura"], ["diseno", "Diseño"], ["caja", "Caja"], ["casco", "Casco"], ["uniforme", "Ropa"], ["mochila", "Mochila"]]: var b := UiKit.button(s[1], func() -> void: slot = s[0]; refresh(), Pal.TURQUESA if slot == s[0] else Pal.MARINO, "", 44); b.add_theme_font_size_override("font_size", 16); sl.add_child(UiKit.grow(b))
	var items := [sl]; var cs := Content.list("cosmetics").filter(func(c) -> bool: return c.slot == slot); cs.sort_custom(func(a, b) -> bool: return a.price < b.price)
	var bike_slot := slot in ["pintura", "caja", "diseno"]
	for c: CosmeticDef in cs:
		var own: bool = c.id in State.owned_items; var using: bool = (State.garage.get(sel, {}).get(slot, "") if bike_slot else State.gear.get(slot, "")) == c.id
		var b := UiKit.button("Puesto" if using else ("Poner" if own else (Economy.fmt(c.price) if State.level >= c.level else "Nivel %d" % c.level)), func() -> void:
			if State.garage.has(sel): State.current = sel
			if Economy.buy_cosmetic(c.id): Economy.equip(c.id); Audio.play("confirmar"); Bus.vehicle_changed.emit()
			refresh(), Pal.TURQUESA if own else Pal.SOL, "", 48); b.disabled = using or not own and (State.level < c.level or not Economy.can(c.price)); b.custom_minimum_size.x = 124
		var sw := Panel.new(); sw.custom_minimum_size = Vector2(46, 46); sw.add_theme_stylebox_override("panel", UiKit.box(c.color if c.id != "pintura_fabrica" else Content.vehicle(sel).paint, 12, 0, 5, c.color2))
		items.append(UiKit.card(UiKit.row([sw, UiKit.grow(UiKit.label(c.name, 19, Pal.CREMA, true)), UiKit.button("Ver", func() -> void: refresh(c.id), Pal.MARINO.lightened(0.1), "", 48), b]), Color("1c4260"), 8))
	_list(items)
