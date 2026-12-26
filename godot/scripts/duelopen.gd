class_name DuelOpen
extends RefCounted
## How stage 1-3 opens (1.107.0, the owner's: "보스가 정정당당하게 검으로 싸우자고해서 1-1에서얻은 광선검을 한손에 들고 싸운다"): over the
## ring to the man who waits in it with his two hilts unlit; he points one of them at you and says his words; his blades come
## on, and his name with them; then down to your own eyes. A scene of Cut's (kind "duel": its captions, its lower bar for
## what is said, its big name): any press skips it, and whatever of it was not seen has happened all the same (over).

const LINES := [[2.3, "총은 내려놔라."], [4.9, "정정당당하게, 검으로 싸우자!"]]   # (when each is said, s; Duel.SAYS.start is the two of them)
const LIT := 6.0                    # his blades come on
const NAME := 6.5                   # his name
const HOME := 8.0                   # and the last of it, down to your eyes
const LONG := 9.8
const HIM := Vector3(0.0, 1.62, 0.0)   # (his face over his feet, at his size)

var cut; var d: Duel; var said := -1; var lit := false; var home := {}; var fov := 75.0

func _init(c, duel: Duel) -> void:
	cut = c; d = duel; fov = cut.cam.fov; cut.heli.visible = false; cut.rope.visible = false; cut.fig.visible = false; cut.pool.visible = false
	cut._show(cut._title(d.game.stage), "컨테이너로 둘러싼 결투장 · 쌍검 두목이 혼자 기다립니다"); cut.set_fade(1.0, 0.0)
	if cut.say != null: cut.say.text = ""; cut.say.modulate.a = 0.0; cut.say.visible = true
	home = cut._home(LONG - HOME, 2.6, 0.9, "1-1에서 얻은 광선검 한 자루로 맞섭니다")

## a frame of it, t s in: true once it is over
func step(dt: float, t: float) -> bool:
	var e: Enemies.Foe = d.e; var el: Duelist = d.el
	if e == null or el == null: return true
	# ---- him: still, then his arm up at you, then both blades out to his sides
	el.hold_as("calm" if t < float(LINES[0][0]) - 0.15 or (t > float(LINES[1][0]) - 0.1 and t < LIT - 0.25) else "point" if t < LIT else "flare" if t < HOME - 0.2 else "cross" if t < LONG - 0.35 else "")
	if t >= LIT and not lit: lit = true; d.light(); d.marks.flash(e.pos + Vector3(0.0, 1.4, 0.0), 1.0, true); el.flare = 1.2
	el.out = move_toward(el.out, 1.0 if lit else 0.0, dt / 0.34); el.flare = move_toward(el.flare, 0.0, dt * 1.2); d.marks.step(dt, d)
	var talk := 0.0
	for i in LINES.size():
		var u := t - float(LINES[i][0]); var long_ := 0.35 + str(LINES[i][1]).length() * 0.085
		if u > 0.1 and u < long_: talk = (0.2 + 0.55 * absf(sin(u * 11.0)) * (0.65 + 0.35 * sin(u * 4.3 + 1.0))) * minf(1.0, (long_ - u) / 0.15)
	el.yell = talk if t < LIT else maxf(talk, 0.75 * (1.0 - smoothstep(0.5, 1.1, t - LIT)))
	e.g.visible = true; e.bar.visible = false; e.g.position = e.pos; e.g.rotation.y = e.yaw; el.sync(dt, cut.cam.global_transform, true)
	# ---- what is said
	for i in LINES.size():
		if said < i and t >= float(LINES[i][0]): said = i; if cut.say != null: cut.say.text = str(LINES[i][1])
	if cut.say != null and said >= 0:
		var a := t - float(LINES[said][0]); var till := (float(LINES[said + 1][0]) if said + 1 < LINES.size() else HOME) - float(LINES[said][0])
		cut.say.modulate.a = clampf(a / 0.25, 0.0, 1.0) * clampf((till - a) / 0.25, 0.0, 1.0)
	if said == LINES.size() - 1 and t > float(LINES[-1][0]) + 0.8: d.told = true
	if t >= NAME and t < HOME and cut.card != null and not cut.card.visible: cut.card.text = str(e.name); cut.card.add_theme_color_override("font_color", Color("9db8ff")); cut.card.visible = true; cut.card_t = 0.0
	# ---- from where it is seen
	var o := e.pos; var face := o + HIM; var c: Camera3D = cut.cam
	if t < float(LINES[0][0]) - 0.2:
		var k: float = Cut.ease_(clampf(t / (float(LINES[0][0]) - 0.2), 0.0, 1.0)); c.fov = lerpf(62.0, 50.0, k); cut._look_from(Vector3(4.6, 5.6, 11.2).lerp(Vector3(2.4, 2.7, 5.2), k), o + Vector3(0.0, lerpf(0.6, 1.2, k), 0.0))
	elif t < float(LINES[1][0]) - 0.1:   # (up to him from below, past the hilt he points)
		if said == 0 and cut.cap_sub != null and cut.cap_title.visible: cut._show("", "")
		var k: float = Cut.ease_(clampf((t - float(LINES[0][0]) + 0.2) / 2.7, 0.0, 1.0)); c.fov = 42.0; cut._look_from(o + Vector3(lerpf(-1.55, -1.15, k), 1.28, lerpf(3.35, 3.0, k)), face + Vector3(-0.12, -0.12, 0.0))
	elif t < HOME:   # (before him, low and drawing back as the blades come on)
		var k := clampf((t - float(LINES[1][0]) + 0.1) / (HOME - float(LINES[1][0]) + 0.1), 0.0, 1.0); k = 1.0 - pow(1.0 - k, 2.0); c.fov = 46.0
		var sh := maxf(0.0, 1.0 - absf(t - LIT - 0.12) / 0.3) * 0.02 * (0.0 if cut.player.calm_k < 0.5 else 1.0); cut._look_from(o + Vector3(0.75, lerpf(1.5, 0.95, k), lerpf(2.5, 4.3, k)) + Vector3(sin(t * 71.0), sin(t * 83.0), 0.0) * sh, face + Vector3(0.0, lerpf(0.0, -0.36, k), 0.0))
	else:
		if cut.card != null and cut.card.visible: cut.card.visible = false; cut._show("", str(home.sub)); cut.set_fade(0.55, 0.0)
		var k: float = Cut.ease_(clampf((t - HOME) / (LONG - HOME - 0.15), 0.0, 1.0)); c.fov = lerpf(58.0, fov, k); cut._look_from((home.from0 as Vector3).lerp(home.from1, k), (home.at0 as Vector3).lerp(home.at1, k))
	return t >= LONG

## over, or skipped: his blades are lit, his arms are his own again
func over() -> void:
	cut.cam.fov = fov
	if cut.say != null: cut.say.visible = false; cut.say.modulate.a = 1.0
	if d.e == null or d.el == null: return
	if not lit: d.light()
	d.el.out = 1.0; d.el.yell = 0.0; d.el.hold_as("")
