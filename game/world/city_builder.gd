class_name CityBuilder
extends RefCounted
## Convierte CityLayout en mallas y colisiones. Se ejecuta una vez, al hornear.

const CHUNK := 80.0
var L: CityLayout
var shops := {}
var out := CityData.new()
var kits := {}
var rng := RandomNumberGenerator.new()

func build(layout: CityLayout, shop_list: Array) -> CityData:
	L = layout
	for s in shop_list: shops[s.id] = s
	rng.seed = 20271
	_ground(); _roads(); _lots(); _parks(); _river(); _coast(); _street_props(); _limits(); _dominoes()
	for key: Vector2i in kits:
		out.keys.append(key)
		out.base.append(kits[key][0].commit()); out.detail.append(kits[key][1].commit()); out.glow.append(kits[key][2].commit(null))
	out.map = _map()
	return out

func kit(p: Vector2, layer := 0) -> MeshKit:
	var key := Vector2i(floori(p.x / CHUNK), floori(p.y / CHUNK))
	if not kits.has(key): kits[key] = [MeshKit.new(), MeshKit.new(), MeshKit.new()]
	var k: MeshKit = kits[key][layer]
	k.xf = Transform3D.IDENTITY; k.sway = 0.0; k.ground = 0.0
	return k

func collide(p: Vector3, s: Vector3, yaw := 0.0) -> void:
	out.col_pos.append(p); out.col_size.append(s); out.col_yaw.append(yaw)

## Rectángulo de suelo troceado por sectores.
func ground(r: Rect2, y: float, col: Color, wet := 1.0) -> void:
	var x := r.position.x
	while x < r.end.x - 0.001:
		var x1 := minf(r.end.x, (floorf(x / CHUNK + 0.0001) + 1) * CHUNK)
		var z := r.position.y
		while z < r.end.y - 0.001:
			var z1 := minf(r.end.y, (floorf(z / CHUNK + 0.0001) + 1) * CHUNK)
			var k := kit(Vector2((x + x1) / 2, (z + z1) / 2)); k.ground = wet
			k.flat(x, z, x1, z1, y, col)
			z = z1
		x = x1

func _ground() -> void:
	var W := CityLayout.GX[0] - 4.6; var E := CityLayout.GX[9] + 4.6
	for b in L.blocks:
		var r: Rect2 = b.rect
		var c := Pal.GRAMA
		match b.kind:
			"naves", "patio": c = Color("a8a49a")
			"plaza", "edificios", "comercio": c = Color("bdb5a5")
			"casas": c = Pal.GRAMA if b.seed % 3 else Color("93b85e")
		ground(r, 0.0, c, 0.4)
	# Orillas del río, bordes y playa
	var rv := CityLayout.RIVER
	ground(Rect2(-68, -420, rv.x + 68, 661), -0.03, Pal.GRAMA2, 0.3); ground(Rect2(rv.y, -420, 18 - rv.y, 661), -0.03, Pal.GRAMA2, 0.3)
	ground(Rect2(-560, -560, 560 + W, 801), -0.04, Pal.GRAMA2, 0.3); ground(Rect2(E, -560, 240, 801), -0.04, Pal.GRAMA2, 0.3)
	ground(Rect2(W, -560, E - W, 156), -0.04, Pal.GRAMA2, 0.3)

func _strip(e: CityLayout.Edge, t0: float, t1: float, o0: float, o1: float, y: float, col: Color, wet := 1.0, step := 8.0) -> void:
	if t1 - t0 < 0.02: return
	var n := e.dir.orthogonal() * -1.0 # derecha de a->b
	var s := 3.0 if e.bridge else step
	var m := maxi(1, ceili((t1 - t0) / s)) if e.bridge or t1 - t0 > 40 else 1
	for i in m:
		var a := lerpf(t0, t1, float(i) / m); var b := lerpf(t0, t1, float(i + 1) / m)
		var pa := e.p + e.dir * a; var pb := e.p + e.dir * b
		var ya := y + (CityLayout.arch(pa.x) if e.bridge else 0.0); var yb := y + (CityLayout.arch(pb.x) if e.bridge else 0.0)
		var k := kit((pa + pb) / 2); k.ground = wet
		var q := [_v(pa + n * o0, ya), _v(pa + n * o1, ya), _v(pb + n * o1, yb), _v(pb + n * o0, yb)]
		k.poly(q, col)

func _v(p: Vector2, y: float) -> Vector3: return Vector3(p.x, y, p.y)

## Semiancho de la calle que cruza en el nudo n, visto desde el tramo e.
func _cross(e: CityLayout.Edge, n: int) -> float:
	var h := 0.0
	for i in L.nodes[n].edges:
		var f := L.edges[i]
		if f != e and f.drivable() and absf(f.dir.dot(e.dir)) < 0.1: h = maxf(h, f.half)
	return h

func _side_open(e: CityLayout.Edge, n: int, side: Vector2) -> float:
	# Semiancho del hueco que deja en la acera una calle o callejón que sale por ese lado; 0 si no hay
	for i in L.nodes[n].edges:
		var f := L.edges[i]
		var d := f.dir if f.a == n else -f.dir
		if f != e and d.dot(side) > 0.9: return f.half + (CityLayout.ACERA_W if f.drivable() else 0.4) if absf(e.dir.x) > 0.5 or not f.drivable() else f.half
	return 0.0

func _continues(e: CityLayout.Edge, n: int) -> bool:
	for i in L.nodes[n].edges:
		var f := L.edges[i]
		if f != e and f.drivable() and absf(f.dir.dot(e.dir)) > 0.9: return true
	return false

func _roads() -> void:
	for nd in L.nodes:
		var hx := 0.0; var hz := 0.0; var dr := 0
		for i in nd.edges:
			var e := L.edges[i]
			if not e.drivable(): continue
			dr += 1
			if absf(e.dir.x) > 0.5: hz = maxf(hz, e.half)
			else: hx = maxf(hx, e.half)
		if hx > 0 and hz > 0:
			var k := kit(nd.p); k.ground = 1.0
			k.flat(nd.p.x - hx, nd.p.y - hz, nd.p.x + hx, nd.p.y + hz, 0.0, Pal.ASFALTO)
	for e in L.edges:
		if e.kind == "callejon":
			var c := {CityLayout.Surf.TIERRA: Pal.TIERRA, CityLayout.Surf.CONCRETO: Pal.CONCRETO, CityLayout.Surf.MADERA: Pal.MADERA}[e.surf] as Color
			var a := _cross(e, e.a); var b := e.length - _cross(e, e.b)
			_strip(e, a, b, -e.half - (0.4 if e.surf != CityLayout.Surf.MADERA else 0.0), e.half + (0.4 if e.surf != CityLayout.Surf.MADERA else 0.0), 0.012, c, 1.0)
			if e.surf == CityLayout.Surf.TIERRA: _strip(e, a, b, -0.5, 0.5, 0.02, Color("a37a4e"))
			continue
		var h := e.half
		var c0 := _cross(e, e.a); var c1 := _cross(e, e.b)
		_strip(e, c0, e.length - c1, -h, h, 0.0, Pal.ASFALTO if e.kind == "avenida" else Pal.ASFALTO2)
		# Aceras
		var n := e.dir.orthogonal() * -1.0
		for s in [-1.0, 1.0]:
			var side: Vector2 = n * s
			var t := [0.0, 0.0]
			for j in 2:
				var nid := e.a if j == 0 else e.b
				var gap := _side_open(e, nid, side)
				if gap > 0: t[j] = gap
				elif _continues(e, nid): t[j] = 0.0
				else: t[j] = -(_cross(e, nid) + (CityLayout.ACERA_W if absf(e.dir.x) > 0.5 else 0.0)) if _cross(e, nid) > 0 else 0.0
			var t0: float = t[0]; var t1: float = e.length - t[1]
			var o0: float = h * s; var o1: float = (h + CityLayout.ACERA_W) * s
			_strip(e, t0, t1, minf(o0, o1), maxf(o0, o1), 0.14, Pal.ACERA)
			# Contén pintado
			var ym := 0.0
			var m := maxi(1, ceili((t1 - t0) / (3.0 if e.bridge else 12.0)))
			for i in m:
				var pa := e.p + e.dir * lerpf(t0, t1, float(i) / m) + side * h; var pb := e.p + e.dir * lerpf(t0, t1, float(i + 1) / m) + side * h
				var ya := CityLayout.arch(pa.x) if e.bridge else 0.0; var yb := CityLayout.arch(pb.x) if e.bridge else 0.0
				var k := kit((pa + pb) / 2)
				var q := [_v(pa, ya - 0.02), _v(pb, yb - 0.02), _v(pb, yb + 0.14), _v(pa, ya + 0.14)]
				if s > 0: q.reverse()
				k.poly(q, Pal.AMARILLO if e.kind == "avenida" and i % 2 == 0 and not e.bridge else Pal.ACERA2)
				if e.bridge:
					var w := side * (CityLayout.ACERA_W)
					for yy in [0.55, 1.0]: _rail(k, _v(pa + w, ya + yy), _v(pb + w, yb + yy), 0.09, Pal.CREMA)
					k.box(_v(pa + w, ya + 0.6), Vector3(0.3, 1.2, 0.3), Pal.TURQUESA)
					var under := [_v(pa + w, ya + 0.14), _v(pb + w, yb + 0.14), _v(pb + w, yb - 0.9), _v(pa + w, ya - 0.9)]
					if s > 0: under.reverse()
					under.reverse(); k.poly(under, Color("d6cbb6"))
		# Pintura vial
		var y := 0.018
		var t := c0 + 3.2
		if e.kind == "avenida":
			for o in [-0.12, 0.12]: _strip(e, c0 + 2.8, e.length - c1 - 2.8, o - 0.05, o + 0.05, y, Pal.AMARILLO)
			for o in [-h + 0.35, h - 0.35]: _strip(e, c0 + 0.5, e.length - c1 - 0.5, o - 0.06, o + 0.06, y, Pal.PINTURA)
		else:
			while t < e.length - c1 - 4.5:
				_strip(e, t, t + 2.0, -0.07, 0.07, y, Pal.AMARILLO); t += 5.0
		for j in 2:
			var nd := L.nodes[e.a if j == 0 else e.b]
			var cr := c0 if j == 0 else c1
			if cr <= 0 or e.length < 22: continue
			var big := nd.signal_on or e.kind == "avenida"
			var a := cr + 0.5
			if big:
				var kk := int(h * 2 / 1.1)
				for i in kk:
					if i % 2 == 0:
						var o := -h + (i + 0.5) * h * 2 / kk
						var ta := a if j == 0 else e.length - a - 2.0
						_strip(e, ta, ta + 2.0, o - 0.27, o + 0.27, y, Pal.PINTURA)
			if nd.signal_on or nd.edges.size() > 2:
				# línea de pare en el carril que llega al cruce
				var ts := a + (2.6 if big else 0.4)
				if j == 0: _strip(e, ts, ts + 0.35, -h + 0.3, -0.2, y, Pal.PINTURA)
				else: _strip(e, e.length - ts - 0.35, e.length - ts, 0.2, h - 0.3, y, Pal.PINTURA)
	for b in CityLayout.BUMPS:
		var k := kit(Vector2(b[0], b[1]))
		for i in 6:
			var a := -1.1 + 2.2 * i / 6; var c := a + 2.2 / 6
			var ya := 0.17 * (0.5 + 0.5 * cos(PI * a / 1.1)) + 0.015; var yc := 0.17 * (0.5 + 0.5 * cos(PI * c / 1.1)) + 0.015
			for j in 8:
				var o0 := -4.5 + j * 9.0 / 8; var o1 := o0 + 9.0 / 8
				var col := Pal.AMARILLO if j % 2 == 0 else Pal.NEGRO
				if b[2] == 0: k.quad(Vector3(b[0] + o0, yc, b[1] + c), Vector3(b[0] + o1, yc, b[1] + c), Vector3(b[0] + o1, ya, b[1] + a), Vector3(b[0] + o0, ya, b[1] + a), col)
				else: k.quad(Vector3(b[0] + a, ya, b[1] + o1), Vector3(b[0] + c, yc, b[1] + o1), Vector3(b[0] + c, yc, b[1] + o0), Vector3(b[0] + a, ya, b[1] + o0), col)
	for r in CityLayout.RAMPS:
		var k := kit(Vector2(r[0], r[1])); k.at(Vector3(r[0], 0, r[1]), r[2])
		var n := 6
		for i in n:
			var a: float = r[3] * i / n; var b: float = r[3] * (i + 1) / n
			var ya: float = r[4] * pow(a / r[3], 1.3) + 0.02; var yb: float = r[4] * pow(b / r[3], 1.3) + 0.02
			var w: float = r[5] / 2
			k.quad(Vector3(-w, ya, -a), Vector3(w, ya, -a), Vector3(w, yb, -b), Vector3(-w, yb, -b), Pal.CORAL if i % 2 == 0 else Pal.CREMA)
			k.quad(Vector3(w, 0, -a), Vector3(w, 0, -b), Vector3(w, yb, -b), Vector3(w, ya, -a), Pal.MADERA); k.quad(Vector3(-w, 0, -b), Vector3(-w, 0, -a), Vector3(-w, ya, -a), Vector3(-w, yb, -b), Pal.MADERA)
		k.quad(Vector3(r[5] / 2, 0, -r[3]), Vector3(-r[5] / 2, 0, -r[3]), Vector3(-r[5] / 2, r[4] + 0.02, -r[3]), Vector3(r[5] / 2, r[4] + 0.02, -r[3]), Pal.MADERA)

func _rail(k: MeshKit, a: Vector3, b: Vector3, w: float, col: Color) -> void:
	k.limb(a, b, w * 0.6, w * 0.6, 4, col, false)

func _lots() -> void:
	for l in L.lots:
		rng.seed = hash([l.id, l.pos, "lote"])
		var k := kit(l.pos); var d := kit(l.pos, 1)
		var o := Vector3(l.pos.x, 0, l.pos.y)
		k.at(o, l.yaw); d.at(o, l.yaw)
		var cols: Array = []
		var w := l.size.x; var dep := l.size.y
		if l.shop != "":
			var s: ShopDef = shops[l.shop]
			var sg := BuildingKit.shop(k, d, w, dep, s, rng, cols)
			out.signs.append({"id": l.shop, "pos": k.xf * (sg.p as Vector3), "yaw": l.yaw, "w": sg.w})
		else:
			match l.kind:
				"casas": BuildingKit.casa(k, d, w, dep, rng, cols)
				"comercio":
					if rng.randf() < 0.45: BuildingKit.edificio(k, d, w, dep, rng, cols, rng.randi_range(2, 3), "edificios")
					else: BuildingKit.casa(k, d, w, dep, rng, cols)
				"edificios": BuildingKit.edificio(k, d, w, dep, rng, cols, rng.randi_range(3, 8), "edificios")
				"hotel": BuildingKit.edificio(k, d, w, dep, rng, cols, rng.randi_range(5, 9), "hotel")
				"aptos": BuildingKit.edificio(k, d, w, dep, rng, cols, rng.randi_range(4, 6), "aptos")
				"villas": BuildingKit.villa(k, d, w, dep, rng, cols)
				"naves", "plaza": BuildingKit.nave(k, d, w, dep, rng, cols)
		for c in cols:
			var h: Vector3 = c[1]
			collide(Transform3D(Basis(Vector3.UP, l.yaw), o) * (c[0] as Vector3), Vector3(h.x, maxf(h.y, 3.0), h.z), l.yaw)

func _free(p: Vector2, m: float) -> bool:
	for l in L.lots:
		var d := (p - l.pos).rotated(l.yaw)
		if absf(d.x) < l.size.x / 2 + m and absf(d.y) < l.size.y / 2 + m: return false
	return true

func _parks() -> void:
	for b in L.blocks:
		var r: Rect2 = b.rect; var c := r.get_center()
		rng.seed = b.seed
		var o := Vector3(c.x, 0, c.y)
		match b.kind:
			"parque":
				ground(Rect2(c.x - 1.8, r.position.y, 3.6, r.size.y), 0.02, Color("d9c9a8")); ground(Rect2(r.position.x, c.y - 1.8, r.size.x, 3.6), 0.024, Color("d9c9a8"))
				var k := kit(c); k.ground = 1.0; k.cyl(o, 8.0, 8.0, 0.05, 20, Color("e3d5b8")); k.ground = 0.0
				if c.x < 0:
					# Glorieta
					k.cyl(o, 4.0, 4.0, 0.5, 8, Pal.CREMA)
					for i in 8: k.cyl(o + Vector3(cos(i * TAU / 8 + 0.39) * 3.5, 0.5, sin(i * TAU / 8 + 0.39) * 3.5), 0.1, 0.1, 2.9, 5, Pal.CREMA)
					k.cyl(o + Vector3(0, 3.4, 0), 4.5, 0.3, 1.9, 8, Pal.CORAL); k.ball(o + Vector3(0, 5.4, 0), Vector3.ONE * 0.3, Pal.SOL); collide(o + Vector3(0, 1.5, 0), Vector3(6.4, 3, 6.4))
				else:
					k.cyl(o, 3.6, 3.6, 0.6, 16, Pal.CREMA); k.cyl(o + Vector3(0, 0.55, 0), 3.2, 3.2, 0.08, 16, Color("4fc3d9")); k.cyl(o, 0.5, 0.35, 2.4, 8, Pal.CREMA); k.cyl(o + Vector3(0, 2.2, 0), 1.2, 1.4, 0.25, 10, Pal.CREMA); k.ball(o + Vector3(0, 2.7, 0), Vector3(0.5, 0.7, 0.5), Color("bfeaf2")); collide(o + Vector3(0, 1.5, 0), Vector3(5.6, 3, 5.6))
				for i in 26:
					var p := Vector2(rng.randf_range(r.position.x + 3, r.end.x - 3), rng.randf_range(r.position.y + 3, r.end.y - 3))
					if absf(p.x - c.x) < 3.4 or absf(p.y - c.y) < 3.4 or p.distance_to(c) < 10 or not _free(p, 1.5): continue
					var d := kit(p, 1)
					if i % 4 == 3: PropKit.arbusto(d, _v(p, 0), rng)
					else:
						if i % 5 == 0: PropKit.palma(kit(p), _v(p, 0), rng.randf_range(6, 8.5), rng)
						else: PropKit.arbol(kit(p), _v(p, 0), rng.randf_range(1.1, 1.6), rng, i % 3 == 0)
						collide(_v(p, 1.0), Vector3(0.45, 2.0, 0.45))
				for i in 8:
					var a := i * TAU / 8 + 0.39; var p := c + Vector2(cos(a), sin(a)) * 7.2
					PropKit.banco(kit(p, 1), _v(p, 0), -a - PI / 2)
			"play":
				var home := Vector2(r.position.x + 24, r.end.y - 12)
				var bg := kit(home)
				bg.at(_v(home, 0), 0)
				for q in [[-17, 1], [17, -1]]: pass
				var k := kit(home); k.ground = 0.3
				var pts := []
				for i in 13:
					var a := lerpf(PI * 0.25, PI * 0.75, i / 12.0)
					pts.append(Vector3(home.x + cos(a) * 30, 0.02, home.y - sin(a) * 30))
				pts.append(_v(home + Vector2(0, 1.5), 0.02)); k.poly(pts, Pal.TIERRA)
				var bases := [home, home + Vector2(13, -13), home + Vector2(0, -26), home + Vector2(-13, -13)]
				k.flat(home.x - 0.1, home.y - 0.1, home.x + 0.1, home.y + 0.1, 0.03, Pal.PINTURA)
				k.poly([_v(home + Vector2(0, -3), 0.03), _v(home + Vector2(10.5, -13), 0.03), _v(home + Vector2(0, -23), 0.03), _v(home + Vector2(-10.5, -13), 0.03)], Pal.GRAMA)
				k.cyl(_v(home + Vector2(0, -13), 0), 2.0, 1.6, 0.18, 10, Pal.TIERRA)
				for q in bases: k.flat(q.x - 0.4, q.y - 0.4, q.x + 0.4, q.y + 0.4, 0.05, Color.WHITE)
				# Gradas y pantalla
				for i in 4: kit(home).box(_v(home + Vector2(18 + i * 0.9, 4.5), 0.3 + i * 0.25), Vector3(0.9, 0.6 + i * 0.5, 12), [Pal.TURQUESA, Pal.CREMA][i % 2])
				collide(_v(home + Vector2(19.5, 4.5), 1.2), Vector3(4, 2.4, 12))
				for i in 7: kit(home).cyl(_v(home + Vector2(-6 + i * 2, 5.0), 0), 0.06, 0.06, 5, 4, Pal.METAL)
				for y in [1.0, 2.5, 4.0, 5.0]: kit(home).box(_v(home + Vector2(0, 5.0), y), Vector3(12, 0.05, 0.05), Pal.METAL)
				collide(_v(home + Vector2(0, 5.0), 2), Vector3(12, 4, 0.3))
				for q in [Vector2(r.position.x + 5, r.position.y + 6), Vector2(r.position.x + 52, r.position.y + 6), Vector2(r.position.x + 52, r.end.y - 5)]:
					var kk := kit(q); kk.cyl(_v(q, 0), 0.18, 0.12, 11, 6, Pal.METAL); kk.box(_v(q, 11.3), Vector3(2.4, 1.2, 0.3), Color(1, 0.97, 0.85, 0.6), Vector2.ONE, true); collide(_v(q, 1), Vector3(0.5, 2, 0.5))
				for i in 16:
					var p := Vector2(rng.randf_range(r.position.x + 62, r.end.x - 4), rng.randf_range(r.position.y + 4, r.end.y - 4))
					PropKit.arbol(kit(p), _v(p, 0), rng.randf_range(1.0, 1.5), rng, i % 4 == 0); collide(_v(p, 1), Vector3(0.45, 2, 0.45))
			"patio":
				for ix in 3:
					for iz in 7:
						if rng.randf() < 0.25 or ix == 1: continue
						var p := Vector2(r.position.x + 10 + ix * (r.size.x - 20) / 2, r.position.y + 8 + iz * 11.0)
						if p.y > r.end.y - 5: continue
						for h in rng.randi_range(1, 3): PropKit.contenedor(kit(p), _v(p, h * 2.65), 0, [Pal.CORAL, Pal.TURQUESA, Color("2f6fb5"), Pal.MANGO, Color("8fa0a8")][rng.randi() % 5])
						collide(_v(p, 2), Vector3(2.6, 4, 6.2))
			_:
				# Patios interiores
				var n := int(r.get_area() / 260.0)
				for i in n:
					var p := Vector2(rng.randf_range(r.position.x + 2, r.end.x - 2), rng.randf_range(r.position.y + 2, r.end.y - 2))
					if not _free(p, 1.4): continue
					if b.kind in ["naves", "plaza"]:
						if rng.randf() < 0.4: PropKit.contenedor(kit(p), _v(p, 0), rng.randf() * TAU, Pal.CASAS[rng.randi() % 12]); collide(_v(p, 1.3), Vector3(3.6, 2.6, 3.6))
					else: PropKit.arbol(kit(p, 1), _v(p, 0), rng.randf_range(0.8, 1.4), rng, rng.randf() < 0.22)

func _river() -> void:
	var rv := CityLayout.RIVER
	for sx in [0, 1]:
		var x: float = rv.x if sx == 0 else rv.y
		var s := 1.0 if sx == 0 else -1.0
		var z := -416.0
		while z < 250.0:
			var z1 := z + 8.0
			var k := kit(Vector2(x, z + 4))
			var q := [Vector3(x, 0, z), Vector3(x, 0, z1), Vector3(x + s * 1.6, -3, z1), Vector3(x + s * 1.6, -3, z)]
			if sx == 0: q.reverse()
			q.reverse(); k.poly(q, Color("a89f90") if int(z / 8) % 2 == 0 else Color("b5ac9c"))
			var free := true
			for r in CityLayout.BRIDGES + [CityLayout.FOOTBRIDGE]:
				var h: float = CityLayout.row_half(r) + CityLayout.ACERA_W if r != CityLayout.FOOTBRIDGE else 1.9
				if z1 > CityLayout.GZ[r] - h and z < CityLayout.GZ[r] + h: free = false
			if free:
				k.box(Vector3(x - s * 0.3, 0.4, z + 4), Vector3(0.4, 0.8, 8.0), Pal.CREMA); k.box(Vector3(x - s * 0.3, 0.85, z + 4), Vector3(0.55, 0.12, 8.0), Pal.TURQUESA)
			z = z1
		# Colisión del muro entre puentes
		var stops: Array = []
		for r in CityLayout.BRIDGES + [CityLayout.FOOTBRIDGE]:
			var h: float = CityLayout.row_half(r) + CityLayout.ACERA_W if r != CityLayout.FOOTBRIDGE else 1.9
			stops.append([CityLayout.GZ[r] - h, CityLayout.GZ[r] + h])
		stops.sort_custom(func(a, b) -> bool: return a[0] < b[0])
		var c := -420.0
		for q in stops + [[290.0, 290.0]]:
			if q[0] - c > 0.5: collide(Vector3(x - s * 0.3, 0.6, (c + q[0]) / 2), Vector3(0.5, 3.2, q[0] - c))
			c = q[1]
	for r in CityLayout.BRIDGES + [CityLayout.FOOTBRIDGE]:
		var foot: bool = r == CityLayout.FOOTBRIDGE
		var h: float = CityLayout.row_half(r) + CityLayout.ACERA_W if not foot else 1.75
		for s in [-1.0, 1.0]:
			collide(Vector3(-28, 2.5, CityLayout.GZ[r] + s * (h + 0.15)), Vector3(38, 6, 0.3))
			if foot:
				for i in 18:
					var x := -66.0 + i * 4.6; var k := kit(Vector2(x, 15)); var y := CityLayout.arch(x)
					k.cyl(Vector3(x, y - 0.3, 15 + s * 1.8), 0.09, 0.09, 1.4, 5, Pal.TRONCO)
					if i < 17: _rail(k, Vector3(x, y + 1.0, 15 + s * 1.8), Vector3(x + 4.6, CityLayout.arch(x + 4.6) + 1.0, 15 + s * 1.8), 0.07, Pal.CREMA)
		if not foot:
			for x in [-40.0, -28.0, -16.0]: kit(Vector2(x, CityLayout.GZ[r])).box(Vector3(x, -1.0, CityLayout.GZ[r]), Vector3(1.6, 2.0 + 2.0 * CityLayout.arch(x), h * 1.8), Color("c9bda6"))
	rng.seed = 77
	for i in 90:
		var x := rng.randf_range(-66, -49) if i % 2 == 0 else rng.randf_range(-7, 15)
		var z := rng.randf_range(-400, 222); var p := Vector2(x, z)
		if L.surface(p) != CityLayout.Surf.GRAMA or L.on_bridge(p) or L.on_bridge(p + Vector2(0, 4)) or L.on_bridge(p - Vector2(0, 4)): continue
		if i % 3 == 0: PropKit.palma(kit(p), _v(p, 0), rng.randf_range(5, 8), rng)
		else: PropKit.arbol(kit(p), _v(p, 0), rng.randf_range(1, 1.5), rng, i % 5 == 0)
		collide(_v(p, 1), Vector3(0.45, 2, 0.45))

func _coast() -> void:
	# Paseo, arena y muelle
	ground(Rect2(-560, 241, 1120, 4), 0.0, Color("e6cfa2"))
	for i in 5:
		var z0 := 245.0 + i * 11; var z1 := z0 + 11
		var x := -560.0
		while x < 560:
			var y0 := L.height(Vector2(-300, z0)); var y1 := L.height(Vector2(-300, z1))
			var k := kit(Vector2(x + 40, (z0 + z1) / 2)); k.ground = 0.4
			k.quad(Vector3(x, y1, z1), Vector3(x + 80, y1, z1), Vector3(x + 80, y0, z0), Vector3(x, y0, z0), Pal.ARENA if i < 3 else Color("d9bf86"))
			x += 80
	rng.seed = 5
	for i in 64:
		var p := Vector2(rng.randf_range(-355, 320), rng.randf_range(247, 266))
		if absf(p.x + 28) < 26: continue
		var clear := true
		for r in CityLayout.RAMPS: if p.distance_to(Vector2(r[0], r[1])) < 22: clear = false
		if not clear: continue
		if i % 3 == 0: PropKit.sombrilla(kit(p, 1), _v(p, L.height(p)), [Pal.CORAL, Pal.TURQUESA, Pal.SOL, Color("2f6fb5")][i % 4])
		else: PropKit.palma(kit(p), _v(p, L.height(p)), rng.randf_range(5.5, 9), rng); collide(_v(p, 1), Vector3(0.45, 2, 0.45))
	for x in range(-350, 326, 26):
		if absf(x + 28) < 30: continue
		var p := Vector2(x, 243.2); PropKit.banco(kit(p, 1), _v(p, 0), PI)
	# Letrero del malecón con el nombre de la ciudad: bloques de color
	for i in 12: kit(Vector2(-140, 246)).box(Vector3(-152 + i * 1.7, 0.6, 246.5), Vector3(1.3, 1.2, 0.5), [Pal.CORAL, Pal.SOL, Pal.TURQUESA, Color("2f6fb5"), Pal.MANGO][i % 5])
	out.signs.append({"id": "_ciudad", "pos": Vector3(-142.6, 2.1, 246.2), "yaw": 0.0, "w": 19.0})
	collide(Vector3(-142.6, 1, 246.5), Vector3(21, 2, 0.6))
	var w := MeshKit.new()
	for ix in 16:
		for iz in 8: w.flat(-800 + ix * 100, 268 + iz * 70, -700 + ix * 100, 338 + iz * 70, -1.05, Color("2bb3c9").lerp(Color("1b76a8"), clampf(iz / 3.0, 0, 1)))
	for iz in 9: w.flat(-47, -420 + iz * 78, -9, -342 + iz * 78, -1.6, Color("3a9aa0"))
	out.water = w.commit(null)

func _street_props() -> void:
	rng.seed = 11
	for e in L.edges:
		if not e.drivable() or e.bridge: continue
		var n := e.dir.orthogonal() * -1.0
		var c0 := _cross(e, e.a) + 4.0; var c1 := e.length - _cross(e, e.b) - 4.0
		if c1 - c0 < 12: continue
		var o := e.half + 0.55
		var cnt := maxi(1, int((c1 - c0) / 27.0))
		for i in cnt:
			var s := 1.0 if (i + e.id) % 2 == 0 else -1.0
			var p := e.p + e.dir * lerpf(c0, c1, (i + 0.5) / cnt) + n * s * o
			if _blocked_door(p, 3.0): p += e.dir * 3.4
			var d := kit(p, 1)
			var lamp := PropKit.farola(d, _v(p, 0.14), atan2(n.x * s, n.y * s))
			collide(_v(p, 1.2), Vector3(0.3, 2.4, 0.3))
			_pool(Vector2(lamp.x, lamp.z), 6.5)
		# Tendido eléctrico solo en calles del barrio
		if e.sector == "barrio" and e.kind == "calle":
			var m := maxi(2, int((c1 - c0) / 24.0)); var prev = null
			for i in m + 1:
				var p := e.p + e.dir * lerpf(c0 - 1.0, c1 + 1.0, float(i) / m) + n * (e.half + 2.1)
				if _blocked_door(p, 1.6): p += e.dir * 1.9
				var d := kit(p, 1); PropKit.poste(d, _v(p, 0.14), atan2(-e.dir.y, e.dir.x) + PI / 2, i % 3 == 1); collide(_v(p, 1.2), Vector3(0.34, 2.4, 0.34))
				if prev != null:
					for off in [-0.7, 0.0, 0.7]: PropKit.cable(d, _v(prev + n * off, 7.2), _v(p + n * off, 7.2), 0.55 + absf(off) * 0.3)
				prev = p
		# Árboles, zafacones, bancos y palmas de avenida
		var k := int((c1 - c0) / (13.0 if e.kind == "avenida" else 19.0))
		for i in k:
			for s in [-1.0, 1.0]:
				if rng.randf() < 0.35: continue
				var p: Vector2 = e.p + e.dir * (lerpf(c0, c1, (i + 0.25) / k) + rng.randf_range(-1, 1)) + n * s * (e.half + 1.0)
				if _blocked_door(p, 3.2) or L.surface(p) != CityLayout.Surf.ACERA: continue
				var d := kit(p, 1); var q := _v(p, 0.14)
				if e.kind == "avenida" or e.sector == "malecon": PropKit.palma(kit(p), q, rng.randf_range(5.5, 8.5), rng); collide(_v(p, 1), Vector3(0.45, 2, 0.45))
				else:
					match rng.randi() % 5:
						0: PropKit.zafacon(d, q)
						1: PropKit.banco(d, q + _v(n * s * 1.0, 0), atan2(n.x * s, n.y * s))
						2, 3: PropKit.arbol(d, q, rng.randf_range(0.75, 1.0), rng, rng.randf() < 0.35); collide(_v(p, 1), Vector3(0.4, 2, 0.4))
						4: PropKit.arbusto(d, q + _v(n * s * 1.0, 0), rng)

func _blocked_door(p: Vector2, m: float) -> bool:
	for l in L.lots:
		if l.shop != "" and p.distance_to(l.stop) < l.size.x * 0.42 + m: return true
		if l.stop.distance_squared_to(p) < m * m * 0.6: return true
	return false

func _pool(p: Vector2, r: float) -> void:
	var g := kit(p, 2)
	var i := g.v.size()
	for q in [Vector2(-1, 1), Vector2(1, 1), Vector2(1, -1), Vector2(-1, -1)]:
		g.v.append(Vector3(p.x + q.x * r, 0.17, p.y + q.y * r)); g.n.append(Vector3.UP); g.c.append(Color(1, 0.72, 0.36)); g.u.append(q)
	for j in [0, 2, 1, 0, 3, 2]: g.ix.append(i + j)

func _limits() -> void:
	var b := CityLayout.BOUNDS
	collide(Vector3(b.position.x, 4, 0), Vector3(2, 12, 1100)); collide(Vector3(b.end.x, 4, 0), Vector3(2, 12, 1100)); collide(Vector3(0, 4, b.position.y), Vector3(1100, 12, 2)); collide(Vector3(0, 4, b.end.y), Vector3(1100, 12, 2))
	rng.seed = 3
	for i in 420:
		var side := i % 3; var p: Vector2
		if side == 0: p = Vector2(-378 - rng.randf() * 34, rng.randf_range(-420, 236))
		elif side == 1: p = Vector2(343 + rng.randf() * 34, rng.randf_range(-420, 236))
		else: p = Vector2(rng.randf_range(-400, 380), -418 - rng.randf() * 34)
		if rng.randf() < 0.2: PropKit.palma(kit(p), _v(p, 0), rng.randf_range(6, 9), rng)
		else: PropKit.arbol(kit(p), _v(p, 0), rng.randf_range(1.3, 2.2), rng, rng.randf() < 0.08)
	var h := MeshKit.new()
	for i in 74:
		var a := lerpf(PI * 0.96, PI * 2.04, i / 73.0)
		for j in 2:
			var r := rng.randf_range(620, 700) + j * 150
			var p := Vector3(cos(a) * r - 20, -6, sin(a) * r * 0.95 - 60)
			var s := rng.randf_range(50, 95) * (1 + j * 0.4)
			var c := Color("4d8a58").lerp(Color("5f8fa8"), 0.25 + j * 0.4 + rng.randf() * 0.1)
			h.cyl(p, s * 1.5, s * rng.randf_range(0.2, 0.5), s * rng.randf_range(0.7, 1.15), 7, c, true, c.lightened(0.06))
	out.hills = h.commit()

func _dominoes() -> void:
	var pts: Array[Vector2] = []
	for e in L.edges:
		if e.kind == "callejon": pts.append(e.p + e.dir * e.length * (0.36 if e.id % 2 == 0 else 0.64))
	for r in CityLayout.RAMPS: pts.append(Vector2(r[0], r[1]) + Vector2(0, -1).rotated(-r[2]) * (float(r[3]) + 9.0))
	for b in L.blocks:
		if b.kind in ["parque", "patio"]: pts.append((b.rect as Rect2).get_center() + Vector2(0, 9.5) if b.kind == "parque" else (b.rect as Rect2).get_center())
	for x in [-345.0, -90.0, 40.0, 310.0, -200.0, 230.0, -270.0]: pts.append(Vector2(x, 270))
	for i in 28:
		var p := pts[i]
		out.dominoes.append(_v(p, L.height(p)))

## Plano de la ciudad para el minimapa: 1 píxel = 1 m, origen en BOUNDS.position.
func _map() -> Image:
	var b := CityLayout.BOUNDS
	var im := Image.create(int(b.size.x), int(b.size.y), false, Image.FORMAT_RGB8)
	im.fill(Color("39694a"))
	var fr := func(r: Rect2, c: Color) -> void: im.fill_rect(Rect2i(Vector2i((r.position - b.position).round()), Vector2i(r.size.round())), c)
	fr.call(Rect2(b.position.x, 243, b.size.x, 30), Color("e2cb92")); fr.call(Rect2(b.position.x, 270, b.size.x, 60), Color("2a7fa3"))
	fr.call(Rect2(-46, b.position.y, 36, b.size.y), Color("2a7fa3"))
	for bl in L.blocks:
		var c := Color("2c4a5c")
		match bl.kind:
			"parque", "play": c = Color("4f9a55")
			"naves", "patio": c = Color("4a4f59")
			"edificios", "plaza": c = Color("3a5268")
			"hotel": c = Color("4d5a72")
		fr.call((bl.rect as Rect2).grow(2.6), c)
	for l in L.lots:
		var s := l.size if absf(sin(l.yaw)) < 0.5 else Vector2(l.size.y, l.size.x)
		fr.call(Rect2(l.pos - s / 2 + Vector2.ONE, s - Vector2.ONE * 2), Color("3f6479") if l.shop == "" else Color(shops[l.shop].color).lerp(Color("3f6479"), 0.35))
	for pass_i in 2:
		for e in L.edges:
			if (e.kind == "callejon") != (pass_i == 0): continue
			var c := Color("b9a27c") if e.kind == "callejon" else (Color("f1efe6") if e.kind == "avenida" else Color("cfd6d8"))
			fr.call(Rect2(e.p, Vector2.ZERO).expand(e.q).grow(e.half * (0.8 if e.kind == "callejon" else 1.0)), c)
	return im
