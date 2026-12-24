class_name OrderGenerator
extends RefCounted
## Crea pedidos siempre alcanzables: comprueba ruta, horario, capacidad y tiempo antes de ofrecerlos.
const NAMES := ["Sra. Mercedes", "Joel", "Doña Carmen", "Kelvin", "Rosanna", "Don Fello", "Yamilet", "Prof. Santos", "Anyelina", "Rafelito", "Dra. Guzmán", "Miguelina", "El Chino Luis", "Scarlet", "Abuela Ñoña", "Franklin", "Ivelisse", "Darío", "Lic. Tavárez", "Maribel", "Johanny", "Don Eligio", "Perla", "Wilkin"]
var rng := RandomNumberGenerator.new()
var nav: Navigator
var serial := 0

func _init(n: Navigator) -> void: nav = n; rng.randomize()

func sources(type := "") -> Array:
	var h := State.hour()
	return Content.list("shops").filter(func(s: ShopDef) -> bool:
		return not s.orders.is_empty() and s.min_level <= State.level and s.is_open(h) and Content.layout.shop_lots[s.id].sector in State.sectors and (type == "" or type in s.orders))

func types_of(s: ShopDef, cap: int) -> Array:
	var h := State.hour()
	return Array(s.orders).map(func(i) -> OrderDef: return Content.get_def("orders", i)).filter(func(t: OrderDef) -> bool: return t.min_level <= State.level and h >= t.hour_from and h < t.hour_to and t.weight <= cap)

func make(opts := {}) -> Order:
	var free: bool = opts.get("free", false) # modo rápido: ignora nivel y horario
	var cap := 9 if free else int(State.vehicle_stats().capacity)
	for attempt in 24:
		var shops: Array = sources() if not free else Content.list("shops").filter(func(s: ShopDef) -> bool: return not s.orders.is_empty() and (not opts.has("sector") or Content.layout.shop_lots[s.id].sector == opts.sector))
		if free and opts.has("type"):
			var sell := shops.filter(func(s: ShopDef) -> bool: return opts.type in s.orders)
			if not sell.is_empty(): shops = sell
		if opts.has("shop"): shops = [Content.shop(opts.shop)]
		if shops.is_empty(): return null
		var s: ShopDef = shops[rng.randi() % shops.size()]
		var types: Array = types_of(s, cap)
		if opts.has("type"): types = [Content.get_def("orders", opts.type)]
		elif free: types = Array(s.orders).map(func(i) -> OrderDef: return Content.get_def("orders", i))
		if types.is_empty(): continue
		var t: OrderDef = types[rng.randi() % types.size()]
		var from: CityLayout.Lot = Content.layout.shop_lots[s.id]
		var dmin: float = opts.get("dmin", 90.0)
		var dmax: float = opts.get("dmax", 240.0 + State.level * 70.0)
		var sect: Array = [opts.sector] if opts.has("sector") else State.sectors
		var cands := Content.layout.lots.filter(func(l: CityLayout.Lot) -> bool: return l.shop == "" and l.sector in sect and l.stop.distance_to(from.stop) > dmin and l.stop.distance_to(from.stop) < dmax)
		if cands.is_empty(): continue
		var l: CityLayout.Lot = cands[rng.randi() % cands.size()]
		var r := nav.route(from.stop, l.stop)
		if r.is_empty(): continue
		var o := Order.new()
		serial += 1
		o.id = serial; o.type = t; o.shop = s; o.item = t.items[rng.randi() % t.items.size()]; o.client = NAMES[rng.randi() % NAMES.size()]
		o.lot = l.id; o.pickup = from.stop; o.dest = l.stop; o.address = l.address; o.sector = l.sector
		o.distance = r.length; o.urgent = opts.get("urgent", false)
		var turns: int = r.points.size()
		o.time_limit = (o.distance / t.speed_expected + t.slack + turns * 1.2) * 0.88 * (1.0 + State.skill_sum("time") + Events.sum("time")) * (0.78 if o.urgent else 1.0)
		o.difficulty = clampi(1 + int(t.fragility > 0.5) + int(o.distance > 480 or t.weight > 2) + int(o.urgent), 1, 3)
		var pay := (t.base_pay + t.pay_per_100m * o.distance / 100.0) * float(Content.SECTOR_INFO[l.sector].mult) * (1.0 + 0.025 * (State.level - 1)) * (1.0 + State.skill_sum("pay") + Events.sum("pay")) * (0.92 + State.reputation / 400.0)
		if o.urgent: pay *= 1.7
		if Events.data("shop_boost").get("shop", "") == s.id: pay *= 1.0 + Events.sum("shop_boost")
		if State.is_night() and not free: pay *= 1.12
		o.reward = roundi(pay / 5.0) * 5
		o.expires = State.minute + rng.randf_range(120, 260)
		return o
	return null
