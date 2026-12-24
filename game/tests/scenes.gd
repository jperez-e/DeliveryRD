extends Node
## Capturas de juego en distintos lugares, horas y climas: «nombre:x,z:rumbo:hora[:lluvia][:mirada]».
func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS; State.reset(); State.mode = "libre_prueba"; State.tutorial = 6; State.sectors = CityLayout.SECTORS.keys()
	var q: String = OS.get_environment("CALIDAD"); if q != "": Settings.v.merge(Settings.preset(q), true); Settings.apply()
	var ex := OS.get_environment("AJUSTES") # p. ej. scale=1.0,effects=0
	for kv in ex.split(",", false): Settings.v[kv.get_slice("=", 0)] = str_to_var(kv.get_slice("=", 1))
	Settings.apply(); Settings.v.fps = 0; Engine.max_fps = 0
	for a in OS.get_cmdline_user_args():
		var p := a.split(":"); var o := p[1].split_floats(","); State.mode = "historia"
		State.player_pos = Vector3(o[0], 0, o[1]); State.player_yaw = deg_to_rad(float(p[2])); State.minute = float(p[3]) * 60; Flow.next = {}
		var g: Game = load("res://world/game.tscn").instantiate(); add_child(g); g.hud.pad.force_show = true; Settings.v.show_fps = true
		if "lluvia" in p: Events.active = [{"def": Content.get_def("events", "aguacero"), "until": 1e9, "data": {}}]; g.day.raining = 1.0; g.day.wet = 1.0
		if "fiesta" in p: g.world.set_party(true)
		Controls.bot = {"throttle": 0.55, "brake": 0.0, "steer": 0.0}
		await get_tree().create_timer(3.5).timeout; var f0 := Engine.get_frames_drawn(); var t0 := Time.get_ticks_usec(); await get_tree().create_timer(3.0).timeout
		print("%s: %.1f FPS, %d dibujos, %dk tri, tráfico %d" % [p[0], (Engine.get_frames_drawn() - f0) * 1e6 / (Time.get_ticks_usec() - t0), Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1000, g.traffic.active()])
		var vr := get_viewport().get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vr, true); await get_tree().create_timer(1.0).timeout
		var near := 0
		for c in g.traffic.cars: if c.on and c.pos().distance_to(g.bike.planar()) < 60: near += 1
		print("   proceso %.1f ms, física %.1f ms, render CPU %.1f ms, GPU %.1f ms, vehículos a <60 m: %d" % [Performance.get_monitor(Performance.TIME_PROCESS) * 1000, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000, RenderingServer.viewport_get_measured_render_time_cpu(vr), RenderingServer.viewport_get_measured_render_time_gpu(vr), near])
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("res://shots/z_%s.jpg" % p[0], 0.88); g.queue_free(); await get_tree().process_frame
	Diag.close_session(); get_tree().quit()
