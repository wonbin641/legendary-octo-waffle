class_name Hud
extends RefCounted
## The fight's screen, laid out as the browser game's (src/08c_hud.js, src/01_head.html): the stage, kills and bag in a box at the top
## middle with the kill track in its kill cell (1.71.0; the browser game's bar under the box before), and the next cage, the
## savanna's dial, the bleeding, the boss under it, the kill lines at the top right, health at
## the bottom left, the gun and its rounds at the bottom right with the slots above. Over the view: where a hit came from, the red edge
## of low health, the green of infection or poison with a heartbeat (low health's none since 1.78.1), the white of a stun, arrows to the last ten enemies (or to the
## chest), the rocket's lock, the hit mark, the reload bar, the hint, the banner, and the SMG's green wind.

const NIGHT := Color("0d1220"); const INK := Color("ece6d8"); const STEEL := Color("8f9bb0"); const SODIUM := Color("f2a33a"); const ALARM := Color("ff5260"); const VITAL := Color("5ed6b0")
const PANEL := Color(13 / 255.0, 18 / 255.0, 32 / 255.0, 0.78); const LINE := Color(233 / 255.0, 228 / 255.0, 216 / 255.0, 0.16)

var m   # main: the game, the player, the guns, the look mode, the fonts
var hurt_t := 0.0
var arcs: Array = []   # where hits came from: [life, from]
var arc_i := 0
var hit_t := 0.0; var hit_kill := false; var hit_head := false
var heart_t := 0.0
var flash_k := 1.0   # 번쩍임 줄이기 (1.74.0): the red of a hit, and the pulse of low health, this much as bright (Main.apply_settings)
var heal_t := 0.0; var _hp_f := 1.0   # health just given back: the bar's leading edge glows (1.74.0), and the health as last seen
var lock_t := 0.0; var lock_e = null
var pops: Array = []    # money popping out under the box: [text, age]
var feed: Array = []    # kill lines: [text, pay, age, red]
var banner_big := ""; var banner_small := ""; var banner_t := 0.0; var banner_a := 0.0
var hint_text := ""; var hint_t := 0.0; var hint_at := ""   # (hint_at "map": a touch screen shows it beside the map button)
var top_y := 0.0   # a touch screen: the bottom of the box at the top and its lines as last drawn (the banner goes under them)
var wall_x := INF  # ...and the left end of 2-1's plate under it, which the notices end short of (1.102.0)
var ghost := 1.0        # the red behind the health bar, catching up after a hit
var ghost_wait := 0.0
var wind_k := 0.0; var wind: Array = []
var _tex := {}
var toy := ToyHud.new()   # stage 5's own screen: the same things as a child's desk would show them (scripts/toyhud.gd)
var heat_a := 0.0         # the machine gun's heat bar, shown (0 to 1): see heat_bar
var in_t := 9.0           # seconds since the HUD began to slide in at the start of a fight (1.71.0); long past SLIDE when it is not sliding
var banner_quit := false; var banner_age := 0.0; var banner_out := 0.35   # the stage's opening banner: the first press closes it, faster than it came (1.71.0)
var seg_n := 0; var seg_t := 0.0   # the kill track: its cells full as last seen, and the flash of the one just filled (1.71.0)
var realm := RealmHud.new()   # stage 6's team battles: their own screen (scripts/realmhud.gd)
var duel := DuelHud.new()     # stage 1-3's duel: its part of the screen (scripts/duelhud.gd, 1.107.0)
var final := FinalHud.new()   # 최종장1's, from the Vulcan's seat and on your feet beside it (scripts/final/finalhud.gd, 1.110.0)
var assault := AssaultHud.new()   # 최종장2's: its five goals, where to go, your two airmen (scripts/final/assaulthud.gd, 1.110.0)

func _init() -> void:
	toy.hud = self
	for i in 4: arcs.push_back([0.0, Vector3.ZERO])
	for i in 40: wind.push_back({"a": randf() * TAU, "r": 0.5 + randf() * 0.6, "v": 0.7 + randf() * 0.6, "l": 0.08 + randf() * 0.14, "wd": 1.6 + randf() * 2.2})

func reset() -> void:
	feed.clear(); pops.clear(); hit_t = 0.0; hurt_t = 0.0; hint_t = 0.0; banner_t = 0.0; banner_a = 0.0; ghost = 1.0; toy.reset(); heal_t = 0.0; _hp_f = 1.0
	banner_quit = false; banner_out = 0.35; seg_n = 0; seg_t = 0.0
	for A in arcs: A[0] = 0.0
	slip_t = 0.0; resist_t = 0.0; ward_hit_t = 0.0; ward_up_t = 0.0; veil_a = 0.0; heart_a = 0.0; hush_a = 0.0; sip = 0.0

# ---------------- what the game tells it ----------------
func hurt(dmg: float, from) -> void:
	hurt_t = maxf(hurt_t, minf(0.6, 0.2 + dmg * 0.012))   # (the bigger hit's red stays: a graze after a blow no longer cut it short, 1.74.0)
	if from is Vector3: arcs[arc_i] = [1.2, from]; arc_i = (arc_i + 1) % arcs.size()

## an attack slipped (바람걸음, Player.slip, 1.101.0): a thin arc towards where it came from and the word, in the elves' light, gone
## in half a second. true: it is to be heard as well (not again within SLIP_SND of the last: a machine gun's rounds are no drum roll)
const SLIP := 0.5; const SLIP_SND := 0.14
var slip_t := 0.0; var slip_at := Vector3.ZERO
func slip(from: Vector3) -> bool:
	var loud := slip_t < SLIP - SLIP_SND; slip_t = SLIP; slip_at = from; return loud
func _slipped(ci, c: Vector2, pl: Player, toy_on: bool) -> void:
	if slip_t <= 0.0: return
	var a := clampf(slip_t / SLIP * 1.7, 0.0, 1.0); var up := 0.0 if calm() else 5.0 * (1.0 - slip_t / SLIP); var y := c.y + 80.0 - up
	var d := Vector2(slip_at.x - pl.pos.x, slip_at.z - pl.pos.z)
	if d.length() > 0.2:
		var rot := atan2(d.x * cos(pl.yaw) - d.y * sin(pl.yaw), -d.x * sin(pl.yaw) - d.y * cos(pl.yaw))
		for w: Array in [[6.0, 0.25], [2.5, 0.9]]: ci.draw_arc(c, 60.0, -PI * 0.5 - 0.5 + rot, -PI * 0.5 + 0.5 + rot, 20, Color(LawUi.GIFT, a * float(w[1])), float(w[0]))
	var x: float = c.x + (_w(m.f_bold, "회피", 14) * 0.5 + 10.0 if m.v3.up_now else 0.0)   # (3인칭: off the hero, as the hint over it)
	if toy_on: toy.words(ci, "회피", x, y, 15)
	else: _t(ci, m.f_bold, "회피", x, y, 14, Color(LawUi.GIFT, a), "center")

## what would have taken hold of you and does not (룬 갑주, Player.resists, 1.102.0): its name and "면역" a line under the slip's word,
## for a second. true: it is to be heard as well (once, not over and over while you stand in it)
const RESIST := 1.0
var resist_t := 0.0; var resist_word := ""
func resist(what: String) -> bool:
	var loud := resist_t <= 0.0 or resist_word != what; resist_t = RESIST; resist_word = what; return loud
func _resisted(ci, c: Vector2, toy_on: bool) -> void:
	if resist_t <= 0.0: return
	var word := resist_word + " 면역"; var y := c.y + 99.0; var half := _w(m.f_bold, word, 15) * 0.5; var x: float = c.x + (half + 10.0 if m.v3.up_now else 0.0)
	if m.v3.up_now and m.look_mode == "touch":   # (and on a low phone back from the buttons that stand there)
		for b: Array in m._touch_buttons().values():
			var at: Vector2 = b[0]; var r := float(b[1])
			if at.x > c.x and at.y - r < y + 20.0 and at.y + r > y: x = minf(x, at.x - r - 4.0 - half)
	if toy_on: toy.words(ci, word, x, y, 15)
	else: _t(ci, m.f_bold, word, x, y, 14, Color(WARD, clampf(resist_t / 0.3, 0.0, 1.0)), "center")

## 룬 갑주's shield (1.102.0, Player.ward): a thin strip over the health bar, full while all of its 200 is there, and between
## fights filling faintly as the five seconds without a blow go by; how much of it is left stands beside the health's number.
## A blow it takes shows as a pale arc towards where it came from in place of the red one, broader as it breaks
const WARD := Color("a9d8ff")
var ward_hit_t := 0.0; var ward_at := Vector3.ZERO; var ward_broke := false; var ward_up_t := 0.0
## what the shield did (Player.on_ward). true: it is to be heard as well (a machine gun's rounds are no drum roll)
func ward(what: String, from: Vector3) -> bool:
	if what == "up": ward_up_t = 0.5; return true
	var loud := ward_hit_t < SLIP - SLIP_SND or what == "gone"; ward_hit_t = SLIP; ward_at = from; ward_broke = what == "gone"; return loud
## how much of it there is, and how near the next one is while it is not whole (0 to 1 both)
static func ward_f(pl: Player) -> Vector2:
	var full := pl.ward_max()
	if full <= 0.0: return Vector2.ZERO
	return Vector2(clampf(pl.ward / full, 0.0, 1.0), clampf(pl.ward_t / Law.ward_t(), 0.0, 1.0) if pl.ward < full else 0.0)
func ward_strip(ci, r: Rect2, pl: Player) -> void:
	var f := ward_f(pl); ci.draw_rect(r, Color(INK, 0.12))
	if f.y > 0.0: ci.draw_rect(Rect2(r.position, Vector2(r.size.x * f.y, r.size.y)), Color(WARD, 0.3))
	if f.x > 0.0: ci.draw_rect(Rect2(r.position, Vector2(r.size.x * f.x, r.size.y)), WARD.lerp(Color.WHITE, clampf(ward_up_t / 0.5, 0.0, 1.0) * 0.6))
func _warded(ci, c: Vector2, pl: Player) -> void:
	if ward_hit_t <= 0.0: return
	var d := Vector2(ward_at.x - pl.pos.x, ward_at.z - pl.pos.z)
	if d.length() < 0.2: return
	var a := clampf(ward_hit_t / SLIP * 1.7, 0.0, 1.0); var rot := atan2(d.x * cos(pl.yaw) - d.y * sin(pl.yaw), -d.x * sin(pl.yaw) - d.y * cos(pl.yaw)); var w := 0.8 if ward_broke else 0.55
	for q: Array in [[9.0 if ward_broke else 6.0, 0.28], [3.0, 0.95]]: ci.draw_arc(c, 68.0, -PI * 0.5 - w + rot, -PI * 0.5 + w + rot, 22, Color(WARD, a * float(q[1])), float(q[0]))

## 바람걸음 and 전쟁의 포효 while they are on (1.107.0, WindWalk, WarCry): the edges of the view cool and pale, or warm with embers,
## coming and going once a second in their last three; and how long they have yet, by the crosshair (_status; a touch screen's
## buttons say it themselves, Main._skill_face)
## The demon's two likewise: 악마의 속삭임 (Whisper) and the switch of 악마의 날개 (Wings: a passive, on for good, with no time to run out)
const SKILL := {"wind": ["바람걸음", Color("7be3cf"), "투명"], "cry": ["전쟁의 포효", Color("a8d06a"), "포효"],
	"whisper": ["악마의 속삭임", Color("c77dff"), "속삭임"], "wings": ["악마의 날개", Color("e8647c"), "날개"]}   # (each skill's name, its colour, the word on its button: a long name does not fit one)
const SKILL_LAST := 3.0
var veil_a := 0.0; var heart_a := 0.0; var hush_a := 0.0; var _lined := false   # (the line by the crosshair is theirs now: their chips need not say it again)
func _skill(k: String): return m.enemies.get(k) if (m != null and m.get("enemies") != null) else null   # (null: not yours, or no fight)
func _edge(w) -> float:
	if w == null or not w.on: return 0.0
	return 1.0 if w.left > SKILL_LAST or calm() else 0.6 + 0.4 * cos((SKILL_LAST - w.left) * TAU)
func _skill_line() -> String:
	for k: String in SKILL:   # (never more than one people's: Law)
		var w = _skill(k)
		if w != null and w.on and w.left > 0.0: return "%s %d초" % [SKILL[k][0] if k != "whisper" else w.called(), ceili(w.left)]
	return ""
## 關係逆轉, or 時間停止 (1.107.0, Whisper): as it is said the four letters come down on the view one after another as a brush's, over the
## crosshair in the view's upper third, stand, and go; under every piece of the glass. 움직임 줄이기: all four at once, only coming and going
const SAID := {"each": 0.09, "down": 0.13, "stay": 1.05, "out": 0.4}
var _said_y := 0.0; var _said_n := 0   # (where they stand: under the box at the top as it was when they were said; for which time of its use)
func _said(ci, s: Vector2) -> void:
	var w = _skill("whisper")
	if w == null or w.since > float(SAID.stay) + float(SAID.out): return
	if _said_n != w.used or w.since < 0.02: _said_n = w.used; _said_y = maxf(maxf(s.y * 0.172, 92.0) if Store.is_toy(m.game.stage) else s.y * 0.076, top_y + 2.0)   # (the toy room: under its clock)
	var t: float = w.since; var f: Font = WhisperArt.brush(); var fs := int(clampf(s.y * 0.14, 46.0, 160.0)); var step := fs * 1.06; var out := clampf(1.0 - (t - float(SAID.stay)) / float(SAID.out), 0.0, 1.0)
	var say: String = w.letters()
	for i in say.length():
		var u := clampf((t - (0.0 if calm() else i * float(SAID.each))) / float(SAID.down), 0.0, 1.0)
		if u <= 0.0: continue
		var k := 1.0 if calm() else 1.0 + 0.8 * pow(1.0 - u, 2.0); var a := u * out; var ch := say[i]; var at := Vector2(s.x * 0.5 + (i - 1.5) * step, _said_y + fs * 0.5)
		ci.draw_set_transform(at, 0.0, Vector2(k, k)); var p := Vector2(-f.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x * 0.5, f.get_ascent(fs) - (f.get_ascent(fs) + f.get_descent(fs)) * 0.5)
		ci.draw_string_outline(f, p, ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, maxi(6, fs / 7), Color(0.12, 0.02, 0.24, 0.62 * a)); ci.draw_string(f, p, ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0.9, 0.78, 1.0, a))
	ci.draw_set_transform(Vector2.ZERO)
## the key of it for its chip (" · Q"), nothing while the pad has no button free for it
func _skill_key(k: String) -> String: var t: String = m.press_by(k).trim_suffix(" 키로").trim_suffix("으로"); return "" if t.contains(" 뒤 ") else " · " + t

## 피의 갈증 (1.107.0, Enemies.drain): health drawn into you out of whom you hurt, seen as red motes from him to you (a shotgun's
## balls and a machine gun's rounds together, not one by one) and softly heard. The health bar's own glow says how it grew
const SIP := 0.07; const SIP_SND := 0.2
var sip := 0.0; var sip_from := Vector3.ZERO; var sip_t := 0.0; var sip_snd := 0.0
func drained(got: float, from: Vector3) -> void: sip += got; sip_from = from
func _sips(dt: float) -> void:
	sip_t = maxf(0.0, sip_t - dt); sip_snd = maxf(0.0, sip_snd - dt)
	if sip < 0.5 or sip_t > 0.0: return
	if m.get("fx") != null: m.fx.sip(sip_from, m.player.pos + Vector3(0.0, 1.05, 0.0), m.player.vel, clampi(3 + roundi(sip / 12.0), 4, 12))
	if sip_snd <= 0.0: sip_snd = SIP_SND; Snd.play("dr_sip", clampf(0.3 + sip / 260.0, 0.3, 0.7), null, true)
	sip = 0.0; sip_t = SIP

func hitmark(kill: bool, head: bool) -> void:
	hit_t = 0.35 if kill else (0.26 if head else 0.16); hit_kill = kill; hit_head = head
	if is_toy(): toy.hit(kill, head)

## stage 5, the toy room: its screen is ToyHud's
func is_toy() -> bool: return m != null and m.game != null and Store.is_toy(m.game.stage)

func say_feed(text: String, pay := 0, red := false) -> void:
	feed.push_front([text, pay, 0.0, red])
	if feed.size() > 4: feed.pop_back()

func money_pop(n: int) -> void: pops.push_back(["+" + Store.won(n), 0.0])
func banner(big: String, small: String, sec: float, quits := false) -> void:
	banner_big = big; banner_small = small; banner_t = sec; banner_quit = quits; banner_age = 0.0; banner_out = 0.35
## the fight's first press (a key, a mouse button, a finger, the pad: main) closes the stage's opening banner (1.71.0, the
## skill's "a big card closes on the first press"; it never held the fight up, but stood over the view for 3.5 s), out in 0.2 s
## where it came in 0.35. Not in its first 0.3 s, so the press that sent you in does not close it before it is seen
func first_input() -> void:
	if banner_quit and banner_t > 0.2 and banner_age >= 0.3: banner_t = 0.2; banner_out = 0.2; banner_quit = false
## the HUD's way in as the fight starts (1.71.0, the skill's "the HUD slides in at the start of play"): the box at the top and
## the kill lines down from the top, the tall bars from the right, health and the gun up from the bottom, in SLIDE seconds,
## fast at first and settling (ease-out). The crosshair, the hint and the banner are there at once; the touch controls do not
## move (a finger must find them where they are drawn)
const SLIDE := 0.25
func slide_in() -> void: in_t = 9.0 if (m != null and m.get("calm_ui") == true) else 0.0   # (움직임 줄이기: there at once, 1.74.0)
static func slide_k(t: float) -> float:
	var x := clampf(t / SLIDE, 0.0, 1.0); return 1.0 - pow(1.0 - x, 3.0)
func hint(text: String, sec := 1.6, at := "") -> void: hint_text = text; hint_t = sec; hint_at = at

func update(dt: float) -> void:
	hit_t = maxf(0.0, hit_t - dt); hurt_t = maxf(0.0, hurt_t - dt); slip_t = maxf(0.0, slip_t - dt); resist_t = maxf(0.0, resist_t - dt); ward_hit_t = maxf(0.0, ward_hit_t - dt); ward_up_t = maxf(0.0, ward_up_t - dt)
	veil_a = move_toward(veil_a, _edge(_skill("wind")), dt / 0.25); heart_a = move_toward(heart_a, _edge(_skill("cry")), dt / 0.25); hush_a = move_toward(hush_a, _edge(_skill("whisper")), dt / 0.25); _sips(dt)
	for A in arcs: A[0] = maxf(0.0, A[0] - dt)
	for i in range(pops.size() - 1, -1, -1):
		pops[i][1] += dt
		if pops[i][1] > 1.2: pops.remove_at(i)
	for i in range(feed.size() - 1, -1, -1):
		feed[i][2] += dt
		if feed[i][2] > 2.85: feed.remove_at(i)
	if banner_t > 0.0: banner_t -= dt
	banner_age += dt; in_t += dt
	if m != null and m.game != null and m.game.duel != null: duel.update(dt, m.game.duel)
	var sick: bool = m != null and m.game != null and (m.game.infected or m.game.poison_t > 0.0)   # (the antidote's countdown stands where a banner's big letters do, and is the one to read: the banner steps aside while it runs, 1.107.0)
	banner_a = move_toward(banner_a, 1.0 if banner_t > banner_out and not sick else 0.0, dt / (minf(0.12, banner_out) if sick else banner_out))
	if m != null and m.game != null:   # the kill track: a cell as it fills flashes (1.71.0)
		var el := waves(); var kf := clampf(float(m.game.kills + m.game.calm) / maxf(1.0, float(m.game.goal)), 0.0, 1.0) if el == null else el.done(); var full := int(floorf(kf * 10.0 + 1e-4))
		if full > seg_n: seg_t = SEG_FLASH
		seg_n = full; seg_t = maxf(0.0, seg_t - dt)
	var hg: Guns = m.guns if m != null else null   # the heat bar: up at once while the machine gun is warm in your hands, gone in half a second once cold
	var hw := 1.0 if hg != null and hg.warm() else 0.0
	heat_a = move_toward(heat_a, hw, dt / (0.1 if hw > heat_a else 0.5))
	if hint_t > 0.0: hint_t -= dt
	# the red behind health: it waits a quarter second, then slides down to the health in 0.6 s
	var f: float = clampf(m.player.hp / m.player.max_hp, 0.0, 1.0)
	if ghost < f: ghost = f; ghost_wait = 0.0
	elif ghost > f:
		ghost_wait += dt
		if ghost_wait > 0.25: ghost = maxf(f, ghost - dt * 1.4)
	else: ghost_wait = 0.0
	# infection and poison: a heartbeat that quickens as the time runs out (the browser game's, with a buzz on a phone). 1.78.1 took
	# it out with low health's; 1.79.0 has it back, the owner's word: "두근거리는소리는 좀비스테이지 중독,감염등에는 그대로 놓아"
	var g: Game = m.game
	if g.infected or g.poison_t > 0.0:
		var T: float = minf(g.infect_t, g.poison_t) if (g.infected and g.poison_t > 0.0) else (g.infect_t if g.infected else g.poison_t)
		heart_t -= dt
		if heart_t <= 0.0: heart_t = 0.45 + T * 0.12; Snd.play("heart"); Snd.buzz(25)
	else: heart_t = 0.0
	# low health has no heartbeat (1.78.1, the owner's word: "심장소리같은 소리 삭제", heard in 4-1; 1.74.0's): the red edge and
	# the pulsing bar say it
	if f > _hp_f + 0.004: heal_t = 0.45   # (a potion, a heal: its glow at the bar's end)
	_hp_f = f; heal_t = maxf(0.0, heal_t - dt)
	# the SMG's green wind, stronger the faster you run with it
	var sp: float = m.player.speed_xz; var want := minf(1.0, maxf(0.3, (sp - 0.8) / 7.0)) if (m.state == "playing" and m.guns.cur == "smg" and not m.guns.none and sp > 0.8) else 0.0
	wind_k += (want - wind_k) * (1.0 - exp(-dt * 6.0))
	if wind_k >= 0.012:
		for p in wind:
			p.r += p.v * dt * (0.8 + wind_k * 1.6)
			if p.r > 1.15: p.r = 0.46 + randf() * 0.22; p.a = randf() * TAU; p.v = 0.7 + randf() * 0.6; p.l = 0.08 + randf() * 0.14
	if is_toy(): toy.m = m; toy.update(dt)
	elif not toy.nodes.is_empty(): toy.show(false)   # (out of the toy room: its pieces put away)

# ---------------- drawing ----------------
## the radial glows over the whole view, each with its own stops [[at, colour], ...] (one table: a key always has the same picture)
const GLOW_STOPS := {
	"hurt": [[0.0, Color(1, 40 / 255.0, 60 / 255.0, 0)], [0.45, Color(1, 40 / 255.0, 60 / 255.0, 0)], [1.0, Color(1, 40 / 255.0, 60 / 255.0, 0.55)]],
	"low": [[0.0, Color(120 / 255.0, 0, 20 / 255.0, 0)], [0.55, Color(120 / 255.0, 0, 20 / 255.0, 0)], [1.0, Color(120 / 255.0, 0, 20 / 255.0, 0.6)]],
	"toxic": [[0.0, Color(70 / 255.0, 190 / 255.0, 90 / 255.0, 0)], [0.35, Color(70 / 255.0, 190 / 255.0, 90 / 255.0, 0)], [1.0, Color(70 / 255.0, 190 / 255.0, 90 / 255.0, 0.5)]],
	"stun": [[0.0, Color(1, 1, 1, 0.18)], [0.45, Color(200 / 255.0, 200 / 255.0, 210 / 255.0, 0.35)], [1.0, Color(20 / 255.0, 20 / 255.0, 30 / 255.0, 0.75)]],
	"down": [[0.0, Color(0, 0, 0, 0.35)], [0.5, Color(0, 0, 0, 0.5)], [1.0, Color(0.05, 0.02, 0.02, 0.85)]],
	"watch": [[0.0, Color(1, 0.85, 0.5, 0)], [0.6, Color(1, 0.85, 0.5, 0.0)], [1.0, Color(1, 0.75, 0.35, 0.4)]],
	"wind": [[0.0, Color(70 / 255.0, 1, 150 / 255.0, 0)], [0.5, Color(70 / 255.0, 1, 150 / 255.0, 0)], [1.0, Color(70 / 255.0, 1, 150 / 255.0, 0.24)]],
	"burn": [[0.0, Color(1, 110 / 255.0, 20 / 255.0, 0)], [0.5, Color(1, 110 / 255.0, 20 / 255.0, 0)], [1.0, Color(1, 90 / 255.0, 10 / 255.0, 0.5)]],
	"veil": [[0.0, Color(0.42, 0.9, 0.82, 0)], [0.5, Color(0.42, 0.9, 0.82, 0.03)], [1.0, Color(0.36, 0.82, 0.78, 0.32)]],
	"heart": [[0.0, Color(1, 0.62, 0.3, 0)], [0.6, Color(1, 0.62, 0.3, 0)], [1.0, Color(1, 0.56, 0.24, 0.3)]],
	"hush": [[0.0, Color(0.6, 0.3, 1, 0)], [0.6, Color(0.6, 0.3, 1, 0)], [1.0, Color(0.5, 0.18, 0.95, 0.4)]],
}

## a radial glow over the whole view, as the browser's "radial-gradient(ellipse at center, ...)", from its stops in GLOW_STOPS
func _radial_tex(key: String) -> GradientTexture2D:
	if _tex.has(key): return _tex[key]
	var stops: Array = GLOW_STOPS[key]
	var gr := Gradient.new(); gr.offsets = PackedFloat32Array(stops.map(func(q): return float(q[0]))); gr.colors = PackedColorArray(stops.map(func(q): return q[1]))
	var t := GradientTexture2D.new(); t.gradient = gr; t.fill = GradientTexture2D.FILL_RADIAL; t.fill_from = Vector2(0.5, 0.5); t.fill_to = Vector2(0.5 + 0.7071, 0.5); t.width = 256; t.height = 256
	_tex[key] = t; return t

func _glow(ci, key: String, a: float) -> void:
	if a <= 0.004: return
	ci.draw_texture_rect(_radial_tex(key), Rect2(Vector2.ZERO, ci.size), false, Color(1, 1, 1, clampf(a, 0.0, 1.0)))

## 5-3 (1.90.0, the owner's guide 6.9): a ballerina's mirror has caught your eyes (LivingFoes.dazzle): a sheet of the low
## sun's white over the view at BLIND_A, fading over her glint's time (1.2 s); with 번쩍임 줄이기 no white at all, a dark
## vignette at BLIND_DARK instead. Under the crosshair and the pieces on the glass, which stay to be read
const BLIND_A := 0.7
const BLIND_DARK := 0.6
const BLIND_WHITE := Color("fff6e4")
const BLIND_STOPS := [[0.0, Color(0, 0, 0, 0.3)], [0.55, Color(0, 0, 0, 0.62)], [1.0, Color(0.02, 0.02, 0.04, 1.0)]]   # (not a glow of GLOW_STOPS: a picture of its own)
func _blind(ci, s: Vector2) -> void:
	var f := clampf(LivingFoes.blind / maxf(LivingFoes.blind0, 0.01), 0.0, 1.0)
	if f <= 0.004: return
	if flash_k < 1.0: ci.draw_texture_rect(blind_tex(), Rect2(Vector2.ZERO, s), false, Color(1, 1, 1, BLIND_DARK * f))
	else: ci.draw_rect(Rect2(Vector2.ZERO, s), Color(BLIND_WHITE, BLIND_A * f))
func blind_tex() -> GradientTexture2D:
	if _tex.has("blind"): return _tex.blind
	var gr := Gradient.new(); gr.offsets = PackedFloat32Array(BLIND_STOPS.map(func(q: Array) -> float: return float(q[0]))); gr.colors = PackedColorArray(BLIND_STOPS.map(func(q: Array) -> Color: return q[1]))
	var tx := GradientTexture2D.new(); tx.gradient = gr; tx.fill = GradientTexture2D.FILL_RADIAL; tx.fill_from = Vector2(0.5, 0.5); tx.fill_to = Vector2(0.5 + 0.7071, 0.5); tx.width = 256; tx.height = 256
	_tex.blind = tx; return tx

func _w(font: Font, text: String, fs: int) -> float: return font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x

## text with its top at y (the browser places boxes by their top), left/centre/right of x
## (what is big enough to be read at a glance, your health, your rounds, has a dark edge too, not the drop shadow alone: over
## stage 3's white floor and stage 1's snow the pale numbers were lost. Smaller words would only be smeared by one. 1.106.0)
const EDGE_FROM := 16
func _t(ci, font: Font, text: String, x: float, y: float, fs: int, col: Color, align := "left", shadow := true) -> float:
	var w := _w(font, text, fs); var px := x if align == "left" else (x - w / 2.0 if align == "center" else x - w); var py := y + font.get_ascent(fs)
	if shadow and fs >= EDGE_FROM: ci.draw_string_outline(font, Vector2(px, py), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 5 if fs >= 30 else 3, Color(NIGHT, 0.8 * col.a))
	if shadow: ci.draw_string(font, Vector2(px + 1, py + 1.5), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0, 0, 0, 0.75 * col.a))
	ci.draw_string(font, Vector2(px, py), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col); return w

## 1.107.0 stage 4's ship is gold inside, as the owner's corridor is, and so is what is said under the crosshair: aboard it a dark plate
## lies behind that, as behind the rest of the display. And in stage 1-3 (다음 버전), whose boss stands in a white coat right behind it. Nowhere else
func _dark(ci, g: Game, r: Rect2, a := 1.0) -> void:
	if Store.ship(g.stage) != "" or g.duel != null: _panel(ci, r, Color(PANEL, PANEL.a * a), Color(LINE, LINE.a * a))
func _panel(ci, r: Rect2, bg := PANEL, line := LINE) -> void:
	ci.draw_rect(r, bg); ci.draw_rect(r, line, false, 1.0)

func draw(ci) -> void:
	var s: Vector2 = ci.size; var c := s / 2.0; var g: Game = m.game; var pl: Player = m.player; var guns: Guns = m.guns; var touch: bool = m.look_mode == "touch"
	var t: float = m.time; var W: Dictionary = guns.w(); var st: Dictionary = guns.st()
	var f_title: Font = m.f_title; var f_body: Font = m.f_body; var f_bold: Font = m.f_bold; var f_mono: Font = m.f_mono
	var pct := clampf(pl.hp / pl.max_hp, 0.0, 1.0) * 100.0
	var toy_on := Store.is_toy(g.stage)   # the toy room: the same things, drawn as ToyHud draws them
	if toy_on: toy.m = m
	if g.rm == null: realm.veil_off()   # (a realm battle's black-and-white over: never over another stage's view)
	if m.state == "watch":   # (협동, looking on at somebody: nothing of your own gun and health there, 1.112.0)
		top_y = _topbox(ci, s, c, g, f_mono, f_bold, f_title, touch); _feed(ci, s, touch, f_body, f_mono); return
	# ---- over the view ----
	_wind(ci, s, c)
	_glow(ci, "veil", veil_a); _glow(ci, "heart", heart_a); _glow(ci, "hush", hush_a); _said(ci, s)
	_glow(ci, "hurt", hurt_t * 2.2 * flash_k)
	if not Store.bodiless(g.stage) and pct < 35.0 and not (g.rm != null and pl.out): _glow(ci, "low", (0.55 + sin(t * 6.0) * 0.25 * flash_k) * (1.0 - pct / 35.0) + 0.2)
	var inf := g.infected; var poi := g.poison_t > 0.0; var T := 0.0
	if inf or poi:
		T = minf(g.infect_t, g.poison_t) if (inf and poi) else (g.infect_t if inf else g.poison_t)
		_glow(ci, "toxic", 0.55 + sin(t * 9.0) * 0.25 + maxf(0.0, 5.0 - T) * 0.06)
	if pl.stun_t > 0.0: _glow(ci, "stun", clampf(pl.stun_t, 0.0, 1.0) * (0.75 + sin(t * 7.0) * 0.15))
	if g.burn_t > 0.0: _glow(ci, "burn", 0.5 + sin(t * 8.0) * 0.18)   # (6-B: set alight: the edges of the view flicker orange)
	if g.tm != null and pl.out: _glow(ci, "down", 1.0)   # down: the view darkens
	if g.tm != null and g.tm.key == "freeze" and str(g.tm.mode.phase) in ["open", "look"]: _glow(ci, "watch", 0.6 + 0.4 * sin(t * 5.0))
	if g.stage == Store.ST_TOY_LIVING and LivingFoes.blind > 0.0: _blind(ci, s)   # (5-3: a ballerina's mirror in your eyes)
	var fin: bool = g.world != null and g.world.airbase != null and g.world.airbase.raid != null and g.rm == null   # (최종장1: what is in the air marked, from the gun's seat and on your feet, 1.110.0)
	if fin: final.sight(self, ci, s, c, touch)
	if AssaultHud.on(m): assault.sight(self, ci, s, c, touch)
	if pl.seat == null: _scope_and_cross(ci, s, c, W, guns, pl)
	_dmgdir(ci, c, pl); _warded(ci, c, pl); _slipped(ci, c, pl, toy_on); _resisted(ci, c, toy_on)
	if g.tm != null: _friends(ci, g)
	if not fin: _targets(ci, c, g, pl)
	_dangers(ci, c, pl)
	_noticed(ci)
	if foe_view and Store.settings.dev: _foe_view(ci)
	_lock(ci, s, W, guns, st)
	if g.duel != null: duel.m = m; duel.view(self, ci, s, c, touch)   # (1-3, 1.107.0: the light-saber's part of the screen, DuelHud)
	if toy_on: toy.stickers_draw(ci, c)   # (the toy room: star stickers instead)
	elif hit_t > 0.0:   # the hit mark: white, orange for the head, red for a kill
		var hc := ALARM if hit_kill else (SODIUM if hit_head else Color.WHITE); var sc := (1.75 if hit_head else 1.35) if hit_kill else (1.3 if hit_head else 1.0); hc.a = clampf(hit_t * 6.0, 0.0, 1.0)
		for d in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]: ci.draw_line(c + d.normalized() * 2.0 * sc, c + d.normalized() * 16.0 * sc, hc, 2.0)
	if guns.reload_t > 0.0 and toy_on: toy.reload_bar(ci, c, 1.0 - guns.reload_t / float(W.reload))
	elif guns.reload_t > 0.0:
		_dark(ci, g, Rect2(c.x - 63, c.y + 41, 126, 10))
		ci.draw_rect(Rect2(c.x - 60, c.y + 44, 120, 4), Color(233 / 255.0, 228 / 255.0, 216 / 255.0, 0.15)); ci.draw_rect(Rect2(c.x - 60, c.y + 44, 120.0 * (1.0 - guns.reload_t / float(W.reload)), 4), SODIUM)
	# the hint under the crosshair: what was said, or what to press now
	var ht := hint_text if hint_t > 0.0 else ""
	if ht != "" and hint_at == "map" and touch and not toy_on: _map_tip(ci, s, ht); ht = ""
	var hands := g.duel == null and pl.seat == null      # (in a Vulcan's seat the gun you carry is put away: nothing of its rounds, 1.110.0)
	if ht == "" and hands and int(st.mag) == 0 and float(st.reserve) > 0.0 and guns.reload_t <= 0.0: ht = "장전 버튼을 누르세요" if touch else m.press_by("reload") + " 재장전"
	if ht == "" and hands and guns.spent(): ht = "탄약 없음 · " + ("근접 버튼으로 공격" if touch else m.press_by("melee") + " 근접 공격")   # (1.109.0: not a round left in any gun)
	if ht == "" and not touch: ht = m.key_hint()
	var hx: float = c.x + (_w(f_mono, ht, 13) * 0.5 + 10.0 if ht != "" and m.v3.up_now else 0.0)   # (3인칭, 1.95.0: to the right of the crosshair, off the hero)
	if ht != "" and toy_on and touch: toy.line(ci, ht, s, m.v3.up_now, m._touch_rects().pad, m._touch_buttons())
	elif ht != "" and toy_on: toy.words(ci, ht, hx, c.y + 58, 13)
	elif ht != "" and touch and (fin or AssaultHud.on(m)): AssaultHud.say(self, ci, s, ht, hx)   # (the final chapter: kept between the arrows and the round buttons, 1.110.0)
	elif ht != "": _dark(ci, g, Rect2(hx - _w(f_mono, ht, 12) * 0.5 - 9.0, c.y + 55, _w(f_mono, ht, 12) + 18.0, 22)); _t(ci, f_mono, ht, hx, c.y + 58, 12, SODIUM, "center")
	# the banner a quarter of the way down; the status line over it; infection's countdown under it
	if banner_a > 0.0 and banner_big != "":
		var bf := int(clampf(s.x * 0.09, 40, 92)); var bc := INK; bc.a = banner_a; var sc2 := SODIUM; sc2.a = banner_a
		if toy_on: ToyKit.text(ci, banner_big, c.x, s.y * 0.24, bf, Color(1, 1, 1, banner_a), "center", maxi(4, bf / 7), Color(ToyKit.INK, banner_a)); toy.words(ci, banner_small, c.x, s.y * 0.24 + bf * 1.15 + 6, 15, ToyKit.INK, "center", banner_a)
		else:
			var b2 := banner_box(s, touch and g.rm == null, top_y)
			if banner_small != "": _dark(ci, g, Rect2(c.x - _w(f_mono, banner_small, 13) * 0.5 - 10.0, b2.x + b2.y * 1.15 + 2, _w(f_mono, banner_small, 13) + 20.0, 25), banner_a)
			if touch and (fin or AssaultHud.on(m)): b2.y = AssaultHud.title(self, s, b2.y)   # (its long titles clear of your health, 1.110.0)
			_t(ci, f_title, banner_big, c.x, b2.x, int(b2.y), bc, "center"); _t(ci, f_mono, banner_small, c.x, b2.x + b2.y * 1.15 + 6, 13, sc2, "center")
	var stt := _status(pl, g, touch); _lined = stt != "" and stt == _skill_line()
	if _lined and _skill("whisper") != null and _skill("whisper").since < float(SAID.stay) + float(SAID.out) * 0.6: stt = ""; _lined = false   # (the four letters stand where its line does, on a low screen or with the boss's bar over them: its chip says how long meanwhile)
	if stt != "" and toy_on:
		if g.tm != null and (pl.out or stt == "움직이지 마세요!"): toy.words(ci, stt, c.x, s.y * 0.36, int(clampf(s.x * 0.05, 24, 40)), ToyKit.RED if stt == "움직이지 마세요!" else ToyKit.INK)
		else: toy.words(ci, stt, c.x, status_y(s, touch), int(clampf(s.x * 0.036, 15, 20)), ToyKit.INK)
	elif stt != "":
		var sy := maxf(s.y * 0.23, top_y + 4.0) if touch else s.y * 0.23   # (a phone's box at the top with a row under it, 2-1's and 2-N's, comes down past it: under that, 1.107.0)
		if pl.stun_t > 0.0: _t(ci, f_title, stt, c.x, sy, int(clampf(s.x * 0.08, 30, 52)), Color.WHITE, "center")
		elif g.tm != null and (pl.out or stt == "움직이지 마세요!"): _t(ci, f_title, stt, c.x, s.y * 0.36, int(clampf(s.x * 0.05, 24, 40)), ALARM if stt == "움직이지 마세요!" else INK, "center")
		else:
			var sf := int(clampf(s.x * 0.036, 15, 20)); var sw := _w(f_bold, stt, sf); if banner_a <= 0.0: _dark(ci, g, Rect2(c.x - sw * 0.5 - 10.0, sy - 3.0, sw + 20.0, sf * 1.5 + 6.0))
			_t(ci, f_bold, stt, c.x, sy, sf, Color("b9f5a8"), "center")
	if inf or poi:
		var what := "감염 + 중독" if (inf and poi) else ("감염됨" if inf else "중독됨"); var pulse := 1.0 + 0.06 * (0.5 + 0.5 * sin(t * PI * 2.0))
		var msg := (what + (" · 해독약 버튼을 누르세요" if touch else " · F 키로 해독약 사용")) if g.antidotes > 0 else what + " · 해독약이 없습니다! 상자를 부수세요"
		var left := "%.1f" % maxf(0.0, T); var pill: Rect2 = m.anti_pill(g.inject_on) if touch and s.x >= s.y else Rect2()
		if pill.size.x > 0.0:   # (a phone on its side, 1.107.0: in the middle, as on a computer, they lay over the crosshair and under the antidote's pill; the seconds stand beside the pill now, what it is right under it)
			var ps := int(46.0 * pulse); _t(ci, f_title, left, pill.position.x - 10.0, pill.get_center().y - ps * 0.79, ps, Color("9be88f"), "right")
			if ht == "" or absf(pill.end.y + 5.0 - c.y - 58.0) > 15.0: _t(ci, f_mono, msg, pill.get_center().x, pill.end.y + 5.0, 13, Color("d9f5d2"), "center")   # (a hint said there goes first)
		else:
			var bfs := int(clampf(s.x * 0.12, 48, 84) * pulse)
			_t(ci, f_title, left, c.x, s.y * 0.30, bfs, Color("9be88f"), "center"); _t(ci, f_mono, msg, c.x, s.y * 0.30 + bfs * 1.1, 13, Color("d9f5d2"), "center")
	if g.burn_t > 0.0:   # (6-B) what burns on you, and how long it has left
		_t(ci, f_bold, "화상 %.1f초 · 냉각 수조를 지나면 꺼집니다" % g.burn_t, c.x, c.y + 78, 13, Color("ffb070"), "center")
	if g.rm == null: heat_bar(ci, s, touch, guns, t)   # (the machine gun's heat: the toy room's rubber-band gatling's too)
	if toy_on:   # the toy room: the clock and the boards, the tape, the paper map, the battery, the tray are ToyHud's own controls
		if toy.nodes.is_empty(): toy.draw_all(ci, s, touch)   # (...or, with no HUD to hold them, drawn here in one go)
		return
	if g.rm != null: realm.draw(self, ci, s, c, touch); return   # (a realm battle: its own screen from here)
	var kin := slide_k(in_t)   # (1.71.0: the HUD slides in from its edges as the fight starts)
	if fin:   # (최종장1: its own box, radar and guns; on your feet your health and your own gun as everywhere, 1.110.0)
		final.draw(self, ci, s, c, touch, kin)
		if pl.seat != null or touch: return
	# ---- the box at the top ----
	if kin < 1.0 and not fin: ci.draw_set_transform(Vector2(0.0, -(1.0 - kin) * 90.0))
	if not fin: top_y = _topbox(ci, s, c, g, f_mono, f_bold, f_title, touch)
	if m.world.barracks != null:   # (8-2, the 내무반: nobody's fight, neither health nor a gun, 1.118.0)
		_feed(ci, s, touch, f_body, f_mono)
		if kin < 1.0: ci.draw_set_transform(Vector2.ZERO)
		return
	if touch:   # (1.65.0: health at the top left, the kill lines under it; the gun's rounds and name are on its buttons)
		_feed(ci, s, touch, f_body, f_mono, _vitals_touch(ci, g, pl, pct), (m._touch_rects().pad as Rect2).position.y - 4.0, minf(wall_x, AssaultHud.beside(self, s) if AssaultHud.on(m) else INF) - 6.0)
		if kin < 1.0: ci.draw_set_transform(Vector2.ZERO)
		return
	if not fin: _feed(ci, s, touch, f_body, f_mono)
	if kin < 1.0: ci.draw_set_transform(Vector2((1.0 - kin) * 140.0, 0.0))
	if not fin: _vbars(ci, s, g, pl, f_title, f_bold)
	if kin < 1.0: ci.draw_set_transform(Vector2(0.0, (1.0 - kin) * 110.0))
	# ---- health, bottom left ----
	var bottom := 12.0 if touch else 18.0; var vw := minf(200.0, s.x * 0.4) if touch else minf(280.0, s.x * 0.42); var vx := 16.0
	var items := _items(touch, g); var iy := s.y - bottom
	if not items.is_empty(): iy -= 20.0
	if Store.bodiless(g.stage):   # the village has no health (nor has the wall, 1.102.0): the antidotes you carry
		var y0 := iy - 34.0
		var lw := _t(ci, f_mono, "해독약", vx, y0 + 18, 10, STEEL); var nw := _t(ci, f_mono, str(g.antidotes), vx + lw + 8, y0, 34, Color("9be88f")); _t(ci, f_mono, "개", vx + lw + nw + 16, y0 + 18, 10, STEEL)
	else:
		var by := iy - 8.0; var y0 := by - 6.0 - 34.0 - (4.0 if pl.ward_max() > 0.0 else 0.0)   # (a little higher over the shield's strip)
		var hw := _t(ci, f_mono, str(ceili(pl.hp)), vx, y0, 34, INK); var hl := _t(ci, f_mono, "체력", vx + hw + 10, y0 + 18, 10, STEEL)
		if pl.duck: hl += 12.0 + _t(ci, f_bold, "숙임", vx + hw + 10 + hl + 12.0, y0 + 14, 12, SODIUM)   # (최종장2: down behind something, 1.110.0)
		if pl.ward_max() > 0.0:   # (룬 갑주's shield, 1.102.0)
			var wx := vx + hw + 10 + hl + 14; ward_strip(ci, Rect2(vx, by - 5, vw, 3), pl)
			if pl.ward > 0.0: var wn2 := _t(ci, f_mono, "+%d" % ceili(pl.ward), wx, y0 + 10, 20, WARD); _t(ci, f_mono, "방어막", wx + wn2 + 6, y0 + 18, 10, STEEL)
		ci.draw_rect(Rect2(vx, by, vw, 8), Color(233 / 255.0, 228 / 255.0, 216 / 255.0, 0.12))
		ci.draw_rect(Rect2(vx, by, vw * ghost, 8), Color(1, 82 / 255.0, 96 / 255.0, 0.55))
		ci.draw_rect(Rect2(vx, by, vw * pct / 100.0, 8), bar_color(pct / 100.0, t, heal_t)); ci.draw_rect(Rect2(vx, by, vw, 8), LINE, false, 1.0)
		if heal_t > 0.0: ci.draw_rect(Rect2(vx + vw * pct / 100.0 - 6.0, by - 2, 6, 12), Color(1, 1, 1, heal_t / 0.45 * 0.8))
	var cx := vx
	for it: Array in items:   # what you carry, as chips under your health
		var tw := _w(f_bold, it[0], 11) + 14.0; var col: Color = ALARM if it[1] == "low" else (SODIUM if it[1] == "jet" else INK)
		_panel(ci, Rect2(cx, s.y - bottom - 18, tw, 18), Color(13 / 255.0, 18 / 255.0, 32 / 255.0, 0.55), Color(col, 0.55) if it[1] != "" else Color(INK, 0.3)); _t(ci, f_bold, it[0], cx + 7, s.y - bottom - 17, 11, col, "left", false); cx += tw + 5.0
	# ---- the gun, bottom right; the slots above it (not on a phone) ----
	if g.duel != null:   # (1-3: no gun there, 1.107.0)
		duel.corner(self, ci, s)
		if kin < 1.0: ci.draw_set_transform(Vector2.ZERO)
		return
	var ax := s.x - 16.0; var ay := s.y - bottom
	var mag := str(int(st.mag)); var res := "/ " + ("∞" if float(st.reserve) == INF else str(int(st.reserve)))
	var rw := _w(f_mono, res, 18); _t(ci, f_mono, res, ax, ay - 22, 18, STEEL, "right"); _t(ci, f_mono, mag, ax - rw - 8, ay - 40, 40, ALARM if int(st.mag) <= ceili(float(W.mag) * 0.25) else INK, "right")
	var wn: String = Toys.NAMES[guns.cur] if Store.is_toy(g.stage) else str(W.model) + " " + str(W.name) + (" · 이동 -%d%%" % roundi((1.0 - float(W.moveMul)) * 100.0) if W.get("heavy", false) else "") + (" · 과열" if (W.get("heat", false) and st.get("hot", false)) else "")
	_dark(ci, g, Rect2(ax - _w(f_title, wn, 18) - 7.0, ay - 40 - 6 - 24, _w(f_title, wn, 18) + 14.0, 27))
	_t(ci, f_title, wn, ax, ay - 40 - 6 - 22, 18, SODIUM, "right")
	if not touch:
		var x := ax; var sy := s.y - 96.0 - 18.0
		for i in range(guns.loadout.size() - 1, -1, -1):
			var id = guns.loadout[i]
			if id == null: continue
			var txt := "%d %s" % [i + 1, (Toys.NAMES[id] if Store.is_toy(g.stage) else Custom.weapon(id).short)]; var tw := _w(f_mono, txt, 11) + 14.0; x -= tw
			var on: bool = id == (guns.pending if guns.pending != null else guns.cur)
			_panel(ci, Rect2(x, sy, tw, 18), SODIUM if on else PANEL, SODIUM if on else LINE); _t(ci, f_mono, txt, x + 7, sy + 1, 11, NIGHT if on else STEEL, "left", false); x -= 4.0
	if kin < 1.0: ci.draw_set_transform(Vector2.ZERO)

## the machine gun's heat (1.34.0, the owner's): at the bottom middle, a third of the screen wide, while it is warm in your hands.
## Its bright part how hot it is (to Guns.HEAT_MAX, 100°C since 1.45.0), the rest of it faint; its colour yellow when cool, orange as
## it heats, at 100 a bright red; the degrees at its right end. Jammed, it is that bright red, pulsing, and runs down with the seconds the jam
## has left, which show over it
const HEAT_COLS := [[0.0, Color("ffd21f")], [0.3, Color("ffc41d")], [0.58, Color("ff8c16")], [0.85, Color("ff4a10")], [1.0, Color("ff1006")]]   # (shares of HEAT_MAX: yellow to 30°C, orange by 58, red-orange at 85, red at 100)
static func heat_color(k: float) -> Color:
	k = clampf(k, 0.0, 1.0)
	for i in range(1, HEAT_COLS.size()):
		var a: Array = HEAT_COLS[i - 1]; var b: Array = HEAT_COLS[i]
		if k <= float(b[0]): return (a[1] as Color).lerp(b[1] as Color, (k - float(a[0])) / (float(b[0]) - float(a[0])))
	return HEAT_COLS[HEAT_COLS.size() - 1][1]
static func heat_rect(s: Vector2, touch: bool) -> Rect2:
	var w := s.x / 3.0; var h := clampf(s.y * 0.016, 8.0, 13.0); var bottom := 12.0 if touch else 18.0
	return Rect2((s.x - w) / 2.0, s.y - bottom - h - 4.0, w, h)
## where it goes: heat_rect, lifted clear of whatever else lies there (avoid: rectangles), its words with it (the degrees at its
## right end, the jam's seconds over it)
static func heat_place(s: Vector2, touch: bool, avoid: Array) -> Rect2:
	var r := heat_rect(s, touch)
	for n in 8:
		var foot := Rect2(r.position.x, r.position.y - 26.0, r.size.x + 52.0, r.size.y + 26.0); var top := INF
		for q: Rect2 in avoid:
			if q.size.x > 0.0 and q.grow(4.0).intersects(foot): top = minf(top, q.position.y)
		if top == INF: break
		r.position.y = top - 8.0 - r.size.y
	return r
## what else lies low in the middle now: the chips of what you carry under your health (a long row of them reaches it), the toy
## room's battery and tray, a phone's pills (riding, the soda cans, the rune altar, the alchemist's bomb)
func heat_avoid(s: Vector2, touch: bool) -> Array:
	var out := []; var g: Game = m.game
	if Store.is_toy(g.stage):
		var lay := ToyHud.layout(s, touch, m.safe_in); out.push_back(lay.battery); out.push_back(lay.tray)
	elif not touch:   # (a touch screen's chips are at the top left, 1.65.0)
		var cx := 16.0; var bottom := 18.0   # (as draw lays the chips out)
		for it: Array in _items(touch, g): cx += _w(m.f_bold, it[0], 11) + 14.0 + 5.0
		if cx > 16.0: out.push_back(Rect2(16.0, s.y - bottom - 18.0, cx - 21.0, 18.0))
	if touch:
		var p: Dictionary = m._touch_pills()
		for k in p: out.push_back(p[k][0])
	return out
func heat_where(s: Vector2, touch: bool) -> Rect2: return heat_place(s, touch, heat_avoid(s, touch))
func heat_bar(ci, s: Vector2, touch: bool, guns: Guns, t: float) -> void:
	if heat_a <= 0.01: return
	var r := heat_where(s, touch); var jam: bool = guns._hot().hot; var k: float = clampf(guns.heat_deg() / Guns.HEAT_MAX, 0.0, 1.0)
	var col := heat_color(1.0 if jam else k); var pulse := (0.7 + 0.3 * sin(t * 14.0)) if jam else 1.0
	if jam: k = guns.jam_left() / guns.jam_all()   # (jammed: the red runs down with the seconds left)
	var glow := 1.0 if jam else clampf((k - 0.75) / 0.25, 0.0, 1.0)   # (near the top it glows round its edge)
	if glow > 0.0:
		ci.draw_rect(r.grow(5.0), Color(col, 0.16 * glow * pulse * heat_a)); ci.draw_rect(r.grow(2.5), Color(col, 0.3 * glow * pulse * heat_a))
	ci.draw_rect(r, Color(0, 0, 0, 0.5 * heat_a)); ci.draw_rect(r, Color(col, 0.3 * heat_a))
	var fw := r.size.x * k
	if fw > 0.5: ci.draw_rect(Rect2(r.position, Vector2(fw, r.size.y)), Color(col.lightened(0.12) if jam else col, heat_a * pulse))
	ci.draw_rect(r, Color(1, 1, 1, 0.4 * heat_a), false, 1.0)
	if jam: _t(ci, m.f_bold, "과열 · %.1f초" % guns.jam_left(), r.get_center().x, r.position.y - 24.0, 15, Color(col.lightened(0.25), heat_a), "center")
	else: _t(ci, m.f_mono, "%d°C" % roundi(guns.heat_deg()), r.end.x + 8.0, r.position.y + r.size.y / 2.0 - 8.0, 12, Color(col, heat_a))

## 2-N's waves while it is the stage (1.107.0), null elsewhere; and what the box at the top says there: the wave and how many of
## it are left (the track under them: how much of it is down); in a rest how many you have held, and the seconds to the next
func waves() -> Endless: return m.world.rampart.horde as Endless if m != null and m.get("world") != null and m.world.rampart != null and m.world.rampart.more else null
func _wave_cells(el: Endless, cells: Array) -> Array:
	var best := Store.runs_best()
	if not el.resting: return [cells[0], ["웨이브", str(el.n), INK], ["남은 좀비", str(el.left()), INK], cells[2]]
	var s := ceili(maxf(0.0, el.rest_t)); var at := ["막은 웨이브", str(el.won), INK] if el.won > 0 else ["최고 웨이브", str(best) if best > 0 else "—", INK]
	return [cells[0], at, ["첫 웨이브까지" if el.n == 0 else "다음 웨이브", "%d초" % s, ALARM if s <= 3 else SODIUM], cells[2]]

## the stage, kills and bag; the kill bar; then the safari's or the lab's clock, the bleeding and the boss, stacked under it
func _topbox(ci, s: Vector2, c: Vector2, g: Game, f_mono: Font, f_bold: Font, f_title: Font, touch := false) -> float:
	if AssaultHud.on(m): return assault.box(self, ci, s, c, touch)
	var done := g.kills + g.calm
	var cells := [["스테이지", Store.STAGE_TAG[g.stage], SODIUM], ["처치", "%d / %d" % [done, g.goal], INK], ["가방", Store.won(Store.purse()), INK]]
	var big: Colossus = g.boss.big if g.boss != null else null
	if big != null: cells[1] = ["거인에게 붙은 머리" if not touch else "붙은 머리", "%d / %d" % [big.left, ColossusArt.HEADS], INK]   # (2-2: one to kill, and he is under the box: how much of the pack is left on him instead)
	if g.duel != null: var sec_ := int(g.stats.time); cells[1] = ["시간", "%d:%02d" % [sec_ / 60, sec_ % 60], INK]   # (1-3: one man to fell, his health in full under the box, 1.107.0)
	var el := waves()
	if el != null: cells = _wave_cells(el, cells)
	if m.world.barracks != null: cells.remove_at(1)   # (8-2, the 내무반: nobody to fell)
	if m.world.barracks != null and m.co.camp != null: cells = [["내무반", "%d/%d명" % [Coop.count(), Coop.MOST], SODIUM], ["돈", Store.won(Store.purse()), INK], ["코인", "%d개" % Store.coins(), INK]]   # (협동, between two stages: what can change hands there, 1.118.0)
	if touch: cells.remove_at(0)   # (a touch screen, 1.65.0: the stage is on the banner and the pause; the box narrower)
	if g.tm != null: cells = g.tm.mode.hud_cells()   # stage 5's team modes: their own cells
	var ws := []; var total := 0.0; var lf := 11 if touch else 10
	var hd: Horde = m.world.rampart.horde if m.world.rampart != null and not g.ended else null
	for q in cells: var w: float = maxf(74.0 if hd == null else 236.0 / cells.size(), maxf(_w(f_mono, q[0], lf), _w(f_mono, q[1], 18)) + 28.0); ws.push_back(w); total += w
	var x0 := c.x - total / 2.0; var y0 := 14.0; var h := BOX_H
	_panel(ci, Rect2(x0, y0, total, h), Color(NIGHT, 0.88) if touch else PANEL)
	var x := x0; var kill_i := ((0 if touch else 1) + int(el != null)) if g.tm == null and g.duel == null and m.world.barracks == null else -1   # (the kill cell: its track inside it, 1.71.0)
	var track := (clampf(float(done) / maxf(1.0, g.goal), 0.0, 1.0) if big == null else float(big.left) / ColossusArt.HEADS) if el == null else (el.rest() if el.resting else el.done())
	for i in cells.size():
		if i > 0: ci.draw_line(Vector2(x, y0), Vector2(x, y0 + h), LINE, 1.0)
		_t(ci, f_mono, cells[i][0], x + ws[i] / 2.0, y0 + 5, lf, STEEL, "center", false); _t(ci, f_mono, cells[i][1], x + ws[i] / 2.0, y0 + 20, 18, cells[i][2], "center", false)
		if i == kill_i: _kill_track(ci, kill_track_rect(x, ws[i], y0, h), track)
		x += ws[i]
	var y := y0 + h + 3.0
	if g.tm != null:   # (a team mode's own bar under the whole box, as before)
		var bar: Array = g.tm.mode.hud_bar()
		ci.draw_rect(Rect2(x0, y, total, 4), Color(INK, 0.14)); ci.draw_rect(Rect2(x0, y, total * clampf(float(bar[0]), 0.0, 1.0), 4), bar[1]); y += 7.0
	wall_x = INF
	if hd != null: y = _wall_rows(ci, x0, y, total, hd, touch, 1.0 - (banner_a if touch and s.y < 360.0 else 0.0))
	var pop_y := y
	# the safari: the time to the stampede, then how many are left. the lab: the next cage and its countdown
	var sf: Safari = m.world.safari; var lab: Lab = m.world.lab; var lb := ""; var txt := ""; var sec := ""; var soon := false; var dial := -1.0
	if sf != null and not g.ended:
		var L := sf.left(); var cs := ceili(L)
		lb = "습격 중" if sf.stampede else "습격까지"; txt = "남은 동물" if sf.stampede else "동물 %d마리가 감시탑으로" % g.goal
		sec = ("%d마리" % (g.goal - g.kills - g.calm)) if sf.stampede else "%d:%02d" % [cs / 60, cs % 60]; soon = not sf.stampede and L <= 30.0
		if not sf.stampede: dial = L / Safari.T_STAMPEDE
	elif lab != null and lab.running:
		var nc = lab.next_cage()
		if nc != null:
			var alive := 0
			for e in nc.animals:
				if e.alive: alive += 1
			lb = "다음 우리"; txt = "%d번 · %s" % [nc.n, ("보스 " + Game.BOSS[3].name) if nc.boss else "%s %d마리" % [Animals.ANIMALS[nc.type].name, alive]]
			sec = (("버튼을 누르는 중" if lab.reach == nc else "앞 우리 %d마리 남음" % mini(99, lab.wait_left(nc))) if nc.held else "%d초" % ceili(maxf(0.0, nc.open_at - lab.t)))
			soon = not nc.held and nc.open_at - lab.t <= 3.0
	var lines: Array = [[lb, txt, sec, soon, dial]] if lb != "" else []
	if g.tm != null and not g.ended: lines = g.tm.mode.hud_lines()
	for L: Array in lines:
		y += 4.0; var pulse := 1.0 + (0.06 * (0.5 + 0.5 * sin(m.time * PI / 0.35)) if L[3] else 0.0); var dx := 0.0
		if L.size() > 4 and float(L[4]) >= 0.0: _dial(ci, Vector2(x0 + 11.0, y + 9.0), 9.0 * pulse, float(L[4]), L[3]); dx = 26.0   # (the savanna's time to the stampede: a dial, 1.71.0)
		var lx := _t(ci, f_mono, L[0], x0 + dx, y + 5, 10, SODIUM); var tx := _t(ci, f_bold, L[1], x0 + dx + lx + 8, y + 1, 13, INK)
		_t(ci, f_mono, L[2], x0 + dx + lx + tx + 16, y - 2, int(18 * pulse), ALARM if L[3] else SODIUM); y += 22.0
	var an: Animals = m.enemies.animals
	if an.bleed_t > 0.0:   # bleeding: how many wounds and how long they keep going
		y += 4.0; var bt := "출혈 ×%d" % an.bleed_n; var bw := _w(f_bold, bt, 12) + 10.0
		ci.draw_rect(Rect2(x0, y, bw, 17), Color("c8242f")); _t(ci, f_bold, bt, x0 + 5, y + 1, 12, Color.WHITE, "left", false)
		_t(ci, f_bold, "%d초 · 초당 %d" % [ceili(an.bleed_t), int(Animals.BLEED_DPS * an.bleed_n)], x0 + bw + 5, y + 1, 12, Color("ff8a8a")); y += 17.0
	# the boss, once it has noticed you (4-2's, the gold commander: the bee)
	var B: Enemies.Foe = g.boss
	if g.mid != null and g.mid.alive and g.mid.alert and (B == null or not B.alive or not B.alert or g.mid.dist < B.dist): B = g.mid
	if g.duel != null: duel.m = m; y = duel.rows(self, ci, s, y)
	elif B != null and B.big != null: y = _giant_rows(ci, x0, y, total, B.big, touch)
	elif B != null and B.alive and (B.alert or B.angry or B.hp < B.max_hp) and B.dist < 110.0:
		y += 4.0; var nm := "보스 · " + B.name + (" · " + str(MITE_FORM.get(str(B.k.get("form", "")), "")) if B.type == "mite" else "")
		var nw := _t(ci, f_title, nm, x0, y, 13, Color("ffb3a8")); var bx := x0 + nw + 8.0; var bwid := maxf(120.0, x0 + total - bx)
		ci.draw_rect(Rect2(bx, y + 4, bwid, 7), Color(NIGHT, 0.7)); ci.draw_rect(Rect2(bx, y + 4, bwid * clampf(B.hp / B.max_hp, 0.0, 1.0), 7), ALARM); ci.draw_rect(Rect2(bx, y + 4, bwid, 7), Color(ALARM, 0.5), false, 1.0); y += 18.0
	if touch: y = _hbars(ci, x0, maxf(total, 230.0), y, g)   # (the animal under you and the watchtower: rows here, not tall bars over the buttons)
	for p: Array in pops:   # money from a kill drops out under the box and fades
		var k: float = p[1] / 1.2; _t(ci, f_mono, p[0], x0 + total - 4, pop_y + 6 + 24.0 * k, 13, Color(SODIUM, 1.0 - k), "right")
	return y

## 2-2's giant (1.102.0): his health, with the two lines he is never mended above again; what he has just eaten himself back to, in
## green with its number; under it how near his sores have him to going down on a knee; and while he has the dead in his hand, how
## near he is to dropping them
const MEND := Color("6fe08a")
func _giant_rows(ci, x: float, y: float, w: float, C: Colossus, touch: bool) -> float:
	var e := C.e
	if not e.alive or C.mode == "heap": return y
	var f := clampf(e.hp / e.max_hp, 0.0, 1.0); var k := clampf(C.mend_t / 0.6, 0.0, 1.0); y += 4.0
	var nw := _t(ci, m.f_title, "보스 · " + e.name, x, y, 13, Color("ffb3a8")); var r := Rect2(x + nw + 8.0, y + 3.0, maxf(130.0, x + w - x - nw - 8.0), 9.0); var bw := r.size.x
	ci.draw_rect(r, Color(NIGHT, 0.75)); ci.draw_rect(Rect2(r.position, Vector2(bw * f, 9.0)), ALARM)
	if k > 0.0:
		var g0 := maxf(0.0, f - C.mend / e.max_hp); ci.draw_rect(Rect2(r.position + Vector2(bw * g0, 0), Vector2(bw * (f - g0), 9.0)), Color(MEND, k)); ci.draw_rect(Rect2(r.position + Vector2(bw * f - 1.5, -3.0), Vector2(3.0, 15.0)), Color(Color.WHITE, k * 0.9))
		_t(ci, m.f_mono, "+" + Store.won(int(C.mend)).trim_suffix("원"), r.end.x + 8.0, y - 1.0, 14, Color(MEND, k))
	for i in [1, 2]: var lx := r.position.x + bw * float(Colossus.LINES[i]); ci.draw_line(Vector2(lx, y + 3.0), Vector2(lx, y + 12.0), Color(NIGHT, 0.9), 2.0)
	ci.draw_rect(r, Color(MEND.lerp(ALARM, 1.0 - k), 0.55), false, 1.0)
	var p := clampf(C.poise / C.need(), 0.0, 1.0); ci.draw_rect(Rect2(r.position.x, y + 14.0, bw, 3.0), Color(NIGHT, 0.6)); ci.draw_rect(Rect2(r.position.x, y + 14.0, bw * p, 3.0), SODIUM); y += 20.0
	if C.rig.act == "eat" and not C.hand.is_empty() and C.rig.act_t > 1.1 and C.rig.act_t < 3.45:   # (a row more while it lasts)
		var q := clampf(C.choke / Colossus.CHOKE, 0.0, 1.0); var tw := _t(ci, m.f_bold, "먹는 중 · 입이나 손을 쏘세요", x, y - 1.0, 12, Color(INK, 0.88 + 0.12 * sin(m.time * 14.0) * (0.0 if calm() else 1.0)))
		var b := Rect2(x + tw + 8.0, y + 4.0, maxf(60.0, x + w - x - tw - 8.0), 6.0); ci.draw_rect(b, Color(NIGHT, 0.75)); ci.draw_rect(Rect2(b.position, Vector2(b.size.x * q, 6.0)), SODIUM); ci.draw_rect(b, Color(SODIUM, 0.6), false, 1.0); y += 17.0
	return y

## 2-1 (1.102.0): how it stands at the wall, on a plate under the box and as wide (the field behind it is busy): how many have got
## in (in 2-N of how many that bring the wall down), and how high they stand against it all along. Two rows on a computer. On a phone one:
## two would have brought the banners down over the crosshair, and a low phone's one gives way to a banner while it is up (a: how
## much of the plate is seen; the banner has its place from the first)
func _wall_rows(ci, x: float, y: float, w: float, hd: Horde, touch: bool, a: float) -> float:
	if a <= 0.0: return y
	var fm: Font = m.f_mono; var k := hd.inside(); var soon: bool = k >= (hd.limit / 2 if hd.limit > 0 else int(Horde.ALARM[0])); var said := ("%d/%d" if touch else "%d / %d") % [k, hd.limit] if hd.limit > 0 else str(k); var hot := Color(ALARM if soon else SODIUM, a); var lx := x + 9.0; var gt: Gates = hd.wall.gates; var h := 26.0 if touch else (62.0 if gt == null else 82.0)
	var fs := int((16 if touch else 18) * (1.0 + (0.06 * (0.5 + 0.5 * sin(m.time * PI / 0.35)) if soon else 0.0))); wall_x = x
	_panel(ci, Rect2(x, y, w, h), Color(NIGHT, 0.88 * a) if touch else Color(PANEL, PANEL.a * a), Color(LINE, LINE.a * a))
	if touch:
		lx += _t(ci, fm, "벽 안", lx, y + 7, 11, Color(SODIUM, a), "left", false) + 7.0; _t(ci, fm, said, lx, y + 2, fs, hot, "left", false); lx += _w(fm, "00/00" if hd.limit > 0 else "00", 16) + 11.0
		lx += _t(ci, fm, "벽 앞", lx, y + 7, 11, Color(STEEL, a), "left", false) + 7.0; _heaped(ci, Rect2(lx, y + 4.0, x + w - 9.0 - lx, 14.0), hd, a)
	else:
		lx += _t(ci, fm, "벽 안", lx, y + 9, 10, Color(SODIUM, a), "left", false) + 8.0; lx += _t(ci, m.f_bold, "좀비", lx, y + 5, 13, Color(INK, a), "left", false) + 8.0; _t(ci, fm, said, lx, y + 2, fs, hot, "left", false)
		lx = x + 9.0; lx += _t(ci, fm, "벽 앞 높이", lx, y + 34, 10, Color(STEEL, a), "left", false) + 8.0; _heaped(ci, Rect2(lx, y + 31.0, x + w - 9.0 - lx, 20.0), hd, a)
		if gt != null: _gate_row(ci, x + 9.0, y + 62.0, w - 18.0, gt, a)
	return y + h if a >= 1.0 else y
## how high they stand all along the wall, as you would see it from behind: left to right, the wall's top the line over the strip.
## White till they near the top, red from there on, one that hangs from the edge right up to it and beating; the mark under it
## is where you are along the wall
func _heaped(ci, r: Rect2, hd: Horde, al: float) -> void:
	ci.draw_rect(r, Color(NIGHT, 0.72 * al)); var a := PackedVector2Array(); var col := PackedColorArray(); var b := int((Horde.NX - 2.0 * Rampart.END / Horde.CW) * 0.5); var n := Horde.NX - b * 2
	var beat := 0.7 + 0.3 * sin(m.time * PI / 0.25)
	for i in n:
		var c := i + b; var h := maxf(hd.tops[c], hd.tops[Horde.NX + c]) / Rampart.TOP; var up: bool = hd.edge[c] != 0
		if up: h = 1.0
		if h < 0.02: continue
		var x := r.position.x + (i + 0.5) * r.size.x / n; a.push_back(Vector2(x, r.end.y)); a.push_back(Vector2(x, r.end.y - r.size.y * minf(h, 1.0)))
		var q := Color(ALARM, beat) if up else Color(INK, 0.8).lerp(ALARM, clampf((h - 0.5) / 0.3, 0.0, 1.0)); q.a *= al; col.push_back(q)
	if not a.is_empty(): ci.draw_multiline_colors(a, col, r.size.x / n + 0.3)
	ci.draw_line(r.position, Vector2(r.end.x, r.position.y), Color(INK, 0.75 * al), 1.5); ci.draw_line(Vector2(r.position.x, r.end.y), r.end, Color(LINE, LINE.a * al), 1.0)
	if hd.wall.gates != null: _gates_in(ci, r, hd.wall.gates, al)
	var px: float = r.position.x + r.size.x * clampf((m.player.pos.x + Rampart.END) / (2.0 * Rampart.END), 0.0, 1.0)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(px, r.end.y + 1.0), Vector2(px + 4.5, r.end.y + 7.0), Vector2(px - 4.5, r.end.y + 7.0)]), Color(INK, al))

## 2-N's three gates (1.107.0): in the strip of the wall, where each of them is, a door filled as high as it still holds; it
## beats while they are at it, and is a red gap once it is burst. On a computer a row under it says the same in words
func gate_col(g: Gates.Gate) -> Color:
	var f := g.hp / Gates.HP; var c := STEEL if f >= 0.995 else (SODIUM if f > 0.4 else ALARM)
	if g.open: c = ALARM
	return c.lerp(Color.WHITE, 0.55 * (0.5 + 0.5 * sin(m.time * PI / 0.16))) if g.hurt > 0.0 and not g.open and not calm() else c
func _gates_in(ci, r: Rect2, gt: Gates, al: float) -> void:
	var w := maxf(6.0, r.size.x * 0.045); var h := r.size.y * 0.64
	for g in gt.list:
		var cx := r.position.x + r.size.x * clampf((g.x + Rampart.END) / (2.0 * Rampart.END), 0.0, 1.0); var d := Rect2(clampf(cx - w / 2.0, r.position.x, r.end.x - w), r.end.y - h, w, h); var c := gate_col(g)
		ci.draw_rect(d.grow(1.0), Color(NIGHT, 0.85 * al))
		if g.open: ci.draw_rect(d, Color(c, (0.35 + 0.35 * (0.0 if calm() else sin(m.time * PI / 0.3))) * al))
		else: var f := clampf(g.hp / Gates.HP, 0.0, 1.0); ci.draw_rect(Rect2(d.position.x, d.end.y - h * f, w, h * f), Color(c, 0.9 * al))
		ci.draw_rect(d, Color(c, al), false, 1.0)
func _gate_row(ci, x: float, y: float, w: float, gt: Gates, al: float) -> void:
	var cw := (w - 16.0) / 3.0
	for g in gt.list:
		var x0 := x + g.i * (cw + 8.0); var c := gate_col(g); var lx := x0 + _t(ci, m.f_mono, Gates.SHORT[g.i], x0, y, 10, Color(c if g.open or g.hurt > 0.0 else STEEL, al), "left", false) + 6.0
		if g.open: _t(ci, m.f_bold, "뚫림", lx, y - 2.0, 12, Color(ALARM, al), "left", false); continue
		var b := Rect2(lx, y + 4.0, x0 + cw - lx, 5.0); ci.draw_rect(b, Color(INK, 0.14 * al)); ci.draw_rect(Rect2(b.position, Vector2(b.size.x * clampf(g.hp / Gates.HP, 0.0, 1.0), 5.0)), Color(c if g.hp < Gates.HP * 0.995 else INK, 0.9 * al))

## the kill track (1.71.0, from the bar under the whole box): ten cells along the bottom of the kill cell, under its number, each a
## tenth of the goal and filling as you go; the cell just filled flashes white a pixel taller for SEG_FLASH (the skill's
## segmented meter filling segment by segment). Its place: inside the cell, clear of the number and of the cell's edges
const SEG_FLASH := 0.35
const BOX_H := 52.0   # the box at the top's height (48 until 1.71.0: the track under the number wanted room)
static func kill_track_rect(x: float, w: float, y0: float, h: float) -> Rect2: return Rect2(x + 10.0, y0 + h - 7.0, w - 20.0, 3.0)
func _kill_track(ci, r: Rect2, f: float) -> void:
	_cells(ci, r, f, -1.0, SODIUM)
	var full := int(floorf(f * 10.0 + 1e-4))
	if seg_t > 0.0 and full > 0:
		var cw := (r.size.x - 18.0) / 10.0
		ci.draw_rect(Rect2(r.position.x + (full - 1) * (cw + 2.0), r.position.y - 1.0, cw, r.size.y + 2.0), Color(1, 1, 1, 0.85 * seg_t / SEG_FLASH))
## a time dial (1.71.0, the savanna's line to the stampede): a faint ring, and over it the share of the time left from the top,
## clockwise, amber, red and beating with the numbers in the last 30 s (the skill's "a time dial that pulses near the end")
func _dial(ci, at: Vector2, r: float, left: float, soon: bool) -> void:
	ci.draw_arc(at, r, 0.0, TAU, 32, Color(INK, 0.16), 3.0, true)
	if left > 0.0: ci.draw_arc(at, r, -PI / 2.0, -PI / 2.0 + TAU * clampf(left, 0.0, 1.0), maxi(4, int(32 * left)), ALARM if soon else SODIUM, 3.0, true)

## kill lines: top right (top left after the pause button on a phone), the newest on top, fading after 2.4 s
## y: where the lines start (a touch screen: under the health panel and its chips, 1.65.0); y_max: as many lines as end above it
## (a touch screen: the arrows' top), the newest always; x_max: what a line on the left ends short of, cut with … (2-1's plate)
func _feed(ci, s: Vector2, touch: bool, f_body: Font, f_mono: Font, y := 14.0, y_max := INF, x_max := INF) -> void:
	var fs := 12 if touch else 13; var n := 0
	if touch: y += 6.0
	for L: Array in feed:
		if n > 0 and y + fs + 12.0 > y_max: break
		n += 1
		var a := 1.0 - clampf((float(L[2]) - 2.4) / 0.45, 0.0, 1.0); var tw := _w(f_body, L[0], fs); var mw := (_w(f_mono, "+" + Store.won(L[1]), fs) + 8.0) if int(L[1]) > 0 else 0.0
		var words: String = L[0]; var x := 70.0 + float(m.safe_in[0]); var room := x_max - x - mw - 20.0
		if touch and tw > room:
			while words.length() > 1 and _w(f_body, words + "…", fs) > room: words = words.left(-1)
			words = words.strip_edges() + "…"; tw = _w(f_body, words, fs)
		var w := tw + mw + 20.0; var r := Rect2(x if touch else s.x - 16.0 - w, y, w, fs + 12.0); x = r.position.x
		ci.draw_rect(r, Color(PANEL, PANEL.a * a)); var edge := Color(ALARM if L[3] else SODIUM, a)
		ci.draw_rect(Rect2(x if touch else x + w - 3.0, y, 3, r.size.y), edge)
		_t(ci, f_body, words, x + 10 + (3 if touch else 0), y + 4, fs, Color(INK, a), "left", false)
		if mw > 0.0: _t(ci, f_mono, "+" + Store.won(L[1]), x + 10 + tw + 8 + (3 if touch else 0), y + 4, fs, Color(SODIUM, a), "left", false)
		y += r.size.y + 4.0

## the animal under you and the safari's watchtower: tall red bars on the right
func _bars(g: Game) -> Array:
	var an: Animals = m.enemies.animals; var sf: Safari = m.world.safari; var bars := []
	if an.m != null: bars.push_back([str(Animals.SEAT[an.m.type].name) + ("\n출혈 ×%d" % an.m.bleed_n if an.m.bleed_t > 0.0 else ""), an.m.hp, an.m.max_hp])
	if sf != null and sf.standing and not g.ended: bars.push_back(["감시탑\n탑 위" if sf.on else "감시탑", sf.hp, Safari.TOWER.hp])
	return bars
func _vbars(ci, s: Vector2, g: Game, pl: Player, f_title: Font, f_bold: Font) -> void:
	var x := s.x - 18.0
	for b: Array in _bars(g):
		var f: float = clampf(float(b[1]) / float(b[2]), 0.0, 1.0); var cxm := x - 32.0; var top := s.y * 0.2; var bottom := s.y * 0.7
		var num := Store.won(maxi(0, ceili(b[1]))).trim_suffix("원"); _t(ci, f_title, num, cxm, top, 30, Color("ff6b62"), "center")
		var lines: PackedStringArray = str(b[0]).split("\n"); var lh := 17.0 * lines.size()
		var r := Rect2(cxm - 15, top + 36, 30, maxf(80.0, bottom - top - 36 - 6 - lh))
		ci.draw_rect(r, Color(NIGHT, 0.75)); ci.draw_rect(r, Color(1, 98 / 255.0, 88 / 255.0, 0.7), false, 2.0)
		var low := f < 0.25; var pulse := (0.85 + 0.15 * sin(m.time * PI / 0.4)) if low else 1.0
		var fh := (r.size.y - 6.0) * f; ci.draw_rect(Rect2(r.position.x + 3, r.end.y - 3 - fh, 24, fh), Color(Color("ff7a6e").lerp(Color("d6261c"), 0.5), pulse))
		for i in lines.size(): _t(ci, f_bold, lines[i], cxm, r.end.y + 6 + i * 17, 13, INK, "center")
		x -= 64.0 + 16.0

## the colour of a life (yours, the animal under you, the watchtower): green over half, amber over a quarter, red under it
static func life_color(f: float) -> Color: return VITAL if f > 0.5 else (SODIUM if f > 0.25 else ALARM)
## the health bar's fill (1.74.0, the skill's bars: low values pulse): its colour, and under a quarter of health a pulse to
## the white and back twice a second; healing, a moment brighter
static func bar_color(f: float, t: float, heal: float) -> Color:
	var c := life_color(f)
	if f <= 0.25 and f > 0.0: c = c.lerp(Color.WHITE, 0.3 * (0.5 + 0.5 * sin(t * 12.0)))
	return c.lerp(Color.WHITE, clampf(heal / 0.45, 0.0, 1.0) * 0.25)
## a bar of ten cells 2 px apart (1.65.0): its track faint, the red of a hit catching up behind it (ghost, -1: none), then the fill
func _cells(ci, r: Rect2, f: float, ghost_f: float, col: Color) -> void:
	var cw := (r.size.x - 18.0) / 10.0
	for i in 10:
		var cr := Rect2(r.position.x + i * (cw + 2.0), r.position.y, cw, r.size.y); ci.draw_rect(cr, Color(INK, 0.12))
		var gk := clampf((ghost_f - i / 10.0) * 10.0, 0.0, 1.0); var fk := clampf((f - i / 10.0) * 10.0, 0.0, 1.0)
		if gk > fk: ci.draw_rect(Rect2(cr.position, Vector2(cw * gk, cr.size.y)), Color(ALARM, 0.55))
		if fk > 0.0: ci.draw_rect(Rect2(cr.position, Vector2(cw * fk, cr.size.y)), col)
var _rbox: StyleBoxFlat = null
func _round_box() -> StyleBoxFlat:
	if _rbox == null:
		_rbox = StyleBoxFlat.new(); _rbox.bg_color = Color(NIGHT, 0.88); _rbox.border_color = LINE; _rbox.set_border_width_all(1); _rbox.set_corner_radius_all(7)
	return _rbox
## a touch screen's health (1.65.0, the UI comparison's second design, the owner's pick): a small panel at the top left beside the pause button, the
## number over a bar of ten cells, and what you carry as chips under it (a row too long goes on to another); the bottom corners are
## the thumbs'. The village has no health: the antidotes you carry. Returns the y under it all
static func vitals_rect(ins: Array) -> Rect2: return Rect2(70.0 + float(ins[0]), 14.0 + float(ins[1]), 150.0, 46.0)
func _vitals_touch(ci, g: Game, pl: Player, pct: float) -> float:
	var r := vitals_rect(m.safe_in); var f_mono: Font = m.f_mono; var f_bold: Font = m.f_bold; var x0 := r.position.x + 10.0
	ci.draw_style_box(_round_box(), r)
	if Store.bodiless(g.stage):
		var nw := _t(ci, f_mono, str(g.antidotes), x0, r.position.y + 3, 20, Color("9be88f"), "left", false); _t(ci, f_mono, "해독약", x0 + nw + 6, r.position.y + 12, 11, STEEL, "left", false)
		_t(ci, f_bold, "상자를 부수면 나옵니다" if g.antidotes == 0 else "감염되면 쓰세요", x0, r.position.y + 28, 11, STEEL, "left", false)
	else:
		var hw := _t(ci, f_mono, str(ceili(pl.hp)), x0, r.position.y + 3, 20, INK, "left", false); _t(ci, f_mono, "체력", x0 + hw + 6, r.position.y + 12, 11, STEEL, "left", false)
		if pl.ward_max() > 0.0:   # (룬 갑주's shield, 1.102.0)
			ward_strip(ci, Rect2(x0, r.position.y + 27, 128, 3), pl)
			if pl.ward > 0.0: _t(ci, f_mono, "+%d" % ceili(pl.ward), r.end.x - 10.0, r.position.y + 8, 14, WARD, "right", false)
		_cells(ci, Rect2(x0, r.position.y + 31, 128, 8), pct / 100.0, ghost, bar_color(pct / 100.0, m.time, heal_t))
	var x := r.position.x; var y := r.end.y + 6.0; var right := r.position.x + 240.0; var any := false
	for it: Array in _items(true, g):
		var tw := _w(f_bold, it[0], 11) + 14.0; var col: Color = ALARM if it[1] == "low" else (SODIUM if it[1] == "jet" else INK)
		if any and x + tw > right: x = r.position.x; y += 22.0
		_panel(ci, Rect2(x, y, tw, 18), Color(NIGHT, 0.88), Color(col, 0.55) if it[1] != "" else Color(INK, 0.3)); _t(ci, f_bold, it[0], x + 7, y + 1, 11, col, "left", false)
		x += tw + 5.0; any = true
	return y + 18.0 if any else r.end.y
## a touch screen: the animal under you and the safari's watchtower as rows under the box at the top (1.65.0: the tall bars down
## the right lay over the reload and fire buttons), its name, ten cells coloured as your health is, the number
func _hbars(ci, x0: float, w: float, y: float, g: Game) -> float:
	for b: Array in _bars(g):
		y += 4.0; var f := clampf(float(b[1]) / float(b[2]), 0.0, 1.0); var col := life_color(f)
		var nw := _t(ci, m.f_bold, str(b[0]).replace("\n", " · "), x0, y, 12, INK)
		var num := Store.won(maxi(0, ceili(b[1]))).trim_suffix("원"); var numw := _w(m.f_mono, num, 13)
		var bx := x0 + nw + 8.0; var bw := maxf(90.0, x0 + w - bx - numw - 8.0)
		var low := f < 0.25; var pulse := (0.75 + 0.25 * sin(m.time * PI / 0.4)) if low else 1.0
		ci.draw_rect(Rect2(bx - 2, y + 2, bw + 4, 12), Color(NIGHT, 0.75)); _cells(ci, Rect2(bx, y + 4, bw, 8), f, -1.0, Color(col, pulse))
		_t(ci, m.f_mono, num, bx + bw + 8.0, y - 1, 13, col); y += 18.0
	return y
## the banner's top and size (x, y of the result): a quarter of the way down, or on a touch screen under the box at the top (1.65.0);
## never so big that its second line comes down over the crosshair (on a low screen it did)
static func banner_box(s: Vector2, under_box: bool, box_bottom: float) -> Vector2:
	var y := (maxf(box_bottom, 69.0) + 10.0) if under_box else s.y * 0.24
	var bf := clampf(s.x * 0.09, 40.0, 92.0); bf = minf(bf, maxf(28.0, (s.y / 2.0 - 46.0 - y) / 1.15))
	return Vector2(y, floorf(bf))
## where the banner's words stand just now, both lines; nowhere once they are gone (a friend's name keeps out of them in the 내무반, 1.118.0)
func banner_rect(s: Vector2) -> Rect2:
	if banner_a <= 0.0 or banner_big == "": return Rect2()
	var b := banner_box(s, m.look_mode == "touch" and m.game.rm == null, top_y); var w := maxf(_w(m.f_title, banner_big, int(b.y)), _w(m.f_mono, banner_small, 13) + 20.0)
	return Rect2(s.x * 0.5 - w * 0.5, b.x, w, b.y * 1.15 + 30.0)
## a touch screen's hint about the map (1.65.0): beside the map button, pointing at it, instead of under the crosshair
func _map_tip(ci, s: Vector2, text: String) -> void:
	var ins: Array = m.safe_in; var a := clampf(hint_t / 0.4, 0.0, 1.0); var tw := _w(m.f_bold, text, 12)
	var r := Rect2(s.x - 68.0 - float(ins[2]) - 16.0 - tw - 18.0, 22.0 + float(ins[1]), tw + 18.0 + 16.0, 30.0)
	ci.draw_rect(r, Color(NIGHT, 0.88 * a)); ci.draw_rect(r, Color(SODIUM, 0.7 * a), false, 1.0)
	_t(ci, m.f_bold, text, r.position.x + 9.0, r.position.y + 6.0, 12, Color(INK, a), "left", false)
	var ax := r.end.x - 12.0; var ay := r.get_center().y
	ci.draw_colored_polygon(PackedVector2Array([Vector2(ax + 6, ay), Vector2(ax - 2, ay - 6), Vector2(ax - 2, ay + 6)]), Color(SODIUM, a))

## g: the game, for what only a stage gives you (stage 6's alchemist's bomb: ready, or the seconds until it is)
func _items(touch: bool, g: Game = null) -> Array:
	var it: Dictionary = Store.save.items; var chips := []
	if Store.god(): chips.push_back(["무적 · 개발자 모드" if Store.settings.dev else "무적 · 기록·보상 없음", "jet"])   # (1.51.0: on a replay without developer mode too)
	var tw: HeroTower = m.enemies.turret if (m != null and m.get("enemies") != null) else null   # (거대 룬 포탑, once yours, 1.102.0: how near it is, or how it stands. A touch screen's button says the first)
	if tw != null and tw.up(): chips.push_back([("포탑 체력 %d%%" % ceili(tw.health() * 100.0)) if touch else "룬 포탑 %d초 · 체력 %d%%" % [ceili(tw.left), ceili(tw.health() * 100.0)], "low" if tw.health() <= 0.3 else ""])
	elif tw != null and not touch: chips.push_back(["룬 포탑 준비 · " + m.press_by("turret").trim_suffix(" 키로").trim_suffix("으로") if tw.ready() else "룬 포탑 %d%%" % tw.pct(), "jet" if tw.ready() else ""])
	for k: String in ([] if touch else SKILL.keys()):   # (바람걸음 or 전쟁의 포효, 1.107.0: the same; the cry's gone once cried and over. Its button says it on a touch screen)
		var w = _skill(k)
		if w != null and not (w.on and w.left > 0.0 and _lined) and not (k == "cry" and w.spent and not w.on): chips.push_back(["%s %s" % [SKILL[k][0] + (" (%s)" % Whisper.WAYS[Whisper.way()][0] if k == "whisper" else ""), w.says()] + (_skill_key(k) if w.ready() else ""), "jet" if w.ready() and k != "wings" else ""])
	if g != null and g.has_flask(): chips.push_back([("연금술 폭탄 준비" if touch else "연금술 폭탄 · G") if g.flask_cd <= 0.0 else "연금술 폭탄 %d초" % ceili(g.flask_cd), "jet" if g.flask_cd <= 0.0 else ""])
	if g != null and Store.undead(g.stage) and not Store.bodiless(g.stage): chips.push_back(["해독약 %d개" % g.antidotes, "low" if g.antidotes == 0 else ""])   # (2-2, 1.102.0: your health, and what is for the bites)
	if AssaultHud.on(m) and m.world.field.fight.mates != null: chips.append_array(m.world.field.fight.mates.chips())   # (최종장2's two airmen, 1.110.0)
	if int(it.helmet) > 0: chips.push_back(["헬멧", ""])
	if int(it.vest) > 0: chips.push_back(["조끼 %d/10" % int(it.vest), "low" if int(it.vest) <= 3 else ""])
	if int(it.jet) > 0 and (g == null or g.duel == null): chips.push_back(["제트팩 · 점프 두 번" if touch else "제트팩 · Space 두 번", "jet"])
	if int(it.ivory) > 0: chips.push_back(["상아 %d" % int(it.ivory), ""])
	if Store.failing: chips.push_back(["저장 안 됨", "low"])   # (the storage refusing what is written: 1.74.0, the skill's 12)
	return chips

## 응애's forms, as the boss's line names them (4-3, 1.39.0)
const MITE_FORM := {"robot": "1페이즈 거대 로봇", "saucer": "2페이즈 비행접시", "mite": "맨몸"}

## 5-3: held in a bubble frog's giant bubble (KsBubblefrog: its film round your view, the room's sound muffled), how many of
## your shots still pop it
const TRAP_LINE := "비눗방울 안 · %d발 더 쏘면 터짐"
## the toy room's status line: a little under the top, and (5-3) under the matryoshka's bar while it shows
func status_y(s: Vector2, touch: bool) -> float:
	var y := s.y * 0.23
	if toy.boss_v > 0.0: y = maxf(y, (ToyHud.layout(s, touch, m.safe_in if touch else ToyHud.NONE).boss as Rect2).end.y + 6.0)
	return y

func _status(pl: Player, g: Game, touch: bool) -> String:
	if g.tm != null and pl.out and not g.ended: return g.tm.mode.status() if pl.held else ("장난감 상자 안 · %d초 뒤 다시 출동" % ceili(g.tm.down_t) if g.tm.down_why == "box" else "쓰러짐 · %d초 뒤 다시 출동" % ceili(g.tm.down_t))
	if pl.stun_t > 0.0: return "기절 %.1f" % pl.stun_t
	if pl.fear_t > 0.0: return "공포 %.1f" % pl.fear_t
	if g.stage == Store.ST_TOY_LIVING and pl.held and not LivingFoes.trap.is_empty():   # (5-3: in a bubble frog's giant bubble, 1.90.0)
		var tl: Dictionary = KsBubblefrog.trap_left(LivingFoes.tf)
		if not tl.is_empty(): return TRAP_LINE % int(tl.shots)
	if pl.toss_on: return "공중으로 날아가는 중"
	if g.inject_on: return "해독약 주사 중"
	if pl.jet_on and pl.zero_g: return "제트백팩 · 무중력 비행 · " + Player.jet_zg_hint(touch) + " · %.1f m/s" % pl.vel.length()   # (1.57.0: no fuel burnt there)
	if pl.jet_on: return "제트백팩 %.1f초" % maxf(0.0, pl.jet_t) + ("" if touch else " · Space 위로 · Ctrl(C) 아래로")
	if pl.zero_g:   # (4-3 without gravity: how you move, and how fast you drift)
		var sp := "%.1f m/s" % pl.vel.length()
		return "무중력 · 총 반동으로 이동 · " + sp + (" · 벽에 닿으면 점프로 박차기" if pl.touch_t < 0.3 else "")
	if g.tm != null and not g.ended: return g.tm.mode.status()
	return "" if touch else _skill_line()

## where hits came from: a red arc round the crosshair, turned towards it, fading over a second
func _dmgdir(ci, c: Vector2, pl: Player) -> void:
	var sy := sin(pl.yaw); var cy := cos(pl.yaw)
	for A in arcs:
		if A[0] <= 0.0: continue
		var fr: Vector3 = A[1]; var dx := fr.x - pl.pos.x; var dz := fr.z - pl.pos.z; var rot := atan2(dx * cy - dz * sy, -dx * sy - dz * cy)
		var col := Color(ALARM, clampf(A[0], 0.0, 1.0))
		ci.draw_arc(c, 68.0, -PI / 2.0 - PI / 4.0 + rot, -PI / 2.0 + PI / 4.0 + rot, 24, Color(col, col.a * 0.35), 9.0)
		ci.draw_arc(c, 68.0, -PI / 2.0 - PI / 4.0 + rot, -PI / 2.0 + PI / 4.0 + rot, 24, col, 4.0)

## arrows round the crosshair: to the chest you have to open, or (with ten or fewer left) to the nearest three enemies; on the ship
## only in 4-1 (cleared when every robot of its corridor is down: the last ones found this way)
func aims(g: Game) -> Array:
	var out := []
	if g.tm != null: return [] if (g.ended or m.player.out) else g.tm.mode.aims()   # stage 5's team modes: batteries, home, the train, traps
	if g.team_rm() != null: return []   # (a realm battle marks its own things over the view; on your own the last of them and the chest are pointed at as ever)
	var chest = m.loot.pending() if g._chest_wait else null
	if chest != null: out.push_back([Vector2(chest.x, chest.z), 0.95])
	else:
		var el := waves(); var left := g.goal - g.kills - g.calm if el == null else (0 if el.resting else el.left())
		if el != null and not g.ended:   # (2-N: a gate that is half through, and still being beaten on)
			for q in el.gates.list:
				if not q.open and q.hurt > 0.0 and q.hp < Gates.HP * 0.5: out.push_back([Vector2(q.x, 0.2), 0.9, ALARM])
		if left > 0 and left <= 10 and not g.ended and Store.ship(g.stage) in ["", "corr"] and (g.duel == null or g.duel.off_look() > 0.75):   # (1-3: the one man there, only when you look away from him)
			var near: Array = m.enemies.list.filter(func(e): return e.alive and not e.tamed and not e.extra)
			near.sort_custom(func(a, b): return a.dist < b.dist)
			for i in mini(3, near.size()): out.push_back([Vector2(near[i].pos.x, near[i].pos.z), 0.95 if i == 0 else 0.55])
	return out

func _targets(ci, c: Vector2, g: Game, pl: Player) -> void:
	var sy := sin(pl.yaw); var cy := cos(pl.yaw)
	for a in aims(g):
		var p: Vector2 = a[0]; var dx := p.x - pl.pos.x; var dz := p.y - pl.pos.z; var rot := atan2(dx * cy - dz * sy, -dx * sy - dz * cy)
		var tri := PackedVector2Array([Vector2(0, -96), Vector2(7, -83), Vector2(-7, -83)])
		for i in 3: tri[i] = c + tri[i].rotated(rot)
		if Store.ship(g.stage) != "": ci.draw_circle(c + Vector2(0, -88.0).rotated(rot), 13.0, Color(PANEL, PANEL.a * a[1]))
		ci.draw_colored_polygon(PackedVector2Array([tri[0] + Vector2(1, 1.5), tri[1] + Vector2(1, 1.5), tri[2] + Vector2(1, 1.5)]), Color(0, 0, 0, 0.5 * a[1]))
		ci.draw_colored_polygon(tri, Color(a[2] if a.size() > 2 else SODIUM, a[1]))

## the "!" over a man who has just seen you, from that moment till he acts (his reaction: as long as it really is, so the
## mark is the warning's own timing), popping in; the gunman's glint at his muzzle in its last 0.2 s, his first shot about
## to come (Tele, 1.74.0: a man's first shot came out of nowhere). Not over the far away (past 45 m) nor behind the lens
const NOTICE_FAR := 45.0
func _noticed(ci) -> void:
	if m.enemies == null or m.vcam == null or m.enemies.unseen(): return   # (바람걸음: nobody has seen you)
	var cam: Camera3D = m.vcam; var room := Rect2(Vector2.ZERO, ci.size)
	for e: Enemies.Foe in m.enemies.list:
		if not e.alive or e.seen_t <= 0.0 or e.dist > NOTICE_FAR or not e.g.visible: continue
		var top: Vector3 = e.pos + Vector3(0, e.H + 0.8 * e.scale, 0)
		if cam.is_position_behind(top): continue
		var p := cam.unproject_position(top)
		if not p.is_finite() or not room.has_point(p): continue
		var age := e.seen0 - e.seen_t; var k := 1.0 if calm() else (_pop(age / 0.16))   # (in with a small overshoot; at once with 움직임 줄이기)
		_bang(ci, p, 11.0 * k, Tele.NOTICE)
		if e.seen_t < 0.2 and not bool(e.K.get("melee", false)):   # the glint: his gun's muzzle catching the light as it comes up on you
			var mz: Vector3 = m.enemies.muzzle_of(e)
			if cam.is_position_behind(mz): continue
			var q := cam.unproject_position(mz); var gl := 1.0 - e.seen_t / 0.2; var r := lerpf(4.0, 13.0, gl)
			if not q.is_finite(): continue
			ci.draw_circle(q, r * 0.35, Color(1, 0.97, 0.85, 0.9))
			ci.draw_line(q - Vector2(r, 0), q + Vector2(r, 0), Color(1, 0.95, 0.75, 0.85), 2.0); ci.draw_line(q - Vector2(0, r), q + Vector2(0, r), Color(1, 0.95, 0.75, 0.85), 2.0)

## the size of a pop at u (0 to 1 and on): up past its size and back, then 1
static func _pop(u: float) -> float:
	if u >= 1.0: return 1.0
	var t := clampf(u, 0.0, 1.0); return 0.4 + 0.6 * (1.0 + 2.70158 * pow(t - 1.0, 3.0) + 1.70158 * pow(t - 1.0, 2.0))   # (the usual ease out with its overshoot)

## a "!" s high (its bar and its dot) with its foot at p, in col, outlined dark so it reads on any ground
func _bang(ci, p: Vector2, s: float, col: Color) -> void:
	var bar := PackedVector2Array([p + Vector2(-s * 0.32, -s * 2.0), p + Vector2(s * 0.32, -s * 2.0), p + Vector2(s * 0.18, -s * 0.62), p + Vector2(-s * 0.18, -s * 0.62)])
	var dot := p + Vector2(0, -s * 0.2); var o := maxf(1.5, s * 0.16)
	var rim := PackedVector2Array()
	for v in bar: rim.push_back(v + (v - (p + Vector2(0, -s * 1.3))).normalized() * o)
	ci.draw_colored_polygon(rim, Color(0, 0, 0, 0.7)); ci.draw_circle(dot, s * 0.22 + o, Color(0, 0, 0, 0.7))
	ci.draw_colored_polygon(bar, col); ci.draw_circle(dot, s * 0.22, col)

## 움직임 줄이기 (1.74.0)
func calm() -> bool: return m != null and m.get("calm_ui") == true

## developer mode's view of the men's minds (F4, 1.74.0, the skill's debug view): over each within 40 m its state, how long
## till it acts, whether it sees you, how long it has not
var foe_view := false
func _foe_view(ci) -> void:
	var cam: Camera3D = m.vcam; var room := Rect2(Vector2.ZERO, ci.size); var f_mono: Font = m.f_mono
	for e: Enemies.Foe in m.enemies.list:
		if not e.alive or e.dist > 40.0: continue
		var top: Vector3 = e.pos + Vector3(0, e.H + 0.3 * e.scale, 0)
		if cam.is_position_behind(top): continue
		var p := cam.unproject_position(top)
		if not p.is_finite() or not room.has_point(p): continue
		var line := "%s %s r%.2f %s%s" % [e.type, e.state, maxf(0.0, e.react), "LOS" if e.los else "-", (" n%.1f" % e.no_los) if e.no_los > 0.0 else ""]
		_t(ci, f_mono, line, p.x, p.y - 14.0, 11, Color(0.75, 1.0, 0.8) if e.alert else STEEL, "center")

## a grenade about to go off near you but out of sight (behind you, or past the view's edge): a red arrow round the
## crosshair toward it, a bomb's ball at its tail (its shape says it, not its colour alone), beating as the fuse burns the
## way its ring on the ground does (Tele, 1.74.0: only its beeps told of it till then). In sight, its ring says it
const DANGER_NEAR := 9.0
func _dangers(ci, c: Vector2, pl: Player) -> void:
	if m.proj == null or m.vcam == null: return
	var cam: Camera3D = m.vcam; var sy := sin(pl.yaw); var cy := cos(pl.yaw); var view := Rect2(Vector2.ZERO, ci.size).grow(-40.0).abs()   # (abs: a window under 80 px, the headless one of 64, left a size below 0, the engine's error each frame; 1.76.1)
	for p: Dictionary in m.proj.list:
		if not p.has("ring"): continue
		var q: Vector3 = p.pos
		if q.distance_to(pl.pos) > DANGER_NEAR: continue
		if not cam.is_position_behind(q):
			var sp := cam.unproject_position(q)
			if sp.is_finite() and view.has_point(sp): continue
		var dx := q.x - pl.pos.x; var dz := q.z - pl.pos.z; var rot := atan2(dx * cy - dz * sy, -dx * sy - dz * cy)
		var u := clampf(1.0 - float(p.fuse) / maxf(0.01, float(p.fuse0)), 0.0, 1.0); var a := lerpf(0.55, 1.0, Tele.beat(u, m.proj.clock))
		var tri := PackedVector2Array([Vector2(0, -124), Vector2(10, -106), Vector2(-10, -106)])
		for i in 3: tri[i] = c + tri[i].rotated(rot)
		var ball := c + Vector2(0, -96).rotated(rot)
		ci.draw_colored_polygon(PackedVector2Array([tri[0] + Vector2(1, 1.5), tri[1] + Vector2(1, 1.5), tri[2] + Vector2(1, 1.5)]), Color(0, 0, 0, 0.5 * a))
		ci.draw_circle(ball + Vector2(1, 1.5), 6.5, Color(0, 0, 0, 0.5 * a))
		ci.draw_colored_polygon(tri, Color(Tele.DANGER, a)); ci.draw_circle(ball, 6.0, Color(Tele.DANGER, a))
		ci.draw_line(ball + Vector2(3, -4).rotated(rot), ball + Vector2(6, -8).rotated(rot), Color(Tele.DANGER, a), 2.0)   # (its fuse)

## stage 5's team modes: a little blue mark over each of our soldiers in view (a battery over one carrying), a red battery over
## theirs that carry one
func _friends(ci, g: Game) -> void:
	var cam: Camera3D = m.vcam; var T: ToyMatch = g.tm
	var room := Rect2(Vector2(-200, -200), ci.size + Vector2(400, 400))   # (a mark right by the lens projects to nowhere: none drawn there)
	for a in T.allies:
		if not a.alive or bool(a.k.get("gone", false)): continue
		var top: Vector3 = a.pos + Vector3(0, a.H + 0.6, 0)
		if cam.is_position_behind(top) or top.distance_to(cam.global_position) > 80.0: continue
		var p := cam.unproject_position(top); var col := Color("5f9cff")
		if not p.is_finite() or not room.has_point(p): continue
		ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-6, -8), p + Vector2(6, -8), p + Vector2(0, 0)]), col)
		if a.k.carrying != null: ci.draw_rect(Rect2(p.x - 4, p.y - 22, 8, 12), Color("ffd23a"))
	for e in m.enemies.list:
		if not e.alive or not e.k.has("team") or e.k.get("carrying") == null: continue
		var top2: Vector3 = e.pos + Vector3(0, e.H + 0.9, 0)
		if cam.is_position_behind(top2): continue
		var q := cam.unproject_position(top2)
		if not q.is_finite() or not room.has_point(q): continue
		ci.draw_rect(Rect2(q.x - 5, q.y - 16, 10, 14), Color("ff5260")); ci.draw_rect(Rect2(q.x - 2, q.y - 19, 4, 3), Color("ff5260"))

## the rocket launcher's lock: a turning red diamond on the enemy the next rocket would chase
func _lock(ci, s: Vector2, W: Dictionary, guns: Guns, st: Dictionary) -> void:
	if not W.get("rocket", false) or int(st.mag) <= 0 or guns.reload_t > 0.0 or m.state != "playing": lock_e = null; return
	lock_t -= m.get_process_delta_time()
	if lock_t <= 0.0: lock_t = 0.1; lock_e = guns.rocket_lock()
	if lock_e == null or not lock_e.alive: return
	var cam: Camera3D = m.vcam; var at: Vector3 = m.proj.rocket_centre(lock_e)
	if cam.is_position_behind(at): return
	var p := cam.unproject_position(at)
	if p.x < -0.05 * s.x or p.x > 1.05 * s.x or p.y < -0.05 * s.y or p.y > 1.05 * s.y: return
	var spin := fmod(m.time, 1.2) / 1.2 * TAU; var pts := PackedVector2Array()
	for i in 5: pts.push_back(p + Vector2(20.0 * sqrt(2.0), 0).rotated(spin + PI / 4.0 + i * PI / 2.0))
	ci.draw_polyline(pts, Color(1, 70 / 255.0, 50 / 255.0, 0.35), 6.0); ci.draw_polyline(pts, Color("ff4b3a"), 2.0)
	_t(ci, m.f_mono, "LOCK", p.x + 26, p.y - 30, 11, Color("ff6b5a"))

func _scope_and_cross(ci, s: Vector2, c: Vector2, W: Dictionary, guns: Guns, pl: Player) -> void:
	var ink := Color(str(Store.settings.crossColor)); ink.a = 0.9
	var aim := ads_ink()   # (the aim's own mark once aimed: one colour for every gun, 총기 커스텀)
	if guns.scoped():   # through the scope: black all round a circle, a fine cross in the aim's colour
		var r := minf(s.x, s.y) * 0.42
		if guns.lens.on: guns.lens.draw(ci, self, s, c, r, aim); return   # (the elf's scope, whatever gun it is on: its own glass, 1.101.0)
		if guns.cur == "sniper" and Store.is_toy(m.game.stage): _xbow_sight(ci, s, c, r, aim); return   # (stage 5's tack crossbow: through its big ring sight)
		ci.draw_arc(c, r + s.length(), 0, TAU, 96, Color.BLACK, s.length() * 2.0); ci.draw_arc(c, r, 0, TAU, 96, Color.BLACK, 4.0)
		if guns.cur == "laser": _laser_scope(ci, s, c, r); return   # (응애's laser pointer rifle: its own scope, as the film's)
		ci.draw_line(c - Vector2(r, 0), c + Vector2(r, 0), Color(aim, 0.9), 1.0); ci.draw_line(c - Vector2(0, r), c + Vector2(0, r), Color(aim, 0.9), 1.0); return
	if guns.none: return
	if m.v3.miss.is_finite() and not m.vcam.is_position_behind(m.v3.miss):   # (3인칭, 1.95.0: something close by stands in the shot's way that the camera sees past: a cross where the shot would stop)
		var q: Vector2 = m.vcam.unproject_position(m.v3.miss)
		if q.distance_to(c) > 16.0:
			for w: Array in [[4.0, Color(NIGHT, 0.7)], [2.0, ALARM]]: ci.draw_line(q - Vector2(5, 5), q + Vector2(5, 5), w[1], w[0]); ci.draw_line(q + Vector2(-5, 5), q + Vector2(5, -5), w[1], w[0])
	# the gap: the spread itself, as it falls on the screen
	var fov_r := deg_to_rad(m.cam.fov) / 2.0; var gap := roundf(tan(guns.current_spread()) / tan(fov_r) * s.y / 2.0 + 4.0)
	var co := (1.0 - guns.ads) * (1.0 - pl.sprint_blend); ink.a *= co
	if co > 0.01 and (Store.is_toy(m.game.stage) or guns.cur == "laser"): toy.cross(ci, c, gap, ink, guns.cur)   # (the toy room: each toy its own; 응애's laser rifle its pointer's green dot)
	elif co > 0.01:
		match str(Store.settings.cross):
			"circle": ci.draw_arc(c, maxf(gap + 2.0, 9.0), 0, TAU, 40, ink, 1.5); ci.draw_circle(c, 1.5, ink)
			"big": ci.draw_arc(c, maxf(gap + 24.0, 40.0), 0, TAU, 56, ink, 2.0); ci.draw_circle(c, 1.5, ink)
			"dot": ci.draw_circle(c, 2.5, ink)
			_:
				for d in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]: ci.draw_line(c + d * gap, c + d * (gap + 9.0), ink, 2.0)
				ci.draw_circle(c, 1.5, ink)
	if guns.ads > 0.6 and not W.get("scope", false): ci.draw_circle(c, 6.0, Color(aim, 0.35)); ci.draw_circle(c, 3.0, aim)   # aiming down the sights: a dot (red, unless another colour is chosen)

## stage 5's tack crossbow aimed (1.54.0): looked at through its big ring sight, the hole the tack flies through. The room
## round it only darkened (an open sight: no tube round it); the ring's steel round the view, lit along its top, its stem
## going down from it; under the middle, near your eye and out of focus, the red knob of the tack laid ready; the aim's
## fine cross and its point in the middle, in the aim's colour
const XS_STEEL := Color("3d3a39")
func _xbow_sight(ci, s: Vector2, c: Vector2, r: float, aim: Color) -> void:
	ci.draw_arc(c, r * 1.2 + s.length(), 0, TAU, 96, Color(0.03, 0.025, 0.02, 0.6), s.length() * 2.0)   # (the room round it, darkened)
	ci.draw_rect(Rect2(c.x - r * 0.17, c.y + r * 1.1, r * 0.34, s.y), Color("2c2a29"))   # the stem, its two nuts
	for k in 2: ci.draw_rect(Rect2(c.x - r * 0.26, c.y + r * (1.36 + k * 0.42), r * 0.52, r * 0.2), Color("1f1d1c"))
	ci.draw_arc(c, r * 1.1, 0, TAU, 128, XS_STEEL, r * 0.2)   # the ring
	ci.draw_arc(c, r * 1.17, PI * 1.08, PI * 1.92, 48, Color("8c8784"), r * 0.05)   # ...its top catching the light
	ci.draw_arc(c, r * 1.0, 0, TAU, 128, Color("161514"), r * 0.025)   # ...the hole's edge
	ci.draw_circle(c + Vector2(0, r * 1.42), r * 0.62, Color("8e1416"))   # the tack's knob (its shadowed edge, its body, a soft light on it)
	ci.draw_circle(c + Vector2(0, r * 1.4), r * 0.56, Color("d22327"))
	ci.draw_circle(c + Vector2(-r * 0.16, r * 1.12), r * 0.16, Color(1.0, 0.62, 0.6, 0.55))
	ci.draw_line(c - Vector2(r * 0.92, 0), c + Vector2(r * 0.92, 0), Color(aim, 0.9), 1.0); ci.draw_line(c - Vector2(0, r * 0.92), c + Vector2(0, r * 0.7), Color(aim, 0.9), 1.0)
	ci.draw_circle(c, 2.0, aim)

## the laser pointer rifle seen through its scope (1.53.0; 응애's since 1.54.0), as the owner's film shows it: round the eyepiece its black
## bell (the rubber rings on it, its rim catching the light), the turrets showing over and beside it, the saddle behind,
## the ring and the receiver below; in the eyepiece the lens darkening to its edge, and the reticle lit green: four thick
## bars out from a small gap in the middle, ticks across them, thin black lines on out to the edge
const LS_GREEN := Color(0.36, 1.0, 0.46)
func _laser_scope(ci, s: Vector2, c: Vector2, r: float) -> void:
	var body := Color("131417"); var lift := Color("1d1f23"); var rim := Color("3a3d44")
	# behind the bell: the saddle and its turrets (the elevation over it, the windage on the left, the light's knob on the right), the ring and the receiver below
	ci.draw_rect(Rect2(c.x - r * 0.42, c.y + r * 1.2, r * 0.84, s.y), Color("0f1012"))
	ci.draw_rect(Rect2(c.x - r * 1.6, c.y + r * 1.75, r * 3.2, s.y), Color("15161a")); ci.draw_line(Vector2(c.x - r * 1.6, c.y + r * 1.75), Vector2(c.x + r * 1.6, c.y + r * 1.75), Color("2a2c31"), 2.0)
	for sx: float in [-1.0, 1.0]: ci.draw_rect(Rect2(c.x + (r * 1.18 if sx > 0.0 else -r * 1.36), c.y - r * 0.44, r * 0.18, r * 0.8), Color("101114"))   # (the saddle each side, outside the eyepiece)
	for q: Array in [[Vector2(0.0, -1.47), Vector2(0.64, 0.42), true], [Vector2(-1.5, -0.04), Vector2(0.34, 0.66), false], [Vector2(1.5, -0.04), Vector2(0.34, 0.66), false]]:
		var at: Vector2 = c + (q[0] as Vector2) * r; var sz: Vector2 = (q[1] as Vector2) * r; var box := Rect2(at - sz * 0.5, sz)
		ci.draw_rect(box, body)
		var n := 9
		for i in n:   # (its ridges)
			var t := (i + 0.5) / n
			if q[2]: ci.draw_line(Vector2(box.position.x + box.size.x * t, box.position.y + 2.0), Vector2(box.position.x + box.size.x * t, box.end.y - 2.0), lift, 2.0)
			else: ci.draw_line(Vector2(box.position.x + 2.0, box.position.y + box.size.y * t), Vector2(box.end.x - 2.0, box.position.y + box.size.y * t), lift, 2.0)
		ci.draw_line(box.position, Vector2(box.end.x, box.position.y), rim, 1.5)
	# the bell round the eyepiece, its rubber rings, its rim
	ci.draw_arc(c, r * 1.15, 0, TAU, 96, body, r * 0.3)
	for i in 3: ci.draw_arc(c, r * (1.05 + 0.06 * i), 0, TAU, 96, lift, 1.5)
	ci.draw_arc(c, r * 1.295, PI * 1.02, PI * 1.62, 32, rim, 2.0); ci.draw_arc(c, r * 1.295, PI * 0.1, PI * 0.38, 16, Color(rim, 0.5), 1.5)
	ci.draw_arc(c, r * 1.01, 0, TAU, 96, Color("050506"), r * 0.03)
	# in the eyepiece: the lens's faint glaze, darker toward its edge
	ci.draw_circle(c, r, Color(0.88, 1.0, 0.9, 0.035))
	for i in 7: ci.draw_arc(c, r - (i + 0.5) * r * 0.014, 0, TAU, 96, Color(0, 0, 0, 0.42 - i * 0.06), r * 0.014)
	# the reticle: thin black lines out to the edge, under them the lit bars, their ticks, the gap in the middle
	var gap := r * 0.035; var lit := r * 0.5; var ink := Color(0.02, 0.02, 0.02, 0.92)
	for d: Vector2 in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
		var n2 := Vector2(-d.y, d.x)
		ci.draw_line(c + d * lit, c + d * r, ink, 2.0)
		ci.draw_line(c + d * gap, c + d * lit, Color(0, 0, 0, 0.55), 6.0)   # (dark under the bars: seen on a bright wall)
		ci.draw_line(c + d * gap, c + d * lit, Color(LS_GREEN, 0.28), 9.0)
		ci.draw_line(c + d * gap, c + d * lit, LS_GREEN, 3.0)
		for i in range(1, 5):
			var at: Vector2 = c + d * (gap + (lit - gap) * i / 5.0); var h := r * (0.03 if i % 2 == 0 else 0.018)
			ci.draw_line(at - n2 * h, at + n2 * h, LS_GREEN, 2.0)
	ci.draw_circle(c, 1.4, Color(0.75, 1.0, 0.8, 0.9))

## the colour of the aim's own mark once you aim down the sights (Store.settings.adsColor, chosen in 총기 커스텀 for every gun)
static func ads_ink() -> Color:
	var h := str(Store.settings.get("adsColor", "ff4b3a"))
	return Color(h) if Color.html_is_valid(h) else Color("ff4b3a")

## running with the SMG: green streaks rushing out past the edges, a faint green round the rim
func _wind(ci, s: Vector2, c: Vector2) -> void:
	if wind_k < 0.012: return
	_glow(ci, "wind", wind_k)
	var R := c.length()
	for p in wind:
		var fade := clampf((p.r - 0.44) / 0.18, 0.0, 1.0) * clampf((1.15 - p.r) / 0.25, 0.0, 1.0)
		if fade <= 0.0: continue
		var d := Vector2(cos(p.a), sin(p.a))
		ci.draw_polyline_colors(PackedVector2Array([c + d * p.r * R, c + d * (p.r + p.l) * R]), PackedColorArray([Color(140 / 255.0, 1, 180 / 255.0, 0), Color(140 / 255.0, 1, 180 / 255.0, 0.85 * wind_k * fade)]), p.wd * (0.7 + wind_k * 0.7))
