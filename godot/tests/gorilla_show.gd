extends Node3D
## 고릴라를 눈으로 보는 장면: 한 몸짓을 여러 순간으로 한 장에 담는다(시험이 아님).
##   xvfb-run -a -s "-screen 0 1600x1000x24" godot --rendering-driver opengl3 --resolution 640x420 --path godot res://tests/gorilla_show.tscn -- what=beat out=/tmp/x.png
## what: stand walk stride lope run charge turn beat roar punch combo windup crouch air land leap drop sit dazed winded hurt fall fallrun bark grunt hoot growl blink
## 그 밖에 big=1(거대 고릴라: 크기 3) view=side|right|front|q|back|top|low dist= fov= n=(몇 장) cols= from= to=(초) speed=(제 몸 크기로 초당 몇 m) lod=0|1|2 at=x,y,z eye=x,y,z on=eye|mouth|head|hand|chest light=lamp(카메라 옆의 등불: 눈썹뼈 밑의 그늘까지)
var A := {"what": "stand", "out": "user://gorilla.png", "big": "0", "view": "side", "dist": "5.2", "fov": "24", "n": "8", "cols": "4", "from": "0", "to": "-1", "speed": "-1", "phone": "0", "shadow": "1", "seed": "1", "at": "", "eye": "", "lod": "-1", "light": "day", "on": "", "msaa": "1", "arm": "1", "you": "0,1.6,2.1", "silver": "-1"}
const SPEED := {"walk": 1.2, "stride": 1.9, "lope": 2.53, "run": 5.2, "charge": 9.0, "turn": 0.6, "fallrun": 5.0}
const LONG := {"beat": 2.2, "roar": 1.8, "punch": 0.9, "combo": 1.9, "windup": 0.8, "crouch": 0.5, "air": 1.9, "land": 1.0, "leap": 3.2, "drop": 1.5, "hurt": 0.8, "fall": 1.8, "fallrun": 1.8, "bark": 0.6, "grunt": 0.6, "hoot": 2.2, "growl": 1.1, "blink": 0.3, "dazed": 1.6, "winded": 1.6}
var pics: Array[Image] = []; var sc := 1.0; var T := 0.0
func _ready() -> void:
	for q in OS.get_cmdline_user_args():
		var k := q.split("="); if k.size() == 2: A[k[0]] = k[1]
	Phys.clear(); Phys.set_world_size(400.0); Phys.index_colliders()   # (a bare floor to stand on)
	get_viewport().msaa_3d = Viewport.MSAA_4X if A.msaa == "1" else Viewport.MSAA_DISABLED
	var env := WorldEnvironment.new(); var E := Environment.new(); E.background_mode = Environment.BG_COLOR; E.background_color = Color(0.62, 0.68, 0.74); E.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; E.ambient_light_color = Color(0.74, 0.8, 0.9); E.ambient_light_energy = 0.55; E.tonemap_mode = Environment.TONE_MAPPER_ACES if A.light == "day" else Environment.TONE_MAPPER_LINEAR; env.environment = E; add_child(env)
	var sun := DirectionalLight3D.new(); sun.rotation = Vector3(-0.95, 0.75, 0); sun.light_energy = 1.35; sun.light_color = Color(1.0, 0.95, 0.86); sun.shadow_enabled = A.shadow == "1"; sun.directional_shadow_max_distance = 40.0; add_child(sun)
	var floor_ := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(400, 400); floor_.mesh = pm; var fm := StandardMaterial3D.new(); fm.albedo_color = Color(0.42, 0.35, 0.24); fm.roughness = 1.0; floor_.material_override = fm; add_child(floor_)
	sc = 3.0 if A.big == "1" else 1.0
	for i in range(-60, 61):   # (lines a metre apart in its own size, to see a hand or a foot slide by)
		var l := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(6, 0.004, 0.02 if i % 5 else 0.06) * sc; l.mesh = bm; l.position = Vector3(0, 0.002, i) * sc; var lm := StandardMaterial3D.new(); lm.albedo_color = Color(0.3, 0.25, 0.17); l.material_override = lm; add_child(l)
	var cam := Camera3D.new(); cam.fov = float(A.fov); add_child(cam); cam.current = true
	if A.light == "lamp": var lamp := OmniLight3D.new(); lamp.light_energy = 1.6; lamp.omni_range = 12.0 * sc; lamp.position = Vector3(0.3, 0.2, 0.0) * sc; cam.add_child(lamp)   # (a lamp beside the camera: into the shade under its brow)
	var e := Enemies.Foe.new(); e.type = "gorilla"; e.T = Animals.ANIMALS.gorilla; e.g = Node3D.new(); add_child(e.g); e.animal = true; e.kong = true; e.boss = A.big == "1"; e.R = 0.93 * sc; e.H = 1.75 * sc; e.dist = 5.0; e.scale = sc; e.g.scale = Vector3.ONE * sc; e.lens = 1.0; e.buff = 1.0
	seed(int(A.seed)); GorillaArt._made = int(A.seed) * 3; var y := (A.you as String).split(","); e.gaze = Vector3(float(y[0]), float(y[1]), float(y[2])) * Vector3(sc, 1, sc)
	e.k = {"mode": "wander", "t": 0.0, "arm": int(A.arm), "sit": 0.0}
	var r: GorillaArt.Rig = GorillaArt.make(e, e.g, null, false, e.boss); r.phone = A.phone == "1"; e.art = r; e.parts = Animals._balls("gorilla")
	if A.silver != "-1": r.mat.set_shader_parameter("silver", float(A.silver)); r.hmat.set_shader_parameter("silver", float(A.silver))
	var what: String = A.what; var v: float = float(A.speed) if float(A.speed) >= 0.0 else float(SPEED.get(what, 0.0)); var n := int(A.n); var dt := 1.0 / 60.0; var t0 := float(A.from); var t1 := float(A.to)
	if t1 < 0.0: t1 = LONG.get(what, -1.0)
	r.next_blink = 999.0; e.fury = not what in ["stand", "walk", "sit", "grunt", "hoot", "turn", "blink"]; e.k.mode = "charge" if what == "charge" else ("chase" if e.fury else "wander")
	if what == "sit": e.k.sit = 99.0
	for i in 150: _step(e, r, v, dt, cam)   # up to its pace first
	if t1 < 0.0:   # one whole stride
		var ph0: float = r.ph; var N := 0; var was := ph0
		while N < 400:
			N += 1; _step(e, r, v, dt, cam); var full := was < ph0 and r.ph >= ph0 or was > r.ph and r.ph >= ph0; was = r.ph
			if v < 0.05 and N > 100 or v >= 0.05 and N > 4 and full: break
		t0 = 0.0; t1 = N * dt
	T = 0.0; e.k.t = 0.0
	match what:
		"beat", "roar", "windup", "crouch", "land", "punch": e.k.mode = what
		"combo": e.k.mode = "punch"
		"leap": e.k.mode = "crouch"
		"air", "drop": e.k.mode = what; e.pos.y = 0.01 if what == "air" else 6.0; e.k.vy = 14.25 if what == "air" else 0.0
		"dazed": e.k.mode = "stagger"
		"winded": e.k.mode = "recover"
		"bark", "grunt", "hoot", "growl": r.cry(what)
		"blink": r.next_blink = 0.0
		"hurt": r.hit(e.pos + Vector3(0.1, 1.3, 1.0) * sc, Vector3(-0.35, -0.1, -0.93).normalized(), true, 60.0, null)
	var t := 0.0; var k := 0; var closed: bool = LONG.has(what)
	while k < n:
		var due := lerpf(t0, t1, float(k) / maxf(1.0, n - (1 if closed else 0)))
		while t < due - 0.0001:
			t += dt; T = t; _fight(e, r, what, dt)
			if what.begins_with("fall"):
				if r.fell < 0.0: r.struck = Vector3(1, 0, 0.2); e.alive = false
				e.dead_t += dt; r.fall(dt, cam.global_transform); e.g.position = e.pos; _cam(cam, e)
			else: _step(e, r, v, dt, cam)
		await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw
		pics.push_back(get_viewport().get_texture().get_image()); k += 1
	var cols := int(A.cols); var w := pics[0].get_width(); var h := pics[0].get_height(); var sheet := Image.create(w * mini(cols, n), h * int(ceil(float(n) / cols)), false, pics[0].get_format())
	for i in n: sheet.blit_rect(pics[i], Rect2i(0, 0, w, h), Vector2i((i % cols) * w, (i / cols) * h))
	sheet.save_png(A.out) if A.out.ends_with(".png") else sheet.save_jpg(A.out, 0.88)
	print("saved ", A.out, " ", t1, " parts ", e.parts[0].o, e.parts[1].o); get_tree().quit()
## the fight's own clock, as Animals._kong has it
func _fight(e, _r, what: String, dt: float) -> void:
	var k: Dictionary = e.k; var K: Dictionary = Animals.KONG.boss if e.boss else Animals.KONG.minion; k.t += dt
	match k.mode:
		"beat": if k.t > 1.8: k.mode = "chase"; k.t = 0.0
		"roar": if k.t > 1.4: k.mode = "chase"; k.t = 0.0
		"punch":
			if k.t >= K.swing: k.t = 0.0; k.arm = -k.arm; if what != "combo": k.mode = "chase"
		"crouch": if what == "leap" and k.t >= 0.5: k.mode = "air"; k.t = 0.0; k.vy = 14.25; e.pos.y = 0.01
		"air":
			k.vy -= 15.0 * dt; e.pos.y = maxf(0.0, e.pos.y + k.vy * dt)
			if e.pos.y <= 0.0 and k.vy < 0.0: k.mode = "land"; k.t = 0.0
		"drop":
			k.vy -= 18.0 * dt; e.pos.y = maxf(0.0, e.pos.y + k.vy * dt)
			if e.pos.y <= 0.0: k.mode = "chase"; k.t = 0.0
		"land": if k.t >= 0.6: k.mode = "chase"; k.t = 0.0
func _step(e, r, v: float, dt: float, cam: Camera3D) -> void:
	if A.what == "turn": e.yaw += dt * 1.6
	e.pos += Vector3(sin(e.yaw), 0, cos(e.yaw)) * v * sc * dt; e.g.position = e.pos; e.g.rotation.y = e.yaw; _cam(cam, e); e.dist = 5.0 * sc
	if A.lod != "-1": e.dist = [5.0, 15.0, 40.0][int(A.lod)] * sc
	r.sync(dt, cam.global_transform)
func _cam(cam: Camera3D, e) -> void:
	var d := float(A.dist) * sc; var at := Vector3(0, 0.86, 0.3) * sc
	if A.at != "": var q: PackedStringArray = A.at.split(","); at = Vector3(float(q[0]), float(q[1]), float(q[2])) * sc
	var o: Vector3 = {"side": Vector3(d, 0.06 * d, 0), "right": Vector3(-d, 0.06 * d, 0), "front": Vector3(0.01, 0.05 * d, d), "q": Vector3(d * 0.62, 0.09 * d, d * 0.78), "back": Vector3(d * 0.35, 0.16 * d, -d * 0.93), "top": Vector3(0.01, d, 0.0), "low": Vector3(d * 0.6, -0.1 * d, d * 0.8)}.get(A.view, Vector3(d, 0.06 * d, 0))
	if A.eye != "" and A.on == "": var q: PackedStringArray = A.eye.split(","); o = Vector3(float(q[0]), float(q[1]), float(q[2])) * sc - at
	if A.on != "" and e.art != null:   # (on=...: the camera goes with that, eye= is then where it is from there, in the head's own frame)
		var G: Array[Transform3D] = e.art.g; var h: Transform3D = G[GorillaArt.HEAD]; var c0: Vector3 = {"eye": G[GorillaArt.LIDU].origin, "mouth": h * (GorillaArt.MOUTH - GorillaArt.REST[GorillaArt.HEAD]), "head": h * (GorillaArt.SKULL - GorillaArt.REST[GorillaArt.HEAD]), "hand": G[GorillaArt.HAND].origin, "chest": G[GorillaArt.CHEST] * (GorillaArt.BREAST - GorillaArt.REST[GorillaArt.CHEST])}[A.on]; var q: PackedStringArray = A.eye.split(",")
		var W := Transform3D(Basis(Vector3.UP, e.yaw), e.pos) * Transform3D(Basis.from_scale(Vector3.ONE * sc), Vector3(0, 0, GorillaArt.OFF * sc)); var hb: Basis = h.basis if A.on != "hand" else Basis.IDENTITY; cam.position = W * (c0 + hb * Vector3(float(q[0]), float(q[1]), float(q[2]))); cam.look_at(W * c0, hb * Vector3.UP); return
	var B := Basis(Vector3.UP, e.yaw) if A.what != "turn" else Basis.IDENTITY; var c: Vector3 = e.pos * Vector3(1, 0, 1) + B * at; cam.position = c + B * o; cam.look_at(c, Vector3.UP if A.view != "top" else Vector3(0, 0, 1))
