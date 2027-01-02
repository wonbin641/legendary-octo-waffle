class_name Codex
extends RefCounted
## The two books (src/08g_codex.js): every gun's numbers (rate, damage, DPS and DPS with the reload, magazine, reload, range, speed,
## the parts fitted), and every enemy of the stages (health, speed, arms, damage, traits, skills, pay). Numbers are read from the
## tables the game runs on; the words are the browser game's, and for the stages it has not got (5, 6-1, 6-A, 6-B) this one's (6-A's
## demons are the party's foes: they pay the whole party shards, not you money). The book and every card in it are open from the
## start (1.37.0, the owner's: until then the book opened with your first clear, and an enemy's card once a stage it is in was cleared).

const CHIPS := [["all", "전체"], ["1", "1"], ["1-1", "1-1"], ["1-2", "1-2"], ["1-3", "1-3"], ["2", "2"], ["2-1", "2-1"], ["2-2", "2-2"], ["2-N", "2-N"], ["3", "3"], ["3-1", "3-1"], ["3-2", "3-2"], ["4-1", "4-1"], ["4-2", "4-2"], ["4-3", "4-3"], ["5", "5"], ["5-1", "5-1"], ["5-2", "5-2"], ["5-3", "5-3"], ["6-1", "6-1"], ["6-A", "6-A"], ["6-B", "6-B"], ["8", "8"], ["8-1", "8-1"], ["최종장1", "최종장1"], ["최종장2", "최종장2"]]
const INFO_GUN := "DPS는 탄창을 쏘는 동안의 초당 데미지, 재장전 포함은 탄창 하나를 쏘고 다시 넣기까지 평균입니다. 막대는 무기끼리 비교한 값입니다."
const INFO_FOE := "동물 데미지는 절반, 체력은 3분의 2로 줄어든 실제 값입니다 (보스 고릴라와 졸개는 둘 다 그대로, 3-1의 로랜드고릴라는 체력만 그대로). 탈것 위에서는 동물의 공격을 탈것이 대신 맞습니다. 처치 보상은 기본값이고, 머리로 잡으면 1.5배, 이미 깬 스테이지는 0원입니다. 6-A는 일반 난이도에서 네 종족 파티가 받는 수치이고, 처치하면 돈 대신 파티 모두에게 마력 파편을 줍니다. 6-B의 화상은 꺼질 때까지 0.5초마다 탑니다 (초당 8, 최대 6초, 냉각 수조에 들어가면 꺼짐)."

## a whole number with thousands commas (toLocaleString)
static func n(x: float) -> String: return Store.won(roundi(x)).trim_suffix("원")
## one decimal place at most, as String(Math.round(x * 10) / 10)
static func f1(x: float) -> String: return num(roundf(x * 10.0) / 10.0)
static func ms(x: float) -> String: return f1(x) + " m/s"
## a number as JavaScript prints it: 2 not 2.0, 2.5, 0.42
static func num(x) -> String:
	var v := float(x)
	if v == floorf(v) and absf(v) < 1e15: return str(int(v))
	var s := "%.6f" % v; s = s.rstrip("0"); return s.rstrip(".")

static func ready() -> bool: return true   # (open from the start: the owner's, 1.37.0)

static func seen(_tags: Array) -> bool: return true   # (every card open from the start: the owner's, 1.37.0)

## 을/를 after a stage's tag
static func eul(tag: String) -> String: return "을" if tag[tag.length() - 1] in ["1", "3", "6", "7", "8", "0"] else "를"

# ---------------- guns ----------------
static func guns() -> Array:
	var list := []; var top := {"rpm": 0.0, "shot": 0.0, "dps": 0.0, "range": 0.0}
	for id in Weapons.ORDER + Weapons.PRIZE.filter(func(p): return (Store.save.owned as Array).has(p)):   # (a prize gun only once it is yours: 응애's laser rifle, 1.54.0)
		var w := Custom.weapon(id); var shot: float = float(w.dmg) * float(w.pellets); var rpm: float = 60.0 / float(w.rate)
		# a one-round magazine reloads between every shot, so its "rate" is really shot + reload
		var dps: float = shot / float(w.rate) if int(w.mag) > 1 else shot / (float(w.rate) + float(w.reload))
		var sus: float = (float(w.mag) * shot) / (float(w.mag) * float(w.rate) + float(w.reload))
		list.push_back({"id": id, "w": w, "shot": shot, "rpm": rpm, "dps": dps, "sus": sus})
		top.rpm = maxf(top.rpm, rpm); top.shot = maxf(top.shot, shot); top.dps = maxf(top.dps, dps); top.range = maxf(top.range, float(w.range))
	var out := []
	for g: Dictionary in list:
		var id: String = g.id; var w: Dictionary = g.w; var free := id == "pistol"; var owned: bool = (Store.save.owned as Array).has(id)
		var far: bool = w.has("far")   # (천리안 조준경 on it, 1.101.0)
		var rocket: bool = w.get("rocket", false); var grenade: bool = w.get("grenade", false)
		var price := ("무료" if free else (("영구 소유" + (" (보물상자)" if Weapons.PRIZE.has(id) else "") if owned else "대여 " + Store.won(Weapons.rent(id))) + " · " + ("로켓 1발 " if rocket else "총알 100발 ") + Store.won(Weapons.AMMO100[id])))
		var dmg := (num(w.dmg) + " × " + str(int(w.pellets)) + "발 = " + n(g.shot) + (" · %s m 안 ×%s" % [num(w.close[0]), num(w.close[2])] if w.has("close") else "")) if int(w.pellets) > 1 else (("직격 " + n(w.dmg) + " · 폭발 최대 " + n(w.splashDmg) + " (반경 " + num(w.splash) + " m)") if rocket
			else (("폭발 " + n(w.dmg) + " (반경 " + num(w.splash) + " m, 멀수록 약함)") if grenade else n(w.dmg)))
		var mm: float = float(w.moveMul); var move := "100%" if mm == 1.0 else "%d%% (%s%d%%)" % [roundi(mm * 100.0), "+" if mm > 1.0 else "", roundi((mm - 1.0) * 100.0)]
		var fo = w.get("falloff", null)
		var rows := [["연사속도", n(g.rpm) + "발/분 · " + ("자동" if w.get("auto", false) else "단발"), g.rpm / top.rpm],
			["데미지", dmg + (" · 머리 ×" + num(w.head) if float(w.head) > 1.0 else ""), sqrt(g.shot / top.shot)],
			["DPS", n(g.dps) + " · 재장전 포함 " + n(g.sus), sqrt(g.dps / top.dps)],
			["탄창", n(w.mag) + "발 · 예비 " + ("무한" if float(w.reserve) == INF else n(w.reserve) + "발") + (" (최대 %s발)" % num(float(w.mag) + float(w.reserve)) if rocket else "")],
			["재장전", f1(w.reload) + "초"],
			["사거리", ("끝이 없음 (천리안 조준경으로 볼 때) · 보통 " if far else "") + num(w.range) + " m" + ((" · %s~%s m에서 35%%까지 약해짐" % [num(fo[0]), num(fo[1])]) if fo != null else ""), 1.0 if far else float(w.range) / top.range],
			["이동속도", move]]
		var s := Custom.setup(id)
		if s.sight != "iron" or s.muzzle != "none" or s.under != "none" or s.paint != "base":
			var names := [str(Law.REWARD.elf.part.name)] if far else []
			for k in Custom.SLOTS:
				var p := Custom.part_of(k, s[k])
				if p.id != "iron" and p.id != "none": names.push_back(p.name)
			if s.paint != "base":
				for q: Dictionary in Custom.PAINTS:
					if q.id == s.paint: names.push_back(str(q.name) + " 도색")
			rows.push_back(["부속", " · ".join(names) + " (수치에 반영됨)"])
		out.push_back({"name": w.name, "sub": str(w.model) + " · " + str(w.cls), "tag": price, "own": owned, "rows": rows, "note": str(w.get("note", ""))})
	out.push_back({"name": "근접 공격", "sub": "PC 전용 · V 키 또는 마우스 뒤로 버튼", "tag": "무료", "own": false,
		"rows": [["데미지", num(Weapons.MELEE_DMG) + " · 머리 ×2"], ["공격 시간", f1(Weapons.MELEE_T) + "초"], ["사거리", num(Weapons.MELEE_REACH) + " m"], ["이동속도", "100%"]],
		"note": "총을 든 채로 바로 휘두릅니다. 나무 상자도 부술 수 있습니다."})
	for id: String in ["hmg", "hmg2", "gpmg"]:   # (2-N's guns, which stay where they are: GunPosts, 1.107.0)
		var w: Dictionary = Weapons.EXTRA[id]; var rpm := 60.0 / float(w.rate); var dps := float(w.dmg) / float(w.rate); var rows := ceili(Guns.HEAT_MAX / float(w.heat_shot))
		out.push_back({"name": w.name, "sub": str(w.model) + " · " + str(w.cls), "tag": "스테이지 2-N · " + {"hmg": "방벽 위 3곳과 양쪽 초소", "hmg2": "마당 포대 1곳", "gpmg": "마당 진지 3곳 · 엎드려서 쏨"}[id], "own": false,
			"rows": [["연사속도", n(rpm) + "발/분 · 자동", rpm / top.rpm], ["데미지", num(w.dmg) + " · 머리 ×" + num(w.head) + " · 뒤에 있는 %d마리까지 꿰뚫음" % int(w.pierce), sqrt(float(w.dmg) / top.shot)],
				["DPS", n(dps) + " · 재장전 포함 " + n(float(w.mag) * float(w.dmg) / (float(w.mag) * float(w.rate) + float(w.reload))), sqrt(dps / top.dps)], ["탄띠", n(w.mag) + "발 · 예비 " + n(w.reserve) + "발 (웨이브 사이마다 가득 참)"],
				["재장전", f1(w.reload) + "초"], ["과열", "쉬지 않고 %d발을 쏘면 %s초 동안 멈춤" % [rows, num(w.jam)]], ["사거리", num(w.range) + " m", float(w.range) / top.range]],
			"note": {"hmg": "맞고 쓰러진 좀비는 다시 일어나지 못합니다. 초소의 것은 벽 바로 밑과 관문 앞을 옆에서 쏩니다.", "hmg2": "어느 쪽으로든 돌고, 벽을 넘어오는 좀비를 올려다보고 쏩니다. 맞고 쓰러진 좀비는 다시 일어나지 못합니다.",
				"gpmg": "저마다 관문 하나를 마주 봅니다. 모래주머니 뒤에 엎드려 관문을 부수고 들어오는 좀비를 막습니다."}[id] + " 잡고 놓기는 E 키이고, 총알과 열은 자리마다 따로입니다."})
	if Law.has_active("tower"):   # (what stage 6 finished as the dwarf leaves the 주인공, 1.102.0: HeroTower)
		var U: Dictionary = Races.ULT.dwarf; var G: Dictionary = Races.GAUGE; var K := HeroTower.K
		out.push_back({"name": str(Law.REWARD.dwarf.active.name), "sub": "액티브 스킬 · X 키", "tag": "드워프로 완주한 보상", "own": true,
			"rows": [["데미지", "미사일 " + num(U.bolt) + " · " + num(U.every) + "초마다 한 발"], ["DPS", n(float(U.bolt) / float(U.every)) + " · 증기 " + num(U.burn)], ["포탑 체력", n(HeroTower.most()) + " · 망치(포탑 앞에서 V 키) 한 번에 +" + n(HeroTower.most() * float(Races.HAMMER.mend))],
				["사거리", num(U.reach) + " m"], ["서 있는 시간", num(U.t) + "초"], ["증기 방벽", "반경 " + num(U.r) + " m · 안의 적 이동 -%d%% · 밖에서 오는 피해 -%d%% · 방어막 초당 %d" % [roundi((1.0 - float(U.slow)) * 100.0), roundi((1.0 - float(U.cut)) * 100.0), roundi(float(U.shield) * K)]],
				["게이지", "처치 하나에 %d%% · 준 피해 %s마다 1%% · 가만히 있어도 %s초마다 1%%" % [roundi(float(G.kill) / HeroTower.full() * 100.0), n(HeroTower.full() * 0.01 * K / float(G.dmg)), num(HeroTower.full() * 0.01 / float(G.sec))]]],
			"note": "드워프의 궁극기를 그대로 씁니다. 스테이지 1부터 5까지 싸우면 게이지가 차고, 적은 포탑도 노립니다."})
	if Law.has_active("wind"):    # (...as the elf: WindWalk, 1.107.0)
		var W := WindWalk.K()
		out.push_back({"name": str(W.name), "sub": "액티브 스킬 · Q 키", "tag": "엘프로 완주한 보상", "own": true,
			"rows": [["지속 시간", num(W.t) + "초"], ["쿨타임", "%s분 (끝난 뒤부터)" % num(float(W.cd) / 60.0)], ["이동 속도", "+%d%%" % roundi((float(W.speed) - 1.0) * 100.0)], ["회피율", "%d%%" % roundi(float(W.dodge) * 100.0)], ["소리", "발소리와 총소리 없음"]],
			"note": "적이 알아보지 못합니다. 쫓던 적은 마지막으로 본 자리를 쏘고 그 둘레를 찾아다닙니다. 몸은 그대로라 그 총알과 폭발에 맞을 수 있고, 총에 맞은 적은 총알이 온 쪽을 대강 압니다."})
	if Law.has_active("cry"):     # (...and as the orc: WarCry)
		var Y := WarCry.K()
		out.push_back({"name": str(Y.name), "sub": "액티브 스킬 · B 키", "tag": "오크로 완주한 보상", "own": true,
			"rows": [["지속 시간", num(Y.t) + "초"], ["횟수", "스테이지마다 한 번"], ["공격 속도", "+%d%%" % roundi((float(Y.rate) - 1.0) * 100.0)], ["체력 회복", "초당 " + num(Y.heal)], ["슈퍼아머", "경직과 밀림, 총기 반동 없음"], ["받는 아군", "나 · 응애 · 타고 있는 동물 · 팀 모드의 장난감 동료"]],
			"note": "포효는 %s m 안의 적에게 들립니다. 코인으로 이어해도 다시 쓸 수는 없습니다." % num(WarCry.HEARD)})
	if Law.has_active("whisper"):   # (...and as the demon: Whisper, all three of its ways, and Wings)
		var H := Whisper.K()
		out.push_back({"name": str(H.name), "sub": "액티브 스킬 · Q 키", "tag": "악마로 완주한 보상", "own": true,
			"rows": [["방식 1", "구체 배리어 · %s초 · 반경 %s m · 날아오는 투사체를 쏜 적에게" % [num(H.t), num(H.r)]], ["방식 2", "전체 되돌리기 · 쓰는 순간 전 맵의 적 투사체를 모두 쏜 적에게"], ["방식 3", "시간정지 · %s초 · 전 맵의 적 투사체가 멈춤 · 그동안 쏜 것도 1 m를 못 감" % num(H.stop_t)],
				["쿨타임", "방식 1 %s초 · 방식 2 없음 · 방식 3 %s초 (끝난 뒤부터)" % [num(H.cd), num(H.stop_cd)]],
				["피해", "그 투사체가 가진 피해 그대로 · 터지는 것은 둘레의 적에게도 (방식 3은 피해 없음)"], ["안 통하는 것", "근접 공격 · 불 · 물줄기 · 이미 터진 폭발"]],
			"note": "방식은 설정과 일시정지 화면에서, 싸우는 중에는 J 키로도 바꿉니다. 세 방식 모두 적의 투사체에만 통하고, 내가 쏜 것과 아군이 쏜 것은 그대로 날아갑니다. 방식 3 동안에도 적은 계속 움직입니다. 멈춘 투사체는 닿아도 다치지 않고, 끝나면 다시 날아갑니다. 좀비와 동물(스테이지 2, 2-1, 3, 3-1, 3-2)은 투사체를 쏘지 않습니다."})
	if Law.has_passive("wings"):
		out.push_back({"name": str(Law.REWARD.demon.passive.name), "sub": "패시브 스킬 · B 키로 끄고 켬", "tag": "악마로 완주한 보상", "own": true,
			"rows": [["점프", "%s m · 발로 뛸 때(1.1 m)의 네 배 남짓" % num(Player.WING.leap)], ["이단 점프", "공중에서 한 번 더 · %d m까지" % floori(float(Player.WING.leap) + float(Player.WING.again))], ["활강", "%s m보다 높은 데서 떨어지면 저절로 · 초속 %s m" % [num(Player.WING.open), num(Player.WING.fall)]], ["빨리 내려가기", "C 키를 누르고 있는 동안"]],
			"note": "활강하는 동안에는 땅에서처럼 방향을 바꾸고 총도 흔들리지 않습니다. 탈것을 타거나 붙잡히면 접힙니다. 스테이지 5에는 낙하산 대신 날개로 내려앉습니다. 제트백팩은 이단 점프까지 쓴 뒤에 점프를 두 번 더 누르면 켜집니다. 4-3의 무중력에서는 두 배로 세게 박차고, 공중에서도 한 번 날갯짓으로 나아갑니다."})
	return out

# ---------------- enemies ----------------
static func foes() -> Array:
	var T: Dictionary = Enemies.ETYPES.thug; var Z: Dictionary = Enemies.ETYPES.zombie; var A: Dictionary = Animals.ANIMALS; var R: Dictionary = Robots.ROBOTS; var KB: Dictionary = Animals.KONG.boss; var KM: Dictionary = Animals.KONG.minion
	var SG: Dictionary = Safari.GORILLA; var K: Dictionary = Enemies.KITS
	var war := func(t: String, arms: String, what: String) -> Dictionary:
		var W: Dictionary = War.KIND[t]; return {"st": ["8"], "name": W.name, "hp": n(W.hp), "speed": ms(W.v), "arms": arms, "dmg": ("비행기 한 대" if t == "sam" else "한 번 " + n(W.dmg)) + " · " + n(W.r) + " m · " + n(W.cd) + "초마다", "trait": what, "skill": "없음"}
	var B1: Dictionary = Game.BOSS[1]; var B5: Dictionary = Game.BOSS[5]; var B2: Dictionary = Game.BOSS[2]; var B3: Dictionary = Game.BOSS[3]; var B4: Dictionary = Game.BOSS[15]
	var thug := ms(T.speed); var slow := ms(float(T.speed) * 0.9)
	var LAB := ["3", "3-2"]; var ALL3 := ["3", "3-1", "3-2"]
	var BLEED := "출혈 (초당 " + num(Animals.BLEED_DPS) + ", 10초, 상처마다 쌓임)"
	var beast := func(t: String, mul := 1.0) -> String: return n(float(A[t].dmg) * Animals.BEAST_DMG * mul)
	var siege := func(t: String) -> String: return (" · 3-1에서 감시탑 공격 " + num(Safari.SIEGE[t].dmg)) if Safari.SIEGE.has(t) else ""
	var animal := func(t: String, st: Array, o: Dictionary) -> Dictionary:
		var a: Dictionary = A[t]; var e := {"st": st, "name": a.name, "hp": n(Animals.hp_of(t, a.hp)), "speed": "걷기 " + ms(a.speed) + " · 달리기 " + ms(a.run), "arms": "없음", "pay": a.money}; e.merge(o, true); return e
	var bot := func(t: String, o: Dictionary) -> Dictionary:
		var e := {"st": ["4-1"], "name": R[t].name, "hp": n(R[t].hp), "pay": R[t].money}; e.merge(o, true); return e
	var shot := func(S: Array) -> String: return "한 발 " + num(S[3]) + " · " + (num(S[0]) if S[0] == S[1] else num(S[0]) + "~" + num(S[1])) + "발씩, " + num(S[4]) + "~" + num(S[5]) + "초마다"
	var MB: Dictionary = Mite.BABIES; var MS: Dictionary = Mite.SPIKE; var MP: Dictionary = Mite.STOMP; var MF: Dictionary = Mite.FLY; var MT: Dictionary = Mite.STAR
	var TY: Dictionary = ToyFoes.TOYS; var FK: Dictionary = Folk.KINDS; var FD: Dictionary = Fiends.KINDS; var KN: Dictionary = Fiends.KARNOK; var BA: Dictionary = Fiends.BAAL; var IQ: Dictionary = Hellfolk.INQ
	var pct := func(x: float) -> String: return str(roundi(x * 100.0)) + "%"
	var span := func(a: Array) -> String: return num(a[0]) + "~" + num(a[1])
	var HOT := "화상 (초당 " + num(Game.BURN.dps) + ")"   # (6-B: what burns on you, till it goes out or you wade through a quench trough)
	var SHARD := func(k: int) -> String: return "마력 파편 +" + str(k) + " (파티 모두)"
	var toy := func(t: String, o: Dictionary) -> Dictionary:
		var e := {"st": ["5", "5-2"], "name": TY[t].name, "hp": n(TY[t].hp), "speed": ms(TY[t].speed), "pay": TY[t].money}; e.merge(o, true); return e
	var pm := func(t: String, id: String) -> String: return "×" + num(LivingFoes.part_mult(t, id))   # (5-3: a part's multiplier, as the kind has it)
	var LC: Dictionary = LivingFoes.COUNTS; var TB: Dictionary = KsTumbler.BUTT; var TS: Dictionary = KsTumbler.SLAM; var NR: Dictionary = KsNutcracker.ROLES; var SQ: Array = KsNutcracker.SQUAD
	var km := func(t: String, id: String) -> String: return "×" + num(KitchenFoes.part_mult(t, id))   # (5-1: the same, 1.101.0)
	var KC: Dictionary = KitchenFoes.COUNTS; var KS: Dictionary = KitchenShots.KINDS
	var elf := func(t: String, o: Dictionary) -> Dictionary:
		var e := {"st": ["6-1"], "name": FK[t].name, "hp": n(FK[t].hp), "speed": ms(FK[t].speed), "pay": FK[t].money}; e.merge(o, true); return e
	var fiend := func(t: String, o: Dictionary) -> Dictionary:
		var e := {"st": ["6-A"], "name": FD[t].name, "hp": n(FD[t].hp), "speed": ms(FD[t].speed) if float(FD[t].speed) > 0.0 else "제자리", "reward": SHARD.call(int(ModeRaid.SHARDS.kill))}; e.merge(o, true); return e
	var demon := func(t: String, o: Dictionary) -> Dictionary:
		var e := {"st": ["6-B"], "name": FK[t].name, "hp": n(FK[t].hp), "speed": ms(FK[t].speed), "pay": FK[t].money}; e.merge(o, true); return e
	return [
		# stage 1 and 1-1: men with pistols; 1-1's boss has a light-saber (1.107.0, the owner's)
		{"st": ["1"], "name": T.name, "hp": n(T.hp), "speed": thug, "arms": "권총", "dmg": "한 발 9 · 1~3발씩 끊어 쏨", "trait": "부두 곳곳에 미리 자리 잡고 있음 · 보거나 총소리를 들으면 공격", "skill": "없음", "pay": 1000},
		{"st": ["1"], "boss": 1, "more": "thug", "name": B1.name, "hp": n(B1.hp), "speed": slow, "arms": "권총", "dmg": "한 발 " + n(9 * float(B1.dmgMul)) + " · 4발 연사, 쉬는 시간이 짧음", "trait": "보스 · 크고 단단함 · 처치하면 보물상자 (총을 영구 소유)", "skill": "4연발 사격", "pay": 20000},
		{"st": ["1-1"], "name": "헬멧 " + str(T.name), "hp": n(T.hp), "speed": thug, "arms": "권총 · 오토바이 헬멧", "dmg": "한 발 9 · 1~3발씩", "trait": "검은 풀페이스 헬멧이 첫 헤드샷을 한 번 막고 벗겨짐", "skill": "없음", "pay": 1000},
		{"st": ["1-1"], "boss": 1, "more": "helmet", "name": Game.BOSS[6].name, "hp": n(Game.BOSS[6].hp), "speed": "달리기 " + ms(K.saber.run), "arms": "빨간 광선검 · 오토바이 헬멧", "dmg": "베기 " + n(300 * float(Game.BOSS[6].dmgMul)) + " · 1.25초마다", "trait": "보스 · 키 2 m · 헬멧이 첫 헤드샷을 막음 · 보물상자", "skill": "없음", "pay": 20000},
		# stage 1-2: nine kits and the machine-gun boss
		{"st": ["1-2"], "name": "저격수", "hp": n(T.hp), "speed": "제자리 (컨테이너 위)", "arms": "저격총", "dmg": "한 발 140 · 머리를 노림", "trait": "가운데 높은 컨테이너 위에 5명", "skill": "빨간 레이저로 1.3초 조준한 뒤 사격", "pay": 1000},
		{"st": ["1-2"], "name": "황금 " + str(K.deagle.name), "hp": n(T.hp), "speed": thug, "arms": "황금 데저트 이글", "dmg": "한 발 45 · 정확함", "trait": "9명 · 한 발씩 묵직하게", "skill": "없음", "pay": 1000},
		{"st": ["1-2"], "name": K.bomber.name, "hp": n(T.hp), "speed": "달리기 " + ms(K.bomber.run), "arms": "폭탄 조끼", "dmg": "폭발 300 (반경 7 m, 멀수록 약함) · 주변 적도 휘말림", "trait": "10명 · 조끼를 쏘면 그 자리에서 터짐 · 스스로 터지면 돈 없음", "skill": "가까이 오면 팔을 들고 0.6초 뒤 자폭", "pay": 1000},
		{"st": ["1-2"], "name": K.flame.name, "hp": n(T.hp), "speed": thug, "arms": "화염방사기", "dmg": "초당 75 (9.5 m 원뿔) · 방탄조끼로 못 막음", "trait": "3명", "skill": "1.6~2.4초씩 불을 뿜음", "pay": 1000},
		{"st": ["1-2"], "name": K.rifle.name, "hp": n(T.hp), "speed": thug, "arms": "돌격소총", "dmg": "한 발 11 · 3~5발 점사", "trait": "12명 · 8~22 m 거리를 유지", "skill": "없음", "pay": 1000},
		{"st": ["1-2"], "name": K.dagger.name, "hp": n(T.hp), "speed": "달리기 " + ms(K.dagger.run), "arms": "단검", "dmg": "찌르기 70 · 초당 약 2번", "trait": "27명 · 곧장 달려듦", "skill": "없음", "pay": 1000},
		{"st": ["1-2"], "name": str(K.nade.name) + "병", "hp": n(T.hp), "speed": thug, "arms": "수류탄", "dmg": "폭발 100 (반경 5.5 m)", "trait": "10명 · 9~20 m 거리를 유지", "skill": "삑삑 소리가 나는 수류탄을 2.4~3.6초마다 던짐", "pay": 1000},
		{"st": ["1-2"], "name": K.bat.name, "hp": n(T.hp), "speed": "달리기 " + ms(K.bat.run), "arms": "알루미늄 방망이", "dmg": "머리 높이 휘두르기 150 + 밀쳐냄", "trait": "23명", "skill": "없음", "pay": 1000},
		{"st": ["1-2"], "boss": 1, "more": "armed", "name": B5.name, "hp": n(B5.hp), "speed": slow, "arms": "기관총", "dmg": "한 발 10 · 12~18발 연사", "trait": "보스 · 처치하면 보물상자", "skill": "긴 연사", "pay": 20000},
		# stage 1-3: the man of two light-sabers, alone (1.107.0, Duel)
		{"st": ["1-3"], "boss": 1, "more": "duelist", "name": Game.BOSS[24].name, "hp": n(Game.BOSS[24].hp), "speed": "걷기 2.3~2.7 m/s · 달리기 " + ms(K.duel.run), "arms": "파란 광선검 두 자루", "dmg": "번갈아 베기 한 번에 " + n(Duel.MOVES.twin.dmg) + " · 함께 내려 베기 " + n(Duel.MOVES.cross.dmg) + " · 스쳐 가는 돌진 " + n(Duel.MOVES.rush.dmg) + " · 회전 베기 " + n(Duel.MOVES.whirl.dmg), "trait": "보스 · 키 2.2 m · 부하 없이 혼자 · 여기서는 1-1에서 얻은 광선검만 씀 · 보물상자", "skill": "노란 신호의 번갈아 베기는 막기, 닿기 직전에 막으면 받아쳐서 휘청거림 · 빨간 신호는 막을 수 없어 피하기 · 두 검을 엇갈려 막을 때 베면 피해 없이 내 칼이 튕겨 나고 잠시 베지도 막지도 피하지도 못함 · 공격이 끝난 틈에는 막지 못함 · 체력 절반부터 빨라지고 회전 베기를 더함", "pay": 20000},
		# stage 8-1 (1.117.0): the palace's guard, and Kim
		{"st": ["8-1"], "name": "호위병", "hp": "100 · 전망대의 여섯 명은 130", "speed": thug, "arms": "돌격소총 · 기관단총", "dmg": "한 발 11 · 3~5발 점사", "trait": "광장, 대전, 양쪽 날개, 옥좌의 방에 56명 · 김정은이 쓰러지면 총을 버리고 손을 듦", "skill": "없음", "pay": 1000},
		{"st": ["8-1"], "boss": 1, "more": "kim", "name": Game.BOSS[Store.ST_PALACE].name, "hp": n(Game.BOSS[Store.ST_PALACE].hp), "speed": slow, "arms": "황금 데저트 이글", "dmg": "한 발 " + n(45 * float(Game.BOSS[Store.ST_PALACE].dmgMul)), "trait": "보스 · 옥좌의 방에서 기다림 · 쓰러지면 북한이 항복하고 모든 국토가 점령됨 (보물상자 없음)", "skill": "체력 절반에서 연막을 치고 560 m 전망대로 달아남 · 호위병 여섯 명이 더 나옴", "pay": 20000},
		# stage 2: zombies (no health there: a bite infects, a dash poisons)
		{"st": ["2"], "name": Z.name, "hp": n(Z.hp), "speed": "1.3~2.0 m/s · 돌진 8.5 m/s", "arms": "없음", "dmg": "스테이지 2는 체력 대신 · 물리면 감염 (5초 안에 해독약)", "trait": "쓰러져도 3초 안에 한 번 더 쏘지 않으면 다시 일어남 · 머리를 맞혀 잡으면 머리가 터지고 다시 일어나지 못함 · 일어나기 전에 처치하면 돈 1.5배", "skill": "체력 30% 이하에서 한 번 돌진 · 맞으면 중독 (8초 안에 해독약)", "pay": 1000},
		{"st": ["2"], "boss": 1, "more": "zombie", "name": B2.name, "hp": n(B2.hp), "speed": "1.7 m/s · 폭주 ×1.9 · 돌진 13 m/s", "arms": "없음", "dmg": "물리면 감염 · 돌진에 맞으면 2초 기절", "trait": "보스 · 보물상자", "skill": "체력 절반에서 폭주 (빨갛게 변하고 빨라짐) · 5~8초마다 돌진", "pay": 20000},
		# stage 2-1, the wall (1.102.0): the two hundred (Horde)
		{"st": ["2-1"], "name": "몰려오는 좀비", "hp": n(Horde.HP), "speed": "달리기 4.4~6.4 m/s · 벽 안에서는 2.1~3.0 m/s · 돌진 8.5 m/s", "arms": "없음", "dmg": "물리면 감염 (5초 안에 해독약) · 벽 끝에 매달려서도 팔이 닿는 사람을 묾", "trait": str(Horde.COUNT) + "마리가 " + str(Horde.WAVES.size()) + "번에 나눠 몰려와 서로를 밟고 5 m 방벽을 올라옴 · 아래에 깔린 좀비를 쏘면 위의 좀비들이 무너져 떨어짐 · 죽은 좀비는 벽 아래에 쌓여 다음 좀비의 발판이 됨 · 몸을 맞고 쓰러지면 3초 뒤 한 번만 다시 일어남", "skill": "벽을 넘은 뒤에는 스테이지 2의 좀비와 같음: 체력 30%가 되면 한 번 돌진 (중독)", "pay": 1000},
		# stage 2-2, the ruined city (1.102.0): the dead about the giant's feet, and he (Colossus)
		{"st": ["2-2"], "name": "거인을 따르는 좀비", "hp": n(Colossus.DEAD_HP), "speed": "달리기 4.2~5.6 m/s · 돌진 8.5 m/s", "arms": "없음", "dmg": "물리면 감염 (5초 안에 해독약)", "trait": "거인 둘레에 %d~%d마리 · 부서진 건물 사이에서 계속 모여듦 · 거인에게 먹히면 거인의 체력이 됨 · %d마리를 쓰러뜨릴 때마다 해독약이나 회복 물약을 하나 떨어뜨림(해독약이 하나도 없으면 바로)" % [Colossus.FLOCK[0], Colossus.FLOCK[2], Colossus.LEAVES], "skill": "몇 마리씩 무리를 떠나 당신을 쫓음 · 체력 30% 이하에서 한 번 돌진 (중독)", "reward": "없음 (거인이 부르는 대로 끝없이 옴)"},
		{"st": ["2-2"], "boss": 1, "more": "colossus", "name": Colossus.NAME, "hp": n(Colossus.HP), "speed": "걷기 %.1f~%.1f m/s · 멀면 %.2f배, 아주 멀면 %.2f배 · 돌진 %.1f~%.1f m/s" % [Colossus.PACE[0], Colossus.PACE[2], Colossus.JOG, Colossus.JOG * Colossus.HURRY, Colossus.CHARGE_V[0], Colossus.CHARGE_V[2]], "arms": "맨손 · 길에 버려진 차", "dmg": "내리치기 %s · 주먹 %s · 발 %s · 팔 휘두르기 %s · 돌진 %s · 던진 차 %s · 울부짖기 1초에 %s" % [n(Colossus.SLAM[0]), n(Colossus.PUNCH[0]), n(Colossus.STOMP[0]), n(Colossus.SWEEP), n(Colossus.CHARGE), n(Colossus.CAR[0]), n(Colossus.ROAR_DPS)], "trait": "보스 · 보물상자 · 좀비 수백 마리가 뭉친 16 m 거인 · 몸의 머리 %d개는 맞히면 한 발에 하나씩 터져 사라지고, 사라진 만큼 무리의 울부짖음이 약해짐 · 빨간 상처와 벌린 입이 약점: 계속 맞히면 한쪽 무릎을 꿇음 · 체력 66%%와 33%%에서 사나워지고, 그때마다 모든 총의 예비탄 1/3을 보급받음" % ColossusArt.HEADS, "skill": "좀비 셋이나 넷을 움켜쥐어 먹고 하나에 최대 체력의 %.1f%%씩 회복 (손이나 입을 쏘면 떨어뜨림) · 온몸의 좀비가 함께 울부짖음 (벽이나 차 바로 뒤에서는 다치지 않음) · 차 던지기 · 제 몸의 좀비를 뜯어 던지기 · 바닥을 내리친 물결은 점프로" % (Colossus.SWALLOW[0] * 100.0), "pay": int(Enemies.ETYPES.giant.money) * 20},
		# stage 2-N, the same wall wave after wave (1.107.0): Endless's three kinds
		{"st": ["2-N"], "name": "끝없이 몰려오는 좀비", "hp": n(Horde.HP) + " · 웨이브마다 +%d%%" % roundi((float(Endless.plan(2).hp) - 1.0) * 100.0), "speed": "달리기 4.4~6.4 m/s · 웨이브마다 빨라짐 (최대 %s배) · 벽 안에서는 2.1~3.0 m/s" % num(Endless.plan(99).pace), "arms": "없음", "dmg": "물리면 감염 (5초 안에 해독약) · 기관총을 잡고 있으면 떨어져 나감",
			"trait": "첫 웨이브 %d마리, 그 뒤로 %d마리씩 더 · 5웨이브마다 대규모 습격 · 2웨이브부터 일부는 관문(체력 %s)을 두드려 부수고 마당으로 들어옴 · 벽 안에 살아 있는 좀비가 %d마리가 되면 끝" % [int(Endless.plan(1).count), int(Endless.plan(2).count) - int(Endless.plan(1).count), n(Gates.HP), Endless.INSIDE], "skill": "벽을 넘은 뒤에는 스테이지 2의 좀비와 같음: 체력 30%가 되면 한 번 돌진 (중독) · 이미 막아 본 웨이브의 좀비는 돈을 주지 않음", "pay": 1000.0 * Endless.PAY},
		{"st": ["2-N"], "name": "질주하는 좀비", "hp": n(Horde.HP * Endless.TOUGH[Endless.FAST]) + " · 웨이브마다 늘어남", "speed": "다른 좀비의 %s배" % num(Endless.QUICK[Endless.FAST]), "arms": "없음", "dmg": "물리면 감염", "trait": "4웨이브부터 섞여 나와 맨 먼저 벽과 관문에 닿음 · 약해서 몇 발이면 쓰러짐", "skill": "벽 안에서도 1.5배로 달려듦", "pay": 1000.0 * Endless.PAY},
		{"st": ["2-N"], "name": "덩치 좀비", "hp": n(Horde.HP * Endless.TOUGH[Endless.BIG]) + " · 웨이브마다 늘어남", "speed": "다른 좀비의 %s배" % num(Endless.QUICK[Endless.BIG]), "arms": "없음", "dmg": "물리면 감염 · 관문을 다른 좀비의 %d배로 부숨" % int(Endless.BIG_BLOW), "trait": "6웨이브부터 관문으로만 옴 · 총알에는 느려질 뿐 넘어지지 않고, 폭발이나 한 발 %d이 넘는 총에만 넘어짐" % int(Endless.BIG_FALL), "skill": "없음", "pay": 1000.0 * Endless.PAY},
		# stage 3, 3-1 and 3-2: animals
		animal.call("zebra", ALL3, {"dmg": "없음", "trait": "싸우지 않음 · 맞으면 옆 얼룩말과 함께 지그재그로 달아남 · 3-1에서는 감시탑 둘레를 맴돌며 방해", "skill": "바닥에서 바로 올라탈 수 있음 (탈것 1단계)"}),
		animal.call("buffalo", ALL3, {"dmg": "들이받기 " + beast.call("buffalo") + " + 3초 기절 + " + BLEED, "trait": "무리 지어 다님" + siege.call("buffalo"), "skill": "발을 구른 뒤 일직선 돌진 · 비스듬한 벽은 타고 미끄러짐"}),
		animal.call("hippo", ALL3, {"dmg": "물기 " + beast.call("hippo") + " + " + BLEED, "trait": "가까이 가면 덤빔" + siege.call("hippo"), "skill": "입을 크게 벌렸다가 꽉 다묾"}),
		animal.call("rhino", ALL3, {"dmg": "떨어질 때 " + n(100.0 * Animals.BEAST_DMG) + " + " + BLEED + " · 탈것 위면 탈것이 뿔 " + beast.call("rhino"), "trait": "가까이 가면 덤빔" + siege.call("rhino"), "skill": "돌진 끝에 뿔로 하늘 높이 띄움 · 떨어질 때 또 받히면 더 높이 · 떨어지며 동물을 덮치면 그 동물 최대 체력의 30%"}),
		animal.call("cheetah", ALL3, {"dmg": "스치며 물기 " + beast.call("cheetah") + " + " + BLEED, "trait": "가장 빠른 동물" + siege.call("cheetah"), "skill": "바로 옆을 스치는 직선 질주 중에 물고 지나감"}),
		animal.call("tiger", ALL3, {"dmg": "스치며 물기 " + beast.call("tiger") + " + " + BLEED, "trait": "치타처럼 사냥" + siege.call("tiger"), "skill": "포효: 1초 동안 저절로 도망침 (기린·코끼리 위에서는 버팀)"}),
		animal.call("lionM", ALL3, {"hp": n(Animals.hp_of("lionM", float(A["lionM"].hp) * Lab.LION_SCALE)), "dmg": "물기 " + beast.call("lionM") + " + " + BLEED, "trait": "갈기가 있는 숫사자 · 1.5배 크기 (연구소 6마리 · 사파리 7마리)" + siege.call("lionM"), "skill": "왕의 포효: 호랑이 빼고 모든 동물이 무릎 꿇고 체력 1/3 회복, 포효마다 10%씩 빨라짐 (최대 1.5배)"}),
		animal.call("giraffe", ALL3, {"dmg": "목 휘두르기 " + beast.call("giraffe") + " + " + BLEED, "trait": "머리를 맞히면 데미지 " + num(A.giraffe.headX) + "배 · 3-1에서는 감시탑 위의 나를 노림", "skill": "긴 목을 곤봉처럼 내려침 (감시탑 난간 위까지 닿음) · 길들이면 얼룩말 위에서 올라탈 수 있음 (2단계)"}),
		animal.call("elephant", ALL3, {"dmg": "엄니 " + beast.call("elephant") + " · 돌진 " + beast.call("elephant", 1.2) + " + " + BLEED, "trait": "처치하면 상아 (상점에서 " + Store.won(Meta.ivory_price()) + ")" + siege.call("elephant"), "skill": "돌진 · 나무 상자를 부수며 지나감 · 기린 위에서 올라탈 수 있음 (3단계)"}),
		{"st": ["3-1"], "name": SG.name, "hp": n(SG.hp), "speed": "달리기 " + ms(KM.run) + " · 돌진 " + ms(KM.charge), "arms": "없음", "dmg": "주먹 " + n(float(KM.punch) * float(SG.dmgMul)) + " · 돌진 " + n(float(KM.chargeDmg) * float(SG.dmgMul)) + " + " + num(KM.stun) + "초 기절 + " + BLEED, "trait": "6마리 · 평소엔 어슬렁거리다가 가까이 가거나 총소리를 듣거나 맞으면 덤빔 · 감시탑 공격 " + num(Safari.SIEGE.gorilla.dmg), "skill": "번갈아 휘두르는 주먹 · 느린 돌진", "pay": A.gorilla.money},
		{"st": LAB, "name": "고릴라 졸개", "hp": n(float(B3.hp) / 4.0), "speed": "달리기 " + ms(KM.run) + " · 돌진 " + ms(KM.charge), "arms": "없음", "dmg": "주먹 " + n(KM.punch) + " · 돌진 " + n(KM.chargeDmg) + " + " + num(KM.stun) + "초 기절 + " + BLEED, "trait": "보스가 가슴을 두드리면 " + str(Animals.MINIONS_AT) + "마리가 위에서 떨어짐 · 보스 체력의 1/4", "skill": "주먹 · 느린 돌진 (회복이 김) · 점프는 안 함", "pay": 1000},
		{"st": LAB, "boss": 1, "more": "gorilla", "name": B3.name, "hp": n(B3.hp), "speed": "달리기 " + ms(KB.run) + " · 돌진 " + ms(KB.charge), "arms": "없음", "dmg": "주먹 " + n(KB.punch) + " · 돌진 " + n(KB.chargeDmg) + " + " + num(KB.stun) + "초 기절 · 내려찍기 즉사 · 출혈 없음", "trait": "보스 · 방탄유리 우리 (3: 9번 우리가 열리고 15초 뒤 · 3-2: 마지막 차례)", "skill": "번갈아 훅 · 잦은 돌진 · 내가 선 자리로 큰 점프 (빨간 원 " + num(Animals.SLAM_R) + " m 안이면 즉사) · 가슴 치기로 졸개 소환 (최대 " + str(Animals.SUMMON_MAX) + "번)", "pay": int(A.gorilla.money) * 20},
		# stage 4: the ship's crew
		bot.call("cctv", {"speed": "고정 (천장)", "arms": "볼트 포", "dmg": shot.call(R.cctv.shot), "trait": "복도 천장의 양옆 · 시야 " + num(R.cctv.sight) + " m", "skill": "없음"}),
		bot.call("patrol", {"speed": "순찰 " + ms(R.patrol.speed) + " · 덤빌 때 " + ms(Robots.FLY.run), "arms": "맨손 격투 (주먹 · 발차기)", "dmg": "주먹 " + num(R.patrol.punch) + " × 3 · 앞차기 " + num(R.patrol.front) + " · 옆차기 " + num(R.patrol.side) + " · 날아차기 " + num(R.patrol.fly) + " + 조금 밀쳐냄", "st": ["4-1", "4-3"], "trait": "4-1 복도 18대 (운전실 문 앞의 경비 4대 포함), 4-3 메인홀 8대 (메인홀 문이 열려야 깨어남) · 사람처럼 생긴 흰 로봇 · 정해진 길을 왕복 순찰 · 머리가 약점",
			"skill": "연계기: 가까이 있으면 원투원 주먹에 이어 앞차기, 옆차기 (주먹은 약하고 옆차기가 가장 셈 · 거리를 벌리면 도중에 끊김) · 날아차기: " + num(Robots.FLY.from) + "~" + num(Robots.FLY.to) + " m 떨어져 있으면 달려와서 날아 차고, 맞으면 조금 뒤로 밀려남 (옆으로 비키면 빗나감)"}),
		bot.call("droneA", {"name": "드론 A", "speed": ms(R.droneA.speed), "arms": "볼트 포", "dmg": shot.call(R.droneA.shot), "st": ["4-1", "4-2"], "trait": "4-1 복도에 많음 · 4-2 운전실에서 10대가 여왕벌 둘레를 떼 지어 맴돌며 지킴 (나를 쫓지 않고 나와 여왕 사이를 가림 · 여왕벌이 쓰러지면 함께 떨어짐) · 메인홀엔 없음 · 총 한 방에 터짐", "skill": "없음"}),
		bot.call("mine", {"speed": "튀어나오면 " + ms(R.mine.speed), "arms": "폭약", "dmg": "폭발 " + num(R.mine.dmg) + " (반경 3.5 m) · 옆 마인도 연쇄 폭발", "st": ["4-1", "4-3"], "trait": "4-1 복도와 4-3 메인홀 바닥에 묻혀 있음", "skill": num(R.mine.sight) + " m 안에 오면 튀어나와 달려들어 터짐"}),
		bot.call("mbee", {"speed": ms(R.mbee.speed), "arms": "장궁", "dmg": "화살 " + num(Bees.ARROW.dmg) + " (조금씩 떨어지며 날아가고, 맞은 자리에 박힘)", "st": ["4-2"], "trait": "4-2 운전실에 5마리 · 여왕벌의 벌집에서 3마리씩 더 나옴 (작게 나와 커짐, 동시에 최대 " + str(Bees.QUEEN.cap) + "마리) · 투구 쓴 궁수 벌 · 투구가 약점 · 여왕벌이 쓰러지면 함께 떨어짐", "skill": "거리를 두고 머리 위에서 활을 " + num(Bees.DRONE.draw) + "초 당겨 (시위에 화살이 보임) 쏘고, 어깨 너머 화살통에서 다음 화살을 꺼냄"}),
		bot.call("gdrone", {"boss": 2, "more": "queen", "name": R.gdrone.name, "speed": ms(R.gdrone.speed) + " · 돌진 " + num(Bees.QUEEN.dash_speed) + " m/s · 꿀을 마시면 ×" + num(Bees.QUEEN.buff), "arms": "창 · 벌집", "dmg": "창 돌진 " + num(Bees.QUEEN.dash_dmg) + " + 크게 밀쳐냄", "st": ["4-2"], "trait": "4-2의 보스 · 왕관을 쓴 여왕벌 · 운전실에서 드론 A 10대(둘레를 떼 지어 맴돌며 지킴)와 수컷벌 드론 5마리의 호위를 받음 · 운전실 문이 열린 뒤에야 나를 알아챔 (들어가면 문이 잠김) · 처음 보면 경보로 75 m 안의 로봇을 깨움 · 쓰러지면 호위와 불러낸 벌이 모두 떨어지고 메인홀 열쇠를 얻으며 4-2 클리어 (보물상자 없음)", "skill": "패턴 사이 " + num(Bees.QUEEN.gap[0]) + "~" + num(Bees.QUEEN.gap[1]) + "초 · 1. 창에 빛을 모으며 " + num(Bees.QUEEN.gather) + "초 나를 겨눈 뒤, 몸을 " + num(Bees.QUEEN.wind) + "초 떨다가 겨눈 곳으로 돌진 (그 뒤 " + num(Bees.QUEEN.rest_t) + "초 멈춤) · 2. 왼손의 벌집을 열어 " + num(Bees.QUEEN.call_at) + "초 뒤부터 수컷벌 드론 " + str(Bees.QUEEN.call_n) + "마리 소환 (벌집에서 작게 나와 커짐) · 3. 체력 " + pct.call(Bees.QUEEN.honey_below) + " 이하에서 꿀 마시기 (" + num(Bees.QUEEN.drink) + "초 걸림, " + num(Bees.QUEEN.honey_cd) + "초마다): " + num(Bees.QUEEN.heal_t) + "초 동안 초당 " + pct.call(Bees.QUEEN.heal) + " 회복, " + num(Bees.QUEEN.buff_t) + "초 동안 이동속도 30% 빨라짐 (초록 아우라)", "pay": int(R.gdrone.money) * 10}),
		{"st": ["4-3"], "boss": 1, "more": "mite", "name": B4.name, "hp": n(B4.hp) + " (거대 로봇 " + pct.call(1.0 - Mite.SPLIT) + " · 비행접시 " + pct.call(Mite.SPLIT) + ")", "speed": "거대 로봇 " + num(Mite.WALK[0]) + "~" + num(Mite.WALK[1]) + " m/s · 내려찍기 충격파 " + num(MP.speed) + " m/s · 비행접시 최고 " + num(MF.top) + " m/s",
			"arms": "새끼 응애 · 등 가시 미사일 · 다리 내려찍기 · 레이저 포인터 라이플 · 별 탄막 · 돌진", "dmg": "새끼 응애 물기 " + num(MB.bite) + " · 가시 미사일 " + num(MS.dmg) + " (반경 " + num(MS.blast) + " m) · 내려찍기 충격파 " + num(MP.dmg[0]) + " · " + num(MP.dmg[1]) + " · 두 다리 " + num(MP.dmg[2]) + " (점프로 피함) + 튕겨 오름 · 레이저 한 발 " + num(Mite.LASER.dmg) + " (" + str(int(Mite.LASER.bursts) * int(Mite.LASER.shots)) + "발) · 별 한 발 " + num(MT.dmg) + " · 비행접시 돌진 " + num(MF.bump) + " + 크게 밀쳐냄",
			"trait": "4-3의 보스 · 벌 유충에 기생하며 벌들을 조종해 온 응애 · 메인홀 (들어가면 문이 잠김) · 1페이즈는 역피라미드 구덩이 속 거대 로봇 (눈이 약점) · 체력 " + pct.call(Mite.SPLIT) + "에서 중력 유지 장치를 두 앞다리로 내려찍어 함께 터지며 메인홀이 무중력이 됨 · 2페이즈는 유리 돔 비행접시 (돔 속 응애가 약점) · 체력이 다하면 맨몸으로 살려 달라고 빎: 살려 줄지 처치할지 묻습니다",
			"skill": "1페이즈: 배의 해치로 새끼 응애 " + span.call(MB.n) + "마리 (동시에 최대 " + str(MB.max) + "마리, 계단을 올라와 물어뜯음) · 등 가시 " + span.call(MS.n) + "발 (솟았다가 나를 쫓아옴, 총으로 맞히거나 폭발에 휘말리면 그 자리에서 부서짐, " + num(MS.regrow) + "초면 다시 자람) · 다리 내려찍기: 경고음을 내고 몸을 일으켜 앞다리 하나, 다른 하나, 두 다리를 한꺼번에 차례로 바닥에 내리찍음 · 찍을 때마다 충격파 고리가 바닥을 따라 퍼져 구덩이 계단을 타고 홀 벽까지 감 (고리가 지나갈 때 발이 바닥에 닿아 있으면 맞고 튕겨 오르며, 점프 중이면 발밑으로 지나감) · 2페이즈: 제트 분사로 방향을 바꾸며 날고, 레이저 포인터 라이플(초록 광선으로 " + num(Mite.LASER.aim) + "초 겨눈 뒤 " + str(Mite.LASER.shots) + "발씩 " + str(Mite.LASER.bursts) + "번 · 계속 움직이면 뒤로 지나가고, 화물이나 기둥 뒤로 숨으면 막힘) · 큰 나선 별 탄막(돌며 다가오는 세 팔 사이가 피할 틈) · 회전하는 별 소용돌이 (별은 벽이나 화물에 닿으면 터짐) · 돌진"},   # (no reward row: what finishing it brings is not told before, the owner's, 1.41.0)
		# stage 5: the toys of the children's room (the sweep's hundred; the team modes' toys are these)
		toy.call("soldier", {"arms": "기관단총 · 저격총 · 수류탄", "dmg": "기관단총 한 발 10 · 3~4발씩, 1.4~2.2초마다 · 저격총 한 발 30, 3.5~5초마다 · 수류탄 " + num(ToyFoes.NADE_DMG) + " (반경 " + num(ToyFoes.NADE_R) + " m, 던지고 " + num(Proj.TOY_FUSE) + "초 뒤 터짐)", "trait": "42명: 담요 참호와 책상에 20, 책상·2층침대·책장 위 저격수 10, 태엽 로봇마다 곁에 보초 하나 (12) · 저격수는 60 m까지 봄 · 초록·황토색 플라스틱 한 덩어리로 받침 위에 섬",
			"skill": "나를 보기 전에는 받들어총 자세로 서 있고 이따금 경례 · 보이면 무릎 쏴 (총구에 초록 불꽃), 이따금 다른 자리로 뛰어감 · 수류탄: " + num(ToyFoes.NADE_NEAR) + "~" + num(ToyFoes.NADE_FAR) + " m 안이면 " + num(ToyFoes.NADE_GAP.x) + "~" + num(ToyFoes.NADE_GAP.y) + "초마다 던짐 (저격수는 안 던짐) · 위장: " + num(ToyFoes.CAMO_AFTER) + "초 동안 가만히 서 있으면 " + num(ToyFoes.CAMO_BLINK) + "초 안 보였다가 " + num(ToyFoes.CAMO_BLINK) + "초 보이기를 되풀이 (그동안 유도 로켓 조준이 안 걸리고 체력 막대도 숨음)"}),
		toy.call("figure", {"arms": "기관단총 · 펌프 물총 (피규어마다 하나)", "dmg": "기관단총 한 발 6 · 6~9발씩, 34 m 안에서 1.2~1.9초마다 · 물총 6 × 6발, 13 m 안에서 1.6~2.2초마다 (맞으면 7초 동안 젖음)", "trait": "22명 · 책장, 옷장, 2층침대 위층, 블록 다리 같은 높은 곳", "skill": "이단 점프 (벽이 막거나 내가 더 높으면) · 높은 데서 떨어질 때 등의 팩에서 낙하산을 펴고 활강"}),
		toy.call("rc", {"speed": "돌아다닐 때 " + ms(ToyFoes.RC_WANDER) + " · 들이받으러 올 때 최고 " + ms(ToyFoes.RC_TOP), "arms": "블래스터 · 등 미사일 · 은색 폭탄 · 궤도 몸통", "dmg": "블래스터 한 발 " + num(ToyFoes.BOLT_DMG) + " · 3~4발씩, 1.5~2.3초마다 · 미사일 " + num(ToyFoes.POD_DMG) + " × 2 (반경 " + num(ToyFoes.POD_R) + " m) · 폭탄 " + num(ToyFoes.BOMB_DMG) + " (반경 " + num(ToyFoes.BOMB_R) + " m) · 들이받기 10~25 (빠를수록 셈) + 밀쳐냄 · 부서지면 배터리 스파크 최대 " + num(ToyFoes.SPARK_DMG) + " (반경 " + num(ToyFoes.SPARK_R) + " m)", "trait": "12대 · 침대 밑과 카펫 · 구리 돔 머리, 투명한 가슴 속 톱니바퀴, 등의 태엽 열쇠, 궤도 두 줄 · 곁에 플라스틱 군인 보초 하나 · 맞으면 가슴 덮개가 들썩이고 얼굴이 찡그려짐 · 쓰러질 때 태엽이 풀리며 빙글빙글 돌다 옆으로 넘어지고 앞바퀴 하나가 빠져 굴러감 · 팀 모드 셋(배터리 쟁탈전·기차 호위전·취침 시간 술래잡기)에는 편마다 2대: 바닥으로만 다니고, 아군 것은 파랑(체력 " + num(ToyMatch.ALLY_HP) + "), 상대 것은 빨강",
			"skill": "가까이에서 보이면 달려와 들이받고, 아니면 쉬지 않고 아무 데로나 달림 (빠를수록 크게 돌고 미끄러짐) · 나를 보면 허리를 돌려 " + num(ToyFoes.GUN_R) + " m 안에서 블래스터를 쏨 (초록 광선) · " + num(ToyFoes.POD_NEAR) + "~" + num(ToyFoes.POD_FAR) + " m 안이면 " + num(ToyFoes.POD_GAP.x) + "~" + num(ToyFoes.POD_GAP.y) + "초마다 등에서 미사일 2발 (높이 솟았다가 휘어 내려와 내 양옆에 떨어짐, 내가 움직이면 조금 따라옴) · " + num(ToyFoes.BOMB_NEAR) + "~" + num(ToyFoes.BOMB_FAR) + " m 안이면 " + num(ToyFoes.BOMB_GAP.x) + "~" + num(ToyFoes.BOMB_GAP.y) + "초마다 은색 폭탄을 던짐 · 나를 보기 전에는 달리다 이따금 경례 · 배터리 나눔: " + num(ToyFoes.SHARE_R) + " m 안의 장난감은 " + num(ToyFoes.SHARE_MUL) + "배 빨리 쏨"}),
		toy.call("brick", {"arms": "권총", "dmg": "한 발 9 · 2~3발씩, 40 m 안에서 1.2~2.0초마다", "trait": "24명 · 블록 다리 위아래, 카펫의 블록 사이, 장난감 통 곁 · 체력이 1/4 줄 때마다 블록이 하나씩 떨어짐 · 체력이 2/3, 1/3 아래로 내려가면 몸통에 금이 감",
			"skill": "나를 보기 전에는 서서 이따금 손을 흔들고, 고개를 돌려 둘러보거나 끄덕임 · 벽을 곧장 타고 오름 (10 m까지) · 떨어진 블록을 주우면 1/4 회복, 맞지 않고 나를 못 보는 채로 5초가 지나면 다 회복 · 9~14초마다 앞에 블록 벽을 쌓음 (체력 60, 방 전체 " + str(ToyFoes.WALL_MAX) + "개까지)"}),
		# stage 5-1: the kitchen's ten (1.101.0, the owner's "주방의 적들을 다 다르게"): as the living room's, every number read from the kinds'
		# own tables, the multipliers from their parts (KitchenFoes.part_mult), how many of each from where they stand (KitchenFoes.COUNTS)
		toy.call("fruit", {"st": ["5-1"], "hp": n(KkFruit.HP) + " (갈라진 반쪽 " + n(KkFruit.HALF_HP) + " · 다시 붙으면 " + n(KkFruit.JOINED) + ")", "arms": "몸통 박치기",
			"dmg": "박치기 " + num(KkFruit.RAM.dmg) + " + 밀쳐냄",
			"trait": str(KC.fruit) + "개 · 생김새가 모두 다름 · 맞으면 찍찍이가 떨어지며 두 쪽으로 갈라짐",
			"skill": "통통 뛰어와 움츠렸다가 몸을 던짐 · 갈라진 두 쪽은 " + num(KkFruit.APART) + "초 뒤 서로 찾아가 다시 붙음 · 짝을 잃은 반쪽은 다른 과일의 반쪽과도 붙음 · 자로 베면 두 쪽이 한 번에 베임"}),
		toy.call("candybox", {"st": ["5-1"], "arms": "사탕",
			"dmg": "사탕 " + num(KS.candy.dmg) + " × " + str(KkCandybox.BURST.n) + " (한 통에 " + str(CandyArt.MAG) + "발)",
			"trait": str(KC.candybox) + "명 · 동물 머리가 모두 다름 · 머리 " + km.call("candybox", "head") + " · 통에 남은 사탕이 보임",
			"skill": num(KkCandybox.NEAR) + "~" + num(KkCandybox.FAR) + " m를 지키며 고개를 젖혀 사탕을 쏨 · 다 쏘면 고개를 젖힌 채 통을 채우고, 그동안 ×" + num(KkCandybox.OPEN) + " · 불에 맞으면 사탕이 녹아 " + num(KkCandybox.JAM) + "초 동안 못 쏨"}),
		toy.call("hangul", {"st": ["5-1"], "arms": "글자 셋이 모여 만드는 낱말",
			"dmg": "불: 불덩이 " + num(KS.fireball.dmg) + " × " + str(KkHangul.FIRE.n) + " · 물: 물줄기 " + num(KkHangul.JET.dmg) + "씩 + 밀어냄 · 쿵: 충격파 " + num(KkHangul.SLAM.dmg) + " (뛰면 피함) · 펑: 폭발 " + num(KkHangul.POP.dmg) + " (반경 " + num(KkHangul.POP.r) + " m)",
			"trait": str(KC.hangul) + "개 (ㅂ ㅁ ㅋ ㅍ ㅜ ㅓ ㄹ ㅇ) · 냉장고 문에 붙어 있다가 " + num(KkHangul.AWAKE) + " m 안에 들어가면 떨어져 날아다님",
			"skill": "낱말은 한 번에 하나 · 모이는 동안 " + num(KkHangul.BREAK) + "만큼 맞히면 흩어져 " + num(KkHangul.APART) + "초 비틀거림 · 부순 글자의 낱말은 다시 못 만듦: ㅜ가 없으면 펑만 남음 · 쓸 낱말이 없는 글자는 혼자 들이받음 (" + num(KkHangul.BUMP.dmg) + ")"}),
		toy.call("mugsaucer", {"st": ["5-1"], "arms": "완두콩 · 들어 올리는 빛",
			"dmg": "완두콩 " + num(KS.pea.dmg) + " × " + str(KkMugsaucer.PEAS.n) + " · 떨어뜨린 장난감 " + num(KitchenFoes.DROP.dmg) + " + 기절 " + num(KitchenFoes.DROP.stun) + "초",
			"trait": str(KC.mugsaucer) + "대 · 접시 위 컵에 완두콩 조종사 · 컵 " + km.call("mugsaucer", "dome"),
			"skill": "머리 위에 떠서 완두콩을 쏨 · 이따금 다른 장난감을 빛으로 들어 올려 내 위에서 놓음 (바닥의 고리가 떨어질 자리) · 물에 맞으면 미끄러져 " + num(KkMugsaucer.SPIN.t) + "초 뒤 떨어져 깨지고, 깔린 적은 " + num(KkMugsaucer.SPIN.dmg)}),
		toy.call("panegg", {"st": ["5-1"], "arms": "프라이팬 · 조리 도구",
			"dmg": "찌르기 " + num(KkPanegg.LANCE.dmg) + " · 프라이팬 " + num(KkPanegg.BASH.dmg) + " + 크게 밀쳐냄",
			"trait": str(KC.panegg) + "명 · 앞에 든 프라이팬이 총알을 튕김 · 투구 " + km.call("panegg", "helmet"),
			"skill": "때리는 동안은 프라이팬이 비켜남 · 프라이팬에 불을 " + num(KkPanegg.HOT) + "초 대면 뜨거워서 놓침 · 폭발은 프라이팬을 돌아 들어감 · 부서지면 달걀 프라이"}),
		toy.call("gummy", {"st": ["5-1"], "arms": "몸에 박힌 총알 · 배치기",
			"dmg": "뱉은 총알 " + num(KkGummy.SPIT.dmg) + " × " + str(GummyArt.HOLDS) + " · 배치기 " + num(KkGummy.FLOP.dmg) + " (반경 " + num(KkGummy.FLOP.r) + " m)",
			"trait": str(KC.gummy) + "마리 · 총알이 젤리에 박혀 ×" + num(KkGummy.SOFT) + "만 아픔",
			"skill": "총알이 " + str(GummyArt.HOLDS) + "발 박히면 부풀었다가 한꺼번에 되돌려 뱉음 · 가까우면 뛰어올라 배로 덮침 · 불에 금방 녹고, 물총과 자는 그대로 먹힘"}),
		toy.call("pepper", {"st": ["5-1"], "arms": "후추 구름 · 박치기",
			"dmg": "박치기 " + num(KkPepper.BUTT.dmg) + " + 밀쳐냄 · 터지는 구름 " + num(KitchenHaze.BOOM.you),
			"trait": str(KC.pepper) + "개 · 뚜껑 " + km.call("pepper", "top") + " · 깨지면 그 자리에 후추가 떠 있음",
			"skill": "후추를 뿌려 구름을 남김: 안에 있으면 재채기가 나서 조준이 튐 · 구름에 불이 닿으면 터져 적에게 " + num(KitchenHaze.BOOM.dmg) + " (반경 " + num(KitchenHaze.BOOM.r) + " m) · 구름 셋이면 제 재채기에 넘어짐 · 물에 맞으면 " + num(KkPepper.CLOG) + "초 동안 구멍이 막힘"}),
		toy.call("icepenguin", {"st": ["5-1"], "arms": "배로 미끄러지기",
			"dmg": "들이받기 " + num(KkIcepenguin.SLIDE.dmg) + " + 밀쳐냄",
			"trait": str(KC.icepenguin) + "마리 · 냉장고 꼭대기에 두 줄로 서 있음 · 머리 " + km.call("icepenguin", "head"),
			"skill": "나를 보면 한 줄이 차례로 뛰어내려 배로 미끄러져 옴 · 지나간 자리는 " + num(KitchenHaze.ICE.life) + "초 동안 얼음이라 발이 미끄러짐 · 불에 " + num(KkIcepenguin.MELT) + "배 · 물총에는 다치지 않고 얼어 커짐 (두 번까지, 체력 +" + num(KkIcepenguin.MORE) + ")"}),
		toy.call("dipbird", {"st": ["5-1"], "speed": "제자리", "arms": "부리 · 컵의 물",
			"dmg": "내려찍기 " + num(KkDipbird.PECK.dmg) + " + 밀쳐냄 · 물방울 " + num(KkDipbird.FLICK.dmg) + " × " + str(KkDipbird.FLICK.drops),
			"trait": str(KC.dipbird) + "마리 · 싱크대 곁, 저마다 물컵 앞 · 머리 " + km.call("dipbird", "head") + " · 컵은 " + num(KkDipbird.CUP_HP) + " 맞으면 깨짐",
			"skill": "빨간 물이 목을 타고 머리까지 차면 목을 늘여 찍음 · 멀리 있으면 컵의 물을 마시고 뿌림 · 컵이 깨지면 흔들리다 멈추고 어디를 맞아도 ×" + num(KkDipbird.DRY)}),
		toy.call("cooker", {"st": ["5-1"], "boss": 2, "more": "cooker", "pay": int(TY.cooker.money) * 10, "arms": "주걱 · 입김 · 주먹밥 · 뛰어 찍기 · 김 폭발",
			"dmg": "주걱 " + num(KkCooker.SMACK.dmg) + " · 입김 " + num(KkCooker.BREATH.dmg) + "씩 · 뛰어 찍기 " + num(KkCooker.STOMP.dmg) + " (반경 " + num(KkCooker.STOMP.r) + " m, 뛰면 피함) · 주먹밥 " + num(KS.rice.dmg) + " · 김 폭발 " + num(KkCooker.BLOW.dmg) + " (반경 " + num(KkCooker.BLOW.r) + " m, 무언가 뒤에 숨으면 피함)",
			"trait": "중간보스 · 아일랜드 식탁 위에서 잠듦 · 적 " + str(KkCooker.WAKE_KILLS) + "개를 쓰러뜨리거나, 맞히거나, " + num(KkCooker.WAKE_R) + " m 안에 들어가면 깨어남 · 뚜껑이 닫혀 있으면 ×" + num(KkCooker.SHUT) + ", 열리면 속 " + km.call("cooker", "core"),
			"skill": "맞을수록 압력이 참 (배의 압력계) · 반을 넘어 추가 딸랑거리면 물총 " + str(ceili(float(KkCooker.NEED[0]) / 9.0)) + "~" + str(ceili(float(KkCooker.NEED[-1]) / 9.0)) + "발에 뚜껑이 " + num(KkCooker.OPEN) + "초 열림 · 가득 차면 사방으로 김을 뿜음 · 체력이 " + str(roundi(KkCooker.ANGRY * 100.0)) + "% 아래면 더 빨라짐"}),
		# stage 5-3: the living room's nine (5-4 till 1.92.0; 1.90.0, the owner's guide 9.2): every number read from the kinds' own tables, the
		# multipliers from their parts (LivingFoes.part_mult), how many of each from where they stand (LivingFoes.COUNTS)
		toy.call("tumbler", {"st": ["5-3"], "arms": "박치기 · 내려찍기 · 구르는 몸",
			"dmg": "박치기 " + num(TB.dmg) + " + 밀쳐냄 · 내려찍기 " + num(TS.dmg) + " (반경 " + num(TS.r) + " m, 뛰면 피함) · 구르는 몸에 닿으면 " + num(KsTumbler.ROLL.dmg),
			"trait": str(LC.tumbler) + "개 · 쓰러지지 않음: 몸통과 머리 " + pm.call("tumbler", "body") + " · 밑동 " + pm.call("tumbler", "base") + " (" + str(roundi(rad_to_deg(KsTumbler.BARE))) + "° 넘게 기울어 나를 볼 때만)",
			"skill": "총알이 몸을 밀어 흔듦 · 흔들리는 박자에 맞춰 쏘면 공명해 크게 기욺 · " + num(TB.r) + " m 안이면 두 박 젖혔다가 첫 박에 박치기 · 멀리서 " + num(float(TS.wait) / WaltzClock.BAR) + "마디 머물면 세 번 흔들어 내려찍기 · 물에 맞으면 더 오래 흔들림"}),
		toy.call("jackbox", {"st": ["5-3"], "speed": "제자리", "arms": "가위 팔 끝의 권투 장갑",
			"dmg": "장갑 " + num(KsJackbox.PUNCH) + " + 밀쳐냄 (" + num(KsJackbox.POP_REACH) + " m까지)",
			"trait": str(LC.jackbox) + "개 · 닫힌 상자 " + pm.call("jackbox", "box") + " · 튀어나온 광대 머리 " + pm.call("jackbox", "head"),
			"skill": "보이면 손잡이를 " + num(KsJackbox.CRANK_BARS) + "마디 돌리며 왈츠 첫 다섯 음을 연주하고, 다음 첫 박에 튀어나옴 · 돌리는 동안 손잡이를 " + num(KsJackbox.JAM_HITS) + "번 맞히면 음이 틀리며 " + num(KsJackbox.JAM_BARS) + "마디 걸림 (그동안 상자 ×" + num(KsJackbox.JAM_MULT) + ")"}),
		toy.call("spintop", {"st": ["5-3"], "arms": "몸통 박치기",
			"dmg": "돌진 " + num(KsSpintop.DASH_HIT) + " + 밀쳐냄 (" + ms(KsSpintop.DASH) + ")",
			"trait": str(LC.spintop) + "개 · 회전이 방패: " + num(KsSpintop.S_GUARD) + " 이상이면 고리에 맞은 총알이 튕김 · 위에서 쏘면 스티커 " + pm.call("spintop", "sticker") + " · 비틀거리면 어디든 ×" + num(KsSpintop.WOBBLE_MULT),
			"skill": "회전은 저절로 줄고 경기장 그릇 안에서 다시 참 · 팽이끼리 부딪히면 둘 다 " + num(KsSpintop.CLASH) + "씩 잃고 튕겨남 · 물에 맞으면 크게 느려짐"}),
		toy.call("origami", {"st": ["5-3"], "speed": ms(KsOrigami.CRUISE) + " · 내리꽂기 " + ms(KsOrigami.DIVE), "arms": "부리",
			"dmg": "내리꽂기 " + num(KsOrigami.DIVE_HIT),
			"trait": str(LC.origami) + "마리, " + str(KsOrigami.FLOCK) + "마리씩 무리 · 한 발이면 펼쳐져 떨어짐 · 창가의 천 마리 학 줄 사이에 숨어 있음",
			"skill": "V자로 날다가 금빛 선을 긋고 박자에 맞춰 내리꽂음 · 빗나가면 부리가 " + str(KsOrigami.STUCK_BARS) + "마디 박혀 퍼덕임 · 불에 " + num(KsOrigami.FIRE_MULT) + "배, 물에 젖으면 날지 못함"}),
		toy.call("nutcracker", {"st": ["5-3"], "hp": "북 " + n(NR.drum.hp) + " · 근위병 " + n(NR.guard.hp) + " · 총병 " + n(NR.musket.hp),
			"speed": ms(KsNutcracker.MARCH) + " (박마다 한 걸음 · 첫 박에 발 구름)", "arms": "줄 달린 코르크 총 · 긴 칼 · 턱",
			"dmg": "코르크 " + num(KsNutcracker.CORK.dmg) + " (" + num(KsNutcracker.CORK.range) + " m) · 찌르기 " + num(KsNutcracker.LUNGE.dmg) + " · 물기 " + num(KsNutcracker.CHOMP.dmg),
			"trait": str(LC.nutcracker) + "명, 여섯이 한 분대 (북 " + str(SQ.count("drum")) + " · 근위병 " + str(SQ.count("guard")) + " · 총병 " + str(SQ.count("musket")) + ") · 한 분대는 벽난로 선반 위 · 근위병의 칼은 1·2박에 앞을 막음",
			"skill": "발을 맞춰 행진 · 북이 한 마디를 울리면 다음 첫 박에 총병이 한꺼번에 쏨 · 북 치는 병사가 쓰러지면 분대가 박자를 잃음 (따로 쏘고 조준이 흐트러짐)"}),
		toy.call("marionette", {"st": ["5-3"], "arms": "떨어지기 · 팔 돌리기 · 나무 공",
			"dmg": "떨어지기 " + num(KsMarionette.DROP.dmg) + " · 팔 돌리기 박마다 " + num(KsMarionette.WHIRL.dmg) + " · 공 " + num(KsMarionette.JUGGLE.dmg),
			"trait": str(LC.marionette) + "개 · 천장 레일의 조종대에 줄 " + str(KsMarionette.STRINGS.size()) + "개로 매달림 · 줄은 한 발에 끊김 · 몸통 " + pm.call("marionette", "body"),
			"skill": "줄을 한꺼번에 풀어 내 위로 떨어짐 · 끊긴 줄마다 할 수 있는 것이 줄어듦 (손: 공 하나씩, 머리: 조준이 빗나감, 발: 떨어질 자리가 흔들림) · 다섯을 다 끊으면 무너짐"}),
		toy.call("ballerina", {"st": ["5-3"], "speed": "제자리 (오르골 상자 위)", "arms": "거울 번쩍임",
			"dmg": "없음 · 거울에 비친 해가 " + num(KsBallerina.GLINT.blind) + "초 동안 눈을 가림 (" + num(KsBallerina.GLINT.cone) + "° 안에서 볼 때만)",
			"trait": str(LC.ballerina) + "개 · 그녀가 곧 음악: 가장 가까운 발레리나와의 거리로 오르골 소리가 커짐 · 마지막 하나가 쓰러지면 오르골 소리가 그 판 내내 사라짐",
			"skill": num(KsBallerina.AURA_R) + " m 안의 적을 빠르게 함 · 짧은 사이에 많이 맞으면 뚜껑을 닫음 · 태엽 열쇠를 " + str(KsBallerina.KEY_HITS) + "번 맞히면 " + num(KsBallerina.WOUND.bars) + "마디 동안 멈추고 " + num(KsBallerina.WOUND.mult) + "배로 아픔"}),
		toy.call("bubblefrog", {"st": ["5-3"], "speed": "한 마디에 한 번 뜀", "arms": "비눗방울 · 큰 방울 · 혀",
			"dmg": "방울 " + num(KsBubblefrog.FAN.dmg) + " × " + str(KsBubblefrog.FAN.n) + " · 큰 방울에 갇히면 떠오름 (총 " + str(KsBubblefrog.TRAP.shots) + "발로 터뜨림) · 통이 터지면 혀 " + num(KsBubblefrog.TONGUE.dmg),
			"trait": str(LC.bubblefrog) + "개 · 울음주머니 " + pm.call("bubblefrog", "sac") + " (부풀 때) · 등의 비눗물 통은 " + num(KsBubblefrog.TANK_HP) + " 맞으면 터짐",
			"skill": "첫 박에 뛰고 작은 방울을 부채꼴로 · 목이 두 박 부푼 뒤 첫 박에 큰 방울 · 갇혀 떠오른 사람은 떨어질 때 다침"}),
		toy.call("matryoshka", {"st": ["5-3"], "boss": 2, "more": "matryoshka", "pay": int(TY.matryoshka.money) * 10, "hp": n(TY.matryoshka.hp) + " (껍데기 다섯: " + ", ".join(KsMatryoshka.SHELLS.map(func(v: float) -> String: return n(v))) + ")",
			"arms": "내려찍기 · 구르기 · 꽃 부메랑 · 회전 · 야바위 · 도망",
			"dmg": "내려찍기 " + num(KsMatryoshka.SLAM.dmg) + " (반경 " + num(KsMatryoshka.SLAM.r) + " m, 뛰면 피함) · 구르기 " + num(KsMatryoshka.ROLL.dmg) + " · 꽃 " + num(KsMatryoshka.FLOWERS.dmg) + " × " + str(KsMatryoshka.FLOWERS.n),
			"trait": "중간보스 · 괘종시계 곁에서 잠듦 · 적 " + str(KsMatryoshka.WAKE.kills) + "개를 쓰러뜨리거나, 그녀를 " + str(KsMatryoshka.WAKE.hits) + "번 맞히거나, " + num(KsMatryoshka.WAKE.near) + " m 안에 들어가거나, 일곱 시 종이 울리면 깨어남 · 깨진 껍데기는 방에 남아 엄폐물이 됨",
			"skill": "껍데기마다 싸우는 법이 다름: 1 뛰어 내려찍기와 구르기 · 2 꽃 부메랑 · 3 팽이처럼 돌며 총알 튕기기, 그다음 어지러움 · 4 넷으로 나뉘어 섞임 (진짜는 고양이를 안고 자장가를 흥얼거림) · 5 금빛 아기가 가구 밑으로 도망"}),
		# stage 6-1: the elves of the Silverwood border, and the Archmage
		elf.call("elf_ranger", {"arms": "연발 석궁", "dmg": "볼트 " + num(Folk.BOLT.dmg) + " · 세 발씩, 2.2~3.2초마다 · 튕긴 볼트 " + num(Folk.TRICK.dmg), "trait": "32명 · 엄폐물 뒤에서 쏨 · 46 m까지 봄", "skill": "나를 볼 수 없으면 거울 껍질 은백양 줄기에 튕겨 모퉁이 너머로 쏨 (4~6.5초마다, " + num(Folk.TRICK.warn) + "초 전에 들어가고 나가는 길이 빛줄로 보임)"}),
		elf.call("elf_blade", {"arms": "쌍검", "dmg": "베기 " + num(Folk.CUT.dmg) + " (" + num(Folk.CUT.reach) + " m)", "trait": "13명 · 웅크려 매복하다 13 m 안에서 내가 보이면 덤빔 (먼 총소리에는 안 나옴)", "skill": "좌우로 대시하며 다가옴 · 길을 막는 것은 뛰어넘음 · 높은 곳(데크, 탑 갤러리)의 나에게 바람 걸음으로 한 번에 뛰어오름 (" + num(Folk.STEP_UP.min) + "~" + num(Folk.STEP_UP.max) + " m)"}),
		elf.call("elf_sniper", {"arms": "장궁", "dmg": "화살 " + num(Folk.ARROW.dmg), "trait": "9명 · 나뭇가지 위 · 70 m까지 봄", "skill": "활을 당기는 " + num(Folk.ARROW.draw) + "초 동안 빛줄이 나에게 닿음 · 쏜 뒤 " + num(Folk.ARROW.rest) + "초 쉼"}),
		elf.call("elf_mage", {"arms": "비전 지팡이", "dmg": "빛 구슬 " + num(Folk.ORB.dmg) + " (반경 " + num(Folk.ORB.splash) + " m)", "trait": "6명", "skill": "천천히 따라오는 빛 구슬 (" + num(Folk.ORB.life) + "초 동안, 3.8~4.8초마다) · 8 m 안으로 가면 순간 이동"}),
		elf.call("archmage", {"boss": 1, "more": "archmage", "speed": "다가오지 않음 (천문대에서 순간 이동)", "arms": "비전 볼트 · 룬 · 혼천의 광선", "dmg": "볼트 18 × 5갈래 × 2번 · 룬 90 (반경 3 m, 1.4초 뒤) · 광선 " + num(Folk.BEAM.dmg) + " (닿을 때마다)", "trait": "보스 · 탑 꼭대기 천문대의 혼천의 곁 · 처치하면 보물상자 (남은 엘프가 있어도 스테이지 클리어)",
			"skill": "5초마다 혼천의 둘레로 순간 이동 · 체력 2/3에서 바람검사 둘을 부름 (돈과 처치 수 없음), 바닥 위 0.5 m를 " + num(Folk.BEAM["for"]) + "초 동안 도는 광선 (뛰어넘음) · 1/3부터 일곱 갈래 볼트, 룬 둘, 광선 두 줄, 3초마다 순간 이동", "pay": int(FK.archmage.money) * 20}),
		# stage 6-A: the demons on the road to the fallen tower (the four peoples' party meets them; they pay in shards)
		fiend.call("guard", {"arms": "화염 미늘창 · 화염 창", "dmg": "미늘창 " + num(Fiends.HALBERD.dmg) + " (" + num(Fiends.HALBERD.reach) + " m) · " + num(Fiends.SPEAR.near) + "~" + num(Fiends.SPEAR.far) + " m에서 창 " + num(Fiends.SPEAR.dmg), "trait": "15명: 무너진 외성문의 잔해 뒤와 성벽에 12, 사슬 다리 가운데 쉼터에 3 · 파티가 다가오거나 맞으면 깨어남",
			"skill": "가까우면 미늘창 (" + num(Fiends.HALBERD.cd) + "초마다), 멀면 화염 창을 던짐 (" + span.call(Fiends.SPEAR.cd) + "초마다)"}),
		fiend.call("sniper", {"speed": "제자리 (기둥 위)", "arms": "저격 창", "dmg": "창 " + num(Fiends.LANCE.dmg) + " + 뒤로 밀려남 (다리 위라면 용암으로 떨어질 수도)", "trait": "4명 · 사슬 다리 양옆 기둥 위 · 90 m까지 봄", "skill": "붉은 조준선을 " + num(Fiends.LANCE.aim) + "초 비춘 뒤 던짐 · " + num(Fiends.LANCE.cd) + "초마다"}),
		fiend.call("beast", {"arms": "없음", "dmg": "돌진 " + num(Fiends.CHARGE.dmg) + " + 옆으로 크게 내던짐 · 내려찍기 " + num(Fiends.SLAM.dmg) + " (반경 " + num(Fiends.SLAM.r) + " m)", "trait": "정예 · 사슬 다리 동쪽 끝에 1마리", "skill": num(Fiends.CHARGE.warn) + "초 예고 뒤 다리를 따라 돌진 (" + num(Fiends.CHARGE.cd) + "초마다) · 가까우면 내려찍기", "reward": SHARD.call(int(ModeRaid.SHARDS.elite))}),
		fiend.call("defender", {"speed": "제자리 (계단 위)", "arms": "불 항아리", "dmg": "폭발 " + num(Fiends.LOB.dmg) + " (반경 " + num(Fiends.LOB.r) + " m) + 화상 (초당 " + num(Fiends.LOB.burn) + ", " + num(Fiends.LOB.burn_t) + "초)", "trait": "6명: 탑 나선 계단에 4, 꼭대기 층 난간에 2", "skill": "계단을 오르는 파티를 내려다보며 포물선으로 던짐 (" + span.call(Fiends.LOB.cd) + "초마다)"}),
		fiend.call("imp", {"arms": "화염 볼트", "dmg": "볼트 " + num(Fiends.BOLT.dmg) + " · " + span.call(Fiends.BOLT.cd) + "초마다", "trait": "작고 빠르게 날아다님 · 바알이 심연의 태양을 충전할 때 " + str(int(BA.imps)) + "마리씩 부름", "skill": "없음", "reward": SHARD.call(int(ModeRaid.SHARDS.imp))}),
		fiend.call("karnok", {"boss": 2, "more": "karnok", "hp": n(FD.karnok.hp) + " + 흑요석 보호막 " + n(FD.karnok.shield), "arms": "유황 사슬 투창 · 지옥불 사슬 · 처형 도끼",
			"dmg": "투창 " + num(KN.jav) + " + 뒤로 밀려남 · 화염 파동 " + num(KN.wave) + " + 화상 · 사슬 회오리 " + num(KN.spin_dmg) + " (반경 " + num(KN.spin_r) + " m) · 처형 도끼 " + num(KN.hook_axe),
			"trait": "중간보스 · 탑 상층 난간 · 결계 수정 둘(체력 " + n(KN.anchor_hp) + ", 비전과 물리로만 깨짐)이 살아 있는 동안 보호막이 초당 " + num(KN.anchor_regen) + " 참 · 투창을 룬 단검으로 튕겨 내면 " + num(KN.jav_back) + " 고정 피해와 보호막 −" + n(KN.jav_cut),
			"skill": num(KN.jav_cd) + "초마다 투창 · " + num(KN.wave_cd) + "초마다 계단을 굴러 내려오는 나선 화염 파동 (점프로 넘음) · " + pct.call(KN.phase2) + "에서 계단으로 뛰어내림: 사슬 회오리 (" + num(KN.spin_t) + "초 동안 계단을 따라 돌진), 갈고리 납치 (" + num(KN.hook_wind) + "초 뒤 처형 도끼: 가슴의 영혼 코어에 " + num(KN.hook_cancel) + "을 넣거나 " + num(KN.hook_bomb_r) + " m 안에서 폭탄이 터지면 끊기고 " + num(KN.stagger) + "초 경직)",
			"reward": SHARD.call(int(ModeRaid.SHARDS.kill)) + " · 남긴 타락한 마력 핵: 파티 모두 비기 100%, 파편 +" + str(int(KN.core_shards))}),
		fiend.call("baal", {"boss": 1, "more": "baal", "hp": n(FD.baal.hp) + " + 화염 방어막 " + n(FD.baal.shield), "speed": ms(FD.baal.speed) + " · 2페이즈에는 " + num(BA.hover) + " m 위에 뜸", "arms": "지옥불 구체 · 혈약 사슬 · 유황 균열 · 마그마 검",
			"dmg": "부채꼴 " + num(BA.fan_dmg) + " · 균열 " + num(BA.rift_dmg) + " + 화상 · 할퀴기 " + num(BA.claw_dmg) + " · 유성 " + num(BA.meteor_dmg) + " · 흡수 초당 " + num(BA.drain_dps) + " · 태양 " + num(BA.sun_dmg) + " (모두에게) · 화로 초당 " + num(BA.aura_dps) + " · 검기 " + num(BA.wave_dmg),
			"trait": "보스 · 용암에서 솟은 하늘 제단 (반지름 26 m) · 방어막은 " + num(BA.barrier_wait) + "초 동안 안 맞으면 초당 " + num(BA.barrier_regen) + "씩 다시 참 · " + pct.call(BA.phase2) + ", " + pct.call(BA.phase3) + "에서 다음 페이즈 · " + pct.call(BA.eclipse_at) + "에서 종말의 일식 (" + num(BA.eclipse_t) + "초 동안 영창하고 그동안 모든 공격 " + num(BA.eclipse_mul) + "배, 6 m 안에서 폭탄이 터질 때마다 2.5초 늦춰짐 · 끝까지 가면 실패)",
			"skill": "1페이즈: 앞 120°에 구체 " + str(int(BA.fan_n)) + "개씩 " + str(int(BA.fan_waves)) + "번, 두 명을 가장자리 말뚝에 묶는 사슬 (체력 " + num(BA.bind_hp) + ", " + num(BA.bind_t) + "초 안에 끊지 못하면 용암으로), 바닥 40%에 균열 (" + num(BA.rift_warn) + "초 예고) · 2페이즈: 석주 셋을 부수고 유성우 " + num(BA.meteor_t) + "초, 영혼 흡수 광선 " + num(BA.drain_t) + "초, " + num(BA.sun_cd) + "초마다 심연의 태양 " + num(BA.sun_t) + "초 (날개 코어 둘(각 " + num(BA.core_hp) + ")을 부수면 추락해 " + num(BA.crash_t) + "초 동안 받는 피해 +50%) · 3페이즈: 제단이 21 m로 줄고 " + num(BA.rage) + "배 빨라짐, " + num(BA.aura_r) + " m 안의 화로 (받는 회복 절반), 3연격 마그마 검기",
			"reward": SHARD.call(int(ModeRaid.SHARDS.kill)) + " · 토벌 승리 (등급에 따라 소재·명성 주화·전설 룬 유물)"}),
		# stage 6-B: the demons of the obsidian altar's caldera (you alone, with your guns), and the Inquisitor
		demon.call("dm_imp", {"arms": "발톱 · 불화살", "dmg": "불화살 " + num(Hellfolk.IMP.dmg) + " · 두 발씩, " + span.call(Hellfolk.IMP.cd) + "초마다", "trait": "8마리 · 날개로 날며 " + span.call(Hellfolk.IMP.ring) + " m 둘레를 맴돎", "skill": "쏘고 나면 " + num(Hellfolk.IMP.hang) + "초 멈춤 · 맞으면 다른 자리로 날아감"}),
		demon.call("dm_guard", {"arms": "화염 미늘창 · 불창", "dmg": "미늘창 " + num(Hellfolk.HALBERD.dmg) + " + 밀쳐냄 · " + num(Hellfolk.SPEAR.near) + "~" + num(Hellfolk.SPEAR.far) + " m에서 불창 " + num(Hellfolk.SPEAR.dmg) + " + " + HOT, "trait": "11명", "skill": "가까우면 미늘창 (" + num(Hellfolk.HALBERD.cd) + "초마다), 멀면 떨어지며 나는 불창 (" + span.call(Hellfolk.SPEAR.cd) + "초마다)"}),
		demon.call("dm_adept", {"arms": "지옥불 지팡이", "dmg": "불의 인장 " + num(Hellfolk.SEAL.dmg) + " (반경 " + num(Hellfolk.SEAL.r) + " m) + " + HOT + " · 불씨 " + num(Hellfolk.EMBER.dmg) + " + " + HOT, "trait": "6명", "skill": "발밑에 " + num(Hellfolk.SEAL.fuse) + "초 뒤 터지는 인장 (" + span.call(Hellfolk.SEAL.cd) + "초마다) · 따라오는 불씨 (" + span.call(Hellfolk.EMBER.cd) + "초마다) · 다가가면 불꽃 걸음으로 물러남"}),
		demon.call("dm_sniper", {"arms": "유황 창", "dmg": "창 " + num(Hellfolk.LANCE.dmg) + " + 밀쳐냄 · " + num(Hellfolk.LANCE.near) + " m 안이면 " + num(Hellfolk.LANCE.quick) + "초 조준에 " + num(Hellfolk.LANCE.near_dmg), "trait": "10명: 회랑에 여섯, 첨탑 전망대에 넷", "skill": "붉은 조준선 " + num(Hellfolk.LANCE.aim) + "초 뒤 던짐 · " + num(Hellfolk.LANCE.rest) + "초 쉼"}),
		demon.call("dm_warden", {"arms": "갈고리 사슬 · 철퇴", "dmg": "갈고리 " + num(Hellfolk.HOOK.dmg) + " + 끌어당김 · 내려찍기 " + num(Hellfolk.SLAM.dmg) + " (반경 " + num(Hellfolk.SLAM.r) + " m) + 밀쳐냄", "trait": "정예 2 · 판갑: 몸통에 맞은 총알은 " + pct.call(Hellfolk.ARMOUR) + "만 들어감", "skill": num(Hellfolk.HOOK.near) + "~" + num(Hellfolk.HOOK.far) + " m에서 붉은 선 " + num(Hellfolk.HOOK.warn) + "초 뒤 갈고리 (" + span.call(Hellfolk.HOOK.cd) + "초마다) · 가까우면 내려찍기"}),
		demon.call("inquisitor", {"boss": 1, "more": "inquisitor", "arms": "심판의 창 · 낙인 · 화염 부채 · 사슬",
			"dmg": "창 " + num(IQ.lance) + " + " + HOT + " · 낙인 " + num(IQ.brand) + " (반경 " + num(IQ.brand_r) + " m, " + num(IQ.brand_fuse) + "초 뒤) · 부채 " + num(IQ.fan_dmg) + " × " + str(int(IQ.fan_n)) + "발 × " + str(int(IQ.fan_waves)) + "번 · 사슬 휘두르기 " + num(IQ.sweep_dmg) + " + 밀쳐냄 + " + HOT,
			"trait": "보스 · 북쪽 회랑에서 내려다보다가 " + num(IQ.rouse) + " m 안으로 다가가거나 맞거나 용암 조석이 오면 깨어남 · 처치하면 보물상자",
			"skill": "심판의 창 세 발 (각각 붉은 선 " + num(IQ.lance_aim) + "초) · 낙인 셋 · 임프 소환 (" + str(int(IQ.imps[0])) + "마리씩 " + num(IQ.call[0]) + "초마다; 돈과 처치 수 없음) · " + pct.call(IQ.p2) + ": 첨탑과 회랑의 횃대를 오가며 화염 부채 · " + pct.call(IQ.p3) + ": 용암을 불러 올리고 제단으로 내려와 " + num(IQ.rage) + "배 빨라지고, " + num(IQ.sweep_r) + " m 안이면 사슬 휘두르기", "pay": int(FK.inquisitor.money) * 20}),
		# stage 8, the war (1.117.0): what fights it is a unit at a time (War.KIND), and in the air (WarAir.KIND)
		war.call("inf", "소총 · 대전차 로켓", "여섯 명이 한 부대 · 도시를 차지함 · 약해지면 가까운 도시로 물러나 다시 모임"),
		war.call("tank", "전차포", "세 대가 한 부대 · 도시를 차지함 · 철책을 밀고 지나감"),
		war.call("spg", "곡사포", "두 대 · 전선 뒤에서 언덕 너머로 쏨"),
		war.call("mlrs", "로켓 12발", "두 대 · 한꺼번에 쏟아붓고 오래 장전"),
		war.call("sam", "대공 미사일", "한 대 · 비행기만 쏨"),
		war.call("tel", "탄도 미사일", "한 대 · 한반도 어디든 닿음 · 핵탄두도 실음"),
		{"st": ["8"], "name": "비행기", "hp": "2~9발", "speed": ms(WarAir.KIND.an2.v) + " ~ " + ms(WarAir.KIND.kf21.v), "arms": "미사일 · 기관포 · 폭탄", "dmg": "폭탄 6~14개", "trait": "국군 KF-21, F-15K, 폭격기 · 북한군 MiG-29, Su-25, IL-28, AN-2", "skill": "AN-2는 낙하산병을 내리고 폭격기는 핵폭탄을 떨어뜨림"},
	] + AirRaid.cards() + NightRaid.cards()   # (최종장1, 1.110.0; 최종장2, (다음 버전))
