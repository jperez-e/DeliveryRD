extends SceneTree
## Hornea la ciudad: godot --headless --path game -s res://tools/bake_city.gd
func _init() -> void:
	var t := Time.get_ticks_msec()
	var shops: Array = []
	for f in ResourceLoader.list_directory("res://data/shops"): shops.append(load("res://data/shops/" + f))
	var L := CityLayout.new(shops)
	var d := CityBuilder.new().build(L, shops)
	d.map.save_png("res://assets/mapa.png"); d.map = null
	var tris := 0
	for m in d.base + d.detail: if m.get_surface_count() > 0: tris += m.surface_get_array_index_len(0) / 3
	var e := ResourceSaver.save(d, "res://assets/ciudad.res", ResourceSaver.FLAG_COMPRESS)
	var miss := []
	for s in shops: if not L.shop_lots.has(s.id): miss.append(s.id)
	print("ciudad: %d nudos, %d tramos, %d solares, %d sectores de malla, %d triángulos, %d colisiones, error %d, %d ms, sin solar: %s" % [L.nodes.size(), L.edges.size(), L.lots.size(), d.keys.size(), tris, d.col_pos.size(), e, Time.get_ticks_msec() - t, miss])
	quit()
