class_name NightFilm
extends FinalFilm
## 최종장2's opening (1.121.0): the war's first night at ten, on the bluff by the sea. The weather's voice, the command post's, the
## radar's: a north-easter of 8 m/s, low snow clouds, a sea too high for the radar to see over, and at daybreak the runway will be whole,
## so they come before. Then nothing but the surf, and in it an engine. Three flares go up from behind you and open, and the sea is
## gold, with three AN-2s low on it. Then the fight, from the very same eye, under the very same flares (NightRaid.first_light). In the
## stage itself, with the raid's own aeroplanes; the camera is given back as it was.

const NIGHT := [0.0, 5.19, 9.81, 13.27, 16.73, 20.77, 23.65, 27.69]      # its music is laid on these (tools/coast/music.py's CUTS: the tests compare the two)
const WHEN := "남북전쟁의 첫날 밤 · 22시 00분"
const LATE := 0.8                         # s that the last of what is said runs on into the fight: the radio waits for it
const UPS := [15.75, 16.2, 16.65]         # the flares sent up; each opens NightRaid.UP_T later
static func length() -> float: return NIGHT[-1]
## what is said: when, by whom, what. Spoken too (f3_film0 …: NightRaid.lines)
const TOLD := [[0.8, "기상반", "오늘 밤 북동풍, 초속 8미터. 눈구름이 낮습니다."], [5.15, "사령부", "날이 밝으면 활주로가 열린다. 놈들은 그 전에 온다. 바다를 봐라."], [10.35, "레이더", "파도 때문에 바다 쪽이 안 보입니다."], [13.3, "소대장", "잠깐, 엔진 소리다. 조명탄 올려!"], [20.85, "감시병", "안둘기다! 바다에 붙어서 온다!"], [23.55, "소대장", "전 발칸, 사격 준비! 사령부가 부르는 쪽을 쏴라!"]]
## the shots, as FinalFilm's: in "you" (the world's measure, from the gun you sit at), "crew" (the Singung's own), "world"
const NSHOTS := [
	{"a": 0.0, "b": 5.19, "in": "world", "dip": 1.8, "hand": 0.10, "eye": [[0.0, Vector3(-118, 3.0, -58)], [5.19, Vector3(-108, 3.6, -62)]], "to": [[0.0, Vector3(-20, 11, -30)], [5.19, Vector3(-14, 12, -46)]], "fov": [[0.0, 46.0], [5.19, 43.0]]},
	{"a": 5.19, "b": 9.81, "in": "world", "hand": 0.12, "eye": [[5.19, Vector3(20, 25.0, 25)], [9.81, Vector3(13, 22.0, 16)]], "to": [[5.19, Vector3(-5, 13, -14)], [9.81, Vector3(-7, 13, -26)]], "fov": [[5.19, 56.0], [9.81, 52.0]]},
	{"a": 9.81, "b": 13.27, "in": "crew", "hand": 0.30, "eye": [[9.81, Vector3(2.25, 1.60, 1.05)], [13.27, Vector3(2.02, 1.62, 0.92)]], "to": [[9.81, Vector3(0.60, 1.60, -0.62)], [13.27, Vector3(0.60, 1.62, -0.62)]], "fov": [[9.81, 36.0], [13.27, 32.0]]},
	{"a": 13.27, "b": 16.73, "in": "you", "hand": 0.12, "eye": [[13.27, Vector3(0.046, 17.09, 0.919)]], "to": [[13.27, Vector3(-4.0, 17.6, -30.0)], [14.6, Vector3(3.0, 17.7, -30.0)], [16.73, Vector3(1.0, 19.5, -30.0)]], "fov": [[13.27, 62.0], [16.73, 50.0]]},
	{"a": 16.73, "b": 20.77, "in": "world", "hand": 0.12, "eye": [[16.73, Vector3(4.2, 23.6, 25.5)], [20.77, Vector3(3.0, 24.4, 23.0)]], "to": [[16.73, Vector3(0, 27, -60)], [20.77, Vector3(-1, 24, -60)]], "fov": [[16.73, 64.0], [20.77, 58.0]], "fleet": [Vector3(20, 44, -1250), Vector3(-2, 0, 50)]},
	{"a": 20.77, "b": 23.65, "in": "world", "hand": 0.35, "track": 0.9, "eye": [[20.77, Vector3(66, 31, -792)], [23.65, Vector3(60, 30, -790)]], "to": [[20.77, Vector3(20, 44, -900)]], "fov": [[20.77, 30.0], [23.65, 40.0]], "fleet": [Vector3(24, 41, -930), Vector3(-3, 0, 50)]},
	{"a": 23.65, "b": 27.69, "in": "you", "hand": 0.06, "eye": [[23.65, Vector3(0.046, 17.09, 0.919)]], "to": [[23.65, Vector3(-3.0, 18.4, -30.0)], [25.2, Vector3(4.0, 19.6, -30.0)], [26.6, Vector3(-1.5, 17.09, -30.0), 1], [27.69, Vector3(-1.5, 17.09, -30.0)]], "fov": [[23.65, 48.0], [25.0, 44.0], [26.6, -1.0]], "fleet": [Vector3(20, 46, -1700), Vector3(-1, 0, 50)]},
]
const BESIDE := [Vector3.ZERO, Vector3(-64, 7, -46), Vector3(58, -5, -72)]      # the other two of the three, from the first

var flown: Array = []       # the raid's own AN-2s, lent
func shots() -> Array: return NSHOTS
func cuts() -> Array: return NIGHT
func _night() -> NightRaid: return ab.raid as NightRaid

const OPEN := 2.6                         # the lens is open so much wider than the eye till the flares are up: the bluff and the men by it were hardly to be seen on a small screen
func begin(a: Airbase, c: Camera3D, p: Player) -> void: borrow(a, c, p); _night().night.clear(); _night().night.wide = OPEN
## the fight's own first moment: its flares as old as they are here, everybody at his place
func end() -> void:
	give_back(); var r := _night() if ab != null else null
	if r != null:
		for f: AirRaid.Flyer in flown: r._put_back(f)
		r.night.wide = 1.0; r.ups.clear(); r.first_light(); if t < NIGHT[-1]: ab.boom.quiet()
		else: r._quiet = LATE
		for m in ab.posts: m.rig.turn = 0.0; m.rig.elev = 0.0; m.rig.spin = 0.0; m.rig.pose()
		ab.crew.glasses = false; ab.crew.aiming = true; ab.crew.spot = Vector3.INF; r.voice.hush(); r.voice.begin()
	if t < NIGHT[-1]: for fam: String in ["f1_", "f3_"]: Snd.hush(fam)
	Snd.loop("f3_sea", 0.0); flown.clear()
	if is_instance_valid(lens): lens.queue_free()
	ab = null; gun = null; player = null; queue_free()

## made under the black: the three aeroplanes, and one of all that will be seen put before the lens once
func _prepare() -> void:
	var r := _night()
	match _made:
		1:
			for i in BESIDE.size(): var f := AirRaid.Flyer.new(); f.kind = "an2"; f.K = NightRaid.FOES.an2; f.ph = i * 2.1; f.rig = r._take("an2"); flown.push_back(f)
			cam.near = 0.12; cam.far = 3000.0; cam.fov = 70.0; cam.look_at_from_position(Vector3(0, 60, 0), Vector3(0, 60, -100))
		2:
			for i in flown.size(): flown[i].at = Vector3(-26 + 26 * i, 60, -80); flown[i].b = Basis.IDENTITY; r._pose(flown[i], 0.0)
			r.night.pop(Vector3(0, 90, -260), 0.2, 3.0); ab.boom.glow_at(Vector3(0, 60, -20), Vector3.ZERO, 0.1, 1.0, 0.0, AirBoom.SPARK)
		4:
			for nm: String in heard():
				for st: AudioStream in Snd.takes(nm):
					if OS.has_feature("web") and not AudioServer.is_stream_registered_as_sample(st): AudioServer.register_stream_as_sample(st)
			Snd.hum_ready()
		6: r.night.clear(); ab.boom.clear(); _hide()
static func heard() -> Array:
	var out := ["f1_radio", "f3_sea", "f3_tube", "f3_pop", "a2_prop", "a2_engine", "a2_far"]
	for i in TOLD.size(): out.push_back("f3_film%d" % i)
	return out
func _hide() -> void: for f: AirRaid.Flyer in flown: f.rig.root.visible = false

func _cut_to(i: int) -> void:
	shot = i; _shake *= 0.3; var S: Dictionary = NSHOTS[i]; _voice = JetVoice.new(0, "a2") if i >= 3 else null; _hide()
	if S.has("fleet"): for f: AirRaid.Flyer in flown: f.rig.root.visible = true
	match i:
		2: ab.crew.aiming = false; ab.crew.glasses = true; ab.crew.spot = ab.off(-6.0) * 900.0 + Vector3(0, 60, 0); ab.crew.helper.takes = 1.15
		4: ab.crew.spot = ab.off(2.0) * 900.0 + Vector3(0, 90, 0)
		6: ab.crew.glasses = false; ab.crew.aiming = true

func _go(S: Dictionary, was: float, dt: float) -> void:
	var r := _night(); ab.boom.step(dt); r.night.step(dt); r._flares(dt); r.voice.come(dt); ab.t += dt; _events(was, t); _camera(S, dt); _fleet(S, dt); _guns(dt)
	black = clampf(1.0 - (t - float(S.a)) / float(S.dip), 0.0, 1.0) if S.has("dip") else 0.0; ab.crew.tick(dt); if ab.men != null: ab.men.step(dt, r.seat)
func _events(was: float, now: float) -> void:
	for i in TOLD.size():
		if not _once(TOLD[i][0], was, now): continue
		var clip := "f3_film%d" % i; line = str(TOLD[i][1]) + ": " + str(TOLD[i][2]); if Snd.takes(clip).is_empty(): Snd.play("f1_radio", 0.45, null, true)
		else: Snd.play(clip, 0.9, null, true)
		if i == 4: ab.crew.say(2.2)
	for i in UPS.size():
		if _once(UPS[i], was, now): var q: Array = NightRaid.LIGHTS[i]; _night()._up(_night()._out(q[1], q[2], q[3]), q[4], false)
	Snd.loop("f3_sea", 0.75 if now < 13.2 else 0.6)
## where the three are; from the surf on they are to be heard, long before there is anything to see
func _fleet(S: Dictionary, dt: float) -> void:
	var F: Array = S.get("fleet", [Vector3(60, 44, -1500), Vector3(-2, 0, 50)]); var lead: Vector3 = F[0] + F[1] * (t - float(S.a)); var way: Vector3 = (F[1] as Vector3).normalized()
	for i in flown.size():
		var f: AirRaid.Flyer = flown[i]; var bob := sin(_clock * 0.8 + f.ph); f.at = lead + BESIDE[i] + Vector3(2.0 * bob, 1.6 * sin(_clock * 0.6 + f.ph * 1.7), 0); f.vel = way * 50.0; f.b = AirRaid.facing(way, 0.05 * bob) * Basis(Vector3.RIGHT, 0.02 * bob); _night()._pose(f, dt)
	if _voice != null: _voice.fly(dt, Transform3D(Basis.IDENTITY, lead if S.has("fleet") and shot == 5 else Vector3(lead.x, lead.y, lerpf(-900.0, -420.0, clampf((t - 13.2) / 13.0, 0.0, 1.0)))), 0.9, 1.0)
## the guns' barrels look about over the sea till there is something there; yours goes with your eye at the end
func _guns(dt: float) -> void:
	for m in ab.posts:
		var a := 14.0 * sin(_clock * 0.23 + m.i * 1.9) if t < 17.4 else 5.0 * (m.i - 1.5); var b := 4.0 if t < 17.4 else 3.0 + m.i; if m.rig == gun and shot in [3, 6]: continue
		m.rig.turn = lerpf(m.rig.turn, a, 1.0 - exp(-dt * 1.4)); m.rig.elev = lerpf(m.rig.elev, b, 1.0 - exp(-dt * 1.4)); m.rig.pose()
func _camera(S: Dictionary, dt: float) -> void:
	var A := _frame(S, dt); if not shot in [3, 6]: return
	var d: Vector3 = A[1] - A[0]; gun.turn = lerpf(gun.turn, rad_to_deg(atan2(-d.x, -d.z)), 1.0 - exp(-dt * 7.0)); gun.elev = lerpf(gun.elev, rad_to_deg(asin(clampf(d.normalized().y, -0.1, 0.9))), 1.0 - exp(-dt * 7.0)); gun.pose()
