extends Control
## Arranque: carga por etapas registradas y pasa al menú.
var bar := UiKit.bar(0, 1, Pal.SOL, 14)
var text := UiKit.label("Calentando motores…", 20)

func _ready() -> void:
	name = "Arranque"; set_anchors_preset(PRESET_FULL_RECT); theme = UiKit.theme(); Controls.setup(); Diag.stage("arranque visible")
	var bg := ColorRect.new(); bg.color = Pal.TINTA; bg.set_anchors_preset(PRESET_FULL_RECT); add_child(bg)
	var t := UiKit.label("DELIVERY RD", 92, Pal.SOL, true); var s := UiKit.label("Cada entrega cuenta", 28, Pal.CREMA, true)
	for l in [t, s, text]: l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var v := UiKit.col([t, s, UiKit.gap(0, 26), bar, text], 6); v.custom_minimum_size.x = 620; var c := CenterContainer.new(); c.set_anchors_preset(PRESET_FULL_RECT); c.add_child(v); add_child(c)
	await get_tree().process_frame; await get_tree().process_frame
	var files := ["res://assets/ciudad.res", "res://world/game.tscn", "res://ui/main_menu.tscn"]
	for i in files.size():
		if ResourceLoader.load_threaded_request(files[i]) != OK: Diag.error("no carga " + files[i]); continue
		var p := []
		while ResourceLoader.load_threaded_get_status(files[i], p) == ResourceLoader.THREAD_LOAD_IN_PROGRESS: bar.value = (i + p[0]) / files.size(); await get_tree().process_frame
		Content.set_meta("keep%d" % i, ResourceLoader.load_threaded_get(files[i])); Diag.stage("cargado " + files[i].get_file()); bar.value = float(i + 1) / files.size()
	State.records = Session.load_records(); Diag.load_ms = Time.get_ticks_msec(); Diag.stage("menú"); Flow.menu()
