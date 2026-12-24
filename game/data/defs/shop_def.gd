class_name ShopDef
extends Resource
## Un comercio del mapa. Para añadir uno basta crear otro .tres en data/shops.
@export var id := ""
@export var name := ""
@export var kind := ""            ## comida, colmado, farmacia, papeleria, almacen, super, tecnologia, flores, oficina, hotel, taller, bomba, empresa
@export var owner_name := ""
@export var cell := Vector2i.ZERO ## manzana (columna, fila)
@export_enum("n", "s", "e", "w") var side := "n"
@export_range(0, 1) var along := 0.5
@export var width := 14.0
@export var color := Color.WHITE
@export var accent := Color.WHITE
@export var open_from := 7.0
@export var open_to := 22.0
@export var orders: PackedStringArray = [] ## tipos de pedido que ofrece
@export var min_level := 1

func is_open(hour: float) -> bool:
	if open_to > 24.0: return hour >= open_from or hour < open_to - 24.0
	return hour >= open_from and hour < open_to
