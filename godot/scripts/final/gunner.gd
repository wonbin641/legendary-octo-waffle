class_name Gunner
extends RefCounted
## A hired man of 최종장1's ridge (1.110.0, the owner's: "군인 고용할수 있게해. 1명당10만원임. 발칸 사고 군인 고용안하면 노는
## 발칸이 생김"): he sits at one of the guns you have bought and fires it by himself. He is a fair shot and no more: he takes a moment to see
## what comes, his aim wanders, he fires in bursts, lets the barrels cool and has the same minute to wait for a fresh belt; and he leaves
## alone what you, or another man, are already at. Take his gun yourself and he runs over to the one you left. Where he is and what he is doing
## is reckoned here; how he looks: RidgeCrew.

const RUN := 4.6; const CLIMB := 1.2          # m/s along the ridge; s to get in or out of the seat
const SEE := [0.55, 1.15]; const BURST := [0.65, 1.15]; const REST := [0.45, 1.0]      # s: till he has seen a new one; how long he fires; how long he then looks
const WANDER := 0.0090                         # how far off his aim is, as a rule (radians)
const FAR := 0.86                              # how much of the gun's reach he uses

var seat: Flak; var gun: Mount = null; var no := 0
var state := "sit"; var st := 0.0; var at := Vector3.ZERO; var yaw := 0.0; var path: Array = []; var gone := 0.0      # (gone: how far he has run, for his stride)
var mark = null; var fire := false; var see_t := 0.0; var on_t := 0.0; var off_t := 0.0
var _out: Mount = null      # (the gun he is getting down from)
var err := Vector2.ZERO; var R := RandomNumberGenerator.new(); var shots := 0; var hits := 0

func _init(s: Flak, k: int) -> void: seat = s; no = k; R.seed = 2400 + k * 7
func go(s: String) -> void: state = s; st = 0.0
## put at a gun, in its seat at once
func man(m: Mount) -> void: gun = m; m.man = self; at = _by(m); go("sit"); drop()
func _by(m: Mount) -> Vector3: return m.at + Vector3(0, 0, 0.9).rotated(Vector3.UP, m.rest)      # (where the seat is)
func drop() -> void: mark = null; fire = false; see_t = 0.4; on_t = 0.0; off_t = 0.0
## sent to a gun: out of the seat he has, along the ridge, into that one
func send(m: Mount) -> void:
	if gun != null and gun.man == self: gun.man = null
	if gun != null: _out = gun
	var from := at; gun = m; m.man = self; drop(); path = seat.ab.way(from, seat.ab.behind(m, 2.2)); go("off" if state == "sit" else "run")
	if seat.raid != null and seat.raid.co != null: seat.raid.co.sent(self)
func come(m: Mount, from: Vector3) -> void: at = from; state = "run"; gun = null; send(m); go("run")

func step(dt: float) -> void:
	st += dt; fire = false; err = err * exp(-dt * 0.9) + Vector2(R.randfn(0.0, 1.0), R.randfn(0.0, 1.0)) * WANDER * sqrt(1.8 * dt)
	match state:
		"off": if st >= CLIMB * 0.7: at = seat.ab.behind(_out, 2.2); go("run")
		"run":
			var left := RUN * dt
			while left > 0.0 and not path.is_empty():
				var to: Vector3 = path[0] - at; to.y = 0.0; var d := to.length()
				if d <= left: left -= d; at += to; path.pop_front(); continue      # (the way is told on the flat: his feet find the ground themselves, below)
				at += to / d * left; yaw = lerp_angle(yaw, atan2(-to.x, -to.z), 1.0 - exp(-dt * 11.0)); left = 0.0
			gone += RUN * dt; at = at.lerp(seat.ab.stand(at.x, at.z), 1.0 - exp(-dt * 14.0))
			if path.is_empty(): go("climb" if gun != null else "wait")      # (협동: one with no gun free for him waits beside them, CrewRaid)
		"climb": yaw = lerp_angle(yaw, gun.yaw, 1.0 - exp(-dt * 8.0)); if st >= CLIMB: at = _by(gun); go("sit")
		"sit": _work(dt)

## at the gun: what to shoot at, onto it, and at it
func _work(dt: float) -> void:
	yaw = gun.yaw; if gun.reload_t > 0.0: mark = null; return
	if seat.raid.co != null and not seat.raid.co.leads: return      # (협동: what he does with it his gun tells; the host's copy has him)
	var slow: float = seat.raid.slow(); if mark != null and (not mark.live or not _can(mark)): mark = null; see_t = R.randf_range(SEE[0], SEE[1]) * slow
	if mark == null:
		see_t -= dt; if see_t > 0.0: return
		mark = _pick(); if mark == null: see_t = 0.25; return
		on_t = 0.0; off_t = R.randf_range(0.0, 0.3)
	var lead := Flak.lead_of(gun.mouth(), mark, dt); var d := (lead - gun.eye()).normalized(); var wy := atan2(-d.x, -d.z) + err.x; var wp := asin(clampf(d.y, -1.0, 1.0)) + err.y
	gun.turn_to(wy, wp, dt)
	var near: bool = gun.way().angle_to(d) < seat.raid.girth(mark) / lead.distance_to(gun.at) + WANDER * 1.6
	if on_t > 0.0:
		on_t -= dt; fire = near or on_t > 0.25
		if on_t <= 0.0: off_t = R.randf_range(REST[0], REST[1]) * slow
	else:
		off_t -= dt
		if near and off_t <= 0.0 and gun.heat < 0.62 and not gun.hot: on_t = R.randf_range(BURST[0], BURST[1])
func _can(f) -> bool:
	var to: Vector3 = f.at - gun.eye(); var d := to.length(); return d < Flak.V * Flak.LIFE * FAR and to.y / maxf(d, 1.0) > -0.12 and seat.raid.seen(f)
## the one that will do harm soonest, and is not far round to turn to; what somebody is at already, and what is under your own crosshair, last
func _pick():
	var best = null; var b := 1e9; var you: Vector3 = Flak.dir(seat.player.yaw, seat.player.pitch); var e := seat.you()
	for f in seat.raid.list:
		if not f.live or not _can(f): continue
		var to: Vector3 = f.at - gun.eye(); var d := to.length(); var s: float = d / maxf(20.0, f.vel.length()); if f.state == "dive": s *= 0.45
		if f.kind == "msl": s *= 0.6
		elif f.kind == "man": s = 6.0 + d * 0.01
		elif f.heavy: s = 9.0 + d * 0.008
		s += absf(wrapf(atan2(-to.x, -to.z) - gun.yaw, -PI, PI)) * 1.6
		if not f.heavy:
			if you.angle_to(f.at - e) < 0.12: s += 9.0
			for m: Mount in seat.ab.posts: if m.man != null and m.man != self and m.man.mark == f: s += 12.0
		if s < b: b = s; best = f
	return best
