class_name Pedestrians
extends Node3D
## Peatones estilizados sobre las aceras cercanas. Se apartan del jugador; nunca se les atropella.
class Ped:
	var root: Node3D
	var legs: Array = []
	var edge: CityLayout.Edge
	var side := 1.0
	var t := 0.0; var dirn := 1.0; var v := 1.2
	var phase := 0.0; var dodge := 0.0; var on := false
	var shout := 0.0; var skip := 0.0
var L: CityLayout
var player: PlayerBike
var cam: Camera3D
var peds: Array[Ped] = []
var rng := RandomNumberGenerator.new()

static func build(rng: RandomNumberGenerator) -> Array:
	var skin: Color = [Color("6b4630"), Color("8a5a3c"), Color("a8734d"), Color("c68f66")][rng.randi() % 4]
	var sh: Color = Pal.CASAS[rng.randi() % 12]; var pa: Color = [Color("30435c"), Color("5a4a3a"), Color("e8e0d0"), Color("7c2f3e")][rng.randi() % 4]
	var skirt := rng.randf() < 0.4
	var k := MeshKit.new()
	k.box(Vector3(0, 1.12, 0), Vector3(0.38, 0.55, 0.22), sh, Vector2(1.12, 1)); k.ball(Vector3(0, 1.62, 0), Vector3(0.15, 0.18, 0.16), skin, 7, 5); k.box(Vector3(0, 1.43, 0), Vector3(0.12, 0.1, 0.12), skin)
	var hair := Color("2a211d") if rng.randf() < 0.8 else Color("b9b3ab")
	k.ball(Vector3(0, 1.69, 0.03), Vector3(0.17, 0.15 if not skirt else 0.2, 0.18), hair, 7, 4)
	if rng.randf() < 0.3: k.cyl(Vector3(0, 1.74, 0), 0.3, 0.3, 0.03, 9, Pal.ARENA); k.cyl(Vector3(0, 1.76, 0), 0.16, 0.13, 0.12, 8, Pal.ARENA)
	for x in [-1.0, 1.0]: k.limb(Vector3(x * 0.22, 1.34, 0), Vector3(x * 0.29, 0.86, -0.04), 0.055, 0.045, 5, sh if rng.randf() < 0.5 else skin)
	if skirt: k.box(Vector3(0, 0.72, 0), Vector3(0.5, 0.42, 0.36), pa, Vector2(0.72, 0.62))
	var bodies := [k.commit()]
	for x in [-0.1, 0.1]:
		var g := MeshKit.new(); g.limb(Vector3.ZERO, Vector3(0, -0.72, 0), 0.085, 0.06, 5, pa if not skirt else skin); g.box(Vector3(0, -0.77, -0.05), Vector3(0.1, 0.09, 0.25), Color("f0ede4")); bodies.append(g.commit())
	return bodies

static func make(rng: RandomNumberGenerator) -> Ped:
	var p := Ped.new(); var m := build(rng); p.root = Node3D.new()
	var b := MeshInstance3D.new(); b.mesh = m[0]; p.root.add_child(b)
	for i in 2:
		var g := MeshInstance3D.new(); g.mesh = m[i + 1]; g.position = Vector3(-0.1 + 0.2 * i, 0.82, 0); p.root.add_child(g); p.legs.append(g)
	return p

func _ready() -> void:
	L = Content.layout; rng.randomize()
	for i in 16:
		var p := make(rng); p.v = rng.randf_range(0.9, 1.5); p.root.visible = false; add_child(p.root); peds.append(p)

var _rain := false; var _odd := 0
func _process(dt: float) -> void:
	if player == null: return
	_odd += 1
	if _odd % 30 == 0: _rain = Events.sum("rain") > 0
	var pp := player.planar(); var max_n := int(16 * Settings.v.traffic * (0.35 if State.is_night() else 1.0) * (0.4 if _rain else 1.0))
	for i in peds.size():
		var p := peds[i]
		if not p.on:
			if i < max_n and rng.randf() < 0.06: _spawn(p, pp)
			continue
		var fast := not p.on or p.root.position.distance_squared_to(player.global_position) < 1600 or (_odd + i) % 3 == 0
		p.skip += dt
		if not fast: continue
		var dt2 := p.skip; p.skip = 0.0
		p.t += p.v * p.dirn * dt2 * (0.3 if p.dodge > 0.3 else 1.0); p.phase += dt2 * p.v * 5.2
		if p.t < 3 or p.t > p.edge.length - 3: p.dirn = -p.dirn; p.t = clampf(p.t, 3, p.edge.length - 3)
		var n := MotoSim.right_of(p.edge.dir) * p.side
		var pos := p.edge.p + p.edge.dir * p.t + n * (p.edge.half + 1.5)
		var d := pos.distance_to(pp)
		if d > 105 or i >= max_n and d > 40: p.on = false; p.root.visible = false; continue
		p.shout -= dt
		var danger := d < 5.0 and player.sim.vel.length() > 3.0
		if danger and p.shout <= 0 and L.surface(pp) == CityLayout.Surf.ACERA: p.shout = 5; Bus.say(["¡Epa, por la calle!", "¡Mira pa'lante, montro!", "¡La acera es de uno!"][rng.randi() % 3], "aviso", Pal.CREMA)
		p.dodge = move_toward(p.dodge, 1.0 if danger else 0.0, dt * (5.0 if danger else 1.0))
		pos += n * p.dodge * 1.5 * (1.0 if (pp - pos).dot(n) < 0.4 else -1.0)
		p.root.position = Vector3(pos.x, L.height(pos) + 0.14 + absf(sin(p.phase)) * 0.03 + sin(p.dodge * PI) * 0.35, pos.y)
		var dv := p.edge.dir * p.dirn; p.root.rotation.y = lerp_angle(p.root.rotation.y, atan2(-dv.x, -dv.y), minf(1, dt * 6))
		if d < 60: p.legs[0].rotation.x = sin(p.phase) * 0.55; p.legs[1].rotation.x = -sin(p.phase) * 0.55

func _spawn(p: Ped, pp: Vector2) -> void:
	var c := L.edges_near(pp + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(35, 85))
	if c.is_empty(): return
	var e: CityLayout.Edge = c[rng.randi() % c.size()]
	if not e.drivable() or e.length < 14: return
	p.edge = e; p.side = 1.0 if rng.randf() < 0.5 else -1.0; p.t = rng.randf_range(4, e.length - 4); p.dirn = 1.0 if rng.randf() < 0.5 else -1.0
	var q := e.p + e.dir * p.t
	if q.distance_to(pp) < 55 and cam.is_position_in_frustum(Vector3(q.x, 1, q.y)): return
	p.on = true; p.root.visible = true
