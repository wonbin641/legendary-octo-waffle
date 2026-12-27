class_name Proj
extends Node3D
## Things that fly: the player's 40 mm grenades and guided rockets (ported from src/07b_ai.js; the enemies' rounds join in stage 4).

var player: Player
var world: World
var enemies: Enemies
var fx: Fx
var stage := 1
var hitmark: Callable = Callable()
var tm = null   # stage 5's team modes: the ToyMatch (whose toys the enemies' rounds and ours can hit)
var sky = null   # (최종장1, 1.110.0) what flies there is no Foe (AirRaid): your rockets and grenades burst on it
var on_wet: Callable = Callable()   # (stage 5: a toy's water gun has hit you: water on the glass)
var list: Array = []
var by = null   # whose turn it is: what is launched now is his (a Foe; Enemies.update, ToyMatch.unit), kept with it as `by` (1.107.0, Whisper sends it back to him)

func _mesh(scale_: Vector3, color: String) -> MeshInstance3D:
	var m := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 1.0; s.height = 2.0; s.radial_segments = 8; s.rings = 6; m.mesh = s
	m.material_override = Gfx.std(World.lin(color), 0.6, 0.3); m.scale = scale_; add_child(m)
	return m

## what flies here, for Rehearsal (1.105.0): [a mesh, how it looks]
func first() -> Array:
	var box := BoxMesh.new(); var l := [[box, _bullet_mat()], [box, Gfx.std(Color.WHITE, 0.6, 0.3)], [Tele._rim(), Tele._material()]]
	if Store.ship(stage) != "" or Store.is_toy(stage): l.append_array([[box, _bolt_mat()], [box, _bolt_mat(true)], [box, _ally_mat()]])
	if Store.is_toy(stage): l.append_array([[box, SlingArt.ball_mat(false)], [box, _trail_look()], [BottleArt.flying_mesh(), BottleArt.mat(false)], [ToyArt.part("grenade", 1), Gfx.std(Color.GREEN, 0.45)]])
	return l

## the 40 mm grenade: arcs, arms after 8 m, explodes on impact. In the toy room it is the slingshot's bouncy ball: swirled
## pink, purple, teal and blue, spinning as it flies (no smoke behind it: a rainbow, _rainbow), and it boings off what it
## meets before it is armed
## (straight: through the elf's scope, to what is under its cross: fast, and nothing pulls it down)
const STRAIGHT := 180.0
func grenade(from: Vector3, dir: Vector3, W: Dictionary, straight := false) -> void:
	var m := _mesh(Vector3.ONE * 0.05, "3d4430")
	var g := {"kind": "grenade", "pos": from, "src": from, "vel": dir * 40.0, "dmg": float(W.dmg), "radius": float(W.splash), "life": 6.0, "bounced": false, "m": m}
	if straight: g.vel = dir * STRAIGHT; g.flat = true; g.life = FarScope.REACH / STRAIGHT
	if Store.is_toy(stage):
		m.material_override = SlingArt.ball_mat(false); (m.mesh as SphereMesh).radial_segments = 16; (m.mesh as SphereMesh).rings = 10; m.scale = Vector3.ONE * (0.05 * BALL_FROM)
		g.trail = _rainbow(from)
	list.push_back(g); _tell(g)

## stage 6's shared throwable, the alchemist's bomb: a flask thrown by hand in an arc; it bursts on whatever it meets
## (once a step away from the hand that threw it)
func flask(from: Vector3, vel: Vector3, W: Dictionary) -> void:
	list.push_back({"kind": "flask", "pos": from, "src": from, "vel": vel, "dmg": float(W.dmg), "radius": float(W.splash), "life": 6.0, "bounced": false, "arm": 1.2, "m": _mesh(Vector3(0.12, 0.17, 0.12), "7fe3c8")}); _tell(list[-1])

## the guided rocket: a short straight boost, then it steers after the enemy it locked when fired (at most 3 rad a second).
## In the toy room it is the bottle launcher's rocket (BottleArt, the moving picture's): red paper painted with flames, a red
## nose, three fins, turning slowly as it flies, fire and smoke behind it (Fx.rocket_trail); it bursts into a peony
func rocket(from: Vector3, dir: Vector3, W: Dictionary, target, far := false) -> void:   # (far: through the elf's scope: it burns on as far as there is anything to hit)
	var m := _mesh(Vector3(0.055, 0.055, 0.32), "59603f")
	var r := {"kind": "rocket", "pos": from, "src": from, "speed": 24.0, "vel": dir * 24.0, "dmg": float(W.dmg), "radius": float(W.splash), "splash_dmg": float(W.get("splashDmg", W.dmg * 0.5)),
		"life": 7.0 if not far else FarScope.REACH / 58.0, "age": 0.0, "target": target, "m": m}
	if Store.is_toy(stage):
		m.mesh = BottleArt.flying_mesh(); m.material_override = BottleArt.mat(false); m.scale = Vector3.ONE * BottleArt.FLY_SCALE; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		r.tail = from - dir * TAIL
	m.look_at_from_position(from, from + dir, Vector3.UP if absf(dir.y) < 0.99 else Vector3.RIGHT)
	list.push_back(r); _tell(r)

# ---------------- 협동: the others' (1.112.0) ----------------
## one of yours set off: the others see it fly (Crew.threw)
func _tell(p: Dictionary) -> void:
	if enemies.crew != null: enemies.crew.threw(p, p.vel)
## ...and one of theirs, here: only seen to fly. Where it strikes, and what that does, its own copy of the game says (gone_off)
func ghost(kind: String, no: int, pos: Vector3, vel: Vector3) -> void:
	var toy := Store.is_toy(stage); var m := _mesh(Vector3(0.055, 0.055, 0.32) if kind == "rocket" else Vector3(0.12, 0.17, 0.12) if kind == "flask" else Vector3.ONE * 0.05, "59603f" if kind == "rocket" else "7fe3c8" if kind == "flask" else "3d4430")
	var g := {"kind": "ghost", "of": kind, "no": no, "pos": pos, "src": pos, "vel": vel, "speed": vel.length(), "life": 8.0, "age": 0.0, "m": m}
	if toy and kind == "rocket":
		m.mesh = BottleArt.flying_mesh(); m.material_override = BottleArt.mat(false); m.scale = Vector3.ONE * BottleArt.FLY_SCALE; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; g.tail = pos
	elif toy and kind == "grenade": m.material_override = SlingArt.ball_mat(false)
	m.position = pos; list.push_back(g)
func _ghost(p: Dictionary, dt: float) -> void:
	p.age += dt; var m: MeshInstance3D = p.m; var d: Vector3 = (p.vel as Vector3).normalized()
	if p.of == "rocket":
		p.speed = minf(58.0, float(p.speed) + 70.0 * dt); p.vel = d * float(p.speed)
		if fx and Store.is_toy(stage): var tail: Vector3 = p.pos - d * TAIL; fx.rocket_trail(p.tail, tail, d); p.tail = tail
		elif fx: fx.puff(p.pos, 1, 0.75, 0.32); fx.glow(p.pos - d * 0.3, Vector3.ZERO, 0.07, 0.35, 0.1, Color(1, 0.6, 0.25, 0.9))
	else:
		if float(p.speed) < STRAIGHT * 0.9: p.vel.y -= 9.8 * dt
		if fx and not Store.is_toy(stage) and randf() < 0.6: fx.puff(p.pos, 1, 0.55, 0.18)
	p.pos += p.vel * dt; m.position = p.pos
	if p.of == "rocket" and d.length_squared() > 0.5: m.look_at_from_position(p.pos, p.pos + d, Vector3.UP if absf(d.y) < 0.99 else Vector3.RIGHT)
	if _meets(p.pos.x, p.pos.y - 0.05, p.pos.z, 0.05, 0.1) != null or p.pos.y < Phys.floor_y(p.pos.x, p.pos.z): m.visible = false; p.vel = Vector3.ZERO; p.life = minf(float(p.life), 0.6)   # (into a wall: the word of where it went off is on its way)
## one of theirs gone off at `at`: seen, heard and felt as yours is; what it did to the enemies comes as blows (Crew.hit). dmg: a
## rocket's, the one thing of a friend's that harms you (the owner's: "로켓런쳐는 아군도 데미지를 입는다"), as your own does
func gone_off(kind: String, no: int, at: Vector3, radius: float, dmg: float) -> void:
	for i in range(list.size() - 1, -1, -1):
		if list[i].kind == "ghost" and list[i].no == no: _drop(list[i]); list.remove_at(i)
	if fx:
		if kind == "flask":
			fx.sparks(at, 14, [0.5, 1.0, 0.8], 5.0)
			for i in 18: fx.glow(at, Vector3(randf_range(-1, 1), randf_range(-0.2, 1), randf_range(-1, 1)).normalized() * randf_range(2.0, radius * 1.6), 0.55, 0.7, 0.06, Color(0.45, 1.0, 0.75, 0.85), 0.0, 2.0)
		elif kind == "rocket" and Store.is_toy(stage): fx.peony(at)
		else:
			fx.explode(at, true)
			if kind == "rocket": fx.explode(at + Vector3(0.5, 0.4, -0.4), true)
	Snd.play("elf_flask" if kind == "flask" else "toy_peony" if kind == "rocket" and Store.is_toy(stage) else "boom", 1.0, at)
	if kind != "flask": Music.blast(at)
	var most := 0.7 if kind == "rocket" else 0.4 if kind == "flask" else 0.5; player.shake = maxf(player.shake, clampf(most - at.distance_to(player.pos) * 0.02, 0.0, most))
	if dmg > 0.0: _sears(at, radius, dmg)
## the blast does not spare you either: 35-100% of 500 inside 6 m, nothing through a wall
func _sears(c: Vector3, radius: float, dmg: float) -> void:
	var body := Vector3(player.pos.x, player.pos.y + 0.9, player.pos.z); var pd := c.distance_to(body); var pr := radius + Player.R
	if pd < pr and not player.out and Phys.line_of_sight(c, body): player.hurt(roundf(dmg * (0.35 + 0.65 * (1.0 - pd / pr))), c, "body", true)
const TAIL := BottleArt.FLY_Z * BottleArt.FLY_SCALE   # (the bottle rocket's tail, behind its middle: where its fire comes out)
const ROLL := 7.0                                     # (...and how fast it turns about its length, in radians a second)

## an enemy's pistol round: fast, a visible tracer; it hurts you where it strikes (above the shoulders is the head)
## an enemy's round. team: "them" (the enemies': it hits you, and in stage 5's team modes our blue soldiers too) or "us"
## (one of our soldiers': it hits the room's toys, and a trap on the train's track)
var _bullet_box: BoxMesh = null
## gun: what fired it, where that shows on whom it hits ("shotgun": stage 5's pump water gun soaks them)
## seen_at: where its flash and its streak are seen to leave, if not where it sets off from (stage 1's old man (1.100.0): the
## end of the pistol in his hands); the streak is on the round's own way SEEN_ON metres on. Only what is seen: where the round is, and what it hits, stay its own
const SEEN_ON := 9.0
func bullet(from: Vector3, target: Vector3, speed: float, dmg: float, spread_r: float, team := "them", gun := "", seen_at = null) -> void:
	var v := Vector3(target.x + randf_range(-1, 1) * spread_r - from.x, target.y + randf_range(-0.7, 0.7) * spread_r - from.y, target.z + randf_range(-1, 1) * spread_r - from.z).normalized() * speed
	if _bullet_box == null: _bullet_box = BoxMesh.new(); _bullet_box.size = Vector3(0.03, 0.03, 0.55)   # (one mesh for every bullet)
	var m := MeshInstance3D.new(); m.mesh = _bullet_box; m.material_override = _ally_mat() if team == "us" else _bullet_mat(); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m)
	if gun == "blaster": m.mesh = _bolt_mesh(); m.material_override = _bolt_mat(team == "us")   # (a wind-up robot's: a green bolt of light, the film's; one of ours, blue)
	m.look_at_from_position(from, from + v, Vector3.UP if absf(v.normalized().y) < 0.99 else Vector3.RIGHT)
	list.push_back({"kind": "bullet", "pos": from, "src": from, "vel": v, "dmg": dmg, "life": 2.0, "whiz": false, "m": m, "team": team, "gun": gun, "by": by})
	if seen_at != null: list[-1].off = (seen_at as Vector3) - from; m.position = seen_at
	if fx and not Store.is_toy(stage): fx.glow(from if seen_at == null else seen_at, Vector3.ZERO, 0.08, 0.45, 0.1, Color(1, 0.8, 0.5, 0.9))   # the flash at his muzzle

## a wind-up robot's blaster bolt (stage 5, the film's): longer and thicker than a round, bright green, through what is in front
var _bolt_box: BoxMesh = null
var _bolt_m: Material = null
var _bolt_us: Material = null
func _bolt_mesh() -> Mesh:
	if _bolt_box == null: _bolt_box = BoxMesh.new(); _bolt_box.size = Vector3(0.06, 0.06, 0.62)
	return _bolt_box
## (ours: blue, as all our side's rounds are in the team modes)
func _bolt_mat(ours := false) -> Material:
	if ours:
		if _bolt_us == null:
			var mu := Gfx.unlit(Color(0.4, 0.72, 1.0, 0.95), false); mu.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; _bolt_us = Gfx.see_through(mu)
		return _bolt_us
	if _bolt_m == null:
		var m := Gfx.unlit(Color(0.42, 1.0, 0.32, 0.95), false); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA   # (mixed, not added: green on the toy room's bright floor too)
		_bolt_m = Gfx.see_through(m)
	return _bolt_m

var _amat: Material
func _ally_mat() -> Material:   # our soldiers' rounds: blue
	if _amat == null:
		var mm := StandardMaterial3D.new(); mm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mm.albedo_color = Color(0.45, 0.7, 1.0); mm.disable_fog = true; _amat = mm
	return _amat

var _bmat: Material
func _bullet_mat() -> Material:
	if _bmat == null:
		var m := Gfx.unlit(Color(1.0, 0.85, 0.63), false); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		_bmat = Gfx.see_through(m)
	return _bmat

## enemy grenades: 'gl' rounds burst on impact, thrown 'nade's bounce and go off after a fuse
## (seen_at: where it is seen to leave him, when that is not where it is reckoned from, as `bullet`'s: the hand of a sculpted
## man, whose own grenade it is then, turning over as it flies and growing to SEEN_BIG, about as big as the plain one is. Its way
## is its own SEEN_FOR seconds on, long before it comes down)
const SEEN_FOR := 0.45; const SEEN_BIG := 1.8
func egrenade(from: Vector3, target: Vector3, mode: String, seen_at = null) -> void:
	var dx := target.x - from.x; var dz := target.z - from.z; var d := sqrt(dx * dx + dz * dz); var T := 0.55 + d / 30.0 if mode == "gl" else 0.8 + d / 20.0
	list.push_back({"kind": "egren", "mode": mode, "pos": from, "src": from, "vel": Vector3(dx / T, (target.y - from.y + 0.5 * 9.8 * T * T) / T, dz / T), "life": 6.0 if mode == "gl" else 2.7, "fuse": 2.6, "beeps": 0, "by": by,
		"m": _mesh(Vector3.ONE * (0.07 if mode == "gl" else 0.09), "4a5236")})
	if seen_at != null:
		var p: Dictionary = list[-1]; var m: MeshInstance3D = p.m; p.seen = (seen_at as Vector3) - from; p.seen_k = 1.0; m.position = seen_at
		if mode == "nade": m.mesh = WieldArt.mesh("grenade"); m.material_override = WieldArt.mat(); m.scale = Vector3.ONE; p.spin = Vector3(dz, 0.0, -dx).normalized() * 11.0
	Snd.play("thump", 1.0, from)

## a plastic soldier's grenade (stage 5, the film's): the pineapple he held, of his own plastic, thrown in an arc at where
## you will be; it bounces and rolls, ticks three times, and goes off in a puff of green (by how near you are, not
## through a wall)
const TOY_FUSE := 2.4
var _nade_mats := {}
## (mesh, mat: what is thrown, when it is not a soldier's pineapple: a wind-up robot's silver bomb. team: whose, in the team
## modes: "us" never hurts you, and either side's hurts the other side's toys)
func toy_nade(from: Vector3, target: Vector3, col: Color, dmg: float, radius: float, mesh: Mesh = null, mat: Material = null, team := "them") -> void:
	var dx := target.x - from.x; var dz := target.z - from.z; var d := sqrt(dx * dx + dz * dz); var T := 0.8 + d / 20.0
	var key := col.to_html(false)
	if mat == null and not _nade_mats.has(key): _nade_mats[key] = Gfx.std(Color(col, 1.0), 0.45)
	var m := MeshInstance3D.new(); m.mesh = mesh if mesh != null else ToyArt.part("grenade", 1); m.material_override = mat if mat != null else _nade_mats[key]; m.position = from; add_child(m)
	list.push_back({"kind": "egren", "mode": "toy", "pos": from, "src": from, "vel": Vector3(dx / T, (target.y - from.y + 0.5 * 9.8 * T * T) / T, dz / T), "life": TOY_FUSE + 0.5, "fuse": TOY_FUSE, "beeps": 0, "by": by,
		"dmg": dmg, "radius": radius, "m": m, "team": team})
	Snd.play("swoosh", 0.6, from)

## ...going off: a green puff and a pop; it hurts you by how near (nothing through a wall), wrecks crates, never a toy of the
## sweep (col: the puff's colour; a robot's missile goes off orange). In the team modes (1.46.0, a robot's) it hurts the
## other side's toys too (ToyMatch.blast_units) and the rush's robot and fortress of theirs; one of ours never hurts you
func toy_blast(c: Vector3, radius: float, dmg: float, col: Array = [0.5, 1.0, 0.4], team := "them") -> void:
	if fx: fx.explode(c, false, col); fx.sparks(c, 10, [minf(1.0, col[0] + 0.1), 1.0 if col[1] > 0.9 else col[1] + 0.1, minf(1.0, col[2] + 0.1)], 4.0)
	Snd.play("toy_boom", 1.0, c); enemies.noise(c, 40); Music.blast(c)
	var body := Vector3(player.pos.x, player.pos.y + 0.9, player.pos.z); var d := c.distance_to(body)
	player.shake = maxf(player.shake, clampf(0.6 - d * 0.04, 0.0, 0.6))
	if team == "them" and d < radius + Player.R and not player.out and Phys.line_of_sight(c + Vector3(0, 0.15, 0), Vector3(player.pos.x, player.pos.y + 1.2, player.pos.z)):
		player.hurt(roundf(dmg * clampf(1.0 - d / (radius + Player.R), 0.25, 1.0)), c, "body")
	if team == "them" and enemies.tower != null: enemies.tower.blast(c, radius, dmg, 0.0, 0.25)
	_crates_near(c, radius)
	if tm != null: tm.blast_units(c, radius, dmg, team); tm.mode.blast(c, radius, dmg, dmg, team)

## a wind-up robot's missile (stage 5, the film's): out of a pod on its back it goes up, over in an arc and down onto where
## you were going to be (where it comes down following you a little as it comes: no faster than you can run out from
## under it), faster as it comes down; it goes off orange on the floor, on what it meets, or by you. Its tail is a little
## flame and smoke (Fx's own draws, not the game's)
const POD_FOLLOW := 2.5     # how fast (m/s) where it comes down follows you
## (off: where it comes down, off to one side of you: the two of a pair either side, kept so while they follow you. team:
## whose (the team modes: it goes off by any of the other side it meets); chase: whom where it comes down follows (you; in
## the team modes whom its robot fights; null: nobody, it comes down where it was sent)
func toy_missile(from: Vector3, up: Vector3, target: Vector3, dmg: float, radius: float, off := Vector3.ZERO, team := "them", chase = null) -> void:
	var m := MeshInstance3D.new(); m.mesh = ToyBot.part("missile", 1); m.material_override = ToyBot.mat(); m.scale = Vector3.ONE * 1.6; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m)
	m.look_at_from_position(from, from - up, Vector3.UP if absf(up.y) < 0.99 else Vector3.RIGHT)
	var d := Vector2(target.x - from.x, target.z - from.z).length(); var h := 2.5 + d * 0.2   # (how high its arc goes over where it left: 16 m off, 5.7 m)
	list.push_back({"kind": "pod", "pos": from, "src": from, "vel": up * 9.0, "up": up.normalized() * h, "h": h, "target": target, "off": off, "T": 0.75 + d / 15.0,
		"dmg": dmg, "radius": radius, "life": 6.0, "age": 0.0, "m": m, "team": team, "chase": chase, "by": by})

## where a missile is along its arc (u 0..1: out of its pod, up, over, down onto where it is going)
static func pod_at(p: Dictionary, u: float) -> Vector3:
	var p0: Vector3 = p.src; var p3: Vector3 = p.target; var p1: Vector3 = p0 + (p.up as Vector3)
	var back := Vector3(p0.x - p3.x, 0.0, p0.z - p3.z) * 0.25; var p2 := p3 + Vector3(0.0, float(p.h), 0.0) + back   # (it comes down at a slant)
	var v := 1.0 - u
	return p0 * (v * v * v) + p1 * (3.0 * v * v * u) + p2 * (3.0 * v * u * u) + p3 * (u * u * u)

## a vest going off where a man fell, after a moment
func bomb(at: Vector3, delay: float) -> void:
	var m := _mesh(Vector3.ONE * 0.01, "4a5236"); m.visible = false
	list.push_back({"kind": "bomb", "pos": Vector3(at.x, at.y + 1.0, at.z), "src": at, "vel": Vector3.ZERO, "life": delay, "m": m}); Snd.play("beep", 1.0, at)

## a blast from the enemy side: hurts you by distance, wrecks crates; the vest also takes other men with it
func blast(c: Vector3, radius: float, dmg: float, hits_enemies: bool) -> void:
	if fx:
		fx.explode(c, true)
		if radius > 6.0: fx.explode(c + Vector3(0.8, 0.3, -0.5), true); fx.chunks(c, 10, 0.2, "metal")
	Snd.play("boom", 1.0, c); enemies.noise(c, 50); Music.blast(c)
	var body := Vector3(player.pos.x, player.pos.y + 0.9, player.pos.z); var d := c.distance_to(body)
	player.shake = maxf(player.shake, clampf(0.9 - d * 0.04, 0.0, 0.9)); player.punch(clampf(1.0 - d / 25.0, 0.0, 1.0))   # (and its zoom punch, 1.74.0)
	if d < radius and Phys.line_of_sight(c, Vector3(player.pos.x, player.pos.y + 1.2, player.pos.z)): player.hurt(dmg * (1.0 - d / radius), c, "body")
	if enemies.pal != null: enemies.pal.blast(c, radius, dmg)   # (응애 by you as well, 1.77.0)
	if enemies.tower != null: enemies.tower.blast(c, radius, dmg)   # (and your giant turret, 1.102.0)
	if hits_enemies and enemies.robots.mite != null: enemies.robots.mite.blast_spikes(c, radius)   # (4-3: 응애's spike missiles caught in it go down too)
	_crates_near(c, radius)
	if hits_enemies: enemies.fate = true; enemies.splash(c, radius, dmg); enemies.fate = false   # (nobody's own doing: with friends, the host's copy alone says what it did, Crew)

## what something in the air meets there (Phys.collide_at), but for your giant turret's box: that is for whoever walks. What is
## theirs meets its pillar (Enemies.tower.takes), what is yours goes by it (1.102.0). Nor is it stopped where there is nothing to be
## seen, over a wall nobody jumps from (Box.air): a rocket fired out over 2-1's burst in your face there, as over 최종장1's ridge (1.110.0)
func _meets(x: float, y: float, z: float, r: float, h: float) -> Phys.Box:
	var b := Phys.collide_at(x, y, z, r, h)
	if b == null or not b.air and (enemies.tower == null or b != enemies.tower.box): return b
	var top := b.maxy; b.maxy = -INF; var o := _meets(x, y, z, r, h); b.maxy = top; return o   # (whatever else is there)

func rocket_centre(e) -> Vector3:
	if e.big != null: return e.big.mark()   # (2-2's giant: his breast, wherever he has it now)
	return Vector3(e.pos.x, e.pos.y + (0.0 if e.fly else e.H * 0.55), e.pos.z)

func _crates_near(c: Vector3, radius: float) -> void:
	if world.altar != null: world.altar.puffed(c, radius)   # (6-B: a blast knocks the braziers over, bursts the caps, shatters the cacti)
	for cr in world.crates.duplicate():
		if not cr.dead and Vector3(cr.x, cr.y + 0.6, cr.z).distance_to(c) < radius: world.damage_crate(cr, 100, Vector3(cr.x, cr.y + 0.6, cr.z))

func _rocket_hit(p: Dictionary, e) -> void:
	var c: Vector3 = p.pos
	if enemies.crew != null: enemies.crew.went_off(p)
	if Store.is_toy(stage):   # a bottle rocket: a peony of coloured stars (a little back out of what it struck, so they are seen)
		if fx: fx.peony(c - (p.vel as Vector3).normalized() * 0.3)
		Snd.play("toy_peony", 1.0, c); Music.blast(c)
	else:
		if fx: fx.explode(c, true); fx.explode(c + Vector3(0.5, 0.4, -0.4), true)
		Snd.play("boom", 1.0, c); Music.blast(c)   # (stage 1's theme ducks by how near)
	enemies.noise(c, 70)
	player.shake = maxf(player.shake, clampf(0.7 - c.distance_to(player.pos) * 0.02, 0.0, 0.7))
	if e != null and e.alive and hitmark.is_valid():
		enemies.blast = true; enemies.yours = true; var fell: bool = enemies.damage(e, p.dmg, c, (p.vel as Vector3).normalized(), false); enemies.blast = false   # (the rocket's own hit is a blast's too)
		enemies.yours = false; hitmark.call(fell, false)
	enemies.yours = e == null; enemies.splash(c, p.radius, p.splash_dmg, e); enemies.yours = false   # (the number over the one it struck, else the one nearest)
	_up(p, float(p.splash_dmg), p.get("met"), float(p.dmg))
	_crates_near(c, p.radius)
	if tm != null and tm.mode.blast(c, p.radius, p.dmg, p.splash_dmg, "you") and hitmark.is_valid() and e == null: hitmark.call(false, false)   # (the rush's robots and fortresses)
	_sears(c, float(p.radius), float(p.splash_dmg))

## what a burst of yours does to what flies (최종장1, AirRaid.blast)
func _up(p: Dictionary, dmg: float, met = null, own := 0.0) -> void:
	var n: int = sky.blast(p.pos, float(p.radius), dmg, met, own) if sky != null else 0
	if n > 0 and hitmark.is_valid(): hitmark.call(n > 1, false)

func _explode(p: Dictionary) -> void:
	var c: Vector3 = p.pos
	if enemies.crew != null: enemies.crew.went_off(p)
	if p.kind == "flask":   # the alchemist's bomb: green fire and glass, a ring of light; it does not hurt whoever threw it
		c -= (p.vel as Vector3).normalized() * 0.2   # (a hand's breadth back the way it came: outside what it struck, so a roof or a wall shelters who is behind it)
		if fx:
			fx.sparks(c, 14, [0.5, 1.0, 0.8], 5.0)
			for i in 18: fx.glow(c, Vector3(randf_range(-1, 1), randf_range(-0.2, 1), randf_range(-1, 1)).normalized() * randf_range(2.0, float(p.radius) * 1.6), 0.55, 0.7, 0.06, Color(0.45, 1.0, 0.75, 0.85), 0.0, 2.0)
		Snd.play("elf_flask", 1.0, c); enemies.noise(c, 40)
		player.shake = maxf(player.shake, clampf(0.4 - c.distance_to(player.pos) * 0.02, 0.0, 0.4))
		enemies.yours = true; enemies.splash(c, p.radius, p.dmg); enemies.yours = false; _crates_near(c, p.radius); return
	if fx: fx.explode(c, true)
	Snd.play("boom", 1.0, c); enemies.noise(c, 60)
	Music.blast(c)   # (the toy room's music: the tape stretches; stage 1's theme ducks)
	player.shake = maxf(player.shake, clampf(0.5 - c.distance_to(player.pos) * 0.02, 0.0, 0.5))
	enemies.yours = true; enemies.splash(c, p.radius, p.dmg); enemies.yours = false
	_crates_near(c, p.radius); _up(p, float(p.dmg))
	if tm != null and tm.mode.blast(c, p.radius, p.dmg, p.dmg, "you") and hitmark.is_valid(): hitmark.call(false, false)   # (the rush's robots and fortresses)
	var d := c.distance_to(Vector3(player.pos.x, player.pos.y + 0.9, player.pos.z))
	if d < p.radius and stage == 1: player.hurt(p.dmg * 0.35 * (1.0 - d / p.radius), c, "body", true)

func update(dt: float) -> void:
	clock += dt
	if enemies != null and enemies.whisper != null: enemies.whisper.sweep(dt)   # (what would come into the ball round you is turned before it moves)
	var halt: Whisper = enemies.whisper if enemies != null and enemies.whisper != null and enemies.whisper.halts() else null
	for i in range(list.size() - 1, -1, -1):
		var p: Dictionary = list[i]
		if halt != null and Whisper.side_of(p) == "them": _hangs(p, halt, dt); continue
		p.life -= dt; var dead := false
		if p.kind == "ghost": _ghost(p, dt)
		elif p.kind == "rocket":
			p.age += dt; p.speed = minf(58.0, p.speed + 70.0 * dt)
			var rd: Vector3 = (p.vel as Vector3).normalized(); var t = p.target
			if t != null and t.alive and p.age > 0.1:
				var want: Vector3 = (rocket_centre(t) - p.pos).normalized(); var ang := rd.angle_to(want); var max_a := 3.0 * dt
				if ang > 1e-4: rd = rd.lerp(want, minf(1.0, max_a / ang)).normalized()
			p.vel = rd * p.speed
			var steps := maxi(2, ceili(p.speed * dt / 0.35))
			for s in steps:
				if dead: break
				p.pos += p.vel * (dt / steps); var hit_e = null
				for e in enemies.list:
					if not e.alive or e.ridden: continue   # (never the one you ride, as the grenades', 1.76.1, the bug notes' 3)
					if e.big != null:   # (the giant: his flesh itself, limb by limb)
						if float(e.big.near(p.pos)[0]) < 0.3: hit_e = e; break
						continue
					if e.fly:
						if (e.pos as Vector3).distance_to(p.pos) < e.R + 0.3: hit_e = e; break
						continue
					if p.pos.y < e.pos.y - 0.1 or p.pos.y > e.pos.y + e.H + 0.2: continue
					if Vector2(e.pos.x - p.pos.x, e.pos.z - p.pos.z).length() < e.R * 0.95 + 0.25: hit_e = e; break
				if sky != null and hit_e == null: p.met = sky.touched(p.pos)
				if hit_e != null or p.get("met") != null or p.pos.y <= Phys.floor_y(p.pos.x, p.pos.z) + 0.05 or _meets(p.pos.x, p.pos.y - 0.06, p.pos.z, 0.06, 0.12) != null: _rocket_hit(p, hit_e); dead = true
			if not dead and not Store.is_toy(stage) and fx: fx.puff(p.pos, 1, 0.75, 0.32); fx.glow(p.pos - rd * 0.3, Vector3.ZERO, 0.07, 0.35, 0.1, Color(1, 0.6, 0.25, 0.9))   # smoke and the tail of fire
			if not dead and p.life <= 0.0: _rocket_hit(p, null); dead = true
			if not dead and Store.is_toy(stage):   # its fire and smoke, from where its tail was to where it is
				var tail: Vector3 = p.pos - rd * TAIL
				if fx: fx.rocket_trail(p.tail, tail, rd)
				p.tail = tail
			if not dead:
				(p.m as MeshInstance3D).look_at_from_position(p.pos, p.pos + rd, Vector3.UP if absf(rd.y) < 0.99 else Vector3.RIGHT)
				if Store.is_toy(stage): (p.m as MeshInstance3D).rotate_object_local(Vector3.BACK, p.age * ROLL)
		elif p.kind == "bomb":
			if p.life <= 0.0: blast(p.pos, 7.0, 300.0, true); dead = true
		elif p.kind == "pod":   # a wind-up robot's missile: along its arc; where it comes down follows you (or whom it is after) a little
			p.age += dt; var ch = p.chase; var team: String = p.team
			if ch is Player:
				if not enemies.unseen(): p.target = (p.target as Vector3).move_toward((ch as Player).pos + (p.off as Vector3), POD_FOLLOW * dt)   # (바람걸음: it comes down where you were)
			elif ch != null and is_instance_valid(ch.g) and ch.alive: p.target = (p.target as Vector3).move_toward((ch.pos as Vector3) + (p.off as Vector3), POD_FOLLOW * dt)
			var u := pow(clampf(p.age / float(p.T), 0.0, 1.0), 1.25); var was: Vector3 = p.pos; var now := pod_at(p, u)
			var steps := maxi(2, ceili(was.distance_to(now) / 0.3))
			for s in steps:
				var q := was.lerp(now, float(s + 1) / steps)
				var by_you: bool = team == "them" and q.distance_to(Vector3(player.pos.x, player.pos.y + 0.9, player.pos.z)) < 0.8 and not player.out
				if not by_you and tm != null and p.age > 0.3: by_you = tm.body_near(q, "us" if team == "them" else "them", 0.35)   # (the team modes: by any of the other side)
				if not by_you and team == "them" and enemies.tower != null: by_you = enemies.tower.takes(q)
				if by_you or (u > 0.5 and q.y <= Phys.floor_y(q.x, q.z) + 0.05) or (p.age > 0.15 and _meets(q.x, q.y - 0.04, q.z, 0.04, 0.08) != null):
					p.pos = q; toy_blast(q + (was - now).normalized() * 0.1, float(p.radius), float(p.dmg), [1.0, 0.55, 0.2], team); dead = true; break
			if not dead and u >= 1.0: p.pos = now; toy_blast(now + Vector3(0, 0.1, 0), float(p.radius), float(p.dmg), [1.0, 0.55, 0.2], team); dead = true
			if not dead:
				p.vel = (now - was) / maxf(dt, 1e-4); p.pos = now; var rd: Vector3 = (p.vel as Vector3).normalized() if (p.vel as Vector3).length() > 0.01 else Vector3.UP
				(p.m as MeshInstance3D).look_at_from_position(now, now - rd, Vector3.UP if absf(rd.y) < 0.99 else Vector3.RIGHT)
				if fx: fx.glow(now - rd * 0.22, -rd * 1.5, 0.09, 0.09, 0.02, Color(1.0, 0.6, 0.2, 0.95)); fx._bit(now - rd * 0.3, Color(0.85, 0.85, 0.85, 0.45), 0.5, -rd * 0.4 + Vector3(0, 0.3, 0), 0.04, 0.12, 0.0, false, 1.5)
		elif p.kind == "egren":
			p.vel.y -= 9.8 * dt; var hy := player.pos.y + 0.9
			for s in 3:
				if dead: break
				p.pos += p.vel * (dt / 3.0)
				var near: bool = p.get("team", "them") == "them" and Vector3(p.pos.x - player.pos.x, p.pos.y - hy, p.pos.z - player.pos.z).length() < 0.7
				var hit: bool = p.pos.y <= Phys.floor_y(p.pos.x, p.pos.z) + 0.06 or _meets(p.pos.x, p.pos.y - 0.05, p.pos.z, 0.06, 0.1) != null or near
				if not hit and enemies.tower != null and p.get("team", "them") == "them" and enemies.tower.takes(p.pos):   # (against your turret's pillar: a round bursts on it, a thrown one drops at its foot)
					if p.mode == "gl": blast(p.pos, 5.5, 120.0, false); dead = true; break
					var out := Vector2(p.pos.x - enemies.tower.pos.x, p.pos.z - enemies.tower.pos.z).normalized(); var on := enemies.tower.pos + Vector3(out.x, 0, out.y) * (TurretArt.R * enemies.tower.k + 0.05)
					p.pos.x = on.x; p.pos.z = on.z; p.vel = Vector3(out.x * 0.8, minf(p.vel.y, 0.0), out.y * 0.8); Snd.play("metal", 0.6, p.pos)
				if hit and p.mode == "gl": blast(p.pos, 5.5, 120.0, false); dead = true
				elif hit:   # a thrown grenade bounces and rolls
					var g := Phys.ground_at(p.pos.x, p.pos.y + 0.3, p.pos.z, 0.05); p.pos.y = maxf(p.pos.y, g + 0.06)
					if not p.has("ring") and p.get("team", "them") != "us":   # (down: the ring of its blast on the ground, filling as its fuse burns, Tele, 1.74.0)
						p.ring = Tele.ring(self, float(p.radius) if p.mode == "toy" else 5.5); p.fuse0 = TOY_FUSE if p.mode == "toy" else 2.6
					if absf(p.vel.y) > 1.2: Snd.play("toy_rattle" if p.mode == "toy" else "metal", 1.0, p.pos)
					p.vel = Vector3(p.vel.x * 0.45, absf(p.vel.y) * 0.3, p.vel.z * 0.45)
			if not dead and p.mode == "toy":   # a toy's: tumbling as it goes, three ticks, each with a little green wink, then it goes off
				p.fuse -= dt; (p.m as MeshInstance3D).rotate(Vector3(1.0, 0.3, 0.0).normalized(), dt * clampf((p.vel as Vector3).length() * 2.5, 0.0, 14.0))
				if p.beeps < 3 and p.fuse <= 0.9 - p.beeps * 0.3:
					p.beeps += 1; Snd.play("toy_click", 1.0, p.pos)
					if fx: fx.glow(p.pos + Vector3(0, 0.08, 0), Vector3.ZERO, 0.14, 0.4, 0.12, Color(0.6, 1.0, 0.45, 1))
				if p.fuse <= 0.0: toy_blast(p.pos, float(p.radius), float(p.dmg), [0.5, 1.0, 0.4], str(p.get("team", "them"))); dead = true
			elif not dead and p.mode == "nade":   # three beeps, each with a red flash, then it goes off
				p.fuse -= dt
				if fx and randf() < dt * 6.0: fx.sparks(p.pos, 1, [1.0, 0.4, 0.2], 0.6)
				if p.beeps < 3 and p.fuse <= 1.5 - p.beeps * 0.5:
					p.beeps += 1; Snd.play("beep", 1.0, p.pos)
					if fx: fx.glow(p.pos + Vector3(0, 0.05, 0), Vector3.ZERO, 0.18, 0.5, 0.2, Color(1, 0.12, 0.08, 1))
				if p.fuse <= 0.0: blast(p.pos, 5.5, 100.0, false); dead = true
			elif not dead and fx and randf() < 0.6: fx.puff(p.pos, 1, 0.5, 0.15)
			if p.has("ring") and not dead: Tele.ring_step(p.ring, Vector3(p.pos.x, Phys.ground_at(p.pos.x, p.pos.y + 0.3, p.pos.z, 0.05), p.pos.z), float(p.fuse), float(p.fuse0), clock)
			if p.life <= 0.0 and not dead:
				if p.mode == "toy": toy_blast(p.pos, float(p.radius), float(p.dmg), [0.5, 1.0, 0.4], str(p.get("team", "them")))
				else: blast(p.pos, 5.5, 120.0 if p.mode == "gl" else 100.0, false)
				dead = true
			if not dead:
				(p.m as MeshInstance3D).position = p.pos
				if p.has("seen"): p.seen_k = maxf(0.0, p.seen_k - dt / SEEN_FOR); (p.m as MeshInstance3D).position += (p.seen as Vector3) * smoothstep(0.0, 1.0, float(p.seen_k))
				if p.has("spin"):   # (it rolls out as it comes to rest)
					var w: Vector3 = p.spin; var m: MeshInstance3D = p.m; var at := m.position; m.transform = Transform3D(Basis(w.normalized(), w.length() * dt * clampf((p.vel as Vector3).length() / 8.0, 0.0, 1.0)) * m.basis.orthonormalized(), at); m.scale = Vector3.ONE * lerpf(SEEN_BIG, 1.0, smoothstep(0.0, 1.0, float(p.seen_k)))
		elif p.kind == "bullet":
			# small steps so fast rounds cannot skip past you between checks
			var hy0 := player.pos.y + 0.1; var hy1 := player.pos.y + player.height() - 0.2 * player.low   # (lower, crouched, and what goes by over your head goes by: 최종장2, 1.110.0)
			var steps := maxi(3, ceili((p.vel as Vector3).length() * dt / 0.3))
			var mine: bool = p.team == "us"
			var pal: MitePal = enemies.pal if not mine else null   # (응애 at your side takes the enemies' rounds as you do, 1.77.0)
			var near: Array = tm.bullet_cands(p.pos, p.pos + p.vel * dt, p.team) if tm != null else []   # (stage 5's team modes: the toys of the other side by its way)
			for s in steps:
				p.pos += p.vel * (dt / steps)
				if not mine:
					var py := clampf(p.pos.y, hy0, hy1); var dd := Vector3(p.pos.x - player.pos.x, p.pos.y - py, p.pos.z - player.pos.z).length()
					if dd < 0.4 and not player.out and not p.has("past"):
						if player.slip(p.src): p["past"] = true; p.whiz = true   # (slipped: it flies on past you)
						else:
							player.hurt(p.dmg, p.src, "head" if py - player.pos.y > player.height() - 0.28 else "body", true); dead = true
							if p.gun == "shotgun" and on_wet.is_valid(): on_wet.call()
							break
					if not p.whiz and dd < 1.5: p.whiz = true; Snd.play("whiz", 1.0, p.pos)
					if pal != null and pal.takes(p.pos): pal.hurt(p.dmg, p.src); dead = true; break
					if enemies.tower != null and enemies.tower.takes(p.pos): enemies.tower.hurt(p.dmg, p.pos, p.src); dead = true; break   # (your giant turret's pillar)
				for u in near:
					if tm.bullet_hits(u, p.pos): enemies.cause = p.gun; tm.bullet_hit(u, p.pos, p.dmg, p.vel, p.src); enemies.cause = ""; dead = true; break
				if dead: break
				var wall: Phys.Box = _meets(p.pos.x, p.pos.y - 0.05, p.pos.z, 0.05, 0.1)
				if p.pos.y <= Phys.floor_y(p.pos.x, p.pos.z) + 0.02 or wall != null:
					if mine and wall != null and wall.ref != null and wall.ref is Dictionary and str(wall.ref.get("trap", "")) != "": world.damage_crate(wall.ref, p.dmg, p.pos)   # our soldiers shoot the traps on the track
					if wall != null and wall.ref is Dictionary and (wall.ref as Dictionary).has("struck"): (wall.ref.struck as Callable).call(p.dmg, p.pos, str(p.team), false)   # (the rush's robots and fortresses: the other side's)
					if fx: fx.sparks(p.pos, 3, [0.5, 0.75, 1.0] if mine else [1.0, 0.8, 0.5], 2.0)
					dead = true; break
			if not dead:
				(p.m as MeshInstance3D).position = p.pos
				if p.has("off"): (p.m as MeshInstance3D).position += (p.off as Vector3) * maxf(0.0, 1.0 - (p.pos as Vector3).distance_to(p.src) / SEEN_ON)
		else:
			var flat: bool = p.has("flat"); var steps := 3 if not flat else maxi(3, ceili(STRAIGHT * dt / 0.3))
			if not flat: p.vel.y -= 9.8 * dt
			for s in steps:
				if dead: break
				p.pos += p.vel * (dt / float(steps))
				var armed: bool = (p.pos as Vector3).distance_to(p.src) > float(p.get("arm", 8.0))
				var impact: bool = p.pos.y <= Phys.floor_y(p.pos.x, p.pos.z) + 0.05 or _meets(p.pos.x, p.pos.y - 0.05, p.pos.z, 0.05, 0.1) != null
				if not impact:   # an enemy's body: as the rocket finds it (its height and girth; a flier round its middle), never the one you ride
					for e in enemies.list:
						if not e.alive or e.ridden: continue
						if e.big != null:
							if float(e.big.near(p.pos)[0]) < 0.25: impact = true; break
							continue
						if e.fly:
							if (e.pos as Vector3).distance_to(p.pos) < e.R + 0.3: impact = true; break
							continue
						if p.pos.y >= e.pos.y - 0.1 and p.pos.y <= e.pos.y + e.H + 0.1 and Vector2(e.pos.x - p.pos.x, e.pos.z - p.pos.z).length() < e.R + 0.25: impact = true; break
					if sky != null and sky.touched(p.pos) != null: impact = true
				if impact:
					if armed: _explode(p); dead = true
					elif not p.bounced:
						p.bounced = true; p.vel *= -0.25; p.vel.y = absf(p.vel.y) + 1.0; p.pos.y = maxf(p.pos.y, 0.06); Snd.play("toy_boing" if Store.is_toy(stage) else "metal", 1.0, p.pos)
						if fx and not Store.is_toy(stage): fx.puff(p.pos, 2, 0.4, 0.3)
					else:
						if fx: fx.puff(p.pos, 3, 0.4, 0.35)
						dead = true
			if fx and p.kind == "flask":
				if randf() < 0.5: fx.glow(p.pos, Vector3.ZERO, 0.3, 0.12, 0.02, Color(0.5, 1.0, 0.8, 0.6))   # (what is in it shines as it flies)
			elif fx and not Store.is_toy(stage) and randf() < 0.6: fx.puff(p.pos, 1, 0.55, 0.18)
			if not dead: (p.m as MeshInstance3D).position = p.pos
			if p.has("trail"): _fly(p, dt, dead)   # (the bouncy ball spinning as it goes, its rainbow behind it)
		if dead or p.life <= 0.0: _drop(p); list.remove_at(i)
	if not rainbows.is_empty(): _rainbows()

## 시간정지 (1.107.0, Whisper.still): one of theirs while it lasts. It hangs where it is, or has just been fired and comes to rest before the
## muzzle; nothing else about it goes on: its fuse, its fall, whom it is after
func _hangs(p: Dictionary, w: Whisper, dt: float) -> void:
	var was: Vector3 = p.pos; p.pos = w.still(p, was, p.vel, dt); var m: MeshInstance3D = p.m; m.position = p.pos
	if p.kind == "pod": p.src = (p.src as Vector3) + (p.pos as Vector3) - was   # (its arc goes on from there)
	elif p.has("off"): m.position += (p.off as Vector3) * maxf(0.0, 1.0 - (p.pos as Vector3).distance_to(p.src) / SEEN_ON)

func _drop(p: Dictionary) -> void:
	(p.m as MeshInstance3D).queue_free()
	if p.has("ring"): (p.ring as Node3D).queue_free()   # (a grenade's ring goes with it)
	if p.has("trail"): p.trail.live = false   # (its rainbow left to fade where it went: _rainbows)

## one of theirs taken out of the air as it flies, its mesh handed over: the ring of its blast goes (Whisper)
func take(p: Dictionary) -> MeshInstance3D:
	list.erase(p)
	if p.has("ring"): (p.ring as Node3D).queue_free(); p.erase("ring")
	return p.m

func clear() -> void:
	by = null
	for p in list: _drop(p)
	list.clear()
	for t in rainbows: (t.node as MeshInstance3D).queue_free()
	rainbows.clear()

## the bouncy ball's rainbow, as the moving picture shows it: a band along where the ball has been, from where it left the
## slingshot, turned to face you: pink down one edge, then violet and blue, teal down the other (each edge a little fainter
## than its middle); each stretch of it fading out as it gets older (TRAIL_T s), so it trails out behind the ball as it flies
## and, the ball gone, hangs where it went and fades there. Twinkles are left along it as the ball flies (Fx.twinkle, TWINKLES
## a second), some in its breadth. The ball (and its band) leaves the pouch the size it is there (BALL_FROM of its own, seen
## from where a shot starts: Guns.muzzle) and is whole once it has flown GROW m. A rainbow: {"hist": [[where, when, how far
## flown], ...] oldest first, "node", "flown", "live"} in rainbows, drawn after everything has moved (_rainbows)
const TRAIL_T := 0.25
const TRAIL_W := 0.055               # its half width where the ball is whole (the ball's own 0.05 and a little, as it blurs by)
const BALL_FROM := 0.4
const GROW := 1.5
const TRAIL_MAX := 48                # (the points it keeps at most, however fast the frames)
const TRAIL_COLS := [Color(1.0, 0.16, 0.62), Color(0.62, 0.22, 1.0), Color(0.16, 0.42, 1.0), Color(0.0, 0.82, 0.78)]
const TRAIL_EDGE := [0.8, 1.0, 1.0, 0.8]
const TWINKLES := 80.0
var clock := 0.0                     # (the seconds the projectiles have run: the rainbows' points are timed by it)
var rainbows: Array = []
var _trail_mat: Material = null
func _trail_look() -> Material:
	if _trail_mat == null:
		var mm := StandardMaterial3D.new(); mm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mm.vertex_color_use_as_albedo = true; mm.vertex_color_is_srgb = true; mm.disable_fog = true; mm.cull_mode = BaseMaterial3D.CULL_DISABLED
		mm.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED; _trail_mat = Gfx.see_through(mm)
	return _trail_mat
func _rainbow(from: Vector3) -> Dictionary:
	var tn := MeshInstance3D.new(); tn.mesh = ImmediateMesh.new(); tn.material_override = _trail_look(); tn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(tn)
	var t := {"hist": [[from, clock, 0.0]], "node": tn, "flown": 0.0, "live": true}; rainbows.push_back(t)
	return t

## the bouncy ball a step on: spinning, grown as far as it has flown, its place added to its rainbow, twinkles left along it
func _fly(p: Dictionary, dt: float, dead: bool) -> void:
	var t: Dictionary = p.trail; var h: Array = t.hist; var last: Vector3 = h[h.size() - 1][0]
	t.flown = float(t.flown) + last.distance_to(p.pos); h.push_back([p.pos, clock, t.flown])
	if h.size() > TRAIL_MAX: h.pop_front()
	if dead: return
	var m := p.m as MeshInstance3D; m.rotate(Vector3(0.6, 0.2, 1.0).normalized(), 18.0 * dt); m.scale = Vector3.ONE * (0.05 * _grown(float(t.flown)))
	if fx:
		var k := TWINKLES * dt
		while k > 0.0:
			if k >= 1.0 or randf() < k:
				var i := randi_range(0, h.size() - 2); var at: Vector3 = (h[i][0] as Vector3).lerp(h[i + 1][0], randf())
				fx.twinkle(at + Vector3(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * TRAIL_W * 0.7)
			k -= 1.0

## how big the ball (and its band) is, of its whole size, once it has flown so far from the slingshot
static func _grown(flown: float) -> float: return lerpf(BALL_FROM, 1.0, smoothstep(0.0, GROW, flown))

## every rainbow drawn as it is now (its points too old let go, the one just older kept for its tail to fade to); one whose
## ball is gone is let go once all of it has faded
func _rainbows() -> void:
	var vp := get_viewport(); var cam := vp.get_camera_3d() if vp else null
	for r in range(rainbows.size() - 1, -1, -1):
		var t: Dictionary = rainbows[r]; var h: Array = t.hist
		while h.size() > 2 and clock - float(h[1][1]) > TRAIL_T: h.pop_front()
		if not t.live and clock - float(h[h.size() - 1][1]) > TRAIL_T:
			(t.node as MeshInstance3D).queue_free(); rainbows.remove_at(r); continue
		var head: Vector3 = h[h.size() - 1][0]
		_draw_rainbow(t, cam.global_position if cam else (player.pos + Vector3(0, 1.6, 0) if player else head + Vector3.UP))

func _draw_rainbow(t: Dictionary, eye: Vector3) -> void:
	var im: ImmediateMesh = (t.node as MeshInstance3D).mesh; im.clear_surfaces()
	var h: Array = t.hist; var n := h.size()
	if n < 2: return
	var P: Array[Vector3] = []; var S: Array[Vector3] = []; var F: Array[float] = []   # each point's place, its half width across (facing you), its fade
	for k in n:
		var at: Vector3 = h[k][0]; var along: Vector3 = (h[mini(k + 1, n - 1)][0] as Vector3) - (h[maxi(k - 1, 0)][0] as Vector3)
		var side := along.cross(eye - at)
		if side.length_squared() < 1e-10: side = along.cross(Vector3.UP if absf(along.normalized().y) < 0.99 else Vector3.RIGHT)
		if side.length_squared() < 1e-10: side = Vector3.RIGHT
		var a := clampf(1.0 - (clock - float(h[k][1])) / TRAIL_T, 0.0, 1.0)
		P.push_back(at); S.push_back(side.normalized() * (TRAIL_W * _grown(float(h[k][2])))); F.push_back(0.95 * pow(a, 1.5))
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in n - 1:   # along it, from the oldest stretch to the ball
		for j in 3:   # across it, edge to edge
			var x0 := -1.0 + j * 2.0 / 3.0; var x1 := x0 + 2.0 / 3.0
			var A := P[k] + S[k] * x0; var B := P[k] + S[k] * x1; var C := P[k + 1] + S[k + 1] * x0; var D := P[k + 1] + S[k + 1] * x1
			_tv(im, A, j, F[k]); _tv(im, B, j + 1, F[k]); _tv(im, C, j, F[k + 1]); _tv(im, B, j + 1, F[k]); _tv(im, D, j + 1, F[k + 1]); _tv(im, C, j, F[k + 1])
	im.surface_end()
static func _tv(im: ImmediateMesh, at: Vector3, j: int, fade: float) -> void:
	var c: Color = TRAIL_COLS[j]; c.a = fade * float(TRAIL_EDGE[j]); im.surface_set_color(c); im.surface_add_vertex(at)
