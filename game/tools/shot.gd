extends Node3D
## Capturas del mundo: ./g.sh res://tools/shot.tscn -- nombre:x,y,z:mx,my,mz:hora ...
func _ready() -> void:
	DirAccess.make_dir_recursive_absolute("res://shots")
	Controls.setup(); State.reset(); Settings.v.merge(Settings.PRESETS.alto, true); Settings.apply()
	var w := World.new(); add_child(w); w.set_locks(["barrio", "centro", "malecon", "industrial", "altos"]); w.spawn_dominoes([])
	var dc := DayCycle.new(); add_child(dc)
	var c := Camera3D.new(); c.far = 1400; c.fov = 65; add_child(c); c.make_current()
	for i in 3:
		var m := MotoModel.new(); add_child(m); var id: String = ["guaraguao", "mula", "relampago"][i]
		State.garage[id] = {"up": {}, "condition": 1.0, "fuel": 50.0, "pintura": "pintura_fabrica", "caja": "caja_azul", "diseno": ["diseno_liso", "diseno_franja", "diseno_llamas"][i]}
		m.build(Content.vehicle(id).style, State.look(id), i != 2); m.position = Vector3(-213 - i * 1.7, 0, -40 + i * 0.4); m.rotation.y = 0.5
	for a in OS.get_cmdline_user_args():
		var p := a.split(":"); var o := p[1].split_floats(","); var t := p[2].split_floats(",")
		c.position = Vector3(o[0], o[1], o[2]); c.look_at(Vector3(t[0], t[1], t[2])); State.minute = float(p[3]) * 60
		if p.size() > 4: Events.active = [{"def": Content.get_def("events", "aguacero"), "until": 1e9, "data": {}}]; dc.raining = 1.0; dc.wet = 1.0
		else: Events.active = []; dc.raining = 0; dc.wet = 0
		for i in 8: dc._t = 9.0; dc.update(0.016, c.position, c.position); await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("res://shots/%s.jpg" % p[0], 0.85)
		print(p[0], " draws=", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), " tris=", Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	Diag.close_session(); get_tree().quit()
