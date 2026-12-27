class_name KsSpintop
extends KsBase
## 배틀 팽이 (1.90.0, the owner's guide §6.5). A battle top 1.6 m across and 1.2 m high: a pointed steel tip in a dark
## ribbed base, a heavy milled steel disc (b8c2cc) with a gold gear under it, a see-through teal attack ring with three raked
## wings, and on top a bit chip in a chrome bezel with its sticker: a mustard star outlined red on navy. Spinning, it is a
## blur: its rings smeared round in a film over it (and its star a ring), a rainbow tail as it dashes, and one whine (the
## nearest top's) rising with its spin.
## Its rule: its spin is its shield. S (0..100) starts full and runs down 1.2 a second once it fights; at 35 or more a shot on
## its ring glances off (x0.15 and a spark straight off the ring's face: no chance in it, and it never hurts you); from above
## (the shot's way y < -0.5) the sticker takes x2. Below 35 it wobbles (it precesses) and takes x1.6 anywhere, and near the
## stadium it goes to the bowl (a hop over the rim) to spin up: S +12 a second. It dashes on a downbeat after a gold line
## scratched on the floor for 0.75 bar: 9 m/s, glancing off walls and furniture and bending a little (30, thrown 5 m/s).
## Two tops meeting both lose 10 and fly apart in sparks. S at 0: it is spun out (a kill, as a shot's): it lies down humming
## higher and faster (Euler's disk) and stops dead, its steel whole; only its teal ring rolls off on its edge.

const S_MAX := 100.0
const S_DECAY := 1.2                    # a second, once it is in the fight
const S_HIT := 0.06                     # S lost for each point of damage it takes
const S_WET := 8.0                      # ...and this more for a water hit
const S_GUARD := 35.0                   # at or above: a shot on its ring glances off
const S_FUEL := 12.0                    # a second, spinning in the stadium's bowl...
const S_FULL := 95.0                    # ...till this
const GUARD_MULT := 0.15; const WOBBLE_MULT := 1.6; const FROM_ABOVE := -0.5
const DASH := 9.0                       # m/s
const DASH_HIT := 30.0; const DASH_KB := 5.0
const DASH_LEN := 22.0                  # how far one dash runs, its glances off things included
const DASH_BEND := 0.22                 # rad/s: a dash bends a little (each top its own way)
const CLASH := 10.0                     # S both lose when two tops meet
const CLASH_GAP := 0.6
const ORBIT := 3.4                      # m/s round you between its dashes...
const ORBIT_R := Vector2(7.0, 12.0)     # ...this far off (each top its own)
const STADIUM := Vector3(-30.0, 0.0, -34.0)   # (ToyLiving.STADIUM, its radius ToyLiving.STADIUM_R)
const BOWL_R := 5.5
const FUEL_REACH := 18.0                # it goes to spin up from this near the bowl's edge
const HOP := 4.6                        # m/s up: over the bowl's rim (0.5 m)
const EULER_T := 1.6                    # its last hum, lying down (toy_top_euler)
const REST_TILT := 0.594                # 34 degrees: lying on its tip and its disc's rim
const PARTS := [
	{"id": "ring", "o": Vector3(0, 0.6, 0), "r": 0.85, "mult": 1.0, "weak": false},      # x0.15 and a glance while S >= S_GUARD
	{"id": "sticker", "o": Vector3(0, 1.15, 0), "r": 0.4, "mult": 2.0, "weak": true},    # only from above (d.y < -0.5)
]
const RING_Y := 0.71                    # the attack ring's middle (its mesh is made round its own middle: it rolls off)
const DARK := "232733"                  # the base's and the chip's plastic

static var _ring_m: StandardMaterial3D = null
static var _blur_sh: Shader = null

# ---------------- its shape ----------------
static func _tip(k: ArtKit) -> void:
	k.paint(KeepsakeArt.STEEL, 0.92, 0.18).lathe(PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.014, 0.004), Vector2(0.034, 0.028), Vector2(0.058, 0.085), Vector2(0.078, 0.16), Vector2(0.086, 0.215)]), 24)
## the base: a dark cone round the tip, six ribs down it, a gold gear on top
static func _base(k: ArtKit) -> void:
	_tip(k)
	k.paint(DARK, 0.05, 0.42).lathe(PackedVector2Array([Vector2(0.075, 0.17), Vector2(0.13, 0.19), Vector2(0.21, 0.24), Vector2(0.29, 0.305), Vector2(0.35, 0.365), Vector2(0.376, 0.4), Vector2(0.379, 0.445), Vector2(0.3, 0.458)]), 36)
	var s := Vector3(0.0, 0.0, 0.0)
	for i in 6:   # (its ribs: along the cone's slope, standing off it)
		var a := TAU * (i + 0.5) / 6.0; var d := Vector3(cos(a), 0.0, sin(a))
		s = (d * 0.783 + Vector3.UP * 0.623).normalized(); var n := (d * 0.623 - Vector3.UP * 0.783).normalized()
		k.toward(d * 0.245 + Vector3.UP * 0.282 + n * 0.012, s, -n); k.rbox(Vector3(0.034, 0.03, 0.2), Vector3.ZERO, 0.01, 1); k.pop()
	k.paint(KeepsakeArt.GOLD, 0.85, 0.3)
	k.at(Vector3(0.0, 0.452, 0.0)); k.torus(0.33, 0.016, 36, 6); k.pop()
	for i in 12:   # (the gear's teeth)
		var a := TAU * i / 12.0
		k.at(Vector3(cos(a) * 0.345, 0.452, sin(a) * 0.345), Vector3(0.0, -a, 0.0)); k.rbox(Vector3(0.03, 0.026, 0.05), Vector3.ZERO, 0.006, 1); k.pop()
## the weight disc: heavy milled steel, six dark notches round its rim
static func _disc(k: ArtKit) -> void:
	k.paint(KeepsakeArt.STEEL, 0.92, 0.2).lathe(PackedVector2Array([Vector2(0.0, 0.452), Vector2(0.31, 0.452), Vector2(0.52, 0.466), Vector2(0.68, 0.492), Vector2(0.745, 0.522), Vector2(0.768, 0.56), Vector2(0.768, 0.6), Vector2(0.745, 0.632), Vector2(0.68, 0.648), Vector2(0.5, 0.652), Vector2(0.0, 0.652)]), 56)
	k.paint("59616c", 0.85, 0.34)
	for i in 6:
		var a := TAU * (i + 0.5) / 6.0
		k.at(Vector3(cos(a) * 0.762, 0.58, sin(a) * 0.762), Vector3(0.0, -a, 0.0)); k.rbox(Vector3(0.03, 0.05, 0.16), Vector3.ZERO, 0.008, 1); k.pop()
	k.paint(KeepsakeArt.STEEL, 0.95, 0.12)   # (a turned groove under it: a ring catching the light)
	k.at(Vector3(0.0, 0.47, 0.0)); k.torus(0.6, 0.008, 48, 4); k.pop()
## the attack ring round its own middle: a rounded band, and three wings out to 0.82 m, raked down at their leading edges
static func _ring(k: ArtKit) -> void:
	k.paint(KeepsakeArt.TEAL, 0.0, 0.12)
	k.lathe(PackedVector2Array([Vector2(0.44, -0.07), Vector2(0.66, -0.065), Vector2(0.725, -0.045), Vector2(0.742, -0.005), Vector2(0.73, 0.035), Vector2(0.66, 0.062), Vector2(0.5, 0.07), Vector2(0.44, 0.062), Vector2(0.44, -0.07)]), 56)
	for i in 3:
		var a0 := TAU * i / 3.0
		k.ring_sector(0.0, 0.0, 0.6, 0.82, a0, a0 + 0.78, -0.055, 0.03, 10, true, true)
		_rake(k, 0.6, 0.82, a0 + 0.78, a0 + 1.02, -0.055, 0.03, -0.05, 5)
## a wing's leading edge: its top falling from y0 to y1 round from b0 to b1 (its sides, its underside)
static func _rake(k: ArtKit, r0: float, r1: float, b0: float, b1: float, yb: float, y0: float, y1: float, n: int) -> void:
	for j in n:
		var u0 := float(j) / n; var u1 := float(j + 1) / n
		var c0 := lerpf(b0, b1, u0); var c1 := lerpf(b0, b1, u1); var t0 := lerpf(y0, y1, u0); var t1 := lerpf(y0, y1, u1)
		var d0 := Vector3(cos(c0), 0.0, sin(c0)); var d1 := Vector3(cos(c1), 0.0, sin(c1))
		var A := d0 * r0 + Vector3(0.0, t0, 0.0); var B := d0 * r1 + Vector3(0.0, t0, 0.0); var C := d1 * r1 + Vector3(0.0, t1, 0.0); var D := d1 * r0 + Vector3(0.0, t1, 0.0)
		var nt := (B - A).cross(D - A).normalized()
		if nt.y < 0.0: nt = -nt
		k.quad(A, B, C, D, nt)
		var no := ((d0 + d1) * 0.5).normalized()
		k.quad(d0 * r1 + Vector3(0.0, yb, 0.0), d1 * r1 + Vector3(0.0, yb, 0.0), C, B, no)
		k.quad(d0 * r0 + Vector3(0.0, yb, 0.0), d1 * r0 + Vector3(0.0, yb, 0.0), D, A, -no)
		k.quad(d0 * r0 + Vector3(0.0, yb, 0.0), d0 * r1 + Vector3(0.0, yb, 0.0), d1 * r1 + Vector3(0.0, yb, 0.0), d1 * r0 + Vector3(0.0, yb, 0.0), Vector3.DOWN)
## a five-pointed star, its first point along +y
static func _star(ro: float, ri: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in 10:
		var a := PI * 0.5 + PI * i / 5.0; var r := ro if i % 2 == 0 else ri
		out.push_back(Vector2(cos(a), sin(a)) * r)
	return out
## the bit chip: a dark housing with four grips, a chrome bezel, the sticker (navy, a white line round it, a mustard star
## outlined red)
static func _chip(k: ArtKit) -> void:
	k.paint(DARK, 0.05, 0.38).lathe(PackedVector2Array([Vector2(0.0, 0.772), Vector2(0.43, 0.772), Vector2(0.452, 0.79), Vector2(0.44, 0.83), Vector2(0.39, 0.88), Vector2(0.345, 0.96), Vector2(0.338, 1.05), Vector2(0.352, 1.09), Vector2(0.0, 1.09)]), 44)
	for i in 4:
		var a := TAU * i / 4.0 + PI * 0.25
		k.ring_sector(0.0, 0.0, 0.33, 0.398, a - 0.16, a + 0.16, 0.86, 0.95, 4)
	k.paint(KeepsakeArt.STEEL, 0.96, 0.12); k.at(Vector3(0.0, 1.1, 0.0)); k.torus(0.33, 0.026, 44, 8); k.pop()
	k.paint(KeepsakeArt.NAVY, 0.1, 0.32); k.at(Vector3(0.0, 1.09, 0.0)); k.cyl(0.31, 0.31, 0.085, 44); k.pop()
	k.paint(KeepsakeArt.WHITE, 0.0, 0.4); k.at(Vector3(0.0, 1.176, 0.0)); k.torus(0.283, 0.007, 44, 4); k.pop()
	k.paint(KeepsakeArt.RED, 0.1, 0.35); k.at(Vector3(0.0, 1.179, 0.0), Vector3(-PI * 0.5, 0.0, 0.0)); k.extrude(_star(0.272, 0.124), 0.01, 0.0, 1); k.pop()
	k.paint(KeepsakeArt.MUSTARD, 0.25, 0.3); k.at(Vector3(0.0, 1.184, 0.0), Vector3(-PI * 0.5, 0.0, 0.0)); k.extrude(_star(0.245, 0.108), 0.016, 0.004, 1); k.pop()

## the attack ring's own: see-through teal, glossy
static func ring_mat() -> StandardMaterial3D:
	if _ring_m == null:
		var m := StandardMaterial3D.new(); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color = Color(Color(KeepsakeArt.TEAL), 0.62); m.roughness = 0.1; m.metallic_specular = 0.75
		m.rim_enabled = true; m.rim = 0.35; m.rim_tint = 0.4
		_ring_m = m
	return _ring_m

## its blur: a film over its rings (and one over its star) smearing them round as fast as it spins; it fades as it slows
const BLUR := """shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
uniform float spin = 1.0;            // 0..1 (S over its full)
uniform float inner = 0.0;           // 1: the star's smear (navy and mustard); 0: the disc's and the ring's (steel and teal)
uniform float phase = 0.0;
uniform vec3 c_a : source_color = vec3(0.72, 0.76, 0.8);
uniform vec3 c_b : source_color = vec3(0.15, 0.78, 0.75);
void fragment() {
	vec2 p = UV * 2.0 - 1.0; float r = length(p);
	if (r > 1.0) discard;
	float a = atan(p.y, p.x);
	float streak = 0.8 + 0.2 * sin(a * 3.0 - phase + r * 7.0);
	vec3 col; float al;
	if (inner > 0.5) {
		float star = smoothstep(0.32, 0.5, r) * (1.0 - smoothstep(0.82, 0.98, r));
		col = mix(c_a, c_b, 0.62 * (1.0 - smoothstep(0.3, 0.48, r)) + 0.38 * star);
		al = 0.6 * (1.0 - smoothstep(0.9, 1.0, r));
	} else {
		float t = smoothstep(0.7, 0.76, r);
		col = mix(c_a, c_b, t);
		al = mix(0.22, 0.48, t) * smoothstep(0.5, 0.58, r) * (1.0 - smoothstep(0.92, 1.0, r));
	}
	ALBEDO = col * streak; ALPHA = al * spin;
	METALLIC = inner > 0.5 ? 0.1 : 0.5; ROUGHNESS = 0.22;
}
"""
static func _blur_mat(inner: bool) -> ShaderMaterial:
	if _blur_sh == null: _blur_sh = Shader.new(); _blur_sh.code = BLUR
	var m := ShaderMaterial.new(); m.shader = _blur_sh
	m.set_shader_parameter("inner", 1.0 if inner else 0.0)
	m.set_shader_parameter("c_a", Color(KeepsakeArt.NAVY) if inner else Color(KeepsakeArt.STEEL))
	m.set_shader_parameter("c_b", Color(KeepsakeArt.MUSTARD) if inner else Color(KeepsakeArt.TEAL))
	return m
static func _blur(parent: Node3D, m: ShaderMaterial, y: float, r: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); mi.mesh = LivingFx._quad(); mi.material_override = m
	mi.transform = Transform3D(Basis.from_scale(Vector3(r, 1.0, r)), Vector3(0.0, y, 0.0)); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi); return mi

## its joints: its lean (from its tip: its wobble, its dash) and its spin under it; its parts on the spin, its blur films on
## the lean (their shine stays where the light is)
static func rig(_t: ToyFoes, e: Enemies.Foe, _opts: Dictionary) -> void:
	var k := e.k
	e.parts = PARTS.duplicate(true)
	e.eye_h = 0.9; e.muzzle = Vector3(0.0, 0.6, 0.8)
	var root := KeepsakeArt.joint(e.g, Vector3.ZERO); k.root = root
	var sp := KeepsakeArt.joint(root, Vector3.ZERO); k.spinner = sp
	KeepsakeArt.part(e, sp, "top_base", func(a: ArtKit) -> void: _base(a))
	KeepsakeArt.part(e, sp, "top_disc", func(a: ArtKit) -> void: _disc(a))
	KeepsakeArt.part(e, sp, "top_chip", func(a: ArtKit) -> void: _chip(a))
	var at := Transform3D(Basis.IDENTITY, Vector3(0.0, RING_Y, 0.0))
	k.ring = KeepsakeArt.part(e, sp, "top_ring", func(a: ArtKit) -> void: _ring(a), at, false, ring_mat())
	var fr := KeepsakeArt.part(e, sp, "top_ring", func(a: ArtKit) -> void: _ring(a), at)   # (the far mesh's ring: solid teal)
	fr.visible = false; fr.set_meta("far_only", true); k.ring_far = fr
	k.bm_o = _blur_mat(false); k.bm_i = _blur_mat(true)
	k.blur_o = _blur(root, k.bm_o, 0.795, 0.84); k.blur_i = _blur(root, k.bm_i, 1.198, 0.3)
	var id := int(k.get("id", 0))
	k.spin = S_MAX; k.ang = float(id) * 1.7; k.prec = float(id) * 2.3; k.wob = 0.025; k.lean = Vector2.ZERO; k.rev = 0.0
	k.orb_r = ORBIT_R.x + fmod(float(id) * 2.39, ORBIT_R.y - ORBIT_R.x); k.orb_dir = 1.0; k.flip_t = 0.0
	k.bend = 1.0 if id % 2 == 0 else -1.0; k.rdir = Vector3.FORWARD; k.run = 0.0; k.hit_done = false
	k.clash_t = 0.0; k.tail_t = 0.0; k.fuel_t = 0.0

static func stuff(e: Enemies.Foe, part: Dictionary) -> Array:
	var id := str(part.get("id", ""))
	if id == "sticker": return ["paper", Color(KeepsakeArt.MUSTARD)]
	if id == "ring" and float(e.k.get("spin", 0.0)) < S_GUARD: return ["lacquer", Color(KeepsakeArt.TEAL)]
	return ["tin", Color(KeepsakeArt.STEEL)]

# ---------------- what it does ----------------
static func act(t: ToyFoes, e: Enemies.Foe, dt: float, dist: float, _to: Vector2, _face_yaw: float) -> void:
	var k := e.k
	if not e.alive: return
	k.clash_t = maxf(0.0, float(k.clash_t) - dt); k.flip_t = maxf(0.0, float(k.flip_t) - dt)
	if e.alert: k.spin = float(k.spin) - S_DECAY * dt
	var s := float(k.spin); var f := clampf(s / S_MAX, 0.0, 1.0); var low := clampf((S_GUARD - s) / S_GUARD, 0.0, 1.0)
	k.ang = fmod(float(k.ang) + (0.4 + 14.0 * f + 10.0 * float(k.rev)) * dt, TAU)
	k.wob = lerpf(float(k.wob), 0.025 + 0.38 * low * low, 1.0 - exp(-3.0 * dt))
	k.prec = fmod(float(k.prec) + (2.2 + 6.0 * low) * dt, TAU)
	k.rev = 0.0
	var mv := Vector2.ZERO; var verb := str(k.verb)
	if verb == "rush": mv = _rush(t, e, dt, dist)
	elif verb == "fuel": mv = _fuel(t, e, dt)
	elif e.alert:
		var p := t.player; var q := LivingFoes.quick(e)
		var rel := Vector2(e.pos.x - p.pos.x, e.pos.z - p.pos.z); var r := rel.length()
		var radial := rel / maxf(r, 0.01); var tang := Vector2(-radial.y, radial.x) * float(k.orb_dir)
		mv = (tang * ORBIT + radial * clampf((float(k.orb_r) - r) * 0.8, -2.5, 2.5)).limit_length(ORBIT * 1.3) * q * (e.speed / DASH)
		if LivingFoes.ground(e, mv.x, mv.y, dt) and float(k.flip_t) <= 0.0: k.orb_dir = -float(k.orb_dir); k.flip_t = 1.5   # (a wall: round the other way)
		if not LivingFoes.resting(e):
			var to_bowl := Vector2(e.pos.x - STADIUM.x, e.pos.z - STADIUM.z).length()
			if s < S_GUARD and to_bowl < BOWL_R + FUEL_REACH:
				LivingFoes.cancel(e); k.verb = "fuel"; k.fuel_t = 0.0
			elif e.los and dist > 3.5 and dist < 24.0 and s >= 12.0:
				var d := Vector3(p.pos.x - e.pos.x, 0.0, p.pos.z - e.pos.z).normalized()
				k.rdir = d; k.run = 0.0; k.hit_done = false
				LivingFoes.start(e, "rush", 0, 0.75, "line", e.pos, 1.6, e.pos + d * _reach(dist))
	else:   # (not yet in the fight: it spins where it stands, drifting a little)
		var ph := float(k.get("id", 0)) * 1.3
		mv = Vector2(cos(float(k.t) * 0.6 + ph), sin(float(k.t) * 0.47 + ph)) * 0.35
		LivingFoes.ground(e, mv.x, mv.y, dt)
	# its lean: into where it goes (a little), and its wobble round and round
	var go := mv / maxf(DASH, 0.01)
	k.lean = (k.lean as Vector2).lerp(Vector2(go.x, go.y) * 0.2, 1.0 - exp(-6.0 * dt))

## the line it scratches: to you and on past you, no further than a dash goes
static func _reach(dist: float) -> float: return clampf(dist + 3.0, 6.0, 16.0)

## the dash: winding up (it revs where it stands, its tip scratching gold sparks, its line on you till the last beat), then
## straight at 9 m/s on the downbeat, glancing off what it meets, bending a little; it hits you once
static func _rush(t: ToyFoes, e: Enemies.Foe, dt: float, dist: float) -> Vector2:
	var k := e.k; var p := t.player; var R := LivingFoes.fx_rng
	if not LivingFoes.due(e):
		var left := LivingFoes.left(e)
		if left > WaltzClock.BEAT:   # (the last beat it holds its line: step aside then)
			var d := Vector3(p.pos.x - e.pos.x, 0.0, p.pos.z - e.pos.z)
			if d.length() > 0.5: k.rdir = d.normalized()
			LivingFx.tel_move(int(k.tel), e.pos, e.pos + (k.rdir as Vector3) * _reach(dist))
		k.rev = clampf(1.0 - left / (0.75 * WaltzClock.BAR), 0.0, 1.0)
		LivingFoes.ground(e, 0.0, 0.0, dt)
		k.tail_t = float(k.tail_t) + dt
		while float(k.tail_t) > 0.04:
			k.tail_t = float(k.tail_t) - 0.04
			t.brk.bit(e.pos + Vector3(0.0, 0.03, 0.0), Color(1.0, 0.78, 0.35), R.randf_range(0.2, 0.35), Vector3(R.randf_range(-2.2, 2.2), R.randf_range(1.0, 2.6), R.randf_range(-2.2, 2.2)), 0.035, 0.0, 9.0, true, 0.3)
		return Vector2.ZERO
	var q := LivingFoes.quick(e); var dir: Vector3 = k.rdir
	if float(k.vt) == 0.0: LivingFx.sfx_near("toy_top_clash", e.pos, 0.5, 0.05, 1.35)   # (it bites the floor and goes)
	k.vt = float(k.vt) + dt; k.rev = 1.0
	dir = dir.rotated(Vector3.UP, DASH_BEND * float(k.bend) * dt)
	var step := DASH * q * dt
	if Phys.raycast_static(e.pos + Vector3(0.0, 0.35, 0.0), dir, e.R + step + 0.05):   # (a wall, a leg, the bowl's rim: it glances off)
		var n := Vector3(Phys.rh_n.x, 0.0, Phys.rh_n.z)
		if n.length() > 0.1:
			n = n.normalized(); dir = (dir - 2.0 * dir.dot(n) * n).normalized()
			var at := e.pos + Vector3(0.0, 0.5, 0.0) - n * e.R
			LivingFx.sfx_near("toy_lv_hit_tin", at, 0.7, 0.08, 0.8)
			for i in 6: t.brk.bit(at, Color(1.0, 0.85, 0.5), R.randf_range(0.15, 0.3), (n * 3.0 + Vector3(R.randf_range(-2, 2), R.randf_range(0.5, 2.5), R.randf_range(-2, 2))), 0.03, 0.0, 9.0, true, 0.4)
	k.rdir = dir
	LivingFoes.ground(e, dir.x * DASH * q, dir.z * DASH * q, dt)
	k.run = float(k.run) + step
	k.tail_t = float(k.tail_t) + dt
	while float(k.tail_t) > 0.025:   # (its rainbow behind it)
		k.tail_t = float(k.tail_t) - 0.025; var a := R.randf() * TAU
		var c := Color.from_hsv(fmod(WaltzClock.game_t * 1.4 + R.randf() * 0.2, 1.0), 0.7, 1.0)
		t.brk.bit(e.pos + Vector3(cos(a) * 0.7, 0.62, sin(a) * 0.7), c, 0.45, -dir * 1.2 + Vector3(0.0, 0.25, 0.0), 0.11, 0.02, 0.0, true, 2.0)
	if not bool(k.hit_done) and LivingFoes.reaches(e.pos, e.R, 1.2):
		k.hit_done = true; LivingFoes.hit_you(e, DASH_HIT, e.pos - dir * 0.6, DASH_KB); LivingFoes.thud(e.pos, 0.12, 6.0)
		LivingFx.sfx_near("toy_top_clash", e.pos, 1.0, 0.05, 0.9)
		k.rdir = (-dir).rotated(Vector3.UP, LivingFoes.rng.randf_range(-0.5, 0.5))   # (it glances off you too: which way, from the game's numbers, L-33)
	if float(k.run) >= DASH_LEN or float(k.vt) > 3.0: LivingFoes.done(e, 1.5 + LivingFoes.rng.randf())
	return Vector2(dir.x, dir.z) * DASH

## to the stadium's bowl (over its rim with a hop) and round in it, spinning up; you on its way (on the rim) turn it back
static func _fuel(t: ToyFoes, e: Enemies.Foe, dt: float) -> Vector2:
	var k := e.k; var p := t.player
	k.fuel_t = float(k.fuel_t) + dt
	var rel := Vector2(e.pos.x - STADIUM.x, e.pos.z - STADIUM.z); var r := rel.length(); var radial := rel / maxf(r, 0.01)
	var mv := Vector2.ZERO
	if r < BOWL_R - 0.9:   # in the bowl: round it, spinning up
		k.spin = minf(S_MAX, float(k.spin) + S_FUEL * dt)
		mv = Vector2(-radial.y, radial.x) * 4.0 + radial * clampf((2.6 - r) * 1.2, -2.0, 2.0)
		LivingFoes.ground(e, mv.x, mv.y, dt)
		if float(k.spin) >= S_FULL: LivingFoes.done(e, 0.5)
		return mv
	mv = -radial * 5.0
	var me := Vector2(p.pos.x - e.pos.x, p.pos.z - e.pos.z)
	if me.length() < e.R + Player.R + 0.15 and p.pos.y < e.pos.y + 1.3 and float(k.clash_t) <= 0.0:   # (you stand in its way)
		k.clash_t = 0.8; var n := Vector3(-me.x, 0.0, -me.y).normalized(); e.vel += n * 5.0
		LivingFx.sfx_near("toy_top_clash", e.pos, 0.7, 0.1, 1.1)
		var at := e.pos + Vector3(0.0, 0.6, 0.0) - n * e.R
		for i in 6: t.brk.bit(at, Color(1.0, 0.85, 0.5), 0.25, n * 2.5 + Vector3(LivingFoes.fx_rng.randf_range(-1.5, 1.5), 1.5, LivingFoes.fx_rng.randf_range(-1.5, 1.5)), 0.03, 0.0, 9.0, true, 0.4)
	if LivingFoes.ground(e, mv.x, mv.y, dt) and r < BOWL_R + 1.4 and e.vy == 0.0:   # (at the rim: a hop over it)
		e.vy = HOP; e.pos.y += 0.02
	if float(k.fuel_t) > 12.0: LivingFoes.done(e, 2.0)   # (it could not get in)
	return mv

## the tops together each frame (LivingFoes.tick): those spun out fall (a kill, as a shot's), two meeting clash, and the
## nearest one's whine (one loop for them all: louder near, higher the faster it spins and as it revs up)
static func tops_tick(t: ToyFoes, _dt: float) -> void:
	var tops: Array = []
	for e in t.en.list:
		if e.alive and e.type == "spintop" and e.toy and e.k.has("lv"): tops.push_back(e)
	for e: Enemies.Foe in tops.duplicate():
		if float(e.k.spin) <= 0.0 and t.en.crew != null and not t.en.crew.keeps(e): e.k.spin = 0.01   # (협동: a friend's falls by his copy's word)
		if float(e.k.spin) <= 0.0: e.hp = 0.0; t.en.kill(e, false, null); tops.erase(e)
	for i in tops.size():
		var a: Enemies.Foe = tops[i]
		for j in range(i + 1, tops.size()):
			var b: Enemies.Foe = tops[j]
			var dx := b.pos.x - a.pos.x; var dz := b.pos.z - a.pos.z; var rr := a.R + b.R
			if dx * dx + dz * dz > rr * rr or absf(a.pos.y - b.pos.y) > 0.8: continue
			if float(a.k.clash_t) > 0.0 or float(b.k.clash_t) > 0.0: continue
			_clash(t, a, b, Vector2(dx, dz))
	var best := 0.0; var pitch := 1.0
	for e: Enemies.Foe in tops:
		var f := clampf(float(e.k.spin) / S_MAX, 0.0, 1.0)
		var g := clampf(1.0 - e.pos.distance_to(Snd.listener) / 24.0, 0.0, 1.0) * (0.25 + 0.75 * f)
		if g > best: best = g; pitch = 0.75 + 0.45 * f + 0.45 * float(e.k.rev)
	Snd.loop("toy_top_whine", best * 0.55, pitch)

static func _clash(t: ToyFoes, a: Enemies.Foe, b: Enemies.Foe, d: Vector2) -> void:
	var n := Vector3(d.x, 0.0, d.y); n = n.normalized() if n.length() > 0.01 else Vector3.RIGHT
	for e: Enemies.Foe in [a, b]:
		e.k.spin = float(e.k.spin) - CLASH; e.k.clash_t = CLASH_GAP
	a.vel -= n * 5.5; b.vel += n * 5.5
	if str(a.k.verb) == "rush": a.k.rdir = ((a.k.rdir as Vector3) - 2.0 * (a.k.rdir as Vector3).dot(n) * n).normalized()
	if str(b.k.verb) == "rush": b.k.rdir = ((b.k.rdir as Vector3) - 2.0 * (b.k.rdir as Vector3).dot(-n) * -n).normalized()
	var at := (a.pos + b.pos) * 0.5 + Vector3(0.0, 0.62, 0.0); var R := LivingFoes.fx_rng
	LivingFx.sfx_near("toy_top_clash", at, 1.0, 0.06)
	LivingFoes.thud(at, 0.06, 10.0)
	for i in 14:
		var v := Vector3(R.randf_range(-1, 1), R.randf_range(0.3, 1.2), R.randf_range(-1, 1)).normalized() * R.randf_range(3.0, 7.0)
		t.brk.bit(at, Color(1.0, 0.9, 0.6) if i % 3 else Color(0.6, 1.0, 0.95), R.randf_range(0.18, 0.4), v, 0.035, 0.0, 9.0, true, 0.3)

## its lean as a turn about its tip (x: to its right, y: forward; its size the angle): its top goes that way
static func _lean(L: Vector2) -> Basis:
	var ang := L.length()
	if ang < 0.0001: return Basis.IDENTITY
	return Basis(Vector3(L.y, 0.0, -L.x) / ang, ang)
static func _tilt(k: Dictionary) -> Vector2:
	var pr := float(k.prec); return Vector2(cos(pr), sin(pr)) * float(k.wob) + (k.lean as Vector2)

static func pose(_t: ToyFoes, e: Enemies.Foe, _dt: float) -> void:
	var k := e.k
	(k.root as Node3D).transform = Transform3D(_lean(_tilt(k)), Vector3.ZERO)
	(k.spinner as Node3D).rotation = Vector3(0.0, float(k.ang), 0.0)
	var f := smoothstep(20.0, 80.0, float(k.spin))
	for m: ShaderMaterial in [k.bm_o, k.bm_i]: m.set_shader_parameter("spin", f); m.set_shader_parameter("phase", float(k.ang))
	(k.blur_o as Node3D).visible = f > 0.01; (k.blur_i as Node3D).visible = f > 0.01

# ---------------- hit ----------------
## its spin is its shield: on its ring (or its sticker seen from the side) a shot glances off while it spins at S_GUARD or
## more; from above the sticker takes x2; below S_GUARD anything takes x1.6. Each point taken costs it spin (the water gun
## more); the ruler bats it away
static func took(t: ToyFoes, e: Enemies.Foe, dmg: float, at: Vector3, dir: Vector3, weak: bool, part: Dictionary, cause: String) -> float:
	var k := e.k; var s := float(k.spin); var id := str(part.get("id", ""))
	var raw := dmg / float(part.get("mult", 1.0)) if weak else dmg
	var out := dmg
	if id == "sticker" and dir.normalized().y >= FROM_ABOVE: id = "ring"   # (not from above: its ring's edge took it)
	if id == "ring":
		if s >= S_GUARD: out = raw * GUARD_MULT; _glance(t, e, at, dir)
		else: out = raw * WOBBLE_MULT
	elif id == "sticker": out = maxf(dmg, raw * WOBBLE_MULT) if s < S_GUARD else dmg
	elif s < S_GUARD: out = dmg * WOBBLE_MULT
	k.spin = s - S_HIT * out - (S_WET if cause == "shotgun" else 0.0)
	if cause == "ruler":
		var h := Vector3(dir.x, 0.0, dir.z)
		if h.length() > 0.01: e.vel += h.normalized() * 4.0
	return out

## a round glancing off its ring: straight off the ring's face (no chance in it), a streak of light and a ting; it hurts no one.
## Its way off (the checks)
static func _glance(t: ToyFoes, e: Enemies.Foe, at: Vector3, dir: Vector3) -> Vector3:
	var c := e.pos + Vector3(0.0, RING_Y, 0.0); var n := Vector3(at.x - c.x, 0.0, at.z - c.z)
	n = n.normalized() if n.length() > 0.01 else -Vector3(dir.x, 0.0, dir.z).normalized()
	n = (n + Vector3(0.0, clampf((at.y - c.y) * 3.0, -0.6, 0.6), 0.0)).normalized()   # (its bevel: a little up or down off its edge)
	var d := dir.normalized(); var r := d - 2.0 * d.dot(n) * n
	if r.dot(n) < 0.05: r = (r + n * 0.4).normalized()
	t.brk.bit(at, Color(1.0, 0.92, 0.62), 0.16, r * 30.0, 0.07, 0.015, 0.0, true, 0.0)
	var R := LivingFoes.fx_rng
	for i in 4: t.brk.bit(at, Color(1.0, 0.8, 0.4), R.randf_range(0.15, 0.3), (r + Vector3(R.randf_range(-0.4, 0.4), R.randf_range(-0.2, 0.4), R.randf_range(-0.4, 0.4))) * R.randf_range(4.0, 8.0), 0.03, 0.0, 9.0, true, 0.5)
	LivingFx.sfx_near("toy_top_ting", at, 0.8, 0.04)
	return r

# ---------------- broken ----------------
## spun out or shot to pieces: its blur goes, its teal ring comes off and rolls away on its edge, and it begins to lie down
static func fell(b: ToyBreak, e: Enemies.Foe, _weak: bool, d: Vector3) -> void:
	var k := e.k; k.dead = "topple"
	(k.blur_o as Node3D).visible = false; (k.blur_i as Node3D).visible = false
	var fr: MeshInstance3D = k.ring_far   # (the far mesh's ring: not left in what stays)
	if is_instance_valid(fr):
		for it: Array in (k.lparts as Array).duplicate():
			if it[0] == fr: (k.lparts as Array).erase(it)
		fr.queue_free()
	var ring: MeshInstance3D = k.ring
	if is_instance_valid(ring):
		for it: Array in (k.lparts as Array).duplicate():
			if it[0] == ring: (k.lparts as Array).erase(it)
		var hv := Vector3(d.x, 0.0, d.z); hv = hv.normalized() if hv.length() > 0.01 else Vector3.FORWARD
		var pc := LivingBreak.piece(b, ring, hv * 3.6 + Vector3(0.0, 1.4, 0.0), Vector3.ZERO, "plastic", 24.0)
		var axis := Vector3.UP.cross(hv).normalized()   # (stood on its edge across its way: it rolls as a wheel)
		pc.n.global_basis = Basis(hv, axis, Vector3.UP)
		pc.roll = 0.8; pc.bounce = 0.4
	k.tilt0 = _tilt(k).length()
	LivingFx.sfx_near("toy_top_euler", e.pos, 1.0, 0.05)

## Euler's disk: it lies down round and round, faster and faster as it goes over, then stops dead on its tip and its rim
static func dying(_b: ToyBreak, e: Enemies.Foe, dt: float) -> bool:
	var k := e.k; var u := clampf(float(k.dt) / EULER_T, 0.0, 1.0)
	if u < 1.0:
		k.prec = fmod(float(k.prec) + lerpf(4.0, 34.0, u * u) * dt, TAU)
		k.ang = fmod(float(k.ang) + lerpf(6.0, 0.5, u) * dt, TAU)
	var tilt := lerpf(float(k.tilt0), REST_TILT, u * u * (3.0 - 2.0 * u))
	var pr := float(k.prec)
	(k.root as Node3D).transform = Transform3D(_lean(Vector2(cos(pr), sin(pr)) * tilt), Vector3.ZERO)
	(k.spinner as Node3D).rotation = Vector3(0.0, float(k.ang), 0.0)
	if float(k.dt) > EULER_T + 0.5:
		LivingBreak.rest(e); return true
	return false
