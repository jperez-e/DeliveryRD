class_name OrderManager
extends Node
## Ciclo de vida de los pedidos: ofertas, aceptación, recogida, tránsito y entrega.
const RADIUS := 7.0
var gen: OrderGenerator
var nav: Navigator
var player: PlayerBike
var offers: Array[Order] = []
var active: Array[Order] = []
var focus := 0                       ## pedido que guía la navegación
var streak := 0
var _refill := 0.0
var _stop_t := 0.0
var auto_offers := true

func setup(n: Navigator, p: PlayerBike) -> void:
	nav = n; player = p; gen = OrderGenerator.new(n)
	Bus.player_hit.connect(_on_hit); Bus.player_crashed.connect(func() -> void: _damage(0.22, true))

func used() -> int:
	var w := 0
	for o in active: w += o.type.weight
	return w

func capacity() -> int: return int(player.stats.capacity)

func why_not(o: Order) -> String:
	if used() + o.type.weight > capacity(): return "No cabe: usas %d de %d" % [used(), capacity()]
	return ""

func accept(o: Order) -> bool:
	if not o in offers or why_not(o) != "": return false
	offers.erase(o); o.state = Order.St.ACEPTADO; active.append(o)
	focus = active.size() - 1
	Bus.offers_changed.emit(); Bus.orders_changed.emit(); Audio.play("confirmar")
	o.state = Order.St.EN_RECOGIDA
	return true

func cancel(o: Order) -> void:
	if not o.live(): return
	o.state = Order.St.CANCELADO; _close(o)
	Progression.add_rep(-2.0 if o.picked() else -1.0); streak = 0
	Bus.say("Pedido cancelado", "aviso", Pal.CORAL); Bus.orders_changed.emit()

func _close(o: Order) -> void:
	active.erase(o); focus = clampi(focus, 0, maxi(0, active.size() - 1))
	State.history.push_front({"type": o.type.id, "client": o.client, "item": o.item, "state": int(o.state), "pay": o.get_meta("pay", 0), "stars": o.get_meta("stars", 0), "day": State.day()})
	if State.history.size() > 40: State.history.resize(40)

func current() -> Order: return active[focus] if focus < active.size() else null
func cycle() -> void:
	if active.size() > 1: focus = (focus + 1) % active.size(); Bus.orders_changed.emit()

func refill(full := false) -> void:
	var want := 4 + int(State.skill_sum("offers"))
	if full: offers.clear()
	var guard := 0
	while offers.size() < want and guard < 12:
		guard += 1
		var near := offers.size() == 0 # siempre hay uno corto
		var o := gen.make({"dmax": 240.0} if near else {})
		if o and not offers.any(func(x) -> bool: return x.lot == o.lot): offers.append(o)
		if not full: break
	Bus.offers_changed.emit()

func add_urgent() -> void:
	var o := gen.make({"urgent": true})
	if o: o.expires = State.minute + 45; offers.push_front(o); Bus.offers_changed.emit()

## Pedido que se puede recoger o entregar aquí mismo, o null.
func here() -> Order:
	var p := player.planar()
	var best: Order = null; var bd := RADIUS
	for o in active:
		var d := o.target().distance_to(p)
		if d < bd: bd = d; best = o
	return best

func action() -> void:
	var o := here()
	if o == null or player.kmh() > 9 or player.crash > 0: return
	if not o.picked():
		if State.mode == "historia" and not o.shop.is_open(State.hour()) and o.shop.open_to - o.shop.open_from < 23: pass # el comercio espera al repartidor que ya aceptó
		o.state = Order.St.RECOGIDO; o.time_left = o.time_limit; o.driven = 0.0
		Audio.play("recoger"); Settings.buzz(40); Bus.order_picked.emit(o)
		o.state = Order.St.EN_TRANSITO
		# Si queda otra recogida pendiente se mantiene; si no, guía a la entrega más cercana
		_refocus()
	else: _deliver(o)
	Bus.orders_changed.emit()

func _refocus() -> void:
	var p := player.planar(); var best := 0; var bd := 1e9
	for i in active.size():
		var d := active[i].target().distance_to(p) * (0.6 if not active[i].picked() else 1.0)
		if d < bd: bd = d; best = i
	focus = best

func _deliver(o: Order) -> void:
	var multi: bool = active.filter(func(x) -> bool: return x.picked()).size() >= 2 or o.get_meta("multi", false)
	if multi: for x in active: x.set_meta("multi", true)
	var last_multi: bool = multi and active.size() == 1
	var r := o.evaluate(multi)
	o.state = Order.St.ENTREGADO; o.set_meta("pay", r.total); o.set_meta("stars", r.stars)
	_close(o); _refocus()
	Economy.earn(r.total)
	State.add_stat("deliveries"); State.add_stat("type_" + o.type.id); State.add_stat("sector_" + o.sector)
	if r.perfect: State.add_stat("perfect")
	if Events.sum("rain") > 0 or player.wet > 0.5: State.add_stat("rain")
	if State.is_night(): State.add_stat("night")
	if last_multi: State.add_stat("multi_routes")
	if r.late: State.add_stat("late")
	streak = streak + 1 if o.hits == 0 and not r.late else 0
	State.stats.best_streak = maxf(State.metric("best_streak"), streak)
	Progression.add_rep(r.rep * (2.0 if o.type.id == Events.active_effect("rep_type") else 1.0))
	Business.credit(o.type.id)
	Audio.play("moneda"); Audio.play("exito", 1.0, -4); Settings.buzz(60)
	Bus.order_delivered.emit(o, r)
	Progression.add_xp(r.xp); Progression.check()
	if State.mode == "historia": Save.write()

func _on_hit(f: float) -> void: _damage(clampf((f - 1.5) * 0.02, 0.01, 0.3), true)

func _damage(base: float, count: bool) -> void:
	for o in active.duplicate():
		if not o.picked(): continue
		if count: o.hits += 1
		o.integrity = maxf(0.0, o.integrity - base * (0.35 + o.type.fragility * 1.3) / player.stats.cushion)
		if o.integrity <= 0.02:
			o.state = Order.St.FALLIDO; _close(o); streak = 0; State.add_stat("failed"); Progression.add_rep(-3.0)
			Audio.play("error"); Bus.order_failed.emit(o, "La carga llegó hecha trizas"); Bus.orders_changed.emit()

func red_light() -> void:
	for o in active: if o.picked(): o.reds += 1

func _physics_process(dt: float) -> void:
	if player == null: return
	var moved := player.sim.vel.length() * dt
	for o in active:
		if o.picked(): o.time_left -= dt; o.driven += moved
	if player.sim.landed > 6.0: _damage((player.sim.landed - 6.0) * 0.012, false)
	if Settings.v.auto_action and here() and player.kmh() < 3.0 and player.crash <= 0:
		_stop_t += dt
		if _stop_t > 0.55: _stop_t = 0.0; action()
	else: _stop_t = 0.0
	if not auto_offers: return
	for o in offers.duplicate(): if State.minute > o.expires: offers.erase(o); Bus.offers_changed.emit()
	_refill -= dt
	if _refill <= 0: _refill = 4.0; refill()
