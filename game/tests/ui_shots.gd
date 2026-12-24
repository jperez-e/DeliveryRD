extends Node
## Recorre todas las pantallas y guarda capturas. Uso: ./g.sh res://tests/ui_shots.tscn
func shot(nm: String, wait := 6) -> void:
	for i in wait: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("res://shots/ui_%s.jpg" % nm, 0.88)
func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS; Content.set_meta("avisado", 1); Save.dir = "user://prueba"; DirAccess.make_dir_recursive_absolute(Save.dir)
	for s in 4: Save.erase(s)
	State.reset(); State.active = true; State.level = 7; State.skill_points = 2; State.money = 64250; State.reputation = 52; State.sectors = ["barrio", "centro", "malecon"]; State.mission = 6; State.tutorial = 6; State.xp = 300; State.skills = {"negociacion": 2, "conduccion": 1}; State.stats = {"deliveries": 38.0, "perfect": 21.0, "money_earned": 98000.0, "best_streak": 7.0, "type_comida": 9.0, "multi_routes": 1.0}
	State.add_vehicle("mula"); State.garage.mula.up = {"motor": 1, "carga": 1}; State.garage.guaraguao.up = {"motor": 2, "frenos": 1}; State.achievements = ["primera", "veinticinco", "perfectas10"]; Economy.buy_cosmetic("casco_mango"); Economy.equip("casco_mango")
	Business.found("Rayo del Cibao"); State.company.reputation = 34.0; Business.expand(); Business.hire("wander"); Business.hire("luisa"); Business.buy_bike("mula"); Business.sign("k_colmado"); Business.sign("k_farmacia"); State.minute = 600 + 1440 * 5
	Progression.start_mission(); Save.write(1)
	var m: Node = load("res://ui/main_menu.tscn").instantiate(); add_child(m); await shot("menu", 20); m.quick(); await shot("rapidas"); m.slots(true); await shot("ranuras"); m.credits(); await shot("creditos"); m.queue_free()
	var gar: Node = load("res://ui/garage.gd").new(); add_child(gar); await shot("garaje_motos", 12); gar.tab = "mejoras"; gar.refresh(); await shot("garaje_mejoras"); gar.tab = "estilo"; gar.slot = "casco"; gar.refresh("casco_oro"); await shot("garaje_estilo"); gar.queue_free()
	var st: Node = load("res://ui/settings_panel.gd").new(); add_child(st); st.tab = "Gráficos"; st.refresh(); await shot("ajustes"); st.tab = "Diagnóstico"; st.refresh(); await shot("diagnostico"); st.queue_free()
	Flow.next = {}; var g: Game = load("res://world/game.tscn").instantiate(); add_child(g); g.hud.pad.force_show = true; g.hud._place(); g.orders.refill(true); g.orders.add_urgent(); g.orders.accept(g.orders.offers[1]); Settings.v.show_fps = true
	await get_tree().create_timer(9.0).timeout; g.orders.current().state = Order.St.EN_TRANSITO; await shot("hud"); Settings.v.controls = "joystick"; g.hud.pad.queue_redraw(); await shot("hud_joystick"); Settings.v.controls = "botones"
	for t in ["pedidos", "mapa", "mensajes", "historial", "contratos", "empresa", "perfil"]: g.hud.open_phone(t); await shot("tel_" + t); g.hud.phone.closed.emit(); await get_tree().process_frame
	g.hud.pause(); await shot("pausa"); Save.erase(1); Diag.close_session(); print("LISTO"); get_tree().quit()
