class_name World
extends Node3D
## Monta la ciudad horneada: mallas por sector con distancia de dibujo, colisiones, letreros y zonas bloqueadas.
const FONT := preload("res://assets/fonts/LilitaOne-Regular.ttf")
var L: CityLayout
var data: CityData
var bases: Array[MeshInstance3D] = []
var details: Array[MeshInstance3D] = []
var locks := {}
var closure: Node3D
var domino_nodes := {}
var party: Node3D

func _ready() -> void:
	L = Content.layout
	data = load("res://assets/ciudad.res")
	var glow_mat := ShaderMaterial.new(); glow_mat.shader = preload("res://world/luz_suelo.gdshader")
	for i in data.keys.size():
		for layer in 3:
			var m: ArrayMesh = [data.base[i], data.detail[i], data.glow[i]][layer]
			if m.get_surface_count() == 0: continue
			var n := MeshInstance3D.new(); n.mesh = m
			if layer == 0: bases.append(n)
			else: details.append(n)
			if layer == 2: n.material_override = glow_mat; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(n)
	for p in [[data.hills, null], [data.water, preload("res://world/agua.gdshader")]]:
		var n := MeshInstance3D.new(); n.mesh = p[0]; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if p[1]: var m := ShaderMaterial.new(); m.shader = p[1]; n.material_override = m
		add_child(n)
	_collisions(); _signs()
	Bus.settings_changed.connect(_ranges); _ranges()

func _ranges() -> void:
	var d: float = Settings.v.distance
	for n in bases: n.visibility_range_end = d + 60.0
	for n in details: n.visibility_range_end = minf(d * 0.62, 190.0) + 40.0

func _collisions() -> void:
	var body := StaticBody3D.new(); body.collision_layer = 1; body.collision_mask = 0; add_child(body)
	var cache := {}
	for i in data.col_pos.size():
		var s := data.col_size[i].snappedf(0.05)
		if not cache.has(s): var b := BoxShape3D.new(); b.size = s; cache[s] = b
		var o := body.create_shape_owner(body)
		body.shape_owner_set_transform(o, Transform3D(Basis(Vector3.UP, data.col_yaw[i]), data.col_pos[i])); body.shape_owner_add_shape(o, cache[s])

func label(text: String, p: Vector3, yaw: float, w: float, col: Color, size := 1.0) -> Label3D:
	var l := Label3D.new(); l.font = FONT; l.text = text; l.font_size = 96; l.outline_size = 0; l.modulate = col
	l.pixel_size = minf(size * 0.0098, w / FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 96).x)
	l.position = p; l.rotation.y = yaw + PI; l.double_sided = false; l.shaded = false; l.visibility_range_end = 130.0
	add_child(l); return l

func _signs() -> void:
	for s in data.signs:
		if s.id == "_ciudad": label("PUERTO CAOBA", s.pos, s.yaw, s.w, Pal.CREMA, 2.4); continue
		var d := Content.shop(s.id)
		var bright := d.accent.get_luminance() > 0.45
		label(d.name, s.pos, s.yaw, s.w, Pal.SOL if bright and not d.kind in ["bomba"] else (Pal.TINTA if d.kind != "bomba" else Pal.CREMA))

## Muro y vallas en los accesos a sectores sin desbloquear.
func set_locks(unlocked: Array) -> void:
	for id in locks.keys(): if id in unlocked: locks[id].queue_free(); locks.erase(id)
	for id in CityLayout.SECTORS:
		if id in unlocked or locks.has(id): continue
		var r: Rect2 = CityLayout.SECTORS[id]
		var b := StaticBody3D.new(); b.collision_layer = 8; b.collision_mask = 0; b.set_meta("sector", id)
		var c := CollisionShape3D.new(); var sh := BoxShape3D.new(); sh.size = Vector3(r.size.x, 40, r.size.y); c.shape = sh; c.position = Vector3(r.get_center().x, 5, r.get_center().y); b.add_child(c)
		var k := MeshKit.new()
		for e in L.edges:
			var sa: String = L.nodes[e.a].sector; var sb: String = L.nodes[e.b].sector
			if (sa == id) == (sb == id): continue
			# Punto donde el tramo cruza el borde del sector
			var p := e.p
			for i in 40:
				p = e.p.lerp(e.q, i / 40.0)
				if r.has_point(p) != r.has_point(e.p): break
			var yaw := 0.0 if absf(e.dir.y) > 0.5 else PI / 2
			for o in [-0.5, 0.5]: PropKit.valla(k, Vector3(p.x, L.height(p), p.y) + Basis(Vector3.UP, yaw) * Vector3(o * e.half, 0, 0), yaw, e.half - 0.3)
		var m := MeshInstance3D.new(); m.mesh = k.commit(); b.add_child(m)
		add_child(b); locks[id] = b

func close_edge(e: CityLayout.Edge) -> void:
	open_edge()
	closure = Node3D.new(); add_child(closure)
	var k := MeshKit.new(); var body := StaticBody3D.new(); body.collision_layer = 1
	var yaw := 0.0 if absf(e.dir.y) > 0.5 else PI / 2
	for t in [0.22, 0.78]:
		var p := e.p.lerp(e.q, t)
		for o in [-0.5, 0.5]: PropKit.valla(k, Vector3(p.x, 0, p.y) + Basis(Vector3.UP, yaw) * Vector3(o * e.half, 0, 0), yaw, e.half - 0.3)
		var c := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = Vector3(e.half * 2 + 5, 2, 0.6); c.shape = s; c.position = Vector3(p.x, 1, p.y); c.rotation.y = yaw; body.add_child(c)
	var mid := e.p.lerp(e.q, 0.5)
	k.cyl(Vector3(mid.x, 0.01, mid.y), 1.7, 1.7, 0.03, 12, Pal.TIERRA.darkened(0.35)); k.cyl(Vector3(mid.x + 2.2, 0, mid.y), 1.3, 0.2, 0.9, 8, Pal.TIERRA)
	for i in 5: k.cyl(Vector3(mid.x + cos(i * 1.25) * 3.2, 0, mid.y + sin(i * 1.25) * 3.2), 0.22, 0.03, 0.7, 7, Pal.MANGO)
	var m := MeshInstance3D.new(); m.mesh = k.commit(); closure.add_child(m); closure.add_child(body)

func open_edge() -> void:
	if closure: closure.queue_free(); closure = null

## Fiestas patronales en el parque del barrio.
func set_party(on: bool) -> void:
	if party: party.queue_free(); party = null
	if not on: return
	party = Node3D.new(); add_child(party)
	var k := MeshKit.new(); var c := Vector2(-252.5, -22.5)
	for i in 12:
		var a := i * TAU / 12; var p := Vector3(c.x + cos(a) * 15, 0, c.y + sin(a) * 15); var q := Vector3(c.x + cos(a + TAU / 12) * 15, 0, c.y + sin(a + TAU / 12) * 15)
		k.cyl(p, 0.06, 0.06, 4.6, 5, Pal.CREMA)
		for j in 7:
			var t := (j + 0.5) / 7; var r := p.lerp(q, t) + Vector3(0, 4.5 - 1.1 * 4 * t * (1 - t) * 0.6, 0); var col: Color = [Pal.CORAL, Pal.SOL, Pal.TURQUESA, Color("e05592"), Pal.VERDE][(i + j) % 5]
			k.poly([r, r + Vector3(0, -0.5, 0), r + (q - p).normalized() * 0.42], Pal.glow(col)); k.poly([r, r + (q - p).normalized() * 0.42, r + Vector3(0, -0.5, 0)], Pal.glow(col))
	for i in 4:
		var a := i * TAU / 4 + 0.5; k.at(Vector3(c.x + cos(a) * 18, 0, c.y + sin(a) * 18), -a - PI / 2)
		k.box(Vector3(0, 0.6, 0), Vector3(3, 1.2, 1.6), [Pal.CORAL, Pal.SOL, Pal.TURQUESA, Pal.MANGO][i]); BuildingKit.awning(k, Vector3(0, 3.0, 0.8), 3.4, 2.4, [Pal.CORAL, Pal.TURQUESA][i % 2], Pal.CREMA)
		for x in [-1.5, 1.5]: k.cyl(Vector3(x, 0, 0.7), 0.05, 0.05, 3.0, 4, Pal.CREMA)
	var m := MeshInstance3D.new(); m.mesh = k.commit(); party.add_child(m)

func spawn_dominoes(found: Array) -> void:
	var k := MeshKit.new()
	k.box(Vector3.ZERO, Vector3(0.55, 1.1, 0.16), Color("fffbea"), Vector2.ONE, true); k.box(Vector3.ZERO, Vector3(0.57, 0.04, 0.18), Pal.TINTA)
	for q in [[-0.13, 0.38], [0.13, 0.38], [-0.13, 0.15], [0.13, 0.15], [0, -0.27]]:
		for z in [-1, 1]: k.box(Vector3(q[0], q[1], z * 0.085), Vector3(0.1, 0.1, 0.012), Pal.CORAL)
	var mesh := k.commit()
	for i in data.dominoes.size():
		if i in found: continue
		var n := MeshInstance3D.new(); n.mesh = mesh; n.position = data.dominoes[i] + Vector3(0, 1.0, 0); n.visibility_range_end = 90; add_child(n); domino_nodes[i] = n

func spin(t: float) -> void:
	for i in domino_nodes: domino_nodes[i].rotation.y = t * 1.8 + i
