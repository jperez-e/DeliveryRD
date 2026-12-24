class_name UpgradeDef
extends Resource
@export var id := ""
@export var name := ""
@export var desc := ""
@export var icon := "motor"
@export var costs: PackedInt32Array = [900, 2800, 7000]
@export var mult := {}  ## estadística -> variación por nivel (0.06 = +6 %)
@export var add := {}   ## estadística -> suma por nivel
