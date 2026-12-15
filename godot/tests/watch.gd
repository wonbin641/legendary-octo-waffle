extends Logger
## The checks' own ear on the engine's log (1.76.1, the code review of 1.74.0, G-1): Godot ends only the function a script
## error happens in and runs on, so a check cut off half way left its run saying ALL OK, and the engine's own errors (a null
## font, a size below zero) went by in the log unread. Each run (run, aim, touch, a fight piece) adds one as it starts and
## asks it at the end: every script error and every engine error (not its warnings) that came while no check was expecting
## one fails the run, the first few named. A check that makes one on purpose (a broken file read back, Main.qa_error's error
## card) says so around it: expect(true) ... expect(false), the errors between them counted apart.
var _m := Mutex.new()
var _expecting := 0
var script_n := 0     # script errors no check expected
var engine_n := 0     # the engine's errors (and a shader's) no check expected
var expected_n := 0   # those a check made on purpose
var heard: Array = [] # the first few of those not expected: what, and where

func expect(on: bool) -> void:
	_m.lock(); _expecting = maxi(0, _expecting + (1 if on else -1)); _m.unlock()

func _log_error(function: String, file: String, line: int, code: String, rationale: String, _notify: bool, error_type: int, _bt: Array[ScriptBacktrace]) -> void:
	if error_type == ERROR_TYPE_WARNING: return
	_m.lock()
	if _expecting > 0: expected_n += 1
	else:
		if error_type == ERROR_TYPE_SCRIPT: script_n += 1
		else: engine_n += 1
		if heard.size() < 6: heard.push_back("%s (%s:%d %s)" % [rationale if rationale != "" else code, file.get_file(), line, function])
	_m.unlock()

func _log_message(_message: String, _error: bool) -> void:
	pass

## no error came that no check expected
func clean() -> bool:
	_m.lock(); var ok := script_n == 0 and engine_n == 0; _m.unlock()
	return ok

## what came: the counts, and the first few not expected
func said() -> String:
	_m.lock(); var s := "%d script errors and %d engine errors not expected (%d expected); first: %s" % [script_n, engine_n, expected_n, str(heard)]; _m.unlock()
	return s

## the run's own checks at its end, in the same words in every test (told in both modes and never written to the ledger:
## they are the run's, not a check's): [name, ok, info] for each. told: the checks the run told
func verdicts(told: int) -> Array:
	return [["the run heard no script error and no engine error that a check did not expect (a check cut off half way, a null font)", clean(), said()],
		["the run told its checks (an --only that ran nothing, or a run cut off before its first, is no pass)", told > 0, told]]
