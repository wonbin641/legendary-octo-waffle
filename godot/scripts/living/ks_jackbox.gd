class_name KsJackbox
extends KsBase
## 깜짝 상자 (1.90.0, the owner's guide §6.4). A tin box 2.3 m on a side, navy with mustard diamonds, brass caps on its
## corners and a brass crank on its right side; inside, a jester on a coiled spring (a red-and-white harlequin tunic, a ruff,
## a big grin, a three-pointed cap with a gold bell on each point) whose arms are scissor lattices ending in boxing gloves.
## Its rule: it plays the waltz, then it pops. Seeing you, it turns its crank: each third of a turn plays one note of the
## music's first two bars (D B A G D, an octave up, as a music box: on the music's own beats), and on the downbeat after the
## fifth note the lid flies open, the jester shoots up to 3.6 m and the gloves fly 7 m down the line to where you stood at
## the last note (strafe on the last beat and they miss). Then it sways three bars, its head open to you (x2), and is
## pressed back in. Two hits on its crank while it cranks jam it: a wrong note, the crank stuck, the lid loose (x0.6) for
## four bars.

const MOTIF := [[0, 0, 62], [0, 1, 71], [1, 0, 69], [1, 1, 67], [1, 2, 62]]   # [bar, beat, midi]: the waltz's bars 1-2 (7.2)
const CRANK_BARS := 2.0
const POP_REACH := 7.0
const POP_TIME := 0.12
const PUNCH := 40.0; const PUNCH_KB := 6.0
const SWAY_BARS := 3.0
const JAM_HITS := 2
const JAM_BARS := 4.0
const BOX_MULT := 0.15; const JAM_MULT := 0.6
const PARTS := [
	{"id": "box", "o": Vector3(0, 1.2, 0), "r": 1.25, "mult": 0.15, "weak": false},
	{"id": "crank", "o": Vector3(1.35, 1.3, 0), "r": 0.35, "mult": 1.0, "weak": false},
	{"id": "head", "o": Vector3(0, 3.6, 0), "r": 0.55, "mult": 2.0, "weak": true, "off": true},
	{"id": "spring", "o": Vector3(0, 2.4, 0), "o2": Vector3(0, 3.1, 0), "r": 0.3, "mult": 1.0, "weak": false, "off": true},
]
const W := 2.3                          # the box: W across, W deep, W high (its lid on top)
const SPRING_IN := 0.35; const SPRING_OUT := 2.35   # the coil's length shut in and out (the jester's head at 3.6 m)
const SPRING_FOOT := 0.3
const HEAD_UP := 0.95                   # its head's middle over the top of the spring
const SHOULDER := Vector3(0.42, 0.42, 0.0)
const SCISSOR := 3.6                    # the lattice's length as drawn (it is scaled to its reach)
const RED := "d62828"; const TIN_DARK := "15265c"

# ---------------- its shape ----------------
## a diamond (a rhombus w across, h high) drawn flat on the face in front of it (its z), raised `d`
static func _diamond(k: ArtKit, c: Vector3, w: float, h: float, d: float) -> void:
	k.at(c); k.extrude(PackedVector2Array([Vector2(0, h * 0.5), Vector2(w * 0.5, 0), Vector2(0, -h * 0.5), Vector2(-w * 0.5, 0)]), d, d * 0.4, 1); k.pop()
static func _box(k: ArtKit) -> void:
	var h := W * 0.5
	k.paint(KeepsakeArt.NAVY, 0.35, 0.34).rbox(Vector3(W, W, W), Vector3(0, h, 0), 0.06, 3)
	k.paint(TIN_DARK, 0.4, 0.5).rbox(Vector3(W + 0.1, 0.12, W + 0.1), Vector3(0, 0.06, 0), 0.04, 2)
	for side in 4:   # (the four sides alike: a big diamond, four small, a red heart in the big one)
		k.at(Vector3.ZERO, Vector3(0, side * PI * 0.5, 0))
		k.paint(KeepsakeArt.MUSTARD, 0.2, 0.4); _diamond(k, Vector3(0, h, h + 0.006), 0.9, 1.2, 0.02)
		for c: Vector2 in [Vector2(-0.68, 0.48), Vector2(0.68, 0.48), Vector2(-0.68, -0.48), Vector2(0.68, -0.48)]:
			_diamond(k, Vector3(c.x, h + c.y, h + 0.006), 0.34, 0.46, 0.02)
		k.paint(RED, 0.1, 0.35); _diamond(k, Vector3(0, h, h + 0.02), 0.42, 0.56, 0.02)
		k.paint(KeepsakeArt.BRASS, 0.85, 0.3)
		k.rbox(Vector3(W - 0.3, 0.07, 0.05), Vector3(0, W - 0.04, h + 0.01), 0.02, 1)   # (the rim the lid sits on)
		k.pop()
	k.paint(KeepsakeArt.BRASS, 0.85, 0.28)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			for y: float in [0.17, W - 0.17]:
				k.rbox(Vector3(0.36, 0.36, 0.36), Vector3(sx * (h - 0.15), y, sz * (h - 0.15)), 0.06, 2)
				k.dome(Vector3(sx * (h + 0.03), y, sz * (h - 0.1)), Vector3(sx, 0, 0), 0.035, -1.0, 6)
				k.dome(Vector3(sx * (h - 0.1), y, sz * (h + 0.03)), Vector3(0, 0, sz), 0.035, -1.0, 6)
	k.at(Vector3(h + 0.02, 1.3, 0), Vector3(0, 0, -PI * 0.5)); k.cyl(0.24, 0.24, 0.04, 20); k.pop()   # (the crank's plate)
## the crank: a shaft out of its plate, an arm, a red wooden knob (it turns about its x)
static func _crank(k: ArtKit) -> void:
	k.paint(KeepsakeArt.BRASS, 0.85, 0.28)
	k.at(Vector3.ZERO, Vector3(0, 0, -PI * 0.5)); k.cyl(0.06, 0.06, 0.26, 12); k.pop()
	k.rbox(Vector3(0.06, 0.62, 0.12), Vector3(0.24, -0.25, 0), 0.03, 2)
	k.ball(Vector3(0.24, 0.0, 0), Vector3.ONE * 0.09, 10, 6)
	k.paint("b5332b", 0.0, 0.45, ArtKit.WOOD); k.at(Vector3(0.27, -0.52, 0), Vector3(0, 0, -PI * 0.5))
	k.lathe(PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.07, 0.01), Vector2(0.09, 0.08), Vector2(0.085, 0.24), Vector2(0.06, 0.3), Vector2(0.0, 0.31)]), 14); k.pop()
## the lid (from its hinge at the back edge: it lies along +z), its trim, its knob and the two hinges
static func _lid(k: ArtKit) -> void:
	var h := W * 0.5
	k.paint(KeepsakeArt.NAVY, 0.35, 0.34).rbox(Vector3(W + 0.08, 0.14, W + 0.08), Vector3(0, 0.07, h), 0.05, 2)
	k.paint(KeepsakeArt.MUSTARD, 0.2, 0.4)
	for i in 4:
		var a := i * PI * 0.5; k.at(Vector3(0, 0.145, h), Vector3(0, a, 0))
		k.rbox(Vector3(W - 0.2, 0.012, 0.09), Vector3(0, 0, h - 0.16), 0.005, 1); k.pop()
	_diamond_flat(k, Vector3(0, 0.15, h), 0.9)
	k.paint(KeepsakeArt.BRASS, 0.85, 0.28).ball(Vector3(0, 0.08, W + 0.1), Vector3(0.1, 0.08, 0.1), 10, 6)
	for sx: float in [-0.6, 0.6]:
		k.at(Vector3(sx, 0.02, 0.0), Vector3(0, 0, PI * 0.5)); k.cyl(0.05, 0.05, 0.32, 10); k.pop()
## a diamond lying flat on the lid
static func _diamond_flat(k: ArtKit, c: Vector3, s: float) -> void:
	k.at(c, Vector3(-PI * 0.5, 0, 0)); k.extrude(PackedVector2Array([Vector2(0, s * 0.5), Vector2(s * 0.5, 0), Vector2(0, -s * 0.5), Vector2(-s * 0.5, 0)]), 0.012, 0.004, 1); k.pop()
	k.paint(RED, 0.1, 0.35); k.at(c + Vector3(0, 0.008, 0), Vector3(-PI * 0.5, 0, 0)); k.extrude(PackedVector2Array([Vector2(0, s * 0.22), Vector2(s * 0.22, 0), Vector2(0, -s * 0.22), Vector2(-s * 0.22, 0)]), 0.012, 0.004, 1); k.pop()
## the coil (a unit high: scaled to its length)
static func _spring(k: ArtKit) -> void:
	var pts := PackedVector3Array(); var turns := 9.0; var n := int(turns * maxf(8.0, 16.0 * k.detail))
	for i in n + 1:
		var u := float(i) / n; var a := u * turns * TAU; pts.push_back(Vector3(cos(a) * 0.3, u, sin(a) * 0.3))
	k.paint("c9ccd2", 0.9, 0.25).tube(pts, 0.045, 6, true)
## the jester's tunic (from the top of the spring up): harlequin red and white, a ruff, gold buttons
static func _torso(k: ArtKit) -> void:
	var prof := [Vector2(0.5, -0.12), Vector2(0.56, 0.02), Vector2(0.5, 0.2), Vector2(0.42, 0.36), Vector2(0.33, 0.52)]
	var cols := 8
	for row in 2:
		var seg := PackedVector2Array([prof[row * 2], prof[row * 2 + 1], prof[row * 2 + 2]])
		for c in cols:
			k.paint(RED if (row + c) % 2 == 0 else KeepsakeArt.WHITE, 0.0, 0.55, ArtKit.CLOTH)
			k.lathe(seg, 4, TAU * c / cols, TAU * (c + 1) / cols)
	k.paint(KeepsakeArt.WHITE, 0.0, 0.6, ArtKit.CLOTH)
	for i in 14:
		var a := TAU * i / 14.0
		k.at(Vector3(cos(a) * 0.33, 0.56, sin(a) * 0.33), Vector3(0, -a, 0.5)); k.ball(Vector3.ZERO, Vector3(0.07, 0.12, 0.13), 8, 5); k.pop()
	k.paint(KeepsakeArt.GOLD, 0.7, 0.3)
	for y: float in [0.05, 0.22, 0.38]:
		var r := 0.56 - y * 0.45; k.ball(Vector3(0, y, r + 0.02), Vector3.ONE * 0.06, 8, 5)
## its head: a big cream face with a grin, a red nose, rosy cheeks, high brows, and its cap of three points with bells
static func _head(k: ArtKit) -> void:
	k.paint(KeepsakeArt.CREAM, 0.0, 0.38, ArtKit.SKIN).ball(Vector3.ZERO, Vector3(0.42, 0.44, 0.4), 20, 14)
	for s: float in [-1.0, 1.0]:
		_face_at(k, Vector3(s * 0.15, 0.08, 0.0)); KeepsakeArt.eye(k, Vector3.ZERO, 0.06, Vector3(0, 0.005, 0)); k.pop()
		_face_at(k, Vector3(s * 0.16, 0.2, 0.0)); k.paint(KeepsakeArt.INK, 0.0, 0.4)
		var pts := PackedVector3Array()
		for i in 6:
			var u := -1.0 + 2.0 * i / 5.0; pts.push_back(Vector3(u * 0.08, 0.035 * (1.0 - u * u), 0.008))
		k.tube(pts, 0.014, 6); k.pop()
		_face_at(k, Vector3(s * 0.25, -0.08, 0.0)); KeepsakeArt.cheek(k, Vector3.ZERO, 0.09, "ef6f6c"); k.pop()
	k.paint("e0302a", 0.1, 0.22).ball(Vector3(0, -0.01, 0.44), Vector3.ONE * 0.075, 12, 8)
	_face_at(k, Vector3(0, -0.15, 0.0))
	k.paint("5c1414", 0.0, 0.6); k.at(Vector3(0, 0.12, 0.004)); k.extrude(_grin(0.24, 0.1, 1.05), 0.02, 0.006, 1); k.pop()
	k.paint(KeepsakeArt.WHITE, 0.0, 0.3); k.rbox(Vector3(0.26, 0.04, 0.02), Vector3(0, 0.0, 0.012), 0.008, 1)
	k.pop()
	k.paint(KeepsakeArt.MUSTARD, 0.2, 0.5, ArtKit.CLOTH); k.at(Vector3(0, 0.26, -0.02), Vector3(-0.25, 0, 0)); k.torus(0.39, 0.06, 24, 6); k.pop()
	var tips := [[Vector3(-0.9, 0.05, -0.05), RED], [Vector3(0.9, 0.05, -0.05), KeepsakeArt.MUSTARD], [Vector3(0.0, 0.55, -0.75), RED]]
	for tp: Array in tips:
		var tip: Vector3 = tp[0]; var base := Vector3(tip.x * 0.15, 0.36, tip.z * 0.15)
		var path := ArtKit.bezier(base, base + Vector3(tip.x * 0.4, 0.5, tip.z * 0.4), tip + Vector3(0, 0.45, 0), tip, 10)
		var rr: Array = []
		for i in path.size(): rr.push_back(lerpf(0.24, 0.035, pow(float(i) / (path.size() - 1), 0.8)))
		k.paint(tp[1], 0.0, 0.55, ArtKit.CLOTH).tube(path, rr, 10)
		k.paint(KeepsakeArt.GOLD, 0.85, 0.25).ball(tip + Vector3(0, -0.06, 0), Vector3.ONE * 0.085, 10, 7)
## a frame on its head's face (a ball 0.42 round its middle): at the point of the face toward o (x across, y up), +z out
static func _face_at(k: ArtKit, o: Vector3) -> void:
	var d := Vector3(o.x, o.y, sqrt(maxf(0.0, 0.17 - o.x * o.x - o.y * o.y))).normalized()
	k.toward(d * 0.415, -d, Vector3.UP)
## a grin: a wide crescent, its horns up
static func _grin(R: float, w: float, sw: float) -> PackedVector2Array:
	var c := ArtKit.crescent(R, w, sw, 16); var out := PackedVector2Array()
	for p in c: out.push_back(Vector2(p.y, -p.x))
	return out
## one arm: a scissor lattice along -z (SCISSOR long as drawn), its joints riveted
static func _scissor(k: ArtKit) -> void:
	var cells := 4; var c := SCISSOR / cells; var hh := 0.32
	k.paint("c0c6cc", 0.85, 0.3)
	for i in cells:
		var z0 := -c * i; var z1 := -c * (i + 1)
		for s: float in [-1.0, 1.0]:
			var a := Vector3(0, s * hh, z0); var b := Vector3(0, -s * hh, z1)
			k.toward((a + b) * 0.5, b - a, Vector3.RIGHT); k.rbox(Vector3(0.05, 0.1, a.distance_to(b) + 0.06), Vector3.ZERO, 0.02, 1); k.pop()
		k.paint(KeepsakeArt.BRASS, 0.85, 0.3)
		k.at(Vector3(0, 0, (z0 + z1) * 0.5), Vector3(0, 0, PI * 0.5)); k.cyl(0.045, 0.045, 0.12, 8); k.pop()
		k.paint("c0c6cc", 0.85, 0.3)
## a boxing glove, its fist toward -z
static func _glove(k: ArtKit) -> void:
	k.paint(RED, 0.05, 0.22).ball(Vector3(0, 0, -0.08), Vector3(0.38, 0.34, 0.44), 18, 12)
	k.ball(Vector3(0.3, -0.06, -0.1), Vector3(0.13, 0.12, 0.22), 10, 7)
	k.paint(KeepsakeArt.WHITE, 0.0, 0.5, ArtKit.CLOTH); k.at(Vector3(0, 0, 0.32), Vector3(PI * 0.5, 0, 0)); k.cyl(0.27, 0.25, 0.26, 16); k.pop()
	k.paint(KeepsakeArt.WHITE, 0.0, 0.4)
	for i in 3: k.tube(PackedVector3Array([Vector3(-0.06, 0.3, 0.12 + i * 0.07), Vector3(0.06, 0.3, 0.12 + i * 0.07 + 0.03)]), 0.012, 5)

# ---------------- made ----------------
static func rig(_t: ToyFoes, e: Enemies.Foe, _opts: Dictionary) -> void:
	var k := e.k
	e.parts = PARTS.duplicate(true); e.eye_h = 2.0; e.muzzle = Vector3(0.0, 2.5, 1.2)
	var root := KeepsakeArt.joint(e.g, Vector3.ZERO); k.root = root
	KeepsakeArt.part(e, root, "jack_box", func(a: ArtKit) -> void: _box(a))
	var cr := KeepsakeArt.joint(root, Vector3(W * 0.5 + 0.03, 1.3, 0.0)); k.crank = cr
	KeepsakeArt.part(e, cr, "jack_crank", func(a: ArtKit) -> void: _crank(a))
	var lid := KeepsakeArt.joint(root, Vector3(0.0, W, -W * 0.5)); k.lid = lid
	KeepsakeArt.part(e, lid, "jack_lid", func(a: ArtKit) -> void: _lid(a))
	var jack := KeepsakeArt.joint(root, Vector3(0.0, SPRING_FOOT, 0.0)); k.jack = jack
	k.coil = KeepsakeArt.part(e, jack, "jack_spring", func(a: ArtKit) -> void: _spring(a))
	var top := KeepsakeArt.joint(jack, Vector3(0.0, SPRING_IN, 0.0)); k.top = top
	KeepsakeArt.part(e, top, "jack_torso", func(a: ArtKit) -> void: _torso(a))
	var hd := KeepsakeArt.joint(top, Vector3(0.0, HEAD_UP, 0.0)); k.head = hd
	KeepsakeArt.part(e, hd, "jack_head", func(a: ArtKit) -> void: _head(a))
	var arms: Array = []
	for s: float in [-1.0, 1.0]:
		var arm := KeepsakeArt.joint(top, Vector3(s * SHOULDER.x, SHOULDER.y, SHOULDER.z))
		var sc := KeepsakeArt.part(e, arm, "jack_scissor", func(a: ArtKit) -> void: _scissor(a))
		var gl := KeepsakeArt.joint(arm, Vector3(0.0, 0.0, -1.0))
		KeepsakeArt.part(e, gl, "jack_glove", func(a: ArtKit) -> void: _glove(a))
		arms.push_back([arm, sc, gl])
	k.arms = arms
	jack.visible = false   # (shut in: nothing of it drawn)
	k.ls = SPRING_IN; k.lv = 0.0; k.lid_a = 0.0; k.lid_v = 0.0; k.crank_a = 0.0; k.crank_to = 0.0; k.bump = 0.0; k.bump_v = 0.0
	k.out = false; k.ext = 0.0; k.note = 0; k.aim = Vector3.ZERO; k.crank_hits = 0; k.jam_t = 0.0; k.sway = Vector2.ZERO; k.sway_v = Vector2.ZERO
	k.face = 0.0; k.hit_done = false

static func stuff(_e: Enemies.Foe, part: Dictionary) -> Array:
	match str(part.get("id", "")):
		"head": return ["wood", Color(KeepsakeArt.CREAM)]
		"crank": return ["tin", Color(KeepsakeArt.BRASS)]
		"spring": return ["tin", Color("c9ccd2")]
	return ["tin", Color(KeepsakeArt.NAVY)]

# ---------------- what it does ----------------
## a note of the motif, as the box's own music plays it (an octave up); jammed: a semitone flat
static func _note(e: Enemies.Foe, i: int, flat := false, slow := 1.0) -> void:
	var midi: int = MOTIF[clampi(i, 0, 4)][2]
	e.k.midi = midi - (1 if flat else 0)   # (the note it played last: the checks)
	LivingFx.sfx_near("toy_jack_tine", e.pos + Vector3(0.0, 1.5, 0.0), 0.75, 0.02, pow(2.0, (midi + 12 - 74 - (1 if flat else 0)) / 12.0) * slow)

static func act(t: ToyFoes, e: Enemies.Foe, dt: float, dist: float, _to: Vector2, _face_yaw: float) -> void:
	var k := e.k
	if not e.alive: return
	var p := t.player; var verb := str(k.verb)
	if float(k.jam_t) > 0.0:   # jammed: the crank stuck, the lid loose and rattling
		k.jam_t = float(k.jam_t) - dt
		if float(k.jam_t) <= 0.0:
			(e.parts[0] as Dictionary).mult = BOX_MULT; LivingFoes.done(e, 1.0)
	elif verb == "":
		if e.alert and e.los and dist < float(e.T.sight) and not LivingFoes.resting(e):
			LivingFoes.start(e, "crank", 0, CRANK_BARS, "cone", e.pos, POP_REACH, p.pos)
			k.note = 0; k.crank_hits = 0
	elif verb == "crank":
		var offs := [0.0, 1.0 / 3.0, 1.0, 4.0 / 3.0, 5.0 / 3.0]
		var since := WaltzClock.game_t - (float(k.strike) - CRANK_BARS * WaltzClock.BAR)
		if int(k.note) < 5 and since >= float(offs[int(k.note)]) - 0.01:
			_note(e, int(k.note)); k.crank_to = float(k.crank_to) + TAU / 3.0; k.bump_v = 1.6
			if int(k.note) == 4: k.aim = p.pos
			k.note = int(k.note) + 1
		if int(k.tel) >= 0: LivingFx.tel_move(int(k.tel), e.pos, p.pos if int(k.note) < 5 else (k.aim as Vector3))
		if LivingFoes.due(e): _pop(t, e)
	elif verb == "out":
		k.vt = float(k.vt) + dt
		if not bool(k.hit_done) and float(k.vt) >= POP_TIME: _punch(t, e)
		if LivingFoes.due(e):   # pressed back in on the downbeat
			k.out = false; LivingFx.sfx_near("toy_jack_shut", e.pos, 0.9, 0.05); LivingFoes.done(e, 1.0)
	_springs(e, dt)
	_parts(e)

## the lid flies, the jester shoots up, the gloves fly at where you stood at the last note
static func _pop(_t: ToyFoes, e: Enemies.Foe) -> void:
	var k := e.k
	LivingFoes.start(e, "out", 0, SWAY_BARS)
	k.out = true; k.lv = 22.0; k.lid_v = -16.0; k.hit_done = false; k.ext = 0.0
	if (k.aim as Vector3) == Vector3.ZERO: k.aim = LivingFoes.tf.player.pos
	LivingFx.sfx_near("toy_jack_pop", e.pos, 1.0, 0.05); LivingFx.sfx_near("toy_jack_boing", e.pos, 0.8, 0.05)
	(e.k.jack as Node3D).visible = true

## the gloves at full reach: you are hit if you are still on their line
static func _punch(_t: ToyFoes, e: Enemies.Foe) -> void:
	var k := e.k; k.hit_done = true
	var from := e.pos + Vector3(0.0, 3.0, 0.0); var aim: Vector3 = k.aim
	var d := Vector3(aim.x - from.x, 0.0, aim.z - from.z)
	if d.length() < 0.1: return
	d = d.normalized(); var to := from + d * POP_REACH
	var pp := LivingFoes.tf.en.body().pos
	var seg := Geometry3D.get_closest_point_to_segment(Vector3(pp.x, from.y, pp.z), from, to)
	var off := Vector2(pp.x - seg.x, pp.z - seg.z).length()
	LivingFx.sfx_near("toy_jack_punch", seg, 0.9, 0.05)
	if off < 0.85 + Player.R and pp.y < from.y + 1.5 and pp.y + Player.HEIGHT > e.pos.y + 0.5:
		LivingFoes.tf.en.here(); LivingFoes.hit_you(e, PUNCH, e.pos, PUNCH_KB); LivingFoes.thud(pp, 0.15, 3.0)

## its springs: the coil's length (a bouncy pop), the lid, the box's jolt at each note, the jester's sway
static func _springs(e: Enemies.Foe, dt: float) -> void:
	var k := e.k
	var target := SPRING_OUT if bool(k.out) else SPRING_IN
	var a := -320.0 * (float(k.ls) - target) - 2.0 * 0.22 * 17.9 * float(k.lv)
	k.lv = float(k.lv) + a * dt; k.ls = clampf(float(k.ls) + float(k.lv) * dt, 0.2, 3.2)
	var lt := -1.95 if bool(k.out) else (0.12 * sin(WaltzClock.game_t * 31.0) if float(k.jam_t) > 0.0 else 0.0)
	var la := -260.0 * (float(k.lid_a) - lt) - 2.0 * 0.3 * 16.1 * float(k.lid_v)
	k.lid_v = float(k.lid_v) + la * dt; k.lid_a = float(k.lid_a) + float(k.lid_v) * dt
	k.crank_a = lerpf(float(k.crank_a), float(k.crank_to), 1.0 - exp(-14.0 * dt))
	var ba := -400.0 * float(k.bump) - 2.0 * 0.25 * 20.0 * float(k.bump_v)
	k.bump_v = float(k.bump_v) + ba * dt; k.bump = float(k.bump) + float(k.bump_v) * dt
	var sv: Vector2 = k.sway_v; var sw: Vector2 = k.sway
	sv += (-30.0 * sw - 0.9 * sv) * dt
	if bool(k.out) and LivingFoes.new_beat(e): sv += Vector2(LivingFoes.rng.randf_range(-0.5, 0.5), LivingFoes.rng.randf_range(-0.3, 0.3))   # (the head, its weak spot, sways with it: the game's numbers, L-33)
	k.sway_v = sv; k.sway = (sw + sv * dt).limit_length(0.5)
	var ext_to := (1.0 if float(k.vt) < 0.35 else 0.12) if (bool(k.out) and str(k.verb) == "out") else 0.0
	k.ext = move_toward(float(k.ext), ext_to, dt * (1.0 / POP_TIME if ext_to > float(k.ext) else 1.6))
	var aim: Vector3 = k.aim if bool(k.out) else LivingFoes.tf.player.pos
	var lo := LivingFoes.local_of(e, aim); k.face = lerp_angle(float(k.face), atan2(lo.x, lo.z), 1.0 - exp(-6.0 * dt))

## the head and the spring are there to be hit only while it is out
static func _parts(e: Enemies.Foe) -> void:
	var k := e.k; var out := float(k.ls) > 1.2
	var top := Vector3(0.0, SPRING_FOOT + float(k.ls), 0.0); var sw: Vector2 = k.sway
	var hd := top + Vector3(sw.x, 0.0, sw.y) * HEAD_UP + Vector3(0.0, HEAD_UP, 0.0)
	var head: Dictionary = e.parts[2]; head.off = not out; head.o = hd
	var sp: Dictionary = e.parts[3]; sp.off = not out; sp.o = Vector3(0.0, maxf(SPRING_FOOT + 0.5, top.y - 0.6), 0.0); sp.o2 = top + Vector3(0.0, 0.3, 0.0)

static func pose(_t: ToyFoes, e: Enemies.Foe, _dt: float) -> void:
	var k := e.k
	(k.root as Node3D).position.y = float(k.bump) * 0.04
	(k.crank as Node3D).rotation.x = float(k.crank_a)
	(k.lid as Node3D).rotation.x = float(k.lid_a)
	var jack: Node3D = k.jack; jack.visible = bool(k.out) or float(k.ls) > SPRING_IN + 0.08
	if not jack.visible: return
	(k.coil as Node3D).scale = Vector3(1.0, float(k.ls), 1.0)
	var top: Node3D = k.top; var sw: Vector2 = k.sway
	top.position = Vector3(0.0, float(k.ls), 0.0); top.rotation = Vector3(sw.y, float(k.face), -sw.x)
	var ext := float(k.ext); var reach := lerpf(0.9, POP_REACH, ext)
	var aim: Vector3 = k.aim
	for it: Array in k.arms:
		var arm: Node3D = it[0]; var sc: Node3D = it[1]; var gl: Node3D = it[2]
		var ag := arm.global_position
		if ext > 0.05 and Vector2(aim.x - ag.x, aim.z - ag.z).length() > 0.4: arm.look_at(Vector3(aim.x, ag.y - 0.4 * (1.0 - ext), aim.z), Vector3.UP)
		else: arm.rotation = Vector3(1.2, 0.0, 0.0)   # (folded down along its body)
		var f := reach / SCISSOR; sc.scale = Vector3(1.0, clampf(0.45 / maxf(f, 0.15), 0.6, 3.0), f)
		gl.position = Vector3(0.0, 0.0, -reach - 0.3)

# ---------------- hit ----------------
## two hits on its crank while it cranks jam it
static func took(_t: ToyFoes, e: Enemies.Foe, dmg: float, _at: Vector3, _dir: Vector3, _weak: bool, part: Dictionary, _cause: String) -> float:
	var k := e.k
	if str(part.get("id", "")) == "crank" and str(k.verb) == "crank":
		k.crank_hits = int(k.crank_hits) + 1
		if int(k.crank_hits) >= JAM_HITS:
			_note(e, int(k.note), true); LivingFx.sfx_near("toy_jack_jam", e.pos, 1.0, 0.05)
			LivingFoes.cancel(e); k.jam_t = JAM_BARS * WaltzClock.BAR; (e.parts[0] as Dictionary).mult = JAM_MULT; k.bump_v = 2.5
	if str(part.get("id", "")) == "head": k.sway_v = (k.sway_v as Vector2) + Vector2(LivingFoes.rng.randf_range(-1.5, 1.5), -1.2)   # (as above)
	return dmg

# ---------------- broken ----------------
## the spring sags "boing", the jester flops over the side, the lid hangs by one hinge swinging, and the music box plays its
## motif once more, slower and slower, and stops
static func fell(_b: ToyBreak, e: Enemies.Foe, _weak: bool, d: Vector3) -> void:
	var k := e.k; k.dead = "slump"
	LivingFx.sfx_near("toy_jack_boing", e.pos, 1.0, 0.05, 0.7)
	(k.jack as Node3D).visible = true
	var lo := LivingFoes.local_of(e, e.pos + d); k.flop = atan2(lo.x, lo.z)
	k.mi = 0; k.ls = maxf(float(k.ls), 1.0)

static func dying(_b: ToyBreak, e: Enemies.Foe, _dt: float) -> bool:
	var k := e.k; var t := float(k.dt)
	var f := 1.0 - exp(-2.2 * t) * cos(t * 7.0)   # (it flops over, bounces, lies)
	(k.coil as Node3D).scale = Vector3(1.0, lerpf(float(k.ls), 1.4, minf(t * 3.0, 1.0)), 1.0)
	var top: Node3D = k.top; top.position = Vector3(0.0, lerpf(float(k.ls), 1.4, minf(t * 3.0, 1.0)), 0.0)
	top.rotation = Vector3(0.0, float(k.flop), 0.0); top.rotate_object_local(Vector3.RIGHT, 1.75 * f)
	(k.head as Node3D).rotation = Vector3(0.6 * f, 0.0, 0.3 * sin(t * 3.0) * exp(-t))
	for it: Array in k.arms:
		(it[0] as Node3D).rotation = Vector3(-0.3 + 0.25 * sin(t * 4.0) * exp(-t), 0.0, 0.0); (it[1] as Node3D).scale = Vector3(1.0, 2.2, 0.32); (it[2] as Node3D).position = Vector3(0.0, 0.0, -1.45)
	var lid: Node3D = k.lid; lid.rotation = Vector3(-1.2 + 0.35 * sin(t * 4.5) * exp(-0.6 * t), 0.0, 0.5 * (1.0 - exp(-3.0 * t)) + 0.2 * sin(t * 4.5) * exp(-0.6 * t))
	var due := [0.5, 1.05, 1.75, 2.65, 3.8]
	if int(k.mi) < 5 and t >= float(due[int(k.mi)]):
		_note(e, int(k.mi), false, 1.0 - 0.02 * int(k.mi)); k.mi = int(k.mi) + 1
	if t > 4.6: LivingBreak.rest(e); return true
	return false
