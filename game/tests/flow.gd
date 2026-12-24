extends Node
## Recorrido completo por las escenas reales, como lo haría una persona.
var fails := 0
func check(ok: bool, w: String) -> void:
	if not ok: fails += 1
	print("%s %s" % ["  ok   " if ok else "FALLO ", w])
func until(f: Callable, s := 40.0) -> bool:
	var t := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t < s * 1000:
		if f.call(): return true
		await get_tree().process_frame
	return false
func menu() -> Node: var c := get_tree().current_scene; return c if c != null and c.has_method("home") else null
func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS; Save.dir = "user://prueba"; DirAccess.make_dir_recursive_absolute(Save.dir); for s in 4: Save.erase(s)
	Content.set_meta("avisado", 1); get_tree().current_scene = null; await get_tree().process_frame; await get_tree().process_frame
	var t0 := Time.get_ticks_msec(); get_tree().change_scene_to_file("res://ui/boot.tscn"); check(await until(func() -> bool: return menu() != null and not Flow.busy), "arranque llega al menú en %d ms" % (Time.get_ticks_msec() - t0))
	for i in 30: await get_tree().process_frame
	menu()._new(1); State.player_name = "Prueba"; t0 = Time.get_ticks_msec(); Flow.play(); check(await until(func() -> bool: return Game.me != null and Game.me.hud != null and not Flow.busy), "nueva partida jugable en %d ms" % (Time.get_ticks_msec() - t0))
	for i in 60: await get_tree().physics_frame
	State.money = 5555; Game.me.hud.pause(); Game.me.hud.leave(); check(await until(func() -> bool: return menu() != null and not Flow.busy), "salir al menú"); check(not get_tree().paused, "el menú no queda en pausa"); check(Save.peek(1).data.money == 5555, "salir guarda la partida")
	for k in 3:
		Flow.play("rapida", {"mode": "rapida", "sector": "malecon", "vehicle": "mula"}); await until(func() -> bool: return Game.me != null and Game.me.session != null and Game.me.hud != null and not Flow.busy); for i in 90: await get_tree().physics_frame
		Game.me.session.time = 0.01; await until(func() -> bool: return Game.me.session.over); Game.me.hud.leave(); check(await until(func() -> bool: return menu() != null and not Flow.busy) and State.mode == "historia" and State.money == 5555, "entrega rápida %d y vuelta con la historia intacta" % (k + 1)); await get_tree().process_frame
	State.reset(); check(Save.read(1), "continuar"); Flow.play(); check(await until(func() -> bool: return Game.me != null and Game.me.hud != null and not Flow.busy) and State.money == 5555 and State.player_name == "Prueba", "la partida continúa donde quedó")
	print("RESULTADO flujo fallos=%d nodos=%d" % [fails, get_tree().get_node_count()]); Save.erase(1); Diag.close_session(); get_tree().quit(1 if fails else 0)
