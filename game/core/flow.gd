extends CanvasLayer
## Cambios de escena con fundido, pausa del sistema y salida.
var fade := ColorRect.new()
var next := {}
var busy := false

func _ready() -> void:
	layer = 100; process_mode = PROCESS_MODE_ALWAYS
	fade.color = Pal.TINTA; fade.set_anchors_preset(Control.PRESET_FULL_RECT); fade.mouse_filter = Control.MOUSE_FILTER_IGNORE; fade.modulate.a = 0.0
	add_child(fade)

func go(scene: String, args := {}) -> void:
	if busy: return
	busy = true; next = args
	fade.mouse_filter = Control.MOUSE_FILTER_STOP
	var t := create_tween(); t.tween_property(fade, "modulate:a", 1.0, 0.25); await t.finished
	get_tree().paused = false
	get_tree().change_scene_to_file(scene)
	await get_tree().process_frame; await get_tree().process_frame
	t = create_tween(); t.tween_property(fade, "modulate:a", 0.0, 0.35); await t.finished
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE; busy = false

func play(mode := "historia", args := {}) -> void:
	if busy: return
	State.mode = mode; go("res://world/game.tscn", args)
func menu() -> void: go("res://ui/main_menu.tscn")

func quit() -> void:
	if State.active: Save.write()
	Diag.close_session(); get_tree().quit()

func _notification(w: int) -> void:
	if w == NOTIFICATION_WM_CLOSE_REQUEST: quit()
