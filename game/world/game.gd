class_name Game
extends Node3D
## Orquesta una sesión: crea los sistemas, mueve el reloj y conecta las señales.
static var me: Game
var world := World.new()
var day := DayCycle.new()
var signals := TrafficSignals.new()
var traffic := Traffic.new()
var peds := Pedestrians.new()
var bike := PlayerBike.new()
var cam := CameraRig.new()
var orders := OrderManager.new()
var markers := Markers.new()
var hud: Hud
var nav: Navigator
var session: Session
var tutorial: Tutorial
var route := PackedVector2Array()
var route_len := 0.0
var _route_t := 0.0
var _slow := 0.0
var _seen_node := -1
var _red_stop := -1
var _garage: CanvasLayer
var _breakdown := 0.0

func _ready() -> void:
	me = self; name = "Juego"
	var t0 := Time.get_ticks_msec()
	Diag.stage("partida: modo " + State.mode)
	Controls.setup(); Controls.release()
	var args: Dictionary = Flow.next
	if State.mode != "historia": session = Session.new(); session.prepare(args)
	nav = Navigator.new(Content.layout)
	add_child(world); Diag.stage("ciudad montada")
	add_child(day); add_child(signals); add_child(bike)
	add_child(cam); cam.setup(bike)
	traffic.signals = signals; traffic.player = bike; traffic.cam = cam; traffic.nav = nav; add_child(traffic)
	peds.player = bike; peds.cam = cam; add_child(peds)
	add_child(markers); orders.setup(nav, bike); add_child(orders)
	bike.place(State.player_pos, State.player_yaw); cam.snap(); traffic.prefill()
	Events.clear()
	_sectors(); world.spawn_dominoes(State.dominoes if State.mode == "historia" else range(28))
	hud = Hud.new(); hud.game = self; add_child(hud)
	Bus.orders_changed.connect(_orders_changed); Bus.sector_unlocked.connect(func(_id) -> void: _sectors()); Bus.event_started.connect(_event_on); Bus.event_ended.connect(_event_off)
	Bus.player_crashed.connect(func() -> void: hud.flash(Color(1, 0.3, 0.2, 0.35)))
	State.active = true
	if session: session.game = self; add_child(session); session.begin()
	else:
		orders.refill(true)
		if State.tutorial < Tutorial.DONE: tutorial = Tutorial.new(); tutorial.game = self; add_child(tutorial)
		elif State.mission == 0 and State.inbox.is_empty(): Progression.start_mission()
	Audio.play("arranque")
	Diag.load_ms = Time.get_ticks_msec() - t0; Diag.stage("jugable en %d ms" % Diag.load_ms)

func _exit_tree() -> void:
	Audio.silence(); if me == self: me = null

func _sectors() -> void:
	var s: Array = State.sectors if State.mode == "historia" else CityLayout.SECTORS.keys()
	world.set_locks(s); traffic.set_locks(s); nav.rebuild()

func _event_on(e: EventDef, text: String) -> void:
	hud.banner(e.name, text, e.icon)
	if e.effect.has("close_edge"):
		var id: int = Events.data("close_edge").edge
		nav.closed[id] = true; nav.rebuild(); world.close_edge(Content.layout.edges[id]); traffic.set_locks(State.sectors); _route_t = 0
	if e.effect.has("urgent"): orders.add_urgent()
	if e.effect.has("party"): world.set_party(true)

func _event_off(e: EventDef) -> void:
	if e.effect.has("close_edge"): nav.closed.clear(); nav.rebuild(); world.open_edge()
	if e.effect.has("party"): world.set_party(false)

func _orders_changed() -> void:
	markers.sync(orders.active, orders.current()); _route_t = 0.0

func set_nav_mode(m: String) -> void: nav.mode = m; nav.rebuild(); _route_t = 0.0

var waypoint := Vector2.INF
func destination() -> Vector2:
	var o := orders.current()
	return o.target() if o else waypoint

func _reroute() -> void:
	var d := destination()
	if d == Vector2.INF: route = PackedVector2Array(); route_len = 0.0; markers.set_route(route, false); return
	var r := nav.route(bike.planar(), d)
	route = r.get("points", PackedVector2Array()); route_len = r.get("length", bike.planar().distance_to(d))
	markers.set_route(route, orders.current() != null and orders.current().picked())

func _physics_process(dt: float) -> void:
	State.playtime += dt
	State.minute += dt * State.MIN_PER_SEC
	State.player_pos = bike.global_position; State.player_yaw = bike.sim.yaw
	bike.wet = day.wet
	_route_t -= dt
	if _route_t <= 0.0: _route_t = 0.7; _reroute()
	if waypoint != Vector2.INF and orders.active.is_empty() and bike.planar().distance_to(waypoint) < 9: waypoint = Vector2.INF; _route_t = 0
	_slow -= dt
	if _slow <= 0.0: _slow = 0.25; _slow_tick()

func _slow_tick() -> void:
	Business.tick()
	if State.mode == "historia": Events.tick()
	_watch_lights(); _discover()
	Audio.loop("trafico", 0.15 + 0.35 * clampf(1.0 - traffic.nearest(bike.planar()) / 45.0, 0, 1))
	Audio.loop("aves", 0.4 if not State.is_night() and day.raining < 0.2 else 0.0); Audio.loop("grillos", 0.35 if State.is_night() and day.raining < 0.2 else 0.0)
	# Avería: solo con la moto muy descuidada y nunca dos seguidas
	_breakdown -= 0.25
	if State.mode == "historia" and State.bike().condition < 0.22 and _breakdown <= 0 and bike.kmh() > 20 and randf() < 0.006:
		_breakdown = 90.0; bike.frozen = true; hud.breakdown()

func _watch_lights() -> void:
	var p := bike.planar(); var f := bike.sim.forward(); var near: CityLayout.RNode = null; var nd := 24.0
	for n in signals.nodes:
		var d := n.p.distance_to(p)
		if d < nd: nd = d; near = n
	if near == null: _seen_node = -1; _red_stop = -1; return
	var axis := 0 if absf(f.x) > absf(f.y) else 1
	var red := signals.state(near, axis) == TrafficSignals.ROJO
	if nd > 9.5:
		if _seen_node == near.id: _seen_node = -1
		if red and bike.kmh() < 3 and (near.p - p).dot(f) > 5 and _red_stop != near.id: _red_stop = near.id; State.add_stat("red_stops"); Progression.check()
	elif _seen_node != near.id:
		_seen_node = near.id
		if red and bike.kmh() > 12 and (near.p - p).dot(f) > 0:
			State.add_stat("red_runs"); orders.red_light(); Bus.say("Te comiste la luz roja", "semaforo", Pal.CORAL)

func _discover() -> void:
	if State.mode != "historia": return
	var p := bike.planar()
	for e: CityLayout.Edge in Content.layout.edges_near(p):
		if e.kind == "callejon" and not e.id in State.alleys and bike.surf == e.surf and bike.surf != 0:
			var t := (p - e.p).dot(e.dir)
			if t > e.length * 0.3 and t < e.length * 0.7 and absf((p - e.p).cross(e.dir)) < e.half + 0.5:
				State.alleys.append(e.id); nav.rebuild(); Progression.add_xp(15); Bus.say("Atajo descubierto: %s (%d de %d)" % [e.name, State.alleys.size(), CityLayout.ALLEYS.size() + 1], "mapa", Pal.TURQUESA); Audio.play("confirmar", 1.2); Progression.check()
	if bike.sim.air_time > 0.3 and bike.sim.y > 0.2:
		for i in CityLayout.RAMPS.size():
			if not i in State.ramps and p.distance_to(Vector2(CityLayout.RAMPS[i][0], CityLayout.RAMPS[i][1])) < 22: State.ramps.append(i); Bus.say("¡Rampa saltada! %d de %d" % [State.ramps.size(), CityLayout.RAMPS.size()], "estrella", Pal.SOL); Progression.check()

func _process(dt: float) -> void:
	day.update(dt, bike.global_position, cam.global_position, bike.velocity); world.spin(State.playtime)
	for i in world.domino_nodes.keys():
		var n: Node3D = world.domino_nodes[i]
		if n.position.distance_to(bike.model.global_position + Vector3(0, 0.8, 0)) < 1.9:
			n.queue_free(); world.domino_nodes.erase(i); State.dominoes.append(i); Economy.earn(150); Audio.play("nivel"); Bus.say("Ficha de dominó %d de 28 · RD$150" % State.dominoes.size(), "domino", Pal.SOL); Progression.check()

## Comercio con servicio (bomba, taller o local) junto al jugador.
func service() -> ShopDef:
	if State.mode != "historia": return null
	for id in Content.layout.shop_lots:
		var s := Content.shop(id)
		if s.kind in ["bomba", "taller", "empresa"] and Content.layout.shop_lots[id].stop.distance_to(bike.planar()) < 10.0: return s
	return null

func honk() -> void:
	Audio.play("bocina"); for p in peds.peds: if p.on and p.root.position.distance_to(bike.global_position) < 14: p.dodge = 1.0

func act() -> void:
	var o := orders.here()
	if o: orders.action(); return
	var s := service()
	if s == null or bike.kmh() > 9: return
	match s.kind:
		"bomba":
			var c := Economy.refuel(); bike.refresh()
			if c > 0: Audio.play("confirmar"); Bus.say("Tanque servido: %s" % Economy.fmt(c), "gota", Pal.TURQUESA)
			else: Bus.say("El tanque está lleno" if State.bike().fuel > 99 else "No te alcanza", "gota", Pal.CREMA)
		"taller": open_garage()
		"empresa": hud.open_phone("empresa")

func open_garage() -> void:
	if _garage: return
	get_tree().paused = true; Controls.release()
	_garage = load("res://ui/garage.gd").new(); _garage.in_game = true
	_garage.closed.connect(func() -> void: _garage.queue_free(); _garage = null; get_tree().paused = false; bike.refresh(); cam.make_current())
	hud.add_child(_garage)

func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("accion"): act()
	elif e.is_action_pressed("bocina"): honk()
	elif e.is_action_pressed("camara"): next_view()
	elif e.is_action_pressed("telefono"): hud.open_phone()
	elif e.is_action_pressed("recuperar"): bike.recover()
	elif e.is_action_pressed("pausa"): hud.pause()

func next_view() -> void: Settings.put("cam_dist", (int(Settings.v.cam_dist) + 1) % 3)

func _notification(w: int) -> void:
	if not is_inside_tree() or hud == null: return
	if w == NOTIFICATION_WM_GO_BACK_REQUEST: hud.back()
	elif w == NOTIFICATION_APPLICATION_PAUSED or w == NOTIFICATION_APPLICATION_FOCUS_OUT and OS.has_feature("mobile"): Controls.release(); hud.pause(true)
