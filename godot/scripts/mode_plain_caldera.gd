class_name ModePlainCaldera
extends ModePlain
## 건물 소환전 on the caldera (6-B, 심연의 흑요석 제단): 6-2's rules, every one of them; the caldera's places. Each
## people's landmark stands in a niche cut into the caldera's wall (Caldera.BAYS), open to the sky: the orcs' war totem
## behind the west terrace and the dwarves' rune forge behind the east one (the middle tier), the demons' rift gate behind
## the north gallery's middle and the elves' moon spire behind the south one (the top tier, a blood-pact gate's landing
## before each). You are one of the four peoples, as on the plain: your landmark summons yours, the other three theirs,
## and you come back before yours while it stands.
## The others find their ways about the three tiers as in the caldera's other battles (CalderaField). Where they keep
## watch over a landmark and where they strike one from are the caldera's own places before its niche, from which it can
## be seen (worked out once the ways are laid out): those who fight close on its own floor, the elves and the demons
## farther back (the gallery's arc, the terrace, the foundry's way or the ring beside it). The first landmark to fall
## stirs the caldera: the magma tide rises (the trench under the lava, its gates shut; the four floating slabs up), and
## stays up to the end.

const TIDE_T := 12.0           # the tide's rise (time to climb out of the trench)

var _stands := {}              # race -> [[place, metres from its middle, on its floor]]: where its landmark can be seen from, before it
var _guards := {}              # race -> [place]: where its own keep watch, on its floor before it
var tided := false
var _set := {}                 # fighter id -> the landmark of theirs he was last set against (ours)
const CLIMB := 3.0             # what a metre up or down between the tiers counts for, choosing the nearest landmark
const KEEP := 12.0             # how much nearer another must be to turn him from the one he is making for

static func record_of_caldera(race: String) -> String: return "t16p" + race
## which peoples have won it (each its best time, in seconds)
static func won_by() -> Dictionary:
	var out := {}
	for r: String in Races.ORDER:
		var k := record_of_caldera(r)
		if Store.save.best.has(k): out[r] = int(Store.save.best[k])
	return out

func rows() -> bool: return false   # (6-2's rows and the ring that mends are the plain's)
func hall_at(race: String) -> Vector3: return Caldera.hall_at(race)
func hall_front(race: String) -> Vector3: return Caldera.hall_front(race)
func hall_spots(race: String) -> Array: return BannerPlain.spots_at(race, hall_at(race), hall_front(race))
func idle_at() -> Vector3: return Vector3(0.0, Caldera.MID_Y, 0.0)   # (the sanctum in the middle)
func place_name() -> String: return "건물 소환전"
func won_short() -> String: return "칼데라 제패"
func mode_name() -> String: return "건물 소환전"
func race_note(replay: bool) -> String: return "\n이 종족으로 이미 이겼습니다 · 다시 하기 보상은 없습니다" if replay else "\n이 종족으로 처음 이기면 보너스 " + Store.won(bonus())
func won_line() -> String: return "%s로 심연의 흑요석 제단의 건물 소환전을 이겼습니다" % str(Races.R[mine].name)
func clears() -> bool: return false     # (6-B is cleared alone with your guns; its battles are records beside it)
func record_key() -> String: return record_of_caldera(mine)
func music_set() -> String: return "rt"
func win_title() -> String: return "건물 소환전 승리"
func pause_line() -> String: return "건물 소환전 · 심연의 흑요석 제단 · 남은 적 건물 %d · 남은 적 %d" % [halls_left(), foes_left()]
func brief_line() -> String: return "칼데라 벽감의 적 건물 셋을 부수고 남은 적을 모두 쓰러뜨리세요 · " + str(Races.R[Realm.picked_race()].name) + "로 출전"
func brief() -> Array:
	return ["칼데라 벽을 파낸 벽감 넷: 서쪽 테라스 오크 전쟁 토템 · 동쪽 테라스 드워프 룬 대장간 (중층) · 북쪽 회랑 악마 지옥 균열문 · 남쪽 회랑 엘프 달빛 첨탑 (상층)",
		"고른 종족의 건물은 우리 편: %d초마다 아군 1명(최대 %d명)을 소환합니다" % [int(SUMMON), int(CAP.us)],
		"다른 세 건물은 %d초마다 적을 %d명씩(건물마다 최대 %d명) · 건물 체력 %s(소환된 병사의 공격은 20%%만 들어가고, 8초 동안 안 맞으면 회복) · 부수면 더 소환하지 않습니다" % [int(SUMMON), int(SQUAD.them), int(CAP.them), Store.won(int(HP)).replace("원", "")],
		"적 건물 셋을 부수고 남은 적까지 모두 쓰러뜨리면 승리 · 쓰러지면 %d초 뒤 우리 건물 앞에서 · 우리 건물이 무너진 뒤 쓰러지면 끝" % int(BACK),
		"첫 건물이 무너지면 용암 조석: 하층 협곡이 잠기고(차원문도) 대각선에 발판 넷 · 용암에 빠지면 쓰러집니다",
		"혈약의 차원문(체력 35)은 북·남 회랑 벽감 앞으로 · 쇠사슬·냉각진·지옥불 화로가 그대로 · B: 룬 제단(준비 시간, 또는 우리 건물 곁) · 처치 +%d · 건물 +%d 마력 파편" % [int(SHARDS.kill), int(SHARDS.hall)]]

# ---------------- the battle ----------------
## (once the others' ways are laid out: where each landmark can be seen from, and kept watch over)
func start() -> void:
	super.start()
	tided = false; _set = {}
	_stands = {}; _guards = {}
	for r: String in Races.ORDER:
		var c := hall_at(r); var fr := hall_front(r); var br := float(BannerPlain.BODY[r][0]); var th: Dictionary = halls[r]
		var aim := c + Vector3(0, minf(float(BannerPlain.BODY[r][1]) * 0.4, 3.5), 0)
		var list: Array = []; var watch: Array = []
		for n: String in rm.ai.nodes:
			var p: Vector3 = rm.ai.nodes[n]; var off := Vector2(p.x - c.x, p.z - c.z); var d := off.length()
			if p.y < Caldera.LOW_Y + 2.0 or d < br + 0.5 or d > br + 26.0 or absf(p.y - c.y) > 8.5 or Vector2(fr.x, fr.z).dot(off) < 0.0: continue
			var eye := p + Vector3(0, 1.5, 0); var to := aim - eye
			if Phys.raycast_static(eye, to.normalized(), to.length()) and not (Phys.rh_box != null and is_same(Phys.rh_box.ref, th)): continue
			var level := absf(p.y - c.y) < 1.0
			list.push_back([p, d, level])
			if level and d > br + 2.0 and d < br + 10.0: watch.push_back(p)
		watch.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.x + a.z * 0.37 < b.x + b.z * 0.37)   # (a fixed order: each guard his own place)
		_stands[r] = list; _guards[r] = watch

## a landmark broken: as on the plain; and the first one down stirs the caldera (the magma tide rises, and stays up)
func _fell(race: String, by) -> void:
	super._fell(race, by)
	if tided or rm.altar == null: return
	tided = true; rm.altar.rise(TIDE_T, true); rm.altar.pulse = 0.6
	if rm.game != null: rm.game.say_feed("공명 변이 · 용암 조석 · 하층 협곡이 잠기고 대각선에 발판 넷이 떠오릅니다")
	rm.note(["tide", race])

func update(dt: float) -> void:
	super.update(dt)
	if rm.altar != null and not tided: rm.altar.pulse = clampf(float(3 - halls_left()) * 0.25 + fight_clock / 600.0, 0.0, 0.5)   # (the rune chains beat faster as it goes on)

# ---------------- where the others go ----------------
## the landmark one of ours is set against (theirs raid yours, as on the plain): theirs nearest you, a climb between the
## tiers counting for more than the metres (the ways up are the spires' stairs), and kept unless another is clearly nearer
## (else he turns back and forth halfway between two)
func _against(f: Realm.Fighter) -> String:
	var r := str(role.get(f.id, "raid"))
	if r == "hunt" or r == "guard": return ""
	if f.team == "them": return mine if standing(mine) else ""
	var from := rm.me.pos if rm.me != null else f.pos
	var best := ""; var bs := INF; var keep := str(_set.get(f.id, "")); var ks := INF
	for race: String in halls:
		if race == mine or not standing(race): continue
		var c := hall_at(race); var sc := Vector2(from.x - c.x, from.z - c.z).length() + absf(from.y - c.y) * CLIMB
		if sc < bs: bs = sc; best = race
		if race == keep: ks = sc
	if keep != "" and ks < bs + KEEP: best = keep
	_set[f.id] = best
	return best

## about his landmark: one of the places before its niche, on its floor (each guard his own)
func guard_at(f: Realm.Fighter, h: String) -> Dictionary:
	var watch: Array = _guards.get(h, [])
	if watch.is_empty(): return {"at": hall_spots(h)[f.id % 6], "near": 2.0, "y": true}
	return {"at": watch[f.id % watch.size()], "near": 2.0, "y": true}

## to strike a landmark: the place before its niche, seen from, nearest his people's distance off it (those who fight
## close on its own floor), not far out of his way, each of them a little apart
func strike_at(f: Realm.Fighter, target: String) -> Dictionary:
	var list: Array = _stands.get(target, []); var br := float(BannerPlain.BODY[target][0])
	var reach := br + float(STAND[f.race]); var close := f.race == "orc" or f.race == "dwarf"
	var best = null; var bs := INF
	for q: Array in list:
		if close and not bool(q[2]): continue
		var s := absf(float(q[1]) - reach) * (2.0 if close else 1.0) + (q[0] as Vector3).distance_to(f.pos) * 0.12 + float((f.id * 7 + int(float(q[1]) * 10.0)) % 5) * 0.4
		if s < bs: bs = s; best = q[0]
	if best == null: return {"at": hall_spots(target)[f.id % 6], "near": 2.0, "y": true}
	return {"at": best, "near": 1.6 if close else 2.0, "y": true}

# ---------------- the screens ----------------
func state() -> Dictionary:
	var out := super.state(); out["tide"] = tided
	return out
