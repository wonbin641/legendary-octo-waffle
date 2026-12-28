class_name NightRaid
extends AirRaid
## The night of 최종장2 ((다음 버전), the owner's: "밤이라서 기지 작전 사령부에서 전달하는 메시지를 듣고 사격한다. 물론 육안으로도
## 보이지만, 안보이는 것들도 있다. 그런것들은 기지 작전 사령부에서 '북서쪽 전투기 2대 3km 접근중'이런식으로 브리핑해준다. 이
## 작전은 버티는것이 목적이다. 5분 버티면 비호(국군 30mm 이동식 대공포)여러대가 와서 지원해준다"): five minutes by the clock (LAST)
## in seven parts (PARTS). Of each party the command post says from where, what, how many and how far before it can be seen: a voice
## on the radio, its words, a mark on the strip of bearings (NightHud). Seen is what light falls on (seen): a flare's, or its own fire's, or
## what is near. The base puts up flares of its own (LIGHTS) till it has none left; yours go up where you look (call_flare). Only what is
## seen has a bracket and a mark to aim at, and only at that do the men at the other three guns shoot. What gets by flies on to the
## runway that is being mended behind you (guard); the drones that hover, some that dive and the 샛별-9's missiles are for the
## guns and for the Singung's post, and a gun that is struck is out for a while (Mount.out). At the end of the five minutes the 비호 are there (Rescue).

const JAM := 5            # the part in which the radio is out (PARTS)
const LAST := 300.0                                 # s (the owner's five minutes, by the clock: it waits for nobody's belt)
const FOES := {
	"dart": {"name": "자폭 드론", "hp": 3, "r": 1.25, "v": 56.0, "dive": 78.0, "from": 1500.0, "guard": 3.0, "dmg": 150.0, "asset": 9.0, "pay": 900, "eye": 900.0, "big": 0.85},
	"cross": {"name": "고속 자폭 드론", "hp": 2, "r": 1.0, "v": 78.0, "dive": 98.0, "from": 2000.0, "guard": 3.0, "dmg": 120.0, "asset": 7.0, "pay": 1100, "eye": 850.0, "big": 0.6},
	"hexa": {"name": "폭탄 투하 드론", "hp": 3, "r": 1.15, "v": 25.0, "dive": 25.0, "from": 800.0, "guard": 1.0, "dmg": 80.0, "asset": 5.0, "pay": 1000, "eye": 600.0, "big": 0.7},
	"an2": {"name": "AN-2", "hp": 120, "r": 5.6, "v": 50.0, "from": 2000.0, "guard": 9.0, "pay": 9000, "eye": 1500.0, "big": 3.2, "heavy": true},
	"jet": {"name": "전투기", "hp": 60, "r": 5.0, "v": 185.0, "from": 3000.0, "guard": 8.0, "pay": 14000, "eye": 2200.0, "big": 2.8, "heavy": true},
	"s9": {"name": "샛별-9", "hp": 110, "r": 5.0, "v": 78.0, "from": 4000.0, "guard": 0.0, "pay": 12000, "eye": 2200.0, "big": 3.0, "heavy": true},
	"msl": {"name": "공대지 미사일", "hp": 1, "r": 1.7, "v": 130.0, "guard": 5.0, "dmg": 220.0, "asset": 12.0, "pay": 400, "big": 1.0}}
## the parts of the night: when each begins, its name, what is said of it, who comes in it: [when (s after its beginning), what, how many,
## how far apart (s), from where (degrees round from the north-east, straight out to sea, + to the right), how widely spread, how far off, what the
## command post says of them ("": nothing)]
const PARTS := [
	{"at": 0.0, "name": "첫 조명탄", "sub": "빛이 닿은 것만 보이고 표시됩니다 · 5분을 버티세요", "list": [
		[0.0, "an2", 3, 2.4, 0.0, 30.0, 1500.0, "북동쪽, 안둘기 세 대, 1.5km 접근 중."], [8.0, "dart", 3, 1.4, -45.0, 14.0, 1500.0, "북쪽, 자폭 드론 세 대, 1.5km."], [18.0, "cross", 3, 1.2, 45.0, 20.0, 2000.0, "동쪽, 고속 드론 세 대, 2km 접근 중."], [27.0, "dart", 3, 1.3, 0.0, 34.0, 1500.0, "북동쪽, 드론 세 대, 1.5km."]]},
	{"at": 45.0, "name": "파도 위의 드론", "sub": "파도에 붙어 낮게 옵니다 · 물에 비친 빛을 보세요", "list": [
		[0.0, "dart", 7, 0.9, -45.0, 36.0, 1500.0, "북쪽, 소형 드론 다수, 1.5km 접근 중."], [9.0, "cross", 4, 0.9, 0.0, 30.0, 2000.0, "북동쪽, 고속 드론 네 대, 2km."], [15.0, "hexa", 3, 1.5, 45.0, 26.0, 800.0, "동쪽, 폭탄 드론 세 대, 800m. 머리 위로 온다."], [23.0, "an2", 1, 0.0, 0.0, 10.0, 2000.0, "북동쪽, 안둘기 한 대, 2km."], [32.0, "dart", 4, 1.0, 45.0, 34.0, 1500.0, "동쪽, 드론 네 대, 1.5km 접근 중."]]},
	{"at": 90.0, "name": "전투기", "sub": "순식간에 지나갑니다 · 신궁에 맡기세요", "list": [
		[0.0, "jet", 2, 0.8, -90.0, 7.0, 3000.0, "북서쪽, 전투기 두 대, 3km 접근 중!"], [8.0, "dart", 4, 1.0, 0.0, 40.0, 1500.0, "북동쪽, 드론 네 대, 1.5km."], [17.0, "cross", 4, 0.9, 45.0, 30.0, 2000.0, "동쪽, 고속 드론 네 대, 2km."], [26.0, "an2", 2, 3.0, -45.0, 20.0, 2000.0, "북쪽, 안둘기 두 대, 2km 접근 중."], [36.0, "dart", 4, 1.0, 0.0, 60.0, 1500.0, "북동쪽, 드론 네 대, 넓게 퍼져서 온다."]]},
	{"at": 140.0, "name": "어두운 바다", "sub": "기지의 조명탄이 떨어졌습니다 · 조명탄을 직접 쏘아 올리세요", "list": [
		[1.0, "an2", 4, 3.2, 45.0, 40.0, 2000.0, "동쪽, 안둘기 네 대, 2km. 불 끄고 낮게 온다."], [11.0, "hexa", 4, 1.3, 0.0, 46.0, 800.0, "북동쪽, 폭탄 드론 네 대, 800m."], [22.0, "dart", 5, 0.9, -45.0, 30.0, 1500.0, "북쪽, 드론 다섯 대, 1.5km 접근 중."], [33.0, "cross", 4, 0.9, 0.0, 50.0, 2000.0, "북동쪽, 고속 드론 네 대, 2km."], [41.0, "s9", 2, 6.0, 0.0, 34.0, 4000.0, "북동쪽, 대형 무인기 두 대, 4km. 미사일을 달고 있다."]]},
	{"at": 190.0, "name": "샛별-9", "sub": "미사일이 불꽃을 끌고 옵니다 · 쏘아 떨어뜨리거나 신궁으로 본체를 잡으세요", "list": [
		[3.0, "dart", 4, 1.0, 45.0, 34.0, 1500.0, "동쪽, 드론 네 대, 1.5km."], [13.0, "an2", 2, 3.0, -45.0, 24.0, 2000.0, "북쪽, 안둘기 두 대, 2km 접근 중."], [22.0, "cross", 5, 0.8, 0.0, 60.0, 2000.0, "북동쪽, 고속 드론 다섯 대, 2km."], [32.0, "hexa", 3, 1.2, 45.0, 40.0, 800.0, "동쪽, 폭탄 드론 세 대, 800m."], [40.0, "dart", 5, 0.9, 0.0, 70.0, 1500.0, "북동쪽, 드론 다섯 대, 1.5km."]]},
	{"at": 240.0, "name": "무전 끊김", "sub": "무전이 막혔습니다 · 엔진 소리가 나는 쪽을 찾으세요", "list": [
		[1.0, "jet", 2, 1.2, -45.0, 10.0, 3000.0, ""], [4.0, "cross", 5, 0.8, 45.0, 40.0, 2000.0, ""], [11.0, "dart", 5, 0.8, -45.0, 40.0, 1500.0, ""], [15.0, "an2", 3, 2.6, 0.0, 90.0, 2000.0, ""]]},
	{"at": 270.0, "name": "총공격", "sub": "30초만 버티면 비호가 옵니다", "list": [
		[1.5, "dart", 7, 0.6, 0.0, 180.0, 1200.0, ""], [5.0, "jet", 2, 1.0, 90.0, 10.0, 3000.0, "남동쪽, 전투기 두 대, 3km!"], [9.0, "cross", 7, 0.5, 0.0, 170.0, 1700.0, ""], [11.0, "an2", 4, 2.0, 0.0, 120.0, 1900.0, "북동쪽, 안둘기 네 대, 2km! 마지막이다!"], [18.0, "dart", 8, 0.5, 0.0, 180.0, 1300.0, ""]]}]
## the base's own flares: when, from where round, how far off, how high, how bright. None while the sea is dark (PARTS[3])
const LIGHTS := [[0.0, -34.0, 700.0, 300.0, 1.0], [0.0, 4.0, 860.0, 330.0, 1.0], [0.0, 38.0, 720.0, 290.0, 1.0], [17.0, -52.0, 640.0, 300.0, 1.0], [27.0, 16.0, 760.0, 320.0, 1.0], [30.0, 52.0, 700.0, 290.0, 0.9], [45.5, -58.0, 620.0, 280.0, 1.0], [48.0, -26.0, 700.0, 310.0, 1.0], [60.0, 40.0, 560.0, 290.0, 1.0], [71.0, 0.0, 820.0, 330.0, 1.0], [79.0, 48.0, 700.0, 290.0, 1.0],
	[91.0, -84.0, 760.0, 340.0, 1.1], [99.0, 8.0, 740.0, 300.0, 1.0], [103.0, 46.0, 680.0, 290.0, 1.0], [107.0, -44.0, 760.0, 320.0, 1.0],
	[191.0, 0.0, 860.0, 340.0, 1.1], [196.0, 46.0, 660.0, 290.0, 1.0], [207.0, -42.0, 740.0, 310.0, 1.0], [220.0, 6.0, 760.0, 310.0, 1.0], [231.0, 40.0, 640.0, 290.0, 1.0], [244.0, 0.0, 780.0, 320.0, 1.0],
	[270.5, -80.0, 640.0, 300.0, 1.1], [271.0, -40.0, 720.0, 320.0, 1.1], [271.6, 0.0, 800.0, 330.0, 1.2], [272.1, 40.0, 720.0, 320.0, 1.1], [272.7, 80.0, 640.0, 300.0, 1.1], [286.0, -20.0, 760.0, 320.0, 1.1], [287.0, 24.0, 760.0, 320.0, 1.1]]
## what is said besides: by whom, what, and by whose voice (tools/coast/voice.py speaks them all; `NightRaid.lines`)
const SAYS := {
	"flares": ["사령부", "조명탄이 떨어졌다. 지금부터는 직접 밝혀라."], "jam": ["사령부", "치직… 북쪽… 치지직… 안 들린다… 치직…"], "all": ["사령부", "전 방향이다! 30초만 버텨라, 비호가 간다!"], "minute": ["사령부", "1분 남았다. 비호가 산길을 내려오고 있다."],
	"down0": ["소대장", "격추! 한 대 떨어졌다!"], "down1": ["소대장", "좋아! 바다로 떨어진다!"], "down2": ["소대장", "명중이다! 다음 놈 찾아!"], "run0": ["사령부", "활주로에 떨어졌다! 놓치지 마라!"], "run1": ["사령부", "활주로가 위험하다! 전부 막아라!"], "gun": ["소대장", "진지가 맞았다! 고개 숙여!"],
	"biho": ["비호", "여기는 비호! 지금부터 우리가 맡는다."], "end": ["사령부", "잘 버텼다, 강릉. 이제 우리가 북으로 간다."]}
const NAMES := {"an2": "안둘기", "dart": "드론", "cross": "고속 드론", "hexa": "폭탄 드론", "jet": "전투기", "s9": "대형 무인기"}      # as the command post calls them
const ROUND_NAMES := ["북동", "동", "남동", "남", "남서", "서", "북서", "북"]      # every 45 degrees round from straight out to sea

const LIT := 0.095; const LIT_BIG := 0.050        # so much light on it and it is seen (NightSky.on: a flare gives 0.36 at 600 m and 0.13 at a kilometre): the small ones, the big ones
const NEAR_BY := [140.0, 240.0]; const KEEP := 1.3      # ...or so near (하드모드, 이지모드); how long it stays in the eye after. Further off than its "eye" (FOES; a fifth more in 이지모드) nothing is made out, lit or not: what the command post tells of comes out of the dark
const FIRST_AGE := 10.24                           # how long the first of the base's flares has burned as the fight begins (s)
const TUBES := 3; const TUBE_T := 20.0; const UP_T := 1.7     # your own flares: how many at once, how long till one more is there, how long one takes to go up
const TUBE_FAR := 640.0; const TUBE_HIGH := 285.0            # ...where it opens: so far off the way you look, so high
const GOES := {"dart": [0.15, 0.13, 0.06], "cross": [0.15, 0.11, 0.05], "hexa": [0.34, 0.38, 0.28], "msl": [0.24, 0.30, 0.22]}      # what each goes for: you, another gun, the Singung's post; the rest the runway
const GUN_OUT := 9.0; const POST_OUT := 9.0       # s for which a gun that is struck does not fire, and the Singung's two are busy with themselves
const SLOW := 3.0                                  # (slow(): 이지모드)
const MEND := 4.0; const AID := 220.0             # at each new part: what the runway gets back, and you
const OVER_ALT := 62.0                            # how high what is bound for the runway goes over the guns and the pines
const BLAZE := 1.1                                # no flash, however near, throws more on the hill than this (a flare at 650 m: 0.3)
const LIFT := [0.5, 5.0]                           # how much brighter what a flare lights is shown than it is: near by, 850 m off
const WING := {"dart": 1.3, "cross": 1.0, "hexa": 0.9, "an2": 9.0, "jet": 5.6, "s9": 10.0}      # half its wings (m)
const ALOFT := 0.22                               # how much of what lights the hill all round gets to what flies out there: from under it is dark
const TELL_T := 18.0; const TELL_OUT := 3.0       # how long the command post's mark stays, and how long it takes to fade: from when the first of them is seen, if that is sooner
const TRUCKS := [Vector3(-70.0, 0.0, 39.5), Vector3(-51.0, 0.0, 39.5), Vector3(55.0, 0.0, 39.5), Vector3(74.0, 0.0, 39.5)]      # where the 비호 stop, on the road behind, two past each end of the guns, so that they fire past them and not through them (Rescue: their model is still to come)

var night: NightSky; var part := -1; var coming: Array = []; var ups: Array = []; var tubes := TUBES; var tube_t := 0.0; var _light := 0
var calls: Array = []                 # what the command post has told of: {kind, n, deg, dist, v, t, text}: the strip's marks, till each has faded
var radio := {}; var _said_q: Array = []; var _quiet := 0.0       # what is being said: {who, text, t, long, jam}; what waits; till when nobody else speaks
var group := 0; var _grp := 0; var news := 0; var put_up := 0;      # (parties told of, and flares of ours, since it began: what the copies of 협동 are compared by)
var helping := false; var rescue: Rescue = null; var crewed := false
var _down_i := 0; var _down_t := 0.0; var _run_i := 0

static func night_total() -> int:
	var n := 0
	for w: Dictionary in PARTS: for e: Array in w.list: n += int(e[2])
	return n
static func night_counts() -> Dictionary:
	var out := {}
	for w: Dictionary in PARTS: for e: Array in w.list: out[e[1]] = int(out.get(e[1], 0)) + int(e[2])
	return out
## their cards in the book (Codex.foes), every number out of the tables above
static func cards() -> Array:
	var C := night_counts(); var out := []
	var card := func(k: String, o: Dictionary) -> void:
		var K: Dictionary = FOES[k]; var e := {"st": ["최종장2"], "name": K.name, "hp": Codex.n(K.hp) + " (발칸 한 발에 1)", "speed": Codex.ms(K.v), "arms": "없음", "trait": "", "skill": "없음", "pay": K.pay}; e.merge(o, true); out.push_back(e)
	var hurts := func(k: String) -> String: return "활주로 -%s · 나를 노리면 %s" % [Codex.num(FOES[k].guard), Codex.num(FOES[k].dmg)]
	card.call("dart", {"arms": "제 몸", "dmg": hurts.call("dart"), "speed": Codex.ms(FOES.dart.v) + " · 내려꽂힐 때 " + Codex.ms(FOES.dart.dive), "trait": "%d대 · 불을 끄고 파도에 붙어 옴 · 조명탄이나 불빛이 닿거나 %s m 안에 들어와야 보임 · 이 책의 수치는 하드모드 기준" % [C.dart, Codex.num(NEAR_BY[0])], "skill": "대부분 뒤의 활주로로 지나가고, 더러는 발칸과 신궁포대로 내려꽂힘 · 맞은 발칸은 %s초 동안 쏘지 못함" % Codex.num(GUN_OUT)})
	card.call("cross", {"arms": "제 몸", "dmg": hurts.call("cross"), "speed": Codex.ms(FOES.cross.v) + " · 내려꽂힐 때 " + Codex.ms(FOES.cross.dive), "trait": "%d대 · 작고 빠름" % C.cross, "skill": "좌우로 크게 흔들며 날아옴"})
	card.call("hexa", {"arms": "소형 폭탄", "dmg": "폭탄 하나에 " + str(hurts.call("hexa")), "trait": "%d대 · 프로펠러 여섯 개 · 가까운 바다에서 나타남" % C.hexa, "skill": "발칸이나 신궁포대 위에 떠서 %s초마다 폭탄을 하나씩 떨굼" % Codex.num(OVER_T[0])})
	card.call("an2", {"arms": "양쪽 기관총 두 정 · 폭탄", "dmg": "기관총 한 발 %s · 활주로까지 가면 활주로 -%s" % [Codex.num(STRAFE), Codex.num(FOES.an2.guard)], "trait": "%d대 · 무전에서는 안둘기 · 뒤바람을 타고 낮게 바다를 건너옴 · 신궁에 맡길 수 있음" % C.an2, "skill": "진지 위를 지나 활주로로 곧장 감 · 지나가며 기관총을 쏨"})
	card.call("jet", {"arms": "기관포 · 폭탄", "dmg": "기관포 한 발 %s · 활주로에 폭탄을 떨구면 활주로 -%s" % [Codex.num(STRAFE), Codex.num(FOES.jet.guard)], "trait": "%d대 · 최종장2에만 나옴 · 3 km에서 불러 주고 16초면 머리 위 · 꼬리의 불꽃이 멀리서 보임 · 신궁에 맡길 수 있음" % C.jet, "skill": "진지를 기관포로 훑고 활주로를 폭격한 뒤, 크게 돌아 한 번 더 옴"})
	card.call("s9", {"arms": "공대지 미사일 여덟 발", "dmg": "미사일 한 발에 활주로 -%s · 나를 노리면 %s" % [Codex.num(FOES.msl.guard), Codex.num(FOES.msl.dmg)], "trait": "%d대 · 높은 구름 밑에서 멀리서 쏨 · 신궁에 맡기는 편이 빠름" % C.s9, "skill": "한 번 들어올 때마다 두 발씩 쏘고 돌아 나갔다가 다시 들어옴"})
	card.call("msl", {"arms": "제 몸", "dmg": hurts.call("msl"), "trait": "샛별-9가 쏨 · 불꽃이 밝아 늘 보임 · 총으로 쏘아 떨어뜨릴 수 있음 · 처치 수에는 들지 않음", "skill": "연기를 끌며 활주로나 진지로 날아옴"})
	return out
## which way that is, in words: "북동쪽"
static func named(deg: float) -> String: return ROUND_NAMES[posmod(roundi(deg / 45.0), 8)] + "쪽"
## a line of the command post's as it is with more of us (협동: there are more of them than it says alone)
static func many(tx: String) -> String:
	for w: String in ["한", "두", "세", "네", "다섯", "여섯"]: tx = tx.replace(" " + w + " 대", " 여러 대")
	return tx
## everything that is spoken in the night: [clip, who, words]. The recordings are made from this list
static func lines() -> Array:
	var out: Array = []
	for i in PARTS.size():
		var l: Array = PARTS[i].list
		for j in l.size():
			if str(l[j][7]) == "": continue
			out.push_back(["f3_c%d%d" % [i, j], "사령부", l[j][7]]); var m := many(l[j][7]); if m != l[j][7]: out.push_back(["f3_c%d%dm" % [i, j], "사령부", m])
	for k: String in SAYS: out.push_back(["f3_" + k, SAYS[k][0], SAYS[k][1]])
	for i in NightFilm.TOLD.size(): out.push_back(["f3_film%d" % i, NightFilm.TOLD[i][1], NightFilm.TOLD[i][2]])
	return out

func table() -> Dictionary: return FOES
func all_told() -> int: return night_total()
func fell_say() -> String: return "활주로가 끊겼습니다 · 일어나면 활주로 45%로 다시 버팁니다"
func light() -> bool: call_flare(); return true
func hello(touch: bool) -> String: return "사령부가 말하는 쪽으로 돌리세요" + ("" if touch else " · T 조명탄 · F 신궁 · 오른쪽 버튼 확대 · E 내리기")
func off_say() -> String: return "탄띠는 내려와 있어도 갈립니다 · 다른 발칸에 앉거나 신궁 포대 계단을 올라가 장전을 도우세요"
func setup(a: Airbase, S: Dictionary) -> void:
	night = (a as Coast).night; spares["jet"] = []; super.setup(a, S); plan = PARTS; voice.bed = "f3_sea"; voice.more = ["f3_tube", "f3_pop", "f3_jet", "f3_ours", "f3_30mm", "f3_noise"]
	for q: Array in lines(): voice.more.push_back(q[0])
	Snd.hold("f3_", ["f3_30mm", "f3_jet", "f3_noise", "f3_pop", "f3_tube"])      # (all else of its own is somebody speaking, or a bed)
	night.show.mirror(seat)
	for k: String in crowds: if crowds[k].mi.layers == 1: crowds[k].mi.layers = 1 << (NightLook.FLYER - 1)
	a.boom.told = _bang
## what goes off gives light
func _bang(p: Vector3, big: float, late: float) -> void: if late <= 0.0: night.flash(p, minf(1.3e5 * big, BLAZE * p.distance_squared_to(night.at_guns)), 0.18 + 0.12 * big)
func hang_up(kind: String, n: int) -> void:
	var was: Array = spares[kind].duplicate()
	if kind == "jet":
		while spares.jet.size() < n: var r := RaiderArt.make(ab.G, Transform3D(Basis.IDENTITY, Vector3(0, -400, 0))); ab.dress(r, Color(0.02, 0.02, 0.02)); r.root.visible = false; spares.jet.push_back(r)
	else: super.hang_up(kind, n)
	for r in spares[kind]: if not was.has(r): _aloft(r.root); if kind != "jet": r.mat.set_shader_parameter("amb", ALOFT); ab.dress(r, Color(0.012, 0.014, 0.013))      # (a dark sea under it)
## what flies is lit by the flares wherever they hang (NightLook's lamps), not by the shadows' lamp of the place the guns are at
static func _aloft(n: Node) -> void:
	if n is VisualInstance3D and n.layers == 1: n.layers = 1 << (NightLook.FLYER - 1)
	for c in n.get_children(): _aloft(c)
func _take(kind: String):
	if kind != "jet": return super._take(kind)
	hang_up(kind, 1); var r = spares.jet.pop_back(); r.root.visible = true; r.power = 0.8; r.gear = 0.0; return r
func _looks(kind: String, r) -> Array: return r.parts() if kind == "jet" else super._looks(kind, r)

func begin(g) -> void:
	super.begin(g); wt = 0.0; part = -1; group = 0; news = 0; put_up = 0; tubes = TUBES; tube_t = 0.0; _light = 0; crew_t = 2.0; _down_i = 0; _down_t = 0.0; _run_i = 0; helping = false
	coming.clear()
	for i in plan.size():
		for j in plan[i].list.size(): var e: Array = plan[i].list[j]; coming.push_back([float(plan[i].at) + float(e[0]), i, j, e])
	coming.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0]); _next = 0
	first_light()
## the first flares, up already as the fight begins: the film ends under them (NightFilm), and so does the way past it
func first_light(age := FIRST_AGE) -> void:
	night.clear(); _light = 0
	while _light < LIGHTS.size() and float(LIGHTS[_light][0]) <= 0.0: var q: Array = LIGHTS[_light]; _light += 1; night.pop(_out(q[1], q[2], q[3]), q[4], maxf(0.0, age - 0.45 * (_light - 1)))
func clear() -> void:
	super.clear(); ups.clear(); calls.clear(); radio = {}; _said_q.clear(); _quiet = 0.0; _late.clear(); _oil.clear()
	if rescue != null: rescue.gone(); rescue = null
	if night != null: night.clear()
func gone() -> void:
	if rescue != null: rescue.gone(); rescue = null
	if ab != null: ab.boom.told = Callable()
	night = null; super.gone()
func _out(deg: float, far: float, high: float) -> Vector3: var p := bearing(deg) * far; p.y = high; return p

# ---------------- the clock ----------------
## (the five minutes: at their own pace whatever becomes of the belts, not as the day's waves, which wait for them)
func tempo() -> float: return 1.0
func lull() -> float: return 0.0
func left() -> float: return maxf(0.0, LAST - wt)
func _waves(dt: float) -> void:
	if game.ended or over: return
	clocked(dt)
	while _next < coming.size() and wt >= float(coming[_next][0]): _sent(coming[_next]); _next += 1
	for q: Array in _queue.duplicate(): if wt >= float(q[0]): _queue.erase(q); _grp = q[4]; send(q[1], q[2], q[3]); _grp = 0
	if wt >= LAST: relieved()
## what each copy of the game does by its own clock (협동: those that are not the host's as well)
func clocked(dt: float) -> void:
	wt += dt
	while part + 1 < PARTS.size() and wt >= float(PARTS[part + 1].at): _part(part + 1)
	while _light < LIGHTS.size() and wt >= float(LIGHTS[_light][0]): var q: Array = LIGHTS[_light]; _light += 1; _up(_out(q[1] + randf_range(-3, 3), q[2], q[3]), q[4], false)
	if wt >= LAST - 62.0 and not said.has("minute"): said["minute"] = true; speak("minute")
	if wt >= LAST - Rescue.COME and rescue == null: rescue = Rescue.new(self, LAST - wt)
func _part(i: int) -> void:
	part = i; wave = i; game.say_banner(PARTS[i].name, PARTS[i].sub, 3.2)
	if i == 0: voice.here("f1_siren", 0.5)
	else:
		if not player.out and player.hp > 0.0: player.hp = minf(player.max_hp, player.hp + AID)
		if co == null or co.leads: guard = minf(GUARD, guard + MEND)
		game.say_feed("응급 처치 · 체력 +%d · 활주로 복구 +%d" % [int(AID), int(MEND)])
	match i:
		3: speak("flares")
		JAM: speak("jam", true)
		6: speak("all")
## a party on its way: told of, and sent one after another
func _sent(c: Array) -> void:
	var e: Array = c[3]; group += 1
	for i in int(e[2]):
		var k := (float(i) / (int(e[2]) - 1) - 0.5) if int(e[2]) > 1 else 0.0      # (side by side over its width, in no order)
		_queue.push_back([wt + float(e[3]) * i, e[1], float(e[4]) + float(e[5]) * (k if i % 2 == 0 else -k) + R.randf_range(-0.12, 0.12) * float(e[5]), float(e[6]), group])
	tell(int(c[1]), int(c[2]), int(e[2]), group)
	if co != null and co.leads: co.say(["party", c[1], c[2], int(e[2]), group])
## the command post tells of party j of part i
func tell(i: int, j: int, n: int, grp: int) -> void:
	var e: Array = PARTS[i].list[j]; news += 1
	if str(e[7]) == "":
		if i == JAM: _say("사령부", "치직… 치지직…", "f3_noise", true)      # (somebody tells of it, and not a word gets through)
		return
	var more := n > int(e[2]); var tx: String = many(e[7]) if more else str(e[7]); var clip := "f3_c%d%d" % [i, j] + ("m" if more and tx != str(e[7]) else "")
	calls.push_back({"kind": e[1], "n": n, "deg": float(e[4]), "dist": float(e[6]), "v": float(FOES[e[1]].v), "t": 0.0, "grp": grp, "some": more or n > 6}); _say("사령부", tx, clip)
## something said on the radio, once nobody else speaks. What waits too long is not said any more
func speak(k: String, jam := false) -> void: _say(SAYS[k][0], SAYS[k][1], "f3_" + k, jam)
func _say(who: String, tx: String, clip: String, jam := false) -> void: _said_q.push_back({"who": who, "text": tx, "clip": clip, "t": 0.0, "wait": 0.0, "jam": jam, "long": 3.0})
func _radio(dt: float) -> void:
	_quiet = maxf(0.0, _quiet - dt); _down_t = maxf(0.0, _down_t - dt)
	if not radio.is_empty(): radio.t += dt; if radio.t > radio.long + 1.4: radio = {}
	for q: Dictionary in _said_q: q.wait += dt
	_said_q = _said_q.filter(func(q: Dictionary) -> bool: return q.wait < 6.0)
	if _said_q.is_empty() or _quiet > 0.0: return
	radio = _said_q.pop_front(); var l := Snd.takes(radio.clip); radio.long = l[0].get_length() if not l.is_empty() else 1.0 + 0.11 * str(radio.text).length()
	_quiet = float(radio.long) + 0.25; if not l.is_empty(): voice.here(radio.clip, 0.95)
	else: voice.here("f1_radio", 0.45)

func update(dt: float) -> void:
	if not on: return
	super.update(dt); _radio(dt); _flares(dt); _eyes(dt); _glows()
	for c: Dictionary in calls: c.t += dt
	for f in list: if f.grp > 0 and f.shown > 0.0: for c: Dictionary in calls: if c.grp == f.grp: c.t = maxf(c.t, TELL_T - TELL_OUT)
	calls = calls.filter(func(c: Dictionary) -> bool: return c.t < TELL_T)
	if rescue != null: rescue.step(dt)

# ---------------- light, and what it shows ----------------
func seen(f) -> bool: return f.shown > 0.0
## what a flare lights is seen with the eye alone: the further off, the brighter it is shown for the light that is on it, and as
## a pale stroke of its wings besides; out of the light nothing is, but for the glow at an AN-2's engine when it is near enough
func lift(f: Flyer) -> float: return minf(f.lit, 0.45) * lerpf(LIFT[0], LIFT[1], smoothstep(150.0, 850.0, f.at.distance_to(player.pos))) if f.shown > 0.0 else 0.0
func _draw() -> void:
	super._draw(); var n := 0; var e := player.pos; var show := night.show
	for f in list:
		if f.gone or f.kind == "msl" or f.state == "fall": continue
		if f.rig != null and f.kind != "jet": f.rig.mat.set_shader_parameter("lift", Vector3(1.0, 0.80, 0.52) * lift(f))
		if n >= NightLook.CATCH: continue
		var d: float = f.at.distance_to(e); var k := smoothstep(280.0, 760.0, d) * clampf(f.lit * 3.0, 0.0, 1.0) * clampf(f.shown * 2.0, 0.0, 1.0)
		if k > 0.01: show.caught(n, f.at, f.b.x * float(WING[f.kind]) * (1.0 if f.heavy else grow(f.at)), k * (0.95 if f.heavy else 0.80), fmod(f.ph, 1.0)); n += 1
	show.glint.visible_instance_count = n
func _eyes(dt: float) -> void:
	var e := seat.you(); var near: float = NEAR_BY[0 if hard else 1]; var need := 1.0 if hard else 0.7; var out_ := 1.0 if hard else 1.2
	for f in list:
		var d: float = f.at.distance_to(e); f.lit = night.on(f.at); var lit: bool = f.kind == "msl" or f.state == "fall" or f.flash > 0.0 or d < near or (d < float(f.K.eye) * out_ and f.lit > (LIT_BIG if f.heavy else LIT) * need)
		f.shown = KEEP if lit else maxf(0.0, f.shown - dt)
## what burns in the air is a light over the sea: wrecks, missiles, the Singung's round, the jets' tails
func _glows() -> void:
	for f in list:
		if f.gone: continue
		if f.state == "fall": night.burn("w%d" % f.get_instance_id(), f.at, 5.5e4 * float(f.K.big) / 3.0)
		elif f.kind == "msl": night.burn("m%d" % f.get_instance_id(), f.at, 7.0e3)
		elif f.kind == "jet": night.burn("j%d" % f.get_instance_id(), f.at - f.vel.normalized() * 9.0, 9.0e3)
	if shot != null: night.burn("shot", shot_at, 1.4e4)
## a flare on its way up, from the base (or from the tubes behind you)
func _up(p: Vector3, power: float, yours: bool) -> void: put_up += int(yours); ups.push_back([UP_T, p, power, yours]); voice.far("f3_tube", 1.0 if yours else 0.55, Vector3(6.0 if yours else 60.0, 16.0, 26.0 if yours else 160.0))
func _flares(dt: float) -> void:
	if tubes < TUBES: tube_t += dt * (1.0 if hard else 1.3); if tube_t >= TUBE_T: tube_t = 0.0; tubes += 1; Snd.play("ui_tick")
	for u: Array in ups.duplicate():
		var was := float(u[0]); u[0] = was - dt; var k := clampf(1.0 - float(u[0]) / UP_T, 0.0, 1.0); var from := Vector3(u[1].x * 0.12, 18.0, 30.0); var q := from.lerp(u[1], k); q.y = lerpf(from.y, u[1].y, 1.0 - (1.0 - k) * (1.0 - k))
		ab.boom.glow_at(q, Vector3.ZERO, 0.10, 1.1, 0.0, AirBoom.SPARK)
		if float(u[0]) <= 0.0: ups.erase(u); night.pop(u[1], u[2]); voice.far("f3_pop", 1.2, u[1])
## one that a friend has put up (협동: CrewNight)
func up(p: Vector3, who: String) -> void: if on and not game.ended: _up(p, 1.0, true); game.say_feed("%s · 조명탄" % who)
## one of yours (T): out where you look
func call_flare() -> bool:
	if not on or over or game.ended: return false
	if tubes <= 0: game.say_hint("조명탄 장전 중 · %d초" % ceili((TUBE_T - tube_t) / (1.0 if hard else 1.3)), 1.4); Snd.play("empty"); return false
	tubes -= 1; var y := player.yaw; var p := Vector3(-sin(y), 0.0, -cos(y)) * TUBE_FAR; p.y = TUBE_HIGH; _up(p, 1.0, true); game.say_feed("조명탄 발사 · " + named(rad_to_deg(-y)))
	if co != null: co.say(["flare", p])
	return true

# ---------------- those that come ----------------
func send(kind: String, deg: float, from := 0.0) -> Flyer:
	var f := Flyer.new(); var K: Dictionary = FOES[kind]; f.kind = kind; f.K = K; f.hp = K.hp; f.top = K.hp; f.r = K.r; f.heavy = K.get("heavy", false); f.weight = 1.0 if f.heavy else 0.0; f.counts = true; f.ph = R.randf() * TAU; f.side = 1.0 if R.randf() < 0.5 else -1.0; f.shown = 0.0; f.grp = _grp; sent += 1
	var d := bearing(deg); f.at = d * (from if from > 0.0 else float(K.from))
	match kind:
		"dart", "cross": f.alt = R.randf_range(17.0, 40.0) if kind == "dart" else R.randf_range(24.0, 56.0); f.at.y = f.alt; f.go("come"); _aim(f)
		"hexa": f.alt = R.randf_range(34.0, 46.0); f.at.y = f.alt; f.go("come"); _aim(f)
		"an2": f.alt = R.randf_range(38.0, 64.0); f.at.y = f.alt; f.rig = _take(kind); f.go("pass"); f.goal = _run(); f.goal_at = _where(f.goal, f.alt)
		"jet": f.alt = R.randf_range(135.0, 175.0); f.at.y = f.alt + 90.0; f.rig = _take(kind); f.go("run"); f.goal_at = Vector3(R.randf_range(-14, 14), f.alt, 0.0); f.n = 1
		"s9": f.alt = R.randf_range(240.0, 300.0); f.at.y = f.alt; f.rig = _take(kind); f.go("run"); f.goal_at = Vector3(0, f.alt, 0); f.n = 8
	f.vel = (f.goal_at - f.at).normalized() * float(K.v); f.b = facing(f.vel); list.push_back(f)
	if co != null: co.born(f)
	return f
func _run(): return ab.assets[0]
func _where(a: Dictionary, high := -1.0) -> Vector3: return a.at + Vector3(R.randf_range(-1, 1) * float(a.w), high if high >= 0.0 else float(a.mid), R.randf_range(-0.4, 0.4) * float(a.w))
## what it is for: you, another gun, the Singung's post, or the runway
func _aim(f: Flyer) -> void:
	if co != null and not co.leads: return
	var g: Array = GOES[f.kind]; var x := R.randf() / (1.0 if hard else 0.8); f.at_you = x < float(g[0]); f.goal = null
	if f.at_you:
		if co != null: f.you = co.pick()
		f.goal_at = _eye(f)
	else:
		if x < float(g[0]) + float(g[1]): var guns_: Array = ab.assets.filter(func(a: Dictionary) -> bool: return a.k == "gun" and not (seat.on and ab.posts[a.i] == seat.gun)); f.goal = guns_[R.randi() % guns_.size()]
		elif x < float(g[0]) + float(g[1]) + float(g[2]): f.goal = ab.assets[-1]
		else: f.goal = _run()
		f.goal_at = _where(f.goal)
	if co != null and f.id > 0: co.turned(f)
## low over the waves; what goes on to the runway up over the bluff and the pines in good time
func _dart(f: Flyer, dt: float) -> void:
	if f.state == "come" and f.at.z > -420.0: f.alt = move_toward(f.alt, OVER_ALT if f.goal != null and f.goal.k == "run" else maxf(f.alt, 27.0), dt * 13.0)
	super._dart(f, dt)
## the AN-2: straight on, over your heads and away to the runway, its side guns on you as it goes by; and its bombs there
func _an2(f: Flyer, dt: float) -> void:
	if f.state == "fall": _fall(f, dt); return
	var to := f.goal_at - f.at; var v := float(f.K.v) * (1.0 if hard else 0.9); var head := atan2(f.vel.x, f.vel.z); var d := wrapf(atan2(to.x, to.z) - head, -PI, PI); var turn := clampf(d * 0.8, -0.16, 0.16); head += turn * dt
	var alt := f.alt if f.at.z < -300.0 else maxf(f.alt, OVER_ALT + 6.0)
	f.vel = Vector3(sin(head), clampf((alt + 3.0 * sin(f.t * 0.6 + f.ph) - f.at.y) * 0.03, -0.10, 0.14), cos(head)) * v; f.at += f.vel * dt; f.roll = lerpf(f.roll, turn * 1.9 + 0.05 * sin(f.t * 0.9 + f.ph), 1.0 - exp(-dt * 1.6)); f.b = facing(f.vel, -f.roll) * Basis(Vector3.RIGHT, 0.02 * sin(f.t * 0.7))
	_strafe(f, dt); if f.smoke > 0.0 and f.rig.gun.any(func(q: Vector3) -> bool: return q.z > 0.02): f.shown = KEEP      # (its guns' fire gives it away)
	f.rig.ail = -turn * 40.0; f.rig.rud = turn * 25.0; _pose(f, dt)
	if Vector2(to.x, to.z).length() < 120.0: _through(f, 4)
## over the runway: its bombs; then it is gone
func _through(f: Flyer, n: int) -> void:
	if co != null and not co.leads: return
	_bombs(f.at, f.vel, n); if co != null: co.say(["bombs", f.at, f.vel, n])
	f.live = false; f.gone = true; passed += 1; _put_back(f); if co != null: co.say(["left", f.id])
	_cost(float(f.K.guard), ab.assets[0].at, 1.0)
func _bombs(p: Vector3, v: Vector3, n: int) -> void:
	for i in n:
		var q := p + v.normalized() * 26.0 * i + Vector3(randf_range(-9, 9), 0, 0); q.y = maxf(0.0, ab.lay(q.x, q.z)) + 0.5
		_late.push_back([0.9 + 0.22 * i, q])
var _late: Array = []
## a jet: at the guns, its cannon on them as it comes; over them to the runway, its bombs there; out in a wide turn, once more, and home
func _other(f: Flyer, dt: float) -> void:
	if f.kind != "jet": return
	if f.state == "fall": _fall(f, dt); return
	var to := f.goal_at - f.at; var flat := Vector2(to.x, to.z).length(); var v := float(f.K.v) * (1.0 if hard else 0.88); var head := atan2(f.vel.x, f.vel.z); var d := wrapf(atan2(to.x, to.z) - head, -PI, PI); var turn := clampf(d * 1.2, -0.36, 0.36); head += turn * dt
	f.vel = Vector3(sin(head), clampf((f.goal_at.y - f.at.y) * 0.006, -0.16, 0.24), cos(head)).normalized() * v; f.at += f.vel * dt; f.roll = lerpf(f.roll, clampf(turn * 3.4, -1.25, 1.25), 1.0 - exp(-dt * 2.6)); f.b = facing(f.vel, -f.roll); f.rig.power = lerpf(f.rig.power, 1.0 if f.state != "run" else 0.75, 1.0 - exp(-dt * 2.0)); f.rig.root.global_transform = Transform3D(f.b.scaled(Vector3.ONE * lerpf(1.0, grow(f.at), 0.35)), f.at); f.rig.pose()
	if f.burst < 9.0 and f.at.distance_to(seat.you()) < 420.0: f.burst = 99.0; voice.far("f3_jet", 1.5, f.at)      # (as it goes over)
	var lead: bool = co == null or co.leads
	match f.state:
		"run":
			if flat < 980.0 and flat > 330.0 and absf(d) < 0.12: _rake(f, dt, flat)
			if flat < 150.0 and lead: _on(f, "over", _where(_run(), f.alt + 40.0))
		"over":
			if flat < 330.0 and lead:
				_bombs(f.at, f.vel, 5); if co != null: co.say(["bombs", f.at, f.vel, 5])
				_cost(float(f.K.guard), ab.assets[0].at, 1.0); _on(f, "out", _out(R.randf_range(-80.0, 80.0), 2300.0, f.alt + 130.0))
		"out": if (flat < 700.0 or f.st > 26.0) and lead: _on(f, "run" if f.n > 0 else "leave", Vector3(R.randf_range(-14, 14), f.alt, 0.0) if f.n > 0 else _out(-60.0 - R.randf() * 60.0, 6000.0, 600.0)); f.n -= 1
		"leave": if f.at.length() > 3400.0 and lead: _left(f)
func _on(f: Flyer, s: String, to: Vector3) -> void:
	f.go(s); f.goal_at = to; if s == "run": f.burst = 0.0
	if co != null: co.way(f)
func _left(f: Flyer) -> void:
	f.live = false; f.gone = true; passed += 1; _put_back(f); if f.kind == "s9": game.say_red("샛별-9가 빠져나갔습니다")
	if co != null and co.leads: co.say(["left", f.id])
## its cannon: a row of strikes that runs in over the water and up over the guns
func _rake(f: Flyer, dt: float, flat: float) -> void:
	f.smoke -= dt; f.shown = KEEP; if f.smoke > 0.0 or game.ended: return
	f.smoke = 0.075; var m := f.at + f.b * Vector3(0.4, -0.5, 6.0); var k := clampf((980.0 - flat) / 650.0, 0.0, 1.0); var ahead := Vector3(f.vel.x, 0, f.vel.z).normalized(); var e := _eye(f); var hit := R.randf() < (0.11 if hard else 0.06); var p := e if hit else Vector3(f.goal_at.x, 0, f.goal_at.z) + ahead * lerpf(-150.0, 34.0, k) + Vector3(R.randf_range(-7, 7), 0, R.randf_range(-7, 7))
	if not hit: p.y = maxf(0.0, ab.lay(p.x, p.z))
	var dirn := (p - m).normalized(); seat.theirs(m, dirn, 800.0, m.distance_to(p) / 800.0); ab.boom.glow_at(m, f.vel, 0.05, 1.6, 0.2, AirBoom.FLASH); voice.far("f1_theirs", 0.9, m)
	if hit:
		if co == null or f.you == co.me: _you(STRAFE, m)
	elif ab.wet(p): ab.boom.splash(p, 0.35)
	else: ab.boom.soft_at(p + Vector3(0, 0.3, 0), Vector3(randf_range(-1, 1), 4.0, randf_range(-1, 1)), 0.9, 0.6, 1.8, AirBoom.DUST); ab.boom.glow_at(p, Vector3.ZERO, 0.07, 0.9, 0.0, AirBoom.FLASH)

## what falls into the sea burns on the water for a while, a light on it
var _oil: Array = []; var _oils := 0      # [where, s it burns yet, its name, whether on the water]
func _fall(f: Flyer, dt: float) -> void:
	super._fall(f, dt)
	if f.gone: _oils += 1; _oil.push_back([f.at, 9.0 + 5.0 * R.randf(), "oil%d" % _oils, ab.wet(f.at)])
func _bomblets(dt: float) -> void:
	super._bomblets(dt)
	for q: Array in _late.duplicate():
		q[0] = float(q[0]) - dt; if q[0] <= 0.0: _late.erase(q); ab.boom.far_bomb(q[1], 1.5); voice.far("f1_boom", 1.0, q[1])
	for q: Array in _oil.duplicate():
		q[1] = float(q[1]) - dt; var k := clampf(float(q[1]) / 3.0, 0.0, 1.0); night.burn(q[2], q[0] + Vector3(0, 3, 0), 3.0e4 * k); if q[1] <= 0.0: _oil.erase(q); continue
		if q[3] and randf() < dt * 9.0: ab.boom.soft_at(q[0] + Vector3(randf_range(-5, 5), 0.6, randf_range(-5, 5)), Vector3(0, 3.0, 0), 0.8, 2.6 * k, 1.1, AirBoom.FIRE); if randf() < 0.4: ab.boom.soft_at(q[0] + Vector3(randf_range(-4, 4), 4.0, randf_range(-4, 4)), Vector3(0, 6.0, 0), 5.0, 3.0, 2.4, AirBoom.SMOKE)

# ---------------- what it does, and what is lost ----------------
func lose(left_: float, p: Vector3, asset: float) -> void:
	var a = ab.harm(p, asset, 6.0); if a == null: return
	match str(a.k):
		"gun":
			var m: Mount = ab.posts[a.i]; m.out = GUN_OUT; game.say_red("%d번 발칸 피격 · %d초" % [m.n, int(GUN_OUT)]); if not said.has("gun"): said["gun"] = true; speak("gun")
		"post": crew_t = maxf(crew_t, POST_OUT); crew_on = null; game.say_red("신궁 포대 피격 · %d초" % int(POST_OUT))
		"run": guard = maxf(left_, 1.0) if over else left_; alarm = 1.0; if _down_t <= 0.0: _down_t = 9.0; speak("run%d" % (0 if guard > 45.0 else 1))
## the five minutes held cannot be lost any more, while the 비호 take the last of them: neither by the runway (above) nor by you
func _you(dmg: float, from: Vector3) -> void:
	if not over: super._you(dmg, from)
func _hit(f: Flyer, dmg: float, p: Vector3, by := 0) -> bool:
	var r := super._hit(f, dmg, p, by)
	if r and f.heavy and _down_t <= 0.0 and rescue == null: _down_t = 9.0; speak("down%d" % (_down_i % 3)); _down_i += 1
	return r
func mood() -> float:
	if not on or game.ended: return 0.0
	if over: return 0.0
	var n := 0
	for f in list: if f.live and f.at.distance_to(player.pos) < 1300.0: n += 2 if f.heavy else 1
	return clampf(0.55 + n * 0.11 + (0.5 if part >= 5 else 0.0) + (0.4 if guard < 35.0 else 0.0), 0.4 if part != 3 else 0.2, 2.0)
## the Singung's two can only have what is seen; and with you beside them on their roof they are ready three times as fast
func pointed() -> Flyer:
	var f := super.pointed(); if f == null or seen(f): return f
	var best: Flyer = null; var a0 := 9.0; var look := Flak.dir(player.yaw, player.pitch); var e := seat.you()
	for o in list: if o.live and o.heavy and seen(o) and o.at.distance_to(e) < 1900.0: var a := rad_to_deg(look.angle_to(o.at - e)); if a < a0: a0 = a; best = o
	return best
func _crew(dt: float) -> void:
	helping = false
	if ab.crew != null and not seat.on and crew_t > 0.0 and player.hp > 0.0 and player.pos.distance_to(ab.crew.root.global_position) < 3.2: helping = true; crew_t = maxf(0.01, crew_t - 2.0 * dt)
	super._crew(dt)

## a gun that was struck, ready again
func heard(what: String, m: Mount) -> void:
	super.heard(what, m); if what == "back": game.say_feed("%d번 발칸 · 다시 쏠 수 있습니다" % m.n); voice.here("f1_ready", 0.36)

func relief() -> bool: return rescue != null and rescue.t >= 0.0
## in 이지모드 hits are given more freely, theirs too: at their own pace the three would hold the five minutes without you
func slow() -> float: return 1.0 if hard else SLOW
## the five minutes are over
func relieved() -> void:
	if over: return
	over = true; wt = LAST; if rescue == null: rescue = Rescue.new(self, 0.0)
	if co != null and co.leads: co.say(["relief"])
## the end of one that a 비호 has shot at: it is theirs, nobody is paid for it
func swat(f: Flyer) -> void:
	f.hp = 0.0; f.live = false; f.flash = 1.0
	if f.heavy: f.go("fall"); ab.boom.burst(f.at, f.vel, 2.2); f.flash = 0.0
	else: f.gone = true; ab.boom.burst(f.at, f.vel, float(f.K.big), 0.0); _put_back(f)
	voice.far("f1_boom" if f.heavy else "f1_burst", 1.0, f.at)
