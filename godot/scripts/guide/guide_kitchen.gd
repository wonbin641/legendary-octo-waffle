class_name GuideKitchen
extends GuideRules
## The giant's wife in 5-1's kitchen (Guide): out of the warnings on the floor, over 쿵's rings; what fire is for here and what water
## is; and the pressure cooker king: cool him while he rattles, get behind something when he blows, shoot into him while he is open.

const LINES := {
	"start": "여긴 불과 물이 잘 통해요. 섞어 쓰세요", "jump": "지금 뛰세요!", "word": "글자가 모여요. 낱말이 되기 전에 쏘세요", "bul": "불이에요! 옆으로!", "pepper": "구름에서 나가세요!", "light": "후추 구름에 불을 붙이세요",
	"cool": "솥이 뜨거워요. 물총으로 식히세요", "more": "계속 뿌리세요. 곧 뚜껑이 열려요", "soon": "곧 터져요. 숨을 곳을 봐 두세요", "hide": "터져요! 여기 숨으세요!", "away": "터져요! 멀리 가세요!", "open": "지금이에요! 속을 쏘세요!", "up": "솥은 식탁 위에 있어요. 올라가세요",
	"cup": "저 새의 컵을 깨세요. 훨씬 약해져요", "pan": "프라이팬이 막아요. 뒤로 돌아가세요", "pan_fire": "프라이팬이 막아요. 불을 쓰세요", "stop": "그만! 되뱉으려 해요!", "gummy": "젤리 곰은 불로 녹이세요",
	"ice_no": "펭귄에게 물은 안 돼요. 더 커져요", "ice": "얼음 펭귄은 불에 금방 녹아요", "candy": "사탕을 채우고 있어요. 지금 쏘세요", "half": "남은 반쪽도 부수세요. 다시 붙어요", "saucer": "접시는 물총에 미끄러져 떨어져요", "over": "머리 위 접시부터 쏘세요. 물총이 좋아요",
}

func hello() -> void: G.order("start", LINES.start, 3.0, {"every": INF})
func quick(_dt: float) -> void:
	var thud: bool = str(KkHangul.word.get("w", "")) == "쿵"; var soon := strikes(KkHangul.word.get("tel")) if thud else INF; var hop := false
	tels(1.5, 8.0, [KkHangul.word.tel] if soon < INF else [])
	if soon < JUMP: var f := Vector3(KkHangul.word.p.x, KkHangul.word.floor, KkHangul.word.p.z); hop = absf(you.pos.y - f.y) < 1.2 and ring(f, 0.8, KkHangul.SLAM.speed, float(KkHangul.SLAM.r) + 0.5, soon)   # (쿵's ring over the floor: before it has come down, close to it)
	for w: Dictionary in KkHangul.waves: hop = hop or not bool(w.hit) and absf(you.pos.y - (w.p as Vector3).y) < 1.2 and ring(w.p, w.r, KkHangul.SLAM.speed, float(KkHangul.SLAM.r) + 0.5)
	if hop: G.order("jump", LINES.jump, 9.0, {"urgent": true, "every": 2.4})
	if str(KkHangul.word.get("w", "")) == "불" and str(KkHangul.word.get("phase", "")) == "hold" and flat(KkHangul.word.p, you.pos) < 26.0: G.order("bul", LINES.bul, 7.5, {"urgent": true, "every": 5.0})
	if KitchenHaze.in_pepper(you.pos + Vector3(0, 1.2, 0)): G.order("pepper", LINES.pepper, 6.0, {"urgent": true, "every": 10.0, "danger": false})
	var c := KkCooker.me
	if c == null or not c.alive: return
	if str(c.k.verb) == "blow" and flat(c.pos, you.pos) < float(KkCooker.BLOW.r) + 1.0 and Phys.line_of_sight(c.pos + Vector3(0, 2.0, 0), you.pos + Vector3(0, 1.2, 0)):
		if not G.waits("blow", 4.0): var h := cover(c.pos + Vector3(0, 2.0, 0)); G.order("blow", LINES.hide if h != Vector3.INF else LINES.away, 9.5, {"urgent": true, "every": 4.0, "at": h})
	elif str(c.k.verb) == "open" and c.dist < 40.0 and float(c.k.strike) - LivingFx.play_t() > 1.6: G.order("open", LINES.open, 5.0, {"urgent": true, "every": 8.0, "danger": false, "at": func() -> Vector3: return c.pos + Vector3(0, 4.0, 0)})

func slow(_dt: float) -> void:
	var cur: String = g.guns.cur; var fire := has_gun("flame"); var water := has_gun("shotgun")
	var c := KkCooker.me
	if c != null and c.alive and str(c.k.mode) == "fight" and c.dist < 46.0 and str(c.k.verb) not in ["open", "blow"]:
		if not c.los and not KkCooker.on_top(you.pos): G.order("up", LINES.up, 4.6, {"every": 26.0, "foe": c})
		elif bool(c.k.hot) and water: G.order("more" if cur == "shotgun" and float(c.k.cool) > 0.0 else "cool", LINES.more if cur == "shotgun" and float(c.k.cool) > 0.0 else LINES.cool, 5.0, {"every": 11.0, "foe": c})
		if float(c.k.p) > 0.86 and KkCooker.on_top(you.pos): G.order("soon", LINES.soon, 5.5, {"every": 16.0})
	if str(KkHangul.word.get("phase", "")) == "gather":
		var L = KkHangul.by.get("ㅜ"); if L == null or not (L as Enemies.Foe).alive: L = (KkHangul.word.who as Array)[0]
		G.order("word", LINES.word, 4.5, {"every": 14.0, "foe": L})
	var d := near(func(e: Enemies.Foe) -> bool: return e.type == "dipbird" and not bool(e.k.dry) and e.alert and e.los, 34.0)
	if d != null: G.order("cup", LINES.cup, 3.4, {"every": 26.0, "at": KkDipbird.cup_at(d) + Vector3(0, 0.6, 0)})
	var p := near(func(e: Enemies.Foe) -> bool: return e.type == "panegg" and e.los and KkPanegg.guarding(e), 15.0)
	if p != null and cur != "flame": G.order("pan", LINES.pan_fire if fire else LINES.pan, 3.0, {"every": 24.0, "foe": p})
	var b := of("gummy", 24.0)
	if b != null and b.los:
		if int(b.k.n) >= 7 and cur in KkGummy.SHOTS: G.order("stop", LINES.stop, 5.2, {"every": 8.0, "foe": b, "urgent": true, "danger": false})
		elif fire and cur != "flame": G.order("gummy", LINES.gummy, 2.8, {"every": 40.0, "foe": b})
	var i := of("icepenguin", 20.0)
	if i != null and i.los:
		if cur == "shotgun": G.order("ice_no", LINES.ice_no, 3.2, {"every": 26.0, "foe": i})
		elif fire and cur != "flame": G.order("ice", LINES.ice, 2.6, {"every": 40.0, "foe": i})
	var y := near(func(e: Enemies.Foe) -> bool: return e.type == "candybox" and bool(e.k.get("loading", false)) and e.los, 40.0)
	if y != null: G.order("candy", LINES.candy, 3.6, {"every": 20.0, "foe": y})
	var h := near(func(e: Enemies.Foe) -> bool: return e.type == "fruit" and not KkFruit.whole(e) and e.los, 14.0)
	if h != null: G.order("half", LINES.half, 2.4, {"every": 45.0, "foe": h})
	var s := near(func(e: Enemies.Foe) -> bool: return e.type == "mugsaucer" and e.alert and e.los, 26.0)
	if s != null:   # (they hang over you, up to five at once, and their peas take the most of all)
		var n := 0; for e in g.enemies.list: if e.alive and e.type == "mugsaucer" and e.alert and flat(e.pos, you.pos) < 14.0: n += 1
		if n >= 2: G.order("over", LINES.over, 4.2, {"every": 18.0, "foe": s})
		elif water and cur != "shotgun": G.order("saucer", LINES.saucer, 2.5, {"every": 45.0, "foe": s})
	if fire: for q: Dictionary in KitchenHaze.clouds: if float(q.lit) < 0.0 and flat(q.p, you.pos) > float(q.r) + 3.0 and flat(q.p, you.pos) < 22.0 and _in(q) >= 2: G.order("light", LINES.light, 3.6, {"every": 26.0, "at": q.p}); break
func _in(q: Dictionary) -> int:
	var n := 0
	for e in g.enemies.list: if e.alive and flat(e.pos, q.p) < float(q.r) + 0.4 and absf(e.pos.y - (q.p as Vector3).y) < 3.0: n += 1
	return n
