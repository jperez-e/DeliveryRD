class_name Markers
extends Node3D
## Columnas de luz en recogidas y entregas, cliente esperando y flechas de ruta sobre la calle.
var beams := {}          ## Order -> Node3D
var route_mesh := MeshInstance3D.new()
var mat := ShaderMaterial.new()
var clients := {}
var _t := 0.0
const CODE := "shader_type spatial; render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled; uniform vec4 c : source_color; void vertex(){ } void fragment(){ float y = UV.y; ALBEDO = c.rgb; ALPHA = c.a * pow(1.0 - y, 1.6) * (0.65 + 0.35 * sin(TIME * 3.0 - y * 9.0)); }"
const RCODE := "shader_type spatial; render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled; uniform vec4 c : source_color; void fragment(){ float a = fract(UV.y * 0.28 - TIME * 0.9 + abs(UV.x) * 0.45); float m = smoothstep(0.45, 0.5, a) * (1.0 - smoothstep(0.93, 1.0, a)); ALBEDO = c.rgb; ALPHA = m * 0.8 * (1.0 - smoothstep(60.0, 110.0, UV.y)) * smoothstep(2.0, 7.0, UV.y); }"

func _ready() -> void:
	var s := Shader.new(); s.code = RCODE; mat.shader = s; mat.set_shader_parameter("c", Pal.TURQUESA); mat.render_priority = 1
	route_mesh.material_override = mat; route_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(route_mesh)

func sync(active: Array, focus: Order) -> void:
	for o in beams.keys(): beams[o].queue_free()
	beams.clear()
	for o in active:
		var col := Pal.SOL if o.picked() else Pal.TURQUESA
		var n := Node3D.new(); var t: Vector2 = o.target(); n.position = Vector3(t.x, 0.05, t.y)
		var c := CylinderMesh.new(); c.top_radius = 2.4; c.bottom_radius = 2.4; c.height = 7.0; c.cap_top = false; c.cap_bottom = false; c.radial_segments = 20; c.rings = 1
		var sh := Shader.new(); sh.code = CODE.replace("float y = UV.y;", "float y = 1.0 - UV.y * 2.0;"); var m := ShaderMaterial.new(); m.shader = sh; m.set_shader_parameter("c", Color(col, 0.6 if o == focus else 0.3)); c.material = m
		var b := MeshInstance3D.new(); b.mesh = c; b.position.y = 3.5; b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(b)
		var k := MeshKit.new(); var g := Pal.glow(col)
		k.limb(Vector3(0, 0.9, 0), Vector3.ZERO, 0.62, 0.0, 4, g); k.box(Vector3(0, 1.35, 0), Vector3(0.45, 0.9, 0.45), g)
		var a := MeshInstance3D.new(); a.name = "A"; a.mesh = k.commit(); a.position.y = 3.6; n.add_child(a)
		add_child(n); beams[o] = n
	# Clientes en la puerta de cada entrega recogida
	for o in clients.keys():
		if not o in active: var c: Node3D = clients[o]; clients.erase(o); get_tree().create_timer(4.0).timeout.connect(c.queue_free)
	for o in active:
		if o.picked() and not clients.has(o):
			var r := RandomNumberGenerator.new(); r.seed = hash(o.client)
			var l: CityLayout.Lot = Content.layout.lots[o.lot]; var f := Vector2(0, -1).rotated(-l.yaw)
			var ped := Pedestrians.make(r); var p := l.stop - f * 2.6
			ped.root.position = Vector3(p.x, 0.14, p.y); ped.root.rotation.y = l.yaw; ped.root.set_meta("legs", ped.legs); add_child(ped.root); clients[o] = ped.root

func set_route(pts: PackedVector2Array, picked: bool) -> void:
	mat.set_shader_parameter("c", Pal.SOL if picked else Pal.TURQUESA)
	if pts.size() < 2: route_mesh.mesh = null; return
	var L := Content.layout; var v := PackedVector3Array(); var u := PackedVector2Array(); var ix := PackedInt32Array(); var d := 0.0
	for i in pts.size() - 1:
		var a := pts[i]; var b := pts[i + 1]; var l := a.distance_to(b)
		if l < 0.2: continue
		var dir := (b - a) / l; var r := MotoSim.right_of(dir)
		var n := maxi(1, ceili(l / 6.0))
		for j in n + 1:
			var p := a.lerp(b, float(j) / n); var k := v.size()
			for s in [-1.0, 0.0, 1.0]:
				var q: Vector2 = p + r * s * 0.85; v.append(Vector3(q.x, L.height(p) + 0.07, q.y)); u.append(Vector2(s, d + l * j / n))
			if j < n: for t in [0, 1]: ix.append_array([k + t, k + t + 1, k + t + 3, k + t + 1, k + t + 4, k + t + 3])
		d += l
		if d > 130: break
	if v.is_empty(): route_mesh.mesh = null; return
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = v; arr[Mesh.ARRAY_TEX_UV] = u; arr[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); route_mesh.mesh = m

func _process(dt: float) -> void:
	_t += dt
	for o in beams: var a: Node3D = beams[o].get_node("A"); a.position.y = 3.6 + sin(_t * 3.0) * 0.3; a.rotation.y = _t * 1.6
	for o in clients: clients[o].position.y = 0.14 + absf(sin(_t * 5.0)) * 0.1
