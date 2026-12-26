class_name GiantFilm
extends Node3D
## The film before the fight with the giant of lightning (stage 5-2, the bathroom; the owner's story, told after the owner's
## two films): he breaks a walled city in a storm; home again he sits in the room of toys he made and builds a castle; he is
## gone for a while and somebody leaves it all in a mess; and he comes through the wall in a rage, smashes the bunk bed, kicks
## the brick bridge to pieces, puts his fist in the bookcase, and turns to look for whoever it was: you. Then the fight.
## Everything in it is made for it and gone after it: the sets (GiantCity, GiantRoom), him (GiantArt, moved by GiantMoves), what
## flies (GiantFx). It borrows the stage's camera and its lights and gives them back as they were. Drawn from no random
## numbers of the game's: the fight after it is the same whether it is watched or skipped.

# ---------------- how he holds his hands ----------------
const GUARD := {"at": Vector3(5.6, -2.5, 9.6), "pole": Vector3(0.9, -0.5, -0.2), "f": Vector3(-0.35, 0.55, 0.78), "p": Vector3(-0.7, -0.1, -0.5), "fist": 1.0}
const TENSE := {"at": Vector3(11.0, -9.4, 3.4), "pole": Vector3(0.85, 0.0, -0.6), "f": Vector3(0.0, -0.9, 0.42), "p": Vector3(-0.85, 0.0, -0.45), "fist": 0.95, "up": 0.13}
const CLAW := {"at": Vector3(11.4, -8.8, 4.6), "pole": Vector3(0.85, 0.05, -0.6), "f": Vector3(-0.05, -0.8, 0.6), "p": Vector3(-0.75, -0.15, -0.6), "fist": 0.30, "spread": 0.45, "up": 0.16}
const WIDE := {"at": Vector3(13.6, -4.6, 3.6), "pole": Vector3(0.35, -0.75, -0.6), "f": Vector3(0.55, -0.35, 0.72), "p": Vector3(-0.35, 0.55, 0.72), "fist": 0.22, "spread": 0.55, "up": 0.22}
const RAISED := {"at": Vector3(8.6, 8.8, 0.8), "pole": Vector3(1.0, 0.0, -0.10), "f": Vector3(-0.45, 0.88, 0.12), "p": Vector3(-0.35, -0.10, 0.93), "fist": 1.0, "up": 0.42}
const BACKED := {"at": Vector3(9.6, -5.5, 0.2), "pole": Vector3(0.45, 0.0, -1.0), "f": Vector3(-0.12, 0.22, 1.0), "p": Vector3(-0.9, 0.35, -0.1), "fist": 1.0, "up": 0.16}
const COCKED := {"at": Vector3(9.8, -3.2, -2.4), "pole": Vector3(0.50, 0.05, -1.0), "f": Vector3(-0.15, 0.12, 1.0), "p": Vector3(-0.9, 0.35, -0.1), "fist": 1.0, "up": 0.24}

# ---------------- what he does ----------------
const CLIPS := {
	# he stands behind the city's wall, draws back his fist, breaks it, and walks in over the houses
	"wall": {
		"stand": [[Vector3(2, 0, -80), 0.05], [Vector3(2, 0, -84), -0.30]],
		"steps": [[1, 4.05, 4.95, Vector3(1, 0, -64), -0.06, 9.0, {"hard": 1.4}], [0, 5.10, 6.00, Vector3(-3, 0, -47), 0.04, 9.0, {"hard": 1.6}], [1, 6.15, 7.00, Vector3(-3, 0, -34), -0.05, 6.0, {"hard": 1.5}], [0, 7.15, 7.80, Vector3(-3, 0, -31), 0.08, 3.0]],
		"hips": [[0.0, Vector3(0, 0, 0)], [1.0, Vector3(0, -0.3, 0)], [2.35, Vector3(-0.8, -2.2, -2.6), 1], [2.62, Vector3(-0.9, -2.4, -3.0), 1], [2.90, Vector3(0.6, -2.6, 4.6), 2], [3.5, Vector3(0.6, -2.2, 4.4)], [4.3, Vector3(0, -0.6, 0.6)], [8.0, Vector3(0, 0, 0), 1]],
		"lean": [[0.0, Vector3(0, 0, 0)], [2.35, Vector3(-0.02, -0.34, 0.04), 1], [2.62, Vector3(-0.04, -0.40, 0.05), 1], [2.90, Vector3(0.36, 0.34, 0), 2], [3.5, Vector3(0.34, 0.30, 0)], [4.4, Vector3(0.05, 0, 0)], [8.2, Vector3(0, 0, 0), 1]],
		"back": [[0.0, Vector3(0.02, 0, 0)], [2.35, Vector3(0.05, -0.62, 0.05), 1], [2.62, Vector3(0.02, -0.72, 0.06), 1], [2.90, Vector3(0.40, 0.62, 0), 2], [3.6, Vector3(0.36, 0.56, 0)], [4.6, Vector3(0.08, 0, 0)], [7.4, Vector3(0.05, 0, 0)], [8.6, Vector3(0.16, 0, 0), 1]],
		"hand_r": [[0.0, {}], [0.9, {}], [1.9, BACKED], [2.62, COCKED, 1], [2.90, {"w": Vector3(2.5, 18.0, -61.0), "pole": Vector3(0.8, 0.2, -0.4), "f": Vector3(0, -0.12, 1), "p": Vector3(0.2, -1, 0), "room": true, "fist": 1.0}, 2], [3.45, {"w": Vector3(1.0, 14.0, -57.0), "pole": Vector3(0.8, 0.2, -0.4), "f": Vector3(0, -0.2, 1), "p": Vector3(0.2, -1, 0), "room": true, "fist": 1.0}], [4.5, TENSE], [6.4, TENSE], [8.0, {"fist": 0.4}, 1]],
		"hand_l": [[0.0, {}], [1.0, {}], [2.2, GUARD], [2.62, GUARD, 1], [2.90, {"at": Vector3(9.0, -5.0, -2.5), "pole": Vector3(0.6, -0.2, -1.0), "f": Vector3(0, -0.5, 0.85), "p": Vector3(-0.95, 0, 0), "fist": 1.0}, 2], [3.6, TENSE], [6.4, TENSE], [8.0, {"fist": 0.4}, 1]],
		"look": [[0.0, Vector3(-4, 0, 4)], [1.4, Vector3(-2, 6, -20)], [2.2, Vector3(2, 12, -56)], [3.4, Vector3(0, 6, -40)], [4.6, Vector3(-4, 0, -10)], [7.0, Vector3(-6, 0, 6)], [8.2, Vector3(-7, 2, 40), 1]],
		"rage": [[0.0, 0.25], [2.2, 0.5], [2.9, 1.0], [4.2, 0.75], [7.4, 0.35], [9.0, 0.30]],
		"trem": [[2.2, 0.0], [2.6, 1.0], [2.95, 0.0]], "breath": [[0, 1.0], [4, 1.8], [9, 1.5]]},
	# he sits on his rug and puts the last block on his castle
	"play": {
		"sit": {"at": Vector3(-1, 0, 40), "yaw": -0.32, "foot_l": {"at": Vector3(-9.5, 0.6, 6.0), "yaw": 1.2, "pitch": 0.3, "roll": -0.6, "knee": Vector3(1.5, 0.5, 0.5)}, "foot_r": {"at": Vector3(9.0, 0.6, 8.8), "yaw": -1.2, "pitch": 0.3, "roll": 0.6, "knee": Vector3(-1.5, 0.5, 0.5)}},
		"hips": [[0, Vector3(0, -19.2, -6)]], "lean": [[0, Vector3(-0.10, 0, 0)], [2.2, Vector3(-0.02, -0.05, 0)], [4.8, Vector3(-0.06, 0, 0)]],
		"back": [[0, Vector3(0.55, 0.05, 0)], [1.7, Vector3(0.68, 0.10, 0.03)], [2.5, Vector3(0.72, 0.12, 0.04), 1], [3.6, Vector3(0.50, 0, 0)], [4.8, Vector3(0.46, 0, 0), 1]],
		"hand_l": [[0, {"at": Vector3(7.5, -14.0, 9.5), "pole": Vector3(1, -0.1, -0.2), "f": Vector3(-0.5, -0.45, 0.75), "p": Vector3(-0.2, -0.9, -0.3), "fist": 0.3}]],
		"hand_r": [[0, {"at": Vector3(8.0, -7.0, 12.0), "pole": Vector3(1, -0.2, -0.3), "f": Vector3(0.0, -0.75, 0.66), "p": Vector3(0.3, -0.6, -0.7), "fist": 0.30, "spread": 0.3}], [1.0, {"at": Vector3(8.0, -3.0, 13.5), "pole": Vector3(1, -0.2, -0.3), "f": Vector3(0.0, -0.8, 0.6), "p": Vector3(0.3, -0.6, -0.7), "fist": 0.30, "spread": 0.3}], [2.3, {"w": Vector3(-13.2, 14.4, 53.6), "pole": Vector3(1, 0.1, -0.2), "f": Vector3(0.0, -0.78, 0.62), "p": Vector3(0.0, -0.6, -0.78), "room": true, "fist": 0.30, "spread": 0.3}, 1], [2.75, {"w": Vector3(-13.2, 14.4, 53.6), "pole": Vector3(1, 0.1, -0.2), "f": Vector3(0.0, -0.78, 0.62), "p": Vector3(0.0, -0.6, -0.78), "room": true, "fist": 0.05, "spread": 0.5}, 1], [3.9, {"at": Vector3(8.5, -12.0, 9.5), "pole": Vector3(1, -0.1, -0.2), "f": Vector3(-0.4, -0.5, 0.75), "p": Vector3(-0.2, -0.9, -0.3), "fist": 0.35}, 1]],
		"look": [[0, Vector3(-10, 9, 54)], [2.4, Vector3(-13.4, 9, 57)], [3.6, Vector3(-13, 6, 57)], [4.8, Vector3(-11, 5, 58)]], "smile": [[0, 0.25], [2.4, 0.35], [3.4, 1.0], [4.8, 1.0]], "open": [[0, 0.0], [2.9, 0.0], [3.6, 0.10]]},
	# through the wall, the bunk bed, the bridge, the bookcase
	"rage": {
		"stand": [[Vector3(59.5, 0, -90), 0.0], [Vector3(59.5, 0, -96), -0.05]],
		"steps": [[1, 0.10, 0.62, Vector3(58.5, 0, -74), -0.08, 5.0], [0, 0.70, 1.22, Vector3(53, 0, -58), -0.22, 5.0, {"hard": 1.5}], [1, 1.32, 1.82, Vector3(45, 0, -46), -0.08, 4.0, {"hard": 1.3}], [0, 1.90, 2.30, Vector3(42.5, 0, -43.5), 0.04, 3.0],
			[1, 6.35, 6.85, Vector3(35, 0, -44), -1.05, 4.0, {"hard": 1.1}], [0, 6.92, 7.40, Vector3(22.5, 0, -42.5), -1.50, 4.0, {"hard": 1.1}], [1, 7.47, 7.94, Vector3(9.5, 0, -35.5), -1.05, 5.0, {"hard": 1.2}], [0, 8.00, 8.46, Vector3(-3.0, 0, -18.5), -0.30, 4.0, {"hard": 1.3}],
			[1, 8.50, 9.75, Vector3(-9, 0, -17), -0.55, 4.0, {"hard": 1.4, "via": [[8.78, Vector3(-8.5, 6.5, -24), 1.15, 1], [9.02, Vector3(-7.0, 6.2, -1.2), 0.10, 2], [9.20, Vector3(-6.4, 11.5, 5.4), -0.30, 3]]}],
			[0, 10.05, 10.60, Vector3(-17, 0, -30), -1.75, 4.0, {"hard": 1.2}], [1, 10.68, 11.22, Vector3(-23.5, 0, -43.5), -2.55, 4.0, {"hard": 1.3}], [0, 11.30, 11.80, Vector3(-29, 0, -38.5), -2.62, 3.5, {"hard": 1.2}],
			[1, 13.25, 13.80, Vector3(-20.5, 0, -40), -3.85, 3.0], [0, 13.86, 14.40, Vector3(-21.0, 0, -39.0), -4.85, 3.0, {"hard": 1.1}]],
		"hips": [[0, Vector3(0, -1.0, 1.0)], [0.75, Vector3(0, -2.6, 2.5)], [1.6, Vector3(0, -0.8, 0)], [2.6, Vector3(0, -0.4, 0)], [3.45, Vector3(0, 0, -1.4), 1], [3.72, Vector3(0, 0.2, -1.8), 1], [3.98, Vector3(0, -5.2, 6.8), 2], [4.35, Vector3(0, -5.2, 6.8), 1], [5.1, Vector3(0, -1.0, 1.2)], [6.2, Vector3(0, -0.6, 0)], [8.45, Vector3(0, -1.4, 0)], [8.80, Vector3(1.0, -2.2, -1.5)], [9.05, Vector3(1.6, -1.0, 2.8)], [9.7, Vector3(0, -1.0, 0)], [11.75, Vector3(0, -1.6, -0.6)], [12.0, Vector3(-0.5, -1.8, -2.2), 1], [12.26, Vector3(1.0, -3.2, 5.4), 2], [12.7, Vector3(1.0, -3.2, 5.6), 1], [13.5, Vector3(0, -1.0, 0.5)], [15.0, Vector3(0, -0.5, 0), 1]],
		"lean": [[0, Vector3(0.20, 0, 0)], [0.75, Vector3(0.36, 0, 0)], [1.7, Vector3(0.08, 0, 0)], [2.6, Vector3(0.02, 0, 0)], [3.45, Vector3(-0.10, 0, 0), 1], [3.72, Vector3(-0.13, 0, 0), 1], [3.98, Vector3(0.56, 0, 0), 2], [4.35, Vector3(0.56, 0, 0), 1], [5.1, Vector3(0.12, 0, 0)], [6.2, Vector3(0.04, 0, 0)], [8.45, Vector3(0.10, 0, 0)], [8.80, Vector3(0.12, -0.32, 0)], [9.05, Vector3(-0.22, 0.30, 0.10)], [9.7, Vector3(0.08, 0, 0)], [11.75, Vector3(0.05, -0.2, 0)], [12.0, Vector3(0.02, -0.42, 0), 1], [12.26, Vector3(0.38, 0.38, 0), 2], [12.7, Vector3(0.40, 0.40, 0), 1], [13.6, Vector3(0.10, 0, 0)], [15.0, Vector3(0.03, 0, 0), 1]],
		"back": [[0, Vector3(0.25, 0, 0)], [0.75, Vector3(0.42, 0, 0)], [1.7, Vector3(0.12, 0, 0)], [2.3, Vector3(0.10, 0, 0)], [2.7, Vector3(-0.22, 0, 0)], [3.45, Vector3(-0.24, 0, 0), 1], [3.72, Vector3(-0.30, 0, 0), 1], [3.98, Vector3(0.66, 0, 0), 2], [4.35, Vector3(0.62, 0, 0), 1], [5.2, Vector3(0.22, 0, 0)], [5.7, Vector3(0.16, 0.30, 0)], [6.25, Vector3(0.16, -0.34, 0)], [8.45, Vector3(0.18, 0, 0)], [8.80, Vector3(0.22, -0.40, 0)], [9.05, Vector3(0.30, 0.46, 0)], [9.8, Vector3(0.18, 0, 0)], [10.52, Vector3(0.24, -0.50, 0), 1], [10.98, Vector3(0.18, 0.34, 0), 2], [11.26, Vector3(0.14, 0.46, 0), 3], [11.75, Vector3(0.15, -0.35, 0)], [12.0, Vector3(0.12, -0.78, 0.06), 1], [12.26, Vector3(0.40, 0.66, 0), 2], [12.7, Vector3(0.44, 0.70, 0), 1], [13.6, Vector3(0.20, 0.0, 0)], [15.0, Vector3(0.20, 0, 0), 1]],
		"hand_l": [[0, GUARD], [0.55, {"at": Vector3(3.6, 3.0, 9.5), "pole": Vector3(1, -0.2, 0.1), "f": Vector3(-0.7, 0.7, 0.2), "p": Vector3(-0.2, 0, -1), "fist": 1.0}], [0.95, WIDE], [1.8, TENSE], [2.45, WIDE], [2.95, WIDE], [3.45, RAISED, 1], [3.72, {"at": Vector3(7.4, 9.0, -1.6), "pole": Vector3(1.0, 0.05, -0.10), "f": Vector3(-0.40, 0.80, -0.40), "p": Vector3(-0.35, 0.25, 0.92), "fist": 1.0, "up": 0.5}, 1], [3.98, {"w": Vector3(46.5, 29.0, -19.5), "pole": Vector3(1, 0.4, 0), "f": Vector3(-0.15, -0.55, 0.82), "p": Vector3(-0.9, -0.3, -0.3), "room": true, "fist": 1.0}, 2], [4.35, {"w": Vector3(46.5, 25.5, -19.0), "pole": Vector3(1, 0.4, 0), "f": Vector3(-0.15, -0.6, 0.8), "p": Vector3(-0.9, -0.3, -0.3), "room": true, "fist": 1.0}, 1], [5.1, CLAW], [6.2, TENSE], [8.45, TENSE], [8.80, {"at": Vector3(10.5, -4.0, 7.0), "pole": Vector3(0.8, -0.5, -0.3), "f": Vector3(0.1, -0.1, 1), "p": Vector3(-1, 0, 0), "fist": 0.9}], [9.05, {"at": Vector3(12.0, -4.5, -5.0), "pole": Vector3(0.6, 0.0, -1), "f": Vector3(0.4, -0.6, -0.4), "p": Vector3(-0.6, 0, 0.8), "fist": 0.9}], [9.9, TENSE], [10.52, {"at": Vector3(-3.5, 3.0, 9.5), "pole": Vector3(1, -0.1, 0.3), "f": Vector3(-0.90, 0.30, 0.25), "p": Vector3(0.0, -0.45, -0.88), "fist": 1.0, "up": 0.25}, 1], [10.98, {"w": Vector3(-29.0, 29.2, -29.4), "pole": Vector3(0.5, -0.6, -0.6), "f": Vector3(-0.90, -0.12, 0.30), "p": Vector3(0.25, -0.20, -0.94), "room": true, "fist": 1.0, "up": 0.40}, 2], [11.26, {"at": Vector3(15.0, -2.0, -4.5), "pole": Vector3(0.3, -0.4, -1.0), "f": Vector3(0.80, -0.30, -0.35), "p": Vector3(-0.4, -0.3, 0.85), "fist": 1.0, "up": 0.28}, 3], [11.80, GUARD], [12.0, GUARD, 1], [12.26, {"at": Vector3(9.5, -5.0, -3.5), "pole": Vector3(0.6, -0.1, -1), "f": Vector3(0, -0.5, 0.85), "p": Vector3(-0.95, 0, 0), "fist": 1.0}, 2], [12.9, TENSE], [14.6, CLAW, 1]],
		"hand_r": [[0, GUARD], [0.55, {"at": Vector3(3.6, 1.0, 10.5), "pole": Vector3(1, -0.2, 0.1), "f": Vector3(-0.7, 0.7, 0.2), "p": Vector3(-0.2, 0, -1), "fist": 1.0}], [0.95, WIDE], [1.8, TENSE], [2.45, WIDE], [2.95, WIDE], [3.45, RAISED, 1], [3.72, {"at": Vector3(7.4, 9.0, -1.6), "pole": Vector3(1.0, 0.05, -0.10), "f": Vector3(-0.40, 0.80, -0.40), "p": Vector3(-0.35, 0.25, 0.92), "fist": 1.0, "up": 0.5}, 1], [3.98, {"w": Vector3(38.5, 29.0, -19.5), "pole": Vector3(1, 0.4, 0), "f": Vector3(0.15, -0.55, 0.82), "p": Vector3(0.9, -0.3, -0.3), "room": true, "fist": 1.0}, 2], [4.35, {"w": Vector3(38.5, 25.5, -19.0), "pole": Vector3(1, 0.4, 0), "f": Vector3(0.15, -0.6, 0.8), "p": Vector3(0.9, -0.3, -0.3), "room": true, "fist": 1.0}, 1], [5.1, CLAW], [6.2, TENSE], [8.45, TENSE], [8.80, {"at": Vector3(12.5, -4.0, -5.0), "pole": Vector3(0.6, 0.0, -1), "f": Vector3(0.4, -0.6, -0.4), "p": Vector3(-0.6, 0, 0.8), "fist": 0.9}], [9.05, {"at": Vector3(10.0, -3.0, 8.0), "pole": Vector3(0.8, -0.5, -0.3), "f": Vector3(0.1, 0.1, 1), "p": Vector3(-1, 0, 0), "fist": 0.9}], [9.9, TENSE], [11.6, BACKED], [12.0, COCKED, 1], [12.26, {"w": Vector3(-34.0, 14.5, -56.5), "pole": Vector3(0.8, 0.3, -0.3), "f": Vector3(-0.35, -0.1, -0.93), "p": Vector3(0.0, -1, 0.1), "room": true, "fist": 1.0}, 2], [12.7, {"w": Vector3(-35.0, 13.8, -58.0), "pole": Vector3(0.8, 0.3, -0.3), "f": Vector3(-0.35, -0.15, -0.93), "p": Vector3(0.0, -1, 0.1), "room": true, "fist": 1.0}, 1], [13.5, TENSE], [14.6, CLAW, 1]],
		"look": [[0, Vector3(50, 24, -30)], [1.6, Vector3(20, 14, 30)], [2.4, Vector3(6, 14, 60)], [3.4, Vector3(34, 26, 10)], [3.98, Vector3(41, 26, -14)], [4.6, Vector3(38, 20, -4)], [5.2, Vector3(0, 6, 50)], [5.75, Vector3(76, 6, 40)], [6.3, Vector3(-20, 8, 20)], [7.4, Vector3(-12, 10, 0)], [8.9, Vector3(-6, 6, 0)], [9.8, Vector3(-30, 18, -36)], [10.95, Vector3(-34, 26, -28)], [11.40, Vector3(-34, 14, -58)], [12.8, Vector3(-34, 12, -58)], [13.6, Vector3(-40, 14, -20)], [14.5, Vector3(10, 11, -24), 1]],
		"rage": [[0, 1.0], [2.3, 1.0], [2.6, 0.5], [3.1, 0.6], [3.4, 1.0], [15.0, 1.0]], "roar": [[2.25, 0.0], [2.55, 1.0], [3.10, 1.0], [3.4, 0.0], [3.72, 0.0], [3.92, 0.8], [4.4, 0.7], [4.9, 0.0]], "open": [[2.25, 0.0], [2.55, 1.0], [3.10, 1.0], [3.4, 0.0], [3.72, 0.0], [3.92, 0.8], [4.4, 0.6], [4.9, 0.0]],
		"trem": [[2.3, 0.0], [2.6, 0.8], [3.7, 1.0], [3.95, 0.0], [5.2, 0.3], [6.2, 0.4], [6.6, 0.0], [11.9, 0.0], [12.0, 0.8], [12.2, 0.0], [14.2, 0.3], [15.0, 0.3]], "breath": [[0, 2.0]]},
	# he finds you
	"find": {
		"stand": [[Vector3(-1, 0, 13), 0.05], [Vector3(-1, 0, 9), -0.10]], "steps": [[1, 0.25, 0.85, Vector3(-1, 0, 26), -0.12, 4.0, {"hard": 1.6}], [0, 1.0, 1.5, Vector3(-1, 0, 28), 0.12, 3.0, {"hard": 1.2}]],
		"hips": [[0, Vector3(0, -0.6, 0)], [1.5, Vector3(0, -1.6, -0.5)], [2.0, Vector3(0, -2.4, -1.2), 1], [2.35, Vector3(0, -2.6, -1.0)], [4.8, Vector3(0, -3.0, -0.6)]],
		"lean": [[0, Vector3(0.06, 0, 0)], [1.8, Vector3(0.30, 0, 0), 1], [2.35, Vector3(0.40, 0, 0)], [4.8, Vector3(0.44, 0, 0)]], "back": [[0, Vector3(0.15, 0, 0)], [1.8, Vector3(0.36, 0, 0), 1], [2.12, Vector3(0.10, 0, 0)], [2.4, Vector3(0.46, 0, 0)], [4.8, Vector3(0.48, 0, 0)]],
		"hand_l": [[0, TENSE], [1.7, CLAW], [2.12, {"at": Vector3(13.0, -5.0, 2.5), "pole": Vector3(0.6, 0.1, -0.8), "f": Vector3(0.3, -0.6, 0.72), "p": Vector3(-0.5, 0.1, -0.8), "fist": 0.25, "spread": 0.6, "up": 0.3}], [2.5, WIDE], [4.8, WIDE]],
		"hand_r": [[0, TENSE], [1.7, CLAW], [2.12, {"at": Vector3(13.0, -5.0, 2.5), "pole": Vector3(0.6, 0.1, -0.8), "f": Vector3(0.3, -0.6, 0.72), "p": Vector3(-0.5, 0.1, -0.8), "fist": 0.25, "spread": 0.6, "up": 0.3}], [2.5, WIDE], [4.8, WIDE]],
		"look": [[0, Vector3(-26, 4, 44)], [0.7, Vector3(28, 3, 50)], [1.5, Vector3(0, 2, 58), 1], [4.6, Vector3(0, 2, 58)]], "eyes": [[0, 0.3]],
		"rage": [[0, 0.9], [1.6, 1.0], [2.2, 0.4], [4.6, 0.4]], "wide": [[1.0, 0.0], [1.5, 0.5], [4.6, 0.6]], "roar": [[1.9, 0.0], [2.25, 1.0], [4.6, 1.0]], "open": [[1.9, 0.0], [2.25, 1.05], [4.6, 1.0]],
		"trem": [[1.5, 0.2], [2.2, 1.0], [4.6, 1.0]], "breath": [[0, 2.2]], "glow": [[1.6, 0.0], [2.2, 1.0], [4.6, 1.0]]},
}

# ---------------- the shots ----------------
## each a stretch of a clip (its own seconds a to b) seen by a camera: eye, to, fov (in the clip's seconds as well), roll; `line`
## what is said under it (kept until the next that says something), dip: black at its two ends; clear: what lies this near to
## the camera's way (and on to there) is taken away first
const SHOTS := [
	{"clip": "wall", "a": 0.0, "b": 2.40, "set": "city", "dip": [0.8, 0.0], "line": "폭풍이 치던 날, 한 도시에 거인이 나타났습니다",
		"eye": [[0, Vector3(-7.0, 2.8, 46)], [2.4, Vector3(-6.4, 2.6, 41)]], "to": [[0, Vector3(1, 19, -62)], [2.4, Vector3(1.5, 22.5, -62)]], "fov": [[0, 28.0], [2.4, 21.5]]},
	{"clip": "wall", "a": 2.40, "b": 6.30, "set": "city", "eye": [[2.4, Vector3(-13.0, 31.0, 46)], [4.3, Vector3(-12.0, 30.0, 44)], [6.3, Vector3(-11.0, 28.0, 40)]], "to": [[2.4, Vector3(1, 25.0, -66)], [3.0, Vector3(1, 24.0, -66)], [4.3, Vector3(1, 21.5, -60)], [6.3, Vector3(-1.5, 19.0, -46)]], "fov": [[2.4, 19.5], [2.86, 19.0], [3.2, 22.0, 3], [4.3, 28.0], [6.3, 36.0]]},
	{"clip": "wall", "a": 6.30, "b": 9.7, "set": "city", "clear": [13.0, Vector3(0, 0, -4)], "dip": [0.0, 0.5], "line": "도시는 하루 만에 사라졌습니다", "eye": [[6.3, Vector3(-16, 2.6, 5)], [9.7, Vector3(-14, 2.0, 8)]], "to": [[6.3, Vector3(-4, 10, -34)], [7.3, Vector3(-4, 13, -32)], [8.7, Vector3(-3, 31, -29), 1], [9.7, Vector3(-3, 31.5, -29)]], "fov": [[6.3, 62.0], [9.7, 54.0]]},
	{"clip": "play", "a": 0.0, "b": 4.9, "set": "room", "dip": [0.5, 0.4], "line": "거인은 장난감 방을 만들고, 그 안에서 혼자 놀았습니다", "eye": [[0, Vector3(-46, 13, 96)], [4.9, Vector3(-39, 11, 90)]], "to": [[0, Vector3(-5, 12, 47)], [4.9, Vector3(-6, 12.5, 47)]], "fov": [[0, 42.0]]},
	{"clip": "", "name": "mess", "a": 0.0, "b": 2.9, "set": "room", "dip": [0.4, 0.0], "line": "그런데 잠깐 자리를 비운 사이, 누군가 방을 어질러 놓고 갔습니다", "eye": [[0, Vector3(-34, 9.0, 77)], [2.9, Vector3(-26, 9.0, 76)]], "to": [[0, Vector3(-8, 0.5, 48)], [2.9, Vector3(0, 3.0, 44)]], "fov": [[0, 46.0]]},
	{"clip": "rage", "a": -0.9, "b": 10.45, "set": "room", "eye": [[-0.9, Vector3(-8, 30, 138)], [3.9, Vector3(-7, 30, 134)], [6.2, Vector3(-10, 29, 130)], [10.4, Vector3(-24, 24, 116)]], "to": [[-0.9, Vector3(44, 24, -46)], [1.3, Vector3(42, 25, -44)], [2.5, Vector3(40, 29.0, -42)], [3.6, Vector3(40, 28.5, -40)], [4.2, Vector3(38, 23, -34)], [6.4, Vector3(31, 22, -36)], [8.7, Vector3(0, 18, -18)], [10.4, Vector3(-12, 18, -20)]], "fov": [[-0.9, 21.0], [1.2, 19.5], [2.5, 14.0], [3.7, 13.4], [4.3, 19.5], [6.4, 20.0], [8.7, 25.0], [10.4, 25.0]]},
	{"clip": "rage", "a": 10.45, "b": 15.0, "set": "room", "eye": [[10.4, Vector3(25, 33, -21.5)], [11.8, Vector3(24, 32, -23.5)], [13.1, Vector3(23, 31.5, -24.5)], [15, Vector3(18.5, 30, -28)]], "to": [[10.4, Vector3(-19.5, 25.0, -40)], [11.6, Vector3(-24, 22.5, -43)], [13.1, Vector3(-24.5, 22.0, -43)], [14.2, Vector3(-22, 25.5, -42)], [15, Vector3(-20.5, 28.4, -41)]], "fov": [[10.4, 62.0], [11.6, 60.0], [13.1, 58.0], [14.2, 54.0], [15, 50.0]]},
	{"clip": "find", "a": 0.0, "b": 4.8, "set": "room", "clear": [6.0, Vector3(0, 0, -8)], "dip": [0.0, 0.6], "eye": [[0, Vector3(1.0, 2.0, 57)], [4.8, Vector3(0.6, 1.8, 55.5)]], "to": [[0, Vector3(-1, 22, 22)], [1.8, Vector3(-1, 26, 30)], [4.8, Vector3(-1, 27.5, 32)]], "fov": [[0, 74.0], [1.9, 66.0], [4.8, 53.0]]},
]
## what happens in each clip, and when. "hear": a sound of its own (its name, how loud, from where: his "head", a "fist", a place);
## "score": a piece of the short score; the others' sounds are with them (_do), his feet's and what lands' with those
const EVENTS := {
	"wall": [[0.01, "score", "giant_score1"], [0.35, "bolt_sky"], [0.5, "hear", "giant_thunder", 0.50, Vector3(-70, 90, -190)], [1.7, "bolt_sky"], [1.95, "hear", "giant_thunder", 0.55, Vector3(80, 90, -190)], [2.60, "hear", "giant_swing", 0.55, "fist"], [2.72, "hear", "giant_grunt", 0.45, "head"], [2.90, "breach"], [4.0, "bolt_sky"], [4.3, "hear", "giant_thunder", 0.36, Vector3(60, 90, -190)], [6.02, "crush", Vector3(1, 0, -44)], [7.02, "crush", Vector3(-7, 0, -31)], [7.95, "hear", "giant_growl", 0.80, "head"], [8.6, "bolt_sky"], [8.8, "hear", "giant_thunder", 0.55, Vector3(-50, 90, -190)]],
	"play": [[0.01, "score", "giant_box"], [2.72, "set_block"], [3.05, "hear", "giant_hm", 0.60, "head"]],
	"mess": [[0.01, "score", "giant_box_end"], [1.3, "thud", 0.5], [1.95, "thud", 0.8], [2.6, "thud", 1.1]],
	"rage": [[-0.70, "crack", 1], [-0.25, "crack", 2], [0.36, "burst"], [2.22, "hear", "giant_roar_s", 0.76, "head"], [3.68, "hear", "giant_swing", 0.55, "head"], [3.74, "hear", "giant_roar_s", 0.66, "head"], [3.98, "smash"], [5.25, "hear", "giant_growl", 0.70, "head"], [8.73, "hear", "giant_swing", 0.45, "head"], [8.92, "hear", "giant_grunt", 0.60, "head"], [9.03, "kick"], [10.68, "hear", "giant_swing", 0.45, "head"], [10.98, "knock"], [11.98, "hear", "giant_swing", 0.60, "fist"], [12.12, "hear", "giant_grunt", 0.65, "head"], [12.28, "punch"], [13.05, "say", "거인은 어지른 사람을 찾아 온 집을 뒤지기 시작했습니다"], [13.30, "hear", "giant_growl", 0.90, "head"]],
	"find": [[0.01, "score", "giant_score3"], [1.86, "hear", "giant_roar", 0.78, "head"], [2.12, "zap"], [2.45, "zap"], [2.85, "zap"], [3.3, "zap"], [3.8, "zap"], [2.3, "card"]],
}
const SCORE := 0.85   # how loud the score is (음량 and 음악 on top): over the stages' own music, well under what he does
## the light of each place: around (colour, how much), the sun (colour, how much, how many times that on Forward+, from where), the
## light from the other side, the exposure, the grade (saturation, contrast), how far the shadows go, how his skin takes it
## (its tone, how pale). "rage": the room as it is in the owner's film, the day gone dull; it comes over the room with his steps
const LIGHT := {
	"city": {"hemi": ["b0a6a8", 0.36], "sun": ["ffdcb4", 0.30, 2.6, [-55, 62, 46]], "fill": ["ffa055", 0.16, [-0.35, 0.45, -1.0]], "exposure": 0.66, "grade": [0.92, 1.06], "far": 260.0, "tone": [0.46, 0.50, 0.55], "pale": 0.36},
	"room": {"hemi": ["e6d0b4", 0.42], "sun": ["ffd6a6", 0.3255, 3.0, [30, 60, 34]], "fill": ["fff0dc", 0.14, [1, 0.45, 0.25]], "exposure": 0.95, "grade": [1.14, 1.06], "far": 230.0, "tone": [0.585, 0.73, 0.90], "pale": 0.50},
	"rage": {"hemi": ["e6d0b4", 0.34], "sun": ["ffd6a6", 0.26, 3.0, [30, 60, 34]], "fill": ["fff0dc", 0.14, [1, 0.45, 0.25]], "exposure": 0.62, "grade": [0.92, 1.08], "far": 230.0, "tone": [0.42, 0.49, 0.55], "pale": 0.30},
	"find": {"hemi": ["e6d0b4", 0.36], "sun": ["ffd6a6", 0.26, 3.0, [30, 60, 34]], "fill": ["ffe9d2", 0.40, [0.55, 0.06, 1.0]], "exposure": 0.66, "grade": [0.94, 1.08], "far": 230.0, "tone": [0.50, 0.58, 0.64], "pale": 0.30},
}
static func length() -> float:
	var s := 0.0
	for q: Dictionary in SHOTS: s += float(q.b) - float(q.a)
	return s

# ---------------- the running of it ----------------
var cam: Camera3D; var env: Environment; var sun: DirectionalLight3D; var fill: DirectionalLight3D
var fx: GiantFx; var city: GiantCity; var room: GiantRoom; var rig: GiantArt.Rig; var moves: GiantMoves
var ready_ := 0; var shot := -1; var ct := 0.0; var t := 0.0; var over := false       # ct: the clip's own time
var line := ""; var card := false; var black := 1.0; var white := 0.0                 # what the screen shows over it: the line, his name, how black, how white
var flash_k := 1.0; var shake_k := 1.0; var phone := false   # (what the settings ask: 번쩍임 줄이기, 화면 흔들림 and 움직임 줄이기; a phone has him in his middle mesh)
var _saved: Array = []; var _shake := 0.0; var _flash := 0.0; var _clock := 0.0; var _steam := 0.0; var _place := ""; var R := RandomNumberGenerator.new(); var dusk := 0.0       # how far the room has gone from the light he played in to the light he rages in

func begin(c: Camera3D, e: Environment, s: DirectionalLight3D, f: DirectionalLight3D) -> void:
	cam = c; env = e; sun = s; fill = f; R.seed = 5219; name = "GiantFilm"
	for q: Array in [[cam, ["fov", "near", "far", "global_transform"]], [env, ["ambient_light_color", "ambient_light_energy", "tonemap_exposure", "tonemap_white", "adjustment_enabled", "adjustment_saturation", "adjustment_contrast", "adjustment_brightness", "fog_enabled", "background_color"]], [sun, ["light_color", "light_energy", "light_specular", "global_transform", "directional_shadow_max_distance", "visible", "shadow_enabled"]], [fill, ["light_color", "light_energy", "light_specular", "global_transform", "visible"]]]:
		for p: String in q[1]: _saved.push_back([q[0], p, (q[0] as Object).get(p)])
	env.fog_enabled = false; env.background_color = Color.BLACK; env.adjustment_enabled = true
## everything as it was before it
func end() -> void:
	for s: Array in _saved: if is_instance_valid(s[0]): (s[0] as Object).set(s[1], s[2])
	if not over: Snd.hush("giant_")   # (left in the middle: nothing of it rings on into the stage)
	if OS.has_feature("web"): var all: Array = []; for nm in heard(): all.append_array(Snd.takes(nm)); Snd.music_let_go.call_deferred(all)   # (and the page need not hold it decoded)
	_saved.clear(); over = true
	if city != null: city.free_()
	if room != null: room.free_()
	queue_free()

## built in a few frames under the black, everything drawn once there so that nothing has to be made ready while it plays
func _prepare() -> void:
	match ready_:
		1: fx = GiantFx.new(); add_child(fx); city = GiantCity.new(); city.make(self, fx)
		2: rig = GiantArt.make(self); rig.least = GiantArt.least(phone); moves = GiantMoves.new(rig)
		3: room = GiantRoom.new(); room.make(self, fx)
		4:   # (all of it before the lens at once)
			_light("room"); cam.near = 0.3; cam.far = 900.0; cam.fov = 100.0; cam.look_at_from_position(Vector3(0, 60, 190), Vector3(0, 10, 0)); moves.play(CLIPS.find, 0.0); rig.frame(0.0, cam.global_position); fx.clouds.add(Vector3(0, 20, 60), Vector3.ZERO, 0.2, 4.0, 5.0, Color(1, 1, 1, 0.5)); fx.bolt(Vector3(-5, 20, 60), Vector3(5, 20, 60), 0.2); fx.ring(Vector3(0, 20, 60), Vector3.BACK, 1.0, 3.0, 0.2); fx.spark(Vector3(0, 20, 60), 3, 1.0); room.holed.visible = true; room.crack(3); city.broken_wall.visible = true
			for k: String in fx.bits: (fx.bits[k] as GiantFx.Bits).lie(Transform3D(Basis(), Vector3(R.randf_range(-20, 20), 5, 60)), Color.WHITE)
			fx.frame(0.016, cam.global_position)
		5:   # (what is to be heard, read in as well: on the web each sound is made the browser's own the first time it is heard)
			for nm in heard():
				for st: AudioStream in Snd.takes(nm): if OS.has_feature("web") and not AudioServer.is_stream_registered_as_sample(st): AudioServer.register_stream_as_sample(st)
			Snd.hum_ready()
		6: fx.clear(); room.holed.visible = false; room.crack(0); city.broken_wall.visible = false; for k: String in fx.bits: (fx.bits[k] as GiantFx.Bits).clear()

## a frame of it; true once it is over
func step(dt: float) -> bool:
	if over: return true
	if ready_ < 8: ready_ += 1; _prepare(); return false
	t += dt; _clock += dt
	if shot < 0: _cut_to(0)
	else:
		var S: Dictionary = SHOTS[shot]; var was := ct; ct += dt
		if ct >= float(S.b):
			if shot + 1 >= SHOTS.size(): black = 1.0; over = true; return true
			_events(S, was, float(S.b)); _cut_to(shot + 1)
			if SHOTS[shot].clip == S.clip: _events(SHOTS[shot], float(S.b), ct)   # (the same clip seen from elsewhere: what falls between the two, on a slow computer, is not missed)
		else: _events(S, was, ct)
	var S: Dictionary = SHOTS[shot]
	if S.clip != "": moves.step(ct - moves.t); for f: Dictionary in moves.falls: _tread(f)
	rig.root.visible = S.clip != ""
	if S.set == "city": city.frame(dt)
	else:
		for h: GiantRoom.Piece in room.step(dt): _landed(h)
		if S.get("clip", "") == "play": room.run_train(dt); _hold_block()
	if S.get("name", "") == "mess": dusk = smoothstep(0.7, float(S.b), ct)
	elif S.clip == "play": dusk = 0.0
	elif S.set == "room": dusk = 1.0
	_vapour(dt); _camera(S, dt); rig.frame(dt, cam.global_position); fx.frame(dt, cam.global_position); _shine(dt)
	var dip: Array = S.get("dip", [0.0, 0.0]); black = 0.0
	if float(dip[0]) > 0.0: black = maxf(black, 1.0 - (ct - float(S.a)) / float(dip[0]))
	if float(dip[1]) > 0.0: black = maxf(black, 1.0 - (float(S.b) - ct) / float(dip[1]))
	black = clampf(black, 0.0, 1.0); _hums(); return false
## straight to a moment of it, everything before it done (for a picture)
func seek(at: float, dt := 1.0 / 30.0) -> void:
	while (t < at or ready_ < 8) and not over: step(dt)

func _cut_to(i: int) -> void:
	shot = i; var S: Dictionary = SHOTS[i]; ct = maxf(float(S.a), ct) if i > 0 and SHOTS[i - 1].clip == S.clip else float(S.a)
	if S.has("line"): line = S.line
	if _place != S.set: _light(S.set); fx.clear(); for k: String in fx.bits: (fx.bits[k] as GiantFx.Bits).clear()
	if S.clip == "find": _aim(LIGHT.find)
	if S.get("name", "") == "mess": room.mess()
	if S.has("clear"): for k: String in fx.bits: (fx.bits[k] as GiantFx.Bits).sweep(S.eye[0][1], S.eye[1][1] + (S.clear[1] as Vector3), S.clear[0])   # (nothing left lying right before the lens)
	if S.clip != "" and (moves.clip != CLIPS[S.clip]): moves.play(CLIPS[S.clip], ct)
	_flash = 0.0; white = 0.0; _camera(S, 0.0)   # (the camera where it will be: what is heard at the cut is heard from there)
func _light(where: String) -> void:
	_place = where; var L: Dictionary = LIGHT[where]; city.root.visible = where == "city" or ready_ < 6; if room != null: room.root.visible = where == "room"
	env.ambient_light_color = Color(L.hemi[0]); env.tonemap_white = 1.0; env.adjustment_brightness = 1.0
	var o: Array = L.sun[3]; sun.visible = true; sun.shadow_enabled = true; sun.light_color = Color(L.sun[0]); sun.look_at_from_position(Vector3(o[0], o[1], o[2]), Vector3.ZERO); sun.directional_shadow_max_distance = L.far; fill.visible = true; fill.light_specular = 0.0; _aim(L)
	var c := where == "city"; fx.sun = Vector3(o[0], o[1], o[2]).normalized(); fx.top = 1000.0 if c else 46.0; var air := Vector4(GiantCity.AIR.x, GiantCity.AIR.y, GiantCity.AIR.z, 0.0030 if c else 0.0)
	for m: ShaderMaterial in rig.mats: m.set_shader_parameter("air", air)
	for k: String in fx.bits: (fx.bits[k] as GiantFx.Bits).mat.set_shader_parameter("air", Vector4(air.x, air.y, air.z, 0.0044 if c else 0.0))
	for i in 2: rig.mats[i].set_shader_parameter("rim", Vector3(0.42, 0.26, 0.12) if c else Vector3(0.10, 0.12, 0.15))
	_shine(0.0)
func _aim(L: Dictionary) -> void: var f: Array = L.fill[2]; fill.light_color = Color(L.fill[0]); fill.look_at_from_position(Vector3(f[0], f[1], f[2]), Vector3.ZERO)
## the lights as they are now: the room's between the two it has, and all of them up for a flash and down again (once he
## stands over the lens they are the last shot's own: with the light behind him he was hardly to be made out)
func _shine(dt: float) -> void:
	var L: Dictionary = LIGHT[_place]; var last: bool = shot >= 0 and SHOTS[shot].clip == "find"; var M: Dictionary = (LIGHT.find if last else LIGHT.rage) if _place == "room" else L; var k := dusk; _flash = maxf(_flash * exp(-dt * 7.0) - dt * 0.15, 0.0); white = maxf(white - dt * 3.2, 0.0)
	env.ambient_light_energy = lerpf(L.hemi[1], M.hemi[1], k) * (1.0 + 1.9 * _flash); sun.light_energy = lerpf(L.sun[1], M.sun[1], k) * (float(L.sun[2]) if Gfx.fplus else 1.0) * (1.0 + 0.55 * _flash); fill.light_energy = lerpf(L.fill[1], M.fill[1], k) * (1.0 + 2.6 * _flash)
	env.tonemap_exposure = lerpf(L.exposure, M.exposure, k); env.adjustment_saturation = lerpf(L.grade[0], M.grade[0], k); env.adjustment_contrast = lerpf(L.grade[1], M.grade[1], k)
	for i in 2: rig.mats[i].set_shader_parameter("tone", Vector3(L.tone[0], L.tone[1], L.tone[2]).lerp(Vector3(M.tone[0], M.tone[1], M.tone[2]), k)); rig.mats[i].set_shader_parameter("pale", lerpf(L.pale, M.pale, k))
	if _place == "city": fx.lit = Vector3(0.80, 0.67, 0.54); fx.dim = Vector3(0.22, 0.18, 0.17); city.flash(_flash * 0.8, Vector3(0.25, 0.45, -0.85))
	else: fx.lit = Vector3(1.02, 0.97, 0.90).lerp(Vector3(0.98, 0.93, 0.86), k); fx.dim = Vector3(0.40, 0.37, 0.36).lerp(Vector3(0.44, 0.40, 0.37), k)
	rig.flash = maxf(rig.flash, _flash * 0.5)

func _along(K: Array) -> Vector3:
	var s := Vector3.ZERO
	for w: Array in GiantMoves.weigh(K, ct): s += (w[1] as Vector3) * float(w[0])
	return s
func _camera(S: Dictionary, dt: float) -> void:
	var fov := 0.0
	for w: Array in GiantMoves.weigh(S.fov, ct): fov += float(w[1]) * float(w[0])
	var eye := _along(S.eye); var to := _along(S.to); _shake = maxf(_shake * exp(-dt * 4.2) - dt * 0.03, 0.0); var c := _clock; var h := 0.0016 if shake_k > 0.0 else 0.0   # (held in a hand)
	cam.fov = fov; cam.look_at_from_position(eye, to); var a := Vector3(sin(c * 1.3) + sin(c * 2.9) * 0.5, sin(c * 1.1 + 2.0) + sin(c * 2.3) * 0.5, sin(c * 0.9) * 0.5) * h + Vector3(sin(c * 47.0) + sin(c * 71.0) * 0.6, sin(c * 53.0 + 1.0) + sin(c * 67.0) * 0.6, sin(c * 41.0 + 2.0)) * 0.011 * _shake
	cam.global_transform = cam.global_transform * Transform3D(Basis.from_euler(a), Vector3(sin(c * 43.0), sin(c * 59.0), 0.0) * 0.10 * _shake)

## white steam off his shoulders and the back of his neck, thicker in a rage
func _vapour(dt: float) -> void:
	if not rig.root.visible: return
	_steam -= dt; var ragey := rig.looks[0] + rig.looks[2]; var sit: bool = SHOTS[shot].clip == "play"
	if _steam > 0.0 or sit: return
	var c := _place == "city"; _steam = 0.022 if ragey > 0.7 or c else 0.045; var p := rig.pose; var ch := p.G[GiantBones.B_CHEST]; var x := R.randf_range(3.4, 6.2) * (1.0 if R.randf() < 0.5 else -1.0); var at := p.P[GiantBones.B_CHEST] + ch * Vector3(x, 8.6 - absf(x) * 0.18, -1.2)
	if c:   # (out in the storm, seen from far: thick ropes of it off his shoulders and his arms, leaning with the wind)
		if R.randf() < 0.3: var b := GiantBones.B_FAL if x > 0.0 else GiantBones.B_FAR; at = p.P[b] + (p.P[b + 1] - p.P[b]) * R.randf_range(0.0, 0.8) + Vector3(0, 1.4, 0)
		fx.steam(at, Vector3(4.2, 8.5, 0.4), 1.25, 0.34, Color(0.96, 0.90, 0.84)); return
	fx.steam(at, ch * Vector3(signf(x) * 1.2, 0, -2.0) + Vector3(0, 6.5 + 2.5 * minf(ragey, 1.0), 0), 0.78 + 0.20 * minf(ragey, 1.0), 0.50)

# ---------------- what is heard ----------------
## (tools/make_giant_sounds.py.) Every sound starts with what makes it, so it keeps to the picture whatever the frame rate. How
## loud each is is the film's own to say, as is how near the lens has it: from the place itself it only takes its side
var _score: AudioStreamPlayer
func _hear(nm: String, gain: float, at: Vector3) -> void:
	var e := cam.global_position; Snd.listener = e; Snd.listener_yaw = cam.global_rotation.y; Snd.play(nm, gain, e + (at - e).normalized() * 5.0, true)
func _whence(from: Variant) -> Vector3:
	if from is Vector3: return from
	return moves.fists[1] if from == "fist" else rig.pose.P[GiantBones.B_HEAD]
## a piece of the score: music, so it goes by 음악
func _play(nm: String) -> void:
	if _score == null: _score = AudioStreamPlayer.new(); _score.bus = "Music"; add_child(_score)
	var t := Snd.takes(nm); var k := SCORE * Music.volume * Snd.volume
	if Snd.keep_log: Snd.played.push_back(nm)
	if t.is_empty() or k <= 0.0: _score.stop(); return
	_score.stream = t[0]; _score.volume_db = linear_to_db(k); _score.play()
## what goes on for as long as it is asked for: the storm over the city; in the room his steam, the current about him, the train
func _hums() -> void:
	var up := 1.0 - black; var S: Dictionary = SHOTS[shot]; Snd.listener = cam.global_position; Snd.listener_yaw = cam.global_rotation.y; var ahead := Snd.listener - cam.global_basis.z * 5.0
	if _place == "city": Snd.hum(0, "giant_storm", 0.60 * up, ahead); return
	if S.clip == "play": Snd.hum(3, "giant_train", 0.34 * up, Snd.listener + (room.cars[0].n.global_position - Snd.listener).normalized() * 5.0); return
	if S.clip == "" or (S.clip == "rage" and ct < 0.36): return
	var close: bool = S.clip == "find"; Snd.hum(1, "giant_steam", (0.85 if close else 0.45) * up, ahead); Snd.hum(2, "giant_volt", (lerpf(0.30, 0.95, moves.f1("glow", ct)) if close else 0.26) * up, ahead)
## all it plays (the tests'; and read in before it begins)
static func heard() -> PackedStringArray:
	var o := PackedStringArray(["giant_storm", "giant_steam", "giant_volt", "giant_train", "giant_breach", "giant_crush", "giant_set", "giant_far", "giant_rattle", "giant_crack", "giant_burst", "giant_score2", "giant_smash", "giant_bricks", "giant_lamp", "giant_books", "giant_zap", "giant_step", "giant_land"])
	for k: String in EVENTS: for e: Array in EVENTS[k]: if e[1] in ["hear", "score"] and not o.has(e[2]): o.push_back(e[2])
	return o

# ---------------- what happens ----------------
func _events(S: Dictionary, a: float, b: float) -> void:
	for e: Array in EVENTS.get(S.name if S.has("name") else S.clip, []): if float(e[0]) > a and float(e[0]) <= b: _do(e)
func shake(k: float) -> void: _shake = maxf(_shake, k * shake_k)
func flash(k: float, w := 0.0) -> void: _flash = maxf(_flash, k * flash_k); white = maxf(white, w if flash_k >= 1.0 else 0.0)
func _do(e: Array) -> void:
	match str(e[1]):
		"bolt_sky": flash(0.75); var x := R.randf_range(-90, 90); fx.bolt(Vector3(x, 150, -190), Vector3(x + R.randf_range(-40, 40), 30, -200), 0.30, 1.5, 0.12, 3)
		"hear": _hear(e[2], e[3], _whence(e[4]))
		"score": _play(e[2])
		"breach": var at := moves.fists[1]; _hear("giant_breach", 0.58, at); city.breach(Vector3(at.x, at.y, GiantCity.WALL_Z)); flash(1.0, 0.55); shake(2.0); _lightning(at, 7, 26.0)
		"crush": _hear("giant_crush", 0.50, e[2]); city.crush(e[2], 9.5); shake(1.4)
		"set_block": _hear("giant_set", 0.60, room.last_block.n.global_position)
		"thud": var k := float(e[2]); _hear("giant_far", 0.24 + 0.30 * k, Vector3(59, 20, -90)); _hear("giant_rattle", 0.65 * k, Vector3(-8, 0, 50)); room.hop(9.0 * k); shake(0.7 * k)
		"crack": _hear("giant_crack", 0.34 + 0.08 * float(e[2]), Vector3(59, 24, -68)); _hear("giant_far", 0.46, Vector3(59, 20, -90)); room.crack(e[2]); shake(0.8); fx.dust(Vector3(59, 24, -68), 5, 7.0, 8.0, Color(0.93, 0.88, 0.80, 0.4), 1.4, 0.5, Vector3(0, -0.2, 0.6))
		"burst": _hear("giant_burst", 0.68, Vector3(59, 24, -68)); _play("giant_score2"); room.burst(); shake(1.8); flash(0.35); line = ""
		"smash": var at := (moves.fists[0] + moves.fists[1]) * 0.5; _hear("giant_smash", 0.60, at); room.smash(at); shake(2.2); flash(0.9, 0.35); _lightning(at, 8, 24.0); fx.ring(at + Vector3(0, 0.6, 0), Vector3.UP, 2.0, 30.0, 0.5, 0.5)
		"kick": _hear("giant_bricks", 0.72, Vector3(-6, 6.5, 0)); room.kick(Vector3(-6, 6.5, 0), Vector3(0.05, 0, 1)); shake(1.6)
		"knock": var at := moves.fists[0]; _hear("giant_lamp", 0.62, at); room.knock(at); shake(0.9)
		"punch": var at := moves.fists[1]; _hear("giant_books", 0.60, at); room.punch(at); shake(2.0); flash(0.8, 0.30); _lightning(at, 7, 20.0)
		"zap": _hear("giant_zap", 0.28, _whence("head")); _round_him(); flash(0.7, 0.12); shake(1.0)
		"card": card = true; line = ""
		"say": line = e[2]
## lightning out of a blow
func _lightning(at: Vector3, n: int, r: float) -> void:
	for i in n: var d := Vector3(R.randfn(), R.randfn() * 0.7, R.randfn()).normalized(); fx.bolt(at, at + d * r * R.randf_range(0.5, 1.1), R.randf_range(0.14, 0.34), 0.62, 0.20, 2)
	fx.spark(at, 60, 40.0, 0.3, 0.9)
func _round_him() -> void:
	var p := rig.pose; var B := [GiantBones.B_CHEST, GiantBones.B_HANDL, GiantBones.B_HANDR, GiantBones.B_HEAD, GiantBones.B_FAL, GiantBones.B_FAR]
	for i in 5: var a: Vector3 = p.P[B[R.randi() % B.size()]] + Vector3(R.randfn(), R.randfn(), R.randfn()) * 2.0; fx.bolt(a, a + Vector3(R.randfn() * 13.0, R.randf_range(-16, 12), R.randf_range(-6, 9)), R.randf_range(0.12, 0.30), 0.42, 0.22, 2)
	var f := p.P[GiantBones.B_FTL if R.randf() < 0.5 else GiantBones.B_FTR]; fx.bolt(f + Vector3(R.randfn() * 4, 4, 3), f + Vector3(R.randfn() * 16.0, -f.y + 0.2, R.randf_range(2, 16)), 0.25, 0.42, 0.2, 2)
## his foot comes down
func _tread(f: Dictionary) -> void:
	var h: float = f.hard; shake(0.55 * h); var c := _place == "city"; var near := cam.global_position.distance_to(f.at) * tan(deg_to_rad(cam.fov) * 0.5) / 0.466; _hear("giant_step", minf(0.52 * h * clampf(1.5 / (1.0 + near * 0.02), 0.3, 0.9), 0.62), f.at)   # (as near as the lens brings it)
	fx.dust(f.at, 7 if c else 5, 13.0 * h, (9.0 if c else 6.5) * h, Color(0.62, 0.53, 0.44, 0.62) if c else Color(0.95, 0.90, 0.82, 0.34), 1.8, 0.25)
func _landed(h: GiantRoom.Piece) -> void:
	var nm := str(room.piece.find_key(h)); var hit := h.v.length()
	if nm == "lamp": Snd.listener = cam.global_position; Snd.toy("giant_lamp", 0.34, Snd.listener, 0.82)
	elif nm.begins_with("pillow"): _hear("giant_far", 0.18, h.n.global_position)
	elif hit > 4.0 and room.piece.has(nm): _hear("giant_land", clampf(0.22 + hit * 0.011, 0.25, 0.55), h.n.global_position)
	if h.v.y > 10.0: shake(0.35); fx.dust(h.n.position * Vector3(1, 0, 1), 5, 9.0, 8.0, Color(0.95, 0.90, 0.82, 0.32), 1.4, 0.3)
## the last block goes with his hand until he has set it down
func _hold_block() -> void:
	var b := room.last_block; var p := rig.pose; var g := p.G[GiantBones.B_HANDR]; var at := p.P[GiantBones.B_HANDR] + g * (GiantBones.HAND_R[0] * 3.7 + GiantBones.HAND_R[1] * 2.0); var k := smoothstep(1.9, 2.4, ct); b.put(Transform3D(Basis(Vector3.UP, 0.5 * (1.0 - k)) * Basis(Vector3.RIGHT, 0.25 * (1.0 - k)), at.lerp(b.home.origin, k)))
