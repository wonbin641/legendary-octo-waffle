class_name LivingBreak
extends RefCounted
## How the living room's toys take a hit and break (1.90.0, the owner's guide §6.1.6 and each kind's "부서짐"). ToyBreak hands
## them over at the top of struck, fell and dying (one line each); its pieces (take, make_mesh), its specks (bit) and its
## sounds (snd: none past HEAR) do the work. A hit leaves chips of what the toy is made of where it struck: wood shavings,
## scraps of paper, tin's sparks, flakes of lacquer, crumbs of porcelain, each with its own knock (toy_lv_hit_*); a weak spot's
## a step higher and twice as many. No orange flash: its paint brightens a moment (LivingFoes.FLASH_T)

const STEP := 1.122               # a whole tone up: a weak spot's knock
## what a stuff's chips are: [their colour (a kind gives its own), how many, how big, how they fall (gravity), how long]
const CHIPS := {"wood": [Color("c8a06a"), 5, 0.05, 14.0, 0.7], "paper": [Color("f4f1e8"), 6, 0.06, 2.5, 1.3], "tin": [Color("ffd27a"), 7, 0.025, 9.0, 0.25],
	"lacquer": [Color("f07a1e"), 5, 0.045, 13.0, 0.75], "porcelain": [Color("f6efe4"), 6, 0.035, 15.0, 0.6]}

## hit, not yet broken (Enemies.damage, after the health came off): its chips and its knock where it struck; the water gun
## soaks it (ToyBreak.wet: the shine and the drips); a kind's own extra (KsX.struck)
static func struck(b: ToyBreak, e: Enemies.Foe, at: Vector3, dir: Vector3, weak: bool, dmg: float) -> void:
	if not b.on() or e.g == null: return
	var cause := b.tf.en.cause
	if cause == "shotgun": b.wet(e)
	if not e.g.visible: return
	var K = e.k.ks; var part: Dictionary = e.k.get("hit", {})
	var st: Array = K.stuff(e, part)   # [stuff, colour]
	var stuff: String = st[0]; var col: Color = st[1]
	if b._made < ToyBreak.BURST: chips(b, at, -dir, stuff, col, weak, dmg)
	LivingFx.sfx_near("toy_lv_hit_" + stuff, at, clampf(0.45 + dmg / 120.0, 0.45, 1.0), 0.05, LivingFoes.fx_rng.randf_range(0.96, 1.04) * (STEP if weak else 1.0))
	K.struck(b, e, at, dir, weak, dmg)

## a hit's chips: from `at`, thrown back the way the shot came (`back`) and out
static func chips(b: ToyBreak, at: Vector3, back: Vector3, stuff: String, col: Color, weak: bool, dmg: float) -> void:
	var C: Array = CHIPS.get(stuff, CHIPS.wood); var n := int(C[1]) * (2 if weak else 1) + (2 if dmg > 60.0 else 0)
	var add := stuff == "tin"
	for i in n:
		var v := back * b.rnd(1.5, 4.0) + Vector3(b.rnd(-2.0, 2.0), b.rnd(0.5, 3.5), b.rnd(-2.0, 2.0))
		var c: Color = (col if i % 2 == 0 else (C[0] as Color)) if not add else (C[0] as Color)
		b.bit(at + back * 0.05, Color(c, 1.0), float(C[4]) * b.rnd(0.7, 1.3), v, float(C[2]) * b.rnd(0.8, 1.4), float(C[2]) * 0.5, float(C[3]), add, 1.5 if stuff == "paper" else 0.2)

## broken (Enemies.kill): one more for the matryoshka's count; out of sight it is simply gone; too many breaking at once, a
## burst of its colours; else its kind's own way of coming apart (KsX.fell: k.dead its state, KsX.dying its frames)
static func fell(b: ToyBreak, e: Enemies.Foe, weak: bool, dir, seen := true) -> void:
	var k := e.k; LivingFoes.cancel(e); LivingFoes.kills += 1
	k.dead = "gone"
	if e.g == null: return
	var K = k.ks; K.gone(b.tf, e)   # (its squad, its flock, its shots, its music: let go of it)
	if not b.on() or not seen or e.vanish: e.g.visible = false; return
	var d := Vector3(dir.x, 0.0, dir.z) if dir != null else Vector3.ZERO
	d = d.normalized() if d.length() > 0.01 else Vector3(-sin(e.yaw), 0.0, -cos(e.yaw))
	if b._made >= ToyBreak.BURST:   # too many breaking in this one moment: this one goes in a burst of its colours
		var col: Color = K.stuff(e, {})[1]
		for i in 10: b.bit(Vector3(e.pos.x, e.pos.y + e.H * b.rnd(0.2, 0.9), e.pos.z), Color(col, 1.0), b.rnd(0.4, 0.8), Vector3(b.rnd(-3, 3), b.rnd(1, 5), b.rnd(-3, 3)), 0.06, 0.04, 15.0)
		e.g.visible = false; b.stats.bursts = int(b.stats.bursts) + 1; return
	b.tf.near(e)   # (its parts, not its far mesh: its parts are what comes apart)
	KeepsakeArt.set_lod(e, 1)
	k.dt = 0.0
	K.fell(b, e, weak, d)

## its frames as it comes apart (Enemies.update_dying): true once nothing more of it is to be moved
static func dying(b: ToyBreak, e: Enemies.Foe, dt: float) -> bool:
	var k := e.k
	if str(k.get("dead", "gone")) == "gone": return true
	k.dt = float(k.get("dt", 0.0)) + dt
	return bool(k.ks.dying(b, e, dt))

## a node of a toy as a piece of its own from here on (tumbling, lying, swept away as ToyBreak's), thrown with v, turning w
static func piece(b: ToyBreak, n: Node3D, v: Vector3, w: Vector3, kind := "plastic", life := ToyBreak.LIFE) -> ToyBreak.Piece:
	return b.take(n, v, w, kind, life)
## ...made of a mesh (a part's, at its world place)
static func piece_mesh(b: ToyBreak, mesh: Mesh, at: Transform3D, v: Vector3, w: Vector3, kind := "plastic", two := false) -> ToyBreak.Piece:
	return b.make_mesh(mesh, at, v, w, kind, KeepsakeArt.two() if two else KeepsakeArt.mat())

## its frames are over: what is left of it stays where it lies till the fight ends, its parts made one mesh (one draw); its
## joints and their meshes go
static func rest(e: Enemies.Foe) -> void:
	var k := e.k
	if e.g == null or not is_instance_valid(e.g): return
	var mi := MeshInstance3D.new(); mi.mesh = KeepsakeArt.merge(e); mi.material_override = KeepsakeArt.mat(); e.g.add_child(mi)
	var root: Node3D = k.get("root")
	if root != null and is_instance_valid(root): root.queue_free()
	(k.lparts as Array).clear(); k.g_taken = true
