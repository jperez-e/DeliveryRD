extends SceneTree
## Rasteriza los iconos de la aplicación desde SVG.
func _init() -> void:
	for p in [["icono", "icon"], ["frente", "icon_frente"], ["fondo", "icon_fondo"], ["mono", "icon_mono"]]:
		var im := Image.new(); im.load_svg_from_string(FileAccess.get_file_as_string("res://assets/brand/%s.svg" % p[0])); im.save_png("res://assets/brand/%s.png" % p[1])
	quit()
