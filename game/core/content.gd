extends Node
## Registro de contenido: carga todos los Resources de data/ por carpeta e id.
const DIRS := ["vehicles", "shops", "orders", "upgrades", "skills", "missions", "events", "cosmetics", "contracts", "couriers", "achievements", "challenges"]
const SECTOR_INFO := {
	"barrio": {"name": "Los Framboyanes", "desc": "Tu barrio: colmados, casas de colores y callejones.", "level": 1, "fee": 0, "mult": 1.0},
	"centro": {"name": "El Centro", "desc": "Oficinas, tiendas y tapones. Paga un 15 % más.", "level": 3, "fee": 1200, "mult": 1.15},
	"malecon": {"name": "El Malecón", "desc": "Hoteles, brisa y propinas de turista.", "level": 5, "fee": 3500, "mult": 1.3},
	"industrial": {"name": "Zona Industrial", "desc": "Cajas pesadas y contratos grandes.", "level": 6, "fee": 5000, "mult": 1.35},
	"altos": {"name": "Altos de Caoba", "desc": "Residenciales y entregas premium.", "level": 8, "fee": 9000, "mult": 1.55}}
var all := {}
var layout: CityLayout

func _enter_tree() -> void:
	for d in DIRS:
		var m := {}
		for f in ResourceLoader.list_directory("res://data/" + d):
			if f.get_extension() in ["tres", "res"]:
				var r := load("res://data/%s/%s" % [d, f])
				m[r.id] = r
		all[d] = m
	layout = CityLayout.new(list("shops"))

func list(d: String) -> Array: return all[d].values()
func get_def(d: String, id: String) -> Resource: return all[d].get(id)
func shop(id: String) -> ShopDef: return all.shops.get(id)
func vehicle(id: String) -> VehicleDef: return all.vehicles.get(id)
func missions() -> Array:
	var a := list("missions"); a.sort_custom(func(x, y) -> bool: return x.order < y.order); return a
