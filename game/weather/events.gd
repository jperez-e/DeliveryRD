class_name Events
## Acontecimientos dinámicos. El mundo lee sus efectos; las reglas están en data/events.
static var active: Array = []      ## [{def, until, data}]
static var next_at := 0.0
static var rng := RandomNumberGenerator.new()

static func clear() -> void: active = []; next_at = State.minute + 75.0; rng.randomize()

static func active_has(k: String) -> bool: return active.any(func(a) -> bool: return a.def.effect.has(k))
static func sum(k: String) -> float:
	var t := 0.0
	for a in active: if a.def.effect.get(k) is float: t += a.def.effect[k]
	return t
static func mult(k: String) -> float:
	var t := 1.0
	for a in active: if a.def.effect.has(k): t *= float(a.def.effect[k])
	return t
static func data(k: String) -> Dictionary:
	for a in active: if a.def.effect.has(k): return a.data
	return {}

static func start(id: String) -> bool:
	var e: EventDef = Content.get_def("events", id)
	if e == null or active.any(func(a) -> bool: return a.def.id == id): return false
	var d := {}
	var text := e.message
	if e.effect.has("shop_boost"):
		var c := Content.list("shops").filter(func(s: ShopDef) -> bool: return not s.orders.is_empty() and s.min_level <= State.level and Content.layout.shop_lots[s.id].sector in State.sectors)
		var s: ShopDef = c[rng.randi() % c.size()]; d.shop = s.id; text = text % s.name
	if e.effect.has("close_edge"):
		var L := Content.layout
		var c := L.edges.filter(func(x: CityLayout.Edge) -> bool: return x.kind == "calle" and x.sector in State.sectors and x.length > 40 and x.length < 90 and L.nodes[x.a].edges.size() > 2 and L.nodes[x.b].edges.size() > 2 and Vector2(State.player_pos.x, State.player_pos.z).distance_to((x.p + x.q) / 2) > 90)
		if c.is_empty(): return false
		d.edge = c[rng.randi() % c.size()].id
	active.append({"def": e, "until": State.minute + e.minutes, "data": d})
	Bus.event_started.emit(e, text)
	return true

static func tick() -> void:
	for a in active.duplicate():
		if State.minute > a.until: active.erase(a); Bus.event_ended.emit(a.def)
	if State.minute < next_at or State.metric("deliveries") < 2: return
	next_at = State.minute + rng.randf_range(110, 220)
	if active.size() >= 2: return
	var h := State.hour(); var c: Array = []; var w := PackedFloat32Array()
	for e: EventDef in Content.list("events"):
		if State.level >= e.min_level and h >= e.hour_from and h < e.hour_to and not active.any(func(a) -> bool: return a.def.id == e.id): c.append(e.id); w.append(e.weight)
	if not c.is_empty(): start(c[rng.rand_weighted(w)])

static func active_effect(k: String) -> String:
	for a in active: if a.def.effect.has(k): return str(a.def.effect[k])
	return ""
