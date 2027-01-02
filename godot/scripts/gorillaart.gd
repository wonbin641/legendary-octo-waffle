class_name GorillaArt
extends RefCounted
## Stage 3's gorilla (3, 3-1, 3-2), sculpted (1.121.0, the owner's: "고릴라 최고화질3d 모델로 만들어. 울음소리, 포효소리, 스킬동작 만들어.",
## with five photographs and two films: one at a run over the savanna, one beating its chest and roaring): a grown silverback, its shape
## and its coat taken from the photographs (the side, the front, the back, above, underneath), its hair laid tuft by tuft the way
## the photographs' hair lies: short on its silver back, long on its arms, upright on its rusty crown; its face, its breast and its
## hands bare (tools/gorilla makes the meshes and the three pictures in art/gorilla). The giant of 3 and 3-2, the ones he calls
## and 3-1's two troops are all this one, each by its own size and shade.
## Two skinned meshes a gorilla, the body and its hair, by distance one of three; 71 bones posed here every frame and given to both
## shaders in a uniform, as the lion's (LionArt).
## How it moves: on its knuckles, each hand and foot standing where it stands till it lifts: a walk, and the film's gallop (the hind
## feet together, stretched out, the hands, gathered up). On top of that what it is at, read from the fight (Foe.k): up on its hind
## legs beating its breast with both fists at once and roaring, as in the film; round blows of its fists, left and right; low
## before a charge; gathered, up over you and down on both fists; sat among its own in the grass; hurt, dazed, and dead on its side.
## All of it only shows: where it goes, what it does and when stay with Animals._kong, and nothing here draws on the fights' random numbers.
## (One thing follows the picture: the balls the bullets meet for its head and its breast go with them.)

# ---- the bones: where each joint is at rest, in its own frame (+z its front, +x its left; standing on its knuckles), each after its parent ----
const NB := 71
const PELVIS := 0; const LOIN := 1; const BACK := 2; const CHEST := 3; const NECK1 := 4; const NECK2 := 5; const HEAD := 6; const JAW := 7; const TONG := 8; const LIPU := 10; const LIPD := 11; const BELLY := 12   # (the tongue's two: 8, 9)
const LIDU := 13; const LIDL := 14; const BROW := 15; const LIP := 16; const SCAP := 17; const HUM := 19; const FORE := 21; const HAND := 23; const FING := 24; const THUMB := 32   # (before the arm, the forearm, the hand, the thigh, the shank and the foot each a bone that turns half as far; four fingers of two, a thumb of two)
const THIGH := 35; const SHANK := 37; const FOOT := 39; const TOES := 40; const HALL := 41   # (these twenty-nine the left's...)
const RIGHT := 29   # (...and the right's twenty-nine on)
const PARENT := [-1, 0, 1, 2, 3, 4, 5, 6, 7, 8, 6, 7, 1, 6, 6, 6, 6, 3, 17, 17, 19, 19, 21, 21, 23, 24, 23, 26, 23, 28, 23, 30, 23, 32, 0, 0, 35, 35, 37, 37, 39, 39, 6, 6, 6, 6, 3, 46, 46, 48, 48, 50, 50, 52, 53, 52, 55, 52, 57, 52, 59, 52, 61, 0, 0, 64, 64, 66, 66, 68, 68]
const REST := [Vector3(0, 0.93, -0.34), Vector3(0, 0.975, -0.13), Vector3(0, 1, 0.11), Vector3(0, 1.07, 0.34), Vector3(0, 1.235, 0.59), Vector3(0, 1.31, 0.705),
	Vector3(0, 1.335, 0.815), Vector3(0, 1.235, 0.895), Vector3(0, 1.114, 0.985), Vector3(0, 1.118, 1.05), Vector3(0, 1.175, 1.095), Vector3(0, 1.105, 1.085),
	Vector3(0, 0.7, 0.08), Vector3(0.0582, 1.3351, 1.017), Vector3(0.0582, 1.3351, 1.017), Vector3(0.06, 1.375, 1.06), Vector3(0.078, 1.14, 1.03), Vector3(0.1, 1.23, 0.42),
	Vector3(0.32, 1.135, 0.6), Vector3(0.32, 1.135, 0.6), Vector3(0.502, 0.655, 0.69), Vector3(0.502, 0.655, 0.69), Vector3(0.488, 0.212, 0.925), Vector3(0.488, 0.212, 0.925),
	Vector3(0.431, 0.1, 0.969), Vector3(0.426, 0.027, 0.992), Vector3(0.469, 0.098, 0.976), Vector3(0.469, 0.0255, 1.001), Vector3(0.508, 0.099, 0.971), Vector3(0.512, 0.0265, 0.994),
	Vector3(0.543, 0.103, 0.957), Vector3(0.549, 0.033, 0.974), Vector3(0.416, 0.205, 0.945), Vector3(0.378, 0.142, 0.97), Vector3(0.165, 0.86, -0.335), Vector3(0.165, 0.86, -0.335),
	Vector3(0.254, 0.465, -0.245), Vector3(0.254, 0.465, -0.245), Vector3(0.269, 0.112, -0.5299), Vector3(0.269, 0.112, -0.5299), Vector3(0.3685, 0.032, -0.3715), Vector3(0.2564, 0.044, -0.437),
	Vector3(-0.0582, 1.3351, 1.017), Vector3(-0.0582, 1.3351, 1.017), Vector3(-0.06, 1.375, 1.06), Vector3(-0.078, 1.14, 1.03), Vector3(-0.1, 1.23, 0.42), Vector3(-0.32, 1.135, 0.6),
	Vector3(-0.32, 1.135, 0.6), Vector3(-0.502, 0.655, 0.69), Vector3(-0.502, 0.655, 0.69), Vector3(-0.488, 0.212, 0.925), Vector3(-0.488, 0.212, 0.925), Vector3(-0.431, 0.1, 0.969),
	Vector3(-0.426, 0.027, 0.992), Vector3(-0.469, 0.098, 0.976), Vector3(-0.469, 0.0255, 1.001), Vector3(-0.508, 0.099, 0.971), Vector3(-0.512, 0.0265, 0.994), Vector3(-0.543, 0.103, 0.957),
	Vector3(-0.549, 0.033, 0.974), Vector3(-0.416, 0.205, 0.945), Vector3(-0.378, 0.142, 0.97), Vector3(-0.165, 0.86, -0.335), Vector3(-0.165, 0.86, -0.335), Vector3(-0.254, 0.465, -0.245),
	Vector3(-0.254, 0.465, -0.245), Vector3(-0.269, 0.112, -0.5299), Vector3(-0.269, 0.112, -0.5299), Vector3(-0.3685, 0.032, -0.3715), Vector3(-0.2564, 0.044, -0.437)]
const LID_AX := Vector3(0.9707, 0.0, -0.2402)   # the lids' axis (the eye's corners); turned about it the upper one comes down over the eye, the lower one a little up
const LID_SHUT := [0.74, -0.24]
const LID_OUT := Vector3(0.24, -0.02, 0.97) * 0.0042   # ...and comes this far forward over the bulge of it (m)
const SHUT := -1.2                        # (degrees: the jaw was carved a hair open; this closes it)
const MIDDLE := Vector3(0, 0.98, 0.0)     # what the whole trunk turns about as it goes
const SKULL := Vector3(0, 1.36, 0.90)     # the middle of its head, and of its breast (the bullets' balls)
const BREAST := Vector3(0, 1.05, 0.40)
const CHIN := Vector3(0, 1.07, 1.05); const MOUTH := Vector3(0, 1.13, 1.12)
const KNUCKLES := Vector3(-0.004, -0.212, 0.042)   # from the left wrist to where its knuckles meet the ground
const TIP := Vector3(0.05, -0.026, 0.138); const SOLE := Vector3(-0.035, -0.105, -0.07)   # from the ball of its left foot to the tips of its toes, and from its ankle to under its heel
const OFF := 0.1                          # its middle lies this far before the fight's: its hands where the old one's fists stood, its feet where that one's were
const NEAR_R := 8.0; const MID_R := 26.0  # (m, times its size: its finest mesh, then the middle one)

# ---- its paces: at each speed (m/s) how far a hand or a foot goes over the ground while it is down, the share of the stride it is
# down, and when in the stride each lands: the left hand and the right, the left foot and the right. The walk: each hand a moment
# after the foot across from it. The gallop from the film (one stride 0.67 s at 5 m/s): both feet, 0.42 of the stride; off the
# ground stretched out; one hand and then the other, 0.39; off the ground gathered up ----
const PACE := [
	[0.0, 0.40, 0.74, 0.63, 0.13, 0.0, 0.50],
	[0.6, 0.55, 0.70, 0.63, 0.13, 0.0, 0.50],
	[1.2, 0.74, 0.62, 0.63, 0.13, 0.0, 0.50],
	[2.0, 0.86, 0.53, 0.60, 0.10, 0.0, 0.50],
	[2.5, 0.98, 0.440, 0.47, 0.60, 0.0, 0.10],
	[3.5, 1.08, 0.410, 0.47, 0.57, 0.0, 0.07],
	[5.0, 1.20, 0.385, 0.47, 0.545, 0.0, 0.04],
	[8.0, 1.18, 0.310, 0.47, 0.54, 0.0, 0.03],
	[10.4, 1.15, 0.268, 0.47, 0.54, 0.0, 0.03],
	[14.0, 1.20, 0.240, 0.47, 0.54, 0.0, 0.03]]
const BALL := [0.0, 0.032]                             # how high what stands on the ground is over it: the knuckles, the ball of the foot
const SWING_H := [[0.075, 0.20], [0.055, 0.15]]        # how high it goes in the air: walking, galloping (hand, foot)
const FLICK := [[0.75, 1.45], [0.40, 1.05]]            # how far it is curled back then (radians)
const HEEL := [[0.42, 0.62], [0.75, 1.05]]             # how far it is up over its fingers, its toes as it leaves the ground
const LAND := [[-0.20, -0.34], [-0.05, -0.10]]          # how it meets the ground: the wrist still behind its knuckles, the heel first
const GLIDE := 0.14                                    # (m) how far the shoulder blade glides after a hand reaching out

# ---- how it holds itself: a row of numbers. The trunk's pitch at the hips (degrees, + its front down), roll and turn; the hips aside,
# up and on (m); the loin, the back, the chest; the chest's twist (+ to its left); the neck low (+); the head's own pitch, turn and roll
# (from level, whatever the trunk does); the jaw open; the lips drawn up, the lids shut, the brow (-1 a frown), the tongue out (0..1).
# Then each arm: on the ground or free (0..1), where its wrist is and which way its elbow points (in the chest's own frame), the hand
# bent and turned (degrees), open (-1), as it stands on its knuckles (0) or a fist (1). The legs: standing or hanging free, each ankle
# from its hip, the feet bent, the knees out ----
const PIT := 0; const ROL := 1; const YAW := 2; const DX := 3; const DY := 4; const DZ := 5; const LO := 6; const BA := 7; const CH := 8; const TW := 9; const NK := 10; const HP := 11; const HY := 12; const HR := 13; const JW := 14
const LP := 15; const LD := 16; const BR := 17; const TG := 18; const ARM := 20; const PER := 10; const LG := 40; const LX := 41; const FP := 47; const KO := 48; const NP := 49
const WHERE := {"pit": 0, "rol": 1, "yaw": 2, "x": 3, "y": 4, "z": 5, "lo": 6, "ba": 7, "ch": 8, "tw": 9, "nk": 10, "hp": 11, "hy": 12, "hr": 13, "jaw": 14, "lip": 15, "lid": 16, "brow": 17, "tong": 18, "fp": 47, "ko": 48}
const DEG := [0, 1, 2, 6, 7, 8, 9, 10, 11, 12, 13, 14, 27, 28, 37, 38, 47]   # (which of them are angles)
## arms ("arm" both, "l", "r" one): [how it is given, x, y, z, the elbow's way x, y, z, bent, turned, fist, how free]. Given 0: on the
## ground; 1: a place at rest, by the breast; 2: from the shoulder, up is up. "legs": [how free, the ankle from the hip x, y, z], up is up
const POSES := {
	"stand": {"hp": 2, "lid": 0.04},
	"calm": {"hp": 7, "nk": 4, "lid": 0.16},
	"alert": {"pit": -2, "hp": -5, "nk": -6, "lid": -0.1, "brow": 0.3},
	"angry": {"pit": -1, "y": -0.015, "nk": 3, "hp": 5, "jaw": 7, "lip": 0.6, "brow": -1.0, "lid": 0.12},
	"walk": {"y": -0.012, "hp": 5, "lid": 0.04},
	"stride": {"y": -0.02, "nk": 4, "hp": 6, "jaw": 4, "lip": 0.35, "brow": -0.9, "lid": 0.08},
	"run": {"pit": 4, "y": -0.035, "nk": 2, "hp": 10, "jaw": 6, "lip": 0.3, "brow": -0.8, "lid": 0.06},
	"charge": {"pit": 5, "y": -0.055, "nk": 6, "hp": 9, "jaw": 25, "lip": 1.0, "brow": -1.0, "lid": 0.05},
	"winded": {"pit": 5, "y": -0.05, "nk": 14, "hp": 24, "jaw": 13, "lid": 0.32, "tong": 0.3},
	"dazed": {"pit": 6, "y": -0.07, "nk": 12, "hp": 20, "jaw": 18, "lid": 0.45, "brow": 0.6, "tong": 0.4},
	"flinch": {"pit": -4, "y": -0.04, "hp": -4, "jaw": 17, "lip": 0.9, "lid": 0.55, "brow": -1.0},
	"up": {"pit": -44, "lo": -6, "ba": -4, "ch": -2, "y": -0.03, "z": -0.06, "ko": 0.25},
	"sit": {"pit": -50, "lo": 6, "ba": 9, "ch": 4, "y": -0.605, "z": -0.15, "hp": 6, "nk": 4, "lid": 0.12, "ko": 0.62},
	"drop": {"pit": -34, "lo": -4, "hp": 12, "jaw": 24, "lip": 0.8, "brow": -0.8, "arm": [2, 0.40, 0.58, 0.24, 0.8, -0.5, -0.3, -20, 0, -0.5], "legs": [1, 0.12, -0.64, 0.05], "fp": 24, "ko": 0.4}}
## what it does: when (s, or parts of the whole), how it holds itself then (from the row before, or "on" a pose), and 1 where it comes there hard
const ACTS := {
	# the film: both fists swung out wide, and in together on the breast, four times, two and a half a second, the mouth wide open all along
	"beat": [
		[0.00, {"on": "stand"}],
		[0.20, {"pit": -24, "lo": -4, "y": -0.05, "z": -0.05, "hp": -4, "jaw": 12, "lip": 0.6, "brow": -1.0, "arm": [2, 0.40, -0.66, 0.30, 0.8, 0.1, -0.6, -10, 0, 0.6]}],
		[0.41, {"on": "up", "hp": -40, "jaw": 34, "lip": 1.0, "brow": -1.0, "lid": 0.35, "tong": 0.4, "arm": [2, 0.38, 0.05, 0.20, 0.75, -0.65, -0.10, -14, 0, 1]}],
		[0.52, {"pit": -42, "hp": -46, "jaw": 38, "arm": [1, 0.168, 0.795, 0.740, 0.90, 0.05, -0.36, -16, 0, 1]}, 1],
		[0.68, {"pit": -44, "hp": -50, "jaw": 40, "arm": [1, 0.37, 0.745, 0.790, 0.85, 0.00, -0.50, -16, 0, 1]}],
		[0.84, {"pit": -42, "hp": -49, "arm": [1, 0.168, 0.795, 0.740, 0.90, 0.05, -0.36, -16, 0, 1]}, 1],
		[1.00, {"pit": -44, "hp": -52, "arm": [1, 0.39, 0.745, 0.790, 0.85, 0.00, -0.50, -16, 0, 1]}],
		[1.16, {"pit": -42, "hp": -50, "jaw": 41, "arm": [1, 0.168, 0.795, 0.740, 0.90, 0.05, -0.36, -16, 0, 1]}, 1],
		[1.32, {"pit": -44, "hp": -50, "arm": [1, 0.40, 0.745, 0.790, 0.85, 0.00, -0.50, -16, 0, 1]}],
		[1.48, {"pit": -41, "hp": -36, "jaw": 38, "arm": [1, 0.168, 0.795, 0.740, 0.90, 0.05, -0.36, -16, 0, 1]}, 1],
		[1.62, {"pit": -36, "hp": -12, "jaw": 26, "arm": [2, 0.12, -0.46, 0.44, 0.9, 0.0, -0.4, 0, 0, 0.9]}],
		[1.80, {"on": "stand", "pit": -20, "y": -0.04, "z": -0.02, "hp": 4, "jaw": 14, "lip": 0.8, "brow": -1.0, "arm": [2, 0.20, -0.76, 0.46, 0.8, 0.1, -0.6, -6, 0, 0.3, 0.8]}]],
	# up on its hind legs, its arms thrown wide, and all the breath it has
	"roar": [
		[0.00, {"on": "stand"}],
		[0.15, {"pit": -20, "lo": -4, "y": -0.06, "z": -0.05, "hp": 2, "jaw": 12, "lip": 0.6, "brow": -1.0, "arm": [2, 0.36, -0.72, 0.36, 0.8, 0.1, -0.6, -10, 0, 0.3]}],
		[0.34, {"on": "up", "hp": -34, "jaw": 38, "lip": 1.0, "brow": -1.0, "lid": 0.25, "tong": 0.5, "arm": [2, 0.78, 0.06, 0.26, 0.4, -0.9, -0.3, -20, -20, -0.25]}],
		[0.62, {"pit": -47, "hp": -50, "jaw": 42, "arm": [2, 0.84, 0.20, 0.24, 0.4, -0.9, -0.3, -26, -20, -0.35]}],
		[1.00, {"pit": -44, "hp": -42, "jaw": 40, "arm": [2, 0.80, 0.08, 0.34, 0.4, -0.9, -0.3, -20, -20, -0.2]}],
		[1.20, {"pit": -34, "hp": -8, "jaw": 24, "arm": [2, 0.46, -0.44, 0.48, 0.8, -0.2, -0.5, -10, 0, 0.2]}],
		[1.40, {"on": "stand", "pit": -14, "y": -0.05, "hp": 5, "jaw": 12, "lip": 0.8, "brow": -1.0, "arm": [2, 0.18, -0.84, 0.40, 0.8, 0.1, -0.6, -4, 0, 0.1, 0.6]}]],
	# a round blow of its left fist (its right's the same in the mirror), its other hand on the ground: drawn back, out round and in, at half its time
	"punch": [
		[0.00, {"on": "stand", "pit": -7, "y": -0.03, "hp": 6, "jaw": 14, "lip": 1.0, "brow": -1.0, "l": [2, 0.24, -0.80, 0.34, 0.8, 0.1, -0.6, 0, 0, 0.7, 0.4]}],
		[0.18, {"pit": -14, "tw": 18, "yaw": 4, "z": -0.03, "l": [2, 0.62, -0.18, 0.0, 0.5, 0.2, -0.9, 0, 0, 1]}],
		[0.36, {"pit": -18, "tw": 32, "yaw": 8, "rol": -3, "z": -0.06, "jaw": 24, "l": [2, 0.70, 0.12, -0.30, 0.5, 0.3, -0.9, 0, 0, 1]}],
		[0.44, {"pit": -14, "tw": 8, "yaw": 0, "z": 0.05, "jaw": 32, "l": [2, 0.80, -0.02, 0.44, 0.7, 0.3, -0.6, -10, 0, 1]}],
		[0.50, {"pit": -8, "tw": -24, "yaw": -8, "rol": 3, "z": 0.17, "y": -0.06, "jaw": 36, "l": [2, -0.06, -0.18, 0.98, 0.8, 0.2, -0.3, -14, 0, 1]}, 1],
		[0.64, {"pit": -7, "tw": -36, "yaw": -10, "rol": 4, "z": 0.16, "jaw": 28, "l": [2, -0.44, -0.34, 0.72, 0.8, 0.2, -0.1, -4, 0, 1]}],
		[0.82, {"pit": -6, "tw": -14, "yaw": -4, "rol": 1, "z": 0.09, "jaw": 18, "l": [2, 0.02, -0.70, 0.52, 0.8, 0.1, -0.4, 0, 0, 0.7, 0.9]}],
		[1.00, {"pit": -5, "tw": 0, "yaw": 0, "rol": 0, "z": 0.04, "l": [2, 0.18, -0.86, 0.40, 0.8, 0.1, -0.6, 0, 0, 0.3, 0.3]}]],
	# low before a charge: its weight sinks back over its hind feet, its teeth bared, its eyes on you
	"windup": [
		[0.0, {"on": "angry"}],
		[0.5, {"pit": 5, "y": -0.13, "z": -0.09, "nk": 8, "hp": 6, "jaw": 13, "lip": 1.0, "ko": 0.25}],
		[1.0, {"pit": 3, "y": -0.18, "z": -0.15, "nk": 10, "hp": 4, "jaw": 20, "ko": 0.35}]],
	# gathered for the leap
	"crouch": [
		[0.0, {"on": "angry"}],
		[0.55, {"pit": -4, "y": -0.27, "z": -0.12, "nk": 2, "hp": -10, "jaw": 12, "lip": 0.8, "ko": 0.6}],
		[1.0, {"pit": -12, "y": -0.33, "z": -0.08, "nk": 0, "hp": -18, "jaw": 20, "ko": 0.65, "arm": [2, 0.20, -0.62, 0.40, 0.8, 0.1, -0.6, 0, 0, 0.4, 0.4]}]],
	# up over you: thrown open off the ground, its legs drawn up, both fists over its head, and down with them
	"air": [
		[0.00, {"on": "up", "pit": -34, "y": 0.03, "hp": -20, "jaw": 24, "lip": 1.0, "brow": -1.0, "arm": [2, 0.26, 0.20, 0.72, 0.8, -0.5, -0.1, -10, 0, 0.8], "legs": [1, 0.06, -0.80, -0.16], "fp": 26, "ko": 0.2}],
		[0.07, {"pit": -56, "hp": -30, "jaw": 34, "arm": [2, 0.18, 0.88, 0.30, 0.9, -0.2, -0.1, -14, 0, 1], "legs": [1, 0.05, -0.80, -0.28], "fp": 46}],
		[0.26, {"pit": -48, "hp": -8, "jaw": 40, "tong": 0.5, "arm": [2, -0.17, 0.80, 0.34, 0.9, 0.1, 0.0, -14, 0, 1], "legs": [1, 0.13, -0.46, 0.06], "fp": 20, "ko": 0.6}],
		[0.54, {"pit": -40, "hp": 10, "jaw": 42, "arm": [2, -0.17, 0.86, 0.06, 0.9, 0.2, 0.2, -20, 0, 1], "legs": [1, 0.13, -0.42, 0.14], "ko": 0.7}],
		[0.68, {"pit": -38, "hp": 22, "arm": [2, -0.17, 0.85, 0.16, 0.9, 0.2, 0.2, -20, 0, 1], "legs": [1, 0.12, -0.46, 0.18]}],
		[0.88, {"pit": -18, "hp": 26, "arm": [2, -0.17, 0.12, 0.92, 0.9, 0.2, -0.1, -14, 0, 1], "legs": [1, 0.10, -0.60, 0.16], "fp": 8}],
		[1.00, {"on": "stand", "pit": 2, "y": -0.14, "hp": 16, "jaw": 40, "lip": 1.0, "brow": -1.0, "arm": [2, -0.15, -0.60, 0.62, 0.9, 0.2, -0.3, -10, 0, 1], "legs": [1, 0.10, -0.66, 0.12], "ko": 0.6}, 1]],
	"land": [
		[0.00, {"on": "stand", "pit": 6, "y": -0.24, "z": 0.02, "nk": 6, "hp": 12, "jaw": 38, "lip": 1.0, "brow": -1.0, "ko": 0.65, "arm": [0, 0, 0, 0, 0, 0, 0, 0, 0, 1]}],
		[0.09, {"pit": 14, "y": -0.40, "nk": 12, "hp": 16}],
		[0.30, {"pit": 8, "y": -0.26, "nk": 6, "hp": 6, "jaw": 28}],
		[0.60, {"pit": 0, "y": -0.05, "z": 0.0, "nk": 3, "hp": 4, "jaw": 12, "ko": 0.1, "arm": [0, 0, 0, 0, 0, 0, 0, 0, 0, 0.3]}]],
	# its legs go from under it, and it lies (what is over on its side is laid in Rig.fall)
	"die": [
		[0.0, {"on": "flinch", "jaw": 26}],
		[0.24, {"pit": 10, "y": -0.26, "nk": 16, "hp": 22, "jaw": 20, "lid": 0.6, "brow": 0.2, "ko": 0.4}],
		[0.70, {"pit": 3, "lo": 5, "ba": 6, "ch": 4, "y": -0.30, "nk": 12, "hp": 10, "jaw": 12, "lid": 0.8, "lip": 0.0, "tong": 0.5}],
		[1.40, {"lo": 6, "ba": 7, "ch": 5, "jaw": 9, "lid": 0.95}]]}
const BLOWS := [0.52, 0.84, 1.16, 1.48]   # when both fists meet on its breast (beat)
## how quickly it goes from what it was at into each (what is left of the old settles as a spring that never swings: 1 / s)
const INTO := {"beat": 13.0, "roar": 13.0, "punch": 17.0, "windup": 15.0, "crouch": 13.0, "air": 24.0, "land": 36.0, "drop": 9.0, "flinch": 16.0, "run": 9.0, "charge": 11.0, "stride": 8.0, "walk": 6.0, "sit": 4.2, "winded": 6.0, "dazed": 10.0, "angry": 7.0, "stand": 5.5, "calm": 3.0, "alert": 5.0, "die": 11.0}
## springs (each a push that settles): the trunk's nod, roll, up, on and turn; the head's nod and turn; the belly; the hair's: aside, up, on
const SK := [115.0, 105.0, 200.0, 115.0, 105.0, 165.0, 140.0, 190.0, 80.0, 100.0, 80.0]
const SD := [12.5, 11.0, 16.0, 13.5, 12.5, 14.0, 12.0, 8.0, 6.5, 7.5, 6.5]
const S_NOD := 0; const S_ROLL := 1; const S_UP := 2; const S_ON := 3; const S_TURN := 4; const S_HEAD := 5; const S_HYAW := 6; const S_BELLY := 7; const S_MX := 8; const S_MY := 9; const S_MZ := 10

## its flesh, for a shot's line to meet (Animals' balls are the fight's; this only says where on the hide the wound shows and the
## blood leaves it): the bone, the two ends at rest and how thick
const FLESH := [[PELVIS, Vector3(0, 0.93, -0.42), Vector3(0, 0.95, -0.22), 0.27], [LOIN, Vector3(0, 0.92, -0.2), Vector3(0, 0.92, 0.0), 0.29], [BACK, Vector3(0, 0.93, 0.08), Vector3(0, 0.98, 0.28), 0.32], [CHEST, Vector3(0, 1.03, 0.36), Vector3(0, 1.12, 0.58), 0.30],
	[NECK1, Vector3(0, 1.28, 0.60), Vector3(0, 1.34, 0.72), 0.21], [HEAD, Vector3(0, 1.44, 0.84), Vector3(0, 1.22, 1.0), 0.155], [JAW, Vector3(0, 1.12, 0.96), Vector3(0, 1.11, 1.04), 0.075],
	[SCAP, Vector3(0.18, 1.22, 0.46), Vector3(0.32, 1.16, 0.60), 0.16], [HUM, Vector3(0.34, 1.08, 0.60), Vector3(0.48, 0.72, 0.68), 0.115], [FORE, Vector3(0.50, 0.62, 0.70), Vector3(0.49, 0.29, 0.88), 0.09], [HAND, Vector3(0.488, 0.20, 0.93), Vector3(0.486, 0.05, 0.98), 0.065],
	[THIGH, Vector3(0.18, 0.82, -0.34), Vector3(0.24, 0.52, -0.26), 0.16], [SHANK, Vector3(0.255, 0.44, -0.26), Vector3(0.268, 0.16, -0.49), 0.085], [FOOT, Vector3(0.26, 0.06, -0.54), Vector3(0.36, 0.04, -0.36), 0.05]]
## the points of it that meet the ground first as it rolls over: a bone and where on its left
const RIBS := [[CHEST, Vector3(0.345, 1.05, 0.45)], [BACK, Vector3(0.345, 0.95, 0.20)], [PELVIS, Vector3(0.31, 0.85, -0.36)], [HEAD, Vector3(0.165, 1.33, 0.86)], [SCAP, Vector3(0.40, 1.16, 0.60)]]
const VOICE := {"roar": [1.28, 1.68], "beat": [1.60, 1.70]}   # (s) how long it has breath for each: the others, the giant
const LIE := [Vector3(0.12, 0.040, 0.78), Vector3(0.24, 0.042, 0.96), Vector3(0.30, 0.10, -0.60), Vector3(0.38, 0.068, -0.44)]   # where its hands and feet come to lie (to the side its belly is on): the upper hand, the lower one; the ankles likewise

static var _meshes: Array = []; static var _hair: Array = []
static var _shader: Shader = null; static var _fur: Shader = null; static var _ground: Shader = null; static var _patch: PlaneMesh = null
static var _made := 0
static var _lp := PackedVector3Array()        # each joint from its parent's, at rest
static var _pose := {}                        # POSES, each a row of NP numbers (radians)
static var _act := {}                         # ACTS: [when, the rows, how each comes in, how it goes on]
static var _len := PackedVector2Array(); static var _f1: Array[Basis] = []; static var _f2: Array[Basis] = []; static var _way: Array[Vector3] = []   # each limb (the arms, the legs): how long its two bones are, how they lie at rest, which way its elbow or knee points
static var _step_at := 0.0                    # when a hand or a foot was last heard

## the three meshes of the body, near to far; and of its hair
static func meshes() -> Array:
	if _meshes.is_empty():
		for i in 3: _meshes.push_back(load("res://art/gorilla/gorilla_%d.res" % i))
	return _meshes
static func hairs() -> Array:
	if _hair.is_empty():
		for i in 3: _hair.push_back(load("res://art/gorilla/hair_%d.res" % i))
	return _hair

static func _ready_made() -> void:
	if not _lp.is_empty(): return
	for b in NB: _lp.push_back(REST[b] if PARENT[b] < 0 else (REST[b] as Vector3) - (REST[PARENT[b]] as Vector3))
	for q: int in [HUM, HUM + RIGHT, THIGH, THIGH + RIGHT]:
		var S: Vector3 = REST[q]; var E: Vector3 = REST[q + 2]; var W: Vector3 = REST[q + 4]; var n := (W - S).normalized(); var p := (E - S) - n * (E - S).dot(n); var h := n.cross(p.normalized()); var n1 := (E - S).normalized(); var n2 := (W - E).normalized()
		_len.push_back(Vector2((E - S).length(), (W - E).length())); _f1.push_back(Basis(n1, h.cross(n1), h).transposed()); _f2.push_back(Basis(n2, h.cross(n2), h).transposed()); _way.push_back(p.normalized())
	for k: String in POSES: _pose[k] = _row(_none(), POSES[k])
	for k: String in ACTS: _act[k] = _score(ACTS[k])
	_act["punch_r"] = _mirrored(_act.punch)
static func _none() -> PackedFloat32Array:
	var o := PackedFloat32Array(); o.resize(NP)
	for j in 2: _arm_in(o, j, [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]); var h: Vector3 = (REST[FOOT] as Vector3) - (REST[THIGH] as Vector3); o[LX + 3 * j] = h.x * (1.0 - 2.0 * j); o[LX + 3 * j + 1] = h.y; o[LX + 3 * j + 2] = h.z
	return o
## a row of numbers from what a pose says, over the row before it
static func _row(was: PackedFloat32Array, d: Dictionary) -> PackedFloat32Array:
	var o := was.duplicate()
	if d.has("on"): o = (_pose[d.on] as PackedFloat32Array).duplicate() if _pose.has(d.on) else _row(_none(), POSES[d.on])
	for k: String in WHERE: if d.has(k): var i: int = WHERE[k]; o[i] = deg_to_rad(float(d[k])) if i in DEG else float(d[k])
	if d.has("arm"): _arm_in(o, 0, d.arm); _arm_in(o, 1, d.arm)
	if d.has("l"): _arm_in(o, 0, d.l)
	if d.has("r"): _arm_in(o, 1, d.r)
	if d.has("legs"):
		var q: Array = d.legs; o[LG] = q[0]; var v := Basis(Vector3.RIGHT, -o[PIT]) * Vector3(q[1], q[2], q[3])
		for j in 2: o[LX + 3 * j] = v.x * (1.0 - 2.0 * j); o[LX + 3 * j + 1] = v.y; o[LX + 3 * j + 2] = v.z
	return o
static func _arm_in(o: PackedFloat32Array, j: int, q: Array) -> void:
	var b := ARM + PER * j; var s := 1.0 - 2.0 * j; var at: Vector3 = REST[HAND]; var el := _way[0] if not _way.is_empty() else Vector3(0.77, 0, -0.64)
	if q[0] == 1: at = Vector3(q[1], q[2], q[3]); el = Vector3(q[4], q[5], q[6])
	elif q[0] == 2: var T := Basis(Vector3.RIGHT, -(o[PIT] + o[LO] + o[BA] + o[CH])); at = (REST[HUM] as Vector3) + T * Vector3(q[1], q[2], q[3]); el = T * Vector3(q[4], q[5], q[6])
	el = el.normalized(); o[b] = 0.0 if q[0] == 0 else (float(q[10]) if q.size() > 10 else 1.0)
	o[b + 1] = at.x * s; o[b + 2] = at.y; o[b + 3] = at.z; o[b + 4] = el.x * s; o[b + 5] = el.y; o[b + 6] = el.z; o[b + 7] = deg_to_rad(float(q[7])); o[b + 8] = deg_to_rad(float(q[8])) * s; o[b + 9] = q[9]
## an act's rows with how each number comes to each of them and goes on from it: smoothly, at rest where it turns back; into a hard one ever faster, and stopped there
static func _score(l: Array) -> Array:
	var T := PackedFloat32Array(); var R := []; var I := []; var O := []; var was := _none()
	for q: Array in l: was = _row(was, q[1]); T.push_back(q[0]); R.push_back(was)
	for k in l.size():
		var a := PackedFloat32Array(); a.resize(NP); var b := a.duplicate(); var hard: bool = (l[k] as Array).size() > 2
		for i in NP:
			var d0: float = (R[k][i] - R[k - 1][i]) / (T[k] - T[k - 1]) if k > 0 else 0.0; var d1: float = (R[k + 1][i] - R[k][i]) / (T[k + 1] - T[k]) if k < l.size() - 1 else 0.0
			var m := 0.0 if d0 * d1 <= 0.0 else 2.0 * d0 * d1 / (d0 + d1)
			a[i] = 2.0 * d0 if hard else m; b[i] = 0.0 if hard else m
		I.push_back(a); O.push_back(b)
	return [T, R, I, O]
static func _mirrored(q: Array) -> Array:
	var o := [q[0]]
	for part in [q[1], q[2], q[3]]: o.push_back((part as Array).map(func(r: PackedFloat32Array) -> PackedFloat32Array: return mirror(r)))
	return o
static func mirror(r: PackedFloat32Array) -> PackedFloat32Array:
	var o := r.duplicate()
	for i: int in [ROL, YAW, DX, TW, HY, HR]: o[i] = -r[i]
	for j in 2:
		for i in PER: o[ARM + PER * j + i] = r[ARM + PER * (1 - j) + i] * (-1.0 if i in [1, 4, 8] else 1.0)
		for i in 3: o[LX + 3 * j + i] = r[LX + 3 * (1 - j) + i] * (-1.0 if i == 0 else 1.0)
	return o
## an act at a moment of it
static func act_at(q: Array, t: float) -> PackedFloat32Array:
	var T: PackedFloat32Array = q[0]; var n := T.size(); var k := 0
	if t >= T[n - 1]: return (q[1][n - 1] as PackedFloat32Array).duplicate()
	while k < n - 2 and T[k + 1] < t: k += 1
	var h := T[k + 1] - T[k]; var u := clampf((t - T[k]) / h, 0.0, 1.0); var u2 := u * u; var u3 := u2 * u; var a := 2.0 * u3 - 3.0 * u2 + 1.0; var b := (u3 - 2.0 * u2 + u) * h; var c := 3.0 * u2 - 2.0 * u3; var d := (u3 - u2) * h
	var o := PackedFloat32Array(); o.resize(NP); var p: PackedFloat32Array = q[1][k]; var r: PackedFloat32Array = q[1][k + 1]; var m: PackedFloat32Array = q[3][k]; var w: PackedFloat32Array = q[2][k + 1]
	for i in NP: o[i] = p[i] * a + m[i] * b + r[i] * c + w[i] * d
	return o

# =====================================================================================================================
# the shaders
# =====================================================================================================================
static func shader() -> Shader:
	if _shader == null: _shader = Shader.new(); _shader.code = BODY_SHADER % [ZebraArt.SKIN_GLSL.replace("bones[144]", "bones[213]"), Gfx.ALBEDO_GLSL, Blood.WOUND_GLSL, SADDLE_GLSL]
	return _shader
static func fur() -> Shader:
	if _fur == null: _fur = Shader.new(); _fur.code = HAIR_SHADER % [ZebraArt.SKIN_GLSL.replace("bones[144]", "bones[213]"), Gfx.ALBEDO_GLSL, SADDLE_GLSL]
	return _fur

## its silver back: how far a point of it lies in the saddle (from behind the shoulders to the hips). The photographs' is the
## giant's; a younger one's is as much darker as it is less a silverback
const SADDLE_GLSL := """
uniform float silver = 1.0;
vec3 aged(vec3 c, vec3 p) { float k = smoothstep(0.62, 0.86, p.y) * smoothstep(0.60, 0.34, p.z); return c * mix(1.0, mix(0.34, 1.0, silver), k); }
"""

const BODY_SHADER := """
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
stencil_mode write, compare_always, 5;   // (MoonShadow.FUR: it takes the stage's shadows, not the occlusion)
uniform sampler2D coat_tex : filter_linear_mipmap_anisotropic, repeat_disable;   // the coat and the bare skin, from the photographs, their light taken out; in its corners the eye, the mouth, the teeth, the nails
uniform sampler2D bump_tex : filter_linear_mipmap_anisotropic, repeat_disable;   // how the hide leans, its fine folds with it (r, g), and the shade between its limbs (b)
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec3 tint = vec3(1.0);
uniform vec3 seed = vec3(0.0);     // (its own dust)
uniform float dust = 0.3;
uniform float breath = 0.0;        // its ribs, out (m)
uniform float flash = 0.0;         // a hit's warm glow
varying vec3 rp;
varying vec3 rn;
%s
%s
%s
%s
vec3 lin(vec3 s) { return mix(s / 12.92, pow((s + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), s)); }
void vertex() {
	rp = VERTEX; rn = NORMAL;
	float bw = dot(cross(NORMAL, TANGENT), BINORMAL) < 0.0 ? -1.0 : 1.0;
	vec3 p = VERTEX; vec3 n = NORMAL; vec3 t = TANGENT;
	if (COLOR.r < 0.1) p += n * (breath * smoothstep(0.56, 0.74, p.y) * smoothstep(1.3, 1.1, p.y) * smoothstep(-0.4, -0.05, p.z) * smoothstep(0.66, 0.4, p.z) * smoothstep(0.42, 0.34, abs(p.x)));
	skin(CUSTOM0, CUSTOM1, p, n, t);
	VERTEX = p; NORMAL = n; TANGENT = t; BINORMAL = cross(n, t) * bw;
}
void fragment() {
	vec3 base = lin(texture(coat_tex, UV, -0.4).rgb); float rough = 0.8; float spec = 0.3; float shade = 1.0; vec3 emis = vec3(0.0); float kind = COLOR.r;
	if (kind < 0.3) {   // the hide under its hair, its bare skin (g 0) and how that shines (b); the lids; the inside of the mouth, darker the deeper (a)
		vec3 k = texture(bump_tex, UV).rgb; float fz = COLOR.g; float wet = COLOR.b; float deep = COLOR.a;
		if (kind < 0.1) { vec2 s = k.rg * 2.0 - 1.0; s /= sqrt(max(1.0 - dot(s, s), 0.06)); NORMAL = normalize(NORMAL - TANGENT * s.x - BINORMAL * s.y); shade = k.b; }
		vec4 nz = texture(noise_tex, vec2(rp.z + rp.x * 0.6, rp.y - rp.x * 0.45) * 0.5 + seed.xy); float fine = texture(noise_tex, vec2(rp.z * 1.4 + rp.x * 3.0, rp.y * 9.0 - rp.z * 2.0) * 2.4).r - 0.5; float pore = texture(noise_tex, vec2(rp.z + rp.x, rp.y - rp.z * 0.4) * 9.0).g - 0.5;
		float in_ = smoothstep(0.18, 0.4, deep);
		base = aged(base * tint * mix(mix(0.46, 0.95, in_), 1.0 + 0.16 * fine, fz), rp);   // (black leather, bare: the photographs show it in a white room; inside the mouth flesh)
		float d = (smoothstep(0.55, 0.02, rp.y + (nz.g - 0.5) * 0.4) * 0.45 + smoothstep(0.52, 0.8, nz.b) * 0.22) * dust * (1.0 - deep);   // the ground's dust: up its legs and its arms, and where it has lain
		base = mix(base, vec3(0.34, 0.24, 0.145) * (0.35 + 0.65 * dot(base, vec3(0.3, 0.59, 0.11))), d * mix(0.6, 1.0, fz));
		base *= (0.6 + 0.4 * shade) * mix(1.0, 0.34, smoothstep(0.3, 1.0, deep)); float rim = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
		base *= 1.0 + 0.4 * rim * rim * fz;   // (seen along it, the short hair stands in the light)
		rough = mix(mix(mix(0.74, 0.5, wet) + 0.16 * pore, 0.42, in_), 0.85, fz); spec = mix(mix(mix(0.25, 0.32, wet), 0.42, in_), 0.22, fz); BACKLIGHT = base * 0.1 * fz;
		wounds(rp, rn, fine * 2.0, nz, base, rough, spec);
	} else if (kind < 0.5) { rough = 0.3; spec = 0.45; base *= vec3(0.74, 0.66, 0.66) * mix(1.0, 0.3, COLOR.a); }   // wet: the gums, the tongue
	else if (kind < 0.9) { rough = 0.38; spec = 0.42; base *= vec3(0.86, 0.82, 0.76); }   // the teeth, the nails
	else {   // the eyes: the picture's iris, the wet over it
		rough = 0.05; spec = 0.6;
		vec3 up = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz; vec3 rf = reflect(-VIEW, NORMAL);
		emis = vec3(0.5, 0.58, 0.68) * (0.03 + 0.5 * pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 5.0)) * smoothstep(0.25, 0.8, dot(rf, up));   // (the light above it, in the wet)
	}
	emis += vec3(0.319, 0.1, 0.033) * flash;
	ALBEDO = albedo_of(base); ROUGHNESS = clamp(rough, 0.05, 1.0); SPECULAR = spec; AO = shade; AO_LIGHT_AFFECT = 0.35; EMISSION = albedo_of(emis);
}
"""

## its hair: each tuft wears the photograph where it grows (UV) and is cut out by a picture of strands (UV2: red how far it covers, green
## how light each strand is). A corner's colour: how light its tuft, how far from the roots (dark down there), how far along the
## hair (0.095 m is 1: what hangs and what moves)
const HAIR_SHADER := """
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx, alpha_to_coverage;
stencil_mode write, compare_always, 5;
uniform sampler2D coat_tex : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D strands_tex : filter_linear_mipmap, repeat_disable;
uniform vec3 tint = vec3(1.0);
uniform float dust = 0.3;
uniform vec4 sway = vec4(0.0);     // what has moved it: aside, up, on (m); the clock
uniform vec4 stir = vec4(0.0);     // the air in it: aside, back (m), how quick; a shiver (m)
uniform vec3 arm_l = vec3(0.0);    // what each arm's long hair lags behind it as it swings (m)
uniform vec3 arm_r = vec3(0.0);
uniform float flash = 0.0;
uniform int hurt = 0;              // its wounds, as the hide's (Blood.WOUND_GLSL)
uniform vec4 wpos[6];
uniform vec4 wdir[6];
varying vec3 rp;
%s
%s
%s
vec3 lin(vec3 s) { return mix(s / 12.92, pow((s + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), s)); }
void vertex() {
	rp = VERTEX; vec3 p = VERTEX; vec3 n = NORMAL; vec3 hang = vec3(0.0, -1.0, 0.0); float h = COLOR.b * COLOR.b; float w = sway.w * stir.z;
	skin(CUSTOM0, CUSTOM1, p, n, hang);
	float arm = smoothstep(0.27, 0.36, abs(rp.x)) * smoothstep(1.22, 1.08, rp.y); float lp = COLOR.b * 0.095;
	vec3 q = (vec3(0.0, -1.0, 0.0) - hang) * lp * mix(0.22, 0.62, arm);   // what hung down at rest hangs down still, whichever way the arm it grows on is turned
	q += (sway.xyz + mix(vec3(0.0), rp.x > 0.0 ? arm_l : arm_r, arm) + vec3(stir.x * sin(w + rp.z * 6.0 + rp.y * 3.0) + 0.4 * stir.x * sin(w * 2.3 + rp.z * 17.0), 0.3 * stir.x * sin(w * 1.4 + rp.x * 9.0), -stir.y * (0.8 + 0.4 * sin(w * 1.7 + rp.y * 8.0)))
		+ stir.w * vec3(sin(sway.w * 71.0 + rp.y * 40.0), sin(sway.w * 83.0 + rp.z * 37.0), 0.0)) * h;
	float lies = 0.35 * lp; float into = dot(q, n); q -= n * min(into + lies, 0.0);   // (but never into it)
	VERTEX = p + q; NORMAL = n;
}
void fragment() {
	vec2 k = texture(strands_tex, UV2).rg; vec2 px = UV2 * vec2(1024.0, 512.0); float lv = log2(max(max(length(dFdx(px)), length(dFdy(px))), 1e-4));
	float L = k.g; float cut = mix(0.40, 0.30, clamp(lv * 0.4, 0.0, 1.0));   // (further off the picture's smaller copies thin the strands out: a little more of what is left counts)
	ALPHA = k.r; ALPHA_SCISSOR_THRESHOLD = cut * 0.5; ALPHA_ANTIALIASING_EDGE = cut * 0.5; ALPHA_TEXTURE_COORDINATE = px;   // (a strand's edge covers part of a pixel: the smoothing of edges shows that part)
	vec3 base = aged(lin(texture(coat_tex, UV, -0.4).rgb) * tint, rp); float root = COLOR.g;
	base *= (0.32 + 1.36 * L) * (0.76 + 0.48 * COLOR.r) * mix(0.72, 1.06, smoothstep(0.0, 0.6, root)); base += vec3(0.0055, 0.0050, 0.0045) * (0.3 + 1.4 * L);   // (even its blackest hair has a sheen)
	base = mix(base, vec3(0.22, 0.155, 0.095) * (0.3 + L), dust * 0.28 * smoothstep(0.6, 0.05, rp.y) * root);
	float rough = 0.58; float spec = 0.24;
	for (int i = 0; i < hurt; i++) {   // (soaked round a wound, and down from it)
		vec3 d = rp - wpos[i].xyz; float al = dot(d, wdir[i].xyz); if (abs(al) > 0.24) continue;
		vec3 off = d - wdir[i].xyz * al; float age = min(wdir[i].w, 4.0) / 4.0; float R = wpos[i].w * (0.9 + 0.7 * age); float x = length(vec2(off.x, off.z));
		float soak = max(1.0 - smoothstep(R * 0.45, R * 1.2, length(off) + (L - 0.5) * 0.03), (1.0 - smoothstep(R * 0.35, R * 0.8, x + (L - 0.5) * 0.03)) * smoothstep(0.0, 0.02, -off.y) * smoothstep(R * (1.5 + 6.0 * age), R * (0.8 + 3.0 * age), -off.y));
		base = mix(base, vec3(0.095, 0.0042, 0.003) * (0.35 + 0.9 * L), soak * 0.9); rough = mix(rough, 0.4, soak);
	}
	if (!FRONT_FACING) NORMAL = -NORMAL;   // (a tuft has the light of the mass it lies on, on both its sides)
	vec3 way = dFdx(VERTEX) * dFdy(UV2.x) - dFdy(VERTEX) * dFdx(UV2.x); float l = length(way); if (l > 1e-9) NORMAL = normalize(NORMAL + way / l * (L - 0.5) * 0.45);   // (each strand turned a little along its own way: the light breaks up along the hair)
	float rim = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0); base *= 1.0 + 0.45 * rim * rim;
	ALBEDO = albedo_of(base); ROUGHNESS = rough; SPECULAR = spec; BACKLIGHT = base * 0.3; AO = 0.65 + 0.35 * clamp(root * 2.0, 0.0, 1.0); AO_LIGHT_AFFECT = 0.2;
	EMISSION = albedo_of(vec3(0.319, 0.1, 0.033) * flash);
}
"""

# =====================================================================================================================
# one gorilla
# =====================================================================================================================
## the body for a gorilla just built (Animals.kong_build). big: the giant, a silverback in his prime; lab: it stands on a clean floor (3, 3-2),
## not on the savanna's dust
static func make(e, parent: Node3D, fx_, lab: bool, big: bool) -> Rig:
	_ready_made()
	if fx_ != null: fx_.dust_ready()
	var r := Rig.new(); r.e = e; r.fx = fx_; r.lab = lab; r.big = big; _made += 1; r.rng.seed = 73009 + _made * 7919
	var rg := r.rng; r.size = 1.0 if big else rg.randf_range(0.93, 1.03)
	r.hull = Node3D.new(); r.hull.name = "Gorilla"; r.hull.position = Vector3(0, 0, OFF); r.hull.scale = Vector3.ONE * r.size; parent.add_child(r.hull)
	var room := AABB(Vector3(-2.2, -1.0, -2.0), Vector3(4.4, 3.8, 4.2))   # (what the bones can reach, its arms over its head, lying on its side too)
	var tone := rg.randf_range(0.86, 0.98) if lab else rg.randf_range(0.95, 1.08); var warm_ := rg.randf_range(-0.03, 0.04); var hue := Vector3(tone * (1.0 + warm_), tone, tone * (1.0 - warm_ * 1.5))
	var old := 1.0 if big else (rg.randf_range(0.55, 0.9) if rg.randf() < 0.35 else rg.randf_range(0.0, 0.35)); var dirt := rg.randf_range(0.0, 0.1) if lab else rg.randf_range(0.2, 0.65)
	r.mat = ShaderMaterial.new(); r.mat.shader = shader(); r.hmat = ShaderMaterial.new(); r.hmat.shader = fur(); var coat := Gfx.pic("res://art/gorilla/gorilla_coat.webp")
	r.mat.set_shader_parameter("bump_tex", Gfx.pic("res://art/gorilla/gorilla_bump.webp")); r.mat.set_shader_parameter("noise_tex", RaceArt.noise_tex()); r.mat.set_shader_parameter("seed", Vector3(rg.randf() * 10.0, rg.randf() * 10.0, rg.randf() * 10.0)); r.hmat.set_shader_parameter("strands_tex", load("res://art/gorilla/gorilla_strands.webp"))
	for m: ShaderMaterial in [r.mat, r.hmat]: m.set_shader_parameter("coat_tex", coat); m.set_shader_parameter("tint", hue); m.set_shader_parameter("silver", old); m.set_shader_parameter("dust", dirt)
	r.mi = _part("GorillaBody", meshes()[2], r.mat, room, r.hull); r.mi.set_meta("body", true); r.hair = _part("GorillaHair", hairs()[2], r.hmat, room, r.hull)
	# its shadow is cast from the coarser meshes, posed by the same bones (as the lion's)
	r.stand = _part("GorillaShade", meshes()[2], r.mat, room, r.hull); r.stand2 = _part("GorillaHairShade", hairs()[2], r.hmat, room, r.hull); r.stand.visible = false; r.stand2.visible = false
	for q: MeshInstance3D in [r.mi, r.hair]: q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if Gfx.fplus else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	for q: MeshInstance3D in [r.stand, r.stand2]: q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if Gfx.fplus else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if _ground == null:
		_ground = Shader.new(); _ground.code = RhinoArt.GROUND_SHADER.replace("0.52 + 0.3 * at[0].w, 1.3", "0.44 + 0.3 * at[0].w, 0.78").replace("vec2(0.2, 0.235)", "vec2(0.15, 0.17)"); _patch = PlaneMesh.new(); _patch.size = Vector2(3.4, 5.4)
	r.under = _part("GorillaGround", _patch, null, AABB(), r.hull); r.under.position = Vector3(0, 0.02, 0); r.under.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	r.umat = ShaderMaterial.new(); r.umat.shader = _ground; r.umat.render_priority = -1; r.under.material_override = r.umat; r.under.visible = false
	r.setup(); r.mi.tree_exiting.connect(r.gone)
	return r
static func _part(n: String, m: Mesh, mt: Material, room: AABB, on: Node3D) -> MeshInstance3D:
	var o := MeshInstance3D.new(); o.name = n; o.mesh = m; o.material_override = mt; on.add_child(o)
	if room.has_volume(): o.custom_aabb = room
	return o

## each thing a gorilla is drawn with, too small to see, for a stage's first frames (Game's start, Fx.unseen, as RhinoArt.warm)
static func warm(r: Rig) -> Array:
	var shade := 1 << ((MoonShadow.CASTER if Gfx.fplus else Gfx.STAND_IN) - 1); var seen: int = r.mi.layers; var what := []
	for i in 3: what.append_array([[meshes()[i], r.mi, seen], [hairs()[i], r.hair, seen]])
	for i in [1, 2]: what.append_array([[meshes()[i], r.stand, shade], [hairs()[2], r.stand2, shade]])
	what.push_back([_patch, r.under, seen])
	if r.phone: what = what.filter(func(q: Array) -> bool: return q[0] != meshes()[0] and q[0] != hairs()[0] and q[1] != r.stand and q[1] != r.stand2)   # (a phone draws neither the finest nor a shadow)
	return RhinoArt.tiny(what)

class Rig:
	var e = null   # (its Enemies.Foe)
	var fx = null; var lab := false; var size := 1.0; var big := false   # (big: the giant)
	var hull: Node3D; var mi: MeshInstance3D; var hair: MeshInstance3D; var mat: ShaderMaterial; var hmat: ShaderMaterial; var stand: MeshInstance3D = null; var stand2: MeshInstance3D = null   # (stand: what casts its shadow)
	var under: MeshInstance3D = null; var umat: ShaderMaterial = null; var spots := PackedVector4Array([Vector4.ZERO, Vector4.ZERO, Vector4.ZERO, Vector4.ZERO, Vector4.ZERO])   # (the shade on the ground)
	var rng := RandomNumberGenerator.new()   # its own: how it looks never draws on the fights' numbers
	var lod := -1; var tick := 0; var shift := 0; var acc := 0.0; var clock := 0.0; var fresh := true   # (shift: not everyone further off is worked out in the same frame)
	var phone := false   # (drawn on a phone: Enemies.phone)
	# the bones
	var lp := GorillaArt._lp   # (each joint from its parent's, at rest)
	var g: Array[Transform3D] = []; var rows := PackedVector4Array()
	# how it goes: 0 the left hand, 1 the right; 2 the left foot, 3 the right
	var last := Vector3.ZERO; var last_yaw := 0.0; var pace := 0.0; var fwd := 0.0; var push := 0.0; var turn := 0.0; var ph := 0.0
	var print_at: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]; var print_yaw := PackedFloat32Array([0, 0, 0, 0]); var down := PackedFloat32Array([0, 0, 0, 0])   # (each one's print, and how long it has stood, of a stride)
	var air := PackedFloat32Array([0, 0, 0, 0]); var air0 := PackedFloat32Array([1, 1, 1, 1]); var from: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]; var from_l := PackedFloat32Array([0, 0, 0, 0])   # (what is left of its swing, of a stride; where it left the ground, and how far tipped)
	var foot: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]; var gap := PackedFloat32Array([0, 0, 0, 0])   # (the knuckles, the ball of each foot; how far its limb is short of it)
	var lean := PackedFloat32Array([0, 0, 0, 0]); var lax := PackedFloat32Array([0, 0, 0, 0])   # (how far it is tipped from how it stands, + up over its fingers or folded back; how loose its fingers and toes hang)
	var stance := PackedFloat32Array([0, 0, 0, 0]); var stance_t := 0.0; var sat := 0.0   # (standing: each a little before or behind its place; how far it has sat down)
	# what it is at: how it holds itself now and how fast that is changing; the pose or the act it goes to, how far on in it, and what is left of where it was
	var cur := PackedFloat32Array(); var cv := PackedFloat32Array(); var off := PackedFloat32Array(); var ofv := PackedFloat32Array(); var doing := ""; var at_u := 0.0; var idle := ""; var idle_t := 0.0; var aims := -1; var aim := Vector3.ZERO; var aim_k := 0.0; var stoop := 0.0; var aloft := 0.0; var high := 0.0   # (high: how far the ground is under it, off it in a leap)
	var loud := 0.0; var gape := 0.0; var snarl := 0.0; var snarl_t := 0.0; var call_t := -1.0; var call := ""; var voice_t := -1.0; var voice := 0.0; var was_hot := false; var was_mode := ""
	var look := 0.0; var nod_to := 0.0; var gaze := 0.0; var gaze_t := 0.0; var blink := -1.0; var next_blink := 1.0; var shook := 0.0; var wind := 0.0; var lungs := 0.0
	var sx := PackedFloat32Array(); var sv := PackedFloat32Array(); var hair_was := Vector3.ZERO; var hair_v := Vector3.ZERO; var hair_t := 0.0; var arm_was: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]; var lag: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
	# its wounds
	var wound := Blood.Wounds.new()
	# falling dead
	var fell := -1.0; var side := 1.0; var slide := Vector3.ZERO; var slid := 0.0; var thud := false; var struck := Vector3.ZERO; var sink_v := 0.0; var flop := 0.0; var set_at: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]
	var flash_on := false

	func gone() -> void: e = null
	func setup() -> void:
		rows.resize(NB * 3)
		for b in NB: g.push_back(Transform3D(Basis.IDENTITY, REST[b]))
		sx.resize(SK.size()); sv.resize(SK.size()); cur = (GorillaArt._pose.stand as PackedFloat32Array).duplicate(); cv.resize(NP); off.resize(NP); ofv.resize(NP); doing = "stand"
		clock = rng.randf() * 20.0; ph = rng.randf(); next_blink = rng.randf_range(0.5, 4.0)
		last = e.pos; last_yaw = e.yaw; _shuffle(0.05); _afresh(); _put(); _skin()

	## how far off it is: 0 close, 1, 2 far; and how finely it is drawn there (a phone never its finest mesh, as the lion's; nor the
	## lowest quality, 낮음: its hair is most of its triangles, and without the smoothing of edges the middle one looks the same)
	func band() -> int:
		var s: float = e.scale; var d: float = e.dist * e.lens * Gfx.seem; return 0 if d < NEAR_R * s else (1 if d < MID_R * s else 2)
	func want_lod() -> int: return maxi(band(), 1 if phone or Gfx.step == 0 else 0)
	func _meshed() -> void:
		var lw := want_lod()
		if lw != lod: lod = lw; mi.mesh = GorillaArt.meshes()[lod]; stand.mesh = GorillaArt.meshes()[1 if lod == 0 else 2]; hair.mesh = GorillaArt.hairs()[lod]

	## what casts its shadow: the stand-ins while it casts at all (Enemies.cast_shadow), its own body never (as the lion's)
	func shade() -> void:
		var on: bool = e.casts == 1 and tick > 1
		for q: MeshInstance3D in [mi, hair, under]:
			if q.get_layer_mask_value(MoonShadow.CASTER): q.set_layer_mask_value(MoonShadow.CASTER, false)
		var want := Gfx.stand_layers(on)
		for q: MeshInstance3D in [stand, stand2]:
			if q.layers != want: q.layers = want
			if q.visible != on: q.visible = on

	func glow(kind: String) -> void:
		var f := kind == "flash"
		if f != flash_on: flash_on = f; mat.set_shader_parameter("flash", 1.0 if f else 0.0); hmat.set_shader_parameter("flash", 0.55 if f else 0.0)

	## each frame it is drawn (Enemies.update): its mesh by distance, and its bones (every frame up close, every other further
	## off, every third far off; not while it is well behind you)
	func sync(dt: float, cam: Transform3D) -> void:
		tick += 1; acc += dt; clock += dt
		shade(); _meshed()
		if (tick + shift) % (band() + 1) != 0: return
		var to: Vector3 = (e.pos as Vector3) - cam.origin
		if to.dot(-cam.basis.z) < -4.0 * float(e.scale) and not fresh and loud < 0.05: return   # (behind you: it waits)
		fresh = false
		var real := acc; acc = 0.0; var st := minf(real, 0.1)
		_go(st, real); _mind(st, e.eyes(cam.origin)); _springs(st); _put(); _skin(); _shade_ground(0.0); _aged(st)   # (eyes: Foe.gaze)
	func _aged(dt: float) -> void:
		if not wound.aging: return
		wound.age(mat, dt); hmat.set_shader_parameter("wdir", wound.way)

	# ---- how it goes: the prints of its hands and feet, and those in the air ----
	## where one stands beside the middle at this pace: nearer the middle line the faster it goes; sat down, its feet before it and its knuckles before them
	func _under(i: int) -> Vector2:
		var mv := smoothstep(0.15, 1.2, pace); var k := smoothstep(2.0, 4.5, pace); var s := 1.0 if i % 2 == 0 else -1.0
		if i < 2: return Vector2(s * lerpf(lerpf(0.484 - 0.05 * mv, 0.37, k), 0.40, sat), lerpf(lerpf(lerpf(0.967 + stance[i], 0.80, mv), 0.89, k), 0.60 + 1.4 * stance[i], sat))
		return Vector2(s * lerpf(lerpf(0.3685 - 0.05 * mv, 0.30, k), 0.42, sat), lerpf(lerpf(-0.3715 + stance[i], -0.37, mv) + 0.06 * k, 0.06, sat))

	## a new stance: which hands and feet stand before the others, k metres
	func _shuffle(k: float) -> void:
		var s := 1.0 if stance[0] < stance[1] else -1.0
		stance[0] = s * k * rng.randf_range(0.5, 1.0) - 0.02; stance[1] = -s * k * rng.randf_range(0.6, 1.2) - 0.02
		var h := minf(k * 1.6, 0.14) * rng.randf_range(0.5, 1.0) * (1.0 if rng.randf() < 0.5 else -1.0); stance[2] = h; stance[3] = -h

	func _to_world(p: Vector3) -> Vector3:
		var es: float = e.scale; var c := cos(last_yaw); var s := sin(last_yaw); var x := p.x * size * es; var z := (p.z * size + OFF) * es
		return Vector3(last.x + x * c + z * s, last.y + p.y * size * es, last.z - x * s + z * c)
	func _to_own(p: Vector3) -> Vector3:
		var es: float = e.scale; var c := cos(last_yaw); var s := sin(last_yaw); var d := (p - last) / es
		return Vector3(d.x * c - d.z * s, d.y, d.x * s + d.z * c - OFF) / size
	func _way_own(d: Vector3) -> Vector3:
		var c := cos(last_yaw); var s := sin(last_yaw); return Vector3(d.x * c - d.z * s, d.y, d.x * s + d.z * c)

	## all four put down where it stands (just made, landed, moved in one go, or not seen for a while)
	func _afresh() -> void:
		for i in 4:
			var u := _under(i); print_at[i] = _to_world(Vector3(u.x, 0.0, u.y)); print_yaw[i] = last_yaw; air[i] = 0.0; down[i] = 0.0; foot[i] = Vector3(u.x, BALL[i / 2], u.y); lean[i] = 0.0; lax[i] = 0.0

	func _go(dt: float, real: float) -> void:
		var p: Vector3 = e.pos; var yaw: float = float(e.yaw) + float(e.yaw_off); var sc: float = float(e.scale) * size
		var d := p - last; var dy := wrapf(yaw - last_yaw, -PI, PI); last = p; last_yaw = yaw
		var c := cos(yaw); var s := sin(yaw); var r := maxf(real, 0.001) * sc
		var vf := (d.x * s + d.z * c) / r; var vl := (d.x * c - d.z * s) / r; var sp := sqrt(vf * vf + vl * vl); var w := dy / maxf(real, 0.001)
		if real > 0.4 or d.length_squared() > 9.0 * sc * sc or sp > 40.0:   # (moved in one go, or unseen a while)
			pace = 0.0 if sp > 40.0 else sp; fwd = 0.0 if sp > 40.0 else vf; push = 0.0; turn = 0.0; _afresh(); return
		pace = lerpf(pace, sp, 1.0 - exp(-dt * (14.0 if sp > pace else 8.0)))
		if fwd > 2.2 and vf < fwd * 0.4 and aloft < 0.3: _pull_up(clampf((fwd - vf) / 9.0, 0.0, 1.0))   # (stopped in its tracks)
		var f0 := fwd; fwd = lerpf(fwd, vf, 1.0 - exp(-dt * 16.0)); push = lerpf(push, (fwd - f0) / maxf(dt, 0.001), 1.0 - exp(-dt * 14.0)); turn = lerpf(turn, w, 1.0 - exp(-dt * 8.0))
		# its pace: the row of PACE it is at
		var k := 0
		while k < PACE.size() - 2 and float(PACE[k + 1][0]) < pace: k += 1
		var A: Array = PACE[k]; var B: Array = PACE[k + 1]; var t := clampf((pace - float(A[0])) / (float(B[0]) - float(A[0])), 0.0, 1.0)
		var reach := lerpf(A[1], B[1], t); var share := lerpf(A[2], B[2], t); var stride := reach / share
		var go := sp + absf(w) * 0.6; var moving := go > 0.1; var dph := go * dt / stride if moving else 0.0
		var up_: Array[bool] = [cur[ARM] > 0.3, cur[ARM + PER] > 0.3, cur[LG] > 0.3, cur[LG] > 0.3]   # (off the ground for what it is at)
		if not moving:   # standing: one left out of its place steps back under it
			for i in 4:
				if up_[i]: continue
				if air[i] > 0.0: dph = dt / 1.1; break
				var u := _under(i); var q := _to_own(print_at[i])
				if Vector2(q.x - u.x, q.z - u.y).length() > 0.09: dph = dt / 1.1; break
		ph = fposmod(ph + dph, 1.0)
		var gal := smoothstep(2.0, 2.45, pace); var walk := 1.0 - gal
		var lead := reach / (2.0 * maxf(go, 0.3))   # (half of how long one stands: it lands so far ahead)
		for i in 4:
			var kind := i / 2; var u := _under(i); var ball: float = BALL[kind]
			if up_[i]:   # held up: when it comes down again it is under where it is then
				var to := Vector3(u.x, ball, u.y); foot[i] = foot[i].lerp(to, 1.0 - exp(-dt * 10.0)); lean[i] *= exp(-dt * 9.0); lax[i] *= exp(-dt * 9.0); air[i] = 0.0; down[i] = 0.5; print_at[i] = _to_world(Vector3(foot[i].x, 0.0, foot[i].z)); print_yaw[i] = yaw; continue
			var land := Vector3(u.x + (vl + w * u.y) * lead, 0.0, u.y + (vf - w * u.x) * lead); var meets := lerpf(LAND[kind][0], LAND[kind][1], gal) if moving else 0.0
			if moving:   # (no further on than its limb reaches from where its shoulder or its hip is now)
				var J: Vector3 = g[(HUM if kind == 0 else THIGH) + (RIGHT if i % 2 == 1 else 0)].origin; var L: Vector2 = GorillaArt._len[i]; var A2 := (L.x + L.y) * 0.995; var jy := J.y - (0.186 if kind == 0 else 0.10); var jx := J.x - land.x
				land.z = minf(land.z, J.z + sqrt(maxf(A2 * A2 - jy * jy - jx * jx, 0.0)) + (0.11 if kind == 0 else 0.16))
			if air[i] <= 0.0:
				var own := _to_own(print_at[i]); down[i] += dph
				var out := Vector2(own.x - u.x, own.z - u.y); var pr := fposmod(ph - lerpf(A[3 + i], B[3 + i], t), 1.0)
				if not moving: down[i] = maxf(down[i], 0.5)   # (stood a while: it may go as soon as its turn comes)
				var due := pr >= share and pr < 0.97 and (down[i] > share * 0.45 or pr > 0.8 and down[i] > share * 0.15) and (moving or out.length() > 0.07)
				var short := gap[i] > 0.02 and (own.z < u.y - 0.2 if moving else out.length() > 0.2) or kind == 1 and moving and own.z - vf * dt < -0.95   # (left so far behind that its limb does not reach it, or will not in a moment: it comes up)
				if due or short or out.length() > reach * 0.72:   # (in the air till it is its turn to come down; much too early for that, a quick step, and the next one finds its turn)
					air[i] = clampf(1.0 - pr, 0.12, 1.0) if due or 1.0 - pr < (1.0 - share) * 1.6 else maxf(0.12, (1.0 - share) * 0.7); air0[i] = air[i]; from[i] = foot[i]; from_l[i] = lean[i]
				else:   # standing: over its knuckles as the body goes on past them; flat on the sole, then up over the toes
					var st := clampf(down[i] / maxf(share, 0.05), 0.0, 1.0) if moving else 0.0
					var tipped: float = lerpf(HEEL[kind][0], HEEL[kind][1], gal) * (smoothstep(0.3, 1.0, st) if kind == 0 else smoothstep(0.5, 1.0, st)) * clampf((u.y - own.z) / (reach * 0.4) + (0.4 if kind == 0 else 0.0), 0.0, 1.0)
					var first := meets * (1.0 - smoothstep(0.0, 0.45 if kind == 0 else 0.14, st)) if moving else 0.0
					lean[i] = lerpf(lean[i], first + tipped, 1.0 - exp(-dt * 30.0)); lax[i] = lerpf(lax[i], 0.0, 1.0 - exp(-dt * 24.0))
					foot[i] = Vector3(own.x, maxf(0.0, own.y) + ball, own.z)
					continue
			# in the air: on from where it left the ground, curled back under it, reaching out, and down
			air[i] -= maxf(dph, dt * 0.7)
			var q := clampf(1.0 - air[i] / air0[i], 0.0, 1.0); var h: float = lerpf(SWING_H[kind][0], SWING_H[kind][1], gal); var fl: float = lerpf(FLICK[kind][0], FLICK[kind][1], gal)
			if not moving: h *= 0.6; fl *= 0.45
			var back := minf(sp * air0[i] * stride / maxf(go, 0.3), 2.4) * signf(vf) if moving else 0.0
			var q2 := q * q; var q3 := q2 * q; var h1 := 3.0 * q2 - 2.0 * q3; var m0 := (q3 - 2.0 * q2 + q) * -back * 0.42; var m1 := (q3 - q2) * -back * 0.5
			foot[i] = Vector3(lerpf(from[i].x, land.x, h1), lerpf(from[i].y, ball + 0.004, h1) + h * sin(PI * pow(q, 0.8)), lerpf(from[i].z, land.z, h1) + m0 + m1)
			var bump := pow(maxf(0.0, sin(PI * pow(q, 0.78))), 1.3)
			lean[i] = lerpf(from_l[i], meets, smoothstep(0.2, 1.0, q)) + (fl - 0.5 * from_l[i]) * bump; lax[i] = smoothstep(0.0, 0.2, q) * (1.0 - smoothstep(0.7, 1.0, q))
			if air[i] <= 0.0:   # down
				air[i] = 0.0; down[i] = 0.0; lax[i] = 0.0; print_at[i] = _to_world(Vector3(foot[i].x, 0.0, foot[i].z)); print_yaw[i] = yaw
				_tread(i, clampf(pace / 5.0, 0.0, 1.0))

	## stopped dead out of a run: its hindquarters come under it, its head goes up and its weight on past its hands
	func _pull_up(k: float) -> void:
		sv[S_ON] += 1.5 * k; sv[S_NOD] += 1.1 * k; sv[S_HEAD] -= 2.4 * k; sv[S_MZ] += 2.0 * k; sv[S_BELLY] += 0.8 * k; fwd *= 0.3
		if fx != null and k > 0.25 and e.dist < 40.0 * float(e.scale):
			for j in 7: _dust(_to_world(Vector3(rng.randf_range(-0.45, 0.45), 0.05, rng.randf_range(-0.5, 1.1))), Vector3(rng.randf_range(-0.7, 0.7), rng.randf_range(0.3, 1.0), rng.randf_range(0.6, 2.4)), 0.8)

	## a hand or a foot come down: its dust, and the sound of it
	func _tread(i: int, k: float) -> void:
		sv[S_UP] -= 0.10 * k; sv[S_BELLY] -= 0.45 * k; sv[S_MY] -= 0.5 * k; sv[S_ROLL] += (0.05 if i % 2 == 0 else -0.05) * k
		var loud_ := k if not big else 0.45 + 0.55 * k
		if e.dist > (34.0 if k > 0.5 else 14.0) * (1.9 if big else 1.0): return
		var at := _to_world(Vector3(foot[i].x, 0.03, foot[i].z))
		if fx != null and k > 0.2:
			var drawn := 0.34 * maxf(fwd, 0.0); var herd := 1.0 if fx.dust_live() < 170 else 0.4   # (many at once: each throws up less)
			for j in maxi(1, int((0.4 + (3.4 if i > 1 else 2.2) * k) * herd * (1.0 if lod == 0 else 0.6))): _dust(at + Vector3(rng.randf_range(-0.09, 0.09), 0.0, rng.randf_range(-0.09, 0.09)) * float(e.scale), Vector3(rng.randf_range(-0.6, 0.6), rng.randf_range(0.3, 0.9) * k, rng.randf_range(-1.0, 0.3) + rng.randf() * drawn), 0.65 * k)
		GorillaArt.tread(_name("step"), clampf(0.12 + 0.88 * loud_, 0.0, 1.0), at)
	func _name(what: String) -> String: return ("gorilla_big_" if big else "gorilla_") + what

	## a puff of the ground thrown up (as the lion's; the giant's as much bigger as he is)
	func _dust(at: Vector3, own_v: Vector3, k: float) -> void:
		var c := cos(last_yaw); var s := sin(last_yaw); var m := sqrt(float(e.scale)); var v := Vector3(own_v.x * c + own_v.z * s, own_v.y, -own_v.x * s + own_v.z * c) * m; var a := rng.randf_range(0.86, 1.0)
		if lab: fx.dust(at, v * 0.6, rng.randf_range(0.35, 0.7) * m, 0.1 * m, rng.randf_range(0.35, 0.6) * k * m, Color(0.72 * a, 0.72 * a, 0.7 * a, 0.13), rng.randf() * TAU)
		else: fx.dust(at, v, rng.randf_range(0.8, 1.5), 0.2 * m, rng.randf_range(1.1, 2.0) * minf(k, 1.2) * m, Color(0.8 * a, 0.67 * a, 0.48 * a, 0.32), rng.randf() * TAU, -0.12)

	# ---- what it is at ----
	## what the fight has it doing (Foe.k: Animals._kong), as an act by the fight's own clock or a pose to hold; and where it looks
	func _mind(dt: float, eye: Vector3) -> void:
		var k: Dictionary = e.k; var md := str(k.get("mode", "")); var t := float(k.get("t", 0.0)); var K: Dictionary = Animals.KONG.boss if big else Animals.KONG.minion
		var near: float = e.dist if not e.gaze.is_finite() else 99.0; var hot: bool = not e.caged and (e.fury or e.angry or big and e.alert); var see := 1.0 if hot else (0.75 if near < 45.0 and e.los or e.caged and near < 26.0 else 0.0)   # (hot: it is after you; near: nobody is, while it cannot see you: 바람걸음)
		var by := "run" if pace > 3.2 else ("stride" if pace > 1.55 else ("walk" if pace > 0.25 else "stand")); var what := ""; var u := t; var per := 1.0; var sits := false; aims = -1
		match md:
			"beat", "cbeat": what = "beat"
			"swait": if by == "stand" and fmod(t, 6.0) < 1.6: what = "beat"; u = fmod(t, 6.0)
			"roar": what = "roar"
			"punch", "spunch": per = 1.0 / float(K.swing); u = t * per; aims = 0 if float(k.get("arm", 1)) > 0.0 else 1; what = "punch" if aims == 0 else "punch_r"
			"windup": per = 1.0 / float(K.windup); u = t * per; what = md
			"crouch": per = 1.0 / float(Animals.LEAP.gather); u = t * per; what = md
			"air": per = 1.0 / float(Animals.LEAP.air); u = t * per; what = md
			"land", "drop", "charge": what = md
			"clunge": what = "charge"
			"stagger": what = "flinch" if big else "dazed"
			"recover": what = "winded" if float(K.recover) > 0.5 else "stride"
			"wander": if float(k.get("sit", 0.0)) > 0.0 and by == "stand": what = "sit"; sits = true
		if e.release_t > 0.0: what = "angry" if e.release_t < 0.6 else "alert"
		if e.hold_t > 0.0: what = "flinch"; aims = -1
		# standing about: at its ease, looking up; its hands and feet shifted now and then
		if by != "stand": idle = ""; stance_t = minf(stance_t, 0.3)
		else:
			idle_t -= dt; stance_t -= dt
			if idle == "" or idle_t <= 0.0: idle_t = rng.randf_range(2.5, 7.0); idle = ["stand", "calm", "calm", "alert"][rng.randi() % 4]
			if stance_t <= 0.0: stance_t = rng.randf_range(3.0, 8.0); _shuffle(rng.randf_range(0.02, 0.08))
		if what == "": what = by if by != "stand" else ("angry" if hot else idle)
		sat = lerpf(sat, 1.0 if sits else 0.0, 1.0 - exp(-dt * 4.0))
		if (was_mode == "air" or was_mode == "drop") and md != was_mode: _landed(was_mode == "air")
		was_mode = md
		# its fists on its breast
		if what == "beat":
			var was := at_u if doing == "beat" and u >= at_u - 0.02 else 0.0
			for b: float in BLOWS: if was < b and u >= b: _drum()
		var v := 0.0
		match what:
			"beat": v = smoothstep(0.14, 0.42, u) * (1.0 - smoothstep(1.5, 1.8, u))
			"roar": v = smoothstep(0.06, 0.32, u) * (1.0 - smoothstep(1.02, 1.36, u))
			"air": v = 0.8 * (1.0 - smoothstep(0.2, 0.45, u))
		loud = lerpf(loud, v, 1.0 - exp(-dt * 18.0))
		if loud > 0.4 and fx != null and e.dist < 40.0 * float(e.scale) and rng.randf() < dt * 12.0: var o := rng.randf() * TAU; _dust(_to_world(Vector3(cos(o) * 0.6, 0.04, 0.1 + sin(o) * 0.6)), Vector3(cos(o) * 1.4, rng.randf_range(0.1, 0.4), sin(o) * 1.4), 0.6)   # (the dust runs from under it)
		_toward(dt, what, u, per); aloft = clampf(cur[LG], 0.0, 1.0)
		# a blow goes for your head, as far as its arm reaches (the tower's planks: straight on), and it stoops to a small one
		var ak := 0.0; stoop = lerpf(stoop, 0.0 if aims < 0 else clampf(1.15 - aim.y, 0.0, 0.75), 1.0 - exp(-dt * 12.0))
		if aims >= 0:
			var to := _to_own(eye) if md == "punch" else Vector3(0.0, 1.25, 1.5); aim = to if at_u < 0.45 or doing != what else aim.lerp(to, 1.0 - exp(-dt * 8.0)); ak = smoothstep(0.32, 0.5, u) * (1.0 - smoothstep(0.5, 0.68, u)) if aim.z > 0.3 else 0.0
		aim_k = ak
		if (e.angry or hot) and not was_hot: snarl_t = 1.1; sv[S_HEAD] += 1.0
		was_hot = e.angry or hot; snarl_t -= dt; var busy := loud > 0.1 or cur[JW] > 0.35
		snarl = lerpf(snarl, 0.0 if busy else (1.0 if snarl_t > 0.0 else 0.0), 1.0 - exp(-dt * 7.0))
		# where it looks: at you once it minds you, else about
		gaze_t -= dt
		if gaze_t <= 0.0: gaze_t = rng.randf_range(1.6, 5.0); gaze = rng.randf_range(-0.8, 0.8) if what in ["stand", "calm", "alert", "sit"] else rng.randf_range(-0.15, 0.15)
		var hd := _to_world(g[HEAD].origin); var d := eye - hd; var want := gaze; var high := 0.0
		if see > 0.0: want = lerpf(gaze, clampf(wrapf(atan2(d.x, d.z) - last_yaw, -PI, PI), -1.05, 1.05), see); high = clampf(-atan2(d.y, maxf(1.0, Vector2(d.x, d.z).length())), -0.4, 0.55) * see
		if pace > 1.6 and see < 0.5: want = clampf(turn * 0.16, -0.4, 0.4)
		var free := 1.0 - clampf(loud * 1.4, 0.0, 1.0)
		if what in ["charge", "drop", "air", "dazed", "winded", "flinch"]: want *= 0.25; high *= 0.3
		look = lerpf(look, want * free, 1.0 - exp(-dt * (3.0 if not hot else 7.0))); nod_to = lerpf(nod_to, high * free, 1.0 - exp(-dt * 5.0))
		next_blink -= dt
		if next_blink <= 0.0: next_blink = rng.randf_range(1.6, 6.0); blink = 0.0
		if blink >= 0.0: blink += dt / 0.22; blink = -1.0 if blink >= 1.0 else blink
		if call_t >= 0.0: call_t += dt / {"grunt": 0.45, "bark": 0.5, "growl": 1.0, "hoot": 2.1}.get(call, 0.5); call_t = -1.0 if call_t >= 1.0 or loud > 0.2 else call_t
		if voice_t >= 0.0: voice_t += dt; voice_t = -1.0 if voice_t > voice + 0.3 else voice_t
		shook = lerpf(shook, 1.0 if what == "dazed" else (0.35 if what == "winded" else 0.0), 1.0 - exp(-dt * 6.0))
		# its breath: slow at rest, deep and quick after a run, and all of it out in a roar
		wind = lerpf(wind, 1.0 if what in ["winded", "dazed"] else clampf(pace / 5.5, 0.0, 1.0), 1.0 - exp(-dt * (0.9 if pace > 2.0 or what == "winded" else 0.16))); lungs += dt * lerpf(1.6, 9.0, wind) / sqrt(maxf(1.0, float(e.scale)))

	## on to a pose, or an act at u of it (per: how much of it a second is): what was different when it turned to it lets go as a spring
	## that never swings, its place and its speed both, so nothing it does begins or ends with a jump
	func _toward(dt: float, what: String, u: float, per: float) -> void:
		var act: bool = GorillaArt._act.has(what); var T: PackedFloat32Array = GorillaArt.act_at(GorillaArt._act[what], u) if act else GorillaArt._pose[what]; var a_s := 1.0 / maxf(dt, 0.001)
		if what != doing or act and u < at_u - 0.02:
			var T0: PackedFloat32Array = GorillaArt.act_at(GorillaArt._act[what], u - per * dt) if act else T
			for i in NP: off[i] = cur[i] - T0[i]; ofv[i] = cv[i] - (T[i] - T0[i]) * a_s
			doing = what
		at_u = u; var w: float = INTO.get(what.trim_suffix("_r"), 8.0); var ex := exp(-w * dt)
		for i in NP:
			var j := (ofv[i] + w * off[i]) * dt; off[i] = (off[i] + j) * ex; ofv[i] = (ofv[i] - w * j) * ex
			var c := T[i] + off[i]; cv[i] = (c - cur[i]) * a_s; cur[i] = c

	## down from the air: on both fists (the giant's leap), or on all fours (one dropped from the roof)
	func _landed(slam: bool) -> void:
		_afresh(); sv[S_UP] -= 1.7 if slam else 2.4; sv[S_NOD] += 1.0; sv[S_HEAD] += 1.4; sv[S_BELLY] -= 1.6; sv[S_MY] -= 2.0; sv[S_MZ] += 0.8
		if fx != null and e.dist < 45.0 * float(e.scale):
			for j in (16 if slam else 9): var a := rng.randf() * TAU; _dust(_to_world(Vector3(cos(a) * 0.35, 0.04, (0.9 if slam and j % 2 == 0 else 0.1) + sin(a) * 0.35)), Vector3(cos(a), 0.25, sin(a)) * rng.randf_range(0.6, 2.2), 1.0)

	## both fists on its breast at once: the blow of it, the hollow sound, the dust out of its hair
	func _drum() -> void:
		sv[S_BELLY] += 1.1; sv[S_ON] -= 0.22; sv[S_NOD] -= 0.35; sv[S_MZ] += 0.7; sv[S_MY] += 0.5; sv[S_HEAD] -= 0.8
		var at := _to_world(g[CHEST] * (Vector3(0, 0.96, 0.84) - (REST[CHEST] as Vector3)))
		if e.dist < 80.0: GorillaArt.thump(_name("chest"), 1.0, at)
		if fx != null and e.dist < 40.0 * float(e.scale):
			for j in (3 if lab else 7): _dust(at + Vector3(0, rng.randf_range(-0.12, 0.12), 0) * float(e.scale), Vector3(rng.randf_range(-1.3, 1.3), rng.randf_range(0.0, 0.9), rng.randf_range(0.3, 1.1)), 0.42)

	## its mouth with its voice (Animals._kong, Animals.provoke): a grunt behind its lips, a bark, a growl, a string of hoots
	func cry(how: String) -> void:
		if VOICE.has(how): voice_t = 0.0; voice = VOICE[how][1 if big else 0]; return   # (a roar, the cry as it beats its breast: its mouth stays open to the end of it, whatever it turns to)
		if not how in ["grunt", "bark", "growl", "hoot"]: return   # (the rest is no voice)
		call = how; call_t = 0.0
		if how == "growl" or how == "bark": snarl_t = maxf(snarl_t, 0.8)

	func _springs(dt: float) -> void:
		var n := int(ceil(dt / 0.017)); var h := dt / maxf(1.0, n)
		var push_n := clampf(-push * 0.0045, -0.09, 0.08); var into := clampf(-turn * pace * 0.022, -0.2, 0.2)   # (setting off lifts its front, braking drops it; leaning into a turn)
		for k in n:
			for i in SK.size():
				var to := push_n if i == S_NOD else (into if i == S_ROLL else 0.0)
				sv[i] += (SK[i] * (to - sx[i]) - SD[i] * sv[i]) * h; sx[i] += sv[i] * h
		for i in [S_MX, S_MY, S_MZ]: sx[i] = clampf(sx[i], -0.07, 0.07)

	# ---- the bones ----
	func _b(b: int, r: Vector3, m := Vector3.ZERO) -> void:
		g[b] = g[PARENT[b]] * Transform3D(Basis.from_euler(r, EULER_ORDER_ZYX), lp[b] + m)
	## the bone before b, which turns half as far as b does from the one they both hang on
	func _half(b: int, up: int) -> void:
		var U := g[up].basis; g[b - 1] = Transform3D(U * Basis(Quaternion.IDENTITY.slerp((U.transposed() * g[b].basis).get_rotation_quaternion(), 0.5)), g[b].origin)

	func _put() -> void:
		high = maxf(0.0, last.y - Phys.ground_at(last.x, last.y, last.z, e.R)) / (float(e.scale) * size) if aloft > 0.05 or doing == "air" or doing == "drop" else 0.0
		var on := 1.0 - aloft; var gal := smoothstep(2.0, 2.45, pace) * on; var walk := smoothstep(0.12, 0.7, pace) * (1.0 - smoothstep(2.0, 2.45, pace)) * on; var fast := smoothstep(2.6, 5.0, pace)
		var a := TAU * ph; var br := sin(lungs); var amp := lerpf(0.66, 1.0, fast)
		# the walk: its weight over the foot it stands on, its hips and its shoulders turning against each other; the gallop, as the film has it: gathered
		# up and at its highest as its feet land, its front up; stretched out and low as they leave the ground and its hands come down
		var bend := gal * cos(a + 0.19) * amp
		var nod := sx[S_NOD] - gal * 0.10 * cos(a - 0.1) * amp + walk * 0.012 * cos(2.0 * (a - 1.0))
		var up := sx[S_UP] + gal * 0.08 * cos(a + 0.3) * amp + walk * 0.012 * cos(2.0 * (a - 0.6)) + 0.002 * br - stoop * 0.10
		var roll := sx[S_ROLL] + walk * 0.036 * sin(a + 0.3) + gal * 0.03 * sin(a - 0.6); var yaw := sx[S_TURN] + gal * 0.03 * sin(a)
		if doing == "flinch": roll += 0.02 * sin(clock * 21.0)
		var B := Basis.from_euler(Vector3(nod, yaw, roll), EULER_ORDER_YXZ); var root := Transform3D(B, MIDDLE + Vector3(walk * 0.022 * sin(a + 0.3), up, sx[S_ON]) - B * MIDDLE)
		g[PELVIS] = root * Transform3D(Basis.from_euler(Vector3(cur[PIT] - 0.24 * bend + stoop * 0.22, cur[YAW] - walk * 0.07 * cos(a), cur[ROL] + walk * 0.02 * sin(a + 0.3)), EULER_ORDER_YXZ), (REST[PELVIS] as Vector3) + Vector3(cur[DX], cur[DY], cur[DZ]))
		var puff := loud * (0.6 + 0.4 * sin(clock * 9.0)); var tw := cur[TW] + clampf(turn * 0.06, -0.2, 0.2) + walk * 0.12 * cos(a - 0.4)   # (puff: the roar out of its chest and belly)
		_b(LOIN, Vector3(cur[LO] + 0.17 * bend + stoop * 0.08, tw * 0.25, -walk * 0.03 * sin(a + 0.3))); _b(BACK, Vector3(cur[BA] + 0.15 * bend + stoop * 0.08, tw * 0.35, -walk * 0.03 * sin(a + 0.3))); _b(CHEST, Vector3(cur[CH] + 0.10 * bend - 0.012 * puff, tw * 0.4, 0.0))
		_b(BELLY, Vector3(sx[S_BELLY] * 0.4, 0.0, clampf(-sx[S_ROLL] * 0.5, -0.08, 0.08)), Vector3(0.0, clampf(sx[S_BELLY] * 0.8 + 0.03 * puff - 0.02 * maxf(bend, 0.0), -0.045, 0.05), 0.0))
		# its head: held to where it looks, whatever the trunk does; the neck makes up the difference
		var daze := shook * sin(clock * 8.0); var shiver := loud * 0.012 * sin(clock * 61.0); var c_ := pow(maxf(0.0, sin(PI * call_t)), 0.6) if call_t >= 0.0 else 0.0
		var hp := cur[HP] + nod_to * (1.0 - 0.5 * absf(cur[HP])) + sx[S_HEAD] + gal * 0.04 * cos(a - 2.4) + walk * 0.02 * cos(2.0 * (a - 1.1)) + 0.006 * br - 0.1 * snarl - (0.12 if call == "hoot" else 0.05) * c_ + 0.10 * shook * sin(clock * 5.3) + shiver + nod * 0.25
		var hy := cur[HY] + look + sx[S_HYAW] + daze * 0.22 + shiver * 0.6 + walk * 0.02 * sin(a); var hr := cur[HR] + daze * 0.10 + roll * 0.3
		_neck(Basis.from_euler(Vector3(clampf(hp, -1.1, 0.9), hy, hr), EULER_ORDER_YXZ), cur[NK] + 0.02 * br * wind)
		var pant := wind * wind * (0.10 + 0.05 * br) * (1.0 - clampf(loud, 0.0, 1.0)); var said: float = c_ * float({"grunt": 0.05, "bark": 0.5, "growl": 0.16, "hoot": 0.10}.get(call, 0.1)) * (1.0 if call != "hoot" else 0.62 + 0.38 * sin(call_t * 40.0))
		var ring := 0.42 * smoothstep(0.0, 0.12, voice_t) * (1.0 - smoothstep(voice - 0.06, voice + 0.24, voice_t)) if voice_t >= 0.0 else 0.0
		gape = maxf(maxf(cur[JW], ring), maxf(snarl * (0.13 + 0.02 * sin(clock * 13.0)), maxf(pant, said))) + loud * 0.03 * sin(clock * 47.0)
		_face(maxf(maxf(cur[LP], 2.0 * ring), maxf(snarl, c_ * float({"bark": 0.8, "growl": 0.7}.get(call, 0.0)))), call == "hoot", c_)
		for i in 2: _arm(i)
		for i in 2: _leg(i)

	## the neck between the breast and a head that is to stand so; nk: how low it is carried. (The chin never into the ground: it gives as much as it must)
	func _neck(H: Basis, nk: float) -> void:
		var C := g[CHEST].basis; var rel := (C.transposed() * H).get_rotation_quaternion(); var q1 := C * Basis(Quaternion.IDENTITY.slerp(rel, 0.36)); var q2 := C * Basis(Quaternion.IDENTITY.slerp(rel, 0.70)); var low := nk
		for turn_ in 3:
			var X := Basis(Vector3.RIGHT, low); g[NECK1] = Transform3D(q1 * X, g[CHEST] * lp[NECK1]); g[NECK2] = Transform3D(q2 * X, g[NECK1] * lp[NECK2]); g[HEAD] = Transform3D(H, g[NECK2] * lp[HEAD])
			var deep := 0.05 + 0.12 * gape - (g[HEAD] * (CHIN - (REST[HEAD] as Vector3))).y
			if deep <= 0.0 or fell >= 0.0: break
			low -= deep / 0.24

	func _face(lip: float, hoot: bool, said: float) -> void:
		var tg := cur[TG]; var brow := clampf(minf(cur[BR], -0.9 * snarl) if snarl > 0.05 else cur[BR], -1.0, 1.0); var shut := maxf(cur[LD], maxf(0.25 * snarl, 0.4 * said if hoot else 0.0))
		if blink >= 0.0: shut = maxf(shut, sin(PI * blink))
		_b(JAW, Vector3(deg_to_rad(SHUT) + clampf(gape, 0.0, 0.8), 0.0, 0.0)); var open := smoothstep(0.1, 0.6, gape)
		_b(TONG, Vector3(-0.10 * open + 0.10 * tg, 0.0, 0.0), Vector3(0, 0.006 * open, 0.02 * tg)); _b(TONG + 1, Vector3(0.18 * tg - 0.16 * open - 0.08 * loud * sin(clock * 33.0), 0.0, 0.0), Vector3(0, 0, 0.012 * tg))
		var purse := said if hoot else 0.0   # (its lips put forward round the hoots)
		_b(LIPU, Vector3(-0.10 * lip * open - 0.05 * purse, 0.0, 0.0), Vector3(0, 0.017 * lip - 0.001 * purse, -0.007 * lip + 0.036 * purse)); _b(LIPD, Vector3(0.10 * lip * open - 0.14 * purse, 0.0, 0.0), Vector3(0, -0.014 * lip * open + 0.004 * purse, -0.004 * lip + 0.038 * purse))
		for j in 2:
			var s := 1.0 if j == 0 else -1.0; var o := RIGHT * j; var ax := LID_AX * Vector3(1.0, s, s)
			var out := LID_OUT * Vector3(s, 1.0, 1.0)
			g[LIDU + o] = g[HEAD] * Transform3D(Basis(ax, LID_SHUT[0] * shut), lp[LIDU + o] + out * maxf(shut, 0.0)); g[LIDL + o] = g[HEAD] * Transform3D(Basis(ax, LID_SHUT[1] * maxf(shut, 0.45 * lip)), lp[LIDL + o] + out * maxf(shut, 0.0))
			_b(BROW + o, Vector3(-0.12 * brow, 0.0, s * 0.10 * minf(brow, 0.0)), Vector3(s * 0.005 * minf(brow, 0.0), 0.010 * brow, 0.003 * absf(brow))); _b(LIP + o, Vector3(0.26 * open * lip - 0.10 * lip * (1.0 - open), 0.0, 0.0), Vector3(s * (0.006 * lip - 0.004 * purse), 0.009 * lip * (1.0 - open) - 0.010 * purse, -0.006 * lip * (1.0 - open) + 0.014 * purse))

	## two bones from S to W (a shoulder to a wrist, a hip to an ankle), the elbow or the knee out toward pole; k: which limb of the four, b: its upper bone.
	## Gives back how far it got
	func _reach(k: int, b: int, S: Vector3, W: Vector3, pole: Vector3) -> Vector3:
		var L: Vector2 = GorillaArt._len[k]; var d := W - S; var t0 := maxf(d.length(), 1e-4); var t := clampf(t0, absf(L.x - L.y) + 0.03, (L.x + L.y) * 0.9985); var n := d / t0
		var p := pole - n * pole.dot(n); p = p.normalized() if p.length_squared() > 1e-6 else n.cross(Vector3.RIGHT).normalized()
		var a := (L.x * L.x - L.y * L.y + t * t) / (2.0 * t); var E := S + n * a + p * sqrt(maxf(L.x * L.x - a * a, 0.0)); var at := S + n * t; var q := n.cross(p); var n1 := (E - S) / L.x; var n2 := (at - E) / L.y
		g[b] = Transform3D(Basis(n1, q.cross(n1), q) * GorillaArt._f1[k], S); g[b + 2] = Transform3D(Basis(n2, q.cross(n2), q) * GorillaArt._f2[k], E); return at

	## which way its elbow or its knee is to point instead, so that it stays r over the ground as the rest of it comes down on that side
	func _over(k: int, S: Vector3, W: Vector3, pole: Vector3, r: float) -> Vector3:
		var L: Vector2 = GorillaArt._len[k]; var d := W - S; var t0 := maxf(d.length(), 1e-4); var t := clampf(t0, absf(L.x - L.y) + 0.03, (L.x + L.y) * 0.9985); var n := d / t0; var p := (pole - n * pole.dot(n)).normalized()
		var a := (L.x * L.x - L.y * L.y + t * t) / (2.0 * t); var h := sqrt(maxf(L.x * L.x - a * a, 0.0)); var u := Vector3.UP - n * n.y; var ul := u.length()
		if ul < 0.05 or h < 0.01: return pole
		u /= ul; var c := (r - S.y - n.y * a) / (h * ul); var now := p.dot(u)
		if now >= c: return pole
		c = minf(c, 1.0); var v := p - u * now; v = v.normalized() if v.length_squared() > 1e-6 else n.cross(u); return u * c + v * sqrt(maxf(1.0 - c * c, 0.0))

	## an arm: from its shoulder to where its knuckles stand, or free to where its wrist is wanted, in the breast's own frame
	func _arm(i: int) -> void:
		var o := RIGHT * i; var s := 1.0 - 2.0 * i; var q := ARM + PER * i; var f := clampf(cur[q], 0.0, 1.0); var C := g[CHEST]; var yw := clampf(wrapf(print_yaw[i] - last_yaw, -PI, PI), -0.6, 0.6) if air[i] <= 0.0 else 0.0
		var gd := Basis.from_euler(Vector3(lean[i], yw, 0.0), EULER_ORDER_YXZ); var W := foot[i] - gd * (KNUCKLES * Vector3(s, 1, 1)); var pole: Vector3 = GorillaArt._way[i]
		var fi := lerpf(cur[q + 9], 0.35, lax[i] * (1.0 - f)); var folded := 0.033 * pow(clampf((fi - 0.3) / 0.7, 0.0, 1.0), 1.35); W.y -= folded   # (on a fist it stands so much lower than on its knuckles: its fingers are folded away)
		if air[i] > 0.0: pole = pole.lerp(Vector3(s * 0.75, 0.1, -0.65), lax[i])
		if f > 0.0:
			var to := C * (Vector3(cur[q + 1], cur[q + 2], cur[q + 3]) - (REST[CHEST] as Vector3))
			if aims == i and aim_k > 0.0: var S0 := C * ((REST[HUM + o] as Vector3) - (REST[CHEST] as Vector3)); var v := aim - S0; var l := v.length(); to = to.lerp(S0 + v / maxf(l, 0.01) * minf(l - 0.17, 0.99), aim_k * 0.92)
			W = W.lerp(to, f); pole = pole.lerp(C.basis * Vector3(cur[q + 4], cur[q + 5], cur[q + 6]), f)
		# the shoulder blade: turned after the arm, sliding forward and up with a hand that reaches
		var r: Vector3 = C.basis.transposed() * (W - C * ((REST[HUM + o] as Vector3) - (REST[CHEST] as Vector3))); var l0 := maxf(r.length(), 0.05); var fw := wrapf(atan2(r.z, -r.y) - 0.34, -PI, PI); if fw < -2.2: fw += TAU
		fw = clampf(fw, -1.1, 2.6) * Vector2(r.y, r.z).length() / l0; var sd := asin(clampf(r.x * s / l0, -0.99, 0.99)) - 0.17
		_b(SCAP + o, Vector3(-0.21 * fw, 0.0, s * 0.17 * sd)); var S := g[SCAP + o] * lp[HUM + o]; var far := W.distance_to(S) - ((GorillaArt._len[i] as Vector2).x + (GorillaArt._len[i] as Vector2).y) * 0.985
		if far > 0.0: var push_ := (W - S).normalized() * GLIDE * (1.0 - exp(-far / GLIDE)); g[SCAP + o].origin += push_; S += push_
		var at := _reach(i, HUM + o, S, W, pole); gap[i] = at.distance_to(W) if f < 0.3 else 0.0
		var hd := gd
		if f > 0.0:
			for turn_ in 3:   # (swung low it goes over the ground, not through it)
				hd = Basis((gd.get_rotation_quaternion()).slerp((g[FORE + o].basis * Basis.from_euler(Vector3(cur[q + 7], cur[q + 8], 0.0), EULER_ORDER_YXZ)).get_rotation_quaternion(), f))
				var dip := at.y + high + minf(minf(0.0, (hd * KNUCKLES).y + folded), (hd * Vector3(0.0, -0.16, -0.06)).y)
				if dip >= 0.0: break
				W.y = maxf(W.y, at.y) - dip; at = _reach(i, HUM + o, S, W, pole)
		g[HAND + o] = Transform3D(hd, at); _half(HUM + o, SCAP + o); _half(FORE + o, HUM + o); _half(HAND + o, FORE + o)
		# its fingers: folded under it as it stands, the fist, the open hand; loose in the air
		var st := -lean[i] * (1.0 - f) * (1.0 - lax[i]); var fa: float; var fb: float
		if fi >= 0.0: fa = 1.38 * fi; fb = 0.10 * fi
		else: fa = -0.10 * fi; fb = 1.22 * fi
		for j in 4: _b(FING + 2 * j + o, Vector3(fa * (0.97 + 0.01 * j) + st * 0.42, 0.0, s * 0.05 * maxf(-fi, 0.0) * (1.5 - j))); _b(FING + 2 * j + 1 + o, Vector3(fb + st * 0.5, 0.0, 0.0))
		_b(THUMB + o, Vector3(0.35 * maxf(fi, 0.0), 0.0, s * (0.52 * maxf(fi, 0.0) - 0.3 * maxf(-fi, 0.0)))); _b(THUMB + 1 + o, Vector3(0.52 * maxf(fi, 0.0), 0.0, 0.0))

	## a leg: from its hip to where its foot stands, or hanging free
	func _leg(j: int) -> void:
		var i := j + 2; var o := RIGHT * j; var s := 1.0 - 2.0 * j; var f := aloft; var P := g[PELVIS]; var S := P * lp[THIGH + o]; var yw := clampf(wrapf(print_yaw[i] - last_yaw, -PI, PI), -0.6, 0.6) if air[i] <= 0.0 else 0.0
		var ft := Basis.from_euler(Vector3(lean[i], yw, 0.0), EULER_ORDER_YXZ); var W := foot[i] - ft * lp[TOES + o]
		if f > 0.0: W = W.lerp(S + P.basis * Vector3(cur[LX + 3 * j], cur[LX + 3 * j + 1], cur[LX + 3 * j + 2]), f)
		var pole: Vector3 = (GorillaArt._way[i] as Vector3).lerp(Vector3(s * 0.92, 0.12, 0.42), clampf(cur[KO], 0.0, 1.0)); var at := _reach(i, THIGH + o, S, W, pole); gap[i] = at.distance_to(W) if f < 0.3 else 0.0
		var bent := -lean[i] * 0.95 * (1.0 - lax[i]) * (1.0 - f) + 0.22 * maxf(lax[i], f); var flat := ft.get_rotation_quaternion(); var free := air[i] > 0.0 or f > 0.0
		for turn_ in 3:
			if f > 0.0: ft = Basis(flat.slerp((g[SHANK + o].basis * Basis(Vector3.RIGHT, cur[FP])).get_rotation_quaternion(), f))
			g[FOOT + o] = Transform3D(ft, at); _b(TOES + o, Vector3(bent, 0.0, 0.0))
			if not free: break
			var dip := high + minf((g[TOES + o] * (TIP * Vector3(s, 1, 1))).y, (g[FOOT + o] * (SOLE * Vector3(s, 1, 1))).y)   # (in the air: no toe and no heel of it through the ground)
			if dip >= 0.0: break
			W.y = maxf(W.y, at.y) - dip; at = _reach(i, THIGH + o, S, W, pole)
		_half(THIGH + o, PELVIS); _half(SHANK + o, THIGH + o); _half(FOOT + o, SHANK + o); _b(HALL + o, Vector3(bent * 0.6, 0.0, 0.0))

	## the bones' matrices out to the shaders, what has moved its hair, and the bullets' balls for its head and its breast to where those are
	func _skin() -> void:
		for b in NB:
			var q: Transform3D = g[b]; var bs := q.basis; var X := bs.x; var Y := bs.y; var Z := bs.z; var o := q.origin - bs * (REST[b] as Vector3); var k := b * 3
			rows[k] = Vector4(X.x, Y.x, Z.x, o.x); rows[k + 1] = Vector4(X.y, Y.y, Z.y, o.y); rows[k + 2] = Vector4(X.z, Y.z, Z.z, o.z)
		mat.set_shader_parameter("bones", rows); hmat.set_shader_parameter("bones", rows)
		mat.set_shader_parameter("breath", (lerpf(0.005, 0.014, wind) * (0.5 + 0.5 * sin(lungs)) + 0.012 * loud) if fell < 0.0 else 0.0)
		# its hair lags behind what its breast does, each arm's behind the arm, is blown back at a run and stands off in a roar
		var at := g[CHEST].origin; var dt := maxf(clock - hair_t, 0.001); var v := (at - hair_was) / dt; hair_was = at; hair_t = clock; var near_ := dt < 0.12
		if near_: var dv := (v - hair_v).limit_length(2.5); for i in 3: sv[S_MX + i] -= dv[i] * 0.5
		hair_v = v if near_ else Vector3.ZERO
		for i in 2: var m: Vector3 = g[FORE + RIGHT * i].origin.lerp(g[HAND + RIGHT * i].origin, 0.35); var w := (m - arm_was[i]) / dt if near_ else Vector3.ZERO; arm_was[i] = m; lag[i] = lag[i].lerp((w * -0.013).limit_length(0.055), 1.0 - exp(-dt * 20.0))
		var fast := clampf(pace / 8.0, 0.0, 1.0)
		hmat.set_shader_parameter("sway", Vector4(sx[S_MX], sx[S_MY] + 0.012 * loud, sx[S_MZ], clock)); hmat.set_shader_parameter("stir", Vector4(0.004 + 0.010 * fast, 0.055 * fast, lerpf(1.6, 11.0, fast), 0.004 * loud)); hmat.set_shader_parameter("arm_l", lag[0]); hmat.set_shader_parameter("arm_r", lag[1])
		if fell < 0.0 and (e.parts as Array).size() > 1:
			e.parts[0].o = (g[HEAD] * (SKULL - (REST[HEAD] as Vector3))) * size + Vector3(0, 0, OFF); e.parts[1].o = (g[CHEST] * (BREAST - (REST[CHEST] as Vector3))) * size + Vector3(0, 0, OFF)

	## the shade on the ground under its trunk, its hands and its feet (over: how far it lies on its side, 0..1)
	func _shade_ground(over: float) -> void:
		var far: float = float(e.dist) * float(e.lens) / float(e.scale); var on: bool = far < MID_R and tick > 1; var es: float = float(e.scale) * size
		if under.visible != on: under.visible = on
		if not on: return
		under.position.y = 0.02 - high   # (in a leap it stays on the ground, fainter)
		var m := (g[PELVIS].origin + g[CHEST].origin) * 0.5; var thin := 1.0 - 0.75 * smoothstep(0.0, 1.4, high)
		spots[0] = Vector4(m.x, m.z + 0.02, (0.42 if lab else 0.36) * clampf(1.75 - 0.7 * m.y, 0.5, 1.3) * thin, over)
		for i in 4:
			var ft: Vector3 = g[(HAND if i < 2 else TOES) + RIGHT * (i % 2)] * ((KNUCKLES * Vector3(1.0 - 2.0 * (i % 2), 1, 1)) if i < 2 else Vector3.ZERO)
			spots[i + 1] = Vector4(ft.x, ft.z, 0.6 * clampf(1.0 - (ft.y + high - float(BALL[i / 2])) / 0.16, 0.0, 1.0) * (1.0 - over), 0.0)
		umat.set_shader_parameter("at", spots); umat.set_shader_parameter("dark", 1.0 - smoothstep(MID_R * 0.72, MID_R, far))

	## a shot has struck it (Enemies.damage): it starts, its head jerks away, its lips go up; the wound shows where the shot's line
	## meets its hide. Gives back where that is, in the world (the blood leaves it there: Blood.hit)
	func hit(at: Vector3, dir: Vector3, weak: bool, dmg: float, _fx) -> Vector3:
		var k := clampf(dmg / 45.0, 0.3, 1.2) * (0.45 if big else 1.0); var own := _to_own(at); var dl := _way_own(dir)
		struck = Vector3(dl.x, 0.0, dl.z); snarl_t = maxf(snarl_t, 0.7)
		sv[S_ROLL] += -dl.x * 0.9 * k; sv[S_TURN] += dl.x * signf(own.z) * 0.7 * k; sv[S_ON] += dl.z * 0.45 * k; sv[S_UP] -= 0.35 * k; sv[S_BELLY] += rng.randf_range(-0.7, 0.7) * k
		if weak or own.z > 0.8: sv[S_HEAD] -= 3.2 * k; sv[S_HYAW] += dl.x * 4.2 * k; blink = 0.0
		else: sv[S_HEAD] -= 1.4 * k; sv[S_HYAW] -= dl.x * 1.1 * k
		if e.alive and e.hp > 0.0 and e.dist < 60.0: GorillaArt.yelp(_name("hurt"), clampf(0.45 + dmg / 90.0, 0.5, 1.0), _to_world(g[HEAD].origin), rng, big)
		if dl.length_squared() < 0.5: return at
		var q := Blood.meet(FLESH, LIDU, RIGHT, REST, g, own - dl * 1.2, dl)
		if q.is_empty(): return at
		var b: int = q[0]; var inv: Transform3D = g[b].affine_inverse(); var rest: Vector3 = inv * (q[1] as Vector3) + (REST[b] as Vector3); var rd := (inv.basis * dl).normalized()
		wound.add(mat, rest, rd, clampf(0.022 + 0.0004 * dmg, 0.026, 0.052) * (0.8 if b >= LIDU and b != THIGH and b != THIGH + RIGHT else 1.0) / (1.0 if not big else 1.6))
		hmat.set_shader_parameter("wpos", wound.at); hmat.set_shader_parameter("wdir", wound.way); hmat.set_shader_parameter("hurt", mini(wound.n, Blood.WOUNDS))
		return _to_world(q[1])

	# ---- its death ----
	## it goes down (Enemies.update_dying, each frame): out of the air first, if it was there; its arms and its legs give under it, it slides on if
	## it was running, rolls over on its side away from the shot, its head last, one arm flung out before it; and lies there till it sinks
	func fall(dt: float, _cam: Transform3D) -> void:
		clock += dt; tick += 1; shade(); _meshed(); _aged(dt)
		if fell < 0.0:
			if big and loud > 0.1: Snd.hush("gorilla_big_roar"); Snd.hush("gorilla_big_beat")   # (cut short)
			fell = 0.0; thud = false; aims = -1; aim_k = 0.0; call_t = -1.0; voice_t = -1.0; blink = -1.0; sink_v = float(e.k.get("vy", 0.0)) if str(e.k.get("mode", "")) == "air" else 0.0
			side = -signf(struck.x) if absf(struck.x) > 0.25 else (1.0 if rng.randf() < 0.5 else -1.0)   # (+: down on its right side, its left up)
			var c := cos(last_yaw); var s := sin(last_yaw); var v := clampf(fwd * float(e.scale), -4.0, 14.0) * 0.7; slide = Vector3(s * v, 0.0, c * v); slid = v
			GorillaArt.thump(_name("die"), 1.0, _to_world(g[HEAD].origin))
		var floor_y := Phys.ground_at(e.pos.x, e.pos.y, e.pos.z, e.R); var slow := 1.5 if big else 1.0
		if fell <= 0.02 and e.pos.y > floor_y + 0.02 and e.dead_t < 3.0:   # (shot out of the air: down first)
			sink_v -= 15.0 * dt; e.pos.y = maxf(floor_y, e.pos.y + sink_v * dt)
			if e.pos.y <= floor_y: _afresh(); sv[S_UP] -= 2.4; sv[S_NOD] += 1.0
			last = e.pos; e.g.position = e.pos; e.g.rotation = Vector3(0, last_yaw, 0); _toward(dt, "drop", 0.0, 1.0); loud *= exp(-dt * 12.0); aloft = clampf(cur[LG], 0.0, 1.0); _springs(dt); _put(); _skin(); _shade_ground(0.0); return
		var was := fell; fell += dt / slow
		if e.dead_t > 3.2 and big: hull.position.y -= dt * 0.55   # (the giant's own depth more than the others': all of him is under before he is let go)
		if slide.length_squared() > 0.01:   # sliding on, the walls and crates in its way as ever
			var sp := slide.length(); var on := maxf(0.0, sp - (7.0 if fell < 0.35 else 15.0) * dt); slide *= on / sp
			e.pos = Phys.move_xz(e.pos, slide.x * dt, slide.z * dt, float(e.R) * 0.8, e.H, 0.0)[0]
			if fx != null and rng.randf() < dt * 26.0 and fell > 0.15: last = e.pos; _dust(_to_world(Vector3(rng.randf_range(-0.4, 0.4), 0.05, rng.randf_range(-0.2, 0.9))), Vector3(rng.randf_range(-1.2, 1.2), rng.randf_range(0.5, 1.4), rng.randf_range(-0.4, 1.4)), 0.85)
		last = e.pos; e.g.position = e.pos; e.g.rotation = Vector3(0, last_yaw, 0)
		if fell > 1.9:   # (it lies still, till it sinks)
			if e.dead_t > 2.6 and under.visible: umat.set_shader_parameter("dark", 1.0 - smoothstep(2.6, 3.15, e.dead_t)); under.visible = e.dead_t < 3.15
			return
		if was <= 0.0: for i in 4: set_at[i] = foot[i]
		_toward(dt, "die", fell, 1.0 / slow); loud *= exp(-dt * 12.0); shook *= exp(-dt * 9.0); snarl *= exp(-dt * 6.0); look *= exp(-dt * 5.0); nod_to *= exp(-dt * 5.0); stoop *= exp(-dt * 9.0); pace *= exp(-dt * 6.0); wind *= exp(-dt * 2.0)
		var t := clampf((fell - 0.16) / 0.50, 0.0, 1.0); var over := t * t * (1.6 - 0.6 * t)
		if t >= 1.0: over = 1.0 - 0.035 * sin(clampf((fell - 0.66) / 0.22, 0.0, 1.0) * PI)
		if t >= 1.0 and not thud:   # the ground meets it
			thud = true; GorillaArt.thump(_name("fall"), 1.0, e.pos); sv[S_BELLY] += 1.0; sv[S_MY] -= 1.2
			if fx != null:
				for j in 11: _dust(_to_world(Vector3(-side * rng.randf_range(0.3, 0.8), 0.05, rng.randf_range(-0.7, 0.9))), Vector3(-side * rng.randf_range(0.4, 1.8), rng.randf_range(0.3, 0.9), rng.randf_range(-0.6, 0.6)), 0.95)
		_springs(dt); _lie(over); _skin(); _shade_ground(over)

	## going over on its side (over 0..1), and lying there: the trunk rolled, the head let down to the ground after it, the arms and the legs out before it
	func _lie(over: float) -> void:
		var B := Basis.from_euler(Vector3(0.0, 0.14 * side * over, side * 1.5 * over), EULER_ORDER_YXZ); var mid := MIDDLE + Vector3(-side * 0.42 * over, (0.40 - MIDDLE.y) * over + sx[S_UP] * (1.0 - over), sx[S_ON])
		g[PELVIS] = Transform3D(B, mid - B * MIDDLE) * Transform3D(Basis.from_euler(Vector3(cur[PIT], cur[YAW], cur[ROL]), EULER_ORDER_YXZ), (REST[PELVIS] as Vector3) + Vector3(cur[DX], cur[DY] * (1.0 - over), cur[DZ]))
		_b(LOIN, Vector3(cur[LO], 0.0, 0.0)); _b(BACK, Vector3(cur[BA], 0.0, -side * 0.03 * over)); _b(CHEST, Vector3(cur[CH], -side * 0.06 * over, -side * 0.03 * over)); _b(BELLY, Vector3.ZERO, Vector3(-side * clampf(0.02 * over + sx[S_BELLY] * 0.4, -0.03, 0.04), 0.0, 0.0))
		var deep := 0.0   # (rolling over its shoulder it is so much higher: no rib of it goes into the ground)
		for q: Array in RIBS:
			var b: int = q[0]; if b >= LIDU or b == HEAD: continue
			for sg: float in [1.0, -1.0]: deep = minf(deep, (g[b] * ((q[1] as Vector3) * Vector3(sg, 1.0, 1.0) - (REST[b] as Vector3))).y)
		if deep < 0.0: for b in [PELVIS, LOIN, BACK, CHEST, BELLY]: g[b].origin.y -= deep
		gape = maxf(cur[JW], 0.0); var want := smoothstep(0.45, 1.0, over) * 0.95; var y0 := g[CHEST].basis   # the head comes down last, from over the shoulder
		flop = want if flop < want else flop
		for turn_ in 3:
			var H := Basis.from_euler(Vector3(cur[HP], cur[HY] + look, cur[HR]), EULER_ORDER_YXZ); if over > 0.0: H = Basis(H.get_rotation_quaternion().slerp((B * Basis(Vector3.UP, -side * flop) * Basis(Vector3.RIGHT, 0.15)).get_rotation_quaternion(), smoothstep(0.0, 0.8, over)))
			_neck(H, cur[NK] * (1.0 - over)); var low := 1.0
			for v: Vector3 in [Vector3(0.165, 1.36, 0.88), Vector3(0.12, 1.22, 1.0), Vector3(0.11, 1.54, 0.86), Vector3(0.06, 1.12, 1.08)]: for sg: float in [1.0, -1.0]: low = minf(low, (g[HEAD] * (v * Vector3(sg, 1, 1) - (REST[HEAD] as Vector3))).y)
			if low >= 0.012 or over < 0.3: break
			flop -= (0.02 - low) / 0.42
		_face(cur[LP], false, 0.0)
		var out := smoothstep(0.12, 0.95, over); var give := smoothstep(0.0, 0.3, fell)
		for i in 4:
			var fore := i < 2; var j := i % 2; var o := RIGHT * j; var s := 1.0 - 2.0 * j; var upper := s * side > 0.0; var L: Vector3 = LIE[(0 if upper else 1) + (0 if fore else 2)] * Vector3(side, 1, 1); var u := set_at[i]
			if fore:
				var stood := Vector3(u.x, 0.212, u.z - 0.042) + Vector3(0.03 * s, 0.0, 0.10 * give); var W := stood.lerp(L, out); W.y = maxf(W.y, 0.212 * cos(out * PI * 0.5)); var pole := (GorillaArt._way[i] as Vector3).lerp(Vector3(-side * 0.1, 1.0 if upper else 0.25, -0.7), out)
				_b(SCAP + o, Vector3(-0.10 * out, 0.0, -s * 0.06 * out)); var S := g[SCAP + o] * lp[HUM + o]; S.y = maxf(S.y, 0.158); g[SCAP + o].origin += S - g[SCAP + o] * lp[HUM + o]; var at := _reach(i, HUM + o, S, W, _over(i, S, W, pole, 0.10))
				var fw := Vector3(at.x - S.x, 0.0, at.z - S.z).normalized(); fw = (fw + Vector3(0, -0.06, 0.25 if upper else 0.1)).normalized(); var X := (-fw).cross(Vector3.UP).normalized(); var flat := Basis(X, -fw, X.cross(-fw))   # (the hand flat on its palm, its fingers on out)
				g[HAND + o] = Transform3D(Basis(Quaternion.IDENTITY.slerp(flat.get_rotation_quaternion(), out)), at); _half(HUM + o, SCAP + o); _half(FORE + o, HUM + o); _half(HAND + o, FORE + o); var cl := lerpf(0.0, -0.80 if upper else -0.86, out)
				for f in 4: _b(FING + 2 * f + o, Vector3((0.02 + 0.03 * f) * out, 0.0, 0.0)); _b(FING + 2 * f + 1 + o, Vector3(1.22 * cl, 0.0, 0.0))
				_b(THUMB + o, Vector3(0.0, 0.0, s * 0.15 * out)); _b(THUMB + 1 + o, Vector3(0.15 * out, 0.0, 0.0))
			else:
				var S := g[PELVIS] * lp[THIGH + o]; var stood: Vector3 = Vector3(u.x, BALL[1], u.z) - lp[TOES + o]; var W := stood.lerp(L, out); W.y = maxf(W.y, 0.075); var pole := (GorillaArt._way[i] as Vector3).lerp(Vector3(side * 0.5, 0.15 if upper else 0.05, 0.9), out)
				var ft := Basis(Quaternion.IDENTITY.slerp((B * Basis(Vector3.RIGHT, 0.45) * Basis(Vector3.UP, 0.0 if upper else -s * 0.7)).get_rotation_quaternion(), out))   # (the under foot turned in, along the ground)
				for turn_ in 2:
					g[FOOT + o] = Transform3D(ft, _reach(i, THIGH + o, S, W, _over(i, S, W, pole, 0.10))); _b(TOES + o, Vector3(0.25 * out, 0.0, 0.0))
					var dip := minf((g[FOOT + o] * (SOLE * Vector3(s, 1, 1))).y, minf((g[TOES + o] * (TIP * Vector3(s, 1, 1))).y, (g[TOES + o] * Vector3(s * 0.12, -0.012, 0.04)).y))
					if dip >= 0.0: break
					W.y = maxf(W.y, g[FOOT + o].origin.y) - dip
				_half(THIGH + o, PELVIS); _half(SHANK + o, THIGH + o); _half(FOOT + o, SHANK + o); _b(HALL + o, Vector3(0.2 * out, 0.0, 0.0))

## the fall of a hand or a foot: played with their own takes (nothing from the fights' random numbers), no closer together than the ear parts
## them however many run, and only while half the voices are free: never at a shot's cost
static func tread(name: String, gain: float, at: Vector3) -> void:
	var now := Time.get_ticks_msec() * 0.001
	if now - _step_at < 0.05 or Snd.spare() < 6: return
	_step_at = now; Snd.play(name, gain, at, true)
## what is heard of it at any cost but the last few voices: a blow on its breast, the weight of it coming down, its last breath
static func thump(name: String, gain: float, at: Vector3) -> void:
	if Snd.spare() >= 2: Snd.play(name, gain, at, true)
## a hit's grunt: now and then, not at every bullet of a burst
static var _yelp_at := 0.0
static func yelp(name: String, gain: float, at: Vector3, rng: RandomNumberGenerator, big: bool) -> void:
	var now := Time.get_ticks_msec() * 0.001
	if now - _yelp_at < (0.9 if big else 0.45) or Snd.spare() < 5 or rng.randf() < 0.35: return
	_yelp_at = now; Snd.play(name, gain, at, true)
