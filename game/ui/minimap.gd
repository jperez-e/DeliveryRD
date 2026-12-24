class_name Minimap
extends Control
## Minimapa orientado al rumbo, dibujado sobre el plano horneado de la ciudad.
const SH := "shader_type canvas_item; uniform vec2 c; uniform float a; uniform float z; uniform vec2 s; void fragment(){ vec2 p = (UV - 0.5) * z; vec2 q = vec2(p.x * cos(a) + p.y * sin(a), -p.x * sin(a) + p.y * cos(a)) + c; float r = length(UV - 0.5) * 2.0; vec2 t = q / s; COLOR = (t.x < 0.0 || t.y < 0.0 || t.x > 1.0 || t.y > 1.0) ? vec4(0.13, 0.32, 0.36, 1.0) : texture(TEXTURE, t); COLOR.a = 1.0 - smoothstep(0.975, 1.0, r); }"
var game: Game
var map := TextureRect.new()
var over := Control.new()
var mat := ShaderMaterial.new()
var span := 190.0
var _t := 0.0

func _ready() -> void:
	custom_minimum_size = Vector2(190, 190); mouse_filter = MOUSE_FILTER_IGNORE
	var s := Shader.new(); s.code = SH; mat.shader = s; map.texture = load("res://assets/mapa.png"); map.material = mat; map.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; map.set_anchors_preset(PRESET_FULL_RECT); map.mouse_filter = MOUSE_FILTER_IGNORE; add_child(map)
	mat.set_shader_parameter("s", CityLayout.BOUNDS.size)
	over.set_anchors_preset(PRESET_FULL_RECT); over.mouse_filter = MOUSE_FILTER_IGNORE; over.draw.connect(_over); add_child(over)

func _process(dt: float) -> void:
	_t += dt
	var want := lerpf(150.0, 250.0, clampf(game.bike.kmh() / 80.0, 0, 1)); span = lerpf(span, want, dt * 1.5)
	var p := game.bike.model.global_position
	mat.set_shader_parameter("c", Vector2(p.x, p.z) - CityLayout.BOUNDS.position); mat.set_shader_parameter("a", game.bike.model.rotation.y); mat.set_shader_parameter("z", span)
	over.queue_redraw()

func _pt(w: Vector2) -> Vector2:
	var p := game.bike.model.global_position
	return (w - Vector2(p.x, p.z)).rotated(game.bike.model.rotation.y) / span * size.x + size / 2

func _over() -> void:
	var c := size / 2; var R := size.x / 2 - 3
	var pts := PackedVector2Array()
	for q in game.route: pts.append(_pt(q))
	var picked := game.orders.current() != null and game.orders.current().picked()
	for i in pts.size() - 1:
		var s := Geometry2D.segment_intersects_circle(pts[i], pts[i + 1], c, R); var a := pts[i]; var b := pts[i + 1]
		var ina := a.distance_to(c) < R; var inb := b.distance_to(c) < R
		if not ina and not inb and s < 0: continue
		if not ina: a = a.lerp(b, maxf(0, s))
		if not inb:
			var s2 := Geometry2D.segment_intersects_circle(b, a, c, R); b = b.lerp(a, maxf(0, s2))
		over.draw_line(a, b, Pal.TINTA, 8, true); over.draw_line(a, b, Pal.SOL if picked else Pal.TURQUESA, 5, true)
	for id in Content.layout.shop_lots:
		var d := Content.shop(id); var p := _pt(Content.layout.shop_lots[id].stop)
		if p.distance_to(c) < R - 8 and d.kind in ["bomba", "taller", "empresa"]: over.draw_circle(p, 10, d.color, true, -1, true); over.draw_texture_rect(UiKit.icon({"bomba": "gota", "taller": "llave", "empresa": "oficina"}[d.kind]), Rect2(p - Vector2(7, 7), Vector2(14, 14)), false)
	for o in game.orders.active: _pin(o.target(), Pal.SOL if o.picked() else Pal.TURQUESA, o == game.orders.current())
	if game.orders.active.is_empty() and game.waypoint != Vector2.INF: _pin(game.waypoint, Pal.CORAL, true)
	over.draw_arc(c, size.x / 2 - 2, 0, TAU, 64, Pal.CREMA, 5, true)
	var n := Vector2(0, -1).rotated(game.bike.model.rotation.y) * (size.x / 2 - 3) + c
	over.draw_circle(n, 11, Pal.CORAL, true, -1, true); over.draw_string(UiKit.TITLE, n + Vector2(-5.5, 6), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 15)
	over.draw_texture_rect(UiKit.icon("flecha"), Rect2(c - Vector2(15, 17), Vector2(30, 34)), false, Pal.TINTA); over.draw_texture_rect(UiKit.icon("flecha"), Rect2(c - Vector2(11, 13), Vector2(22, 26)), false, Color.WHITE)

func _pin(w: Vector2, col: Color, big: bool) -> void:
	var c := size / 2; var p := _pt(w)
	if p.distance_to(c) > size.x / 2 - 12: p = c + (p - c).normalized() * (size.x / 2 - 12)
	var r := (11.0 + sin(_t * 5) * 1.5) if big else 8.0
	over.draw_circle(p, r + 3, Pal.TINTA, true, -1, true); over.draw_circle(p, r, col, true, -1, true); over.draw_circle(p, r * 0.4, Color.WHITE, true, -1, true)
