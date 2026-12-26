class_name View3
extends Node3D
## 3인칭 (1.95.0, the owner's: "지금 게임이 1인칭인데 3인칭으로도 바꿀수있게하고"): the same fight seen from behind your right
## shoulder, the hero (Hero) before you with the weapon in hand.
## The fight itself knows nothing of it. Everything there goes on being looked at, shot and thrown from your eye (Main.cam),
## as in first person. Here a second camera (cam) stands behind you, and before the guns take their turn your eye is
## turned to look at just what lies under the middle of that camera's picture (look), so a shot goes where the crosshair is.
## The weapon is the first person's own (Main.view and everything it does: reloads, kicks, pumps), held in the hero's
## hands instead of before your eye (lens, base): the hands of the first person's arms, unseen, say where the hero's go.

# ---- the camera, from the top of your chest: how far to the right, up and back; aiming, nearer in ----
const HIP := Vector3(0.54, 0.16, 2.35)
const AIM := Vector3(0.44, 0.1, 1.35)
const RIDE := {"zebra": Vector3(0.75, 0.3, 3.3), "giraffe": Vector3(1.0, 0.5, 4.6), "elephant": Vector3(1.3, 0.7, 5.2)}
const CHUTE := Vector3(0.62, 0.55, 4.4)    # ...coming down into stage 5's rooms: far enough back to see the parachute over you
const DOWN := Vector3(1.15, 0.55, 3.0)     # ...over you as you lie fallen (you to the left of the count and its buttons)
const POST := Vector3(0.50, 0.24, 2.25)    # ...at a gun that stands where it is (2-N, 1.107.0), and lying behind one: up over you, for the ground before it to be seen; and aiming either
const LYING := Vector3(0.46, 0.52, 2.60)
const POST_AIM := Vector3(0.36, 0.17, 1.45); const LYING_AIM := Vector3(0.34, 0.27, 1.75)
const MARGIN := 0.2                       # kept off what is behind it
const GO := 0.24                          # s from one view to the other
const TIGHT := {"": 0.5, "zebra": 1.2, "giraffe": 1.5, "elephant": 2.0}   # less room than this behind you: your own eye's view, until there is 0.3 m more
const FAR := 200.0
const NEAR := 0.05                        # how near the picture begins, yours and this camera's...
## ...and so for a body of that size (작아지는 약: Potion, (다음 버전)): nearer the smaller you are, though not as much nearer, or what is far off would flicker
static func near_for(size: float) -> float: return NEAR * pow(size, 0.7)
## how big the gun is drawn in first person then: as if it were as near your eye as ever to the picture's beginning
static func hand_k(size: float) -> float: return pow(size, 0.7)
const PIVOT := Vector3(0.0, -0.2, 0.02)   # the weapon turns about here as you look up and down (from the eye): the shoulders, not the eye
const EYE_H := 1.62

## how each weapon is held, from the eye (-z ahead): where its middle is, how far the chest is turned for it, how the left
## hand holds it (under: beneath a fore-end; grip: round an upright one; wrap: over the right hand; draw: a string), whether
## the cheek goes down on its stock as you aim
const HOLD := {
	"pistol": [Vector3(0.05, -0.15, -0.51), 0.14, "wrap", 0.0], "shotgun": [Vector3(0.145, -0.175, -0.375), 0.66, "under", 1.0], "rifle": [Vector3(0.145, -0.17, -0.365), 0.56, "under", 1.0],
	"smg": [Vector3(0.135, -0.17, -0.33), 0.42, "grip", 1.0], "sniper": [Vector3(0.145, -0.17, -0.4), 0.62, "under", 1.0], "gl": [Vector3(0.145, -0.175, -0.3), 0.5, "grip", 0.7],
	"lmg": [Vector3(0.145, -0.22, -0.42), 0.62, "under", 0.8], "rocket": [Vector3(0.185, -0.085, -0.06), 0.34, "grip", 0.0], "laser": [Vector3(0.145, -0.2, -0.24), 0.5, "under", 1.0]}
const TOY := {
	"pistol": [Vector3(0.05, -0.15, -0.5), 0.14, "wrap", 0.0], "shotgun": [Vector3(0.13, -0.27, -0.37), 0.5, "under", 0.0], "rifle": [Vector3(0.13, -0.21, -0.36), 0.45, "under", 0.3],
	"smg": [Vector3(0.1, -0.18, -0.41), 0.34, "grip", 0.0], "sniper": [Vector3(0.12, -0.19, -0.37), 0.42, "under", 0.6], "gl": [Vector3(0.05, -0.1, -0.54), 0.75, "draw", 0.0],
	"lmg": [Vector3(0.04, -0.32, -0.42), 0.3, "under", 0.0], "rocket": [Vector3(0.145, -0.18, -0.24), 0.5, "grip", 0.8], "flame": [Vector3(0.14, -0.25, -0.42), 0.4, "under", 0.0]}
const AIM_BY := Vector3(-0.045, 0.06, 0.0)   # aimed: the weapon up toward the eye this much

## how a hand lies on what it holds: the way its knuckles point, the way its palm faces (in the weapon's space), and where
## the elbow goes, if not down (in the body's)
const WAY := {
	"r": [Vector3(-0.1, 0.22, -0.97), Vector3(-1.0, 0.0, 0.1)], "under": [Vector3(0.52, 0.38, -0.76), Vector3(0.0, 1.0, 0.1)], "grip": [Vector3(0.4, 0.34, -0.85), Vector3(1.0, 0.0, 0.3)],
	"wrap": [Vector3(0.56, 0.02, -0.82), Vector3(1.0, 0.05, 0.3)], "draw": [Vector3(0.6, 0.02, -0.8), Vector3(0.62, -0.78, 0.0), Vector3(-1.0, 0.12, 0.45)], "work": [Vector3(0.45, 0.4, -0.8), Vector3(0.25, 0.95, 0.2)],
	"pinch": [Vector3(0.3, -0.05, -0.95), Vector3(0.5, -0.85, 0.0)], "crank": [Vector3(-0.15, 0.2, -0.97), Vector3(-0.9, -0.4, 0.0)]}
## the palm's middle in each hand the toys (and the laser rifle) are drawn with, in its own node's space (measured off the
## meshes): the right hand's; the left's by which of its shapes is on (guard, hold, grip, pinch...)
const R_PALM := {"laser": Vector3(-0.012, -0.031, 0.002), "gl": Vector3(0.001, -0.038, -0.008), "lmg": Vector3(0.009, 0.002, 0.039), "rocket": Vector3(-0.001, -0.04, 0.002), "flame": Vector3(-0.002, -0.038, -0.008),
	"sniper": Vector3(-0.007, 0.003, -0.018), "smg": Vector3(-0.005, -0.066, -0.031), "rifle": Vector3(-0.007, -0.023, -0.016), "shotgun": Vector3(-0.007, -0.022, -0.019), "pistol": Vector3(-0.007, -0.023, -0.016)}
const L_PALM := {"laser/guard": [Vector3(0.0, 0.035, -0.249), "under"], "laser/hold": [Vector3(0.008, -0.05, -0.126), "work"], "gl/pinch": [Vector3(-0.015, -0.031, 0.047), "draw"], "gl/open": [Vector3(-0.014, -0.032, 0.049), "draw"],
	"lmg": [Vector3(-0.03, -0.112, -0.257), "under"], "lmg/hand": [Vector3(-0.008, -0.037, 0.036), "pinch"], "rocket/grip": [Vector3(-0.003, -0.05, -0.287), "grip"], "rocket/pinch": [Vector3(-0.02, -0.028, 0.025), "pinch"],
	"flame/point": [Vector3(-0.001, -0.004, 0.041), "pinch"], "flame/hold": [Vector3(-0.007, 0.021, -0.095), "work"], "sniper/pinch": [Vector3(-0.007, -0.032, 0.034), "pinch"], "smg/grip": [Vector3(-0.004, -0.039, -0.257), "grip"],
	"smg/pinch": [Vector3(-0.007, -0.032, 0.034), "pinch"], "rifle/guard": [Vector3(0.0, 0.012, -0.262), "under"], "rifle/hold": [Vector3(0.008, -0.087, -0.144), "work"], "rifle/pinch": [Vector3(-0.007, -0.032, 0.034), "pinch"],
	"shotgun/cup": [Vector3(0.0, 0.03, -0.356), "under"], "shotgun/claw": [Vector3(0.013, 0.033, 0.0), "pinch"], "shotgun/wrap": [Vector3(0.008, 0.068, -0.022), "work"], "pistol/grip": [Vector3(-0.02, -0.034, -0.043), "wrap"], "pistol/pinch": [Vector3(-0.007, -0.032, 0.034), "pinch"]}
const L_REST := {"flame": Vector3(0.0, 0.02, -0.19), "sniper": Vector3(0.0, -0.005, -0.2)}   # held with one hand in first person: the other's place on it here

var m = null                   # Main
var cam: Camera3D
var hero: Hero = null
var kind := "man"
var on := false                # 3인칭 chosen (the settings, H)
var k := 0.0                   # 0 your eye's view .. 1 from behind
var up_now := false            # the picture is this camera's now
var par := Vector2.ZERO; var par_s := Vector2.ZERO   # how far your eye is turned from the view (yaw, pitch); as the weapon is seen to turn
var aim := Vector3.ZERO        # what is under the crosshair
var miss := Vector3.INF        # ...where a shot would really stop, if something stands in the way that the camera sees past
var top := Vector3.ZERO        # the top of you, as the camera follows it
var side_k := 1.0; var dist := 0.0
var mini := 1.0                # how big you are to this camera (작아지는 약: Potion.seen): so many times as far as said above is it from you, and from walls
var _ofs := Vector2.ZERO; var _kept := false; var _fresh := true
var _view := Vector3.ZERO      # the view's turn (pitch, yaw, roll), before the eye was turned from it
var _hands: Array = []         # the first person's hands and arms (their meshes)
var _hands_on := true
var _p0 := {}                  # the plain guns' hands where they rest
var _rest := {}                # the toys' hands' nodes as built
var _was := [Vector3.ZERO, Vector3.ZERO]; var _way := ["", ""]
var _low := 0.0                # fallen: how far the view has come down, and how far it looks down more than you did
var _dip := 0.0; var _swing := 0.0; var _lie_way := 0.0   # (...how far round it has gone to where there is room for it, and where that is)
var _pull := 0.0               # how much nearer the chest than its place the weapon is held, for both hands to reach it (her arms are shorter than his; looking steeply up; a long toy)
const PULL := 0.2
const OFF_IT := ["carry", "throw", "syringe", "arm", "ruler", "hammer", "saber", "post", "belt", "potion", "cork"]   # what a hand may hold that is not the weapon
var _held := Transform3D(); var _holding := false   # fallen: the weapon as it lies in the hand
var _tight := false; var _tight_t := 0.0   # no room behind you (_cramped), and how long it has been the other way
var _left := false             # a scene was played since the fight (the helicopter out: nobody stands there after it)
const WARM := 4
var _warm := 0                  # the hero drawn as a speck this many frames more, as a stage begins: its shaders made ready there, not when H is first pressed

func _init() -> void:
	name = "View3"; cam = Camera3D.new(); cam.name = "Behind"; cam.rotation_order = EULER_ORDER_YXZ; add_child(cam)

## Main built: the camera as the eye's; every hand of the first person noted
func setup(main) -> void:
	m = main; m.guns.aim_at = aim_from; cam.near = m.cam.near; cam.far = m.cam.far; cam.fov = m.cam.fov; cam.cull_mask = m.cam.cull_mask
	cam.set_cull_mask_value(MoonShadow.CASTER, false)   # (what casts the moon's shadow is on layer 1 as well: a body left out of the picture, _clear_way, still casts it)
	for id: String in m.gm_models.models:
		var H: Array = m.gm_models.models[id].hands; _p0[id] = [(H[0] as Node3D).position, (H[2] as Node3D).position]
		for h: Node3D in H: _note(h)
	var all: Dictionary = {"laser": m.gun_models["laser"]}
	for id: String in m.toy_models: all[id] = m.toy_models[id]
	for id: String in all:
		var g: Node3D = all[id]
		for nm: String in ["rhand", "rindex", "rthumb", "rarm", "lhand", "lforearm", "pinch"]:
			if g.has_node(nm): _rest[id + "/" + nm] = (g.get_node(nm) as Node3D).transform; _note(g.get_node(nm))
	for nm: String in ["hand", "arm"]: _note(m.ruler.get_node(nm)); _note((m.hammer.root as Node3D).get_node(nm))
	for kd: String in m.throw_models:
		for nm: String in ["hold", "open", "arm"]: _note((m.throw_models[kd] as Node3D).get_node(nm))
	_note(m.needle_arm)

## one more thing held in your hand, made later: its hand and arm are the hero's own from behind (1.107.0: 1-3's light-saber)
func also(root: Node3D) -> void:
	var n0 := _hands.size()
	for nm: String in ["hand", "arm"]: _note(root.get_node(nm))
	if not _hands_on:
		for i in range(n0, _hands.size()): (_hands[i] as VisualInstance3D).layers = 0
func _note(n: Node) -> void:
	if str(n.name) == "bunch": return   # (the gatling's bands in its fingers, not a finger)
	if n is VisualInstance3D: _hands.push_back(n)
	for c in n.get_children(): _note(c)

## the first person's hands and arms seen or not (their layers: they go on moving either way)
func _show_hands(v: bool) -> void:
	if v == _hands_on: return
	_hands_on = v
	for n: VisualInstance3D in _hands:
		if is_instance_valid(n): n.layers = (1 << (Gfx.IN_HAND - 1)) if v else Gfx.stand_layers(false)   # (on a layer no camera of a computer's sees, not on none: Gfx.stand_layers, 1.103.0)

## the hero made (once: a tenth of a second or so, as a stage is made ready) as the one chosen
func ready_body(kd := "") -> void:
	if kd != "": kind = kd
	if hero == null:
		hero = Hero.new(kind); hero.visible = false; add_child(hero)
		hero.floor_at = func(x: float, y: float, z: float) -> float: return Phys.ground_at(x, y, z, 0.05 * hero.size)
		hero.nap_at = func(x: float, z: float) -> float: return ToyRoom.rug(x, z) if m.world.toy != null else 0.0
		hero.on_land = _landed
	elif hero.kind != kind: hero.set_kind(kind)
	if world_room(): hero.make_canopy()
	hero.wear_wings(Law.has_passive("wings"))   # (made ready with it; body takes them off where they are not worn)
	_warm = WARM

## a stage begun, or you put somewhere else: nothing followed over from where you were
func begin() -> void:
	_fresh = true; _kept = false; k = 1.0 if on else 0.0; par = Vector2.ZERO; par_s = Vector2.ZERO; miss = Vector3.INF; _low = 0.0; _dip = 0.0; _swing = 0.0; _holding = false; _won = -1.0; _tight = false; _tight_t = 9.0; _left = false; _clear_way(false)

## the hero's own feet make the steps' sounds and prints (else yours, by how far you have gone: Player.on_step)
func steps() -> bool: return up_now and k >= 0.5 and hero != null and m.game.rm == null

## 1인칭 or 3인칭, from the settings
func choose(third: bool, kd: String) -> void:
	on = third
	if kd != kind or (hero != null and hero.kind != kd): kind = kd; if hero != null: hero.set_kind(kd)

# =====================================================================================================================
# the camera
# =====================================================================================================================
static func turn(y: float, p: float) -> Basis: return Basis.from_euler(Vector3(p, y, 0.0), EULER_ORDER_YXZ)

## the yaw and pitch that put `to` under the middle of a picture taken from `side` to the right of `from` and `up` above it
static func sight_to(to: Vector3, from: Vector3, side: float, up: float, y: float, p: float) -> Vector2:
	for i in 5:
		var B := turn(y, p); var v := to - (from + B.x * side + B.y * up); var l := v.length()
		if l < 0.05: break
		y = atan2(-v.x, -v.z); p = asin(clampf(v.y / l, -1.0, 1.0))
	return Vector2(y, p)

func aiming() -> float: var a: float = m.guns.ads; return a * a * (3.0 - 2.0 * a)

## how big you are now, to this camera; and where its picture and your eye's begin
func _measure(dt: float) -> void:
	var pl: Player = m.player; var pt: Potion = m.game.potion if m.game != null else null; var to := pt.seen() if pt != null else pl.size
	if mini != to:
		var was := mini; mini = to if _fresh or absf(log(to / mini)) < 0.004 else mini * pow(to / mini, 1.0 - exp(-dt * 18.0))
		dist *= mini / was; _ofs *= mini / was
	var n := near_for(mini); var e := near_for(pl.size)
	if cam.near != n: cam.near = n
	if m.cam.near != e and not m.guns.lens.on: m.cam.near = e
## how far it keeps off what is behind it and beside it
func _off() -> float: return MARGIN * maxf(mini, 0.125)

## your back against a wall there is no room for the camera behind you: the picture is your own eye's until you step out from
## it. A turn past a corner does not do it (0.07 s), and it does not come and go at the edge (0.3 m more, for 0.3 s)
func _cramped(dt: float, at: Vector3, pl: Player) -> void:
	var a = pl.rider.m if pl.rider != null else null; var far: Vector3 = (RIDE.get(a.type, HIP) if a != null else HIP if pl.post == null else LYING if pl.post.on.prone() else POST) * mini; at = _over(at, pl)
	var need: float = (float(TIGHT.get(a.type if a != null else "", TIGHT[""])) + (0.3 if _tight else 0.0)) * mini
	var B := turn(_view.y, _view.x); var o := B.x * far.x + B.y * far.y; var L := o.length(); var mg := _off()
	if Phys.raycast_static(at, o / L, L + mg, true): o *= clampf((Phys.rh_t - mg) / L, 0.0, 1.0)
	var t: bool = Phys.raycast_static(at + o, B.z, need + mg, true)
	if t == _tight: _tight_t = 0.0; return
	_tight_t += dt
	if _tight_t > (0.3 if _tight else 0.07): _tight = t; _tight_t = 0.0

## at a gun that stays where it is (2-N) your eye goes low behind one that points up: what the camera follows does not
func _over(at: Vector3, pl: Player) -> Vector3: return at if pl.post == null else Vector3(at.x, maxf(at.y, pl.pos.y + (0.62 if pl.post.on.prone() else 1.45)), at.z)

## 6-A, you down for good: the view is of one of the party still standing, from behind (Realm.look_on), whichever view you play in
func watching() -> bool: return m.game != null and m.game.rm != null and m.game.rm.watched != null

## one view going over into the other; a scope is looked through with your own eye, so aiming one goes in to it
func _go(dt: float) -> void:
	var to := 1.0 if (on and not _tight) or watching() else 0.0
	k = to if m.calm_ui else move_toward(k, to, dt / GO)
	if k > 0.0 and (m.guns.w().get("scope", false) or m.guns.far()): k = minf(k, 1.0 - clampf(m.guns.ads / 0.55, 0.0, 1.0))

## the camera put behind you, and your eye turned to what is under its middle: after your step (Player.update has put the
## eye where it is and turned it the way you look), before the guns'
func look(dt: float) -> void:
	var eye: Camera3D = m.cam; var pl: Player = m.player; _view = eye.rotation; _measure(dt); var wall: Rampart = m.world.rampart
	if wall != null and wall.more: wall.see_in(dt, pl.post.on.i - 3 if on and pl.post != null and pl.post.on.i in [3, 4] else -1)
	if on: _cramped(dt, eye.position, pl)
	if _low > 0.0: _kept = false   # (up again with a coin: the camera comes back round you, your own look as it was before you fell)
	_go(dt); _low = 0.0 if m.calm_ui else maxf(0.0, _low - dt / 0.4); _dip = 0.0 if m.calm_ui else move_toward(_dip * exp(-dt * 9.0), 0.0, dt * 0.05); _swing = 0.0 if m.calm_ui else move_toward(_swing * exp(-dt * 9.0), 0.0, dt * 0.05); _holding = false
	if k <= 0.0 or hero == null:
		k = 0.0; par = Vector2.ZERO; par_s = Vector2.ZERO; miss = Vector3.INF; _kept = false; _fresh = true; dist = 0.0; return
	_view.x += _dip; _view.y += _swing   # (up again with a coin: the view back up from where it lay, 0.4 s)
	if _fresh: hero.how = "chute" if gliding() else "feet"; hero.reset()   # (where you are now is not where it stood last)
	_place(dt, eye.position, _view, pl)
	var f := -cam.basis.z; var S := cam.position + f * dist; var t := FAR
	if Phys.raycast_static(S, f, FAR): t = Phys.rh_t
	t = m.enemies.sight(S, f, t)
	if m.game.rm != null: t = m.game.rm.sight(S, f, t)
	aim = S + f * maxf(t, 0.9 * mini); _kept = true
	var v := aim - eye.position; var l := v.length(); var y := atan2(-v.x, -v.z); var p := asin(clampf(v.y / l, -1.0, 1.0))
	par = Vector2(wrapf(y - _view.y, -PI, PI), p - _view.x); eye.rotation = Vector3(p, y, _view.z)
	par_s = par if _fresh else par_s.lerp(par, 1.0 - exp(-dt * 14.0))
	miss = Vector3.INF
	if k > 0.5 and t > 0.9 * mini and l > mini and Phys.raycast_static(eye.position, v / l, l - 0.35 * mini): miss = eye.position + v / l * Phys.rh_t
	_fresh = false

## where the camera is for a view turned `rot` with your eye at `at`
func _place(dt: float, at: Vector3, rot: Vector3, pl: Player) -> void:
	var kk := k * k * (3.0 - 2.0 * k); var a := aiming(); var ride = pl.rider.m if pl.rider != null else null
	var gun = pl.post.on if pl.post != null else null; var flat: bool = gun != null and gun.prone()
	var far: Vector3 = RIDE.get(ride.type, HIP) if ride != null else CHUTE if gliding() else HIP if gun == null else LYING if flat else POST
	_stand = far if _fresh or m.calm_ui else _stand.lerp(far, 1.0 - exp(-dt * 7.0)); _near_to = _near_to.lerp(AIM if gun == null else LYING_AIM if flat else POST_AIM, 1.0 if _fresh else 1.0 - exp(-dt * 7.0))
	var want := _stand.lerp(_near_to, a) if ride == null else Vector3(_stand.x, _stand.y, _stand.z * lerpf(1.0, 0.72, a))
	# the top of you followed: at once ahead and to the sides but for a hair, more softly up and down (a step, a jump, a landing)
	var goal := Vector3(pl.pos.x, pl.pos.y + pl.eye - pl.land_dip * 0.6 * pl.size, pl.pos.z) + pl.view_off if ride == null and gun == null else _over(at, pl)   # (at a gun: where your eye is behind it)
	if _low > 0.0: goal.y = lerpf(goal.y, pl.pos.y + 0.55 * pl.size, _low); want = want.lerp(DOWN, _low)
	want *= mini; var mg := _off()
	if _fresh or top.distance_to(goal) > 3.0: top = goal
	else:
		var Y := Basis(Vector3.UP, rot.y); var d := Y.transposed() * (goal - top)
		d.x *= 1.0 - exp(-dt * 38.0 / mini); d.z *= 1.0 - exp(-dt * 17.0 / mini); d.y *= 1.0 - exp(-dt * 13.0 / mini); top += Y * d
		top.y = clampf(top.y, goal.y - 0.35 * mini, goal.y + 0.35 * mini)
	var base := at.lerp(top, kk); var B := turn(rot.y, rot.x)
	# the shoulder: out as far as there is room beside you; in front of a wall there it comes in, and up over your head
	var o := B.x * want.x + B.y * want.y; var L := o.length(); var fr := 1.0
	if L > 0.01 * mini and Phys.raycast_static(base, o / L, L + mg, true): fr = clampf((Phys.rh_t - mg) / L, 0.0, 1.0)
	side_k = fr if _fresh else lerpf(side_k, fr, 1.0 - exp(-dt * (22.0 if fr < side_k else 5.0)))
	var side := want.x * side_k * kk; var up := (want.y * side_k + 0.34 * mini * (1.0 - side_k)) * kk
	if up > 0.0 and Phys.raycast_static(base, Vector3.UP, up + mg, true): up = maxf(0.0, minf(up, Phys.rh_t - mg))
	# (what was under the crosshair stays there as the camera moves across: between the views, aiming, along a wall)
	if _kept and (absf(side - _ofs.x) > 1e-5 or absf(up - _ofs.y) > 1e-5) and aim.distance_to(base) > 1.2 * mini:
		var q0 := sight_to(aim, base, _ofs.x, _ofs.y, rot.y, rot.x); var q1 := sight_to(aim, base, side, up, rot.y, rot.x)
		var dy := wrapf(q1.x - q0.x, -PI, PI); var dp := q1.y - q0.y
		if absf(dy) < 0.3 and absf(dp) < 0.3: pl.yaw += dy; pl.pitch = clampf(pl.pitch + dp, -1.5, 1.5); rot.y += dy; rot.x += dp; _view = rot; B = turn(rot.y, rot.x)
	_ofs = Vector2(side, up)
	# back, as far as there is room behind (the middle and four corners): in quickly, out slowly
	var S := base + B.x * side + B.y * up; var back := want.z * kk; var room := back
	if back > 0.01 * mini:
		for c: Vector2 in [Vector2.ZERO, Vector2(0.15, 0.11), Vector2(-0.15, 0.11), Vector2(0.15, -0.11), Vector2(-0.15, -0.11)]:
			if Phys.raycast_static(S + (B.x * c.x + B.y * c.y) * kk * mini, B.z, back + mg, true): room = minf(room, Phys.rh_t - mg)
	room = maxf(room, 0.0)
	dist = room if _fresh else lerpf(dist, room, 1.0 - exp(-dt * (34.0 if room < dist else 5.0 if k >= 1.0 else 60.0)))
	cam.position = S + B.z * dist; cam.rotation = rot; cam.fov = m.cam.fov

var _stand := HIP; var _near_to := AIM
var _was_pos := Vector3.ZERO   # where you were when the hero was last posed

## under stage 5's parachute (the ship's hall lets you down as softly, with none; nor has the demon one, on wings: Wings.drop)
func gliding() -> bool: return m.player.chute and m.world.toy != null and not (m.enemies.wings != null and m.enemies.wings.drop)

## fallen (the continue's count, the result behind its sheet): the camera sinks and draws back over you (out of your eye, if
## you fell looking through a scope or with your back to a wall)
func fallen(dt: float) -> void:
	if hero == null or (k <= 0.0 and not on): return
	var pl: Player = m.player; _fresh = k <= 0.0
	if _fresh: hero.how = "feet"; hero.reset(); _low = 0.0
	if on: k = 1.0 if m.calm_ui else move_toward(k, 1.0, dt / 0.5)
	if _low <= 0.0:   # (first: the way nearest your own look with room for it behind you)
		_lie_way = _view.y; var most := 0.0; var from := pl.pos + Vector3(0, 0.95 * pl.size, 0); var far := DOWN.z * mini
		for a: float in [0.0, 0.5, -0.5, 1.0, -1.0, 1.6, -1.6, 2.4, -2.4, PI]:
			var b := turn(_view.y + a, -0.42).z; var r := far + _off()
			if Phys.raycast_static(from, b, r, true): r = Phys.rh_t
			if r > most + 0.3 * mini: most = r; _lie_way = _view.y + a
			if r >= far: break
	_low = minf(1.0, _low + dt / 0.9); var e := 1.0 - exp(-dt * 2.4); _view.x = lerpf(_view.x, -0.42, e); _view.y = lerp_angle(_view.y, _lie_way, 1.0 - exp(-dt * 3.4)); _view.z = 0.0
	_dip = _view.x - pl.pitch; _swing = wrapf(_view.y - pl.yaw, -PI, PI); _kept = false
	_place(dt, Vector3(pl.pos.x, pl.pos.y + pl.eye, pl.pos.z), _view, pl); _fresh = false; miss = Vector3.INF; body(dt)

## the yaw and pitch to give the player so that `to` comes under the crosshair (what turns the view by itself: the shot at a
## zombie on the ground, Guns._cs_aim)
func aim_from(to: Vector3) -> Vector2:
	if k <= 0.0 or hero == null: return Vector2.INF
	return sight_to(to, m.cam.position.lerp(top, k * k * (3.0 - 2.0 * k)), _ofs.x, _ofs.y, m.player.yaw, m.player.pitch)

const STATES := ["playing", "paused", "down", "ask", "cont"]
## which camera's picture is drawn: this one in a fight (and as its result comes up over it), else the eye's (scenes, menus)
func pick() -> void:
	var st: String = m.state
	if st == "cutscene" or st == "menu" or st == "brief": _fresh = true; _left = true   # (a scene between: afterwards the camera begins from where you are)
	elif st == "playing": _left = false
	if st != "gameover": _won = -1.0
	var use: bool = k > 0.0 and hero != null and not _fresh and (st in STATES or (st == "gameover" and up_now and (m.game.result != "clear" or _won >= 0.0)))
	if use != up_now:
		up_now = use; var c: Camera3D = cam if use else m.cam; m.vcam = c; m.enemies.vcam = c; c.make_current(); m.picture.follow = c
		m.world.ao.cam.set_cull_mask_value(MoonShadow.CASTER, not use)   # (nor is a body left out of the picture in its occlusion)
	if ends != null and ends.visible and (use or not st in ["playing", "paused", "ask"]): ends.visible = false; ends._set = false
	if not use:
		_show_hands(true)
		if hero != null:
			if _warm > 0: _warm -= 1; hero.shadow(m.enemies.esh > 0.0 and not m.enemies.phone, world_room()); hero.speck(m.cam.global_transform)
			elif hero.visible: hero.visible = false
		if not _hid.is_empty(): _clear_way(false)
		if m.game != null and m.game.rm != null: m.game.rm.look.third = 0.0

# =====================================================================================================================
# the weapon in the hero's hands
# =====================================================================================================================
## where a weapon is held, a: how far it is aimed (from the eye; Main._pose_gun puts everything it does on top)
func base(first: Vector3, id: String, toy: bool, a: float) -> Vector3:
	if k <= 0.0: return first
	var h: Array = _hold(id, toy); return first.lerp((h[0] as Vector3) + AIM_BY * a + Vector3(0, 0, _pull), k)

func _hold(id: String, toy: bool) -> Array: return TOY.get(id, TOY.rifle) if toy else HOLD.get(id, HOLD.rifle)

## the space the weapon is held in (Main.view_lens, a child of the eye): in first person the gun's own lens (s: how much its
## picture is squeezed as the world is zoomed); from behind, the hero's chest, the weapon turning about the shoulders
func lens(s: float) -> void:
	var L: Node3D = m.view_lens
	if k <= 0.0 or hero == null or _fresh:   # (small, all of it nearer the eye and as much smaller: it looks the same, and is not through the ground you stand on)
		var g := hand_k(m.player.size); var near_: Transform3D = Transform3D.IDENTITY if g == 1.0 else Transform3D(Basis.from_scale(Vector3.ONE * g), Vector3.ZERO)
		L.transform = Transform3D(Basis.from_scale(Vector3(s * g, s * g, g)), Vector3.ZERO); m.needle.transform = near_; m.carry_view.transform = m.carry_rest if g == 1.0 else near_ * (m.carry_rest as Transform3D); return
	if _low > 0.0 and m.state in ["down", "cont", "gameover"]:   # (fallen with it in the hand: it goes where the hand goes)
		var h := hero.palm(1)
		if not _holding: _holding = true; _held = h.affine_inverse() * L.global_transform
		L.global_transform = h * _held; return
	_lens(s); m.needle.transform = L.transform; m.carry_view.transform = L.transform * (m.carry_rest as Transform3D)

func _lens(s: float) -> void:
	var L: Node3D = m.view_lens
	var Y := Basis(Vector3.UP, _view.y + par_s.x); var A := Y * Basis(Vector3.RIGHT, clampf(_view.x + par_s.y, -1.45, 1.45)); var pl: Player = m.player
	var S := pl.size; var g := hand_k(S)   # (in the hero's hands it is as big as the hero)
	var E := pl.pos + Vector3(0, pl.eye, 0) + Y * hero.sway() * S
	if pl.rider != null and pl.rider.m != null: E = pl.pos + Vector3(0, pl.eye, 0) + Y * Vector3(0, 0.02, 0)
	var w: Transform3D = m.cam.global_transform.affine_inverse() * Transform3D(A, E + (Y * PIVOT - A * PIVOT) * S); var kk := k * k * (3.0 - 2.0 * k)
	if kk >= 1.0: L.transform = w if S == 1.0 else Transform3D(w.basis * S, w.origin); return
	L.transform = Transform3D(Basis(Quaternion.IDENTITY.slerp(w.basis.get_rotation_quaternion(), kk)) * Basis.from_scale(Vector3(lerpf(s * g, S, kk), lerpf(s * g, S, kk), lerpf(g, S, kk))), w.origin * kk)

## where a toy's shot (or the laser rifle's) leaves it, in its own space
static func exit_of(id: String, toy: bool) -> Vector3:
	if not toy: return LaserArt.EXIT
	match id:
		"gl": return SlingArt.EXIT
		"rocket": return BottleArt.EXIT
		"flame": return TorchArt.EXIT
		"smg": return CapArt.EXIT
		"pistol": return DartGunArt.EXIT
		"rifle": return NerfArt.EXIT
		"sniper": return XbowArt.EXIT
		"lmg": return GatlingArt.TOP
	return WaterArt.EXIT

## where a shot is seen to leave the gun: its muzzle, unless that is through a wall you stand against
func muzzle(at: Vector3) -> Vector3:
	var S: float = m.player.size; var o: Vector3 = m.player.pos + Vector3(0, m.player.eye - 0.12 * S, 0); var v := at - o; var l := v.length()
	if l > 0.05 * S and Phys.raycast_static(o, v / l, l): return o + v / l * maxf(0.05 * S, Phys.rh_t - 0.06 * S)
	return at

static func _way_of(nm: String, xf: Basis) -> Array: var w: Array = WAY[nm]; return [xf * (w[0] as Vector3), xf * (w[1] as Vector3), w[2] if w.size() > 2 else Vector3.ZERO]

## where the two hands are this frame, from the first person's own hands: [left, right], each [place, knuckles' way, palm's
## way, what it is doing] or null (nothing to hold)
func grips() -> Array:
	var g: Guns = m.guns; var toy: bool = Store.is_toy(m.game.stage); var out: Array = [null, null]; var V: Transform3D = m.view.global_transform
	if m.game.rm != null: return out
	if m.potion_art != null: var dr: Array = m.potion_art.grips(); if not dr.is_empty(): return dr   # (작아지는 약 and 돌아오는 약, (다음 버전))
	if g.post != null:   # (at a gun that stays where it is, 2-N: both on its grips, or changing its belt)
		if g.post.hold_k() < 0.45: return out
		var tp: Transform3D = g.post.on.rig.tip.global_transform; var kc: float = g.post.change_k(); var two := MgArt.palms(g.post.on.rig, kc); var flat: bool = g.post.on.prone()
		for i in 2: out[i] = [tp * (two[i][0] as Vector3), tp.basis * (two[i][1] as Vector3), tp.basis * (two[i][2] as Vector3), "post", Vector3(0.62 if i == 1 else -0.62, -1.0, 0.20) if flat else Vector3(0.55 if i == 1 else -0.55, -1.0, 0.10)]
		return out
	var id: String = g.cur; var W: Dictionary = g.w(); var rl: float = (1.0 - g.reload_t / float(W.reload)) if g.reload_t > 0.0 else -1.0
	if m.carry_view != null and m.carry_view.visible:   # (stage 5's rush: the battery held to the chest under one arm)
		var c: Transform3D = m.carry_view.global_transform; var Y := Basis(Vector3.UP, hero.yaw)
		out[0] = [c.origin + Y * Vector3(0.0, -0.06, -0.02), Y * Vector3(0.7, 0.1, -0.7), Y * Vector3(0.0, 1.0, 0.2), "carry"]
	if not g.none and not m.player.out:
		if not toy and id != "laser":
			var M: Dictionary = m.gm_models.models.get(id, {})
			if not M.is_empty() and (M.g as Node3D).visible:
				var G: Transform3D = (M.g as Node3D).global_transform
				for i in 2:
					var h: Node3D = M.hands[2 if i == 0 else 0]; var p := h.position; var off := smoothstep(0.03, 0.12, p.distance_to(_p0[id][1 if i == 0 else 0]))
					var w0: Array = _way_of(str(HOLD[id][2]) if i == 0 else "r", G.basis); var w1: Array = _way_of("work" if i == 0 else "r", G.basis)
					if out[i] == null: out[i] = [G * p, (w0[0] as Vector3).lerp(w1[0], off), (w0[1] as Vector3).lerp(w1[1], off), id]
		else:
			var T: Node3D = m.gun_models["laser"] if id == "laser" else m.toy_models.get(id)
			if T != null and T.visible:
				var G := T.global_transform; var rh: Node3D = T.get_node("rhand"); var PH: Node3D = T.get_node_or_null("pinch")
				if rh.visible:
					var xf := G * rh.transform; var tn := G.basis * (rh.transform.basis * (_rest[id + "/rhand"] as Transform3D).basis.inverse())
					var w: Array = _way_of("crank" if id == "lmg" else "r", tn); out[1] = [xf * (R_PALM[id] as Vector3), w[0], w[1], id]
				elif PH != null and PH.visible:   # (the gatling's right hand off its knob, a band in its fingers)
					var w2: Array = _way_of("pinch", G.basis * PH.transform.basis); out[1] = [G * PH.transform * (L_PALM["lmg/hand"][0] as Vector3), w2[0], w2[1], "load"]
				if out[0] == null: out[0] = _toy_left(T, id, rl)
	if m.ruler.visible:   # stage 5's jab: the ruler in your fist
		var R: Transform3D = m.ruler.global_transform; var w: Array = _way_of("r", R.basis); out[1] = [R * Vector3(-0.004, 0.012, -0.003), w[0], w[1], "ruler"]
	if (m.hammer.root as Node3D).visible:   # the rune hammer before your giant turret (1.102.0): its haft in your fist
		var Hm: Transform3D = (m.hammer.root as Node3D).global_transform; var wh: Array = _way_of("r", Hm.basis); out[1] = [Hm * Vector3(-0.002, 0.0, 0.0), wh[0], wh[1], "hammer"]
	if m.saber != null and m.saber.root.visible:   # 1-3's light-saber (1.107.0): its hilt in your fist, as you hold it in first person
		var Sb: Transform3D = m.saber.root.global_transform; var ws: Array = _way_of("r", Sb.basis); out[1] = [Sb * Vector3(-0.002, 0.0, 0.0), ws[0], ws[1], "saber"]
	for kd: String in m.throw_models:
		var t: Node3D = m.throw_models[kd]
		if not t.visible: continue
		var X := t.global_transform; var arm: Node3D = t.get_node("arm"); var d := -(X.basis * (arm.transform.basis * Vector3(0, 0, -1))).normalized()
		out[1] = [X * Vector3(0.0, 0.0, -0.03), d, X.basis * Vector3(-0.5, -0.6, -0.4), "throw"]
	if m.needle.visible:   # the antidote: the syringe in the right hand, the left forearm held up to it
		var N: Transform3D = (m.needle_syr as Node3D).global_transform; var Q: Transform3D = (m.needle_arm as Node3D).global_transform
		out[1] = [N * Vector3(0.05, -0.02, 0.0), -N.basis.x.normalized(), -N.basis.y.normalized(), "syringe"]
		out[0] = [Q * Vector3(0.17, 0.0, 0.0), Q.basis.x.normalized(), -Q.basis.y.normalized(), "arm"]
	return out

func _toy_left(T: Node3D, id: String, rl: float):
	var H: Node3D = T.get_node("lhand"); var G := T.global_transform
	if not H.visible or (id == "flame" and rl < 0.0):
		if L_REST.has(id) and not (id == "sniper" and H.visible): var w: Array = _way_of("under", G.basis); return [G * (L_REST[id] as Vector3), w[0], w[1], id]
		if not H.visible: return null
	if id == "lmg": var w2: Array = _way_of("under", G.basis); return [G * H.transform * (L_PALM.lmg[0] as Vector3), w2[0], w2[1], id]
	for c in H.get_children():
		var key := id + "/" + str(c.name)
		if (c as Node3D).visible and L_PALM.has(key):
			var q: Array = L_PALM[key]; var w3: Array = _way_of(str(q[1]), G.basis * H.transform.basis)
			return [G * H.transform * (q[0] as Vector3), w3[0], w3[1], key, w3[2]]
	return null

# =====================================================================================================================
# the hero
# =====================================================================================================================
## the hero moved to where you are and what you do: after the weapon has been posed (Main._pose_gun)
func body(dt: float) -> void:
	_wing_ends(dt)
	if not up_now or hero == null: return
	var pl: Player = m.player; var g: Guns = m.guns; var h := hero; var st: String = m.state; var rm = m.game.rm
	h.visible = rm == null
	var near := _near(); _clear_way(true)
	if rm != null: rm.look.third = k if near > 0.62 else 0.0; _show_hands(true); return   # (stage 6: your people's own body, as the others')
	h.set_fade(clampf((near - 0.36) / 0.34, 0.0, 1.0)); _show_hands(h.fade < 0.5)
	var toy: bool = Store.is_toy(m.game.stage); var H: Array = _hold(g.cur, toy); var a := aiming()
	h.shadow(m.enemies.esh > 0.0 and not m.enemies.phone and h.cloak == null, world_room()); h.size = pl.size; h.at = pl.pos + _at_gun(dt)   # (under 바람걸음 you cast none: Cloak)
	h.yaw = _view.y + par_s.x; h.pitch = clampf(_view.x + par_s.y, -1.45, 1.45)
	var gone := h.at - _was_pos; _was_pos = h.at; var by := Vector2(gone.x, gone.z) / maxf(dt, 0.001); var sp := by.length()   # (its feet go as far as you do: against a wall it does not run on the spot)
	h.vel = Vector3.ZERO if st != "playing" else Vector3(by.x, pl.vel.y, by.y) if pl.grounded and sp < 20.0 else pl.vel
	h.ground = pl.grounded; h.sprint = pl.sprint_blend * (clampf(sp / maxf(1.0, pl.speed_xz), 0.0, 1.0) if pl.grounded else 1.0); h.ads = a; h.dip = pl.land_dip; h.stun = clampf(pl.stun_t, 0.0, 1.0)
	var mt = pl.rider.m if pl.rider != null else null; var fallen_: bool = st in ["down", "cont", "gameover"] or pl.out
	var gun = pl.post.on if pl.post != null and not fallen_ else null
	if gun != null:   # (round it as it is swung: small steps, and walking only when it goes fast)
		_gun_sp = lerpf(_gun_sp, sp, 1.0 - exp(-dt * 8.0))
		if _gun_sp < 1.3: h.vel = Vector3.ZERO
	h.how = "down" if fallen_ else "prone" if gun != null and gun.prone() else "ride" if mt != null else "held" if pl.held else "chute" if gliding() else "float" if (pl.zero_g or pl.chute or pl.glide or (pl.jet_on and not pl.grounded)) else "feet"
	if mt != null:
		h.saddle = pl.pos + Vector3(0, 0.79, 0); h.saddle_yaw = float(mt.yaw) + PI; h.saddle_w = float({"zebra": 0.27, "giraffe": 0.33, "elephant": 0.62}.get(mt.type, 0.35)); h.ground = true; h.irons.clear()
		if mt.art != null: h.saddle = mt.art.rider(ZebraArt.SIT); h.irons.append_array([mt.art.rider(ZebraArt.STIRRUP), mt.art.rider(ZebraArt.STIRRUP * Vector3(-1, 1, 1))])   # (in its saddle, a foot in each stirrup)
		h.vel = Vector3(pl.rider.rvx, 0.0, pl.rider.rvz)
	var gr := grips(); h.grips = gr; var both: bool = gr[0] != null and gr[1] != null; var back: Vector3 = (m.view_lens as Node3D).global_transform.basis.z.normalized(); var need := 0.0
	for i in 2:
		if gr[i] != null and not str(gr[i][3]) in OFF_IT: need = maxf(need, h.short(i, gr[i], back, _pull * k))
	_pull = lerpf(_pull, minf(need, PULL), 1.0 - exp(-dt * 12.0))
	var bl: float = float(H[1]) if gr[1] != null and gun == null else 0.0
	if g.melee_on: bl = lerpf(bl, -0.35, 0.8)
	elif g.throws.kind != "": bl = 0.45 - 0.9 * smoothstep(0.3, 0.6, g.throws.u())
	if h.how != "feet": bl *= 0.5
	h.blade = lerpf(h.blade, bl * (1.0 - 0.35 * pl.sprint_blend), 1.0 - exp(-dt * 9.0)); h.cheek = lerpf(h.cheek, float(H[3]) * a if both and g.reload_t <= 0.0 else 0.0, 1.0 - exp(-dt * 12.0))
	h.guard = lerpf(h.guard, 0.0 if g.none or (m.potion_art != null and m.potion_art.busy()) else 1.0, 1.0 - exp(-dt * 8.0))
	if m.game.duel != null and m.saber != null: h.blade = lerpf(h.blade, m.saber.turn, 1.0 - exp(-dt * 24.0)); h.guard = 0.5   # (1-3: the chest goes round with each cut, the other arm half up for balance)
	h.jolt = Vector3(-g.kick_z * 0.35 - clampf(0.25 - pl.since_hurt, 0.0, 0.25) * 0.5, 0.0, 0.0)
	if gun != null: h.jolt.x -= (gun.rig.tip as Node3D).position.z * 0.9
	var wg: Wings = m.enemies.wings; h.wear_wings(wg != null and (wg.on or wg.open > 0.0))   # (the demon's, 1.107.0)
	if wg != null: h.wing_open = wg.open * (1.0 - 0.4 * a); h.wing_beat = wg.beat; h.wing_calm = wg.calm; h.wing_hole = 0.0 if fallen_ else lerpf(0.17, 0.32, a)   # (aiming: drawn in, and more of the picture's middle clear of them)
	if m.potion_art != null: m.potion_art.bear(h)
	h.step(dt)

func world_room() -> bool: return m.world.toy != null

## 악마의 날개 as you see your own out of your own eyes (1.107.0, Wings.near): their ends come round to the two sides of the picture,
## however wide it is: down past you in the beat that throws you up, and held there while they hold a fall; never in its middle, and
## out of it as you aim. (Bigger than the hero's and further behind you, or you would see them edge on)
const ENDS := {"size": 1.6, "at": Vector3(0.0, -0.22, 0.35), "beat": 0.7, "held": 0.8, "out": 1.3}   # (the longest finger's end: this share of the way out to the picture's side)
var ends: WingArt = null
var _ends_x := 1.3
func _wing_ends(dt: float) -> void:
	var wg: Wings = m.enemies.wings; var eye: Camera3D = m.cam
	if wg == null or up_now or wg.near <= 0.0 and _ends_x > float(ENDS.out) - 0.02:
		if ends != null: ends.visible = false; ends._set = false
		_ends_x = float(ENDS.out); return
	if ends == null:
		ends = WingArt.new(); ends.name = "WingEnds"; ends.soft = 24.0; ends.layers = 1 << (Gfx.IN_HAND - 1); ends.mat.render_priority = Gfx.PRIO_HAND
		ends.behind = (ENDS.at as Vector3).z / float(ENDS.size); ends.custom_aabb = AABB(Vector3(-1.8, -1.8, -1.8), Vector3(3.6, 3.6, 3.6)); add_child(ends)
	var to := lerpf(float(ENDS.out), float(ENDS.beat) if wg.beats() else float(ENDS.held) if wg.calm > 0.0 else 1.12, wg.near) + 0.6 * aiming()
	_ends_x = to if wg.beats() else lerpf(_ends_x, to, 1.0 - exp(-dt * 9.0))
	ends.visible = true; ends.look(1.0, 0.42, world_room()); ends.across = tan(deg_to_rad(eye.fov) * 0.5) * m.hud.size.x / maxf(1.0, m.hud.size.y) * _ends_x
	ends.pose(Transform3D(eye.global_basis, Vector3.ZERO), 1.0 if wg.beats() else wg.open, wg.beat, clampf(m.player.vel.y / 5.0, -1.0, 1.4), 0.0, dt, wg.calm)
	ends.transform = Transform3D(ends.transform.basis * Basis.from_scale(Vector3.ONE * float(ENDS.size)), eye.global_position + eye.global_basis * (ENDS.at as Vector3))

## how far from where you are (Player.pos) the hero is drawn, at a gun that stays where it is: up to it as you take hold of it, as
## near behind it as its arms ask (to the grips, however it points; to the can and the slide as its belt is changed), low under
## one that points up; and back again once you have let go
var _gun = null; var _gun_from := Vector3.ZERO; var _gun_off := Vector3.ZERO; var _gun_sp := 0.0; var _gun_d := 1.0
const ARM := 0.50                 # (from the shoulder to the palm, holding on; and reaching)
const ARM_FAR := 0.585
func _at_gun(dt: float) -> Vector3:
	var pl: Player = m.player; var h := hero; var p = pl.post.on if pl.post != null else null
	if p == null:
		_gun = null; h.braced = maxf(0.0, h.braced - dt / 0.25); h.squat = maxf(0.0, h.squat - dt * 2.5); _gun_off *= exp(-dt * 8.0)
		if _gun_off.length_squared() < 1e-6: _gun_off = Vector3.ZERO
		return _gun_off
	var k_: float = pl.post.hold_k(); var fresh: bool = _gun != p
	if fresh: _gun = p; _gun_from = _was_pos if pl.pos.distance_to(_was_pos) < 3.0 else pl.pos; _gun_sp = 0.0
	var flat: bool = p.prone(); var T := (p.rig.tip as Node3D).transform.basis
	var sh: Vector3 = h.R[HeroArt.UA_R]; var kc: float = pl.post.change_k(); var two := MgArt.palms(p.rig, kc); var hip: float = (h.R[HeroArt.HIPS] as Vector3).y; var H: float = p.pin.y - pl.pos.y; var d := 9.0
	# where the shoulders are, from the hero's middle (as it holds itself there; before it does, about where they will be)
	var there: bool = h.prone >= 1.0 if flat else h.braced > 0.9; var S: Array = []
	for i in 2:
		var b := HeroArt.UA_L if i == 0 else HeroArt.UA_R
		S.push_back(h.P[HeroArt.CHEST] + h.G[HeroArt.CHEST] * ((h.R[b] as Vector3) - (h.R[HeroArt.CHEST] as Vector3)) if there else Vector3(sh.x * (1.0 if i == 1 else -1.0), 0.365 if flat else sh.y - 0.10 - h.squat, -0.42 * float(h.L.k) if flat else -0.06))
	if not flat:
		var lowest := 9.0
		for i in 2: lowest = minf(lowest, H + (T * (two[i][0] as Vector3)).y)
		var sq := clampf(sh.y - 0.10 - (lowest + 0.30), 0.0, hip * 0.5) if kc < 0.0 else h.squat; h.squat = sq if fresh and k_ >= 1.0 else lerpf(h.squat, sq * k_, 1.0 - exp(-dt * 12.0))
	for i in 2:
		var q: Vector3 = T * (two[i][0] as Vector3); var r := lerpf(ARM, ARM_FAR, clampf(absf(q.z - (T * MgArt.grip(p.kind, i == 1)).z) / 0.12, 0.0, 1.0)) * float(h.L.k); var dx: float = q.x - S[i].x; var dy: float = H + q.y - S[i].y
		d = minf(d, q.z + sqrt(maxf(0.02, r * r - dx * dx - dy * dy)) - S[i].z)
	d = clampf(d, 1.36 if flat else 0.56, 1.70 if flat else 1.06); _gun_d = d if fresh else lerpf(_gun_d, d, 1.0 - exp(-dt * 9.0))
	var yw: float = p.yaw + par_s.x * k_; var to := Vector3(p.pin.x + sin(yw) * _gun_d, pl.pos.y, p.pin.z + cos(yw) * _gun_d)
	h.prone = clampf(float(pl.post.t) / float(pl.post.length()), 0.0, 1.0) if flat else h.prone; h.bed = 0.14 if flat else 0.0; h.braced = 0.0 if flat else lerpf(h.braced, 1.0, 1.0 - exp(-dt * 9.0)) if not (fresh and k_ >= 1.0) else 1.0
	_gun_off = _gun_from.lerp(to, k_) - pl.pos; return _gun_off

## how near the camera is to the hero's head and chest
func _near() -> float:
	var pl: Player = m.player; var a := pl.pos + Vector3(0, 0.9 * pl.size, 0); var b := pl.pos + Vector3(0, 1.62 * pl.size, 0)
	if hero.prone > 0.6: a = hero.at + Vector3(0, 0.2, 0); b = hero.at + Basis(Vector3.UP, hero.yaw) * Vector3(0, 0.45, -0.55)
	if m.state in ["down", "cont", "gameover"]: return 9.0
	return cam.position.distance_to(Geometry3D.get_closest_point_to_segment(cam.position, a, b)) / pl.size   # (small: as near as that is to one so small)

## whoever stands at the camera itself, or between it and you, would fill the picture: their meshes are left out of it while they
## do (of the picture only: they are hit as ever, and the moon's shadow of them, on its own layer, stays; 2-2's giant never: the
## camera inside his leg looks out through it, as it is drawn from outside alone)
var _hid := {}                 # the body left out -> its meshes that were
func _clear_way(look_: bool) -> void:
	var c := cam.position; var at := {}; var f3 := -cam.basis.z; var me: Vector3 = m.player.pos if m != null else Vector3.ZERO; var far := dist + 2.5
	if look_:
		for L: Array in [m.enemies.list, m.enemies.dying]:
			for e in L:
				if e.g != null and e.big == null and absf(e.pos.x - c.x) < far and absf(e.pos.z - c.z) < far and not e.ridden and not (e.toy and GiantBoss.owns(e.type)) and in_way(c, f3, me, e.pos, e.R, e.H, _hid.has(e.g), mini): at[e.g] = true
		if m.game.rm != null:
			for f in m.game.rm.all:
				if not f.me and f.body.has("g") and is_instance_valid(f.body.g) and in_way(c, f3, me, f.pos, f.R, f.H, _hid.has(f.body.g)): at[f.body.g] = true
	for g in _hid.keys():
		if at.has(g): continue
		for n in _hid[g]:
			if is_instance_valid(n): _seen(n, true)
		_hid.erase(g)
	for g: Node3D in at:
		if _hid.has(g): continue
		var ns: Array = []
		for n: VisualInstance3D in g.find_children("*", "VisualInstance3D", true, false):
			if n.get_layer_mask_value(1): _seen(n, false); ns.push_back(n)
		_hid[g] = ns

## in the picture or not: on layer 1 or off it. On a computer never on no layer at all (Gfx.stand_layers, 1.103.0): left out, it is
## on the stand-ins', which no camera there sees
static func _seen(n: VisualInstance3D, v: bool) -> void:
	if not v and Gfx.fplus: n.set_layer_mask_value(Gfx.STAND_IN, true)
	n.set_layer_mask_value(1, v)
	if v and Gfx.fplus: n.set_layer_mask_value(Gfx.STAND_IN, false)

## is a body (its feet at p, r round and h tall) in the way of a camera at c looking along f at you (your feet at `me`): at the
## camera itself, or nearer to it than you and over you or the crosshair. was: it is left out already (a little more for it to
## come back, so that nobody flickers at the edge). s: how big you are to the camera (mini)
static func in_way(c: Vector3, f: Vector3, me: Vector3, p: Vector3, r: float, h: float, was: bool, s := 1.0) -> bool:
	var q := Vector3(p.x, clampf(c.y, p.y, p.y + h), p.z)
	if c.distance_to(q) < r + (0.42 if was else 0.28) * s: return true
	var n := Vector2(f.x, f.z); var fl := n.length()
	if fl < 0.05: return false
	n /= fl; var rt := Vector2(-n.y, n.x); var d := Vector2(p.x - c.x, p.z - c.z); var y := Vector2(me.x - c.x, me.z - c.z); var z := d.dot(n); var zy := y.dot(n)
	if z <= 0.05 * s or z > zy - (0.15 if was else 0.3) * s: return false
	var w := r * 0.8 + (0.1 * s if was else 0.0); var x := d.dot(rt)
	if (x + w) / z < y.dot(rt) / zy - 0.02 or (x - w) / z > 0.05: return false
	return p.y + h > lerpf(c.y, me.y + s, z / zy) - 0.05 * s and p.y < c.y + f.y / fl * z + 0.15 * s

## the stage won, behind its result sheet (in first person the eye goes round the yard there): the hero at ease, seen from the
## front in the room beside the sheet, a fist up first. Not where the sheet leaves too little beside it, nor in stage 6
const WON_FOV := 36.0
var _won := -1.0; var _won_way := 0.0; var _won_d := 0.0
func won(dt: float, screen: Vector2, sheet_w: float) -> void:
	if (not up_now and (not on or _left)) or hero == null or m.game.rm != null or (screen.x - sheet_w) * 0.5 < 150.0: return
	if not up_now: k = 1.0; _fresh = false; hero.at = m.player.pos; hero.yaw = m.player.yaw; hero.how = "feet"; hero.reset()   # (won with your back to a wall, or through a scope)
	var pl: Player = m.player; var S := pl.size; var C := pl.pos + Vector3(0, 0.92 * S, 0); var asp := screen.x / maxf(1.0, screen.y); var th := tan(deg_to_rad(WON_FOV * 0.5))
	var off := (1.0 - (screen.x - sheet_w) * 0.5 / screen.x) * th * asp   # (how far to its right the camera is, for each metre away)
	if _won < 0.0:   # (first: from which side of its front there is room)
		_won = 0.0; _won_d = 0.0; hero.how = "feet"
		for a: float in [0.35, -0.35, 0.8, -0.8, 1.4, -1.4, 2.1, -2.1, PI]:
			var B0 := Basis(Vector3.UP, hero.yaw + PI + a); var to := B0 * Vector3(off, 0.1, 1.0) * 3.5 * S; var l := to.length(); var r := 3.5 * S
			if Phys.raycast_static(C, to / l, l + 0.3 * S, true): r = maxf(0.0, Phys.rh_t - 0.3 * S) / l * 3.5 * S
			if r > _won_d + 0.05 * S: _won_d = r; _won_way = hero.yaw + PI + a
			if r >= 3.5 * S: break
		_won_d = maxf(_won_d, 1.2 * S)
	_won += dt; var u := 1.0 if m.calm_ui else 1.0 - 0.16 * exp(-_won * 2.6); var B := Basis(Vector3.UP, _won_way + (0.0 if m.calm_ui else 0.1 * sin(_won * 0.35)))   # (from a little nearer back to where it stays, then hardly to and fro)
	cam.global_transform = Transform3D(B * Basis(Vector3.RIGHT, -0.05), C + B * Vector3(off, 0.1, 1.0) * _won_d * u); cam.fov = WON_FOV
	var h := hero; h.size = S; h.at = pl.pos; h.vel = Vector3.ZERO; h.how = "feet"; h.ground = true; h.sprint = 0.0; h.ads = 0.0; h.dip = 0.0; h.stun = 0.0; h.jolt = Vector3.ZERO; h.pitch = lerpf(h.pitch, 0.0, 1.0 - exp(-dt * 6.0)); h.visible = true; h.set_fade(1.0)
	h.blade = lerpf(h.blade, 0.0, 1.0 - exp(-dt * 5.0)); h.cheek = 0.0; h.guard = lerpf(h.guard, 0.0, 1.0 - exp(-dt * 5.0)); h.grips = [null, null]
	if _won < 1.7: var Y := Basis(Vector3.UP, h.yaw); h.grips[1] = [h.at + Y * Vector3(0.3, 2.02 + 0.03 * sin(_won * 9.0) * exp(-_won * 2.0), -0.14) * float(HeroArt.LOOKS[h.kind].k) * S, Y * Vector3(-0.1, 1.0, 0.1), Y * Vector3(-0.4, 0.0, -1.0), "cheer", Vector3(0.9, -0.3, -0.1)]
	if h.wings != null: h.wing_open = move_toward(h.wing_open, 1.0, dt / 0.6); h.wing_beat += dt * 0.3; h.wing_hole = 0.0   # (its wings spread wide behind it)
	h.step(dt)

## a foot of the hero's down: its sound, and in the snow its print
func _landed(_i: int, at: Vector3, yaw: float) -> void:
	if k < 0.5 or m.state != "playing": return
	m.step_sound()
	if m.world.prints != null and m.player.size >= 1.0: m.world.prints.press(at, yaw, _i == 0)   # (a tenth of you leaves none)
