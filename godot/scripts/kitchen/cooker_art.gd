class_name CookerArt
extends RefCounted
## The kitchen's pressure cooker king (1.101.0): a steel pot on two legs in three-striped slippers, its lid its upper jaw with
## a row of teeth round it, a moustache and two eyes under heavy brows, a gold crown round the weight that rattles, an
## ermine cape, two hoses for arms in oven gloves with a rice paddle for a sceptre; on its belly a pressure gauge whose hand
## shows how near it is to blowing. Under the lid: rice with beans in it, and in the rice its soft glowing heart

const FOOT := 0.66                # the pot's bottom, off the ground
const RIM := 2.3                  # its rim
const R := 1.95                   # how wide it is
const HINGE := Vector3(0.0, RIM + 0.05, -1.9)   # the lid turns up about this
const MID := 1.9                  # the lid's middle, before its hinge
const TOP := 0.98                 # the dome's top over its rim: where the crown sits
const DIAL := Vector3(0.0, 1.42, R + 0.1)   # the gauge
const HAND := 2.3                 # the gauge's hand goes this far each way (radians)
const SHOULDER := Vector3(2.42, 1.98, 0.12)
const UP_ARM := 0.95; const FORE_ARM := 0.85
const STEEL := "eef2f6"; const RED := "c81e2c"; const GOLD := "ffcb45"; const INK := "1f1d22"; const TOOTH := "fff9ec"; const FUR := "fbf6ec"

static func _ring(k: ArtKit, y: float, r: float, w: float, n := 40, m := 6) -> void: k.at(Vector3(0.0, y, 0.0)); k.torus(r, w, n, m); k.pop()
## the gauge's face: a place on it, r out from its middle at the hand's angle a (0 up, + clockwise as you see it)
static func _on_dial(a: float, r: float, z := 0.0) -> Vector3: return DIAL + Vector3(sin(a) * r, cos(a) * r, z)
static func _arc(k: ArtKit, a0: float, a1: float, r: float, w: float, z: float) -> void:
	var p := PackedVector3Array()
	for i in 13: p.push_back(_on_dial(lerpf(a0, a1, i / 12.0), r, z))
	k.tube(p, w, 6)

static func pot(k: ArtKit) -> void:
	k.paint("8d959d", 0.85, 0.35).lathe(PackedVector2Array([Vector2(0.0, FOOT), Vector2(1.55, FOOT), Vector2(1.74, FOOT + 0.06)]), 40)
	k.paint("e08a4c", 0.55, 0.25).lathe(PackedVector2Array([Vector2(1.74, FOOT + 0.06), Vector2(1.83, FOOT + 0.13), Vector2(1.85, FOOT + 0.36), Vector2(1.8, FOOT + 0.42)]), 44)   # (its copper bottom)
	k.paint(STEEL, 0.5, 0.22).lathe(PackedVector2Array([Vector2(1.8, FOOT + 0.42), Vector2(1.9, FOOT + 0.52), Vector2(R, FOOT + 0.82), Vector2(R + 0.02, 1.75), Vector2(R, RIM - 0.3), Vector2(R + 0.1, RIM - 0.2), Vector2(R + 0.15, RIM - 0.1), Vector2(R + 0.14, RIM), Vector2(R - 0.1, RIM), Vector2(R - 0.15, RIM - 0.45)]), 48)
	k.paint("b9c1ca", 0.6, 0.25); _ring(k, 1.98, R + 0.02, 0.028, 48, 5); _ring(k, FOOT + 0.86, R + 0.012, 0.022, 48, 5)
	k.paint("33242a", 0.0, 0.55); _ring(k, RIM + 0.04, R - 0.02, 0.105, 44, 7)   # (the rubber ring: its lip)
	for i in 7: var a := (i - 3) * 0.29; k.at(Vector3(sin(a) * (R - 0.16), RIM + 0.17, cos(a) * (R - 0.16)), Vector3(-0.08, a, 0.0)); k.paint(TOOTH, 0.0, 0.22).rbox(Vector3(0.46, 0.36, 0.17), Vector3.ZERO, 0.07, 2); k.pop()
	for s: float in [-1.0, 1.0]:   # its two handles
		k.paint("9aa2aa", 0.88, 0.25).rbox(Vector3(0.24, 0.3, 1.24), Vector3(s * (R + 0.04), 1.95, 0.0), 0.05, 1)
		k.paint(INK, 0.0, 0.38); KkBase.limb(k, [Vector3(s * (R + 0.06), 1.95, -0.5), Vector3(s * (R + 0.42), 2.0, -0.46), Vector3(s * (R + 0.56), 2.01, 0.0), Vector3(s * (R + 0.42), 2.0, 0.46), Vector3(s * (R + 0.06), 1.95, 0.5)], [0.12, 0.15, 0.155, 0.15, 0.12], 5, 10)
	# the gauge on its belly: a brass case, green while it is calm, yellow from half way (cool it now), red
	k.at(DIAL + Vector3(0.0, 0.0, -0.1), Vector3(PI / 2.0, 0.0, 0.0)); k.paint("f0b84a", 0.55, 0.25).lathe(PackedVector2Array([Vector2(0.72, -0.12), Vector2(0.72, 0.1), Vector2(0.67, 0.17), Vector2(0.6, 0.17), Vector2(0.57, 0.1)]), 36); k.paint("fdfcf6", 0.0, 0.4); k.at(Vector3(0.0, 0.02, 0.0)); k.cyl(0.6, 0.6, 0.08, 34); k.pop(); k.pop()
	k.paint("3fae52", 0.0, 0.4); _arc(k, -HAND, -0.06, 0.45, 0.062, 0.02); k.paint("f7c325", 0.0, 0.4); _arc(k, 0.04, 1.2, 0.45, 0.062, 0.02); k.paint("e02a28", 0.0, 0.4); _arc(k, 1.3, HAND, 0.45, 0.062, 0.02)
	k.paint(INK, 0.0, 0.5)
	for i in 9: var a := lerpf(-HAND, HAND, i / 8.0); k.tube(PackedVector3Array([_on_dial(a, 0.3, 0.01), _on_dial(a, 0.37, 0.01)]), 0.014 if i % 2 == 1 else 0.022, 5)
	for i in 4: var a := PI / 4.0 + PI / 2.0 * i; k.paint("8a6a2a", 0.85, 0.35).ball(_on_dial(a, 0.645, 0.07), Vector3(0.045, 0.045, 0.025), 8, 4)
## the gauge's hand, about its hub
static func needle(k: ArtKit) -> void:
	k.paint("d81f22", 0.0, 0.35); KkBase.limb(k, [Vector3(0.0, -0.12, 0.0), Vector3(0.0, 0.1, 0.0), Vector3(0.0, 0.42, 0.0)], [0.045, 0.034, 0.012], 3, 6); k.paint(INK, 0.2, 0.3).ball(Vector3(0.0, 0.0, 0.015), Vector3(0.085, 0.085, 0.05), 14, 6)
## its steel red hot, from its bottom up (a skin a hair wider than the pot: HEAT)
static func hot(k: ArtKit) -> void: k.paint("ffffff").lathe(PackedVector2Array([Vector2(1.76, FOOT + 0.04), Vector2(1.87, FOOT + 0.13), Vector2(1.88, FOOT + 0.36), Vector2(1.93, FOOT + 0.52), Vector2(R + 0.03, FOOT + 0.82), Vector2(R + 0.05, 1.75), Vector2(R + 0.03, RIM - 0.3)]), 40)

## the lid, about its hinge: its upper jaw
static func lid(k: ArtKit) -> void:
	k.at(Vector3(0.0, 0.0, MID))
	k.paint(STEEL, 0.5, 0.22).lathe(PackedVector2Array([Vector2(R - 0.04, -0.02), Vector2(R + 0.19, -0.03), Vector2(R + 0.24, 0.05), Vector2(R + 0.23, 0.17), Vector2(R + 0.12, 0.24)]), 48)
	k.paint(RED, 0.08, 0.16).lathe(PackedVector2Array([Vector2(R + 0.12, 0.24), Vector2(R + 0.02, 0.4), Vector2(1.72, 0.64), Vector2(1.3, 0.83), Vector2(0.8, 0.95), Vector2(0.4, 0.98), Vector2(0.0, 0.985)]), 48)
	k.paint("c9d0d7", 0.45, 0.3).lathe(PackedVector2Array([Vector2(0.0, 0.62), Vector2(1.0, 0.54), Vector2(1.6, 0.3), Vector2(R - 0.04, -0.02)]), 40)   # (its inside)
	k.paint(GOLD, 0.5, 0.2); _ring(k, 0.235, R + 0.13, 0.04, 48, 6); _ring(k, 0.87, 1.2, 0.03, 40, 5)
	for i in 9:   # its teeth over the pot's rim: one of them gold
		var a := (i - 4) * 0.262; var long := 0.5 if i in [1, 7] else 0.4; k.at(Vector3(sin(a) * (R + 0.2), -0.02 - long * 0.42, cos(a) * (R + 0.2)), Vector3(0.05, a, 0.0))
		if i == 6: k.paint(GOLD, 0.5, 0.2)
		else: k.paint(TOOTH, 0.0, 0.2)
		k.rbox(Vector3(0.5, long, 0.16), Vector3.ZERO, 0.075, 2); k.pop()
	for s: float in [-1.0, 1.0]:
		k.paint(INK, 0.0, 0.4).rbox(Vector3(0.42, 0.34, 0.8), Vector3(s * (R + 0.2), 0.24, 0.0), 0.09, 2)   # (the clamps that hold it down)
		k.paint("fffdf6", 0.0, 0.7); KkBase.limb(k, [Vector3(s * 0.05, 0.36, 2.3), Vector3(s * 0.5, 0.24, 2.33), Vector3(s * 1.05, 0.22, 2.12), Vector3(s * 1.55, 0.46, 1.82), Vector3(s * 1.66, 0.78, 1.66), Vector3(s * 1.42, 0.92, 1.72), Vector3(s * 1.28, 0.76, 1.8)], [0.12, 0.2, 0.18, 0.12, 0.085, 0.06, 0.03], 5, 10)   # (its moustache)
		for j in 3: KkBase.limb(k, [Vector3(s * (0.16 + 0.2 * j), 0.4 - 0.03 * j, 2.46 - 0.02 * j), Vector3(s * (0.55 + 0.24 * j), 0.27, 2.47 - 0.1 * j), Vector3(s * (0.95 + 0.26 * j), 0.3 + 0.05 * j, 2.28 - 0.17 * j)], [0.03, 0.045, 0.02], 4, 6)
		KkBase.toon_eye(k, Vector3(s * 0.64, 0.98, 1.3), Vector3(s * 0.2, 0.2, 1.0).normalized(), 0.54, Vector2(-s * 0.2, -0.16), 0.52, "8f1420", s)
		k.paint(INK, 0.0, 0.6); KkBase.limb(k, [Vector3(s * 0.12, 1.24, 1.68), Vector3(s * 0.6, 1.5, 1.6), Vector3(s * 1.12, 1.78, 1.28), Vector3(s * 1.34, 1.76, 1.1)], [0.12, 0.19, 0.14, 0.05], 4, 10)   # (a brow)
	k.pop()
## its eyes shut: a lid down over each, a line of lashes
static func eyelids(k: ArtKit) -> void:
	k.at(Vector3(0.0, 0.0, MID))
	for s: float in [-1.0, 1.0]:
		k.toward(Vector3(s * 0.64, 0.98, 1.3), -Vector3(s * 0.2, 0.2, 1.0).normalized()); k.paint("b81a28", 0.05, 0.3).ball(Vector3(0.0, 0.0, 0.02), Vector3(0.58, 0.64, 0.33), 18, 12)
		k.paint(INK, 0.0, 0.5); KkBase.limb(k, [Vector3(-0.44, -0.12, 0.24), Vector3(0.0, -0.3, 0.32), Vector3(0.44, -0.12, 0.24)], [0.03, 0.045, 0.03], 5, 7)
		for j in 3: k.tube(PackedVector3Array([Vector3((j - 1) * 0.24, -0.27 + 0.05 * absf(j - 1), 0.31), Vector3((j - 1) * 0.32, -0.42 + 0.07 * absf(j - 1), 0.33)]), [0.028, 0.01], 5)
		k.pop()
	k.pop()
## its crown, on the dome's top (from y 0 up)
static func crown(k: ArtKit) -> void:
	k.paint(FUR, 0.0, 0.95); _ring(k, 0.1, 0.92, 0.17, 34, 8)
	for i in 15: var a := TAU * i / 15.0; var o := 0.06 if i % 2 == 0 else -0.04; k.paint(INK, 0.0, 0.9).ball(Vector3(cos(a) * 1.075, 0.12 + o, sin(a) * 1.075), Vector3(0.05, 0.075, 0.05), 6, 5)
	k.paint("9c1626", 0.0, 0.9).ball(Vector3(0.0, 0.3, 0.0), Vector3(0.78, 0.34, 0.78), 24, 10)
	var n := 64; var lo := PackedVector3Array(); var hi := PackedVector3Array(); var lo2 := PackedVector3Array(); var hi2 := PackedVector3Array()
	for i in n:
		var a := TAU * i / n; var z := absf(fposmod(i / 8.0, 1.0) * 2.0 - 1.0); var y := 0.4 + 0.52 * pow(z, 1.25); var r := 0.84 + 0.1 * z; var d := Vector3(sin(a), 0.0, cos(a))
		lo.push_back(d * 0.83 + Vector3(0.0, 0.16, 0.0)); hi.push_back(d * r + Vector3(0.0, y, 0.0)); lo2.push_back(d * 0.77 + Vector3(0.0, 0.16, 0.0)); hi2.push_back(d * (r - 0.05) + Vector3(0.0, y - 0.01, 0.0))
	k.paint(GOLD, 0.5, 0.2); k.grid([lo, hi]); k.grid([hi, hi2]); k.grid([hi2, lo2]); _ring(k, 0.27, 0.85, 0.045, 40, 6); _ring(k, 0.42, 0.855, 0.03, 40, 5)
	for i in 8:
		var a := TAU * i / 8.0; var d := Vector3(sin(a), 0.0, cos(a)); k.paint(GOLD, 0.5, 0.2).ball(d * 0.95 + Vector3(0.0, 0.99, 0.0), Vector3.ONE * 0.1, 12, 8)
		if i != 0: k.paint(["e0243a", "2f7fe0", "2fae5a"][i % 3], 0.1, 0.06).ball(d * 0.88 + Vector3(0.0, 0.56, 0.0), Vector3(0.09, 0.11, 0.09), 12, 8)
	# "왕" on its front
	k.at(Vector3(0.0, 0.55, 0.93), Vector3(-0.08, 0.0, 0.0)); k.at(Vector3.ZERO, Vector3(PI / 2.0, 0.0, 0.0)); k.paint("fff3cf", 0.1, 0.35).cyl(0.3, 0.3, 0.05, 26); k.paint(GOLD, 0.5, 0.2).torus(0.3, 0.035, 28, 6); k.pop(); k.paint("b0152a", 0.0, 0.4)
	for q: Array in [[Vector3(-0.07, 0.13, 0.04), 0.065], [Vector3(0.0, -0.15, 0.04), 0.07]]: k.at(q[0], Vector3(PI / 2.0, 0.0, 0.0)); k.torus(q[1], 0.02, 18, 5); k.pop()
	for q: Array in [[Vector3(-0.07, 0.05, 0.04), Vector3(-0.07, -0.015, 0.04)], [Vector3(-0.19, -0.02, 0.04), Vector3(0.06, -0.02, 0.04)], [Vector3(0.12, 0.2, 0.04), Vector3(0.12, -0.05, 0.04)], [Vector3(0.12, 0.08, 0.04), Vector3(0.2, 0.08, 0.04)]]: k.tube(PackedVector3Array([q[0], q[1]]), 0.021, 6)
	k.pop()
## the weight on the vent, in the crown's middle (from the vent up)
static func weight(k: ArtKit) -> void:
	k.paint("caa04a", 0.88, 0.25).cyl(0.12, 0.12, 0.3, 14); k.at(Vector3(0.0, 0.2, 0.0)); k.paint(INK, 0.1, 0.3).lathe(PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.27, 0.0), Vector2(0.33, 0.06), Vector2(0.33, 0.3), Vector2(0.27, 0.42), Vector2(0.15, 0.48), Vector2(0.0, 0.49)]), 28)
	k.paint("fdfcf6", 0.0, 0.4); _ring(k, 0.17, 0.332, 0.022, 28, 5); k.paint("e0243a", 0.0, 0.25).ball(Vector3(0.0, 0.5, 0.0), Vector3(0.12, 0.09, 0.12), 14, 8)
	for i in 6: var a := TAU * i / 6.0; k.paint("3a3840", 0.3, 0.3).ball(Vector3(cos(a) * 0.31, 0.32, sin(a) * 0.31), Vector3(0.035, 0.035, 0.035), 6, 4)
	k.pop()
static func rice(k: ArtKit) -> void:
	k.paint("fbfaf3", 0.0, 0.8).lathe(PackedVector2Array([Vector2(R - 0.13, RIM - 0.34), Vector2(1.6, RIM - 0.04), Vector2(1.05, RIM + 0.16), Vector2(0.4, RIM + 0.26), Vector2(0.0, RIM + 0.27)]), 32)
	for i in 120:
		var r := 1.72 * sqrt((i + 0.5) / 120.0); var a := 2.399 * i; var y := RIM + 0.28 - 0.17 * r * r * 0.72; var bean := i % 13 == 5
		k.at(Vector3(cos(a) * r, y, sin(a) * r), Vector3(0.4 * sin(i * 1.7), i * 1.3, 0.3 * cos(i * 2.1)))
		if bean: k.paint("5b2740", 0.0, 0.3).ball(Vector3.ZERO, Vector3(0.14, 0.1, 0.1), 10, 6)
		else: k.paint("ffffff" if i % 3 != 0 else "f1eddc", 0.0, 0.6).ball(Vector3.ZERO, Vector3(0.155, 0.062, 0.07), 7, 4)
		k.pop()
## its soft heart: a glowing dumpling of a thing that screws its eyes up at the light (groups 1 and 2 glow)
static func core(k: ArtKit) -> void:
	k.paint("ff6a1a", 0.0, 0.35, ArtKit.PLAIN, 1, 1.0).ball(Vector3.ZERO, Vector3(0.74, 0.66, 0.72), 28, 18); k.paint("ffc23a", 0.0, 0.35, ArtKit.PLAIN, 2, 1.0).ball(Vector3(0.0, 0.06, 0.05), Vector3(0.6, 0.64, 0.68), 26, 16)
	for i in 7: var a := TAU * i / 7.0; KkBase.limb(k, [Vector3(cos(a) * 0.3, 0.6, sin(a) * 0.3), Vector3(cos(a + 0.4) * 0.14, 0.74, sin(a + 0.4) * 0.14), Vector3(0.0, 0.8, 0.0)], [0.1, 0.075, 0.05], 3, 7)
	k.paint("4a1208", 0.0, 0.5)
	for s: float in [-1.0, 1.0]: k.tube(PackedVector3Array([Vector3(s * 0.36, 0.26, 0.62), Vector3(s * 0.17, 0.17, 0.71), Vector3(s * 0.36, 0.07, 0.67)]), 0.036, 6)
	k.at(Vector3(0.0, -0.06, 0.725), Vector3(PI / 2.0, 0.0, 0.0)); k.torus(0.075, 0.03, 14, 5); k.pop()
	for s: float in [-1.0, 1.0]: k.paint("ff4a5e", 0.0, 0.5, ArtKit.PLAIN, 1, 0.6).ball(Vector3(s * 0.46, 0.0, 0.54), Vector3(0.1, 0.06, 0.05), 9, 5)

## a length of ribbed hose, from its top down
static func hose(k: ArtKit, l: float) -> void:
	k.paint("2c2a30", 0.0, 0.6).tube(PackedVector3Array([Vector3.ZERO, Vector3(0.0, -l, 0.0)]), 0.125, 12); k.paint("45424b", 0.0, 0.5)
	for i in int(l / 0.11): _ring(k, -0.06 - 0.11 * i, 0.125, 0.036, 14, 5)
## an oven glove, from its cuff down; s: its thumb's side
static func mitt(k: ArtKit, s: float) -> void:
	k.paint(FUR, 0.0, 0.9).lathe(PackedVector2Array([Vector2(0.2, -0.2), Vector2(0.29, -0.18), Vector2(0.3, 0.02), Vector2(0.24, 0.08), Vector2(0.12, 0.08)]), 20)
	k.paint("e0332c", 0.0, 0.85).ball(Vector3(0.0, -0.5, 0.02), Vector3(0.36, 0.44, 0.26), 20, 13); KkBase.limb(k, [Vector3(s * 0.2, -0.32, 0.08), Vector3(s * 0.42, -0.42, 0.18), Vector3(s * 0.42, -0.6, 0.26)], [0.15, 0.15, 0.1], 4, 10)
	k.paint("fff1dc", 0.0, 0.85)
	for q: Vector3 in [Vector3(-0.14, -0.36, 0.0), Vector3(0.12, -0.5, 0.0), Vector3(-0.12, -0.66, 0.0)]: k.ball(Vector3(q.x, q.y, 0.02 + 0.26 * sqrt(maxf(0.0, 1.0 - pow(q.x / 0.36, 2.0) - pow((q.y + 0.5) / 0.44, 2.0)))), Vector3(0.055, 0.055, 0.02), 9, 4)
## the rice paddle, from where it is held up
static func paddle(k: ArtKit) -> void:
	k.paint("e9b978", 0.0, 0.5); KkBase.limb(k, [Vector3(0.0, -0.42, 0.0), Vector3(0.0, 0.1, 0.0), Vector3(0.0, 0.95, 0.0)], [0.12, 0.09, 0.11], 3, 10)
	var p := PackedVector2Array()
	for i in 30: var a := TAU * i / 30.0; p.push_back(Vector2(sin(a) * 0.54 * (1.0 - 0.13 * cos(a + PI)), 1.6 - cos(a) * 0.78))
	k.extrude(p, 0.13, 0.045, 2)
	for i in 11: var a := 2.399 * i; var r := 0.12 * sqrt(i); k.at(Vector3(cos(a) * r, 1.72 + sin(a) * r, 0.085), Vector3(0.0, 0.0, a * 1.7)); k.paint("ffffff", 0.0, 0.6).ball(Vector3.ZERO, Vector3(0.12, 0.05, 0.05), 7, 4); k.pop()
## a leg in a three-striped slipper, from its hip (y 0 on the ground)
static func leg(k: ArtKit) -> void:
	k.paint("aab2ba", 0.88, 0.25); KkBase.limb(k, [Vector3(0.0, 0.78, -0.02), Vector3(0.0, 0.45, 0.0), Vector3(0.0, 0.22, 0.0)], [0.27, 0.2, 0.24], 3, 14); _ring(k, 0.44, 0.215, 0.035, 18, 5)
	k.paint("e6eaee", 0.7, 0.25).ball(Vector3(0.0, 0.24, 0.3), Vector3(0.34, 0.19, 0.58), 18, 10)
	k.paint(INK, 0.0, 0.7).rbox(Vector3(0.84, 0.15, 1.5), Vector3(0.0, 0.075, 0.26), 0.07, 2); k.paint("3a3740", 0.0, 0.8).rbox(Vector3(0.74, 0.03, 1.38), Vector3(0.0, 0.155, 0.26), 0.012, 1)
	k.at(Vector3(0.0, 0.12, 0.42), Vector3(PI / 2.0 - 0.18, 0.0, 0.0)); k.push(Transform3D(Basis().scaled(Vector3(1.0, 3.1, 0.92)), Vector3.ZERO)); k.paint(INK, 0.0, 0.45).torus(0.4, 0.075, 18, 7, PI, TAU); k.pop()
	for j in 3: k.at(Vector3(0.0, (j - 1) * 0.135, 0.0)); k.push(Transform3D(Basis().scaled(Vector3(1.0, 1.0, 0.92)), Vector3.ZERO)); k.paint("ffffff", 0.0, 0.4).torus(0.445, 0.04, 18, 5, PI, TAU); k.pop(); k.pop()
	k.pop()
## its cape, from its collar down (y 0 the collar's), round behind it
static func cape(k: ArtKit) -> void:
	var rings: Array = []; var nu := 33; var h := 1.92
	for j in 10:
		var v := j / 9.0; var ring := PackedVector3Array()
		for q in nu: var u := float(q) / (nu - 1) - 0.5; var a := PI + u * (2.3 + 0.35 * v); var r := R + 0.2 + 0.62 * pow(v, 1.3) + 0.075 * sin(u * 34.0) * v; ring.push_back(Vector3(sin(a) * r, -h * v, cos(a) * r))
		rings.push_back(ring)
	k.paint("b3162a", 0.0, 0.75).grid(rings, false, true, [], PackedFloat32Array(), false, Vector3(0.0, 0.0, -1.0))
	var foot: PackedVector3Array = rings[9]
	for q in nu: k.paint(FUR, 0.0, 0.95).ball(foot[q] + Vector3(0.0, 0.03, 0.0), Vector3(0.14, 0.15, 0.13), 8, 6)
	for s in 2:
		for j in range(1, 9): k.ball((rings[j] as PackedVector3Array)[0 if s == 0 else nu - 1], Vector3(0.12, 0.15, 0.12), 8, 6)
	for q in range(1, nu, 3): var d := Vector3(foot[q].x, 0.0, foot[q].z).normalized(); k.paint(INK, 0.0, 0.9).ball(foot[q] + d * 0.12 + Vector3(0.0, 0.05, 0.0), Vector3(0.035, 0.06, 0.035), 6, 4)
	var col := PackedVector3Array()   # (the collar)
	for q in 21: var a := PI + (q / 20.0 - 0.5) * 2.5; col.push_back(Vector3(sin(a) * (R + 0.26), 0.06, cos(a) * (R + 0.26)))
	k.paint(FUR, 0.0, 0.95).tube(col, 0.2, 10)
	for q in range(1, 20, 2): var c := col[q]; var d := Vector3(c.x, 0.0, c.z).normalized(); k.paint(INK, 0.0, 0.9).ball(c + d * 0.18 + Vector3(0.0, 0.07 * (1 if q % 4 == 1 else -1), 0.0), Vector3(0.045, 0.075, 0.045), 6, 4)
	for s: float in [-1.0, 1.0]: var a := PI + s * 1.25; k.paint(GOLD, 0.5, 0.2).ball(Vector3(sin(a) * (R + 0.3), 0.06, cos(a) * (R + 0.3)), Vector3(0.17, 0.17, 0.17), 14, 9)
static func grain(k: ArtKit) -> void: k.paint("ffffff", 0.0, 0.6).ball(Vector3.ZERO, Vector3(0.2, 0.085, 0.09), 8, 5)

const HEAT := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, fog_disabled;
uniform float amount = 0.0;
varying float h;
void vertex() { h = clamp((VERTEX.y - 0.7) / 1.4, 0.0, 1.0); }
void fragment() {
	float g = clamp(amount * 1.75 - h * (1.3 - amount * 0.45), 0.0, 1.0);
	vec3 c = mix(vec3(0.75, 0.03, 0.0), vec3(1.0, 0.36, 0.05), g);
	ALBEDO = c * g * g * 0.8;
}
"""
static var _hs: Shader = null
static func heat_mat() -> ShaderMaterial:
	if _hs == null: _hs = Shader.new(); _hs.code = HEAT
	var m := ShaderMaterial.new(); m.shader = _hs; return m
static func core_mat() -> ShaderMaterial: return RaceArt.mat(false, {1: [Color("ff4a08"), 1.1], 2: [Color("ffb01e"), 1.3]})
