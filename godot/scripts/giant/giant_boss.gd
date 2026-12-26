class_name GiantBoss
extends RefCounted
## The giant of lightning ("전격의 거인"), fought alone in the bathroom, stage 5-2 ((다음 버전)). The owner's rules for him: his two
## arms, his two legs, his body and his head each have a health of their own; shoot at his body and he crosses his arms before it
## and takes it on them; an arm at half of its health is gone below the elbow, a leg below the knee. What follows from those:
## - he falls when his body's health or his head's is spent; his arms and legs are the way there.
## - his arms cover only what is before them: from behind his back is open; so is he while he strikes with them, while he reels,
##   and for a while after he has thrown them apart (he does not stay behind them for ever); with one forearm his head is bare.
## - a leg gone brings him down on that knee: slower, no stamping, no charge, and his chest and head nearer to you.
## - an arm or a leg with nothing left in it hangs burnt black; what still hits it goes on into his body, a third of it.
## - each limb gone fills every gun again (nothing else in here does: he takes more than you can carry).
## Here is what he is and what is done to him; what he does is GiantMind's, the blows themselves GiantBlows', what he lets loose
## GiantStorm's, where he can stand GiantWay's, how he moves GiantMoves'.

enum {ARM_L, ARM_R, LEG_L, LEG_R, TORSO, HEAD}
const NAMES := ["왼팔", "오른팔", "왼다리", "오른다리", "몸통", "머리"]
const HP := [7000.0, 7000.0, 7000.0, 7000.0, 12000.0, 7000.0]
const HALF := 0.5                            # (the owner's) this much of an arm's or a leg's health left: gone past the elbow, the knee
const THROUGH := 0.55                        # of a shot at his body that his arms stop, this much goes into the arm
const PAST := 0.35                           # of a hit on a limb with nothing left, this much goes on into his body
const SURE := 1.5                            # what a hit on his head counts for, whatever the gun
const DMG := {"stomp": 220.0, "ring": 70.0, "slam": 220.0, "sweep": 160.0, "dash": 260.0, "flood": 60.0, "strike": 80.0, "spear": 80.0, "burst": 120.0, "tread": 110.0, "step": 30.0}
const STEP := [2.6, 9.0, 12.0]                 # the shock of a step of his: how far out it begins, where it dies away, how fast it runs
const UP_T := 0.32; const DOWN_T := 0.45     # his arms come up before him, and go down again
const KEEP := 2.2                            # nobody has shot at his body for so long: they go down
const LONGEST := 5.0; const OPEN := 3.2      # so long he stays behind them at most, before he throws them apart; and so long he cannot put them up again then
const BURN := [0.9, 0.9, 0.45, 0.45]         # how long an arm, a leg burns away
const REACH := 34.0                          # no part of him is farther from where he stands (Enemies.raycast)
const WIDTH := 4.0; const TALL := 43.4

static var me: GiantBoss = null
var tf: ToyFoes; var e: Enemies.Foe; var rig: GiantArt.Rig; var mv: GiantMoves; var fx: GiantFx; var storm: GiantStorm; var dry: GiantDry; var way: GiantWay; var blows: GiantBlows; var mind: GiantMind
var rng := RandomNumberGenerator.new()       # (his own: the game's other draws stay as they were)
var hp: Array[float] = []; var full: Array[float] = []; var lost: Array[bool] = [false, false, false, false]; var spent: Array[bool] = [false, false, false, false]; var gone_t: Array[float] = [0.0, 0.0, 0.0, 0.0]
var raised := false; var up_t := 0.0; var bare_t := 0.0; var sore := 99.0; var stops := 0   # the guard: his arms are up, for how long; how long he cannot raise them; since when nobody shot at his body; the shots they stopped
var shown := -1; var shown_t := 99.0; var stop_t := 99.0; var stop_at := Vector3.ZERO      # the part last hit, how long ago; the last shot his arms stopped
var clock := 0.0; var dead := false; var dead_t := 0.0; var hit_t := 0.0; var stats := {}
var lit := {}; var inner := false            # (where he is alight: the part, how far along it, which way off it; and: this one comes from under his skin)
var _hurt_at := -9.0; var _steam := 0.0; var _glare := 0.0; var _boxed := Vector3.INF; var _smoke := 0.0

# ---------------- the hooks (ToyFoes, Enemies, ToyBreak) ----------------
static func owns(type: String) -> bool: return type == "blitz"   # (his kind among the toys: ToyFoes.TOYS. "giant" is 2-2's: Colossus)
static func on(f: Enemies.Foe) -> bool: return me != null and me.e == f
static func build(t: ToyFoes, f: Enemies.Foe, opts: Dictionary) -> void:
	if me != null: clear()
	f.toy = true; f.giant = true; f.alert = true; f.g = Node3D.new(); t.en.add_child(f.g); me = GiantBoss.new(); me._made(t, f, opts); t.en.add_bar(f, Enemies.BAR_RED)
## 5-2 on your own: he, alone in the middle of the room, and the sponges
static func populate(_t: ToyFoes, put: Callable) -> void: var o: Dictionary = Game.BOSS[Store.ST_TOY_BATH].duplicate(); o.boss = true; o.yaw = 0.0; put.call("blitz", {"x": START.x, "z": START.z, "y": 0.0}, o)
const START := Vector3(4, 0, 8)
## what is drawn only later on, once behind the loading card and too small to see: him going to ash, the marks, the shocks, the water
static func warm() -> Array:
	if me == null: return []
	var o := me.storm.warm(); var r := me.rig; var mats := []
	for i in 3: var m := r.mats[i].duplicate() as ShaderMaterial; m.shader = GiantArt.shader("skin_ash" if i < 2 else "parts_ash"); mats.push_back(m)
	mats[2].set_shader_parameter("ash_tex", Gfx.pic("res://art/giant/giant_pore.webp"))
	for lit: bool in [true, false]:
		var n := MeshInstance3D.new(); n.mesh = r.mis[2].mesh; n.scale = Vector3.ONE * 0.001; n.custom_aabb = AABB(Vector3.ONE * -4e5, Vector3.ONE * 8e5); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.position.y = 0.0 if lit else -600.0
		for i in n.mesh.get_surface_count(): n.set_surface_override_material(i, mats[i])
		o.push_back(n)
	return o
static func clear() -> void:
	GiantWay.short = [false, false]
	if me == null: return
	var b := me; me = null; b.blows.b = null; b.mind.b = null; b.mind.act = {}   # (each of the three may be gone already, with the enemies' node they hang from)
	if is_instance_valid(b.storm): b.storm.calm(true); b.storm.b = null; b.storm.queue_free()
	if is_instance_valid(b.dry): b.dry.clear(); b.dry.queue_free()
	if is_instance_valid(b.fx): b.fx.queue_free()
static func update(f: Enemies.Foe, dt: float) -> void: if on(f): me._update(dt)
static func took(en: Enemies, f: Enemies.Foe, dmg: float, at: Vector3, dir: Vector3, weak: bool, part: Dictionary) -> float: return me._took(en, dmg, at, dir, weak, part) if on(f) else dmg
## what a blast at c does to him: on the part of him nearest to it (Enemies._splash)
static func blast(en: Enemies, f: Enemies.Foe, c: Vector3, radius: float, dmg: float) -> bool:
	if not on(f): return false
	var n := me.near(c); var d := maxf(n[2], 0.0)
	if d >= radius or (d > 0.6 and not Phys.line_of_sight(c, n[1])): return false
	var u: Vector3 = (n[1] as Vector3) - c; u.y = 0.0; f.hit_part = n[0]; f.hit_at = Engine.get_process_frames(); en.damage(f, dmg * (0.35 + 0.65 * (1.0 - d / radius)), n[1], u.normalized() if u.length() > 0.05 else Vector3.ZERO, false); return true
## what is left of all his healths together (what a blast of yours took off them fills your turret's gauge: Enemies._splash)
static func life() -> float: return me.hp.reduce(func(a: float, n: float) -> float: return a + n, 0.0) if me != null else 0.0
## how far a place is from his skin (under nought: within him): for what flies at him (Proj, Throws)
static func gap(f: Enemies.Foe, p: Vector3) -> float: return me.near(p)[2] if on(f) else INF
## where what looks for its own mark shoots at him from there (your giant turret: HeroTower): at the nearest of him. His chest is thirty
## metres up, past its reach from right under him; and steam about his ankles is no reason to put up his arms
static func nearest(f: Enemies.Foe, from: Vector3) -> Vector3: return me.near(from)[1] if on(f) else f.pos + Vector3(0, 1.5, 0)
## where a rocket goes that has him marked: his chest
static func middle(f: Enemies.Foe) -> Vector3: return me.rig.pose.P[GiantBones.B_CHEST] + Vector3(0, 3.0, 0) if on(f) else f.pos + Vector3(0, 24, 0)
## what a hit shows on him: sparks off his skin, a breath of steam; the harder it was the more (a stopped one has shown its own: _stopped)
static func struck(_brk: ToyBreak, f: Enemies.Foe, at: Vector3, dir: Vector3, weak: bool, dmg: float) -> void:
	if not on(f) or me.stop_t == 0.0: return
	var k := clampf(sqrt(dmg / 40.0), 0.5, 3.0); me.fx.spark(at - dir * 0.2, roundi(3.0 * k) + (4 if weak else 0), 7.0 + 3.0 * k, 0.09 + 0.02 * k, 0.4, -dir * 0.7); me.hear("giant_hit", 0.55 + 0.2 * k, at, me.rng.randf_range(0.9, 1.12) * (1.2 if weak else 1.0))
	if me.rng.randf() < 0.35 * k: me.fx.steam(at, -dir * 2.0 + Vector3(0, 3.0, 0), 0.28 + 0.12 * k, 0.4)
## set alight (the flame thrower): where it caught him it goes on burning a while, into the flesh, whatever he holds before it
static func burning(en: Enemies, f: Enemies.Foe, dmg: float) -> void:
	if not on(f) or me.lit.is_empty(): return
	var q: Dictionary = me.lit.part
	if q.off or me.dead: f.burn_t = 0.0; return
	var a: Vector3 = (q.o as Vector3) + f.pos; var at := a.lerp((q.o2 as Vector3) + f.pos, me.lit.k) if q.has("o2") else a; at += (me.lit.n as Vector3) * float(q.r)
	if en.fx and me.rng.randf() < 0.8: en.fx.glow(at + Vector3(me.rng.randfn(), me.rng.randfn(), me.rng.randfn()) * 0.6, Vector3(0, 2.4, 0), me.rng.randf_range(0.5, 1.0), 0.24, 0.06, Enemies.BURN_COLS[me.rng.randi() % 2], -1.0, 1.5)
	if dmg > 0.0: me.inner = true; f.hit_part = q; f.hit_at = Engine.get_process_frames(); en.damage(f, dmg, at, Vector3.ZERO, false, true); me.inner = false
## near or far, he is always drawn; how fine by the camera (GiantArt.Rig.frame)
static func lod(f: Enemies.Foe, phone: bool, esh: float) -> void:
	f.g.visible = true; f.awake = true
	if on(f): me.rig.least = GiantArt.least(phone); me.rig.mis[3].visible = not phone and esh > 0.0

# ---------------- made ----------------
func _made(t: ToyFoes, f: Enemies.Foe, opts: Dictionary) -> void:
	tf = t; e = f; rng.seed = 5219; e.k = {"giant": true, "reach": REACH}; e.parts = _capsules(); GiantWay.short = [false, false]
	rig = GiantArt.make(e.g); rig.pose.close = 5.6; mv = GiantMoves.new(rig); fx = GiantFx.new(); t.en.add_child(fx); storm = GiantStorm.new(); storm.b = self; storm.fx = fx; t.en.add_child(storm); dry = GiantDry.new(); t.en.add_child(dry)
	fx.top = 46.0; fx.slim = 20.0; fx.lit = Vector3(1.0, 0.98, 0.95); fx.dim = Vector3(0.52, 0.51, 0.52); fx.sun = Vector3(0.3, 0.9, 0.3).normalized()
	for i in 2: rig.mats[i].set_shader_parameter("tone", TONE); rig.mats[i].set_shader_parameter("pale", PALE)
	for i in 6: hp.push_back(HP[i]); full.push_back(HP[i])
	way = GiantWay.new(); GiantBlows.measure(); blows = GiantBlows.new(self); mind = GiantMind.new(self); mind.stand_at(Vector3(START.x, 0, START.z), opts.get("yaw", 0.0)); _place(0.0)
const TONE := Vector3(0.62, 0.72, 0.84); const PALE := 0.42
static func _capsules() -> Array:
	var o := []; var H := [[GiantBones.B_UAL, GiantBones.B_FAL, GiantBones.B_HANDL, GiantBones.HAND_L[0]], [GiantBones.B_UAR, GiantBones.B_FAR, GiantBones.B_HANDR, GiantBones.HAND_R[0]]]; var L := [[GiantBones.B_THL, GiantBones.B_SHL, GiantBones.B_FTL], [GiantBones.B_THR, GiantBones.B_SHR, GiantBones.B_FTR]]; var Z := Vector3.ZERO
	for s in 2:
		var h: Array = H[s]; var l: Array = L[s]; var x := 1.0 if s == 0 else -1.0
		o.push_back(_part(s, "upper", 1.75, h[0], Z, h[1], Z)); o.push_back(_part(s, "fore", 1.30, h[1], Z, h[2], Z, true)); o.push_back(_part(s, "hand", 1.40, h[2], Z, h[2], (h[3] as Vector3) * 3.0, true))
		o.push_back(_part(2 + s, "thigh", 2.25, l[0], Z, l[1], Z)); o.push_back(_part(2 + s, "shin", 1.70, l[1], Vector3(0.35 * x, 0, -0.35), l[2], Vector3(0, 1.0, 0), true)); o.push_back(_part(2 + s, "foot", 1.45, l[2], Vector3(0, -0.8, -1.2), l[2], Vector3(1.5 * x, -0.9, 4.0), true))
	o.push_back(_part(TORSO, "pelvis", 3.35, GiantBones.B_HIPS, Vector3(-1.2, 0.2, 0), GiantBones.B_HIPS, Vector3(1.2, 0.2, 0))); o.push_back(_part(TORSO, "belly", 3.85, GiantBones.B_SPINE, Z, GiantBones.B_CHEST, Z)); o.push_back(_part(TORSO, "chest", 4.10, GiantBones.B_CHEST, Vector3(-1.9, 4.6, 0), GiantBones.B_CHEST, Vector3(1.9, 4.6, 0)))
	o.push_back(_part(TORSO, "nape", 1.80, GiantBones.B_CHEST, Vector3(-3.3, 8.1, -0.5), GiantBones.B_CHEST, Vector3(3.3, 8.1, -0.5)))
	o.push_back(_part(HEAD, "neck", 1.70, GiantBones.B_NECK, Z, GiantBones.B_HEAD, Z)); var hd := _part(HEAD, "head", 2.10, GiantBones.B_HEAD, Vector3(0, 1.45, 0.3), GiantBones.B_HEAD, Z); hd.weak = true; hd.erase("o2"); o.push_back(hd); return o
static func _part(pool: int, id: String, r: float, a: int, u: Vector3, b: int, v: Vector3, end := false) -> Dictionary: return {"pool": pool, "id": id, "r": r, "mult": 1.0, "weak": false, "bomb": false, "off": false, "end": end, "o": Vector3.ZERO, "o2": Vector3.ZERO, "seg": [a, u, b, v]}
func _lay() -> void:
	var p := rig.pose
	for q: Dictionary in e.parts:
		var s: Array = q.seg; q.o = p.P[s[0]] + p.G[s[0]] * (s[1] as Vector3) - e.pos
		if q.has("o2"): q.o2 = p.P[s[2]] + p.G[s[2]] * (s[3] as Vector3) - e.pos
## the part of him nearest to a place: [the part, where on him, how far off it is (under nought: within him)]
func near(p: Vector3) -> Array:
	var best := INF; var q := {}; var c := Vector3.ZERO
	for x: Dictionary in e.parts:
		if x.off: continue
		var a: Vector3 = (x.o as Vector3) + e.pos; var m := Geometry3D.get_closest_point_to_segment(p, a, (x.o2 as Vector3) + e.pos) if x.has("o2") else a; var d := p.distance_to(m) - float(x.r)
		if d < best: best = d; q = x; c = m
	var out := p - c; var l := out.length(); return [q, c + out / maxf(l, 0.01) * minf(q.r, l), best]

# ---------------- how he is ----------------
## where you stand, for what meets you, what you hear and what you see of him; and where he takes you to be, for whatever he does about you: the
## same place, but while 바람걸음 hides you, when for his turn a ghost stands where he last knew of you and then tries (WindWalk.lose, 1.107.0)
func body() -> Player: return tf.en.body()
func you() -> Vector3: return body().pos
func aim() -> Vector3: return tf.player.pos
func has_arm(s: int) -> bool: return not lost[s]
func arms() -> int: return (0 if lost[0] else 1) + (0 if lost[1] else 1)
## which of his legs end at the knee: 1 the left, 2 the right, 3 both
func legs() -> int: return (1 if GiantWay.short[0] else 0) | (2 if GiantWay.short[1] else 0)
## how much of him is left (what Game and the bar over the clock have for his health): his body's share or his head's, whichever is less
func left() -> float: return minf(hp[TORSO] / full[TORSO], hp[HEAD] / full[HEAD])
## how hard he has been hit, all told: 0 at first, 1, 2 at the last (he goes faster then)
func fury() -> int:
	var s := 0.0
	for i in 4: s += hp[i] / full[i]
	var k := minf(left(), 0.5 * left() + 0.125 * s + 0.12); return 0 if k > 0.66 else 1 if k > 0.33 else 2
func hear(nm: String, gain: float, at: Vector3, pitch := 1.0) -> void: Snd.toy(nm, eased(nm, gain, at.distance_to(Snd.listener)), at, pitch)
## how loud one of his sounds is let be. A blow at your feet came to more than twice what a loudspeaker can give: its tops were cut off
## flat, half a second of rasp in place of a thud. What reaches your ear of a sound (its gain, the distance as Snd.toy reckons it, the
## file's own highest point: TOP) grows ever more slowly from SOFT on, as through a compressor: the loudest of them all stays under the
## top at no distance at all, and near is still louder than far
const TOP := {"giant_block": 0.35, "giant_burn": 0.74, "giant_burst": 0.75, "giant_charge": 0.79, "giant_dash": 0.76, "giant_die": 0.64, "giant_flood": 0.44, "giant_grunt": 0.34, "giant_guard": 0.76, "giant_hit": 0.36,
	"giant_land": 0.79, "giant_plunge": 0.64, "giant_roar": 0.56, "giant_roar_s": 0.53, "giant_shock": 0.75, "giant_smash": 0.79, "giant_step": 0.76, "giant_swing": 0.48, "giant_thunder": 0.36, "giant_zap": 0.75}
const SOFT := 0.40
const SLOPE := 0.435
static func eased(nm: String, gain: float, far: float) -> float:
	var p := gain * clampf(1.6 / (1.0 + far * 0.09), 0.04, 1.0) * float(TOP.get(nm, 0.5)) / Snd.SCALE; return gain if p <= SOFT else gain * pow(p / SOFT, SLOPE - 1.0)
func flash(k: float, at: Vector3) -> void: _glare = maxf(_glare, k * clampf(1.4 - at.distance_to(you()) / 70.0, 0.25, 1.0) * (0.45 if bool(Store.settings.get("flashLess", false)) else 1.0))
func shake(k: float, at: Vector3) -> void: var p := body(); p.shake = maxf(p.shake, k * clampf(1.15 - at.distance_to(p.pos) / 60.0, 0.0, 1.0))
## is he before your eyes, turned yaw's way (a man of forty-three metres needs no arrow then: Hud.aims)
static func plain(f: Enemies.Foe, yaw: float) -> bool: return on(f) and absf(wrapf(atan2(me.you().x - f.pos.x, me.you().z - f.pos.z) - yaw, -PI, PI)) < 0.95
## what his bar on the screen shows (GiantBar): {} until he roars, {"dead": the part that ended it} once he has fallen
static func bar_ctx() -> Dictionary:
	if me == null: return {}
	var b := me
	if b.dead: return {"dead": HEAD if b.hp[HEAD] <= 0.0 else TORSO}
	if b.mind.stage == 0: return {}
	var h := []
	for i in 6: h.push_back(clampf(b.hp[i] / b.full[i], 0.0, 1.0))
	return {"hp": h, "lost": b.lost, "spent": b.spent, "guard": snappedf(clampf(b.mv.guard, 0.0, 1.0), 0.01), "held": b.raised, "bare": b.arms() == 1, "open": b.bare_t > 0.6 and b.arms() > 0, "part": b.shown, "part_t": b.shown_t}
func note(what: String, n := 1.0) -> void: stats[what] = float(stats.get(what, 0.0)) + n
## what he does to you: false if you slipped it (바람걸음), or are still in the air from the last one
func hurt(dmg: float, from: Vector3, kb := 0.0, up := 0.0, why := "") -> bool:
	var p := body()
	if p.hp <= 0.0 or dead or (clock - _hurt_at < 0.4 and why != "flood"): return false
	if p.slip(from): return false
	var was := p.hp; p.hurt(dmg * e.dmg_mul, from, "body", true); note("hurt_" + why, was - p.hp); note("hits_" + why)
	if why != "flood": _hurt_at = clock
	if (kb > 0.0 or up > 0.0) and not p.held and p.invuln <= 0.0 and not p.firm: var d := Vector3(p.pos.x - from.x, 0, p.pos.z - from.z); p.launch((d.normalized() if d.length() > 0.05 else Vector3.BACK) * kb + Vector3(0, up, 0))
	return true

# ---------------- what is done to him ----------------
func _took(en: Enemies, dmg: float, at: Vector3, dir: Vector3, weak: bool, part: Dictionary) -> float:
	if dead: return -1.0
	var q: Dictionary = part if part.has("pool") else near(at)[0]; var i: int = q.pool; var by := -1; mind.woken()
	if weak: dmg *= SURE / LivingFoes.head_of(en.cause)
	if en.cause == "flame" and not inner: var a: Vector3 = (q.o as Vector3) + e.pos; var c: Vector3 = (q.o2 as Vector3) + e.pos if q.has("o2") else a; var m := Geometry3D.get_closest_point_to_segment(at, a, c); lit = {"part": q, "k": m.distance_to(a) / maxf(a.distance_to(c), 0.01), "n": (at - m).normalized()}
	if i >= TORSO and not inner:
		sore = 0.0
		if mv.guard > 0.55 and _before(dir): by = _cover(at, i)
		if by >= 0: i = by; dmg *= THROUGH; stops += 1; stop_t = 0.0; stop_at = at; _stopped(at, dir)
	elif i <= ARM_R and raised: sore = 0.0
	if i < TORSO and hp[i] <= 0.0: i = TORSO; dmg *= PAST
	var was := hp[i]; hp[i] = maxf(0.0, was - dmg); note("dmg_%d" % i, was - hp[i]); shown = i; shown_t = 0.0; hit_t = 0.0
	if dmg >= 90.0 and by < 0: var f := rig.pose.G[GiantBones.B_CHEST].transposed() * dir; mv.jolt += Vector3(f.z, f.x, 0.0) * minf(dmg * 0.00035, 0.11)
	if i < TORSO:
		if not lost[i] and hp[i] <= full[i] * HALF: _lose(i)
		elif was > 0.0 and hp[i] <= 0.0: _burnt_out(i)
	var k := left() * e.max_hp; e.hp = k + dmg; return dmg   # (Enemies.damage takes it off again)
## is it from before him, where his arms are
func _before(dir: Vector3) -> bool: var f := rig.pose.G[GiantBones.B_CHEST].z; var d := Vector2(dir.x, dir.z); return d.length() < 0.05 or -d.normalized().dot(Vector2(f.x, f.z).normalized()) > 0.10
## which arm stops it: the nearer, of those he has; one alone does not cover his head (-1: none)
func _cover(at: Vector3, i: int) -> int:
	if arms() == 0 or (arms() == 1 and i == HEAD): return -1
	if arms() == 1: return 1 if lost[0] else 0
	var p := rig.pose; return 0 if (p.P[GiantBones.B_FAL] + p.P[GiantBones.B_HANDL]).distance_squared_to(at * 2.0) < (p.P[GiantBones.B_FAR] + p.P[GiantBones.B_HANDR]).distance_squared_to(at * 2.0) else 1
## what shows of a shot his arms stop: the current about them flares up where it came
func _stopped(at: Vector3, dir: Vector3) -> void:
	hear("giant_block", 1.1, at, rng.randf_range(0.92, 1.1)); fx.spark(at - dir * 0.6, 7, 13.0, 0.12, 0.35, -dir * 0.8)
	if fx.bolts_on() < 14: var p := rig.pose; var a := p.P[GiantBones.B_HANDL if rng.randf() < 0.5 else GiantBones.B_FAR]; fx.bolt(a, at - dir * 0.8, 0.13, 0.20, 0.18, 1, 1.0)
## an arm or a leg at half: what is past the elbow or the knee burns away
func _lose(i: int) -> void:
	lost[i] = true; gone_t[i] = 0.0; raised = false; note("lost")
	for q: Dictionary in e.parts: if q.pool == i and q.end: q.off = true
	var at := _edge(i, 0.6); hear("giant_burn", 1.5, at); flash(0.9, at); shake(0.25, at); fx.spark(at, 60, 26.0, 0.2, 0.9)
	for k in 5: fx.bolt(at, at + Vector3(rng.randfn(), rng.randfn(), rng.randfn()) * 7.0, 0.3, 0.34, 0.2, 2)
	_supply(); _say(GiantSays.gone(i)); mind.wounded(i)
## what you spent on the limb given back, as an ammo box gives it: a long fight is not to end with a pistol
func _supply() -> void:
	var g: Game = tf.game
	if g == null: return
	for id in g.guns.slots: var W: Dictionary = Custom.weapon(id); g.guns.wstate[id].mag = W.mag; g.guns.wstate[id].reserve = W.reserve
	Snd.play("pickup_ammo")
## not a round left in any of your guns (the pistol's have an end too since 1.109.0): a little later a third of all they carry, as
## 2-1 and 2-2 give. Nothing in this room lets ammunition fall, and no ruler reaches his body or his head: else the fight could
## come to a stand
const EMPTY_T := 3.0; const EMPTY_GIVES := 1.0 / 3.0
var _empty_t := 0.0
func _help(dt: float) -> void:
	var g: Game = tf.game
	if g == null or g.guns == null or not g.guns.spent(): _empty_t = 0.0; return
	_empty_t += dt
	if _empty_t >= EMPTY_T: _empty_t = 0.0; g.guns.supply(EMPTY_GIVES); Snd.play("pickup_ammo", 1.0, null, true); _say(GiantSays.SOME)
func _burnt_out(i: int) -> void:
	spent[i] = true; hear("giant_burn", 1.1, _edge(i, 0.0), 0.85); note("spent"); _say(GiantSays.spent(i)); mind.spent(i)
## a place along the end of a limb: 0 at the elbow or the knee, 1 at the wrist or the ankle
func _edge(i: int, k: float) -> Vector3: var b: Array = GiantPose.LIMB[i]; return rig.pose.P[b[1]].lerp(rig.pose.P[b[2]], k)
func _say(w: String) -> void: if tf.game != null: tf.game.say_feed(w)
func _burning(dt: float) -> void:
	_smoke -= dt; var puff := _smoke <= 0.0
	if puff: _smoke = 0.05
	for i in 4:
		if spent[i]: rig.char_[i] = minf(rig.char_[i] + dt * 0.9, 1.0)
		if not lost[i]: continue
		var T: float = BURN[i]; var was := gone_t[i]; gone_t[i] += dt; var k := minf(gone_t[i] / T, 1.0)
		if was < T:
			var at := _edge(i, 1.0 - k); rig.cut_limb(i, 1.0 - k if k < 1.0 else 0.0, 1.0); fx.spark(at, 5, 12.0, 0.16, 0.7, Vector3(0, -0.3, 0)); fx.steam(at, Vector3(0, 7, 0), 0.9, 0.5, Color(0.86, 0.80, 0.76))
			if rng.randf() < dt * 14.0: fx.bolt(at, at + Vector3(rng.randfn(), rng.randfn(), rng.randfn()) * 5.0, 0.2, 0.3, 0.22, 1)
			if k >= 1.0 and i >= LEG_L: _down(i - LEG_L)
		else:
			rig.cut_limb(i, 0.0, lerpf(1.0, 0.24, smoothstep(0.0, 7.0, gone_t[i] - T)))
			if puff and rng.randf() < 0.5: fx.steam(_edge(i, 0.0), Vector3(rng.randfn() * 0.6, 4.5, rng.randfn() * 0.6), 0.55, 0.34, Color(0.42, 0.39, 0.38))
## the leg is gone: down he comes on that knee
func _down(s: int) -> void:
	var sh := GiantBones.B_SHL if s == 0 else GiantBones.B_SHR; var S := mv.stands(); rig.pose.foot[s].origin = rig.pose.P[sh]; GiantWay.short[s] = true; mind.fall(s, S)

# ---------------- the guard ----------------
func can_guard() -> bool: return arms() > 0 and bare_t <= 0.0 and not mind.busy()
func lower(rest := 0.5) -> void:
	if raised: raised = false; bare_t = maxf(bare_t, rest)
func _raise(dt: float) -> void:
	bare_t = maxf(0.0, bare_t - dt); sore += dt; shown_t += dt; stop_t += dt
	if raised:
		up_t += dt
		if arms() == 0 or mind.busy(): raised = false; bare_t = 0.3
		elif sore > KEEP: lower()
		elif up_t > LONGEST: raised = false; mind.burst()
	elif sore < 0.25 and can_guard():
		raised = true; up_t = 0.0; note("guards"); hear("giant_guard", 1.2, rig.pose.P[GiantBones.B_CHEST])
		GiantSays.teach(tf.game, "guard")
	mv.guard = move_toward(mv.guard, 1.0 if raised else 0.0, dt / (UP_T if raised else DOWN_T))

# ---------------- once a frame ----------------
func _update(dt: float) -> void:
	clock += dt; hit_t += dt; mind.think(dt); _raise(dt); mv.jolt *= exp(-dt * 6.5); var was := mv.t; mv.step(dt); mind.passed(was, mv.t, dt)
	for f: Dictionary in mv.falls: _tread(f)
	_burning(dt); _place(dt); storm.frame(dt); _shove(); _vapour(dt); _help(dt)
func _place(dt: float) -> void:
	var r := rig.pose.root; e.pos = Vector3(r.x, 0.0, r.z); e.yaw = 0.0; e.g.position = e.pos; e.g.rotation = Vector3.ZERO; rig.root.position = -e.pos; _lay()
	if _boxed.distance_to(e.pos) > 4.0 or _boxed == Vector3.INF: _boxed = e.pos; for m in rig.mis: m.custom_aabb = AABB(e.pos - Vector3(38, 8, 38), Vector3(76, 66, 76))
	rig.flash = maxf(rig.flash, maxf(_glare * 0.5, 0.10 * (1.0 - smoothstep(0.0, 0.10, hit_t)))); rig.frame(dt, tf.en.cam.global_position if tf.en.cam != null and tf.en.cam.is_inside_tree() else you() + Vector3(0, 1.6, 0))
## a foot comes down (his knee): heard and felt; whoever is under it is trodden on, and it shakes the floor about it
func _tread(f: Dictionary) -> void:
	var h: float = f.hard; var at: Vector3 = f.at; dry.press(at); hear("giant_step", 1.15 * minf(h, 1.6), at, rng.randf_range(0.93, 1.07)); shake(0.16 * h, at); fx.dust(at + Vector3(0, 0.4, 0), 4, 9.0 * minf(h, 1.8), 4.6, Color(0.95, 0.93, 0.90, 0.28), 1.5, 0.25)
	if h >= 2.0 or mind.stage < 2 or mind.act.get("nm", "") == "crash": return   # (a stamp does its own; and the foot he saves himself with as he falls on a knee is not meant for you)
	var d := Vector2(you().x - at.x, you().z - at.z).length(); smash(at, 3.2, DMG.tread, 2.0)
	if d < 3.2 and you().y < 1.6: hurt(DMG.tread, at, 8.0, 5.0, "tread")
	elif d < 13.0: storm.wave(at, STEP[0], STEP[1], STEP[2], DMG.step, "step")
## what a blow of his does to your giant turret, while one stands (HeroTower: what stage 6 finished as the dwarf leaves you): as 2-2's giant's
func smash(at: Vector3, out: float, dmg: float, full := 0.0) -> void: if tf.en.tower != null: tf.en.tower.blast(at + Vector3(0, 0.6, 0), out, dmg, full, 0.4)
## you are kept out of what of him is down at your height
func _shove() -> void:
	var p := body()
	if p.hp <= 0.0 or p.held or p.pos.y > 16.0: return
	for q: Dictionary in e.parts:
		if q.off or not q.has("o2"): continue
		var a: Vector3 = (q.o as Vector3) + e.pos; var b: Vector3 = (q.o2 as Vector3) + e.pos
		if minf(a.y, b.y) - float(q.r) > p.pos.y + 1.7 * p.size: continue
		var hf := 0.85 * p.size; var y := p.pos + Vector3(0, hf, 0); var m := Geometry3D.get_closest_point_to_segment(y, a, b); var d := Vector2(y.x - m.x, y.z - m.z); var l := d.length(); var up := maxf(absf(y.y - m.y) - hf, 0.0); var r := sqrt(maxf(float(q.r) * float(q.r) - up * up, 0.0)) + Player.R
		if r <= Player.R + 0.05 or l >= r: continue
		var u := d / l if l > 0.05 else Vector2(1, 0); var k := minf(r - l, 0.6); p.pos = Phys.move_xz(p.pos, u.x * k, u.y * k, Player.R, Player.HEIGHT, 0.4)[0]
## white steam off his shoulders and his neck, thicker the angrier he is
func _vapour(dt: float) -> void:
	_steam -= dt
	if _steam > 0.0: return
	var f := fury(); if f == 2: GiantSecret.fetch()
	_steam = [0.075, 0.05, 0.034][f]; var ch := rig.pose.G[GiantBones.B_CHEST]; var x := rng.randf_range(3.2, 6.0) * (1.0 if rng.randf() < 0.5 else -1.0); fx.steam(rig.pose.P[GiantBones.B_CHEST] + ch * Vector3(x, 8.4 - absf(x) * 0.18, -1.4), ch * Vector3(signf(x) * 1.2, 0, -2.4) + Vector3(0, 5.6 + f, 0), 0.72, 0.42)
	if f > 0 and rng.randf() < [0.0, 0.05, 0.11][f]: spark_off()
## the current about him: a bolt from one part of him to another, or into the air
func spark_off(n := 1, r := 9.0) -> void:
	var p := rig.pose; var B := [GiantBones.B_CHEST, GiantBones.B_HEAD, GiantBones.B_FAL, GiantBones.B_FAR, GiantBones.B_HIPS, GiantBones.B_UAL, GiantBones.B_UAR]
	for i in n: var a: Vector3 = p.P[B[rng.randi() % B.size()]] + Vector3(rng.randfn(), rng.randfn(), rng.randfn()) * 1.8; fx.bolt(a, a + Vector3(rng.randfn(), rng.randfn(), rng.randfn()) * r * 0.6, rng.randf_range(0.12, 0.26), 0.30, 0.22, 2)
## what goes on whether he acts or not (ToyFoes.tick): the clouds, the bolts, the light of them
static func tick(dt: float) -> void:
	if me == null: return
	var b := me; b._glare = maxf(b._glare * exp(-dt * 9.0) - dt * 0.1, 0.0); b.dry.frame(dt, b.you()); b.fx.frame(dt, b.tf.en.cam.global_position if b.tf.en.cam != null and b.tf.en.cam.is_inside_tree() else b.you())

# ---------------- his end ----------------
## his body or his head has nothing left (ToyBreak.fell): all he had loose is over, and he burns out from within
static func fell(f: Enemies.Foe) -> void:
	f.k.dead = "giant"
	if on(f): me._fell()
func _fell() -> void:
	dead = true; raised = false; lower(); storm.calm(); mind.stop(); mind.act = {}; mv.play(blows.die(), 0.0, 0.3); hear("giant_die", 1.6, rig.pose.P[GiantBones.B_HEAD]); flash(1.0, e.pos); shake(0.5, e.pos); spark_off(8, 16.0)
	var u := you() - e.pos; u.y = 0.0; u = u.normalized() if u.length() > 1.0 else Vector3.BACK; e.k.chest_at = GiantWay.floor_near(e.pos + u * 13.0)
## his turn while he goes (ToyBreak.dying): true once there is nothing of him left
static func dying(f: Enemies.Foe, dt: float) -> bool: return me._dying(dt) if on(f) else true
const DIE_T := 5.4
func _dying(dt: float) -> bool:
	dead_t += dt; clock += dt; mv.guard = move_toward(mv.guard, 0.0, dt * 4.0); mv.step(dt); _burning(dt); var k := smoothstep(1.4, 3.4, dead_t); rig.burn_all = k; rig.ash = smoothstep(2.7, 5.1, dead_t); _place(dt); storm.frame(dt)
	var p := rig.pose
	if dead_t < 3.0 and rng.randf() < dt * 16.0: spark_off(1, 15.0)
	if dead_t > 1.2 and rng.randf() < dt * 40.0: var b := rng.randi() % 57; fx.steam(p.P[b], Vector3(rng.randfn(), 7.0, rng.randfn()), 1.1, 0.5, Color(0.40, 0.37, 0.36).lerp(Color(0.9, 0.88, 0.86), rng.randf()))
	if dead_t > 2.6 and dead_t < 5.0 and rng.randf() < dt * 50.0: var b := rng.randi() % 57; fx.spark(p.P[b], 4, 7.0, 0.14, 1.3, Vector3(0, 0.8, 0))
	return dead_t >= DIE_T
