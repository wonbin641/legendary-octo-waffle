class_name Law
extends RefCounted
## Stage 6's law (1.101.0, the owner's, C-ㄷ-1: "스테이지6의 법칙은 시작하기전에 네 종족중 하나를 골라서 스테이지 6종류들
## 끝까지 그 종족으로만플레이하게되는거야"): before the first sortie of stage 6 you swear to one of the four peoples, and you
## fight every stage of it (6-1, 6-2, 6-A, 6-B; 6-3 once it is made), in any of its modes, as that people alone. Once each of
## them has been won so the run is finished, and what it leaves the 주인공 (REWARD) is yours for good.
## One people to a game (1.107.0, the owner's, C-ㄷ-8: "플레이어는 절대 한 게임에서 여러종족의 스킬을 얻지 못한다. 처음선택한
## 종족으로 끝까지 가는거야"): the people sworn to first is yours to the end of the game, on the way and once the run is
## finished; no other can be sworn to, so nobody ever has what two of them leave. A game is one mode's progress (이지모드 and
## 하드모드 each their own): wiped, it is a new game and the choice is there again. Until then (1.101.0, 1.102.0) an oath could be
## taken back and another people sworn to after a finished run, what each left being kept: such a save is brought to one (fix):
## a people finished and another on the way, the finished one's; several finished, whichever of them you keep (due, keep).
##
## Kept in the save as law, one mode's progress like the rest (not in the save code):
##   race    the people sworn to, "" for none yet
##   done    the stages of 6 won with it
##   won     [that people] once its run was finished ([] before; a save from before with several, till one is kept: due)
##   scope   the gun the elf's scope sits on, "" while it sits on none
## A stage won before the law came (its people not known, 6-1's changing about) counts for no one's run.

## what a finished run leaves. The owner's for the elf, "일단" (for now): "패시브스킬 주인공이속10프로 회피율50프로. 그리고총기파츠를
## 얻는데 총기하나에만 장착가능하고 못바꿈. 무한사거리와무한줌을가진 조준경. 마우스휠로 확대가능". And for the dwarf (1.102.0, the
## owner's, C-ㄷ-4): "드워프 보상은 액티브 스킬은 지금 드워프의 궁극기와 같아. 포탑을 건설하고, 드워프에게 망치도 주고 망치로 포탑을
## 때리면 포탑체력이 회복돼. 패시브는 5초간 안맞으면 방어막 200이 생성돼. 그리고 상태이상을 안당해. 기절, 화상, 출혈 등등": the active
## skill is HeroTower's, the shield Player's (ward), what no longer takes hold Player.immune's. undead false: worth nothing in the
## zombies' stages (Store.undead; 1.107.0, the owner's, C-ㅂ-12: "드워프도 감염과 중독을 막지 못해. 좀비스테이지에서는 패시브가 없는것과
## 똑같아"). Then (1.107.0, the owner's,
## C-ㄷ-6) the elf's walk made a skill of its own: "엘프 패시브 스킬을 액티브로 바꾸고 지속시간20초에 지속시간지난이후로 쿨타임 3분. 투명,이속30프로
## 증가,회피율 50프로,발,총기 소리0이 됨. 그렇지만 몸에 맞는 피격판정은 그대로임. 즉 적은 자신을 인식 못하지만 허공에 쏘다가 내가 맞을수
## 있음" (WindWalk; until then it was with you always, 10 % and 50 %), and the orc's two: "오크 패시브스킬. 자신의 반경 10M내에서 생명력
## 흡수함. 자신과 근접한 적에게는 100퍼센트. 10미터에서는 10퍼센트. 가까울수록 흡수율 높아짐. 상대가 받은데미지(자신이 가한데미지 아님. …)"
## (steal, Enemies.drain) and "액티브스킬:전쟁의 포효. 크게 포효하여 모든 아군들이 사기를 얻는다. 30초간 슈퍼아머(경직,밀림없음.총기
## 반동없음.)공격속도50%증가.초당 체력 50 회복. 스테이지당 한번만쓸수있음" (WarCry). And the demon's two (1.107.0, the owner's, C-ㄷ-8 and
## C-ㄷ-10): "점프하면 기존보다 몇배의 높이로 점프한다.한4~5m정도. 그리고 이단점프가 가능하다. 이단점프하면 10m는 올라가겠지. 높은곳에서 떨어져도 자동으로
## 날개가 펴져서 서서히 내려온다" (Wings; its numbers are Player.WING; "끌 수도 있고") and "액티브스킬의 이름은 악마의 속삭임:관계역전(한자로표기)"
## (Whisper), of which the owner is choosing between three ways, "밸런스때문에 고민중": all are made, one of them on at a time (Store.settings.whisper).
## (A people not in here would be played and finished all the same, and have its reward from the day it is written in here: won keeps it)
const REWARD := {
	"elf": {
		"active": {"id": "wind", "name": "바람걸음", "t": 20.0, "cd": 180.0, "speed": 1.3, "dodge": 0.5, "text": "Q 키로 20초 동안 투명해져 적이 알아보지 못합니다 · 이동 속도 +30% · 회피율 50% · 발소리와 총소리 없음 · 몸은 그대로라 적이 허공에 쏜 것에 맞을 수 있습니다 · 끝나고 3분 뒤에 다시 쓸 수 있습니다"},
		"part": {"id": "farscope", "name": "천리안 조준경", "text": "사거리와 배율에 끝이 없는 조준경 · 조준 중 마우스 휠로 확대 · 총 하나에만 달 수 있고, 한 번 달면 바꾸거나 뗄 수 없습니다"},
	},
	"dwarf": {
		"active": {"id": "tower", "name": "거대 룬 포탑", "text": "드워프의 궁극기 그대로 · 사람 키 3배의 포탑이 12초 동안 가까운 적을 쏘고 증기 방벽으로 지켜 줍니다 · 싸우면 게이지가 차고, 가득 차면 X 키로 세웁니다 · 포탑 앞에서 V 키는 망치가 되어, 때리면 포탑의 체력이 회복됩니다"},
		"passive": {"name": "룬 갑주", "ward": 200.0, "ward_t": 5.0, "immune": true, "undead": false, "text": "5초 동안 맞지 않으면 방어막 200 생성 · 기절, 화상, 출혈 같은 상태 이상에 걸리지 않음 · 좀비 스테이지에서는 효과 없음"},
	},
	"demon": {
		"active": {"id": "whisper", "name": "악마의 속삭임: 關係逆轉", "t": 5.0, "r": 2.0, "cd": 40.0, "stop_t": 5.0, "stop_d": 0.7, "stop_cd": 30.0,
			"text": "Q 키로 씁니다 · 방식 1: 5초 동안 구체가 온몸을 감싸고, 날아오는 투사체를 쏜 적에게 돌려보냄 · 방식 2: 쓰는 순간 전 맵에 떠 있는 적의 투사체가 모두 쏜 적에게 돌아가 피해를 줌 · 방식 3(시간정지): 5초 동안 적의 투사체가 모두 멈추고, 그동안 쏜 것도 1 m를 못 감 · 방식은 설정에서 고릅니다 · 쿨타임은 방식 1이 40초, 방식 3이 30초, 방식 2는 없음"},
		"passive": {"id": "wings", "name": "악마의 날개", "text": "점프하면 5 m까지 뛰어오르고, 공중에서 한 번 더 뛰면 10 m까지 올라갑니다 · 높은 곳에서 떨어지면 날개가 저절로 펴져 천천히 내려옵니다 · C 키를 누르고 있으면 빨리 내려갑니다 · B 키로 끄고 켤 수 있습니다"},
	},
	"orc": {
		"active": {"id": "cry", "name": "전쟁의 포효", "t": 30.0, "rate": 1.5, "heal": 50.0, "text": "B 키로 크게 포효해 모든 아군의 사기를 올립니다 · 30초 동안 슈퍼아머(경직과 밀림, 총기 반동 없음) · 공격 속도 +50% · 초당 체력 50 회복 · 스테이지마다 한 번만 쓸 수 있습니다"},
		"passive": {"name": "피의 갈증", "steal": 1.0, "steal_far": 0.1, "near": 1.5, "far": 10.0, "text": "반경 10 m 안의 적에게 준 피해만큼 체력 흡수 · 바로 앞에서는 100%, 10 m에서는 10%, 가까울수록 많이 · 적이 실제로 잃은 체력까지만"},
	},
}

## the stages of 6 there are to win
static func stages() -> Array: return Store.STAGE_ORDER.filter(func(s): return Store.realm(s) != "" and not Store.SOON.has(s))
static func blank() -> Dictionary: return {"race": "", "done": [], "won": [], "scope": ""}

const FIRST := [10, 11, 13, 16]   # the stages of 6 there were when the law came (6-1, 6-2, 6-A, 6-B): a finished run has won these at least
## a save's law brought into shape: known peoples, stages and guns only, each once and in the game's order; one people alone, its
## run finished once every stage of 6 has been won with it; no scope on a gun before it is yours
static func fix(v) -> Dictionary:
	var out := blank()
	if not (v is Dictionary): return out
	var w: Array = v.get("won") if v.get("won") is Array else []; var r = v.get("race"); var dn := []
	for n in (v.get("done") if v.get("done") is Array else []):
		if n is int or n is float: dn.push_back(int(n))
	for q: String in Races.ORDER:
		if w.has(q): out.won.push_back(q)
	if out.won.size() == 1: out.race = out.won[0]; out.done = stages().filter(func(s): return FIRST.has(s) or dn.has(s))   # (its run is behind it: it is the one, whatever was sworn to since)
	elif out.won.is_empty() and r is String and Races.ORDER.has(r):
		out.race = r; out.done = stages().filter(func(s): return dn.has(s))
		if out.done.size() >= stages().size(): out.won = [r]
	var g = v.get("scope")
	if g is String and out.won.has("elf") and FarScope.fits(g): out.scope = g
	return out

static func _now() -> Dictionary: return _of(Store.save)
static func _of(s: Dictionary) -> Dictionary:
	if not (s.get("law") is Dictionary): s["law"] = blank()   # (a save the checks laid down by hand)
	return s.law

## the people sworn to ("": none, one is to be chosen before stage 6 can be played), the stages won with it, those left
static func race() -> String: return str(_now().get("race", ""))
static func done() -> Array: return _now().get("done", [])
static func left() -> Array: return stages().filter(func(s): return not done().has(s))
## the people whose run was finished, [] while it is not: what it leaves is yours. Never more than the one: of a save from before
## with several (due) none counts until one is kept
static func won() -> Array: return [] if due() else _now().get("won", [])
static func ended() -> bool: return not won().is_empty()

## a save from 1.101.0 or 1.102.0 with several peoples' runs finished: one of them is to be kept, by whoever plays it
static func due() -> bool: return (_now().get("won", []) as Array).size() > 1
## the peoples there are to swear to: all four in a new game, those finished where one is to be kept, none any more afterwards
static func open_to() -> Array: return _now().won if due() else (Races.ORDER.duplicate() if race() == "" else [])

## sworn to a people, once and for all; or one of several kept (what the others left goes, the elf's scope off its gun with it).
## false: it is not to be had
static func swear(r: String) -> bool:
	if not open_to().has(r): return false
	var law := _now()
	if due(): law.won = [r]
	law.race = r; Store.save["law"] = fix(law)
	Store.settings.realmRace = r; Store.persist_settings(); Store.persist(); return true

## a stage of 6 won: counted if it was won as the people sworn to. true: it was the last of them, and the run is finished
static func win(stage: int, r: String) -> bool:
	var law := _now()
	if r == "" or str(law.race) != r or not stages().has(stage) or (law.done as Array).has(stage): return false
	var had := ended(); law.done.push_back(stage); Store.save["law"] = fix(law)
	return ended() and not had

## whose gifts (REWARD) the 주인공 has: the people whose run they finished, "" before. In developer mode, whichever people's are
## being tried (설정, one at a time; nothing of it is kept in the save)
static func whose() -> String: return _whose(_now())
static func _whose(law: Dictionary) -> String:
	if REWARD.has(tried()): return tried()
	var w: Array = law.get("won", []); return str(w[0]) if w.size() == 1 else ""   # (of several none counts till one is kept: due)
static func tried() -> String: return str(Store.settings.get("tryRace", "")) if bool(Store.settings.get("dev", false)) else ""
static func _gift(kind: String) -> Dictionary: return (REWARD.get(whose(), {}) as Dictionary).get(kind, {})
## ...but for the part that goes on a gun: in somebody else's game too (협동) your guns are your own (C-40, 1.119.0), and so is what sits on
## them, by your own game's law and not by his
static func has_part(id: String) -> bool: return str(((REWARD.get(_whose(_of(Store.own())), {}) as Dictionary).get("part", {}) as Dictionary).get("id", "")) == id
static func has_active(id: String) -> bool: return str(_gift("active").get("id", "")) == id
static func has_passive(id: String) -> bool: return str(_gift("passive").get("id", "")) == id
## what they give the 주인공, only as the 주인공 (Player, Enemies: not while one of stage 6's peoples): the shield they have once
## nothing has hit them for a while (0: none; how long that is), whether what takes hold of a body takes none of theirs. among: in
## one of the zombies' stages, where a passive may be worth nothing
static func ward(among := false) -> float: return float(_gift("passive").get("ward", 0.0)) if _works(among) else 0.0
static func ward_t() -> float: return float(_gift("passive").get("ward_t", INF))
static func immune(among := false) -> bool: return _works(among) and bool(_gift("passive").get("immune", false))
static func _works(among: bool) -> bool: return not among or bool(_gift("passive").get("undead", true))
## ...and how much of the health a foe lost to them comes to them, by how far off he stood (between his skin and yours, m): all of
## it at arm's length, a tenth at 10 m, nothing beyond
static func steals() -> bool: return _gift("passive").has("steal")
static func steal(d: float) -> float:
	var P := _gift("passive")
	if not P.has("steal") or d > float(P.far): return 0.0
	return lerpf(float(P.steal), float(P.steal_far), clampf((d - float(P.near)) / (float(P.far) - float(P.near)), 0.0, 1.0))

## the elf's scope: the gun it sits on, and set on a gun, once and for all (false: not yours, or on one already)
static func scope_gun() -> String: return str(_of(Store.own()).get("scope", "")) if has_part("farscope") else ""
static func mount(gun: String) -> bool:
	if not has_part("farscope") or scope_gun() != "" or not FarScope.fits(gun): return false
	_of(Store.own()).scope = gun; Store.persist()
	return true

## a line on where the run stands: "엘프로 2/4 · 남은 곳 6-A, 6-B", "엘프로 완주"
static func line() -> String:
	if due(): return "끝까지 깬 종족 중 하나를 고를 차례"
	if race() == "": return "아직 고르지 않음"
	if ended(): return "%s 완주" % Races.josa(str(Races.R[race()].name), "으로")
	return "%s %d/%d · 남은 곳 %s" % [Races.josa(str(Races.R[race()].name), "으로"), done().size(), stages().size(), ", ".join(left().map(func(s): return Store.STAGE_TAG[s]))]
