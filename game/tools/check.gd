extends SceneTree
## Compila todos los scripts y termina con código 1 si alguno falla.
var bad := 0
var n := 0
func walk(d: String) -> void:
	for f in DirAccess.get_files_at(d):
		if f.ends_with(".gd"):
			n += 1
			var s = load(d.path_join(f))
			if s == null or not (s as GDScript).can_instantiate() and not s.is_abstract(): bad += 1; print("NO COMPILA ", d.path_join(f))
	for x in DirAccess.get_directories_at(d): if not x.begins_with("."): walk(d.path_join(x))
func _initialize() -> void:
	walk("res://"); print("scripts=%d fallos=%d" % [n, bad]); quit(1 if bad else 0)
