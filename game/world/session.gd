class_name Session
extends Node
## Entregas rápidas y desafíos: partidas cortas con moto prestada, sin tocar la historia.
var game: Game
var time := 180.0
var score := 0
var done := 0
var hits := 0
var over := false
var sector := "barrio"
var challenge: ChallengeDef
static var backup := {}

func prepare(args: Dictionary) -> void:
	# Estado temporal: la partida guardada no se modifica
	var rec := State.records
	var keep := State.to_dict() if State.active else {}
	backup = keep
	State.reset(); State.mode = args.get("mode", "rapida"); State.records = rec
	challenge = Content.get_def("challenges", args.get("challenge", ""))
	var v: String = challenge.vehicle if challenge else args.get("vehicle", "guaraguao")
	sector = challenge.sector if challenge else args.get("sector", "barrio")
	State.add_vehicle(v); State.current = v; State.tutorial = Tutorial.DONE; State.level = 5; State.skill_points = 0
	State.sectors = CityLayout.SECTORS.keys()
	State.minute = float(args.get("hour", 10.0)) * 60
	if challenge: time = challenge.seconds; State.bike().fuel = challenge.fuel
	var start: CityLayout.Lot = Content.layout.shop_lots[{"barrio": "colmado_esperanza", "centro": "electro_yagua", "malecon": "hotel_brisa", "industrial": "almacenes_puerto", "altos": "plaza_altamira"}[sector]]
	State.player_pos = Vector3(start.stop.x, 0, start.stop.y); State.player_yaw = start.yaw + PI / 2

func begin() -> void:
	game.orders.auto_offers = false
	Bus.order_delivered.connect(_done); Bus.order_failed.connect(func(_o, _w) -> void: if challenge and challenge.multi > 1: finish(false) else: _next.call_deferred())
	Bus.player_hit.connect(func(_f) -> void:
		hits += 1
		if challenge and challenge.max_hits >= 0 and hits > challenge.max_hits: finish(false))
	game.hud.banner(challenge.name if challenge else "Entregas rápidas", challenge.desc if challenge else "Entrega todo lo que puedas. Cada entrega suma segundos.", "reloj")
	for i in (challenge.multi if challenge else 1): _next()

func _next() -> void:
	if over: return
	var opts := {"free": true, "sector": sector, "dmin": 70.0, "dmax": 260.0 if sector == "barrio" else 420.0}
	if challenge: opts.type = challenge.order_type
	var o := game.orders.gen.make(opts)
	if o == null: opts.dmax = 900.0; o = game.orders.gen.make(opts)
	if o == null: Diag.error("sesión sin pedidos en " + sector); finish(true); return
	if challenge and challenge.order_type == "especial": o.type = Content.get_def("orders", "especial")
	game.orders.offers.append(o)
	if game.orders.capacity() < game.orders.used() + o.type.weight: game.bike.stats.capacity = game.orders.used() + o.type.weight
	game.orders.accept(o)

func _done(_o: Order, r: Dictionary) -> void:
	done += 1; score += r.total
	if challenge:
		if done >= challenge.deliveries: finish(true)
		elif challenge.multi <= 1: _next.call_deferred()
	else: time += maxf(2.0, 13.0 - done) + r.stars * 3.0; _next.call_deferred()

func _physics_process(dt: float) -> void:
	if over: return
	time -= dt
	if time <= 0: finish(challenge == null)
	elif challenge and State.bike().fuel <= 0 and game.bike.kmh() < 1 and challenge.fuel < 50: finish(false)

func medal() -> int:
	var m := 0
	for i in 3: if time >= challenge.medals[i]: m = i + 1
	return m

func finish(ok: bool) -> void:
	if over: return
	over = true; game.bike.frozen = true
	var key := "d_" + challenge.id if challenge else "r_" + sector
	var val := (medal() if ok else 0) if challenge else score
	var best := int(State.records.get(key, 0))
	if val > best: State.records[key] = val
	store_records(State.records)
	game.hud.show_result({"ok": ok, "done": done, "score": score, "best": maxi(best, val), "record": val > best, "medal": val if challenge else -1, "name": challenge.name if challenge else "Entregas rápidas"})

static func store_records(r: Dictionary) -> void:
	var f := FileAccess.open("user://records.json", FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(r))
static func load_records() -> Dictionary:
	if not FileAccess.file_exists("user://records.json"): return {}
	var d = JSON.parse_string(FileAccess.get_file_as_string("user://records.json"))
	return d if d is Dictionary else {}

## Devuelve la historia tal como estaba.
static func restore() -> void:
	if Game.me: Game.me.process_mode = Node.PROCESS_MODE_DISABLED # la escena que termina ya no puede escribir en la historia
	if backup.is_empty(): State.active = false; State.mode = "historia"; return
	var m := backup; backup = {}
	State.from_dict(m); State.mode = "historia"; State.active = true
