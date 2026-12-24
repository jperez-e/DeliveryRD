extends CanvasLayer
## Teléfono virtual. Cada pestaña construye su contenido desde el estado.
signal closed
const TABS := [["pedidos", "Pedidos", "paquete"], ["mapa", "Mapa", "mapa"], ["mensajes", "Mensajes", "mensaje"], ["historial", "Historial", "historial"], ["contratos", "Contratos", "contrato"], ["empresa", "Empresa", "oficina"], ["perfil", "Perfil", "perfil"]]
var game: Game
var start := "pedidos"
var root := UiKit.root(0.6)
var body := MarginContainer.new()
var side := VBoxContainer.new()
var title := UiKit.label("", 30, Pal.CREMA, true)
var cash := UiKit.label("", 24, Pal.SOL, true)
var tab := ""
var last_scroll: ScrollContainer

func _ready() -> void:
	layer = 20; process_mode = PROCESS_MODE_ALWAYS; add_child(root)
	var m := UiKit.safe(root); var f := PanelContainer.new(); f.add_theme_stylebox_override("panel", UiKit.box(Pal.TINTA, 30, 16, 5, Color("2b4c66"))); f.set_anchors_preset(Control.PRESET_FULL_RECT)
	f.offset_left = 40 + m.x; f.offset_right = -40 - m.z; f.offset_top = 16; f.offset_bottom = -16; root.add_child(f)
	side.add_theme_constant_override("separation", 7); side.custom_minimum_size.x = 176
	for t in TABS:
		var b := UiKit.button(t[1], show_tab.bind(t[0]), Pal.MARINO, t[2], 58); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.name = t[0]; b.add_theme_font_size_override("font_size", 19); side.add_child(b)
	var x := UiKit.button("", func() -> void: closed.emit(), Pal.CORAL, "cerrar", 50); x.custom_minimum_size.x = 60
	var head := UiKit.row([UiKit.grow(title), cash, x], 16); body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	f.add_child(UiKit.row([side, UiKit.grow(UiKit.col([head, body], 10))], 18)); show_tab(start)

func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("telefono") or e.is_action_pressed("pausa"): get_viewport().set_input_as_handled(); closed.emit()

func show_tab(t: String) -> void:
	var keep := last_scroll.scroll_vertical if last_scroll and tab == t else 0
	tab = t; UiKit.clear(body); last_scroll = null
	for b in side.get_children(): UiKit.tint(b, Pal.TURQUESA if b.name == t else Pal.MARINO)
	for x in TABS: if x[0] == t: title.text = x[1]
	cash.text = Economy.fmt(State.money)
	call("_" + t)
	if last_scroll and keep > 0: last_scroll.set_deferred("scroll_vertical", keep)

func again() -> void: show_tab(tab)
func _list(items: Array) -> void: last_scroll = UiKit.scroll(UiKit.col(items, 10)); body.add_child(last_scroll)
func _chip(ic: String, t: String, c := Color("b9cfdc")) -> Control: return UiKit.row([UiKit.pic(ic, 18, c), UiKit.label(t, 16, c)], 5)

func _pedidos() -> void:
	var om := game.orders; var items := []
	if not om.active.is_empty():
		items.append(UiKit.label("En curso · carga %d de %d" % [om.used(), om.capacity()], 18, Pal.SOL, true))
		for o in om.active:
			var guide := UiKit.button("Guiar", func() -> void: om.focus = om.active.find(o); Bus.orders_changed.emit(); closed.emit(), Pal.TURQUESA, "", 48); var no := UiKit.button("Cancelar", func() -> void: om.cancel(o); again(), Pal.CORAL, "", 48)
			items.append(UiKit.card(UiKit.row([UiKit.badge(o.type.icon, o.type.color), UiKit.grow(UiKit.col([UiKit.label("%s para %s" % [o.item.left(1).to_upper() + o.item.substr(1), o.client], 19, Pal.CREMA, true), UiKit.label("%s · %s" % [Order.ST_NAMES[o.state], o.address if o.picked() else o.shop.name], 16, Color("b9cfdc"))], 0)), guide, no]), Color("245374")))
	items.append(UiKit.label("Disponibles", 18, Pal.SOL, true))
	if om.offers.is_empty(): items.append(UiKit.label("Nadie ha pedido nada todavía. Los comercios abren temprano; date una vuelta.", 18, Color("b9cfdc"), false, true))
	for o in om.offers:
		var why := om.why_not(o); var b := UiKit.button("Aceptar", _accept.bind(o), Pal.TURQUESA, "", 56); b.disabled = why != ""; b.custom_minimum_size.x = 120
		var chips := UiKit.row([_chip("mapa", "%d m" % (roundi(o.distance / 10) * 10)), _chip("reloj", UiKit.time(o.time_limit)), _chip("paquete", "%d" % o.type.weight), _chip("aviso", ["Fácil", "Media", "Difícil"][o.difficulty - 1], [Pal.VERDE.lightened(0.25), Pal.SOL, Pal.CORAL][o.difficulty - 1])], 16)
		if o.type.fragility >= 0.5: chips.add_child(_chip("copa", "Frágil", Pal.CORAL.lightened(0.2)))
		if o.urgent: chips.add_child(_chip("reloj", "URGENTE", Pal.CORAL.lightened(0.2)))
		if why != "": chips.add_child(UiKit.label(why, 16, Pal.CORAL.lightened(0.2)))
		var pay := UiKit.label(Economy.fmt(o.reward), 26, Pal.SOL, true)
		items.append(UiKit.card(UiKit.row([UiKit.badge(o.type.icon, o.type.color, 60), UiKit.grow(UiKit.col([UiKit.label("%s · %s" % [o.type.name, o.shop.name], 19, Pal.CREMA, true), UiKit.label("%s a %s" % [o.client, o.address], 16, Color("b9cfdc")), chips], 2)), pay, b], 14)))
	_list(items)

func _accept(o: Order) -> void:
	var om := game.orders; om.accept(o)
	if om.used() < om.capacity() and game.tutorial == null: again()
	else: closed.emit()

func _mapa() -> void:
	var map := CityMap.new(); map.game = game; var v := []
	v.append(UiKit.label("Cómo guiarte", 18, Pal.SOL, true))
	for m in Navigator.MODES: v.append(UiKit.button(Navigator.MODE_NAMES[m], func() -> void: game.set_nav_mode(m); game._reroute(); again(), Pal.TURQUESA if game.nav.mode == m else Pal.MARINO, "", 46))
	v.append(UiKit.label("Permisos de zona", 18, Pal.SOL, true))
	for id in CityLayout.SECTORS:
		if id in State.sectors: continue
		var i: Dictionary = Content.SECTOR_INFO[id]; var ok: bool = State.level >= i.level and Economy.can(i.fee)
		var b := UiKit.button(Economy.fmt(i.fee) if State.level >= i.level else "Nivel %d" % i.level, func() -> void: if Economy.buy_sector(id): Audio.play("nivel"); closed.emit(), Pal.SOL, "candado", 46); b.disabled = not ok
		v.append(UiKit.card(UiKit.col([UiKit.label(i.name, 18, Pal.CREMA, true), UiKit.label(i.desc, 15, Color("b9cfdc"), false, true), b], 4), Color("1c4260"), 10))
	var help := UiKit.button("Auxilio vial · hasta %s" % Economy.fmt(180), func() -> void: Economy.rescue(); game.bike.recover(); game.bike.refresh(); Bus.say("Yeison te dejó combustible y te apretó las tuercas.", "llave", Pal.SOL); closed.emit(), Pal.CORAL, "llave", 48); help.disabled = State.bike().fuel > 15 and State.bike().condition > 0.3; v.append(help)
	var s := UiKit.scroll(UiKit.col(v, 8)); s.custom_minimum_size.x = 290; s.size_flags_horizontal = Control.SIZE_SHRINK_END; last_scroll = s
	body.add_child(UiKit.row([map, s], 14))

func _mensajes() -> void:
	var items := []; var m := Progression.mission()
	if m: items.append(UiKit.card(UiKit.col([UiKit.label("%s · %s" % [m.chapter, m.title], 20, Pal.TINTA, true), UiKit.label(m.goal, 18, Color("35505f")), UiKit.bar(Progression.progress(), m.target, Pal.CORAL), UiKit.label("Recompensa: %s y %d XP%s" % [Economy.fmt(m.reward_money), m.reward_xp, " + " + Content.get_def("cosmetics", m.reward_item).name if m.reward_item != "" else ""], 16, Color("0d7f6f"))], 5), Pal.CREMA))
	else: items.append(UiKit.card(UiKit.label("Completaste la historia. Puerto Caoba es tuyo: sigue creciendo a tu manera.", 19, Pal.TINTA, false, true), Pal.SOL))
	for x in State.inbox: items.append(UiKit.card(UiKit.row([UiKit.badge("perfil", Pal.TURQUESA), UiKit.grow(UiKit.col([UiKit.label("%s · día %d" % [x.from, x.day], 17, Pal.SOL, true), UiKit.label(x.text, 18, Pal.CREMA, false, true)], 2))])))
	_list(items)

func _historial() -> void:
	var items := [UiKit.row([_stat("Entregas", str(int(State.metric("deliveries")))), _stat("Perfectas", str(int(State.metric("perfect")))), _stat("Mejor racha", str(int(State.metric("best_streak")))), _stat("Ganado", Economy.fmt(int(State.metric("money_earned"))))], 10)]
	for h in State.history:
		var t: OrderDef = Content.get_def("orders", h.type); if t == null: continue
		var ok: bool = int(h.state) == Order.St.ENTREGADO
		items.append(UiKit.card(UiKit.row([UiKit.badge(t.icon, t.color, 42), UiKit.grow(UiKit.label("%s · %s" % [h.client, h.item], 18)), UiKit.stars(int(h.stars)) if ok else UiKit.label(Order.ST_NAMES[int(h.state)], 17, Pal.CORAL, true), UiKit.label(Economy.fmt(int(h.pay)), 19, Pal.SOL, true), UiKit.label("día %d" % h.day, 15, Color("8fa9ba"))]), Color("1c4260"), 8))
	if State.history.is_empty(): items.append(UiKit.label("Aquí verás cada entrega que hagas.", 18, Color("b9cfdc")))
	_list(items)

func _stat(a: String, b: String) -> Control: return UiKit.card(UiKit.col([UiKit.label(b, 24, Pal.SOL, true), UiKit.label(a, 15, Color("b9cfdc"))], -2), Color("1c4260"), 10)

func _contratos() -> void:
	if not Business.has(): _list([UiKit.label("Los contratos fijos son para empresas. Funda la tuya en la pestaña Empresa a partir del nivel %d." % Business.LEVEL, 19, Color("b9cfdc"), false, true)]); return
	var c := State.company; var items := [UiKit.label("Firmados %d de %d · reputación de empresa %d" % [c.contracts.size(), 1 + int(c.local), int(c.reputation)], 18, Pal.SOL, true)]
	var mine: Array = c.contracts.map(func(x) -> String: return x.id)
	for x in c.contracts:
		var k: ContractDef = Content.get_def("contracts", x.id); items.append(UiKit.card(UiKit.col([UiKit.row([UiKit.grow(UiKit.label(k.client, 20, Pal.CREMA, true)), UiKit.label("quedan %.1f días" % ((x.until - State.minute) / 1440.0), 16), UiKit.label(Economy.fmt(k.pay), 22, Pal.SOL, true)]), UiKit.bar(x.done, k.amount, Pal.TURQUESA), UiKit.label("%d de %d · tipos: %s" % [int(x.done), k.amount, _types(k)], 16, Color("b9cfdc"))], 5), Color("245374")))
	var ks := Content.list("contracts"); ks.sort_custom(func(a, b) -> bool: return a.min_reputation < b.min_reputation)
	for k: ContractDef in ks:
		if k.id in mine: continue
		var why := "" if k.sector in State.sectors else "Necesitas %s" % Content.SECTOR_INFO[k.sector].name
		if c.reputation < k.min_reputation: why = "Reputación %d" % k.min_reputation
		var b := UiKit.button("Firmar" if why == "" else why, func() -> void: if Business.sign(k.id): Audio.play("confirmar"); again(), Pal.TURQUESA, "", 48); b.disabled = why != "" or c.contracts.size() >= 1 + int(c.local)
		items.append(UiKit.card(UiKit.row([UiKit.badge("contrato", Pal.MARINO), UiKit.grow(UiKit.col([UiKit.label(k.client, 19, Pal.CREMA, true), UiKit.label("%s %d entregas en %d días. Multa %s." % [k.desc, k.amount, k.days, Economy.fmt(k.penalty)], 16, Color("b9cfdc"), false, true), UiKit.label(_types(k), 15, Pal.TURQUESA.lightened(0.3))], 1)), UiKit.label(Economy.fmt(k.pay), 22, Pal.SOL, true), b])))
	_list(items)

func _types(k: ContractDef) -> String: return ", ".join(Array(k.order_types).map(func(t) -> String: return Content.get_def("orders", t).name.to_lower()))

func _empresa() -> void:
	if not Business.has():
		var e := LineEdit.new(); e.placeholder_text = "Nombre de tu empresa"; e.max_length = 24; e.custom_minimum_size = Vector2(360, 54)
		var ok := State.level >= Business.LEVEL and Economy.can(Business.COST)
		var b := UiKit.button("Fundar por %s" % Economy.fmt(Business.COST) if State.level >= Business.LEVEL else "Disponible en nivel %d" % Business.LEVEL, func() -> void: if Business.found(e.text): Audio.play("nivel"); again(), Pal.SOL, "oficina", 58); b.disabled = not ok
		_list([UiKit.label("Pon tu propio letrero", 28, Pal.SOL, true), UiKit.label("Con tu empresa contratas repartidores que trabajan mientras tú manejas, firmas contratos fijos y compras flota. Incluye el local de la Calle El Tamarindo y una Guaraguao.", 19, Pal.CREMA, false, true), UiKit.row([e, b])]); return
	var c := State.company; var L: Dictionary = Business.LOCALS[c.local]; var items := []
	items.append(UiKit.row([_stat(c.name, "Rep. %d" % int(c.reputation)), _stat("Entró hoy", Economy.fmt(c.today["in"])), _stat("Entregas hoy", str(int(c.today.n))), _stat("Total generado", Economy.fmt(int(c.total)))], 10))
	items.append(UiKit.row([UiKit.grow(UiKit.label("Repartidores %d de %d · %s, renta %s" % [c.staff.size(), L.slots, L.name, Economy.fmt(L.rent)], 18, Pal.SOL, true))]))
	for st in c.staff:
		var d: CourierDef = Content.get_def("couriers", st.id); var est := Business.estimate(st)
		var bv := UiKit.button(Content.vehicle(st.vehicle).name if st.vehicle != "" else "Sin moto", func() -> void: Business.cycle_vehicle(st); again(), Pal.MARINO.lightened(0.1) if st.vehicle != "" else Pal.CORAL, "", 46); var bs := UiKit.button(Content.SECTOR_INFO[st.sector].name, func() -> void: Business.cycle_sector(st); again(), Pal.MARINO.lightened(0.1), "", 46); var bf := UiKit.button("", func() -> void: Business.fire(st.id); again(), Pal.CORAL, "cerrar", 46)
		for b in [bv, bs]: b.add_theme_font_size_override("font_size", 17)
		items.append(UiKit.card(UiKit.row([UiKit.badge("casco", Pal.TURQUESA, 46), UiKit.grow(UiKit.col([UiKit.label(d.name, 19, Pal.CREMA, true), UiKit.label("%d entregas · neto estimado %s/día" % [int(st.done), Economy.fmt(est)], 15, Pal.VERDE.lightened(0.35) if est > 0 else Pal.CORAL.lightened(0.2))], 0)), bv, bs, bf], 8), Color("245374"), 9))
	items.append(UiKit.label("Flota", 18, Pal.SOL, true))
	var fl := []
	for v: VehicleDef in Content.list("vehicles"):
		var b := UiKit.button("Comprar %s" % Economy.fmt(Business.bulk_price(v.id)) if State.level >= v.level else "Nivel %d" % v.level, func() -> void: if Business.buy_bike(v.id): Audio.play("confirmar"); again(), Pal.TURQUESA, "", 44); b.disabled = State.level < v.level or not Economy.can(Business.bulk_price(v.id)); b.add_theme_font_size_override("font_size", 17)
		fl.append(UiKit.card(UiKit.col([UiKit.label(v.name, 17, Pal.CREMA, true), UiKit.label("Tienes %d, libres %d" % [int(c.fleet.get(v.id, 0)), Business.fleet_free(v.id)], 15, Color("b9cfdc")), b], 3), Color("1c4260"), 10))
	items.append(UiKit.row(fl, 10))
	if int(c.local) + 1 < Business.LOCALS.size():
		var n: Dictionary = Business.LOCALS[int(c.local) + 1]; var b := UiKit.button("Ampliar por %s" % Economy.fmt(n.price), func() -> void: if Business.expand(): Audio.play("nivel"); again(), Pal.SOL, "oficina", 48); b.disabled = not Economy.can(n.price)
		items.append(UiKit.card(UiKit.row([UiKit.grow(UiKit.label("%s: hasta %d repartidores y %d contratos" % [n.name, n.slots, 2 + int(c.local)], 18)), b])))
	items.append(UiKit.label("Contratar", 18, Pal.SOL, true)); var mine: Array = c.staff.map(func(s) -> String: return s.id)
	var cs := Content.list("couriers"); cs.sort_custom(func(a, b) -> bool: return a.min_reputation < b.min_reputation)
	for d: CourierDef in cs:
		if d.id in mine: continue
		var ok: bool = c.reputation >= d.min_reputation; var b := UiKit.button(Economy.fmt(d.fee) if ok else "Rep. %d" % d.min_reputation, func() -> void: if Business.hire(d.id): Audio.play("confirmar"); again(), Pal.TURQUESA, "", 46); b.disabled = not ok or not Economy.can(d.fee) or c.staff.size() >= L.slots
		items.append(UiKit.card(UiKit.row([UiKit.badge("casco", Pal.MARINO, 46), UiKit.grow(UiKit.col([UiKit.label(d.name, 19, Pal.CREMA, true), UiKit.label("%s Rapidez %d, cuidado %d, salario %s/día." % [d.bio, d.speed, d.care, Economy.fmt(d.salary)], 15, Color("b9cfdc"), false, true)], 0)), b]), Color("1c4260"), 9))
	if not c.log.is_empty():
		items.append(UiKit.label("Cierres de caja", 18, Pal.SOL, true)); for x in c.log: items.append(UiKit.label("Día %d: entró %s, salió %s, %d entregas, neto %s" % [x.day, Economy.fmt(int(x["in"])), Economy.fmt(int(x["out"])), int(x.n), Economy.fmt(int(x["in"]) - int(x["out"]))], 16, Color("b9cfdc")))
	_list(items)

func _perfil() -> void:
	var items := [UiKit.card(UiKit.row([UiKit.badge("casco", Pal.CORAL, 64), UiKit.grow(UiKit.col([UiKit.label("%s · nivel %d" % [State.player_name, State.level], 24, Pal.CREMA, true), UiKit.bar(State.xp, Progression.need(State.level), Pal.SOL), UiKit.label("%d de %d XP" % [State.xp, Progression.need(State.level)], 15, Color("b9cfdc"))], 4)), UiKit.gap(10), UiKit.grow(UiKit.col([UiKit.label("Reputación %d" % int(State.reputation), 20, Pal.CREMA, true), UiKit.bar(State.reputation, 100, Pal.TURQUESA), UiKit.label("Sube el pago de cada pedido", 15, Color("b9cfdc"))], 4), 0.7)]))]
	items.append(UiKit.label("Habilidades · puntos libres: %d" % State.skill_points, 18, Pal.SOL, true)); var g := GridContainer.new(); g.columns = 2; g.add_theme_constant_override("h_separation", 10); g.add_theme_constant_override("v_separation", 10)
	for s: SkillDef in Content.list("skills"):
		var r := int(State.skills.get(s.id, 0)); var b := UiKit.button("Subir" if r < s.max_rank else "Máx.", func() -> void: if Progression.learn(s.id): Audio.play("nivel"); again(), Pal.TURQUESA, "", 44); b.disabled = State.skill_points <= 0 or r >= s.max_rank
		var dots := []; for i in s.max_rank: dots.append(UiKit.pic("estrella", 17, Pal.SOL if i < r else Color("35546b")))
		g.add_child(UiKit.card(UiKit.row([UiKit.badge(s.icon, Pal.MARINO, 44), UiKit.grow(UiKit.col([UiKit.row([UiKit.label(s.name, 17, Pal.CREMA, true)] + dots, 4), UiKit.label(s.desc, 14, Color("b9cfdc"), false, true)], 0)), b], 10), Color("1c4260"), 9))
	items.append(g); items.append(UiKit.label("Logros %d de %d · dominó %d/28 · atajos %d/%d" % [State.achievements.size(), Content.list("achievements").size(), State.dominoes.size(), State.alleys.size(), CityLayout.ALLEYS.size() + 1], 18, Pal.SOL, true))
	for a: AchievementDef in Content.list("achievements"):
		var ok: bool = a.id in State.achievements; items.append(UiKit.card(UiKit.row([UiKit.pic("trofeo", 30, Pal.SOL if ok else Color("4a6a80")), UiKit.grow(UiKit.label("%s. %s" % [a.name, a.desc], 17)), UiKit.label("Listo" if ok else "%d/%d" % [int(State.metric(a.metric)), a.target], 17, Pal.VERDE.lightened(0.3) if ok else Color("b9cfdc"), true)]), Color("1c4260"), 7))
	_list(items)
