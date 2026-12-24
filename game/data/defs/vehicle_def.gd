class_name VehicleDef
extends Resource
@export var id := ""
@export var name := ""
@export_multiline var desc := ""
@export var style := "urbana"      ## silueta que dibuja MotoModel
@export var price := 0
@export var level := 1
@export var top_speed := 17.0      ## m/s
@export var accel := 6.0
@export var brake := 13.0
@export var handling := 1.0
@export var grip := 1.0
@export var stability := 1.0
@export var capacity := 2
@export var tank := 100.0
@export var fuel_use := 1.0        ## unidades por cada 100 m
@export var fuel_price := 4.0      ## RD$ por unidad
@export var durability := 1.0
@export var upkeep := 60           ## RD$ diarios si trabaja en la flota
@export var paint := Color.RED
@export var engine_pitch := 1.0
