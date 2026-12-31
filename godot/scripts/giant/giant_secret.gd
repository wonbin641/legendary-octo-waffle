class_name GiantSecret
extends Node3D
## The film after the giant of lightning has fallen (5-2's clear; (다음 버전), the owner's C-ㄹ-11: "5-2를 클리어한후 욕실 벽면의 거대한 문이
## 열리면서 거인의 약 보관소가 드러나는데 …", and C-ㄹ-16: "거인의 부인은 굉장히 지혜로워서 커지고 작아지는 약을 만들었음. 그런데 거인이 된 남편이 그 힘에 취해서
## 타락했고 그래서 부인을 약 보관소에 가두어논 것이었음 …"): the huge door in the bathroom's south wall swings open on his storage (GiantVault), and in a
## cage on its floor (GiantCage) sits his wife (WifeArt), whose medicines they all are. She tells it: he was a man as others are (GiantMan); she
## showed him 커지는 약, and he drank all there was of it; he rose out of their cottage a giant (GiantHill), broke the cities (GiantCity), and shut her up in
## here; 작아지는 약 took him into his 장난감 집 and 돌아오는 약 out of it again (GiantDen, after the owner's film of him). The 주인공 takes the two that
## are of the size for a man (from here on Potion is theirs) and hands her hers, which she has boiled down stronger: a hundredth of herself she
## walks out between the bars, on to their glove, and sits down in their ear (GiantTiny). From there she shows the way, to whoever wants it (Guide).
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
const FURL := {"at": Vector3(1.6, -4.4, 8.6), "pole": Vector3(0.95, -0.35, -0.2), "f": Vector3(-0.72, 0.55, 0.30), "p": Vector3(-0.35, -0.2, -0.9), "fist": 1.0}
const HIGH_ := {"at": Vector3(15.2, 10.6, 3.6), "pole": Vector3(0.75, -0.62, -0.30), "f": Vector3(0.18, 0.96, 0.16), "p": Vector3(-0.86, 0.06, 0.40), "fist": 1.0, "up": 0.30}
const SEEN_ := {"at": Vector3(7.8, 3.6, 13.6), "pole": Vector3(0.85, -0.55, -0.10), "f": Vector3(-0.20, 0.94, 0.20), "p": Vector3(-0.40, 0.02, -0.90), "fist": 1.0, "up": 0.10}
const OPEN_ := {"at": Vector3(16.4, -3.6, 3.4), "pole": Vector3(0.2, -1.0, -0.4), "f": Vector3(0.92, 0.10, 0.36), "p": Vector3(0.05, 0.86, 0.50), "fist": -0.10, "spread": 0.55, "up": 0.14}
const SHUT_ := {"at": Vector3(11.4, -11.2, 2.6), "pole": Vector3(0.85, 0.0, -0.6), "f": Vector3(0.0, -0.92, 0.38), "p": Vector3(-0.85, 0.0, -0.45), "fist": 1.0, "up": 0.10}

## out of the cottage as 커지는 약 has its way with him: bowed over it, then up, his fists to the storm; and he looks at what he has become
const T_RISE := 0.55; const D_RISE := 2.35
const T_SIP := 2.62; const D_SIP := 1.35     # (his wife, of what she has boiled down stronger for herself: to a hundredth)
const RISE := {
	"stand": [[Vector3(6.6, 0, 1.2), 0.26], [Vector3(-6.6, 0, -1.6), -0.24]],
	"hips": [[0.0, Vector3(0, -11.0, -3.0)], [0.9, Vector3(0, -11.5, -3.0)], [2.1, Vector3(0, -3.0, -0.6)], [2.75, Vector3(0, -0.6, 0.6)], [4.6, Vector3(0.6, -0.8, 0.4)]],
	"lean": [[0.0, Vector3(0.52, 0, 0)], [0.9, Vector3(0.56, 0, 0)], [2.1, Vector3(0.14, 0, 0)], [2.75, Vector3(-0.10, 0, 0)], [3.5, Vector3(-0.08, 0, 0)], [4.2, Vector3(0.02, 0, 0)]],
	"back": [[0.0, Vector3(0.70, 0, 0)], [0.9, Vector3(0.74, 0, 0)], [2.1, Vector3(0.18, 0, 0)], [2.75, Vector3(-0.30, 0, 0)], [3.45, Vector3(-0.26, 0, 0)], [4.2, Vector3(0.06, -0.14, 0)]],
	"hand_l": [[0.0, FURL], [1.1, FURL], [2.55, HIGH_, 3], [4.6, HIGH_]], "hand_r": [[0.0, FURL], [1.1, FURL], [2.55, HIGH_, 3], [3.45, HIGH_], [4.15, SEEN_], [4.6, SEEN_]],
	"look": [[0.0, Vector3(0, 6.0, 20.0)], [1.0, Vector3(0, 8.0, 22.0)], [2.3, Vector3(0, 40.0, 40.0)], [2.8, Vector3(0, 60.0, 30.0)], [3.45, Vector3(0, 58.0, 32.0)], [4.1, Vector3(-9.0, 36.0, 20.0)]],
	"open": [[2.2, 0.0], [2.65, 0.95], [3.4, 0.80], [3.9, 0.35], [4.6, 0.30]], "rage": [[0, 0.5], [2.6, 1.0], [3.5, 0.6], [4.2, 0.15]], "smile": [[3.5, 0.0], [4.2, 0.9]], "wide": [[2.2, 0.2], [3.9, 0.6]], "trem": [[0.0, 0.8], [1.9, 0.8], [2.6, 0.3], [3.5, 0.0]], "glow": [[1.6, 0.0], [2.7, 0.9], [4.6, 0.7]], "breath": [[0, 1.8]]}

## and he shuts her in: on his knees over the cage, his one hand about it, the key in the other
const SHUTS := {
	"sit": {"at": Vector3(1.2, 0, 7.0), "yaw": -0.05, "foot_l": {"at": Vector3(4.6, 1.6, -7.0), "yaw": 0.35, "pitch": 1.35, "knee": Vector3(0.55, -0.10, 1.0)}, "foot_r": {"at": Vector3(-4.6, 1.6, -7.0), "yaw": -0.35, "pitch": 1.35, "knee": Vector3(-0.55, -0.10, 1.0)}},
	"hips": [[0, Vector3(2.6, -18.4, -7.4)], [4.2, Vector3(2.6, -18.6, -7.0)]], "lean": [[0, Vector3(0.86, 0, 0)], [2.4, Vector3(0.86, 0, 0)], [4.2, Vector3(0.90, 0.03, 0)]], "back": [[0, Vector3(0.62, -0.35, 0.15)], [2.2, Vector3(0.62, -0.36, 0.15)], [3.4, Vector3(0.64, -0.27, 0.15)]], "head": [[0, Vector3(-0.55, 0, 0)], [2.4, Vector3(-0.60, 0, 0.0)], [3.4, Vector3(-0.66, 0, 0.12)]],
	"hand_l": [[0, {"w": Vector3(6.2, 6.4, 20.6), "room": true, "pole": Vector3(1.0, 0.35, -0.3), "f": Vector3(-0.35, 0.42, 0.84), "p": Vector3(-0.85, 0.10, -0.42), "fist": 0.22, "spread": 0.45}]],
	"hand_r": [[0, {}]],
	"look": [[0, Vector3(-1.4, 3.0, 19.0)], [1.9, Vector3(-1.4, 3.0, 19.0)], [2.5, Vector3(0.6, 1.6, 20.6)], [4.2, Vector3(0.6, 1.6, 20.8)]], "eyes": [[0, 0.35]], "smile": [[0, 0.20], [2.3, 0.30], [3.1, 0.95]], "wide": [[2.2, 0.0], [3.0, 0.45]], "rage": [[0, 0.55], [2.4, 0.35], [3.2, 0.30]], "open": [[2.6, 0.0], [3.3, 0.16]], "glow": [[0, 0.15], [3.2, 0.45]], "breath": [[0, 1.4]]}

# ---------------- the shots ----------------
const UNDER_ := Vector3(0, -1500, 0)   # (where what is seen a hundred times as big is set up: out of sight of all the rest)
const LATCH := 0.95; const CREAK := 1.25; const AJAR := 4.6; const WIDE := 1.74   # the door: when its lever goes down and its leaf moves, how long that takes, how far it goes (radians)
## as GiantFilm's: a stretch of a clip (its own seconds a to b) seen by a camera (eye, to, fov in the clip's seconds as well); set: where;
## line: what is said under it, kept until the next that says something; dip: black at its two ends
const SHOTS := [
	{"name": "door", "clip": "", "a": 0.0, "b": 5.4, "set": "bath", "dip": [0.7, 0.0], "line": "거인이 쓰러지자, 욕실 벽의 거대한 문이 열렸습니다",
		"eye": [[0, Vector3(3.0, 1.25, 50.6)], [5.4, Vector3(2.1, 1.55, 53.0)]], "to": [[0, Vector3(-0.6, 6.6, 70)], [2.4, Vector3(-0.2, 8.6, 70)], [5.4, Vector3(0.4, 11.0, 74)]], "fov": [[0, 62.0], [5.4, 58.0]]},
	{"name": "enter", "clip": "", "a": 5.4, "b": 12.6, "set": "hall", "line": "문 너머는 거인의 약 보관소였습니다",
		"eye": [[5.4, Vector3(1.5, 2.3, 55.0)], [7.0, Vector3(1.0, 3.4, 64.5)], [9.2, Vector3(0.5, 3.9, 73.0)], [12.6, Vector3(0.1, 2.9, 78.6), 1]], "to": [[5.4, Vector3(0.2, 8.4, 84)], [7.2, Vector3(0.3, 13.0, 104)], [8.9, Vector3(0.2, 12.4, 104)], [12.6, Vector3(0.0, 6.0, 95.4), 1]], "fov": [[5.4, 62.0], [8.4, 64.0], [12.6, 60.0]]},
	{"name": "cage", "clip": "", "a": 0.0, "b": 4.5, "set": "hall", "light": "cage", "of": "cage", "her": "desk", "line": "그 안에, 한 사람이 갇혀 있었습니다", "eye": [[0, Vector3(1.55, 1.82, -8.6)], [4.5, Vector3(1.40, 1.80, -7.9)]], "to": [[0, Vector3(-1.45, 1.35, 0)], [4.5, Vector3(-0.95, 1.55, 0)]], "fov": [[0, 35.0], [4.5, 36.0]]},
	{"name": "her", "clip": "", "a": 4.5, "b": 9.2, "set": "hall", "light": "cage", "of": "cage", "lit": NEAR, "her": "bars", "line": "저는 거인의 아내예요. 이 약들은 모두 제가 만들었어요", "eye": [[4.5, Vector3(0.98, 1.80, -5.50)], [9.2, Vector3(0.93, 1.79, -5.42)]], "to": [[4.5, Vector3(0.52, 1.725, -3.8)]], "fov": [[4.5, 18.5], [9.2, 16.5]]},
	{"name": "bottle", "clip": "", "a": 9.2, "b": 12.8, "set": "hall", "light": "cage", "of": "cage", "lit": NEAR, "her": "bars", "line": "남편도 본래는 보통 사람이었어요", "eye": [[9.2, Vector3(0.88, 1.52, -5.28)], [12.8, Vector3(0.82, 1.55, -5.16)]], "to": [[9.2, Vector3(0.545, 1.560, -4.0)], [12.8, Vector3(0.540, 1.560, -4.0)]], "fov": [[9.2, 25.0], [12.8, 22.5]]},
	{"name": "couple", "clip": "", "a": 0.0, "b": 4.6, "set": "past", "him": "take", "her": "give", "dip": [0.0, 0.0], "line": "제가 만든 커지는 약을, 남편에게 가장 먼저 보여 주었어요", "of": "vault", "eye": [[0, Vector3(-2.2, 34.6, 39.5)], [4.6, Vector3(-0.8, 35.4, 45.5)]], "to": [[0, Vector3(0.4, 32.0, 84)], [4.6, Vector3(0.4, 33.4, 84)]], "fov": [[0, 30.0], [4.6, 28.5]]},
	{"name": "gulp", "clip": "", "a": 0.75, "b": 3.35, "set": "past", "him": "drain", "her": "wait", "line": "그런데 남편이 마지막 한 방울까지 마셔 버렸어요", "of": "vault", "eye": [[0.7, Vector3(-3.6, 36.6, 47.0)], [3.4, Vector3(-2.4, 37.6, 51.5)]], "to": [[0.7, Vector3(1.4, 35.2, 84)], [3.4, Vector3(1.5, 37.0, 84)]], "fov": [[0.7, 29.0], [3.4, 28.0]]},
	{"name": "roll", "clip": "", "a": 0.0, "b": 1.8, "set": "past", "her": "wait", "of": "vault", "eye": [[0, Vector3(1.0, 3.4, 63.0)], [1.8, Vector3(-0.6, 2.9, 65.0)]], "to": [[0, Vector3(-3.4, 1.9, 80)], [1.8, Vector3(-5.4, 1.9, 80)]], "fov": [[0, 27.0], [1.8, 24.0]]},
	{"name": "rise", "clip": "rise", "a": 0.0, "b": 4.6, "set": "hill", "her": "storm", "line": "거인이 된 남편은 그 힘에 취했어요", "eye": [[0, Vector3(0.95, 0.98, 0.0)], [4.6, Vector3(0.72, 0.90, -0.55)]], "to": [[0, Vector3(-0.8, 10.0, -60)], [0.6, Vector3(-0.8, 11.0, -60)], [2.5, Vector3(-1.4, 25.0, -60)], [4.6, Vector3(-1.6, 27.0, -60)]], "fov": [[0, 40.0], [0.6, 42.0], [2.6, 52.0], [4.6, 50.0]]},
	{"name": "city", "clip": "wall", "a": 2.35, "b": 5.55, "set": "city", "line": "곳곳의 도시들을 부수고, 집도 크게 지었어요", "eye": [[2.35, Vector3(11.5, 12.0, 4.0)], [5.55, Vector3(10.0, 10.8, 9.0)]], "to": [[2.35, Vector3(1.6, 21.0, -58)], [2.9, Vector3(1.6, 21.0, -58)], [5.55, Vector3(-1.0, 23.0, -48)]], "fov": [[2.35, 38.0], [2.9, 40.0], [5.55, 47.0]]},
	{"name": "locked", "clip": "shuts", "a": 0.0, "b": 4.2, "set": "hall", "light": "locked", "of": "cage", "her": "shut", "line": "말리던 저는 이 보관소에 가두어 놓았지요", "eye": [[0, Vector3(1.05, 1.20, 1.5)], [4.2, Vector3(0.85, 1.12, 0.7)]], "to": [[0, Vector3(-0.15, 3.2, -5.0)], [4.2, Vector3(0.0, 3.4, -5.0)]], "fov": [[0, 62.0], [4.2, 60.0]]},
	{"name": "drink", "clip": "drink", "a": 1.35, "b": 3.35, "set": "den", "far": 110.0, "line": "그러고는 제가 만든 작아지는 약을 마시고", "eye": [[1.3, Vector3(-3.6, 33.0, 52.5)], [3.4, Vector3(-5.0, 34.5, 49.0)]], "to": [[1.3, Vector3(-14.0, 33.4, 2)], [3.4, Vector3(-14.0, 35.0, 2)]], "fov": [[1.3, 31.0], [3.4, 29.0]]},
	{"name": "shrink", "clip": "drink", "a": 5.1, "b": 8.6, "set": "den", "eye": [[5.1, Vector3(7.4, 17.4, 94.0)], [5.7, Vector3(6.6, 16.6, 90.0)], [7.5, Vector3(-4.0, 8.0, 48.0)], [8.6, Vector3(-9.2, 4.0, 24.0), 1]], "to": [[5.1, Vector3(0.4, 19.2, 0)], [5.7, Vector3(0.0, 19.0, 0)], [7.5, Vector3(-10.0, 7.0, 0)], [8.6, Vector3(-11.6, 3.2, 0), 1]], "fov": [[5.1, 34.0]]},
	{"name": "sofa", "clip": "sofa", "a": 0.0, "b": 1.6, "set": "den", "light": "home", "line": "장난감 집에서 지내며 놀았어요", "near": [[0, Vector3(4.4, 3.4, 6.6)], [1.8, Vector3(4.0, 3.2, 6.0)]], "at": [[0, Vector3(0.1, 2.0, 0.5)]], "fov": [[0, 34.0]]},
	{"name": "bath", "clip": "bath", "a": 0.0, "b": 1.5, "set": "den", "light": "home", "near": [[0, Vector3(-3.4, 3.3, 7.4)], [1.8, Vector3(-3.0, 3.1, 6.9)]], "at": [[0, Vector3(0.0, 1.75, 0.6)]], "fov": [[0, 29.0]]},
	{"name": "bricks", "clip": "bricks", "a": 2.0, "b": 3.6, "set": "den", "light": "home", "near": [[1.9, Vector3(-4.3, 1.55, 9.7)], [3.7, Vector3(-4.0, 1.5, 9.2)]], "at": [[1.9, Vector3(-0.85, 1.32, 4.6)]], "fov": [[1.9, 30.0]]},
	{"name": "grow", "clip": "grow", "a": 2.62, "b": 6.6, "set": "den", "dip": [0.0, 0.5], "line": "돌아오는 약으로 다시 거인이 되곤 했지요", "eye": [[2.6, Vector3(-5.0, 3.2, 14.0)], [3.1, Vector3(-5.4, 3.2, 14.6)], [4.0, Vector3(-9.0, 7.0, 38.0)], [5.3, Vector3(-4.0, 17.0, 88.0)], [6.6, Vector3(-4.8, 22.5, 80.0), 1]], "to": [[2.6, Vector3(-13.8, 2.7, 2)], [3.1, Vector3(-13.8, 2.9, 2)], [4.0, Vector3(-13.0, 8.0, 2)], [5.3, Vector3(-9.0, 21.0, 2)], [6.6, Vector3(-11.6, 27.0, 2), 1]], "fov": [[2.6, 26.0], [3.1, 27.0], [4.2, 34.0]]},
	{"name": "find", "clip": "", "a": 1.2, "b": 4.2, "set": "hall", "dip": [0.4, 0.0], "line": "사람 크기의 두 약은 이제 당신의 것이에요", "eye": [[1.2, Vector3(11.2, 2.15, 82.2)], [1.9, Vector3(11.55, 2.05, 81.4)], [4.2, Vector3(12.1, 1.95, 80.9)]], "to": [[1.2, Vector3(13.75, 1.58, 79.2)], [1.9, Vector3(13.9, 1.62, 79.6)], [4.2, Vector3(13.75, 1.55, 79.8)]], "fov": [[1.2, 42.0], [4.2, 34.0]]},
	{"name": "yours", "clip": "", "a": 4.2, "b": 8.7, "set": "hall", "light": "yours", "eye": [[4.2, Vector3(12.02, 1.44, 79.76)], [5.2, Vector3(12.00, 1.46, 79.78)], [6.4, Vector3(11.52, 1.52, 79.80)], [8.6, Vector3(11.42, 1.52, 79.80), 1]], "to": [[4.2, Vector3(12.66, 1.27, 79.82)], [5.2, Vector3(12.66, 1.35, 79.82)], [6.4, Vector3(13.05, 1.37, 79.82)], [8.6, Vector3(13.05, 1.37, 79.82), 1]], "fov": [[4.2, 34.0]]},
	{"name": "sip", "clip": "", "a": 0.0, "b": 5.0, "set": "hall", "light": "cage", "of": "cage", "her": "sip", "line": "제 것은 더 진해서, 귓속에 들어갈 만큼 작아져요", "eye": [[0, Vector3(2.02, 1.64, -6.72)], [2.45, Vector3(1.16, 1.62, -6.60), 1], [3.10, Vector3(0.74, 0.46, -6.05)], [4.1, Vector3(0.36, 0.42, -5.10)], [5.0, Vector3(0.27, 0.355, -4.76), 1]], "to": [[0, Vector3(-0.20, 1.44, -4.60)], [2.45, Vector3(-0.05, 1.50, -4.40), 1], [3.10, Vector3(0.02, 0.60, -4.30)], [4.1, Vector3(0.04, 0.33, -4.28)], [5.0, Vector3(0.04, 0.303, -4.28), 1]], "fov": [[0, 29.0], [2.45, 26.0], [3.1, 30.0], [4.1, 26.0], [5.0, 21.0]]},
	{"name": "out", "clip": "", "a": 0.0, "b": 2.6, "set": "tiny", "light": "out", "her": "out", "focus": 0.10, "eye": [[0, Vector3(-6.6, 1.5, 16.0)], [2.6, Vector3(-5.6, 1.8, 18.6)]], "to": [[0, Vector3(0.5, 1.0, 9.4)], [2.6, Vector3(0.7, 1.0, 13.0)]], "fov": [[0, 34.0], [2.6, 32.0]]},
	{"name": "face", "clip": "", "a": 0.0, "b": 1.7, "set": "tiny", "light": "face", "her": "face", "focus": 0.15, "eye": [[0, Vector3(8.6, 4.4, 3.4)], [1.7, Vector3(8.0, 4.3, 3.1)]], "to": [[0, Vector3(-6.0, 5.2, 0.4)]], "fov": [[0, 34.0]]},
	{"name": "free", "clip": "", "a": 0.0, "b": 5.2, "set": "tiny", "light": "palm", "her": "free", "focus": 0.10, "eye": [[0, Vector3(-9.2, 4.6, 1.0)], [5.2, Vector3(-8.4, 4.3, 0.4)]], "to": [[0, Vector3(-0.35, 2.52, 0.75)], [5.2, Vector3(-0.35, 2.52, 0.74)]], "fov": [[0, 22.0], [5.2, 20.0]]},
	{"name": "palm", "clip": "", "a": 0.0, "b": 3.9, "set": "tiny", "light": "palm", "her": "palm", "focus": 0.10, "line": "앞으로는 제가 귓속에서 길을 알려 드릴게요", "eye": [[0, Vector3(-8.0, 5.0, 0.2)], [3.9, Vector3(-7.2, 4.7, 0.3)]], "to": [[0, Vector3(-0.35, 3.00, 0.75)], [1.3, Vector3(-0.35, 3.12, 0.74)], [3.9, Vector3(-0.35, 3.34, 0.72)]], "fov": [[0, 21.0], [1.3, 17.5], [3.9, 12.5]]},
	{"name": "ear", "clip": "", "a": 0.0, "b": 5.6, "set": "tiny", "light": "ear", "her": "ear", "focus": 0.10, "dip": [0.0, 0.6], "line": "듣고 안 듣고는, 당신이 고르세요", "eye": [[0, Vector3(14.5, 1.8, -7.2)], [2.2, Vector3(8.0, 0.6, -3.9)], [5.6, Vector3(6.5, 0.2, -2.9), 1]], "to": [[0, Vector3(0.2, 0.15, 0.55)], [2.2, Vector3(0.6, -0.25, 0.62)], [5.6, Vector3(0.7, -0.30, 0.68), 1]], "fov": [[0, 27.0], [2.2, 22.5], [5.6, 16.5]]},
]
## and where you have still to say whether she may guide you (asks: Main.ask_guide), it does not end there: she sits in your ear and
## waits (the question stands under her: Choice), for as long as you take; and then what she says to it. None of the three is in
## length(). from: so long from where the camera was before; blend: and she from how she sat
const ASKED := [
	{"name": "ask", "clip": "", "a": 0.0, "b": INF, "set": "tiny", "light": "ear", "her": "asks", "focus": 0.10, "line": "", "from": 2.2, "blend": 0.8, "eye": [[0, Vector3(6.6, 0.25, -2.9)], [30, Vector3(6.3, 0.35, -3.3)]], "to": [[0, Vector3(0.70, -0.70, 0.68)]], "fov": [[0, 16.8]]},
	{"name": "yes", "clip": "", "a": 0.0, "b": 4.0, "set": "tiny", "light": "ear", "her": "yes", "focus": 0.10, "dip": [0.0, 0.6], "line": GiantTale.YES, "from": 1.5, "blend": 0.35, "eye": [[0, Vector3(6.2, 0.20, -2.8)], [4.0, Vector3(5.9, 0.15, -2.7)]], "to": [[0, Vector3(0.70, -0.30, 0.68)]], "fov": [[0, 15.5], [4.0, 14.5]]},
	{"name": "no", "clip": "", "a": 0.0, "b": 4.9, "set": "tiny", "light": "ear", "her": "no", "focus": 0.10, "dip": [0.0, 0.6], "line": GiantTale.NO, "from": 1.7, "blend": 0.35, "eye": [[0, Vector3(6.5, 0.20, -2.9)], [4.9, Vector3(6.9, 0.30, -3.1)]], "to": [[0, Vector3(0.70, -0.32, 0.68)]], "fov": [[0, 17.0], [4.9, 18.0]]},
]
static func shot_of(i: int) -> Dictionary: return SHOTS[i] if i < SHOTS.size() else ASKED[i - SHOTS.size()]
## what is heard, and shaken, in each: at the clip's second. The score (tools/make_secret_sounds.py) is in five pieces, each begun with
## the shot it was written to; the bottles are Potion's own sounds, deeper for so big a man
const EVENTS := {
	"door": [[0.01, "score", "vault_score1"], [LATCH - 0.115, "hear", "vault_latch", 0.52, "door"], [CREAK, "hear", "vault_creak", 0.48, "door"], [LATCH, "shake", 0.5], [CREAK + 0.9, "shake", 0.35], [CREAK + 1.9, "shake", 0.35], [CREAK + 2.9, "shake", 0.3]],
	"enter": [[CREAK + AJAR, "shake", 0.8]],
	"cage": [[1.42, "her", "rise", 0.85], [2.70, "score", "vault_score2"]],
	"gulp": [[2.05, "hear", "pot_gulp", 0.46, "his", 0.80], [2.45, "hear", "pot_gulp", 0.46, "his", 0.77], [2.85, "hear", "pot_gulp", 0.43, "his", 0.82]],
	"roll": [[0.01, "hear", "vault_roll", 0.60, "ruby"]],
	"rise": [[0.55, "burst"], [0.95, "bolt", 0.5], [1.75, "bolt", 0.7], [1.95, "hear", "giant_thunder", 0.44, "sky"], [2.45, "bolt", 1.0], [2.62, "hear", "giant_roar", 0.62, "head"], [2.95, "zap"], [3.35, "zap"], [3.70, "bolt", 0.8], [3.85, "hear", "giant_thunder", 0.46, "sky"], [3.95, "zap"]],
	"city": [[2.42, "bolt", 0.5], [2.52, "hear", "giant_thunder", 0.36, "sky"], [2.90, "breach"], [3.55, "zap"], [4.3, "bolt", 0.7], [4.45, "hear", "giant_thunder", 0.44, "sky"]],
	"locked": [[0.95, "hear", "vault_lock", 0.66, "lock"], [1.46, "shake", 0.5], [3.0, "hear", "giant_hm", 0.50, "head"]],
	"drink": [[1.36, "score", "vault_score3"], [2.00, "hear", "pot_gulp", 0.50, "head", 0.70], [2.38, "hear", "pot_gulp", 0.50, "head", 0.66], [2.76, "hear", "pot_gulp", 0.47, "head", 0.72]],
	"shrink": [[T_SHRINK, "hear", "pot_shrink", 0.82, "head", 1.0]],
	"sofa": [[0.55, "hear", "giant_hm", 0.42, "head", 1.0]],
	"bath": [[0.18, "hear", "toy_bub_pop", 0.40, "head", 1.0], [0.62, "hear", "toy_bub_pop", 0.32, "head", 1.18], [1.04, "hear", "toy_bub_pop", 0.40, "head", 0.90], [1.40, "hear", "toy_bub_pop", 0.30, "head", 1.3]],
	"bricks": [[2.72, "hear", "giant_set", 0.55, "head", 1.0]],
	"grow": [[T_GROW, "hear", "pot_grow", 0.70, "head", 0.891], [T_GROW + D_GROW, "hear", "giant_step", 0.42, "feet", 1.0], [T_GROW + D_GROW, "shake", 1.4]],
	"find": [[1.21, "score", "vault_score4"], [2.32, "hear", "pot_set", 0.42, "mine", 1.22], [3.27, "hear", "pot_set", 0.26, "mine", 1.9]],
	"yours": [[5.3, "tell"]],
	"sip": [[0.01, "told"], [0.01, "score", "vault_score5"], [0.80, "hear", "pot_set", 0.34, "her", 1.5], [1.74, "hear", "pot_gulp", 0.42, "her", 1.25], [2.02, "hear", "pot_gulp", 0.40, "her", 1.32], [T_SIP, "hear", "pot_shrink", 0.60, "her", 1.335]],
	"face": [[0.10, "hear", "vault_breath", 0.90, "face"]],
	"free": [[1.45, "her", "spin", 0.45]],
	"yes": [[0.10, "score", "guide_yes"]],
	"no": [[0.10, "score", "guide_no"]],
}
const SCORE := 1.2    # (over GiantFilm's: nothing is broken in this one, and what is heard in it stands under the score)
## where the 주인공 is in them: [second, place, the way they face], walking from one to the next
const YOU := {
	"door": [[0.0, Vector3(0.5, 0, 58.6), PI], [1.55, Vector3(0.5, 0, 58.6), PI], [2.15, Vector3(0.45, 0, 57.9), PI], [4.75, Vector3(0.45, 0, 57.9), PI], [5.4, Vector3(0.40, 0, 59.0), PI]],
	"enter": [[5.4, Vector3(0.2, 0, 59.2), PI], [12.0, Vector3(0.0, 0, 73.4), PI]],
	"cage": [[0.0, Vector3(0.95, 0, 86.9), PI], [1.7, Vector3(0.95, 0, 89.3), PI], [4.5, Vector3(0.95, 0, 89.3), PI]],
	"find": [[0.0, Vector3(12.3, 0, 76.6), 3.45], [1.35, Vector3(13.1, 0, 79.5), 3.6], [1.75, Vector3(13.26, 0, 79.82), 4.55], [4.2, Vector3(13.26, 0, 79.82), 4.55]],
	"yours": [[4.2, Vector3(13.05, 0, 79.82), 1.62], [11.1, Vector3(13.05, 0, 79.82), 1.62]],
	"sip": [[0.0, Vector3(-0.50, 0, 90.22), PI + 0.42], [0.9, Vector3(-0.50, 0, 90.22), PI + 0.42], [1.9, Vector3(-0.62, 0, 90.06), PI + 0.55], [5.0, Vector3(-0.62, 0, 90.06), PI + 0.55]],
}
## the light of each place, as GiantFilm's: around, the sun (its colour, how strong it is on the light renderer, how many times that on Forward+: a
## light with shadows is added to the finished picture there), the light from the other side, the exposure, the grade, how he takes it
const NEAR := {"sun": ["ffcf9c", 0.72, 2.82, [-0.70, 0.78, -1.0]], "fill": ["7d86f0", 0.46, [1.0, 0.30, -0.15]], "hemi": ["94889e", 0.50]}   # (the cage's, near her: the lamps on her face from before her, and what is cool of the hall only fills it)
const LIGHT := {
	"den": {"hemi": ["b9bfce", 0.30], "sun": ["fff0dc", 0.44, 3.0, [-34, 70, 52]], "fill": ["9fb6e8", 0.10, [1.0, 0.42, -0.5]], "exposure": 0.95, "grade": [1.06, 1.05], "far": 240.0, "tone": [0.70, 0.80, 0.77], "pale": 0.42, "rim": [0.10, 0.12, 0.17], "lamps": 1.0},
	"home": {"hemi": ["ffe4c4", 0.36], "sun": ["fff0dc", 0.26, 3.0, [-34, 70, 52]], "fill": ["ffe2bc", 0.36, [0.35, 0.62, 1.0]], "exposure": 0.95, "grade": [1.06, 1.05], "far": 90.0, "tone": [0.92, 1.02, 1.00], "pale": 0.42, "rim": [0.12, 0.09, 0.05], "lamps": 0.52},
	"hall": {"hemi": ["736b99", 0.55], "sun": ["6b73ff", 1.3, 1.0, [1.0, 0.45, 0.25]], "fill": ["ffa842", 1.2, [-1.0, 0.40, 0.25]], "exposure": 0.80, "grade": [1.0, 1.0], "far": 40.0, "plain": true},
	"cage": {"hemi": ["8d84b4", 0.46], "sun": ["ffcb92", 0.55, 2.82, [-0.85, 0.62, -1.0]], "fill": ["6f7bff", 0.95, [1.0, 0.35, 0.15]], "exposure": 0.80, "grade": [1.0, 1.0], "far": 9.0, "room": [Vector3(0.10, 0.085, 0.10), Vector3(0.30, 0.20, 0.20), Vector3(0.05, 0.04, 0.05), Vector3(-0.75, 0.45, 0.50), Vector3(1.1, 0.72, 0.36)]},
	"locked": {"hemi": ["8d84b4", 0.30], "sun": ["ffcb92", 0.52, 2.4, [-0.62, 0.85, 1.0]], "fill": ["6f7bff", 0.55, [1.0, 0.55, -0.55]], "exposure": 0.80, "grade": [1.0, 1.04], "far": 60.0, "lumps": 0.25, "tone": [0.70, 0.76, 0.80], "pale": 0.36, "rim": [0.10, 0.10, 0.20], "room": [Vector3(0.10, 0.085, 0.10), Vector3(0.24, 0.17, 0.17), Vector3(0.05, 0.04, 0.05), Vector3(-0.45, 0.62, -0.62), Vector3(0.9, 0.62, 0.34)]},
	"past": {"hemi": ["ffdfbc", 0.40], "sun": ["ffdca6", 0.50, 3.72, [-0.55, 0.62, -0.80]], "fill": ["a8b6e8", 0.30, [0.9, 0.5, 0.75]], "exposure": 0.86, "grade": [0.94, 1.04], "far": 130.0, "room": [Vector3(0.40, 0.33, 0.25), Vector3(0.18, 0.14, 0.11), Vector3(0.06, 0.047, 0.036), Vector3(-0.50, 0.62, -0.60), Vector3(1.2, 0.92, 0.6)]},
	"hill": {"hemi": ["a3a0b4", 0.30], "sun": ["ffd0a4", 0.26, 2.6, [-55, 40, 34]], "fill": ["ff5a48", 0.05, [0.10, 0.42, -1.0]], "exposure": 0.72, "grade": [0.96, 1.06], "far": 130.0, "tone": [0.46, 0.50, 0.55], "pale": 0.36, "rim": [0.44, 0.17, 0.12], "room": [Vector3(0.13, 0.115, 0.12), Vector3(0.16, 0.10, 0.09), Vector3(0.03, 0.025, 0.025), Vector3(0.10, 0.35, 0.95), Vector3(0.8, 0.20, 0.14)]},
	"city": {"hemi": ["b0a6a8", 0.36], "sun": ["ffdcb4", 0.30, 2.6, [-55, 62, 46]], "fill": ["ffa055", 0.16, [-0.35, 0.45, -1.0]], "exposure": 0.66, "grade": [0.92, 1.06], "far": 260.0, "tone": [0.46, 0.50, 0.55], "pale": 0.36, "rim": [0.42, 0.26, 0.12]},
	"out": {"hemi": ["9a8cb0", 0.44], "sun": ["ffd09a", 0.85, 2.6, [-0.78, 0.72, 0.26]], "fill": ["7f8aff", 0.60, [0.50, 0.55, -0.70]], "exposure": 0.86, "grade": [1.02, 1.03], "far": 34.0, "turn": 0.0, "room": [Vector3(0.12, 0.10, 0.11), Vector3(0.28, 0.20, 0.18), Vector3(0.06, 0.045, 0.045), Vector3(-0.75, 0.50, -0.42), Vector3(1.2, 0.80, 0.42)]},
	"face": {"hemi": ["a89aae", 0.46], "sun": ["ffd6a4", 0.80, 2.6, [0.30, 0.85, -0.75]], "fill": ["7f8aff", 0.50, [0.75, 0.35, 0.60]], "exposure": 0.86, "grade": [1.02, 1.03], "far": 60.0, "turn": 1.2, "about": 0.55, "room": [Vector3(0.12, 0.10, 0.11), Vector3(0.24, 0.18, 0.17), Vector3(0.06, 0.045, 0.045), Vector3(0.30, 0.60, -0.70), Vector3(1.1, 0.76, 0.42)]},
	"palm": {"hemi": ["a89aae", 0.44], "sun": ["ffd6a4", 0.88, 2.6, [-0.55, 0.80, -0.55]], "fill": ["8a93ff", 0.42, [-0.35, 0.35, 0.90]], "exposure": 0.86, "grade": [1.02, 1.03], "far": 30.0, "turn": -1.5, "room": [Vector3(0.12, 0.10, 0.11), Vector3(0.24, 0.18, 0.17), Vector3(0.06, 0.045, 0.045), Vector3(-0.60, 0.60, -0.50), Vector3(1.1, 0.76, 0.42)]},
	"ear": {"hemi": ["a99cb4", 0.38], "sun": ["ffd6aa", 0.70, 2.6, [0.60, 0.68, -0.16]], "fill": ["8a93ff", 0.50, [0.45, 0.20, 0.85]], "exposure": 0.86, "grade": [1.02, 1.03], "far": 34.0, "turn": 0.9, "room": [Vector3(0.12, 0.09, 0.09), Vector3(0.26, 0.17, 0.14), Vector3(0.10, 0.055, 0.04), Vector3(0.50, 0.60, 0.40), Vector3(1.1, 0.76, 0.42)]},
	"yours": {"hemi": ["a79fc4", 0.62], "sun": ["8c93ff", 1.1, 1.0, [0.35, 0.50, -1.0]], "fill": ["ffe0bd", 1.25, [-1.0, 0.55, 0.40]], "exposure": 0.80, "grade": [1.0, 1.0], "far": 40.0, "plain": true},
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
var asks := false; var asking := false; var _is: Array = []; var _was: Array = []; var _up := 0.0   # (is there a question at its end; is it being asked; the camera now, and as the shot began; up from black, once skipped to it)
var _saved: Array = []; var _shake := 0.0; var _score: AudioStreamPlayer; var _scores: Array[AudioStreamPlayer] = []; var _clock := 0.0; var _steam := 0.0; var _place := ""; var R := RandomNumberGenerator.new()
var city: GiantCity; var hill: GiantHill; var tiny: GiantTiny; var _lens: CameraAttributesPractical; var _flash := 0.0; var cage: GiantCage; var wife: WifeArt.Rig; var hers: WifeMoves; var ruby: Node3D; var man: GiantMan.Rig; var his: GiantMoves   # (his wife, what she is kept in, and the bottle that is empty)
const MADE := 14                                                # (in how many frames it is built, under the black before it)

## what it reads from the disk: read by the engine's own threads while the giant still fights (GiantBoss, once he is far gone), so that the
## black before the film is the shorter: a quarter of it went on these. Not on the web, which has no threads to spare
static var _asked := PackedStringArray(); static var _kept: Array = []
static func files() -> PackedStringArray:
	var f := GiantArt.fine(); var o := PackedStringArray(["art/potion/vault.webp", "art/potion/past.webp", "art/potion/potion_smoke.webp", "art/giant/man_1.res", "art/giant/man_hair.res"])
	for nm: String in (["0", "1", "2"] if f else ["s"]): o.push_back("art/wife/wife_%s.res" % nm)
	o.append_array(["art/wife/wife_locks%s.res" % ("" if f else "_s"), "art/wife/wife_takes.res"])
	o.append_array(["art/giant/man_0.res", "art/wife/wife_shifts.res", "art/wife/near_hand.res", "art/wife/near_ear.res"] if f else ["art/wife/wife_shifts_s.res", "art/wife/near_hand_low.res", "art/wife/near_ear_low.res"])
	for nm: String in ["wife/wife_face", "wife/wife_face_aux", "wife/wife_body", "wife/wife_body_aux", "wife/wife_body_bump", "wife/wife_eye", "wife/wife_shoe", "wife/wife_wool", "wife/wife_linen", "wife/wife_knit", "wife/near_grain", "giant/man_hair", "giant/giant_sky"]: o.push_back("art/%s%s.webp" % [nm, "_s" if Gfx.light_pics or not ResourceLoader.exists("res://art/%s.webp" % nm) else ""])
	var once := {}; for q in o: once["res://" + q] = true
	return PackedStringArray(once.keys())
static func fetch() -> void:
	if not _asked.is_empty() or OS.has_feature("web"): return
	_asked = files(); for p in _asked: ResourceLoader.load_threaded_request(p)
static func _fetched() -> void:
	for p in _asked: _kept.push_back(ResourceLoader.load_threaded_get(p))
	_asked.clear()

## st: what of the stage it plays with: cam, env, sun, fill; room: all of the bathroom, and drawn: its meshes by their names (none, for a
## picture of the rest); kind: the 주인공's
func begin(st: Dictionary) -> void:
	stage = st; cam = st.cam; env = st.env; sun = st.sun; fill = st.fill; R.seed = 7321; name = "GiantSecret"; _fetched()
	for q: Array in [[cam, ["fov", "near", "far", "global_transform", "attributes"]], [env, ["ambient_light_color", "ambient_light_energy", "tonemap_exposure", "tonemap_white", "adjustment_enabled", "adjustment_saturation", "adjustment_contrast", "adjustment_brightness", "fog_enabled", "background_color"]], [sun, ["light_color", "light_energy", "light_specular", "global_transform", "visible", "shadow_enabled", "directional_shadow_max_distance"]], [fill, ["light_color", "light_energy", "light_specular", "global_transform", "visible"]]]:
		for p: String in q[1]: _saved.push_back([q[0], p, (q[0] as Object).get(p)])
	if st.get("room") != null: _saved.push_back([st.room, "visible", (st.room as Node3D).visible])
	env.fog_enabled = false; env.background_color = Color.BLACK; env.adjustment_enabled = true
func end() -> void:
	for s: Array in _saved: if is_instance_valid(s[0]): (s[0] as Object).set(s[1], s[2])
	_saved.clear(); _globals()
	if not over: for f: String in ["vault_", "pot_", "giant_"]: Snd.hush(f)   # (left in the middle: nothing of it rings on)
	if OS.has_feature("web"): var all: Array = []; for nm in heard(): if nm.begins_with("vault_"): all.append_array(Snd.takes(nm)); Snd.music_let_go.call_deferred(all)
	over = true; _kept.clear()
	if door != null: door.free_()
	if vault != null: vault.free_()
	if den != null: den.free_()
	if city != null: city.free_()
	if hill != null: hill.free_()
	if tiny != null: tiny.free_()
	queue_free()
## what the shaders that draw a colour as it is to be seen ask of the picture (PotionArt.SHOW): they go by the exposure as it is now
func _globals() -> void: RenderingServer.global_shader_parameter_set("yard_exposure", env.tonemap_exposure); RenderingServer.global_shader_parameter_set("yard_tone_k", Gfx.tone_k(env.tonemap_white))

func _prepare() -> void:
	match ready_:
		1: vault = GiantVault.new(); vault.make(self, Vector3(0, 0, ToyBathroom.HALF + 1.4), phone)
		2: den = GiantDen.new(); den.make(self)
		3: fx = GiantFx.new(); add_child(fx); rig = GiantArt.make(self); rig.least = GiantArt.least(phone); moves = GiantMoves.new(rig)
		4: magic = PotionFx.make(self); again = PotionFx.make(self); flask = PotionArt.build(true); bottle = PotionArt.build(false); add_child(flask); add_child(bottle); hero = Hero.new(stage.get("kind", "man")); hero.guard = 0.0; hero.floor_at = _floor; hero.on_land = _foot; add_child(hero)
		5: for nm in heard(): Snd.takes(nm)
		6:
			door = GiantDoor.new(); door.make(self, stage.get("drawn", {}), phone)
			for blue: bool in [true, false]: var g := PotionArt.build(blue); add_child(g); PotionArt.fill(g, 0.92, 0.0); mine.push_back(g)
		7: cage = GiantCage.new(); cage.make(vault, phone); ruby = PotionArt.build_ruby(); add_child(ruby); (ruby.get_node("cork") as Node3D).visible = false
		10: city = GiantCity.new(); city.make(self, fx)
		11: hill = GiantHill.new(); hill.make(self, fx, city, phone)
		12: tiny = GiantTiny.new(); tiny.make(self, stage.get("kind", "man"), phone); tiny.root.position = UNDER_
		9: man = GiantMan.make(self); man.least = GiantArt.least(phone); his = GiantMoves.new(man); WifeMoves.first()
		8: wife = WifeArt.make(self); wife.least = 1 if phone else 0; hers = WifeMoves.new(wife)

func step(dt: float) -> bool:
	if over: return true
	if ready_ < MADE: ready_ += 1; _prepare(); return false
	t += dt; _clock += dt
	var was := ct
	if shot < 0: _cut_to(0, 0.0); was = ct - 0.001
	else:
		ct += dt; var S := shot_of(shot)
		if ct >= float(S.b):
			_events(S, was, float(S.b)); var past := ct - float(S.b)
			if shot + 1 > SHOTS.size() or (shot + 1 == SHOTS.size() and not asks): black = 1.0; over = true; return true
			_cut_to(shot + 1, past); was = float(shot_of(shot).a) - 0.001
	_events(shot_of(shot), was, ct); _frame(dt); _hums(); return false
## straight to the question, the rest of it skipped: false while it is not built yet, or with nothing to ask
func to_ask() -> bool:
	if not asks or asking or ready_ < MADE or shot < 0 or shot >= SHOTS.size(): return false
	for f: String in ["vault_", "pot_", "giant_"]: Snd.hush(f)
	for q in _scores: q.stop()
	tell = false; white = 0.0; _shake = 0.0; _is = []; _up = 1.0; black = 1.0; _cut_to(SHOTS.size(), 0.0); return true
## you have said it
func answer(yes: bool) -> void: if asking: _cut_to(SHOTS.size() + (1 if yes else 2), 0.0)
func seek(at: float, dt := 1.0 / 30.0) -> void:
	while (t < at or ready_ < MADE) and not over: step(dt)
## (past: how far into it already, the frame being what it is: the score runs on through the cuts)
func _cut_to(i: int, past: float) -> void:
	shot = i; var S := shot_of(i); ct = float(S.a) + past; asking = S.name == "ask"; _was = _is if S.has("from") else []
	if S.has("line"): line = S.line
	if S.name == "enter": _light("hall"); _in = _lit(); _light("bath"); _out = _lit(); vault.root.visible = true
	else: _light(S.get("light", S.set), S.get("lit", {}))
	if S.has("far"): sun.directional_shadow_max_distance = S.far
	if S.clip != "" and moves.clip != _clip(S.clip): moves.play(_clip(S.clip), ct)
	if S.has("him") and his.clip != GiantTale.HIS[S.him]: his.play(GiantTale.HIS[S.him], ct)
	if S.has("her") and hers.clip != GiantTale.hers(S.her): hers.play(GiantTale.hers(S.her), ct, float(S.get("blend", 0.0)) if _up <= 0.0 else 0.0)
static func _clip(c: String) -> Dictionary: return GiantFilm.CLIPS["play"] if c == "bricks" else GiantFilm.CLIPS["wall"] if c == "wall" else RISE if c == "rise" else SHUTS if c == "shuts" else CLIPS[c]
func _light(where: String, lit := {}) -> void:   # (lit: what of that light is another in this shot)
	_place = where; var hall := where in ["bath", "hall", "yours", "cage", "past", "locked"]; var out_ := where in ["hill", "city"]; var near_ := where in ["out", "face", "palm", "ear"]
	if vault.old != (where == "past"): vault.past(where == "past"); cage.show(where != "past")
	if where != "past": cage.show(true)
	vault.root.visible = hall; den.root.visible = where in ["den", "home"]; tiny.show(where if near_ else "", LIGHT.get(where, {})); city.root.visible = where == "city"; hill.root.visible = where == "hill"
	if stage.get("room") != null: (stage.room as Node3D).visible = where == "bath"
	if where == "bath":   # (the room as the fight left it, but dimmer: the day is going, and what light there is comes through the door)
		for s: Array in _saved: if s[0] != cam: (s[0] as Object).set(s[1], s[2])
		env.fog_enabled = false; env.adjustment_enabled = true; env.tonemap_exposure *= 0.50; sun.light_energy *= 0.10; _globals(); return
	(vault.parts.Leaf as Node3D).visible = where == "locked"; env.background_color = Color.BLACK   # (the bathroom's own sky was seen through the doorway behind him)
	var L: Dictionary = (LIGHT[where] as Dictionary).merged(lit, true); env.ambient_light_color = Color(L.hemi[0]); env.ambient_light_energy = L.hemi[1]; env.tonemap_white = 1.0; env.tonemap_exposure = L.exposure; env.adjustment_brightness = 1.0; env.adjustment_saturation = L.grade[0]; env.adjustment_contrast = L.grade[1]; _globals()
	var o: Array = L.sun[3]; sun.visible = true; sun.shadow_enabled = not L.has("plain"); sun.light_color = Color(L.sun[0]); sun.light_energy = float(L.sun[1]) * (float(L.sun[2]) if Gfx.fplus else 1.0); sun.look_at_from_position(Vector3(o[0], o[1], o[2]), Vector3.ZERO); sun.directional_shadow_max_distance = L.far
	var f: Array = L.fill[2]; fill.visible = true; fill.light_specular = 0.0; fill.light_color = Color(L.fill[0]); fill.light_energy = L.fill[1]; fill.look_at_from_position(Vector3(f[0], f[1], f[2]), Vector3.ZERO); fx.sun = Vector3(o[0], o[1], o[2]).normalized(); fx.top = 1000.0
	if L.has("room"): for r: Variant in [wife, man]: r.room(L.room[0], L.room[1], L.room[2], L.room[3], L.room[4])
	fx.clear(); for k: String in fx.bits: (fx.bits[k] as GiantFx.Bits).clear()
	if not L.has("tone"): return
	if out_: _storm(where)
	elif not hall: den.mat.set_shader_parameter("lamps", L.lamps); fx.lit = Vector3(1.02, 0.97, 0.90); fx.dim = Vector3(0.40, 0.37, 0.36)
	var air := GiantHill.AIR if where == "hill" else GiantCity.AIR
	for m: ShaderMaterial in rig.mats: m.set_shader_parameter("air", Vector4(air.x, air.y, air.z, 0.0030) if out_ else Vector4.ZERO)
	for k: String in fx.bits: (fx.bits[k] as GiantFx.Bits).mat.set_shader_parameter("air", Vector4(air.x, air.y, air.z, 0.0044))
	for i in 2: rig.mats[i].set_shader_parameter("lumps", L.get("lumps", 1.0)); rig.mats[i].set_shader_parameter("tone", Vector3(L.tone[0], L.tone[1], L.tone[2])); rig.mats[i].set_shader_parameter("pale", L.pale); rig.mats[i].set_shader_parameter("rim", Vector3(L.rim[0], L.rim[1], L.rim[2]))

## out in the storm, where he became what he is and what he did then: the house whole again, the wall, and nothing flying yet
func _storm(where: String) -> void:
	_flash = 0.0; hill.whole(); hill.glow(0.0); city.whole_wall.visible = true; city.broken_wall.visible = false; fx.lit = Vector3(0.80, 0.67, 0.54); fx.dim = Vector3(0.22, 0.18, 0.17)
	if where == "hill": fx.lit = Vector3(0.74, 0.58, 0.54); fx.dim = Vector3(0.20, 0.13, 0.14)
## its lights up for a flash and down again (as GiantFilm._shine)
func _shine(dt: float) -> void:
	if not _place in ["hill", "city"]: return
	var L: Dictionary = LIGHT[_place]; _flash = maxf(_flash * exp(-dt * 7.0) - dt * 0.15, 0.0); white = maxf(white - dt * 3.2, 0.0); var ruby_ := (0.35 * smoothstep(0.0, 0.5, ct) + 1.5 * smoothstep(0.50, 0.62, ct) * (1.0 - 0.75 * smoothstep(1.2, 3.4, ct))) if _place == "hill" else 0.0
	env.ambient_light_energy = float(L.hemi[1]) * (1.0 + 1.9 * _flash); sun.light_energy = float(L.sun[1]) * (float(L.sun[2]) if Gfx.fplus else 1.0) * (1.0 + 0.55 * _flash); fill.light_energy = float(L.fill[1]) * (1.0 + 2.6 * _flash) + ruby_
	if _place == "hill": hill.flash(_flash * 0.8, Vector3(-0.15, 0.45, -0.88)); hill.glow(smoothstep(0.0, 0.45, ct))
	else: city.flash(_flash * 0.8, Vector3(0.25, 0.45, -0.85))
	rig.flash = maxf(rig.flash, _flash * 0.5)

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
	if hero != null and hero.size > 2.0: return hero.at.y
	var M := ToyBathroom.MAT; return 0.24 if x > M[0] and x < M[2] and z > M[1] and z < M[3] else (0.1 if z > 69.7 and z < 71.4 else 0.0)
## where they are at a moment of a shot, and the way they face
static func you_at(nm: String, at: float) -> Array:
	var K: Array = YOU[nm]; var i := 0
	while i < K.size() - 2 and at > float(K[i + 1][0]): i += 1
	var u := clampf((at - float(K[i][0])) / (float(K[i + 1][0]) - float(K[i][0])), 0.0, 1.0); return [(K[i][1] as Vector3).lerp(K[i + 1][1], u), lerpf(K[i][2], K[i + 1][2], smoothstep(0.0, 1.0, u))]
func _you(dt: float) -> void:
	var nm: String = shot_of(shot).name; hero.visible = YOU.has(nm) or nm == "face"; for g: Node3D in mine: g.visible = nm in ["find", "yours"]
	if not hero.visible: return
	hero.stand.visible = nm != "face"   # (what casts their shadow is a plainer body than the one that is seen: from as near as that its edges lay across their own face like cuts)
	if nm == "face": _over_her(dt); return
	hero.size = 1.0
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
		"sip":
			var u := smoothstep(0.86, 1.5, at); var held := _handed(at).lerp(H * Vector3(0.20, 1.02, -0.16), u); var d := B * Vector3(-0.10, 0.10, -0.99); var n := B * Vector3(-0.97, 0.10, -0.12); hero.pitch = 0.02 - 0.42 * smoothstep(T_SIP + 0.2, T_SIP + D_SIP, at); hero.stoop = 0.30 * smoothstep(T_SIP + 0.4, T_SIP + D_SIP + 0.4, at)
			hero.grips[1] = [PotionArt.round_it(held, d, n), d, n, "potion" if at < 0.9 else "light", Vector3(0.75, -0.80, 0.15)] if u < 1.0 else null
	hero.step(dt); if nm != "door": vault.stand(hero.at)
var _whose := ""
## your own face over her, a hundred times as big as she
func _over_her(dt: float) -> void:
	var new := _whose != "face"; _whose = "face"; hero.size = GiantTiny.K; hero.at = UNDER_ + Vector3(-42.0, -149.0 + (1.0 - float(hero.L.k)) * 200.0, 3.0); hero.vel = Vector3.ZERO; hero.yaw = -PI * 0.5; hero.pitch = -0.34; hero.chin = -0.06; hero.stoop = 0.0; hero.grips = [null, null]
	if new: hero.reset(); for i in 24: hero.step(1.0 / 60.0)
	hero.step(dt)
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
	var at := ct if S.name in ["door", "enter"] else 0.0 if S.name == "locked" else 99.0; var e := cam.global_position; door.put(open_at(at), lever_at(at), hero.at if hero.visible and hero.at.z < 71.0 else null, smoothstep(CREAK, CREAK + 1.0, at) * lerpf(1.0, 0.30, smoothstep(0.25, 1.3, open_at(at))) * (1.0 - smoothstep(59.0, 66.0, e.z)) * (1.0 if S.name in ["door", "enter"] else 0.0), dt, e); door.light(smoothstep(CREAK, CREAK + 0.5, at) * lerpf(1.0, 0.55, smoothstep(0.3, 1.4, open_at(at))))

## how big he is at a moment of a clip (1: himself)
static func size_at(clip: String, at: float) -> float:
	match clip:
		"drink": return pow(0.1, smoothstep(0.0, 1.0, clampf((at - T_SHRINK) / D_SHRINK, 0.0, 1.0)))
		"grow": return pow(0.1, 1.0 - smoothstep(0.0, 1.0, clampf((at - T_GROW) / D_GROW, 0.0, 1.0)))
		"rise": return pow(0.055, 1.0 - smoothstep(0.0, 1.0, clampf((at - T_RISE) / D_RISE, 0.0, 1.0)))
		"wall", "shuts": return 1.0
	return 0.1
## where he stands and how he is turned (his own space's place in the world)
func _stands(clip: String) -> Transform3D:
	var k := size_at(clip, ct); var at := AT; var yaw := 0.0
	match clip:
		"rise": at = GiantHill.AT; at.y = GiantHill.high(at.x, at.z); yaw = 0.10
		"wall": return Transform3D.IDENTITY
		"shuts": return Transform3D(Basis(), vault.root.global_position)
		"sofa": at = den.inside(3, Vector3(GiantDen.SOFA.x, 0.6, GiantDen.SOFA.y - 0.5)); yaw = GiantDen.TURN
		"bath": at = den.inside(1, Vector3(43.0, 0.0, -26.0)); yaw = GiantDen.TURN
		"bricks": at = den.inside(0, Vector3(-14.0, 0.7, -14.0)); yaw = GiantDen.TURN   # (so that the castle, which is where the big one is in the first film, stands on his rug)
	return Transform3D(Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3.ONE * k), at)

func _frame(dt: float) -> void:
	var S := shot_of(shot); var c: String = S.clip; rig.root.visible = c != ""
	if c != "": moves.step(ct - moves.t); rig.root.transform = _stands(c)
	match str(S.set):
		"den": den.frame(dt); _castle(c == "bricks")
		"tiny": pass
		"hill": hill.frame(dt)
		"city": city.frame(dt); for f: Dictionary in moves.falls: _tread(f)
		_: vault.frame(dt); cage.frame(dt)
	if c == "shuts": _lock()
	_two(S, dt); _bottles(c); _you(dt); _steams(dt)
	_camera(S, dt); _shine(dt)
	if S.name == "enter": _through(cam.global_position.z)
	_door(S, dt); rig.frame(dt, cam.global_position)
	if man.root.visible: man.frame(dt, cam.global_position)
	if wife.root.visible: wife.frame(dt, cam.global_position, cam.fov * (0.5 if S.set == "tiny" else 1.0))   # (nothing else is there to be drawn: her finest)
	fx.frame(dt, cam.global_position)
	var dip: Array = S.get("dip", [0.0, 0.0]); black = 0.0
	if float(dip[0]) > 0.0: black = maxf(black, 1.0 - (ct - float(S.a)) / float(dip[0]))
	if float(dip[1]) > 0.0 and not (asks and S.name == "ear"): black = maxf(black, 1.0 - (float(S.b) - ct) / float(dip[1]))   # (with the question still to come: on into it)
	_up = maxf(_up - dt / 0.5, 0.0); black = maxf(black, _up)
	black = clampf(black, 0.0, 1.0)

## the two of them: his wife in the cage, the empty bottle standing on the one of her hands and held with the other; and in the past, as
## big as he is now (so the storage is the workshop it was), she beside the man he was
func _two(S: Dictionary, dt: float) -> void:
	wife.root.visible = S.has("her"); man.root.visible = S.has("him"); ruby.visible = false; var o := vault.root.global_position; var old: bool = S.set == "past"
	if man.root.visible: his.step(ct - his.t); man.root.transform = Transform3D(Basis(Vector3.UP, GiantTale.HE_YAW), o + GiantTale.HE)
	if not wife.root.visible: return
	hers.step(ct - hers.t); wife.storm = 0.0
	if S.name == "rise":   # (out on the path below the cottage, her back to you: what bursts up there blows at her)
		wife.tall = WifeArt.TALL_M; wife.root.transform = Transform3D(Basis(Vector3.UP, PI - 0.06) * Basis.from_scale(Vector3.ONE / GiantTale.M), Vector3(GiantHill.HER.x, GiantHill.high(GiantHill.HER.x, GiantHill.HER.z), GiantHill.HER.z))
		wife.storm = lerpf(0.30, 1.0, smoothstep(0.58, 0.85, ct)); hill.gust = lerpf(0.40, 1.15, smoothstep(0.58, 0.80, ct)) - 0.25 * smoothstep(2.0, 4.6, ct); return
	if S.set == "tiny": _small(S); return
	wife.tall = WifeArt.TALL_M * (GiantTale.SIZE if old else 1.0); var k := GiantTale.SIZE / GiantTale.M if old else 1.0 / GiantTale.M
	wife.root.transform = Transform3D(Basis(Vector3.UP, GiantTale.SHE_YAW if old else 0.0) * Basis.from_scale(Vector3.ONE * k), o + (GiantTale.SHE if old else GiantCage.AT + Vector3(0, GiantCage.FLOOR, 0))); ruby.visible = true
	match str(S.name):
		"couple": _give(dt)
		"gulp": _swallow()
		"roll": _roll()
		"locked": ruby.visible = false
		"sip": ruby.visible = false; _quaff()
		_: ruby.global_transform = _borne(GiantTale.RUBY_AT + _lifted()); PotionArt.fill(ruby, 0.05, _clock)
	(ruby.get_node("cork") as Node3D).visible = S.name == "couple"
## a hundredth of herself: on the band, on your hand, in your ear
func _small(S: Dictionary) -> void:
	var at := {"out": Vector3.ZERO, "face": GiantTiny.PALM, "palm": GiantTiny.PALM, "ear": GiantTiny.SEAT - Vector3(0, 0.47, 0)}[S.light] as Vector3; var yaw: float = {"out": 0.0, "face": -PI * 0.5 + 0.10, "palm": -PI * 0.5 - 0.04, "ear": PI * 0.5 + 0.26}[S.light]
	wife.tall = WifeArt.TALL_M; wife.root.transform = Transform3D(Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3.ONE / GiantTale.M), UNDER_ + at); var p := wife.pose
	tiny.on(wife.root.global_transform * Vector3(p.P[0].x, 0.0, p.P[0].z) if S.light != "ear" else UNDER_ + GiantTiny.SEAT, 0.62)
## the flask you hand her: through the bars, then in her left hand and at her lips to the last of it; and it goes small with her
const HERS := 0.72
func _handed(at: float) -> Vector3: var o := vault.root.global_position + GiantCage.AT; return o + Vector3(-0.150, 1.255, -5.02).lerp(Vector3(-0.146, 1.285, -4.66), smoothstep(0.0, 0.62, at))
func _quaff() -> void:
	var s := pow(0.01, smoothstep(0.0, 1.0, clampf((ct - T_SIP) / D_SIP, 0.0, 1.0))); var o := vault.root.global_position + GiantCage.AT + Vector3(0, GiantCage.FLOOR + 0.05, 0); wife.tall = WifeArt.TALL_M * s; wife.root.transform = Transform3D(Basis.from_scale(Vector3.ONE * s / GiantTale.M), o + GiantTale.SIP * (1.0 - s)); var X := wife.root.global_transform
	var p := wife.pose; var kn := HERS * GiantTale.M; var own := smoothstep(0.88, 1.35, ct); var lip := smoothstep(1.20, 1.70, ct) * (1.0 - smoothstep(2.40, 2.80, ct)); var full := 1.0 - smoothstep(1.70, 2.40, ct); var hd := p.G[GiantBones.B_HEAD]; var ch := p.G[GiantBones.B_CHEST]
	var way := hd * Vector3(0.10, lerpf(0.02, 0.46, 1.0 - full), 1.0).normalized(); var mouth := p.P[GiantBones.B_HEAD] + hd * GiantTale.LIPS; var ax := Vector3.UP.slerp(-way, lip) if lip > 0.001 else Vector3.UP; var home := p.P[GiantBones.B_CHEST] + ch * Vector3(3.2, 2.6, 9.0); var at := X.affine_inverse() * _handed(ct)
	at = at.lerp(home, own).lerp(mouth + way * (PotionArt.TOP - 0.003) * kn, lip); var z := (Vector3.BACK - ax * ax.z).normalized() if absf(ax.z) < 0.9 else (Vector3.UP - ax * ax.y).normalized() * -signf(ax.z); var H := Transform3D(Basis(ax.cross(z), ax, z) * Basis.from_scale(Vector3.ONE * kn), at)
	var on_ := smoothstep(0.12, 0.70, ct); var g := GiantTale.held(H, ch * Vector3(1.0, -0.10, 0.10), GiantTale.FLASK, true, smoothstep(0.62, 0.88, ct)); g.w = (g.w as Vector3) + ch * Vector3(0.9, -0.6, -1.6) * (1.0 - smoothstep(0.45, 0.78, ct)); g.pole = Vector3(0.70, -0.85, -0.10)
	p.hands({"hand_l": {"mix": [[1.0 - on_, GiantTale.SIDE], [on_, g]]}, "hand_r": hers.hand("hand_r", ct, 0.0)}); flask.visible = true; flask.global_transform = X * H; (flask.get_node("cork") as Node3D).visible = false; PotionArt.fill(flask, maxf(full * 0.92, 0.03), _clock, lip)
	var age := ct - T_SIP + 0.05; var feet := o + GiantTale.SIP; var k := 1.06 * pow(s, 0.62)
	for q: PotionFx in [magic, again]: if not q.blue or q.age > 90.0 or not _sipped: q.start(true)
	_sipped = true; magic.put(feet, k, age, 0.02); again.put(feet, k * 1.05, age - 0.4 if age - 0.4 > -0.69 else -0.69, 0.02, 0.8); again.global_transform = again.global_transform * Transform3D(Basis(Vector3.UP, 2.2), Vector3.ZERO); again.parts.shaft.visible = false; magic.parts.glow.visible = false
var _sipped := false
## he turns the key in the lock, draws it out and lets the lock swing. The hand comes from his own right side, that shoulder drawn back: from
## over the lock its wrist lay right under the shoulder, the arm folded in two, and as he turned the key its elbow swept down through his head
const GRIP := Vector3(2.97, 1.48, 0.72)   # (from his wrist to where his thumb and first finger meet: along the knuckles, out of the palm, to the thumb's side)
func _lock() -> void:
	var turn := 1.5 * smoothstep(0.95, 1.45, ct); var pull := 1.25 * smoothstep(1.75, 2.35, ct); cage.bare(turn, pull); var X := GiantCage.keyhole(pull); var r := Basis(X.basis.z, 0.25 - turn * 0.38) * X.basis
	var f := r * Vector3(-0.90, 0, -0.44).normalized(); var p := -r.y; rig.pose.hands({"hand_l": moves.hand("hand_l", ct, 0.0), "hand_r": {"mix": [[1.0, {"w": X * Vector3(0, 0, 1.24) - Basis(f, p, f.cross(p)) * GRIP, "room": true, "f": f, "p": p, "pole": Vector3(1.0, -0.3, -0.4), "fist": 0.50, "spread": 0.0}]]}})
## the ruby bottle as she holds it, its foot at a place from her chest's middle
func _borne(at: Vector3) -> Transform3D:
	var p := wife.pose; var ch := p.G[GiantBones.B_CHEST]; return wife.root.global_transform * Transform3D(ch * Basis.from_scale(Vector3.ONE * GiantTale.M), p.P[GiantBones.B_CHEST] + ch * (Vector3(0, 7.0, 0) + at))
## how far her left hand is from where it holds the bottle low
func _lifted() -> Vector3:
	var p := wife.pose; var ch := p.G[GiantBones.B_CHEST]; return ch.transposed() * (p.P[GiantBones.B_HANDL] - p.P[GiantBones.B_CHEST]) - Vector3(0, 7.0, 0) - (GiantTale.UNDER.at as Vector3)
## she holds it out on her left hand; his right one takes it, and up it goes before his eyes
func _give(_dt: float) -> void:
	var u := smoothstep(0.8, 1.8, ct); var at := GiantTale.RUBY_AT.lerp(GiantTale.GIVE_AT, u); var X := _borne(at); var back := man.root.global_transform.affine_inverse(); var H := back * X
	var hl: Dictionary = GiantTale.UNDER.duplicate(); hl.at = (hl.at as Vector3) + at - GiantTale.RUBY_AT; var let_go := smoothstep(2.25, 3.1, ct)
	wife.pose.hands({"hand_l": {"mix": [[1.0 - let_go, hl], [let_go, GiantTale.EASE]]}, "hand_r": hers.hand("hand_r", ct, 0.0)})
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
## it falls out of his hand, and rolls to her feet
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
	bottle.visible = false
	if shot_of(shot).name != "sip": magic.visible = false; again.visible = false; flask.visible = false
	if c == "rise": _risen()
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
		if q.blue != blue or q.age > 90.0 or _rubied: q.start(blue)
	_rubied = false
	magic.put(AT, k, age, 0.05); again.put(AT, k * 1.06, age - lag if age - lag > -0.69 else -0.69, 0.05, 0.9); again.global_transform = again.global_transform * Transform3D(Basis(Vector3.UP, 2.2), Vector3.ZERO); again.parts.shaft.visible = false; magic.parts.glow.visible = false
	var u := clampf((ct - gulp - 0.1) / 1.7, 0.0, 1.0); var p := rig.pose; var ch := p.P[GiantBones.B_CHEST] + p.G[GiantBones.B_CHEST] * Vector3(0, 3.0, 2.0); var w := lips().lerp(p.P[GiantBones.B_NECK], smoothstep(0.0, 0.35, u)).lerp(ch, smoothstep(0.35, 1.0, u))
	if again.visible or ct > gulp: again.visible = true; var ak := again.scale.x if again.scale.x > 0.01 else k; again.glow(again.global_transform.affine_inverse() * (X * w), lerpf(0.09, 0.26, u) * 25.5 * s / ak, smoothstep(gulp + 0.1, gulp + 0.6, ct) * (1.0 - smoothstep(0.6, 1.8, age)) * ((0.34 + 0.18 * smoothstep(-0.5, 0.2, age)) if blue else 0.62))

var _rubied := false
## the ruby smoke and its ribbons, as much bigger as he gets
func _risen() -> void:
	var s := size_at("rise", ct); var at := rig.root.position; var age := ct - T_RISE + 0.10; var k := 25.5 * 1.30 * pow(s, 0.62)
	if not _rubied: _rubied = true; magic.start(true, true); again.start(true, true)
	magic.put(at, k, age, 0.05); again.put(at, k * 1.08, age - 0.5 if age - 0.5 > -0.69 else -0.69, 0.05, 0.9); again.global_transform = again.global_transform * Transform3D(Basis(Vector3.UP, 2.2), Vector3.ZERO); magic.parts.glow.visible = true; again.parts.glow.visible = false
	magic.glow(Vector3(0, 0.95, 0), 1.5, 1.35 * smoothstep(0.0, 0.18, age) * (1.0 - smoothstep(0.7, 2.6, age)))
## out in the storm his shoulders smoke (GiantFilm._vapour)
func _steams(dt: float) -> void:
	if not _place in ["hill", "city"] or not rig.root.visible or size_at(shot_of(shot).clip, ct) < 0.6: return
	_steam -= dt
	if _steam > 0.0: return
	_steam = 0.024; var p := rig.pose; var X := rig.root.transform; var ch := p.G[GiantBones.B_CHEST]; var x := R.randf_range(3.4, 6.2) * (1.0 if R.randf() < 0.5 else -1.0); var at := p.P[GiantBones.B_CHEST] + ch * Vector3(x, 8.6 - absf(x) * 0.18, -1.2)
	if R.randf() < 0.3: var b := GiantBones.B_FAL if x > 0.0 else GiantBones.B_FAR; at = p.P[b] + (p.P[b + 1] - p.P[b]) * R.randf_range(0.0, 0.8) + Vector3(0, 1.4, 0)
	fx.steam(X * at, Vector3(4.2, 8.5, 0.4), 1.25, 0.34, Color(0.96, 0.90, 0.84) if _place == "city" else Color(0.92, 0.76, 0.74))
func _tread(f: Dictionary) -> void:
	var h: float = f.hard; var at := rig.root.transform * (f.at as Vector3); _shake = maxf(_shake, 0.55 * h * shake_k); _hear("giant_step", 0.42 * h, at); fx.dust(at, 7, 13.0 * h, 9.0 * h, Color(0.62, 0.53, 0.44, 0.62), 1.8, 0.25)
## lightning: out of the sky behind him; round him; out of a blow
func _bolt(k: float) -> void: _flash = maxf(_flash, k * flash_k); var x := R.randf_range(-90, 90); fx.bolt(Vector3(x, 170, -190), Vector3(x + R.randf_range(-40, 40), 30, -200), 0.30, 1.5, 0.12, 3)
func _zap() -> void:
	var p := rig.pose; var X := rig.root.transform; var B := [GiantBones.B_CHEST, GiantBones.B_HANDL, GiantBones.B_HANDR, GiantBones.B_HANDR, GiantBones.B_FAL, GiantBones.B_FAR]; _flash = maxf(_flash, 0.5 * flash_k)
	for i in 5: var a: Vector3 = X * (p.P[B[R.randi() % B.size()]] + Vector3(R.randfn(), R.randfn(), R.randfn()) * 2.0); fx.bolt(a, a + Vector3(R.randfn() * 13.0, R.randf_range(-16, 12), R.randf_range(-6, 9)), R.randf_range(0.12, 0.30), 0.42, 0.22, 2)
func _boom(w: float, k: float) -> void: _flash = flash_k; white = w if flash_k >= 1.0 else 0.0; _shake = maxf(_shake, k * shake_k)
func _burst_of(at: Vector3, n: int, r: float) -> void:
	for i in n: var d := Vector3(R.randfn(), R.randfn() * 0.7, R.randfn()).normalized(); fx.bolt(at, at + d * r * R.randf_range(0.5, 1.1), R.randf_range(0.14, 0.34), 0.62, 0.20, 2)
	fx.spark(at, 60, 40.0, 0.3, 0.9)

func _along(K: Array) -> Vector3:
	var s := Vector3.ZERO
	for w: Array in GiantMoves.weigh(K, ct): s += (w[1] as Vector3) * float(w[0])
	return s
func _camera(S: Dictionary, dt: float) -> void:
	var eye := Vector3(0, 10, 40); var to := Vector3.ZERO; var fov := 40.0
	if S.has("eye"):
		var o := {"": Vector3.ZERO, "vault": vault.root.global_position, "cage": vault.root.global_position + GiantCage.AT}[S.get("of", "")] as Vector3; eye = o + _along(S.eye); to = o + _along(S.to); fov = 0.0
		for w: Array in GiantMoves.weigh(S.fov, ct): fov += float(w[1]) * float(w[0])
	elif S.has("near"):   # (in the house: from him)
		var H := den.house.global_transform; var o := rig.root.global_position; eye = o + H.basis * _along(S.near); to = o + H.basis * _along(S.at); fov = 0.0
		for w: Array in GiantMoves.weigh(S.fov, ct): fov += float(w[1]) * float(w[0])
	_shake = maxf(_shake * exp(-dt * 4.2) - dt * 0.03, 0.0); var c := _clock; var hh := 0.0016 if shake_k > 0.0 else 0.0
	if S.has("from") and not _was.is_empty(): var u := smoothstep(0.0, 1.0, (ct - float(S.a)) / float(S.from)); eye = (_was[0] as Vector3).lerp(eye, u); to = (_was[1] as Vector3).lerp(to, u); fov = lerpf(_was[2], fov, u)
	_is = [eye, to, fov]
	if S.set == "tiny": eye += UNDER_; to += UNDER_
	_focus(S, eye); cam.fov = fov; cam.near = 0.1; cam.far = 900.0; cam.look_at_from_position(eye, to); var a := Vector3(sin(c * 1.3) + sin(c * 2.9) * 0.5, sin(c * 1.1 + 2.0) + sin(c * 2.3) * 0.5, sin(c * 0.9) * 0.5) * hh + Vector3(sin(c * 47.0) + sin(c * 71.0) * 0.6, sin(c * 53.0 + 1.0) + sin(c * 67.0) * 0.6, sin(c * 41.0 + 2.0)) * 0.011 * _shake
	cam.global_transform = cam.global_transform * Transform3D(Basis.from_euler(a), Vector3(sin(c * 43.0), sin(c * 59.0), 0.0) * 0.02 * _shake)

## what is seen from a hand's breadth off is sharp only where she is (in Forward+; the other renderer has no such lens)
func _focus(S: Dictionary, eye: Vector3) -> void:
	if not S.has("focus") or not Gfx.fplus or phone: cam.attributes = null; return
	if _lens == null: _lens = CameraAttributesPractical.new()
	var d := eye.distance_to(wife.root.global_transform * wife.pose.P[GiantBones.B_CHEST]); _lens.dof_blur_far_enabled = true; _lens.dof_blur_far_distance = d + 1.0; _lens.dof_blur_far_transition = d * 1.5; _lens.dof_blur_near_enabled = true; _lens.dof_blur_near_distance = d - 1.4; _lens.dof_blur_near_transition = d * 0.45; _lens.dof_blur_amount = S.focus; cam.attributes = _lens

# ---------------- what is heard ----------------
func _events(S: Dictionary, a: float, b: float) -> void:
	for e: Array in EVENTS.get(S.name, []): if float(e[0]) > a and float(e[0]) <= b: _do(e)
func _do(e: Array) -> void:
	match str(e[1]):
		"score": _play(e[2])
		"hear": _hear(e[2], e[3], _whence(e[4]), float(e[5]) if e.size() > 5 else 1.0)
		"shake": _shake = maxf(_shake, float(e[2]) * shake_k)
		"tell": tell = true; line = ""
		"told": tell = false
		"bolt": _bolt(e[2])
		"zap": _hear("giant_zap", 0.22, _whence("head")); _zap()
		"burst": hill.burst(); _boom(0.42, 1.8); _hear("giant_breach", 0.50, GiantHill.AT)
		"breach": var at := rig.root.transform * moves.fists[1]; _hear("giant_breach", 0.56, at); city.breach(Vector3(at.x, at.y, GiantCity.WALL_Z), false); _boom(0.50, 2.0); _burst_of(at, 7, 26.0)
		"line": line = e[2]
		"her": hers.play(GiantTale.hers(e[2]), ct, float(e[3]))
func _whence(from: String) -> Vector3:
	match from:
		"door": return Vector3(4.0, 12.0, 71.0)
		"mine": return hero.at + Vector3(0, 1.4, 0)
		"floor": return AT + FLOOR_R
		"her": return wife.root.global_transform * wife.pose.P[GiantBones.B_HEAD]
		"his": return man.root.global_transform * man.pose.P[GiantBones.B_HEAD]
		"ruby": return ruby.global_position
		"face": return UNDER_ + Vector3(-30.0, 8.0, 0.0)
		"sky": return cam.global_position - cam.global_basis.z * 60.0 + cam.global_basis.x * (-40.0 if fmod(ct, 0.2) < 0.1 else 40.0) + Vector3(0, 60, 0)
		"lock": return vault.root.global_position + GiantCage.keyhole().origin
		"feet": return rig.root.global_position
	return rig.root.global_transform * rig.pose.P[GiantBones.B_HEAD]
## from its side of the picture; how loud is the film's own to say (as GiantFilm's)
func _hear(nm: String, gain: float, at: Vector3, pitch := 1.0) -> void:
	var e := cam.global_position; Snd.listener = e; Snd.listener_yaw = cam.global_rotation.y; var from := e + (at - e).normalized() * 5.0
	if pitch == 1.0: Snd.play(nm, gain, from, true)
	else: Snd.toy(nm, gain, from, pitch)
func _play(nm: String) -> void:
	if _scores.size() < 2: _score = AudioStreamPlayer.new(); _score.bus = "Music"; add_child(_score); _scores.push_back(_score)   # (two by turns: what the one before still rings with is left to ring)
	else: _score = _scores[1] if _score == _scores[0] else _scores[0]
	var w := Snd.takes(nm); var k := SCORE * Music.volume * Snd.volume
	if Snd.keep_log: Snd.played.push_back(nm)
	if w.is_empty() or k <= 0.0: _score.stop(); return
	_score.stream = w[0]; _score.volume_db = linear_to_db(k); _score.play()
## the storage all but hums: past the leaf as it opens, and about you once you are in it
func _hums() -> void:
	var S := shot_of(shot)
	if S.set in ["hill", "city"]: Snd.listener = cam.global_position; Snd.listener_yaw = cam.global_rotation.y; Snd.hum(0, "giant_storm", (1.0 - black) * 0.50, Snd.listener - cam.global_basis.z * 5.0); return
	if S.clip != "": return
	Snd.listener = cam.global_position; Snd.listener_yaw = cam.global_rotation.y; var k := smoothstep(66.0, 76.0, cam.global_position.z)
	if S.set == "tiny": Snd.hum(0, "vault_air", (1.0 - black) * (0.30 if S.light == "ear" else 0.75), Snd.listener - cam.global_basis.z * 5.0); return
	Snd.hum(0, "vault_air", (1.0 - black) * lerpf(0.35 * smoothstep(CREAK, CREAK + AJAR, ct) if S.name in ["door", "enter"] else 1.0, 1.0, k), Vector3(0, 14, 90) if k < 0.5 else Snd.listener - cam.global_basis.z * 5.0)
## the 주인공's own feet
func _foot(_side: int, at: Vector3, _yaw: float) -> void:
	if hero.visible and shot >= 0: _hear("step", 0.55 * (1.0 - black) * clampf(3.0 / maxf(cam.global_position.distance_to(at), 3.0), 0.12, 1.0), at)
## all it plays (the tests'; and read in before it begins)
static func heard() -> PackedStringArray:
	var o := PackedStringArray(["vault_air", "step", "giant_storm", "giant_breach", "giant_zap", "giant_thunder"])
	for k: String in EVENTS: for e: Array in EVENTS[k]: if e[1] in ["hear", "score"] and not o.has(e[2]): o.push_back(e[2])
	return o
