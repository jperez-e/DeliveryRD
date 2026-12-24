class_name Hud
extends CanvasLayer
## Capa de juego: solo lo esencial al conducir. Abre teléfono, pausa y resultados.
var game: Game
var root := UiKit.root()
var pad := TouchPad.new()
var mini := Minimap.new()
var money := UiKit.label("", 28, Pal.SOL, true)
var clock := UiKit.label("", 18, Pal.CREMA)
var speed := UiKit.label("0", 58, Color.WHITE, true)
var fuel := UiKit.bar(1, 100, Pal.TURQUESA, 9)
var cond := UiKit.bar(1, 1, Pal.CORAL, 9)
var order_box := PanelContainer.new()
var o_icon := UiKit.pic("paquete", 34)
var o_title := UiKit.label("", 19, Pal.CREMA, true)
var o_sub := UiKit.label("", 16, Color("b9cfdc"))
var o_time := UiKit.label("", 30, Pal.CREMA, true)
var o_care := UiKit.bar(1, 1, Pal.VERDE, 9)
var o_dist := UiKit.label("", 18, Pal.TURQUESA.lightened(0.3), true)
var goal := UiKit.label("", 16, Pal.CREMA)
var hint_box := PanelContainer.new()
var hint_l := UiKit.label("", 21, Pal.TINTA)
var toasts := VBoxContainer.new()
var banner_box: Control
var flash_r := ColorRect.new()
var perf := UiKit.label("", 14, Color.WHITE)
var phone: CanvasLayer
var pause_m: Control
var left := VBoxContainer.new()
var speed_box := VBoxContainer.new()
var _money_shown := 0.0
var _phone_dot := false
var _q := 0.0

func _ready() -> void:
	layer = 10; process_mode = PROCESS_MODE_ALWAYS
	add_child(root)
	flash_r.set_anchors_preset(Control.PRESET_FULL_RECT); flash_r.mouse_filter = Control.MOUSE_FILTER_IGNORE; flash_r.color = Color.TRANSPARENT; root.add_child(flash_r)
	pad.cam = game.cam; pad.tapped.connect(_tap); pad.process_mode = PROCESS_MODE_PAUSABLE; root.add_child(pad)
	mini.game = game; left.add_theme_constant_override("separation", 8)
	order_box.add_theme_stylebox_override("panel", UiKit.box(Color(Pal.TINTA, 0.82), 16, 12)); order_box.custom_minimum_size.x = 300
	var top := UiKit.row([o_icon, UiKit.grow(UiKit.col([o_title, o_sub], 0)), o_time], 10); o_title.clip_text = true; o_sub.clip_text = true; o_title.custom_minimum_size.x = 120
	order_box.add_child(UiKit.col([top, UiKit.row([UiKit.pic("copa", 18, Pal.CREMA), o_care, o_dist], 8)], 6))
	var gp := PanelContainer.new(); gp.add_theme_stylebox_override("panel", UiKit.box(Color(Pal.TINTA, 0.62), 12, 9)); goal.custom_minimum_size.x = 282; goal.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; gp.add_child(goal); gp.name = "Goal"
	for c in [mini, order_box, gp]: c.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN; c.mouse_filter = Control.MOUSE_FILTER_IGNORE; left.add_child(c)
	left.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(left)
	var mbox := UiKit.col([money, clock], -4); mbox.name = "M"; money.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; clock.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; root.add_child(mbox)
	for l in [money, clock, speed]: l.add_theme_constant_override("outline_size", 9); l.add_theme_color_override("font_outline_color", Color(Pal.TINTA, 0.8))
	var unit := UiKit.label("km/h", 15, Pal.CREMA); unit.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; speed.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for l in [unit]: l.add_theme_constant_override("outline_size", 6); l.add_theme_color_override("font_outline_color", Color(Pal.TINTA, 0.8))
	speed_box = UiKit.col([speed, unit, UiKit.row([UiKit.pic("gota", 16), fuel], 6), UiKit.row([UiKit.pic("llave", 16), cond], 6)], 1); speed_box.custom_minimum_size.x = 136; speed_box.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(speed_box)
	hint_box.add_theme_stylebox_override("panel", UiKit.box(Pal.SOL, 18, 14, 0, Pal.SOL.darkened(0.25), 5)); hint_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; hint_box.add_child(hint_l); hint_box.mouse_filter = Control.MOUSE_FILTER_IGNORE; hint_box.visible = false; root.add_child(hint_box)
	toasts.mouse_filter = Control.MOUSE_FILTER_IGNORE; toasts.add_theme_constant_override("separation", 6); root.add_child(toasts)
	root.add_child(perf); perf.add_theme_constant_override("outline_size", 5); perf.add_theme_color_override("font_outline_color", Color.BLACK)
	_money_shown = State.money
	Bus.toast.connect(toast); Bus.order_delivered.connect(_delivered); Bus.order_failed.connect(func(o: Order, w: String) -> void: toast("%s: %s" % [o.client, w], "aviso", Pal.CORAL))
	Bus.message.connect(func(f: String, t: String) -> void: banner(f, t, "mensaje"); Audio.play("mensaje"))
	Bus.level_up.connect(func(l: int) -> void: banner("¡Nivel %d!" % l, "Ganaste un punto de habilidad. Úsalo en Teléfono › Perfil.", "estrella", Pal.SOL); Audio.play("nivel"))
	Bus.mission_done.connect(func(m: MissionDef) -> void: toast("Misión cumplida: %s · %s" % [m.title, Economy.fmt(m.reward_money)], "trofeo", Pal.SOL))
	Bus.achievement.connect(func(a: AchievementDef) -> void: toast("Logro: %s · %s" % [a.name, Economy.fmt(a.reward)], "trofeo", Pal.TURQUESA))
	Bus.sector_unlocked.connect(func(id: String) -> void: banner("Zona abierta", "Ya puedes trabajar en %s." % Content.SECTOR_INFO[id].name, "mapa", Pal.TURQUESA))
	Bus.offers_changed.connect(func() -> void: _phone_dot = not game.orders.offers.is_empty() and game.orders.active.is_empty())
	Bus.settings_changed.connect(_place); root.resized.connect(_place); _place.call_deferred()

func _place() -> void:
	var m := UiKit.safe(root); var s := root.size
	left.position = Vector2(m.x + 20, m.y + 16)
	var mb: Control = root.get_node("M"); mb.position = Vector2(s.x - m.z - 440, m.y + 14); mb.size = Vector2(240, 60)
	speed_box.position = Vector2(s.x * 0.5 - 68 + (0.0 if not pad.touch() else 130.0), s.y - m.w - 158)
	if pad.touch() and s.x < 1400: speed_box.position.x = s.x * 0.5 + 66
	hint_box.position = Vector2(s.x / 2 - 290, m.y + 100); hint_box.size.x = 580
	toasts.position = Vector2(s.x / 2 - 260, m.y + 20); toasts.size.x = 520
	perf.position = Vector2(m.x + 24, s.y - 22)

func _process(dt: float) -> void:
	if not is_instance_valid(game) or game.bike.stats.is_empty(): return
	_money_shown = lerpf(_money_shown, State.money, 1 - exp(-8 * dt)); 
	_q -= dt
	if _q > 0: return
	_q = 0.066
	money.text = Economy.fmt(roundi(_money_shown)) if State.mode == "historia" else "%d entregas" % game.session.done
	var h := State.hour(); clock.text = "Día %d · %02d:%02d" % [State.day(), int(h), int(fmod(h, 1.0) * 60)]
	if game.session: clock.text = "Tiempo %s" % UiKit.time(maxf(0, game.session.time)); clock.add_theme_color_override("font_color", Pal.CORAL if game.session.time < 15 else Pal.CREMA); clock.add_theme_font_size_override("font_size", 26)
	speed.text = str(int(game.bike.kmh()))
	fuel.value = State.bike().fuel; cond.value = State.bike().condition
	fuel.modulate = Color.WHITE if State.bike().fuel > 18 else Pal.CORAL.lerp(Color.WHITE, 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.01))
	var o := game.orders.current(); order_box.visible = o != null
	if o:
		o_icon.texture = UiKit.icon(o.type.icon); o_icon.modulate = o.type.color.lightened(0.15)
		o_title.text = o.client if o.picked() else o.shop.name; o_sub.text = o.address if o.picked() else "Recoger %s" % o.item
		o_time.text = UiKit.time(o.time_left) if o.picked() else ""; o_time.add_theme_color_override("font_color", Pal.CORAL if o.picked() and o.time_left < 12 else Pal.CREMA)
		o_care.value = o.integrity; o_care.get_parent().visible = true; o_dist.text = _dist(game.route_len) + ("  1/%d" % game.orders.active.size() if game.orders.active.size() > 1 else "")
	var ms := Progression.mission(); var gp: Control = left.get_node("Goal"); gp.visible = ms != null and State.mode == "historia" and game.tutorial == null
	if gp.visible: goal.text = "%s  (%d/%d)" % [ms.goal, mini(int(Progression.progress()), ms.target), ms.target]
	elif game.session and game.session.challenge: gp.visible = true; goal.text = "%d de %d entregas%s" % [game.session.done, game.session.challenge.deliveries, (" · golpes %d/%d" % [game.session.hits, game.session.challenge.max_hits + 1]) if game.session.challenge.max_hits >= 0 else ""]
	_context()
	pad.pulse = "telefono" if _phone_dot or _force_pulse else ""
	perf.visible = Settings.v.show_fps
	if perf.visible: perf.text = "%d FPS · %.1f ms · %d dibujos · %dk tri · tráfico %d" % [Engine.get_frames_per_second(), 1000.0 / maxf(1, Engine.get_frames_per_second()), Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1000, game.traffic.active()]

func _dist(d: float) -> String: return "%d m" % (roundi(d / 10) * 10) if d < 1000 else "%.1f km" % (d / 1000)

func _context() -> void:
	var ic := ""; var tx := ""
	var o := game.orders.here()
	if game.bike.kmh() < 9 and game.bike.crash <= 0:
		if o: ic = "mano"; tx = "Entregar" if o.picked() else "Recoger"
		else:
			var s := game.service()
			if s: ic = {"bomba": "gota", "taller": "llave", "empresa": "oficina"}[s.kind]; tx = {"bomba": "Llenar tanque · %s" % Economy.fmt(Economy.fuel_cost()), "taller": "Entrar al taller", "empresa": "Tu empresa"}[s.kind]
	elif o: tx = ""
	if pad.action_icon != ic or pad.action_text != tx: pad.action_icon = ic; pad.action_text = tx; pad.queue_redraw()

func _tap(id: String) -> void:
	match id:
		"accion": game.act()
		"bocina": game.honk()
		"camara": game.next_view()
		"telefono": open_phone()
		"pausa": pause()

var _force_pulse := false
func pulse_phone(on: bool) -> void: _force_pulse = on
func hint(t: String) -> void:
	hint_box.visible = t != "" and phone == null and banner_box == null
	if hint_l.text != t: hint_l.text = t; hint_box.size.y = 0

func flash(c: Color) -> void: flash_r.color = c; create_tween().tween_property(flash_r, "color:a", 0.0, 0.6)

func toast(t: String, ic := "aviso", col := Pal.CREMA) -> void:
	for c in toasts.get_children(): if c.get_meta("t", "") == t: return
	if toasts.get_child_count() > 2: toasts.get_child(0).free()
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", UiKit.box(Color(Pal.TINTA, 0.9), 14, 10)); p.set_meta("t", t); p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(UiKit.row([UiKit.pic(ic, 26, col), _wrapped(t, 440)], 10)); toasts.add_child(p)
	p.modulate.a = 0; var tw := p.create_tween(); tw.tween_property(p, "modulate:a", 1.0, 0.18); tw.tween_interval(3.0); tw.tween_property(p, "modulate:a", 0.0, 0.4); tw.tween_callback(p.queue_free)

func _wrapped(t: String, w: float) -> Label: var l := UiKit.label(t, 18, Pal.CREMA, false, true); l.custom_minimum_size.x = w; return l

var _bq: Array = []
func banner(title: String, text: String, ic := "aviso", col := Pal.TURQUESA) -> void:
	if banner_box: _bq.append([title, text, ic, col]); return
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", UiKit.box(Pal.CREMA, 20, 16, 0, Color("d9c49c"), 6)); p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tl := UiKit.label(title, 24, Pal.TINTA, true); var tx := UiKit.label(text, 18, Color("35505f"), false, true); tx.custom_minimum_size.x = 440
	p.add_child(UiKit.row([UiKit.badge(ic, col, 58), UiKit.grow(UiKit.col([tl, tx], 0))], 14)); p.custom_minimum_size.x = 560
	banner_box = p; root.add_child(p); hint_box.visible = false
	p.position = Vector2(root.size.x / 2 - 280, -160); var tw := p.create_tween()
	tw.tween_property(p, "position:y", UiKit.safe(root).y + 96, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); tw.tween_interval(3.0 + text.length() * 0.022); tw.tween_property(p, "position:y", -190.0, 0.3)
	tw.tween_callback(func() -> void:
		p.queue_free(); banner_box = null
		if not _bq.is_empty(): var n: Array = _bq.pop_front(); banner(n[0], n[1], n[2], n[3]))

func _delivered(o: Order, r: Dictionary) -> void:
	flash(Color(1, 0.8, 0.2, 0.22))
	var line := func(a: String, b: int) -> Control: return UiKit.row([UiKit.grow(UiKit.label(a, 17, Color("35505f"))), UiKit.label(Economy.fmt(b), 18, Pal.TINTA, true)])
	var st := UiKit.stars(r.stars); st.alignment = BoxContainer.ALIGNMENT_CENTER
	var items := [st, UiKit.label("“%s”" % (o.type.lines[o.id % o.type.lines.size()] if r.stars >= 3 else ["Llegó tarde, mi hermano.", "Eso vino estrujado.", "Hay que tener más cuidado."][o.id % 3]), 17, Color("35505f")), line.call("Entrega" + (" (tarde)" if r.late else ""), r.pay)]
	if r.tip > 0: items.append(line.call("Propina", r.tip))
	if r.clean > 0: items.append(line.call("Manejo limpio", r.clean))
	if r.multi > 0: items.append(line.call("Ruta múltiple", r.multi))
	items.append(UiKit.row([UiKit.grow(UiKit.label("Total", 22, Pal.TINTA, true)), UiKit.label(Economy.fmt(r.total), 26, Color("0d7f6f"), true)])); items.append(UiKit.label("+%d XP%s%s" % [r.xp, "  ·  ¡Perfecta!" if r.perfect else "", "  ·  Racha %d" % game.orders.streak if game.orders.streak > 1 else ""], 16, Pal.CORAL, true))
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", UiKit.box(Pal.CREMA, 20, 16, 0, Color("d9c49c"), 6)); p.custom_minimum_size.x = 290; p.add_child(UiKit.col(items, 3)); p.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(p)
	var y := UiKit.safe(root).y + 104; var x := root.size.x - UiKit.safe(root).z - 316
	p.position = Vector2(root.size.x + 10, y); var tw := p.create_tween(); tw.tween_property(p, "position:x", x, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); tw.tween_interval(3.6); tw.tween_property(p, "position:x", root.size.x + 20.0, 0.25); tw.tween_callback(p.queue_free)

func _hide_hud(on: bool) -> void: for c in [pad, left, speed_box, root.get_node("M")]: c.visible = not on

func open_phone(tab := "") -> void:
	if phone or pause_m or game.session: return
	Controls.release(); get_tree().paused = true; _hide_hud(true); hint_box.visible = false; Audio.play("abrir")
	phone = load("res://ui/phone.gd").new(); phone.game = game; phone.start = tab if tab != "" else "pedidos"; add_child(phone)
	phone.closed.connect(func() -> void: phone.queue_free(); phone = null; get_tree().paused = false; _hide_hud(false); Audio.play("cerrar"))

func pause(quiet := false) -> void:
	if pause_m or phone or game._garage or not game.is_inside_tree(): return
	Controls.release(); get_tree().paused = true; _hide_hud(true)
	if State.mode == "historia": Save.write()
	if not quiet: Audio.play("abrir")
	pause_m = UiKit.root(0.72); add_child(pause_m)
	var close := func() -> void: pause_m.queue_free(); pause_m = null; get_tree().paused = false; _hide_hud(false)
	var items := [UiKit.label("Pausa", 44, Pal.SOL, true), UiKit.button("Seguir", close, Pal.TURQUESA, "acelerar", 62)]
	if State.mode == "historia": items.append(UiKit.button("Guardar partida", func() -> void: toast("Partida guardada" if Save.write() else "No se pudo guardar", "check"), Pal.MARINO.lightened(0.12), "check"))
	items.append(UiKit.button("Volver a la calle", func() -> void: close.call(); game.bike.recover(), Pal.MARINO.lightened(0.12), "mapa"))
	items.append(UiKit.button("Configuración", func() -> void: _settings(), Pal.MARINO.lightened(0.12), "ajustes"))
	items.append(UiKit.button("Salir al menú", func() -> void: leave(), Pal.CORAL, "casa"))
	var v := UiKit.col(items, 12); v.custom_minimum_size.x = 380; var c := CenterContainer.new(); c.set_anchors_preset(Control.PRESET_FULL_RECT); c.add_child(v); pause_m.add_child(c); pause_m.set_meta("close", close)

func leave() -> void:
	if State.mode != "historia": Session.restore()
	else: Save.write()
	Flow.menu()

func _settings() -> void:
	var s: CanvasLayer = load("res://ui/settings_panel.gd").new(); add_child(s); s.closed.connect(s.queue_free)

func back() -> void:
	if phone: phone.closed.emit()
	elif pause_m: (pause_m.get_meta("close") as Callable).call()
	elif game._garage: game._garage.closed.emit()
	else: pause()

func breakdown() -> void:
	banner("¡Se fue la cadena!", "Pasa por el taller: tu motor está pidiendo auxilio.", "llave", Pal.CORAL)
	var b := UiKit.button("Montar la cadena", func() -> void: pass, Pal.SOL, "llave", 74); b.set_anchors_preset(Control.PRESET_CENTER); b.position = root.size / 2 - Vector2(150, 0); b.custom_minimum_size.x = 300; root.add_child(b)
	var n := [0]
	b.pressed.connect(func() -> void:
		n[0] += 1; b.text = "¡Dale! %d de 5" % n[0]; Audio.play("taller", 1.0 + n[0] * 0.05)
		if n[0] >= 5: b.queue_free(); game.bike.frozen = false; State.bike().condition = maxf(State.bike().condition, 0.26); game.bike.refresh())

func show_result(r: Dictionary) -> void:
	Controls.release(); _hide_hud(true)
	var p := UiKit.root(0.75); add_child(p)
	var ok: bool = r.ok; var items := [UiKit.label(r.name, 26, Pal.CREMA, true)]
	if r.medal >= 0:
		items.append(UiKit.label("¡Superado!" if ok else "No se pudo", 46, Pal.SOL if ok else Pal.CORAL, true))
		var ms := []; for i in 3: ms.append(UiKit.pic("trofeo", 70, [Color("c98a55"), Color("cfd8dd"), Pal.SOL][i] if i < r.medal else Color("2c4a5f")))
		var h := UiKit.row(ms, 18); h.alignment = BoxContainer.ALIGNMENT_CENTER; items.append(h)
	else: items.append(UiKit.label(Economy.fmt(r.score), 58, Pal.SOL, true)); items.append(UiKit.label("%d entregas · mejor marca %s" % [r.done, Economy.fmt(r.best)], 20))
	if r.record and ok: items.append(UiKit.label("¡Nuevo récord!", 24, Pal.TURQUESA.lightened(0.3), true))
	for l in items: if l is Label: l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var again := {"mode": State.mode, "vehicle": State.current, "sector": game.session.sector, "challenge": game.session.challenge.id if game.session.challenge else ""}
	items.append(UiKit.button("Otra vez", func() -> void: Session.restore(); Flow.play(again.mode, again), Pal.TURQUESA, "acelerar", 62)); items.append(UiKit.button("Salir al menú", func() -> void: leave(), Pal.MARINO.lightened(0.12), "casa"))
	var v := UiKit.col(items, 12); v.custom_minimum_size.x = 420; var c := CenterContainer.new(); c.set_anchors_preset(Control.PRESET_FULL_RECT); c.add_child(v); p.add_child(c); Audio.play("nivel" if ok else "error")
