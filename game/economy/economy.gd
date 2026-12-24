class_name Economy
## Reglas de dinero. Todo pasa por aquí para que las pruebas puedan verificarlo.

static func earn(n: int, _why := "") -> void:
	State.money += n
	if n > 0: State.add_stat("money_earned", n)
	Bus.money_changed.emit(State.money, n)

static func can(n: int) -> bool: return State.money >= n

static func spend(n: int) -> bool:
	if n < 0 or State.money < n: return false
	State.money -= n
	State.add_stat("money_spent", n); Bus.money_changed.emit(State.money, -n)
	return true

static func fuel_price() -> float: return State.bike_def().fuel_price * (Events.mult("fuel") if Events.active_has("fuel") else 1.0)
static func fuel_cost(id := "") -> int:
	var g: Dictionary = State.garage[id if id != "" else State.current]
	return ceili((100.0 - g.fuel) * fuel_price())

## Llena el tanque o lo que alcance. Devuelve lo gastado.
static func refuel() -> int:
	var g := State.bike()
	var need: float = 100.0 - g.fuel
	var price := fuel_price()
	var cost := mini(ceili(need * price), State.money)
	if cost <= 0 or need <= 0.01: return 0
	spend(cost); g.fuel = minf(100.0, g.fuel + cost / price)
	return cost

static func repair_cost(id := "") -> int:
	if id == "": id = State.current
	var d := Content.vehicle(id)
	return ceili((1.0 - float(State.garage[id].condition)) * (220.0 + d.price * 0.022))

static func repair(id := "") -> int:
	if id == "": id = State.current
	var g: Dictionary = State.garage[id]
	var full := repair_cost(id)
	if full <= 0: return 0
	var c := mini(full, State.money)
	if c <= 0: return 0
	spend(c); g.condition = minf(1.0, g.condition + (1.0 - g.condition) * float(c) / full)
	return c

static func buy_vehicle(id: String) -> bool:
	var d := Content.vehicle(id)
	if State.garage.has(id) or State.level < d.level or not spend(d.price): return false
	State.add_vehicle(id); State.current = id
	Bus.vehicle_changed.emit(); Progression.check()
	return true

static func upgrade_cost(id: String, up: String) -> int:
	var u: UpgradeDef = Content.get_def("upgrades", up)
	var n := int(State.garage[id].up.get(up, 0))
	if n >= u.costs.size(): return -1
	return roundi(u.costs[n] * (0.75 + Content.vehicle(id).price / 26000.0) / 10.0) * 10

static func buy_upgrade(id: String, up: String) -> bool:
	var c := upgrade_cost(id, up)
	if c < 0 or not spend(c): return false
	State.garage[id].up[up] = int(State.garage[id].up.get(up, 0)) + 1
	State.add_stat("upgrades"); Bus.vehicle_changed.emit(); Progression.check()
	return true

static func buy_cosmetic(id: String) -> bool:
	var c: CosmeticDef = Content.get_def("cosmetics", id)
	if id in State.owned_items: return true
	if State.level < c.level or not spend(c.price): return false
	State.owned_items.append(id); State.add_stat("cosmetics")
	return true

static func equip(id: String) -> bool:
	if not id in State.owned_items: return false
	var c: CosmeticDef = Content.get_def("cosmetics", id)
	if c.slot in ["pintura", "caja", "diseno"]: State.bike()[c.slot] = id
	else: State.gear[c.slot] = id
	Bus.look_changed.emit()
	return true

static func buy_sector(id: String) -> bool:
	var i: Dictionary = Content.SECTOR_INFO[id]
	if id in State.sectors or State.level < i.level or not spend(i.fee): return false
	State.sectors.append(id); Bus.sector_unlocked.emit(id); Progression.check()
	return true

## Nunca deja al jugador sin salida: el auxilio cobra lo que haya, hasta su tarifa.
static func rescue() -> int:
	var c := mini(180, maxi(0, State.money))
	spend(c)
	var g := State.bike()
	g.fuel = maxf(g.fuel, 30.0); g.condition = maxf(g.condition, 0.45)
	return c

static func fmt(n: int) -> String:
	var s := str(absi(n)); var r := ""
	while s.length() > 3: r = "," + s.right(3) + r; s = s.left(-3)
	return ("-" if n < 0 else "") + "RD$" + s + r
