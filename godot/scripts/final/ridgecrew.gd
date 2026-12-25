class_name RidgeCrew
extends RefCounted
## The airmen on 최종장1's ridge, as you see them ((다음 버전), the owner's: "군인 고용할수 있게해", "발칸 탄창가는 … 실제로는
## 1분정도 걸림"): the men you hire (Gunner reckons where each is and what he is doing; here he runs along the ridge, climbs over the rim and
## sits at his gun, turns with it, and rests his hands while its belt is changed), and two more who belong to the ridge and cost nothing:
## they stand by your gun with a box each, and when a gun of yours wants its belt they carry it there, work beside it till it is loaded, and
## come back. With two guns empty at once each takes one. They only show what goes on: a belt takes its minute whether they are there or not.

const PACE := 3.4                              # m/s with a box between their hands
const BY := 1.68; const OFF := 1.20; const NEAR_ := 0.62      # how far from the gun's middle they stand at work; how far round from its barrels (radians), one on either side; barrels turned nearer to one than this: he moves on
const OUT := 2.45                              # how far from its middle they go round a gun
const HOME := [Vector2(2.38, 2.86), Vector2(-2.42, 2.70)]     # where they stand when nothing is wanted, by your gun

class Hand:
	var rig: TrooperArt.Rig; var n: Node3D; var sd := 1.0; var at := Vector3.ZERO; var yaw := 0.0; var way: Array = []; var gun: Mount = null; var busy := false; var went := 0.0      # (busy: at the gun, his box set down)
var ab: Airbase; var gunners: Array = []; var hands: Array[Hand] = []; var shown := true

func _init(a: Airbase) -> void:
	ab = a
	for i in Battery.most(): var n := Node3D.new(); n.name = "Gunner%d" % (i + 1); a.G.add_child(n); var r := TrooperArt.make(n, "crew"); r.around(a._col("horizon"), a._col("zenith"), Color(0.30, 0.26, 0.19)); r.ground = AirbaseArt.lay; n.visible = false; gunners.push_back([r, n])
	for i in 2:
		var h := Hand.new(); h.n = Node3D.new(); h.n.name = "Loader%d" % (i + 1); a.G.add_child(h.n); h.rig = TrooperArt.make(h.n, "loader"); h.rig.around(a._col("horizon"), a._col("zenith"), Color(0.30, 0.26, 0.19)); h.rig.ground = AirbaseArt.lay; h.sd = 1.0 - 2.0 * i; hands.push_back(h)
	begin()
func gone() -> void:
	for h in hands: h.gun = null
	hands.clear(); gunners.clear(); ab = null
func _home(h: Hand) -> Vector3: var q: Vector2 = HOME[0 if h.sd > 0.0 else 1]; return Airbase.floor_at(ab.posts[0].at.x + q.x, q.y)
## a raid begun: the two by your gun, their boxes beside them
func begin() -> void:
	for h in hands: h.at = _home(h); h.yaw = PI + 0.25 * h.sd; h.way.clear(); h.gun = null; h.busy = false; h.rig.act = ""; h.rig.box = 0.0; h.rig.bare = 1.0; h.rig.busy = 0.0; h.rig.put = false; _put(h.rig, h.n, h.at, h.yaw)
## all of them there, or not (the film has the ridge without them)
func show(on: bool) -> void:
	shown = on
	for h in hands: h.n.visible = on
	if not on: for g: Array in gunners: g[1].visible = false
func _put(r: TrooperArt.Rig, n: Node3D, at: Vector3, yaw: float) -> void: r.pos = at; r.yaw = yaw; n.transform = Transform3D(Basis(Vector3.UP, yaw), at)

func step(dt: float, seat: Flak) -> void:
	if not shown: return
	var cam := ab.G.get_viewport().get_camera_3d(); var c := cam.global_transform if cam != null else Transform3D(Basis.IDENTITY, Vector3(0, 17, 30)); var lens := tan(deg_to_rad(cam.fov) * 0.5) / 0.7 if cam != null else 1.0
	for i in gunners.size():
		var n: Node3D = gunners[i][1]; var on := i < seat.men.size(); if n.visible != on: n.visible = on; gunners[i][0].put = false
		if on: _gunner(seat.men[i], gunners[i][0], n, dt); gunners[i][0].go(dt, c, c.origin.distance_to(n.position) * lens)
	for h in hands: _hand(h, dt); h.rig.go(dt, c, c.origin.distance_to(h.at) * lens)

## a hired man: in the seat the gun carries him; between it and the ground he climbs; on the ridge he runs
func _gunner(g: Gunner, r: TrooperArt.Rig, n: Node3D, dt: float) -> void:
	var s := 0.0; var m := g.gun
	match g.state:
		"sit": s = 1.0
		"climb": s = clampf(g.st / Gunner.CLIMB, 0.0, 1.0)
		"off": s = 1.0 - clampf(g.st / (Gunner.CLIMB * 0.7), 0.0, 1.0); for q: Mount in ab.posts: if absf(q.at.x - g.at.x) < 1.5: m = q      # (he is sent to another already: the one he climbs out of)
	if s <= 0.0 and g.state == "run" or m == null: r.seat = 0.0; _put(r, n, g.at, g.yaw + PI); return
	var O := m.at + Vector3(0, 0.03, 0); var B := Basis(Vector3.UP, m.yaw + PI)
	if g.state != "sit": r.spot = B.transposed() * (Airbase.floor_at(m.at.x, m.at.z + 2.2) - O); r.spot_yaw = wrapf(g.yaw - m.yaw, -PI, PI)
	r.seat = maxf(s, 0.001); r.seat_pitch = m.pitch; r.seat_rest = m.reload_t > 0.0; r.shake = move_toward(r.shake, 1.0 if m.firing else 0.0, dt * 8.0); _put(r, n, O, m.yaw + PI)

## which guns want their belts: yours that you sit at first, then the one that has longest to go
func wants() -> Array:
	var l: Array = ab.posts.filter(func(m: Mount) -> bool: return m.owned and m.reload_t > 0.5); var you: Mount = ab.raid.seat.gun if ab.raid != null else null
	l.sort_custom(func(a: Mount, b: Mount) -> bool: return (a.reload_t + (100.0 if a == you else 0.0)) > (b.reload_t + (100.0 if b == you else 0.0))); return l
func _hand(h: Hand, dt: float) -> void:
	var l := wants(); var i := 0 if h.sd > 0.0 else 1; var want: Mount = null if l.is_empty() else (l[mini(i, l.size() - 1)] as Mount)
	if h.gun != null and h.gun.reload_t > 0.5 and l.size() > 1 and hands[1 - i].gun != h.gun: want = h.gun      # (already at one: he sees it through)
	if want != h.gun: h.gun = want; h.busy = false; h.way = _way(h, want)
	elif want != null and h.busy and absf(angle_difference(_round(want, h.at), want.yaw + PI)) < NEAR_: h.busy = false; h.way = _way(h, want)
	if h.way.is_empty() and not h.busy and want != null: h.busy = true
	var r := h.rig; var going := not h.way.is_empty(); r.act = "carry" if going else ("work" if h.busy else "bare"); h.went = 0.0
	if going and r.box > 0.93:
		var left := PACE * dt * (0.82 if h.way.size() < 2 and h.at.distance_to(h.way[0]) < 0.6 else 1.0); h.went = left
		while left > 0.0 and not h.way.is_empty():
			var to: Vector3 = h.way[0] - h.at; to.y = 0.0; var d := to.length()
			if d <= left: left -= d; h.at += to; h.way.pop_front(); continue
			h.at += to / d * left; h.yaw = lerp_angle(h.yaw, atan2(to.x, to.z), 1.0 - exp(-dt * 9.0)); left = 0.0
	elif not going:
		var m: Mount = h.gun if h.busy else null; var face := atan2(m.at.x - h.at.x, m.at.z - h.at.z) if m != null else PI + 0.25 * h.sd; h.yaw = lerp_angle(h.yaw, face, 1.0 - exp(-dt * 6.0))
	h.at = h.at.lerp(Airbase.floor_at(h.at.x, h.at.z), 1.0 - exp(-dt * 14.0)); r.mark = (ab.raid.seat.lead_on.at if ab.raid != null and ab.raid.seat.lead_on != null else Vector3.INF) if not going and not h.busy else Vector3.INF; _put(r, h.n, h.at, h.yaw)

static func _round(m: Mount, p: Vector3) -> float: return atan2(p.x - m.at.x, p.z - m.at.z)
static func _spot(m: Mount, a: float, r: float) -> Vector3: return Vector3(m.at.x + sin(a) * r, 0.0, m.at.z + cos(a) * r)
## round a gun from one side of it to another, not before its barrels (the last point is left to the caller)
static func _arc(m: Mount, a: float, b: float, r: float) -> Array:
	var d := angle_difference(a, b); var barrels := angle_difference(a, m.yaw + PI)
	if absf(d) > 0.3 and (barrels * signf(d)) > 0.0 and absf(barrels) < absf(d): d -= TAU * signf(d)
	var out: Array = []; var n := int(ceil(absf(d) / 0.42)); for i in range(1, n + 1): out.push_back(_spot(m, a + d * i / n, r))
	return out
## his way to beside gun m (null: back to where he stands): out of the ring he is in, along the ridge, and round that gun to his side of it
func _way(h: Hand, m: Mount) -> Array:
	var on: Mount = null; var out: Array = []; for q: Mount in ab.posts: if Vector2(h.at.x - q.at.x, h.at.z - q.at.z).length() < 4.4: on = q
	var to := m if m != null else ab.posts[0]; var a1 := _round(to, _home(h)) if m == null else m.yaw + PI + OFF * h.sd; var end := _home(h) if m == null else _spot(m, a1, BY); var a0 := _round(on, h.at) if on != null else 0.0
	if on != to:
		var dir := signf(to.at.x - h.at.x); if on != null: out = _arc(on, a0, atan2(dir * 2.9, 1.9), OUT + 0.3)
		var p := Airbase.path(out[-1] if not out.is_empty() else h.at, to.at + Vector3(0, 0, 2.2)); p.pop_back(); out.append_array(p); a0 = atan2(-dir * 2.9, 1.9)
	out.append_array(_arc(to, a0, a1, OUT)); out.push_back(end); return out
