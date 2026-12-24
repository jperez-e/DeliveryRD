class_name EventDef
extends Resource
@export var id := ""
@export var name := ""
@export var message := ""
@export var icon := "aviso"
@export var weight := 1.0
@export var minutes := 90.0     ## duración en minutos de juego
@export var min_level := 1
@export var hour_from := 0.0
@export var hour_to := 24.0
@export var effect := {}        ## traffic, pay, shop_boost, close_edge, rain, party, urgent
