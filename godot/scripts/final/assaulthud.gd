class_name AssaultHud
extends RefCounted
## Stage 최종장2's part of the fight's screen ((다음 버전)): over the view, where to go now (a mark that stands on it, how far off it
## is, an arrow at the edge when it is behind you), theirs your two airmen have seen, what the men about you shout; at the top, in place of the
## count of kills, the five goals as five cells and under them the one you are at: how many are left, the magazines' clock and their
## three charges, how far the radar is, the flag. Hud calls sight() after its own marks and box() for its box at the top.

const GO := Color("ffd23a"); const FOE := Color("ff5260"); const PAL := Color("8fd0ff")
var _pop := {}                     # each cell's flash as its goal is done
var _last := -1

static func on(m) -> bool: return m != null and m.world != null and m.world.field != null and m.world.field.fight != null and m.world.field.fight.on

static func _at(cam: Camera3D, p: Vector3) -> Vector2:
	if cam.is_position_behind(p): return Vector2.INF
	var q := cam.unproject_position(p); return q if q.is_finite() else Vector2.INF

# ---------------- over the view ----------------
func sight(H: Hud, ci, s: Vector2, c: Vector2, touch: bool) -> void:
	var m = H.m; var f: Assault = m.world.field.fight; var cam: Camera3D = m.vcam if m.vcam != null else m.cam; var pl: Player = m.player; var t: float = m.time
	if f.sk == null or m.game.ended: return
	var room := Rect2(Vector2.ZERO, s).grow(-14.0)
	_marked(ci, cam, f, room, t); _said(H, ci, cam, f, room, touch)
	if f.out_t >= 0.0: return
	# the mark: a post with a flag's point at its foot, the number of the goal in a lozenge, how far; at the edge an arrow instead
	# (while a hint stands under the crosshair a mark behind it goes up to stand over it: one of the two could not be read)
	var spots: Array = f.spots(); var tip: float = H._w(m.f_mono, H.hint_text, 12) / 2.0 + 26.0 if H.hint_t > 0.0 and H.hint_at != "map" else 0.0
	for i in spots.size():
		var at: Vector3 = spots[i]; var d := Vector2(at.x - pl.pos.x, at.z - pl.pos.z).length(); var p := _at(cam, at); var a := 1.0 if i == 0 else 0.6
		if d < 3.2: continue
		if absf(p.x - c.x) < tip and p.y > c.y + 30.0 and p.y < c.y + 90.0: p.y = c.y + 30.0
		if p != Vector2.INF and room.has_point(p):
			var r := 11.0 if i == 0 else 8.0; var dim := a * (0.35 if p.distance_to(c) < 46.0 and (m.guns.ads > 0.3 or d < 45.0) else 0.95); _lozenge(ci, p, r + 1.5, Color(0, 0, 0, 0.5 * dim)); _lozenge(ci, p, r, Color(GO, dim))
			H._t(ci, m.f_bold, str(f.at + 1), p.x, p.y - 8.5, 12 if i == 0 else 11, Color(Hud.NIGHT, dim), "center", false); H._t(ci, m.f_mono, "%dm" % roundi(d), p.x, p.y + r + 3.0, 11 if touch else 12, Color(GO, dim), "center")
		elif i == 0 or d < 60.0:
			var yaw := pl.yaw; var dx := at.x - pl.pos.x; var dz := at.z - pl.pos.z; var rot := atan2(dx * cos(yaw) - dz * sin(yaw), -dx * sin(yaw) - dz * cos(yaw)); var w := Vector2(sin(rot), -cos(rot)); var R := Vector2(s.x * 0.30, s.y * (0.30 if not touch else 0.26)); var q := c + Vector2(w.x * R.x, w.y * R.y); var n := w.orthogonal()
			var tri := PackedVector2Array([q + w * 13.0, q - w * 6.0 + n * 9.0, q - w * 6.0 - n * 9.0]); ci.draw_colored_polygon(PackedVector2Array([tri[0] + w * 3.0, tri[1] + n * 3.0 - w * 2.0, tri[2] - n * 3.0 - w * 2.0]), Color(0, 0, 0, 0.45 * a)); ci.draw_colored_polygon(tri, Color(GO, 0.95 * a))
			H._t(ci, m.f_mono, "%dm" % roundi(d), q.x - w.x * 22.0, q.y - w.y * 20.0 - 7.0, 11 if touch else 12, Color(GO, a), "center")
	# what your hands are at: a ring round the crosshair filling
	if f.work:
		ci.draw_arc(c, 30.0, 0, TAU, 48, Color(0, 0, 0, 0.45), 7.0); ci.draw_arc(c, 30.0, 0, TAU, 48, Color(Hud.INK, 0.25), 4.0); ci.draw_arc(c, 30.0, -PI / 2.0, -PI / 2.0 + TAU * clampf(f.use_k, 0.0, 1.0), 48, GO, 4.0)
		H._t(ci, m.f_bold, {"charge": "폭약을 걷어내는 중", "nest": "진지를 무너뜨리는 중"}.get(f.what, "태극기를 올리는 중"), c.x, c.y + 40.0, 13, Hud.INK, "center")

static func _lozenge(ci, p: Vector2, r: float, k: Color) -> void: ci.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -r), p + Vector2(r, 0), p + Vector2(0, r), p + Vector2(-r, 0)]), k)

## those your two have seen: a chevron over the head, small, fading as the word grows old
func _marked(ci, cam: Camera3D, f: Assault, room: Rect2, t: float) -> void:
	if f.mates == null: return
	for e: Enemies.Foe in f.mates.marked:
		if not e.alive: continue
		var p := _at(cam, e.pos + Vector3(0, e.H + 0.35, 0)); if p == Vector2.INF or not room.has_point(p): continue
		var a := clampf(float(f.mates.marked[e]) / 0.8, 0.0, 1.0) * 0.95; var k := Color(FOE, a); var y := p.y - 4.0
		for q: float in [0.0, -5.0]: ci.draw_polyline(PackedVector2Array([Vector2(p.x - 6.0, y - 5.0 + q), Vector2(p.x, y + q), Vector2(p.x + 6.0, y - 5.0 + q)]), Color(0, 0, 0, 0.5 * a), 4.0); ci.draw_polyline(PackedVector2Array([Vector2(p.x - 6.0, y - 5.0 + q), Vector2(p.x, y + q), Vector2(p.x + 6.0, y - 5.0 + q)]), k, 2.0)

## what is shouted within earshot, over whose mouth it comes from; with the name of the one who says it at the edge if he is out of sight
func _said(H: Hud, ci, cam: Camera3D, f: Assault, room: Rect2, touch: bool) -> void:
	var m = H.m; var taken: Array = []; var pl: Player = m.player
	for b: Array in f.sk.barks:
		var man = b[0]; if man == null or man.e == null: continue
		var d: float = man.e.pos.distance_to(pl.pos); var ours: bool = man.us; if d > (60.0 if ours else 42.0): continue
		var a := clampf(float(b[2]) / 0.35, 0.0, 1.0); var tx := str(b[1]); var fs := 12 if touch else 13; var w := H._w(m.f_bold, tx, fs); var p := _at(cam, man.e.pos + Vector3(0, man.e.H + 0.55, 0))
		if p == Vector2.INF or not room.grow_individual(-w / 2.0, -20.0, -w / 2.0, -80.0).has_point(p):
			if not ours: continue
			tx = Mates.NAMES[man.role] + " · " + tx; p = Vector2(room.get_center().x, room.end.y - (118.0 if touch else 96.0))
		for q: Vector2 in taken: if absf(q.x - p.x) < 120.0 and absf(q.y - p.y) < 18.0: p.y = q.y - 18.0
		taken.push_back(p); H._t(ci, m.f_bold, tx, p.x + 1.0, p.y - fs - 5.0, fs, Color(0, 0, 0, 0.6 * a), "center"); H._t(ci, m.f_bold, tx, p.x, p.y - fs - 6.0, fs, Color(PAL if ours else Color("ffd9c0"), a), "center")

# ---------------- the box at the top ----------------
const H1 := 26.0; const H2 := 30.0
## the five goals as cells with the one you are at written out; how far down it all reaches
func box(H: Hud, ci, s: Vector2, c: Vector2, touch: bool) -> float:
	var m = H.m; var f: Assault = m.world.field.fight; var ins: Array = m.safe_in; var g: Game = m.game; var G: Dictionary = Assault.GOALS[f.at]; var fs := 12 if touch else 13
	var w := width(s, ins, touch); var r := Rect2(c.x - w / 2.0, 14.0, w, H1 + H2); H._panel(ci, r, Color(Hud.NIGHT, 0.88) if touch else Hud.PANEL)
	if _last != f.at:
		if _last >= 0 and f.at == _last + 1: _pop[_last] = 1.0
		_last = f.at
	# its name, what is in your bag, the cells
	var bag := Store.won(Store.save.money); var bw := H._t(ci, m.f_mono, bag, r.end.x - 10.0, r.position.y + 6.0, 12, Hud.STEEL, "right", false)
	var nm := "목표 %d · %s" % [f.at + 1, G.name]; H._t(ci, m.f_bold, cut(H, m.f_bold, nm, fs, w - bw - 30.0), r.position.x + 10.0, r.position.y + 5.0, fs, Hud.SODIUM, "left", false)
	var n := Assault.GOALS.size(); var cw := (w - 20.0 - 4.0 * (n - 1)) / n; var y := r.position.y + H1
	for i in n:
		var q := Rect2(r.position.x + 10.0 + i * (cw + 4.0), y, cw, 4.0); var pop: float = _pop.get(i, 0.0)
		if pop > 0.0: _pop[i] = maxf(0.0, pop - 0.02); q = q.grow(2.0 * pop)
		ci.draw_rect(q, Hud.VITAL.lerp(Color.WHITE, pop) if i < f.at or f.out_t >= 0.0 else (Hud.SODIUM if i == f.at else Color(Hud.INK, 0.18)))
	_now(H, ci, Rect2(r.position.x + 10.0, y + 7.0, w - 20.0, 20.0), f, touch); var bottom := r.end.y + 3.0
	var B: Enemies.Foe = g.boss
	if B != null and B.alive:
		bottom += 3.0; var nw := H._t(ci, m.f_title, "보스 · " + B.name, r.position.x, bottom, 13, Color("ffb3a8")); var br := Rect2(r.position.x + nw + 8.0, bottom + 4.0, maxf(100.0, w - nw - 8.0), 7.0); var k := clampf(B.hp / B.max_hp, 0.0, 1.0)
		ci.draw_rect(br, Color(Hud.NIGHT, 0.7)); ci.draw_rect(Rect2(br.position, Vector2(br.size.x * k, 7.0)), Hud.ALARM)
		for q: float in [0.60, 0.28]: ci.draw_line(br.position + Vector2(br.size.x * q, 0), br.position + Vector2(br.size.x * q, 7.0), Color(Hud.NIGHT, 0.9), 2.0)      # (where he does something else: Assault._tower)
		ci.draw_rect(br, Color(Hud.ALARM, 0.5), false, 1.0); bottom += 17.0
	for p: Array in H.pops: var k: float = p[1] / 1.2; H._t(ci, m.f_mono, p[0], r.end.x - 4.0, bottom + 3.0 + 24.0 * k, 13, Color(Hud.SODIUM, 1.0 - k), "right")
	return bottom
static func width(s: Vector2, ins: Array, touch: bool) -> float:
	if not touch: return 372.0
	var c := s.x / 2.0; return clampf(2.0 * minf(c - (Hud.vitals_rect(ins) as Rect2).end.x - 8.0, s.x - 68.0 - float(ins[2]) - 10.0 - c), 200.0, 330.0)
## what fits of a text, ending in … when it does not
static func cut(H: Hud, f: Font, tx: String, fs: int, w: float) -> String:
	if H._w(f, tx, fs) <= w: return tx
	while tx.length() > 2 and H._w(f, tx + "…", fs) > w: tx = tx.left(-1)
	return tx.strip_edges() + "…"

## the line of the goal you are at
func _now(H: Hud, ci, r: Rect2, f: Assault, touch: bool) -> void:
	var m = H.m; var fs := 12 if touch else 13; var beat := 0.5 + 0.5 * sin(m.time * PI / 0.35) * (0.0 if H.calm() else 1.0); var y := r.position.y
	match str(Assault.GOALS[f.at].k):
		"hq":
			var n := f.left(["ring_l", "ring_r", "inside"]); var tx := "포위한 적 %d명" % n if n > 0 else "상황실의 두 사람에게 가세요"; H._t(ci, m.f_bold, cut(H, m.f_bold, tx, fs, r.size.x), r.position.x, y + 2.0, fs, Hud.INK, "left", false)
			if n > 0: _bar(ci, Rect2(r.end.x - r.size.x * 0.42, y + 9.0, r.size.x * 0.42, 5.0), 1.0 - n / float(maxi(1, f.ring0)), Hud.SODIUM)
		"store":
			var L := ceili(f.clock); var soon := f.clock <= 30.0; var k := Hud.ALARM if soon else Hud.INK; var x := r.position.x + H._t(ci, m.f_mono, "%d:%02d" % [L / 60, L % 60], r.position.x, y - 2.0, 18 + (roundi(2.0 * beat) if soon else 0), k, "left", false) + 12.0
			H._t(ci, m.f_bold, cut(H, m.f_bold, "폭약이 터지기까지", fs, r.end.x - 70.0 - x), x, y + 2.0, fs, Hud.STEEL, "left", false)
			for i in f.charges.size():
				var q := Vector2(r.end.x - 52.0 + i * 20.0, y + 11.0); var done: bool = f.charges[i].done; var b := Rect2(q - Vector2(7, 6), Vector2(14, 12)); ci.draw_rect(b, Hud.VITAL if done else Color(FOE, 0.55 + 0.45 * beat if soon else 1.0), done, 1.5)
				if done: ci.draw_polyline(PackedVector2Array([q + Vector2(-4, 0), q + Vector2(-1, 3), q + Vector2(4, -3)]), Hud.NIGHT, 2.0)
				else: ci.draw_line(q + Vector2(0, -6), q + Vector2(0, 6), FOE, 1.5); ci.draw_line(q + Vector2(-7, 0), q + Vector2(7, 0), FOE, 1.5)
		"radar":
			var k := f.held / Assault.HOLD_T; var tx := "레이더 앞의 적을 몰아내세요" if not f.told.has("radar") else ("적이 안에 있음 · %d명" % int(f.lull) if f.lull > 0 else ("레이더로 돌아가세요" if f.away else "레이더 켜는 중")); var hot: bool = f.told.has("radar") and (f.lull > 0 or f.away)
			var tw := r.size.x * 0.5; H._t(ci, m.f_bold, cut(H, m.f_bold, tx, fs, tw if f.told.has("radar") else r.size.x), r.position.x, y + 2.0, fs, Hud.ALARM.lerp(Hud.INK, 0.4 * beat) if hot else Hud.INK, "left", false)
			if f.told.has("radar"): var pw := H._t(ci, m.f_mono, "%d%%" % floori(k * 100.0), r.end.x, y + 1.0, 14, Hud.INK, "right", false); _bar(ci, Rect2(r.position.x + tw + 6.0, y + 8.0, r.size.x - tw - pw - 14.0, 6.0), k, Hud.STEEL if hot else Hud.VITAL)
		"apron":
			var tx := "기관총 진지 · 옆이나 뒤로 돌아가세요" if f.manned() else ("다른 병사가 총을 잡으러 갑니다" if f.taken() else "총이 비었습니다 · 진지를 무너뜨리세요")
			H._t(ci, m.f_bold, cut(H, m.f_bold, tx, fs, r.size.x), r.position.x, y + 2.0, fs, Hud.INK, "left", false)
		"tower":
			var tx := "강하 대대장을 찾으세요" if f.phase == 0 else ("강하 대대장을 쓰러뜨리세요" if f.chief != null else ("깃대에 태극기를 올리세요" if f.out_t < 0.0 else "기지를 되찾았습니다")); H._t(ci, m.f_bold, cut(H, m.f_bold, tx, fs, r.size.x), r.position.x, y + 2.0, fs, Hud.INK, "left", false)
static func _bar(ci, r: Rect2, k: float, col: Color) -> void: ci.draw_rect(r, Color(Hud.INK, 0.14)); ci.draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(k, 0.0, 1.0), r.size.y)), col)
