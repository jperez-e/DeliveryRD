class_name TrafficSignals
extends Node3D
## Semáforos: el estado se calcula con el reloj, sin memoria por cruce.
const CYCLE := 22.0
const GREEN := 8.5
const YELLOW := 2.0
enum { VERDE, AMARILLO, ROJO }
var t := 0.0
var nodes: Array[CityLayout.RNode] = []
var heads: Array = []       ## [nudo, eje, transform]
var mm := MultiMesh.new()
var _last := {}

## eje 0: calles este-oeste, eje 1: norte-sur
func state(n: CityLayout.RNode, axis: int) -> int:
	var p := fposmod(t + n.id * 5.3 + axis * CYCLE / 2, CYCLE)
	return VERDE if p < GREEN else (AMARILLO if p < GREEN + YELLOW else ROJO)

func _ready() -> void:
	var L := Content.layout; var k := MeshKit.new()
	for n in L.nodes:
		if not n.signal_on: continue
		nodes.append(n)
		var hx := 0.0; var hz := 0.0
		for i in n.edges:
			var e := L.edges[i]
			if e.drivable(): if absf(e.dir.x) > 0.5: hz = maxf(hz, e.half)
			else: hx = maxf(hx, e.half)
		for i in n.edges:
			var e := L.edges[i]
			if not e.drivable(): continue
			# Dirección de llegada al cruce; el poste va en la esquina lejana derecha
			var into := -e.dir if e.a == n.id else e.dir
			var r := MotoSim.right_of(into)
			var cross := hx if absf(into.x) > 0.5 else hz
			var side := hz if absf(into.x) > 0.5 else hx
			var p := n.p + into * (cross + 0.9) + r * (side + 0.8)
			var y := 0.14
			k.xf = Transform3D.IDENTITY
			k.cyl(Vector3(p.x, y, p.y), 0.11, 0.08, 5.2, 6, Color("34454e"), false)
			var tip := p - r * (side * 0.62 + 0.8)
			k.limb(Vector3(p.x, 5.2, p.y), Vector3(tip.x, 5.35, tip.y), 0.06, 0.05, 5, Color("34454e"), false)
			var yaw := atan2(into.x, into.y)
			for q in [tip, p - r * 0.05]:
				var h := 5.0 if q == tip else 3.0
				k.at(Vector3(q.x, h, q.y), yaw); k.box(Vector3(0, 0, 0), Vector3(0.42, 1.15, 0.26), Color("f0b52e"), Vector2.ONE, true)
				heads.append([n, 0 if absf(into.x) > 0.5 else 1, Transform3D(Basis(Vector3.UP, yaw), Vector3(q.x, h, q.y))])
	var poles := MeshInstance3D.new(); poles.mesh = k.commit(); add_child(poles)
	var lk := MeshKit.new(); lk.limb(Vector3(0, 0, -0.1), Vector3(0, 0, -0.17), 0.14, 0.14, 8, Color.WHITE)
	mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = lk.commit(); mm.instance_count = heads.size() * 3
	for i in heads.size():
		for j in 3: mm.set_instance_transform(i * 3 + j, (heads[i][2] as Transform3D) * Transform3D(Basis(), Vector3(0, 0.35 - j * 0.35, 0)))
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi)
	_paint()

func _physics_process(dt: float) -> void:
	t += dt
	if Engine.get_physics_frames() % 10 == 0: _paint()

func _paint() -> void:
	var ON := [Color(1, 0.1, 0.06, 0.3), Color(1, 0.75, 0.1, 0.3), Color(0.1, 1, 0.45, 0.3)]; var OFF := [Color(0.25, 0.07, 0.06), Color(0.28, 0.2, 0.05), Color(0.05, 0.22, 0.12)]
	for i in heads.size():
		var s := state(heads[i][0], heads[i][1])
		if _last.get(i, -1) == s: continue
		_last[i] = s
		for j in 3: mm.set_instance_color(i * 3 + j, ON[j] if j == 2 - s else OFF[j])
