class_name ZombieArt
extends RefCounted
## Stage 2's zombies, sculpted (1.84.0, the owner's: "스테이지2의 좀비 최고화질 3D 모델링으로 만들어", with ten cartoon
## pictures to go by): a lime-green zombie with a big round head, bulging white eyes, big ears and brown hair sticking up,
## a long thin neck, a torn brown T-shirt with a V torn at its neck, torn navy trousers to the calf, bare feet and long thin
## arms with clawed hands. One skinned mesh each (three of them, by distance); its bones are posed from the old body's five
## pivots (Enemies._animate and the rest still set those: how a zombie walks, fights, falls and is hit is as it was) and from
## springs of its own; the shader skins it (18 bones in a uniform: no Skeleton3D, one call a zombie a frame) and draws on
## it what the shots leave: holes with blood running from them, the cloth torn round them, the belly torn open. What it
## does as it is hit (the blood, the bits, the sounds, the twitches) draws on its own random numbers: nothing the fights
## draw on changes.
## 1.102.0, the owner's "좀비를 헤드샷해서 죽이면 머리가 터지는 연출을 추가해": a shot to the head that takes the last of its
## health bursts it (Rig.pop, from Enemies._behead): the shader folds the head away and shows the torn neck, which was tucked
## inside it all along (the mesh's UV2.y: the body, the head, the stump); blood pumps out of it as the body reels and drops;
## what flies off is HeadPop's.

# ---- the bones: where each is at rest, in the zombie's own frame (+z its front, the side of Enemies' arm_l at -x) ----
const HIPS := 0; const SPINE := 1; const CHEST := 2; const NECK := 3; const HEAD := 4; const JAW := 5
const UA_L := 6; const FA_L := 7; const HA_L := 8; const UA_R := 9; const FA_R := 10; const HA_R := 11
const TH_L := 12; const SH_L := 13; const FT_L := 14; const TH_R := 15; const SH_R := 16; const FT_R := 17
const NB := 18
const PARENT := [-1, 0, 1, 2, 3, 4, 2, 6, 7, 2, 9, 10, 0, 12, 13, 0, 15, 16]
const REST := [Vector3(0, 0.93, 0), Vector3(0, 1.06, -0.01), Vector3(0, 1.24, -0.015), Vector3(0, 1.43, -0.02), Vector3(0, 1.56, -0.005), Vector3(0, 1.6612, -0.0127),
	Vector3(-0.185, 1.415, -0.02), Vector3(-0.225, 1.15, -0.03), Vector3(-0.245, 0.915, -0.015), Vector3(0.185, 1.415, -0.02), Vector3(0.225, 1.15, -0.03), Vector3(0.245, 0.915, -0.015),
	Vector3(-0.095, 0.9, 0.0), Vector3(-0.1, 0.5, 0.012), Vector3(-0.105, 0.095, -0.01), Vector3(0.095, 0.9, 0.0), Vector3(0.1, 0.5, 0.012), Vector3(0.105, 0.095, -0.01)]
## the part of the body each bone is in, for the wounds (the shader draws a wound only on the part that was hit):
## 1 the trunk, 2 the head and neck, 3 the arms, 4 the legs
const GROUP := [1, 1, 1, 2, 2, 2, 3, 3, 3, 3, 3, 3, 4, 4, 4, 4, 4, 4]

# ---- what each piece is made of (UV.x), for the shader ----
const R_SKIN := 0; const R_SHIRT := 1; const R_PANTS := 2; const R_HAIR := 3; const R_EYE := 4; const R_MOUTH := 5; const R_TOOTH := 6; const R_NAIL := 7; const R_GUTS := 8

# ---- its colours, as the pictures have them (screen colours) ----
const C_SKIN := Color("86c41f"); const C_SKIN_DK := Color("5d8f14"); const C_SOCKET := Color("466f0e"); const C_LIP := Color("4d7610")
const C_MOUTH := Color("2a0806"); const C_TONGUE := Color("8a3528"); const C_TOOTH := Color("e4dab2"); const C_EYE := Color("eef2dc")
const C_EAR_IN := Color("5c8d14"); const C_HAIR := Color("553e24"); const C_HAIR_DK := Color("34261a"); const C_HAIR_LT := Color("735536")
## (the shirt and hair a little less red than the pictures' 744401: the village's fires are orange, and lit by them the
## pictures' own brown came out brick red)
const C_SHIRT := Color("6e4824"); const C_PANTS := Color("0a3e66"); const C_NAIL := Color("2e2a14"); const C_TOENAIL := Color("b9b276")
const C_GUTS := Color("e6a2a6"); const C_GUTS_DK := Color("a8485a")
## each zombie's own shade of its rags and its rot, by the old body's colours (Enemies.RAGS and ROT, drawn as before)
const SHIRT_TINT := [Vector3(1.0, 1.0, 1.0), Vector3(0.82, 0.92, 1.05), Vector3(0.7, 0.72, 0.78), Vector3(1.15, 1.1, 1.0), Vector3(0.78, 0.86, 0.92)]
const SKIN_TINT := [Vector3(1.0, 1.0, 1.0), Vector3(0.9, 1.0, 0.82), Vector3(1.06, 0.96, 1.12), Vector3(0.84, 0.9, 0.78)]
const CITY_SKIN := Vector3(0.86, 0.35, 9.6)   # (2-2's, in the storm over the city: long dead and grey, as in the owner's film, 1.102.0)
const DAY_SKIN := Vector3(0.6, 0.48, 1.9)   # over it by day (2-1's horde, 1.102.0): the drawing's lime is made for the village's night, and glares under a grey sky

# ---- the head: the skull, face and jaw as one surface round its middle ----
const HC := Vector3(0, 1.712, 0.005)
const HEAD_K := 120.0   # (how softly the shapes below run into each other: 1 / 120 m)
const HEAD_SHAPES := [   # ellipsoids: middle, radii
	[Vector3(0, 1.748, -0.012), Vector3(0.126, 0.132, 0.13)],   # the skull, big and round
	[Vector3(0, 1.672, 0.028), Vector3(0.094, 0.098, 0.098)],   # the face
	[Vector3(0, 1.612, 0.035), Vector3(0.07, 0.06, 0.075)],     # the jaw
	[Vector3(0, 1.578, 0.068), Vector3(0.04, 0.032, 0.036)],    # the chin
	[Vector3(-0.066, 1.69, 0.062), Vector3(0.042, 0.03, 0.04)], # the cheekbones
	[Vector3(0.066, 1.69, 0.062), Vector3(0.042, 0.03, 0.04)],
	[Vector3(0, 1.772, 0.068), Vector3(0.1, 0.026, 0.052)],     # the brow
	[Vector3(0, 1.698, 0.106), Vector3(0.015, 0.03, 0.022)],    # the nose's bridge...
	[Vector3(0, 1.677, 0.12), Vector3(0.017, 0.013, 0.015)],    # ...and its tip
	[Vector3(0, 1.73, -0.06), Vector3(0.1, 0.1, 0.09)]]         # the back of the skull
const EYE_C := Vector3(0.049, 1.737, 0.088)   # (and its mirror)
## the head, eyes, ears, teeth and hair are made at these sizes and then grown about the neck's top by HS: a cartoon's big
## head, as the pictures
const HS := 1.1
const HEAD_PIVOT := Vector3(0, 1.56, -0.005)
## where a shot strikes it (다음 버전), C-ㅂ-17, the owner's "스테이지2도 좀비 헤드샷으로 죽이면 부활 없게해": the head's ball is as big as the
## head is drawn, its hair and ears with it, and goes with the head's bone: as it walks stooped, lunges, falls, lies there and gets up (until
## then it stayed where a man's head is who stands straight: of the head you saw 65% counted from in front and half from the side, and as it fell
## or got up next to nothing). BALLS: where the four balls are from their bones (the head's, the chest's; the belly's and the knees' are at
## theirs); STAND: where they are of one who stands straight. GRAZE: a shot that goes into the head and passes the middle of a ball of the body
## farther off than this on its way there is not stopped by it: there is nothing of the body so far out (Enemies.raycast)
const HEAD_R := 0.17; const GRAZE := 0.2
const BALLS := [Vector3(0.0, 0.173, 0.01), Vector3(0.0, 0.07, 0.015)]
const STAND := [Vector3(0, 1.72, 0.01), Vector3(0, 1.3, 0), Vector3(0, 0.95, 0), Vector3(0, 0.48, 0)]
static func grown(p: Vector3) -> Vector3: return HEAD_PIVOT + (p - HEAD_PIVOT) * HS
const EYE_R := 0.033
const MOUTH_Y := 1.626   # the jaw's line: below it the face goes with the jaw
const MOUTH_EL := -0.677   # (the mouth's height seen from the head's middle, as an angle)
const GUT_C := Vector3(0.01, 1.03, 0.07)   # where the guts are tucked away to nothing until they spill
const CUT := 1.522                          # where its neck tears as its head bursts (1.102.0); the shader's CUT
const STUMP_C := Vector3(0, 1.5, -0.0135)   # where the head is folded away to then, and the stump's own bits until then
const SPURT := 1.7                          # how long the blood pumps out of it (seconds)

const SHIRT := [   # the shirt from its hem to its neck: height, half its width, half its depth, its middle (z), how square
	[0.855, 0.201, 0.132, 0.004, 2.6], [0.895, 0.197, 0.128, 0.002, 2.6], [0.95, 0.192, 0.124, 0.0, 2.6], [1.02, 0.189, 0.122, -0.001, 2.6],
	[1.09, 0.19, 0.124, -0.003, 2.6], [1.165, 0.195, 0.128, -0.005, 2.6], [1.24, 0.2, 0.131, -0.008, 2.6], [1.31, 0.205, 0.131, -0.012, 2.6],
	[1.37, 0.203, 0.126, -0.015, 2.5], [1.415, 0.192, 0.117, -0.017, 2.3], [1.445, 0.165, 0.104, -0.019, 2.1], [1.462, 0.13, 0.09, -0.02, 2.0],
	[1.472, 0.095, 0.074, -0.02, 2.0], [1.478, 0.072, 0.064, -0.02, 2.0]]
const PANTS := [   # the trousers' seat, from the waist (under the shirt, a little slimmer: it never shows through it) to the crotch
	[1.0, 0.16, 0.108, 0.0], [0.95, 0.166, 0.112, 0.0], [0.88, 0.174, 0.117, 0.002], [0.81, 0.175, 0.12, 0.004],
	[0.76, 0.16, 0.11, 0.006], [0.725, 0.132, 0.09, 0.006], [0.708, 0.09, 0.062, 0.006], [0.702, 0.03, 0.02, 0.006], [0.7, 0.0, 0.0, 0.006]]
const LEG_Y := [0.95, 0.9, 0.82, 0.74, 0.66, 0.58, 0.5, 0.45, 0.4, 0.37]   # the trouser legs, down to their torn hems
const LEG_R := [0.088, 0.09, 0.089, 0.086, 0.083, 0.08, 0.078, 0.079, 0.082, 0.087]
const SHIN := [[0.47, 0.044], [0.4, 0.047], [0.33, 0.044], [0.25, 0.037], [0.17, 0.031], [0.11, 0.028], [0.06, 0.03]]
const FOOT := [   # along the foot (z): half its width, its sole, its top
	[-0.068, 0.012, 0.014, 0.038], [-0.058, 0.026, 0.005, 0.058], [-0.035, 0.032, 0.003, 0.078], [0.0, 0.035, 0.003, 0.088], [0.04, 0.038, 0.003, 0.072],
	[0.08, 0.043, 0.003, 0.056], [0.12, 0.046, 0.003, 0.043], [0.152, 0.046, 0.004, 0.035], [0.168, 0.03, 0.01, 0.028]]
## the body as balls, for the shade the body casts on itself (the armpits, under the shirt, between the legs, round the eyes)
const AO_BALLS := [
	[Vector3(0, 1.725, 0.0), 0.132], [Vector3(0, 1.5, -0.01), 0.045], [Vector3(0, 1.3, -0.01), 0.17], [Vector3(0, 1.12, 0.0), 0.16], [Vector3(0, 0.95, 0.0), 0.16],
	[Vector3(0, 0.82, 0.0), 0.14], [Vector3(-0.0539, 1.7547, 0.0973), 0.036], [Vector3(0.0539, 1.7547, 0.0973), 0.036],
	[Vector3(-0.2, 1.33, -0.02), 0.06], [Vector3(-0.215, 1.2, -0.03), 0.038], [Vector3(-0.23, 1.05, -0.025), 0.034], [Vector3(-0.25, 0.86, 0.0), 0.04],
	[Vector3(0.2, 1.33, -0.02), 0.06], [Vector3(0.215, 1.2, -0.03), 0.038], [Vector3(0.23, 1.05, -0.025), 0.034], [Vector3(0.25, 0.86, 0.0), 0.04],
	[Vector3(-0.096, 0.75, 0.004), 0.085], [Vector3(-0.098, 0.6, 0.008), 0.08], [Vector3(-0.1, 0.48, 0.012), 0.075], [Vector3(-0.102, 0.33, 0.005), 0.045], [Vector3(-0.104, 0.18, 0.0), 0.035], [Vector3(-0.11, 0.04, 0.05), 0.045],
	[Vector3(0.096, 0.75, 0.004), 0.085], [Vector3(0.098, 0.6, 0.008), 0.08], [Vector3(0.1, 0.48, 0.012), 0.075], [Vector3(0.102, 0.33, 0.005), 0.045], [Vector3(0.104, 0.18, 0.0), 0.035], [Vector3(0.11, 0.04, 0.05), 0.045]]
## whose the balls are (0 the trunk and head, 1 2 the arms, 3 4 the legs) and whose each bone is; and how much of the shade
## of each falls on each (the arms swing out from the body as it walks, its arms out: what they cast and take is mostly
## their own, or the inside of an arm would stay dark held out in the light)
const AO_KIND := [0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 3, 3, 4, 4, 4, 4, 4, 4]
const KIND := [0, 0, 0, 0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3, 4, 4, 4]
const AO_W := [[1.0, 0.45, 0.45, 1.0, 1.0], [0.2, 1.0, 0.0, 0.0, 0.0], [0.2, 0.0, 1.0, 0.0, 0.0], [1.0, 0.0, 0.0, 1.0, 0.5], [1.0, 0.0, 0.0, 0.5, 1.0]]

## by distance: up close, middling, far (the bounds in metres, times its size)
const NEAR_R := 11.0; const MID_R := 26.0
static var _meshes: Array = []
static var _shader: Shader = null
static var _pool_shader: Shader = null
static var _pool_mesh: ArrayMesh = null
static var _made := 0
static var _gore_frame := -1; static var _gore_n := 0
const GORE_FRAME := 110   # (specks of blood and bits a frame at most, however many pellets land)

## the three meshes (made once, the first time: about a third of a second here)
static func meshes() -> Array:
	if _meshes.is_empty():
		for q: float in [1.0, 0.5, 0.25]: _meshes.push_back(_make(q))
	return _meshes

## ...and a fourth, plainer still, for the crowd of stage 2-1 far out in the field (1.102.0, Horde)
static var _crowd: ArrayMesh = null
static func crowd() -> ArrayMesh:
	if _crowd == null: _crowd = _make(0.13)
	return _crowd
## ...and two plainer than those, for 낮음 on a computer (Gfx.seem over 1; 1.105.0): the crowd's with its small folds given up,
## some 1,100 and 500 triangles in place of 2,300 (a little under a pixel off, as far away as they are drawn: FAR_R)
static var _specks: Array = []
static func specks() -> Array:
	if _specks.is_empty():
		for most: int in [1200, 560]: _specks.push_back(Gfx.thinned(crowd(), most))
	return _specks
const FAR_R := [42.0, 60.0]

## what one of the horde is at (1.102.0, stage 2-1: Horde sets it, Rig.act): waiting out in the field, running, pushing at
## what is before it, bent under those on top of it, climbing, reaching up the wall, hanging from its top, going over it,
## falling, lying
const IDLE := 0; const RUN := 1; const PUSH := 2; const CRUSH := 3; const CLIMB := 4; const REACH := 5; const HANG := 6; const HAUL := 7; const FLAIL := 8; const LIE := 9
## what the two hundred wear: most of them stage 2's brown shirt and blue trousers, the rest whatever they had on
const SHIRTS := ["6e4824", "6e4824", "5e4a36", "68675f", "50543a", "63302a", "8a8474", "434c56"]
const TROUSERS := ["0a3e66", "0a3e66", "2c3a48", "36373a", "5a5140", "463829"]
static func dye(from_: Color, to: String) -> Vector3:   # (the tint that turns one colour into another)
	var a := from_.srgb_to_linear(); var b := Color(to).srgb_to_linear(); return Vector3(b.r / a.r, b.g / a.g, b.b / a.b)
const CROWD_R := [4.5, 12.0, 42.0]   # (the horde's own bounds for the four meshes: there are two hundred of them)
## the ways they lie: the first is how stage 2's have always lain (the head turned one way or the other); each bone's turn
const LIES := [
	[Vector3(0, 0, 0), Vector3(0, 0, 0), Vector3(0, 0, 0), Vector3(-0.1, 0.0, 0.0), Vector3(-0.25, 0.65, 0.25), Vector3(0.45, 0, 0),
		Vector3(-0.45, 0.0, -1.3), Vector3(-0.55, 0.0, 0.0), Vector3(0.2, 0.0, 0.0), Vector3(-0.25, 0.0, 1.15), Vector3(-0.35, 0.0, 0.0), Vector3(0.2, 0.0, 0.0),
		Vector3(-0.12, 0.0, -0.2), Vector3(0.28, 0.0, 0.0), Vector3(-0.3, 0.0, 0.0), Vector3(-0.05, 0.0, 0.24), Vector3(0.12, 0.0, 0.0), Vector3(-0.2, 0.0, 0.0)],
	[Vector3(0, 0.1, 0), Vector3(0.05, 0.12, 0.06), Vector3(0.04, 0.2, 0.1), Vector3(-0.05, 0.2, 0.0), Vector3(-0.12, 0.7, 0.1), Vector3(0.4, 0, 0),
		Vector3(-2.55, 0.0, -0.4), Vector3(-0.45, 0.0, 0.0), Vector3(0.3, 0.0, 0.0), Vector3(0.2, 0.0, 0.5), Vector3(-0.9, 0.0, 0.0), Vector3(0.3, 0.0, 0.0),
		Vector3(-0.65, 0.0, -0.45), Vector3(1.25, 0.0, 0.0), Vector3(-0.3, 0.0, 0.0), Vector3(0.03, 0.0, 0.14), Vector3(0.16, 0.0, 0.0), Vector3(0.35, 0.0, 0.0)],
	[Vector3(0, -0.2, 0), Vector3(0.28, -0.1, 0.0), Vector3(0.26, -0.15, 0.06), Vector3(0.1, 0.0, 0.0), Vector3(0.1, -0.4, 0.2), Vector3(0.35, 0, 0),
		Vector3(-1.25, 0.0, -0.3), Vector3(-1.0, 0.0, 0.0), Vector3(0.4, 0.0, 0.0), Vector3(-0.8, 0.0, 0.55), Vector3(-1.15, 0.0, 0.0), Vector3(0.3, 0.0, 0.0),
		Vector3(-0.95, 0.0, -0.1), Vector3(1.3, 0.0, 0.0), Vector3(0.1, 0.0, 0.0), Vector3(-0.5, 0.0, 0.2), Vector3(0.95, 0.0, 0.0), Vector3(0.2, 0.0, 0.0)],
	[Vector3(0, 0.15, 0), Vector3(-0.05, -0.2, 0.0), Vector3(-0.08, -0.25, -0.1), Vector3(-0.1, -0.2, 0.0), Vector3(-0.3, -0.75, 0.15), Vector3(0.55, 0, 0),
		Vector3(-0.9, 0.0, -1.5), Vector3(-0.35, 0.0, 0.0), Vector3(0.1, 0.0, 0.0), Vector3(-2.2, 0.0, 0.85), Vector3(-0.85, 0.0, 0.0), Vector3(0.2, 0.0, 0.0),
		Vector3(-0.22, 0.0, -0.5), Vector3(0.6, 0.0, 0.0), Vector3(-0.2, 0.0, 0.0), Vector3(0.08, 0.0, 0.36), Vector3(0.1, 0.0, 0.0), Vector3(0.2, 0.0, 0.0)]]

# =====================================================================================================================
# the mesh
# =====================================================================================================================
class Build:
	var vs := PackedVector3Array(); var ns := PackedVector3Array(); var cs := PackedColorArray(); var uv := PackedVector2Array(); var uv2 := PackedVector2Array()
	var bones := PackedByteArray(); var wts := PackedByteArray(); var idx := PackedInt32Array(); var tops := PackedByteArray()
	var q := 1.0
	var region := 0; var col := Color.WHITE; var wet := 0.0; var hs := false   # (hs: grown as the head is, ZombieArt.grown)
	var part := 0.0   # (UV2.y: 0 the body, 1 the head, all that hs grows, gone once it bursts; 2 the stump's bits, seen only then)
	var paint := Callable()   # (point, normal) -> its colour, with how wet it is in alpha; or none: col and wet
	var weigh := Callable()   # (point) -> {bone: weight}

	func n(k: int, lo := 3) -> int: return maxi(lo, int(round(k * q)))

	func add(p: Vector3, nr: Vector3) -> int:
		var c := col; var w := wet
		if paint.is_valid():
			var pc: Color = paint.call(p, nr); c = Color(pc.r, pc.g, pc.b); w = pc.a
		vs.push_back(ZombieArt.grown(p) if hs else p); ns.push_back(nr.normalized()); cs.push_back(Color(c.r, c.g, c.b, 1.0)); uv2.push_back(Vector2(w, 1.0 if hs else part))
		_weights(weigh.call(p))
		return vs.size() - 1

	## the four bones that move it most, their weights summing to 255; its part of the body (UV.y) by the one that moves it most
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
		var tot := 0.0
		for i in 4: tot += bw[i]
		if tot <= 0.0: bi = [HIPS, 0, 0, 0]; bw = [1.0, 0.0, 0.0, 0.0]; tot = 1.0
		var by := [0, 0, 0, 0]; var sum := 0; var top := 0
		for i in 4:
			by[i] = int(round(bw[i] / tot * 255.0)); sum += by[i]
			if bw[i] > bw[top]: top = i
		by[top] += 255 - sum
		for i in 4: bones.push_back(bi[i]); wts.push_back(by[i])
		uv.push_back(Vector2(region, ZombieArt.GROUP[bi[top]])); tops.push_back(bi[top])

	## a face of three corners, turned to be seen from the side its normals point to (Godot: clockwise from the front)
	func tri(a: int, b: int, c: int) -> void:
		if (vs[c] - vs[a]).cross(vs[b] - vs[a]).dot(ns[a] + ns[b] + ns[c]) >= 0.0: idx.push_back(a); idx.push_back(b); idx.push_back(c)
		else: idx.push_back(a); idx.push_back(c); idx.push_back(b)

	## a surface through rows of points (each as many), its normals worked out from the points round each and turned away
	## from that row's point inside (refs)
	func grid(rows: Array, closed: bool, refs: Array) -> void:
		var R := rows.size(); var C: int = (rows[0] as PackedVector3Array).size(); var base := vs.size()
		for i in R:
			var row: PackedVector3Array = rows[i]; var up: PackedVector3Array = rows[maxi(i - 1, 0)]; var dn: PackedVector3Array = rows[mini(i + 1, R - 1)]
			for j in C:
				var jp := (j - 1 + C) % C if closed else maxi(j - 1, 0); var jn := (j + 1) % C if closed else mini(j + 1, C - 1)
				var nr := (row[jn] - row[jp]).cross(dn[j] - up[j]); var out: Vector3 = row[j] - (refs[i] as Vector3)
				if nr.length_squared() < 1e-14: nr = out
				if nr.dot(out) < 0.0: nr = -nr
				add(row[j], nr)
		var cspan := C if closed else C - 1
		for i in R - 1:
			var a0 := base + i * C; var a1 := base + (i + 1) * C
			for j in cspan:
				var j1 := (j + 1) % C
				tri(a0 + j, a1 + j, a1 + j1); tri(a0 + j, a1 + j1, a0 + j1)

	## a tube along a path; rf(t along it 0..1, the way out, the path's point) -> its radius there; jag(t, j) -> how far a
	## ring's point is moved along the path (a ragged hem); front: the way each ring's first point faces
	func tube(path: PackedVector3Array, rf: Callable, sides: int, front := Vector3(0, 0, 1), jag := Callable()) -> void:
		var R := path.size(); var rows: Array = []; var refs: Array = []
		var acc := PackedFloat32Array([0.0]); var tot := 0.0
		for k in range(1, R): tot += path[k].distance_to(path[k - 1]); acc.push_back(tot)
		for k in R:
			var tg := (path[mini(k + 1, R - 1)] - path[maxi(k - 1, 0)]).normalized()
			var nx := front - tg * front.dot(tg)
			if nx.length_squared() < 1e-4: nx = Vector3(1, 0, 0) - tg * tg.x   # (the path along the way the rings face: another way)
			nx = nx.normalized(); var bx := tg.cross(nx); var t := acc[k] / maxf(tot, 1e-6)
			var row := PackedVector3Array()
			for j in sides:
				var a := TAU * j / sides; var dir := nx * cos(a) + bx * sin(a)
				var pt := path[k] + dir * float(rf.call(t, dir, path[k]))
				if jag.is_valid(): pt += tg * float(jag.call(t, j))
				row.push_back(pt)
			rows.push_back(row); refs.push_back(path[k])
		grid(rows, true, refs)

	## a ball squashed to radii r along the axes of bas (its poles along bas.z); ex below 1 squares it off; warp(point, unit)
	## reshapes it in its own frame
	func blob(c: Vector3, bas: Basis, r: Vector3, nu: int, nv: int, ex := 1.0, warp := Callable()) -> void:
		var rows: Array = []; var refs: Array = []
		for i in nv + 1:
			var th := PI * i / nv; var row := PackedVector3Array()
			for j in nu:
				var ph := TAU * j / nu; var u := Vector3(sin(th) * cos(ph), sin(th) * sin(ph), cos(th))
				if ex != 1.0: u = Vector3(ZombieArt._sp(u.x, ex), ZombieArt._sp(u.y, ex), ZombieArt._sp(u.z, ex))
				var lp := u * r
				if warp.is_valid(): lp = warp.call(lp, u)
				row.push_back(c + bas * lp)
			rows.push_back(row); refs.push_back(c)
		grid(rows, true, refs)

	## the shade the body casts on itself, into each corner's alpha (1: open, less: in the body's shade)
	func shade() -> void:
		for i in vs.size():
			if uv2[i].y > 1.5: var c0 := cs[i]; c0.a = 0.95; cs[i] = c0; continue   # (the stump's bits: seen once the head over them is gone)
			var p := vs[i]; var nr := ns[i]; var open := 1.0; var ws: Array = ZombieArt.AO_W[ZombieArt.KIND[tops[i]]]
			for bn in ZombieArt.AO_BALLS.size():
				var wk: float = ws[ZombieArt.AO_KIND[bn]]
				if wk <= 0.0: continue
				var ball: Array = ZombieArt.AO_BALLS[bn]
				var to: Vector3 = ball[0] - p; var d2 := to.length_squared(); var rr: float = ball[1]
				if d2 <= rr * rr * 1.02: continue   # (inside it: its own)
				var k := nr.dot(to) / sqrt(d2)
				if k > 0.0: open *= 1.0 - minf(0.9, k * rr * rr / d2 * 0.85) * wk
			var c := cs[i]; c.a = clampf(pow(open, 1.25), 0.22, 1.0); cs[i] = c

	func mesh() -> ArrayMesh:
		var arr := []; arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = vs; arr[Mesh.ARRAY_NORMAL] = ns; arr[Mesh.ARRAY_COLOR] = cs; arr[Mesh.ARRAY_TEX_UV] = uv; arr[Mesh.ARRAY_TEX_UV2] = uv2
		# the bones and their weights go in as floats (each bone's number; each weight out of 1): the web's renderer
		# (Compatibility) read the bytes they were first kept in as something else, and every corner went to bones that are
		# not there (the body stood stiff, torn into streaks down to its feet). The rest of the game's meshes keep floats too
		var bf := PackedFloat32Array(); bf.resize(bones.size()); var wf := PackedFloat32Array(); wf.resize(wts.size())
		for i in bones.size(): bf[i] = bones[i]; wf[i] = wts[i] / 255.0
		arr[Mesh.ARRAY_CUSTOM0] = bf; arr[Mesh.ARRAY_CUSTOM1] = wf; arr[Mesh.ARRAY_INDEX] = idx
		var fl := (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)
		var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, fl)
		return m

static func _sp(x: float, e: float) -> float: return signf(x) * pow(absf(x), e)

## the whole body at a level of detail q (1 up close, 0.5, 0.25 far)
static func _make(q: float) -> ArrayMesh:
	var b := Build.new(); b.q = q
	b.hs = true; _head(b); _eyes(b); _ears(b)
	if q > 0.3: _mouth_bits(b)
	_hair(b); b.hs = false; _neck(b); _shirt(b); _sleeves(b); _arms(b)
	for sx: float in [-1.0, 1.0]: _hand(b, sx)
	_pants(b); _shins(b)
	for sx: float in [-1.0, 1.0]: _foot(b, sx)
	_guts(b); _stump(b)
	b.shade()
	return b.mesh()

# ---- the weights: which bones move each point, as it lies at rest ----
static func _blend(a: int, bb: int, t: float) -> Dictionary:
	t = clampf(t, 0.0, 1.0); t = t * t * (3.0 - 2.0 * t)
	if t <= 0.001: return {a: 1.0}
	if t >= 0.999: return {bb: 1.0}
	return {a: 1.0 - t, bb: t}

static func _mix(d1: Dictionary, d2: Dictionary, t: float) -> Dictionary:
	var out := {}
	for k in d1: out[k] = float(d1[k]) * (1.0 - t)
	for k in d2: out[k] = float(out.get(k, 0.0)) + float(d2[k]) * t
	return out

## how far along a chain of points p lies, nearest: the segment's number and the way along it (0..1)
static func _chain(p: Vector3, pts: Array) -> float:
	var best := INF; var s := 0.0
	for k in pts.size() - 1:
		var a: Vector3 = pts[k]; var bv: Vector3 = pts[k + 1]; var ab := bv - a
		var t := clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0); var d := p.distance_squared_to(a + ab * t)
		if d < best: best = d; s = k + t
	return s

static func _w_trunk(p: Vector3) -> Dictionary:
	var w := _blend(HIPS, SPINE, (p.y - 0.93) / 0.12) if p.y < 1.1 else _blend(SPINE, CHEST, (p.y - 1.12) / 0.12)
	var k := smoothstep(0.1, 0.2, absf(p.x)) * smoothstep(1.26, 1.38, p.y) * 0.5   # the shoulders go a little with the arms
	if k > 0.0: w = _mix(w, {UA_L if p.x < 0.0 else UA_R: 1.0}, k)
	var nk := smoothstep(1.43, 1.475, p.y) * (1.0 - smoothstep(0.06, 0.1, absf(p.x)))   # the neck's hole with the neck
	if nk > 0.0: w = _mix(w, {NECK: 1.0}, nk * 0.4)
	return w

static func _w_seat(p: Vector3) -> Dictionary:
	var w := {HIPS: 1.0} if p.y < 0.96 else _blend(HIPS, SPINE, (p.y - 0.96) / 0.08)
	var k := smoothstep(0.84, 0.72, p.y) * smoothstep(0.02, 0.08, absf(p.x)) * 0.6   # the crotch with the legs
	if k > 0.0: w = _mix(w, {TH_L if p.x < 0.0 else TH_R: 1.0}, k)
	return w

static func _w_neck(p: Vector3) -> Dictionary:
	return _blend(CHEST, NECK, (p.y - 1.41) / 0.07) if p.y < 1.5 else _blend(NECK, HEAD, (p.y - 1.53) / 0.07)

static func _w_head(p: Vector3) -> Dictionary:
	var j := smoothstep(MOUTH_Y + 0.002, MOUTH_Y - 0.016, p.y) * smoothstep(-0.01, 0.05, p.z)
	var w := _blend(HEAD, JAW, j)
	var nk := smoothstep(1.6, 1.54, p.y) * (1.0 - smoothstep(0.0, 0.05, p.z))   # under the skull, into the neck
	if nk > 0.0: w = _mix(w, {NECK: 1.0}, nk * 0.6)
	return w

static func _w_arm(p: Vector3, sx: float) -> Dictionary:
	var ua := UA_L if sx < 0.0 else UA_R
	var s := _chain(p, [REST[ua], REST[ua + 1], REST[ua + 2], REST[ua + 2] + Vector3(0, -0.25, 0)])
	var w := _blend(ua, ua + 1, (s - 0.9) / 0.2) if s < 1.5 else _blend(ua + 1, ua + 2, (s - 1.93) / 0.1)
	var ch := 1.0 - smoothstep(0.0, 0.14, s)   # the very top: a little with the chest
	if ch > 0.0: w = _mix(w, {CHEST: 1.0}, ch * 0.45)
	return w

static func _w_leg(p: Vector3, sx: float) -> Dictionary:
	var th := TH_L if sx < 0.0 else TH_R
	var s := _chain(p, [REST[th] + Vector3(0, 0.12, 0), REST[th], REST[th + 1], REST[th + 2], REST[th + 2] + Vector3(0, -0.06, 0.25)]) - 1.0
	if s < 0.0: return _blend(HIPS, th, (s + 0.6) / 0.6)
	if s < 1.5: return _blend(th, th + 1, (s - 0.88) / 0.24)
	return _blend(th + 1, th + 2, (s - 1.86) / 0.16)

# ---- the head ----
## how far the ray from the head's middle runs before it leaves the ellipsoid (0: it never meets it)
static func _exit(d: Vector3, c: Vector3, r: Vector3) -> float:
	var o := (HC - c) / r; var k := d / r
	var a := k.dot(k); var bq := o.dot(k); var cq := o.dot(o) - 1.0; var disc := bq * bq - a * cq
	if disc < 0.0: return 0.0
	return maxf(0.0, (-bq + sqrt(disc)) / a)

## where the mouth is (x: inside it, 0..1) and its lips (y), by the way out from the head's middle
static func _mouth(d: Vector3) -> Vector2:
	if d.z <= 0.2: return Vector2.ZERO
	var ax := atan2(d.x, d.z); var ay := asin(clampf(d.y, -1.0, 1.0)) - MOUTH_EL
	ay += 0.07 * ax - 0.12 * ax * ax   # (crooked: one corner lower than the other, the middle sagging open)
	var e := pow(ax / 0.3, 2.0) + pow(ay / 0.118, 2.0)
	return Vector2(clampf(1.0 - e, 0.0, 1.0), clampf(1.0 - absf(e - 1.3) / 0.5, 0.0, 1.0))

## the head's radius out along d: the shapes run together softly, less the hollows of the eyes and the open mouth
static func _head_r(d: Vector3, mouth := true) -> float:
	var s := 0.0
	for sh: Array in HEAD_SHAPES:
		var t := _exit(d, sh[0], sh[1])
		if t > 0.0: s += exp(HEAD_K * t)
	var r := log(s) / HEAD_K
	for sx: float in [-1.0, 1.0]:
		var ed := (Vector3(EYE_C.x * sx, EYE_C.y, EYE_C.z) - HC).normalized(); var a := acos(clampf(d.dot(ed), -1.0, 1.0))
		r -= 0.017 * exp(-a * a / 0.08)
		var ck := (Vector3(0.07 * sx, 1.655, 0.06) - HC).normalized(); var a2 := acos(clampf(d.dot(ck), -1.0, 1.0))   # sunken cheeks
		r -= 0.006 * exp(-a2 * a2 / 0.03)
	if mouth:
		var m := _mouth(d)
		r -= 0.026 * smoothstep(0.0, 0.5, m.x) - 0.0035 * m.y
	return r

static func _head_paint(p: Vector3, _n: Vector3) -> Color:
	var d := (p - HC).normalized(); var c := C_SKIN; var wet := 0.0
	for sx: float in [-1.0, 1.0]:
		var e := Vector3(EYE_C.x * sx, EYE_C.y, EYE_C.z)
		c = c.lerp(C_SOCKET, (1.0 - smoothstep(0.03, 0.058, p.distance_to(e))) * 0.85)   # dark round the eyes...
		var bag := (1.0 - smoothstep(0.0, 0.016, absf(p.y - (e.y - 0.043)))) * (1.0 - smoothstep(0.016, 0.034, absf(p.x - e.x))) * (1.0 if p.z > 0.04 else 0.0)
		c = c.lerp(C_SKIN_DK, bag * 0.55)   # ...and bags under them
		c = c.lerp(Color("1e2a06"), 1.0 - smoothstep(0.0035, 0.0075, p.distance_to(Vector3(0.0085 * sx, 1.668, 0.121))))   # nostrils
	var m := _mouth(d)
	if m.x > 0.0: c = C_LIP.lerp(C_MOUTH, smoothstep(0.0, 0.3, m.x)); wet = 1.0   # dark and wet inside
	elif m.y > 0.0: c = c.lerp(C_LIP, m.y * 0.85); wet = m.y * 0.5
	c = c.lerp(C_SKIN_DK, smoothstep(1.62, 1.555, p.y) * 0.4)   # under the jaw
	var fur := (1.0 - smoothstep(0.0, 0.004, absf(fmod(p.y - 1.79, 0.016) - 0.008))) * smoothstep(1.785, 1.8, p.y) * (1.0 - smoothstep(1.83, 1.845, p.y)) * smoothstep(0.06, 0.1, p.z) * (1.0 - smoothstep(0.03, 0.07, absf(p.x)))
	c = c.lerp(C_SKIN_DK, fur * 0.5)   # furrows on the brow
	c.a = wet
	return c

static func _head(b: Build) -> void:
	var nu := b.n(64, 12); var nv := b.n(44, 9); var rows: Array = []; var refs: Array = []
	for i in nv + 1:
		var v := float(i) / nv; var th := PI * v + 0.13 * sin(TAU * v)   # (the rows closer round the middle, where the face is)
		var row := PackedVector3Array()
		for j in nu:
			var s := 2.0 * j / nu - 1.0; var ph := PI * s * (0.6 + 0.4 * s * s)   # (and the columns closer at the front)
			var d := Vector3(sin(th) * sin(ph), cos(th), sin(th) * cos(ph))
			row.push_back(HC + d * _head_r(d))
		rows.push_back(row); refs.push_back(HC)
	b.region = R_SKIN; b.paint = func(p: Vector3, n: Vector3) -> Color: return _head_paint(p, n)
	b.weigh = func(p: Vector3) -> Dictionary: return _w_head(p)
	b.grid(rows, true, refs); b.paint = Callable()

static func _eyes(b: Build) -> void:
	b.region = R_EYE; b.col = C_EYE; b.wet = 1.0; b.weigh = func(_p: Vector3) -> Dictionary: return {HEAD: 1.0}
	for sx: float in [-1.0, 1.0]:
		var f := Vector3(0.2 * sx, 0.05, 1.0).normalized(); var x := Vector3.UP.cross(f).normalized(); var y := f.cross(x)
		b.blob(Vector3(EYE_C.x * sx, EYE_C.y, EYE_C.z), Basis(x, y, f), Vector3.ONE * EYE_R, b.n(22, 6), b.n(14, 4))
	b.wet = 0.0

static func _ears(b: Build) -> void:
	b.region = R_SKIN; b.weigh = func(_p: Vector3) -> Dictionary: return {HEAD: 1.0}
	for sx: float in [-1.0, 1.0]:
		var out := Vector3(sx * cos(0.5), 0.0, sin(0.5)); var up := Vector3(0.0, 1.0, -0.18).normalized(); var side := up.cross(out).normalized(); up = out.cross(side)
		var c := Vector3(0.131 * sx, 1.706, -0.008) + out * 0.006
		b.paint = func(p: Vector3, _n: Vector3) -> Color:
			var lp := p - c; var k := clampf(lp.dot(out) / 0.004, 0.0, 1.0) * (1.0 - smoothstep(0.02, 0.04, Vector2(lp.dot(side), lp.dot(up) / 1.3).length()))
			var cc := C_SKIN.lerp(C_EAR_IN, k)
			cc = cc.lerp(Color("2c4408"), (1.0 - smoothstep(0.004, 0.009, (lp - side * 0.008 * sx + up * 0.004).length())) * 0.8)   # its hole
			return Color(cc.r, cc.g, cc.b, 0.0)
		b.blob(c, Basis(side, up, out), Vector3(0.034, 0.047, 0.013), b.n(18, 6), b.n(12, 4), 1.0,
			func(lp: Vector3, u: Vector3) -> Vector3: return lp - Vector3(0, 0, 0.0105 * pow(maxf(u.z, 0.0), 1.5)))   # dished
	b.paint = Callable()

## the teeth (two big ones from the top, one from below) and the tongue, just inside the lips
static func _mouth_bits(b: Build) -> void:
	b.region = R_TOOTH; b.col = C_TOOTH; b.weigh = func(_p: Vector3) -> Dictionary: return {HEAD: 1.0}
	for t: Array in [[-0.0086, 0.0085, 0.0088, 0.0], [0.0077, 0.0082, 0.0081, 0.06]]:
		var d := Vector3(t[0], MOUTH_Y + t[1] - HC.y, 0.11).normalized(); var at := HC + d * (_head_r(d, false) - 0.007)
		b.blob(at, Basis(Vector3(0, 0, 1), t[3]), Vector3(0.0072, float(t[2]), 0.003), b.n(10, 4), b.n(6, 3), 0.45)
	b.weigh = func(_p: Vector3) -> Dictionary: return {JAW: 1.0}
	var dl := Vector3(0.016, MOUTH_Y - 0.0115 - HC.y, 0.11).normalized(); var atl := HC + dl * (_head_r(dl, false) - 0.008)
	b.blob(atl, Basis(Vector3(0, 0, 1), -0.1), Vector3(0.006, 0.0065, 0.0028), b.n(10, 4), b.n(6, 3), 0.45)
	b.region = R_MOUTH; b.col = C_TONGUE; b.wet = 1.0
	b.blob(Vector3(0.0, MOUTH_Y - 0.016, 0.086), Basis.IDENTITY, Vector3(0.026, 0.008, 0.024), b.n(12, 5), b.n(8, 3))
	b.wet = 0.0

static func _hair(b: Build) -> void:
	var rr := RandomNumberGenerator.new(); rr.seed = 8401
	var nu := b.n(56, 12); var nv := b.n(10, 3); var spikes := 14; var amp := PackedFloat32Array()
	for i in spikes: amp.push_back(rr.randf_range(0.35, 1.0))
	var rows: Array = []; var refs: Array = []
	for i in nv + 1:
		var t := float(i) / nv; var row := PackedVector3Array()
		for j in nu:
			var ph := TAU * j / nu - PI
			var fs := fposmod((ph + PI) / TAU * spikes, float(spikes)); var si := int(fs); var fr := fs - si
			var edge := 0.8 + 0.97 * (1.0 - cos(ph)) * 0.5 + 0.17 * amp[si] * (1.0 - absf(2.0 * fr - 1.0))   # the hairline, ragged at its edge
			var th := t * edge; var d := Vector3(sin(th) * sin(ph), cos(th), sin(th) * cos(ph))
			var thick := 0.003 + 0.012 * (1.0 - t * t) + 0.004 * sin(ph * 7.0 + t * 9.0) * t * (1.0 - t)
			row.push_back(HC + d * (_head_r(d) + thick))
		rows.push_back(row); refs.push_back(HC)
	b.region = R_HAIR; b.weigh = func(_p: Vector3) -> Dictionary: return {HEAD: 1.0}
	b.paint = func(p: Vector3, _n: Vector3) -> Color:
		var k := 0.5 + 0.5 * sin(p.x * 160.0 + p.z * 90.0) * sin(p.y * 120.0)
		var c := C_HAIR_DK.lerp(C_HAIR, 0.55 + 0.45 * k)
		return Color(c.r, c.g, c.b, 0.0)
	b.grid(rows, true, refs)
	var tufts := 11 if b.q >= 0.9 else (7 if b.q >= 0.45 else 4)   # and tufts sticking up
	for i in tufts:
		var th := rr.randf_range(0.08, 0.75); var ph := rr.randf_range(-PI, PI)
		if absf(ph) < 0.6: th *= 0.7   # (fewer far forward)
		var d := Vector3(sin(th) * sin(ph), cos(th), sin(th) * cos(ph)); var base := HC + d * (_head_r(d) + 0.006)
		var dir := (d + Vector3(rr.randf_range(-0.5, 0.5), rr.randf_range(0.2, 0.9), rr.randf_range(-0.7, 0.2))).normalized()
		var ln := rr.randf_range(0.045, 0.085); var r0 := rr.randf_range(0.018, 0.028)
		var bend := Vector3(rr.randf_range(-1, 1), 0.0, rr.randf_range(-1, 1)) * ln * 0.35
		var path := PackedVector3Array([base - dir * 0.01, base + dir * ln * 0.45 + bend * 0.4, base + dir * ln + bend])
		b.paint = func(p: Vector3, _n: Vector3) -> Color:
			var c := C_HAIR_DK.lerp(C_HAIR_LT, clampf((p - base).dot(dir) / ln, 0.0, 1.0) * 0.8)
			return Color(c.r, c.g, c.b, 0.0)
		b.tube(path, func(t: float, _d: Vector3, _c: Vector3) -> float: return r0 * (1.0 - t) * (1.0 - t * 0.3) + 0.0008, b.n(6, 3), Vector3(0, 0, 1) if absf(dir.z) < 0.9 else Vector3(1, 0, 0))
	b.paint = Callable()

static func _neck(b: Build) -> void:
	var path := ArtKit.spline([Vector3(0, 1.4, -0.02), Vector3(0, 1.5, -0.012), Vector3(0, 1.62, -0.004)], b.n(5, 2))
	b.region = R_SKIN; b.weigh = func(p: Vector3) -> Dictionary: return _w_neck(p)
	b.paint = func(p: Vector3, _n: Vector3) -> Color:
		var c := C_SKIN.lerp(C_SKIN_DK, smoothstep(1.57, 1.5, p.y) * 0.35 * smoothstep(0.0, 0.03, p.z) + smoothstep(1.47, 1.42, p.y) * 0.4)
		return Color(c.r, c.g, c.b, 0.0)
	b.tube(path, func(_t: float, dir: Vector3, c: Vector3) -> float:
		var y := c.y
		var r := 0.07 if y < 1.42 else (lerpf(0.066, 0.042, smoothstep(1.44, 1.5, y)) if y < 1.56 else lerpf(0.043, 0.05, smoothstep(1.56, 1.62, y)))
		r += 0.004 * maxf(0.0, absf(dir.dot(Vector3(0.62, 0, 0.78).normalized())) - 0.9) * 10.0 * smoothstep(1.46, 1.5, y)   # the cords at the front
		r += 0.006 * maxf(0.0, dir.z - 0.9) * 10.0 * exp(-pow((y - 1.515) / 0.018, 2.0))   # its apple
		return r, b.n(16, 6))
	b.paint = Callable()

static func _shirt(b: Build) -> void:
	var rr := RandomNumberGenerator.new(); rr.seed = 8402
	var C := b.n(48, 12); var teeth := 12; var depth := PackedFloat32Array()
	for i in teeth: depth.push_back(rr.randf_range(0.02, 0.066))
	var rows: Array = []; var refs: Array = []
	var list: Array = SHIRT if b.q > 0.6 else [SHIRT[0], SHIRT[2], SHIRT[4], SHIRT[6], SHIRT[7], SHIRT[9], SHIRT[10], SHIRT[11], SHIRT[13]]
	for i in list.size():
		var L: Array = list[i]; var y: float = L[0]; var row := PackedVector3Array()
		for j in C:
			var a := TAU * j / C; var s := sin(a); var c := cos(a); var e: float = 2.0 / float(L[4])
			var x: float = L[1] * _sp(s, e); var z: float = L[3] + L[2] * _sp(c, e)
			var fold := 0.003 * sin(a * 6.0 + y * 25.0) * (1.0 - smoothstep(1.3, 1.45, y))
			x += s * fold; z += c * fold
			var yy := y
			if i <= 1:   # the hem torn into points
				var fs := float(j) / C * teeth; var ti := int(fs) % teeth; var fr := fs - floorf(fs)
				yy -= depth[ti] * (1.0 - absf(2.0 * fr - 1.0)) * (1.0 if i == 0 else 0.25)
			if z > 0.0 and yy > 1.33 + absf(x) * 1.7: z -= 0.012 * smoothstep(1.33 + absf(x) * 1.7, 1.37 + absf(x) * 1.7, yy)   # the torn V, sunk a little
			row.push_back(Vector3(x, yy, z))
		rows.push_back(row); refs.push_back(Vector3(0, y, float(L[3])))
	b.region = R_SHIRT; b.col = C_SHIRT; b.weigh = func(p: Vector3) -> Dictionary: return _w_trunk(p)
	b.grid(rows, true, refs)

static func _sleeves(b: Build) -> void:
	b.region = R_SHIRT; b.col = C_SHIRT
	for sx: float in [-1.0, 1.0]:
		var ua := UA_L if sx < 0.0 else UA_R; var S: Vector3 = REST[ua]; var E: Vector3 = REST[ua + 1]; var H := S + (E - S) * 0.45
		var A := Vector3(0.12 * sx, 1.36, -0.02)   # (inside the shirt: the tube's open end never shows)
		var path := PackedVector3Array([A, A.lerp(S, 0.5), S, S.lerp(H, 0.34), S.lerp(H, 0.67), H])
		var rr := RandomNumberGenerator.new(); rr.seed = 8403 + int(sx)
		var dep := PackedFloat32Array()
		for i in 5: dep.push_back(rr.randf_range(0.012, 0.04))
		var sides := b.n(24, 6)
		b.weigh = func(p: Vector3) -> Dictionary:
			var t := clampf((p - A).dot(H - A) / (H - A).length_squared(), 0.0, 1.0)
			return _mix({CHEST: 1.0}, {ua: 1.0}, smoothstep(0.15, 0.6, t))
		b.tube(path, func(t: float, _d: Vector3, _c: Vector3) -> float: return lerpf(0.05, 0.07, smoothstep(0.0, 0.41, t)) - 0.006 * smoothstep(0.6, 1.0, t), sides, Vector3(0, 0, 1),
			func(t: float, j: int) -> float:
				if t < 0.99: return 0.0
				var fs := float(j) / sides * 5.0; return dep[int(fs) % 5] * (1.0 - absf(2.0 * (fs - floorf(fs)) - 1.0)))

static func _arms(b: Build) -> void:
	b.region = R_SKIN
	b.paint = func(p: Vector3, _n: Vector3) -> Color:
		var c := C_SKIN.lerp(C_SKIN_DK, (1.0 - smoothstep(1.27, 1.33, p.y)) * smoothstep(1.2, 1.3, p.y) * 0.35)   # in the sleeve's shade
		return Color(c.r, c.g, c.b, 0.0)
	for sx: float in [-1.0, 1.0]:
		var ua := UA_L if sx < 0.0 else UA_R; var S: Vector3 = REST[ua]; var E: Vector3 = REST[ua + 1]; var W: Vector3 = REST[ua + 2]; var D := (W - E).normalized()
		var path := ArtKit.spline([Vector3(0.15 * sx, 1.4, -0.02), S, E, W, W + D * 0.026], b.n(6, 2))
		b.weigh = func(p: Vector3) -> Dictionary: return _w_arm(p, sx)
		b.tube(path, func(_t: float, dir: Vector3, c: Vector3) -> float:
			var s := _chain(c, [S, E, W]); var r := 0.0
			if s < 1.0: r = lerpf(0.042, 0.033, s) + 0.005 * sin(PI * clampf(s * 1.25, 0.0, 1.0))
			else: r = 0.032 + 0.007 * sin(PI * clampf((s - 1.0) * 1.5, 0.0, 1.0)) - 0.007 * smoothstep(1.55, 2.0, s)
			r += 0.007 * exp(-pow((s - 1.0) / 0.06, 2.0)) * maxf(0.0, -dir.z)   # the elbow's point
			if s > 1.0: r *= 1.0 - 0.14 * absf(dir.z) * smoothstep(1.0, 1.4, s)   # (the forearm flatter front to back)
			return r, b.n(14, 5))
	b.paint = Callable()

## a clawed hand hanging from the wrist, its palm to the body: four long fingers bent like claws, dark nails, a thumb
static func _hand(b: Build, sx: float) -> void:
	var ha := HA_L if sx < 0.0 else HA_R; var W: Vector3 = REST[ha]; var D := (W - (REST[ha - 1] as Vector3)).normalized()
	var Pn := Vector3(-sx, 0, 0); Pn = (Pn - D * Pn.dot(D)).normalized(); var Tf := D.cross(Pn)
	if Tf.z < 0.0: Tf = -Tf
	b.region = R_SKIN; b.weigh = func(p: Vector3) -> Dictionary: return _blend(ha - 1, ha, ((p - W).dot(D) + 0.012) / 0.024)
	var palm := func(_p: Vector3, nr: Vector3) -> Color:
		var c := C_SKIN.lerp(C_SKIN_DK, clampf(nr.dot(Pn), 0.0, 1.0) * 0.3)   # the palm a little darker
		return Color(c.r, c.g, c.b, 0.0)
	b.paint = palm
	b.blob(W + D * 0.042 + Pn * 0.002, Basis(Tf, D, Pn), Vector3(0.04, 0.046, 0.017), b.n(16, 6), b.n(10, 4), 0.7)
	if b.q < 0.3:   # far off: a mitten
		b.blob(W + D * 0.098 + Pn * 0.012, Basis(Tf, D, Pn) * Basis(Vector3.RIGHT, 0.5), Vector3(0.036, 0.04, 0.013), 8, 5)
		b.paint = Callable(); return
	for k in 4:
		var L: float = [0.95, 1.0, 0.95, 0.78][k]; var fw: float = [1.0, 1.04, 0.98, 0.85][k]
		var K := W + D * 0.083 + Tf * (0.026 - k * 0.0175) + Pn * 0.001
		var d := (D + Tf * float([0.14, 0.04, -0.05, -0.15][k])).normalized()
		var pts := [K]; var rs := [0.0105 * fw]
		var p := K
		for s in 3:
			var pn := (Pn - d * Pn.dot(d)).normalized(); var a: float = [0.35, 0.55, 0.45][s]; d = (d * cos(a) + pn * sin(a)).normalized()
			var ln: float = [0.04, 0.028, 0.022][s] * L
			pts.push_back(p + d * ln * 0.5); rs.push_back([0.0095, 0.0088, 0.0078][s] * fw)
			p += d * ln; pts.push_back(p); rs.push_back([0.0102, 0.009, 0.0016][s] * fw)
		if b.q > 0.6:   # its nail: a dark claw on the back of its tip, past it
			var pn3 := (Pn - d * Pn.dot(d)).normalized(); var x := d.cross(pn3)
			b.region = R_NAIL; b.paint = Callable(); b.col = C_NAIL
			b.blob(p - d * 0.006 - pn3 * 0.0058, Basis(x, d, -pn3), Vector3(0.0058, 0.012, 0.0026), 8, 6, 1.0,
				func(lp: Vector3, u: Vector3) -> Vector3: return Vector3(lp.x * (1.0 - 0.65 * maxf(u.y, 0.0)), lp.y, lp.z - 0.002 * maxf(u.y, 0.0)))
			b.region = R_SKIN; b.paint = palm
		var path := PackedVector3Array(pts)
		b.tube(path, func(t: float, _dd: Vector3, _c: Vector3) -> float:
			var f := t * (rs.size() - 1); var i := mini(int(f), rs.size() - 2); return lerpf(rs[i], rs[i + 1], f - i), b.n(8, 4), -Pn)
	# the thumb
	var T0 := W + D * 0.025 + Tf * 0.03 + Pn * 0.012; var dt := (D * 0.55 + Tf * 0.55 + Pn * 0.62).normalized()
	var tp := [T0]; var trs := [0.013]; var q := T0
	for s in 2:
		var pn := (Pn - dt * Pn.dot(dt)).normalized(); var a: float = [0.3, 0.4][s]; dt = (dt * cos(a) + pn * sin(a)).normalized()
		var ln: float = [0.034, 0.028][s]
		tp.push_back(q + dt * ln * 0.5); trs.push_back([0.0118, 0.0098][s]); q += dt * ln; tp.push_back(q); trs.push_back([0.011, 0.0018][s])
	b.tube(PackedVector3Array(tp), func(t: float, _dd: Vector3, _c: Vector3) -> float:
		var f := t * (trs.size() - 1); var i := mini(int(f), trs.size() - 2); return lerpf(trs[i], trs[i + 1], f - i), b.n(8, 4), -Pn)
	b.paint = Callable()

static func _pants(b: Build) -> void:
	var rows: Array = []; var refs: Array = []; var C := b.n(36, 10)
	for L: Array in PANTS:
		var y: float = L[0]; var row := PackedVector3Array()
		for j in C:
			var a := TAU * j / C
			row.push_back(Vector3(float(L[1]) * _sp(sin(a), 0.83), y, float(L[3]) + float(L[2]) * _sp(cos(a), 0.83)))
		rows.push_back(row); refs.push_back(Vector3(0, y + 0.02, float(L[3])))
	b.region = R_PANTS; b.col = C_PANTS; b.weigh = func(p: Vector3) -> Dictionary: return _w_seat(p)
	b.grid(rows, true, refs)
	var rr := RandomNumberGenerator.new(); rr.seed = 8404
	for sx: float in [-1.0, 1.0]:
		var th := TH_L if sx < 0.0 else TH_R; var H: Vector3 = REST[th]; var K: Vector3 = REST[th + 1]; var A: Vector3 = REST[th + 2]
		var path := PackedVector3Array()
		for y: float in LEG_Y:
			var c := Vector3(H.x, y, H.z) if y >= H.y else (H.lerp(K, (H.y - y) / (H.y - K.y)) if y >= K.y else K.lerp(A, (K.y - y) / (K.y - A.y)))
			c.x += sx * 0.006 * smoothstep(0.5, 0.37, y); path.push_back(c)
		var dep := PackedFloat32Array()
		for i in 6: dep.push_back(rr.randf_range(0.012, 0.036))
		var sides := b.n(24, 6)
		b.weigh = func(p: Vector3) -> Dictionary: return _w_leg(p, sx)
		b.tube(path, func(_t: float, dir: Vector3, c: Vector3) -> float:
			var y := c.y; var f := 0.0
			for i in LEG_Y.size() - 1:
				if y <= LEG_Y[i] and y >= LEG_Y[i + 1]: f = i + (LEG_Y[i] - y) / (LEG_Y[i] - LEG_Y[i + 1])
			var i0 := mini(int(f), LEG_Y.size() - 2); var r := lerpf(LEG_R[i0], LEG_R[i0 + 1], f - i0)
			var a := atan2(dir.x, dir.z)
			r += 0.0035 * sin(a * 5.0 + y * 31.0) + 0.005 * sin(y * 95.0) * exp(-pow((y - 0.5) / 0.06, 2.0)) * maxf(0.0, dir.z)   # folds, creases at the knee
			return r * (1.0 - 0.05 * absf(dir.z)), sides, Vector3(0, 0, 1),
			func(t: float, j: int) -> float:
				if t < 0.99: return 0.0
				var fs := float(j) / sides * 6.0; return dep[int(fs) % 6] * (1.0 - absf(2.0 * (fs - floorf(fs)) - 1.0)))

static func _shins(b: Build) -> void:
	b.region = R_SKIN
	b.paint = func(p: Vector3, _n: Vector3) -> Color:
		var c := C_SKIN.lerp(C_SKIN_DK, (1.0 - smoothstep(0.33, 0.4, p.y)) * smoothstep(0.3, 0.38, p.y) * 0.3)   # in the hem's shade
		return Color(c.r, c.g, c.b, 0.0)
	for sx: float in [-1.0, 1.0]:
		var th := TH_L if sx < 0.0 else TH_R; var K: Vector3 = REST[th + 1]; var A: Vector3 = REST[th + 2]
		var pts := []
		for S: Array in SHIN:
			var y: float = S[0]; pts.push_back(K.lerp(A, (K.y - y) / (K.y - A.y)) if y >= A.y else Vector3(A.x + sx * 0.002, y, A.z - 0.002))
		var path := ArtKit.spline(pts, b.n(2, 1))
		b.weigh = func(p: Vector3) -> Dictionary: return _w_leg(p, sx)
		b.tube(path, func(_t: float, dir: Vector3, c: Vector3) -> float:
			var y := c.y; var r: float = SHIN[0][1]
			for i in SHIN.size() - 1:
				var y0: float = SHIN[i][0]; var y1: float = SHIN[i + 1][0]
				if y <= y0 and y >= y1: r = lerpf(SHIN[i][1], SHIN[i + 1][1], (y0 - y) / (y0 - y1))
			if y < float(SHIN[SHIN.size() - 1][0]): r = SHIN[SHIN.size() - 1][1]
			r += 0.008 * maxf(0.0, -dir.z) * exp(-pow((y - 0.39) / 0.06, 2.0))   # the calf
			r += 0.005 * absf(dir.x) * exp(-pow((y - 0.1) / 0.018, 2.0))   # the ankle's bones
			return r, b.n(14, 5))
	b.paint = Callable()

static func _foot(b: Build, sx: float) -> void:
	var ft := FT_L if sx < 0.0 else FT_R; var A: Vector3 = REST[ft]; var cx := sx * 0.108
	var turn := Basis(Vector3.UP, sx * 0.12)   # (the toes a little out)
	var piv := Vector3(A.x, 0.0, A.z)
	var rows: Array = []; var refs: Array = []; var C := b.n(16, 6)
	for F: Array in FOOT:
		var z: float = F[0]; var hw: float = F[1]; var so: float = F[2]; var tp: float = F[3]; var mid := (so + tp) * 0.5; var hh := (tp - so) * 0.5
		var row := PackedVector3Array()
		for j in C:
			var a := TAU * j / C; var y := maxf(so, mid + hh * _sp(sin(a), 0.75))
			row.push_back(piv + turn * (Vector3(cx + hw * _sp(cos(a), 0.6), y, z) - piv))
		rows.push_back(row); refs.push_back(piv + turn * (Vector3(cx, mid, z) - piv))
	b.region = R_SKIN; b.weigh = func(p: Vector3) -> Dictionary: return _w_leg(p, sx)
	b.paint = func(p: Vector3, _n: Vector3) -> Color:
		var c := C_SKIN.lerp(C_SKIN_DK, (1.0 - smoothstep(0.0, 0.02, p.y)) * 0.45)   # the soles darker
		return Color(c.r, c.g, c.b, 0.0)
	b.grid(rows, true, refs)
	if b.q < 0.3: b.paint = Callable(); return
	for i in 5:   # the toes, the big one inside
		var off: float = [0.024, 0.006, -0.009, -0.022, -0.034][i] * -sx; var r: float = [0.016, 0.0115, 0.0105, 0.0098, 0.009][i]; var ln: float = [0.036, 0.03, 0.027, 0.024, 0.02][i]
		var c := piv + turn * (Vector3(cx + off, r * 0.95, 0.152 + ln * 0.45) - piv)
		var bas := turn * Basis(Vector3.RIGHT, 0.15)
		b.paint = func(p: Vector3, _n: Vector3) -> Color:
			var lp := bas.inverse() * (p - c); var nail := smoothstep(0.2, 0.5, lp.y / r) * smoothstep(0.0, 0.5, lp.z / (ln * 0.5))
			var cc := C_SKIN.lerp(C_TOENAIL, nail * 0.8).lerp(C_SKIN_DK, (1.0 - smoothstep(0.0, 0.012, p.y)) * 0.4)
			return Color(cc.r, cc.g, cc.b, 0.0)
		b.blob(c, bas, Vector3(r, r * 0.82, ln * 0.5 + r * 0.4), b.n(10, 4), b.n(7, 3))
	b.paint = Callable()

## the guts, hanging out of the belly in loops: tucked away to nothing in the shader until the zombie is down to 30%
static func _guts(b: Build) -> void:
	var ctl := [Vector3(0.01, 1.04, 0.06), Vector3(0.0, 1.03, 0.13), Vector3(-0.04, 1.0, 0.16), Vector3(-0.066, 0.95, 0.15), Vector3(-0.03, 0.92, 0.176), Vector3(0.02, 0.94, 0.17),
		Vector3(0.052, 0.9, 0.156), Vector3(0.025, 0.85, 0.17), Vector3(-0.03, 0.862, 0.166), Vector3(-0.052, 0.81, 0.15), Vector3(-0.01, 0.78, 0.16), Vector3(0.036, 0.8, 0.156),
		Vector3(0.042, 0.86, 0.14), Vector3(0.0, 0.9, 0.13), Vector3(0.0, 0.97, 0.1)]
	var path := ArtKit.spline(ctl, b.n(7, 2)); var acc := PackedFloat32Array([0.0])
	for k in range(1, path.size()): acc.push_back(acc[k - 1] + path[k].distance_to(path[k - 1]))
	b.region = R_GUTS; b.wet = 1.0; b.weigh = func(_p: Vector3) -> Dictionary: return {SPINE: 0.75, HIPS: 0.25}
	var tot := acc[acc.size() - 1]
	b.paint = func(p: Vector3, _n: Vector3) -> Color:
		var best := 0; var bd := INF
		for k in path.size():
			var dd := p.distance_squared_to(path[k])
			if dd < bd: bd = dd; best = k
		var c := C_GUTS.lerp(C_GUTS_DK, pow(0.5 + 0.5 * cos(acc[best] * 150.0), 3.0) * 0.6)
		return Color(c.r, c.g, c.b, 1.0)
	b.tube(path, func(t: float, _d: Vector3, _c: Vector3) -> float: return 0.017 * (1.0 + 0.15 * sin(t * tot * 75.0)) * smoothstep(0.0, 0.03, t) * (1.0 - smoothstep(0.97, 1.0, t)) + 0.002, b.n(10, 4), Vector3(0, 1, 0))
	b.paint = Callable(); b.wet = 0.0

## what shows once its head is gone (1.102.0), tucked away inside the neck until then: the end of the spine, the windpipe,
## strips of skin hanging off the torn rim and a few veins (far off: the spine and the strips alone)
static func _stump(b: Build) -> void:
	var rr := RandomNumberGenerator.new(); rr.seed = 8409; var c := Vector3(0, CUT, -0.0125)
	b.part = 2.0; b.wet = 1.0; b.weigh = func(_p: Vector3) -> Dictionary: return {NECK: 1.0}
	b.region = R_TOOTH; b.col = Color("e2d6b2")
	var sp := PackedVector3Array([c + Vector3(0, -0.03, -0.014), c + Vector3(0, -0.004, -0.0145), c + Vector3(0.001, 0.01, -0.015), c + Vector3(0.002, 0.021, -0.016), c + Vector3(0.003, 0.034, -0.018), c + Vector3(0.003, 0.03, -0.018)])
	var spr := [0.012, 0.0125, 0.0155, 0.0115, 0.0135, 0.0005]
	b.tube(sp, func(_t: float, _d: Vector3, q: Vector3) -> float: return spr[maxi(0, sp.find(q))], b.n(10, 5), Vector3(0, 0, 1), func(t: float, j: int) -> float: return 0.006 * sin(j * 2.6) if t > 0.8 else 0.0)
	b.region = R_SKIN; var strips := b.n(8, 4)
	for i in strips:
		var a := TAU * (i + rr.randf_range(-0.25, 0.25)) / strips; var out := Vector3(sin(a), 0.0, cos(a)); var side := Vector3(out.z, 0.0, -out.x)
		var ln := rr.randf_range(0.6, 1.25); var wd := rr.randf_range(0.009, 0.016) * (8.0 / strips if strips < 8 else 1.0); var rows: Array = []; var refs: Array = []
		for k in 4:
			var t := k / 3.0; var mid := c + out * (0.041 + 0.032 * t * ln) + Vector3(0, 0.017 * sin(PI * minf(1.0, t * 1.15)) * ln - 0.034 * t * t * ln - 0.002, 0); var w := wd * (1.0 - 0.8 * t * t)
			rows.push_back(PackedVector3Array([mid - side * w, mid + out * 0.003, mid + side * w])); refs.push_back(mid - out * 0.03 - Vector3(0, 0.05, 0))
		b.col = C_SKIN.lerp(C_SKIN_DK, rr.randf_range(0.1, 0.6)); b.grid(rows, false, refs)
	if b.q > 0.3:
		b.region = R_MOUTH; b.col = Color("b0584c")   # the windpipe, open
		b.tube(PackedVector3Array([c + Vector3(0, -0.03, 0.013), c + Vector3(0, 0.0, 0.0145), c + Vector3(0, 0.017, 0.0165)]), func(t: float, _d: Vector3, _q: Vector3) -> float: return 0.0105 + 0.002 * t, b.n(12, 5), Vector3(0, 0, 1), func(t: float, j: int) -> float: return 0.004 * sin(j * 1.9) if t > 0.8 else 0.0)
		b.col = Color("6e1512")   # veins over the rim
		for i in 5:
			var a := TAU * (i + rr.randf_range(-0.3, 0.3)) / 5.0; var out := Vector3(sin(a), 0.0, cos(a)); var ln := rr.randf_range(0.02, 0.06)
			var path := ArtKit.spline([c + out * 0.022 + Vector3(0, -0.006, 0), c + out * 0.038 + Vector3(0, 0.014, 0), c + out * 0.053 + Vector3(0, 0.002, 0), c + out * 0.052 + Vector3(0, -ln, 0)], b.n(3, 2))
			b.tube(path, func(t: float, _d: Vector3, _q: Vector3) -> float: return 0.0036 * (1.0 - 0.45 * t) if t < 0.99 else 0.0004, b.n(6, 3))
	b.part = 0.0; b.wet = 0.0

# =====================================================================================================================
# the shader
# =====================================================================================================================
static func shader() -> Shader:
	if _shader == null:
		_shader = Shader.new(); _shader.code = BODY_SHADER % [", shadows_disabled" if Gfx.fplus else "", Gfx.ALBEDO_GLSL]
	return _shader

const BODY_SHADER := """
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx, fog_disabled%s;
stencil_mode write, compare_always, 2;   // (people take no moon shadow: MoonShadow.UNSHADOWED, as the old body's material)
uniform vec4 bones[54];        // each bone's move from where it lies at rest, three rows of a matrix each
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec3 skin_tint = vec3(1.0);
uniform vec3 shirt_tint = vec3(1.0);
uniform vec3 pants_tint = vec3(1.0);
uniform vec3 seed = vec3(0.0);  // (its own stains and tears)
uniform vec4 wpos[8];          // the shots' wounds: a point on the shot's line (at rest), and the part of the body hit (0: none)
uniform vec4 wdir[8];          // ...the way the shot went (at rest), and how long ago
uniform vec4 holes[6];         // its rags' own holes: a point on the cloth (at rest) and how big (0: none)
uniform float guts = 0.0;      // the guts out (0..1)
uniform float popped = 0.0;    // its head burst (1), and the blood run down from it (on to 2)
uniform float flash = 0.0;     // a hit's warm glow
uniform float rage = 0.0;      // the boss's red
uniform float near = 1.0;      // up close: the fine patterns drawn
varying vec3 rp;
varying vec3 rn;
varying flat float reg;
varying flat float grp;
varying float ao;
varying float wet;
varying flat float part;
%s
const vec3 GUT_C = vec3(0.01, 1.03, 0.07);
const vec3 STUMP_C = vec3(0.0, 1.5, -0.0135);
const float CUT = 1.522;
vec3 lin(vec3 s) { return mix(s / 12.92, pow((s + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), s)); }
global uniform float yard_plain;
vec4 tri(vec3 p, vec3 n) {
	if (yard_plain > 0.5 && near < 0.5) {   // (낮음: read once, on the plane the surface faces most: World.gfx_apply, 1.105.0)
		vec3 a = abs(n); vec2 q = a.y >= max(a.x, a.z) ? p.xz + 0.37 : (a.x > a.z ? p.yz : p.xy + 0.71); return texture(noise_tex, q);
	}
	vec3 w = pow(abs(n), vec3(4.0)); w /= (w.x + w.y + w.z + 1e-5);
	return texture(noise_tex, p.yz) * w.x + texture(noise_tex, p.xz + 0.37) * w.y + texture(noise_tex, p.xy + 0.71) * w.z;
}
void vertex() {
	rp = VERTEX; rn = NORMAL; reg = UV.x; grp = UV.y; ao = COLOR.a; wet = UV2.x; part = UV2.y;
	vec3 v0 = VERTEX; vec3 n0 = NORMAL;
	if (reg > 7.5) v0 = mix(GUT_C, v0, guts);
	if (part > 1.5) { if (popped < 0.5) v0 = STUMP_C; }   // the stump's bits: tucked away till its head is gone
	else if (popped > 0.5) {
		if (part > 0.5) v0 = STUMP_C;   // the head: gone (every corner of it in one point: nothing drawn)
		else if (abs(grp - 2.0) < 0.5 && v0.y > CUT) {   // the neck above the tear, folded in over it: a ragged rim, hollow inside
			float t = clamp((v0.y - CUT) / 0.098, 0.0, 1.0);
			vec2 q = normalize(v0.xz + vec2(1e-5, 0.0125)) * 0.0435; float a = atan(q.x, q.y); float k = 1.0 - smoothstep(0.12, 1.0, t);
			float jag = 0.007 + 0.007 * sin(a * 3.0 + seed.x) + 0.006 * sin(a * 7.0 + seed.y);
			v0 = vec3(q.x * k, CUT + jag * (1.0 - smoothstep(0.05, 0.6, t)) - 0.014 * smoothstep(0.1, 0.55, t), q.y * k - 0.0125);
			n0 = normalize(mix(n0, vec3(0.0, 1.0, 0.0), smoothstep(0.05, 0.4, t)));
		}
	}
	vec4 v = vec4(v0, 1.0);
	ivec4 b = ivec4(CUSTOM0 + 0.5) * 3;
	vec4 w = CUSTOM1;
	vec3 p = w.x * vec3(dot(bones[b.x], v), dot(bones[b.x + 1], v), dot(bones[b.x + 2], v));
	vec3 n = w.x * vec3(dot(bones[b.x].xyz, n0), dot(bones[b.x + 1].xyz, n0), dot(bones[b.x + 2].xyz, n0));
	if (w.y > 0.0) {
		p += w.y * vec3(dot(bones[b.y], v), dot(bones[b.y + 1], v), dot(bones[b.y + 2], v));
		n += w.y * vec3(dot(bones[b.y].xyz, n0), dot(bones[b.y + 1].xyz, n0), dot(bones[b.y + 2].xyz, n0));
	}
	if (w.z > 0.0) {
		p += w.z * vec3(dot(bones[b.z], v), dot(bones[b.z + 1], v), dot(bones[b.z + 2], v));
		n += w.z * vec3(dot(bones[b.z].xyz, n0), dot(bones[b.z + 1].xyz, n0), dot(bones[b.z + 2].xyz, n0));
	}
	if (w.w > 0.0) {
		p += w.w * vec3(dot(bones[b.w], v), dot(bones[b.w + 1], v), dot(bones[b.w + 2], v));
		n += w.w * vec3(dot(bones[b.w].xyz, n0), dot(bones[b.w + 1].xyz, n0), dot(bones[b.w + 2].xyz, n0));
	}
	VERTEX = p; NORMAL = normalize(n);
}
void fragment() {
	int r = int(reg + 0.5);
	vec3 base = lin(COLOR.rgb);
	float nk = near * (1.0 - smoothstep(8.0, 15.0, length(VERTEX)));
	vec4 nz = tri(rp * 3.0 + seed, rn);
	vec4 nf = tri(rp * 11.0 + seed * 1.37, rn);
	float rough = 0.6; float spec = 0.5; float h = 0.0; float wt = wet; float tear = 0.0;
	vec3 skin = lin(vec3(0.525, 0.769, 0.122)) * skin_tint;
	bool cloth = r == 1 || r == 2;
	vec3 emis = vec3(0.0);
	if (r == 0) {   // skin: mottled, veined, wet in the mouth
		base *= skin_tint;
		base *= 1.0 + (nz.b - 0.5) * 0.42 + (nf.b - 0.5) * 0.2 * nk;
		float vein = smoothstep(0.92, 0.975, nf.r) * nk * (1.0 - wt);   // (faint: a cartoon's skin)
		base = mix(base, base * vec3(0.6, 0.66, 0.78), vein * 0.4);
		base = mix(base, base * vec3(0.8, 0.62, 0.5), smoothstep(0.6, 0.85, nz.a) * 0.35);   // bruised, rotting patches
		rough = mix(0.52, 0.2, wt); spec = 0.45;
		h = (nf.b - 0.5) * 0.0012 + vein * 0.0006 + (nz.g - 0.5) * 0.0012;
	} else if (cloth) {   // the shirt and trousers: weave, dirt, old blood, worn through to the skin
		base *= r == 1 ? shirt_tint : pants_tint;
		base *= 1.0 + (nz.b - 0.5) * 0.3 + (nf.b - 0.5) * 0.12 * nk;   // (soft: a cartoon's cloth, no cracks)
		base = mix(base, base * vec3(0.66, 0.62, 0.58), smoothstep(0.62, 0.86, nf.b) * 0.45);   // grime
		base = mix(base, base * vec3(1.16, 1.14, 1.1), smoothstep(0.64, 0.82, nz.b) * 0.3 * nk);   // worn pale
		if (r == 1) {
			float vy = 1.33 + abs(rp.x) * 1.7 + (nf.r - 0.5) * 0.03;   // the V torn at the neck
			tear = smoothstep(vy - 0.004, vy + 0.006, rp.y) * step(0.0, rp.z) * smoothstep(0.0, 0.1, rn.z);
		}
		float hn = 1e3;   // its own holes, worn through: their edges ragged
		for (int i = 0; i < 6; i++) { if (holes[i].w > 0.0) hn = min(hn, length(rp - holes[i].xyz) - holes[i].w); }
		if (hn < 0.03) {
			vec4 nh = tri(rp * 31.0 + seed * 0.61, rn);
			tear = max(tear, 1.0 - smoothstep(-0.004, 0.003, hn + (nh.g - 0.5) * 0.024 + (nf.r - 0.5) * 0.012));
		}
		rough = 0.92; spec = 0.3;
		h = (nf.b - 0.5) * 0.0007 * nk;
	} else if (r == 3) {   // hair
		base *= 0.75 + 0.5 * nf.r; rough = 0.7; spec = 0.35; h = (nf.r - 0.5) * 0.003;
	} else if (r == 4) {   // the eyes: white, a faint pale ring, a pin of a pupil, bloodshot at their edges
		float sx = sign(rp.x);
		vec3 ec = vec3(0.0539 * sx, 1.7547, 0.0973); vec3 ef = normalize(vec3(0.2 * sx, 0.05, 1.0));   // (ZombieArt.grown(EYE_C))
		float c = dot(normalize(rp - ec), ef);
		base = mix(base, lin(vec3(0.8, 0.78, 0.6)), smoothstep(0.955, 0.965, c) * 0.55);
		base = mix(base, lin(vec3(0.55, 0.53, 0.4)), smoothstep(0.952, 0.958, c) * (1.0 - smoothstep(0.958, 0.966, c)));
		base = mix(base, vec3(0.015), smoothstep(0.9945, 0.9965, c) * 0.85);
		base = mix(base, lin(vec3(0.78, 0.22, 0.18)), smoothstep(0.75, 0.93, nf.r) * (1.0 - smoothstep(0.6, 0.85, c)) * 0.55);
		rough = 0.06; spec = 0.65; wt = 1.0;
		emis = base * 0.035;
	} else if (r == 5) { rough = 0.22; wt = 1.0; }
	else if (r == 6) { base *= 0.85 + 0.3 * nf.b; rough = 0.35; }
	else if (r == 7) { rough = 0.4; }
	else if (r == 8) { base *= 1.0 + (nf.b - 0.5) * 0.4; rough = 0.16; spec = 0.6; wt = 1.0; h = (nf.b - 0.5) * 0.002; }
	if (tear > 0.0) {   // through the tear: the green skin, in the cloth's shade, its edge frayed dark
		base = mix(base, skin * 0.55, tear);
		base *= 1.0 - tear * (1.0 - tear) * 2.4;
		rough = mix(rough, 0.55, tear);
	}
	for (int i = 0; i < 8; i++) {   // the shots' wounds
		vec4 wp = wpos[i];
		if (wp.w < 0.5 || abs(wp.w - grp) > 0.5) continue;
		vec4 wd = wdir[i];
		vec3 dv = rp - wp.xyz;
		float dd = length(dv - wd.xyz * dot(dv, wd.xyz));   // how far from the shot's line
		float facing = -dot(rn, wd.xyz);
		float jag = (nf.r - 0.5) * 0.008;
		if (facing > 0.1) {   // where it went in: a dark hole, raw red round it, the cloth torn and soaked, blood running down
			float hole = 1.0 - smoothstep(0.0045, 0.0075, dd);
			float raw = 1.0 - smoothstep(0.01, 0.015, dd + jag * 0.5);
			float torn = cloth ? 1.0 - smoothstep(0.021, 0.029, dd + jag) : 0.0;
			float soak = cloth ? 1.0 - smoothstep(0.03, 0.045 + 0.02 * min(wd.w, 3.0) / 3.0, dd + jag * 2.0) : 1.0 - smoothstep(0.015, 0.024, dd + jag);
			base = mix(base, vec3(0.06, 0.004, 0.002), soak * 0.55);
			base = mix(base, skin * 0.5, torn * (1.0 - raw));
			base = mix(base, vec3(0.24, 0.01, 0.005), raw);
			base = mix(base, vec3(0.012, 0.0, 0.0), hole);
			rough = mix(rough, 0.16, max(raw, soak * 0.5)); wt = max(wt, raw);
			h -= hole * 0.003 - raw * 0.001;
			vec3 side = cross(vec3(0.0, 1.0, 0.0), wd.xyz);
			side = length(side) > 0.01 ? normalize(side) : vec3(1.0, 0.0, 0.0);
			float down = -dv.y; float len = 0.02 + 0.1 * smoothstep(0.0, 2.5, wd.w);
			float sxd = abs(dot(dv, side) + (nf.r - 0.5) * 0.006 + sin(down * 90.0) * 0.0015);
			float drip = (1.0 - smoothstep(0.0035, 0.0065, sxd * (1.0 + max(down, 0.0) / len))) * step(0.0, down) * (1.0 - smoothstep(len * 0.7, len, down)) * step(dot(dv, -wd.xyz), 0.05);
			base = mix(base, vec3(0.15, 0.005, 0.002), drip * 0.9); rough = mix(rough, 0.18, drip); wt = max(wt, drip);
		} else if (facing < -0.15) {   // where it came out: wider, torn
			float raw2 = 1.0 - smoothstep(0.012, 0.022, dd + jag * 1.5);
			base = mix(base, vec3(0.2, 0.008, 0.004), raw2 * 0.9); rough = mix(rough, 0.2, raw2);
		}
	}
	if (guts > 0.0 && grp < 1.5) {   // the belly torn open where the guts come out
		float bd = length((rp - vec3(0.0, 1.0, 0.14)) * vec3(1.0, 1.25, 0.6));
		float bo = (1.0 - smoothstep(0.05, 0.072, bd + (nf.r - 0.5) * 0.02)) * guts * step(0.0, rp.z);
		base = mix(base, vec3(0.16, 0.006, 0.004), bo); rough = mix(rough, 0.2, bo);
	}
	if (popped > 0.5 && grp < 2.5) {   // its head gone: raw where it tore, and the blood run down over the neck, the shoulders and the shirt
		float run = popped - 1.0;
		if (part > 1.5) {
			float raw = r == 0 ? (FRONT_FACING ? smoothstep(0.35, 0.6, nf.b) * 0.8 : 1.0) : 0.0;
			base = mix(base, vec3(0.2, 0.009, 0.005) * (0.7 + 0.6 * nf.b), raw);
			if (r == 6) base = mix(base, vec3(0.24, 0.012, 0.006), smoothstep(0.42, 0.62, nz.b + (nf.r - 0.5) * 0.4) * 0.85);
			rough = mix(rough, 0.2, max(raw, 0.6)); wt = 1.0; spec = 0.2;
		} else {
			float ang = atan(rp.x, rp.z + 0.0125);
			float st = texture(noise_tex, vec2(ang * 0.55 + seed.x, 0.31 + rp.y * 0.12)).b;   // (streaks: the same all the way down, near enough)
			float low = mix(1.46, 1.3 - 0.34 * smoothstep(0.45, 0.75, st), run);   // how far down it has run
			float soak = smoothstep(low - 0.02, low + 0.035, rp.y + (nz.g - 0.5) * 0.05 + (nf.r - 0.5) * 0.03) * (grp > 1.5 ? 0.8 : 0.92);
			base = mix(base, vec3(0.115, 0.005, 0.003), soak); rough = mix(rough, 0.42, soak); wt = max(wt, soak); spec = mix(spec, 0.1, soak);   // (soaked, not glassy: a lamp behind the one lying there drew a white band along its collar)
			if (grp > 1.5) {
				float raw = smoothstep(CUT - 0.013, CUT - 0.003, rp.y + (nf.r - 0.5) * 0.016);
				base = mix(base, vec3(0.27, 0.013, 0.007) * (0.55 + 0.9 * nf.b), raw); rough = mix(rough, 0.2, raw); spec = mix(spec, 0.2, raw); h += (nf.b - 0.5) * 0.003 * raw;
			}
		}
	}
	if (!FRONT_FACING) base *= cloth ? 0.5 : 0.6;   // inside the shirt and trousers
	base = mix(base, base * vec3(1.0, 0.4, 0.36), rage);
	// the little bumps of skin and cloth (from how the bump height changes across the screen)
	vec3 dpx = dFdx(VERTEX); vec3 dpy = dFdy(VERTEX); float hx = dFdx(h); float hy = dFdy(h);
	vec3 r1 = cross(dpy, NORMAL); vec3 r2 = cross(NORMAL, dpx); float det = dot(dpx, r1);
	vec3 gr = sign(det) * (hx * r1 + hy * r2);
	NORMAL = normalize(mix(NORMAL, normalize(abs(det) * NORMAL - gr), nk));
	float nv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	emis += vec3(0.319, 0.1, 0.033) * flash;
	emis += vec3(0.3 + 0.14 * sin(TIME * 9.0), 0.02, 0.01) * rage;   // (the browser game's raging boss: its colours times 1, 0.4, 0.36 above, this red pulsing over it)
	emis += vec3(0.01, 0.016, 0.028) * pow(1.0 - nv, 4.0) * (1.0 - rage);   // a faint cold rim: it reads against the night
	ALBEDO = albedo_of(base); ROUGHNESS = rough; SPECULAR = spec * (0.6 + 0.4 * wt); AO = ao; AO_LIGHT_AFFECT = 0.45;
	EMISSION = albedo_of(emis);
}
"""

## the dead of stage 2-1 (1.102.0, Horde.Corpses): a body baked as it lies (LIES[v]), with its head or without, for a MultiMesh:
## the corners moved by the bones once, here, where they lay at rest kept in CUSTOM0 and 1 for the shader's patterns
static var _dead := {}; static var _dead_mat := {}
static func dead_mesh(v: int, headless: bool) -> ArrayMesh:
	var key := v * 2 + int(headless)
	if _dead.has(key): return _dead[key]
	var A: Array = meshes()[2].surface_get_arrays(0); var V: PackedVector3Array = A[Mesh.ARRAY_VERTEX]; var N: PackedVector3Array = A[Mesh.ARRAY_NORMAL]; var U: PackedVector2Array = A[Mesh.ARRAY_TEX_UV]; var U2: PackedVector2Array = A[Mesh.ARRAY_TEX_UV2]
	var B: PackedFloat32Array = A[Mesh.ARRAY_CUSTOM0]; var W: PackedFloat32Array = A[Mesh.ARRAY_CUSTOM1]; var I: PackedInt32Array = A[Mesh.ARRAY_INDEX]
	var g: Array[Transform3D] = []; var bt: Array[Transform3D] = []
	for b in NB:
		var pa: int = PARENT[b]; var lt := Transform3D(Basis.from_euler(LIES[v][b]), (REST[b] as Vector3) - (Vector3.ZERO if pa < 0 else (REST[pa] as Vector3))); g.push_back(lt if pa < 0 else g[pa] * lt)
		bt.push_back(Transform3D(g[b].basis, g[b].origin - g[b].basis * (REST[b] as Vector3)))
	var vs := PackedVector3Array(); var ns := PackedVector3Array(); var c0 := PackedFloat32Array(); var c1 := PackedFloat32Array(); vs.resize(V.size()); ns.resize(V.size()); c0.resize(V.size() * 4); c1.resize(V.size() * 4)
	for i in V.size():
		var p := V[i]; var n := N[i]
		if headless and U2[i].y < 0.5 and absf(U[i].y - 2.0) < 0.5 and p.y > CUT:   # (the neck above the tear, folded in: as the shader does it)
			var t := clampf((p.y - CUT) / 0.098, 0.0, 1.0); var q := Vector2(p.x + 1e-5, p.z + 0.0125).normalized() * 0.0435; var a := atan2(q.x, q.y); var k := 1.0 - smoothstep(0.12, 1.0, t)
			p = Vector3(q.x * k, CUT + (0.007 + 0.007 * sin(a * 3.0 + v) + 0.006 * sin(a * 7.0)) * (1.0 - smoothstep(0.05, 0.6, t)) - 0.014 * smoothstep(0.1, 0.55, t), q.y * k - 0.0125); n = n.lerp(Vector3.UP, smoothstep(0.05, 0.4, t)).normalized()
		var o := Vector3.ZERO; var m := Vector3.ZERO
		for j in 4:
			var w := W[i * 4 + j]
			if w <= 0.0: continue
			var T := bt[int(B[i * 4 + j] + 0.5)]; o += w * (T * p); m += w * (T.basis * n)
		vs[i] = o; ns[i] = m.normalized(); c0[i * 4] = p.x; c0[i * 4 + 1] = p.y; c0[i * 4 + 2] = p.z; c1[i * 4] = n.x; c1[i * 4 + 1] = n.y; c1[i * 4 + 2] = n.z
	var idx := PackedInt32Array()
	for i in range(0, I.size(), 3):   # (its head, or its stump: whichever there is)
		var pt := U2[I[i]].y
		if (pt > 1.5 and not headless) or (pt > 0.5 and pt < 1.5 and headless) or U[I[i]].x > 7.5: continue
		idx.push_back(I[i]); idx.push_back(I[i + 1]); idx.push_back(I[i + 2])
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = vs; arr[Mesh.ARRAY_NORMAL] = ns; arr[Mesh.ARRAY_COLOR] = A[Mesh.ARRAY_COLOR]; arr[Mesh.ARRAY_TEX_UV] = U; arr[Mesh.ARRAY_TEX_UV2] = U2; arr[Mesh.ARRAY_CUSTOM0] = c0; arr[Mesh.ARRAY_CUSTOM1] = c1; arr[Mesh.ARRAY_INDEX] = idx
	var am := ArrayMesh.new(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)); _dead[key] = am
	return am

## their material (without a head: the blood run down from the neck): the living body's shader, with no bones to move and each
## one's own colours from its place in the MultiMesh (INSTANCE_CUSTOM: the shirt, the skin, the stains, the trousers and how pale)
static func dead_mat(headless: bool) -> ShaderMaterial:
	if _dead_mat.has(headless): return _dead_mat[headless]
	var c := BODY_SHADER; var tints := ""
	for q: String in ["skin_tint", "shirt_tint", "pants_tint"]: c = c.replace("uniform vec3 %s = vec3(1.0);" % q, "varying flat vec3 %s;" % q)
	c = c.replace("uniform vec3 seed = vec3(0.0);", "varying flat vec3 seed;").replace("uniform vec4 bones[54];", "")
	for q: Array in [["x", "shirt_tint", SHIRTS.map(func(h: String) -> Vector3: return dye(C_SHIRT, h))], ["y", "skin_tint", SKIN_TINT.map(func(t: Vector3) -> Vector3: return t * DAY_SKIN)], ["w", "pants_tint", TROUSERS.map(func(h: String) -> Vector3: return dye(C_PANTS, h))]]:
		for i in (q[2] as Array).size(): var t: Vector3 = q[2][i]; tints += "	if (abs(floor(INSTANCE_CUSTOM.%s + 0.01) - %d.0) < 0.5) %s = vec3(%f, %f, %f);\n" % [q[0], i, q[1], t.x, t.y, t.z]
	var a := c.find("void vertex() {"); var b := c.find("void fragment() {")
	c = c.substr(0, a) + """void vertex() {
	rp = CUSTOM0.xyz; rn = CUSTOM1.xyz; reg = UV.x; grp = UV.y; ao = COLOR.a; wet = UV2.x; part = UV2.y;
	seed = vec3(INSTANCE_CUSTOM.z, INSTANCE_CUSTOM.z * 0.7 + 1.3, INSTANCE_CUSTOM.z * 0.4 + 2.1); pants_tint = vec3(1.0); shirt_tint = vec3(1.0); skin_tint = vec3(1.0);
""" + tints + "	pants_tint *= fract(INSTANCE_CUSTOM.w + 0.01) * 2.0;\n}\n" + c.substr(b)
	c = c.replace("stencil_mode write, compare_always, 2;   // (people take no moon shadow: MoonShadow.UNSHADOWED, as the old body's material)", "")   # (lying still, they take the sun's shadow as the ground does)
	var m := ShaderMaterial.new(); m.shader = Gfx.shader(c % ["", Gfx.ALBEDO_GLSL]); m.set_shader_parameter("noise_tex", RaceArt.noise_tex()); m.set_shader_parameter("popped", 2.0 if headless else 0.0); _dead_mat[headless] = m
	return m

## the pool of blood under a downed zombie's head: dark, wet, its edge uneven (cut out, so the fog lies over it as it lies
## over the ground)
const POOL_SHADER := """
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx, fog_disabled;
uniform float size = 1.0;
uniform float soak = 0.0;   // on dry earth by day (2-1): its edge broken up where it soaks away, duller, browner
uniform vec3 seed = vec3(0.0);
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
%s
void fragment() {
	vec2 q = UV - 0.5;
	float n = textureLod(noise_tex, UV * 0.3 + seed.xy, 3.5).b; float n2 = textureLod(noise_tex, UV * 0.85 + seed.yx * 1.7, 2.0).b;   // (the noise blurred: soft lobes, no specks)
	float d = length(q * vec2(1.0, 1.15)) + (n - 0.5) * 0.34 + (n2 - 0.5) * 0.05;   // (a round pool, its edge in slow lobes)
	float r = 0.42 * size;
	float crumb = 0.0;
	if (soak > 0.0) { crumb = textureLod(noise_tex, UV * 2.3 + seed.yx, 0.0).b - 0.5; d += crumb * 0.2 * soak; }
	ALPHA = 1.0 - smoothstep(r - 0.006, r + 0.006, d);
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	float rim = smoothstep(r - 0.05, r, d);   // (its thin edge: darker and duller where it soaks into the earth)
	ALBEDO = albedo_of(mix(vec3(0.09, 0.004, 0.003), vec3(0.035, 0.002, 0.001), rim) * (0.85 + 0.3 * n2));
	if (soak > 0.0) { rim = mix(rim, smoothstep(r - 0.2, r, d), soak); ALBEDO = mix(ALBEDO, albedo_of(vec3(0.085, 0.018, 0.009) * (0.9 + 0.8 * crumb)), rim * soak); }
	ROUGHNESS = 0.1; SPECULAR = 0.5 * (1.0 - rim);   // (wet and smooth all over, its edge soaking in: one roughness, or a band of middling roughness catches the fire in a bright ring)
}
"""

static func pool_shader() -> Shader:
	if _pool_shader == null:
		_pool_shader = Shader.new(); _pool_shader.code = POOL_SHADER % Gfx.ALBEDO_GLSL
	return _pool_shader

static func pool_mesh() -> ArrayMesh:
	if _pool_mesh == null:
		var arr := []; arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-0.5, 0, -0.5), Vector3(0.5, 0, -0.5), Vector3(0.5, 0, 0.5), Vector3(-0.5, 0, 0.5)])
		arr[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP])
		arr[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
		arr[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
		_pool_mesh = ArrayMesh.new(); _pool_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return _pool_mesh

# =====================================================================================================================
# each zombie: its mesh, its bones and what moves them, its wounds
# =====================================================================================================================
## the body for a zombie just built (Enemies._build): rag and rot are the old body's colours drawn for it (RAGS, ROT)
static func make(e, parent: Node3D, rag: int, rot: int) -> Rig:
	var r := Rig.new(); r.e = e; _made += 1
	r.rng.seed = 90001 + _made * 7919
	r.mi = MeshInstance3D.new(); r.mi.name = "Zombie"; r.mi.mesh = meshes()[2]; r.mi.set_meta("body", true)
	r.mi.custom_aabb = AABB(Vector3(-1.2, -0.4, -1.2), Vector3(2.4, 2.8, 2.4))   # (what the bones can reach, lying down too)
	r.mat = ShaderMaterial.new(); r.mat.shader = shader()
	r.mat.set_shader_parameter("noise_tex", RaceArt.noise_tex())
	r.shirt = clampi(rag, 0, SHIRT_TINT.size() - 1); r.tone = clampi(rot, 0, SKIN_TINT.size() - 1)
	r.mat.set_shader_parameter("shirt_tint", SHIRT_TINT[r.shirt]); r.mat.set_shader_parameter("pants_tint", Vector3(1.0, 1.0, 1.0) * r.rng.randf_range(0.8, 1.15))
	r.tint = SKIN_TINT[r.tone]; r.mat.set_shader_parameter("skin_tint", r.tint)
	r.mat.set_shader_parameter("seed", Vector3(r.rng.randf() * 10.0, r.rng.randf() * 10.0, r.rng.randf() * 10.0))
	r.mat.set_shader_parameter("holes", holes(r.rng))
	r.mi.material_override = r.mat
	parent.add_child(r.mi)
	# the moon's shadow is cast from the plainest mesh, posed by the same bones (the same material): the fine one, up close
	# 21,344 triangles, was drawn once more for the shadow, which shows nothing of its detail (1.84.0, the frame time). The
	# body itself takes no moon shadow (shadows_disabled; the stencil's mark), so the plainer caster leaves no marks on it
	r.stand = MeshInstance3D.new(); r.stand.name = "ZombieShade"; r.stand.mesh = meshes()[2]; r.stand.custom_aabb = r.mi.custom_aabb
	r.stand.material_override = r.mat; r.stand.visible = false; parent.add_child(r.stand)
	if Gfx.fplus:
		r.mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; r.stand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	else: r.stand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	r.setup(); r.mi.tree_exiting.connect(r.gone)
	return r

## its rags' own holes, worn through to the green skin, as the pictures have them: one to three in the trousers (the knees,
## the thighs, mostly on the outside and the front), now and then one in the shirt; points on the cloth at rest and their
## sizes (HOLES of them; the rest none)
const HOLES := 6
static func holes(rng: RandomNumberGenerator) -> PackedVector4Array:
	var out := PackedVector4Array()
	if rng.randf() < 0.45:
		var y := rng.randf_range(0.95, 1.27); var a := rng.randf_range(-0.7, 0.7) + (PI if rng.randf() < 0.35 else 0.0)
		out.push_back(_on_shirt(y, a, rng.randf_range(0.02, 0.032)))
	for i in rng.randi_range(1, 3):
		var sx := -1.0 if rng.randf() < 0.5 else 1.0
		out.push_back(_on_leg(sx, rng.randf_range(0.44, 0.74), sx * rng.randf_range(-0.4, 1.5), rng.randf_range(0.02, 0.034)))
	while out.size() < HOLES: out.push_back(Vector4.ZERO)
	return out

## a point on the shirt at rest: its height, its way round (0 the front)
static func _on_shirt(y: float, a: float, size: float) -> Vector4:
	var i := 0
	while i < SHIRT.size() - 2 and float(SHIRT[i + 1][0]) < y: i += 1
	var A: Array = SHIRT[i]; var B: Array = SHIRT[i + 1]; var t := clampf((y - float(A[0])) / (float(B[0]) - float(A[0])), 0.0, 1.0)
	var e := 2.0 / lerpf(A[4], B[4], t)
	var p := Vector3(lerpf(A[1], B[1], t) * _sp(sin(a), e), y, lerpf(A[3], B[3], t) + lerpf(A[2], B[2], t) * _sp(cos(a), e))
	return Vector4(p.x, p.y, p.z, size)

## a point on a trouser leg at rest: which leg, its height, its way round (0 the front)
static func _on_leg(sx: float, y: float, a: float, size: float) -> Vector4:
	var th := TH_L if sx < 0.0 else TH_R; var H: Vector3 = REST[th]; var K: Vector3 = REST[th + 1]; var A: Vector3 = REST[th + 2]
	var c := H.lerp(K, (H.y - y) / (H.y - K.y)) if y >= K.y else K.lerp(A, (K.y - y) / (K.y - A.y))
	var f := 0.0
	for i in LEG_Y.size() - 1:
		if y <= LEG_Y[i] and y >= LEG_Y[i + 1]: f = i + (LEG_Y[i] - y) / (LEG_Y[i] - LEG_Y[i + 1])
	var i0 := mini(int(f), LEG_Y.size() - 2); var p := c + Vector3(sin(a), 0.0, cos(a)) * lerpf(LEG_R[i0], LEG_R[i0 + 1], f - i0)
	return Vector4(p.x, p.y, p.z, size)

class Rig:
	var e = null   # (its Enemies.Foe)
	var mi: MeshInstance3D; var mat: ShaderMaterial; var stand: MeshInstance3D = null   # (stand: what casts its moon shadow)
	var lod := -1; var tick := 0; var shift := 0; var acc := 0.0; var clock := 0.0
	var rot: Array[Vector3] = []; var g: Array[Transform3D] = []; var rows := PackedVector4Array(); var hip := Vector3.ZERO
	var rng := RandomNumberGenerator.new()   # its own: what it does as it is hit never draws on the fights' numbers
	# springs (each a twitch that settles): the trunk back and forth, to the side, its turn; the head back and to the side;
	# the arms (each up and out); the jaw
	const SK := [140.0, 140.0, 110.0, 230.0, 200.0, 80.0, 80.0, 80.0, 80.0, 260.0]
	const SD := [10.0, 10.0, 9.0, 14.0, 13.0, 6.5, 6.5, 6.5, 6.5, 16.0]
	var sx := PackedFloat32Array(); var sv := PackedFloat32Array()
	var kick := 0.0; var blown := 0.0; var gut := 0.0; var spill := false; var hold := 0.0; var down := 0.0
	var moan := 0.0; var phase := 0.0; var tilt := 0.0; var limp := 0.0; var look := 0.0; var spd := 0.0; var last := Vector3.ZERO; var grunt := 0.0
	var wp := PackedVector4Array(); var wd := PackedVector4Array(); var wn := 0; var aging := false
	var pool: MeshInstance3D = null; var pool_mat: ShaderMaterial = null; var pool_k := 0.0; var pool_a := 0.0; var pool_n := 0; var pool_at := Vector3.ZERO
	var flash_on := false; var rage_on := false
	var tint := Vector3.ONE; var popped := 0.0; var spurt := 0.0; var gush := 0.0; var pop_fx = null   # (its head burst: 1.102.0)
	# one of the horde (1.102.0, stage 2-1): what it is at, how far along (0..1), how it has it in it to do so (0..1), the way it
	# lies, where its hands hold (world), and the turn from what it was at before (from, mix: 1 down to 0 in mix_t s)
	var shirt := 0; var tone := 0; var pants := 1.0; var act := 0; var act_k := 0.0; var sty := 0.0; var lie_v := 0; var hold_l := Vector3.ZERO; var hold_r := Vector3.ZERO
	var from: Array[Vector3] = []; var from_hip := Vector3.ZERO; var mix := 0.0; var mix_t := 0.25
	var yell := 0.0   # howling with the giant, this long yet (stage 2-2, 1.102.0): its head thrown back, its mouth wide

	func gone() -> void: e = null
	func setup() -> void:
		for b in ZombieArt.NB: rot.push_back(Vector3.ZERO); g.push_back(Transform3D.IDENTITY)
		rows.resize(ZombieArt.NB * 3)
		sx.resize(SK.size()); sv.resize(SK.size())
		wp.resize(8); wd.resize(8)
		tilt = rng.randf_range(-0.2, 0.2); limp = rng.randf_range(-1.0, 1.0); phase = rng.randf() * TAU
		last = e.pos if e != null else Vector3.ZERO
		mat.set_shader_parameter("wpos", wp); mat.set_shader_parameter("wdir", wd)
		_skin()

	## how far it is drawn in detail, as it is seen: 0 close, 1, 2 far
	func want_lod() -> int:
		var s: float = e.scale
		var d: float = e.dist * e.lens * Gfx.seem
		if Gfx.seem > 1.3 and d >= ZombieArt.FAR_R[0]: return 4 if d < ZombieArt.FAR_R[1] else 5
		if e.mob != null: return 0 if d < ZombieArt.CROWD_R[0] else (1 if d < ZombieArt.CROWD_R[1] else (2 if d < ZombieArt.CROWD_R[2] else 3))   # (one of two hundred: 1.102.0)
		return 0 if d < ZombieArt.NEAR_R * s else (1 if d < ZombieArt.MID_R * s else 2)

	## what casts its moon shadow: the stand-in (the plainest mesh) while it casts at all (Enemies.cast_shadow: near enough,
	## not on a phone), the body never. On a computer (Forward+) the moon's own shadow takes what is on the caster layer, and
	## the stand-in is drawn for shadows alone; on the web the shadow is MoonShadow's picture, taken by a camera of its own,
	## and the stand-in is on a layer only that camera sees. Kept so each frame it is drawn: whatever marks the body as a
	## caster as it is added or comes near (World, Enemies) is undone here
	func shade() -> void:
		if stand == null: return
		var on: bool = e.casts == 1 and tick > 1   # (not before World has marked it, the frame it was added, so it is set right)
		if mi.get_layer_mask_value(MoonShadow.CASTER): mi.set_layer_mask_value(MoonShadow.CASTER, false)
		var want := Gfx.stand_layers(on)
		if stand.layers != want: stand.layers = want
		if stand.visible != on: stand.visible = on

	## each frame it is drawn (Enemies.update, update_dying): its mesh by distance, its springs, and its bones (every frame up
	## close, every other further off, every fourth far off; not at all behind you)
	func sync(dt: float, cam: Transform3D) -> void:
		tick += 1; acc += dt; clock += dt
		shade()
		var lw := want_lod()
		if lw != lod: lod = lw; mi.mesh = ZombieArt.meshes()[lod] if lod < 3 else (ZombieArt.crowd() if lod == 3 else ZombieArt.specks()[lod - 4]); mat.set_shader_parameter("near", 1.0 if lod == 0 else 0.0)
		var every := 1 if lod == 0 else (2 if lod == 1 else 4)
		if e.mob != null or e.herd != null: every = mini(lod, 3) + 1 if act != ZombieArt.IDLE else 8   # (the horde runs and climbs: its far ones oftener than those who shamble)
		if (tick + shift) % every != 0:   # (shift: not everyone further off in the same frame, 1.105.0)
			if e.downed and e.mob == null: balls()   # (it turns over as it falls and as it gets up whether its bones are seen to or not, and its head with it)
			return
		var to: Vector3 = (e.pos as Vector3) - cam.origin
		if to.dot(-cam.basis.z) < -3.0 and to.length_squared() > 16.0: return   # (behind you: it waits, its time kept)
		var st := minf(acc, 0.12); acc = 0.0
		_springs(st); _pose(st, e.eyes(cam.origin)); _skin(); _wounds_age(st); _pool(st)   # (eyes: at you, or where it takes you to be: Foe.gaze, 1.107.0)
		if popped > 0.0: _bleed(st)

	func _springs(dt: float) -> void:
		var n := int(ceil(dt / 0.02)); var h := dt / maxf(1.0, n)
		for k in n:
			for i in sx.size():
				sv[i] += (-SK[i] * sx[i] - SD[i] * sv[i]) * h; sx[i] += sv[i] * h
		yell = maxf(0.0, yell - dt); kick = maxf(0.0, kick - dt * 4.0); blown = maxf(0.0, blown - dt * 1.7); grunt = maxf(0.0, grunt - dt); moan = maxf(0.0, moan - dt)

	## every bone's turn for this moment: the old pivots' (the walk, the arms out, the stoop, the lunge), and on top of them
	## the knees and feet, the head's look, the jaw, the hits' twitches, the guts held, lying down, limp in death
	func _pose(dt: float, cam: Vector3) -> void:
		if e.mob != null or (e.herd != null and e.herd.wild): _horde(dt, cam); return   # (the horde at the wall; the dead that run round the giant)
		var p: Vector3 = e.pos
		spd = lerpf(spd, Vector2(p.x - last.x, p.z - last.z).length() / maxf(dt, 0.001), 1.0 - exp(-dt * 8.0)); last = p
		var amp := clampf(spd / 1.8, 0.0, 1.0)
		var w: float = e.walk; var sl := sin(w); var cl := cos(w)
		var ul: Vector3 = e.upper.rotation; var al: Vector3 = e.arm_l.rotation; var ar: Vector3 = e.arm_r.rotation
		var ll: float = e.leg_l.rotation.x; var lr: float = e.leg_r.rotation.x
		var breathe := sin(clock * 1.7 + phase) * 0.025
		var st: String = e.state
		# the look: its head toward you once it knows you are there
		var want := sin(clock * 0.37 + phase) * 0.25
		if e.alive and not e.downed and e.alert:
			var rel := wrapf(atan2(cam.x - p.x, cam.z - p.z) - float(e.yaw), -PI, PI); want = clampf(rel, -0.75, 0.75)
		look = lerpf(look, want, 1.0 - exp(-dt * 4.0))
		# the jaw: slack, open wide as it moans, bites, screams
		var jaw := 0.07 + 0.05 * sin(clock * 1.3 + phase) + sx[9]
		if moan > 0.0: jaw += 0.32 * sin(PI * clampf(1.0 - moan / 1.4, 0.0, 1.0)) * (0.85 + 0.15 * sin(clock * 23.0))
		if st == "lunge": jaw = 0.6
		elif st == "dash" or st == "charge" or st == "windup": jaw = 0.55 + 0.05 * sin(clock * 30.0)
		if yell > 0.0: jaw = 0.62 + 0.05 * sin(clock * 31.0)
		var bl := blown * blown * (3.0 - 2.0 * blown)
		hip = Vector3(0.0, -0.02 * amp * (1.0 - cos(2.0 * w)) * 0.5 + 0.06 * bl * sin(PI * blown), 0.0)
		rot[ZombieArt.HIPS] = Vector3(0.0, 0.06 * sl * amp, 0.045 * sl * amp + limp * 0.04 * amp)
		rot[ZombieArt.SPINE] = Vector3(ul.x * 0.45 + sx[0] * 0.45 - 0.35 * bl + breathe * 0.3, -rot[0].y * 0.6 + sx[2] * 0.4, ul.z * 0.5 + sx[1] * 0.45)
		rot[ZombieArt.CHEST] = Vector3(ul.x * 0.4 + sx[0] * 0.55 - 0.3 * bl + breathe, -rot[0].y * 0.5 + sx[2] * 0.6, ul.z * 0.5 + sx[1] * 0.55)
		var bend := rot[1].x + rot[2].x
		rot[ZombieArt.NECK] = Vector3(0.14 - bend * 0.25, look * 0.35, -ul.z * 0.3)
		rot[ZombieArt.HEAD] = Vector3(-bend * 0.55 - 0.08 + sx[3] + 0.05 * sin(w * 2.0) * amp - 0.4 * bl, look * 0.65, tilt + sx[4] - (rot[1].z + rot[2].z) * 0.5)
		rot[ZombieArt.JAW] = Vector3(clampf(jaw, 0.0, 0.7), 0.0, 0.0)
		if yell > 0.0: var yk := minf(1.0, yell * 3.0); rot[ZombieArt.NECK].x -= 0.35 * yk; rot[ZombieArt.HEAD].x -= 0.45 * yk
		var rl := clampf(-al.x / 1.4, 0.0, 1.0); var rr := clampf(-ar.x / 1.4, 0.0, 1.0)
		rot[ZombieArt.UA_L] = Vector3(al.x + sx[5] - 1.4 * bl, al.y, al.z + sx[6] - 0.5 * bl)
		rot[ZombieArt.UA_R] = Vector3(ar.x + sx[7] - 1.4 * bl, ar.y, ar.z + sx[8] + 0.5 * bl)
		# (held out, the forearms nearly straight and the hands hanging limp from the wrists: reaching, not raised)
		rot[ZombieArt.FA_L] = Vector3(-0.25 + 0.15 * rl - 0.06 * sin(w * 0.5 + 1.0) - 0.3 * bl, 0.9 * rl, 0.0)
		rot[ZombieArt.FA_R] = Vector3(-0.25 + 0.15 * rr - 0.06 * sin(w * 0.5 + 2.6) - 0.3 * bl, -0.9 * rr, 0.0)
		rot[ZombieArt.HA_L] = Vector3(0.12 + 0.68 * rl - 0.6 * bl, 0.0, 0.1)
		rot[ZombieArt.HA_R] = Vector3(0.12 + 0.68 * rr - 0.6 * bl, 0.0, -0.1)
		var drag_l := 0.5 + 0.5 * clampf(limp, 0.0, 1.0); var drag_r := 0.5 + 0.5 * clampf(-limp, 0.0, 1.0)   # (one leg dragged: its knee bends less)
		rot[ZombieArt.TH_L] = Vector3(ll - 0.25 * bl, 0.0, -0.03)
		rot[ZombieArt.TH_R] = Vector3(lr - 0.15 * bl, 0.0, 0.03)
		rot[ZombieArt.SH_L] = Vector3(0.1 + 0.6 * amp * maxf(0.0, -cl) * (1.2 - drag_l * 0.6) + 0.3 * bl, 0.0, 0.0)
		rot[ZombieArt.SH_R] = Vector3(0.1 + 0.6 * amp * maxf(0.0, cl) * (1.2 - drag_r * 0.6) + 0.3 * bl, 0.0, 0.0)
		rot[ZombieArt.FT_L] = Vector3(-(ll + rot[13].x) * 0.85 + 0.25 * amp * maxf(0.0, -cl) * drag_l, 0.0, 0.0)
		rot[ZombieArt.FT_R] = Vector3(-(lr + rot[16].x) * 0.85 + 0.25 * amp * maxf(0.0, cl) * drag_r, 0.0, 0.0)
		# the guts out at 30% and the hand pressed to them (not while it dashes or bites: both arms out then)
		var low: bool = e.alive and float(e.hp) > 0.0 and float(e.hp) <= float(e.max_hp) * 0.3
		if low and not spill: spill = true
		if spill and gut < 1.0: gut = minf(1.0, gut + dt / 0.35); mat.set_shader_parameter("guts", gut * gut * (3.0 - 2.0 * gut))
		var hold_to := 1.0 if (low and not e.downed and st != "dash" and st != "lunge" and st != "charge" and st != "windup") else 0.0
		hold = move_toward(hold, hold_to, dt * 4.0)
		if hold > 0.0:
			var belly: Vector3 = g[ZombieArt.SPINE] * (Vector3(-0.06, 1.0, 0.19) - (ZombieArt.REST[ZombieArt.SPINE] as Vector3))   # (the belly where it is, last frame's bones...)
			var at_chest: Vector3 = (ZombieArt.REST[ZombieArt.CHEST] as Vector3) + g[ZombieArt.CHEST].affine_inverse() * belly   # (...seen from the chest, as it lies at rest)
			var ik: Array = ZombieArt._ik(ZombieArt.UA_L, at_chest, Vector3(-1.0, -0.4, -0.5))
			var k := hold * hold * (3.0 - 2.0 * hold)
			rot[ZombieArt.UA_L] = rot[6].lerp(Basis(ik[0] as Quaternion).get_euler(), k)
			rot[ZombieArt.FA_L] = rot[7].lerp(Basis(ik[1] as Quaternion).get_euler(), k)
			rot[ZombieArt.HA_L] = rot[8].lerp(Vector3(-0.2, -1.1, 0.3), k)
			rot[ZombieArt.CHEST].x += 0.12 * k; rot[ZombieArt.HEAD].x += 0.1 * k
		# down on the ground (or dead): arms flung out, legs apart, the head turned, the jaw hanging
		var dk := 0.0
		if not e.alive and not e.vanish: dk = clampf(float(e.dead_t) / 0.5, 0.0, 1.0)
		elif e.downed:
			var t: float = e.down_t
			dk = minf(1.0, t / 0.45) if t < Enemies.REVIVE else 1.0 - clampf((t - Enemies.REVIVE) / 0.7, 0.0, 1.0)
		down = dk
		if popped > 0.0 and not e.alive: _reel(dk)
		if dk > 0.0:
			var k2 := dk * dk * (3.0 - 2.0 * dk); var tw := 0.0
			if e.downed and float(e.down_t) > Enemies.REVIVE - 1.0 and float(e.down_t) < Enemies.REVIVE: tw = 1.0   # (it twitches before it gets up)
			var lie: Array = ZombieArt.LIES[0]
			for b in ZombieArt.NB:
				var target: Vector3 = lie[b]
				if b == ZombieArt.HEAD: target.y *= signf(tilt + 0.001)
				if tw > 0.0 and b >= ZombieArt.UA_L: target += Vector3(sin(clock * 31.0 + b), 0.0, cos(clock * 27.0 + b * 1.7)) * 0.09
				rot[b] = rot[b].lerp(target, k2)
			hip = hip.lerp(Vector3.ZERO, k2)
		if mix > 0.0: _blend(dt)   # (one of the horde just over the wall: out of what it was at there)

	## its clothes, one of the two hundred's, and its skin by day (1.102.0)
	func dress(a: int, b: int, pale: float, skin := ZombieArt.DAY_SKIN) -> void:
		tint = ZombieArt.SKIN_TINT[tone] * skin; mat.set_shader_parameter("skin_tint", tint)
		shirt = a; pants = b + pale * 0.5; mat.set_shader_parameter("shirt_tint", ZombieArt.dye(ZombieArt.C_SHIRT, ZombieArt.SHIRTS[a])); mat.set_shader_parameter("pants_tint", ZombieArt.dye(ZombieArt.C_PANTS, ZombieArt.TROUSERS[b]) * pale)

	## what one of the horde is at now (1.102.0): from how it was, over t s
	func turn(a: int, t := 0.25) -> void:
		if a == act: return
		act = a; act_k = 0.0; from = rot.duplicate(); from_hip = hip; mix = 1.0; mix_t = maxf(t, 0.01)
	func _blend(dt: float) -> void:
		mix = maxf(0.0, mix - dt / mix_t); var k := mix * mix * (3.0 - 2.0 * mix)
		if from.size() != ZombieArt.NB: return
		for b in ZombieArt.NB: rot[b] = rot[b].lerp(from[b], k)
		hip = hip.lerp(from_hip, k)

	## the horde's own moves (1.102.0, stage 2-1), in place of a shamble's: every bone for what it is at (act), the hits' twitches
	## and the look on top. e.walk is how far it has run or climbed, in turns of its legs
	func _horde(dt: float, cam: Vector3) -> void:
		var w: float = e.walk; var sl := sin(w); var cl := cos(w); var c := clock; var q := sin(c * (4.2 + sty * 1.6) + phase); var q2 := sin(c * (3.3 + sty) + phase * 2.3)
		var p: Vector3 = e.pos; var want := sin(c * 0.6 + phase) * 0.3
		if e.alive and e.dist < 30.0: want = clampf(wrapf(atan2(cam.x - p.x, cam.z - p.z) - float(e.yaw), -PI, PI), -0.7, 0.7)
		look = lerpf(look, want, 1.0 - exp(-dt * 5.0))
		var jaw := 0.22 + 0.16 * absf(sin(c * (2.2 + sty) + phase)) + sx[9]; var up := 0.0   # (up: how far back its head is thrown, to look up at you)
		if moan > 0.0: jaw = maxf(jaw, 0.6 * sin(PI * clampf(1.0 - moan / 1.4, 0.0, 1.0)))
		match act:
			ZombieArt.RUN:   # flat out, bent forward; some with both arms held out before them, some with them flying
				var lean := 0.34 + 0.2 * sty; hip = Vector3(0.0, -0.09 + 0.07 * absf(cl), 0.0); up = lean * 0.75
				rot[0] = Vector3(0.1, 0.16 * sl, 0.05 * sl); rot[1] = Vector3(lean * 0.55, -0.14 * sl, 0.0); rot[2] = Vector3(lean * 0.5, -0.24 * sl, -0.05 * sl)
				if sty < 0.6:
					rot[6] = Vector3(-1.4 + 0.34 * sl, 0.0, 0.02); rot[9] = Vector3(-1.32 - 0.34 * sl, 0.0, -0.02)
					rot[7] = Vector3(-0.3 - 0.2 * maxf(0.0, sl), 0.6, 0.0); rot[10] = Vector3(-0.3 - 0.2 * maxf(0.0, -sl), -0.6, 0.0)
				else:
					rot[6] = Vector3(-0.35 + 1.05 * sl, 0.0, -0.22); rot[9] = Vector3(-0.35 - 1.05 * sl, 0.0, 0.22)
					rot[7] = Vector3(-0.95 - 0.3 * sl, 0.2, 0.0); rot[10] = Vector3(-0.95 + 0.3 * sl, -0.2, 0.0)
				rot[8] = Vector3(0.5 + 0.2 * q, 0.0, 0.1); rot[11] = Vector3(0.5 + 0.2 * q2, 0.0, -0.1)
				rot[12] = Vector3(-0.36 - 0.86 * sl, 0.0, -0.03); rot[15] = Vector3(-0.36 + 0.86 * sl, 0.0, 0.03)
				rot[13] = Vector3(0.28 + 1.2 * maxf(0.0, cl) + 0.2 * maxf(0.0, -sl), 0.0, 0.0); rot[16] = Vector3(0.28 + 1.2 * maxf(0.0, -cl) + 0.2 * maxf(0.0, sl), 0.0, 0.0)
				rot[14] = Vector3(0.12 + 0.45 * maxf(0.0, -sl), 0.0, 0.0); rot[17] = Vector3(0.12 + 0.45 * maxf(0.0, sl), 0.0, 0.0)
			ZombieArt.PUSH:   # braced against what is before it, shoving and beating on it, its feet working
				hip = Vector3(0.02 * q2, -0.11 + 0.02 * q, 0.0); up = 0.75
				rot[0] = Vector3(0.24, 0.1 * q, 0.04 * q2); rot[1] = Vector3(0.2 + 0.05 * q, -0.07 * q, 0.0); rot[2] = Vector3(0.12 + 0.06 * q, -0.1 * q, 0.0)
				rot[6] = Vector3(-1.85 + 0.55 * q, 0.15, -0.12); rot[9] = Vector3(-1.8 - 0.55 * q2, -0.15, 0.12)
				rot[7] = Vector3(-0.6 - 0.35 * q, 0.2, 0.0); rot[10] = Vector3(-0.6 + 0.35 * q2, -0.2, 0.0); rot[8] = Vector3(-0.55, 0.0, 0.1); rot[11] = Vector3(-0.55, 0.0, -0.1)
				rot[12] = Vector3(-0.72 + 0.28 * q2, 0.0, -0.05); rot[13] = Vector3(0.75 - 0.25 * q2, 0.0, 0.0); rot[14] = Vector3(-0.2, 0.0, 0.0)
				rot[15] = Vector3(0.16 - 0.28 * q2, 0.0, 0.06); rot[16] = Vector3(0.4 + 0.2 * q2, 0.0, 0.0); rot[17] = Vector3(0.05, 0.0, 0.0)
			ZombieArt.CRUSH:   # under the others: bent double on its feet, or down on its hands and knees, still at it
				if sty < 0.55:
					hip = Vector3(0.02 * q, -0.33 + 0.02 * q2, -0.06); up = 0.85
					rot[0] = Vector3(0.45, 0.08 * q2, 0.05 * q); rot[1] = Vector3(0.5 + 0.03 * q, 0.06 * q, 0.04 * q2); rot[2] = Vector3(0.3 + 0.05 * q2, 0.08 * q, 0.0)
					rot[6] = Vector3(-1.5 + 0.3 * q, 0.2, -0.25); rot[9] = Vector3(-1.15 - 0.3 * q2, -0.2, 0.25); rot[7] = Vector3(-0.55 - 0.3 * q, 0.0, 0.0); rot[10] = Vector3(-0.7 + 0.3 * q2, 0.0, 0.0)
					rot[8] = Vector3(-0.3, 0.0, 0.0); rot[11] = Vector3(-0.3, 0.0, 0.0)
					rot[12] = Vector3(-1.5 + 0.06 * q2, 0.0, -0.14); rot[13] = Vector3(1.42, 0.0, 0.0); rot[14] = Vector3(-0.3, 0.0, 0.0)
					rot[15] = Vector3(-1.05 - 0.06 * q2, 0.0, 0.16); rot[16] = Vector3(1.35, 0.0, 0.0); rot[17] = Vector3(-0.1, 0.0, 0.0)
				else:
					hip = Vector3(0.02 * q, -0.45 + 0.015 * q2, -0.25); up = 1.0
					rot[0] = Vector3(1.3, 0.07 * q2, 0.06 * q); rot[1] = Vector3(0.05 + 0.05 * q, 0.05 * q, 0.0); rot[2] = Vector3(-0.06 + 0.06 * q2, 0.07 * q, 0.0)
					rot[6] = Vector3(-1.45 + 0.35 * q, 0.0, -0.12); rot[9] = Vector3(-1.45 - 0.35 * q, 0.0, 0.12); rot[7] = Vector3(-0.2 - 0.3 * maxf(0.0, -q), 0.0, 0.0); rot[10] = Vector3(-0.2 - 0.3 * maxf(0.0, q), 0.0, 0.0)
					rot[8] = Vector3(-0.9, 0.0, 0.0); rot[11] = Vector3(-0.9, 0.0, 0.0)
					rot[12] = Vector3(-1.42 - 0.22 * q, 0.0, -0.1); rot[13] = Vector3(1.5 + 0.1 * q, 0.0, 0.0); rot[14] = Vector3(0.5, 0.0, 0.0)
					rot[15] = Vector3(-1.42 + 0.22 * q, 0.0, 0.1); rot[16] = Vector3(1.5 - 0.1 * q, 0.0, 0.0); rot[17] = Vector3(0.5, 0.0, 0.0)
			ZombieArt.CLIMB, ZombieArt.REACH:   # up over the backs of the others, hand over hand; at the wall, stretched up it, clawing
				var r := act == ZombieArt.REACH; var a := q if r else sl; var b := q2 if r else sl
				hip = Vector3(0.04 * a, (-0.03 if r else -0.2) + 0.05 * absf(cl), 0.0); up = 0.95 if r else 0.8
				rot[0] = Vector3(0.0 if r else 0.12, 0.12 * a, 0.1 * a); rot[1] = Vector3((-0.06 if r else 0.2), -0.1 * a, -0.07 * a); rot[2] = Vector3((-0.1 if r else 0.12), -0.14 * a, -0.09 * a)
				rot[6] = Vector3((-2.72 if r else -2.0) - 0.55 * a, 0.0, -0.08); rot[9] = Vector3((-2.72 if r else -2.0) + 0.55 * b, 0.0, 0.08)
				rot[7] = Vector3(-0.28 - 0.75 * maxf(0.0, -a), 0.2, 0.0); rot[10] = Vector3(-0.28 - 0.75 * maxf(0.0, b), -0.2, 0.0); rot[8] = Vector3(0.25 + 0.4 * a, 0.0, 0.0); rot[11] = Vector3(0.25 - 0.4 * b, 0.0, 0.0)
				var lift := 0.35 if r else 1.0
				rot[12] = Vector3((-0.3 if r else -0.86) + 0.62 * a * lift, 0.0, -0.12); rot[15] = Vector3((-0.12 if r else -0.86) - 0.62 * a * lift, 0.0, 0.12)
				rot[13] = Vector3((0.4 if r else 1.12) - 0.55 * a * lift, 0.0, 0.0); rot[16] = Vector3((0.2 if r else 1.12) + 0.55 * a * lift, 0.0, 0.0); rot[14] = Vector3(0.12, 0.0, 0.0); rot[17] = Vector3(0.12, 0.0, 0.0)
			ZombieArt.HANG, ZombieArt.HAUL:   # by its hands from the top of the wall, its legs scrabbling; then its chest over it, its belly, and down head first
				var h := act == ZombieArt.HAUL; var k := act_k if h else 0.0; var kick_ := sin(c * 9.0 + phase) * (1.0 - 0.6 * k); up = 0.35 - 0.2 * k
				hip = Vector3(0.03 * q, 0.0, 0.0); rot[0] = Vector3(0.05, 0.06 * q, 0.07 * q2); rot[1] = Vector3(0.1 + 0.25 * k, -0.05 * q, -0.05 * q2); rot[2] = Vector3(0.05 + 0.2 * k, -0.06 * q, -0.05 * q2)
				rot[12] = Vector3(lerpf(-0.75, 0.05, k) + 0.6 * kick_, 0.0, -0.12); rot[15] = Vector3(lerpf(-0.75, 0.05, k) - 0.6 * kick_, 0.0, 0.12)
				rot[13] = Vector3(lerpf(1.05, 0.45, k) - 0.45 * kick_, 0.0, 0.0); rot[16] = Vector3(lerpf(1.05, 0.45, k) + 0.45 * kick_, 0.0, 0.0); rot[14] = Vector3(0.3, 0.0, 0.0); rot[17] = Vector3(0.3, 0.0, 0.0)
				var inv: Transform3D = e.g.global_transform.affine_inverse(); var ci := g[ZombieArt.CHEST].affine_inverse(); var cr: Vector3 = ZombieArt.REST[ZombieArt.CHEST]
				for i in 2:   # (the arms: each wrist where its hand holds)
					var ik: Array = ZombieArt._ik(ZombieArt.UA_L if i == 0 else ZombieArt.UA_R, cr + ci * (inv * (hold_l if i == 0 else hold_r)), Vector3(-0.8 if i == 0 else 0.8, -0.5, -0.5))
					rot[6 + i * 3] = Basis(ik[0] as Quaternion).get_euler(); rot[7 + i * 3] = Basis(ik[1] as Quaternion).get_euler(); rot[8 + i * 3] = Vector3(0.9 - 0.5 * k, 0.0, 0.0)
			ZombieArt.FLAIL:   # falling: every limb its own way
				hip = Vector3.ZERO; up = 0.1; var s1 := sin(c * 11.0 + phase); var s2 := sin(c * 9.0 + phase * 1.7)
				rot[0] = Vector3(0.1 * s2, 0.1 * s1, 0.0); rot[1] = Vector3(-0.15 + 0.15 * s1, 0.1 * s2, 0.08 * s1); rot[2] = Vector3(-0.15 + 0.12 * s2, 0.12 * s1, 0.0)
				rot[6] = Vector3(-1.7 + 0.7 * s1, 0.0, -0.75 + 0.3 * s2); rot[9] = Vector3(-1.5 - 0.7 * s2, 0.0, 0.75 + 0.3 * s1); rot[7] = Vector3(-0.6 - 0.4 * s2, 0.0, 0.0); rot[10] = Vector3(-0.6 + 0.4 * s1, 0.0, 0.0)
				rot[8] = Vector3(0.2 * s1, 0.0, 0.0); rot[11] = Vector3(0.2 * s2, 0.0, 0.0)
				rot[12] = Vector3(-0.5 + 0.55 * s2, 0.0, -0.25); rot[15] = Vector3(-0.3 - 0.55 * s1, 0.0, 0.25); rot[13] = Vector3(0.7 + 0.4 * s1, 0.0, 0.0); rot[16] = Vector3(0.6 - 0.4 * s2, 0.0, 0.0); rot[14] = Vector3(0.3, 0.0, 0.0); rot[17] = Vector3(0.3, 0.0, 0.0)
			ZombieArt.LIE:   # on the ground, or on the others: limp (it twitches before it gets up)
				var L: Array = ZombieArt.LIES[lie_v]; hip = Vector3.ZERO
				var tw := 1.0 if (e.downed and float(e.down_t) > Enemies.REVIVE - 1.0 and float(e.down_t) < Enemies.REVIVE) else 0.0
				for b in ZombieArt.NB:
					rot[b] = L[b]
					if tw > 0.0 and b >= ZombieArt.UA_L: rot[b] += Vector3(sin(c * 31.0 + b), 0.0, cos(c * 27.0 + b * 1.7)) * 0.09
				rot[ZombieArt.HEAD].y *= signf(tilt + 0.001)
			_:   # waiting: slumped, swaying on its feet
				hip = Vector3(0.02 * q2, -0.02, 0.0); var s := sin(c * 0.9 + phase)
				rot[0] = Vector3(0.0, 0.05 * s, 0.03 * s); rot[1] = Vector3(0.16, -0.04 * s, 0.03 * s); rot[2] = Vector3(0.18, 0.05 * s, -0.02 * s)
				rot[6] = Vector3(-0.2 + 0.08 * s, 0.0, -0.08); rot[9] = Vector3(-0.12 - 0.08 * s, 0.0, 0.08); rot[7] = Vector3(-0.25, 0.0, 0.0); rot[10] = Vector3(-0.35, 0.0, 0.0); rot[8] = Vector3(0.1, 0.0, 0.0); rot[11] = Vector3(0.1, 0.0, 0.0)
				rot[12] = Vector3(-0.06, 0.0, -0.05); rot[15] = Vector3(0.05, 0.0, 0.06); rot[13] = Vector3(0.12, 0.0, 0.0); rot[16] = Vector3(0.08, 0.0, 0.0); rot[14] = Vector3(-0.06, 0.0, 0.0); rot[17] = Vector3(-0.12, 0.0, 0.0)
		if yell > 0.0: jaw = 0.62 + 0.05 * sin(c * 31.0); up += 0.7 * minf(1.0, yell * 3.0)
		if act != ZombieArt.LIE:
			rot[3] = Vector3(-up * 0.4, look * 0.4, 0.0); rot[4] = Vector3(-up * 0.6 + 0.07 * q, look * 0.6, tilt); rot[5] = Vector3(clampf(jaw, 0.0, 0.7), 0.0, 0.0)
		# the hits' twitches
		rot[1] += Vector3(sx[0] * 0.45, sx[2] * 0.4, sx[1] * 0.45); rot[2] += Vector3(sx[0] * 0.55, sx[2] * 0.6, sx[1] * 0.55); rot[4] += Vector3(sx[3], 0.0, sx[4])
		if act != ZombieArt.HANG: rot[6] += Vector3(sx[5], 0.0, sx[6]); rot[9] += Vector3(sx[7], 0.0, sx[8])
		var low: bool = e.alive and float(e.hp) > 0.0 and float(e.hp) <= float(e.max_hp) * 0.3   # (the guts out, as stage 2's: no hand for them here)
		if low and not spill: spill = true
		if spill and gut < 1.0: gut = minf(1.0, gut + dt / 0.35); mat.set_shader_parameter("guts", gut * gut * (3.0 - 2.0 * gut))
		if popped > 0.0 and not e.alive: _reel(clampf(float(e.dead_t) / 0.5, 0.0, 1.0))
		if mix > 0.0: _blend(dt)

	## where a shot strikes it (1.102.0 the horde, (다음 버전) every zombie): its head, chest, belly and knees where its bones have them, in the frame
	## Enemies.part_centre turns by its yaw alone. Of one of stage 2's that has been felled only the head: the rest of it is where it comes
	## to lie, as ever (Enemies.lying), so that the last rounds of a burst into its body do not finish it as it drops
	func balls() -> void:
		var un := Basis(Vector3.UP, -float(e.yaw)); var k := 1.0 / float(e.scale); var t: Transform3D = e.g.transform; var bt := (un * t.basis) * k; var o: Vector3 = un * (t.origin - (e.pos as Vector3)) * k
		var hd := o + bt * (g[4].origin + g[4].basis * ZombieArt.BALLS[0])
		if e.downed and e.mob == null:
			if not (e.down_parts as Array).is_empty(): e.down_parts[0].o = hd; e.down_parts[0].r = ZombieArt.HEAD_R
			return
		var P: Array = e.parts
		P[0].o = hd; P[0].r = ZombieArt.HEAD_R; P[1].o = o + bt * (g[2].origin + g[2].basis * ZombieArt.BALLS[1])
		P[2].o = o + bt * g[0].origin; P[3].o = o + bt * ((g[13].origin + g[16].origin) * 0.5)

	## its head gone (1.102.0): the body left standing a moment (Foe.stand) reels, its arms coming down from where the shot threw
	## them, clawing at nothing, and its knees give; then it drops as the dead do (the head's bones go with the neck: the stump's)
	func _reel(dk: float) -> void:
		var t := float(e.dead_t); var up := clampf(-t / maxf(float(e.stand), 0.01), 0.0, 1.0) if e.stand > 0.0 else 0.0   # (1 as it bursts, 0 as it starts to drop)
		var give := (1.0 - up) * (1.0 - dk * dk); var sh := (0.35 + 0.65 * up) * (1.0 - dk)
		rot[ZombieArt.HEAD] = Vector3.ZERO; rot[ZombieArt.JAW] = Vector3.ZERO
		rot[ZombieArt.NECK].x += -0.25 * sh + 0.1 * sin(clock * 34.0) * sh
		rot[ZombieArt.SPINE] += Vector3(0.05 * sin(clock * 21.0), 0.0, 0.09 * sin(clock * 9.0 + phase)) * sh
		rot[ZombieArt.UA_L] += Vector3(0.5 * give, 0.0, -0.35 * sh + 0.16 * sin(clock * 26.0)) * (1.0 - dk)
		rot[ZombieArt.UA_R] += Vector3(0.5 * give, 0.0, 0.35 * sh + 0.16 * sin(clock * 23.0 + 1.0)) * (1.0 - dk)
		rot[ZombieArt.FA_L].x -= 0.5 * sh + 0.2 * sin(clock * 29.0) * sh; rot[ZombieArt.FA_R].x -= 0.5 * sh + 0.2 * sin(clock * 31.0 + 2.0) * sh
		for q: int in [ZombieArt.TH_L, ZombieArt.TH_R]: rot[q].x -= 0.62 * give; rot[q + 1].x += 1.15 * give; rot[q + 2].x -= 0.5 * give   # (the knees)
		hip.y -= 0.12 * give

	## the bones' matrices from their turns, out to the shader
	func _skin() -> void:
		for b in ZombieArt.NB:
			var pa: int = ZombieArt.PARENT[b]; var rest: Vector3 = ZombieArt.REST[b]
			var lp: Vector3 = rest if pa < 0 else rest - (ZombieArt.REST[pa] as Vector3)
			if b == 0: lp += hip
			var lt := Transform3D(Basis.from_euler(rot[b]), lp)
			var gb := lt if pa < 0 else g[pa] * lt
			g[b] = gb
			var bs := gb.basis; var o := gb.origin - bs * rest; var k := b * 3
			rows[k] = Vector4(bs.x.x, bs.y.x, bs.z.x, o.x); rows[k + 1] = Vector4(bs.x.y, bs.y.y, bs.z.y, o.y); rows[k + 2] = Vector4(bs.x.z, bs.y.z, bs.z.z, o.z)
		mat.set_shader_parameter("bones", rows)
		if e != null and not (e.parts as Array).is_empty(): balls()

	## a shot has struck it (Enemies.damage): the wound, its twitch, a grunt, the blood and the bits
	func hit(at: Vector3, dir: Vector3, weak: bool, dmg: float, fx) -> void:
		var inv: Transform3D = e.g.global_transform.affine_inverse(); var la := inv * at; var ld := (inv.basis * dir).normalized()
		var grp := 2 if weak else (1 if la.y > 0.76 else 4)
		var bone := ZombieArt.HEAD if weak else (ZombieArt.CHEST if la.y > 1.14 else (ZombieArt.SPINE if la.y > 0.76 else
			((ZombieArt.TH_L if la.x < 0.0 else ZombieArt.TH_R) if la.y > 0.5 else (ZombieArt.SH_L if la.x < 0.0 else ZombieArt.SH_R))))
		var gb: Transform3D = g[bone]; var bi := gb.basis.inverse()
		var rp: Vector3 = (ZombieArt.REST[bone] as Vector3) + bi * (la - gb.origin); var rd := (bi * ld).normalized()
		wp[wn % 8] = Vector4(rp.x, rp.y, rp.z, grp); wd[wn % 8] = Vector4(rd.x, rd.y, rd.z, 0.0); wn += 1; aging = true
		mat.set_shader_parameter("wpos", wp); mat.set_shader_parameter("wdir", wd)
		var k := clampf(dmg / 40.0, 0.35, 1.6)
		sv[0] += 7.0 * k * ld.z; sv[1] -= 6.0 * k * ld.x; sv[2] += 30.0 * k * (la.z * ld.x - la.x * ld.z)
		if weak: sv[3] += 13.0 * k * ld.z; sv[4] -= 10.0 * k * ld.x
		for i in range(5, 9): sv[i] += rng.randf_range(-6.0, 6.0) * k
		sv[9] += 5.0 * k
		kick += k
		if kick > 2.4 and e.alive: blown = 1.0; kick = 0.0   # (a blast up close: thrown back, arms up, off its feet a moment)
		if grunt <= 0.0 and e.alive and float(e.hp) > 0.0 and rng.randf() < 0.65: grunt = rng.randf_range(0.9, 1.8); Snd.play("zombie_hurt", 1.0, e.pos, true); moan = maxf(moan, 0.7)
		if fx != null: ZombieArt.gore(fx, rng, at, dir, k, weak, grp, false)

	## finished off where it lay: it bursts
	func burst(at: Vector3, dir: Vector3, fx) -> void:
		if fx != null: ZombieArt.gore(fx, rng, at, dir, 1.6, false, 1, true)

	## the shot that killed it struck its head: the head bursts (1.102.0, Enemies._behead). from: where you look from (HeadPop.SEEN)
	func pop(dir: Vector3, fx, from := Vector3.INF) -> void:
		if popped > 0.0: return
		popped = 1.0; spurt = ZombieArt.SPURT; pop_fx = fx; mat.set_shader_parameter("popped", 1.0)
		blown = maxf(blown, 0.75); moan = 0.0; sv[0] -= 5.0; sv[1] += rng.randf_range(-4.0, 4.0); sv[2] += rng.randf_range(-6.0, 6.0)
		var gt: Transform3D = e.g.global_transform; var hg: Transform3D = g[ZombieArt.HEAD]
		var hc: Vector3 = gt * (hg * (ZombieArt.grown(ZombieArt.HC) - (ZombieArt.REST[ZombieArt.HEAD] as Vector3)))
		if fx != null: fx.heads_ready().burst(hc, (gt.basis * hg.basis).orthonormalized(), float(e.scale), dir, tint, rng, fx, from)
		Snd.play("zombie_pop", 1.0, hc, true)

	## ...and the blood pumps out of its neck, a heartbeat at a time, weaker and weaker, wherever the neck points as the body drops
	func _bleed(dt: float) -> void:
		if popped < 2.0: popped = minf(2.0, popped + dt / 1.1); mat.set_shader_parameter("popped", popped)
		if spurt <= 0.0: return
		var t := ZombieArt.SPURT - spurt; spurt -= dt
		if pop_fx == null: return
		var k := exp(-fmod(t * 2.6, 1.0) * 2.8) * (1.0 - t / ZombieArt.SPURT); gush += 105.0 * k * dt
		if gush < 1.0: return
		var gt: Transform3D = e.g.global_transform; var ng: Transform3D = g[ZombieArt.NECK]; var sc: float = e.scale
		var at: Vector3 = gt * (ng * (ZombieArt.STUMP_C + Vector3(0, 0.03, 0) - (ZombieArt.REST[ZombieArt.NECK] as Vector3))); var up := (gt.basis * ng.basis.y).normalized()
		while gush >= 1.0:
			gush -= 1.0
			var o := Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1))
			pop_fx.gore(at + o * 0.014 * sc, up * (0.9 + 2.9 * k) * rng.randf_range(0.7, 1.15) * sqrt(sc) + o * 0.42, rng.randf_range(0.4, 0.8), rng.randf_range(0.034, 0.06) * sc, 0.014, Color(0.36, 0.013, 0.009, 0.97), 9.8, 0.5)

	## it moans (its mouth opens with the sound, Enemies: alarm, _down, _zombie)
	func say(t := 1.4) -> void: moan = maxf(moan, t)

	## the hit's warm glow and the boss's red, in its own shader (not a second material over it, as the old body had)
	func glow(kind: String) -> void:
		var f := kind == "flash"; var rg := kind == "rage"
		if f != flash_on: flash_on = f; mat.set_shader_parameter("flash", 1.0 if f else 0.0)
		if rg != rage_on and rg: rage_on = true; mat.set_shader_parameter("rage", 1.0)

	func enrage() -> void: rage_on = true; mat.set_shader_parameter("rage", 1.0)

	func _wounds_age(dt: float) -> void:
		if not aging: return
		var any := false
		for i in mini(wn, 8):
			var v := wd[i]
			if v.w < 3.0: v.w += dt; wd[i] = v; any = true
		mat.set_shader_parameter("wdir", wd); aging = any

	## the pool of blood that spreads under its head while it lies there, and dries away after. It starts as the body comes
	## to rest (its fall takes 0.45 s, Enemies._update_downed), where the head lies then, and stays there: not dragged along
	## under the head as it falls, nor shaken by its twitches before it gets up, nor moved as it rises
	## (1.102.0: under the neck of one whose head has burst too, faster and until it sinks away; not up on something it lies over)
	func _pool(dt: float) -> void:
		var bled: bool = popped > 0.0 and not e.alive and not e.vanish and float(e.dead_t) >= 0.45
		var lying: bool = (e.downed and not e.rising and float(e.down_t) >= 0.45) or (bled and float(e.dead_t) < 2.4)
		if bled and e.pos.y > Phys.floor_y(e.pos.x, e.pos.z) + 0.2: lying = false
		if lying and ((not bled and pool_n != int(e.down_n)) or (bled and pool_n >= 0 and pool_a <= 0.0)):   # (down again: a fresh pool, where its head lies now)
			pool_n = -1 if bled else int(e.down_n); pool_k = 0.0
			var hc: Vector3 = g[ZombieArt.HEAD].origin + g[ZombieArt.HEAD].basis * (ZombieArt.grown(ZombieArt.HC) - (ZombieArt.REST[ZombieArt.HEAD] as Vector3))
			var at: Vector3 = e.g.global_transform * hc.lerp(g[ZombieArt.CHEST].origin, 0.3)   # (round the head and the shoulders)
			pool_at = Vector3(at.x, Phys.floor_y(at.x, at.z) + 0.02, at.z)
		if lying: pool_k = minf(1.0, pool_k + dt / (1.5 if bled else 2.4)); pool_a = 1.0
		elif pool_a > 0.0: pool_a = maxf(0.0, pool_a - dt * (1.05 if popped > 0.0 else 0.7))
		if pool_a <= 0.0:
			if pool != null and pool.visible: pool.visible = false; pool_k = 0.0
			return
		if pool == null:
			pool = MeshInstance3D.new(); pool.top_level = true; pool.mesh = ZombieArt.pool_mesh(); pool.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			pool_mat = ShaderMaterial.new(); pool_mat.shader = ZombieArt.pool_shader(); pool_mat.set_shader_parameter("noise_tex", RaceArt.noise_tex())
			pool_mat.set_shader_parameter("seed", Vector3(rng.randf(), rng.randf(), 0.0)); pool.material_override = pool_mat; mi.add_child(pool)
			if e.mob != null: pool_mat.set_shader_parameter("soak", 1.0)
		pool.visible = true
		if pool.get_layer_mask_value(MoonShadow.CASTER): pool.set_layer_mask_value(MoonShadow.CASTER, false)   # (flat on the earth, it casts no moon shadow, whatever the body it hangs from does)
		if lying:   # (spreading out round the head and the shoulders, wider than they are, as the picture has it; once it is up, the pool stays where it was)
			var sz := (0.3 + 1.5 * pool_k * (2.0 - pool_k)) * float(e.scale) * (0.66 if e.mob != null else 1.0)   # (2-1's, many together on dry earth: smaller, soaking in, 1.102.0)
			pool.global_transform = Transform3D(Basis(Vector3.UP, float(e.yaw)).scaled(Vector3(sz, 1.0, sz)), pool_at)
		pool_mat.set_shader_parameter("size", pool_a)

## the arm's two turns (upper, fore; as each bone's own) that put its wrist at w (in the chest's frame at rest), its elbow
## out toward pole
static func _ik(ua: int, w: Vector3, pole: Vector3) -> Array:
	var s: Vector3 = REST[ua]; var e0: Vector3 = REST[ua + 1]; var h0: Vector3 = REST[ua + 2]
	var l1 := s.distance_to(e0); var l2 := e0.distance_to(h0)
	var to := w - s; var d := clampf(to.length(), absf(l1 - l2) + 0.01, l1 + l2 - 0.005); var u := to.normalized()
	var a := (l1 * l1 - l2 * l2 + d * d) / (2.0 * d); var hh := sqrt(maxf(0.0, l1 * l1 - a * a))
	var pp := (pole - u * pole.dot(u)).normalized()
	var el := s + u * a + pp * hh; var wr := s + u * d
	var q1 := Quaternion((e0 - s).normalized(), (el - s).normalized())
	var q2 := Quaternion((h0 - e0).normalized(), (q1.inverse() * (wr - el)).normalized())
	return [q1, q2]

## blood and bits where a shot struck (from its own random numbers): drops sprayed out the far side and back toward you, a
## red mist, scraps of its shirt or trousers, green bits of it, and a hot flash where the bullet met it; burst: all of it,
## more (a body finished off)
static func gore(fx, rng: RandomNumberGenerator, at: Vector3, dir: Vector3, k: float, weak: bool, grp: int, burst_: bool) -> void:
	var f := Engine.get_process_frames()
	if f != _gore_frame: _gore_frame = f; _gore_n = 0
	if _gore_n >= GORE_FRAME: return
	var n := (30 if burst_ else int(round((7.0 if weak else 5.0) * k)) + 2)
	_gore_n += n + 6
	for i in n:
		var back := i % 3 == 0
		var v := dir * (rng.randf_range(1.6, 4.0) if not back else -rng.randf_range(0.8, 2.2)) + Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.2, 1.3), rng.randf_range(-1, 1)) * rng.randf_range(0.5, 1.5) * (2.0 if burst_ else 1.0)
		fx.gore(at, v, rng.randf_range(0.45, 0.9), rng.randf_range(0.022, 0.05), rng.randf_range(0.008, 0.02), Color(0.34, 0.012, 0.008, 0.95), 9.8, 0.6)
	for i in (4 if burst_ else 2):
		fx.gore(at, -dir * rng.randf_range(0.2, 0.6) + Vector3(0, 0.25, 0), rng.randf_range(0.25, 0.4), 0.06, rng.randf_range(0.22, 0.36) * (1.6 if burst_ else 1.0), Color(0.42, 0.03, 0.02, 0.35), 0.0, 4.0)
	var bits := (8 if burst_ else 2 + int(k))
	for i in bits:
		var c := Color(0.42, 0.25, 0.06, 1.0) if grp == 1 else Color(0.03, 0.2, 0.36, 1.0)
		if weak or (burst_ and i % 2 == 0) or rng.randf() < 0.3: c = Color(0.45, 0.7, 0.12, 1.0)   # green bits of it
		var v2 := dir * rng.randf_range(0.5, 2.0) + Vector3(rng.randf_range(-1.2, 1.2), rng.randf_range(0.6, 2.4), rng.randf_range(-1.2, 1.2))
		fx.gore(at, v2, rng.randf_range(0.7, 1.1), rng.randf_range(0.03, 0.05), rng.randf_range(0.02, 0.035), c, 7.5, 1.2)
	fx.glow(at - dir * 0.05, Vector3.ZERO, 0.07, 0.2 if not burst_ else 0.3, 0.34, Color(1.0, 0.62, 0.24, 0.85))
