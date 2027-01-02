class_name PatrolFx
extends Node3D
## What shows round stage 4's 격투 순찰 로봇 as it fights (1.107.0, the owner's: "동영상처럼 이펙트가 나게 해"), measured on the owner's
## film: the golden strands a kicking foot draws after it, going over into smoke; the sparks it throws off at the top of the front
## kick; the star of sparks, the flash and the glassy ring, square to the leg, where a kick lands, with long white needles and a
## second ring for the flying one; the dust its feet beat up, the thin jagged ring that runs out over the floor and the dust behind
## it as it comes down on three points, the steam off its neck and its eyes flaring up then; and what comes out of it as it is
## shot down. One for the ship (Robots.kicks), in the world's own place. A spark, a puff of dust, a ring is a row of numbers
## written once, the shaders work out from it and the clock where it is and how it looks (the sparks' is DroneBoom's); a trail is
## where the foot was these last moments. So next to nothing is moved from here. What shows when goes by how the robot moves
## (PatrolArt.Rig.shows), so the two keep together. All of it only shows, and draws on numbers of its own, never the fights'.

const SPARKS := 560; const DUST := 224; const MARKS := 72; const EYES := 48   # (each kind's places, the oldest given up; the eyes: two for each robot, by its number)
const TRAILS := 8; const STRANDS := 7; const PLACES := 26; const SEG := 40    # (so many feet at once; the strands of a trail; how many places of the foot it goes by, how finely it is drawn)
const TRAIL_T := 0.52                 # how long a strand glows at the most
# the colours of light, as they have to be for the game's tone curve to show them so (measured on the film): the sparks' orange and gold, a flash's middle, the current's blue
const ORANGE := Vector3(1.0, 0.40, 0.10); const GOLD := Vector3(1.0, 0.62, 0.26); const WHITE := Vector3(1.0, 0.86, 0.62); const BLUE := Vector3(0.40, 0.70, 1.0); const PALE := Vector3(0.36, 0.38, 0.41)

var rng := RandomNumberGenerator.new(); var now := 0.0; var share := 1.0; var warm_n := 0; var bright := true
var sd := PackedFloat32Array(); var si: Image; var st: ImageTexture; var sn := 0; var s_new := false; var s_until := -1.0; var sm: ShaderMaterial; var sq: MeshInstance3D
var dd := PackedFloat32Array(); var di: Image; var dt_: ImageTexture; var dn := 0; var d_new := false; var d_until := -1.0; var dm: ShaderMaterial; var dq: MeshInstance3D
var md := PackedFloat32Array(); var mi: Image; var mt: ImageTexture; var mn := 0; var m_new := false; var m_until := -1.0; var mm: ShaderMaterial; var mq: MeshInstance3D
var ti: Image; var tt: ImageTexture; var tm: ShaderMaterial; var tq: MeshInstance3D; var trails: Array[Trail] = []; var info := PackedVector4Array()
var lamps: Array[OmniLight3D] = []; var lamp_t := PackedFloat32Array(); var lamp_e := PackedFloat32Array(); var lamp_n := 0
var bursts := 0; var rings := 0; var lands := 0   # (counted, for the checks)

## a foot's trail: where its heel and its toes were, the newest first, and when
class Trail:
	var heel := PackedFloat32Array(); var toe := PackedFloat32Array(); var n := 0; var by = null; var side := 0; var until := -1.0; var own := 0.0; var smoke := Vector3.INF; var fed := -1.0

func _init() -> void:
	name = "PatrolFx"; rng.seed = 71923; set_meta("shadow", false)
	var all := AABB(Vector3(-4000, -4000, -4000), Vector3(8000, 8000, 8000))   # (their places are the shaders')
	sd.resize(SPARKS * 16); si = Image.create(4, SPARKS, false, Image.FORMAT_RGBAF); st = ImageTexture.create_from_image(si); sm = _mat(DroneBoom.shader("add"), st); sq = _node("Sparks", FxLayer._mesh(SPARKS, 1), sm, all, 0.06)
	dd.resize(DUST * 16); di = Image.create(4, DUST, false, Image.FORMAT_RGBAF); dt_ = ImageTexture.create_from_image(di); dm = _mat(shader("dust"), dt_); dq = _node("Dust", FxLayer._mesh(DUST, 1), dm, all, 0.02)
	md.resize((MARKS + EYES) * 16); mi = Image.create(4, MARKS + EYES, false, Image.FORMAT_RGBAF); mt = ImageTexture.create_from_image(mi); mm = _mat(shader("mark"), mt); mq = _node("Marks", FxLayer._mesh(MARKS + EYES, 1), mm, all, 0.05)
	ti = Image.create(PLACES * 2, TRAILS, false, Image.FORMAT_RGBAF); tt = ImageTexture.create_from_image(ti); tm = _mat(shader("trail"), tt); tq = _node("Trails", _strips(), tm, all, 0.07); info.resize(TRAILS)
	for i in TRAILS: var t := Trail.new(); t.heel.resize(PLACES * 4); t.toe.resize(PLACES * 4); trails.push_back(t)
	for i in 2:
		var l := OmniLight3D.new(); l.visible = false; l.omni_range = 5.5; l.omni_attenuation = 1.3; l.shadow_enabled = false; l.light_energy = 0.0; l.light_specular = 0.3; l.light_color = Color(1.0, 0.66, 0.34); add_child(l); lamps.push_back(l); lamp_t.push_back(9.0); lamp_e.push_back(0.0)
func _mat(s: Shader, t: ImageTexture) -> ShaderMaterial: var m := ShaderMaterial.new(); m.shader = s; m.set_shader_parameter("data", t); m.set_shader_parameter("noise", RaceArt.noise_tex()); return m
func _node(n: String, mesh: Mesh, m: ShaderMaterial, box: AABB, sort: float) -> MeshInstance3D:
	var q := MeshInstance3D.new(); q.name = n; q.mesh = mesh; q.material_override = m; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; q.custom_aabb = box; q.sorting_offset = sort; q.visible = false
	q.layers = 1 << (Gfx.MAIN_ONLY - 1); add_child(q); return q   # (as DroneBoom's: not in the occlusion's picture, nor the moon's)

# ---- what is written into them ----
## a spark (DroneBoom.spark's kinds: 0 a streak that falls and bounces, 1 an ember, 2 a flash, 3 its rays, 5 an arc from p to p + v), late s from now
func spark(kind: int, p: Vector3, v: Vector3, life: float, w: float, w1: float, drag: float, grav: float, c: Vector3, late := 0.0) -> void:
	var b := now + late; _row(sd, sn, p, b, v, life, w, w1, drag, grav); sd[sn * 16 + 12] = c.x; sd[sn * 16 + 13] = c.y; sd[sn * 16 + 14] = c.z; sd[sn * 16 + 15] = kind + rng.randf() * 0.5; sn = (sn + 1) % SPARKS; s_new = true; s_until = maxf(s_until, b + life)
## a puff of dust: how it goes, for how long, its width at first and at last, how the air slows it, how it rises, how thick it is, how pale (0: the brown smoke behind a foot, 1: steam)
func puff(p: Vector3, v: Vector3, life: float, w0: float, w1: float, drag: float, rise: float, thick: float, pale: float, late := 0.0) -> void:
	var b := now + late; _row(dd, dn, p, b, v, life, w0, w1, drag, rise); var o := dn * 16 + 12; dd[o] = thick; dd[o + 1] = pale; dd[o + 2] = rng.randf(); dd[o + 3] = rng.randf_range(-1.0, 1.0); dn = (dn + 1) % DUST; d_new = true; d_until = maxf(d_until, b + life)
## a mark in the air: kind 0 a ring square to n, 1 the ring that runs out over the floor, 2 a needle along n; from r0 to r1 big (a needle: how far out it begins, how far it reaches), its line so thick, how strong it is
func mark(kind: int, p: Vector3, n: Vector3, life: float, r0: float, r1: float, thick: float, lit: float, c := PALE, late := 0.0) -> void: _mark(mn, kind, p, n, life, r0, r1, thick, lit, c, late); mn = (mn + 1) % MARKS
func _mark(i: int, kind: int, p: Vector3, n: Vector3, life: float, r0: float, r1: float, thick: float, lit: float, c: Vector3, late: float) -> void:
	var b := now + late; _row(md, i, p, b, n, life, r0, r1, thick, lit); var o := i * 16 + 12; md[o] = c.x; md[o + 1] = c.y; md[o + 2] = c.z; md[o + 3] = kind + rng.randf() * 0.9; m_new = true; m_until = maxf(m_until, b + life)
func _row(d: PackedFloat32Array, i: int, p: Vector3, b: float, v: Vector3, life: float, x: float, y: float, z: float, w: float) -> void:
	var o := i * 16; d[o] = p.x; d[o + 1] = p.y; d[o + 2] = p.z; d[o + 3] = b; d[o + 4] = v.x; d[o + 5] = v.y; d[o + 6] = v.z; d[o + 7] = life; d[o + 8] = x; d[o + 9] = y; d[o + 10] = z; d[o + 11] = w
func _dir() -> Vector3: var z := rng.randf_range(-1.0, 1.0); var a := rng.randf() * TAU; var q := sqrt(1.0 - z * z); return Vector3(cos(a) * q, z, sin(a) * q)
func _r(a: float, b: float) -> float: return rng.randf_range(a, b)
func _n(n: float) -> int: return maxi(1, roundi(n * share))
func _lamp(p: Vector3, e: float, c := Color(1.0, 0.66, 0.34)) -> void:
	if share < 0.6: return   # (none as the quality goes down)
	var l := lamps[lamp_n]; lamp_t[lamp_n] = 0.0; lamp_e[lamp_n] = e; lamp_n = 1 - lamp_n; l.position = p; l.light_color = c

# ---- what it does, by name ----
## a kick lands at p, the leg going d: the flash, the star of sparks, the ring; k: how big (the flying one: with a second ring, needles and a puff of smoke)
func burst(p: Vector3, d: Vector3, k: float, flying := false) -> void:
	bursts += 1; spark(2, p, Vector3.ZERO, 0.11, 0.15 * k, 0.27 * k, 3.0, 0.0, GOLD * 0.30); spark(3, p, Vector3.ZERO, 0.09, 0.36 * k, 0.62 * k, 3.0, 0.0, GOLD * 0.24); _lamp(p + d * 0.2 + Vector3(0, 0.1, 0), 1.0 * k)
	for i in _n(74.0 * k):   # a star of short streaks, more of them ahead than behind
		var o := (_dir() + d * (0.75 if flying else 0.35)).normalized(); var v := _r(2.4, 8.6) * sqrt(k)
		spark(0, p + o * _r(0.06, 0.30) * k, o * v + Vector3(0, 0.5, 0), _r(0.34, 1.05), _r(0.0050, 0.0105), 0.0, 4.2, 5.0, (WHITE if i % 7 == 0 else (GOLD if i % 7 < 4 else ORANGE)) * _r(0.9, 1.6), rng.randf() * 0.03)
	ring(p, d, 0.98 * k, 0.40 if not flying else 0.46, 1.0)
	if not flying: return
	ring(p - d * 0.20, d, 1.12 * k, 0.52, 0.6, 0.035)
	var side := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized(); var up := side.cross(d); var at := rng.randf() * TAU
	for i in 7:   # thrown out ahead of it, each its own way
		var a := at + TAU * i / 7.0 + _r(-0.3, 0.3); var o := (d * _r(0.5, 1.0) + (side * cos(a) + up * sin(a)) * _r(0.45, 0.9)).normalized(); mark(2, p, o, _r(0.34, 0.56), 0.12, _r(0.95, 1.75), _r(0.016, 0.030), _r(0.8, 1.2), PALE, _r(0.0, 0.03))
	for i in _n(7.0): puff(p + _dir() * 0.08, _dir() * _r(0.3, 0.9) + d * 0.5, _r(0.7, 1.2), 0.12, _r(0.42, 0.65), 3.0, 0.25, 0.42, 0.62, _r(0.02, 0.10))
## a ring of shaken air, square to d, out to r
func ring(p: Vector3, d: Vector3, r: float, life: float, lit: float, late := 0.0) -> void: rings += 1; mark(0, p, d, life, 0.10 * r, r, 0.040, lit, PALE, late)
## the sparks a foot flings on ahead of it, going v, at the top of a front kick
func flick(p: Vector3, v: Vector3) -> void:
	var u := v.normalized(); spark(2, p, u, 0.16, 0.20, 0.34, 3.0, 0.0, GOLD * 0.35)
	for i in _n(46.0): var o := (_dir() * 0.62 + u).normalized(); spark(0, p + _dir() * 0.06 + o * _r(0.0, 0.20), o * _r(1.6, 6.2), _r(0.35, 0.95), _r(0.0035, 0.007), 0.0, 3.2, 6.5, (GOLD if i % 3 else ORANGE) * _r(0.9, 1.5), rng.randf() * 0.09)
	for i in _n(3.0): puff(p + _dir() * 0.05, u * _r(0.3, 0.8) + _dir() * 0.2, _r(0.8, 1.3), 0.09, _r(0.30, 0.44), 2.4, 0.5, 0.38, 0.35, 0.03 * i)
## a blow of its fists meets something at p
func tap(p: Vector3, d: Vector3) -> void:
	spark(2, p, Vector3.ZERO, 0.09, 0.20, 0.36, 3.0, 0.0, GOLD * 0.6); mark(0, p, d, 0.20, 0.04, 0.27, 0.05, 0.55)
	for i in _n(13.0): spark(0, p, (_dir() + d * 0.2).normalized() * _r(1.6, 4.6), _r(0.16, 0.42), _r(0.003, 0.006), 0.0, 4.0, 7.0, (GOLD if i % 2 else ORANGE) * _r(0.9, 1.4))
## dust beaten up round p on the floor, n puffs of it thrown out at v, so big
func dust(p: Vector3, n: float, v: float, big: float, thick := 0.62, away := Vector3.ZERO) -> void:
	var c := _n(n); var at := rng.randf() * TAU
	for i in c:
		var a := at + TAU * (i + _r(-0.35, 0.35)) / c; var o := Vector3(cos(a), 0.0, sin(a)); var w := big * _r(0.75, 1.25)
		puff(p + o * _r(0.05, 0.16) + Vector3(0, w * 0.16, 0), o * v * _r(0.55, 1.15) + away * _r(0.6, 1.2) + Vector3(0, _r(0.10, 0.42), 0), _r(0.8, 1.7), w * 0.42, w * _r(1.1, 1.6), 2.6, _r(0.10, 0.40), thick, _r(0.55, 0.8), rng.randf() * 0.05)
## down on three points: the ring that runs out over the floor, and the dust behind it
func land(p: Vector3) -> void:
	lands += 1; mark(1, p + Vector3(0, 0.015, 0), Vector3.UP, 0.78, 0.25, 2.35, 0.018, 1.0); mark(1, p + Vector3(0, 0.02, 0), Vector3.UP, 0.50, 0.15, 1.45, 0.02, 0.5, PALE, 0.05); _lamp(p + Vector3(0, 0.4, 0), 0.5, Color(0.86, 0.92, 1.0)); var c := _n(26.0)
	for i in c:
		var a := TAU * (i + _r(-0.4, 0.4)) / c; var o := Vector3(cos(a), 0.0, sin(a)); var far := i % 3 == 0; var w := _r(0.36, 0.62)
		puff(p + o * _r(0.12, 0.30) + Vector3(0, 0.06, 0), o * (_r(2.0, 3.6) if not far else _r(3.4, 4.6)) + Vector3(0, _r(0.15, 0.75), 0), _r(1.1, 2.1), w * 0.36, w * _r(1.1, 1.6), 2.9, _r(0.15, 0.50), 0.66, _r(0.6, 0.85), 0.02 + rng.randf() * 0.09)
	for i in _n(10.0): var o := (_dir() * Vector3(1, 0.3, 1)).normalized(); spark(0, p + o * 0.1 + Vector3(0, 0.05, 0), Vector3(o.x, absf(o.y) + 0.25, o.z) * _r(1.0, 3.0), _r(0.25, 0.6), 0.004, 0.0, 2.0, 9.0, ORANGE * _r(0.6, 1.1))
## steam off its neck at p
func steam(p: Vector3, v: Vector3) -> void: puff(p + _dir() * 0.02, v + Vector3(_r(-0.10, 0.10), _r(0.45, 0.85), _r(-0.10, 0.10)), _r(0.7, 1.25), 0.045, _r(0.16, 0.30), 1.1, 0.35, 0.40, 1.0)
## its eyes flare up: k how much (n: the robot's own number; written anew as long as they do)
func eyes(n: int, a: Vector3, b: Vector3, k: float) -> void:
	for i in 2: _mark(MARKS + (n * 2 + i) % EYES, 3, a if i == 0 else b, Vector3.UP, 0.12, 0.052 + 0.026 * k, 0.0, 1.0, 0.62 * k, Vector3(0.03, 0.42, 1.05), 0.0)
## the current leaping out of it at p as it is shot down, mostly dir's way; big: a blast's
func short_out(p: Vector3, dir: Vector3, big: bool) -> void:
	spark(2, p, Vector3.ZERO, 0.12, 0.35, 0.8, 3.0, 0.0, Vector3(0.6, 0.82, 1.0) * 1.1); _lamp(p + dir * 0.4, 1.1, Color(0.62, 0.80, 1.0))
	for i in _n(34.0 if big else 22.0): spark(0, p + _dir() * 0.05, (_dir() + dir * 0.8).normalized() * _r(1.5, 6.5), _r(0.25, 0.8), _r(0.0035, 0.007), 0.0, 2.0, 9.0, (BLUE if i % 3 == 0 else (GOLD if i % 3 == 1 else ORANGE)) * _r(0.9, 1.5))
	for i in 3: arc(p + _dir() * 0.12, p + _dir() * 0.30)
	for i in _n(4.0): puff(p + _dir() * 0.08, _dir() * 0.4 + Vector3(0, 0.4, 0), _r(0.9, 1.6), 0.12, _r(0.45, 0.7), 2.0, 0.5, 0.55, 0.10, 0.05 * i)
func arc(a: Vector3, b: Vector3) -> void: spark(5, a, b - a, _r(0.05, 0.12), 0.10, 0.0, 1.0, 0.0, Vector3(0.62, 0.82, 1.0) * 1.5)

## a foot's trail from now on (by: whose, side: which foot); null: enough of them already
func trail(by: Object, side: int) -> Trail:
	for t in trails:
		if t.by == by and t.side == side and t.until > now: t.until = now + TRAIL_T; return t
	for t in trails:
		if t.until <= now: t.by = by; t.side = side; t.n = 0; t.own = rng.randf(); t.smoke = Vector3.INF; t.until = now + TRAIL_T; t.fed = -1.0; return t
	return null
## ...where that foot is now, how thick the smoke it leaves is
func feed(t: Trail, heel: Vector3, toe: Vector3, smoke := 1.0) -> void:
	# the newest place goes with the foot; those behind it are no nearer to one another than a sixtieth of a second, so that a trail is as long on a fast screen
	if t.n < 2 or now - t.heel[7] >= 0.0160:
		t.heel = PackedFloat32Array([0.0, 0.0, 0.0, 0.0]) + t.heel.slice(0, (PLACES - 1) * 4); t.toe = PackedFloat32Array([0.0, 0.0, 0.0, 0.0]) + t.toe.slice(0, (PLACES - 1) * 4); t.n = mini(t.n + 1, PLACES)
	t.heel[0] = heel.x; t.heel[1] = heel.y; t.heel[2] = heel.z; t.heel[3] = now; t.toe[0] = toe.x; t.toe[1] = toe.y; t.toe[2] = toe.z; t.toe[3] = now; t.until = now + TRAIL_T; t.fed = now
	var mid := (heel + toe) * 0.5
	if not t.smoke.is_finite(): t.smoke = mid; return
	var way := mid - t.smoke; var l := way.length(); var gap := 0.13 / maxf(share, 0.4)
	if l > 1.5: t.smoke = mid; return
	while l > gap:   # the smoke the gold goes over into: along the way it went, a moment later
		t.smoke += way * (gap / l); l -= gap; way = mid - t.smoke
		puff(t.smoke + (toe - heel) * _r(-0.45, 0.45) + _dir() * 0.02, _dir() * 0.14 + way.normalized() * 0.35, _r(0.65, 1.25), _r(0.07, 0.10), _r(0.20, 0.34), 2.2, 0.32, 0.34 * smoke, _r(0.25, 0.42), _r(0.06, 0.12))
		if rng.randf() < 0.55 * share: spark(0, t.smoke + (toe - heel) * _r(-0.5, 0.5), way.normalized() * _r(0.4, 1.8) + _dir() * 0.5, _r(0.25, 0.6), 0.0035, 0.0, 2.0, 5.0, GOLD * _r(0.7, 1.2))

# =====================================================================================================================
## each frame of the fight (Robots.tick)
func step(dt: float) -> void:
	now += dt; var any := false
	for t in trails:
		any = any or (t.until > now and t.n > 1)
		if t.by != null and t.until <= now: t.by = null
	tq.visible = any or warm_n > 0
	if s_new: si.set_data(4, SPARKS, false, Image.FORMAT_RGBAF, sd.to_byte_array()); st.update(si); s_new = false
	if d_new: di.set_data(4, DUST, false, Image.FORMAT_RGBAF, dd.to_byte_array()); dt_.update(di); d_new = false
	if m_new: mi.set_data(4, MARKS + EYES, false, Image.FORMAT_RGBAF, md.to_byte_array()); mt.update(mi); m_new = false
	for q: Array in [[sq, sm, s_until], [dq, dm, d_until], [mq, mm, m_until]]:
		var on: bool = now < float(q[2]) or warm_n > 0; (q[0] as MeshInstance3D).visible = on
		if on: (q[1] as ShaderMaterial).set_shader_parameter("now", now)
	for i in lamps.size():
		lamp_t[i] += dt; var on := lamp_t[i] < 0.5 and lamp_e[i] > 0.0; lamps[i].visible = on or warm_n > 0
		if on: lamps[i].light_energy = lamp_e[i] * (exp(-lamp_t[i] / 0.07) + 0.25 * exp(-lamp_t[i] / 0.20)) * smoothstep(0.5, 0.3, lamp_t[i])
	if warm_n > 0: warm_n -= 1; if warm_n == 0: clear()
## the trails, once the frame's poses are put (it stands below the game, so its turn comes after): a strand begins at the foot as it
## is drawn now, not where it was the frame before, a hand's breadth short of it
func _process(_dt: float) -> void:
	if not tq.visible: return
	var all := PackedFloat32Array()
	for i in TRAILS: var t := trails[i]; info[i] = Vector4(t.n if t.until > now and t.n > 1 else 0, t.own, 1.0, 0.0); all.append_array(t.heel); all.append_array(t.toe)
	ti.set_data(PLACES * 2, TRAILS, false, Image.FORMAT_RGBAF, all.to_byte_array()); tt.update(ti); tm.set_shader_parameter("info", info); tm.set_shader_parameter("now", now)
## the floor there
func floor_at(y: float) -> void: for m: ShaderMaterial in [sm, dm, mm]: m.set_shader_parameter("floor_y", y)
## how much of it is let go at a step of the computer's quality ladder (the owner's: lighter as the picture's quality goes down; phone: as at the lowest)
func level(gfx: int, phone: bool) -> void:
	share = 0.4 if phone or gfx < 0 else (0.5 if gfx == 0 else (0.75 if gfx == 1 else 1.0)); var f := 0.0 if share < 0.6 else 1.0
	if bright != (f > 0.5): bright = f > 0.5; dm.set_shader_parameter("fine", f)
func clear() -> void:
	sd.fill(0.0); dd.fill(0.0); md.fill(0.0); s_new = true; d_new = true; m_new = true; s_until = -1.0; d_until = -1.0; m_until = -1.0; now = 0.0; warm_n = 0
	for t in trails: t.by = null; t.until = -1.0; t.n = 0; t.heel.fill(0.0); t.toe.fill(0.0)
	for q: MeshInstance3D in [sq, dq, mq, tq]: q.visible = false
	for i in lamps.size(): lamps[i].visible = false; lamps[i].light_energy = 0.0; lamp_t[i] = 9.0; lamp_e[i] = 0.0
## everything drawn for the stage's first frames with next to nothing in it, its shaders ready before the first kick (as DroneBoom.warm)
func warm(p: Vector3) -> void:
	clear(); warm_n = Fx.WARM_FRAMES; floor_at(p.y - 1.0); spark(1, p, Vector3.ZERO, 0.5, 0.001, 0.0, 1.0, 0.0, Vector3.ZERO); puff(p, Vector3.ZERO, 0.5, 0.001, 0.001, 1.0, 0.0, 0.01, 0.0); mark(0, p, Vector3.UP, 0.5, 0.0005, 0.001, 0.01, 0.01)
	var t := trail(self, 0); feed(t, p, p + Vector3(0.0005, 0, 0)); now += 0.02; feed(t, p + Vector3(0, 0.0005, 0), p + Vector3(0.0005, 0.0005, 0)); lamps[0].light_energy = 0.001; lamps[0].position = p; lamps[1].light_energy = 0.001; lamps[1].position = p

# =====================================================================================================================
static var _mesh: ArrayMesh = null
## the trails' strands: x which, y how far along, z which side
static func _strips() -> ArrayMesh:
	if _mesh != null: return _mesh
	var v := PackedVector3Array(); var ix := PackedInt32Array()
	for l in TRAILS * STRANDS:
		var o := v.size()
		for i in SEG + 1: for s in 2: v.push_back(Vector3(l, float(i) / SEG, s * 2.0 - 1.0))
		for i in SEG: var b := o + i * 2; ix.append_array(PackedInt32Array([b, b + 1, b + 3, b, b + 3, b + 2]))
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_INDEX] = ix; _mesh = ArrayMesh.new(); _mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return _mesh
static var _shaders := {}
static func shader(kind: String) -> Shader:
	if not _shaders.has(kind):
		var s := Shader.new()
		s.code = ({"dust": DUST_SHADER, "mark": MARK_SHADER, "trail": TRAIL_SHADER}[kind] as String).replace("$PLACES", str(PLACES)).replace("$TRAILS", str(TRAILS)).replace("$STRANDS", str(STRANDS)).replace("$GLOW", "%.3f" % TRAIL_T) \
			.replace("$ALBEDO", Gfx.ALBEDO_GLSL).replace("$SHOWN", Gfx.SHOWN_GLSL); _shaders[kind] = s
	return _shaders[kind]

## the dust, the smoke, the steam: a ball of billows, lit from above by the ship's lamps, that rolls out, thins and comes apart
const DUST_SHADER := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled, skip_vertex_transform;
uniform sampler2D data : filter_nearest, repeat_disable;         // four for each (PatrolFx.puff)
uniform sampler2D noise : filter_linear_mipmap, repeat_enable;   // (RaceArt.noise_tex: ridges, cells, clouds, cracks)
uniform float now = 0.0; uniform float floor_y = 0.0; uniform float fine = 1.0;
$ALBEDO
$SHOWN
varying vec2 q; varying float k; varying float age; varying flat vec4 own; varying vec3 lamp; varying float near; varying float wy; varying float big;
vec4 dat(int s, int i) { return texelFetch(data, ivec2(i, s), 0); }
void vertex() {
	int s = int(VERTEX.x + 0.5); int n = int(VERTEX.z + 0.5); q = vec2((n == 1 || n == 2) ? 1.0 : -1.0, n >= 2 ? 1.0 : -1.0); vec4 a = dat(s, 0); vec4 b = dat(s, 1); vec4 c = dat(s, 2); own = dat(s, 3);
	age = now - a.w; k = age / max(b.w, 1e-4); bool live = age >= 0.0 && k < 1.0 && b.w > 0.0; k = clamp(k, 0.0, 1.0); float t = max(age, 0.0); float w = mix(c.x, c.y, 1.0 - pow(1.0 - k, 2.4)) * 0.5; big = w;
	vec3 p = a.xyz + b.xyz * ((1.0 - exp(-c.z * t)) / c.z) + vec3(0.0, c.w * t * t / (0.6 + t), 0.0); p.y = max(p.y, floor_y + w * 0.40); vec3 eye = INV_VIEW_MATRIX[3].xyz; near = smoothstep(0.12, 0.40 + w * 1.1, distance(eye, p));
	float an = own.z * 6.2831853 + own.w * 1.5 * (1.0 - exp(-1.3 * t)); float co = cos(an); float si = sin(an); vec3 bx = INV_VIEW_MATRIX[0].xyz; vec3 by = INV_VIEW_MATRIX[1].xyz; vec3 hx = bx * co + by * si; vec3 hy = by * co - bx * si;
	vec3 up = normalize(vec3(0.12, 1.0, 0.08)); lamp = vec3(dot(up, hx), dot(up, hy), dot(up, INV_VIEW_MATRIX[2].xyz)); vec3 wp = p + (hx * q.x + hy * q.y) * w; wy = wp.y; VERTEX = live ? (VIEW_MATRIX * vec4(wp, 1.0)).xyz : vec3(0.0, 0.0, 2.0);
}
// how high its billows stand there: domes side by side, small ones on the big ones
float hill(vec2 u, vec2 o, vec2 bend) { vec4 g = texture(noise, u * 0.125 + o + bend, 1.0 + 3.0 * k); float h = 1.0 - g.g * g.g * 1.15; if (fine > 0.5) { vec4 f = texture(noise, u * 0.27 - o.yx * 1.7 + bend * 2.1, 0.8 + 3.0 * k); h = h * 0.70 + 0.21 * (1.0 - f.g * f.g * 1.15) + 0.09 * f.b; } return h; }
void fragment() {
	float r2 = dot(q, q); if (r2 > 1.0) discard;
	vec2 o = vec2(own.z * 7.3, own.z * 3.1 + own.w); vec4 n = texture(noise, q * 0.075 + o.yx - vec2(0.0, age * 0.030)); vec4 n4 = texture(noise, q * 0.30 + o + vec2(age * 0.05, 0.0)); vec2 bend = (n.rb - 0.5) * vec2(0.13, 0.10) * (0.7 + k) + (n4.rb - 0.5) * 0.030;
	float h = hill(q, o, bend); float x = hill(q + vec2(0.11, 0.0), o, bend); float y = hill(q + vec2(0.0, 0.11), o, bend); float ball = sqrt(max(1.0 - r2, 0.0));
	float body = (1.0 - r2) * 1.25 + (h - 0.62) * 1.25 + (n.b - 0.5) * mix(0.5, 1.2, k) + (n4.b - 0.5) * mix(0.15, 0.55, k) - mix(0.14, 0.95, pow(k, 1.2)); float den = smoothstep(0.0, mix(0.62, 1.05, k), body);
	float a = den * own.x * near * smoothstep(0.0, 0.05, age + 0.01) * (1.0 - smoothstep(0.42, 1.0, k)) * smoothstep(floor_y - 0.03, floor_y + 0.05 + big * 0.35, wy); if (a < 0.004) discard;
	vec3 nn = normalize(vec3(q * 0.80 - vec2(x - h, y - h) * mix(3.4, 1.8, k), ball * 0.8 + 0.30)); float up = clamp(dot(nn, lamp) * 0.5 + 0.5, 0.0, 1.0); float lit = mix(0.26, 1.0, up * up) * mix(0.74, 1.0, h) + 0.10 * (1.0 - ball) * up;
	vec3 c = mix(vec3(0.235, 0.165, 0.110), vec3(0.62, 0.575, 0.52), own.y) * mix(vec3(0.95, 0.80, 0.66), vec3(1.0, 0.985, 0.95), up) * lit;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	ALBEDO = albedo_of(c); ALPHA = a;
#else
	vec4 s = shown(sh_show(c), a, SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX); ALBEDO = c; ALPHA = s.a;
#endif
}
"""

## what stands in the air a moment: 0 the shaken ring where a kick lands, 1 the one that runs over the floor, 2 a needle, 3 an eye's glare
const MARK_SHADER := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled, skip_vertex_transform;
uniform sampler2D data : filter_nearest, repeat_disable;         // four for each (PatrolFx.mark)
uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
uniform float now = 0.0; uniform float floor_y = 0.0;
$ALBEDO
$SHOWN
varying vec2 q; varying float k; varying float age; varying flat vec4 col; varying flat float line; varying flat float lit; varying float near; varying float own; varying vec3 wp;
vec4 dat(int s, int i) { return texelFetch(data, ivec2(i, s), 0); }
void vertex() {
	int s = int(VERTEX.x + 0.5); int n = int(VERTEX.z + 0.5); q = vec2((n == 1 || n == 2) ? 1.0 : -1.0, n >= 2 ? 1.0 : -1.0); vec4 a = dat(s, 0); vec4 b = dat(s, 1); vec4 c = dat(s, 2); col = dat(s, 3); line = c.z; lit = c.w; int kind = int(floor(col.w)); own = fract(col.w);
	age = now - a.w; k = age / max(b.w, 1e-4); bool live = age >= 0.0 && k < 1.0 && b.w > 0.0; k = clamp(k, 0.0, 1.0); vec3 eye = INV_VIEW_MATRIX[3].xyz; near = 1.0; wp = a.xyz; vec3 nn = normalize(b.xyz + vec3(1e-5, 0.0, 0.0));
	if (kind == 0) { vec3 to = normalize(eye - a.xyz); nn = normalize(nn + to * (dot(nn, to) < 0.0 ? -0.75 : 0.75)); }   // (turned some of the way to whoever looks, as on the film: from the side it would be no more than a line)
	if (kind <= 1) {   // out from its middle, fast at first (its line stands at 0.8 of the square's half)
		float r = mix(c.x, c.y, 1.0 - pow(1.0 - k, kind == 0 ? 2.6 : 1.9)) / 0.80; vec3 x = normalize(cross(abs(nn.y) < 0.9 ? vec3(0.0, 1.0, 0.0) : vec3(1.0, 0.0, 0.0), nn)); vec3 y = cross(nn, x); wp += (x * q.x + y * q.y) * r;
	} else if (kind == 2) {   // from where it began, out along its way, thin at both its ends
		float l1 = mix(c.x, c.y, 1.0 - pow(1.0 - k, 3.4)); float l0 = mix(c.x, c.y * 0.85, k * k); vec3 p = a.xyz + nn * (q.x > 0.0 ? l1 : l0); vec3 side = cross(nn, eye - p); side = dot(side, side) > 1e-10 ? normalize(side) : INV_VIEW_MATRIX[0].xyz; float px = 2.0 * distance(eye, p) / (abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y); wp = p + side * q.y * max(c.z, px * 1.2);
	} else { vec3 to = normalize(eye - a.xyz); wp = a.xyz + to * 0.09 + (INV_VIEW_MATRIX[0].xyz * q.x * 1.9 + INV_VIEW_MATRIX[1].xyz * q.y) * c.x; }
	VERTEX = live ? (VIEW_MATRIX * vec4(wp, 1.0)).xyz : vec3(0.0, 0.0, 2.0);
}
void fragment() {
	int kind = int(floor(col.w)); float r = length(q); float a = 0.0; vec3 c = col.rgb; float nr = smoothstep(0.10, 0.55, distance(wp, INV_VIEW_MATRIX[3].xyz));
	if (kind == 0) {   // glassy: a fine bright line, not as bright all the way round; white wisps standing in from it, a fainter line within; a breath of haze outside
		if (r > 1.0) discard; float th = atan(q.y, q.x) / 6.2831853; float n1 = texture(noise, vec2(th + own, own * 3.0 + k * 0.10), 2.0).b; float n2 = texture(noise, vec2(th * 5.0, own + r * 0.05), 1.0).r; float n3 = texture(noise, vec2(th * 2.0 - own, 0.4 + own), 2.0).b;
		float e = r - 0.80 - (n3 - 0.5) * 0.030; float w = line * mix(0.75, 1.5, k); float rim = exp(-e * e / (w * w)) * mix(0.55, 1.0, smoothstep(0.35, 0.65, n1)); float in_ = smoothstep(0.012, -0.012, e); float e2 = e + 0.10 + 0.03 * n1; float rim2 = exp(-e2 * e2 / (w * w * 1.6)) * 0.30;
		float wisp = in_ * smoothstep(0.34, 0.80, n2) * exp(e * mix(17.0, 8.0, n3)); float glow = in_ * exp(e * 10.0) * 0.20 + (1.0 - in_) * exp(-e * 30.0) * 0.22 * n1;
		a = (rim * 0.85 + rim2 + wisp * 0.62 + glow + 0.05 * in_ * r) * pow(1.0 - k, 0.9) * lit * nr * smoothstep(floor_y - 0.01, floor_y + 0.30, wp.y); c *= 0.80 + 0.55 * rim + 0.25 * wisp;
	} else if (kind == 1) {   // on the floor: a thin line, and all round it little spikes of every length standing out from it
		if (r > 1.0) discard; float th = atan(q.y, q.x) / 6.2831853; float n1 = texture(noise, vec2(th * 2.0 + own, own)).b; float n2 = texture(noise, vec2(th * 9.0 + own, own * 2.0)).r; float n3 = texture(noise, vec2(th * 4.0, 0.7 - own)).g; float at = 0.80 + (n1 - 0.5) * 0.05; float e = r - at; float w = line * mix(1.0, 0.55, k);
		float rim = exp(-e * e / (w * w)); float far = 0.030 + 0.15 * n3 * n3 * smoothstep(0.05, 0.5, k); float spike = step(0.0, e) * smoothstep(0.30 + 0.62 * clamp(e / far, 0.0, 1.0), 0.52 + 0.62 * clamp(e / far, 0.0, 1.0), n2) * step(e, far); float back = step(e, 0.0) * exp(e * 16.0) * 0.20;
		a = (rim * 0.85 + spike * 0.75 + back) * mix(0.55, 1.0, n1) * (1.0 - smoothstep(0.45, 1.0, k)) * lit * nr;
	} else if (kind == 2) { float x = q.x * 0.5 + 0.5; a = pow(max(1.0 - abs(q.y) / max(4.0 * x * (1.0 - x) * (0.35 + 0.65 * (1.0 - x)) + 0.08, 0.001), 0.0), 1.2) * smoothstep(0.0, 0.15, x) * smoothstep(1.0, 0.80, x) * (1.0 - smoothstep(0.35, 1.0, k)) * lit * nr; }
	else { float g = max(1.0 - r, 0.0); a = clamp(g * g * 0.55 + exp(-q.y * q.y * 90.0) * pow(max(1.0 - abs(q.x), 0.0), 2.0) * 0.40, 0.0, 1.0) * lit; c = mix(c, vec3(0.35, 1.0, 1.6), g * g * g); }
	a = clamp(a, 0.0, 1.0); if (a < 0.004) discard;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	ALBEDO = albedo_of(c); ALPHA = a;
#else
	vec4 s = shown(sh_show(c), a, SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX); ALBEDO = s.rgb; ALPHA = s.a;
#endif
}
"""

## the strands a kicking foot draws after it, as on the film: fine soft lines of pale gold with a thin sheet of the same drawn
## out between them from heel to toe; the gold no longer than a tenth of a second behind the foot, then pale, then grey wisps.
## Laid over what is behind them, not added to it: added, pale gold over the ship's orange walls showed a flat, loud yellow
const TRAIL_SHADER := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled, skip_vertex_transform;
uniform sampler2D data : filter_nearest, repeat_disable;         // for each trail: where its heel was, the newest first, and when; then its toes
uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
uniform vec4 info[$TRAILS]; uniform float now = 0.0;             // how many places it has, its own number
$ALBEDO
$SHOWN
const float ALONG[$STRANDS] = {0.0, 0.17, 0.42, 0.66, 0.86, 1.0, 0.5};
varying float side; varying float core; varying float wide; varying float lit; varying float age; varying float own; varying float way; varying float sheet;
vec4 dat(int t, int i) { return texelFetch(data, ivec2(i, t), 0); }
void vertex() {
	int l = int(VERTEX.x + 0.5); int t = l / $STRANDS; int m = l - t * $STRANDS; float n = info[t].x; side = VERTEX.z; own = fract(info[t].y + float(m) * 0.618034); int last = max(int(n + 0.5) - 1, 1); bool flat_ = m == $STRANDS - 1; sheet = flat_ ? 1.0 : 0.0;
	float f = flat_ ? 0.5 + 0.54 * side : ALONG[m] + (own - 0.5) * 0.06;   // (between heel and toe: the sheet all of it)
	float x = VERTEX.y * float(last); int i = min(int(floor(x)), last - 1); float u = x - float(i); ivec4 j = clamp(ivec4(i - 1, i, i + 1, i + 2), ivec4(0), ivec4(last)); vec3 p[4]; float tm_[2];
	for (int s = 0; s < 4; s++) { vec4 h = dat(t, j[s]); p[s] = mix(h.xyz, dat(t, j[s] + $PLACES).xyz, f); if (s == 1) tm_[0] = h.w; if (s == 2) tm_[1] = h.w; }
	vec3 c1 = p[2] - p[0]; vec3 c2 = 2.0 * p[0] - 5.0 * p[1] + 4.0 * p[2] - p[3]; vec3 c3 = 3.0 * p[1] - p[0] - 3.0 * p[2] + p[3]; vec3 at = 0.5 * (2.0 * p[1] + (c1 + (c2 + c3 * u) * u) * u); vec3 al = 0.5 * (c1 + (2.0 * c2 + 3.0 * c3 * u) * u);
	float born = mix(tm_[0], tm_[1], u); age = now - born; float sp = length(p[2] - p[1]) / max(tm_[0] - tm_[1], 0.004); way = fract(born * 0.031) * 100.0 + own * 7.0;
	vec3 w = textureLod(noise, vec2(own * 3.7, way * 0.11), 0.0).rgb - 0.5; at += (w * 0.13 + vec3(0.0, 0.10, 0.0)) * smoothstep(0.08, 0.5, age);   // (the air takes them as they fade)
	vec3 br = cross(dat(t, i + $PLACES).xyz - dat(t, i).xyz, al); if (dot(br, br) > 1e-14) at += normalize(br) * (flat_ ? 0.0 : (fract(own * 7.0) - 0.5) * 0.070);   // (side by side over its breadth, too)
	vec3 eye = INV_VIEW_MATRIX[3].xyz; float d = distance(eye, at); float px = 2.0 * d / (abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y); float thick = 0.0052 + 0.0060 * own * own; float grow = 1.0 + 1.8 * smoothstep(0.05, 0.4, age);
	core = max(thick * grow, px * 0.7); wide = max(core * 4.5, 0.026); lit = (flat_ ? 1.0 : min(1.0, thick * grow / (px * 0.7) + 0.3) * mix(0.55, 1.0, own)) * smoothstep(1.3, 4.6, sp) * smoothstep(0.22, 0.7, d) * smoothstep(0.0, 0.03, VERTEX.y + 0.02);
	lit *= smoothstep(0.4, 2.2, d) * mix(0.04, 1.0, sqrt(clamp(1.0 - pow(dot(normalize(al + vec3(1e-6, 0.0, 0.0)), (eye - at) / max(d, 1e-4)), 2.0), 0.0, 1.0)));   // (seen end on, a whole length of it lies over one spot)
	vec3 across = cross(al, eye - at); across = dot(across, across) > 1e-14 ? normalize(across) : INV_VIEW_MATRIX[0].xyz; if (!flat_) at += across * side * wide; VERTEX = n > 1.5 && age < $GLOW ? (VIEW_MATRIX * vec4(at, 1.0)).xyz : vec3(0.0, 0.0, 2.0);
}
void fragment() {
	float g = clamp(age / $GLOW, 0.0, 1.0); vec3 c; float a;
	if (sheet > 0.5) {   // the sheet: fine streaks along the way it went, thin where it is old
		float s1 = texture(noise, vec2(side * 0.21 + own, way * 0.020), 1.0).r; float s2 = texture(noise, vec2(side * 0.47 - own, way * 0.043)).b; float s = smoothstep(0.22, 0.78, s1 * 0.55 + s2 * 0.45);
		a = lit * smoothstep(1.0, 0.86, abs(side)) * (0.30 + 0.95 * s) * mix(0.58, 0.26, smoothstep(0.0, 0.34, g)) * (1.0 - smoothstep(0.40, 1.0, g)); c = mix(vec3(0.98, 0.62, 0.30), vec3(0.42, 0.385, 0.34), smoothstep(0.06, 0.38, g));
	} else {
		float x = abs(side) * wide; float in_ = exp(-x * x / (core * core) * 1.1); float out_ = exp(-x / (wide * 0.30)) * (1.0 - side * side); float n = texture(noise, vec2(way * 0.55, own * 5.0)).r;
		vec3 hot = mix(vec3(1.0, 0.93, 0.70), vec3(1.0, 0.74, 0.40), smoothstep(0.03, 0.20, g)); hot = mix(hot, vec3(0.47, 0.43, 0.375), smoothstep(0.20, 0.52, g)); vec3 warm = mix(vec3(1.0, 0.50, 0.15), vec3(0.42, 0.36, 0.29), smoothstep(0.12, 0.45, g)); c = mix(warm, hot, in_);
		a = 1.25 * (in_ * 0.96 + out_ * 0.55 * (1.0 - in_)) * lit * pow(1.0 - g, 1.25) * mix(1.0, smoothstep(0.25, 0.75, n) * 1.3, smoothstep(0.10, 0.6, g));   // (laid on a quarter thicker since the walls behind them are softer, 1.121.0: as bright as they were)
	}
	a = clamp(a, 0.0, 1.0); if (a < 0.004) discard;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	ALBEDO = albedo_of(c); ALPHA = a;
#else
	vec4 s = shown(sh_show(c), a, SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX); ALBEDO = s.rgb; ALPHA = s.a;
#endif
}
"""
