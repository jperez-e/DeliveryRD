class_name CarKit
## Vehículos de tráfico originales. Frente en -Z, ruedas en el suelo.
const SPECS := {"carro": [1.75, 4.1, 9.5], "jeepeta": [1.9, 4.5, 9.5], "camioneta": [1.85, 5.0, 9.0], "guagua": [2.0, 5.6, 8.2], "reparto": [1.9, 5.2, 8.6], "motor": [0.8, 2.0, 10.0]}
const WEIGHTS := {"carro": 5.0, "jeepeta": 2.5, "camioneta": 1.6, "guagua": 1.4, "reparto": 1.0, "motor": 2.8}

static func build(kind: String, col: Color, rng: RandomNumberGenerator) -> Array:
	var k := MeshKit.new(); var br := MeshKit.new()
	var s: Array = SPECS[kind]; var w: float = s[0]; var l: float = s[1]
	var gl := Color(0.24, 0.36, 0.44); var dk := col.darkened(0.25)
	var wh := func(x: float, z: float, r: float) -> void: k.wheel(Vector3(x, r, z), r, 0.22, Pal.NEGRO, Color("c3c9cd"), 10)
	match kind:
		"carro":
			k.box(Vector3(0, 0.58, 0), Vector3(w, 0.5, l), col, Vector2(0.96, 0.98)); k.box(Vector3(0, 0.86, 0.05), Vector3(w * 0.95, 0.1, l * 0.94), col, Vector2(0.94, 0.94))
			k.box(Vector3(0, 1.16, 0.25), Vector3(w * 0.88, 0.52, l * 0.52), gl, Vector2(0.84, 0.7)); k.box(Vector3(0, 1.44, 0.25), Vector3(w * 0.76, 0.06, l * 0.38), col)
			if rng.randf() < 0.4: k.box(Vector3(0, 1.56, 0.2), Vector3(0.75, 0.2, 0.3), Pal.SOL)
		"jeepeta":
			k.box(Vector3(0, 0.75, 0), Vector3(w, 0.7, l), col, Vector2(0.97, 0.98)); k.box(Vector3(0, 1.38, 0.35), Vector3(w * 0.92, 0.6, l * 0.68), gl, Vector2(0.9, 0.88)); k.box(Vector3(0, 1.7, 0.35), Vector3(w * 0.84, 0.08, l * 0.6), col); k.box(Vector3(0, 0.42, 0), Vector3(w + 0.06, 0.16, l + 0.1), Pal.NEGRO)
			for x in [-0.65, 0.65]: k.box(Vector3(x, 1.8, 0.35), Vector3(0.06, 0.08, l * 0.5), Pal.METAL)
		"camioneta":
			k.box(Vector3(0, 0.72, 0), Vector3(w, 0.55, l), col, Vector2(0.97, 0.99)); k.box(Vector3(0, 1.28, -0.35), Vector3(w * 0.9, 0.62, 1.7), gl, Vector2(0.86, 0.74)); k.box(Vector3(0, 1.62, -0.35), Vector3(w * 0.78, 0.07, 1.25), col)
			for x in [-0.87, 0.87]: k.box(Vector3(x, 1.08, 1.55), Vector3(0.09, 0.3, 1.8), col)
			k.box(Vector3(0, 1.08, 2.42), Vector3(w * 0.95, 0.3, 0.08), col); k.flat(-0.82, 0.65, 0.82, 2.38, 1.0, dk)
			for i in 5: k.ball(Vector3(rng.randf_range(-0.5, 0.5), 1.2, rng.randf_range(0.95, 2.1)), Vector3.ONE * 0.27, [Pal.VERDE, Pal.MANGO, Color("d9c04a")][i % 3], 6, 4)
		"guagua":
			k.box(Vector3(0, 1.2, 0), Vector3(w, 1.65, l), col, Vector2(0.94, 0.95)); k.box(Vector3(0, 1.55, 0.1), Vector3(w + 0.02, 0.6, l * 0.84), gl); k.box(Vector3(0, 1.55, -l / 2 + 0.08), Vector3(w * 0.88, 0.7, 0.14), gl); k.box(Vector3(0, 0.95, 0), Vector3(w + 0.04, 0.2, l + 0.04), Pal.CREMA)
			for i in 3: k.box(Vector3(rng.randf_range(-0.4, 0.4), 2.2, -1.2 + i * 1.2), Vector3(1.0, 0.35, 0.8), Pal.CASAS[rng.randi() % 12])
		"reparto":
			k.box(Vector3(0, 0.85, -l / 2 + 0.85), Vector3(w * 0.96, 0.9, 1.7), col); k.box(Vector3(0, 1.55, -l / 2 + 1.05), Vector3(w * 0.92, 0.6, 1.3), gl, Vector2(0.9, 0.75)); k.box(Vector3(0, 1.4, 0.85), Vector3(w, 1.9, l - 1.8), Pal.CREMA); k.box(Vector3(0, 1.4, 0.85), Vector3(w + 0.03, 0.4, l - 1.9), col); k.box(Vector3(0, 0.45, 0.4), Vector3(w * 0.9, 0.2, l * 0.85), Pal.NEGRO)
		"motor":
			var m := MotoModel.new()
			m.build("urbana", {"paint": col, "helmet": [Pal.CASAS[rng.randi() % 12], Pal.NEGRO], "shirt": [Pal.CASAS[rng.randi() % 12], Color("3a4a63")], "box": [col, col]}, false)
			var out := MeshKit.new()
			_flatten(m, Transform3D.IDENTITY, out)
			m.free()
			br.box(Vector3(0, 0.8, 0.8), Vector3(0.16, 0.08, 0.05), Color(1, 0.12, 0.08, 0.3))
			return [out.commit(), br.commit()]
	var z := l * 0.32; var r := 0.33 if kind == "carro" else 0.38
	for x in [-w / 2 + 0.08, w / 2 - 0.08]:
		wh.call(x, -z, r); wh.call(x, z, r)
		k.box(Vector3(x * 0.8, 0.72, -l / 2 - 0.01), Vector3(0.32, 0.16, 0.05), Color(1, 0.96, 0.8, 0.6)); k.box(Vector3(x * 0.85, 0.75, l / 2 + 0.0), Vector3(0.26, 0.16, 0.05), Color("8d1f1a")); br.box(Vector3(x * 0.85, 0.75, l / 2 + 0.03), Vector3(0.28, 0.18, 0.05), Color(1, 0.12, 0.08, 0.3))
	k.box(Vector3(0, 0.5, l / 2 + 0.02), Vector3(0.45, 0.14, 0.03), Pal.CREMA)
	return [k.commit(), br.commit()]

static func _flatten(n: Node, x: Transform3D, out: MeshKit) -> void:
	for c in n.get_children():
		if not c is Node3D or not c.visible: continue
		var t: Transform3D = x * c.transform
		if c is MeshInstance3D and c.mesh and c.mesh.get_surface_count() > 0:
			var a: Array = c.mesh.surface_get_arrays(0); var i0 := out.v.size()
			for i in a[Mesh.ARRAY_VERTEX].size():
				out.v.append(t * a[Mesh.ARRAY_VERTEX][i]); out.n.append((t.basis * a[Mesh.ARRAY_NORMAL][i]).normalized()); out.c.append(a[Mesh.ARRAY_COLOR][i]); out.u.append(Vector2.ZERO)
			for i in a[Mesh.ARRAY_INDEX]: out.ix.append(i0 + i)
		_flatten(c, t, out)
