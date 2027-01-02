class_name Mount
extends RefCounted
## One of the five places on 최종장1's ridge (AirbaseArt.PLACES) and the Vulcan at it (1.110.0). The first is yours from the start;
## the others stand under their tarpaulins till they are bought (Battery). Each has a belt of its own, and the next one takes RELOAD s to
## be put in (the owner's: "발칸 탄창가는 속도가 말도안돼게 빨라. 실제로는 1분정도 걸림"), going on whether anybody is at the gun or not;
## its own heat; its own way to point. You turn it and fire it (Flak), or a hired man does (Gunner). With nobody at it, it stands idle.

var i := 0; var n := 1; var at := Vector3.ZERO        # its place, the number on the board behind it, the middle of its pad
var rig: VulcanArt.Rig = null; var cover: Tarp = null; var cases: MeshInstance3D = null; var light: OmniLight3D = null
var owned := false; var man: Gunner = null; var tell: Callable = Callable()       # (tell: "belt", "ready", "hot", "cool" of this gun)
var belt := Flak.BELT; var reload_t := 0.0; var heat := 0.0; var hot := false
var yaw := 0.0; var pitch := 0.0; var turn_v := 0.0        # where it points, and how fast it is turning
var rest := 0.0; var ours := false; var bright := 1.0      # (최종장2, 1.121.0: how it stands when nobody turns it, the ring round it likewise; the army's own, nobody has to buy it: no tarpaulin; how much its flash lights up round it, more at night)
var spun := 0.0; var firing := false; var fired_t := 9.0; var out := 0.0       # (out: struck, and s till it can be fired again; NightRaid)
var _due := 0.0; var _jolt := 0.0; var _drawn := Vector4.INF
var by := -1; var led := false; var fire := false        # (협동, CrewRaid: the friend who sits at it; it is another copy's to turn and fire; its trigger there)

func _init(k: int, place := Vector3.INF, turn := 0.0, board := 0) -> void:
	i = k; n = board if board > 0 else k + 1; rest = turn; yaw = turn; at = place
	ours = place != Vector3.INF
	if not ours: at = Vector3(AirbaseArt.PLACES[k], Airbase.top(), 0.0)
func make(G: Node3D) -> void:
	rig = VulcanArt.make(G, at + Vector3(0, 0.03, 0), PI); light = OmniLight3D.new(); light.light_color = Color(1.0, 0.72, 0.42); light.omni_range = 15.0; light.light_energy = 0.0; light.shadow_enabled = false; light.visible = false; G.add_child(light)
	if i > 0 and not ours: cover = Tarp.new(); cover.make(G, at)
	own(i == 0 or ours)
## its body, for those who walk by: round it, and along it as it stands (the barrels, over your head or turned away, are nobody's way)
func solid() -> void: Phys.add_collider(at.x - 1.15, at.y - 0.4, at.z - 1.15, at.x + 1.15, at.y + 1.75, at.z + 1.45, "metal")

## bought: the tarpaulin pulled off it (for all to see, if show); or covered up again (a stage begun in a mode that has not bought it)
func own(yes: bool, show := false) -> void:
	owned = yes; rig.root.visible = yes; Airbase._show(cases, yes)
	if cover == null: return
	if yes: cover.pull(show)
	else: cover.lay()
func reset() -> void: belt = Flak.BELT; reload_t = 0.0; heat = 0.0; hot = false; spun = 0.0; yaw = rest; pitch = 0.0; turn_v = 0.0; firing = false; fired_t = 9.0; out = 0.0; _due = 0.0; _jolt = 0.0; _drawn = Vector4.INF; by = -1; led = false; fire = false
func ready() -> bool: return belt > 0 and reload_t <= 0.0 and not hot and out <= 0.0
func load_up() -> void: if reload_t <= 0.0 and belt < Flak.BELT: reload_t = Flak.RELOAD; _told("belt")
func fill() -> void: belt = Flak.BELT; reload_t = 0.0; heat = 0.0; hot = false; out = 0.0
func _told(what: String) -> void: if tell.is_valid(): tell.call(self, what)

func way() -> Vector3: return Flak.dir(yaw, pitch)
func mouth() -> Vector3: return rig.at(VulcanArt.CRADLE, Flak.MOUTH)
func eye() -> Vector3: return rig.root.global_transform * (Basis(Vector3.UP, yaw) * Flak.EYE)

## turned toward (wy, wp) as fast as its motors can. (ty, tp): how far what it follows has turned by itself in this step: the gun turns
## with that at once, and smoothly makes up for what it is behind. (Only the second, and it hung 0.06 s behind an eye that turned
## steadily: with the crosshair right on the mark every round passed behind what flew across)
func turn_to(wy: float, wp: float, dt: float, ty := 0.0, tp := 0.0) -> void:
	var dy := wrapf(wy - yaw, -PI, PI); var dp := clampf(wp, Flak.LOW, Flak.HIGH) - pitch; var k := 1.0 - exp(-dt * 16.0)
	var sy := clampf(ty + (dy - ty) * k, -Flak.SLEW * dt, Flak.SLEW * dt); turn_v = sy / maxf(dt, 0.0001); yaw = wrapf(yaw + sy, -PI, PI); pitch += clampf(tp + (dp - tp) * k, -Flak.LIFT * dt, Flak.LIFT * dt)

## a step of it: the next belt; the barrels round while its trigger is held (pull) and it can fire; its heat. Each round that leaves goes
## through `shot` (this gun, how long before the step's end it left)
func step(dt: float, pull: bool, shot: Callable) -> void:
	fired_t += dt; if cover != null: cover.step(dt)
	if out > 0.0: out = maxf(0.0, out - dt); if out <= 0.0: _told("back")
	if reload_t > 0.0:
		reload_t -= dt
		if reload_t <= 0.0: reload_t = 0.0; belt = Flak.BELT; _told("ready")
	elif belt <= 0: load_up()
	firing = pull and ready(); spun = move_toward(spun, 1.0 if firing else 0.0, dt * (5.0 if firing else 1.4))
	if firing and spun > 0.55:
		_due += dt * Flak.RATE
		while _due >= 1.0 and belt > 0: _due -= 1.0; belt = maxi(0, belt - Flak.PER); _jolt = 0.030; shot.call(self, _due / Flak.RATE)
		fired_t = 0.0; heat = minf(1.0, heat + dt / Flak.HOT_T)
		if heat >= 1.0: hot = true; _told("hot")
	else:
		_due = 0.0; if fired_t > 0.35: heat = maxf(0.0, heat - dt / Flak.COOL_T)
		if hot and heat <= Flak.CALM: hot = false; _told("cool")

## as it stands now: turned, raised, its barrels round, its jolt, hot; its lids up while the belt is changed; the flash (lit: whether its light is too)
func show(dt: float, lit: bool) -> void:
	if not owned: return
	var o := 0.0; _jolt *= exp(-dt * 30.0); light.visible = lit and firing and spun > 0.55
	if light.visible: light.global_position = mouth() + way() * 0.4; light.light_energy = randf_range(0.6, 2.2) * bright
	if reload_t > 0.0: var past := Flak.RELOAD - reload_t; o = smoothstep(1.0, 2.2, past) * smoothstep(0.6, 2.0, reload_t)
	var look := Vector4(yaw, pitch, o, heat); if look == _drawn and spun <= 0.0 and _jolt < 1e-4: return
	_drawn = look; rig.turn = rad_to_deg(yaw); rig.elev = rad_to_deg(pitch); rig.low = rad_to_deg(Flak.LOW); rig.spin = fposmod(rig.spin + spun * 2900.0 * dt, 360.0); rig.kick = _jolt * randf_range(0.5, 1.0); rig.feed = fposmod(rig.feed + (Flak.RATE * dt if firing else 0.0), 1.0)
	for j in 3: rig.lids[j] = 96.0 * o * (1.0 - 0.12 * j)
	rig.pose(); rig.mat.set_shader_parameter("heat", smoothstep(0.45, 1.0, heat) * 0.8)
