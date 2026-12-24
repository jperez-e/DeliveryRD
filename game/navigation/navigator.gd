class_name Navigator
extends RefCounted
## Rutas sobre el grafo real de calles (AStar), nunca en línea recta sobre edificios.
const MODES := ["rapida", "tranquila", "atajos"]
const MODE_NAMES := {"rapida": "Ruta rápida", "tranquila": "Sin semáforos", "atajos": "Con atajos"}
var L: CityLayout
var astar := AStar2D.new()
var mode := "rapida"
var closed := {}

func _init(layout: CityLayout) -> void:
	L = layout; rebuild()

func usable(e: CityLayout.Edge) -> bool:
	if closed.has(e.id): return false
	if State.mode == "historia":
		if not L.nodes[e.a].sector in State.sectors or not L.nodes[e.b].sector in State.sectors: return false
	if e.kind == "callejon": return mode == "atajos" and (e.id in State.alleys or State.mode != "historia")
	return true

func rebuild() -> void:
	astar.clear()
	for n in L.nodes: astar.add_point(n.id, n.p, 1.35 if mode == "tranquila" and n.signal_on else 1.0)
	for e in L.edges: if usable(e): astar.connect_points(e.a, e.b)

## {points: PackedVector2Array, length}. Vacío si no hay camino.
func route(a: Vector2, b: Vector2) -> Dictionary:
	var ea := L.nearest_edge(a, usable); var eb := L.nearest_edge(b, usable)
	if ea.edge == null or eb.edge == null: return {}
	var A: CityLayout.Edge = ea.edge; var B: CityLayout.Edge = eb.edge
	var pa: Vector2 = A.p + A.dir * ea.t; var pb: Vector2 = B.p + B.dir * eb.t
	if A == B: return {"points": PackedVector2Array([pa, pb]), "length": pa.distance_to(pb)}
	var best := {}; var bl := 1e9
	for na in [A.a, A.b]:
		for nb in [B.a, B.b]:
			var p := astar.get_point_path(na, nb)
			if p.is_empty(): continue
			var full := PackedVector2Array([pa]); full.append_array(p); full.append(pb)
			var d := 0.0
			for i in full.size() - 1: d += full[i].distance_to(full[i + 1])
			if d < bl: bl = d; best = {"points": simplify(full), "length": d}
	return best

static func simplify(p: PackedVector2Array) -> PackedVector2Array:
	var r := PackedVector2Array()
	for q in p:
		while r.size() >= 2 and absf((r[-1] - r[-2]).normalized().cross((q - r[-1]).normalized())) < 0.01 and (r[-1] - r[-2]).dot(q - r[-1]) > 0: r.remove_at(r.size() - 1)
		if r.is_empty() or r[-1].distance_to(q) > 0.3: r.append(q)
	return r
