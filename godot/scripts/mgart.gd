class_name MgArt
extends RefCounted
## The guns that stay where they are put (stage 2-N, (다음 버전), the owner's: "영내에 기관총 진지같은 것도 만들어서 엎드려서
## 쏠수있게해. 고정형 기관총 포대같은거 여러개 설치해놔"), modelled piece by piece in the make of the guns in your hands
## (M4Art's surfaces, lit by the place's own light):
## - the heavy gun (HB-50, 12.7 mm): the riveted box of its receiver, the cover over its feed on a hinge at its front, the
##   barrel's sleeve with its cooling holes, the long barrel with its handle and slotted flash hider, two spade grips and the
##   butterfly trigger between them, the slide on its right you cock it by, a reflex sight on a riser; its cradle, a can of a hundred on
##   the cradle's left arm and the belt up out of it; an armour shield. On a steel post, or two of them side by side in one
##   cradle on a turning ring, a cartwheel sight between them
## - the belt-fed gun you lie behind (GP-60, 7.62 mm): its slotted barrel sleeve and cone, the ribbed cover, pistol grip,
##   fish-tail stock and bipod, the belt out of an open can on the ground at its left
## Each in its own space: the origin the pin it turns on, its barrel the way of -z, y up, metres. What each does as it fires
## and as its belt is changed is pose()'s (from numbers, so that a fight, a test and a picture show the same thing).

const PLAIN := M4Art.PLAIN; const ALU := M4Art.ALU; const STEEL := M4Art.STEEL; const POLY := M4Art.POLY; const RUBBER := M4Art.RUBBER; const MARK := M4Art.MARK
const C_PARK := Color("4b4e52"); const C_PARK2 := Color("3a3d41"); const C_BLUED := Color("2c2f34"); const C_WORN := Color("70747a"); const C_OLIVE := Color("4d5539"); const C_OLIVE2 := Color("3f462f")
const C_BRASS := Color("b48a3c"); const C_COPPER := Color("a5603a"); const C_LINK := Color("3a3a3c"); const C_YEL := Color("c9a53a"); const C_HOLE := Color("08090a"); const C_GRIP := Color("241d18")

# ---------------- the heavy gun's numbers ----------------
const HB := 0.058                 # its bore over its pin
const H_MUZ := -1.235             # its muzzle
const H_HINGE := Vector3(0, 0.116, -0.104)   # its cover's hinge
const H_FEED_Z := 0.028           # where its rounds go in (their middle)
const H_CAN := Vector3(-0.166, -0.196, 0.028)   # the can's foot, on the cradle's arm
const H_CAN_S := Vector3(0.118, 0.178, 0.29)
const H_GRIP := Vector3(0.066, 0.060, 0.512)    # its right spade grip's middle
const H_GRIP_R := 0.0158
const H_SLIDE := Vector3(0.060, 0.052, 0.085)   # the cocking slide's knob, home
const H_PULL := 0.13              # ...and how far it comes back
const H_PORT := Vector3(0.0, -0.026, 0.10)      # the empty case's way out: down
const H_SIGHT := 0.205            # its sight's line over the pin
const H_PITCH := 0.0262           # from round to round along its belt
# ---------------- the belt-fed gun's ----------------
const PB := 0.050
const P_MUZ := -0.245
const P_HINGE := Vector3(0, 0.094, 0.435)
const P_FEED_Z := 0.522
const P_CAN := Vector3(-0.300, -0.300, 0.500)   # (its foot; the ground is P_FOOT under the pin)
const P_CAN_S := Vector3(0.105, 0.160, 0.26)
const P_FOOT := 0.262             # the bipod's height: from the pin down to its feet
const P_GRIP := Vector3(0.0, -0.062, 0.742)
const P_SLIDE := Vector3(0.050, 0.046, 0.560)
const P_PULL := 0.15
const P_PORT := Vector3(0.020, -0.028, 0.60)
const P_SIGHT := 0.128
const P_PITCH := 0.0150

static var _hand_mat: ShaderMaterial = null

# ---------------- small shapes ----------------
## an outline side-on ([z, y] each), t thick across the gun at x
static func _side(k: ArtKit, zy: Array, t: float, bevel := 0.0015, steps := 1, x := 0.0) -> void:
	var p: Array = []
	for q: Array in zy: p.push_back(Vector2(q[0], q[1]))
	RaceArt.side(k, p, t, bevel, steps, x)
static func _box(k: ArtKit, c: Vector3, s: Vector3, bevel := 0.0012) -> void: k.rbox(s, c, bevel, 1)
static func _rivet(k: ArtKit, p: Vector3, n: Vector3, r := 0.0034) -> void: k.dome(p, n, r, r * 0.6, 10)
static func _bolt(k: ArtKit, p: Vector3, n: Vector3, r := 0.006, h := 0.004) -> void: BottleArt._hex(k, p, n, r, h)
static func _disc(k: ArtKit, p: Vector3, n: Vector3, r: float, h := 0.0007, m := 16) -> void: BottleArt._along(k, p, n); k.cyl(r, r, h, m); BottleArt._done(k)
static func _bar(k: ArtKit, a: Vector3, b: Vector3, r: float, n := 10) -> void: k.tube(PackedVector3Array([a, b]), r, n)

## a round (its case, neck and bullet) lying along -z, its middle at the origin: L long in all, r its case
static func _round(k: ArtKit, L: float, r: float, n := 10) -> void:
	var b := L * 0.5; var c := L * 0.715   # (the case; the bullet out of its neck)
	k.paint(C_BRASS, 0.95, 0.28, PLAIN); M4Art.bore(k, b, [[r * 0.94, 0.0], [r, 0.0012], [r * 0.80, 0.0030], [r * 0.80, 0.0046], [r * 0.99, 0.0064], [r * 0.94, c * 0.78], [r * 0.62, c * 0.90], [r * 0.60, c]], n, 0.0)
	k.paint(C_COPPER, 0.9, 0.3, PLAIN); M4Art.bore(k, b - c, [[r * 0.57, 0.0], [r * 0.57, L * 0.09], [r * 0.40, L * 0.185], [r * 0.16, L * 0.262], [0.0004, L * 0.285]], n, 0.0)
static func heavy_round(k: ArtKit) -> void:
	_round(k, 0.138, 0.0102)
	k.paint(C_LINK, 0.7, 0.5, STEEL)   # its link: two loops round the case, a tongue back to the next round's
	for z: float in [0.030, 0.006]: k.at(Vector3(0, 0, z), Vector3(PI * 0.5, 0, 0)); k.torus(0.0108, 0.0011, 12, 4); k.pop()
	_box(k, Vector3(0.0131, 0.0, -0.010), Vector3(0.012, 0.0022, 0.013), 0.0006)
static func light_round(k: ArtKit) -> void:
	_round(k, 0.071, 0.0060, 8)
	k.paint(C_LINK, 0.7, 0.5, STEEL); k.at(Vector3(0, 0, 0.012), Vector3(PI * 0.5, 0, 0)); k.torus(0.0064, 0.0009, 10, 4); k.pop()
	_box(k, Vector3(0.0075, 0.0, -0.002), Vector3(0.008, 0.0014, 0.012), 0.0004)
static func heavy_case(k: ArtKit) -> void:
	k.paint(C_BRASS, 0.95, 0.28, PLAIN); M4Art.bore(k, 0.0495, [[0.0096, 0.0], [0.0102, 0.0012], [0.0082, 0.003], [0.0082, 0.0046], [0.0101, 0.0064], [0.0096, 0.076], [0.0064, 0.086], [0.0062, 0.099]], 10, 0.0)
	k.paint(C_HOLE, 0.0, 0.9, PLAIN); _disc(k, Vector3(0, 0, -0.0493), Vector3.FORWARD, 0.0054, 0.0004, 10)
static func light_case(k: ArtKit) -> void:
	k.paint(C_BRASS, 0.95, 0.28, PLAIN); M4Art.bore(k, 0.0255, [[0.0056, 0.0], [0.0060, 0.001], [0.0048, 0.002], [0.0060, 0.0036], [0.0057, 0.039], [0.0039, 0.044], [0.0038, 0.051]], 8, 0.0)
	k.paint(C_HOLE, 0.0, 0.9, PLAIN); _disc(k, Vector3(0, 0, -0.0254), Vector3.FORWARD, 0.0032, 0.0003, 8)

## a steel ammunition can standing on the origin (s: its size), its lid thrown back over its end, out of your sight (back: how far, in radians): pressed ribs, a wire handle on its lid,
## the catch at its end, yellow lettering's bars
static func can(k: ArtKit, s: Vector3, back := 4.42) -> void:
	var h := s * 0.5; k.paint(C_OLIVE, 0.35, 0.55, ALU); var t := 0.0032
	for sx: float in [-1.0, 1.0]: _box(k, Vector3(sx * (h.x - t * 0.5), h.y, 0), Vector3(t, s.y, s.z), 0.0012)
	for sz: float in [-1.0, 1.0]: _box(k, Vector3(0, h.y, sz * (h.z - t * 0.5)), Vector3(s.x, s.y, t), 0.0012)
	_box(k, Vector3(0, t * 0.5, 0), Vector3(s.x, t, s.z), 0.0012)
	for sx: float in [-1.0, 1.0]:   # the pressed panel of each long side
		for q: Array in [[0.18, 0.0], [0.82, 0.0]]: _box(k, Vector3(sx * (h.x + 0.0012), s.y * float(q[0]), 0), Vector3(0.0026, 0.007, s.z * 0.86), 0.0012)
		for z: float in [-0.42, 0.42]: _box(k, Vector3(sx * (h.x + 0.0012), h.y, s.z * z), Vector3(0.0026, s.y * 0.66, 0.007), 0.0012)
	k.paint(C_OLIVE2, 0.4, 0.5, ALU); _box(k, Vector3(0, s.y - 0.006, 0), Vector3(s.x + 0.007, 0.012, s.z + 0.007), 0.0016)
	k.paint(C_HOLE, 0.0, 0.95, PLAIN); _box(k, Vector3(0, s.y - 0.0012, 0), Vector3(s.x - 0.010, 0.003, s.z - 0.010), 0.0006)   # (dark inside)
	k.paint(C_YEL, 0.0, 0.7, MARK)
	for sx: float in [-1.0, 1.0]:
		for q: Array in [[0.60, 0.46, 0.0], [0.47, 0.62, 0.0], [0.36, 0.30, -0.12]]: _box(k, Vector3(sx * (h.x + 0.0006), s.y * float(q[0]), s.z * float(q[2])), Vector3(0.0012, 0.0105, s.z * float(q[1])), 0.0002)
	k.paint(C_PARK, 0.6, 0.45, STEEL); _box(k, Vector3(0, s.y - 0.030, -(h.z + 0.004)), Vector3(0.030, 0.052, 0.005), 0.0012); _bar(k, Vector3(-0.018, s.y - 0.008, -(h.z + 0.007)), Vector3(0.018, s.y - 0.008, -(h.z + 0.007)), 0.0022, 8)
	k.at(Vector3(0, s.y - 0.004, h.z + 0.006), Vector3(back, 0, 0)); k.paint(C_OLIVE, 0.35, 0.55, ALU); _box(k, Vector3(0, 0.004, -h.z), Vector3(s.x + 0.006, 0.008, s.z + 0.006), 0.0018); k.paint(C_OLIVE2, 0.4, 0.5, ALU); _box(k, Vector3(0, -0.002, -h.z), Vector3(s.x - 0.01, 0.005, s.z - 0.012), 0.001)
	k.paint(C_PARK, 0.6, 0.45, STEEL); k.tube(ArtKit.spline([Vector3(0, 0.009, -h.z - 0.045), Vector3(0, 0.018, -h.z - 0.040), Vector3(0, 0.018, -h.z + 0.040), Vector3(0, 0.009, -h.z + 0.045)], 4), 0.0024, 6); k.pop()

# ---------------- the heavy gun ----------------
## its receiver, its barrel's sleeve and all of it that never moves (the two in one cradle have no spade grips of their own)
static func heavy_body(k: ArtKit) -> void: _heavy(k, true)
static func twin_body(k: ArtKit) -> void: _heavy(k, false)
static func _heavy(k: ArtKit, alone: bool) -> void:
	k.paint(C_PARK, 0.45, 0.46, STEEL)
	_side(k, [[-0.126, -0.018], [0.430, -0.018], [0.438, -0.010], [0.438, 0.102], [0.430, 0.110], [-0.126, 0.110]], 0.060, 0.0020)
	for sx: float in [-1.0, 1.0]:   # the side plates, each with its long rail, riveted to the blocks at both ends
		_side(k, [[-0.134, -0.008], [-0.126, -0.014], [0.330, -0.014], [0.352, 0.000], [0.424, 0.000], [0.424, 0.090], [0.410, 0.098], [-0.126, 0.098], [-0.134, 0.090]], 0.0052, 0.0011, 1, sx * 0.0322)
		_box(k, Vector3(sx * 0.0372, 0.0985, 0.145), Vector3(0.0060, 0.0085, 0.540), 0.0016); _box(k, Vector3(sx * 0.0364, 0.0020, 0.110), Vector3(0.0046, 0.0060, 0.400), 0.0014)
		for z: float in [-0.118, -0.100, -0.082]:
			for y: float in [0.012, 0.050, 0.082]: _rivet(k, Vector3(sx * 0.0348, y, z), Vector3(sx, 0, 0), 0.0040)
		for i in 9: _rivet(k, Vector3(sx * 0.0348, 0.084, -0.040 + i * 0.052), Vector3(sx, 0, 0), 0.0028)
		for i in 6: _rivet(k, Vector3(sx * 0.0348, 0.0140, -0.050 + i * 0.066), Vector3(sx, 0, 0), 0.0028)
		for y: float in [0.016, 0.046, 0.076]: _rivet(k, Vector3(sx * 0.0348, y, 0.412), Vector3(sx, 0, 0), 0.0042)
	k.paint(C_PARK2, 0.5, 0.42, STEEL)   # the trunnion block, its barrel nut; the pin's bosses under it
	_box(k, Vector3(0, HB, -0.142), Vector3(0.074, 0.088, 0.030), 0.0040); M4Art.bore(k, -0.150, [[0.0380, 0.0], [0.0400, 0.002], [0.0400, 0.018], [0.0380, 0.020]], 28, HB)
	k.paint(C_WORN, 0.6, 0.4, STEEL); _bolt(k, Vector3(0.0372, 0.056, 0.020), Vector3.RIGHT, 0.0074, 0.005); _bolt(k, Vector3(-0.0372, 0.056, 0.180), Vector3.LEFT, 0.0074, 0.005)
	# the feed way, open on both sides at its top, and the tray your belt lies in, out to the left
	k.paint(C_PARK2, 0.5, 0.42, STEEL); _box(k, Vector3(0, 0.1120, H_FEED_Z + 0.004), Vector3(0.080, 0.0060, 0.170), 0.0012)
	for sz: float in [-1.0, 1.0]: _side(k, [[H_FEED_Z + sz * 0.079 - 0.003, 0.100], [H_FEED_Z + sz * 0.079 + 0.003, 0.100], [H_FEED_Z + sz * 0.079 + 0.003, 0.127], [H_FEED_Z + sz * 0.079 - 0.003, 0.127]], 0.074, 0.0008)
	k.at(Vector3(-0.056, 0.104, H_FEED_Z), Vector3(0, 0, 0.30)); _box(k, Vector3.ZERO, Vector3(0.046, 0.0034, 0.150), 0.0010)
	for sz: float in [-1.0, 1.0]: _box(k, Vector3(0, 0.008, sz * 0.0742), Vector3(0.046, 0.017, 0.0032), 0.0009)
	k.pop()
	# the sleeve round the barrel's root: rows of cooling holes, the barrel dark behind them
	k.paint(C_PARK, 0.45, 0.46, STEEL)
	M4Art.bore(k, -0.158, [[0.0330, 0.0], [0.0330, 0.012], [0.0308, 0.016], [0.0308, 0.196], [0.0336, 0.200], [0.0336, 0.216], [0.0290, 0.222]], 32, HB)
	k.paint(C_HOLE, 0.1, 0.9, PLAIN)
	for r in 5:
		for a in 8: var an := (a + (0.5 if r % 2 else 0.0)) * TAU / 8.0; var n := Vector3(cos(an), sin(an), 0); _disc(k, Vector3(0, HB, -0.196 - r * 0.034) + n * 0.0303, n, 0.0086, 0.0009, 14)
	k.paint(C_WORN, 0.6, 0.38, STEEL); k.at(Vector3(0, HB, -0.366), Vector3(PI * 0.5, 0, 0)); k.torus(0.0318, 0.0022, 28, 6); k.pop()
	# the front sight on the sleeve's root: its blade between two ears
	k.paint(C_PARK2, 0.5, 0.42, STEEL); _box(k, Vector3(0, 0.1180, -0.142), Vector3(0.024, 0.0320, 0.026), 0.0022)
	for sx: float in [-1.0, 1.0]: _side(k, [[-0.154, 0.130], [-0.130, 0.130], [-0.133, 0.163], [-0.139, 0.170], [-0.147, 0.170], [-0.152, 0.163]], 0.0024, 0.0007, 1, sx * 0.0098)
	_side(k, [[-0.147, 0.130], [-0.136, 0.130], [-0.139, 0.163], [-0.145, 0.163]], 0.0022, 0.0004)
	# the rear sight's bed between its ears
	k.paint(C_PARK2, 0.5, 0.42, STEEL); _box(k, Vector3(0, 0.1130, 0.345), Vector3(0.050, 0.0080, 0.150), 0.0018)
	for sx: float in [-1.0, 1.0]: _side(k, [[0.300, 0.115], [0.372, 0.115], [0.366, 0.128], [0.352, 0.136], [0.320, 0.136], [0.306, 0.128]], 0.0034, 0.0009, 1, sx * 0.0200)
	if alone: _optic(k); _grips(k); return
	k.paint(C_PARK2, 0.5, 0.42, STEEL)   # (its back plate and buffer)
	_side(k, [[0.438, -0.016], [0.452, -0.016], [0.456, -0.008], [0.456, 0.102], [0.452, 0.110], [0.438, 0.110]], 0.076, 0.0022); M4Art.bore(k, 0.500, [[0.0165, 0.0], [0.0200, 0.004], [0.0200, 0.046]], 24, HB - 0.010)

## the sight you aim it by: a reflex sight's window in its hood, on a riser over the rear sight's bed (its leaf folded down)
static func _optic(k: ArtKit) -> void:
	k.paint(C_BLUED, 0.5, 0.4, STEEL); _box(k, Vector3(0, 0.1395, 0.340), Vector3(0.030, 0.0030, 0.056), 0.0008)
	k.paint(C_PARK2, 0.4, 0.46, STEEL)
	for sx: float in [-1.0, 1.0]:   # the riser's two legs, bolted to the ears
		_side(k, [[0.316, 0.122], [0.364, 0.122], [0.372, 0.160], [0.372, 0.171], [0.308, 0.171], [0.308, 0.160]], 0.0050, 0.0012, 1, sx * 0.0250); _bolt(k, Vector3(sx * 0.0276, 0.137, 0.340), Vector3(sx, 0, 0), 0.0066, 0.004)
	_box(k, Vector3(0, 0.1700, 0.340), Vector3(0.084, 0.0070, 0.070), 0.0018)
	for sx: float in [-1.0, 1.0]: _box(k, Vector3(sx * (OP_W + 0.0022), H_SIGHT, 0.330), Vector3(0.0044, OP_H * 2.0 + 0.004, 0.044), 0.0012)
	for sy: float in [-1.0, 1.0]: _box(k, Vector3(0, H_SIGHT + sy * (OP_H + 0.0020), 0.330), Vector3(OP_W * 2.0 + 0.0088, 0.0040, 0.044 if sy < 0.0 else 0.052), 0.0012)
	_box(k, Vector3(0, 0.1755, 0.366), Vector3(0.036, 0.0080, 0.024), 0.0020)   # (its light, behind the window's foot)
	k.paint(C_WORN, 0.6, 0.4, STEEL); BottleArt._along(k, Vector3(0.0420, 0.1700, 0.352), Vector3.RIGHT); k.cyl(0.0080, 0.0080, 0.0090, 18, true, false); BottleArt._done(k); BottleArt._along(k, Vector3(-0.0420, 0.1700, 0.330), Vector3.LEFT); k.cyl(0.0062, 0.0062, 0.0060, 14, true, false); BottleArt._done(k)
	k.paint(C_YEL, 0.0, 0.7, MARK); _box(k, Vector3(0.0524, 0.1755, 0.352), Vector3(0.0010, 0.0050, 0.0014), 0.0001)
const OP_W := 0.0400; const OP_H := 0.0300; const OP_Z := 0.318
## its glass (a breath of tint, a bright line at its edges) and the sign in it: a ring, a dot, ticks at its foot for the far ones
static func optic_glass(k: ArtKit) -> void: k.paint(Color(0.55, 0.75, 0.80), 0.0, 0.1, PLAIN); _box(k, Vector3(0, H_SIGHT, OP_Z), Vector3(OP_W * 2.0, OP_H * 2.0, 0.0004), 0.0001)
static func optic_sign(k: ArtKit) -> void:
	k.paint(Color.WHITE, 0.0, 1.0, PLAIN); var c := Vector3(0, H_SIGHT, OP_Z + 0.002)
	k.at(c, Vector3(PI * 0.5, 0, 0)); k.torus(0.0066, 0.00021, 48, 4); k.pop(); k.ball(c, Vector3.ONE * 0.00046, 10, 6)
	for i in 3: var a := PI * (0.0 if i == 0 else 1.0 if i == 1 else 1.5); var n := Vector3(cos(a), sin(a), 0); k.tube(PackedVector3Array([c + n * 0.0066, c + n * 0.0088]), 0.00021, 4)
	for i in 3: k.ball(c + Vector3(0, -0.0024 * (i + 1), 0), Vector3.ONE * 0.00026, 8, 4)
const GLASS_SH := "shader_type spatial;\nrender_mode unshaded, blend_mix, cull_back, depth_draw_never, fog_disabled, shadows_disabled;\nvarying vec3 vl;\nvoid vertex() { vl = VERTEX; }\nvoid fragment() { vec2 q = abs(vec2(vl.x / 0.0400, (vl.y - 0.205) / 0.0300)); float e = smoothstep(0.90, 1.0, max(q.x, q.y)); ALBEDO = mix(vec3(0.16, 0.24, 0.26), vec3(0.55, 0.66, 0.70), e); ALPHA = 0.07 + 0.25 * e; }"
const SIGN_SH := "shader_type spatial;\nrender_mode unshaded, blend_mix, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;\nuniform float k = 1.0;\nvoid fragment() { ALBEDO = vec3(1.0, 0.20, 0.03); ALPHA = 0.95 * k; }"
static func _see(code: String) -> ShaderMaterial:
	var sh := Shader.new(); sh.code = code; var m := ShaderMaterial.new(); m.shader = sh; return m

## the back plate, its buffer, the frame of the two spade grips
static func _grips(k: ArtKit) -> void:
	k.paint(C_PARK2, 0.5, 0.42, STEEL)
	_side(k, [[0.438, -0.016], [0.452, -0.016], [0.456, -0.008], [0.456, 0.102], [0.452, 0.110], [0.438, 0.110]], 0.076, 0.0022)
	M4Art.bore(k, 0.500, [[0.0165, 0.0], [0.0200, 0.004], [0.0200, 0.046]], 24, HB - 0.010); k.paint(C_HOLE, 0.1, 0.9, PLAIN); _box(k, Vector3(0, HB - 0.010, 0.5002), Vector3(0.022, 0.0026, 0.0012), 0.0004)
	k.paint(C_PARK, 0.45, 0.46, STEEL)
	for y: float in [-0.004, 0.124]:   # the frame's two arms on each side, back and out from the plate
		for sx: float in [-1.0, 1.0]: k.tube(ArtKit.spline([Vector3(sx * 0.022, clampf(y, 0.012, 0.096), 0.452), Vector3(sx * 0.040, lerpf(clampf(y, 0.012, 0.096), y, 0.6), 0.478), Vector3(sx * H_GRIP.x, y, H_GRIP.z)], 5), 0.0062, 10)
	for sx: float in [-1.0, 1.0]:
		k.paint(C_PARK2, 0.5, 0.4, STEEL)
		for y: float in [-0.012, 0.118]: k.at(Vector3(sx * H_GRIP.x, y, H_GRIP.z)); k.cyl(0.0118, 0.0118, 0.014, 14); k.pop()
		k.paint(C_GRIP, 0.0, 0.62, RUBBER)
		k.at(Vector3(sx * H_GRIP.x, 0.002, H_GRIP.z)); var prof := PackedVector2Array()   # (the grip: swelled in its middle, ringed)
		for i in 25: var u := i / 24.0; prof.push_back(Vector2(H_GRIP_R - 0.0030 + 0.0034 * sin(u * PI) - (0.0008 if i % 3 == 1 else 0.0), u * 0.116))
		k.lathe(prof, 18, 0.0, TAU, true, true); k.pop()

## the butterfly between the grips your thumbs press
static func heavy_trigger(k: ArtKit) -> void:
	k.paint(C_WORN, 0.6, 0.4, STEEL)
	for sx: float in [-1.0, 1.0]: k.at(Vector3(sx * 0.026, 0.092, 0.480), Vector3(0.25, sx * -0.34, sx * 0.16)); _box(k, Vector3.ZERO, Vector3(0.034, 0.024, 0.0046), 0.0018); k.pop()
	_box(k, Vector3(0, 0.086, 0.472), Vector3(0.016, 0.020, 0.026), 0.0020)

## the cover over the feed (it lifts on its hinge): domed, ribbed, its catch at its back
static func heavy_cover(k: ArtKit) -> void:
	k.paint(C_PARK, 0.45, 0.46, STEEL)
	var sec := PackedVector2Array([Vector2(-0.0375, 0.0), Vector2(0.0375, 0.0), Vector2(0.0375, 0.016), Vector2(0.0300, 0.0240), Vector2(0.0140, 0.0275), Vector2(-0.0140, 0.0275), Vector2(-0.0300, 0.0240), Vector2(-0.0375, 0.016)])
	k.at(Vector3(0, 0.1165, 0.084)); k.extrude(sec, 0.368, 0.0022, 2); k.pop()
	for z: float in [-0.050, 0.160, 0.215]: _box(k, Vector3(0, 0.1435, z), Vector3(0.050, 0.0050, 0.0090), 0.0020)
	k.paint(C_PARK2, 0.5, 0.42, STEEL); _side(k, [[-0.020, 0.139], [0.112, 0.139], [0.106, 0.152], [-0.012, 0.152]], 0.030, 0.0030, 2)
	k.at(Vector3(-0.040, H_HINGE.y + 0.002, H_HINGE.z), Vector3(0, 0, -PI * 0.5)); k.cyl(0.0072, 0.0072, 0.080, 12); k.pop()
	k.paint(C_WORN, 0.6, 0.4, STEEL); _side(k, [[0.236, 0.139], [0.272, 0.139], [0.286, 0.149], [0.283, 0.153], [0.262, 0.150], [0.238, 0.150]], 0.020, 0.0018, 2)
	for sx: float in [-1.0, 1.0]:
		for z: float in [-0.070, 0.040, 0.150, 0.240]: _rivet(k, Vector3(sx * 0.0375, 0.1240, z), Vector3(sx, 0, 0), 0.0026)

## the slide on its right: pulled to bring the first round up, and jumping back with each shot
static func heavy_slide(k: ArtKit) -> void:
	k.paint(C_WORN, 0.6, 0.4, STEEL); _box(k, Vector3(0.0420, H_SLIDE.y, 0.060), Vector3(0.0066, 0.0190, 0.086), 0.0020)
	k.at(Vector3(0.044, H_SLIDE.y, H_SLIDE.z), Vector3(0, 0, -PI * 0.5)); k.cyl(0.0062, 0.0056, 0.030, 12); k.pop()
	k.paint(C_BLUED, 0.4, 0.4, STEEL); k.at(Vector3(H_SLIDE.x + 0.006, H_SLIDE.y, H_SLIDE.z), Vector3(0, 0, -PI * 0.5)); k.lathe(PackedVector2Array([Vector2(0.006, 0.0), Vector2(0.0105, 0.004), Vector2(0.0112, 0.012), Vector2(0.0112, 0.024), Vector2(0.0092, 0.031), Vector2(0.0, 0.032)]), 16); k.pop()

## the barrel (it reddens as it heats, and jumps back a little in its sleeve with each shot): its handle, its slotted hider
static func heavy_barrel(k: ArtKit) -> void:
	k.paint(C_BLUED, 0.55, 0.36, STEEL); var z0 := -0.360
	M4Art.bore(k, z0, [[0.0262, 0.0], [0.0262, 0.030], [0.0236, 0.036], [0.0232, 0.200], [0.0205, 0.420], [0.0184, 0.700], [0.0184, 0.762]], 28, HB, 0.0, 0.0, TAU, false)
	k.paint(C_PARK2, 0.5, 0.42, STEEL); M4Art.bore(k, z0 - 0.066, [[0.0282, 0.0], [0.0296, 0.002], [0.0296, 0.026], [0.0282, 0.028]], 24, HB)   # the handle's clamp...
	k.tube(ArtKit.spline([Vector3(0.012, HB + 0.024, z0 - 0.080), Vector3(0.026, HB + 0.052, z0 - 0.080), Vector3(0.036, HB + 0.066, z0 - 0.094)], 4), 0.0048, 8)
	k.paint(C_GRIP, 0.0, 0.6, RUBBER); _bar(k, Vector3(0.037, HB + 0.068, z0 - 0.086), Vector3(0.037, HB + 0.068, z0 - 0.206), 0.0118, 14)   # ...and its grip, ahead of it
	k.paint(C_PARK, 0.5, 0.42, STEEL)
	M4Art.bore(k, -1.112, [[0.0205, 0.0], [0.0246, 0.003], [0.0246, 0.022], [0.0226, 0.026]], 24, HB)
	for i in 6:   # the hider: six prongs round the dark of its bore
		var a := (i + 0.5) * TAU / 6.0; var n := Vector3(cos(a), sin(a), 0); k.toward(Vector3(0, HB, -1.186) + n * 0.0236, Vector3.FORWARD, n); k.rbox(Vector3(0.0165, 0.0064, 0.098), Vector3.ZERO, 0.0020, 1); k.pop()
	M4Art.bore(k, -1.226, [[0.0212, 0.0], [0.0276, 0.0008], [0.0276, 0.0084], [0.0260, 0.0100]], 28, HB, 0.0, 0.0, TAU, false)
	k.paint(C_HOLE, 0.0, 0.95, PLAIN); M4Art.bore(k, -1.130, [[0.0158, 0.0], [0.0158, 0.100], [0.0, 0.1005]], 20, HB, 0.0, 0.0, TAU, false)

## its cradle: the trough it sits in, the pin through it, the fork on the pintle under it (heavy_fork turns, but does not tip)
static func heavy_cradle(k: ArtKit) -> void:
	k.paint(C_OLIVE, 0.35, 0.55, ALU)
	for sx: float in [-1.0, 1.0]: _side(k, [[-0.150, -0.046], [0.200, -0.046], [0.214, -0.034], [0.214, 0.004], [0.196, 0.012], [0.120, -0.006], [-0.080, -0.006], [-0.120, 0.012], [-0.150, 0.004]], 0.0070, 0.0016, 1, sx * 0.0450)
	_box(k, Vector3(0, -0.044, 0.030), Vector3(0.090, 0.0070, 0.350), 0.0018)
	k.paint(C_WORN, 0.6, 0.4, STEEL); k.at(Vector3(0.056, 0.0, 0.0), Vector3(0, 0, PI * 0.5)); k.cyl(0.0110, 0.0110, 0.112, 16); k.pop()
	for sx: float in [-1.0, 1.0]: _bolt(k, Vector3(sx * 0.0485, -0.022, 0.182), Vector3(sx, 0, 0), 0.0082, 0.005); _bolt(k, Vector3(sx * 0.0485, -0.022, -0.126), Vector3(sx, 0, 0), 0.0082, 0.005)
	# the arm on its left, and the shelf the can stands on
	k.paint(C_OLIVE2, 0.4, 0.55, ALU)
	for z: float in [-0.050, 0.106]: k.tube(ArtKit.spline([Vector3(-0.046, -0.030, z), Vector3(-0.080, -0.060, z), Vector3(-0.100, H_CAN.y - 0.008, z), Vector3(-0.220, H_CAN.y - 0.010, z)], 4), 0.0060, 8)
	_box(k, Vector3(H_CAN.x, H_CAN.y - 0.003, H_CAN.z), Vector3(0.130, 0.0040, 0.306), 0.0012); _box(k, Vector3(H_CAN.x - 0.064, H_CAN.y + 0.022, H_CAN.z), Vector3(0.0036, 0.052, 0.306), 0.0012)
	for sz: float in [-1.0, 1.0]: _box(k, Vector3(H_CAN.x, H_CAN.y + 0.016, H_CAN.z + sz * 0.152), Vector3(0.130, 0.040, 0.0036), 0.0012)
## the fork under the cradle (it turns with the gun, but does not tip): round the pin, down into the post's head
static func heavy_fork(k: ArtKit) -> void:
	k.paint(C_PARK, 0.5, 0.48, STEEL)
	for sx: float in [-1.0, 1.0]: _side(k, [[-0.026, -0.115], [0.026, -0.115], [0.026, -0.020], [0.018, 0.014], [0.0, 0.022], [-0.018, 0.014], [-0.026, -0.020]], 0.0100, 0.0022, 2, sx * 0.0570); _bolt(k, Vector3(sx * 0.0620, 0.0, 0.0), Vector3(sx, 0, 0), 0.0130, 0.008)
	_box(k, Vector3(0, -0.108, 0), Vector3(0.124, 0.018, 0.054), 0.0036); k.at(Vector3(0, -0.200, 0)); k.lathe(PackedVector2Array([Vector2(0.030, 0.0), Vector2(0.030, 0.030), Vector2(0.026, 0.040), Vector2(0.026, 0.086)]), 20, 0.0, TAU, true, true); k.pop()

## the armour before you: a plate either side of the gun, bent back at its edges, a lower one under it, all of it under your
## line of sight; olive paint, bolted
static func heavy_shield(k: ArtKit) -> void:
	k.paint(C_OLIVE, 0.4, 0.5, ALU); var z := -0.215; var t := 0.0075; var lean := Basis(Vector3.RIGHT, -0.10)
	for sx: float in [-1.0, 1.0]:
		var q := PackedVector2Array(); var w := PackedVector2Array()
		for v: Vector2 in [Vector2(0.066, -0.360), Vector2(0.300, -0.360), Vector2(0.330, -0.325), Vector2(0.330, 0.010), Vector2(0.300, 0.045), Vector2(0.170, 0.045), Vector2(0.120, 0.000), Vector2(0.066, 0.000)]: q.push_back(Vector2(v.x * sx, v.y))
		for v: Vector2 in [Vector2(0.0, -0.320), Vector2(0.130, -0.270), Vector2(0.130, -0.030), Vector2(0.0, 0.006)]: w.push_back(Vector2(v.x * sx, v.y))
		k.push(Transform3D(lean, Vector3(0, 0, z))); k.extrude(q, t, 0.0016, 1); k.pop()
		k.at(Vector3(sx * 0.326, 0, z + 0.001), Vector3(-0.10, sx * -0.62, 0)); k.extrude(w, t, 0.0016, 1); k.pop()   # (its wing, bent back)
		k.paint(C_OLIVE2, 0.4, 0.55, ALU); k.push(Transform3D(lean, Vector3(0, 0, z)))   # (a rib down its back, its rim)
		_box(k, Vector3(sx * 0.200, -0.170, 0.0070), Vector3(0.026, 0.330, 0.0070), 0.0020); _box(k, Vector3(sx * 0.234, 0.0410, 0.0060), Vector3(0.120, 0.0080, 0.0080), 0.0020); k.pop()
		k.paint(C_PARK, 0.5, 0.5, STEEL)
		for y: float in [-0.310, -0.170, -0.030]:
			for x: float in [0.096, 0.300]: _bolt(k, lean * Vector3(sx * x, y, 0.0040) + Vector3(0, 0, z), Vector3.BACK, 0.0085, 0.006)
		k.tube(PackedVector3Array([Vector3(sx * 0.112, -0.120, z + 0.012), Vector3(sx * 0.048, -0.036, -0.070)]), 0.0080, 8); k.tube(PackedVector3Array([Vector3(sx * 0.112, -0.020, z + 0.010), Vector3(sx * 0.050, -0.012, 0.040)]), 0.0070, 8)   # (its stays to the cradle)
		k.paint(C_OLIVE, 0.4, 0.5, ALU)
	k.push(Transform3D(lean, Vector3(0, 0, z))); k.extrude(PackedVector2Array([Vector2(-0.068, -0.360), Vector2(0.068, -0.360), Vector2(0.068, -0.085), Vector2(-0.068, -0.085)]), t, 0.0016, 1); k.pop()

## what the wall's guns stand on: a steel post H tall on a bolted foot, gussets round it; its head round the pintle
static func heavy_post(k: ArtKit, H: float) -> void:
	k.paint(C_OLIVE2, 0.45, 0.55, ALU); k.cyl(0.052, 0.052, H - 0.150, 20)
	k.at(Vector3(0, H - 0.250, 0)); k.lathe(PackedVector2Array([Vector2(0.052, 0.0), Vector2(0.066, 0.012), Vector2(0.066, 0.050), Vector2(0.046, 0.066), Vector2(0.046, 0.108)]), 20, 0.0, TAU, true, true); k.pop()
	k.at(Vector3(0, 0, 0)); k.lathe(PackedVector2Array([Vector2(0.230, 0.0), Vector2(0.230, 0.018), Vector2(0.060, 0.020)]), 24, 0.0, TAU, false, true); k.pop()
	for i in 4: k.at(Vector3.ZERO, Vector3(0, PI * 0.25 + i * PI * 0.5, 0)); k.extrude(PackedVector2Array([Vector2(0.048, 0.016), Vector2(0.205, 0.016), Vector2(0.205, 0.034), Vector2(0.060, 0.230), Vector2(0.048, 0.230)]), 0.011, 0.002, 1); k.pop()
	k.paint(C_WORN, 0.6, 0.45, STEEL)
	for i in 8: var a := (i + 0.5) * TAU / 8.0; _bolt(k, Vector3(cos(a) * 0.200, 0.018, sin(a) * 0.200), Vector3.UP, 0.0130, 0.012)
	k.tube(PackedVector3Array([Vector3(0.060, H - 0.215, 0), Vector3(0.112, H - 0.215, 0)]), 0.0075, 8); k.ball(Vector3(0.120, H - 0.215, 0), Vector3.ONE * 0.0150, 10, 6)   # (the clamp's lever)

# ---------------- two of them in one cradle ----------------
const TWIN_X := 0.128             # each gun this far from the middle
const T_GRIP := Vector3(0.112, 0.030, 0.620)
const T_EYE := Vector3(0, 0.215, 0.90)
## the frame the two lie in, its two handles with a lever each, the cartwheel sight's stalk
static func twin_frame(k: ArtKit) -> void:
	k.paint(C_OLIVE, 0.35, 0.55, ALU)
	for z: float in [-0.130, 0.190]: _box(k, Vector3(0, -0.052, z), Vector3(TWIN_X * 2.0 + 0.130, 0.026, 0.036), 0.0040)
	for sx: float in [-1.0, 1.0]: _side(k, [[-0.200, -0.066], [0.420, -0.066], [0.440, -0.050], [0.440, -0.030], [-0.200, -0.030]], 0.0140, 0.0030, 1, sx * (TWIN_X + 0.062))
	k.paint(C_WORN, 0.6, 0.4, STEEL); k.at(Vector3(0.245, 0.0, 0.0), Vector3(0, 0, PI * 0.5)); k.cyl(0.0130, 0.0130, 0.490, 16); k.pop()
	k.paint(C_PARK, 0.5, 0.45, STEEL)
	k.tube(ArtKit.spline([Vector3(-0.190, -0.046, 0.420), Vector3(-0.182, -0.044, 0.540), Vector3(-0.130, -0.042, 0.606), Vector3(0.0, -0.040, 0.616), Vector3(0.130, -0.042, 0.606), Vector3(0.182, -0.044, 0.540), Vector3(0.190, -0.046, 0.420)], 6), 0.0110, 12)
	for sx: float in [-1.0, 1.0]:
		k.paint(C_PARK, 0.5, 0.45, STEEL); _bar(k, Vector3(sx * T_GRIP.x, -0.042, T_GRIP.z - 0.006), Vector3(sx * T_GRIP.x, 0.104, T_GRIP.z), 0.0082, 12)
		k.paint(C_GRIP, 0.0, 0.62, RUBBER); k.at(Vector3(sx * T_GRIP.x, -0.026, T_GRIP.z - 0.004)); var prof := PackedVector2Array()
		for i in 25: var u := i / 24.0; prof.push_back(Vector2(H_GRIP_R - 0.0026 + 0.0030 * sin(u * PI) - (0.0008 if i % 3 == 1 else 0.0), u * 0.116))
		k.lathe(prof, 18, 0.0, TAU, true, true); k.pop()
	# the sight between them: a ring and an inner ring on a stalk ahead, a bead behind
	k.paint(C_BLUED, 0.5, 0.4, STEEL); var c := Vector3(0, T_EYE.y, -0.220)
	_bar(k, Vector3(0, -0.040, c.z), Vector3(0, c.y - 0.100, c.z), 0.0070, 10); k.at(c, Vector3(PI * 0.5, 0, 0)); k.torus(0.100, 0.0032, 40, 6); k.torus(0.050, 0.0022, 30, 6); k.torus(0.0100, 0.0018, 16, 5); k.pop()
	for i in 4: var a := i * PI * 0.5; var n := Vector3(cos(a), sin(a), 0); _bar(k, c + n * 0.0100, c + n * 0.100, 0.0017, 6)
	_bar(k, Vector3(0, -0.040, 0.190), Vector3(0, T_EYE.y - 0.014, 0.190), 0.0060, 10); k.paint(Color("d8d4c4"), 0.0, 0.5, MARK); k.ball(Vector3(0, T_EYE.y - 0.010, 0.190), Vector3.ONE * 0.0056, 10, 6)
## the fork and turntable under it, down to its ring on the ground H below (the ring itself stands still: twin_ring)
static func twin_fork(k: ArtKit) -> void:
	k.paint(C_PARK, 0.5, 0.48, STEEL)
	for sx: float in [-1.0, 1.0]:
		_side(k, [[-0.050, -0.330], [0.050, -0.330], [0.040, -0.060], [0.026, 0.016], [0.0, 0.028], [-0.026, 0.016], [-0.040, -0.060]], 0.0160, 0.0030, 2, sx * 0.236); _bolt(k, Vector3(sx * 0.244, 0.0, 0.0), Vector3(sx, 0, 0), 0.0170, 0.010)
	_box(k, Vector3(0, -0.330, 0), Vector3(0.500, 0.050, 0.110), 0.0060)
static func twin_ring(k: ArtKit, H: float) -> void:
	k.paint(C_OLIVE2, 0.45, 0.55, ALU); k.at(Vector3.ZERO); k.lathe(PackedVector2Array([Vector2(0.130, 0.10), Vector2(0.100, 0.20), Vector2(0.086, H - 0.420), Vector2(0.120, H - 0.380), Vector2(0.120, H - 0.352)]), 24, 0.0, TAU, true, true); k.pop()
	for i in 3:   # three legs out to their pads
		k.at(Vector3.ZERO, Vector3(0, i * TAU / 3.0 + PI * 0.5, 0)); RampartArt.ibeam(k, Vector3(0.08, 0.36, 0), Vector3(0.78, 0.07, 0), 0.090, 0.070); _box(k, Vector3(0.80, 0.030, 0), Vector3(0.200, 0.060, 0.200), 0.010)
		k.paint(C_WORN, 0.6, 0.45, STEEL); k.at(Vector3(0.80, 0.0, 0)); k.cyl(0.0140, 0.0140, 0.150, 10); k.pop(); k.paint(C_OLIVE2, 0.45, 0.55, ALU); k.pop()

# ---------------- the gun you lie behind ----------------
static func light_body(k: ArtKit) -> void:
	k.paint(C_PARK, 0.45, 0.46, STEEL)   # its receiver: a pressed box, a rib along each side
	_side(k, [[0.425, -0.012], [0.800, -0.012], [0.815, 0.004], [0.815, 0.070], [0.800, 0.086], [0.425, 0.086]], 0.052, 0.0030, 2)
	for sx: float in [-1.0, 1.0]:
		_side(k, [[0.450, 0.014], [0.790, 0.014], [0.796, 0.020], [0.796, 0.028], [0.790, 0.034], [0.450, 0.034], [0.444, 0.028], [0.444, 0.020]], 0.0040, 0.0014, 2, sx * 0.0268)
		for z: float in [0.440, 0.470, 0.640, 0.700, 0.780]: _rivet(k, Vector3(sx * 0.0262, 0.0040, z), Vector3(sx, 0, 0), 0.0030)
		for z: float in [0.690, 0.735, 0.785]: _rivet(k, Vector3(sx * 0.0262, 0.0620, z), Vector3(sx, 0, 0), 0.0030)
	# the feed's block and the tray out to the left
	k.paint(C_PARK2, 0.5, 0.42, STEEL); _box(k, Vector3(0, 0.0800, P_FEED_Z), Vector3(0.076, 0.0220, 0.094), 0.0022); k.at(Vector3(-0.050, 0.080, P_FEED_Z), Vector3(0, 0, 0.42)); _box(k, Vector3.ZERO, Vector3(0.034, 0.0030, 0.086), 0.0008); k.pop()
	# the barrel's sleeve: square-shouldered, long slots down it, the barrel in it seen through them
	k.paint(C_PARK, 0.45, 0.46, STEEL)
	M4Art.bore(k, 0.436, [[0.0300, 0.0], [0.0300, 0.030], [0.0272, 0.036], [0.0272, 0.560], [0.0290, 0.564], [0.0290, 0.590]], 28, PB)
	k.paint(C_HOLE, 0.1, 0.9, PLAIN)
	for r in 8:
		for a in 6:
			var an := (a + 0.5) * TAU / 6.0; var n := Vector3(cos(an), sin(an), 0); k.toward(Vector3(0, PB, 0.352 - r * 0.058) + n * 0.0268, Vector3.FORWARD, n); var ov := PackedVector2Array()
			for j in 16: var t := TAU * j / 16.0; ov.push_back(Vector2(cos(t) * 0.0074, sin(t) * 0.0074 + (0.0125 if sin(t) > 0.0 else -0.0125)))
			k.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3.ZERO)); k.extrude(ov, 0.0016, 0.0003, 1); k.pop(); k.pop()
	# the front sight on its hinge, the rear leaf on the cover's root
	k.paint(C_BLUED, 0.55, 0.4, STEEL); _box(k, Vector3(0, PB + 0.032, -0.118), Vector3(0.022, 0.012, 0.030), 0.002)
	for sx: float in [-1.0, 1.0]: _side(k, [[-0.130, PB + 0.036], [-0.106, PB + 0.036], [-0.110, P_SIGHT + 0.004], [-0.124, P_SIGHT + 0.004]], 0.0020, 0.0006, 1, sx * 0.0094)
	_side(k, [[-0.122, PB + 0.036], [-0.113, PB + 0.036], [-0.1155, P_SIGHT], [-0.1195, P_SIGHT]], 0.0020, 0.0004)
	_box(k, Vector3(0, 0.0920, 0.700), Vector3(0.040, 0.0100, 0.050), 0.0020)
	_box(k, Vector3(0, 0.1040, 0.690), Vector3(0.024, 0.0180, 0.0040), 0.0008); k.at(Vector3(0, P_SIGHT, 0.690), Vector3(PI * 0.5, 0, 0)); k.torus(0.0122, 0.0016, 32, 6); k.pop()   # (a wide ring to look through: the horde stays in sight round it)
	# the pistol grip, the guard and the trigger's housing
	k.paint(C_PARK2, 0.45, 0.45, STEEL); _side(k, [[0.640, -0.026], [0.780, -0.026], [0.792, -0.010], [0.640, -0.010]], 0.036, 0.0024, 2)
	k.tube(ArtKit.spline([Vector3(0, -0.024, 0.652), Vector3(0, -0.056, 0.656), Vector3(0, -0.066, 0.674), Vector3(0, -0.066, 0.706), Vector3(0, -0.054, 0.722)], 5), 0.0032, 8)
	k.paint(C_WORN, 0.6, 0.4, STEEL); k.tube(ArtKit.spline([Vector3(0, -0.026, 0.690), Vector3(0, -0.040, 0.686), Vector3(0, -0.054, 0.680)], 4), 0.0030, 8)
	k.paint(M4Art.C_POLY2, 0.0, 0.62, POLY); _side(k, [[0.712, -0.024], [0.772, -0.024], [0.776, -0.040], [0.784, -0.080], [0.798, -0.122], [0.790, -0.132], [0.752, -0.134], [0.744, -0.126], [0.734, -0.086], [0.720, -0.052]], 0.031, 0.0075, 3)
	# the stock: its throat, its body, the fish-tail with its ribbed plate
	_side(k, [[0.812, 0.006], [0.846, 0.008], [0.880, 0.000], [1.020, -0.062], [1.052, -0.074], [1.060, -0.062], [1.060, 0.050], [1.050, 0.060], [0.930, 0.066], [0.860, 0.074], [0.812, 0.076]], 0.040, 0.0120, 3)
	k.paint(M4Art.C_RUBBER, 0.0, 0.85, RUBBER); _side(k, [[1.058, -0.072], [1.072, -0.066], [1.072, 0.046], [1.058, 0.056]], 0.042, 0.0050, 2)
	for i in 7: _box(k, Vector3(0, -0.052 + i * 0.0150, 1.0725), Vector3(0.032, 0.0040, 0.0030), 0.0010)
	k.paint(C_WORN, 0.6, 0.4, STEEL); k.at(Vector3(-0.0215, 0.020, 0.960), Vector3(0, 0, PI * 0.5)); k.torus(0.0090, 0.0018, 16, 6); k.pop()

static func light_cover(k: ArtKit) -> void:
	k.paint(C_PARK, 0.45, 0.46, STEEL)
	var sec := PackedVector2Array([Vector2(-0.0300, 0.0), Vector2(0.0300, 0.0), Vector2(0.0300, 0.012), Vector2(0.0240, 0.0190), Vector2(-0.0240, 0.0190), Vector2(-0.0300, 0.012)])
	k.at(Vector3(0, 0.0890, 0.552)); k.extrude(sec, 0.226, 0.0026, 2); k.pop()
	for i in 6: _box(k, Vector3(0, 0.1080, 0.470 + i * 0.030), Vector3(0.036, 0.0036, 0.0090), 0.0016)
	k.paint(C_PARK2, 0.5, 0.42, STEEL); k.at(Vector3(-0.034, P_HINGE.y, P_HINGE.z), Vector3(0, 0, -PI * 0.5)); k.cyl(0.0064, 0.0064, 0.068, 12); k.pop()
	k.paint(C_WORN, 0.6, 0.4, STEEL); _side(k, [[0.646, 0.092], [0.672, 0.092], [0.676, 0.102], [0.664, 0.107], [0.646, 0.105]], 0.034, 0.0020, 2)
static func light_slide(k: ArtKit) -> void:
	k.paint(C_WORN, 0.6, 0.4, STEEL); _box(k, Vector3(0.0318, P_SLIDE.y, 0.556), Vector3(0.0090, 0.0110, 0.036), 0.0020)
	k.at(Vector3(0.034, P_SLIDE.y, P_SLIDE.z), Vector3(0, 0, -PI * 0.5)); k.lathe(PackedVector2Array([Vector2(0.0050, 0.0), Vector2(0.0050, 0.012), Vector2(0.0082, 0.018), Vector2(0.0082, 0.034), Vector2(0.0, 0.037)]), 14); k.pop()
static func light_barrel(k: ArtKit) -> void:
	k.paint(C_BLUED, 0.55, 0.36, STEEL); M4Art.bore(k, -0.140, [[0.0124, 0.0], [0.0124, 0.030]], 20, PB, 0.0, 0.0, TAU, false)
	k.paint(C_PARK2, 0.5, 0.4, STEEL); M4Art.bore(k, -0.152, [[0.0180, 0.0], [0.0216, 0.004], [0.0216, 0.030], [0.0184, 0.036], [0.0196, 0.050], [0.0262, 0.092], [0.0240, 0.093]], 28, PB, 0.0, 0.0, TAU, false)
	k.paint(C_HOLE, 0.0, 0.95, PLAIN); M4Art.bore(k, -0.150, [[0.0100, 0.0], [0.0100, 0.052], [0.0238, 0.0935]], 20, PB, 0.0, 0.0, TAU, false); M4Art.bore(k, -0.196, [[0.0110, 0.0], [0.0, 0.0002]], 16, PB, 0.0, 0.0, TAU, false)
## its bipod: the collar on the sleeve that turns on the two legs, which stand still (light_legs)
static func light_collar(k: ArtKit) -> void:
	k.paint(C_PARK2, 0.5, 0.42, STEEL); M4Art.bore(k, 0.020, [[0.0300, 0.0], [0.0318, 0.002], [0.0318, 0.038], [0.0300, 0.040]], 28, PB); _box(k, Vector3(0, 0.010, 0), Vector3(0.036, 0.034, 0.034), 0.0040)
static func light_legs(k: ArtKit) -> void:
	k.paint(C_PARK2, 0.5, 0.42, STEEL); k.at(Vector3(0, -0.020, 0)); k.cyl(0.0190, 0.0190, 0.026, 16); k.pop()
	for sx: float in [-1.0, 1.0]:
		var a := Vector3(sx * 0.014, -0.006, 0.0); var b := Vector3(sx * 0.158, -P_FOOT + 0.012, -0.040); k.paint(C_PARK, 0.5, 0.42, STEEL); _bar(k, a, a.lerp(b, 0.62), 0.0088, 12); k.paint(C_WORN, 0.6, 0.4, STEEL); _bar(k, a.lerp(b, 0.58), b, 0.0062, 10)
		k.paint(C_PARK2, 0.5, 0.42, STEEL); var u := (b - a).normalized(); _bar(k, a.lerp(b, 0.56), a.lerp(b, 0.62), 0.0108, 12); _disc(k, b + Vector3(0, -0.012, 0), Vector3.UP, 0.0220, 0.006, 14); k.toward(b, u); k.pop()

# ---------------- their belts ----------------
## where the round u places back from the feed lies (0: about to go in; as the belt runs on each comes down one). The belt
## goes out over the tray's lip, hangs down and into the can
static func belt_at(kind: String, u: float) -> Transform3D:
	var P: PackedVector3Array = _path(kind); var step: float = H_PITCH if kind != "light" else P_PITCH; var s := maxf(u, 0.0) * step; var i := 0
	while i < P.size() - 2 and s > P[i].distance_to(P[i + 1]): s -= P[i].distance_to(P[i + 1]); i += 1
	var a := P[i]; var b := P[i + 1]; var d := (a - b).normalized(); var p := a - d * s
	return Transform3D(Basis(Vector3(0, 0, 1), atan2(d.y, d.x)), p)
static var _paths := {}
static func _path(kind: String) -> PackedVector3Array:
	if not _paths.has(kind):
		_paths[kind] = ArtKit.spline([Vector3(0.004, 0.121, H_FEED_Z), Vector3(-0.036, 0.120, H_FEED_Z), Vector3(-0.078, 0.111, H_FEED_Z), Vector3(-0.118, 0.080, H_FEED_Z), Vector3(-0.142, 0.030, H_FEED_Z), Vector3(-0.158, -0.020, H_FEED_Z), Vector3(-0.166, -0.070, H_FEED_Z)], 8) if kind != "light" \
			else ArtKit.spline([Vector3(0.004, 0.096, P_FEED_Z), Vector3(-0.030, 0.094, P_FEED_Z), Vector3(-0.066, 0.080, P_FEED_Z), Vector3(-0.112, 0.020, P_FEED_Z), Vector3(-0.160, -0.052, P_FEED_Z), Vector3(-0.220, -0.092, P_FEED_Z), Vector3(-0.276, -0.112, P_FEED_Z), Vector3(-0.300, -0.158, P_FEED_Z)], 8)
	return _paths[kind]
static func belt_n(kind: String) -> int: return 10 if kind != "light" else 30
static func belt_mesh(k: ArtKit, kind: String) -> void:
	for i in belt_n(kind):
		k.push(belt_at(kind, i))
		if kind == "light": light_round(k)
		else: heavy_round(k)
		k.pop()

# ---------------- your hands on them ----------------
## a fist round an upright grip (its axis the frame's y, r round, at the origin): your right hand's (side -1: your left's), its
## back out to the side, its fingers round the front and in, its thumb in over the middle onto the butterfly; in LaserArt's
## gloves. Its forearm is arm()'s
static func fist(k: ArtKit, side: float, thumb := true) -> void:
	k.push(Transform3D(Basis.from_scale(Vector3(side, 1, 1)), Vector3.ZERO)); k.paint(LaserArt.C_GLOVE, 0.0, 0.85, LaserArt.GLOVE)
	CapArt._band(k, [[Vector3(0.0225, 0.004, -0.016), 0.020, 0.074], [Vector3(0.0262, 0.004, 0.002), 0.025, 0.083], [Vector3(0.0250, 0.004, 0.019), 0.027, 0.088], [Vector3(0.0165, 0.005, 0.0325), 0.027, 0.088], [Vector3(0.0020, 0.008, 0.0375), 0.025, 0.080], [Vector3(-0.0105, 0.012, 0.0325), 0.021, 0.060]], Vector3.UP)
	k.paint(LaserArt.C_PAD, 0.0, 0.6, LaserArt.GLOVE); k.toward(Vector3(0.0385, 0.008, 0.002), Vector3.UP, Vector3.RIGHT); k.rbox(Vector3(0.032, 0.006, 0.058), Vector3.ZERO, 0.0028, 2); k.pop()
	for q: Array in [[0.0330, 0.98], [0.0140, 1.0], [-0.0050, 0.97], [-0.0225, 0.86]]:
		var y: float = q[0]; var s: float = q[1]; var rs: Array = []
		for r: float in [0.0100, 0.0098, 0.0095, 0.0092, 0.0088, 0.0082]: rs.push_back(r * s)
		LaserArt._finger(k, [Vector3(0.0265, y, -0.008), Vector3(0.0235, y, -0.0240), Vector3(0.0075, y, -0.0305), Vector3(-0.0110, y, -0.0275), Vector3(-0.0235, y, -0.0140), Vector3(-0.0245, y, 0.0040)], rs, Vector3(0.0, y, 0.0))
	if thumb: LaserArt._finger(k, [Vector3(-0.0040, 0.030, 0.0360), Vector3(-0.0180, 0.038, 0.0260), Vector3(-0.0330, 0.040, 0.0080), Vector3(-0.0440, 0.038, -0.0110)], [0.0130, 0.0122, 0.0112, 0.0100], Vector3(-0.030, 0.020, 0.0))
	else: LaserArt._finger(k, [Vector3(-0.0040, 0.026, 0.0360), Vector3(-0.0190, 0.030, 0.0240), Vector3(-0.0280, 0.032, 0.0040), Vector3(-0.0270, 0.032, -0.0160)], [0.0130, 0.0122, 0.0112, 0.0100], Vector3(0.0, 0.030, 0.0))
	k.pop()
## a forearm back from the wrist (the origin) along +z, longer than one is, so that its end is never in your sight: the glove's cuff, its strap, your camouflaged sleeve
static func arm(k: ArtKit) -> void:
	LaserArt._arm(k, [Vector3(0, 0, -0.012), Vector3(0, 0, 0.030), Vector3(0, 0, 0.062)], [Vector3(0, 0, 0.060), Vector3(0, 0, 0.088)], [Vector3(0, 0, 0.092), Vector3(0, -0.004, 0.300), Vector3(0, 0.0, 0.900)], Vector3(0.0, 1.0, 0.0))
## a hand reaching: flat, its fingers a little bent, the palm down, forward along -z from its wrist (the origin): on a cover, a belt, a can
static func reach(k: ArtKit, side: float) -> void:
	k.push(Transform3D(Basis.from_scale(Vector3(side, 1, 1)), Vector3.ZERO)); k.paint(LaserArt.C_GLOVE, 0.0, 0.85, LaserArt.GLOVE)
	CapArt._band(k, [[Vector3(0, 0, 0.010), 0.030, 0.056], [Vector3(0, 0.002, -0.020), 0.030, 0.074], [Vector3(0, 0.004, -0.052), 0.028, 0.084], [Vector3(0, 0.002, -0.080), 0.024, 0.084]], Vector3.RIGHT)
	k.paint(LaserArt.C_PAD, 0.0, 0.6, LaserArt.GLOVE); k.rbox(Vector3(0.058, 0.006, 0.030), Vector3(0, 0.0190, -0.062), 0.0028, 2)
	for i in 4:
		var x := -0.030 + i * 0.0200; var s: float = [0.90, 1.0, 1.02, 0.84][i]
		LaserArt._finger(k, [Vector3(x, 0.004, -0.076), Vector3(x * 1.06, 0.002, -0.076 - 0.034 * s), Vector3(x * 1.08, -0.012, -0.076 - 0.058 * s), Vector3(x * 1.08, -0.030, -0.076 - 0.072 * s)], [0.0100 * s, 0.0096 * s, 0.0091 * s, 0.0080 * s], Vector3(x, -0.034, -0.090))
	LaserArt._finger(k, [Vector3(-0.036, -0.004, -0.020), Vector3(-0.052, -0.010, -0.044), Vector3(-0.052, -0.020, -0.070), Vector3(-0.044, -0.030, -0.090)], [0.0130, 0.0120, 0.0112, 0.0098], Vector3(-0.020, -0.030, -0.060))
	k.pop()
static func hand_mat() -> ShaderMaterial:
	if _hand_mat == null: _hand_mat = LaserArt.mat()
	return _hand_mat

# ---------------- put together ----------------
## a gun on its mount, as the fight, 3인칭 and a picture show it. root: at the pin; fork: turned to where it points (the
## yaw); tip: the gun itself (the pitch, its kick); g: each gun's own frame in it (two for the twin, the right one mirrored,
## fed from its right)
class Rig:
	var kind := ""; var H := 1.0
	var root: Node3D; var fork: Node3D; var tip: Node3D; var g: Array[Node3D] = []
	var covers: Array[Node3D] = []; var slides: Array[Node3D] = []; var barrels: Array[Node3D] = []; var cans: Array[Node3D] = []; var belts: Array[Node3D] = []
	var rounds: Array = []            # each gun's rounds seen one by one while you are at it (else its belt is one mesh)
	var cases: Array = []; var case_age := PackedFloat32Array(); var case_r := PackedFloat32Array(); var case_next := 0
	var hands: Array[Node3D] = []     # your right fist, its arm, your left fist, its arm, your left hand working, your right pulling
	var fine: Array[Node3D] = []; var still: Array[MeshInstance3D] = []   # its parts one by one, for when you are at it; the whole of it in one mesh for when you are not (and a plain one from afar)
	var trig: Node3D = null; var sign: MeshInstance3D = null; var mats: Array[ShaderMaterial] = []; var flash: Array[MuzzleFlash] = []
	var shots := 0; var side := 0     # the shots answered so far; which of the two fired last
	var jr := Vector3.ZERO; var jp := Vector3.ZERO; var climb := 0.0; var heat := -1.0; var manned := false

const CASES := 14
const KINDS := ["heavy", "twin", "light"]
static func _mi(r: Rig, parent: Node3D, key: String, maker: Callable, m: Material = null, shade := false) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); mi.name = key; mi.mesh = M4Art.built("mg_" + key, maker); mi.material_override = m if m != null else M4Art.parts_mat()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; parent.add_child(mi)
	if shade: MoonShadow.caster(mi)
	return mi

## a gun's whole tipping part in one mesh (a gun nobody is at costs one draw), and the plain shape of it from afar
static func _still(k: ArtKit, kind: String, shield: bool) -> void:
	match kind:
		"heavy":
			heavy_cradle(k); heavy_body(k); heavy_trigger(k); _moving(k, kind)
			if shield: heavy_shield(k)
		"twin":
			twin_frame(k)
			for sx: float in [-1.0, 1.0]: k.push(Transform3D(Basis.from_scale(Vector3(-sx, 1, 1)), Vector3(sx * TWIN_X, 0, 0))); twin_body(k); twin_shelf(k); _moving(k, kind); k.pop()
		"light": light_collar(k); light_body(k); _moving(k, kind)
static func _moving(k: ArtKit, kind: String) -> void:
	if kind == "light": light_barrel(k); light_cover(k); light_slide(k); belt_mesh(k, "light"); return
	heavy_barrel(k); heavy_cover(k); heavy_slide(k); belt_mesh(k, "heavy"); k.at(H_CAN); can(k, H_CAN_S); k.pop()
static func _far(k: ArtKit, kind: String, shield: bool) -> void:
	if kind == "light":
		k.paint(C_PARK, 0.45, 0.46, STEEL); _box(k, Vector3(0, 0.044, 0.620), Vector3(0.054, 0.110, 0.390)); _box(k, Vector3(0, 0.005, 0.940), Vector3(0.040, 0.090, 0.250)); _bar(k, Vector3(0, PB, 0.436), Vector3(0, PB, P_MUZ), 0.0270, 6); _box(k, Vector3(0, -0.075, 0.760), Vector3(0.030, 0.110, 0.045))
		k.paint(C_BRASS, 0.9, 0.3, PLAIN); _bar(k, Vector3(-0.04, 0.09, P_FEED_Z), Vector3(-0.29, -0.13, P_FEED_Z), 0.030, 4); return
	if kind == "twin": k.paint(C_OLIVE, 0.35, 0.55, ALU); _box(k, Vector3(0, -0.050, 0.10), Vector3(0.380, 0.030, 0.620))
	for sx: float in ([-1.0, 1.0] if kind == "twin" else [0.0]):
		var x := sx * TWIN_X; var o := -1.0 if sx <= 0.0 else 1.0
		k.paint(C_PARK, 0.45, 0.46, STEEL); _box(k, Vector3(x, 0.056, 0.160), Vector3(0.076, 0.150, 0.600)); _bar(k, Vector3(x, HB, -0.140), Vector3(x, HB, -0.380), 0.0310, 6); _bar(k, Vector3(x, HB, -0.380), Vector3(x, HB, H_MUZ), 0.0210, 6)
		k.paint(C_OLIVE, 0.35, 0.55, ALU); _box(k, Vector3(x + o * 0.166, H_CAN.y + 0.089, H_CAN.z), H_CAN_S); k.paint(C_BRASS, 0.9, 0.3, PLAIN); _box(k, Vector3(x + o * 0.120, 0.045, H_FEED_Z), Vector3(0.060, 0.120, 0.110))
	if kind == "heavy" and shield:
		k.paint(C_OLIVE, 0.4, 0.5, ALU)
		for sx: float in [-1.0, 1.0]: _box(k, Vector3(sx * 0.200, -0.160, -0.215), Vector3(0.260, 0.400, 0.008))

const NEAR := 17.0   # (from here on the plain one)
## H: how high its pin is over the floor (the post's, the ring's; the bipod's own is P_FOOT)
static func rig(kind: String, H := 1.22, shield := true) -> Rig:
	var r := Rig.new(); r.kind = kind; r.H = H; r.root = Node3D.new(); r.root.name = "Mg_" + kind; r.fork = Node3D.new(); r.fork.name = "Turn"; r.root.add_child(r.fork); r.tip = Node3D.new(); r.tip.name = "Tip"; r.fork.add_child(r.tip)
	var foot := Node3D.new(); foot.name = "Stand"; foot.position.y = -H; r.root.add_child(foot); var hv := kind != "light"
	match kind:
		"heavy": _mi(r, foot, "h_post_%d" % roundi(H * 100.0), func(k: ArtKit) -> void: heavy_post(k, H), null, true); _mi(r, r.fork, "h_fork", heavy_fork); r.g.push_back(r.tip)
		"twin":
			_mi(r, foot, "t_ring_%d" % roundi(H * 100.0), func(k: ArtKit) -> void: twin_ring(k, H), null, true); _mi(r, r.fork, "t_fork", twin_fork, null, true)
			for sx: float in [-1.0, 1.0]: var gn := Node3D.new(); gn.position.x = sx * TWIN_X; gn.scale.x = -sx; r.tip.add_child(gn); r.g.push_back(gn)
		"light": _mi(r, r.root, "l_legs", light_legs, null, true); r.g.push_back(r.tip); var c := _mi(r, r.root, "l_can", func(k: ArtKit) -> void: can(k, P_CAN_S, 3.76), null, true); c.position = Vector3(P_CAN.x, -H, P_CAN.z); r.cans.push_back(c)
	var st := _mi(r, r.tip, "still_%s%d" % [kind, int(shield)], func(k: ArtKit) -> void: _still(k, kind, shield), null, true); st.visibility_range_end = NEAR; r.still.push_back(st)
	var fr := _mi(r, r.tip, "far_%s%d" % [kind, int(shield)], func(k: ArtKit) -> void: _far(k, kind, shield)); fr.visibility_range_begin = NEAR; r.still.push_back(fr)
	if kind == "heavy": _mi(r, r.tip, "h_glass", optic_glass, _see(GLASS_SH)).visibility_range_end = NEAR
	for gn in r.g:
		var f := MuzzleFlash.new(); f.position = Vector3(0, HB if hv else PB, H_MUZ if hv else P_MUZ); f.scale = Vector3.ONE * (2.3 if hv else 1.45); gn.add_child(f); r.flash.push_back(f)
	r.root.set_meta("shield", shield); return r
## its parts one by one: made the first time you take hold of it
static func _parts(r: Rig) -> void:
	if not r.fine.is_empty(): return
	var hv := r.kind != "light"
	match r.kind:
		"heavy":
			r.fine.push_back(_mi(r, r.tip, "h_cradle", heavy_cradle)); r.fine.push_back(_mi(r, r.tip, "h_body", heavy_body)); r.trig = _mi(r, r.tip, "h_trig", heavy_trigger); r.fine.push_back(r.trig)
			if bool(r.root.get_meta("shield")): r.fine.push_back(_mi(r, r.tip, "h_shield", heavy_shield, null, true))
			r.sign = _mi(r, r.tip, "h_sign", optic_sign, _see(SIGN_SH)); r.sign.visible = false
		"twin":
			r.fine.push_back(_mi(r, r.tip, "t_frame", twin_frame))
			for gn in r.g: r.fine.push_back(_mi(r, gn, "t_body", twin_body)); r.fine.push_back(_mi(r, gn, "t_shelf", twin_shelf))
		"light": r.fine.push_back(_mi(r, r.tip, "l_collar", light_collar)); r.fine.push_back(_mi(r, r.tip, "l_body", light_body))
	for gn in r.g:
		var hm := M4Art.mat(); r.mats.push_back(hm); r.barrels.push_back(_mi(r, gn, "h_barrel" if hv else "l_barrel", heavy_barrel if hv else light_barrel, hm, true)); r.fine.push_back(r.barrels[-1])
		r.covers.push_back(_mi(r, gn, "h_cover" if hv else "l_cover", heavy_cover if hv else light_cover)); r.fine.push_back(r.covers[-1]); r.slides.push_back(_mi(r, gn, "h_slide" if hv else "l_slide", heavy_slide if hv else light_slide)); r.fine.push_back(r.slides[-1])
		if hv: var c := _mi(r, gn, "h_can", func(k: ArtKit) -> void: can(k, H_CAN_S), null, true); c.position = H_CAN; r.cans.push_back(c); r.fine.push_back(c)
		r.belts.push_back(_mi(r, gn, "h_belt" if hv else "l_belt", func(k: ArtKit) -> void: belt_mesh(k, "heavy" if hv else "light")))
## (the twin's cans hang from a shelf on each gun's own outer side)
static func twin_shelf(k: ArtKit) -> void:
	k.paint(C_OLIVE2, 0.4, 0.55, ALU)
	for z: float in [-0.050, 0.106]: k.tube(ArtKit.spline([Vector3(-0.036, -0.036, z), Vector3(-0.080, -0.060, z), Vector3(-0.100, H_CAN.y - 0.008, z), Vector3(-0.220, H_CAN.y - 0.010, z)], 4), 0.0060, 8)
	_box(k, Vector3(H_CAN.x, H_CAN.y - 0.003, H_CAN.z), Vector3(0.130, 0.0040, 0.306), 0.0012); _box(k, Vector3(H_CAN.x - 0.064, H_CAN.y + 0.022, H_CAN.z), Vector3(0.0036, 0.052, 0.306), 0.0012)

## what is only there while you are at it: the belt's rounds one by one, the cases in the air, your hands (hands: not from behind)
static func man(r: Rig, on: bool) -> void:
	r.manned = on
	if on: _parts(r)
	if on and r.rounds.is_empty():
		for i in r.g.size():
			var a: Array[Node3D] = []; var hv := r.kind != "light"
			for j in belt_n(r.kind) + 1: a.push_back(_mi(r, r.g[i], "h_round" if hv else "l_round", heavy_round if hv else light_round))
			r.rounds.push_back(a)
		for i in CASES: var c := _mi(r, r.tip, "h_case" if r.kind != "light" else "l_case", heavy_case if r.kind != "light" else light_case); c.visible = false; r.cases.push_back(c); r.case_age.push_back(9.0); r.case_r.push_back(0.0)
		var hm := hand_mat(); var L := r.kind == "light"
		r.hands.push_back(_mi(r, r.tip, "hand_pistol" if L else "hand_r", (func(k: ArtKit) -> void: LaserArt.right_hand(k); k.at(LaserArt.INDEX_AT); LaserArt.right_index(k); k.pop()) if L else (func(k: ArtKit) -> void: fist(k, 1.0)), hm))
		r.hands.push_back(_mi(r, r.tip, "hand_arm", arm, hm)); r.hands.push_back(_mi(r, r.tip, "hand_l", func(k: ArtKit) -> void: fist(k, -1.0), hm)); r.hands.push_back(_mi(r, r.tip, "hand_arm", arm, hm))
		r.hands.push_back(_mi(r, r.tip, "hand_reach", func(k: ArtKit) -> void: reach(k, -1.0), hm)); r.hands.push_back(_mi(r, r.tip, "hand_pull", func(k: ArtKit) -> void: fist(k, 1.0, false), hm))
	_which(r)
	for i in r.rounds.size():
		for nd: Node3D in r.rounds[i]: nd.visible = on
	for h in r.hands: h.visible = false
	for c: Node3D in r.cases: c.visible = false
	if not on: r.climb = 0.0; r.jr = Vector3.ZERO; r.jp = Vector3.ZERO; pose(r, {"heat": maxf(r.heat, 0.0)})
## its parts while you are at it or its barrel still glows, else the one mesh
static func _which(r: Rig) -> void:
	var on := r.manned or r.heat > 0.02
	for n in r.fine: n.visible = on
	for n in r.still: n.visible = not on
	for n in r.belts: n.visible = on and not r.manned
	if r.sign != null and not r.manned: r.sign.visible = false

## where your two hands are on it as you hold it, in the gun's space: [their grip's middle, its axis]
static func grip(kind: String, right: bool) -> Vector3:
	match kind:
		"light": return P_GRIP if right else Vector3(-0.004, 0.030, 0.905)
		"twin": return T_GRIP * Vector3(1.0 if right else -1.0, 1, 1)
	return H_GRIP * Vector3(1.0 if right else -1.0, 1, 1)
static func muzzle(kind: String) -> Vector3: return Vector3(0, PB, P_MUZ - 0.02) if kind == "light" else Vector3(0, HB, H_MUZ - 0.03)

## your eye behind it, in the gun's space: over it as you hold it, along its sights as you aim (a: 0 to 1)
static func eye(kind: String, a: float) -> Vector3:
	match kind:
		"light": return Vector3(0.0, 0.190, 1.000).lerp(Vector3(0.0, P_SIGHT + 0.0012, 0.900), a)
		"twin": return Vector3(0.0, 0.340, 1.060).lerp(T_EYE + Vector3(0, 0.0, -0.10), a)
	return Vector3(0.0, 0.330, 1.010).lerp(Vector3(0.0, H_SIGHT, 0.800), a)

# ---------------- in motion ----------------
const SHUT := 0.70                # (as a belt is changed: when its cover is slammed, and when its slide is let go: the sounds are timed by them)
const RACK := 0.862
const CHANGE_SND := [[0.095, "mg_cover"], [0.285, "mg_can_off"], [0.455, "mg_can_on"], [0.565, "mg_belt"], [SHUT - 0.004, "mg_shut"], [0.815, "mg_rack_back"], [RACK, "mg_rack"]]   # (Guns, as it goes)
static func _s(a: float, b: float, k: float) -> float: return smoothstep(a, b, k)
## a belt change at k (0 to 1), in one gun's space: how far its cover is up (0 to 1), its can's place off its shelf and whether it
## is seen, how far the new belt is in (0 to 1), its slide (0 to 1 back), where the hand is that does it (reaching: its fingers'
## end; NAN: on its grip) and the other one's, at the slide
static func change(kind: String, k: float) -> Dictionary:
	var L := kind == "light"; var hinge := P_HINGE if L else H_HINGE; var catch_at := Vector3(0, 0.112, 0.668) if L else Vector3(0, 0.156, 0.268); var cn := Vector3(P_CAN.x, P_CAN.y + 0.04, P_CAN.z) if L else H_CAN; var top := (P_CAN_S if L else H_CAN_S).y
	var up := _s(0.07, 0.16, k) * (1.0 - _s(0.655, SHUT, k)); var out := Vector3(-0.26, -0.40, 0.16) if not L else Vector3(-0.34, 0.04, 0.42)
	var away := _s(0.24, 0.34, k) if k < 0.34 else 1.0 - _s(0.36, 0.47, k); var belt := 0.0 if k >= 0.24 else 1.0
	if k >= 0.24: belt = _s(0.50, 0.615, k)
	var feed := Vector3(-0.030, 0.100, P_FEED_Z) if L else Vector3(-0.036, 0.126, H_FEED_Z); var can_at := cn + Vector3(0.02, top + 0.010, 0.02)
	var lid := func(u: float) -> Vector3: return hinge + Basis(Vector3.RIGHT, -1.28 * u) * (catch_at - hinge)
	var hand := Vector3.INF
	if k < 0.07: hand = Vector3.INF
	elif k < 0.16: hand = lid.call(up)
	elif k < 0.24: hand = (lid.call(1.0) as Vector3).lerp(can_at, _s(0.16, 0.235, k)) + Vector3(-0.05, 0.05, 0.0) * sin(PI * _s(0.16, 0.235, k))
	elif k < 0.48: hand = can_at + out * away
	elif k < 0.62:
		hand = can_at.lerp(feed + Vector3(-0.012, 0.016, 0.0), _s(0.50, 0.615, k)) + Vector3(-0.03, 0.07, 0.0) * sin(PI * _s(0.50, 0.615, k))
	elif k < SHUT + 0.012: hand = (feed + Vector3(-0.012, 0.016, 0.0)).lerp(lid.call(up), _s(0.62, 0.655, k)) if k < 0.655 else lid.call(up)
	var sl := _s(0.80, 0.85, k) * (1.0 - _s(RACK, RACK + 0.012, k)); var at := P_SLIDE if L else H_SLIDE + Vector3(0.018, 0, 0); var pull := Vector3.INF
	if k >= 0.725 and k < 0.96: pull = at + Vector3(0, 0, sl * (P_PULL if L else H_PULL)) + (Vector3(0.0, 0.0, (P_PULL if L else H_PULL) * 0.98) * (1.0 - _s(0.90, 0.96, k)) if k >= RACK else Vector3.ZERO)
	return {"up": up, "can": out * away, "seen": k < 0.335 or k > 0.365, "belt": belt, "slide": sl, "hand": hand, "pull": pull, "to": _s(0.0, 0.07, k), "back": _s(SHUT + 0.012, 0.79, k), "pto": _s(0.725, 0.795, k), "pback": _s(0.90, 0.985, k)}

## the gun this frame. s: since (seconds since its last shot), shots (how many it has fired in all), k (a belt change 0 to 1; below 0:
## none), mag (rounds left, of both together for the twin), heat (0 to 1), aim (0 to 1), press (its trigger), dt, you (your own
## hands are seen on it), flash (0 to 1: the flash's time left)
static func pose(r: Rig, s: Dictionary) -> void:
	var since: float = s.get("since", 9.0); var shots: int = s.get("shots", r.shots); var k: float = s.get("k", -1.0); var mag: int = s.get("mag", 100); var dt: float = s.get("dt", 0.0); var aim: float = s.get("aim", 0.0)
	var L := r.kind == "light"; var n := clampi(shots - r.shots, 0, 6); if shots < r.shots: n = 0
	var dec := exp(-dt * 22.0); r.jr *= dec; r.jp *= dec; var gs := r.g.size(); var rng := RandomNumberGenerator.new()
	for j in n:
		var sn := shots - n + 1 + j; rng.seed = hash(sn * 104729 + 31); r.side = sn % gs; var kk := 0.62 if L else 1.0
		r.jr += Vector3(rng.randf_range(0.002, 0.0055), rng.randf_range(-0.0036, 0.0036), rng.randf_range(-0.006, 0.006)) * kk; r.jp += Vector3(rng.randf_range(-0.0016, 0.0016), rng.randf_range(-0.0008, 0.0020), rng.randf_range(0.005, 0.009)) * kk
		if r.manned and not r.cases.is_empty(): r.case_age[r.case_next] = 0.0; r.case_r[r.case_next] = rng.randf(); (r.cases[r.case_next] as Node3D).set_meta("g", r.side); r.case_next = (r.case_next + 1) % r.cases.size()
		r.flash[r.side].fire(sn, since > 0.3 or r.climb < 0.0004)
	if r.fine.is_empty(): r.shots = shots; r.heat = s.get("heat", 0.0); r.tip.rotation = r.tip.get_meta("rot", Vector3.ZERO); return   # (nobody has been at it yet)
	r.shots = shots; r.climb = minf(r.climb + n * 0.0011, 0.010) if since < 0.2 else r.climb * exp(-dt * 5.0)
	var kick := 0.011 * exp(-since * 24.0) * (0.55 if L else 1.0); var ak := 1.0 - 0.55 * aim
	r.tip.position = (r.jp * ak + Vector3(0, 0, kick * ak)) if r.manned else Vector3.ZERO; var base_r: Vector3 = r.tip.get_meta("rot", Vector3.ZERO); r.tip.rotation = base_r + ((r.jr + Vector3(r.climb, 0, 0)) * ak if r.manned else Vector3.ZERO)
	var ch: Dictionary = change(r.kind, k) if k >= 0.0 else {}; var hv := not L; var bn := belt_n(r.kind); var each := ceili(float(mag) / gs)
	for i in gs:
		var mine := i == r.side; var t := since if mine else 9.0
		r.barrels[i].position.z = 0.019 * exp(-t * 26.0) if hv else 0.006 * exp(-t * 26.0)
		var a: float = -1.28 * float(ch.get("up", 0.0)); var hg := H_HINGE if hv else P_HINGE; var b := Basis(Vector3.RIGHT, a); r.covers[i].transform = Transform3D(b, hg - b * hg)
		r.slides[i].position.z = float(ch.get("slide", 0.0)) * (H_PULL if hv else P_PULL)
		var home := H_CAN if hv else Vector3(P_CAN.x, -r.H, P_CAN.z); r.cans[i].position = home + (ch.get("can", Vector3.ZERO) as Vector3); r.cans[i].visible = bool(ch.get("seen", true))
		if r.manned and i < r.rounds.size():
			var adv := clampf(t / 0.055, 0.0, 1.0); var inn := float(ch.get("belt", 1.0)); var left := each if k < 0.24 else 999
			for j in bn + 1:
				var u := float(j) + (1.0 - adv) + (1.0 - inn) * bn; var nd: Node3D = r.rounds[i][j]; nd.visible = j < left and u < bn + 0.5 and (k < 0.24 or k > 0.49 or k < 0.0)
				if nd.visible: nd.transform = belt_at("light" if L else "heavy", u)
		var hot: float = s.get("heat", 0.0)
		if absf(hot - r.heat) > 0.004 or r.heat < 0.0: r.mats[i].set_shader_parameter("heat", hot)
		r.flash[i].show_k(float(s.get("flash", 0.0)) if mine else 0.0, float(s.get("flash", 0.0)) > 0.0)
	r.heat = s.get("heat", 0.0)
	if r.still[0].visible == (r.manned or r.heat > 0.02): _which(r)
	if r.sign != null: r.sign.visible = r.manned and aim > 0.35; (r.sign.material_override as ShaderMaterial).set_shader_parameter("k", smoothstep(0.35, 0.9, aim))
	if r.trig != null: r.trig.rotation.x = 0.0; r.trig.position = Vector3(0, 0, -0.006) if bool(s.get("press", false)) else Vector3.ZERO
	for i in r.cases.size():   # the empty cases: straight down out of the heavy one, out to the right and down from the other
		var cs: Node3D = r.cases[i]; r.case_age[i] += dt; var age := r.case_age[i]; cs.visible = age < 0.55
		if not cs.visible: continue
		var q := r.case_r[i]; var q2 := fposmod(q * 7.31, 1.0); var v := Vector3(0.10 + 0.25 * (q - 0.5), -1.1 - 0.4 * q2, 0.35 + 0.3 * q) if hv else Vector3(0.75 + 0.35 * q, -0.45 + 0.5 * q2, 0.35 + 0.35 * q2)
		cs.position = r.g[int(cs.get_meta("g", 0))].transform * ((H_PORT if hv else P_PORT) + v * age + Vector3(0, -4.9, 0) * age * age); cs.rotation = Vector3(age * 12.0 + q * 3.0, age * 9.0 + q2 * 5.0, age * 7.0)
	_hands(r, ch, k, bool(s.get("you", false)))

const WRIST := Vector3(0.0165, -0.014, 0.043)   # the fist's wrist (your right one's; the left's the other way across)
const SMALL := Vector3(-0.006, 0.052, 0.842)   # (your own left hand lying behind the light one: over the stock's small, where you see it; a hero's seen from behind you is a little nearer his shoulder: grip)
static func elbow(kind: String, right: bool) -> Vector3:
	var x := 1.0 if right else -1.0
	match kind:
		"light": return Vector3(0.27 * x, -0.34, 1.06)
		"twin": return Vector3(0.36 * x, -0.30, 1.12)
	return Vector3(0.33 * x, -0.30, 1.02)
## an arm from the wrist w back to its elbow
static func _lay(nd: Node3D, w: Vector3, e: Vector3) -> void:
	var z := (e - w).normalized(); var x := Vector3.UP.cross(z).normalized(); nd.transform = Transform3D(Basis(x, z.cross(x), z), w)
## what a hand does as the belt is changed (ch: change's; the left the cover, the can and the belt, the right the slide; at the
## twin each its own gun's, both): [where, how far it is from its grip to there (0 to 1), whether it pulls the slide]
static func at_work(r: Rig, ch: Dictionary, k: float, right: bool) -> Array:
	if k < 0.0: return [Vector3.ZERO, 0.0, false]
	var L := r.kind == "light"; var T := r.kind == "twin"; var gx := r.g[(1 if right else 0) if T else 0].transform; var hand: Vector3 = ch.get("hand", Vector3.INF); var pull: Vector3 = ch.get("pull", Vector3.INF)
	if (T or right) and pull.is_finite(): return [gx * pull, minf(float(ch.pto), 1.0 - float(ch.pback)), true]
	if right and not T: return [Vector3.ZERO, 0.0, false]
	if hand.is_finite(): return [gx * hand, 1.0, false]
	var lid := gx * (Vector3(0, 0.112, 0.668) if L else Vector3(0, 0.156, 0.268))
	return [lid, float(ch.to), false] if k < 0.07 else [lid, 1.0 - float(ch.back), false] if k >= SHUT and k < 0.79 else [Vector3.ZERO, 0.0, false]
## the palms of someone seen at it from outside (View3): [the left, the right], each [its place, its knuckles' way, its palm's way],
## in the tipping part's space; k: a belt change (0 to 1; below 0: none)
static func palms(r: Rig, k: float) -> Array:
	var L := r.kind == "light"; var ch: Dictionary = change(r.kind, k) if k >= 0.0 else {}; var out: Array = []
	for right: bool in [false, true]:
		var sx := 1.0 if right else -1.0; var at := grip(r.kind, right) + Vector3(0.004 * sx, 0.0, 0.004); var d := Vector3(-0.10 * sx, 0.06, -1.0); var pn := Vector3(-sx, 0.0, -0.10)   # (a fist round each upright grip, from behind)
		if L and right: d = Vector3(-0.10, 0.22, -0.97); pn = Vector3(-1.0, 0.0, 0.10)
		elif L: at += Vector3(-0.012, 0.026, 0.0); d = Vector3(0.80, 0.08, -0.55); pn = Vector3(0.05, -1.0, 0.0)   # (over the stock's throat)
		var w := at_work(r, ch, k, right); var u: float = w[1]
		if u > 0.0:
			var to: Vector3 = w[0]; var d2 := Vector3(-0.30 * sx, -0.22, -0.92); var pn2 := Vector3(0.0, -1.0, -0.15)
			if w[2]: d2 = Vector3(-0.25 * sx, 0.0, -0.95); pn2 = Vector3(-sx, -0.35, 0.0); to += Vector3(0.014 * sx, 0.004, 0.004)
			else: to += Vector3(0.022 * sx, 0.036, 0.072)   # (its fingers' end is there: the palm behind them)
			at = at.lerp(to, u) + Vector3(0.05 * sx, 0.05, 0.04) * sin(PI * u); d = d.lerp(d2, u); pn = pn.lerp(pn2, u)
		out.push_back([at, d, pn])
	return out
static func _hands(r: Rig, ch: Dictionary, k: float, you: bool) -> void:
	if r.hands.is_empty(): return
	for h in r.hands: h.visible = false
	if not you or not r.manned: return
	var L := r.kind == "light"
	for right: bool in [true, false]:
		var sx := 1.0 if right else -1.0; var g0 := grip(r.kind, right) if right or not L else SMALL; var fistn := r.hands[0 if right else 2]; var armn := r.hands[1 if right else 3]; var el := elbow(r.kind, right)
		var wk := at_work(r, ch, k, right); var to: Vector3 = wk[0]; var u: float = wk[1]; var pulls: bool = wk[2]
		if u <= 0.02:
			fistn.visible = true
			if L and right: fistn.transform = Transform3D(Basis.IDENTITY, P_GRIP - LaserArt.G_O); continue   # (its forearm is its own)
			if L: fistn.transform = Transform3D(Basis(Vector3.RIGHT, 1.30) * Basis(Vector3.UP, 0.5), g0)   # (your left hand over the stock's throat)
			else: fistn.position = g0
			armn.visible = true; _lay(armn, fistn.transform * (WRIST * Vector3(sx, 1, 1)), el); continue
		var wn := r.hands[5] if pulls and u > 0.5 else r.hands[4]
		if wn.visible: wn = r.hands[5] if wn == r.hands[4] else r.hands[4]   # (both at work at the twin)
		wn.visible = true; armn.visible = true; var flip := (wn == r.hands[4]) == right   # (the reaching hand is a left one's: mirrored for the right)
		var tip_at := to if wn == r.hands[4] else to; var off := Vector3(0.0, 0.034, 0.128) if wn == r.hands[4] else Vector3(-0.012, 0.0, 0.0)
		var p := (g0 + (Vector3(0, 0.03, 0.05) if wn == r.hands[4] else Vector3.ZERO)).lerp(tip_at + off, u) + Vector3(sx * 0.05, 0.05, 0.04) * sin(PI * u)
		var b := Basis(Vector3.UP, -sx * 0.45 * u) * Basis(Vector3.RIGHT, -0.18 * u) if wn == r.hands[4] else Basis(Vector3.FORWARD, 1.35 * sx * u)
		if flip: b = b * Basis.from_scale(Vector3(-1, 1, 1))
		wn.transform = Transform3D(b, p); _lay(armn, wn.transform * (Vector3(0, 0.0, 0.020) if wn == r.hands[4] else WRIST), el)
