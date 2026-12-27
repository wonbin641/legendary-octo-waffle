class_name Colossus
extends RefCounted
## Stage 2-2's boss as he fights (1.102.0, the owner's: "이 거대 좀비 보스가 스테이지2-2의 보스이고 굉장히 세. … 울부짖을때 온 몸의
## 좀비들이 같이 울부짖어서 무리의 울부짖음이 되게해.", and "주변 좀비들을 잡아먹으면서 체력을 회복해. … 바로 이렇게 말이야", with a film of it).
## One of Enemies' foes (Foe.big) whose body is ColossusRig's and ColossusArt's, sixteen metres of it, and round whose feet the dead
## run (Dead: ordinary zombies of stage 2's, moved from here while they run with him). Here is what he does: where he goes, the
## blows, the roar of all of them, the handful of the dead he lifts to his mouth and the health it gives him; and what is done to
## him: a shot meets the rods and heads his bones carry, each of the 200 heads bursts by itself (and roars no more), the sores and
## the open mouth are where he is soft. Three phases, by his health; what he eats never takes him back over a line he has crossed.
## Nothing here waits on a clock of its own: everything goes by the game's dt.

const SIZE := 1.3                                  # (his 12.5 m times this: sixteen)
const HP := 30000.0                                 # (the most of any in the game: 응애 has 27,000)
const NAME := "시체 거인"
const LINES := [1.0, 0.66, 0.33, 0.0]              # where each phase begins; the last, his end
const HEAD_HP := 70.0; const HEAD_PAY := 110.0     # a head of the 200: what it takes, and what its loss costs him besides
const POISE := 3600.0                              # so much into the sores or the mouth (it wears off: POISE_OFF a second), and he goes down on a knee; each time it takes more
const POISE_OFF := 70.0
const CHOKE := 520.0                               # so much into the hand that holds them, or the mouth, and he drops them
const SWALLOW := [0.019, 0.005]                    # what one of the dead gives him, of his full health: eaten alive; already dead
const SUPPLY := 1.0 / 3.0                           # what each of his phases gives your guns back, of all they carry
const REGROW := 2                                  # ...and how many of his lost heads
# ---- his blows: [what it costs you, full within so many metres, nothing beyond] ----
const SLAM := [380.0, 2.5, 4.4]; const PUNCH := [310.0, 2.0, 3.5]; const STOMP := [340.0, 2.2, 3.8]; const SWEEP := 280.0; const CHARGE := 360.0; const TREAD := 130.0
const CAR := [450.0, 1.9, 5.0]; const LATE := 0.3; const TORN := 90.0
const RING_V := 12.5                               # (how fast the road's wave runs)
const ROAR_R := 50.0; const ROAR_DPS := 66.0
const FLOCK := [13, 15, 17]; const HUNTERS := [3, 5, 7]   # how many of the dead are about him, and how many of them after you at most, by phase
const DEAD_HP := 84.0                              # (as stage 2-1's: one round to the head is enough, the pistol's too)
const LEAVES := 3                                  # every how many of them killed leaves you something: an antidote while you have fewer than two, else a potion (and with none left to you, and none lying about, the very next one does)
const REST := [[1.2, 2.0], [0.8, 1.4], [0.45, 0.95]]; const FAST := [1.0, 1.08, 1.2]; const PACE := [4.6, 5.2, 6.0]; const JOG := 1.45; const HURRY := 1.3   # (how fast he walks; far from you he comes on at so many times that, and from right across the city at so many times that again: the wide city of 1.107.0 is no way to be rid of him)
const EAT_EVERY := [25.0, 20.0, 16.0]; const ROAR_EVERY := [36.0, 29.0, 23.0]
# ---- the rest of what his phases change, and from how far he does what: named here since the enemy book tells it all (BossBook, 1.111.0), and reads it here ----
const THROW_EVERY := [[8.0, 12.0], [6.0, 10.0], [4.0, 8.0]]; const TEAR_EVERY := [[15.0, 20.0], [12.0, 17.0], [9.0, 14.0]]; const CHARGE_EVERY := [[15.0, 21.0], [12.0, 18.0], [9.0, 15.0]]; const STOMP_EVERY := 2.6
const TEAR_FROM := 1                               # (the phase he begins to tear the dead off himself in)
const CHARGE_V := [10.4, 11.5, 12.6]; const RUSH := [0.2, 0.4, 0.6]; const RUSH_FROM := [8.0, 40.0]   # how fast he charges; how often he does so straight after a throw (always after a roar), and with you how far off
const AGAIN := 0.35; const BREATH := [0.8, 0.6, 0.4]    # how often the other fist follows one that missed (from his second phase on, always); so much longer a rest after a blow that had you
const CALLED := [4, 6, 8]; const HUNT_EVERY := [[4.5, 7.5], [3.5, 6.5], [2.5, 5.5]]   # how many of the dead a roar brings; how long till the next of them goes for you
const HANDFUL := 4; const EAT_UNDER := 0.955       # how many he takes up at once; under how much of what he can have back he eats
const FROM := {"slam": [3.8, 11.0], "punch": [3.8, 11.0], "stomp": [0.0, 6.2], "sweep": [4.6, 10.2], "throw": [9.5, 58.0], "tear": [8.0, 46.0], "charge": [13.0, 36.0]}; const INDOORS := 12.4   # (his fists', with you in a building)
const WAVE := {"slam": [15.0, 170.0], "stomp": [9.5, 140.0]}; const NEAR_CAR := 260.0; const AIR := [0.5, 1.5]   # the road's wave: how far, and what it costs; near where a thing he threw comes down, at most (_crash has it written out; the checks hold the two together); how long it is in the air (and LATE more)
const ROAR_LEAST := 0.35; const ROAR_SLOW := 0.6   # what is left of the roar with all their heads gone; how fast you walk in it
const POISE_UP := 0.22; const WAKE := [34.0, 6.0]; const RISING := 0.5   # so much more each time he has been down; how near you come, or how long he sleeps on; what of a shot he feels as he gets up

enum { COME, RUN, BAIT, HUNT, HAND, MOUTH, FLY, LIE }
## one of the dead round him
class Dead:
	var e: Enemies.Foe; var of: Colossus; var st := COME; var t := 0.0; var wild := true; var way := 1.0; var r := 8.0; var sp := 4.6
	var to := Vector3.ZERO; var v := Vector3.ZERO; var spin := Vector3.ZERO; var slot := 0; var off := Vector3.ZERO; var stuck := 0.0; var path := PackedVector2Array(); var at := 0; var moan := 0.0; var cry := 0.0; var hit := false; var back := false; var stop = null; var there := Vector3.INF; var told_t := 0.0; var sig := -1; var grown := 1.0; var std: Array = []   # (std: where a shot meets it as it stands: Enemies._build's parts)
	func held() -> bool: return st == HAND or st == MOUTH or st == FLY
	func middle() -> Vector3: return e.g.global_position + e.g.global_basis.y * 0.9   # (of its body, whichever way up it is in the air)

var en: Enemies; var e: Enemies.Foe; var game = null; var player: Player; var fx: Fx; var ruins: Ruins = null
var body: ColossusArt.Body; var rig: ColossusRig; var R := RandomNumberGenerator.new(); var root: Node3D
var mode := "heap"; var phase := 0; var n := 0; var t := 0.0; var age := 0.0
var left := ColossusArt.HEADS; var hh := PackedFloat32Array(); var healed := 0.0; var eaten := 0; var hungry := 0.0; var mend := 0.0; var mend_t := 0.0   # (hungry: turning to his meal, so much longer at most; mend: what he has just got back, for the HUD)
var poise := 0.0; var falls := 0; var choke := 0.0; var wait := 1.5; var go := Vector3.ZERO; var last_act := ""; var next := ""
var cd := {"roar": 14.0, "eat": 12.0, "throw": 7.0, "tear": 6.0, "charge": 9.0, "stomp": 0.0}
var herd: Array[Dead] = []; var hand: Array[Dead] = []; var meal := Vector3.ZERO; var spawn_t := 0.0; var hunt_t := 6.0; var called := 0; var drops := 0; var foiled := 0
var rings: Array = []; var fly: Array = []; var bleeds: Array = []
var held_car = null; var car_xf := Transform3D.IDENTITY; var aim := Vector3.ZERO; var run_way := Vector3.ZERO; var ran := 0.0; var struck_ := false; var pal_had := false; var tower_had := false; var arm0: Array = []
var braced := false; var _roar_t := 0.0; var _roar_sum := 0.0; var _mist := 0.0; var told := {}; var _pops := 0; var _pop_f := -1; var _slowed := false; var _mur := 0.0; var _hurt_snd := 0.0; var _cam := Transform3D.IDENTITY; var _in_blast := false; var _spare := 0.0
var had_you := false                                  # (whether what he is at now has struck you hard)
# (협동, 1.112.0, CrewGiant) a friend's copy moves him and his dead as the host's tells it, and decides nothing (led); whom he goes for
# may be any of us, whom his blows meet is each copy's own to say
var led := false; var _theirs := 0.0; var to_pos := Vector3.INF; var to_yaw := 0.0; var to_go := Vector3.ZERO; var _as := false; var _of: Array = []
func _more() -> float: return en.crew.more if en.crew != null else 1.0
func _say(l: Array) -> void: if en.crew != null and not led and en.crew.own != null: en.crew.own.say(l)
func _prey() -> Player: return en.crew.one(e.whom) if en.crew != null else player
func _side(mine: bool) -> bool: return _as if led else mine
var blow := ""                                      # (what of his struck you last: the line on the sheet when you have fallen, Ui.GIANT_TIP)

# ---------------- made ----------------
func build(enemies: Enemies, foe: Enemies.Foe) -> void:
	en = enemies; e = foe; led = en.crew != null and not en.crew.host; R.seed = randi(); e.g = Node3D.new(); en.add_child(e.g); body = ColossusArt.Body.new(e.g, en.phone); rig = body.rig; e.no_far = true; e.giant = true; root = Node3D.new(); root.name = "ColossusThings"; en.add_child(root)
	hh.resize(ColossusArt.HEADS); hh.fill(HEAD_HP); en.add_bar(e, Enemies.BAR_RED); _measure()
	for i in ColossusRig.BODY.size(): ra.push_back(Vector3.ZERO); rb.push_back(Vector3.ZERO); e.parts.push_back({"o": Vector3.ZERO, "r": float(ColossusRig.BODY[i][4]) * 0.9, "mult": 1.0, "weak": false})
	for i in ColossusBones.SORES.size(): e.parts.push_back({"o": Vector3.ZERO, "r": float(ColossusBones.SORES[i][3]), "mult": 1.0, "weak": true})
	e.parts.push_back({"o": Vector3.ZERO, "r": 0.8, "mult": 1.0, "weak": true, "off": true})
	rig.stepped = _stepped
## once Enemies.spawn has given him his place, his size and his health: a heap of the dead at the crossing, till you come
func placed() -> void: rig.size = e.scale; rig.place(e.pos, e.yaw); rig.play("rise", false, 0.0, 0.01); rig.step(0.02, _eye()); e.eye_h = 11.0; _show(0.0)   # (a heap from the first picture of him on)
func join(r: Ruins) -> void:
	ruins = r; game = r.game; player = r.player; fx = r.fx; r.body = body   # (none of the dead about yet: what lies there is all of them, till he is up and they come running to him)
func clear() -> void:
	for d: Dead in herd + hand:   # (in his mouth it is on nobody's list)
		if d.st == MOUTH and is_instance_valid(d.e.g) and not d.e.g.is_queued_for_deletion(): d.e.g.queue_free(); d.e.bar.queue_free()
	if is_instance_valid(root): root.queue_free()
	if e != null: e.big = null; e = null
	rings.clear(); fly.clear(); herd.clear(); hand.clear(); en.animals.unwarn()
	if _slowed and player != null: player.slow_mul = 1.0

## where his chest is put: beside where he comes down, on open ground, the nearer to you of the two sides
func chest_spot() -> Vector3:
	var f := Basis(Vector3.UP, rig.yaw).z; var s := Vector3(f.z, 0, -f.x); var best := rig.pos + s * 7.0; var bd := 1e9
	for k in 14:
		var p := rig.pos + f * (float(k / 2) * 2.0 - 1.0) + s * (6.4 + 0.3 * (k / 2)) * (1.0 if k % 2 == 0 else -1.0)
		if Phys.collide_at(p.x, 0.05, p.z, 1.1, 2.0) != null or Phys.ground_at(p.x, 0.3, p.z, 0.5) > 0.1 or (ruins != null and not ruins.walkable(p.x, p.z)): continue
		var d := p.distance_to(player.pos) if player != null and en.crew == null else float(k)   # (협동: one place for all of us)
		if d < bd: bd = d; best = p
	if bd > 1e8 and ruins != null:   # (shut in by walls on both sides: the nearest open ground round him that you can walk to)
		for k in 160:
			var a := k * 2.4; var p := rig.pos + Vector3(sin(a), 0, cos(a)) * (5.6 + k * 0.08)
			if Phys.collide_at(p.x, 0.05, p.z, 0.9, 2.0) != null or Phys.ground_at(p.x, 0.3, p.z, 0.5) > 0.1 or not ruins.walkable(p.x, p.z): continue
			if player == null or en.crew != null or ruins.trail(player.pos, p).size() > 1: best = p; break
	return Vector3(best.x, 0.0, best.z)
## what must not be made ready in the middle of the fight (Fx.unseen: drawn once, where you do not see it)
func warm() -> Array:
	var what: Array = []; var w := RuinsArt.wave()
	for k: String in ["f", "h", "a"]:
		for l in 3:
			if l > 0 or not en.phone: what.push_back([ColossusArt.mesh(k, l), body.part[k], (body.part[k] as MeshInstance3D).layers])
	if not en.phone: what.push_back([ColossusArt.mesh("f", 2), body.stand, 1 << ((MoonShadow.CASTER if Gfx.fplus else Gfx.STAND_IN) - 1)])
	what.push_back([w.mesh, w, w.layers])
	# and the dead who come running once he is up (none is about as the stage begins): their three bodies take a fifth of a second to make
	var h := Node3D.new(); var z := ZombieArt.make(null, h, 0, 0)
	for l in range(1 if en.phone else 0, 3): what.push_back([ZombieArt.meshes()[l], z.mi, z.mi.layers])
	if not en.phone: what.push_back([ZombieArt.meshes()[2], z.stand, 1 << ((MoonShadow.CASTER if Gfx.fplus else Gfx.STAND_IN) - 1)])
	_ready_boom(); boom.warm(rig.pos + Vector3(0, 2.0, 0))
	var out := RhinoArt.tiny(what); w.free(); h.free(); return out

# ---------------- what a shot meets ----------------
var ra: Array[Vector3] = []; var rb: Array[Vector3] = []; var hc: Array[Vector3] = []   # (the rods' ends, the heads' middles: his own metres, now)
var _hp: Array[Vector4] = []; var _hb: Array = []; var _hr := PackedFloat32Array(); var _rn := -1; var _hn := -1; var _ha: Array = []; var _sk := {}
const SORE_ON := [ColossusBones.B_UARML, ColossusBones.B_BELLY, ColossusBones.B_CHEST, ColossusBones.B_HUMP, ColossusBones.B_FARMR, ColossusBones.B_THIGHR, ColossusBones.B_HIPS, ColossusBones.B_HUMP, ColossusBones.B_CHEST, ColossusBones.B_BELLY]
## the eight kinds of head as they are modelled (mesh "h", without the neck): the middle of each, and half as wide, as high and as deep as it is
const SKULL := [[Vector3(0.0, 0.034, 0.025), Vector3(0.088, 0.121, 0.112)], [Vector3(-0.001, 0.026, 0.023), Vector3(0.084, 0.120, 0.113)], [Vector3(0.0, 0.029, 0.015), Vector3(0.082, 0.115, 0.109)], [Vector3(0.0, 0.030, 0.025), Vector3(0.083, 0.123, 0.109)],
	[Vector3(0.0, 0.048, 0.014), Vector3(0.079, 0.112, 0.106)], [Vector3(0.0, 0.028, 0.014), Vector3(0.083, 0.101, 0.091)], [Vector3(0.0, 0.027, 0.017), Vector3(0.083, 0.123, 0.106)], [Vector3(0.0, 0.054, 0.013), Vector3(0.080, 0.130, 0.104)]]
const NECK := Vector3(0.0, -0.10, -0.03)     # (what each turns about: FOLK_SHADER's root)
## each head's middle as he is made, and the bones that carry it
func _measure() -> void:
	var l := ColossusArt.rows_of("h"); hc.resize(ColossusArt.HEADS)
	for i in ColossusArt.HEADS:
		var A := l[i * 5]; var B := l[i * 5 + 1]; var C := l[i * 5 + 2]; var k := l[i * 5 + 3]; var c := Vector4(0.0, 0.03, 0.015, 1.0); _hp.push_back(Vector4(A.dot(c), B.dot(c), C.dot(c), 1.0)); _hr.push_back(0.155 * Vector3(A.x, B.x, C.x).length()); var bs: Array = []; _ha.push_back([A, B, C, l[i * 5 + 4]])
		for j in 4:
			var w := fposmod(k[j], 1.0) * 64.0 / 60.0
			if w > 0.01: bs.push_back([int(k[j]) * 3, w])
		_hb.push_back(bs)
## head i as it is drawn just now, where his bones have it and turned to you as its shader turns it (FOLK_SHADER's own sums; till
## (1.107.0) a shot was measured against a ball of twice its width, and in the crowd of them on his skull a third of the shots at one
## took its neighbour): from the head's own measures to his
func skull(i: int) -> Transform3D:
	if _sk.has(i): return _sk[i]
	var q: Array = _ha[i]; var A: Vector4 = q[0]; var B: Vector4 = q[1]; var C: Vector4 = q[2]; var id: Vector4 = q[3]; var m := rig.rows; var r0 := Vector4.ZERO; var r1 := Vector4.ZERO; var r2 := Vector4.ZERO
	for w: Array in _hb[i]: var b: int = w[0]; var k: float = w[1]; r0 += m[b] * k; r1 += m[b + 1] * k; r2 += m[b + 2] * k
	var ax: Array[Vector3] = []
	for j in 4: var v := Vector4(A[j], B[j], C[j], 1.0 if j == 3 else 0.0); ax.push_back(Vector3(r0.dot(v), r1.dot(v), r2.dot(v)))
	var d := rig.you - ax[3]; var ls := 1.0 / ax[0].length_squared(); d = Vector3(d.dot(ax[0]), d.dot(ax[1]), d.dot(ax[2])) * ls; var ph := id.z * 6.2832; var ro := rig.roar * rig.roar_k
	var yaw := atan2(d.x, d.z); var see := body.heed * smoothstep(2.0, 1.1, absf(yaw)) * (0.55 if id.w > 0.5 else 1.0)
	var ty := (see * clampf(yaw, -0.62, 0.62) + 0.07 * sin(rig.clock * 0.9 + ph * 2.0)) * (1.0 - 0.5 * ro) + ro * 0.13 * sin(rig.clock * (11.0 + 5.0 * id.z) + ph)
	var tx := (see * clampf(-atan2(d.y, Vector2(d.x, d.z).length()), -0.42, 0.42) + 0.06 * sin(rig.clock * 0.7 + ph)) * (1.0 - 0.6 * ro) - ro * (0.30 + 0.09 * sin(rig.clock * (13.0 + 4.0 * id.z) + ph * 3.0))
	var S := Basis(Vector3.UP, ty) * Basis(Vector3.RIGHT, tx) * Basis.from_scale(Vector3.ONE * maxf(0.05, 1.0 - float(body.gone.h[i]))); var T := Transform3D(Basis(ax[0], ax[1], ax[2]), ax[3]) * Transform3D(S, NECK - S * NECK); _sk[i] = T; return T
## how far along a ray (his metres) head i is met, so much larger than it is drawn all round (its own metres), and how near its middle
## the ray goes by (1: its edge); the first is INF where it is not met
func _by_skull(i: int, o: Vector3, d: Vector3, more: float) -> Vector2:
	var inv := skull(i).affine_inverse(); var k: Array = SKULL[int((_ha[i][3] as Vector4).x + 0.5)]; var r: Vector3 = (k[1] as Vector3) * 1.06 + Vector3.ONE * more; var p := (inv * o - (k[0] as Vector3)) / r; var v := (inv.basis * d) / r
	var a := v.dot(v); var b := p.dot(v); var by := p.dot(p) - b * b / a; return Vector2((-b - sqrt((1.0 - by) * a)) / a if by < 1.0 else INF, sqrt(maxf(0.0, by)))
func _rods() -> void:
	if _rn == n: return
	_rn = n
	for i in ColossusRig.BODY.size(): var b: Array = ColossusRig.BODY[i]; ra[i] = rig.spot(b[0], b[1]); rb[i] = rig.spot(b[2], b[3])
func _heads() -> void:
	if _hn == n: return
	_hn = n; _sk.clear(); var m := rig.rows
	for i in _hp.size():
		var p := _hp[i]; var o := Vector3.ZERO
		for q: Array in _hb[i]: var b: int = q[0]; o += Vector3(m[b].dot(p), m[b + 1].dot(p), m[b + 2].dot(p)) * float(q[1])
		hc[i] = o
func head_at(i: int) -> Vector3: _heads(); return rig.world_of(skull(i) * (SKULL[int((_ha[i][3] as Vector4).x + 0.5)][0] as Vector3))
func sore_at(i: int) -> Vector3: return rig.spot(SORE_ON[i], ColossusBones.SORES[i][1])
func open_mouth() -> bool: return rig.V[12] > 1.12 and mode != "heap"
func _own_way(d: Vector3) -> Vector3: var c := cos(rig.yaw); var s := sin(rig.yaw); return Vector3(d.x * c - d.z * s, d.y, d.x * s + d.z * c)
## the first of him a ray (d a unit vector) meets before most: {} if none; else what Enemies.raycast hands on, and what it was
func ray(o: Vector3, d: Vector3, most: float) -> Dictionary:
	var oo := rig.own_of(o); var dd := _own_way(d); var mid := (rig.P[ColossusBones.B_CHEST] + rig.P[ColossusBones.B_HIPS]) * 0.5; var w := mid - oo; var al := w.dot(dd); var lim := most / rig.size
	if al < -9.5 or al - 9.5 > lim or w.length_squared() - al * al > 92.0: return {}
	_rods(); var best := INF; var bi := -1
	for i in ra.size():
		var h := Enemies.ray_capsule(oo, dd, ra[i], rb[i], float(ColossusRig.BODY[i][4]))
		if h > 0.0 and h < best: best = h; bi = i
	# (his heads: the first of them the ray goes into as they are drawn; if into none, the one it goes by the nearest, within a hand's breadth)
	_heads(); var near := best + 0.6; var hit := -1; var ht := INF; var by_ := -1; var bq := 1.0; var bt := INF
	for i in hc.size():
		if hh[i] <= 0.0: continue
		var v := hc[i] - oo; var a := v.dot(dd); var r := _hr[i] * 1.8
		if a < 0.0 or a - r > near or a - r > ht or v.length_squared() - a * a > r * r: continue
		var w1 := _by_skull(i, oo, dd, 0.0)
		if w1.x < ht and w1.x > 0.0 and w1.x < near: ht = w1.x; hit = i
		elif hit < 0:
			var w2 := _by_skull(i, oo, dd, 0.045)
			if w2.y < bq and w2.x < near and w2.x > 0.0: bq = w2.y; bt = w2.x; by_ = i
	var seen := hit
	if hit < 0 and by_ >= 0: hit = by_; ht = bt
	# (what glows in him, and his open mouth: where they show, whatever head is by them)
	for i in ColossusBones.SORES.size():
		var S: Array = ColossusBones.SORES[i]; var v := sore_at(i) - oo; var a := v.dot(dd); var r: float = float(S[3]) * 1.08
		if a > 0.0 and a < near + 0.5 and v.length_squared() - a * a < r * r and dd.dot(rig.G[SORE_ON[i]] * (S[2] as Vector3)) < 0.1: var at := minf(a, best); return _met(at, 1.0, true, "sore", i, 0.0, seen) if at < lim else {}
	if open_mouth():
		var v := rig.spot(ColossusBones.B_HEAD, ColossusRig.MOUTH) - oo; var a := v.dot(dd)
		if a > 0.0 and a < near + 1.0 and v.length_squared() - a * a < 0.78 and dd.dot(rig.G[ColossusBones.B_HEAD] * Vector3(0, -0.2, 1.0)) < -0.2: var at := minf(a, best); return _met(at, 1.0, true, "mouth", 0, 3.0, seen) if at < lim else {}
	if hit >= 0 and ht < lim: return _met(ht, 1.0, false, "head", hit, 0.0, hit)
	if bi < 0 or best > lim: return {}
	return _met(best, float(ColossusRig.BODY[bi][5]), false, str(ColossusRig.BODY[bi][6]), bi, 0.0)
func _met(at: float, mult: float, weak: bool, kind: String, i: int, head_x: float, skull_ := -1) -> Dictionary: return {"t": at * rig.size, "mult": mult, "weak": weak, "kind": kind, "i": i, "head_x": head_x, "skull": skull_, "o": Vector3.ZERO, "r": 0.3}   # (skull: the one of the 200 it goes through, on what is soft too)
## how far a point is from his flesh (metres), and the nearest spot of it
func near(p: Vector3) -> Array:
	_rods(); var q := rig.own_of(p); var bd := INF; var at := Vector3.ZERO
	for i in ra.size():
		var a := ra[i]; var ab := rb[i] - a; var c := a + ab * clampf((q - a).dot(ab) / maxf(ab.length_squared(), 1e-6), 0.0, 1.0); var r: float = ColossusRig.BODY[i][4]; var d := q.distance_to(c) - r
		if d < bd: bd = d; at = c + (q - c).normalized() * r
	return [bd * rig.size, rig.world_of(at)]
## where another's aim goes for (응애's, a lock's)
func mark() -> Vector3: return rig.world_of(rig.P[ColossusBones.B_CHEST] + Vector3(0, 0.4, 0))
func eyes() -> Vector3: return rig.world_of(rig.P[ColossusBones.B_HEAD] + Vector3(0, 0.6, 0))
## for the aim's help (Enemies.assist): his parts where his bones have them, in the frame part_centre turns by his yaw alone
func parts() -> void:
	_rods(); var k := ra.size()
	for i in k: e.parts[i].o = (ra[i] + rb[i]) * 0.5
	for i in ColossusBones.SORES.size(): e.parts[k + i].o = sore_at(i)
	var m: Dictionary = e.parts.back(); m.off = not open_mouth(); m.o = rig.spot(ColossusBones.B_HEAD, ColossusRig.MOUTH)

# ---------------- hurt ----------------
func hurt(dmg: float, at: Vector3, dir: Vector3, weak: bool, quiet: bool) -> bool:
	var part: Dictionary = e.hit_part if e.hit_at == Engine.get_process_frames() else {}; e.hit_part = {}
	if mode == "dead": return false
	if mode == "heap": _wake()
	if mode == "rise": dmg *= RISING   # (still one lump of them)
	var kind: String = part.get("kind", ""); var soft := kind == "sore" or kind == "mouth"; var flesh := 1.0
	if quiet: kind = ""
	elif int(part.get("skull", -1)) >= 0: _shot_off(int(part.skull), dmg, dir)
	if en.blast and kind == "" and not quiet and not _in_blast: _burst_near(at, 1.35, dmg * 0.4, dir)
	if rig.act == "stagger" and soft: flesh = 1.15
	e.hp -= dmg * flesh
	if en.yours:
		HpBar.mark(e.bar, e.max_hp); en.struck = e
	if not quiet:
		var k := clampf(dmg / 420.0, 0.02, 1.2); rig.jolt(dir, k, 1.0 if kind in ["head", "mouth", "neck"] else 0.2)
		if soft or dmg > 250.0: body.flash = 0.07
		if fx:
			ZombieArt.gore(fx, R, at, dir, clampf(dmg / 40.0, 0.7, 2.2), weak, 1, dmg > 250.0)
			if soft: fx.sparks(at, 9, [1.0, 0.36, 0.12], 4.0)
			else: fx.sparks(at, 3, [1.0, 0.68, 0.28], 2.5)
		if soft and _hurt_snd <= 0.0: _hurt_snd = R.randf_range(1.6, 2.8); Snd.play("cl_hurt", 0.8, rig.mouth(), true)
	if soft: poise += dmg
	if rig.act == "eat" and not hand.is_empty() and rig.act_t > 1.12 and rig.act_t < 3.4:
		var side := "R" if not rig.flip else "L"
		if kind == "mouth" or ((kind == "hand" or kind == "arm") and int(part.get("i", 0)) in ([9, 10, 11] if side == "R" else [6, 7, 8])) or (en.blast and at.distance_to(rig.palm(1 if side == "R" else 0)) < 3.4): choke += dmg
		if choke >= CHOKE * _more() and not led: _drop_them(); _stagger("먹던 좀비를 떨어뜨렸습니다")
	if led: e.hp = maxf(e.hp, 1.0); e.alert = true; return false   # (his phases, his falls and his end by the host's word)
	if e.hp <= 0.0: _die(dir); return true
	while phase < 2 and e.hp <= e.max_hp * float(LINES[phase + 1]): _phase()
	if poise >= need(): _stagger("무릎을 꿇었습니다 · 벌린 입을 쏘세요")
	if not e.alert: e.alert = true
	return false
## a round in one of the 200 heads, of whatever gun: it bursts as a zombie's does and is gone (1.107.0, C-ㅂ-14, the owner's: "보스좀비의
## 몸에 작은 좀비들의 머리 맞추면 머리 터지면서 머리 사라지게 만들어"; till then the smaller guns needed two or three in the same one). What
## its loss costs him goes by how hard the round was
func _shot_off(i: int, dmg: float, dir: Vector3) -> bool: return hh[i] > 0.0 and _pop(i, dir, minf(1.0, dmg * 2.2 / HEAD_HP))
## a blast about one of them: enough of it, and it bursts
func _head(i: int, dmg: float, dir: Vector3, pay := 1.0) -> bool:
	if i < 0 or hh[i] <= 0.0: return false
	hh[i] -= dmg
	if hh[i] > 0.0: return false
	return _pop(i, dir, pay)
func _pop(i: int, dir: Vector3, pay := 1.0) -> bool:
	if not body.lose("h", i): return false
	hh[i] = 0.0; left -= 1; rig.roar_k = float(left) / ColossusArt.HEADS; e.hp = maxf(minf(e.hp, 1.0), e.hp - HEAD_PAY * pay * _more()); var at := head_at(i); var f := Engine.get_process_frames()
	if f != _pop_f: _pop_f = f; _pops = 0
	_pops += 1
	var way := (rig.world_of(skull(i) * (Vector3(0, 0.5, 0.9) + (SKULL[int((_ha[i][3] as Vector4).x + 0.5)][0] as Vector3))) - at).normalized() - dir * 0.3   # (out the way it looked, off his body: the way the shot goes there is only more of him, and what flew that way was not seen)
	if fx != null and _pops <= 3:
		var sc := _hr[i] / 0.155 * rig.size * 0.92; fx.heads_ready().burst(at + way * 0.2, Basis(Vector3.UP, rig.yaw + R.randf_range(-0.6, 0.6)), sc, way, HeadPop.ASHEN, R, fx, _cam.origin, HeadPop.ASHEN_SCRAP)
		for k in 5: fx.gore(at + way * 0.45 + Vector3(R.randf_range(-0.2, 0.2), R.randf_range(-0.15, 0.25), R.randf_range(-0.2, 0.2)), way * R.randf_range(0.6, 2.4), R.randf_range(0.35, 0.6), 0.5, R.randf_range(1.1, 1.6), Color(0.47, 0.022, 0.014, 0.55), 0.5, 3.0)   # (he is dark, and seldom nearer than ten metres: a redder cloud of it than one zombie's)
	elif fx != null: ZombieArt.gore(fx, R, at, dir, 1.4, true, 2, false)
	if _pops <= 4: Snd.play("zombie_pop", 1.0, at, true)
	bleeds.push_back([int((_hb[i] as Array)[0][0]) / 3, Vector3(_hp[i].x, _hp[i].y, _hp[i].z), 1.1, 0.0])
	if bleeds.size() > 8: bleeds.pop_front()
	return true
func _burst_near(at: Vector3, r: float, dmg: float, dir: Vector3) -> int:
	_heads(); var q := rig.own_of(at); var rr := r / rig.size; var c := 0
	for i in hc.size():
		if hh[i] <= 0.0: continue
		var d := hc[i].distance_to(q)
		if d < rr and _head(i, dmg * (1.15 - 0.6 * d / rr), dir if dir != Vector3.ZERO else (hc[i] - q).normalized(), 0.3): c += 1
	return c
## a blast by him: by how near his flesh it was, and every head of his in its reach takes its own (Enemies._splash)
func blast(c: Vector3, radius: float, dmg: float, direct: bool, mine: bool) -> void:
	if not e.alive: return
	var q := near(c); var d := maxf(0.0, float(q[0])); var at: Vector3 = q[1]; var way := (at - c).normalized() if d > 0.05 else (mark() - c).normalized()
	if d > radius: return
	if d > 0.4 and not Phys.line_of_sight(c, at): return
	_burst_near(c, radius * 0.5 + 0.3, dmg * 0.3, way)
	if direct or not e.alive: return
	var was := en.yours; en.yours = mine; _in_blast = true; en.damage(e, dmg * (0.35 + 0.65 * (1.0 - d / radius)), at, way, false); _in_blast = false; en.yours = was

func need() -> float: return POISE * (1.0 + POISE_UP * falls) * _more()   # (so much into his sores and he goes down)
func heal(x: float) -> float:
	if led: mend += x; mend_t = 1.8; return x   # (shown; how he stands is told)
	var was := e.hp; e.hp = clampf(e.hp + x, 0.0, e.max_hp * float(LINES[phase])); var got := e.hp - was; healed += got; mend += got; mend_t = 1.8; return got
## (some of his lost heads grow again: those he has eaten have become part of him)
func grow(k: int) -> int:
	var c := 0; var i := R.randi() % ColossusArt.HEADS
	for j in ColossusArt.HEADS:
		if c >= k: break
		var q := (i + j * 7) % ColossusArt.HEADS
		if body.gone.h[q] >= 1.0 and body.regrow("h", q): hh[q] = HEAD_HP; left += 1; c += 1
	rig.roar_k = float(left) / ColossusArt.HEADS; return c

# ---------------- his phases, his falls ----------------
func _phase() -> void:
	_say(["phase", phase]); phase += 1; next = "roar"; hungry = 0.0; cd.roar = 0.0; cd.eat = minf(cd.eat, 9.0); wait = minf(wait, 0.3)
	if game != null: game.say_banner(NAME + (" · 굶주림" if phase == 1 else " · 광란"), "제 몸의 좀비를 뜯어 던지고, 더 자주 잡아먹습니다" if phase == 1 else "훨씬 빨라집니다 · 무리가 더 몰려옵니다", 2.8)
	if game != null and game.guns != null: game.guns.supply(SUPPLY); Snd.play("pickup_ammo", 1.0, null, true); game.say_feed("탄약 보급 · 모든 총의 예비탄 1/3")   # (as 2-1's: so that your guns last as long as he does)
func _stagger(why := "", side := -1) -> void:
	poise = 0.0; choke = 0.0
	if led and side < 0: return
	if rig.act in ["rise", "die", "stagger"]: return
	if side < 0: side = 1 if R.randf() < 0.5 else 0
	_say(["stagger", why, side]); falls += 1; hungry = 0.0; _let_go(); _drop_them(); _end_roar(); en.animals.unwarn(); rig.play("stagger", side == 1, 1.0, 0.2); last_act = "stagger"; go = Vector3.ZERO; wait = 0.8; Snd.play("cl_hurt", 1.0, rig.mouth(), true)
	if why != "" and game != null: game.say_feed("거인이 " + why)
func _die(dir: Vector3) -> void:
	_say(["die", dir]); mode = "dead"; e.hp = 0.0; _let_go(); _drop_them(); _end_roar(); en.animals.unwarn(); rig.play("die", dir.dot(Basis(Vector3.UP, rig.yaw).x) < 0.0, 1.0, 0.25); go = Vector3.ZERO; Snd.play("cl_death", 1.0, rig.mouth(), true); t = 0.0
	if player != null: player.slow_mul = 1.0
	en.kill(e, false, dir)
	for d in herd: d.t = R.randf_range(0.15, 1.5)
## after his last: down on his face, and he stays there (Enemies.update_dying)
func fall(dt: float) -> void:
	var t0 := rig.act_t; rig.step(dt, _eye()); var t1 := rig.act_t
	if _at(t0, t1, 2.25): _shake(0.5, 40.0); Snd.play("cl_step", 1.0, rig.pos, true); _dust_round(rig.pos, 3.4, 14)
	if _at(t0, t1, 4.25):
		var f := rig.world_of(Vector3(0, 0, 6.0)); _shake(1.0, 60.0); Snd.play("cl_fall", 1.0, f, true); _ring(rig.world_of(Vector3(0, 0, 4.0)), 11.0, 0.0); _dust_round(f, 5.5, 26)
		if ruins != null: ruins.break_at(f, 4.0, Basis(Vector3.UP, rig.yaw).z); ruins.strike(Vector3(0.3, 0.4, -1.0).normalized(), 1.0, true)
	body.heed = maxf(0.0, body.heed - dt * 0.6); body.heat = maxf(0.12, body.heat - dt * 0.14)
	if rig.act_t > 6.0: rig.clock -= dt * minf(1.0, (rig.act_t - 6.0) * 0.4)   # (what is on him moves slower and slower, and is still)
	_keep_you_out(); _show(dt)

# ---------------- each frame ----------------
## while a cut scene looks on from xf (the way in; his name over his first roar): he goes on with what he is at, and nobody is hurt
## by it. Where to look: at the middle of him
var watched := false
func scene(dt: float, xf: Transform3D) -> Vector3:
	n += 1; age += dt; _cam = xf; watched = true; var a := rig.act; var t0 := rig.act_t; rig.step(dt, xf.origin)
	if mode != "heap" and a in ["roar", "rise"]: _during(a, t0, rig.act_t if rig.act == a else 1e9, dt)
	if rig.act == "" and a != "" and mode != "heap": _over(a)
	if mode == "fight": _flock(dt)
	_show(dt); _murmur(dt); watched = false
	if boom != null: boom.step(dt)
	return Vector3(rig.pos.x, lerpf(rig.pos.y, mark().y, 0.72), rig.pos.z)
## where his name is best seen from: low in the street before him, a little to the side of the way he faces, nearest to where you are
func card_view(eye: Vector3) -> Vector3:
	var best := eye; var bk := 1e9; var y := rig.yaw
	for r: float in [14.0, 12.0, 17.5]:
		for a: float in [0.42, -0.42, 0.2, -0.2, 0.75, -0.75, 1.1, -1.1]:
			var p := rig.pos + Vector3(sin(y + a) * r, 0.0, cos(y + a) * r); p.y = Phys.ground_at(p.x, 1.0, p.z, 0.4) + 1.15; var k := p.distance_to(eye) + absf(a) * 9.0 + absf(r - 14.0) * 3.0
			if k < bk and Phys.collide_at(p.x, p.y - 0.4, p.z, 0.45, 0.9) == null and Phys.line_of_sight(p, mark()) and Phys.line_of_sight(p, rig.world_of(Vector3(0, 3.0, 0))): bk = k; best = p
	return best
func _murmur(_dt: float) -> void: Snd.hum(2, "cl_murmur", (0.9 if mode != "heap" else 0.6) * Snd.place(mark()).x * (0.35 + 0.65 * float(left) / ColossusArt.HEADS), mark(), 1.0)   # (what is left of them on him)
## what stage 2's music is told of it, five times a second (main._village_music): asleep, no more than that something is there; up,
## the dead near you and he himself (three of them, at least), and the worst of it from his second phase on, while he roars, and with him over you
func near_you() -> Dictionary:
	if player == null or mode == "dead": return {"close": 0, "dist": INF, "worst": false}
	var d := maxf(0.0, Vector2(player.pos.x - rig.pos.x, player.pos.z - rig.pos.z).length() - 4.0)
	if mode == "heap": return {"close": 0, "dist": d, "worst": false}
	var c := 3; var least := d
	for q in herd:
		if not q.e.alive or q.held(): continue
		var r := Vector2(player.pos.x - q.e.pos.x, player.pos.z - q.e.pos.z).length(); least = minf(least, r)
		if r < 12.0: c += 1
	return {"close": c, "dist": least, "worst": phase >= 1 or rig.act == "roar" or d < 6.0}
func _eye() -> Vector3: return player.pos + Vector3(0, player.eye, 0) if player != null else Vector3(0, 1.6, 40)
func _look() -> Vector3: return _you() + Vector3(0, _prey().eye, 0) if player != null else _eye()   # (where his head turns)
static func _at(t0: float, t1: float, x: float) -> bool: return t0 < x and x <= t1
func _show(dt: float) -> void:
	body.dist = maxf(0.0, _cam.origin.distance_to(mark()) - 4.0) if n > 0 else 20.0; body.casts = e.casts != 0; body.sync(dt); e.pos = rig.pos; e.yaw = rig.yaw
	if ruins != null: ruins.giant = Vector4(rig.pos.x, rig.pos.z, 3.3 * rig.size, 12.0 * rig.size)
func tick(dt: float) -> void:
	n += 1; age += dt; _spare -= dt; _theirs -= dt; _cam = en._cam_xf()
	if mode != "dead": _him(dt)
	_flock(dt); _rings(dt); _flights(dt); _bleed(dt); _hurt_snd -= dt
	if boom != null: boom.step(dt)
	mend_t = maxf(0.0, mend_t - dt)
	if mend_t <= 0.0: mend = 0.0
	if e.alive and e.g.visible: parts()

func _him(dt: float) -> void:
	t += dt
	if e.hold_t > 0.0: e.hold_t = maxf(0.0, e.hold_t - dt); rig.step(dt * 0.12, _look()); _show(dt); return   # (a coin's burst: held where he is)
	if _hid(e) and rig.act == "" and not led:
		if en.crew == null: en.wind.tries(e, dt)
		else: en.crew.tries(e, dt)   # (협동: whichever of us it is, and told: CrewGiant)
	if mode == "heap":
		rig.step(dt, _look())
		if e.alert or t > float(WAKE[1]) or (t > 0.6 and player != null and _to_you().length() < float(WAKE[0])): _wake()
	else:
		for k: String in cd: cd[k] = float(cd[k]) - dt
		poise = maxf(0.0, poise - POISE_OFF * _more() * dt)
		var a := rig.act; var t0 := rig.act_t
		if a == "" or a == "charge": _go(dt)
		else: go = go.move_toward(Vector3.ZERO, dt * 9.0); _shift(go * dt)
		rig.step(dt, _look())
		if a != "": _during(a, t0, rig.act_t if rig.act == a else 1e9, dt)
		if rig.act == "" and a != "": _over(a)
	if led and to_pos.is_finite(): _drawn(dt)
	_keep_you_out(); _show(dt)
	e.bar.visible = false; e.bar.position = rig.world_of(rig.P[ColossusBones.B_HEAD] + Vector3(0, 2.7, 0)); e.bar.set_frac(e.hp / e.max_hp)   # (none over his head, sixteen metres up: the box at the top of the screen has it)
	_mur -= dt
	if _mur <= 0.0: _mur = R.randf_range(2.2, 4.5); if rig.act != "roar": Snd.play("moan", 0.5, rig.world_of(Vector3(R.randf_range(-2.0, 2.0), R.randf_range(3.0, 9.0), 1.0)), true)
	_murmur(dt)
func _wake(told_ := false) -> void:
	if mode != "heap" or (led and not told_): return
	_say(["wake"]); mode = "rise"; e.alert = true; e.awake = true; t = 0.0; rig.haste = 1.0; Snd.play("cl_wake", 1.0, mark(), true); _shake(0.3, 60.0); next = "roar"; wait = 0.0; cd.roar = 0.0

## whatever he is at is over
func _over(a: String) -> void:
	last_act = a; wait = R.randf_range(REST[phase][0], REST[phase][1]) + (float(BREATH[phase]) if had_you else 0.0); had_you = false; rig.reach = Vector3.ZERO   # (a blow that had you: a breath more, to get up and away in)
	match a:
		"rise": mode = "fight"; wait = 0.0
		"roar":   # (the roar has you behind something: he comes for it)
			_end_roar(); wait = 0.15; next = "rush"
			if not told.has("roar"): told["roar"] = true; if game != null: game.say_hint("온몸의 좀비가 함께 울부짖습니다 · 다음에는 벽이나 차 바로 뒤로 숨으세요", 3.6)
		"eat":
			_drop_them()
			if next == "": wait = 0.9
		"throw", "tear":
			_let_go(); en.animals.unwarn()
			if R.randf() < float(RUSH[phase]): next = "rush"; wait = 0.2

# ---- where he goes ----
func _shift(d: Vector3) -> bool:
	var p := rig.pos + Vector3(d.x, 0, d.z)
	if ruins == null or ruins.free_for_him(p) or not ruins.free_for_him(rig.pos): rig.pos = p; return true
	for q: Vector3 in [rig.pos + Vector3(d.x, 0, 0), rig.pos + Vector3(0, 0, d.z)]:
		if ruins.free_for_him(q): rig.pos = q; return true
	return false
func _turn(want: float, rate: float, dt: float) -> float: var d := wrapf(want - rig.yaw, -PI, PI); rig.yaw = wrapf(rig.yaw + clampf(d, -rate * dt, rate * dt), -PI, PI); return absf(d)
## where he takes you to be (1.107.0): where you are; while he cannot see you (바람걸음, WindWalk) the place he looks for you at now, and
## he keeps at that till the blow he is at is over. Where he goes and what he aims at go by it, what meets a body by where you are
func _you() -> Vector3: return _whose(e)
## whom one of them goes for stands there (협동: a friend, or you; unseen, where he takes him or you to be). And whether he cannot see that one
func _whose(f: Enemies.Foe) -> Vector3: return en.crew.sought(f) if en.crew != null else en.sought(f)
func _hid(f: Enemies.Foe) -> bool: return en.crew.hid(f.whom) if en.crew != null else en.unseen()
## as the host has him: his place and his way drawn over to it
func _drawn(dt: float) -> void:
	to_pos += to_go * dt; var d := to_pos - rig.pos; d.y = 0.0; var k := 1.0 - exp(-dt * 5.0)
	if d.length() > 6.0: rig.pos += d
	else: rig.pos += d * k
	rig.yaw = lerp_angle(rig.yaw, to_yaw, k * 0.8)
func _to_you() -> Vector3: var p := _you(); return Vector3(p.x - rig.pos.x, 0, p.z - rig.pos.z)
var _way := Vector3.ZERO; var _way_t := 0.0
func _go(dt: float) -> void:
	if player == null: return
	var to := _to_you(); var d := to.length(); var u := _you(); var y := rig.own_of(u)
	if rig.act == "charge": _charge(dt); return
	if led: go = go.lerp(to_go, 1.0 - exp(-dt * 6.0)); _shift(go * dt); return
	if hungry > 0.0: _to_meal(dt); return
	wait -= dt
	if mode == "fight" and wait <= 0.0 and _choose(d, y): return
	var sp: float = PACE[phase] * lerpf(1.0, JOG, smoothstep(13.0, 19.0, d)) * lerpf(1.0, HURRY, smoothstep(40.0, 60.0, d)); var stop := 7.4 if u.y < 3.0 else 8.6; var want := Vector3.ZERO
	if d > stop and (wait <= 0.4 or d > 13.0):
		_way_t -= dt
		if _way_t <= 0.0 or Vector2(_way.x - rig.pos.x, _way.z - rig.pos.z).length() < 0.8: _way_t = 0.2; _way = ruins.way(rig.pos, u) if ruins != null else u   # (looked for five times a second: in a city this wide it is not for every frame)
		var w := _way; var v := Vector3(w.x - rig.pos.x, 0, w.z - rig.pos.z)
		if v.length() > 0.7: want = v.normalized() * sp * clampf((d - stop) / 3.0 + 0.35, 0.0, 1.0)
	elif d < 3.4 and wait > 0.2: want = -to.normalized() * 2.2 if d > 0.1 else Vector3.ZERO   # (you are between his feet: back, to have you before him)
	go = go.lerp(want, 1.0 - exp(-dt * 2.2)); _shift(go * dt)
	var face := atan2(to.x, to.z)
	if want.length() > 1.5 and d > 16.0: face = atan2(want.x, want.z)
	_turn(face, 1.15 + 0.25 * phase, dt)

# ---- what he does next ----
func _can(k: String) -> bool: return float(cd[k]) <= 0.0
func _choose(d: float, y: Vector3) -> bool:
	var ang := absf(atan2(y.x, y.z)); var up := _you().y - rig.pos.y; var w := {}
	if next != "":
		var a := next; next = ""
		if a == "roar" and d < 60.0: _begin("roar"); return true
		if a == "rush" and d > float(RUSH_FROM[0]) and d < float(RUSH_FROM[1]) and up < 2.5 and ruins != null and ruins.straight(rig.pos, rig.pos + _to_you() * 0.7): _begin("charge"); return true
	if _can("roar") and d < ROAR_R - 4.0: w["roar"] = 5.0
	if _can("eat") and e.hp < e.max_hp * float(LINES[phase]) * EAT_UNDER and _around() >= 2 and _pick_meal(): w["hunger"] = 9.0
	if d < float(FROM.stomp[1]) and up < 2.5 and _can("stomp"): w["stomp"] = 4.0
	var in_ := ruins != null and ruins.indoors(_you())   # (in a building: from outside it his fists come down in the very middle of it, and he knows a car does not)
	if d > float(FROM.slam[0]) and d < (INDOORS if in_ else float(FROM.slam[1])) and ang < 1.05: w["slam"] = 3.0; w["punch"] = 3.0
	if d > float(FROM.sweep[0]) and d < float(FROM.sweep[1]) and ang < 1.35 and up < 2.2: w["sweep"] = 2.3
	if d > float(FROM.throw[0]) and d < float(FROM.throw[1]) and _can("throw"): w["throw"] = 0.8 if in_ else 3.2
	if phase >= TEAR_FROM and d > float(FROM.tear[0]) and d < float(FROM.tear[1]) and _can("tear"): w["tear"] = 2.8
	if d > float(FROM.charge[0]) and d < float(FROM.charge[1]) and up < 2.5 and ang < 0.8 and _can("charge") and ruins != null and ruins.straight(rig.pos, rig.pos + _to_you() * 0.8): w["charge"] = 1.2 if phase == 0 else 3.0
	if w.has(last_act): w[last_act] = float(w[last_act]) * 0.3
	var sum := 0.0
	for k: String in w: sum += float(w[k])
	if sum <= 0.0: return false
	var x := R.randf() * sum
	for k: String in w:
		x -= float(w[k])
		if x <= 0.0: _begin(k); return true
	return false
## (협동) what the host's has begun: whatever he was still at here comes to its end first
func begun(k: String, side: bool, of: Array) -> void:
	var a := rig.act
	if a != "" and a != "rise":
		_during(a, rig.act_t, 1e9, 0.001)
		if rig.act == a: rig.act = ""
		_over(a)
	if mode == "rise": mode = "fight"
	_as = side; _of = of; next = ""
	if k == "again": rig.reach = Vector3.ZERO; rig.play("punch", side, FAST[phase] * 1.05, 0.34); last_act = "punch3"
	else: _begin(k)
func _dead_of(ids) -> Array[Dead]:
	var l: Array[Dead] = []
	for id: int in ids:
		var f: Enemies.Foe = en.crew.by.get(id)
		if f != null and f.alive and f.herd != null: l.push_back(f.herd)
	return l
func _begin(k: String) -> void:
	var y := rig.own_of(_you()) if player != null else Vector3(0, 0, 8); var f: float = FAST[phase]; rig.reach = Vector3.ZERO; struck_ = false; pal_had = false; tower_had = false; braced = false
	match k:
		"hunger": cd.eat = EAT_EVERY[phase]; hungry = 2.6; _call_them(); _say(["act", k, false, []]); return   # (he turns to where most of them are, and they run together there; then down goes his hand)
		"roar": cd.roar = ROAR_EVERY[phase]; rig.play("roar"); _roar_sum = 0.0; Snd.play("cl_inhale", 1.0, rig.mouth(), true); if told.has("roar") and game != null and player != null and in_the_open(player.pos): game.say_hint("숨을 들이마십니다 · 벽이나 차 바로 뒤로", 1.7)
		"eat": choke = 0.0; rig.play("eat", false, 1.0 + 0.05 * phase); meal = _of[0] if led else meal
		"stomp": cd.stomp = STOMP_EVERY; rig.play("stomp", _side(y.x > 0.0), f)
		"punch": rig.play("punch", _side(y.x < 0.0), f)
		"slam": rig.play("slam", false, f)
		"sweep": rig.play("sweep", _side(R.randf() < 0.5), f); arm0 = []
		"throw": cd.throw = R.randf_range(THROW_EVERY[phase][0], THROW_EVERY[phase][1]); _find_car(); rig.play("throw", false, 1.0 + 0.06 * phase)
		"tear": cd.tear = R.randf_range(TEAR_EVERY[phase][0], TEAR_EVERY[phase][1]); rig.play("tear", false, 1.0 + 0.05 * phase); _take_three()
		"charge": cd.charge = R.randf_range(CHARGE_EVERY[phase][0], CHARGE_EVERY[phase][1]); ran = 0.0; run_way = Vector3.ZERO; rig.play("charge"); Snd.play("cl_hurt", 0.9, rig.mouth(), true)
	_say(["act", k, rig.flip, [meal] if k == "eat" else [ruins.wrecks.find(held_car.thing)] if k == "throw" and held_car != null else hand.map(func(d: Dead) -> int: return d.e.nid) if k == "tear" else []])
	if rig.act != "roar" and rig.act != "eat" and game != null: _tell(k)
const TIPS := {"slam": "바닥을 내리치면 땅이 물결칩니다 · 뛰어넘으세요", "throw": "붉은 원에서 벗어나세요", "charge": "옆으로 비키세요 · 부딪히면 거인이 비틀거립니다", "stomp": "발밑에서 벗어나세요", "tear": "떨어진 좀비가 일어나 쫓아옵니다", "sweep": "팔이 닿지 않게 물러서거나 발밑으로"}
func _tell(k: String) -> void:
	if told.has(k) or not TIPS.has(k): return
	told[k] = true; game.say_hint(TIPS[k], 2.2)

## while he is at it: what happens at which moment of it (ColossusRig.HITS)
func _during(a: String, t0: float, t1: float, dt: float) -> void:
	var u := _you() if player != null else Vector3.ZERO; var y := rig.own_of(u) if player != null else Vector3(0, 0, 8); var up := clampf((u.y - 0.3) / rig.size, 0.0, 6.2) if u.y > 3.0 else 0.0; var yaw_to := atan2(_to_you().x, _to_you().z) if player != null else rig.yaw
	match a:
		"slam":
			if t1 < 1.0: _turn(yaw_to, 1.7, dt); _reach(Vector3(clampf(y.x, -2.2, 2.2), up, clampf(y.z - 5.7, -2.6, 2.5)), dt)
			if _at(t0, t1, 1.0): Snd.play("cl_swing", 1.0, rig.fist(0), true)
			if _at(t0, t1, 1.30): _land((rig.fist(0) + rig.fist(1)) * 0.5, SLAM, WAVE.slam[0], WAVE.slam[1], 1.0)
		"punch":
			var m := -1.0 if rig.flip else 1.0; var h := 1 if rig.flip else 0
			if t1 < 0.66: _turn(yaw_to, 2.0, dt); _reach(Vector3(clampf(y.x - m, -2.2, 2.2), up, clampf(y.z - 6.1, -2.8, 2.3)), dt)
			if _at(t0, t1, 0.62): Snd.play("cl_swing", 0.9, rig.fist(h), true)
			if _at(t0, t1, 0.86):
				_land(rig.fist(h), PUNCH, 0.0, 0.0, 0.72)
				if not led and _spare <= 0.0 and _theirs <= 0.0 and (phase > 0 or R.randf() < AGAIN) and last_act != "punch2" and _to_you().length() < 11.5: next = ""; last_act = "punch2"   # (the other after it, if you got out of the way of the first: one that has had you does not have you twice)
			if last_act == "punch2" and _at(t0, t1, 1.22): var f := not rig.flip; rig.reach = Vector3.ZERO; rig.play("punch", f, FAST[phase] * 1.05, 0.34); last_act = "punch3"; _say(["act", "again", f, []])
		"sweep": _sweep(t0, t1, dt, yaw_to)
		"stomp":
			if t1 < 0.55: _turn(yaw_to, 0.8, dt)
			if _at(t0, t1, 0.94): var s := 1 if not rig.flip else 0; _land(rig.world_of(rig.P[ColossusRig.LEG[s][3]]), STOMP, WAVE.stomp[0], WAVE.stomp[1], 0.8)
		"throw": _throw(t0, t1, dt, yaw_to)
		"tear": _tear(t0, t1, dt, yaw_to)
		"eat": _eat(t0, t1, dt)
		"roar": _roar(t0, t1, dt, yaw_to)
		"stagger":
			if _at(t0, t1, 1.10): _shake(0.45, 36.0); Snd.play("cl_step", 1.0, rig.pos, true); _dust_round(rig.world_of(Vector3(0, 0, 2.0)), 3.2, 12)
		"rise":
			if _at(t0, t1, 1.7) or _at(t0, t1, 2.7): _shake(0.3, 44.0); Snd.play("cl_step", 0.8, rig.pos, true); _dust_round(rig.pos, 3.0, 10)
func _reach(want: Vector3, dt: float) -> void: rig.reach = rig.reach.lerp(want, 1.0 - exp(-dt * 7.0))

# ---- blows ----
func _shake(k: float, far: float, at := Vector3.INF) -> void:
	if player == null: return
	var p := at if at.is_finite() else rig.pos; player.shake = maxf(player.shake, k * clampf(1.0 - player.pos.distance_to(p) / far, 0.0, 1.0))
func _dust_round(at: Vector3, r: float, c: int) -> void:
	if fx == null: return
	for i in c: var a := TAU * (i + R.randf() * 0.6) / c; var o := Vector3(cos(a), 0, sin(a)); fx.dust(at + o * r * R.randf_range(0.3, 0.7) + Vector3(0, 0.35, 0), o * R.randf_range(2.2, 5.0) + Vector3(0, R.randf_range(0.6, 2.2), 0), R.randf_range(1.3, 2.4), 1.1, R.randf_range(2.6, 4.4), Color(0.33, 0.325, 0.31, 0.4), R.randf() * TAU, -0.2, 2.4)
## (협동) one of the others has just been struck by him: not twice in one go
func struck_one(hard: bool) -> void:
	_theirs = 0.55; had_you = had_you or hard
	if last_act == "punch2": last_act = "punch"
## what a blow does to you; true if it did (from: where it came from; toss: how hard you are thrown)
func _hit_you(dmg: float, from: Vector3, toss: float, lift := 4.0, by := "") -> bool:
	if player == null or player.hp <= 0.0 or player.invuln > 0.0 or dmg <= 0.0 or _spare > 0.0 or player.slip(from): return false   # (slipped, 바람걸음: nothing of it, nor the throw)
	_spare = 0.55; had_you = had_you or dmg > 180.0; blow = by if by != "" else rig.act
	if led: en.crew.own.say(["had", dmg > 180.0], 0)   # (one blow at a time: his foot does not come down on you in the same moment as his shoulder)
	player.hurt(dmg, from, "body", true); var d := Vector3(player.pos.x - from.x, 0, player.pos.z - from.z); d = d.normalized() if d.length() > 0.05 else Vector3(0, 0, 1)
	if toss > 0.0 and player.rider.m == null: player.launch(d * toss + Vector3(0, lift, 0))
	return true
## ...and to 응애 by you: as any blast to it, less the farther off, nothing through a wall (MitePal.blast)
func _pal(at: Vector3, out: float, dmg: float, full: float) -> void:
	if en.pal != null: en.pal.blast(at + Vector3(0, 0.6, 0), out, dmg, full, 0.4)
	if en.tower != null: en.tower.blast(at + Vector3(0, 0.6, 0), out, dmg, full, 0.4)   # (and to your giant turret: what stage 6 finished as the dwarf left you)
## his arm or his shoulder against your giant turret, once a blow
func _tower_struck(dmg: float, near_: Vector3) -> void:
	var b := en.tower; tower_had = true; var d := Vector3(near_.x - b.pos.x, 0, near_.z - b.pos.z).normalized() * TurretArt.R * b.k
	b.hurt(dmg, b.pos + d + Vector3(0, clampf(near_.y - b.pos.y, 0.4, b.top() * 0.8), 0), rig.pos)
func _pal_struck(dmg: float) -> void: pal_had = true; en.pal.hurt(dmg, rig.pos)
func _land(at: Vector3, B: Array, ring: float, ring_dmg: float, big: float) -> void:
	var gy := Phys.ground_at(at.x, at.y + 0.4, at.z, 0.3); at.y = gy; var full: float = B[1]; var out: float = B[2]
	if player != null:
		var d := Vector2(player.pos.x - at.x, player.pos.z - at.z).length()
		if d < out and player.pos.y > gy - 1.2 and player.pos.y < gy + 2.8: _hit_you(float(B[0]) * (1.0 - 0.6 * clampf((d - full) / (out - full), 0.0, 1.0)), at, 8.0 * big, 5.0 * big)
	_pal(at, out, float(B[0]), full)
	for q: Dead in herd.duplicate():   # (the dead under it are no better off)
		if not q.held() and q.e.alive and Vector2(q.e.pos.x - at.x, q.e.pos.z - at.z).length() < full * 0.8: _crushed(q, (q.e.pos - at).normalized() + Vector3(0, 0.4, 0))
	if ruins != null:
		ruins.break_at(at, full * 0.75)
		if gy < 0.3: ruins.hole(at, 1.9 * big)
		if fx != null and ruins.indoors(at): fx.chunks(Vector3(at.x, 2.9, at.z), 12, 0.36, "stone"); _dust_round(Vector3(at.x, 2.3, at.z), 2.4, 8)   # (through what was over you)
	if ring > 0.0: _ring(at, ring, ring_dmg)
	_shake(0.75 * big, 42.0, at); _dust_round(at, 2.6 * big, int(18 * big)); Snd.play("cl_slam", big, at, true)
	if fx: fx.chunks(at + Vector3(0, 0.4, 0), int(8 * big), 0.3 * big, "stone")
## one of the dead under a blow of his, a foot or a car (협동: where the host's copy has it so)
func _crushed(q: Dead, way: Vector3) -> void: var was := en.fate; en.fate = true; en.damage(q.e, 999.0, q.e.pos + Vector3(0, 1.0, 0), way, false, true); en.fate = was
func _ring(at: Vector3, far: float, dmg: float) -> void:
	var mi := RuinsArt.wave(); root.add_child(mi); mi.position = at + Vector3(0, 0.02, 0); mi.set_layer_mask_value(MoonShadow.CASTER, false); rings.push_back([mi, at, 1.2, far, dmg, false]); _wave(rings.back())
func _wave(q: Array) -> void: var m: ShaderMaterial = (q[0] as MeshInstance3D).material_override; var k: float = q[2] / q[3]; m.set_shader_parameter("ring", q[2]); m.set_shader_parameter("amp", smoothstep(0.0, 0.12, k) * (1.0 - smoothstep(0.55, 1.0, k)) * 1.05)
func _rings(dt: float) -> void:
	for i in range(rings.size() - 1, -1, -1):
		var q: Array = rings[i]; var was: float = q[2]; q[2] = was + RING_V * dt; _wave(q); var c: Vector3 = q[1]
		if fx != null and R.randf() < dt * 46.0:   # (dust thrown up all along it)
			var fade := 1.0 - smoothstep(0.5, 1.0, float(q[2]) / float(q[3]))
			for j in 2: var a := R.randf() * TAU; var o := Vector3(sin(a), 0, cos(a)); fx.dust(c + o * (float(q[2]) + 0.4) + Vector3(0, 0.3, 0), o * 5.0 + Vector3(0, R.randf_range(0.8, 2.0), 0), R.randf_range(0.7, 1.2), 0.7, R.randf_range(1.5, 2.4), Color(0.36, 0.35, 0.33, 0.42 * fade), R.randf() * TAU, -0.2, 2.6)
		if player != null and not q[5] and float(q[4]) > 0.0:
			var d := Vector2(player.pos.x - c.x, player.pos.z - c.z).length()
			if d < float(q[2]) + 0.35 and d > was - 0.75 and d > 2.4:
				if player.pos.y > c.y - 0.6 and player.pos.y < c.y + 0.5 and (player.grounded or player.pos.y < c.y + 0.32): q[5] = true; _hit_you(float(q[4]) * (1.0 - 0.45 * d / float(q[3])), c, 4.0, 4.6, "ring")
		if float(q[2]) >= float(q[3]): (q[0] as Node).queue_free(); rings.remove_at(i)

func _sweep(t0: float, t1: float, dt: float, yaw_to: float) -> void:
	var h := 0 if rig.flip else 1
	if t1 < 0.98: _turn(yaw_to, 1.5, dt); _reach(Vector3(0, 0, clampf(_to_you().length() / rig.size - 6.4, -1.6, 1.6)), dt)
	if _at(t0, t1, 0.96): Snd.play("cl_swing", 1.0, rig.fist(h), true)
	if t1 < 1.0 or t0 > 1.44: return
	var el := rig.world_of(rig.P[ColossusRig.ARM[h][1]]); var fi := rig.fist(h); var now := [el.lerp(fi, 0.45), fi]
	if arm0.is_empty(): arm0 = now
	var way := (fi - (arm0[1] as Vector3)) / maxf(dt, 0.001)
	for k in 4:
		var a: Vector3 = (arm0[0] as Vector3).lerp(now[0], (k + 1) / 4.0); var b: Vector3 = (arm0[1] as Vector3).lerp(now[1], (k + 1) / 4.0); var ab := Vector2(b.x - a.x, b.z - a.z)
		if player != null and not struck_:
			var p := Vector2(player.pos.x - a.x, player.pos.z - a.z); var s := clampf(p.dot(ab) / maxf(ab.length_squared(), 0.01), 0.0, 1.0); var y := lerpf(a.y, b.y, s)
			if p.distance_to(ab * s) < 1.45 and player.pos.y < y + 0.7 and player.pos.y + 1.7 > y - 1.5: struck_ = true; _hit_you(SWEEP, player.pos - way.normalized() * 2.0, 11.0, 5.0)
		if en.pal != null and not pal_had:
			var p3 := Vector2(en.pal.pos.x - a.x, en.pal.pos.z - a.z); var s3 := clampf(p3.dot(ab) / maxf(ab.length_squared(), 0.01), 0.0, 1.0)
			if p3.distance_to(ab * s3) < 1.2: _pal_struck(SWEEP)
		if en.tower != null and not tower_had:
			var p4 := Vector2(en.tower.pos.x - a.x, en.tower.pos.z - a.z); var s4 := clampf(p4.dot(ab) / maxf(ab.length_squared(), 0.01), 0.0, 1.0)
			if p4.distance_to(ab * s4) < 0.8 + TurretArt.R * en.tower.k: _tower_struck(SWEEP, a.lerp(b, s4))
		for q: Dead in herd.duplicate():
			if q.held() or not q.e.alive: continue
			var p2 := Vector2(q.e.pos.x - a.x, q.e.pos.z - a.z); var s2 := clampf(p2.dot(ab) / maxf(ab.length_squared(), 0.01), 0.0, 1.0)
			if p2.distance_to(ab * s2) < 1.2: _fling(q, way.normalized() * R.randf_range(7.0, 11.0) + Vector3(0, R.randf_range(3.0, 6.0), 0))
		if ruins != null and k % 2 == 1: ruins.break_at(Vector3(b.x, 0.0, b.z), 0.9, way)
	if fx: fx.dust(Vector3(fi.x, 0.3, fi.z), way * 0.18 + Vector3(0, 1.0, 0), 1.4, 0.9, 2.6, Color(0.33, 0.325, 0.31, 0.36), R.randf() * TAU)
	arm0 = now

func _charge(dt: float) -> void:
	var s := rig.act_t
	if s < 0.75: _turn(atan2(_to_you().x, _to_you().z), 2.2, dt); go = go.move_toward(Vector3.ZERO, dt * 8.0); return
	if run_way == Vector3.ZERO: run_way = Basis(Vector3.UP, rig.yaw).z; aim = _you()
	var sp := float(CHARGE_V[phase]) * smoothstep(0.75, 1.25, s); var step := run_way * sp * dt; go = run_way * sp; ran += step.length()
	if player != null and not struck_ and player.pos.y < 3.0:
		var d := Vector3(player.pos.x - rig.pos.x, 0, player.pos.z - rig.pos.z); var f := d.dot(run_way)
		if f > -1.0 and f < 3.4 and (d - run_way * f).length() < 2.7: struck_ = true; _hit_you(CHARGE, rig.pos - run_way, 12.0, 7.0)
	if en.pal != null and not pal_had and Vector2(en.pal.pos.x - rig.pos.x, en.pal.pos.z - rig.pos.z).length() < 2.6: _pal_struck(CHARGE)
	if en.tower != null and not tower_had and en.tower.gap(rig.pos) < 2.2: _tower_struck(CHARGE, rig.pos + Vector3(0, 3.0, 0))
	for q: Dead in herd.duplicate():
		if q.held() or not q.e.alive: continue
		var d2 := q.e.pos - rig.pos; d2.y = 0.0
		if d2.length() < 2.4 and d2.dot(run_way) > 0.0: _fling(q, run_way * R.randf_range(5.0, 9.0) + Vector3(d2.x, R.randf_range(3.0, 6.0), d2.z))
	if ruins != null: ruins.break_at(rig.pos + run_way * 2.2, 1.6, run_way)
	var blocked := ruins != null and not ruins.free_for_him(rig.pos + run_way * 1.6)
	if blocked and s > 1.1: _shake(0.6, 40.0); _dust_round(rig.pos + run_way * 2.5, 3.2, 16); Snd.play("cl_slam", 0.9, rig.pos + run_way * 2.5, true); go = Vector3.ZERO; _stagger("부딪혀 비틀거립니다"); return
	_shift(step); var past := _to_you().dot(run_way) < -5.0
	if s > 3.4 or (past and ran > 9.0): rig.stop(0.7); last_act = "charge"; wait = 0.9 - 0.2 * phase; go = run_way * sp * 0.6

# ---- what he throws ----
func _find_car() -> void:
	held_car = null; aim = Vector3.ZERO; var bd := 1e9; var best: Ruins.Thing = null
	if ruins == null: return
	if led:
		if not _of.is_empty() and int(_of[0]) >= 0: held_car = {"thing": ruins.wrecks[int(_of[0])], "node": null, "kind": "car"}
		return
	for t_: Ruins.Thing in ruins.wrecks:
		if t_.gone: continue
		var o := rig.own_of(t_.at); var r := Vector2(o.x, o.z).length(); var a := absf(wrapf(atan2(o.x, o.z) + 0.53, -PI, PI))
		if r < 3.6 or r > 8.4 or a > 1.7: continue
		if a + absf(r - 5.7) * 0.2 < bd: bd = a + absf(r - 5.7) * 0.2; best = t_
	if best != null: held_car = {"thing": best, "node": null, "kind": "car"}
func _throw(t0: float, t1: float, dt: float, yaw_to: float) -> void:
	if t1 < 0.92:   # turned so that his right hand comes down on it
		if held_car != null: var g: Vector3 = (held_car.thing as Ruins.Thing).at; var o := rig.own_of(g); _turn(rig.yaw + wrapf(atan2(o.x, o.z) - atan2(-2.9, 4.9), -PI, PI), 2.6, dt); o = rig.own_of(g); _reach(Vector3(clampf(o.x + 2.9, -2.4, 2.4), 0.25, clampf(o.z - 4.9, -2.4, 2.6)), dt)
		else: _turn(yaw_to + 0.2, 1.4, dt)
	if _at(t0, t1, 0.92):
		var p := rig.palm(1)
		if held_car != null and Vector2(p.x - held_car.thing.at.x, p.z - held_car.thing.at.z).length() < 2.9 and not held_car.thing.gone: held_car.node = ruins.take(held_car.thing); Snd.play("cl_car", 0.9, p, true)
		else:   # a slab of the road, if no car is there
			var l := ruins.lump() if ruins != null else null; held_car = {"thing": null, "node": l, "kind": "lump"}
			if l != null: l.scale = Vector3.ONE * 1.15; l.global_position = p; ruins.hole(Vector3(p.x, 0.0, p.z), 1.5)
			Snd.play("cl_tear", 0.9, p, true); _shake(0.25, 26.0, p)
		_dust_round(Vector3(p.x, 0, p.z), 1.8, 9)
		if held_car.node != null: car_xf = Transform3D(rig.hand(1), p).affine_inverse() * (held_car.node as Node3D).global_transform
	if held_car == null or held_car.node == null: return
	var nd: Node3D = held_car.node
	if t1 < 2.02:
		var h := Transform3D(rig.hand(1), rig.palm(1)); var k := smoothstep(0.92, 1.4, t1); car_xf.origin = car_xf.origin.lerp(Vector3(0.0, 0.75, 0.0), 1.0 - exp(-dt * 6.0) * (1.0 - 0.3 * k)); nd.global_transform = h * car_xf
		if t1 > 1.02: _turn(yaw_to, 2.3, dt)
		if t1 > 1.5: aim = _lead(1.05); en.animals.warn(aim.x, aim.z, float(CAR[2])); _lift_ring(aim.y)
		return
	# (LATE: so much longer in the air, with the ring on the ground standing still: 1.107.0, the owner's: "바닥에 표시된후 0.3초정도만 더 늦게 떨어지게하고")
	if aim == Vector3.ZERO: aim = _lead(1.05)
	var from := nd.global_position; var T := clampf(from.distance_to(aim) / 25.0, AIR[0], AIR[1]) + LATE; var g := 13.0; var v := (aim + Vector3(0, 0.7, 0) - from) / T + Vector3(0, 0.5 * g * T, 0)
	fly.push_back({"node": nd, "v": v, "g": g, "w": Vector3(R.randf_range(-4, 4), R.randf_range(-3, 3), R.randf_range(-5, 5)), "kind": held_car.kind, "thing": held_car.thing, "t": 0.0, "hit": false, "to": aim}); held_car = null; Snd.play("cl_swing", 1.0, from, true)
func _lift_ring(y: float) -> void:
	if en.animals.ring != null: en.animals.ring.position.y = y + 0.08
## where you will be t_ s from now, if you go on as you do (not all the way; one who does not see you does not see you go)
func _lead(t_: float) -> Vector3:
	var u := _you(); var pv := _prey().vel; var p := u if _hid(e) else u + Vector3(pv.x, 0, pv.z) * t_ * 0.55; p.x = clampf(p.x, -Phys.HALF + 2.0, Phys.HALF - 2.0); p.z = clampf(p.z, -Phys.HALF + 2.0, Phys.HALF - 2.0); p.y = Phys.ground_at(p.x, u.y + 0.4, p.z, 0.3); return p
func _let_go() -> void:   # (whatever he had in his hand falls where he is)
	if held_car == null: return
	if held_car.node != null: fly.push_back({"node": held_car.node, "v": Vector3(0, 0.5, 0) + Basis(Vector3.UP, rig.yaw).z * 2.0, "g": 13.0, "w": Vector3(1.5, 0.4, 1.0), "kind": held_car.kind, "thing": held_car.thing, "t": 0.0, "hit": true, "to": rig.pos})
	held_car = null
func _flights(dt: float) -> void:
	var halt := _halt()
	for i in range(fly.size() - 1, -1, -1):
		var f: Dictionary = fly[i]; var nd: Node3D = f.node
		if not is_instance_valid(nd): fly.remove_at(i); continue
		if halt != null and not f.hit: nd.global_position = halt.still(f, nd.global_position, f.v, dt); continue
		f.t += dt; var p := nd.global_position; (f.v as Vector3); f.v = (f.v as Vector3) - Vector3(0, float(f.g) * dt, 0); var q: Vector3 = p + (f.v as Vector3) * dt; var w: Vector3 = f.w
		if w.length() > 0.01: nd.global_basis = Basis(w.normalized(), w.length() * dt) * nd.global_basis
		var land := false; var d := q - p; var l := d.length()
		if player != null and not f.hit and (player.pos + Vector3(0, 0.9, 0)).distance_to(q) < 2.0: f.hit = true; _hit_you(CAR[0], p, 9.0, 5.0, "car"); land = true
		if l > 0.001 and f.t > 0.12 and Phys.raycast_static(p, d / l, l + 0.7): q = p + d / l * maxf(0.0, Phys.rh_t - 0.5); land = true
		var gy := Phys.ground_at(q.x, p.y + 0.2, q.z, 0.4)
		if q.y < gy + 0.6: q.y = gy + 0.6; land = true
		nd.global_position = q
		if fx and int(f.t * 30.0) != int((f.t - dt) * 30.0): fx.dust(q, Vector3.ZERO, 0.8, 0.5, 1.5, Color(0.2, 0.2, 0.2, 0.3), R.randf() * TAU)
		if land: _crash(f, q); fly.remove_at(i)
## 시간정지 (1.107.0, Whisper): what he has thrown at you hangs in the air while it lasts
func _halt() -> Whisper: return en.whisper if en.whisper != null and en.whisper.halts() else null
func _crash(f: Dictionary, at: Vector3) -> void:
	var car: bool = f.kind == "car"; var nd: MeshInstance3D = f.node; var gy := Phys.ground_at(at.x, at.y + 0.3, at.z, 0.4); en.animals.unwarn()
	if player != null and not f.hit:
		var d := player.pos.distance_to(Vector3(at.x, gy, at.z))
		if d < float(CAR[2]) and Phys.line_of_sight(at + Vector3(0, 0.5, 0), player.pos + Vector3(0, 1.0, 0)): _hit_you(260.0 * (1.0 - 0.6 * d / float(CAR[2])), at, 7.0, 4.5, "car")
	_pal(at, float(CAR[2]), 260.0, 1.0)
	for q: Dead in herd.duplicate():
		if not q.held() and q.e.alive and q.e.pos.distance_to(at) < 2.4: _crushed(q, (q.e.pos - at).normalized())
	_shake(0.7, 34.0, at); _dust_round(Vector3(at.x, gy, at.z), 2.8, 16); Snd.play("cl_slam", 0.8, at, true)
	if ruins != null: ruins.break_at(Vector3(at.x, gy, at.z), 1.2, f.v)
	if car:
		if f.thing != null and f.thing.flat != null: nd.mesh = f.thing.flat
		nd.global_position = Vector3(at.x, gy, at.z); nd.global_basis = Basis(Vector3.UP, R.randf() * TAU); Snd.play("cl_car", 1.0, at, true)
		_burst(Vector3(at.x, gy + 0.7, at.z), f.v, 2.3)
		if fx: fx.chunks(at, 12, 0.24, "metal")
		Snd.play("boom_small", 0.8, at)
	else:
		nd.visible = false; nd.queue_free()
		if fx: fx.chunks(at, 14, 0.42, "stone")

## what goes up when a car comes down: stage 4's drones' ball of fire, sparks, smoke and scorch (DroneBoom), as large as a car's
var boom: DroneBoom = null
func _burst(p: Vector3, v: Vector3, k: float) -> void:
	if boom == null: _ready_boom()
	var w := Ruins.HALF; var shot := boom.take(p, Phys.ground_at(p.x, p.y + 0.4, p.z, 0.1), [-w, -w, w, w]); boom.burst(shot, p, Vector3(v.x, 0.0, v.z) * 0.35, Vector3.ZERO, true, k)
func _ready_boom() -> void: boom = DroneBoom.new(); boom.lights = 1 if en.phone else 2; root.add_child(boom)

# ---- the dead torn out of his own shoulder, and thrown at you ----
func _take_three() -> void:
	hand = []; var u := _prey().pos
	if led: hand = _dead_of(_of); return
	var l := herd.filter(func(q: Dead) -> bool: return q.e.alive and not q.held() and not q.e.downed and q.st != BAIT)
	l.sort_custom(func(a: Dead, b: Dead) -> bool: return a.e.pos.distance_squared_to(u) > b.e.pos.distance_squared_to(u))
	for i in mini(3, l.size()): hand.push_back(l[i])   # (three of those furthest from you, as if they had been in him all along)
func _tear(t0: float, t1: float, dt: float, yaw_to: float) -> void:
	if t1 > 1.1: _turn(yaw_to, 1.8, dt)
	if _at(t0, t1, 0.98):
		var p := rig.palm(1); var c := 0; Snd.play("cl_tear", 1.0, p, true); _heads(); var q := rig.own_of(p); var l := range(hc.size()); l.sort_custom(func(a: int, b: int) -> bool: return hc[a].distance_squared_to(q) < hc[b].distance_squared_to(q))
		for i: int in l:
			if c >= 3 or left < 12 or led: break
			if body.lose("h", i): c += 1; left -= 1; hh[i] = 0.0
		rig.roar_k = float(left) / ColossusArt.HEADS
		if fx:
			for i in 4: ZombieArt.gore(fx, R, p + Vector3(R.randf_range(-0.6, 0.6), R.randf_range(-0.5, 0.5), 0.3), (rig.mouth_way() + Vector3(R.randf_range(-0.6, 0.6), 0.6, 0)).normalized(), 2.4, true, 1, true)
		var i := 0
		for d in hand: _grip(d, i); i += 1
	if t1 > 0.98 and t1 < 1.94: _carry(1, dt)
	if _at(t0, t1, 1.94):
		var i := 0
		for d in hand:
			var a := atan2(_to_you().x, _to_you().z) + (i - 1) * 0.9; var to := _you() + Vector3(sin(a), 0, cos(a)) * (R.randf_range(-0.6, 0.8) if i == 1 else R.randf_range(1.6, 3.4)); var from := d.e.g.global_position; var T := clampf(from.distance_to(to) / 21.0, 0.55, 1.5)
			_fling(d, (to - from) / T + Vector3(0, 0.5 * 14.0 * T, 0), true); i += 1
		hand = []; Snd.play("cl_swing", 1.0, rig.fist(1), true)

# ---------------- the roar of all of them ----------------
func _roar(t0: float, t1: float, dt: float, yaw_to: float) -> void:
	if t1 < 1.5: _turn(yaw_to, 1.3, dt)
	else: _turn(yaw_to, 0.45, dt)
	# his own voice from his mouth; those on him from one side of you and the other, as many as are left of them (Snd's pan would have both
	# his shoulders all but in the middle); and all of those about you, each from where it is (_yell)
	if _at(t0, t1, 1.55): Snd.play("cl_roar", 1.2, rig.mouth(), true)
	if _at(t0, t1, 1.80): Snd.play("cl_pack_l", 1.3 * rig.roar_k, _aside(-1.0), true)
	if _at(t0, t1, 2.15): Snd.play("cl_pack_r", 1.3 * rig.roar_k, _aside(1.0), true)
	if _at(t0, t1, 1.70):
		_shake(0.8, 90.0); body.heat = 2.2
		if ruins != null: ruins.strike(Vector3(rig.pos.x - player.pos.x, 26.0, rig.pos.z - player.pos.z).normalized() if player != null else Vector3(0, 0.4, -1), 1.0, true)
		if not told.has("name") and game != null: told["name"] = true; game.boss_card(NAME, Color("b8302a"), rig.pos, 16.0)
		called = roundi(CALLED[phase] * _more()); spawn_t = 0.0
		for d in herd: _yell(d)
	if t1 < 1.70 or t0 > 5.45: return
	body.heat = lerpf(body.heat, 1.7, 1.0 - exp(-dt * 2.0)); var k := lerpf(ROAR_LEAST, 1.0, rig.roar_k); _mist -= dt; var m := rig.mouth(); var w := rig.mouth_way()
	while _mist <= 0.0 and fx:
		_mist += 0.035; fx.dust(m + w * R.randf_range(0.4, 1.4) + Vector3(R.randf_range(-0.6, 0.6), R.randf_range(-0.5, 0.4), R.randf_range(-0.6, 0.6)), w * R.randf_range(7.0, 13.0) + Vector3(R.randf_range(-1.6, 1.6), R.randf_range(-0.4, 1.4), R.randf_range(-1.6, 1.6)), R.randf_range(0.8, 1.5), 0.8, R.randf_range(2.4, 4.0), Color(0.58, 0.62, 0.62, 0.2), R.randf() * TAU, -0.15, 1.6)
		if R.randf() < 0.55: _heads(); var i := R.randi() % ColossusArt.HEADS; if body.gone.h[i] <= 0.0: fx.dust(rig.world_of(hc[i]), w * 2.2 + Vector3(R.randf_range(-1, 1), 0.7, R.randf_range(-1, 1)), 0.9, 0.25, 0.95, Color(0.6, 0.64, 0.64, 0.2), R.randf() * TAU, -0.2, 1.8)
		if R.randf() < 0.4: fx.gore(m + w * 0.8, w * R.randf_range(5.0, 11.0) + Vector3(R.randf_range(-2, 2), R.randf_range(-1, 2), R.randf_range(-2, 2)), 0.9, 0.06, 0.02, Color(0.3, 0.02, 0.015, 0.8), 9.8, 0.6)
	if player == null or watched: return
	var eye := _eye(); var d := eye.distance_to(m); var open := d < ROAR_R and in_the_open(player.pos); player.shake = maxf(player.shake, (0.34 if open else 0.13) * clampf(1.25 - d / ROAR_R, 0.3, 1.0))
	if open and not braced and player.resists("경직"): braced = true   # (전쟁의 포효: it does not hold you, 1.107.0; the push is Enemies.update's to take back)
	_slow(ROAR_SLOW if open and not braced else 1.0)
	if not open or not told.has("roar"): return   # (his first, his name over it, holds you but does you no harm: you learn what it is)
	var a := Vector3(player.pos.x - rig.pos.x, 0, player.pos.z - rig.pos.z).normalized(); var far := 1.0 - 0.5 * smoothstep(16.0, ROAR_R, d); player.vel += a * 7.0 * k * far * dt; _roar_t += dt
	if _roar_t >= 0.25: _roar_t -= 0.25; var x := ROAR_DPS * 0.25 * k * far; _roar_sum += x; blow = "roar"; player.hurt(x, rig.pos, "sound")
## a place to hear them from: as far off as he is (at most 14 m), so much to one side of him
func _aside(k: float) -> Vector3:
	var a := mark() - Snd.listener; var d := minf(Vector2(a.x, a.z).length(), 14.0); var y := atan2(a.x, a.z) - k * 0.95; return Snd.listener + Vector3(sin(y) * d, 3.0, cos(y) * d)
## whether his roar reaches you there: he is so high that a car hides your legs alone, and right behind one that is enough (your
## head and your knees both in his sight, or it does not)
func in_the_open(at: Vector3) -> bool: var m := rig.mouth(); return Phys.line_of_sight(m, at + Vector3(0, 1.62, 0)) and Phys.line_of_sight(m, at + Vector3(0, 0.7, 0))
func _slow(k: float) -> void:
	if player != null and (k < 1.0 or _slowed): player.slow_mul = k; _slowed = k < 1.0
func _end_roar() -> void: _slow(1.0); body.heat = 1.0
func _yell(d: Dead) -> void:
	if d.e.alive and d.e.zb != null: d.e.zb.yell = R.randf_range(2.6, 3.7); d.cry = R.randf_range(0.15, 2.2); d.moan = R.randf_range(4.5, 11.0)   # (every one of them about him, with him)

# ---------------- he eats ----------------
## how many of the dead are within his reach
func _around() -> int:
	var c := 0
	for d in herd:
		if d.e.alive and not d.held() and not d.e.downed and Vector2(d.e.pos.x - rig.pos.x, d.e.pos.z - rig.pos.z).length() < 13.0: c += 1
	return c
## where most of them are together, within the reach of his right hand
func _pick_meal() -> bool:
	var best := -1.0
	for d in herd:
		if not d.e.alive or d.held() or d.e.downed: continue
		var o := rig.own_of(d.e.pos); var r := Vector2(o.x, o.z).length()
		if r < 3.4 or r > 10.5: continue
		var c := 0.0
		for q in herd:
			if q.e.alive and not q.held() and not q.e.downed and q.e.pos.distance_squared_to(d.e.pos) < 9.0: c += 1.0
		c -= absf(wrapf(atan2(o.x, o.z) + 0.48, -PI, PI)) * 0.7
		if c > best: best = c; meal = d.e.pos
	return best > -1.0
## on his way to them: turned so that his right hand will come down on them, near enough for it
func _to_meal(dt: float) -> void:
	hungry -= dt; var o := rig.own_of(meal); var off := wrapf(atan2(o.x, o.z) - atan2(-2.6, 5.0), -PI, PI); var r := Vector2(o.x, o.z).length(); _turn(rig.yaw + off, 1.7, dt); var v := Vector3(meal.x - rig.pos.x, 0, meal.z - rig.pos.z).normalized() * clampf((r - 5.6) * 1.6, -2.4, 3.4) if absf(off) < 1.2 else Vector3.ZERO
	go = go.lerp(v * rig.size, 1.0 - exp(-dt * 3.0)); _shift(go * dt); var c := 0
	for d in herd: if d.e.alive and not d.held() and not d.e.downed and Vector2(d.e.pos.x - meal.x, d.e.pos.z - meal.z).length() < 2.6: c += 1
	if (c >= 3 and absf(off) < 0.3 and absf(r - 5.6) < 1.9) or hungry <= 0.0:
		hungry = 0.0
		if c > 0: _begin("eat")
		else: cd.eat = 5.0; wait = 0.2
## those nearest there run right under his hand
func _call_them() -> void:
	var l := herd.filter(func(q: Dead) -> bool: return q.e.alive and not q.held() and not q.e.downed); l.sort_custom(func(a: Dead, b: Dead) -> bool: return a.e.pos.distance_squared_to(meal) < b.e.pos.distance_squared_to(meal))
	var i := 0
	for q: Dead in l.slice(0, 6 if not led else 0):
		var o := rig.own_of(q.e.pos)
		if Vector2(o.x, o.z).length() > 14.0: break
		_wild(q, BAIT); q.off = Vector3(sin(i * 2.4) * 0.8, 0, cos(i * 2.4) * 0.8) * (0.0 if i == 0 else 1.0); i += 1
	if game != null and not told.has("eat"): told["eat"] = true; game.say_hint("좀비를 잡아먹어 체력을 회복합니다 · 든 손이나 입을 쏘면 떨어뜨립니다", 3.4)
func _grip(d: Dead, i: int) -> void:
	_wild(d, HAND); d.slot = i; d.t = 0.0; d.spin = Vector3((i - 1.5) * 0.16 + R.randf_range(-0.08, 0.08), R.randf_range(-0.12, 0.12), R.randf_range(-0.9, 0.9) + (PI if i == 1 else 0.0)); d.off = Vector3([-0.12, 0.3, 0.68, 1.0][i % 4], [0.0, 0.16, 0.04, 0.12][i % 4], [-0.2, 0.06, -0.12, 0.14][i % 4]); d.e.zb.turn(ZombieArt.FLAIL, 0.15); d.e.zb.say(2.4); d.e.g.visible = true; d.e.alert = true
func _eat(t0: float, t1: float, dt: float) -> void:
	var mo := Vector3(-2.6, 0, 5.0)
	if t1 < 1.12:   # stooping over them
		var o := rig.own_of(meal)
		if t1 < 0.95: _turn(rig.yaw + wrapf(atan2(o.x, o.z) - atan2(mo.x, mo.z), -PI, PI), 1.9, dt)
		o = rig.own_of(meal); _reach(Vector3(clampf(o.x - mo.x, -2.2, 2.4), 0.0, clampf(o.z - mo.z, -2.4, 2.6)), dt)
	if _at(t0, t1, 0.4): Snd.play("cl_groan", 0.9, rig.mouth(), true)
	if _at(t0, t1, 1.12):
		var p := rig.palm(1); var l := herd.filter(func(q: Dead) -> bool: return not led and q.e.alive and not q.held() and not q.e.downed and Vector2(q.e.pos.x - p.x, q.e.pos.z - p.z).length() < 2.9); l.sort_custom(func(a: Dead, b: Dead) -> bool: return a.e.pos.distance_squared_to(p) < b.e.pos.distance_squared_to(p)); if not led: hand = []
		for q: Dead in l.slice(0, HANDFUL): hand.push_back(q); _grip(q, hand.size() - 1)
		_say(["hand", hand.map(func(d: Dead) -> int: return d.e.nid)])
		_dust_round(Vector3(p.x, 0, p.z), 1.8, 8); _shake(0.3, 28.0, p); Snd.play("cl_grab", 1.5, p, true)
		if player != null and Vector2(player.pos.x - p.x, player.pos.z - p.z).length() < 2.3 and player.pos.y < 2.5: _hit_you(220.0, rig.pos, 8.0, 4.0)   # (you were among them)
		if hand.is_empty() and not led: rig.stop(0.6); cd.eat = 6.0; last_act = "eat"; wait = 0.4; return
	if t1 > 1.12 and t1 < 3.05: _carry(1, dt)
	if t1 >= 3.05 and t0 < 4.80: _chew(t0, t1, dt)
	if _at(t0, t1, 4.80): _swallow()
## held in his fist: round their waists, heads and arms out over his thumb, legs kicking under it, as in the film (HELD: drawn so
## much bigger meanwhile: his fist is as wide as a man's trunk is long, and would hide them)
const HELD := 1.5
func _carry(h: int, dt: float) -> void:
	var p := rig.palm(h); var B := rig.hand(h); var lay := B.z * signf(B.z.y + 0.001) * absf(B.z.y) * 1.3
	for d in hand:
		var f := d.e; d.t += dt; var s: float = f.scale * lerpf(1.0, HELD, smoothstep(0.0, 0.5, d.t)); var up := (Vector3.UP * 0.7 + lay + B.x * d.spin.x + B.y * (d.spin.y + 0.12 * sin(d.t * 5.0 + d.slot * 2.0))).normalized(); var fw := (B.y - up * B.y.dot(up)).normalized().rotated(up, d.spin.z); var bs := Basis(up.cross(fw), up, fw); var k := smoothstep(0.0, 0.22, d.t)
		var to := Transform3D(bs, p + B.x * d.off.x * rig.size + B.y * d.off.y * rig.size - up * (0.96 + d.off.z) * s); var was := f.g.global_transform.orthonormalized(); f.g.global_transform = was.interpolate_with(to, maxf(k, 1.0 - exp(-dt * 14.0))).scaled_local(Vector3.ONE * s); f.pos = f.g.global_position; f.yaw = 0.0; f.bar.visible = false
## in his mouth: some gone at the first bite, the legs of one or two hanging out of it, less and less of them
func _chew(t0: float, t1: float, dt: float) -> void:
	var m := rig.mouth(); var w := rig.mouth_way(); var each := 1.0
	if _at(t0, t1, 3.05):
		Snd.play("cl_crunch", 1.7, m, true); _shake(0.22, 30.0, m); choke = 0.0; meal_n = hand.size(); meal_hp = 0.0
		for d in hand: meal_hp += e.max_hp * float(SWALLOW[0] if d.e.alive else SWALLOW[1])
		_gush(m, w, 3); var keep: Array[Dead] = []
		for d in hand:
			if keep.size() < 2: keep.push_back(d); d.st = MOUTH; d.t = 0.0; d.spin = Vector3(0.0, R.randf_range(-0.6, 0.6) + (PI if keep.size() == 1 else 0.0), 0.0); d.off = Vector3((keep.size() - 1.5) * 0.62, R.randf_range(-0.06, 0.1), 0)
			else: _gone(d)
		hand = keep; heal(meal_hp * 0.4)
		for d in hand:
			if d.e.alive: d.e.alive = false; en.list.erase(d.e); d.e.bar.visible = false; d.e.zb.turn(ZombieArt.FLAIL, 0.1)
	for x: float in [3.58, 4.02]:
		if _at(t0, t1, x): Snd.play("cl_chew", 1.9, m, true); _gush(m, w, 2); heal(meal_hp * 0.2)
	var W := Basis(Vector3.UP, rig.yaw) * rig.G[ColossusBones.B_HEAD]; var lip := m + w * 0.42 * rig.size - Vector3(0, 0.12, 0) * rig.size
	# (how far up its body his teeth have it: by the shoulders, then the hips, the knees, the last of it with the swallow)
	var deep := lerpf(1.36, 1.0, smoothstep(3.05, 3.2, t1)); deep = lerpf(deep, 0.66, smoothstep(3.55, 3.7, t1)); deep = lerpf(deep, 0.36, smoothstep(3.99, 4.14, t1)); deep = lerpf(deep, -0.1, smoothstep(4.5, 4.8, t1))
	for d in hand:
		d.t += dt; var f := d.e; var s: float = f.scale * HELD; var down := (Vector3.DOWN + w * (0.34 + 0.1 * sin(d.t * 7.0 + d.slot)) + W.x * (d.off.x * 0.35 + 0.08 * sin(d.t * 5.3 + d.slot * 2.0))).normalized(); var up := -down; var fw := (w - up * w.dot(up)).normalized().rotated(up, d.spin.y); var bs := Basis(up.cross(fw), up, fw)
		var at := lip + W.x * d.off.x * rig.size; f.g.global_transform = Transform3D(bs, at - up * (deep + d.off.y) * s).scaled_local(Vector3.ONE * s); f.pos = f.g.global_position; f.yaw = 0.0; f.zb.sync(dt, _cam)   # (on nobody's list now)
		if fx and R.randf() < dt * 22.0: fx.gore(at + down * 0.3, down * 1.5 + Vector3(R.randf_range(-0.7, 0.7), 0.2, R.randf_range(-0.7, 0.7)), 1.1, 0.07, 0.03, Color(0.3, 0.012, 0.008, 0.95), 9.8, 0.3)
var meal_n := 0; var meal_hp := 0.0
func _gush(m: Vector3, w: Vector3, k: int) -> void:
	if fx == null: return
	for i in k: ZombieArt.gore(fx, R, m + Vector3(R.randf_range(-0.5, 0.5), R.randf_range(-0.5, 0.1), R.randf_range(-0.5, 0.5)), (w + Vector3(R.randf_range(-0.7, 0.7), -0.3, R.randf_range(-0.7, 0.7))).normalized(), 2.2, false, 1, true)
	for i in 16: fx.gore(m + Vector3(R.randf_range(-0.7, 0.7), -0.5, R.randf_range(-0.7, 0.7)), Vector3(R.randf_range(-1.4, 1.4), R.randf_range(-0.5, 1.0), R.randf_range(-1.4, 1.4)) + w * 1.4, R.randf_range(0.9, 1.5), R.randf_range(0.06, 0.14), 0.03, Color(0.32, 0.014, 0.01, 0.96), 9.8, 0.25)
func _swallow() -> void:
	for d in hand: _gone(d)
	if led: hand = []; heal(meal_hp * 0.2); meal_n = 0; Snd.play("cl_gulp", 1.7, rig.mouth(), true); return
	hand = []; heal(meal_hp * 0.2); eaten += meal_n; var g := grow(REGROW * meal_n); Snd.play("cl_gulp", 1.7, rig.mouth(), true)
	_ate(meal_n, int(meal_hp), g); _say(["ate", meal_n, int(meal_hp), g])
	if meal_n >= 3 and float(cd.roar) < 13.0: next = "roar"   # (as in the film: fed, he roars)
	meal_n = 0
func _ate(k: int, x: int, g: int) -> void:
	if game != null: game.say_red("거인이 좀비 %d마리를 잡아먹었습니다 · 체력 +%d" % [k, x] + (" · 머리 %d개가 다시 자랐습니다" % g if g > 0 else ""))
## what he holds falls out of his hand (or his mouth)
func _drop_them() -> void:
	if not hand.is_empty(): foiled += 1
	for d in hand:
		if d.st == MOUTH: _gone(d)
		elif d.st == HAND: _fling(d, Basis(Vector3.UP, rig.yaw).z * R.randf_range(0.5, 3.0) + Vector3(R.randf_range(-2, 2), R.randf_range(0.0, 2.0), R.randf_range(-2, 2)))
	hand = []

# ---------------- the dead round him ----------------
func _one(p: Vector3, near_ := false) -> Dead:
	var f := en.spawn("zombie", p.x, p.z, {"hp": DEAD_HP, "yaw": atan2(e.pos.x - p.x, e.pos.z - p.z)}); f.extra = true; f.alert = true; f.awake = true; f.dist = 40.0; var d := fit(f, near_)
	if not near_ and ruins != null: d.path = ruins.trail(p, _beside(d))
	return d
## (협동: dressed and paced the same on every copy)
func fit(f: Enemies.Foe, near_: bool) -> Dead:
	var R := self.R
	if en.crew != null: R = RandomNumberGenerator.new(); R.seed = en.crew.seed_ + f.nid * 7919
	f.speed = 2.7 + 0.35 * phase + R.randf_range(-0.3, 0.3); var d := Dead.new(); d.e = f; d.of = self; f.herd = d; d.way = 1.0 if R.randf() < 0.5 else -1.0; d.r = R.randf_range(6.0, 10.5); d.sp = R.randf_range(4.2, 5.6); d.st = RUN if near_ else COME; d.moan = R.randf_range(1.0, 7.0); herd.push_back(d)
	for i in f.parts.size(): d.std.push_back(f.parts[i].o); f.parts[i] = (f.parts[i] as Dictionary).duplicate()
	var z: ZombieArt.Rig = f.zb; z.sty = R.randf(); z.lie_v = R.randi() % ZombieArt.LIES.size(); z.tilt = R.randf_range(-0.2, 0.2); z.dress([2, 3, 4, 6, 7, 3][R.randi() % 6], [2, 3, 3, 4][R.randi() % 4], R.randf_range(0.42, 0.7), ZombieArt.CITY_SKIN * R.randf_range(0.7, 1.1)); z.act = ZombieArt.RUN if not near_ else ZombieArt.IDLE; return d
func _beside(d: Dead) -> Vector3: var a := R.randf() * TAU; return Vector3(clampf(rig.pos.x + sin(a) * d.r, -Ruins.HALF + 2.0, Ruins.HALF - 2.0), 0, clampf(rig.pos.z + cos(a) * d.r, -Ruins.HALF + 2.0, Ruins.HALF - 2.0))
## run with him from here on (Colossus moves it), or left to be a zombie of stage 2's like any other
func _wild(d: Dead, st: int) -> void:
	d.st = st; d.stuck = 0.0
	if not d.wild: d.wild = true; d.e.zb.act = -1
	if not d.held(): d.e.zb.turn(ZombieArt.RUN, 0.25)
func _tame(d: Dead) -> void:
	if not d.wild: return
	d.wild = false; var z: ZombieArt.Rig = d.e.zb; z.from = z.rot.duplicate(); z.from_hip = z.hip; z.mix = 1.0; z.mix_t = 0.3
	for i in d.std.size(): d.e.parts[i].o = d.std[i]
## shot down (Enemies._down): it lies as stage 2's do, and gets up after you
func felled(d: Dead) -> void: _tame(d); d.st = HUNT; d.e.g.rotation = Vector3(0, d.e.yaw, 0)
## one of them killed for good (Enemies.kill): now and then it leaves something
func lost(d: Dead, dir) -> void:
	if d.held():   # (in his hand: it hangs there; in the air: it falls)
		d.e.zb.turn(ZombieArt.LIE, 0.2)
		return
	herd.erase(d); d.e.herd = null
	if d.wild: _tame(d)
	if mode == "dead" or game == null or game.ended: return
	drops += 1; var bare: bool = game.antidotes == 0 and game.loot.list.all(func(q) -> bool: return q.kind != "anti")
	if bare or drops % LEAVES == 0: game.loot.drop("anti" if game.antidotes < 2 else "hp", d.e.pos.x, d.e.pos.z, d.e.pos.y)
func _gone(d: Dead) -> void:
	herd.erase(d); var f := d.e; f.herd = null; f.alive = false; en.list.erase(f); en.dying.erase(f); en.downs.erase(f); f.g.queue_free(); f.bar.queue_free()
func _fling(d: Dead, v: Vector3, at_you := false) -> void:
	if led: return
	if d.e.alive: _say(["fling", d.e.nid, d.e.g.global_position, v, at_you])
	flung(d, v, at_you)
func flung(d: Dead, v: Vector3, at_you: bool) -> void:
	d.grown = HELD if d.st == HAND else 1.0; _wild(d, FLY); d.v = v; d.t = 0.0; d.hit = not at_you; d.back = false; d.stop = null; d.spin = Vector3(R.randf_range(-5, 5), R.randf_range(-3, 3), R.randf_range(-5, 5)); d.e.zb.turn(ZombieArt.FLAIL if d.e.alive else ZombieArt.LIE, 0.15)
func hunters() -> int:
	var c := 0
	for d in herd:
		if d.e.alive and d.st == HUNT: c += 1
	return c
## one that runs into you as it goes round him goes for you; with as many after you as may be, in place of the one of them
## farthest off, if there is one that has not reached you yet (1.107.0: it was one more than may be, each time)
func _bumped(d: Dead) -> void:
	if hunters() >= roundi(HUNTERS[phase] * _more()):
		var far: Dead = null
		for q in herd:
			if q.st == HUNT and q.wild and q.e.alive and (far == null or q.e.pos.distance_to(_whose(q.e)) > far.e.pos.distance_to(_whose(far.e))): far = q
		if far == null: return
		_wild(far, RUN)
	d.st = HUNT
func _flock(dt: float) -> void:
	if mode == "dead":   # with him goes what drove them
		for d: Dead in herd.duplicate():
			if not d.e.alive and not d.held(): herd.erase(d); continue
			d.t -= dt
			if d.st == FLY: _air(d, dt)
			elif d.t <= 0.0 and d.e.alive and not led: _tame(d); d.e.zb.say(0.8); en.kill(d.e, false, null)
			elif d.wild: d.e.g.position = d.e.pos
		return
	var alive := 0
	for d in herd: if d.e.alive: alive += 1
	spawn_t -= dt; var want: int = roundi((FLOCK[phase] + (3 if called > 0 else 0)) * _more())
	if mode == "fight" and not led and ruins != null and spawn_t <= 0.0 and alive < want:
		var g = _gate()
		if g != null: _one(g); called = maxi(0, called - 1); spawn_t = 0.22 if called > 0 else R.randf_range(0.7, 1.5) / _more()
		else: spawn_t = 0.5
	if mode == "fight": hunt_t -= dt
	if hunt_t <= 0.0 and player != null and not led and (en.crew != null or not en.unseen()):   # (바람걸음: none of them sets out after one it cannot see)
		hunt_t = R.randf_range(HUNT_EVERY[phase][0], HUNT_EVERY[phase][1]) / _more()
		if hunters() < roundi(HUNTERS[phase] * _more()):
			var best: Dead = null; var bd := 1e9
			for d in herd:
				if d.st == RUN and d.e.alive and not d.e.downed and not _hid(d.e): var q := d.e.pos.distance_to(_whose(d.e)); if q < bd: bd = q; best = d
			if best != null: _wild(best, HUNT)
	for d: Dead in herd.duplicate():
		if d.st == HAND or d.st == MOUTH: continue
		if d.st == FLY: _air(d, dt); continue
		if not d.e.alive: herd.erase(d); continue
		if d.e.downed or d.e.hold_t > 0.0: continue
		if d.st == LIE:
			d.t -= dt
			if d.t <= 0.0 and not led: up_again(d)
			continue
		if d.st == HUNT and not d.wild:   # near you: stage 2's own mind has it; far off again it runs
			if player != null and d.e.pos.distance_to(_whose(d.e)) > 6.5 and d.e.state == "move": _wild(d, HUNT)
			continue
		_run(d, dt)
func up_again(d: Dead) -> void: _tame(d); d.st = HUNT; d.e.g.rotation = Vector3(0, d.e.yaw, 0)
## where the next one comes in: a gate you do not see it at, not too near you
func _gate():
	var best = null; var bk := -1e9; var f := -_cam.basis.z
	for g: Array in Ruins.GATES:
		var p := Vector3(g[0], 0, g[1]); var v := p - player.pos; var d := v.length() if en.crew == null else minf(v.length(), en.crew.nearest(p))
		if d < 20.0: continue
		var seen := v.dot(f) > 0.0 and d < 120.0 and Phys.line_of_sight(_eye(), p + Vector3(0, 1.2, 0)); var k := -p.distance_to(rig.pos) * 0.5 - (60.0 if seen else 0.0) + R.randf_range(0.0, 26.0)
		if k > bk: bk = k; best = p
	if best == null: return null
	for k in 6:   # (anywhere about it that is clear: one put down in a wall was thrown to the wall's far end)
		var p: Vector3 = best + Vector3(R.randf_range(-2.5, 2.5), 0, R.randf_range(-1.5, 1.5)) * (1.0 - k / 6.0)
		if Phys.collide_at(p.x, 0.05, p.z, 0.45, 1.7) == null and ruins.walkable(p.x, p.z): return p
	return best

## one running: in from the edge, round his feet, under his hand, or after you
func _run(d: Dead, dt: float) -> void:
	var f := d.e; var w := Vector3.ZERO; var sp := d.sp; f.dist = Vector2(player.pos.x - f.pos.x, player.pos.z - f.pos.z).length() if player != null else 30.0
	if en.crew != null and d.st == HUNT and f.whom != en.crew.me:   # (협동: its keeper is the copy of him it goes for)
		if _whose(f).distance_to(f.pos) < 2.7: _tame(d); return
		var o0 := f.pos; en.crew.pull(f, 0.0); _legs(d, o0, dt); return
	match COME if led and d.st != HUNT else d.st:
		COME when led:   # (as told: there, and on as it was going)
			if d.there.is_finite():
				d.there += d.v * dt; var to := d.there - f.pos; to.y = 0.0
				if to.length() > 3.5: f.pos.x = d.there.x; f.pos.z = d.there.z; to = Vector3.ZERO
				var go_ := Vector3(d.v.x, 0, d.v.z) + to * 4.0; sp = minf(go_.length(), 9.0); w = go_ / maxf(sp, 0.01) if sp > 0.15 else Vector3.ZERO
		COME:
			while d.at < d.path.size() and Vector2(d.path[d.at].x - f.pos.x, d.path[d.at].y - f.pos.z).length() < 1.0: d.at += 1
			if Vector2(rig.pos.x - f.pos.x, rig.pos.z - f.pos.z).length() < 11.0 or d.at >= d.path.size(): _wild(d, RUN)
			else: w = Vector3(d.path[d.at].x - f.pos.x, 0, d.path[d.at].y - f.pos.z).normalized(); sp = lerpf(5.6, 7.6, smoothstep(20.0, 40.0, Vector2(rig.pos.x - f.pos.x, rig.pos.z - f.pos.z).length()))
		BAIT:
			var to := meal + d.off - f.pos; to.y = 0.0; var l := to.length(); var tl := maxf(0.12, 1.12 - rig.act_t) if rig.act == "eat" else 0.1
			if (rig.act != "eat" and hungry <= 0.0) or (rig.act == "eat" and rig.act_t > 1.3): _wild(d, RUN)
			elif rig.act == "eat" and l > 0.3: w = to / l; sp = clampf(l / tl, 1.2, 7.4)
			elif l > 1.1: w = to / l; sp = 6.2
			else: w = Vector3(to.z, 0, -to.x).normalized() * d.way if l > 0.05 else Vector3(d.way, 0, 0); sp = 1.9   # (there: about and about on the spot)
		HUNT:
			if _hid(f): en.wind.tries(f, dt)
			var u := _whose(f); var fl := Phys.flow_dir(f.pos.x, f.pos.z); var to := Vector3(u.x - f.pos.x, 0, u.z - f.pos.z); sp = 4.3 + 0.4 * phase
			if to.length() < 2.7 and absf(u.y - f.pos.y) < 1.6: _tame(d); return
			w = to.normalized() if (fl == Vector2.ZERO or to.length() < 5.0) else Vector3(fl.x, 0, fl.y)
		_:
			var o := f.pos - rig.pos; o.y = 0.0; var l := maxf(o.length(), 0.1); var out := o / l; var side := Vector3(out.z, 0, -out.x) * d.way
			if mode == "heap" or mode == "rise": sp = 0.0; w = side; if mode == "rise": sp = 1.6
			else: w = (side + out * clampf((d.r - l) * 0.45, -1.3, 1.3)).normalized()
			if l > 17.0: w = -out; sp = lerpf(5.8, 7.6, smoothstep(20.0, 40.0, l))   # (left behind: after him, as he hurries across the city)
			if mode == "fight" and player != null and (_by(f, player.pos) and not en.unseen() if en.crew == null else en.crew.close_to(f.pos, 2.6, 1.5)): _bumped(d)
	var was := f.pos
	if w != Vector3.ZERO and sp > 0.05:
		f.yaw = lerp_angle(f.yaw, atan2(w.x, w.z), 1.0 - exp(-dt * 8.0)); var blocked := en._ground_move(f, w.x * sp + f.vel.x, w.z * sp + f.vel.z, dt); f.vel *= exp(-dt * 5.0); var made := Vector2(f.pos.x - was.x, f.pos.z - was.z).length() / maxf(dt, 0.001); f.walk += dt * (1.6 + made * 1.95)
		if blocked and made < sp * 0.55 and not led: d.stuck += dt
		else: d.stuck = maxf(0.0, d.stuck - dt * 2.0)
		if d.stuck > 0.45: d.stuck = 0.0; d.way = -d.way; d.r = R.randf_range(5.6, 11.0); if ruins != null and (d.st == COME or (d.st == RUN and Vector2(rig.pos.x - f.pos.x, rig.pos.z - f.pos.z).length() > 17.0)): d.st = COME; d.path = ruins.trail(f.pos, _beside(d)); d.at = 0
		if f.zb.act != ZombieArt.RUN: f.zb.turn(ZombieArt.RUN, 0.3)
	_heard(d, dt)
func _by(f: Enemies.Foe, p: Vector3) -> bool: return f.dist < 2.6 and absf(p.y - f.pos.y) < 1.5
## (one a friend's copy keeps: its legs by the way it has been drawn)
func _legs(d: Dead, was: Vector3, dt: float) -> void:
	var f := d.e; var made := Vector2(f.pos.x - was.x, f.pos.z - was.z).length() / maxf(dt, 0.001); f.walk += dt * (1.6 + made * 1.95)
	if f.zb.act != ZombieArt.RUN: f.zb.turn(ZombieArt.RUN, 0.3)
	_heard(d, dt)
func _heard(d: Dead, dt: float) -> void:
	var f := d.e; f.g.position = f.pos; f.g.rotation = Vector3(0, f.yaw, 0); d.moan -= dt
	if d.cry > 0.0:
		d.cry -= dt
		if d.cry <= 0.0 and Snd.spare() > 2: Snd.play("cl_scream", 0.9, f.pos + Vector3(0, 1.6, 0), true)   # (never so many that a shot's sound is cut short)
	if d.moan <= 0.0: d.moan = R.randf_range(4.0, 10.0); f.zb.say(1.5); if f.dist < 26.0 and Snd.spare() > 7: Snd.play("moan", 0.8, f.pos, true)
	if f.hp < f.max_hp: f.bar.visible = f.g.visible; f.bar.position = f.pos + Vector3(0, f.H + 0.4, 0); f.bar.set_frac(f.hp / f.max_hp)
## one in the air: thrown, dropped or knocked there
func _air(d: Dead, dt: float) -> void:
	if d.back: _home(d)
	if not d.hit and _halt() != null: d.e.pos = _halt().still(d, d.e.g.global_position, d.v, dt); d.e.g.global_position = d.e.pos; return
	var f := d.e; d.t += dt; d.v.y -= 14.0 * dt; var p := f.g.global_position; var v := d.v * dt; var l := v.length(); var q := p + v; var mid := d.middle()
	if l > 0.0001 and Phys.raycast_static(mid, v / l, l + 0.3): d.v = Vector3(-d.v.x * 0.2, minf(d.v.y, 0.0), -d.v.z * 0.2); q = p
	if d.back: q.y = maxf(q.y, Phys.ground_at(q.x, q.y + 0.6, q.z, 0.3) + 0.3)   # (on his way back he skims the ground, he does not lie down on it)
	if player != null and not d.hit and f.alive and (player.pos + Vector3(0, 0.9, 0)).distance_to(q + f.g.global_basis.y * 0.9) < 1.25: d.hit = true; _hit_you(TORN, p, 5.0, 3.0, "torn")
	var w := d.spin; var gb := f.g.global_basis.orthonormalized(); gb = (Basis(w.normalized(), w.length() * dt) * gb if w.length() > 0.01 else gb); d.grown = move_toward(d.grown, 1.0, dt * 1.2); f.g.global_basis = gb.scaled_local(Vector3.ONE * f.scale * d.grown); f.g.global_position = q; f.pos = q; f.yaw = 0.0; var gy := Phys.ground_at(q.x, q.y + 0.6, q.z, 0.3)
	if (d.back or q.y > gy + 0.25) and d.t < 6.0: return
	f.pos = Vector3(clampf(q.x, -Phys.HALF + 1.0, Phys.HALF - 1.0), gy, clampf(q.z, -Phys.HALF + 1.0, Phys.HALF - 1.0)); f.yaw = atan2(d.v.x, d.v.z); f.fall_dir = 1.0; f.g.global_transform = Transform3D(Basis.from_euler(Vector3(1.45, f.yaw, 0), EULER_ORDER_YXZ).scaled_local(Vector3.ONE * f.scale), f.pos); f.vy = 0.0; Snd.play("thud", 0.9, f.pos, true); _dust_round(f.pos, 0.7, 3)
	d.st = LIE; d.t = R.randf_range(0.7, 1.4); d.v = Vector3.ZERO; d.there = Vector3.INF; f.zb.turn(ZombieArt.LIE, 0.15)
	if not f.alive: herd.erase(d); f.herd = null; f.dead_t = 0.5; d.wild = false

## one he threw at you, sent back at him (악마의 속삭임, 1.107.0): straight to him, and into him as hard as he would have struck you
func _home(d: Dead) -> void:
	var p := d.e.pos + Vector3(0, 0.9, 0); var q := near(p); var to: Vector3 = (q[1] as Vector3) - p
	if float(q[0]) > 0.9 and d.t < 3.0: d.v = to.normalized() * 28.0; return
	d.back = false; d.v = -to.normalized() * 3.0 + Vector3(0, 2.0, 0)
	if float(q[0]) > 0.9: return   # (a wall in his way: he drops there)
	d.t = 0.0; Snd.play("cl_hurt", 0.7, p, true)
	if en.whisper != null: en.whisper._pay(e, TORN, q[1], to.normalized(), true)

# ---------------- his feet, and you ----------------
func _stepped(i: int, at: Vector3, hard: float) -> void:
	var k := clampf(hard, 0.3, 1.0); _shake(0.16 + 0.28 * k, 26.0 + 12.0 * k, at); Snd.play("cl_step", 0.45 + 0.5 * k, at, true); _dust_round(at, 1.3, 5)
	if ruins != null: ruins.break_at(at, 0.35, Basis(Vector3.UP, rig.yaw).z)
	if player != null and player.pos.y < 1.6 and Vector2(player.pos.x - at.x, player.pos.z - at.z).length() < 1.5: _hit_you(TREAD * k, at, 6.0, 3.5, "stomp")
	_pal(at, 1.5, TREAD * k, 0.9)
	for q: Dead in herd.duplicate():
		if q.e.alive and not q.held() and not q.e.downed and Vector2(q.e.pos.x - at.x, q.e.pos.z - at.z).length() < 0.9: _crushed(q, Vector3(0, -1, 0))
## nobody stands inside his legs, or in his hands on the ground, or in him as he lies there
const LOW := [[11, 0.0], [8, 0.0], [13, 1.0], [14, 0.5], [16, 1.0], [17, 0.5], [12, 1.0], [15, 1.0], [5, 0.5], [4, 0.5], [3, 0.5], [2, 0.5], [1, 0.5], [0, 0.5]]
func _keep_you_out() -> void:
	if player == null or player.pos.distance_to(rig.pos) > 22.0: return
	_rn = -1; _rods()
	for q: Array in LOW:
		var i: int = q[0]; var c := rig.world_of(ra[i].lerp(rb[i], q[1])); var r: float = float(ColossusRig.BODY[i][4]) * rig.size; var py := player.pos.y
		if c.y - r > py + 1.7 or c.y + r < py: continue
		var h := clampf(c.y - (py + 0.85), -0.85, 0.85); var gap := absf(c.y - (py + 0.85) - h); var rr := sqrt(maxf(0.0, r * r - gap * gap)) + Player.R; var d := Vector2(player.pos.x - c.x, player.pos.z - c.z); var l := d.length()
		if l < rr: var o := d / l if l > 0.02 else Vector2(0, 1); player.pos = Phys.move_xz(player.pos, o.x * (rr - l), o.y * (rr - l), Player.R, 1.7, 0.45)[0]
func _bleed(dt: float) -> void:
	for i in range(bleeds.size() - 1, -1, -1):
		var b: Array = bleeds[i]; b[2] -= dt; b[3] += dt * 34.0 * maxf(0.0, float(b[2]))
		while float(b[3]) >= 1.0 and fx != null:
			b[3] -= 1.0; var p := rig.spot_w(b[0], b[1]); var o := (p - rig.world_of(Vector3(0, rig.own_of(p).y, 0))).normalized(); fx.gore(p, o * R.randf_range(1.0, 3.2) + Vector3(R.randf_range(-0.6, 0.6), R.randf_range(0.4, 1.8), R.randf_range(-0.6, 0.6)), 0.9, R.randf_range(0.05, 0.09), 0.02, Color(0.34, 0.013, 0.009, 0.96), 9.8, 0.5)
		if float(b[2]) <= 0.0: bleeds.remove_at(i)
