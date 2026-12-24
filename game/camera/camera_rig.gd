class_name CameraRig
extends Camera3D
## Cámara en tercera persona: sigue el rumbo, abre el campo con la velocidad y no atraviesa edificios.
const VIEWS := [[4.3, 1.9, 1.15], [5.9, 2.6, 1.2], [8.6, 4.3, 1.0]]
var bike: PlayerBike
var yaw := 0.0
var look := Vector2.ZERO      ## giro manual
var look_t := 0.0
var shake := 0.0
var _dist := 5.0
var _pos := Vector3.ZERO
var roll := 0.0

func setup(b: PlayerBike) -> void:
	bike = b; far = 1400; near = 0.12; fov = 64; snap()
	Bus.player_hit.connect(func(f: float) -> void: shake = minf(1.0, f / 14.0))

func snap() -> void:
	yaw = bike.sim.yaw; look = Vector2.ZERO; _dist = VIEWS[Settings.v.cam_dist][0]; _pos = bike.model.global_position

func drag(d: Vector2) -> void:
	look.x = wrapf(look.x - d.x * 0.006 * Settings.v.cam_sens, -PI, PI); look.y = clampf(look.y + d.y * 0.004 * Settings.v.cam_sens, -0.5, 0.7); look_t = 1.4

func _process(dt: float) -> void:
	if bike == null: return
	var calm: bool = Settings.v.cam_calm
	var v: Array = VIEWS[Settings.v.cam_dist]
	var sp := bike.sim.speed(); var r := clampf(absf(sp) / 24.0, 0, 1)
	var want := bike.model.rotation.y
	if sp < -0.8: want = yaw
	else: want += bike.sim.yaw_rate * 0.10
	yaw = lerp_angle(yaw, want, 1.0 - exp(-dt * lerpf(2.6, 5.4, clampf(absf(sp) / 8.0, 0, 1)) * (0.6 + 0.4 * Settings.v.cam_sens)))
	look_t -= dt
	if look_t < 0 and absf(sp) > 1.5: look = look.lerp(Vector2.ZERO, 1.0 - exp(-3.0 * dt))
	_pos = _pos.lerp(bike.model.global_position, 1.0 - exp(-dt * 22.0))
	if _pos.distance_to(bike.model.global_position) > 6: _pos = bike.model.global_position
	_pos.x = bike.model.global_position.x; _pos.z = bike.model.global_position.z
	var focus := _pos + Vector3(0, v[2], 0)
	var b := Basis(Vector3.UP, yaw + look.x)
	var back := (b * Vector3(0, v[1] - v[2] + look.y * 4.0, v[0] + (0.0 if calm else r * 0.9)))
	var full := back.length(); var dir := back / full
	var q := PhysicsRayQueryParameters3D.create(focus, focus + dir * (full + 0.35), 1)
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	var d := full if hit.is_empty() else maxf(1.1, focus.distance_to(hit.position) - 0.35)
	_dist = d if d < _dist else lerpf(_dist, d, 1.0 - exp(-3.5 * dt))
	global_position = focus + dir * _dist
	global_position.y = maxf(global_position.y, Content.layout.height(Vector2(global_position.x, global_position.z)) + 0.5)
	look_at(focus + b * Vector3(0, 0.15, -2.2 - r * 2.0))
	shake = maxf(0.0, shake - dt * 2.6)
	if not calm:
		roll = lerpf(roll, -bike.sim.lean * 0.12, 1.0 - exp(-5.0 * dt)); rotate_object_local(Vector3.BACK, roll)
		if shake > 0: h_offset = randf_range(-1, 1) * shake * 0.12; v_offset = randf_range(-1, 1) * shake * 0.12
		else: h_offset = 0; v_offset = 0
	fov = lerpf(fov, 62.0 + (0.0 if calm else 15.0 * r * r + (2.5 if bike.throttle > 0.5 else 0.0)), 1.0 - exp(-4.0 * dt))
