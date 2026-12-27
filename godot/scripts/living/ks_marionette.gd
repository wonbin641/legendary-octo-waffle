class_name KsMarionette
extends KsBase
## 꼭두각시 곡예사 (1.90.0, the owner's guide §6.8). A wooden acrobat 3 m tall on five strings: its ball joints show at
## the neck, the shoulders, elbows and wrists, the hips, knees and ankles; a harlequin's suit in spring green and plum
## (9bd34a / 6b3fa0): a striped tunic with a scalloped hem, a gold belt and a white ruff, striped bloomers, one leg green
## and one plum; a jester's banded cap with a gold pompom; a painted face (round cheeks, a red wooden nose, arched brows,
## a wide red smile, ochre curls); white gloves; red slippers whose toes curl up to a gold bell.
## Its X-shaped walnut control bar (2.4 m) hangs on a brass rod from a ring round its rail (ToyLiving.rails: the two
## ceiling beams, the two curtain rods over the west windows, the chandelier's outer ring) and slides along it; the
## strings come down from the bar's middle (the head's, to the cap's tip) and its four tips (the hands'; the knees', as a
## real marionette's).
## Asleep it hangs 7..9 m under its bar and dances to the waltz, its bar wandering a little along its rail. Woken, the
## bar slides along the rail to the point nearest you and the strings pay out: it swings out over you (up to OFF_MAX
## from under its rail, a pendulum lagging its bar) and comes down till its feet are DROP.len over yours. Then:
##   juggling: three wooden balls tossed in a cascade (a gold glint at its hands for a bar), lobbed at you one on each
##     beat of the next bar (LivingShots.ball: an arc, a bounce, a roll), 18 each;
##   the drop: right over you, its bar shakes and a gold ring lies at your feet (0.75 bar); on the downbeat the strings
##     pay out 4 m at once and it lands there, 40. Then a bar on the floor, slumped, its strings slack (easy to hit:
##     lower, drawn sagging, and hit STRING_SLACK_R wide);
##   the whirl: still on the floor and you near (or you up on its level), arms out (a ring of 2.5 m, 0.75 bar), it spins
##     two bars: 15 on each beat you are in reach. Then it is reeled up again.
## Cut the strings: any shot that meets one (hit 0.12 wide, drawn 0.06) cuts it, and what it held goes limp and swings:
## a hand's, one ball fewer (both: no juggling); the head's, its throws go wide (x3) and its head lolls; a knee's, its
## drop lands 1.5 m off (each). Each cut: a snap (its own pitch), the bar kicks up, the cut ends dangle from the bar and
## from the limb. As its strings go it hangs from those left (by one hand, aslant; by one knee, upside down). All five
## cut, it falls; shot down through its body or head (x0.6 of 170), the strings left snap all at once.
## Broken, it falls (flailing, turning) and crumbles in a heap on the floor with wooden clacks; its bar stays on its
## rail, swinging less and less till it is still, the cut ends hanging from it.

const STRINGS := ["head", "hand_l", "hand_r", "foot_l", "foot_r"]   # each a capsule part from its bar point to its body point
const STRING_R := 0.12                # hit radius (drawn STRING_W)
const STRING_SLACK_R := 0.3           # ...slack after a drop: drawn sagging up to SAG, hit this wide (the guide: "easy to hit")
const STRING_W := 0.03                # drawn radius (0.06 thick)
const SAG := 0.3
const HANG := [7.0, 9.0]              # its strings' length asleep (the bar to the cap's tip); awake they pay out
const PARTS_BODY := [{"id": "body", "o": Vector3(0, 1.6, 0), "r": 0.7, "mult": 0.6, "weak": false},
	{"id": "head", "o": Vector3(0, 2.6, 0), "r": 0.38, "mult": 0.6, "weak": false}]
const DROP := {"len": 4.0, "time": 0.2, "dmg": 40.0}   # the strings pay out 4 m at once: it drops on you (ring, 0.75 bar)
const WHIRL := {"r": 2.5, "dmg": 15.0}                  # arms out, spinning: a hit on each beat while you are in reach
const JUGGLE := {"range": 22.0, "dmg": 18.0, "balls": 3} # lobbed on beats 1-2-3 (LivingShots.ball: an arc, a bounce, a roll)
## what a cut string takes away: hand_l / hand_r: one ball fewer each (0 balls: no juggling); head: its lobs go wide (aim
## error x3); foot_l / foot_r: the drop strike wobbles (lands FOOT_OFF off per cut foot); all five: it falls (dead)
const DROP_R := 2.2                   # the drop's ring
const DROP_UNDER := 3.0               # it drops when it is this near over you (along the floor)
const FOOT_OFF := 1.5
const AIM_ERR := 0.8                  # m, round where it means a ball to land (x3 with its head's string cut)
const SLACK_BARS := 1.0
const WHIRL_BARS := 2
const HOOK := 1.1                     # its bar's middle hangs this far under the ring on its rail
const SLIDE := 4.0                    # m/s along its rail (asleep, half: its wander, PATROL of the rail's length each way)
const PATROL := 0.15
const BAR_GAP := 4.0                  # two bars on one rail keep this far apart along it
const OFF_MAX := 10.0                 # how far out from under its bar it swings (along the floor)
const DOWN := 5.0; const UP := 4.0    # m/s its strings pay out and are reeled in
const TIP_H := 3.0                    # its cap's tip over its feet
const FALL := 20.0                    # m/s: the drop (DROP.len in DROP.time)
const GRAV := 14.0                    # broken, it falls (the room's pieces' gravity)

const WOOD_C := "c79a6a"; const JOINT_C := "b38451"; const GREEN := "9bd34a"; const PLUM := "6b3fa0"; const FACE := "f3d6b8"
const NOSE := "d8403a"; const SLIPPER := "c8323a"; const HAIR := "e08a2c"; const WALNUT := "7a4e2c"; const LIPS := "b8323a"

# its frame: its feet at 0, facing +z; side s = 1 its left (+x), -1 its right (-x)
const HIP := Vector3(0.14, 1.10, 0.0)
const SHOULDER := Vector3(0.36, 1.90, 0.0)
const NECK := Vector3(0.0, 2.04, 0.0)
const UARM := 0.45; const THIGH := 0.50
const HAND_PT := Vector3(0.0, -0.47, 0.0)      # (from the elbow) where a hand's string is tied
const KNEE_PT := Vector3(0.0, 0.0, 0.07)       # (from the knee) where a knee's
const CAP_TIP := Vector3(0.0, 0.97, -0.055)    # (from the neck) the cap's pompom: the head's
const COM := Vector3(0.0, 1.58, 0.0)           # its weight's middle
const PELVIS := Vector3(0.0, 1.10, 0.0)
## where each string holds it up, for how it hangs when others are cut: the neck, the shoulders, the hips (its limbs turn
## toward their strings about these)
const SUP := [Vector3(0.0, 2.04, 0.0), Vector3(0.36, 1.9, 0.0), Vector3(-0.36, 1.9, 0.0), Vector3(0.14, 1.1, 0.0), Vector3(-0.14, 1.1, 0.0)]
## its bar's string points, from the bar's middle (x its left, z its front): the head's under the middle, the hands' at the
## front tips, the knees' at the back tips
const BAR_PTS := [Vector3(0.0, -0.17, 0.0), Vector3(0.85, -0.07, 0.85), Vector3(-0.85, -0.07, 0.85), Vector3(0.85, -0.07, -0.85), Vector3(-0.85, -0.07, -0.85)]
const SNAP_P := [1.25, 1.06, 1.12, 0.86, 0.92]   # each string's snap, higher or lower
const HANG_W := [0.0, 0.5, 0.7, 0.85, 1.0, 1.0]  # how far it swings over to hang from what holds it, by strings cut

static var _all: Array = []           # this fight's marionettes (their bars keep apart on a rail; a broken one's stays)

## a new fight (LivingFoes.clear)
static func reset() -> void: _all.clear()

# ---------------- made ----------------
## no far mesh: never far in one pose (its bar and strings far from its body)
static func far_key(_e: Enemies.Foe) -> String: return ""

static func rig(_t: ToyFoes, e: Enemies.Foe, opts: Dictionary) -> void:
	var k := e.k
	e.fly = true; e.eye_h = 2.35; e.muzzle = Vector3(0.0, 1.4, 0.4)
	k.air = true    # (a coin's burst passes it by: it hangs)
	k.poof = true   # (no thud where it is broken: it falls, and its own clacks are where it lands)
	var parts: Array = []
	for p: Dictionary in PARTS_BODY: parts.push_back(p.duplicate())
	for i in STRINGS.size(): parts.push_back({"id": "s_" + str(STRINGS[i]), "o": Vector3.ZERO, "o2": Vector3(0.0, 8.0, 0.0), "r": STRING_R, "mult": 1.0, "weak": false, "str": i})
	e.parts = parts
	var root := KeepsakeArt.joint(e.g, Vector3.ZERO); k.root = root
	KeepsakeArt.part(e, root, "mar_torso", func(a: ArtKit) -> void: _torso(a))
	var nk := KeepsakeArt.joint(root, NECK); k.nk = nk
	KeepsakeArt.part(e, nk, "mar_head", func(a: ArtKit) -> void: _head(a))
	var sh: Array = []; var el: Array = []; var hp: Array = []; var kn: Array = []
	for i in 2:
		var s := 1.0 if i == 0 else -1.0; var side := "l" if i == 0 else "r"
		var j := KeepsakeArt.joint(root, Vector3(SHOULDER.x * s, SHOULDER.y, 0.0)); sh.push_back(j)
		KeepsakeArt.part(e, j, "mar_uarm", func(a: ArtKit) -> void: _uarm(a))
		var j2 := KeepsakeArt.joint(j, Vector3(0.0, -UARM, 0.0)); el.push_back(j2)
		KeepsakeArt.part(e, j2, "mar_farm_" + side, func(a: ArtKit) -> void: _farm(a, s))
		var h := KeepsakeArt.joint(root, Vector3(HIP.x * s, HIP.y, 0.0)); hp.push_back(h)
		var c0 := GREEN if i == 0 else PLUM; var c1 := PLUM if i == 0 else GREEN
		KeepsakeArt.part(e, h, "mar_thigh_" + side, func(a: ArtKit) -> void: _thigh(a, c0))
		var h2 := KeepsakeArt.joint(h, Vector3(0.0, -THIGH, 0.0)); kn.push_back(h2)
		KeepsakeArt.part(e, h2, "mar_shin_" + side, func(a: ArtKit) -> void: _shin(a, c1))
	k.sh = sh; k.el = el; k.hp = hp; k.kn = kn
	# its bar (swinging from the ring on its rail) and the ring (turned along the rail): their own material, so they are
	# never flashed by a hit on its body and stay where they are when the body is made one mesh (LivingBreak.rest)
	# (its ring round a curtain rod is wider: the rods are thicker than the beams' tracks and the chandelier's hoop)
	var rr := 0.4 if str(opts.get("rail", "")).begins_with("rod") else 0.17; var wide := "_w" if rr > 0.2 else ""
	var bn := KeepsakeArt.joint(e.g, Vector3(0.0, 9.0, 0.0)); k.bar_n = bn
	KeepsakeArt.part(e, bn, "mar_bar" + wide, func(a: ArtKit) -> void: _bar(a, rr), Transform3D.IDENTITY, false, KeepsakeArt.mat())
	var rn := KeepsakeArt.joint(e.g, Vector3(0.0, 9.0, 0.0)); k.ring_n = rn
	KeepsakeArt.part(e, rn, "mar_ring" + wide, func(a: ArtKit) -> void: _ring(a, rr), Transform3D.IDENTITY, false, KeepsakeArt.mat())
	# the balls it juggles (shown while it winds up to throw)
	var jb: Array = []
	for i in 3:
		var col: String = LivingShots.BALL_COLS[i]
		var mi := KeepsakeArt.part(e, e.g, "mar_jball%d" % i, func(a: ArtKit) -> void: LivingShots._ball_mesh(a, col))
		mi.visible = false; jb.push_back(mi)
	k.jb = jb
	# its strings: one mesh drawn afresh each frame (never a shadow)
	var im := ImmediateMesh.new(); var smi := MeshInstance3D.new(); smi.mesh = im; smi.material_override = KeepsakeArt.two()
	smi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; smi.set_meta("no_cast", true); e.g.add_child(smi)
	k.im = im; k.smi = smi
	k.cut = [false, false, false, false, false]; k.ncut = 0; k.stub = [0.0, 0.0, 0.0, 0.0, 0.0]; k.cut_t = [0.0, 0.0, 0.0, 0.0, 0.0]
	k.mst = "idle"; k.tq = Quaternion.IDENTITY; k.face = 0.0; k.bface = 0.0; k.off = Vector3.ZERO; k.ov = Vector3.ZERO
	k.fy = 0.0; k.fvy = 0.0; k.hang_l = 8.0; k.bw = Vector3(0.0, 8.0, 0.0); k.rail = ""; k.rr = false; k.ra = Vector3.ZERO; k.rb = Vector3.ZERO
	k.rlen = 1.0; k.rs = 0.0; k.rs0 = 0.0; k.rv = 0.0; k.land = Vector3.ZERO; k.slack = 0.0; k.slack_until = -1.0; k.spin_until = -1.0
	k.jn = 0; k.jt = 0; k.shake = 0.0; k.kick = Vector3.ZERO; k.kick_v = Vector3.ZERO; k.jolt = 0.0; k.wbar = -1
	k.dph = LivingFoes.rng.randf_range(0.0, 3.0); k.pat_ph = LivingFoes.rng.randf_range(0.0, TAU); k.lean = Vector3.ZERO   # (its dance moves its head, its patrol where it is: the game's numbers, L-33)

static func stuff(_e: Enemies.Foe, part: Dictionary) -> Array:
	return ["wood", Color(FACE if str(part.get("id", "")) == "head" else PLUM)]

# ---------------- its shapes ----------------
## a lathe in stripes round it: n sectors, c0 and c1 by turns
static func _stripes(a: ArtKit, prof: PackedVector2Array, n: int, c0: String, c1: String) -> void:
	for i in n:
		a.paint(c0 if i % 2 == 0 else c1, 0.0, 0.82, ArtKit.CLOTH).lathe(prof, 3, TAU * i / n, TAU * (i + 1) / n)

## its body: the bloomers, the tunic, its belt and hem, the ruff, the buttons, the neck, the shoulders' puffs
static func _torso(a: ArtKit) -> void:
	_stripes(a, PackedVector2Array([Vector2(0.19, 1.02), Vector2(0.255, 1.07), Vector2(0.29, 1.17), Vector2(0.285, 1.28), Vector2(0.25, 1.36)]), 10, PLUM, GREEN)
	_stripes(a, PackedVector2Array([Vector2(0.245, 1.32), Vector2(0.278, 1.40), Vector2(0.305, 1.55), Vector2(0.32, 1.70), Vector2(0.30, 1.84), Vector2(0.22, 1.95), Vector2(0.11, 2.0)]), 10, GREEN, PLUM)
	a.at(Vector3(0.0, 1.36, 0.0)); a.paint(KeepsakeArt.GOLD, 0.6, 0.35).torus(0.268, 0.028, 26, 6); a.pop()
	for i in 10:   # the hem: ten rounded points over the bloomers, green and plum
		var ang := TAU * (i + 0.5) / 10.0
		a.at(Vector3(cos(ang) * 0.3, 1.29, sin(ang) * 0.3), Vector3(0.0, PI * 0.5 - ang, 0.0))
		a.paint(GREEN if i % 2 == 0 else PLUM, 0.0, 0.82, ArtKit.CLOTH).ball(Vector3.ZERO, Vector3(0.085, 0.075, 0.03), 10, 6)
		a.pop()
	a.at(Vector3(0.0, 1.985, 0.0)); a.paint(KeepsakeArt.WHITE, 0.0, 0.7, ArtKit.CLOTH).torus(0.15, 0.05, 20, 6); a.pop()
	for i in 14:   # the ruff, gathered
		var ang := TAU * i / 14.0
		a.at(Vector3(cos(ang) * 0.178, 1.985 + (0.014 if i % 2 == 0 else -0.014), sin(ang) * 0.178), Vector3(0.0, PI * 0.5 - ang, 0.0))
		a.paint(KeepsakeArt.WHITE, 0.0, 0.7, ArtKit.CLOTH).ball(Vector3.ZERO, Vector3(0.05, 0.058, 0.035), 8, 5)
		a.pop()
	for b: Vector2 in [Vector2(1.50, 0.302), Vector2(1.64, 0.315), Vector2(1.78, 0.311)]:
		a.paint(KeepsakeArt.GOLD, 0.6, 0.3).ball(Vector3(0.0, b.x, b.y + 0.006), Vector3(0.03, 0.03, 0.016), 10, 6)
	a.at(Vector3(0.0, 1.95, 0.0)); a.paint(WOOD_C, 0.0, 0.45, ArtKit.WORN).cyl(0.056, 0.05, 0.1, 12); a.pop()
	for s: float in [1.0, -1.0]:   # the shoulders' puffs: the left green, the right plum (a harlequin's)
		a.paint(GREEN if s > 0.0 else PLUM, 0.0, 0.82, ArtKit.CLOTH).ball(Vector3(0.31 * s, 1.9, 0.0), Vector3(0.135, 0.115, 0.135), 14, 8)
		a.at(Vector3(0.31 * s, 1.9, 0.0), Vector3(0.0, 0.0, -0.35 * s)); a.paint(KeepsakeArt.GOLD, 0.6, 0.35).torus(0.118, 0.016, 18, 5); a.pop()

## a point on its face (an egg round c, radii R): x across, y up from c, lifted off it
static func _face_pt(c: Vector3, R: Vector3, uv: Vector2, lift: float) -> Vector3:
	var q := 1.0 - pow(uv.x / R.x, 2.0) - pow(uv.y / R.y, 2.0)
	return c + Vector3(uv.x, uv.y, R.z * sqrt(maxf(q, 0.0)) + lift)
## something drawn on its face there, turned out from it (its +z the face's outward way)
static func _on_face(a: ArtKit, c: Vector3, R: Vector3, uv: Vector2, draw: Callable) -> void:
	var p := _face_pt(c, R, uv, 0.0); var d := p - c
	var n := Vector3(d.x / (R.x * R.x), d.y / (R.y * R.y), d.z / (R.z * R.z)).normalized()
	a.toward(p, -n); draw.call(a); a.pop()

## its head (from the neck's ball joint): the face, the cap
static func _head(a: ArtKit) -> void:
	a.paint(JOINT_C, 0.0, 0.42, ArtKit.WORN).ball(Vector3.ZERO, Vector3.ONE * 0.075, 12, 8)
	var c := Vector3(0.0, 0.27, 0.0); var R := Vector3(0.26, 0.29, 0.26)
	a.paint(FACE, 0.0, 0.45).ball(c, R, 22, 14)
	for s: float in [1.0, -1.0]:
		_on_face(a, c, R, Vector2(0.09 * s, 0.035), func(k: ArtKit) -> void: KeepsakeArt.eye(k, Vector3.ZERO, 0.042))
		_on_face(a, c, R, Vector2(0.158 * s, -0.065), func(k: ArtKit) -> void: KeepsakeArt.cheek(k, Vector3.ZERO, 0.055))
		var br := PackedVector3Array()   # an arched brow
		for i in 6: var u := -1.0 + 2.0 * i / 5.0; br.push_back(_face_pt(c, R, Vector2(0.09 * s + u * 0.045, 0.108 + 0.022 * (1.0 - u * u)), 0.006))
		a.paint(KeepsakeArt.INK, 0.0, 0.4).tube(br, 0.009, 5)
		a.paint(FACE, 0.0, 0.45).ball(c + Vector3(0.252 * s, -0.01, -0.01), Vector3(0.035, 0.058, 0.042), 10, 6)   # an ear
		for j in 3:   # ochre curls under the cap
			a.paint(HAIR, 0.0, 0.55).ball(c + Vector3((0.205 + 0.025 * j) * s, 0.1 - 0.065 * j, -0.07 - 0.035 * j), Vector3.ONE * (0.056 - 0.008 * j), 10, 6)
	a.paint(NOSE, 0.0, 0.28).ball(_face_pt(c, R, Vector2(0.0, -0.012), 0.028), Vector3.ONE * 0.052, 12, 8)
	var sm := PackedVector3Array()   # the smile: wide, painted on round the face
	for i in 11: var u := -1.0 + 2.0 * i / 10.0; sm.push_back(_face_pt(c, R, Vector2(u * 0.12, -0.112 - 0.05 * (1.0 - u * u)), 0.005))
	a.paint(LIPS, 0.0, 0.4).tube(sm, 0.014, 6)
	# the cap: four bands, green and plum by turns, leaning back; a gold band at its brim, a gold pompom on its tip
	var path := [Vector3(0.0, 0.40, 0.0), Vector3(0.0, 0.52, -0.006), Vector3(0.0, 0.64, -0.016), Vector3(0.0, 0.76, -0.03), Vector3(0.0, 0.905, -0.05)]
	var rad := [0.274, 0.236, 0.18, 0.118, 0.034]
	for i in 4:
		a.paint(GREEN if i % 2 == 0 else PLUM, 0.0, 0.8, ArtKit.CLOTH).tube(PackedVector3Array([path[i], path[i + 1]]), [rad[i], rad[i + 1]], 20, false)
	a.at(Vector3(0.0, 0.40, 0.0)); a.paint(KeepsakeArt.GOLD, 0.6, 0.35).torus(0.274, 0.03, 26, 6); a.pop()
	a.paint(KeepsakeArt.GOLD, 0.25, 0.55, ArtKit.CLOTH).ball(CAP_TIP - Vector3(0.0, 0.03, 0.0), Vector3.ONE * 0.072, 12, 8)

## an upper arm (from the shoulder's ball joint)
static func _uarm(a: ArtKit) -> void:
	a.paint(JOINT_C, 0.0, 0.42, ArtKit.WORN).ball(Vector3.ZERO, Vector3.ONE * 0.085, 12, 8)
	a.paint(WOOD_C, 0.0, 0.45, ArtKit.WORN).tube(PackedVector3Array([Vector3(0.0, -0.05, 0.0), Vector3(0.0, -0.40, 0.0)]), [0.058, 0.048], 12)
## a forearm (from the elbow's): the wrist's ball joint, a white glove (its cuff, the mitten, the thumb in front)
static func _farm(a: ArtKit, s: float) -> void:
	a.paint(JOINT_C, 0.0, 0.42, ArtKit.WORN).ball(Vector3.ZERO, Vector3.ONE * 0.066, 12, 8)
	a.paint(WOOD_C, 0.0, 0.45, ArtKit.WORN).tube(PackedVector3Array([Vector3(0.0, -0.04, 0.0), Vector3(0.0, -0.33, 0.0)]), [0.048, 0.04], 12)
	a.paint(JOINT_C, 0.0, 0.42, ArtKit.WORN).ball(Vector3(0.0, -0.36, 0.0), Vector3.ONE * 0.048, 10, 6)
	a.at(Vector3(0.0, -0.39, 0.0)); a.paint(KeepsakeArt.WHITE, 0.0, 0.6, ArtKit.CLOTH).torus(0.05, 0.019, 14, 5); a.pop()
	a.paint(KeepsakeArt.WHITE, 0.0, 0.6, ArtKit.CLOTH).ball(Vector3(0.0, -0.47, 0.008), Vector3(0.07, 0.095, 0.046), 12, 8)
	a.paint(KeepsakeArt.WHITE, 0.0, 0.6, ArtKit.CLOTH).ball(Vector3(-0.022 * s, -0.432, 0.05), Vector3(0.026, 0.046, 0.026), 8, 5)
## a thigh (from the hip's ball joint), in its tights
static func _thigh(a: ArtKit, col: String) -> void:
	a.paint(JOINT_C, 0.0, 0.42, ArtKit.WORN).ball(Vector3.ZERO, Vector3.ONE * 0.095, 12, 8)
	a.paint(col, 0.0, 0.8, ArtKit.CLOTH).tube(PackedVector3Array([Vector3(0.0, -0.04, 0.0), Vector3(0.0, -0.45, 0.0)]), [0.075, 0.058], 12)
## a shin (from the knee's): the other colour, the ankle's ball joint, a red slipper curling up to a gold bell
static func _shin(a: ArtKit, col: String) -> void:
	a.paint(JOINT_C, 0.0, 0.42, ArtKit.WORN).ball(Vector3.ZERO, Vector3.ONE * 0.07, 12, 8)
	a.paint(col, 0.0, 0.8, ArtKit.CLOTH).tube(PackedVector3Array([Vector3(0.0, -0.04, 0.0), Vector3(0.0, -0.38, 0.0)]), [0.055, 0.045], 12)
	a.paint(JOINT_C, 0.0, 0.42, ArtKit.WORN).ball(Vector3(0.0, -0.42, 0.0), Vector3.ONE * 0.048, 10, 6)
	a.paint(SLIPPER, 0.0, 0.5, ArtKit.LEATHER).ball(Vector3(0.0, -0.50, 0.05), Vector3(0.068, 0.055, 0.15), 14, 8)
	var curl := PackedVector3Array([Vector3(0.0, -0.50, 0.16), Vector3(0.0, -0.485, 0.22), Vector3(0.0, -0.45, 0.255), Vector3(0.0, -0.405, 0.245), Vector3(0.0, -0.385, 0.21)])
	a.paint(SLIPPER, 0.0, 0.5, ArtKit.LEATHER).tube(curl, [0.04, 0.03, 0.022, 0.016, 0.012], 8)
	a.paint(KeepsakeArt.GOLD, 0.7, 0.3).ball(Vector3(0.0, -0.392, 0.2), Vector3.ONE * 0.027, 10, 6)
## the control bar (from the ring on its rail: its middle HOOK under it): two crossed walnut bars, brass tips and screw eyes
## for the strings, a peg under the middle (the head's), a brass rod up to the ring
static func _bar(a: ArtKit, rr: float) -> void:
	var c := Vector3(0.0, -HOOK, 0.0)
	for r: float in [PI * 0.25, -PI * 0.25]:
		a.at(c, Vector3(0.0, r, 0.0)); a.paint(WALNUT, 0.0, 0.5, ArtKit.WORN).rbox(Vector3(2.4, 0.07, 0.09), Vector3.ZERO, 0.02, 2); a.pop()
	a.paint(WALNUT, 0.0, 0.5, ArtKit.WORN).ball(c, Vector3(0.12, 0.085, 0.12), 12, 8)
	for i in BAR_PTS.size():
		var p: Vector3 = c + BAR_PTS[i]
		if i > 0: a.paint(KeepsakeArt.BRASS, 0.8, 0.3).ball(c + Vector3(BAR_PTS[i].x, 0.0, BAR_PTS[i].z) * 1.0, Vector3.ONE * 0.045, 10, 6)
		a.at(p + Vector3(0.0, 0.03, 0.0), Vector3(PI * 0.5, 0.0, 0.0)); a.paint(KeepsakeArt.BRASS, 0.8, 0.3).torus(0.024, 0.007, 10, 4); a.pop()
	a.at(c + Vector3(0.0, -0.13, 0.0)); a.paint(WALNUT, 0.0, 0.5, ArtKit.WORN).cyl(0.03, 0.03, 0.13, 8); a.pop()
	a.paint(KeepsakeArt.BRASS, 0.8, 0.3).tube(PackedVector3Array([c + Vector3(0.0, 0.05, 0.0), Vector3(0.0, 0.04 - rr, 0.0)]), 0.022, 8)
	a.paint(KeepsakeArt.BRASS, 0.8, 0.3).ball(Vector3(0.0, 0.05 - rr, 0.0), Vector3.ONE * 0.04, 10, 6)
## the ring round its rail (its hole along z: the rail's way)
static func _ring(a: ArtKit, rr: float) -> void:
	a.at(Vector3.ZERO, Vector3(PI * 0.5, 0.0, 0.0)); a.paint(KeepsakeArt.BRASS, 0.8, 0.28).torus(rr, 0.03, 22, 6); a.pop()
	a.paint(KeepsakeArt.BRASS, 0.8, 0.28).ball(Vector3(0.0, -rr, 0.0), Vector3.ONE * 0.04, 8, 5)

# ---------------- its rail ----------------
## one hung under its rail (LivingFoes.PLACE: a rail of ToyLiving.rails, how far along it), 7..9 m under its bar
static func hang(t: ToyFoes, put: Callable, rail: String, frac: float) -> void:
	if not ToyLiving.rails().has(rail): return
	var r := _rail(rail); var hl := LivingFoes.rng.randf_range(float(HANG[0]), float(HANG[1])); var pt := _rail_at(r[0], r[1], r[2], r[3], frac * float(r[3]))
	var e: Enemies.Foe = put.call("marionette", {"x": pt.x, "z": pt.z, "y": pt.y - HOOK - hl - TIP_H}, {"yaw": 0.0, "rail": rail, "frac": frac})
	if e != null: _hung(t, e, rail, frac, hl)
## a rail: [a ring?, from, to, its length]
static func _rail(rail: String) -> Array:
	if rail == "chandelier": return [true, ToyLiving.CHANDELIER, Vector3.ZERO, TAU * ToyLiving.CHANDELIER_R]
	var seg: Array = ToyLiving.rails()[rail]; return [false, seg[0], seg[1], (seg[0] as Vector3).distance_to(seg[1])]
## one just made, hung on its rail that far along it, its strings hl long (협동's too: CrewLiving.twinned)
static func _hung(t: ToyFoes, e: Enemies.Foe, rail: String, frac: float, hl: float) -> void:
	var r := _rail(rail); var ring: bool = r[0]; var a: Vector3 = r[1]; var b: Vector3 = r[2]; var L: float = r[3]; var s := frac * L
	var pt := _rail_at(ring, a, b, L, s); var hub := pt - Vector3(0.0, HOOK, 0.0); var face := atan2(-pt.x, 10.0 - pt.z)   # (toward the room's middle, as the others)
	var k := e.k
	k.rail = rail; k.rr = ring; k.ra = a; k.rb = b; k.rlen = L; k.rs = s; k.rs0 = s; k.bw = hub; k.fy = e.pos.y; k.hang_l = hl
	k.face = face; k.bface = face; k.home = e.pos
	_all.push_back(e)
	pose(t, e, 0.0)

## a point along a rail, s metres from its start (the chandelier's: round its ring)
static func _rail_at(ring: bool, a: Vector3, b: Vector3, L: float, s: float) -> Vector3:
	if ring: var ang := s / ToyLiving.CHANDELIER_R; return a + Vector3(cos(ang), 0.0, sin(ang)) * ToyLiving.CHANDELIER_R
	return a.lerp(b, clampf(s / maxf(L, 0.01), 0.0, 1.0))
static func _rail_pt(k: Dictionary) -> Vector3: return _rail_at(bool(k.rr), k.ra, k.rb, float(k.rlen), float(k.rs))
## the rail's way there (along the floor)
static func _rail_dir(k: Dictionary) -> Vector3:
	if bool(k.rr): var ang := float(k.rs) / ToyLiving.CHANDELIER_R; return Vector3(-sin(ang), 0.0, cos(ang))
	var d: Vector3 = (k.rb as Vector3) - (k.ra as Vector3); return Vector3(d.x, 0.0, d.z).normalized()
## the point of the rail nearest p (as s)
static func _near_s(k: Dictionary, p: Vector3) -> float:
	var a: Vector3 = k.ra
	if bool(k.rr): return fposmod(atan2(p.z - a.z, p.x - a.x), TAU) * ToyLiving.CHANDELIER_R
	var b: Vector3 = k.rb; var ab := Vector2(b.x - a.x, b.z - a.z); var L := float(k.rlen)
	return clampf(Vector2(p.x - a.x, p.z - a.z).dot(ab) / maxf(L, 0.01), 0.0, L)
## from s0 to s1 along a rail (the shorter way round the ring)
static func _rail_d(k: Dictionary, s0: float, s1: float) -> float:
	if bool(k.rr): return wrapf(s1 - s0, -float(k.rlen) * 0.5, float(k.rlen) * 0.5)
	return s1 - s0
## its bar slides toward s at v m/s, never within BAR_GAP of another bar on its rail
static func _slide(e: Enemies.Foe, s: float, v: float, dt: float) -> void:
	var k := e.k; var s0 := float(k.rs); var d := _rail_d(k, s0, s)
	var s1 := s0 + clampf(d, -v * dt, v * dt)
	if bool(k.rr): s1 = fposmod(s1, float(k.rlen))
	else: s1 = clampf(s1, 0.0, float(k.rlen))
	for o: Enemies.Foe in _all:
		if is_same(o, e) or str(o.k.get("rail", "")) != str(k.rail): continue
		var gap1 := absf(_rail_d(k, s1, float(o.k.rs))); var gap0 := absf(_rail_d(k, s0, float(o.k.rs)))
		if gap1 < BAR_GAP and gap1 < gap0: s1 = s0; break
	k.rv = _rail_d(k, s0, s1) / maxf(dt, 0.001); k.rs = s1

## the height it hangs at asleep (its feet), under its bar
static func _idle_y(k: Dictionary) -> float: return (k.bw as Vector3).y - float(k.hang_l) - TIP_H

# ---------------- what it does ----------------
static func act(t: ToyFoes, e: Enemies.Foe, dt: float, _dist: float, _to: Vector2, _face_yaw: float) -> void:
	var k := e.k; var p := t.player; var now := WaltzClock.game_t
	if str(k.rail) == "": return
	var st := str(k.mst)
	if e.alert and st == "idle": k.mst = "hunt"; st = "hunt"
	_springs(k, dt)
	# its bar along its rail: asleep, wandering; awake, to the point nearest you; dropping, on the floor: still
	var tgt := float(k.rs)
	if st == "idle":
		var sw := float(k.rs0) + PATROL * float(k.rlen) * sin(float(k.t) * 0.21 + float(k.pat_ph))
		tgt = sw if bool(k.rr) else clampf(sw, 0.0, float(k.rlen))
	elif st == "hunt": tgt = _near_s(k, p.pos)
	_slide(e, tgt, SLIDE * (0.5 if st == "idle" else LivingFoes.quick(e)), dt)
	var hub := _rail_pt(k) - Vector3(0.0, HOOK, 0.0); var dW: Vector3 = hub - (k.bw as Vector3); k.bw = hub
	# it keeps where it is as its bar moves (it lags its bar and swings); where it means to be
	var off: Vector3 = (k.off as Vector3) - Vector3(dW.x, 0.0, dW.z); var ov: Vector3 = k.ov
	var goal_off := Vector3.ZERO; var goal_y := _idle_y(k); var free := true
	match st:
		"hunt":
			var to := Vector3(p.pos.x - hub.x, 0.0, p.pos.z - hub.z); var past := maxf(0.0, to.length() - OFF_MAX)
			if past > 0.0: to = to.normalized() * OFF_MAX
			goal_off = to; goal_y = minf(goal_y, p.pos.y + DROP.len + past * 0.8)
		"drop": var l: Vector3 = k.land; goal_off = Vector3(l.x - hub.x, 0.0, l.z - hub.z); goal_y = minf(goal_y, l.y + DROP.len)
		_: free = false
	var fy := float(k.fy)
	if free:
		var L := maxf(hub.y - (fy + TIP_H), 2.0); var w := maxf(sqrt(9.8 / L), 0.8 if st == "idle" else 1.4); var z := 0.2 if st == "idle" else 0.6
		ov += ((goal_off - off) * w * w - ov * (2.0 * z * w)) * dt
		var top := 6.0 if st == "idle" else float(e.T.speed) * LivingFoes.quick(e) * (1.8 if st == "drop" else 1.0)
		if ov.length() > top: ov = ov.normalized() * top
		var at := Vector3(hub.x + off.x, fy, hub.z + off.z)
		var mv: Array = Phys.move_xz(at, ov.x * dt, ov.z * dt, e.R, e.H, 0.0); var np := LivingFoes.held(at, mv[0], ov.x * dt, ov.z * dt, e.R, e.H)
		if bool(mv[1]): ov *= 0.5
		off = Vector3(np.x - hub.x, 0.0, np.z - hub.z)
	else: ov = Vector3.ZERO
	if st == "fall":   # the drop: straight down onto the ring, over it
		var l: Vector3 = k.land; var f := clampf(1.0 - (fy - l.y) / DROP.len, 0.0, 1.0)
		off = off.lerp(Vector3(l.x - hub.x, 0.0, l.z - hub.z), maxf(f, 0.35))
	if off.length() > OFF_MAX + 3.0: off = off.normalized() * (OFF_MAX + 3.0)   # (its strings will not stretch: dragged)
	var lim := ToyLiving.HALF - 1.5
	var x := clampf(hub.x + off.x, -lim, lim); var zz := clampf(hub.z + off.z, -lim, lim); off = Vector3(x - hub.x, 0.0, zz - hub.z)
	# its height: paid out and reeled in; never into what is under it
	var gy := Phys.ground_at(x, fy + 0.3, zz, 0.45)
	match st:
		"fall":
			fy -= FALL * dt
			if fy <= float((k.land as Vector3).y): fy = float((k.land as Vector3).y); k.fy = fy; k.off = off; k.ov = ov; e.pos = Vector3(x, fy, zz); _land(t, e); return
		"slack", "whirl": fy = maxf(gy, minf(fy, gy + 0.02))
		_:
			goal_y = maxf(goal_y, gy + 0.05)
			fy = move_toward(fy, goal_y, (DOWN * (1.6 if st == "drop" else 1.0) if goal_y < fy else UP) * dt)
			fy += float(k.fvy) * dt; k.fvy = float(k.fvy) * exp(-dt * 5.0)
			fy = clampf(fy, gy, _idle_y(k) + 0.6)
	k.off = off; k.ov = ov; k.fy = fy; e.pos = Vector3(x, fy, zz)
	k.reach = Vector2(off.x, off.z).length() + 1.6   # (Enemies.raycast: its strings reach this far from it)
	k.slack = move_toward(float(k.slack), 1.0 if st == "slack" else 0.0, dt * (4.0 if st == "slack" else 1.0))
	# which way it faces: you, awake; spinning in its whirl; asleep, round as it dances
	if st == "whirl" and float(k.spin_until) > 0.0: k.face = float(k.face) + 11.0 * dt
	elif e.alert:
		var want := atan2(p.pos.x - x, p.pos.z - zz); k.face = rotate_toward(float(k.face), want, 2.2 * dt)
	else: k.face = float(k.face) + 0.18 * sin(float(k.t) * 0.3 + float(k.pat_ph)) * dt
	k.bface = rotate_toward(float(k.bface), float(k.face), 1.4 * dt)
	if not e.alert or p.hp <= 0.0: return
	match st:
		"hunt":
			if str(k.verb) == "juggle": _juggle_tick(t, e)
			elif str(k.verb) == "" and not LivingFoes.resting(e): _choose(t, e)
		"drop":
			if LivingFoes.due(e):
				k.mst = "fall"; k.shake = 0.0
				LivingFx.sfx_near("toy_mar_whirl", e.pos + Vector3(0.0, 2.0, 0.0), 0.55, 0.1, 1.5)
		"slack":
			if now >= float(k.slack_until):
				if LivingFoes.near(e.pos, WHIRL.r + 1.0, 3.0): _start_whirl(e)
				else: k.mst = "hunt"
		"whirl": _whirl_tick(e)

## its next move, awake and rested: the drop when it is right over you, the whirl when you are beside it, else juggling
static func _choose(t: ToyFoes, e: Enemies.Foe) -> void:
	var k := e.k; var p := t.player
	var dh := Vector2(p.pos.x - e.pos.x, p.pos.z - e.pos.z).length(); var dy := e.pos.y - p.pos.y
	if dh < DROP_UNDER and dy > 1.0 and dy < DROP.len + 1.2 and Phys.ground_at(p.pos.x, e.pos.y + 0.2, p.pos.z, 0.4) <= p.pos.y + 0.6:
		_start_drop(t, e); return
	if absf(dy) < 1.5 and dh < WHIRL.r + 0.8: _start_whirl(e); return
	var n := _balls(k)
	if n > 0 and e.los and LivingShots.out(e, "ball") == 0 and _hands_mid(e).distance_to(LivingFoes.you()) < float(JUGGLE.range):
		LivingFoes.start(e, "juggle", 0, 1.0, "glint", _hands_mid(e), 0.6)
		k.jn = n; k.jt = 0
		LivingFx.sfx_near("toy_mar_juggle", _hands_mid(e), 0.4, 0.2, 1.2)

## how many balls it juggles: one fewer for a hand's string cut, none once both are (its hands hang limp: nothing throws them;
## the guide's table: "cut the hand strings")
static func _balls(k: Dictionary) -> int:
	if bool(k.cut[1]) and bool(k.cut[2]): return 0
	return int(JUGGLE.balls) - int(k.cut[1]) - int(k.cut[2])

static func _start_drop(t: ToyFoes, e: Enemies.Foe) -> void:
	var k := e.k; var p := t.player
	var land := Vector3(p.pos.x, 0.0, p.pos.z); var nf := int(k.cut[3]) + int(k.cut[4])
	if nf > 0: var a := LivingFoes.rng.randf_range(0.0, TAU); land += Vector3(cos(a), 0.0, sin(a)) * FOOT_OFF * nf
	var lim := ToyLiving.HALF - 1.5; land.x = clampf(land.x, -lim, lim); land.z = clampf(land.z, -lim, lim)
	land.y = Phys.ground_at(land.x, p.pos.y + 0.5, land.z, 0.3)
	k.land = land; k.mst = "drop"; k.shake = 1.0
	LivingFoes.start(e, "drop", 0, 0.75, "ring", land, DROP_R)
	LivingFx.sfx_near("toy_mar_clack", e.pos + Vector3(0.0, 2.0, 0.0), 0.5, 0.1, 1.2)

## down on the ring: 40 if you are in it, a thud; a bar on the floor, slumped
static func _land(t: ToyFoes, e: Enemies.Foe) -> void:
	var k := e.k; var at: Vector3 = k.land
	if LivingFoes.reaches(at, DROP_R, 3.0): LivingFoes.hit_you(e, float(DROP.dmg), at, 5.0)
	LivingFoes.thud(at, 0.35, 14.0)
	LivingFx.sfx_near("toy_lv_hit_wood", at, 1.0, 0.05, 0.72); LivingFx.sfx_near("toy_mar_clack", at, 0.9, 0.05, 0.9)
	if t.brk != null: LivingBreak.chips(t.brk, at + Vector3(0.0, 0.1, 0.0), Vector3.UP, "wood", Color(WOOD_C), false, 40.0)
	LivingFoes.done(e, SLACK_BARS)
	k.mst = "slack"; k.slack_until = WaltzClock.game_t + SLACK_BARS * WaltzClock.BAR; k.fvy = 0.0

static func _start_whirl(e: Enemies.Foe) -> void:
	var k := e.k
	LivingFoes.start(e, "whirl", 0, 0.75, "ring", e.pos, WHIRL.r)
	k.mst = "whirl"; k.spin_until = -1.0

## its whirl: arms out till its beat, then two bars round and round: 15 on each beat you are within reach
static func _whirl_tick(e: Enemies.Foe) -> void:
	var k := e.k
	if float(k.spin_until) < 0.0:
		if not LivingFoes.due(e): return
		k.spin_until = float(k.strike) + WHIRL_BARS * WaltzClock.BAR; k.beat = LivingFoes.beat_n() - 1; k.wbar = -1
	if LivingFoes.new_beat(e):
		if LivingFoes.reaches(e.pos, WHIRL.r, 3.0): LivingFoes.hit_you(e, float(WHIRL.dmg), e.pos, 4.0); LivingFx.sfx_near("toy_mar_clack", e.pos + Vector3(0.0, 1.8, 0.0), 0.7, 0.05)
	var b := LivingFoes.bar_n()
	if b != int(k.wbar): k.wbar = b; LivingFx.sfx_near("toy_mar_whirl", e.pos + Vector3(0.0, 1.8, 0.0), 0.85, 0.3)
	if WaltzClock.game_t >= float(k.spin_until): LivingFoes.done(e, 1.0); k.mst = "hunt"; k.spin_until = -1.0

## its juggling: the glint at its hands; from its beat, a ball lobbed at you on each beat, one from each hand by turns
static func _juggle_tick(t: ToyFoes, e: Enemies.Foe) -> void:
	var k := e.k
	if _balls(k) <= 0: LivingFoes.done(e, 1.0); return
	LivingFx.tel_move(int(k.tel), _hands_mid(e))
	if not LivingFoes.due(e): return
	var n := mini(int(k.jn), _balls(k))
	if int(k.jt) < n and WaltzClock.game_t >= float(k.strike) + int(k.jt) * WaltzClock.BEAT:
		_throw(t, e, int(k.jt)); k.jt = int(k.jt) + 1
	if int(k.jt) >= n: LivingFoes.done(e, 2.5)

## a ball lobbed from a hand at you (a little ahead of where you are going; wide with its head's string cut)
static func _throw(t: ToyFoes, e: Enemies.Foe, j: int) -> void:
	var k := e.k; var p := t.player; var hs := _hands(e)
	var from: Vector3 = hs[j % hs.size()] if not hs.is_empty() else _hands_mid(e)
	var err := AIM_ERR * (3.0 if bool(k.cut[0]) else 1.0)
	var a := LivingFoes.rng.randf_range(0.0, TAU); var r := LivingFoes.rng.randf_range(0.0, err)
	# a lob, always: tossed up (higher the farther it goes, over you if you are above it), then falling onto you; led by
	# half your way over its flight
	var g := float(LivingShots.BALL.g); var tgt := p.pos + Vector3(0.0, 0.9, 0.0)
	var dh := Vector2(tgt.x - from.x, tgt.z - from.z).length(); var up := maxf(maxf(1.2, 0.25 * dh), tgt.y - from.y + 1.0)
	var t_up := sqrt(2.0 * up / g); var T := t_up + sqrt(2.0 * maxf(from.y + up - tgt.y, 0.05) / g)
	var aim := tgt + Vector3(cos(a) * r, 0.0, sin(a) * r) + Vector3(p.vel.x, 0.0, p.vel.z) * T * 0.5
	var v := Vector3((aim.x - from.x) / T, g * t_up, (aim.z - from.z) / T)
	LivingShots.fire("ball", e, from, v, {"dmg": float(JUGGLE.dmg), "col": j % 3})
	LivingFx.sfx_near("toy_mar_juggle", from, 0.8, 0.05)

## its hands in the room (those whose strings hold: they throw), and between them
static func _hands(e: Enemies.Foe) -> Array:
	var out: Array = []
	for i in 2:
		if not bool(e.k.cut[1 + i]): out.push_back(_to_room(e, _hand_at(e, i)))
	return out
static func _hands_mid(e: Enemies.Foe) -> Vector3: return _to_room(e, (_hand_at(e, 0) + _hand_at(e, 1)) * 0.5)
## (its frame is the room's, moved to its feet: it never turns its node, only its body)
static func _to_room(e: Enemies.Foe, p: Vector3) -> Vector3: return e.pos + p * e.scale

## springs: its bar's kick back to rest, a hit's jolt fading, its bar's shake before a drop
static func _springs(k: Dictionary, dt: float) -> void:
	var kv: Vector3 = k.kick_v; var kk: Vector3 = k.kick
	kv += (-kk * 90.0 - kv * 7.0) * dt; kk += kv * dt; k.kick_v = kv; k.kick = kk
	k.jolt = maxf(0.0, float(k.jolt) - dt * 3.0)

# ---------------- a hit ----------------
## a string's hit cuts it (never its health); a body or head's, x0.6 (Guns: the part's mult)
static func took(t: ToyFoes, e: Enemies.Foe, dmg: float, at: Vector3, _dir: Vector3, _weak: bool, part: Dictionary, _cause: String) -> float:
	if not part.has("str"): return dmg
	var i := int(part.str)
	if bool(e.k.cut[i]): return -1.0
	_cut(t, e, i, at)
	if int(e.k.ncut) >= STRINGS.size():
		e.hp = 0.0; t.en.kill(e, false, null); return 0.0   # (all five: it falls; damage() tells the shot it broke it)
	LivingFoes.wake(t, e); e.k.reveal = 1.5
	return -1.0

## a string cut at `at`: its snap, its ends (the bar's end hangs down as long as it was above the cut, a few metres at
## most; the limb's trails), what it held limp, the bar's kick
static func _cut(t: ToyFoes, e: Enemies.Foe, i: int, at: Vector3) -> void:
	var k := e.k; k.cut[i] = true; k.ncut = int(k.ncut) + 1; k.cut_t[i] = WaltzClock.game_t
	for p: Dictionary in e.parts:
		if int(p.get("str", -1)) == i: p.off = true
	var top := _to_room(e, _bar_pt(e, i)); k.stub[i] = clampf(top.distance_to(at), 0.6, 5.0)
	LivingFx.sfx_near("toy_mar_snap", at, 0.9, 0.02, SNAP_P[i] * LivingFoes.fx_rng.randf_range(0.97, 1.03))
	var kv: Vector3 = k.kick_v; k.kick_v = kv + Vector3(LivingFoes.rng.randf_range(-1.2, 1.2), 0.0, LivingFoes.rng.randf_range(-1.2, 1.2) - 1.5)   # (the bar kicked: its other strings with it, the game's numbers, L-33)
	k.fvy = float(k.fvy) + 1.6   # (it bobs up as the bar lifts)
	if t.brk != null and t.brk._made < ToyBreak.BURST:
		for j in 4: t.brk.bit(at, Color("efe6d2"), 0.5, Vector3(LivingFoes.fx_rng.randf_range(-1.5, 1.5), LivingFoes.fx_rng.randf_range(0.5, 2.5), LivingFoes.fx_rng.randf_range(-1.5, 1.5)), 0.025, 0.012, 6.0)
	if str(k.verb) == "juggle" and _balls(k) <= 0: LivingFoes.done(e, 1.0)

## hurt and not broken: a twitch
static func hurt(_t: ToyFoes, e: Enemies.Foe) -> void: e.k.jolt = 1.0

## broken: its balls in the air let go
static func gone(_t: ToyFoes, e: Enemies.Foe) -> void: LivingShots.drop(e)

# ---------------- its pose ----------------
static func pose(_t: ToyFoes, e: Enemies.Foe, dt: float) -> void:
	var k := e.k
	if str(k.rail) == "": return
	var st := str(k.mst); var bf := WaltzClock.beat_f() + float(k.dph); var bi := floori(bf); var fr := bf - bi
	var down := posmod(bi, WaltzClock.BEATS) == 0; var lift := sin(PI * fr) * (1.0 if down else 0.45)
	var leg := posmod(floori(bf / WaltzClock.BEATS), 2)   # (which leg steps, by turns a bar)
	var verb := str(k.verb); var winding := verb != "" and not LivingFoes.due(e)
	var slump := 0.0
	# its limbs, as its move has them: [shoulder x, shoulder out, elbow] each arm, [hip x, hip out, knee] each leg, neck
	var arm := [Vector3(-0.3, 0.22, -0.5), Vector3(-0.3, 0.22, -0.5)]; var lg := [Vector3.ZERO, Vector3.ZERO]; var nk := Vector3.ZERO
	match st:
		"slack":
			slump = float(k.slack); nk = Vector3(0.65, 0.0, 0.18)
			arm = [Vector3(-0.15, 0.08, -0.15), Vector3(-0.15, 0.08, -0.15)]; lg = [Vector3(-1.0, 0.12, 1.8), Vector3(-1.0, 0.12, 1.8)]
		"whirl":
			var o := 1.5 if float(k.spin_until) > 0.0 else clampf(1.0 - LivingFoes.left(e) / WaltzClock.BAR, 0.3, 1.0) * 1.5
			arm = [Vector3(0.0, o, -0.05), Vector3(0.0, o, -0.05)]; lg = [Vector3(0.0, 0.05, 0.1), Vector3(0.0, 0.05, 0.1)]
		"drop":   # spread like a pouncing frog, the bar shaking
			arm = [Vector3(-0.35, 1.25, -0.4), Vector3(-0.35, 1.25, -0.4)]; lg = [Vector3(-0.3, 0.35, 0.6), Vector3(-0.3, 0.35, 0.6)]; nk = Vector3(0.25, 0.0, 0.0)
		"fall": arm = [Vector3(0.0, 2.3, -0.1), Vector3(0.0, 2.3, -0.1)]; lg = [Vector3(0.05, 0.08, 0.0), Vector3(0.05, 0.08, 0.0)]
		_:
			if verb == "juggle":   # forearms up before it, its hands going by turns
				var u := WaltzClock.now() * 6.0
				arm = [Vector3(-0.5, 0.45, -1.2 + 0.2 * sin(u)), Vector3(-0.5, 0.45, -1.2 - 0.2 * sin(u))]
				nk = Vector3(-0.2, 0.0, 0.0)
			else:   # the dance: a waltz step, a leg lifted on each beat (more on the bar's first), arms swinging
				var sw := sin(bf * TAU / 3.0)
				arm = [Vector3(-0.3 - 0.35 * sw, 0.28 + 0.2 * lift, -0.45 - 0.35 * lift), Vector3(-0.3 + 0.35 * sw, 0.28 + 0.2 * lift, -0.45 - 0.35 * lift)]
				for i in 2:
					var me := (i == leg); lg[i] = Vector3(-0.6 * lift if me else -0.08 * lift, 0.06, 1.1 * lift if me else 0.1 * lift)
				nk = Vector3(0.06 * lift, 0.0, 0.12 * sw)
	if float(k.jolt) > 0.0:
		var j := float(k.jolt); var ph := WaltzClock.game_t * 31.0
		for i in 2: var a: Vector3 = arm[i]; arm[i] = a + Vector3(0.5 * j * sin(ph + i), 0.3 * j * cos(ph * 0.7 + i), 0.0)
		nk += Vector3(0.2 * j * sin(ph * 1.3), 0.0, 0.0)
	# the body: turned its way; over what holds it as strings go; hanging along its strings' pull (their swing)
	var Bf := Basis(Vector3.UP, float(k.face))
	var tq := Quaternion.IDENTITY; var ncut := int(k.ncut)
	if ncut > 0 and ncut < STRINGS.size():
		var S := Vector3.ZERO; var n := 0
		for i in STRINGS.size():
			if not bool(k.cut[i]): S += SUP[i]; n += 1
		S /= float(n); var v := COM - S
		if v.y > -0.05 and absf(v.x) < 0.02: v.x += 0.05   # (hanging by a knee: over to one side, then down)
		tq = Quaternion.IDENTITY.slerp(Quaternion(v.normalized(), Vector3.DOWN), HANG_W[ncut])
	var cq: Quaternion = k.tq; cq = cq.slerp(tq, 1.0 - exp(-4.0 * dt)) if dt > 0.0 else tq; k.tq = cq
	var S2 := Vector3.ZERO; var n2 := 0
	for i in STRINGS.size():
		if not bool(k.cut[i]): S2 += SUP[i]; n2 += 1
	S2 = S2 / float(n2) if n2 > 0 else PELVIS
	var Bc := Basis(cq); var Tc := Transform3D(Bc, S2 - Bc * S2)
	var hub: Vector3 = k.bw; var lean := Basis.IDENTITY
	if st == "idle" or st == "hunt" or st == "drop":
		var up := (hub - (e.pos + Vector3(0.0, 2.0, 0.0))).normalized()
		if up.dot(Vector3.UP) > 0.2: lean = Basis(Quaternion.IDENTITY.slerp(Quaternion(Vector3.UP, up), 0.75))
	var Tl := Transform3D(lean, PELVIS - lean * PELVIS)
	var bob := 0.07 * lift * (1.0 if (st == "idle" or (st == "hunt" and verb == "")) else 0.0) - 0.38 * slump
	var R := Transform3D(Basis.IDENTITY, Vector3(0.0, bob, 0.0)) * Tl * Transform3D(Bf, Vector3.ZERO) * Tc
	(k.root as Node3D).transform = R
	# the limbs: as posed; pulled toward their strings as it hangs by fewer; limp and swinging where cut
	var Rinv := R.basis.inverse(); var w: float = HANG_W[clampi(ncut, 0, 5)]; var bt := _bar_xf(e)
	(k.nk as Node3D).rotation = nk
	if bool(k.cut[0]): (k.nk as Node3D).rotation = Vector3(0.8, 0.25 * _swing(k, 0), 0.3 + 0.2 * _swing(k, 0))
	elif w > 0.0: _aim(k.nk, Vector3.UP, Rinv * (bt * BAR_PTS[0] - R * NECK), nk, w)
	for i in 2:
		var s := 1.0 if i == 0 else -1.0; var a: Vector3 = arm[i]; var l: Vector3 = lg[i]
		var sh: Node3D = k.sh[i]; var el: Node3D = k.el[i]; var hp: Node3D = k.hp[i]; var kn: Node3D = k.kn[i]
		var arm_rot := Vector3(a.x, 0.0, a.y * s); var hip_rot := Vector3(l.x, 0.0, l.y * s)
		if bool(k.cut[1 + i]): _limp(sh, Rinv, _swing(k, 1 + i)); el.rotation = Vector3(-0.12, 0.0, 0.0)
		else:
			if w > 0.0: _aim(sh, Vector3.DOWN, Rinv * (bt * BAR_PTS[1 + i] - R * sh.position), arm_rot, w)
			else: sh.rotation = arm_rot
			el.rotation = Vector3(a.z * (1.0 - w), 0.0, 0.0)
		if bool(k.cut[3 + i]): _limp(hp, Rinv, _swing(k, 3 + i)); kn.rotation = Vector3(0.1, 0.0, 0.0)
		else:
			if w > 0.0: _aim(hp, Vector3.DOWN, Rinv * (bt * BAR_PTS[3 + i] - R * hp.position), hip_rot, w)
			else: hp.rotation = hip_rot
			kn.rotation = Vector3(l.z * (1.0 - w * 0.7), 0.0, 0.0)
	_place_bar(e, bt)
	_juggle_balls(e)
	_strings(e)

## a joint turned so its limb (along `along` from it) points toward `to` (in its parent's frame), w of the way from its pose
static func _aim(n: Node3D, along: Vector3, to: Vector3, posed: Vector3, w: float) -> void:
	var pb := Basis.from_euler(posed)
	if to.length() < 0.01: n.basis = pb; return
	var q := Quaternion(along, to.normalized())
	n.basis = Basis(Quaternion(pb).slerp(q, w))
## a limb whose string is cut: hanging straight down in the room, swinging
static func _limp(n: Node3D, Rinv: Basis, sw: float) -> void:
	var d := (Rinv * Vector3.DOWN).normalized()
	n.basis = Basis(Quaternion(Vector3.DOWN, d)) * Basis(Vector3.RIGHT, sw)
## a cut end's swing (radians): out and back, less and less
static func _swing(k: Dictionary, i: int) -> float:
	var u := WaltzClock.game_t - float(k.cut_t[i]); return 0.45 * exp(-u * 0.7) * sin(u * 3.1 + i)

## its bar where its ring is on the rail (its frame in its toy's, which is the room's moved to its feet): turned its way,
## tilted toward where its strings pull, kicked by a cut, shaking before a drop, rocking a little to the dance
static func _bar_xf(e: Enemies.Foe) -> Transform3D:
	var k := e.k; var hub: Vector3 = k.bw; var ringp := hub + Vector3(0.0, HOOK, 0.0)
	var off: Vector3 = k.off; var L := maxf(hub.y - (e.pos.y + TIP_H), 2.0)
	var tilt := Vector3(off.z, 0.0, -off.x) / L * 0.35   # (pulled over toward its puppet)
	var kick: Vector3 = k.kick; var sh := float(k.shake); var g := WaltzClock.game_t
	var shake := Vector3(sin(g * 47.0), 0.0, cos(g * 39.0)) * 0.05 * sh
	var rock := Vector3(0.0, 0.0, 0.05 * sin(WaltzClock.beat_f() * TAU / 3.0)) if str(k.mst) == "idle" else Vector3.ZERO
	var B := Basis.from_euler(tilt + kick + shake) * Basis(Vector3.UP, float(k.bface)) * Basis.from_euler(rock)
	if k.has("bsw"):   # (broken: swinging on its ring, less and less)
		var u := float(k.get("dt", 0.0)); B = Basis(Vector3.RIGHT, float(k.bsw) * exp(-u * 0.75) * sin(u * 2.4)) * B
	return Transform3D(B, ringp - e.pos)
## a string's point on the bar (in its toy's frame)
static func _bar_pt(e: Enemies.Foe, i: int) -> Vector3: return _bar_xf(e) * (BAR_PTS[i] + Vector3(0.0, -HOOK, 0.0))
static func _place_bar(e: Enemies.Foe, bt: Transform3D) -> void:
	var k := e.k
	(k.bar_n as Node3D).transform = bt
	var d := _rail_dir(k); (k.ring_n as Node3D).transform = Transform3D(Basis(Vector3.UP, atan2(d.x, d.z)), bt.origin)

## a hand's middle, a knee's string point, the cap's tip: posed, in its toy's frame
static func _hand_at(e: Enemies.Foe, i: int) -> Vector3:
	var k := e.k; return (k.root as Node3D).transform * ((k.sh[i] as Node3D).transform * ((k.el[i] as Node3D).transform * HAND_PT))
static func _knee_at(e: Enemies.Foe, i: int) -> Vector3:
	var k := e.k; return (k.root as Node3D).transform * ((k.hp[i] as Node3D).transform * ((k.kn[i] as Node3D).transform * KNEE_PT))
static func _tip_at(e: Enemies.Foe) -> Vector3:
	var k := e.k; return (k.root as Node3D).transform * ((k.nk as Node3D).transform * CAP_TIP)
static func _body_pt(e: Enemies.Foe, i: int) -> Vector3:
	match i:
		0: return _tip_at(e)
		1: return _hand_at(e, 0)
		2: return _hand_at(e, 1)
		3: return _knee_at(e, 0)
	return _knee_at(e, 1)

## the balls it juggles while it winds up (a cascade over its hands; with one hand, a fountain over it); one fewer at each
## throw
static func _juggle_balls(e: Enemies.Foe) -> void:
	var k := e.k; var jb: Array = k.jb
	var show := 0
	if str(k.verb) == "juggle" and e.alive: show = mini(int(k.jn), _balls(k)) - int(k.jt)
	var hl := _hand_at(e, 0); var hr := _hand_at(e, 1); var both := not bool(k.cut[1]) and not bool(k.cut[2])
	var one := hl if not bool(k.cut[1]) else hr; var fwd := Vector3(sin(float(k.face)), 0.0, cos(float(k.face)))
	for j in 3:
		var mi: MeshInstance3D = jb[j]
		if j >= show: mi.visible = false; continue
		mi.visible = true; mi.scale = Vector3.ONE * 0.75   # (held: smaller than the ball it throws, which you must see coming)
		var u := fposmod(WaltzClock.now() * 1.6 + float(j) / maxf(float(show), 1.0), 1.0)
		var p: Vector3
		if both:   # (a cascade: over from one hand to the other, out before its face)
			var h := fposmod(u * 2.0, 1.0); var a0 := hl if u < 0.5 else hr; var a1 := hr if u < 0.5 else hl; var arc := 4.0 * h * (1.0 - h)
			p = a0.lerp(a1, h) + Vector3(0.0, 0.18 + 1.1 * arc, 0.0) + fwd * (0.15 + 0.3 * arc)
		else:
			var arc := 4.0 * u * (1.0 - u); p = one + Vector3(0.0, 0.18 + 1.0 * arc, 0.0) + fwd * (0.15 + 0.25 * arc) + Vector3(0.15 * sin(u * TAU), 0.0, 0.0)
		mi.position = p

# ---------------- its strings ----------------
## each string from its bar point to its body point (sagging while slack); a cut one's ends: from the bar, hanging as long
## as it was above the cut (a few metres at most), and a short end trailing from the limb, both swinging. Its parts (the
## shots' capsules) follow: each string's, the body's and the head's
static func _strings(e: Enemies.Foe) -> void:
	var k := e.k; var im: ImmediateMesh = k.im; im.clear_surfaces()
	var segs: Array = []; var slack := float(k.slack); var R: Transform3D = (k.root as Node3D).transform
	for i in STRINGS.size():
		var top := _bar_pt(e, i)
		if not bool(k.cut[i]):
			var bot := _body_pt(e, i)
			if slack > 0.01:
				var d := bot - top; var side := Vector3(cos(i * 1.257), 0.0, sin(i * 1.257)); var prev := top
				for j in range(1, 9):
					var u := j / 8.0; var q := top + d * u + side * (SAG * slack * sin(PI * pow(u, 3.0)))
					segs.push_back([prev, q]); prev = q
			else: segs.push_back([top, bot])
			for p: Dictionary in e.parts:
				if int(p.get("str", -1)) == i: p.o = bot; p.o2 = top; p.r = STRING_SLACK_R if slack > 0.5 else STRING_R
		else:
			var sw := _swing(k, i); var dn := Vector3(sin(sw) * 0.6, -cos(sw), sin(sw) * 0.8).normalized()
			segs.push_back([top, top + dn * float(k.stub[i])])
			if e.alive: var b := _body_pt(e, i); segs.push_back([b, b + Vector3(-dn.x, dn.y, dn.z) * 0.8])
	for p: Dictionary in e.parts:
		match str(p.id):
			"body": p.o = R * Vector3(0.0, 1.55, 0.0)
			"head": p.o = R * ((k.nk as Node3D).transform * Vector3(0.0, 0.32, 0.0))
	if segs.is_empty(): return
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	im.surface_set_color(Color(LivingShots.STRING_C, 0.0)); im.surface_set_uv(Vector2(0.0, 0.7)); im.surface_set_uv2(Vector2.ZERO)
	for s: Array in segs: _prism(im, s[0], s[1], STRING_W)
	im.surface_end()

## a thin three-sided rod from a to b (a string's piece)
static func _prism(im: ImmediateMesh, a: Vector3, b: Vector3, r: float) -> void:
	var d := b - a; var L := d.length()
	if L < 0.001: return
	d /= L
	var u := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized(); var v := d.cross(u)
	for j in 3:
		var a0 := TAU * j / 3.0; var a1 := TAU * (j + 1) / 3.0
		var o0 := (u * cos(a0) + v * sin(a0)) * r; var o1 := (u * cos(a1) + v * sin(a1)) * r
		im.surface_set_normal((o0 + o1).normalized())
		im.surface_add_vertex(a + o0); im.surface_add_vertex(b + o0); im.surface_add_vertex(b + o1)
		im.surface_add_vertex(a + o0); im.surface_add_vertex(b + o1); im.surface_add_vertex(a + o1)

# ---------------- broken ----------------
## all its strings cut (or its body shot through): those left snap one after another, quick; it falls, flailing
static func fell(_b: ToyBreak, e: Enemies.Foe, _weak: bool, d: Vector3) -> void:
	var k := e.k; k.dead = "heap"
	var q: Array = []; var n := 0
	for i in STRINGS.size():
		if bool(k.cut[i]): continue
		q.push_back([0.05 + 0.07 * n, i]); n += 1
		k.cut[i] = true; k.cut_t[i] = WaltzClock.game_t + 0.05 + 0.07 * (n - 1)
		k.stub[i] = clampf(_to_room(e, _bar_pt(e, i)).distance_to(_to_room(e, _body_pt(e, i))) * 0.3, 0.8, 4.0)
	k.snapq = q; k.ncut = STRINGS.size()
	var ov: Vector3 = k.get("ov", Vector3.ZERO)
	k.fv = Vector3(ov.x * 0.5 + d.x * 1.2, maxf(float(k.get("fvy", 0.0)), 0.0) + 0.6, ov.z * 0.5 + d.z * 1.2)
	k.land_t = -1.0; k.spin = LivingFoes.fx_rng.randf_range(-2.2, 2.2); k.tumble = 0.0; k.side = 1.0 if LivingFoes.fx_rng.randf() < 0.5 else -1.0
	k.bsw = 0.32; k.mst = "broken"; k.slack = 0.0
	for mi: MeshInstance3D in k.jb: mi.visible = false
	k.fall_xf = (k.root as Node3D).transform

static func dying(b: ToyBreak, e: Enemies.Foe, dt: float) -> bool:
	var k := e.k; var u := float(k.dt)
	var q: Array = k.snapq
	while not q.is_empty() and u >= float(q[0][0]):
		var i := int(q[0][1]); q.pop_front()
		LivingFx.sfx("toy_mar_snap", 0.8, _to_room(e, _bar_pt(e, i)), SNAP_P[i])
	var land := float(k.land_t)
	if land < 0.0:   # falling: turning over, its arms up, its legs going
		var v: Vector3 = k.fv; v.y -= GRAV * dt; k.fv = v
		var np := e.pos + v * dt; var lim := ToyLiving.HALF - 1.0; np.x = clampf(np.x, -lim, lim); np.z = clampf(np.z, -lim, lim)
		var g := Phys.ground_at(np.x, e.pos.y + 0.5, np.z, 0.45)
		k.face = float(k.face) + float(k.spin) * dt; k.tumble = minf(float(k.tumble) + dt * 0.9, 0.9)
		if np.y <= g:
			np.y = g; k.land_t = u; k.land_v = absf(v.y)
			LivingFx.sfx_near("toy_lv_hit_wood", np, clampf(0.4 + absf(v.y) * 0.03, 0.4, 1.0), 0.05, 0.8)
			LivingFoes.thud(np, minf(0.25, absf(v.y) * 0.012), 10.0)
			if b._made < ToyBreak.BURST: LivingBreak.chips(b, np + Vector3(0.0, 0.3, 0.0), Vector3.UP, "wood", Color(WOOD_C), true, 60.0)
		e.pos = np
		var g2 := WaltzClock.game_t * 9.0; var R := Transform3D(Basis(Vector3.UP, float(k.face)) * Basis(Vector3.RIGHT, float(k.tumble) * 0.6), Vector3.ZERO)
		var Tm := Transform3D(Basis.IDENTITY, PELVIS) * R * Transform3D(Basis.IDENTITY, -PELVIS)
		(k.root as Node3D).transform = Tm; k.fall_xf = Tm
		(k.nk as Node3D).rotation = Vector3(-0.3 + 0.2 * sin(g2), 0.0, 0.2 * cos(g2 * 0.8))
		for i in 2:
			var s := 1.0 if i == 0 else -1.0
			(k.sh[i] as Node3D).rotation = Vector3(0.4 * sin(g2 + i * 2.0), 0.0, s * (2.2 + 0.4 * sin(g2 * 1.3 + i)))
			(k.el[i] as Node3D).rotation = Vector3(-0.4 - 0.3 * sin(g2 * 1.7 + i), 0.0, 0.0)
			(k.hp[i] as Node3D).rotation = Vector3(-0.3 * sin(g2 * 1.1 + i * 3.0), 0.0, s * 0.3)
			(k.kn[i] as Node3D).rotation = Vector3(0.4 + 0.3 * sin(g2 * 1.4 + i), 0.0, 0.0)
	else:   # down: it crumbles in a heap, its joints giving one after another, with clacks
		var c := clampf((u - land) / 0.7, 0.0, 1.0); var ec := c * c * (3.0 - 2.0 * c); var sd := float(k.side)
		for tk: float in [0.12, 0.3, 0.52]:
			if u - land >= tk and u - land - dt < tk: LivingFx.sfx("toy_mar_clack", 0.75 - tk * 0.5, e.pos + Vector3(0.0, 0.4, 0.0), LivingFoes.fx_rng.randf_range(0.85, 1.15))
		var Bh := Basis(Vector3.UP, float(k.face)) * Basis(Vector3.RIGHT, -1.35) * Basis(Vector3.FORWARD, 0.3 * sd)
		var heap := Transform3D(Bh, Vector3(0.0, 0.3, 0.0) - Bh * PELVIS)
		var f0: Transform3D = k.fall_xf
		(k.root as Node3D).transform = f0.interpolate_with(heap, ec)
		(k.nk as Node3D).rotation = Vector3(-0.3, 0.0, 0.2).lerp(Vector3(0.35, 0.7 * sd, 0.3 * sd), ec)
		for i in 2:
			var s := 1.0 if i == 0 else -1.0
			(k.sh[i] as Node3D).rotation = (k.sh[i] as Node3D).rotation.lerp(Vector3(-0.4 + 0.5 * i, 0.0, s * (1.0 + 0.3 * i)), ec * 0.25)
			(k.el[i] as Node3D).rotation = (k.el[i] as Node3D).rotation.lerp(Vector3(-0.7 + 0.4 * i, 0.0, 0.0), ec * 0.25)
			(k.hp[i] as Node3D).rotation = (k.hp[i] as Node3D).rotation.lerp(Vector3(-0.5 - 0.6 * i, 0.0, s * 0.25), ec * 0.25)
			(k.kn[i] as Node3D).rotation = (k.kn[i] as Node3D).rotation.lerp(Vector3(0.9 + 0.5 * i, 0.0, 0.0), ec * 0.25)
	e.g.position = e.pos
	_place_bar(e, _bar_xf(e))
	_strings(e)
	if land >= 0.0 and u - land > 1.2 and u > 5.0:
		LivingBreak.rest(e); return true
	return false
