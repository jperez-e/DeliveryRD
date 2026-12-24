class_name PlayerBike
extends CharacterBody3D
## Une la simulación, las colisiones y el modelo. La representación se interpola aparte de la física.
var sim := MotoSim.new()
var model := MotoModel.new()
var L: CityLayout
var stats := {}
var surf := 0
var road_yaw := NAN
var wet := 0.0
var crash := 0.0          ## segundos restantes en el suelo
var safe := 0.0           ## inmunidad tras caer
var frozen := false
var headlight := SpotLight3D.new()
var dust := CPUParticles3D.new()
var smoke := CPUParticles3D.new()
var shadow := MeshInstance3D.new()
var _p0 := Vector3.ZERO; var _p1 := Vector3.ZERO; var _y0 := 0.0; var _y1 := 0.0
var _hit_cd := 0.0
var _good := Vector3.ZERO; var _good_yaw := 0.0; var _good_t := 0.0
var _tumble := 0.0
var throttle := 0.0
var brake := 0.0

func _ready() -> void:
	L = Content.layout
	collision_layer = 2; collision_mask = 1 | 4 | 8; motion_mode = MOTION_MODE_FLOATING; max_slides = 4
	var c := CollisionShape3D.new(); var s := CapsuleShape3D.new(); s.radius = 0.4; s.height = 1.9; c.shape = s; c.rotation.x = PI / 2; c.position.y = 0.75; add_child(c)
	add_child(model); model.top_level = true
	headlight.light_energy = 3.4; headlight.light_color = Color("ffedc4"); headlight.spot_range = 32; headlight.spot_angle = 34; headlight.position = Vector3(0, 1.15, -0.7); headlight.rotation.x = -0.14; model.add_child(headlight)
	for p in [dust, smoke]:
		var q := SphereMesh.new(); q.radius = 0.16; q.height = 0.32; q.radial_segments = 6; q.rings = 3
		var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.vertex_color_use_as_albedo = true; q.material = m
		p.mesh = q; p.amount = 18; p.lifetime = 0.7; p.local_coords = false; p.emitting = false; p.direction = Vector3(0, 1, 0.6); p.spread = 35; p.initial_velocity_min = 0.6; p.initial_velocity_max = 1.8; p.gravity = Vector3(0, 0.4, 0); p.position = Vector3(0, 0.15, 0.75); p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var cv := Curve.new(); cv.add_point(Vector2(0, 0.5)); cv.add_point(Vector2(1, 2.2)); cv.max_value = 2.5; p.scale_amount_curve = cv
		var g := Gradient.new(); g.set_color(0, Color(1, 1, 1, 0.45)); g.set_color(1, Color(1, 1, 1, 0)); p.color_ramp = g
		model.add_child(p)
	var bk := MeshKit.new(); bk.flat(-0.42, -1.0, 0.42, 1.0, 0.03, Color(0, 0, 0)); shadow.mesh = bk.commit()
	var sm := StandardMaterial3D.new(); sm.albedo_color = Color(0, 0, 0, 0.35); sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; shadow.material_override = sm; model.add_child(shadow)
	Bus.vehicle_changed.connect(refresh); Bus.look_changed.connect(refresh); Bus.settings_changed.connect(_settings)
	refresh(); _settings()

func _settings() -> void: shadow.visible = Settings.v.shadows == 0

func refresh() -> void:
	stats = State.vehicle_stats()
	model.build(State.bike_def().style, State.look(), true)

func place(p: Vector3, yaw: float) -> void:
	p.y = L.height(Vector2(p.x, p.z))
	global_position = p; sim.reset(yaw, p.y); rotation.y = yaw
	_p0 = p; _p1 = p; _y0 = yaw; _y1 = yaw; _good = p; _good_yaw = yaw; crash = 0.0; model.tilt.rotation = Vector3.ZERO

func planar() -> Vector2: return Vector2(global_position.x, global_position.z)
func kmh() -> float: return absf(sim.speed()) * 3.6

func _physics_process(dt: float) -> void:
	_p0 = _p1; _y0 = _y1
	_hit_cd -= dt; safe -= dt
	var p := planar()
	surf = L.surface(p)
	if crash > 0.0:
		crash -= dt
		sim.vel = sim.vel.move_toward(Vector2.ZERO, 22 * dt)
		_move(dt)
		if crash <= 0.0: _stand_up()
		return
	throttle = Controls.throttle(); brake = Controls.brake(); var steer := Controls.steer()
	if frozen: throttle = 0.0; brake = 1.0 if sim.speed() > 0.3 else 0.0; steer = 0.0
	var env := {"grip": 1.0, "top": 1.0, "drag": 0.0, "road_yaw": NAN, "assist": 1.0 if Settings.v.assist else 0.0}
	match surf:
		CityLayout.Surf.ACERA: env.top = 0.9
		CityLayout.Surf.CONCRETO: env.grip = 0.97
		CityLayout.Surf.GRAMA: env.grip = 0.72; env.top = 0.62; env.drag = 0.8
		CityLayout.Surf.TIERRA: env.grip = 0.74; env.top = 0.88
		CityLayout.Surf.ARENA: env.grip = 0.55; env.top = 0.55; env.drag = 1.4
		CityLayout.Surf.MADERA: env.grip = 0.9
	env.grip *= 1.0 - 0.26 * wet
	road_yaw = NAN
	if env.assist > 0:
		for e: CityLayout.Edge in L.edges_near(p):
			var d := p - e.p; var t := d.dot(e.dir)
			if t > 0 and t < e.length and absf(d.cross(e.dir)) < e.half:
				var f := e.dir if e.dir.dot(sim.forward()) > 0 else -e.dir
				road_yaw = atan2(-f.x, -f.y); break
	env.road_yaw = road_yaw
	sim.step(dt, throttle, brake, steer, stats, env)
	_move(dt)
	# Combustible y desgaste
	var dist := sim.vel.length() * dt
	if State.mode != "rapida":
		var g := State.bike(); var before: float = g.fuel
		g.fuel = maxf(0.0, g.fuel - dist / 100.0 * stats.fuel_use * (0.75 + 0.5 * throttle))
		g.condition = maxf(0.0, g.condition - dist / 100.0 * 0.0011 / stats.durability)
		if before > 0 and g.fuel <= 0: stats = State.vehicle_stats(); Bus.say("Sin combustible. Llega despacio a una bomba o pide auxilio en el teléfono.", "gota", Pal.CORAL)
		elif before >= 18 and g.fuel < 18: Bus.say("Te queda poco combustible", "gota", Pal.SOL)
	State.add_stat("meters", dist)
	# Último lugar seguro sobre la calle
	_good_t += dt
	if _good_t > 1.0 and surf in [0, 2] and not sim.air and kmh() > 5: _good_t = 0.0; _good = global_position; _good_yaw = road_yaw if not is_nan(road_yaw) else sim.yaw
	if surf == CityLayout.Surf.AGUA and sim.y < -0.9: Audio.play("agua"); splash()

func splash() -> void:
	Bus.player_crashed.emit(); Bus.say("¡Al agua! Te sacaron, pero mojado.", "gota", Pal.TURQUESA)
	place(_good, _good_yaw); safe = 2.0

func _move(dt: float) -> void:
	var before := sim.vel
	velocity = Vector3(sim.vel.x, 0, sim.vel.y); rotation.y = sim.yaw
	move_and_slide()
	for i in get_slide_collision_count():
		var c := get_slide_collision(i); var n3 := c.get_normal(); var n := Vector2(n3.x, n3.z)
		if n.length() < 0.3: continue
		n = n.normalized()
		var other := c.get_collider()
		var force := sim.hit(n)
		if other is Node and other.has_meta("sector"):
			if _hit_cd <= 0: Bus.say("%s está bloqueado. Saca el permiso en Teléfono › Mapa." % Content.SECTOR_INFO[other.get_meta("sector")].name, "candado", Pal.SOL); _hit_cd = 2.0
			continue
		if force > 1.6 and _hit_cd <= 0.0 and crash <= 0.0 and safe <= 0.0: _impact(force)
	global_position.y = 0.0
	var p := planar(); var f := sim.forward() * 0.75
	var h := L.height(p)
	if h - sim.y > 0.62: # lateral de una rampa u otro escalón alto
		global_position = Vector3(_p0.x, 0, _p0.z); sim.vel = -before * 0.2; h = L.height(planar()); p = planar()
	var was := sim.air
	sim.vertical(dt, h, L.height(p + f), L.height(p - f))
	global_position.y = sim.y
	if was and not sim.air and sim.landed > 2.0:
		model.kick(sim.landed * 0.32); Audio.play("choque", 1.4, -14)
		if sim.air_time > 0.35: State.add_stat("jumps")
	_p1 = global_position; _y1 = sim.yaw

func _impact(force: float) -> void:
	_hit_cd = 0.45
	Audio.play("choque", clampf(1.3 - force * 0.03, 0.7, 1.3), clampf(-12 + force, -10, 2)); Settings.buzz(int(20 + force * 7), clampf(force / 12, 0.2, 1))
	if State.mode != "rapida": State.bike().condition = maxf(0.0, State.bike().condition - force * 0.0032 / stats.durability)
	State.add_stat("hits"); stats = State.vehicle_stats(); Bus.player_hit.emit(force)
	if force > 9.0 + 3.0 * stats.stability: fall()

func fall() -> void:
	crash = 1.5; _tumble = 0.0; State.add_stat("crashes"); Bus.player_crashed.emit()

func _stand_up() -> void:
	safe = 1.6; crash = 0.0
	sim.vel = Vector2.ZERO; model.tilt.rotation = Vector3.ZERO; model.rider.position = Vector3.ZERO; model.rider.rotation = Vector3.ZERO

func recover() -> void: place(_good, _good_yaw); safe = 1.5

func _process(dt: float) -> void:
	var f := Engine.get_physics_interpolation_fraction()
	model.global_position = _p0.lerp(_p1, f); model.rotation.y = lerp_angle(_y0, _y1, f)
	var v := sim.speed()
	if crash > 0.0:
		_tumble = minf(1.0, _tumble + dt * 3.2)
		var e := 1.0 - pow(1.0 - _tumble, 2.0)
		model.tilt.rotation.z = -1.35 * e; model.rider.position = Vector3(1.3, 0.35 * sin(PI * _tumble), -1.3) * e; model.rider.rotation = Vector3(-2.2 * e, 0, 0.5)
	else: model.pose(dt, sim.lean, sim.pitch, sim.steer, v, brake > 0.1 and v > 0.2)
	var skid := (sim.drifting or sim.slip > 0.45) and not sim.air and crash <= 0
	smoke.emitting = skid and surf in [0, 1, 2]; dust.emitting = not sim.air and absf(v) > 4 and surf in [3, 4, 5]
	dust.color = Color("d9b98a") if surf != 3 else Color("9fbf7a")
	headlight.visible = State.is_night() or Events.sum("rain") > 0
	var r := clampf(absf(v) / 17.0, 0, 1.6)
	# Marchas simuladas: el tono sube y cae en cada cambio
	var gear := fmod(r * 3.4, 1.0) if r < 0.88 else 0.75 + r * 0.2
	var pitch := State.bike_def().engine_pitch * (0.72 + 0.62 * gear + 0.25 * r)
	Audio.loop("motor", (0.25 + 0.4 * throttle + 0.2 * r) if absf(v) > 0.8 or throttle > 0 else 0.0, pitch); Audio.loop("ralenti", 0.35 if absf(v) <= 0.8 and throttle <= 0 else 0.0, State.bike_def().engine_pitch)
	Audio.loop("derrape", (0.5 if sim.drifting else sim.slip * 0.5) if skid else 0.0, 1.5)
