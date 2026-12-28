class_name StagePack
extends RefCounted
## What a stage has of its own and the web build's own pack goes without (PackList): 최종장's models, pictures, sounds and songs (1.110.0,
## as FinalPack), stage 8's, and 2-2's giant (1.117.0). On the web each is a pack of its own beside the page (tools/stage_packs.sh), fetched the
## first time a stage that needs it is begun. Everywhere else the game has them in it like the rest (export_presets.cfg).
## The final chapter's is so much that, wherever it runs, it is read in before the stage is built, for GAP of every frame (or as long as the
## last one took, where that is more), so that the window (getting) says how far it is instead of standing still for the time it takes; and kept
## till another stage is begun, so that the stage begun again is there at once. The other two are read as their stages are built, as ever.
## Hung on the menus (Ui) as stage 6's law is: whatever begins a stage asks here first (asks).

## what of the final chapter's one stage of it has no use for: not read in before that one
const NOT := {25: ["art/field/", "sounds/f2_", "music/f2_"], 26: ["art/saetbyol/", "sounds/s4_", "sounds/s9_", "music/f1_low", "music/f1_mid", "music/f1_high", "music/f1_film", "music/f1_won"]}
const HOME := "https://wonbin641.github.io/legendary-octo-waffle/godot-web/"      # the web version's own, for a page that has not got them beside it
const GAP := 0.045                      # how much of each frame goes into reading in (s)

## fetches it with the page's own fetch and hands it over a megabyte at a time (Godot's HTTPRequest takes one of the browser's
## pieces a frame, sixty-four kilobytes: fourteen seconds at the least)
const JS := """(function (urls) {
	const w = window, put = w.__yarrPack, off = new AbortController(); w.__yarrPackOff = () => off.abort();
	(async () => {
		let why = '';
		for (const u of urls) {
			try {
				const r = await fetch(u, { signal: off.signal });
				if (!r.ok || !r.body) { why = r.status + ' ' + u; continue; }
				put('size', +(r.headers.get('Content-Length') || 0));
				const rd = r.body.getReader(); let held = [], n = 0;
				const hand = () => { const b = new Uint8Array(n); let o = 0; for (const c of held) { b.set(c, o); o += c.length; } held = []; n = 0; put('data', b.buffer); };
				for (;;) { const { done, value } = await rd.read(); if (done) break; held.push(value); n += value.length; if (n >= 1048576) hand(); }
				if (n) hand();
				put('done', 0); return;
			} catch (e) { if (off.signal.aborted) return; why = ((e && e.message) || e) + ' ' + u; }
		}
		put('fail', why);
	})();
})(%s)"""

enum { IDLE, GETTING, READING, FAILED }
var ui: Ui
var state := IDLE; var then := Callable()
var which := "final"                              # the pack it is about (PackList.ALL)
var want := Store.ST_FINAL                        # the stage it is wanted for
var got := 0; var size := 0; var why := ""        # the fetch: how much of how much has come; what went wrong
var at := "/tmp/final.pck"; var file: FileAccess = null      # where it is put down (the web's: in memory, as the game's own pack is; the browser keeps what it fetched)
var left: PackedStringArray = []; var all := 0    # what is still to be read in, of how many
var root: Control; var head: Label; var line: Label; var note: Label; var bar: Control; var again: Button; var stop: Button
var _cb = null; var _took := 0.0
static var kept: Array = []                       # what has been read in: held, so that a stage begun again finds it
static var ready := 0; static var light := false # which stage's is in; whether in its light form (낮음)

func _init(u: Ui) -> void: ui = u

static var away: Array = []                       # (the tests: packs taken for not there, as on the web before they are fetched)
static func here(k := "final") -> bool: return ResourceLoader.exists("res://" + str(PackList.ALL[k].probe)) and not away.has(k)
static func is_final(s: int) -> bool: return s == Store.ST_FINAL or s == Store.ST_FINAL2
## whether a stage waits for a pack that is not there yet
static func wants(s: int) -> bool: var k := PackList.of(s); return k != "" and not here(k)
## everything in it that is read in before the stage (pictures, meshes, sounds, songs)
## of a picture or a shape that is there twice, whole and light, the one that will be asked for (Gfx.pic, Gfx.shape)
static func _mine(at: String) -> bool:
	var stem := at.get_basename(); var end := "." + at.get_extension(); var tail := "_low" if end == ".res" else "_s"
	if not end in [".res", ".webp"]: return true
	if stem.ends_with(tail) and (Gfx.light_pics or not ResourceLoader.exists(stem.trim_suffix(tail) + end)): return true
	return not stem.ends_with(tail) and not (Gfx.light_pics and ResourceLoader.exists(stem + tail + end))
static func files(s := Store.ST_FINAL) -> PackedStringArray:
	var out := {}
	for q: String in PackList.ALL.final.own:
		var d := "res://" + q.get_base_dir(); var start := q.get_file().trim_suffix("*")
		for f in DirAccess.get_files_at(d):
			f = f.trim_suffix(".import").trim_suffix(".remap")
			if f.begins_with(start) and f.get_extension() in ["res", "webp", "wav", "ogg"] and _mine(d + "/" + f) and not (NOT.get(s, []) as Array).any(func(n: String) -> bool: return (d + "/" + f).begins_with("res://" + n)): out[d + "/" + f] = true
	var l := PackedStringArray(out.keys()); l.sort(); return l
## another stage begun: nothing of it is held any longer
static func let_go() -> void: kept.clear(); ready = 0; AirbaseArt.forget(); RaidArt.forget(); JetArt.forget(); JetNear.forget(); FieldArt.forget(); TrooperArt.forget()

## whether the way into this stage waits for the pack: true: the window is up, and goes on with `next` once all is there
func asks(s: int, next: Callable) -> bool:
	var k := PackList.of(s)
	if not is_final(s):
		let_go(); if k == "" or here(k): return false
	elif ready == s and light == Gfx.light_pics: return false
	elif ready != 0: let_go()      # (the chapter's other stage: what only that one has goes; or 낮음 chosen, or left, since)
	which = k; at = "/tmp/%s.pck" % k; want = s; then = next; ui.open_sub("getting"); begin(); return true

func begin() -> void:
	why = ""; got = 0; size = 0; _took = 0.0
	if here(which): _read()
	else: _fetch()

# ---------------- fetching ----------------
func _fetch() -> void:
	state = GETTING; _paint()
	if not OS.has_feature("web"): _fail("no files"); return    # (a build that ought to have them in it)
	if _cb == null: _cb = JavaScriptBridge.create_callback(func(a: Array) -> void: hear(str(a[0]), a[1] if a.size() > 1 else null))
	JavaScriptBridge.get_interface("window").__yarrPack = _cb; JavaScriptBridge.eval(JS % JSON.stringify([which + ".pck", HOME + which + ".pck"]))
## what comes of it: its size (and from its start, whichever address it comes from), its pieces, its end
func hear(what: String, v = null) -> void:
	if state != GETTING: return
	match what:
		"size":
			got = 0; size = int(v); file = FileAccess.open(at, FileAccess.WRITE)
			if file == null: _fail("no room"); return
			if size > 0: file.resize(size)      # (its room taken once, not doubled and doubled again as it grows)
		"data":
			var b: PackedByteArray = v if v is PackedByteArray else JavaScriptBridge.js_buffer_to_packed_byte_array(v)
			if got == 0 and b.slice(0, 4).get_string_from_ascii() != "GDPC": _fail("not the pack"); return      # (a host that answers anything with its own page)
			if file == null or not file.store_buffer(b): _fail("no room"); return
			got += b.size()
		"done":
			if file != null: file.close(); file = null
			if got == 0 or (size > 0 and got < size): _fail("cut short"); return
			if not ProjectSettings.load_resource_pack(at, false) or not here(which): _fail("not the pack"); return
			_read(); return
		"fail": _fail(str(v)); return
	_paint()
func _fail(w: String) -> void:
	why = w; _drop(); state = FAILED; Snd.play("ui_error"); _paint(); print(which, ".pck: ", w)
func _drop() -> void:
	if OS.has_feature("web"): JavaScriptBridge.eval("window.__yarrPackOff && window.__yarrPackOff()")
	if file != null: file.close(); file = null
	if FileAccess.file_exists(at) and not here(which): DirAccess.remove_absolute(at)

# ---------------- reading in ----------------
func _read() -> void:
	if which != "final": state = IDLE; var on := then; then = Callable(); if on.is_valid(): on.call(); return      # (the others': on with it at once)
	state = READING; left = files(want); all = left.size(); _paint()
	var tree := ui.get_tree(); if not tree.process_frame.is_connected(_step): tree.process_frame.connect(_step)
func _step() -> void:
	if state != READING: ui.get_tree().process_frame.disconnect(_step); return
	var t0 := Time.get_ticks_usec(); var gap := maxf(GAP, ui.get_process_delta_time() - _took); _took = 0.0
	while not left.is_empty() and Time.get_ticks_usec() - t0 < gap * 1e6:
		var r := load(left[-1]); left.remove_at(left.size() - 1); if r != null: kept.push_back(r)
	_took = (Time.get_ticks_usec() - t0) / 1e6; _paint(); if not left.is_empty(): return
	ui.get_tree().process_frame.disconnect(_step); state = IDLE; ready = want; light = Gfx.light_pics
	var go := then; then = Callable(); if go.is_valid(): go.call()

## given up (its window closed, or its button): nothing is begun
func quit() -> void:
	if state == IDLE: return
	var was := state; state = IDLE; then = Callable(); left.clear()
	if was == GETTING: _drop()

# ---------------- its window ----------------
func build() -> void:
	var s := ui.sheet("getting", "최종장 준비", "최종장", 480.0); root = s[0]; (root.get_meta("panel") as Control).set_meta("tall", 262.0); var body: VBoxContainer = s[1]
	head = ui.lbl("", ui.f_title, 26, Ui.INK, true); body.add_child(head)
	bar = Control.new(); bar.custom_minimum_size = Vector2(0, 14); bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL; bar.draw.connect(_bar); body.add_child(bar)
	line = ui.lbl("", ui.f_mono, 14, Ui.INK, true); body.add_child(line); note = ui.lbl("", ui.f_body, 13, Ui.STEEL, true); body.add_child(note)
	again = ui.btn("다시 시도", "primary", begin); stop = ui.btn("돌아가기", "ghost", func() -> void: quit(); ui.close_sub())
	LawUi._feet(s, again, stop); root.visibility_changed.connect(func() -> void: if not root.visible: quit())
static func mb(n: int) -> String: return "%.1f" % (n / 1e6)
## how far it is: fetching is most of it where there is anything to fetch
func share() -> float:
	if state == GETTING: return 0.9 * (float(got) / size if size > 0 else 1.0 - exp(-got / 3e7))
	var k := 1.0 - float(left.size()) / maxi(1, all); return lerpf(0.9 if got > 0 else 0.0, 1.0, k) if state == READING else 0.0
func _paint() -> void:
	if root == null: return
	var bad := state == FAILED; again.visible = bad; bar.visible = not bad; line.visible = not bad
	var it: Array = PackList.ALL[which].name; (root.get_meta("title") as Label).text = it[0] + " 준비"; (root.get_meta("code") as Label).text = it[0]
	head.text = it[1] + (" 내려받지 못했습니다" if bad else (" 내려받는 중" if state == GETTING else " 준비하는 중"))
	line.text = (("%s / %s MB" % [mb(got), mb(size)]) if size > 0 else ("%s MB" % mb(got) if got > 0 else "연결하는 중")) if state == GETTING else "%d%%" % int(share() * 100.0)
	note.text = "인터넷 연결을 확인하고 다시 시도해 주세요. 계속 안 되면 GitHub의 웹판이나 Windows판에서 할 수 있습니다." if bad else ("모델과 소리가 많아서 따로 받습니다. 게임을 끄기 전에는 다시 받지 않습니다." if got > 0 or state == GETTING else "모델과 소리를 읽고 있습니다.")
	bar.queue_redraw()
func _bar() -> void:
	var r := Rect2(Vector2.ZERO, bar.size); bar.draw_rect(r, Color(Ui.INK, 0.14)); bar.draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(share(), 0.0, 1.0), r.size.y)), Ui.INK)
