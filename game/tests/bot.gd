class_name Bot
extends RefCounted
## Piloto automático para pruebas: conduce con los mismos controles que el jugador.
var g: Game
var cruise := 13.0
var stuck := 0.0
var reverse := 0.0
var recoveries := 0
var _side := 1.0

func _init(game: Game) -> void: g = game; Controls.bot = {"throttle": 0.0, "brake": 0.0, "steer": 0.0}

func step(dt: float) -> void:
	var b := g.bike; var p := b.planar(); var out := Controls.bot
	out.throttle = 0.0; out.brake = 0.0; out.steer = 0.0
	var d := g.destination()
	if d == Vector2.INF or b.crash > 0: out.brake = 1.0 if b.sim.speed() > 0.3 else 0.0; return
	var dist := p.distance_to(d); var v := b.sim.speed()
	# Punto objetivo: avanza sobre la ruta y se pega a la derecha
	var look := clampf(4.5 + v * 0.55, 5.0, 14.0); var tgt := d; var turn := 0.0
	if dist > 13 and g.route.size() > 1:
		var pts := g.route; var best := 1e9; var bi := 0; var bt := 0.0
		for i in pts.size() - 1:
			var q := Geometry2D.get_closest_point_to_segment(p, pts[i], pts[i + 1]); var dd := q.distance_to(p)
			if dd < best: best = dd; bi = i; bt = q.distance_to(pts[i])
		var left := look; var i := bi; var t := bt
		while i < pts.size() - 1:
			var l := pts[i].distance_to(pts[i + 1])
			if t + left <= l: t += left; break
			left -= l - t; t = 0.0; i += 1
		if i >= pts.size() - 1: tgt = d
		else:
			var dir := (pts[i + 1] - pts[i]).normalized(); tgt = pts[i] + dir * t + MotoSim.right_of(dir) * 2.2
		# Frenar según el giro que viene
		var ahead := pts[bi].distance_to(pts[bi + 1]) - bt
		if bi + 2 < pts.size():
			var ang := absf((pts[bi + 1] - pts[bi]).angle_to(pts[bi + 2] - pts[bi + 1]))
			if ang > 0.4: turn = maxf(0.0, ahead)
	var want := cruise
	if turn > 0 and turn < 34: want = minf(want, sqrt(6.2 * 6.2 + 2 * 5.0 * maxf(0, turn - 5)))
	want = minf(want, sqrt(maxf(0.0, 2 * 5.0 * (dist - 3.0))) + 0.5)
	# Obstáculos: vehículos delante
	var f := b.sim.forward(); var r := b.sim.right()
	for c in g.traffic.cars:
		if not c.on: continue
		var rel := c.pos() - p; var a := rel.dot(f)
		if a > 0 and a < 7 + v * 1.1 and absf(rel.dot(r)) < 1.9: want = minf(want, maxf(0.0, (a - c.len * 0.5 - 3.0) * 0.9))
	var err := wrapf(atan2(-(tgt - p).x, -(tgt - p).y) - b.sim.yaw, -PI, PI)
	out.steer = clampf(-err * 2.4, -1, 1)
	if absf(err) > 1.1: want = minf(want, 3.5)
	if dist < 4.5: want = 0.0
	if v < want - 0.4: out.throttle = 1.0
	elif v > want + 0.8 or want <= 0.05: out.brake = 1.0 if v > 0.3 else 0.0
	stuck = stuck + dt if v < 0.6 and dist > 7 else 0.0
	if reverse > 0: reverse -= dt; out.throttle = 0; out.brake = 1.0; out.steer = -out.steer
	elif stuck > 5.0: stuck = 0.0; reverse = 1.4; recoveries += 1; if recoveries % 4 == 0: b.recover()
