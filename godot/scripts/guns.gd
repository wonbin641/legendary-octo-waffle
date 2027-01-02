class_name Guns
extends RefCounted
## Firing, reloading, switching, the jab and the machine gun's heat: ported from src/06b_fire.js (the heat's rule the owner's since
## 1.34.0: see HEAT_MAX).

var player: Player
var cam: Camera3D
var world: World
var enemies: Enemies
var fx: Fx
var proj: Proj
var look_mode := "lock"
var auto_fire := false       # 이지모드 (on a touch screen until 1.68.0): the gun fires by itself when the crosshair is on an enemy or a crate within 12 m
var auto_jab := false        # touch: a crate that comes within the jab's reach is jabbed by itself
var corpse_shot := false     # 이지모드 (on a touch screen until 1.68.0), stage 2: a zombie you knock down gets the aim turned on it and one shot
var _auto := false           # the shot being fired is auto-fire's: the touch screen's aim help bends it on any screen (fire)
var calm := false            # 이지모드 on a computer (1.70.0, the owner's: it made them sick): a shot neither shakes the view nor kicks it up (_kick)
var stage := 1
var base_fov := 74.0
var time := 0.0
var hint: Callable = Callable(); var banner: Callable = Callable(); var hitmark: Callable = Callable()

var cur := "pistol"
var slots: Array = ["pistol"]
var loadout: Array = ["pistol", null, null, null, null, null, null]
var none := false
var duel: Duel = null   # stage 1-3's duel (1.107.0): your buttons are the light-saber's there
var sky = null   # (최종장1, 1.110.0) what flies there is no Foe: its own ray, its own help for the aim and what a hit of a hand gun does to it (AirRaid)
const SKY_FAR := 260.0   # as far up as any gun with a barrel to speak of still reaches it (not a shotgun, nor fire)
static func up_to(range_: float) -> float: return maxf(range_, SKY_FAR) if range_ >= 60.0 else range_
var busy := 0.0
var cooldown := 0.0
## how long ago, within this frame, the gun's wait between shots ran out. The shot it fires now takes that off the next
## wait, so the time a frame leaves over counts toward the next shot and every gun fires as often as its rate says at any
## frame rate (1.77.0 for the two machine guns and 응애's laser rifle, "steady"; 1.77.1 every gun, the owner's: "모든 총 fps
## 상관없이 높은 dps로". Until then the time was thrown away, the wait came out a whole number of frames, and a gun fired
## less often the fewer frames a second, or on a hair of rounding one frame later, the review's E-13: the pistol 6 a
## second at 60 fps for its 6.7, the rifle 6.7 at 20 for its 9.1, the flamethrower 15 at 60 for its 20). Nothing is carried
## from before the trigger was pulled: the first shot after a pause waits its whole rate. Set by update, used by fire
var _late := 0.0
const STEADY_EPS := 1e-6   # (a wait that comes out a hair over nought by rounding is nought: 1/15 s is four 1/60 s frames, 0.15 s nine)
var reload_t := 0.0
var reload_half := false
var switch_t := 0.0
var pending = null
var ads := 0.0
var ads_held := false
var bloom := 0.0
var kick_z := 0.0
var kick_rot := 0.0
var flash_t := 0.0
var trigger := false
var trigger_edge := false
const EDGE_BUF := 0.15
var _edge_t := 0.0   # a press waiting for the gun (EDGE_BUF)
var _reload_buf := 0.0   # a reload asked for while the hands were busy, waiting for them (EDGE_BUF, want_reload)
var wstate := {}
var shots := 0
var hits := 0
var _pump_t := -1.0
var _auto_reload_t := -1.0
var fuse_t := 0.0   # stage 5's bottle launcher: its fuse burning after the trigger, its rocket off when it is out (BottleArt.LAUNCH)
var _auto_reload_for = null
var toy := false           # stage 5: the guns are toys (their own sounds and effects)
var darts := Darts.new()   # stage 5's blaster: its darts in the air and lying about (Darts)
var tacks := Tacks.new()   # stage 5's crossbow: its tacks in the air, stuck in the walls and lying about (Tacks, 1.54.0)
var bands := Bands.new()   # stage 5's gatling: its bands in the air and lying about (Bands, 1.55.0)
var squirts := Squirts.new()   # stage 5's water gun: its water in the air, the places it left wet (Squirts, 1.56.0)
var pdarts := PistolDarts.new()   # stage 5's dart pistol: its darts in the air, stuck in the walls and lying about (PistolDarts, 1.63.0)
var dart_col := 0   # ...the flight's colour of the dart in it now (main sets it from DartGunArt.pose: blue and red by turns)
var throws := Throws.new()   # stage 5's things to throw: the snap, the soda can, the chalk eraser, in your hand and in the room (Throws, 1.61.0)
var since_shot := 9.0
var shot_by := ""   # the gun whose shot since_shot counts from (a toy shows its own cycle after its own shot only)
var shot_ages := PackedFloat32Array()   # the seconds since each of the last shots, newest first, up to a second (a burst's cases in the air: LaserArt)
var _charge_t := -1.0   # 응애's laser rifle: when its lights' whine plays, once a burst is over (1.54.0)
var _reload_f := 0.0
var auto_reload := true   # an emptied gun reloads by itself a quarter of a second later
var lock_to := ""         # stage 5's battery in your arms: only this gun (the dart pistol) and the jab
# the jab
var melee_on := false
var melee_t := 0.0
var melee_cd := 0.0
var _melee_hit := false
var _melee_target = null
var melee_landed := -1.0   # when this jab's blow landed (melee_t; < 0: it has not), and the swing's sound (its take, its pitch):
var melee_take := 0        # stage 5's ruler wobbles from then on in time with it (RulerArt.flap_at, 1.60.0)
var melee_pitch := 1.0
var melee_wall := false   # ...and whether it landed on a wall (or furniture): stage 5's ruler bends against it first (1.79.0)

func _init() -> void:
	for id in Weapons.all_ids(): wstate[id] = {"mag": Custom.weapon(id).mag, "reserve": Custom.weapon(id).reserve, "heat": 0.0, "hot": false, "hot_t": 0.0, "cool_t": 0.0, "smoke_t": 0.0}

func w() -> Dictionary: return Custom.weapon(cur)   # the gun as you have built it (parts change its numbers)
## 2-N's guns that stay where they are (1.107.0, GunPosts): while you are at one it is the gun in play, with its own rounds and
## heat (post.on.st), and what you carry waits as you left it. A slot's key, the jab and an antidote let go of it first
var post: GunPosts = null; var _hand := ""; var _hand_none := false; var _own := {}
func mount(p: GunPosts) -> void:
	_let_go(); _hand = cur; _hand_none = none; post = p; none = false; cur = p.on.id; _own = wstate[cur]; wstate[cur] = p.on.st; cooldown = p.length()
func unmount() -> void:
	_let_go(); wstate[cur] = _own; post = null; cur = _hand; none = _hand_none; cooldown = 0.12; switch_t = 0.18   # (and the one you carry comes up again)
func _let_go() -> void:
	melee_on = false; reload_t = 0.0; switch_t = 0.0; pending = null; _pump_t = -1.0; _charge_t = -1.0; _auto_reload_t = -1.0; _reload_buf = 0.0; _reload_f = 0.0; ads = 0.0; bloom = 0.0; flash_t = 0.0; kick_z = 0.0; kick_rot = 0.0
## the elf's scope (1.101.0, FarScope): whether the gun in hand is the one it sits on, whether you are looking through it, by
## how much it magnifies then (1 else), and how far a shot of that gun goes
var lens := FarScope.new()
func far() -> bool: return not toy and w().has("far")
func glass() -> float: return lens.zoom if lens.on else 1.0
func reach(W: Dictionary) -> float: return FarScope.REACH if lens.on else float(W.range)
func st() -> Dictionary: return wstate[cur]
func _say(c: Callable, a: Array) -> void:
	if c.is_valid(): c.callv(a)

## refill every gun and take the first one in the layout, at the start of a stage
func _rooted() -> void:   # (where stage 5's shots are drawn)
	if darts.root == null and fx != null: darts.root = fx; tacks.root = fx; bands.root = fx; squirts.root = fx; pdarts.root = fx
## what stage 5's toys shoot and you throw there, for Rehearsal (1.105.0): the darts', tacks', bands' and water's meshes put
## where they are drawn, and [a mesh, how it looks, (many at once: Rehearsal.many_of)]
func first() -> Array:
	if not toy or fx == null: return []
	_rooted()
	for q in [darts, tacks, bands, squirts, pdarts]: q._ready_meshes()
	return [[Rehearsal.tri(Rehearsal.BAND), bands._fly.material_override]] + (throws.first() if throws.on else [])

func reset(layout: Array) -> void:
	for id in Weapons.all_ids():
		wstate[id].mag = Custom.weapon(id).mag; wstate[id].reserve = Custom.weapon(id).reserve
		wstate[id].heat = 0.0; wstate[id].hot = false; wstate[id].smoke_t = 0.0; wstate[id].cool_t = 0.0
	since_shot = 9.0; _reload_f = 0.0; shots = 0; hits = 0   # the result sheet's accuracy is this stage's alone, as the browser game's
	busy = 0.0   # (an antidote's hands, left busy by a stage given up in the middle of its 1.35 s: every gun dead till a restart; 1.76.1, the bug notes' 2)
	post = null; cooldown = 0.0; reload_t = 0.0; switch_t = 0.0; pending = null; ads = 0.0; ads_held = false; bloom = 0.0; kick_z = 0.0; kick_rot = 0.0; flash_t = 0.0
	trigger = false; trigger_edge = false; _edge_t = 0.0; _reload_buf = 0.0; melee_on = false; melee_t = 0.0; melee_cd = 0.0; _melee_target = null; melee_landed = -1.0; melee_take = 0; melee_pitch = 1.0; melee_wall = false; _pump_t = -1.0; _auto_reload_t = -1.0; shot_by = ""; fuse_t = 0.0; shot_ages.clear(); _charge_t = -1.0
	_cs_phase = ""; _cs = null; darts.clear(); tacks.clear(); bands.clear(); squirts.clear(); pdarts.clear(); throws.clear()
	loadout = layout.duplicate(); slots = loadout.filter(func(x): return x != null); none = slots.is_empty(); lock_to = ""
	cur = slots[0] if not none else "pistol"; _heat_cur = cur

## every gun's magazine and reserve full again, its heat gone and any reload let go (a coin used: Game.revive, 1.80.0, the owner's:
## "왼쪽 120이 장전된 총알이고 1200이 예비 탄창인데 둘다 코인쓰면 최대수치로 회복"); the gun in your hands stays in your hands
func refill() -> void:
	for id in Weapons.all_ids():
		wstate[id].mag = Custom.weapon(id).mag; wstate[id].reserve = Custom.weapon(id).reserve
		wstate[id].heat = 0.0; wstate[id].hot = false; wstate[id].hot_t = 0.0; wstate[id].cool_t = 0.0
	busy = 0.0; reload_t = 0.0; _reload_buf = 0.0; _auto_reload_t = -1.0; _reload_f = 0.0

## every gun's reserve filled by this part of it, never past full (2-1's supply for every fifty killed: Horde._supply, 1.102.0)
func supply(part: float) -> void:
	for id in Weapons.all_ids():
		var full := float(Custom.weapon(id).reserve)
		if is_finite(full): wstate[id].reserve = int(minf(full, float(wstate[id].reserve) + ceilf(full * part)))

## whether no gun you could take in hand now has a round left, in it or in reserve (1.109.0: with the pistol's 1,080 that can
## come about; till then its rounds had no end). Only blows are left then
func spent() -> bool:
	if none or post != null: return false
	return (slots if lock_to == "" else [lock_to]).all(func(id): return int(wstate[id].mag) + int(wstate[id].reserve) <= 0)

## where a shot's tracer and smoke start: the gun in your hands' own muzzle, where its view knows it (the machine gun's,
## turned in at the hip: main sets muzzle_at), else a point ahead of you, out to the right as the browser game's
var muzzle_at := Vector3.INF
func muzzle() -> Vector3:
	if muzzle_at.is_finite(): return muzzle_at
	var b := cam.global_basis
	return cam.global_position + (-b.z) * 0.7 + b.x * 0.16 * (1.0 - ads) + b.y * (-0.12 * (1.0 - ads) - 0.03 - 0.06 * ads)

## how hard a pellet strikes at t metres from your eye, as a part of its damage: the browser game's fall-off (1 to falloff[0]
## metres, down to 0.35 at falloff[1]), and the shotgun's close (1.79.0, the owner's: "산탄총은 근접했을때 치명적인 피해를 줘야
## 하는데 못 주고있어"): close[2] times within close[0] metres, back to 1 by close[1]
static func reach_mul(W: Dictionary, t: float, glass := false) -> float:   # (glass: through the elf's scope, none far off)
	var m := 1.0
	if W.has("falloff") and not glass: m *= lerpf(1.0, 0.35, clampf((t - float(W.falloff[0])) / (float(W.falloff[1]) - float(W.falloff[0])), 0.0, 1.0))
	if W.has("close"): m *= lerpf(float(W.close[2]), 1.0, clampf((t - float(W.close[0])) / (float(W.close[1]) - float(W.close[0])), 0.0, 1.0))
	return m

func current_spread() -> float:
	var W := w(); var mv := clampf(player.speed_xz / 6.0, 0.0, 1.4)
	var s: float = lerpf(W.spread, W.adsSpread, ads) + bloom + W.moveSpread * mv * (1.0 - ads * 0.6)
	if not player.grounded and not player.glide: s += 0.03   # (let down by the demon's wings you are as steady as on your feet, 1.107.0)
	return s / glass()   # (through the elf's scope: on the screen what it is to the bare eye)

## the rocket's lock: the enemy it may lock on to (Enemies.lockable) nearest the middle of the screen, within about 10 degrees,
## 200 m and in sight
func rocket_lock():
	var f := -cam.global_basis.z; var o := cam.global_position; var best = null; var best_a := 0.18 / glass(); var most := FarScope.REACH if lens.on else 200.0
	for e in enemies.list:
		if not enemies.lockable(e): continue
		var c: Vector3 = proj.rocket_centre(e); var v := c - o; var d := v.length()
		if d < 2.5 or d > most: continue
		var a := acos(clampf(v.dot(f) / d, -1.0, 1.0)) if not lens.on else maxf(0.0, atan2(v.cross(f).length(), v.dot(f)) - atan(maxf(e.R, e.H * 0.5) / d))   # (through the elf's scope a body is wide: anywhere on it is on it)
		if a >= best_a or not Phys.line_of_sight(o, c): continue
		best = e; best_a = a
	if sky != null: var up_ = sky.lock(o, f, best_a, SKY_FAR); if up_ != null: best = up_   # (최종장1: a drone or an aircraft, 1.110.0)
	return best

# ---------- the jab: V or the mouse's back button; 120 to the body, twice that to the head; it breaks crates ----------
## (in the toy room it is the 30 cm plastic ruler, with sounds of its own since 1.59.0 (tools/make_sounds.py): swung, toy_rswing;
## landing on a toy of plastic (the rush's fortresses of blocks too), toy_rslap; on a wind-up robot's tin (the rush's giant ones
## too), toy_rslap_tin; on a wooden toy box, toy_ruler)
## Before your own giant turret (1.102.0, HeroTower: what stage 6 finished as the dwarf leaves you) it is the dwarves' rune
## hammer: it gives the turret back a part of its health, and strikes what the jab would have, as hard
var ham := false   # this stroke (or the last) is the hammer's
func melee_start(target = null) -> void:
	if duel != null: duel.press(); return   # (1-3: another way to cut with the light-saber, 1.107.0)
	if post != null: post.leave(); switch_t = 0.0
	if melee_cd > 0.0 or none or busy > 0.0 or switch_t > 0.0 or player.out or fuse_t > 0.0 or throws.busy(): return   # (not with a fuse alight in your hands, nor throwing)
	melee_on = true; melee_t = 0.0; melee_cd = 0.62; _melee_hit = false; _melee_target = target
	ham = target == null and enemies != null and enemies.turret != null and enemies.turret.within()
	reload_t = 0.0; trigger = false; ads_held = false
	Snd.mine("rm_hammer" if ham else ("toy_rswing" if toy else "swing")); melee_landed = -1.0; melee_take = Snd.last_take; melee_pitch = Snd.last_pitch; melee_wall = false

## stage 5: throw one of your things (Throws: G the snap, T the soda can, Z the chalk eraser): not while you jab, change toys,
## light the bottle rocket's fuse or are out; a reload is let go of, your aim let down
func throw_start(k: String) -> bool:
	if not throws.ready_to(k) or melee_on or switch_t > 0.0 or busy > 0.0 or fuse_t > 0.0 or player.out: return false
	reload_t = 0.0; reload_half = false; _pump_t = -1.0; trigger = false; ads_held = false
	throws.start(k)
	return true

## stage 2 on a touch screen (an option in the settings, on at first): a zombie you knock down to the ground gets the aim turned
## onto its body and one shot straight at it, so it does not get up again (as a second shot within 3 s would), then the aim
## goes back to where it was. In the order they fell; not one behind a wall, out of the gun's reach, or more than 70 degrees
## off where you look; not with the grenade launcher or the rocket; while you reload or change guns it waits, as long as the
## body lies there
var aim_at := Callable()   # (a place) -> the yaw and pitch that put the crosshair on it, or Vector2.INF: from your eye (View3.aim_from)
var _cs = null; var _cs_phase := ""; var _cs_t := 0.0; var _cs_from := Vector2.ZERO; var _cs_home := Vector2.ZERO   # (yaw, pitch)
const CS_TURN := 0.16; const CS_BACK := 0.18
func _corpse_shot(dt: float) -> void:
	if not corpse_shot or not Store.undead(stage): enemies.downs.clear(); _cs_phase = ""; _cs = null; return
	match _cs_phase:
		"":
			enemies.downs = enemies.downs.filter(func(e): return _cs_lying(e))
			if enemies.downs.is_empty() or not _cs_ready(): return
			for i in enemies.downs.size():
				var e = enemies.downs[i]
				if _cs_sees(e):
					enemies.downs.remove_at(i); _cs = e; _cs_phase = "turn"; _cs_t = 0.0; _cs_from = Vector2(player.yaw, player.pitch); _cs_home = _cs_from; return
		"turn", "aim":
			if not _cs_lying(_cs) or not _cs_ready(): _cs_back(); return
			var want := _cs_aim(_cs)
			if _cs_phase == "turn":
				_cs_t += dt; var k := minf(1.0, _cs_t / CS_TURN); k = k * k * (3.0 - 2.0 * k)
				player.yaw = lerp_angle(_cs_from.x, want.x, k); player.pitch = lerpf(_cs_from.y, want.y, k)
				if _cs_t >= CS_TURN: _cs_phase = "aim"
			else:
				player.yaw = want.x; player.pitch = want.y
				if cooldown <= 0.0: fire((_cs_point(_cs) - cam.global_position).normalized()); _cs_back()
		"back":
			_cs_t += dt; var k2 := minf(1.0, _cs_t / CS_BACK); k2 = k2 * k2 * (3.0 - 2.0 * k2)
			player.yaw = lerp_angle(_cs_from.x, _cs_home.x, k2); player.pitch = lerpf(_cs_from.y, _cs_home.y, k2)
			if _cs_t >= CS_BACK: _cs_phase = ""; _cs = null
func _cs_back() -> void:
	_cs_phase = "back"; _cs_t = 0.0; _cs_from = Vector2(player.yaw, player.pitch)
## still lying there (it gets up from REVIVE on)
func _cs_lying(e) -> bool: return e != null and e.alive and e.downed and e.down_t < Enemies.REVIVE
func _cs_ready() -> bool:
	var W := w()
	return not none and post == null and busy <= 0.0 and not melee_on and switch_t <= 0.0 and reload_t <= 0.0 and st().mag > 0 and not player.out and player.stun_t <= 0.0 \
		and not W.get("grenade", false) and not W.get("rocket", false)
## the middle of the body on the ground: its biggest part
func _cs_point(e) -> Vector3:
	var best = e.down_parts[0]
	for p in e.down_parts:
		if float(p.r) > float(best.r): best = p
	return enemies.part_centre(e, best)
func _cs_sees(e) -> bool:
	var o := cam.global_position; var c := _cs_point(e); var v := c - o
	return v.length() <= reach(w()) and v.normalized().dot(-cam.global_basis.z) > cos(deg_to_rad(70.0)) and Phys.line_of_sight(o, c)
## the yaw and pitch that look at the body
func _cs_aim(e) -> Vector2:
	if aim_at.is_valid():   # (3인칭, 1.95.0: the camera behind you turned so that its crosshair comes onto the body)
		var q: Vector2 = aim_at.call(_cs_point(e))
		if q.is_finite(): return q
	var v := _cs_point(e) - cam.global_position; var l := maxf(v.length(), 0.001)
	return Vector2(atan2(-v.x, -v.z), clampf(asin(clampf(v.y / l, -1.0, 1.0)), -1.5, 1.5))

## touch: a crate within the jab's reach and not behind you, while you are not busy with anything else, is jabbed by itself
func _auto_crate() -> void:
	if not auto_jab or post != null or melee_on or melee_cd > 0.0 or none or busy > 0.0 or reload_t > 0.0 or switch_t > 0.0 or trigger or ads_held or ads > 0.05 or throws.busy(): return
	if not player.grounded or player.jet_on: return
	var o := cam.global_position; var fx_ := -sin(player.yaw); var fz := -cos(player.yaw); var best = null; var bd := Weapons.MELEE_REACH
	for c in world.crates:
		if c.dead or c.get("wall", false): continue   # crates only, not a brick figure's wall
		var b: Phys.Box = c.b
		var q := Vector3(clampf(o.x, b.minx, b.maxx), clampf(o.y, b.miny, b.maxy), clampf(o.z, b.minz, b.maxz)); var d := q.distance_to(o)
		var dx: float = c.x - player.pos.x; var dz: float = c.z - player.pos.z; var h := maxf(sqrt(dx * dx + dz * dz), 0.0001)
		if d < bd and (dx * fx_ + dz * fz) / h > 0.35 and Phys.line_of_sight(o, q): best = c; bd = d  # within about 70 degrees of straight ahead, and not through a wall
	if best != null: melee_start(best)

func _melee_update(dt: float) -> void:
	melee_cd = maxf(0.0, melee_cd - dt)
	if not melee_on: return
	melee_t += dt
	if not _melee_hit and melee_t >= (RealmLook.HAM_HIT if ham else 0.11): _melee_hit = true; _melee_strike()
	if melee_t >= (RealmLook.HAM_T if ham else Weapons.MELEE_T): melee_on = false

## a fan of short rays: the nearest body in reach wins (a head over a body at the same distance), else a crate. In stage 5,
## with neither, the ruler meets a wall or a piece of furniture in its middle rays (not the far side ones, so a wall beside
## you is not struck as you jab past it; not a mattress, which gives) and bends against it (1.79.0, the owner's: "30cm 자가
## 벽에맞으면 휘게해"): its blow lands there (RulerArt.flap_at, swing_t), with the sound of it on wood, or tin on metal
func _melee_strike() -> void:
	if _melee_target != null:
		var c = _melee_target; _melee_target = null
		if c.dead: return
		var at := Vector3(c.x, c.y + 0.6, c.z); world.damage_crate(c, 60, at); Snd.play("toy_ruler" if toy else "melee", 1.0, at); Snd.buzz(20); melee_landed = melee_t; return
	if ham and enemies.turret != null: enemies.turret.mend()
	var b := cam.global_basis; var f := -b.z; var o := cam.global_position; var best = null
	var wall_t := Weapons.MELEE_REACH; var wall_box: Phys.Box = null; var wall_at := Vector3.ZERO
	for ab in [[0, 0], [0.16, 0], [-0.16, 0], [0, -0.15], [0, 0.12], [0.3, -0.12], [-0.3, -0.12], [0, -0.32]]:
		var d: Vector3 = (f + b.x * ab[0] + b.y * ab[1]).normalized()
		Phys.raycast_static(o, d, Weapons.MELEE_REACH)
		var s_t := Phys.rh_t; var s_box := Phys.rh_box; var eh = enemies.raycast(o, d, s_t)
		if toy and not ham and s_box != null and s_t < wall_t and absf(float(ab[0])) < 0.2 and float(ab[1]) > -0.2 and s_box.kind != "bed": wall_t = s_t; wall_box = s_box; wall_at = o + d * s_t
		if eh != null:
			if best == null or not best.has("e") or eh.t < best.t - 0.15 or (eh.weak and not best.weak and eh.t < best.t + 0.15):
				best = {"e": eh.enemy, "t": eh.t, "weak": eh.weak, "mult": eh.mult, "bomb": eh.get("bomb", false), "d": d}
		elif best == null and s_box != null and s_box.kind == "wood" and s_box.ref != null and s_t < Weapons.MELEE_REACH: best = {"crate": s_box.ref, "t": s_t, "d": d}
		elif best == null and s_box != null and s_box.ref is Dictionary and (s_box.ref as Dictionary).has("struck") and s_t < Weapons.MELEE_REACH: best = {"struck": s_box.ref.struck, "t": s_t, "d": d, "tin": s_box.kind == "metal"}   # (a mode's own: the rush's robots (tin), fortresses (blocks))
	if best == null:
		if wall_box != null:   # (stage 5: the ruler on a wall, 1.79.0)
			melee_landed = melee_t; melee_wall = true; Snd.play("toy_rslap_tin" if wall_box.kind == "metal" else "toy_ruler", 1.0, wall_at); Snd.buzz(20)
		return
	var hit: Vector3 = o + best.d * best.t; melee_landed = melee_t   # (it lands: on a toy, a crate, a mode's own)
	var slap := toy and not ham   # (the ruler's own sounds)
	if best.has("crate"): world.damage_crate(best.crate, 60, hit); Snd.play("toy_ruler" if slap else "melee", 1.0, hit); Snd.buzz(20); return
	if best.has("struck"):
		if (best.struck as Callable).call(Weapons.MELEE_DMG, hit, "you", false): _say(hitmark, [false, false]); player.shake = maxf(player.shake, 0.12)
		Snd.play(("toy_rslap_tin" if best.tin else "toy_rslap") if slap else "melee_metal", 1.0, hit); Snd.buzz(20); return
	var e = best.e; var killed := false
	if best.bomb and e.alive: enemies.blow_vest(e, best.d); killed = true
	else: enemies.cause = "ruler" if toy else ""; enemies.yours = true; killed = enemies.damage(e, Weapons.MELEE_DMG * (2.0 if best.weak else float(best.mult)), hit, best.d, best.weak); enemies.cause = ""; enemies.yours = false
	if e.alive and not e.boss: e.vel.x += best.d.x * 4.0; e.vel.z += best.d.z * 4.0   # and a shove
	var landed := ("toy_rslap_tin" if e.type == "rc" else "toy_rslap") if slap else ("melee_metal" if e.robot or e.type == "rc" else "melee")   # (the ruler on a toy: a wind-up robot is tin)
	_say(hitmark, [killed, best.weak]); Snd.play(landed, 1.0, hit); player.shake = maxf(player.shake, 0.12); Snd.buzz(30)

# ---------- the machine gun's heat (1.34.0, the owner's rule; 100°C since 1.45.0, 120 before) ----------
## every shot heats it HEAT_SHOT degrees; at HEAT_MAX it jams for JAM_T seconds (the browser game's six: the time an overheated
## gun gave in by itself there), neither firing nor reloading, smoking; off the trigger it cools HEAT_COOL degrees a second (so it is
## cold again before the jam is over); a change of guns and it is cold at once, jam and all. (The browser game heated it 1/240 a shot,
## cooled it a fifth a second, and overheated it only once a full box was emptied in one go.) s.heat stays the share of HEAT_MAX
const HEAT_MAX := 100.0; const HEAT_SHOT := 1.0; const HEAT_COOL := 40.0; const JAM_T := 6.0
var _heat_cur := ""   # (the gun in hand when the heat was last seen to: another since, and the machine gun is cold)
func _hot() -> Dictionary: return st() if post != null else wstate.lmg   # (whose heat: the machine gun's, or that of 2-N's gun you are at)
func heat_deg() -> float: return float(_hot().heat) * HEAT_MAX
func jam_all() -> float: return float(w().get("jam", JAM_T)) if post != null else JAM_T
func jam_left() -> float: return maxf(0.0, jam_all() - float(_hot().hot_t)) if _hot().hot else 0.0
func warm() -> bool: return not none and (cur == "lmg" or post != null) and (float(_hot().heat) > 0.0 or _hot().hot)   # (the heat bar is up while it is)
## a gun that stays where it is (2-N) cools by the same rule at its own pace, whether you are at it or not: true as its jam ends
static func cool(s: Dictionary, W: Dictionary, dt: float) -> bool:
	var over := false; s.cool_t -= dt
	if s.hot:
		s.hot_t += dt
		if s.hot_t >= float(W.get("jam", JAM_T)): s.hot = false; s.hot_t = 0.0; over = true
	if s.cool_t <= 0.0: s.heat = maxf(0.0, float(s.heat) - dt * float(W.get("cool", HEAT_COOL)) / HEAT_MAX)
	s.smoke_t = 2.5 if s.hot else maxf(0.0, float(s.smoke_t) - dt)
	return over
func _heat_shot(W: Dictionary, s: Dictionary) -> void:
	s.heat = minf(1.0, s.heat + float(W.get("heat_shot", HEAT_SHOT)) / HEAT_MAX); s.cool_t = maxf(0.15, float(W.rate) * 3.0)   # (it cools only between bursts, never between two shots of one, at any frame rate)
	if s.heat >= 1.0 - 1e-6 and not s.hot:
		s.hot = true; s.hot_t = 0.0; Snd.mine("hiss"); Snd.buzz(120)
		if post != null: _say(banner, ["기관총 과열", "%d초 동안 쏠 수 없습니다 · 그동안 다른 포대나 들고 온 총으로" % roundi(float(W.get("jam", JAM_T))), 2.2]); return
		_say(banner, ["기관총 과열", "%d°C · %d초 동안 쏠 수 없습니다 · 다른 총으로 바꾸면 바로 식습니다" % [roundi(HEAT_MAX), roundi(JAM_T)], 2.6])

## the machine gun jammed: what is said when you try it
func _jammed_hint() -> void:
	if post != null: _say(hint, ["기관총 과열 · %.1f초 뒤에 다시 쏠 수 있습니다" % jam_left(), 1.0]); return
	_say(hint, ["기관총 과열 · %.1f초 뒤에 다시 쏠 수 있습니다 · 다른 총으로 바꾸면 바로 식습니다" % jam_left(), 1.0])

func _heat_update(dt: float) -> void:
	if post != null and cool(st(), w(), dt) and auto_reload and int(st().mag) == 0: start_reload()   # (as the machine gun's below)
	var s: Dictionary = wstate.lmg
	if cur != _heat_cur:   # another gun in the hands: the machine gun is cold again, jam and all
		_heat_cur = cur; s.heat = 0.0; s.hot = false; s.hot_t = 0.0; s.cool_t = 0.0
	var k: float = Caldera.COOL_K if world != null and world.altar != null and world.altar.cooling(player.pos) else 1.0   # (6-B: the cooling circle cools it half as fast again)
	if s.hot:
		s.hot_t += dt * k
		if s.hot_t >= JAM_T:
			s.hot = false; s.hot_t = 0.0
			# (when the box's last shot is the one that jams it (1.43.3, the box of 120 and the jam at 120; since 1.45.0 the jam comes at 100,
			# so a box with 100 or fewer left): the reload an emptied gun takes by itself, that the jam held back, comes now)
			if auto_reload and cur == "lmg" and int(s.mag) == 0: start_reload()
	s.cool_t -= dt
	if s.cool_t <= 0.0: s.heat = maxf(0.0, s.heat - dt * k * HEAT_COOL / HEAT_MAX)
	s.smoke_t = 2.5 if s.hot else maxf(0.0, s.smoke_t - dt)

# ---------- firing ----------
func fire(exact = null) -> void:   # exact: a direction to send the shot along as it is (no spread, no aim help): the corpse shot
	var W := w(); var s := st()
	if none or busy > 0.0 or melee_on or switch_t > 0.0 or reload_t > 0.0 or cooldown > 0.0 or player.out or throws.busy(): return
	if world.altar != null and world.altar.climbing(): return   # (6-B: both hands on a soul chain)
	if player.sprinting: player.sprint_lock = 0.25
	if W.get("heat", false) and s.hot:   # (the machine gun jammed with heat: a dry click, and how long it has left)
		Snd.mine("empty"); cooldown = 0.4; _jammed_hint(); return
	if s.mag <= 0:
		Snd.mine("empty"); cooldown = 0.3
		if s.reserve > 0: start_reload()
		elif not spent(): _say(hint, ["탄약 없음 · 다른 총으로", 2.0])   # (no shop in a fight since 1.76.0, so no "상점에서 채우거나"; not one round left in any: Hud says what is left to do)
		return
	s.mag -= 1; cooldown = W.rate / player.haste - _late; _late = 0.0; shots += 1; since_shot = 0.0; shot_by = cur; var hit_snd := false
	if post != null: post.fired()
	shot_ages.insert(0, 0.0)
	if shot_ages.size() > LaserArt.CASES: shot_ages.resize(LaserArt.CASES)
	var lz := cur == "laser"   # 응애's laser pointer rifle (1.54.0): a bolt of green light, and where it strikes it burns (_laser_hit)
	if lz: _charge_t = W.rate + 0.06
	if W.get("heat", false): _heat_shot(W, s)
	if not Snd.quiet: enemies.noise(cam.global_position, 42.0 * float(W.get("noise", 1.0)))   # a suppressor carries less far (and 바람걸음 leaves nothing to hear, 1.107.0)
	if toy and W.get("rocket", false):   # stage 5's bottle launcher: the hammer falls, the flint wheel lights the fuse, and the rocket goes off when it has burnt down (_launch)
		fuse_t = BottleArt.LAUNCH; Snd.mine("toy_shot_rocket"); Snd.mine("toy_flint")
		if auto_reload and s.mag == 0 and s.reserve > 0: _auto_reload_t = BottleArt.LAUNCH + 0.26; _auto_reload_for = cur
		return
	var spr := current_spread() if exact == null else 0.0; var muz := muzzle(); var far_r := reach(W)
	var b := cam.global_basis; var f: Vector3 = -b.z if exact == null else exact; var right := b.x; var up := b.y; var o := cam.global_position
	if exact == null and (look_mode == "touch" or _auto) and not W.get("grenade", false) and not W.get("rocket", false):   # (a finger's shot, or auto-fire's, which fires at what is near the crosshair, not only on it)
		enemies.skip_calm = true   # (the aim help does not pull your shot onto a zebra, or an animal you have tamed: Enemies.calm)
		var ad = enemies.assist(o, f, (0.03 if ads > 0.5 else 0.045) / glass(), far_r)
		enemies.skip_calm = false
		if ad == null and sky != null: ad = sky.assist(o, f, (0.03 if ads > 0.5 else 0.045) / glass(), up_to(far_r))
		if ad != null: f = ad
	var hit_any := false; var killed := false; var head := false
	var dart: bool = toy and cur == "rifle" and fx != null   # (stage 5's blaster: a dart takes its shot there, Darts)
	var tack: bool = toy and cur == "sniper" and fx != null   # (stage 5's crossbow: a tack takes its shot there, through the ring sight's hole, Tacks)
	var pdart: bool = toy and cur == "pistol" and fx != null   # (stage 5's dart pistol: its dart takes its shot there, PistolDarts, 1.63.0)
	var pcol := dart_col
	if W.get("grenade", false):
		var a := randf() * TAU; var rr := sqrt(randf()) * spr
		if lens.on: proj.grenade(muz, ((lens.at - muz).normalized() + right * cos(a) * rr + up * sin(a) * rr).normalized(), W, true)   # (through the elf's scope: straight to what is under its cross)
		else: proj.grenade(muz, (f + right * cos(a) * rr + up * (sin(a) * rr + 0.05)).normalized(), W)
	elif W.get("rocket", false):
		# the rocket takes the enemy nearest the crosshair with it; with nothing marked it flies straight
		proj.rocket(muz, (f + up * 0.01).normalized() if not lens.on else (lens.at - muz).normalized(), W, rocket_lock(), lens.on)
	else:
		var heads := {}   # (1.121.0 the zombies this one shot has struck in the head: [where, the way it went])
		for k in int(W.pellets):   # (shot spreads evenly over its circle; the toy flamethrower's fire is thickest in the middle of its cone)
			var a := randf() * TAU; var rr := (randf() if W.get("flame", false) else sqrt(randf())) * spr
			var d := (f + right * cos(a) * rr + up * sin(a) * rr).normalized()
			var s_hit := Phys.raycast_static(o, d, far_r)
			var s_t := Phys.rh_t; var s_box := Phys.rh_box; var s_n := Phys.rh_n
			if W.get("flame", false) and k < Fx.FIRE_PER and fx:   # the toy flamethrower's fire: four balls a shot, one after another, near the middle of the cone (a jet), out as far as it burns or to a wall (on an enemy too); smoke every other shot
				var fd := (f + (d - f) * 0.35).normalized(); var f_t: float = Phys.rh_t if Phys.raycast_static(o, fd, W.range) else float(W.range)
				fx.torch_flame(muz, fd, maxf(0.5, f_t - (muz - o).dot(fd)), k * float(W.rate) / Fx.FIRE_PER, k == 0 and shots % 2 == 0)
			var eh = enemies.raycast(o, d, s_t)
			var up_ = sky.ray(o, d, s_t if s_hit else up_to(s_t)) if sky != null else null
			if up_ != null and (eh == null or up_.t < eh.t):   # (최종장1: a drone, an aircraft or a man under his parachute)
				var at: Vector3 = o + d * up_.t; hit_any = true; if sky.by_hand(up_.f, W.dmg * reach_mul(W, up_.t, lens.on), at): killed = true
				if k < 3 and fx and lz: fx.laser_bolt(muz, at, true)
				elif k < 3 and fx: fx.tracer(muz, at, lens.thin(o.distance_to(at)))
				continue
			var sp_at = enemies.robots.mite.shoot_spike(o, d, eh.t if eh != null else s_t) if enemies.robots.mite != null and not enemies.robots.mite.spikes.is_empty() else null
			if sp_at != null:   # (4-3: one of 응애's spike missiles in the shot's way, nearer than whatever else: it is shot down, 1.40.0)
				hit_any = true
				if k < 3 and fx and lz: fx.laser_bolt(muz, sp_at, true)
				elif k < 3 and fx: fx.tracer(muz, sp_at, lens.thin(o.distance_to(sp_at)))
				continue
			if eh != null:
				var at: Vector3 = o + d * eh.t
				var dmg: float = W.dmg * ((eh.enemy.head_x if eh.enemy.head_x > 0.0 else float(W.head)) if eh.weak else float(eh.mult))
				dmg *= reach_mul(W, eh.t, lens.on)   # (the fall-off far off; the shotgun's twice as hard up close, 1.79.0)
				var amp := world.altar.amp_ray(o, d, eh.t) if world.altar != null else 1.0   # (6-B: through a hellfire ring: a fifth harder, and it burns)
				dmg *= amp
				if (dart or tack or pdart) and not eh.get("bomb", false):   # (the dart or the tack follows it to where its mark has gone; what the shot does there waits for it: _dart_on, _tack_on, _pdart_on)
					var de: Enemies.Foe = eh.enemy; var off: Vector3 = at - de.pos; var dd := d; var dm := dmg; var wk: bool = eh.weak
					if dart: darts.launch(muz, at, d, func(): return de.pos + off if de.alive else null, -d, func(p: Vector3) -> int: return _dart_on(de, dm, p, dd, wk))
					elif tack: tacks.launch(muz, at, d, func(): return de.pos + off if de.alive else null, -d, func(p: Vector3) -> int: return _tack_on(de, dm, p, dd, wk))
					else: pdarts.launch(muz, at, d, func(): return de.pos + off if de.alive else null, -d, func(p: Vector3) -> int: return _pdart_on(de, dm, p, dd, wk), pcol)
					continue
				if eh.get("bomb", false) and eh.enemy.alive: enemies.blow_vest(eh.enemy, d); killed = true
				else:
					enemies.cause = cur if toy else ""; enemies.yours = true; enemies.sure = W.get("sure", false)   # (stage 5: what the toy in hand leaves on what it hits)
					if enemies.damage(eh.enemy, dmg, at, d, eh.weak): killed = true
					if W.has("pierce") and _pierce(o, d, eh.t, s_t, W, eh.enemy): killed = true
					enemies.cause = ""; enemies.yours = false; enemies.sure = false
					if eh.weak and eh.enemy.zb != null: heads[eh.enemy] = [at, d]
				if (W.get("flame", false) or amp > 1.0) and eh.enemy.alive: enemies.ignite(eh.enemy)   # and sets it alight: it burns on for a while
				hit_any = true
				if eh.weak or int(eh.part.get("skull", -1)) >= 0: head = true   # (2-2: one of the giant's two hundred burst)
				if toy: hit_snd = _toy_hit(muz, at, k, hit_snd, -d)
				elif lz: hit_snd = _laser_hit(muz, at, hit_snd, -d)
				elif k < 3 and fx: fx.tracer(muz, at, lens.thin(at.distance_to(o)))
				if not toy and not lz and not hit_snd and (eh.enemy.zb != null or eh.enemy.big != null or Blood.of(eh.enemy)): hit_snd = true; Snd.play("zombie_hit" if eh.enemy.zb != null or eh.enemy.big != null else "beast_hit", 1.0, at, true)   # (stage 2: the wet smack of a bullet into a zombie, once a shot however many pellets land; its own take, 1.84.0. Stage 3's animals theirs, 1.99.0)
			else:
				var at := o + d * s_t
				if s_hit and world.ship != null: at = world.ship.struck(o, d, s_t, s_n, s_box); s_n = Phys.rh_n   # (stage 4, 1.107.0: on the ship as it is drawn, a window's pane, a rib, the slope at a wall's foot)
				if k == 0 and world.wood != null: world.wood.shot_by(o, d, s_t)   # (stage 6-1: a shot that misses sets the lanterns by its way swinging)
				if k == 0 and world.toy is ToyKitchen: (world.toy as ToyKitchen).water.shot(o, d, s_t)   # (5-1, 1.97.0: a shot into the sink's water)
				if k == 0 and world.altar != null: world.altar.shot_by(o, d, s_t)   # (6-B: a brazier knocked over, a cap burst, a cactus shattered)
				if dart or tack or pdart:   # (the dart or the tack to what the shot meets: a crate, the rush's robots and forts struck as it gets there, _dart_at, _tack_at, _pdart_at)
					var sb: Phys.Box = s_box if s_hit else null; var sh := s_hit; var sn := s_n
					if ToyRoom.rug_ray(o, d, s_t): at = o + d * Phys.rh_t; sn = Phys.rh_n; sb = null; sh = true   # (down through the rug's pile: it meets the pile's top as you see it, or its edge, and stays there, 1.63.1)
					if dart: darts.launch(muz, at, d, Callable(), sn if sh else -d, func(p: Vector3) -> int: return _dart_at(sb, sh, p))
					elif tack: tacks.launch(muz, at, d, Callable(), sn if sh else Vector3.ZERO, func(p: Vector3) -> int: return _tack_at(sb, sh, p))
					else: pdarts.launch(muz, at, d, Callable(), sn if sh else Vector3.ZERO, func(p: Vector3) -> int: return _pdart_at(sb, sh, p), pcol)
					continue
				if s_hit and s_box != null and s_box.kind == "wood" and s_box.ref != null: world.damage_crate(s_box.ref, W.dmg, at)
				if s_hit and s_box != null and s_box.ref is Dictionary and (s_box.ref as Dictionary).has("struck") and (s_box.ref.struck as Callable).call(W.dmg, at, "you", false): hit_any = true   # (the rush's robots, fortresses)
				if s_hit and k < 4 and s_box != null and s_box.kind == "metal" and randf() < 0.5: Snd.play("metal", 1.0, at)
				if s_hit and k < 4 and fx and not toy and not lz:   # where it struck: sparks (more off metal), a little dust (more off concrete)
					fx.sparks(at, 6 if (s_box != null and s_box.kind == "metal") else 3, [0.9, 0.7, 0.45] if (s_box != null and s_box.kind == "wood") else [1.0, 0.78, 0.45], 3.2)
					fx.puff(at, 1, 0.5 if (s_box != null and s_box.kind == "concrete") else 0.3, 0.25)
				if s_hit and fx and not toy and not lz: fx.decal(at, s_n)
				if toy:
					if not W.get("flame", false): hit_snd = _toy_hit(muz, at, k, hit_snd if s_hit else true, s_n if s_hit else Vector3.ZERO, s_hit)
				elif lz: hit_snd = _laser_hit(muz, at, hit_snd if s_hit else true, s_n if s_hit else Vector3.ZERO, s_hit)
				elif k < 3 and fx: fx.tracer(muz, at, lens.thin(at.distance_to(o)))
		for z: Enemies.Foe in heads:   # (some of the shot in its head, and the pellet that felled it in its body: that is its head shot off all the same, and it does not get up again)
			if z.alive and z.downed: enemies.yours = true; killed = enemies.damage(z, 1.0, heads[z][0], heads[z][1], true) or killed; enemies.yours = false
		if toy and cur == "shotgun": _water_jet(muz, o, f, W)
	if hit_any: hits += 1; _say(hitmark, [killed, head])
	_kick(W)
	player.push(f, cur)   # (4-3 without gravity: the kick pushes you back the other way)
	_jolt(W)
	Snd.mine(("toy_shot_" + cur) if toy else ("shot_" + W.sound))
	if not toy and not lz and fx and ads < 0.5: fx.glow(muz, f * 2.0 + Vector3(0, 0.4, 0), 0.5, 0.05, 0.18, Color(0.35, 0.33, 0.32, 0.35), -0.5, 3.0)   # gun smoke (none down the sights; the laser rifle's own: LaserArt.smoke)
	var bolt: bool = W.get("scope", false) and not W.auto   # (a bolt to work after each shot: the sniper rifle's; not the laser rifle, whose scope sits on a gun firing bursts)
	if (W.pellets > 1 or bolt) and not (toy and cur in ["sniper", "shotgun"]): _pump_t = (0.52 if bolt else 0.28)   # (stage 5's crossbow is drawn again by your hand, the water gun's pump worked by it, their sounds as it goes: Toys.SHOT_SND)
	if auto_reload and s.mag == 0 and s.reserve > 0: _auto_reload_t = 0.26; _auto_reload_for = cur
	if not calm and not player.firm: player.shake = maxf(player.shake, shot_shake(cur, W, toy))

## a round of 2-N's guns goes on through the one it struck (first, t metres off) into those behind, a little weaker for each, and
## strikes each once (its arm, then its chest behind it): whether it felled one of them
func _pierce(o: Vector3, d: Vector3, t: float, most: float, W: Dictionary, first: Enemies.Foe) -> bool:
	var felled := false; var dmg: float = W.dmg; var struck := [first]
	while struck.size() <= int(W.pierce):
		t += 0.6; var eh = enemies.raycast(o + d * t, d, most - t)
		if eh == null: break
		t += float(eh.t)
		if struck.has(eh.enemy): continue
		struck.push_back(eh.enemy); dmg *= 0.85
		if enemies.damage(eh.enemy, dmg * (float(W.head) if eh.weak else float(eh.mult)), o + d * t, d, eh.weak): felled = true
	return felled

## how hard a shot shakes the view (1.74.0, the skill's weight per action: until then 0.18 for a shotgun or a bolt and 0.05
## for the rest, so the rocket launcher's was the pistol's): the player's trauma, of which the view shakes the square (Player.feel)
const SHOT_SHAKE := {"pistol": 0.06, "smg": 0.05, "rifle": 0.07, "lmg": 0.09, "shotgun": 0.18, "sniper": 0.18, "rocket": 0.26, "gl": 0.2, "flame": 0.03, "laser": 0.04, "hmg": 0.11, "hmg2": 0.09, "gpmg": 0.06}
static func shot_shake(id: String, W: Dictionary, toy: bool) -> float:
	var v: float = SHOT_SHAKE.get(id, 0.18 if int(W.get("pellets", 1)) > 1 else 0.05)
	return v * (0.6 if toy else 1.0)

## a shot's kick on the view: it jumps up (part of it to stay) and a little aside. Not in 이지모드 on a computer (calm, 1.70.0):
## there the view stays where you hold it and does not shake; the gun still kicks in your hands
## (nor under 전쟁의 포효, 1.107.0, the owner's "총기 반동없음": then the gun does not kick in your hands either, _jolt)
func _kick(W: Dictionary) -> void:
	if calm or player.firm: return
	var rk: float = W.recoil * (1.0 - ads * 0.35) / glass()
	player.recoil_pitch += rk; player.pitch += rk * 0.55; player.yaw += randf_range(-1, 1) * rk * 0.35

## ...and on the gun: back and up in your hands, its next shots a little wider; its flash
func _jolt(W: Dictionary) -> void:
	flash_t = 0.045
	if player.firm: return
	kick_z += W.kick; kick_rot += W.kick * 1.6; bloom = minf(bloom + W.bloom, 0.05)

## the bottle launcher's rocket off out of its muzzle, its fuse burnt down: where you aim now (the enemy nearest the crosshair
## taken with it, as the rocket launcher's), and its kick
func _launch() -> void:
	fuse_t = 0.0
	var W := Custom.weapon("rocket"); var b := cam.global_basis; var f := -b.z; var muz := muzzle()
	proj.rocket(muz, (f + b.y * 0.01).normalized(), W, rocket_lock())
	_kick(W)
	player.push(f, "rocket")
	_jolt(W)
	if not calm and not player.firm: player.shake = maxf(player.shake, 0.12)

## what a toy's shot looks and sounds like where it lands (nrm: the way out of what it struck, none in the open air; mark:
## a wall or the floor, not an enemy); returns whether the landing sound has been played for this shot
func _toy_hit(muz: Vector3, at: Vector3, k: int, played: bool, nrm := Vector3.ZERO, mark := false) -> bool:
	if cur == "shotgun":   # (the water gun's stream out to it: its splash, the place left wet and the sound as it lands, Squirts)
		var snd := not played and nrm.length_squared() > 0.5
		squirts.launch(muz, at, nrm, mark, k < 4, snd)
		return played or snd
	if fx:
		match cur:
			"smg": fx.streak(muz, at, Color(1.0, 0.9, 0.6, 0.6), 0.012, 0.05)
			"lmg": bands.launch(muz, at, (at - muz).normalized() if at.distance_squared_to(muz) > 1e-8 else -cam.global_basis.z, nrm)   # (the band the top barrel let go: Bands)
	if not played and ResourceLoader.exists("res://sounds/toy_hit_%s.wav" % cur): Snd.play("toy_hit_" + cur, 1.0, at)
	return true

## the water gun's jet (Squirts, its spray the shot's pellets): out from its nozzle along your aim to whatever is there (an
## enemy, a wall, the floor), to splash there and leave it wet
func _water_jet(muz: Vector3, o: Vector3, f: Vector3, W: Dictionary) -> void:
	var t := float(W.range); var n := Vector3.ZERO; var mark := false
	if Phys.raycast_static(o, f, t): t = Phys.rh_t; n = Phys.rh_n; mark = true
	var eh = enemies.raycast(o, f, t)
	if eh != null: t = eh.t; n = -f; mark = false
	squirts.launch(muz, o + f * t, n, mark, true, false, true)

## 응애's laser pointer rifle (1.53.0's toy, a gun of its own since 1.54.0): its green bolt out to where the shot went, and
## where it strikes it burns (nrm: the way out of what it struck; mark: a wall or the floor, scorched); returns whether the
## burning's sound has been played for this shot
func _laser_hit(muz: Vector3, at: Vector3, played: bool, nrm := Vector3.ZERO, mark := false) -> bool:
	if fx:
		fx.laser_bolt(muz, at, true)
		if nrm != Vector3.ZERO: fx.burn(at, nrm, mark, true)
	if not played: Snd.play("laser_hit", 1.0, at)
	return true

## stage 5's blaster: its dart gets to the enemy it was sent at (p: where its mark is now): the shot's damage, its mark and
## its sound, if the enemy is still there to take it (else the dart flies on past); what it struck (Darts)
func _dart_on(e: Enemies.Foe, dmg: float, p: Vector3, d: Vector3, weak: bool) -> int:
	if not e.alive or not enemies.list.has(e): return 0
	enemies.cause = "rifle"; enemies.yours = true
	var killed := enemies.damage(e, dmg, p, d, weak)
	enemies.cause = ""; enemies.yours = false
	hits += 1; _say(hitmark, [killed, weak])
	Snd.play("toy_hit_rifle", 1.0, p)
	return Darts.ON
## ...its dart gets to what else the shot met (struck: something, not the open air): a crate takes the damage, the rush's
## robots and forts theirs; the soft knock of foam on it
func _dart_at(box: Phys.Box, struck: bool, p: Vector3) -> int:
	if not struck: return 0
	var dmg: float = Custom.weapon("rifle").dmg
	if box != null and box.kind == "wood" and box.ref != null: world.damage_crate(box.ref, dmg, p)
	if box != null and box.ref is Dictionary and (box.ref as Dictionary).has("struck") and (box.ref.struck as Callable).call(dmg, p, "you", false): hits += 1; _say(hitmark, [false, false])
	Snd.play("toy_hit_rifle", 1.0, p)
	return Darts.HARD

## stage 5's crossbow (1.54.0): its tack gets to the enemy it was sent at (p: where its mark is now): the shot's damage,
## its mark and its sound, if the enemy is still there to take it (else the tack flies on past); what it struck (Tacks)
func _tack_on(e: Enemies.Foe, dmg: float, p: Vector3, d: Vector3, weak: bool) -> int:
	if not e.alive or not enemies.list.has(e): return 0
	enemies.cause = "sniper"; enemies.yours = true
	var killed := enemies.damage(e, dmg, p, d, weak)
	enemies.cause = ""; enemies.yours = false
	hits += 1; _say(hitmark, [killed, weak])
	Snd.play("toy_hit_sniper", 1.0, p)
	return Tacks.ON
## ...its tack gets to what else the shot met (struck: something, not the open air): a crate takes the damage and the tack
## glances off it, so do the rush's robots and forts; a wall, the floor or the furniture it goes into, its needle's 'tk'
func _tack_at(box: Phys.Box, struck: bool, p: Vector3) -> int:
	if not struck: return 0
	var dmg: float = Custom.weapon("sniper").dmg; var off := false
	if box != null and box.kind == "wood" and box.ref != null: world.damage_crate(box.ref, dmg, p); off = true
	if box != null and box.ref is Dictionary and (box.ref as Dictionary).has("struck"):
		off = true
		if (box.ref.struck as Callable).call(dmg, p, "you", false): hits += 1; _say(hitmark, [false, false])
	Snd.play("toy_hit_sniper" if off else "toy_xtick", 1.0, p)
	return Tacks.GLANCED if off else Tacks.HARD

## stage 5's dart pistol (1.63.0): its dart gets to the enemy it was sent at (p: where its mark is now): the shot's damage,
## its mark and its sound, if the enemy is still there to take it (else the dart flies on past); what it struck (PistolDarts)
func _pdart_on(e: Enemies.Foe, dmg: float, p: Vector3, d: Vector3, weak: bool) -> int:
	if not e.alive or not enemies.list.has(e): return 0
	enemies.cause = "pistol"; enemies.yours = true
	var killed := enemies.damage(e, dmg, p, d, weak)
	enemies.cause = ""; enemies.yours = false
	hits += 1; _say(hitmark, [killed, weak])
	Snd.play("toy_hit_pistol", 1.0, p)
	return PistolDarts.ON
## ...its dart gets to what else the shot met (struck: something, not the open air): a crate takes the damage and the dart
## glances off it, so do the rush's robots and forts; a wall, the floor or the furniture it goes into, the thunk of its
## point going in (a dart into a dartboard)
func _pdart_at(box: Phys.Box, struck: bool, p: Vector3) -> int:
	if not struck: return 0
	var dmg: float = Custom.weapon("pistol").dmg; var off := false
	if box != null and box.kind == "wood" and box.ref != null: world.damage_crate(box.ref, dmg, p); off = true
	if box != null and box.ref is Dictionary and (box.ref as Dictionary).has("struck"):
		off = true
		if (box.ref.struck as Callable).call(dmg, p, "you", false): hits += 1; _say(hitmark, [false, false])
	Snd.play("toy_hit_pistol" if off else "toy_dstick", 1.0, p)
	return PistolDarts.GLANCED if off else PistolDarts.HARD

func start_reload() -> void:
	var W := w(); var s := st()
	if W.get("heat", false) and s.hot: _jammed_hint(); return
	if none or busy > 0.0 or melee_on or reload_t > 0.0 or switch_t > 0.0 or s.mag >= W.mag or s.reserve <= 0 or fuse_t > 0.0 or throws.busy(): return   # (the rocket still in the bottle, its fuse alight: not yet)
	reload_t = W.reload; reload_half = false; _reload_f = 0.0
	if not toy and cur != "laser" and post == null: Snd.mine("reload0")   # (the laser rifle's steps have their own: LaserArt.RELOAD_SND)

## R, the reload button, the pad's: a reload now if the hands are free; asked while they are busy (a jab, a swap, a throw,
## the rocket's fuse), it waits for them EDGE_BUF and begins as soon as they are (1.74.0, the skill's input buffer: until
## then such a press was lost). A full magazine or no rounds left is no reason to wait
func want_reload() -> void:
	start_reload()
	var jammed: bool = w().get("heat", false) and st().hot   # (the hot machine gun says so once, start_reload: no reload waits on it)
	if reload_t <= 0.0 and not jammed and (busy > 0.0 or melee_on or switch_t > 0.0 or fuse_t > 0.0 or throws.busy()): _reload_buf = EDGE_BUF

func _finish_reload() -> void:
	var W := w(); var s := st()
	var take: float = minf(W.mag - s.mag, s.reserve)
	s.mag += int(take)
	if s.reserve != INF: s.reserve -= int(take)

func switch_to(id) -> void:
	if lock_to != "" and id != lock_to and id != null:
		_say(hint, ["건전지를 든 동안은 다트 권총과 30cm 자만 쓸 수 있습니다", 1.6]); return
	if post != null:   # (2-N: a slot's key at one of its guns: off it, and that one up)
		if id == null or not slots.has(id): return
		post.leave(); switch_t = 0.0
	if id == null or not slots.has(id) or id == cur or switch_t > 0.0 or busy > 0.0 or melee_on or throws.busy(): return   # (not in the middle of a jab or a throw)
	if fuse_t > 0.0: _launch()   # (a lit fuse does not wait: the rocket goes as you put the launcher away)
	reload_t = 0.0; _pump_t = -1.0; _charge_t = -1.0; pending = id; switch_t = 0.36; Snd.mine("reload0")   # (the gun put away does not pump after it)

## straight to this gun, whatever you were doing with the one in hand (the battery comes into your arms)
func force_to(id: String) -> void:
	if not slots.has(id): return
	if fuse_t > 0.0: _launch()
	melee_on = false; reload_t = 0.0; trigger = false; ads_held = false; _reload_buf = 0.0
	if cur == id and pending == null: return
	pending = id; switch_t = 0.36; Snd.mine("reload0")

func switch_slot(i: int) -> void:
	if i < loadout.size(): switch_to(loadout[i])

func cycle(step: int) -> void:
	var n := slots.size()
	if n < 2 or post != null: return
	var at := slots.find(pending if pending != null else cur)
	switch_to(slots[(at + step + n) % n])

func update(dt: float) -> void:
	var qt := dt * player.haste   # (전쟁의 포효, 1.107.0: what a shot, a blow and a throw take goes by half as fast again; a reload as ever)
	time += dt; since_shot += qt
	if duel != null: duel.you(dt); lens.step(dt, self); return   # (1-3: no gun, the light-saber alone, 1.107.0, the owner's: "주인공은 광선검밖에 못씀")
	for i in shot_ages.size(): shot_ages[i] += dt
	while not shot_ages.is_empty() and shot_ages[shot_ages.size() - 1] > 1.0: shot_ages.resize(shot_ages.size() - 1)
	_rooted()
	if cam != null: darts.eye = cam.global_position; tacks.eye = cam.global_position; bands.eye = cam.global_position; squirts.eye = cam.global_position; pdarts.eye = cam.global_position
	darts.update(dt); tacks.update(dt); bands.update(dt); squirts.update(dt); pdarts.update(dt)
	throws.root = fx; throws.cam = cam; throws.player = player; throws.enemies = enemies; throws.proj = proj; throws.fx = fx; throws.hitmark = hitmark
	if cam != null: throws.eye = cam.global_position
	throws.update(dt)
	var W := w()
	_auto_crate(); _melee_update(qt); _heat_update(dt)
	var cd0 := cooldown; cooldown = maxf(0.0, cooldown - dt); _late = 0.0
	if cd0 > 0.0 and cooldown <= STEADY_EPS: cooldown = 0.0; _late = clampf(dt - cd0, 0.0, dt)   # (its wait ran out partway through this frame: _late)
	_corpse_shot(dt)
	bloom = maxf(0.0, bloom - dt * (0.02 if (trigger and W.auto) else 0.09))
	if _pump_t > 0.0:
		_pump_t -= qt
		if _pump_t <= 0.0: Snd.mine("toy_pump" if toy else "pump")
	if _charge_t > 0.0:   # (the laser rifle's lights fill again once its burst is over, with their whine: LaserArt.charge_at)
		_charge_t -= qt
		if _charge_t <= 0.0 and cur == "laser": Snd.mine("laser_charge")
	if toy and shot_by == cur and st().mag > 0:   # (a toy made ready again after its shot, step by step: the slingshot's next ball up into its pouch, drawn back; a reload begun meanwhile leaves out what your hand would do)
		for cs in Toys.SHOT_SND.get(cur, []):
			if since_shot - qt <= cs[0] and since_shot > cs[0] and (reload_t <= 0.0 or cs.size() > 2): Snd.mine(cs[1])
	if fuse_t > 0.0:   # the fuse burning down
		fuse_t -= qt
		if player.out: fuse_t = 0.0
		elif fuse_t <= 0.0: _launch()
	if _auto_reload_t > 0.0:
		_auto_reload_t -= dt
		if _auto_reload_t <= 0.0 and _auto_reload_for == cur and st().mag == 0:
			start_reload()
			if reload_t <= 0.0 and st().reserve > 0 and (melee_on or busy > 0.0 or throws.busy()): _auto_reload_t = 0.05   # (held off by a blow, a syringe or a throw: tried again till it is over; a blow right after the last shot lost the reload, the gun empty till the trigger or R, 1.76.1, the review's E-12)
	if auto_fire and not W.get("grenade", false) and not W.get("rocket", false) and not trigger and cooldown <= 0.0 and reload_t <= 0.0 and switch_t <= 0.0 and st().mag > 0 and not player.sprinting \
			and busy <= 0.0 and not melee_on and not player.out:   # (no looking along the sights while the gun cannot fire anyway)
		var f := -cam.global_basis.z; var o := cam.global_position
		var reach: float = 70.0 if lens.on else W.falloff[1] if W.has("falloff") else minf(W.range, 70.0)   # (through the elf's scope the shotgun's too; farther off you fire yourself)
		# a wooden crate under the crosshair too, but only within 12 m (farther off, the shots woke the area and used rented ammo)
		var wall := Phys.raycast_static(o, f, reach); var wall_t := Phys.rh_t
		var crate: bool = wall and Phys.rh_box != null and Phys.rh_box.kind == "wood" and Phys.rh_box.ref != null and not Phys.rh_box.ref.dead and not Phys.rh_box.ref.get("wall", false) and Phys.rh_t <= Weapons.CRATE_AUTO_RANGE
		# (not at a zebra, nor an animal you have tamed or ride: Enemies.calm, 1.54.0. One under the crosshair, or in the way
		# of the shot the aim help would bend, holds it)
		enemies.skip_calm = true
		var first = enemies.raycast(o, f, wall_t); var held: bool = first != null and enemies.calm(first.enemy)
		var bent = enemies.assist(o, f, 0.035 / glass(), reach) if first == null else null
		if bent != null: var on = enemies.raycast(o, bent, reach); held = on != null and enemies.calm(on.enemy)
		var sees: bool = not held and (first != null or bent != null \
			or (enemies.robots.mite != null and not enemies.robots.mite.spikes.is_empty() and enemies.robots.mite.shoot_spike(o, f, wall_t, false) != null))   # (a spike missile under the crosshair too)
		enemies.skip_calm = false
		if not sees and sky != null: var up_far := up_to(float(W.range)); sees = sky.ray(o, f, wall_t if wall else up_far) != null or (not wall and sky.assist(o, f, 0.035 / glass(), up_far) != null)
		if sees or (crate and not held): _auto = true; fire(); _auto = false
	# a press (1.74.0, the skill's input buffer): fired once, as soon as the gun can, if that is within EDGE_BUF of it (the
	# pistol still cooling from the last shot, a reload or a swap just ending); held, an automatic gun goes on firing. Until
	# then a press the gun could not take that frame was lost (and a click quicker than a frame fired nothing: Main holds the
	# trigger for the step after it now)
	if trigger_edge: trigger_edge = false; _edge_t = EDGE_BUF
	if (trigger and W.auto) or _edge_t > 0.0:
		var n0 := shots; var c0 := cooldown
		fire()
		if shots != n0 or cooldown != c0: _edge_t = 0.0   # (taken: a shot, or the dry click of an empty or jammed gun)
	_edge_t = maxf(0.0, _edge_t - dt)
	if reload_t > 0.0:
		reload_t -= dt
		if toy or cur == "laser" or post != null:   # each step of a toy's reload has its own sound (and of the laser rifle's, LaserArt.RELOAD_SND)
			var f: float = 1.0 - reload_t / float(W.reload); var mag0: float = st().mag   # (until it is done, the count is what it had)
			var s0: float = (since_shot if shot_by == cur else 9.0) - f * float(W.reload)   # (the seconds since its shot as the reload began)
			for st in (Toys.RELOAD_SND.get(cur, []) if toy else (MgArt.CHANGE_SND if post != null else LaserArt.RELOAD_SND)):
				if _reload_f <= st[0] and f > st[0] and (st.size() < 3 or Toys.reload_step(cur, str(st[2]), mag0, s0)): Snd.mine(st[1])   # (the slingshot's ball pops up into its pouch only if it had none; the crossbow's string drawn only if it was not, Toys.reload_step)
			_reload_f = f
		elif not reload_half and reload_t < W.reload * 0.45: reload_half = true; Snd.mine("reload1")
		if reload_t <= 0.0: reload_t = 0.0; _finish_reload()
	if switch_t > 0.0:
		var before := switch_t; switch_t -= dt
		if before > 0.18 and switch_t <= 0.18 and pending != null: cur = pending; pending = null; cooldown = 0.1
		if switch_t < 0.0: switch_t = 0.0
	if _reload_buf > 0.0:   # (a reload asked for a moment ago: now, if the hands are free; want_reload)
		_reload_buf -= dt; start_reload()
		if reload_t > 0.0: _reload_buf = 0.0
	W = w()
	var want_ads := ads_held and reload_t <= 0.0 and switch_t <= 0.0 and not player.sprinting and busy <= 0.0 and not melee_on and not throws.busy()
	var sp: float = W.get("adsSpeed", 7.0)  # a light SMG comes up to the eye fast, the heavy machine gun slowly
	ads = clampf(ads + (dt * sp if want_ads else -dt * sp), 0.0, 1.0)
	var a := ads * ads * (3.0 - 2.0 * ads)
	if cam: cam.fov = lerpf(base_fov, W.adsFov * (1.0 if W.get("scope", false) else base_fov / 74.0) if not far() else base_fov, a) + player.fov_kick * (1.0 - a)   # (a blast's zoom punch, Player.punch: not through the sights; the elf's scope sets its own below)
	kick_z *= exp(-dt * 14); kick_rot *= exp(-dt * 12)
	if flash_t > 0.0: flash_t -= dt
	# what the player's legs and eyes need to know about the gun
	player.move_mul = W.moveMul; player.ads = ads
	player.ads_slow = (0.4 if W.get("scope", false) or far() else 0.6) if ads > 0.5 else 1.0
	player.sens_mul = ((cam.fov / base_fov if cam else 1.0) if W.get("scope", false) else 0.62) if ads > 0.5 else 1.0
	player.no_sprint = ads_held or trigger or reload_t > 0.0
	lens.step(dt, self)   # (천리안 조준경: the zoom, the camera's lens, the hand steadied, the haze thinned; let go of when it is not at the eye)

func scoped() -> bool:
	return ads > 0.6 and (w().get("scope", false) or far())
