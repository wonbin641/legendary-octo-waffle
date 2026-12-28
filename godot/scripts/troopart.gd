class_name TroopArt
## The soldiers and guards of stage 8's two new places ((다음 버전), the owner's: the palace, and the 내무반 "주인공과 다른 군인들이
## 사는곳"): the hero's own body (HeroArt: its bones, its head, its way of moving) in other clothes. The North's palace guard: olive
## dress, a peaked cap with its red band, a white belt with a strap over the shoulder. The South's: field dress, or the grey
## T-shirt of the barracks. And the rifles they carry, made of ArtKit shapes.

const KINDS := ["guard", "guard2", "guard3", "guard4", "rok1", "rok2", "rok3", "rok4", "rokw", "pt1", "pt2", "pt3", "pt4", "pt5", "ptw", "staff1", "staff2", "staff3", "clerk1", "clerk2"]
const GUARDS := ["guard", "guard2", "guard3", "guard4"]
const _OF := {   # of: whose head and size; wear: what they have on; and each his own face: cut (HeroArt._cut), jaw, nose, cheek, eyes (long, open, slant), brows (up, rising), glasses
	"guard": {"of": "man", "wear": "guard", "cloth": HeroArt.R_PANTS, "shirt": Color("57523a"), "pants": Color("4b4632"), "boot": Color("141312"), "glove": Color("e4e1d8"), "skin": Color("bd8a66"), "jaw": 0.98, "brow": 1.0, "cut": "crew", "eyes": Vector3(1.0, 0.8, 0.06)},
	"guard2": {"of": "man", "wear": "guard", "cloth": HeroArt.R_PANTS, "shirt": Color("57523a"), "pants": Color("4b4632"), "boot": Color("141312"), "glove": Color("e4e1d8"), "skin": Color("a87552"), "jaw": 1.14, "brow": 1.5, "head_k": Vector3(1.07, 0.96, 1.0), "nose": 1.2, "cheek": 1.12, "cut": "crew", "brows": Vector2(-0.0022, 0.004), "eyes": Vector3(0.95, 0.7, 0.0)},
	"guard3": {"of": "man", "wear": "guard", "cloth": HeroArt.R_PANTS, "shirt": Color("57523a"), "pants": Color("4b4632"), "boot": Color("141312"), "glove": Color("e4e1d8"), "skin": Color("cb9a74"), "jaw": 0.86, "brow": 0.7, "head_k": Vector3(0.93, 1.05, 0.98), "nose": 0.95, "cheek": 0.9, "cut": "crew", "brows": Vector2(0.002, -0.003), "eyes": Vector3(1.08, 0.95, 0.12)},
	"guard4": {"of": "man", "wear": "guard", "cloth": HeroArt.R_PANTS, "shirt": Color("57523a"), "pants": Color("4b4632"), "boot": Color("141312"), "glove": Color("e4e1d8"), "skin": Color("96694a"), "jaw": 1.04, "brow": 1.2, "head_k": Vector3(1.02, 1.03, 1.02), "nose": 1.1, "cheek": 1.22, "stubble": 0.7, "hair": Color("4a4642"), "cut": "crew", "brows": Vector2(0.0, -0.006), "eyes": Vector3(0.92, 0.75, -0.14)},
	"rok1": {"of": "man", "wear": "field", "cloth": HeroArt.R_CAMO, "shirt": Color("626a50"), "pants": Color("626a50"), "boot": Color("231e1a"), "glove": Color("c08d6a"), "cut": "crew"},
	"rok2": {"of": "man", "wear": "field", "cloth": HeroArt.R_CAMO, "shirt": Color("626a50"), "pants": Color("626a50"), "boot": Color("231e1a"), "skin": Color("d4a27e"), "glove": Color("d4a27e"), "jaw": 0.86, "nose": 0.88, "head_k": Vector3(0.95, 1.02, 0.98), "brow": 0.7, "cheek": 0.9, "k": 0.97, "cut": "fringe", "hair": Color("2a1d15"), "eyes": Vector3(1.08, 1.15, 0.04), "brows": Vector2(0.0022, 0.0)},
	"rok3": {"of": "man", "wear": "field", "cloth": HeroArt.R_CAMO, "shirt": Color("626a50"), "pants": Color("626a50"), "boot": Color("231e1a"), "skin": Color("a9764f"), "glove": Color("a9764f"), "jaw": 1.16, "nose": 1.16, "head_k": Vector3(1.07, 0.97, 1.01), "brow": 1.5, "cheek": 1.15, "k": 1.02, "stubble": 0.6, "cut": "flat", "eyes": Vector3(0.95, 0.72, 0.0), "brows": Vector2(-0.002, 0.003)},
	"rok4": {"of": "man", "wear": "field", "cloth": HeroArt.R_CAMO, "shirt": Color("626a50"), "pants": Color("626a50"), "boot": Color("231e1a"), "skin": Color("c79468"), "glove": Color("c79468"), "jaw": 0.95, "nose": 1.08, "head_k": Vector3(0.95, 1.06, 1.0), "brow": 1.0, "cheek": 1.2, "k": 1.03, "cut": "part", "eyes": Vector3(1.05, 0.8, 0.13), "brows": Vector2(0.0, 0.004)},
	"pt1": {"of": "man", "wear": "pt", "cloth": HeroArt.R_PANTS, "shirt": Color("74786f"), "pants": Color("2c3128"), "boot": Color("3b3f45"), "glove": Color("c08d6a"), "cut": "flat", "cheek": 1.1, "eyes": Vector3(1.0, 0.8, -0.08), "brow": 1.4},
	"pt2": {"of": "man", "wear": "pt", "cloth": HeroArt.R_PANTS, "shirt": Color("74786f"), "pants": Color("2c3128"), "boot": Color("3b3f45"), "skin": Color("d9ab88"), "glove": Color("d9ab88"), "jaw": 0.9, "nose": 0.9, "head_k": Vector3(0.96, 1.02, 1.0), "brow": 0.7, "k": 0.98, "cut": "part", "glasses": true, "eyes": Vector3(1.0, 0.95, 0.0)},
	"pt3": {"of": "man", "wear": "pt", "cloth": HeroArt.R_PANTS, "shirt": Color("74786f"), "pants": Color("2c3128"), "boot": Color("3b3f45"), "skin": Color("b8855c"), "glove": Color("b8855c"), "jaw": 1.18, "nose": 1.05, "head_k": Vector3(1.1, 0.96, 1.03), "brow": 1.1, "cheek": 1.3, "k": 0.97, "cut": "crew", "eyes": Vector3(0.9, 0.7, 0.05), "brows": Vector2(0.0015, -0.004)},
	"pt4": {"of": "man", "wear": "pt", "cloth": HeroArt.R_PANTS, "shirt": Color("74786f"), "pants": Color("2c3128"), "boot": Color("3b3f45"), "skin": Color("cf9d78"), "glove": Color("cf9d78"), "jaw": 0.84, "nose": 0.95, "head_k": Vector3(0.93, 1.04, 0.97), "brow": 0.8, "cheek": 0.88, "cut": "fringe", "eyes": Vector3(1.12, 1.1, 0.1)},
	"pt5": {"of": "man", "wear": "pt", "cloth": HeroArt.R_PANTS, "shirt": Color("74786f"), "pants": Color("2c3128"), "boot": Color("3b3f45"), "skin": Color("a87552"), "glove": Color("a87552"), "jaw": 1.02, "nose": 1.18, "head_k": Vector3(1.0, 1.04, 1.02), "brow": 1.6, "cheek": 1.05, "k": 1.03, "stubble": 0.8, "cut": "thin", "eyes": Vector3(0.96, 0.8, -0.1), "brows": Vector2(-0.0015, 0.0)},
	"staff1": {"of": "man", "wear": "pt", "cloth": HeroArt.R_PANTS, "shirt": Color("e9e6dd"), "pants": Color("1c1c20"), "boot": Color("121214"), "glove": Color("f2f2ee"), "skin": Color("cb9a74"), "jaw": 0.9, "head_k": Vector3(0.97, 1.03, 1.0), "cut": "part", "eyes": Vector3(1.0, 1.1, 0.0)},   # (the palace's: who serve in the banquet hall, and the war room's clerks)
	"staff2": {"of": "man", "wear": "pt", "cloth": HeroArt.R_PANTS, "shirt": Color("e9e6dd"), "pants": Color("1c1c20"), "boot": Color("121214"), "glove": Color("f2f2ee"), "skin": Color("b8855c"), "jaw": 1.1, "head_k": Vector3(1.06, 0.98, 1.0), "cheek": 1.2, "cut": "thin", "hair": Color("56524c"), "eyes": Vector3(0.92, 0.85, -0.1)},
	"staff3": {"of": "man", "wear": "pt", "cloth": HeroArt.R_PANTS, "shirt": Color("e9e6dd"), "pants": Color("1c1c20"), "boot": Color("121214"), "glove": Color("f2f2ee"), "skin": Color("d4a27e"), "jaw": 0.85, "head_k": Vector3(0.94, 1.02, 0.98), "k": 0.97, "cut": "fringe", "eyes": Vector3(1.1, 1.15, 0.05)},
	"clerk1": {"of": "man", "wear": "field", "cloth": HeroArt.R_PANTS, "shirt": Color("6a6444"), "pants": Color("5a5539"), "boot": Color("141312"), "glove": Color("c79468"), "skin": Color("c79468"), "jaw": 0.92, "head_k": Vector3(0.95, 1.04, 1.0), "cut": "part", "glasses": true},
	"clerk2": {"of": "man", "wear": "field", "cloth": HeroArt.R_PANTS, "shirt": Color("6a6444"), "pants": Color("5a5539"), "boot": Color("141312"), "glove": Color("a87552"), "skin": Color("a87552"), "jaw": 1.12, "head_k": Vector3(1.05, 0.98, 1.0), "nose": 1.12, "cheek": 1.15, "brow": 1.4, "cut": "crew", "eyes": Vector3(0.95, 0.8, 0.0)},
	"rokw": {"of": "woman", "wear": "field", "cloth": HeroArt.R_CAMO, "shirt": Color("626a50"), "pants": Color("626a50"), "boot": Color("231e1a"), "glove": Color("d3a180")},
	"ptw": {"of": "woman", "wear": "pt", "cloth": HeroArt.R_PANTS, "shirt": Color("74786f"), "pants": Color("2c3128"), "boot": Color("3b3f45"), "glove": Color("d3a180")},
}
static var _looks := {}

static func has(kind: String) -> bool: return kind == "leader" or _OF.has(kind)
static func look(kind: String) -> Dictionary:
	if kind == "leader": return LeaderArt.LOOK
	if not _looks.has(kind):
		var o: Dictionary = _OF[kind]; var L: Dictionary = (HeroArt.LOOKS[o.of] as Dictionary).duplicate(); L.stubble = 0.0; L.slack = 0.3; L.merge(o, true); _looks[kind] = L
	return _looks[kind]

## what they wear over the shirt and the trousers (called as the body is made: M the HeroArt.Maker)
static func dress(M: HeroArt.Maker) -> void:
	var b := M.b; var L := M.L; var w: String = L.wear; var S: Array = L.seat; var few := b.q < 0.5; var T: Array = L.torso
	var cloth: int = L.cloth; var man: bool = L.of == "man"; var by: float = 0.0 if man else -0.012
	# the jacket's skirt over the trousers' top (a T-shirt's shorter), the collar
	var deep := 0.86 if w == "guard" else (0.9 if w == "field" else 0.93)
	b.region = cloth; b.col = L.shirt; b.weigh = M._w_seat
	M._loft([[1.075, float(T[2][1]) * 0.97, float(T[2][2]) * 0.97, T[2][3], 2.4], [1.06, float(T[2][1]) + 0.005, float(T[2][2]) + 0.006, T[2][3], 2.4], [0.985, float(S[1][1]) + 0.009, float(S[1][2]) + 0.011, S[1][3], 2.4], [0.93, float(S[2][1]) + 0.01, float(S[2][2]) + 0.013, S[2][3], 2.4],
		[deep, float(S[3][1]) + 0.012, float(S[3][2]) + 0.015, S[3][3], 2.4], [deep - 0.002, float(S[3][1]) - 0.004, float(S[3][2]) - 0.004, S[3][3], 2.4]], b.n(34, 10))
	if few:
		if w == "guard": _cap(M)
		return
	if L.get("glasses", false):   # (black frames: a ring before each eye, the bridge, an arm back to each ear)
		b.region = HeroArt.R_GEAR; b.col = Color("17181a"); b.weigh = func(_p: Vector3) -> Dictionary: return {HeroArt.HEAD: 1.0}
		var thin := func(_t: float, _d: Vector3, _c: Vector3) -> float: return 0.0013
		for sx: float in [-1.0, 1.0]:
			var ring := PackedVector3Array(); for i in 17: var a := TAU * i / 16.0; ring.push_back(M.hp(Vector3(sx * 0.0325 + cos(a) * 0.0205, 1.642 + sin(a) * 0.0165, -0.0965 + 0.0065 * absf(sx * 0.0325 + cos(a) * 0.0205) / 0.053)))
			b.tube(ring, thin, 6, Vector3(0, 0, 1)); b.tube(PackedVector3Array([M.hp(Vector3(sx * 0.053, 1.646, -0.09)), M.hp(Vector3(sx * 0.074, 1.648, -0.05)), M.hp(Vector3(sx * 0.0815, 1.65, 0.008))]), thin, 6, Vector3(0, 1, 0))
		b.tube(PackedVector3Array([M.hp(Vector3(-0.012, 1.645, -0.0965)), M.hp(Vector3(0, 1.648, -0.1)), M.hp(Vector3(0.012, 1.645, -0.0965))]), thin, 6, Vector3(0, 1, 0))
	if w != "pt":
		b.weigh = M._w_trunk
		for sx: float in [-1.0, 1.0]:   # the collar's two wings, the breast pockets and their flaps
			b.col = (L.shirt as Color).lightened(0.03)
			b.pad(M.at(0.036 * sx, 1.468 + by, -0.066), Basis(Vector3.BACK, sx * 0.62) * Basis(Vector3.RIGHT, -0.5), Vector3(0.034, 0.016, 0.006), 10, 5)
			var zc: float = float(T[5][3]) - float(T[5][2]); b.col = (L.shirt as Color).darkened(0.05)
			b.pad(M.at(0.083 * sx, 1.285, zc - 0.001 if man else zc - 0.004), Basis(Vector3.UP, -sx * 0.22), Vector3(0.041, 0.048, 0.008), 10, 6); b.col = (L.shirt as Color).darkened(0.12)
			b.pad(M.at(0.083 * sx, 1.326, zc - 0.0045 if man else zc - 0.007), Basis(Vector3.UP, -sx * 0.22), Vector3(0.042, 0.015, 0.0075), 10, 5)
		b.tube(PackedVector3Array([M.at(0, 1.462 + by, 0.012), M.at(0, 1.474 + by, 0.012), M.at(0, 1.506 + by, 0.013), M.at(0, 1.51 + by, 0.013)]), func(t: float, dir: Vector3, _c: Vector3) -> float: return ((0.083 if man else 0.07) - 0.008 * t) * (0.96 if t > 0.96 else 1.0) * (1.0 - 0.06 * absf(dir.x)), b.n(20, 8), Vector3(0, 0, -1))
	# a belt
	if w != "pt":
		b.region = HeroArt.R_GEAR; b.col = Color("dfdcd2") if w == "guard" else Color("2f3327"); b.weigh = M._w_seat
		var hw: float = float(S[1][1]) + 0.014; var hd: float = float(S[1][2]) + 0.017; var z0: float = S[1][3]; var y0 := 1.0 if w == "guard" else 0.985
		M._loft([[y0 - 0.022, hw * 0.96, hd * 0.95, z0, 2.4], [y0 - 0.02, hw + 0.004, hd + 0.004, z0, 2.4], [y0 + 0.02, hw + 0.001, hd + 0.001, z0, 2.4], [y0 + 0.022, hw * 0.95, hd * 0.94, z0, 2.4]], b.n(36, 10))
		b.region = HeroArt.R_BRASS; b.col = Color("d8b04a") if w == "guard" else Color("3a3d33"); b.pad(M.at(0, y0, z0 - hd - 0.006), Basis.IDENTITY, Vector3(0.03, 0.021, 0.005), 10, 5)
	match w:
		"guard":
			# the strap over the right shoulder, down across the chest to the left hip
			b.region = HeroArt.R_GEAR; b.col = Color("dfdcd2"); b.weigh = M._w_trunk; var zf: float = float(T[5][3]) - float(T[5][2]) - 0.01; var zb: float = float(T[5][3]) + float(T[5][2]) + 0.008
			for half: Array in [[Vector3(0.118, 1.474, 0.012), Vector3(0.105, 1.435, zf * 0.82), Vector3(0.05, 1.33, zf - 0.004), Vector3(-0.03, 1.2, zf - 0.004), Vector3(-0.105, 1.07, zf * 0.93), Vector3(-0.148, 1.01, -0.045)], [Vector3(0.118, 1.474, 0.012), Vector3(0.1, 1.435, zb * 0.86), Vector3(0.04, 1.32, zb + 0.004), Vector3(-0.04, 1.18, zb), Vector3(-0.12, 1.05, zb * 0.8), Vector3(-0.155, 1.0, 0.03)]]:
				b.tube(ArtKit.spline(half.map(func(p: Vector3) -> Vector3: return M.at(p.x, p.y, p.z)), 4), func(_t: float, dir: Vector3, _c: Vector3) -> float: return lerpf(0.0045, 0.019, pow(clampf(absf(dir.x * 0.85 + dir.y * 0.5), 0.0, 1.0), 2.0)), 10, Vector3(1, 0.4, 0))
			for sx: float in [-1.0, 1.0]:   # the shoulder boards, red at the edge; the collar's red tabs with a star of brass
				b.region = HeroArt.R_PANTS; b.col = Color("8e1f1c"); b.weigh = func(p: Vector3) -> Dictionary: return ZombieArt._mix(M._w_trunk(p), {HeroArt.CL_L if p.x < 0.0 else HeroArt.CL_R: 1.0}, 0.6)
				b.pad(M.at(0.127 * sx, 1.4735, 0.01), Basis(Vector3.BACK, -sx * 0.33), Vector3(0.05, 0.006, 0.024), 10, 4, 0.2); b.region = HeroArt.R_BRASS; b.col = Color("caa544"); b.pad(M.at(0.127 * sx, 1.4795, 0.01), Basis(Vector3.BACK, -sx * 0.33), Vector3(0.044, 0.003, 0.018), 10, 4, 0.2)
				b.region = HeroArt.R_PANTS; b.col = Color("a3211d"); b.weigh = M._w_trunk; b.pad(M.at(0.038 * sx, 1.468, -0.0735), Basis(Vector3.BACK, sx * 0.62) * Basis(Vector3.RIGHT, -0.5), Vector3(0.02, 0.0105, 0.003), 8, 4)
			b.region = HeroArt.R_BRASS; b.col = Color("d8b04a")
			for i in 4: b.pad(M.at(0.0, 1.405 - i * 0.1, _front(T, 1.405 - i * 0.1) - 0.003), Basis.IDENTITY, Vector3(0.0085, 0.0085, 0.004), 8, 4, 1.0)
			b.region = HeroArt.R_PANTS; b.col = Color("b3231e"); b.pad(M.at(-0.083, 1.36, _front(T, 1.36) - 0.004), Basis(Vector3.UP, 0.22), Vector3(0.014, 0.009, 0.004), 8, 4)   # (the badge over the heart)
			_cap(M)
			for sx: float in [-1.0, 1.0]:   # the high boots
				var sh := HeroArt.SH_L if sx < 0.0 else HeroArt.SH_R; var K: Vector3 = M.R[sh]; var A: Vector3 = M.R[sh + 1]; b.region = HeroArt.R_BRASS; b.col = Color("0d0c0c"); b.weigh = func(p: Vector3) -> Dictionary: return M._w_leg(p, sx)
				b.tube(PackedVector3Array([K.lerp(A, 0.12), K.lerp(A, 0.13), K.lerp(A, 0.35), K.lerp(A, 0.6), K.lerp(A, 0.85), A]), func(t: float, dir: Vector3, _c: Vector3) -> float: return (0.079 if t > 0.005 else 0.066) - 0.014 * smoothstep(0.35, 0.8, t) + 0.006 * maxf(0.0, dir.z) * smoothstep(0.7, 0.2, t), b.n(20, 8), Vector3(0, 0, -1))
		"field":
			b.region = HeroArt.R_GEAR; b.col = Color("23261f"); b.weigh = M._w_trunk   # (the name's strip and the rank on the chest)
			b.pad(M.at(0.083, 1.352, _front(T, 1.352) - 0.003), Basis(Vector3.UP, -0.24), Vector3(0.036, 0.0085, 0.003), 8, 4); b.pad(M.at(0.0, 1.37, _front(T, 1.37) - 0.005), Basis.IDENTITY, Vector3(0.014, 0.02, 0.003), 8, 4)
			b.region = HeroArt.R_LAMP; b.col = Color("c9ccc0"); b.pad(M.at(0.0, 1.374, _front(T, 1.374) - 0.008), Basis.IDENTITY, Vector3(0.009, 0.0022, 0.001), 6, 3); b.pad(M.at(0.0, 1.366, _front(T, 1.366) - 0.008), Basis.IDENTITY, Vector3(0.009, 0.0022, 0.001), 6, 3)
		"pt":
			b.region = HeroArt.R_BARE; b.col = L.glove
			for sx: float in [-1.0, 1.0]:   # (bare forearms out of short sleeves)
				var ua := HeroArt.UA_L if sx < 0.0 else HeroArt.UA_R; var S0: Vector3 = M.R[ua]; var E: Vector3 = M.R[ua + 1]; var W: Vector3 = M.R[ua + 2]; b.weigh = func(p: Vector3) -> Dictionary: return M._w_arm(p, sx)
				b.tube(ArtKit.spline([S0.lerp(E, 0.52), E, E.lerp(W, 0.45), W], b.n(5, 2)), func(t: float, _d: Vector3, _c: Vector3) -> float: return lerpf(0.060, 0.049, smoothstep(0.0, 1.0, t)) * float(L.limb), b.n(16, 7), Vector3(0, 0, -1))

## how far forward his chest is at a height (z), by the torso's table
static func _front(T: Array, y: float) -> float:
	for i in T.size() - 1:
		if y <= float(T[i + 1][0]): var u := clampf((y - float(T[i][0])) / (float(T[i + 1][0]) - float(T[i][0])), 0.0, 1.0); return lerpf(float(T[i][3]) - float(T[i][2]), float(T[i + 1][3]) - float(T[i + 1][2]), u)
	return -0.08

## the peaked cap: its wide top, the red band, the black peak and the badge
static func _cap(M: HeroArt.Maker) -> void:
	var b := M.b; var L := M.L
	b.weigh = func(_p: Vector3) -> Dictionary: return {HeroArt.HEAD: 1.0}
	var c := Vector3(0, 1.742, 0.008); var C := b.n(30, 10); var tip := Basis(Vector3.RIGHT, -0.13)
	var ring := func(y: float, rx: float, rz: float, dz := 0.0) -> PackedVector3Array:
		var o := PackedVector3Array()
		for j in C: var a: float = TAU * j / C; o.push_back(M.hp(c + tip * Vector3(sin(a) * rx, y, -cos(a) * rz + dz)))
		return o
	var loft := func(list: Array) -> void:
		var rows: Array = []; var refs: Array = []
		for q: Array in list: rows.push_back(ring.call(q[0], q[1], q[2], q[3])); refs.push_back(M.hp(c + Vector3(0, -0.02, 0)))
		b.grid(rows, true, refs)
	b.region = HeroArt.R_PANTS; b.col = Color("a01f1b"); loft.call([[-0.022, 0.080, 0.1, 0.0], [-0.02, 0.0865, 0.107, 0.0], [0.022, 0.0885, 0.109, 0.0], [0.024, 0.08, 0.1, 0.0]])
	b.col = L.shirt; loft.call([[0.02, 0.087, 0.107, 0.0], [0.03, 0.1, 0.119, -0.004], [0.052, 0.131, 0.147, -0.01], [0.062, 0.134, 0.15, -0.012], [0.07, 0.124, 0.14, -0.012], [0.076, 0.07, 0.08, -0.01], [0.077, 0.001, 0.001, -0.01]])
	b.region = HeroArt.R_BRASS; b.col = Color("100f10"); b.blob(M.hp(c + tip * Vector3(0, -0.027, -0.109)), tip * Basis(Vector3.RIGHT, -0.42), Vector3(0.074, 0.0045, 0.044), b.n(18, 8), b.n(6, 4), 0.8)
	if b.q < 0.5: return
	b.col = Color("d8b04a"); b.pad(M.hp(c + tip * Vector3(0, 0.012, -0.1125)), tip, Vector3(0.017, 0.02, 0.006), 10, 6, 0.8); b.tube(PackedVector3Array(range(9).map(func(i: int) -> Vector3: var a := lerpf(-1.25, 1.25, i / 8.0); return M.hp(c + tip * Vector3(sin(a) * 0.09, -0.016, -cos(a) * 0.111)))), func(_t: float, _d: Vector3, _c: Vector3) -> float: return 0.0032, 6, Vector3(0, 1, 0))
	b.region = HeroArt.R_PANTS; b.col = Color("c02a22"); b.pad(M.hp(c + tip * Vector3(0, 0.014, -0.1175)), tip, Vector3(0.007, 0.007, 0.003), 8, 4, 1.0)

# ---------------- what they carry: the muzzle to -z, the grip at the middle, up y ----------------
static var _guns := {}; static var _gun_mat: StandardMaterial3D = null
const MUZZLE := {"rifle": Vector3(0, 0.075, -0.62), "k2": Vector3(0, 0.075, -0.6), "gold": Vector3(0, 0.062, -0.14)}
static func gun_mat() -> Material:
	if _gun_mat == null: _gun_mat = Gfx.std(Color.WHITE, 0.42, 0.35); _gun_mat.vertex_color_use_as_albedo = true; _gun_mat.vertex_color_is_srgb = true
	return _gun_mat
static func gold_mat() -> Material:
	var m := Gfx.std(World.lin("d9a93a"), 0.22, 0.75); m.emission_enabled = true; m.emission = Color(0.16, 0.1, 0.02); return m
static func gun(kind: String) -> Mesh:
	if _guns.has(kind): return _guns[kind]
	var k := ArtKit.new(); var steel := Color("26272a"); var dark := Color("17181a"); var box := func(x0: float, y0: float, z0: float, x1: float, y1: float, z1: float) -> void: k.rbox(Vector3(x1 - x0, y1 - y0, z1 - z0), Vector3((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), 0.004, 1)
	var barrel := func(r: float, z0: float, z1: float, y: float) -> void: k.at(Vector3(0, y, z0), Vector3(-PI / 2.0, 0, 0)); k.cyl(r, r, z0 - z1, 10); k.pop()
	match kind:
		"rifle":   # the North's guard's: a folding stock, a drum of a magazine under the barrel
			k.paint(steel); box.call(-0.018, 0.035, -0.24, 0.018, 0.1, 0.06); box.call(-0.015, 0.098, -0.2, 0.015, 0.115, 0.05); k.paint(Color("5a3420")); box.call(-0.021, 0.045, -0.42, 0.021, 0.09, -0.245); k.paint(dark); box.call(-0.013, 0.09, -0.4, 0.013, 0.112, -0.25)
			barrel.call(0.0085, -0.42, -0.6, 0.075); barrel.call(0.0125, -0.57, -0.62, 0.075); box.call(-0.004, 0.08, -0.56, 0.004, 0.122, -0.545); box.call(-0.013, -0.075, -0.012, 0.013, 0.04, 0.026)
			k.paint(Color("2c2d2f")); k.at(Vector3(0, 0.02, -0.09), Vector3(-PI / 2.0, 0, 0)); k.cyl(0.036, 0.036, 0.27, 14); k.pop()
			k.paint(dark); box.call(-0.006, 0.075, 0.06, 0.006, 0.09, 0.27); box.call(-0.006, 0.005, 0.255, 0.006, 0.09, 0.275); box.call(-0.006, 0.03, 0.06, 0.006, 0.042, 0.26); box.call(-0.003, 0.012, -0.05, 0.003, 0.02, 0.0)
		"k2":   # the South's
			k.paint(dark); box.call(-0.018, 0.04, -0.2, 0.018, 0.105, 0.06); box.call(-0.021, 0.045, -0.42, 0.021, 0.098, -0.205); k.paint(steel); barrel.call(0.0085, -0.42, -0.58, 0.075); barrel.call(0.012, -0.55, -0.6, 0.075); box.call(-0.004, 0.09, -0.44, 0.004, 0.135, -0.425)
			k.paint(dark); box.call(-0.013, -0.075, -0.012, 0.013, 0.045, 0.026); k.paint(Color("3a3c3f")); k.at(Vector3(0, -0.02, -0.115), Vector3(0.16, 0, 0)); k.rbox(Vector3(0.024, 0.16, 0.06), Vector3.ZERO, 0.004, 1); k.pop()
			k.paint(dark); box.call(-0.013, 0.055, 0.06, 0.013, 0.095, 0.16); box.call(-0.016, -0.02, 0.16, 0.016, 0.1, 0.27); box.call(-0.008, 0.105, -0.16, 0.008, 0.13, 0.0)
		"gold":   # the leader's pistol
			k.paint(Color.WHITE); box.call(-0.012, 0.042, -0.13, 0.012, 0.078, 0.045); box.call(-0.0105, 0.022, -0.1, 0.0105, 0.045, 0.03); k.at(Vector3(0, -0.022, 0.018), Vector3(-0.22, 0, 0)); k.rbox(Vector3(0.026, 0.1, 0.046), Vector3.ZERO, 0.005, 2); k.pop(); barrel.call(0.0062, -0.12, -0.14, 0.062); box.call(-0.002, 0.078, -0.125, 0.002, 0.086, -0.115)
			k.at(Vector3(0, 0.02, -0.03), Vector3(0, 0, PI / 2.0)); k.torus(0.02, 0.0028, 14, 5); k.pop()
	_guns[kind] = k.mesh(); return _guns[kind]
