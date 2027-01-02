class_name Rescue
extends RefCounted
## The end of 최종장2 (1.121.0, the owner's: "5분 버티면 비호(국군 30mm 이동식 대공포)여러대가 와서 지원해준다. 그러면서 스테이지가
## 끝난다", and of what they look like: "이걸보고 비호복합대공포를 최고화질3d모델로 만들어줘."). Four of them (BihoArt, each driven by a
## BihoDrive), made with the stage and out of sight till then: three quarters of a minute before the five are over they come by the road from the
## west, two up the back of the bluff and two up the ramp to the gate and round behind the fence, and stop on either side of the
## battery, outside its fence, where they are to be seen from the guns. From the fifth minute on they take what is still in the air,
## each what it can fire at past the battery; the sky pales; our own four jets go out over you; and it is won.

const COME := 45.0          # so long before the five minutes are over they are thought of: the first of them sets out then
## the ways they come, (x, z) each: from the west on the right-hand side of the road, two of them up the gentle back of the bluff, and two up
## the ramp to the gate behind (tools/coast/land.py: DRIVE) and round behind the fence to the far side; and when each is there (s, from the fifth minute)
const ROAD := [[-272.0, 57.0], [-230.0, 52.4], [-190.0, 48.7], [-150.0, 46.0], [-110.0, 43.7], [-88.0, 42.8]]
const UP := [[-77.0, 40.4], [-67.0, 34.8], [-60.0, 28.2], [-53.5, 21.6]]
const RAMP := [[-72.0, 42.4], [-62.0, 42.0], [-54.0, 40.9], [-47.0, 39.2], [-39.0, 36.6], [-31.0, 35.0], [-22.0, 33.4], [-13.0, 31.3], [-6.0, 29.9], [0.0, 29.6], [8.0, 29.8], [22.0, 29.8], [29.0, 29.85], [32.1, 29.5], [33.6, 28.0], [33.95, 25.0]]
const WAYS := [
	ROAD + UP + [[-47.6, 18.0], [-42.6, 15.0], [-38.6, 12.0], [-35.4, 9.8], [-32.8, 7.6], [-31.2, 5.0], [-30.9, 2.0], [-30.9, -0.4]],
	ROAD + UP + [[-48.4, 15.8], [-44.6, 11.4], [-42.2, 7.4], [-41.2, 3.4]],
	ROAD + RAMP + [[34.0, 20.0], [34.3, 12.0], [34.7, 5.0], [34.8, 1.0]],
	ROAD + RAMP + [[34.4, 19.5], [34.7, 15.5]]]
const THERE := [-1.4, 2.0, -3.4, -0.2]
const ROOM := 9.0; const TALL := 24.0; const BESIDE := 2.4; const WIDEN := 0.5     # they do not fire past one of the guns, the Singung's post or you nearer than this, but for so high over the sea; right beside its own barrels so much will do, and more the further along
const SIDES := [-27.0, 31.0]; const WIRE := [-6.9, 27.4]; const TOP_WIRE := 17.95; const THICK := 0.5      # the fence of the battery: its two sides (x), from where to where (z), over what they fire past it, and how far its wire leans out
const ARMS := 0.9           # how far to either side of where its turret looks its barrels are
const OVER_OWN := 4.4; const PAST_OWN := 5.0      # ...nor through one another: over it by so much, or so far beside its middle (it is 7 m long, and each barrel is a step to the side)
const CLEAR := 0.6          # ...nor lower than this over the ground
const TURN := 78.0; const RISE := 55.0; const PUSH := 300.0      # how fast a turret turns and its guns rise (degrees a second), and how soon it does (a second)
const SURE := 1.5           # it fires once it looks where it should within so many degrees
const RATE := 9.0           # rounds a second of each barrel that are drawn (more are fired than are seen)
const LOOK := 0.12          # how often one with nothing to fire at looks for something (s)
const BURST := 0.45         # ...and how long one of the sounds of it lasts (tools/coast/sound.py: BURST), begun again as long as it fires
const V := 1000.0; const ON := 0.5      # how fast they fly; how long one of the enemy is fired at till it is hit
const KICK := 0.055        # how far a barrel jolts back (m)
const BEAM := 0.8          # what its slit lamps give, put out by daylight
const RADAR := 168.0        # how fast its radar goes round (degrees a second)
const PIPE := Vector3(-1.66, 2.0, 1.34)            # where its exhaust comes out, and out to its right (tools/biho/deck.py)
const DAWN := 13.0          # s from the last of them till it is as light as it gets
const MORNING := 1.6; const LATER := 1.3; const CLIMBS := 0.035      # how light it gets once it is all over (the closing look, and behind the result sheet); how light that look begins; by how much a second
const OVER := 4.73          # s after they set out till the first of our jets is over you
const JETS := [-46.0, -15.0, 16.0, 47.0]

## one of them
class Van extends RefCounted:
	var i := 0; var rig: BihoArt.Rig; var n: Node3D; var d: BihoDrive; var at := Vector3.ZERO      # which; its model; how it moves; where it stops
	var on = null; var t := 0.0; var due := 0.0; var side := 0; var loud := 0.0                          # whom it fires at, for how long; when the next round is due, of which barrel; when its sound begins again
	var next := 0.0; var tv := 0.0; var uv := 0.0; var hot := 0.0; var puff := 0.0; var lit := -1.0; var boxes: Array = []      # when it looks for the next; how fast it turns and rises; how lately it fired; its next puff of smoke; its lamps; what is solid of it once it stands
	var beam: OmniLight3D; var flash: OmniLight3D

var raid: NightRaid; var ab: Coast; var night: NightSky
var t := -COME; var done := false; var clear := -1.0; var trucks: Array[Van] = []; var jets: Array = []; var _roar := false; var _last := false; var _gone := false; var _shine := -1.0
func _init(r: NightRaid, early := COME) -> void:
	raid = r; ab = r.ab; night = r.night; t = -early; var rigs := ab.relief()
	for i in WAYS.size():
		var v := Van.new(); v.i = i; v.rig = rigs[i]; v.n = v.rig.root; v.d = BihoDrive.new(v.rig, WAYS[i], ab.lay); var e: Vector2 = v.d.line[v.d.line.size() - 1]; v.at = Vector3(e.x, ab.lay(e.x, e.y), e.y); v.rig.up = 6.0; v.rig.pod = 6.0; v.rig.turn = 0.0; v.rig.kick = Vector2.ZERO; v.next = LOOK * i / WAYS.size(); ab.dress(v.rig)
		v.beam = OmniLight3D.new(); v.beam.position = Vector3(0, 0.9, 6.4); v.beam.omni_range = 7.5; v.beam.light_color = Color(1.0, 0.86, 0.62); v.beam.light_energy = BEAM; v.beam.shadow_enabled = false; v.n.add_child(v.beam)      # (what its slit lamps give on the way before it. No SpotLight3D: the light renderer makes each look once more for what one reaches, in the middle of the fight)
		v.flash = OmniLight3D.new(); v.flash.light_color = Color(1.0, 0.72, 0.42); v.flash.omni_range = 16.0; v.flash.light_energy = 0.0; v.flash.shadow_enabled = false; v.flash.visible = false; v.n.add_child(v.flash); trucks.push_back(v)
	_move(0.0)
## the barrels of number i, one on each side of its turret: where a round leaves it
func mouth(i: int, side: int) -> Vector3: return trucks[i].rig.mouth(side)

## whether number i can fire at a place: not higher than its guns rise, and not through the battery, its fence, the ground or another of them
func past(i: int, to: Vector3) -> bool:
	var a: Vector3 = trucks[i].at + Vector3(0, 2.4, 0); var d := to - a; var l := maxf(0.01, Vector2(d.x, d.z).length()); var n := Vector2(d.x, d.z) / l; var up := d.y / l      # (n: which way, seen from above; up: how much it rises with each metre)
	if rad_to_deg(atan(up)) > trucks[i].rig.high - 1.0: return false
	var by: Array[Vector3] = [raid.player.pos, Vector3(0, 0, 20)]; for m: Mount in ab.posts: by.push_back(m.at)
	for p in by:
		var s := clampf((p.x - a.x) * n.x + (p.z - a.z) * n.y, 0.0, l)
		if Vector2(a.x + n.x * s - p.x, a.z + n.y * s - p.z).length() < minf(ROOM, BESIDE + WIDEN * s) and a.y + up * s < TALL: return false
	for v in trucks:
		var r := Vector2(v.at.x - a.x, v.at.z - a.z); var s := r.dot(n); var w := absf(r.cross(n)); if v.i == i or s <= 0.0 or w >= PAST_OWN: continue
		if a.y + up * clampf(s - sqrt(PAST_OWN * PAST_OWN - w * w), 0.0, l) < v.at.y + OVER_OWN: return false
	for x: float in SIDES:
		if (a.x - x) * (to.x - x) > 0.0 and absf(to.x - x) > ARMS + THICK: continue
		for k: float in [-ARMS, ARMS]: for e: float in [-THICK, THICK]:      # (a barrel on each side of the line; into the wire, and out of it)
			var x0 := a.x + n.y * k; var s := (x + e - x0) / n.x if absf(n.x) > 1e-4 else -1.0; var z := a.z - n.x * k + n.y * s; if s > 0.0 and s < l and z > WIRE[0] and z < WIRE[1] and a.y + up * s < TOP_WIRE: return false
	for q: float in [7.0, 12.0, 18.0, 26.0, 36.0, 50.0]: var s := minf(q, l); if a.y + up * s < ab.lay(a.x + n.x * s, a.z + n.y * s) + CLEAR: return false
	return true

func step(dt: float) -> void:
	if _gone: return
	t += dt; _move(dt); _noise()
	if clear >= 0.0: _daybreak()
	if t < 0.0: _guns(dt); return
	if not done:
		done = true; raid.speak("biho"); raid.game.say_banner("비호 도착", "5분을 버텼습니다 · 남은 적은 비호가 맡습니다", 4.0); raid.player.invuln = 1e6
	_fire(dt); _guns(dt)
	if clear < 0.0 and (t > 14.0 or t > 5.0 and not raid.list.any(func(f) -> bool: return f.live or f.state == "fall")): clear = 0.0
	if clear < 0.0: return
	clear += dt; night.day = maxf(night.day, smoothstep(0.0, DAWN, clear)); _fly(dt)      # (never back: the closing look, which begins with the very step that wins it, is some minutes on)
	if clear > 5.6 and not _last: _last = true; raid.speak("end")
	if clear > 11.5 and not raid.game.ended: raid.game.finish("기지를 지켜 냈습니다 · ")

## won, and the fight over: the morning goes on over the hill (the closing look, and behind the result sheet), their radars going round, our four on
## their way north
func idle(dt: float) -> void:
	if _gone or clear < 0.0 or not raid.game.ended: return
	t += dt; clear += dt; night.day = minf(MORNING, maxf(night.day, smoothstep(0.0, DAWN, clear)) + CLIMBS * dt); _daybreak(); _move(dt); _guns(dt); _fly(dt); _noise()
## the closing look begins: some minutes on
func later() -> void: night.day = maxf(night.day, LATER)

# ---------------- on their way ----------------
func _move(dt: float) -> void:
	for v in trucks:
		var was := v.d.there; v.d.step(THERE[v.i] - t, dt); v.n.visible = v.d.on
		if v.d.there and (not was or v.boxes.is_empty()): _stand(v)
		if not v.d.on: continue
		var r := v.rig; r.radar = fposmod(r.radar + RADAR * dt, 360.0); r.sway = Vector2.ONE * (BihoArt.LEAN + clampf(v.d._lean.x * 260.0, -12.0, 12.0)) + Vector2(sin(t * 7.1 + v.i), sin(t * 6.3 + v.i * 2.0)) * minf(1.6, 0.15 * v.d.v)
		var on := 1.0 - smoothstep(4.0, 5.0, clear)
		if on != v.lit: v.lit = on; r.dress("lamps", on); v.beam.visible = on > 0.02; v.beam.light_energy = BEAM * on
		_smoke(v, dt)
## once it stands it is solid (nobody gets there: only a round does)
func _stand(v: Van) -> void:
	if not v.boxes.is_empty(): return
	var p := v.at; for b: Array in [[-1.62, 0.1, -3.4, 1.62, 1.86, 3.3], [-1.45, 1.86, -2.4, 1.45, 3.1, 1.3]]: v.boxes.push_back(Phys.add_collider(p.x + b[0], p.y + b[1], p.z - b[5], p.x + b[3], p.y + b[4], p.z - b[2], "metal"))
## its engine's smoke, more as it climbs, and what its tracks throw up off the road
func _smoke(v: Van, dt: float) -> void:
	v.puff -= dt; if v.puff > 0.0 or dt <= 0.0: return
	var go := clampf(v.d.v / 6.0, 0.0, 1.0); v.puff = (0.30 if go < 0.05 else lerpf(0.15, 0.08, go)) * (2.0 if CoastArt.low() else 1.0); var b := v.n.global_basis; var p := v.rig.at(BihoArt.HULL, PIPE)
	ab.boom.soft_at(p, b * Vector3(-0.8, 0.5, -0.4) * (0.6 + go) + Vector3(0, 0.7, 0), 1.0 + 1.0 * go, 0.10 + 0.14 * go, 4.4, AirBoom.FUME)
	if go > 0.4 and v.d.far > 0.0: var s := 1.3 if randf() < 0.5 else -1.3; ab.boom.soft_at(v.rig.at(BihoArt.HULL, Vector3(s, 0.22, -2.9)), b * Vector3(randf_range(-0.5, 0.5), 0.55, -0.9), randf_range(1.4, 2.2), 0.36, 3.2 * go, AirBoom.WAKE)      # (not the clods a bomb throws up: under the flares they looked like balls of fire)
func _noise() -> void:
	var g := 0.0; var k := 0.0; var e := Snd.listener
	for v in trucks: if v.d.on: g = maxf(g, 1.0 / (1.0 + pow(v.n.position.distance_to(e) / 42.0, 1.6))); k = maxf(k, clampf(v.d.v / BihoDrive.FAST, 0.0, 1.0))
	Snd.loop("f3_tracks", 0.75 * g * smoothstep(-COME, -COME + 3.0, t) * lerpf(0.42, 1.0, smoothstep(0.0, 0.25, k)) * (1.0 - 0.75 * smoothstep(6.0, 12.0, clear)) * (1.0 - smoothstep(24.0, 30.0, clear)), 0.78 + 0.3 * k)

# ---------------- what they fire at ----------------
## each takes the nearest nobody else has, and fires till it is down. (협동: which of them takes what, and what is down, one copy says for
## all, the host's: CrewNight, "aim" and "swat". Each for itself, what a 비호 had shot down here a gun of ours brought down there)
func _fire(dt: float) -> void:
	var led: bool = raid.co != null and not raid.co.leads
	for v in trucks:
		var i := v.i
		if v.on != null and (not v.on.live or v.on.gone or not led and not past(i, v.on.at)): v.on = null      # (one that has come behind the battery, as it sees it, is another's)
		v.next -= dt
		if v.on == null and not led and v.d.there and v.next <= 0.0:
			v.next = LOOK; var best := 9000.0
			for f in raid.list:
				if not f.live or trucks.any(func(o: Van) -> bool: return is_same(o.on, f)) or not past(i, f.at): continue
				var d: float = f.at.distance_to(v.at); if d < best: best = d; v.on = f; v.t = 0.0
			if v.on != null and raid.co != null: raid.co.say(["aim", i, v.on.id])
		v.hot = maxf(0.0, v.hot - dt * 5.0)
		if v.on == null or not v.d.there or t < 0.5 + 0.2 * i or led and not past(i, v.on.at): continue
		var f = v.on; f.shown = NightRaid.KEEP; var from := mouth(i, v.side); var far := from.distance_to(f.at); var to: Vector3 = f.at + f.vel * (far / V)
		if not _sure(v, to): continue
		v.t += dt; v.due -= dt; v.hot = 1.0
		if v.due <= 0.0:
			v.due += 0.5 / RATE; v.side = 1 - v.side; to += Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * far * 0.006; var d := (to - from).normalized(); raid.seat.streak(from, d, V, minf(2.4, from.distance_to(to) / V + 0.25), 34.0, 0.085, 1.0)
			ab.boom.glow_at(from + d * 0.25, Vector3.ZERO, 0.05, randf_range(0.7, 1.1), 0.3, AirBoom.FLASH); if randf() < 0.3: ab.boom.soft_at(from + d * 0.5, d * 5.0, 1.1, 0.35, 2.2, AirBoom.FLAK)
			v.rig.kick[1 - v.side] = KICK; v.d.rock(v.n.global_basis.inverse() * d, -0.010)
			if t >= v.loud: v.loud = t + BURST; raid.voice.far("f3_30mm", 0.9, from)
		if v.t > ON + far / V and not led: raid.swat(f); v.on = null
## whether it looks where it should
func _sure(v: Van, to: Vector3) -> bool: var q := v.rig.toward(to); return absf(wrapf(q.x - v.rig.turn, -180.0, 180.0)) < SURE and absf(q.y - v.rig.up) < SURE
## the turrets, the guns and what jolts: each after what it fires at, or looking about over the sea
func _guns(dt: float) -> void:
	if dt <= 0.0: return
	for v in trucks:
		var r := v.rig; if not v.d.on: continue
		var to := Vector2(0.0, 6.0)
		if v.on != null: var f = v.on; to = r.toward(f.at + f.vel * (r.root.global_position.distance_to(f.at) / V))
		elif v.d.there: to = Vector2((16.0 if v.i < 2 else -16.0) + 26.0 * sin(t * 0.42 + v.i * 1.7), 14.0 + 5.0 * sin(t * 0.31 + v.i))
		var a := wrapf(to.x - r.turn, -180.0, 180.0); var fast := 1.0 if v.on != null else 0.34; v.tv = move_toward(v.tv, clampf(a * 9.0, -TURN * fast, TURN * fast), PUSH * dt); r.turn = wrapf(r.turn + v.tv * dt, -180.0, 180.0)
		var u := clampf(to.y, r.low, r.high) - r.up; v.uv = move_toward(v.uv, clampf(u * 9.0, -RISE * fast, RISE * fast), PUSH * dt); r.up = clampf(r.up + v.uv * dt, r.low, r.high); r.pod = lerpf(r.pod, minf(r.up, r.top), 1.0 - exp(-dt * 5.0))
		r.look = lerpf(r.look, clampf(wrapf(to.x - r.turn, -180.0, 180.0), -90.0, 90.0), 1.0 - exp(-dt * 9.0)); r.kick *= exp(-dt * 26.0); r.pose()
		v.flash.visible = v.hot > 0.9
		if v.flash.visible: v.flash.position = v.n.global_transform.affine_inverse() * ((mouth(v.i, 0) + mouth(v.i, 1)) * 0.5) + Vector3(0, 0, 0.4); v.flash.light_energy = randf_range(1.2, 4.2)
## (협동, by the host's word) number i fires at f from now on
func aim(i: int, f) -> void:
	if i >= 0 and i < trucks.size() and f != null and f.live: trucks[i].on = f; trucks[i].t = 0.0

# ---------------- the morning ----------------
## what shines on them follows the sky as it pales
func _daybreak() -> void:
	if absf(night.day - _shine) < 0.02: return
	_shine = night.day; for v in trucks: ab.dress(v.rig, Color(0.022, 0.020, 0.016).lerp(Color(0.075, 0.072, 0.058), _shine), _shine)
## our four, up from the runway behind you and out over the sea
func _fly(dt: float) -> void:
	if clear < 1.2: return
	if jets.is_empty():
		var m := AirbaseArt.solid(true)
		for i in JETS.size():
			var n := Node3D.new(); n.name = "Ours%d" % i; ab.G.add_child(n); var mi := MeshInstance3D.new(); mi.mesh = JetNear.flying(); mi.material_override = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(mi); var fm := RaiderArt.fire(); fm.set_shader_parameter("power", 1.0); fm.set_shader_parameter("seed", float(i) * 1.7); RaiderArt.lit(n, fm, Vector3(0, 0.05, -6.6)); jets.push_back({"n": n, "x": JETS[i], "k": absf(i - 1.5) - 0.5})
	var s := clear - 1.2
	for j: Dictionary in jets:
		var z := 1150.0 - 215.0 * s - 6.0 * s * s + 34.0 * float(j.k); var n: Node3D = j.n; var p := Vector3(float(j.x) * (1.0 + 0.0002 * maxf(0.0, -z)), 78.0 + 10.0 * float(j.k) + maxf(0.0, 520.0 - z) * 0.055, z); var up := 0.055 if z < 520.0 else 0.0; n.position = p; n.basis = Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, -atan(up)); n.visible = z > -5200.0
		night.burn("ours%f" % float(j.x), p + Vector3(0, 0, 8.0), 5.0e3)
		if z < 60.0 and n.visible: ab.boom.glow_at(p + Vector3(0, 0.05, 8.2), Vector3(0, 0, -215.0), 0.045, clampf(p.length() * 0.0075, 1.1, 14.0), 0.0, AirBoom.GLOW)      # (their fires, to be followed out over the sea with the eye when they themselves are specks)
	if not _roar and s > OVER - 2.4: _roar = true; Snd.play("f3_ours", 0.95, null, true)      # (loudest 2.4 s in: OURS of the sound's maker)
func gone() -> void:
	if _gone: return
	_gone = true; Snd.loop("f3_tracks", 0.0)
	for v in trucks:
		for b in v.boxes: if Phys.colliders.has(b): Phys.remove_collider(b)
		for n: Node3D in [v.beam, v.flash]: if is_instance_valid(n): n.queue_free()
		if is_instance_valid(v.n): v.n.visible = false; v.rig.dress("lamps", 0.0)
	for j: Dictionary in jets: if is_instance_valid(j.n): j.n.queue_free()
	trucks.clear(); jets.clear(); raid = null; ab = null; night = null
