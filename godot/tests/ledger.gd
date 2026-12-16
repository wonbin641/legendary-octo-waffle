## The ledger of test runs, tests/final/ledger.json: every check a test tells goes in, as
## "suite|its name, every number in it written #": [runs that told it, runs that told it FAIL, the game's version when it
## was last told]. A FAIL goes in at once (a run that breaks off still leaves it), the rest when the test ends (save).
## The owner's rule (after 1.74.0, and from then on): a check that has run 50 times or more and never failed goes to the
## final test, which runs only when the owner says "최종 테스트 돌려" or with the full tests of a version whose middle
## number is a multiple of 30 (tests/final/README.md); python3 tools/final_tests.py
## tells which checks have earned it. Keep the file's format in step with tools/final_tests.py and tests/ledger.js.
## Use: var ledger = preload("res://tests/ledger.gd").new("fight"); ledger.note(name, ok) in check(); ledger.save() at the end.
extends RefCounted

const BAR := 50
var suite := ""
var told := {}   # key -> true when it failed in this run
var relay := false   # (a piece of the fight test in a game of its own: it hands its keys to the parent game, which writes them)
var _num := RegEx.create_from_string("[0-9]+(?:\\.[0-9]+)*")
var _ctl := RegEx.create_from_string("[\\x00-\\x1f]")

func _init(name: String) -> void:
	suite = name

static func file() -> String:
	return ProjectSettings.globalize_path("res://tests/final/ledger.json")

func key(name: String) -> String:
	return suite + "|" + _num.sub(name, "#", true)

func note(name: String, ok: bool) -> void:
	note_key(key(name), ok)

func note_key(k: String, ok: bool) -> void:
	if not ok and told.get(k) != true:
		told[k] = true
		if relay: print("ledger 1 " + k)
		else: _add({k: true})
	elif not told.has(k):
		told[k] = false

## a "ledger 0 key" or "ledger 1 key" line from a piece's game (relay); false when the line is not one
func take(line: String) -> bool:
	if not (line.begins_with("ledger 0 ") or line.begins_with("ledger 1 ")): return false
	note_key(line.substr(9), line[7] == "0")
	return true

## the run's end: the checks that passed go in. Says so when some of them have earned the final test (with final: when
## final checks failed, as they go back to the everyday tests by the rule), and returns those
func save(final := false) -> Array:
	var ok := {}
	var failed := []
	for k in told:
		if told[k]: failed.push_back(k)
		else: ok[k] = false
	if relay:
		for k in ok: print("ledger 0 " + k)
		return []
	var earned := _add(ok)
	if final:
		if not failed.is_empty(): print("%d final checks failed: by the rule they go back to the everyday tests (python3 tools/final_tests.py)" % failed.size())
		return failed
	if not earned.is_empty(): print("%d checks have run %d times or more and never failed: they go to the final test (python3 tools/final_tests.py)" % [earned.size(), BAR])
	return earned

func _add(entries: Dictionary) -> Array:
	var earned := []
	if entries.is_empty(): return earned
	var v := str(ProjectSettings.get_setting("application/config/version", ""))
	var path := file(); var lock := path.get_base_dir().path_join(".ledger.lock")
	_lock(lock)
	var data = _load(path)
	if data == null:
		print("the ledger %s does not read as JSON: nothing written to it (mend it, or take it back from git)" % path)
	else:
		for k in entries:
			var e: Array = data.get(k, [0, 0, v])
			data[k] = [int(e[0]) + 1, int(e[1]) + (1 if entries[k] else 0), v]
			if data[k][0] >= BAR and data[k][1] == 0: earned.push_back(k)
		_store(path, data)
	DirAccess.remove_absolute(lock)
	return earned

static func _lock(lock: String) -> void:   # a directory, made by one at a time (the fight test's pieces end at once)
	for i in 500:
		if DirAccess.make_dir_absolute(lock) == OK: return
		if Time.get_unix_time_from_system() - FileAccess.get_modified_time(lock) > 30.0:   # (left by a run that died)
			DirAccess.remove_absolute(lock); continue
		OS.delay_msec(20)
	DirAccess.make_dir_recursive_absolute(lock)

static func _load(path: String):
	var out := {}
	if not FileAccess.file_exists(path): return out
	var d = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not (d is Dictionary): return null
	for k in d:
		var e = d[k]
		if e is Array and e.size() >= 2: out[str(k)] = [int(e[0]), int(e[1]), str(e[2]) if e.size() > 2 else ""]
	return out

func _store(path: String, data: Dictionary) -> void:
	var keys := data.keys(); keys.sort()
	var rows := PackedStringArray()
	for k in keys:
		var e: Array = data[k]
		rows.push_back("%s: [%d, %d, %s]" % [_enc(k), e[0], e[1], _enc(e[2])])
	var tmp := path + ".%d.tmp" % OS.get_process_id()
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null: return
	f.store_string("{\n" + ",\n".join(rows) + "\n}\n"); f.close()
	DirAccess.rename_absolute(tmp, path)

func _enc(s: String) -> String:
	s = s.replace("\\", "\\\\").replace("\"", "\\\"")
	if _ctl.search(s) != null:
		var out := ""
		for c in s: out += ("\\u%04x" % c.unicode_at(0)) if c.unicode_at(0) < 32 else c
		s = out
	return "\"" + s + "\""
