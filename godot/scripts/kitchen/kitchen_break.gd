class_name KitchenBreak
extends RefCounted
## How the kitchen's toys take a hit and break (1.101.0), as LivingBreak does for the living room's: ToyBreak hands them over at
## the top of struck, fell and dying (one line each); its pieces, its specks and its sounds do the work. A hit leaves chips of
## what the toy is made of where it struck, each stuff with its own knock (toy_k_hit_*)

const STEP := 1.122               # a whole tone up: a weak spot's knock
## what a stuff's chips are: [their colour (a kind gives its own), how many, how big, how they fall, how long, bright (added)]
const CHIPS := {"plastic": [Color("f4f1e8"), 5, 0.04, 14.0, 0.6, false], "wood": [Color("c8a06a"), 5, 0.05, 14.0, 0.7, false], "sugar": [Color("fff4f8"), 7, 0.035, 12.0, 0.6, false],
	"china": [Color("f6f4ee"), 6, 0.04, 15.0, 0.6, false], "metal": [Color("ffd27a"), 7, 0.025, 9.0, 0.25, true], "shell": [Color("fbeedd"), 6, 0.045, 14.0, 0.7, false],
	"jelly": [Color("ffffff"), 5, 0.05, 11.0, 0.6, false], "ice": [Color("dff4ff"), 7, 0.04, 14.0, 0.6, false], "glass": [Color("e4f6ff"), 7, 0.035, 15.0, 0.6, false],
	"magnet": [Color("f4f1e8"), 5, 0.045, 14.0, 0.6, false], "cloth": [Color("ffffff"), 6, 0.045, 7.0, 0.9, false]}

## hit, not yet broken (Enemies.damage, after the health came off): its chips and its knock where it struck; the water gun
## soaks it (ToyBreak.wet: the shine and the drips); a kind's own extra (KkX.struck)
static func struck(b: ToyBreak, e: Enemies.Foe, at: Vector3, dir: Vector3, weak: bool, dmg: float) -> void:
	if not b.on() or e.g == null: return
	var cause := b.tf.en.cause
	if cause == "shotgun": b.wet(e)
	if not e.g.visible: return
	var K = e.k.ks; var part: Dictionary = e.k.get("hit", {})
	var st: Array = K.stuff(e, part); var stuff: String = st[0]; var col: Color = st[1]
	if cause != "flame":
		if b._made < ToyBreak.BURST: chips(b, at, -dir, stuff, col, weak, dmg)
		knock(stuff, at, dmg, weak)
	K.struck(b, e, at, dir, weak, dmg)

static func knock(stuff: String, at: Vector3, dmg := 40.0, weak := false) -> void:
	LivingFx.sfx_near("toy_k_hit_" + stuff, at, clampf(0.45 + dmg / 120.0, 0.45, 1.0), 0.05, LivingFoes.fx_rng.randf_range(0.95, 1.06) * (STEP if weak else 1.0))

## a hit's chips: from `at`, thrown back the way the shot came (`back`) and out
static func chips(b: ToyBreak, at: Vector3, back: Vector3, stuff: String, col: Color, weak: bool, dmg: float, mul := 1.0) -> void:
	var C: Array = CHIPS.get(stuff, CHIPS.plastic); var n := int(ceil((int(C[1]) * (2 if weak else 1) + (2 if dmg > 60.0 else 0)) * mul)); var add: bool = C[5]
	for i in n:
		var v := back * b.rnd(1.5, 4.0) + Vector3(b.rnd(-2.0, 2.0), b.rnd(0.5, 3.5), b.rnd(-2.0, 2.0))
		var c: Color = (col if i % 2 == 0 else (C[0] as Color)) if not add else (C[0] as Color)
		b.bit(at + back * 0.05, Color(c, 1.0), float(C[4]) * b.rnd(0.7, 1.3), v, float(C[2]) * b.rnd(0.8, 1.4), float(C[2]) * 0.5, float(C[3]), add, 0.2)

## specks of a colour thrown out of a place (a burst): n of them, sp m/s out, this big
static func burst(b: ToyBreak, at: Vector3, col: Color, n: int, sp := 4.0, size := 0.05, grav := 13.0, life := 0.7, add := false) -> void:
	for i in n: b.bit(at + Vector3(b.rnd(-0.2, 0.2), b.rnd(-0.2, 0.2), b.rnd(-0.2, 0.2)), Color(col, 1.0), life * b.rnd(0.6, 1.3), Vector3(b.rnd(-sp, sp), b.rnd(0.2, 1.1) * sp, b.rnd(-sp, sp)), size * b.rnd(0.7, 1.4), size * 0.4, grav, add, 0.2)

## broken (Enemies.kill): out of sight it is simply gone; too many breaking at once, a burst of its colours; else its kind's
## own way of coming apart (KkX.fell: k.dead its state, KkX.dying its frames)
static func fell(b: ToyBreak, e: Enemies.Foe, weak: bool, dir, seen := true) -> void:
	var k := e.k; KitchenFoes.cancel(e)
	k.dead = "gone"
	if e.g == null: return
	if k.has("stars"): (k.stars as Node3D).visible = false
	var K = k.ks; K.gone(b.tf, e)
	if not e.extra: KitchenFoes.kills += 1   # (one of the hundred: of a fruit's two halves the second, KkFruit.gone)
	if not b.on() or not seen or e.vanish: e.g.visible = false; return
	var d := Vector3(dir.x, 0.0, dir.z) if dir != null else Vector3.ZERO
	d = d.normalized() if d.length() > 0.01 else Vector3(-sin(e.yaw), 0.0, -cos(e.yaw))
	if b._made >= ToyBreak.BURST:
		burst(b, e.pos + Vector3(0.0, e.H * 0.5, 0.0), K.stuff(e, {})[1], 10)
		e.g.visible = false; b.stats.bursts = int(b.stats.bursts) + 1; return
	b.tf.near(e)
	KeepsakeArt.set_lod(e, 1)
	k.dt = 0.0; e.g.position = e.pos; e.g.rotation.y = e.yaw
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
## ...made of a mesh, at its world place
static func piece_mesh(b: ToyBreak, mesh: Mesh, at: Transform3D, v: Vector3, w: Vector3, kind := "plastic", m: Material = null) -> ToyBreak.Piece:
	return b.make_mesh(mesh, at, v, w, kind, m if m != null else KeepsakeArt.mat())
## a way out from a toy's middle, `out` m/s along `d` and up
static func fling(b: ToyBreak, d: Vector3, out := 3.0, up := 4.0, side := 2.0) -> Vector3:
	return d * out * b.rnd(0.6, 1.3) + Vector3(b.rnd(-side, side), up * b.rnd(0.7, 1.3), b.rnd(-side, side))
static func spin(b: ToyBreak, w := 8.0) -> Vector3: return Vector3(b.rnd(-w, w), b.rnd(-w, w), b.rnd(-w, w))
