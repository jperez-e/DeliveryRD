class_name Tutorial
extends Node
## Primera entrega guiada: enseña jugando, sin detener la partida.
const DONE := 6
var game: Game
var first: Order
var _t := 0.0
var _moved := 0.0

func _ready() -> void:
	State.tutorial = 0
	game.orders.auto_offers = false; game.orders.offers.clear(); game.traffic.enabled = false
	Progression.start_mission()
	var g := game.orders.gen
	first = g.make({"shop": "colmado_esperanza", "type": "colmado", "dmin": 95.0, "dmax": 170.0})
	if first == null: first = g.make({"shop": "colmado_esperanza", "dmin": 60.0, "dmax": 300.0})
	first.time_limit += 45.0; first.expires = INF; first.reward = 260

func _physics_process(dt: float) -> void:
	_t += dt; _moved += game.bike.sim.vel.length() * dt
	var touch := DisplayServer.is_touchscreen_available()
	match State.tutorial:
		0:
			game.hud.hint("Mantén %s y dirige con %s" % (["ACELERAR", "las flechas" if Settings.v.controls == "botones" else "el joystick"] if touch else ["W", "A y D"]))
			if _moved > 14: _next()
		1:
			if not first in game.orders.offers and not first in game.orders.active: game.orders.offers.append(first); Bus.offers_changed.emit()
			game.hud.hint("¡Te llegó un pedido! Abre el teléfono y acéptalo"); game.hud.pulse_phone(true)
			if first in game.orders.active: game.hud.pulse_phone(false); _next()
		2:
			game.hud.hint("Sigue las flechas turquesa hasta el colmado y detente en la luz")
			if first.picked(): _next()
		3:
			game.hud.hint("Ahora llévalo con cuidado. Cada golpe daña la carga")
			if first.state == Order.St.ENTREGADO: _next(); _t = 0
			elif first.state in [Order.St.FALLIDO, Order.St.CANCELADO]:
				first.state = Order.St.DISPONIBLE; first.integrity = 1.0; first.hits = 0; State.tutorial = 1
		4:
			game.orders.auto_offers = true; game.traffic.enabled = true; game.hud.hint("¡Eso es! Con lo que ganes puedes mejorar el motor en el taller")
			if game.orders.offers.is_empty(): game.orders.refill(true)
			if _t > 7: _next()
		_:
			game.hud.hint(""); State.tutorial = DONE; Save.write(); game.tutorial = null; queue_free()

func _next() -> void: State.tutorial += 1; Audio.play("confirmar", 1.1)
