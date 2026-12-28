class_name CoopPlay
extends RefCounted
## What 협동 changes of the main scene's ways (Main.co; 1.112.0). With friends a fight never stands still: under a menu, the map,
## the continue's count, and while you look on after a fall, it goes on with your hands off it (live_on). It starts for all of us
## at once: whoever has seen the opening waits before the fight (wait). It is won or lost by the host's word (Crew.over), and out of
## it everybody goes back to the room (home): to the 내무반, where all of us stand till the next (to_camp, CoopCamp, 1.118.0)

const LIVE := ["paused", "cont", "watch", "ask", "wait"]
const BEHIND := 3.4              # looking on: so far behind him
const OVER_HIM := 0.28

var m = null
var under := "playing"           # what the menu or the map lies over: the fight, or looking on
var told := false                # (at the start) this copy is there, and has said so
var camp: CoopCamp = null        # between two stages: all of us in the 내무반

func on() -> bool: return Coop.crew != null
func looking() -> bool: return m.state == "watch" or (m.state == "paused" and under == "watch")

# ---------------- in, and out ----------------
## the host has sent us off (Coop._begin): the stage opened as from its briefing, and straight in
func begin(st: int) -> void:
	if camp != null: m.to_menu()   # (out of the 내무반 first)
	told = false; under = "playing"; m.cut.abort(); m.ui.sel = st; m.state = "brief"; m.apply_settings(); m.ui.open_brief(st); m.ui.deploy_now()
## your opening seen: at the start, beside the others, till everybody is there
func stand_by() -> void:
	if m.world.field != null: m.world.field.fight.renew()      # (최종장2: what its opening film did with them undone)
	m._set_state("wait"); Coop.crew.beside()
## everybody is there
func go() -> void:
	if Coop.wire != null: Coop.wire.patience(12.0)
	if m.state == "wait": m._go_play()
## 작전 포기: one of us leaves the room; the host's ends the stage for all of us
func quit() -> void:
	if Coop.host: Coop.crew.halt()
	else: Coop.leave()
## the stage is done with (its result read, or given up): the room again
func home(why := "") -> void:
	m.game.cont_on = false; m.to_menu(); Coop.back(); to_camp()
	if why != "": m.ui.notice(why)
## the 내무반, stage 8-2's barracks, with whoever of us is in there: no briefing, nothing to lose there and nothing to win. What you
## have rented waits for the stage it is for (Game.deployed), and what is bought or handed over meanwhile is yours at once (no locks)
func to_camp() -> void:
	if not Coop.on() or Coop.state != "room" or camp != null: return
	m.cut.abort(); m.state = "brief"; m.apply_settings(); m.game.begin(Store.ST_BARRACKS); Store.money_lock = null; Store.ivory_lock = null; Store.own_lock = null
	camp = CoopCamp.new(m); m.ui.back_stack.clear(); m.ui.show_screen(""); m.enter_play(); camp.stand()
## out of it (Main.to_menu)
func strike() -> void: var c := camp; camp = null; c.end()
## the room is no more, in the middle of it
func over() -> void: m.game.cont_on = false; m.to_menu()

# ---------------- its end ----------------
## the end has come with a menu up, or as you lay there or looked on: all of that away
func to_end(to := "playing") -> void:
	if m.state in ["cutscene", "wait"]: m.cut.abort()
	m.ui.hide_cont(); m.ui.hide_ask()
	if m.state == "paused": m.ui.back_stack.clear(); m.ui.show_screen("")
	m.game.cont_on = false; under = "playing"
	if Coop.crew != null and Coop.crew.gone: m.player.pos = Coop.crew.lay; m.player.vel = Vector3.ZERO   # (you looked on from inside him: not there as the end is shown)
	if to == "playing": m.player.out = false; m.player.hp = maxf(m.player.hp, 1.0)
	if m.state != to: m._set_state(to)
func won(info: Dictionary) -> void: to_end(); m.game.won_with(info)
func lost(_info) -> void: to_end("down" if m.game.team_rm() == null else "playing"); m.game.lost_all("dead")

# ---------------- each frame that is not simply the fight ----------------
func live_on(dt: float) -> void:
	if m.state == "wait": _wait(dt); return
	var look := looking(); var f: Friend = Coop.crew.watched() if look else null
	if f != null: m.player.pos = f.pos
	m.tick(dt)
	if not on() or not m.state in LIVE: return   # (over, in this very step)
	if look: _behind(f)
	else: m._pose_you(dt)
	Snd.listener = m.cam.global_position; Snd.listener_yaw = (m.cam if look else m.vcam).rotation.y
	m.hudd.update(dt); m.reward.update(dt); m.hud.queue_redraw()
	if m.state == "cont": m._cont_step(dt)

func _wait(dt: float) -> void:
	var p: Player = m.player; m.time += dt; m.fx.update(dt); m.world.update_world(dt, m.time, p.pos.x, p.pos.z)
	m.cam.position = p.pos + Vector3(0, p.eye, 0); m.cam.rotation = Vector3(p.pitch, p.yaw, 0.0)
	if not told and (m.game.rehearsal == null or m.game.rehearsal.share() < 0.0): told = true; Coop.crew.here()

## from behind whom you look on at, your own way of looking round him
func _behind(f: Friend) -> void:
	if f == null: return
	var p: Player = m.player; var B := Basis.from_euler(Vector3(p.pitch, p.yaw, 0.0), EULER_ORDER_YXZ); var at := f.eye() + Vector3(0, OVER_HIM, 0); var d := BEHIND
	if Phys.raycast_static(at, B.z, d + 0.3, true): d = maxf(0.5, Phys.rh_t - 0.3)
	m.cam.position = at + B.z * d; m.cam.rotation = Vector3(p.pitch, p.yaw, 0.0)

## your hands off it: nothing held, nothing pressed; looking on, a pad's stick still turns the view
func still(dt: float) -> void:
	var p: Player = m.player; var g: Guns = m.guns
	p.in_f = 0.0; p.in_s = 0.0; p.in_run = false; p.in_turn = 0.0; p.in_pitch = 0.0; p.in_up = false; p.in_down = false; p.jump_buf = 0.0; p.duck_held = false
	g.trigger = false; g.ads_held = false; g.lens.slide = 0.0
	if m.state != "watch": p.look_dx = 0.0; p.look_dy = 0.0; return
	if m.pad_dev >= 0:
		var lk := Pad.look(Vector2(Input.get_joy_axis(m.pad_dev, JOY_AXIS_RIGHT_X), Input.get_joy_axis(m.pad_dev, JOY_AXIS_RIGHT_Y))); var rad := 0.0021 * p.sens
		p.look_dx += lk.x * dt / rad; p.look_dy += lk.y * dt / rad

## looking on: Space, a click or a finger the next of them, the mouse round him, Esc the menu
func watch_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		if m.look_mode != "touch" and absf(e.relative.x) < 450.0 and absf(e.relative.y) < 450.0: m.player.look_dx += e.relative.x; m.player.look_dy += e.relative.y
	elif e is InputEventScreenDrag: m.player.look_dx += e.relative.x * 1.7; m.player.look_dy += e.relative.y * 1.7
	elif (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) or (e is InputEventScreenTouch and e.pressed): next()
	elif e is InputEventKey and e.pressed and not e.echo:
		if e.physical_keycode in [KEY_SPACE, KEY_TAB, KEY_ENTER]: next()
		elif e.physical_keycode in [KEY_ESCAPE, KEY_P]: m.pause_game()
func next() -> void: Coop.crew.look_on(1); Snd.play("ui_press")
