class_name Pad
## a game pad (1.71.0; the handover's list, from the skill: "controller support (rumble on big events)", "sticks get a circular
## deadzone (about 0.15 to 0.2) with the rest of the range rescaled to start from zero", "game code reads actions, never raw
## keys", "prompts follow the bindings", "nothing stays stuck"). The fight reads the keys by their place (physical_keycode), so
## each of the pad's buttons stands for the key that does the same, from the tables below: whatever a key does (a realm battle's
## keys, stage 5's throws, a ride) the pad does too, from one place. The sticks, the triggers and what is held down Main reads
## itself (Main._pad_input, Main._read_keys). In the menus Godot's own ui actions move the focus by the D-pad and the left
## stick and press with A; B is Esc there. The names on the screen are an Xbox pad's, a PlayStation pad's when its name says so

## a stick: nothing within DEAD of its middle (a stick resting a little off centre stands still), the rest of the way rescaled to
## start from zero so a slight push is a slow walk; never longer than 1, a circle and not a square (no faster on a diagonal)
const DEAD := 0.18
static func stick(v: Vector2, dead := DEAD) -> Vector2:
	var m := v.length()
	if m <= dead: return Vector2.ZERO
	return v / m * minf((m - dead) / (1.0 - dead), 1.0)

## the look stick in radians a second: its push squared, so near the middle it creeps (the aim) and at the edge it turns YAW
## across (about 180 degrees a second) and PITCH up and down. Main gives it as the mouse's movement, so aiming down the sights
## slows it as it slows the mouse
const YAW := 3.2; const PITCH := 2.2
static func look(v: Vector2) -> Vector2:
	var s := stick(v)
	return Vector2(s.x * YAW, s.y * PITCH) * s.length()

## a trigger counts as pulled past PULL and let go under LET (apart, so a trigger resting near the line does not chatter)
const PULL := 0.4; const LET := 0.25

## the fight: the key each button stands for. B is the blade (V) on foot and the way down in a jetpack's flight (held: Main);
## the shoulders change guns as the mouse's wheel does, the triggers fire and aim as the mouse's buttons, the left stick's press
## sprints till you stop pushing forward; the D-pad's right gets you off an animal while you ride (X), else stage 5's eraser
const FIGHT := {
	JOY_BUTTON_A: KEY_SPACE, JOY_BUTTON_B: KEY_V, JOY_BUTTON_X: KEY_R, JOY_BUTTON_Y: KEY_G, JOY_BUTTON_RIGHT_STICK: KEY_V,
	JOY_BUTTON_DPAD_UP: KEY_E, JOY_BUTTON_DPAD_DOWN: KEY_F, JOY_BUTTON_DPAD_LEFT: KEY_T, JOY_BUTTON_DPAD_RIGHT: KEY_Z,
	JOY_BUTTON_BACK: KEY_M, JOY_BUTTON_START: KEY_ESCAPE,
}
## a realm battle (stage 6): its own keys, as Main.realm_key reads them (the shoulders its people's step and the ultimate)
const REALM := {
	JOY_BUTTON_A: KEY_SPACE, JOY_BUTTON_B: KEY_V, JOY_BUTTON_X: KEY_R, JOY_BUTTON_Y: KEY_G, JOY_BUTTON_RIGHT_STICK: KEY_V,
	JOY_BUTTON_LEFT_SHOULDER: KEY_SHIFT, JOY_BUTTON_RIGHT_SHOULDER: KEY_X, JOY_BUTTON_DPAD_DOWN: KEY_F,
	JOY_BUTTON_DPAD_LEFT: KEY_TAB, JOY_BUTTON_DPAD_RIGHT: KEY_B, JOY_BUTTON_BACK: KEY_M, JOY_BUTTON_START: KEY_ESCAPE,
}
## off the fight (the menus, the pause, the map, the rune altar): B goes back as Esc does, 메뉴 too but only out of the pause
## (on the 메인메뉴 it would leave for the 초기화면), 보기 opens and shuts the map as M does
const MENU := {JOY_BUTTON_B: KEY_ESCAPE, JOY_BUTTON_START: KEY_ESCAPE, JOY_BUTTON_BACK: KEY_M}

## a PlayStation pad, by the name the system gives it
static func is_ps(dev: int) -> bool:
	var n := Input.get_joy_name(dev).to_lower()
	return ["playstation", "dualshock", "dualsense", "ps3", "ps4", "ps5", "sony"].any(func(w: String) -> bool: return n.contains(w))

const XBOX := {
	JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y", JOY_BUTTON_LEFT_SHOULDER: "LB", JOY_BUTTON_RIGHT_SHOULDER: "RB",
	JOY_BUTTON_BACK: "보기", JOY_BUTTON_START: "메뉴", JOY_BUTTON_LEFT_STICK: "왼쪽 스틱", JOY_BUTTON_RIGHT_STICK: "오른쪽 스틱",
	JOY_BUTTON_DPAD_UP: "십자 위", JOY_BUTTON_DPAD_DOWN: "십자 아래", JOY_BUTTON_DPAD_LEFT: "십자 왼쪽", JOY_BUTTON_DPAD_RIGHT: "십자 오른쪽",
}
const PS := {
	JOY_BUTTON_A: "×", JOY_BUTTON_B: "○", JOY_BUTTON_X: "□", JOY_BUTTON_Y: "△", JOY_BUTTON_LEFT_SHOULDER: "L1", JOY_BUTTON_RIGHT_SHOULDER: "R1",
	JOY_BUTTON_BACK: "만들기", JOY_BUTTON_START: "옵션",
}
## a button's name on the screen, "버튼" after it (so the words after it always take 으로): "X 버튼", "□ 버튼"; the triggers by
## their axis (-1 the left, -2 the right): "RT 버튼", "R2 버튼"
static func label(b: int, ps := false) -> String:
	if b == -1: return ("L2" if ps else "LT") + " 버튼"
	if b == -2: return ("R2" if ps else "RT") + " 버튼"
	return str(PS.get(b, XBOX.get(b, "?")) if ps else XBOX.get(b, "?")) + " 버튼"

## how hard to rumble for Snd.buzz's milliseconds (the phone's buzz on big events: 30 a hit landed, 80 to 220 a bite, a blast,
## a fall): the light motor from a little, the heavy one only for the big ones
static func rumble(ms: int) -> Vector2:
	return Vector2(clampf(ms / 200.0, 0.15, 1.0), clampf((ms - 60) / 160.0, 0.0, 1.0))

## Godot's own menu actions as the pad needs them (from Main._ready): A presses what has the focus and B shuts a drop-down list
## (Godot 4.7's ui_accept and ui_cancel have only keys; its ui_up and the rest already have the D-pad and the left stick).
## Any pad (device -1)
static func ui_actions() -> void:
	for a: Array in [["ui_accept", JOY_BUTTON_A], ["ui_cancel", JOY_BUTTON_B]]:
		var e := InputEventJoypadButton.new(); e.device = -1; e.button_index = a[1]
		if not InputMap.action_has_event(a[0], e): InputMap.action_add_event(a[0], e)
