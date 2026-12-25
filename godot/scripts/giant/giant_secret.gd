class_name GiantSecret
extends Node3D
## The film after the giant of lightning has fallen (5-2's clear; (다음 버전), the owner's: "5-2를 클리어한후 욕실 벽면의 거대한 문이 열리면서
## 거인의 약 보관소가 드러나는데 거인은 사실 작아지는 약을 먹고 그 장난감집같은 곳에서 지내고 놀기도 했던 것이였다. …"): the huge door in the bathroom's south wall swings open on his storage (GiantVault); on the blackboard at its end is what
## he did with it all, and there it is as it was (GiantDen, after the owner's film of him): he drinks 작아지는 약 beside his 장난감 집,
## shrinks in blue smoke, lives and plays in it, drinks 돌아오는 약 and is himself again; and the 주인공 takes the two that are of the
## size for a man. From here on Potion is theirs.
## Made and let go as GiantFilm is, by the same rules: it borrows the stage's camera, its lights and its room (only the door's leaf
## and the dark behind it are moved, and put back), plays from no random numbers of the game's, and ends the same however it ends.

# ---------------- what he does ----------------
const AT := Vector3(-14.0, 0.0, 2.0)   # where he stands beside the house
const BLUE_K := 30.0; const GOLD_K := 3.7                       # how big his flask and his bottle are (as many times as in your hand)
const T_SHRINK := 5.55; const T_GROW := 3.35                     # when his body begins to change, in each clip; how long it takes
const D_SHRINK := 2.2; const D_GROW := 2.5
const FLOOR_R := Vector3(-9.6, 0.0, 6.6)                         # where he puts the flask down (from between his feet)
const HOLD := {"at": Vector3(5.4, -9.6, 9.0), "pole": Vector3(0.9, -0.7, -0.35), "f": Vector3(-0.55, 0.12, 0.83), "p": Vector3(-0.25, 0.95, 0.10), "fist": 0.42, "spread": 0.15}
const SIP := {"at": Vector3(7.6, 2.4, 6.4), "pole": Vector3(1.0, -0.14, -0.15), "f": Vector3(-0.60, 0.55, 0.30), "p": Vector3(-0.55, 0.0, -0.85), "fist": 0.44, "spread": 0.15, "up": 0.24}
const SIP2 := {"at": Vector3(7.6, 4.0, 5.8), "pole": Vector3(1.0, 0.0, -0.12), "f": Vector3(-0.64, 0.50, 0.28), "p": Vector3(-0.54, -0.06, -0.86), "fist": 0.44, "spread": 0.15, "up": 0.30}
const LOOSE := {"at": Vector3(9.4, -12.6, 2.6), "pole": Vector3(0.9, -0.1, -0.5), "f": Vector3(0.10, -0.92, 0.36), "p": Vector3(-0.80, -0.05, -0.55), "fist": 0.18, "spread": 0.35, "up": 0.05}
const BOTH := [[0.0, LIFT], [0.25, LIFT], [0.90, TIP], [1.62, TIP2], [2.0, LIFT], [2.45, {"at": Vector3(2.0, -7.0, 15.0), "pole": Vector3(1.0, -0.2, -0.3), "f": Vector3(-0.10, 0.30, 0.95), "p": Vector3(-1.0, 0.0, 0.0), "fist": 0.22}, 1], [2.60, {"at": Vector3(3.4, -6.6, 14.4), "pole": Vector3(1.0, -0.2, -0.3), "f": Vector3(-0.10, 0.30, 0.95), "p": Vector3(-1.0, 0.0, 0.0), "fist": 0.08}, 1], [3.3, OPEN_], [5.2, OPEN_], [6.1, SHUT_], [7.0, SHUT_]]   # (the small bottle, as big to him as it is, in both hands; then his arms wide; then his fists)
const LIFT := {"at": Vector3(1.9, -9.0, 10.5), "pole": Vector3(1.0, -0.6, -0.4), "f": Vector3(-0.15, -0.10, 1.0), "p": Vector3(-1.0, 0.05, 0.0), "fist": 0.22}
const TIP := {"at": Vector3(1.9, 4.0, 11.0), "pole": Vector3(1.0, -0.25, -0.1), "f": Vector3(-0.20, 0.55, 0.80), "p": Vector3(-1.0, 0.0, 0.0), "fist": 0.22, "up": 0.16}
const TIP2 := {"at": Vector3(1.9, 7.0, 10.0), "pole": Vector3(1.0, -0.10, 0.0), "f": Vector3(-0.20, 0.75, 0.62), "p": Vector3(-1.0, 0.0, 0.0), "fist": 0.22, "up": 0.24}
const CLIPS := {
	# he looks at the flask in his hand, drinks it, puts it down beside his foot, and shrinks
	"drink": {
		"stand": [[Vector3(4.6, 0, 0.6), 0.20], [Vector3(-4.6, 0, -0.4), -0.18]],
		"hips": [[0.0, Vector3(0.6, -0.2, 0)], [1.6, Vector3(0.3, -0.1, 0.2)], [3.0, Vector3(0.2, 0, 0.6)], [3.45, Vector3(0, -0.6, 0)], [4.15, Vector3(-1.6, -10.4, -6.4), 1], [4.40, Vector3(-1.6, -10.4, -6.4), 1], [5.25, Vector3(0, -0.4, 0)], [6.2, Vector3(0, -1.3, 0)], [7.6, Vector3(0, -0.8, 0)], [9.5, Vector3(0, 0, 0), 1]],
		"lean": [[0.0, Vector3(0.02, 0, 0)], [2.0, Vector3(-0.06, 0, 0)], [3.0, Vector3(-0.08, 0, 0)], [3.45, Vector3(0.10, 0, 0)], [4.15, Vector3(0.70, 0.10, -0.06), 1], [4.40, Vector3(0.70, 0.10, -0.06), 1], [5.25, Vector3(0.10, 0, 0)], [6.2, Vector3(0.16, 0, 0)], [7.8, Vector3(0.02, 0, 0)], [9.5, Vector3(-0.02, 0, 0), 1]],
		"back": [[0.0, Vector3(0.12, 0.05, 0)], [1.2, Vector3(0.08, 0, 0)], [2.0, Vector3(-0.14, -0.08, 0)], [3.0, Vector3(-0.22, -0.10, 0)], [3.45, Vector3(0.14, 0, 0)], [4.15, Vector3(0.72, 0.18, -0.10), 1], [4.40, Vector3(0.70, 0.18, -0.10), 1], [5.25, Vector3(0.18, 0, 0)], [6.2, Vector3(0.24, 0, 0)], [7.8, Vector3(0.04, 0, 0)], [9.5, Vector3(-0.06, 0, 0), 1]],
		"hand_r": [[0.0, HOLD], [1.15, HOLD], [1.85, SIP], [2.9, SIP2], [3.05, SIP2, 1], [3.55, {"at": Vector3(7.6, -8.0, 9.0), "pole": Vector3(0.9, -0.5, -0.35), "f": Vector3(-0.2, -0.35, 0.92), "p": Vector3(-0.85, 0.30, 0.0), "fist": 0.42, "spread": 0.15}], [4.15, {"w": Vector3(-11.6, 4.2, 4.3), "room": true, "pole": Vector3(1.0, 0.0, -0.4), "f": Vector3(0.10, -0.76, 0.64), "p": Vector3(0.97, -0.18, 0.10), "fist": 0.42, "spread": 0.15}, 1], [4.36, {"w": Vector3(-11.6, 4.2, 4.3), "room": true, "pole": Vector3(1.0, 0.0, -0.4), "f": Vector3(0.10, -0.76, 0.64), "p": Vector3(0.97, -0.18, 0.10), "fist": 0.16, "spread": 0.35}, 1], [5.2, LOOSE], [6.1, {"at": Vector3(10.2, -9.2, 6.0), "pole": Vector3(0.9, -0.2, -0.5), "f": Vector3(0.15, -0.60, 0.78), "p": Vector3(-0.70, 0.40, 0.45), "fist": 0.10, "spread": 0.55, "up": 0.10}], [7.8, LOOSE], [9.5, LOOSE]],
		"hand_l": [[0.0, {}], [1.6, {}], [2.4, {"at": Vector3(9.0, -14.5, -1.5), "pole": Vector3(0.7, 0, -0.8), "f": Vector3(0.05, -0.98, 0.1), "p": Vector3(-0.85, 0, -0.4), "fist": 0.30}], [3.4, {}], [4.15, {"at": Vector3(8.6, -9.6, 6.5), "pole": Vector3(0.9, 0.2, -0.6), "f": Vector3(0.0, -0.9, 0.4), "p": Vector3(-0.8, 0, -0.5), "fist": 0.25}], [5.2, LOOSE], [6.1, {"at": Vector3(10.2, -9.2, 6.0), "pole": Vector3(0.9, -0.2, -0.5), "f": Vector3(0.15, -0.60, 0.78), "p": Vector3(-0.70, 0.40, 0.45), "fist": 0.10, "spread": 0.55, "up": 0.10}], [7.8, LOOSE], [9.5, LOOSE]],
		"look": [[0.0, Vector3(-4.6, 25.0, 13.0)], [1.05, Vector3(-4.6, 26.0, 13.0)], [1.75, Vector3(-20.0, 43.0, 26.0)], [2.9, Vector3(-19.0, 54.0, 24.0)], [3.35, Vector3(-8.0, 20.0, 22.0)], [4.1, Vector3(-10.0, 1.0, 9.0)], [4.5, Vector3(-9.0, 4.0, 14.0)], [5.3, Vector3(0.0, 14.0, 24.0)], [6.3, Vector3(-3.0, 17.0, 20.0)], [7.6, Vector3(10.0, 34.0, 60.0)], [8.4, Vector3(60.0, 90.0, 26.0)], [9.5, Vector3(66.0, 100.0, 22.0), 1]],
		"eyes": [[0.0, 0.18]], "open": [[1.6, 0.0], [1.95, 0.42], [3.0, 0.42], [3.3, 0.05], [5.6, 0.10], [6.2, 0.35], [7.6, 0.15], [9.0, 0.12]], "wide": [[5.4, 0.0], [6.0, 0.5], [8.0, 0.35], [9.5, 0.25]], "rage": [[0, 0.10]], "trem": [[5.2, 0.0], [5.9, 0.8], [7.4, 0.6], [7.9, 0.0]], "breath": [[0, 1.0], [5.5, 1.8], [9.0, 1.6]]},
	# a tenth as tall now: up to his house
	"walk": {
		"stand": [[Vector3(3.4, 0, 4.0), 0.05], [Vector3(-3.4, 0, -6.0), -0.05]],
		"steps": [[1, 0.10, 0.62, Vector3(-3.2, 0, 14.0), -0.06, 3.0, {"hard": 0.5}], [0, 0.66, 1.18, Vector3(3.2, 0, 27.0), 0.06, 3.0, {"hard": 0.5}], [1, 1.22, 1.74, Vector3(-3.2, 0, 40.0), -0.06, 3.0, {"hard": 0.5}], [0, 1.78, 2.34, Vector3(3.2, 2.7, 53.0), 0.05, 4.5, {"hard": 0.5}], [1, 2.40, 3.0, Vector3(-3.2, 5.4, 60.0), -0.04, 4.5, {"hard": 0.5}]],
		"hips": [[0, Vector3(0, -0.5, 0)]], "lean": [[0, Vector3(0.05, 0, 0)]], "back": [[0, Vector3(0.0, 0, 0)], [1.2, Vector3(-0.08, 0, 0)]], "look": [[0, Vector3(0, 60, 150)], [1.0, Vector3(20, 96, 150)], [2.0, Vector3(-24, 84, 150)], [3.0, Vector3(0, 50, 160)]], "smile": [[0.4, 0.0], [1.4, 0.7]], "breath": [[0, 1.2]]},
	# at home in it: on his sofa, in his bath (and among his bricks: as he plays in GiantFilm, _clip)
	"sofa": {
		"sit": {"at": Vector3.ZERO, "yaw": 0.0, "foot_l": {"at": Vector3(1.6, 0.0, 12.2), "yaw": 0.10, "pitch": 0.0, "knee": Vector3(0.06, 0.5, 1.0)}, "foot_r": {"at": Vector3(-1.2, 0.0, 14.8), "yaw": -0.06, "pitch": 0.0, "knee": Vector3(-0.02, 0.5, 1.0)}},
		"hips": [[0, Vector3(0, -11.2, 0)]], "lean": [[0, Vector3(-0.24, 0, 0)]], "back": [[0, Vector3(-0.02, 0, 0)]],
		"hand_l": [[0, {"w": Vector3(19.0, 21.2, -5.6), "room": true, "pole": Vector3(0.1, -0.7, -0.8), "f": Vector3(0.90, -0.24, 0.36), "p": Vector3(-0.1, -1.0, 0.1), "fist": 0.14, "spread": 0.3, "up": 0.10}]], "hand_r": [[0, {"w": Vector3(-19.0, 21.2, -5.6), "room": true, "pole": Vector3(0.1, -0.7, -0.8), "f": Vector3(-0.90, -0.24, 0.36), "p": Vector3(0.1, -1.0, 0.1), "fist": 0.14, "spread": 0.3, "up": 0.10}]],   # (along its back)
		"look": [[0, Vector3(-60, 24, 80)], [0.9, Vector3(30, 26, 90)], [2.0, Vector3(40, 28, 90)]], "smile": [[0, 0.75], [1.0, 1.0]], "breath": [[0, 1.0]]},
	"bath": {
		"sit": {"at": Vector3.ZERO, "yaw": 0.0, "foot_l": {"at": Vector3(4.0, 1.0, 21.0), "yaw": 0.1, "pitch": -1.2, "knee": Vector3(0.2, 1.0, 0.4)}, "foot_r": {"at": Vector3(-4.0, 1.0, 21.0), "yaw": -0.1, "pitch": -1.2, "knee": Vector3(-0.2, 1.0, 0.4)}},
		"hips": [[0, Vector3(0, -18.6, 0)]], "lean": [[0, Vector3(-0.42, 0, 0)]], "back": [[0, Vector3(0.10, 0, 0)]],
		"hand_l": [[0, {"w": Vector3(18.6, 10.7, -5.0), "room": true, "pole": Vector3(0.1, -0.5, -0.9), "f": Vector3(0.86, -0.20, 0.46), "p": Vector3(-0.1, -1.0, 0.1), "fist": 0.14, "spread": 0.3, "up": 0.10}]], "hand_r": [[0, {"w": Vector3(-18.6, 10.7, -5.0), "room": true, "pole": Vector3(0.1, -0.5, -0.9), "f": Vector3(-0.86, -0.20, 0.46), "p": Vector3(0.1, -1.0, 0.1), "fist": 0.14, "spread": 0.3, "up": 0.10}]],   # (along its rim)
		"look": [[0, Vector3(-10, 10, 40)], [0.8, Vector3(-6, 14, 60)], [2.0, Vector3(0, 40, 70)]], "smile": [[0, 0.9]], "breath": [[0, 1.3]]},
	# and himself again: the little bottle in both hands, down, his arms wide, and up
	"grow": {
		"stand": [[Vector3(4.6, 0, 0.4), 0.20], [Vector3(-4.6, 0, -0.2), -0.18]],
		"hips": [[0, Vector3(0, -0.4, 0)], [1.5, Vector3(0, 0, 0.4)], [1.9, Vector3(0, -0.8, 0)], [2.45, Vector3(0, -13.6, -5.4), 1], [2.62, Vector3(0, -13.6, -5.4), 1], [3.2, Vector3(0, -0.4, 0)], [4.6, Vector3(0, 0.2, 0.4)], [6.0, Vector3(0, -0.4, 0)], [7.0, Vector3(0, -0.5, 0), 1]],
		"lean": [[0, Vector3(0.05, 0, 0)], [1.4, Vector3(-0.08, 0, 0)], [1.9, Vector3(0.14, 0, 0)], [2.45, Vector3(0.46, 0, 0), 1], [2.62, Vector3(0.45, 0, 0), 1], [3.2, Vector3(0.02, 0, 0)], [4.6, Vector3(-0.10, 0, 0)], [6.0, Vector3(0.02, 0, 0)], [7.0, Vector3(0.05, 0, 0), 1]],
		"back": [[0, Vector3(0.20, 0, 0)], [0.7, Vector3(0.05, 0, 0)], [1.4, Vector3(-0.22, 0, 0)], [1.9, Vector3(0.20, 0, 0)], [2.45, Vector3(0.52, 0, 0), 1], [2.62, Vector3(0.50, 0, 0), 1], [3.2, Vector3(-0.02, 0, 0)], [4.6, Vector3(-0.22, 0, 0)], [6.0, Vector3(0.06, 0, 0)], [7.0, Vector3(0.16, 0, 0), 1]],
		"hand_l": BOTH, "hand_r": BOTH,
		"look": [[0, Vector3(0, 27, 14)], [0.7, Vector3(0, 40, 26)], [1.4, Vector3(0, 62, 26)], [1.9, Vector3(0, 18, 24)], [2.45, Vector3(0, 6, 22)], [3.2, Vector3(0, 40, 60)], [4.4, Vector3(0, 62, 46)], [5.4, Vector3(0, 50, 60)], [6.2, Vector3(3, 22, 60)], [7.0, Vector3(3, 20, 60), 1]],
		"open": [[0.6, 0.0], [0.85, 0.42], [1.5, 0.42], [1.8, 0.0], [3.4, 0.0], [4.2, 0.45], [5.4, 0.25], [6.2, 0.0]], "rage": [[0, 0.0], [5.4, 0.0], [6.4, 0.45]], "trem": [[3.1, 0.0], [3.7, 0.6], [5.6, 0.5], [6.1, 0.0]], "breath": [[0, 1.0], [3.4, 1.8], [7, 1.8]]},
}
const OPEN_ := {"at": Vector3(16.4, -3.6, 3.4), "pole": Vector3(0.2, -1.0, -0.4), "f": Vector3(0.92, 0.10, 0.36), "p": Vector3(0.05, 0.86, 0.50), "fist": -0.10, "spread": 0.55, "up": 0.14}
const SHUT_ := {"at": Vector3(11.4, -11.2, 2.6), "pole": Vector3(0.85, 0.0, -0.6), "f": Vector3(0.0, -0.92, 0.38), "p": Vector3(-0.85, 0.0, -0.45), "fist": 1.0, "up": 0.10}

# ---------------- the shots ----------------
const LATCH := 0.95; const CREAK := 1.25; const AJAR := 4.6; const WIDE := 1.74   # the door: when its lever goes down and its leaf moves, how long that takes, how far it goes (radians)
## as GiantFilm's: a stretch of a clip (its own seconds a to b) seen by a camera (eye, to, fov in the clip's seconds as well); set: where;
## line: what is said under it, kept until the next that says something; dip: black at its two ends
const SHOTS := [
	{"name": "door", "clip": "", "a": 0.0, "b": 5.4, "set": "bath", "dip": [0.7, 0.0], "line": "거인이 쓰러지자, 욕실 벽의 거대한 문이 열렸습니다",
		"eye": [[0, Vector3(3.0, 1.25, 50.6)], [5.4, Vector3(2.1, 1.55, 53.0)]], "to": [[0, Vector3(-0.6, 6.6, 70)], [2.4, Vector3(-0.2, 8.6, 70)], [5.4, Vector3(0.4, 11.0, 74)]], "fov": [[0, 62.0], [5.4, 58.0]]},
	{"name": "enter", "clip": "", "a": 5.4, "b": 12.6, "set": "hall", "line": "문 너머는 거인의 약 보관소였습니다",
		"eye": [[5.4, Vector3(1.5, 2.3, 55.0)], [7.0, Vector3(1.0, 3.4, 64.5)], [9.2, Vector3(0.5, 3.9, 73.0)], [12.6, Vector3(0.1, 2.9, 78.6), 1]], "to": [[5.4, Vector3(0.2, 8.4, 84)], [7.2, Vector3(0.3, 13.0, 104)], [8.9, Vector3(0.2, 12.4, 104)], [12.6, Vector3(0.0, 6.0, 95.4), 1]], "fov": [[5.4, 62.0], [8.4, 64.0], [12.6, 60.0]]},
	{"name": "cage", "clip": "", "a": 0.0, "b": 4.5, "set": "hall", "light": "cage", "of": "cage", "her": "desk", "line": "그 안에, 한 사람이 갇혀 있었습니다", "eye": [[0, Vector3(1.55, 1.82, -8.6)], [4.5, Vector3(1.40, 1.80, -7.9)]], "to": [[0, Vector3(-1.45, 1.35, 0)], [4.5, Vector3(-0.95, 1.55, 0)]], "fov": [[0, 35.0], [4.5, 36.0]]},
	{"name": "her", "clip": "", "a": 4.5, "b": 9.2, "set": "hall", "light": "cage", "of": "cage", "her": "bars", "line": "저는 거인의 아내예요. 이 약들은 모두 제가 만들었어요", "eye": [[4.5, Vector3(0.98, 1.80, -5.50)], [9.2, Vector3(0.93, 1.79, -5.42)]], "to": [[4.5, Vector3(0.52, 1.725, -3.8)]], "fov": [[4.5, 18.5], [9.2, 16.5]]},
	{"name": "bottle", "clip": "", "a": 9.2, "b": 12.8, "set": "hall", "light": "cage", "of": "cage", "her": "bars", "line": "남편도 본래는 보통 사람이었어요", "eye": [[9.2, Vector3(0.80, 1.46, -5.05)], [12.8, Vector3(0.74, 1.44, -4.92)]], "to": [[9.2, Vector3(0.57, 1.39, -4.1)]], "fov": [[9.2, 25.0], [12.8, 21.0]]},
	{"name": "couple", "clip": "", "a": 0.0, "b": 4.6, "set": "past", "him": "take", "her": "give", "dip": [0.0, 0.0], "line": "제가 만든 커지는 약을, 남편에게 가장 먼저 보여 주었어요", "of": "vault", "eye": [[0, Vector3(-2.2, 34.6, 39.5)], [4.6, Vector3(-0.8, 35.4, 45.5)]], "to": [[0, Vector3(0.4, 32.0, 84)], [4.6, Vector3(0.4, 33.4, 84)]], "fov": [[0, 30.0], [4.6, 28.5]]},
	{"name": "gulp", "clip": "", "a": 0.75, "b": 3.35, "set": "past", "him": "drain", "her": "wait", "line": "그런데 남편이 마지막 한 방울까지 마셔 버렸어요", "of": "vault", "eye": [[0.7, Vector3(-3.6, 36.6, 47.0)], [3.4, Vector3(-2.4, 37.6, 51.5)]], "to": [[0.7, Vector3(1.4, 35.2, 84)], [3.4, Vector3(1.5, 37.0, 84)]], "fov": [[0.7, 29.0], [3.4, 28.0]]},
	{"name": "roll", "clip": "", "a": 0.0, "b": 1.8, "set": "past", "her": "wait", "of": "vault", "eye": [[0, Vector3(1.0, 3.4, 63.0)], [1.8, Vector3(-0.6, 2.9, 65.0)]], "to": [[0, Vector3(-3.4, 1.9, 80)], [1.8, Vector3(-5.4, 1.9, 80)]], "fov": [[0, 27.0], [1.8, 24.0]]},
	{"name": "drink", "clip": "drink", "a": 0.25, "b": 3.35, "set": "den", "far": 110.0, "dip": [0.35, 0.0], "line": "거인은 사실 작아지는 약을 마시고", "eye": [[0.2, Vector3(-3.0, 32.0, 54.0)], [3.4, Vector3(-5.0, 34.5, 49.0)]], "to": [[0.2, Vector3(-14.4, 31.0, 2)], [1.6, Vector3(-14.0, 34.0, 2)], [3.4, Vector3(-14.0, 35.0, 2)]], "fov": [[0.2, 32.0], [3.4, 29.0]]},
	{"name": "shrink", "clip": "drink", "a": 3.35, "b": 9.1, "set": "den", "eye": [[3.3, Vector3(9.0, 19.0, 100.0)], [5.6, Vector3(7.0, 17.0, 92.0)], [7.6, Vector3(-4.0, 8.0, 48.0)], [9.1, Vector3(-9.4, 3.9, 23.0), 1]], "to": [[3.3, Vector3(2.0, 20.0, 0)], [5.6, Vector3(0.0, 19.0, 0)], [7.6, Vector3(-10.0, 7.0, 0)], [9.1, Vector3(-11.6, 3.2, 0), 1]], "fov": [[3.3, 34.0], [9.1, 34.0]]},
	{"name": "walk", "clip": "walk", "a": 0.3, "b": 3.0, "set": "den", "light": "porch", "near": [[0.3, Vector3(10.9, 3.9, 0.6)], [2.9, Vector3(10.4, 3.6, 1.2)]], "at": [[0.3, Vector3(4.4, 2.5, 10.4)], [2.9, Vector3(5.2, 2.9, 7.0)]], "fov": [[0.3, 46.0], [2.9, 42.0]]},
	{"name": "sofa", "clip": "sofa", "a": 0.0, "b": 1.8, "set": "den", "light": "home", "line": "그 안에서 지내고, 놀기도 했던 것입니다", "near": [[0, Vector3(4.4, 3.4, 6.6)], [1.8, Vector3(4.0, 3.2, 6.0)]], "at": [[0, Vector3(0.1, 2.0, 0.5)]], "fov": [[0, 34.0]]},
	{"name": "bath", "clip": "bath", "a": 0.0, "b": 1.8, "set": "den", "light": "home", "near": [[0, Vector3(-3.4, 3.3, 7.4)], [1.8, Vector3(-3.0, 3.1, 6.9)]], "at": [[0, Vector3(0.0, 1.75, 0.6)]], "fov": [[0, 29.0]]},
	{"name": "bricks", "clip": "bricks", "a": 1.9, "b": 3.7, "set": "den", "light": "home", "near": [[1.9, Vector3(-4.3, 1.55, 9.7)], [3.7, Vector3(-4.0, 1.5, 9.2)]], "at": [[1.9, Vector3(-0.85, 1.32, 4.6)]], "fov": [[1.9, 30.0]]},
	{"name": "grow", "clip": "grow", "a": 0.0, "b": 7.0, "set": "den", "dip": [0.0, 0.5], "line": "그리고 돌아오는 약을 마시면, 다시 원래의 크기로 돌아왔습니다", "eye": [[0, Vector3(-4.6, 3.2, 14.6)], [2.9, Vector3(-5.2, 3.1, 13.8)], [4.0, Vector3(-9.0, 7.0, 38.0)], [5.3, Vector3(-4.0, 17.0, 88.0)], [7.0, Vector3(-5.0, 24.0, 78.0), 1]], "to": [[0, Vector3(-13.6, 2.9, 2)], [2.9, Vector3(-13.8, 2.6, 2)], [4.0, Vector3(-13.0, 8.0, 2)], [5.3, Vector3(-9.0, 21.0, 2)], [7.0, Vector3(-12.0, 28.0, 2), 1]], "fov": [[0, 26.0], [2.9, 26.0], [4.2, 34.0], [7.0, 34.0]]},
	{"name": "find", "clip": "", "a": 0.0, "b": 4.2, "set": "hall", "dip": [0.5, 0.0], "line": "보관소에는 사람 크기에 맞는 약도 있었습니다", "eye": [[0, Vector3(10.6, 2.35, 83.6)], [1.8, Vector3(11.5, 2.05, 81.5)], [4.2, Vector3(12.1, 1.95, 80.9)]], "to": [[0, Vector3(13.4, 1.5, 78.4)], [1.8, Vector3(13.9, 1.62, 79.6)], [4.2, Vector3(13.75, 1.55, 79.8)]], "fov": [[0, 44.0], [4.2, 34.0]]},
	{"name": "yours", "clip": "", "a": 4.2, "b": 11.1, "set": "hall", "light": "yours", "dip": [0.0, 0.6], "line": "", "eye": [[4.2, Vector3(12.02, 1.44, 79.76)], [5.6, Vector3(12.00, 1.46, 79.78)], [7.2, Vector3(11.52, 1.52, 79.80)], [10.8, Vector3(11.42, 1.52, 79.80), 1]], "to": [[4.2, Vector3(12.66, 1.27, 79.82)], [5.6, Vector3(12.66, 1.35, 79.82)], [7.2, Vector3(13.05, 1.37, 79.82)], [10.8, Vector3(13.05, 1.37, 79.82), 1]], "fov": [[4.2, 34.0], [10.8, 34.0]]},
]
## what is heard, and shaken, in each: at the clip's second. The score (tools/make_secret_sounds.py) is in three pieces, each begun with
## the shot it was written to; the bottles are Potion's own sounds, deeper for so big a man
const EVENTS := {
	"door": [[0.01, "score", "vault_score1"], [LATCH - 0.115, "hear", "vault_latch", 0.52, "door"], [CREAK, "hear", "vault_creak", 0.48, "door"], [LATCH, "shake", 0.5], [CREAK + 0.9, "shake", 0.35], [CREAK + 1.9, "shake", 0.35], [CREAK + 2.9, "shake", 0.3]],
	"enter": [[CREAK + AJAR, "shake", 0.8]],
	"cage": [[1.42, "her", "rise", 0.85]],
	"drink": [[0.26, "score", "vault_score2"], [2.00, "hear", "pot_gulp", 0.50, "head", 0.70], [2.38, "hear", "pot_gulp", 0.50, "head", 0.66], [2.76, "hear", "pot_gulp", 0.47, "head", 0.72]],
	"shrink": [[4.25, "hear", "pot_set", 0.42, "floor", 0.52], [T_SHRINK, "hear", "pot_shrink", 0.82, "head", 1.0], [8.2, "line", "작아진 몸으로 장난감 집에 들어가"]],
	"walk": [[0.62, "hear", "step", 0.30, "feet", 1.12], [1.18, "hear", "step", 0.30, "feet", 1.18], [1.74, "hear", "step", 0.30, "feet", 1.12], [2.34, "hear", "step", 0.30, "feet", 1.2], [2.96, "hear", "step", 0.28, "feet", 1.15]],
	"sofa": [[0.55, "hear", "giant_hm", 0.42, "head", 1.0]],
	"bath": [[0.18, "hear", "toy_bub_pop", 0.40, "head", 1.0], [0.62, "hear", "toy_bub_pop", 0.32, "head", 1.18], [1.04, "hear", "toy_bub_pop", 0.40, "head", 0.90], [1.40, "hear", "toy_bub_pop", 0.30, "head", 1.3]],
	"bricks": [[2.72, "hear", "giant_set", 0.55, "head", 1.0]],
	"grow": [[1.02, "hear", "pot_gulp", 0.50, "head", 1.0], [1.36, "hear", "pot_gulp", 0.47, "head", 1.06], [2.52, "hear", "pot_set", 0.36, "feet", 1.30], [T_GROW, "hear", "pot_grow", 0.70, "head", 0.891], [T_GROW + D_GROW, "hear", "giant_step", 0.42, "feet", 1.0], [T_GROW + D_GROW, "shake", 1.4]],
	"find": [[0.01, "score", "vault_score3"], [2.32, "hear", "pot_set", 0.42, "mine", 1.22], [3.27, "hear", "pot_set", 0.26, "mine", 1.9]],
	"yours": [[5.5, "tell"]],
}
const SCORE := 1.2    # (over GiantFilm's: nothing is broken in this one, and what is heard in it stands under the score)
## where the 주인공 is in them: [second, place, the way they face], walking from one to the next
const YOU := {
	"door": [[0.0, Vector3(0.5, 0, 58.6), PI], [1.55, Vector3(0.5, 0, 58.6), PI], [2.15, Vector3(0.45, 0, 57.9), PI], [4.75, Vector3(0.45, 0, 57.9), PI], [5.4, Vector3(0.40, 0, 59.0), PI]],
	"enter": [[5.4, Vector3(0.2, 0, 59.2), PI], [12.0, Vector3(0.0, 0, 73.4), PI]],
	"cage": [[0.0, Vector3(0.95, 0, 86.9), PI], [1.7, Vector3(0.95, 0, 89.3), PI], [4.5, Vector3(0.95, 0, 89.3), PI]],
	"find": [[0.0, Vector3(12.3, 0, 76.6), 3.45], [1.35, Vector3(13.1, 0, 79.5), 3.6], [1.75, Vector3(13.26, 0, 79.82), 4.55], [4.2, Vector3(13.26, 0, 79.82), 4.55]],
	"yours": [[4.2, Vector3(13.05, 0, 79.82), 1.62], [11.1, Vector3(13.05, 0, 79.82), 1.62]],
}
## the light of each place, as GiantFilm's: around, the sun, the light from the other side, the exposure, the grade, how he takes it
const LIGHT := {
	"den": {"hemi": ["b9bfce", 0.30], "sun": ["fff0dc", 0.44, 3.0, [-34, 70, 52]], "fill": ["9fb6e8", 0.10, [1.0, 0.42, -0.5]], "exposure": 0.95, "grade": [1.06, 1.05], "far": 240.0, "tone": [0.70, 0.80, 0.77], "pale": 0.42, "rim": [0.10, 0.12, 0.17], "lamps": 1.0},
	"home": {"hemi": ["ffe4c4", 0.36], "sun": ["fff0dc", 0.26, 3.0, [-34, 70, 52]], "fill": ["ffe2bc", 0.36, [0.35, 0.62, 1.0]], "exposure": 0.95, "grade": [1.06, 1.05], "far": 90.0, "tone": [0.92, 1.02, 1.00], "pale": 0.42, "rim": [0.12, 0.09, 0.05], "lamps": 0.52},
	"hall": {"hemi": ["736b99", 0.55], "sun": ["6b73ff", 1.3, 1.0, [1.0, 0.45, 0.25]], "fill": ["ffa842", 1.2, [-1.0, 0.40, 0.25]], "exposure": 0.80, "grade": [1.0, 1.0], "far": 40.0, "plain": true},
	"cage": {"hemi": ["8d84b4", 0.46], "sun": ["ffcb92", 1.55, 1.0, [-0.85, 0.62, -1.0]], "fill": ["6f7bff", 0.95, [1.0, 0.35, 0.15]], "exposure": 0.80, "grade": [1.0, 1.0], "far": 9.0, "room": [Vector3(0.10, 0.085, 0.10), Vector3(0.30, 0.20, 0.20), Vector3(0.05, 0.04, 0.05), Vector3(-0.75, 0.45, 0.50), Vector3(1.1, 0.72, 0.36)]},
	"past": {"hemi": ["ffdfbc", 0.40], "sun": ["ffdca6", 0.62, 3.0, [-0.55, 0.62, -0.80]], "fill": ["a8b6e8", 0.30, [0.9, 0.5, 0.75]], "exposure": 0.86, "grade": [0.94, 1.04], "far": 130.0, "room": [Vector3(0.40, 0.33, 0.25), Vector3(0.18, 0.14, 0.11), Vector3(0.06, 0.047, 0.036), Vector3(-0.50, 0.62, -0.60), Vector3(1.2, 0.92, 0.6)]},
	"yours": {"hemi": ["a79fc4", 0.62], "sun": ["8c93ff", 1.1, 1.0, [0.35, 0.50, -1.0]], "fill": ["ffe0bd", 1.25, [-1.0, 0.55, 0.40]], "exposure": 0.80, "grade": [1.0, 1.0], "far": 40.0, "plain": true},
	"porch": {"hemi": ["ffe4c4", 0.32], "sun": ["fff0dc", 0.40, 3.0, [-34, 70, 52]], "fill": ["ffdcae", 0.44, [0.65, 0.42, -0.75]], "exposure": 0.95, "grade": [1.06, 1.05], "far": 90.0, "tone": [0.84, 0.94, 0.92], "pale": 0.42, "rim": [0.12, 0.11, 0.10], "lamps": 0.7},
}
static func length() -> float:
	var s := 0.0
	for q: Dictionary in SHOTS: s += float(q.b) - float(q.a)
	return s

# ---------------- the running of it ----------------
var cam: Camera3D; var env: Environment; var sun: DirectionalLight3D; var fill: DirectionalLight3D; var stage := {}   # (what it borrows: begin)
var fx: GiantFx; var vault: GiantVault; var den: GiantDen; var rig: GiantArt.Rig; var moves: GiantMoves; var magic: PotionFx; var again: PotionFx; var hero: Hero; var door: GiantDoor; var mine: Array = []; var flask: Node3D; var bottle: Node3D; var brick: MeshInstance3D
var ready_ := 0; var shot := -1; var ct := 0.0; var t := 0.0; var over := false
var line := ""; var card := false; var tell := false; var black := 1.0; var white := 0.0
var flash_k := 1.0; var shake_k := 1.0; var phone := false
var _saved: Array = []; var _shake := 0.0; var _score: AudioStreamPlayer; var _clock := 0.0; var _steam := 0.0; var _place := ""; var R := RandomNumberGenerator.new()
var cage: GiantCage; var wife: WifeArt.Rig; var hers: GiantMoves; var ruby: Node3D; var man: GiantMan.Rig; var his: GiantMoves   # (his wife, what she is kept in, and the bottle that is empty)
const MADE := 11                                                # (in how many frames it is built, under the black before it)

## st: what of the stage it plays with: cam, env, sun, fill; room: all of the bathroom, and drawn: its meshes by their names (none, for a
## picture of the rest); kind: the 주인공's
func begin(st: Dictionary) -> void:
	stage = st; cam = st.cam; env = st.env; sun = st.sun; fill = st.fill; R.seed = 7321; name = "GiantSecret"
	for q: Array in [[cam, ["fov", "near", "far", "global_transform"]], [env, ["ambient_light_color", "ambient_light_energy", "tonemap_exposure", "tonemap_white", "adjustment_enabled", "adjustment_saturation", "adjustment_contrast", "adjustment_brightness", "fog_enabled", "background_color"]], [sun, ["light_color", "light_energy", "light_specular", "global_transform", "visible", "shadow_enabled", "directional_shadow_max_distance"]], [fill, ["light_color", "light_energy", "light_specular", "global_transform", "visible"]]]:
		for p: String in q[1]: _saved.push_back([q[0], p, (q[0] as Object).get(p)])
	if st.get("room") != null: _saved.push_back([st.room, "visible", (st.room as Node3D).visible])
	env.fog_enabled = false; env.background_color = Color.BLACK; env.adjustment_enabled = true
func end() -> void:
	for s: Array in _saved: if is_instance_valid(s[0]): (s[0] as Object).set(s[1], s[2])
	_saved.clear(); _globals()
	if not over: for f: String in ["vault_", "pot_", "giant_"]: Snd.hush(f)   # (left in the middle: nothing of it rings on)
	if OS.has_feature("web"): var all: Array = []; for nm in heard(): if nm.begins_with("vault_"): all.append_array(Snd.takes(nm)); Snd.music_let_go.call_deferred(all)
	over = true
	if door != null: door.free_()
	if vault != null: vault.free_()
	if den != null: den.free_()
	queue_free()
## what the shaders that draw a colour as it is to be seen ask of the picture (PotionArt.SHOW): they go by the exposure as it is now
func _globals() -> void: RenderingServer.global_shader_parameter_set("yard_exposure", env.tonemap_exposure); RenderingServer.global_shader_parameter_set("yard_tone_k", Gfx.tone_k(env.tonemap_white))

func _prepare() -> void:
	match ready_:
		1: vault = GiantVault.new(); vault.make(self, Vector3(0, 0, ToyBathroom.HALF + 1.4), phone)
		2: den = GiantDen.new(); den.make(self)
		3: fx = GiantFx.new(); add_child(fx); rig = GiantArt.make(self); rig.least = 1 if phone else 0; moves = GiantMoves.new(rig)
		4: magic = PotionFx.make(self); again = PotionFx.make(self); flask = PotionArt.build(true); bottle = PotionArt.build(false); add_child(flask); add_child(bottle); hero = Hero.new(stage.get("kind", "man")); hero.guard = 0.0; hero.floor_at = _floor; hero.on_land = _foot; add_child(hero)
		5: for nm in heard(): Snd.takes(nm)
		6:
			door = GiantDoor.new(); door.make(self, stage.get("drawn", {}), phone)
			for blue: bool in [true, false]: var g := PotionArt.build(blue); add_child(g); PotionArt.fill(g, 0.92, 0.0); mine.push_back(g)
		7: cage = GiantCage.new(); cage.make(vault, phone); ruby = PotionArt.build_ruby(); add_child(ruby); (ruby.get_node("cork") as Node3D).visible = false
		9: man = GiantMan.make(self); man.least = 1 if phone else 0; his = GiantMoves.new(man)
		8: wife = WifeArt.make(self); wife.least = 1 if phone else 0; hers = GiantMoves.new(wife)

func step(dt: float) -> bool:
	if over: return true
	if ready_ < MADE: ready_ += 1; _prepare(); return false
	t += dt; _clock += dt
	var was := ct
	if shot < 0: _cut_to(0, 0.0); was = ct - 0.001
	else:
		ct += dt
		if ct >= float(SHOTS[shot].b):
			_events(SHOTS[shot], was, float(SHOTS[shot].b)); var past := ct - float(SHOTS[shot].b)
			if shot + 1 >= SHOTS.size(): black = 1.0; over = true; return true
			_cut_to(shot + 1, past); was = float(SHOTS[shot].a) - 0.001
	_events(SHOTS[shot], was, ct); _frame(dt); _hums(); return false
func seek(at: float, dt := 1.0 / 30.0) -> void:
	while (t < at or ready_ < MADE) and not over: step(dt)
## (past: how far into it already, the frame being what it is: the score runs on through the cuts)
func _cut_to(i: int, past: float) -> void:
	shot = i; var S: Dictionary = SHOTS[i]; ct = float(S.a) + past
	if S.has("line"): line = S.line
	if S.name == "enter": _light("hall"); _in = _lit(); _light("bath"); _out = _lit(); vault.root.visible = true
	else: _light(S.get("light", S.set))
	if S.has("far"): sun.directional_shadow_max_distance = S.far
	if S.clip != "" and moves.clip != _clip(S.clip): moves.play(_clip(S.clip), ct)
	if S.has("him") and his.clip != GiantTale.HIS[S.him]: his.play(GiantTale.HIS[S.him], ct)
	if S.has("her") and hers.clip != GiantTale.hers(S.her): hers.play(GiantTale.hers(S.her), ct)
static func _clip(c: String) -> Dictionary: return GiantFilm.CLIPS["play"] if c == "bricks" else CLIPS[c]
func _light(where: String) -> void:
	_place = where; var hall := where in ["bath", "hall", "yours", "cage", "past"]; if vault.old != (where == "past"): vault.past(where == "past"); cage.show(where != "past"); vault.root.visible = hall; den.root.visible = not hall; if stage.get("room") != null: (stage.room as Node3D).visible = where == "bath"
	if where == "bath":   # (the room as the fight left it, but dimmer: the day is going, and what light there is comes through the door)
		for s: Array in _saved: if s[0] != cam: (s[0] as Object).set(s[1], s[2])
		env.fog_enabled = false; env.adjustment_enabled = true; env.tonemap_exposure *= 0.50; sun.light_energy *= 0.10; _globals(); return
	var L: Dictionary = LIGHT[where]; env.ambient_light_color = Color(L.hemi[0]); env.ambient_light_energy = L.hemi[1]; env.tonemap_white = 1.0; env.tonemap_exposure = L.exposure; env.adjustment_brightness = 1.0; env.adjustment_saturation = L.grade[0]; env.adjustment_contrast = L.grade[1]; _globals()
	var o: Array = L.sun[3]; sun.visible = true; sun.shadow_enabled = not L.has("plain"); sun.light_color = Color(L.sun[0]); sun.light_energy = float(L.sun[1]) * (float(L.sun[2]) if Gfx.fplus else 1.0); sun.look_at_from_position(Vector3(o[0], o[1], o[2]), Vector3.ZERO); sun.directional_shadow_max_distance = L.far
	var f: Array = L.fill[2]; fill.visible = true; fill.light_specular = 0.0; fill.light_color = Color(L.fill[0]); fill.light_energy = L.fill[1]; fill.look_at_from_position(Vector3(f[0], f[1], f[2]), Vector3.ZERO); fx.sun = Vector3(o[0], o[1], o[2]).normalized(); fx.top = 1000.0
	if L.has("room"): for r: Variant in [wife, man]: r.room(L.room[0], L.room[1], L.room[2], L.room[3], L.room[4])
	if hall: return
	den.mat.set_shader_parameter("lamps", L.lamps)
	for m: ShaderMaterial in rig.mats: m.set_shader_parameter("air", Vector4.ZERO)
	for i in 2: rig.mats[i].set_shader_parameter("tone", Vector3(L.tone[0], L.tone[1], L.tone[2])); rig.mats[i].set_shader_parameter("pale", L.pale); rig.mats[i].set_shader_parameter("rim", Vector3(L.rim[0], L.rim[1], L.rim[2]))

## through the doorway: the light of the one room goes over into the other's as the lens goes by the frame; and the bathroom is there
## until the leaf, which stands open into the storage, is past
const LIT := [["env", "ambient_light_color"], ["env", "ambient_light_energy"], ["env", "tonemap_exposure"], ["env", "adjustment_saturation"], ["env", "adjustment_contrast"], ["sun", "light_color"], ["sun", "light_energy"], ["sun", "transform"], ["fill", "light_color"], ["fill", "light_energy"], ["fill", "transform"]]
var _in: Array = []; var _out: Array = []
func _lit() -> Array: return LIT.map(func(q: Array) -> Variant: return (get(q[0]) as Object).get(q[1]))
func _through(z: float) -> void:
	var k := smoothstep(68.0, 75.0, z); if stage.get("room") != null: (stage.room as Node3D).visible = z < 90.0
	for i in LIT.size(): var a: Variant = _out[i]; var b: Variant = _in[i]; (get(LIT[i][0]) as Object).set(LIT[i][1], (a as Transform3D).interpolate_with(b, k) if a is Transform3D else lerp(a, b, k))
	sun.shadow_enabled = k < 0.05; _globals()

# ---------------- the door, and the 주인공 ----------------
## how far the leaf is open, and how far down its lever, at a moment of the first two shots (it is heavy: slow to start)
static func open_at(at: float) -> float: var u := clampf((at - CREAK) / AJAR, 0.0, 1.0); return WIDE * pow(u * u * (3.0 - 2.0 * u), 1.25)
static func lever_at(at: float) -> float: return 0.62 * smoothstep(LATCH - 0.10, LATCH + 0.06, at) * (1.0 - smoothstep(LATCH + 1.0, LATCH + 1.35, at))
func _floor(x: float, _y: float, z: float) -> float:
	var M := ToyBathroom.MAT; return 0.24 if x > M[0] and x < M[2] and z > M[1] and z < M[3] else (0.1 if z > 69.7 and z < 71.4 else 0.0)
## where they are at a moment of a shot, and the way they face
static func you_at(nm: String, at: float) -> Array:
	var K: Array = YOU[nm]; var i := 0
	while i < K.size() - 2 and at > float(K[i + 1][0]): i += 1
	var u := clampf((at - float(K[i][0])) / (float(K[i + 1][0]) - float(K[i][0])), 0.0, 1.0); return [(K[i][1] as Vector3).lerp(K[i + 1][1], u), lerpf(K[i][2], K[i + 1][2], smoothstep(0.0, 1.0, u))]
func _you(dt: float) -> void:
	var nm: String = SHOTS[shot].name; hero.visible = YOU.has(nm); for g: Node3D in mine: g.visible = nm in ["find", "yours"]
	if not hero.visible: return
	if _whose != nm: _whose = nm; hero.reset(); for i in 24: _walk(nm, ct - 0.4 + i / 60.0, 1.0 / 60.0)   # (cut to: already on their way)
	_walk(nm, ct, dt)
func _walk(nm: String, at: float, dt: float) -> void:
	var a := you_at(nm, at); var b := you_at(nm, at + 0.05); hero.at = a[0]; hero.at.y = _floor(hero.at.x, 0.0, hero.at.z); hero.vel = (b[0] - a[0]) / 0.05 * (1.0 if at < float(YOU[nm][-1][0]) else 0.0); hero.yaw = a[1]; hero.pitch = 0.0; hero.stoop = 0.0; hero.chin = 0.0; hero.grips = [null, null]
	var H := Transform3D(Basis(Vector3.UP, hero.yaw), hero.at); var B := H.basis   # (their own space: -z ahead, +x to their right)
	match nm:
		"door":   # they look up at it; a step back as it moves; a hand up against the light
			hero.pitch = 0.30 * smoothstep(0.9, 1.6, at); hero.chin = 0.16 * smoothstep(1.6, 3.0, at)
			if at > 2.75 and at < 4.7: hero.grips[0] = [H * Vector3(-0.03, 1.70, -0.27), B * Vector3(0.80, 0.52, -0.10), B * Vector3(0.10, -0.12, -1.0), "light", Vector3(-0.8, -0.5, 0.1)]
		"enter": hero.pitch = 0.22; hero.chin = 0.12
		"find": _take(at, H, B)
		"yours": _show(at, H, B)
	hero.step(dt); if nm != "door": vault.stand(hero.at)
var _whose := ""
## the last of the row, and the gold one no bigger than a thumb: taken off the shelf's edge, one in each hand
func _take(at: float, H: Transform3D, B: Basis) -> void:
	var o := vault.root.global_position; var a0 := o + GiantVault.LAST + Vector3(0, PotionArt.FOOT, 0); var b0 := o + GiantVault.THUMB + Vector3(0, PotionArt.G_FOOT * 0.1, 0); var ua := smoothstep(2.30, 3.05, at); var ub := smoothstep(3.25, 3.95, at)
	hero.pitch = -0.10 * smoothstep(1.2, 1.8, at); hero.stoop = 0.36 * smoothstep(1.3, 2.0, at) * (1.0 - 0.45 * ua * (1.0 - smoothstep(2.9, 3.2, at))) * (1.0 - ub)
	var a := a0.lerp(H * Vector3(0.17, 1.33, -0.36), ua) + Vector3(0, 0.05 * sin(PI * ua), 0); var b := b0.lerp(H * Vector3(-0.14, 1.30, -0.36), ub)
	if at > 1.55: var d := B * Vector3(-0.20, 0.15, -0.96); var n := B * Vector3(-0.96, 0.15, -0.18); hero.grips[1] = [PotionArt.round_it(a, d, n) + B * Vector3(0.058, -0.044, 0.20) * (1.0 - smoothstep(1.55, 2.15, at)), d, n, "potion", Vector3(0.75, -0.75, 0.25)]
	if at > 2.75: var n := smoothstep(2.75, 3.20, at); hero.grips[0] = [b + B * Vector3(-0.030, -0.030, 0.030).lerp(Vector3(-0.10, -0.12, 0.22), 1.0 - n), B * Vector3(0.45, 0.30, -0.84), B * Vector3(0.75, 0.55, 0.15), "thumb", Vector3(-0.75, -0.75, 0.25)]
	_hold(a, b)
## and shown: the blue in the right hand, the gold on the palm of the left
func _show(at: float, H: Transform3D, B: Basis) -> void:
	var u := smoothstep(4.6, 5.6, at); var up := smoothstep(7.4, 8.3, at); var sw := sin(_clock * 1.1) * 0.004
	var a := H * Vector3(0.155, 1.24 + 0.10 * u + sw, -0.40); var b := H * Vector3(-0.135, 1.20 + 0.10 * u - sw, -0.42)
	var d := B * Vector3(-0.30, 0.25, -0.92); var n := B * Vector3(-0.94, 0.20, -0.26); hero.grips[1] = [PotionArt.round_it(a, d, n), d, n, "potion", Vector3(0.75, -0.80, 0.15)]
	hero.grips[0] = [b + B * Vector3(0.014, 0.001, 0.0), B * Vector3(0.95, 0.05, -0.25), B * Vector3(0.0, 0.98, -0.15), "thumb", Vector3(-0.75, -0.80, 0.15)]   # (it stands on the open palm, the fingers across them: nothing of the hand before it)
	hero.pitch = lerpf(-0.42, 0.02, up); hero.chin = 0.05 * up; _hold(a, b)
func _hold(a: Vector3, b: Vector3) -> void:
	if mine.size() < 2: return
	(mine[0] as Node3D).global_transform = Transform3D(Basis(Vector3.UP, hero.yaw), a); (mine[1] as Node3D).global_transform = Transform3D(Basis(Vector3.UP, hero.yaw + 0.35) * Basis.from_scale(Vector3.ONE * 0.1), b)
	PotionArt.fill(mine[0], 0.92, _clock); PotionArt.fill(mine[1], 0.92, _clock)
## the door in the first two shots; from the hall on the bathroom is out of sight, and the hall's own light falls on whoever is in it
func _door(S: Dictionary, dt: float) -> void:
	var at := ct if S.name in ["door", "enter"] else 99.0; var e := cam.global_position; door.put(open_at(at), lever_at(at), hero.at if hero.visible and hero.at.z < 71.0 else null, smoothstep(CREAK, CREAK + 1.0, at) * lerpf(1.0, 0.30, smoothstep(0.25, 1.3, open_at(at))) * (1.0 - smoothstep(59.0, 66.0, e.z)) * (1.0 if S.name in ["door", "enter"] else 0.0), dt, e); door.light(smoothstep(CREAK, CREAK + 0.5, at) * lerpf(1.0, 0.55, smoothstep(0.3, 1.4, open_at(at))))

## how big he is at a moment of a clip (1: himself)
static func size_at(clip: String, at: float) -> float:
	match clip:
		"drink": return pow(0.1, smoothstep(0.0, 1.0, clampf((at - T_SHRINK) / D_SHRINK, 0.0, 1.0)))
		"grow": return pow(0.1, 1.0 - smoothstep(0.0, 1.0, clampf((at - T_GROW) / D_GROW, 0.0, 1.0)))
	return 0.1
## where he stands and how he is turned (his own space's place in the world)
func _stands(clip: String) -> Transform3D:
	var k := size_at(clip, ct); var at := AT; var yaw := 0.0
	match clip:
		"walk": at = den.house.global_transform * Vector3(4.9, 0.0, GiantDen.D + 8.6); yaw = GiantDen.TURN + PI
		"sofa": at = den.inside(3, Vector3(GiantDen.SOFA.x, 0.6, GiantDen.SOFA.y - 0.5)); yaw = GiantDen.TURN
		"bath": at = den.inside(1, Vector3(43.0, 0.0, -26.0)); yaw = GiantDen.TURN
		"bricks": at = den.inside(0, Vector3(-14.0, 0.7, -14.0)); yaw = GiantDen.TURN   # (so that the castle, which is where the big one is in the first film, stands on his rug)
	return Transform3D(Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3.ONE * k), at)

func _frame(dt: float) -> void:
	var S: Dictionary = SHOTS[shot]; var c: String = S.clip; rig.root.visible = c != ""
	if c != "": moves.step(ct - moves.t); rig.root.transform = _stands(c); den.frame(dt); _castle(c == "bricks")
	else: vault.frame(dt); cage.frame(dt)
	_two(S, dt); _bottles(c); _you(dt)
	_camera(S, dt)
	if S.name == "enter": _through(cam.global_position.z)
	_door(S, dt); rig.frame(dt, cam.global_position)
	if man.root.visible: man.frame(dt, cam.global_position)
	if wife.root.visible: wife.frame(dt, cam.global_position, cam.fov)
	fx.frame(dt, cam.global_position)
	var dip: Array = S.get("dip", [0.0, 0.0]); black = 0.0
	if float(dip[0]) > 0.0: black = maxf(black, 1.0 - (ct - float(S.a)) / float(dip[0]))
	if float(dip[1]) > 0.0: black = maxf(black, 1.0 - (float(S.b) - ct) / float(dip[1]))
	black = clampf(black, 0.0, 1.0)

## the two of them: his wife in the cage, the empty bottle standing on the one of her hands and held with the other; and in the past, as
## big as he is now (so the storage is the workshop it was), she beside the man he was
func _two(S: Dictionary, dt: float) -> void:
	wife.root.visible = S.has("her"); man.root.visible = S.has("him"); ruby.visible = false; var o := vault.root.global_position; var old: bool = S.set == "past"
	if man.root.visible: his.step(ct - his.t); man.root.transform = Transform3D(Basis(Vector3.UP, GiantTale.HE_YAW), o + GiantTale.HE)
	if not wife.root.visible: return
	hers.step(ct - hers.t); wife.tall = WifeArt.TALL_M * (GiantTale.SIZE if old else 1.0); var k := GiantTale.SIZE / GiantTale.M if old else 1.0 / GiantTale.M
	wife.root.transform = Transform3D(Basis(Vector3.UP, GiantTale.SHE_YAW if old else 0.0) * Basis.from_scale(Vector3.ONE * k), o + (GiantTale.SHE if old else GiantCage.AT + Vector3(0, GiantCage.FLOOR, 0))); ruby.visible = true
	match str(S.name):
		"couple": _give(dt)
		"gulp": _swallow()
		"roll": _roll()
		_: ruby.global_transform = _borne(GiantTale.RUBY_AT); PotionArt.fill(ruby, 0.05, _clock)
	(ruby.get_node("cork") as Node3D).visible = S.name == "couple"
## the ruby bottle as she holds it, its foot at a place from her chest's middle
func _borne(at: Vector3) -> Transform3D:
	var p := wife.pose; var ch := p.G[GiantBones.B_CHEST]; return wife.root.global_transform * Transform3D(ch * Basis.from_scale(Vector3.ONE * GiantTale.M), p.P[GiantBones.B_CHEST] + ch * (Vector3(0, 7.0, 0) + at))
## she holds it out on her left hand; his right one takes it, and up it goes before his eyes
func _give(_dt: float) -> void:
	var u := smoothstep(0.8, 1.8, ct); var at := GiantTale.RUBY_AT.lerp(GiantTale.GIVE_AT, u); var X := _borne(at); var back := man.root.global_transform.affine_inverse(); var H := back * X
	var hl: Dictionary = GiantTale.UNDER.duplicate(); hl.at = (hl.at as Vector3) + at - GiantTale.RUBY_AT; var let_go := smoothstep(2.25, 3.1, ct)
	wife.pose.hands({"hand_l": {"mix": [[1.0 - let_go, hl], [let_go, GiantTale.GOWN]]}, "hand_r": hers.hand("hand_r", ct, 0.0)})
	var up := smoothstep(2.1, 3.3, ct); var eye := Transform3D(Basis(Vector3.UP, 2.55) * Basis(Vector3.RIGHT, -0.10) * Basis.from_scale(Vector3.ONE * GiantTale.SIZE), Vector3(-1.2, 31.6, 14.2)); H = Transform3D(Basis(H.basis.get_rotation_quaternion().slerp(eye.basis.get_rotation_quaternion(), up)) * Basis.from_scale(Vector3.ONE * GiantTale.SIZE), H.origin.lerp(eye.origin, up) + Vector3(0, 0.8 * sin(PI * up), 0))
	var g := GiantTale.grasp(H, 0.62, 1.15, Vector3(-1.0, 0, -0.25)); var on := smoothstep(0.95, 2.0, ct); var far := g.duplicate(); far.w = (g.w as Vector3) + Vector3(-2.2, -3.0, -1.0) * (1.0 - smoothstep(1.4, 2.0, ct)); far.fist = lerpf(0.10, 0.46, smoothstep(1.75, 2.1, ct))
	man.pose.hands({"hand_l": his.hand("hand_l", ct, 0.0), "hand_r": {"mix": [[1.0 - on, {}], [on, far]]}}); ruby.global_transform = man.root.global_transform * H; PotionArt.fill(ruby, 0.92, _clock, up * (1.0 - up) * 2.0)
## to the last drop: at his lips by the same reckoning as the giant's own flask (_bottles)
func _swallow() -> void:
	var X := man.root.global_transform; var p := man.pose; var lip := smoothstep(1.35, 1.95, ct); var full := 1.0 - smoothstep(1.95, 3.1, ct); var hd := p.G[GiantBones.B_HEAD]; var kn := GiantTale.SIZE
	var way := hd * Vector3(-0.30, lerpf(0.02, 0.42, 1.0 - full), 1.0).normalized(); var mouth := X.affine_inverse() * man.at(GiantBones.B_HEAD, (GiantBones.REST[GiantBones.B_HEAD] as Vector3) + Vector3(0.0, -1.18, 2.42)); var ax := Vector3.UP.slerp(-way, lip) if lip > 0.001 else Vector3.UP
	var m := GiantTale.palm(p, 1, 0.75); var o := (m - Vector3(0, 1.9, 0)).lerp(mouth + way * 0.1475 * kn, lip); var z := (Vector3.BACK - ax * ax.z).normalized() if absf(ax.z) < 0.9 else (Vector3.UP - ax * ax.y).normalized() * -signf(ax.z)
	var H := Transform3D(Basis(ax.cross(z), ax, z) * Basis.from_scale(Vector3.ONE * kn), o); var g := GiantTale.grasp(H, 0.60, 1.05, hd * Vector3(-1.0, -0.15, -0.10)); g.pole = Vector3(0.62, -0.95, 0.10); g.up = 0.10
	var hr := his.hand("hand_r", ct, 0.0); var M: Array = []; for q: Array in hr.mix: M.push_back([float(q[0]) * (1.0 - lip), q[1]])
	M.push_back([lip, g]); p.hands({"hand_l": his.hand("hand_l", ct, 0.0), "hand_r": {"mix": M}}); ruby.global_transform = X * H; PotionArt.fill(ruby, maxf(full * 0.92, 0.03), _clock, lip)
## it falls out of his hand, and rolls to the hem of her dress
func _roll() -> void:
	var u := clampf((ct - 0.18) / 1.35, 0.0, 1.0); var s := 1.0 - pow(1.0 - u, 2.2); var a := vault.root.global_position + Vector3(3.6, 0.0, 77.5); var b := vault.root.global_position + Vector3(-7.0, 0.0, 78.6); var at := a.lerp(b, s); var way := (b - a).normalized(); var r := 0.0345 * GiantTale.SIZE; var ang := (at - a).length() / r + 0.10 * sin(maxf(ct - 1.5, 0.0) * 9.0) * exp(-maxf(ct - 1.5, 0.0) * 4.0)
	var hop := absf(sin(clampf(ct / 0.30, 0.0, 1.0) * PI)) * 0.9 * (1.0 - clampf(ct / 0.30, 0.0, 1.0)) if ct < 0.30 else 0.0; var ax := Vector3.UP.cross(way); ruby.global_transform = Transform3D(Basis(way.cross(Vector3.UP).normalized(), -ang) * Basis(way, ax, way.cross(ax)) * Basis.from_scale(Vector3.ONE * GiantTale.SIZE), at + Vector3(0, r + hop, 0) - ax * 0.075 * GiantTale.SIZE)
	PotionArt.fill(ruby, 0.03, _clock, 1.0 - u)

## his castle; its last block goes with his hand until he has set it down (GiantFilm._hold_block)
func _castle(his: bool) -> void:
	den.pile.transform = _stands("bricks"); var home := GiantDen.block_at(GiantRoom.CASTLE.size() - 1); var k := 1.0; var at := home
	if his: var p := rig.pose; k = smoothstep(1.9, 2.4, ct); at = p.P[GiantBones.B_HANDR] + p.G[GiantBones.B_HANDR] * (GiantBones.HAND_R[0] * 3.7 + GiantBones.HAND_R[1] * 2.0)
	den.last.transform = Transform3D(Basis(Vector3.UP, 0.5 * (1.0 - k)) * Basis(Vector3.RIGHT, 0.25 * (1.0 - k)), at.lerp(home, k))

## his lips, in his own space; the way he faces
func lips() -> Vector3: var p := rig.pose; return p.P[GiantBones.B_HEAD] + p.G[GiantBones.B_HEAD] * Vector3(0.0, -1.18, 2.42)
## the middle of what a hand holds, r thick
func _palm(s: int, r: float) -> Vector3: var p := rig.pose; var b := GiantBones.B_HANDL if s == 0 else GiantBones.B_HANDR; var H: Array = GiantBones.HAND_L if s == 0 else GiantBones.HAND_R; return p.P[b] + p.G[b] * ((H[0] as Vector3) * 3.3 + (H[1] as Vector3) * (r + 0.75))
## a hand held as the clip has it, but d further along (his own space)
func _moved(s: int, d: Vector3) -> Dictionary:
	var out := []; var l := rig.pose.G[GiantBones.B_CHEST].transposed() * d
	for m: Array in moves.hand("hand_" + "lr"[s], ct, 0.0).mix:
		var h: Dictionary = (m[1] as Dictionary).duplicate()
		if h.has("w"): h.w = (h.w as Vector3) + d
		elif h.has("at"): h.at = (h.at as Vector3) + Vector3(l.x if s == 0 else -l.x, l.y, l.z)
		out.push_back([m[0], h])
	return {"mix": out}

## the flask in his hand (the small bottle in both), at his lips, on the floor; and what it does to him. Where it is goes by his hand,
## then by his lips, then by the floor; and the hand is brought to it again, so that it never slips in it
func _bottles(c: String) -> void:
	magic.visible = false; again.visible = false; flask.visible = false; bottle.visible = false
	if c != "drink" and c != "grow": return
	var X := rig.root.transform; var blue := c == "drink"; var s := size_at(c, ct); var g := flask if blue else bottle; var kn := BLUE_K if blue else GOLD_K * 10.0   # (in his own space: the little bottle is as big to him)
	var top := PotionArt.TOP if blue else PotionArt.G_TOP; var foot := PotionArt.FOOT if blue else PotionArt.G_FOOT; var down := 4.25 if blue else 2.52; var gulp := 1.95 if blue else 0.95; var dry := 3.0 if blue else 1.62
	var lip := smoothstep(gulp - 0.60, gulp, ct) * (1.0 - smoothstep(dry + 0.02, dry + 0.40, ct)); var full := 1.0 - smoothstep(gulp, dry, ct); var hw := PotionArt.W * 0.5 * kn; g.visible = true
	if ct < down:
		var m := _palm(1, PotionArt.R * kn) if blue else (_palm(0, 0.0) + _palm(1, 0.0)) * 0.5; var way := rig.pose.G[GiantBones.B_HEAD] * (Vector3(-0.42, lerpf(0.02, 0.30, 1.0 - full), 1.0) if blue else Vector3(0.0, lerpf(0.10, 0.62, 1.0 - full), 1.0)).normalized(); var up := Vector3.UP
		var ax := up.slerp(-way, lip) if lip > 0.001 else up; var o := m.lerp(lips() + way * (top - 0.004) * kn, lip); var near := smoothstep(down - 0.45, down - 0.12, ct); o = o.lerp(FLOOR_R + Vector3(0, foot * kn, 0) if blue else Vector3(0, foot * kn, 11.5), near)
		if blue: rig.pose.hands({"hand_l": _moved(0, Vector3.ZERO), "hand_r": _moved(1, o - m)})
		else: rig.pose.hands({"hand_l": _moved(0, o + Vector3(hw, 0, 0) - _palm(0, 0.0)), "hand_r": _moved(1, o - Vector3(hw, 0, 0) - _palm(1, 0.0))})
		var z := (Vector3.BACK - ax * ax.dot(Vector3.BACK)).normalized() if absf(ax.z) < 0.9 else (Vector3.UP - ax * ax.y).normalized() * -signf(ax.z); g.global_transform = X * Transform3D(Basis(ax.cross(z), ax, z) * Basis.from_scale(Vector3.ONE * kn), o)
	else: var k := kn * (1.0 if blue else 0.1); g.global_transform = Transform3D(Basis.from_scale(Vector3.ONE * k), AT + (FLOOR_R if blue else Vector3(0, 0, 1.15)) + Vector3(0, foot * k, 0))
	(g.get_node("cork") as Node3D).visible = false; PotionArt.fill(g, maxf(full * 0.92, 0.04), _clock, lip)
	if not blue: flask.visible = true; flask.global_transform = Transform3D(Basis.from_scale(Vector3.ONE * BLUE_K), AT + FLOOR_R + Vector3(0, PotionArt.FOOT * BLUE_K, 0)); (flask.get_node("cork") as Node3D).visible = false; PotionArt.fill(flask, 0.04, _clock)
	# the light going down his throat, the smoke and the ribbons (twice over: he is a big man)
	var age := ct - (T_SHRINK if blue else T_GROW); var k := 25.5 * 1.10 * pow(s, 0.74 if blue else 0.80); var lag := 0.55 if blue else 0.22
	for q: PotionFx in [magic, again]:
		if q.blue != blue or q.age > 90.0: q.start(blue)
	magic.put(AT, k, age, 0.05); again.put(AT, k * 1.06, age - lag if age - lag > -0.69 else -0.69, 0.05, 0.9); again.global_transform = again.global_transform * Transform3D(Basis(Vector3.UP, 2.2), Vector3.ZERO); again.parts.shaft.visible = false; magic.parts.glow.visible = false
	var u := clampf((ct - gulp - 0.1) / 1.7, 0.0, 1.0); var p := rig.pose; var ch := p.P[GiantBones.B_CHEST] + p.G[GiantBones.B_CHEST] * Vector3(0, 3.0, 2.0); var w := lips().lerp(p.P[GiantBones.B_NECK], smoothstep(0.0, 0.35, u)).lerp(ch, smoothstep(0.35, 1.0, u))
	if again.visible or ct > gulp: again.visible = true; var ak := again.scale.x if again.scale.x > 0.01 else k; again.glow(again.global_transform.affine_inverse() * (X * w), lerpf(0.09, 0.26, u) * 25.5 * s / ak, smoothstep(gulp + 0.1, gulp + 0.6, ct) * (1.0 - smoothstep(0.6, 1.8, age)) * ((0.34 + 0.18 * smoothstep(-0.5, 0.2, age)) if blue else 0.62))

func _along(K: Array) -> Vector3:
	var s := Vector3.ZERO
	for w: Array in GiantMoves.weigh(K, ct): s += (w[1] as Vector3) * float(w[0])
	return s
func _camera(S: Dictionary, dt: float) -> void:
	var eye := Vector3(0, 10, 40); var to := Vector3.ZERO; var fov := 40.0
	if S.has("eye"):
		var o := {"": Vector3.ZERO, "vault": vault.root.global_position, "cage": vault.root.global_position + GiantCage.AT}[S.get("of", "")] as Vector3; eye = o + _along(S.eye); to = o + _along(S.to); fov = 0.0
		for w: Array in GiantMoves.weigh(S.fov, ct): fov += float(w[1]) * float(w[0])
	elif S.has("near"):   # (in the house: from him for a room, from the house itself for its porch)
		var H := den.house.global_transform; var o := H.origin if S.name == "walk" else rig.root.global_position; eye = o + H.basis * _along(S.near); to = o + H.basis * _along(S.at); fov = 0.0
		for w: Array in GiantMoves.weigh(S.fov, ct): fov += float(w[1]) * float(w[0])
	_shake = maxf(_shake * exp(-dt * 4.2) - dt * 0.03, 0.0); var c := _clock; var hh := 0.0016 if shake_k > 0.0 else 0.0
	cam.fov = fov; cam.near = 0.1; cam.far = 900.0; cam.look_at_from_position(eye, to); var a := Vector3(sin(c * 1.3) + sin(c * 2.9) * 0.5, sin(c * 1.1 + 2.0) + sin(c * 2.3) * 0.5, sin(c * 0.9) * 0.5) * hh + Vector3(sin(c * 47.0) + sin(c * 71.0) * 0.6, sin(c * 53.0 + 1.0) + sin(c * 67.0) * 0.6, sin(c * 41.0 + 2.0)) * 0.011 * _shake
	cam.global_transform = cam.global_transform * Transform3D(Basis.from_euler(a), Vector3(sin(c * 43.0), sin(c * 59.0), 0.0) * 0.02 * _shake)

# ---------------- what is heard ----------------
func _events(S: Dictionary, a: float, b: float) -> void:
	for e: Array in EVENTS.get(S.name, []): if float(e[0]) > a and float(e[0]) <= b: _do(e)
func _do(e: Array) -> void:
	match str(e[1]):
		"score": _play(e[2])
		"hear": _hear(e[2], e[3], _whence(e[4]), float(e[5]) if e.size() > 5 else 1.0)
		"shake": _shake = maxf(_shake, float(e[2]) * shake_k)
		"tell": tell = true
		"line": line = e[2]
		"her": hers.play(GiantTale.hers(e[2]), ct, float(e[3]))
func _whence(from: String) -> Vector3:
	match from:
		"door": return Vector3(4.0, 12.0, 71.0)
		"mine": return hero.at + Vector3(0, 1.4, 0)
		"floor": return AT + FLOOR_R
		"feet": return rig.root.global_position
	return rig.root.global_transform * rig.pose.P[GiantBones.B_HEAD]
## from its side of the picture; how loud is the film's own to say (as GiantFilm's)
func _hear(nm: String, gain: float, at: Vector3, pitch := 1.0) -> void:
	var e := cam.global_position; Snd.listener = e; Snd.listener_yaw = cam.global_rotation.y; var from := e + (at - e).normalized() * 5.0
	if pitch == 1.0: Snd.play(nm, gain, from, true)
	else: Snd.toy(nm, gain, from, pitch)
func _play(nm: String) -> void:
	if _score == null: _score = AudioStreamPlayer.new(); _score.bus = "Music"; add_child(_score)
	var w := Snd.takes(nm); var k := SCORE * Music.volume * Snd.volume
	if Snd.keep_log: Snd.played.push_back(nm)
	if w.is_empty() or k <= 0.0: _score.stop(); return
	_score.stream = w[0]; _score.volume_db = linear_to_db(k); _score.play()
## the storage all but hums: past the leaf as it opens, and about you once you are in it
func _hums() -> void:
	var S: Dictionary = SHOTS[shot]
	if S.clip != "": return
	Snd.listener = cam.global_position; Snd.listener_yaw = cam.global_rotation.y; var k := smoothstep(66.0, 76.0, cam.global_position.z)
	Snd.hum(0, "vault_air", (1.0 - black) * lerpf(0.35 * smoothstep(CREAK, CREAK + AJAR, ct) if S.name in ["door", "enter"] else 1.0, 1.0, k), Vector3(0, 14, 90) if k < 0.5 else Snd.listener - cam.global_basis.z * 5.0)
## the 주인공's own feet
func _foot(_side: int, at: Vector3, _yaw: float) -> void:
	if hero.visible and shot >= 0: _hear("step", 0.55 * (1.0 - black) * clampf(3.0 / maxf(cam.global_position.distance_to(at), 3.0), 0.12, 1.0), at)
## all it plays (the tests'; and read in before it begins)
static func heard() -> PackedStringArray:
	var o := PackedStringArray(["vault_air", "step"])
	for k: String in EVENTS: for e: Array in EVENTS[k]: if e[1] in ["hear", "score"] and not o.has(e[2]): o.push_back(e[2])
	return o
