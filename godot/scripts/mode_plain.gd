class_name ModePlain
extends RealmMode
## 6-2, 네 깃발 평원 (the plain of the four banners), on your own: you are one of the four peoples (picked on the
## briefing), and so is the landmark in your corner (BannerPlain), which summons your people to fight beside you. The other
## three landmarks summon theirs against you. Break those three and fell every one of theirs still standing, and the plain
## is yours. Your own landmark falling is no defeat in itself; but while it stands you come back at it when you fall, and
## once it is down a fall is the end.
## Each landmark summons one of its people on a clock (no more than three of a landmark's standing at once). Theirs: the
## first two of a landmark's to stand at home keep watch over it, the third goes raiding to your landmark (or, once it is
## down, after you), and back home when his own is struck. Yours: one keeps watch, the rest go to whichever of theirs stands
## nearest you. Those summoned later come with more runes cut. A landmark is walls, not flesh: what the summoned do to it is
## a fifth of what you do, and one left alone for a while mends. It falls when its 4,000 is gone: its people summon no more,
## and those of them still standing come for you. You are the plain's hero: the summoned are a little less hardy than one of
## their people in a battle of five, and strike you a little less hard.
##
## Since (다음 버전) (C-ㄷ-16) the battle is laid out before it begins, as the owner drew it on the map: "시작하기 전에 각 종족들이
## 12마리씩 첨부파일처럼 자기 건물가까운곳에 일렬로 서있게 해". Each people stands ROW strong in one straight row between the middle and
## its own landmark (BannerPlain.row), and you behind the middle of yours. As it begins your twelve go to the middle and hold it.
## Of each row of theirs a squad goes out against them, as many all told as there are of yours to meet them and no more than SALLY of a
## row, the next a breath after those are down; the rest hold the row and leave alone whoever leaves them alone: they fight whoever
## comes near, and one whom you strike comes for you with those beside him. Once yours have fallen, those of a squad left over go back
## to their row. Three rows all at once would be thirty-six against thirteen: played by the others alone, your twelve were down in
## fifteen seconds and the battle lost within a minute, all three times. So too what theirs do to yours is less (RAW).
## A landmark calls more only once fewer than CAP of its own stand, so from then on the battle goes as it always went.
## In the middle, inside the ring of standing stones, health comes back as in the moonwell of 6-1 (the owner's: "중앙 원 안에 있으면
## 체력이 달샘처럼 회복되게 하고, 한번에 여러명 회복도 가능하게해"): to everyone inside at once, each the whole of it, yours and theirs
## (_spring). The others, badly hurt and not far off, go in for it.

const PREP := 10.0                 # at your landmark before the summoning begins (the altar open)
const HP := 4000.0                 # a landmark's
const TROOPS := 0.2                # what the summoned do to a landmark, of what they would do to it (you: all of it)
const HARDY := 0.75                # the summoned's health, of their people's (and that of those in the rows)
const ROW := 12                    # each people's before the battle, in one straight row
const BEHIND := 5.5                # you, so far behind the middle of yours: the row before your eyes
const SALLY := 4                   # of a row of theirs no more than so many are out at a time...
const PAUSE := 5.0                 # ...and the next go so long after those are down
const RAW := 0.35                  # what those of their rows do to one of yours, of what they would (three peoples of twelve against your one)
const ALERT := 12.0                # one who holds his row fights whoever of the other side comes this near him, and nobody else
const HOLD := 18.0                 # those of yours who hold the middle fight whoever comes this near it, and go no farther from it...
const CLOSE := 6.0                 # ...nor into a row of theirs: beyond that only whoever is this near them
const BESIDE := 2.6                # those this near one who is struck go with him
const SPRING := BannerPlain.STONES # how far from the middle the ring reaches that mends
const HURT := 0.4; const WHOLE := 0.9; const SPRING_FAR := 34.0   # one of the others with less than this part of his health goes in to be mended, from no farther off than this, and stays till he has that much again
const HERO := 0.55                 # what theirs do to you, of what they would (one of them alone, not five: the battle of five's quick falls would leave you none)
const SUMMON := 20.0               # seconds between a landmark's summonings
const FIRST := {"them": 3.0, "us": 1.0}
const SQUAD := {"them": 1, "us": 1}
const CAP := {"them": 3, "us": 3}  # a landmark's own standing at once
const HOME_R := 55.0               # a raider this near home goes back when his landmark is struck
const GUARDS := {"them": 2, "us": 1}   # of a landmark's three, how many keep watch at home
const MEND := 10.0; const MEND_WAIT := 8.0   # a landmark unstruck this long mends so much a second
const BACK := 8.0                  # you, at your landmark, while it stands
const GONE := 2.5                  # a fallen summoned one is gone from the field this long after
const OVER := 3.0
const ALTAR_R := 10.0              # how near your landmark the altar opens in the fight
const SHARDS := {"start": 300, "kill": 50, "hall": 250}
const RUNES_AT := {"start": 200, "step": 120, "every": 60.0, "max": 1100}   # shards a summoned one cuts runes with: more the longer the battle has gone
const STAND := {"elf": 15.0, "demon": 10.0, "dwarf": 3.0, "orc": 2.2}   # how far out from a landmark's middle each people strikes it from (past its body)

var mine := "elf"                  # your people, and your landmark's
var halls := {}                    # race -> its landmark as a thing (kit.things): {kind "hall", race, pos, r, h, team, hp, max, ...}
var fight_clock := 0.0             # seconds since the summoning began
var next := {}                     # race -> seconds till it summons again
var waves := {}                    # race -> how many times it has summoned
var role := {}                     # fighter id -> "guard", "raid" (theirs to your landmark, yours to theirs) or "hunt" (after the other side's people)
var home := {}                     # fighter id -> the people whose landmark summoned him
var gone := {}                     # fighter id -> seconds till a fallen summoned one is taken off the field
var line := {}                     # fighter id -> his place in his people's row (kept while he lives: who came of a row)
var mending := {}                  # fighter id -> true: gone in to be mended
var wet: Array = []                # whoever stands inside the ring in the middle just now
var plain: BannerPlain = null
var _row_t := 0.0; var _waits := 0; var _mid := false; var _told := {}; var _due := {}   # (_due: people -> when (fight_clock) the next of their row go out)
var _well_snd := 0.0; var _well_say := true
var outcome := ""                  # "won" / "lost", once it is decided
var _last_hp := {}
var _hit_t := {}                   # race -> seconds since its landmark was last struck

static func record_of(race: String) -> String: return "t11" + race
## which peoples have taken the plain (each its best time, in seconds)
static func cleared_by() -> Dictionary:
	var out := {}
	for r: String in Races.ORDER:
		var k := record_of(r)
		if Store.save.best.has(k): out[r] = int(Store.save.best[k])
	return out

# ---------------- where the landmarks stand (6-B's summon battle has them in the caldera's niches: ModePlainCaldera) ----------------
func hall_at(race: String) -> Vector3: return BannerPlain.at(race)
func hall_front(race: String) -> Vector3: return BannerPlain.front(race)
func hall_spots(race: String) -> Array: return BannerPlain.spots(race)
## where one of the others keeps watch over his landmark, each at his own place round it
func guard_at(f: Realm.Fighter, h: String) -> Dictionary:
	var c := hall_at(h); var a := atan2(hall_front(h).z, hall_front(h).x) + (f.id % 5 - 2) * 0.5
	return {"at": c + Vector3(cos(a), 0, sin(a)) * (float(BannerPlain.BODY[h][0]) + 6.0), "near": 2.5}
## where one of the others strikes a landmark from: his people's distance off it, on the side he comes from
func strike_at(f: Realm.Fighter, target: String) -> Dictionary:
	var c := hall_at(target); var from := f.pos - c; from.y = 0.0
	if from.length() < 0.1: from = hall_front(target)
	var reach := float(BannerPlain.BODY[target][0]) + float(STAND[f.race])
	return {"at": c + from.normalized() * reach, "near": 2.0}
func idle_at() -> Vector3: return Vector3.ZERO   # (nothing left to do: the plain's middle)
func place_name() -> String: return "네 깃발 평원"
func won_line() -> String: return "%s로 네 깃발 평원을 깼습니다" % str(Races.R[mine].name)
func won_short() -> String: return "평원 제패"
## the briefing's last line: what a win with this people pays
func race_note(replay: bool) -> String: return "\n이 종족으로 이미 깼습니다 · 다시 하기 보상은 없습니다" if replay else "\n이 종족으로 처음 깨면 보너스 " + Store.won(bonus())

## your people from the start (the briefing asks whether you have won with them before the battle is laid out)
func _init() -> void: mine = Realm.picked_race()

func lineup() -> bool: return false     # (no five a side: what the landmarks summon)
func rows() -> bool: return true        # (6-2: the four peoples' rows before it begins, and the ring in the middle that mends; not in 6-B's niches)
func spring() -> bool: return rows()
func own_graph() -> bool: return true   # (the plain's own waypoints, not the wood's)
func clears() -> bool: return true      # (a win is the stage cleared, as any stage's)
func looks_on() -> bool: return rm.co != null   # (협동, 1.116.0: our landmark down and you fallen, others of us may still be up)
func leads() -> bool: return rm.co == null or rm.co.leads()   # (협동: what the landmarks do is the host's copy's to say: CrewPlain)
func cleanup() -> void: halls = {}; plain = null   # (each landmark knows what its fall does, and so this: Realm.clear, 1.103.0)
func standing(race: String) -> bool: return halls.has(race) and float((halls[race] as Dictionary).hp) > 0.0
func foes_left() -> int:
	var n := 0
	for f: Realm.Fighter in rm.all:
		if f.team == "them" and f.alive: n += 1
	return n
func halls_left() -> int:
	var n := 0
	for r: String in halls:
		if r != mine and standing(r): n += 1
	return n
func of(race: String) -> Array:   # a landmark's summoned still standing
	return rm.all.filter(func(f: Realm.Fighter) -> bool: return f.alive and not f.me and str(home.get(f.id, "")) == race)

func said_hp(race: String) -> void: _last_hp[race] = float((halls[race] as Dictionary).hp)   # (its health made more, 협동: no blow)

# ---------------- the battle ----------------
func build() -> void:
	plain = rm.world.plain if rm.world != null else null
	mine = Realm.picked_race()
	for r: String in Races.ORDER:
		var B: Array = BannerPlain.BODY[r]
		var th := {"kind": "hall", "race": r, "pos": hall_at(r), "r": float(B[0]), "h": float(B[1]), "team": "us" if r == mine else "them", "by": null,
			"hp": HP, "max": HP, "since": 99.0, "keep": true, "prize": true, "bldg": true, "made": false, "troops": TROOPS, "snd": "rm_hall_hit", "dead": func(by) -> void: _fell(r, by)}   # (stone and timber: no element bites it the harder)
		if plain != null: th.node = plain.halls[r].node
		halls[r] = rm.kit.add_thing(th)
		_last_hp[r] = HP; _hit_t[r] = 99.0
		if plain != null:
			for b: Phys.Box in plain.halls[r].boxes: b.ref = halls[r]   # (a shot meeting the landmark's boxes meets the landmark)

func start() -> void:
	won = ""; outcome = ""; fight_clock = 0.0
	for r: String in Races.ORDER: next[r] = float(FIRST["us" if r == mine else "them"]) + Races.ORDER.find(r) * 1.5; waves[r] = 0
	rm.me.shards = int(SHARDS.start)
	set_phase("prep", PREP)
	rm.back(rm.me)
	line = {}; mending = {}; wet = []; _row_t = 0.0; _waits = ROW * 3; _mid = false; _told = {}; _due = {}; _well_snd = 0.0; _well_say = true
	if rows():
		for r: String in Races.ORDER: _line_up(r)
	if rm.game != null: rm.game.say_banner(place_name() + " · " + str(Races.R[mine].name), ("B: 룬 제단 · %d초 뒤 네 종족의 대열이 맞붙습니다" if rows() else "B: 룬 제단 · %d초 뒤 건물들이 소환을 시작합니다") % int(PREP), 3.0); Snd.play("rm_prep")

## a people's twelve in their row, looking to the middle, weapons ready
func _line_up(race: String) -> void:
	var S := BannerPlain.row(race, ROW); var fr := hall_front(race)
	for i in S.size():
		var f := called(race); role[f.id] = "row"; line[f.id] = i
		f.bomb_kinds = [Races.BOMBS[randi() % 3]]; f.shards = int(RUNES_AT.start); _cut(f)
		f.hp = f.max_hp; f.pos = row_at(f); f.aim = fr; f.yaw = atan2(-fr.x, -fr.z); rm.refit(f)
## his place in it
func row_at(f: Realm.Fighter) -> Vector3:
	var p: Vector3 = BannerPlain.row(str(home.get(f.id, mine)), ROW)[int(line.get(f.id, 0))]; p.y = Phys.ground_at(p.x, 0.6, p.z, 0.3); return p
## those of a people who hold their row yet, in their order in it; and those of it who have gone out and still stand
func row_of(race: String) -> Array: return of(race).filter(func(f: Realm.Fighter) -> bool: return str(role.get(f.id, "")) == "row")
func out_of(race: String) -> Array: return of(race).filter(func(f: Realm.Fighter) -> bool: return line.has(f.id) and str(role.get(f.id, "")) != "row")
## all of that at once, in one look over everybody: people -> [those who hold their row yet, those gone out]
func _ranks() -> Dictionary:
	var by := {}
	for r: String in Races.ORDER: by[r] = [[], []]
	for f: Realm.Fighter in rm.all:
		if f.alive and not f.me and line.has(f.id): (by[home[f.id]][0 if str(role.get(f.id, "")) == "row" else 1] as Array).push_back(f)
	return by
## of theirs, how many hold their rows yet
func waiting() -> int:
	var n := 0
	for r: String in Races.ORDER:
		if r != mine: n += row_of(r).size()
	return n

## the landmarks begin to call, the rows to go at each other
func begin() -> void:
	if rm.co != null and not rm.co.does("begin"): return
	set_phase("fight"); Snd.play("rm_bell")
	if rows():
		for f: Realm.Fighter in row_of(mine): role[f.id] = "hold"
	if rm.game != null: rm.game.say_banner("전투 시작" if rows() else "소환 시작", "가운데 원 안에서는 체력이 회복됩니다 · 적 건물 셋을 부수세요" if rows() else "적 건물 셋을 부수고 남은 적을 모두 쓰러뜨리세요", 2.4)

## the rows (the host's copy, 협동): who of theirs goes out, and when ours have the middle no longer to hold
func _rows() -> void:
	_mid = false; var left := 0; var ours := 0; var full := 0; var by := _ranks(); var yours: Array = []   # (yours: you, and in co-op your friends)
	for f: Realm.Fighter in rm.all:
		if f.me or f.brain.has("pal"): yours.push_back(f)
		if not f.alive or f.team != "us": continue
		ours += 1
		if Vector2(f.pos.x, f.pos.z).length() < SPRING + 8.0: _mid = true
	for r: String in Races.ORDER:
		if r != mine and not (by[r][0] as Array).is_empty(): full += 1
	var most := clampi(roundi(float(ours) / maxi(1, full)), 1, SALLY); var went: Array = []; var home_: Array = []   # (as many as there are of yours, over all their rows)
	if rm.co != null: most = roundi(rm.co.sally(most))
	for r: String in Races.ORDER:
		if r == mine: continue
		var held_: Array = by[r][0]; var out: Array = by[r][1]; left += held_.size() + out.size()
		var struck := held_.filter(func(f: Realm.Fighter) -> bool: return not f.hits.is_empty() and yours.any(func(e: Realm.Fighter) -> bool: return rm.clock - float(f.hits.get(e.id, -9.0)) < 0.5))
		if not struck.is_empty():   # (struck by you: he comes, and those beside him with him)
			for o: Realm.Fighter in held_:
				if struck.any(func(f: Realm.Fighter) -> bool: return o.pos.distance_to(f.pos) < BESIDE): role[o.id] = "hunt"; went.push_back(o); out.push_back(o)
			held_ = held_.filter(func(o: Realm.Fighter) -> bool: return not went.has(o))
		if held_.is_empty(): continue
		if out.size() > most + 1:   # (more of them out than there are of yours to meet, since yours have fallen: whoever has nobody before him goes back to his place. All of them went on to your landmark at first, twelve at once)
			var many := out.size() - most
			for f: Realm.Fighter in out:
				if many > 0 and str(role.get(f.id, "")) == "sally" and not f.brain.get("tgt") is Realm.Fighter: many -= 1; role[f.id] = "row"; home_.push_back(f)
		if out.size() > most / 4: _due[r] = fight_clock + PAUSE
		elif fight_clock >= float(_due.get(r, 0.0)): went.append_array(_sally(r, held_, most))
	if rm.co != null: rm.co.went(went, home_)
	if left == 0:   # (their rows are spent: ours go with you against the landmarks, as they always did)
		for f: Realm.Fighter in of(mine):
			if str(role.get(f.id, "")) == "hold": role[f.id] = "raid"
## the next of a row go out: so many, from all along it
func _sally(race: String, held_: Array, most: int) -> Array:
	var n := mini(held_.size(), most); var out: Array = []
	for i in n: var f: Realm.Fighter = held_[i * held_.size() / n]; role[f.id] = "sally"; out.push_back(f)
	rm.note(["sally", race, n])
	return out
## what is said of the rows, each once: one of theirs all gone out; ours fallen; theirs all fallen
func _tell_rows() -> void:
	_waits = 0
	if rm.game == null or _told.has("done"): return
	var left := 0; var by := _ranks()
	for r: String in Races.ORDER:
		var held_: int = by[r][0].size(); var there: int = held_ + by[r][1].size()
		if r == mine:
			if there == 0 and not _told.has(r): _told[r] = true; rm.game.say_feed("우리 대열이 모두 쓰러졌습니다" + (" · 이제 우리 건물이 %d초마다 1명씩 소환합니다" % int(SUMMON) if standing(r) else ""))
			continue
		left += there; _waits += held_
		if held_ == 0 and there > 0 and not _told.has(r): _told[r] = true; rm.game.say_feed("적 %s 대열의 마지막 병사들이 나섰습니다" % str(Races.R[r].name))
	if left == 0: _told["done"] = true; rm.game.say_banner("적 대열 전멸", "남은 적 건물 %d · 이제 적 건물을 부수세요" % halls_left() if halls_left() > 0 else "남은 적을 모두 쓰러뜨리세요", 2.4)
## whether one of the others goes for that one of the other side: he who holds his row for whoever comes near him, and nobody for
## him from farther off; ours who hold the middle for whoever comes near it (one who ran after somebody as far as a row of theirs
## had twelve of them on him)
func minds(f: Realm.Fighter, e: Realm.Fighter) -> bool:
	if not rows(): return true
	var a := str(role.get(f.id, "")); var b := str(role.get(e.id, ""))
	if a != "row" and a != "hold" and b != "row": return true
	var d := f.pos.distance_to(e.pos)
	if a == "hold": return d < CLOSE or (b != "row" and Vector2(f.pos.x, f.pos.z).length() < HOLD and (d < ALERT or Vector2(e.pos.x, e.pos.z).length() < HOLD))
	return d < ALERT

## inside the ring in the middle: everyone who stands in it is mended at once, each as much as the moonwell gives one
func in_spring(f: Realm.Fighter) -> bool: return spring() and f.alive and Vector2(f.pos.x, f.pos.z).length() < SPRING and f.pos.y > -0.2 and f.pos.y < 4.5
func mended(f: Realm.Fighter) -> float: return Realm.WELL_HEAL if in_spring(f) and fighting() else 0.0
func _spring(dt: float) -> void:
	wet = []
	for f: Realm.Fighter in rm.all:
		if absf(f.pos.x) > SPRING or absf(f.pos.z) > SPRING or not in_spring(f): continue
		wet.push_back(f)
		if f.me and _well_say: _well_say = false; if rm.game != null: rm.game.say_feed("회복의 원 · 안에 있는 모두가 초당 체력 %d 회복 (적도)" % int(Realm.WELL_HEAL))
		if f.brain.has("pal"): continue   # (협동: whose he is, that copy mends him)
		var a := rm.heal(f, mended(f) * dt, f)
		if a > 0.0 and f.me:
			_well_snd -= dt
			if _well_snd <= 0.0: _well_snd = 1.4; Snd.play("elf_well", 0.6)

func update(dt: float) -> void:
	if phase_t > 0.0 and not (phase == "prep" and rm.altar_open and rm.co == null):   # (협동: nobody's altar holds the others up)
		phase_t -= dt
		if phase_t <= 0.0:
			if phase == "prep": begin()
			elif phase == "over": set_phase("end"); rm.finish(outcome == "won"); return
	if rm.co != null and outcome == "": _look_on(dt)
	# the fallen summoned leave the field a moment after (their bodies have gone to dust by then)
	for id in gone.keys():
		gone[id] = float(gone[id]) - dt
		if float(gone[id]) <= 0.0:
			var f := rm.by_id(int(id)); gone.erase(id); role.erase(id); home.erase(id); line.erase(id); mending.erase(id)
			if f != null and rm.co != null: rm.co.left(f)
			if f != null: rm.drop(f)
	for r: String in halls:
		var th: Dictionary = halls[r]; _hit_t[r] = float(_hit_t[r]) + dt
		if float(th.hp) < float(_last_hp[r]) - 0.01:
			if r == mine and float(_hit_t[r]) > 12.0 and rm.game != null: rm.game.say_feed("우리 건물이 공격받고 있습니다 · %d%%" % ceili(100.0 * float(th.hp) / float(th.max))); Snd.play("rm_hall_alarm")   # (told again only after a quiet spell)
			_hit_t[r] = 0.0
		elif phase == "fight" and float(th.hp) > 0.0 and float(_hit_t[r]) > MEND_WAIT and leads(): th.hp = minf(float(th.max), float(th.hp) + MEND * float(th.max) / HP * dt)
		_last_hp[r] = float(th.hp)
		if plain != null: plain.set_hurt(r, 1.0 - float(th.hp) / float(th.max))
	if phase != "fight": return
	fight_clock += dt
	if spring(): _spring(dt)
	if rows():
		_row_t -= dt
		if _row_t <= 0.0:   # (five times a second)
			_row_t = 0.2
			if leads(): _rows()
			_tell_rows()
	for r: String in Races.ORDER:
		if not standing(r): continue
		next[r] = float(next[r]) - dt
		if float(next[r]) <= 0.0:
			next[r] = SUMMON if r == mine or rm.co == null else rm.co.every()
			if leads(): summon(r)
	# a decision
	if outcome == "" and leads():
		if halls_left() == 0 and foes_left() == 0: _decide("won")
		elif not standing(mine) and not (rm.me.alive if rm.co == null else rm.co.standing()): _decide("lost")

func _decide(how: String) -> void:
	if rm.co != null and not rm.co.does("end", null, [how]): return
	outcome = how; won = "us" if how == "won" else "them"; set_phase("over", OVER)
	Snd.play("rm_round_win" if how == "won" else "rm_round_lose")
	if rm.game != null:
		if how == "won": rm.game.say_banner(won_short(), won_line(), 2.8)
		else: rm.game.say_banner("패배", "우리 건물이 무너진 뒤 쓰러졌습니다" if rm.co == null else "우리 건물이 무너진 뒤 모두 쓰러졌습니다", 2.8)
	rm.note(["plain", how])

## a landmark calls its people: as many as it may have standing, one or two at a time, at the spots before its door
func summon(race: String) -> int:
	var team := "us" if race == mine else "them"; var more: bool = rm.co != null and race != mine   # (협동: as many more of theirs)
	var n := mini(int(SQUAD[team]), (rm.co.cap(race) if more else int(CAP[team])) - of(race).size())
	if n <= 0: return 0
	waves[race] = int(waves[race]) + 1
	var shards := mini(int(RUNES_AT.max), int(RUNES_AT.start) + int(RUNES_AT.step) * int(fight_clock / float(RUNES_AT.every)))
	for i in n:
		var f := called(race)
		f.bomb_kinds = [Races.BOMBS[randi() % 3]]; f.shards = shards; _cut(f)
		var guards := of(race).filter(func(o: Realm.Fighter) -> bool: return str(role.get(o.id, "")) == "guard").size()
		role[f.id] = "guard" if guards < (rm.co.guards() if more else int(GUARDS[team])) else "raid"
		rm.back(f)
		if rm.co != null: rm.co.came(f, race)
	calls(race)
	rm.note(["summon", race, n])
	return n
## one of a landmark's, on the field from now on
func called(race: String) -> Realm.Fighter:
	var f := rm.add("us" if race == mine else "them", race); home[f.id] = race; f.max_hp *= HARDY
	if rm.co != null and race != mine: f.max_hp = roundf(f.max_hp * rm.co.tough())
	return f
## ...and what is seen and heard of the calling
func calls(race: String) -> void:
	if rm.look != null: rm.look.summoned(hall_at(race) + hall_front(race) * (float(BannerPlain.BODY[race][0]) + 5.0), race)
	Snd.play("rm_summon_" + race, 1.0, hall_at(race))

## a summoned one spends his shards: the dearest rune he can pay for in each empty slot
func _cut(f: Realm.Fighter) -> void:
	for slot in ["a", "b", "c"]:
		var best := ""; var cost := 0
		for id: String in Races.runes_for(f.race, slot):
			var c := int(Races.RUNES[id].cost)
			if c <= f.shards and c > cost: best = id; cost = c
		if best != "": rm.buy(f, best)

## a landmark broken
func _fell(race: String, by) -> void:
	if plain != null: plain.fall(race)
	Snd.play("rm_hall_fall", 1.0, hall_at(race)); rm.duck_t = maxf(rm.duck_t, 1.2); rm.music_break += 1
	for f: Realm.Fighter in of(race): role[f.id] = "hunt"   # (what it had summoned comes for you)
	if race == mine:
		if rm.co != null:   # (협동: whoever was to come back no longer is)
			for f: Realm.Fighter in rm.all: if not f.alive and f.team == "us": f.back_t = -1.0
		if rm.game != null: rm.game.say_banner("우리 건물이 무너졌습니다", "이제 쓰러지면 다시 일어날 수 없습니다", 2.8)
	else:
		rm.me.shards += int(SHARDS.hall)
		if rm.game != null: rm.game.say_banner(str(BannerPlain.NAMES[race]) + " 붕괴", ("남은 적 건물 %d · 마력 파편 +%d" % [halls_left(), int(SHARDS.hall)]) if halls_left() > 0 else "마지막 건물입니다 · 남은 적을 모두 쓰러뜨리세요", 2.6)
		if halls_left() == 0:
			for f: Realm.Fighter in rm.all:
				if f.team == "them": role[f.id] = "hunt"
	rm.note(["hall", race, (by as Realm.Fighter).id if by != null else 0])

# ---------------- falling and coming back ----------------
func held(_f: Realm.Fighter) -> bool: return phase == "prep" or phase == "over" or phase == "end"
func rooted() -> bool: return phase == "over" or phase == "end"
func altar_ok() -> bool:
	if phase == "prep": return true
	return phase == "fight" and rm.me != null and rm.me.alive and standing(mine) and Vector2(rm.me.pos.x - hall_at(mine).x, rm.me.pos.z - hall_at(mine).z).length() < float(BannerPlain.BODY[mine][0]) + ALTAR_R and absf(rm.me.pos.y - hall_at(mine).y) < 4.0
func altar_why() -> String: return "룬 제단은 준비 시간이나 우리 건물 곁(%d m 안)에서 열 수 있습니다" % int(ALTAR_R)
func base_of(team: String) -> Vector3: return hall_at(mine) if team == "us" else idle_at()
func aim_point(_team: String) -> Vector3: return Vector3.ZERO
func back_time(f: Realm.Fighter) -> float:
	if f.me: return BACK if standing(mine) else -1.0
	return -1.0   # (the summoned never come back: the landmark summons others)
func down_line(f: Realm.Fighter) -> String:
	if rm.co != null and f.back_t <= 0.0: return ("%s 관전 중 · Tab: 다른 동료 · 남은 동료가 이기면 승리" % rm.watched.name) if f.me and rm.watched != null else "우리 건물이 무너져 다시 일어날 수 없습니다 · 남은 동료가 이기면 승리"
	return ("%d초 뒤 우리 건물 앞에서 다시 일어납니다" % ceili(f.back_t)) if f.back_t > 0.0 else "우리 건물이 무너져 다시 일어날 수 없습니다"
func back_line() -> String: return "우리 건물 앞"
func spawn_at(f: Realm.Fighter) -> Vector3:
	var race := mine if f.me else str(home.get(f.id, mine))
	if f.me and phase == "prep" and rows(): var b := -hall_front(mine) * (BannerPlain.ROW + BEHIND); b.y = Phys.ground_at(b.x, 0.6, b.z, 0.3); return b   # (before it begins: behind the middle of your people's row)
	var S: Array = hall_spots(race); var start := 1 if f.me else (int(waves.get(race, 0)) * 2 + of(race).size()) % S.size()
	for k in S.size():   # the first spot nobody stands on
		var p: Vector3 = S[(start + k) % S.size()]
		var taken := false
		for o: Realm.Fighter in rm.all:
			if o != f and o.alive and Vector2(o.pos.x - p.x, o.pos.z - p.z).length() < 1.2: taken = true; break
		if not taken: p.y = Phys.ground_at(p.x, p.y + 0.6, p.z, 0.3); return p
	var q: Vector3 = S[start]; q.y = Phys.ground_at(q.x, q.y + 0.6, q.z, 0.3)
	return q
func face_at(_f: Realm.Fighter, p: Vector3) -> float: return atan2(p.x, p.z)   # (toward the plain's middle)
func on_down(v: Realm.Fighter, by: Realm.Fighter) -> void:
	if by != null and by.me and v.team != by.team: by.shards += int(SHARDS.kill) if rm.co == null else rm.co.shards()
	if not v.me: gone[v.id] = GONE
func works(team: String) -> Array: return [hall_at(mine)] if team == "us" and standing(mine) else []
func dmg_mul(by: Realm.Fighter, v: Realm.Fighter) -> float:
	var k := 1.0
	if by != null and not by.me: k = HERO if v.me else (RAW if v.team == "us" and by.team == "them" and line.has(by.id) else 1.0)
	return k * (1.0 if rm.co == null else rm.co.weigh(by, v))

# ---------------- where the others go ----------------
## the plain's waypoints (BannerPlain's grid over the open ground) and the ways between neighbours that can be walked
func extra_nodes() -> Dictionary:
	var out := {}
	if plain == null: return out
	var g := plain.graph_nodes()
	for k: String in g: out[k] = Vector3(float(g[k][0]), float(g[k][1]), float(g[k][2]))
	return out
func extra_edges() -> Array:
	var out: Array = []; var nd := extra_nodes()
	for k: String in nd:
		var ij := k.substr(1).split("_"); var i := int(ij[0]); var j := int(ij[1])
		for d: Vector2i in [Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(1, -1)]:
			var other := "g%d_%d" % [i + d.x, j + d.y]
			if nd.has(other) and rm.ai.walkable(nd[k], nd[other]): out.push_back([k, other])
	return out

## the landmark a fighter of ours or theirs is set against: theirs raid yours; ours, theirs nearest you
func _against(f: Realm.Fighter) -> String:
	var r := str(role.get(f.id, "raid"))
	if r == "hunt" or r == "guard" or r == "row" or r == "hold": return ""
	if f.team == "them": return mine if standing(mine) else ""
	var best := ""; var bd := INF; var from := rm.me.pos if rm.me != null else f.pos
	for race: String in halls:
		if race == mine or not standing(race): continue
		var d := from.distance_to(hall_at(race))
		if d < bd: bd = d; best = race
	return best

func goal(f: Realm.Fighter) -> Dictionary:
	if phase != "fight": return {}
	var r := str(role.get(f.id, "raid")); var h := str(home.get(f.id, mine))
	if r in ["raid", "row", "sally"] and f.team == "them" and standing(h) and float(_hit_t.get(h, 99.0)) < 4.0 and f.pos.distance_to(hall_at(h)) < HOME_R: r = "guard"   # (home, to his landmark struck)
	if rows():
		var off := Vector2(f.pos.x, f.pos.z).length()
		if off < SPRING_FAR and f.hp < f.max_hp * (WHOLE if mending.has(f.id) else HURT): mending[f.id] = true; return {"at": mid_spot(f, SPRING - 4.0), "near": 1.5, "hurry": true}
		mending.erase(f.id)
		if r == "row":   # (at his place in it: he only looks before him)
			var p := row_at(f)
			return {"face": hall_front(h)} if Vector2(p.x - f.pos.x, p.z - f.pos.z).length() < 0.5 else {"at": p, "near": 0.4, "face": hall_front(h)}
		if r == "hold" or (f.me and waiting() > 0): return {"at": mid_spot(f, SPRING - 2.4), "near": 1.2}
		if r == "sally" and _mid: return {"at": mid_spot(f, SPRING + 3.0), "near": 1.2}   # (theirs from without it: whoever holds the middle has the good of it)
	if r == "guard" and standing(h): return guard_at(f, h)   # about his landmark, each at his own place round it
	var target := _against(f)
	if target != "": return strike_at(f, target)   # to strike the landmark from his people's distance
	# after the other side's people: you, for theirs (or whoever of ours is nearest); theirs nearest, for ours
	var near_: Realm.Fighter = null; var nd := INF
	for o: Realm.Fighter in rm.all:
		if o.team == f.team or not o.alive: continue
		var d := f.pos.distance_to(o.pos) - (12.0 if o.me or o.brain.has("pal") else 0.0)   # (협동: any of us)
		if d < nd: nd = d; near_ = o
	if near_ == null: return {"at": hall_at(h) if standing(h) else idle_at(), "near": 4.0}
	return {"at": near_.pos, "near": 1.6 if (f.race == "orc" or f.race == "dwarf") else 8.0}

## a place inside the ring for one of the others: ours all round it by their order in the row, one of theirs on the side he comes from
func mid_spot(f: Realm.Fighter, r: float) -> Vector3:
	var i := int(line.get(f.id, f.id % ROW)); var fr := hall_front(str(home.get(f.id, mine)))
	var a := TAU * i / ROW if f.team == "us" else atan2(-fr.z, -fr.x) + (i - (ROW - 1) * 0.5) * 0.12
	return Vector3(cos(a) * r, 0.0, sin(a) * r)

func prize(f: Realm.Fighter):
	if phase != "fight": return null
	var target := _against(f)
	return halls[target] if target != "" else null

# ---------------- the screens ----------------
func hud() -> Dictionary:
	var sub := ""
	match phase:
		"prep": sub = "준비 %d초 · B 룬 제단" % ceili(phase_t)
		"fight":
			var nxt := INF
			for r: String in halls:
				if r != mine and standing(r): nxt = minf(nxt, float(next[r]))
			sub = ("남은 적 건물 %d · 다음 소환 %d초" % [halls_left(), ceili(nxt)]) if halls_left() > 0 else "남은 적 %d" % foes_left()
			if rows() and _waits > 0: sub = "남은 적 건물 %d · 줄에 남은 적 %d명" % [halls_left(), _waits]   # (a landmark calls none while its people's row stands)
		_: sub = won_short() if outcome == "won" else ("패배" if outcome == "lost" else "")
	var hs: Array = []
	for r: String in Races.ORDER:
		var th: Dictionary = halls[r]
		hs.push_back({"race": r, "q": float(th.hp) / float(th.max), "mine": r == mine, "hit": float(_hit_t[r]) < 1.0})
	return {"title": place_name() + " · " + str(Races.R[mine].name), "sub": sub, "halls": hs, "foes": foes_left(), "roster": false}

func brief_line() -> String: return "적 건물 셋을 부수고 남은 적을 모두 쓰러뜨리세요 · " + str(Races.R[Realm.picked_race()].name) + "로 출전"
func brief() -> Array:
	return ["정사각형 평원의 네 모서리에 엘프 달빛 첨탑 · 드워프 룬 대장간 · 오크 전쟁 토템 · 악마 지옥 균열문",
		"시작하기 전에 종족마다 %d명이 자기 건물 앞에 한 줄로 섭니다 · 전투가 시작되면 우리 줄은 가운데로 가고, 적은 몇 명씩 나섭니다(줄에 남은 적은 다가가거나 쏘면 덤빕니다)" % ROW,
		"가운데 회복의 원(선돌 열 개 안)에서는 모두가 한꺼번에 초당 체력 %d 회복 · 적도 회복합니다" % int(Realm.WELL_HEAL),
		"고른 종족의 건물은 우리 편: 병사가 %d명보다 적으면 %d초마다 아군 1명을 소환합니다" % [int(CAP.us), int(SUMMON)],
		"다른 세 건물은 %d초마다 적을 %d명씩(건물마다 최대 %d명) · 건물 체력 %s(소환된 병사의 공격은 20%%만 들어가고, 8초 동안 안 맞으면 회복) · 부수면 더 소환하지 않습니다" % [int(SUMMON), int(SQUAD.them), int(CAP.them), Store.won(int(HP)).replace("원", "")],
		"적 건물 셋을 부수고 남은 적까지 모두 쓰러뜨리면 클리어 · 깬 종족은 메뉴에 표시됩니다", "쓰러지면 %d초 뒤 우리 건물 앞에서 다시 일어납니다 · 우리 건물이 무너진 뒤 쓰러지면 끝" % int(BACK),
		"B: 룬 제단(준비 시간, 또는 우리 건물 곁) · 처치 +%d · 건물 +%d 마력 파편" % [int(SHARDS.kill), int(SHARDS.hall)]]
func win_title() -> String: return "네 깃발 평원 제패"
func pause_line() -> String: return place_name() + " · 남은 적 건물 %d · 남은 적 %d" % [halls_left(), foes_left()]
func record_key() -> String: return record_of(mine)
func bonus() -> int: return 50000 * Store.PAY
func tac() -> Array:
	var out: Array = []
	for r: String in Races.ORDER:
		var c := hall_at(r); var up := standing(r)
		out.push_back({"x": c.x, "z": c.z, "c": ("5f9cff" if r == mine else str(Races.R[r].col)) if up else "8d949c", "r": float(BannerPlain.BODY[r][0]) + 1.5,
			"label": str(Races.R[r].name) + (" (우리)" if r == mine else "") + ("" if up else " 무너짐")})
	if spring(): out.push_back({"x": 0.0, "z": 0.0, "c": "8ff7ea", "r": SPRING, "label": "회복의 원"})
	return out
func marks() -> Array:
	var out: Array = []
	if phase != "fight": return out
	for r: String in Races.ORDER:
		if r == mine or not standing(r): continue
		out.push_back({"at": hall_at(r) + Vector3(0, float(BannerPlain.BODY[r][1]) + 2.0, 0), "c": str(Races.R[r].col), "label": str(BannerPlain.NAMES[r])})
	if spring() and rm.me != null and rm.me.alive and rm.me.hp < rm.me.max_hp * 0.5 and not in_spring(rm.me): out.push_back({"at": Vector3(0, 3.4, 0), "c": "8ff7ea", "label": "회복의 원"})   # (when you need it)
	return out
## the music: the plain's own set (the four banners' march); how far it has come by the landmarks fallen
func music_set() -> String: return "rp"
func music_stage() -> int:
	if phase != "fight": return 1
	var down := 3 - halls_left()
	if down >= 3 or (standing(mine) and float((halls[mine] as Dictionary).hp) < float((halls[mine] as Dictionary).max) * 0.3): return 4
	return 3 if down >= 1 else 2
func state() -> Dictionary:
	var hp := {}
	for r: String in halls: hp[r] = float((halls[r] as Dictionary).hp)
	return {"phase": phase, "halls": hp, "foes": foes_left(), "allies": rm.all.filter(func(f: Realm.Fighter) -> bool: return f.team == "us" and f.alive and not f.me).size(), "clock": fight_clock, "outcome": outcome, "waves": waves.duplicate()}
