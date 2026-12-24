class_name Business
## Empresa del jugador: simulación por horas de juego, sin modelos 3D.
const LEVEL := 4
const COST := 12000
const LOCALS := [{"name": "Local pequeño", "slots": 3, "rent": 180, "price": 0}, {"name": "Local con patio", "slots": 5, "rent": 380, "price": 22000}, {"name": "Centro de reparto", "slots": 8, "rent": 760, "price": 60000}]
const RATE := {"barrio": 105, "centro": 130, "malecon": 155, "industrial": 165, "altos": 195}

static func has() -> bool: return not State.company.is_empty()

static func found(name: String) -> bool:
	if has() or State.level < LEVEL or not Economy.spend(COST): return false
	State.company = {"name": name.strip_edges().left(24) if name.strip_edges() != "" else "Delivery RD", "local": 0, "staff": [], "fleet": {"guaraguao": 1}, "contracts": [], "reputation": 5.0, "last_hour": floorf(State.minute / 60.0),
		"today": {"in": 0, "out": 0, "n": 0}, "log": [], "total": 0, "debt": 0}
	_done(); return true

static func _done() -> void: Bus.company_changed.emit(); Progression.check()
static func slots() -> int: return LOCALS[State.company.local].slots
static func fleet_used(id: String) -> int: return State.company.staff.filter(func(s) -> bool: return s.vehicle == id).size()
static func fleet_free(id: String) -> int: return int(State.company.fleet.get(id, 0)) - fleet_used(id)
static func bulk_price(id: String) -> int: return roundi(Content.vehicle(id).price * 0.8 / 100.0) * 100

static func hire(id: String) -> bool:
	var d: CourierDef = Content.get_def("couriers", id)
	var c := State.company
	if c.staff.size() >= slots() or c.staff.any(func(s) -> bool: return s.id == id) or c.reputation < d.min_reputation or not Economy.spend(d.fee): return false
	var v := ""
	for k in c.fleet: if fleet_free(k) > 0: v = k; break
	c.staff.append({"id": id, "vehicle": v, "sector": "barrio", "wear": 0.0, "done": 0, "carry": 0.0})
	_done(); return true

static func fire(id: String) -> void:
	State.company.staff = State.company.staff.filter(func(s) -> bool: return s.id != id); _done()

static func buy_bike(id: String) -> bool:
	if State.level < Content.vehicle(id).level or not Economy.spend(bulk_price(id)): return false
	State.company.fleet[id] = int(State.company.fleet.get(id, 0)) + 1
	for s in State.company.staff: if s.vehicle == "": s.vehicle = id; break
	_done(); return true

## Pasa al repartidor al siguiente vehículo libre de la flota.
static func cycle_vehicle(st: Dictionary) -> void:
	var ids: Array = State.company.fleet.keys()
	var i := ids.find(st.vehicle)
	for k in ids.size():
		var n: String = ids[(i + 1 + k) % ids.size()]
		if n != st.vehicle and fleet_free(n) > 0: st.vehicle = n; break
	_done()

static func cycle_sector(st: Dictionary) -> void:
	st.sector = State.sectors[(State.sectors.find(st.sector) + 1) % State.sectors.size()]; _done()

static func expand() -> bool:
	var n := int(State.company.local) + 1
	if n >= LOCALS.size() or not Economy.spend(LOCALS[n].price): return false
	State.company.local = n; _done(); return true

static func sign(id: String) -> bool:
	var k: ContractDef = Content.get_def("contracts", id); var c := State.company
	if c.contracts.size() >= 1 + int(c.local) or c.contracts.any(func(x) -> bool: return x.id == id) or c.reputation < k.min_reputation or not k.sector in State.sectors: return false
	c.contracts.append({"id": id, "done": 0.0, "until": State.minute + k.days * 1440.0}); _done(); return true

## Entrega que cuenta para un contrato (del jugador o de la flota).
static func credit(type: String, n := 1.0) -> void:
	if not has(): return
	for x in State.company.contracts:
		var k: ContractDef = Content.get_def("contracts", x.id)
		if type in k.order_types and x.done < k.amount: x.done += n; break
	_contracts()

static func _contracts() -> void:
	var c := State.company
	for x in c.contracts.duplicate():
		var k: ContractDef = Content.get_def("contracts", x.id)
		if x.done >= k.amount:
			c.contracts.erase(x); Economy.earn(k.pay); c.today["in"] += k.pay; c.total += k.pay; c.reputation = minf(100, c.reputation + 7); State.add_stat("contracts")
			Bus.say("Contrato cumplido: %s · %s" % [k.client, Economy.fmt(k.pay)], "contrato", Pal.SOL); _done()
		elif State.minute > x.until:
			c.contracts.erase(x); Economy.spend(mini(k.penalty, State.money)); c.today["out"] += k.penalty; c.reputation = maxf(0, c.reputation - 5)
			Bus.say("Contrato vencido: %s" % k.client, "contrato", Pal.CORAL); _done()

static func rate(st: Dictionary) -> float:
	# entregas por hora de un repartidor
	if st.vehicle == "": return 0.0
	var d: CourierDef = Content.get_def("couriers", st.id); var v := Content.vehicle(st.vehicle)
	return (0.45 + d.speed * 0.11) * (0.8 + v.top_speed / 80.0) * (1.0 - 0.5 * clampf(st.wear, 0, 1))

static func estimate(st: Dictionary) -> int:
	var d: CourierDef = Content.get_def("couriers", st.id)
	if st.vehicle == "": return -d.salary
	return int(rate(st) * 14 * RATE[st.sector] * _bonus(d)) - d.salary - Content.vehicle(st.vehicle).upkeep

static func _bonus(d: CourierDef) -> float:
	return (0.85 + d.care * 0.05) * (1.0 + State.company.reputation / 400.0) * (1.0 + State.skill_sum("business"))

## Avanza la empresa hasta la hora actual. Se llama con el reloj del juego.
static func tick() -> void:
	if not has(): return
	var c := State.company
	var now := floorf(State.minute / 60.0)
	var n := 0
	while c.last_hour < now and n < 72:
		c.last_hour += 1; n += 1
		var h := int(c.last_hour) % 24
		if h >= 7 and h < 21: _work_hour()
		if h == 21: _close_day()
	if n > 0: _contracts(); Bus.company_changed.emit()

static func _work_hour() -> void:
	var c := State.company
	for st in c.staff:
		var r := rate(st)
		if r <= 0: continue
		var d: CourierDef = Content.get_def("couriers", st.id)
		st.carry += r
		var k := int(st.carry); st.carry -= k
		if k <= 0: continue
		var income := int(k * RATE[st.sector] * _bonus(d))
		st.done += k; c.today["in"] += income; c.today.n += k; c.total += income
		State.money += income; State.add_stat("money_earned", income); Bus.money_changed.emit(State.money, income)
		st.wear = minf(1.0, st.wear + 0.014 * (6 - d.care) * 0.5)
		c.reputation = minf(100.0, c.reputation + 0.05 * k * (d.care - 1))
		for x in c.contracts:
			var kd: ContractDef = Content.get_def("contracts", x.id)
			if kd.sector == st.sector: x.done += k * 0.5; break

static func _close_day() -> void:
	var c := State.company
	var out: int = LOCALS[c.local].rent
	for st in c.staff:
		out += (Content.get_def("couriers", st.id) as CourierDef).salary
		if st.vehicle != "": out += Content.vehicle(st.vehicle).upkeep + int(st.wear * 120); st.wear = 0.0
	var pay := mini(out, State.money)
	Economy.spend(pay)
	c.today["out"] += out
	c.debt = 0 if pay >= out else out - pay
	if pay < out: c.reputation = maxf(0, c.reputation - 4)
	c.log.push_front({"day": State.day(), "in": c.today["in"], "out": c.today["out"], "n": c.today.n})
	if c.log.size() > 14: c.log.resize(14)
	Bus.say("%s cerró el día: %s" % [c.name, Economy.fmt(c.today["in"] - c.today["out"])], "oficina", Pal.SOL)
	c.today = {"in": 0, "out": 0, "n": 0}
