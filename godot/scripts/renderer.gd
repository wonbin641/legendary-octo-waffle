class_name Renderer
extends RefCounted
## Which of Godot's two ways the computer's own game is drawn in (1.105.0, the owner's: "낮은 그래픽은 최적화에 신경을 많이써. 렉이
## 안걸리고 낮은 사양에서도 원활하게 돌아가도록"): the fine one, Forward+ on Vulkan or Direct3D 12, which every level from 보통 up is made
## for, or the light one, the compatibility renderer on OpenGL (the one the web version is drawn in), which has 낮음 done in
## little more than half the time. The setting 그리는 방식 (Store.settings.draw) says which, or leaves it to the graphics setting (wants).
##
## The engine takes one as it starts, before any script of ours runs, so a change is there the next time the game is started
## (again: 다시 켜기 in the settings). What tells it is a file beside the save, renderer.cfg, which project.godot has it read
## over its own settings (application/config/project_settings_override); without that file it is the fine one.
##
## A computer whose OpenGL does not work must never be left with a game that does not start. So the file is only ever there
## after the light one has been seen to work on that computer: the first time the game starts itself again in it by the
## command line alone, and writes the file once it has run some seconds and shown a picture (prove). Each later start in it
## takes the file away and puts it back at the same point. A trial that never got there twice: not tried again by itself

const LIGHT := "gl_compatibility"
const TEXT := "[rendering]\n\nrenderer/rendering_method=\"%s\"\n" % LIGHT
const PROOF_S := 4.0; const PROOF_N := 90   # (so long and so many frames in the light one: it works here)
const TRIES := 2
static var path := "user://renderer.cfg"    # (the checks keep one of their own)

## what is known of this computer (kept on it, never in the account's save). ok: the light one has worked here; tries: started
## to try it, and not come to its proof yet; bad: it did not work; need: left to itself (자동) this computer needs it; back:
## it did well enough in the light one to be given the fine one again, once
static func blank() -> Dictionary: return {"ok": false, "tries": 0, "bad": false, "need": false, "back": false}
static func known() -> Dictionary:
	var S := blank(); var v = Store._read("renderer")
	if v is Dictionary:
		for k in ["ok", "bad", "need", "back"]: S[k] = v.get(k) is bool and v[k]
		if v.get("tries") is float or v.get("tries") is int: S.tries = clampi(int(v.tries), 0, TRIES)
	return S
static func keep(S: Dictionary) -> void:
	if S != known(): Store._write("renderer", S)

## a computer's own game, drawn on a screen (not the web, a phone's app, nor a check: those keep nothing on this machine, and
## say so themselves where they mean to look at this: pretend)
static var pretend := false
static func here() -> bool:
	return pretend or (not OS.has_feature("web") and not OS.has_feature("mobile") and DisplayServer.get_name() != "headless" and not Store.ephemeral)

## the light one, by the two settings: as 그리는 방식 says, or, on its 자동, where the level is 낮음 (fixed), and where the graphics
## setting is left to the game and this computer has shown it needs it
static func wants(draw: String, gfx: String, need: bool) -> bool:
	if draw == "light": return true
	if draw == "fine": return false
	return gfx == "low" or ((gfx == "auto" or gfx == "fast") and need)
static func wanted(S: Dictionary = {}) -> bool:
	return wants(str(Store.settings.get("draw", "auto")), str(Store.settings.get("gfx", "auto")), bool((S if not S.is_empty() else known()).need))

## whether this computer needs the light one, by where the quality ladder was left last time in the fine one: at 낮음, and even
## there not carrying it (below it), or on a graphics chip built into the processor
static func needs(level: int, under: int, weak: bool) -> bool: return level == 0 and (under > 0 or weak)

## what is to be done as the game starts, drawn in the light one or not (light), with what is known and what is wanted:
## "" (go on) or "try" (start again at once, in the light one); and what is known from then on
static func plan(light: bool, S: Dictionary, want: bool) -> Array:
	var K := S.duplicate()
	if light: return ["", K]   # (prove has the rest)
	if K.tries >= TRIES: K.bad = true; K.ok = false; K.tries = 0   # (it never came to its proof)
	if not want: K.tries = 0
	if not want or K.bad: return ["", K]
	K.tries += 1
	return ["try", K]

## as the game starts (Main._ready, first of all). true: it is about to be started again, go no further
static var fell := false   # (in the light one though nothing asked for it: neither Vulkan nor Direct3D 12 on this computer)
static func boot() -> bool:
	_t = 0.0; _n = 0; _dark = 0; proving = false; fell = false
	if not here(): return false
	var S := known()
	if not Gfx.fplus:
		fell = not FileAccess.file_exists(path) and S.tries == 0
		proving = not fell and wanted(S); drop()   # (put back once it is seen to work: prove)
		return false
	if not S.need and not S.back and needs(Store.level_saved(), Store.under_saved(), weak()): S.need = true
	var P := plan(false, S, wanted(S)); keep(P[1])
	if P[0] != "try": return false
	restart(true)
	return true
## closed before it could prove itself where it has worked before: that says nothing against it (Main._notification)
static func left() -> void:
	if not proving: return
	var S := known()
	if S.ok and S.tries > 0: S.tries -= 1; keep(S)
## a graphics chip built into the processor, or none at all
static func weak() -> bool:
	var k := RenderingServer.get_video_adapter_type()
	return k == RenderingDevice.DEVICE_TYPE_INTEGRATED_GPU or k == RenderingDevice.DEVICE_TYPE_CPU

## the game started again as this one closes, in the light one (light) or as the file has it
static func restart(light: bool) -> void:
	OS.set_restart_on_exit(true, args(OS.get_cmdline_args(), OS.get_cmdline_user_args(), light))
static func args(had: PackedStringArray, own: PackedStringArray, light: bool) -> PackedStringArray:
	var out := PackedStringArray(); var skip := false
	for a in had:
		if skip: skip = false; continue
		if a == "--rendering-method" or a == "--rendering-driver": skip = true; continue
		if a == "--" or a == "++": break
		out.push_back(a)
	if light: out.append_array(["--rendering-method", LIGHT])
	if not own.is_empty(): out.push_back("--"); out.append_array(own)
	return out

## in the light one, until it is seen to work: every frame (Main._process). Its picture is looked at: a screen of one colour is
## no proof, and three such a second apart are taken as this computer's OpenGL drawing nothing. true: the game is to be closed
## and starts again in the fine one, which it then keeps to
static var proving := false
static var _t := 0.0; static var _n := 0; static var _dark := 0
static func prove(delta: float, view: Viewport) -> bool:
	if not proving or (not pretend and DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_MINIMIZED): return false   # (put away, a window may show nothing)
	_t += minf(delta, 0.25); _n += 1
	if _t < PROOF_S or _n < PROOF_N: return false
	if drawn(view.get_texture().get_image()): proving = false; proved(); return false
	_dark += 1; _t = PROOF_S - 1.0
	if _dark < 3: return false
	proving = false; var S := known(); S.bad = true; S.ok = false; S.tries = 0; keep(S); drop(); restart(false)
	return true
static func proved() -> void:
	var S := known(); S.ok = true; S.bad = false; S.tries = 0; keep(S)
	if wanted(S): put()
static func drawn(img: Image) -> bool:
	if img == null or img.is_empty(): return false
	var a := img.get_pixel(0, 0)
	for i in 400:
		var c := img.get_pixel((i * 37) % img.get_width(), (i * 53) % img.get_height())
		if absf(c.r - a.r) + absf(c.g - a.g) + absf(c.b - a.b) > 0.06: return true
	return false

static func put() -> bool:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null: return false
	f.store_string(TEXT); f.close(); return true
static func drop() -> void:
	if FileAccess.file_exists(path): DirAccess.remove_absolute(path)

## a setting changed (Main.apply_settings), or the ladder did (climbed): the next start is to be in the way that is wanted now
static func settle() -> void:
	if not here(): return
	var S := known()
	if str(Store.settings.get("draw", "auto")) == "light" and S.bad: S.bad = false; S.tries = 0; keep(S)   # (asked for by hand: tried once more)
	if not wanted(S): drop()
	elif S.ok and not proving: put()
## the ladder has come up to 매우 높음 in the light one and stays there: this computer can have the fine one, once
static func climbed() -> void:
	if Gfx.fplus or not here() or str(Store.settings.get("draw", "auto")) != "auto": return
	var S := known()
	if not S.need or S.back: return
	S.need = false; S.back = true; keep(S); drop(); Store.save_level(mini(Store.level_saved(), 2))
## whether the next start will be in the other way than this one: 1 in the light one, 2 in the fine one, 0 no; -1: the light
## one is asked for and does not work here
static func next() -> int:
	if not here() or fell: return 0
	var S := known(); var want := wanted(S)
	if want and Gfx.fplus: return -1 if S.bad else 1
	return 2 if not want and not Gfx.fplus else 0
## 다시 켜기: the game closed and started in the other way at once (the light one for the first time: as a trial)
static func again() -> void:
	var S := known()
	if not wanted(S): drop(); restart(false); return
	if S.ok: put(); restart(false); return
	S.tries += 1; keep(S); restart(true)
