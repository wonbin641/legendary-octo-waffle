class_name RealmHud
extends RefCounted
## A realm battle's screen: the match at the top (the sanctum's two gauges, or the siege's clock, wards and nucleus) with
## the two sides' rosters beside it; your health, shield and people at the bottom left; your weapon at the bottom right
## (rounds, or the sword's three blows, or the staff's heat); what you can do and how soon along the bottom; over the
## view, your people's own crosshair, the marks of hits, the foes shown to you, and the screen's own moments.

const BLUE := Color("5f9cff"); const RED := Color("ff5260"); const GOLD := Color("ffd66b"); const VIOLET := Color("b892ff"); const CYAN := Color("8ff7ea")
const INITIAL := {"elf": "엘", "dwarf": "드", "orc": "오", "demon": "악"}
const BOMB_SHORT := {"oil": "기름", "gravity": "중력", "smoke": "연막"}
const ALT := {"elf": "차징 사격", "dwarf": "연금술 유탄", "orc": "사슬 도끼", "demon": "흡수 광선"}

var h: Hud
var veil: ColorRect = null

func draw(hud: Hud, ci, s: Vector2, c: Vector2, touch: bool) -> void:
	h = hud; var rm: Realm = h.m.game.rm; var f := rm.me
	if f == null: return
	_veils(ci, s, c, rm, f)
	_marks(ci, rm, f)
	if f.alive: _cross(ci, s, c, rm, f)
	_hits(ci, c, rm)
	_top(ci, s, c, rm, touch)
	h._feed(ci, s, touch, h.m.f_body, h.m.f_mono)
	var card := recap_on(rm, f)   # (the siege, down: the card of how you fell takes the place of what only the living use)
	var on_him := rm.eye() != null   # (6-A, down for good and looking on with an ally: his health, and nothing of what only the living use)
	if not card: _vitals(ci, s, touch, rm, rm.eye() if on_him else f)
	if not on_him: _weapon(ci, s, touch, rm, f)
	if RaidLoot.wearing("frame_obsidian") and not card and not on_him: _frame(ci, s, touch)   # (the tower conqueror's frame round both)
	if not touch and not card and not on_him: _chips(ci, s, c, rm, f)
	if not card and not on_him: _tower(ci, s, touch, rm, f)
	if card: _recap(ci, s, c, rm, f)   # (how you fell, while you wait)
	else: _prompt(ci, s, c, touch, rm, f)

# ---------------- over the view ----------------
func _veils(ci, s: Vector2, c: Vector2, rm: Realm, f: Realm.Fighter) -> void:
	var t: float = h.m.time
	if f.alive and h.m.cam != null and rm.kit.in_smoke(h.m.cam.global_position): ci.draw_rect(Rect2(Vector2.ZERO, s), Color(0.42, 0.28, 0.66, 0.62))   # in the smoke: little to see
	if f.alive and f.race == "orc" and f.ult_t > 0.0: h._glow(ci, "hurt", 0.55 + 0.3 * sin(t * 9.0))   # the warlord's red, beating
	if f.alive and f.race == "demon" and f.ult_t > 0.0: h._glow(ci, "low", 0.5 + 0.2 * sin(t * 5.0))
	if f.alive and f.burn_t > 0.0: h._glow(ci, "hurt", 0.35)
	if not f.alive: h._glow(ci, "down", 0.35 if rm.eye() != null else 1.0)   # (looking on with an ally: the fight is to be seen)
	if rm.flash.has("overload"): h._glow(ci, "hurt", float(rm.flash.overload) / 0.35 * 0.6)
	if f.alive and f.relic_t > 0.0: h._glow(ci, "low", 0.35 + 0.15 * sin(t * 12.0))   # (the eclipse overload: the view's edge darkly red while it holds)
	if rm.flash.has("parry"):
		var a := float(rm.flash.parry) / 0.25; ci.draw_arc(c, 30.0 + (1.0 - a) * 60.0, 0.0, TAU, 40, Color(0.9, 0.97, 1.0, a), 3.0)
	# the dagger's finishing blow: for a moment the view is black and white, turned inside out
	var on := rm.flash.has("execute")
	if on and veil == null and ci is Control:
		veil = ColorRect.new(); veil.set_anchors_preset(Control.PRESET_FULL_RECT); veil.mouse_filter = Control.MOUSE_FILTER_IGNORE; veil.show_behind_parent = true
		var sh := Shader.new(); sh.code = "shader_type canvas_item;\nuniform sampler2D screen : hint_screen_texture, filter_linear;\nvoid fragment() { vec3 c = texture(screen, SCREEN_UV).rgb; float l = dot(c, vec3(0.299, 0.587, 0.114)); COLOR = vec4(vec3(1.0 - l), 1.0); }"
		var sm := ShaderMaterial.new(); sm.shader = sh; veil.material = sm; (ci as Control).add_child(veil)
	if veil != null and is_instance_valid(veil): veil.visible = on

## no realm battle on: the dagger's black and white is off (the battle left within its 0.15 s, by giving the stage up or its
## end, it stayed over the screen of the menu and the stages after, 1.76.1, the review's E-2)
func veil_off() -> void:
	if veil != null and is_instance_valid(veil): veil.visible = false

## your side over their heads, the foes shown to you through whatever stands between, what the match is about
func _marks(ci, rm: Realm, f: Realm.Fighter) -> void:
	var cam: Camera3D = h.m.vcam
	if cam == null: return
	var room := Rect2(Vector2(-200, -200), ci.size + Vector2(400, 400)); var fm: Font = h.m.f_mono
	for o: Realm.Fighter in rm.all:
		if o.me or not o.alive: continue
		if int(o.brain.get("pal", 9)) < 4: continue   # (협동: his name and his health are over him already: CoopHud)
		var top := o.pos + Vector3(0, o.H + 0.75, 0)
		if cam.is_position_behind(top): continue
		var p := cam.unproject_position(top)
		if not p.is_finite() or not room.has_point(p): continue
		if o.team == f.team:
			if top.distance_to(cam.global_position) < 90.0: ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-6, -8), p + Vector2(6, -8), p + Vector2(0, 0)]), BLUE)
			if o.carrying: ci.draw_rect(Rect2(p.x - 4, p.y - 22, 8, 12), Color("ff9a3a"))
		else:
			if o.mark_t > 0.0:   # shown: a violet diamond on him, whatever is in the way
				var q := cam.unproject_position(o.feet_mid())
				ci.draw_polyline(PackedVector2Array([q + Vector2(0, -13), q + Vector2(10, 0), q + Vector2(0, 13), q + Vector2(-10, 0), q + Vector2(0, -13)]), VIOLET, 2.0)
			if o.carrying: ci.draw_rect(Rect2(p.x - 5, p.y - 16, 10, 14), RED)
	for q: Dictionary in rm.mode.marks():
		var at: Vector3 = q.at
		if cam.is_position_behind(at): continue
		var p := cam.unproject_position(at)
		if not p.is_finite() or not room.has_point(p): continue
		var col := Color(str(q.c)); var d := at.distance_to(cam.global_position)
		ci.draw_polyline(PackedVector2Array([p + Vector2(0, -8), p + Vector2(7, 0), p + Vector2(0, 8), p + Vector2(-7, 0), p + Vector2(0, -8)]), col, 2.0)
		h._t(ci, fm, "%s %dm" % [str(q.label), int(d)], p.x, p.y + 10, 10, col, "center")

func _cross(ci, s: Vector2, c: Vector2, rm: Realm, f: Realm.Fighter) -> void:
	var ink := Color(str(Store.settings.get("crossColor", "ece6d8"))); var t: float = h.m.time
	match f.race:
		"elf":
			for d: Vector2 in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]: ci.draw_line(c + d * 5.0, c + d * 12.0, ink, 1.5)
			if f.charge > 0.0:   # the heavy shot drawn: a ring that closes, gold when it is full
				var q := minf(1.0, f.charge / float(Races.XBOW.charge))
				ci.draw_arc(c, 18.0, -PI / 2.0, -PI / 2.0 + TAU * q, 32, GOLD if f.charged else CYAN, 2.5)
			if f.gauge >= float(Races.GAUGE.max):   # the star rain ready: a little constellation about the mark
				for i in 5: var a := i * TAU / 5.0 + t * 0.6; ci.draw_circle(c + Vector2(cos(a), sin(a)) * 26.0, 1.6, VIOLET)
		"dwarf":
			var fov := deg_to_rad(h.m.cam.fov) if h.m.cam != null else 1.2
			var r := maxf(10.0, tan(float(Races.CANNON.spread)) * (s.y * 0.5) / tan(fov * 0.5))
			ci.draw_arc(c, r, 0.0, TAU, 36, ink, 1.5); ci.draw_circle(c, 1.6, ink)
		"orc":
			for sg: float in [-1.0, 1.0]: ci.draw_polyline(PackedVector2Array([c + Vector2(sg * 16, -9), c + Vector2(sg * 9, 0), c + Vector2(sg * 16, 9)]), ink, 2.0)
			for i in 3: ci.draw_circle(c + Vector2((i - 1) * 9.0, 22.0), 3.0, SODIUM_if(i < f.combo or (i == f.combo and f.swing_t > 0.0)))
		"demon":
			ci.draw_circle(c, 1.8, ink); ci.draw_arc(c, 9.0, 0.0, TAU, 24, Color(ink, 0.5), 1.0)
			var crit := float(Races.RUNE.core_crit) if f.rune("dm_core") else float(Races.STAFF.crit)
			var a0 := deg_to_rad(20.0); var a1 := deg_to_rad(160.0); var q := clampf(f.heat / 100.0, 0.0, 1.0)   # the heat: an arc under the mark
			ci.draw_arc(c, 24.0, a0, a1, 24, Color(0.9, 0.9, 0.9, 0.2), 3.0)
			var hot := f.heat >= crit; var col := Color(1.0, 0.25, 0.1) if hot else Color(1.0, 0.65, 0.2)
			if f.ult_t > 0.0: ci.draw_arc(c, 24.0, 0.0, TAU, 40, Color(1.0, 0.35, 0.1, 0.7 + 0.3 * sin(t * 14.0)), 3.0)   # the furnace: a ring of fire, shut
			elif f.seal_t > 0.0: ci.draw_arc(c, 24.0, a0, a1, 24, Color(0.6, 0.6, 0.7, 0.9), 3.0)
			elif q > 0.0 and (f.heat < 95.0 or fmod(t, 0.2) < 0.12): ci.draw_arc(c, 24.0, a1 - (a1 - a0) * q, a1, 24, col, 3.0)
			var ac := a1 - (a1 - a0) * crit / 100.0; ci.draw_line(c + Vector2(cos(ac), sin(ac)) * 20.0, c + Vector2(cos(ac), sin(ac)) * 28.0, Color.WHITE, 1.5)

func SODIUM_if(on: bool) -> Color: return Hud.SODIUM if on else Color(0.9, 0.9, 0.9, 0.25)

## hits: a white cross; a head: a gold diamond bursting apart and a violet glow that lingers a moment
func _hits(ci, c: Vector2, rm: Realm) -> void:
	for q: Dictionary in rm.marks:
		var t := float(q.t)
		if q.get("mend", false):   # (a stroke of the hammer on the turret: what it got back, rising)
			h._t(ci, h.m.f_bold, "포탑 +%d" % roundi(float(q.dmg)), c.x, c.y - 66.0 - t * 34.0, 15, Color(Hud.VITAL, 1.0 - t / 0.6), "center"); continue
		if bool(q.head):
			if t < 0.15: ci.draw_circle(c, 26.0, Color(0.7, 0.5, 1.0, 0.28 * (1.0 - t / 0.15)))
			if t < 0.35:
				var a := 1.0 - t / 0.35; var o := 6.0 + t * 90.0
				for d: Vector2 in [Vector2(0, -1), Vector2(1, 0), Vector2(0, 1), Vector2(-1, 0)]:
					var p := c + d * o; var x := Vector2(-d.y, d.x)
					ci.draw_colored_polygon(PackedVector2Array([p + d * 7.0, p + x * 5.0, p - d * 3.0, p - x * 5.0]), Color(GOLD, a))
		elif t < 0.25:
			var a := 1.0 - t / 0.25; var col := Color(CYAN if q.get("thing", false) else Color.WHITE, a); var sc := clampf(0.8 + float(q.dmg) / 90.0, 0.8, 1.7)
			for d: Vector2 in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]: ci.draw_line(c + d.normalized() * 3.0 * sc, c + d.normalized() * 14.0 * sc, col, 2.0)

# ---------------- the match, at the top ----------------
func _top(ci, s: Vector2, c: Vector2, rm: Realm, touch := false) -> void:
	var H := rm.mode.hud(); var fm: Font = h.m.f_mono; var fb: Font = h.m.f_bold
	var w := minf(380.0, s.x * 0.5); var x0 := c.x - w / 2.0; var y0 := 12.0; var hh := 74.0
	h._panel(ci, Rect2(x0, y0, w, hh))
	h._t(ci, fm, str(H.get("title", "")), c.x, y0 + 5, 11, Hud.STEEL, "center", false)
	if H.has("us"):   # the sanctum: the two gauges, a tick at the half, the rounds won as pips
		for i in 2:
			var team := "us" if i == 0 else "them"; var col := BLUE if i == 0 else RED; var by := y0 + 24.0 + i * 15.0; var bx := x0 + 46.0; var bw := w - 110.0
			var v := clampf(float(H[team]) / 100.0, 0.0, 1.0)
			h._t(ci, fm, "우리" if i == 0 else "적", x0 + 10, by - 3, 11, col, "left", false)
			ci.draw_rect(Rect2(bx, by, bw, 9), Color(1, 1, 1, 0.1)); ci.draw_rect(Rect2(bx, by, bw * v, 9), col)
			ci.draw_line(Vector2(bx + bw * float(H.mark) / 100.0, by - 1), Vector2(bx + bw * float(H.mark) / 100.0, by + 10), Color(1, 1, 1, 0.6), 1.0)
			h._t(ci, fm, "%d%%" % int(float(H[team])), bx + bw + 6, by - 3, 11, Hud.INK, "left", false)
			for k in 2: ci.draw_circle(Vector2(x0 + w - 22.0 + k * 11.0, by + 4.5), 3.5, col if int(H.wins[team]) > k else Color(1, 1, 1, 0.16))
	elif H.has("lone"):   # on your own (6-1, 6-B): the boss's bar once he is awake (or the place's name), how many of them are left, your warriors
		_lone(ci, s, c, touch, H, x0, y0, w, hh); return
	elif H.has("party"):   # 6-A: the lord's bar (his shield over it, his phases as pips) or the section's count; the party beside
		_raid(ci, s, c, rm, H, x0, y0, w, hh); return
	elif H.has("halls"):   # 6-2: the four landmarks, each its people's initial and what it has left (yours edged blue, one just struck edged white); a broken one crossed out
		var hs: Array = H.halls; var tw := (w - 24.0 - 3.0 * 8.0) / 4.0
		for i in hs.size():
			var q: Dictionary = hs[i]; var tx := x0 + 12.0 + i * (tw + 8.0); var ty := y0 + 21.0
			var col := Color(str(Races.R[q.race].col)); var up := float(q.q) > 0.0; var mine: bool = q.mine
			ci.draw_rect(Rect2(tx, ty, tw, 26), Color(col, 0.24 if up else 0.06))
			ci.draw_rect(Rect2(tx, ty, tw, 26), (BLUE if mine else (Color.WHITE if bool(q.hit) else Color(col, 0.75))) if up else Color(1, 1, 1, 0.15), false, 2.0 if mine else 1.0)
			h._t(ci, fb, str(INITIAL[q.race]) + (" 우리" if mine else ""), tx + 6, ty + 2, 12, Hud.INK if up else Hud.STEEL, "left", false)
			if up: ci.draw_rect(Rect2(tx + 4, ty + 19, (tw - 8.0) * clampf(float(q.q), 0.0, 1.0), 4), BLUE if mine else RED)
			else: ci.draw_line(Vector2(tx + 3, ty + 3), Vector2(tx + tw - 3, ty + 23), Color(1, 1, 1, 0.35), 1.5); ci.draw_line(Vector2(tx + tw - 3, ty + 3), Vector2(tx + 3, ty + 23), Color(1, 1, 1, 0.35), 1.5)
	else:   # the siege: the clock, the two wards, and once it is open the nucleus under its shield
		var tl := float(H.get("clock", 0.0)); h._t(ci, fm, "%d:%02d" % [int(tl) / 60, int(tl) % 60], x0 + 12, y0 + 22, 20, Hud.ALARM if tl < 30.0 else Hud.INK, "left", false)
		var wd: Dictionary = H.get("wards", {})
		for i in 2:
			var k := "a" if i == 0 else "b"; var px := x0 + 96.0 + i * 46.0; var up: bool = wd.get(k, false)
			ci.draw_colored_polygon(PackedVector2Array([Vector2(px, y0 + 24), Vector2(px + 8, y0 + 34), Vector2(px, y0 + 44), Vector2(px - 8, y0 + 34)]), GOLD if up else Color(1, 1, 1, 0.14))
			h._t(ci, fb, k.to_upper(), px + 12, y0 + 26, 13, Hud.INK if up else Hud.STEEL, "left", false)
		if H.has("nuc"):
			var bx := x0 + 196.0; var bw := w - 208.0
			ci.draw_rect(Rect2(bx, y0 + 26, bw, 7), Color(1, 1, 1, 0.1)); ci.draw_rect(Rect2(bx, y0 + 26, bw * clampf(float(H.nuc_shield), 0.0, 1.0), 7), CYAN)
			ci.draw_rect(Rect2(bx, y0 + 36, bw, 9), Color(1, 1, 1, 0.1)); ci.draw_rect(Rect2(bx, y0 + 36, bw * clampf(float(H.nuc), 0.0, 1.0), 9), VIOLET)
		elif float(H.get("fuse", 0.0)) > 0.0:
			var bx := x0 + 196.0; var bw := w - 208.0
			ci.draw_rect(Rect2(bx, y0 + 28, bw, 9), Color(1, 1, 1, 0.1)); ci.draw_rect(Rect2(bx, y0 + 28, bw * float(H.fuse) / ModeSiege.FUSE, 9), Color("ff9a3a"))
			if float(H.get("cut", 0.0)) > 0.0: ci.draw_rect(Rect2(bx, y0 + 40, bw * clampf(float(H.cut), 0.0, 1.0), 5), CYAN)
	h._t(ci, fm, str(H.get("sub", "")), c.x, y0 + hh - 17, 12, Hud.SODIUM, "center", false)
	# the two sides: each one's people, dimmed while he is down (with the seconds till he is back); not on 6-2, where they come and go
	for i in (2 if H.get("roster", true) else 0):
		var team := "us" if i == 0 else "them"; var list := rm.team_of(team); var col := BLUE if i == 0 else RED
		for k in list.size():
			var o: Realm.Fighter = list[k]; var bx := (x0 - 8.0 - (k + 1) * 26.0) if i == 0 else (x0 + w + 8.0 + k * 26.0)
			if bx < 4.0 or bx > s.x - 28.0: continue
			var r := Rect2(bx, y0, 22, 22)
			ci.draw_rect(r, Color(col, 0.75 if o.alive else 0.16)); ci.draw_rect(r, Color.WHITE if o.me else Color(col, 0.9), false, 1.5 if o.me else 1.0)
			h._t(ci, fb, str(INITIAL[o.race]), bx + 11, y0 + 3, 12, Hud.NIGHT if o.alive else Hud.STEEL, "center", false)
			if o.alive: ci.draw_rect(Rect2(bx, y0 + 24, 22.0 * clampf(o.hp / o.max_hp, 0.0, 1.0), 3), col)
			else: h._t(ci, fm, str(ceili(o.back_t)), bx + 11, y0 + 24, 10, Hud.STEEL, "center", false)
			if o.gauge >= float(Races.GAUGE.max) and o.alive and i == 0: ci.draw_circle(Vector2(bx + 19, y0 + 3), 2.6, GOLD)

# ---------------- you, at the bottom left ----------------
func _vitals(ci, s: Vector2, touch: bool, rm: Realm, f: Realm.Fighter) -> void:
	var fm: Font = h.m.f_mono; var fb: Font = h.m.f_bold
	var bottom := 12.0 if touch else 18.0; var vw := minf(200.0, s.x * 0.4) if touch else minf(280.0, s.x * 0.42); var vx := 16.0
	var by := s.y - bottom - 30.0; var y0 := by - 6.0 - 34.0
	var hw: float = h._t(ci, fm, str(ceili(maxf(0.0, f.hp))), vx, y0, 34, Hud.INK)
	h._t(ci, fm, "/ %d · %s%s" % [int(f.max_hp), str(Races.R[f.race].name), "" if f.me else " 관전"], vx + hw + 10, y0 + 18, 11, Hud.STEEL)
	var full := f.max_hp + maxf(f.shield, 0.0) + maxf(f.over, 0.0); var q := clampf(f.hp / full, 0.0, 1.0); var pct := f.hp / f.max_hp
	ci.draw_rect(Rect2(vx, by, vw, 8), Color(233 / 255.0, 228 / 255.0, 216 / 255.0, 0.12))
	ci.draw_rect(Rect2(vx, by, vw * q, 8), Hud.VITAL if pct > 0.5 else (Hud.SODIUM if pct > 0.25 else Hud.ALARM))
	var x := vx + vw * q
	if f.over > 0.0: var ow := vw * f.over / full; ci.draw_rect(Rect2(x, by, ow, 8), GOLD); x += ow
	if f.shield > 0.0: ci.draw_rect(Rect2(x, by, vw * f.shield / full, 8), Color("e8f4ff"))
	ci.draw_rect(Rect2(vx, by, vw, 8), Hud.LINE, false, 1.0)
	# what is on you, as chips under the bar
	var chips: Array = []
	if touch and f.me and tower_chip(s, h.m._touch_rects().pad):
		var th := own_tower(rm, f)
		if not th.is_empty(): chips.push_back(["포탑 %d · %d초" % [ceili(float(th.hp)), ceili(f.ult_t)], BLUE if float(th.hp) > float(th.max) * 0.35 else Hud.ALARM])
	if f.shield > 0.5: chips.push_back(["보호막 %d" % int(f.shield), Color("e8f4ff")])
	if f.over > 0.5: chips.push_back(["광폭화 %.0f초" % f.ult_t, GOLD])
	if f.stacks > 0: chips.push_back(["피의 갈증 ×%d" % f.stacks, RED])
	if rm.critical(f): chips.push_back(["임계 · 이동 +12%", Color(1.0, 0.45, 0.15)])
	if f.burn_t > 0.0: chips.push_back(["화상", Color(1.0, 0.5, 0.15)])
	if not f.slows.is_empty() and not rm.unstoppable(f): chips.push_back(["둔화", CYAN])
	if f.haste_t > 0.0 or f.ley_t > 0.0: chips.push_back(["가속", Hud.VITAL])
	if f.mark_t > 0.0: chips.push_back(["드러남", VIOLET])
	if f.inv > 0.0: chips.push_back(["무적", Color.WHITE])
	if f.carrying: chips.push_back(["폭탄 운반", Color("ff9a3a")])
	if f.relic_t > 0.0: chips.push_back(["일식 과부하 %.1f초" % f.relic_t, Color(1.0, 0.3, 0.25)])   # (6-A's relics)
	elif f.rune("rl_eclipse") and f.relic_cd > 0.0: chips.push_back(["일식 코어 %d초" % ceili(f.relic_cd), Hud.STEEL])
	var cx := vx
	for it: Array in chips:
		var tw: float = h._w(fb, it[0], 11) + 14.0
		h._panel(ci, Rect2(cx, by + 12, tw, 18), Color(13 / 255.0, 18 / 255.0, 32 / 255.0, 0.55), Color(it[1] as Color, 0.6)); h._t(ci, fb, it[0], cx + 7, by + 13, 11, it[1], "left", false); cx += tw + 5.0

# ---------------- your weapon, at the bottom right ----------------
func _weapon(ci, s: Vector2, touch: bool, rm: Realm, f: Realm.Fighter) -> void:
	var fm: Font = h.m.f_mono; var ft: Font = h.m.f_title
	var ax := s.x - 16.0 - (float(h.m.safe_in[2]) if touch else 0.0); var ay := s.y - (12.0 if touch else 18.0)
	if touch: ay = 132.0 + float(h.m.safe_in[1])   # (a phone: under the map button, over the round buttons)
	h._t(ci, ft, str(Races.R[f.race].weapon), ax, ay - 70, 16 if touch else 18, Hud.SODIUM, "right")
	match f.race:
		"elf", "dwarf":
			var W: Dictionary = Races.WEAPON[f.race]; var mag := rm.kit.mag(f)
			var res := "/ %d" % mag; var rw: float = h._w(fm, res, 18)
			var big := 30 if touch else 40   # (a phone: a little smaller, clear of the load button under it)
			h._t(ci, fm, res, ax, ay - 22, 18, Hud.STEEL, "right"); h._t(ci, fm, str(f.ammo), ax - rw - 8, ay - 10 - big, big, Hud.ALARM if f.ammo <= mag / 4 else Hud.INK, "right")
			if f.reload_t > 0.0:
				ci.draw_rect(Rect2(ax - 120, ay - 46, 120, 4), Color(1, 1, 1, 0.15)); ci.draw_rect(Rect2(ax - 120, ay - 46, 120.0 * (1.0 - f.reload_t / float(W.reload)), 4), Hud.SODIUM)
		"orc":
			for i in 3:
				var on := i < f.combo or (i == f.combo and f.swing_t > 0.0)
				ci.draw_rect(Rect2(ax - 96.0 + i * 34.0, ay - 30, 28, 12), Hud.SODIUM if on else Color(1, 1, 1, 0.14)); ci.draw_rect(Rect2(ax - 96.0 + i * 34.0, ay - 30, 28, 12), Hud.LINE, false, 1.0)
			h._t(ci, fm, "3연격 · 3타에 검기", ax, ay - 14, 11, Hud.STEEL, "right")
		"demon":
			var crit := float(Races.RUNE.core_crit) if f.rune("dm_core") else float(Races.STAFF.crit); var bw := 150.0; var bx := ax - bw
			ci.draw_rect(Rect2(bx, ay - 30, bw, 12), Color(1, 1, 1, 0.12)); ci.draw_rect(Rect2(bx + bw * crit / 100.0, ay - 30, bw * (1.0 - crit / 100.0), 12), Color(1.0, 0.3, 0.1, 0.25))
			ci.draw_rect(Rect2(bx, ay - 30, bw * clampf(f.heat / 100.0, 0.0, 1.0), 12), Color(1.0, 0.25, 0.1) if f.heat >= crit else Color(1.0, 0.65, 0.2)); ci.draw_rect(Rect2(bx, ay - 30, bw, 12), Hud.LINE, false, 1.0)
			h._t(ci, fm, ("봉인 %.1f초" % f.seal_t) if f.seal_t > 0.0 else ("열기 %d%%" % int(f.heat) + (" · 임계" if f.heat >= crit else "")), ax, ay - 14, 11, Hud.ALARM if f.seal_t > 0.0 else Hud.STEEL, "right")

## your giant turret while it stands (1.102.0): its health and its seconds, over your own at the bottom left (it is too tall
## for the bar over it to be seen from beside it); where a low phone's arrows reach down there, a chip under your health instead
static func tower_rect(s: Vector2, touch: bool) -> Rect2:
	return Rect2(16.0, s.y - (12.0 if touch else 18.0) - 114.0, minf(200.0, s.x * 0.4) if touch else minf(280.0, s.x * 0.42), 26.0)
static func tower_chip(s: Vector2, pad: Rect2) -> bool: return tower_rect(s, true).grow(3.0).intersects(pad)
func _tower(ci, s: Vector2, touch: bool, rm: Realm, f: Realm.Fighter) -> void:
	var th := own_tower(rm, f)
	if th.is_empty() or (touch and tower_chip(s, h.m._touch_rects().pad)): return
	var fm: Font = h.m.f_mono; var fb: Font = h.m.f_bold
	var q := clampf(float(th.hp) / float(th.max), 0.0, 1.0); var r := tower_rect(s, touch); var y := r.position.y
	h._panel(ci, r, Color(13 / 255.0, 18 / 255.0, 32 / 255.0, 0.6))
	var tw: float = h._t(ci, fb, "포탑", r.position.x + 7, y + 5, 11, Hud.INK, "left", false); var n := "%d · %d초" % [ceili(float(th.hp)), ceili(f.ult_t)]; var nw: float = h._w(fm, n, 11)
	h._t(ci, fm, n, r.end.x - 7, y + 5, 11, Hud.INK if q > 0.35 else Hud.ALARM, "right", false)
	var bx := r.position.x + tw + 15.0; var bw := r.end.x - nw - 15.0 - bx
	ci.draw_rect(Rect2(bx, y + 9, bw, 8), Color(233 / 255.0, 228 / 255.0, 216 / 255.0, 0.14)); ci.draw_rect(Rect2(bx, y + 9, bw * q, 8), BLUE if q > 0.35 else Hud.ALARM); ci.draw_rect(Rect2(bx, y + 9, bw, 8), Hud.LINE, false, 1.0)
static func own_tower(rm: Realm, f: Realm.Fighter) -> Dictionary:
	for th: Dictionary in rm.kit.things:
		if th.has("body") and th.by == f and float(th.hp) > 0.0: return th
	return {}

## what you can do, and how soon: [key, name, how ready (0..1), what is written on it] (drag: no pointer lock, Q turns you, G throws)
func chips(rm: Realm, f: Realm.Fighter, drag := false) -> Array:
	var out: Array = []; var kit := rm.kit
	match f.race:
		"elf": out.push_back(["우클릭", ALT.elf, minf(1.0, f.charge / float(Races.XBOW.charge)) if f.charge > 0.0 else 1.0, ("%d%%" % int(minf(1.0, f.charge / float(Races.XBOW.charge)) * 100.0)) if f.charge > 0.0 else "꾹"])
		"dwarf": out.push_back(["우클릭", ALT.dwarf, 1.0 - f.alt_cd / float(Races.CANNON.gren_cd), ("%d초" % ceili(f.alt_cd)) if f.alt_cd > 0.0 else "준비"])
		"orc": out.push_back(["우클릭", ALT.orc, 1.0 - f.alt_cd / float(Races.SWORD.axe_cd), ("%d초" % ceili(f.alt_cd)) if f.alt_cd > 0.0 else "준비"])
		"demon": out.push_back(["우클릭", ALT.demon, 1.0 if f.hp > float(Races.STAFF.beam_floor) else 0.0, "체력"])
	var cd := kit.skill_cd(f)
	out.push_back(["Shift", str(Races.R[f.race].skill), 1.0 if f.skill_n > 0 else 1.0 - f.skill_t / cd, ("×%d" % f.skill_n if kit.charges(f) > 1 and f.skill_n > 0 else ("준비" if f.skill_n > 0 else "%d초" % ceili(f.skill_t)))])
	var bk: String = BOMB_SHORT[f.bomb_kinds[f.bomb_i % f.bomb_kinds.size()]] if not f.bomb_kinds.is_empty() else ""
	out.push_back(["G" if drag else "Q", bk + " 폭탄", 1.0 if f.bombs > 0 else 1.0 - f.bomb_t / Races.BOMB_CD, ("×%d" % f.bombs) if f.bombs > 0 else "%d초" % ceili(f.bomb_t)])
	out.push_back(["V", "룬 망치" if f.race == "dwarf" else "룬 단검", 1.0 - f.dag_t / float(Races.DAGGER.cd), "고치기" if f.race == "dwarf" and not hurt_tower(rm, f).is_empty() else "처형 40"])
	out.push_back(["F", "튕겨내기", 1.0 - f.parry_cd / float(Races.DAGGER.parry_cd), ("%d초" % ceili(f.parry_cd)) if f.parry_cd > 0.0 else "준비"])
	var g := f.gauge / float(Races.GAUGE.max)
	out.push_back(["X", str(Races.R[f.race].ult), g if f.ult_t <= 0.0 else 1.0, ("%.0f초" % f.ult_t) if f.ult_t > 0.0 else ("준비 · %d m" % far(rm, f) if g >= 1.0 else "%d%%" % int(g * 100.0))])
	return out

func _chips(ci, s: Vector2, c: Vector2, rm: Realm, f: Realm.Fighter) -> void:
	var list := chips(rm, f, h.m.look_mode == "drag"); var fm: Font = h.m.f_mono; var fb: Font = h.m.f_bold
	var w := clampf((s.x * 0.5) / list.size(), 74.0, 104.0); var x := c.x - w * list.size() / 2.0; var y := s.y - 62.0
	for i in list.size():
		var q: Array = list[i]; var r := Rect2(x + i * w + 2.0, y, w - 4.0, 44.0); var ready := float(q[2]) >= 1.0; var ult := i == list.size() - 1
		var edge := (GOLD if ult else Hud.SODIUM) if ready else Hud.LINE
		h._panel(ci, r, Color(13 / 255.0, 18 / 255.0, 32 / 255.0, 0.6), Color(edge, 0.85 if ready else 1.0))
		ci.draw_rect(Rect2(r.position.x, r.end.y - 3.0, r.size.x * clampf(float(q[2]), 0.0, 1.0), 3.0), GOLD if ult else (Hud.SODIUM if ready else Hud.STEEL))
		h._t(ci, fm, str(q[0]), r.position.x + 5, r.position.y + 2, 10, Hud.SODIUM if ready else Hud.STEEL, "left", false)
		h._t(ci, fm, str(q[3]), r.end.x - 5, r.position.y + 2, 10, Hud.INK if ready else Hud.STEEL, "right", false)
		h._t(ci, fb, _fit(fb, str(q[1]), 11, r.size.x - 8.0), r.position.x + r.size.x / 2.0, r.position.y + 19, 11, Hud.INK if ready else Hud.STEEL, "center", false)

## the tower conqueror's obsidian frame (a mythic look): a black band edged in gold round your health at the bottom left and
## your weapon at the bottom right, a gold rune at each corner and in the middle of each long side
func _frame(ci, s: Vector2, touch: bool) -> void:
	var bottom := 12.0 if touch else 18.0; var vw := minf(200.0, s.x * 0.4) if touch else minf(280.0, s.x * 0.42)
	var by := s.y - bottom - 30.0
	var left := Rect2(6.0, by - 50.0, vw + 22.0, 92.0)
	var ax := s.x - 16.0 - (float(h.m.safe_in[2]) if touch else 0.0); var ay := s.y - (12.0 if touch else 18.0)
	if touch: ay = 132.0 + float(h.m.safe_in[1])
	var right := Rect2(ax - 214.0, ay - 80.0, 224.0, 86.0)
	for r: Rect2 in [left, right]:
		ci.draw_rect(r, Color(0.05, 0.03, 0.06, 0.55), false, 5.0); ci.draw_rect(r.grow(-3.0), Color(GOLD, 0.9), false, 1.2)
		for p: Vector2 in [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]:   # the corner runes
			ci.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -7), p + Vector2(7, 0), p + Vector2(0, 7), p + Vector2(-7, 0)]), Color(0.08, 0.05, 0.08, 0.95))
			ci.draw_polyline(PackedVector2Array([p + Vector2(0, -7), p + Vector2(7, 0), p + Vector2(0, 7), p + Vector2(-7, 0), p + Vector2(0, -7)]), GOLD, 1.5)
		for m: Vector2 in [Vector2(r.get_center().x, r.position.y), Vector2(r.get_center().x, r.end.y)]:   # a rune on each long side
			ci.draw_line(m + Vector2(-9, 0), m + Vector2(9, 0), Color(0.05, 0.03, 0.06, 1.0), 5.0)
			ci.draw_line(m + Vector2(-6, -3), m + Vector2(6, 3), GOLD, 1.5); ci.draw_line(m + Vector2(-6, 3), m + Vector2(6, -3), GOLD, 1.5)

func _fit(font: Font, text: String, fs: int, w: float) -> String:
	var t := text
	while t.length() > 2 and h._w(font, t, fs) > w: t = t.substr(0, t.length() - 1)
	return t

## 6-A's top: the panel (the lord, or the section), the party's four to its left, the comebacks and the clock to its right,
## the eclipse's count under it
func _raid(ci, s: Vector2, c: Vector2, rm: Realm, H: Dictionary, x0: float, y0: float, w: float, hh: float) -> void:
	var fm: Font = h.m.f_mono; var fb: Font = h.m.f_bold; var ft: Font = h.m.f_title
	var B: Dictionary = H.get("boss", {})
	if not B.is_empty():
		h._t(ci, fb, str(B.name), x0 + 12, y0 + 16, 13, Hud.INK, "left", false)
		for k in int(B.phases):   # (the phases: a pip each, lit up to the one he is in)
			ci.draw_circle(Vector2(x0 + w - 16.0 - (int(B.phases) - 1 - k) * 12.0, y0 + 26.0), 4.0, RED if k < int(B.phase) else Color(1, 1, 1, 0.16))
		var bx := x0 + 12.0; var bw := w - 24.0
		ci.draw_rect(Rect2(bx, y0 + 38, bw, 11), Color(1, 1, 1, 0.1)); ci.draw_rect(Rect2(bx, y0 + 38, bw * float(B.q), 11), Color("ff9a3a") if bool(B.stagger) else RED)
		if float(B.sh) > 0.0: ci.draw_rect(Rect2(bx, y0 + 34, bw * float(B.sh), 3), Color("e8f4ff"))
		ci.draw_rect(Rect2(bx, y0 + 38, bw, 11), Hud.LINE, false, 1.0)
		h._t(ci, fm, "%d%%" % ceili(float(B.q) * 100.0), bx + bw - 4, y0 + 37, 10, Hud.INK, "right", false)
	else:
		h._t(ci, ft, str(H.get("title", "")).get_slice(" · ", 1), c.x, y0 + 20, 18, Hud.INK, "center", false)
	h._t(ci, fm, str(H.get("sub", "")), c.x, y0 + hh - 17, 11, Hud.SODIUM, "center", false)
	# the party: each one's people, edged white for you; dimmed while down (the seconds till he is back, or a cross)
	var ps: Array = H.party
	for k in ps.size():
		var q: Dictionary = ps[k]; var bx := x0 - 8.0 - (ps.size() - k) * 30.0
		if bx < (4.0 if h.m.game.rm.co == null else 208.0): continue   # (협동: the friends' list stands at the left)
		var col := Color(str(Races.R[q.race].col)); var r := Rect2(bx, y0, 26, 26); var up: bool = q.alive
		var eye: bool = q.get("eye", false)   # (the one you look on with)
		ci.draw_rect(r, Color(col, 0.8 if up else 0.15)); ci.draw_rect(r, GOLD if eye else (Color.WHITE if bool(q.me) else Color(col, 0.9)), false, 2.0 if bool(q.me) or eye else 1.0)
		h._t(ci, fb, str(INITIAL[q.race]), bx + 13, y0 + 4, 13, Hud.NIGHT if up else Hud.STEEL, "center", false)
		h._t(ci, fm, str(k + 1), bx + 2, y0 - 1, 9, Hud.NIGHT if up else Hud.STEEL, "left", false)
		if up:
			ci.draw_rect(Rect2(bx, y0 + 28, 26.0 * float(q.q), 4), BLUE if not bool(q.me) else Hud.VITAL)
			if bool(q.ult): ci.draw_circle(Vector2(bx + 22, y0 + 4), 2.8, GOLD)
			if bool(q.bless): ci.draw_circle(Vector2(bx + 4, y0 + 22), 2.4, CYAN)
		elif float(q.back) > 0.0: h._t(ci, fm, str(ceili(float(q.back))), bx + 13, y0 + 28, 10, Hud.STEEL, "center", false)
		else: ci.draw_line(Vector2(bx + 4, y0 + 30), Vector2(bx + 22, y0 + 30), Hud.ALARM, 2.0)
	# the comebacks left, the clock
	var rx := x0 + w + 8.0
	if rx + 64.0 < s.x:
		h._panel(ci, Rect2(rx, y0, 64, 40)); h._t(ci, fm, "부활", rx + 32, y0 + 3, 10, Hud.STEEL, "center", false)
		h._t(ci, fb, "×%d" % int(H.revives), rx + 32, y0 + 16, 15, Hud.ALARM if int(H.revives) <= 2 else Hud.INK, "center", false)
		h._t(ci, fm, Store.fmt_time(float(H.clock)), rx + 32, y0 + 44, 11, Hud.STEEL, "center", false)
	# the eclipse of doom: the seconds left, big, under the panel
	if H.has("eclipse"):
		var e := float(H.eclipse); var t: float = h.m.time; var a := 0.7 + 0.3 * sin(t * 10.0)
		h._t(ci, ft, "종말의 일식 %.1f" % maxf(0.0, e), c.x, y0 + hh + 12, 26, Color(1.0, 0.3, 0.2, a), "center")
		ci.draw_rect(Rect2(c.x - 140, y0 + hh + 48, 280, 6), Color(1, 1, 1, 0.12)); ci.draw_rect(Rect2(c.x - 140, y0 + hh + 48, 280.0 * clampf(e / float(H.get("eclipse_max", Fiends.BAAL.eclipse_t)), 0.0, 1.0), 6), RED)

## on your own (1.101.0: ModeLone), the top: the boss's bar once he is awake (or the place's name and your people), how many
## of them are left under it; your warriors to its left, all of the people you swore to: the fallen crossed out, the one you
## are lit and edged white with its health under it, the ones still to come whole; the warriors left and the clock to its
## right. A touch screen has its pause and map buttons there: a small square for each warrior and the clock in the panel's
## foot (in a narrow one, a phone held upright, in words)
func _lone(ci, s: Vector2, c: Vector2, touch: bool, H: Dictionary, x0: float, y0: float, w: float, hh: float) -> void:
	var fm: Font = h.m.f_mono; var fb: Font = h.m.f_bold; var ft: Font = h.m.f_title
	var B: Dictionary = H.get("boss", {})
	if not B.is_empty():
		h._t(ci, fb, "보스 · " + str(B.name), x0 + 12, y0 + 16, 13, Hud.INK, "left", false)
		var bx := x0 + 12.0; var bw := w - 24.0
		ci.draw_rect(Rect2(bx, y0 + 36, bw, 11), Color(1, 1, 1, 0.1)); ci.draw_rect(Rect2(bx, y0 + 36, bw * float(B.q), 11), RED)
		ci.draw_rect(Rect2(bx, y0 + 36, bw, 11), Hud.LINE, false, 1.0)
		h._t(ci, fm, "%d%%" % ceili(float(B.q) * 100.0), bx + bw - 4, y0 + 35, 10, Hud.INK, "right", false)
	else:
		h._t(ci, ft, str(H.place) + " · " + str(Races.R[H.race].name), c.x, y0 + 20, 18, Hud.INK, "center", false)
	var many := int(H.of) > 1; var ps: Array = H.men if many else []; var col := Color(str(Races.R[H.race].col)); var fy := y0 + hh - 17.0
	h._t(ci, fm, ("전사 %d · " % int(H.lives) if touch and many and w < 300.0 else "") + str(H.get("sub", "")), c.x, fy, 11, Hud.SODIUM, "center", false)
	if touch:
		if w < 300.0: return
		var px := x0 + 12.0
		if many: px += h._t(ci, fm, "전사", px, fy, 11, Hud.STEEL, "left", false) + 6.0
		for k in ps.size():
			var pr := Rect2(px + k * 13.0, fy + 2.0, 10, 10); var on: bool = ps[k].me; var up: bool = ps[k].alive
			ci.draw_rect(pr, Color(col, (1.0 if on else 0.45) if up else 0.08)); ci.draw_rect(pr, Color.WHITE if on else Color(col, 0.8 if up else 0.3), false, 1.0)
			if not up: ci.draw_line(pr.position + Vector2(2, 2), pr.end - Vector2(2, 2), Hud.ALARM, 1.5); ci.draw_line(pr.position + Vector2(8, 2), pr.position + Vector2(2, 8), Hud.ALARM, 1.5)
		h._t(ci, fm, Store.fmt_time(float(H.clock)), x0 + w - 12.0, fy, 11, Hud.STEEL, "right", false)
		return
	for k in ps.size():
		var q: Dictionary = ps[k]; var bx := x0 - 8.0 - (ps.size() - k) * 30.0
		if bx < (4.0 if h.m.game.rm.co == null else 208.0): continue   # (협동: the friends' list stands at the left)
		var r := Rect2(bx, y0, 26, 26); var on: bool = q.me; var up: bool = q.alive
		ci.draw_rect(r, Color(col, (0.85 if on else 0.3) if up else 0.1)); ci.draw_rect(r, Color.WHITE if on else Color(col, 0.7 if up else 0.3), false, 2.0 if on else 1.0)
		h._t(ci, fb, str(INITIAL[H.race]), bx + 13, y0 + 4, 13, Hud.NIGHT if on else (Hud.INK if up else Hud.STEEL), "center", false)
		if up:   # its health: the one you are as it is, the ones to come whole
			ci.draw_rect(Rect2(bx, y0 + 28, 26, 4), Color(1, 1, 1, 0.12)); ci.draw_rect(Rect2(bx, y0 + 28, 26.0 * float(q.q), 4), Hud.VITAL if on else BLUE)
			h._t(ci, fm, str(ceili(float(q.get("hp", 0.0)))), bx + 13, y0 + 33, 9, Hud.INK if on else Hud.STEEL, "center", false)
		else:   # fallen: out for good
			ci.draw_line(Vector2(bx + 5, y0 + 5), Vector2(bx + 21, y0 + 21), Hud.ALARM, 2.0); ci.draw_line(Vector2(bx + 21, y0 + 5), Vector2(bx + 5, y0 + 21), Hud.ALARM, 2.0)
	var rx := x0 + w + 8.0
	if rx + 64.0 < s.x:
		h._panel(ci, Rect2(rx, y0, 64, 40)); h._t(ci, fm, "전사" if many else "시간", rx + 32, y0 + 3, 10, Hud.STEEL, "center", false)
		h._t(ci, fb, "×%d" % int(H.lives) if many else Store.fmt_time(float(H.clock)), rx + 32, y0 + 16, 15 if many else 14, Hud.ALARM if many and int(H.lives) <= 1 else Hud.INK, "center", false)
		if many: h._t(ci, fm, Store.fmt_time(float(H.clock)), rx + 32, y0 + 44, 11, Hud.STEEL, "center", false)

# ---------------- how you fell (the siege, 1.43.2) ----------------
## whether the card of how you fell is up: you are down in a match that shows it (the siege) and it has something to say
func recap_on(rm: Realm, f: Realm.Fighter) -> bool: return f != null and not f.alive and rm.mode.recap() and not f.recap.is_empty()

## the card of how you fell, under the middle of the view while you wait (the owner's: which of them, with what, for how
## much): who struck you down, in his people's colour (a foe red), and with what, the blow's worth big beside it (a burn's
## or a field's: its whole run; a slaying's: what you had left); then what struck you in the last ten seconds, a row for each
## striker and each weapon of his, the most first (two on a small screen), and all of it together; the seconds till you are
## back at its foot
func _recap(ci, s: Vector2, c: Vector2, rm: Realm, f: Realm.Fighter) -> void:
	var R: Dictionary = f.recap; var fm: Font = h.m.f_mono; var fb: Font = h.m.f_bold; var ft: Font = h.m.f_title; var fy: Font = h.m.f_body
	var small := s.y < 560.0; var rows: Array = R.get("rows", []); var nr := mini(rows.size(), 2 if small else 4)
	var w := minf(440.0, s.x - 32.0); var pad := 10.0 if small else 14.0; var rh := 17.0 if small else 21.0; var big := 20 if small else 24
	var who := str(R.get("by", "")); var tags: Array = []
	if bool(R.get("head", false)): tags.push_back("머리 명중")
	if bool(R.get("slay", false)): tags.push_back("즉사 · 남은 체력")
	if bool(R.get("dot", false)): tags.push_back("지속 피해 · 누적")
	var hgt := pad + 16.0 + (22.0 if who != "" else 0.0) + big + 10.0 + (15.0 if not tags.is_empty() else 0.0) + 10.0 + 16.0 + rh * nr + 8.0 + 16.0 + pad
	var bf := int(clampf(s.x * 0.09, 40, 92))   # (under the banner's two lines, as Hud draws them)
	var top := maxf(c.y + 4.0, s.y * 0.24 + bf * 1.15 + 30.0); top = maxf(8.0, minf(top, s.y - 8.0 - hgt))
	var x0 := c.x - w / 2.0; var xl := x0 + pad + 4.0; var xr := x0 + w - pad
	h._panel(ci, Rect2(x0, top, w, hgt), Color(13 / 255.0, 18 / 255.0, 32 / 255.0, 0.94)); ci.draw_rect(Rect2(x0, top, 3, hgt), RED)   # (near opaque: a hint or a mark passing behind stays behind)
	var y := top + pad
	h._t(ci, fm, "사망 요약", xl, y, 11, Hud.STEEL, "left", false); h._t(ci, fm, "마지막 %d초" % int(Realm.RECAP_T), xr, y, 11, Hud.STEEL, "right", false)
	y += 16.0
	if who != "":
		var x := xl
		if INITIAL.has(str(R.get("race", ""))): _chip(ci, fb, str(R.race), x, y + 1.0, 18.0); x += 24.0
		h._t(ci, fb, who, x, y, 16, _who_col(R), "left", false)
		y += 22.0
	var worth := "%d" % roundi(float(R.get("dmg", 0.0))); var uw: float = h._w(fm, " 피해", 12); var dw: float = h._w(ft, worth, big + 4)
	h._t(ci, ft, _fit(ft, str(R.get("what", "")), big, xr - uw - dw - 14.0 - xl), xl, y, big, Hud.INK, "left", false)
	h._t(ci, ft, worth, xr - uw, y - 2.0, big + 4, Hud.ALARM, "right", false); h._t(ci, fm, " 피해", xr, y + big - 12.0, 12, Hud.STEEL, "right", false)
	y += big + 10.0
	if not tags.is_empty(): h._t(ci, fm, " · ".join(tags), xl, y, 11, Hud.SODIUM, "left", false); y += 15.0
	ci.draw_rect(Rect2(xl, y + 3.0, xr - xl, 1.0), Hud.LINE); y += 10.0
	h._t(ci, fm, "받은 피해", xl, y, 11, Hud.STEEL, "left", false); h._t(ci, fm, "합계 %d" % roundi(float(R.get("total", 0.0))), xr, y, 11, Hud.INK, "right", false)
	y += 16.0
	for i in nr:
		var q: Dictionary = rows[i]; var x := xl
		if INITIAL.has(str(q.race)): _chip(ci, fb, str(q.race), x, y + 1.0, rh - 5.0); x += rh
		if str(q.by) != "": x += h._t(ci, fb, str(q.by), x, y, 12, _who_col(q), "left", false) + 8.0
		var what := str(q.what) + ("" if bool(q.dot) or int(q.n) <= 1 else " ×%d" % int(q.n)) + (" · 머리 %d" % int(q.head) if int(q.head) > 0 else "")
		h._t(ci, fy, _fit(fy, what, 12, xr - 52.0 - x), x, y, 12, Hud.INK, "left", false)
		h._t(ci, fm, "%d" % roundi(float(q.d)), xr, y, 13, Hud.INK, "right", false)
		y += rh
	h._t(ci, fm, rm.mode.down_line(f), c.x, y + 8.0, 12, Hud.SODIUM, "center", false)

## a people's mark: a square in its colour with its initial
func _chip(ci, fb: Font, race: String, x: float, y: float, sz: float) -> void:
	ci.draw_rect(Rect2(x, y, sz, sz), Color(str(Races.R[race].col))); h._t(ci, fb, str(INITIAL[race]), x + sz / 2.0, y + sz * 0.5 - 8.0, 11, Hud.NIGHT, "center", false)

## a striker's colour on the card: a foe red, one of yours blue, you or nobody grey
func _who_col(q: Dictionary) -> Color:
	if str(q.get("by", "")) == "자신" or str(q.get("race", "")) == "": return Hud.STEEL
	return RED if bool(q.get("foe", true)) else BLUE

## a line under the crosshair: what the match wants of you now
func prompt(rm: Realm, f: Realm.Fighter, touch: bool) -> String:
	var md := rm.mode; var H := md.hud()
	if rm.co != null and rm.game != null and rm.game.ended: return ""   # (협동: it is over, and there is nobody left to look on at)
	if not f.alive and md.looks_on(): return ("" if rm.watched != null else "쓰러짐 · ") + md.down_line(f).replace("Tab", "관전 버튼" if touch else "Tab")
	if not f.alive and md is ModeLone: return ""   # (the game's own screens say it: the continue, or the end)
	if not f.alive: return "쓰러짐 · %d초 뒤 본진 마법진에서 다시 일어납니다" % ceili(f.back_t)
	if md.phase == "prep": return "준비 시간 · " + ("제단 버튼" if touch else "B 키") + "로 룬 제단을 엽니다"
	if f.cast_t > 0.0: return "포효!"
	if f.stun_t > 0.1: return "경직"
	if H.get("carrying", false): return ("폭탄 설치 중 %d%%" % int(float(H.plant) * 100.0)) if float(H.get("plant", 0.0)) > 0.0 else "폭탄 운반 중 · 결계 제단 A나 B 위에 4초 서 있으면 설치됩니다"
	if H.get("in_zone", false): return "성소 안 · " + ("적과 대치 중" if int(H["in"].them) > 0 else "각인 중")
	if f.race == "elf" and f.charged: return "차징 완료 · 놓으면 발사"
	if not hurt_tower(rm, f).is_empty(): return ("망치 버튼" if touch else "V") + " · 망치로 포탑 고치기"
	if f.gauge >= float(Races.GAUGE.max) and f.ult_t <= 0.0: return ("비기 버튼 · " + str(Races.R[f.race].ult) + "\n" if touch else "X 키 · " + str(Races.ULT[f.race].name) + " · ") + reach(rm, f)   # (its short name and two lines on a phone: they keep clear of the buttons)
	return ""

## his side's giant turret before a dwarf, when it has something to be mended (1.102.0)
static func hurt_tower(rm: Realm, f: Realm.Fighter) -> Dictionary:
	var th := rm.kit.mendable(f)
	return th if not th.is_empty() and float(th.hp) < float(th.max) - 0.5 else {}

func _prompt(ci, _s: Vector2, c: Vector2, touch: bool, rm: Realm, f: Realm.Fighter) -> void:
	var red := peril(rm, f)
	if red != "":   # (first of all: get out of there)
		var w: float = h._w(h.m.f_bold, red, 14) + 26.0; var beat: float = 1.0 if Store.settings.get("flashLess", false) else 0.65 + 0.35 * sin(float(h.m.time) * 11.0)
		h._panel(ci, Rect2(c.x - w / 2.0, c.y + 50.0, w, 27.0), Color(0.30, 0.015, 0.045, 0.88), Color(RED, beat)); h._t(ci, h.m.f_bold, red, c.x, c.y + 55, 14, Color.WHITE, "center", false); return
	var t := prompt(rm, f, touch)
	if t == "" or h.hint_t > 0.0: return
	var y := c.y + 58.0; var wide := 0.0; var lines := t.split("\n")
	for line: String in lines: wide = maxf(wide, h._w(h.m.f_mono, line, 12))
	ci.draw_rect(Rect2(c.x - wide / 2.0 - 8.0, y - 3.0, wide + 16.0, 17.0 * lines.size() + 5.0), Color(0.03, 0.04, 0.08, 0.62))   # (to be read over white marble too)
	for line: String in lines: h._t(ci, h.m.f_mono, line, c.x, y, 12, Hud.SODIUM if f.alive else Hud.INK, "center"); y += 17.0

## how far your ultimate reaches, in words (1.107.0, C-ㄷ-14, the owner's: "범위도 잘 모르겠어"; on the ground: UltArt)
static func far(rm: Realm, f: Realm.Fighter) -> int: return roundi(rm.kit.wave_reach(f) if f.race == "orc" else float(Races.ULT[f.race].r))
static func reach(rm: Realm, f: Realm.Fighter) -> String:
	return ({"elf": "점선 안 반지름 %d m", "dwarf": "방벽 %d m", "orc": "검기 %d m", "demon": "내 둘레 %d m"}[f.race] % far(rm, f)) + (" · 사격 %d m" % roundi(float(Races.ULT.dwarf.reach)) if f.race == "dwarf" else "")
## you stand in one of theirs: which, and how far it is to its edge
static func peril(rm: Realm, f: Realm.Fighter) -> String:
	if not f.alive or not rm.mode.fighting(): return ""
	var worst := 0.0; var out := ""
	for fd: Dictionary in rm.kit.fields:
		if not UltArt.KIND.has(fd.kind) or fd.team == f.team or not rm.kit.inside(fd, f.pos): continue
		var c: Vector3 = fd.pos; var left := float(fd.r) - Vector2(f.pos.x - c.x, f.pos.z - c.z).length()
		if left > worst: worst = left; out = "적 %s 안 · 바깥까지 %d m" % [PERIL[fd.kind], maxi(1, ceili(left))]
	return out
const PERIL := {"star": "별빛 유성우", "dome": "증기 방벽", "furnace": "지옥불 영역"}
