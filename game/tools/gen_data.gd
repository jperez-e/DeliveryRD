extends SceneTree
## Semilla del contenido. Escribe los .tres de data/. Después de generarlos, los .tres son la fuente:
## se editan en el inspector. Volver a ejecutar esto los sobrescribe.
func put(dir: String, r: Resource, vals: Dictionary) -> void:
	for k in vals:
		if not k in r: push_error("campo inexistente %s en %s" % [k, dir]); continue
		r.set(k, vals[k])
	DirAccess.make_dir_recursive_absolute("res://data/" + dir)
	var e := ResourceSaver.save(r, "res://data/%s/%s.tres" % [dir, vals.id])
	if e != OK: push_error("no se pudo guardar " + vals.id)

func _init() -> void:
	var C := func(h: String) -> Color: return Color(h)
	# --- Vehículos
	for d in [
		{"id": "guaraguao", "name": "Guaraguao 110", "desc": "La guerrera del barrio: noble, gastadora de nada y fácil de llevar.", "style": "urbana", "price": 6500, "level": 1, "top_speed": 17.0, "accel": 6.6, "brake": 14.0, "handling": 1.05, "grip": 1.0, "stability": 1.0, "capacity": 2, "fuel_use": 0.9, "durability": 1.0, "upkeep": 50, "paint": C.call("e23d3d"), "engine_pitch": 1.0},
		{"id": "mula", "name": "Mula 150 Carga", "desc": "Parrilla ancha y suspensión de camión. Lleva cuatro bultos sin pestañear.", "style": "carga", "price": 19500, "level": 3, "top_speed": 16.0, "accel": 5.4, "brake": 13.0, "handling": 0.86, "grip": 1.08, "stability": 1.5, "capacity": 4, "fuel_use": 1.25, "durability": 1.4, "upkeep": 85, "paint": C.call("2f86c9"), "engine_pitch": 0.8},
		{"id": "relampago", "name": "Relámpago 250", "desc": "Sale disparada y dobla fino, pero no perdona al que se duerme.", "style": "deportiva", "price": 38000, "level": 5, "top_speed": 26.0, "accel": 10.5, "brake": 17.0, "handling": 1.12, "grip": 1.12, "stability": 0.72, "capacity": 1, "fuel_use": 1.7, "durability": 0.85, "upkeep": 140, "paint": C.call("ffb21e"), "engine_pitch": 1.35},
	]: put("vehicles", VehicleDef.new(), d)
	# --- Comercios
	var S := func(id, nm, kind, owner, cell, side, along, width, col, acc, h0, h1, ords, lvl) -> void:
		put("shops", ShopDef.new(), {"id": id, "name": nm, "kind": kind, "owner_name": owner, "cell": cell, "side": side, "along": along, "width": width, "color": Color(col), "accent": Color(acc), "open_from": h0, "open_to": h1, "orders": PackedStringArray(ords), "min_level": lvl})
	S.call("colmado_esperanza", "Colmado La Esperanza", "colmado", "Doña Tatica", Vector2i(2, 4), "w", 0.3, 15.0, "ffd23f", "e23d3d", 6.5, 25.0, ["colmado", "supermercado"], 1)
	S.call("caldero_feliz", "Comedor El Caldero Feliz", "comida", "Chef Modesto", Vector2i(3, 3), "s", 0.35, 15.0, "ff7f50", "fff3dc", 7.0, 23.0, ["comida"], 1)
	S.call("farmacia_caoba", "Farmacia Santa Caoba", "farmacia", "Lic. Nereida", Vector2i(2, 5), "n", 0.55, 14.0, "f5fbf7", "1fa971", 7.0, 26.0, ["medicamentos"], 1)
	S.call("dulce_mambo", "Repostería Dulce Mambo", "comida", "Yokasta", Vector2i(1, 5), "e", 0.4, 13.0, "f7a6c1", "8a3d6b", 7.0, 20.0, ["comida", "especial"], 2)
	S.call("lapicito", "Papelería El Lapicito", "papeleria", "Profe Danilo", Vector2i(3, 2), "s", 0.3, 13.0, "7fc4f0", "f0b52e", 8.0, 19.0, ["documentos", "paquete"], 1)
	S.call("flor_mayagua", "Floristería Mayagua", "flores", "Altagracia", Vector2i(2, 3), "s", 0.8, 13.0, "b6dd7a", "d63f7f", 8.0, 20.0, ["flores"], 2)
	S.call("taller_tornillo", "Taller El Tornillo Loco", "taller", "Yeison", Vector2i(1, 3), "s", 0.75, 17.0, "3a4550", "ff9a2e", 0.0, 24.0, [], 1)
	S.call("bomba_chispa", "Bomba La Chispa", "bomba", "Ramoncito", Vector2i(3, 4), "w", 0.75, 24.0, "14b8a6", "ffffff", 0.0, 24.0, [], 1)
	S.call("local_empresa", "Local Delivery RD", "empresa", "Tú", Vector2i(3, 5), "n", 0.5, 16.0, "143350", "ffc531", 0.0, 24.0, [], 1)
	S.call("don_kiki", "Pica Pollo Don Kikí", "comida", "Don Kikí", Vector2i(5, 3), "s", 0.4, 15.0, "e23d3d", "ffd23f", 10.0, 26.0, ["comida"], 3)
	S.call("gran_saco", "Supermercado El Gran Saco", "super", "Sra. Batista", Vector2i(7, 5), "n", 0.5, 30.0, "35b05a", "fff3dc", 7.0, 22.0, ["supermercado", "colmado"], 3)
	S.call("electro_yagua", "Electro Yagua", "tecnologia", "Ing. Luna", Vector2i(6, 3), "s", 0.3, 16.0, "2f4b8f", "4de0d0", 9.0, 21.0, ["tecnologia", "paquete"], 3)
	S.call("torre_caoba", "Torre Caoba", "oficina", "Lcda. Peralta", Vector2i(7, 4), "n", 0.5, 24.0, "b9cfd8", "143350", 8.0, 19.0, ["documentos", "empresarial"], 4)
	S.call("bomba_centro", "Bomba La Chispa II", "bomba", "Ramoncito", Vector2i(8, 6), "w", 0.5, 24.0, "14b8a6", "ffffff", 0.0, 24.0, [], 3)
	S.call("hotel_brisa", "Hotel Brisa Coral", "hotel", "Concierge Félix", Vector2i(1, 7), "s", 0.5, 30.0, "ffe3d0", "ff5d4d", 6.0, 26.0, ["especial", "paquete", "flores"], 5)
	S.call("jaiba_azul", "Marisquería La Jaiba Azul", "comida", "Capitán Beto", Vector2i(5, 7), "s", 0.4, 18.0, "3fa7d6", "fff3dc", 11.0, 26.0, ["comida"], 5)
	S.call("almacenes_puerto", "Almacenes Puerto Caoba", "almacen", "Don Silverio", Vector2i(1, 0), "s", 0.4, 38.0, "c96f3b", "ffd23f", 6.0, 21.0, ["empresarial", "paquete", "tecnologia"], 6)
	S.call("cafe_monte", "Café Monte Adentro", "almacen", "Mercedes", Vector2i(2, 1), "n", 0.4, 36.0, "7a4a2e", "f4e285", 6.0, 20.0, ["empresarial", "colmado"], 6)
	S.call("plaza_altamira", "Plaza Altamira", "super", "Gerente Rosario", Vector2i(7, 1), "n", 0.3, 46.0, "f3e3b3", "14b8a6", 9.0, 23.0, ["tecnologia", "supermercado", "especial"], 8)
	S.call("boutique_nube", "Boutique Nube", "flores", "Isaura", Vector2i(6, 0), "s", 0.5, 16.0, "f0e6ff", "a06cd5", 9.0, 21.0, ["flores", "paquete", "especial"], 8)
	# --- Diez tipos de pedido
	var P := func(a: Array) -> PackedStringArray: return PackedStringArray(a)
	for d in [
		{"id": "comida", "name": "Comida preparada", "icon": "comida", "color": C.call("ff7f50"), "base_pay": 95, "pay_per_100m": 36.0, "speed_expected": 8.4, "slack": 26.0, "fragility": 0.35, "xp": 32, "items": P.call(["bandera completa", "pastelitos calientes", "mofongo", "sancocho para tres", "bizcocho de dos pisos", "yaniqueques"]), "lines": P.call(["¡Llegó caliente todavía!", "Se me hacía la boca agua.", "Eso huele a gloria."])},
		{"id": "colmado", "name": "Pedido de colmado", "icon": "colmado", "color": C.call("ffd23f"), "base_pay": 85, "pay_per_100m": 34.0, "speed_expected": 7.6, "slack": 30.0, "fragility": 0.2, "xp": 28, "items": P.call(["plátanos y salami", "una funda de hielo", "arroz y habichuelas", "pan de agua", "café y azúcar"]), "lines": P.call(["¡Justo a tiempo pa' la cena!", "Quédate con el menudo.", "Dile a Tatica que me lo apunte."])},
		{"id": "medicamentos", "name": "Medicamentos", "icon": "medicina", "color": C.call("1fa971"), "base_pay": 130, "pay_per_100m": 42.0, "speed_expected": 9.2, "slack": 22.0, "fragility": 0.25, "xp": 38, "items": P.call(["una receta", "vitaminas", "jarabe para la tos", "un botiquín"]), "lines": P.call(["Me salvaste la noche.", "Mil gracias, de corazón.", "Mi abuela te manda bendiciones."])},
		{"id": "documentos", "name": "Documentos", "icon": "documento", "color": C.call("7fc4f0"), "base_pay": 110, "pay_per_100m": 40.0, "speed_expected": 9.0, "slack": 24.0, "fragility": 0.05, "xp": 34, "hour_from": 8.0, "hour_to": 19.0, "items": P.call(["un acta notarial", "planos", "exámenes corregidos", "un contrato"]), "lines": P.call(["Sin una arruga. Perfecto.", "Llegó antes del cierre.", "Eso es seriedad."])},
		{"id": "paquete", "name": "Paquete pequeño", "icon": "paquete", "color": C.call("c98f56"), "base_pay": 100, "pay_per_100m": 36.0, "speed_expected": 8.0, "slack": 28.0, "fragility": 0.25, "xp": 30, "items": P.call(["unos tenis nuevos", "una encomienda", "repuestos", "un regalo envuelto"]), "lines": P.call(["¡Ya era hora de estrenar!", "Ni un golpe tiene.", "Gracias, campeón."])},
		{"id": "supermercado", "name": "Compra del súper", "icon": "super", "color": C.call("35b05a"), "base_pay": 150, "pay_per_100m": 40.0, "speed_expected": 7.2, "slack": 34.0, "fragility": 0.3, "weight": 2, "xp": 40, "min_level": 2, "items": P.call(["la compra de la semana", "tres fundas y un galón de agua", "huevos y vegetales"]), "lines": P.call(["¡Ni un huevo roto!", "Ponlo ahí en la galería.", "Con esto comemos el mes."])},
		{"id": "tecnologia", "name": "Producto tecnológico", "icon": "tecno", "color": C.call("4d7fe0"), "base_pay": 210, "pay_per_100m": 48.0, "speed_expected": 7.6, "slack": 30.0, "fragility": 0.7, "xp": 55, "min_level": 3, "items": P.call(["una laptop", "un televisor", "una consola retro", "audífonos de estudio"]), "lines": P.call(["Prendió a la primera.", "Con ese cuidado, te recomiendo.", "La caja está intacta."])},
		{"id": "flores", "name": "Flores", "icon": "flor", "color": C.call("e05592"), "base_pay": 140, "pay_per_100m": 42.0, "speed_expected": 7.8, "slack": 28.0, "fragility": 0.6, "xp": 44, "min_level": 2, "hour_from": 7.0, "hour_to": 21.0, "items": P.call(["un ramo de girasoles", "rosas del aniversario", "orquídeas", "una corona de cayenas"]), "lines": P.call(["¡Ay, qué detalle!", "Están fresquecitas.", "Se va a poner a llorar."])},
		{"id": "empresarial", "name": "Pedido empresarial", "icon": "oficina", "color": C.call("8f9fb0"), "base_pay": 290, "pay_per_100m": 50.0, "speed_expected": 7.6, "slack": 36.0, "fragility": 0.3, "weight": 3, "xp": 70, "min_level": 4, "hour_from": 7.0, "hour_to": 20.0, "items": P.call(["material de oficina", "muestras de café", "cajas de inventario"]), "lines": P.call(["Firmado y sellado.", "Contamos contigo la próxima.", "Puntualidad de empresa grande."])},
		{"id": "especial", "name": "Encargo especial", "icon": "estrella", "color": C.call("ffc531"), "base_pay": 340, "pay_per_100m": 58.0, "speed_expected": 8.8, "slack": 24.0, "fragility": 0.8, "xp": 85, "min_level": 4, "items": P.call(["un bizcocho de boda", "una güira firmada", "un trofeo de pelota", "una lámpara de vitral"]), "lines": P.call(["¡Eres un artista del motor!", "Pensé que era imposible.", "Te ganaste mi confianza."])},
	]: put("orders", OrderDef.new(), d)
	# --- Mejoras
	for d in [
		{"id": "motor", "name": "Motor", "desc": "Más velocidad y salida", "icon": "motor", "costs": PackedInt32Array([900, 2900, 7200]), "mult": {"top_speed": 0.06, "accel": 0.1}},
		{"id": "frenos", "name": "Frenos", "desc": "Se detiene en menos metros", "icon": "freno", "costs": PackedInt32Array([650, 1900, 4600]), "mult": {"brake": 0.14}},
		{"id": "neumaticos", "name": "Neumáticos", "desc": "Más agarre, también mojado", "icon": "goma", "costs": PackedInt32Array([700, 2100, 5200]), "mult": {"grip": 0.09, "handling": 0.05}},
		{"id": "suspension", "name": "Suspensión", "desc": "Cuida la carga y aguanta golpes", "icon": "resorte", "costs": PackedInt32Array([750, 2200, 5400]), "mult": {"stability": 0.18, "cushion": 0.22}},
		{"id": "carga", "name": "Parrilla de carga", "desc": "Un bulto más por nivel", "icon": "paquete", "costs": PackedInt32Array([1200, 4200]), "add": {"capacity": 1}},
		{"id": "eficiencia", "name": "Carburador fino", "desc": "Gasta menos combustible", "icon": "gota", "costs": PackedInt32Array([600, 1700, 4000]), "mult": {"fuel_use": -0.14}},
		{"id": "durabilidad", "name": "Chasis reforzado", "desc": "Se desgasta menos", "icon": "escudo", "costs": PackedInt32Array([700, 2000, 4800]), "mult": {"durability": 0.25}},
	]: put("upgrades", UpgradeDef.new(), d)
	# --- Habilidades
	for d in [
		{"id": "conduccion", "name": "Conducción", "desc": "+4 % de maniobra y menos caídas", "icon": "timon", "per_rank": {"handling": 0.04, "stability": 0.1}},
		{"id": "combustible", "name": "Pie liviano", "desc": "-8 % de consumo", "icon": "gota", "per_rank": {"fuel_use": -0.08}},
		{"id": "tiempo", "name": "Gestión del tiempo", "desc": "+7 % de tiempo por pedido", "icon": "reloj", "per_rank": {"time": 0.07}},
		{"id": "delicado", "name": "Manos de seda", "desc": "-15 % de daño a la carga", "icon": "copa", "per_rank": {"cushion": 0.15}},
		{"id": "negociacion", "name": "Labia", "desc": "+6 % de pago", "icon": "dinero", "per_rank": {"pay": 0.06}},
		{"id": "logistica", "name": "Logística", "desc": "+1 pedido visible y mejor pago en ruta múltiple", "icon": "mapa", "per_rank": {"offers": 1, "multi": 0.08}},
		{"id": "administracion", "name": "Administración", "desc": "+8 % de ingresos de tu empresa", "icon": "oficina", "per_rank": {"business": 0.08}},
	]: put("skills", SkillDef.new(), d)
	# --- Historia
	var i := 0
	for d in [
		["El primer mandado", "Arranca el motor", "Doña Tatica", "Mijo, ¿tú eres el del motor? Ven al colmado y llévame un pedido. Si lo haces bien, te recomiendo con medio barrio.", "Haz tu primera entrega", "deliveries", 1, true, 300, 40, ""],
		["El primer mandado", "Calentando gomas", "Doña Tatica", "¡Llegó enterito! Ya le hablé de ti a Modesto y a Nereida. Dale, que hay hambre y hay gripe.", "Completa 3 entregas", "deliveries", 3, true, 450, 60, ""],
		["El primer mandado", "La mano de Yeison", "Yeison", "Klk. Ese motor suena a tos. Pásate por El Tornillo Loco y ponle algo decente.", "Compra una mejora en el taller", "upgrades", 1, false, 400, 60, ""],
		["Nombre en el barrio", "Todo tipo de bulto", "Lic. Nereida", "No todo es comida, también hay medicinas y papeles. Enséñame que sirves para todo.", "Entrega 3 tipos de pedido distintos", "types_done", 3, false, 700, 80, "casco_turquesa"],
		["Nombre en el barrio", "Cruzar el río", "Chef Modesto", "Del otro lado del puente se mueve el dinero de verdad. Saca tu permiso del Centro desde el mapa del teléfono.", "Desbloquea el Centro", "sectors", 2, false, 900, 90, ""],
		["Nombre en el barrio", "Con guante de seda", "Yokasta", "Mis bizcochos no aguantan un hoyo. Demuéstrame que puedes llevar algo sin un rasguño.", "Logra 4 entregas perfectas", "perfect", 4, true, 1100, 120, "uniforme_mango"],
		["La ciudad grande", "Dos pájaros de un tiro", "Don Kikí", "El que lleva un solo pollo a la vez se hace viejo. Monta varios pedidos y organiza tu ruta.", "Completa 3 rutas múltiples", "multi_routes", 3, true, 1300, 140, ""],
		["La ciudad grande", "Llueva, truene o relampaguee", "Ing. Luna", "Cuando llueve, todos se guardan. Ahí es que se hace el nombre.", "Entrega 3 pedidos con lluvia", "rain", 3, false, 1400, 140, "mochila_noche"],
		["La ciudad grande", "Estrella del barrio", "Doña Tatica", "Ya la gente pregunta por ti por tu nombre. Sigue así, que la reputación abre puertas.", "Llega a 60 de reputación", "reputation", 60, false, 1600, 160, ""],
		["Dueño de tu ruta", "Un letrero con tu nombre", "Yeison", "Mira ese local vacío frente a la Calle El Tamarindo. ¿Y si montas lo tuyo?", "Funda tu empresa", "company", 1, false, 2500, 200, ""],
		["Dueño de tu ruta", "La primera nómina", "Lcda. Peralta", "Una empresa de una sola persona es un trabajo con logo. Contrata a alguien de confianza.", "Contrata 2 repartidores", "couriers", 2, false, 2500, 200, "caja_dorada"],
		["Dueño de tu ruta", "Palabra de contrato", "Lcda. Peralta", "Firma con un cliente fijo y cumple. Eso vale más que cien volantes.", "Cumple 2 contratos", "contracts", 2, false, 3500, 260, ""],
		["Puerto Caoba entero", "Brisa y salitre", "Concierge Félix", "Los huéspedes del Malecón pagan bien y se quejan mejor. ¿Te atreves?", "Haz 5 entregas en el Malecón", "sector_malecon", 5, false, 3500, 280, ""],
		["Puerto Caoba entero", "Músculo industrial", "Don Silverio", "Aquí las cajas pesan. Trae la Mula o tráete valor.", "Entrega 5 pedidos empresariales", "type_empresarial", 5, false, 4500, 320, "diseno_llamas"],
		["Puerto Caoba entero", "Lo que esconde la ciudad", "Profe Danilo", "Dicen que alguien regó un juego de dominó completo por toda la ciudad. Consígueme catorce fichas.", "Encuentra 14 fichas de dominó", "dominoes", 14, false, 4000, 320, ""],
		["Puerto Caoba entero", "Cada entrega cuenta", "Doña Tatica", "Empezaste con un motor prestado de suerte. Mira ahora. Ponle cinco motores a esa empresa y que se oiga en todo el puerto.", "Ten 5 repartidores trabajando", "couriers", 5, false, 15000, 800, "casco_oro"],
	]:
		i += 1
		put("missions", MissionDef.new(), {"id": "m%02d" % i, "order": i, "chapter": d[0], "title": d[1], "from": d[2], "message": d[3], "goal": d[4], "metric": d[5], "target": d[6], "since_start": d[7], "reward_money": d[8], "reward_xp": d[9], "reward_item": d[10]})
	# --- Eventos
	for d in [
		{"id": "aguacero", "name": "Aguacero", "message": "Se cayó el cielo. Pagan 25 % más, pero la calle resbala.", "icon": "lluvia", "weight": 3.0, "minutes": 110.0, "effect": {"rain": 1.0, "pay": 0.25}},
		{"id": "tapon", "name": "Tapón", "message": "Hora pico: el doble de carros en la calle. Busca los callejones.", "icon": "trafico", "weight": 2.0, "minutes": 100.0, "hour_from": 7.0, "hour_to": 19.0, "effect": {"traffic": 1.6, "time": 0.15}},
		{"id": "calle_cerrada", "name": "Calle cerrada", "message": "Están arreglando una tubería. Hay un tramo cerrado y la ruta cambió.", "icon": "cono", "weight": 2.0, "minutes": 180.0, "effect": {"close_edge": true}},
		{"id": "demanda", "name": "Cocina a full", "message": "%s está lleno: paga 40 % más por cada entrega.", "icon": "comida", "weight": 3.0, "minutes": 100.0, "effect": {"shop_boost": 0.4}},
		{"id": "urgente", "name": "Pedido urgente", "message": "Entró un encargo urgente. Poco tiempo y muy buena paga.", "icon": "reloj", "weight": 3.0, "minutes": 40.0, "min_level": 2, "effect": {"urgent": true}},
		{"id": "patronales", "name": "Fiestas patronales", "message": "¡Hay fiesta en el parque! Luces, música y propinas dobles por el barrio.", "icon": "fiesta", "weight": 1.2, "minutes": 240.0, "min_level": 2, "hour_from": 15.0, "hour_to": 21.0, "effect": {"party": true, "tips": 1.0}},
		{"id": "solidaridad", "name": "Jornada comunitaria", "message": "El barrio recoge medicinas. Los medicamentos dan el doble de reputación.", "icon": "medicina", "weight": 1.0, "minutes": 200.0, "hour_from": 8.0, "hour_to": 17.0, "effect": {"rep_type": "medicamentos"}},
		{"id": "bomba_barata", "name": "Bajó el combustible", "message": "Ramoncito amaneció de buenas: combustible a mitad de precio.", "icon": "gota", "weight": 1.5, "minutes": 200.0, "effect": {"fuel": 0.5}},
	]: put("events", EventDef.new(), d)
	# --- Cosméticos
	var K := func(id, nm, slot, price, lvl, c1, c2 = "ffffff", shape = "") -> void:
		put("cosmetics", CosmeticDef.new(), {"id": id, "name": nm, "slot": slot, "price": price, "level": lvl, "color": Color(c1), "color2": Color(c2), "shape": shape})
	K.call("pintura_fabrica", "De fábrica", "pintura", 0, 1, "ffffff"); K.call("pintura_coral", "Coral", "pintura", 350, 1, "ff5d4d"); K.call("pintura_turquesa", "Turquesa", "pintura", 350, 1, "14b8a6")
	K.call("pintura_mango", "Mango", "pintura", 450, 2, "ff9a2e"); K.call("pintura_cana", "Verde caña", "pintura", 450, 2, "7ac74f"); K.call("pintura_noche", "Noche", "pintura", 900, 4, "22304a"); K.call("pintura_perla", "Perla", "pintura", 1200, 5, "f6f0e6"); K.call("pintura_oro", "Oro viejo", "pintura", 4000, 8, "d9a520")
	K.call("casco_blanco", "Casco blanco", "casco", 0, 1, "f4f4f0", "2a2f36"); K.call("casco_rojo", "Casco rojo", "casco", 300, 1, "e23d3d", "2a2f36"); K.call("casco_turquesa", "Casco turquesa", "casco", 500, 2, "14b8a6", "ffc531", "franja"); K.call("casco_mango", "Casco mango", "casco", 700, 3, "ff9a2e", "ffffff", "franja"); K.call("casco_oro", "Casco dorado", "casco", 9000, 9, "e8b923", "7a4a12", "cresta")
	K.call("uniforme_azul", "Polo azul", "uniforme", 0, 1, "2f6fb5", "30435c"); K.call("uniforme_mango", "Uniforme mango", "uniforme", 600, 2, "ff9a2e", "2a3a4d"); K.call("uniforme_caoba", "Uniforme caoba", "uniforme", 900, 3, "a34a3a", "f0dcb8"); K.call("uniforme_turquesa", "Uniforme turquesa", "uniforme", 1200, 4, "14b8a6", "f4f4f0"); K.call("uniforme_noche", "Chaqueta noche", "uniforme", 2400, 6, "23272b", "ffc531")
	K.call("mochila_basica", "Mochila roja", "mochila", 0, 1, "d8433b", "ffffff"); K.call("mochila_sol", "Mochila sol", "mochila", 500, 2, "ffc531", "143350"); K.call("mochila_noche", "Mochila reflectiva", "mochila", 900, 3, "22304a", "b8ff5e"); K.call("mochila_flores", "Mochila cayena", "mochila", 1500, 5, "e05592", "ffe08a")
	K.call("caja_azul", "Caja azul", "caja", 0, 1, "2f6fb5", "ffffff"); K.call("caja_coral", "Caja coral", "caja", 550, 2, "ff5d4d", "fff3dc"); K.call("caja_verde", "Caja palma", "caja", 900, 4, "35b05a", "ffd23f"); K.call("caja_dorada", "Caja dorada", "caja", 3500, 7, "e8b923", "143350")
	K.call("diseno_liso", "Liso", "diseno", 0, 1, "ffffff"); K.call("diseno_franja", "Franja", "diseno", 400, 2, "fff3dc", "ffffff", "franja"); K.call("diseno_doble", "Doble raya", "diseno", 700, 3, "143350", "ffffff", "doble"); K.call("diseno_llamas", "Llamas", "diseno", 2500, 6, "ffd23f", "ff5d4d", "llamas")
	# --- Contratos
	for d in [
		{"id": "k_colmado", "client": "Red de colmados La Esperanza", "desc": "Mandados diarios del barrio.", "order_types": P.call(["colmado", "comida"]), "amount": 8, "days": 2, "pay": 2600, "penalty": 300, "min_reputation": 0, "sector": "barrio"},
		{"id": "k_farmacia", "client": "Farmacia Santa Caoba", "desc": "Recetas a domicilio, sin fallar.", "order_types": P.call(["medicamentos"]), "amount": 5, "days": 2, "pay": 3000, "penalty": 400, "min_reputation": 10, "sector": "barrio"},
		{"id": "k_oficina", "client": "Torre Caoba", "desc": "Mensajería de oficinas.", "order_types": P.call(["documentos", "paquete"]), "amount": 9, "days": 2, "pay": 4600, "penalty": 600, "min_reputation": 20, "sector": "centro"},
		{"id": "k_super", "client": "El Gran Saco", "desc": "Compras para la casa.", "order_types": P.call(["supermercado", "colmado"]), "amount": 10, "days": 3, "pay": 6000, "penalty": 700, "min_reputation": 30, "sector": "centro"},
		{"id": "k_hotel", "client": "Hotel Brisa Coral", "desc": "Antojos de los huéspedes.", "order_types": P.call(["comida", "especial", "flores"]), "amount": 10, "days": 2, "pay": 8200, "penalty": 900, "min_reputation": 40, "sector": "malecon"},
		{"id": "k_cafe", "client": "Café Monte Adentro", "desc": "Muestras para toda la ciudad.", "order_types": P.call(["empresarial", "paquete"]), "amount": 12, "days": 3, "pay": 11500, "penalty": 1200, "min_reputation": 55, "sector": "industrial"},
		{"id": "k_plaza", "client": "Plaza Altamira", "desc": "Entregas premium en Altos.", "order_types": P.call(["tecnologia", "especial", "flores"]), "amount": 12, "days": 3, "pay": 15000, "penalty": 1500, "min_reputation": 70, "sector": "altos"},
	]: put("contracts", ContractDef.new(), d)
	# --- Repartidores
	for d in [
		{"id": "wander", "name": "Wander", "bio": "Se sabe cada callejón del barrio.", "speed": 3, "care": 2, "salary": 380, "fee": 500},
		{"id": "luisa", "name": "Luisa Fernanda", "bio": "Nunca ha roto un huevo.", "speed": 2, "care": 5, "salary": 440, "fee": 800},
		{"id": "chichi", "name": "Chichí", "bio": "Rápido, simpático y un chin despistado.", "speed": 4, "care": 2, "salary": 460, "fee": 900},
		{"id": "amparo", "name": "Amparo", "bio": "Veinte años de cartera la respaldan.", "speed": 3, "care": 4, "salary": 540, "fee": 1400, "min_reputation": 15},
		{"id": "robinson", "name": "Robinson", "bio": "Fue mensajero de un banco. Puntual como reloj.", "speed": 4, "care": 4, "salary": 680, "fee": 2200, "min_reputation": 30},
		{"id": "yudelka", "name": "Yudelka", "bio": "Campeona de motocross retirada.", "speed": 5, "care": 3, "salary": 760, "fee": 3000, "min_reputation": 45},
		{"id": "don_pablo", "name": "Don Pablo", "bio": "Lento pero seguro. Los clientes lo adoran.", "speed": 2, "care": 5, "salary": 480, "fee": 1200, "min_reputation": 20},
		{"id": "mayimbe", "name": "La Mayimba", "bio": "Una leyenda de las entregas en Puerto Caoba.", "speed": 5, "care": 5, "salary": 1050, "fee": 6000, "min_reputation": 65},
	]: put("couriers", CourierDef.new(), d)
	# --- Logros
	for d in [["primera", "Primer mandado", "Completa una entrega", "deliveries", 1, 200], ["veinticinco", "Conocido del barrio", "Completa 25 entregas", "deliveries", 25, 1500], ["cien", "Centenario", "Completa 100 entregas", "deliveries", 100, 6000],
		["perfectas10", "Pulso firme", "10 entregas perfectas", "perfect", 10, 1200], ["perfectas50", "Mano santa", "50 entregas perfectas", "perfect", 50, 5000], ["racha5", "En racha", "5 entregas seguidas sin fallar ni golpear", "best_streak", 5, 1000], ["racha15", "Imparable", "Racha de 15", "best_streak", 15, 4000],
		["tipos10", "Lleva de todo", "Entrega los 10 tipos de pedido", "types_done", 10, 3000], ["lluvia10", "Pato de asfalto", "10 entregas con lluvia", "rain", 10, 2000], ["noche20", "Lechuza", "20 entregas de noche", "night", 20, 2500],
		["dinero", "Primeros cien mil", "Gana RD$100,000 en total", "money_earned", 100000, 5000], ["garaje3", "Coleccionista", "Ten las tres motos", "vehicles", 3, 3000], ["domino7", "Mano de dominó", "Encuentra 7 fichas", "dominoes", 7, 1000], ["domino28", "¡Capicúa!", "Encuentra las 28 fichas", "dominoes", 28, 10000],
		["callejones", "Rata de callejón", "Descubre 8 callejones", "alleys", 8, 1500], ["saltos", "Motor con alas", "Salta las 6 rampas", "ramps", 6, 2000], ["vecino", "Todo Puerto Caoba", "Desbloquea los 5 sectores", "sectors", 5, 5000], ["semaforos", "Ciudadano ejemplar", "Respeta 40 semáforos en rojo", "red_stops", 40, 2000]]:
		put("achievements", AchievementDef.new(), {"id": d[0], "name": d[1], "desc": d[2], "metric": d[3], "target": d[4], "reward": d[5]})
	# --- Desafíos
	for d in [
		{"id": "precision", "name": "Bizcocho de tres pisos", "desc": "Tres entregas delicadísimas. Al segundo golpe, se acabó.", "vehicle": "guaraguao", "sector": "barrio", "order_type": "especial", "seconds": 260.0, "deliveries": 3, "max_hits": 1, "medals": PackedInt32Array([0, 40, 80])},
		{"id": "eficiencia", "name": "Con lo que queda", "desc": "Cuatro entregas con un cuarto de tanque. Planifica y no aceleres de más.", "vehicle": "guaraguao", "sector": "barrio", "order_type": "colmado", "seconds": 330.0, "deliveries": 4, "fuel": 24.0, "medals": PackedInt32Array([0, 50, 100])},
		{"id": "planificacion", "name": "Cuatro bultos, una ruta", "desc": "Cuatro pedidos a la vez en la Mula. El orden lo decides tú.", "vehicle": "mula", "sector": "barrio", "order_type": "paquete", "seconds": 300.0, "deliveries": 4, "multi": 4, "medals": PackedInt32Array([0, 45, 90])},
		{"id": "relampago", "name": "Rayo en el Centro", "desc": "Cuatro entregas exprés con la Relámpago por las avenidas.", "vehicle": "relampago", "sector": "centro", "order_type": "documentos", "seconds": 280.0, "deliveries": 4, "medals": PackedInt32Array([0, 45, 90])},
	]: put("challenges", ChallengeDef.new(), d)
	print("contenido generado")
	quit()
