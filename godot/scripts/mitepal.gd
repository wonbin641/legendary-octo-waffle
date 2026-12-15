class_name MitePal
extends Node3D
## 응애 at your side (1.77.0, the owner's: "응애 살려주면 응애가 동료가되는거야. 응애체력은 1000"). Spared in 4-3 it comes to
## your side and is your friend from then on: Store.save.mite "spared", kept for each mode as the rest of the save; the
## latest answer in 4-3 is the one that holds (finished there another time, it is gone). It fights beside you in stages 1 to
## 4 (1, 1-1, 1-2, 2, 3, 3-1, 3-2, 4-1 and 4-2): not in 4-3, where 응애 is the boss again, nor in stages 5 and 6, which need
## nothing the earlier stages gave (Game.ST6_GEAR, the owner's, 1.30.0).
## - It is the fluffy mite of 4-3's end (MiteArt.mite) at 0.3 of the size it begged at, floating to your right, a little ahead
##   and over your eye, so that it shows at the side of the view (about a twelfth of its width) without hiding your gun, the
##   ground before you or who stands there; drawn in short of a wall in between. It casts no shadow (one draw a piece).
## - It throws little stars (its own from 4-3, smaller) at the nearest enemy that is after you and in its sight: 40 a star,
##   one each 0.45 s, 40 m at most; a star curves a little after whom it was thrown at. What it fells is yours: it counts
##   and pays as yours (never as a shot to the head). It leaves alone what is not after you (one that has not noticed
##   you, a beast that is calm or tamed, one caged, one already down), and never hurts you.
## - Health 1000 (its bar ours, blue, over it once it is hurt). The enemies' rounds and blasts hurt it as they do you (your
##   own never do); the gunmen and the ship's robots now and then (LURE) shoot at it instead of you when it is the nearer
##   and they see it. Bites, blades and charges cannot reach it up there.
## - At nought it cries, drops and is gone in a puff for the rest of the fight; the next fight it is back, whole.
## Its voice is 응애's own from 4-3 (mite_star, mite_star_hit, mite_yay, mite_chitter, mite_cry, mite_poof): nothing new.

const HP := 1000.0
const SCALE := 0.3                 # its size (the bare mite in 4-3 is 1; it comes out of its saucer at 0.62)
const MID := 0.55                  # its body's middle over the model's foot, at scale 1 (MiteArt._fluff)
const SIDE := 1.4                  # where it floats: this far right of your eye,
const AHEAD := 2.0                 # this far ahead (35 degrees off the middle of the view: in it on a 4:3 screen and wider),
const LIFT := 0.25                 # and this far over it (m): over the heads of those standing a few metres off
const FOLLOW := 7.0                # how fast it comes after that place (the gap closing by 1 - exp(-FOLLOW dt))
const BODY := 0.6 * SCALE          # its body's radius, to what is shot or goes off at it (the fluff ball 0.64 x 0.5 at scale 1)
const BAR_UP := 0.84 * SCALE       # its health bar over its middle
const STAR := {"dmg": 40.0, "every": 0.45, "speed": 32.0, "reach": 40.0, "turn": 8.0, "size": 0.42, "life": 2.0}
const MAX_STARS := 8
const LURE := 0.35                 # how often a gunman or a robot who sees it nearer than you shoots at it instead (each burst)
const COLS := [Color(1.0, 0.86, 0.35), Color(1.0, 0.62, 0.9), Color(0.6, 0.9, 1.0)]

var game: Game; var en: Enemies; var player: Player; var fx: Fx
var hp := HP
var up := true                     # in the fight (false: fallen, gone for the rest of it)
var pos := Vector3.ZERO            # its middle (where shots and blasts are measured to)
var yaw := 0.0
var M: Dictionary                  # its model (MiteArt.mite)
var bar: HpBar
var target: Enemies.Foe = null
var stars: Array = []              # in flight: {p, v, life, c, e}
var thrown := 0; var landed := 0; var felled := 0   # (for the checks: stars thrown, stars that struck someone, and who fell to one)
var _mm: MultiMeshInstance3D
var _spin := 0.0; var _look_t := 0.0; var _cd := 0.6; var _throw_t := 0.0; var _cheer := 0.0; var _ouch := 0.0; var _ouch_snd := 0.0
var _fall := -1.0; var _vy := 0.0; var _said := false

## whether 응애 fights beside you in this stage: spared in 4-3 (the latest answer there), and stages 1 to 4 but 4-3
static func joins(stage_: int) -> bool:
	if str(Store.save.get("mite", "")) != "spared" or Store.ship(stage_) == "hall": return false
	var tag := str(Store.STAGE_TAG.get(stage_, ""))
	return tag != "" and int(tag.left(1)) >= 1 and int(tag.left(1)) <= 4

## 응애 made for a fight (Game.begin), at `at` (its middle) or at its place by you
static func make(g: Game, at = null) -> MitePal:
	var p := MitePal.new(); p.name = "MitePal"; p.game = g; p.en = g.enemies; p.player = g.player; p.fx = g.fx
	g.enemies.add_child(p)
	p.M = MiteArt.mite(p, SCALE); (p.M.g as Node3D).position = Vector3(0, -MID * SCALE, 0)
	for n in (p.M.g as Node3D).find_children("*", "GeometryInstance3D", true, false): (n as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.pos = at if at is Vector3 else spot(null, g.player); p.position = p.pos; p.yaw = g.player.yaw + PI; p.rotation.y = p.yaw
	p.bar = HpBar.new(HpBar.OURS); p.bar.base = 0.55; p.bar.top_level = true; p.add_child(p.bar); p.bar.visible = false
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true
	var q := QuadMesh.new(); q.size = Vector2.ONE * float(STAR.size); mm.mesh = q; mm.instance_count = MAX_STARS; mm.visible_instance_count = 0
	p._mm = MultiMeshInstance3D.new(); p._mm.top_level = true; p._mm.multimesh = mm; p._mm.material_override = MiteArt.star_mat()
	p._mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; p._mm.custom_aabb = AABB(Vector3(-400, -80, -400), Vector3(800, 240, 800)); p.add_child(p._mm)
	return p

## where it floats: to your right, a little ahead and over your eye (from the camera, as you look; without one, from where you
## stand), and in short of a wall between
static func spot(cam: Camera3D, P: Player) -> Vector3:
	var eye := P.pos + Vector3(0, Player.EYE, 0); var f := Vector3(-sin(P.yaw), 0, -cos(P.yaw))
	if cam != null and cam.is_inside_tree():
		eye = cam.global_position; var b := cam.global_basis; var cf := Vector3(-b.z.x, 0, -b.z.z)
		if cf.length() > 0.05: f = cf.normalized()
	var r := Vector3(-f.z, 0, f.x)
	var want := eye + r * SIDE + f * AHEAD + Vector3(0, LIFT, 0); var d := want - eye; var l := d.length()
	if Phys.raycast_static(eye, d / l, l + BODY): want = eye + d / l * maxf(0.35, Phys.rh_t - BODY - 0.05)
	return want

## the middle of an enemy's body, where a star goes
static func aim_at(e: Enemies.Foe) -> Vector3:
	return Vector3(e.pos.x, e.pos.y + (0.0 if e.fly else e.H * 0.55), e.pos.z)

## whom it may throw at: after you, there to be seen, and not out of it (down, caged, sealed, calm, your mount; stage 5's toys
## and stage 6's peoples are never in a fight it is in)
func fair(e: Enemies.Foe) -> bool:
	return e.alive and e.g != null and e.g.visible and not e.downed and not e.ridden and not e.caged and not e.sealed and not e.toy and not e.folk \
		and not en.calm(e) and (e.alert or e.angry or e.fury)

func update(dt: float) -> void:
	_spin += dt; _ouch = maxf(0.0, _ouch - dt); _ouch_snd = maxf(0.0, _ouch_snd - dt); _cheer = maxf(0.0, _cheer - dt); _throw_t = maxf(0.0, _throw_t - dt)
	_stars(dt)
	if not up: _down(dt); return
	if not _said:
		_said = true; game.say_feed("응애가 함께 싸웁니다 · 체력 " + Store.won(roundi(HP)).trim_suffix("원"))
	var cam: Camera3D = en.cam
	var want := spot(cam, player) + Vector3(0, sin(_spin * 2.2) * 0.06, 0)   # (bobbing as it floats)
	pos = pos.lerp(want, 1.0 - exp(-FOLLOW * dt)); position = pos
	_look_t -= dt
	if _look_t <= 0.0: _look_t = 0.25; target = _pick()
	if target != null and not fair(target): target = null
	# it looks at whom it throws at; else round at you (its face to be seen), a little to the front
	var eye: Vector3 = cam.global_position if (cam != null and cam.is_inside_tree()) else player.pos + Vector3(0, Player.EYE, 0)
	var at: Vector3 = aim_at(target) if target != null else eye
	var wy := atan2(at.x - pos.x, at.z - pos.z)
	if target == null: wy = lerp_angle(wy, player.yaw + PI, 0.3)
	yaw = lerp_angle(yaw, wy, 1.0 - exp(-8.0 * dt)); rotation.y = yaw
	var mood := "happy" if (target == null or game.ended or _cheer > 0.0) else "angry"
	if hp < HP * 0.3 and _cheer <= 0.0: mood = "beg"   # (its health low: tears, its mouth wavering)
	if str(M.get("mood", "")) != mood: MiteArt.face(M, mood)
	MiteArt.move(M, _spin, "cheer" if (_cheer > 0.0 or game.ended) else ("wave" if _spin < 1.6 else ""))
	if _throw_t > 0.0: (M.arms[1] as Node3D).rotation = Vector3(0, 0, -0.3 + 1.9 * (_throw_t / 0.18))   # (its right arm: up, and down as the star goes)
	var sq := 1.0 - 0.18 * (_ouch / 0.25); (M.g as Node3D).scale = Vector3(SCALE / sqrt(sq), SCALE * sq, SCALE / sqrt(sq))   # (a hit squashes it a moment)
	if bar.visible: bar.global_position = pos + Vector3(0, BAR_UP, 0)
	_cd -= dt
	if target != null and _cd <= 0.0 and not game.ended and stars.size() < MAX_STARS: _throw(target); _cd = float(STAR.every)

## the nearest it may throw at within its reach and in its sight (the one it has kept while it still can)
func _pick() -> Enemies.Foe:
	var R: float = STAR.reach
	if target != null and fair(target) and pos.distance_to(aim_at(target)) < R and Phys.line_of_sight(pos, aim_at(target)): return target
	var near: Array = []
	for e in en.list:
		if not fair(e): continue
		var d := pos.distance_to(aim_at(e))
		if d < R: near.push_back([d, e])
	near.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	for i in mini(6, near.size()):   # (the nearest six looked at: a wall in the way of each costs a look along the way)
		if Phys.line_of_sight(pos, aim_at(near[i][1])): return near[i][1]
	return null

func _throw(e: Enemies.Foe) -> void:
	var c := aim_at(e); var t := pos.distance_to(c) / float(STAR.speed)
	var lead := c + Vector3(e.vel.x, 0, e.vel.z) * t * 0.6   # (where it is going, a little: the star curves the rest)
	var from := pos + (lead - pos).normalized() * (BODY + 0.05)
	stars.push_back({"p": from, "v": (lead - from).normalized() * float(STAR.speed), "life": float(STAR.life), "c": COLS[thrown % COLS.size()], "e": e})
	thrown += 1; _throw_t = 0.18; Snd.play("mite_star", 0.55, from)

## the stars in flight: on, curving after whom they were thrown at; on what they meet, an enemy or a wall
func _stars(dt: float) -> void:
	for i in range(stars.size() - 1, -1, -1):
		var s: Dictionary = stars[i]; s.life = float(s.life) - dt
		var p: Vector3 = s.p; var v: Vector3 = s.v; var e = s.e
		if e != null and e.alive and not e.downed:
			var vn := v.normalized(); var want := (aim_at(e) - p).normalized(); var ang := vn.angle_to(want)
			if ang > 1e-4: v = vn.slerp(want, minf(1.0, float(STAR.turn) * dt / ang)) * float(STAR.speed)
		var step := v.length() * dt; var vd := v / maxf(v.length(), 0.001)
		var wall := Phys.raycast_static(p, vd, step); var reach := Phys.rh_t if wall else step
		var hit := _meets(p, vd, reach)
		if not hit.is_empty():
			_strike(hit.e, p + vd * float(hit.t), vd); stars.remove_at(i); continue
		p += vd * reach; s.p = p; s.v = v
		if wall or float(s.life) <= 0.0 or p.y < Phys.floor_y(p.x, p.z):
			if fx and float(s.life) > 0.0: fx.sparks(p, 3, [(s.c as Color).r, (s.c as Color).g, (s.c as Color).b], 2.0)
			stars.remove_at(i); continue
		if fx and randf() < dt * 25.0: fx.glow(p, Vector3.ZERO, 0.18, 0.12, 0.02, s.c)   # (a few sparkles behind it)
	_draw_stars()

## the first enemy a star going from p along d meets within far: {e, t}, or nothing (only those near its way looked at closely)
func _meets(p: Vector3, d: Vector3, far: float) -> Dictionary:
	var best := far; var hit: Enemies.Foe = null
	for e in en.list:
		if not e.alive or e.ridden or e.downed: continue
		if Vector2(e.pos.x - p.x, e.pos.z - p.z).length() > far + 3.0 * e.scale + e.R: continue
		for q in e.parts:
			var c := en.part_centre(e, q); var oc := p - c; var r: float = float(q.r) * e.scale + 0.1
			var b := oc.dot(d); var cc := oc.length_squared() - r * r; var disc := b * b - cc
			if disc < 0.0: continue
			var t := -b - sqrt(disc)
			if t < 0.0: t = 0.0 if cc <= 0.0 else -b + sqrt(disc)
			if t >= 0.0 and t <= best: best = t; hit = e
	return {} if hit == null else {"e": hit, "t": best}

## a star strikes someone: a burst of its colour; the harm if it is one it may fight (as yours; never a head's)
func _strike(e: Enemies.Foe, at: Vector3, dir: Vector3) -> void:
	landed += 1
	if fx: fx.sparks(at, 7, [1.0, 0.85, 0.45], 3.0)
	Snd.play("mite_star_hit", 0.6, at)
	if en.calm(e) or e.toy or e.folk or e.caged: return   # (a calm beast, one behind bars: the star bursts on it, no harm done)
	if en.damage(e, float(STAR.dmg), at, dir, false):
		felled += 1; _cheer = 0.9
		if felled % 3 == 1: Snd.play("mite_yay", 0.5, pos)

func _draw_stars() -> void:
	var mm := _mm.multimesh; mm.visible_instance_count = stars.size()
	if stars.is_empty(): return
	var cam: Camera3D = en.cam; var cb := cam.global_basis if (cam != null and cam.is_inside_tree()) else Basis.IDENTITY
	for i in stars.size():
		var s: Dictionary = stars[i]
		mm.set_instance_transform(i, Transform3D(cb * Basis(Vector3.BACK, _spin * 9.0 + i * 1.3), s.p)); mm.set_instance_color(i, s.c)

# ---- what hurts it ----
## an enemy's round through its body (Proj), or what a blast leaves of its harm here
func hurt(dmg: float, _from: Vector3) -> void:
	if not up or dmg <= 0.0 or game.ended: return
	hp = maxf(0.0, hp - dmg); bar.visible = true; bar.set_frac(hp / HP); bar.global_position = pos + Vector3(0, BAR_UP, 0); _ouch = 0.25
	if fx: fx.sparks(pos, 4, [0.95, 0.75, 0.5], 2.0)
	if _ouch_snd <= 0.0: _ouch_snd = 0.6; Snd.play("mite_chitter", 0.6, pos)
	if hp <= 0.0: _fell()

## whether something at p is in its body (an enemy's round on its way)
func takes(p: Vector3) -> bool: return up and p.distance_to(pos) < BODY

## a blast from the enemies' side at c: all of dmg within `full` m, less out to `radius` (down to `keep` of it there), nothing
## through a wall (each blast as it hurts you: Proj.blast, the mines' and the rockets' in Robots)
func blast(c: Vector3, radius: float, dmg: float, full := 0.0, keep := 0.0) -> void:
	if not up: return
	var d := c.distance_to(pos)
	if d >= radius or not Phys.line_of_sight(c, pos): return
	hurt(dmg if d <= full else dmg * (1.0 - (d - full) / maxf(0.001, radius - full) * (1.0 - keep)), c)

## a gunman or a robot about to fire a burst: at it instead of you? Now and then (roll under LURE), when it is the nearer of
## the two to him and he sees it
func lure(e: Enemies.Foe, roll := -1.0) -> bool:
	if not up or game.ended or (roll if roll >= 0.0 else randf()) >= LURE: return false
	var from := Vector3(e.pos.x, e.pos.y + (0.0 if e.fly else e.H * 0.8), e.pos.z)
	if from.distance_to(pos) >= from.distance_to(player.pos + Vector3(0, 1.2, 0)): return false
	return Phys.line_of_sight(from, pos)

# ---- fallen ----
func _fell() -> void:
	up = false; _fall = 0.0; _vy = 1.2; target = null; bar.visible = false; MiteArt.face(M, "cry")
	Snd.play("mite_cry", 0.8, pos)
	game.say_feed("응애가 쓰러졌습니다 · 다음 싸움에서 다시 함께합니다")

## crying, it drops to the floor and is gone in a puff of sparkles
func _down(dt: float) -> void:
	if _fall < 0.0: return
	_fall += dt; _vy -= 9.8 * dt
	pos.y = maxf(Phys.floor_y(pos.x, pos.z) + MID * SCALE, pos.y + _vy * dt); position = pos
	MiteArt.move(M, _spin, "")
	if _fall >= 1.1:
		_fall = -1.0; visible = false
		if fx: fx.sparks(pos, 30, [1.0, 0.85, 0.95], 4.0); fx.puff(pos, 3, 0.8, 0.6)
		Snd.play("mite_poof", 0.9, pos)

## spared just now in 4-3 (Mite's "join"): here at your side, cheering
func joined() -> void:
	_cheer = 2.0; _said = true; MiteArt.face(M, "happy"); Snd.play("mite_yay", 1.0, pos)
