class_name AirRaid
extends RefCounted
## The raid of 최종장1 (1.110.0): a hundred things out of the sky in five waves (WAVES), and what each does (KINDS). Drones that
## dive on what they are sent at, six-armed ones that hover over it and let bomblets go, AN-2s that cross the field and drop men
## by twos, their side guns on you as they pass; 샛별-9s that come on, loose two missiles and turn away for the next two; and
## high over all of it the 샛별-4, which guides the rest: while it is up, what comes strikes harder. What gets through takes from the
## base (guard, 100): at nothing left the base has fallen. The Singung's two fire at the big one you point out (call_crew).
## Everything is a Flyer in one list; Flak shoots at them, FinalHud marks them.

const KINDS := {
	"dart": {"name": "자폭 드론", "hp": 3, "r": 1.25, "v": 56.0, "dive": 78.0, "from": 980.0, "guard": 4.0, "dmg": 150.0, "asset": 34.0, "pay": 900, "big": 0.85},
	"cross": {"name": "고속 자폭 드론", "hp": 2, "r": 1.0, "v": 78.0, "dive": 98.0, "from": 1050.0, "guard": 3.0, "dmg": 120.0, "asset": 24.0, "pay": 1100, "big": 0.6},
	"hexa": {"name": "폭탄 투하 드론", "hp": 3, "r": 1.15, "v": 25.0, "dive": 25.0, "from": 560.0, "guard": 2.0, "dmg": 80.0, "asset": 16.0, "pay": 1000, "big": 0.7},
	"an2": {"name": "AN-2", "hp": 150, "r": 5.6, "v": 47.0, "from": 1250.0, "guard": 0.0, "pay": 9000, "big": 3.2, "heavy": true},
	"s9": {"name": "샛별-9", "hp": 110, "r": 5.0, "v": 78.0, "from": 1650.0, "guard": 0.0, "pay": 12000, "big": 3.0, "heavy": true},
	"s4": {"name": "샛별-4", "hp": 170, "r": 8.5, "v": 95.0, "from": 1900.0, "guard": 0.0, "pay": 30000, "big": 5.0, "heavy": true},
	"msl": {"name": "공대지 미사일", "hp": 1, "r": 1.7, "v": 130.0, "guard": 6.0, "dmg": 220.0, "asset": 45.0, "pay": 400, "big": 1.0},
	"man": {"name": "낙하산병", "hp": 1, "r": 1.5, "v": 5.4, "guard": 7.0, "asset": 45.0, "pay": 500, "big": 0.0}}
## each wave: its name, what is said of it, and who comes: [when (s), what, how many, how far apart (s), from where (degrees round from
## the sea, + to the right), how widely spread]. The drones, planes and 샛별 of all five are a hundred. (The third in small parties, its AN-2s
## sent the four seconds before their time that they take to come within reach: in a few big ones a good hand had nobody there for 28 of its 64 s)
const WAVES := [
	{"name": "1파 · 자폭 드론", "sub": "바다 쪽에서 낮게 들어옵니다 · 노란 표시를 겨누면 맞습니다", "list": [[0.0, "dart", 3, 1.8, 0.0, 40.0], [10.0, "dart", 3, 1.5, -40.0, 24.0], [19.0, "cross", 3, 1.8, 28.0, 30.0], [28.0, "dart", 4, 1.2, 0.0, 90.0], [38.0, "cross", 3, 1.1, -20.0, 60.0]]},
	{"name": "2파 · 폭탄 투하 드론", "sub": "건물 위에 떠서 폭탄을 떨굽니다", "list": [[0.0, "hexa", 3, 2.0, 0.0, 70.0], [8.0, "dart", 3, 1.4, 35.0, 30.0], [18.0, "hexa", 3, 1.8, -45.0, 40.0], [24.0, "cross", 4, 1.2, 10.0, 60.0], [36.0, "hexa", 2, 1.2, 70.0, 20.0], [40.0, "dart", 4, 1.0, -30.0, 70.0]]},
	{"name": "3파 · AN-2 강하", "sub": "낙하산병을 두 명씩 떨굽니다 · 큰 표적은 신궁에 맡길 수 있습니다", "list": [[0.0, "an2", 1, 0.0, 0.0, 0.0], [7.0, "dart", 2, 1.6, 20.0, 40.0], [14.0, "cross", 2, 1.4, -50.0, 30.0], [18.0, "an2", 1, 0.0, 0.0, 0.0], [28.0, "dart", 2, 1.6, -15.0, 60.0], [35.0, "cross", 1, 0.0, 45.0, 0.0], [36.4, "dart", 1, 0.0, 25.0, 0.0], [39.0, "an2", 1, 0.0, 0.0, 0.0], [50.0, "dart", 2, 2.4, 0.0, 90.0]]},
	{"name": "4파 · 샛별-9", "sub": "공대지 미사일을 여덟 발씩 달고 있습니다 · 미사일도 쏘아 떨어뜨릴 수 있습니다", "list": [[0.0, "s9", 1, 0.0, -25.0, 0.0], [6.0, "dart", 4, 1.3, 10.0, 60.0], [20.0, "s9", 1, 0.0, 40.0, 0.0], [26.0, "hexa", 3, 1.6, -20.0, 60.0], [40.0, "cross", 4, 1.0, 50.0, 40.0], [52.0, "dart", 4, 1.0, -10.0, 110.0]]},
	{"name": "5파 · 총공세", "sub": "높이 뜬 샛별-4가 공격을 이끕니다 · 신궁과 함께 떨어뜨리세요", "list": [[0.0, "s4", 1, 0.0, 15.0, 0.0], [7.0, "dart", 5, 1.2, 0.0, 80.0], [18.0, "an2", 1, 0.0, 0.0, 0.0], [22.0, "cross", 5, 1.0, -40.0, 60.0], [34.0, "hexa", 4, 1.2, 20.0, 90.0], [42.0, "dart", 6, 0.9, 0.0, 120.0], [54.0, "s9", 1, 0.0, -30.0, 0.0], [60.0, "cross", 6, 0.8, 30.0, 90.0], [72.0, "dart", 6, 0.7, 0.0, 140.0]]}]
const MEN := 6; const STRAFE := 18.0      # the men aboard each AN-2; what one round of its side guns costs you
const LED := 1.35; const OVER_T := [3.4, 4.2]      # how much harder all strike while the 샛별-4 is up; how often a six-armed one lets a bomblet go (하드모드, 이지모드)
const RICH := 0.6        # how full the explosions of what gets through are (AirBoom.bomb): many come, a hundred metres off
const HELP := 0.034      # how near its mark (radians) the gun finds the rest of the way itself, where it helps
const HAND := 1.0 / 48.0      # what a hand gun's harm comes to here, next to a round of the Vulcan's (1): a rifle's bullet about seven tenths
const BLAST := 1.0 / 25.0     # ...and a rocket's or a grenade's: whatever small flies within its burst, and an AN-2 with four rockets
const CHASE := 2.2        # m/s: what dives at you follows you, more slowly than you get along the ridge at a run (some 4.3, round the guns and through the bags' gaps): on your feet you can get out of its way
const SLACK := [0.40, 0.50, 0.80]      # how fast the waves' clock runs while no gun of yours is loaded, while only hired men's are, and while you have a loaded one and another's belt is being changed: a belt takes a minute, and with nothing to shoot with for all of it at the full pace the base was gone
const SPARE := 0.6        # a belt with less than this of it left is changed between two waves, not in the middle of the next
const REST := 14.0; const CREW_T := 15.0; const CREW_DMG := 45.0; const GUARD := 100.0
const WIND := Vector3(1.6, 0.0, 1.1)
const ROUND_S9 := 1400.0      # how far out the 샛별-9 goes to turn for its next run (out of the gun's reach for seven seconds or so)
const ROUND := 760.0      # how far out the 샛별-4 goes round: with its height just inside the gun's reach, the Singung's an easy one

const KEEP_SEEN := 1.3
class Flyer:
	var kind := ""; var K: Dictionary; var at := Vector3.ZERO; var vel := Vector3.ZERO; var b := Basis.IDENTITY; var hp := 1.0; var top := 1.0; var r := 1.0; var weight := 0.0
	var live := true; var gone := false; var counts := false; var heavy := false; var t := 0.0; var state := ""; var st := 0.0; var goal = null; var goal_at := Vector3.ZERO; var at_you := false
	var alt := 80.0; var ph := 0.0; var flash := 0.0; var roll := 0.0; var rig = null; var round = null; var n := 0; var side := 1.0; var path := PackedVector3Array(); var smoke := 0.0; var fade := 1.0; var burst := 0.0; var voice: JetVoice = null; var shown := KEEP_SEEN; var grp := 0; var lit := 0.0      # (lit: how much of the night's lights is on it; shown: how long it stays seen yet, NightRaid; grp: which party it came in)
	var id := 0; var you := 0; var off := Vector3.ZERO; var due := 0.0; var due_at := Vector3.ZERO; var told := ""; var missed := 0      # (협동, CrewRaid: its number; the one of us it goes for; how far it is from where the host has it; it has struck there, where, and how long it may still take here; another state heard of it; so often not among the host's)
	func go(s: String) -> void: state = s; st = 0.0
	# (asked by a rocket in your own hands as a Foe is: Guns.rocket_lock, Proj)
	var alive: bool:
		get: return live
	var pos: Vector3:
		get: return at
	var fly := true; var big = null

var ab: Airbase; var seat: Flak; var game; var player: Player; var guns: Guns
var list: Array[Flyer] = []; var on := false; var t := 0.0; var over := false
var wave := 0; var wt := 0.0; var rest := 0.0; var _next := 0; var _queue: Array = []; var _planes := 0      # (the AN-2s: by turns from the left and from the right)
var guard := GUARD; var passed := 0; var sent := 0; var downed := {}; var by_men := 0      # (by_men: how many of those you brought down the hired men did)
var hard := false; var wide := 1.0; var help := 0.0; var pace := 1.0; var blow := 1.0        # the mode's: how generous a hit is, how much the gun helps, how fast they come, how hard they strike
var crew_t := 0.0; var crew_on: Flyer = null; var shot = null; var shot_at := Vector3.ZERO; var shot_v := Vector3.ZERO; var shot_to: Flyer = null; var shot_t := 0.0
var R := RandomNumberGenerator.new(); var crowds := {}; var spares := {"an2": [], "s9": [], "s4": []}; var drops: Array = []; var alarm := 0.0
var said := {}; var voice := RaidVoice.new()
var co: CrewRaid = null; var plan: Array = WAVES      # (협동, 1.114.0: what keeps the copies of the game alike, and the waves as many times as full. Alone: none, and WAVES)

static func total() -> int:
	var n := 0
	for w: Dictionary in WAVES: for e: Array in w.list: n += int(e[2])
	return n

## how many of each kind the five waves send
static func counts() -> Dictionary:
	var out := {}
	for w: Dictionary in WAVES: for e: Array in w.list: out[e[1]] = int(out.get(e[1], 0)) + int(e[2])
	return out
## their cards in the book (Codex.foes), every number out of the tables above
static func cards() -> Array:
	var C := counts(); var men := int(C.an2) * MEN; var out := []
	var card := func(k: String, o: Dictionary) -> void:
		var K: Dictionary = KINDS[k]; var e := {"st": ["최종장1"], "name": K.name, "hp": Codex.n(K.hp) + " (발칸 한 발에 1)", "speed": Codex.ms(K.v), "arms": "없음", "trait": "", "skill": "없음", "pay": K.pay}; e.merge(o, true); out.push_back(e)
	var hurts := func(k: String, at_you := true) -> String: var K: Dictionary = KINDS[k]; return "기지 방어도 -%s" % Codex.num(K.guard) + (" · 나를 노리면 %s" % Codex.num(K.dmg) if at_you else "")
	card.call("dart", {"arms": "제 몸", "dmg": hurts.call("dart"), "speed": Codex.ms(KINDS.dart.v) + " · 내려꽂힐 때 " + Codex.ms(KINDS.dart.dive), "trait": "%d대 · 바다 쪽에서 낮게 들어와 건물이나 발칸포로 내려꽂힘 · 이 책의 수치는 하드모드 기준이고 이지모드에서는 조금 느리고 덜 아픔" % C.dart, "skill": "가까워지면 곧장 급강하"})
	card.call("cross", {"arms": "제 몸", "dmg": hurts.call("cross"), "speed": Codex.ms(KINDS.cross.v) + " · 내려꽂힐 때 " + Codex.ms(KINDS.cross.dive), "trait": "%d대 · 작고 빠름" % C.cross, "skill": "좌우로 크게 흔들며 날아옴"})
	card.call("hexa", {"arms": "소형 폭탄", "dmg": "폭탄 하나에 " + str(hurts.call("hexa")), "trait": "%d대 · 프로펠러 여섯 개" % C.hexa, "skill": "건물 위에 떠서 %s초마다 폭탄을 하나씩 떨굼 · 떨어뜨릴 때까지 떠나지 않음" % Codex.num(OVER_T[0])})
	card.call("an2", {"arms": "양쪽 기관총 두 정 · 낙하산병 %d명" % MEN, "dmg": "기관총 한 발 %s · 낙하산병이 폭약을 붙이면 %s" % [Codex.num(STRAFE), hurts.call("man", false)], "trait": "%d대 · 활주로를 따라 가로지름 · 신궁에 맡길 수 있음" % C.an2, "skill": "낙하산병을 두 명씩 세 곳에 떨구고, 산 뒤로 돌아 다시 옴 · 지나가며 기관총을 쏨"})
	card.call("man", {"dmg": hurts.call("man", false), "arms": "폭약", "speed": Codex.ms(KINDS.man.v), "trait": "AN-2 한 대에 %d명, 모두 %d명까지 · 처치 수에는 들지 않음" % [MEN, men], "skill": "낙하산으로 내려와 가장 가까운 건물로 뛰어가 폭약을 붙임"})
	card.call("s9", {"arms": "공대지 미사일 여덟 발", "dmg": "미사일 한 발에 " + str(hurts.call("msl")), "trait": "%d대 · 높이 날아 멀리서 쏨 · 신궁에 맡길 수 있음 · 여덟 발을 다 쏘면 빠져나감" % C.s9, "skill": "한 번 들어올 때마다 두 발씩 쏘고 돌아 나갔다가 다시 들어옴"})
	card.call("msl", {"arms": "제 몸", "dmg": hurts.call("msl"), "trait": "샛별-9가 쏨 · 총으로 쏘아 떨어뜨릴 수 있음 · 처치 수에는 들지 않음", "skill": "하얀 연기를 끌며 건물이나 발칸포로 날아옴"})
	card.call("s4", {"arms": "없음 (정찰기)", "dmg": "떠 있는 동안 기지가 받는 피해 %s배" % Codex.num(LED), "trait": "%d대 · 마지막 파에 나옴 · 날개폭 35 m · 발칸이 겨우 닿는 높이에서 맴돎 · 신궁에 맡기는 편이 빠름" % C.s4, "skill": "공격을 이끎"})
	return out

## the base fallen, said with the coin's question; and T, where there are flares to put up (NightRaid): true if it was for one
func fell_say() -> String: return "기지가 무너졌습니다 · 일어나면 기지 방어도 45로 다시 버팁니다"
func light() -> bool: return false
## whether help has come and it is as good as won (최종장2: its music goes over to its end then)
func relief() -> bool: return false
func slow() -> float: return 1.0      # how much longer the men at the other guns take to see the next one, and between two bursts
## what the first hint says, as the seat is yours
func hello(touch: bool) -> String: return "노란 표시를 겨누면 맞습니다" + ("" if touch else " · F 신궁 · 오른쪽 버튼 확대 · E 내리기")
## what it draws them with, made once with the base (the big ones are hung up out of sight till they come)
func setup(a: Airbase, S: Dictionary) -> void:
	ab = a; seat = Flak.new(); seat.setup(a, S); seat.raid = self; voice.raid = self; var G := a.G
	for q: Array in [["dart", RaidArt.dart(), false, false, 34], ["cross", RaidArt.cross(), false, false, 30], ["hexa", RaidArt.hexa(), false, false, 14], ["man", RaidArt.man(), true, false, 30], ["canopy", RaidArt.canopy(), false, true, 30], ["bomblet", RaidArt.bomblet(), false, false, 40]]:
		crowds[q[0]] = RaidArt.Crowd.new(G, q[1], RaidArt.skin(q[2], q[3]), q[4])
	var qd := QuadMesh.new(); qd.size = Vector2(2, 2); var dm := RaidArt.disc_mat(S); crowds["disc"] = RaidArt.Crowd.new(G, qd, dm, 150, false); crowds["disc"].mi.layers = 1 << (Gfx.MAIN_ONLY - 1); crowds["disc"].mat = dm
func hang_up(kind: String, n: int) -> void:
	while spares[kind].size() < n:
		var far := Transform3D(Basis.IDENTITY, Vector3(0, -400, 0)); var rig = An2Art.make(ab.G, far) if kind == "an2" else SaetbyolArt.make(ab.G, SaetbyolArt.S9 if kind == "s9" else SaetbyolArt.S4, far)
		ab.dress(rig, Color(0.30, 0.31, 0.22)); rig.root.visible = false; spares[kind].push_back(rig)
func _take(kind: String): 
	hang_up(kind, 1); var rig = spares[kind].pop_back(); rig.root.visible = true
	if kind == "an2": rig.door = 0.0; rig.blur = 1.0; rig.squat = Vector2(-0.10, -0.10); rig.mat.set_shader_parameter("dust", 0.0)
	else: rig.gear = 0.0; rig.blur = 1.0; rig.power = 0.8; rig.flex = SaetbyolArt.Rig.REST[0 if kind == "s4" else 1]
	if kind == "s9": rig.reload()
	return rig
func _put_back(f: Flyer) -> void:
	if f.rig != null: f.rig.root.visible = false; spares[f.kind].push_back(f.rig); f.rig = null
	if f.round != null: f.round.root.queue_free(); f.round = null

## the raid as it begins (with the stage, and each time it is begun again)
func begin(g) -> void:
	game = g; player = g.player; guns = g.guns; seat.player = player; seat.guns = guns; seat.game = g; clear(); R.seed = 2307; on = true; over = false; t = 0.0; wave = 0; wt = -3.0; rest = 0.0; _next = 0; _planes = 0; _queue.clear(); guard = GUARD; passed = 0; sent = 0; downed = {}; by_men = 0; crew_t = 4.0; said = {}
	hard = Store.mode() == "hard"; early = false; mode_now(); guns.sky = self; guns.proj.sky = self; seat.reset(); if ab.men != null: ab.men.begin()
	voice.begin(); ab.crew.aiming = true; ab.crew.load_up(true)
func mode_now() -> void: wide = 1.15 if hard else 1.4; pace = 0.8 if hard else 0.95; blow = 1.0 if hard else 0.85; help = 0.0 if hard else HELP
func clear() -> void:
	for f in list: _put_back(f)
	list.clear(); drops.clear(); crew_on = null; shot_to = null
	if shot != null: shot.root.queue_free(); shot = null
	for k: String in crowds: crowds[k].begin(); crowds[k].end()

## what the fight shows for the first time in its middle, drawn once now where nobody sees it (Fx.unseen), and what it is heard
## with read in: no picture and no shader has to be made ready as the first AN-2 comes over
func warm() -> Array:
	var what: Array = []; var out: Array = []; voice.warm()
	for k: String in spares:
		if spares[k].is_empty(): continue
		var r = spares[k][0]
		for m: MeshInstance3D in _looks(k, r): what.push_back([m.mesh, m, m.layers])
	what.append_array([[SaetbyolArt.round_mesh(), spares.s9[0].mi, spares.s9[0].mi.layers], [SingungArt.round_mesh(), ab.crew.mi, ab.crew.mi.layers]])
	for r in [SaetbyolArt.missile(ab.G), SingungArt.missile(ab.G)]: what.push_back([r.flame.mesh, r.flame, r.flame.layers]); r.root.queue_free()     # (and the fire each flies on: lit only as one is let go, which held that frame up)
	out = RhinoArt.tiny(what)
	for k: String in crowds:      # (the swarms: one of each, too small to see)
		var c: RaidArt.Crowd = crowds[k]; var mm := RaidArt.many(c.mm.mesh, 1, c.mm.use_custom_data); mm.set_instance_transform(0, Transform3D(Basis.from_scale(Vector3.ONE * 0.001), Vector3.ZERO))
		var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = c.mi.material_override; mi.layers = c.mi.layers; mi.custom_aabb = AABB(Vector3.ONE * -3000.0, Vector3.ONE * 6000.0); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; out.push_back(mi)
	return out

func _looks(kind: String, r) -> Array: return [r.mi, r.stand, r.whirl] + ([r.panes] if kind == "an2" else [])
## the kinds there are, and what comes when (NightRaid has its own)
func table() -> Dictionary: return KINDS
func all_told() -> int: return total()
## one of a kind only the night has
func _other(_f: Flyer, _dt: float) -> void: pass
## what you are told as you get out of the seat for the first time
func off_say() -> String: return "탄띠는 내려와 있어도 갈립니다 · 다른 발칸에 앉거나 새로 살 수 있습니다"
func bearing(deg: float) -> Vector3: return ab.off(deg)
## whether the gunners can see it at all (NightRaid: not in the dark)
func seen(_f) -> bool: return true
static func facing(d: Vector3, roll := 0.0) -> Basis:
	var z := d.normalized(); var x := Vector3.UP.cross(z); if x.length_squared() < 1e-6: x = Vector3.RIGHT
	x = x.normalized(); var b := Basis(x, z.cross(x), z); return b if roll == 0.0 else b * Basis(Vector3.BACK, roll)

# ---------------- a frame ----------------
func update(dt: float) -> void:
	if not on: return
	t += dt; alarm = maxf(0.0, alarm - dt)
	if co == null or co.leads: _waves(dt)
	else: co.clock(dt)
	for f in list.duplicate():
		if f.gone: continue   # (shot down since: out of the list below)
		f.t += dt; f.st += dt; f.flash = maxf(0.0, f.flash - dt * 7.0)
		match f.kind:
			"dart", "cross": _dart(f, dt)
			"hexa": _hexa(f, dt)
			"an2": _an2(f, dt)
			"s9": _s9(f, dt)
			"s4": _s4(f, dt)
			"msl": _msl(f, dt)
			"man": _man(f, dt)
			_: _other(f, dt)
		if co != null and not f.gone: co.after(f, dt)
	list = list.filter(func(f: Flyer) -> bool: return not f.gone)
	_bomblets(dt); _crew(dt); seat.update(dt); if ab.men != null: ab.men.step(dt, seat)
	voice.step(dt); _draw(); if guns.cam != null: seat.view(guns.cam)

func _waves(dt: float) -> void:
	if game.ended or over: return
	dt *= tempo(); wt += dt
	if wave >= WAVES.size(): return
	var W: Dictionary = plan[wave]; _named()
	while _next < W.list.size() and wt >= float(W.list[_next][0]) * pace:
		var e: Array = W.list[_next]; _next += 1
		for i in int(e[2]): _queue.push_back([wt + float(e[3]) * i, e[1], float(e[4]) + R.randf_range(-0.5, 0.5) * float(e[5])])
	for q: Array in _queue.duplicate(): if wt >= float(q[0]): _queue.erase(q); send(q[1], q[2])
	if _next >= W.list.size() and _queue.is_empty() and not list.any(func(f: Flyer) -> bool: return f.live and (f.counts or f.kind == "man" or f.kind == "msl")):
		rest += dt * eager(); if rest > 1.0: _breather()
		if wave == WAVES.size() - 1:
			if rest > 2.6 and not list.any(func(f: Flyer) -> bool: return f.state == "fall"): over = true; game.finish("기지를 지켜 냈습니다 · ")
		elif rest >= REST: rest = 0.0; wave += 1; wt = 0.0; _next = 0; _between()
	else: rest = 0.0
func _named() -> void:
	if wt >= 0.0 and _next == 0 and not said.has(wave): said[wave] = true; game.say_banner(WAVES[wave].name, WAVES[wave].sub, 3.4); voice.here("f1_siren" if wave == 0 else "f1_radio", 0.62 if wave == 0 else 0.42)
## between two waves: a medic, and what can be mended mended. (No belt out of nowhere, 1.110.0, the owner's: a fresh one takes its minute)
func _between() -> void:
	if co != null and co.leads: co.say(["wave", wave])
	if not player.out: player.hp = minf(player.max_hp, player.hp + 300.0)
	guard = minf(GUARD, guard + 6.0); game.say_feed("응급 처치를 받았습니다 · 체력 +300 · 기지 방어도 +6")
## the quiet begun: the time to change a belt that will not last through the next wave. The hired men do it by themselves; you are told, till you have done it once
func _breather() -> void:
	if wave >= WAVES.size() - 1: return
	for m: Mount in ab.posts: if m.owned and m.man != null and m.belt < Flak.BELT * SPARE: m.load_up()
	if early or said.has("lull%d" % wave) or not worn(): return
	said["lull%d" % wave] = true; game.say_hint("다음 파가 오기 전에 탄띠를 갈아 두면 안전합니다", 4.0)
## whether the gun you sit at has a belt that will not last through another wave (its button is lit then, in the quiet)
func worn() -> bool: return seat.on and seat.gun.reload_t <= 0.0 and seat.gun.belt < Flak.BELT * SPARE
var early := false        # (a belt changed in the quiet by yourself: you know)
## how fast the waves come on: at their own pace with every gun you could sit at loaded; a little more slowly while you shoot from one and another
## has its belt changed (so that a second gun is worth its price: with it and no slack at all a middling hand did no better than without)
func tempo() -> float:
	if co != null: return co.tempo()
	var k: float = SLACK[0]; var mine := false; var busy := false
	for m: Mount in ab.posts:
		if not m.owned: continue
		if m.reload_t > 0.0 or m.belt <= 0: busy = busy or m.man == null
		elif m.man == null: mine = true
		else: k = SLACK[1]
	return (SLACK[2] if busy else 1.0) if mine else k
## how fast the pause between two waves goes by: twice as fast when there is nothing to do in it, every gun of yours loaded and its belt as good as whole
func eager() -> float: return 2.0 if ab.posts.all(func(m: Mount) -> bool: return not m.owned or (m.reload_t <= 0.0 and m.belt > Flak.BELT * 0.85)) else 1.0
## s till the next wave comes, while there is nothing in the air (0: there is, or it is the last)
func lull() -> float: return maxf(0.0, REST - rest) / (tempo() * eager()) if on and not over and rest > 0.0 and wave < WAVES.size() - 1 else 0.0

func send(kind: String, deg: float) -> Flyer:
	var f := Flyer.new(); var K: Dictionary = KINDS[kind]; f.kind = kind; f.K = K; f.hp = K.hp; f.top = K.hp; f.r = K.r; f.heavy = K.get("heavy", false); f.weight = 1.0 if f.heavy else 0.0; f.counts = true; f.ph = R.randf() * TAU; f.side = 1.0 if R.randf() < 0.5 else -1.0; sent += 1
	var d := bearing(deg); f.at = d * float(K.from)
	match kind:
		"dart", "cross": f.alt = R.randf_range(70.0, 150.0); f.at.y = f.alt + 30.0; f.go("come"); _aim(f)
		"hexa": f.alt = R.randf_range(38.0, 52.0); f.at.y = f.alt; f.go("come"); _aim(f)
		"an2":
			_planes += 1; f.side = 1.0 if _planes % 2 == 1 else -1.0; f.alt = R.randf_range(72.0, 84.0); f.rig = _take(kind); f.at = AirbaseArt.A(-f.side * 1250.0, R.randf_range(-215.0, -165.0), f.alt); f.go("pass"); f.goal_at = AirbaseArt.A(f.side * 900.0, AirbaseArt.uv(f.at).y, f.alt); f.n = MEN
		"s9": f.alt = R.randf_range(250.0, 320.0); f.at.y = f.alt; f.rig = _take(kind); f.go("run"); f.goal_at = Vector3(0, f.alt, 0); f.n = 8
		"s4": f.alt = 600.0; f.at.y = f.alt; f.rig = _take(kind); f.go("round")
	f.vel = (f.goal_at - f.at).normalized() * float(K.v) if kind != "s4" else -d * float(K.v); f.b = facing(f.vel); list.push_back(f)
	if co != null: co.born(f)
	return f

## how pressed the base is, for the music: 0 between the waves, 1 as they come, 2 as they swarm, in the last wave, with the base nearly gone
func mood() -> float:
	if not on or over or game.ended: return 0.0
	var n := 0
	for f in list: if f.live and f.at.distance_to(player.pos) < 1000.0: n += 2 if f.heavy else 1
	if n == 0: return 0.0
	return minf(2.0, 1.0 + clampf((n - 4) / 6.0, 0.0, 1.0) + (0.5 if wave == WAVES.size() - 1 else 0.0) + (0.6 if guard < 35.0 else 0.0))

## what it is sent at: a building that stands, the gun, or something already burnt if nothing does
func _aim(f: Flyer) -> void:
	if co != null and not co.leads: return      # (as the host's copy says: "turn")
	var you := (0.16 if not hard else 0.26) if f.kind != "hexa" else 0.10; var up: Array = ab.assets.filter(func(a: Dictionary) -> bool: return not a.down)
	f.at_you = R.randf() < you or up.is_empty()
	if f.at_you:
		f.goal = null; if co != null: f.you = co.pick()
		f.goal_at = _eye(f) if ab.gun != null else Vector3(0, 16, 0)
	else: f.goal = up[R.randi() % up.size()]; f.goal_at = f.goal.at + Vector3(R.randf_range(-3, 3), float(f.goal.mid) * R.randf_range(0.7, 1.0), R.randf_range(-3, 3))
	if co != null and f.id > 0: co.turned(f)

## the eye of whom it goes for: you, or whichever of you it is (협동)
func _eye(f: Flyer) -> Vector3: return seat.you() if co == null else co.eye(f.you)

func _to(f: Flyer, want: Vector3, rate: float, dt: float, bank := 0.0) -> void:
	var v0 := f.vel; f.vel = f.vel.lerp(want, 1.0 - exp(-dt * rate)); f.at += f.vel * dt; var side := Vector3.UP.cross(f.vel.normalized()); var lean := clampf(-(f.vel - v0).dot(side) / maxf(dt, 1e-4) * bank, -0.9, 0.9); f.roll = lerpf(f.roll, lean, 1.0 - exp(-dt * 5.0)); f.b = facing(f.vel, -f.roll)

func _dart(f: Flyer, dt: float) -> void:
	if f.goal != null and f.goal.down and f.state == "come" and f.st > 1.0: _aim(f)
	var to := f.goal_at - f.at; var flat := Vector2(to.x, to.z).length(); var v := float(f.K.v) * (1.0 if hard else 0.88)
	if f.state == "come":
		var ahead := Vector3(to.x, 0, to.z).normalized(); var w := sin(f.t * (0.9 if f.kind == "dart" else 1.7) + f.ph) * (0.16 if f.kind == "dart" else 0.34)
		_to(f, (ahead + ahead.cross(Vector3.UP) * w + Vector3.UP * clampf((f.alt + sin(f.t * 0.7 + f.ph) * 9.0 - f.at.y) / 60.0, -0.3, 0.3)).normalized() * v, 2.2, dt, 0.035)
		if flat < 210.0 + f.alt: f.go("dive")
	else:
		if f.at_you: f.goal_at = f.goal_at.move_toward(_eye(f), CHASE * dt)
		_to(f, to.normalized() * float(f.K.dive) * (1.0 if hard else 0.86), 2.6, dt, 0.02)
	if to.length() < 4.5 or f.at.y < maxf(0.4, ab.lay(f.at.x, f.at.z)): _landed(f)
## it got through: what it struck, and what that costs
func _landed(f: Flyer) -> void:
	f.live = false; f.gone = true; if f.counts: passed += 1
	if co != null: co.landed(f)
	var by := f.at.distance_to(seat.you())      # (on your feet you may have got out of its way: half as hard at 6 m, nothing at 9)
	if f.at_you and by < 9.0: ab.boom.burst(f.at + (f.at - seat.you()).normalized() * 3.0, f.vel * 0.1, 1.15, AirbaseArt.HILL); _you(float(f.K.dmg) * (1.0 - smoothstep(4.0, 9.0, by)), f.at)      # (in the air before you: no earth, no pillar of smoke to stand before your eyes)
	elif f.at_you: ab.boom.burst(f.at, f.vel * 0.1, 1.15, AirbaseArt.HILL)
	else: ab.boom.bomb(f.at, 1.0, 0.0, 1.0, RICH)
	_cost(float(f.K.guard), f.at, float(f.K.asset)); voice.far("f1_boom", 1.0, f.at); player.shake = maxf(player.shake, clampf(60.0 / maxf(20.0, f.at.distance_to(player.pos)), 0.05, 0.5))
func _cost(n: float, p: Vector3, asset: float) -> void:
	if co != null and (not co.leads or co.broke): return      # (what the base loses the host's copy says: "cost"; and nothing more while it lies fallen)
	var up := list.any(func(o: Flyer) -> bool: return o.kind == "s4" and o.live); var k := blow * (LED if up else 1.0) / (co.many * co.many if co != null else 1.0); lose(maxf(0.0, guard - n * k), p, asset * k)
	if co != null: co.cost(p, asset * k)
	elif guard <= 0.0 and not game.ended: game.over("breach")
func lose(left: float, p: Vector3, asset: float) -> void:
	guard = left; alarm = 1.0; var a = ab.harm(p, asset, 6.0)
	if a != null: if a.down and not said.has("down" + a.k): said["down" + a.k] = true; game.say_red(str(a.n) + (" 파괴됨" if a.k != "fuel" else " 폭발"))
func _you(dmg: float, from: Vector3) -> void: player.hurt(dmg * blow, from, "body")
## a coin used (Game.revive): every gun of yours cold and with a full belt, those about to strike thrown up and off; and the base, if it was that which had
## fallen, holding a while longer
func revived(fallen: bool) -> void:
	if co != null: co.again(); return
	for m in ab.posts: m.fill()
	if fallen: guard = maxf(guard, 45.0)
	shove(player.pos)
func shove(p: Vector3) -> void:
	for f in list: if f.live and not f.heavy and f.kind != "man" and f.at.distance_to(p) < 260.0: var out := f.at - p; out.y = 0.0; out = out.normalized() if out.length() > 0.1 else Vector3.FORWARD; f.vel = out * 60.0 + Vector3(0, 26.0, 0); f.at += out * 40.0; if f.state == "dive": f.go("come")
## the stage left: nothing of it held any more
func gone() -> void:
	if guns != null: guns.sky = null; guns.proj.sky = null
	on = false; voice.gone(); list.clear(); drops.clear(); spares = {}; crowds = {}; crew_on = null; shot_to = null; shot = null; ab = null; game = null; player = null; guns = null; co = null; seat.gone(); seat = null

func _hexa(f: Flyer, dt: float) -> void:
	if f.goal != null and f.goal.down and f.st > 1.5: _aim(f); f.go("come")
	var over_it := Vector3(f.goal_at.x, 0, f.goal_at.z) + Vector3(sin(f.t * 0.5 + f.ph) * 7.0, f.goal_at.y + f.alt * (0.62 if f.state == "over" else 1.0), cos(f.t * 0.43 + f.ph) * 7.0); var to := over_it - f.at; var flat := Vector2(to.x, to.z).length()
	var want := Vector3(to.x, 0, to.z).normalized() * minf(float(f.K.v) * (1.0 if hard else 0.88), flat * 0.9) + Vector3.UP * clampf(to.y * 0.5, -6.0, 6.0); var v0 := f.vel; f.vel = f.vel.lerp(want, 1.0 - exp(-dt * 1.6)); f.at += f.vel * dt
	var acc := (f.vel - v0) / maxf(dt, 1e-4) * 0.045 + f.vel * 0.014; var y := atan2(to.x, to.z) if flat > 14.0 else atan2(f.b.z.x, f.b.z.z); var by := Basis(Vector3.UP, lerp_angle(atan2(f.b.z.x, f.b.z.z), y, 1.0 - exp(-dt * 2.0)))
	f.b = Basis(Vector3(acc.z, 0, -acc.x).normalized() if acc.length() > 0.01 else Vector3.RIGHT, clampf(Vector2(acc.x, acc.z).length(), 0.0, 0.45)) * by
	if f.state == "come" and flat < 12.0: f.go("over"); f.burst = 1.4
	elif f.state == "over":
		f.burst -= dt
		if f.burst <= 0.0: f.burst = OVER_T[0] if hard else OVER_T[1]; drops.push_back({"at": f.at + f.b * Vector3(0, -0.30, 0), "vel": f.vel * 0.8, "you": f.at_you, "K": f.K}); f.n += 1; voice.far("f1_drop", 0.8, f.at)
func _bomblets(dt: float) -> void:
	for d: Dictionary in drops.duplicate():
		d.vel.y -= 9.8 * dt; d.at += d.vel * dt; var roof: float = ab.lay(d.at.x, d.at.z)
		for a: Dictionary in ab.assets: if not a.down and Vector2(d.at.x - a.at.x, d.at.z - a.at.z).length() < float(a.r): roof = maxf(roof, float(a.h) * 0.8)
		if d.at.y <= roof + 0.2:
			drops.erase(d); ab.boom.bomb(d.at, 0.5, 0.0, 1.0, RICH); voice.far("f1_boom", 0.55, d.at); if d.you: if d.at.distance_to(seat.you()) < 9.0: _you(float(d.K.dmg), d.at)
			_cost(float(d.K.guard), d.at, float(d.K.asset))

## the AN-2: along the field, two men out at each of three places, round again behind the hills, till it is shot down
func _an2(f: Flyer, dt: float) -> void:
	if f.state == "fall": _fall(f, dt); return
	var to := f.goal_at - f.at; var here := AirbaseArt.uv(f.at); var v := float(f.K.v) * (1.0 if hard else 0.9); var turn := 0.0
	var head := atan2(f.vel.x, f.vel.z); var want := atan2(to.x, to.z); var d := wrapf(want - head, -PI, PI); turn = clampf(d * 0.9, -0.24, 0.24); head += turn * dt
	f.vel = Vector3(sin(head), clampf((f.alt - f.at.y) * 0.05, -0.12, 0.12), cos(head)) * v; f.at += f.vel * dt; f.roll = lerpf(f.roll, turn * 1.9, 1.0 - exp(-dt * 1.6)); f.b = facing(f.vel, -f.roll) * Basis(Vector3.RIGHT, 0.02 * sin(f.t * 0.7))
	if Vector2(to.x, to.z).length() < 90.0 and (co == null or co.leads):
		if f.state == "pass": f.go("turn"); f.goal_at = AirbaseArt.A(f.side * 1050.0, 330.0 if R.randf() < 0.5 else -560.0, f.alt)
		else: f.side = -f.side; f.go("pass"); f.goal_at = AirbaseArt.A(f.side * 900.0, R.randf_range(-215.0, -165.0), f.alt)
		if co != null: co.way(f)
	var along := here.x * f.side; var rig = f.rig; var out := f.state == "pass" and f.n > 0 and along > -330.0 and along < 190.0; rig.door = move_toward(rig.door, 1.0 if out else 0.0, dt * 0.8)
	if out and rig.door > 0.95:
		var mark := -170.0 + 125.0 * int((MEN - f.n) / 2.0)      # two at each place, half a second apart
		if along > mark: f.burst -= dt; if f.burst <= 0.0: _jump(f); f.burst = 0.55
	_strafe(f, dt); rig.ail = -turn * 40.0; rig.rud = turn * 25.0; _pose(f, dt)
func _jump(f: Flyer) -> void:
	if co != null and not co.leads: return
	f.n -= 1; var m := Flyer.new(); m.kind = "man"; m.K = KINDS.man; m.hp = 1.0; m.top = 1.0; m.r = m.K.r; m.at = f.rig.sill() + Vector3(0, -0.6, 0); m.vel = f.vel * 0.7; m.ph = R.randf() * TAU; m.go("out"); m.b = Basis(Vector3.UP, R.randf() * TAU); list.push_back(m)
	if co != null: co.born(m, f)
	_jumped()
func _jumped() -> void:
	if not said.has("men"): said["men"] = true; game.say_hint("낙하산병은 땅에 닿으면 건물에 폭약을 붙입니다", 3.0)
## its two side guns on the seat as it goes by
func _strafe(f: Flyer, dt: float) -> void:
	var e := _eye(f); var l := f.b.inverse() * (e - f.at); var i := 0 if l.x > 0.0 else 1; var far := f.at.distance_to(e); var sd := 1.0 if i == 0 else -1.0; var round_ := rad_to_deg(atan2(-l.z, l.x * sd)); var up := rad_to_deg(atan2(l.y, Vector2(l.x, l.z).length()))
	for j in 2: var g: Vector3 = f.rig.gun[j]; var on_you: bool = j == i and far < 460.0; f.rig.gun[j] = Vector3(lerpf(g.x, clampf(round_, -55.0, 55.0) if on_you else 0.0, 1.0 - exp(-dt * 5.0)), lerpf(g.y, clampf(up, -38.0, 25.0) if on_you else 0.0, 1.0 - exp(-dt * 5.0)), g.z * exp(-dt * 30.0))
	f.smoke -= dt; if far > 400.0 or absf(round_) > 55.0 or game.ended: return
	f.ph += dt; if fmod(f.ph, 2.3) > 0.85 or f.smoke > 0.0: return      # bursts, with pauses
	f.smoke = 0.085; var m: Vector3 = f.rig.mouth(i); var hit := R.randf() < (0.10 if hard else 0.06); var at := e + Vector3(R.randf_range(-5, 5), R.randf_range(-3, 3), R.randf_range(-5, 5)) * (0.0 if hit else 1.0); var d := (at - m).normalized()
	seat.theirs(m, d, 420.0, minf(1.2, m.distance_to(at) / 420.0 + 0.10)); ab.boom.glow_at(m, f.vel, 0.05, 0.9, 0.2, AirBoom.FLASH); f.rig.gun[i].z = 0.05; voice.far("f1_theirs", 0.8, m); if hit and (co == null or f.you == co.me): _you(STRAFE, m)

func _pose(f: Flyer, dt: float) -> void: f.rig.spin = fposmod(f.rig.spin + dt * 2200.0, 360.0); f.rig.root.global_transform = Transform3D(f.b, f.at); f.rig.pose()

## the 샛별-9: toward the base, two missiles away, round and out again; its eight gone, it leaves
func _s9(f: Flyer, dt: float) -> void:
	if f.state == "fall": _fall(f, dt); return
	var to := f.goal_at - f.at; var flat := Vector2(to.x, to.z).length(); var head := atan2(f.vel.x, f.vel.z); var d := wrapf(atan2(to.x, to.z) - head, -PI, PI); var turn := clampf(d * 0.8, -0.26, 0.26); head += turn * dt; var v := float(f.K.v) * (1.0 if hard else 0.9)
	f.vel = Vector3(sin(head), clampf((f.alt - f.at.y) * 0.03, -0.12, 0.12), cos(head)) * v; f.at += f.vel * dt; f.roll = lerpf(f.roll, turn * 2.4, 1.0 - exp(-dt * 1.4)); f.b = facing(f.vel, -f.roll)
	if f.state == "run":
		if flat < 1080.0 and flat > 640.0 and absf(d) < 0.45: f.burst -= dt; if f.burst <= 0.0 and f.n > 0: f.burst = 2.0; _loose(f)
		if flat < 640.0 and (co == null or co.leads):
			f.go("out"); f.goal_at = (Vector3(f.at.x, 0, f.at.z).normalized().rotated(Vector3.UP, f.side * R.randf_range(0.7, 1.3)) * ROUND_S9) + Vector3(0, f.alt, 0)
			if co != null: co.way(f)
	elif (flat < 320.0 or f.at.length() > ROUND_S9 - 50.0) and (co == null or co.leads):
		if f.n > 0: f.go("run"); f.goal_at = Vector3(0, f.alt, 0); f.burst = 0.0
		elif f.state != "leave": f.go("leave"); f.goal_at = f.at.normalized() * 6000.0; f.goal_at.y = f.alt
		elif f.at.length() > 2400.0: _left(f); return
		if co != null and f.st == 0.0: co.way(f)
	f.rig.ail = turn * 40.0; f.rig.pan = lerpf(f.rig.pan, clampf(rad_to_deg(-d), -60.0, 60.0), dt); f.rig.tilt = 30.0; _pose(f, dt)
func _left(f: Flyer) -> void:
	f.live = false; f.gone = true; passed += 1; _put_back(f); game.say_red("샛별-9가 빠져나갔습니다")
	if co != null and co.leads: co.say(["left", f.id])
func _loose(f: Flyer) -> void:
	if co != null and not co.leads: return
	var m := missile(f); _aim(m); list.push_back(m)
	if co != null: co.born(m, f)
	_loosed(m)
## one of its missiles, off its pylon (협동: from one that is no more on this copy, f null, one like it)
func missile(f: Flyer) -> Flyer:
	var m := Flyer.new(); m.kind = "msl"; m.K = table().msl; m.hp = 1.0; m.top = 1.0; m.r = m.K.r; m.go("fly")
	if f == null: m.round = SaetbyolArt.missile(ab.G)
	else: f.n -= 1; m.round = f.rig.launch(ab.G); m.at = m.round.root.global_position; m.vel = f.vel; m.b = f.b
	m.round.burn(1.0); return m
func _loosed(m: Flyer) -> void:
	voice.far("f1_launch", 1.4, m.at)
	if not said.has("msl"): said["msl"] = true; game.say_hint("미사일이 옵니다 · 빨간 표시를 쏘아 떨어뜨리세요", 3.0)
func _msl(f: Flyer, dt: float) -> void:
	var to := f.goal_at - f.at; var sp := lerpf(78.0, float(f.K.v) * (1.0 if hard else 0.82), smoothstep(0.0, 2.0, f.st)); var want := to.normalized() * sp + Vector3(sin(f.t * 5.0 + f.ph), cos(f.t * 4.3), 0) * 2.0; if f.st < 0.4: want = f.vel
	f.vel = f.vel.lerp(want, 1.0 - exp(-dt * 2.4)); f.at += f.vel * dt; f.b = facing(f.vel); f.round.root.global_transform = Transform3D(f.b.scaled(Vector3.ONE * grow(f.at)), f.at); f.round.burn(0.8 + 0.2 * sin(f.t * 60.0))
	f.smoke += f.vel.length() * dt
	while f.smoke > 5.0: f.smoke -= 5.0; ab.boom.trail(f.round.tail() - f.vel.normalized() * f.smoke, 0.75, 3.2)
	if to.length() < 5.0 or f.at.y < maxf(0.3, ab.lay(f.at.x, f.at.z)): _landed(f); _put_back(f)

## the 샛별-4: round and round, high, out of an easy reach
func _s4(f: Flyer, dt: float) -> void:
	if f.state == "fall": _fall(f, dt); return
	var p := Vector3(f.at.x, 0, f.at.z); var rad := p.length(); var out := p / maxf(rad, 1.0); var tang := out.cross(Vector3.UP) * f.side; var want := (tang + out * clampf((ROUND - rad) / 260.0, -1.2, 0.8)).normalized()
	var head := atan2(f.vel.x, f.vel.z); var turn := clampf(wrapf(atan2(want.x, want.z) - head, -PI, PI) * 0.6, -0.16, 0.16); head += turn * dt; f.vel = Vector3(sin(head), clampf((f.alt - f.at.y) * 0.02, -0.06, 0.06), cos(head)) * float(f.K.v); f.at += f.vel * dt; f.roll = lerpf(f.roll, turn * 2.6, 1.0 - exp(-dt * 0.9)); f.b = facing(f.vel, -f.roll); f.rig.ail = turn * 30.0; _pose(f, dt)

## a man: out of the door, his parachute open, down, up and running to a building, the charge set
func _man(f: Flyer, dt: float) -> void:
	var g := maxf(0.0, ab.lay(f.at.x, f.at.z))
	match f.state:
		"out": f.vel = f.vel.lerp(Vector3(0, -16.0, 0), 1.0 - exp(-dt * 1.2)); f.at += f.vel * dt; if f.st > 1.0: f.go("hang"); voice.far("f1_chute", 0.9, f.at)
		"hang":
			f.vel = f.vel.lerp(WIND + Vector3(0, -5.4, 0), 1.0 - exp(-dt * 1.8)); f.at += f.vel * dt; f.b = Basis(Vector3.UP, atan2(f.b.z.x, f.b.z.z)) * Basis(Vector3.RIGHT, sin(f.t * 1.3 + f.ph) * 0.12)
			if f.at.y <= g + 0.05: f.at.y = g; f.go("down"); f.vel = Vector3.ZERO; var up: Array = ab.assets.filter(func(a: Dictionary) -> bool: return not a.down); f.goal = null; for a: Dictionary in up: if f.goal == null or f.at.distance_to(a.at) < f.at.distance_to(f.goal.at): f.goal = a
		"down": if f.st > 1.1: f.go("run")
		"run":
			if f.goal == null or f.goal.down: f.goal = null; for a: Dictionary in ab.assets: if not a.down and (f.goal == null or f.at.distance_to(a.at) < f.at.distance_to(f.goal.at)): f.goal = a
			var to: Vector3 = (f.goal.at if f.goal != null else Vector3.ZERO) - f.at; to.y = 0.0; f.vel = to.normalized() * float(f.K.v) * (1.0 if hard else 0.85); f.at += f.vel * dt; f.at.y = maxf(0.0, ab.lay(f.at.x, f.at.z)); f.b = facing(f.vel); f.ph += dt * 10.5
			if to.length() < (float(f.goal.r) if f.goal != null else 30.0) + 2.5: f.go("set"); f.vel = Vector3.ZERO
		"set":
			if f.st > 2.8: f.live = false; f.gone = true; ab.boom.bomb(f.at + Vector3(0, 1, 0), 1.3); voice.far("f1_boom", 1.0, f.at); _cost(float(f.K.guard), f.at, float(f.K.asset))
		"shot": f.at.y = maxf(g, f.at.y - (14.0 if f.n == 0 else 0.0) * dt); f.fade = 1.0 - smoothstep(1.2, 2.2, f.st); if f.st > 2.2: f.gone = true

## falling: trailing fire and smoke, down till it strikes
func _fall(f: Flyer, dt: float) -> void:
	f.vel.y -= (5.5 if f.kind != "s4" else 7.0) * dt; f.vel.x *= exp(-dt * 0.10); f.vel.z *= exp(-dt * 0.10); f.at += f.vel * dt; f.roll += dt * f.side * (0.5 + f.st * 0.22); f.b = Basis(f.b.orthonormalized().get_rotation_quaternion().slerp(facing(f.vel, f.roll).orthonormalized().get_rotation_quaternion(), 1.0 - exp(-dt * 1.3))); f.smoke += dt; var big: float = f.K.big
	while f.smoke > 0.045: f.smoke -= 0.045; ab.boom.soft_at(f.at - f.vel * f.smoke + Vector3(R.randf_range(-1, 1), R.randf_range(-0.5, 0.5), R.randf_range(-1, 1)) * big * 0.4, f.vel * 0.12, R.randf_range(3.5, 5.5), big * 0.62, 2.1, AirBoom.SMOKE); if R.randf() < 0.6: ab.boom.soft_at(f.at, f.vel * 0.55, 0.45, big * 0.5, 0.6, AirBoom.FIRE)
	if f.kind != "an2": f.rig.power = 0.1
	_pose(f, dt); var g := ab.lay(f.at.x, f.at.z); var sea := ab.wet(f.at)
	if f.at.y > maxf(g, 0.0) + 1.0 and f.st < 16.0: return
	f.gone = true; _put_back(f); f.at.y = maxf(g, 0.0)
	if sea: for i in 4: ab.boom.splash(f.at + Vector3(R.randf_range(-6, 6), 0, R.randf_range(-6, 6)), 1.8)
	ab.boom.bomb(f.at, 0.9 if sea else 2.1); if not sea: ab.boom.burn("fall%d" % sent, f.at, 1.3)
	voice.far("f1_boom", 1.2, f.at)

# ---------------- what is shot at them ----------------
## a hit, yours (by 0) or the man's at gun `by`: true if that was the end of it. (협동: told to the others, and dealt again there)
func hit(f: Flyer, dmg: float, p: Vector3, by := 0) -> bool: return _hit(f, dmg, p, by) if co == null else co.hit(f, dmg, p, by)
func _hit(f: Flyer, dmg: float, p: Vector3, by := 0) -> bool:
	if not f.live: return false
	f.hp -= dmg; f.flash = 1.0; if f.hp > 0.0: ab.boom.spark(p, f.vel); voice.far("f1_clank", 1.1, p); return false
	f.live = false; downed[f.kind] = int(downed.get(f.kind, 0)) + 1; if by > 0 and f.counts: by_men += 1
	if f.heavy: f.go("fall"); ab.boom.burst(f.at, f.vel, 2.2); f.flash = 0.0
	elif f.kind == "man": f.n = 1 if f.state in ["run", "set", "down"] else 0; f.go("shot")
	else: f.gone = true; ab.boom.burst(f.at, f.vel, float(f.K.big), 0.0); _put_back(f)
	if f.kind != "man": voice.far("f1_burst" if not f.heavy else "f1_boom", 1.0, f.at)
	game.raid_kill(str(f.K.name), int(f.K.pay), f.heavy, f.counts, by); return true
## a shell on the ground: the men near it
func splash(p: Vector3, r: float, by := 0) -> void:
	for f in list: if f.live and f.kind == "man" and f.at.distance_to(p) < r: seat.struck(f, 1.0, f.at, by)
# (with your own gun in hand, on your feet: Guns.sky)
## the nearest of them a shot from o along d meets within `far`: {f, t}, or null
func ray(o: Vector3, d: Vector3, far: float) -> Variant:
	var best = null; var b := far
	for f in list:
		if not f.live: continue
		var to := f.at - o; var t := to.dot(d); if t < 0.0 or t > b: continue
		if (to - d * t).length() <= girth(f): b = t; best = f
	return {"f": best, "t": b} if best != null else null
## the way to the one of them nearest the way you aim, within `ang` of it: where a finger's shot, or 자동 사격's, goes; or null
func assist(o: Vector3, d: Vector3, ang: float, far: float) -> Variant:
	var best = null; var b := ang
	for f in list:
		if not f.live or f.at.distance_to(o) > far: continue
		var a := d.angle_to(f.at - o); if a < b: b = a; best = (f.at - o).normalized()
	return best
## struck by a hand gun: true if that was the end of it
func by_hand(f: Flyer, dmg: float, p: Vector3) -> bool: return hit(f, dmg * HAND, p)
## whom the next rocket goes after: the one nearest the way you look, within `ang` of it and `far`, nothing in between; or null
func lock(o: Vector3, d: Vector3, ang: float, far: float) -> Flyer:
	var best: Flyer = null; var b := ang
	for f in list:
		var to := f.at - o; var l := to.length()
		if not f.live or l < 2.5 or l > far: continue
		var a := d.angle_to(to); if a < b and Phys.line_of_sight(o, f.at): b = a; best = f
	return best
## who has this point (a rocket, a grenade) in him, or null
func touched(p: Vector3) -> Flyer:
	for f in list: if f.live and f.at.distance_to(p) < girth(f): return f
	return null
## something of yours bursting at c: `own` to the one it struck, `dmg` at the middle and a third of it at `r` to the others. 0 nobody, 1 struck, 2 the end of one
func blast(c: Vector3, r: float, dmg: float, met: Flyer = null, own := 0.0) -> int:
	var n := 0
	for f: Flyer in list.duplicate():
		if not f.live: continue
		var d := maxf(0.0, f.at.distance_to(c) - f.r); if f != met and d > r: continue
		n = maxi(n, 2 if hit(f, (own if f == met else dmg * (1.0 - 0.65 * d / r)) * BLAST, f.at) else 1)
	return n

## the Singung's two. Asked (F), they turn on the big one nearest where you look, and fire when they have it
func can_call() -> bool: return crew_t <= 0.0 and crew_on == null and shot == null and pointed() != null
func pointed() -> Flyer:
	var best: Flyer = null; var a0 := 9.0; var look := Flak.dir(player.yaw, player.pitch); var e := seat.you()
	for f in list: if f.live and f.heavy and f.at.distance_to(e) < 1900.0: var a := look.angle_to(f.at - e); if a < a0: a0 = a; best = f
	return best
func call_crew() -> bool:
	if not can_call():
		game.say_hint("신궁 재장전 중 · %d초" % ceili(crew_t) if crew_t > 0.0 else ("신궁이 이미 쏘고 있습니다" if crew_on != null or shot != null else "신궁이 노릴 큰 표적이 없습니다"), 1.4); Snd.play("empty"); return false
	if co != null: co.call_crew(pointed())
	else: crew_at(pointed())
	return true
func crew_at(f: Flyer) -> void: crew_on = f; shot_t = 0.0; game.say_feed("신궁 · " + str(crew_on.K.name) + " 조준"); voice.here("f1_radio", 0.42)
func _crew(dt: float) -> void:
	var c := ab.crew; if c == null: return
	if crew_t > 0.0: crew_t -= dt; if crew_t <= 0.0: crew_t = 0.0; c.load_up(true); c.aiming = true
	if crew_on != null and not crew_on.live: crew_on = null
	var at := crew_on if crew_on != null else pointed(); c.glasses = crew_on == null; c.spot = at.at if at != null else Vector3.INF
	if at != null:
		var p := at.at + at.vel * (at.at.distance_to(c.root.global_position) / 520.0); var l: Vector3 = c.root.global_transform.affine_inverse() * p - Vector3(0, 1.3, 0); var ty := rad_to_deg(atan2(l.x, l.z)); var te := clampf(rad_to_deg(atan2(l.y, Vector2(l.x, l.z).length())), c.low + 4.0, c.high)
		var dy := wrapf(ty - c.turn, -180.0, 180.0); var sp := 75.0 if crew_on != null else 22.0; c.turn = wrapf(c.turn + clampf(dy * 3.0, -sp, sp) * dt, -180.0, 180.0); c.elev += clampf((te - c.elev) * 3.0, -40.0, 40.0) * dt
		if crew_on != null: shot_t += dt; if absf(dy) < 3.0 and shot_t > 0.9 and (co == null or co.leads): _fire_crew()
	if shot == null: return
	shot_t += dt; var live := shot_to != null and shot_to.live; var sp2 := lerpf(70.0, 540.0, smoothstep(0.0, 1.3, shot_t)); var d := shot_v.normalized()
	if live: var to := shot_to.at - shot_at; d = d.slerp((to + shot_to.vel * (to.length() / 540.0)).normalized(), 1.0 - exp(-dt * (4.0 if shot_t > 0.35 else 0.4)))
	shot_v = d * sp2; var was := shot_at; shot_at += shot_v * dt; shot.root.global_transform = Transform3D(facing(shot_v), shot_at); shot.burn(1.0 if shot_t < 2.6 else 0.3); var n := int(shot_at.distance_to(was) / clampf(shot_at.distance_to(seat.you()) * 0.045, 1.0, 6.0)) + 1      # (close together where it leaves from beside you: six metres apart they were balls in a row)
	for i in n: ab.boom.trail(was.lerp(shot_at, float(i) / n), 0.8, 4.0)
	if live and (shot_at.distance_to(shot_to.at) < shot_to.r + sp2 * dt):
		ab.boom.burst(shot_to.at, shot_to.vel, 1.8)
		if co == null or co.leads: seat.struck(shot_to, CREW_DMG * (1.0 if hard else 1.3), shot_at)
	elif shot_t > 6.0 or (not live and shot_t > 1.5): ab.boom.burst(shot_at, shot_v * 0.3, 0.8)
	else: return
	_shot_done()
func _shot_done() -> void: shot.root.queue_free(); shot = null; shot_to = null
func _fire_crew() -> void:
	var c := ab.crew; var m := c.muzzle(); shot = c.launch(); shot_to = crew_on; crew_on = null; shot_t = 0.0; shot_at = m.origin; shot_v = m.basis.z.normalized() * 60.0; crew_t = CREW_T * (1.0 if hard else 0.8); c.load_up(false)
	if shot.root.get_parent() == null: ab.G.add_child(shot.root)
	voice.far("f1_launch", 1.0, m.origin); ab.boom.soft_at(m.origin - m.basis.z * 1.6, -m.basis.z * 7.0, 1.6, 0.9, 2.2, AirBoom.TRAIL); game.say_feed("신궁 발사")
	if co != null and co.leads: co.say(["fire", shot_to.id if shot_to != null else 0])

## what a gun says of itself: yours, as you sit at it; another's only that its belt is in
func heard(what: String, m: Mount) -> void:
	var yours := seat.on and m == seat.gun
	match what:
		"belt":
			if yours: game.say_hint("탄띠를 갑니다 · 1분" + (" · 그동안 내려서 옆 발칸에 앉으세요" if ab.posts.any(func(q: Mount) -> bool: return q != m and q.owned and q.ready()) else " · 그동안 내려서 손에 든 총으로 싸우세요"), 3.4); voice.here("f1_belt", 0.42)
		"ready":
			voice.here("f1_ready", 0.42 if yours else 0.30); if not yours and m.by < 0: game.say_feed("%d번 발칸 · 새 탄띠를 걸었습니다" % m.n)
		"hot": if yours: game.say_hint("총열 과열 · 잠시 식히세요", 1.8); voice.here("f1_hot", 0.5)
		"cool": if yours: voice.here("f1_ready", 0.30)

# ---------------- drawn ----------------
## what is far off is drawn somewhat bigger than it is, so that you can see it (2.6 times at 600 m), and is as much easier to hit as
## it looks, or nearly (girth)
## how much brighter than its place's light it is shown (최종장2's night)
func lift(_f: Flyer) -> float: return 0.0
func grow(p: Vector3) -> float: return 1.0 + 1.6 * clampf((p.distance_to(player.pos) - 120.0) / 480.0, 0.0, 1.0)
func girth(f: Flyer) -> float: return f.r * wide * (1.0 if f.heavy else lerpf(1.0, grow(f.at), 0.5)) + 0.35
func _draw() -> void:
	for k: String in crowds: crowds[k].begin()
	var D: RaidArt.Crowd = crowds.disc; D.mat.set_shader_parameter("now", t)
	for f in list:
		match f.kind:
			"dart", "cross", "hexa":
				var x := Transform3D(f.b.scaled(Vector3.ONE * grow(f.at) * (1.15 if f.kind != "hexa" else 1.35)), f.at); crowds[f.kind].put(x, Color(f.flash, lift(f), 0, 1))
				for h: Array in (RaidArt.hubs() if f.kind == "hexa" else RaidArt.HUB[f.kind]): D.put(x * Transform3D((Basis(Vector3.RIGHT, PI / 2) if int(h[2]) == 1 else Basis.IDENTITY).scaled(Vector3.ONE * float(h[1])), h[0]))
				if f.kind == "hexa" and f.burst < 1.2: crowds.bomblet.put(x * Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, -0.24, -0.05)), Color(0, 0, 0, 1))
			"man":
				var s := 1.0 + clampf((f.at.distance_to(player.pos) - 110.0) / 400.0, 0.0, 0.6); var mode: float = {"out": 0.0, "hang": 0.0, "down": 3.0, "run": 1.0, "set": 3.0}.get(f.state, 2.0 * smoothstep(0.0, 0.4, f.st)); crowds.man.put(Transform3D(f.b.scaled(Vector3.ONE * s), f.at), Color(0, f.ph, mode, f.fade))
				var open := smoothstep(0.5, 1.2, f.t); var fold := 0.0 if f.state in ["out", "hang"] else (smoothstep(0.0, 0.9, f.st) if f.state == "down" or (f.state == "shot" and f.n == 0) else 1.0)
				if fold < 0.98 and open > 0.02: crowds.canopy.put(Transform3D(f.b * Basis.IDENTITY.scaled(Vector3(open * (1.0 - fold * 0.5), (0.4 + 0.6 * open) * (1.0 - fold * 0.75), open * (1.0 - fold * 0.5)) * s), f.at + WIND * fold), Color(0, 0, 0, minf(f.fade, 1.0 - smoothstep(0.6, 1.0, fold))))
	for d: Dictionary in drops: crowds.bomblet.put(Transform3D(facing(d.vel).scaled(Vector3.ONE * 1.5), d.at), Color(0, 0, 0, 1))
	for k: String in crowds: crowds[k].end()
