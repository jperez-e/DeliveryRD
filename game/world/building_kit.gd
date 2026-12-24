class_name BuildingKit
## Fachadas originales inspiradas en la arquitectura caribeña. Frente en -Z, origen en el centro del solar.

## Rectángulo pegado a una pared: yaw 0 mira a -Z.
static func panel(k: MeshKit, o: Vector3, yaw: float, w: float, h: float, col: Color) -> void:
	var b := Basis(Vector3.UP, yaw)
	var x := b * Vector3(w / 2, 0, 0); var y := Vector3(0, h / 2, 0)
	k.quad(o + x - y, o - x - y, o - x + y, o + x + y, col)

static func glass(rng: RandomNumberGenerator) -> Color:
	var r := rng.randf()
	return Pal.VIDRIO if r < 0.42 else (Pal.VIDRIO2 if r < 0.52 else Pal.VIDRIO0)

static func window(k: MeshKit, o: Vector3, yaw: float, w: float, h: float, rng: RandomNumberGenerator, frame: Color, shutter = null) -> void:
	var f := Basis(Vector3.UP, yaw) * Vector3(0, 0, -1)
	panel(k, o + f * 0.02, yaw, w + 0.22, h + 0.22, frame); panel(k, o + f * 0.04, yaw, w, h, glass(rng)); panel(k, o + f * 0.055, yaw, 0.07, h, frame)
	if shutter != null:
		var x := Basis(Vector3.UP, yaw) * Vector3(w / 2 + 0.3, 0, 0)
		for s in [-1.0, 1.0]: k.box(o + x * s + f * 0.05, (Basis(Vector3.UP, yaw) * Vector3(0.4, h + 0.1, 0.07)).abs(), shutter)

static func door(k: MeshKit, o: Vector3, w: float, h: float, col: Color, frame: Color) -> void:
	panel(k, o + Vector3(0, h / 2 + 0.05, -0.02), 0, w + 0.24, h + 0.12, frame); panel(k, o + Vector3(0, h / 2, -0.04), 0, w, h, col)
	panel(k, o + Vector3(0, h * 0.72, -0.05), 0, w * 0.6, h * 0.25, col.lightened(0.18)); panel(k, o + Vector3(-w * 0.36, h * 0.46, -0.06), 0, 0.09, 0.09, Pal.SOL)

static func awning(k: MeshKit, o: Vector3, w: float, d: float, a: Color, b: Color) -> void:
	var n := maxi(3, int(w / 0.8))
	for i in n:
		var x0 := o.x - w / 2 + w * i / n; var x1 := o.x - w / 2 + w * (i + 1) / n
		var c := a if i % 2 == 0 else b
		k.quad(Vector3(x1, o.y - 0.45, o.z - d), Vector3(x0, o.y - 0.45, o.z - d), Vector3(x0, o.y, o.z), Vector3(x1, o.y, o.z), c)
		k.quad(Vector3(x0, o.y - 0.45, o.z - d), Vector3(x1, o.y - 0.45, o.z - d), Vector3(x1, o.y, o.z), Vector3(x0, o.y, o.z), c.darkened(0.3))
		k.quad(Vector3(x1, o.y - 0.7, o.z - d), Vector3(x0, o.y - 0.7, o.z - d), Vector3(x0, o.y - 0.45, o.z - d), Vector3(x1, o.y - 0.45, o.z - d), c)

static func roof(k: MeshKit, o: Vector3, s: Vector2, kind: int, col: Color, wall: Color, rng: RandomNumberGenerator) -> void:
	match kind:
		0: k.gable(o, Vector3(s.x + 0.9, 1.5, s.y + 0.9), col, wall); k.box(o + Vector3(0, 1.5, 0), Vector3(s.x + 0.95, 0.08, 0.24), col.darkened(0.2))
		1: k.hip(o, Vector3(maxf(s.x, s.y) + 0.9 if s.x >= s.y else s.x + 0.9, 1.6, s.y + 0.9), col)
		_:
			k.flat(o.x - s.x / 2, o.z - s.y / 2, o.x + s.x / 2, o.z + s.y / 2, o.y + 0.02, Color("bcb5a7"))
			for q in [[0, -s.y / 2, s.x + 0.2, 0.2], [0, s.y / 2, s.x + 0.2, 0.2], [-s.x / 2, 0, 0.2, s.y], [s.x / 2, 0, 0.2, s.y]]: k.box(o + Vector3(q[0], 0.25, q[1]), Vector3(q[2], 0.5, q[3]), wall.lightened(0.2))
			PropKit.tinaco(k, o + Vector3(s.x * rng.randf_range(-0.3, 0.3), 0, s.y * rng.randf_range(0.05, 0.3)))

## Casa criolla: galería, persianas, zócalo y verja.
static func casa(k: MeshKit, d: MeshKit, w: float, dep: float, rng: RandomNumberGenerator, cols: Array) -> void:
	var col: Color = Pal.CASAS[rng.randi() % Pal.CASAS.size()]
	var trim := Color("fffaf0") if col.v > 0.3 and rng.randf() < 0.75 else Color("2f5f73")
	var accent: Color = [Color("1f7a8c"), Color("b8402f"), Color("2f8f5a"), Color("7a4fa3"), Color("e08a1e")][rng.randi() % 5]
	var fl := 2 if rng.randf() < 0.32 else 1
	var bw := minf(w - 1.6, 11.5); var bd := dep - 4.6
	var h := 3.1 * fl
	var c := Vector3(rng.randf_range(-0.3, 0.3), 0, 1.6)
	k.box(c + Vector3(0, h / 2 + 0.15, 0), Vector3(bw, h, bd), col); k.box(c + Vector3(0, 0.35, 0), Vector3(bw + 0.08, 0.7, bd + 0.08), accent if rng.randf() < 0.5 else col.darkened(0.22))
	cols.append([c + Vector3(0, h / 2, 0), Vector3(bw, h, bd)])
	var fz := c.z - bd / 2
	var dx := bw * (0.0 if bw > 9 else -0.22)
	door(k, Vector3(c.x + dx, 0.2, fz), 1.05, 2.15, accent, trim)
	for x in ([-bw * 0.33, bw * 0.33] if bw > 9 else [bw * 0.22]): window(k, Vector3(c.x + x, 1.75, fz), 0, 1.25, 1.2, rng, trim, accent)
	if fl == 2:
		for x in [-bw * 0.3, bw * 0.3]: window(k, Vector3(c.x + x, 4.85, fz), 0, 1.2, 1.25, rng, trim, accent)
		k.box(Vector3(c.x, 3.25, fz - 0.6), Vector3(bw * 0.9, 0.16, 1.3), trim)
		for i in int(bw * 0.9 / 0.45): d.box(Vector3(c.x - bw * 0.45 + 0.2 + i * 0.45, 3.75, fz - 1.18), Vector3(0.05, 0.85, 0.05), accent)
		k.box(Vector3(c.x, 4.2, fz - 1.18), Vector3(bw * 0.9, 0.08, 0.09), accent)
	for s in [-1.0, 1.0]: window(k, Vector3(c.x + s * bw / 2, 1.75, c.z), -s * PI / 2, 1.0, 1.0, rng, trim)
	window(k, Vector3(c.x, 1.75, c.z + bd / 2), PI, 1.2, 1.0, rng, trim)
	# Galería
	var gd := 1.7
	k.box(Vector3(c.x, 0.1, fz - gd / 2), Vector3(bw, 0.2, gd), Color("cdb79a"))
	var rk := rng.randi() % 3
	var tc: Color = Pal.TECHOS[rng.randi() % Pal.TECHOS.size()]
	if fl == 1:
		k.quad(Vector3(c.x + bw / 2 + 0.3, 2.5, fz - gd - 0.2), Vector3(c.x - bw / 2 - 0.3, 2.5, fz - gd - 0.2), Vector3(c.x - bw / 2 - 0.3, 3.15, fz), Vector3(c.x + bw / 2 + 0.3, 3.15, fz), tc if rk < 2 else trim)
		k.quad(Vector3(c.x - bw / 2 - 0.3, 2.5, fz - gd - 0.2), Vector3(c.x + bw / 2 + 0.3, 2.5, fz - gd - 0.2), Vector3(c.x + bw / 2 + 0.3, 3.15, fz), Vector3(c.x - bw / 2 - 0.3, 3.15, fz), Color("8f8576"))
	for x in [-bw / 2 + 0.2, -bw / 6, bw / 6, bw / 2 - 0.2]: k.box(Vector3(c.x + x, 1.35, fz - gd + 0.1), Vector3(0.15, 2.4, 0.15), trim)
	roof(k, c + Vector3(0, h + 0.15, 0), Vector2(bw, bd), rk, tc, col, rng)
	# Verja y jardín
	var fy := -dep / 2 + 0.35
	var fc: Color = [Color("fffaf0"), col.lightened(0.25), Color("d9cdb8")][rng.randi() % 3]
	for s in [-1.0, 1.0]:
		var ww := (w - 2.2) / 2
		k.box(Vector3(s * (1.1 + ww / 2), 0.4, fy), Vector3(ww, 0.8, 0.18), fc); cols.append([Vector3(s * (1.1 + ww / 2), 0.4, fy), Vector3(ww, 0.8, 0.25)])
		k.box(Vector3(s * 1.1, 0.6, fy), Vector3(0.28, 1.2, 0.28), accent)
	d.flat(-0.6, fy, 0.6, fz - gd, 0.05, Pal.CONCRETO)
	for i in 3: PropKit.arbusto(d, Vector3(rng.randf_range(-w * 0.45, w * 0.45), 0, fy + 0.6), rng)
	if rng.randf() < 0.5: PropKit.silla(d, Vector3(c.x + bw * 0.3, 0.2, fz - 0.8), PI + rng.randf_range(-0.4, 0.4), [Color("f4f4ee"), Color("e23d3d"), Color("2f86c9")][rng.randi() % 3])
	if rng.randf() < 0.3: PropKit.palma(d, Vector3(w * 0.42 * (1 if rng.randf() < 0.5 else -1), 0, -dep / 2 + 1.5), rng.randf_range(4.5, 6.5), rng)

static func edificio(k: MeshKit, d: MeshKit, w: float, dep: float, rng: RandomNumberGenerator, cols: Array, floors: int, style: String) -> void:
	var col: Color = Pal.EDIF[rng.randi() % Pal.EDIF.size()]
	if style == "hotel": col = [Color("fff6ea"), Color("ffe3d0"), Color("dff3f0"), Color("fff0c2")][rng.randi() % 4]
	elif style == "aptos": col = Pal.CASAS[rng.randi() % Pal.CASAS.size()].lerp(Color.WHITE, 0.45)
	var acc: Color = [Pal.TURQUESA, Pal.CORAL, Color("2f6fb5"), Pal.MANGO, Color("35607a")][rng.randi() % 5]
	var bw := w - (0.4 if style == "edificios" else 3.0); var bd := dep - (1.0 if style == "edificios" else 4.0)
	var fh := 3.2
	var h := 4.0 + fh * (floors - 1)
	var c := Vector3(0, 0, (dep - bd) / 2 - 0.4)
	k.box(c + Vector3(0, h / 2, 0), Vector3(bw, h, bd), col); cols.append([c + Vector3(0, h / 2, 0), Vector3(bw, h, bd)])
	var fz := c.z - bd / 2
	# Planta baja
	k.box(Vector3(0, 0.3, c.z), Vector3(bw + 0.1, 0.6, bd + 0.1), col.darkened(0.35))
	var n := maxi(2, int(bw / 3.6))
	for i in n:
		var x := -bw / 2 + bw * (i + 0.5) / n
		if i == n / 2: panel(k, Vector3(x, 1.5, fz - 0.05), 0, 2.2, 3.0, acc.darkened(0.3)); panel(k, Vector3(x, 1.45, fz - 0.07), 0, 1.8, 2.7, Pal.VIDRIO)
		else: panel(k, Vector3(x, 1.9, fz - 0.05), 0, bw / n - 0.6, 2.4, Pal.VIDRIO if rng.randf() < 0.6 else Pal.VIDRIO0)
	if style == "edificios" and rng.randf() < 0.7: awning(k, Vector3(0, 3.6, fz), bw * 0.96, 1.4, acc, Pal.CREMA)
	else: k.box(Vector3(0, 3.7, fz - 0.7), Vector3(bw * 0.7, 0.22, 1.7), acc)
	# Plantas altas
	var bal := style != "edificios" or rng.randf() < 0.4
	var ribbon := style == "edificios" and rng.randf() < 0.45
	for f in range(1, floors):
		var y := 4.0 + fh * (f - 1) + fh * 0.52
		k.box(Vector3(0, y - fh * 0.52, c.z), Vector3(bw + 0.18, 0.16, bd + 0.18), col.lightened(0.25) if not ribbon else acc)
		for side in [0, 1]:
			var yaw: float = PI * side; var z: float = fz if side == 0 else c.z + bd / 2
			if ribbon:
				var g := 3
				for i in g: panel(k, Vector3(-bw / 2 + bw * (i + 0.5) / g, y, z + (-0.03 if side == 0 else 0.03)), yaw, bw / g - 0.35, 1.7, glass(rng))
			else:
				for i in n: window(k, Vector3(-bw / 2 + bw * (i + 0.5) / n, y, z), yaw, 1.5, 1.6, rng, col.lightened(0.3))
			if bal and side == 0:
				for i in n:
					if style == "hotel" or (i + f) % 2 == 0:
						var x := -bw / 2 + bw * (i + 0.5) / n
						k.box(Vector3(x, y - 1.35, z - 0.65), Vector3(bw / n - 0.5, 0.14, 1.3), col.lightened(0.3)); k.box(Vector3(x, y - 0.85, z - 1.25), Vector3(bw / n - 0.5, 0.75, 0.07), acc)
		var m := maxi(2, int(bd / 5))
		for s in [-1.0, 1.0]:
			for i in m: panel(k, Vector3(s * (bw / 2 + 0.03), y, c.z - bd / 2 + bd * (i + 0.5) / m), -s * PI / 2, 1.3, 1.4, glass(rng))
	# Azotea
	for q in [[0, -bd / 2, bw + 0.3, 0.3], [0, bd / 2, bw + 0.3, 0.3], [-bw / 2, 0, 0.3, bd], [bw / 2, 0, 0.3, bd]]: k.box(Vector3(q[0], h + 0.35, c.z + q[1]), Vector3(q[2], 0.8, q[3]), acc if ribbon else col.lightened(0.15))
	k.box(Vector3(bw * 0.2, h + 1.3, c.z + bd * 0.1), Vector3(3.2, 2.6, 3.4), col.darkened(0.08))
	for i in 3: d.box(Vector3(-bw * 0.3 + i * 1.7, h + 0.4, c.z + bd * 0.2), Vector3(1.1, 0.8, 0.9), Color("cfd4d6"))
	if rng.randf() < 0.6: PropKit.tinaco(d, Vector3(-bw * 0.25, h, c.z - bd * 0.2))
	if style != "edificios":
		for s in [-1.0, 1.0]: PropKit.palma(d, Vector3(s * w * 0.4, 0, -dep / 2 + 1.4), rng.randf_range(5, 7.5), rng)
		for i in 4: PropKit.arbusto(d, Vector3(rng.randf_range(-w * 0.4, w * 0.4), 0, -dep / 2 + 0.9), rng)

static func nave(k: MeshKit, d: MeshKit, w: float, dep: float, rng: RandomNumberGenerator, cols: Array, wall = null) -> void:
	var col: Color = wall if wall != null else [Color("c9d1d6"), Color("e0b98a"), Color("9fb8c4"), Color("d98d62"), Color("b8c9a8")][rng.randi() % 5]
	var acc: Color = [Pal.CORAL, Pal.SOL, Pal.TURQUESA, Color("2f6fb5")][rng.randi() % 4]
	var bw := w - 2.5; var bd := dep - 6.0; var h := rng.randf_range(6.0, 7.5)
	var c := Vector3(0, 0, 2.4); var fz := c.z - bd / 2
	k.box(c + Vector3(0, h / 2, 0), Vector3(bw, h, bd), col); cols.append([c + Vector3(0, h / 2, 0), Vector3(bw, h, bd)])
	k.box(c + Vector3(0, 0.5, 0), Vector3(bw + 0.1, 1.0, bd + 0.1), Color("8d8a83")); k.box(Vector3(0, h - 0.7, c.z), Vector3(bw + 0.12, 0.7, bd + 0.12), acc)
	for i in int(bw / 2.2): panel(k, Vector3(-bw / 2 + 1.1 + i * 2.2, h * 0.5, fz - 0.02), 0, 0.12, h - 1.6, col.darkened(0.1))
	var n := maxi(2, int(bw / 8))
	for i in n:
		var x := -bw / 2 + bw * (i + 0.5) / n
		panel(k, Vector3(x, 2.0, fz - 0.06), 0, 4.4, 4.0, Color("5d6a72")); panel(k, Vector3(x, 1.9, fz - 0.08), 0, 4.0, 3.7, Color("d7dcde"))
		for j in 5: panel(k, Vector3(x, 0.5 + j * 0.72, fz - 0.1), 0, 4.0, 0.07, Color("a9b2b7"))
		k.box(Vector3(x, 0.25, fz - 0.5), Vector3(4.2, 0.5, 1.0), Color("9c978c")); k.box(Vector3(x, 4.5, fz - 0.7), Vector3(4.8, 0.14, 1.5), acc.darkened(0.1))
	if rng.randf() < 0.55:
		var m := int(bd / 5)
		for i in m:
			var z := c.z - bd / 2 + bd * i / m; var e := z + bd / m
			k.quad(Vector3(bw / 2, h, z), Vector3(-bw / 2, h, z), Vector3(-bw / 2, h + 2.0, z), Vector3(bw / 2, h + 2.0, z), Pal.VIDRIO2)
			k.quad(Vector3(-bw / 2, h, e), Vector3(bw / 2, h, e), Vector3(bw / 2, h + 2.0, z), Vector3(-bw / 2, h + 2.0, z), Color("8fa0a8"))
			k.poly([Vector3(bw / 2, h, e), Vector3(bw / 2, h, z), Vector3(bw / 2, h + 2, z)], col); k.poly([Vector3(-bw / 2, h, z), Vector3(-bw / 2, h, e), Vector3(-bw / 2, h + 2, z)], col)
	else: k.gable(c + Vector3(0, h, 0), Vector3(bw + 0.6, 2.4, bd + 0.6), Color("8fa0a8"), col)
	if rng.randf() < 0.4:
		k.cyl(Vector3(bw / 2 - 1.6, 0, -dep / 2 + 2.0), 1.3, 1.3, 7.5, 10, Color("dfe4e6")); k.cyl(Vector3(bw / 2 - 1.6, 7.5, -dep / 2 + 2.0), 1.3, 0.2, 1.0, 10, Color("b8c1c6")); cols.append([Vector3(bw / 2 - 1.6, 3, -dep / 2 + 2.0), Vector3(2.4, 6, 2.4)])

static func villa(k: MeshKit, d: MeshKit, w: float, dep: float, rng: RandomNumberGenerator, cols: Array) -> void:
	var col: Color = [Color("fbf7ef"), Color("f3e6d3"), Color("e6eef0")][rng.randi() % 3]
	var acc: Color = [Color("8a5a3c"), Color("3a4a55"), Color("c97b4a")][rng.randi() % 3]
	var bw := w - 5.0; var bd := dep - 8.0; var c := Vector3(0, 0, 3.0); var fz := c.z - bd / 2
	k.box(c + Vector3(0, 1.7, 0), Vector3(bw, 3.4, bd), col); k.box(c + Vector3(bw * 0.14, 5.0, 0.6), Vector3(bw * 0.72, 3.2, bd - 1.2), col.darkened(0.05)); cols.append([c + Vector3(0, 3, 0), Vector3(bw, 6, bd)])
	k.box(c + Vector3(bw * 0.14, 6.7, 0.2), Vector3(bw * 0.72 + 1.2, 0.25, bd + 0.6), acc); k.box(c + Vector3(-bw * 0.36, 3.5, -0.4), Vector3(bw * 0.3, 0.25, bd + 1.0), acc)
	panel(k, Vector3(-bw * 0.2, 1.7, fz - 0.03), 0, bw * 0.4, 2.5, Pal.VIDRIO); panel(k, Vector3(bw * 0.3, 1.5, fz - 0.03), 0, 3.0, 2.6, acc); door(k, Vector3(bw * 0.08, 0.05, fz), 1.2, 2.5, acc, col.darkened(0.2))
	for i in 3: window(k, Vector3(bw * (-0.12 + i * 0.26), 5.0, fz + 1.2), 0, 1.6, 1.9, rng, acc)
	for s in [-1.0, 1.0]: window(k, Vector3(s * bw / 2, 1.8, c.z), -s * PI / 2, 2.0, 1.4, rng, acc)
	window(k, Vector3(0, 1.8, c.z + bd / 2), PI, 3.0, 1.8, rng, acc)
	var fy := -dep / 2 + 0.4
	for s in [-1.0, 1.0]:
		var ww := (w - 5.0) / 2
		k.box(Vector3(s * (2.5 + ww / 2), 0.55, fy), Vector3(ww, 1.1, 0.7), Pal.HOJA2, Vector2(1, 0.8)); cols.append([Vector3(s * (2.5 + ww / 2), 0.5, fy), Vector3(ww, 1, 0.7)])
		k.box(Vector3(s * 2.5, 0.9, fy), Vector3(0.5, 1.8, 0.5), col); k.box(Vector3(s * 2.5, 1.9, fy), Vector3(0.3, 0.25, 0.3), Color(1, 0.85, 0.5, 0.6))
	d.flat(-1.8 + bw * 0.2, fy, 1.8 + bw * 0.2, fz, 0.04, Color("cdc4b2"))
	d.box(Vector3(-w * 0.27, 0.07, fz - 2.2), Vector3(4.2, 0.14, 2.4), Color("f4efe4"), Vector2.ONE, false, Color(0.25, 0.75, 0.85))
	PropKit.palma(d, Vector3(w * 0.4, 0, fz - 2), rng.randf_range(5, 7), rng); PropKit.arbol(d, Vector3(-w * 0.42, 0, fz - 0.5), 0.9, rng, rng.randf() < 0.3)

## Comercio. Devuelve la posición del letrero en coordenadas locales.
static func shop(k: MeshKit, d: MeshKit, w: float, dep: float, s: ShopDef, rng: RandomNumberGenerator, cols: Array) -> Dictionary:
	match s.kind:
		"bomba": return _bomba(k, d, w, dep, s, cols)
		"oficina":
			edificio(k, d, w, dep, rng, cols, 9, "edificios")
			return {"p": Vector3(0, 5.0, -dep / 2 + 0.1), "w": w * 0.6}
		"hotel":
			edificio(k, d, w, dep, rng, cols, 8, "hotel")
			return {"p": Vector3(0, 4.9, -dep / 2 + 1.0), "w": w * 0.6}
		"almacen":
			nave(k, d, w, dep, rng, cols, s.color)
			return {"p": Vector3(0, 6.0, -dep / 2 + 4.8), "w": w * 0.5}
	var bw := w - 0.8; var bd := dep - 3.0; var c := Vector3(0, 0, 1.3); var fz := c.z - bd / 2
	var h := 4.2
	k.box(c + Vector3(0, h / 2, 0), Vector3(bw, h, bd), s.color); cols.append([c + Vector3(0, h / 2, 0), Vector3(bw, h, bd)])
	k.box(c + Vector3(0, 0.4, 0), Vector3(bw + 0.1, 0.8, bd + 0.1), s.accent)
	k.box(Vector3(0, h + 0.65, fz - 0.05), Vector3(bw, 1.7, 0.4), s.accent); k.box(Vector3(0, h + 0.65, fz - 0.27), Vector3(bw - 0.4, 1.35, 0.06), Pal.TINTA if s.accent.get_luminance() > 0.45 else Pal.CREMA)
	k.flat(-bw / 2, fz, bw / 2, c.z + bd / 2, h + 0.02, Color("bcb5a7")); PropKit.tinaco(k, Vector3(bw * 0.28, h, c.z + bd * 0.2))
	k.box(Vector3(0, 0.08, fz - 0.9), Vector3(bw, 0.16, 1.8), Color("cdb79a"))
	if s.kind == "taller":
		for x in [-bw * 0.25, bw * 0.25]:
			panel(k, Vector3(x, 1.75, fz - 0.03), 0, bw * 0.42, 3.3, Color("15191d")); panel(k, Vector3(x, 3.1, fz - 0.06), 0, bw * 0.42, 0.7, Color("aab2b7"))
			panel(k, Vector3(x, 0.9, fz - 0.05), 0, bw * 0.3, 1.0, Color(0.55, 0.42, 0.25, 0.6))
		for i in 4: d.wheel(Vector3(-bw * 0.46, 0.3 + i * 0.17, fz - 1.0), 0.02, 0.02, Pal.NEGRO, Pal.NEGRO, 4); d.cyl(Vector3(-bw * 0.46, 0.16 + i * 0.2, fz - 1.0), 0.36, 0.36, 0.19, 10, Pal.NEGRO)
		# Tuerca gigante girada en el techo
		k.limb(Vector3(-bw * 0.32, h + 2.6, fz - 0.15), Vector3(-bw * 0.32, h + 2.6, fz + 0.45), 1.25, 1.25, 6, Pal.SOL); k.limb(Vector3(-bw * 0.32, h + 2.6, fz - 0.18), Vector3(-bw * 0.32, h + 2.6, fz - 0.16), 0.6, 0.6, 12, Pal.TINTA)
	elif s.kind == "colmado":
		panel(k, Vector3(-bw * 0.12, 1.6, fz - 0.03), 0, bw * 0.62, 2.7, Color(0.95, 0.75, 0.4, 0.6))
		for y in 3:
			panel(k, Vector3(-bw * 0.12, 0.95 + y * 0.8, fz - 0.045), 0, bw * 0.6, 0.06, Pal.MADERA)
			for i in 11: panel(k, Vector3(-bw * 0.4 + i * bw * 0.056, 1.2 + y * 0.8, fz - 0.05), 0, bw * 0.036, 0.3 + 0.16 * ((i * 7 + y) % 3) / 2.0, [Pal.CORAL, Pal.TURQUESA, Pal.CREMA, Pal.VERDE, Color("2f6fb5")][(i + y * 2) % 5])
		k.box(Vector3(bw * 0.36, 1.1, fz - 0.4), Vector3(1.1, 1.9, 0.7), Color("e23d3d")); panel(k, Vector3(bw * 0.36, 1.2, fz - 0.77), 0, 0.85, 1.4, Color(0.8, 0.95, 1, 0.8))
		PropKit.domino(d, Vector3(-bw * 0.28, 0.02, fz - 2.6), 0.2)
	else:
		var n := maxi(2, int(bw / 4))
		for i in n:
			var x := -bw / 2 + bw * (i + 0.5) / n
			if i == n / 2: door(k, Vector3(x, 0.1, fz), 1.7, 2.7, s.accent, Pal.CREMA)
			else: panel(k, Vector3(x, 1.85, fz - 0.03), 0, bw / n - 0.5, 2.1, Pal.CREMA); panel(k, Vector3(x, 1.85, fz - 0.05), 0, bw / n - 0.75, 1.85, Pal.VIDRIO)
	if s.kind != "taller": awning(k, Vector3(0, 3.7, fz), bw * 0.98, 1.7, s.accent, Pal.CREMA)
	for sd in [-1.0, 1.0]: window(k, Vector3(sd * bw / 2, 2.0, c.z), -sd * PI / 2, 1.4, 1.2, rng, Pal.CREMA)
	# Silueta reconocible sobre el techo
	var t := Vector3(-bw * 0.32, h + 1.5, fz + 0.2)
	match s.kind:
		"comida":
			k.cyl(t, 0.75, 0.95, 0.95, 10, Color("3a4046")); k.cyl(t + Vector3(0, 0.95, 0), 1.0, 1.0, 0.1, 10, Color("596168")); k.ball(t + Vector3(0, 1.05, 0), Vector3(0.85, 0.4, 0.85), Pal.SOL, 8, 4)
			for x in [-1.0, 1.0]: k.box(t + Vector3(x * 1.0, 0.7, 0), Vector3(0.3, 0.14, 0.3), Color("3a4046"))
			for i in 2: PropKit.silla(d, Vector3(bw * (0.2 + 0.2 * i), 0.15, fz - 1.1), PI, s.accent)
		"farmacia":
			var g := Color(0.15, 0.85, 0.5, 0.3)
			k.box(t + Vector3(0, 0.95, 0), Vector3(0.6, 1.8, 0.35), g); k.box(t + Vector3(0, 0.95, 0), Vector3(1.8, 0.6, 0.34), g)
		"colmado":
			k.cyl(t, 0.42, 0.42, 1.2, 9, Color("2f8f5a")); k.cyl(t + Vector3(0, 1.2, 0), 0.42, 0.15, 0.5, 9, Color("2f8f5a")); k.cyl(t + Vector3(0, 1.7, 0), 0.16, 0.16, 0.35, 9, Pal.SOL); k.cyl(t + Vector3(0, 0.35, 0), 0.44, 0.44, 0.5, 9, Pal.CREMA)
		"flores":
			for i in 6: k.ball(t + Vector3(cos(i * TAU / 6) * 0.62, 1.1 + sin(i * TAU / 6) * 0.62, 0), Vector3(0.42, 0.42, 0.2), s.accent, 6, 4)
			k.ball(t + Vector3(0, 1.1, -0.05), Vector3(0.4, 0.4, 0.28), Pal.SOL, 7, 4)
			for i in 5: PropKit.arbusto(d, Vector3(-bw * 0.4 + i * bw * 0.2, 0.15, fz - 1.5), rng)
		"papeleria":
			k.limb(t + Vector3(-1.0, 0.2, 0), t + Vector3(0.8, 1.5, 0), 0.26, 0.26, 6, Pal.SOL); k.limb(t + Vector3(0.8, 1.5, 0), t + Vector3(1.25, 1.83, 0), 0.26, 0.02, 6, Pal.CREMA); k.limb(t + Vector3(-1.3, -0.02, 0), t + Vector3(-1.0, 0.2, 0), 0.26, 0.26, 6, Color("e05592"))
		"super":
			k.box(t + Vector3(0, 0.7, 0), Vector3(1.5, 1.4, 0.8), Color("c98f56"), Vector2(1.15, 1.1))
			for i in 4: k.ball(t + Vector3(-0.5 + i * 0.34, 1.55, 0), Vector3.ONE * 0.3, [Pal.CORAL, Pal.VERDE, Pal.SOL, Pal.MANGO][i], 6, 4)
		"tecnologia": k.box(t + Vector3(0, 0.9, 0), Vector3(2.0, 1.3, 0.25), Pal.NEGRO); panel(k, t + Vector3(0, 0.9, -0.14), 0, 1.8, 1.1, Color(0.3, 0.88, 0.82, 0.3)); k.box(t + Vector3(0, 0.1, 0), Vector3(0.3, 0.4, 0.2), Pal.NEGRO)
		"empresa": k.box(t + Vector3(0, 0.75, 0), Vector3(1.4, 1.2, 1.2), Color("c98f56")); k.box(t + Vector3(0, 0.75, 0), Vector3(0.3, 1.22, 1.22), Pal.SOL)
	return {"p": Vector3(0, h + 0.65, fz - 0.33), "w": bw - 0.8}

static func _bomba(k: MeshKit, d: MeshKit, w: float, dep: float, s: ShopDef, cols: Array) -> Dictionary:
	k.flat(-w / 2, -dep / 2, w / 2, dep / 2, 0.03, Color("b9b6ad"))
	k.box(Vector3(0, 1.7, dep / 2 - 2.0), Vector3(w * 0.7, 3.4, 3.6), Pal.CREMA); cols.append([Vector3(0, 1.7, dep / 2 - 2.0), Vector3(w * 0.7, 3.4, 3.6)])
	panel(k, Vector3(0, 1.5, dep / 2 - 3.85), 0, w * 0.55, 2.2, Pal.VIDRIO); k.box(Vector3(0, 3.5, dep / 2 - 2.0), Vector3(w * 0.74, 0.35, 4.0), s.color)
	var z := -dep / 2 + 4.2
	k.box(Vector3(0, 5.0, z), Vector3(w * 0.8, 0.9, 6.4), s.color, Vector2.ONE, true); k.box(Vector3(0, 4.72, z), Vector3(w * 0.8 + 0.06, 0.2, 6.46), s.accent)
	for x in [-w * 0.2, w * 0.2]:
		k.box(Vector3(x, 4.52, z), Vector3(2.6, 0.06, 1.4), Color(1, 0.98, 0.9, 0.6), Vector2.ONE, true)
		k.cyl(Vector3(x * 1.55, 0, z), 0.18, 0.18, 4.6, 7, Pal.CREMA); k.box(Vector3(x, 0.12, z), Vector3(3.2, 0.24, 1.1), Color("dcd6c8"))
		k.box(Vector3(x, 1.05, z), Vector3(0.8, 1.7, 0.55), s.color); panel(k, Vector3(x, 1.45, z - 0.29), 0, 0.55, 0.4, Color(0.75, 0.95, 0.9, 0.3)); k.box(Vector3(x, 2.0, z), Vector3(0.9, 0.22, 0.62), Pal.CORAL)
		cols.append([Vector3(x, 0.9, z), Vector3(3.0, 1.8, 1.0)])
	return {"p": Vector3(0, 5.02, z - 3.27), "w": w * 0.6}
