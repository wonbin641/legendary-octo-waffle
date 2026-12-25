class_name WarSeaArt
## The ships of stage 8's war ((다음 버전), the owner's pick: "상륙작전과 해군"), at a toy's size as the rest of WarArt: each looks to -z, its
## waterline on y 0 (what comes ashore stands on y 0). side: 0 the South's (grey), 1 the North's (green-grey). WarArt.mesh makes and keeps them.
##   ddg, frig, fast   a destroyer, the North's frigate, a fast boat; ddg_t, frig_t: the gun on the foredeck, which is aimed
##   lph, lst          the ships a landing comes from: one with a flat deck and helicopters, two that carry tanks
##   kaav, lcac        what goes ashore: an armoured boat on tracks with a squad in it, a hovercraft with a tank

const NAMES := ["ddg", "ddg_t", "frig", "frig_t", "fast", "lph", "lst", "kaav", "lcac"]
const HULL := ["8e979e", "717d72"]; const DECK := ["5d666c", "7a4a3c"]; const LIGHT := ["a9b1b6", "8b9688"]

## a ship's body: l long, w wide, its deck h over the water, higher toward the bow by up; full: how far aft it is as wide as it gets
static func body(k: ArtKit, side: int, l: float, w: float, h: float, up := 0.16, full := 0.42, stern := 0.86) -> void:
	var rings := []; var left := PackedVector3Array(); var right := PackedVector3Array()
	for i in 13:
		var t := i / 12.0; var a := clampf(t / full, 0.0, 1.0); var q := w * 0.5 * maxf(0.03, sin(a * PI * 0.5) ** 0.8) * lerpf(1.0, stern, smoothstep(0.7, 1.0, t)); var y := h + up * (1.0 - a) ** 2.0; var z := (t - 0.5) * l; var rake := (1.0 - a) ** 2.0 * h * 0.9
		rings.push_back(PackedVector3Array([Vector3(-q, y, z), Vector3(-q * 0.74, 0.0, z + rake), Vector3(-q * 0.4, -0.4, z + rake * 1.6), Vector3(q * 0.4, -0.4, z + rake * 1.6), Vector3(q * 0.74, 0.0, z + rake), Vector3(q, y, z)]))
		left.push_back(Vector3(-q * 0.93, y + 0.006, z)); right.push_back(Vector3(q * 0.93, y + 0.006, z))
	k.paint(HULL[side], 0.2, 0.6); k.grid(rings, true, false); k.cap(rings[0], Vector3(0, 0, l)); k.cap(rings[12], Vector3(0, 0, -l)); k.paint(DECK[side], 0.0, 0.9); k.sheet([left, right], Vector3.UP)
static func box(k: ArtKit, x: float, y: float, z: float, w: float, h: float, d: float) -> void: WarArt.box(k, x, y, z, w, h, d)
## a house on the deck, narrower at its top: its foot at y
static func house(k: ArtKit, y: float, z: float, w: float, h: float, d: float, lean := 0.8, x := 0.0) -> void:
	var rows := []
	for q: Array in [[0.0, 1.0], [h, lean]]: var a := w * 0.5 * float(q[1]); var b := d * 0.5 * lerpf(1.0, float(q[1]), 0.7); rows.push_back(PackedVector3Array([Vector3(x - a, y + q[0], z - b), Vector3(x + a, y + q[0], z - b), Vector3(x + a, y + q[0], z + b), Vector3(x - a, y + q[0], z + b)]))
	k.grid(rows, true, false); k.cap(rows[1], Vector3(x, y, z))
static func glass(k: ArtKit, y: float, z: float, w: float, h := 0.07, x := 0.0) -> void: k.paint("1d2a33", 0.4, 0.15); box(k, x, y, z, w, h, 0.02)
static func mast(k: ArtKit, y: float, z: float, h: float, x := 0.0) -> void:
	house(k, y, z, 0.2, h * 0.7, 0.24, 0.35, x); k.paint("4a5257", 0.3, 0.6); box(k, x, y + h * 0.55, z, 0.42, 0.025, 0.03); box(k, x, y + h * 0.72, z, 0.3, 0.025, 0.03); k.at(Vector3(x, y + h * 0.7, z)); k.cyl(0.02, 0.008, h * 0.45, 5); k.pop()
	k.paint("dfe4e6", 0.1, 0.5); k.ball(Vector3(x, y + h * 0.42, z - 0.13), Vector3.ONE * 0.06, 7, 5)
static func flag_mark(k: ArtKit, side: int, x: float, y: float, z: float, s := 0.2) -> void: k.paint(WarArt.MARK[side], 0.0, 0.7); box(k, x, y, z, s, 0.03, s)
static func heli(k: ArtKit, at: Vector3) -> void:
	k.paint("4c5a42", 0.1, 0.7); k.ball(at + Vector3(0, 0.13, -0.08), Vector3(0.1, 0.1, 0.24), 8, 6); box(k, at.x, at.y + 0.16, at.z + 0.3, 0.04, 0.05, 0.4); box(k, at.x, at.y + 0.22, at.z + 0.48, 0.02, 0.16, 0.08); k.paint("20231f", 0.0, 0.8)
	for r: float in [0.5, 2.07]: k.at(at + Vector3(0, 0.26, -0.06), Vector3(0, r, 0)); box(k, 0, 0, 0, 0.9, 0.012, 0.04); k.pop()
	for s: float in [-0.09, 0.09]: box(k, at.x + s, at.y + 0.02, at.z - 0.06, 0.02, 0.03, 0.3)

static func make(k: ArtKit, name: String, side: int) -> void:
	match name:
		"ddg":
			body(k, side, 7.0, 0.98, 0.42); k.paint(LIGHT[side], 0.2, 0.55); house(k, 0.42, -0.75, 0.86, 0.46, 1.5, 0.78); house(k, 0.88, -1.0, 0.6, 0.22, 0.7, 0.8); house(k, 0.42, 1.15, 0.78, 0.36, 1.3, 0.85); glass(k, 1.0, -1.33, 0.5); mast(k, 1.08, -0.72, 0.95)
			k.paint(HULL[side], 0.2, 0.55); house(k, 0.42, 0.15, 0.42, 0.62, 0.46, 0.7); house(k, 0.78, 0.92, 0.4, 0.3, 0.42, 0.7); k.paint("26292b", 0.1, 0.9); box(k, 0, 1.05, 0.15, 0.26, 0.03, 0.28); box(k, 0, 1.09, 0.92, 0.24, 0.03, 0.26)
			k.paint("3d4549", 0.2, 0.7)   # (the cells its missiles stand in, before the bridge and aft)
			for a in 4:
				for b in 4: box(k, -0.21 + a * 0.14, 0.475, -1.98 + b * 0.13, 0.11, 0.02, 0.1)
				for b in 2: box(k, -0.21 + a * 0.14, 0.79, 1.42 + b * 0.13, 0.11, 0.02, 0.1)
			k.paint("e6ebed", 0.0, 0.8); k.at(Vector3(0, 0.432, 2.7)); k.torus(0.3, 0.014, 20, 4); k.pop(); box(k, 0, 0.436, 2.7, 0.2, 0.006, 0.04); for s: float in [-0.09, 0.09]: box(k, s, 0.436, 2.7, 0.03, 0.006, 0.26)
			for s: float in [-1.0, 1.0]: k.paint("d8dcde", 0.1, 0.5); box(k, s * 0.41, 0.52, 0.55, 0.08, 0.1, 0.4); k.at(Vector3(s * 0.24, 0.9, -1.12)); k.ball(Vector3.ZERO, Vector3(0.05, 0.07, 0.05), 7, 5); k.pop()
			flag_mark(k, side, 0, 1.12, -1.0, 0.24)
		"ddg_t", "frig_t":
			var s := 1.0 if name == "ddg_t" else 0.8; k.paint(LIGHT[side], 0.2, 0.5); k.at(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * s); house(k, 0.0, 0.05, 0.3, 0.2, 0.4, 0.6); k.paint("3c4246", 0.3, 0.5); k.at(Vector3(0, 0.12, -0.1), Vector3(-PI * 0.5 + 0.12, 0, 0)); k.cyl(0.024, 0.018, 0.62, 7); k.pop(); k.pop()
		"frig":
			body(k, side, 5.4, 0.78, 0.36, 0.14); k.paint(LIGHT[side], 0.15, 0.65); house(k, 0.36, -0.6, 0.62, 0.34, 1.2, 0.85); house(k, 0.70, -0.8, 0.44, 0.2, 0.5, 0.9); glass(k, 0.82, -1.04, 0.38); house(k, 0.36, 0.95, 0.5, 0.26, 0.9, 0.9); mast(k, 0.9, -0.55, 0.8)
			k.paint(HULL[side], 0.15, 0.7); house(k, 0.36, 0.25, 0.3, 0.62, 0.36, 0.8); k.paint("22221f", 0.0, 0.9); box(k, 0, 0.99, 0.25, 0.22, 0.03, 0.26); k.paint("5b6658", 0.2, 0.6)
			for s: float in [-1.0, 1.0]: k.at(Vector3(s * 0.25, 0.5, 0.42), Vector3(PI * 0.5 + 0.22, 0, 0)); k.cyl(0.075, 0.075, 0.66, 8); k.pop()
			k.paint(LIGHT[side], 0.15, 0.6); house(k, 0.36, 1.8, 0.26, 0.17, 0.3, 0.7); k.paint("3c4246", 0.3, 0.5); for s: float in [-0.05, 0.05]: k.at(Vector3(s, 0.47, 1.88), Vector3(PI * 0.5 - 0.15, 0, 0)); k.cyl(0.015, 0.012, 0.4, 5); k.pop()
			flag_mark(k, side, 0, 0.92, -0.8)
		"fast":
			body(k, side, 3.0, 0.56, 0.22, 0.12, 0.5); k.paint(LIGHT[side], 0.15, 0.6); house(k, 0.24, -0.1, 0.38, 0.24, 0.7, 0.75); glass(k, 0.40, -0.41, 0.26, 0.06); mast(k, 0.46, 0.1, 0.42); k.paint("3c4246", 0.3, 0.5); k.ball(Vector3(0, 0.3, -0.78), Vector3(0.09, 0.08, 0.11), 8, 5); k.at(Vector3(0, 0.33, -0.84), Vector3(-PI * 0.5 + 0.15, 0, 0)); k.cyl(0.013, 0.01, 0.34, 5); k.pop()
			k.paint("5b6658" if side else "c5cbce", 0.2, 0.6)
			for s: float in [-1.0, 1.0]: k.at(Vector3(s * 0.17, 0.3, 1.0), Vector3(-PI * 0.5 + 0.25, 0, 0)); k.cyl(0.062, 0.062, 0.6, 7); k.pop()
			flag_mark(k, side, 0, 0.49, -0.2, 0.15)
		"lph":
			body(k, side, 10.6, 1.62, 0.78, 0.0, 0.2, 0.96); k.paint("454c50", 0.0, 0.95); WarArt.plate(k, [Vector2(-0.62, -5.35), Vector2(0.55, -5.35), Vector2(0.98, -4.3), Vector2(0.98, 5.28), Vector2(-0.98, 5.28), Vector2(-0.98, -4.3)], 0.83, 0.07); k.paint("e6ebed", 0.0, 0.8)
			for z in range(-4, 5): box(k, -0.42, 0.868, z * 1.1, 0.04, 0.006, 0.62)
			for z: float in [-3.4, -1.3, 0.9, 3.0]: k.at(Vector3(-0.42, 0.868, z)); k.torus(0.36, 0.014, 18, 4); k.pop()
			k.paint(LIGHT[side], 0.2, 0.55); house(k, 0.86, 0.1, 0.42, 0.62, 2.7, 0.88, 0.7); house(k, 1.48, -0.55, 0.36, 0.26, 0.9, 0.85, 0.7); glass(k, 1.62, -1.0, 0.28, 0.08, 0.7); k.paint(HULL[side], 0.2, 0.6); house(k, 1.48, 0.62, 0.3, 0.42, 0.56, 0.75, 0.7); k.paint("26292b", 0.1, 0.9); box(k, 0.7, 1.91, 0.62, 0.2, 0.03, 0.36); mast(k, 1.72, -0.35, 0.95, 0.7)
			for z: float in [-3.4, -1.3, 0.9, 3.0]: heli(k, Vector3(-0.42, 0.87, z))
			k.paint("2f3639", 0.2, 0.7); box(k, 0, 0.36, 5.27, 1.1, 0.56, 0.06); flag_mark(k, side, 0.7, 1.76, -0.75, 0.24)
		"lst":
			body(k, side, 6.8, 1.12, 0.5, 0.18, 0.26, 0.95); k.paint(LIGHT[side], 0.2, 0.55); house(k, 0.5, 1.7, 0.96, 0.5, 1.5, 0.9); house(k, 1.0, 1.45, 0.7, 0.24, 0.8, 0.85); glass(k, 1.13, 1.06, 0.56); mast(k, 1.24, 1.55, 0.7); k.paint("2f3639", 0.2, 0.7); box(k, 0, 0.42, -2.98, 0.34, 0.46, 0.3)
			for q: Vector2 in [Vector2(-0.24, -1.5), Vector2(0.24, -1.5), Vector2(-0.24, -0.4), Vector2(0.24, -0.4)]: k.paint(WarArt.PAINT[side][0], 0.1, 0.8); box(k, q.x, 0.62, q.y, 0.34, 0.16, 0.8); box(k, q.x, 0.74, q.y + 0.05, 0.24, 0.1, 0.34); k.paint(WarArt.PAINT[side][1], 0.1, 0.8); box(k, q.x, 0.75, q.y - 0.3, 0.03, 0.03, 0.5)
			flag_mark(k, side, 0, 1.26, 1.4, 0.24)
		"kaav":   # (y 0: what its tracks stand on)
			WarArt.tracks(k, 0.25, 1.0, 0.2, 0.11); k.paint(WarArt.PAINT[side][0], 0.1, 0.8); WarArt.fin(k, [Vector2(-0.62, 0.36), Vector2(-0.5, 0.46), Vector2(0.55, 0.46), Vector2(0.58, 0.14), Vector2(-0.42, 0.1)], 0.0, 0.0, 0.46); k.paint(WarArt.PAINT[side][1], 0.1, 0.85); box(k, 0, 0.47, 0.2, 0.34, 0.02, 0.5)
			k.ball(Vector3(0.1, 0.5, -0.2), Vector3(0.09, 0.07, 0.09), 8, 5); k.paint("1d1d1b", 0.4, 0.5); k.at(Vector3(0.1, 0.52, -0.26), Vector3(-PI * 0.5, 0, 0)); k.cyl(0.012, 0.01, 0.24, 5); k.pop(); flag_mark(k, side, 0, 0.475, 0.22, 0.16)
		"lcac":
			k.paint("1f2122", 0.0, 0.95); var l := PackedVector2Array()
			for q: Array in [[0.0, 0.0], [0.16, 0.1], [0.1, 0.26], [0.0, 0.3]]: l.push_back(Vector2(q[0], q[1]))
			var rings := []; for q in l: rings.push_back(PackedVector3Array([Vector3(-0.55 - q.x, q.y, -1.15 - q.x), Vector3(0.55 + q.x, q.y, -1.15 - q.x), Vector3(0.72 + q.x, q.y, -0.9), Vector3(0.72 + q.x, q.y, 1.2 + q.x), Vector3(-0.72 - q.x, q.y, 1.2 + q.x), Vector3(-0.72 - q.x, q.y, -0.9)]))
			k.grid(rings, true, false); k.paint("5d666c", 0.1, 0.85); box(k, 0, 0.31, 0.02, 1.4, 0.05, 2.4); k.paint(LIGHT[side], 0.2, 0.55)
			for s: float in [-1.0, 1.0]:
				k.paint(LIGHT[side], 0.2, 0.55); box(k, s * 0.6, 0.42, 0.0, 0.2, 0.2, 1.7); k.paint(HULL[side], 0.2, 0.6); k.at(Vector3(s * 0.42, 0.68, 0.98), Vector3(PI * 0.5, 0, 0)); k.torus(0.25, 0.045, 16, 6); k.pop(); k.paint("2a2d2f", 0.2, 0.6)
				for r: float in [0.4, 1.97]: k.at(Vector3(s * 0.42, 0.68, 0.98), Vector3(0, 0, r)); box(k, 0, 0, 0, 0.46, 0.05, 0.02); k.pop()
			k.paint(LIGHT[side], 0.2, 0.55); box(k, 0.6, 0.6, -0.62, 0.22, 0.18, 0.34); glass(k, 0.62, -0.8, 0.18, 0.08, 0.6); flag_mark(k, side, -0.6, 0.535, -0.5, 0.17)

## the white water behind what goes over the sea: a sheet a metre square (x across, z from its bow back), broken up by noise, no edge
## of it to be seen. Its strength is the instance's own (alpha)
const WAKE := """
shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, shadows_disabled;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable; uniform float now = 0.0; uniform float light = 0.8; varying vec3 wp; varying float k;
%s
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; k = COLOR.a; }
void fragment() {
	float along = UV.y; float x = abs(UV.x * 2.0 - 1.0); float n = texture(noise_tex, wp.xz * 0.55 + now * 0.02).b * 0.55 + texture(noise_tex, wp.xz * 1.6 - now * 0.03).b * 0.45;
	float arm = 1.0 - smoothstep(0.0, 0.22, abs(x - mix(0.12, 0.86, along))); float mid = (1.0 - smoothstep(0.1, 0.55, x)) * (1.0 - along);
	float foam = max(arm * (1.0 - along * 0.8), mid * 0.95) * k; if (foam < n * 0.95 || k < 0.03) discard;
	ALBEDO = albedo_of(vec3(0.70, 0.77, 0.79) * light);
}
"""
