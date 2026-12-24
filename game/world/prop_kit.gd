class_name PropKit
## Utilería urbana. Todas las funciones dibujan en el MeshKit usando su transformación actual.

static func palma(k: MeshKit, p: Vector3, h: float, rng: RandomNumberGenerator) -> void:
	var bend := Vector3(rng.randf_range(-0.8, 0.8), 0, rng.randf_range(-0.8, 0.8))
	var a := p; var r := 0.2
	for i in 3:
		var t := (i + 1) / 3.0
		var b := p + bend * t * t + Vector3(0, h * t, 0)
		k.sway = 0.04 * t
		k.limb(a, b, r, r * 0.8, 6, Color("b09a78").darkened(0.05 * i), false)
		a = b; r *= 0.8
	var o := rng.randf() * TAU
	for i in 8:
		var an := o + TAU * i / 8.0
		var d := Vector3(cos(an), 0, sin(an)); var s := Vector3(-d.z, 0, d.x) * 0.36
		var L := rng.randf_range(2.0, 2.6)
		var c := Pal.HOJA if i % 2 == 0 else Color("5fae4a")
		var m := a + d * L * 0.5 + Vector3(0, 0.45, 0); var e := a + d * L + Vector3(0, -0.65, 0)
		k.sway = 0.14
		k.poly([a, m + s, m], c); k.poly([a, m, m - s], c.darkened(0.12)); k.poly([m, m + s, e], c); k.poly([m, e, m - s], c.darkened(0.12))
		k.poly([m, m + s, a], c.darkened(0.3)); k.poly([m - s, m, a], c.darkened(0.35)); k.poly([e, m + s, m], c.darkened(0.3)); k.poly([m - s, e, m], c.darkened(0.35))
	k.sway = 0.05
	for i in 3: k.ball(a + Vector3(cos(i * 2.1) * 0.2, -0.16, sin(i * 2.1) * 0.2), Vector3.ONE * 0.14, Color("8d6b3a"), 5, 3)
	k.sway = 0.0

static func arbol(k: MeshKit, p: Vector3, s: float, rng: RandomNumberGenerator, flor := false) -> void:
	k.cyl(p, 0.16 * s, 0.11 * s, 1.9 * s, 6, Pal.TRONCO, false)
	k.sway = 0.07 * s
	var hoja := Color("ef4f2f") if flor else (Pal.HOJA if rng.randf() < 0.5 else Color("5aa84c"))
	var o := p + Vector3(0, 2.5 * s, 0)
	if flor:
		k.ball(o, Vector3(1.9, 0.75, 1.9) * s, hoja, 8, 4, Pal.HOJA2); k.ball(o + Vector3(0.7, 0.45, 0.3) * s, Vector3(1.1, 0.55, 1.1) * s, Color("ff6d3a"), 7, 4)
	else:
		k.ball(o, Vector3(1.25, 1.05, 1.25) * s, hoja, 7, 4, hoja.darkened(0.18)); k.ball(o + Vector3(-0.5, 0.6, 0.35) * s, Vector3.ONE * 0.75 * s, hoja.lightened(0.1), 6, 4)
	k.sway = 0.0

static func arbusto(k: MeshKit, p: Vector3, rng: RandomNumberGenerator) -> void:
	k.sway = 0.02
	var c := Pal.HOJA2 if rng.randf() < 0.6 else Color("63a347")
	k.ball(p + Vector3(0, 0.25, 0), Vector3(0.5, 0.42, 0.45), c, 6, 3)
	if rng.randf() < 0.45:
		var f: Color = [Color("ff5d7a"), Color("ffd23f"), Color("ff8f3a")][rng.randi() % 3]
		for i in 3: k.box(p + Vector3(cos(i * 2.2) * 0.33, 0.5, sin(i * 2.2) * 0.3), Vector3.ONE * 0.11, f)
	k.sway = 0.0

static func farola(k: MeshKit, p: Vector3, yaw: float) -> Vector3:
	var b := Basis(Vector3.UP, yaw)
	k.cyl(p, 0.09, 0.06, 5.6, 6, Color("3f5560"), false); k.box(p + Vector3(0, 0.2, 0), Vector3(0.28, 0.4, 0.28), Color("33464f"))
	var e := p + b * Vector3(0, 5.75, -1.7)
	k.limb(p + Vector3(0, 5.5, 0), e, 0.05, 0.04, 5, Color("3f5560"), false)
	k.box(e, Vector3(0.3, 0.1, 0.55), Color("3f5560")); k.box(e - Vector3(0, 0.06, 0), Vector3(0.22, 0.04, 0.42), Color(1, 0.9, 0.65, 0.6), Vector2.ONE, true)
	return e

static func poste(k: MeshKit, p: Vector3, yaw: float, trafo: bool) -> void:
	k.cyl(p, 0.13, 0.09, 7.4, 6, Color("a59a86"), false)
	k.limb(p + Basis(Vector3.UP, yaw) * Vector3(0, 7.0, -0.8), p + Basis(Vector3.UP, yaw) * Vector3(0, 7.0, 0.8), 0.05, 0.05, 4, Pal.MADERA)
	if trafo: k.cyl(p + Basis(Vector3.UP, yaw) * Vector3(0.28, 5.7, 0), 0.2, 0.2, 0.7, 7, Color("8d979c"))

static func cable(k: MeshKit, a: Vector3, b: Vector3, sag: float) -> void:
	var q := a
	for i in 5:
		var t := (i + 1) / 5.0
		var r := a.lerp(b, t) - Vector3(0, sag * 4 * t * (1 - t), 0)
		var w := Vector3(0, 0.022, 0)
		k.quad(q - w, r - w, r + w, q + w, Pal.NEGRO); k.quad(r - w, q - w, q + w, r + w, Pal.NEGRO)
		q = r

static func banco(k: MeshKit, p: Vector3, yaw: float) -> void:
	var o := k.xf; k.xf = o * Transform3D(Basis(Vector3.UP, yaw), p)
	k.box(Vector3(0, 0.44, 0), Vector3(1.6, 0.07, 0.42), Pal.MADERA); k.box(Vector3(0, 0.75, 0.2), Vector3(1.6, 0.3, 0.05), Pal.MADERA)
	for x in [-0.65, 0.65]: k.box(Vector3(x, 0.22, 0), Vector3(0.08, 0.44, 0.4), Color("4b5a62"))
	k.xf = o

static func silla(k: MeshKit, p: Vector3, yaw: float, c: Color) -> void:
	var o := k.xf; k.xf = o * Transform3D(Basis(Vector3.UP, yaw), p)
	k.box(Vector3(0, 0.42, 0), Vector3(0.42, 0.05, 0.42), c); k.box(Vector3(0, 0.68, 0.2), Vector3(0.42, 0.48, 0.04), c)
	for x in [-0.17, 0.17]: k.box(Vector3(x, 0.2, 0), Vector3(0.05, 0.4, 0.38), c.darkened(0.12))
	k.xf = o

## Mesa de dominó con cuatro sillas plásticas: infaltable frente a un colmado.
static func domino(k: MeshKit, p: Vector3, yaw: float) -> void:
	var o := k.xf; k.xf = o * Transform3D(Basis(Vector3.UP, yaw), p)
	k.box(Vector3(0, 0.7, 0), Vector3(0.85, 0.05, 0.85), Color("3f8f5a")); k.cyl(Vector3.ZERO, 0.05, 0.05, 0.7, 5, Pal.MADERA)
	for i in 6: k.box(Vector3(-0.25 + i * 0.1, 0.74, -0.02 + 0.04 * (i % 2)), Vector3(0.085, 0.02, 0.045), Color("fffbea"))
	for i in 4: silla(k, Vector3(sin(i * PI / 2), 0, cos(i * PI / 2)) * 0.78, i * PI / 2, [Color("e23d3d"), Color("f4f4ee"), Color("2f86c9"), Color("ffd23f")][i])
	k.xf = o

static func zafacon(k: MeshKit, p: Vector3) -> void:
	k.cyl(p, 0.24, 0.28, 0.75, 8, Color("2e8f7f")); k.cyl(p + Vector3(0, 0.75, 0), 0.3, 0.26, 0.09, 8, Color("25786b"))

static func contenedor(k: MeshKit, p: Vector3, yaw: float, c: Color) -> void:
	var o := k.xf; k.xf = o * Transform3D(Basis(Vector3.UP, yaw), p)
	k.box(Vector3(0, 1.3, 0), Vector3(2.4, 2.6, 6.0), c)
	for i in 7:
		for x in [-1.22, 1.22]: k.box(Vector3(x, 1.3, -2.6 + i * 0.86), Vector3(0.05, 2.4, 0.3), c.darkened(0.12))
	for x in [-0.6, 0.6]: k.box(Vector3(x, 1.3, -3.02), Vector3(1.05, 2.3, 0.05), c.lightened(0.12)); k.box(Vector3(x * 0.3, 1.3, -3.06), Vector3(0.05, 2.2, 0.04), Pal.METAL)
	k.xf = o

static func tinaco(k: MeshKit, p: Vector3) -> void:
	k.box(p + Vector3(0, 0.25, 0), Vector3(1.0, 0.5, 1.0), Color("b9b3a6")); k.cyl(p + Vector3(0, 0.5, 0), 0.5, 0.46, 0.95, 9, Color("2c3a44")); k.cyl(p + Vector3(0, 1.45, 0), 0.46, 0.16, 0.2, 9, Color("2c3a44"))

static func sombrilla(k: MeshKit, p: Vector3, c: Color) -> void:
	k.cyl(p, 0.035, 0.035, 2.1, 5, Pal.CREMA, false)
	var t := p + Vector3(0, 2.5, 0)
	for i in 8:
		var a := TAU * i / 8; var b := TAU * (i + 1) / 8
		var q := p + Vector3(sin(a) * 1.4, 2.0, cos(a) * 1.4); var r := p + Vector3(sin(b) * 1.4, 2.0, cos(b) * 1.4)
		k.poly([q, r, t], c if i % 2 == 0 else Pal.CREMA); k.poly([r, q, t], c.darkened(0.35))

static func valla(k: MeshKit, p: Vector3, yaw: float, w := 3.0) -> void:
	var o := k.xf; k.xf = o * Transform3D(Basis(Vector3.UP, yaw), p)
	for x in [-w / 2 + 0.2, w / 2 - 0.2]: k.box(Vector3(x, 0.55, 0), Vector3(0.1, 1.1, 0.1), Pal.METAL); k.box(Vector3(x, 0.05, 0), Vector3(0.12, 0.1, 0.9), Pal.METAL)
	var n := int(w / 0.5)
	for y in [0.55, 0.95]:
		for i in n: k.box(Vector3(-w / 2 + (i + 0.5) * w / n, y, 0), Vector3(w / n, 0.24, 0.06), Pal.CORAL if (i + int(y * 10)) % 2 == 0 else Pal.CREMA)
	k.box(Vector3(0, 1.16, 0), Vector3(0.16, 0.16, 0.16), Color(1, 0.6, 0.1, 0.3))
	k.xf = o
