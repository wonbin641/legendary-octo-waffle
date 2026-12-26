class_name GiantSays
extends RefCounted
## What the game tells you of the giant of lightning (5-2, (다음 버전)), in its own 합니다 tone, at most 40 characters a line: who he is
## as he first roars at you, what each of his blows asks of you the first time you see it (once per player, as the other stages'
## first meetings are: Main.first_met_line), and, among the kill lines, what has just gone off him.

const FIRST := "전격의 거인 · 팔다리를 먼저 부수세요 · 절반이 깎이면 사라집니다"
const TEACH := {
	"guard": "몸통은 두 팔로 막습니다 · 팔이나 등을 쏘세요",
	"open": "팔을 벌린 동안이 빈틈입니다 · 몸통과 머리를 쏘세요",
	"wave": "내려치면 바닥으로 전격이 퍼집니다 · 뛰어넘으세요",
	"sweep": "팔로 바닥을 휩씁니다 · 표시된 자리 밖으로",
	"dash": "전격전 · 길게 표시된 길에서 옆으로 비키세요",
	"bath": "물에 전기를 흘립니다 · 스펀지나 높은 곳으로",
	"rain": "바닥의 고리마다 번개가 떨어집니다 · 계속 움직이세요",
	"throw": "번개 창을 던집니다 · 옆으로 피하세요",
	"hid": "오래 숨어 있으면 번개가 뚫고 내려옵니다",
}
const OF := {"slam": "wave", "slam2": "wave", "stomp": "wave", "flop": "wave", "sweep": "sweep", "dash": "dash", "bath": "bath", "rain": "rain", "throw": "throw"}
const SEC := 3.6
static func gone(i: int) -> String: return "%s 사라졌습니다 · 탄약 가득" % (GiantBoss.NAMES[i] + ("이" if i < 2 else "가"))
static func spent(i: int) -> String: return "%s의 힘이 다했습니다" % GiantBoss.NAMES[i]
const SOME := "탄약 보급 · 모든 총의 예비탄 1/3"

static func _seen(key: String) -> bool: return Store.settings.get("seen") is Dictionary and (Store.settings.seen as Dictionary).get(key, false) == true
## told once per player
static func teach(g: Game, key: String) -> void:
	if g == null or not TEACH.has(key) or _seen("giant_" + key): return
	if not (Store.settings.get("seen") is Dictionary): Store.settings.seen = {}
	Store.settings.seen["giant_" + key] = true; Store.persist_settings(); g.say_hint(TEACH[key], SEC)
## the blow he has just begun
static func blow(g: Game, nm: String) -> void: if OF.has(nm): teach(g, OF[nm])
