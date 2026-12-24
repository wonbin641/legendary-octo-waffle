class_name FarScope
extends RefCounted
## The elf's gift to the 주인공 (1.101.0, Law.REWARD; the owner's, C-ㄷ-1: "무한사거리와무한줌을가진 조준경. 마우스휠로
## 확대가능"): 천리안 조준경. It sits on one gun of yours for good (Law.mount; Custom.weapon says "far" of that gun) and does its
## work while you look through it (the aim held, the gun up at the eye); from the hip the gun is as it was.
##   the reach has no end   a shot goes on till it meets something (REACH: past every stage's farthest corner) and strikes there
##                          as hard as near by, with no fall-off; a shell flies straight to what is under the cross, a rocket
##                          locks on however far off (Guns.fire, Guns.rocket_lock)
##   the zoom has no end    the wheel turns it up from ×1, the bare eye, as far as you like. Past MOST a picture is nothing but
##                          the trembling of its own numbers (Godot keeps a place 100 m out to about 0.00001 m and a direction
##                          to a ten-millionth: some dots of the screen, there), so that is where the scale's ∞ is
## The rest follows from the zoom: your hand is steadied as much as the picture grows (the mouse, the kick, the spread, the
## step's bob: on the screen they stay what they are at ×1), the haze thins (World.thin_air), whoever is in the lens is drawn
## as finely as if they stood that much nearer (Enemies.glass), and the lamps and the moon's shadows are those of the place
## looked at (focus)

const REACH := 2000.0
const LEAST := 1.0; const MOST := 100000.0
const START := 4.0           # a first look's zoom, and the middle button's
const FRESH := 16.0          # the zoom a look was left at is kept for the next one, but no more of it than this (taken up again at ×5,000 a look finds nothing)
const OPEN := 0.6            # how far up the gun is when you see through it (as the other scopes': Guns.scoped)
const NOTCH := 1.25          # what a notch of the wheel does; turned on quickly each does more, up to QUICK
const QUICK := 2.0
const FAR := 1000.0          # how far the camera draws through it (World.FAR else)
const NEAR := 1.5            # its nearest, where nothing is closer (0.05 else): the depth picture's steps far off so much finer
const LEAST_SIZE := 1.2e-5   # Godot takes no smaller lens than 1e-5 m across at its near end

var want := START            # the zoom asked for
var now := START             # ...eased to
var zoom := 1.0              # what is seen now: from the bare eye up to `now` as the gun comes up to the eye
var on := false              # looked through
var far_m := INF             # how far off what is under the cross is (INF: nothing, the sky)
var at := Vector3.ZERO       # that place
var slide := 0.0             # the keys, a pad's shoulders, a finger on ＋ or －: in (1) or out (-1) for as long as it is held
var bump := 0.0              # the scale's end met: its pointer knocks against it (1 to 0)
var used := false            # turned once: how to is not said any more
var age := 0.0               # how long this look has lasted
var _fresh := true; var _dir := 0.0; var _run := 0.0; var _since := 9.0; var _held := 0.0; var _foc := 0.0; var _tick_at := START

## the guns it can be set on: any of your own (the toys of stage 5 and the peoples' weapons are not)
static func fits(gun: String) -> bool: return Weapons.ORDER.has(gun) or Weapons.PRIZE.has(gun)

# ---------------- the zoom ----------------
## the wheel turned by so many notches (a part of one from a fine wheel or a touch pad), up is in
func turn(n: float) -> void:
	if n == 0.0: return
	var d := signf(n)
	_run = minf(_run + absf(n), 8.0) if d == _dir and _since < 0.16 else 0.0
	_dir = d; _since = 0.0; ask(want * pow(lerpf(NOTCH, QUICK, _run / 8.0), n))
## the wheel pressed: back to where a first look begins
func back() -> void: ask(START)
func ask(z: float) -> void:
	var v := clampf(z, LEAST, MOST)
	if not used: used = true; _told = 1.6
	if v != z and v == want and bump <= 0.0: bump = 1.0; Snd.toy("lens_end", 0.8)
	want = v
	var step := log(want / _tick_at) / log(NOTCH)   # (a tick each notch's worth, higher the farther in)
	if absf(step) >= 0.95: _tick_at = want; Snd.toy("lens_tick", 0.55, null, 0.85 + 0.13 * log(want) / log(10.0))
## the zoom as it is read: ×1.0, ×12, ×4,500, and ∞ at the end
static func say(z: float) -> String:
	if z >= MOST * 0.995: return "×∞"
	return "×%.1f" % z if z < 9.95 else "×" + Store.won(roundi(z)).trim_suffix("원")
## ...and where on its scale: 0 at ×1, 1 at ∞, each ten times as far again as the last
static func mark(z: float) -> float: return clampf(log(maxf(z, 1.0)) / log(MOST), 0.0, 1.0)

# ---------------- the look ----------------
## a step of the fight (Guns.update's last): the gun up at the eye or not, the zoom eased, the camera's lens, and all that
## follows from it
func step(dt: float, g: Guns) -> void:
	_since += dt; bump = maxf(0.0, bump - dt * 3.5); _told = maxf(0.0, _told - dt)
	if not g.far() or g.ads <= OPEN or g.cam == null:
		if on: shut(g)
		if not g.ads_held: _fresh = true   # (a reload or a jab in the middle of a look, the button held on: the look goes on where it was)
		slide = 0.0; return
	if not on:
		on = true; age = 0.0; _foc = 0.0
		if _fresh: want = minf(want, FRESH); _tick_at = want; _fresh = false
		now = want
	age += dt
	_held = _held + dt if slide != 0.0 else 0.0
	if _held > 0.25: ask(want * exp(slide * dt * lerpf(1.3, 4.5, clampf(_held / 1.8, 0.0, 1.0))))   # (slowly at first, faster the longer it is held; before that the press itself was a notch: turn)
	now = exp(lerpf(log(now), log(want), 1.0 - exp(-dt * 14.0)))
	if absf(now / want - 1.0) < 0.002: now = want
	zoom = pow(now, smoothstep(OPEN, 1.0, g.ads))
	_aim(dt, g)

func _aim(dt: float, g: Guns) -> void:
	var cam := g.cam; var o := cam.global_position; var b := cam.global_basis; var f := -b.z
	var t := Phys.rh_t if Phys.raycast_static(o, f, REACH) else REACH
	t = g.enemies.sight(o, f, t) if g.enemies != null else t
	at = o + f * t; far_m = t if t < REACH - 1.0 else INF
	var h := tan(deg_to_rad(g.base_fov) * 0.5)   # half the bare view's height, a metre off
	var near := _clear(o, b, h * 0.9 / zoom, g) if zoom > 2.0 else bare(g)
	zoom = minf(zoom, near * 2.0 * h / LEAST_SIZE)   # (with something right before the eye: never so near a lens that it is looked through)
	set_lens(cam, h / zoom, near)
	_foc = lerpf(_foc, minf(t, 300.0), 1.0 - exp(-dt * 10.0))
	g.player.steady = 1.0 / zoom; g.player.sens_mul = 1.0 / zoom
	if g.fx != null: g.fx.glass = zoom
	if g.enemies != null: g.enemies.glass = zoom; g.enemies.glass_o = o; g.enemies.glass_f = f; g.enemies.glass_half = h / zoom
	if g.world != null: g.world.thin_air(pow(zoom, -0.7), _foc)

## how near the lens may begin to draw: half way to the nearest thing in it, and to any body close by
func _clear(o: Vector3, b: Basis, half: float, g: Guns) -> float:
	var n := NEAR
	for i in 9:
		var a := TAU * i / 8.0; var d := -b.z if i == 8 else (-b.z + b.x * cos(a) * half + b.y * sin(a) * half).normalized()
		if Phys.raycast_static(o, d, NEAR * 2.0, true): n = minf(n, Phys.rh_t * 0.5)
	for e in (g.enemies.list if g.enemies != null else []):
		var d: float = (e.pos as Vector3).distance_to(o)
		if d < 8.0: n = minf(n, (d - e.R - e.H * 0.5) * 0.5)
	return maxf(n, bare(g))
## where the bare eye's picture begins (nearer, small: View3.near_for)
static func bare(g: Guns) -> float: return View3.near_for(g.player.size) if g.player != null else View3.NEAR

## let go of: the camera's own lens again, the air, the enemies and your hand as they are to the bare eye
func shut(g: Guns) -> void:
	on = false; zoom = 1.0; slide = 0.0; far_m = INF
	if g.cam != null: plain(g.cam, bare(g))
	if g.player != null: g.player.steady = 1.0
	if g.fx != null: g.fx.glass = 1.0
	if g.enemies != null: g.enemies.glass = 1.0
	if g.world != null: g.world.thin_air(1.0)

## where the lamps and the moon's shadows are looked after (World.update_world): about you, or, looking through it, about the
## place looked at
func focus(you: Vector3, cam: Camera3D) -> Vector3:
	if not on or cam == null: return you
	return you.lerp(cam.global_position - cam.global_basis.z * _foc, smoothstep(1.5, 4.0, zoom))

## how thick a tracer is drawn for a shot d metres long, of what it is to the bare eye: a few dots of the lens half way there
func thin(d: float) -> float: return 1.0 if not on else clampf(0.0042 * 0.7536 / zoom * d * 0.5 / 0.024, 0.0001, 1.0)

# ---------------- the camera ----------------
## the camera's lens, half the picture's height a metre off: as an angle while it is one of a degree or more (all Godot takes),
## finer as the size of the lens itself. Its fov is left at what others may read of it
static func set_lens(cam: Camera3D, half: float, near: float) -> void:
	var deg := rad_to_deg(atan(half)) * 2.0
	if deg >= 1.1:
		cam.projection = Camera3D.PROJECTION_PERSPECTIVE; cam.near = near; cam.far = FAR; cam.fov = deg
	else: cam.fov = 1.1; cam.set_frustum(maxf(half * near * 2.0, LEAST_SIZE), Vector2.ZERO, near, FAR)
static func plain(cam: Camera3D, near := View3.NEAR) -> void:
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE; cam.near = near; cam.far = World.FAR
## a camera's lens given to another that looks as it does (the picture's, the occlusion's, the one behind you)
static func copy(from: Camera3D, to: Camera3D) -> void:
	if from.projection == Camera3D.PROJECTION_FRUSTUM: to.fov = from.fov; to.set_frustum(from.size, from.frustum_offset, from.near, from.far)
	else: to.projection = from.projection; to.fov = from.fov; to.near = from.near; to.far = from.far
## the way the camera looks, worked out in full (a Vector3 keeps an angle to 0.0000002 only: at ×10,000 two dots of the
## screen): turned about y, then x, then z, as its rotation is
static func turned(p: float, y: float, r: float) -> Basis:
	var cy := cos(y); var sy := sin(y); var cp := cos(p); var sp := sin(p); var cr := cos(r); var sr := sin(r)
	return Basis(Vector3(cy * cr + sy * sp * sr, cp * sr, -sy * cr + cy * sp * sr), Vector3(-cy * sr + sy * sp * cr, cp * cr, sy * sr + cy * sp * cr), Vector3(sy * cp, -sp, cy * cp))

# ---------------- what is seen of the scope (Hud._scope_and_cross) ----------------
const SILVER := Color("cfdcdc"); const EMERALD := Color("46e6ae"); const DEEP := Color("06120e")
const SCALE_A := 0.74   # its scale's half on the lens's right, in radians: ×1 low, ∞ high
const MARKS := ["1", "10", "100", "1천", "1만", "∞"]
var _vine_for := Vector3.ZERO; var _vines: Array = []; var _leaves := PackedVector2Array()

## the elf's glass at your eye: the dark round it with a green gleam where its tube begins, the silver ring with vines about it
## and an emerald in each quarter, the hair cross in the aim's colour; on its right the zoom's scale, each mark ten times the
## last and ∞ at its end, with its pointer; low in the glass how far off what you look at is, and the zoom
func draw(ci, hud, s: Vector2, c: Vector2, r: float, aim: Color) -> void:
	var u := r / 300.0   # (made for a computer's 720 lines; smaller on a phone, all but the words)
	var fb: Font = hud.m.f_bold; var fm: Font = hud.m.f_mono
	ci.draw_arc(c, r * RIM - 1.0 + s.length(), 0, TAU, 128, Color.BLACK, s.length() * 2.0)
	ci.draw_texture_rect(_shade(), Rect2(c - Vector2.ONE * r * RIM, Vector2.ONE * r * RIM * 2.0), false)   # the glass darkening to its edge; its tube, a gleam sinking into the dark
	_weave(c, r, u)
	for p: PackedVector2Array in _vines: ci.draw_polyline(p, Color(SILVER, 0.5), maxf(1.0, 1.7 * u))
	ci.draw_multiline(_leaves, Color(SILVER, 0.5), maxf(1.0, 3.2 * u))
	ci.draw_arc(c, r + 1.0 * u, 0, TAU, 160, DEEP, 9.0 * u); ci.draw_arc(c, r + 1.5 * u, 0, TAU, 160, Color("7d8f8f"), 5.0 * u)   # the ring...
	ci.draw_arc(c, r + 2.2 * u, -PI * 0.92, -PI * 0.3, 60, Color("f4fbfa"), 2.4 * u); ci.draw_arc(c, r + 1.2 * u, PI * 0.16, PI * 0.5, 40, Color("b9c9c9"), 1.8 * u)   # ...lit from above, a gleam below
	for i in 4:   # an emerald in each quarter
		var q := c + Vector2.from_angle(i * PI / 2.0) * (r + 2.0 * u)
		ci.draw_circle(q, 12.0 * u, DEEP); ci.draw_circle(q, 10.4 * u, Color(SILVER, 0.95)); ci.draw_circle(q, 7.8 * u, Color("0c6b4c")); ci.draw_circle(q, 6.2 * u, EMERALD.darkened(0.12)); ci.draw_circle(q + Vector2(-2.0, -2.4) * u, 2.2 * u, Color(1, 1, 1, 0.85))
	# the cross: fine from the ring in to a gap about the middle, thicker without; a tick at each tenth
	var gap := maxf(9.0, 15.0 * u)
	for i in 4:
		var d := Vector2.from_angle(i * PI / 2.0); var n := Vector2(-d.y, d.x)
		ci.draw_line(c + d * gap, c + d * r * 0.95, Color(0, 0, 0, 0.4), 3.0); ci.draw_line(c + d * r * 0.66, c + d * r * 0.95, Color(aim, 0.95), 2.4); ci.draw_line(c + d * gap, c + d * r * 0.66, Color(aim, 0.95), 1.0)
		for j in range(1, 6): var w := (7.0 if j == 5 else 4.0) * maxf(u, 0.7); ci.draw_line(c + d * r * 0.11 * j + d * gap * 0.3 - n * w, c + d * r * 0.11 * j + d * gap * 0.3 + n * w, Color(aim, 0.8), 1.0)
	ci.draw_arc(c, maxf(4.0, 5.5 * u), 0, TAU, 24, Color(0, 0, 0, 0.4), 2.6); ci.draw_arc(c, maxf(4.0, 5.5 * u), 0, TAU, 24, Color(aim, 0.95), 1.1); ci.draw_circle(c, 1.2, aim)
	# the zoom's scale and its pointer
	var rs := r - 24.0 * maxf(u, 0.72); var arc := func(k: float) -> float: return SCALE_A * (1.0 - 2.0 * k)
	var k0 := mark(now) + sin(bump * PI) * 0.018 * (1.0 if now > 100.0 else -1.0)
	ci.draw_arc(c, rs - 15.0, -SCALE_A - 0.07, SCALE_A + 0.07, 48, Color(DEEP, 0.42), 46.0)   # (on a dark band: it is read over snow as over the night)
	ci.draw_arc(c, rs, -SCALE_A, SCALE_A, 48, Color(SILVER, 0.75), 1.4)
	if k0 > 0.002: ci.draw_arc(c, rs, arc.call(k0), SCALE_A, 48, EMERALD, 2.6)
	for i in MARKS.size():
		var v := Vector2.from_angle(arc.call(i / 5.0)); ci.draw_line(c + v * (rs - 7.0), c + v * (rs + 5.0), Color(SILVER, 0.95), 1.6)
		var wd: float = fm.get_string_size(MARKS[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x; var lp := c + v * (rs - 11.0)
		hud._t(ci, fm, MARKS[i], lp.x - wd, lp.y - 7.0, 11, Color(SILVER, 0.95))
		if i < 5:
			for m: float in [2.0, 5.0]: var v2 := Vector2.from_angle(arc.call((i + log(m) / log(10.0)) / 5.0)); ci.draw_line(c + v2 * (rs - 3.0), c + v2 * (rs + 2.0), Color(SILVER, 0.6), 1.0)
	var pv := Vector2.from_angle(arc.call(k0)); var pn := Vector2(-pv.y, pv.x); var pc := c + pv * (rs + 1.0); var ph := maxf(6.5, 8.0 * u)
	ci.draw_colored_polygon(PackedVector2Array([pc - pv * (ph + 2.0), pc + pn * (ph * 0.7 + 1.6), pc + pv * (ph + 2.0), pc - pn * (ph * 0.7 + 1.6)]), DEEP)
	ci.draw_colored_polygon(PackedVector2Array([pc - pv * ph, pc + pn * ph * 0.7, pc + pv * ph, pc - pn * ph * 0.7]), EMERALD if bump <= 0.0 else Color("ffffff").lerp(EMERALD, 1.0 - bump))
	# how far off, how near it is brought
	var y := c.y + r * 0.62; var fs := 17 if r > 200.0 else 14; var pw := maxf(r * 0.34, 66.0)
	for d: float in [-1.0, 1.0]: ci.draw_style_box(_plate(), Rect2(c.x + d * r * 0.3 - pw * 0.5, y - 4.0, pw, fs + 25.0))
	hud._t(ci, fb, "%d m" % roundi(far_m) if is_finite(far_m) else "—", c.x - r * 0.3, y, fs, SILVER, "center"); hud._t(ci, fb, say(now), c.x + r * 0.3, y, fs, EMERALD.lightened(0.25), "center")
	hud._t(ci, fm, "거리", c.x - r * 0.3, y + fs + 4.0, 11, Color(SILVER, 0.75), "center"); hud._t(ci, fm, "배율", c.x + r * 0.3, y + fs + 4.0, 11, Color(SILVER, 0.75), "center")
	if not used or _told > 0.0:   # (how to, until it has been turned once)
		var how := "휠을 돌리면 확대·축소"
		if hud.m.look_mode == "touch": how = "+ - 버튼으로 확대·축소"
		elif hud.m.get("pad_on") == true: how = "R1로 확대 · L1로 축소" if hud.m.pad_ps else "RB로 확대 · LB로 축소"
		hud._t(ci, fb, how, c.x, c.y - r * 0.62, 13, Color(EMERALD.lightened(0.4), 1.0 if not used else clampf(_told, 0.0, 1.0)), "center")
var _told := 0.0   # (...and for a moment after)

const RIM := 1.24   # how far out the tube's gleam goes, of the lens
static var _shade_t: GradientTexture2D
static func _shade() -> GradientTexture2D:
	if _shade_t != null: return _shade_t
	var g := Gradient.new(); g.offsets = PackedFloat32Array([0.0, 0.84 / RIM, 0.93 / RIM, 0.995 / RIM, 1.005 / RIM, 1.09 / RIM, 1.0])
	g.colors = PackedColorArray([Color(0.02, 0.1, 0.08, 0.0), Color(0.02, 0.1, 0.08, 0.0), Color(0.02, 0.1, 0.08, 0.16), Color(0.02, 0.08, 0.06, 0.62), Color("0c3a2d"), Color("05150f"), Color.BLACK])
	_shade_t = GradientTexture2D.new(); _shade_t.gradient = g; _shade_t.width = 512; _shade_t.height = 512
	_shade_t.fill = GradientTexture2D.FILL_RADIAL; _shade_t.fill_from = Vector2(0.5, 0.5); _shade_t.fill_to = Vector2(1.0, 0.5); return _shade_t
static var _plate_b: StyleBoxFlat
static func _plate() -> StyleBoxFlat:
	if _plate_b != null: return _plate_b
	_plate_b = StyleBoxFlat.new(); _plate_b.bg_color = Color(DEEP, 0.55); _plate_b.border_color = Color(SILVER, 0.28); _plate_b.set_border_width_all(1); _plate_b.set_corner_radius_all(9); return _plate_b

## the vines about the ring, two winding round each other, a leaf at each of their turns: worked out once for a size of lens
func _weave(c: Vector2, r: float, u: float) -> void:
	if _vine_for == Vector3(c.x, c.y, r): return
	_vine_for = Vector3(c.x, c.y, r); _vines = []; _leaves = PackedVector2Array()
	for side: float in [1.0, -1.0]:
		var p := PackedVector2Array()
		for i in 289: var a := TAU * i / 288.0; p.push_back(c + Vector2.from_angle(a) * (r + (27.0 + side * 6.5 * sin(a * 18.0)) * u))
		_vines.push_back(p)
	for i in 36:
		var a := TAU * (i + 0.5) / 36.0; var o := 1.0 if i % 2 == 0 else -1.0; var q := c + Vector2.from_angle(a) * (r + (27.0 + o * 6.5) * u)
		_leaves.push_back(q); _leaves.push_back(q + Vector2.from_angle(a + o * 0.9) * o * 8.0 * u)
