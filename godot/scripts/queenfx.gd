class_name QueenFx
extends Node3D
## What shows round 4-2's queen bee drone as she does what the owner's two films show (1.102.0): the light she gathers before
## she charges (golden ribbons round her waist that climb to her spear, lightning round its head, the star that flashes on it, the
## burst as she shouts, the fire and smoke she flies on); the honey that fills her hive, brims over, runs down it and hangs in a
## thread from her lips, the petals and the gold dust about her as she drinks, the green light of the strength it gives her; and
## the sparks and the dust as she is shot down.
## One for the ship (Bees.show), in the world's own place. The sparks and the smoke are rows of numbers DroneBoom's shaders work
## out; a ribbon or a lightning is a row too (LINE_SHADER draws it from where it begins and ends, how it winds and how jagged it
## is), so next to nothing is moved from here. What shows when goes by her own clock (QueenArt.Rig.T), so it keeps to how she moves.
## All of it only shows, and draws on numbers of its own (rng), never the fights'.
## What is heard of her ways goes by the same clock (HEARD), and so does their music (QueenMusic).

const SPARKS := 480; const PUFFS := 120; const LINES := 14; const SEG := 80; const LAMPS := 10; const PETALS := 44; const RUNS := 5
# the colours of light, as they have to be for the game's tone curve to show them so (measured on the film): gold, the hottest gold, blue, green, amber
const GOLD := Vector3(1.0, 0.25, 0.017); const WHITE := Vector3(1.6, 0.66, 0.075); const BLUE := Vector3(0.03, 0.36, 1.9); const GREEN := Vector3(0.03, 0.72, 0.06); const AMBER := Vector3(0.85, 0.145, 0.0)
const EYES := 0; const TIP := 2; const BEHIND := 3; const STAR := 4; const CROWN := 5; const POT := 6; const AURA := 7; const BLOW := 8; const FIRE := 9   # (what each lamp is for)

var rng := RandomNumberGenerator.new(); var now := 0.0; var seen := -9.0; var few := false
var sd := PackedFloat32Array(); var si: Image; var st: ImageTexture; var sn := 0; var s_new := false; var s_until := -1.0; var sm: ShaderMaterial; var sq: MeshInstance3D
var pd := PackedFloat32Array(); var pi: Image; var pt: ImageTexture; var pn := 0; var p_new := false; var p_until := -1.0; var pm: ShaderMaterial; var pq: MeshInstance3D
var ld := PackedFloat32Array(); var li: Image; var lt: ImageTexture; var ln := 0; var lm: ShaderMaterial; var lq: MeshInstance3D
var at := PackedVector4Array(); var col := PackedVector4Array(); var gm: ShaderMaterial; var gq: MeshInstance3D
var dome: MeshInstance3D; var dm: ShaderMaterial; var light: OmniLight3D; var glow := 0.0; var from := Vector3.ZERO
var pot: MeshInstance3D; var hm: ShaderMaterial; var thread: MeshInstance3D; var tm: ShaderMaterial; var drop: Array[MeshInstance3D] = []; var fall_v := PackedFloat32Array()
var petals: MeshInstance3D; var fm: ShaderMaterial; var pet_t := 9.0
var X := Transform3D.IDENTITY; var sc := 1.0; var was := -1.0; var was_act := ""; var tip_was := Vector3.INF; var owed := {}; var warm_n := 0; var drops_n := 0
var bursts := 0; var stars := 0   # (counted, for the checks)

func _init() -> void:
	name = "QueenFx"; rng.seed = 40721; set_meta("shadow", false)
	var all := AABB(Vector3(-4000, -4000, -4000), Vector3(8000, 8000, 8000))   # (their places are the shaders')
	sd.resize(SPARKS * 16); si = Image.create(4, SPARKS, false, Image.FORMAT_RGBAF); st = ImageTexture.create_from_image(si); sm = ShaderMaterial.new(); sm.shader = DroneBoom.shader("add"); sm.set_shader_parameter("data", st); sq = _node("Sparks", FxLayer._mesh(SPARKS, 1), sm, all, 0.05)
	pd.resize(PUFFS * 24); pi = Image.create(6, PUFFS, false, Image.FORMAT_RGBAF); pt = ImageTexture.create_from_image(pi); pm = ShaderMaterial.new(); pm.shader = DroneBoom.shader("mix"); pm.set_shader_parameter("data", pt); pq = _node("Puffs", FxLayer._mesh(PUFFS, 1), pm, all, 0.02)
	ld.resize(LINES * 24); li = Image.create(6, LINES, false, Image.FORMAT_RGBAF); lt = ImageTexture.create_from_image(li); lm = ShaderMaterial.new(); lm.shader = shader("line"); lm.set_shader_parameter("data", lt); lq = _node("Lines", _strips(), lm, all, 0.06)
	at.resize(LAMPS); col.resize(LAMPS); gm = ShaderMaterial.new(); gm.shader = shader("lamp"); gq = _node("Lamps", FxLayer._mesh(LAMPS, 1), gm, all, 0.07)
	dm = ShaderMaterial.new(); dm.shader = shader("dome"); dome = _node("Dome", _ball(40, 28), dm, AABB(Vector3.ONE * -1.1, Vector3.ONE * 2.2), 0.04)
	hm = ShaderMaterial.new(); hm.shader = shader("honey"); hm.set_shader_parameter("part", 0); pot = _node("Honey", _honey_mesh(), hm, AABB(Vector3.ONE * -0.6, Vector3.ONE * 1.2), 0.0, false)
	tm = ShaderMaterial.new(); tm.shader = hm.shader; tm.set_shader_parameter("part", 1); thread = _node("Thread", _tube(), tm, AABB(Vector3.ONE * -4000.0, Vector3.ONE * 8000.0), 0.0, false)
	var bead := ShaderMaterial.new(); bead.shader = hm.shader; bead.set_shader_parameter("part", 2)
	for i in 3: drop.push_back(_node("Drop%d" % i, _ball(14, 10), bead, AABB(Vector3.ONE * -1.1, Vector3.ONE * 2.2), 0.0, false)); fall_v.push_back(0.0)
	fm = ShaderMaterial.new(); fm.shader = shader("petal"); petals = _node("Petals", _petal_mesh(), fm, all, 0.0, false)
	for m: ShaderMaterial in [sm, pm, lm, gm, dm, hm, tm, bead, fm]: m.set_shader_parameter("noise", RaceArt.noise_tex())
	light = OmniLight3D.new(); light.visible = false; light.omni_range = 9.0; light.omni_attenuation = 1.3; light.shadow_enabled = false; light.light_energy = 0.0; light.light_specular = 0.2; light.light_color = Color(1.0, 0.62, 0.22); add_child(light)
func _node(n: String, mesh: Mesh, m: ShaderMaterial, box: AABB, sort: float, eyes_only := true) -> MeshInstance3D:
	var q := MeshInstance3D.new(); q.name = n; q.mesh = mesh; q.material_override = m; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; q.custom_aabb = box; q.sorting_offset = sort; q.visible = false
	if eyes_only: q.layers = 1 << (Gfx.MAIN_ONLY - 1)   # (as DroneBoom's: not in the occlusion's picture, nor the moon's)
	add_child(q); return q

# ---- what is written into them ----
## a spark (DroneBoom.spark's kinds: 0 a streak, 1 an ember, 2 a flash, 3 its rays, 4 a ring, 5 an arc from p to p + v), late s from now
func spark(kind: int, p: Vector3, v: Vector3, life: float, w: float, w1: float, drag: float, grav: float, c: Vector3, late := 0.0) -> void:
	var o := sn * 16; sn = (sn + 1) % SPARKS; var d := sd; var b := now + late
	d[o] = p.x; d[o + 1] = p.y; d[o + 2] = p.z; d[o + 3] = b; d[o + 4] = v.x; d[o + 5] = v.y; d[o + 6] = v.z; d[o + 7] = life
	d[o + 8] = w; d[o + 9] = w1; d[o + 10] = drag; d[o + 11] = grav; d[o + 12] = c.x; d[o + 13] = c.y; d[o + 14] = c.z; d[o + 15] = kind + rng.randf() * 0.5; s_new = true; s_until = maxf(s_until, b + life)
## a puff (DroneBoom.puff's numbers)
func puff(p: Vector3, v: Vector3, life: float, w0: float, w1: float, heat: float, drag: float, rise: float, thick: float, pale: float, ragged := 1.0, cool := 2.7, along := Vector3.ZERO, late := 0.0) -> void:
	var o := pn * 24; pn = (pn + 1) % PUFFS; var d := pd; var b := now + late
	d[o] = p.x; d[o + 1] = p.y; d[o + 2] = p.z; d[o + 3] = b; d[o + 4] = v.x; d[o + 5] = v.y; d[o + 6] = v.z; d[o + 7] = life
	d[o + 8] = w0; d[o + 9] = w1; d[o + 10] = rng.randf() * TAU; d[o + 11] = rng.randf_range(-0.9, 0.9); d[o + 12] = heat; d[o + 13] = drag; d[o + 14] = rise; d[o + 15] = thick
	d[o + 16] = rng.randf(); d[o + 17] = rng.randf(); d[o + 18] = pale; d[o + 19] = ragged; d[o + 20] = cool * rng.randf_range(0.8, 1.25); d[o + 21] = along.x; d[o + 22] = along.y; d[o + 23] = along.z; p_new = true; p_until = maxf(p_until, b + life)
## a line of light from a to b, wound round the way between them: so wide at each end (r0, r1), along u and v, from the angle ph on, so many turns; its
## colour and how bright, how wide its core and its glow are, how jagged it is, its own number. kind: 0 a bolt, 1 a comet (its head at a), 2 a ring, 3 a coil
func line(kind: int, a: Vector3, b: Vector3, u: Vector3, v: Vector3, r0: float, r1: float, ph: float, turns: float, c: Vector3, lit: float, core: float, wide: float, jag: float, own: float) -> void:
	if ln >= LINES or lit < 0.004: return
	var o := ln * 24; ln += 1; var d := ld
	d[o] = a.x; d[o + 1] = a.y; d[o + 2] = a.z; d[o + 3] = r0; d[o + 4] = b.x; d[o + 5] = b.y; d[o + 6] = b.z; d[o + 7] = r1; d[o + 8] = u.x; d[o + 9] = u.y; d[o + 10] = u.z; d[o + 11] = ph; d[o + 12] = v.x; d[o + 13] = v.y; d[o + 14] = v.z; d[o + 15] = turns
	d[o + 16] = core * sc; d[o + 17] = wide * sc; d[o + 18] = jag * sc; d[o + 19] = own; d[o + 20] = c.x * lit; d[o + 21] = c.y * lit; d[o + 22] = c.z * lit; d[o + 23] = kind
func bolt(a: Vector3, b: Vector3, c: Vector3, lit: float, jag: float, own: float, core := 0.008, wide := 0.06) -> void:
	var w := b - a; var u := w.cross(Vector3.UP if absf(w.normalized().y) < 0.9 else Vector3.RIGHT).normalized(); line(0, a, b, u, w.cross(u).normalized(), 0.0, 0.0, 0.0, 0.0, c, lit, core, wide, jag, own)
func lamp(i: int, p: Vector3, r: float, c: Vector3, kind := 0) -> void: at[i] = Vector4(p.x, p.y, p.z, r * sc); col[i] = Vector4(c.x, c.y, c.z, kind)
func _dir() -> Vector3: var z := rng.randf_range(-1.0, 1.0); var a := rng.randf() * TAU; var q := sqrt(1.0 - z * z); return Vector3(cos(a) * q, z, sin(a) * q)
func _r(a: float, b: float) -> float: return rng.randf_range(a, b)
## how many of a thing to let go this frame, at so many a second
func _due(what: String, rate: float, h: float) -> int: var n: float = float(owed.get(what, 0.0)) + rate * h * (0.5 if few else 1.0); owed[what] = n - floorf(n); return mini(int(n), 24)
func _n(n: int) -> int: return ceili(n * 0.5) if few else n

# ---- what is heard ----
## of her ways, where the films have it on her clock: [when, what, how loud] (tools/make_queen_sounds.py; the shout is the loudest of
## her, everything else by it as in the films). The honey's drops are heard as they let go (_honey), her wings and the fire she flies
## on all along (QueenArt.Rig.voice), her fall as it happens (Rig.die, _drop)
const HEARD := {
	"charge": [[0.0, "queen_shimmer", 1.0], [0.88, "queen_roar", 1.0], [1.35, "queen_star", 1.0], [1.56, "queen_swing", 1.0], [2.20, "queen_ha", 1.0], [2.42, "queen_yell", 1.0], [2.45, "queen_burst", 0.8], [3.0, "queen_dash", 1.0]],
	"call": [[0.72, "queen_pop", 0.9], [2.50, "queen_lid", 0.9]],
	"honey": [[0.05, "queen_twirl", 1.0], [0.92, "queen_pop", 1.0], [0.95, "queen_ooze", 1.0], [1.60, "queen_gasp", 1.0], [1.98, "queen_sip", 1.0], [2.30, "queen_sip", 1.0], [2.64, "queen_sip", 1.0], [2.98, "queen_sip", 1.0], [4.45, "queen_hum", 1.0], [4.62, "queen_heal", 1.0], [5.30, "queen_lid", 1.0]]}
var song := ""; var song_t := 0.0   # her music: which, and where in it (on past the end of the way it is of)
func _hear(dt: float, r: QueenArt.Rig) -> void:
	for q: Array in HEARD.get(r.act, []):
		if _at(r, float(q[0])): Snd.play(q[1], q[2], r.spear_at(0.86) if q[1] == "queen_star" else X.origin, true)
	if QueenMusic.SONGS.has(r.act): song = r.act; song_t = r.T
	elif song != "": song_t += dt; song = song if song_t < float(QueenMusic.LONG[song]) else ""
	if song != "": Music.queen.hold(song, song_t)

# =====================================================================================================================
## each frame she is drawn (QueenArt.Rig.sync, fall)
func step(dt: float, r: QueenArt.Rig) -> void:
	if r.e == null: return
	var h := clampf(dt, 0.0, 0.1); var e = r.e; sc = e.scale; X = r.body.global_transform; few = r.phone or (r.crew != null and r.crew.en.gfx < 1); seen = now; ln = 0; glow = 0.0; from = X.origin; var heat := 0.0; var aura := 0.0
	for i in LAMPS: at[i] = Vector4.ZERO
	if r.tick % 8 == 1: var fl := Phys.ground_at(X.origin.x, X.origin.y, X.origin.z, 0.1); for m: ShaderMaterial in [sm, pm]: m.set_shader_parameter("floor_y", fl)
	dome.visible = false; pot.visible = false; thread.visible = false; pet_t = 9.0
	for i in 3: if fall_v[i] <= 0.0: drop[i].visible = false
	if r.how != "": _down(h, r)
	else:
		match r.act:
			"charge": heat = _charge(h, r)
			"spent": _spent(h, r)
			"call": _call(h, r)
			"honey": _honey(h, r)
		_hear(dt, r); var g: float = r.look[QueenArt.FG]
		if g > 0.02: for i in 2: lamp(EYES + i, X * (r.g[QueenArt.HEAD] * (QueenArt.eye_c[i] - QueenArt.rest[QueenArt.HEAD] + QueenArt.eye_b[i].z * 0.12)), 0.24 + 0.02 * sin(now * 31.0 + i), GOLD * 0.40 * g)
		aura = clampf(float(e.k.get("buff_t", 0.0)), 0.0, 1.0) * (smoothstep(2.0, 4.4, r.T) if r.act == "honey" else 1.0)
		if aura > 0.0: _strong(h, r, aura)
	r.skin.set_shader_parameter("heat", heat); r.aura(aura)
	was = r.T; was_act = r.act; _put()
## ...and each frame of the fight (Robots.tick): the clock, what is still in the air when she has done
func run(dt: float) -> void:
	now += dt
	if now - seen > 0.12 and warm_n <= 0: lq.visible = false; gq.visible = false; dome.visible = false; pot.visible = false; thread.visible = false; light.visible = false; petals.visible = false
	if s_new: si.set_data(4, SPARKS, false, Image.FORMAT_RGBAF, sd.to_byte_array()); st.update(si); s_new = false
	if p_new: pi.set_data(6, PUFFS, false, Image.FORMAT_RGBAF, pd.to_byte_array()); pt.update(pi); p_new = false
	sq.visible = now < s_until or warm_n > 0; pq.visible = now < p_until or warm_n > 0
	if sq.visible: sm.set_shader_parameter("now", now)
	if pq.visible: pm.set_shader_parameter("now", now)
	for i in 3:   # honey that has let go: down to the floor
		if fall_v[i] <= 0.0: continue
		fall_v[i] += 9.8 * dt; var q := drop[i]; q.position.y -= fall_v[i] * dt; q.scale = Vector3(1.0, 1.0 + minf(fall_v[i] * 0.25, 1.3), 1.0) * 0.011 * sc
		if q.position.y < Phys.ground_at(q.position.x, q.position.y + 0.4, q.position.z, 0.02): fall_v[i] = 0.0; q.visible = false; for j in 4: spark(1, q.position, Vector3(_r(-0.8, 0.8), _r(0.6, 1.4), _r(-0.8, 0.8)), 0.3, 0.008, 0.0, 1.0, 9.8, AMBER * 0.5)
	if warm_n > 0: warm_n -= 1; if warm_n == 0: clear()
func _put() -> void:
	lq.visible = ln > 0; lm.set_shader_parameter("now", now); lm.set_shader_parameter("lines", ln)
	if ln > 0: li.set_data(6, LINES, false, Image.FORMAT_RGBAF, ld.to_byte_array()); lt.update(li)
	var any := false
	for a in at: any = any or a.w > 0.0
	gq.visible = any
	if any: gm.set_shader_parameter("at", at); gm.set_shader_parameter("col", col); gm.set_shader_parameter("now", now)
	light.visible = glow > 0.02
	if light.visible: light.light_energy = glow; light.position = from
	petals.visible = pet_t < 9.0
	if petals.visible: fm.set_shader_parameter("t", pet_t)

## has her clock just passed t?
func _at(r: QueenArt.Rig, t: float) -> bool: return r.T >= t and r.T < t + 0.3 and (was < t or was_act != r.act)

# ---- the charge ----
func _charge(h: float, r: QueenArt.Rig) -> float:
	var T := r.T; var B := X.basis; var bx := B.x; var by := B.y; var bz := B.z; var S := (B * r.g[QueenArt.SPEAR].basis); var tip := r.spear_at(0.86); var end := r.spear_at(1.17); var hand := r.spear_at(0.05); var waist := X * Vector3(0, -0.36, 0); var heart := X * Vector3(0, -0.05, 0); var heat := 0.0
	var fresh := was_act != "charge" or not tip_was.is_finite(); var go := T >= QueenArt.GO
	# golden ribbons round her waist, each a comet; they climb to the spear and gather round its head
	var on := smoothstep(0.02, 0.26, T) * (1.0 - smoothstep(1.46, 1.60, T))
	if on > 0.0:
		var up := smoothstep(0.80, 1.28, T); var up2 := smoothstep(1.02, 1.46, T); var wide := 0.58 + 0.34 * smoothstep(0.0, 0.75, T)
		for i in 3:
			var o: float = [0.02, -0.08, -0.17][i]; var u := bx + by * float([0.24, -0.20, 0.06][i]); var v := bz + by * float([-0.10, 0.12, 0.26][i]); var ph := -(T * 8.0 + i * TAU / 3.0 + 0.7); var p0 := (waist + by * o).lerp(tip, up); var p1 := (waist + by * o).lerp(tip, up2); var r0 := lerpf(wide + 0.05 * i, 0.20 + 0.03 * i, up); var r1 := lerpf(wide * 0.92 + 0.05 * i, 0.22, up2); var turns := 0.66 + 1.15 * (up - up2)
			line(1, p0, p1, u, v, r0, r1, ph, turns, GOLD, on * 1.25, 0.0150, 0.125, 0.008, i * 3.7); line(1, p0 - by * 0.022, p1 - by * 0.03, u, v, r0 * 1.05, r1 * 0.96, ph + 0.20, turns * 0.8, GOLD, on * 0.80, 0.0075, 0.065, 0.012, i * 3.7 + 1.3)
			var head := p0 + (u * cos(ph) + v * sin(ph)) * r0; var tang := (u * sin(ph) - v * cos(ph)).normalized()
			for j in _due("ribbon%d" % i, 34.0 * on, h): spark(1, head + _dir() * 0.03, tang * _r(0.2, 1.2) + _dir() * 0.35, _r(0.45, 1.1), _r(0.010, 0.019), 0.0, 1.6, _r(0.1, 1.1), GOLD * _r(0.8, 1.5))
			for j in _due("dust%d" % i, 26.0 * on, h): var q := ph + _r(0.0, turns) * TAU; var w := r0 + _r(-0.05, 0.10); spark(1, p0 + (u * cos(q) + v * sin(q)) * w + _dir() * 0.05, _dir() * 0.25 + Vector3(0, 0.15, 0), _r(0.4, 1.0), _r(0.007, 0.013), 0.0, 1.4, 0.3, GOLD * _r(0.8, 1.4))
	# her crown throws sparks as her eyes light up
	var cr := smoothstep(0.50, 0.9, T) * (1.0 - smoothstep(2.2, 2.9, T)); var crown := r.out_at(QueenArt.CROWN, Vector3(0, 0.16, 0))
	for j in _due("crown", 60.0 * cr, h): var q := _dir(); q.y = absf(q.y); spark(1, crown + Vector3(q.x, q.y * 0.6, q.z) * 0.15 * sc, q * _r(0.15, 0.8) + Vector3(0, 0.35, 0), _r(0.35, 0.9), _r(0.007, 0.015), 0.0, 1.8, _r(-0.4, 0.6), GOLD * _r(0.9, 1.6))
	if cr > 0.0: lamp(CROWN, crown, 0.34, GOLD * 0.26 * cr)
	# lightning round the spear, blue on the gold; a ring of light round its head that closes in; the star that flashes there
	var el := smoothstep(0.88, 1.05, T) * (1.0 - smoothstep(1.50, 1.60, T)); var beat := floorf(now * 17.0)
	if el > 0.0:
		for i in 3: var q := fmod(sin(beat * 12.9898 + i * 78.233) * 43758.5, 1.0); var p := absf(fmod(q * 7.3, 1.0)) * TAU; var y := lerpf(0.10, 0.95, absf(q)); bolt(r.spear_at(y), r.spear_at(y + 0.18 * signf(q)) + (S.x * cos(p) + S.z * sin(p)) * (0.16 + 0.22 * absf(q)), BLUE, el * 1.1, 0.050, beat + i, 0.006, 0.045)
	var ring := smoothstep(1.02, 1.20, T) * (1.0 - smoothstep(1.48, 1.56, T))
	if ring > 0.0:
		var w := lerpf(0.30, 0.19, smoothstep(1.05, 1.45, T))
		for i in 2: line(2, tip, tip, S.x + S.y * 0.25 * sin(now * 5.0 + i * 2.0), S.z + S.y * 0.25 * cos(now * 4.0 + i), w * (1.0 + 0.10 * i), w * (1.0 + 0.10 * i), now * 6.0, 1.0, GOLD, ring * 1.3, 0.011, 0.075, 0.022, 20.0 + i)
		lamp(TIP, tip, 0.42, GOLD * 0.55 * ring); glow = maxf(glow, 1.4 * ring); from = tip
		for j in _due("tip", 50.0 * ring, h): spark(0, tip + _dir() * 0.12 * sc, _dir() * _r(0.8, 3.2), _r(0.15, 0.4), 0.0045, 0.0, 2.0, 3.0, GOLD * _r(0.9, 1.5))
	var a := T - 1.44
	if a >= 0.0 and a < 0.62:
		var k := smoothstep(0.0, 0.045, a) * exp(-maxf(0.0, a - 0.06) * 7.5); lamp(STAR, tip, 1.30 * (0.75 + 0.5 * minf(a * 6.0, 1.0)), GOLD * 1.15 * k, 1); lamp(TIP, tip, 0.9, GOLD * 0.55 * k); heat = 0.9 * k; glow = maxf(glow, 9.0 * k); from = tip
		if _at(r, 1.44):
			stars += 1
			for i in _n(46): spark(0, tip + _dir() * 0.06, _dir() * _r(2.0, 9.0), _r(0.18, 0.55), _r(0.0045, 0.008), 0.0, 2.6, 4.0, (WHITE if i % 3 == 0 else GOLD) * _r(0.9, 1.6))
			for i in 8: spark(5, tip, _dir() * _r(0.35, 0.8) * sc, _r(0.06, 0.16), 0.15, 0.0, 1.0, 0.0, (BLUE if i % 2 == 0 else WHITE) * 1.5, i * 0.02)
	# a great loop of lightning leaps out at her right as she swings it round
	a = T - 1.52
	if a >= 0.0 and a < 0.42:
		var k := smoothstep(0.0, 0.04, a) * pow(1.0 - a / 0.42, 0.8); var w := 0.30 + 0.62 * (1.0 - exp(-a * 11.0)); var c := X * Vector3(-0.62, 0.10, 0.34); var u := bx * 0.86 + bz * 0.2; var v := by * 1.32 + bz * 0.15
		line(2, c, c, u, v, w, w, 0.4, 1.0, GOLD, 1.5 * k, 0.017, 0.12, 0.13, 31.0); line(2, c, c, u, v, w * 0.94, w * 0.94, 1.4, 1.0, WHITE, 0.55 * k, 0.007, 0.05, 0.19, 32.0); glow = maxf(glow, 5.0 * k)
	# the spearhead draws light after it as it goes round
	var gone := tip - tip_was if not fresh else Vector3.ZERO
	if T > 1.56 and T < 2.42 and gone.length() > 0.05 * sc and gone.length() < 2.5:
		for j in 2: spark(5, tip_was + _dir() * 0.03, gone * 1.08, _r(0.12, 0.24), 0.16 - 0.06 * j, 0.0, 1.0, 0.0, (GOLD if j == 0 else WHITE) * 1.5)
		for j in _due("swing", 90.0, h): spark(0, tip_was.lerp(tip, rng.randf()), gone / maxf(h, 0.008) * _r(0.10, 0.35) + _dir() * 0.8, _r(0.2, 0.5), 0.005, 0.0, 2.4, 5.0, GOLD * _r(0.9, 1.6))
	a = T - 1.86   # ...and lightning across her, from its head to her other side
	if a >= 0.0 and a < 0.34:
		var k := sin(clampf(a / 0.34, 0.0, 1.0) * PI); var o := X * Vector3(-0.66, 0.06, 0.12)
		for i in 3: bolt(tip, (o + by * (0.22 * i - 0.2)).lerp(heart + bz * 0.34, 0.25 * i), GOLD if i != 1 else BLUE, k * 1.35, 0.13, floorf(now * 15.0) + i * 3.0, 0.011, 0.08)
		lamp(TIP, heart + bz * 0.36, 0.9, WHITE * 0.55 * k); glow = maxf(glow, 3.0 * k)
	# loops of it cling to the spear from then on, and wind round the shaft as she flies
	var cl := smoothstep(2.10, 2.26, T)
	if cl > 0.0:
		var fly := smoothstep(2.86, 3.02, T)
		for i in 3: var o := 0.62 + 0.19 * i; var w := 0.14 + 0.045 * i; var t := now * (3.0 + i) + i * 2.0; line(2, r.spear_at(o), r.spear_at(o), S.x + S.y * 0.75 * sin(t), S.z + S.y * 0.75 * cos(t * 1.3), w, w, t, 1.0, GOLD, cl * (1.30 - 1.05 * fly), 0.0125, 0.095, 0.045, 40.0 + i)
		if fly > 0.0: for i in 3: line(3, r.spear_at(-0.80), r.spear_at(0.80), S.x, S.z, 0.10 + 0.02 * i, 0.17, -now * (15.0 + 2.0 * i) + i * 2.1, 1.7 + 0.3 * i, GOLD, fly * (1.45 - 0.30 * i), 0.016 - 0.004 * i, 0.115, 0.040, 50.0 + i)
		for i in 2: var q := absf(fmod(sin(beat * 7.13 + i * 3.77) * 4375.85, 1.0)); bolt(r.spear_at(0.35 + 0.5 * q), r.spear_at(0.75 + 0.4 * q) + (S.x * cos(q * 40.0) + S.z * sin(q * 40.0)) * 0.24, BLUE, cl * 0.9, 0.045, beat + i, 0.005, 0.040)
		lamp(TIP, tip, 0.44, GOLD * 0.42 * cl)
		for j in _due("cling", 34.0 * cl, h): spark(0, r.spear_at(_r(0.4, 1.1)) + _dir() * 0.12 * sc, _dir() * _r(0.6, 2.6), _r(0.15, 0.45), 0.0045, 0.0, 2.0, 4.0, GOLD * _r(0.8, 1.5))
	# gold behind her as she grins; and with the shout the burst: a dome of it goes out, streaks fly through it, and it breaks into a ring of fire
	a = T - 2.34
	if a >= 0.0 and a < 0.72: var k := smoothstep(0.0, 0.12, a) * (1.0 - smoothstep(0.24, 0.72, a)); lamp(BEHIND, heart, 1.60, GOLD * 0.95 * k, 3); lamp(BLOW, heart, 1.6 + 1.3 * a, GOLD * 1.05 * k, 4); glow = maxf(glow, 5.0 * k); from = heart - bz * 0.75
	a = T - 2.45
	if a >= 0.0 and a < 0.56:
		var R := 0.45 + 1.62 * (1.0 - exp(-a / 0.13)); dome.visible = true; dome.transform = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * R * sc), heart); dm.set_shader_parameter("lit", pow(1.0 - a / 0.56, 1.25)); dm.set_shader_parameter("now", now)
		if _at(r, 2.45): _burst(heart)
	a = T - 2.52
	if a >= 0.0 and a < 0.50:
		lamp(FIRE, heart, 1.15 + 1.05 * (1.0 - exp(-a * 6.5)), GOLD * 1.25 * smoothstep(0.0, 0.06, a) * pow(1.0 - a / 0.50, 0.8), 5)
	# away: on fire and smoke, the sparks of it left in the air behind her
	if T > QueenArt.GO - 0.10:
		var w: Vector3 = r.e.k.dash.v if go and r.e.k.has("dash") else bz.normalized(); var back := r.spear_at(-0.86); var low := X * Vector3(0, -0.75, -0.30); var sp := 20.0 if go else 0.0
		if _at(r, QueenArt.GO - 0.06): for i in _n(14): puff(low + _dir() * 0.18, -w * _r(2.0, 7.0) + _dir() * 1.8, _r(0.45, 0.85), 0.34 * sc, _r(0.9, 1.5) * sc, _r(1.05, 1.35), 3.6, 0.8, 0.9, 0.09)
		for j in _due("jet", 92.0, h): var u := rng.randf(); var q := back.lerp(low, _r(0.15, 1.0)) - w * (sp * h * u) + _dir() * 0.07; puff(q, w * sp * _r(0.42, 0.66) + _dir() * 0.55, _r(0.20, 0.40), 0.20 * sc, _r(0.50, 0.86) * sc, _r(1.10, 1.38), 3.2, 0.7, 0.88, 0.08, 0.85, 3.8, -w * _r(0.16, 0.42))
		for j in _due("smoke", 40.0, h): puff(back.lerp(low, 0.6) - w * (0.7 + sp * h * rng.randf()) + _dir() * 0.16, w * sp * _r(0.10, 0.34) + _dir() * 0.5, _r(0.8, 1.6), 0.34 * sc, _r(1.0, 1.7) * sc, _r(0.22, 0.48), 2.6, 0.35, 0.40, 0.17, 1.1)
		var root := back.lerp(low, 0.55); for i in 2: line(3, root + w * 0.25, root - w * (1.5 + 0.35 * i) + _dir() * 0.04, by.normalized(), bx.normalized(), 0.05, 0.16, now * (31.0 + 9.0 * i) + i * 3.0, 0.9, GOLD, 0.95, 0.030 - 0.012 * i, 0.30 - 0.08 * i, 0.05, 70.0 + i)
		for j in _due("wake", 120.0, h): var q := _dir(); q = (q - w * q.dot(w)).normalized(); spark(0, X.origin + q * _r(0.25, 1.25) * sc + w * _r(-0.8, 1.6), -w * _r(4.0, 12.0) + q * _r(0.0, 2.0), _r(0.2, 0.6), _r(0.0045, 0.008), 0.0, 1.8, 2.0, (WHITE if j % 4 == 0 else GOLD) * _r(0.8, 1.6))
		for j in _due("ember", 60.0, h): spark(1, back + _dir() * 0.12, -w * _r(0.5, 3.0) + _dir() * 1.3, _r(0.5, 1.4), _r(0.010, 0.022), 0.0, 1.3, 2.4, GOLD * _r(0.7, 1.3))
		lamp(BLOW, back, 0.95, AMBER * 0.42); glow = maxf(glow, 3.4 + 0.8 * sin(now * 47.0)); from = back + Vector3(0, 0.3, 0); heat = maxf(heat, 0.10)
	tip_was = tip; return heat
func _burst(p: Vector3) -> void:
	bursts += 1
	for i in _n(210):
		var d := _dir(); var late := _r(0.0, 0.05) if i < 110 else _r(0.05, 0.30); spark(0, p + d * _r(0.25, 0.85) * sc, d * _r(4.0, 15.0), _r(0.20, 0.60), _r(0.009, 0.019), 0.0, 2.0, 2.0, (WHITE if i % 3 == 0 else GOLD) * _r(1.0, 1.7), late)
	for i in _n(40): var d := _dir(); spark(1, p + d * _r(0.4, 0.9) * sc, d * _r(1.0, 5.0), _r(0.6, 1.4), _r(0.012, 0.024), 0.0, 1.6, 1.8, GOLD * _r(0.8, 1.4), _r(0.02, 0.2))
## the charge is over: what stopped her strikes sparks and dust; then she smokes a little
func _spent(h: float, r: QueenArt.Rig) -> void:
	if _at(r, 0.0) and was_act == "charge":
		var tip := r.spear_at(1.0)
		for i in _n(34): spark(0, tip, (_dir() - X.basis.z * 0.4).normalized() * _r(1.5, 8.0), _r(0.2, 0.7), 0.006, 0.0, 1.8, 8.0, GOLD * _r(0.9, 1.6))
		for i in _n(9): puff(tip + _dir() * 0.2, _dir() * _r(0.6, 2.2), _r(0.7, 1.3), 0.3 * sc, _r(0.9, 1.5) * sc, 0.45, 2.6, 0.3, 0.45, 0.14, 1.2)
	var k := 1.0 - smoothstep(0.1, 1.2, r.T)
	for j in _due("puff", 14.0 * k, h): puff(X * Vector3(0, -0.8, -0.2) + _dir() * 0.2, Vector3(0, 0.3, 0) + _dir() * 0.2, _r(0.8, 1.4), 0.22 * sc, _r(0.6, 1.0) * sc, 0.2, 2.0, 0.6, 0.3, 0.15, 1.2)
	for j in _due("cling", 26.0 * k, h): spark(1, r.spear_at(_r(-0.5, 1.1)) + _dir() * 0.06, _dir() * 0.5, _r(0.4, 0.9), 0.012, 0.0, 1.2, 3.0, GOLD * _r(0.7, 1.2))
	tip_was = Vector3.INF

# ---- her drone bees out of the hive ----
func _call(h: float, r: QueenArt.Rig) -> void:
	var k := smoothstep(0.72, 0.95, r.T) * (1.0 - smoothstep(2.35, 2.6, r.T)); var o := r.hole(); var p: Vector3 = o[0]; var up: Vector3 = o[1]
	if k <= 0.0: return
	lamp(POT, p, 0.34 + 0.04 * sin(now * 9.0), AMBER * 0.42 * k); glow = maxf(glow, 0.45 * k); from = p + up * 0.45 + X.basis.z * 0.35
	for j in _due("hive", 46.0 * k, h): spark(1, p + _dir() * 0.10 * sc, up * _r(0.6, 2.4) + _dir() * 0.45, _r(0.4, 1.0), _r(0.007, 0.014), 0.0, 1.6, _r(-0.2, 0.8), GOLD * _r(0.7, 1.4))
	if _at(r, Bees.QUEEN.call_at) or _at(r, float(Bees.QUEEN.call_at) + float(Bees.QUEEN.call_gap)) or _at(r, float(Bees.QUEEN.call_at) + 2.0 * float(Bees.QUEEN.call_gap)):
		for i in _n(20): spark(1, p, up * _r(1.0, 3.6) + _dir() * 1.1, _r(0.4, 0.9), _r(0.010, 0.018), 0.0, 2.2, 0.8, GOLD * _r(0.9, 1.5))
		spark(4, p + up * 0.1, Vector3.ZERO, 0.28, 0.15, 0.9 * sc, 1.0, 0.0, GOLD * 2.0)

# ---- the honey ----
func _honey(h: float, r: QueenArt.Rig) -> void:
	var T := r.T; pet_t = T; fm.set_shader_parameter("mid", X.origin)
	var H := X * r.g[QueenArt.HIVE]; var lips := r.lips_out(); var l := H.affine_inverse() * lips; var side := atan2(l.z, l.x); var gone := smoothstep(5.18, 5.42, T)
	var full := smoothstep(0.95, 1.36, T); var over := smoothstep(1.26, 1.66, T) * (1.0 - gone); var sag := clampf((T - 1.55) / 2.6, 0.0, 1.0)
	if T > 0.72 and gone < 1.0:
		pot.visible = true; pot.transform = H; var long := pow(sag, 0.75) * 0.27; hm.set_shader_parameter("full", full * (1.0 - gone * 0.6)); hm.set_shader_parameter("over", over); hm.set_shader_parameter("now", now); hm.set_shader_parameter("hall", r.hall); hm.set_shader_parameter("hall_w", Vector2(20.0, 1.6) if r.hall.z > 10.0 else Vector2(5.0, 1.0))
		hm.set_shader_parameter("runs", PackedVector2Array([Vector2(side + 0.62, long), Vector2(side + 1.35, long * 0.36), Vector2(side - 0.95, long * 0.52), Vector2(side + 2.6, long * 0.28), Vector2(side - 2.1, long * 0.40)]))
		lamp(POT, H * Vector3(0, 0.2, 0), 0.30, AMBER * 0.16 * full * (1.0 - gone)); glow = maxf(glow, 0.45 * full * (1.0 - gone)); from = H * Vector3(0, 0.75, 0.35)
		var lo := 0.0628 + long; var tip := H * _on_pot(side + 0.62, lo, 0.012)
		if (_at(r, 3.02) or _at(r, 3.86)) and fall_v[drops_n % 2] <= 0.0: var q := drop[drops_n % 2]; fall_v[drops_n % 2] = 0.01; drops_n += 1; q.position = tip - Vector3(0, 0.02, 0) * sc; q.visible = true; Snd.play("queen_drip", 0.7, q.position, true)
	# the thread of it from her lips to the brim: as she sips, longer and thinner as the hive comes down, till it parts
	var th := smoothstep(1.98, 2.12, T) * (1.0 - smoothstep(3.70, 3.96, T))
	if th > 0.0:
		var brim := H * Vector3(cos(side + 0.10) * 0.186, 0.186, sin(side + 0.10) * 0.186); var a := lips - X.basis.y * 0.012 - X.basis.z * 0.010; thread.visible = true; tm.set_shader_parameter("lip", a); tm.set_shader_parameter("brim", brim); tm.set_shader_parameter("wide", 0.0125 * sc * th * clampf(0.10 * sc / maxf(a.distance_to(brim), 0.02), 0.22, 1.0)); tm.set_shader_parameter("sag", 0.10 * a.distance_to(brim)); tm.set_shader_parameter("now", now)
		tm.set_shader_parameter("hall", r.hall)
	if T > 3.45 and T < 4.20 and fall_v[2] <= 0.0: var k := smoothstep(3.45, 3.7, T) * (1.0 - smoothstep(4.08, 4.2, T)); drop[2].visible = true; drop[2].position = lips - X.basis.y * (0.046 + 0.010 * k); drop[2].scale = Vector3(0.8, 1.5, 0.8) * 0.0105 * sc * k   # (one hangs from her lower lip till she licks it off)
	# gold dust: a little from the hive, and two streams of it that wind up round her as she sighs
	for j in _due("hive", 14.0 * full * (1.0 - gone), h): spark(1, H * Vector3(_r(-0.15, 0.15), 0.2, _r(-0.15, 0.15)), Vector3(_r(-0.2, 0.2), _r(0.15, 0.5), _r(-0.2, 0.2)), _r(0.6, 1.3), _r(0.006, 0.011), 0.0, 1.0, -0.15, GOLD * _r(0.7, 1.3))
	var sw := smoothstep(3.7, 4.3, T) * (1.0 - smoothstep(5.5, 5.75, T)) + 0.6 * smoothstep(0.05, 0.2, T) * (1.0 - smoothstep(0.7, 1.0, T))
	for j in _due("gold", 95.0 * sw, h): var q := T * 3.4 + PI * float(j % 2) + _r(-0.25, 0.25); var y := fmod(T * 0.8 + _r(0.0, 0.3), 1.0); var w := 0.95 + 0.25 * sin(y * 5.0); spark(1, X * (Vector3(cos(q) * w, -0.9 + 1.9 * y, sin(q) * w) + _dir() * 0.06), Vector3(-sin(q), 0.35, cos(q)) * 0.7 + _dir() * 0.12, _r(0.5, 1.2), _r(0.006, 0.013), 0.0, 1.0, -0.1, GOLD * _r(0.8, 1.5))
	if _at(r, 4.62): spark(4, X * Vector3(0, -0.1, 0), Vector3.ZERO, 0.60, 0.6 * sc, 3.0 * sc, 1.0, 0.0, GREEN * 3.2); for i in _n(36): var d := _dir(); spark(1, X * (Vector3(0, -0.1, 0) + d * 0.5), d * _r(0.4, 1.8) + Vector3(0, 0.4, 0), _r(0.7, 1.5), _r(0.009, 0.017), 0.0, 1.4, -0.3, (GREEN if i % 2 == 0 else GOLD) * _r(0.8, 1.3))
## where the honey lies on the pot: round it by an angle, d along from inside the brim, h thick (as HONEY_SHADER's)
static func _on_pot(ang: float, d: float, h: float) -> Vector3:
	var r := 0.183; var y := 0.1615; var n := Vector2(1, 0)
	if d < 0.0628: var a := PI - d / 0.020; n = Vector2(cos(a), sin(a)); r += 0.020 * n.x; y += 0.020 * n.y
	else: y -= d - 0.0628; r = 0.2405 * sqrt(maxf(1.0 - pow((y + 0.01) / 0.30, 2.0), 0.02)); n = Vector2(r / 0.0578, (y + 0.01) / 0.09).normalized()
	return Vector3(cos(ang) * (r + n.x * h), y + n.y * h, sin(ang) * (r + n.x * h))

## the strength it gives her: green light along her edges and behind her, motes of it that rise off her
func _strong(h: float, r: QueenArt.Rig, k: float) -> void:
	lamp(AURA, X * Vector3(0, -0.25, 0), 1.45 + 0.08 * sin(now * 5.0), GREEN * (0.24 * k * (0.85 + 0.15 * sin(now * 7.0)) + (0.9 * exp(-maxf(r.T - 4.62, 0.0) * 4.0) * smoothstep(4.56, 4.66, r.T) if r.act == "honey" else 0.0)), 3)
	for j in _due("green", 26.0 * k, h): var q := rng.randf() * TAU; var w := _r(0.30, 0.62); spark(1, X * Vector3(cos(q) * w, _r(-1.1, 0.7), sin(q) * w), Vector3(0, _r(0.5, 1.3), 0) + _dir() * 0.15, _r(0.6, 1.3), _r(0.008, 0.016), 0.0, 0.8, -0.5, (GREEN if j % 3 < 2 else GOLD) * _r(0.7, 1.3))

# ---- shot down ----
func stop() -> void: song = ""; ln = 0; dome.visible = false; pot.visible = false; thread.visible = false; petals.visible = false; pet_t = 9.0; lq.visible = false; gq.visible = false; tip_was = Vector3.INF
func fell(r: QueenArt.Rig) -> void:
	var p := r.body.global_position; sc = r.e.scale; spark(2, p, Vector3.ZERO, 0.16, 1.8 * sc, 2.8 * sc, 1.0, 0.0, WHITE); spark(3, p, Vector3.ZERO, 0.14, 2.2 * sc, 3.4 * sc, 1.0, 0.0, WHITE * 1.1); spark(4, p, Vector3.ZERO, 0.36, 0.6 * sc, 4.6 * sc, 1.0, 0.0, GOLD * 2.0)
	for i in _n(60): var d := _dir(); d.y = absf(d.y) * 0.8 + 0.1 if i % 3 > 0 else d.y; spark(0, p + d * 0.3, d * _r(2.0, 10.0), _r(0.3, 1.0), _r(0.005, 0.010), 0.0, 1.8, 8.0, (WHITE if i % 4 == 0 else GOLD) * _r(0.9, 1.6))
	for i in _n(50): var d := _dir(); spark(1, p + d * 0.4, d * _r(0.5, 3.0) + Vector3(0, 0.8, 0), _r(1.0, 2.4), _r(0.008, 0.018), 0.0, 1.3, 1.2, GOLD * _r(0.7, 1.3))
## something of hers struck the floor at p, so hard
func thump(p: Vector3, v: float, her: bool) -> void:
	var k := clampf(v / 6.0, 0.2, 1.0)
	if her: for i in _n(int(14.0 * k)): var a := rng.randf() * TAU; puff(p + Vector3(cos(a) * 0.3, 0.12, sin(a) * 0.3), Vector3(cos(a), 0.12, sin(a)) * _r(1.0, 2.6) * k, _r(0.7, 1.4), 0.26 * sc, _r(0.8, 1.3) * sc * (0.5 + 0.5 * k), 0.0, 2.6, 0.25, 0.30 * k, 0.16, 1.2)
	for i in _n(int((26.0 if her else 12.0) * k)): var d := _dir(); d.y = absf(d.y); spark(1, p, d * _r(0.8, 3.2) * k, _r(0.4, 1.1), _r(0.006, 0.013), 0.0, 1.4, 5.0, GOLD * _r(0.7, 1.3))
## as she lies there: at the last she goes up in gold dust
func _down(h: float, r: QueenArt.Rig) -> void:
	var k := smoothstep(3.7, 4.1, float(r.e.dead_t)) * (1.0 - smoothstep(4.6, 4.8, float(r.e.dead_t)))
	if k <= 0.0: return
	glow = maxf(glow, 1.6 * k); from = X.origin + Vector3(0, 0.6, 0); lamp(BEHIND, X.origin, 1.0, GOLD * 0.35 * k)
	for i in 4:
		var q: QueenArt.Rig.Piece = r.pieces[i]
		for j in _due("end%d" % i, (150.0 if i == 0 else 40.0) * k, h):
			var o := q.b.y * _r(-0.9, 1.1) * sc if i == 1 else _dir() * (0.55 if i == 0 else 0.25) * sc
			if i == 0: o += q.b.y * _r(-0.8, 0.5) * sc
			spark(1, q.p + o, Vector3(0, _r(0.5, 1.8), 0) + _dir() * 0.3, _r(0.6, 1.4), _r(0.007, 0.016), 0.0, 1.0, -0.6, (WHITE if j % 4 == 0 else GOLD) * _r(0.8, 1.5))

func clear() -> void:
	stop(); sd.fill(0.0); pd.fill(0.0); s_new = true; p_new = true; s_until = -1.0; p_until = -1.0; now = 0.0; seen = -9.0; was = -1.0; was_act = ""; owed.clear(); light.visible = false; sq.visible = false; pq.visible = false; warm_n = 0
	for i in 3: drop[i].visible = false; fall_v[i] = 0.0
## everything drawn for the stage's first frames with next to nothing in it, its shaders ready before her first way (as DroneBoom.warm)
func warm(p: Vector3) -> void:
	clear(); warm_n = Fx.WARM_FRAMES; sc = 0.001; Music.queen.warm()
	for m: ShaderMaterial in [sm, pm]: m.set_shader_parameter("floor_y", p.y - 1.0)
	spark(1, p, Vector3.ZERO, 0.5, 0.001, 0.0, 1.0, 0.0, Vector3.ZERO); puff(p, Vector3.ZERO, 0.5, 0.001, 0.001, 0.0, 1.0, 0.0, 0.01, 0.0); ln = 0; bolt(p, p + Vector3(0, 0.002, 0), GOLD, 0.005, 0.0, 0.0); lamp(0, p, 0.001, Vector3.ONE * 0.001); _put()
	for q: MeshInstance3D in [dome, pot, drop[0]]: q.visible = true; q.transform = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.001), p)
	thread.visible = true; tm.set_shader_parameter("lip", p); tm.set_shader_parameter("brim", p + Vector3(0, 0.002, 0)); tm.set_shader_parameter("wide", 0.0005); petals.visible = true; fm.set_shader_parameter("mid", p); fm.set_shader_parameter("t", 0.0); light.visible = true; light.light_energy = 0.001; light.position = p; gq.visible = true; lq.visible = true; seen = now + 9.0

# =====================================================================================================================
# the meshes: places by number, the shaders put them where they belong
# =====================================================================================================================
static var _meshes := {}
static func _grid(key: String, verts: PackedVector3Array, uv: PackedVector2Array, ix: PackedInt32Array, nr := PackedVector3Array()) -> ArrayMesh:
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = verts; a[Mesh.ARRAY_TEX_UV] = uv; a[Mesh.ARRAY_INDEX] = ix
	if not nr.is_empty(): a[Mesh.ARRAY_NORMAL] = nr
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); _meshes[key] = m; return m
static func _quad(ix: PackedInt32Array, a: int, b: int, c: int, d: int) -> void: ix.append_array(PackedInt32Array([a, b, c, a, c, d]))
## the lines: x which, y how far along, z which side
static func _strips() -> ArrayMesh:
	if _meshes.has("line"): return _meshes.line
	var v := PackedVector3Array(); var uv := PackedVector2Array(); var ix := PackedInt32Array()
	for l in LINES:
		var o := v.size()
		for i in SEG + 1: for s in 2: v.push_back(Vector3(l, float(i) / SEG, s * 2.0 - 1.0)); uv.push_back(Vector2.ZERO)
		for i in SEG: _quad(ix, o + i * 2, o + i * 2 + 1, o + i * 2 + 3, o + i * 2 + 2)
	return _grid("line", v, uv, ix)
static func _ball(n: int, m: int) -> ArrayMesh:
	var key := "ball%d" % n
	if _meshes.has(key): return _meshes[key]
	var v := PackedVector3Array(); var uv := PackedVector2Array(); var ix := PackedInt32Array()
	for j in m + 1: for i in n + 1: var a := TAU * i / n; var b := PI * j / m; v.push_back(Vector3(cos(a) * sin(b), cos(b), sin(a) * sin(b))); uv.push_back(Vector2(float(i) / n, float(j) / m))
	for j in m: for i in n: var o := j * (n + 1) + i; _quad(ix, o, o + 1, o + n + 2, o + n + 1)
	return _grid(key, v, uv, ix, v)
## the honey: x -1: what is in the pot and lies on its brim (UV: round it, and from the middle out); x 0..: a run down its side (UV: across, along)
static func _honey_mesh() -> ArrayMesh:
	if _meshes.has("honey"): return _meshes.honey
	var v := PackedVector3Array(); var uv := PackedVector2Array(); var ix := PackedInt32Array(); var N := 72; var M := 24
	for j in M + 1: for i in N + 1: v.push_back(Vector3(-1, 0, 0)); uv.push_back(Vector2(float(i) / N, float(j) / M))
	for j in M: for i in N: var o := j * (N + 1) + i; _quad(ix, o, o + 1, o + N + 2, o + N + 1)
	for k in RUNS:
		var b := v.size(); var W := 10; var L := 34
		for j in L + 1: for i in W + 1: v.push_back(Vector3(k, 0, 0)); uv.push_back(Vector2(float(i) / W * 2.0 - 1.0, float(j) / L))
		for j in L: for i in W: var o := b + j * (W + 1) + i; _quad(ix, o, o + 1, o + W + 2, o + W + 1)
	return _grid("honey", v, uv, ix)
static func _tube() -> ArrayMesh:
	if _meshes.has("tube"): return _meshes.tube
	var v := PackedVector3Array(); var uv := PackedVector2Array(); var ix := PackedInt32Array()
	for j in 25: for i in 9: v.push_back(Vector3.ZERO); uv.push_back(Vector2(i / 8.0, j / 24.0))
	for j in 24: for i in 8: var o := j * 9 + i; _quad(ix, o, o + 1, o + 10, o + 9)
	return _grid("tube", v, uv, ix)
static func _petal_mesh() -> ArrayMesh:
	if _meshes.has("petal"): return _meshes.petal
	var v := PackedVector3Array(); var uv := PackedVector2Array(); var ix := PackedInt32Array()
	for k in PETALS:
		var b := v.size()
		for j in 5: for i in 4: v.push_back(Vector3(k, 0, 0)); uv.push_back(Vector2(i / 3.0 * 2.0 - 1.0, j / 4.0))
		for j in 4: for i in 3: var o := b + j * 4 + i; _quad(ix, o, o + 1, o + 5, o + 4)
	return _grid("petal", v, uv, ix)

# =====================================================================================================================
# the shaders
# =====================================================================================================================
static var _shaders := {}
static func shader(kind: String) -> Shader:
	if not _shaders.has(kind):
		var s := Shader.new(); var add := kind in ["line", "lamp", "dome"]; var c: String = {"line": LINE_SHADER, "lamp": LAMP_SHADER, "dome": DOME_SHADER, "honey": HONEY_SHADER, "petal": PETAL_SHADER}[kind]
		s.code = c.replace("$LIGHT", LIGHT_GLSL).replace("$SHADOWS", ", shadows_disabled" if Gfx.fplus else "").replace("$HALL", DroneArt.HALL_GLSL).replace("$ALBEDO", Gfx.ALBEDO_GLSL).replace("$SHOWN", ("#define SHOWN_ADD\n" if add else "") + Gfx.SHOWN_GLSL); _shaders[kind] = s
	return _shaders[kind]

## light added to what is there: c its colour, a how much of it
const LIGHT_GLSL := """
	a = clamp(a, 0.0, 1.0); if (a < 0.003) discard;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	ALBEDO = albedo_of(c); ALPHA = a;
#else
	vec3 under = min(sh_under(SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX), vec3(0.62)); ALBEDO = sh_unshow(min(under + sh_show(c) * a, vec3(1.0))) - sh_unshow(under); ALPHA = 1.0;
#endif
"""

const LINE_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled, skip_vertex_transform;
uniform sampler2D data : filter_nearest, repeat_disable;   // six for each line (QueenFx.line)
uniform float now = 0.0; uniform int lines = 0;
$ALBEDO
$SHOWN
varying float side; varying vec3 tint; varying float core; varying float wide; varying float lit;
vec4 dat(int l, int i) { return texelFetch(data, ivec2(i, l), 0); }
float rnd(float x) { return fract(sin(x * 12.9898 + 4.1414) * 43758.5453); }
// a line that turns a corner n times on its way, at heights that change 20 times a second (round: its end meets its beginning)
float zig(float s, float n, float own, bool round_) { float x = s * n; float i = floor(x); float j = i + 1.0; if (round_) j = mod(j, n); return mix(rnd(i + own), rnd(j + own), x - i) - 0.5; }
vec3 where(int l, float s, vec4 a, vec4 b, vec4 u, vec4 v, vec4 w, int kind) {
	float f = u.w + v.w * 6.2831853 * s; float c = cos(f); float q = sin(f); vec3 o = u.xyz * c + v.xyz * q; vec3 p = mix(a.xyz, b.xyz, s) + o * mix(a.w, b.w, s); if (w.z <= 0.0) return p;
	vec3 o1 = normalize(o); vec3 o2 = v.w == 0.0 ? normalize(v.xyz * c - u.xyz * q) : normalize(cross(u.xyz, v.xyz)); bool r = kind == 2; float n = r ? 9.0 : 6.0; float t = floor(now * 20.0) * 7.31 + w.w * 17.0;
	float e = r ? 1.0 : smoothstep(0.0, 0.12, s) * (kind == 0 ? smoothstep(1.0, 0.90, s) : 1.0);
	float x = zig(s, n, t, r) + 0.55 * zig(s, n * 2.0 + 3.0, t + 31.0, r) + 0.30 * zig(s, n * 5.0, t + 57.0, r); float y = zig(s, n, t + 83.0, r) + 0.55 * zig(s, n * 2.0 + 3.0, t + 109.0, r) + 0.30 * zig(s, n * 5.0, t + 131.0, r);
	return p + (o1 * x + o2 * y) * w.z * e;
}
void vertex() {
	int l = int(VERTEX.x + 0.5); float s = VERTEX.y; side = VERTEX.z; vec4 a = dat(l, 0); vec4 b = dat(l, 1); vec4 u = dat(l, 2); vec4 v = dat(l, 3); vec4 w = dat(l, 4); vec4 c = dat(l, 5); int kind = int(c.w + 0.5); tint = c.rgb;
	vec3 p = where(l, s, a, b, u, v, w, kind); vec3 al = where(l, min(s + 0.004, 1.0), a, b, u, v, w, kind) - where(l, max(s - 0.004, 0.0), a, b, u, v, w, kind); vec3 eye = INV_VIEW_MATRIX[3].xyz; float d = distance(eye, p); float px = 2.0 * d / (abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y);
	float k = 1.0; if (kind == 1) k = mix(1.0, 0.25, s) + 1.1 * exp(-s * 60.0); core = max(w.x * k, px * 0.75); wide = max(w.y * k, core * 3.2); lit = min(1.0, w.x * k / (px * 0.75) + 0.35) * smoothstep(0.25, 0.8, d);
	if (kind == 0) lit *= smoothstep(0.0, 0.05, s) * smoothstep(1.0, 0.75, s); else if (kind == 1) lit *= pow(1.0 - s, 1.35); else if (kind == 3) lit *= smoothstep(0.0, 0.16, s) * smoothstep(1.0, 0.88, s);
	vec3 across = cross(al, eye - p); across = dot(across, across) > 1e-14 ? normalize(across) : INV_VIEW_MATRIX[0].xyz; p += across * side * wide; VERTEX = l < lines ? (VIEW_MATRIX * vec4(p, 1.0)).xyz : vec3(0.0, 0.0, 2.0);
}
void fragment() {
	float x = abs(side) * wide; float in_ = exp(-x * x / (core * core) * 1.1); float out_ = exp(-x / (wide * 0.25)) * (1.0 - side * side); float m = max(max(tint.r, tint.g), max(tint.b, 0.001));
	bool blue = tint.b > tint.r; vec3 c = mix(blue ? tint / m * 2.4 : tint / m * 1.25, blue ? vec3(0.9, 2.4, 6.5) : vec3(2.9, 1.10, 0.10), in_); float a = (in_ + out_ * 0.72) * (blue ? m / 1.9 : m) * lit;
	$LIGHT
}
"""

## soft lights: 0 a glow, 1 a star with its rays, 3 a glow behind her, 4 the rays behind her, 5 the ring of fire
const LAMP_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled, skip_vertex_transform;
uniform vec4 at[10]; uniform vec4 col[10]; uniform float now = 0.0; uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
$ALBEDO
$SHOWN
varying vec2 q; varying flat int kind; varying vec3 tint; varying float own;
void vertex() {
	int i = int(VERTEX.x + 0.5); int n = int(VERTEX.z + 0.5); q = vec2((n == 1 || n == 2) ? 1.0 : -1.0, n >= 2 ? 1.0 : -1.0); vec4 a = at[i]; kind = int(col[i].w + 0.5); tint = col[i].rgb; own = float(i) * 0.37;
	vec3 to = INV_VIEW_MATRIX[3].xyz - a.xyz; float d = length(to); float push = kind >= 3 ? (kind == 5 ? -0.25 : -min(a.w * 0.45, 0.9)) : min(a.w * 0.30, d * 0.3); vec3 p = a.xyz + to / max(d, 0.001) * push + (INV_VIEW_MATRIX[0].xyz * q.x + INV_VIEW_MATRIX[1].xyz * q.y) * a.w;
	VERTEX = a.w > 0.0 ? (VIEW_MATRIX * vec4(p, 1.0)).xyz : vec3(0.0, 0.0, 2.0);
}
void fragment() {
	float r = length(q); if (r > 1.0) discard; float g = 1.0 - r; float a; vec3 c; float m = max(max(tint.r, tint.g), max(tint.b, 0.001)); vec3 t = tint / m;
	if (kind == 1 || kind == 4) {   // white in the middle, long rays that shiver
		float th = atan(q.y, q.x) / 6.2831853; float ray = texture(noise, vec2(th * 2.0 + own + now * 0.05, own + now * 0.35)).r * 0.75 + texture(noise, vec2(th * 5.0 - now * 0.08, own * 2.0 - now * 0.5)).r * 0.5; ray = pow(clamp(ray, 0.0, 1.0), 2.2) * 1.5;
		float f = max(1.0 - r / (0.20 + ray), 0.0); float core = exp(-r * r * (kind == 1 ? 60.0 : 9.0)); a = (f * f * 0.75 + core * 1.2 + 0.30 * g * g) * m * smoothstep(1.0, 0.7, r); c = mix(t * 1.25, vec3(3.6, 1.7, 0.20), clamp(core * 1.5 + f * f * 0.5, 0.0, 1.0));
	} else if (kind == 5) {   // a ring of fire: lightning that runs round it in three strands, tongues of it thrown out, the light it sheds within
		vec2 u = q / max(r, 0.001); float th = atan(q.y, q.x) / 6.2831853; float x = 0.0; float y = 0.0;
		for (int i = 0; i < 3; i++) {
			float k = float(i); float n = (texture(noise, u * 0.17 + vec2(k * 0.31, now * 0.30 + k * 0.4)).b - 0.5) * 0.30 + (texture(noise, u * 0.50 + vec2(-now * 0.55, k * 0.23)).b - 0.5) * 0.20 + (texture(noise, u * 1.40 + vec2(now * 0.8 + k * 0.5, -now * 0.6)).b - 0.5) * 0.10;
			float d = abs(r - 0.60 - n); x += 0.0085 / (d + 0.0060) * (1.0 - 0.22 * k); y += exp(-d * 13.0);
		}
		float ray = texture(noise, vec2(th * 4.0, now * 0.7)).r * 0.6 + texture(noise, vec2(th * 11.0, 0.5 - now * 0.9)).r * 0.4; float out_ = r > 0.55 ? exp(-(r - 0.55) / (0.02 + 0.22 * ray * ray)) : exp(-(0.55 - r) * 6.0); x = max(x - 0.10, 0.0);
		a = (min(x, 1.4) + y * 0.10 + out_ * 0.30) * m * smoothstep(1.0, 0.82, r); c = mix(t * 1.25, vec3(3.6, 1.7, 0.20), clamp(x * 0.9 - 0.1, 0.0, 1.0));
	} else { a = (g * g * 0.7 + g * g * g * g * 0.6) * m; c = mix(t * 1.25, kind == 0 && t.g < 0.6 ? vec3(3.0, 1.35, 0.14) : t * 1.6, g * g * g); }
	$LIGHT
}
"""

## the burst's dome: a bright thin edge, a haze of streaks within
const DOME_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
uniform float lit = 1.0; uniform float now = 0.0; uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
$ALBEDO
$SHOWN
varying vec3 o;
void vertex() { o = VERTEX; }
void fragment() {
	float f = 1.0 - abs(dot(normalize(NORMAL), normalize(VIEW))); vec3 v = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(o, 0.0)).xyz); float th = atan(v.y, v.x) / 6.2831853; float s = texture(noise, vec2(th * 3.0, 0.3 + now * 0.4)).r * 0.6 + texture(noise, vec2(th * 8.0, 0.7 - now * 0.6)).r * 0.4; vec4 n = texture(noise, v.xy * 0.45 + now * 0.05);
	float edge = smoothstep(0.80, 0.965, f) * smoothstep(1.0, 0.985, f); float fine = exp(-pow((f - 0.955) / 0.022, 2.0)); float a = (fine * 0.85 + edge * (0.26 + 0.30 * n.b) + 0.42 * mix(0.35, 1.0, f) * (0.35 + 1.5 * s * s)) * lit * 0.60;
	vec3 c = mix(vec3(1.25, 0.34, 0.024), vec3(3.2, 1.4, 0.15), fine * 0.8);
	$LIGHT
}
"""

## the honey. part 0: in the pot, over its brim and down its side; 1: the thread to her lips; 2: a drop
const HONEY_SHADER := """
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx$SHADOWS;
stencil_mode write, compare_always, 3;   // (the light is in it: neither the moon's shadow nor the corners' occlusion darkens it. With 2 the thread was black under her chin on a computer's top quality)
uniform int part = 0; uniform float now = 0.0; uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
uniform float full = 0.0; uniform float over = 0.0; uniform vec2 runs[5];   // how high it stands in the pot (1: to the brim), how far it is over the brim; each run's angle round the pot, and how far down it has come
uniform vec3 lip = vec3(0.0); uniform vec3 brim = vec3(0.0); uniform float wide = 0.0; uniform float sag = 0.0;
uniform vec3 fill = vec3(0.165, 0.118, 0.062);
$ALBEDO
$HALL
varying float deep; varying vec3 wp; varying float show;
// along from inside the brim, over it and down the pot's side (QueenFx._on_pot): how far out and how high; which way is off it
vec4 prof(float d) {
	if (d < 0.0628) { float t = 3.14159265 - d / 0.020; vec2 n = vec2(cos(t), sin(t)); return vec4(vec2(0.183, 0.1615) + n * 0.020, n); }
	float y = 0.1615 - (d - 0.0628); float r = 0.2405 * sqrt(max(1.0 - pow((y + 0.01) / 0.30, 2.0), 0.02)); return vec4(r, y, normalize(vec2(r / 0.0578, (y + 0.01) / 0.09)));
}
vec3 on(float t, float d, float h) { vec4 p = prof(d); vec2 q = p.xy + p.zw * h; return vec3(cos(t) * q.x, q.y, sin(t) * q.x); }
vec3 pool(vec2 u) {   // in the pot (to 0.5 out), then over the brim, down to where its edge is just now
	float t = u.x * 6.2831853; float w = sin(t * 3.0 + 0.6) * 0.5 + sin(t * 5.0 + 2.0) * 0.3 + sin(t * 8.0) * 0.2;
	if (u.y <= 0.5 || over <= 0.001) { float k = min(u.y * 2.0, 1.0); float y = mix(0.03, 0.166, full) + 0.004 * full * k * k * k + 0.0012 * sin(k * 9.0 - now * 5.0) * (1.0 - k); float r = k * 0.1645; return vec3(cos(t) * r, y, sin(t) * r); }
	float k = (u.y - 0.5) * 2.0; float end = 0.008 + over * (0.066 + 0.011 * w); return on(t, mix(0.004, end, k), 0.0075 * over * sqrt(max(1.0 - pow(k, 5.0), 0.0)) - 0.0006);
}
vec3 run(int i, vec2 u) {   // a run: broad where it leaves the brim, thin on its way, a drop at its end
	float L = 0.030 + runs[i].y; float d = 0.036 + u.y * L; float s = u.y; float e = 1.0 - (1.0 - s) * L / 0.034; float bead = s > 1.0 - 0.034 / L ? clamp(e, 0.0, 1.0) : 0.0;
	float w = mix(0.034, 0.0085, smoothstep(0.0, 0.45, s)); float h = mix(0.0055, 0.0050, s); float cap = sqrt(max(1.0 - bead * bead, 0.0)); float drop_ = exp(-pow((d - 0.036 - L + 0.017) / 0.014, 2.0)); w = (w + 0.0065 * drop_) * cap; h = (h + 0.0095 * drop_) * cap;
	float t = runs[i].x + u.x * w / 0.21 + 0.05 * sin(d * 26.0 + float(i) * 2.0) * smoothstep(0.06, 0.14, d); return on(t, d, h * sqrt(max(1.0 - u.x * u.x, 0.0)) - 0.0008);
}
vec3 cord(vec2 u, vec3 x, vec3 z) { float s = u.y; float e = 1.0 - min(s / 0.10, 1.0); float w = wide * (0.95 + 0.25 * (1.0 - s) + 1.15 * pow(s, 7.0) + 0.28 * exp(-pow((s - fract(now * 0.55)) / 0.09, 2.0))) * sqrt(max(1.0 - e * e, 0.0)); float t = u.x * 6.2831853; vec3 p = mix(lip, brim, s) - vec3(0.0, 4.0 * sag * s * (1.0 - s), 0.0); return p + (x * cos(t) + z * sin(t)) * w; }
void vertex() {
	show = 1.0; deep = 1.0; vec3 p = VERTEX; vec3 n = NORMAL;
	if (part == 0) {
		int i = int(floor(VERTEX.x + 0.5)); vec2 u = UV;
		if (i < 0) { p = pool(u); vec3 dx = pool(u + vec2(0.004, 0.0)) - pool(u - vec2(0.004, 0.0)); vec3 dy = pool(vec2(u.x, min(u.y + 0.006, 1.0))) - pool(vec2(u.x, max(u.y - 0.006, 0.001))); n = cross(dx, dy); n = dot(n, n) > 1e-20 ? normalize(n) : vec3(0.0, 1.0, 0.0); if (u.y < 0.48 && n.y < 0.0) n = -n; deep = u.y < 0.5 ? 1.0 : 0.62 * sqrt(max(1.0 - pow((u.y - 0.5) * 2.0, 4.0), 0.0)); if (u.y > 0.5) { vec4 q = prof(0.03); if (dot(n, vec3(cos(u.x * 6.2831853) * q.z, q.w, sin(u.x * 6.2831853) * q.z)) < -0.2) n = -n; } }
		else { show = runs[i].y > 0.004 && over > 0.5 ? 1.0 : 0.0; p = run(i, u); vec3 dx = run(i, vec2(min(u.x + 0.04, 1.0), u.y)) - run(i, vec2(max(u.x - 0.04, -1.0), u.y)); vec3 dy = run(i, vec2(u.x, min(u.y + 0.012, 1.0))) - run(i, vec2(u.x, max(u.y - 0.012, 0.0))); n = cross(dx, dy); n = dot(n, n) > 1e-20 ? normalize(n) : vec3(0.0, -1.0, 0.0); vec3 out_ = vec3(p.x, 0.0, p.z); if (dot(n, out_) < 0.0) n = -n; deep = mix(0.35, 1.0, smoothstep(0.4, 1.0, u.y)) * sqrt(max(1.0 - u.x * u.x * 0.8, 0.0)); }
	} else if (part == 1) { vec3 al = normalize(brim - lip + vec3(0.0001, 0.0, 0.0)); vec3 x = normalize(cross(al, vec3(0.13, 0.2, 1.0))); vec3 z = cross(al, x); p = cord(UV, x, z); n = normalize(x * cos(UV.x * 6.2831853) + z * sin(UV.x * 6.2831853)); deep = 0.55; }
	if (show < 0.5) p = vec3(0.0, 0.1, 0.0);
	VERTEX = p; NORMAL = n; wp = (MODEL_MATRIX * vec4(p, 1.0)).xyz;
}
void fragment() {
	if (show < 0.5) discard; vec3 vn = normalize(NORMAL); vec3 V = normalize(VIEW); if (dot(vn, V) < 0.0) vn = -vn; vec3 n = normalize((INV_VIEW_MATRIX * vec4(vn, 0.0)).xyz); vec3 v = normalize((INV_VIEW_MATRIX * vec4(V, 0.0)).xyz); float nv = clamp(dot(n, v), 0.0, 1.0);
	// light goes into it, turns amber on its way and comes out at its edges: palest where it is thin
	float th = clamp(deep * mix(0.45, 1.0, nv), 0.0, 1.0); vec3 base = mix(vec3(1.0, 0.32, 0.008), vec3(0.78, 0.175, 0.002), th); NORMAL = vn; ALBEDO = albedo_of(base * 0.75); ROUGHNESS = 0.10; SPECULAR = 0.55; METALLIC = 0.0;
	vec3 d = reflect(-v, n); float fr = 0.045 + 0.60 * pow(1.0 - nv, 4.0); vec3 emis = (hall_at(d, wp, 0.08) + fill * (0.75 + 0.45 * d.y)) * fr; vec3 thr = refract(-v, n, 0.70); emis += vec3(1.0, 0.262, 0.003) * (0.20 + 0.72 * pow(clamp(thr.y * -0.5 + 0.5, 0.0, 1.0), 2.0) * (1.0 - 0.45 * th)) * (0.35 + fill * 3.0);
	float h1 = dot(vn, normalize(V + normalize(vec3(-0.40, 0.62, 0.68)))); float h2 = dot(vn, normalize(V + normalize(vec3(0.55, 0.30, 0.75)))); emis += vec3(2.6, 1.7, 0.7) * smoothstep(0.985, 0.996, h1) + vec3(0.7, 0.28, 0.04) * smoothstep(0.975, 0.998, h2);
	EMISSION = albedo_of(emis);
}
"""

## the petals about her as she drinks: each let go in its turn, round her and down, turning over as it falls
const PETAL_SHADER := """
shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled, shadows_disabled;
uniform vec3 mid = vec3(0.0); uniform float t = 0.0; uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
$ALBEDO
varying vec2 q; varying float own;
float rnd(float x) { return fract(sin(x * 91.3458) * 47453.5453); }
void vertex() {
	float i = VERTEX.x; q = UV; own = rnd(i + 0.7); float a0 = rnd(i + 0.1) * 6.2831853; float b = rnd(i + 0.2) * 3.4; float life = 2.0 + 0.9 * rnd(i + 0.3); float k = (t - b) / life; float on = step(0.0, k) * step(k, 1.0); k = clamp(k, 0.0, 1.0); float s = smoothstep(0.0, 0.12, k) * smoothstep(1.0, 0.82, k) * smoothstep(5.95, 5.4, t); float a = a0 + (1.5 + rnd(i + 0.4)) * k * life * 0.8; float r = 0.75 + 1.15 * rnd(i + 0.5) + 0.2 * sin(k * 9.0 + a0);
	vec3 c = mid + vec3(cos(a) * r, 1.55 - 2.9 * k + 0.5 * rnd(i + 0.6) + 0.10 * sin(k * 13.0 + a0), sin(a) * r); float w = (0.030 + 0.028 * own) * s * on;
	float u = q.x * (1.0 - pow(abs(q.y * 1.25 - 0.62), 2.6)); vec3 p = vec3(u * 0.72, (q.y - 0.5) * 2.0, 0.30 * (u * u + 0.7 * (q.y - 0.5) * (q.y - 0.5))); vec3 n = normalize(vec3(-0.55 * u, -0.4 * (q.y - 0.5), 1.0));
	float f = t * (2.0 + 2.5 * own) + a0; float g = t * (1.4 + rnd(i + 0.9)) + a0 * 2.0; mat3 m = mat3(vec3(cos(f), 0.0, -sin(f)), vec3(0.0, 1.0, 0.0), vec3(sin(f), 0.0, cos(f))) * mat3(vec3(1.0, 0.0, 0.0), vec3(0.0, cos(g), sin(g)), vec3(0.0, -sin(g), cos(g)));
	VERTEX = c + m * p * w; NORMAL = m * n;
}
void fragment() {
	vec3 c = mix(vec3(0.62, 0.13, 0.19), vec3(0.98, 0.29, 0.38), smoothstep(0.0, 0.7, q.y)); c = mix(c, vec3(1.0, 0.42, 0.50), smoothstep(0.6, 1.0, abs(q.x)) * 0.5) * (0.92 + 0.14 * texture(noise, vec2(q.x * 0.6, q.y * 0.12)).r);
	ALBEDO = albedo_of(c); ROUGHNESS = 0.8; BACKLIGHT = c * 0.5; EMISSION = albedo_of(c * 0.42);
}
"""
