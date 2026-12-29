extends SceneTree
## turns the motion read from film (takes.py's wife_takes.bin) into Godot's own file:
## godot --headless --path godot -s ../tools/wife/takes.gd -- <folder with it>   (writes res://art/wife/wife_takes.res)
func _init() -> void:
	var f := FileAccess.open(OS.get_cmdline_user_args()[0] + "/wife_takes.bin", FileAccess.READ); assert(f.get_buffer(4).get_string_from_ascii() == "TAKE"); var r := Resource.new()
	for i in f.get_32():
		var nm := f.get_buffer(8).get_string_from_ascii().strip_edges(); var n := f.get_32(); var w := f.get_32(); r.set_meta(nm, f.get_buffer(n * w * 2)); print("  take ", nm, " ", n, " frames of ", w)
	print(error_string(ResourceSaver.save(r, "res://art/wife/wife_takes.res", ResourceSaver.FLAG_COMPRESS))); quit()
