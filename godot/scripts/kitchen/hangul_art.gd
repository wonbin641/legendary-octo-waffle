class_name HangulArt
extends RefCounted
## The kitchen's Hangul fridge magnets (1.101.0): eight letters of chunky bright plastic, each its own colour, with a paler
## strip let into its strokes, two cross eyes and black magnets on its back. A letter is drawn about its own middle, 1.2 m
## each way, its front to +z

const LETTERS := ["ㅂ", "ㅁ", "ㅋ", "ㅍ", "ㅜ", "ㅓ", "ㄹ", "ㅇ"]
const COLORS := {"ㅂ": "e23a2e", "ㅁ": "2f74dc", "ㅋ": "f98a1c", "ㅍ": "8f52cf", "ㅜ": "ffce28", "ㅓ": "3fb04e", "ㄹ": "18a7a6", "ㅇ": "ff6ba3"}
const NAMES := {"ㅂ": "비읍", "ㅁ": "미음", "ㅋ": "키읔", "ㅍ": "피읖", "ㅜ": "우", "ㅓ": "어", "ㄹ": "리을", "ㅇ": "이응"}
const KEYS := {"ㅂ": "b", "ㅁ": "m", "ㅋ": "k", "ㅍ": "p", "ㅜ": "u", "ㅓ": "eo", "ㄹ": "r", "ㅇ": "ng"}
const S := 0.27; const D := 0.27  # a stroke's breadth; a letter's depth
## each letter's strokes: [x0, y0, x1, y1] from the middle of one end to the middle of the other
const STROKES := {
	"ㅂ": [[-0.44, 0.6, -0.44, -0.46], [0.44, 0.6, 0.44, -0.46], [-0.44, 0.06, 0.44, 0.06], [-0.44, -0.46, 0.44, -0.46]],
	"ㅁ": [[-0.45, 0.46, 0.45, 0.46], [-0.45, -0.46, 0.45, -0.46], [-0.45, 0.46, -0.45, -0.46], [0.45, 0.46, 0.45, -0.46]],
	"ㅋ": [[-0.5, 0.46, 0.44, 0.46], [0.44, 0.46, 0.44, -0.6], [-0.5, 0.0, 0.44, 0.0]],
	"ㅍ": [[-0.58, 0.45, 0.58, 0.45], [-0.58, -0.45, 0.58, -0.45], [-0.27, 0.45, -0.27, -0.45], [0.27, 0.45, 0.27, -0.45]],
	"ㅜ": [[-0.6, 0.24, 0.6, 0.24], [0.0, 0.24, 0.0, -0.56]],
	"ㅓ": [[0.26, 0.6, 0.26, -0.6], [-0.44, 0.04, 0.26, 0.04]],
	"ㄹ": [[-0.44, 0.48, 0.44, 0.48], [0.44, 0.48, 0.44, 0.0], [-0.44, 0.0, 0.44, 0.0], [-0.44, 0.0, -0.44, -0.48], [-0.44, -0.48, 0.46, -0.48]],
	"ㅇ": []}
## where its eyes are: [x, y] of the right one, [x, y] of the left, and their size
const EYES := {"ㅂ": [[0.44, 0.33], [-0.44, 0.33], 0.115], "ㅁ": [[0.19, 0.46], [-0.19, 0.46], 0.115], "ㅋ": [[0.16, 0.46], [-0.2, 0.46], 0.115], "ㅍ": [[0.2, 0.45], [-0.2, 0.45], 0.115], "ㅜ": [[0.21, 0.24], [-0.21, 0.24], 0.115],
	"ㅓ": [[0.36, 0.36], [0.15, 0.36], 0.098], "ㄹ": [[0.18, 0.48], [-0.2, 0.48], 0.115], "ㅇ": [[0.2, 0.37], [-0.2, 0.37], 0.115]}

static func key(ch: String) -> String: return "kk_hangul_" + str(KEYS[ch])
static func make(ch: String) -> Callable: return func(k: ArtKit) -> void: letter(k, ch)

static func letter(k: ArtKit, ch: String) -> void:
	var c := Color(COLORS[ch]); var pale := c.lerp(Color.WHITE, 0.34)
	for s: Array in STROKES[ch]:
		var a := Vector2(s[0], s[1]); var b := Vector2(s[2], s[3]); var m := (a + b) * 0.5; var w := absf(b.x - a.x) + S; var h := absf(b.y - a.y) + S
		k.paint(c, 0.0, 0.26).rbox(Vector3(w, h, D), Vector3(m.x, m.y, 0.0), 0.055, 3)
		k.paint(pale, 0.0, 0.32).rbox(Vector3(maxf(w - S * 1.3, 0.1) if w > h else S * 0.3, maxf(h - S * 1.3, 0.1) if h > w else S * 0.3, 0.02), Vector3(m.x, m.y, D * 0.5 + 0.002), 0.009, 1)
	if ch == "ㅇ":
		k.push(Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3.ZERO)); k.push(Transform3D(Basis.from_scale(Vector3(1.0, D / S, 1.0)), Vector3.ZERO)); k.paint(c, 0.0, 0.26).torus(0.43, S * 0.5, 30, 12); k.pop(); k.pop()
		k.push(Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(0.0, 0.0, D * 0.5 - 0.006))); k.paint(pale, 0.0, 0.32).torus(0.43, 0.022, 28, 6); k.pop()
	var E: Array = EYES[ch]; var lid := c.darkened(0.25)
	for j in 2: KkBase.toon_eye(k, Vector3(E[j][0], E[j][1], D * 0.5 - 0.005), Vector3(0.0, 0.0, 1.0), E[2], Vector2(-0.14 if j == 0 else 0.14, -0.1), 0.55, lid, 1.0 if j == 0 else -1.0)
	# its magnets, on its back
	k.paint("1d1c20", 0.3, 0.6)
	for p: Array in {"ㅂ": [[0.44, -0.2], [-0.44, -0.2]], "ㅁ": [[0.45, 0.0], [-0.45, 0.0]], "ㅋ": [[0.44, -0.3], [-0.2, 0.46]], "ㅍ": [[0.3, 0.45], [-0.3, -0.45]], "ㅜ": [[0.0, -0.25], [0.0, 0.24]], "ㅓ": [[0.26, 0.3], [0.26, -0.3]], "ㄹ": [[0.0, 0.0], [0.2, -0.48]], "ㅇ": [[0.43, 0.0], [-0.43, 0.0]]}[ch]:
		k.at(Vector3(p[0], p[1], -D * 0.5 + 0.01), Vector3(-PI / 2.0, 0.0, 0.0)); k.cyl(0.09, 0.09, 0.035, 14); k.pop()
