class_name MeshKit
extends RefCounted
## Constructor de mallas low-poly con color por vértice y sombreado plano.
## Los polígonos se dan en sentido antihorario vistos desde fuera.

const MAT := preload("res://world/mundo.tres")

var v := PackedVector3Array()
var n := PackedVector3Array()
var c := PackedColorArray()
var u := PackedVector2Array()
var ix := PackedInt32Array()
var xf := Transform3D.IDENTITY
var sway := 0.0
var ground := 0.0

func at(p: Vector3, yaw := 0.0) -> MeshKit:
	xf = Transform3D(Basis(Vector3.UP, yaw), p)
	return self

func poly(pts: Array, col: Color) -> void:
	var i0 := v.size()
	var nn: Vector3 = (xf.basis * ((pts[1] - pts[0]).cross(pts[2] - pts[0]))).normalized()
	for p in pts:
		v.append(xf * p)
		n.append(nn)
		c.append(col)
		u.append(Vector2(sway, ground))
	for i in range(1, pts.size() - 1):
		ix.append(i0)
		ix.append(i0 + i + 1)
		ix.append(i0 + i)

func quad(a: Vector3, b: Vector3, d: Vector3, e: Vector3, col: Color) -> void:
	poly([a, b, d, e], col)

## Caja con posible estrechamiento superior (top = factor de escala x, z).
func box(o: Vector3, s: Vector3, col: Color, top := Vector2.ONE, bottom := false, topcol = null) -> void:
	var h := s * 0.5
	var t := Vector2(h.x * top.x, h.z * top.y)
	var a := o + Vector3(-h.x, -h.y, h.z); var b := o + Vector3(h.x, -h.y, h.z)
	var d := o + Vector3(h.x, -h.y, -h.z); var e := o + Vector3(-h.x, -h.y, -h.z)
	var A := o + Vector3(-t.x, h.y, t.y); var B := o + Vector3(t.x, h.y, t.y)
	var D := o + Vector3(t.x, h.y, -t.y); var E := o + Vector3(-t.x, h.y, -t.y)
	quad(a, b, B, A, col); quad(b, d, D, B, col); quad(d, e, E, D, col); quad(e, a, A, E, col)
	quad(A, B, D, E, col if topcol == null else topcol)
	if bottom: quad(e, d, b, a, col)

## Tronco de cono vertical apoyado en p.
func cyl(p: Vector3, r0: float, r1: float, h: float, k: int, col: Color, cap := true, topcol = null) -> void:
	limb(p, p + Vector3(0, h, 0), r0, r1, k, col, cap, topcol)

## Tronco de cono entre dos puntos cualesquiera.
func limb(p: Vector3, q: Vector3, r0: float, r1: float, k: int, col: Color, cap := true, topcol = null) -> void:
	var d := (q - p).normalized()
	var s := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized()
	var t := s.cross(d)
	var A := []; var B := []
	for i in k:
		var a := TAU * i / k
		var e := s * cos(a) - t * sin(a)
		A.append(p + e * r0); B.append(q + e * r1)
	for i in k:
		var j := (i + 1) % k
		if r1 <= 0.001: poly([A[i], A[j], q], col)
		elif r0 <= 0.001: poly([p, B[j], B[i]], col)
		else: quad(A[i], A[j], B[j], B[i], col)
	if cap:
		if r1 > 0.001: poly(B, col if topcol == null else topcol)
		if r0 > 0.001:
			A.reverse()
			poly(A, col)

func ball(o: Vector3, r: Vector3, col: Color, k := 7, rings := 4, low = null) -> void:
	for y in rings:
		var a0 := PI * y / rings - PI / 2; var a1 := PI * (y + 1) / rings - PI / 2
		var cc: Color = col if low == null or y >= rings / 2 else low
		for i in k:
			var b0 := TAU * i / k; var b1 := TAU * (i + 1) / k
			var p := func(a: float, b: float) -> Vector3: return o + Vector3(cos(a) * sin(b), sin(a), cos(a) * cos(b)) * r
			if y == 0: poly([p.call(a0, b0), p.call(a1, b1), p.call(a1, b0)], cc)
			elif y == rings - 1: poly([p.call(a0, b0), p.call(a0, b1), p.call(a1, b0)], cc)
			else: quad(p.call(a0, b0), p.call(a0, b1), p.call(a1, b1), p.call(a1, b0), cc)

## Rueda con eje en X.
func wheel(o: Vector3, r: float, w: float, tire: Color, rim: Color, k := 12) -> void:
	limb(o - Vector3(w / 2, 0, 0), o + Vector3(w / 2, 0, 0), r, r, k, tire)
	limb(o - Vector3(w / 2 + 0.012, 0, 0), o + Vector3(w / 2 + 0.012, 0, 0), r * 0.62, r * 0.62, k, rim)
	limb(o - Vector3(w / 2 + 0.03, 0, 0), o + Vector3(w / 2 + 0.03, 0, 0), r * 0.2, r * 0.2, 6, tire)

## Techo a dos aguas: caballete a lo largo de X.
func gable(o: Vector3, s: Vector3, col: Color, wall: Color) -> void:
	var h := s * 0.5
	var a := o + Vector3(-h.x, 0, h.z); var b := o + Vector3(h.x, 0, h.z)
	var d := o + Vector3(h.x, 0, -h.z); var e := o + Vector3(-h.x, 0, -h.z)
	var r0 := o + Vector3(-h.x, s.y, 0); var r1 := o + Vector3(h.x, s.y, 0)
	quad(a, b, r1, r0, col); quad(d, e, r0, r1, col)
	poly([b, d, r1], wall); poly([e, a, r0], wall)

func hip(o: Vector3, s: Vector3, col: Color) -> void:
	var h := s * 0.5
	var k := maxf(0.0, h.x - h.z)
	var a := o + Vector3(-h.x, 0, h.z); var b := o + Vector3(h.x, 0, h.z)
	var d := o + Vector3(h.x, 0, -h.z); var e := o + Vector3(-h.x, 0, -h.z)
	var r0 := o + Vector3(-k, s.y, 0); var r1 := o + Vector3(k + 0.01, s.y, 0)
	quad(a, b, r1, r0, col); quad(d, e, r0, r1, col)
	poly([b, d, r1], col.darkened(0.08)); poly([e, a, r0], col.darkened(0.08))

func flat(x0: float, z0: float, x1: float, z1: float, y: float, col: Color) -> void:
	quad(Vector3(x0, y, z1), Vector3(x1, y, z1), Vector3(x1, y, z0), Vector3(x0, y, z0), col)

func empty() -> bool: return v.is_empty()

func commit(mat: Material = MAT) -> ArrayMesh:
	var m := ArrayMesh.new()
	if v.is_empty(): return m
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = n; a[Mesh.ARRAY_COLOR] = c
	a[Mesh.ARRAY_TEX_UV] = u; a[Mesh.ARRAY_INDEX] = ix
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	m.surface_set_material(0, mat)
	return m
