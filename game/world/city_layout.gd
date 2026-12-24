class_name CityLayout
extends RefCounted
## Puerto Caoba como datos puros: calles, cruces, manzanas, solares, alturas y superficies.
## No crea nodos: lo usan por igual el constructor visual, el tráfico, la navegación y las pruebas.

enum Surf { ASFALTO, ACERA, CONCRETO, GRAMA, TIERRA, ARENA, MADERA, AGUA }

const GX := [-360.0, -290.0, -215.0, -150.0, -75.0, 25.0, 100.0, 175.0, 250.0, 325.0]
const GZ := [-400.0, -300.0, -200.0, -130.0, -60.0, 15.0, 90.0, 160.0, 235.0]
const COLS := ["Calle El Limón", "Calle Las Flores", "Av. Los Framboyanes", "Calle La Ceiba", "Calle del Río", "Calle Comercio", "Av. Independientes", "Calle Los Bancos", "Calle Mirador", "Calle La Loma"]
const ROWS := ["Calle Los Almacenes", "Calle Los Pinos", "Av. Circunvalación", "Calle La Guayaba", "Av. Puerto Caoba", "Calle El Tamarindo", "Calle San Rafael", "Calle La Marina", "Av. Malecón"]
const AV_COL := [2, 6]
const AV_ROW := [2, 4, 8]
const BRIDGES := [1, 4, 6, 8]
const FOOTBRIDGE := 5
const RIVER := Vector2(-46, -10)
const SHORE := 288.0
const ACERA_W := 2.6
const BOUNDS := Rect2(-377, -417, 719, 720)
const SECTORS := {
	"barrio": Rect2(-420, -190, 352, 415), "centro": Rect2(-68, -190, 460, 415),
	"malecon": Rect2(-420, 225, 812, 100), "industrial": Rect2(-420, -470, 352, 280), "altos": Rect2(-68, -470, 460, 280)}

## Manzanas especiales: [columna, fila, columnas, filas, tipo]
const MEGA := [
	[0, 0, 2, 1, "naves"], [2, 0, 1, 1, "naves"], [3, 0, 1, 1, "patio"], [0, 1, 1, 1, "naves"], [1, 1, 1, 1, "naves"], [2, 1, 2, 1, "naves"],
	[0, 2, 2, 1, "play"], [2, 2, 1, 1, "casas"], [3, 2, 1, 1, "comercio"],
	[1, 4, 1, 1, "parque"], [3, 3, 1, 1, "comercio"], [2, 4, 1, 1, "comercio"], [2, 5, 1, 1, "comercio"], [1, 5, 1, 1, "comercio"],
	[0, 7, 1, 1, "hotel"], [1, 7, 1, 1, "hotel"], [2, 7, 1, 1, "hotel"], [3, 7, 1, 1, "parque"],
	[5, 2, 1, 1, "edificios"], [6, 2, 1, 1, "edificios"], [7, 2, 2, 1, "edificios"],
	[5, 3, 1, 1, "edificios"], [6, 3, 1, 1, "edificios"], [7, 3, 1, 1, "edificios"], [8, 3, 1, 1, "comercio"],
	[5, 4, 1, 1, "comercio"], [6, 4, 1, 1, "parque"], [7, 4, 1, 1, "edificios"], [8, 4, 1, 1, "edificios"],
	[5, 5, 1, 1, "edificios"], [6, 5, 1, 1, "edificios"], [7, 5, 1, 1, "comercio"], [8, 5, 1, 1, "edificios"],
	[5, 6, 1, 1, "comercio"], [6, 6, 1, 1, "edificios"], [7, 6, 1, 1, "edificios"], [8, 6, 1, 1, "comercio"],
	[5, 7, 1, 1, "hotel"], [6, 7, 1, 1, "hotel"], [7, 7, 1, 1, "parque"], [8, 7, 1, 1, "hotel"],
	[5, 0, 1, 1, "villas"], [6, 0, 1, 1, "villas"], [7, 0, 1, 1, "aptos"], [8, 0, 1, 1, "villas"],
	[5, 1, 1, 1, "aptos"], [6, 1, 1, 1, "villas"], [7, 1, 2, 1, "plaza"]]
## Callejones: [columna, fila, "x"/"z" (dirección), fracción, superficie]
const ALLEYS := [
	[0, 3, "x", 0.5, Surf.TIERRA], [2, 3, "z", 0.5, Surf.CONCRETO], [3, 4, "x", 0.45, Surf.CONCRETO], [0, 5, "z", 0.5, Surf.TIERRA],
	[0, 6, "x", 0.5, Surf.TIERRA], [2, 6, "x", 0.5, Surf.CONCRETO], [3, 6, "z", 0.5, Surf.TIERRA], [1, 3, "z", 0.55, Surf.CONCRETO],
	[7, 3, "x", 0.5, Surf.CONCRETO], [5, 5, "z", 0.5, Surf.CONCRETO], [8, 5, "x", 0.5, Surf.CONCRETO], [6, 6, "z", 0.5, Surf.CONCRETO],
	[1, 1, "z", 0.5, Surf.TIERRA], [6, 1, "x", 0.5, Surf.CONCRETO]]
## Rampas para saltar: x, z, rumbo, largo, alto, ancho
const RAMPS := [
	[-325.0, -152.0, 0.0, 7.0, 1.6, 4.0], [-182.0, -342.0, PI / 2, 8.0, 2.0, 5.0], [-305.0, 262.0, -PI / 2, 7.0, 1.5, 4.0],
	[140.0, 262.0, PI / 2, 7.0, 1.7, 4.0], [-250.0, 268.0, PI / 2, 7.0, 1.5, 4.0], [212.0, 205.0, 0.0, 6.0, 1.3, 4.0]]
const BUMPS := [[-290.0, -20.0, 0], [-250.0, 90.0, 1], [-110.0, 15.0, 1], [-150.0, 125.0, 0], [-325.0, 15.0, 1], [-360.0, 60.0, 0], [65.0, 15.0, 1], [250.0, 50.0, 0], [100.0, -350.0, 0]]

class RNode:
	var id: int
	var p: Vector2
	var edges: Array[int] = []
	var signal_on := false
	var sector := ""

class Edge:
	var id: int
	var a: int
	var b: int
	var p: Vector2
	var q: Vector2
	var kind: String # avenida, calle, callejon
	var half: float
	var surf: int = 0
	var bridge := false
	var length: float
	var dir: Vector2
	var sector := ""
	var name := ""
	func lane() -> float: return 3.1 if kind == "avenida" else 2.2
	func other(n: int) -> int: return b if n == a else a
	func drivable() -> bool: return kind != "callejon"

class Lot:
	var id: int
	var pos: Vector2       # centro del solar
	var size: Vector2      # frente, fondo
	var yaw: float         # el frente mira a -Z local girado yaw
	var kind: String
	var shop := ""
	var sector: String
	var edge := -1
	var stop: Vector2      # punto de parada junto a la acera
	var number: int
	var address: String

var nodes: Array[RNode] = []
var edges: Array[Edge] = []
var lots: Array[Lot] = []
var blocks: Array[Dictionary] = []   # {rect, kind, sector, seed}
var shop_lots := {}
var _hash := {}
var _node_at := {}

func _init(shops: Array = []) -> void:
	_build_graph()
	_build_blocks(shops)

static func sector_at(p: Vector2) -> String:
	for k in SECTORS:
		if (SECTORS[k] as Rect2).has_point(p): return k
	return "barrio"

static func col_half(c: int) -> float: return 6.5 if c in AV_COL else 4.6
static func row_half(r: int) -> float: return 6.5 if r in AV_ROW else 4.6

func _node(p: Vector2) -> RNode:
	var k := Vector2i(roundi(p.x * 10), roundi(p.y * 10))
	if _node_at.has(k): return nodes[_node_at[k]]
	var nd := RNode.new()
	nd.id = nodes.size(); nd.p = p; nd.sector = sector_at(p)
	nodes.append(nd); _node_at[k] = nd.id
	return nd

func _edge(p: Vector2, q: Vector2, kind: String, half: float, nm: String, surf := Surf.ASFALTO, bridge := false) -> void:
	var a := _node(p); var b := _node(q)
	var e := Edge.new()
	e.id = edges.size(); e.a = a.id; e.b = b.id; e.p = p; e.q = q; e.kind = kind; e.half = half
	e.length = p.distance_to(q); e.dir = (q - p).normalized(); e.surf = surf; e.bridge = bridge; e.name = nm
	e.sector = sector_at((p + q) * 0.5)
	edges.append(e); a.edges.append(e.id); b.edges.append(e.id)
	var r := Rect2(p, Vector2.ZERO).expand(q).grow(half + ACERA_W)
	for cx in range(floori(r.position.x / 40), floori(r.end.x / 40) + 1):
		for cz in range(floori(r.position.y / 40), floori(r.end.y / 40) + 1):
			var key := Vector2i(cx, cz)
			if not _hash.has(key): _hash[key] = []
			_hash[key].append(e)

func _inside_mega(c0: int, r0: int, c1: int, r1: int) -> bool:
	# ¿El tramo entre dos cruces queda dentro de una manzana unida?
	for m in MEGA:
		if c0 == c1 and m[2] > 1 and c0 > m[0] and c0 < m[0] + m[2] and r0 >= m[1] and r1 <= m[1] + m[3]: return true
		if r0 == r1 and m[3] > 1 and r0 > m[1] and r0 < m[1] + m[3] and c0 >= m[0] and c1 <= m[0] + m[2]: return true
	return false

func _build_graph() -> void:
	var splits := {} # "c|r|v/h" -> [coordenada]
	for al in ALLEYS:
		var c: int = al[0]; var r: int = al[1]
		if al[2] == "x":
			var z: float = lerpf(GZ[r], GZ[r + 1], al[3])
			for cc in [c, c + 1]: splits.get_or_add("v%d|%d" % [cc, r], []).append(z)
		else:
			var x: float = lerpf(GX[c], GX[c + 1], al[3])
			for rr in [r, r + 1]: splits.get_or_add("h%d|%d" % [c, rr], []).append(x)
	for r in GZ.size():
		for c in GX.size() - 1:
			if c == 4 and not (r in BRIDGES): continue
			if _inside_mega(c, r, c + 1, r): continue
			var xs: Array = [GX[c]] + splits.get("h%d|%d" % [c, r], []) + [GX[c + 1]]
			xs.sort()
			for i in xs.size() - 1:
				_edge(Vector2(xs[i], GZ[r]), Vector2(xs[i + 1], GZ[r]), "avenida" if r in AV_ROW else "calle", row_half(r), ROWS[r], Surf.ASFALTO, c == 4)
	for c in GX.size():
		for r in GZ.size() - 1:
			if _inside_mega(c, r, c, r + 1): continue
			var zs: Array = [GZ[r]] + splits.get("v%d|%d" % [c, r], []) + [GZ[r + 1]]
			zs.sort()
			for i in zs.size() - 1:
				_edge(Vector2(GX[c], zs[i]), Vector2(GX[c], zs[i + 1]), "avenida" if c in AV_COL else "calle", col_half(c), COLS[c])
	for al in ALLEYS:
		var c: int = al[0]; var r: int = al[1]
		if al[2] == "x":
			var z: float = lerpf(GZ[r], GZ[r + 1], al[3])
			_edge(Vector2(GX[c], z), Vector2(GX[c + 1], z), "callejon", 2.6, "Callejón", al[4])
		else:
			var x: float = lerpf(GX[c], GX[c + 1], al[3])
			_edge(Vector2(x, GZ[r]), Vector2(x, GZ[r + 1]), "callejon", 2.6, "Callejón", al[4])
	_edge(Vector2(GX[4], GZ[FOOTBRIDGE]), Vector2(GX[5], GZ[FOOTBRIDGE]), "callejon", 1.7, "Puente de palo", Surf.MADERA, true)
	for nd in nodes:
		var av := 0; var ca := 0
		for i in nd.edges:
			if edges[i].kind == "avenida": av += 1
			elif edges[i].kind == "calle": ca += 1
		nd.signal_on = av >= 3 or (av >= 2 and ca >= 1 and nd.sector in ["centro", "malecon"]) or (av >= 2 and ca >= 2 and nd.id % 2 == 0)

func edges_near(p: Vector2) -> Array:
	return _hash.get(Vector2i(floori(p.x / 40), floori(p.y / 40)), [])

## Superficie bajo un punto.
func surface(p: Vector2) -> int:
	var side := false
	var alley := -1
	for e: Edge in edges_near(p):
		var d := p - e.p
		var t := d.dot(e.dir)
		var o := absf(d.cross(e.dir))
		if t < -e.half or t > e.length + e.half: continue
		if o <= e.half and (e.kind != "callejon" or (t >= 0 and t <= e.length)):
			if e.kind != "callejon": return Surf.ASFALTO
			alley = e.surf
		elif o <= e.half + ACERA_W and e.kind != "callejon": side = true
	if alley >= 0: return alley
	if side: return Surf.ACERA
	if p.x > RIVER.x and p.x < RIVER.y: return Surf.AGUA
	if p.y > SHORE: return Surf.AGUA
	if p.y > 243: return Surf.ARENA
	for b in blocks:
		if (b.rect as Rect2).has_point(p):
			match b.kind:
				"naves", "patio", "plaza", "edificios", "comercio": return Surf.CONCRETO
				"play": return Surf.TIERRA if p.distance_to(Vector2(-310, -148)) < 20 else Surf.GRAMA
			return Surf.GRAMA
	return Surf.GRAMA

static func arch(x: float) -> float:
	var t := clampf((x + 66.0) / 82.0, 0.0, 1.0)
	return 3.0 * sin(PI * t) * sin(PI * t) if t > 0 and t < 1 else 0.0

func on_bridge(p: Vector2) -> bool:
	if p.x < -68 or p.x > 18: return false
	for r in BRIDGES:
		if absf(p.y - GZ[r]) <= row_half(r) + ACERA_W + 0.4: return true
	return absf(p.y - GZ[FOOTBRIDGE]) <= 2.1

var _hot := {} ## celdas de 16 m con badenes o rampas, para no recorrerlos en cada consulta
func _build_hot() -> void:
	for b in BUMPS + RAMPS:
		var r: float = 6.0 if b in BUMPS else float(b[3]) + float(b[5])
		for x in range(int(floor((b[0] - r) / 16)), int(floor((b[0] + r) / 16)) + 1):
			for y in range(int(floor((b[1] - r) / 16)), int(floor((b[1] + r) / 16)) + 1): _hot[Vector2i(x, y)] = true

func height(p: Vector2) -> float:
	if _hot.is_empty(): _build_hot()
	var h := 0.0
	if p.x > -68 and p.x < 18:
		if on_bridge(p): h = arch(p.x)
		elif p.x > RIVER.x and p.x < RIVER.y: return -3.0
	if p.y > 243: h = -0.05 * clampf((p.y - 243) / 4.0, 0, 1) - maxf(0.0, p.y - 262) * 0.045
	if not _hot.has(Vector2i(floori(p.x / 16), floori(p.y / 16))): return h
	for b in BUMPS:
		var along: float = (p.y - b[1]) if b[2] == 0 else (p.x - b[0])
		var across: float = (p.x - b[0]) if b[2] == 0 else (p.y - b[1])
		if absf(along) < 1.1 and absf(across) < 5.0: h += 0.17 * (0.5 + 0.5 * cos(PI * along / 1.1))
	for r in RAMPS:
		var d := (p - Vector2(r[0], r[1])).rotated(r[2])
		if absf(d.x) <= r[5] * 0.5 and d.y <= 0 and d.y >= -r[3]: h += r[4] * pow(-d.y / r[3], 1.3)
	return h

## Tramo más cercano: {edge, t (metros desde a), dist}. Ignora los tramos que rechace el filtro.
func nearest_edge(p: Vector2, filter := Callable()) -> Dictionary:
	var best := {"edge": null, "t": 0.0, "dist": 1e9}
	for e: Edge in edges:
		if filter.is_valid() and not filter.call(e): continue
		var t := clampf((p - e.p).dot(e.dir), 0.0, e.length)
		var d := p.distance_to(e.p + e.dir * t)
		if d < best.dist: best = {"edge": e, "t": t, "dist": d}
	return best

func _build_blocks(shops: Array) -> void:
	var taken := {}
	for m in MEGA:
		for c in range(m[0], m[0] + m[2]):
			for r in range(m[1], m[1] + m[3]): taken[Vector2i(c, r)] = true
		_block(m[0], m[1], m[2], m[3], m[4], shops)
	for c in 9:
		for r in 8:
			if c == 4 or taken.has(Vector2i(c, r)): continue
			_block(c, r, 1, 1, "casas", shops)
	for i in lots.size():
		var l := lots[i]
		l.id = i
		if l.shop != "": shop_lots[l.shop] = l

func _block(c: int, r: int, w: int, h: int, kind: String, shops: Array) -> void:
	var x0: float = GX[c] + col_half(c) + ACERA_W; var x1: float = GX[c + w] - col_half(c + w) - ACERA_W
	var z0: float = GZ[r] + row_half(r) + ACERA_W; var z1: float = GZ[r + h] - row_half(r + h) - ACERA_W
	var rects := [[Rect2(x0, z0, x1 - x0, z1 - z0), "nsew"]]
	for al in ALLEYS:
		if al[0] == c and al[1] == r:
			if al[2] == "x":
				var z: float = lerpf(GZ[r], GZ[r + 1], al[3])
				rects = [[Rect2(x0, z0, x1 - x0, z - 3.0 - z0), "new"], [Rect2(x0, z + 3.0, x1 - x0, z1 - z - 3.0), "sew"]]
			else:
				var x: float = lerpf(GX[c], GX[c + 1], al[3])
				rects = [[Rect2(x0, z0, x - 3.0 - x0, z1 - z0), "nsw"], [Rect2(x + 3.0, z0, x1 - x - 3.0, z1 - z0), "nse"]]
	var mine := shops.filter(func(s) -> bool: return s.cell.x >= c and s.cell.x < c + w and s.cell.y >= r and s.cell.y < r + h)
	for i in rects.size():
		var rc: Rect2 = rects[i][0]
		var sd := hash([c, r, i, "caoba"])
		blocks.append({"rect": rc, "kind": kind, "sector": sector_at(rc.get_center()), "seed": sd, "sides": rects[i][1]})
		_lots(rc, rects[i][1], kind, sd, mine)

const LOTS := {
	"casas": [Vector2(10, 14), 13.0], "comercio": [Vector2(10, 14), 14.0], "edificios": [Vector2(16, 22), 18.0], "hotel": [Vector2(26, 32), 19.0],
	"naves": [Vector2(30, 40), 26.0], "villas": [Vector2(18, 22), 19.0], "aptos": [Vector2(20, 24), 18.0], "plaza": [Vector2(44, 50), 30.0]}

func _lots(rc: Rect2, sides: String, kind: String, sd: int, shops: Array) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = sd
	var spec: Array = LOTS.get(kind, [Vector2(12, 14), 13.0])
	var depth: float = minf(spec[1], minf(rc.size.x, rc.size.y) * 0.48)
	for s in sides:
		var horiz: bool = s in "ns"
		var len := rc.size.x if horiz else rc.size.y - depth * 2.0
		if s in "ew":
			# deja libres las esquinas que ya ocupan los frentes norte y sur
			len = rc.size.y - (depth if "n" in sides else 0.0) - (depth if "s" in sides else 0.0)
		if len < 9: continue
		var start: float = rc.position.x if horiz else rc.position.y + (depth if "n" in sides else 0.0)
		var spans: Array = [] # [centro, ancho, tienda]
		for sh in shops:
			if sh.side == s and not sh.get_meta("placed", false):
				var w: float = minf(sh.width, len)
				var o: float = clampf(start + len * sh.along, start + w / 2, start + len - w / 2)
				if horiz and (o < rc.position.x or o > rc.end.x): continue
				var world: float = (GZ[sh.cell.y] if s in "ew" else GX[sh.cell.x])
				if horiz and rc.size.x < 45 and sh.cell.x != -99 and absf(o - world) > 200: continue
				spans.append([o, w, sh.id]); sh.set_meta("placed", true)
		if spans.is_empty() and kind in ["parque", "play", "patio"]: continue
		if not kind in ["parque", "play", "patio"]:
			spans.sort_custom(func(a, b) -> bool: return a[0] < b[0])
			var fill: Array = []
			var cur := start
			for sp in spans + [[start + len, 0.0, ""]]:
				var free: float = sp[0] - sp[1] / 2 - cur
				var k := int(free / rng.randf_range(spec[0].x, spec[0].y))
				if k == 0 and free > spec[0].x * 0.75: k = 1
				for i in k: fill.append([cur + free * (i + 0.5) / k, minf(free / k, spec[0].y + 4), ""])
				cur = sp[0] + sp[1] / 2
			spans += fill
		for sp in spans:
			var l := Lot.new()
			l.size = Vector2(sp[1], depth)
			match s:
				"n": l.pos = Vector2(sp[0], rc.position.y + depth / 2); l.yaw = 0.0
				"s": l.pos = Vector2(sp[0], rc.end.y - depth / 2); l.yaw = PI
				"w": l.pos = Vector2(rc.position.x + depth / 2, sp[0]); l.yaw = PI / 2
				"e": l.pos = Vector2(rc.end.x - depth / 2, sp[0]); l.yaw = -PI / 2
			var f := Vector2(0, -1).rotated(-l.yaw)
			var curb := l.pos + f * (depth / 2 + ACERA_W + 1.3)
			var ne := nearest_edge(curb, func(e: Edge) -> bool: return e.drivable() and absf(e.dir.dot(f)) < 0.1)
			if ne.edge == null: continue
			l.edge = ne.edge.id; l.stop = curb
			l.sector = sector_at(ne.edge.p + ne.edge.dir * ne.t)
			l.kind = kind; l.shop = sp[2]
			l.number = int(absf(curb.x if horiz else curb.y)) + 1
			l.address = "%s #%d" % [ne.edge.name, l.number]
			lots.append(l)
