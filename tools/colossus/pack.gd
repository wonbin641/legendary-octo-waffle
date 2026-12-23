extends SceneTree
## puts tools/colossus's one lump (pack.py's colossus.bin, zstd) and the five pictures (pictures.py) into a resource the game
## loads (ColossusArt._open):
## godot --headless --path godot -s ../tools/colossus/pack.gd -- <the folder they are in>
func _init() -> void:
	var d := OS.get_cmdline_user_args()[0]; var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(d + "/colossus.json")); var at := {}
	for k: String in j.idx: at[k] = Vector2i(int(j.idx[k][0]), int(j.idx[k][1]))
	var b := FileAccess.get_file_as_bytes(d + "/colossus.bin"); var raw := b.decompress(int(j.size), FileAccess.COMPRESSION_ZSTD); assert(raw.size() == int(j.size))
	var r := Resource.new(); r.set_meta("data", b); r.set_meta("size", int(j.size)); r.set_meta("at", at)
	for n: String in ["skin", "bump", "folk", "folkbump", "grain"]: r.set_meta(n, FileAccess.get_file_as_bytes("%s/%s.webp" % [d, n]))
	print("colossus.res ", error_string(ResourceSaver.save(r, "res://art/colossus/colossus.res")), " ", b.size(), " bytes, ", raw.size(), " open"); quit()
