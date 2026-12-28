extends SceneTree
## the packs of their own that the game's web version fetches as a stage that needs one is begun (scripts/packlist.gd says what is in
## which; scripts/stagepack.gd fetches them):   ./tools/stage_packs.sh <folder>   -> final.pck, korea.pck, giant.pck there
## The web build itself leaves the same things out (export_presets.cfg, "Web": exclude_filter); a line there that PackList has not, or the
## other way about, is said and nothing is made: such a thing would be in neither, or in both.
## Of a model or a picture that is there twice only the light one goes in (1.110.0): the filter names the whole one besides, by
## its full name, as it does for the app; what ends in * is a pack's own.
## A file goes in as an export would put it there: a model as it is, a picture or a sound as Godot took it in (.godot/imported)
## with the few lines that say where that is. In the order of their names and with no file's number (uid), so that the same
## files make the same pack, to the byte, on any machine.
const KINDS := ["res", "webp", "png", "wav", "ogg"]
const PACKS := preload("res://scripts/packlist.gd")
func _init() -> void:
	var out: String = OS.get_cmdline_user_args()[0]; var cfg := ConfigFile.new(); cfg.load("res://export_presets.cfg"); var filter := ""
	for sec in cfg.get_sections(): if cfg.get_value(sec, "name", "") == "Web": filter = cfg.get_value(sec, "exclude_filter")
	var whole := {}; var stars := []
	for q: String in filter.split(", "):
		if not q.ends_with("*"): whole["res://" + q] = true
		elif q != "tests/*" and not PACKS.KEPT.has(q): stars.push_back(q)
	if stars != PACKS.own(): printerr("stage packs: the web's exclude_filter leaves out ", stars, ", scripts/packlist.gd has ", PACKS.own()); quit(1); return
	for k: String in PACKS.ALL:
		var bad := _make(out.path_join(k + ".pck"), PACKS.ALL[k].own, whole)
		if not bad.is_empty(): printerr("the pack ", k, ": ", bad); quit(1); return
	quit()

func _make(out: String, own: Array, whole: Dictionary) -> Array:
	var names := []; var bad := []
	for q: String in own:
		var d := "res://" + q.get_base_dir(); var start := q.get_file().trim_suffix("*"); var n := names.size()
		for f in DirAccess.get_files_at(d): if f.begins_with(start) and KINDS.has(f.get_extension()) and not whole.has(d + "/" + f): names.push_back(d + "/" + f)
		if names.size() == n: bad.push_back(q)
	names.sort(); var p := PCKPacker.new(); var tmp := []
	if p.pck_start(out) != OK: return ["cannot write " + out]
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
	if e != OK: bad.push_back("written: %d" % e)
	if bad.is_empty(): print("%s: %d files, %.1f MB" % [out.get_file(), names.size(), FileAccess.open(out, FileAccess.READ).get_length() / 1e6])
	return bad
