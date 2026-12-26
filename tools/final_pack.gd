extends SceneTree
## packs what the web build leaves out (export_presets.cfg, "Web": the final chapter's models, pictures, sounds and songs) into a
## pack of its own that the game fetches when it is wanted (scripts/final/finalpack.gd):   ./tools/final_pack.sh <out.pck>
## Of a model or a picture that is there twice only the light one goes in ((다음 버전)): the filter names the whole one besides, by
## its full name, as it does for the app; what ends in * is the chapter's own.
## A file goes in as an export would put it there: a model as it is, a picture or a sound as Godot took it in (.godot/imported)
## with the few lines that say where that is. In the order of their names and with no file's number (uid), so that the same
## files make the same pack, to the byte, on any machine.
const KINDS := ["res", "webp", "png", "wav", "ogg"]
func _init() -> void:
	var out: String = OS.get_cmdline_user_args()[0]; var cfg := ConfigFile.new(); cfg.load("res://export_presets.cfg"); var filter := ""
	for sec in cfg.get_sections(): if cfg.get_value(sec, "name", "") == "Web": filter = cfg.get_value(sec, "exclude_filter")
	var names := []; var bad := []; var whole := {}
	for q: String in filter.split(", "): if not q.ends_with("*"): whole["res://" + q] = true
	for q: String in filter.split(", "):
		if q == "tests/*" or not q.ends_with("*"): continue
		var d := "res://" + q.get_base_dir(); var start := q.get_file().trim_suffix("*"); var n := names.size()
		for f in DirAccess.get_files_at(d): if f.begins_with(start) and KINDS.has(f.get_extension()) and not whole.has(d + "/" + f): names.push_back(d + "/" + f)
		if names.size() == n: bad.push_back(q)
	names.sort(); var p := PCKPacker.new(); var tmp := []
	if p.pck_start(out) != OK: printerr("cannot write ", out); quit(1); return
	var put := func(to: String, from: String) -> void: if p.add_file(to, from) != OK: bad.push_back(to)
	for f: String in names:
		if f.get_extension() == "res": put.call(f, f); continue
		var im := ConfigFile.new(); im.load(f + ".import"); var made := str(im.get_value("remap", "path", ""))
		if made == "" or not FileAccess.file_exists(made): bad.push_back(f + " (not taken in: godot --headless --path godot --import first)"); continue
		var t := out + ".%d.tmp" % tmp.size(); tmp.push_back(t); var w := FileAccess.open(t, FileAccess.WRITE)
		w.store_string("[remap]\n\nimporter=\"%s\"\ntype=\"%s\"\npath=\"%s\"\n" % [im.get_value("remap", "importer"), im.get_value("remap", "type"), made]); w.close()
		put.call(f + ".import", t); put.call(made, made)
	var e := p.flush()
	for t: String in tmp: DirAccess.remove_absolute(t)
	if e != OK or not bad.is_empty(): printerr("final pack: ", e, " ", bad); quit(1); return
	print("final pack: %d files, %.1f MB" % [names.size(), FileAccess.open(out, FileAccess.READ).get_length() / 1e6]); quit()
