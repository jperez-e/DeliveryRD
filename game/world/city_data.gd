class_name CityData
extends Resource
## Ciudad horneada por tools/bake_city.gd: mallas por sector de 80 m, colisiones y anclajes.
@export var keys: Array[Vector2i] = []
@export var base: Array[ArrayMesh] = []
@export var detail: Array[ArrayMesh] = []
@export var glow: Array[ArrayMesh] = []
@export var col_pos := PackedVector3Array()
@export var col_size := PackedVector3Array()
@export var col_yaw := PackedFloat32Array()
@export var signs: Array[Dictionary] = []
@export var dominoes := PackedVector3Array()
@export var hills: ArrayMesh
@export var water: ArrayMesh
@export var map: Image
