extends CanvasLayer
## Configuración: juego, controles, gráficos, sonido y diagnóstico.
signal closed
var root := UiKit.root(0.85)
var body := MarginContainer.new()
var side := VBoxContainer.new()
var tab := "Controles"
var status := ""

func _ready() -> void:
	layer = 60; process_mode = PROCESS_MODE_ALWAYS; add_child(root)
	var f := PanelContainer.new(); f.add_theme_stylebox_override("panel", UiKit.box(Pal.TINTA, 26, 18, 4, Color("2b4c66"))); f.set_anchors_preset(Control.PRESET_FULL_RECT); f.offset_left = 90; f.offset_right = -90; f.offset_top = 24; f.offset_bottom = -24; root.add_child(f)
	side.add_theme_constant_override("separation", 8); side.custom_minimum_size.x = 190
	for t in ["Controles", "Cámara", "Gráficos", "Sonido", "Diagnóstico"]: var b := UiKit.button(t, func() -> void: tab = t; refresh(), Pal.MARINO, "", 54); b.name = t; side.add_child(b)
	var x := UiKit.button("Listo", func() -> void: closed.emit(), Pal.SOL, "check", 54); side.add_child(UiKit.gap(0, 10)); side.add_child(x)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL; f.add_child(UiKit.row([side, UiKit.grow(body)], 20)); refresh()

func _unhandled_input(e: InputEvent) -> void: if e.is_action_pressed("pausa"): get_viewport().set_input_as_handled(); closed.emit()
func _line(t: String, c: Control) -> Control: var l := UiKit.label(t, 20); l.custom_minimum_size.x = 250; return UiKit.card(UiKit.row([l, UiKit.grow(c)], 16), Color("173a56"), 10)
func _opts(k: String, o: Array) -> Control:
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 8)
	for q in o: var b := UiKit.button(q[1], func() -> void: Settings.put(k, q[0]); refresh(), Pal.TURQUESA if Settings.v[k] == q[0] else Pal.MARINO.lightened(0.06), "", 46); b.add_theme_font_size_override("font_size", 18); h.add_child(UiKit.grow(b))
	return h
func _sw(k: String) -> Control: return _opts(k, [[true, "Sí"], [false, "No"]])
func _sl(k: String, a: float, b: float) -> Control: var s := HSlider.new(); s.min_value = a; s.max_value = b; s.step = 0.05; s.value = Settings.v[k]; s.custom_minimum_size = Vector2(200, 44); s.value_changed.connect(func(x: float) -> void: Settings.v[k] = x; Settings.apply()); s.drag_ended.connect(func(_c) -> void: Settings.store()); return s

func refresh() -> void:
	UiKit.clear(body); for b in side.get_children(): if b is Button and b.name in ["Controles", "Cámara", "Gráficos", "Sonido", "Diagnóstico"]: UiKit.tint(b, Pal.TURQUESA if b.name == tab else Pal.MARINO)
	var i := []
	match tab:
		"Controles": i = [_line("Dirección", _opts("controls", [["botones", "Botones"], ["joystick", "Joystick"]])), _line("Sensibilidad al girar", _sl("steer_sens", 0.5, 1.5)), _line("Tamaño de los controles", _sl("ui_size", 0.75, 1.35)), _line("Ayuda para enderezar", _sw("assist")), _line("Recoger y entregar solo al parar", _sw("auto_action")), _line("Modo zurdo", _sw("left_handed")), _line("Vibración", _sw("vibration"))]
		"Cámara": i = [_line("Distancia", _opts("cam_dist", [[0, "Cerca"], [1, "Media"], [2, "Lejos"]])), _line("Sensibilidad", _sl("cam_sens", 0.4, 1.8)), _line("Cámara tranquila", _sw("cam_calm")), UiKit.label("La cámara tranquila quita la inclinación, los temblores y el cambio de campo de visión.", 17, Color("b9cfdc"), false, true)]
		"Gráficos": i = [_line("Calidad", _opts("quality", [["bajo", "Baja"], ["medio", "Media"], ["alto", "Alta"]])), _line("Límite de FPS", _opts("fps", [[30, "30 ahorro"], [60, "60"], [90, "90"], [120, "120"]])), _line("Resolución 3D", _sl("scale", 0.5, 1.0)), _line("Sombras", _opts("shadows", [[0, "No"], [1, "Medias"], [2, "Altas"]])), _line("Tráfico y peatones", _sl("traffic", 0.2, 1.0)), _line("Efectos", _opts("effects", [[0, "Pocos"], [1, "Medios"], [2, "Todos"]])), _line("Distancia de visión", _sl("distance", 140, 420)), _line("Mostrar rendimiento", _sw("show_fps"))]
		"Sonido":
			for q in [["General", "General"], ["Motor", "Motor"], ["Freno", "Frenos y derrape"], ["Bocina", "Bocina"], ["Trafico", "Tráfico"], ["Lluvia", "Lluvia"], ["Notificaciones", "Avisos"], ["Ambiente", "Ambiente"], ["Interaccion", "Botones y objetos"]]: i.append(_line(q[1], _sl("vol_" + q[0], 0.0, 1.0)))
			i.append(UiKit.label("El canal de música está listo, pero esta versión no incluye canciones.", 17, Color("b9cfdc"), false, true))
		"Diagnóstico":
			var d := Diag.info(); var g := GridContainer.new(); g.columns = 2; g.add_theme_constant_override("h_separation", 24)
			for k in d: g.add_child(UiKit.label(k.replace("_", " ").capitalize(), 15, Color("8fb0c4"))); var v := UiKit.label(str(d[k]), 15); v.clip_text = true; g.add_child(UiKit.grow(v))
			var t := Diag.self_test(); var bad := t.keys().filter(func(k) -> bool: return not t[k] and k != "tactil")
			i = [UiKit.row([UiKit.button("Exportar archivos", _export, Pal.TURQUESA, "documento"), UiKit.button("Copiar resumen", func() -> void: DisplayServer.clipboard_set("\n\n".join(PackedStringArray([Diag.files()["Diagnostico-Dispositivo.json"], Diag.files()["Registro-Errores.txt"].right(6000)]))); status = "Copiado. Pégalo en un mensaje o nota."; refresh(), Pal.MARINO.lightened(0.1), "mensaje"), UiKit.button("Actualizar", refresh, Pal.MARINO.lightened(0.1))])]
			if status != "": i.append(UiKit.label(status, 17, Pal.SOL, false, true))
			i.append(UiKit.label("Autoprueba: %s" % ("todo bien" if bad.is_empty() else "revisar " + ", ".join(PackedStringArray(bad))), 18, Pal.VERDE.lightened(0.3) if bad.is_empty() else Pal.CORAL, true)); i.append(UiKit.card(g, Color("173a56"), 12))
			if Diag.crashed_before: i.append(UiKit.label("La sesión anterior se cerró de golpe. Su registro va incluido al exportar.", 17, Pal.CORAL.lightened(0.2), false, true))
	body.add_child(UiKit.scroll(UiKit.col(i, 9)))

func _export() -> void:
	var r := Diag.export_all()
	status = ("Guardado en %s" % r.path + ("" if r.shared else " (carpeta interna: usa «Copiar resumen» para enviarlo)")) if r.ok else "No se pudo escribir. Usa «Copiar resumen»."
	refresh()
