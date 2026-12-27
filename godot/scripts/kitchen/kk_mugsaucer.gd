class_name KkMugsaucer
extends KkBase
## The kitchen's washing-up saucers (1.101.0): ten, a plate and a mug flown by a pea. It hangs over your head and shoots peas,
## and now and then puts its light on another toy, lifts it, flies it over you and lets go (a ring on the floor shows where:
## step out). Wet, it slips: it spins out of control and comes down in pieces, on whatever is under it. One light at a time
## may be on (two when fewer than half are left)

const PARTS := [{"id": "dome", "o": Vector3(0.0, 0.95, 0.0), "r": 0.62, "mult": 1.5, "weak": true}, {"id": "plate", "o": Vector3(-1.05, 0.55, 0.0), "o2": Vector3(1.05, 0.55, 0.0), "r": 0.42, "mult": 1.0}, {"id": "plate2", "o": Vector3(0.0, 0.55, -1.05), "o2": Vector3(0.0, 0.55, 1.05), "r": 0.42, "mult": 1.0}]
const HIGH := 5.4; const ROUND := 9.5       # it hangs this high over your feet, this far off
const PEAS := {"n": 3, "gap": 0.2, "speed": 22.0, "lead": 0.32, "wind": 0.5, "rest": Vector2(1.5, 2.7)}
const FLY := 5                    # as many come for you from across the room at once: the next takes off as one goes down (nearer than NIGH they all do)
const NIGH := 34.0
const LIFT := {"far": 15.0, "wind": 0.9, "up": 1.5, "hang": 1.9, "over": 0.85, "speed": 9.5, "rest": Vector2(4.0, 7.0), "time": 7.5}
const SPIN := {"t": 1.7, "r": 2.6, "dmg": 90.0, "you": 22.0}   # wet: how long till it is down, what it does to what it comes down on
const LIGHT := ["fruit", "candybox", "panegg", "pepper", "icepenguin"]   # what it can lift

static var said := 0

static func variants() -> Array:
	var out: Array = []
	for i in SaucerArt.N: out.push_back({"look": i})
	return out
static func far_key(e: Enemies.Foe) -> String: return SaucerArt.key(e.k.look)
static func reset() -> void: said = 0
static func extras() -> void:
	SaucerArt.beam_mesh(); KeepsakeArt.mesh("kk_saucer_hoop", SaucerArt.hoop, 0)
	for i in 5: KeepsakeArt.mesh("kk_saucer_shard%d" % i, func(k: ArtKit) -> void: shard(k, i), 1)

static func rig(_t: ToyFoes, e: Enemies.Foe, opts: Dictionary) -> void:
	var k := e.k; var i := posmod(int(opts.get("look", 0)), SaucerArt.N); k.look = i; var key := SaucerArt.key(i)
	k.root = KeepsakeArt.joint(e.g, Vector3(0.0, 0.55, 0.0)); k.bod = KeepsakeArt.joint(k.root, Vector3(0.0, -0.55, 0.0)); k.disc = KeepsakeArt.joint(k.bod, Vector3.ZERO)
	k.plate_mi = KeepsakeArt.part(e, k.disc, key + "_plate", func(a: ArtKit) -> void: SaucerArt.plate(a, i)); KeepsakeArt.part(e, k.disc, "kk_saucer_lamps", SaucerArt.lamps, Transform3D.IDENTITY, false, SaucerArt.lamp_mat())
	k.top = KeepsakeArt.joint(k.bod, SaucerArt.DOME); k.mug_mi = KeepsakeArt.part(e, k.top, key + "_mug", func(a: ArtKit) -> void: SaucerArt.mug(a, i))
	k.pilot = KeepsakeArt.joint(k.bod, SaucerArt.PILOT); k.pea_mi = KeepsakeArt.part(e, k.pilot, key + "_pea", func(a: ArtKit) -> void: SaucerArt.pilot(a, i))
	k.gl = KeepsakeArt.part(e, k.top, "kk_saucer_dome", SaucerArt.dome, Transform3D.IDENTITY, false, SaucerArt.dome_mat()); (k.gl as MeshInstance3D).set_meta("no_cast", true)
	e.fly = true; e.parts = PARTS.duplicate(true); e.eye_h = 0.95; e.muzzle = Vector3(0.0, 0.3, 0.5)
	k.st = "rack"; k.fv = Vector3.ZERO; k.spin = 0.0; k.orbit = float(int(k.id)) * 2.399; k.cargo = null; k.left = 0; k.next = 0.0; k.lift = 0.0; k.dip = 0.0; k.wsp = 0.0
	if k.has("warm"): return
	k.beam = MeshInstance3D.new(); (k.beam as MeshInstance3D).mesh = SaucerArt.beam_mesh(); (k.beam as MeshInstance3D).material_override = SaucerArt.beam_mat(); (k.beam as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; (k.beam as MeshInstance3D).visible = false; e.g.add_child(k.beam)
	k.hoops = []
	for j in 3: var h := MeshInstance3D.new(); h.mesh = KeepsakeArt.mesh("kk_saucer_hoop", SaucerArt.hoop, 0); h.material_override = SaucerArt.lamp_mat(); h.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; h.visible = false; e.g.add_child(h); (k.hoops as Array).push_back(h)
static func place(_t: ToyFoes, put: Callable, at: Callable) -> void:
	var C := ToyKitchen.COUNTER_Y
	# six in the dish rack among the plates (a little over it), four on the counter beside it and by the sink
	for i in 6: put.call("mugsaucer", {"x": 59.0 + 5.2 * (i % 2), "z": -10.4 + 4.1 * (i / 2), "y": C + 4.15}, {"look": i, "yaw": -PI / 2.0 + 0.3 * (i % 3 - 1)})
	for i in 4: KitchenFoes.put_in(put, at, "mugsaucer", [[52.5, 55.0, -14.0, 1.0, C], [52.5, 64.0, 2.0, 12.0, C], [52.0, 66.0, -50.0, -38.0, C]], {"look": 6 + i, "yaw": -PI / 2.0}, 5.0, 1.6)

# ---------------- its mind ----------------
static func act(t: ToyFoes, e: Enemies.Foe, dt: float, dist: float, to: Vector2, face_yaw: float) -> void:
	var k := e.k
	if str(k.st) == "spin": _slip(t, e, dt); return
	if not e.alert: return   # (parked)
	if str(k.st) == "rack":
		if (dist > NIGH and e.hp >= e.max_hp and _flying(t) >= FLY) or (t.en.crew != null and not t.en.crew.keeps(e)): return
		k.st = "up"; k.up_t = 0.0; LivingFx.sfx_near("toy_k_ufo_up", e.pos, 0.8)
	if str(k.st) == "up":
		k.up_t = float(k.up_t) + dt; KitchenFoes.glide(e, (k.home as Vector3) + Vector3(0.0, 4.5, 0.0), 6.0, dt)
		if float(k.up_t) > 0.9: k.st = "fly"
		return
	KitchenFoes.turn(e, face_yaw, 4.0, dt)
	if str(k.st) == "lift": _lift(t, e, dt, dist); return
	# round you, over your head
	var p := t.player; var a := float(k.orbit) + float(k.t) * 0.3 * (1.0 if int(k.id) % 2 == 0 else -1.0); var far := ROUND + 2.0 * sin(float(k.t) * 0.7 + float(k.ph))
	var away := atan2(e.pos.x - p.pos.x, e.pos.z - p.pos.z); var ang := KitchenFoes.open_side(e, away + 0.9 * sin(a), far, HIGH); var want := p.pos + Vector3(sin(ang) * far, HIGH + 0.8 * sin(float(k.t) * 1.1 + float(k.ph)), cos(ang) * far)
	KitchenFoes.glide(e, want + _shy(t, e), e.speed * (2.4 if dist > 24.0 else 1.0), dt, 2.0)
	if KitchenFoes.doing(e, "peas"):
		if KitchenFoes.due(e) and KitchenFoes.now() >= float(k.next):
			k.next = KitchenFoes.now() + float(PEAS.gap); k.left = int(k.left) - 1; var from := KitchenFoes.world_of(e, e.muzzle); var d := (KitchenFoes.you() + Vector3(p.vel.x, 0.0, p.vel.z) * float(PEAS.lead) - from).normalized()
			d = (d + Vector3(KitchenFoes.rng.randf_range(-1, 1), KitchenFoes.rng.randf_range(-1, 1), KitchenFoes.rng.randf_range(-1, 1)) * 0.02).normalized()
			KitchenShots.fire("pea", e, from + d * 0.3, d * float(PEAS.speed)); k.dip_v = -3.0; LivingFx.sfx_near("toy_k_pea", from, 0.6, 0.04)
			if int(k.left) <= 0: KitchenFoes.done(e, KitchenFoes.rng.randf_range((PEAS.rest as Vector2).x, (PEAS.rest as Vector2).y))
		return
	if not KitchenFoes.able(e) or dist > float(e.T.sight): return
	if KitchenFoes.now() > float(k.get("lift_t", 0.0)) and _beams(t) < (1 if _whole(t) > 5 else 2):
		var c := _choose(t, e)
		if c != null:
			k.st = "lift"; k.cargo = c; k.lt = 0.0; k.lph = "come"; c.k.wanted = int(k.id); return
		k.lift_t = KitchenFoes.now() + 2.0
	if e.los: KitchenFoes.start(e, "peas", PEAS.wind, "glint", KitchenFoes.world_of(e, e.muzzle), 0.7); k.left = int(PEAS.n); k.next = 0.0
static func _shy(t: ToyFoes, e: Enemies.Foe) -> Vector3:
	var out := Vector3.ZERO
	for o: Enemies.Foe in t.en.list:
		if o == e or o.type != "mugsaucer" or not o.alive: continue
		var d := e.pos - o.pos; var l := d.length()
		if l < 5.0: out += (d / l if l > 0.05 else Vector3.RIGHT) * (5.0 - l) * 1.5
	return out
static func _flying(t: ToyFoes) -> int: return t.en.list.reduce(func(a: int, o: Enemies.Foe) -> int: return a + (1 if o.type == "mugsaucer" and o.alive and str(o.k.st) != "rack" else 0), 0)
static func _whole(t: ToyFoes) -> int: return t.en.list.reduce(func(a: int, o: Enemies.Foe) -> int: return a + (1 if o.type == "mugsaucer" and o.alive else 0), 0)
static func _beams(t: ToyFoes) -> int: return t.en.list.reduce(func(a: int, o: Enemies.Foe) -> int: return a + (1 if o.type == "mugsaucer" and o.alive and str(o.k.st) == "lift" else 0), 0)
## the toy it would lift: a light one near it, on its feet, nobody else's
static func _choose(t: ToyFoes, e: Enemies.Foe) -> Enemies.Foe:
	var best: Enemies.Foe = null; var b := float(LIFT.far)
	for o: Enemies.Foe in t.en.list:
		if not o.alive or not (o.type in LIGHT) or o.k.has("held") or o.k.has("fall") or KitchenFoes.up(o) or float(o.k.stun) > 0.0: continue
		if o.k.has("wanted") and int(o.k.wanted) != int(e.k.id): continue
		var l := Vector2(o.pos.x - e.pos.x, o.pos.z - e.pos.z).length()
		if l < b and o.pos.y < e.pos.y - 1.5 and o.pos.distance_to(t.player.pos) > 4.0 and Phys.line_of_sight(e.pos + Vector3(0.0, 0.2, 0.0), o.pos + Vector3(0.0, o.H, 0.0)): best = o; b = l
	return best
static func _free_cargo(e: Enemies.Foe, v := Vector3.ZERO) -> void:
	var c: Enemies.Foe = e.k.cargo; e.k.cargo = null
	if c != null and int(c.k.get("wanted", -1)) == int(e.k.id): c.k.erase("wanted")
	if c != null and c.alive and int(c.k.get("held", -1)) == int(e.k.id): KitchenFoes.drop(c, v)
	if int(e.k.get("ring", -1)) >= 0: LivingFx.cancel(int(e.k.ring)); e.k.ring = -1
## over the toy it chose, the light on it, up with it, over you, and let go
static func _lift(t: ToyFoes, e: Enemies.Foe, dt: float, _dist: float) -> void:
	var k := e.k; var c: Enemies.Foe = k.cargo; k.lt = float(k.lt) + dt; var p := t.player
	if c == null or not c.alive or p.hp <= 0.0 or int(c.k.get("held", k.id)) != int(k.id): _free_cargo(e); _back(e); return   # (협동: two may have wanted the same one, on two copies: it is his who has it)
	match str(k.lph):
		"come":
			var want := c.pos + Vector3(0.0, c.H + 3.0, 0.0); var l := KitchenFoes.glide(e, want, LIFT.speed, dt, 4.0)
			if l < 0.7: k.lph = "light"; k.lt = 0.0; LivingFx.sfx_near("toy_k_beam", e.pos, 0.9)
			elif float(k.lt) > 3.2 or c.pos.distance_to(p.pos) < 3.0: _free_cargo(e); _back(e)
		"light":
			KitchenFoes.glide(e, c.pos + Vector3(0.0, c.H + 3.0, 0.0), LIFT.speed, dt, 4.0); k.lift = minf(1.0, float(k.lift) + dt * 3.0)
			if float(k.lt) >= float(LIFT.wind):
				if (KitchenFoes.up(c) and c.type != "fruit") or c.k.has("fall") or Vector2(c.pos.x - e.pos.x, c.pos.z - e.pos.z).length() > 2.2: _free_cargo(e); _back(e); return
				KitchenFoes.cancel(c); c.k.air = false; c.k.held = int(k.id); c.k.erase("fall"); k.lph = "carry"; k.lt = 0.0; k.gap = e.pos.y - (c.pos.y + c.H); KitchenFoes.note("lifted")
		"carry":
			var over := Vector3(p.pos.x, maxf(p.pos.y, KitchenFoes.under(p.pos)) + 4.2 + c.H + float(LIFT.up), p.pos.z); var flat := Vector2(over.x - e.pos.x, over.z - e.pos.z).length()
			var want := over + Vector3(p.vel.x, 0.0, p.vel.z) * 0.25; var d := Vector2(want.x - c.pos.x, want.z - c.pos.z)
			if d.length() > 0.5 and _in_way(c, d.normalized()): want = e.pos + Vector3(0.0, 5.0, 0.0)   # (a counter before what hangs under it: up first, then across)
			KitchenFoes.glide(e, want, LIFT.speed, dt, 3.5)
			if flat < 1.6 and float(k.lt) > 0.8 and e.pos.y > over.y - 1.4:
				k.lph = "over"; k.lt = 0.0; k.spot = Vector3(e.pos.x, Phys.ground_at(e.pos.x, c.pos.y, e.pos.z, 0.2), e.pos.z); k.ring = LivingFx.telegraph(k.spot, KitchenFoes.DROP.r, float(LIFT.over) + 0.35, "ring"); LivingFx.sfx_near("toy_k_beam_over", e.pos, 0.9)
			elif float(k.lt) > float(LIFT.time): _free_cargo(e, Vector3.ZERO); _back(e); return
		"over":
			KitchenFoes.glide(e, Vector3((k.spot as Vector3).x, e.pos.y, (k.spot as Vector3).z), 3.0, dt, 5.0)
			if float(k.lt) >= float(LIFT.over): k.ring = -1; KitchenFoes.note("dropped"); k.sq_v = 6.0; _free_cargo(e, Vector3(0.0, -3.0, 0.0)); _back(e); return
	if int(c.k.get("held", -1)) == int(k.id):   # (hung in the light, turning; not through the side of anything)
		k.gap = lerpf(float(k.gap), LIFT.up, 1.0 - exp(-dt * 2.4)); var hp := c.pos.lerp(Vector3(e.pos.x, e.pos.y - float(k.gap) - c.H, e.pos.z), 1.0 - exp(-dt * 12.0))
		var was := KitchenFoes.out_of(c.pos + Vector3(0.0, 0.01, 0.0), c.R * 0.8, c.H * 0.8); var dx := hp.x - c.pos.x; var dz := hp.z - c.pos.z
		var on := LivingFoes.held(was, Phys.move_xz(was, dx, dz, c.R * 0.8, c.H * 0.8, 0.0)[0], dx, dz, c.R * 0.8, c.H * 0.8)
		# (nor up through the table over it, nor down into the one it hangs over: once in it, it would come out at the table's far end, 1.113.0)
		var top := Phys.ceil_at(on.x, c.pos.y, on.z, c.R * 0.8, c.H * 0.8) - c.H
		c.pos = Vector3(on.x, maxf(minf(hp.y, top), Phys.ground_at(on.x, c.pos.y + 0.3, on.z, c.R * 0.5)), on.z); c.yaw += dt * 1.6; c.vy = 0.0; c.k.held = int(k.id)
static func _in_way(c: Enemies.Foe, d: Vector2) -> bool:
	return [0.6, 1.6, 2.8].any(func(f: float) -> bool: return Phys.collide_at(c.pos.x + d.x * f, c.pos.y + 0.05, c.pos.z + d.y * f, c.R, c.H) != null)
static func _back(e: Enemies.Foe) -> void: e.k.st = "fly"; e.k.lift_t = KitchenFoes.now() + KitchenFoes.rng.randf_range((LIFT.rest as Vector2).x, (LIFT.rest as Vector2).y); KitchenFoes.done(e, 1.2)

## wet: no hold on the air any more
static func _soak(e: Enemies.Foe, dir: Vector3) -> void:
	var k := e.k
	if str(k.st) == "spin": return
	_free_cargo(e); KitchenFoes.cancel(e); k.st = "spin"; k.sp_t = 0.0; k.erase("fall"); k.v = Vector3(dir.x, 0.0, dir.z).normalized() * 3.5 + Vector3(0.0, 2.6, 0.0); k.wsp = 9.0; KitchenFoes.note("slipped"); LivingFx.sfx_near("toy_k_slip", e.pos, 1.0)
static func _slip(t: ToyFoes, e: Enemies.Foe, dt: float) -> void:
	var own: bool = t.en.crew == null or t.en.crew.keeps(e)   # (협동: what it comes down on, and it itself, are broken by the copy that keeps it)
	if e.k.has("down") and not own: return
	var k := e.k; k.sp_t = float(k.sp_t) + dt; k.wsp = minf(26.0, float(k.wsp) + dt * 14.0); e.yaw += float(k.wsp) * dt; var tt := float(k.sp_t); var a := tt * 7.0
	k.v = (k.v as Vector3) + Vector3(cos(a), 0.0, sin(a)) * 14.0 * dt
	if KitchenFoes.fx_rng.randf() < dt * 22.0: KitchenBreak.burst(t.brk, KitchenFoes.world_of(e, Vector3(0.0, 0.4, 0.0)), Color(0.7, 0.88, 1.0), 2, 4.0, 0.045)
	if KitchenFoes.flight(e, dt, 7.0 + 8.0 * tt, 0.6) or tt > 5.0:
		var at := e.pos; KitchenFoes.note("crashed"); LivingFoes.thud(at, 0.5, 18.0); KitchenFoes.dust(at, 9, 3.4)
		for o: Enemies.Foe in t.en.list.duplicate() if own else []:
			if o != e and o.alive and o.pos.distance_to(at) < float(SPIN.r) + o.R: t.en.cause = ""; t.en.damage(o, SPIN.dmg, o.pos + Vector3(0.0, o.H * 0.5, 0.0), (o.pos - at).normalized(), false)
		if KitchenFoes.reaches(at, 1.7, 2.0): KitchenFoes.hit_you(e, SPIN.you, at, 5.0)
		if not own: e.k.down = true; return
		t.en.cause = "shotgun"; t.en.damage(e, e.hp + 1.0, at + Vector3(0.0, 0.5, 0.0), Vector3.DOWN, false)
static func stunned(_t: ToyFoes, e: Enemies.Foe, dt: float) -> void: KitchenFoes.glide(e, e.pos, 1.0, dt)

static func took(_t: ToyFoes, e: Enemies.Foe, dmg: float, _at: Vector3, dir: Vector3, _weak: bool, _part: Dictionary, cause: String) -> float:
	if cause == "shotgun" and str(e.k.st) != "spin": _soak(e, dir)
	return minf(dmg, e.hp - 1.0) if str(e.k.st) == "spin" and e.hp > 1.0 and cause != "" and dmg < e.hp + 0.5 or (cause == "shotgun" and float(e.k.get("sp_t", 9.0)) < 0.3) else dmg
static func stuff(e: Enemies.Foe, part: Dictionary) -> Array: return ["glass", Color("e4f6ff")] if str(part.get("id", "")) == "dome" else ["china", Color(SaucerArt.LOOKS[e.k.look].base)]
static func struck(_b: ToyBreak, e: Enemies.Foe, _at: Vector3, dir: Vector3, _weak: bool, _dmg: float) -> void:
	kick(e.k, "dip", 2.5); e.k.fv = (e.k.fv as Vector3) + dir * 1.6

# ---------------- its pose ----------------
static func pose(_t: ToyFoes, e: Enemies.Foe, dt: float) -> void:
	var k := e.k; var root: Node3D = k.root; var fv: Vector3 = k.fv; var parked := str(k.st) == "rack"
	k.spin = fmod(float(k.spin) + dt * (0.0 if parked else (2.2 + 3.0 * float(k.lift))), TAU); (k.disc as Node3D).rotation.y = float(k.spin)
	var dip := clampf(spring(k, "dip", 0.0, 13.0, 0.25, dt), -0.4, 0.4); var y := e.yaw; var f := fv.dot(Vector3(sin(y), 0.0, cos(y))); var r := fv.dot(Vector3(cos(y), 0.0, -sin(y)))
	if str(k.st) == "spin": root.rotation = Vector3(0.34 * sin(float(k.sp_t) * 11.0), 0.0, 0.34 * cos(float(k.sp_t) * 11.0))
	else: root.rotation = root.rotation.lerp(Vector3(clampf(f * 0.045, -0.35, 0.35) + dip, 0.0, clampf(-r * 0.045, -0.35, 0.35)), 1.0 - exp(-dt * 9.0))
	(k.pilot as Node3D).rotation = Vector3(0.12 * sin(float(k.t) * 3.0), 0.25 * sin(float(k.t) * 1.3 + float(k.ph)), -root.rotation.z * 0.6); (k.pilot as Node3D).position = SaucerArt.PILOT + Vector3(0.0, 0.02 * sin(float(k.t) * 5.0), 0.0)
	# its light: on in `lift`, reaching down to what it lifts or the floor
	var on := str(k.st) == "lift" and str(k.lph) != "come"; k.lift = clampf(float(k.lift) + dt * (3.0 if on else -4.0), 0.0, 1.0); var b: MeshInstance3D = k.get("beam")
	if b == null: return
	var L := float(k.lift); b.visible = L > 0.01
	var c: Enemies.Foe = k.cargo; var down := float(k.get("down", 4.0))
	if on and c != null: down = e.pos.y + 0.25 - (KitchenFoes.under(c.pos) if not c.k.has("held") else c.pos.y - 0.25); k.down = down
	if b.visible: b.transform = Transform3D(Basis.from_scale(Vector3(1.25 * L, maxf(down, 0.5), 1.25 * L)), Vector3(0.0, 0.25, 0.0))
	for j in 3:
		var h: MeshInstance3D = (k.hoops as Array)[j]; h.visible = L > 0.3
		if h.visible: var u := fposmod(float(k.t) * 0.9 + j / 3.0, 1.0); var w := lerpf(1.2, 0.42, u) * L; h.transform = Transform3D(Basis.from_scale(Vector3(w, 1.0, w)), Vector3(0.0, 0.25 - down * (1.0 - u), 0.0))

# ---------------- broken ----------------
## a wedge of a broken plate
static func shard(k: ArtKit, i: int) -> void:
	var a := 0.5 + 0.08 * (i % 3); var p := PackedVector2Array([Vector2(0.1, 0.0), Vector2(0.75 + 0.05 * i, -a * 0.42), Vector2(0.86, 0.02), Vector2(0.72, a * 0.45), Vector2(0.35, 0.2)])
	k.at(Vector3(-0.45, 0.0, 0.0), Vector3(-PI / 2.0, 0.0, 0.0)); k.paint("fbf8f1", 0.0, 0.15).extrude(p, 0.07, 0.012, 1); k.pop()
	k.paint("c9d4de", 0.0, 0.4).rbox(Vector3(0.3, 0.012, 0.03), Vector3(0.12, 0.04, 0.0), 0.004, 1)
static func gone(_t: ToyFoes, e: Enemies.Foe) -> void: _free_cargo(e); (e.k.beam as Node3D).visible = false; for h: Node3D in e.k.hoops: h.visible = false
## the plate in shards, the mug's handle and its lip off, and its pilot out of it, bouncing away
static func fell(b: ToyBreak, e: Enemies.Foe, _weak: bool, d: Vector3) -> void:
	var k := e.k; var L: Dictionary = SaucerArt.LOOKS[k.look]; var mid := KitchenFoes.world_of(e, Vector3(0.0, 0.6, 0.0)); var base := Color(str(L.base)); (k.gl as Node3D).visible = false
	KitchenBreak.burst(b, mid + Vector3(0.0, 0.5, 0.0), Color("e8f8ff"), 18, 4.4, 0.05); KitchenBreak.burst(b, mid, base, 14, 4.6, 0.07); KitchenBreak.burst(b, mid, Color(str(L.a)), 8, 4.0, 0.06)
	KitchenBreak.piece(b, k.pea_mi, KitchenBreak.fling(b, d, 2.4, 7.5, 1.6), KitchenBreak.spin(b, 11.0), "brick"); KitchenBreak.piece(b, k.mug_mi, KitchenBreak.fling(b, d, 2.8, 4.0, 2.0), KitchenBreak.spin(b, 9.0), "plastic")
	for j in 5: var a := TAU * j / 5.0; var q := Vector3(cos(a), 0.0, sin(a)); KitchenBreak.piece_mesh(b, KeepsakeArt.mesh("kk_saucer_shard%d" % j, func(kk: ArtKit) -> void: shard(kk, j), 1), Transform3D(Basis(Vector3.UP, -a), mid + q * 0.8), q * b.rnd(2.0, 4.0) + Vector3(0.0, b.rnd(1.5, 4.0), 0.0) + d * 1.5, KitchenBreak.spin(b, 8.0), "plastic")
	e.g.visible = false; k.g_taken = false; LivingFx.sfx_near("toy_k_crash", mid, 1.0, 0.03)
