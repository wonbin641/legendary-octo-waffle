class_name CrewRealm
extends CrewPart
## Stage 6 as the host's people, in 협동 (1.115.0): 6-1's wood and 6-B's caldera, each of us with warriors of his own as one has them
## alone (ModeLone). A friend's warrior is one of the realm's fighters like any other of "us" (Realm.all, brain "pal"):
##   where he is    is the Friend's (Crew, STATE)
##   his hands      come twenty times a second (hands, bytes): the trigger, the right button, where he looks, what is in the weapon;
##                  the same kit does with them here what it did there (play). What he does once (Shift, the bomb, the dagger, the
##                  parry, the ultimate) comes as a letter (did, word)
##   his blows      harm nobody here: that is his own copy's to say, and comes as any blow does (Crew.hit; Realm.hurt leaves his out).
##                  What burns them is gathered for a moment before it is told (ModeLone._owe)
##   his turret     is seen, in the way and shooting here too; what is left of it is his copy's word, and only those who go for him
##                  go for it (swap)
## Of the stage's own: more of them on the same ledges (room); a blow, an aim, an ambush of theirs begun here as the word of it comes
## (at, placed); the great moves of the two masters chosen by the copy that keeps them (chose); a brazier, a cap, a cactus broken by
## one of us broken for all (broke)

enum { FIRE = 1, ALT = 2, LOAD = 4, FULL = 8, SEAL = 16 }
const HANDS_T := 1.0 / 20.0      # so often his hands are told
const HANDS := 12                # bytes of it
const DEAF := 0.5                # nothing heard for so long: his hands are off it
const TOWER_T := 0.2             # so often what is left of my turret is told
const STEP := 3.0                # further than this at once: a step through the air
const STEPS := ["elf_mage", "dm_adept", "archmage", "inquisitor"]

var rm: Realm; var fk: Folk
var them := {}                   # seat -> his warrior (Realm.Fighter)
var said := {}                   # seat -> his hands as last heard of
var misty := false               # one of us has the mist up over the moonwell
var _well := {}; var _bits := 0; var _hands_t := 0.0; var _mine = null; var _off := false; var _tw_t := 0.0; var _tw := {}   # (_tw: fighter id -> [what was told of his turret, the turret])

func _init(crew: Crew) -> void:
	super(crew); rm = c.game.rm; fk = c.en.folk; rm.co = self
	for s: int in c.pals:
		var p: Friend = c.pals[s]; var f := rm.add("us", rm.me.race); f.name = p.name; f.brain = {"pal": s}; f.pos = rm.me.pos
		f.max_hp = full(f.race); f.hp = f.max_hp; them[s] = f; said[s] = {}; p.tall = f.H + 0.22
func end() -> void:
	if rm != null: rm.co = null
	rm = null; fk = null; them.clear(); said.clear(); _mine = null; _tw.clear(); super()
## (a friend out of the room: his warrior off the field, his turret with him)
func gone(s: int) -> void:
	var f: Realm.Fighter = them.get(s)
	if f == null: return
	var th := _tower_of(f)
	if not th.is_empty(): th.hp = 0.0
	rm.drop(f); them.erase(s); said.erase(s); _well.erase(s)
## up again (a coin), or for the end of it: whole, whoever had no warrior left too
func won() -> void:
	if rm.me != null and not rm.me.alive: (rm.mode as ModeLone).revive(0.5)
	for s: int in them: if not them[s].alive: _rises(them[s], c.pals[s])
func risen(s: int) -> void:
	if s == c.me and rm.me != null and not rm.me.alive: (rm.mode as ModeLone).revive(0.5)
## the warrior you look on at, down for good (Realm.eye: the screen)
func seen() -> Realm.Fighter: return them.get(c.watch) if c.m.co.looking() else null

# ---------------- each frame ----------------
func step(dt: float) -> void:
	misty = false
	for s: int in them:
		var f: Realm.Fighter = them[s]; var p: Friend = c.pals[s]
		if not p.heard: continue
		if f.alive and not p.up(): _falls(f)
		elif not f.alive and p.up(): _rises(f, p)
		if rm.wood == null: continue
		var wet := f.alive and Vector2(p.pos.x - ElfWood.WELL.x, p.pos.z - ElfWood.WELL.z).length() < ElfWood.WELL_R and p.pos.y < ElfWood.WELL.y + 1.2 and p.pos.y > -0.2
		_well[s] = float(_well.get(s, 0.0)) + dt if wet else 0.0
		if _well[s] >= 5.0: misty = true
	_tell_tower(dt)

func _falls(f: Realm.Fighter) -> void:
	f.alive = false; f.hp = 0.0; f.shield = 0.0; f.over = 0.0; f.charge = 0.0; f.charged = false; f.beam_on = false; f.dash_t = 0.0; f.parry_t = 0.0; f.leaping = false; f.stacks = 0
	if f.ult_t > 0.0: rm.kit.ult_end(f)
	rm.look.fell(f, null, {})
func _rises(f: Realm.Fighter, p: Friend) -> void:
	_whole(f); f.pos = p.pos; rm.look.came_back(f)
func _whole(f: Realm.Fighter) -> void: rm.mend(f); f.max_hp = full(f.race); f.hp = f.max_hp

# ---------------- whose word is whose (6-A has more of it: CrewTower) ----------------
func leads() -> bool: return true                                      # a battle's own end is this copy's to say
func full(race: String) -> float: return float(ModeLone.HP[race])
func lives() -> int: return (rm.mode as ModeLone).lives
func tells(f: Realm.Fighter) -> bool: return f.me                      # his hands and what he does are told by this copy
func counts(v: Realm.Fighter, by: Realm.Fighter, _o: Dictionary) -> bool: return not (v.brain.has("pal") or (by != null and by.brain.has("pal")))
func blow(_v: Realm.Fighter, _d: float, _elem: String, _by: Realm.Fighter, _o: Dictionary) -> void: pass
func holds(_v: Realm.Fighter) -> bool: return false                    # (he falls by another copy's word)
func burns(_v: Realm.Fighter, _dps: float, _t: float, by: Realm.Fighter, _src: String) -> bool: return not (by != null and by.brain.has("pal"))
func downs(_v: Realm.Fighter, _by: Realm.Fighter, _o: Dictionary) -> void: pass
func breaks(_th: Dictionary, _d: float, _elem: String, by: Realm.Fighter) -> bool: return not (by != null and by.brain.has("pal"))
func spared(_th: Dictionary) -> bool: return false
func bursts(_by: Realm.Fighter, _at: Vector3) -> bool: return true
func cuts(_by: Realm.Fighter, _v: Realm.Fighter, _much: float) -> bool: return true
func owns(_by: Realm.Fighter) -> bool: return true
func shot(_s: Dictionary) -> void: pass
func spot(_f: Realm.Fighter, p: Vector3) -> Vector3: return p

## a friend's warrior, a frame of him (Realm.update): where he is, where he looks, and his hands on the same weapon
func play(f: Realm.Fighter, dt: float) -> void:
	var s: int = f.brain.pal; var p: Friend = c.pals.get(s); var q: Dictionary = said.get(s, {})
	if p == null: return
	f.pos = p.pos; f.vel = Vector3(p.vel.x, 0.0, p.vel.z); f.vy = p.vel.y; f.grounded = p.flags & Friend.GROUND != 0; f.yaw = p.yaw
	if q.is_empty(): f.aim = Vector3(-sin(p.yaw) * cos(p.pitch), sin(p.pitch), -cos(p.yaw) * cos(p.pitch))
	_act(f, q, p.hp, dt)
## his hands on the weapon, as told (hp: what he has of his health, a share)
func _act(f: Realm.Fighter, q: Dictionary, hp: float, dt: float) -> void:
	if q.is_empty(): rm.kit.act(f, {}, dt); return
	if c.clock - float(q.t) > DEAF: q.bits = 0
	var b := int(q.bits); f.aim = f.aim.lerp(q.aim, 1.0 - exp(-dt * 24.0))
	f.aim = f.aim.normalized() if f.aim.length() > 0.05 else q.aim
	f.over = q.over; f.shield = q.shield; f.hp = maxf(1.0, hp * (f.max_hp + f.over)); f.gauge = q.gauge
	if q.new:   # (what is in the weapon, as it is in his: a shot too many or too few here put right)
		q.new = false; f.ammo = maxi(int(q.ammo), 0 if b & LOAD else 1)
		if f.swing_t <= 0.0: f.combo = q.combo
		if absf(f.heat - float(q.heat)) > 6.0: f.heat = q.heat
	if b & SEAL:
		if f.seal_t <= 0.0: f.heat = 100.0; rm.look.sealed(f)
		f.seal_t = maxf(f.seal_t, 0.12)
	elif f.race == "demon": f.seal_t = 0.0; f.heat = minf(f.heat, 90.0)   # (it seals when he says so)
	if f.race == "elf":   # (drawn full when he says so, and not before)
		if b & FULL and (b & ALT or f.charge > 0.0): f.charge = maxf(f.charge, float(Races.XBOW.charge)); f.charged = f.charged or b & ALT == 0
		elif b & ALT and not f.charged: f.charge = minf(f.charge, float(Races.XBOW.charge) - dt - 0.01)
	if b & LOAD == 0 and f.reload_t > 0.05: f.reload_t = 0.05
	if f.ult_t > 0.0 and float(q.ult) > f.ult_t + 0.15: f.ult_t = q.ult   # (an orc's kills lengthen it)
	if f.ult_t > 0.5 and float(q.ult) <= 0.0 and c.clock - float(f.brain.get("ult_on", -9.0)) > 0.6: rm.kit.ult_end(f)
	rm.kit.act(f, {"fire": b & FIRE != 0, "alt": b & ALT != 0, "reload": b & LOAD != 0 and f.reload_t <= 0.0}, dt)
	if f.leaping and f.grounded and c.clock - float(f.brain.get("leapt", 0.0)) > 0.35: f.leaping = false; rm.kit.landed(f)

## mine, told (the head of RealmKit.act)
func hands(f: Realm.Fighter, I: Dictionary) -> void:
	_bits |= bits_of(f, I)
	if not c.live or c.clock < _hands_t: return
	_hands_t = c.clock + HANDS_T; var b := PackedByteArray(); b.resize(1 + HANDS)
	b.encode_u8(0, 0); pack_hands(b, 1, f, _bits, I.bent if I.get("bent") != null else f.aim); Coop.toss(Coop.PART, b); _bits = 0
func bytes(from: int, b: PackedByteArray) -> void:
	if b.size() < 4 + HANDS or b[3] != 0 or not them.has(from): return
	said[from] = unpack_hands(b, 4)
static func bits_of(f: Realm.Fighter, I: Dictionary) -> int:
	return (FIRE if I.get("fire", false) else 0) | (ALT if I.get("alt", false) else 0) | (LOAD if f.reload_t > 0.0 else 0) | (FULL if f.charged else 0) | (SEAL if f.seal_t > 0.0 else 0)
## twelve bytes of it: the trigger and the rest, where he looks, what is in the weapon
func pack_hands(b: PackedByteArray, i: int, f: Realm.Fighter, bits: int, a: Vector3) -> void:
	b.encode_u8(i, bits); b.encode_s16(i + 1, roundi(atan2(-a.x, -a.z) * 10000.0)); b.encode_s16(i + 3, roundi(asin(clampf(a.y, -1.0, 1.0)) * 20000.0))
	b.encode_u8(i + 5, clampi(f.ammo, 0, 255)); b.encode_u8(i + 6, clampi(roundi(f.heat * 2.0), 0, 255)); b.encode_u8(i + 7, clampi(floori(f.gauge / float(Races.GAUGE.max) * 200.0), 0, 200)); b.encode_u8(i + 8, clampi(roundi(f.shield * 0.5), 0, 255))
	b.encode_u8(i + 9, clampi(roundi(f.over * 0.25), 0, 255)); b.encode_u8(i + 10, (f.combo & 3) | clampi(lives(), 0, 63) << 2); b.encode_u8(i + 11, clampi(roundi(maxf(0.0, f.ult_t) * 10.0), 0, 255))
func unpack_hands(b: PackedByteArray, i: int) -> Dictionary:
	var y := b.decode_s16(i + 1) / 10000.0; var x := b.decode_s16(i + 3) / 20000.0
	return {"t": c.clock, "new": true, "bits": b[i], "aim": Vector3(-sin(y) * cos(x), sin(x), -cos(y) * cos(x)), "ammo": b[i + 5], "heat": b[i + 6] * 0.5, "gauge": b[i + 7] / 200.0 * float(Races.GAUGE.max),
		"shield": b[i + 8] * 2.0, "over": b[i + 9] * 4.0, "combo": (b[i + 10] & 3) % 3, "lives": b[i + 10] >> 2, "ult": b[i + 11] * 0.1}

# ---------------- what is done once ----------------
## something I have just done (RealmKit, ModeLone), for the others
func did(l: Array, _f: Realm.Fighter = null) -> void: if c.live and not c.applying: say(l)
## my ultimate: where the stars fall, where the turret stands
func ulted(f: Realm.Fighter) -> void:
	var at = null
	if f.race == "elf":
		for i in range(rm.kit.fields.size() - 1, -1, -1):
			if rm.kit.fields[i].kind == "star" and rm.kit.fields[i].by == f: at = rm.kit.fields[i].pos; break
	elif f.race == "dwarf":
		var th := _tower_of(f)
		if not th.is_empty(): at = [th.pos, th.k, th.yaw, (th.body as RuneTower.Body).box != null]; _tw[f.id] = [float(th.hp), th]
	did(["ult", at], f)

func word(from: int, what: String, l: Array) -> void:
	match what:
		"act", "imps", "broke": _stage(from, what, l)
		"mend":   # (a friend's hammer on my turret)
			var th := _tower_of(rm.me)
			if not th.is_empty(): th.hp = minf(float(th.max), float(th.hp) + float(th.max) * float(Races.HAMMER.mend))
		_: _hand(them.get(from), what, l)
## what someone told of does once, here too
func _hand(f: Realm.Fighter, what: String, l: Array) -> void:
	var k := rm.kit
	if f == null or not f.alive: return
	match what:
		"skill":
			f.skill_n = maxi(1, f.skill_n); f.skill_gap = 0.0; f.dash_t = 0.0; f.cast_t = 0.0; f.leaping = false; var d: Vector3 = l[0]
			if f.race == "orc" and d.length() > 0.01: f.aim = d
			f.brain.leapt = c.clock; k.skill(f, d)
		"bomb":
			if Races.BOMBS.has(str(l[0])): f.bomb_kinds = [str(l[0])]
			f.bombs = 1; f.bomb_i = 0; k.bomb(f)
		"slash": f.dag_t = 0.0; f.swing_hit = true; k.slash(f)
		"parry": f.parry_cd = 0.0; k.parry(f)
		"ult":
			if f.ult_t > 0.0: k.ult_end(f)
			f.gauge = float(Races.GAUGE.max); f.ult_t = 0.0; f.cast_t = 0.0; f.brain.ult_on = c.clock
			if l[0] is Vector3: f.brain.ult_at = l[0]
			elif l[0] is Array: f.brain.tower_at = {"at": l[0][0], "k": clampf(float(l[0][1]), 0.2, 2.0), "yaw": float(l[0][2]), "solid": bool(l[0][3])}
			if f.race != "dwarf" or f.brain.has("tower_at"): k.ult(f)
			f.brain.erase("ult_at"); f.brain.erase("tower_at")
		"next":
			rm.look.fell(f, null, {}); var u := f.ult_t
			if u > 0.0: k.ult_end(f)
			_whole(f); (rm.mode as ModeLone)._step_in(f)
			c.say("%s 전사가 쓰러졌습니다 · 남은 전사 %d" % [f.name + "의", int(l[0])])
		"tower":
			var th := _tower_of(f)
			if not th.is_empty():
				if float(l[0]) <= 0.0 and bool(l[1]): th.over = true
				th.hp = clampf(float(l[0]), 0.0, float(th.max))

# ---------------- the giant turrets ----------------
func _tower_of(f: Realm.Fighter) -> Dictionary:
	for i in range(rm.kit.things.size() - 1, -1, -1):
		var th: Dictionary = rm.kit.things[i]
		if th.has("body") and th.get("by") == f and float(th.hp) > 0.0: return th
	return {}
func _tell_tower(dt: float) -> void:
	_tw_t -= dt
	if _tw_t > 0.0: return
	_tw_t = TOWER_T
	for f: Realm.Fighter in builders():
		var q: Array = _tw.get(f.id, [0.0, {}]); var th := _tower_of(f); var hp := float(th.hp) if not th.is_empty() else 0.0
		if not th.is_empty(): q[1] = th   # (the one he had last: folded away, its time up, or broken)
		if absf(hp - float(q[0])) > 0.5: q[0] = hp; did(["tower", hp, bool((q[1] as Dictionary).get("over", false))], f)
		_tw[f.id] = q
func builders() -> Array: return [rm.me] if rm.me != null and rm.me.race == "dwarf" else []
## a stroke of a hammer on it: mine is mine to mend; a friend's is told of it. true: here and now
func mends(f: Realm.Fighter, th: Dictionary) -> bool:
	if f.brain.has("pal"): return false
	if th.by == null or not (th.by as Realm.Fighter).brain.has("pal"): return true
	var s := them.values().find(th.by)
	if s >= 0: say(["mend"], them.keys()[s])
	return false
## the one of us they go for now, his turret or none (Crew._as, back)
func swap(s: int) -> void:
	if s == c.me:
		if _off: c.en.tower = _mine; _mine = null; _off = false
		return
	if not _off: _mine = c.en.tower; _off = true
	var th := _tower_of(them[s]) if them.has(s) else {}
	c.en.tower = th.body if not th.is_empty() else null
## how long ago the one they go for now last loosed his weapon (ElfWood.hides)
func since_fired() -> float:
	var f: Realm.Fighter = them.get(c.now.whom) if c.now != null else null
	return f.fired_t if f != null else 9.0

# ---------------- the stage's own ----------------
## a great move of a master's, chosen by the copy that keeps him (Folk._archmage, Hellfolk._inquisitor)
func chose(e: Enemies.Foe, ph: int, pick: int, a: float) -> void: if c.live: say(["act", e.nid, ph, pick, a])
## a brazier over, a cap burst, a cactus shattered (Caldera): for all of us
func broke(what: String, q: Dictionary) -> void:
	if c.applying or not c.live: return
	var L := _made(what)
	for i in L.size():
		if is_same(L[i], q): say(["broke", what, i]); return
func _made(what: String) -> Array: return rm.altar.braziers if what == "brazier" else rm.altar.caps if what == "cap" else rm.altar.cacti

func _stage(from: int, what: String, l: Array) -> void:
	match what:
		"act":
			var e: Enemies.Foe = c.by.get(int(l[0]))
			if e == null or not e.alive or not e.folk: return
			fk.player = c.one(e.whom); var ph := clampi(int(l[1]), 1, 3); var pick := clampi(int(l[2]), 0, 2)
			if e.type == "archmage": fk.act(e, ph, pick, float(l[3]))
			elif e.type == "inquisitor": fk.hell.act(e, ph, pick)
			fk.player = c.you
		"imps": Snd.play("rm_summon_demon", 1.0); c.say("고문관이 임프 %d마리를 불러냈습니다" % int(l[0]))
		"broke":
			if rm.altar == null: return
			var L := _made(str(l[0])); var i := int(l[1])
			if i < 0 or i >= L.size(): return
			var q: Dictionary = L[i]; c.applying = true
			match str(l[0]):
				"brazier": if not bool(q.down): rm.altar.knock(q, them.get(from))
				"cap": if float(q.t) <= 0.0: rm.altar.burst(q)
				"cactus": if float(q.t) <= 0.0: rm.altar.shatter(q, them.get(from))
			c.applying = false

## one more of them: beside him on the same ledge; one up on a deck or a cap of a mushroom, only where the whole of the place is as high
func room(e: Enemies.Foe, R: World.Rng) -> Vector3:
	var perch: bool = e.k.get("perch", false); var fly := bool(e.k.get("fly", false)) if e.k.has("dm") else false
	for i in 26:
		var a := R.next() * TAU; var r := (0.9 + 0.06 * i + R.next() * 0.3) if perch else (1.1 + 0.12 * i + R.next() * 0.7); var x := e.pos.x + cos(a) * r; var z := e.pos.z + sin(a) * r; var y := e.pos.y
		if not fly:
			y = Phys.ground_at(x, e.pos.y + 0.5, z, 0.3)
			if absf(y - e.pos.y) > 0.4: continue
			if perch and [[0.35, 0.0], [-0.35, 0.0], [0.0, 0.35], [0.0, -0.35]].any(func(q: Array) -> bool: return absf(Phys.ground_at(x + q[0], y + 0.5, z + q[1], 0.05) - y) > 0.15): continue
		if Phys.collide_at(x, y + 0.05, z, maxf(0.35, e.R), minf(e.H, 1.8)) != null or not Phys.line_of_sight(e.pos + Vector3(0, 0.9, 0), Vector3(x, y + 0.9, z)): continue
		if not c.en.list.any(func(o: Enemies.Foe) -> bool: return absf(o.pos.x - x) < 0.8 and absf(o.pos.z - z) < 0.8 and absf(o.pos.y - y) < 1.5): return Vector3(x, y, z)
	return Vector3.INF
func twinned(e: Enemies.Foe, t: Enemies.Foe) -> void: t.k.post = t.pos; t.k.perch = e.k.get("perch", false); t.yaw = e.yaw; t.g.rotation.y = t.yaw
## (called up by the Archmage or the Inquisitor)
func made(e: Enemies.Foe, _a: Array) -> void:
	if e.type == "elf_blade": e.k.wait = false; _spark(e.pos + Vector3(0, 1.0, 0))
	elif e.type == "dm_imp": fk.hell._fire_puff(e.pos)
func _spark(at: Vector3) -> void: if c.fx != null: c.fx.spark(at)

# ---------------- what each is at ----------------
func at(e: Enemies.Foe) -> String:
	if not e.folk: return ""
	var k := e.k
	if k.has("dm"):
		if e.type == "inquisitor": return "up" if k.get("roused", false) else ""
		if float(k.get("wind", 0.0)) > 0.0: return str(k.get("blow", ""))
		return "aim" if float(k.get("aim", 0.0)) > 0.0 and float(k.cd) <= 0.0 else "-"
	return "wait" if bool(k.wait) else "cut" if float(k.strike) > 0.0 else "aim" if float(k.aim) > 0.0 and float(k.cd) <= 0.0 else "-"
func busy(e: Enemies.Foe) -> bool:
	if not e.folk: return false
	var k := e.k
	return float(k.get("aim", 0.0)) > 0.0 or int(k.get("burst", 0)) > 0 or float(k.get("strike", 0.0)) > 0.0 or float(k.get("wind", 0.0)) > 0.0 or float(k.get("back", 0.0)) > 0.0 or (not k.has("dm") and float(k.fly) > 0.0)
## (it goes for another of us from here on: what it was about to do to the one before is let go, and it takes a moment to begin on you)
func turned_to(e: Enemies.Foe) -> void:
	if not e.folk: return
	var k := e.k; e.to_was = ""; k["tw"] = false; k["tw_t"] = 0.0
	if float(k.get("aim", 0.0)) > 0.0: k.aim = 0.0; fk._aim_off(e)
	if e.whom != c.me: return
	k.cd = maxf(float(k.cd), 0.5)
	if k.has("cd2"): k.cd2 = maxf(float(k.cd2), 0.8)
	if k.has("act"): k.act = maxf(float(k.act), 0.8)
	if not e.boss: k.burst = 0
## its turn here, another's to keep: a blow and an aim wait for his word of it (placed)
func minds(e: Enemies.Foe) -> void:
	if not e.folk or not c.others(e): return
	match e.type:
		"dm_guard", "dm_warden": e.k.cd = maxf(float(e.k.cd), 0.3); e.k.cd2 = maxf(float(e.k.cd2), 0.3)
		"elf_sniper", "dm_sniper": if float(e.k.aim) <= 0.0 and e.to_bs != "aim": e.k.cd = maxf(float(e.k.cd), 0.2)
func placed(e: Enemies.Foe) -> void:
	if not e.folk: return
	var k := e.k; var w := e.to_bs
	if e.type in STEPS and e.to.distance_to(e.pos) > STEP: _stepped(e)
	if not k.has("dm") and w != "" and w != "wait": k.wait = false
	if w == e.to_was: return
	e.to_was = w
	match w:
		"aim": k.cd = 0.0   # (an elf's or a demon's line of aim: laid here too, from now)
		"cut": if e.type == "elf_blade" and float(k.strike) <= 0.0 and float(k.back) <= 0.0: k.strike = 0.6; k.hit = false; Snd.play("elf_swish", 1.0, e.pos)
		"sweep", "spear", "slam", "hook": if float(k.get("wind", 0.0)) <= 0.0: fk.hell.begin(e, w)
## a step through the air told by whoever keeps it: gone here in a flash, there
func _stepped(e: Enemies.Foe) -> void:
	var up := Vector3(0, 1.2, 0)
	if e.k.has("dm"): fk.hell._fire_puff(e.pos + up); fk.hell._fire_puff(e.to + up); Snd.play("rm_rift" if e.boss else "rm_ignite", 1.0, e.to)
	else: fk._flash(e.pos + up); fk._flash(e.to + up); Snd.play("elf_blink", 1.0, e.to)
	e.vel = Vector3.ZERO

# ---------------- the screen ----------------
## what the list at the top left says of a friend on his feet: the warriors he has left
func row(s: int) -> String:
	var q: Dictionary = said.get(s, {}); return "전사 %d" % int(q.lives) if q.has("lives") else ""
