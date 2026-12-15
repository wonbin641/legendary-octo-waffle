class_name FxLayer
extends RefCounted
## The toy room's effects that the screen moves by itself (Fx: the bottle rockets' smoke and sparks, the peonies' stars
## and their glitter, the toy flamethrower's fire). Each kind is a ring of places in a few blocks: a mesh made once, with a few quads for each place
## of a block (drawn once for each block), and a picture of numbers, a row a place, saying when the thing there was let go,
## where, how fast, for how long, and how it looks. The shader works out from those and the effects' clock (now) where it is
## and how it looks, as Fx worked it out a step at a time before (the same drag, rise and fall, growth, fading and flicker,
## closed form), so nothing is moved or made again each frame: a new thing writes its row (the oldest giving its place to
## it), the picture goes to the screen again that frame, and a block is drawn only while something of it is still alive.
## (Godot only, 1.45.0: drawn a frame at a time by GDScript, a peony cost about 4 ms a frame.)

var kind: String
var per: int          # places in a block
var blocks: int
var cap: int
var img: Image        # the numbers: four to a texel, `texels` texels a place, a place a row
var tex: ImageTexture
var nodes: Array = []   # each block's [mixed MeshInstance3D, added MeshInstance3D (or null)]
var mats: Array = []    # ...and their materials
var b_until := PackedFloat64Array()   # when the last thing of each block is gone (the block is drawn till then)
var die := PackedFloat64Array()       # when each place's thing is gone
var head := 0
var dirty := false
var latest := -1.0                    # the latest of b_until
var on := false                       # some block drawn now

const TEXELS := {"puff": 5, "spark": 2, "star": 4, "fire": 4}
## the quads of a place: a puff one; a spark its streak (mixed) and its hot speck (added); a star its streak and head,
## GLITTER_N specks of glitter shed as it burns and four more where it burns out (mixed), its white-hot middle (added); a
## ball of fire its flame (mixed) and its glow (added)
static func roles(k: String) -> int:
	return 2 + Fx.GLITTER_N + 4 if k == "star" else 1
static func adds(k: String) -> bool:
	return k != "puff"

func _init(k: String, per_block: int, n_blocks: int, parent: Node3D, sort: float) -> void:
	kind = k; per = per_block; blocks = n_blocks; cap = per * blocks
	img = Image.create(TEXELS[k], cap, false, Image.FORMAT_RGBAF); img.fill(Color(0, 0, 0, 0))   # (nothing let go: gone at once)
	tex = ImageTexture.create_from_image(img)
	b_until.resize(blocks); b_until.fill(-1.0); die.resize(cap); die.fill(0.0)
	for b in blocks:
		var pair := []; var mpair := []
		for add in [false, true]:
			if add and not adds(k): pair.push_back(null); mpair.push_back(null); continue
			var mi := MeshInstance3D.new(); mi.mesh = _mesh(per, 1 if add else roles(k)); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.custom_aabb = AABB(Vector3(-2000, -2000, -2000), Vector3(4000, 4000, 4000))   # (never culled: where it is, the shader says)
			mi.sorting_offset = sort + (0.01 if add else 0.0)   # (laid over the smoke, the added light over the rest, as Fx drew them)
			var m := ShaderMaterial.new(); m.shader = _shader(k, add)
			m.set_shader_parameter("data", tex); m.set_shader_parameter("tex", Fx._fire_tex() if k == "fire" else Fx._bursts_tex()); m.set_shader_parameter("base", b * per); m.set_shader_parameter("now", 0.0)
			mi.material_override = m; mi.visible = false; parent.add_child(mi)
			pair.push_back(mi); mpair.push_back(m)
		nodes.push_back(pair); mats.push_back(mpair)

## the next place in the ring (the oldest thing gives it up)
func take() -> int:
	var s := head; head = (head + 1) % cap
	return s

## a thing let go into place s: its numbers (a Color a texel), and when the last of it is gone
func put(s: int, row: Array, gone: float) -> void:
	for x in row.size(): img.set_pixel(x, s, row[x])
	die[s] = gone; var b := s / per
	b_until[b] = maxf(b_until[b], gone); latest = maxf(latest, gone); dirty = true

## each block drawn while something of it is alive, as it is at now (its numbers sent to the screen if changed)
func show(now: float) -> void:
	if dirty: tex.update(img); dirty = false
	on = false
	for b in blocks:
		var o := b_until[b] > now; on = on or o
		for i in 2:
			var mi: MeshInstance3D = nodes[b][i]
			if mi == null: continue
			mi.visible = o
			if o: (mats[b][i] as ShaderMaterial).set_shader_parameter("now", now)

## something to show or to hide
func busy(now: float) -> bool:
	return dirty or on or latest > now

## how many things are alive at now
func alive(now: float) -> int:
	var n := 0
	for d in die:
		if d > now: n += 1
	return n

## [some mixed block drawn, some added block drawn]
func shown() -> Array:
	var r := [false, false]
	for pair: Array in nodes:
		for i in 2:
			if pair[i] != null and (pair[i] as MeshInstance3D).visible: r[i] = true
	return r

## every block drawn for a moment with nothing in it (its shaders made ready now, not at the first rocket)
func warm(now: float) -> void:
	b_until.fill(maxf(latest, now + 0.1)); latest = maxf(latest, now + 0.1)

## all gone
func reset() -> void:
	img.fill(Color(0, 0, 0, 0)); tex.update(img); die.fill(0.0); b_until.fill(-1.0); head = 0; dirty = false; latest = -1.0; on = false
	for pair: Array in nodes:
		for mi in pair:
			if mi != null: (mi as MeshInstance3D).visible = false

## a block's mesh: for each place and each of its quads, four corners that say only which place (x), which quad (y) and
## which corner (z) they are; the shader puts them where they belong
static var _meshes := {}
static func _mesh(n_places: int, n_roles: int) -> ArrayMesh:
	var key := Vector2i(n_places, n_roles)
	if not _meshes.has(key):
		var q := n_places * n_roles; var vx := PackedVector3Array(); vx.resize(q * 4); var ix := PackedInt32Array(); ix.resize(q * 6); var i := 0
		for s in n_places:
			for r in n_roles:
				var o := i * 4; var b := i * 6
				vx[o] = Vector3(s, r, 0); vx[o + 1] = Vector3(s, r, 1); vx[o + 2] = Vector3(s, r, 2); vx[o + 3] = Vector3(s, r, 3)
				ix[b] = o; ix[b + 1] = o + 1; ix[b + 2] = o + 2; ix[b + 3] = o; ix[b + 4] = o + 2; ix[b + 5] = o + 3
				i += 1
		var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = vx; arr[Mesh.ARRAY_INDEX] = ix
		var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); _meshes[key] = m
	return _meshes[key]

## the shader for a kind, mixed or added: on the compatibility renderer as Fx's material drew them (vertex colours over
## its picture, laid over or added); on Forward+ mixed in as shown, as Gfx.see_through does
static var _shaders := {}
static func _shader(k: String, add: bool) -> Shader:
	var key := "%s %s %s" % [k, add, Gfx.fplus]
	if not _shaders.has(key):
		var defs := "#define %s\n" % k.to_upper()
		if add: defs += "#define ADD\n"
		if Gfx.fplus: defs += "#define FPLUS\n" + ("#define SHOWN_ADD\n" if add else "")
		var code := SHADER.replace("$BLEND", "blend_add" if add else "blend_mix").replace("$DEFS", defs).replace("$SHOWN", Gfx.SHOWN_GLSL if Gfx.fplus else "")
		var n := {"PX": Fx.PX, "PW": 1.0 / (1 + Fx.PUFF_KINDS), "PUFF_DRAG": Fx.PUFF_DRAG, "PUFF_RISE": Fx.PUFF_RISE, "SPARK_DRAG": Fx.SPARK_DRAG,
			"SPARK_GRAV": Fx.SPARK_GRAV, "PEONY_DRAG": Fx.PEONY_DRAG, "PEONY_GRAV": Fx.PEONY_GRAV, "STAR_TAIL": Fx.STAR_TAIL, "STAR_W": Fx.STAR_W,
			"STAR_HEAD": Fx.STAR_HEAD, "GLITTER_DT": Fx.GLITTER_DT, "GLITTER_W": Fx.GLITTER_W, "GLITTER_LX": Fx.GLITTER_LIFE.x,
			"GLITTER_LS": Fx.GLITTER_LIFE.y - Fx.GLITTER_LIFE.x, "GLIT_DRAG": Fx.GLIT_DRAG, "GLIT_GRAV": Fx.GLIT_GRAV, "END_LX": Fx.END_LIFE.x,
			"END_LS": Fx.END_LIFE.y - Fx.END_LIFE.x, "FIRE_DRAG": Fx.TORCH_DRAG, "FIRE_RISE": Fx.TORCH_RISE, "FIRE_GO": Fx.TORCH_GO,
			"FW": 1.0 / (1 + Fx.FIRE_KINDS)}
		for nm: String in n: code = code.replace("$" + nm, "%.6f" % float(n[nm]))
		code = code.replace("$STAR_GOLD", "%.6f, %.6f, %.6f" % [Fx.STAR_GOLD.r, Fx.STAR_GOLD.g, Fx.STAR_GOLD.b]).replace("$GLITTER_N", str(Fx.GLITTER_N))
		var sh := Shader.new(); sh.code = code; _shaders[key] = sh
	return _shaders[key]

const SHADER := """
shader_type spatial;
render_mode unshaded, $BLEND, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled, skip_vertex_transform;
$DEFS
uniform sampler2D data : filter_nearest, repeat_disable;
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_enable, hint_default_white;
uniform float now;
uniform int base;
$SHOWN
#if defined(FIRE) && !defined(ADD)
varying float fire_k;
// the fire's colour (as shown) by how far it has burnt: white-hot, pale yellow, orange, red, then smoke
vec3 fire_col(float k) {
	vec3 c = mix(vec3(1.0, 0.97, 0.86), vec3(1.0, 0.88, 0.56), smoothstep(0.0, 0.3, k));
	c = mix(c, vec3(1.0, 0.62, 0.22), smoothstep(0.28, 0.5, k));
	c = mix(c, vec3(0.92, 0.35, 0.08), smoothstep(0.5, 0.68, k));
	c = mix(c, vec3(0.42, 0.12, 0.05), smoothstep(0.68, 0.84, k));
	return mix(c, vec3(0.13, 0.12, 0.11), smoothstep(0.84, 0.97, k));
}
#endif
vec4 dat(int slot, int k) { return texelFetch(data, ivec2(k, slot), 0); }
// where a thing let go at p with velocity v is t seconds on, slowed by its drag d and pulled down by g
vec3 fall(vec3 p, vec3 v, float d, float g, float t) {
	float e = (1.0 - exp(-d * t)) / d;
	return p + v * e - vec3(0.0, g * (t - e) / d, 0.0);
}
float rnd(float s, float n) { return fract(sin(s * 91.345 + n * 7.137) * 43758.5453); }
void vertex() {
	int slot = base + int(VERTEX.x + 0.5); int role = int(VERTEX.y + 0.5); int corner = int(VERTEX.z + 0.5);
	float sx = (corner == 1 || corner == 2) ? 1.0 : -1.0; float sy = corner >= 2 ? 1.0 : -1.0;
	vec3 eye = INV_VIEW_MATRIX[3].xyz; vec3 bx = INV_VIEW_MATRIX[0].xyz; vec3 by = INV_VIEW_MATRIX[1].xyz;
	bool live = true; bool strip = false; vec3 p = vec3(0.0); vec3 a = vec3(0.0); vec3 hx = bx; vec3 hy = by; float w = 0.0;
	vec4 c0 = vec4(0.0); vec4 c1 = vec4(0.0); float part = 1.0; float cell = 0.0;
#ifdef PUFF
	// the smoke: drifting, rising a little, spreading, turning and thinning; thin seen along the trail, and right in front of you
	vec4 d0 = dat(slot, 0); vec4 d1 = dat(slot, 1); vec4 d2 = dat(slot, 2); vec4 d3 = dat(slot, 3); vec4 d4 = dat(slot, 4);
	float age = now - d0.w; float k = age / max(d1.w, 1e-6); float tt = max(age, 0.0);
	live = age >= 0.0 && k < 1.0; k = clamp(k, 0.0, 1.0);
	p = fall(d0.xyz, d1.xyz, $PUFF_DRAG, -$PUFF_RISE, tt);
	w = mix(d2.w, d3.x, 1.0 - (1.0 - k) * (1.0 - k));
	float thick = d3.w * pow(1.0 - k, 1.3) * min(1.0, tt * 12.0);
	if (dot(d2.xyz, d2.xyz) > 0.0) {
		vec3 to = p - eye; float dl = length(to);
		thick *= clamp(1.0 - pow(min(abs(dot(to, d2.xyz)) / max(dl, 0.001), 1.0), 6.0), 0.025, 1.0) * smoothstep(0.5, 2.0, dl);
	}
	live = live && thick > 0.008;
	float tn = d3.y + tt * d3.z; float cs = cos(tn); float sn = sin(tn);
	hx = (bx * cs + by * sn) * d4.z; hy = by * cs - bx * sn;
	float g = d4.x; c0 = vec4(0.9 * g, 0.9 * g, 0.92 * g, thick); c1 = vec4(g, g, g, thick); part = 2.0 + d4.y;
#endif
#ifdef SPARK
	// a spark off a rocket's tail: a short streak of orange fire, a hot speck at its head (added), falling and slowing
	vec4 d0 = dat(slot, 0); vec4 d1 = dat(slot, 1);
	float age = now - d0.w; float u = age / max(d1.w, 1e-6); float tt = max(age, 0.0);
	live = age >= 0.0 && u < 1.0; u = clamp(u, 0.0, 1.0);
	p = fall(d0.xyz, d1.xyz, $SPARK_DRAG, $SPARK_GRAV, tt);
	float dk = exp(-$SPARK_DRAG * tt);
	vec3 v = d1.xyz * dk - vec3(0.0, $SPARK_GRAV / $SPARK_DRAG * (1.0 - dk), 0.0);
	float de = distance(eye, p); float near = smoothstep(0.8, 2.5, de);
	live = live && near > 0.0;
#ifdef ADD
	w = max(0.04, de * $PX * 2.5); c0 = vec4(1.0, 0.85, 0.55, 0.8 * (1.0 - u) * near); c1 = c0; part = 1.0;
#else
	strip = true; a = p - v * 0.05; w = max(0.04, de * $PX * 1.8);
	c0 = vec4(1.0, 0.45, 0.1, 0.0); c1 = vec4(1.0, mix(0.85, 0.5, u), mix(0.45, 0.15, u), (1.0 - u * u) * near); part = 0.0;
#endif
#endif
#ifdef STAR
	// a peony's star: flung out, slowing and drooping, its streak of gold and its coloured head that flickers as it burns out
	vec4 d0 = dat(slot, 0); vec4 d1 = dat(slot, 1); vec4 d2 = dat(slot, 2); vec4 d3 = dat(slot, 3);
	float age = now - d0.w; float life = max(d1.w, 1e-6); vec3 col = d2.rgb; float s = d3.x;
#ifdef ADD
	bool head = true;
#else
	bool head = role < 2;
#endif
	if (head) {
		live = age >= 0.0 && age < life;
		float tt = clamp(age, 0.0, life); float k = tt / life; float fade = 1.0 - k * k;
		if (k > 0.6 && (int(tt * 24.0) + int(d3.y + 0.5)) % 3 == 0) fade *= 0.35;
		p = fall(d0.xyz, d1.xyz, $PEONY_DRAG, $PEONY_GRAV, tt);
		float hw = max($STAR_HEAD * (1.0 - 0.45 * k), distance(eye, p) * $PX * 7.0);
#ifdef ADD
		w = hw * 0.38; c0 = vec4(mix(col, vec3(1.0), 0.6), 0.85 * fade); c1 = c0; part = 1.0;
#else
		if (role == 0) {
			strip = true; a = fall(d0.xyz, d1.xyz, $PEONY_DRAG, $PEONY_GRAV, max(0.0, tt - $STAR_TAIL)); w = max($STAR_W, distance(eye, p) * $PX * 3.0);
			c0 = vec4($STAR_GOLD, 0.7 * fade); c1 = vec4(mix(col, vec3(1.0), 0.15), fade); part = 0.0;
		} else {
			w = hw; c0 = vec4(col, fade); c1 = c0; part = 1.0;
		}
#endif
	} else {
		// its glitter: a speck shed every GLITTER_DT while it burns (every other star: a clock below nothing has none), and
		// four where it burns out; each let go where the star was then, falling, slowing and twinkling
		float j; float tb; float gl; vec3 v0;
		if (role < 2 + $GLITTER_N) {
			j = float(role - 2); tb = d2.w + $GLITTER_DT * j; gl = $GLITTER_LX + $GLITTER_LS * fract(s + j * 0.618034);
			v0 = vec3(rnd(s, j) * 0.6 - 0.3, rnd(s, j + 20.0) * 0.5 - 0.2, rnd(s, j + 40.0) * 0.6 - 0.3);
			live = d2.w >= 0.0 && tb < life;
		} else {
			j = float(role - 2 - $GLITTER_N); tb = life; gl = $END_LX + $END_LS * fract(s * 1.37 + j * 0.7548777 + 0.31);
			v0 = vec3(rnd(s, j + 60.0) * 2.0 - 1.0, rnd(s, j + 80.0) * 1.6 - 0.6, rnd(s, j + 100.0) * 2.0 - 1.0) * 1.1;
		}
		float ag = age - tb; float u = ag / gl;
		live = live && ag >= 0.0 && u < 1.0; u = clamp(u, 0.0, 1.0);
		p = fall(fall(d0.xyz, d1.xyz, $PEONY_DRAG, $PEONY_GRAV, tb), v0, $GLIT_DRAG, $GLIT_GRAV, max(ag, 0.0));
		float tw = 0.45 + 0.55 * abs(sin(ag * 31.0 + rnd(s, j + 120.0) * 6.2832));
		w = max($GLITTER_W * (1.0 - 0.5 * u), distance(eye, p) * $PX * 2.2); c0 = vec4(1.0, 0.8, 0.35, (1.0 - u * u) * tw); c1 = c0; part = 1.0;
	}
#endif
#ifdef FIRE
	// a ball of the toy flamethrower's fire: thrown out of the burner, slowing as it goes and rising, swelling (most of it
	// as it goes out) and turning as it burns; white-hot at first, its heart hotter than its edge, then yellow, orange,
	// red, and dark as it goes out (the fragment colours it, by fire_k); its glow (added) while it is young. Thin right in
	// front of you (it is let go there)
	vec4 d0 = dat(slot, 0); vec4 d1 = dat(slot, 1); vec4 d2 = dat(slot, 2); vec4 d3 = dat(slot, 3);
	float age = now - d0.w; float k = age / max(d1.w, 1e-6); float tt = max(age, 0.0);
	live = age >= 0.0 && k < 1.0; k = clamp(k, 0.0, 1.0);
	p = fall(d0.xyz, d1.xyz, $FIRE_DRAG, -$FIRE_RISE, tt);
	float gone = clamp((1.0 - exp(-$FIRE_DRAG * tt)) / max(1.0 - exp(-$FIRE_DRAG * d1.w), 1e-6), 0.0, 1.0);
	w = mix(d2.x, d2.y, clamp($FIRE_GO * (0.8 * gone + 0.2 * gone * gone) + (1.0 - $FIRE_GO) * pow(k, 1.5), 0.0, 1.0));
	float near = smoothstep(0.25, 0.9, distance(eye, p));
	float tn = d2.z + tt * d2.w; float cs = cos(tn); float sn = sin(tn);
	hx = (bx * cs + by * sn) * d3.y; hy = by * cs - bx * sn;
#ifdef ADD
	float g = (1.0 - smoothstep(0.08, 0.6, k)) * near; live = live && g > 0.003;
	w *= 1.1; c0 = vec4(1.0, 0.6, 0.25, 0.3 * g); c1 = c0; cell = 0.0;
#else
	float al = (1.0 - smoothstep(0.72, 1.0, k)) * min(1.0, tt * 40.0) * near;
	live = live && al > 0.004;
	fire_k = k; c0 = vec4(1.0, 1.0, 1.0, al); c1 = c0; cell = 1.0 + d3.x;
#endif
#endif
	vec3 wp;
	if (strip) {   // from a to p (its head), w wide, turned to face you
		vec3 along = p - a; vec3 side = cross(along, eye - p);
		side = (dot(side, side) > 1e-12 ? normalize(side) : bx) * (w * 0.5);
		vec3 tip = p + (dot(along, along) > 1e-12 ? normalize(along) * (w * 0.5) : vec3(0.0));
		wp = (sy < 0.0 ? a : tip) + side * sx;
	} else {   // a square w wide facing you (turned by hx, hy)
		wp = p + (hx * sx + hy * sy) * (w * 0.5);
	}
	// the picture's parts, across: the soft line, the round speck (half as wide each), the puffs
	float u0 = part < 1.5 ? part * 0.5 * $PW : (part - 1.0) * $PW;
	float u1 = u0 + (part < 1.5 ? 0.5 * $PW : $PW);
#ifdef FIRE
	u0 = cell * $FW; u1 = u0 + $FW;   // (the fire's own pictures: its glow, its balls)
#endif
	UV = vec2(sx < 0.0 ? u0 : u1, sy < 0.0 ? 1.0 : 0.0);
	COLOR = sy < 0.0 ? c0 : c1;
#ifndef FPLUS
	if (!OUTPUT_IS_SRGB) {
		COLOR.rgb = mix(pow((COLOR.rgb + vec3(0.055)) * (1.0 / (1.0 + 0.055)), vec3(2.4)), COLOR.rgb * (1.0 / 12.92), lessThan(COLOR.rgb, vec3(0.04045)));
	}
#endif
	VERTEX = live ? (VIEW_MATRIX * vec4(wp, 1.0)).xyz : vec3(0.0, 0.0, 2.0);   // (gone, or not yet: behind you, of no size)
}
void fragment() {
	vec4 tx = texture(tex, UV); vec4 col = COLOR;
#if defined(FIRE) && !defined(ADD)
	// a ball of fire: its colour by how far it has burnt, its heart (the picture's heat) younger than its edge; the
	// picture gives only how thick it is, not its light
	col.rgb = fire_col(clamp(fire_k + (1.0 - tx.r) * 0.34 - 0.06, 0.0, 1.0)); tx.rgb = vec3(1.0);
#ifndef FPLUS
	if (!OUTPUT_IS_SRGB) {
		col.rgb = mix(pow((col.rgb + vec3(0.055)) * (1.0 / (1.0 + 0.055)), vec3(2.4)), col.rgb * (1.0 / 12.92), lessThan(col.rgb, vec3(0.04045)));
	}
#endif
#endif
#ifdef FPLUS
	vec4 c = tx * vec4(mix(col.rgb / 12.92, pow((col.rgb + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), col.rgb)), col.a);
	if (c.a <= 0.0) discard;
	vec4 s = shown(sh_show(c.rgb), min(c.a, 1.0), SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX); ALBEDO = s.rgb; ALPHA = s.a;
#else
	vec4 t = tx * col;
	ALBEDO = t.rgb; ALPHA = t.a;
#endif
}
"""
