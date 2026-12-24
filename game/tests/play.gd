extends Node
## Juega de verdad: tutorial, varias entregas, mejoras y nuevas entregas. Con «--» shots guarda capturas.
var g: Game; var bot: Bot; var shots := false; var n := 0; var goal := 4
var log_t := 0.0; var fails := 0; var results: Array = []; var t := 0.0; var shot_t := 3.0

func check(ok: bool, what: String) -> void:
	if not ok: fails += 1
	print("%s %s" % ["  ok   " if ok else "FALLO ", what])

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		if a == "shots": shots = true
		elif a.is_valid_int(): goal = int(a)
	Save.dir = "user://prueba"; DirAccess.make_dir_recursive_absolute(Save.dir); Save.erase(1); Save.slot = 1
	DirAccess.make_dir_recursive_absolute("res://shots"); Settings.v.merge(Settings.preset("alto"), true); Settings.apply()
	State.reset(); Flow.next = {}; seed(7)
	g = load("res://world/game.tscn").instantiate(); add_child(g); g.process_mode = PROCESS_MODE_PAUSABLE; bot = Bot.new(g)
	if shots: g.hud.pad.force_show = true; g.hud._place()
	Bus.order_delivered.connect(func(o: Order, r: Dictionary) -> void: results.append(r); print("  entrega %d: %s %dm, %d estrellas, %s, sobraron %.0fs, golpes %d, rojos %d" % [results.size(), o.type.name, o.distance, r.stars, Economy.fmt(r.total), o.time_left, o.hits, o.reds]))

func shot(nm: String) -> void:
	if not shots: return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("res://shots/%s.jpg" % nm, 0.85)

func _physics_process(dt: float) -> void:
	if get_tree().paused: return
	t += dt
	if State.tutorial == 0: Controls.bot.throttle = 0.6; return
	if g.orders.active.is_empty():
		var o: Order = null
		for x in g.orders.offers: if g.orders.why_not(x) == "" and (o == null or x.reward > o.reward): o = x
		if o: g.orders.accept(o)
	bot.step(dt)
	if shots:
		shot_t -= dt
		if shot_t < 0 and n < 14: n += 1; shot_t = 7.0; shot("juego%02d" % n)
	if results.size() >= goal or t > goal * 150: _finish()

func _finish() -> void:
	set_physics_process(false); Controls.bot = {"throttle": 0.0, "brake": 0.0, "steer": 0.0}
	check(results.size() >= goal, "completó %d de %d entregas en %.0f s de juego" % [results.size(), goal, t])
	check(State.money > 2500, "ganó dinero: " + Economy.fmt(State.money)); check(State.tutorial >= 4, "avanzó el tutorial"); check(State.mission >= 1, "avanzó la historia hasta %d" % State.mission)
	var top: float = State.vehicle_stats().top_speed; check(Economy.buy_upgrade("guaraguao", "motor"), "compró una mejora de motor"); check(State.vehicle_stats().top_speed > top, "la mejora sube la velocidad máxima")
	var m := State.money; check(Save.write(), "guardó"); State.reset(); check(Save.read(1) and State.money == m, "cargó la misma partida")
	print("  tráfico: ", g.traffic.stats, " activos ", g.traffic.active(), " | recuperaciones del piloto: ", bot.recoveries, " | caídas: ", State.metric("crashes"), " | golpes: ", State.metric("hits"))
	if shots: await shot("fin")
	print("RESULTADO fallos=%d" % fails); Save.erase(1); Diag.close_session(); get_tree().quit(1 if fails else 0)
