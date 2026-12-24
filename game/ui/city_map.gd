class_name CityMap
extends Control
## Mapa completo: toca una calle para marcar un destino.
var game: Game
const ICONS := {"comida": "comida", "colmado": "colmado", "farmacia": "medicina", "papeleria": "documento", "flores": "flor", "taller": "llave", "bomba": "gota", "empresa": "oficina", "super": "super", "tecnologia": "tecno", "oficina": "oficina", "hotel": "estrella", "almacen": "paquete"}
var tex: Texture2D = preload("res://assets/mapa.png")
func _ready() -> void: custom_minimum_size = Vector2(500, 500); size_flags_horizontal = SIZE_EXPAND_FILL; size_flags_vertical = SIZE_EXPAND_FILL; clip_contents = true
func _k() -> float: return minf(size.x / CityLayout.BOUNDS.size.x, size.y / CityLayout.BOUNDS.size.y)
func _pt(w: Vector2) -> Vector2: return (w - CityLayout.BOUNDS.position) * _k()
func _draw() -> void:
	var k := _k(); draw_texture_rect(tex, Rect2(Vector2.ZERO, CityLayout.BOUNDS.size * k), false)
	for id in CityLayout.SECTORS:
		var r: Rect2 = (CityLayout.SECTORS[id] as Rect2).intersection(CityLayout.BOUNDS); var q := Rect2(_pt(r.position), r.size * k)
		if not id in State.sectors: draw_rect(q, Color(Pal.TINTA, 0.72)); draw_texture_rect(UiKit.icon("candado"), Rect2(q.get_center() - Vector2(18, 26), Vector2(36, 36)), false, Pal.CREMA)
		var n: String = Content.SECTOR_INFO[id].name; var w := UiKit.TITLE.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x
		var p := q.position + Vector2(q.size.x / 2 - w / 2, 22 if id != "malecon" else q.size.y - 8); draw_string_outline(UiKit.TITLE, p, n, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, 8, Pal.TINTA); draw_string(UiKit.TITLE, p, n, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Pal.CREMA)
	var pts := PackedVector2Array(); for q in game.route: pts.append(_pt(q))
	if pts.size() > 1: draw_polyline(pts, Pal.TINTA, 8, true); draw_polyline(pts, Pal.TURQUESA, 5, true)
	for id in Content.layout.shop_lots:
		var l: CityLayout.Lot = Content.layout.shop_lots[id]
		if not l.sector in State.sectors: continue
		var d := Content.shop(id); var p := _pt(l.pos); var open := d.is_open(State.hour()); draw_circle(p, 13, Pal.TINTA, true, -1, true); draw_circle(p, 11, d.color if open else Color("5c6c78"), true, -1, true)
		draw_texture_rect(UiKit.icon(ICONS.get(d.kind, "paquete")), Rect2(p - Vector2(8, 8), Vector2(16, 16)), false, Pal.TINTA if d.color.get_luminance() > 0.5 and open else Color.WHITE)
	for i in State.dominoes: if i < game.world.data.dominoes.size(): var q := game.world.data.dominoes[i]; draw_circle(_pt(Vector2(q.x, q.z)), 3, Color.WHITE)
	for o in game.orders.active: var p := _pt(o.target()); draw_circle(p, 12, Pal.TINTA, true, -1, true); draw_circle(p, 9, Pal.SOL if o.picked() else Pal.TURQUESA, true, -1, true)
	if game.waypoint != Vector2.INF: draw_circle(_pt(game.waypoint), 9, Pal.CORAL, true, -1, true)
	draw_set_transform(_pt(game.bike.planar()), -game.bike.sim.yaw); draw_texture_rect(UiKit.icon("flecha"), Rect2(-15, -17, 30, 34), false, Pal.TINTA); draw_texture_rect(UiKit.icon("flecha"), Rect2(-11, -13, 22, 26), false, Color.WHITE)
func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		var w: Vector2 = e.position / _k() + CityLayout.BOUNDS.position; var n := Content.layout.nearest_edge(w, game.nav.usable)
		if n.edge and n.dist < 45: game.waypoint = n.edge.p + n.edge.dir * n.t; game._reroute(); queue_redraw(); Audio.play("toque")
