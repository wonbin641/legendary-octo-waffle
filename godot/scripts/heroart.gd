class_name HeroArt
extends RefCounted
## The hero's two bodies, a man and a woman (1.95.0, the owner's: "주인공 … 3d 모델도 남자,여자 2개 … 나중에
## 내가 고화질 사진줄게. 지금은 대충만들어"): stand-ins until the owner's photographs come. All that makes one of them who
## they are is in LOOKS (where the joints are, how wide each part is, the face, the hair, the colours): from a photograph
## those numbers are changed, or a whole other mesh is put in as long as it is weighted to the same bones (HIPS to TO_R below).
## Made as stage 2's zombies are (ZombieArt.Build: one skinned mesh, its 23 bones in a uniform of its shader, no Skeleton3D);
## the face (brows, eyes, lips, stubble), the webbing on the vest and the 07 on the pack are drawn by the shader from where
## each point lies at rest, so they stay sharp however near the camera is. Hero poses it.

# ---- the bones: the body faces -z (as the guns and the cameras do), its right hand at +x ----
const HIPS := 0; const SPINE := 1; const CHEST := 2; const NECK := 3; const HEAD := 4; const TAIL1 := 5; const TAIL2 := 6
const CL_L := 7; const UA_L := 8; const FA_L := 9; const HA_L := 10; const CL_R := 11; const UA_R := 12; const FA_R := 13; const HA_R := 14
const TH_L := 15; const SH_L := 16; const FT_L := 17; const TO_L := 18; const TH_R := 19; const SH_R := 20; const FT_R := 21; const TO_R := 22
const NB := 23
const PARENT := [-1, 0, 1, 2, 3, 4, 5, 2, 7, 8, 9, 2, 11, 12, 13, 0, 15, 16, 17, 0, 19, 20, 21]

# ---- what each piece is made of (UV.x), for the shader ----
const R_SKIN := 0; const R_SHIRT := 1; const R_PANTS := 2; const R_HAIR := 3; const R_VEST := 5; const R_GLOVE := 6; const R_BOOT := 7
const R_GEAR := 8; const R_LAMP := 9; const R_PACK := 10; const R_CAMO := 11; const R_BARE := 12; const R_BRASS := 13   # (the last three: the soldiers', TroopArt)

const KINDS := ["man", "woman"]
## the two of them. Lengths in metres. `k`: how tall next to the man (the heights below are his); joints: x out from the
## middle; torso, vest, seat: lofts, each row its height, half its width, half its depth, its middle (z), how square; limb:
## how thick the arms and legs are next to the man's
const LOOKS := {
	"man": {
		"name": "남자", "k": 1.0, "limb": 1.0, "hand": 1.0, "foot": 1.0,
		"shoulder": Vector3(0.172, 1.424, 0.008), "elbow": Vector3(0.214, 1.138, 0.016), "wrist": Vector3(0.232, 0.88, -0.018),
		"hip": Vector3(0.094, 0.925, 0.0), "knee": Vector3(0.103, 0.508, -0.012), "ankle": Vector3(0.109, 0.1, 0.02),
		"torso": [[0.93, 0.15, 0.108, 0.004, 2.3], [1.0, 0.146, 0.104, 0.004, 2.3], [1.08, 0.149, 0.105, 0.002, 2.4], [1.16, 0.158, 0.11, 0.0, 2.4], [1.24, 0.168, 0.117, -0.002, 2.4],
			[1.32, 0.177, 0.12, 0.0, 2.4], [1.385, 0.181, 0.113, 0.004, 2.3], [1.43, 0.176, 0.1, 0.008, 2.2], [1.462, 0.151, 0.086, 0.011, 2.1], [1.484, 0.112, 0.076, 0.012, 2.0],
			[1.504, 0.08, 0.069, 0.011, 2.0], [1.526, 0.067, 0.064, 0.008, 2.0], [1.541, 0.0655, 0.0625, 0.004, 2.0], [1.545, 0.057, 0.055, 0.004, 2.0]],
		"vest": [[1.028, 0.14, 0.1, 0.002, 2.4], [1.035, 0.166, 0.126, 0.002, 2.6], [1.1, 0.17, 0.13, 0.0, 2.7], [1.18, 0.177, 0.135, -0.002, 2.7], [1.25, 0.18, 0.139, -0.003, 2.7],
			[1.31, 0.168, 0.14, -0.002, 2.7], [1.36, 0.142, 0.135, 0.0, 2.7], [1.4, 0.124, 0.124, 0.003, 2.6], [1.412, 0.116, 0.112, 0.004, 2.5], [1.414, 0.1, 0.09, 0.005, 2.4]],
		"seat": [[0.998, 0.153, 0.108, 0.004], [0.975, 0.157, 0.111, 0.004], [0.93, 0.169, 0.117, 0.007], [0.89, 0.176, 0.117, 0.01], [0.855, 0.174, 0.109, 0.01], [0.825, 0.158, 0.096, 0.007],
			[0.805, 0.128, 0.08, 0.004], [0.791, 0.084, 0.055, 0.004], [0.783, 0.032, 0.022, 0.004], [0.781, 0.0, 0.0, 0.004]],
		"head_k": Vector3(1.0, 1.0, 1.0), "neck_r": 0.056, "jaw": 1.0, "nose": 1.0,
		"skin": Color("c08d6a"), "hair": Color("1d1814"), "iris": Color("4a3018"), "lip": Color("a0674f"),
		"shirt": Color("2b3443"), "pants": Color("45453d"), "vest_c": Color("25282c"), "glove": Color("26292e"), "boot": Color("2d2622"), "stubble": 1.0, "blush": 0.0, "lash": 0.35, "brow": 1.0,
	},
	"woman": {
		"name": "여자", "k": 0.955, "limb": 0.86, "hand": 0.89, "foot": 0.9,
		"shoulder": Vector3(0.147, 1.42, 0.008), "elbow": Vector3(0.182, 1.138, 0.016), "wrist": Vector3(0.202, 0.888, -0.018),
		"hip": Vector3(0.09, 0.93, 0.0), "knee": Vector3(0.09, 0.512, -0.012), "ankle": Vector3(0.092, 0.1, 0.02),
		"torso": [[0.93, 0.148, 0.104, 0.006, 2.2], [1.0, 0.126, 0.092, 0.004, 2.2], [1.07, 0.118, 0.087, 0.002, 2.2], [1.15, 0.127, 0.093, 0.0, 2.2], [1.22, 0.14, 0.108, -0.01, 2.2],
			[1.29, 0.149, 0.117, -0.014, 2.2], [1.37, 0.153, 0.103, -0.001, 2.2], [1.42, 0.148, 0.09, 0.006, 2.1], [1.454, 0.127, 0.077, 0.01, 2.1], [1.479, 0.093, 0.067, 0.012, 2.0],
			[1.501, 0.066, 0.06, 0.011, 2.0], [1.524, 0.056, 0.055, 0.008, 2.0], [1.541, 0.0545, 0.0535, 0.004, 2.0], [1.545, 0.047, 0.046, 0.004, 2.0]],
		"vest": [[1.028, 0.112, 0.084, 0.002, 2.3], [1.035, 0.136, 0.108, 0.002, 2.5], [1.1, 0.138, 0.11, 0.0, 2.6], [1.17, 0.146, 0.118, -0.004, 2.6], [1.23, 0.154, 0.13, -0.011, 2.5],
			[1.3, 0.15, 0.135, -0.013, 2.5], [1.36, 0.126, 0.123, -0.003, 2.5], [1.4, 0.108, 0.11, 0.003, 2.5], [1.412, 0.101, 0.1, 0.004, 2.4], [1.414, 0.088, 0.08, 0.005, 2.4]],
		"seat": [[0.998, 0.134, 0.099, 0.004], [0.975, 0.142, 0.103, 0.005], [0.93, 0.161, 0.114, 0.01], [0.89, 0.172, 0.118, 0.015], [0.855, 0.172, 0.111, 0.014], [0.825, 0.156, 0.097, 0.009],
			[0.805, 0.126, 0.08, 0.004], [0.791, 0.082, 0.055, 0.004], [0.783, 0.031, 0.022, 0.004], [0.781, 0.0, 0.0, 0.004]],
		"head_k": Vector3(0.94, 0.985, 0.95), "neck_r": 0.046, "jaw": 0.86, "nose": 0.84,
		"skin": Color("d3a180"), "hair": Color("2c1d15"), "iris": Color("5a3a1e"), "lip": Color("b8625a"),
		"shirt": Color("343f51"), "pants": Color("4a4a41"), "vest_c": Color("282b30"), "glove": Color("26292e"), "boot": Color("2d2622"), "stubble": 0.0, "blush": 1.0, "lash": 1.0, "brow": 0.68,
	},
}
const ACCENT := Color("f2a33a")   # the game's own amber: the armband, the 07, the band round the ponytail

# ---- the head, as one surface round its middle (the man's; the woman's grown by head_k about it) ----
const HC := Vector3(0, 1.655, -0.004)
const HEAD_K := 105.0; const FACE_K := 240.0   # (how softly the shapes below run into each other: the skull, face and jaw 1 / 105 m, the small ones on them 1 / 240 m)
const HEAD_SHAPES := [   # ellipsoids: middle, radii; the jaw's (marked) take the look's `jaw`
	[Vector3(0, 1.69, 0.012), Vector3(0.073, 0.0765, 0.093), false],    # the skull
	[Vector3(0, 1.688, 0.05), Vector3(0.0615, 0.058, 0.052), false],    # its back
	[Vector3(0, 1.622, 0.026), Vector3(0.05, 0.05, 0.046), false],      # the nape
	[Vector3(0, 1.645, -0.03), Vector3(0.057, 0.079, 0.0625), false],   # the face
	[Vector3(0, 1.596, -0.024), Vector3(0.0525, 0.04, 0.0585), true],   # the jaw
	[Vector3(0, 1.569, -0.045), Vector3(0.0315, 0.023, 0.0335), true],   # the chin
	[Vector3(-0.034, 1.632, -0.046), Vector3(0.0235, 0.022, 0.026), false], [Vector3(0.034, 1.632, -0.046), Vector3(0.0235, 0.022, 0.026), false]]   # the cheekbones
const FACE_SHAPES := [   # (the nose's, marked, take the look's `nose`)
	[Vector3(0, 1.6685, -0.066), Vector3(0.044, 0.0135, 0.024), false],      # the brow
	[Vector3(0, 1.639, -0.0905), Vector3(0.0088, 0.024, 0.0135), true],     # the nose's bridge...
	[Vector3(0, 1.6165, -0.1045), Vector3(0.0105, 0.009, 0.0108), true],    # ...its tip...
	[Vector3(-0.0095, 1.6135, -0.095), Vector3(0.0068, 0.0062, 0.0085), true], [Vector3(0.0095, 1.6135, -0.095), Vector3(0.0068, 0.0062, 0.0085), true],   # ...and its wings
	[Vector3(0, 1.5905, -0.0865), Vector3(0.0185, 0.0056, 0.0088), false], [Vector3(0, 1.5822, -0.0853), Vector3(0.016, 0.006, 0.0093), false]]   # the lips
const EYE_C := Vector3(0.0312, 1.6435, -0.0718)   # the eyes' hollows (and the mirror); the shader draws the eyes in them

static var _meshes := {}
static var _shader: Shader = null

## what is known of one of them: the two above, or one of the soldiers and guards who share their bones ((다음 버전), TroopArt)
static func look(kind: String) -> Dictionary: return LOOKS[kind] if LOOKS.has(kind) else TroopArt.look(kind)

## where each bone is at rest, for one of them (the woman's heights by her `k`)
static func rest(kind: String) -> Array:
	var L := look(kind); var k: float = L.k
	if L.has("rest"): return L.rest
	var up := func(v: Vector3, sx := 1.0) -> Vector3: return Vector3(v.x * sx, v.y * k, v.z)
	var out := [up.call(Vector3(0, 0.955, 0.0)), up.call(Vector3(0, 1.07, 0.004)), up.call(Vector3(0, 1.25, 0.008)), up.call(Vector3(0, 1.472, 0.014)), up.call(Vector3(0, 1.565, 0.006)),
		up.call(Vector3(0, 1.715, 0.105)), up.call(Vector3(0, 1.585, 0.158))]
	var S: Vector3 = L.shoulder; var E: Vector3 = L.elbow; var W: Vector3 = L.wrist
	for sx: float in [-1.0, 1.0]:
		out.append_array([up.call(Vector3(0.03 * sx, S.y + 0.006, -0.002)), up.call(S, sx), up.call(E, sx), up.call(W, sx)])
	var H: Vector3 = L.hip; var K: Vector3 = L.knee; var A: Vector3 = L.ankle
	for sx: float in [-1.0, 1.0]:
		out.append_array([up.call(H, sx), up.call(K, sx), up.call(A, sx), up.call(Vector3(A.x + 0.004, 0.034, A.z - 0.135 * float(L.foot)), sx)])
	return out

## a body's mesh (made once each: `plain`, the one that casts its shadow, far fewer corners)
static func mesh(kind: String, plain := false) -> ArrayMesh:
	var key := kind + ("/plain" if plain else "")
	if kind == "leader": return LeaderArt.mesh(2 if plain else 0)
	if not _meshes.has(key): _meshes[key] = Maker.new().make(kind, 0.34 if plain else 1.0)
	return _meshes[key]

# =====================================================================================================================
# the mesh
# =====================================================================================================================
class Build extends ZombieArt.Build:
	var balls: Array = []; var kinds := PackedByteArray()   # (balls: the body as balls, for the shade it casts on itself: middle, radius, whose)
	const LIMB := [0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 0, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4]   # (whose each bone is: the trunk and head, the arms, the legs)
	const TAKES := [[1.0, 0.35, 0.35, 0.8, 0.8], [0.25, 1.0, 0.0, 0.0, 0.0], [0.25, 0.0, 1.0, 0.0, 0.0], [0.9, 0.0, 0.0, 1.0, 0.45], [0.9, 0.0, 0.0, 0.45, 1.0]]

	func _weights(w: Dictionary) -> void:
		var bi := [0, 0, 0, 0]; var bw := [0.0, 0.0, 0.0, 0.0]; var k := 0
		for bn: int in w:
			var x: float = w[bn]
			if x <= 0.002: continue
			if k < 4: bi[k] = bn; bw[k] = x; k += 1
			else:
				var lo := 0
				for i in range(1, 4):
					if bw[i] < bw[lo]: lo = i
				if x > bw[lo]: bi[lo] = bn; bw[lo] = x
		var tot: float = bw[0] + bw[1] + bw[2] + bw[3]
		if tot <= 0.0: bi = [0, 0, 0, 0]; bw = [1.0, 0.0, 0.0, 0.0]; tot = 1.0
		var by := [0, 0, 0, 0]; var sum := 0; var top := 0
		for i in 4:
			by[i] = int(round(bw[i] / tot * 255.0)); sum += by[i]
			if bw[i] > bw[top]: top = i
		by[top] += 255 - sum
		for i in 4: bones.push_back(bi[i]); wts.push_back(by[i])
		uv.push_back(Vector2(region, 0.0)); tops.push_back(bi[top])

	func shade() -> void:
		for i in vs.size():
			var p := vs[i]; var nr := ns[i]; var open := 1.0; var ws: Array = TAKES[LIMB[tops[i]]]
			for ball: Array in balls:
				var wk: float = ws[ball[2]]
				if wk <= 0.0: continue
				var to: Vector3 = ball[0] - p; var d2 := to.length_squared(); var rr: float = ball[1]
				if d2 <= rr * rr * 1.05: continue
				var k := nr.dot(to) / sqrt(d2)
				if k > 0.0: open *= 1.0 - minf(0.9, k * rr * rr / d2 * 0.85) * wk
			var c := cs[i]; c.a = clampf(pow(open, 1.2), 0.25, 1.0); cs[i] = c

	## a box with its edges rounded off: half its sides, along the axes of bas
	func pad(c: Vector3, bas: Basis, h: Vector3, nu := 12, nv := 6, ex := 0.38) -> void: blob(c, bas, h, n(nu, 6), n(nv, 4), ex)

	## a closed surface as `grid` makes it, but only the faces with a corner somebody can see (seen: a byte for each point, row
	## after row): no skin under the hair, no hair under the skin, no shirt under the vest
	func shell(rows: Array, refs: Array, seen: PackedByteArray) -> void:
		var R := rows.size(); var C: int = (rows[0] as PackedVector3Array).size(); var put := PackedInt32Array(); put.resize(R * C); put.fill(-1)
		var corner := func(i: int, j: int) -> int:
			var at := i * C + j
			if put[at] < 0:
				var row: PackedVector3Array = rows[i]; var up: PackedVector3Array = rows[maxi(i - 1, 0)]; var dn: PackedVector3Array = rows[mini(i + 1, R - 1)]
				var nr := (row[(j + 1) % C] - row[(j - 1 + C) % C]).cross(dn[j] - up[j]); var out: Vector3 = row[j] - (refs[i] as Vector3)
				if nr.length_squared() < 1e-14: nr = out
				put[at] = add(row[j], -nr if nr.dot(out) < 0.0 else nr)
			return put[at]
		for i in R - 1:
			for j in C:
				var j1 := (j + 1) % C; var a := seen[i * C + j]; var b1 := seen[(i + 1) * C + j]; var c := seen[(i + 1) * C + j1]; var d := seen[i * C + j1]
				if a + b1 + c > 0: tri(corner.call(i, j), corner.call(i + 1, j), corner.call(i + 1, j1))
				if a + c + d > 0: tri(corner.call(i, j), corner.call(i + 1, j1), corner.call(i, j1))

class Maker:
	var L: Dictionary; var R: Array; var k := 1.0; var b: Build; var kind := ""   # (kind: the man or the woman whose head it has)

	func make(kind_: String, q: float) -> ArrayMesh:
		L = HeroArt.look(kind_); kind = L.get("of", kind_); R = HeroArt.rest(kind_); k = L.k; b = Build.new(); b.q = q
		_balls()
		_head()
		_hair(); _neck(); _torso()
		for sx: float in [-1.0, 1.0]: _arm(sx); _hand(sx); _leg(sx); _boot(sx)
		_seat()
		if L.has("wear"): TroopArt.dress(self)   # (a soldier's own things in place of the hero's vest and pack)
		else: _vest(); _gear()
		b.shade()
		return b.mesh()

	## a point given at the man's heights, at this one's
	func at(x: float, y: float, z: float) -> Vector3: return Vector3(x, y * k, z)

	func _balls() -> void:
		var t: Array = L.torso; var wd: float = t[5][1]
		b.balls = [[at(0, 1.67, 0.0), 0.088, 0], [at(0, 1.5, 0.01), 0.05, 0], [at(0, 1.34, 0.0), wd * 0.85, 0], [at(0, 1.2, 0.0), wd * 0.85, 0], [at(0, 1.05, 0.0), wd * 0.8, 0], [at(0, 0.9, 0.0), 0.15, 0]]
		for sx: float in [-1.0, 1.0]:
			var a := 7 if sx < 0.0 else 11; var who := 1 if sx < 0.0 else 2; var r: float = 0.05 * float(L.limb)
			var S: Vector3 = R[a + 1]; var E: Vector3 = R[a + 2]; var W: Vector3 = R[a + 3]
			b.balls.append_array([[S.lerp(E, 0.35), r, who], [S.lerp(E, 0.8), r * 0.9, who], [E.lerp(W, 0.4), r * 0.85, who], [E.lerp(W, 0.9), r * 0.8, who], [W + Vector3(0, -0.08, 0), 0.045, who]])
			var l := 15 if sx < 0.0 else 19; var wl := 3 if sx < 0.0 else 4; var H: Vector3 = R[l]; var K: Vector3 = R[l + 1]; var A: Vector3 = R[l + 2]
			b.balls.append_array([[H.lerp(K, 0.3), 0.082, wl], [H.lerp(K, 0.7), 0.074, wl], [K, 0.068, wl], [K.lerp(A, 0.45), 0.064, wl], [K.lerp(A, 0.9), 0.055, wl], [A + Vector3(0, -0.05, -0.08), 0.05, wl]])

	# ---- the weights: which bones move each point, as it lies at rest ----
	func _w_trunk(p: Vector3) -> Dictionary:
		var y := p.y / k
		var w := ZombieArt._blend(HIPS, SPINE, (y - 0.97) / 0.12) if y < 1.12 else ZombieArt._blend(SPINE, CHEST, (y - 1.13) / 0.13)
		var s: float = (L.shoulder as Vector3).x; var f := absf(p.x) / s
		var sh := smoothstep(0.5, 0.95, f) * smoothstep(1.27, 1.38, y)
		if sh > 0.0:
			var cl := CL_L if p.x < 0.0 else CL_R
			w = ZombieArt._mix(w, {cl: 0.7, cl + 1: 0.3}, sh * 0.85)
		var nk := smoothstep(1.45, 1.5, y) * (1.0 - smoothstep(0.4, 0.6, f))
		if nk > 0.0: w = ZombieArt._mix(w, {NECK: 1.0}, nk * 0.7)
		return w

	func _w_seat(p: Vector3) -> Dictionary:
		var y := p.y / k; var w := {HIPS: 1.0} if y < 0.98 else ZombieArt._blend(HIPS, SPINE, (y - 0.98) / 0.1)
		var t := smoothstep(0.93, 0.8, y) * smoothstep(0.01, 0.09, absf(p.x)) * 0.62
		if t > 0.0: w = ZombieArt._mix(w, {TH_L if p.x < 0.0 else TH_R: 1.0}, t)
		return w

	func _w_arm(p: Vector3, sx: float) -> Dictionary:
		var ua := UA_L if sx < 0.0 else UA_R
		var s := ZombieArt._chain(p, [R[ua], R[ua + 1], R[ua + 2], (R[ua + 2] as Vector3) + Vector3(0, -0.25, 0)])
		var w := ZombieArt._blend(ua, ua + 1, (s - 0.86) / 0.28) if s < 1.5 else ZombieArt._blend(ua + 1, ua + 2, (s - 1.94) / 0.1)
		var inn := smoothstep(0.02, -0.075, (p.x * sx) - (R[ua] as Vector3).x * sx) * smoothstep(0.35, 0.0, s)   # (into the shoulder: with the collar bone)
		if inn > 0.0: w = ZombieArt._mix(w, {ua - 1: 0.75, CHEST: 0.25}, inn)
		return w

	func _w_leg(p: Vector3, sx: float) -> Dictionary:
		var th := TH_L if sx < 0.0 else TH_R; var y := p.y; var H: Vector3 = R[th]; var K: Vector3 = R[th + 1]; var A: Vector3 = R[th + 2]
		if y > H.y - 0.02: return ZombieArt._blend(th, HIPS, (y - (H.y - 0.02)) / (0.08 * k))
		if y > (K.y + A.y) * 0.5: return ZombieArt._blend(th + 1, th, (y - (K.y - 0.05)) / 0.1)
		return ZombieArt._blend(th + 2, th + 1, (y - (A.y - 0.005)) / 0.075)

	# ---- the head ----
	## how much an ellipsoid adds along the ray out from the head's middle: e to the `kk` times how far the ray runs before it
	## leaves it, fading to nothing where the ray only grazes it (or the surface would step there)
	static func _exit(d: Vector3, c: Vector3, r: Vector3, kk: float) -> float:
		var o := (HC - c) / r; var dr := d / r
		var a := dr.dot(dr); var bq := o.dot(dr); var cq := o.dot(o) - 1.0; var disc := bq * bq - a * cq
		if disc <= 0.0: return 0.0
		var t := (-bq + sqrt(disc)) / a
		return exp(kk * t) * (smoothstep(0.0, 0.42, disc / a) if cq > 0.0 else 1.0) if t > 0.0 else 0.0   # (disc / a: 1 through its middle, 0 along its edge)

	func _head_r(d: Vector3) -> float:
		var s := 0.0; var jw: float = L.jaw; var ns: float = L.nose; var full_: float = L.get("cheek", 1.0)
		for sh: Array in HEAD_SHAPES:
			var c: Vector3 = sh[0]; var r: Vector3 = sh[1]
			if full_ != 1.0 and r.x < 0.024: r *= full_   # (a soldier's cheekbones, fuller or flatter: TroopArt)
			if sh[2]: r = Vector3(r.x * jw, r.y * lerpf(1.0, jw, 0.6), r.z * lerpf(1.0, jw, 0.3)); c.y += (1.0 - jw) * 0.024
			s += _exit(d, c, r, HEAD_K)
		var out := log(s) / HEAD_K
		for sx: float in [-1.0, 1.0]:
			var ed := (Vector3(EYE_C.x * sx, EYE_C.y - 0.0005, EYE_C.z) - HC).normalized(); var a := acos(clampf(d.dot(ed), -1.0, 1.0))
			out -= 0.0058 * exp(-a * a / 0.034)   # the eyes' hollows
			var ck := (Vector3(0.05 * sx, 1.6, -0.045) - HC).normalized(); var a2 := acos(clampf(d.dot(ck), -1.0, 1.0))
			out -= 0.0022 * exp(-a2 * a2 / 0.05)   # and under the cheekbones
		s = exp(FACE_K * out)
		for sh: Array in FACE_SHAPES:
			var c: Vector3 = sh[0]; var r: Vector3 = sh[1]
			if sh[2]: r *= ns; c.z += (1.0 - ns) * 0.026
			s += _exit(d, c, r, FACE_K)
		return log(s) / FACE_K

	## a point of the head as the table has it, at this one's size and height
	func hp(p: Vector3) -> Vector3:
		var q: Vector3 = HC + (p - HC) * (L.head_k as Vector3)
		return Vector3(q.x, q.y + HC.y * (k - 1.0), q.z)

	func _w_head(p: Vector3) -> Dictionary:
		var y := p.y / k; var nk := smoothstep(1.6, 1.545, y) * smoothstep(-0.05, 0.02, p.z)
		return {HEAD: 1.0} if nk <= 0.0 else {HEAD: 1.0 - nk * 0.6, NECK: nk * 0.6}

	## the head's surface out along each way; hair: the hair's shell over it. -> [rows, refs, which points show]
	func _head_grid(nu: int, nv: int, hair := false) -> Array:
		var rows: Array = []; var refs: Array = []; var seen := PackedByteArray()
		for i in nv + 1:
			var v := float(i) / nv; var th := PI * v + 0.1 * sin(TAU * v)   # (the rows closer round the middle, where the face is)
			var row := PackedVector3Array()
			for j in nu:
				var s := 2.0 * j / nu - 1.0; var ph := PI * s * (0.55 + 0.45 * s * s)   # (and the columns closer at the front)
				var d := Vector3(sin(th) * sin(ph), cos(th), -sin(th) * cos(ph)); var h := _hair_t(d)
				row.push_back(hp(HC + d * (_head_r(d) + (h if hair else 0.0)))); seen.push_back(1 if (h > -0.004 if hair else h < 0.0035) else 0)
			rows.push_back(row); refs.push_back(hp(HC))
		return [rows, refs, seen]

	func _head() -> void:
		b.region = R_SKIN; b.col = L.skin; b.weigh = _w_head
		var g := _head_grid(b.n(52, 14), b.n(40, 10)); b.shell(g[0], g[1], g[2])
		# the ears
		b.weigh = func(_p: Vector3) -> Dictionary: return {HEAD: 1.0}
		for sx: float in [-1.0, 1.0]:
			var out := Vector3(sx * 0.94, 0.0, 0.34).normalized(); var up := Vector3(0.0, 0.98, 0.2).normalized(); var side := up.cross(out).normalized(); up = out.cross(side)
			b.blob(hp(Vector3(0.079 * sx, 1.64, 0.014)), Basis(side, up, out), Vector3(0.0175, 0.031, 0.0085), b.n(12, 6), b.n(7, 4), 1.0,
				func(lp: Vector3, u: Vector3) -> Vector3: return lp - Vector3(0, 0, 0.0075 * pow(maxf(u.z, 0.0), 1.5)))

	## how far the hair stands off the head out along d (below nothing: sunk under the skin, where there is no hair)
	func _hair_t(d: Vector3) -> float:
		var az := atan2(absf(d.x), -d.z)   # (0 the front, PI the back)
		var el := asin(clampf(d.y, -1.0, 1.0)); var line := 0.0; var full := 0.0
		if kind == "man":
			line = lerpf(0.68, 0.4, smoothstep(0.4, 0.95, az))   # the hairline: over the brow, down by the temples...
			line = lerpf(line, -0.1, smoothstep(1.0, 1.35, az)); line = lerpf(line, 0.12, smoothstep(1.4, 1.6, az) * (1.0 - smoothstep(1.75, 2.0, az)))   # ...before the ear, round it...
			line = lerpf(line, -0.5, smoothstep(1.85, 2.5, az))   # ...and down the nape
			full = lerpf(0.0045, 0.0225, smoothstep(0.35, 1.1, el)) + 0.008 * smoothstep(0.9, 0.2, az) * smoothstep(0.62, 0.95, el)   # (short at the sides, up on top and swept up at the front)
			full += 0.0028 * sin(d.x * 74.0 + d.z * 31.0) * sin(d.z * 58.0 - d.x * 17.0) * smoothstep(0.55, 0.95, el)   # (tufts)
			var cut: String = L.get("cut", "")
			if cut != "":   # (a soldier's own haircut: TroopArt)
				var q := _cut(cut, d, az, el, line, full); line = q.x; full = q.y
			full = lerpf(0.0028, full, smoothstep(0.0, 0.42, el - line))
		else:
			line = lerpf(0.62, 0.32, smoothstep(0.25, 0.9, az))
			line = lerpf(line, -0.02, smoothstep(0.95, 1.3, az)); line = lerpf(line, 0.14, smoothstep(1.4, 1.6, az) * (1.0 - smoothstep(1.75, 2.0, az)))
			line = lerpf(line, -0.4, smoothstep(1.85, 2.6, az))
			full = lerpf(0.0075, 0.0165, smoothstep(0.1, 1.0, el)) + 0.001 * sin(az * 26.0) * (1.0 - smoothstep(0.9, 1.4, el))   # (combed back to the tail)
			full = lerpf(0.0035, full, smoothstep(0.0, 0.34, el - line))
		var inn := smoothstep(line - 0.17, line + 0.07, el)   # (a slope over two or three of the shell's rows: its edge comes out of the skin in a clean line)
		return lerpf(-0.0055, full, inn)

	## the other haircuts: [where the hair begins, how thick it is] from the hero's
	func _cut(cut: String, d: Vector3, az: float, el: float, line: float, full: float) -> Vector2:
		var front := smoothstep(1.0, 0.5, az); var top := smoothstep(0.35, 1.1, el)
		match cut:
			"crew": return Vector2(line + 0.05 * front, lerpf(0.0032, 0.0062, top))                                    # shorn all over
			"flat": return Vector2(line + 0.06 * front, clampf(0.1275 / maxf(d.y, 0.3) - _head_r(d), 0.0035, 0.03) * smoothstep(0.62, 1.0, el) + 0.0035 * (1.0 - smoothstep(0.62, 1.0, el)))   # brushed up and cut level
			"fringe": return Vector2(line - 0.27 * front - 0.04 * front * sin(d.x * 90.0), lerpf(0.009, 0.0165, top) + 0.0012 * sin(az * 24.0))   # combed forward over the forehead
			"part":   # parted on his left, laid over to the right
				var over := smoothstep(-0.45, 0.25, d.x + 0.12); return Vector2(line - 0.10 * front * over, lerpf(0.0045, 0.012 + 0.012 * over, top) - 0.007 * exp(-pow((d.x + 0.34) / 0.05, 2.0)) * smoothstep(0.6, 0.8, el))
			"thin": return Vector2(line + 0.17 * smoothstep(1.15, 0.75, az) * smoothstep(0.0, 0.45, az) + 0.05 * front, lerpf(0.004, 0.0085, top))   # gone back at the temples
		return Vector2(line, full)

	func _hair() -> void:
		b.region = R_HAIR; b.col = L.hair; b.weigh = _w_head
		var g := _head_grid(b.n(48, 14), b.n(38, 9), true); b.shell(g[0], g[1], g[2])
		if kind != "woman": return
		# the ponytail, tied high at the back with an amber band; two locks by the temples and a fringe swept to one side
		var T1: Vector3 = R[TAIL1]; var T2: Vector3 = R[TAIL2]
		b.weigh = func(p: Vector3) -> Dictionary:
			if p.y > T1.y - 0.01 * k: return ZombieArt._blend(HEAD, TAIL1, (p.z - (T1.z - 0.012)) / 0.03)
			return ZombieArt._blend(TAIL1, TAIL2, (T1.y - p.y - 0.06) / 0.1)
		var path := ArtKit.spline([at(0, 1.715, 0.078), at(0, 1.722, 0.112), at(0, 1.695, 0.15), at(0, 1.63, 0.166), at(0, 1.55, 0.16), at(0, 1.465, 0.148), at(0, 1.4, 0.152)], b.n(4, 2))
		b.tube(path, func(t: float, dir: Vector3, _c: Vector3) -> float:
			var r := 0.019 + 0.017 * smoothstep(0.1, 0.42, t) - 0.0335 * pow(maxf(0.0, (t - 0.45) / 0.55), 1.6)
			return maxf(0.0015, r * (1.0 + 0.16 * absf(dir.x)) + 0.0014 * sin(atan2(dir.x, dir.z) * 7.0) * smoothstep(0.1, 0.4, t)), b.n(18, 6), Vector3(1, 0, 0))
		b.region = R_LAMP; b.col = ACCENT
		b.tube(PackedVector3Array([at(0, 1.7215, 0.103), at(0, 1.722, 0.106), at(0, 1.7215, 0.115), at(0, 1.72, 0.118)]), func(t: float, _d: Vector3, _c: Vector3) -> float: return 0.0242 if t > 0.1 and t < 0.9 else 0.02, b.n(16, 6), Vector3(1, 0, 0))
		b.region = R_HAIR; b.col = L.hair; b.weigh = func(_p: Vector3) -> Dictionary: return {HEAD: 1.0}
		for sx: float in [-1.0, 1.0]:
			var pts: Array = [Vector3(0.05 * sx, 1.742, -0.052), Vector3(0.072 * sx, 1.7, -0.058), Vector3(0.079 * sx, 1.652, -0.045), Vector3(0.076 * sx, 1.606, -0.036), Vector3(0.071 * sx, 1.578, -0.04)]
			b.tube(ArtKit.spline(pts.map(func(p: Vector3) -> Vector3: return hp(p)), b.n(4, 2)), func(t: float, dir: Vector3, _c: Vector3) -> float:
				return maxf(0.0008, 0.0085 * sin(PI * clampf(t * 0.75 + 0.2, 0.0, 1.0)) * (1.0 - 0.45 * absf(dir.x))), b.n(8, 4))
		var fr: Array = [Vector3(-0.03, 1.757, -0.052), Vector3(0.006, 1.7475, -0.0855), Vector3(0.042, 1.718, -0.0855), Vector3(0.066, 1.684, -0.066)]
		b.tube(ArtKit.spline(fr.map(func(p: Vector3) -> Vector3: return hp(p)), b.n(5, 2)), func(t: float, dir: Vector3, _c: Vector3) -> float:
			return maxf(0.0008, 0.0155 * sin(PI * clampf(t * 0.8 + 0.16, 0.0, 1.0)) * (1.0 - 0.5 * absf(dir.z))), b.n(10, 5))

	func _neck() -> void:
		b.region = R_SKIN; b.col = L.skin
		b.weigh = func(p: Vector3) -> Dictionary:
			var y := p.y / k; return ZombieArt._blend(CHEST, NECK, (y - 1.43) / 0.06) if y < 1.5 else ZombieArt._blend(NECK, HEAD, (y - 1.53) / 0.07)
		var r0: float = L.neck_r
		b.tube(PackedVector3Array([at(0, 1.46, 0.014), at(0, 1.5, 0.013), at(0, 1.54, 0.011), at(0, 1.575, 0.01), at(0, 1.615, 0.01)]),
			func(t: float, dir: Vector3, _c: Vector3) -> float: return r0 * (1.08 - 0.12 * smoothstep(0.0, 0.6, t)) * (1.0 - 0.05 * absf(dir.x)), b.n(18, 7), Vector3(0, 0, -1))

	# ---- the clothes ----
	## (hid: between these heights nothing of it shows)
	func _loft(list: Array, C: int, sq := 2.4, warp := Callable(), hid := Vector2.ZERO) -> void:
		var rows: Array = []; var refs: Array = []; var seen := PackedByteArray()
		for T: Array in list:
			var row := PackedVector3Array(); var e: float = 2.0 / (float(T[4]) if T.size() > 4 else sq); var y: float = float(T[0]) * k
			for j in C:
				var a := TAU * j / C; var p := Vector3(float(T[1]) * ZombieArt._sp(sin(a), e), y, float(T[3]) - float(T[2]) * ZombieArt._sp(cos(a), e))
				if warp.is_valid(): p = warp.call(p, a, float(T[0]))
				row.push_back(p); seen.push_back(0 if float(T[0]) > hid.x and float(T[0]) < hid.y else 1)
			rows.push_back(row); refs.push_back(Vector3(0, y + (0.02 if float(T[1]) < 0.12 and float(T[0]) < 0.8 else 0.0), float(T[3])))
		b.shell(rows, refs, seen)

	func _torso() -> void:
		b.region = L.get("cloth", R_SHIRT); b.col = L.shirt; b.weigh = _w_trunk
		_loft(L.torso, b.n(36, 12), 2.4, func(p: Vector3, a: float, y: float) -> Vector3:
			var fold := 0.0028 * sin(a * 7.0 + y * 31.0) * (1.0 - smoothstep(1.28, 1.4, y)); return p + Vector3(sin(a), 0, -cos(a)) * fold, Vector2.ZERO if L.has("wear") else Vector2(1.05, 1.3))

	func _seat() -> void:
		b.region = L.get("cloth", R_PANTS); b.col = L.pants; b.weigh = _w_seat
		_loft(L.seat, b.n(32, 10), 2.35)

	func _arm(sx: float) -> void:
		var ua := UA_L if sx < 0.0 else UA_R; var S: Vector3 = R[ua]; var E: Vector3 = R[ua + 1]; var W: Vector3 = R[ua + 2]; var D := (W - E).normalized(); var lm: float = L.limb
		b.region = L.get("cloth", R_SHIRT); b.col = L.shirt; b.weigh = func(p: Vector3) -> Dictionary: return _w_arm(p, sx)
		var A := Vector3(S.x - 0.08 * sx, S.y - 0.006, S.z)   # (inside the chest: the tube's open end never shows)
		var path := ArtKit.spline([A, S + Vector3(0.004 * sx, 0.0, 0.0), S.lerp(E, 0.42), E, E.lerp(W, 0.45), W - D * 0.008], b.n(5, 2))
		b.tube(path, func(_t: float, dir: Vector3, c: Vector3) -> float:
			var s := ZombieArt._chain(c, [S, E, W]); var r := 0.0
			if s < 1.0: r = lerpf(0.0555, 0.0455, smoothstep(0.0, 1.0, s)) + 0.006 * sin(PI * clampf((s - 0.02) * 1.9, 0.0, 1.0))
			else: r = lerpf(0.046, 0.034, s - 1.0) + 0.006 * sin(PI * clampf((s - 1.0) * 1.35, 0.0, 1.0))
			var a := atan2(dir.x, dir.z)
			r += 0.0032 * sin(s * 34.0 + a * 1.5) * exp(-pow((s - 1.0) / 0.2, 2.0)) + 0.0022 * sin(a * 3.0 + s * 19.0)   # creases at the elbow, folds
			if s < 0.02: r *= smoothstep(-0.02, 1.0, 1.0 - 0.35 * clampf((S.x - c.x) * sx / 0.08, 0.0, 1.0))
			return r * lm, b.n(16, 7), Vector3(0, 0, -1))

	## a gloved hand hanging from the wrist, its palm to the body, the fingers curled as round a grip (Hero turns it to
	## whatever it holds)
	func _hand(sx: float) -> void:
		var ha := HA_L if sx < 0.0 else HA_R; var W: Vector3 = R[ha]; var D := (W - (R[ha - 1] as Vector3)).normalized(); var s: float = L.hand
		var Pn := Vector3(-sx, 0, 0); Pn = (Pn - D * Pn.dot(D)).normalized(); var Tf := D.cross(Pn)
		if Tf.z > 0.0: Tf = -Tf
		b.region = R_GLOVE if not L.has("wear") else R_BARE; b.col = L.glove; b.weigh = func(p: Vector3) -> Dictionary: return ZombieArt._blend(ha - 1, ha, ((p - W).dot(D) + 0.014) / 0.028)
		# the cuff over the sleeve's end, then the palm
		b.tube(PackedVector3Array([W - D * 0.03, W - D * 0.028, W - D * 0.005, W + D * 0.02 * s, W + D * 0.034 * s]), func(t: float, dir: Vector3, _c: Vector3) -> float:
			return (0.0395 - 0.0075 * smoothstep(0.05, 0.6, t)) * s * (1.0 - 0.16 * absf(dir.dot(Pn)) * smoothstep(0.3, 1.0, t)) if t > 0.02 else 0.03 * s, b.n(16, 6), Tf)
		b.blob(W + D * 0.05 * s, Basis(Tf, D, Pn), Vector3(0.0425, 0.047, 0.019) * s, b.n(14, 6), b.n(8, 4), 0.72)
		if b.q < 0.5:   # (the shadow's: a mitten)
			b.blob(W + D * 0.105 * s + Pn * 0.022 * s, Basis(Tf, D, Pn) * Basis(Vector3.RIGHT, 0.9), Vector3(0.037, 0.034, 0.016) * s, 8, 5); return
		for i in 4:
			var ln: float = [0.96, 1.03, 0.97, 0.8][i] * s; var fw: float = [1.0, 1.04, 0.99, 0.88][i] * s
			var p := W + D * 0.09 * s + Tf * (0.0305 - i * 0.0202) * s; var d := D; var pts := [p - D * 0.012 * s]; var rs := [0.0106 * fw]
			for j in 3:
				var pn := (Pn - d * Pn.dot(d)).normalized(); var a: float = [0.62, 1.05, 0.75][j]; d = (d * cos(a) + pn * sin(a)).normalized()
				var l2: float = [0.042, 0.027, 0.021][j] * ln
				pts.push_back(p + d * l2 * 0.5); rs.push_back([0.0103, 0.0097, 0.0094][j] * fw)
				if j == 2: pts.push_back(p + d * l2 * 0.84); rs.push_back(0.0077 * fw)   # (its end round)
				p += d * l2; pts.push_back(p); rs.push_back([0.0104, 0.0097, 0.003][j] * fw)
			_finger(pts, rs, -Pn)
		var q := W + D * 0.03 * s + Tf * 0.034 * s + Pn * 0.008 * s; var dt := (D * 0.72 + Tf * 0.5 + Pn * 0.42).normalized(); var tp := [q - dt * 0.012 * s]; var trs := [0.0135 * s]
		for j in 2:
			var pn2 := (Pn - dt * Pn.dot(dt)).normalized(); var a: float = [0.35, 0.5][j]; dt = (dt * cos(a) + pn2 * sin(a)).normalized(); var l3: float = [0.036, 0.029][j] * s
			tp.push_back(q + dt * l3 * 0.5); trs.push_back([0.0125, 0.0114][j] * s)
			if j == 1: tp.push_back(q + dt * l3 * 0.84); trs.push_back(0.0092 * s)
			q += dt * l3; tp.push_back(q); trs.push_back([0.0118, 0.0034][j] * s)
		_finger(tp, trs, -Pn)
		# a hard pad over the knuckles
		if L.has("wear"): return
		b.region = R_GEAR; b.col = Color("17191c"); b.pad(W + D * 0.074 * s - Pn * 0.0175 * s, Basis(Tf, D, Pn), Vector3(0.036, 0.013, 0.006) * s, 10, 5)

	func _finger(pts: Array, rs: Array, front: Vector3) -> void:
		b.tube(PackedVector3Array(pts), func(t: float, _d: Vector3, _c: Vector3) -> float:
			var f := t * (rs.size() - 1); var i := mini(int(f), rs.size() - 2); return lerpf(rs[i], rs[i + 1], f - i), b.n(7, 5), front)

	const LEG := [[0.955, 0.082], [0.9, 0.094], [0.84, 0.0965], [0.75, 0.09], [0.67, 0.081], [0.59, 0.075], [0.54, 0.0735], [0.508, 0.073], [0.47, 0.0705], [0.42, 0.069], [0.37, 0.0695], [0.33, 0.071], [0.295, 0.0735], [0.268, 0.071], [0.252, 0.058]]
	func _leg(sx: float) -> void:
		var th := TH_L if sx < 0.0 else TH_R; var H: Vector3 = R[th]; var K: Vector3 = R[th + 1]; var A: Vector3 = R[th + 2]; var lm: float = lerpf(1.0, L.limb, 0.55)
		b.region = L.get("cloth", R_PANTS); b.col = L.pants; b.weigh = func(p: Vector3) -> Dictionary: return _w_leg(p, sx)
		var path := PackedVector3Array(); var rr := PackedFloat32Array()
		for T: Array in LEG:
			var y: float = T[0] * k; path.push_back(Vector3(H.x, y, H.z) if y >= H.y else (H.lerp(K, (H.y - y) / (H.y - K.y)) if y >= K.y else K.lerp(A, (K.y - y) / (K.y - A.y)))); rr.push_back(float(T[1]) * lm)
		b.tube(path, func(_t: float, dir: Vector3, c: Vector3) -> float:
			var i := 0
			while i < path.size() - 2 and c.y < path[i + 1].y: i += 1
			var r := lerpf(rr[i], rr[i + 1], clampf((path[i].y - c.y) / maxf(1e-5, path[i].y - path[i + 1].y), 0.0, 1.0)); var a := atan2(dir.x, dir.z); var y := c.y / k
			r += 0.0028 * sin(a * 4.0 + y * 29.0) + 0.005 * sin(y * 88.0 + a) * exp(-pow((y - 0.5) / 0.07, 2.0)) + 0.0035 * sin(y * 120.0 + a * 2.0) * exp(-pow((y - 0.31) / 0.05, 2.0))
			return r * (1.0 - 0.05 * absf(dir.x)), b.n(20, 8), Vector3(0, 0, -1))
		if b.q < 0.5 or L.has("wear"): return
		# a pocket on the thigh, the knee's pad
		b.col = (L.pants as Color).darkened(0.08); b.pad(at(H.x + sx * 0.082 * lm, 0.69, 0.006), Basis(Vector3.UP, sx * 0.05), Vector3(0.017, 0.078 * k, 0.062))
		b.col = (L.pants as Color).darkened(0.2); b.pad(at(H.x + sx * 0.0845 * lm, 0.742, 0.006), Basis(Vector3.UP, sx * 0.05), Vector3(0.0175, 0.021 * k, 0.065))
		b.region = R_GEAR; b.col = Color("1d2023"); b.weigh = func(_p: Vector3) -> Dictionary: return {th: 0.42, th + 1: 0.58}
		b.blob(K + Vector3(0, 0.0, -0.052 * lm), Basis.IDENTITY, Vector3(0.052 * lm, 0.068 * k, 0.029), b.n(12, 6), b.n(8, 4), 0.72)

	const BOOT := [[0.089, 0.0, 0.03, 0.03], [0.087, 0.018, 0.012, 0.052], [0.078, 0.034, 0.0, 0.088], [0.05, 0.043, 0.0, 0.122], [0.012, 0.044, 0.0, 0.138], [-0.03, 0.043, 0.0, 0.118], [-0.07, 0.046, 0.0, 0.092], [-0.11, 0.051, 0.0, 0.076], [-0.145, 0.0525, 0.0, 0.068], [-0.17, 0.047, 0.002, 0.06], [-0.186, 0.035, 0.006, 0.051], [-0.194, 0.019, 0.013, 0.041], [-0.196, 0.0, 0.027, 0.027]]
	func _boot(sx: float) -> void:
		var ft := FT_L if sx < 0.0 else FT_R; var A: Vector3 = R[ft]; var T: Vector3 = R[ft + 1]; var K: Vector3 = R[ft - 1]; var fs: float = L.foot; var lm: float = lerpf(1.0, L.limb, 0.55)
		var turn := Basis(Vector3.UP, -sx * 0.1); var piv := Vector3(A.x, 0.0, A.z)   # (the toes a little out)
		b.region = R_BOOT; b.col = L.boot
		b.weigh = func(p: Vector3) -> Dictionary:
			if p.y > A.y: return ZombieArt._blend(ft, ft - 1, (p.y - A.y) / 0.06)
			return ZombieArt._blend(ft, ft + 1, (T.z + 0.02 - p.z) / 0.04)
		var path := PackedVector3Array([K.lerp(A, 0.545), K.lerp(A, 0.56), K.lerp(A, 0.75), K.lerp(A, 0.92), A + Vector3(0, -0.025, 0)])
		b.tube(path, func(t: float, dir: Vector3, _c: Vector3) -> float: return ((0.0625 if t > 0.02 else 0.054) - 0.011 * smoothstep(0.1, 0.75, t)) * lm + 0.004 * maxf(0.0, dir.z) * smoothstep(0.5, 0.2, t), b.n(20, 7), Vector3(0, 0, -1))
		var rows: Array = []; var refs: Array = []; var C := b.n(18, 7)
		for F: Array in BOOT:
			var z: float = float(F[0]) * fs; var hw: float = float(F[1]) * lerpf(1.0, fs, 0.8); var so: float = F[2]; var tp: float = float(F[3]) * k; var mid := (so + tp) * 0.5; var hh := (tp - so) * 0.5; var row := PackedVector3Array()
			for j in C:
				var a := TAU * j / C; var y := maxf(so, mid + hh * ZombieArt._sp(sin(a), 0.72))
				row.push_back(piv + turn * Vector3(hw * ZombieArt._sp(cos(a), 0.62), y, z))
			rows.push_back(row); refs.push_back(piv + turn * Vector3(0, mid, z))
		b.grid(rows, true, refs)

	func _vest() -> void:
		b.region = R_VEST; b.col = L.vest_c; b.weigh = _w_trunk
		_loft(L.vest, b.n(36, 12), 2.6)
		# the straps over the shoulders
		var V: Array = L.vest; var x: float = float(V[7][1]) * 0.72; var zf: float = float(V[7][3]) - float(V[7][2]); var zb: float = float(V[7][3]) + float(V[7][2]); var top: float = 1.491 if kind == "man" else 1.484
		for sx: float in [-1.0, 1.0]:
			var pts := [at(x * sx, 1.36, zf + 0.012), at(x * sx, 1.415, zf + 0.012), at(x * 0.98 * sx, top - 0.012, zf * 0.55), at(x * 0.97 * sx, top, 0.008), at(x * 0.98 * sx, top - 0.014, zb * 0.62), at(x * sx, 1.412, zb - 0.012), at(x * sx, 1.36, zb - 0.012)]
			b.tube(ArtKit.spline(pts, 2), func(_t: float, dir: Vector3, _c: Vector3) -> float: return lerpf(0.0095, 0.026, pow(absf(dir.x), 2.2)), b.n(10, 6), Vector3(1, 0, 0))

	func _gear() -> void:
		var V: Array = L.vest; var hw: float = V[2][1]; var hd: float = V[2][2]; var zf: float = float(V[2][3]) - hd; var kx: float = hw / 0.17
		# the belt, its buckle and pouches
		var S: Array = L.seat; b.region = R_GEAR; b.col = Color("191b1e"); b.weigh = _w_seat
		_loft([[0.955, float(S[1][1]) * 0.98, float(S[1][2]) * 0.98, S[1][3], 2.3], [0.957, float(S[1][1]) + 0.013, float(S[1][2]) + 0.013, S[1][3], 2.3], [0.997, float(S[1][1]) + 0.009, float(S[1][2]) + 0.011, S[1][3], 2.3], [0.999, float(S[1][1]) * 0.96, float(S[1][2]) * 0.96, S[1][3], 2.3]], b.n(36, 10), 2.3)
		if b.q < 0.5: _pack(kx); return
		b.col = Color("5b5f64"); b.pad(at(0, 0.976, float(S[1][3]) - float(S[1][2]) - 0.0125), Basis.IDENTITY, Vector3(0.024, 0.0185, 0.005))
		b.region = R_VEST; b.col = (L.vest_c as Color).darkened(0.06)
		var bx: float = float(S[1][1]) + 0.026
		b.pad(at(-bx * 0.97, 0.962, -0.02), Basis(Vector3.UP, 0.1), Vector3(0.024, 0.052, 0.046)); b.pad(at(-bx * 0.7, 0.965, 0.088), Basis(Vector3.UP, -0.75), Vector3(0.042, 0.048, 0.022))
		b.pad(at(bx * 0.74, 0.965, 0.086), Basis(Vector3.UP, 0.75), Vector3(0.042, 0.048, 0.022))
		# three magazines' pouches across the belly, their flaps; a radio on the left of the chest, its aerial
		b.weigh = _w_trunk
		for i in 3:
			var px := (i - 1) * 0.079 * kx; var bas := Basis(Vector3.UP, -(i - 1) * 0.2)
			b.col = (L.vest_c as Color).darkened(0.03); b.pad(at(px, 1.108, zf - 0.013 + 0.012 * absf(i - 1.0)), bas, Vector3(0.034 * kx, 0.062, 0.021))
			b.col = (L.vest_c as Color).lightened(0.05); b.pad(at(px, 1.152, zf - 0.0155 + 0.012 * absf(i - 1.0)), bas, Vector3(0.0355 * kx, 0.02, 0.022))
		var zc: float = float(V[4][3]) - float(V[4][2]); b.region = R_GEAR; b.col = Color("15171a")
		b.pad(at(-0.088 * kx, 1.262, zc + 0.001), Basis(Vector3.UP, 0.24), Vector3(0.024, 0.047, 0.017))
		b.tube(PackedVector3Array([at(-0.098 * kx, 1.29, zc + 0.006), at(-0.1 * kx, 1.37, zc + 0.012), at(-0.102 * kx, 1.45, zc + 0.026), at(-0.102 * kx, 1.452, zc + 0.026)]), func(t: float, _d: Vector3, _c: Vector3) -> float: return 0.0035 if t < 0.98 else 0.0005, 6)
		b.region = R_LAMP; b.col = ACCENT; b.blob(at(-0.078 * kx, 1.302, zc - 0.0125), Basis.IDENTITY, Vector3(0.0032, 0.0032, 0.0025), 8, 5)
		_pack(kx)
		# a holster on the right thigh, strapped round it
		var H: Vector3 = R[TH_R]; var lm: float = lerpf(1.0, L.limb, 0.55); b.region = R_GEAR; b.col = Color("1a1c1f"); b.weigh = func(p: Vector3) -> Dictionary: return _w_leg(Vector3(p.x, minf(p.y, H.y - 0.03), p.z), 1.0)
		b.pad(Vector3(H.x + 0.106 * lm, 0.8 * k, -0.028), Basis(Vector3.RIGHT, -0.08), Vector3(0.018, 0.074, 0.034)); b.pad(Vector3(H.x + 0.109 * lm, 0.872 * k, -0.014), Basis(Vector3.RIGHT, 0.32), Vector3(0.0135, 0.036, 0.02))
		for y: float in [0.835, 0.775]:
			b.tube(PackedVector3Array([Vector3(H.x, y * k + 0.012, 0.0), Vector3(H.x, y * k + 0.011, 0.0), Vector3(H.x, y * k - 0.011, 0.0), Vector3(H.x, y * k - 0.012, 0.0)]), func(t: float, _d: Vector3, _c: Vector3) -> float: return (0.0975 if t > 0.03 and t < 0.97 else 0.08) * lm, b.n(24, 8), Vector3(0, 0, -1))
		_headset()

	## a small pack on the back, 07 on it (the shader draws the number)
	func _pack(kx: float) -> void:
		var V: Array = L.vest; var zb: float = float(V[4][3]) + float(V[4][2])
		b.region = R_PACK; b.col = (L.vest_c as Color).lightened(0.03); b.weigh = func(p: Vector3) -> Dictionary: return ZombieArt._blend(SPINE, CHEST, (p.y / k - 1.06) / 0.14)
		b.pad(at(0, 1.248, zb + 0.032), Basis(Vector3.RIGHT, -0.03), Vector3(0.118 * kx, 0.142, 0.046), 18, 10, 0.32)
		if b.q < 0.5: return
		b.region = R_VEST; b.col = (L.vest_c as Color).darkened(0.05)
		b.pad(at(0, 1.158, zb + 0.077), Basis(Vector3.RIGHT, -0.03), Vector3(0.09 * kx, 0.042, 0.018))
		b.region = R_GEAR; b.col = Color("15171a")
		for sx: float in [-1.0, 1.0]: b.pad(at(0.052 * kx * sx, 1.158, zb + 0.095), Basis.IDENTITY, Vector3(0.008, 0.044, 0.003), 8, 6)
		b.tube(ArtKit.spline([at(-0.026, 1.385, zb + 0.03), at(-0.018, 1.409, zb + 0.034), at(0.018, 1.409, zb + 0.034), at(0.026, 1.385, zb + 0.03)], 3), func(_t: float, _d: Vector3, _c: Vector3) -> float: return 0.0052, 7, Vector3(0, 0, 1))

	## the headset: a cup over each ear, the band over the head, the microphone by the mouth
	func _headset() -> void:
		b.weigh = func(_p: Vector3) -> Dictionary: return {HEAD: 1.0}; b.region = R_GEAR; b.col = Color("1b1d21")
		var band: Array = []
		for i in 19:
			var a := lerpf(-1.46, 1.46, i / 18.0); var d := Vector3(sin(a), cos(a), 0.02).normalized(); var r := _head_r(d) + maxf(_hair_t(d), 0.0) + 0.006
			band.push_back(hp(HC + Vector3(0, 0, 0.012) + d * r))
		b.tube(PackedVector3Array(band), func(_t: float, dir: Vector3, _c: Vector3) -> float: return lerpf(0.0042, 0.0115, pow(absf(dir.z), 2.0)), 8, Vector3(0, 0, 1))
		for sx: float in [-1.0, 1.0]:
			var out := Vector3(sx, 0.0, 0.1).normalized(); var side := Vector3.UP.cross(out).normalized(); var bas := Basis(side, Vector3.UP, out)
			b.col = Color("121417"); b.pad(hp(Vector3(0.0815 * sx, 1.638, 0.013)), bas, Vector3(0.029, 0.037, 0.0125), 14, 6, 0.62)
			b.col = Color("2c3036"); b.pad(hp(Vector3(0.0945 * sx, 1.638, 0.014)), bas, Vector3(0.024, 0.0315, 0.0095), 14, 6, 0.55)
		b.col = Color("15171a")
		b.tube(ArtKit.spline([hp(Vector3(-0.096, 1.62, 0.0)), hp(Vector3(-0.092, 1.6, -0.035)), hp(Vector3(-0.07, 1.586, -0.072)), hp(Vector3(-0.042, 1.582, -0.096))], 4), func(t: float, _d: Vector3, _c: Vector3) -> float: return 0.0021 if t < 0.86 else 0.0052 * sin(PI * clampf((t - 0.84) / 0.17, 0.05, 0.97)), 7)
		b.region = R_LAMP; b.col = ACCENT; b.blob(hp(Vector3(-0.105, 1.652, 0.012)), Basis.IDENTITY, Vector3(0.0016, 0.0032, 0.0032), 6, 5)

# =====================================================================================================================
# the shader
# =====================================================================================================================
static func shader() -> Shader:
	if _shader == null:
		_shader = Shader.new(); _shader.code = BODY % [", shadows_disabled" if Gfx.fplus else "", NB * 3, Gfx.ALBEDO_GLSL]
	return _shader

## a material for one of them, with what the shader needs of their face
static func material(kind: String) -> ShaderMaterial:
	if kind == "leader": return LeaderArt.skin()
	var L := look(kind); var m := ShaderMaterial.new(); m.shader = shader()
	var rgb := func(c: Color) -> Vector3: return Vector3(c.r, c.g, c.b)
	m.set_shader_parameter("noise_tex", RaceArt.noise_tex())
	m.set_shader_parameter("hair_col", rgb.call(L.hair)); m.set_shader_parameter("iris_col", rgb.call(L.iris)); m.set_shader_parameter("lip_col", rgb.call(L.lip)); m.set_shader_parameter("accent", rgb.call(ACCENT))
	m.set_shader_parameter("tall", float(L.k)); m.set_shader_parameter("head_k", L.head_k); m.set_shader_parameter("face", Vector4(L.stubble, L.blush, L.lash, L.brow)); m.set_shader_parameter("eye_k", L.get("eyes", Vector3(1, 1, 0))); m.set_shader_parameter("brow_k", L.get("brows", Vector2.ZERO))
	var V: Array = L.vest; m.set_shader_parameter("pack_z", float(V[4][3]) + float(V[4][2]) + 0.05); m.set_shader_parameter("wide", float(V[2][1]) / 0.17)
	return m

const BODY := """
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx, fog_disabled%s;
stencil_mode write, compare_always, 2;   // (people take no moon shadow: MoonShadow.UNSHADOWED)
uniform vec4 bones[%d];        // each bone's move from where it lies at rest, three rows of a matrix each
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec3 hair_col = vec3(0.1);
uniform vec3 iris_col = vec3(0.3);
uniform vec3 lip_col = vec3(0.6);
uniform vec3 accent = vec3(0.95, 0.64, 0.23);
uniform float tall = 1.0;      // (how tall next to the man: his heights below)
uniform vec3 head_k = vec3(1.0);
uniform vec4 face = vec4(0.0); // stubble, blush, lashes, how thick the brows
uniform vec3 eye_k = vec3(1.0, 1.0, 0.0);   // how long and how open the eyes, and how they slant
uniform vec2 brow_k = vec2(0.0);            // the brows higher, and rising outward
uniform float pack_z = 0.2;
uniform float wide = 1.0;
uniform float blink = 0.0;     // the eyelids down (0..1)
uniform float fade = 1.0;      // how much of it is there (the camera right behind it: dots left out, no blending)
uniform float flash = 0.0;     // a hit's red
uniform float glow = 0.0;      // the coin's gold as it stands up again
uniform float rim = 1.0;       // the cold light round its edge that parts it from the night
uniform float shade = 0.0;     // standing in the moon's shadow (0..1)
uniform float lift = 0.0;      // in stage 5's bright rooms: the dark cloth lighter, or it is a black shape there
varying vec3 rp;
varying vec3 rn;
varying flat float reg;
varying float ao;
varying float left_arm;        // how much of it goes with the left arm (its armband)
%s
const vec3 HC = vec3(0.0, 1.655, -0.004);
vec3 lin(vec3 s) { return mix(s / 12.92, pow((s + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), s)); }
vec4 tri(vec3 p, vec3 n) {
	vec3 w = pow(abs(n), vec3(4.0)); w /= (w.x + w.y + w.z + 1e-5);
	return texture(noise_tex, p.yz) * w.x + texture(noise_tex, p.xz + 0.37) * w.y + texture(noise_tex, p.xy + 0.71) * w.z;
}
float seg(vec2 p, vec2 a, vec2 b) { vec2 pa = p - a; vec2 ba = b - a; return length(pa - ba * clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0)); }
float num07(vec2 p) {   // the 07: how far from its strokes' edge
	vec2 q = p + vec2(0.034, 0.0); vec2 d = abs(q) - vec2(0.0095, 0.0265);
	float o = abs(length(max(d, 0.0)) + min(max(d.x, d.y), 0.0) - 0.0095);
	vec2 s = p - vec2(0.034, 0.0);
	float v = min(seg(s, vec2(-0.0185, 0.036), vec2(0.0185, 0.036)), seg(s, vec2(0.0185, 0.036), vec2(-0.005, -0.036)));
	return min(o, v) - 0.0058;
}
void vertex() {
	rp = VERTEX; rn = NORMAL; reg = UV.x; ao = COLOR.a;
	vec4 v = vec4(VERTEX, 1.0);
	ivec4 b = ivec4(CUSTOM0 + 0.5) * 3;
	vec4 w = CUSTOM1;
	left_arm = dot(w, step(vec4(7.5), CUSTOM0) * step(CUSTOM0, vec4(9.5)));
	vec3 p = w.x * vec3(dot(bones[b.x], v), dot(bones[b.x + 1], v), dot(bones[b.x + 2], v));
	vec3 n = w.x * vec3(dot(bones[b.x].xyz, NORMAL), dot(bones[b.x + 1].xyz, NORMAL), dot(bones[b.x + 2].xyz, NORMAL));
	if (w.y > 0.0) {
		p += w.y * vec3(dot(bones[b.y], v), dot(bones[b.y + 1], v), dot(bones[b.y + 2], v));
		n += w.y * vec3(dot(bones[b.y].xyz, NORMAL), dot(bones[b.y + 1].xyz, NORMAL), dot(bones[b.y + 2].xyz, NORMAL));
	}
	if (w.z > 0.0) {
		p += w.z * vec3(dot(bones[b.z], v), dot(bones[b.z + 1], v), dot(bones[b.z + 2], v));
		n += w.z * vec3(dot(bones[b.z].xyz, NORMAL), dot(bones[b.z + 1].xyz, NORMAL), dot(bones[b.z + 2].xyz, NORMAL));
	}
	if (w.w > 0.0) {
		p += w.w * vec3(dot(bones[b.w], v), dot(bones[b.w + 1], v), dot(bones[b.w + 2], v));
		n += w.w * vec3(dot(bones[b.w].xyz, NORMAL), dot(bones[b.w + 1].xyz, NORMAL), dot(bones[b.w + 2].xyz, NORMAL));
	}
	VERTEX = p; NORMAL = normalize(n);
}
void fragment() {
	if (fade < 0.996) {   // (left out dot by dot, a 4 by 4 pattern)
		ivec2 px = ivec2(FRAGCOORD.xy) %% 4; int bx = px.x ^ px.y;
		int bay = ((bx & 1) << 3) | ((px.y & 1) << 2) | (bx & 2) | ((px.y & 2) >> 1);
		if ((float(bay) + 0.5) / 16.0 >= fade) discard;
	}
	int r = int(reg + 0.5);
	vec3 base = lin(COLOR.rgb);
	float nk = 1.0 - smoothstep(4.0, 9.0, length(VERTEX));
	vec4 nz = tri(rp * 3.0, rn); vec4 nf = tri(rp * 11.0, rn); vec4 nw = tri(rp * 37.0, rn);
	float rough = 0.7; float spec = 0.4; float h = 0.0; vec3 emis = vec3(0.0);
	vec3 q = vec3(rp.x, rp.y / tall, rp.z);                          // (at the man's heights)
	vec3 f = HC + vec3(rp.x, rp.y - HC.y * tall, rp.z - HC.z) / head_k;   // (the head as its table has it)
	vec3 skin = base;
	if (r == 0) {   // the face and neck
		base *= 1.0 + (nz.b - 0.5) * 0.14 + (nf.b - 0.5) * 0.08 * nk;
		float front = smoothstep(0.02, -0.03, f.z);
		vec2 e = vec2(abs(f.x), f.y);
		base = mix(base, base * vec3(1.12, 0.8, 0.76), face.y * 0.55 * front * exp(-dot(e - vec2(0.041, 1.618), e - vec2(0.041, 1.618)) / 0.00022));   // (her cheeks)
		base = mix(base, base * vec3(1.06, 0.84, 0.8), front * 0.4 * exp(-dot(vec2(f.x, f.y - 1.616), vec2(f.x, f.y - 1.616)) / 0.00012));   // the nose's tip
		base = mix(base, base * vec3(0.72, 0.6, 0.56), front * 0.5 * exp(-pow(length((e - vec2(0.0312, 1.6435)) * vec2(0.8, 1.0)) / 0.0165, 4.0)));   // round the eyes
		// lips, and the line between them
		float sm = f.x * f.x * 3.2; float ml = 1.5866 + sm + 0.0009 * cos(f.x * 190.0);
		float up = 1.5935 - 0.0011 * cos(f.x * 330.0) - f.x * f.x * 9.0; float lo = 1.5768 + f.x * f.x * 22.0;
		float lip = smoothstep(lo - 0.0012, lo + 0.0012, f.y) * (1.0 - smoothstep(up - 0.0008, up + 0.0008, f.y)) * (1.0 - smoothstep(0.0195, 0.023, abs(f.x))) * smoothstep(-0.05, -0.07, f.z);
		base = mix(base, lin(lip_col), lip * mix(0.5, 0.82, face.y));
		base = mix(base, base * 0.28, (1.0 - smoothstep(0.0004, 0.0013, abs(f.y - ml))) * (1.0 - smoothstep(0.02, 0.025, abs(f.x))) * smoothstep(-0.05, -0.07, f.z));
		base = mix(base, base * 0.35, (1.0 - smoothstep(0.0016, 0.0034, length(vec3(abs(f.x), f.y, f.z) - vec3(0.0062, 1.6095, -0.1045)))) * 0.8);   // nostrils
		// the brows: an arc over each eye, thinning outward
		float bt = clamp((e.x - 0.0135) / 0.039, 0.0, 1.0); float by = 1.6625 + 0.0052 * sin(bt * 2.5) - 0.0035 * bt * bt + brow_k.x + brow_k.y * (bt - 0.4);
		float bw = mix(0.0034, 0.0012, bt * bt) * face.w; float hairs = 0.75 + 0.5 * nw.r;
		float brow = (1.0 - smoothstep(bw * 0.6, bw * 1.25, abs(e.y - by))) * smoothstep(0.011, 0.0145, e.x) * (1.0 - smoothstep(0.0505, 0.0545, e.x)) * front;
		base = mix(base, lin(hair_col) * hairs, brow * 0.88);
		// stubble on the jaw, over the lip
		float beard = smoothstep(1.612, 1.594, f.y) * smoothstep(0.03, -0.02, f.z) * (1.0 - lip); beard *= 1.0 - 0.7 * smoothstep(0.004, 0.0, abs(length(vec2(f.x, f.y - 1.6)) - 0.004));
		base = mix(base, base * vec3(0.55, 0.56, 0.6), beard * face.x * (0.42 + 0.35 * nw.b));
		rough = 0.52; spec = 0.42; h = (nf.b - 0.5) * 0.00012 * nk + (nw.b - 0.5) * 0.00006 * nk;
		// the eyes: an almond left open between the lids, its ball standing out a little, the lashes, the lid's fold
		float s = sign(f.x); vec2 o = vec2((f.x - 0.0312 * s) * s, f.y - 1.6435); o.y -= o.x * eye_k.z; o /= eye_k.xy; float at_eye = front * step(f.z, -0.045);   // (x: out from the nose)
		float x = o.x / 0.0148;
		float upl = mix(0.0058 * (1.0 - x * x) + 0.0011 * x, -0.0042 * (1.0 - x * x), blink); float dnl = -0.0047 * (1.0 - x * x * 0.9) + 0.0012 * x;
		float open = smoothstep(-0.0003, 0.0003, upl - o.y) * smoothstep(-0.0003, 0.0003, o.y - dnl) * step(abs(x), 1.0) * at_eye;
		vec2 g = o - vec2(-0.0002, 0.0004); float ir = length(g);
		vec3 ball = lin(vec3(0.85, 0.83, 0.8)) * (0.62 + 0.38 * smoothstep(0.0, 0.0045, upl - o.y));
		vec3 iris = lin(iris_col) * (0.55 + 0.9 * smoothstep(0.0052, 0.002, ir) * (0.7 + 0.6 * nw.r));
		ball = mix(ball, iris, 1.0 - smoothstep(0.0048, 0.0054, ir));
		ball = mix(ball, vec3(0.004), 1.0 - smoothstep(0.002, 0.0025, ir));
		ball = mix(ball, vec3(1.0), (1.0 - smoothstep(0.0007, 0.0012, length(g - vec2(-0.0018 * s, 0.0021)))) * 0.9);   // (a glint)
		float fold = (1.0 - smoothstep(0.0, 0.0011, abs(o.y - upl - 0.0031 + 0.0012 * x * x))) * smoothstep(1.15, 0.8, abs(x)) * at_eye * (1.0 - blink);
		base = mix(base, base * vec3(0.55, 0.45, 0.42), fold * 0.6);
		float lash = (1.0 - smoothstep(0.0004, mix(0.0011, 0.0018, face.z), abs(o.y - upl))) * smoothstep(1.12, 0.96, abs(x)) * at_eye;
		float under = (1.0 - smoothstep(0.0002, 0.0008, abs(o.y - dnl))) * smoothstep(1.08, 0.9, abs(x)) * at_eye;
		base = mix(base, base * 0.5, under * 0.6); base = mix(base, ball, open); base = mix(base, vec3(0.012, 0.008, 0.006), lash * mix(0.7, 0.96, face.z));
		rough = mix(rough, 0.14, open); spec = mix(spec, 0.6, open); h = mix(h, 0.0022 * (1.0 - min(1.0, dot(o, o) / 0.00026)), step(length(o), 0.0161) * at_eye);
	}
	if (r == 1) {   // the shirt: a fine weave, an amber band round the left arm
		float weave = sin(rp.y * 1400.0) * sin((rp.x + rp.z) * 1400.0);
		base *= 1.0 + (nz.b - 0.5) * 0.3 + (nf.b - 0.5) * 0.14 * nk + weave * 0.05 * nk;
		if (left_arm > 0.6 && abs(q.y - 1.298) < 0.021) {
			float edge = smoothstep(0.021, 0.0195, abs(q.y - 1.298)); float bar = step(0.0125, abs(q.y - 1.298));
			base = mix(base, lin(accent) * (0.8 + 0.3 * nf.b), edge * (1.0 - bar * 0.0)); h += edge * 0.0008;
		}
		rough = 0.9; spec = 0.25; h += (nf.b - 0.5) * 0.0011 + weave * 0.00006 * nk;
	} else if (r == 2) {   // the trousers: twill, worn at the knees
		float twill = sin((rp.y * 1.2 + rp.x + rp.z) * 1100.0);
		base *= 1.0 + (nz.b - 0.5) * 0.34 + (nf.b - 0.5) * 0.16 * nk + twill * 0.04 * nk;
		base = mix(base, base * 1.22, exp(-pow((q.y - 0.52) / 0.07, 2.0)) * smoothstep(0.1, -0.6, rn.z) * 0.5);
		rough = 0.92; spec = 0.22; h = (nf.b - 0.5) * 0.0013 + twill * 0.00005 * nk;
	} else if (r == 3) {   // hair: strands running back and down
		float st = texture(noise_tex, vec2(atan(f.x, f.z + 0.02) * 5.0, f.y * 1.6 + f.z * 2.0)).r; float st2 = texture(noise_tex, vec2(f.x * 31.0 + f.z * 9.0, f.y * 2.3)).b;
		base *= 0.5 + 0.85 * st + 0.4 * st2; rough = 0.62; spec = 0.32; h = ((st - 0.5) * 0.0005 + (st2 - 0.5) * 0.0003) * nk;
	} else if (r == 5 || r == 10) {   // the vest and the pack: heavy nylon, rows of webbing stitched every four centimetres
		float weave = sin(rp.x * 900.0) * sin(rp.y * 900.0);
		base *= 1.0 + (nz.b - 0.5) * 0.24 + weave * 0.05 * nk;
		float row = fract(q.y / 0.0385); float web = smoothstep(0.16, 0.22, row) * (1.0 - smoothstep(0.78, 0.84, row));
		float col = fract(rp.x / (0.0385 * wide) + 0.5); float st = (1.0 - smoothstep(0.02, 0.05, min(col, 1.0 - col))) * web;
		float flat_ = smoothstep(0.55, 0.85, abs(rn.z));
		float num = 9.0;
		if (r == 10) { num = num07(vec2(rp.x, q.y - 1.285) / vec2(mix(1.0, wide, 0.6), 1.0)); flat_ *= smoothstep(0.004, 0.012, num) * step(q.y, 1.36); flat_ *= step(rn.z, 0.0) + step(0.0, rn.z) * step(q.y, 1.225); }
		base *= 1.0 + web * flat_ * 0.2 - st * flat_ * 0.35; h = web * flat_ * 0.0011 - st * flat_ * 0.0007 + (nf.b - 0.5) * 0.0005 + weave * 0.00006 * nk;
		if (r == 10 && rn.z > 0.35) {
			float ink = 1.0 - smoothstep(-0.0006, 0.0006, num); float worn = smoothstep(0.78, 0.55, nf.a);
			base = mix(base, lin(accent), ink * (0.55 + 0.45 * worn)); emis += lin(accent) * ink * 0.05;
		}
		rough = 0.86; spec = 0.3;
	} else if (r == 6) {   // gloves: leather and cloth
		base *= 1.0 + (nf.b - 0.5) * 0.4; rough = 0.72; spec = 0.35; h = (nf.g - 0.5) * 0.0006 + (nw.b - 0.5) * 0.0003 * nk;
	} else if (r == 7) {   // boots: leather above, a rubber sole
		float sole = 1.0 - smoothstep(0.019, 0.022, rp.y);
		base *= 1.0 + (nf.b - 0.5) * 0.4; base = mix(base, vec3(0.012), sole);
		float lace = smoothstep(0.35, 0.42, fract(q.y / 0.019)) * (1.0 - smoothstep(0.58, 0.65, fract(q.y / 0.019))) * (1.0 - smoothstep(0.014, 0.018, abs(abs(rp.x) - 0.108 * mix(1.0, wide, 0.7)))) * smoothstep(-0.2, -0.7, rn.z) * step(0.1, q.y);
		base = mix(base, vec3(0.05), lace * 0.7); h = (nf.b - 0.5) * 0.0008 + lace * 0.0012; rough = mix(0.55, 0.9, sole); spec = 0.45;
	} else if (r == 8) {   // plastic, webbing, pads
		base *= 1.0 + (nf.b - 0.5) * 0.25; rough = 0.5; spec = 0.45; h = (nw.b - 0.5) * 0.00015 * nk;
	} else if (r == 9) { rough = 0.6; emis = base * 0.14; }
	else if (r == 11) {   // a soldier's field dress: small squares of four colours, and the weave
		vec3 an = abs(rn); vec2 pq = (an.x > an.z ? vec2(rp.z, rp.y) : vec2(rp.x, rp.y)); vec2 px2 = (floor(pq / 0.0085) + 0.5) * 0.0085;
		float c1 = texture(noise_tex, px2 * 2.1 + 0.13).b * 0.65 + texture(noise_tex, px2 * 5.3).b * 0.35; float c2 = texture(noise_tex, px2 * 2.9 + 0.57).b * 0.6 + texture(noise_tex, px2 * 7.1 + 0.3).b * 0.4;
		vec3 camo = base; camo = mix(camo, lin(vec3(0.30, 0.33, 0.24)), step(0.52, c1)); camo = mix(camo, lin(vec3(0.44, 0.38, 0.29)), step(0.55, c2)); camo = mix(camo, lin(vec3(0.16, 0.17, 0.15)), step(0.62, c1) * step(c2, 0.5));
		base = mix(base * 0.8, camo, smoothstep(26.0, 9.0, length(VERTEX)) * 0.9 + 0.1); base *= 1.0 + (nf.b - 0.5) * 0.16 * nk; rough = 0.92; spec = 0.22; h = (nf.b - 0.5) * 0.0013;
	} else if (r == 12) { base *= 1.0 + (nf.b - 0.5) * 0.14 * nk; rough = 0.55; spec = 0.4; }   // bare hands
	else if (r == 13) { rough = 0.28; spec = 0.6; emis = base * 0.05; }   // brass
	base = mix(base, pow(base, vec3(0.7)) * 1.05, lift);
	if (!FRONT_FACING) base *= 0.45;
	// the little bumps (from how the bump height changes across the screen)
	vec3 dpx = dFdx(VERTEX); vec3 dpy = dFdy(VERTEX); float hx = dFdx(h); float hy = dFdy(h);
	vec3 r1 = cross(dpy, NORMAL); vec3 r2 = cross(NORMAL, dpx); float det = dot(dpx, r1);
	vec3 gr = sign(det) * (hx * r1 + hy * r2);
	NORMAL = normalize(mix(NORMAL, normalize(abs(det) * NORMAL - gr), nk));
	float nv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	emis += vec3(0.012, 0.018, 0.03) * pow(1.0 - nv, 3.0) * rim;
	emis += vec3(0.3, 0.02, 0.01) * flash; emis += lin(accent) * glow * (0.12 + 0.9 * pow(1.0 - nv, 2.0));
	ALBEDO = albedo_of(base); ROUGHNESS = rough; SPECULAR = spec; AO = ao * (1.0 - 0.35 * shade); AO_LIGHT_AFFECT = 0.5;
	EMISSION = albedo_of(emis);
}
"""
