class_name DayCycle
extends Node3D
## Sol, luna, cielo, niebla y lluvia según la hora y el clima.
# hora: [cielo alto, horizonte, luz, energía, ambiente, energía ambiente, noche]
const KEYS := [
	[0.0, "0b1636", "1d2f55", "7f9be0", 0.42, "3d5590", 0.95, 1.0], [5.0, "14224c", "4a4a72", "8f9be0", 0.40, "4a5a90", 0.95, 1.0], [6.2, "4a78b8", "ffb98a", "ffb074", 0.85, "b08f92", 0.85, 0.35],
	[7.5, "4b9be0", "ffe3bd", "ffe0b0", 1.15, "9db4cc", 0.85, 0.0], [12.0, "2f8fe6", "cfeefc", "fff6e2", 1.35, "a9c6dc", 0.9, 0.0], [16.0, "3b8fdc", "e6eed8", "ffe9c0", 1.25, "a9bccb", 0.88, 0.0],
	[18.2, "5a6fb4", "ff9a5e", "ff9550", 1.05, "b58d94", 0.85, 0.25], [19.3, "28306a", "d8627a", "b88ad0", 0.5, "6a619c", 0.92, 0.85], [20.3, "0f1a40", "28396a", "7f9be0", 0.42, "41589a", 0.95, 1.0], [24.0, "0b1636", "1d2f55", "7f9be0", 0.42, "3d5590", 0.95, 1.0]]
var sun := DirectionalLight3D.new()
var env := Environment.new()
var we := WorldEnvironment.new()
var dome := MeshInstance3D.new()
var sky_mat := ShaderMaterial.new()
var rain := CPUParticles3D.new()
var wet := 0.0
var raining := 0.0
var _t := 99.0
var _thunder := 8.0

func _ready() -> void:
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.fog_enabled = true; env.fog_mode = Environment.FOG_MODE_DEPTH; env.fog_depth_curve = 1.4; env.fog_sky_affect = 0.0
	we.environment = env; add_child(we)
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; sun.shadow_bias = 0.04; sun.shadow_normal_bias = 1.6; sun.directional_shadow_fade_start = 0.8; sun.shadow_opacity = 0.82
	add_child(sun)
	sky_mat.shader = preload("res://time/cielo.gdshader")
	var s := SphereMesh.new(); s.radius = 900; s.height = 1800; s.radial_segments = 24; s.rings = 14
	dome.mesh = s; dome.material_override = sky_mat; dome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; dome.sorting_offset = -1000; add_child(dome)
	var q := QuadMesh.new(); q.size = Vector2(0.018, 0.7)
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color(0.8, 0.9, 1, 0.38); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y; q.material = m
	rain.mesh = q; rain.amount = 260; rain.lifetime = 0.55; rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; rain.emission_box_extents = Vector3(13, 1, 13); rain.direction = Vector3.DOWN; rain.spread = 2; rain.gravity = Vector3.ZERO; rain.initial_velocity_min = 20; rain.initial_velocity_max = 25; rain.emitting = false; rain.local_coords = false; rain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(rain)
	Bus.settings_changed.connect(_settings); _settings()

func _settings() -> void:
	var q: int = Settings.v.shadows
	sun.shadow_enabled = q > 0
	sun.directional_shadow_max_distance = 55.0 if q == 1 else 90.0
	RenderingServer.directional_shadow_atlas_set_size(2048 if q < 2 else 4096, true)
	rain.amount = [90, 240, 420][Settings.v.effects]
	_t = 99.0

func update(dt: float, focus: Vector3, cam: Vector3, vel := Vector3.ZERO) -> void:
	dome.global_position = Vector3(cam.x, 0, cam.z)
	var target := clampf(Events.sum("rain"), 0, 1)
	raining = move_toward(raining, target, dt * 0.12); wet = move_toward(wet, 1.0 if raining > 0.3 else 0.0, dt * (0.1 if raining > 0.3 else 0.02))
	rain.global_position = cam + Vector3(vel.x, 0, vel.z) * 0.45 + Vector3(0, 9, 0)
	rain.emitting = raining > 0.15
	Audio.loop("lluvia", raining * 0.8)
	if raining > 0.7:
		_thunder -= dt
		if _thunder < 0: _thunder = randf_range(14, 34); Audio.play("trueno", randf_range(0.7, 1.0), -4)
	_t += dt
	if _t > 0.25: _t = 0.0; _apply(focus)

func _apply(_focus: Vector3) -> void:
	var h := State.hour()
	var i := 0
	while i < KEYS.size() - 2 and KEYS[i + 1][0] <= h: i += 1
	var a: Array = KEYS[i]; var b: Array = KEYS[i + 1]
	var t := clampf((h - a[0]) / (b[0] - a[0]), 0, 1); t = t * t * (3 - 2 * t)
	var c := func(k: int) -> Color: return Color(a[k]).lerp(Color(b[k]), t)
	var f := func(k: int) -> float: return lerpf(a[k], b[k], t)
	var night: float = f.call(7)
	var g := raining * 0.75
	var top: Color = (c.call(1) as Color).lerp(Color("6f8391").darkened(night * 0.75), g); var hor: Color = (c.call(2) as Color).lerp(Color("a9b8c0").darkened(night * 0.75), g)
	var lc: Color = c.call(3)
	sun.light_color = lc.lerp(Color("c9d6e0"), g); sun.light_energy = f.call(4) * (1.0 - 0.6 * g) * lerpf(0.72, 1.0, night)
	env.ambient_light_color = c.call(5); env.ambient_light_energy = f.call(6) * (1.0 - 0.1 * g) * lerpf(0.74, 0.95, night)
	env.fog_light_color = hor; env.background_color = hor
	var far: float = Settings.v.distance
	env.fog_depth_begin = far * lerpf(0.35, 0.12, g); env.fog_depth_end = far * lerpf(2.6, 1.2, g); env.fog_density = 0.85
	# De día el sol cruza de este a oeste; de noche la luna queda alta
	var day := clampf((h - 5.6) / 13.2, 0.0, 1.0)
	var el := deg_to_rad(16 + 52 * sin(PI * day)); var az := lerpf(PI * 0.42, -PI * 0.62, day)
	if night > 0.6: el = deg_to_rad(58); az = 0.8
	sun.rotation = Vector3(-el, az, 0)
	sky_mat.set_shader_parameter("alto", top); sky_mat.set_shader_parameter("bajo", hor); sky_mat.set_shader_parameter("sol_color", lc)
	sky_mat.set_shader_parameter("sol_dir", sun.global_basis.z); sky_mat.set_shader_parameter("noche_c", night); sky_mat.set_shader_parameter("nubes", 0.35 + raining * 0.65); sky_mat.set_shader_parameter("gris", g)
	RenderingServer.global_shader_parameter_set("noche", maxf(night, g * 0.35)); RenderingServer.global_shader_parameter_set("mojado", wet)
	RenderingServer.global_shader_parameter_set("cielo_color", hor.lerp(top, 0.35)); RenderingServer.global_shader_parameter_set("viento", 0.4 + raining * 1.1)
