extends Node
## Estado de la partida. Es la única fuente de verdad y lo único que se guarda.
const VERSION := 2
const MIN_PER_SEC := 1.5   ## minutos de juego por segundo real: un día dura 16 minutos

var active := false
var mode := "historia"     ## historia, rapida, desafio
var player_name := "Repartidor"
var money := 2500
var xp := 0
var level := 1
var skill_points := 0
var skills := {}
var garage := {}
var current := "guaraguao"
var owned_items: Array = []
var gear := {}
var reputation := 10.0
var stats := {}
var sectors: Array = ["barrio"]
var alleys: Array = []
var dominoes: Array = []
var ramps: Array = []
var achievements: Array = []
var mission := 0
var mission_base := 0.0
var history: Array = []
var inbox: Array = []
var company := {}
var minute := 510.0
var player_pos := Vector3(-205.0, 0, -22)
var player_yaw := 0.0
var records := {}
var playtime := 0.0
var tutorial := 0

func _init() -> void: reset()

func reset() -> void:
	active = false; mode = "historia"; player_name = "Repartidor"
	money = 2500; xp = 0; level = 1; skill_points = 0; skills = {}
	garage = {}; owned_items = ["pintura_fabrica", "casco_blanco", "uniforme_azul", "mochila_basica", "caja_azul", "diseno_liso"]
	gear = {"casco": "casco_blanco", "uniforme": "uniforme_azul", "mochila": "mochila_basica"}
	reputation = 10.0; stats = {}; sectors = ["barrio"]; alleys = []; dominoes = []; ramps = []; achievements = []
	mission = 0; mission_base = 0.0; history = []; inbox = []; company = {}
	minute = 510.0; player_pos = Vector3(-217.2, 0, -30.0); player_yaw = PI; records = {}; playtime = 0.0; tutorial = 0
	add_vehicle("guaraguao"); current = "guaraguao"

func add_vehicle(id: String) -> void:
	garage[id] = {"up": {}, "condition": 1.0, "fuel": 100.0, "pintura": "pintura_fabrica", "caja": "caja_azul", "diseno": "diseno_liso"}

func hour() -> float: return fposmod(minute / 60.0, 24.0)
func day() -> int: return int(minute / 1440.0) + 1
func is_night() -> bool: return hour() >= 19.0 or hour() < 5.75
func bike() -> Dictionary: return garage[current]
func bike_def() -> VehicleDef: return Content.vehicle(current)

func skill_sum(key: String) -> float:
	var t := 0.0
	for id in skills:
		var d: SkillDef = Content.get_def("skills", id)
		if d and d.per_rank.has(key): t += float(d.per_rank[key]) * int(skills[id])
	return t

## Estadísticas efectivas: base x mejoras x habilidades x desgaste.
func vehicle_stats(id := "", raw := false) -> Dictionary:
	if id == "": id = current
	var d := Content.vehicle(id)
	var s := {"top_speed": d.top_speed, "accel": d.accel, "brake": d.brake, "handling": d.handling, "grip": d.grip, "stability": d.stability, "capacity": d.capacity, "fuel_use": d.fuel_use, "durability": d.durability, "cushion": 1.0}
	var g: Dictionary = garage.get(id, {})
	for u in g.get("up", {}):
		var ud: UpgradeDef = Content.get_def("upgrades", u)
		if ud == null: continue
		var n := int(g.up[u])
		for k in ud.mult: s[k] = s[k] * (1.0 + float(ud.mult[k]) * n)
		for k in ud.add: s[k] = s[k] + ud.add[k] * n
	if raw: return s
	for k in ["handling", "stability", "cushion", "fuel_use"]: s[k] *= 1.0 + skill_sum(k)
	var c := float(g.get("condition", 1.0))
	if c < 0.4: s.top_speed *= 0.72 + 0.7 * c; s.accel *= 0.7 + 0.75 * c
	if float(g.get("fuel", 100.0)) <= 0.0: s.top_speed = 5.5; s.accel *= 0.4
	return s

func look(id := "") -> Dictionary:
	if id == "": id = current
	var g: Dictionary = garage.get(id, {"pintura": "pintura_fabrica", "caja": "caja_azul", "diseno": "diseno_liso"})
	var c := func(i: String) -> CosmeticDef: return Content.get_def("cosmetics", i)
	var p: CosmeticDef = c.call(g.pintura); var ds: CosmeticDef = c.call(g.diseno); var b: CosmeticDef = c.call(g.caja)
	var h: CosmeticDef = c.call(gear.casco); var u: CosmeticDef = c.call(gear.uniforme); var m: CosmeticDef = c.call(gear.mochila)
	return {"paint": Content.vehicle(id).paint if g.pintura == "pintura_fabrica" else p.color, "design": ds.shape, "design_color": ds.color, "design_color2": ds.color2,
		"box": [b.color, b.color2], "helmet": [h.color, h.color2, h.shape], "shirt": [u.color, u.color2], "bag": [m.color, m.color2]}

func add_stat(k: String, n := 1.0) -> void: stats[k] = float(stats.get(k, 0.0)) + n

func metric(k: String) -> float:
	match k:
		"level": return level
		"reputation": return reputation
		"sectors": return sectors.size()
		"vehicles": return garage.size()
		"dominoes": return dominoes.size()
		"alleys": return alleys.size()
		"ramps": return ramps.size()
		"company": return 0.0 if company.is_empty() else 1.0
		"couriers": return 0.0 if company.is_empty() else float(company.staff.size())
		"types_done":
			var n := 0
			for s in stats: if s.begins_with("type_"): n += 1
			return n
	return float(stats.get(k, 0.0))

const FIELDS := ["player_name", "money", "xp", "level", "skill_points", "skills", "garage", "current", "owned_items", "gear", "reputation", "stats", "sectors", "alleys", "dominoes", "ramps", "achievements", "mission", "mission_base", "history", "inbox", "company", "minute", "player_yaw", "records", "playtime", "tutorial"]
const INTS := ["money", "xp", "level", "skill_points", "mission", "tutorial"]

func to_dict() -> Dictionary:
	var d := {"pos": [player_pos.x, player_pos.y, player_pos.z]}
	for f in FIELDS: d[f] = get(f)
	return d.duplicate(true)

func from_dict(d: Dictionary) -> void:
	reset()
	for f in FIELDS:
		if not d.has(f): continue
		var x = d[f]
		if f in INTS: x = int(x)
		if typeof(x) == typeof(get(f)) or (x is float and get(f) is float): set(f, x)
	if d.get("pos") is Array and d.pos.size() == 3: player_pos = Vector3(d.pos[0], d.pos[1], d.pos[2])
	# Descarta referencias a contenido que ya no exista
	for id in garage.keys():
		if Content.vehicle(id) == null: garage.erase(id)
	if garage.is_empty(): add_vehicle("guaraguao")
	if not garage.has(current): current = garage.keys()[0]
	owned_items = owned_items.filter(func(i) -> bool: return Content.get_def("cosmetics", i) != null)
	for s in gear.keys(): if Content.get_def("cosmetics", gear[s]) == null: gear.erase(s)
	gear.merge({"casco": "casco_blanco", "uniforme": "uniforme_azul", "mochila": "mochila_basica"})
