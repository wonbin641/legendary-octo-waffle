class_name Friend
extends RefCounted
## One of the others in 협동 (Crew's; 1.112.0): where he is and what he is about, as his own copy of the game says up to twenty
## times a second, drawn here a little behind it as somebody walking on (follow); the hero's body with his weapon in its hands
## (Hero, held as View3 holds yours), what is seen and heard of his shots; and stand, whom the enemies' code is given for you
## while one of them goes for him.
##
## Nothing done here harms him: what strikes him is his own copy's to say. What an enemy does to the stand is nothing, unless it is
## a blow so wide (a boss's) that it takes in you as well: Crew.met

const HZ := 20.0
enum { GROUND = 1, DOWN = 2, OUT = 4, RELOAD = 8, FLOAT = 16, CHUTE = 32, HELD = 64, UNSEEN = 128, NONE = 256, STUN = 512, POST = 1024, SEAT = 2048, WINGS = 4096, SET = 8192 }   # (SET: at the start, waiting for the others)
const SIZE := 30                 # bytes of one packet, past its head
const FIT := 64.0                # so many steps to the metre

## him, to the enemies' code
class Stand:
	extends Player
	var crew: Crew = null
	func slip(from: Vector3) -> bool: return crew.you.slip(from) if crew.met(from) else true
	func hurt(dmg: float, from: Vector3, zone := "body", sure := false) -> void:
		if crew.met(from): crew.you.hurt(dmg, from, zone, sure)
	func launch(v: Vector3) -> void:
		if crew.struck: crew.you.launch(v)
	func immune() -> bool: return true
	func resists(_what: String) -> bool: return true

var seat := 0; var name := ""; var kind := "man"
var stand := Stand.new()
var pos := Vector3.ZERO; var vel := Vector3.ZERO; var yaw := 0.0; var pitch := 0.0   # as drawn here
var to := Vector3.ZERO; var to_v := Vector3.ZERO; var to_yaw := 0.0; var to_pitch := 0.0; var age := 99.0; var heard := false
var flags := 0; var gun := "pistol"; var shots := 0; var hp := 1.0; var low := 0.0; var ads := 0.0; var mount := 0
var here := true                 # still in the room
var tall := 2.02                 # how high over his feet his name stands (stage 6: his people's)
var coins := 0                   # used in this fight
var fell_t := 0.0                # down: how much of his ten seconds is left
var fired := 0                   # shots in all, as heard of
var known := Vector3.ZERO; var since := 0.0   # he cannot be seen (바람걸음): where they last knew of him, and how long ago, to the minds the host's copy has for all of us (Crew.sought, 1.116.1)
var body: Hero = null; var held: Node3D = null; var held_id := ""
var _models := {}; var _kick := 0.0; var _flash := 0.0; var _snd := 0.0; var _way := Vector3.ZERO

func up() -> bool: return here and heard and flags & (DOWN | OUT) == 0
func down() -> bool: return flags & DOWN != 0
func out() -> bool: return flags & OUT != 0 or not here
func eye() -> Vector3: return pos + Vector3(0, Player.EYE - 0.64 * low, 0)

# ---------------- the packet ----------------
static func pack(c: Crew) -> PackedByteArray:
	var b := PackedByteArray(); b.resize(SIZE); var p := c.you; var g: Guns = c.m.guns; var f := 0
	if p.grounded: f |= GROUND
	if c.fell or (c.own != null and c.own.lying()): f |= DOWN
	if c.gone or (c.own != null and c.own.spent()): f |= OUT
	if g.reload_t > 0.0: f |= RELOAD
	if p.zero_g or p.glide or (p.jet_on and not p.grounded): f |= FLOAT
	if p.chute: f |= CHUTE
	if p.held: f |= HELD
	if c.en.unseen(): f |= UNSEEN
	if g.none or (p.out and not c.fell): f |= NONE
	if p.stun_t > 0.0: f |= STUN
	if p.post != null: f |= POST
	if p.seat != null: f |= SEAT
	if p.wings: f |= WINGS
	if c.live or c.m.co.told: f |= SET
	put_at(b, 0, p.pos); b.encode_s16(6, roundi(wrapf(p.yaw, -PI, PI) * 10000.0)); b.encode_s8(8, roundi(clampf(p.pitch, -1.55, 1.55) * 80.0))
	var v := p.vel if p.grounded == false else Vector3(p.vel.x, 0.0, p.vel.z)
	for i in 3: b.encode_s8(9 + i, clampi(roundi(v[i] * 6.0), -127, 127))
	b.encode_u16(12, f); b.encode_u8(14, c.gun_no(g.cur)); b.encode_u8(15, g.shots & 255); b.encode_u8(16, clampi(ceili(p.hp / maxf(1.0, p.max_hp) * 255.0), 0, 255)); b.encode_u8(17, roundi(p.low * 255.0)); b.encode_u8(18, roundi(g.ads * 255.0))
	b.encode_u16(19, c.mount_no()); b.encode_u8(21, clampi(ceili(c.cont_left() * 10.0), 0, 255)); b.encode_u32(22, c.beat); return b
static func put_at(b: PackedByteArray, i: int, p: Vector3) -> void:
	for k in 3: b.encode_s16(i + k * 2, clampi(roundi(p[k] * FIT), -32767, 32767))
static func at(b: PackedByteArray, i: int) -> Vector3: return Vector3(b.decode_s16(i), b.decode_s16(i + 2), b.decode_s16(i + 4)) / FIT

func take(b: PackedByteArray, i: int, c: Crew) -> void:
	if b.size() < i + SIZE - 4: return
	to = at(b, i); to_yaw = b.decode_s16(i + 6) / 10000.0; to_pitch = b.decode_s8(i + 8) / 80.0; to_v = Vector3(b.decode_s8(i + 9), b.decode_s8(i + 10), b.decode_s8(i + 11)) / 6.0
	var f := b.decode_u16(i + 12); var n := b.decode_u8(i + 15); var g := c.gun_name(b.decode_u8(i + 14))
	hp = b.decode_u8(i + 16) / 255.0; low = b.decode_u8(i + 17) / 255.0; ads = b.decode_u8(i + 18) / 255.0; mount = b.decode_u16(i + 19); fell_t = b.decode_u8(i + 21) / 10.0
	if not heard: pos = to; yaw = to_yaw; pitch = to_pitch; shots = n
	if f & UNSEEN != 0 and flags & UNSEEN == 0: vanish(c)
	var k := (n - shots) & 255; shots = n; heard = true; age = 0.0; flags = f; gun = g
	if k > 0 and k < 20: _fired(k, c)

## from now on he cannot be seen: they go on at where he just was, and one who is struck by a shot of his has an idea where it came from (as WindWalk has it for you)
func vanish(c: Crew) -> void:
	known = to; since = 0.0
	for e in c.en.list: if e.whom == seat: e.gone_at = known; e.gone_t = randf_range(WindWalk.STAY.x, WindWalk.STAY.y) * 0.6
func felt(e: Enemies.Foe) -> void:
	if since > WindWalk.FELT_EVERY: var a := randf() * TAU; known = to + Vector3(cos(a), 0.0, sin(a)) * randf_range(WindWalk.FELT.x, WindWalk.FELT.y); since = 0.0
	e.gone_at = known; e.gone_t = randf_range(WindWalk.STAY.x, WindWalk.STAY.y)

# ---------------- each step ----------------
func follow(dt: float) -> void:
	age += dt; since += dt; var g := to + to_v * minf(age, 0.2); var was := pos
	if pos.distance_to(g) > 5.0: pos = g
	else: pos = pos.lerp(g, 1.0 - exp(-dt * 16.0))
	yaw = lerp_angle(yaw, to_yaw, 1.0 - exp(-dt * 20.0)); pitch = lerpf(pitch, to_pitch, 1.0 - exp(-dt * 20.0))
	vel = vel.lerp((pos - was) / maxf(dt, 0.001) if was.distance_to(pos) < 4.0 else to_v, 1.0 - exp(-dt * 14.0))
	fell_t = maxf(0.0, fell_t - dt)
	var s := stand; s.pos = pos; s.vel = vel; s.yaw = yaw; s.pitch = pitch; s.grounded = flags & GROUND != 0; s.speed_xz = Vector2(vel.x, vel.z).length()
	s.hp = maxf(1.0, hp * s.max_hp) if up() else 0.0; s.out = not up(); s.held = flags & HELD != 0; s.toss_on = false; s.zero_g = false; s.shake = 0.0; s.fear_t = 0.0; s.stun_t = 0.0; s.invuln = 0.0; s.low = low

## his shots, seen and heard: so many since the last packet
func _fired(k: int, c: Crew) -> void:
	fired += k
	if flags & SEAT != 0: return   # (at a Vulcan: CrewRaid has that)
	_kick = 1.0; _flash = 0.045; var W: Dictionary = Weapons.LIST.get(gun, Weapons.EXTRA.get(gun, {})); var post := _post(c)
	if c.toy(): Snd.toy("toy_shot_" + gun, 0.5, eye(), 1.0)
	else: Snd.play("shot_" + str(W.get("sound", Weapons.LIST.rifle.sound)), 0.55, eye())
	if c.fx == null: return
	if W.get("grenade", false) or W.get("rocket", false) or W.get("flame", false): return   # (what flies out of these is told by itself: Crew.THROWN)
	var d := Basis.from_euler(Vector3(pitch, yaw, 0.0), EULER_ORDER_YXZ) * Vector3(0, 0, -1); var o := eye(); var from := muzzle() if post == null else (c.game.world.rampart.posts as GunPosts).muzzle_of(post)
	for i in mini(k, 2):
		var q := (d + Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * 0.012).normalized(); var far := float(W.get("range", 80.0))
		var l: float = Phys.rh_t if Phys.raycast_static(o, q, far) else far; var e = c.en.raycast(o, q, l)
		if e != null: l = e.t
		if gun == "laser": c.fx.laser_bolt(from, o + q * l, false, e != null)
		else: c.fx.tracer(from, o + q * l)

## the fixed gun he is at (2-N), or none
func _post(c: Crew) -> GunPosts.Post:
	if flags & POST == 0 or c.game.world.rampart == null or c.game.world.rampart.posts == null: return null
	var i := mount - Crew.AT_POST; var L: Array = c.game.world.rampart.posts.list; return L[i] if i >= 0 and i < L.size() else null
func muzzle() -> Vector3:
	if held == null: return eye() + Basis(Vector3.UP, yaw) * Vector3(0.14, -0.16, -0.6)
	return held.global_transform * Vector3(0.0, 0.03, -absf(float(GunModels.MUZZLE.get(gun, [-0.4])[0]))) if held_id == gun else held.global_position

# ---------------- his body ----------------
## made as the stage is (a tenth of a second), not with a picture nobody sees
func make(c: Crew) -> void:
	if body != null or DisplayServer.get_name() == "headless" or c.game.rm != null: return   # (stage 6: he is one of the realm's: CrewRealm)
	body = Hero.new(kind); body.name = "Friend%d" % seat; c.m.add_child(body)
	body.floor_at = func(x: float, y: float, z: float) -> float: return Phys.ground_at(x, y + 0.2, z, 0.1)
	body.nap_at = func(x: float, z: float) -> float: return ToyRoom.rug(x, z) if c.m.world.toy != null else 0.0
	if c.toy(): body.make_canopy()
	body.visible = false
func clear() -> void:
	if body != null and is_instance_valid(body): body.queue_free()
	for k: String in _models:
		if is_instance_valid(_models[k]): (_models[k] as Node3D).queue_free()
	body = null; held = null; _models.clear(); stand.crew = null

## the weapon as the first person's own model of it, a copy without the hands that hold it there; a gun with the parts and the paint he has
## put on it (1.119.0: each of us brings his own guns, and his game says how they look: Coop.seats). A toy of stage 5 and 응애's rifle are
## built anew, loaded and at rest (sooner done than a copy, and the fire of yours does not light his)
func _model(id: String, c: Crew) -> Node3D:
	var key := ("toy/" if c.toy() else "") + id
	if _models.has(key): return _models[key]
	var src: Node3D = c.m.toy_models.get(id) if c.toy() else c.m.gun_models.get(id)
	if src == null: return null
	var look: Dictionary = Coop.seats[seat].get("look", {}) if Coop.seats[seat] != null else {}; var a: Array = look.get(id, Custom.PLAIN); var gun_ := not c.toy() and id != "laser"
	var n: Node3D = c.m.gm_models.twin(id, a, c.m.cloak.beneath) if gun_ else Toys.build(id) if c.toy() else LaserArt.build()
	c.m.add_child(n); n.visible = false; var mag := float(Custom.weapon(id).mag)
	if c.toy(): Toys.pose(n, id, -1.0, mag, mag, 9.0)
	elif not gun_: LaserArt.pose(n, -1.0, mag, mag, 9.0); FarArt.on_laser(n, a[0] == "far")
	var hands: Array = []
	for nm: String in ["rhand", "rindex", "rthumb", "rarm", "lhand", "lforearm", "pinch", "arms"]: hands.push_back(n.get_node_or_null(nm))
	for h in hands:
		if h != null: (h as Node3D).visible = false; h.set_meta("hand", true)
	_plain(n); _models[key] = n; return n
## on the world's own layer, not the hand's
static func _plain(n: Node) -> void:
	if n is VisualInstance3D: (n as VisualInstance3D).layers = 1
	if n is GeometryInstance3D: (n as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for x in n.get_children(): _plain(x)

func draw(dt: float, c: Crew) -> void:
	_kick = maxf(0.0, _kick - dt * 9.0); _flash = maxf(0.0, _flash - dt)
	if body == null: return
	var far := pos.distance_to(c.you.pos); body.visible = here and heard and not flags & OUT != 0 and far < 160.0
	if not body.visible: _hide(); return
	var h := body; var f := flags; var fallen := f & DOWN != 0; var bare := f & NONE != 0 or fallen; var mt = c.by.get(mount) if mount > 0 and mount < Crew.AT_POST else null; var post := _post(c)
	h.at = pos; h.yaw = yaw; h.pitch = clampf(pitch, -1.45, 1.45); h.vel = vel; h.ground = f & GROUND != 0; h.ads = ads; h.crouch = smoothstep(0.0, 1.0, low); h.stun = 1.0 if f & STUN != 0 else 0.0
	h.sprint = clampf((Vector2(vel.x, vel.z).length() - 5.4) / 1.4, 0.0, 1.0); h.jolt = Vector3(-_kick * 0.02, 0.0, 0.0)
	var sat: bool = f & SEAT != 0 and c.own is CrewRaid
	h.how = "ride" if sat else "down" if fallen else "ride" if mt != null else "held" if f & HELD != 0 else "chute" if f & CHUTE != 0 and c.toy() else "float" if f & (FLOAT | CHUTE) != 0 else "feet"
	if mt != null:
		h.at = Animals.seat_of(mt); h.saddle = mt.pos + Vector3(0, float(mt.H) * 0.72, 0); h.saddle_yaw = float(mt.yaw) + PI; h.saddle_w = float({"zebra": 0.27, "giraffe": 0.33, "elephant": 0.62}.get(mt.type, 0.35)); h.ground = true; h.irons.clear()
		if mt.art != null and mt.type == "zebra": h.saddle = mt.art.rider(ZebraArt.SIT); h.irons.append_array([mt.art.rider(ZebraArt.STIRRUP), mt.art.rider(ZebraArt.STIRRUP * Vector3(-1, 1, 1))])
	h.shadow(c.en.esh > 0.0 and far < 45.0, c.toy()); h.grips = [null, null]
	if sat: (c.own as CrewRaid).seated(self, h, fallen)
	if post != null: _at_post(post, dt)
	else: h.braced = maxf(0.0, h.braced - dt / 0.25); h.squat = maxf(0.0, h.squat - dt * 2.5); h.prone = maxf(0.0, h.prone - dt / 0.5); h.bed = 0.0
	var n: Node3D = null if bare or f & (POST | SEAT) != 0 else _model(gun, c)
	if n != held:
		if held != null: held.visible = false
		held = n; held_id = gun
	h.guard = lerpf(h.guard, 0.0 if bare else 1.0, 1.0 - exp(-dt * 8.0))
	if n != null: n.visible = true; _hold(n, c)
	h.blade = lerpf(h.blade, _blade, 1.0 - exp(-dt * 9.0)); h.step(dt)

## at one of 2-N's fixed guns: standing up to it or lying behind it, as near as his arms ask, both hands on its grips (View3._at_gun has
## you there so)
var _back := 1.0
func _at_post(p: GunPosts.Post, dt: float) -> void:
	var h := body; var flat := p.prone(); var tip: Transform3D = (p.rig.tip as Node3D).global_transform; var T := (p.rig.tip as Node3D).transform.basis; var two := MgArt.palms(p.rig, -1.0); var H := p.pin.y - pos.y; var sh: Vector3 = h.R[HeroArt.UA_R]; var d := 9.0; var k: float = h.L.k
	h.prone = minf(1.0, h.prone + dt / GunPosts.LIE) if flat else 0.0; h.bed = 0.14 if flat else 0.0; h.braced = 0.0 if flat else lerpf(h.braced, 1.0, 1.0 - exp(-dt * 9.0)); h.blade = 0.0
	if not flat: h.squat = lerpf(h.squat, clampf(sh.y - 0.10 - (H + minf((T * (two[0][0] as Vector3)).y, (T * (two[1][0] as Vector3)).y) + 0.30), 0.0, (h.R[HeroArt.HIPS] as Vector3).y * 0.5), 1.0 - exp(-dt * 12.0))
	for i in 2:
		var q: Vector3 = T * (two[i][0] as Vector3); var s := Vector3(sh.x * (1.0 if i == 1 else -1.0), 0.365 if flat else sh.y - 0.10 - h.squat, -0.42 * k if flat else -0.06); var r := View3.ARM * k; var dx := q.x - s.x; var dy := H + q.y - s.y
		d = minf(d, q.z + sqrt(maxf(0.02, r * r - dx * dx - dy * dy)) - s.z)
		h.grips[i] = [tip * (two[i][0] as Vector3), tip.basis * (two[i][1] as Vector3), tip.basis * (two[i][2] as Vector3), "post", Vector3(0.62 if i == 1 else -0.62, -1.0, 0.20) if flat else Vector3(0.55 if i == 1 else -0.55, -1.0, 0.10)]
	_back = lerpf(_back, clampf(d, 1.36 if flat else 0.56, 1.70 if flat else 1.06), 1.0 - exp(-dt * 9.0)); h.at = Vector3(p.pin.x + sin(p.yaw) * _back, pos.y, p.pin.z + cos(p.yaw) * _back); h.yaw = p.yaw; h.pitch = p.pitch; h.vel = Vector3.ZERO; h.ground = true

var _blade := 0.0
func _hide() -> void:
	if held != null: held.visible = false
	held = null; held_id = ""
## the weapon before his shoulders, his two hands on it (as View3 holds yours: HOLD, WAY)
func _hold(n: Node3D, c: Crew) -> void:
	var H: Array = (View3.TOY if c.toy() else View3.HOLD).get(gun, View3.HOLD.rifle); var Y := Basis(Vector3.UP, yaw); var A := Y * Basis(Vector3.RIGHT, clampf(pitch, -1.3, 1.3)); var E := pos + Vector3(0, Player.EYE - 0.64 * low, 0) + Y * body.sway()
	if body.how == "ride": E = body.saddle + Vector3(0, 0.72, 0)
	var off: Vector3 = (H[0] as Vector3) + View3.AIM_BY * ads + Vector3(0.0, 0.004, 0.05) * _kick; var dip := 0.32 * body.sprint + (0.3 if flags & RELOAD != 0 else 0.0)
	var T := Transform3D(A, E + Y * View3.PIVOT - A * View3.PIVOT) * Transform3D(Basis(Vector3.RIGHT, -dip) * Basis(Vector3.UP, 0.5 * body.sprint), off); n.global_transform = T; _blade = float(H[1])
	if n.has_meta("hands"):   # (his gun's own, at rest: yours are at work on yours)
		var hs: Array = n.get_meta("hands")
		for i in 2: var h: Node3D = hs[2 if i == 0 else 0]; var w: Array = View3._way_of(str(H[2]) if i == 0 else "r", T.basis); body.grips[i] = [T * h.position, w[0], w[1], gun]
		return
	var r: Node3D = n.get_node_or_null("rhand"); var l: Node3D = n.get_node_or_null("lhand"); var w0: Array = View3._way_of("r", T.basis); var w1: Array = View3._way_of(str(H[2]), T.basis)
	if r != null: body.grips[1] = [T * r.transform * (View3.R_PALM.get(gun, Vector3.ZERO) as Vector3), w0[0], w0[1], gun]
	if View3.L_REST.has(gun): body.grips[0] = [T * (View3.L_REST[gun] as Vector3), w1[0], w1[1], gun]
	elif l != null:
		var at_ := Vector3.ZERO
		for k: String in View3.L_PALM:
			if k == gun or k.begins_with(gun + "/"): at_ = View3.L_PALM[k][0]; break
		body.grips[0] = [T * l.transform * at_, w1[0], w1[1], gun]
