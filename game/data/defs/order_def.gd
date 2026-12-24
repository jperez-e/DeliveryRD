class_name OrderDef
extends Resource
@export var id := ""
@export var name := ""
@export var icon := "paquete"
@export var color := Color.WHITE
@export var base_pay := 90
@export var pay_per_100m := 38.0
@export var speed_expected := 8.0 ## m/s medios con los que se calcula el tiempo
@export var slack := 28.0         ## segundos extra
@export_range(0, 1) var fragility := 0.2
@export var weight := 1
@export var xp := 30
@export var min_level := 1
@export var hour_from := 0.0
@export var hour_to := 24.0
@export var items: PackedStringArray = []
@export var lines: PackedStringArray = []  ## lo que dice el cliente
