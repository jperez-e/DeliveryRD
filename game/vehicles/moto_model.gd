class_name MotoModel
extends Node3D
## Motocicleta y repartidor construidos por código. Solo dibuja: recibe la postura desde fuera.
## Frente = -Z. El origen está en el suelo, entre las ruedas.

const SHAPES := {
	"urbana": {"base": 0.64, "r": 0.31, "w": 0.1, "seat": 0.80, "bar": 1.08, "bar_z": -0.42, "hip_z": 0.22, "lean": 0.12},
	"carga": {"base": 0.70, "r": 0.31, "w": 0.13, "seat": 0.80, "bar": 1.10, "bar_z": -0.46, "hip_z": 0.12, "lean": 0.04},
	"deportiva": {"base": 0.69, "r": 0.32, "w": 0.15, "seat": 0.82, "bar": 0.94, "bar_z": -0.46, "hip_z": 0.26, "lean": 0.55}}

var tilt := Node3D.new()       ## inclinación lateral
var chassis := Node3D.new()    ## suspensión
var fork := Node3D.new()
var front := MeshInstance3D.new()
var rear := MeshInstance3D.new()
var rider := Node3D.new()
var torso := Node3D.new()
var head := MeshInstance3D.new()
var leg_ride := MeshInstance3D.new()
var leg_foot := MeshInstance3D.new()
var brake_light := MeshInstance3D.new()
var cargo := MeshInstance3D.new()
var shape: Dictionary
var style := "urbana"
var _bob := 0.0
var _bob_v := 0.0
var _foot := 0.0

func _init() -> void:
	add_child(tilt)
	for x in [chassis, rear]: tilt.add_child(x)
	chassis.add_child(fork); fork.add_child(front)
	chassis.add_child(rider); rider.add_child(torso); torso.add_child(head)
	rider.add_child(leg_ride); rider.add_child(leg_foot)
	chassis.add_child(brake_light); chassis.add_child(cargo)

## look: paint, design(shape,color), helmet[c1,c2,shape], shirt[c1,c2], bag[c1,c2], box[c1,c2]; npc sin mochila
func build(p_style: String, look: Dictionary, with_box := false) -> void:
	style = p_style
	shape = SHAPES[style]
	for old in chassis.get_children():
		if old.has_meta("m"): old.free()
	var k := MeshKit.new()
	_body(k, look)
	var body := MeshInstance3D.new(); body.set_meta("m", 1); body.mesh = k.commit(); chassis.add_child(body)
	var f := MeshKit.new(); _fork(f, look); 
	for old in fork.get_children(): if old != front: old.free()
	var fm := MeshInstance3D.new(); fm.mesh = f.commit(); fork.add_child(fm)
	fork.position = Vector3(0, shape.bar - 0.12, shape.bar_z + 0.04)
	fork.rotation.x = 0.0
	var wk := MeshKit.new()
	var rim := Color("c9ced2") if style != "deportiva" else Color("ffb21e")
	wk.wheel(Vector3.ZERO, shape.r, shape.w, Pal.NEGRO, rim)
	for i in 3: wk.box(Vector3.ZERO, Vector3(shape.w + 0.03, shape.r * 1.2, 0.035).rotated(Vector3.RIGHT, 0), Pal.METAL)
	var wm := wk.commit()
	front.mesh = wm; rear.mesh = wm
	front.position = Vector3(0, shape.r, -shape.base) - fork.position
	rear.position = Vector3(0, shape.r, shape.base)
	_rider(look)
	var bl := MeshKit.new(); bl.box(Vector3(0, shape.seat + 0.02, shape.base + 0.13), Vector3(0.17, 0.08, 0.05), Color(1, 0.12, 0.08, 0.3)); brake_light.mesh = bl.commit()
	brake_light.visible = false
	set_box(look, with_box)

func set_box(look: Dictionary, on: bool, count := 1) -> void:
	cargo.visible = on
	if not on: return
	var k := MeshKit.new()
	var c1: Color = look.box[0]; var c2: Color = look.box[1]
	var z: float = shape.base - 0.02
	if style == "carga":
		k.box(Vector3(0, shape.seat + 0.36, z - 0.1), Vector3(0.66, 0.56, 0.72), c1); k.box(Vector3(0, shape.seat + 0.66, z - 0.1), Vector3(0.7, 0.06, 0.76), c2)
		k.box(Vector3(0, shape.seat + 0.36, z + 0.265), Vector3(0.36, 0.2, 0.012), c2)
	else:
		k.box(Vector3(0, shape.seat + 0.29, z + 0.02), Vector3(0.44, 0.4, 0.42), c1); k.box(Vector3(0, shape.seat + 0.51, z + 0.02), Vector3(0.48, 0.05, 0.46), c2)
		k.box(Vector3(0, shape.seat + 0.29, z + 0.235), Vector3(0.24, 0.14, 0.012), c2)
	cargo.mesh = k.commit()

func _body(k: MeshKit, look: Dictionary) -> void:
	var p: Color = look.paint
	var pd := p.darkened(0.22)
	var s: float = shape.seat; var b: float = shape.base; var r: float = shape.r
	# Motor, basculante, escape
	k.box(Vector3(0, r + 0.12, -0.05), Vector3(0.24, 0.3, 0.38), Color("8b9299"), Vector2(0.85, 0.85))
	for i in 3: k.box(Vector3(0, r + 0.2 + i * 0.05, -0.12), Vector3(0.29, 0.018, 0.26), Color("5f666c"))
	k.limb(Vector3(0.1, r, b), Vector3(0.09, r + 0.08, 0.1), 0.035, 0.04, 5, Pal.METAL); k.limb(Vector3(-0.1, r, b), Vector3(-0.09, r + 0.08, 0.1), 0.035, 0.04, 5, Pal.METAL)
	k.limb(Vector3(0.12, r + 0.1, -0.2), Vector3(0.16, r - 0.05, 0.1), 0.03, 0.035, 6, Color("a9b0b5")); k.limb(Vector3(0.16, r - 0.05, 0.1), Vector3(0.19, r + 0.12, b + 0.12), 0.05, 0.062, 7, Color("c3c9cd"))
	k.limb(Vector3(0.11, r + 0.02, b - 0.02), Vector3(0.1, s - 0.12, 0.42), 0.028, 0.03, 5, Pal.SOL if style != "urbana" else Pal.METAL); k.limb(Vector3(-0.11, r + 0.02, b - 0.02), Vector3(-0.1, s - 0.12, 0.42), 0.028, 0.03, 5, Pal.SOL if style != "urbana" else Pal.METAL)
	k.box(Vector3(0, r + 0.02, -0.02), Vector3(0.5, 0.03, 0.06), Pal.NEGRO)
	# Guardabarros trasero y luz
	k.box(Vector3(0, r * 2 + 0.05, b + 0.02), Vector3(0.17, 0.03, 0.42), pd); k.box(Vector3(0, s - 0.04, b + 0.12), Vector3(0.18, 0.09, 0.05), Color("8d1f1a"))
	k.box(Vector3(0, r * 2 - 0.08, b + 0.25), Vector3(0.17, 0.11, 0.01), Pal.CREMA)
	match style:
		"urbana":
			k.box(Vector3(0, s - 0.03, -0.12), Vector3(0.27, 0.23, 0.42), p, Vector2(0.62, 0.8)); k.box(Vector3(0, s - 0.17, 0.02), Vector3(0.2, 0.16, 0.5), Pal.NEGRO)
			k.box(Vector3(0, s - 0.02, 0.36), Vector3(0.24, 0.09, 0.62), Pal.NEGRO, Vector2(0.85, 0.96)); k.box(Vector3(0, s - 0.13, 0.36), Vector3(0.23, 0.14, 0.44), p, Vector2(1, 1.1))
			k.box(Vector3(0, s + 0.02, 0.72), Vector3(0.26, 0.025, 0.22), Pal.METAL)
		"carga":
			k.box(Vector3(0, s - 0.03, -0.16), Vector3(0.32, 0.26, 0.42), p, Vector2(0.7, 0.8)); k.box(Vector3(0, s - 0.18, 0.02), Vector3(0.24, 0.18, 0.56), Pal.NEGRO)
			k.box(Vector3(0, s - 0.02, 0.18), Vector3(0.28, 0.1, 0.42), Color("5a3b28"), Vector2(0.9, 0.96))
			k.box(Vector3(0, s + 0.04, b - 0.1), Vector3(0.68, 0.035, 0.76), Pal.METAL)
			for x in [-0.3, 0.3]: k.box(Vector3(x, s - 0.14, b - 0.02), Vector3(0.12, 0.32, 0.44), pd); k.limb(Vector3(x * 0.6, r + 0.1, -0.32), Vector3(x, r + 0.32, -0.34), 0.02, 0.02, 5, Pal.METAL)
			for x in [-0.27, 0.27]: k.limb(Vector3(x, r - 0.04, -0.34), Vector3(x, r + 0.42, -0.3), 0.022, 0.022, 5, Pal.METAL)
		"deportiva":
			k.box(Vector3(0, s - 0.01, -0.14), Vector3(0.33, 0.24, 0.46), p, Vector2(0.55, 0.75)); k.box(Vector3(0, s - 0.24, -0.2), Vector3(0.3, 0.3, 0.52), pd, Vector2(1.1, 0.9))
			k.poly([Vector3(0.16, s - 0.1, -0.44), Vector3(0.17, r + 0.02, -0.2), Vector3(0.16, r + 0.06, 0.16), Vector3(0.16, s - 0.1, 0.05)], p); k.poly([Vector3(-0.16, s - 0.1, 0.05), Vector3(-0.16, r + 0.06, 0.16), Vector3(-0.17, r + 0.02, -0.2), Vector3(-0.16, s - 0.1, -0.44)], p)
			k.box(Vector3(0, s, 0.26), Vector3(0.24, 0.07, 0.38), Pal.NEGRO)
			k.box(Vector3(0, s + 0.06, 0.62), Vector3(0.22, 0.12, 0.42), p, Vector2(0.6, 0.85)); k.box(Vector3(0, s - 0.03, 0.55), Vector3(0.2, 0.1, 0.4), pd)
	# Diseño pintado sobre el tanque
	var d: Color = look.get("design_color", Color.WHITE)
	match look.get("design", ""):
		"franja": k.box(Vector3(0, s + 0.095, -0.13), Vector3(0.06, 0.014, 0.35), d); k.box(Vector3(0, s - 0.06, -0.12), Vector3(0.285, 0.045, 0.4), d)
		"doble":
			for x in [-0.045, 0.045]: k.box(Vector3(x, s + 0.095, -0.13), Vector3(0.035, 0.014, 0.35), d)
			for y in [-0.09, -0.02]: k.box(Vector3(0, s + y, -0.12), Vector3(0.29, 0.022, 0.38), d)
		"llamas":
			for i in 4:
				var z := -0.32 + i * 0.1
				for x in [-1.0, 1.0]:
					var q := [Vector3(x * 0.165, s - 0.12, z), Vector3(x * 0.165, s - 0.12, z + 0.1), Vector3(x * 0.15, s + 0.03 - (i % 2) * 0.05, z + 0.14)]
					if x > 0: q.reverse()
					k.poly(q, d if i % 2 == 0 else look.get("design_color2", Pal.CORAL)); q.reverse(); k.poly(q, d)

func _fork(k: MeshKit, look: Dictionary) -> void:
	# Coordenadas relativas al eje de dirección
	var o := Vector3(0, shape.bar - 0.12, shape.bar_z + 0.04)
	var ax := Vector3(0, shape.r, -shape.base) - o
	for x in [-0.085, 0.085]: k.limb(ax + Vector3(x, 0, 0), Vector3(x, 0.06, 0), 0.026, 0.03, 6, Color("b9c0c5"))
	k.box(ax + Vector3(0, shape.r + 0.03, 0.02), Vector3(shape.w + 0.05, 0.03, 0.4), look.paint)
	var hy := 0.12
	k.limb(Vector3(-0.34, hy, 0.06), Vector3(0.34, hy, 0.06), 0.018, 0.018, 5, Pal.NEGRO)
	for x in [-0.3, 0.3]:
		k.limb(Vector3(x - 0.05, hy, 0.06), Vector3(x + 0.05, hy, 0.06), 0.03, 0.03, 6, Color("15181b"))
		k.limb(Vector3(x * 0.8, hy, 0.04), Vector3(x * 0.95, hy + 0.17, 0.0), 0.009, 0.009, 4, Pal.NEGRO); k.box(Vector3(x * 0.97, hy + 0.2, 0.0), Vector3(0.12, 0.07, 0.025), Pal.NEGRO)
	if style == "deportiva":
		k.box(Vector3(0, 0.0, -0.13), Vector3(0.36, 0.3, 0.3), look.paint, Vector2(0.6, 0.5)); k.box(Vector3(0, 0.19, -0.1), Vector3(0.22, 0.14, 0.1), Color(0.3, 0.42, 0.5), Vector2(0.5, 0.3))
		for x in [-0.08, 0.08]: k.box(Vector3(x, -0.03, -0.285), Vector3(0.09, 0.06, 0.02), Color(1, 0.95, 0.75, 0.3))
	else:
		k.limb(Vector3(0, 0.0, -0.06), Vector3(0, 0.0, -0.18), 0.075, 0.1, 8, Pal.NEGRO, false); k.limb(Vector3(0, 0, -0.165), Vector3(0, 0, -0.185), 0.095, 0.09, 8, Color(1, 0.95, 0.75, 0.3))
		if style == "carga": k.box(Vector3(0, 0.27, -0.12), Vector3(0.4, 0.3, 0.02), Color(0.62, 0.78, 0.84), Vector2(0.7, 1), true)

func _rider(look: Dictionary) -> void:
	var skin: Color = look.get("skin", Color("8a5a3c"))
	var sh: Color = look.shirt[0]; var pants: Color = look.shirt[1]
	var hip := Vector3(0, shape.seat + 0.1, shape.hip_z)
	torso.position = hip
	torso.rotation.x = -shape.lean
	for old in torso.get_children(): if old != head: old.free()
	var k := MeshKit.new()
	k.box(Vector3(0, 0.06, 0), Vector3(0.31, 0.2, 0.23), pants); k.box(Vector3(0, 0.33, 0), Vector3(0.33, 0.42, 0.22), sh, Vector2(1.2, 1.05))
	k.box(Vector3(0, 0.555, 0), Vector3(0.16, 0.06, 0.15), skin)
	# Brazos hasta el manillar, en el espacio del torso
	var inv := Transform3D(Basis(Vector3.RIGHT, -shape.lean), hip).affine_inverse()
	for x in [-1.0, 1.0]:
		var shoulder := Vector3(x * 0.205, 0.48, 0)
		var hand: Vector3 = inv * (Vector3(x * 0.3, shape.bar + 0.02, shape.bar_z + 0.1))
		var elbow := (shoulder + hand) * 0.5 + Vector3(x * 0.1, -0.09, 0.03)
		k.limb(shoulder, elbow, 0.066, 0.055, 6, sh); k.limb(elbow, hand, 0.05, 0.04, 6, skin); k.ball(hand, Vector3.ONE * 0.05, Pal.NEGRO, 5, 3)
	if look.has("bag"):
		k.box(Vector3(0, 0.34, 0.2), Vector3(0.34, 0.42, 0.19), look.bag[0], Vector2(0.9, 0.9)); k.box(Vector3(0, 0.3, 0.3), Vector3(0.24, 0.16, 0.03), look.bag[1])
		for x in [-0.12, 0.12]: k.box(Vector3(x, 0.36, -0.115), Vector3(0.045, 0.36, 0.012), look.bag[0])
	var t := MeshInstance3D.new(); t.mesh = k.commit(); torso.add_child(t)
	var h := MeshKit.new()
	var c1: Color = look.helmet[0]; var c2: Color = look.helmet[1]
	h.ball(Vector3(0, 0.13, 0.01), Vector3(0.165, 0.175, 0.185), c1, 9, 6); h.box(Vector3(0, 0.12, -0.13), Vector3(0.24, 0.11, 0.1), Color(0.12, 0.17, 0.22), Vector2(0.95, 0.8)); h.box(Vector3(0, 0.03, -0.12), Vector3(0.2, 0.07, 0.1), c1)
	match look.helmet[2] if look.helmet.size() > 2 else "":
		"franja": h.box(Vector3(0, 0.215, 0.02), Vector3(0.07, 0.19, 0.33), c2, Vector2(1, 0.6))
		"cresta":
			for i in 5: h.box(Vector3(0, 0.3 - absf(i - 1.5) * 0.02, -0.1 + i * 0.065), Vector3(0.035, 0.1, 0.05), c2, Vector2(0.5, 0.5))
	head.mesh = h.commit(); head.position = Vector3(0, 0.575, -0.01)
	head.rotation.x = shape.lean * 0.85
	var foot_r := Vector3(0.23, shape.r + 0.06, -0.02)
	leg_ride.mesh = _leg(hip, Vector3(-foot_r.x, foot_r.y, foot_r.z), -1, pants).commit()
	leg_foot.mesh = _leg(hip, Vector3(-0.4, 0.07, 0.08), -1, pants).commit()
	leg_foot.visible = false
	var rl := MeshInstance3D.new(); rl.mesh = _leg(hip, foot_r, 1, pants).commit()
	for old in rider.get_children(): if not old in [torso, leg_ride, leg_foot]: old.free()
	rider.add_child(rl)

func _leg(hip: Vector3, foot: Vector3, x: float, col: Color) -> MeshKit:
	var k := MeshKit.new()
	var h := hip + Vector3(x * 0.1, 0.03, -0.02)
	var knee := Vector3(x * 0.25, lerpf(h.y, foot.y, 0.22), minf(h.z, foot.z) - 0.3)
	if foot.y < 0.2: knee = (h + foot) * 0.5 + Vector3(x * 0.04, 0.03, -0.13)
	k.limb(h, knee, 0.09, 0.07, 6, col); k.limb(knee, foot + Vector3(0, 0.05, 0.02), 0.068, 0.05, 6, col)
	k.box(foot + Vector3(0, 0.0, -0.05), Vector3(0.1, 0.09, 0.26), Color("f0ede4"), Vector2(0.9, 0.85))
	return k

func kick(f: float) -> void: _bob_v -= f

## Actualiza la postura. sp en m/s, steer -1..1
func pose(dt: float, lean: float, pitch: float, steer: float, sp: float, braking: bool) -> void:
	tilt.rotation = Vector3(pitch, 0, -lean)
	fork.rotation.y = -steer * lerpf(0.55, 0.1, clampf(absf(sp) / 14.0, 0, 1))
	var spin := sp / float(shape.r) * dt
	front.rotate_x(-spin); rear.rotate_x(-spin)
	_bob_v += (-_bob * 170.0 - _bob_v * 13.0) * dt
	_bob = clampf(_bob + _bob_v * dt, -0.12, 0.1)
	chassis.position.y = _bob
	torso.rotation = Vector3(-shape.lean - clampf(absf(sp) * 0.006, 0, 0.14), 0, lean * 0.22)
	head.rotation = Vector3(shape.lean * 0.85 + 0.08, -steer * 0.38, lean * 0.45)
	brake_light.visible = braking
	_foot = move_toward(_foot, 1.0 if absf(sp) < 0.7 else 0.0, dt * 6)
	leg_foot.visible = _foot > 0.5; leg_ride.visible = not leg_foot.visible
	rider.rotation.z = _foot * 0.05
