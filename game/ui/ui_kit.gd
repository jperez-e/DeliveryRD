class_name UiKit
## Lenguaje visual de la interfaz: tarjetas crema sobre azul marino, botones con labio inferior.
const TITLE := preload("res://assets/fonts/LilitaOne-Regular.ttf")
static var _body: FontVariation
static var _theme: Theme
static var _icons := {}

static func body(weight := 700) -> Font:
	if _body == null: _body = FontVariation.new(); _body.base_font = load("res://assets/fonts/Nunito.ttf"); _body.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): weight}
	return _body

static func icon(n: String) -> Texture2D:
	if not _icons.has(n):
		var p := "res://assets/icons/%s.svg" % n
		_icons[n] = load(p) if ResourceLoader.exists(p) else load("res://assets/icons/aviso.svg")
	return _icons[n]

static func box(col: Color, r := 16, pad := 14.0, border := 0, bcol := Color.TRANSPARENT, lip := 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new(); s.bg_color = col; s.set_corner_radius_all(r); s.set_content_margin_all(pad); s.set_border_width_all(border); s.border_color = bcol; s.anti_aliasing_size = 0.7
	if lip > 0: s.border_width_bottom = lip; s.content_margin_bottom = pad + lip * 0.5
	return s

static func theme() -> Theme:
	if _theme: return _theme
	var t := Theme.new(); t.default_font = body(); t.default_font_size = 20
	t.set_color("font_color", "Label", Pal.CREMA)
	for c in ["Button", "OptionButton"]:
		for s in [["normal", Pal.TURQUESA], ["hover", Pal.TURQUESA.lightened(0.08)], ["pressed", Pal.TURQUESA.darkened(0.15)], ["disabled", Color("3b5366")], ["focus", Color.TRANSPARENT]]: t.set_stylebox(s[0], c, box(s[1], 14, 12, 0, (s[1] as Color).darkened(0.28), 5 if s[0] != "focus" else 0))
		t.set_font("font", c, TITLE); t.set_font_size("font_size", c, 22)
		for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]: t.set_color(k, c, Color.WHITE)
		t.set_color("font_disabled_color", c, Color("9fb3c1")); t.set_constant("icon_max_width", c, 28); t.set_constant("h_separation", c, 10)
	t.set_stylebox("panel", "PanelContainer", box(Pal.MARINO, 18, 16))
	t.set_stylebox("background", "ProgressBar", box(Color("0a1a2a"), 8, 0)); t.set_stylebox("fill", "ProgressBar", box(Pal.SOL, 8, 0)); t.set_font("font", "ProgressBar", TITLE); t.set_font_size("font_size", "ProgressBar", 14)
	t.set_stylebox("normal", "LineEdit", box(Pal.CREMA, 12, 12)); t.set_color("font_color", "LineEdit", Pal.TINTA); t.set_color("caret_color", "LineEdit", Pal.TINTA); t.set_color("font_placeholder_color", "LineEdit", Color("7b8b94")); t.set_font_size("font_size", "LineEdit", 24)
	t.set_stylebox("slider", "HSlider", box(Color("0a1a2a"), 6, 5)); t.set_stylebox("grabber_area", "HSlider", box(Pal.SOL, 6, 5)); t.set_stylebox("grabber_area_highlight", "HSlider", box(Pal.SOL, 6, 5))
	var im := Image.create(34, 34, false, Image.FORMAT_RGBA8)
	for y in 34: for x in 34: im.set_pixel(x, y, Color(1, 0.95, 0.86, clampf(16.5 - Vector2(x - 16.5, y - 16.5).length(), 0, 1)))
	var gt := ImageTexture.create_from_image(im); for g in ["grabber", "grabber_highlight", "grabber_disabled"]: t.set_icon(g, "HSlider", gt)
	for b in ["VScrollBar"]: t.set_stylebox("scroll", b, box(Color(0, 0, 0, 0.2), 5, 4)); for g in ["grabber", "grabber_highlight", "grabber_pressed"]: t.set_stylebox(g, b, box(Color("5b7f98"), 5, 4))
	_theme = t; return t

static func label(text: String, size := 20, col := Pal.CREMA, title := false, wrap := false) -> Label:
	var l := Label.new(); l.text = text; l.add_theme_font_size_override("font_size", size); l.add_theme_color_override("font_color", col)
	if title: l.add_theme_font_override("font", TITLE)
	if wrap: l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; l.custom_minimum_size.x = 60
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

static func pic(n: String, size := 32, col := Color.WHITE) -> TextureRect:
	var t := TextureRect.new(); t.texture = icon(n); t.custom_minimum_size = Vector2(size, size); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; t.modulate = col; t.mouse_filter = Control.MOUSE_FILTER_IGNORE; t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return t

static func badge(n: String, col: Color, size := 52) -> PanelContainer:
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", box(col, int(size * 0.28), size * 0.17)); p.custom_minimum_size = Vector2(size, size); p.size_flags_vertical = Control.SIZE_SHRINK_CENTER; p.add_child(pic(n, int(size * 0.62), Color.WHITE if col.get_luminance() < 0.62 else Pal.TINTA)); p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p

static func tint(b: Button, col: Color, fg := Color.WHITE) -> Button:
	for s in [["normal", col], ["hover", col.lightened(0.07)], ["pressed", col.darkened(0.14)]]: b.add_theme_stylebox_override(s[0], box(s[1], 14, 12, 0, (s[1] as Color).darkened(0.28), 5))
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "icon_normal_color", "icon_hover_color", "icon_pressed_color", "icon_focus_color"]: b.add_theme_color_override(k, fg)
	return b

static func button(text: String, cb: Callable, col := Pal.TURQUESA, ic := "", h := 54) -> Button:
	var b := Button.new(); b.text = text; b.custom_minimum_size.y = h
	tint(b, col, Color.WHITE if col.get_luminance() < 0.55 else Pal.TINTA)
	if ic != "": b.icon = icon(ic); b.expand_icon = false
	b.pressed.connect(func() -> void: Audio.play("toque")); b.pressed.connect(cb)
	return b

static func row(items: Array, sep := 12) -> HBoxContainer:
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", sep); for i in items: h.add_child(i)
	return h
static func col(items: Array, sep := 8) -> VBoxContainer:
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", sep); for i in items: v.add_child(i)
	return v
static func grow(c: Control, r := 1.0) -> Control: c.size_flags_horizontal = Control.SIZE_EXPAND_FILL; c.size_flags_stretch_ratio = r; return c
static func gap(w := 0, h := 0) -> Control: var c := Control.new(); c.custom_minimum_size = Vector2(w, h); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; return c

static func card(child: Control, col := Color("1c4260"), pad := 14.0) -> PanelContainer:
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", box(col, 16, pad)); p.add_child(child); p.size_flags_horizontal = Control.SIZE_EXPAND_FILL; p.mouse_filter = Control.MOUSE_FILTER_PASS
	return p

static func bar(v: float, m: float, col := Pal.SOL, h := 12) -> ProgressBar:
	var b := ProgressBar.new(); b.max_value = m; b.value = v; b.step = 0.001; b.show_percentage = false; b.custom_minimum_size = Vector2(40, h); b.add_theme_stylebox_override("fill", box(col, h / 2, 0)); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.size_flags_vertical = Control.SIZE_SHRINK_CENTER; b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return b

static func scroll(child: Control) -> ScrollContainer:
	var s := ScrollContainer.new(); s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; s.size_flags_vertical = Control.SIZE_EXPAND_FILL; s.size_flags_horizontal = Control.SIZE_EXPAND_FILL; s.scroll_deadzone = 14
	var m := MarginContainer.new(); m.add_theme_constant_override("margin_right", 12); m.size_flags_horizontal = Control.SIZE_EXPAND_FILL; m.add_child(child); child.size_flags_horizontal = Control.SIZE_EXPAND_FILL; s.add_child(m)
	return s

## Raíz a pantalla completa que respeta el recorte de la cámara frontal.
static func root(dim := 0.0) -> Control:
	var c := ColorRect.new(); c.color = Color(Pal.TINTA, dim); c.set_anchors_preset(Control.PRESET_FULL_RECT); c.theme = theme()
	if dim <= 0.0: c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c

static func safe(n: Node) -> Vector4:
	# márgenes izquierda, arriba, derecha, abajo en unidades de la interfaz
	if not OS.has_feature("mobile"): return Vector4(0, 0, 0, 0)
	var w := DisplayServer.window_get_size(); var r := DisplayServer.get_display_safe_area(); var k: float = n.get_viewport().get_visible_rect().size.y / maxf(1, w.y)
	return Vector4(maxf(0, r.position.x), maxf(0, r.position.y), maxf(0, w.x - r.end.x), maxf(0, w.y - r.end.y)) * k

static func clear(n: Node) -> void: for c in n.get_children(): n.remove_child(c); c.queue_free()
static func time(s: float) -> String: return "%s%d:%02d" % ["-" if s < 0 else "", int(absf(s)) / 60, int(absf(s)) % 60]
static func stars(n: int) -> HBoxContainer:
	var a := []; for i in 5: a.append(pic("estrella", 26, Pal.SOL if i < n else Color("35546b")))
	return row(a, 3)
