class_name GuideLiving
extends GuideRules
## The giant's wife in 5-3's living room (Guide): out of the warnings on the floor and over the matryoshka's rings; where each of its
## toys is weak, and when; which of the four dolls is the real one, and where the last of them hides.

const LINES := {
	"start": "금빛 표시가 다 차면 공격이 와요", "jump": "지금 뛰세요!", "bubble": "비눗방울을 쏘세요!", "base": "밑동이 보여요. 지금 쏘세요", "throat": "목이 부풀었어요! 거길!", "tank": "개구리 등의 물통을 터뜨리세요",
	"drum": "북 치는 병사부터 쏘세요. 줄이 흐트러져요", "slack": "떨어졌어요. 지금 줄을 쏘세요", "string": "꼭두각시는 줄을 끊으세요", "key": "발레리나는 뒤의 태엽이 약해요", "mirror": "거울을 보지 마세요!", "top": "팽이는 높은 데서 쏘세요", "box": "상자가 연주해요. 앞에서 비키세요", "head": "머리가 나왔어요! 지금!",
	"dizzy": "비틀거려요! 지금 쏘세요!", "spin": "돌 때는 총알이 튕겨요. 피하기만 하세요", "real": "진짜는 고양이를 안은 인형이에요", "hid": "가구 밑에 숨었어요. 저기예요", "chase": "마지막 인형이 달아나요. 쫓아가요", "sleep": "저 큰 인형은 아직 자고 있어요",
}

func hello() -> void: G.order("start", LINES.start, 3.0, {"every": INF})
func quick(_dt: float) -> void:
	var m := KsMatryoshka._me; var fast := float(KsMatryoshka.SLAM.speed); var far := float(KsMatryoshka.SLAM.r) + float(KsMatryoshka.SLAM.band) * 0.5 + Player.R0
	var soon := strikes(m.k.get("tel")) if m != null and m.alive and str(m.k.get("verb", "")) == "slam" else INF; var hop := false
	tels(1.5, 8.0, [m.k.tel] if soon < INF else [])
	if soon < JUMP: hop = absf(you.pos.y - (m.k.q as Vector3).y) < 0.6 and ring(m.k.q, 0.2, fast, far, soon)   # (the ring she sends out as she comes down: before she has, close to her)
	for w: Dictionary in KsMatryoshka._shocks: hop = hop or not bool(w.get("hit", false)) and absf(you.pos.y - float(w.y0)) < 0.6 and ring(w.at, w.r, fast, far)
	if hop: G.order("jump", LINES.jump, 9.0, {"urgent": true, "every": 2.4})
	if not LivingFoes.trap.is_empty(): G.order("bubble", LINES.bubble, 8.6, {"urgent": true, "every": 3.0})
	if m != null and m.alive and str(m.k.get("mv", "")) == "dizzy" and m.los: G.order("dizzy", LINES.dizzy, 5.0, {"urgent": true, "every": 6.0, "danger": false, "foe": m})
	for e in g.enemies.list:
		if not e.alive or not e.los or e.dist > 20.0: continue
		if e.type == "bubblefrog" and str(e.k.verb) == "sac" and float(e.k.swell) > 0.3: G.order("throat", LINES.throat, 5.5, {"urgent": true, "every": 6.0, "danger": false, "foe": e})
		elif e.type == "ballerina" and str(e.k.verb) == "glint" and e.dist < 24.0 and sees(e): G.order("mirror", LINES.mirror, 6.5, {"urgent": true, "every": 6.0, "foe": e})

func slow(_dt: float) -> void:
	_doll()
	for e in g.enemies.list:
		if not e.alive or e.dist > 30.0 or not e.los or not e.alert: continue
		match e.type:
			"tumbler": if open(e, "base"): G.order("base", LINES.base, 3.6, {"every": 16.0, "foe": e})
			"bubblefrog": G.order("tank", LINES.tank, 2.2, {"every": 60.0, "foe": e})
			"marionette":
				if str(e.k.mst) == "slack": G.order("slack", LINES.slack, 4.2, {"every": 14.0, "foe": e})
				else: G.order("string", LINES.string, 2.5, {"every": 50.0, "foe": e})
			"ballerina": G.order("key", LINES.key, 2.6, {"every": 45.0, "at": LivingFoes.world_of(e, Vector3(0, 1.4, -1.55))})
			"spintop": if float(e.k.spin) >= KsSpintop.S_GUARD and e.dist < 16.0: G.order("top", LINES.top, 2.3, {"every": 50.0, "foe": e})
			"jackbox":
				if str(e.k.verb) == "crank" and e.dist < 10.0: G.order("box", LINES.box, 4.4, {"every": 16.0, "foe": e})
				elif open(e, "head"): G.order("head", LINES.head, 4.0, {"every": 14.0, "foe": e})
	for q: Dictionary in LivingFoes.squads:
		var d = q.get("drum"); if d != null and (d as Enemies.Foe).alive and (d as Enemies.Foe).alert and (d as Enemies.Foe).dist < 40.0: G.order("drum", LINES.drum, 3.8, {"every": 28.0, "foe": d}); break

## the matryoshka, by her shell
func _doll() -> void:
	var m := KsMatryoshka._me; if m == null or not m.alive: return
	var st := str(m.k.get("st", "")); var mv := str(m.k.get("mv", "")); var n := int(m.k.get("s", 0))
	if st == "sleep":
		if m.dist < 26.0 and m.los: G.order("sleep", LINES.sleep, 2.0, {"every": INF, "foe": m})
	elif st == "fight":
		if mv == "spin" and m.dist < 26.0: G.order("spin", LINES.spin, 4.4, {"every": 24.0})
		elif n == 3 and mv in ["still", "shuffle", "wait"]: G.order("real", LINES.real, 5.0, {"every": 9.0, "foe": m})
		elif n == 4: G.order("hid" if mv == "hide" else "chase", LINES.hid if mv == "hide" else LINES.chase, 5.0, {"every": 10.0, "foe": m})
