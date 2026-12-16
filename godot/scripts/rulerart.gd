class_name RulerArt
## Stage 5's jab (1.58.0, the owner's picture): a clear 30 cm plastic ruler, light blue, milky with wear and scratched,
## held by its 30 end in your gloved right fist and swung across the view. Its measures are the picture's, in millimetres:
## u along it (0 at the 0 mark, 300 at the 30), v across it (the edge with the millimetres +), w through it (the printed
## face +). It is 314 long (7 past either end mark), 38 wide and 3 thick, its corners rounded; its foot is bevelled (the
## printed face slopes from 4.9 mm over the foot's edge down to an edge 1 mm thick), and a hole to hang it by is cut near
## its 0 end. Its marks (the millimetres down from its top edge, the half and whole centimetres on the bevel) are drawn by
## its own shader, as the share of each pixel a mark's line covers, so they neither shimmer nor fade off at a distance;
## the numbers 0 to 30 and the "cm" are the print's shapes (IBM Plex Sans KR, as heavy as the picture's), dark navy,
## on its face. The picture skips its 13 and has its marks a little closer than its numbers: this one is the ruler it
## shows, measured true.

# ---------------- its measures (millimetres) ----------------
const L0 := -7.0                       # its ends along it
const L1 := 307.0
const HW := 19.0                       # half its width
const HT := 1.5                        # half its thickness
const CREASE := -14.1                  # the bevel along its foot: from this line the printed face slopes...
const FOOT_W := -0.5                   # ...down to here at its foot's edge (1 mm thick there)
const CORNER := 2.0                    # its corners' radius, seen from its face
const HOLE := Vector2(4.2, -0.5)       # the hole near its 0 end: its middle, its radius, the chamfer round it on either face
const HOLE_R := 3.0
const HOLE_CH := 3.75
const MM := 3.4                        # the marks down from its top edge: a millimetre's, a half centimetre's, a centimetre's
const HALF := 5.5
const CM := 6.1
const TICK := 0.34                     # ...a mark's width
const FOOT_GAP := 1.0                  # the marks on the bevel, up from 1 mm over its foot's edge: a half centimetre's, a centimetre's
const FOOT_HALF := 1.7
const FOOT_CM := 3.4
const DIGIT_TOP := 7.2                 # the numbers: their tops this far under the top edge, their height
const DIGIT_H := 3.75
const CM_AT := 2.4                     # the "cm" after the 0: its left, its width, its height (the picture's: a little
const CM_W := 5.1                      # narrower than the font's own, to fit between the 0 and the 1)
const CM_H := 2.55
const FONT := "res://fonts/ibmplexsanskr_IBMPlexSansKR-SemiBold.ttf"
const INK_UP := 0.02                   # the print over the face (so it is not lost in it)
const S := 0.001                       # millimetres to metres

const C_INK := Color("0d293a")         # the print's dark navy (the picture's)
const C_TINT := Color("d3eef7")        # what its thickness lets through, straight through
const C_HAZE := Color("72a6c2")        # the frost's light (with the room's in it, the picture's grey light blue)
const FROST := 1.15                    # how much of what is behind it the frost hides, for a whole thickness (a face: half)
const C_EDGE := Color("9fe2f7")        # the light caught along its edges and in its hole's wall

## where your fist holds it (its middle, u) and how it lies in the fist: the toy's frame is your fist's (its middle at 0,
## your knuckles toward -z, the back of your hand +x, your first finger up): the ruler goes up through it, its 0 end up, its
## printed face to your left (-x, toward the view's middle), the edge with the millimetres toward you (+z), the bevelled
## foot toward your knuckles (-z), its 30 end 1.2 cm out under your little finger
const GRIP_U := 255.0
static func blade_xf() -> Transform3D:
	return Transform3D(Basis(Vector3(0.0, -1.0, 0.0), Vector3(0.0, 0.0, 1.0), Vector3(-1.0, 0.0, 0.0)), Vector3(0.0, GRIP_U * S, 0.0))
## a point of it (u, v, w in millimetres) in the toy's frame
static func at(u: float, v: float, w := 0.0) -> Vector3: return blade_xf() * (Vector3(u, v, w) * S)
## its printed face's height (w) at v: flat over the crease, sloping down to its foot's edge under it
static func face_w(v: float) -> float:
	return HT if v >= CREASE else FOOT_W + (v + HW) * (HT - FOOT_W) / (CREASE + HW)

# ---------------- its marks (the shader draws them; this is the same sum, for the tests) ----------------
## the share of [x - h, x + h] that lines w wide, one at every p (their middles at 0, p, 2p...), cover
static func box_lines(x: float, h: float, p: float, w: float) -> float:
	var y0 := x - h + w * 0.5; var y1 := x + h + w * 0.5
	var f0 := floorf(y0 / p) * w + minf(fposmod(y0, p), w); var f1 := floorf(y1 / p) * w + minf(fposmod(y1, p), w)
	return clampf((f1 - f0) / (2.0 * h), 0.0, 1.0)
## the share of [x - h, x + h] in [a, b]
static func box_band(x: float, h: float, a: float, b: float) -> float: return clampf((minf(x + h, b) - maxf(x - h, a)) / (2.0 * h), 0.0, 1.0)
## how much of a pixel at (u, v) on its printed face (kind 0) or its bevel (1) is ink of its marks, the pixel h (half its
## size, millimetres) across
static func mark_at(u: float, v: float, kind: int, h := Vector2(0.01, 0.01)) -> float:
	var inu := box_band(u, h.x, -TICK * 0.5, 300.0 + TICK * 0.5)
	if inu <= 0.0: return 0.0
	if kind == 0:
		return inu * (box_lines(u, h.x, 1.0, TICK) * box_band(v, h.y, HW - MM, HW + 1.0) + box_lines(u, h.x, 5.0, TICK) * box_band(v, h.y, HW - HALF, HW - MM)
			+ box_lines(u, h.x, 10.0, TICK) * box_band(v, h.y, HW - CM, HW - HALF))
	var f := -HW + FOOT_GAP
	return inu * (box_lines(u, h.x, 5.0, TICK) * box_band(v, h.y, f, f + FOOT_HALF) + box_lines(u, h.x, 10.0, TICK) * box_band(v, h.y, f + FOOT_HALF, f + FOOT_CM))

const MARKS_GLSL := """
const float L0 = %f; const float L1 = %f; const float HW = %f; const float CREASE = %f; const vec2 HOLE = vec2(%f, %f); const float HOLE_CH = %f;
const float MM = %f; const float HALF = %f; const float CM = %f; const float TICK = %f; const float FOOT_GAP = %f; const float FOOT_HALF = %f; const float FOOT_CM = %f;
float box_lines(float x, float h, float p, float w) {
	float y0 = x - h + w * 0.5; float y1 = x + h + w * 0.5;
	float f0 = floor(y0 / p) * w + min(mod(y0, p), w); float f1 = floor(y1 / p) * w + min(mod(y1, p), w);
	return clamp((f1 - f0) / (2.0 * h), 0.0, 1.0);
}
float box_band(float x, float h, float a, float b) { return clamp((min(x + h, b) - max(x - h, a)) / (2.0 * h), 0.0, 1.0); }
float marks(vec2 uv, vec2 h, int kind) {
	float inu = box_band(uv.x, h.x, -TICK * 0.5, 300.0 + TICK * 0.5);
	if (inu <= 0.0 || kind > 1) return 0.0;
	if (kind == 0) {
		return inu * (box_lines(uv.x, h.x, 1.0, TICK) * box_band(uv.y, h.y, HW - MM, HW + 1.0) + box_lines(uv.x, h.x, 5.0, TICK) * box_band(uv.y, h.y, HW - HALF, HW - MM)
			+ box_lines(uv.x, h.x, 10.0, TICK) * box_band(uv.y, h.y, HW - CM, HW - HALF));
	}
	float f = -HW + FOOT_GAP;
	return inu * (box_lines(uv.x, h.x, 5.0, TICK) * box_band(uv.y, h.y, f, f + FOOT_HALF) + box_lines(uv.x, h.x, 10.0, TICK) * box_band(uv.y, h.y, f + FOOT_HALF, f + FOOT_CM));
}
vec3 lin(vec3 s) { return mix(s / 12.92, pow((s + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), s)); }
"""
static func _marks_glsl() -> String:
	return MARKS_GLSL % [L0, L1, HW, CREASE, HOLE.x, HOLE.y, HOLE_CH, MM, HALF, CM, TICK, FOOT_GAP, FOOT_HALF, FOOT_CM]

# ---------------- its wobble (1.60.0) ----------------
## as the blow lands the blade beyond your fist springs on a while in its first way of bending, through its thickness, 14
## times a second: the wobble its swing's sound flutters with (tools/make_sounds.py's ruler_swing, 28 times a second, the air
## stirred hardest as it bends furthest either way). Held at one end it bends as a beam does in its first mode: not at all
## in your fist, most at its 0 end. Its shaders bend it: each point moved through its thickness by how far along it is, its
## normal turned with the slope there; its print rides its face, and your thumb along its face rides it too
const FLAP_ROOT := 235.0               # where it bends from (u: under your first finger; the sound's 24 cm free, its 14 Hz)
const FLAP_LEN := 0.242                # ...to its 0 end (metres)
const FLAP_A := 0.04                   # how far its 0 end goes either way at most (metres; 0.4% stretch where it bends most)
const FLAP_RISE := 0.008               # how soon the blow has it going, and how soon it dies away as your fist and the
const FLAP_T := 0.15                   # plastic take it (seconds)
const FLAP_B := 1.8751041              # a beam held at one end, its first mode: its βL and its σ
const FLAP_SG := 0.7340955
## the swing's takes (toy_rswing, its __1, __2, __3: Snd.play draws one, at a pitch of its own): how fast each flutters
## (Hz) and its phase there, as tools/make_sounds.py made them. The wobble keeps time with the take you hear
const SWING_TAKES := [[14.0, 0.0], [13.2, 0.7], [14.8, 1.9], [14.0, 2.6]]
const BEND_GLSL := """
uniform float flap = 0.0;
uniform vec3 fl_ax = vec3(%.7f, %.7f, %.7f);
uniform vec3 fl_dir = vec3(%.7f, %.7f, %.7f);
uniform float fl_root = %.7f;
const float FL_LEN = %.7f; const float FL_B = %.7f; const float FL_SG = %.7f;
void bend(inout vec3 v, inout vec3 n) {
	float x = clamp((dot(v, fl_ax) - fl_root) / FL_LEN, 0.0, 1.0) * FL_B;
	float c = cosh(x) - cos(x); float s = sinh(x) - sin(x);
	float g = flap * 0.5 * FL_B * (sinh(x) + sin(x) - FL_SG * c) / FL_LEN;
	v += fl_dir * (flap * 0.5 * (c - FL_SG * s));
	n = normalize(n - fl_ax * (g * dot(n, fl_dir)));
}
"""
## the bend's frame for a mesh in the frame xf takes the blade's into (the blade's own: none; your hand's: blade_xf): its
## way along the blade to its 0 end, its way through it to its printed face, where it starts along the first
static func flap_frame(xf := Transform3D.IDENTITY) -> Array:
	var ax := xf.basis * Vector3(-1.0, 0.0, 0.0); var dir := xf.basis * Vector3(0.0, 0.0, 1.0)
	return [ax, dir, ax.dot(xf * Vector3(FLAP_ROOT * S, 0.0, 0.0))]
static func _bend_glsl() -> String:
	var f := flap_frame(); var ax: Vector3 = f[0]; var dir: Vector3 = f[1]
	return BEND_GLSL % [ax.x, ax.y, ax.z, dir.x, dir.y, dir.z, float(f[2]), FLAP_LEN, FLAP_B, FLAP_SG]
## the first mode at x (0 where it leaves your fist, 1 at its 0 end): how far out of true (its 0 end's share), and its slope
## (per its free length)
static func flap_shape(x: float) -> Vector2:
	var b := clampf(x, 0.0, 1.0) * FLAP_B; var c := cosh(b) - cos(b); var s := sinh(b) - sin(b)
	return Vector2(0.5 * (c - FLAP_SG * s), 0.5 * FLAP_B * (sinh(b) + sin(b) - FLAP_SG * c))
## a point of a mesh and its normal as the shaders bend them, its 0 end w out of true (xf: as flap_frame's): the same sums,
## for the tests
static func bend(p: Vector3, n: Vector3, w: float, xf := Transform3D.IDENTITY) -> Array:
	var f := flap_frame(xf); var ax: Vector3 = f[0]; var dir: Vector3 = f[1]
	var sh := flap_shape((p.dot(ax) - float(f[2])) / FLAP_LEN)
	return [p + dir * (w * sh.x), (n - ax * (w * sh.y / FLAP_LEN * n.dot(dir))).normalized()]
## how far its 0 end is out of true t into the jab (seconds), the blow having landed at `landed` (< 0: it has not), the
## swing's sound its take `take` at `pitch`: in time with that take's flutter (at its pitch it goes faster, as the sound
## does), bending furthest as the sound swells; from nothing as the blow lands, dying away
static func flap_at(t: float, landed: float, take: int, pitch: float, wall := false) -> float:
	if landed < 0.0 or t < landed: return 0.0
	var a := t - landed; var tk: Array = SWING_TAKES[clampi(take, 0, SWING_TAKES.size() - 1)]
	if wall:   # (held back against it, then let go into the wobble from as far as it was bent: 1.79.0)
		var let := wall_let(landed, take, pitch)
		if t < let: return WALL_BEND * smoothstep(0.0, WALL_PRESS, a)
		return WALL_BEND * exp(-(t - let) / FLAP_T) * sin(TAU * float(tk[0]) * pitch * t + float(tk[1]))
	return FLAP_A * (1.0 - exp(-a / FLAP_RISE)) * exp(-a / FLAP_T) * sin(TAU * float(tk[0]) * pitch * t + float(tk[1]))
## a wall (1.79.0, the owner's: "장난감맵 근접공격인 30cm 자가 벽에맞으면 휘게해", as its wobble after a blow, 1.60.0): the
## jab's blow lands on it and its 0 end is held back there while your fist drives on, so the blade bends against it, its 0
## end WALL_BEND out of true toward its printed face (the way it lags: the swing takes its 0 end away from that face, a third
## as fast as across), in WALL_PRESS; then it slips off and springs back through true, wobbling as after a blow but from as
## far as it was bent (the free blade let go from a bend: its first mode at its height) and still in time with the swing's
## sound: let go at the top of the take's flutter, at least WALL_HOLD on. Your fist is slowed to a quarter while it presses
## (swing_t)
const WALL_BEND := 0.08                # metres (0.8% stretch where it bends most: twice the wobble's, short of breaking)
const WALL_PRESS := 0.025
const WALL_HOLD := 0.04
const WALL_SLOW := 0.25
## when it is let go: the first top of the take's flutter (its sin at 1) WALL_HOLD after the blow lands
static func wall_let(landed: float, take: int, pitch: float) -> float:
	var tk: Array = SWING_TAKES[clampi(take, 0, SWING_TAKES.size() - 1)]; var w := TAU * float(tk[0]) * pitch; var ph := float(tk[1])
	var k := ceilf((w * (landed + WALL_HOLD) + ph - PI * 0.5) / TAU)
	return (PI * 0.5 + TAU * k - ph) / w
## how far through the swing (seconds, as Guns.melee_t) your fist is at t: as t itself, but held back to WALL_SLOW of it
## while the ruler presses against a wall (it moves on as fast again once it is let go; the swing's end, out of sight at
## the bottom left, is what is cut short)
static func swing_t(t: float, landed: float, take: int, pitch: float, wall: bool) -> float:
	if not wall or landed < 0.0 or t <= landed: return t
	return t - (1.0 - WALL_SLOW) * (minf(t, wall_let(landed, take, pitch)) - landed)
## the wobble set on a ruler in your fist (build's): its plastic, its print, your hand
static func set_flap(g: Node3D, w: float) -> void:
	for m: ShaderMaterial in g.get_meta("flap_mats"): m.set_shader_parameter("flap", w)

# ---------------- its plastic ----------------
## first what is behind it, seen through it, takes its colour (a pass that multiplies it): the more of it the eye looks
## through (at a slant, along an edge) the deeper; its marks dark
const FILTER := """
shader_type spatial;
render_mode blend_mul, depth_draw_never, cull_disabled, unshaded, fog_disabled, shadows_disabled;
%s
%s
%s
void vertex() { vec3 v = VERTEX; vec3 n = NORMAL; bend(v, n); VERTEX = v; NORMAL = n; }
void fragment() {
	vec3 tint = lin(COLOR.rgb); float k = COLOR.a; int kind = int(UV2.x + 0.5);
	vec3 n = FRONT_FACING ? NORMAL : -NORMAL; float nv = max(abs(dot(n, VIEW)), 0.2);
	vec3 m = pow(tint, vec3(min(k / nv, 2.4)));
	vec2 h = max(fwidth(UV) * 0.5, vec2(0.002));
	m = mix(m, vec3(0.02, 0.04, 0.06), marks(UV, h, kind));
	ALBEDO = albedo_of(m);
}
"""
## ...and then its own light over it: the frost (a milky light blue, a little uneven), brighter along its edges where the
## light caught in it comes out (its edges and its hole's wall glow), a bright line along the bevel's crease, fine scratches
## catching the light, a few specks of dust; the room's light in it (the softboxes' glints across its flat faces); its print
const CLEAR := """
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded, fog_disabled, shadows_disabled;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec4 scratch[%d];
uniform vec4 speck[%d];
uniform vec3 ink_c;
uniform vec3 haze_c;
uniform vec3 edge_c;
uniform float frost;
%s
%s
%s
void vertex() { vec3 v = VERTEX; vec3 n = NORMAL; bend(v, n); VERTEX = v; NORMAL = n; }
const vec3 S_TOP = vec3(0.74, 0.71, 0.66); const vec3 S_MID = vec3(0.27, 0.25, 0.23); const vec3 S_BOT = vec3(0.05, 0.045, 0.04);
vec3 sky(vec3 d) { return d.y >= 0.0 ? mix(S_MID, S_TOP, pow(d.y, 0.7)) : mix(S_MID, S_BOT, pow(-d.y, 0.5)); }
vec3 room(vec3 r) {
	return sky(r) + vec3(1.6) * smoothstep(0.86, 0.97, dot(r, normalize(vec3(0.45, 0.75, 0.3)))) + vec3(0.9) * smoothstep(0.92, 0.99, dot(r, normalize(vec3(-0.5, 0.6, -0.4))))
		+ vec3(0.55, 0.7, 0.85) * smoothstep(0.9, 0.98, dot(r, normalize(vec3(0.2, -0.1, 1.0))));
}
float seg(vec2 p, vec2 a, vec2 b) { vec2 ab = b - a; float t = clamp(dot(p - a, ab) / max(dot(ab, ab), 1e-6), 0.0, 1.0); return length(p - a - ab * t); }
void fragment() {
	vec3 tint = lin(COLOR.rgb); float k = COLOR.a; int kind = int(UV2.x + 0.5); vec2 uv = UV;
	vec3 n = FRONT_FACING ? NORMAL : -NORMAL; float nv = abs(dot(n, VIEW));
	vec3 r = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, n), 0.0)).xyz;
	float fr = 0.04 + 0.5 * pow(1.0 - nv, 5.0);
	vec3 env = room(r);
	vec2 h = max(fwidth(uv) * 0.5, vec2(0.002)); float px = max(h.x, h.y);
	vec3 col; float a;
	if (kind <= 2) {
		// the frost, uneven (smudges, the wear of a ruler in a pencil case)
		float sm = texture(noise_tex, uv * vec2(0.0045, 0.02) + vec2(0.13, 0.41)).r; float fine = texture(noise_tex, uv * vec2(0.03, 0.4)).g;
		a = k * frost * (0.82 + 0.28 * sm + 0.08 * fine); col = haze_c;
		// the light along its outline (the light caught in it comes out near its edges), round its hole
		float de = min(min(uv.x - L0, L1 - uv.x), min(uv.y + HW, HW - uv.y)); float dh = max(length(uv - HOLE) - HOLE_CH, 0.0);
		float rim = exp(-de / 0.32); float ring = exp(-dh / 0.15);
		col = mix(col, edge_c * 1.3, clamp(rim, 0.0, 1.0) * 0.7); a += rim * 0.25;
		col = mix(col, vec3(0.8, 0.9, 0.95), ring * 0.4); a += ring * 0.1;
		// the crease along the bevel: a fine bright line
		float cr = box_band(uv.y, h.y, CREASE - 0.16, CREASE + 0.16) * (kind == 2 ? 0.0 : 1.0);
		col = mix(col, edge_c * 1.4, cr * 0.75); a += cr * 0.3;
		// scratches: hair-fine, catching the light along some of their length
		float sc = 0.0;
		for (int i = 0; i < %d; i++) {
			vec4 s = scratch[i]; float d = seg(uv, s.xy, s.zw); float w = 0.035;
			if (d > w + px) continue;   // (most of it is far from any: no more work there)
			float cov = clamp((w + px - d) / (2.0 * px), 0.0, 1.0) * min(1.0, w / px);
			float along = texture(noise_tex, vec2(dot(uv - s.xy, normalize(s.zw - s.xy)) * 0.05, float(i) * 0.137)).b;
			sc = max(sc, cov * smoothstep(0.35, 0.7, along));
		}
		col = mix(col, vec3(1.0), sc * 0.8); a += sc * 0.35 * (kind == 2 ? 0.5 : 1.0);
		// dust
		float du = 0.0;
		for (int i = 0; i < %d; i++) {
			vec4 s = speck[i];
			for (int j = 0; j < 3; j++) {   // (two or three bits, their outlines ragged)
				float fj = float(j); vec2 o = vec2(sin(float(i) * 12.99 + fj * 4.1), cos(float(i) * 7.23 + fj * 2.7)) * s.z * 1.7 * fj;
				float rr = s.z * (j == 0 ? 1.0 : 0.5); vec2 dp = uv - s.xy - o; float l = length(dp);
					if (l > rr * 1.5 + px) continue;
				float rag = texture(noise_tex, dp / max(l, 1e-4) * 0.06 + vec2(float(i) * 0.137, fj * 0.31)).r;
				float d = l - rr * (0.55 + 0.9 * rag);
				du = max(du, s.w * clamp((px - d) / (2.0 * px), 0.0, 1.0) * min(1.0, rr / px));
			}
		}
		if (kind != 0) du *= 0.5;
		col = mix(col, vec3(0.025, 0.025, 0.03), du); a = mix(a, 0.95, du);
col *= 0.75 + 0.25 * tint;
	} else {
		// its edges and its hole's wall: the light caught in its thickness comes out here
		a = 0.5 + 0.3 * (1.0 - nv); col = kind == 5 ? mix(edge_c, vec3(1.0), 0.55) * 1.1 : edge_c * (kind == 4 ? 0.55 : 1.25);
	}
	vec3 c = (col * a + env * fr) / max(a + fr, 1e-4); a = clamp(a + fr, 0.0, 1.0);
	float ink = marks(uv, h, kind);
	c = mix(c, ink_c + env * (0.04 + 0.3 * pow(1.0 - nv, 5.0)), ink); a = mix(a, 1.0, ink);
	ALBEDO = albedo_of(c); ALPHA = clamp(a, 0.0, 1.0);
}
"""
const SCRATCHES := 22
const SPECKS := 12
static var _clear_sh: Shader = null
static var _filter_sh: Shader = null
## the scratches and the specks of dust, the same on every ruler: each scratch a line (its ends, millimetres), each speck
## (where, its radius, how dark)
static func scratches() -> Array:
	var rng := RandomNumberGenerator.new(); rng.seed = 30330; var out: Array = []
	for i in SCRATCHES:
		var c := Vector2(rng.randf_range(L0 + 6.0, L1 - 12.0), rng.randf_range(-HW + 6.0, HW - 8.0)); var a := rng.randf_range(-0.6, 0.6) + (PI * 0.5 if rng.randf() < 0.25 else 0.0)
		var l := rng.randf_range(3.0, 22.0); var d := Vector2(cos(a), sin(a)) * l * 0.5
		out.push_back(Vector4(c.x - d.x, c.y - d.y, c.x + d.x, c.y + d.y))
	return out
static func specks() -> Array:
	var rng := RandomNumberGenerator.new(); rng.seed = 2701; var out: Array = []
	for i in SPECKS: out.push_back(Vector4(rng.randf_range(L0 + 4.0, L1 - 4.0), rng.randf_range(-HW + 2.0, HW - 9.0), rng.randf_range(0.1, 0.28), rng.randf_range(0.75, 0.95)))
	return out
## its material: the filter, then (its next pass) its own light over it
static func clear_mat() -> ShaderMaterial:
	if _clear_sh == null:
		_clear_sh = Shader.new(); _clear_sh.code = CLEAR % [SCRATCHES, SPECKS, Gfx.ALBEDO_GLSL, _marks_glsl(), _bend_glsl(), SCRATCHES, SPECKS]
		_filter_sh = Shader.new(); _filter_sh.code = FILTER % [Gfx.ALBEDO_GLSL, _marks_glsl(), _bend_glsl()]
	var m := ShaderMaterial.new(); m.shader = _clear_sh; m.set_shader_parameter("noise_tex", RaceArt.noise_tex())
	m.set_shader_parameter("scratch", PackedVector4Array(scratches())); m.set_shader_parameter("speck", PackedVector4Array(specks()))
	m.set_shader_parameter("ink_c", _lin(C_INK)); m.set_shader_parameter("haze_c", _lin(C_HAZE)); m.set_shader_parameter("edge_c", _lin(C_EDGE)); m.set_shader_parameter("frost", FROST)
	m.render_priority = Gfx.PRIO_HAND   # (World._after_ao gives the hand's first passes this; a next pass is not reached)
	var f := ShaderMaterial.new(); f.shader = _filter_sh; f.next_pass = m
	return f
## the print's and your hand's material: WaterArt's (the glove, the skin, the print's gloss), the wobble in it, in the frame
## xf takes the blade's into (as flap_frame's)
const ART_VERTEX := "void vertex() {\n\topos = VERTEX; onrm = NORMAL;\n}"
static var _art_sh: Shader = null
static func art_mat(xf := Transform3D.IDENTITY) -> ShaderMaterial:
	if _art_sh == null:
		var code: String = WaterArt.SHADER % ["stencil_mode write, compare_always, %d;" % MoonShadow.HAND, Gfx.ALBEDO_GLSL]
		_art_sh = Shader.new(); _art_sh.code = code.replace(ART_VERTEX, _bend_glsl() + "void vertex() {\n\topos = VERTEX; onrm = NORMAL;\n\tvec3 v = VERTEX; vec3 n = NORMAL; bend(v, n); VERTEX = v; NORMAL = n;\n}")
	var w := WaterArt.mat(); var m := ShaderMaterial.new(); m.shader = _art_sh
	for p: String in ["noise_tex", "env_k"]: m.set_shader_parameter(p, w.get_shader_parameter(p))
	var f := flap_frame(xf); m.set_shader_parameter("fl_ax", f[0]); m.set_shader_parameter("fl_dir", f[1]); m.set_shader_parameter("fl_root", f[2])
	return m
static func _lin(c: Color) -> Vector3: var l := c.srgb_to_linear(); return Vector3(l.r, l.g, l.b)

# ---------------- its shape ----------------
## a mesh of its plastic: each corner where it is (millimetres in, metres out), its normal, its colour (the tint; in alpha how
## much of it is there: half the thickness on each face, an edge all of it), (u, v) in UV for the shader, in UV2 its kind
## (0 the printed face, 1 the bevel, 2 the back, 3 the edges round it, 4 the hole's wall, 5 the chamfers round the hole)
class Mk extends RefCounted:
	var vs := PackedVector3Array(); var ns := PackedVector3Array(); var cs := PackedColorArray(); var uv := PackedVector2Array(); var uv2 := PackedVector2Array()
	var idx := PackedInt32Array()
	func vtx(p: Vector3, n: Vector3, kind: int, c: Color, at: Vector2) -> int:
		vs.push_back(p); ns.push_back(n.normalized()); cs.push_back(c); uv.push_back(at); uv2.push_back(Vector2(kind, 0.0))
		return vs.size() - 1
	func tri(a: int, b: int, c: int) -> void:   # (turned to be seen from the side its normals point to, as ArtKit's)
		if (vs[c] - vs[a]).cross(vs[b] - vs[a]).dot(ns[a] + ns[b] + ns[c]) >= 0.0: idx.append_array(PackedInt32Array([a, b, c]))
		else: idx.append_array(PackedInt32Array([a, c, b]))
	func mesh() -> ArrayMesh:
		var arr := []; arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = vs; arr[Mesh.ARRAY_NORMAL] = ns; arr[Mesh.ARRAY_COLOR] = cs; arr[Mesh.ARRAY_TEX_UV] = uv; arr[Mesh.ARRAY_TEX_UV2] = uv2; arr[Mesh.ARRAY_INDEX] = idx
		var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); return m

static func _v(m: Mk, u: float, v: float, w: float, n: Vector3, kind: int, k: float) -> int:
	var c := C_TINT; c.a = k
	return m.vtx(Vector3(u, v, w) * S, n, kind, c, Vector2(u, v))
## points from a toward b (a in, b not), every `step` millimetres or so
static func _line(out: PackedVector2Array, a: Vector2, b: Vector2, step := 4.0) -> void:
	var n := maxi(1, ceili(a.distance_to(b) / step))
	for j in n: out.push_back(a.lerp(b, float(j) / n))
## a quarter round a corner (its middle c) from angle a0 to a1 (both in)
static func _arc(out: PackedVector2Array, c: Vector2, a0: float, a1: float, n := 8) -> void:
	for j in n + 1: var a := lerpf(a0, a1, float(j) / n); out.push_back(c + Vector2(cos(a), sin(a)) * CORNER)
## its outline seen from its face, counter-clockwise from its foot's left end: all of it (`part` "all"), the printed face
## over the crease ("top") or the bevel under it ("foot"); every end has a point at the crease
static func outline(part := "all") -> PackedVector2Array:
	var o := PackedVector2Array(); var r := CORNER
	if part == "top":
		_line(o, Vector2(L0, CREASE), Vector2(L1, CREASE)); _line(o, Vector2(L1, CREASE), Vector2(L1, HW - r), 3.0)
		_arc(o, Vector2(L1 - r, HW - r), 0.0, PI * 0.5); _line(o, Vector2(L1 - r - 0.5, HW), Vector2(L0 + r + 0.5, HW)); o.push_back(Vector2(L0 + r + 0.5, HW))
		_arc(o, Vector2(L0 + r, HW - r), PI * 0.5, PI); _line(o, Vector2(L0, HW - r - 0.5), Vector2(L0, CREASE), 3.0)
		return o
	if part == "foot":
		_line(o, Vector2(L0, CREASE), Vector2(L0, -HW + r), 3.0); _arc(o, Vector2(L0 + r, -HW + r), PI, PI * 1.5)
		_line(o, Vector2(L0 + r + 0.5, -HW), Vector2(L1 - r - 0.5, -HW)); o.push_back(Vector2(L1 - r - 0.5, -HW))
		_arc(o, Vector2(L1 - r, -HW + r), PI * 1.5, TAU); _line(o, Vector2(L1, -HW + r + 0.5), Vector2(L1, CREASE), 3.0)
		_line(o, Vector2(L1, CREASE), Vector2(L0, CREASE))
		return _dedup(o)
	_arc(o, Vector2(L0 + r, -HW + r), PI, PI * 1.5); _line(o, Vector2(L0 + r + 0.5, -HW), Vector2(L1 - r - 0.5, -HW)); o.push_back(Vector2(L1 - r - 0.5, -HW))
	_arc(o, Vector2(L1 - r, -HW + r), PI * 1.5, TAU); _line(o, Vector2(L1, -HW + r + 0.5), Vector2(L1, CREASE), 3.0); _line(o, Vector2(L1, CREASE), Vector2(L1, HW - r - 0.5), 3.0)
	o.push_back(Vector2(L1, HW - r - 0.5)); _arc(o, Vector2(L1 - r, HW - r), 0.0, PI * 0.5); _line(o, Vector2(L1 - r - 0.5, HW), Vector2(L0 + r + 0.5, HW)); o.push_back(Vector2(L0 + r + 0.5, HW))
	_arc(o, Vector2(L0 + r, HW - r), PI * 0.5, PI); _line(o, Vector2(L0, HW - r - 0.5), Vector2(L0, CREASE), 3.0); _line(o, Vector2(L0, CREASE), Vector2(L0, -HW + r + 0.5), 3.0)
	o.push_back(Vector2(L0, -HW + r + 0.5))
	return _dedup(o)
static func _dedup(o: PackedVector2Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in o:
		if out.is_empty() or out[out.size() - 1].distance_to(p) > 0.05: out.push_back(p)
	if out.size() > 2 and out[0].distance_to(out[out.size() - 1]) < 0.05: out.remove_at(out.size() - 1)
	return out

## a flat face of it over a convex outline (the hole cut out of it, or not): its points, a few rows inside, joined by
## Delaunay's triangles (those in the hole left out); w(v) its height, n its normal
static func _face(m: Mk, o: PackedVector2Array, hole: bool, w_of: Callable, n: Vector3, kind: int, k: float) -> void:
	var pts := o.duplicate()
	if hole:
		for i in 64: var a := TAU * i / 64.0; pts.push_back(HOLE + Vector2(cos(a), sin(a)) * HOLE_CH)
	var lo := Vector2(1e9, 1e9); var hi := -lo
	for p in o: lo = lo.min(p); hi = hi.max(p)
	var y := lo.y + 5.0
	while y < hi.y - 2.5:
		var x := lo.x + 5.0
		while x < hi.x - 2.5:
			var q := Vector2(x, y)
			if (not hole or q.distance_to(HOLE) > HOLE_CH + 2.0) and Geometry2D.is_point_in_polygon(q, o): pts.push_back(q)
			x += 8.0
		y += 6.0
	var tris := Geometry2D.triangulate_delaunay(pts); var ids := {}
	for t in range(0, tris.size(), 3):
		var a := pts[tris[t]]; var b := pts[tris[t + 1]]; var c := pts[tris[t + 2]]; var mid := (a + b + c) / 3.0
		if absf((b - a).cross(c - a)) < 1e-5: continue
		if hole and mid.distance_to(HOLE) < HOLE_CH: continue
		if not Geometry2D.is_point_in_polygon(mid, o): continue
		var vi: Array[int] = []
		for j in 3:
			var pi: int = tris[t + j]
			if not ids.has(pi): var p := pts[pi]; ids[pi] = _v(m, p.x, p.y, float(w_of.call(p.y)), n, kind, k)
			vi.push_back(ids[pi])
		m.tri(vi[0], vi[1], vi[2])
## the printed face (over the crease) and the bevel (under it)
static func face(m: Mk) -> void:
	_face(m, outline("top"), true, func(_v: float) -> float: return HT, Vector3(0.0, 0.0, 1.0), 0, 0.5)
	var b := (HT - FOOT_W) / (CREASE + HW)
	_face(m, outline("foot"), false, func(v: float) -> float: return face_w(v), Vector3(0.0, -b, 1.0), 1, 0.5)
## its back, flat
static func back(m: Mk) -> void:
	_face(m, outline(), true, func(_v: float) -> float: return -HT, Vector3(0.0, 0.0, -1.0), 2, 0.5)
## its edges round it (up to its printed face, down the bevel's slope at its ends) and its hole's wall with the chamfers
static func edges(m: Mk) -> void:
	var o := outline(); var N := o.size(); var lo: Array[int] = []; var hi: Array[int] = []
	for i in N:
		var t := o[(i + 1) % N] - o[(i - 1 + N) % N]; var nn := Vector3(t.y, -t.x, 0.0).normalized()
		lo.push_back(_v(m, o[i].x, o[i].y, -HT, nn, 3, 1.0)); hi.push_back(_v(m, o[i].x, o[i].y, face_w(o[i].y), nn, 3, 1.0))
	for i in N:
		var j := (i + 1) % N
		m.tri(lo[i], lo[j], hi[j]); m.tri(lo[i], hi[j], hi[i])
	# the hole: down the chamfer, the wall, out the chamfer on the back
	var rings := [[HOLE_CH, HT, HOLE_R, HT - 0.75, 1.0, 5], [HOLE_R, HT - 0.75, HOLE_R, -HT + 0.75, 0.0, 4], [HOLE_R, -HT + 0.75, HOLE_CH, -HT, -1.0, 5]]
	var M := 48
	for q: Array in rings:
		var a0: Array[int] = []; var a1: Array[int] = []
		for i in M:
			var a := TAU * i / M; var d := Vector2(cos(a), sin(a)); var nn := Vector3(-d.x, -d.y, float(q[4])).normalized()
			var p0 := HOLE + d * float(q[0]); var p1 := HOLE + d * float(q[2])
			a0.push_back(_v(m, p0.x, p0.y, float(q[1]), nn, int(q[5]), 1.0)); a1.push_back(_v(m, p1.x, p1.y, float(q[3]), nn, int(q[5]), 1.0))
		for i in M:
			var j := (i + 1) % M
			m.tri(a0[i], a0[j], a1[j]); m.tri(a0[i], a1[j], a1[i])
static var _meshes := {}
static func plastic(part: String) -> ArrayMesh:
	if not _meshes.has(part):
		var m := Mk.new()
		match part:
			"face": face(m)
			"back": back(m)
			_: edges(m)
		_meshes[part] = m.mesh()
	return _meshes[part]

# ---------------- its print ----------------
## the print's letters: the semibold a little thinner (between it and the regular, as the picture's; the regular made
## heavier would lose its m and its 8, their outlines crossing themselves)
const EMBOLDEN := -0.35
static var _fv: FontVariation = null
static func _font() -> Font:
	if _fv == null: _fv = FontVariation.new(); _fv.base_font = load(FONT); _fv.variation_embolden = EMBOLDEN
	return _fv
## the numbers' shapes (their faces as triangles, in the font's units, y up): the TextMesh's own, front faces only
static func _glyph_tris(text: String) -> PackedVector2Array:
	var tm := TextMesh.new(); tm.font = _font(); tm.font_size = 64; tm.pixel_size = 1.0; tm.depth = 0.0; tm.curve_step = 1.5; tm.text = text
	var arr := tm.get_mesh_arrays(); var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]; var Nn: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var I := PackedInt32Array()
	if arr[Mesh.ARRAY_INDEX] != null: I = arr[Mesh.ARRAY_INDEX]
	if I.is_empty(): for i in V.size(): I.push_back(i)
	var out := PackedVector2Array()
	for t in range(0, I.size() - 2, 3):
		if Nn[I[t]].z + Nn[I[t + 1]].z + Nn[I[t + 2]].z < 1.5: continue
		for j in 3: out.push_back(Vector2(V[I[t + j]].x, V[I[t + j]].y))
	return out
## the labels (their text, where along it: a number's middle over its mark, the "cm" from its left)
static func labels() -> Array:
	var out: Array = []
	for i in 31: out.push_back([str(i), 10.0 * i, "mid"])
	out.push_back(["cm", CM_AT, "left"])
	return out
## the print on its face, its back seen through it too (dark navy, glossy)
static func ink(k: ArtKit) -> void:
	k.paint(C_INK, 0.0, 0.32, WaterArt.PRINT)
	var ref := _glyph_tris("0123456789"); var lo := 1e9; var hi := -1e9
	for p in ref: lo = minf(lo, p.y); hi = maxf(hi, p.y)
	var sc := DIGIT_H / (hi - lo); var base := HW - DIGIT_TOP - DIGIT_H
	for q: Array in labels():
		var tr := _glyph_tris(str(q[0])); var x0 := 1e9; var x1 := -1e9
		for p in tr: x0 = minf(x0, p.x); x1 = maxf(x1, p.x)
		var sx := sc; var sy := sc; var y0 := lo
		if q[2] == "left":   # (the "cm": squeezed to the picture's, its foot on the numbers' line)
			var b0 := 1e9; var b1 := -1e9
			for p in tr: b0 = minf(b0, p.y); b1 = maxf(b1, p.y)
			sx = CM_W / (x1 - x0); sy = CM_H / (b1 - b0); y0 = b0
		var ox: float = float(q[1]) - (x0 + x1) * 0.5 * sx if q[2] == "mid" else float(q[1]) - x0 * sx
		for side: float in [1.0, -1.0]:
			var seen := {}   # (each corner once: the glyphs' triangles share them)
			for t in range(0, tr.size(), 3):
				var ids: Array[int] = []
				for j in 3:
					var p := tr[t + j]
					if not seen.has(p): seen[p] = k._v(Vector3(ox + p.x * sx, base + (p.y - y0) * sy, HT + INK_UP * side) * S, Vector3(0.0, 0.0, side))
					ids.push_back(seen[p])
				k._tri(ids[0], ids[1], ids[2])

# ---------------- your hand ----------------
## your right fist round it (gloved, the fingers bare from their middles): the palm on its back face, the back of your hand
## to the right; the four fingers round its bevelled foot and back along its printed face, their tips toward its marks; the
## thumb from behind its top edge up along its face; the heel of your hand over the wrist (your forearm is its own, arm)
const FINGERS := [[0.0300, 1.0, 0.0], [0.0095, 1.04, 0.003], [-0.0115, 0.97, 0.0], [-0.0315, 0.84, -0.007]]   # each finger: its height, its thickness, its tip's reach
const W0 := Vector3(0.0150, -0.0240, 0.0440)   # your wrist
static func hand(k: ArtKit) -> void:
	k.paint(CapArt.C_GLOVE, 0.0, 0.55, CapArt.GLOVE)
	CapArt._band(k, [[Vector3(0.0118, -0.001, -0.0262), 0.020, 0.076], [Vector3(0.0145, -0.001, -0.0130), 0.024, 0.084], [Vector3(0.0150, -0.001, 0.0040), 0.026, 0.088],
		[Vector3(0.0145, -0.002, 0.0200), 0.027, 0.088], [Vector3(0.0115, -0.004, 0.0340), 0.027, 0.084], [Vector3(0.0030, -0.004, 0.0420), 0.024, 0.070],
		[Vector3(-0.0060, 0.000, 0.0400), 0.020, 0.050]], Vector3.UP)
	for f: Array in FINGERS:
		var y: float = f[0]; var s: float = f[1]; var reach: float = f[2]; var pts: Array = []; var rs: Array = []
		for p: Vector3 in [Vector3(0.0115, y, -0.0255), Vector3(0.0055, y, -0.0305), Vector3(-0.0045, y, -0.0310), Vector3(-0.0118, y, -0.0255), Vector3(-0.0122, y, -0.0110),
				Vector3(-0.0110, y, 0.0030 + reach * 0.5), Vector3(-0.0098, y, 0.0140 + reach)]: pts.push_back(p)
		for r: float in [0.0102, 0.0100, 0.0098, 0.0095, 0.0092, 0.0089, 0.0084]: rs.push_back(r * s)
		CapArt._finger(k, pts, rs, 0.44, Vector3(0.010, y, -0.005))
	CapArt._finger(k, [Vector3(0.0040, 0.0220, 0.0330), Vector3(-0.0040, 0.0360, 0.0300), Vector3(-0.0115, 0.0500, 0.0220), Vector3(-0.0128, 0.0630, 0.0110), Vector3(-0.0118, 0.0740, 0.0020)],
		[0.0128, 0.0120, 0.0112, 0.0106, 0.0098], 0.30, Vector3(0.012, 0.045, 0.010))
	k.paint(CapArt.C_GLOVE, 0.0, 0.55, CapArt.GLOVE); k.ball(W0 + Vector3(0.0, 0.004, -0.006), Vector3(0.0235, 0.0250, 0.0235), 18, 10)
## your forearm (from your wrist at 0 along its -z): the glove's cuff with its strap (its tab up, +y), your sleeve on to your
## elbow (pose turns it toward your elbow, wherever your fist is)
const ARM_LEN := 0.32
static func forearm(k: ArtKit) -> void:
	var r := 0.028
	WaterArt._cuff(k, Vector3.ZERO, Vector3.FORWARD, Vector3.UP, r)
	k.paint(CapArt.C_SLEEVE, 0.0, 0.95, WaterArt.PLAIN)
	k.tube(PackedVector3Array([Vector3(0.0, 0.0, -WaterArt.SLEEVE_IN), Vector3(0.0, 0.0, -WaterArt.SLEEVE_IN - ARM_LEN * 0.5), Vector3(0.0, 0.0, -WaterArt.SLEEVE_IN - ARM_LEN)]),
		[r * 1.3, r * 1.38, r * 1.45], 18, true)

## the ruler in your fist: its plastic in three (its back, its edges, its printed face: each sorted on its own, so the
## face nearer you is drawn over the other), its print, your hand, your forearm. Its plastic, its print and your hand
## bend as it wobbles (set_flap); your forearm does not
static func build() -> Node3D:
	var g := Node3D.new(); var art := WaterArt.mat(); var clear := clear_mat(); g.set_meta("mat", art); var bx := blade_xf()
	var ink_m := art_mat(); var hand_m := art_mat(bx)
	for part: String in ["back", "edge", "face"]:
		var mi := MeshInstance3D.new(); mi.name = part; mi.mesh = plastic(part); mi.material_override = clear; mi.transform = bx
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; g.add_child(mi)
	BottleArt._mi(g, "rl_ink", ink, ink_m, "ink").transform = bx
	BottleArt._mi(g, "rl_hand", hand, hand_m, "hand")
	BottleArt._mi(g, "rl_arm", forearm, art, "arm")
	g.set_meta("flap_mats", [clear, clear.next_pass, ink_m, hand_m])
	pose(g, 0.26)
	return g

# ---------------- the swing ----------------
## the jab with it (u: 0..1 of Weapons.MELEE_T; its blow lands at 0.26, Guns: 0.11 s): your fist comes up from under the
## view at your right, the ruler raised before you, its printed face toward you, and swings it across the view to your
## left as a wiper sweeps, its bevelled foot first (the edge that strikes), your forearm turning on your elbow; the ruler
## crosses the middle of the view as the blow lands, and goes on down out of sight at the bottom left. Each key: when, your
## fist (metres from your eye; main scales its x as the other toys' for a narrow screen), the way the ruler points out of
## your fist (to its 0 end), the way its printed face looks
const KEYS := [
	[0.00, Vector3(0.34, -0.56, -0.28), Vector3(0.55, 0.80, -0.20), Vector3(-0.10, 0.10, 1.00)],
	[0.10, Vector3(0.20, -0.20, -0.36), Vector3(0.30, 0.93, -0.20), Vector3(-0.05, 0.25, 0.97)],
	[0.18, Vector3(0.13, -0.15, -0.40), Vector3(-0.15, 0.95, -0.28), Vector3(0.00, 0.30, 0.95)],
	[0.26, Vector3(0.06, -0.12, -0.42), Vector3(-0.62, 0.72, -0.30), Vector3(0.05, 0.35, 0.93)],
	[0.34, Vector3(0.00, -0.24, -0.41), Vector3(-0.90, 0.30, -0.32), Vector3(0.10, 0.40, 0.90)],
	[0.45, Vector3(-0.08, -0.34, -0.38), Vector3(-0.88, -0.25, -0.40), Vector3(0.10, 0.50, 0.85)],
	[0.62, Vector3(-0.14, -0.50, -0.33), Vector3(-0.55, -0.70, -0.45), Vector3(0.15, 0.60, 0.78)],
	[0.82, Vector3(-0.10, -0.70, -0.26), Vector3(-0.30, -0.85, -0.40), Vector3(0.15, 0.60, 0.78)],
	[1.00, Vector3(0.10, -0.78, -0.22), Vector3(0.00, -0.90, -0.40), Vector3(0.15, 0.60, 0.78)]]
const ELBOW := Vector3(0.34, -0.48, 0.04)   # where your elbow is (as you see it): your forearm goes toward it from your wrist
static func _key(u: float, col: int) -> Vector3:
	var n := KEYS.size(); var t := clampf(u, 0.0, 1.0); var i := 0
	while i < n - 2 and t > float(KEYS[i + 1][0]): i += 1
	var t0: float = KEYS[i][0]; var t1: float = KEYS[i + 1][0]; var a: Vector3 = KEYS[i][col]; var b: Vector3 = KEYS[i + 1][col]
	var pa: Vector3; var pt: float; var pb: Vector3; var qt: float
	if i > 0: pa = KEYS[i - 1][col]; pt = float(KEYS[i - 1][0]) - t0
	else: pa = a - (b - a); pt = -(t1 - t0)
	if i + 2 < n: pb = KEYS[i + 2][col]; qt = float(KEYS[i + 2][0]) - t0
	else: pb = b + (b - a); qt = 2.0 * (t1 - t0)
	return a.cubic_interpolate_in_time(b, pa, pb, (t - t0) / (t1 - t0), t1 - t0, pt, qt)
## the toy's turn at u: its +y the ruler's way, its -x its printed face's
static func swing_basis(u: float) -> Basis:
	var y := _key(u, 2).normalized(); var x := -_key(u, 3); x = (x - y * x.dot(y)).normalized(); return Basis(x, y, x.cross(y))
## [where the toy is (your fist), its turn (Euler, as main sets the view's)]
static func swing(u: float) -> Array: return [_key(u, 1), swing_basis(u).get_euler()]
## the forearm turned toward your elbow from your wrist, as the fist is at u (x_scale: main's for a narrow screen)
static func pose(g: Node3D, u: float, x_scale := 1.0) -> void:
	var b := swing_basis(u); var p := _key(u, 1); p.x *= x_scale
	var wv := p + b * W0; var d := b.inverse() * (ELBOW - wv).normalized()
	var up := Vector3.RIGHT if absf(d.x) < 0.9 else Vector3.UP
	var arm: Node3D = g.get_node("arm"); arm.transform = Transform3D(Basis.looking_at(d, up), W0)
