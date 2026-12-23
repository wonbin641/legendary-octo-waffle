class_name DipArt
extends RefCounted
## The kitchen's dipping birds (1.101.0): the glass toy that nods into its cup, as tall as a house to you: a red draught in a
## glass bulb and neck, a felt head with a long beak and a hat, hung on an axle between two legs, and its cup before it.
## Three: a top hat, a straw boater, a party hat

const N := 3
const LOOKS := [
	{"id": "red", "name": "중산모 새", "head": "d62a20", "beak": "f6b21e", "hat": "1f222b", "band": "f2c230", "leg": "2f62b8", "tail": ["f2c230", "2f62b8", "d62a20"]},
	{"id": "blue", "name": "밀짚모자 새", "head": "2f6fd8", "beak": "ff8a1e", "hat": "efd79a", "band": "d8392f", "leg": "d8392f", "tail": ["ffffff", "d8392f", "2f6fd8"]},
	{"id": "green", "name": "고깔모자 새", "head": "2f9a4c", "beak": "f6c81e", "hat": "8f35c0", "band": "ffd42a", "leg": "f0862a", "tail": ["8f35c0", "ffd42a", "2f9a4c"]}]
const P := 1.9                    # how high its axle is
const LONG := 1.75                # its neck, from the axle to its head
const BEAK := 0.95                # its beak's tip, from the middle of its head
const BULB := -1.12               # its bulb, below the axle
const CUP_AT := 1.72; const CUP_H := 1.45; const CUP_R := 0.64
const RED := "e8122a"

static func key(i: int) -> String: return "kk_dip_" + str(LOOKS[posmod(i, N)].id)
static func stand(k: ArtKit, i: int) -> void:   # (from the ground up)
	var c := str(LOOKS[i].leg); var d := Color(c).darkened(0.25)
	for s: float in [-1.0, 1.0]:
		k.paint(c, 0.0, 0.3); k.at(Vector3(s * 0.62, 0.0, 0.0)); KkBase.limb(k, [Vector3(0.0, P + 0.06, 0.0), Vector3(0.0, 1.2, -0.05), Vector3(0.0, 0.5, -0.04), Vector3(0.0, 0.13, 0.0)], [0.1, 0.085, 0.09, 0.12], 4, 10)
		for t: float in [-0.42, 0.0, 0.42]: KkBase.limb(k, [Vector3(0.0, 0.12, -0.02), Vector3(sin(t) * 0.42, 0.11, 0.42), Vector3(sin(t) * 0.78, 0.07, 0.78)], [0.12, 0.09, 0.055], 3, 8); k.ball(Vector3(sin(t) * 0.8, 0.08, 0.8), Vector3(0.09, 0.075, 0.12), 9, 6)
		k.tube(PackedVector3Array([Vector3(0.0, 0.12, 0.0), Vector3(0.0, 0.07, -0.42)]), [0.1, 0.05], 8)
		k.paint(d, 0.0, 0.3).ball(Vector3(0.0, P + 0.02, 0.0), Vector3(0.15, 0.17, 0.17), 13, 9); k.paint("d9dee6", 0.85, 0.2).ball(Vector3(s * 0.13, P, 0.0), Vector3(0.05, 0.075, 0.075), 10, 6); k.pop()
	k.paint(c, 0.0, 0.3).tube(PackedVector3Array([Vector3(-0.62, 0.62, -0.05), Vector3(0.62, 0.62, -0.05)]), 0.06, 8); k.paint("c9d0d8", 0.88, 0.2).tube(PackedVector3Array([Vector3(-0.62, P, 0.0), Vector3(0.62, P, 0.0)]), 0.045, 9)
## what swings on the axle and does not stretch: its bulb's draught, the clamp round its neck, its tail (about the axle)
static func swing(k: ArtKit, i: int) -> void:
	k.paint("d9dee6", 0.85, 0.2); k.at(Vector3.ZERO); k.cyl(0.2, 0.2, 0.16, 16); k.pop(); k.at(Vector3(0.0, -0.08, 0.0)); k.torus(0.18, 0.04, 18, 6); k.pop()
	var t: Array = LOOKS[i].tail
	for j in 5:   # (three feathers' colours in a fan, stuck on behind)
		var a := (j - 2) * 0.34; k.at(Vector3(0.0, BULB - 0.05, -0.46), Vector3(-0.5, 0.0, 0.0)); k.at(Vector3.ZERO, Vector3(0.0, 0.0, a)); k.paint(t[j % 3], 0.0, 0.8).ball(Vector3(0.0, 0.42, 0.02 * absf(j - 2.0)), Vector3(0.105, 0.44, 0.028), 11, 9); k.paint(Color(str(t[j % 3])).darkened(0.35), 0.0, 0.7).tube(PackedVector3Array([Vector3(0.0, 0.0, 0.026), Vector3(0.0, 0.76, 0.03)]), 0.012, 4); k.pop(); k.pop()
static func draught(k: ArtKit) -> void:   # (the red in its bulb)
	k.paint(RED, 0.0, 0.06, ArtKit.PLAIN, 1, 1.0).ball(Vector3(0.0, BULB, 0.0), Vector3(0.44, 0.42, 0.44), 20, 13)
static func column(k: ArtKit) -> void: k.paint(RED, 0.0, 0.06, ArtKit.PLAIN, 1, 1.0); k.at(Vector3.ZERO); k.cyl(0.088, 0.088, 1.0, 12); k.pop()   # (a metre of it, up its neck)
static func bulb(k: ArtKit) -> void:   # (glass)
	k.paint("ffffff", 0.0, 0.05).ball(Vector3(0.0, BULB, 0.0), Vector3(0.52, 0.5, 0.52), 22, 14); k.at(Vector3(0.0, BULB + 0.44, 0.0)); k.cyl(0.135, 0.13, -BULB - 0.44, 14); k.pop()
static func neck(k: ArtKit) -> void: k.paint("ffffff", 0.0, 0.05); k.cyl(0.13, 0.13, 1.0, 14)
static func head(k: ArtKit, i: int) -> void:   # (about the top of its neck, its beak along +z)
	var L: Dictionary = LOOKS[i]; k.paint(L.band, 0.0, 0.5); k.at(Vector3(0.0, -0.36, 0.0)); k.torus(0.17, 0.065, 20, 8); k.pop()
	for s: float in [-1.0, 1.0]: k.ball(Vector3(s * 0.2, -0.38, 0.17), Vector3(0.17, 0.11, 0.07), 11, 7)   # (a bow at its throat)
	k.paint(L.hat, 0.0, 0.5).ball(Vector3(0.0, -0.38, 0.2), Vector3(0.07, 0.08, 0.07), 9, 6); k.paint(L.head, 0.0, 0.95).ball(Vector3(0.0, 0.08, 0.02), Vector3(0.42, 0.44, 0.44), 22, 15)
	for j in 26:   # (its felt)
		var a := 2.399 * j; var y := 1.0 - 2.0 * (j + 0.5) / 26.0; var r := sqrt(1.0 - y * y); var q := Vector3(cos(a) * r, y, sin(a) * r)
		if q.z < 0.6: k.ball(Vector3(0.0, 0.08, 0.02) + q * Vector3(0.405, 0.425, 0.425), Vector3.ONE * 0.075, 7, 5)
	k.paint(L.beak, 0.0, 0.3); KkBase.limb(k, [Vector3(0.0, 0.08, 0.36), Vector3(0.0, 0.08, 0.6), Vector3(0.0, 0.04, 0.84), Vector3(0.0, -0.02, BEAK)], [0.175, 0.12, 0.06, 0.012], 4, 12)
	k.paint(Color(str(L.beak)).darkened(0.3), 0.0, 0.4); KkBase.limb(k, [Vector3(-0.15, 0.03, 0.4), Vector3(-0.07, 0.02, 0.66), Vector3(0.0, 0.0, 0.87)], [0.014, 0.012, 0.006], 3, 5); KkBase.limb(k, [Vector3(0.15, 0.03, 0.4), Vector3(0.07, 0.02, 0.66), Vector3(0.0, 0.0, 0.87)], [0.014, 0.012, 0.006], 3, 5)
	for s: float in [-1.0, 1.0]: KkBase.toon_eye(k, Vector3(s * 0.2, 0.25, 0.36), Vector3(s * 0.45, 0.25, 1.0).normalized(), 0.125, Vector2(-s * 0.16, -0.14), 0.5, Color(str(L.head)).darkened(0.35), s)
	var hat := str(L.hat); var band := str(L.band)
	match str(L.id):
		"red": k.at(Vector3(0.0, 0.46, -0.03), Vector3(-0.1, 0.0, 0.0)); k.paint(hat, 0.0, 0.5).cyl(0.47, 0.47, 0.045, 28); k.lathe(PackedVector2Array([Vector2(0.32, 0.03), Vector2(0.29, 0.3), Vector2(0.325, 0.6), Vector2(0.315, 0.625), Vector2(0.0, 0.625)]), 26); k.paint(band, 0.0, 0.5); k.at(Vector3(0.0, 0.07, 0.0)); k.cyl(0.322, 0.31, 0.12, 26); k.pop(); k.pop()
		"blue":
			k.at(Vector3(0.0, 0.45, -0.03), Vector3(-0.12, 0.0, 0.08)); k.paint(hat, 0.0, 0.8).cyl(0.54, 0.54, 0.05, 28); k.at(Vector3(0.0, 0.04, 0.0)); k.cyl(0.33, 0.33, 0.24, 26); k.pop(); k.paint(band, 0.0, 0.6); k.at(Vector3(0.0, 0.06, 0.0)); k.cyl(0.338, 0.338, 0.1, 26); k.pop()
			for r: float in [0.41, 0.48]: k.paint("d8b468", 0.0, 0.8); k.at(Vector3(0.0, 0.05, 0.0)); k.torus(r, 0.01, 28, 4); k.pop()
			k.pop()
		"green":
			k.at(Vector3(0.0, 0.42, -0.04), Vector3(-0.12, 0.0, -0.1)); k.paint(hat, 0.0, 0.5).lathe(PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.33, 0.0), Vector2(0.0, 0.84)]), 24)
			for j in 12: var a := 2.399 * j; var y := 0.08 + 0.58 * j / 12.0; var r := 0.33 * (1.0 - y / 0.84); k.paint([band, "ff5a8a", "ffffff"][j % 3], 0.0, 0.5).ball(Vector3(cos(a) * r, y, sin(a) * r), Vector3.ONE * 0.05, 8, 5)
			for j in 10: var a := TAU * j / 10.0; k.paint(band, 0.0, 0.8).ball(Vector3(cos(a) * 0.05, 0.86 + 0.03 * (j % 2), sin(a) * 0.05), Vector3(0.06, 0.06, 0.06), 6, 4)
			k.pop()
## its cup, on what it stands on
static func cup_glass(k: ArtKit) -> void:
	k.paint("ffffff", 0.0, 0.05).lathe(PackedVector2Array([Vector2(0.0, 0.02), Vector2(0.5, 0.02), Vector2(0.52, 0.06), Vector2(0.62, CUP_H - 0.02), Vector2(0.635, CUP_H), Vector2(0.6, CUP_H), Vector2(0.57, CUP_H - 0.03)]), 26)
static func cup_water(k: ArtKit) -> void: k.paint("ffffff", 0.0, 0.05).lathe(PackedVector2Array([Vector2(0.0, 0.1), Vector2(0.49, 0.1), Vector2(0.575, 1.16), Vector2(0.0, 1.16)]), 24)
static func cup_things(k: ArtKit) -> void:
	k.paint("e6eef4", 0.1, 0.1); k.at(Vector3(0.0, 0.055, 0.0)); k.torus(0.5, 0.035, 26, 6); k.pop(); k.at(Vector3(0.0, CUP_H, 0.0)); k.torus(0.615, 0.022, 28, 6); k.pop()
	var a := Vector3(0.28, 0.12, 0.1); var b := Vector3(-0.42, 2.05, -0.12)
	for j in 14: k.paint("d8392f" if j % 2 == 0 else "ffffff", 0.0, 0.35).tube(PackedVector3Array([a.lerp(b, j / 14.0), a.lerp(b, (j + 1) / 14.0)]), 0.055, 9)
	k.at(Vector3(0.62, CUP_H - 0.1, 0.06), Vector3(0.0, 0.0, PI / 2.0)); k.paint("f6d02a", 0.0, 0.5).cyl(0.24, 0.24, 0.05, 20); k.paint("fff6c4", 0.0, 0.4); k.at(Vector3(0.0, -0.004, 0.0)); k.cyl(0.2, 0.2, 0.058, 18); k.pop(); k.paint("f2dc52", 0.0, 0.35)
	for j in 7: var t := TAU * j / 7.0; k.at(Vector3(cos(t) * 0.11, 0.025, sin(t) * 0.11), Vector3(0.0, -t, 0.0)); k.ball(Vector3.ZERO, Vector3(0.07, 0.033, 0.036), 8, 4); k.pop()
	k.pop()
static func shard(k: ArtKit, j: int) -> void: var p := PackedVector2Array([Vector2(-0.2, -0.12), Vector2(0.16 + 0.03 * j, -0.17), Vector2(0.22, 0.09), Vector2(-0.02 - 0.02 * j, 0.22)]); k.paint("ffffff", 0.0, 0.05).extrude(p, 0.03, 0.0, 1)

static var _g: ShaderMaterial = null
static func glass_mat() -> ShaderMaterial:
	if _g == null: _g = RaceArt.glass(Color(0.86, 0.95, 1.0, 0.13))
	return _g
static var _n: ShaderMaterial = null
static func neck_mat() -> ShaderMaterial:   # (thicker glass: a neck you can see from across the room, full or not)
	if _n == null: _n = RaceArt.glass(Color(0.74, 0.88, 1.0, 0.42))
	return _n
static var _w: ShaderMaterial = null
static func water_mat() -> ShaderMaterial:
	if _w == null: _w = RaceArt.glass(Color(0.36, 0.72, 0.95, 0.5), -1)
	return _w
static func red_mat() -> ShaderMaterial: return RaceArt.mat(false, {1: [Color("ff1a2c"), 0.12]})
