class_name BossPages
extends RefCounted
## What is written on a boss's page in the enemy book, which BossBook draws: 2-2's giant (1.111.0, C-ㅂ-15) and every other boss who
## has a card there (C-ㅂ-16, the owner's: "다른 보스들도 자세히 보기 만들어"). `page` is asked by the name his card has as its "more" in
## Codex.foes(). A page is:
##   name, st (its stages), boss (1, or 2: a middle boss, as on the card), hp (a number, or words), lead (how it goes about it, in a line or two)
##   lines, phases   where each of its parts begins, of its health, and its end; their names ("": none). None of these, nor of the two
##                   that follow, for a boss that fights the same way to its end
##   word            what one of them is called (단계; 페이즈 where the fight itself says so; "": by its name alone, and "each" what they are)
##   turns           what changes from part to part: [what, about it, [[number, about it], one for each part]]
##   blows           [name, about it, from how far, about that, what it costs, about that, the way out of it]; [part, about it] alone is the
##                   heading of those that follow, for a boss whose parts each have blows of their own
##   notes           [what, words]
## The numbers are the fight's own constants, so that a page cannot say one thing and the boss do another: change one there and it
## is changed here. A few that have no name there are written here. All of it is held to the fights, the ways out too (tests/bossfights.gd: run.tscn -- --only=bossfacts;
## the giant by --only=bossbook).

static func page(k: String) -> Dictionary:
	match k:
		"thug": return _thug()
		"helmet": return _helmet()
		"armed": return _armed()
		"duelist": return _duelist()
		"zombie": return _zombie()
		"colossus": return _colossus()
		"gorilla": return _gorilla()
		"queen": return _queen()
		"mite": return _mite()
		"cooker": return _cooker()
		"matryoshka": return _matryoshka()
		"archmage": return _archmage()
		"karnok": return _karnok()
		"baal": return _baal()
		"inquisitor": return _inquisitor()
		"chief": return _chief()
		"kim": return _kim()
	return {}
const ALL := ["thug", "helmet", "armed", "duelist", "zombie", "colossus", "gorilla", "queen", "mite", "cooker", "matryoshka", "archmage", "karnok", "baal", "inquisitor", "chief", "kim"]

# (numbers as they are said: with its thousands parted; to two places at most; two of them; two of them in metres; of a whole)
static func _n(x: float) -> String: return Codex.n(x)
static func _f(x: float) -> String: return Codex.num(snappedf(x, 0.01))
static func _s(r: Array) -> String: return BossBook.span(r)
static func _m(r: Array) -> String: return BossBook.metres(r)
static func _p(x: float) -> String: return BossBook.pct(x)

# ---------------- stage 1: the men ----------------
## how one of the men's bosses comes to know of you
static func _notices() -> Array:
	var N := Enemies.NOTICE
	return ["나를 알아챌 때", "%s m 안에서 나를 보거나, %s m 안이면 벽 너머라도 알아챕니다. 총에 맞으면 곧바로 알아채고, 그때 둘레 %s m 안의 부하도 함께 옵니다." % [_f(N.sees), _f(N.boss), _f(N.hit)]]
static func _loses(range_: float) -> Array:
	var N := Enemies.NOTICE
	return ["나를 놓칠 때", "%s초 동안 나를 보지 못하거나 %s m보다 멀어지면 쏘기를 멈추고 찾아옵니다." % [_f(N.lost), _f(range_ + float(N.past))]]

static func _thug() -> Dictionary:
	var B: Dictionary = Game.BOSS[1]; var K: Dictionary = Enemies.KITS.pistol; var G: Array = Enemies.BURST.pistol; var U := Enemies.BOSS_GUN; var shot := float(G[3]) * float(B.dmgMul)
	return {"name": B.name, "boss": 1, "st": ["1"], "hp": B.hp,
		"lead": "체력이 줄어도 싸우는 법은 바뀌지 않습니다. %s 거리를 지키며 권총을 네 발씩 이어서 쏩니다." % _m([K.near, K.far]),
		"blows": [
			["권총 연사", "%.1f~%.1f초마다 %d발" % [float(G[4]) * U.again, float(G[5]) * U.again, U.shots], "%s m 안" % _f(float(K.range) + float(Enemies.NOTICE.past)), "내가 보일 때만", "한 발 " + _n(shot), "네 발에 %s" % _n(shot * U.shots), "벽 뒤로 숨거나 옆으로 계속 달리기"]],
		"notes": [
			["덜 맞으려면", "멀리 있을수록, 내가 빨리 움직일수록 총알이 빗나갑니다."],
			["거리", "%s m보다 가까우면 뒤로 물러서고 %s m보다 멀면 다가옵니다." % [_f(K.near), _f(K.far)]],
			_loses(K.range), _notices(),
			["약점", "머리입니다. 헤드샷으로 쓰러뜨리면 돈을 1.5배 받습니다."]]}

static func _helmet() -> Dictionary:
	var B: Dictionary = Game.BOSS[6]; var S := Enemies.SABER; var stop := 0.52 * float(B.scale) + Player.R + Enemies.KEEP_PAD   # (Enemies.stop_dist)
	return {"name": B.name, "boss": 1, "st": ["1-1"], "hp": B.hp,
		"lead": "체력이 줄어도 싸우는 법은 바뀌지 않습니다. 총 없이 %s m/s로 달려와 빨간 광선검으로 벱니다." % _f(Enemies.KITS.saber.run),
		"blows": [
			["광선검 베기", "%s초마다" % _f(S.every), "%.1f m 안" % (stop + float(S.reach)), "높이 차이 %s m 안" % _f(S.high), _n(float(S.dmg) * float(B.dmgMul)), "내가 헬멧을 쓰고 있으면 헬멧이 대신 부서짐", "붙기 전부터 계속 뒤로 걷기 · 예고가 %s초뿐이라 바싹 붙은 뒤에는 물러서도 맞음" % _f(S.tell)]],
		"notes": [
			["첫 헤드샷", "오토바이 헬멧이 막습니다. 헬멧만 벗겨지고 피해는 들어가지 않습니다. 그다음부터는 머리가 약점입니다."],
			["거리 지키기", "나는 5.4 m/s로 걷고 8.2 m/s로 달려서 두목보다 빠릅니다. 조준하면 느려지니, 뒤로 걸으며 쏘다가 멀어졌을 때 조준합니다."],
			["방탄조끼", "머리로 내리치는 칼이라 방탄조끼는 막아 주지 못합니다."],
			_notices(),
			["쓰러뜨리면", "1-1을 처음 깰 때 보물상자와 함께 그의 광선검을 얻습니다. 1-3의 결투에서 쓰는 칼입니다."]]}

static func _armed() -> Dictionary:
	var B: Dictionary = Game.BOSS[5]; var K: Dictionary = Enemies.KITS.lmg; var G: Array = Enemies.BURST.lmg; var U := Enemies.BOSS_GUN; var shot := float(G[3]) * float(B.dmgMul)
	return {"name": B.name, "boss": 1, "st": ["1-2"], "hp": B.hp,
		"lead": "체력이 줄어도 싸우는 법은 바뀌지 않습니다. %s 거리를 지키며 기관총을 거의 쉬지 않고 쏩니다." % _m([K.near, K.far]),
		"blows": [
			["기관총 연사", "%d~%d발씩, 사이는 %.1f초도 안 됨" % [G[0], G[1], ceilf((float(G[5]) * U.again - (int(G[0]) - 1) * float(G[2])) * 10.0) / 10.0], "%s m 안" % _f(float(K.range) + float(Enemies.NOTICE.past)), "내가 보일 때만", "한 발 " + _n(shot), "한 번에 %s~%s" % [_n(shot * int(G[0])), _n(shot * int(G[1]))], "벽 뒤에 숨었다가 잠깐씩 나와 쏘기"]],
		"notes": [
			["덜 맞으려면", "멀리 있을수록, 내가 빨리 움직일수록 총알이 빗나갑니다. 가까이서 마주 보고 서 있으면 가장 위험합니다."],
			["거리", "%s m보다 가까우면 뒤로 물러서고 %s m보다 멀면 다가옵니다." % [_f(K.near), _f(K.far)]],
			_loses(K.range), _notices(),
			["약점", "머리입니다. 헤드샷으로 쓰러뜨리면 돈을 1.5배 받습니다."]]}

static func _duelist() -> Dictionary:
	var B: Dictionary = Game.BOSS[24]; var M := Duel.MOVES; var T := Duel.TEMPER; var G := Duel.GUARD; var E := Duel.EASY_HIM; var N := Duel.NEARS; var C := Duel.CUTS
	var red := "빨간 신호 · 예고 %s초"
	return {"name": B.name, "boss": 1, "st": ["1-3"], "hp": B.hp, "lines": [1.0, Duel.HALF, 0.0], "phases": ["", ""],
		"lead": "체력이 %s가 되면 뒤로 뛰어 물러나 말을 겁니다. 그 뒤로는 더 빨라지고, 회전 베기를 더합니다." % _p(Duel.HALF),
		"turns": [
			["다음 공격까지", "", [[_s(T.cool[0]) + "초", "이지모드 %s초" % _s(E.cool)], [_s(T.cool[1]) + "초", ""]]],
			["공격 예고와 뒤의 빈틈", "", [[_p(T.quick[0]), ""], [_p(T.quick[1]), "그만큼 짧아짐"]]],
			["걷기", "%s m보다 멀면 %s m/s로 달림" % [_f(Duel.RUN.from), _f(Duel.RUN.speed)], [[_f(T.walk[0]) + " m/s", ""], [_f(T.walk[1]) + " m/s", ""]]],
			["마주 서는 거리", "", [[_f(T.stand[0]) + " m", ""], [_f(T.stand[1]) + " m", ""]]],
			["번갈아 베기", "", [["두 번", ""], ["세 번", ""]]],
			["회전 베기", "", [["안 함", ""], ["함", ""]]]],
		"blows": [
			["번갈아 베기", "노란 신호 · 예고 %s초" % _f(M.twin.tell), "%s m 안에서" % _f(N[0]), "칼은 %s m까지 닿음" % _f(M.twin.reach), "한 번에 " + _n(M.twin.dmg), "", "막기 · 닿기 직전에 막으면 받아침"],
			["함께 내려 베기", red % _f(M.cross.tell), "%s m 안에서" % _f(N[1]), "뛰어들어 %s m까지 닿음" % _f(M.cross.reach), _n(M.cross.dmg), "막아도 뚫림", "칼이 내려올 때 피하기"],
			["스쳐 가는 돌진", red % _f(M.rush.tell), _m([N[0], N[2]]), "더 멀리 있으면 %s초 뒤에" % _f(Duel.FAR.secs), _n(M.rush.dmg), "막아도 뚫림", "달려들 때 옆으로 피하기"],
			["회전 베기", "2단계부터 · " + red % _f(M.whirl.tell), "%s m 안에서" % _f(N[0]), "칼은 %s m까지 닿음" % _f(M.whirl.reach), "한 바퀴에 " + _n(M.whirl.dmg), "두 번까지 맞음 · 막아도 뚫림", "예고 동안 뒤로 물러서기"]],
		"notes": [
			["막기", "노란 공격을 막으면 피해가 %s로 줄고 막기가 %s 닳습니다(이지모드 %s). 막기 %s을 다 쓰거나 빨간 공격을 막으면 무너져서 %s초 동안 아무것도 하지 못합니다. %s초 쉬면 1초에 %s씩 다시 찹니다." % [_p(G.leak), _f(G.light), _f(float(G.light) * float(G.easy)), _f(G.full), _f(G.broken), _f(G.wait), _f(G.back)]],
			["받아치기", "노란 공격이 닿기 %s초 안에(이지모드 %s초) 막으면 두목이 %s초 동안 휘청거리고 막기가 %s 찹니다. 그 전에 %s초는 막기를 떼고 있어야 합니다." % [_f(Duel.PARRY), _f(Duel.PARRY_EASY), _f(Duel.REEL), _f(G.won), _f(Duel.PARRY_GAP)]],
			["피하기", "처음 %s초 동안은 아무것도 맞지 않습니다. %s초 뒤에 다시 피할 수 있습니다." % [_f(Duel.STEP.safe), _f(Duel.STEP.wait)]],
			["내 베기", "%s m까지 닿고, 이어서 베면 %s · %s · %s입니다." % [_f(Duel.REACH), _f(C[0].dmg), _f(C[1].dmg), _f(C[2].dmg)]],
			["막힌 베기", "두목은 걸어 다니는 동안 내 베기를 두 칼로 막습니다. 막히면 피해가 0이고, 내 칼이 튕겨 나서 %s초 동안(이지모드 %s초) 베기도 막기도 피하기도 하지 못합니다. 두목의 다음 공격은 그 시간이 끝날 때쯤 시작됩니다. %s m보다 멀리서 휘두르기 시작해 뛰어들며 벤 칼은 막지 못합니다." % [_f(Duel.BOUNCE), _f(Duel.BOUNCE_EASY), _f(Duel.REACH + float(Duel.WARD.near))]],
			["빈틈", "공격이 끝난 뒤에는 막지 못합니다. 번갈아 베기 뒤 %s초, 내려 베기 뒤 %s초, 돌진 뒤 %s초, 회전 베기 뒤 %s초입니다. 빨간 공격 뒤와 받아쳤을 때는 내 베기가 %s배로 들어갑니다." % [_f(M.twin.rest), _f(M.cross.rest), _f(M.rush.rest), _f(M.whirl.rest), _f(Duel.DEEP)]],
			["공격을 고르는 법", "처음 두 번은 언제나 번갈아 베기이고, 같은 공격을 세 번 이어서 하지는 않습니다. 내 베기를 %d번(이지모드 %d번) 막을 때마다 더 빠른 번갈아 베기로 되받습니다." % [Duel.TIRED_OF.cuts, Duel.TIRED_OF.easy]],
			["이지모드", "받는 피해가 %s로 줄고, 내 베기가 %s배로 들어갑니다. 예고는 %s배, 빈틈은 %s배로 길어집니다. 두목이 막지 못할 때만 저절로 벱니다." % [_p(Duel.EASY.hurt), _f(Duel.EASY.cut), _f(E.tell), _f(E.rest)]]]}

# ---------------- stage 2: the dead ----------------
static func _zombie() -> Dictionary:
	var B: Dictionary = Game.BOSS[2]; var Z := Enemies.BIG_ZOMBIE; var N := Enemies.NOTICE
	return {"name": B.name, "boss": 1, "st": ["2"], "hp": B.hp, "lines": [1.0, Z.rage, 0.0], "phases": ["", "폭주"],
		"lead": "체력이 %s가 되면 몸이 빨갛게 변하며 폭주하고, 돌진하기 시작합니다. 쓰러졌다 다시 일어나도 폭주는 풀리지 않습니다." % _p(Z.rage),
		"turns": [
			["걷기", "", [[_f(Z.walk) + " m/s", ""], ["%.1f m/s" % (float(Z.walk) * float(Z.fast)), "%s배" % _f(Z.fast)]]],
			["돌진", "", [["안 함", ""], [_s(Z.every) + "초마다", "첫 돌진은 %s초 뒤" % _f(Z.first)]]]],
		"blows": [
			["물기", "%s초마다" % _f(Enemies.BITE.every), "팔이 닿는 거리", "", "감염", "5초 안에 해독약을 쓰지 않으면 끝", "팔을 뻗는 %s초 사이에 물러서기" % _f(Enemies.BITE.lunge)],
			["돌진", "2단계부터", _m(Z.from), "내가 보일 때만", "2초 기절", "크게 밀려남", "몸을 일으키는 %s초 사이에 옆으로 피하기 · %s m/s로 %d m까지 달려옴" % [_f(Z.rear), _f(Z.charge), roundi(float(Z.charge) * float(Z.t))]]],
		"notes": [
			["쓰러뜨려도", "%s초 안에 한 번 더 쏘지 않으면 체력이 가득 찬 채로 다시 일어납니다. 헤드샷으로 쓰러뜨리면 바로 끝입니다." % _f(Enemies.REVIVE)],
			["기절했을 때", "스테이지 2에서는 내 체력이 닳지 않습니다. 돌진이 위험한 것은 기절해 있는 2초 동안 물리기 때문입니다. 둘레의 좀비부터 치워 두세요."],
			["물린 채로 또 물리면", "해독약을 쓸 시간이 물릴 때마다 1초씩 줄어듭니다."],
			["나를 알아챌 때", "%s m 안에서 나를 보거나, %s m 안이면 벽 너머라도 알아챕니다. 총에 맞아도 알아챕니다." % [_f(N.zombie_sees), _f(N.boss)]],
			["약점", "머리입니다."]]}

static func _colossus() -> Dictionary:
	var C := Colossus; var n := func(x: float) -> String: return Codex.n(x)
	var three := func(f: Callable) -> Array: return range(3).map(f)
	var fists := [_m(C.FROM.slam), "건물 안에 있으면 %s m까지" % Codex.num(C.INDOORS)]
	return {"name": C.NAME, "boss": 1, "st": ["2-2"], "hp": C.HP, "lines": C.LINES, "phases": ["", "굶주림", "광란"],
		"lead": "체력이 %s와 %s로 떨어질 때마다 한 단계씩 사나워집니다. 먹어서 회복해도 앞 단계로 돌아가지는 않습니다." % [_p(C.LINES[1]), _p(C.LINES[2])],
		"turns": [
			["걷기", "", three.call(func(i: int) -> Array: return ["%.1f m/s" % C.PACE[i], "멀면 %.1f · 아주 멀면 %.1f" % [C.PACE[i] * C.JOG, C.PACE[i] * C.JOG * C.HURRY]])],
			["때리는 빠르기", "", three.call(func(i: int) -> Array: return [Codex.num(C.FAST[i]) + "배", ""])],
			["공격 뒤 쉬는 시간", "", three.call(func(i: int) -> Array: return [_s(C.REST[i]) + "초", "나를 맞힌 뒤 +%s초" % Codex.num(C.BREATH[i])])],
			["차·콘크리트 던지기", "", three.call(func(i: int) -> Array: return [_s(C.THROW_EVERY[i]) + "초마다", "%s는 곧바로 돌진" % _p(C.RUSH[i])])],
			["제 몸의 좀비 셋 던지기", "", three.call(func(i: int) -> Array: return ["안 함", ""] if i < C.TEAR_FROM else [_s(C.TEAR_EVERY[i]) + "초마다", "%s는 곧바로 돌진" % _p(C.RUSH[i])])],
			["돌진", "", three.call(func(i: int) -> Array: return [_s(C.CHARGE_EVERY[i]) + "초마다", "%.1f m/s" % C.CHARGE_V[i]])],
			["둘째 주먹", "첫 주먹이 빗나가면", three.call(func(i: int) -> Array: return [_p(C.AGAIN) if i == 0 else "항상", ""])],
			["울부짖기", "", three.call(func(i: int) -> Array: return [Codex.num(C.ROAR_EVERY[i]) + "초마다", "좀비 %d마리를 부름" % C.CALLED[i]])],
			["좀비 먹기", "", three.call(func(i: int) -> Array: return [Codex.num(C.EAT_EVERY[i]) + "초마다", "체력 %s 아래" % _p(C.LINES[i] * C.EAT_UNDER)])],
			["먹어서 회복하는 한도", "", three.call(func(i: int) -> Array: return ["체력 %s까지" % _p(C.LINES[i]), ""])],
			["둘레의 좀비", "", three.call(func(i: int) -> Array: return ["%d마리" % C.FLOCK[i], ""])],
			["나를 쫓는 좀비", "", three.call(func(i: int) -> Array: return ["%d마리까지" % C.HUNTERS[i], _s(C.HUNT_EVERY[i]) + "초에 하나씩"])]],
		"blows": [
			["두 주먹 내리치기", "", fists[0], fists[1], n.call(C.SLAM[0]), "땅의 물결 %s · %s m까지" % [n.call(C.WAVE.slam[1]), Codex.num(C.WAVE.slam[0])], "주먹이 올라가면 달아나고, 물결은 뛰어넘기"],
			["주먹", "", fists[0], fists[1], n.call(C.PUNCH[0]), "", "옆으로 피하기"],
			["밟기", "%s초마다" % Codex.num(C.STOMP_EVERY), "%s m 안" % Codex.num(C.FROM.stomp[1]), "", n.call(C.STOMP[0]), "땅의 물결 %s · %s m까지" % [n.call(C.WAVE.stomp[1]), Codex.num(C.WAVE.stomp[0])], "발밑에서 벗어나고, 물결은 뛰어넘기"],
			["팔 휘두르기", "", _m(C.FROM.sweep), "", n.call(C.SWEEP), "", "팔이 닿지 않게 물러서거나 발밑으로 들어가기"],
			["차·콘크리트 던지기", "", _m(C.FROM.throw), "", n.call(C.CAR[0]), "%s m 안에 떨어지면 최대 %s" % [Codex.num(C.CAR[2]), n.call(C.NEAR_CAR)], "붉은 원 밖으로 · 원이 멈추고 %s초 뒤에 떨어짐" % _s([C.AIR[0] + C.LATE, C.AIR[1] + C.LATE])],
			["제 몸의 좀비 셋 던지기", "%d단계부터" % (C.TEAR_FROM + 1), _m(C.FROM.tear), "", "하나에 " + n.call(C.TORN), "", "옆으로 피하기 · 떨어진 좀비는 일어나 쫓아옴"],
			["돌진", "", _m(C.FROM.charge), "", n.call(C.CHARGE), "", "옆으로 피하기 · 벽에 부딪히면 비틀거림"],
			["울부짖기", "", "%s m까지" % Codex.num(C.ROAR_R), "", "1초에 최대 " + n.call(C.ROAR_DPS), "걸음이 %s로 느려짐" % _p(C.ROAR_SLOW), "벽이나 차 바로 뒤에 숨기"]],
		"notes": [
			["단계가 바뀔 때", "체력이 %s와 %s가 되는 순간 곧바로 울부짖습니다. 그때 모든 총의 예비탄이 %d분의 1 찹니다." % [_p(C.LINES[1]), _p(C.LINES[2]), roundi(1.0 / C.SUPPLY)]],
			["울부짖은 뒤", "내가 %s에 있고 길이 트여 있으면 언제나 돌진합니다." % _m(C.RUSH_FROM)],
			["먹을 때", "한 번에 %d마리까지 먹습니다. 산 좀비 하나에 체력 %s(죽은 좀비는 %s)과 잃은 머리 %d개를 되찾습니다. 먹는 동안 손이나 입에 %s을 맞히면 떨어뜨립니다." % [C.HANDFUL, n.call(C.SWALLOW[0] * C.HP), n.call(C.SWALLOW[1] * C.HP), C.REGROW, n.call(C.CHOKE)]],
			["몸의 머리 %d개" % ColossusArt.HEADS, "터뜨릴수록 울부짖기가 약해집니다. 다 터뜨리면 피해가 %s로 줄어듭니다." % _p(C.ROAR_LEAST)],
			["붉은 상처와 입", "피해 %s을 모으면 %d초쯤 무릎을 꿇습니다. 모은 피해는 1초에 %s씩 줄어들고, 꿇을 때마다 필요한 피해가 %s씩 늘어납니다." % [n.call(C.POISE), roundi(ColossusRig.LONG.stagger), n.call(C.POISE_OFF), _p(C.POISE_UP)]],
			["건물 안에 숨을 때", "거인은 들어오지 못하지만, 밖에서 주먹으로 천장을 뚫고 내리칩니다. 오래 숨어 있을 수는 없습니다."],
			["자고 있을 때", "%s m 안으로 다가가거나, 쏘거나, %s초가 지나면 일어납니다. 일어나는 동안에는 피해를 %s만 받습니다." % [Codex.num(C.WAKE[0]), Codex.num(C.WAKE[1]), _p(C.RISING)]]]}

# ---------------- stage 3: the laboratory's ----------------
static func _gorilla() -> Dictionary:
	var B: Dictionary = Game.BOSS[3]; var K: Dictionary = Animals.KONG.boss; var M: Dictionary = Animals.KONG.minion; var J := Animals.LEAP; var C := Animals.CALL; var F := Animals.CHARGE_FROM
	var fists := float(Animals.FEET.gorilla[3]) * float(B.scale) + Player.R + Enemies.KEEP_PAD + float(K.reach); var opens := int(Lab.FIRST + Lab.STEP * 9.0)
	return {"name": B.name, "boss": 1, "st": ["3", "3-2"], "hp": B.hp,
		"lead": "체력이 줄어도 때리는 법은 바뀌지 않습니다. 다만 체력이 %s 아래로 내려가거나 싸운 지 %s초가 지나면 졸개를 부르기 시작합니다." % [_p(C.under), _f(C.after)],
		"blows": [
			["번갈아 훅", "2~4번 이어서 · %s초에 하나" % _f(K.swing), "%.1f m 안" % fists, "", _n(K.punch), "내가 헬멧을 쓰고 있으면 헬멧이 대신 부서짐", "다가오기 전에 달려서 멀어지기 · 붙은 뒤에는 달아나도 두 대쯤 맞음"],
			["돌진", "%s초마다" % _s(K.chargeCd), _m(F), "내가 보일 때만", _n(K.chargeDmg), "%s초 기절" % _f(K.stun), "15 m 넘게 떨어져서 옆으로 달리기 · %s m/s라 더 가까우면 피할 수 없으니 벽 뒤로" % _f(K.charge)],
			["뛰어 내려찍기", "%s초마다 · 처음은 %s초 뒤" % [_s(J.every), _s(J.first)], _m(J.from), "내가 보일 때만", "즉사", "%s m 안 · %.1f m까지는 튕겨 나감" % [_f(Animals.SLAM_R), Animals.SLAM_R * float(J.throws)], "빨간 원이 뜨면 %s초 안에 원 밖으로" % _f(float(J.gather) + float(J.air))],
			["가슴 치기", "%s초마다 · 모두 %d번까지" % [_s(C.every), Animals.SUMMON_MAX], "어디서든", "", "졸개 7마리", "천장에서 떨어짐", "졸개가 %d마리 아래로 줄어야 또 부름" % Animals.MINIONS_AT]],
		"notes": [
			["빨간 원", "뛰기 직전에 내가 서 있던 자리입니다. 뛰어오른 뒤에는 따라오지 않으니 그 자리를 벗어나면 됩니다. 떨어진 뒤 %s초 동안은 움직이지 못합니다." % _f(J.down)],
			["졸개", "체력 %s입니다. 주먹 %s, 돌진 %s에 %s초 기절이고, 맞으면 출혈까지 생깁니다. 보스에게 맞을 때는 출혈이 없습니다." % [_n(float(B.hp) * float(C.part)), _n(M.punch), _n(M.chargeDmg), _f(M.stun)]],
			["동물을 타고 있을 때", "주먹과 돌진은 타고 있는 동물이 대신 맞습니다. 뛰어 내려찍기는 타고 있어도 즉사합니다."],
			["돌진이 벽에 막히면", "0.45초 동안 비틀거립니다. 나무 상자는 부수고 지나가니 그 뒤에 숨을 수 없습니다."],
			["우리에 있을 때", "방탄유리라 아무것도 통하지 않습니다. 스테이지 3에서는 시작하고 %d분 %d초에, 3-2에서는 아홉째 우리를 비우면 나옵니다." % [opens / 60, opens % 60]]]}

# ---------------- stage 4: aboard the ship ----------------
static func _queen() -> Dictionary:
	var Q := Bees.QUEEN; var T: Dictionary = Robots.ROBOTS.gdrone; var D: Dictionary = Robots.ROBOTS.mbee; var away := "꿀을 마시고 %s초 동안 %s m/s"; var less := func(by: float) -> Array: return [float(Q.gap[0]) - by, float(Q.gap[1]) - by]   # (the clock to her next way runs on while she aims, and while she drinks)
	return {"name": T.name, "boss": 2, "st": ["4-2"], "hp": T.hp, "lines": [1.0, Q.honey_below, 0.0], "phases": ["", ""],
		"lead": "창 돌진과 벌집 열기를 번갈아 합니다. 체력이 %s 아래로 내려가면 그 사이에 꿀을 마셔 체력을 되찾습니다." % _p(Q.honey_below),
		"turns": [
			["꿀 마시기", "", [["안 함", ""], ["%s초마다" % _f(Q.honey_cd), "체력을 %s 되찾음" % _p(float(Q.heal) * float(Q.heal_t))]]],
			["나는 빠르기", "", [[_f(T.speed) + " m/s", ""], [_f(T.speed) + " m/s", away % [_f(Q.buff_t), "%.1f" % (float(T.speed) * float(Q.buff))]]]],
			["창 돌진 빠르기", "", [[_f(Q.dash_speed) + " m/s", ""], [_f(Q.dash_speed) + " m/s", away % [_f(Q.buff_t), _f(float(Q.dash_speed) * float(Q.buff))]]]]],
		"blows": [
			["창 돌진", "벌집 열기와 번갈아", "4 m보다 멀 때", "내가 보일 때만", _n(Q.dash_dmg), "크게 밀려남", "%s초 겨눈 뒤 %s초 동안 몸을 떨면 옆으로 피하기" % [_f(Q.gather), _f(Q.wind)]],
			["벌집 열기", "창 돌진과 번갈아", "어디서든", "", "수컷벌 드론 %d마리" % Q.call_n, "하나에 체력 %s · 화살 %s" % [_n(D.hp), _n(Bees.ARROW.dmg)], "멈춰 있는 %s초 동안 여왕벌을 쏘기" % _f(Q.call_t)],
			["꿀 마시기", "체력 %s 아래" % _p(Q.honey_below), "어디서든", "", "체력 %s 회복" % _p(float(Q.heal) * float(Q.heal_t)), "1초에 %s씩 %s초 동안" % [_p(Q.heal), _f(Q.heal_t)], "멈춰 있는 %s초 동안 회복하는 것보다 많이 맞히기" % _f(Q.drink)]],
		"notes": [
			["공격 사이", "나를 돌며 날다가, 벌집을 연 뒤에는 %s초, 돌진한 뒤에는 %s초, 꿀을 마신 뒤에는 %s초 만에 다음 공격을 합니다. %s 거리를 지키고, 내가 선 바닥에서 3 m쯤 위에 떠 있습니다." % [_s(Q.gap), _s(less.call(Q.gather)), _s(less.call(float(Q.drink) - float(Q.sup))), _m(Q.keep)]],
			["돌진할 차례에 숨으면", "내가 보이지 않으면 그 차례를 거르고 다시 %s초를 기다립니다." % _s(Q.gap)],
			["돌진이 끝나면", "%s초 동안 그 자리에 멈춥니다. 몸을 떨기 시작한 뒤에는 겨눈 곳을 바꾸지 못합니다." % _f(Q.rest_t)],
			["벌이 많을 때", "수컷벌 드론이 %d마리를 넘으면 벌집을 열지 않고 창으로만 돌진합니다." % (int(Q.cap) - int(Q.call_n))],
			["처음 나를 보면", "경보를 울려 %s m 안의 로봇을 모두 깨웁니다." % _f(Q.alarm)],
			["호위", "드론 A %d대가 둘레를 맴돌고 수컷벌 드론 5마리가 문 앞을 지킵니다. 여왕벌이 쓰러지면 모두 함께 떨어집니다." % Ship.ESCORT_N]]}

static func _mite() -> Dictionary:
	var B: Dictionary = Game.BOSS[15]; var M := Mite; var L := Mite.LASER; var S := Mite.SPIKE; var P := Mite.STOMP; var Y := Mite.BABIES; var F := Mite.FLY; var T := Mite.STAR; var W := Mite.SPRAY; var see := "내가 보일 때만"
	return {"name": B.name, "boss": 1, "st": ["4-3"], "hp": B.hp, "lines": [1.0, M.SPLIT, 0.0], "phases": ["거대 로봇", "비행접시"], "word": "페이즈",
		"lead": "체력이 %s가 되면 중력 유지 장치를 부수고 비행접시로 갈아탑니다. 그때부터 메인홀은 무중력입니다." % _p(M.SPLIT),
		"blows": [
			[0, "중력 유지 장치 둘레를 %s m/s로 돎 · %s초마다 공격하고, 체력이 줄수록 %s배까지 잦아짐" % [_s(M.WALK), _s(M.CD), _f(M.HASTE)]],
			["새끼 응애", "%d~%d마리씩 · 모두 %d마리까지" % [Y.n[0], Y.n[1], Y.max], "어디서든", "%s m/s로 쫓아옴" % _f(Y.speed), _n(Y.bite), "물기 · %s초마다" % _f(Y.every), "계단을 올라오기 전에 쏘기"],
			["등 가시 미사일", "%d~%d발 · 예고 %s초" % [S.n[0], S.n[1], _f(S.windup)], "어디서든", see, "하나에 " + _n(S.dmg), "%s m까지 · 멀수록 줄어 %s" % [_f(S.blast), _n(float(S.dmg) * 0.4)], "벽이나 화물 뒤로 숨기 · 쏘아서 떨어뜨리기"],
			["다리 내려찍기", "%s초, %s초, %s초에 하나씩" % [_f(P.hits[0]), _f(P.hits[1]), _f(P.hits[2])], "홀 전체", "충격파 %s m/s" % _f(P.speed), "%s · %s · %s" % [_n(P.dmg[0]), _n(P.dmg[1]), _n(P.dmg[2])], "튕겨 오름", "충격파가 발밑에 닿기 바로 전에 점프"],
			[1, "%s m/s까지 날며 %s 거리를 지킴 · %s초마다 공격" % [_f(F.top), _m([F.near, F.far]), _s(F.cd)]],
			["레이저 라이플", "첫 공격은 언제나 이것", "어디서든", see, "한 발 " + _n(L.dmg), "%d발씩 %d번 · 모두 %s" % [L.shots, L.bursts, _n(float(L.dmg) * int(L.shots) * int(L.bursts))], "초록 빛이 붙으면 %s초 안에 숨거나 옆으로 계속 움직이기" % _f(L.aim)],
			["큰 나선 별 탄막", "%s초 간격으로 %d번" % [_f(T.gap), T.waves], "어디서든", see, "별 하나에 " + _n(T.dmg), "한 번에 별 %d개 · %s m/s" % [int(M.SPIRAL.arms) * int(M.SPIRAL.per), _f(T.speed)], "멀리 떨어져 세 팔 사이의 틈으로 빠져나가거나 화물 뒤로 숨기"],
			["도는 별 소용돌이", "%s초 동안 %d줄기" % [_f(W.t), W.arms], "어디서든", see, "별 하나에 " + _n(T.dmg), "%s m/s" % _f(float(T.speed) * float(W.slow)), "멈춰 있기 · 줄기가 나를 둘러싸고 돌 뿐이라 8 m 안으로 다가가지 않으면 맞지 않음"],
			["돌진", "예고 0.8초", "어디서든", see, _n(F.bump), "크게 밀려남", "예고 때부터 한쪽으로 계속 날기 · %s m/s로 %s초 동안 곧게 날아옴" % [_f(F.dash), _f(F.dash_t)]]],
		"notes": [
			["체력이 %s가 되면" % _p(M.SPLIT), "%.1f초 동안 아무것도 통하지 않습니다. 두 앞다리로 중력 유지 장치를 내리쳐 함께 터지고, 새끼 응애도 모두 부서집니다." % (float(M.SMASH.hit) + 1.25 + float(F.rise))],
			["약점", "거대 로봇은 눈, 비행접시는 유리 돔 속의 응애입니다."],
			["공격을 고르는 법", "아무 순서로나 하지만 같은 공격을 두 번 이어서 하지는 않습니다. 비행접시는 내가 보이지 않으면 공격하지 않습니다."],
			["등 가시", "솟았다가 %s초까지 나를 쫓아옵니다. 쏘거나 폭발에 휘말리게 하면 그 자리에서 부서지고, 등에는 %s초 뒤에 다시 자랍니다." % [_f(S.life), _f(S.regrow)]],
			["별", "벽과 화물에 닿으면 터집니다. 무언가를 사이에 두면 맞지 않습니다."],
			["체력이 다하면", "맨몸으로 나와 살려 달라고 빕니다. 살려 줄지 처치할지 묻습니다."]]}   # (what each of them brings is not told before: the owner's, 1.41.0)

# ---------------- stage 5: the toys ----------------
static func _cooker() -> Dictionary:
	var C := KkCooker; var T: Dictionary = ToyFoes.TOYS.cooker; var H := C.HURRY; var rice: Dictionary = KitchenShots.KINDS.rice; var shot := int(Weapons.LIST.shotgun.pellets)   # (the drops of one shot of the water gun)
	var drops := C.NEED.map(func(q: int) -> String: return "%d개" % q)
	return {"name": T.name, "boss": 2, "st": ["5-1"], "hp": T.hp, "lines": [1.0, C.ANGRY, 0.0], "phases": ["", ""],
		"lead": "뚜껑이 닫혀 있으면 피해가 %s만 들어갑니다. 배의 압력계가 절반을 넘었을 때 물총으로 식혀 뚜껑을 여세요. 체력이 %s 아래로 내려가면 더 빨라집니다." % [_p(C.SHUT), _p(C.ANGRY)],
		"turns": [
			["걷기", "", [[_f(T.speed) + " m/s", ""], ["%.1f m/s" % (float(T.speed) / H), ""]]],
			["공격 뒤 쉬는 시간", "", [[_p(1.0), ""], [_p(H), ""]]],
			["공격 예고 시간", "주걱, 입김, 주먹밥", [[_p(1.0), ""], [_p(lerpf(H, 1.0, 0.5)), ""]]],
			["주먹밥", "한 번에", [["%d개" % C.RICE.n, ""], ["%d개" % C.RICE.more, ""]]],
			["저절로 차는 압력", "", [["1초에 " + _p(C.CREEP), ""], ["1초에 " + _p(C.CREEP / H), ""]]]],
		"blows": [
			["주걱 휘두르기", "예고 %s초" % _f(C.SMACK.wind), "%s m 안" % _f(C.SMACK.far), "", _n(C.SMACK.dmg), "크게 밀려남", "뒤로 달려서 물러서기"],
			["뜨거운 입김", "예고 %s초" % _f(C.BREATH.wind), "%s m 안" % _f(C.BREATH.far), "", "%s초마다 %s" % [_f(C.BREATH.every), _n(C.BREATH.dmg)], "%s초 동안" % _f(C.BREATH.secs), "숨을 들이쉴 때 뒤로 물러서기 · 옆으로 돌면 따라 돎"],
			["뛰어 찍기", "예고 %s초" % _f(float(C.STOMP.wind) + float(C.STOMP.air)), "%s m 안" % _f(C.STOMP.far), "", _n(C.STOMP.dmg), "떨어진 자리에서 %s m까지" % _f(C.STOMP.r), "원 밖으로 나가기 · 떨어지기 바로 전에 점프해도 됨"],
			["주먹밥 던지기", "예고 %s초" % _f(C.RICE.wind), "%s m 안" % _f(C.RICE.far), "길이 트였을 때만", "하나에 " + _n(float(rice.dmg) + float(C.RICE.near)), "맞지 않아도 %s m 안이면 %s" % [_f(C.RICE.r), _n(C.RICE.near)], "옆으로 계속 달리거나 무언가 뒤로 숨기"],
			["김 폭발", "압력이 가득 차면", "%s m 안" % _f(C.BLOW.r), "", _n(C.BLOW.dmg), "크게 밀려남", "예고 %s초 동안 무언가 뒤로 숨기" % _f(C.BLOW.wind)]],
		"notes": [
			["압력", "뚜껑이 닫힌 채로 맞을수록 찹니다. 불로 때리면 1.5배로 찹니다. 가득 차면 김을 뿜고 10%로 돌아갑니다."],
			["뚜껑을 여는 법", "압력이 절반을 넘어 추가 딸랑거릴 때 물총을 맞힙니다. 물방울이 처음에는 %s, 다음에는 %s, 그 뒤로는 %s가 필요합니다(물총 한 발은 %d개). 절반이 안 되면 물을 맞혀도 조금 식을 뿐입니다." % [drops[0], drops[1], drops[2], shot]],
			["뚜껑이 열리면", "%s초 동안 아무것도 하지 못합니다. 속을 맞히면 피해가 2배로 들어갑니다." % _f(C.OPEN)],
			["자리", "아일랜드 식탁에서 내려오지 않습니다. 내가 식탁에서 내려가 있으면 주먹밥만 던집니다."],
			["깨어날 때", "아일랜드 식탁에서 자고 있습니다. %s m 안에서 나를 보거나, 맞거나, 장난감 %d개가 쓰러지면 일어납니다." % [_f(C.WAKE_R), C.WAKE_KILLS]]]}

static func _matryoshka() -> Dictionary:
	var K := KsMatryoshka; var T: Dictionary = ToyFoes.TOYS.matryoshka; var bar := WaltzClock.BAR; var beat := WaltzClock.BEAT; var all := float(T.hp)
	var tall := func(i: int) -> String: return "키 %s m · 껍데기 체력 %s" % [_f(K.SIZE[i]), _n(K.SHELLS[i])]
	var lines := [1.0]; for v: float in K.FLOOR: lines.push_back(v / all)
	return {"name": T.name, "boss": 2, "st": ["5-3"], "hp": T.hp, "lines": lines, "phases": ["빨간 인형", "노란 인형", "초록 인형", "보라 인형", "금빛 아기"], "word": "", "each": "인형",
		"lead": "껍데기가 다섯입니다. 하나를 깨뜨릴 때마다 더 작은 인형이 나오고 싸우는 법이 완전히 바뀝니다. 왈츠의 박자에 맞춰 움직이며, 한 마디는 %s초입니다." % _f(bar),
		"blows": [
			[0, tall.call(0)],
			["내려찍기", "%s초마다" % _f(2.0 * bar), "어디서든", "%s m씩 뛰어 다가옴" % _f(K.SLAM.hop), _n(K.SLAM.dmg), "충격파가 %s m까지 퍼짐" % _f(K.SLAM.r), "금빛 원 밖으로 나가거나 충격파가 올 때 점프"],
			["구르기", "%s초에 한 번까지" % _f(K.ROLL.gap * bar), _m([K.ROLL.near, roundf(float(K.ROLL.speed) * float(K.ROLL.bars) * bar + 0.345 * float(K.SIZE[0]))]), "길이 트였을 때만", _n(K.ROLL.dmg), "크게 밀려남", "옆으로 피하기 · %s m를 곧게 굴러옴" % _f(float(K.ROLL.speed) * float(K.ROLL.bars) * bar)],
			[1, tall.call(1)],
			["꽃 부메랑", "%s초마다 세 송이" % _f((K.FLOWERS.gap + 2) * bar), "%s m 안" % _f(K.FLOWERS.far), "내가 보일 때만", "하나에 " + _n(K.FLOWERS.dmg), "", "휘어 날아와 되돌아가니 지나간 뒤에도 조심하기"],
			[2, tall.call(2)],
			["회전", "%s초 돌고 %s초 어지러워함" % [_f(K.SPIN.bars * bar), _f(K.SPIN.rest * bar)], "어디서든", "%s m/s로 쫓아옴" % _f(K.SPIN.speed), _n(K.SPIN.dmg), "%s초마다 · 크게 밀려남" % _f(K.SPIN.gap), "도는 동안은 달아나고 어지러워할 때 쏘기"],
			[3, tall.call(3)],
			["야바위", "가짜 셋과 자리를 바꿈", "부딪힐 때만", "", _n(K.SHELL_GAME.dmg), "", "멈춰 선 %s초 동안 고양이를 안은 진짜를 쏘기" % _f(K.SHELL_GAME.still_bars * bar)],
			[4, tall.call(4)],
			["도망", "공격하지 않음", "%s m 안에 가면" % _f(K.FLEE.near), "", "없음", "", "커피 탁자 밑과 콘솔 밑을 오가니 길목에서 쏘기 · %s m/s로 달림" % _f(K.FLEE.speed)]],
		"notes": [
			["껍데기 사이", "껍데기가 갈라지고 다음 인형이 나오는 동안에는 피해를 받지 않습니다. 남는 피해가 다음 껍데기로 넘어가지도 않습니다."],
			["회전할 때", "도는 동안에는 총알이 튕겨 피해가 %s만 들어가고, 어지러워하는 동안에는 %s배로 들어갑니다." % [_p(K.SPIN.deflect), _f(K.SPIN.dizzy)]],
			["진짜를 찾는 법", "진짜만 고양이를 안고 자장가를 흥얼거립니다. 가짜는 한 번 맞으면 깨지고, 셋을 다 깨뜨리면 새로 셋이 나옵니다."],
			["깨진 껍데기", "방에 남아 숨을 곳이 됩니다."],
			["깨어날 때", "괘종시계 곁에서 자고 있습니다. 장난감 %d개가 쓰러지거나, 그녀가 %d번 맞거나, %s m 안에 들어가거나, 시작하고 %s분 뒤 일곱 시 종이 울리면 일어납니다." % [K.WAKE.kills, K.WAKE.hits, _f(K.WAKE.near), _f(ToyLiving.SEVEN_AT / 60.0)]]]}

# ---------------- stage 6: the peoples' ----------------
static func _archmage() -> Dictionary:
	var B: Dictionary = Game.BOSS[10]; var M := Folk.MAGE; var R := Folk.BEAM; var three := func(f: Callable) -> Array: return range(3).map(f)
	return {"name": B.name, "boss": 1, "st": ["6-1"], "hp": B.hp, "lines": M.lines, "phases": ["", "", "마지막 힘"],
		"lead": "다가오지 않고 탑 꼭대기의 혼천의 둘레를 순간 이동하며 마법을 씁니다. 체력이 %s와 %s로 떨어질 때마다 마법이 거세집니다." % [_p(M.lines[1]), _p(M.lines[2])],
		"turns": [
			["순간 이동", "", three.call(func(i: int) -> Array: return [_f(M.step[i]) + "초마다", ""])],
			["비전 볼트", "한 번에", three.call(func(i: int) -> Array: return ["%d갈래" % M.bolts[i], ""])],
			["룬", "", three.call(func(i: int) -> Array: return ["하나" if M.runes[i] == 1 else "둘", "" if M.runes[i] == 1 else "둘째는 내 앞 %s m" % _f(M.ahead)])],
			["혼천의의 광선", "", three.call(func(i: int) -> Array: return [["안 함", "한 줄", "두 줄"][M.arms[i]], ""])],
			["다음 마법까지", "", three.call(func(i: int) -> Array: return [_s([minf(M.after_fan[i], M.after_rune[i]), M.after_fan[i] if M.arms[i] == 0 else maxf(M.after_fan[i], M.after_beam)]) + "초", ""])],
			["바람검사", "", three.call(func(i: int) -> Array: return ["둘을 부름", "한 번만"] if i == 1 else ["부르지 않음", ""])]],
		"blows": [
			["비전 볼트", "%s초 간격으로 두 번" % _f(M.gap), "어디서든", "내가 보일 때", "하나에 " + _n(M.bolt), "", "기둥 뒤로 숨기 · 갈래가 촘촘해서 옆으로 움직이면 다음 갈래에 맞음"],
			["룬", "", "내 발밑", "반지름 %s m" % _f(M.rune_r), _n(M.rune), "", "바닥의 원 밖으로 · %s초 뒤에 터짐(둘째는 %s초)" % [_f(M.fuse[0]), _f(M.fuse[1])]],
			["혼천의의 광선", "2단계부터 · %s초 동안 돎" % _f(R["for"]), "혼천의에서 %s m" % _f(R.len), "", "%s초마다 %s" % [_f(R.every), _n(R.dmg)], "닿아 있는 동안", "바닥에서 %s m 높이로 도니 올 때마다 뛰어넘기" % _f(R.y)]],
		"notes": [
			["마법을 고르는 법", "할 수 있는 마법 가운데 아무거나 고릅니다. 광선이 도는 동안에도 볼트와 룬을 씁니다."],
			["내가 숨어 있어도", "%s m 안이고 높이가 비슷하면 보이지 않아도 마법을 씁니다. 룬은 벽 뒤에도 생깁니다." % _f(M.near[0])],
			["단계가 바뀔 때", "%s초 동안 마법을 멈춥니다. 2단계가 될 때 부르는 바람검사 둘은 돈과 처치 수에 들지 않습니다." % _f(M.pause)],
			["쓰러뜨리면", "남은 엘프가 있어도 스테이지를 깹니다."]]}

## 6-A's lords by its three difficulties
static func _harder() -> Array:
	var N: Dictionary = RaidLoot.DIFF.nightmare; var A: Dictionary = RaidLoot.DIFF.abyss
	return ["난이도", "%s은 체력 %s배, 피해 %s배, 빠르기 %s배입니다. %s은 체력 %s배, 피해 %s배, 빠르기 %s배입니다." % [N.name, _f(N.hp), _f(N.dmg), _f(N.speed), A.name, _f(A.hp), _f(A.dmg), _f(A.speed)]]

static func _karnok() -> Dictionary:
	var K := Fiends.KARNOK; var T: Dictionary = Fiends.KINDS.karnok
	return {"name": T.name, "boss": 2, "st": ["6-A"], "hp": "%s + 흑요석 보호막 %s" % [_n(T.hp), _n(T.shield)], "lines": [1.0, K.phase2, 0.0], "phases": ["상층 난간", "나선 계단"], "word": "페이즈",
		"lead": "체력이 %s가 될 때까지는 난간 위에서 계단을 폭격하고, 그 뒤에는 계단으로 뛰어내려 직접 쫓아옵니다." % _p(K.phase2),
		"blows": [
			[0, "난간에서 움직이지 않음 · 결계 수정이 보호막을 채움"],
			["유황 사슬 투창", "%s초마다" % _f(K.jav_cd), "%s m 안" % _f(K.sees), "보일 때만", _n(K.jav), "뒤로 밀려남", "옆으로 피하기 · 룬 단검으로 튕겨 내기"],
			["나선 화염 파동", "%s초마다" % _f(K.wave_cd), "계단 전체", "위에서 굴러 내려옴", _n(K.wave), "화상 1초에 %s · 3초" % _n(K.wave_burn), "파동이 올 때 점프하거나 벽의 석조 장식 위로"],
			[1, "%s m/s로 쫓아옴" % _f(T.speed)],
			["처형 도끼", "%s초마다" % _f(K.axe_cd), "%s m 안" % _f(K.axe_reach), "앞쪽만", _n(K.axe), "", "달려서 멀어지기 · 옆으로 돌면 따라 돎"],
			["사슬 회오리", "%s초마다" % _f(float(K.spin_cd) + float(K.spin_t)), "%s m 안" % _f(K.spin_r), "%s m/s로 쫓아옴" % _f(K.spin_speed), "%s초마다 %s" % [_f(K.spin_every), _n(K.spin_dmg)], "%s초 동안" % _f(K.spin_t), "%s m 밖으로 달아나기 · 시작한 뒤에 달리면 절반쯤 맞음" % _f(K.spin_r)],
			["갈고리 납치", "%s초마다" % _s([roundf(float(K.hook_cd) + float(K.hook_warn)), roundf(float(K.hook_cd) + float(K.hook_warn) + float(K.hook_wind))]), "%s m 안" % _f(K.hook_range), "보일 때만 · 예고 %s초" % _f(K.hook_warn), _n(K.hook_axe), "고정 피해 · 끌려가 묶이고 %s초 뒤" % _f(K.hook_wind), "그 안에 카르녹에게 피해 %s을 넣거나 폭탄을 %s m 안에 터뜨리기" % [_n(K.hook_cancel), _f(K.hook_bomb_r)]]],
		"notes": [
			["결계 수정 둘", "하나라도 남아 있으면 보호막이 1초에 %s씩 찹니다. 하나의 체력은 %s이고, 비전과 물리 공격으로만 깨집니다." % [_n(K.anchor_regen), _n(K.anchor_hp)]],
			["투창을 튕겨 내면", "카르녹이 고정 피해 %s을 받고 보호막 %s을 잃습니다." % [_n(K.jav_back), _n(K.jav_cut)]],
			["체력이 %s가 되면" % _p(K.phase2), "%s초 동안 포효한 뒤 계단 한가운데로 뛰어내립니다. 그동안 아무것도 통하지 않고, 결계 수정은 사라집니다." % _f(K.roar)],
			["처형을 끊으면", "%s초 동안 비틀거리며 피해를 %s배로 받습니다." % [_f(K.stagger), _f(K.hurt_more)]],
			["등 뒤", "2페이즈에는 뒤에서 때리면 피해가 %s배로 들어갑니다." % _f(K.behind)],
			_harder()]}

static func _baal() -> Dictionary:
	var B := Fiends.BAAL; var T: Dictionary = Fiends.KINDS.baal; var W := DemonRoad
	return {"name": T.name, "boss": 1, "st": ["6-A"], "hp": "%s + 화염 방어막 %s" % [_n(T.hp), _n(T.shield)], "lines": [1.0, B.phase2, B.phase3, 0.0], "phases": ["제단 위", "하늘", "임계 과열"], "word": "페이즈",
		"lead": "체력이 %s가 되면 하늘로 떠오르고, %s가 되면 내려찍으며 제단을 무너뜨립니다. %s가 되면 종말의 일식을 영창합니다." % [_p(B.phase2), _p(B.phase3), _p(B.eclipse_at)],
		"turns": [
			["자리", "", [["제단 가운데", "%s m/s로 걸음" % _f(T.speed)], ["%s m 위" % _f(B.hover), "가운데를 돌며 떠 있음"], ["제단 가운데", "%s m/s로 걸음" % _f(float(T.speed) * float(B.rage))]]],
			["화염 방어막", "", [[_n(T.shield), "%s초 안 맞으면 1초에 +%s" % [_f(B.barrier_wait), _f(B.barrier_regen)]], ["0부터", "영혼 흡수로만 참"], ["차지 않음", ""]]],
			["석주", "", [["여섯", ""], ["셋", ""], ["없음", ""]]],
			["제단의 반지름", "", [[_f(W.AR) + " m", ""], [_f(W.AR) + " m", ""], [_f(W.AR_SMALL) + " m", "가장자리가 무너짐"]]]],
		"blows": [
			[0, "제단 가운데에서 싸움"],
			["지옥불 부채꼴", "%s초마다 세 번" % _f(B.fan_cd), "앞 %s°" % _f(B.fan_arc), "한 번에 %d개" % B.fan_n, "하나에 " + _n(B.fan_dmg), "", "멀면 옆으로 달려 구체 사이로 · 8 m 안에서는 머리 위로 지나감"],
			["구속의 혈약 사슬", "%s초마다 · 처음은 %s초 뒤" % [_f(B.bind_cd), _f(B.bind_first)], "제단 전체", "파티의 두 명", "즉사", "%s초 안에 끊지 못하면 용암으로" % _f(B.bind_t), "사슬(체력 %s)을 함께 때려 끊기" % _n(B.bind_hp)],
			["유황 균열", "%s초마다" % _f(B.rift_cd), "바닥의 %s" % _p(B.rift_cover), "반지름 %s m씩" % _f(B.rift_r), _n(B.rift_dmg), "화상 1초에 %s · %s초" % [_f(B.rift_burn), _f(B.rift_burn_t)], "%s초 안에 붉은 금 밖으로" % _f(B.rift_warn)],
			["할퀴기", "%s초마다" % _f(B.claw_cd), "%s m 안" % _f(B.claw_reach), "앞쪽만", _n(B.claw_dmg), "", "예고 %s초 안에 물러서기" % _f(B.claw_wind)],
			[1, "%s m 위에 떠 있어 가까이서 때릴 수 없음" % _f(B.hover)],
			["연옥의 유성우", "%s초마다 %s초 동안" % [_f(B.meteor_cd), _f(B.meteor_t)], "제단 전체", "반지름 %s m씩" % _f(B.meteor_r), "하나에 " + _n(B.meteor_dmg), "", "남은 석주 뒤로 숨거나 %s초 안에 원 밖으로" % _f(B.meteor_warn)],
			["영혼 흡수 광선", "%s초마다" % _f(B.drain_cd), "제단 전체", "가장 많이 때린 사람", "1초에 " + _n(B.drain_dps), "%s초 동안 · 방어막 1초에 +%s" % [_f(B.drain_t), _f(B.drain_heal)], "석주 뒤로 숨거나 연막탄 속으로"],
			["심연의 태양", "떠오른 뒤 곧바로, 그다음 %s초마다" % _f(B.sun_cd), "제단 전체", "", _n(B.sun_dmg), "모두에게", "%s초 안에 날개의 보라색 코어 둘(하나에 체력 %s)을 부수기" % [_f(B.sun_t), _n(B.core_hp)]],
			[2, "모든 것이 %s배 빨라짐 · 부채꼴과 할퀴기는 계속 하고, 사슬과 균열은 그만둠" % _f(B.rage)],
			["화로", "늘", "%s m 안" % _f(B.aura_r), "", "1초에 " + _n(B.aura_dps), "받는 회복이 %s로 줄어듦" % _p(B.heal_cut), "꼭 필요할 때만 다가가기"],
			["3연격 마그마 검기", "%s초마다" % _f(float(B.sword_cd) / float(B.rage)), "%s m 안" % _f(B.sword_reach), "세 번째는 제단 전체", "%s · %s · %s" % [_n(B.sword_dmg), _n(B.sword_dmg), _n(B.wave_dmg)], "", "두 번은 물러서고, 세 번째 고리는 올 때 점프"],
			["종말의 일식", "체력 %s에서 한 번" % _p(B.eclipse_at), "제단 전체", "", "토벌 실패", "%s초 뒤(심연 %s초)" % [_f(B.eclipse_t), _f(RaidLoot.DIFF.abyss.eclipse)], "그 전에 쓰러뜨리기 · 폭탄을 %s m 안에 터뜨릴 때마다 %s초 늦춰짐" % [_f(B.eclipse_bomb_r), _f(B.eclipse_bomb)]]],
		"notes": [
			["구체를 튕겨 내면", "룬 단검으로 부채꼴의 구체를 튕겨 내면 바알이 피해 %s을 받고 방어막 %s을 잃습니다." % [_n(float(B.fan_dmg) * 2.0), _n(B.turned_cut)]],
			["화상", "제단에 있는 냉각의 흑요석 진에 들어가면 꺼집니다. 균열은 그 진을 피해서 생깁니다."],
			["태양을 막으면", "바알이 떨어져 %s초 동안 움직이지 못하고, 피해를 %s배로 받습니다. 중력 진을 밟으면 코어까지 떠오릅니다. 태양을 모으는 동안에는 임프 %d마리를 부르고 다른 공격은 하지 않습니다." % [_f(B.crash_t), _f(B.crash_mul), B.imps]],
			["드워프의 증기 방벽", "그 안에 있으면 유성우와 태양을 맞지 않습니다."],
			["일식 동안", "바알이 가운데에 무릎을 꿇고, 모든 공격을 %s배로 받습니다." % _f(B.eclipse_mul)],
			["페이즈가 바뀔 때", "2.5초쯤 아무것도 통하지 않습니다. 떠오를 때 석주 셋이, 내려찍을 때 나머지 셋과 제단 가장자리가 무너집니다."],
			_harder()]}

static func _inquisitor() -> Dictionary:
	var B: Dictionary = Game.BOSS[16]; var I := Hellfolk.INQ; var burn := "화상 %s초"
	return {"name": B.name, "boss": 1, "st": ["6-B"], "hp": B.hp, "lines": [1.0, I.p2, I.p3, 0.0], "phases": ["북쪽 회랑", "첨탑과 회랑", "제단"],
		"lead": "체력이 %s가 되면 첨탑과 회랑을 오가며 화염 부채를 더하고, %s가 되면 용암을 불러 올린 뒤 제단으로 내려와 직접 싸웁니다." % [_p(I.p2), _p(I.p3)],
		"turns": [
			["다음 공격까지", "", [[_f(I.act[0]) + "초", ""], [_f(I.act[1]) + "초", ""], ["%.1f초" % (float(I.act[2]) / float(I.rage)), "공격도 %s배 빠름" % _f(I.rage)]]],
			["자리 옮기기", "", [["안 함", ""], ["%s초마다" % _f(I.port[1]), "순간 이동"], ["%.1f m/s로 걸음" % float(Folk.KINDS.inquisitor.speed), "제단 밖으로는 안 나감"]]],
			["임프 부르기", "모두 %d마리까지" % I.imp_cap, range(3).map(func(i: int) -> Array: return ["%s초마다" % _f(I.call[i]), "%d마리씩" % I.imps[i]])],
			["화염 부채", "", [["안 함", ""], ["함", ""], ["함", ""]]],
			["사슬 휘두르기", "", [["안 함", ""], ["안 함", ""], ["%s초마다" % _f(I.sweep_cd), ""]]]],
		"blows": [
			["심판의 창", "세 발 · 예고 %s초씩" % _f(I.lance_aim), "어디서든", "내가 보일 때", "하나에 " + _n(I.lance), burn % _f(I.lance_burn), "붉은 선이 뜨면 옆으로 벗어나기"],
			["낙인", "셋", "내 발밑과 둘레", "반지름 %s m" % _f(I.brand_r), "하나에 " + _n(I.brand), burn % _f(I.brand_burn), "바닥의 원 밖으로 · %s초 뒤에 터짐" % _f(I.brand_fuse)],
			["화염 부채", "2단계부터 · %s초 간격으로 세 번" % _f(I.fan_gap), "어디서든", "내가 보일 때", "하나에 " + _n(I.fan_dmg), "한 번에 %d발" % I.fan_n, "벽 뒤로 숨기 · 14 m 넘게 떨어져 있으면 옆으로 달려도 됨"],
			["사슬 휘두르기", "3단계에서만", "%s m 안" % _f(I.sweep_r), "", _n(I.sweep_dmg), "밀려남 · " + burn % _f(I.sweep_burn), "%s m 밖에서 싸우기 · 예고가 없음" % _f(I.sweep_r)]],
		"notes": [
			["화상", "1초에 %s씩 닳습니다. 연금술 냉각 수조를 지나면 꺼집니다." % _f(Game.BURN.dps)],
			["깨어날 때", "북쪽 회랑에서 내려다보고 있습니다. %s m 안으로 다가가거나, 맞거나, 용암 조석이 오면 싸움을 시작합니다." % _f(I.rouse)],
			["임프", "내 둘레에 나타나고, 돈과 처치 수에 들지 않습니다. 고문관이 쓰러지면 모두 사라집니다."],
			["제단으로 내려오면", "용암이 차올라 낮은 곳에 있을 수 없습니다. 내려오기 전에 높은 자리를 잡아 두세요."]]}

# ---------------- the last chapter ----------------
## (1.111.0: his stage came after the others had their pages. What he says he will do at 28 %, rush you, he does not do yet: godot/BUGS.md)
static func _chief() -> Dictionary:
	var K: Dictionary = Skirmish.KINDS.para_chief; var B: Array = K.burst; var S: Array = K.show; var N := Skirmish.NADE; var L := Assault.CHIEF_AT; var M := Assault.CHIEF_MORE
	var by := {}
	for q: Array in Assault.SQUADS.guard.men: by[q[0]] = int(by.get(q[0], 0)) + 1
	return {"name": K.name, "boss": 1, "st": ["최종장2"], "hp": K.hp, "lines": [1.0, L[0], L[1], 0.0], "phases": ["", "", ""],
		"lead": "엄폐물 뒤에 숨었다가 일어나 자동소총을 길게 쏩니다. 체력이 %s와 %s 아래로 내려갈 때마다 낙하산병을 부르고, %s에서는 연막 속으로 물러납니다." % [_p(L[0]), _p(L[1]), _p(L[0])],
		"turns": [
			["낙하산병", "AN-2가 내려보냄", [["없음", ""], ["%d명" % M[0][1], ""], ["%d명" % M[1][1], "이지모드 %d명" % M[1][0]]]],
			["자리", "", [["호위 곁", ""], ["뒤로 물러남", "연막을 치고"], ["엄폐물 뒤", ""]]]],
		"blows": [
			["길게 쏘기", "%d~%d발씩, 일어날 때마다 %d~%d번" % [B[0], B[1], S[0], S[1]], "%s m 안" % _f(K.range), "내가 보일 때", "한 발 " + _n(K.dmg), "이지모드는 절반", "벽 뒤로 숨기 · 그가 숨거나 장전할 때 나와서 쏘기"],
			["수류탄", "한자리에 %s초 넘게 있으면 %s초마다 한 번꼴" % [_f(N.still), _s(N.wait)], _m([N.near, N.far]), "", "100까지", "가운데에서 5.5 m까지, 멀수록 약함", "\"수류탄 투척!\"이 보이면 옆으로 비켜나기 · 걸어도 됨"]],
		"notes": [
			["호위", "공수부대원 %d명과 기관총 사수 %d명입니다. 다 쓰러뜨리지 않아도 되지만, 그들도 수류탄을 던집니다." % [by.para, by.para_mg]],
			["장전", "%d발을 다 쏘면 숨어서 %s초 동안 장전합니다. 다가가거나 자리를 옮길 때입니다." % [K.mag, _f(TrooperArt.MAG_T)]],
			["숨은 나를", "%s초까지는 마지막에 본 자리로 계속 쏩니다. 숨은 채 자리를 옮겨 다른 쪽에서 나오세요." % _f(K.blind)],
			["연막", "체력이 %s 아래가 될 때 그가 있던 자리에 %s초 동안 남습니다. 연막 너머로는 그도 나를 보지 못합니다." % [_p(L[0]), _f(Skirmish.SMOKE_T)]],
			["이지모드", "체력 %s, 총알의 피해는 절반입니다." % _n(float(K.hp) * 0.8)],
			["약점", "머리입니다. 헤드샷으로 쓰러뜨리면 돈을 1.5배 받습니다."],
			["쓰러뜨리면", "보물상자를 떨어뜨립니다. 상자를 열고 깃대에 태극기를 올리면 되찾은 것입니다."]]}

# ---------------- stage 8-1 (1.117.0) ----------------
static func _kim() -> Dictionary:
	var B: Dictionary = Game.BOSS[Store.ST_PALACE]; var K: Dictionary = Enemies.KITS[B.kit]; var G: Array = Enemies.BURST[B.kit]; var U := Enemies.BOSS_GUN; var far := _f(Palace.F3)
	return {"name": B.name, "boss": 1, "st": ["8-1"], "hp": B.hp, "lines": [1.0, Palace.FLEE, 0.0], "phases": ["옥좌의 방", "전망대"],
		"lead": "%s 거리를 지키며 황금 권총을 한 발씩 쏩니다. 체력이 %s가 되면 연막을 치고 %s m 위의 전망대로 달아납니다. 쏘는 법은 바뀌지 않습니다." % [_m([K.near, K.far]), _p(Palace.FLEE), far],
		"turns": [
			["자리", "", [["옥좌의 방", "밖으로 나오지 않음"], ["%s m 전망대" % far, "승강기로 %s초" % _f(Palace.RIDE)]]],
			["곁의 호위병", "", [["%d명" % (Palace.OWN.size() * 2), "체력 %d" % Palace.GUARD_HP[0]], ["%d명" % Palace.LAST.size(), "체력 %d" % Palace.GUARD_HP[1]]]]],
		"blows": [
			["황금 데저트 이글", "%s초마다 한 발" % _s([float(G[4]) * U.again, float(G[5]) * U.again]), "%s m 안" % _f(float(K.range) + float(Enemies.NOTICE.past)), "내가 보일 때만", "한 발 " + _n(float(G[3]) * float(B.dmgMul)), "", "기둥 뒤로 숨거나 옆으로 계속 달리기"]],
		"notes": [
			["덜 맞으려면", "멀리 있을수록, 내가 빨리 움직일수록 총알이 빗나갑니다."],
			["기둥 뒤에 숨으면", "나를 찾아 기둥을 돌아서 옵니다. 숨어서 장전하고, 그가 나타나는 쪽을 겨누고 있으세요."],
			["달아날 때", "체력이 %s에서 멈춥니다. 한 번에 더 많이 맞혀도 전망대에서는 %s부터 다시 싸웁니다." % [_p(Palace.FLEE), _n(float(B.hp) * Palace.FLEE)]],
			["승강기", "옥좌 뒤에 있습니다. 그가 달아나기 전에는 잠겨 있고, 그 뒤로는 올라설 때마다 오르내립니다. 전망대에는 물약이 없으니, 옥좌의 방으로 오르는 계단 위의 물약을 남겨 두면 내려와서 마실 수 있습니다."],
			_notices(),
			["약점", "머리입니다. 헤드샷으로 쓰러뜨리면 돈을 1.5배 받습니다."],
			["쓰러뜨리면", "그 자리에서 이깁니다. 남은 호위병은 총을 버리고 손을 듭니다. 보물상자는 없습니다."]]}
