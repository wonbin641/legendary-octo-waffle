class_name Rescue
extends RefCounted
## The end of 최종장2 ((다음 버전), the owner's: "5분 버티면 비호(국군 30mm 이동식 대공포)여러대가 와서 지원해준다. 그러면서 스테이지가
## 끝난다. 비호 모델링은 아직 하지 말고 다른것이 다끝나면 비호 모델링 보내달라고해"). Four of them come along the road under the pines
## behind the hill (NightRaid.TRUCKS: where each one stops; +x is the way they drive, then their turrets face the sea). Till the owner
## sends what they look like they are what the dark leaves of them: the slits of their lamps, their engines and tracks on the road,
## and from each two streams of tracer over your head. They take what is still in the air; the sky pales; our own four jets go out over
## you; and it is won.
##   place(i): the frame of number i as it stands now (its floor, the way it faces): where its model is to go.

const COME := 13.0          # so long before the five minutes are over they are first seen on the road
const ROLL := -190.0        # ...so far along it (x), one behind the other, the one that goes furthest first
const GAP := 17.0; const LIFT := 1.4      # ...so far apart; how high over the ground a round of theirs goes at the least
const ROOM := 9.0; const TALL := 24.0     # they do not fire past one of the guns, the Singung's post or you nearer than this, but for so high over the sea
const RATE := 9.0           # rounds a second of each barrel that are drawn (more are fired than are seen)
const BURST := 0.45         # ...and how long one of the sounds of it lasts (tools/coast/sound.py: BURST), begun again as long as it fires
const V := 1000.0; const ON := 0.5      # how fast they fly; how long one of the enemy is fired at till it is hit
const DAWN := 13.0          # s from the last of them till it is as light as it gets
const OVER := 4.73          # s after they set out till the first of our jets is over you
const JETS := [-46.0, -15.0, 16.0, 47.0]

var raid: NightRaid; var ab: Coast; var night: NightSky
var t := -COME; var done := false; var clear := -1.0; var trucks: Array = []; var jets: Array = []; var _roar := false; var _last := false; var _gone := false; var _step := 0.0
func _init(r: NightRaid, early := COME) -> void:
	raid = r; ab = r.ab; night = r.night; t = -early
	for i in NightRaid.TRUCKS.size():
		var p: Vector3 = NightRaid.TRUCKS[i]; p.y = maxf(0.0, ab.lay(p.x, p.z)); var n := Node3D.new(); n.name = "Biho%d" % i; ab.G.add_child(n); var eyes: Array[MeshInstance3D] = []
		for s: float in [-0.95, 0.95]: eyes.push_back(_eye(n, Vector3(3.35, 1.25, s)))
		var l := SpotLight3D.new(); l.position = Vector3(3.4, 1.3, 0); l.rotation = Vector3(-0.10, -PI / 2, 0); l.spot_range = 26.0; l.spot_angle = 34.0; l.light_color = Color(1.0, 0.86, 0.62); l.light_energy = 1.4; l.shadow_enabled = false; n.add_child(l)
		trucks.push_back({"at": p, "n": n, "eyes": eyes, "lamp": l, "on": null, "t": 0.0, "due": 0.0, "side": 0, "loud": 0.0})
	_place(0.0)
## a slit of light, as much as they are let show
static func _eye(n: Node3D, p: Vector3) -> MeshInstance3D:
	var q := QuadMesh.new(); q.size = Vector2(0.34, 0.05); var mi := MeshInstance3D.new(); mi.mesh = q; mi.position = p; mi.rotation = Vector3(0, PI / 2, 0); var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color(1.0, 0.90, 0.68) * 1.6; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.disable_fog = true; mi.material_override = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(mi); return mi
func place(i: int) -> Transform3D: return (trucks[i].n as Node3D).global_transform
## the barrels of number i, one on each side of its turret: where a round leaves it
func mouth(i: int, side: int, to: Vector3) -> Vector3:
	var p: Vector3 = trucks[i].n.position + Vector3(0, 3.0, 0); var d := (to - p).normalized(); var x := d.cross(Vector3.UP).normalized(); return p + x * (1.35 if side == 0 else -1.35) + d * 2.6

## whether number i can fire at a place without doing it through the battery
func past(i: int, to: Vector3) -> bool:
	var a: Vector3 = trucks[i].n.position + Vector3(0, 3.0, 0); var d := to - a; var l2 := Vector2(d.x, d.z).length_squared(); var by: Array = [raid.player.pos, Vector3(0, 0, 20)]
	for m: Mount in ab.posts: by.push_back(m.at)
	for p: Vector3 in by:
		var s := clampf(((p.x - a.x) * d.x + (p.z - a.z) * d.z) / maxf(l2, 1.0), 0.0, 1.0); var q := a + d * s
		if Vector2(q.x - p.x, q.z - p.z).length() < ROOM and q.y < TALL: return false
	return true
## from where a round of theirs is seen: the barrel, or as much above it as brings it over the hill
func _from(i: int, side: int, to: Vector3) -> Vector3:
	var m := mouth(i, side, to); var d := (to - m).normalized(); var up := 0.0
	for s: float in [8.0, 16.0, 24.0, 32.0, 42.0, 54.0, 68.0]: var p := m + d * s; up = maxf(up, ab.lay(p.x, p.z) + LIFT - p.y)
	return m + Vector3(0, up, 0)
func step(dt: float) -> void:
	if _gone: return
	t += dt; _place(dt); _step += dt; var g := 0.0
	for q: Dictionary in trucks: g = maxf(g, clampf(1.0 - absf(q.n.position.x - raid.player.pos.x) / 130.0, 0.0, 1.0))
	Snd.loop("f3_tracks", 0.55 * g * smoothstep(-COME, -COME + 3.0, t) * (1.0 - smoothstep(16.0, 24.0, t)), 1.0)
	if t < 0.0: return
	if not done:
		done = true; raid.speak("biho"); raid.game.say_banner("비호 도착", "5분을 버텼습니다 · 남은 적은 비호가 맡습니다", 4.0); raid.player.invuln = 1e6
	_fire(dt)
	if clear < 0.0 and (t > 14.0 or t > 5.0 and not raid.list.any(func(f) -> bool: return f.live or f.state == "fall")): clear = 0.0
	if clear < 0.0: return
	clear += dt; night.day = smoothstep(0.0, DAWN, clear); _fly(dt)
	if clear > 5.6 and not _last: _last = true; raid.speak("end")
	if clear > 11.5 and not raid.game.ended: raid.game.finish("기지를 지켜 냈습니다 · ")
## along the road, one behind the other, and to a stop
func _place(_dt: float) -> void:
	for i in trucks.size():
		var q: Dictionary = trucks[i]; var j := trucks.size() - 1 - i; var k := clampf((t + COME - 0.5 * j) / (COME - 1.0), 0.0, 1.0); var x: float = lerpf(ROLL - GAP * j, q.at.x, 1.0 - pow(1.0 - k, 2.0)); var z: float = q.at.z; var y := maxf(0.0, ab.lay(x, z)); q.n.position = Vector3(x, y, z)
		var y2 := maxf(0.0, ab.lay(x + 5.0, z)); q.n.rotation.z = lerpf(q.n.rotation.z, atan2(y2 - y, 5.0), 0.2); var on := 1.0 - smoothstep(4.0, 5.0, clear); for e: MeshInstance3D in q.eyes: e.visible = on > 0.5
		q.lamp.visible = on > 0.5
## each takes the nearest nobody else has, and fires till it is down. (협동: which of them takes what, and what is down, one copy says for
## all, the host's: CrewNight, "aim" and "swat". Each for itself, what a 비호 had shot down here a gun of ours brought down there)
func _fire(dt: float) -> void:
	var led: bool = raid.co != null and not raid.co.leads
	for i in trucks.size():
		var q: Dictionary = trucks[i]
		if q.on != null and (not q.on.live or q.on.gone or not led and not past(i, q.on.at)): q.on = null      # (one that has come behind the battery, as it sees it, is another's)
		if q.on == null and not led:
			var best := 9000.0
			for f in raid.list:
				if not f.live or trucks.any(func(o: Dictionary) -> bool: return is_same(o.on, f)) or not past(i, f.at): continue
				var d: float = f.at.distance_to(q.at); if d < best: best = d; q.on = f; q.t = 0.0
			if q.on != null and raid.co != null: raid.co.say(["aim", i, q.on.id])
		if q.on == null or t < 0.6 + 0.25 * i or led and not past(i, q.on.at): continue
		var f = q.on; f.shown = NightRaid.KEEP; q.t += dt; q.due -= dt; var from := _from(i, int(q.side), f.at); var far := from.distance_to(f.at)
		if q.due <= 0.0:
			q.due += 0.5 / RATE; q.side = 1 - int(q.side); var to: Vector3 = f.at + f.vel * (far / V) + Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * far * 0.006; var d := (to - from).normalized(); raid.seat.streak(from, d, V, minf(2.4, from.distance_to(to) / V + 0.25), 34.0, 0.085, 1.0)
			ab.boom.glow_at(from, Vector3.ZERO, 0.05, randf_range(1.1, 1.7), 0.3, AirBoom.FLASH); if randf() < 0.3: ab.boom.soft_at(from, d * 6.0, 1.2, 0.7, 2.4, AirBoom.FLAK)
			if int(q.side) == 0: night.flash(from, 2.2e3, 0.07)
			if t >= float(q.loud): q.loud = t + BURST; raid.voice.far("f3_30mm", 0.9, from)
		if q.t > ON + far / V and not led: raid.swat(f); q.on = null
## (협동, by the host's word) number i fires at f from now on
func aim(i: int, f) -> void:
	if i >= 0 and i < trucks.size() and f != null and f.live: trucks[i].on = f; trucks[i].t = 0.0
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
	for q: Dictionary in trucks: if is_instance_valid(q.n): q.n.queue_free()
	for j: Dictionary in jets: if is_instance_valid(j.n): j.n.queue_free()
	trucks.clear(); jets.clear(); raid = null; ab = null; night = null
