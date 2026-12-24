class_name Traffic
extends Node3D
## Tráfico por reglas locales sobre los carriles del grafo. Los vehículos se reciclan alrededor del jugador.
class Car:
	var body: AnimatableBody3D
	var brake: MeshInstance3D
	var kind := ""
	var len := 4.0
	var vmax := 9.0
	var on := false
	var edge := 0; var from := 0        ## tramo actual y nudo de entrada
	var next_edge := -1; var node := -1 ## siguiente tramo y nudo por el que pasa
	var turning := false
	var s := 0.0; var total := 1.0
	var a := Vector2.ZERO; var c := Vector2.ZERO; var b := Vector2.ZERO
	var v := 0.0; var want := 0.0
	var stuck := 0.0; var honk := 0.0
	var p0 := Vector3.ZERO; var p1 := Vector3.ZERO; var y0 := 0.0; var y1 := 0.0; var pt1 := 0.0
	var turn_dir := 0
	var shift := 0.0; var shift_to := 0.0; var jam := 0.0
	func pos() -> Vector2:
		if not turning: return a + (b - a) * (s / total)
		var t := clampf(s / total, 0, 1); return a.lerp(c, t).lerp(c.lerp(b, t), t)
	func dir() -> Vector2:
		if not turning: return (b - a).normalized()
		var t := clampf(s / total, 0, 1); return ((c - a) * (1 - t) + (b - c) * t).normalized()

const POOL := 32
var L: CityLayout
var signals: TrafficSignals
var player: PlayerBike
var cam: Camera3D
var nav: Navigator
var cars: Array[Car] = []
var lanes := {}      ## tramo*2+sentido -> coches en el carril
var holds := {}      ## nudo -> coches cruzando
var rng := RandomNumberGenerator.new()
var locked_edges := {}
var enabled := true
var _spawn_t := 0.0
var stats := {"spawned": 0, "unstuck": 0}

func _ready() -> void:
	L = Content.layout; rng.randomize()
	var bag: Array = []
	for k in CarKit.WEIGHTS: for i in int(round(CarKit.WEIGHTS[k] / 14.3 * POOL)): bag.append(k)
	while bag.size() < POOL: bag.append("carro")
	bag.shuffle()
	for i in POOL:
		var c := Car.new(); c.kind = bag[i]; c.len = CarKit.SPECS[c.kind][1]; c.vmax = CarKit.SPECS[c.kind][2] * rng.randf_range(0.9, 1.1)
		var ms := CarKit.build(c.kind, Pal.CARROS[rng.randi() % Pal.CARROS.size()], rng)
		c.body = AnimatableBody3D.new(); c.body.collision_layer = 4; c.body.collision_mask = 0; c.body.sync_to_physics = false
		var sh := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(CarKit.SPECS[c.kind][0], 1.6, c.len); sh.shape = bx; sh.position.y = 0.9; c.body.add_child(sh)
		var vis := Node3D.new(); vis.name = "V"; vis.top_level = true; c.body.add_child(vis)
		var m := MeshInstance3D.new(); m.mesh = ms[0]; m.visibility_range_end = 260; vis.add_child(m)
		c.brake = MeshInstance3D.new(); c.brake.mesh = ms[1]; c.brake.visible = false; c.brake.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; vis.add_child(c.brake)
		add_child(c.body); cars.append(c); _off(c)

func key(e: int, from: int) -> int: return e * 2 + (0 if L.edges[e].a == from else 1)

func _off(c: Car) -> void:
	c.on = false; c.body.visible = false; c.body.get_node("V").visible = false; c.body.process_mode = Node.PROCESS_MODE_DISABLED
	if lanes.has(key(c.edge, c.from)): lanes[key(c.edge, c.from)].erase(c)
	if c.node >= 0 and holds.has(c.node): holds[c.node].erase(c)
	c.body.global_position = Vector3(0, -60, 0)

func usable(e: CityLayout.Edge) -> bool: return e.drivable() and not nav.closed.has(e.id) and not locked_edges.has(e.id)

func set_locks(unlocked: Array) -> void:
	locked_edges.clear()
	for e in L.edges:
		if (L.nodes[e.a].sector in unlocked) != (L.nodes[e.b].sector in unlocked): locked_edges[e.id] = true
	for c in cars: if c.on and not usable(L.edges[c.edge]): _off(c)

func target_count() -> int:
	var h := State.hour()
	var base := 27.0
	if h >= 7 and h < 9.5 or h >= 16.5 and h < 19: base = 32.0
	elif h < 5.5 or h >= 22: base = 10.0
	return mini(POOL, int(base * Settings.v.traffic * (Events.sum("traffic") if Events.active_has("traffic") else 1.0)))

## Extremo del carril: deja libre el cruce; si el nudo es solo de paso, llega hasta él.
func _setback(e: CityLayout.Edge, n: int) -> float:
	var h := 0.0; var straight := 0; var deg := 0
	for i in L.nodes[n].edges:
		var f := L.edges[i]
		if not f.drivable(): continue
		deg += 1
		if f != e and absf(f.dir.dot(e.dir)) < 0.1: h = maxf(h, f.half)
	if h <= 0: return 0.5
	return h + 3.3

func _enter_lane(c: Car, e: CityLayout.Edge, from: int, s := 0.0) -> void:
	c.shift_to = 0.0; c.jam = 0.0; c.edge = e.id; c.from = from; c.turning = false; c.node = -1; c.next_edge = -1
	var d := e.dir if e.a == from else -e.dir
	var p := e.p if e.a == from else e.q
	var o := MotoSim.right_of(d) * e.lane()
	var s0 := _setback(e, from); var s1 := _setback(e, e.other(from))
	c.a = p + d * s0 + o; c.b = p + d * (e.length - s1) + o
	c.total = maxf(0.1, c.a.distance_to(c.b)); c.s = s
	lanes.get_or_add(key(e.id, from), []).append(c)

func _lane_free(e: CityLayout.Edge, from: int, s: float, gap: float) -> bool:
	for o: Car in lanes.get(key(e.id, from), []): if absf(o.s - s) < gap + o.len * 0.5: return false
	return true

func prefill() -> void: for i in 60: if active() < target_count(): _spawn(true)

func _spawn(first := false) -> void:
	var pp := player.planar(); var f := -cam.global_basis.z; var cf := Vector2(f.x, f.z).normalized()
	var mine := rng.randf() < 0.55 # poco más de la mitad aparece en la misma calle que recorre el jugador
	for t in 24:
		var e: CityLayout.Edge = L.edges[rng.randi() % L.edges.size()]
		if not usable(e) or e.length < 26: continue
		var m := (e.p + e.q) / 2; var d := m.distance_to(pp)
		if mine and t < 20 and (absf((m - pp).cross(cf)) > 14 or absf(e.dir.dot(cf)) < 0.8): continue
		if d < (24 if first else 48) or d > 165 or (not first and d < 112 and (m - pp).normalized().dot(cf) > 0.35): continue
		var from := e.a if rng.randf() < 0.5 else e.b
		for c in cars:
			if c.on: continue
			var s := minf(e.length * rng.randf_range(0.12, 0.5), maxf(0.0, (e.length - _setback(e, e.a) - _setback(e, e.b)) * 0.6))
			if not _lane_free(e, from, s, 9.0): break
			_enter_lane(c, e, from, s)
			c.on = true; c.v = c.vmax * 0.6; c.stuck = 0; c.body.visible = true; c.body.get_node("V").visible = true; c.body.process_mode = Node.PROCESS_MODE_INHERIT
			_place(c); c.p0 = c.p1; c.y0 = c.y1; stats.spawned += 1
			return

func _choose(c: Car, n: int) -> int:
	var opts: Array = []
	var e := L.edges[c.edge]; var d := e.dir if e.a == c.from else -e.dir
	for i in L.nodes[n].edges:
		var f := L.edges[i]
		if i == c.edge or not usable(f): continue
		var fd := f.dir if f.a == n else -f.dir
		opts.append(i)
		if fd.dot(d) > 0.9: opts.append(i); opts.append(i)
		if fd.dot(player.planar() - L.nodes[n].p) > 70: opts.append(i); opts.append(i) # los lejanos tienden a volver hacia el jugador
	return opts[rng.randi() % opts.size()] if not opts.is_empty() else c.edge # callejón sin salida: vuelta en U

func _start_turn(c: Car, n: int) -> void:
	lanes[key(c.edge, c.from)].erase(c)
	var f := L.edges[c.next_edge]
	var d0 := (c.b - c.a).normalized()
	var d := f.dir if f.a == n else -f.dir
	var p := f.p if f.a == n else f.q
	var end := p + d * _setback(f, n) + MotoSim.right_of(d) * f.lane()
	var start := c.b
	c.a = start; c.b = end
	var cr := d0.cross(d)
	if absf(cr) > 0.1: c.c = start + d0 * ((end - start).cross(d) / cr)
	else: c.c = (start + end) / 2
	c.turn_dir = 0 if absf(cr) < 0.1 else (1 if cr > 0 else -1)
	c.total = maxf(0.2, start.distance_to(end) * (1.0 if c.turn_dir == 0 else 1.12)); c.s = 0.0; c.turning = true; c.node = n
	holds.get_or_add(n, []).append(c)

func _may_cross(c: Car, n: int) -> bool:
	var nd := L.nodes[n]
	var d := (c.b - c.a).normalized()
	var axis := 0 if absf(d.x) > 0.5 else 1
	if nd.signal_on and signals.state(nd, axis) != TrafficSignals.VERDE and c.stuck < 40: return false
	var f := L.edges[c.next_edge]
	if not _lane_free(f, n, 0.0, c.len * 0.5 + 2.5): return false
	var fd := f.dir if f.a == n else -f.dir
	var left := d.cross(fd) < -0.1
	for o: Car in holds.get(n, []):
		var od := (o.c - o.a).normalized()
		if od.dot(d) > 0.9:
			if o.s < o.len * 0.5 + c.len * 0.5 + 1.5: return false
		elif od.dot(d) < -0.9 and not left and o.turn_dir >= 0: continue
		else: return false
	# El jugador cruzando también cuenta
	if player.planar().distance_to(nd.p) < 8 and player.kmh() > 4 and c.stuck < 3: return false
	return true

func _gap(c: Car) -> float:
	var g := 1e9; var left := c.total - c.s
	if not c.turning:
		for o: Car in lanes.get(key(c.edge, c.from), []): if o != c and o.s > c.s: g = minf(g, o.s - c.s - (o.len + c.len) * 0.5)
	# Lo que sigue: coches girando hacia el mismo tramo y cola del próximo carril
	if c.next_edge >= 0 and left < 26:
		var n := c.node if c.turning else L.edges[c.edge].other(c.from); var cross := 0.0
		if not c.turning: cross = _setback(L.edges[c.edge], n) + _setback(L.edges[c.next_edge], n)
		for o: Car in lanes.get(key(c.next_edge, n), []): g = minf(g, left + cross + o.s - (o.len + c.len) * 0.5)
		for o: Car in holds.get(n, []):
			if o == c or o.next_edge != c.next_edge: continue
			if c.turning and o.total - o.s < left: g = minf(g, left - (o.total - o.s) - (o.len + c.len) * 0.5)
			elif not c.turning: g = minf(g, left + o.s - (o.len + c.len) * 0.5)
	var p := c.pos(); var d := c.dir(); var r := player.planar() - p
	var ahead := r.dot(d)
	if ahead > 0 and ahead < 26:
		var lat := absf(r.dot(MotoSim.right_of(d)) + c.shift)
		var w: float = CarKit.SPECS[c.kind][0] * 0.5 + 0.75
		if lat < w: g = minf(g, ahead - c.len * 0.5 - 1.2); c.jam = c.jam + 0.05 if player.kmh() < 3 else 0.0
	return g

func _physics_process(dt: float) -> void:
	if player == null: return
	var fr := Engine.get_physics_frames()
	var pp := player.planar(); var n_on := 0
	for i in cars.size():
		var c := cars[i]
		if not c.on: continue
		n_on += 1
		c.p0 = c.p1; c.y0 = c.y1
		var far := c.pos().distance_to(pp)
		if far > 185: _off(c); continue
		# Los lejanos deciden menos veces
		if (fr + i) % (3 if far < 80 else 8) == 0: _think(c)
		var acc := 3.2 if c.want > c.v else 9.0
		c.v = move_toward(c.v, c.want, acc * dt)
		c.s += c.v * dt; c.shift = move_toward(c.shift, c.shift_to, dt * minf(1.6, 0.3 + c.v))
		c.brake.visible = c.want < c.v - 0.3 or c.v < 0.2
		c.stuck = c.stuck + dt if c.v < 0.3 else 0.0
		if c.stuck > 14.0 and far > 45 and not _in_view(c.pos()) or c.stuck > 60: stats.unstuck += 1; _off(c); continue
		if c.s >= c.total:
			if c.turning:
				var over := c.s - c.total; holds[c.node].erase(c)
				_enter_lane(c, L.edges[c.next_edge], c.node, over)
			else:
				var n := L.edges[c.edge].other(c.from)
				if c.next_edge < 0: c.next_edge = _choose(c, n)
				if _pass_through(n) or _may_cross(c, n): _start_turn(c, n)
				else: c.s = c.total; c.v = 0.0
		_place(c)
	_spawn_t -= dt
	var want := target_count() if enabled else 0
	if _spawn_t <= 0 and n_on < want: _spawn_t = 0.12; _spawn()
	elif n_on > want + 2:
		for c in cars: if c.on and not _in_view(c.pos()) and c.pos().distance_to(pp) > 60: _off(c); break

func _pass_through(n: int) -> bool:
	var k := 0
	for i in L.nodes[n].edges: if L.edges[i].drivable(): k += 1
	return k <= 2

func _in_view(p: Vector2) -> bool:
	var q := Vector3(p.x, 1, p.y)
	return cam.global_position.distance_to(q) < 170 and cam.is_position_in_frustum(q)

func _think(c: Car) -> void:
	var v := c.vmax * (0.8 if Events.sum("rain") > 0 else 1.0)
	if c.turning: v = minf(v, 4.6 if c.turn_dir != 0 else 8.0)
	else:
		var n := L.edges[c.edge].other(c.from); var left := c.total - c.s
		if c.next_edge < 0 and left < 30:
			c.next_edge = _choose(c, n)
		if left < 24 and not _pass_through(n):
			if not _may_cross(c, n): v = minf(v, sqrt(maxf(0.0, 2 * 4.0 * (left - 0.4))))
			else: v = minf(v, 7.0)
	var g := _gap(c)
	if g < 22: v = minf(v, sqrt(maxf(0.0, 2 * 4.5 * (g - 1.4))))
	c.want = v
	# Bocina si el jugador lo tranca
	c.honk -= 0.05
	# Si el jugador está parado en medio, tras unos segundos lo rodean por la izquierda
	var gone := (player.planar() - c.pos()).dot(c.dir()) < -c.len * 0.5 - 1.5 or c.turning
	if c.jam > 2.0 and not c.turning and _lane_free(L.edges[c.edge], L.edges[c.edge].other(c.from), c.total - c.s - 14.0, 16.0): c.shift_to = 2.7
	if gone and c.shift_to > 0: c.shift_to = 0.0; c.jam = 0.0
	if g < 3 and c.v < 0.5 and c.stuck > 3.5 and c.honk <= 0 and player.kmh() < 3 and c.pos().distance_to(player.planar()) < 9: c.honk = 6.0; Audio.play("bocina", rng.randf_range(0.85, 1.15), -9)

func _place(c: Car) -> void:
	var d := c.dir(); var p := c.pos() - MotoSim.right_of(d) * c.shift
	c.p1 = Vector3(p.x, L.height(p), p.y); c.y1 = atan2(-d.x, -d.y)
	c.pt1 = 0.0 if p.distance_squared_to(player.planar()) > 6400 else atan2(L.height(p + d * 1.5) - L.height(p - d * 1.5), 3.0)
	c.body.global_transform = Transform3D(Basis(Vector3.UP, c.y1), c.p1)

func _process(_dt: float) -> void:
	var f := Engine.get_physics_interpolation_fraction()
	for c in cars:
		if c.on: var v: Node3D = c.body.get_node("V"); v.global_transform = Transform3D(Basis(Vector3.UP, lerp_angle(c.y0, c.y1, f)) * Basis(Vector3.RIGHT, c.pt1), c.p0.lerp(c.p1, f))

func active() -> int: return cars.filter(func(c) -> bool: return c.on).size()
func nearest(p: Vector2) -> float:
	var d := 1e9
	for c in cars: if c.on: d = minf(d, c.pos().distance_to(p))
	return d
