extends Node
## Toca al azar todos los botones de todas las pantallas buscando errores y estados inválidos.
func _buttons(n: Node, out: Array) -> void:
	if n is Button and n.is_visible_in_tree() and not n.disabled and n.text != "Exportar archivos" and n.text != "Copiar resumen" and n.text != "Salir": out.append(n)
	if n is HSlider: out.append(n)
	for c in n.get_children(): _buttons(c, out)
func _hit(root: Node, times: int, tag: String) -> void:
	var k := 0
	for i in times:
		if not is_instance_valid(root) or not root.is_inside_tree(): break
		var b := []; _buttons(root, b); if b.is_empty(): break
		var x: Control = b.pick_random()
		if x is HSlider: x.value = randf_range(x.min_value, x.max_value)
		else: x.pressed.emit()
		k += 1; await get_tree().process_frame
		if State.money < -20000 or is_nan(State.reputation): print("FALLO estado inválido en ", tag)
	print("  ok    %s: %d toques" % [tag, k])
func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS; seed(int(OS.get_environment("SEMILLA")) if OS.has_environment("SEMILLA") else 5); Save.dir = "user://prueba"; DirAccess.make_dir_recursive_absolute(Save.dir); var keep: Dictionary = Settings.v.duplicate()
	for rich in [false, true]:
		State.reset(); State.active = true; State.tutorial = 6; if rich: State.money = 900000; State.level = 15; State.skill_points = 14; State.reputation = 90
		var gar: Node = load("res://ui/garage.gd").new(); add_child(gar); await _hit(gar, 250, "garaje"); gar.queue_free()
		var st: Node = load("res://ui/settings_panel.gd").new(); add_child(st); await _hit(st, 200, "configuración"); st.queue_free(); State.mode = "historia"
		Flow.next = {}; var g: Game = load("res://world/game.tscn").instantiate(); add_child(g); g.process_mode = PROCESS_MODE_PAUSABLE
		for t in ["pedidos", "mapa", "mensajes", "historial", "contratos", "empresa", "perfil"]:
			for r in 6:
				if g.hud.phone == null: g.hud.open_phone(t)
				await _hit(g.hud.phone, 25, "teléfono " + t)
		if g.hud.phone: g.hud.phone.closed.emit()
		for id in ["accion", "bocina", "camara", "telefono", "pausa"]: g.hud._tap(id); await get_tree().process_frame; g.hud.back(); await get_tree().process_frame
		get_tree().paused = false; if g.hud.pause_m: g.hud.back()
		for i in 120: await get_tree().physics_frame
		var ok := Save.write(1) and Save.read(1); print("%s partida válida tras el azar: %s, %d repartidores" % ["  ok   " if ok else "FALLO ", Economy.fmt(State.money), State.company.get("staff", []).size()]); g.queue_free(); await get_tree().process_frame
	Save.erase(1); Settings.v = keep; Settings.store(); print("FIN"); Diag.close_session(); get_tree().quit()
