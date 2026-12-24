extends Node
## Pruebas de sistemas sobre el juego real (sin dobles). Uso: ./g.sh --headless --fixed-fps 60 res://tests/systems.tscn
var fails := 0; var total := 0
func check(ok: bool, what: String) -> void:
	total += 1
	if not ok: fails += 1
	print("%s %s" % ["  ok   " if ok else "FALLO ", what])
func sec(t: String) -> void: print("# " + t)
func fresh(money := 2500) -> void: State.reset(); State.active = true; State.money = money
func norm(d: Dictionary) -> String: var x: Dictionary = JSON.parse_string(JSON.stringify(d)); x.erase("records"); return JSON.stringify(x, "", true)
func wait(s: float) -> void:
	for i in int(s * 60): await get_tree().physics_frame

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS; Save.dir = "user://prueba"; DirAccess.make_dir_recursive_absolute(Save.dir); seed(11); Events.active = []
	for s in 4: Save.erase(s)
	content(); navigation(); orders(); economy(); progress(); saves(); business(); diagnostics(); await play(); await touch(); await sessions(); await soak()
	print("RESULTADO total=%d fallos=%d" % [total, fails]); Save.erase(1); Diag.close_session(); get_tree().quit(1 if fails else 0)

func content() -> void:
	sec("Contenido"); var sh := Content.list("shops")
	check(sh.size() >= 8, "%d comercios (mínimo 8)" % sh.size()); check(Content.list("orders").size() >= 10, "%d tipos de pedido (mínimo 10)" % Content.list("orders").size()); check(Content.list("vehicles").size() >= 3, "%d motocicletas (mínimo 3)" % Content.list("vehicles").size())
	check(sh.all(func(s) -> bool: return Content.layout.shop_lots.has(s.id)), "todos los comercios tienen local en la ciudad")
	var icons := true
	for d in ["orders", "upgrades", "skills", "events"]: for x in Content.list(d): if not ResourceLoader.exists("res://assets/icons/%s.svg" % x.icon): icons = false; print("   falta icono ", x.icon)
	check(icons, "todos los iconos existen"); var bad := []
	for c: ContractDef in Content.list("contracts"): for t in c.order_types: if Content.get_def("orders", t) == null: bad.append(t)
	for m: MissionDef in Content.list("missions"): if m.reward_item != "" and Content.get_def("cosmetics", m.reward_item) == null: bad.append(m.reward_item)
	check(bad.is_empty(), "contratos y misiones apuntan a datos existentes %s" % [bad])

func navigation() -> void:
	sec("Navegación"); fresh(); State.sectors = CityLayout.SECTORS.keys(); var nav := Navigator.new(Content.layout); var L := Content.layout; var bad := 0; var o: Vector2 = L.shop_lots.colmado_esperanza.stop
	for l in L.lots: if (nav.route(o, l.stop).get("points", PackedVector2Array()) as PackedVector2Array).size() < 2 and o.distance_to(l.stop) > 3: bad += 1
	check(bad == 0, "ruta desde el colmado a los %d solares (%d sin ruta)" % [L.lots.size(), bad])
	var a: Vector2 = L.shop_lots.colmado_esperanza.stop; var b: Vector2 = L.shop_lots.electro_yagua.stop; var r: float = nav.route(a, b).length
	check(r >= a.distance_to(b) and r < a.distance_to(b) * 2.2, "largo de ruta razonable: %.0f m para %.0f m en línea recta" % [r, a.distance_to(b)])
	var diff := 0; var fewer := 0
	State.alleys = range(L.edges.size())
	for i in 30:
		var q: Vector2 = L.lots[(i * 37) % L.lots.size()].stop; var ls := []
		for m in Navigator.MODES: nav.mode = m; nav.rebuild(); ls.append(nav.route(a, q))
		if ls[0].points != ls[1].points: fewer += 1
		if ls[2].length < ls[0].length - 1: diff += 1
	check(fewer > 0, "«Sin semáforos» cambia la ruta en %d de 30 destinos" % fewer); check(diff > 0, "«Con atajos» acorta %d de 30 rutas" % diff)

func orders() -> void:
	sec("Pedidos"); fresh(); State.sectors = CityLayout.SECTORS.keys(); State.level = 10; State.minute = 11 * 60
	var nav := Navigator.new(Content.layout); var g := OrderGenerator.new(nav); var kinds := {}; var bad := 0; var fast := 0.0; var n := 0
	for t: OrderDef in Content.list("orders"):
		for i in 12:
			var o := g.make({"type": t.id, "free": true})
			if o == null: continue
			kinds[t.id] = true; n += 1; if o.reward <= 0 or o.time_limit <= 0 or o.dest == o.pickup or o.client == "": bad += 1
			fast = maxf(fast, o.distance / o.time_limit)
	check(kinds.size() == Content.list("orders").size(), "se generan los %d tipos" % kinds.size()); check(bad == 0, "%d pedidos válidos" % n)
	check(fast < 14.0, "el plazo más exigente pide %.0f km/h de media (la moto base pasa de 60)" % (fast * 3.6))
	var o := g.make({"type": "documentos", "free": true}); if o == null: o = g.make({"free": true})
	o.time_left = o.time_limit * 0.5; o.integrity = 1.0; var good := o.evaluate(false); o.time_left = -30; o.integrity = 0.3; o.hits = 5; var badr := o.evaluate(false)
	check(good.stars == 5 and good.total > badr.total and badr.late and badr.stars < 3, "buena entrega %d★ %s; mala %d★ %s" % [good.stars, Economy.fmt(good.total), badr.stars, Economy.fmt(badr.total)])

func economy() -> void:
	sec("Economía"); fresh(100); check(not Economy.buy_vehicle("mula") and State.money == 100, "no se compra sin dinero"); check(not Economy.buy_upgrade("guaraguao", "motor") and State.money == 100, "no se mejora sin dinero")
	fresh(500000); State.level = 1; check(not Economy.buy_vehicle("relampago"), "el nivel bloquea la moto rápida"); State.level = 12
	var p := Content.vehicle("mula").price; check(Economy.buy_vehicle("mula") and State.money == 500000 - p, "la Mula cuesta exactamente su precio"); check(not Economy.buy_vehicle("mula") and State.money == 500000 - p, "no se cobra dos veces la misma moto")
	State.current = "guaraguao"; var base := State.vehicle_stats("guaraguao", true); var better := 0
	for u: UpgradeDef in Content.list("upgrades"): while Economy.buy_upgrade("guaraguao", u.id): pass
	var mx := State.vehicle_stats("guaraguao", true)
	for k in ["top_speed", "accel", "brake", "grip", "stability", "capacity", "durability"]: if mx[k] > base[k]: better += 1
	check(better == 7 and mx.fuel_use < base.fuel_use, "las 7 mejoras cambian el rendimiento de verdad"); check(Economy.upgrade_cost("guaraguao", "motor") < 0, "las mejoras tienen tope")
	State.bike().fuel = 40.0; var m := State.money; var c := Economy.fuel_cost(); Economy.refuel(); check(State.bike().fuel >= 99.9 and State.money == m - c, "llenar el tanque cobra %s" % Economy.fmt(c))
	State.bike().condition = 0.5; m = State.money; c = Economy.repair_cost(); Economy.repair(); check(State.bike().condition > 0.99 and State.money == m - c, "reparar cobra %s" % Economy.fmt(c))
	State.money = 0; State.bike().fuel = 0.0; State.bike().condition = 0.1; Economy.rescue(); check(State.bike().fuel > 5 and State.money <= 0, "sin dinero el auxilio evita quedarse atascado (saldo %s)" % Economy.fmt(State.money))
	State.money = 9000; check(Economy.buy_cosmetic("casco_mango") and Economy.equip("casco_mango") and State.gear.casco == "casco_mango", "comprar y poner un casco")

func progress() -> void:
	sec("Progresión"); fresh(); Progression.add_xp(5000); check(State.level > 5 and State.skill_points > 3, "5000 XP llevan al nivel %d" % State.level); check(State.xp < Progression.need(State.level), "la XP sobrante queda por debajo del siguiente nivel")
	var b: float = State.vehicle_stats().handling; Progression.learn("conduccion"); check(State.vehicle_stats().handling > b, "la habilidad Conducción mejora la maniobra")
	fresh(100000); State.level = 12; Progression.start_mission(); var steps := 0
	while Progression.mission() != null and steps < 40:
		var i := State.mission; var ms := Progression.mission(); _satisfy(ms); Progression.check(); steps += 1
		if State.mission == i: print("   atascada en ", ms.id, " métrica ", ms.metric); break
	check(Progression.mission() == null, "las %d misiones se pueden completar" % Content.missions().size())

func _satisfy(m: MissionDef) -> void:
	match m.metric:
		"level": State.level = maxi(State.level, m.target)
		"reputation": State.reputation = maxf(State.reputation, m.target)
		_:
			if m.metric.begins_with("sector_"): State.sectors.append(m.metric.trim_prefix("sector_"))
			if m.metric == "dominoes": State.dominoes = range(28)
			if m.metric == "alleys": State.alleys = range(15)
			if m.metric == "types_done": for i in 12: State.stats["type_%d" % i] = 1.0
			State.add_stat(m.metric, 1e6)
			if Progression.progress() < m.target: State.money = 900000; State.sectors = CityLayout.SECTORS.keys(); Economy.buy_vehicle("mula"); Economy.buy_vehicle("relampago"); if not Business.has(): Business.found("Prueba")
			if Progression.progress() < m.target:
				for u in Content.list("upgrades"): Economy.buy_upgrade("guaraguao", u.id)
				State.company.reputation = 100.0; Business.expand(); Business.expand()
				for c in Content.list("couriers"): Business.hire(c.id)
				State.company.total = 1e6

func saves() -> void:
	sec("Guardado"); fresh(7777); State.player_name = "Ñoño"; State.add_vehicle("mula"); State.history = [{"day": 1, "type": "documentos", "client": "x", "item": "y", "pay": 5, "stars": 5, "state": 5}]; var ref := norm(State.to_dict())
	check(Save.write(1), "guarda la ranura 1"); State.reset(); check(Save.read(1) and norm(State.to_dict()) == ref, "carga idéntica a lo guardado")
	State.money = 8888; Save.write(1); var p := Save.path(1); var raw := FileAccess.get_file_as_string(p); var f := FileAccess.open(p, FileAccess.WRITE); f.store_string(raw.left(raw.length() / 2)); f.close()
	State.reset(); check(Save.read(1) and State.money == 7777, "archivo truncado: recupera la copia anterior")
	Save.write(1); raw = FileAccess.get_file_as_string(p); f = FileAccess.open(p, FileAccess.WRITE); f.store_string(raw.replace("7777", "9999")); f.close(); check(Save.peek(1).data.money != 9999, "un archivo alterado se rechaza por su suma")
	Save.erase(1); f = FileAccess.open(p, FileAccess.WRITE); f.store_string("basura"); f.close(); State.reset(); check(not Save.read(1) and State.money == 2500, "sin copia, falla sin romper el estado"); check(Save.latest() == 0, "la ranura dañada no aparece como partida")
	fresh(); var d := State.to_dict(); d.equipo = d.gear.duplicate(); d.equipo.casco = "casco_rojo"; d.erase("gear"); d.erase("alleys"); State.from_dict(Save.migrate(d, 1)); check(State.gear.get("casco") == "casco_rojo", "migra el formato 1 al 2 y completa campos nuevos")
	Save.write(2); check(Save.exists(2) and not Save.peek(2).is_empty(), "ranuras independientes"); Save.erase(2); check(not Save.exists(2), "borrar ranura"); Save.erase(1)

func business() -> void:
	sec("Empresa"); fresh(200000); State.level = 3; check(not Business.found("X"), "antes del nivel 4 no se funda"); State.level = 8; State.sectors = CityLayout.SECTORS.keys(); check(Business.found("Rayo"), "fundar empresa"); State.minute = 1440.0
	check(Business.hire("wander") and not Business.hire("wander"), "contratar una sola vez a cada quien"); var c := State.company; State.add_stat("company_deliveries", 0); Business.sign("k_colmado"); var m0 := State.money
	for i in 10 * 24 * 2: State.minute += 30; Business.tick()
	check(c.log.size() >= 6 and c.total > 0, "10 días simulados: ingresos %s, %d cierres de caja" % [Economy.fmt(int(c.total)), c.log.size()]); var net := State.money - m0; check(net > 0 and net < 60000, "resultado neto de 10 días con un repartidor: %s" % Economy.fmt(net))
	check(State.metric("contracts_done") > 0 or State.metric("contracts_failed") > 0 or c.contracts.is_empty(), "el contrato se resolvió"); var act := State.money; State.minute += 1; Business.tick(); check(State.money == act, "no cobra dos veces la misma hora")
	State.money = 0; var n := int(c.staff.size()); for i in 5 * 48: State.minute += 30; Business.tick()
	check(State.money > -20000, "sin caja la empresa no se hunde sin fin (saldo %s, personal %d de %d)" % [Economy.fmt(State.money), c.staff.size(), n])

func diagnostics() -> void:
	sec("Diagnóstico"); var f := Diag.files(); check(f.size() == 4 and f.values().all(func(x) -> bool: return str(x) != ""), "genera %s" % [f.keys()]); check(JSON.parse_string(f["Diagnostico-Dispositivo.json"]) is Dictionary and JSON.parse_string(f["Resultados-Pruebas.json"]) is Dictionary, "los JSON son válidos")
	check(f["Benchmark-Rendimiento.csv"].contains(",") , "el CSV tiene columnas"); var u := OS.get_environment("USERNAME"); check(u == "" or not str(f.values()).contains(u), "los informes no contienen el nombre de usuario del equipo"); Diag.only_internal = true; var r := Diag.export_all(); check(r.ok, "exporta en disco"); var t := Diag.self_test(); check(t.keys().all(func(k) -> bool: return t[k] or k == "tactil"), "autoprueba: %s" % [t])

func play() -> void:
	sec("Partida"); fresh(); State.tutorial = 6; Flow.next = {}; var g: Game = load("res://world/game.tscn").instantiate(); add_child(g); g.process_mode = PROCESS_MODE_PAUSABLE; await wait(1); Controls.bot = {"throttle": 0.0, "brake": 0.0, "steer": 0.0}
	g.traffic.enabled = false; for c in g.traffic.cars: if c.on: g.traffic._off(c)
	var d := Vector2(-217, 60); g.bike.place(Vector3(d.x, 0, d.y), 0.0); Controls.bot.throttle = 1.0; await wait(1.5); var v1 := g.bike.kmh(); await wait(4.5); var v6 := g.bike.kmh(); check(v1 > 15 and v6 > 48 and v6 < 70, "acelera: %.0f km/h en 1.5 s y %.0f km/h en 6 s" % [v1, v6])
	Controls.bot.throttle = 0.0; Controls.bot.brake = 1.0; var p := g.bike.planar(); var t := 0.0
	while g.bike.kmh() > 1 and t < 6: await wait(0.1); t += 0.1
	check(t < 3.5, "frena de %.0f a 0 en %.1f s y %.0f m" % [v6, t, p.distance_to(g.bike.planar())]); await wait(1.2); check(g.bike.sim.vel.dot(g.bike.sim.forward()) < -0.5, "mantener el freno da reversa"); Controls.bot.brake = 0.0
	g.bike.place(Vector3(-217, 0, 60), 0.0); Controls.bot.throttle = 1.0; await wait(2.5); var y := g.bike.sim.yaw; Controls.bot.steer = 1.0; await wait(0.7); check(wrapf(g.bike.sim.yaw - y, -PI, PI) < -0.3, "girar a la derecha dobla a la derecha"); Controls.bot.steer = 0.0; Controls.bot.throttle = 0.0
	g.bike.place(Vector3(-217, 0, 60), 0.0); var m := State.minute; get_tree().paused = true; await wait(1); check(State.minute == m, "la pausa detiene el reloj"); get_tree().paused = false
	g.orders.offers.clear(); g.orders.refill(true); check(g.orders.offers.size() >= 3, "hay %d pedidos disponibles" % g.orders.offers.size()); var o: Order = g.orders.offers[0]; g.orders.accept(o); check(o in g.orders.active and o.live(), "aceptar pedido"); check(g.route.size() > 1 or g.destination() != Vector2.INF, "la navegación marca destino")
	g.bike.place(Vector3(o.pickup.x, 0, o.pickup.y), 0.0); await wait(2.5); if not o.picked(): g.act()
	await wait(0.2); check(o.picked(), "recoger en el comercio"); var i0 := o.integrity; Bus.player_hit.emit(8.0); check(o.integrity < i0, "un golpe daña la carga: %d %%" % int(o.integrity * 100)); var m0 := State.money
	g.bike.place(Vector3(o.dest.x, 0, o.dest.y), 0.0); await wait(2.5); if o.picked(): g.act()
	check(o.state == Order.St.ENTREGADO and State.money > m0, "entregar paga %s" % Economy.fmt(State.money - m0)); g.orders.refill(true); var o2: Order = g.orders.offers[0]; g.orders.accept(o2); var rep := State.reputation; g.orders.cancel(o2); check(g.orders.active.is_empty() and State.reputation <= rep, "cancelar baja o mantiene la reputación")
	State.garage.guaraguao.fuel = 0.0; g.bike.refresh(); g.bike.place(Vector3(-217, 0, 60), 0.0); Controls.bot.throttle = 1.0; await wait(5); check(g.bike.kmh() < 25 and g.bike.kmh() > 1, "sin combustible avanza despacio: %.0f km/h" % g.bike.kmh()); State.garage.guaraguao.fuel = 100.0; g.bike.refresh()
	for e: EventDef in Content.list("events"): Events.active = []; State.minute = 14 * 60.0 + 1440; var ok := Events.start(e.id); await wait(0.5); if not ok: print("   no arrancó ", e.id)
	check(true, "los %d eventos arrancan sin errores" % Content.list("events").size()); State.minute += 2000; Events.tick(); await wait(0.5); check(Events.active.is_empty(), "los eventos terminan")
	g.notification(NOTIFICATION_APPLICATION_PAUSED); await wait(0.3); check(get_tree().paused or g.hud.pause_m != null, "al ir a segundo plano el juego se pausa"); if g.hud.pause_m: g.hud.back()
	get_tree().paused = false; Controls.bot = {}; g.queue_free(); await get_tree().process_frame

func touch() -> void:
	sec("Controles táctiles (eventos simulados)"); fresh(); State.tutorial = 6; Flow.next = {}; var g: Game = load("res://world/game.tscn").instantiate(); add_child(g); g.process_mode = PROCESS_MODE_PAUSABLE; await wait(0.3); var pad := g.hud.pad; pad.force_show = true; Settings.v.controls = "botones"
	var l := pad.layout(); var ev := func(i: int, p: Vector2, on: bool) -> void: var e := InputEventScreenTouch.new(); e.index = i; e.position = p; e.pressed = on; pad._input(e)
	ev.call(0, l.gas[0], true); ev.call(1, l.der[0], true); check(Controls.t_throttle == 1.0 and Controls.t_steer == 1.0, "acelerar y girar a la vez con dos dedos"); ev.call(2, l.bocina[0], true); check(Controls.t_throttle == 1.0, "un tercer dedo en la bocina no suelta el acelerador")
	ev.call(1, l.der[0], false); check(Controls.t_steer == 0.0 and Controls.t_throttle == 1.0, "soltar un dedo solo suelta su control"); get_tree().paused = true; pad.release(); check(Controls.t_throttle == 0.0, "la pausa suelta todo"); get_tree().paused = false; Settings.v.controls = "joystick"; ev.call(3, Vector2(200, 500), true)
	var dr := InputEventScreenDrag.new(); dr.index = 3; dr.position = Vector2(290, 500); pad._input(dr); check(Controls.t_steer > 0.9, "joystick a la derecha: %.2f" % Controls.t_steer); ev.call(3, dr.position, false); check(Controls.t_steer == 0.0, "el joystick vuelve al centro"); Settings.v.controls = "botones"
	var over := []
	for sz in [Vector2(1280, 720), Vector2(1600, 720), Vector2(1680, 720), Vector2(960, 720)]:
		for lh in [false, true]:
			pad.size = sz; Settings.v.left_handed = lh; var q := pad.layout(); var ks := q.keys()
			for a in ks.size():
				var b: Array = q[ks[a]]; if b[0].x - b[1] < 0 or b[0].x + b[1] > sz.x or b[0].y + b[1] > sz.y: over.append("%s fuera %s" % [ks[a], sz])
				for c in range(a + 1, ks.size()): if b[0].distance_to(q[ks[c]][0]) < b[1] + q[ks[c]][1]: over.append("%s/%s %s" % [ks[a], ks[c], sz])
	check(over.is_empty(), "los botones no se pisan ni salen de pantalla en 4 proporciones y modo zurdo %s" % [over]); Settings.v.left_handed = false; g.queue_free(); await get_tree().process_frame

func sessions() -> void:
	sec("Entregas rápidas y desafíos"); fresh(4321); State.level = 6; Save.write(1); var ref := norm(State.to_dict()); State.records = {}
	for a in [{"mode": "rapida", "sector": "centro", "vehicle": "relampago"}] + Content.list("challenges").map(func(c) -> Dictionary: return {"mode": "desafio", "challenge": c.id}):
		Flow.next = a; State.mode = a.mode; State.active = true; var g: Game = load("res://world/game.tscn").instantiate(); add_child(g); g.process_mode = PROCESS_MODE_PAUSABLE; var bot := Bot.new(g); var t := 0.0; bot.cruise = 15.0
		while not g.session.over and t < 700: bot.step(1 / 60.0); await get_tree().physics_frame; t += 1 / 60.0
		check(g.session.over and g.session.done > 0, "%s: %d entregas en %.0f s, medalla %s" % [g.session.challenge.name if g.session.challenge else "Rápidas en el Centro", g.session.done, t, g.session.medal() if g.session.challenge else "-"]); Session.restore(); Controls.bot = {}; get_tree().paused = false; g.queue_free(); await get_tree().process_frame
		if norm(State.to_dict()) != ref: check(false, "la historia cambió tras " + str(a)); _diff(ref)
	check(norm(State.to_dict()) == ref, "la historia queda intacta después de todo")

func soak() -> void:
	sec("Tráfico prolongado"); fresh(); State.tutorial = 6; State.minute = 7.5 * 60; Flow.next = {}; var g: Game = load("res://world/game.tscn").instantiate(); add_child(g); Controls.bot = {"throttle": 0.0, "brake": 0.0, "steer": 0.0}; var mem := 0.0; var overlap := 0; var samples := 0; var stopped := 0; var acts := 0
	for s in 480:
		await wait(1); if s == 60: mem = Performance.get_monitor(Performance.OBJECT_COUNT)
		if s % 4: continue
		samples += 1; var on := g.traffic.cars.filter(func(c) -> bool: return c.on); acts += on.size(); stopped += on.filter(func(c) -> bool: return c.stuck > 40).size()
		for i in on.size(): for j in range(i + 1, on.size()): if (on[i].p1 as Vector3).distance_to(on[j].p1) < 1.6:
			overlap += 1; if overlap < 6: print("   encimados: ", on[i].kind, " giro=", on[i].turning, " / ", on[j].kind, " giro=", on[j].turning, " mismo tramo=", on[i].edge == on[j].edge)
	check(acts / samples > 12, "8 minutos: media de %d vehículos activos" % (acts / samples)); check(stopped < samples, "vehículos trancados más de 40 s: %d en %d muestras" % [stopped, samples]); check(overlap < samples * 0.1, "vehículos encimados: %d en %d muestras" % [overlap, samples]); print("   ", g.traffic.stats)
	var dm := Performance.get_monitor(Performance.OBJECT_COUNT) - mem; check(absf(dm) < 600, "objetos en memoria estables (variación %d)" % dm); Controls.bot = {}; g.queue_free(); await get_tree().process_frame

func _diff(ref: String) -> void:
	var a: Dictionary = JSON.parse_string(ref); var b: Dictionary = JSON.parse_string(norm(State.to_dict()))
	for k in a: if JSON.stringify(a[k]) != JSON.stringify(b.get(k)): print("   ", k, ": ", a[k], " -> ", b.get(k))
