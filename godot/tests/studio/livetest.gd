extends "res://tests/studio/live.gd"
## 촬영소 (1.111.0): the filming mode's own check, without a window: real key events go in; three points, a change of speed and of
## camera, the fight held still a while, keys the game would read itself pressed by hand; saved. studio.sh live plays the file.
const DO := [[60, KEY_F2], [90, KEY_F2], [120, KEY_F2], [200, KEY_F2], [230, KEY_F2], [250, KEY_F2], [260, KEY_F2], [265, KEY_F2], [300, KEY_F9], [360, KEY_F6], [420, KEY_F7], [480, KEY_F7], [490, KEY_F9], [540, KEY_F6], [600, KEY_F9], [620, KEY_F10], [1000, KEY_F10], [1010, KEY_F1]]
const HOLD := [[270, KEY_I, true], [330, KEY_I, false], [340, KEY_W, true], [345, KEY_SPACE, true], [380, KEY_W, false], [385, KEY_SPACE, false], [400, KEY_J, true], [470, KEY_J, false], [500, KEY_BRACKETLEFT, true], [560, KEY_BRACKETLEFT, false]]
var stood := Vector3.ZERO; var went := 0.0; var hung := Vector3.ZERO; var stood_gf := 0; var still := true; var slid := 0.0; var where := Vector3.ZERO
func _ready() -> void: super(); save_to = "user://livetest.json"; DirAccess.remove_absolute(save_to)
func press(c: Key, d: bool) -> void: var e := InputEventKey.new(); e.physical_keycode = c; e.keycode = c; e.pressed = d; Input.parse_input_event(e)
func film() -> void:
	super()
	if not on: return
	for q in DO:
		if q[0] == frames: press(q[1], true); press(q[1], false)
	for q in HOLD:
		if q[0] == frames: press(q[1], q[2])
	if frames == 331: where = at
	if frames == 339: slid = at.distance_to(where)
	if frames == 425: stood = main.player.pos; stood_gf = gf; hung = at
	if frames == 475: still = main.player.pos == stood and gf == stood_gf; went = at.distance_to(hung)
	if frames < 1020: return
	var d = JSON.parse_string(FileAccess.get_file_as_string(save_to)); var ok: bool = d is Dictionary and d.shots[0].keys.size() == 3 and d.speeds.size() == 2 and d.views.size() >= 2 and mode == "free" and keys_.is_empty()
	print("LIVE %s: three points and two speeds saved %s; held, the fight stood still %s and the camera went %.2f m; let go, it glided %.2f m" % ["ok" if ok and still and went > 0.3 and slid > 0.05 else "BAD", ok, still, went, slid])
	print("TRACE ", " ".join(mark)); on = false; get_tree().quit()
