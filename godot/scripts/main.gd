extends Node3D
## The running game: the 3D scene, the states (menu, briefing, playing, paused, result), input for mouse, keyboard and touch,
## the camera and the HUD. The screens are in ui.gd, a stage's rules in game.gd.

const NIGHT := Color("0d1220"); const INK := Color("ece6d8"); const STEEL := Color("8f9bb0"); const SODIUM := Color("f2a33a"); const VITAL := Color("5ed6b0")
const BASE_FOV := 74.0

var world: World; var fx: Fx; var proj: Proj; var enemies: Enemies; var loot: Loot; var guns: Guns; var game: Game; var ui: Ui
var cam: Camera3D               # your eye: what the fight goes by, whichever view is drawn
var vcam: Camera3D              # the camera the picture is drawn from: the eye, or in 3인칭 the one behind you (View3)
var v3: View3                   # 3인칭 and the hero (1.95.0)
var cloak := Cloak.new()        # 바람걸음's look on you and on what you hold (1.107.0)
var grade: Grade
var picture: Picture
var player := Player.new()
var state := "menu"
var time := 0.0
var menu_t := 0.0
# the 초기화면's camera (1.75.0): before the gantry crane, and between there and the circle round the yard a glide (CAM_GLIDE)
const CAM_GLIDE := 1.2
var cam_from := Transform3D()   # where the glide began
var cam_k := 1.0                # how far along it is (1: there)
var cam_title := true           # where it is going: the crane (the 초기화면, and the account's screen opened from its 로그인) or the circle
var look_mode := "lock"            # lock (pointer lock), drag (no lock: aim by moving the mouse, Q/E turn), touch
var is_touch := false
var ever_locked := false
var lock_wait := -1.0
var dpr := 1.0
var ui_k := 1.0   # a tablet's touch screen: how much its UI is enlarged over the page's units (touch_zoom)
var base_fov := BASE_FOV
var toy_models := {}; var ruler: Node3D; var hammer := {}; var saber: SaberHand = null; var throw_models := {}; var inspect := false; var laser: MeshInstance3D; var laser_body: MeshInstance3D; var laser_dot: MeshInstance3D; var beam_dot: MeshInstance3D
var carry_view: Node3D = null   # stage 5's battery rush: the battery in your arms
var carry_rest := Transform3D() # ...where it is held
var needle: Node3D; var needle_arm: Node3D; var needle_syr: Node3D; var needle_juice: MeshInstance3D
var gm_models: GunModels
var jet_puff_t := 0.0
var cut: Cut   # the cutscenes: in by helicopter, out by helicopter, the lab, the ship, the look behind a sealed door
var view: Node3D; var view_lens: Node3D; var gun_models := {}; var flash: MeshInstance3D; var flash_light: OmniLight3D
var gun_smoke: GunSmoke   # the smoke about the gun in your hands (the machine gun's), in its lens
var hud: Control; var touch_ui: Control; var fps_label: Label
var hudd: Hud   # the fight's screen (scripts/hud.gd)
var reward: Reward   # a boss's chest's new gun, shown big over it (scripts/reward.gd)
var heat_k := -1.0
var cu_ang := 0.6
var cu_light: OmniLight3D = null   # the menu scene is dark: the gun being fitted out gets a lamp of its own
var f_title: Font; var f_body: Font; var f_bold: Font; var f_mono: Font
var joy_id := -1; var look_id := -1; var fire_id := -1; var joy := Vector2.ZERO; var pad_sprint := false; var pad_last_up := -9.0
## a game pad (1.71.0; Pad has the buttons' table): the one last used (its device), whether it is what was used last (its
## names in the hints, its rumble; till a key, the mouse or a finger), a PlayStation pad's names, the left stick's press
## sprinting till you stop pushing forward, the triggers and the buttons held as last read
var pad_dev := -1; var pad_on := false; var pad_ps := false; var pad_run := false
var _pad_rt := false; var _pad_lt := false; var _pad_up := false; var _pad_down := false
var touch_start := false   # touch known from the start (a phone's or a tablet's browser, the phone app), not a finger on a computer's screen mid-fight
var desk_look := "lock"; var _touch_frame := -1   # (the look a finger took over on a computer, for a key or the mouse to give back; the frame of the last finger)
var _js_cb
var calm_ui := false; var flash_k := 1.0   # 움직임 줄이기, and how bright the muzzle's light and the screen's flashes are (번쩍임 줄이기: 0.45), 1.74.0
## the gun's sway (1.74.0, the skill's 1인칭 weight): the gun in your hands lags a little behind your look and catches up,
## SWAY_MAX at most, gone in about 0.2 s; none along the sights (your aim is yours) nor with 움직임 줄이기
const SWAY_MAX := 0.05; const SWAY_BACK := 11.0
var sway := Vector2.ZERO; var _sway_at := Vector2(INF, INF)
var ads_on := false; var run_on := false   # the right button's aim and Shift's sprint as switches (adsToggle, runToggle): on now
var _trig_step := -1; var _trig_let := false   # the left button pressed before the fight's next step (the count of steps then), and let go before it too
var _steps := 0   # the fight's steps so far (tick)
var _lock_cb; var web_locked := false   # the web: whether the page holds the pointer, kept by the browser's pointerlockchange (no asking every frame)

var co := CoopPlay.new()   # 협동 (1.112.0): what it changes of the ways below
func _ready() -> void:
	Coop.m = self; co.m = self
	Gfx.fplus = RenderingServer.get_current_rendering_method() != "gl_compatibility"   # (the computer's game: Forward+; the web, and the computer's 낮음 since 1.105.0: compatibility)
	if Renderer.boot(): set_process(false); set_process_unhandled_input(false); get_tree().quit(); return   # (started again at once, drawn the light way: Renderer)
	f_title = load("res://fonts/blackhansans_BlackHanSans-Regular.ttf"); f_body = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-Regular.ttf")
	f_bold = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-SemiBold.ttf"); f_mono = load("res://fonts/ibmplexmono_IBMPlexMono-SemiBold.ttf")
	f_mono.fallbacks = [f_bold]; f_title.fallbacks = [f_bold]  # the mono and title fonts have gaps; the body font fills them
	WhisperArt.lettered()   # (and the four Hanja of the demon's skill, which none of them has)
	Input.joy_connection_changed.connect(_pad_link); Pad.ui_actions()   # (a pad gone mid-fight: what it held let go, the fight paused; A and B in the menus)
	ThemeDB.fallback_font = f_body   # (whatever names no font of its own, a drop-down's list, a tooltip: on the web, with no system fonts behind Godot's own, its Korean came out as boxes)
	# (1.105.0: and the engine's own theme's. Every label and button lays its text out once in that font as it is put into a page,
	# before its own is given it; with no Korean in it, the computer's fonts were searched for each: 3 to 7 ms a line, half a second
	# for the shop's list at every press, and a hitch at every new line in a fight. Now 0.05 ms)
	ThemeDB.get_default_theme().default_font = f_body
	if OS.has_feature("web"):
		dpr = float(JavaScriptBridge.eval("window.devicePixelRatio || 1"))
		is_touch = Store.web_touch()   # (a finger the page's main pointer: a phone, a tablet; a touch-screen laptop is a computer, 1.71.0)
	elif OS.has_feature("mobile"):   # the phone app: always touch, and laid out in the units a phone's browser would use
		is_touch = true; dpr = phone_ratio(DisplayServer.screen_get_dpi())
	touch_start = is_touch
	if is_touch: look_mode = "touch"
	get_window().content_scale_factor = dpr; _zoom_touch()
	gpu_name = _gpu_name()
	Phys.flow_thread = not OS.has_feature("web") and OS.get_processor_count() > 1   # (the enemies' way to you found by another core, 1.105.0)
	World.shadow_map_size = 1024 if is_touch else 2048   # the browser game's moon shadow map: 1024 on phones
	world = World.new(); add_child(world)
	# the 3D picture of its own (drawn after the occlusion and shadow pictures the world makes), then the finishing pass
	# from it; the window itself draws no 3D. At most 1.25x (touch) or 1.6x (desktop) of the page's size at first, as in
	# the browser game (on a computer its quality ladder then sets it); four times multisampled on a computer, not on a phone
	picture = Picture.new(); add_child(picture); world.picture = picture
	picture.share = minf(1.0, (1.25 if is_touch else 1.6) / dpr); picture.set_msaa(Viewport.MSAA_DISABLED if is_touch else Viewport.MSAA_4X)
	get_viewport().disable_3d = true
	grade = Grade.new(); add_child(grade); grade.attach(picture.scene_vp); world.grade = grade
	cam = Camera3D.new(); cam.near = 0.05; cam.far = World.FAR; cam.fov = BASE_FOV; cam.rotation_order = EULER_ORDER_YXZ; add_child(cam); cam.make_current()
	picture.follow = cam; vcam = cam
	cam.set_cull_mask_value(MoonShadow.ENCODE, false); cam.set_cull_mask_value(AoView.LAYER, false); cam.set_cull_mask_value(TameLine.LAYER, false)   # those quads are for their own cameras only
	cam.set_cull_mask_value(Gfx.STAND_IN, false)   # (and the zombies' stand-ins for the moon's shadow picture: ZombieArt)
	world.use_ao = not is_touch   # the browser game's occlusion: computers at its top quality levels, never phones
	world.on_level = _on_level; world.on_under = func(_u: int) -> void: _on_level(World.GFX_LEVELS[world.gfx_level])
	if not is_touch:   # the computer's quality ladder, as the browser game's Gfx.init
		world.gfx_soft = gpu_soft(gpu_name); world.gfx_mode = str(Store.settings.gfx)
		if DisplayServer.get_name() != "headless": world.gfx_from = World.card_step(RenderingServer.get_video_adapter_type(), world.gfx_soft) if Gfx.fplus else 0   # (1.105.0; drawn with OpenGL: a computer old or weak enough to need it)
		world.gfx_pace = _paced(); world.gfx_init(Store.level_saved(), Store.cap_saved())
		for v: Viewport in _timed(): RenderingServer.viewport_set_measure_render_time(v.get_viewport_rid(), not OS.has_feature("web"))
	fx = Fx.new(); add_child(fx); world.fx = fx
	proj = Proj.new(); add_child(proj); enemies = Enemies.new(); add_child(enemies); world.tame.en = enemies; loot = Loot.new(); add_child(loot)
	world.caster_roots = [enemies, loot]   # people, animals, robots and what they drop cast the moon's shadow, as there
	guns = Guns.new(); game = Game.new()
	guns.player = player; guns.cam = cam; guns.world = world; guns.enemies = enemies; guns.fx = fx; guns.proj = proj
	guns.hint = hint; guns.banner = banner
	guns.hitmark = func(killed: bool, head: bool) -> void: hudd.hitmark(killed, head); Snd.play(("headshot_kill" if killed else "headshot") if head else "hit")
	proj.player = player; proj.world = world; proj.enemies = enemies; proj.fx = fx; proj.hitmark = guns.hitmark
	enemies.player = player; enemies.cam = cam; enemies.proj = proj; loot.player = player; loot.fx = fx; enemies.fx = fx; enemies.hitmark = guns.hitmark; enemies.say = func(t: String) -> void: feed(t, 0)
	game.world = world; game.player = player; game.enemies = enemies; game.guns = guns; game.proj = proj; game.loot = loot; game.fx = fx
	if not is_touch and not OS.has_feature("web") and DisplayServer.get_name() != "headless": game.rehearsal = Rehearsal.new(); add_child(game.rehearsal)
	game.banner = banner; game.feed = feed; game.on_result = _on_result; game.on_down = _on_down; game.on_revive = _revived
	game.pal_how = func() -> String: return "일시정지 메뉴에서" if look_mode == "touch" else press_by("pal")   # (응애's mind, 1.85.0)
	game.turret_how = func() -> String: return "포탑 버튼으로" if look_mode == "touch" else press_by("turret")   # (거대 룬 포탑, HeroTower, 1.102.0)
	game.skill_how = func(k: String) -> String: return str(Hud.SKILL[k][2]) + " 버튼으로" if look_mode == "touch" else press_by(k)   # (WindWalk, WarCry, Whisper, Wings, 1.107.0)
	enemies.on_drain = func(got: float, from: Vector3) -> void: hudd.drained(got, from)   # (피의 갈증: health drawn out of whom you hurt, 1.107.0)
	game.on_reward = func(id: String) -> void: reward.start(id, hud.size)
	game.on_saber = func(id: String) -> void: reward.start_saber(id, hud.size)   # (1-1's light-saber, and then the gun: 1.107.0)
	game.on_spoils = func(list: Array, rank: String, diff: String) -> void: reward.start_spoils(list, rank, diff, hud.size)
	game.on_card = _card_cut
	game.on_ask = _ask
	enemies.on_bite = game.bitten; enemies.on_poison = game.poison; enemies.on_stun = game.stun; enemies.banner = banner; game.hint = hint
	game.on_flash = func(a: float, from: Vector3) -> void: hudd.hurt(a, from)
	game.on_pay = func(n: int) -> void: if look_mode != "touch": hudd.money_pop(n)
	enemies.on_kill = game.on_kill; world.on_crate = game.on_crate; loot.take = game.take_loot; loot.open_chest = game.open_chest
	player.on_hurt = func(dmg: float, from: Vector3) -> void: hudd.hurt(dmg, from); Snd.play("hurt"); player.hit_kick(from, dmg)   # (the view pushed away from the blow, 1.74.0)
	player.on_slip = func(from: Vector3) -> void:   # (바람걸음: an attack slipped)
		if hudd.slip(from): Snd.play("elf_wind", 0.55, null, true)
	player.on_ward = func(what: String, from: Vector3) -> void:   # (룬 갑주's shield: there again, struck, broken, 1.102.0)
		if hudd.ward(what, from): Snd.play({"up": "wd_up", "hit": "rm_shield_hit", "gone": "wd_gone"}[what], 0.5 if what == "hit" else 0.7, null, true)
	player.on_resist = func(what: String) -> void:   # (...and what would have taken hold of you, and does not)
		if hudd.resist(what): Snd.play("rd_immune", 0.35, null, true)
	player.on_step = func() -> void:
		if not v3.steps(): step_sound()   # (from behind, each of the hero's own feet sounds as it comes down: View3, 1.95.0)
	player.on_print = func() -> void:   # (1.85.0, the owner's: your boot prints in stage 1's snow, BootPrints)
		if world.prints != null and not v3.steps(): world.prints.step(player.pos, player.yaw)
	proj.on_wet = func() -> void: hudd.toy.splash()
	player.on_sneeze = func() -> void: hudd.toy.sneeze()   # (1.101.0: 5-1's pepper)
	player.say = func(t: String) -> void: feed(t, 0)
	world.build_stage(1)
	_build_guns(); v3 = View3.new(); add_child(v3); v3.setup(self); _build_hud()
	cut = Cut.new(); add_child(cut); world.caster_roots.push_back(cut); cut.cam = cam; cut.player = player; cut.game = game; cut.world = world; cut.enemies = enemies; cut.fx = fx
	cut.build_overlay(hud.get_parent(), f_title, f_mono)
	ui = Ui.new(); ui.f_title = f_title; ui.f_body = f_body; ui.f_bold = f_bold; ui.f_mono = f_mono; ui.game = game; ui.guns = guns; ui.is_touch = is_touch; ui.zoom = ui_k
	ui.do_deploy = func() -> void: enter_play(true)
	ui.do_resume = resume_game; ui.do_quit = func() -> void:
		if co.on(): co.quit(); return
		game.forfeit(); game.return_rentals(); god_off(); to_menu()
	ui.do_menu = func() -> void:
		if co.on(): co.home()
		else: to_menu()
	ui.do_title = to_title; ui.do_again = func(stage: int) -> void:
		if co.on(): co.home(); return
		state = "brief"; ui.in_stage = false; ui.open_brief(stage)
	ui.on_settings = apply_settings; ui.do_map = open_map; ui.do_map_close = close_map; ui.do_altar_close = close_altar
	war_ui = WarUi.new(); war_ui.ui = ui; war_ui.m = self; ui.war_line = war_ui.summary; hud.get_parent().add_child(war_ui)
	hud.get_parent().add_child(ui); ui.build(); ui.tac.cam = cam
	Cloud.idle = func() -> bool: return state == "menu" and not Coop.on() and not Store.away and (ui.cur == "menu" or ui.cur == "title" or ui.cur == "account" or ui.cur == "settings")   # (the account's newer progress comes down only here)
	get_viewport().size_changed.connect(_on_resize); _on_resize()
	apply_settings(); to_title(); _bridge(); _watch_lock()
	# 1.74.0 (the skill's 12): a script error shows the error card (ErrorWatch); the storage refusing what is written, and a save
	# read back from its last good copy as the game began, are told (Ui.notice on the menus, Hud's chip in a fight)
	ErrorWatch.install(); _err_seen = ErrorWatch.count; ui.do_error = _error_action; enemies.first_met = _first_met
	Store.storage_failed.connect(_storage_said); if Store.failing: _storage_said(true)
	if Store.restored == "backup": ui.notice("저장 파일을 읽을 수 없어 마지막으로 잘 저장된 백업에서 불러왔습니다", 8.0)
	elif Store.restored == "lost": ui.notice("저장 파일을 읽을 수 없습니다 · 깨진 파일은 save.broken으로 남겨 두고 새로 시작합니다", 10.0)
	if OS.get_cmdline_user_args().has("--smoke"): _smoke.call_deferred()

## a check of a built copy of the game (... --headless -- --smoke): every stage started and played two seconds, then out
func _smoke() -> void:
	var own := Trust.count(Trust.own()); print("smoke: %d authorities of the game's own, %d of the computer's" % [own, Trust.count(OS.get_system_ca_certificates())])   # (without them nobody signs in: 1.119.1)
	if own < 100: print("smoke: the list of authorities is not in this copy"); get_tree().quit(1); return
	for st in ["1", "6", "5", "24", "2", "21", "22", "23", "3", "8", "7", "4", "14", "15", "9", "17", "19", "20", "10", "16", "25", "26", "27", "28", "29"]:   # (25, 26: 최종장1 and 최종장2, the air base, 1.110.0; 16: 6-B, the caldera alone with your guns; 17: 5-1, the kitchen; 19: 5-2, the bathroom; 20: 5-3, the living room; 1.92.0: the yard, 18, gone; 21: 2-1, the wall, 1.102.0; 23: 2-N, the wall without end, 1.107.0; 27, 28, 29: 8, 8-1 and 8-2, 1.117.0)
		command("start " + st); command("sim 2")
		print("smoke: stage %s %s, %d enemies" % [Store.STAGE_TAG.get(int(st), st), state, enemies.list.size()])
	var was := ToyMatch.picked()
	for k in ["rush", "escort", "freeze"]:   # stage 5's team modes
		Store.settings.toyMode = k; command("start 9"); command("sim 2")
		print("smoke: stage 5 %s %s, %d enemies, %d allies" % [k, state, enemies.list.size(), game.tm.allies.size() if game.tm != null else -1])
	Store.settings.toyMode = was
	var was_r := Realm.picked()
	for k in ["sanctum", "siege"]:   # stage 6's team battles
		Store.settings.realmMode = k; command("start 10"); command("sim 2")
		print("smoke: stage 6-1 %s %s, %d fighters" % [k, state, game.rm.all.size() if game.rm != null else -1])
	Store.settings.realmMode = was_r
	var was_a := Realm.picked_altar()
	for k in ["sanctum", "siege", "plain"]:   # 6-B's battles on the caldera (the summon battle: its four landmarks in their niches)
		Store.settings.altarMode = k; command("start 16"); command("sim 2")
		print("smoke: stage 6-B %s %s, %d fighters, graph %d%s" % [k, state, game.rm.all.size() if game.rm != null else -1, game.rm.ai.nodes.size() if game.rm != null else -1, (", %d landmarks" % game.rm.mode.halls.size()) if game.rm != null and game.rm.mode is ModePlain else ""])
	Store.settings.altarMode = was_a
	command("start 11"); command("sim 2")   # 6-2: the plain of the four banners
	print("smoke: stage 6-2 %s, %d fighters, %d landmarks" % [state, game.rm.all.size() if game.rm != null else -1, game.rm.mode.halls.size() if game.rm != null else -1])
	command("start 13"); command("sim 2")   # 6-A: the party of four up the road to the fallen tower
	print("smoke: stage 6-A %s, %d fighters, %d demons" % [state, game.rm.all.size() if game.rm != null else -1, (game.rm.mode as ModeRaid).demons().size() if game.rm != null and game.rm.mode is ModeRaid else -1])
	to_menu(); print("smoke: ok"); get_tree().quit(0)

func apply_settings() -> void:
	Snd.touch = look_mode == "touch"
	grade.allowed = look_mode != "touch"; grade.visible = grade.allowed and grade.level_post and world.toy == null   # phones draw without the finishing pass, as the browser game's do; nor where the quality ladder has turned it off (any setting, a pause or a sortie turned its bloom's views back on, 1.76.1, the review's F-1)
	if look_mode == "touch" and world.use_ao: world.use_ao = false; world.set_ao(false)
	if not is_touch and str(Store.settings.gfx) != world.gfx_mode: world.gfx_aim(_paced()); world.gfx_set_mode(str(Store.settings.gfx))   # the 그래픽 setting (what it goes by first: a ceiling found at 144 frames a second is none at 60)
	enemies.phone = look_mode == "touch"; world.phone = enemies.phone   # no enemy casts the moon's shadow on a phone, as there; and stage 4's ship is drawn there as at 낮음 (1.107.0)
	HpBar.screen_k = HpBar.TOUCH if look_mode == "touch" else 1.0   # (the health bars bigger on a phone's small screen)
	Snd.volume = float(Store.settings.vol); Music.volume = float(Store.settings.get("music", 0.7)); player.sens = float(Store.settings.sens)
	# 1.74.0 (the skill game-detail-bar, 9a and 9d): 효과음 (the sounds under 음량, the music apart), 화면 흔들림, 번쩍임 줄이기 and
	# 움직임 줄이기 (Store.settings0), the right button and Shift as switches, the whole screen
	Snd.sfx = float(Store.settings.get("sfx", 1.0)); player.shake_k = float(Store.settings.get("shake", 1.0))
	calm_ui = bool(Store.settings.get("motionLess", false)); player.calm_k = 0.0 if calm_ui else 1.0; Ui.calm = calm_ui
	flash_k = 0.45 if bool(Store.settings.get("flashLess", false)) else 1.0; hudd.flash_k = flash_k
	if not bool(Store.settings.get("adsToggle", false)) and ads_on: ads_on = false; guns.ads_held = Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and look_mode != "touch"
	if not bool(Store.settings.get("runToggle", false)): run_on = false
	_apply_full(); _apply_pace(); Renderer.settle()
	# 이지모드 (1.68.0, the owner's): the phone app's auto-fire and stage 2's zombie corpse shot (Guns._corpse_shot), on any screen;
	# 하드모드: neither, ever. Since 1.70.0 (the owner's) the corpse shot is 이지모드's to turn off (easyCorpse), and on the Android
	# app and a tablet (Store.easy_only: 이지모드 alone there) auto-fire too (easyAuto); elsewhere 이지모드 always fires by itself.
	# On a computer 이지모드's shots neither shake the view nor kick it up (Guns.calm: it made the owner sick; a phone's was fine).
	# The jab at a crate in reach stays the touch screen's
	var easy := Store.mode() == "easy"
	guns.auto_fire = easy and (not Store.easy_only or bool(Store.settings.get("easyAuto", true)))
	guns.corpse_shot = easy and bool(Store.settings.get("easyCorpse", true))
	guns.auto_jab = look_mode == "touch"; guns.calm = easy and look_mode != "touch"
	for id in Weapons.ORDER: gm_models.apply_look(id, Custom.setup(id))   # parts and paint
	FarArt.on_laser(gun_models.laser, Law.scope_gun() == "laser")   # (the elf's scope on the one gun with no parts of its own, 1.101.0)
	v3.choose(bool(Store.settings.get("view3", false)), str(Store.settings.get("hero", "man")))   # (시점 and 주인공, 1.95.0)
	if ui and ui.cur == "menu": ui.refresh_menu()

## a tablet (a touch screen bigger than the phone the touch screen was laid out on, TOUCH_BASE in a page's units): its touch
## UI (the controls, the fight's screen, the menus) enlarged to that phone's, by the smaller of the two ratios, so that a
## finger's buttons and the words are the phone's size to the eye there too, as the UI comparison found (1.65.0, the owner's
## pick: the second design with the tablet enlargement). A phone, a smaller page and an upright screen: 1, as they were. Only where touch is known from
## the start (the web, the phone app): a computer's touch screen keeps its own size
const TOUCH_BASE := Vector2(915.0, 412.0)
static func touch_zoom(css: Vector2) -> float:
	if css.y > css.x: return 1.0
	return maxf(1.0, minf(css.x / TOUCH_BASE.x, css.y / TOUCH_BASE.y))
func _zoom_touch() -> void:
	if not is_touch or not touch_start: return   # (a computer's touch screen, the web's since 1.71.0 too, keeps its own size)
	var k := touch_zoom(Vector2(get_window().size) / maxf(0.01, dpr))
	if absf(k - ui_k) < 0.001: return
	ui_k = k
	if ui: ui.zoom = k   # (before the window's scale: the menus lay out again as it changes)
	get_window().content_scale_factor = dpr * k

func _on_resize() -> void:
	_zoom_touch()   # (a tablet turned, a page resized: the enlargement again first, then the safe area in the UI's units)
	world.gfx_aim(_paced())   # (the window on another monitor, maybe)
	if OS.has_feature("mobile"): safe_in = insets_of(Rect2(DisplayServer.get_display_safe_area()), Vector2(DisplayServer.window_get_size()), get_window().content_scale_factor)
	if ui and ui.safe != safe_in: ui.safe = safe_in.duplicate(); ui.layout()   # (the menu inside a camera hole: 1.66.0)
	var s := get_viewport().get_visible_rect().size; var aspect := s.x / maxf(1.0, s.y)
	# a narrow screen keeps the same width of view by opening the lens (up to 86 degrees)
	base_fov = BASE_FOV if aspect >= 1.25 else clampf(rad_to_deg(2.0 * atan(tan(deg_to_rad(33.0)) / aspect)), BASE_FOV, 86.0)
	cam.fov = base_fov
	if guns: guns.base_fov = base_fov

# ---------------- the gun in your hands (plain shapes for now) ----------------
const TOY_ADS := Vector3(0.0, -0.07 / 2 - 0.012, -0.24)   # a toy gun aimed, before it is moved to leave the aim in sight (toy_off)
static func toy_ads(id: String) -> Vector3: return TOY_ADS + (Toys.ADS.get(id, Vector3.ZERO) as Vector3)   # (...a toy's own, Toys.ADS)
const TOY_TURNS := [0.0, 0.35, 0.7, 1.05]   # a toy may go down, or down and out to the right (a tall water bottle, a fat tube): the least move
var toy_off := {}
const GUN_SHAPE := {"pistol": [0.2, 0.05, 0.035], "shotgun": [0.62, 0.06, 0.05], "rifle": [0.6, 0.065, 0.045], "smg": [0.4, 0.07, 0.045], "sniper": [0.8, 0.055, 0.045],
	"gl": [0.5, 0.11, 0.09], "lmg": [0.72, 0.09, 0.07], "rocket": [0.85, 0.12, 0.12]}
func _build_guns() -> void:
	view_lens = Node3D.new(); cam.add_child(view_lens)   # (the gun's own lens: see _gun_lens)
	view = Node3D.new(); world.hand_root = view; view_lens.add_child(view); _build_needle(cam)
	gm_models = GunModels.new(); gm_models.build(view)
	gun_smoke = GunSmoke.new(); view_lens.add_child(gun_smoke)
	for id in Weapons.ORDER: gun_models[id] = gm_models.models[id].g
	for id in Toys.ORDER:
		var t := Toys.build(id); view.add_child(t); t.visible = false; toy_models[id] = t
		toy_off[id] = GunModels.clear_offset(t, toy_ads(id), GunModels.CLEAR, TOY_TURNS)   # (aimed, moved just as far as it must be to leave what you aim at in sight: see GunModels.ads)
	ruler = Toys.build("ruler"); view.add_child(ruler); ruler.visible = false
	hammer = RaceArt.hammer(true); view.add_child(hammer.root); (hammer.root as Node3D).visible = false   # (the dwarves' rune hammer, before your own giant turret: Guns.melee_start, 1.102.0)
	for k: String in ThrowArt.KINDS:   # stage 5's things to throw, each in your right hand (ThrowArt, 1.61.0)
		var tg := ThrowArt.build(k); view.add_child(tg); tg.visible = false; throw_models[k] = tg
	# 응애's laser pointer rifle (1.54.0: stage 5's toy of 1.53.0 made a gun of its own): drawn and posed by its own art, as a
	# toy is, aimed as the toys are (moved just as far as it must be to leave the aim in sight)
	var lzg := LaserArt.build(); view.add_child(lzg); lzg.visible = false; gun_models["laser"] = lzg
	toy_off["laser"] = GunModels.clear_offset(lzg, TOY_ADS, GunModels.CLEAR, TOY_TURNS)
	# stage 5's battery rush: the AA cell you carry, held low on the left of the view
	carry_view = ModeRush.battery_node(); carry_view.scale = Vector3.ONE * 0.22; carry_view.position = Vector3(-0.3, -0.42, -0.62); carry_view.rotation = Vector3(0.35, 0.25, 1.25); carry_view.visible = false; cam.add_child(carry_view); carry_rest = carry_view.transform
	# the laser pointer rifle's pointer (1.53.0; 응애's since 1.54.0): its green beam, turned to face you: its green body laid
	# over what is behind it (so it is green on bright walls too), a glow and a bright core added onto it; and its dot where
	# it falls, as the film's; on whenever the rifle is in your hands (_pointer)
	for add in [false, true]:
		var lm := StandardMaterial3D.new(); lm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; lm.albedo_color = Color(1, 1, 1, 1); lm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; lm.disable_fog = true
		if add: lm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		lm.vertex_color_use_as_albedo = true; lm.vertex_color_is_srgb = true; lm.cull_mode = BaseMaterial3D.CULL_DISABLED; lm.albedo_texture = _beam_tex()
		var li := MeshInstance3D.new(); li.mesh = ImmediateMesh.new(); li.material_override = Gfx.see_through(lm); li.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; li.visible = false
		li.custom_aabb = AABB(Vector3(-2000, -2000, -2000), Vector3(4000, 4000, 4000)); li.sorting_offset = 0.01 if add else 0.0; add_child(li)   # (the light added after the body is laid)
		if add: laser = li
		else: laser_body = li
	beam_dot = MeshInstance3D.new(); var bq := QuadMesh.new(); bq.size = Vector2.ONE; beam_dot.mesh = bq
	var bm := StandardMaterial3D.new(); bm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; bm.albedo_texture = Gfx.glow_tex(Color(0.85, 1.0, 0.88, 1.0), Color(0.15, 1.0, 0.35, 0.55))
	bm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; bm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; bm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; bm.billboard_keep_scale = true; bm.disable_fog = true
	beam_dot.material_override = Gfx.see_through(bm); beam_dot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; beam_dot.visible = false; add_child(beam_dot)
	# the customisation's laser: its red dot where the crosshair falls
	var rm := StandardMaterial3D.new(); rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; rm.albedo_color = Color(1, 0.15, 0.1, 1); rm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; rm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; rm.disable_fog = true
	laser_dot = MeshInstance3D.new(); var ls := SphereMesh.new(); ls.radius = 0.05; ls.height = 0.1; laser_dot.mesh = ls; laser_dot.material_override = Gfx.see_through(rm); laser_dot.visible = false; add_child(laser_dot)
	flash = MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(0.16, 0.16); flash.mesh = q
	var fm := StandardMaterial3D.new(); fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; fm.albedo_texture = Gfx.glow_tex(Color(1, 0.95, 0.8, 1), Color(1, 0.7, 0.3, 0.6))
	fm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; fm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; fm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; fm.disable_fog = true
	flash.material_override = Gfx.see_through(fm); flash.visible = false; view.add_child(flash)
	flash_light = OmniLight3D.new(); flash_light.light_color = Color(1, 0.8, 0.5); flash_light.omni_range = 9.0; flash_light.light_energy = 0.0; cam.add_child(flash_light)

## the beam's picture across it: bright along its middle, fading to its edges
static var _beam_t: ImageTexture = null
static func _beam_tex() -> ImageTexture:
	if _beam_t == null:
		var img := Image.create(32, 4, false, Image.FORMAT_RGBA8)
		for x in 32:
			var u := absf((x + 0.5) / 16.0 - 1.0)
			for y in 4: img.set_pixel(x, y, Color(1, 1, 1, pow(1.0 - u, 1.6)))
		_beam_t = ImageTexture.create_from_image(img)
	return _beam_t
## the beam's layers: its body (laid over), its glow and its core (added): how wide at the rifle, at the far end at least
## how many pixels (Fx.PX) wide; their colours
const BEAM_W := [Vector3(0.0085, 0.0060, 2.6), Vector3(0.026, 0.020, 5.0), Vector3(0.0038, 0.0030, 1.1)]
const BEAM_COL := [Color(0.12, 0.88, 0.30, 0.88), Color(0.18, 1.0, 0.34, 0.30), Color(0.55, 1.0, 0.62, 0.6)]
## the laser pointer rifle's beam this frame, from where it leaves the rifle (from) to where it falls (to)
func _pointer(from: Vector3, to: Vector3) -> void:
	var eye := vcam.global_position; var along := to - from
	for li: MeshInstance3D in [laser_body, laser]: (li.mesh as ImmediateMesh).clear_surfaces()
	if along.length() < 0.05: return
	var sa := along.cross(eye - from); var sb := along.cross(eye - to)
	sa = sa.normalized() if sa.length_squared() > 1e-12 else Vector3.ZERO; sb = sb.normalized() if sb.length_squared() > 1e-12 else Vector3.ZERO
	var far := eye.distance_to(to) * Fx.PX
	for li: MeshInstance3D in [laser_body, laser]:
		var im := li.mesh as ImmediateMesh; im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
		for i: int in ([0] if li == laser_body else [1, 2]):
			var bw: Vector3 = BEAM_W[i]; var a := sa * (bw.x * 0.5); var b := sb * (maxf(bw.y, far * bw.z) * 0.5)
			var c0: Color = BEAM_COL[i]; var c1 := Color(c0, c0.a * 0.75)
			for v: Array in [[from - a, 0.0, c0], [from + a, 1.0, c0], [to + b, 1.0, c1], [from - a, 0.0, c0], [to + b, 1.0, c1], [to - b, 0.0, c1]]:
				im.surface_set_color(v[2]); im.surface_set_uv(Vector2(v[1], 0.5)); im.surface_add_vertex(v[0])
		im.surface_end()

## the pump gun's stroke after a shot (0 home, 1 all the way back): back from 0.04 to 0.15 s, home again by 0.28 s, as the
## pump's sound plays (Guns' _pump_t)
static func pump_k(s: float) -> float: return _smooth(0.04, 0.15, s) * (1.0 - _smooth(0.18, 0.28, s))
static func _smooth(a: float, b: float, x: float) -> float:
	var k := clampf((x - a) / (b - a), 0.0, 1.0); return k * k * (3.0 - 2.0 * k)

## the antidote in the hands: a bare left forearm and a syringe of green
func _build_needle(parent: Node3D) -> void:
	needle = Node3D.new(); needle.visible = false; parent.add_child(needle)
	var vm := StandardMaterial3D.new(); vm.vertex_color_use_as_albedo = true; vm.vertex_color_is_srgb = true; vm.roughness = 0.8; vm.no_depth_test = false
	needle_arm = Node3D.new(); needle.add_child(needle_arm)
	var am := MeshInstance3D.new(); am.mesh = Gfx.merge_boxes([[0.24, 0.058, 0.062, -0.13, 0, 0, "222a37"], [0.13, 0.048, 0.052, 0.055, 0.001, 0, "c99a7a"], [0.055, 0.06, 0.066, 0.145, 0, 0, "26292e"], [0.012, 0.062, 0.066, -0.006, 0, 0, "222a37"]]); am.material_override = vm; needle_arm.add_child(am)
	needle_syr = Node3D.new(); needle.add_child(needle_syr)
	var sm := MeshInstance3D.new(); sm.mesh = Gfx.merge_boxes([[0.13, 0.03, 0.03, 0, 0, 0, "dfe8ee"], [0.06, 0.005, 0.005, -0.095, 0, 0, "c9ced6"], [0.008, 0.04, 0.04, 0.066, 0, 0, "f0f0ea"], [0.09, 0.01, 0.01, 0.11, 0, 0, "f0f0ea"], [0.008, 0.036, 0.036, 0.156, 0, 0, "f0f0ea"], [0.06, 0.07, 0.07, 0.05, -0.04, 0.01, "26292e"]])
	var gm := vm.duplicate(); gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; gm.albedo_color = Color(1, 1, 1, 0.75); sm.material_override = gm; needle_syr.add_child(sm)
	needle_juice = MeshInstance3D.new(); var jm := BoxMesh.new(); jm.size = Vector3(0.12, 0.022, 0.022); needle_juice.mesh = jm; needle_juice.material_override = Gfx.unlit(Color("58ff7a"), false); needle_syr.add_child(needle_juice)

## how far the gun lags behind your look this frame (SWAY_MAX): your turn since the last frame left behind, taken back by
## SWAY_BACK a second; a jump of the view (a new stage, a teleport, the camera set by a cutscene) is no turn
## the light-saber you fight 1-3's boss with, made as the first duel begins
func my_saber() -> SaberHand:
	if saber == null: saber = SaberHand.new(self); v3.also(saber.root)
	return saber
func _sway_step(dt: float) -> void:
	var now := Vector2(player.yaw, player.pitch); var d := Vector2.INF
	if _sway_at.x != INF and dt > 0.0: d = Vector2(wrapf(now.x - _sway_at.x, -PI, PI), now.y - _sway_at.y)
	_sway_at = now; sway = sway_next(sway, d, dt)
## the lag after a turn of d (yaw, pitch) over dt: left behind by a fifth of it, at most SWAY_MAX each way, and taken back
static func sway_next(sw: Vector2, d: Vector2, dt: float) -> Vector2:
	if d.length() < 0.6: sw = (sw - d * 0.2).clamp(Vector2(-SWAY_MAX, -SWAY_MAX), Vector2(SWAY_MAX, SWAY_MAX))
	return sw * exp(-dt * SWAY_BACK)

func _pose_gun(dt: float) -> void:
	if guns.post != null: _pose_post(dt); return
	var W := guns.w(); var a := guns.ads * guns.ads * (3.0 - 2.0 * guns.ads); var d: Array = GUN_SHAPE.get(guns.cur, [0.5, 0.07, 0.05])   # (the toy room's own flamethrower has no plain shape: a toy's length is set below)
	var toy := Store.is_toy(game.stage); var shown: bool = not guns.scoped() and not guns.none and not player.out
	var lzg: bool = not toy and guns.cur == "laser"   # 응애's laser pointer rifle (1.54.0): modelled in full by its own art and posed as the toys are
	var art := toy or lzg; var am: Node3D = (toy_models.get(guns.cur) if toy else gun_models.get("laser")) if art else null
	if carry_view != null: carry_view.visible = game.tm != null and game.tm.key == "rush" and game.tm.mode.carry != null and not player.out   # the battery under your arm
	var ham := guns.melee_on and guns.ham and not player.out   # (1.102.0: the rune hammer swung before your giant turret: the gun down out of sight meanwhile, in every stage)
	for id in gun_models: (gun_models[id] as Node3D).visible = not toy and id == guns.cur and shown and not ham
	var throwing := toy and guns.throws.kind != "" and not player.out   # (stage 5: one of your things thrown, Throws: the toy down out of sight meanwhile)
	for id in toy_models: (toy_models[id] as Node3D).visible = toy and id == guns.cur and shown and not guns.melee_on and not throwing
	ruler.visible = toy and guns.melee_on and not guns.ham   # the jab swings a ruler
	(hammer.root as Node3D).visible = ham
	for k in throw_models: (throw_models[k] as Node3D).visible = throwing and k == guns.throws.kind
	var toy_pose := {}   # (what a toy modelled in full shows: the bottle launcher's fire lights the room)
	if art:
		d = [Toys.LENGTH[guns.cur] if toy else LaserArt.LENGTH, 0.07, 0.05]
		var rf: float = (1.0 - guns.reload_t / W.reload) if guns.reload_t > 0.0 else -1.0; var ss: float = guns.since_shot if guns.shot_by == guns.cur else 9.0   # (another gun's shot: this one is as it was left)
		toy_pose = Toys.pose(am, guns.cur, rf, guns.st().mag, W.mag, ss) if toy else LaserArt.pose(am, rf, guns.st().mag, W.mag, ss, guns.shot_ages if guns.shot_by == guns.cur else PackedFloat32Array())
	var hip_scale := clampf((hud.size.x / maxf(1.0, hud.size.y)) / 1.5, 0.55, 1.0); guns.throws.x_scale = hip_scale
	var t_off: Vector2 = toy_off.get(guns.cur, Vector2.ZERO)
	var pos := (Vector3(0.17 * lerpf(hip_scale, 1.0, a), -0.16, -0.3) + (Toys.HIP.get(guns.cur, Vector3.ZERO) as Vector3)).lerp((toy_ads(guns.cur) if toy else TOY_ADS) + Vector3(t_off.x, t_off.y, 0), a)
	if not art: pos = GunModels.hip(guns.cur).lerp(gm_models.ads(guns.cur), a); pos.x *= lerpf(hip_scale, 1.0, a)
	var fp := 1.0 - v3.k   # (1.95.0: from behind the weapon is in the hero's hands, View3: held there, its walk the hero's own)
	if fp < 1.0: pos = v3.base(pos, guns.cur, toy, a); hip_scale = lerpf(1.0, hip_scale, fp)
	var bob := clampf(player.speed_xz / 6.0, 0.0, 1.4) * (1.0 if player.grounded else 0.2) * (1.0 - a * 0.85) * fp; var ph := player.step_phase; var sprint := player.sprint_blend
	var kk: Vector2 = Toys.KICK.get(guns.cur, Vector2.ONE) if toy else GunModels.KICK.get(guns.cur, Vector2.ONE)   # (how much of the shot's kick the gun's view takes: the machine gun's less, its own jolts on top)
	pos.x += sin(ph) * 0.012 * bob + sprint * 0.04; pos.y += -absf(cos(ph)) * 0.012 * bob - sprint * 0.05 + player.land_dip * 0.4 * fp; pos.z += guns.kick_z * kk.x * (1.0 - a * 0.5)
	var rot := Vector3(guns.kick_rot * kk.y * (1.0 - a * 0.5) - sprint * 0.35, sprint * 0.55, sin(ph) * 0.01 * bob)
	_sway_step(dt); var sw_k := (1.0 - a) * (0.0 if calm_ui else 1.0)   # (the gun lagging behind your look: the muzzle left behind and the gun a hair the other way)
	rot.y += sway.x * sw_k; rot.x += sway.y * sw_k; rot.z += sway.x * 0.6 * sw_k; pos.x -= sway.x * 0.12 * sw_k; pos.y += sway.y * 0.08 * sw_k
	if not art: rot.y += float(GunModels.HIP_YAW.get(guns.cur, 0.0)) * (1.0 - a) * fp   # (the launcher turned in a little at the hip)
	elif toy: rot.y += float(Toys.HIP_YAW.get(guns.cur, 0.0)) * (1.0 - a) * fp   # (the gatling too)
	if guns.reload_t > 0.0:
		var c := sin((1.0 - guns.reload_t / W.reload) * PI)
		if toy and guns.cur == "gl": pos += SlingArt.tip(1.0 - guns.reload_t / W.reload) * SlingArt.TIP_POS   # (the slingshot pushed out and up; it turns on your wrist itself, SlingArt.pose, to bring its grip's foot where you see it)
		elif toy and guns.cur == "smg": var tq := CapArt.tip(1.0 - guns.reload_t / W.reload); rot.x += tq.x; rot.z += tq.y; pos.y += tq.z; pos.x += tq.w   # (the cap gun turned on your wrist as its cylinder swings out; the snap that shuts it)
		elif toy and guns.cur == "rifle": var tn := NerfArt.tip(1.0 - guns.reload_t / W.reload); rot.x += tn.x; rot.z += tn.y; pos.y += tn.z; pos.x += tn.w   # (the blaster rolled over to show its well as the magazine is changed, its top toward you as the handle is drawn)
		elif toy and guns.cur == "sniper": var tx := XbowArt.tip(1.0 - guns.reload_t / W.reload); rot.x += tx.x; rot.z += tx.y; pos.y += tx.z; pos.x += tx.w   # (the crossbow rolled over to show its cork strip as it is changed, turned to your hand as its string is drawn and its tack laid)
		elif toy and guns.cur == "lmg": var hd := GatlingArt.hold(1.0 - guns.reload_t / W.reload); pos += hd[0] as Vector3; rot += hd[1] as Vector3   # (the gatling brought up before you, its muzzle up, as the bands go on)
		elif toy and guns.cur == "shotgun": var hw := WaterArt.hold(1.0 - guns.reload_t / W.reload); pos += hw[0] as Vector3; rot += hw[1] as Vector3   # (the water gun turned in to your left hand, its tank's neck where you see it, as its cap comes off and the bottle is poured in)
		elif toy and guns.cur == "pistol": var hp := DartGunArt.hold(1.0 - guns.reload_t / W.reload); pos += hp[0] as Vector3; rot += hp[1] as Vector3   # (the dart pistol turned on your wrist, its back toward your left hand, as the next dart is slid in, 1.63.0)
		elif lzg: var tl := LaserArt.tip(1.0 - guns.reload_t / W.reload); rot.x += tl.x; rot.z += tl.y; pos.y += tl.z; pos.x += tl.w   # (the laser rifle rolled over, its muzzle up, as its magazine is changed; a jolt as it goes home and as the bolt catch snaps)
		elif toy: rot.x += c * 0.22; rot.z += c * 0.3; pos.y += c * 0.02; pos.x -= c * 0.05   # tipped up and turned a little, so you see the hands' work
		else: var tp := GunModels.reload_tip(guns.cur, 1.0 - guns.reload_t / W.reload); rot.x -= tp.x; rot.z += tp.y; pos.y -= tp.z; rot.y += tp.w
	elif toy and guns.cur == "sniper" and guns.shot_by == "sniper" and guns.st().mag > 0:   # (the crossbow turned a little to your left hand as it draws the string again after a shot and lays the next tack)
		var tc := XbowArt.cock_tip(guns.since_shot); rot.x += tc.x; rot.z += tc.y; pos.y += tc.z; pos.x += tc.w
	if guns.switch_t > 0.0: var c2 := sin(guns.switch_t / 0.36 * PI); pos.y -= c2 * 0.3; rot.x -= c2 * 0.6
	if throwing:   # stage 5's throws: the thing in your right hand drawn back past your ear and thrown, your hand opening as it goes (ThrowArt, 1.61.0)
		var tu := guns.throws.u(); var tw := ThrowArt.swing(guns.throws.kind, tu)
		pos = tw[0]; pos.x *= hip_scale; rot = tw[1]; ThrowArt.pose(throw_models[guns.throws.kind], guns.throws.kind, tu, hip_scale)
	elif ham:   # the hammer, from over your right shoulder down onto the turret's armour (RealmLook.hammer_pose: the dwarf's own stroke, in the other hand)
		var hq := RealmLook.hammer_pose(guns.melee_t, true); pos = hq[0]; pos.x *= hip_scale; rot = hq[1]; RaceArt.hammer_arm(hammer, Transform3D(Basis.from_euler(rot), pos))
	elif toy and guns.melee_on:   # stage 5's jab: the toy down out of sight, the 30 cm ruler cut across the view in your fist (RulerArt, 1.58.0)
		var ru := RulerArt.swing_t(guns.melee_t, guns.melee_landed, guns.melee_take, guns.melee_pitch, guns.melee_wall) / Weapons.MELEE_T; var sw := RulerArt.swing(ru)   # (held up a little against a wall, 1.79.0)
		pos = sw[0]; pos.x *= hip_scale; rot = sw[1]; RulerArt.pose(ruler, ru, hip_scale)
		RulerArt.set_flap(ruler, RulerArt.flap_at(guns.melee_t, guns.melee_landed, guns.melee_take, guns.melee_pitch, guns.melee_wall))   # (wobbling once its blow lands, in time with its sound: 1.60.0; bent against a wall first, 1.79.0)
	elif (toy or guns.ham) and guns.melee_cd > 0.0:   # ...and the toy (after the hammer, whatever you hold) brought back up as the swing's last 0.2 s run out
		var c3 := _smooth(0.0, 1.0, guns.melee_cd / 0.2); pos.y -= c3 * 0.3; rot.x -= c3 * 0.6
	elif toy and guns.throws.back > 0.0:   # ...as after a throw
		var c4 := _smooth(0.0, 1.0, guns.throws.back / Throws.AFTER); pos.y -= c4 * 0.3; rot.x -= c4 * 0.6
	elif guns.melee_on:  # the jab: the gun thrusts forward and turns on its side, then comes back
		var u := guns.melee_t / Weapons.MELEE_T; var k := u / 0.28 if u < 0.28 else maxf(0.0, 1.0 - (u - 0.28) / 0.72); var j := k * k * (3.0 - 2.0 * k)
		pos += Vector3(-j * 0.12, j * 0.03, -j * 0.3) * lerpf(0.55, 1.0, fp); rot += Vector3(j * 0.15, j * 0.9, j * 0.35)   # (from behind no farther than the arms reach)
	# the antidote: the gun goes down, the left forearm comes up across the view and the needle goes in
	if game.inject_on:
		var it := game.inject_t; var D := Game.INJECT_DUR
		var low := _smooth(0.0, 0.28, it) * (1.0 - _smooth(D - 0.3, D, it)); pos.y -= low * 0.34; rot.x -= low * 0.7
		var up := _smooth(0.05, 0.35, it) * (1.0 - _smooth(D - 0.28, D, it)); var dn := (1.0 - up) * 0.2
		var stab := _smooth(0.36, 0.48, it) * (1.0 - _smooth(0.92, 1.05, it)); var push := _smooth(0.5, 0.82, it)
		needle.visible = true; needle_arm.position = Vector3(-0.035, -0.17 - dn, -0.5); needle_arm.rotation = Vector3(0.55, 0.42, 0.2)
		needle_syr.position = Vector3(0.135 - stab * 0.03, -0.1 - dn - stab * 0.022, -0.47); needle_syr.rotation = Vector3(0.1, 0.35, -0.62)
		needle_juice.scale.x = maxf(0.04, 1.0 - push); needle_juice.position.x = 0.002 - push * 0.058
	else: needle.visible = false
	if inspect: pos = Vector3(0.02, -0.03, -0.62 - d[0] * 0.25); rot = Vector3(0.18, 1.15, 0.0)   # held out to look at
	var GM: Dictionary = gm_models.models.get(guns.cur, {})   # (none for the toy room's flamethrower: it is a toy only)
	if GM.get("tip") != null: gm_models.load_rocket(guns.cur, (1.0 - guns.reload_t / W.reload) if guns.reload_t > 0.0 else -1.0, guns.st().mag > 0)   # the rocket in its tube while one is loaded; the next one pushed in as you reload
	if not toy and not (GM.get("pump", []) as Array).is_empty(): gm_models.pump(guns.cur, pump_k(guns.since_shot))   # the pump gun's stroke after each shot
	if not toy and not (GM.get("bolt", []) as Array).is_empty(): gm_models.bolt(guns.cur, guns.since_shot)   # the bolt gun's cycle after each shot
	if not toy and GM.has("hand_mag"): gm_models.pistol(guns.cur, guns.since_shot, (1.0 - guns.reload_t / W.reload) if guns.reload_t > 0.0 else -1.0)   # the pistol's slide after each shot; its magazine changed and its slide racked as you reload
	if not toy and not (GM.get("cyl", []) as Array).is_empty():   # the revolving launcher's cylinder: a turn after each shot, open to be loaded
		gm_models.revolver(guns.cur, guns.since_shot, guns.st().mag, int(minf(float(guns.st().reserve), 99.0)), (1.0 - guns.reload_t / W.reload) if guns.reload_t > 0.0 else -1.0)
	if not toy and guns.shot_by != guns.cur and not GM.is_empty(): gm_models.seen_shots(guns.cur, guns.shots)   # (the shots another gun fired are not this one's to answer, 1.74.0)
	if not toy and GunModels.CASES.has(guns.cur): gm_models.cases(guns.cur, guns.shots, dt)   # the rifle's, the SMG's and the shotgun's empty cases (1.74.0)
	if not toy and GM.has("hand_drum"): GM["third"] = fp < 0.5
	if not toy and GM.has("hand_drum"):   # the machine gun: its carrier, its cases, its bipod's legs and its drum (changed as you reload), its jolt and climb as it fires
		var lm: Array = gm_models.lmg(guns.cur, guns.since_shot, guns.shots, (1.0 - guns.reload_t / W.reload) if guns.reload_t > 0.0 else -1.0, dt, a)
		pos += lm[0]; rot += lm[1]
	if game.rm != null: pos = Vector3.ZERO; rot = Vector3.ZERO; game.rm.look.hip = hip_scale   # (a realm battle: your people's weapon is posed by RealmLook)
	view.position = pos; view.rotation = rot
	if game.duel != null and not player.out: my_saber().step(dt, game.duel, hip_scale)   # (1-3: the light-saber alone, in your right hand, 1.107.0)
	elif saber != null and saber.root.visible: saber.hide()
	if not toy and GM.has("flash_art"): (GM.flash_art as MuzzleFlash).show_k(guns.flash_t / 0.045, guns.flash_t > 0.0 and (guns.ads < 0.5 or fp < 0.5) and shown)   # its own flash, shaped by its muzzle
	if not toy and GM.has("hand_drum") and shown and not ham: gm_models.lmg_smoke(guns.cur, gun_smoke, view.transform, float(guns.wstate.lmg.smoke_t) > 0.0, float(guns.wstate.lmg.heat), dt, a)   # its smoke
	var bottle: bool = toy and guns.cur == "rocket" and shown and not guns.melee_on   # stage 5's bottle launcher: the smoke off its fuse, its bottle and its muzzle
	if bottle: BottleArt.smoke(toy_models.rocket, guns.since_shot if guns.shot_by == "rocket" else 9.0, dt, gun_smoke, view.transform)
	var torch: bool = toy and guns.cur == "flame" and shown and not guns.melee_on   # stage 5's toy flamethrower: the smoke off its burner, its fire out of the burner's mouth
	if torch: TorchArt.smoke(toy_models.flame, guns.since_shot if guns.shot_by == "flame" else 9.0, dt, gun_smoke, view.transform)
	var cap: bool = toy and guns.cur == "smg" and shown and not guns.melee_on   # stage 5's cap gun: the smoke out of its muzzle and its gap, the burnt ring's trail
	if cap: CapArt.smoke(toy_models.smg, guns.since_shot if guns.shot_by == "smg" else 9.0, dt, gun_smoke, view.transform)
	var dgun: bool = toy and guns.cur == "pistol" and shown and not guns.melee_on   # stage 5's dart pistol (1.63.0): the puff out of its muzzle; the flight of the dart in it, for the one it shoots
	if dgun: DartGunArt.smoke(toy_models.pistol, guns.since_shot if guns.shot_by == "pistol" else 9.0, dt, gun_smoke, view.transform)
	if toy and guns.cur == "pistol" and toy_pose.has("col"): guns.dart_col = int(toy_pose.col)
	gun_smoke.step(dt)
	flash.visible = guns.flash_t > 0.0 and (guns.ads < 0.5 or fp < 0.5) and not art and not GM.has("flash_art"); flash.position = Vector3(0, 0, -d[0] - 0.05) if art else Vector3(0, GunModels.MUZZLE[guns.cur][1], GM.flash_z)
	var fe: float = float(W.get("flash", 3.0)) * flash_k * float(world.style.get("flash", 1.0))   # (each gun's own, as the browser game's: the pistol's 2.2 to the shotgun's 3.6, 1.74.0; 3.0 for all till then. Read off the gun in hand, the toy room's own flamethrower too: looked up in the eight's list it was an error each frame that stopped the posing here, so its fire went off from where the last gun's had and lit nothing, 1.76.1)
	flash_light.light_energy = ((fe * (GM.flash_art as MuzzleFlash).light() if GM.has("flash_art") else fe) if not art else 0.0) if guns.flash_t > 0.0 else flash_light.light_energy * exp(-dt * 30)
	if guns.flash_t > 0.0 and not art: flash_light.light_color = Color(1, 0.8, 0.5)   # (a gun's own flash: warm)
	var own_muz: bool = not art and (GM.has("flash_art") or (fp < 0.5 and not GM.is_empty())) and game.rm == null   # (the machine gun: its flash lights what is ahead of its muzzle, not the gun from your eye; its tracers start at its muzzle. From behind every gun's do)
	flash_light.position = view_lens.transform * (view.transform * Vector3(0, GunModels.MUZZLE[guns.cur][1], GM.flash_z - 0.12)) if own_muz else Vector3.ZERO
	guns.muzzle_at = cam.global_transform * (view_lens.transform * (view.transform * Vector3(0, GunModels.MUZZLE[guns.cur][1], GM.flash_z))) if own_muz else Vector3.INF
	if toy and guns.cur == "gl" and shown and not guns.melee_on: guns.muzzle_at = SlingArt.shot_from(cam.global_position, (toy_models.gl as Node3D).global_transform)   # (the slingshot's ball is seen to go off between its fork's heads)
	if bottle: guns.muzzle_at = BottleArt.shot_from(cam.global_position, (toy_models.rocket as Node3D).global_transform)   # (the bottle launcher's rocket out of its muzzle)
	if torch: guns.muzzle_at = TorchArt.shot_from(cam.global_position, (toy_models.flame as Node3D).global_transform)   # (the flamethrower's fire out of its burner)
	if cap: guns.muzzle_at = CapArt.shot_from(cam.global_position, (toy_models.smg as Node3D).global_transform)   # (the cap gun's shot out of its muzzle)
	if dgun: guns.muzzle_at = DartGunArt.shot_from(cam.global_position, (toy_models.pistol as Node3D).global_transform)   # (the dart pistol's dart out of its muzzle)
	if toy and guns.cur == "rifle" and shown and not guns.melee_on: guns.muzzle_at = NerfArt.shot_from(cam.global_position, (toy_models.rifle as Node3D).global_transform)   # (the blaster's dart out of its muzzle)
	if toy and guns.cur == "sniper" and shown and not guns.melee_on: guns.muzzle_at = XbowArt.shot_from(cam.global_position, (toy_models.sniper as Node3D).global_transform)   # (the crossbow's tack out through its ring sight)
	if toy and guns.cur == "lmg" and shown and not guns.melee_on: guns.muzzle_at = GatlingArt.shot_from(cam.global_position, (toy_models.lmg as Node3D).global_transform)   # (the gatling's band off its top barrel's tip)
	if toy and guns.cur == "shotgun" and shown and not guns.melee_on:   # (the water gun's jet out of its nozzle, and on it as it squirts)
		guns.muzzle_at = WaterArt.shot_from(cam.global_position, (toy_models.shotgun as Node3D).global_transform); guns.squirts.follow(guns.muzzle_at)
	var lz: bool = lzg and shown and not guns.melee_on   # 응애's laser pointer rifle: its bolt out of its muzzle, its smoke
	if lz: guns.muzzle_at = LaserArt.shot_from(cam.global_position, am.global_transform); LaserArt.smoke(am, guns.since_shot if guns.shot_by == "laser" else 9.0, dt, gun_smoke, view.transform)
	if fp < 0.5 and shown and guns.muzzle_at.is_finite():   # (from behind: out of the muzzle itself, as far as no wall stands before it)
		if am != null: guns.muzzle_at = am.global_transform * View3.exit_of(guns.cur, toy)
		guns.muzzle_at = v3.muzzle(guns.muzzle_at)
		if toy and guns.cur == "shotgun": guns.squirts.follow(guns.muzzle_at)
	fx.bolt_eye = vcam.global_transform.affine_inverse() * guns.muzzle_at if lz else Vector3.INF   # (its bolt's start kept at the muzzle as the kick lifts your view)
	# ...and its pointer's beam, always on (on as it reloads too, as the film's): out to whatever is where the crosshair is (a
	# toy soldier in the way, else a wall or the floor), its dot there; only the dot while you look through the scope
	var beam: bool = lzg and not guns.none and not player.out and not guns.melee_on and guns.switch_t <= 0.0 and state == "playing" and game.rm == null
	laser.visible = beam and shown; laser_body.visible = laser.visible; beam_dot.visible = beam
	if beam:
		var o := cam.global_position; var f := -cam.global_basis.z; var bt := 320.0 if not guns.lens.on else FarScope.REACH
		if Phys.raycast_static(o, f, bt): bt = Phys.rh_t
		var eh = enemies.raycast(o, f, bt) if enemies != null else null
		if eh != null: bt = eh.t
		var end := o + f * bt; beam_dot.position = end - f * 0.04; beam_dot.scale = Vector3.ONE / guns.glass()   # (its glow a metre across wherever it falls, as it has always been drawn; through the elf's scope no bigger on the screen for the zoom)
		if shown: _pointer(am.global_transform * LaserArt.BEAM_AT if fp < 0.5 else LaserArt.beam_from(o, am.global_transform), end)
	var lit: float = float(toy_pose.get("light", 0.0)) if bottle or torch or cap or lz else 0.0   # the flint's sparks, the fuse, the motor's fire, the flamethrower's, the cap's: an orange light where it is (the laser rifle's burst: green)
	# (its own colour as it dies away too, until a gun's flash: the laser rifle's light went orange as it faded, between its shots)
	if lit > 0.0: flash_light.light_color = TorchArt.LIGHT_COL if torch else CapArt.LIGHT_COL if cap else LaserArt.LIGHT_COL if lz else BottleArt.LIGHT_COL
	if lit > 0.0: flash_light.light_energy = lit; flash_light.position = view_lens.transform * (view.transform * (toy_pose.light_at as Vector3))
	var heat: Dictionary = guns.wstate.lmg  # the machine gun goes red as it heats
	var hk: float = (0.9 + 0.1 * sin(time * 18.0)) if heat.hot else pow(heat.heat, 1.6)
	if absf(hk - heat_k) > 0.004: heat_k = hk; gm_models.heat("lmg", hk)
	# the laser's red dot, out in the world where the crosshair falls
	var dot_on: bool = not toy and state == "playing" and not guns.none and Custom.setup(guns.cur).under == "laser" and guns.switch_t <= 0.0 and guns.reload_t <= 0.0
	if dot_on:
		var o2 := cam.global_position; var f2 := -cam.global_basis.z
		if Phys.raycast_static(o2, f2, 90.0 if not guns.lens.on else FarScope.REACH): var t2 := Phys.rh_t - 0.04; laser_dot.visible = true; laser_dot.position = o2 + f2 * t2; laser_dot.scale = Vector3.ONE * (0.35 + t2 * 0.035) / guns.glass()
		else: laser_dot.visible = false
	else: laser_dot.visible = false

## at one of 2-N's guns (1.107.0, GunPosts): what you carry is put away, and the gun there, out in the world and not in this
## view, is the one you see and shoot: its tracers start at its muzzle, its flash lights what is about it, its barrel smokes
var _post_shots := 0; var _post_puff := 0.0
func _pose_post(dt: float) -> void:
	var gp := guns.post; var p := gp.on; var W := guns.w(); var hot: bool = p.st.hot
	for id in gun_models: (gun_models[id] as Node3D).visible = false
	for nd: Node3D in [ruler, hammer.root, needle, flash, laser, laser_body, beam_dot, laser_dot]: nd.visible = false
	if carry_view != null: carry_view.visible = false
	fx.bolt_eye = Vector3.INF; _sway_step(dt); gp.pose(dt, v3.k < 0.5, v3.par_s)
	var at := gp.muzzle(); var ahead := -(p.rig.tip.global_basis.z).normalized(); guns.muzzle_at = at
	flash_light.position = cam.global_transform.affine_inverse() * (at + ahead * 0.14)
	flash_light.light_energy = float(W.flash) * flash_k * float(world.style.get("flash", 1.0)) if guns.flash_t > 0.0 else flash_light.light_energy * exp(-dt * 30)
	if guns.flash_t > 0.0: flash_light.light_color = Color(1, 0.8, 0.5)
	var L := gun_smoke._lens().affine_inverse(); var n := p.n - _post_shots; _post_shots = p.n; var see := 1.0 - guns.ads * 0.7
	if n > 0 and p.n % 2 == 0: gun_smoke.emit(L * at, L.basis * (ahead * randf_range(0.6, 1.5) + Vector3(randf_range(-0.2, 0.2), randf_range(0.10, 0.32), randf_range(-0.2, 0.2))), randf_range(0.9, 1.4), 0.10, randf_range(0.42, 0.62), 0.26 * see, "shot", 0.35)
	_post_puff -= dt
	if _post_puff <= 0.0 and (hot or (float(p.st.heat) > 0.35 and guns.since_shot > 0.12)):   # (off the barrel, all along it while it is too hot to fire)
		_post_puff = 0.05 if hot else 0.09
		gun_smoke.emit(L * (at - ahead * randf_range(0.02, 0.55 if hot else 0.10)), L.basis * Vector3(randf_range(-0.03, 0.03), randf_range(0.10, 0.22), randf_range(-0.03, 0.03)), randf_range(1.0, 1.7), 0.03, 0.17, (0.5 if hot else 0.30 * float(p.st.heat)) * see, "hot", 0.08)
	gun_smoke.step(dt)

# ---------------- the HUD ----------------
func _label(text: String, font: Font, size: int, color: Color) -> Label:
	var l := Label.new(); l.text = text; l.add_theme_font_override("font", font); l.add_theme_font_size_override("font_size", size); l.add_theme_color_override("font_color", color)
	return l

func _build_hud() -> void:
	var layer := CanvasLayer.new(); add_child(layer)
	var root := Control.new(); root.set_anchors_preset(Control.PRESET_FULL_RECT); root.mouse_filter = Control.MOUSE_FILTER_IGNORE; layer.add_child(root)
	hud = Control.new(); hud.set_anchors_preset(Control.PRESET_FULL_RECT); hud.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(hud); hud.draw.connect(_draw_hud)
	hudd = Hud.new(); hudd.m = self
	if Coop.offered(): root.add_child(CoopHud.new(self))   # (협동: the others, over the fight's own, 1.112.0)
	reward = Reward.new(); reward.m = self; add_child(reward)
	touch_ui = Control.new(); touch_ui.set_anchors_preset(Control.PRESET_FULL_RECT); touch_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE; touch_ui.visible = false; root.add_child(touch_ui); touch_ui.draw.connect(_draw_touch)
	# the browser game's FPS readout (#perf): bottom left on a dark plate with a green edge, four lines
	perf_box = PanelContainer.new(); var pst := StyleBoxFlat.new(); pst.bg_color = Color(8 / 255.0, 12 / 255.0, 22 / 255.0, 0.78)
	pst.border_color = Color(94 / 255.0, 214 / 255.0, 176 / 255.0, 0.35); pst.set_border_width_all(1); pst.set_corner_radius_all(2)
	pst.content_margin_left = 9; pst.content_margin_right = 9; pst.content_margin_top = 6; pst.content_margin_bottom = 6
	perf_box.add_theme_stylebox_override("panel", pst); perf_box.mouse_filter = Control.MOUSE_FILTER_IGNORE; perf_box.z_index = 50; perf_box.visible = false
	fps_label = _label("", f_mono, 11, Color("d7f5e8")); fps_label.add_theme_constant_override("line_spacing", 5); perf_box.add_child(fps_label); root.add_child(perf_box)

## how long the graphics card was at work on the last frame it has finished, in seconds: the picture, the moon's shadow picture
## and the occlusion's (1.105.0: World.govern goes by it; 0 where it cannot be told, and on the web)
func _timed() -> Array: return [picture.scene_vp, world.moon_shadow, world.ao]
func gpu_time() -> float:
	if OS.has_feature("web"): return 0.0
	var ms := 0.0
	for v: SubViewport in _timed():
		if v.render_target_update_mode != SubViewport.UPDATE_DISABLED: ms += RenderingServer.viewport_get_measured_render_time_gpu(v.get_viewport_rid())
	return ms / 1000.0

## what a level of the computer's quality ladder asks of the picture: its pixel ratio (never past the screen's) and whether
## the finishing pass runs (the moon's shadow picture, the occlusion and the enemies' shadow reach World and Enemies set)
func _on_level(L: Dictionary) -> void:
	if is_touch: return
	var u := world.gfx_under; var k: float = world.unders()[u]   # (below level 0: smaller still, unsmoothed)
	picture.share = level_share(float(L.pr), dpr, OS.has_feature("web")) * k
	if OS.has_feature("web"): picture.set_msaa(Viewport.MSAA_4X if u == 0 else Viewport.MSAA_DISABLED)
	else:   # (1.105.0: the computer's own game, World.GFX_PC; its pixels, counted before the steps below 낮음 take their share)
		var P: Dictionary = World.GFX_PC[world.gfx_level]; picture.most = float(P.px) * 1e6 * k * k; picture.set_quick(int(P.aa) == 0)
		picture.set_msaa({0: Viewport.MSAA_DISABLED, 2: Viewport.MSAA_2X, 4: Viewport.MSAA_4X}[int(P.aa)])
	grade.level_post = L.post; grade.visible = grade.allowed and grade.level_post and world.toy == null

## the graphics card's name as the browser game reads it (WEBGL_debug_renderer_info), and whether it is a software one
var gpu_name := ""
func _gpu_name() -> String:
	if OS.has_feature("web"):
		return str(JavaScriptBridge.eval("(function(){try{var c=document.createElement('canvas'),g=c.getContext('webgl2')||c.getContext('webgl'),e=g&&g.getExtension('WEBGL_debug_renderer_info');return String((e&&g.getParameter(e.UNMASKED_RENDERER_WEBGL))||(g&&g.getParameter(g.RENDERER))||'')}catch(x){return ''}})()"))
	return RenderingServer.get_video_adapter_name()
static func gpu_soft(name: String) -> bool:
	var re := RegEx.new(); re.compile("(?i)swiftshader|llvmpipe|softpipe|software|basic render"); return re.search(name) != null
## "ANGLE (NVIDIA, NVIDIA GeForce RTX 3060 Direct3D11 vs_5_0 ps_5_0, D3D11)" reads better as "NVIDIA GeForce RTX 3060"
static func gpu_short(name: String) -> String:
	var short := name; var re := RegEx.new(); re.compile("(?i)ANGLE \\(([^,]*),\\s*(.*?)(?:\\s+Direct3D|\\s+OpenGL|\\s+Vulkan|,|\\)$)")
	var m := re.search(name)
	if m: short = m.get_string(2)
	var hx := RegEx.new(); hx.compile("(?i)\\s*\\(0x[0-9a-f]+\\)"); short = hx.sub(short, "", true).strip_edges()
	return short if short != "" else "알 수 없음"

## the browser game's FPS readout (Perf), every half second: the frame rate and time (the worst too) and the frame's own
## work; the quality level, the picture's size and pixel ratio, bloom, occlusion, the shadow picture; draw calls and
## triangles; the graphics card (and a warning when it is drawn by the CPU)
var perf_box: PanelContainer
var _pf := {"frames": 0, "acc": 0.0, "cpu": 0.0, "worst": 0.0}
func _perf_frame(dt: float, cpu_ms: float) -> void:
	var on := bool(Store.settings.fps)
	if perf_box.visible != on: perf_box.visible = on
	if not on: return
	_pf.frames += 1; _pf.acc += dt; _pf.cpu += cpu_ms; _pf.worst = maxf(_pf.worst, dt)
	if _pf.acc < 0.5: return
	fps_label.text = perf_text(_pf.frames / _pf.acc, 1000.0 * _pf.acc / _pf.frames, _pf.worst * 1000.0, _pf.cpu / _pf.frames)
	_pf.frames = 0; _pf.acc = 0.0; _pf.cpu = 0.0; _pf.worst = 0.0
	var s := hud.size; var tall := s.y > s.x * 1.1
	perf_box.reset_size(); perf_box.position = Vector2(12, 70) if tall else Vector2(12, s.y - 12.0 - perf_box.size.y)
## the picture's size for a level's pixel ratio, as a share of the window. The web as the browser game: the ratio, at most the
## screen's own. The computer's game draws its top levels finer than the screen (1.5 and 2 times the pixels each way, made
## smaller on the way out: smoother edges and finer textures; Picture keeps that within 3840 pixels wide)
static func level_share(pr: float, ratio: float, on_web: bool) -> float:
	return minf(pr, ratio) / ratio if on_web else pr
## the level's name for the readout, and how far below level 0 (낮음 −1, 낮음 −2)
func level_name() -> String:
	return str(World.GFX_LEVELS[world.gfx_level].name) + (" −%d" % world.gfx_under if world.gfx_under > 0 else "")
func perf_text(fps: float, ms: float, worst_ms: float, cpu_ms: float) -> String:
	var rs := picture.render_size()
	return perf_format(fps, ms, worst_ms, cpu_ms, is_touch, level_name(), world.gfx_mode, rs.x, rs.y, dpr * picture.share,
		grade.visible, world.ao_layer.visible, world.moon_shadow.size.x, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)), gpu_name) + ("\n" + perf_pc(gpu_time() * 1000.0, Gfx.fplus, RenderingServer.get_current_rendering_driver_name(), world.gfx_pace if world.gfx_fixed() < 0 else 0.0) if Ui.can_full() else "")
## (1.105.0) a fifth line in the computer's own game: how long the graphics card itself was at work on a frame, and which way
## it is drawn (Renderer), by the names the settings have for them; before them, on 자동 and 프레임 우선, the rate they go by
## (aim, 1.110.0: for 프레임 우선 the monitor's)
static func perf_pc(gpu_ms: float, fine: bool, driver: String, aim := 0.0) -> String:
	return ("%dHz에 맞춤 · " % roundi(aim) if aim > 0.0 else "") + ("그래픽 카드가 일한 시간 %.1fms · " % gpu_ms if gpu_ms > 0.0 else "") + ("고화질" if fine else "가벼움") + " (" + {"vulkan": "Vulkan", "d3d12": "Direct3D 12"}.get(driver, "OpenGL") + ")"
## the four lines, word for word as the browser game's (but 직접 고름 for a level picked by hand: 고정 there, and here till 1.109.0)
static func perf_format(fps: float, ms: float, worst_ms: float, cpu_ms: float, phone: bool, level: String, mode: String, w: int, h: int, pr: float,
		bloom: bool, ao: bool, shadow: int, calls: int, tris: int, gpu: String) -> String:
	var t := "FPS %d · %.1fms (최악 %d) · CPU %.1fms\n" % [roundi(fps), ms, roundi(worst_ms), cpu_ms]
	t += ("휴대폰 설정" if phone else "그래픽 " + level + (" (직접 고름)" if World.GFX_FIXED.has(mode) else (" (프레임 우선)" if mode == "fast" else " (자동)")))
	t += " · 해상도 %d×%d (%.2f배)" % [w, h, pr] + (" · 블룸" if bloom else "") + (" · AO" if ao else "") + " · 그림자 %d\n" % shadow
	t += "드로우콜 %d · 삼각형 %dk\n" % [calls, roundi(tris / 1000.0)]
	return t + "GPU " + gpu_short(gpu) + (" · 그래픽 가속 꺼짐: CPU로 그리는 중" if gpu_soft(gpu) else "")

func _draw_hud() -> void:
	hudd.draw(hud)
	if reward.on(): reward.draw(hud)   # a boss's chest's new gun: its card over everything of the fight's screen

## what the keys would do now, for the hint under the crosshair: mend your turret, get on, change over, get off
func key_hint() -> String:
	if world.airbase != null and world.airbase.raid != null:   # (최종장1, 1.110.0: the gun you stand by, bought or not, and a man for it; in the seat, down from it while its belt is changed)
		var q: Flak = world.airbase.raid.seat; var a := q.act() if not q.on or q.reload_t > 0.0 else ""; var h := q.hire_act()
		return ("탄띠 %d초 · " % ceili(q.reload_t) if q.on and q.reload_t > 0.0 else "") + (press_by("ride") + " " + a if a != "" else "") + (" · " if a != "" and h != "" else "") + (press_by("pal") + " " + h if h != "" else "")
	if world.field != null and world.field.fight != null:   # (최종장2, 1.110.0: a charge to clear, the flag, a crate of ammunition)
		var what := world.field.fight.act(); return press_by("ride") + " " + what if what != "" else ""
	if enemies.turret != null and enemies.turret.within() and enemies.turret.health() < 0.999: return press_by("melee") + " 망치질 · 포탑 체력 +%d%%" % roundi(float(Races.HAMMER.mend) * 100.0)
	if world.rampart != null and world.rampart.more: return _post_hint()
	if int(guns.st().mag) <= 0 or not world.style.get("ride", false): return ""
	var an := enemies.animals; var act := _ride_act()
	if act == "": return ""
	return press_by("ride") + " " + act + ((" · " + press_by("off") + " 내리기") if (an.m != null and act != "내리기") else "")

## 2-N (1.107.0): what E, the pad's up or the pill would do about a gun that stays where it is: take hold of the one you stand
## by, or let go; and between two waves, how to call the next one at once
func _post_act() -> String:
	if world.rampart == null or world.rampart.posts == null: return ""
	var gp := world.rampart.posts
	if gp.on != null: return "기관총 놓기" if not gp.on.prone() else "일어나기"
	var p := gp.near()
	return "" if p == null else ("엎드려서 기관총 잡기" if p.prone() else "%s 잡기" % str(Weapons.EXTRA[p.id].name))
func _wave_act() -> String:
	var h: Endless = world.rampart.horde as Endless if world.rampart != null and world.rampart.more else null
	return "%s 시작" % ("첫 웨이브" if h.n == 0 else "다음 웨이브") if h != null and h.can_call() else ""
func _post_hint() -> String:
	var act := _post_act(); var gp := world.rampart.posts; var on := gp.on != null
	if act != "" and (not on or gp.t < 4.0 or not gp.on.ready() or gp.on.st.hot): return press_by("ride") + " " + act + ((" · 남은 총알이 없습니다") if on and not gp.on.ready() else "")
	var w := _wave_act()
	return press_by("wave") + " " + w if w != "" and not on and guns.since_shot > 2.0 else ""
func _post_press() -> bool: return world.rampart != null and world.rampart.posts != null and world.rampart.posts.press()
func _wave_press() -> void:
	if _wave_act() != "": (world.rampart.horde as Endless).call_now()

func banner(title: String, sub: String, sec: float, quits := false) -> void: hudd.banner(title, sub, sec, quits)
func hint(text: String, sec: float) -> void: hudd.hint(text, sec)
func feed(text: String, pay := 0, red := false) -> void:
	if look_mode == "touch" and pay > 0: return   # on a phone the kill lines are left out: the bag at the top still counts up
	hudd.say_feed(text, pay, red)

## what E (or the button) would do now: get on, change over, or get off
func _ride_act() -> String:
	if world.airbase != null: return world.airbase.raid.seat.act() if world.airbase.raid != null and not world.airbase.raid.seat.on else ""   # (최종장1: its guns, 1.110.0)
	if world.field != null: return world.field.fight.act() if world.field.fight != null else ""   # (최종장2, 1.110.0)
	var an := enemies.animals; var tg := an.target if (an.target != null and an.target.alive) else null
	if tg != null: var nm: String = Animals.SEAT[tg.type].name; return nm + (Animals.euro(nm) + " 옮겨 타기" if an.m != null else " 타기")
	return "내리기" if an.m != null else ""

## what E (G, a pad's Y, the pill) does: on and off an animal, or at 최종장1 into a gun's seat, out of it, or a gun bought (1.110.0)
func _ride() -> void:
	if world.airbase != null: world.airbase.raid.seat.press()
	elif world.field != null: world.field.fight.press()   # (최종장2: what your hands can do there, 1.110.0)
	else: enemies.animals.ride_toggle()

## the touch layout of the browser game: the D-pad at the left middle, the pause button top left, the map top right
## (in the toy room the map button is the little paper map itself, a little bigger: ToyHud.touch_map)
func _touch_rects() -> Dictionary:
	var r := touch_rects_for(hud.size, safe_in, Store.is_toy(game.stage))
	if world.airbase != null: r.map = Rect2(-999, -999, 0, 0)   # (최종장1: no map: its radar is up there; at the gun no arrows either, 1.110.0)
	if player.seat != null: r.pad = Rect2(-999, hud.size.y / 2.0, 0, 0)
	return r
static func touch_rects_for(s: Vector2, ins: Array, toy := false) -> Dictionary:
	return {"pad": Rect2(10 + ins[0], s.y / 2.0 - 78.0, 156, 156), "pause": Rect2(14 + ins[0], 14 + ins[1], 46, 46), "map": ToyHud.touch_map(s, ins) if toy else Rect2(s.x - 14.0 - 46.0 - ins[2], 14 + ins[1], 46, 46)}

## the phone app's safe area (a camera hole in the screen, which Android lets the game draw round): how far in from the left,
## top, right and bottom the touch controls keep, in the UI's units. Nothing anywhere else (a phone's browser keeps the page
## out of it itself)
var safe_in := [0.0, 0.0, 0.0, 0.0]
static func insets_of(safe: Rect2, win: Vector2, scale: float) -> Array:
	var k := 1.0 / maxf(0.01, scale)
	return [maxf(0.0, safe.position.x * k), maxf(0.0, safe.position.y * k), maxf(0.0, (win.x - safe.end.x) * k), maxf(0.0, (win.y - safe.end.y) * k)]

## down in the siege, waiting with the card of how you fell (RealmHud.recap_on) in place of the controls
func down_card() -> bool: return game.rm != null and game.rm.me != null and hudd.realm.recap_on(game.rm, game.rm.me)

## whether the arrows are yours: not in 6-A while you are down for good and look on with an ally (nowhere for you to walk, 1.101.0)
## (nor at one of 2-N's guns, 1.107.0)
func on_foot() -> bool: return guns.post == null and player.seat == null and (game.rm == null or game.rm.watched == null)

## the round buttons on the right: [centre, radius, label] (a little smaller and closer on a very short screen)
func _touch_buttons() -> Dictionary:
	if zooming():   # (the elf's scope at the eye: its ＋ and － beside the arrows, 1.101.0)
		var z := _touch_buttons_all(); z.merge(zoom_buttons_for(hud.size, safe_in)); return z
	return _touch_buttons_all()
## whether you look, or are about to look, through the elf's scope (1.101.0, FarScope): the wheel, ＋ and －, a pad's shoulders
## and the two touch buttons turn its zoom then, not your guns
func zooming() -> bool: return game.rm == null and guns.far() and (guns.ads_held or guns.ads > 0.3)
static func zoom_buttons_for(s: Vector2, ins: Array) -> Dictionary:   # (one over the other; farther apart where the lens's ring would come under them: a camera hole on the left, a tablet)
	var x: float = 10.0 + ins[0] + 156.0 + 8.0 + 24.0; var r := minf(s.x, s.y) * 0.42 + 28.0; var dx := s.x / 2.0 - x
	var off := clampf(sqrt(maxf(0.0, r * r - dx * dx)), 33.0, 74.0)
	return {"zin": [Vector2(x, s.y / 2.0 - off), 24.0, "+"], "zout": [Vector2(x, s.y / 2.0 + off), 24.0, "-"]}
func _touch_buttons_all() -> Dictionary:
	if game.duel != null: return DuelHud.buttons(hud.size, safe_in)   # (1-3: the cut, the guard and the step, 1.107.0)
	if player.seat != null: return FinalHud.buttons(hud.size, safe_in)   # (최종장1, 1.110.0)
	if world.barracks != null: return home_buttons_for(hud.size, safe_in)   # (8-2, 1.117.0: no gun in your hands there)
	var tw: HeroTower = enemies.turret if game.rm == null else null
	var b := touch_buttons_for(hud.size, safe_in, player.jet_on or (player.wings and not player.grounded), game.rm != null, game.rm != null and game.rm.mode.looks_on() and game.rm.mode.watching(), guns.throws.on, tw != null, my_skills())
	if world.airbase != null: b.merge(FinalHud.walk_buttons(hud.size, safe_in))   # (최종장1 on your feet: the Singung's two beside your own gun's, 1.110.0)
	if player.may_duck: b["duck"] = duck_button(hud.size, safe_in)   # (최종장2, 1.110.0)
	if tw != null and tw.within(): b.melee[2] = "망치"   # (before your own giant turret the jab is the rune hammer, 1.102.0)
	if guns.throws.on:   # (stage 5's things to throw: how many of each you have)
		for k: String in Throws.KINDS: b[k][2] = "%s %d" % [Throws.NAME[k], int(guns.throws.left[k])]
	if game.rm != null and game.rm.me != null and b.has("skill"):   # (a realm battle: what is not ready shows its seconds)
		var q: Array = hudd.realm.chips(game.rm, game.rm.me)
		if game.rm.me.race == "dwarf": b.melee[2] = "망치"   # (his is a rune hammer, 1.102.0)
		for it: Array in [["skill", 1, "이동기"], ["bomb", 2, "폭탄"], ["swap", 4, "튕기기"], ["ult", 5, "비기"]]:
			if float(q[it[1]][2]) < 1.0 or it[0] == "ult": b[it[0]][2] = str(it[2]) + " " + str(q[it[1]][3]).get_slice(" · ", 0)   # (how far it reaches: under the crosshair)
	return b
## the skills that are yours to press in this fight (Hud.SKILL's keys: one people's, Law)
func my_skills() -> Array: return Hud.SKILL.keys().filter(func(k: String) -> bool: return enemies.get(k) != null)
## 숙이기 (최종장2, 1.110.0): at the top of the next column, where a giant turret's button would be; lit while you are down
static func duck_button(s: Vector2, ins: Array) -> Array:
	var r := 25.0 if s.y <= 340.0 else 27.0; var at := Vector2(180, 160) if s.y <= 340.0 else Vector2(198, 170)
	return [Vector2(s.x - at.x - float(ins[2]) - r, s.y - at.y - float(ins[3]) - r), r, "숙이기"]
## 8-2's two (1.117.0): the big one speaks to whoever is by you, the other jumps, where a fight has its trigger and its jump
static func home_buttons_for(s: Vector2, ins: Array) -> Dictionary:
	var b := touch_buttons_for(s, ins, false); return {"talk": [b.fire[0], b.fire[1], "말 걸기"], "jump": b.jump}
static func touch_buttons_for(s: Vector2, ins: Array, jet: bool, realm := false, party := false, throws := false, turret := false, skills := []) -> Dictionary:
	var short := s.y <= 340.0
	var at := func(right: float, bottom: float, d: float) -> Vector2: return Vector2(s.x - right - ins[2] - d / 2.0, s.y - bottom - ins[3] - d / 2.0)
	var b := {}
	if short:
		b = {"fire": [at.call(26, 104, 78), 39.0, "사격"], "ads": [at.call(116, 152, 50), 25.0, "조준"], "jump": [at.call(116, 90, 50), 25.0, "점프"], "melee": [at.call(116, 28, 50), 25.0, "근접"],
			"reload": [at.call(50, 196, 50), 25.0, "장전"], "swap": [at.call(112, 214, 50), 25.0, "교체"]}
	else:
		b = {"fire": [at.call(28, 120, 84), 42.0, "사격"], "ads": [at.call(128, 170, 54), 27.0, "조준"], "jump": [at.call(128, 100, 54), 27.0, "점프"], "melee": [at.call(128, 30, 54), 27.0, "근접"],
			"reload": [at.call(52, 220, 54), 27.0, "장전"], "swap": [at.call(116, 240, 54), 27.0, "교체"]}
	if jet: b["down"] = [at.call(262 if throws else 200, 96, 60), 30.0, "내려가기"]   # (stage 5: left of the column of things to throw, 1.61.0)
	if realm:   # a realm battle: the same six, named for what they do there, and three more beside them
		b.fire[2] = "공격"; b.ads[2] = "특수"; b.melee[2] = "단검"; b.swap[2] = "튕기기"
		if short: b.merge({"skill": [at.call(180, 28, 50), 25.0, "이동기"], "bomb": [at.call(180, 90, 50), 25.0, "폭탄"], "ult": [at.call(180, 152, 50), 25.0, "비기"]})
		else: b.merge({"skill": [at.call(198, 30, 54), 27.0, "이동기"], "bomb": [at.call(198, 100, 54), 27.0, "폭탄"], "ult": [at.call(198, 170, 54), 27.0, "비기"]})
		if party: return {"watch": [b.fire[0], b.fire[1], "관전"]}   # (6-A, you down for good, 1.101.0: nothing left to press but on to the next one of the party, to look on from)
	if throws:   # stage 5's things to throw (1.61.0): a column of their own beside the six, where a realm battle has its three
		if short: b.merge({"snap": [at.call(180, 152, 50), 25.0, "콩알탄"], "soda": [at.call(180, 90, 50), 25.0, "캔폭탄"], "chalk": [at.call(180, 28, 50), 25.0, "지우개"]})
		else: b.merge({"snap": [at.call(198, 170, 54), 27.0, "콩알탄"], "soda": [at.call(198, 100, 54), 27.0, "캔폭탄"], "chalk": [at.call(198, 30, 54), 27.0, "지우개"]})
	if turret:   # 거대 룬 포탑, once yours (1.102.0, HeroTower): at the top of the next column, where stage 6 has the ultimate; clear of the jetpack's way down under it
		b["turret"] = [at.call(244 if throws else 180, 160, 50), 25.0, "포탑"] if short else [at.call(268 if throws else 198, 170, 54), 27.0, "포탑"]
	for k: String in skills:   # 바람걸음 or 악마의 속삭임, once yours (1.107.0, WindWalk, Whisper): at the foot of that same column, the way down (the jetpack's, the wings') between the two; 전쟁의 포효 (WarCry) or the wings' switch (Wings): at the top of the column beside the guns' button, over stage 5's snaps
		if k in ["cry", "wings"]: b[k] = [at.call(180, 222, 50), 25.0, Hud.SKILL[k][2]] if short else [at.call(198, 240, 54), 27.0, Hud.SKILL[k][2]]
		else: b[k] = [at.call(244 if throws else 180, 28, 50), 25.0, Hud.SKILL[k][2]] if short else [at.call(268 if throws else 198, 30, 54), 27.0, Hud.SKILL[k][2]]
	return b

static func pill_for(s: Vector2, ins: Array, w: float, bottom: float, h: float, tall_y: float) -> Rect2:
	return Rect2(16.0 + ins[0], tall_y, w, h) if s.y > s.x * 1.1 else Rect2((s.x + ins[0] - ins[2]) / 2.0 - w / 2.0, s.y - bottom - ins[3] - h, w, h)
## the antidote's: where it is, or was while the needle is in (held: as if there were one still; the HUD puts the seconds left beside it, 1.107.0)
func anti_pill(held := false) -> Rect2: return anti_pill_for(hud.size, safe_in, f_bold.get_string_size(_anti_word(held), HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x)
static func anti_pill_for(s: Vector2, ins: Array, word_w: float) -> Rect2: return pill_for(s, ins, word_w + 48.0, 150.0, 54.0, s.y / 2.0 + 102.0)
func _anti_word(held := false) -> String: return "해독약 사용 (%d)" % game.antidotes if game.antidotes > 0 or held else "해독약 없음"

## the pill buttons low in the middle: the antidote (while infected or poisoned), getting on or the hall's key, getting off.
## On a tall screen the round buttons fill the bottom right, so the pills go down the left under the arrows instead
## (the browser game puts a control deck there). all: every pill with its longest words, to check the layout
func _touch_pills(all := false) -> Dictionary:
	var s := hud.size; var p := {}; var row := s.y / 2.0 + 78.0 + 24.0
	var pill := func(text: String, bottom: float, h: float, pad: float, fs: int, tall_y: float) -> Rect2:
		return pill_for(s, safe_in, f_bold.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + pad * 2.0, bottom, h, tall_y)
	if all or ((game.infected or game.poison_t > 0.0) and not game.inject_on): p["anti"] = [anti_pill(all), _anti_word(all)]
	var act := "코끼리로 옮겨 타기" if all else _ride_act()   # (all: every pill at once, the longest of its words)
	if act != "": p["car"] = [pill.call(act, 16, 50, 26, 15, row + 116.0), act]
	var pa := _post_act(); var wa := _wave_act()   # (2-N: its guns, and the next wave called)
	if pa != "" and not all: p["post"] = [pill.call(pa, 16, 50, 26, 15, row + 116.0), pa]
	if wa != "" and not all: p["wave"] = [pill.call(wa, 78, 44, 22, 14, row + 58.0), wa]
	if world.airbase != null and world.airbase.raid != null:   # (최종장1: a man for the gun you stand by, over the other; lower and closer on the lowest screens, to leave the crosshair free, 1.110.0)
		var low := s.y <= 340.0; if act != "" and low: p["car"] = [pill.call(act, 10, 46, 26, 15, row + 116.0), act]
		var hire := world.airbase.raid.seat.hire_act(); if hire != "": p["hire"] = [pill.call(hire, 60 if low else 76, 44, 18, 13, row + 60.0), hire]
	if all or (enemies.animals.m != null and enemies.animals.target != null): p["off"] = [pill.call("내리기", 76, 40, 18, 13, row + 64.0), "내리기"]
	if game.tm != null and game.tm.key == "freeze" and not all:   # bedtime: the soda cans left
		var ct := "탄산 캔 %d" % game.tm.mode.cans; p["can"] = [pill.call(ct, 16, 46, 22, 15, row + 116.0), ct]
	if game.rm != null and game.rm.mode.altar_ok() and not all: p["altar"] = [pill.call("룬 제단", 16, 46, 22, 15, row + 116.0), "룬 제단"]   # (a realm battle's preparation)
	if game.has_flask() and not all:   # stage 6: the alchemist's bomb (the seconds left while it is not ready)
		var ft := "연금술 폭탄" if game.flask_cd <= 0.0 else "연금술 폭탄 %d초" % ceili(game.flask_cd); p["flask"] = [pill.call(ft, 16, 46, 22, 15, row + 116.0), ft]
	return p

func _sbox(bg: Color, line: Color, r: int, bw := 1.5) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new(); sb.bg_color = bg; sb.border_color = line; sb.set_border_width_all(int(ceilf(bw))); sb.set_corner_radius_all(r); return sb

func _draw_touch() -> void:
	var r := _touch_rects(); var p: Rect2 = r.pad; var o := p.position; var key_line := Color(236 / 255.0, 230 / 255.0, 216 / 255.0, 0.32); var arrow := Color(236 / 255.0, 230 / 255.0, 216 / 255.0, 0.88)
	if not down_card():   # (down in the siege with the card of how you fell: the controls only the living use step aside till you are back, as they go when you fall elsewhere)
		# the D-pad: four keys round a hub; a pressed arrow lights up, and ▲ turns solid while running
		if on_foot(): touch_ui.draw_style_box(_sbox(Color(13 / 255.0, 18 / 255.0, 32 / 255.0, 0.28), Color(236 / 255.0, 230 / 255.0, 216 / 255.0, 0.14), 8, 1.0), Rect2(o + Vector2(52, 52), Vector2(52, 52)))
		for k in ([["up", Vector2(52, 0), Vector2(0, -1)], ["down", Vector2(52, 104), Vector2(0, 1)], ["left", Vector2(0, 52), Vector2(-1, 0)], ["right", Vector2(104, 52), Vector2(1, 0)]] if on_foot() else []):
			var d: Vector2 = k[2]; var on := (d.x != 0 and signf(joy.x) == d.x) or (d.y != 0 and signf(joy.y) == d.y)
			var bg := SODIUM if (k[0] == "up" and pad_sprint) else (Color(SODIUM, 0.5) if on else Color(13 / 255.0, 18 / 255.0, 32 / 255.0, 0.42))
			var kr := Rect2(o + k[1], Vector2(52, 52)); touch_ui.draw_style_box(_sbox(bg, SODIUM if on else key_line, 10), kr)
			var c := kr.get_center(); var n := Vector2(-d.y, d.x) * 11.0
			touch_ui.draw_colored_polygon(PackedVector2Array([c + d * 9.0, c - d * 6.0 + n, c - d * 6.0 - n]), arrow)
		if pad_sprint: touch_ui.draw_string(f_bold, o + Vector2(52, -9), "달리기", HORIZONTAL_ALIGNMENT_CENTER, 52, 11, SODIUM)
		var tb := _touch_buttons(); var gun_face := game.rm == null and not Store.is_toy(game.stage)   # (the gun's rounds and name on its buttons; the toy room and a realm battle show theirs on their own screens)
		for k in tb:
			var b: Array = tb[k]; var held: bool = btn_down.has(k) or time - float(btn_tap.get(k, -9.0)) < TAP_SHOW
			var on: bool = (k == "fire" and guns.trigger) or (k == "ads" and guns.ads_held) or (k == "duck" and player.duck) or held
			var rad: float = b[1] * ((0.89 if k == "fire" else 0.93) if held else 1.0)   # (pressed: a little smaller, lit)
			touch_ui.draw_circle(b[0], rad, Color(SODIUM, 0.45) if on else Color(NIGHT, 0.6))
			touch_ui.draw_arc(b[0], rad, 0, TAU, 40, SODIUM if on else Color(INK, 0.35), 1.5)
			if game.duel != null: hudd.duel.face(touch_ui, k, b[0], rad, b[2], _tlabel)
			elif player.seat != null or k == "crew": hudd.final.face(self, k, b[0], rad, b[2])
			elif gun_face and k == "fire": _fire_face(b[0], rad, b[2])
			elif gun_face and k == "reload": _reload_face(b[0], rad, b[2])
			elif gun_face and k == "swap": _two_line(b[0], rad, Custom.weapon(guns.pending if guns.pending != null else guns.cur).short, b[2])   # (the gun in your hands over its name)
			elif k == "turret": _turret_face(b[0], rad, b[2])
			elif Hud.SKILL.has(k): _skill_face(k, b[0], rad, b[2])
			elif k == "zin" or k == "zout":   # (the elf's scope: ＋ and －, drawn)
				for w: Array in [[6.0, Color(NIGHT, 0.85)], [3.0, INK]]:
					touch_ui.draw_line(b[0] - Vector2(9, 0), b[0] + Vector2(9, 0), w[1], w[0])
					if k == "zin": touch_ui.draw_line(b[0] - Vector2(0, 9), b[0] + Vector2(0, 9), w[1], w[0])
			else: _tlabel(b[0] + Vector2(-b[1], 4), b[2], b[1] * 2.0, 12 if k == "fire" else 11)
		var pills := _touch_pills()
		for k in pills:
			var q: Array = pills[k]; var pr: Rect2 = q[0]
			var bg := Color(242 / 255.0, 163 / 255.0, 58 / 255.0, 0.9) if k == "car" or k == "post" else (Color(94 / 255.0, 214 / 255.0, 176 / 255.0, 0.4) if k == "anti" else Color(13 / 255.0, 18 / 255.0, 32 / 255.0, 0.55))
			var ln := SODIUM if k == "car" or k == "post" else (VITAL if k == "anti" else Color(236 / 255.0, 230 / 255.0, 216 / 255.0, 0.35))
			touch_ui.draw_style_box(_sbox(bg, ln, int(pr.size.y / 2.0)), pr)
			touch_ui.draw_string(f_bold, Vector2(pr.position.x, pr.get_center().y + 5), q[1], HORIZONTAL_ALIGNMENT_CENTER, pr.size.x, 13 if k == "off" or k == "hire" else 15, NIGHT if k == "car" or k == "post" else INK)
	var q2: Rect2 = r.pause; touch_ui.draw_style_box(_sbox(Color(NIGHT, 0.6), Color(INK, 0.35), 6), q2)
	_tlabel(Vector2(q2.position.x, q2.get_center().y + 5), "II", q2.size.x, 14)
	if Store.is_toy(game.stage) or world.airbase != null: return   # (the toy room's paper map is the map button: ToyHud draws it)
	var mq: Rect2 = r.map; touch_ui.draw_style_box(_sbox(Color(NIGHT, 0.6), Color(INK, 0.35), 6), mq)
	_tlabel(Vector2(mq.position.x, mq.get_center().y + 5), "지도", mq.size.x, 12, INK, f_bold)

const TAP_SHOW := 0.12   # a quick tap on a round button still shows pressed for this long
var btn_down := {}   # the round buttons under a finger now: key -> the finger (drawn pressed, 1.65.0)
var btn_tap := {}    # ...and when each was last pressed
## words on a touch control, with a dark edge so that they read over a bright sky or a fire as well as over the night
func _tlabel(at: Vector2, text: String, w: float, fs: int, col := INK, font: Font = null) -> void:
	var f: Font = font if font != null else f_mono
	while fs > 8 and f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > w - 6.0: fs -= 1   # (a long word on a small button: smaller, not past its edge)
	touch_ui.draw_string_outline(f, at, text, HORIZONTAL_ALIGNMENT_CENTER, w, fs, 4, Color(NIGHT, 0.85))
	touch_ui.draw_string(f, at, text, HORIZONTAL_ALIGNMENT_CENTER, w, fs, col)
## a round button's two lines: what it holds now over its name
func _two_line(c: Vector2, r: float, top: String, name: String, top_col := INK, top_fs := 13) -> void:
	_tlabel(c + Vector2(-r, 1), top, r * 2.0, top_fs, top_col, f_bold); _tlabel(c + Vector2(-r, 15), name, r * 2.0, 10)
## the fire button's face (1.65.0, where the rounds were at the bottom right): the magazine as a ring of cells round its edge (one
## arc for a long one), the rounds left in the middle and its name under them; red when it is nearly empty, as the rounds were
func _fire_face(c: Vector2, r: float, name: String) -> void:
	var W: Dictionary = guns.w(); var st: Dictionary = guns.st(); var cap := int(W.get("mag", 0)); var n := int(st.mag)
	var low := cap > 0 and n <= ceili(cap * 0.25); var full := Color(Hud.ALARM, 0.95) if low else Color(INK, 0.88); var rr := r - 6.0
	if cap > 0 and cap <= 24:   # a cell for each round, 7 degrees apart
		var slot := TAU / cap; var gap := minf(deg_to_rad(7.0), slot * 0.4)
		for i in cap:
			var a0 := -PI / 2.0 + i * slot + gap / 2.0; touch_ui.draw_arc(c, rr, a0, a0 + slot - gap, 6, full if i < n else Color(INK, 0.2), 4.0)
	elif cap > 0:
		touch_ui.draw_arc(c, rr, 0, TAU, 48, Color(INK, 0.2), 4.0)
		if n > 0: touch_ui.draw_arc(c, rr, -PI / 2.0, -PI / 2.0 + TAU * float(n) / cap, 48, full, 4.0)
	_tlabel(c + Vector2(-r, 7), str(n), r * 2.0, 22, Hud.ALARM if low else INK); _tlabel(c + Vector2(-r, 22), name, r * 2.0, 11)
## the giant turret's button (1.102.0, HeroTower): its gauge as an arc round its edge and in per cent over its name; full, an
## amber ring asks for it; while it stands, the seconds it has left
func _turret_face(c: Vector2, r: float, name: String) -> void:
	var tw: HeroTower = enemies.turret
	if tw == null: return
	var full := tw.ready(); touch_ui.draw_arc(c, r - 3.0, -PI / 2.0, -PI / 2.0 + TAU * clampf(tw.share(), 0.0, 1.0), 40, SODIUM if full else (Hud.WARD if tw.up() else Color(INK, 0.75)), 3.0)
	if full: touch_ui.draw_arc(c, r + 2.5, 0, TAU, 40, Color(SODIUM, 0.6 + 0.3 * sin(time * 6.0)), 2.0)
	_two_line(c, r, "준비" if full else ("%d초" % ceili(tw.left) if tw.up() else "%d%%" % tw.pct()), name, SODIUM if full else INK, 13)
## 바람걸음's and 전쟁의 포효's buttons (1.107.0, WindWalk, WarCry), as the turret's: ready, an amber ring asks for it; while it is on
## the seconds it has left, its arc running down in its own colour; then how long till it is there again (the cry: used up)
func _skill_face(k: String, c: Vector2, r: float, name: String) -> void:
	var w = enemies.get(k)
	if w == null: return
	var full: bool = w.ready() and k != "wings"; var u: float = w.share()   # (the wings' switch asks for nothing)
	if u > 0.0: touch_ui.draw_arc(c, r - 3.0, -PI / 2.0, -PI / 2.0 + TAU * clampf(u, 0.0, 1.0), 40, SODIUM if full else (Hud.SKILL[k][1] if w.on else Color(INK, 0.75)), 3.0)
	if full: touch_ui.draw_arc(c, r + 2.5, 0, TAU, 40, Color(SODIUM, 0.6 + 0.3 * sin(time * 6.0)), 2.0)
	_two_line(c, r, w.says(), name, SODIUM if full else INK, 13)
## the reload button's face: the rounds in reserve over its name; reloading, an arc goes round as
## the reload does; the magazine nearly empty with rounds to put in, an amber ring asks for it
func _reload_face(c: Vector2, r: float, name: String) -> void:
	var W: Dictionary = guns.w(); var st: Dictionary = guns.st(); var cap := int(W.get("mag", 0)); var res := float(st.reserve)
	if guns.reload_t > 0.0 and float(W.get("reload", 0.0)) > 0.0:
		touch_ui.draw_arc(c, r - 3.0, -PI / 2.0, -PI / 2.0 + TAU * clampf(1.0 - guns.reload_t / float(W.reload), 0.0, 1.0), 40, SODIUM, 3.0)
	elif cap > 0 and int(st.mag) <= ceili(cap * 0.25) and res > 0.0:
		touch_ui.draw_arc(c, r + 2.5, 0, TAU, 40, Color(SODIUM, 0.6 + 0.3 * sin(time * 6.0)), 2.0)
	_two_line(c, r, "∞" if res == INF else str(int(res)), name, STEEL, 14)

# ---------------- states ----------------
func _set_state(s: String) -> void:
	state = s
	if s != "playing" and world != null and world.airbase != null: world.airbase.hush()   # (최종장1: the gun, the wind, 1.110.0)
	if s != "playing" and world != null and world.field != null: world.field.hush()
	if s != "playing": _pad_let_go(); LivingFx.hush()   # (out of the fight: nothing the pad held stays held, 1.71.0; the living room's humming toys quiet, 1.90.0)
	hud.visible = s == "playing" or s == "down" or s == "ask" or s == "watch"; touch_ui.visible = s == "playing" and look_mode == "touch"; war_ui_show(s)   # (fallen: the screen as it was, the touch controls gone, as there. The continue's count: the HUD stepped back, the count alone over the dimmed world, and slid in again with a coin, 1.80.0)
	if s != "playing" and s != "watch" and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	joy = Vector2.ZERO; joy_id = -1; look_id = -1; fire_id = -1; pad_sprint = false
	set_meta("jump_id", -1); set_meta("down_id", -1); set_meta("alt_id", -1); btn_down.clear()   # (the jump and down buttons let go too: a finger lifted meanwhile never reaches them)
	if player: player.in_up = false; player.in_down = false
	if guns: guns.trigger = false; guns.ads_held = false
	ads_on = false; run_on = false; _trig_let = false   # (the switches' aim and sprint too, 1.74.0)
	if guns: guns._edge_t = 0.0   # (and a press waiting for the gun)
	if guns and guns.lens.on and s != "playing" and s != "paused": guns.lens.shut(guns); guns.ads = 0.0   # (the elf's scope let go of: the camera's own lens again)
	if view: view.visible = s == "playing" or s == "paused" or s == "down" or s == "ask" or s == "cont"
	if laser != null and s != "playing" and s != "paused": laser.visible = false; laser_body.visible = false; beam_dot.visible = false   # (the laser rifle's beam is drawn only as you fight: not left hanging where it was)
	if s != "menu": cam_k = 1.0   # (back from a fight or a scene: the menu's camera is where it goes, at once)

func war_ui_show(s: String) -> void: if war_ui != null: war_ui.visible = s == "war"

## the 메인메뉴 (the stage board), or with "title" the 초기화면 (1.68.0): out of whatever was on
func to_menu(screen := "menu") -> void:
	if co.camp != null: co.strike()   # (협동: out of the 내무반)
	cut.end_film()   # (5-2's film left in the middle: its lights off the stage's before another is built)
	if game.tm != null: game.tm.clear()
	if game.duel != null: game.duel.clear(); game.duel = null   # (1-3 left in the middle: no mark of his next blow stays on the ground behind the menu, 1.107.0)
	if game.cont_on: game.give_up()   # (left from the continue screen, the error card's 메인 메뉴로: the fall stands, what the stage gave goes, 1.80.0)
	ui.hide_cont(); _rise_t = 0.0
	if not game.ended and game.stats.time > 0.0: game.forfeit()
	if war_ui != null and war_ui.war != null: war_ui.leave(); world.relight({}); WarTown.mat().set_shader_parameter("night", 0.0)
	game.return_rentals(); game.bonus_guns = []; Store.money_lock = null; Store.ivory_lock = null; Store.own_lock = null
	if Store.align(): Store.persist(); apply_settings()   # (a mode the account brought while a stage was on: its progress now, 1.70.0)
	enemies.clear(); proj.clear(); loot.clear(); fx.clear(); player.jet_end()
	if world.airbase != null: world.airbase.raid.clear()   # (최종장1: nothing left hanging in the sky behind the menu, 1.110.0)
	if world.field != null and world.field.fight != null: world.field.fight.clear()
	if world.prints != null: world.prints.reset(world.prints.on)   # (the stage's boot prints gone with it, 1.85.0)
	# the 초기화면 before the crane in the yard of stage 1 (1.75.0): the world built again where a stage played since has left another
	if screen == "title" and world.built != 1: world.build_stage(1)
	cam.far = World.FAR; cam.near = 0.05; cam.fov = base_fov; ui.in_stage = false; ui.back_stack.clear(); cut.abort(); _set_state("menu"); ui.show_screen(screen)
	reward.stop()   # (a boss chest's card given up with the stage: its gun's view off, 1.76.1, the review's F-2)
	if carry_view != null: carry_view.visible = false   # (stage 5's rush: the battery in your arms, given up with the stage, stayed before the menu's view, big and black, till the next sortie, 1.76.1, the bug notes' 27)
	ui.hide_ask()   # (4-3's question, left by the error card's 메인 메뉴로 as 응애 begged: it stayed over the menu and the next stages, its answers dead, 1.76.1, the review's E-3)
## the 초기화면 (1.68.0, the owner's): the game opens on it; the 메인메뉴's back button and Esc come back to it
func to_title() -> void:
	if Coop.state != "": Coop.leave()   # (협동: the room is left with the 메인메뉴)
	to_menu("title")
## the 초기화면's view (1.75.0, the owner's pick of its mockup): 17.5 m before the gantry crane at (24, 22), the eye 8 m up (a
## phone's 7.5), looking up so that its trolley's underside (T) is where the ropes to the name's container want it on the
## screen (ui.title_hook_y) as the lens is now (keep height)
func title_view(T: Vector3) -> Transform3D:
	var h := get_viewport().get_visible_rect().size.y
	var pos := Vector3(T.x, 8.0 if ui._mode() == "pc" else 7.5, T.z + 17.5)
	var a := atan2(T.y - pos.y, pos.z - T.z)
	var p := clampf(a - atan((1.0 - 2.0 * ui.title_hook_y() / maxf(1.0, h)) * tan(deg_to_rad(base_fov) / 2.0)), -0.2, 0.5)
	return Transform3D(Basis.from_euler(Vector3(p, 0.0, 0.0)), pos)

func enter_play(intro := false) -> void:
	v3.ready_body(); v3.begin()
	if enemies.wind != null: cloak.warm(cam)
	for gid in Weapons.ORDER: gm_models.show_hands(gid, true)
	FarArt.laser_hands(gun_models.laser, true)
	if cu_light != null: cu_light.visible = false
	guns.look_mode = look_mode; apply_settings(); hudd.reset(); reward.stop(); ui.in_stage = true
	if world.ship != null: world.ship.on_cut = _boss_cut
	cam.far = World.far_now
	if world.barracks != null: world.barracks.touch = look_mode == "touch"; _go_play(); return   # (stage 8-2: home, nobody's fight: 1.117.0)
	if world.korea != null: _go_war(); return   # (stage 8: a war to watch and film, nobody's fight: 1.117.0)
	if game.duel != null: fx.unseen(my_saber().warm())   # (1-3: its light ready before you draw it, 1.107.0)
	if intro and game.duel == null and world.toy == null and world.wood == null and world.plain == null and world.road == null and world.altar == null and world.rampart == null and world.ruins == null and world.airbase == null and world.field == null and world.palace == null:   # (the toy room has its own way in: you come down under a parachute; stage 6 begins where you stand)
		_set_state("cutscene"); cut.touch = look_mode == "touch"; cut.start_intro(game.stage, _go_play)
	elif intro and (world.road != null or (world.altar != null and game.team_rm() == null) or world.rampart != null or world.ruins != null or world.palace != null):   # (6-A, 6-B on your own, 2-1's wall and 2-2's city: a look over the place first)
		_set_state("cutscene"); cut.touch = look_mode == "touch"; cut.start_tour(game.stage, cut.palace_shots() if world.palace != null else cut.road_shots() if world.road != null else (cut.endless_shots("화면의 버튼으로" if look_mode == "touch" else press_by("ride")) if world.rampart != null and world.rampart.more else cut.wall_shots() if world.rampart != null else (cut.ruins_shots() if world.ruins != null else cut.caldera_shots())), _go_play)
	elif intro and game.duel != null:   # (1-3, 1.107.0, the owner's: he speaks to you first, DuelOpen)
		_set_state("cutscene"); cut.touch = look_mode == "touch"; cut.start_duel(_go_play)
	elif intro and world.toy is ToyBathroom and game.tm == null:   # (1.102.0, the owner's: 5-2 on your own opens with the giant of lightning's film)
		_set_state("cutscene"); cut.touch = look_mode == "touch"; cut.start_giant(_go_play)
	elif intro and world.airbase != null:   # (1.110.0, the owner's: 최종장1 opens with the base bombed)
		_set_state("cutscene"); cut.touch = look_mode == "touch"; cut.start_final(_go_play)
	elif intro and world.field != null and world.field.fight.first == 0:   # (최종장2: how they came down on it, and you left the Vulcan's seat; begun again from a later goal, at once)
		_set_state("cutscene"); cut.touch = look_mode == "touch"; cut.start_field("open", _go_play)
	else: _go_play()

## stage 8 (1.117.0, the owner's): the war, and the director's desk over it (WarUi). A state of its own, "war": none of the fight's
## things go on in it (no HUD, no guns, no coins, no record), and the pause and its screens come back to it
var war_ui: WarUi
func _go_war() -> void:
	_set_state("war"); war_ui.enter(world.korea.war)
func _war_step(dt: float) -> void:
	time += dt; var w := war_ui.wc; w.steady = calm_ui; war_ui.step(dt)
	cam.transform = w.xform(); cam.fov = w.fov; cam.near = war_near(w.p.y); Snd.listener = cam.global_position; Snd.listener_yaw = w.yaw; world.update_world(dt, time, w.focus.x, w.focus.z)
## how near the war's camera begins to see: as everywhere, but on the light renderer farther out the higher it is, where nothing is near.
## Its depth picture is too coarse from high up otherwise, and the sea came through the low land in white stripes ("전도" at 낮음)
static func war_near(y: float) -> float: return 0.05 if Gfx.fplus else clampf((y - 150.0) * 0.02, 0.05, 8.0)
func warring() -> bool: return ui != null and ui.in_stage and world.korea != null and war_ui != null and war_ui.war != null

## the fight starts (after the opening scene, or at once)
func _go_play() -> void:
	if co.on() and not Coop.crew.live: co.stand_by(); return   # (협동: before it, till everybody is there)
	_set_state("playing"); request_lock(); player.invuln = maxf(player.invuln, 1.5); hudd.slide_in()   # (the HUD in from its edges, 1.71.0)
	if world.field != null and world.field.fight != null: world.field.fight.opened()   # (최종장2: its first goal, 1.110.0)
	if game.boss_msg != "" and game.duel == null: banner("스테이지 " + Store.STAGE_TAG[game.stage], game.boss_msg, 3.5, true)   # (closed by the first press, 1.71.0)
	if game.has_flask(): game.say_feed("연금술 폭탄 · " + ("아래 버튼으로" if look_mode == "touch" else press_by("throw")) + " 던집니다 · %d초마다 하나" % int(Game.FLASK.cd))   # (stage 6's shared throwable)
	_stuck_t = 0.0; _stuck_kills = game.kills
	if world.barracks != null:   # (the 내무반: nobody to look for on a map; 협동: what there is to do there)
		if co.camp != null: co.camp.welcome()
		return
	if game.duel != null: return   # (1-3: he has said what there is to say, and the screen says the rest: DuelHud)
	if world.lab != null: hint(start_hint(world.lab.seq), 3.5)
	elif look_mode == "drag": hint("마우스 이동으로 조준 · Q/E로 회전 · M 키로 지도", 3.5)
	elif player.seat != null: hint("노란 표시를 겨누면 맞습니다" + ("" if look_mode == "touch" else " · F 신궁 · 오른쪽 버튼 확대 · E 내리기"), 5.0)   # (최종장1, 1.110.0)
	elif world.field != null: hint("노란 표시를 따라가세요" + ("" if look_mode == "touch" else " · " + press_by("map") + " 지도"), 5.0)   # (최종장2, 1.110.0)
	elif not seen("map"): map_tip()   # (the map's hint until you have opened it once, 1.74.0: every stage's start till then)
	elif not seen("view") and look_mode == "lock" and not pad_on: mark_seen("view"); hint("H 키로 3인칭 시점으로 바꿀 수 있습니다", 4.0)   # (said once, 1.95.0)

## 1인칭 and 3인칭 changed over (1.95.0, the owner's: "3인칭으로도 바꿀수있게하고"): H in a fight; the settings, the pause menu and
## the 주인공 screen have it as well
func toggle_view() -> void:
	Store.settings.view3 = not bool(Store.settings.get("view3", false)); Store.persist_settings(); mark_seen("view")
	v3.choose(bool(Store.settings.view3), str(Store.settings.hero)); Snd.play("ui_press")
	hint("3인칭 시점 · H 키로 1인칭" if v3.on else "1인칭 시점 · H 키로 3인칭", 1.6)

## the lab's word as you come in: 3's first cage opens 10 s in and its bars let shots through; 3-2's opens 5 s in and every one of its
## cages is bulletproof glass (1.76.1, the review's E-10: 3-2 said 3's, ten seconds and shots between the bars, which do nothing there)
static func start_hint(seq: bool) -> String:
	if seq: return "1번 우리가 %d초 뒤에 열립니다 · 모든 우리가 방탄유리라 열린 뒤에 쏘세요" % int(Lab.SEQ_FIRST)
	return "1번 우리가 %d초 뒤에 열립니다 · 창살 사이로 쏠 수 있습니다" % int(Lab.FIRST)

## what you have been shown or done once (1.74.0, the skill's "once per player"): kept with the settings (seen), so a new
## save or another mode does not show it again
static func seen(key: String) -> bool: return Store.settings.get("seen") is Dictionary and (Store.settings.seen as Dictionary).get(key, false) == true
static func mark_seen(key: String) -> void:
	if seen(key): return
	if not (Store.settings.get("seen") is Dictionary): Store.settings.seen = {}
	Store.settings.seen[key] = true; Store.persist_settings()

## the map's hint: beside the map button on a touch screen (pointing at it: 1.65.0), under the crosshair elsewhere; gone as
## the map opens (open_map)
func map_tip() -> void:
	hudd.hint(map_tip_text(look_mode == "touch", Store.is_toy(game.stage), press_by("map")), 3.5, "map")
static func map_tip_text(touch: bool, toy: bool, by: String) -> String:
	if touch and not toy: return "적 위치를 볼 수 있습니다"
	return "오른쪽 위 지도 버튼으로 적 위치를 볼 수 있습니다" if touch else by + " 작전 지도를 볼 수 있습니다"

## stuck (1.74.0, the skill's "a prompt comes back if the player seems stuck"): STUCK_T of the fight with no enemy down and
## some left: the map's hint again, for where they are
const STUCK_T := 60.0
var _stuck_t := 0.0; var _stuck_kills := 0
func _coach(dt: float) -> void:
	var r := stuck_after(_stuck_t, dt, game.kills != _stuck_kills, not game.ended and game.team_rm() == null and game.tm == null and world.lab == null and game.duel == null, game.goal - game.kills - game.calm)
	_stuck_kills = game.kills; _stuck_t = r[0]
	if r[1]: map_tip()
## [the time with no enemy down after dt more, whether the hint is due now]: a kill (killed) or a fight it is not for (a
## team match's, the lab's, one over) starts it again; due at STUCK_T with some (left) still to fell, and counted again
static func stuck_after(t: float, dt: float, killed: bool, applies: bool, left: int) -> Array:
	if killed or not applies: return [0.0, false]
	t += dt
	return [0.0, true] if (t >= STUCK_T and left > 0) else [t, false]

## the first time you meet each kind of man (1.74.0, the skill's "new things are taught when they are first met"): his kind
## and the one thing to know about him, under the crosshair, once per player (seen "foe_" + his kind). Told as the codex
## tells it (Codex.foes)
const FIRST_MET := {
	"bomber": "자폭맨 · 조끼를 쏘면 그 자리에서 터집니다 · 가까이 오면 0.6초 뒤 자폭",
	"sniper": "저격수 · 빨간 레이저로 1.3초 조준한 뒤 쏩니다",
	"nade": "수류탄병 · 바닥의 빨간 고리가 다 차면 터집니다 · 고리 밖으로",
	"gl": "유탄발사기 · 유탄은 닿자마자 터집니다",
	"flame": "화염방사기 · 9.5 m까지 닿고 방탄조끼로 못 막습니다",
	"saber": "광선검 · 한 번에 300 · 다가오기 전에 쓰러뜨리세요",
	"saber2": "쌍광선검 · 두 자루로 번갈아 벱니다 · 다가오기 전에",
	"bat": "야구방망이 · 머리 높이로 휘둘러 밀쳐냅니다",
	"helmet": "헬멧 · 첫 헤드샷을 한 번 막고 벗겨집니다",
}
var _met_t := -1.0   # (the fight's clock when a first meeting was last told)
const DUCK_TIP := "몸을 숙이면 모래주머니 뒤에서 총알을 피합니다"
func _first_met(e: Enemies.Foe) -> void:
	if enemies.unseen(): return   # (바람걸음: he has not seen you; the next of his kind to do so is told of)
	if e.para and hudd.hint_t > 0.0 and hudd.hint_text.contains(DUCK_TIP): return
	if e.para and not seen("duck"): mark_seen("duck"); hint(("숙이기 버튼으로 " if look_mode == "touch" else press_by("duck") + " ") + DUCK_TIP, 6.0); return   # (최종장2: the first who sees you teaches you to keep down, 1.110.0)
	if met_waits(_met_t, game.stats.time, hudd.hint_text if hudd.hint_t > 0.0 else ""): return
	var t := first_met_line(e, game.rm != null or game.tm != null)
	if t != "": hint(t, 5.0); _met_t = game.stats.time
## one first meeting told at a time, as the hint shows one line (1.90.0, the guide's 9.3): another kind met in the same tick
## of the fight waits, not marked seen, for the next of its kind to see you
static func met_waits(told_at: float, now: float, showing: String) -> bool: return told_at == now and showing.begins_with("처음 보는 적 · ")
## the line for a man met (marked as told), or "" (told before, nothing to tell of his kind, or in a team match)
static func first_met_line(e: Enemies.Foe, team: bool) -> String:
	if e.para:   # (최종장2's, 1.110.0)
		if team or not Skirmish.FIRST_MET.has(e.type) or seen("foe_" + e.type): return ""
		mark_seen("foe_" + e.type); return "처음 보는 적 · " + str(Skirmish.FIRST_MET[e.type])
	if LivingFoes.owns(e.type):   # 1.90.0: the living room's nine, from their own table (seen "foe_" + its type)
		if team or not LivingFoes.FIRST_MET.has(e.type) or seen("foe_" + e.type): return ""
		mark_seen("foe_" + e.type); return "처음 보는 적 · " + str(LivingFoes.FIRST_MET[e.type])
	if KitchenFoes.owns(e.type):   # (1.101.0) the kitchen's ten, the same
		if team or not KitchenFoes.FIRST_MET.has(e.type) or seen("foe_" + e.type): return ""
		mark_seen("foe_" + e.type); return "처음 보는 적 · " + str(KitchenFoes.FIRST_MET[e.type])
	var key: String = "helmet" if e.helmet and not (FIRST_MET.has(e.kit) and seen("foe_helmet")) else e.kit   # (1-1's boss: the helmet if you know none yet, else the light-saber in his hand, 1.107.0)
	if not FIRST_MET.has(key) or team or seen("foe_" + key): return ""
	mark_seen("foe_" + key); return "처음 보는 적 · " + str(FIRST_MET[key])

## the ship: standing at a sealed door, a short look at what waits inside before it locks behind you
func _boss_cut(D: Dictionary, e: Enemies.Foe, done: Callable) -> void:
	if co.on(): done.call(); return   # (협동: nobody's fight stops for a look, here and in _card_cut)
	_set_state("cutscene"); player.jet_end(); cut.touch = look_mode == "touch"
	cut.start_boss_intro(D, e, func() -> void: done.call(); _back_to_play())

func _back_to_play() -> void:
	_set_state("playing"); player.invuln = maxf(player.invuln, 1.0); request_lock()

## 4-3: 응애 begs for its life (Game.ask_mite): the fight holds still while the question is up; it goes on begging. The answer
## (a button, a finger, 1 or Y to let it go, 2 or N to finish it) carries the fight on
var _asked = null
func _ask(e) -> void:
	if not Coop.host_only(): return
	if co.on() and state != "playing": co.to_end()   # (협동: a menu up meanwhile: away)
	if state != "playing": return
	_asked = e; _set_state("ask"); ui.show_ask(_answer)
func _answer(spare: bool) -> void:
	if state != "ask": return
	ui.hide_ask(); _set_state("playing"); request_lock(); game.mite_answer(spare); _asked = null
func _ask_step(dt: float) -> void:
	time += dt; fx.update(dt); world.update_world(dt, time, player.pos.x, player.pos.z)
	if world.ship != null: world.ship.update(dt, time)
	enemies.robots._mite().idle(dt, _asked); v3.body(dt)

## stage 6: a lord waking (Game.boss_card): a short look at him from between you and him, his name big, the fight holding still
## meanwhile. The look comes from your side of him, nearer your eyes till nothing stands between (nor round the camera)
func _card_cut(title: String, col: Color, at: Vector3, h: float) -> void:
	if co.on(): banner(title, "", 2.5); return
	if state != "playing": return
	var eye := cam.global_position; var mid := at + Vector3(0, h * 0.6, 0)
	var d := Vector3(eye.x - at.x, 0.0, eye.z - at.z); d = d.normalized() if d.length() > 0.1 else Vector3(0, 0, 1)
	var from := mid + d * (4.5 + h * 1.6) + Vector3(0, 0.8 + h * 0.2, 0)
	for i in 8:
		if Phys.line_of_sight(from, mid) and Phys.collide_at(from.x, from.y - 0.4, from.z, 0.35, 0.8) == null: break
		from = from.lerp(eye, 0.3)
	if enemies.colossus != null: from = enemies.colossus.card_view(eye); mid = enemies.colossus.mark()   # (2-2's giant, sixteen metres of him: from low in the street before him, 1.102.0)
	_set_state("cutscene"); player.jet_end(); cut.touch = look_mode == "touch"
	cut.start_card(title, col, mid, from, _back_to_play)

func _on_result(kind: String) -> void:
	if kind == "clear" and state == "playing" and world.palace != null: _conquest(); return
	if kind == "clear" and state == "playing" and world.toy == null and world.wood == null and world.plain == null and world.road == null and world.altar == null and world.airbase == null and world.field == null:   # out by helicopter (the lab's door, the ship's airlock), then the result
		_set_state("cutscene"); cut.touch = look_mode == "touch"; cut.start_outro(func() -> void: _show_result("clear")); return
	if kind == "clear" and state == "playing" and world.field != null:   # (최종장2: the flag over the tower, then the result)
		_set_state("cutscene"); cut.touch = look_mode == "touch"; cut.start_field("close", func() -> void: _show_result("clear")); return
	_show_result(kind)

## stage 8-1 won (1.117.0, the owner's: "김정은이 죽으면 북한이 패배하는것이고 모든 국토가 점령됨"): the palace gives way to stage 8's
## land with its war over (War.conquer), a short film of it, and the result sheet over that land, its parade going on
func _conquest() -> void:
	_set_state("cutscene"); cut.touch = look_mode == "touch"; player.jet_end(); cut.set_fade(1.0, 1.0)
	enemies.clear(); proj.clear(); loot.clear(); fx.clear()
	world.build_stage(Store.ST_KOREA); var w := world.korea.muster(); w.conquer(); w.hold_shown(true); cam.far = World.far_now
	cut.start_tour(Store.ST_PALACE, cut.conquest_shots(), func() -> void: _show_result("clear"))
	if cut.C.has("shots"): cut._show("전쟁이 끝났습니다", str(cut.C.shots[0].sub))
func _after_war(dt: float) -> void:
	time += dt; menu_t += dt * 0.03; world.korea.war.step(dt)
	var a := 0.55 + 0.35 * sin(menu_t); var c := Vector3(-60.0, 0.0, -120.0); cam.fov = base_fov
	cam.transform = Transform3D(Basis.IDENTITY, c + Vector3(sin(a) * 210.0, 150.0, cos(a) * 210.0)).looking_at(c, Vector3.UP)
	Snd.listener = cam.global_position; Snd.listener_yaw = cam.rotation.y; world.update_world(dt, time, c.x, c.z)

## you have fallen (not in a team mode): as the browser game's, the fight stops there and then (no one walks or shoots, no
## chest is opened, no key taken), and the result follows when the game's second is up (_fallen_step, Game.result_tick)
func _on_down(kind: String) -> void:
	if game.cont_on and world.airbase != null: _cont_open("기지가 무너졌습니다 · 일어나면 기지 방어도 45로 다시 버팁니다" if kind == "breach" else ""); return
	if game.cont_on and world.field != null: _cont_open("탄약고가 폭발했습니다 · 일어나면 폭약의 시계가 1분으로 돌아갑니다" if kind == "breach" else ""); return
	if game.cont_on: _cont_open("방벽이 뚫렸습니다 · 벽 안에 좀비 %d마리 · 일어나면 %d마리 더 버팁니다" % [world.rampart.horde.inside(), Horde.MORE] if kind == "breach" else ""); return   # (on your own: the continue screen first, 1.80.0)
	if co.on() and not game.ended:   # (협동: down where no coin helps: looking on with the others)
		if state == "paused": ui.back_stack.clear(); ui.show_screen("")
		_set_state("watch"); request_lock(); return
	_set_state("down")

## the continue screen (1.80.0, the owner's coin: "죽으면 10초를 세고 그안에 코인을 쓰지않으면 죽는거지"): fallen on your own, ten
## seconds (Game.CONT_T) to spend a coin before the fall stands. The fight holds still meanwhile as fallen (_fallen_step: what is
## dying finishes falling, the lights and specks go on, the view sinks and tips); the count holds while the window is away (a
## coin's ten seconds are yours to see). Space, Enter, the pad's A or START spend one (Game.use_coin); Esc, the pad's B, the
## phone's back give up; at 0 the fall stands and the result follows as it always did. Neither is taken in its first CONT_GUARD
## s: the jump, the shot or the key you were pressing as you fell does not spend a coin or give the fight up
const CONT_GUARD := 0.5
const RISE_T := 0.35   # up again: the fallen view comes back up to your eyes (none with 움직임 줄이기)
var cont_t := 0.0; var cont_age := 0.0; var cont_hold := false; var _cont_n := 0
var _rise_t := 0.0; var _rise_from := Vector2.ZERO
func _cont_open(why := "") -> void:
	if state == "paused": ui.back_stack.clear(); ui.show_screen("")   # (협동: down with a menu up)
	_set_state("cont"); cont_t = Game.CONT_T; cont_age = 0.0; _cont_n = ceili(cont_t)
	hudd.banner_t = 0.0; hudd.banner_a = 0.0; hudd.hint_t = 0.0   # (the stage's opening banner and a hint, if still up: not through the count, nor after it)
	ui.show_cont(Store.coins(), _cont_n, cont_use, cont_give_up, why); Snd.play("coin_tick", 1.0, null, true)
func _cont_step(dt: float) -> void:
	if not co.on(): _fallen_step(dt)   # (협동: the fight goes on: CoopPlay.live_on)
	cont_age += dt
	if cont_hold and not co.on(): return
	cont_t -= dt
	var n := ceili(maxf(0.0, cont_t))
	if n != _cont_n and n > 0: _cont_n = n; Snd.play("coin_tick_hi" if n <= 3 else "coin_tick", 1.0, null, true); ui.cont_tick(n)
	if cont_t <= 0.0: cont_give_up(true)
## a coin spent (the button, Space, Enter, the pad's A): up again where you fell (Game.revive, then _revived). None in hand: the
## button shakes with the denied sound
func cont_use() -> void:
	if state != "cont" or cont_age < CONT_GUARD: return
	if Store.coins() <= 0: ui.cont_denied(); return
	Snd.play("coin_in", 1.0, null, true)
	if not game.use_coin(): ui.cont_denied()
## 포기 (the button, Esc, the pad's B, the phone's back), or the count run out (timeout): the fall stands (Game.give_up), the
## result a moment after as it always was
func cont_give_up(timeout := false) -> void:
	if state != "cont" or (not timeout and cont_age < CONT_GUARD): return
	game.give_up(); ui.hide_cont(); Snd.play("coin_out", 1.0, null, true)
	if co.on() and not game.ended: _set_state("watch"); request_lock(); return   # (협동: out of this stage, and looking on)
	_set_state("down")
## up again (Game.on_revive): the screen's burst (Ui.revive_fx), back to the fight, the pointer locked again, the HUD sliding in,
## and the fallen view rising back to your eyes over RISE_T s (tick)
func _revived() -> void:
	ui.hide_cont(); ui.revive_fx(flash_k)
	_rise_from = Vector2(cam.position.y, cam.rotation.z); _rise_t = 0.0 if calm_ui else RISE_T
	_set_state("playing"); request_lock(); hudd.slide_in()

## fallen, and behind the result sheet after: as there, what is dying finishes falling, the world's lights and specks go
## on, and the view sinks to the floor and tips over
func _fallen_step(dt: float) -> void:
	if enemies.wings != null: enemies.wings.falls(dt)   # (shot out of the air: down to the ground)
	time += dt; fx.update(dt); enemies.update_dying(dt); world.update_world(dt, time, player.pos.x, player.pos.z); v3.fallen(dt)
	if world.airbase != null: world.airbase.idle(dt)   # (what burns goes on burning, 1.110.0)
	if world.field != null: world.field.idle(dt)
	var k := 1.0 - exp(-dt * 3.0)
	var low := 0.4 if player.seat == null else Player.EYE - 0.22   # (at the Vulcan you sink forward in the seat, not onto the floor through it, 1.110.0)
	cam.position.y = lerpf(cam.position.y, player.pos.y + low, k); cam.rotation.z = lerpf(cam.rotation.z, 0.5 if player.seat == null else 0.16, k)

func _show_result(kind: String) -> void:
	_set_state("gameover"); ui.in_stage = false; ui.show_result(kind); cut.fade_to = 0.0
	reward.stop()   # (a boss chest's card, if it was up: its gun's own view went on drawing under the result sheet and the menu, 1.76.1, the review's F-2)
	god_off()

## 무적, without developer mode, is off again once a run is over (1.70.0, the owner's: a stage won before never begins with it
## on). It is turned on for a run: on the briefing, in the fight's settings, or from the menu's for the next. Developer mode's
## stays as it is set
static func god_off() -> void:
	if bool(Store.settings.get("dev", false)) or not bool(Store.settings.get("god", false)): return
	Store.settings.god = false; Store.persist_settings()

func pause_game(msg := "") -> void:
	if state != "playing" and state != "watch" and state != "war": return
	co.under = state; _set_state("paused"); ui.pa_note_text = msg; ui.back_stack.clear(); ui.show_screen("pause")

## the tactical map over the paused fight: from play (M, the touch map button) it goes back to play, from the pause back to the pause
var map_from := ""
func open_map(from: String) -> void:
	if from == "play" and state != "playing" and state != "war": return
	if co.camp != null: co.camp.open(); return   # (협동, in the 내무반: the room's sheet, whatever opens the map elsewhere)
	if world.airbase != null: return   # (최종장1: the round radar on the screen is its map, 1.110.0)
	if from == "pause" and state != "paused": return
	map_from = from; guns.trigger = false
	if hudd.hint_at == "map": hudd.hint_t = 0.0   # (the map found: its hint is done)
	mark_seen("map")   # (...and not shown again at a stage's start, 1.74.0)
	if state == "playing" or state == "war": co.under = state; _set_state("paused")
	ui.back_stack.clear(); ui.open_map(look_mode == "touch")

## the rune altar, over the paused fight (a realm battle's preparation only)
func open_altar() -> void:
	if state != "playing" or game.rm == null: return
	if not game.rm.mode.altar_ok(): hint(game.rm.mode.altar_why(), 1.6); return
	guns.trigger = false; co.under = "playing"; _set_state("paused"); ui.back_stack.clear(); ui.open_altar()

## stage 8's roster over the paused war, on whoever leads the unit nearest the middle of the picture (1.117.0, KoreaUi)
func open_roster() -> void:
	if state != "war": return
	var u: War.Unit = war_ui.wc.aimed(); _set_state("paused"); ui.back_stack.clear()
	if u != null and u.who < 100: ui.korea_ui.side = u.side; ui.korea_ui.at = u.who
	ui.show_screen(KoreaUi.KEY)

func close_altar() -> void:
	if ui.cur != "altar": return
	resume_game()

func close_map() -> void:
	if ui.cur != "map": return
	var from := map_from; map_from = ""
	if from == "pause": ui.show_screen("pause")
	else: resume_game()

func resume_game() -> void:
	if state != "paused": return
	if warring(): ui.back_stack.clear(); ui.show_screen(""); apply_settings(); _set_state("war"); return
	ui.back_stack.clear(); ui.show_screen(""); apply_settings(); _set_state("watch" if co.on() and co.under == "watch" else "playing"); request_lock(); hudd.slide_in()   # (the HUD back in from its edges, as at the start: 1.74.0)

func request_lock() -> void:
	if look_mode != "lock": return
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	lock_wait = 1.4  # if the browser has not locked the pointer by then, aim by moving the mouse instead

# ---------------- input ----------------
## what the game itself reads: everything but the mouse a finger also comes as (project.godot sends a finger on as the
## mouse too, so that the menus' lists, sliders and text boxes follow it); the game reads the finger itself
static func game_reads(e: InputEvent) -> bool: return not (e is InputEventMouse and e.device == InputEvent.DEVICE_ID_EMULATION)

func _unhandled_input(e: InputEvent) -> void:
	if not game_reads(e): return
	# on a computer (the browser has its own): F11 or Alt+Enter between a window and the whole screen
	if e is InputEventKey and e.pressed and not e.echo and not OS.has_feature("web") and (e.physical_keycode == KEY_F11 or (e.alt_pressed and e.physical_keycode in [KEY_ENTER, KEY_KP_ENTER])):
		var full := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		Store.settings.full = not full; Store.persist_settings(); _apply_full()   # (the 전체 화면 setting follows, 1.74.0)
		if ui != null and ui.cur == "settings": ui.render_settings()
		elif ui != null and ui.cur == "pause": ui.render_pause()
		get_viewport().set_input_as_handled(); return
	if e is InputEventJoypadButton or e is InputEventJoypadMotion: _pad_input(e); return
	if pad_on and ((e is InputEventKey and e.pressed) or (e is InputEventMouseButton and e.pressed) or (e is InputEventScreenTouch and e.pressed) or (e is InputEventMouseMotion and (e as InputEventMouseMotion).relative.length() > 8.0)): _pad_turn(false)
	# a computer's touch screen turned the fight to touch: a key, or the mouse's button (not the one a finger also came as), turns it back
	if look_mode == "touch" and not touch_start and state == "playing" and ((e is InputEventKey and e.pressed and not e.echo) or (e is InputEventMouseButton and e.pressed and Engine.get_process_frames() != _touch_frame)): _to_desk()
	if state == "cutscene":
		if (e is InputEventKey and e.pressed and not e.echo and e.physical_keycode in [KEY_SPACE, KEY_ESCAPE, KEY_ENTER, KEY_KP_ENTER, KEY_E]) or (e is InputEventMouseButton and e.pressed) or (e is InputEventScreenTouch and e.pressed): cut.press()
		return
	if state == "war": war_ui.input(e); return
	if state == "watch": co.watch_input(e); return
	if state == "ask":   # (4-3's question: 1 or Y let it go, 2 or N finish it; the buttons take the mouse and a finger)
		if e is InputEventKey and e.pressed and not e.echo:
			if e.physical_keycode in [KEY_1, KEY_KP_1, KEY_Y]: _answer(true)
			elif e.physical_keycode in [KEY_2, KEY_KP_2, KEY_N]: _answer(false)
		return
	if state == "cont":   # (the continue screen, 1.80.0: Space or Enter a coin, Esc 포기; its buttons take the mouse and a finger)
		if e is InputEventKey and e.pressed and not e.echo:
			if e.physical_keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]: cont_use()
			elif e.physical_keycode == KEY_ESCAPE: cont_give_up()
		return
	if e is InputEventKey and e.pressed and not e.echo: press_key(e.physical_keycode)
	if state != "playing": return
	if hudd.banner_quit and e.is_pressed() and not e.is_echo() and (e is InputEventKey or e is InputEventMouseButton or e is InputEventScreenTouch): hudd.first_input()
	if e is InputEventMouseMotion and look_mode != "touch":
		if look_mode == "lock" and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED: return
		# browsers sometimes report one huge jump right after the pointer locks; drop it
		if absf(e.relative.x) > 450 or absf(e.relative.y) > 450: return
		player.look_dx += e.relative.x; player.look_dy += e.relative.y
	if e is InputEventMouseButton and look_mode != "touch":
		if e.pressed and look_mode == "lock" and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED: request_lock(); return
		# a click quicker than a step (pressed and let go before the fight's next step saw it: a fast finger, a slow frame) is not
		# lost: the trigger is held for that one step (_trig_let, let go in tick), as the skill asks of a press (1.74.0; a pistol's
		# quick click fired nothing). Counted in steps, not frames: a frame can take several steps (the tests', 'sim')
		if e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed: guns.trigger = true; guns.trigger_edge = true; _trig_step = _steps; _trig_let = false
			elif _trig_step == _steps: _trig_let = true
			else: guns.trigger = false
		elif e.button_index == MOUSE_BUTTON_RIGHT:
			if bool(Store.settings.get("adsToggle", false)) and game.rm == null and game.duel == null:   # (조준 전환: a press aims, the next lets go; a realm battle's right button stays held)
				if e.pressed: ads_on = not ads_on; guns.ads_held = ads_on
			else: guns.ads_held = e.pressed
		elif e.pressed and e.button_index == MOUSE_BUTTON_XBUTTON1:   # the mouse's back button: the blade (a realm battle's: the rune dagger)
			if game.rm != null: game.rm.press["slash"] = true
			else: guns.melee_start()
		elif e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			var in_ := 1 if e.button_index == MOUSE_BUTTON_WHEEL_UP else -1
			if game.duel != null: pass
			elif zooming(): guns.lens.turn(in_ * (clampf(e.factor, 0.1, 2.0) if e.factor > 0.0 else 1.0))   # (through the elf's scope: its zoom, 1.101.0)
			else: guns.cycle(-in_)
		elif e.pressed and e.button_index == MOUSE_BUTTON_MIDDLE and zooming(): guns.lens.back()
	if e is InputEventScreenTouch:
		_touch_frame = Engine.get_process_frames()
		if e.pressed and look_mode != "touch": desk_look = look_mode; look_mode = "touch"; is_touch = true; ui.is_touch = true; guns.look_mode = "touch"; apply_settings(); touch_ui.visible = true; _zoom_touch.call_deferred()
		var r := _touch_rects(); var p: Vector2 = e.position   # already in the page's units (the window is scaled by the device pixel ratio)
		if e.pressed:
			if (r.pause as Rect2).grow(4).has_point(p): pause_game(); return   # drawn 46 px (42 as the browser game's until 1.65.0), touched over 54
			if (r.map as Rect2).grow(4).has_point(p): open_map("play"); return   # (the map too, 1.65.0)
			var quiet := down_card()   # (down with the card of how you fell: only the pause and the map answer)
			var tb := {} if quiet else _touch_buttons(); var hit := ""
			for k in tb:
				if p.distance_to(tb[k][0]) <= tb[k][1] + 6.0: hit = k; break
			var pills := {} if quiet else _touch_pills()
			for k in pills:
				if hit == "" and (pills[k][0] as Rect2).grow(4).has_point(p): hit = k
			match hit:
				"fire":  # the firing thumb also aims
					guns.trigger = true; guns.trigger_edge = true; fire_id = e.index; _trig_step = _steps; _trig_let = false
					if look_id < 0: look_id = e.index
				"talk": if world.barracks != null: home_talk()
				"jump":
					player.jump_buf = 0.15; player.in_up = true; set_meta("jump_id", e.index)
					if game.duel == null: player.jet_tap(Time.get_ticks_msec() / 1000.0)
				"down": player.in_down = true; set_meta("down_id", e.index)
				"ads":
					if game.rm != null or game.duel != null: guns.ads_held = true; set_meta("alt_id", e.index)   # (a realm battle: held, as the right button is)
					else: guns.ads_held = not guns.ads_held
				"crew": world.airbase.raid.call_crew()   # (최종장1: the Singung's two, 1.110.0)
				"reload":
					if player.seat != null: player.seat.want_reload()
					elif game.rm != null: game.rm.press["reload"] = true
					else: guns.want_reload()
				"melee":
					if game.rm != null: game.rm.press["slash"] = true
					else: guns.melee_start()
				"skill", "bomb", "ult", "watch":
					if game.rm != null: game.rm.press[hit] = true
				"altar": open_altar()
				"anti": game.use_antidote()
				"car": _ride()
				"post": _post_press()
				"wave": _wave_press()
				"hire": world.airbase.raid.seat.press_hire()
				"off": enemies.animals.ride_off(false)
				"swap":
					if game.rm != null: game.rm.press["parry"] = true
					else: guns.cycle(1)
				"can": if game.tm != null and game.tm.key == "freeze": game.tm.mode.throw_can()
				"flask": game.throw_flask()
				"snap", "soda", "chalk": guns.throw_start(hit)
				"turret": if enemies.turret != null: enemies.turret.press()
				"wind", "cry", "whisper", "wings": use_skill(hit)   # (Hud.SKILL's)
				"duck": duck()
				"zin", "zout": guns.lens.turn(1.0 if hit == "zin" else -1.0)
			if tb.has(hit): btn_down[hit] = e.index; btn_tap[hit] = time   # (drawn pressed while the finger is on it)
			if hit != "": touch_ui.queue_redraw(); return
			if joy_id < 0 and not quiet and on_foot() and (r.pad as Rect2).grow(12).has_point(p):
				joy_id = e.index; _pad_steer(p)
				pad_sprint = joy.y < 0 and joy.x == 0 and time - pad_last_up < 0.32  # a second tap on the up arrow, held: run
			elif look_id < 0: look_id = e.index
		else:
			if e.index == joy_id:
				if joy.y < 0 and joy.x == 0: pad_last_up = time
				joy_id = -1; joy = Vector2.ZERO; pad_sprint = false
			if e.index == look_id: look_id = -1
			if e.index == fire_id:
				fire_id = -1
				if _trig_step == _steps: _trig_let = true   # (a tap quicker than a step: held for that step)
				else: guns.trigger = false
			if e.index == get_meta("jump_id", -1): player.in_up = false; set_meta("jump_id", -1)
			if e.index == get_meta("alt_id", -1): guns.ads_held = false; set_meta("alt_id", -1)
			if e.index == get_meta("down_id", -1): player.in_down = false; set_meta("down_id", -1)
			for k in btn_down.keys():
				if btn_down[k] == e.index: btn_down.erase(k)
		touch_ui.queue_redraw()
	if e is InputEventScreenDrag:
		if e.index == joy_id: _pad_steer(e.position); touch_ui.queue_redraw()
		elif e.index == look_id: player.look_dx += e.relative.x * 1.7; player.look_dy += e.relative.y * 1.7

## crouched, or up again (최종장2, 1.110.0): C, a pad's right stick, the touch screen's 숙이기
func duck() -> void:
	if player.may_duck and not player.jet_on: player.duck = not player.duck; mark_seen("duck"); Assault.ducked()
## a key pressed (its place on the keyboard), or the pad's button standing for it (Pad's tables): what it does in the fight, the
## pause, the map, the rune altar and the menus
func press_key(k: int) -> void:
	if k == KEY_F3 or k == KEY_QUOTELEFT: Store.settings.fps = not Store.settings.fps; Store.persist_settings()  # some browsers keep F3 for themselves: the ` key does the same
	elif k == KEY_F4 and Store.settings.dev: hudd.foe_view = not hudd.foe_view   # (developer mode: the men's states over them, Hud._foe_view, 1.74.0)
	elif state == "playing":
		if k == KEY_SPACE: player.jump_buf = 0.15; if game.duel == null: player.jet_tap(Time.get_ticks_msec() / 1000.0)
		if game.duel != null and game.duel.key(k, look_mode == "drag"): return   # (1-3: nothing but the light-saber, 1.107.0)
		if k == KEY_SHIFT and bool(Store.settings.get("runToggle", false)): run_on = not run_on   # (달리기 전환: Shift once runs, again walks)
		if player.seat != null and seat_key(k): return   # (최종장1: sat at the Vulcan, its own few keys, 1.110.0)
		if k == KEY_H: toggle_view()   # (1인칭 or 3인칭, 1.95.0)
		if k in [KEY_EQUAL, KEY_KP_ADD, KEY_MINUS, KEY_KP_SUBTRACT] and zooming(): guns.lens.turn(1.0 if k in [KEY_EQUAL, KEY_KP_ADD] else -1.0)
		if game.rm != null and realm_key(k): return   # (a realm battle has its own keys)
		if k == KEY_C: duck()   # (최종장2: down behind the sandbags and up again, 1.110.0)
		if k == KEY_R: guns.want_reload()
		if k == KEY_V: guns.melee_start()
		if world.airbase != null and k in [KEY_F, KEY_T, KEY_M]:   # (최종장1 on your feet: the Singung's two, a man for the gun you stand by, the radar for a map, 1.110.0)
			if k == KEY_F: world.airbase.raid.call_crew()
			elif k == KEY_T: world.airbase.raid.seat.press_hire()
			else: hint("지도 대신 오른쪽 위의 레이더를 보세요", 1.8)
			return
		if k == KEY_F: game.use_antidote()
		if k == KEY_G and game.tm != null and game.tm.key == "freeze": game.tm.mode.throw_can()   # (bedtime: a soda can)
		elif k == KEY_G and game.has_flask(): game.throw_flask()   # (stage 6: the alchemist's bomb)
		elif k == KEY_G and guns.throws.on: guns.throw_start(Throws.SNAP)   # (stage 5: a snap, 1.61.0)
		elif world.barracks != null and (k == KEY_E or k == KEY_G): home_talk()   # (8-2, 1.117.0)
		elif k == KEY_TAB and co.camp != null: co.camp.open()
		elif (k == KEY_E and look_mode != "drag") or k == KEY_G:
			if not _post_press(): _ride()   # (2-N: a gun that stays where it is taken hold of, or let go, 1.107.0)
		if k == KEY_N or k == KEY_Z: _wave_press()   # (...and the next wave called at once; a pad's D-pad right)
		if k == KEY_X and enemies.animals.m != null: enemies.animals.ride_off(false)
		elif k == KEY_X and enemies.turret != null: enemies.turret.press()   # (stages 1 to 5: 거대 룬 포탑, once yours, 1.102.0; a pad's right stick pressed too)
		for sk: String in my_skills():   # (바람걸음, 전쟁의 포효, or 악마의 속삭임 and the wings, once yours, 1.107.0)
			if k == skill_key(sk): use_skill(sk)
		if k == KEY_J and enemies.whisper != null: enemies.whisper.other()   # (the next of its three ways, for the owner to lay them side by side)
		if k == KEY_T and guns.throws.on: guns.throw_start(Throws.SODA)   # (stage 5: the soda can)
		elif k == KEY_T and enemies.pal != null: game.pal_toggle()   # (stages 1 to 4: 응애's mind, 자율 or 협동, 1.85.0, or put away, (다음 버전); a pad's D-pad left too)
		if k == KEY_Z and guns.throws.on: guns.throw_start(Throws.CHALK)   # (...and the chalk eraser)
		if k >= KEY_1 and k <= KEY_9: guns.switch_slot(k - KEY_1)
		if k == KEY_ESCAPE or k == KEY_P: pause_game()
		if k == KEY_M: open_map("play")
	elif state == "paused" and ui.cur == "map" and (k == KEY_M or k == KEY_ESCAPE): close_map()
	elif state == "paused" and ui.cur == "coop" and k in [KEY_TAB, KEY_M, KEY_P]: ui.close_sub()   # (협동: the room's sheet over the 내무반)
	elif state == "paused" and ui.korea_ui.from_fight() and k in [KEY_T, KEY_ESCAPE, KEY_P]: resume_game()
	elif state == "paused" and ui.cur == "altar" and (k == KEY_B or k == KEY_ESCAPE): close_altar()
	elif state == "paused" and ui.cur == "pause" and k == KEY_M: open_map("pause")
	elif state == "paused" and ui.cur == "pause" and (k == KEY_ESCAPE or k == KEY_P): resume_game()
	elif k == KEY_ESCAPE and not ui.back_stack.is_empty(): ui.back()   # (the weapon layout through its check)
	elif k == KEY_ESCAPE and state == "menu" and ui.cur == "menu": to_title()   # (the 메인메뉴 back to the 초기화면, 1.68.0)

## 8-2's 말 걸기: whoever you stand by; 협동's 내무반: a friend nearer than he is, for what he is to be handed
func home_talk() -> void:
	if co.camp == null or not co.camp.press(): world.barracks.talk()

## a skill of Hud.SKILL's (1.107.0: WindWalk, WarCry, Whisper, Wings), if stage 6 has made it yours: used
func use_skill(k: String) -> void:
	var w = enemies.get(k)
	if w != null: w.press()
## the key of it: Q (바람걸음, 악마의 속삭임) and B (the cry, the wings' switch); N in place of Q where Q and E turn you (no pointer
## lock: the mouse dragged)
func skill_key(k: String) -> Key: return KEY_B if k in ["cry", "wings"] else (KEY_N if look_mode == "drag" else KEY_Q)
## the pad's button of it, -9 where it has none now: the D-pad's down for Q's (stage 2: the antidote's while one is needed), its
## right for B's on foot (riding it gets you off), its up in stage 5, where the right is the chalk eraser and there is nothing to ride
func skill_pad(k: String) -> int:
	if k in ["wind", "whisper"]: return -9 if (game.infected or game.poison_t > 0.0) else JOY_BUTTON_DPAD_DOWN
	if guns.throws.on: return JOY_BUTTON_DPAD_UP
	return JOY_BUTTON_DPAD_RIGHT if enemies.animals.m == null else -9

## a game pad's button or stick (1.71.0): its buttons through Pad's tables to the keys they stand for (press_key); the triggers
## fire and aim as the mouse's buttons (pulled past Pad.PULL, let go under Pad.LET); the left stick's press sprints; the sticks
## themselves are read with the keys (_read_keys). Its first press in a fight shuts the stage's banner as a key's does, a stick
## pushed past half way too. In the menus Godot's ui actions have the D-pad, the left stick and A; B is Esc, 보기 the map
const PAD_HOLD := 0.18; var _pad_b := -1.0   # (since when B is held in the air on the demon's wings, 1.107.0; -1: it is not)
func _pad_input(e: InputEvent) -> void:
	if e.device != pad_dev: pad_dev = e.device; pad_ps = Pad.is_ps(pad_dev)
	if e is InputEventJoypadMotion:
		var v: float = (e as InputEventJoypadMotion).axis_value; var ax: int = (e as InputEventJoypadMotion).axis
		if absf(v) > 0.5: _pad_turn(true)
		if ax == JOY_AXIS_TRIGGER_RIGHT or ax == JOY_AXIS_TRIGGER_LEFT:
			var was: bool = _pad_rt if ax == JOY_AXIS_TRIGGER_RIGHT else _pad_lt
			var held: bool = v > (Pad.LET if was else Pad.PULL)
			if held == was: return
			if ax == JOY_AXIS_TRIGGER_RIGHT: _pad_rt = held
			else: _pad_lt = held
			if state != "playing": return
			if ax == JOY_AXIS_TRIGGER_RIGHT:
				guns.trigger = held
				if held: guns.trigger_edge = true
			else: guns.ads_held = held
			if held and hudd.banner_quit: hudd.first_input()
		elif state == "playing" and absf(v) > 0.5 and hudd.banner_quit: hudd.first_input()
		return
	var b: int = (e as InputEventJoypadButton).button_index
	if not e.pressed:   # (what is held, A up and B down in the air, is read with the keys)
		if b == JOY_BUTTON_B and _pad_b >= 0.0:   # (in the air on wings of your own a quick press of B is the jab all the same, once it is let go)
			var quick := time - _pad_b < PAD_HOLD; _pad_b = -1.0
			if quick and state == "playing": press_key(KEY_V)
		return
	_pad_turn(true)
	match state:
		"war": war_ui.pad(b)
		"cutscene":
			if b in [JOY_BUTTON_A, JOY_BUTTON_B, JOY_BUTTON_START]: cut.press()
		"cont":   # (the continue screen, 1.80.0: A or START a coin, B 포기)
			if b == JOY_BUTTON_A or b == JOY_BUTTON_START: cont_use()
			elif b == JOY_BUTTON_B: cont_give_up()
		"watch":
			if b == JOY_BUTTON_START: pause_game()
			elif b == JOY_BUTTON_A: co.next()
		"playing":
			if hudd.banner_quit: hudd.first_input()
			if b == JOY_BUTTON_LEFT_STICK: pad_run = not pad_run; return
			if game.rm == null:
				if game.duel != null and b in [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER]: return
				if b in [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER]:
					var to := 1 if b == JOY_BUTTON_RIGHT_SHOULDER else -1
					if player.seat != null: world.airbase.raid.call_crew()   # (최종장1: the Singung's two, 1.110.0)
					elif zooming(): guns.lens.turn(to)
					else: guns.cycle(to)
					return
				if b == JOY_BUTTON_B and (player.jet_on or player.zero_g): return   # (the way down while you fly: held)
				if b == JOY_BUTTON_B and player.wings and not player.grounded: _pad_b = time; return   # (in the air on wings of your own: held, they shut and you drop; let go at once, the jab)
				if b == JOY_BUTTON_DPAD_RIGHT and enemies.animals.m != null: press_key(KEY_X); return   # (riding: get off)
				if b == JOY_BUTTON_RIGHT_STICK and player.may_duck: press_key(KEY_C); return   # (최종장2: crouched, 1.110.0)
				if b == JOY_BUTTON_RIGHT_STICK and enemies.turret != null: enemies.turret.press(); return   # (거대 룬 포탑, once yours: the jab stays on B, 1.102.0)
				for sk: String in my_skills():
					if b == skill_pad(sk): use_skill(sk); return
			var k: int = (Pad.REALM if game.rm != null else Pad.FIGHT).get(b, KEY_NONE)
			if k != KEY_NONE: press_key(k)
		_:
			if b == JOY_BUTTON_START and state != "paused": return
			var k: int = Pad.MENU.get(b, KEY_NONE)
			if k != KEY_NONE: press_key(k)

## the pad is (or is no longer) what was used last: its names in the hints, its rumble on the big events (Snd.buzz)
func _pad_turn(on: bool) -> void:
	if pad_on == on: return
	pad_on = on; Snd.pad = pad_dev if on else -1; ui.pad = on; ui.pad_ps = pad_ps

## a pad plugged in or out: the one in use gone, what it held let go and a fight paused (as the window losing the focus)
func _pad_link(dev: int, connected: bool) -> void:
	if connected or dev != pad_dev: return
	_pad_let_go(); _pad_turn(false); pad_dev = -1; pause_game()

## what the pad held let go (the fight left, the window's focus lost, the pad gone): its trigger, its aim, its sprint
func _pad_let_go() -> void:
	if _pad_rt: guns.trigger = false
	if _pad_lt: guns.ads_held = false
	_pad_rt = false; _pad_lt = false; pad_run = false; _pad_up = false; _pad_down = false; _pad_b = -1.0

## how to do it now, for the hints: "R 키로", "X 버튼으로" (the pad last used: its names), "□ 버튼으로" (a PlayStation pad)
const PRESS_KEY := {"wave": "N", "reload": "R", "map": "M", "ride": "E", "off": "X", "throw": "G", "pal": "T", "turret": "X", "melee": "V", "duck": "C"}
const PRESS_PAD := {"wave": JOY_BUTTON_DPAD_RIGHT, "reload": JOY_BUTTON_X, "map": JOY_BUTTON_BACK, "ride": JOY_BUTTON_DPAD_UP, "off": JOY_BUTTON_DPAD_RIGHT, "throw": JOY_BUTTON_Y, "pal": JOY_BUTTON_DPAD_LEFT, "turret": JOY_BUTTON_RIGHT_STICK, "melee": JOY_BUTTON_B, "duck": JOY_BUTTON_RIGHT_STICK}
func press_by(act: String) -> String:
	if Hud.SKILL.has(act):   # (the skills': by where you are)
		if not pad_on: return OS.get_keycode_string(skill_key(act)) + " 키로"
		var b := skill_pad(act); return (Pad.label(b, pad_ps) if b >= 0 else ("내린 뒤 십자 오른쪽 버튼" if skill_key(act) == KEY_B else "해독약을 쓴 뒤 십자 아래 버튼")) + "으로"
	return Pad.label(PRESS_PAD[act], pad_ps) + "으로" if pad_on else ("G" if act == "ride" and look_mode == "drag" else str(PRESS_KEY[act])) + " 키로"   # (E turns you where the mouse cannot be locked: a page within a page; G does it there, 1.107.0)

## a computer whose main pointer is a mouse or a touchpad (1.71.0, the owner's: a device used mostly with a mouse is a computer) whose touch
## screen a finger turned the fight to touch: a key or the mouse's button gives it back its own look, the pointer lock asked
## for again, what the fingers held let go and the picture's quality level as it was (the touch screen's went without the
## occlusion). The skill's "any physical key switches to keyboard mode and any touch switches back"; never where touch was
## known from the start (touch_start: a phone, a tablet, the phone app)
func _to_desk() -> void:
	look_mode = desk_look; guns.look_mode = desk_look; is_touch = false; ui.is_touch = false
	joy_id = -1; look_id = -1; fire_id = -1; joy = Vector2.ZERO; pad_sprint = false; btn_down.clear()
	guns.trigger = false; guns.ads_held = false; player.in_up = false; player.in_down = false
	for m in ["jump_id", "alt_id", "down_id"]: set_meta(m, -1)
	touch_ui.visible = false; apply_settings(); world.gfx_apply(world.gfx_level); request_lock()

## the D-pad steers by where the thumb is relative to its centre: 60 degrees for each arrow, the 30 between them for diagonals.
## Within PAD_DEAD of its radius of the centre, nothing: 0.18 since 1.71.0 (0.24 before; the skill's 0.15 to 0.2 for a stick),
## so a thumb resting on the middle stands still and a small push already walks. Each arrow is all or nothing, a pad's, so
## nothing is rescaled as a stick's range is
const PAD_DEAD := 0.18
static func pad_dir(d: Vector2, w: float) -> Vector2:
	if d.length() <= w * 0.5 * PAD_DEAD: return Vector2.ZERO
	var a := atan2(d.y, d.x); var q := roundf(a / (PI / 2)); var off := absf(a - q * PI / 2)
	return Vector2(roundf(cos(q * PI / 2)), roundf(sin(q * PI / 2))) if off < PI / 6 else Vector2(signf(d.x), signf(d.y))
func _pad_steer(p: Vector2) -> void:
	var r: Rect2 = _touch_rects().pad; joy = pad_dir(p - r.get_center(), r.size.x)

func _read_keys(dt := 0.0) -> void:
	if co.on() and state != "playing": co.still(dt); return   # (협동: a menu up, fallen, or looking on)
	var k := func(c: Key) -> float: return 1.0 if Input.is_physical_key_pressed(c) else 0.0
	player.in_f = k.call(KEY_W) - k.call(KEY_S) - joy.y
	player.in_s = k.call(KEY_D) - k.call(KEY_A) + joy.x
	# a game pad (1.71.0): the left stick walks (its deadzone a circle, the rest of the way from zero: Pad.stick), the right one
	# looks, given as the mouse's movement (so aiming slows it as it slows the mouse); A held flies up, B held down in a jetpack
	var pu := false; var pd := false
	if pad_dev >= 0:
		var ls := Pad.stick(Vector2(Input.get_joy_axis(pad_dev, JOY_AXIS_LEFT_X), Input.get_joy_axis(pad_dev, JOY_AXIS_LEFT_Y)))
		player.in_f -= ls.y; player.in_s += ls.x
		if pad_run and -ls.y < 0.3: pad_run = false   # (the sprint the stick's press began: over once you stop pushing forward)
		var lk := Pad.look(Vector2(Input.get_joy_axis(pad_dev, JOY_AXIS_RIGHT_X), Input.get_joy_axis(pad_dev, JOY_AXIS_RIGHT_Y)))
		if lk != Vector2.ZERO:
			var rad := 0.0021 * player.sens   # (the mouse's radians a pixel at its sensitivity: Player.update)
			player.look_dx += lk.x * dt / rad; player.look_dy += lk.y * dt / rad
		pu = Input.is_joy_button_pressed(pad_dev, JOY_BUTTON_A); pd = Input.is_joy_button_pressed(pad_dev, JOY_BUTTON_B) and (player.jet_on or player.zero_g or (player.wings and _pad_b >= 0.0 and time - _pad_b >= PAD_HOLD))
	if run_on and (player.in_f <= 0.3 or not bool(Store.settings.get("runToggle", false))): run_on = false   # (달리기 전환: over once you stop going forward, as the stick's press)
	player.in_run = (Input.is_physical_key_pressed(KEY_SHIFT) and not bool(Store.settings.get("runToggle", false))) or run_on or (look_mode == "touch" and pad_sprint) or pad_run
	player.in_turn = k.call(KEY_LEFT) - k.call(KEY_RIGHT) + ((k.call(KEY_Q) - k.call(KEY_E)) if look_mode == "drag" else 0.0)
	player.in_pitch = k.call(KEY_UP) - k.call(KEY_DOWN)
	var zm := 0.0   # (the elf's scope: in or out for as long as ＋ or －, a pad's shoulder or a finger's button is held; the press itself turned it a notch)
	if zooming():
		zm = maxf(k.call(KEY_EQUAL), k.call(KEY_KP_ADD)) - maxf(k.call(KEY_MINUS), k.call(KEY_KP_SUBTRACT)) + float(btn_down.has("zin")) - float(btn_down.has("zout"))
		if pad_dev >= 0: zm += float(Input.is_joy_button_pressed(pad_dev, JOY_BUTTON_RIGHT_SHOULDER)) - float(Input.is_joy_button_pressed(pad_dev, JOY_BUTTON_LEFT_SHOULDER))
	guns.lens.slide = clampf(zm, -1.0, 1.0)
	player.duck_held = player.may_duck and Input.is_physical_key_pressed(KEY_CTRL)
	if look_mode != "touch": player.in_up = Input.is_physical_key_pressed(KEY_SPACE) or pu; player.in_down = Input.is_physical_key_pressed(KEY_CTRL) or Input.is_physical_key_pressed(KEY_C) or pd
	else:   # (the touch buttons hold them as fingers do: the pad's only as it presses and lets go)
		if pu or _pad_up: player.in_up = pu
		if pd or _pad_down: player.in_down = pd
	_pad_up = pu; _pad_down = pd

# ---------------- the frame ----------------
## what you see of yourself after a step: the weapon posed, and from behind (View3) the hero moved to it, the weapon's place first
func _pose_you(dt: float) -> void:
	if state == "gameover" and game.result == "clear": return   # (won in this very step: View3.won takes it from here)
	v3.pick()
	if v3.k > 0.0: _gun_lens()
	_pose_gun(dt); v3.body(dt)

## a step's sound: yours by how far you have gone (Player.on_step), from behind each of the hero's own feet's
func step_sound() -> void:
	if Snd.quiet: return   # (바람걸음: your feet make no sound, WindWalk)
	if world.toy is ToyKitchen and (world.toy as ToyKitchen).step(player): return   # (5-1, 1.97.0: in the sink's water, on the cereal)
	Snd.play("step")
	if hudd.toy.wet_t > 0.0 and Store.is_toy(game.stage): Snd.toy("toy_squeak", 0.5, null, 0.9 + fmod(time * 7.3, 0.25))   # (soaked by a toy's water gun: your steps squeak)

var tick_ms := 0.0   # the frame's own work (not the drawing), averaged, for the performance figures
func tick(dt: float) -> void:
	var t0 := Time.get_ticks_usec()
	_tick(dt)
	player.feel_view(v3.cam if v3.up_now else cam)   # (the view's shake and kick on the picture only, now that the step is done: Player.feel_view)
	if _rise_t > 0.0:   # (up again with a coin: the view from where it lay back up to your eyes, 1.80.0)
		_rise_t = maxf(0.0, _rise_t - dt); var rk := smoothstep(0.0, 1.0, _rise_t / RISE_T)
		cam.position.y = lerpf(cam.position.y, _rise_from.x, rk); cam.rotation.z = lerpf(cam.rotation.z, _rise_from.y, rk)
	_steps += 1
	if _trig_let: _trig_let = false; guns.trigger = false   # (the click let go before this step: now that the step has seen it)
	tick_ms = lerpf(tick_ms, (Time.get_ticks_usec() - t0) / 1000.0, 0.1)

func _tick(dt: float) -> void:
	time += dt
	if game.rm != null and game.rm.cam == null: game.rm.cam = cam
	_read_keys(dt)
	if game.duel != null: game.duel.soft = look_mode == "touch" or pad_on or game.duel.easy(); game.duel.before(dt)   # (1-3: your quick step, and the view helped on to him, 1.107.0)
	player.update(dt, cam, time); v3.look(dt)   # (3인칭, 1.95.0: the camera put behind you, and your eye turned to what is under its crosshair)
	if world.toy: world.toy.update(dt, player)
	if world.wood: world.wood.update(dt, player)   # (stage 6-1: the wind path, the moonwell, the portals and the rest)
	if world.plain: world.plain.update(dt)   # (6-2: the landmarks' fires, smoke, turning crystals and falls)
	if world.road: world.road.update(dt, player)   # (6-A: the lava's swell, the seals)
	if world.altar: world.altar.update(dt, player)   # (6-B: the lava and its tide, the gates, the chains, the braziers, the ash)
	guns.update(dt); enemies.update(dt, time); proj.update(dt); loot.update(dt); game.update(dt); fx.update(dt)
	if world.toy is ToyKitchen: _sink()
	if state == "playing" and world.airbase == null: _coach(dt)
	var seen := guns.lens.focus(player.pos, cam)   # (you; through the elf's scope the place looked at)
	world.update_world(dt, time, seen.x, seen.z)
	if world.lab != null: world.lab.anim(dt, time)
	if player.jet_on:
		jet_puff_t -= dt
		if jet_puff_t <= 0.0:
			var jy := 0.42 if v3.up_now else 0.0   # (from behind: out of the pack on the hero's back)
			jet_puff_t = 0.05; fx.puff(Vector3(player.pos.x + sin(player.yaw) * 0.35, player.pos.y + 0.6 + jy, player.pos.z + cos(player.yaw) * 0.35), 1, 0.35, 0.35)
			fx.glow(Vector3(player.pos.x + sin(player.yaw) * 0.3, player.pos.y + 0.7 + jy, player.pos.z + cos(player.yaw) * 0.3), Vector3(0, -4, 0), 0.25, 0.25, 0.05, Color(1, 0.6, 0.25, 0.8), 0.0, 1.0)
	var an := enemies.animals; an.find_t -= dt   # what you could get on (E or the touch button), looked for a few times a second
	if an.find_t <= 0.0: an.find_t = 0.15; an.target = an.ride_find() if world.style.get("ride", false) else null

## 5-1's sink (SinkWater, 1.97.0): the toys and the thrown things that went into its water this step, and your own fall on the
## glass: the more of it the harder you fell, and your shoes squeak for a while after
func _sink() -> void:
	var w: SinkWater = (world.toy as ToyKitchen).water; w.watch(enemies.list, proj.list)
	if w.soak <= 0.0: return
	for i in 1 + roundi(2.0 * w.soak): hudd.toy.splash()
	w.soak = 0.0

## 최종장1's keys in the seat (1.110.0): R a fresh belt, F the Singung's two, E (G) down from it; what is for feet and guns does nothing. true: the key was the seat's
func seat_key(k: int) -> bool:
	match k:
		KEY_R: player.seat.want_reload()
		KEY_E, KEY_G: if k == KEY_G or look_mode != "drag": _ride()
		KEY_F: world.airbase.raid.call_crew()
		KEY_M: hint("지도 대신 오른쪽 위의 레이더를 보세요", 1.8)
		KEY_H, KEY_V, KEY_X, KEY_T, KEY_Z, KEY_SPACE, KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8, KEY_9: pass
		_: return false
	return true

## a realm battle's keys: R load, V the dagger, F the parry, Shift your people's step, Q (or G) a bomb, X the ultimate,
## B the rune altar while the round is being made ready. true: the key was the battle's
func realm_key(k: int) -> bool:
	var rm: Realm = game.rm
	match k:
		KEY_R: rm.press["reload"] = true
		KEY_V: rm.press["slash"] = true
		KEY_F: rm.press["parry"] = true
		KEY_SHIFT: rm.press["skill"] = true
		KEY_G: rm.press["bomb"] = true
		KEY_Q:
			if look_mode == "drag": return false   # (Q turns you there)
			rm.press["bomb"] = true
		KEY_X: rm.press["ult"] = true
		KEY_B: open_altar()
		KEY_TAB:   # (6-A, once you are down for good: the next one of the party still standing, to look on from; you stay your people, stage 6's law)
			if not rm.mode.looks_on(): return false
			rm.press["watch"] = true
		KEY_1, KEY_2, KEY_3, KEY_4:   # (...or that one of the party, in the peoples' order)
			if not rm.mode.looks_on(): return false
			rm.press["watch_%d" % (k - KEY_1)] = true
		_: return false
	return true

## a cutscene's frame: the world moves (lamps, the lab's monkey and beacons, the ship's airlock), the fight does not
func _cut_step(dt: float) -> void:
	time += dt; cut.update(dt); fx.update(dt)
	if world.korea != null and world.korea.war != null: world.korea.war.step(dt)   # (8-1's ending: the parade)
	world.update_world(dt, time, cam.global_position.x, cam.global_position.z)
	if world.lab != null: world.lab.anim(dt, time)
	if world.ship != null: world.ship.anim_door(dt)
	Snd.listener = cam.global_position; Snd.listener_yaw = cam.rotation.y

## the music (scripts/music.gd): stage 5's (the briefing's and the results' music box, the match's march and what it should
## follow: waiting to come back, under the bed, enemies about you, your shots and hurts, the last 30 seconds of the clock),
## stage 6's battles', stage 1's theme (your shots, your health, the enemies left), stage 5-3's waltz (living_for), stage 2's
## cabins and the horde (village_for, 1.94.0), stage 3's savanna (savanna_for, 1.96.0)
var _near_t := 0.0; var _near := 0
func music_ctx(dt: float) -> Dictionary:
	var st := "paused" if state == "cont" else state   # (the continue screen: the music held low as paused, the fight not over yet, 1.80.0)
	if game.rm != null and (st == "playing" or st == "paused" or st == "down" or st == "cutscene"):   # stage 6's team battles: their own music (on through 6-A's look over the road and its lords' names)
		var rc: Dictionary = game.rm.music(); rc.paused = st == "paused"
		if game.ended: rc.what = ""
		return rc
	if st == "brief" and ui.sel == Store.ST_ELF: return {"warm": "rt" if Realm.picked() == "siege" else "rf"}   # (its stems made ready on the web; on your own the wood's set too)
	if st == "brief" and ui.sel == Store.ST_ALTAR: return {"warm": "rt"}   # (6-B's battles: the tower's set, on your own too since 1.101.0)
	if st == "brief" and ui.sel == Store.ST_PLAIN and game.rm != null: return {"warm": game.rm.mode.music_set()}
	if st == "brief" and ui.sel == 14: return {"warm": "queen"}   # (4-2: the queen bee's ways' own, QueenMusic)
	var fc = final_for(st, ui.sel, game.stage, world.airbase != null or world.field != null, game.ended and not game.cont_on, game.result == "clear")
	if fc != null:
		if fc.get("what", "") == "final": fc.mood = world.airbase.raid.mood() if world.airbase.raid != null else 0.0; fc.film = cut.final_at()
		elif fc.get("what", "") == "final2":
			var closing := cut.field_film != null and cut.field_film.which == "close"; fc.mood = world.field.fight.mood() if world.field.fight != null else 0.0; fc.film = -1.0 if closing else cut.final_at()
			if fc.end == "won" and state == "playing": fc.end = "wait"      # (its song is laid on the ending's film, which comes as the banner has been read)
		return fc
	if st == "brief" and (ui.sel == Store.ST_KOREA or ui.sel == Store.ST_PALACE): return {"warm": "war"}
	if warring(): return war_ui.music(state != "war")   # (stage 8: 1.117.0)
	if ui.in_stage or state == "gameover": if game.stage == Store.ST_PALACE: return palace_music(st)   # (8-1: the same war's songs)
	var lc = living_for(state, ui.sel, game.stage, game.ended, game.result == "clear", _living_music())
	if lc != null: return lc
	var yc = yard_for(st, ui.sel, game.stage, world.toy != null, game.ended and not game.cont_on)
	if yc != null: return yc
	var vc = village_for(st, ui.sel, game.stage, world.toy != null, game.ended and not game.cont_on)
	if vc != null:
		if vc.get("what", "") == "village": vc.merge(_village_music(dt))
		return vc
	var sc = savanna_for(st, ui.sel, game.stage, world.toy != null, game.ended and not game.cont_on, game.result == "clear")
	if sc != null:
		if sc.get("what", "") == "savanna": sc.merge(_savanna_music(dt))
		return sc
	if world.toy == null or (st != "playing" and st != "paused"): return music_for(st, world.toy != null, null, false, Vector3.ZERO, false, 0, 0, 0.0)
	_near_t -= dt
	if _near_t <= 0.0:
		_near_t = 0.3; _near = 0
		for e in enemies.list:   # (a team match's are all theirs and all fighting; the sweep's count once they are after you)
			if e.alive and (game.tm != null or e.alert) and Vector2(e.pos.x - player.pos.x, e.pos.z - player.pos.z).length() < 20.0: _near += 1
	return music_for(st, true, game.tm, game.ended and not game.cont_on, player.pos, player.out, _near, guns.shots, player.hp)

## 최종장's music (FinalMusic, 1.110.0): made ready in the briefing; its film's own, then the fight's by how pressed the base is, on
## to the end's, which plays out under the result sheet. null: not the final chapter's to say
static func final_for(st: String, sel: int, stage: int, there: bool, ended: bool, won: bool):
	var of := {Store.ST_FINAL: "final", Store.ST_FINAL2: "final2"}
	if st == "brief": return {"warm": of[sel]} if of.has(sel) else null
	if not of.has(stage) or not there or not (st in ["playing", "paused", "down", "cutscene", "gameover"]): return null
	return {"what": of[stage], "paused": st == "paused", "end": ("won" if won else "lost") if ended or st == "gameover" else ""}

## stage 1's theme (scripts/music.gd): made ready in the briefing; from the helicopter's landing to the end (gone as the stage is
## won), an ordinary song (1.51.0, the owner's): nothing of the fight is told it. null: not stage 1's to say
static func yard_for(st: String, sel: int, stage: int, toy: bool, ended: bool):
	if st == "brief": return {"warm": "yard"} if sel == 1 else null
	if stage != 1 or toy or not (st == "playing" or st == "paused" or st == "down" or st == "cutscene"): return null
	if ended: return {}
	return {"what": "yard", "paused": st == "paused"}

## stage 2's music (scripts/music.gd's village set, 1.94.0, the owner's guide): made ready in the briefing; the cabins' night and
## the horde while you play, told how near they are (_village_music); gone as the stage is won or lost. null: not stage 2's to say
static func village_for(st: String, sel: int, stage: int, toy: bool, ended: bool):
	if st == "brief": return {"warm": "village"} if Store.undead(sel) else null   # (2-1's too, 1.102.0: the same horde, by day; and 2-N's)
	if not Store.undead(stage) or toy or not (st == "playing" or st == "paused" or st == "down" or st == "cutscene"): return null
	if ended: return {}
	return {"what": "village", "paused": st == "paused"}

## what the village tells its music, looked over five times a second: how many woken ones are within 12 m, how far the nearest
## that counts is, your shots, and whether it has come to the worst (the guide's broken barricade): you are infected or
## poisoned, or village_now says so
var _vil_t := 0.0; var _vil := {}
func _village_music(dt: float) -> Dictionary:
	_vil_t -= dt
	if _vil_t <= 0.0 or _vil.is_empty(): _vil_t = 0.2; _vil = world.rampart.horde.near_you() if world.rampart != null else enemies.colossus.near_you() if enemies.colossus != null else village_now(enemies.list, player.pos, world.village.huts if world.village != null else [], game.boss)   # (2-1: how it stands at the wall; 2-2: the giant and the dead round him, 1.102.0)
	return {"close": _vil.close, "dist": _vil.dist, "breach": bool(_vil.worst) or game.infected or game.poison_t > 0.0, "shots": guns.shots}

## the zombies about you. close: the woken within 12 m; dist: to the nearest one woken, or unaware but within 12 m (INF: none);
## worst: eight woken within 8 m, a woken one in the cabin you are in, or the giant raging within 25 m
static func village_now(list: Array, at: Vector3, huts: Array, boss) -> Dictionary:
	var hut = null; var close := 0; var tight := 0; var near := INF; var inside := false
	for h: Dictionary in huts:
		if _in_hut(h, at): hut = h; break
	for e in list:
		if not e.alive or e.downed: continue
		var d := Vector2(e.pos.x - at.x, e.pos.z - at.z).length()
		if e.alert or d < 12.0: near = minf(near, d)
		if not e.alert: continue
		if d < 12.0: close += 1
		if d < 8.0: tight += 1
		if hut != null and d < 12.0 and not inside: inside = _in_hut(hut, e.pos)
	var giant: bool = boss != null and boss.alive and boss.alert and boss.rage and Vector2(boss.pos.x - at.x, boss.pos.z - at.z).length() < 25.0
	return {"close": close, "dist": near, "worst": tight >= 8 or inside or giant}

static func _in_hut(h: Dictionary, p: Vector3) -> bool:
	var dx: float = p.x - float(h.x); var dz: float = p.z - float(h.z); var c := cos(float(h.yaw)); var s := sin(float(h.yaw))
	return absf(dx * c - dz * s) < float(h.W) * 0.5 and absf(dx * s + dz * c) < float(h.D) * 0.5

## the savanna's song (scripts/music.gd's savanna, 1.96.0, the owner's guide) in the three stages with the animals: 3 (the lab), 3-1
## (the safari) and 3-2 (the lab in turns): made ready in the briefing; all through the stage, told what is after you and what you
## could ride (_savanna_music); won, on over the last scene; lost or left, gone. null: not theirs to say
const SAVANNA := [3, 7, 8]
static func savanna_for(st: String, sel: int, stage: int, toy: bool, ended: bool, won: bool):
	if st == "brief": return {"warm": "savanna"} if sel in SAVANNA else null
	if not (stage in SAVANNA) or toy or not (st == "playing" or st == "paused" or st == "down" or st == "cutscene"): return null
	if ended and not won: return {}
	return {"what": "savanna", "paused": st == "paused", "won": ended and won}

## what the animals tell their music, looked over five times a second (savanna_now), with the stampede, the one under you and how
## many have let you on their backs
var _sav_t := 0.0; var _sav := {}
func _savanna_music(dt: float) -> Dictionary:
	_sav_t -= dt
	if _sav_t <= 0.0 or _sav.is_empty(): _sav_t = 0.2; _sav = savanna_now(enemies.list, player.pos, bool(_sav.get("threat", false)), game.boss, enemies.animals.ride_ok)
	return {"threat": _sav.threat, "close": _sav.close, "boss": _sav.boss, "gentle": _sav.gentle, "siege": world.safari != null and world.safari.stampede, "riding": enemies.animals.m != null, "tamed": game.calm}

## the animals about you. threat: one is after you within 22 m (28 while one already was: on), or at a charge within 40; close: how many
## of them are within 12 m; boss: the great gorilla awake within 45 m; gentle: metres to the nearest you could get onto (can: Animals.ride_ok;
## INF: none). A zebra is nobody's danger, nor one you have ridden
static func savanna_now(list: Array, at: Vector3, on: bool, boss, can: Callable) -> Dictionary:
	var close := 0; var threat := false; var gentle := INF; var reach := 28.0 if on else 22.0
	for e in list:
		if not e.alive or e.downed or not e.animal: continue
		var d := Vector2(e.pos.x - at.x, e.pos.z - at.z).length()
		if can.call(e): gentle = minf(gentle, d)
		if e.caged or e.release_t > 0.0 or e.type == "zebra" or e.tamed or e.ridden or not (e.angry or e.fury): continue
		if d < 12.0: close += 1
		if d < reach or (d < 40.0 and (e.state == "charge" or e.bs in ["aim", "rush", "run"])): threat = true
	var great: bool = boss != null and boss.alive and boss.animal and not boss.caged and boss.angry and Vector2(boss.pos.x - at.x, boss.pos.z - at.z).length() < 45.0
	return {"threat": threat or great, "close": close, "boss": great, "gentle": gentle}

## stage 5-3's waltz (scripts/music.gd's living set, 1.90.0, the owner's guide §7.5): the briefing's music box (l_lobby; the
## sets made ready on the web), the set itself in play (held while paused and on the continue screen; running down once the
## room is cleared), the music box again on the results (the clock's seven strokes first, won before seven) and once the fall
## stands. l: the room's word (ToyLiving.music, with your shots and health). null: not stage 5-3's to say
static func living_for(st: String, sel: int, stage: int, ended: bool, won: bool, l: Dictionary):
	if st == "brief": return {"what": "lobby", "lobby": "l_lobby", "warm": "living"} if sel == Store.ST_TOY_LIVING else null
	if stage != Store.ST_TOY_LIVING: return null
	if st == "gameover": return {"what": "lobby", "lobby": "l_lobby", "strike": won and not bool(l.get("seven", false))}
	if not (st == "playing" or st == "paused" or st == "down" or st == "cutscene" or st == "cont"): return {}
	if ended and not won and st != "cont": return {"what": "lobby", "lobby": "l_lobby"}   # (the fall stands: the music box, on into the results)
	var c := {"what": "living", "hold": st == "paused" or st == "cont", "clear": ended and won}
	c.merge(l)
	return c

## 8-1's music (1.117.0): the war's own songs (WarMusic). Outside and through his halls "open", its second layer as they come at you; "turn"
## once he has fled up to the deck; "win" from his fall on, over the land and under the result sheet. Fallen: none
func palace_music(st: String) -> Dictionary:
	if st == "gameover" and game.result != "clear" or st == "down" or not (st in ["playing", "paused", "cutscene", "gameover"]): return {"what": "war", "cue": ""}
	var c := "win" if game.ended else "open"; var more := 0.0
	if world.palace != null and not game.ended:
		c = "turn" if world.palace.phase == "deck" else "open"; var n := 0
		for e in enemies.list: if e.alive and e.alert: n += 1
		more = clampf(n / 5.0, 0.0, 1.0)
	return {"what": "war", "cue": c, "more": more, "bombs": world.korea.war.bombs if world.korea != null and world.korea.war != null else 0, "paused": st == "paused"}

## what the living room tells its music (ToyLiving.music), and your shots and health (the march's heat): {} elsewhere
func _living_music() -> Dictionary:
	if not (world.toy is ToyLiving): return {}
	var l: Dictionary = (world.toy as ToyLiving).music(player, enemies.list)
	l.shots = guns.shots; l.hp = player.hp
	return l

static func music_for(st: String, toy: bool, tm, ended: bool, pos: Vector3, out: bool, near: int, shots: int, hp: float) -> Dictionary:
	if not toy: return {}
	if st == "brief" or st == "gameover": return {"what": "lobby"}
	if st != "playing" and st != "paused": return {}
	var ot := false
	if tm != null and not ended:
		var tl: float = tm.mode.time_left
		ot = (tl > 0.0 and tl <= Music.OT_AT) or tm.mode.get("overtime") == true   # (only the escort has an overtime: the others have no such word)
	return {"what": "march", "paused": st == "paused", "spawn": out, "bed": ToyRoom.hiding(pos), "near": near, "shots": shots, "hp": hp, "ot": ot, "teams": tm != null}

var hold := false
const HELD := 40.0
var _high := 0.0
func _process(delta: float) -> void:
	var cpu0 := Time.get_ticks_usec()   # (the frame's own work, as the browser game's readout counts it)
	_errors_check()
	if Renderer.prove(delta, get_viewport()): get_tree().quit(); return   # (the light way shows nothing on this computer: started again in the fine one)
	Music.update(minf(delta, 0.1), music_ctx(minf(delta, 0.1)), delta if OS.has_feature("movie") else -1.0)   # (written to a film, the sound goes by the film's frames, not by the clock: 1.117.0)
	if not is_touch and (state == "playing" and not hold or state == "war"):   # (a fight held still, for a picture of it, says nothing of the computer)
		world.govern(delta, gpu_time())   # (the browser game's ladder runs while you play)
		if not Gfx.fplus and _high < HELD:   # (drawn the light way, 1.105.0: 매우 높음 held so long, and this computer can have the fine one)
			_high = _high + delta if world.gfx_level >= 6 else 0.0
			if _high >= HELD: Renderer.climbed()
	if game.rehearsal != null: game.rehearsal.step(); ui.making(game.rehearsal.share())
	enemies.esh = Finest.ESH if Finest.on else float(Enemies.ESH[world.gfx_level]); enemies.gfx = world.gfx_level - world.gfx_under   # (how far enemies still cast the moon's shadow, by the quality level; and the level itself)
	var dt := minf(delta, 0.1 if co.on() else 0.05)   # (협동: a slow frame falls behind the others the less)
	if co.on(): Coop.crew.step(dt)
	elif co.camp != null: co.camp.step(dt)   # (all of us in the 내무반, 1.118.0)
	if state == "playing":
		if look_mode == "lock":
			var locked := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and (not OS.has_feature("web") or web_locked)
			if locked: ever_locked = true; lock_wait = -1.0
			elif lock_wait > 0.0:
				lock_wait -= dt
				if lock_wait <= 0.0:
					if not ever_locked: look_mode = "drag"; guns.look_mode = "drag"; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; hint("마우스 잠금이 막혀 있어 마우스 이동으로 조준합니다 · Q/E로 회전", 5.0)
					else: pause_game("마우스 잠금을 다시 켜지 못했습니다. 잠시 후 계속하기를 눌러 주세요.")
			elif ever_locked and lock_wait < 0.0: pause_game()  # Esc let the pointer go
		if state == "playing" and not hold:
			tick(dt); _pose_you(dt); Snd.listener = cam.global_position; Snd.listener_yaw = vcam.rotation.y
			hudd.update(dt); reward.update(dt); hud.queue_redraw()
			if touch_ui.visible: touch_ui.queue_redraw()   # the pills come and go with what is happening
	elif co.on() and state in CoopPlay.LIVE:
		co.live_on(dt)
	elif state == "cutscene":
		_cut_step(dt)
	elif state == "war":
		if not hold: _war_step(dt)
	elif state == "ask":
		_ask_step(dt)
	elif state == "cont":
		_cont_step(dt)
	elif state == "down":
		_fallen_step(dt); game.result_tick(dt)
	elif state == "gameover" and game.result != "clear":
		_fallen_step(dt)
	elif state == "gameover" and world.korea != null: _after_war(dt)   # (8-1 won: the land, its war over)
	elif state == "shot":
		world.update_world(dt, time, cam.position.x, cam.position.z)
	elif state != "paused":
		time += dt; menu_t += dt * 0.04
		# behind the menu the camera circles the yard; behind the 초기화면 it stands before the crane (title_view: 1.75.0), and
		# between the two it glides (CAM_GLIDE; at once with 움직임 줄이기)
		var hill := world.airbase != null or world.field != null; var orbit := 58.0 if world.toy else (74.0 if hill else 42.0); var oh := 34.0 if world.toy or hill else 16.0   # the toy room is seen from higher up, the gun's hill of 최종장1 too (1.110.0)
		var circle := Transform3D(Basis.IDENTITY, Vector3(cos(menu_t) * orbit, oh + sin(menu_t * 2.0) * 2.0, sin(menu_t) * orbit)).looking_at(Vector3(0, 6 if world.toy else (17 if hill else 3), 0), Vector3.UP)
		if world.airbase != null: world.airbase.idle(dt)   # (what burns goes on burning, 1.110.0)
		if world.field != null: world.field.idle(dt)
		if world.palace != null: circle = Transform3D(Basis.IDENTITY, Vector3(sin(menu_t * 0.5) * 230.0, 70.0, 300.0 + cos(menu_t * 0.5) * 30.0)).looking_at(Vector3(0, 170, -100), Vector3.UP)   # (8-1: its whole front, from over the square)
		elif world.barracks != null: circle = Transform3D(Basis.IDENTITY, Vector3(sin(menu_t) * 1.2, 1.9, 13.0)).looking_at(Vector3(sin(menu_t) * -1.5, 1.4, -6.0), Vector3.UP)   # (8-2: down the room)
		var hook: Vector3 = world.title_hook(); var at_title := (ui.cur == "title" or (ui.cur == "account" and ui.title_login)) and is_finite(hook.x)
		if at_title != cam_title: cam_title = at_title; cam_from = cam.transform; cam_k = 0.0
		cam_k = 1.0 if calm_ui else minf(1.0, cam_k + dt / CAM_GLIDE)
		var goal := title_view(hook) if at_title else circle; var glide := smoothstep(0.0, 1.0, cam_k)
		cam.fov = base_fov; cam.transform = goal if cam_k >= 1.0 else cam_from.interpolate_with(goal, glide)
		ui.title_settle = glide if at_title else 0.0
		ui.title_hook = cam.unproject_position(hook) if at_title and not cam.is_position_behind(hook) else Vector2.INF   # (where the ropes go up to)
		world.title_buzz = at_title and not calm_ui and flash_k >= 1.0   # (the lamps' hum; not with 번쩍임 줄이기)
		world.update_world(dt, time, cam.position.x * (1.0 if at_title else 0.5), cam.position.z * (1.0 if at_title else 0.5))
		# the customisation screen: the gun you are fitting out turns slowly beside the sheet (on a screen wide enough to have a beside)
		var cu: bool = ui.cur == "custom" and hud.size.x >= 980.0
		for id in gun_models: (gun_models[id] as Node3D).visible = cu and id == ui.cu_gun
		for id in toy_models: (toy_models[id] as Node3D).visible = false
		ruler.visible = false; (hammer.root as Node3D).visible = false; flash.visible = false; needle.visible = false
		for k in throw_models: (throw_models[k] as Node3D).visible = false
		if saber != null: saber.hide()
		if gun_smoke != null and not gun_smoke.p.is_empty(): gun_smoke.clear()
		if cu_light == null: cu_light = OmniLight3D.new(); cu_light.omni_range = 4.0; cu_light.light_energy = 0.9; cu_light.light_color = Color(1.0, 0.96, 0.9); cam.add_child(cu_light)
		cu_light.visible = cu
		view.visible = cu
		if cu:
			cu_ang += dt * 0.45; var lz: bool = ui.cu_gun == "laser"; var mz: float = LaserArt.MUZZLE_Z if lz else GunModels.MUZZLE[ui.cu_gun][0]
			if lz: FarArt.laser_hands(gun_models.laser, false)   # (응애's rifle, here for the elf's scope alone)
			else: gm_models.apply_look(ui.cu_gun, Custom.setup(ui.cu_gun)); gm_models.show_hands(ui.cu_gun, false); gm_models.rest(ui.cu_gun)   # (at rest, whatever it was doing when the fight ended)
			var dist := 0.55 + absf(mz) * 0.9; var hw := tan(deg_to_rad(cam.fov) / 2.0) * dist * hud.size.x / maxf(1.0, hud.size.y)
			var bas := Basis(Vector3.UP, cu_ang); var mid := Vector3(0, 0, mz / 2.0 + 0.12)
			view.rotation = Vector3(0, cu_ang, 0); view.position = Vector3(-hw * (0.5 + 310.0 / hud.size.x), 0.02, -dist) - bas * mid
			cu_light.position = Vector3(-hw * (0.5 + 310.0 / hud.size.x) + 0.3, 0.5, -dist + 0.7)
	if state == "gameover" and game.result == "clear" and world.korea == null: v3.won(dt, hud.size, (ui.screens["over"].get_meta("panel") as Control).size.x)
	v3.pick(); if v3.k <= 0.0 or state in ["down", "cont", "gameover"]: _gun_lens()   # (from behind it was set before the hands were: _pose_you)
	cloak.update(self, dt)
	HpBar.face_all(get_tree(), vcam, 0.0 if state == "paused" or hold else dt)   # (the health bars turned to you, once everything has moved)
	cut.tick_fade(dt)
	_perf_frame(delta, (Time.get_ticks_usec() - cpu0) / 1000.0)

## the gun is drawn as if through a lens of its own at the hip's angle of view, as the browser game draws it with a camera of
## its own: the world zooms when you aim, the gun in your hands does not, so it covers no more of the target than at the hip.
## A squeeze across the view (not along it) does that: what the zoom makes bigger is made as much smaller again
func _gun_lens() -> void: v3.lens(tan(deg_to_rad(cam.fov) * 0.5) / tan(deg_to_rad(base_fov) * 0.5))   # (from behind it is in the hero's hands: View3)

## the game gone to the background (another window in front, the phone's home button): the fight paused (and what is held let
## go, _set_state), every sound and the music silent until it is back (1.74.0, the skill: the web's hidden tab has the browser's
## own watch, Snd's), the save written as it stands (inside a stage: what you came in with, Store.stored)
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST: Renderer.left()
	elif what == NOTIFICATION_EXIT_TREE: Gfx.wait_looks(get_parent() == get_tree().root)
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		pause_game(); cont_hold = true   # (the continue screen's count holds while the game is away, 1.80.0)
		if not OS.has_feature("web"): Snd.away(true)
		if what == NOTIFICATION_APPLICATION_PAUSED and Store.save.size() > 0: Store.persist()
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN or what == NOTIFICATION_WM_WINDOW_FOCUS_IN or what == NOTIFICATION_APPLICATION_RESUMED:
		cont_hold = false
		if ui != null: ui.coins_wake()   # (back from the payment page: the coin order looked at now, 1.86.0)
		if world != null: world.gfx_aim(_paced())
		if not OS.has_feature("web"): Snd.away(false)
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST: _back()

## the error card (1.74.0): the errors ErrorWatch caught since the last frame, shown over whatever is on: a fight paused under it
var _err_seen := 0
func _errors_check() -> void:
	if ErrorWatch.count == _err_seen or ui == null: return
	_err_seen = ErrorWatch.count; var errs := ErrorWatch.take()
	if errs.is_empty(): return
	if state == "playing": pause_game()
	var where := "%s · 스테이지 %s · 이번 판 %.0f초" % [state, Store.STAGE_TAG.get(game.stage, str(game.stage)), float(game.stats.get("time", 0.0))] if ui.in_stage else state
	ui.show_error(errs, str(ProjectSettings.get_setting("application/config/version", "")), where)
## the card's ways on: 계속하기 (closed: back to the pause, or wherever it was), 다시 시도 (the stage's briefing again, as 다시 도전),
## 메인 메뉴로 (out of a fight as 작전 포기 leaves it: the bag as you came in, the save as it last was)
func _error_action(what: String) -> void:
	match what:
		"go": ui.close_sub()
		"again":
			if not ui.in_stage: ui.close_sub(); return
			var st := game.stage; ui.back_stack.clear(); ui.do_quit.call(); ui.do_again.call(st)
		"menu":
			ui.back_stack.clear()
			if ui.in_stage: ui.do_quit.call()
			else: to_menu()
## the storage refusing what is written (Store.failing), or taking it again: said on the menus until it is fixed
func _storage_said(failing: bool) -> void:
	if ui == null: return
	if failing: ui.notice("저장 공간에 쓸 수 없어 진행 상황이 저장되지 않고 있습니다 · 브라우저의 비공개 창이나 꽉 찬 저장 공간을 확인해 주세요", 0.0, true)
	else: ui.notice("다시 저장됩니다", 3.0)

## a script error on purpose (the "qa error" command, the checks): the card should show, the game run on, the save stay as it was
static func qa_error() -> void:
	var nothing = null
	nothing.call("no_such_thing")

## the 전체 화면 setting (a computer's: Windows, Linux; F11 and Alt+Enter turn it too): the whole screen, or a window as big as
## the screen. The web's own (the browser's F11, a phone's) is the browser's to give
func _apply_full() -> void:
	if OS.has_feature("web") or OS.has_feature("mobile") or DisplayServer.get_name() == "headless": return
	var want := bool(Store.settings.get("full", false)); var full := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	if want != full: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if want else DisplayServer.WINDOW_MODE_MAXIMIZED)

## (1.105.0) a computer's 수직 동기화 (a frame shown whole, at the screen's own beat, or as soon as it is done) and 프레임 제한 (so many
## a second at most: a laptop runs cooler), and the frames a second the quality ladder is to aim at with them
const VSYNC := {"on": DisplayServer.VSYNC_ENABLED, "off": DisplayServer.VSYNC_DISABLED, "adaptive": DisplayServer.VSYNC_ADAPTIVE}
func _apply_pace() -> void:
	if not Ui.can_full() or DisplayServer.get_name() == "headless": return
	var vs := str(Store.settings.get("vsync", "on")); var cap := int(str(Store.settings.get("fpsCap", "0")))
	if DisplayServer.window_get_vsync_mode() != VSYNC[vs]: DisplayServer.window_set_vsync_mode(VSYNC[vs])
	Engine.max_fps = cap; world.gfx_aim(_paced())
## (1.110.0) what 자동 and 프레임 우선 go by, with the settings and the screen as they are now: asked again as a setting changes, as
## the window changes its size or is come back to, and as a sortie begins (it may be on another monitor by then)
var hz_is := 0.0   # (a check's own monitor)
func _paced() -> float:
	if not Ui.can_full() or (DisplayServer.get_name() == "headless" and hz_is <= 0.0): return 60.0
	return pace(int(str(Store.settings.get("fpsCap", "0"))), str(Store.settings.get("vsync", "on")) != "off", hz_is if hz_is > 0.0 else DisplayServer.screen_get_refresh_rate(), str(Store.settings.gfx) == "fast")
## 자동 60 frames a second, 프레임 우선 as many as the monitor shows (hz; 60 where it does not say), and neither more than the
## player's own limit, nor, shown at the screen's beat, than the screen
static func pace(cap: int, synced: bool, hz: float, first := false) -> float:
	var p := hz if first and hz >= 20.0 else 60.0
	if cap > 0: p = minf(p, cap)
	if synced and hz >= 20.0: p = minf(p, hz)   # (a television's 50, a tablet's 40: no faster than its screen)
	return p

## a phone's page units: its screen's density over Android's 160 dpi (420 dpi: 2.625, what its browser calls the pixel ratio)
static func phone_ratio(dpi: int) -> float: return clampf(dpi / 160.0, 1.0, 4.0)

## the phone's back button (or gesture), as Esc: in a fight the pause; the map, a screen opened from another, the pause
## itself closed; the briefing and the results back to the menu; from the menu itself, out of the app
static func back_action(st: String, cur: String, has_back: bool) -> String:
	match st:
		"cutscene": return "skip"
		"playing", "war": return "pause"
		"cont": return "give_up"   # (the continue screen's 포기, as Esc: 1.80.0)
		"paused":
			if cur == "map": return "close_map"
			return "close" if has_back else "resume"
	if has_back: return "close"
	if st == "brief" or st == "gameover": return "menu"
	if st == "menu": return "quit" if cur == "title" else "title"   # (the 메인메뉴 goes back to the 초기화면, and that leaves the app: 1.68.0)
	return "none"

func _back() -> void:
	if ui == null: return
	match back_action(state, ui.cur, not ui.back_stack.is_empty()):
		"skip": cut.press()
		"pause": pause_game()
		"give_up": cont_give_up()
		"close_map": close_map()
		"close": ui.back()
		"resume": resume_game()
		"menu": ui.do_menu.call()
		"title": to_title()
		"quit": get_tree().quit()

# ---------------- a door for the browser tests: window.__yarr("command") returns a small object ----------------
## the web: the page tells when it takes or lets go of the pointer, once each time, instead of being asked every frame
func _watch_lock() -> void:
	if not OS.has_feature("web"): return
	_lock_cb = JavaScriptBridge.create_callback(func(_a: Array) -> void: web_locked = bool(JavaScriptBridge.eval("!!document.pointerLockElement")))
	var doc = JavaScriptBridge.get_interface("document")
	if doc == null: return
	doc.addEventListener("pointerlockchange", _lock_cb); doc.addEventListener("pointerlockerror", _lock_cb)
	web_locked = bool(JavaScriptBridge.eval("!!document.pointerLockElement"))

func _bridge() -> void:
	if not OS.has_feature("web"): return
	JavaScriptBridge.eval("window.__godotReady = true; var st = document.getElementById('st'); if (st) st.remove();")
	# the door itself only on a page opened for the tests (?qa=1): the game's commands set developer mode and 무적 without its
	# password, the money and the progress (1.76.1, the review's B-1: open on the released page to anyone's browser console)
	if not bool(JavaScriptBridge.eval("/[?&]qa=1(&|$)/.test(location.search)")): return
	_js_cb = JavaScriptBridge.create_callback(_on_js)
	JavaScriptBridge.get_interface("window").__yarrCall = _js_cb
	JavaScriptBridge.eval("window.__yarr = (c) => { window.__yarrOut = 'null'; window.__yarrCall(c); return JSON.parse(window.__yarrOut); };")

func _on_js(args: Array) -> void:
	JavaScriptBridge.eval("window.__yarrOut = %s" % JSON.stringify(JSON.stringify(command(str(args[0])))))

func command(line: String) -> Dictionary:
	var a := line.split(" ")
	match a[0]:
		"start":   # straight into a stage, mouse aim without the pointer lock
			if a.size() > 1 and StagePack.wants(int(a[1])): ui.sel = int(a[1]); ui.pack_ui.asks(ui.sel, command.bind(line)); return {"getting": true}   # (최종장, stage 8 and 2-2 on the web: begun once its files are there, 1.110.0, 1.117.0)
			cut.end_film(); ui.sel = int(a[1]) if a.size() > 1 else 1; state = "brief"; ui.open_brief(ui.sel); ui._deploy(); ever_locked = false; lock_wait = -1.0
			if not (a.size() > 2 and a[2] == "intro"): cut.skip(); cut.set_fade(0.0, 0.0)
			if look_mode == "lock": look_mode = "drag"; guns.look_mode = "drag"
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		"menu": to_menu(); menu_t = float(a[1]) if a.size() > 1 else menu_t
		"title": to_title()
		"qa":   # QA hooks (1.74.0): 'qa error' throws a script error on purpose (the error card); answers whether it showed
			if a.size() > 1 and a[1] == "error": (func() -> void: qa_error()).call_deferred()
			return {"errors": ErrorWatch.count, "screen": ui.cur}
		"mode":   # 이지모드 or 하드모드 ('mode easy', 'mode hard'), as the 초기화면's boxes choose it; answers the mode and what it turns on
			if a.size() > 1: Store.set_mode(a[1]); apply_settings()
			return {"mode": Store.mode(), "auto_fire": guns.auto_fire, "corpse_shot": guns.corpse_shot, "screen": ui.cur, "easy_only": Store.easy_only, "touch": is_touch}
		"screen": ui.shop_ctx = ui.sel; ui.open_sub(a[1])
		"select": ui.sel = int(a[1]); ui.page_to(ui.sel); ui.refresh_menu()
		"brief": state = "brief"; ui.open_brief(int(a[1]))
		"back": ui.back()
		"pause": pause_game()
		"map": open_map(a[1] if a.size() > 1 else "play")
		"mapclose": close_map()
		"skip": cut.skip()
		"dialog": ui.open_dialog(a[1])
		"mailaddr": ui.mail_in.text = a[1] if a.size() > 1 else ""; Store.settings.mailTo = ui.mail_in.text
		"mail": (ui._copy_mail() if a[1] == "copy" else ui._send_mail(a[1]))
		"resume": resume_game()
		"money": Store.save.money = int(a[1]); Store.persist(); ui.refresh_menu()
		"toymode": Store.settings.toyMode = a[1] if a.size() > 1 else "sweep"   # stage 5's mode: sweep, rush, escort, freeze
		"realmmode":   # stage 6-1's battle (solo, sanctum, siege) and, after it, your people
			Store.settings.realmMode = a[1] if a.size() > 1 else "solo"
			if a.size() > 2: Store.settings.realmRace = a[2]
		"realm":   # stage 6-1's battle: how it stands; "realm auto": your fighter plays itself too (the pictures, the speed checks)
			if game.rm == null: return {"rm": false}
			if a.size() > 1 and a[1] == "auto": game.rm.auto = true
			var rs: Dictionary = game.rm.mode.state(); rs.fighters = game.rm.all.size(); rs.shots = game.rm.kit.shots.size(); rs.fields = game.rm.kit.fields.size()
			return rs
		"tmc":   # stage 5's team mode: one of the mode's own commands for the tests and pictures
			if game.tm == null: return {"tm": false}
			return game.tm.mode.cmd(Array(a.slice(1)))
		"tm":   # stage 5's team mode: the two sides and the mode's own state
			if game.tm == null: return {"tm": false}
			var T: ToyMatch = game.tm
			return {"tm": true, "mode": T.key, "allies": T.allies.size(), "them": T.units("them").size(), "queue": T.queue.size(), "score": T.score, "down": T.down_t, "out": player.out,
				"pos": [player.pos.x, player.pos.y, player.pos.z], "hp": player.hp, "gun": guns.cur, "lock": guns.lock_to, "ended": game.ended, "result": game.result, "money": Store.save.money, "state": T.mode.state()}
		"acct":   # the account (Cloud), for the browser checks: 'acct up id password', 'in', 'out', 'choose device|account', 'sync'; always answers how it stands
			match a[1] if a.size() > 1 else "":
				"up": Cloud.sign_up(a[2], a[3])
				"in": Cloud.sign_in(a[2], a[3])
				"out": Cloud.sign_out()
				"choose": Cloud.choose(a[2])
				"sync": Cloud.sync_now()
			return {"on": Cloud.enabled(), "id": Cloud.id, "in": Cloud.signed_in(), "rev": Cloud.rev, "dirty": Cloud.dirty, "ask": Cloud.asking(), "busy": Cloud.busy, "offline": Cloud.offline, "lost": Cloud.lost,
				"money": Store.save.money, "cleared": Store.save.cleared, "badge": ui.account_badge()}
		"coins":   # the coin shop (1.86.0), for the browser checks: 'coins open' opens it as its rail row does; always answers how it stands, and where its pack buttons' middles are (in the window's pixels, win its size)
			if a.size() > 1 and a[1] == "open": ui.open_coins()
			var packs := []
			if ui.cs_body != null and ui.cur == "coins":
				for b: Node in ui.cs_body.find_children("*", "Button", true, false):
					if b.has_meta("pack") and (b as Button).is_visible_in_tree():
						var c: Vector2 = get_viewport().get_final_transform() * ((b as Button).get_global_transform_with_canvas() * ((b as Button).size / 2.0))
						packs.push_back({"n": int(b.get_meta("pack")), "x": c.x, "y": c.y, "disabled": (b as Button).disabled})
			var win := DisplayServer.window_get_size()
			return {"screen": ui.cur, "asked": not ui.cs_info.is_empty(), "open": bool(ui.cs_info.get("open", false)), "test": bool(ui.cs_info.get("test", false)), "order": ui.cs_order,
				"state": ui.cs_state, "count": Store.coins(), "bought": Store.coins_bought(), "cur": ui.shop_cur(), "packs": packs, "win": [win.x, win.y]}
		"dev": Store.settings.dev = a[1] == "1"; Store.settings.god = a.size() > 2 and a[2] == "1"; ui.refresh_menu()
		"god":   # 무적, the setting ('god 1', 'god 0'), and whether it works here (1.51.0: where you have won, without developer mode too)
			if a.size() > 1: Store.settings.god = a[1] == "1"
			return {"set": Store.settings.god, "dev": Store.settings.dev, "replay": Store.replay_here, "on": Store.god(), "no_record": Store.no_record()}
		"reset": Store.save = Store.save0(); Store.fix_save(); Store.persist(); ui.refresh_menu()
		"at": player.pos = Vector3(float(a[1]), 0, float(a[2])); player.vel = Vector3.ZERO; player.yaw = float(a[3]); player.pitch = float(a[4]) if a.size() > 4 else 0.0
		"sim":
			for i in roundi(float(a[1]) * 30):
				if state == "playing":
					tick(1.0 / 30.0)
					if v3.k > 0.0: _pose_you(1.0 / 30.0)   # (from behind: the hero walks along)
				elif state == "war": _war_step(1.0 / 30.0)
				elif state == "cutscene": _cut_step(1.0 / 30.0); cut.tick_fade(1.0 / 30.0)
		"killall":   # every enemy but the boss (or the boss too with 'boss')
			for e in enemies.list.duplicate():
				if not e.boss or (a.size() > 1 and a[1] == "boss"): enemies.damage(e, 1e6, e.pos, Vector3(0, 0, -1), false)
		"inspect": inspect = a[1] == "1"
		"part": Custom.set_part(a[1], a[2], a[3]); apply_settings()
		"cugun": ui.cu_gun = a[1]; ui.render_custom()
		"bite": game.bitten(enemies.list[0])
		"lineup":   # stage 5: one of each kind of toy in a row on the carpet, 8 m in front of you
			var kinds := ["soldier", "figure", "rc", "brick"]
			for i in 4:
				var lst: Array = enemies.list.filter(func(e): return e.type == kinds[i])
				if lst.is_empty(): continue
				var e = lst[0]; e.pos = Vector3(-4.5 + i * 3.0, 0, 46.0); e.yaw = 0.0; e.vel = Vector3.ZERO; e.k.post = e.pos; e.g.position = e.pos; e.g.rotation.y = 0.0
			player.pos = Vector3(0, 0, 54); player.yaw = 0.0; player.pitch = -0.08; player.vel = Vector3.ZERO
		"glide":   # stage 5: an action figure dropped from 12 m in front of you, its parachute out
			var fl: Array = enemies.list.filter(func(e): return e.type == "figure")
			var f = fl[1]; f.pos = Vector3(2, 12, 46); f.vy = 0.0; f.k.glide = true; f.k.jumps = 2; f.alert = true
		"wall":   # stage 5: the brick figure in the lineup puts up a wall
			var bl: Array = enemies.list.filter(func(e): return e.type == "brick")
			enemies.toys._build_wall(bl[0], Vector2(0, 1))
		"music":   # the music: how it stands ('music blast': a blast right by you; 'music off', 'music on': none at all, to hear the sounds alone;
			# 'music hold 1': stage 5-3's set held while paused here too, as the desktop holds it, 'music hold 0' as the web keeps it going: the browser checks' W-02)
			if a.size() > 1 and a[1] == "blast": Music.blast(Snd.listener)
			if a.size() > 1 and (a[1] == "off" or a[1] == "on"): Music.off = a[1] == "off"
			if a.size() > 2 and a[1] == "hold": Music.l_can_hold = a[2] == "1"
			return Music.status()
		"hurt": player.invuln = 0.0; player.hurt(float(a[1]), Vector3.ZERO)
		"loop": Snd.loop(a[1], float(a[2]))   # a sound that keeps going (rotor, jet_lo, jet_hi) at this level, stopped at 0
		"sound":   # a sound by name, without a place, or this far to the right (x) and ahead (-z) of the camera: "sound boom 6 0"
			var at = cam.global_transform * Vector3(float(a[2]), 0.0, float(a[3])) if a.size() > 3 else null
			Snd.play(a[1], 1.0, at)
			return {"web_mix": Snd._web != null, "playback": ProjectSettings.get_setting_with_override("audio/general/default_playback_type"), "pan": Snd.place(at).y if at != null else 0.0}
		"hold": hold = a[1] == "1"   # the clock stands still between bridge steps (for pictures of things that last a split second)
		"boom": # pictures of the effects: a blast (or dust, sparks, a bullet hole) this many metres in front of the camera
			var at := cam.global_position - cam.global_basis.z * (float(a[2]) if a.size() > 2 else 8.0)
			match a[1] if a.size() > 1 else "big":
				"small": fx.explode(at, false)
				"puff": fx.puff(at, 12, 0.6, 1.0)
				"white": fx.puff(at, 6, 1.0, 3.0)
				"crate":   # break the crate nearest to you
					var best = null
					for c in world.crates:
						if not c.dead and (best == null or Vector2(c.x - player.pos.x, c.z - player.pos.z).length() < Vector2(best.x - player.pos.x, best.z - player.pos.z).length()): best = c
					if best != null: world.damage_crate(best, 99999, Vector3(best.x, best.y + 0.6, best.z))
				"sparks": fx.sparks(at, 30, [1.0, 0.78, 0.45], 3.2)
				"hole": fx.decal(at, cam.global_basis.z)
				_: fx.explode(at, true)
		"audit": return {"screen": ui.cur, "issues": ui.audit()}
		"foe":   # the enemy at this place in the list: where it stands, which way it faces, what it is (for pictures beside the browser game's)
			var e = enemies.list[int(a[1])] if int(a[1]) < enemies.list.size() else null
			return {} if e == null else {"pos": [e.pos.x, e.pos.y, e.pos.z], "yaw": e.yaw, "type": e.type, "kit": e.kit, "boss": e.boss, "H": e.H, "R": e.R}
		"wound":   # pictures and browser checks of the health bars: every living enemy within 20 m down to this share of its health, the nearest as if you had hit it (its number over its bar)
			var share := float(a[1]) if a.size() > 1 else 0.5; var near = null; var nd := INF; var n := 0
			for e in enemies.list:
				var d: float = (e.pos as Vector3).distance_to(player.pos)
				if not e.alive or d > 20.0: continue
				e.hp = e.max_hp * share; n += 1
				if d < nd: nd = d; near = e
			if near != null: HpBar.mark(near.bar, near.max_hp)
			return {"wounded": n}
		"throw":   # stage 5: throw one of your things (snap, soda or chalk), as its key does
			return {"thrown": guns.throw_start(a[1] if a.size() > 1 else Throws.SNAP), "left": guns.throws.left}
		"hudoff":   # pictures without the HUD (and without the gun in hand, unless "hudoff gun")
			hud.visible = false; view.visible = a.size() > 1 and a[1] == "gun"; touch_ui.visible = false
		"where":   # where the living ones of a kind are
			var ps := []
			for e in enemies.list:
				if e.alive and e.type == a[1]: ps.push_back([snappedf(e.pos.x, 0.1), snappedf(e.pos.y, 0.1), snappedf(e.pos.z, 0.1)])
			return {"at": ps}
		"bring":   # the nearest living animal of a kind, let out of its cage and stood this far in front of you (or of what you ride)
			var best = null; var bd := INF
			for e in enemies.list:
				if e.alive and e.type == a[1] and not e.ridden and (e.pos as Vector3).distance_to(player.pos) < bd: best = e; bd = (e.pos as Vector3).distance_to(player.pos)
			if best != null:
				var mt = enemies.animals.m; var base: Vector3 = mt.pos if mt != null else player.pos
				var r: float = (mt.R if mt != null else Player.R) + best.R + (float(a[2]) if a.size() > 2 else 0.5); var f := Vector3(-sin(player.yaw), 0, -cos(player.yaw))
				var x := base.x + f.x * r; var z := base.z + f.z * r
				best.caged = false; best.pos = Vector3(x, Phys.ground_at(x, base.y + 1.0, z, best.R), z); best.vel = Vector3.ZERO; best.yaw = player.yaw
		"unseal":   # the ship's drones out from behind their doors (to see them fight without walking the corridor first)
			for e in enemies.list:
				if e.robot: e.sealed = false
		"mite":   # 응애 made to do something now: "stomp", "spikes", "babies", "p2" (at 30%: it smashes the gravity device, its saucer),
			# "stars", "spiral", "dash", "laser" (the saucer's; its rifle's, 1.102.0), "beg" (its health gone: it begs), "spare" / "kill" (the question answered)
			for e in enemies.list:
				if not (e.alive and e.type == "mite"): continue
				var Mt := enemies.robots._mite(); e.alert = true; e.sealed = false
				if not e.k.has("mode"): Mt.update(e, 0.0, 30.0, Vector2.ZERO, 0.0)
				match str(a[1]):
					"stomp": e.k.last = "stomp"; Mt._start_stomp(e)
					"babies": e.k.mode = "babies"; e.k.t = 0.0; e.k.n = 5; e.k.born = 0
					"spikes": e.k.mode = "spikes"; e.k.t = 0.0; e.k.n = 8; e.k.fired = 0
					"p2": e.hp = e.max_hp * Mite.SPLIT; e.k.p2_due = true; Mt._start_smash(e)
					"stars", "spiral", "laser":
						e.k.mode = str(a[1]); e.k.t = 0.0; e.k.waves = 0; e.k.emit = 0.0; e.k.n = 0
						if a[1] == "laser": Snd.play("mite_laser", 1.0, e.pos, true)
					"dash": e.k.mode = "windup"; e.k.t = 0.0
					"beg": e.hp = 1.0; Mt._start_break(e)
					"spare", "kill": _answer(a[1] == "spare")
		"queen":   # 4-2's queen bee made to do one of her ways as soon as she flies free ("charge", "honey" at half her health, "call"): how far she is in what she is at, and where her music is (1.102.0)
			var q = game.mid
			if q == null or not q.alive or q.type != "gdrone": return {}
			if a.size() > 1:
				if q.sealed or not q.alert: q.sealed = false; enemies.alarm(q)
				q.k.skillT = 0.0; q.k.last = "dash" if a[1] == "call" else "call"; q.k.honey_cd = 0.0 if a[1] == "honey" else 99.0; q.hp = q.max_hp * (0.5 if a[1] == "honey" else 1.0)
			return {"mode": q.k.mode, "act": q.art.act, "t": q.art.T, "hp": q.hp, "music": Music.queen.state(), "clock": Music._clock}
		"robo":   # what the gold drone and 응애 are doing
			var out := {}
			for e in enemies.list:
				if e.alive and e.type == "gdrone": out["bee"] = (e.k.dash.mode if e.k.has("dash") else "none"); out["bee_at"] = [snappedf(e.pos.x, 0.1), snappedf(e.pos.y, 0.1), snappedf(e.pos.z, 0.1)]
				if e.alive and e.type == "mite": out["boss"] = e.k.get("mode", ""); out["form"] = e.k.get("form", ""); out["boss_at"] = [snappedf(e.pos.x, 0.1), snappedf(e.pos.y, 0.1), snappedf(e.pos.z, 0.1)]; out["boss_los"] = e.los
			out["zero_g"] = player.zero_g; out["state"] = state
			out["hp"] = player.hp; out["rockets"] = enemies.robots.rockets.size(); out["result"] = game.result
			return out
		"tower": world.safari.hurt(float(a[1]), Vector3(world.safari.outer.position.x, 2.0, world.safari.outer.position.z + 2.6))
		"perf":   # what a frame costs: draw calls and objects drawn, the frame's own work, frames a second
			return {"draw_calls": Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), "objects": Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME),
				"primitives": Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME), "tick_ms": snappedf(tick_ms, 0.01), "process_ms": snappedf(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, 0.01),
				"fps": Performance.get_monitor(Performance.TIME_FPS), "enemies": enemies.list.size(), "specks": fx.live(), "rockets": enemies.robots.rockets.size() if enemies.robots else 0}
		"rockets":   # the boss's rockets, this many, from a ring round you (10 m out and 3 m up unless said), all coming at you
			var rr := float(a[2]) if a.size() > 2 else 10.0; var rh := float(a[3]) if a.size() > 3 else 3.0
			for i in int(a[1]):
				var ang := TAU * i / float(a[1]); var from := player.pos + Vector3(cos(ang) * rr, rh, sin(ang) * rr)
				enemies.robots.rocket(from, (player.pos + Vector3(0, 1, 0) - from).normalized(), 60.0, 15.0)
		"result": _show_result(a[1])
		"cxtab": ui.cx_tab = a[1]; ui.render_codex()
		"touchlayout":   # where every touch control lies at this size, with all the pills out: [x, y, w, h], circles as their squares
			var out := {}; var tr := _touch_rects(); out["pause"] = (tr.pause as Rect2).grow(4); out["map"] = tr.map; out["pad"] = tr.pad
			var tb := _touch_buttons()
			for k in tb: out[k] = Rect2(tb[k][0] - Vector2.ONE * tb[k][1], Vector2.ONE * tb[k][1] * 2.0)
			var pl := _touch_pills(true)
			for k in pl: out["pill_" + k] = pl[k][0]
			var res := {"size": [hud.size.x, hud.size.y]}
			for k in out: var q: Rect2 = out[k]; res[k] = [q.position.x, q.position.y, q.size.x, q.size.y]
			return res
		"again": ui.do_again.call(game.stage)
		"ride": _ride()
		"stampede": world.safari.t = Safari.T_STAMPEDE - 0.5
		"labt": world.lab.t = float(a[1])
		"key": player.in_f = float(a[1])
		"poison": game.poison(enemies.list[0])
		"anti": game.use_antidote()
		"take": game.take_loot(a[1])
		"reload": guns.st().mag = int(a[1]) if a.size() > 1 else 0; guns.start_reload()
		"cam":   # a free camera for pictures: x y z yaw pitch
			_set_state("shot"); ui.show_screen(""); cam.fov = base_fov; cam.position = Vector3(float(a[1]), float(a[2]), float(a[3])); cam.rotation = Vector3(float(a[5]), float(a[4]), 0)
		"shadowinfo":   # the moon's shadow picture: how much of it holds a caster, where its camera is, how many casters there are
			var ms: MoonShadow = world.moon_shadow; var img := ms.get_texture().get_image(); var near := 0; var tot := 0; var mn := 9.0
			if img != null:
				for y in range(0, img.get_height(), 8):
					for x in range(0, img.get_width(), 8):
						var c := img.get_pixel(x, y); var d := c.r + c.g / 255.0 + c.b / 65025.0; tot += 1; mn = minf(mn, d)
						if d < 0.99: near += 1
			var casters := 0
			for n in get_tree().root.find_children("*", "VisualInstance3D", true, false):
				if (n as VisualInstance3D).get_layer_mask_value(MoonShadow.CASTER): casters += 1
			var sm: ShaderMaterial = world.shadow_mat
			return {"moon_col": str(sm.get_shader_parameter("moon_col")), "hemi_sky": str(sm.get_shader_parameter("hemi_sky")), "exposure": sm.get_shader_parameter("exposure"), "moon_dir": str(sm.get_shader_parameter("moon_dir")), "lamps": str(sm.get_shader_parameter("lamp_pos")), "img": img != null, "near": near, "of": tot, "min": mn, "cam": [ms.cam.global_position.x, ms.cam.global_position.y, ms.cam.global_position.z], "layer": world.shadow_layer.visible, "casters": casters, "update": ms.render_target_update_mode}
		"gfx":   # the 그래픽 setting: "gfx auto", "gfx fast" (프레임 우선), or a fixed level: "gfx high" (the top, as the browser game's 최고 화질), low, medium, good, great (World.GFX_FIXED)
			var gm2: String = a[1] if a.size() > 1 and (a[1] in ["fast", "auto"] or World.GFX_FIXED.has(a[1])) else "auto"
			Store.settings.gfx = gm2   # (for pictures and checks: not kept, as the browser game's harness sets its own)
			if not is_touch: world.gfx_set_mode(gm2)
			return {"level": world.gfx_level, "under": world.gfx_under, "name": level_name(), "mode": world.gfx_mode, "soft": world.gfx_soft, "scale": picture.share, "size": [picture.render_size().x, picture.render_size().y],
				"post": grade.visible, "ao": world.ao_layer.visible, "shadow": world.moon_shadow.size.x, "msaa": picture.scene_vp.msaa_3d}
		"steady": world.steady = a[1] == "1"   # pictures: lamps and fires at their mean brightness
		"lampsoff":   # the six lamp lights out (for pictures that compare light by light)
			world.lamp_scale = 0.0
			for l in world.lights: l.light_energy = 0.0
		"layer":   # show or hide one of the picture's layers, to see what each does: grade, shadow, fog, sky
			var n: Node = {"grade": grade, "shadow": world.shadow_layer, "fog": world.fog_layer, "ao": world.ao_layer, "sky": world.get_node("Sky")}.get(a[1])
			if n != null: n.visible = a[2] == "1"
		"stand":   # the player stands here (x z), and the six lamp lights go to the lamps nearest, as when walking there
			player.pos.x = float(a[1]); player.pos.z = float(a[2]); world._lamp_t = 0.0; world.update_world(0.0, 0.0, player.pos.x, player.pos.z); enemies.sight_all()
		"gun": guns.cur = a[1]; guns.pending = null; guns.switch_t = 0.0; guns.cooldown = 0.0
		"trigger": guns.trigger = a[1] == "1"; guns.trigger_edge = guns.trigger
		"ads": guns.ads_held = a[1] == "1"
		"touch": look_mode = "touch"; guns.look_mode = "touch"; apply_settings(); touch_ui.visible = state == "playing"
	return {"state": state, "screen": ui.cur, "cut": cut.kind(), "link": ui.last_link, "dlgmsg": ui.dlg_msg.text, "clip": DisplayServer.clipboard_get() if a[0] == "mail" else "", "fade": cut.fade.color.a if cut.fade != null else 0.0, "look": look_mode, "pos": [player.pos.x, player.pos.y, player.pos.z], "yaw": player.yaw, "grounded": player.grounded,
		"colliders": Phys.colliders.size(), "specks": fx.live(), "crates": world.crates.filter(func(c): return not c.dead).size(), "enemies": enemies.list.size(), "kills": game.kills, "goal": game.goal, "ended": game.ended, "result": game.result,
		"gun": guns.cur, "slots": guns.slots, "mag": guns.st().mag, "hp": player.hp, "ads": guns.ads, "fov": cam.fov, "money": Store.save.money, "cleared": Store.save.cleared, "owned": Store.save.owned,
		"calm": game.calm, "riding": enemies.animals.m.type if enemies.animals.m != null else "", "bleed": enemies.animals.bleed_n, "tower": world.safari.hp if world.safari != null else -1.0, "cages": world.lab.cages.filter(func(c): return c.open).size() if world.lab != null else -1, "key": world.ship.key if world.ship != null else false, "part": world.ship.part if world.ship != null else "", "doors": world.ship.doors.map(func(d): return d.mode) if world.ship != null else [], "phase": int(game.boss.k.get("phase", -1)) if game.boss != null else -1, "pit": Phys.PIT != null, "infected": game.infected, "poison": game.poison_t, "antidotes": game.antidotes, "inject": game.inject_on, "stun": player.stun_t, "chest": loot.chests.size(), "boss": [game.boss.pos.x, game.boss.pos.z] if game.boss != null else [], "fit": Meta.fits(ui.sel), "ui": [ui.size.x, ui.size.y, ui._mode(), ui.detail.position.x, ui.detail.size.x, ui.board.size.x, ui.rail.size.x], "fps": Engine.get_frames_per_second(), "size": [hud.size.x, hud.size.y], "dpr": dpr}
