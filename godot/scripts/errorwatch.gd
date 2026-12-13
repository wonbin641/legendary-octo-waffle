class_name ErrorWatch
extends Logger
## 1.74.0 (the skill game-detail-bar's 12: "an error never freezes the game or costs the save"): what the engine logs, watched.
## In Godot a script error ends only the function it happened in and the game runs on, often wrong (a half-done step, a screen
## not drawn). Each such error is kept here (from whichever thread logged it, under a lock) for Main to show the error card the
## next frame: what happened in a line, and its details to copy for a bug report. The engine's own warnings and errors (a
## shader, a sound) are not the game's mistakes and are left to its log. Installed once, as the game starts (Main._ready)
static var _lock := Mutex.new()
static var count := 0            # script errors since the game started
static var pending: Array = []   # those not yet shown: {"msg", "at"} (the first few of a burst; count goes on)
static var installed := false

func _log_error(function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
	if error_type != ERROR_TYPE_SCRIPT: return
	_lock.lock()
	count += 1
	if pending.size() < 8: pending.push_back({"msg": rationale if rationale != "" else code, "at": "%s:%d %s()" % [file.get_file(), line, function]})
	_lock.unlock()

func _log_message(_message: String, _error: bool) -> void:
	pass

static func install() -> void:
	if installed: return
	installed = true; OS.add_logger(ErrorWatch.new())

## the errors not yet shown, taken (Main, each frame there is one)
static func take() -> Array:
	_lock.lock(); var out := pending.duplicate(); pending.clear(); _lock.unlock()
	return out
