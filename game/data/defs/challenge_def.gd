class_name ChallengeDef
extends Resource
@export var id := ""
@export var name := ""
@export var desc := ""
@export var vehicle := "guaraguao"
@export var sector := "barrio"
@export var order_type := "comida"
@export var seconds := 180.0
@export var deliveries := 3
@export var fuel := 100.0
@export var max_hits := -1      ## -1: sin límite
@export var multi := 1
@export var medals: PackedInt32Array = [0, 20, 45] ## segundos sobrantes para bronce, plata y oro
