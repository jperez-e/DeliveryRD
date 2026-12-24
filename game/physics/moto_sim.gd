class_name MotoSim
extends RefCounted
## Física arcade de la motocicleta, sin nodos: entra control + entorno, sale velocidad y postura.
## Mantiene un vector de velocidad propio, así que el derrape sale de la diferencia entre rumbo y movimiento.

const GRAVITY := 22.0

var vel := Vector2.ZERO      ## velocidad en el plano (x, z)
var yaw := 0.0
var yaw_rate := 0.0
var steer := 0.0             ## dirección suavizada, -1 izquierda .. 1 derecha
var lean := 0.0
var pitch := 0.0
var y := 0.0
var vy := 0.0
var air := false
var air_time := 0.0
var landed := 0.0            ## fuerza del último aterrizaje, se consume fuera
var slip := 0.0              ## 0..1, cuánto patina
var drifting := false
var _accel_vis := 0.0

func forward() -> Vector2: return Vector2(-sin(yaw), -cos(yaw))
func right() -> Vector2: return Vector2(cos(yaw), -sin(yaw))
func speed() -> float: return vel.dot(forward())

func reset(p_yaw: float, p_y := 0.0) -> void:
	vel = Vector2.ZERO; yaw = p_yaw; yaw_rate = 0.0; steer = 0.0; lean = 0.0; pitch = 0.0
	y = p_y; vy = 0.0; air = false; slip = 0.0; drifting = false; landed = 0.0; _accel_vis = 0.0

## st: top_speed, accel, brake, handling, grip, stability
## env: grip (superficie), top (multiplicador), drag, road_yaw (o NAN), assist
func step(dt: float, throttle: float, brake: float, steer_in: float, st: Dictionary, env: Dictionary) -> void:
	var fwd := forward()
	var v := vel.dot(fwd)
	var side := vel.dot(right())
	var av := absf(v)
	var grip: float = st.grip * env.grip
	# La dirección entra rápido y vuelve sola más rápido aún.
	steer = move_toward(steer, steer_in, dt * ((6.5 if absf(steer_in) > absf(steer) else 9.0) * st.handling))
	var top: float = st.top_speed * env.top
	var a := 0.0
	if not air:
		if throttle > 0.0 and v > -0.5:
			var r := clampf(v / maxf(top, 0.1), 0.0, 1.5)
			a += throttle * st.accel * (1.3 - 0.45 * r) * (1.0 - pow(r, 2.4)) * lerpf(0.65, 1.0, clampf(grip, 0.0, 1.0))
		if brake > 0.0:
			if v > 0.4: a -= brake * st.brake * clampf(grip, 0.35, 1.2)
			elif throttle <= 0.0: a -= 5.0 * brake * (1.0 if v > -3.6 else 0.0)
		if throttle <= 0.0 and brake <= 0.0: a -= signf(v) * minf(av / dt, 1.3 + av * 0.13)
		elif v < -0.5 and throttle > 0.0: a += 14.0
		if v > top: a -= (v - top) * 1.8
		a -= signf(v) * env.drag * minf(1.0, av)
	var nv := v + a * dt
	if brake > 0.0 and v > 0.4 and nv < 0.0: nv = 0.0
	_accel_vis = lerpf(_accel_vis, a, 1.0 - exp(-8.0 * dt))
	# Giro: radio mínimo a baja velocidad y límite por agarre a alta.
	var max_rate: float = minf(av / 2.7, 2.35 * st.handling)
	var lat_limit: float = 14.5 * lerpf(1.0, grip, 0.75) * st.handling
	max_rate = minf(max_rate, lat_limit / maxf(av, 1.0) * 1.12)
	drifting = not air and v > 6.5 and brake > 0.25 and absf(steer) > 0.45
	if drifting: max_rate *= 1.42
	if air: max_rate *= 0.35
	var target := -steer * max_rate * signf(v if av > 0.2 else 1.0)
	# Ayuda: con el manillar suelto, el motor se endereza con la calle.
	if env.assist > 0.0 and absf(steer_in) < 0.05 and av > 3.0 and not is_nan(env.road_yaw):
		var d := wrapf(env.road_yaw - yaw, -PI, PI)
		if absf(d) < 0.32: target += clampf(d * 3.2, -0.6, 0.6) * env.assist
	yaw_rate = lerpf(yaw_rate, target, 1.0 - exp(-(11.0 if not air else 2.0) * dt))
	yaw = wrapf(yaw + yaw_rate * dt, -PI, PI)
	# La velocidad se reproyecta sobre el nuevo rumbo; lo que sobra es derrape que se come el agarre.
	var world := fwd * nv + right_of(fwd) * side
	var nf := forward(); var nr := right()
	var f2 := world.dot(nf); var s2 := world.dot(nr)
	if not air:
		var k := (2.6 if drifting else 10.0) * clampf(grip, 0.25, 1.3)
		var s3 := s2 * exp(-k * dt)
		f2 += signf(f2) * (absf(s2) - absf(s3)) * (0.55 if drifting else 0.8)
		s2 = s3
	vel = nf * f2 + nr * s2
	slip = clampf(absf(s2) / 5.0, 0.0, 1.0)
	var want := clampf(atan(-yaw_rate * f2 / 11.0), -0.82, 0.82)
	lean = lerpf(lean, want, 1.0 - exp(-9.0 * dt))

static func right_of(f: Vector2) -> Vector2: return Vector2(-f.y, f.x)

## Suelo analítico: h es la altura bajo el centro, slope la pendiente en el rumbo.
func vertical(dt: float, h: float, h_front: float, h_back: float) -> void:
	landed = 0.0
	var slope := atan2(h_front - h_back, 1.5)
	if air:
		vy -= GRAVITY * dt
		y += vy * dt
		air_time += dt
		pitch = lerpf(pitch, clampf(vy * 0.03, -0.35, 0.35), 1.0 - exp(-3.0 * dt))
		if y <= h:
			landed = -vy
			y = h; vy = 0.0; air = false
	else:
		var climb := (h - y) / dt
		if climb < vy - GRAVITY * dt * 1.6 and h < y - 0.05:
			air = true; air_time = 0.0
			vy = clampf(vy, 0.0, 9.0)
			y += vy * dt
		else:
			vy = lerpf(vy, clampf(climb, -12.0, 12.0), 0.5)
			y = h
		pitch = lerpf(pitch, slope + clampf(_accel_vis * 0.006, -0.07, 0.05), 1.0 - exp(-14.0 * dt))

## Rebote contra una pared de normal n. Devuelve la fuerza del golpe en m/s.
func hit(n: Vector2) -> float:
	var into := -vel.dot(n)
	if into <= 0.0: return 0.0
	vel += n * into * 1.22
	vel *= 1.0 - clampf(into * 0.035, 0.0, 0.5)
	return into
