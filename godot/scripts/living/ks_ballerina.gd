class_name KsBallerina
extends KsBase
## 오르골 발레리나 (1.90.0, the owner's guide §6.9). A silver music box 2.8 m across (d9d4cc: bun feet, a moulded plinth,
## engraved double borders, slim pilasters at its corners, a beaded cartouche on its front with a porcelain rose on pink
## enamel, scrolls either side), lined with purple velvet; its lid stands open behind, an oval mirror in a beaded frame in
## its velvet lining, a cameo rose on its top. On a round silver stage in the velvet, on a coiled spring, its dancer (2.6 m,
## porcelain): a pink tutu of seven layers of net (f3a6c0) with little roses round its waist, a satin bodice with a gold
## edge, pink tights and pointe shoes with crossed ribbons, one leg en pointe and one drawn up to its knee (passé), arms
## round over her head (fifth position), dark hair in a bun under a little gold tiara. She turns once every SPIN_BARS bars;
## the brass wind-up key behind the box turns slowly.
## Her rule: she is the music. The music's box layer swells the nearer the nearest of them is (music_of: Music's ctx.box_d,
## box_n), and the toys within AURA_R of her on the floor plan (she stands on furniture) are quicker (LivingFoes.tick: x1.25
## and a fifth less rest between moves, a warning still >= 0.75 bar): a faint pink ring on the floor shows how far her music
## reaches, pink sparkles circle the toys it quickens. Awake, she turns her box to you, and every 2-4 bars her mirror finds
## you: its lid tips to aim it, a gold glint grows on it for 0.75 bar (toy_bal_shimmer) and on the downbeat it flashes
## (toy_bal_glint): within GLINT.range, the mirror turned to you and you looking within GLINT.cone of her, you are dazzled
## GLINT.blind s (LivingFoes.dazzle: never two within 3 s; Hud draws it). 60 damage within a second shuts her lid for 2
## bars (x0.1; the dancer pressed down under it; it opens on a downbeat and she springs up); the key behind is the answer:
## three hits on it wind her down for 4 bars (she slows to a stop and droops, no music from her, no glint, x2; the lid
## stays open: no spring left to slam it), then she winds herself up again (its ratchet clicking).
## Broken, her spring snaps and she topples across the velvet; the box runs down (toy_bal_rundown: its notes further and
## further apart, the last only half plucked), its key slowing to a stop.

const AURA_R := 14.0                  # foes in it: speed x1.25, the rest between their verbs x0.8 (telegraphs stay >= 0.75 bar)
const LID_SHUT := {"after": 60.0, "bars": 2}   # 60 damage within 1 s shuts the lid for 2 bars (x0.1), it opens on a downbeat
const KEY_HITS := 3                   # 3 hits on the key: she winds down for 4 bars (aura off, no glint, she takes x2), then winds up
const WOUND := {"bars": 4, "mult": 2.0}
const GLINT := {"range": 24.0, "cone": 40.0, "blind": 1.2}   # the mirror finds you; blinds only if you look within 40 deg of her
const GLINT_REST := [2.0, 4.0]        # bars between two of her glints (never more than one a 2 bars)
const MIRROR_FACE := 70.0             # degrees: it dazzles only turned this near to your eye (you behind her box: never)
const PARTS := [
	{"id": "dancer", "o": Vector3(0, 2.5, 0), "o2": Vector3(0, 4.15, 0), "r": 0.6, "mult": 1.0, "weak": false},   # (off while the lid is shut)
	{"id": "box", "o": Vector3(0, 0.9, 0), "r": 1.3, "mult": 0.5, "weak": false},
	{"id": "lid", "o": Vector3(0, 2.62, -1.42), "r": 1.1, "mult": 0.1, "weak": false},   # (follows the lid: covers the dancer while shut)
	{"id": "key", "o": Vector3(0, 1.0, -1.55), "r": 0.3, "mult": 3.0, "weak": true},
]
const BOX_MULT := 0.5; const SHUT_MULT := 0.1

const W := 2.8; const D := 2.2         # the box across and deep
const BODY_H := 1.55                   # its rim's top (the lid's hinge)
const FOOT := 0.14                     # its bun feet
const LID_T := 0.2
const OPEN_A := -1.86                  # the lid open: up and a little back (radians about its hinge)
const AIM_A := [-2.0, -1.4]            # ...tipped to aim the mirror at you (no lower: it would meet her tutu)
const STAGE_Y := BODY_H - 0.045        # the velvet's top: her round stage stands on it
const POLE_L := 0.36                   # her spring
const TOE := 0.06 + POLE_L             # her toe over the stage
const KEY_Y := 1.0                     # the key's shaft out of the back
const MIRROR_O := Vector3(0.0, -0.04, D * 0.5)   # the mirror's middle in the lid's frame (its face toward -y: forward, open)
const SPIN_BARS := 2.0                 # she turns once each this many bars
const TURN := 0.9; const TURN_GLINT := 4.0   # rad/s her box turns to you (awake; aiming its mirror)
const KEY_SPIN := 0.9                  # rad/s its key turns as it plays
const NECK_Y := 1.98                   # (her frame: her toe at 0, she faces +z)
const SHOULDER := Vector3(0.15, 1.79, 0.0)
const TUTU_Y := 1.31
const SPARKLES := 96                   # the pink sparkles round the toys her music quickens, at most (three a toy)

const SILVER := "d9d4cc"; const SILVER_DK := "a8a197"; const VELVET := "5b2a6e"; const PINK := "f3a6c0"; const PINK_LT := "f8c6d6"
const PINK_DK := "dc7896"; const ENAMEL := "e98aa8"; const TIGHTS := "f1cbc4"; const SATIN := "f5b3c6"; const SKIN := "f8e9e0"
const HAIR := "3b2418"; const LIP := "c64e60"; const MIRROR := "dde6ee"; const PORCELAIN := "faf5ef"; const LEAF := "6f9a5a"
const BRASS := KeepsakeArt.BRASS; const GOLD := KeepsakeArt.GOLD; const INK := KeepsakeArt.INK

const RING := """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform vec3 col = vec3(0.9, 0.38, 0.5);
uniform float k = 0.0;
varying vec2 q;
void vertex() { q = UV * 2.0 - 1.0; }
void fragment() {
	float r = length(q);
	float band = smoothstep(0.9, 0.95, r) * (1.0 - smoothstep(0.982, 1.0, r));
	float ang = atan(q.x, q.y);
	float beads = 0.45 + 0.55 * smoothstep(0.2, 0.95, sin(ang * 36.0 - TIME * 0.9));
	float fill = (1.0 - smoothstep(0.86, 0.94, r)) * (0.025 + 0.02 * smoothstep(0.5, 0.94, r));
	ALBEDO = col * (band * beads * 0.5 + fill) * k;
}
"""

static var _G: Node3D = null           # the room's effects (LivingFx.cur.G) its rings and sparkles are in
static var _mm: MultiMesh = null
static var _rings := {}                # a ballerina's id -> [its ring (MeshInstance3D), its material, how lit 0..1]
static var _bals: Array = []           # those playing now (alive and not wound down): in_music's, each frame

# ---------------- her shape ----------------
static func _oval(rx: float, ry: float, n: int) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in n: var a := TAU * i / n; out.push_back(Vector2(cos(a) * rx, sin(a) * ry))
	return out
static func _closed(c: PackedVector2Array) -> PackedVector2Array:
	var o := c.duplicate(); o.push_back(c[0]); return o
## a limb along a smooth path through pts, its radius from radii (one each), n cuts between two points
static func _limb(k: ArtKit, pts: Array, radii: Array, n := 4, sides := 12) -> void:
	var path := ArtKit.spline(pts, n); var rr: Array = []
	for i in path.size():
		var seg := mini(i / n, radii.size() - 2); var f := float(i - seg * n) / n
		rr.push_back(lerpf(float(radii[seg]), float(radii[seg + 1]), clampf(f, 0.0, 1.0)))
	k.tube(path, rr, sides)
## a porcelain rose on a face (its middle at the origin, +z out): a bud, six petals, two leaves
static func _rose(k: ArtKit, s: float, col: String) -> void:
	k.paint(col, 0.0, 0.3)
	k.ball(Vector3(0, 0, s * 0.3), Vector3(s * 0.32, s * 0.32, s * 0.28), 10, 6)
	for i in 6:
		var a := TAU * i / 6.0 + 0.3
		k.at(Vector3(cos(a) * s * 0.42, sin(a) * s * 0.42, s * 0.16), Vector3(0, 0, a)); k.ball(Vector3.ZERO, Vector3(s * 0.34, s * 0.22, s * 0.14), 8, 5); k.pop()
	for i in 3:
		var a := TAU * i / 3.0
		k.at(Vector3(cos(a) * s * 0.13, sin(a) * s * 0.13, s * 0.46), Vector3(0, 0, a + 1.2)); k.ball(Vector3.ZERO, Vector3(s * 0.17, s * 0.09, s * 0.09), 6, 4); k.pop()
	k.paint(LEAF, 0.0, 0.45)
	for sx: float in [-1.0, 1.0]:
		k.at(Vector3(sx * s * 0.72, -s * 0.5, s * 0.06), Vector3(0, 0, sx * 0.55)); k.ball(Vector3.ZERO, Vector3(s * 0.32, s * 0.12, s * 0.05), 8, 4); k.pop()
## a face of the box (the current frame: x across, y up, +z out), w across and h high: an engraved double border, and on
## the front a beaded cartouche (pink enamel, a porcelain rose) between scrolls; on the others a pair of scrolls
static func _panel(k: ArtKit, w: float, h: float, front: bool) -> void:
	k.paint(SILVER, 0.75, 0.26)
	k.relief(_closed(ArtKit.rrect(w - 0.26, h - 0.16, 0.08, 3)), 0.018, 0.0, 5)
	k.relief(_closed(ArtKit.rrect(w - 0.4, h - 0.3, 0.06, 3)), 0.011, 0.0, 4)
	if front:
		k.relief(_closed(_oval(0.34, 0.27, 30)), 0.02, 0.0, 5)
		for i in 26: var a := TAU * i / 26.0; k.ball(Vector3(cos(a) * 0.39, sin(a) * 0.315, 0.0), Vector3.ONE * 0.022, 6, 4)
		k.paint(ENAMEL, 0.15, 0.25); k.at(Vector3(0, 0, 0.01)); k.extrude(_oval(0.31, 0.24, 28), 0.024, 0.008, 1); k.pop()
		k.at(Vector3(0, 0.0, 0.03)); _rose(k, 0.15, PORCELAIN); k.pop()
		k.paint(SILVER, 0.75, 0.26)
		for sx: float in [-1.0, 1.0]:
			var out := 0.0 if sx > 0.0 else PI
			k.relief(ArtKit.scroll(Vector2(sx * 0.45, 0.05), out + sx * 0.4, 0.34, 0.1, 1.2, sx < 0.0), 0.016, 0.0, 4)
			k.relief(ArtKit.scroll(Vector2(sx * 0.45, -0.05), out - sx * 0.4, 0.34, 0.1, 1.2, sx > 0.0), 0.016, 0.0, 4)
			k.ball(Vector3(sx * 0.44, 0.0, 0.0), Vector3.ONE * 0.03, 6, 4)
	else:
		for sx: float in [-1.0, 1.0]:
			var out := 0.0 if sx > 0.0 else PI
			k.relief(ArtKit.scroll(Vector2(sx * 0.06, 0.03), out + sx * 0.25, w * 0.2, 0.08, 1.2, sx < 0.0), 0.015, 0.0, 4)
			k.relief(ArtKit.scroll(Vector2(sx * 0.06, -0.03), out - sx * 0.25, w * 0.2, 0.08, 1.2, sx > 0.0), 0.015, 0.0, 4)
		k.ball(Vector3.ZERO, Vector3.ONE * 0.035, 6, 4)
## the box: bun feet, a moulded plinth, the body with its four engraved faces and corner pilasters, the rim round its top
## and the velvet inside; the key's brass escutcheon behind
static func _box(k: ArtKit) -> void:
	var hw := W * 0.5; var hd := D * 0.5
	k.paint(SILVER_DK, 0.75, 0.32)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]: k.ball(Vector3(sx * (hw - 0.22), FOOT * 0.55, sz * (hd - 0.22)), Vector3(0.18, FOOT * 0.6, 0.18), 14, 8)
	k.paint(SILVER, 0.75, 0.28).rbox(Vector3(W + 0.16, 0.12, D + 0.16), Vector3(0, FOOT + 0.06, 0), 0.05, 3)
	k.rbox(Vector3(W + 0.07, 0.07, D + 0.07), Vector3(0, FOOT + 0.155, 0), 0.03, 2)
	var by0 := FOOT + 0.19; var by1 := BODY_H - 0.09
	k.paint(SILVER, 0.75, 0.24).rbox(Vector3(W, by1 - by0 + 0.04, D), Vector3(0, (by0 + by1) * 0.5, 0), 0.04, 2)
	var py := (by0 + by1) * 0.5; var ph := by1 - by0
	k.at(Vector3(0, py, hd)); _panel(k, W, ph, true); k.pop()
	k.at(Vector3(0, py, -hd), Vector3(0, PI, 0)); _panel(k, W, ph, false); k.pop()
	k.at(Vector3(hw, py, 0), Vector3(0, PI * 0.5, 0)); _panel(k, D, ph, false); k.pop()
	k.at(Vector3(-hw, py, 0), Vector3(0, -PI * 0.5, 0)); _panel(k, D, ph, false); k.pop()
	k.paint(SILVER, 0.75, 0.26)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var c := Vector3(sx * (hw - 0.005), by0 - 0.02, sz * (hd - 0.005))
			k.at(c); k.cyl(0.06, 0.06, ph + 0.04, 12); k.pop()
			for y: float in [by0 + 0.03, by1 - 0.03]: k.at(c + Vector3(0, y - by0 + 0.02, 0)); k.torus(0.065, 0.018, 12, 4); k.pop()
	# the rim round its top, and the velvet inside
	var ry := BODY_H - 0.05
	k.paint(SILVER, 0.75, 0.22)
	k.rbox(Vector3(W + 0.06, 0.1, 0.15), Vector3(0, ry, hd - 0.045), 0.03, 2)
	k.rbox(Vector3(W + 0.06, 0.1, 0.15), Vector3(0, ry, -hd + 0.045), 0.03, 2)
	k.rbox(Vector3(0.15, 0.1, D - 0.1), Vector3(hw - 0.045, ry, 0), 0.03, 2)
	k.rbox(Vector3(0.15, 0.1, D - 0.1), Vector3(-hw + 0.045, ry, 0), 0.03, 2)
	k.paint(VELVET, 0.0, 0.95, ArtKit.CLOTH).rbox(Vector3(W - 0.18, 0.05, D - 0.18), Vector3(0, STAGE_Y - 0.025, 0), 0.02, 1)
	k.paint(PINK_DK, 0.0, 0.9, ArtKit.CLOTH)   # (a piping of pink cord round the velvet)
	var cord := PackedVector3Array()
	for p in ArtKit.rrect(W - 0.24, D - 0.24, 0.1, 3): cord.push_back(Vector3(p.x, STAGE_Y + 0.008, p.y))
	cord.push_back(cord[0]); k.tube(cord, 0.016, 5, false)
	# the key's escutcheon behind: a brass plate with a beaded edge
	k.paint(BRASS, 0.85, 0.3); k.at(Vector3(0, KEY_Y, -hd - 0.005), Vector3(-PI * 0.5, 0, 0)); k.cyl(0.17, 0.15, 0.03, 20); k.pop()
	for i in 14: var a := TAU * i / 14.0; k.ball(Vector3(cos(a) * 0.15, KEY_Y + sin(a) * 0.15, -hd - 0.035), Vector3.ONE * 0.018, 5, 3)
## the lid (from its hinge at the back edge it lies along +z when shut): a moulded slab, a raised panel with a cameo rose
## on its top, two hinges; inside, the velvet lining and the oval mirror in its beaded frame
static func _lid(k: ArtKit) -> void:
	var hd := D * 0.5
	k.paint(SILVER, 0.75, 0.24).rbox(Vector3(W + 0.06, LID_T * 0.55, D + 0.06), Vector3(0, LID_T * 0.275, hd), 0.04, 2)
	k.rbox(Vector3(W - 0.16, LID_T * 0.5, D - 0.16), Vector3(0, LID_T * 0.7, hd), 0.07, 3)
	k.at(Vector3(0, LID_T * 0.95, hd), Vector3(-PI * 0.5, 0, 0))   # (on its top: x across, y toward the back)
	k.paint(SILVER, 0.75, 0.26); k.relief(_closed(ArtKit.rrect(W - 0.42, D - 0.42, 0.1, 3)), 0.016, 0.0, 4)
	k.relief(_closed(_oval(0.36, 0.3, 30)), 0.018, 0.0, 5)
	k.paint(ENAMEL, 0.15, 0.25); k.extrude(_oval(0.32, 0.26, 28), 0.024, 0.008, 1)
	k.at(Vector3(0, 0, 0.02)); _rose(k, 0.16, PORCELAIN); k.pop()
	k.paint(SILVER, 0.75, 0.26)
	for sy: float in [-1.0, 1.0]:
		for sx: float in [-1.0, 1.0]:
			k.relief(ArtKit.scroll(Vector2(sx * 0.42, sy * 0.06), (0.0 if sx > 0.0 else PI) + sx * sy * 0.35, 0.3, 0.09, 1.2, sx * sy < 0.0), 0.014, 0.0, 4)
	k.pop()
	k.paint(SILVER_DK, 0.8, 0.3)
	for sx: float in [-0.85, 0.85]: k.at(Vector3(sx, 0.0, 0.0), Vector3(0, 0, PI * 0.5)); k.cyl(0.05, 0.05, 0.34, 10); k.pop()
	# inside: the velvet, the mirror and its frame (its face toward -y: forward when the lid stands open)
	k.paint(VELVET, 0.0, 0.95, ArtKit.CLOTH).rbox(Vector3(W - 0.16, 0.03, D - 0.16), Vector3(0, -0.012, hd), 0.015, 1)
	k.at(Vector3(0, -0.03, hd), Vector3(PI * 0.5, 0, 0))   # (x across, y along the lid, +z out of the mirror)
	k.paint(MIRROR, 0.85, 0.05); k.extrude(_oval(0.5, 0.7, 36), 0.012, 0.004, 1)
	k.paint("ffffff", 0.3, 0.1, ArtKit.PLAIN, 0, 0.28)
	for s: Array in [[-0.12, 0.2, 0.05], [0.06, 0.02, 0.03]]:
		k.at(Vector3(float(s[0]), float(s[1]), 0.008), Vector3(0, 0, 0.6)); k.rbox(Vector3(float(s[2]), 0.62, 0.004), Vector3.ZERO, 0.002, 1); k.pop()
	k.paint(SILVER, 0.75, 0.24); k.relief(_closed(_oval(0.53, 0.73, 40)), 0.026, 0.0, 5)
	for i in 34: var a := TAU * i / 34.0; k.ball(Vector3(cos(a) * 0.58, sin(a) * 0.78, 0.0), Vector3.ONE * 0.022, 6, 4)
	k.pop()
## her round stage: a silver disc with a mirror top and a beaded edge (it turns with her)
static func _stage(k: ArtKit) -> void:
	k.paint(SILVER, 0.75, 0.24).lathe(PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.42, 0.0), Vector2(0.44, 0.025), Vector2(0.42, 0.055), Vector2(0.0, 0.055)]), 30, 0.0, TAU, true, true)
	k.paint(MIRROR, 0.85, 0.06).cyl(0.35, 0.35, 0.062, 26)
	k.paint(SILVER, 0.75, 0.26)
	for i in 22: var a := TAU * i / 22.0; k.ball(Vector3(cos(a) * 0.4, 0.06, sin(a) * 0.4), Vector3.ONE * 0.018, 5, 3)
## her spring (a unit high: scaled to POLE_L), the pin through it and the little cup her toe stands in
static func _spring(k: ArtKit) -> void:
	var pts := PackedVector3Array(); var turns := 6.0; var n := int(turns * maxf(8.0, 14.0 * k.detail))
	for i in n + 1: var u := float(i) / n; var a := u * turns * TAU; pts.push_back(Vector3(cos(a) * 0.055, u, sin(a) * 0.055))
	k.paint("cfd3d8", 0.9, 0.25).tube(pts, 0.012, 5, true)
	k.paint(SILVER, 0.8, 0.25); k.cyl(0.014, 0.014, 1.0, 8)
	k.at(Vector3(0, 0.94, 0)); k.lathe(PackedVector2Array([Vector2(0.02, 0.0), Vector2(0.05, 0.03), Vector2(0.055, 0.06), Vector2(0.0, 0.06)]), 12, 0.0, TAU, true, true); k.pop()
## her legs (her toe at 0, she faces +z, her right side -x): the right straight en pointe, the left drawn up (passé),
## its toe at the right knee; pink tights, satin pointe shoes, ribbons crossed round the right ankle
static func _legs(k: ArtKit) -> void:
	var right := [Vector3(-0.06, 0.0, 0.0), Vector3(-0.062, 0.1, 0.006), Vector3(-0.064, 0.2, 0.0), Vector3(-0.066, 0.42, -0.014), Vector3(-0.07, 0.66, 0.0), Vector3(-0.075, 0.95, 0.006), Vector3(-0.08, 1.18, 0.0)]
	k.paint(TIGHTS, 0.0, 0.42); _limb(k, right, [0.022, 0.03, 0.03, 0.05, 0.041, 0.064, 0.08], 4, 12)
	var left := [Vector3(0.08, 1.18, 0.0), Vector3(0.26, 1.1, 0.05), Vector3(0.42, 0.97, 0.09), Vector3(0.25, 0.83, 0.1), Vector3(0.07, 0.74, 0.085), Vector3(-0.025, 0.7, 0.075)]
	_limb(k, left, [0.08, 0.066, 0.043, 0.048, 0.03, 0.021], 4, 12)
	k.paint(SATIN, 0.1, 0.35)   # the pointe shoes
	_limb(k, [Vector3(-0.06, -0.004, 0.0), Vector3(-0.062, 0.1, 0.006), Vector3(-0.064, 0.21, 0.0)], [0.026, 0.035, 0.035], 4, 12)
	_limb(k, [Vector3(0.09, 0.745, 0.086), Vector3(0.02, 0.72, 0.08), Vector3(-0.03, 0.698, 0.074)], [0.035, 0.03, 0.025], 3, 10)
	k.paint(PINK_DK, 0.1, 0.4)   # (its sole's tip, and the ribbons)
	k.ball(Vector3(-0.06, 0.0, 0.0), Vector3(0.024, 0.008, 0.024), 8, 3)
	for s: float in [-1.0, 1.0]:
		var rb := PackedVector3Array()
		for i in 15:
			var u := float(i) / 14.0; var a := s * u * TAU * 1.15 + (0.0 if s > 0.0 else PI)
			rb.push_back(Vector3(-0.064 + cos(a) * 0.037, 0.17 + u * 0.16, sin(a) * 0.037))
		k.tube(rb, 0.006, 4, true)
## her body: briefs and hips under the tutu, the satin bodice with a gold edge and its straps, sequins down its front,
## her shoulders and neck
static func _body(k: ArtKit) -> void:
	k.paint(SATIN, 0.1, 0.35)
	k.at(Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 1.0, 0.8))
	k.lathe(PackedVector2Array([Vector2(0.06, 1.1), Vector2(0.1, 1.14), Vector2(0.128, 1.2), Vector2(0.124, 1.28), Vector2(0.105, 1.36), Vector2(0.094, 1.43),
		Vector2(0.1, 1.52), Vector2(0.118, 1.61), Vector2(0.12, 1.69)]), 20, 0.0, TAU, true, true)
	k.paint(SKIN, 0.0, 0.24)
	k.lathe(PackedVector2Array([Vector2(0.116, 1.68), Vector2(0.122, 1.74), Vector2(0.115, 1.8), Vector2(0.075, 1.85), Vector2(0.045, 1.87)]), 20, 0.0, TAU, true, true)
	k.paint(GOLD, 0.8, 0.3); k.at(Vector3(0, 1.69, 0)); k.torus(0.121, 0.008, 22, 4); k.pop()
	k.pop()
	k.paint(SKIN, 0.0, 0.24)
	for s: float in [-1.0, 1.0]: k.ball(Vector3(s * 0.14, 1.79, 0.0), Vector3(0.055, 0.05, 0.05), 10, 6)
	k.at(Vector3(0, 1.84, 0.0)); k.cyl(0.043, 0.04, 0.16, 12); k.pop()
	k.paint(SATIN, 0.1, 0.35)
	for s: float in [-1.0, 1.0]:
		k.tube(ArtKit.bezier(Vector3(s * 0.07, 1.69, 0.088), Vector3(s * 0.1, 1.8, 0.07), Vector3(s * 0.12, 1.83, -0.06), Vector3(s * 0.07, 1.69, -0.088), 8), 0.008, 4)
	k.paint(GOLD, 0.85, 0.25, ArtKit.PLAIN, 0, 0.12)
	for i in 6: k.ball(Vector3(0, 1.36 + i * 0.055, 0.1 - absf(i - 2.5) * 0.004), Vector3.ONE * 0.009, 5, 3)
## the tutu: seven layers of net from her hips, each a scalloped ring drooping a little at its edge, the top one the
## palest, little roses round its waist and silver specks on it (seen from both sides: a part of its own)
static func _tutu(k: ArtKit) -> void:
	var m := k.sides(44)
	for i in 7:
		var y := TUTU_Y - i * 0.022; var ro := 0.62 - 0.02 * i + 0.01 * (i % 2)
		k.paint(PINK_LT if i == 0 else (PINK if i % 2 == 0 else "eea0bc"), 0.0, 0.78, ArtKit.CLOTH)
		var rows: Array = []
		for f: float in [0.0, 0.5, 1.0]:
			var ring := PackedVector3Array()
			for j in m:
				var a := TAU * j / m; var wav := sin(a * 14.0 + i * 1.3) * 0.032 * f
				var r := lerpf(0.13, ro, f) * (1.0 + wav); var dy := -0.035 * f * f - 0.018 * f * sin(a * 7.0 + i)
				ring.push_back(Vector3(cos(a) * r, y + dy, sin(a) * r * (0.82 + 0.18 * f)))
			rows.push_back(ring)
		k.grid(rows, true, true, [], PackedFloat32Array(), false, Vector3.UP)
	k.paint(PINK_DK, 0.0, 0.4)
	for i in 8:
		var a := TAU * i / 8.0 + 0.2; var c := Vector3(cos(a) * 0.17, TUTU_Y + 0.012, sin(a) * 0.15)
		k.ball(c, Vector3(0.024, 0.018, 0.024), 8, 5)
		for j in 3: var b := a + TAU * j / 3.0; k.ball(c + Vector3(cos(b) * 0.02, -0.004, sin(b) * 0.02), Vector3(0.016, 0.009, 0.016), 6, 3)
	k.paint("f4f6fa", 0.9, 0.2, ArtKit.PLAIN, 0, 0.25)
	for i in 28:
		var a := TAU * fposmod(i * 0.618, 1.0); var r := 0.22 + 0.36 * fposmod(i * 0.377, 1.0)
		k.ball(Vector3(cos(a) * r, TUTU_Y + 0.004 - 0.03 * pow(r / 0.62, 2.0), sin(a) * r * 0.9), Vector3.ONE * 0.007, 4, 2)
## her head (its frame at the top of her neck): a porcelain face (closed painted eyes with lashes, fine brows, blush, a
## small rosebud mouth), smooth dark hair parted in the middle, a bun with a pink band, a little gold tiara
static func _head(k: ArtKit) -> void:
	var c := Vector3(0, 0.11, 0.01); var R := Vector3(0.098, 0.125, 0.108)
	k.paint(SKIN, 0.0, 0.22).ball(c, R, 22, 16)
	var face := func(x: float, y: float) -> Vector3:
		var q := 1.0 - pow(x / R.x, 2.0) - pow((y - c.y) / R.y, 2.0)
		return Vector3(x, y, c.z + R.z * sqrt(maxf(q, 0.0)))
	k.paint(INK, 0.0, 0.5)
	for s: float in [-1.0, 1.0]:
		var lash := PackedVector3Array()
		for i in 7:
			var u := -1.0 + 2.0 * i / 6.0; var p: Vector3 = face.call(s * 0.036 + u * 0.022, 0.112 - 0.008 * (1.0 - u * u))
			lash.push_back(p + Vector3(0, 0, 0.002))
		k.tube(lash, 0.0045, 4)
		for i in 3:
			var p0: Vector3 = face.call(s * (0.044 + 0.008 * i), 0.106 - 0.003 * i)
			k.tube(PackedVector3Array([p0, p0 + Vector3(s * 0.006, -0.012, 0.008)]), 0.0025, 3)
		var brow := PackedVector3Array()
		for i in 6:
			var u := -1.0 + 2.0 * i / 5.0; var p: Vector3 = face.call(s * 0.038 + u * 0.024, 0.142 + 0.008 * (1.0 - u * u))
			brow.push_back(p + Vector3(0, 0, 0.002))
		k.paint("5a3a2a", 0.0, 0.5); k.tube(brow, 0.003, 4); k.paint(INK, 0.0, 0.5)
		var ck: Vector3 = face.call(s * 0.058, 0.07)
		k.toward(ck, -Vector3(s * 0.45, 0.0, 1.0).normalized()); KeepsakeArt.cheek(k, Vector3.ZERO, 0.022, "f2a0a8"); k.pop()
	var nose: Vector3 = face.call(0.0, 0.085)
	k.paint(SKIN, 0.0, 0.22).ball(nose + Vector3(0, 0, 0.004), Vector3(0.011, 0.014, 0.01), 8, 5)
	var mouth: Vector3 = face.call(0.0, 0.052)
	k.paint(LIP, 0.1, 0.3).ball(mouth + Vector3(0, 0.003, 0.001), Vector3(0.017, 0.006, 0.006), 10, 5)
	k.ball(mouth + Vector3(0, -0.005, 0.0), Vector3(0.013, 0.006, 0.006), 10, 5)
	# the hair: a smooth cap over her crown, parted in the middle, the bun behind with its band
	k.paint(HAIR, 0.1, 0.32).ball(Vector3(0, 0.135, 0.0), Vector3(0.104, 0.122, 0.112), 22, 14)
	k.paint("2a1810", 0.0, 0.5); k.tube(ArtKit.bezier(Vector3(0, 0.2, 0.094), Vector3(0, 0.245, 0.07), Vector3(0, 0.26, 0.0), Vector3(0, 0.24, -0.06), 8), 0.0035, 4)
	k.paint(HAIR, 0.1, 0.34).ball(Vector3(0, 0.16, -0.115), Vector3(0.068, 0.062, 0.056), 16, 10)
	k.paint(PINK, 0.1, 0.35); k.at(Vector3(0, 0.16, -0.082), Vector3(PI * 0.5, 0, 0)); k.torus(0.05, 0.011, 16, 5); k.pop()
	k.paint(GOLD, 0.85, 0.22)
	k.at(Vector3(0, 0.205, 0.0), Vector3(0.38, 0, 0)); k.torus(0.1, 0.007, 24, 4, PI * 0.15, PI * 0.85); k.pop()
	for i in 5:
		var a := PI * (0.3 + 0.1 * i); var h := 0.022 + 0.014 * (1.0 - absf(i - 2) / 2.0)
		var base := Vector3(cos(a) * 0.1, 0.205 + sin(a) * 0.1 * sin(0.38), sin(a) * 0.1 * cos(0.38))
		k.ball(base + Vector3(0, h * 0.6, 0), Vector3(0.008, h * 0.6, 0.006), 6, 4)
		k.paint("ffd6e8", 0.5, 0.1, ArtKit.PLAIN, 0, 0.2).ball(base + Vector3(0, h * 1.1, 0.002), Vector3.ONE * 0.007, 6, 3); k.paint(GOLD, 0.85, 0.22)
## an arm (its frame at the shoulder; s 1 her left, -1 her right): rounded over her head in fifth position, the hand soft
static func _arm(k: ArtKit, s: float) -> void:
	var pts := [Vector3.ZERO, Vector3(s * 0.07, 0.12, 0.01), Vector3(s * 0.14, 0.3, 0.04), Vector3(s * 0.1, 0.52, 0.08), Vector3(0.0, 0.66, 0.1)]
	k.paint(SKIN, 0.0, 0.24); _limb(k, pts, [0.042, 0.038, 0.03, 0.026, 0.02], 4, 10)
	var w: Vector3 = pts[4]; var d := Vector3(-s * 0.07, 0.035, 0.0).normalized()
	k.toward(w + d * 0.04, d, Vector3(0, 0, 1)); k.ball(Vector3.ZERO, Vector3(0.022, 0.011, 0.045), 10, 6); k.pop()
	k.toward(w + d * 0.07 + Vector3(0, -0.006, 0.006), d + Vector3(0, -0.4, 0.2)); k.ball(Vector3.ZERO, Vector3(0.012, 0.006, 0.03), 6, 4); k.pop()
## the brass wind-up key (its frame at the hole in the back; it reaches out along -z): its shaft, a collar, its bow of two
## loops round a boss
static func _key(k: ArtKit) -> void:
	k.paint(BRASS, 0.85, 0.28)
	k.at(Vector3.ZERO, Vector3(-PI * 0.5, 0, 0)); k.cyl(0.045, 0.042, 0.38, 12); k.pop()
	k.at(Vector3(0, 0, -0.1), Vector3(-PI * 0.5, 0, 0)); k.cyl(0.07, 0.07, 0.05, 14); k.pop()
	k.ball(Vector3(0, 0, -0.44), Vector3(0.07, 0.07, 0.06), 12, 8)
	for sx: float in [-1.0, 1.0]:
		var loop := PackedVector3Array()
		for i in 25:
			var a := TAU * i / 24.0; var p := Vector2(cos(a) * 0.15, sin(a) * 0.105)
			var x := sx * (0.17 + p.x) * (1.0 - 0.25 * (1.0 - absf(cos(a)))) ; loop.push_back(Vector3(x, p.y * (0.7 + 0.3 * (x * sx / 0.32)), -0.45))
		k.tube(loop, 0.026, 6, false)
		k.ball(Vector3(sx * 0.32, 0, -0.45), Vector3.ONE * 0.034, 8, 5)

# ---------------- made ----------------
static func rig(_t: ToyFoes, e: Enemies.Foe, _opts: Dictionary) -> void:
	var k := e.k
	e.parts = PARTS.duplicate(true); e.eye_h = 3.2; e.muzzle = Vector3(0.0, 2.6, -1.0)
	var root := KeepsakeArt.joint(e.g, Vector3.ZERO); k.root = root
	KeepsakeArt.part(e, root, "bal_box", func(a: ArtKit) -> void: _box(a))
	var key := KeepsakeArt.joint(root, Vector3(0.0, KEY_Y, -D * 0.5)); k.key = key
	KeepsakeArt.part(e, key, "bal_key", func(a: ArtKit) -> void: _key(a))
	var lid := KeepsakeArt.joint(root, Vector3(0.0, BODY_H, -D * 0.5), Vector3(OPEN_A, 0.0, 0.0)); k.lid = lid
	KeepsakeArt.part(e, lid, "bal_lid", func(a: ArtKit) -> void: _lid(a))
	var stage := KeepsakeArt.joint(root, Vector3(0.0, STAGE_Y, 0.0)); k.stage = stage
	KeepsakeArt.part(e, stage, "bal_stage", func(a: ArtKit) -> void: _stage(a))
	k.spring = KeepsakeArt.part(e, stage, "bal_spring", func(a: ArtKit) -> void: _spring(a), Transform3D(Basis.from_scale(Vector3(1.0, POLE_L, 1.0)), Vector3(0.0, 0.06, 0.0)))
	var dancer := KeepsakeArt.joint(stage, Vector3(0.0, TOE, 0.0)); k.dancer = dancer
	KeepsakeArt.part(e, dancer, "bal_legs", func(a: ArtKit) -> void: _legs(a))
	KeepsakeArt.part(e, dancer, "bal_body", func(a: ArtKit) -> void: _body(a))
	KeepsakeArt.part(e, dancer, "bal_tutu", func(a: ArtKit) -> void: _tutu(a), Transform3D.IDENTITY, true)
	var head := KeepsakeArt.joint(dancer, Vector3(0.0, NECK_Y, 0.0)); k.head = head
	KeepsakeArt.part(e, head, "bal_head", func(a: ArtKit) -> void: _head(a))
	var arms: Array = []
	for s: float in [-1.0, 1.0]:
		var sh := KeepsakeArt.joint(dancer, Vector3(s * SHOULDER.x, SHOULDER.y, 0.0))
		KeepsakeArt.part(e, sh, "bal_arm_l" if s > 0.0 else "bal_arm_r", func(a: ArtKit) -> void: _arm(a, s))
		arms.push_back(sh)
	k.arms = arms
	k.spin = LivingFoes.fx_rng.randf_range(0.0, TAU) if not k.get("warm", false) else 0.0; k.spin_v = TAU / (SPIN_BARS * WaltzClock.BAR)
	k.lid_a = OPEN_A; k.lid_v = 0.0; k.press = 0.0; k.key_a = 0.0; k.key_kick = 0.0; k.key_hits = 0; k.hit_log = []
	k.shut_until = 0.0; k.wound_until = 0.0; k.windup = 0.0; k.clicks = 0; k.slump = 0.0; k.sway = Vector2.ZERO; k.sway_v = Vector2.ZERO
	k.bob = 0.0; k.bob_v = 0.0; k.aim_a = OPEN_A

static func stuff(_e: Enemies.Foe, part: Dictionary) -> Array:
	match str(part.get("id", "")):
		"dancer": return ["porcelain", Color(PINK)]
		"key": return ["tin", Color(BRASS)]
	return ["tin", Color(SILVER)]

# ---------------- her music ----------------
static func _playing(e: Enemies.Foe) -> bool: return e.alive and float(e.k.get("wound_until", 0.0)) <= 0.0
static func _shut(e: Enemies.Foe) -> bool: return float(e.k.get("shut_until", 0.0)) > 0.0

## whether a toy at p is in the music of one of them (on the floor plan: she stands on furniture, her music fills the room
## under her), playing (not wound down)
static func in_music(_t: ToyFoes, p: Vector3) -> bool:
	for e: Enemies.Foe in _bals:
		if is_instance_valid(e.g) and e.alive and Vector2(p.x - e.pos.x, p.z - e.pos.z).length() < AURA_R: return true
	return false

## for the music (ToyLiving.music: ctx.box_d, ctx.box_n): the nearest one playing to `at` (INF if none) and how many are alive
static func music_of(t: ToyFoes, at: Vector3) -> Dictionary:
	var d := INF; var n := 0
	for e in t.en.list:
		if e.type != "ballerina" or not e.toy or not e.k.has("lv") or not e.alive: continue
		n += 1
		if _playing(e): d = minf(d, at.distance_to(e.pos + Vector3(0.0, 1.5, 0.0)))
	return {"d": d, "n": n}

## a new fight (LivingFoes.clear): no rings, no sparkles
static func reset() -> void:
	for id in _rings:
		var R: Array = _rings[id]
		if is_instance_valid(R[0]): (R[0] as Node).queue_free()
	_rings.clear(); _bals.clear()
	if _mm != null: _mm.visible_instance_count = 0

## each frame (LivingFoes.tick, before the toys' quickening is reckoned): who is playing; each one's pink ring on the floor
## (fading out when she is wound down or broken); the sparkles round the toys her music quickens
static func music_tick(t: ToyFoes, dt: float) -> void:
	_bals.clear()
	for e in t.en.list:
		if e.type == "ballerina" and e.toy and e.k.has("lv") and _playing(e): _bals.push_back(e)
	if LivingFx.cur == null or not is_instance_valid(LivingFx.cur.G): return
	var G: Node3D = LivingFx.cur.G
	if _G != G or _mm == null: _fx(G)
	for e in t.en.list:
		if e.type != "ballerina" or not e.toy or not e.k.has("lv") or e.g == null: continue
		var id := int(e.k.id)
		if not _rings.has(id):
			var R0 := _ring(G, e); R0.push_back(e); _rings[id] = R0
	for id in _rings:   # (by the rings, not the list: a broken one has left the list, and her ring fades out all the same)
		var R: Array = _rings[id]; var b: Enemies.Foe = R[3]
		var want := 1.0 if _playing(b) else 0.0
		var lv := float(R[2]) + (want - float(R[2])) * (1.0 - exp(-dt * (3.0 if want > float(R[2]) else 1.2))); R[2] = lv
		var mi: MeshInstance3D = R[0]
		if is_instance_valid(mi): mi.visible = lv > 0.01; (R[1] as ShaderMaterial).set_shader_parameter("k", lv)
	var n := 0; var tt := WaltzClock.game_t; var pk := Color(PINK).srgb_to_linear()
	for e in t.en.list:
		if n + 3 > SPARKLES: break
		if not e.toy or not e.alive or not e.k.has("lv") or e.type == "ballerina" or float(e.k.get("buff", 1.0)) <= 1.0 or e.is_far: continue
		if e.g == null or not e.g.visible: continue
		var r := (maxf(float(e.T.r), 0.4) + 0.35) * e.scale; var ph := float(int(e.k.id) % 17)
		for j in 3:
			var a := tt * 2.2 + TAU * j / 3.0 + ph; var tw := 0.5 + 0.5 * sin(tt * 9.0 + j * 2.1 + ph)
			var p := Vector3(e.pos.x + cos(a) * r, e.pos.y + e.H * (0.35 + 0.25 * sin(tt * 1.7 + j * 2.0 + ph)), e.pos.z + sin(a) * r)
			_mm.set_instance_transform(n, Transform3D(Basis.from_scale(Vector3.ONE * (0.1 + 0.08 * tw)), p))
			_mm.set_instance_color(n, pk * (0.45 + 0.75 * tw)); n += 1
	_mm.visible_instance_count = n

## the sparkles (one multimesh, LivingFx's spark shader: points that face you)
static func _fx(G: Node3D) -> void:
	_G = G; _rings.clear()
	_mm = MultiMesh.new(); _mm.transform_format = MultiMesh.TRANSFORM_3D; _mm.use_colors = true
	var q := QuadMesh.new(); q.size = Vector2.ONE; _mm.mesh = q; _mm.instance_count = SPARKLES; _mm.visible_instance_count = 0
	_mm.custom_aabb = AABB(Vector3(-ToyLiving.HALF, -1.0, -ToyLiving.HALF), Vector3(ToyLiving.HALF * 2.0, ToyLiving.WALL_H + 2.0, ToyLiving.HALF * 2.0))
	var mi := MultiMeshInstance3D.new(); mi.multimesh = _mm; mi.material_override = LivingFx._shader(LivingFx.SPARK)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; G.add_child(mi)
## her ring: how far her music reaches, faint pink on the floor under her (the furniture hides it where it stands)
static func _ring(G: Node3D, e: Enemies.Foe) -> Array:
	var pm := PlaneMesh.new(); pm.size = Vector2.ONE * AURA_R * 2.0
	var m := LivingFx._shader(RING); var c := Color(PINK).srgb_to_linear(); m.set_shader_parameter("col", Vector3(c.r, c.g, c.b) * 0.9)
	var mi := MeshInstance3D.new(); mi.mesh = pm; mi.material_override = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var gy := Phys.ground_at(e.pos.x, 0.8, e.pos.z, 0.3)
	mi.position = Vector3(e.pos.x, maxf(gy, 0.0) + 0.08, e.pos.z); mi.visible = false; G.add_child(mi)
	return [mi, m, 0.0]   # (music_tick puts the ballerina herself after these)

## the materials made ahead (behind the loading card): the ring's shader and the sparkles'
static func extras() -> void:
	LivingFx._shader(RING); LivingFx._shader(LivingFx.SPARK)
static func looks() -> Array: return [LivingFx._shader(RING)]

# ---------------- what she does ----------------
## the lid's frame: a point of the lid (its own frame, at its angle a) in her frame
static func _on_lid(a: float, p: Vector3) -> Vector3:
	return Vector3(p.x, BODY_H + p.y * cos(a) - p.z * sin(a), -D * 0.5 + p.y * sin(a) + p.z * cos(a))
## where her mirror is in the room (a little out from its glass), and which way it faces
static func mirror_at(e: Enemies.Foe) -> Vector3:
	var a := float(e.k.lid_a); var n := Vector3(0.0, -cos(a), -sin(a))
	return LivingFoes.world_of(e, _on_lid(a, MIRROR_O) + n * 0.12)
static func mirror_n(e: Enemies.Foe) -> Vector3:
	var a := float(e.k.lid_a); var nz := -sin(a)
	return Vector3(nz * sin(e.yaw), -cos(a), nz * cos(e.yaw))

static func act(t: ToyFoes, e: Enemies.Foe, dt: float, dist: float, _to: Vector2, _face_yaw: float) -> void:
	var k := e.k
	if not e.alive: return
	var now := WaltzClock.game_t; var p := t.player
	if _shut(e) and now >= float(k.shut_until): _open(e)
	if float(k.wound_until) > 0.0 and now >= float(k.wound_until): _wind_up(e)
	if float(k.windup) > 0.0:   # winding herself up: the key spins back, its ratchet clicking
		k.windup = float(k.windup) - dt
		if int(k.clicks) < 4 and float(k.windup) <= 0.8 - 0.2 * int(k.clicks):
			LivingFx.sfx_near("toy_mar_clack", e.pos + Vector3(0.0, KEY_Y, 0.0), 0.5, 0.02, 1.7 + 0.08 * int(k.clicks)); k.clicks = int(k.clicks) + 1
	var verb := str(k.verb); var playing := _playing(e)
	if e.alert and playing and p != null:   # her box turns to you (its mirror with it)
		LivingFoes.turn(e, atan2(p.pos.x - e.pos.x, p.pos.z - e.pos.z), TURN_GLINT if verb == "glint" else TURN, dt)
	if verb == "":
		k.aim_a = OPEN_A
		if e.alert and playing and not _shut(e) and e.los and dist < float(GLINT.range) and not LivingFoes.resting(e):
			LivingFoes.start(e, "glint", 0, 0.75, "glint", mirror_at(e), 1.5)
			LivingFx.sfx_near("toy_bal_shimmer", e.pos + Vector3(0.0, 2.6, 0.0), 0.85, 0.1)
	elif verb == "glint":
		if not playing or _shut(e): LivingFoes.cancel(e)
		else:
			var m := mirror_at(e); var eye := p.pos + Vector3(0.0, Player.EYE, 0.0)
			var el := atan2(eye.y - m.y, Vector2(eye.x - m.x, eye.z - m.z).length())
			k.aim_a = clampf(-(PI * 0.5 + el), float(AIM_A[0]), float(AIM_A[1]))
			if int(k.tel) >= 0: LivingFx.tel_move(int(k.tel), m)
			if LivingFoes.due(e): _glint(t, e)
	_parts(e)

## the mirror flashes on the downbeat: you are dazzled if you are near enough, it is turned to you and you look at her
static func _glint(t: ToyFoes, e: Enemies.Foe) -> void:
	var p := t.player; var m := mirror_at(e)
	LivingFx.sfx_near("toy_bal_glint", m, 1.0, 0.1)
	var eye := p.pos + Vector3(0.0, Player.EYE, 0.0); var to := m - eye; var d := to.length()
	if d < float(GLINT.range) and d > 0.01 and e.los and p.hp > 0.0:
		var look := Vector3(-sin(p.yaw) * cos(p.pitch), sin(p.pitch), -cos(p.yaw) * cos(p.pitch))
		var faced := mirror_n(e).dot(-to / d) >= cos(deg_to_rad(MIRROR_FACE))
		if faced and look.dot(to / d) >= cos(deg_to_rad(float(GLINT.cone))): LivingFoes.dazzle(float(GLINT.blind))
	LivingFoes.done(e, LivingFoes.rng.randf_range(float(GLINT_REST[0]), float(GLINT_REST[1])))

## 60 within a second: the lid slams (the dancer pressed down under it) and stays shut till a downbeat 2 bars on
static func _shut_lid(e: Enemies.Foe) -> void:
	var k := e.k
	LivingFoes.cancel(e); k.shut_until = WaltzClock.strike_at(0, float(LID_SHUT.bars) * WaltzClock.BAR); k.lid_v = 9.0
	LivingFx.sfx_near("toy_bal_lid", e.pos + Vector3(0.0, BODY_H, 0.0), 1.0, 0.05)
static func _open(e: Enemies.Foe) -> void:
	var k := e.k; k.shut_until = 0.0; k.lid_v = -7.0; k.hit_log = []
	LivingFx.sfx_near("toy_bal_lid", e.pos + Vector3(0.0, BODY_H, 0.0), 0.6, 0.05, 1.25)
	LivingFx.sfx_near("toy_jack_boing", e.pos + Vector3(0.0, 2.0, 0.0), 0.35, 0.05, 1.7)
## three hits on the key: she runs down (no music from her, no glint, x2) for WOUND.bars bars
static func _wind_down(e: Enemies.Foe) -> void:
	var k := e.k; LivingFoes.cancel(e)
	k.wound_until = WaltzClock.game_t + float(WOUND.bars) * WaltzClock.BAR; k.key_hits = 0
	LivingFx.sfx_near("toy_bal_rundown", e.pos + Vector3(0.0, 1.5, 0.0), 0.55, 0.1)
static func _wind_up(e: Enemies.Foe) -> void:
	var k := e.k; k.wound_until = 0.0; k.windup = 0.9; k.clicks = 0; LivingFoes.done(e, 1.0)

## what can be hit where: the dancer only while she stands, the lid where it is, the box's x0.1 while it is shut
static func _parts(e: Enemies.Foe) -> void:
	var k := e.k
	(e.parts[0] as Dictionary).off = float(k.press) > 0.5 or not e.alive
	(e.parts[1] as Dictionary).mult = SHUT_MULT if _shut(e) else BOX_MULT
	(e.parts[2] as Dictionary).o = _on_lid(float(k.lid_a), Vector3(0.0, LID_T * 0.5, D * 0.5))

## the lid on its spring toward the angle to, in steps of at most 0.01 s (a frame may be 0.05 s: the slam's stiff spring
## would blow up in one step that long); it bounces a little off the rim when it slams, and off its stop when it flies open
static func _lid_step(k: Dictionary, to: float, stiff: float, zeta: float, dt: float) -> void:
	var n := maxi(1, ceili(dt / 0.01)); var h := dt / n; var c := 2.0 * zeta * sqrt(stiff)
	var a := float(k.lid_a); var v := float(k.lid_v)
	for i in n:
		v += (-stiff * (a - to) - c * v) * h; a += v * h
		if a > 0.0: a = 0.0; v = -0.25 * v if v > 0.0 else v
		elif a < -2.2: a = -2.2; v = -0.3 * v if v < 0.0 else v
	k.lid_a = a; k.lid_v = v

static func pose(_t: ToyFoes, e: Enemies.Foe, dt: float) -> void:
	var k := e.k
	var playing := _playing(e) and not _shut(e)
	var want_v := TAU / (SPIN_BARS * WaltzClock.BAR) if playing else 0.0
	k.spin_v = lerpf(float(k.spin_v), want_v, 1.0 - exp(-dt * (0.9 if want_v < float(k.spin_v) else 2.5)))
	k.spin = fposmod(float(k.spin) + float(k.spin_v) * dt, TAU)
	# the lid on its spring: slammed shut, popped open with a bounce, tipped to aim the mirror
	if _shut(e): _lid_step(k, 0.0, 900.0, 0.9, dt)
	else: _lid_step(k, float(k.aim_a), 240.0, 0.38, dt)
	# pressed down by it, and up again on her spring
	var pr := clampf((float(k.lid_a) + 1.25) / 0.95, 0.0, 1.0)
	k.press = maxf(pr, float(k.press) - dt * 5.0) if pr < float(k.press) else pr
	# her bob on each beat (the spring), her sway when hit, her slump while wound down
	if playing and LivingFoes.new_beat(e): k.bob_v = float(k.bob_v) - 0.35
	var ba := -260.0 * float(k.bob) - 2.0 * 0.3 * 16.0 * float(k.bob_v)
	k.bob_v = float(k.bob_v) + ba * dt; k.bob = float(k.bob) + float(k.bob_v) * dt
	var sv: Vector2 = k.sway_v; var sw: Vector2 = k.sway
	sv += (-36.0 * sw - 1.6 * sv) * dt; k.sway_v = sv; k.sway = (sw + sv * dt).limit_length(0.35)
	k.slump = move_toward(float(k.slump), 0.0 if _playing(e) else 1.0, dt * 0.8)
	(k.stage as Node3D).rotation.y = float(k.spin)
	var pd := float(k.press); var dn: Node3D = k.dancer
	dn.visible = pd < 0.97
	dn.position = Vector3(0.0, TOE + float(k.bob) * 0.06 - pd * 0.75, 0.0)
	var sl := float(k.slump); var se := sl * sl * (3.0 - 2.0 * sl)   # (wound down: she sags forward on her spring)
	dn.rotation = Vector3(pd * 1.2 + (k.sway as Vector2).y + 0.16 * se, 0.0, -(k.sway as Vector2).x + 0.06 * se)
	dn.scale = Vector3.ONE * lerpf(1.0, 0.3, pd)
	(k.spring as Node3D).scale = Vector3(1.0, POLE_L * lerpf(1.0, 0.25, pd) * (1.0 + float(k.bob) * 0.15), 1.0)
	(k.lid as Node3D).rotation.x = float(k.lid_a)
	(k.head as Node3D).rotation = Vector3(0.5 * se, 0.0, 0.18 * se)
	var arms: Array = k.arms   # (her arms come down from over her head and hang out at her sides)
	for i in arms.size():
		var s := -1.0 if i == 0 else 1.0
		(arms[i] as Node3D).rotation = Vector3(0.35 * se, 0.0, -s * 1.25 * se)
	# the key: turning as she plays, still wound down, spun back winding up, kicked by a hit
	var kr := KEY_SPIN if playing else 0.0
	if float(k.windup) > 0.0: kr = -11.0
	k.key_a = float(k.key_a) + kr * dt; k.key_kick = maxf(0.0, float(k.key_kick) - dt * 4.0)
	(k.key as Node3D).rotation = Vector3(0.0, 0.18 * float(k.key_kick) * sin(WaltzClock.game_t * 40.0), float(k.key_a))

# ---------------- hit ----------------
## the key: three hits wind her down; wound down she takes x2 (and the lid cannot shut: no spring left in her); 60 within a
## second shuts the lid; a hit on her sets her swaying on her spring
static func took(_t: ToyFoes, e: Enemies.Foe, dmg: float, _at: Vector3, _dir: Vector3, _weak: bool, part: Dictionary, _cause: String) -> float:
	var k := e.k; var id := str(part.get("id", "")); var now := WaltzClock.game_t
	if float(k.wound_until) > 0.0: dmg *= float(WOUND.mult)
	elif id == "key":
		k.key_hits = int(k.key_hits) + 1; k.key_kick = 1.0
		if int(k.key_hits) >= KEY_HITS: _wind_down(e)
	if id == "dancer": k.sway_v = (k.sway_v as Vector2) + Vector2(LivingFoes.fx_rng.randf_range(-1.6, 1.6), LivingFoes.fx_rng.randf_range(-1.2, 0.4))
	if float(k.wound_until) <= 0.0 and not _shut(e) and e.alive:
		var log: Array = k.hit_log; log.push_back(Vector2(now, dmg)); var sum := 0.0
		for i in range(log.size() - 1, -1, -1):
			var h: Vector2 = log[i]
			if now - h.x > 1.0: log.remove_at(i)
			else: sum += h.y
		if sum >= float(LID_SHUT.after) and e.hp - dmg > 0.0: _shut_lid(e); log.clear()
	return dmg

static func hurt(_t: ToyFoes, e: Enemies.Foe) -> void: e.k.reveal = 2.0

# ---------------- broken ----------------
## her spring snaps and she topples across the velvet (from one back corner of the box toward the far front one, away
## from the shot); the box runs down
static func fell(_b: ToyBreak, e: Enemies.Foe, _weak: bool, d: Vector3) -> void:
	var k := e.k; k.dead = "topple"
	var lo := LivingFoes.local_of(e, e.pos + d); var sx := 1.0 if lo.x >= 0.0 else -1.0
	var foot := Vector3(-sx * (W * 0.5 - 0.32), STAGE_Y + 0.1, -(D * 0.5 - 0.42)); var to := Vector3(sx * (W * 0.5 - 0.25), STAGE_Y + 0.12, D * 0.5 - 0.25)
	var up := (to - foot).normalized(); var fw := Vector3.UP; var rt := up.cross(fw).normalized(); fw = rt.cross(up).normalized()
	var sp := float(k.spin); var back := Basis(Vector3.UP, -sp)   # (she is under her stage: its turn undone)
	k.fall_q0 = (k.dancer as Node3D).basis.get_rotation_quaternion()
	k.fall_q1 = (back * Basis(rt, up, fw)).get_rotation_quaternion()
	k.fall_p0 = (k.dancer as Node3D).position; k.fall_p1 = back * (foot - Vector3(0.0, STAGE_Y, 0.0))
	(k.dancer as Node3D).visible = true; (k.dancer as Node3D).scale = Vector3.ONE; k.press = 0.0; k.lid_v = -4.0; k.shut_until = 0.0; k.wound_until = 0.0
	LivingFx.sfx_near("toy_mar_snap", e.pos + Vector3(0.0, STAGE_Y + 0.4, 0.0), 0.9, 0.05, 0.75)
	LivingFx.sfx_near("toy_bal_rundown", e.pos + Vector3(0.0, 1.5, 0.0), 1.0, 0.1)

static func dying(_b: ToyBreak, e: Enemies.Foe, dt: float) -> bool:
	var k := e.k; var t := float(k.dt)
	var f := clampf(1.0 - exp(-4.5 * maxf(t - 0.08, 0.0)) * cos(maxf(t - 0.08, 0.0) * 8.0), 0.0, 1.06)
	var dn: Node3D = k.dancer
	dn.basis = Basis((k.fall_q0 as Quaternion).slerp(k.fall_q1 as Quaternion, minf(f, 1.0)))
	dn.position = (k.fall_p0 as Vector3).lerp(k.fall_p1 as Vector3, minf(f * 1.15, 1.0))
	(k.spring as Node3D).scale = Vector3(1.0, POLE_L * maxf(0.35, 1.0 - t * 4.0), 1.0)
	(k.spring as Node3D).rotation = Vector3(minf(t * 3.0, 0.5), 0.0, 0.0)
	_lid_step(k, OPEN_A, 240.0, 0.38, dt); (k.lid as Node3D).rotation.x = float(k.lid_a)
	k.key_a = float(k.key_a) + KEY_SPIN * maxf(0.0, 1.0 - t / 3.5) * dt; (k.key as Node3D).rotation.z = float(k.key_a)
	(k.head as Node3D).rotation = Vector3(0.3 * minf(t * 2.0, 1.0), 0.0, 0.0)
	if t > 4.4: LivingBreak.rest(e); return true
	return false
