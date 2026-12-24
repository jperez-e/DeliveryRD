extends SceneTree
## Hoja de contacto: junta capturas de shots/ para revisarlas de un vistazo. Uso: -- salida a b c d
func _init() -> void:
	var a := OS.get_cmdline_user_args(); var n := a.size() - 1; var c := 2; var w := 960; var h := 432
	var im := Image.create(w * c, h * ceili(n / float(c)), false, Image.FORMAT_RGB8)
	for i in n:
		var s := Image.load_from_file("res://shots/%s.jpg" % a[i + 1]); s.convert(Image.FORMAT_RGB8); s.resize(w, h); im.blit_rect(s, Rect2i(0, 0, w, h), Vector2i((i % c) * w, (i / c) * h))
	im.save_jpg("res://shots/%s.jpg" % a[0], 0.85); quit()
