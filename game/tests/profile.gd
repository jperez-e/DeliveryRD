extends Node
## Mide el coste de CPU de cada sistema llamando a su _process/_physics_process por separado.
func _ready() -> void:
	State.reset(); State.tutorial = 6; State.player_pos = Vector3(172, 0, -10); Flow.next = {}; Settings.v.merge(Settings.preset("medio"), true); Settings.apply()
	var g: Game = load("res://world/game.tscn").instantiate(); add_child(g); Controls.bot = {"throttle": 0.5, "brake": 0.0, "steer": 0.0}; await get_tree().create_timer(5).timeout
	var rows := []
	var all: Array[Node] = [g]; var i := 0
	while i < all.size(): all.append_array(all[i].get_children()); i += 1
	for n in [Bus, Diag, Settings, Content, Audio, State, Save, Flow]: all.append(n)
	for n in all:
		for m in ["_process", "_physics_process"]:
			if n.get_script() == null or not n.has_method(m): continue
			var t := Time.get_ticks_usec(); for k in 40: n.call(m, 0.016)
			rows.append([(Time.get_ticks_usec() - t) / 40000.0, "%s.%s" % [n.get_script().resource_path.get_file(), m]])
	rows.sort_custom(func(a, b) -> bool: return a[0] > b[0])
	for r in rows.slice(0, 12): print("%.2f ms  %s" % r)
	print("nodos: ", get_tree().get_node_count()); Diag.close_session(); get_tree().quit()
