extends "res://tests/bench.gd"
## tests/bench.gd on a player's computer: without the screen's own pace (수직 동기화 off), and told when the window was not in front
var away := 0
func _process(_dt: float) -> void:
	if main == null: return
	if DisplayServer.window_get_vsync_mode() != DisplayServer.VSYNC_DISABLED: DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	if main.state == "paused": main.ui.show_screen(""); main._set_state("playing"); Snd.away(false); away += 1; print("AWAY %d: another window was clicked; measure it again" % away)
