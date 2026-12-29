class_name GiantTale
extends RefCounted
## What the two of them do in the film once the giant has fallen (GiantSecret; (다음 버전), the owner's: "거인의 부인은 굉장히 지혜로워서 커지고
## 작아지는 약을 만들었음. 그런데 거인이 된 남편이 그 힘에 취해서 타락했고 그래서 부인을 약 보관소에 가두어논 것이었음"): his wife, who tells it from the
## cage in his storage, and the man he was. Their clips are made as the giant's own are (GiantMoves says of what), places and
## lengths in their rigs' own measure: M of it to a metre of hers as she stands life-size, in the cage from its middle.
## Nobody speaks aloud in it: her lips go by the line that stands under the picture, a syllable at a time (say).

const M := 25.5
static func m(x: float, z: float, y := 0.0) -> Vector3: return Vector3(x, y, z) * M

# ---------------- what she says, on her lips ----------------
## how wide each of the 21 vowels opens a mouth, and how round it makes it (ㅏㅐㅑㅒㅓㅔㅕㅖㅗㅘㅙㅚㅛㅜㅝㅞㅟㅠㅡㅢㅣ)
const WIDE := [0.56, 0.44, 0.54, 0.44, 0.42, 0.36, 0.42, 0.34, 0.26, 0.48, 0.40, 0.30, 0.26, 0.18, 0.36, 0.32, 0.20, 0.18, 0.14, 0.14, 0.15]
const ROUND := [0.0, 0.0, 0.0, 0.0, 0.08, 0.0, 0.06, 0.0, 0.80, 0.45, 0.40, 0.50, 0.75, 0.90, 0.50, 0.45, 0.55, 0.85, 0.05, 0.0, 0.0]
const EE := [0.0, 0.30, 0.05, 0.30, 0.0, 0.42, 0.0, 0.42, 0.0, 0.0, 0.08, 0.0, 0.0, 0.0, 0.0, 0.08, 0.10, 0.0, 0.40, 0.55, 0.70]          # (and how far it spreads her lips, how far it purses them)
const POUT := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.35, 0.12, 0.12, 0.28, 0.35, 0.60, 0.25, 0.22, 0.40, 0.60, 0.0, 0.0, 0.0]
const SYLLABLE := 0.142; const BREATH := 0.075; const STOP := 0.34   # (seconds: a syllable, between two words, at a comma or a full stop)
## the tracks for a line said from `from` on: her mouth, how round it is, how spread or pursed; shut for ㅁ ㅂ ㅍ and once it is said; and where
## a word begins (beat: her head and her brows go with it)
static func say(line: String, from := 0.0) -> Dictionary:
	var open := [[from - 0.12, 0.0]]; var rnd := [[from - 0.12, 0.0]]; var ee := [[from - 0.12, 0.0]]; var pout := [[from - 0.12, 0.0]]; var press := [[from - 0.12, 0.0]]; var beat := [[from - 0.20, 0.0]]; var t := from; var word := true; var told := -9.0
	for i in line.length():
		var c := line.unicode_at(i)
		if c < 0xAC00 or c > 0xD7A3:
			var w := STOP if line[i] in [",", ".", "?", "!", "…"] else BREATH
			if w == STOP: open.push_back([t + 0.06, 0.02]); rnd.push_back([t + 0.06, 0.0]); open.push_back([t + w - 0.04, 0.02]); ee.push_back([t + 0.06, 0.0]); pout.push_back([t + 0.06, 0.0])
			t += w; word = true; continue
		var s := c - 0xAC00; var on := s / 588; var v := (s % 588) / 28; var end := s % 28
		if word and t - told > 0.75: beat.append_array([[t - 0.06, 0.0], [t + 0.10, 0.55 + 0.45 * fposmod(i * 0.618, 1.0)], [t + 0.52, 0.0]]); told = t
		word = false
		if on in [6, 7, 8, 17]: open.push_back([t + 0.012, 0.0]); press.append_array([[t - 0.050, 0.0], [t + 0.012, 0.45], [t + 0.062, 0.0]])   # (lips together: ㅁ ㅂ ㅃ ㅍ)
		open.push_back([t + SYLLABLE * 0.52, WIDE[v] * (0.86 if end > 0 else 1.0)]); rnd.push_back([t + SYLLABLE * 0.52, ROUND[v]]); ee.push_back([t + SYLLABLE * 0.52, EE[v]]); pout.push_back([t + SYLLABLE * 0.52, POUT[v]]); t += SYLLABLE
		if end in [16, 17, 26]: open.push_back([t - 0.012, 0.0])
		elif i + 1 >= line.length() or line.unicode_at(i + 1) < 0xAC00: open.push_back([t, WIDE[v] * 0.45])
	for q: Array in [rnd, ee, pout]: q.push_back([t + 0.12, 0.0])
	open.push_back([t + 0.10, 0.0]); return {"open": open, "roar": rnd, "ee": ee, "pout": pout, "press": press, "beat": beat}
static func said(line: String) -> float: return say(line).open[-1][0]   # (how long it takes her)

# ---------------- walking ----------------
## the steps from where both feet stand together to where they do so again: n of them, one each `each` seconds, the first with foot `s`
static func walk(a: Vector3, ya: float, b: Vector3, yb: float, from: float, each: float, n: int, s := 0, lift := 1.4) -> Array:
	var o := []; var way := atan2((b - a).x, (b - a).z)
	for i in n:
		var u := minf(float(i + 1) / maxf(n - 1, 1), 1.0); var yaw := lerp_angle(way, yb, smoothstep(0.45, 1.0, u)) if i > 0 else lerp_angle(ya, way, 0.7); o.push_back([(s + i) % 2, from + i * each, from + (i + 0.94) * each, a.lerp(b, u), yaw, lift, {"hard": 0.3}])
	return o

# ---------------- how she holds things (from her chest's middle: a hand's x is out to its own side) ----------------
const RUBY_AT := Vector3(0.0, -5.5, 9.4)      # the foot of the empty bottle when it is in both her hands
const UNDER := {"at": Vector3(1.95, -6.15, 8.3), "pole": Vector3(0.7, -0.75, -0.35), "f": Vector3(-0.88, 0.02, 0.47), "p": Vector3(0.0, 1.0, 0.0), "fist": 0.10, "spread": 0.1}
const HIGH := Vector3(0.0, 1.9, 0.3)          # (and lifted, as she speaks of him)
const BEHIND := {"at": Vector3(2.20, -4.6, 7.7), "pole": Vector3(0.75, -0.7, -0.35), "f": Vector3(-0.80, 0.55, 0.22), "p": Vector3(-0.20, -0.08, 1.0), "fist": 0.22, "spread": 0.1}
const SIDE := {"at": Vector3(7.2, -10.6, 2.0), "pole": Vector3(0.6, -0.1, -0.8), "f": Vector3(0.05, -0.95, 0.30), "p": Vector3(-0.9, 0.0, -0.3), "fist": 0.22}

const GIVE_AT := Vector3(0.0, -4.2, 11.4)     # and when she holds it out to him, on her left one alone
const EASE := {"fist": 0.14, "swing": 0.04, "f": Vector3(0.17, -0.90, 0.40), "p": Vector3(-0.97, -0.16, 0.06)}   # (hanging, at ease)
const BAL := {"at": Vector3(10.2, -5.8, 3.4), "pole": Vector3(0.35, -0.85, -0.45), "f": Vector3(0.74, -0.36, 0.46), "p": Vector3(-0.30, -0.92, 0.10), "fist": 0.02, "spread": 0.22}   # (out from her side, to keep her balance)
const ELBOW := {"at": Vector3(-1.9, -7.4, 5.9), "pole": Vector3(0.85, -0.50, -0.05), "f": Vector3(-0.93, 0.10, -0.12), "p": Vector3(0.10, 0.05, -1.0), "fist": 0.30, "spread": 0.05}   # (about the other arm, as one holds oneself)
const REACH := {"at": Vector3(3.6, -1.6, 11.4), "pole": Vector3(0.7, -0.75, -0.2), "f": Vector3(-0.15, 0.42, 0.90), "p": Vector3(0.05, -0.90, 0.42), "fist": -0.05, "spread": 0.35}   # (a hand out to stop him)
const HEART := {"at": Vector3(1.9, -1.95, 4.85), "pole": Vector3(0.85, -0.62, -0.10), "f": Vector3(-0.82, 0.55, -0.12), "p": Vector3(-0.08, -0.10, -1.0), "fist": 0.10}     # (one upon her breast)
const SHIELD := {"at": Vector3(2.4, 8.6, 6.4), "pole": Vector3(1.0, -0.10, 0.12), "f": Vector3(-0.92, 0.26, 0.10), "p": Vector3(-0.05, -0.55, 0.80), "fist": 0.06, "spread": 0.15, "up": 0.22}     # (one before her eyes)

# ---------------- what once was: the two of them at their bench, as big as he is now ----------------
const SIZE := 24.4                              # (his 43 metres to a man's 1.76)
const HE := Vector3(8.2, 0.0, 83.6); const SHE := Vector3(-7.8, 0.0, 84.6)      # where they stand (in the storage), each half turned to the other
const HE_YAW := PI + 0.80; const SHE_YAW := PI - 0.80
## how he takes a thing round the middle of it, r thick, h up from its foot: his right hand on its own side of it, the thumb up along it
static func grasp(X: Transform3D, r: float, h: float, side: Vector3, along := 3.3, out_ := 0.75, left := false) -> Dictionary:
	var up := X.basis.y.normalized(); var from := (side - up * side.dot(up)).normalized(); var p := -from; var f := p.cross(up) * (-1.0 if left else 1.0); return {"w": X.origin + up * h + from * (r + out_) - f * along, "room": true, "f": f, "p": p, "fist": 0.46, "pole": Vector3(0.9, -0.55, -0.25)}
## the middle of what a hand of his holds, r thick (in his own space)
static func palm(p: GiantPose, s: int, r: float) -> Vector3:
	var b: int = GiantPose.LIMB[s][2]; var H: Array = p.who.hands[s]; return p.P[b] + p.G[b] * ((H[0] as Vector3) * 3.3 + (H[1] as Vector3) * (r + 0.75))
const HIS := {
	# she shows it him, and he takes it
	"take": {"stand": [[Vector3(4.4, 0, 0.6), 0.16], [Vector3(-4.4, 0, -0.4), -0.16]], "hips": [[0, Vector3(0.6, -0.2, 0)], [2.4, Vector3(-0.4, -0.2, 0.2)]], "lean": [[0, Vector3(0.02, 0, 0)]], "back": [[0, Vector3(0.10, 0.06, 0)], [1.8, Vector3(0.12, 0.02, 0)], [3.2, Vector3(0.02, -0.06, 0)]],
		"hand_l": [[0, {}]], "hand_r": [[0, {}], [1.0, {}], [1.95, {"at": Vector3(1.5, -4.0, 12.0)}]], "look": [[0, Vector3(1.0, 30.0, 13.0)], [1.9, Vector3(0.0, 31.5, 13.0)], [2.8, Vector3(-1.5, 35.0, 16.0)], [3.3, Vector3(-1.5, 35.0, 16.0)], [3.85, Vector3(11.4, 39.6, 11.0)], [4.6, Vector3(11.4, 39.6, 11.0)]], "eyes": [[0, 0.30]], "head": [[0, Vector3(-0.34, 0, 0)], [2.4, Vector3(-0.44, 0, 0)]],
		"smile": [[0, 0.45], [1.6, 0.70], [3.4, 0.95]], "wide": [[0, 0.15], [2.2, 0.55], [3.4, 0.45]], "open": [[2.2, 0.0], [2.8, 0.16], [4.6, 0.10]], "breath": [[0, 1.0]]},
	# and drinks: not a drop of it, as it was meant to be taken, but all there is (his eyes shut over it)
	"drain": {"stand": [[Vector3(4.4, 0, 0.6), 0.16], [Vector3(-4.4, 0, -0.4), -0.16]], "hips": [[0, Vector3(0, -0.2, 0.2)], [2.4, Vector3(0.2, 0, 0.6)]], "lean": [[0.7, Vector3(0.02, 0, 0)], [2.0, Vector3(-0.06, 0, 0)], [3.2, Vector3(-0.10, 0, 0)]], "back": [[0.7, Vector3(0.04, 0, 0)], [2.0, Vector3(-0.10, -0.04, 0)], [3.2, Vector3(-0.20, -0.06, 0)]],
		"hand_l": [[0, {}]], "hand_r": [[0.7, {"at": Vector3(3.4, -2.6, 9.4), "pole": Vector3(0.7, -0.9, -0.1), "f": Vector3(-0.35, 0.10, 0.92), "p": Vector3(-0.95, 0.05, -0.30), "fist": 0.44}]], "look": [[0.7, Vector3(-1.0, 34.5, 14.0)], [1.2, Vector3(-1.0, 36.0, 14.0)], [2.0, Vector3(-1.0, 45.0, 26.0)], [3.2, Vector3(-1.0, 51.0, 24.0)]], "eyes": [[0, 0.24]], "head": [[0, Vector3(-0.44, 0, 0)], [1.3, Vector3(-0.44, 0, 0)], [2.2, Vector3(-0.30, 0, 0)]],
		"smile": [[0.7, 0.5], [1.4, 0.1]], "open": [[1.1, 0.0], [1.7, 0.44], [3.05, 0.44], [3.3, 0.10]], "blink": [[1.45, 0.0], [1.75, 1.0], [3.4, 1.0]], "wide": [[0.7, 0.3], [1.5, 0.0]], "breath": [[0, 1.0]]},
}

# ---------------- hers ----------------
const LIPS := Vector3(0.0, -0.90, 2.39)         # (her lips, from her head's joint)
const SIP := Vector3(0.04, 0.0, -4.28)         # and close at them, on the band they stand in, to take what you hand her
const EAR_ := {"at": Vector3(4.56, 2.58, 2.58), "pole": Vector3(0.55, -0.55, 0.62), "f": Vector3(-0.27, 0.88, -0.38), "p": Vector3(-0.88, -0.07, 0.46), "fist": 0.35, "spread": 0.05, "point": 0.35, "up": 0.06}   # (a finger to her ear)
const OFFER := {"at": Vector3(5.4, -4.6, 11.2), "pole": Vector3(0.75, -0.8, -0.2), "f": Vector3(0.10, 0.12, 0.99), "p": Vector3(-0.22, 0.96, -0.10), "fist": 0.06, "spread": 0.25}                 # (an open hand: as you like)
const LAP := {"at": Vector3(2.3, -6.1, 6.4), "pole": Vector3(0.80, -0.50, -0.40), "f": Vector3(-0.62, -0.20, 0.76), "p": Vector3(0.05, -0.98, -0.16), "fist": 0.12, "spread": 0.08}
const STOOL := Vector3(-2.24, 0.0, 0.50); const ROSE := Vector3(-2.18, 0.0, 0.10); const STAND := Vector3(0.52, 0.0, -3.72)   # (metres from the cage's middle: her thimble; where she stands up; where she comes to the bars)
const YES := "그럼, 늘 곁에서 알려 드릴게요"; const NO := "알겠어요. 마음이 바뀌면 설정에서 불러 주세요"      # (to your answer, whether she may guide you)
static var _hers := {}
static func hers(nm: String) -> Dictionary:
	if _hers.is_empty(): _write()
	return _hers[nm]
static func _write() -> void:
	# at her desk, the empty bottle in her hands; she hears you, and turns on her thimble
	_hers["desk"] = {
		"sit": {"at": STOOL * M, "yaw": -PI * 0.5, "foot_l": {"at": Vector3(-1.9, 0, 8.2)}, "foot_r": {"at": Vector3(2.1, 0, 10.0)}},
		"turn": [[0.0, 0.0], [0.62, 0.0], [1.42, -1.62, 1]], "hips": [[0.0, Vector3(0, -7.0, 0)]], "lean": [[0.0, Vector3(0.04, 0, 0)], [1.4, Vector3(0.10, 0, 0)]], "back": [[0.0, Vector3(0.16, 0, 0)], [0.55, Vector3(0.14, 0, 0)], [1.0, Vector3(0.02, -0.12, 0)], [1.4, Vector3(0.02, 0, 0)]],
		"hand_l": [[0.0, UNDER]], "hand_r": [[0.0, BEHIND]], "look": [[0.0, m(-2.80, 0.50, 0.98)], [0.40, m(-2.80, 0.50, 0.98)], [0.68, m(-3.60, -0.60, 1.16)], [0.98, m(-2.10, -4.2, 1.35)], [1.30, m(0.7, -6.2, 1.5)]], "eyes": [[0.0, 0.18]], "wide": [[0.4, 0.0], [0.8, 0.55], [1.5, 0.25]], "rage": [[0.0, 0.55], [0.9, 0.35]], "open": [[0.6, 0.0], [0.95, 0.12], [1.5, 0.04]]}
	# up, and over to the bars
	var way := atan2((STAND - ROSE).x, (STAND - ROSE).z)
	_hers["rise"] = {"stand": [[ROSE * M, -PI * 0.5 - 1.62], [ROSE * M, -PI * 0.5 - 1.62]], "steps": walk(ROSE * M, -PI * 0.5 - 1.62, STAND * M, way, 2.15, 0.50, 9, 1),
		"hips": [[1.3, Vector3(0, -0.6, 0)], [2.2, Vector3(0, -0.3, 0)]], "lean": [[1.4, Vector3(0.12, 0, 0)], [2.1, Vector3(0.03, 0, 0)], [2.8, Vector3(0.05, 0, 0)]], "back": [[1.4, Vector3(0.10, 0, 0)], [2.2, Vector3(0.0, 0, 0)]],
		"hand_l": [[0.0, UNDER]], "hand_r": [[0.0, BEHIND]], "look": [[0.0, m(0.7, -6.2, 1.5)]], "wide": [[1.3, 0.35], [2.6, 0.15]], "rage": [[1.4, 0.35], [3.0, 0.15]], "smile": [[2.2, 0.0], [3.6, 0.30]]}
	# at them: she says who she is, and shows what is left of the third
	var a := "저는 거인의 아내예요. 이 약들은 모두 제가 만들었어요"; var b := "남편도 본래는 보통 사람이었어요"; var from := STAND + Vector3(-0.28, 0, 0.41); var face := atan2(0.36, -1.9)
	var s := say(a, 5.35); var q := say(b, 9.35); for k: String in s: (s[k] as Array).append_array(q[k])
	_hers["bars"] = {"stand": [[from * M, way], [(from + Vector3(-0.2, 0, 0.3)) * M, way]], "steps": [[1, 4.55, 4.98, STAND * M, lerp_angle(way, face, 0.6), 1.3, {"hard": 0.3}], [0, 5.02, 5.42, STAND * M, face, 1.1, {"hard": 0.3}]],
		"hips": [[4.6, Vector3(0, -0.3, 0)]], "lean": [[4.6, Vector3(0.05, 0, 0)], [5.5, Vector3(0.02, 0, 0)]], "back": [[4.6, Vector3(0.0, 0, 0)], [6.2, Vector3(0.0, 0.02, 0.0)], [7.6, Vector3(-0.02, -0.06, 0.02)], [9.2, Vector3(0.05, 0, 0)]],
		"hand_l": [[0.0, UNDER], [9.3, UNDER], [10.5, UNDER.merged({"at": (UNDER.at as Vector3) + HIGH}, true)]], "hand_r": [[0.0, BEHIND], [9.3, BEHIND], [10.5, BEHIND.merged({"at": (BEHIND.at as Vector3) + HIGH}, true)]],
		"look": [[4.6, m(0.75, -6.0, 1.50)], [6.9, m(0.75, -6.0, 1.50)], [7.35, m(3.6, -5.0, 2.2)], [8.0, m(3.6, -5.0, 2.2)], [8.5, m(0.75, -6.0, 1.50)], [9.2, m(0.70, -4.6, 1.18)]], "eyes": [[0.0, 0.3]], "smile": [[4.6, 0.25], [6.0, 0.42], [8.6, 0.30], [9.4, 0.05]], "rage": [[4.6, 0.10], [8.6, 0.10], [9.6, 0.45]], "breath": [[0, 1.0]]}.merged(s, true)
	# at the bench, when he was a man like others: she holds out to him what she has made
	_hers["give"] = {"stand": [[Vector3(0.3, 0, 1.0), 0.20], [Vector3(-0.2, 0, -0.7), -0.16]], "hips": [[0.0, Vector3(-0.3, -0.1, 0)], [1.8, Vector3(0.3, -0.1, 0.3)]], "lean": [[0, Vector3(0.02, 0, 0)], [1.7, Vector3(0.06, 0, 0)], [3.0, Vector3(0.01, 0, 0)]], "back": [[0, Vector3(0.04, 0.0, 0)], [1.7, Vector3(0.07, -0.08, 0)], [3.0, Vector3(0.0, 0.0, 0)]],
		"hand_l": [[0.0, UNDER]], "hand_r": [[0.0, BEHIND], [0.9, BEHIND], [1.7, HEART]], "look": [[0.0, Vector3(0.0, 29.0, 12.0)], [0.6, Vector3(0.0, 30.0, 14.0)], [1.2, Vector3(-9.6, 42.2, 13.0)], [2.3, Vector3(-9.6, 42.2, 13.0)], [2.8, Vector3(-3.0, 34.0, 14.0)], [3.5, Vector3(-9.6, 42.4, 13.0)], [4.6, Vector3(-9.6, 42.4, 13.0)]], "eyes": [[0, 0.25]], "smile": [[0, 0.55], [1.5, 0.85], [4.6, 0.80]], "wide": [[0, 0.1], [2.0, 0.3]], "open": [[0, 0.0]]}
	# he drinks, and does not stop: a hand out to him, the other at her breast
	_hers["wait"] = {"stand": [[Vector3(0.3, 0, 1.0), 0.20], [Vector3(-0.2, 0, -0.7), -0.16]], "steps": [[1, 1.15, 1.62, Vector3(-0.3, 0, 5.4), -0.06, 1.0, {"hard": 0.3}]], "lean": [[0.9, Vector3(0.0, 0, 0)], [1.7, Vector3(0.10, 0, 0)]], "back": [[0.9, Vector3(0.0, 0, 0)], [1.7, Vector3(0.06, 0, 0)]],
		"hand_l": [[0.0, {}], [0.9, {}], [1.65, REACH], [3.2, REACH]], "hand_r": [[0.0, HEART]], "look": [[0.0, Vector3(-9.6, 42.2, 13.0)], [1.0, Vector3(-8.0, 38.0, 14.0)], [1.8, Vector3(-9.6, 43.0, 13.0)]], "eyes": [[0, 0.2]], "smile": [[0.4, 0.60], [1.3, 0.0]], "rage": [[0.8, 0.0], [1.6, 0.95]], "wide": [[0.8, 0.1], [1.6, 0.75]], "open": [[1.0, 0.0], [1.5, 0.45], [2.4, 0.28], [3.4, 0.30]]}
	# below the cottage as it bursts: a step back, an arm up before her eyes, and she looks up at what he has become
	_hers["storm"] = {"stand": [[Vector3(0.7, 0, 1.6), 0.10], [Vector3(-0.8, 0, -2.2), -0.18]], "steps": [[1, 0.62, 0.98, Vector3(-1.2, 0, -8.2), -0.30, 1.2, {"hard": 0.3}]], "hips": [[0.0, Vector3(0, -0.4, 0)], [0.6, Vector3(0, -0.4, 0)], [1.0, Vector3(0, -1.9, -2.2)], [2.4, Vector3(0, -1.5, -1.4)]],
		"lean": [[0.0, Vector3(0.05, 0, 0)], [0.6, Vector3(0.05, 0, 0)], [0.85, Vector3(-0.08, 0, 0)], [1.7, Vector3(0.12, 0, 0)], [3.0, Vector3(0.05, 0, 0)]], "back": [[0.0, Vector3(0.03, 0, 0)], [0.85, Vector3(0.10, 0.10, 0)], [2.6, Vector3(-0.05, 0.06, 0)]],
		"hand_l": [[0.0, HEART], [0.6, HEART], [1.1, BAL], [1.8, BAL], [3.0, HEART]], "hand_r": [[0.0, SIDE], [0.6, SIDE], [0.98, SHIELD], [4.6, SHIELD]], "look": [[0.0, m(1.5, 57.0, 10.0)], [0.7, m(1.5, 57.0, 12.0)], [2.7, m(1.5, 57.0, 38.0)], [4.6, m(1.5, 57.0, 40.0)]], "eyes": [[0, 0.2]], "rage": [[0, 0.8], [1.0, 1.0]], "wide": [[0, 0.5], [1.2, 1.0]], "open": [[0.5, 0.1], [0.9, 0.4]], "breath": [[0, 1.8]]}
	# shut in: she looks up at him, the key turns, and she is at the bars, too late
	var bar := func(i: int, s: float) -> Dictionary: var o := GiantCage.on(i) * M; var from_ := Vector3(s, 0, 0.42).normalized(); var p := -from_; var f := (p.cross(Vector3.UP) if s > 0.0 else Vector3.UP.cross(p)); return {"w": Vector3(o.x, 1.17 * M, o.z) + from_ * 1.55 - f * 3.0, "room": true, "f": f, "p": p, "fist": 0.62, "pole": Vector3(0.55, -0.85, -0.2)}
	var near := Vector3(0.58, 0, -3.92)
	_hers["shut"] = {"stand": [[m(0.70, -2.55) + Vector3(0.2, 0, 0.9), PI - 0.1], [m(0.70, -2.55) + Vector3(-0.2, 0, -0.9), PI + 0.2]], "steps": [[1, 1.62, 1.98, m(0.62, -3.05), PI + 0.02, 1.6, {"hard": 0.4}], [0, 1.98, 2.34, near * M, PI, 1.6, {"hard": 0.4}], [1, 2.34, 2.62, near * M, PI, 1.2, {"hard": 0.3}]],
		"hips": [[0.0, Vector3(0, -0.5, 0)], [2.6, Vector3(0, -0.3, 0)]], "lean": [[0.0, Vector3(-0.04, 0, 0)], [1.6, Vector3(-0.02, 0, 0)], [2.1, Vector3(0.12, 0, 0)], [2.8, Vector3(0.05, 0, 0)]], "back": [[0.0, Vector3(-0.05, 0, 0)], [2.0, Vector3(0.04, 0, 0)], [2.9, Vector3(-0.08, 0, 0)]],
		"hand_l": [[0.0, HEART], [1.8, HEART], [2.55, bar.call(-1, -1.0)]], "hand_r": [[0.0, ELBOW], [1.8, ELBOW], [2.45, bar.call(-3, 1.0)]], "look": [[0.0, m(0.6, -7.5, 7.0)], [0.9, m(-1.5, -5.2, 2.4)], [1.7, m(-1.5, -5.2, 2.4)], [2.4, m(0.6, -7.5, 7.5)]], "eyes": [[0, 0.2]], "rage": [[0, 0.9]], "wide": [[0, 0.6], [1.5, 0.9]], "open": [[0, 0.05], [1.8, 0.3]], "breath": [[0, 1.6]]}
	# at the bars again, close up: she takes the flask you hand her (GiantSecret._quaff has it, and her hand on it), and drinks
	_hers["sip"] = {"stand": [[SIP * M + Vector3(0.2, 0, 0.7), PI - 0.08], [SIP * M + Vector3(-0.2, 0, -0.9), PI + 0.20]], "hips": [[0, Vector3(0, -0.3, 0)]], "lean": [[0.0, Vector3(0.06, 0, 0)], [0.75, Vector3(0.10, 0, 0)], [1.4, Vector3(0.0, 0, 0)], [2.3, Vector3(-0.06, 0, 0)], [2.9, Vector3(0.03, 0, 0)]], "back": [[0.0, Vector3(0.02, 0, 0)], [0.75, Vector3(0.05, 0.06, 0)], [1.6, Vector3(-0.04, 0, 0)], [2.3, Vector3(-0.13, 0, 0)], [2.9, Vector3(0.04, 0, 0)]],
		"hand_l": [[0.0, {}]], "hand_r": [[0.0, HEART]], "look": [[0.0, m(0.02, -5.30, 1.32)], [0.45, m(-0.144, -4.72, 0.98)], [0.95, m(-0.10, -4.70, 1.02)], [1.35, m(0.02, -5.30, 1.32)], [1.8, m(0.0, -5.6, 2.2)], [2.35, m(0.0, -5.6, 2.45)], [2.9, m(0.02, -5.30, 1.25)]], "eyes": [[0, 0.28]], "smile": [[0.0, 0.35], [0.9, 0.60], [1.4, 0.15], [2.7, 0.35]], "open": [[1.40, 0.0], [1.68, 0.40], [2.35, 0.40], [2.6, 0.0]], "blink": [[1.55, 0.0], [1.85, 0.9], [2.45, 0.9], [2.65, 0.0]], "wide": [[2.5, 0.0], [2.9, 0.4]], "breath": [[0, 1.0]]}
	# no bigger than a fingernail is broad: out between the bars she could not pass, a long step over the edge, and on to your hand (GiantTiny.laid_out; metres in its set)
	_hers["out"] = {"stand": [[m(0, 8.0), 0.0], [m(0, 8.0), 0.0]], "steps": walk(m(0, 8.0), 0.0, m(0.05, 12.5), 0.0, -0.5, 0.42, 8, 0, 1.8), "hips": [[0, Vector3(0, -0.3, 0)]], "lean": [[0.0, Vector3(0.06, 0, 0)], [1.0, Vector3(0.10, 0, 0)], [2.0, Vector3(0.02, 0, 0)]], "back": [[0.0, Vector3(0.04, 0, 0)], [1.8, Vector3(-0.02, 0, 0)]],
		"hand_l": [[0.0, BAL], [1.7, BAL], [2.4, EASE]], "hand_r": [[0.0, BAL], [1.3, BAL], [1.9, HEART]], "look": [[0.0, m(0.0, 13.4, 0.1)], [0.8, m(0.0, 15.0, 0.2)], [1.5, m(-1.5, 24.0, 5.0)], [2.6, m(-3.0, 26.0, 8.0)]], "eyes": [[0, 0.25]], "smile": [[0.0, 0.1], [1.8, 0.45]], "wide": [[0.0, 0.5], [2.0, 0.6]], "breath": [[0, 1.2]]}
	# on your palm: up at your face; and what she will do for you
	var c := "앞으로는 제가 귓속에서 길을 알려 드릴게요"; var d := "듣고 안 듣고는, 당신이 고르세요"; var u := say(c, 0.45); var e := say(d, 1.0)
	_hers["face"] = {"stand": [[Vector3(0.2, 0, 1.3), 0.22], [Vector3(-0.1, 0, -0.8), -0.14]], "lean": [[0.0, Vector3(0.0, 0, 0)]], "back": [[0.0, Vector3(-0.03, 0.05, 0)], [1.7, Vector3(-0.05, -0.03, 0)]], "hand_l": [[0.0, EASE]], "hand_r": [[0.0, HEART]], "look": [[0.0, m(0.0, 30.0, 11.0)]], "eyes": [[0, 0.15]], "smile": [[0, 0.6]], "breath": [[0, 1.0]]}
	# free at last: she stretches, and turns round for joy (read off the owner's films of her: WifeMoves' takes)
	_hers["free"] = {"take": {"of": "v1", "from": 0.30, "eyes": 0.9}, "look": [[0.0, m(0.35, 8.0, 3.2)]]}
	_hers["spin"] = {"take": {"of": "v3", "from": 0.75, "eyes": 0.9}, "look": [[0.0, m(0.35, 8.0, 3.2)]]}
	_hers["palm"] = {"take": {"of": "v3", "from": 4.5, "zero": 0.75, "eyes": 0.95}, "hand_r": [[0.0, {}], [0.95, {}], [1.70, EAR_], [2.40, EAR_], [3.05, OFFER]], "look": [[0.0, m(0.35, 8.0, 3.2)]]}.merged(u, true)
	# in your ear: on the edge of its hollow, her feet over the lobe, a hand on the little flap before it
	_hers["ear"] = {"sit": {"at": Vector3.ZERO, "yaw": 0.0, "foot_l": {"at": Vector3(-1.5, 0.9, 6.6), "yaw": 0.08, "pitch": 0.0}, "foot_r": {"at": Vector3(1.9, 0.5, 7.6), "yaw": -0.06, "pitch": 0.0}}, "hips": [[0.0, Vector3(0, -7.2, 0)]], "lean": [[0.0, Vector3(0.02, 0, 0)]], "back": [[0.0, Vector3(0.03, 0.10, 0)], [2.4, Vector3(0.04, 0.16, 0.02)], [4.4, Vector3(0.0, 0.12, 0)]],
		"hand_l": [[0.0, LAP]], "hand_r": [[0.0, HEART], [2.0, HEART], [2.75, OFFER], [4.2, OFFER], [5.0, LAP]],
		"look": [[0.0, m(1.5, 9.0, 0.5)], [0.8, m(3.4, 6.0, 1.0)], [5.6, m(3.4, 6.0, 1.0)]], "eyes": [[0, 0.30]], "smile": [[0.0, 0.4], [2.2, 0.35], [3.6, 0.85]], "blink": [[0.60, 0.0], [0.66, 1.0], [0.74, 0.0], [3.90, 0.0], [3.96, 1.0], [4.04, 0.0]], "breath": [[0, 1.0]]}.merged(e, true)
	# there, till you have said whether you will hear her (GiantSecret.ASKED): she looks at you, now and then down at your answers; and what she says to either
	var you := m(3.4, 6.0, 1.0); var low := m(3.0, 5.2, 0.30); var eyes := [[0.0, you]]; var tilt := [[0.0, Vector3.ZERO]]; var lip := [[0.0, 0.85], [1.2, 0.50]]
	for i in 60: var w := 3.4 + 7.2 * i; var o := 1.0 if i % 2 == 0 else -1.0; eyes.append_array([[w, you], [w + 0.40, low], [w + 1.5, low], [w + 1.95, you]]); tilt.append_array([[w + 1.7, Vector3.ZERO], [w + 2.6, Vector3(0.02, 0.0, 0.10 * o)], [w + 5.2, Vector3(0.02, 0.0, 0.10 * o)], [w + 6.2, Vector3.ZERO]]); lip.append_array([[w + 1.9, 0.45], [w + 2.6, 0.70], [w + 6.4, 0.48]])
	var sits: Dictionary = {"sit": _hers["ear"].sit, "hips": _hers["ear"].hips, "lean": _hers["ear"].lean, "back": [[0.0, Vector3(0.0, 0.12, 0)]], "hand_l": [[0.0, LAP]], "hand_r": [[0.0, LAP]], "look": [[0.0, you]], "eyes": [[0, 0.30]], "breath": [[0, 1.0]]}
	_hers["asks"] = sits.merged({"look": eyes, "head": tilt, "smile": lip, "back": [[0.0, Vector3(0.0, 0.12, 0)], [6.0, Vector3(0.02, 0.09, 0.01)]]}, true)
	var yes := say(YES, 0.80); var no := say(NO, 0.70); var nod := func(at: float, k: float) -> Array: return [[at, Vector3.ZERO], [at + 0.26, Vector3(0.24 * k, 0, 0)], [at + 0.62, Vector3(-0.03, 0, 0)], [at + 0.95, Vector3.ZERO]]
	_hers["yes"] = sits.merged({"hand_r": [[0.0, LAP], [0.30, LAP], [1.0, HEART]], "head": nod.call(0.06, 1.0), "smile": [[0.0, 0.55], [0.7, 0.95], [3.4, 0.90]], "wide": [[0.0, 0.0], [0.6, 0.25], [1.4, 0.05]], "blink": [[0.20, 0.0], [0.27, 1.0], [0.40, 0.0], [2.40, 0.0], [2.46, 1.0], [2.54, 0.0]]}, true).merged(yes, true)
	_hers["no"] = sits.merged({"hand_r": [[0.0, LAP], [1.5, LAP], [2.25, OFFER], [3.5, OFFER], [4.3, LAP]], "head": nod.call(0.06, 0.7), "smile": [[0.0, 0.45], [0.9, 0.40], [3.6, 0.75]], "blink": [[0.16, 0.0], [0.24, 1.0], [0.44, 0.0], [2.90, 0.0], [2.96, 1.0], [3.04, 0.0]]}, true).merged(no, true)
	for k: String in _hers: (_hers[k] as Dictionary).merge({"trem": [[0, 0.0]]})
