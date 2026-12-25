class_name FieldFilm
extends Node3D
## 최종장2's two films ((다음 버전)). "open", twenty-one seconds: the raid is over and the biplanes come back over the smoke, the whole base
## under their parachutes; the first of them down before the lens; two airmen shutting themselves up in the headquarters, a ring of
## rifles before its door; and you, in the Vulcan's seat still, its barrels going round on nothing: no belt is left. Down you climb, to
## the very spot, and the very look, the fight begins with. "close", thirteen: the flag over the tower and two of ours going over it,
## the two airmen saluting, and the sea to the north. Both are played in the stage itself, with the fight's own men about their own
## business (Skirmish; blind to you meanwhile). What the opening did with them is undone after it: the fight is begun anew as you are
## given the controls (Assault.opened), and so it is the same fight whether the film was watched or skipped.

const SUB := "남북전쟁의 첫 아침 · 07시 50분"
const WON := ["강릉 공군 기지", "되찾은 기지 · 08시 10분"]
## its music is laid on these (tools/airbase/music2.py's: the tests compare the two)
const CUTS := {"open": [0.0, 4.6, 8.6, 13.2, 21.0], "close": [0.0, 5.6, 9.0, 13.0]}
static func length(which := "open") -> float: return CUTS[which][-1]
## what is said, under the picture ({}: the hero): when, who, what
const SAID := {
	"open": [[0.7, "기지 방송", "적 수송기다! 공수부대가 기지 안으로 뛰어내린다!"], [9.0, "통신병", "여기는 작전본부! 완전히 포위됐다! 지원 바란다!"], [14.2, "소대장", "발칸은 탄이 바닥났다! {} 일병!"], [16.7, "소대장", "내려가서 작전본부를 구해라!"], [19.0, "{}", "예! 지금 내려갑니다!"]],
	"close": [[0.8, "기지 방송", "전 장병에게 알린다. 관제탑에 태극기가 올랐다."], [5.9, "의무병", "해냈습니다. 우리 기지입니다."], [9.3, "사령부", "잘 버텼다, 강릉. 이제 우리가 북으로 간다."]]}
## the shots: from a to b; the lens's eye, what it looks at and how wide, keyed in the film's seconds (GiantMoves.weigh), all in the
## world's metres. hand: how much it is held by hand; dip, out: s it takes to come from black, to go to it; fov -1: your own; men: the
## film's own two saluting are in it
const SHOTS := {
	"open": [
		{"a": 0.0, "b": 4.6, "dip": 1.0, "hand": 0.10, "eye": [[0.0, Vector3(118, 66, 226)], [4.6, Vector3(96, 60, 206)]], "to": [[0.0, Vector3(-22, 47, 40)], [4.6, Vector3(-26, 40, 46)]], "fov": [[0.0, 50.0], [4.6, 47.0]]},
		{"a": 4.6, "b": 8.6, "hand": 0.45, "eye": [[4.6, Vector3(-15.5, 1.15, 84.0)], [8.6, Vector3(-14.6, 1.25, 84.4)]], "to": [[4.6, Vector3(12, 15.0, 118)], [6.4, Vector3(4, 5.6, 100)], [8.6, Vector3(-6, 1.5, 96)]], "fov": [[4.6, 58.0], [8.6, 50.0]]},
		{"a": 8.6, "b": 13.2, "hand": 0.40, "eye": [[8.6, Vector3(-62.6, 1.95, 122.3)], [13.2, Vector3(-63.1, 1.85, 121.8)]], "to": [[8.6, Vector3(-65.6, 1.55, 110)], [13.2, Vector3(-66.0, 1.55, 110)]], "fov": [[8.6, 60.0], [13.2, 56.0]]},
		{"a": 13.2, "b": 21.0, "you": true, "hand": 0.10, "fov": [[13.2, -1.0]]}],
	"close": [
		{"a": 0.0, "b": 5.6, "dip": 0.7, "hand": 0.16, "eye": [[0.0, Vector3(-104.6, 1.5, -72.5)], [5.6, Vector3(-105.4, 1.6, -71.6)]], "to": [[0.0, Vector3(-111.6, 10.6, -64)], [3.4, Vector3(-111.4, 11.2, -64)], [4.6, Vector3(-108.5, 16.5, -66)], [5.6, Vector3(-105, 24, -90)]], "fov": [[0.0, 44.0], [5.6, 56.0]]},
		{"a": 5.6, "b": 9.0, "hand": 0.12, "men": true, "eye": [[5.6, Vector3(-113.4, 1.35, -62.9)], [9.0, Vector3(-113.0, 1.38, -63.0)]], "to": [[5.6, Vector3(-109.8, 1.62, -58.3)], [9.0, Vector3(-109.9, 1.62, -58.3)]], "fov": [[5.6, 34.0], [9.0, 31.0]]},
		{"a": 9.0, "b": 13.0, "out": 0.9, "hand": 0.08, "eye": [[9.0, Vector3(-96, 27.5, -52)], [13.0, Vector3(-97, 31.0, -56)]], "to": [[9.0, Vector3(-60, 22, -300)], [13.0, Vector3(-52, 34, -300)]], "fov": [[9.0, 52.0], [13.0, 47.0]]}]}
## who comes down before the lens: when he is down, where
const LAND := [[5.5, 1.5, 95.0], [6.2, -7.5, 92.5], [6.9, 9.5, 91.0], [7.8, -1.0, 99.5], [8.4, 14.0, 99.0], [9.6, 21.0, 92.0], [10.6, 6.0, 104.0], [11.6, 27.0, 101.0]]
## the biplanes in trail over the base: their way (yaw), where the first is as the film begins, how high, how far apart (m); each drops STICK, one every STEP m along the way from FROM on
const WAY := 0.20; const LEAD := Vector3(-24.0, 0.0, 78.0); const HIGH := 104.0; const TRAIL := 92.0; const FROM := -150.0; const STEP := 21.0; const STICK := 9; const SPEED := 52.0
## the airmen: from where, and to which side of the headquarters' door, just inside it
const RUNS := [[Vector2(-74.2, 112.6), Vector2(-66.9, 118.2)], [Vector2(-71.4, 113.8), Vector2(-63.5, 118.5)]]
## your way down from the seat, from OFF s on: when, where your eyes are (the first: the gun's own seat)
const OFF := 16.5

var which := "open"; var fd: Field; var fight: Assault; var cam: Camera3D; var player: Player; var en: Enemies; var proj: Proj
var t := 0.0; var shot := -1; var over := false; var lens: ColorRect = null; var line := ""; var black := 1.0; var white := 0.0; var flash_k := 1.0; var shake_k := 1.0; var phone := false; var fov0 := 75.0
var R := RandomNumberGenerator.new(); var _made := 0; var _clock := 0.0; var _saved: Array = []; var _shake := 0.0; var _spin := 0.0; var _was_f := false
var _sky: RaidArt.Crowd = null; var _men: RaidArt.Crowd = null; var _down: Array = []; var _planes: Array = []; var _voice: JetVoice = null; var _duo: Array = []; var _seat := Vector3.ZERO; var _end := Vector3.ZERO; var _look := Vector3.ZERO; var _yaw0 := 0.0; var _hid: Array = []

func begin(what: String, g: Game, c: Camera3D) -> void:      # (phone, flash_k and shake_k set before it)
	name = "FieldFilm"; which = what; fd = g.world.field; fight = fd.fight; cam = c; player = g.player; en = g.enemies; proj = g.proj; fov0 = c.fov; R.seed = 2420
	for k: String in ["fov", "near", "far", "global_transform"]: _saved.push_back([k, c.get(k)])
	fight.film = true; fight.sk.blind = true; _end = player.pos; _yaw0 = player.yaw
	if which == "close":      # (whoever of theirs still stood about: it is over)
		for e: Enemies.Foe in en.list:
			if e.g.visible: e.g.visible = false; _hid.push_back(e.g)
		if fight.mates.root != null: fight.mates.root.visible = false; _hid.push_back(fight.mates.root)
## the lens as it was. The fight is begun anew by Assault.opened, or by the next run
func end() -> void:
	for s: Array in _saved:
		if is_instance_valid(cam): cam.set(s[0], s[1])
	_saved.clear(); over = true; Snd.loop("f1_spin", 0.0); Snd.loop("f1_amb", 0.0)
	for q in _planes: fight._put_by(q)
	for q in _duo: q[0].gone()
	if fight != null and which == "close":
		for m: MeshInstance3D in fight.jets: if is_instance_valid(m): m.visible = false
		if fight.sk != null: fight.sk.blind = false
		fight.film = false; player.pos = _end
		for n in _hid: if is_instance_valid(n): n.visible = true
	if fd != null and fd.gun != null: var m: Mount = fd.posts[0]; m.yaw = 0.0; m.pitch = 0.0; m.spun = 0.0; m.show(0.0, false)
	_planes.clear(); _duo.clear(); _hid.clear(); _down.clear(); _sky = null; _men = null; _voice = null; fd = null; fight = null; player = null; en = null; proj = null; queue_free()

# ---------------- what is its own, made under the black ----------------
func _prepare() -> void:
	match [which, _made]:
		["open", 1]:
			_sky = RaidArt.Crowd.new(self, RaidArt.canopy(), RaidArt.skin(false, true), 3 * STICK); _men = RaidArt.Crowd.new(self, RaidArt.man(), RaidArt.skin(true), 3 * STICK)
			for p in 3:
				for j in STICK: _down.push_back([p, FROM + STEP * j + R.randf_range(-3.0, 3.0), R.randf_range(-6.0, 6.0), R.randf() * TAU, R.randf_range(4.7, 5.6)])
			for i in 3: var rig = fight.spare.pop_back() if not fight.spare.is_empty() else fight._an2(); rig.root.visible = true; _planes.push_back(rig)
		["open", 2], ["open", 3]:      # (the first of them that you see from near by are the fight's own kind of man)
			var s: Skirmish.Squad = _squad(); var from := 0 if _made == 2 else LAND.size() / 2
			for i in range(from, LAND.size() if from > 0 else LAND.size() / 2):
				var q: Array = LAND[i]; var T: float = q[0]; var p := fight.sk.ways.open_at(Vector2(q[1], q[2])); var m := fight.sk.put(s, "para" if i != 4 else "para_mg", p.x + 1.1 * T, p.y - 0.7 * T, {"y": Covers.foot(p) + 5.4 * T, "yaw": 0.7 + 0.5 * R.randf_range(-1.0, 1.0), "hang": true}); m.drift = Vector3(-1.1, 0, 0.7)
		["open", 4]:
			for m: Skirmish.Man in fight.squads.inside.men: m.e.pos.x += 900.0      # (theirs are not in the house yet: well out of sight till the fight is begun anew)
			_voice = JetVoice.new(0, "a2"); Snd.hum_ready()
			for nm: String in heard():
				for st: AudioStream in Snd.takes(nm):
					if OS.has_feature("web") and not AudioServer.is_stream_registered_as_sample(st): AudioServer.register_stream_as_sample(st)
			var m: Mount = fd.posts[0]; m.yaw = PI - 0.62; m.pitch = 0.16; m.show(0.0, false); _seat = m.eye()
		["close", 1]:
			fight.flag_up = 1.0; fight.flag.visible = true; fight.flag.position.y = 11.6      # (as you hoisted it)
			for i in 2:
				var n := Node3D.new(); n.name = "Airman%d" % i; add_child(n); var r := TrooperArt.make(n, "airman"); r.around(fd._col("horizon"), fd._col("zenith"), Color(0.30, 0.29, 0.24)); r.wear(["helmet"])
				var p := Vector3([-110.25, -109.0][i], 0.0, [-58.7, -58.0][i]); p.y = Covers.foot(Vector2(p.x, p.z)); r.pos = p; r.last = p; r.yaw = atan2(-112.0 - p.x, -64.0 - p.z); r.act = "bare"; r.mark = Vector3(-112, 10.0, -64); _duo.push_back([r, n])
				r.ground = func(x: float, z: float) -> float: return Covers.foot(Vector2(x, z))
func _squad() -> Skirmish.Squad:
	for s in fight.sk.squads: if s.name == "film": return s
	var q := fight.sk.squad("film", 4.0, 98.0, 40.0); q.mode = "siege"; q.siege = Vector3(-66, 2.2, 115.6); return q
static func heard() -> Array: return ["f1_radio", "f1_siren", "f1_chute", "f1_spin", "f1_clank", "f1_sit", "f1_amb", "f1_far", "thud", "far_rifle"]

# ---------------- the running of it ----------------
## a frame of it; true once it is over
func step(dt: float) -> bool:
	if over: return true
	if _made < 5: _made += 1; _prepare(); return false
	var was := t; t += dt; _clock += dt; var SH: Array = SHOTS[which]
	if shot < 0: _cut_to(0)
	while shot + 1 < SH.size() and t >= float(SH[shot + 1].a): _cut_to(shot + 1)
	if t >= length(which): black = 1.0; over = true; return true
	var S: Dictionary = SH[shot]; _events(was, t); _camera(S, dt)
	# the fight's own men go on about their business, seen from where the lens is
	player.pos = cam.global_position - Vector3(0, Player.EYE, 0); player.invuln = 1e9; player.vel = Vector3.ZERO; Snd.listener = cam.global_position
	fd.update(dt)
	if which == "open":
		en.update(dt, _clock); proj.update(dt); _drop(dt)
		for e: Enemies.Foe in en.list: if e.bar != null: e.bar.visible = false      # (nobody's health hangs over him in a film)
	else: _home(dt)
	black = clampf(1.0 - (t - float(S.a)) / float(S.dip), 0.0, 1.0) if S.has("dip") else 0.0
	if S.has("out"): black = maxf(black, clampf((t - (float(S.b) - float(S.out))) / float(S.out), 0.0, 1.0))
	return false
## straight to a moment of it, everything before it done (for a picture)
func seek(at: float, dt := 1.0 / 30.0) -> void:
	while (t < at or _made < 5) and not over: step(dt)

func _cut_to(i: int) -> void:
	shot = i; _shake *= 0.3
	if which == "open":
		match i:
			0: Snd.play("f1_siren", 0.34, null, true)
			2:      # (the two of the headquarters, a moment before their door)
				for k in fight.mates.men.size(): var m: Mates.Pal = fight.mates.men[k]; var a := fight.sk.ways.open_at(RUNS[k][0]); m.e.pos = Vector3(a.x, Covers.foot(a), a.y); m.e.yaw = 0.0; m.way = fight.sk.ways.find(m.e.pos, Vector3(RUNS[k][1].x, 0.3, RUNS[k][1].y)); m.wi = 0; m.then = "film"; m.to_spot = -1; m.pace = 1.12; m.stuck = 0.0; m.was = m.e.pos; m.follow_t = 99.0; m.fixed = RUNS[k][1]; m.go("run")
			3: for m in fight.mates.men: m.fixed = Vector2.INF; m.go("wait")
	elif i == 1: for q in _duo: q[0].act = "salute"

func _once(at: float, was: float, now: float) -> bool: return was < at and now >= at
func _events(was: float, now: float) -> void:
	for q: Array in SAID[which]:
		if _once(q[0], was, now): line = str(q[1]).replace("{}", Game.HERO) + ": " + str(q[2]).replace("{}", Game.HERO); Snd.play("f1_radio", 0.34, null, true)
	Snd.loop("f1_amb", 0.5)
	if which == "close": return
	for q: Array in LAND: if _once(float(q[0]) - 3.2, was, now) and now < 9.0: Snd.play("f1_chute", 0.34, Vector3(q[1], 14.0, q[2]))
	# in the seat: the motors turn over, and nothing comes
	if now > 13.2: _spin = move_toward(_spin, 1.0 if now < 15.4 else 0.0, (now - was) * (4.0 if now < 15.4 else 0.9)); Snd.loop("f1_spin", 0.34 * _spin, 0.80 + 0.25 * _spin)
	for q: Array in [[13.75, "f1_clank", 0.7], [14.6, "f1_clank", 0.5], [OFF + 0.05, "f1_sit", 0.5], [17.9, "thud", 0.28]]: if _once(q[0], was, now): Snd.play(q[1], q[2], null, true)

func _camera(S: Dictionary, dt: float) -> void:
	var eye := Vector3.ZERO; var to := Vector3.FORWARD; var fov: float = FinalFilm._mix(S.fov, t, fov0)
	if S.has("you"):
		var m: Mount = fd.posts[0]; m.spun = _spin; m.yaw = PI - 0.62 + 0.10 * sin((t - 13.2) * 0.9); m.pitch = lerpf(0.16, -0.02, smoothstep(15.2, 16.6, t)); m.show(dt, false); _seat = m.eye()
		# off its back step, round it and to the head of the path: your eyes at every moment of it
		var foot := Vector3(-2.7, 0.0, 3.3); foot.y = Phys.ground_at(foot.x, 17.0, foot.z, 0.3) + Player.EYE; var last := _end + Vector3(0, Player.EYE, 0)
		var P := [[OFF, _seat], [OFF + 0.55, _seat + Vector3(-0.35, 0.30, 0.45)], [OFF + 1.35, foot], [20.2, last], [21.0, last]]; eye = FinalFilm._mix(P, t) if t > OFF else _seat
		var d0 := Flak.dir(m.yaw, m.pitch); var d1 := Vector3(-sin(_yaw0), 0.0, -cos(_yaw0)); var side := Vector3(-0.55, -0.62, 0.55).normalized()
		var D := [[OFF - 0.5, d0], [OFF + 0.9, side], [OFF + 2.0, (d1 + Vector3(0, -0.18, 0)).normalized()], [20.4, d1], [21.0, d1]]; var d: Vector3 = FinalFilm._mix(D, t) if t > OFF - 0.5 else d0
		var walk := smoothstep(OFF + 1.3, OFF + 1.6, t) * (1.0 - smoothstep(19.7, 20.2, t)); eye.y += absf(sin(t * 6.3)) * 0.045 * walk * lerpf(0.4, 1.0, shake_k); to = eye + d.normalized()
	else: eye = FinalFilm._mix(S.eye, t); to = FinalFilm._mix(S.to, t)
	cam.fov = fov; cam.near = 0.06; cam.far = 3000.0; var B := Transform3D(Basis.IDENTITY, eye).looking_at(to, Vector3.UP).basis
	var h: float = float(S.get("hand", 0.2)) * lerpf(0.35, 1.0, shake_k) * deg_to_rad(1.0) * (1.0 - smoothstep(length(which) - 0.8, length(which) - 0.1, t)); var c := _clock; _shake = move_toward(_shake, 0.0, dt * 1.3); var s := _shake * _shake * shake_k
	B = B * Basis.from_euler(Vector3(h * (sin(c * 1.7) + 0.5 * sin(c * 4.1 + 1.0)) + s * 0.04 * sin(c * 47.0), h * (sin(c * 1.3 + 2.0) + 0.5 * sin(c * 3.3)) + s * 0.04 * sin(c * 41.0 + 1.0), s * 0.045 * sin(c * 37.0 + 2.0)))
	cam.global_transform = Transform3D(B, eye)

## the biplanes over the base and whoever has jumped from them so far
func _drop(dt: float) -> void:
	var d := Vector3(sin(WAY), 0, cos(WAY)); var side := d.cross(Vector3.UP); _sky.begin(); _men.begin()
	for i in _planes.size():
		var rig = _planes[i]; var p: Vector3 = LEAD + d * (SPEED * t - TRAIL * i) + side * [0.0, 9.0, -7.0][i] + Vector3(0, HIGH + [0.0, 5.0, 2.0][i] + 0.8 * sin(_clock * 0.7 + i), 0); rig.spin = fposmod(rig.spin + dt * 2200.0, 360.0); rig.root.visible = shot < 2; rig.root.global_transform = Transform3D(AirRaid.facing(d, 0.02 * sin(_clock * 0.6 + i * 2.0)), p); rig.pose()
	if _voice != null and shot < 2: _voice.fly(dt, (_planes[0] if shot == 0 else _planes[2]).root.global_transform, 1.0, 1.0)
	if shot < 2:
		for q: Array in _down:
			var off := LEAD.dot(d) * 0.0 + float(q[1]) + TRAIL * int(q[0]); var age := t - off / SPEED; if age < 0.0: continue      # (q[1]: m along the way from LEAD where he jumps; his plane comes there TRAIL behind the one before)
			var open := smoothstep(0.35, 1.5, age); var p: Vector3 = LEAD + d * float(q[1]) + side * (float(q[2]) + [0.0, 9.0, -7.0][int(q[0])]) + Vector3(1.3 * age, HIGH - 2.5 - 5.0 * minf(age, 1.0) - float(q[4]) * age, -0.5 * age); var g := fd.land.y(p.x, p.z); if p.y < g: continue
			var b := Basis(Vector3.UP, float(q[3])) * Basis(Vector3.RIGHT, 0.10 * sin(_clock * 1.3 + q[3])); _sky.put(Transform3D(b.scaled(Vector3(lerpf(0.15, 1.0, open), lerpf(1.35, 1.0, open), lerpf(0.15, 1.0, open))), p), Color(0, 0, 0, 1)); _men.put(Transform3D(b, p), Color(0, 0.6 + 0.2 * sin(_clock * 1.7 + q[3]), 0, 1))
	_sky.end(); _men.end()

## the ending's own: two of ours over the tower and away to the north, and the two who salute
func _home(dt: float) -> void:
	for i in fight.jets.size():
		var j: MeshInstance3D = fight.jets[i]; var z := 900.0 - 210.0 * t + 46.0 * i; var p := Vector3(-94.0 + (18.0 if i == 0 else -20.0), 82.0 + 13.0 * i + z * 0.010, z)
		if shot == 2: var a := t - 9.0; p = Vector3(-60.0 + 34.0 * i + a * 10.0, 66.0 + 9.0 * i + a * 9.0, -250.0 - 190.0 * a + 40.0 * i)
		j.visible = shot != 1; j.position = p; j.rotation = Vector3(0.0 if shot == 0 else -0.05, PI, 0.10 - 0.05 * i)
	if t > Assault.JET_AT and not _was_f: _was_f = true; Snd.play("f2_jet", 1.0, null, true)
	if t > 4.3 and t < 4.4: _shake = maxf(_shake, 0.35)
	for q: Array in _duo:
		var r: TrooperArt.Rig = q[0]; (q[1] as Node3D).visible = shot == 1; (q[1] as Node3D).transform = Transform3D(Basis(Vector3.UP, r.yaw), r.pos); if shot == 1: r.go(dt, cam.global_transform, 0.0 if t < 5.8 else cam.global_position.distance_to(r.pos))
