extends Node3D
## 사자를 눈으로 보는 장면: 한 몸짓을 여러 순간으로 한 장에 담는다(시험이 아님).
##   xvfb-run -a -s "-screen 0 1600x1000x24" godot --rendering-driver opengl3 --resolution 640x420 --path godot res://tests/lion_show.tscn -- what=gallop out=/tmp/x.png
## what: stand walk trot run gallop roar leap swat gape kneel fall yawn call snarl doze stalk turn; 그 밖에 mane=0(암사자) view=side|front|q|back|top|low dist= fov= n=(몇 장) cols= from= to=(초) speed= phone=1 look=1 at=x,y,z eye=x,y,z
var A := {"what": "stand", "out": "user://lion.png", "mane": "1", "view": "side", "dist": "4.6", "fov": "24", "n": "8", "cols": "4", "from": "0", "to": "-1", "speed": "-1", "phone": "0", "shadow": "1", "type": "lionM", "seed": "1", "at": "", "eye": "", "lod": "-1", "dir": "1", "light": "day", "on": "", "msaa": "1"}
const SPEED := {"walk": 1.3, "trot": 3.4, "run": 7.0, "gallop": 12.5, "leap": 12.0, "turn": 3.0}
var pics: Array[Image] = []
func _ready() -> void:
	for q in OS.get_cmdline_user_args():
		var k := q.split("="); if k.size() == 2: A[k[0]] = k[1]
	get_viewport().msaa_3d = Viewport.MSAA_4X if A.msaa == "1" else Viewport.MSAA_DISABLED   # (as on a computer; a phone has none)
	var env := WorldEnvironment.new(); var E := Environment.new(); E.background_mode = Environment.BG_COLOR; E.background_color = Color(0.62, 0.68, 0.74); E.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; E.ambient_light_color = Color(0.74, 0.8, 0.9); E.ambient_light_energy = 0.55; E.tonemap_mode = Environment.TONE_MAPPER_ACES if A.light == "day" else Environment.TONE_MAPPER_LINEAR; env.environment = E; add_child(env)
	var sun := DirectionalLight3D.new(); sun.rotation = Vector3(-0.95, 0.75, 0); sun.light_energy = 1.35; sun.light_color = Color(1.0, 0.95, 0.86); sun.shadow_enabled = A.get("shadow", "1") == "1"; sun.directional_shadow_max_distance = 20.0; add_child(sun)
	var floor_ := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(400, 400); floor_.mesh = pm; var fm := StandardMaterial3D.new(); fm.albedo_color = Color(0.42, 0.35, 0.24); fm.roughness = 1.0; floor_.material_override = fm; add_child(floor_)
	for i in range(-60, 61):   # (lines a metre apart, to see a foot slide by)
		var l := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(6, 0.004, 0.02 if i % 5 else 0.06); l.mesh = bm; l.position = Vector3(0, 0.002, i); var lm := StandardMaterial3D.new(); lm.albedo_color = Color(0.3, 0.25, 0.17); l.material_override = lm; add_child(l)
	var cam := Camera3D.new(); cam.fov = float(A.fov); add_child(cam); cam.current = true
	var e := Enemies.Foe.new(); e.type = A.type; e.T = Animals.ANIMALS[A.type]; e.g = Node3D.new(); add_child(e.g); e.animal = true; e.R = 0.64; e.H = 1.35; e.dist = 5.0; e.yaw = 0.0; e.pos = Vector3.ZERO; e.scale = 1.0; e.lens = 1.0; e.buff = 1.0; e.state = "wander"
	seed(int(A.seed)); LionArt._made = int(A.seed) * 3
	var r: LionArt.Rig = LionArt.make(e, e.g, null, false, A.mane == "1"); r.phone = A.phone == "1"; e.art = r; e.parts = Animals._balls(e.type)
	var what: String = A.what; var v: float = float(A.speed) if float(A.speed) >= 0.0 else float(SPEED.get(what, 0.0)); var n := int(A.n); var dt := 1.0 / 60.0; var t0 := float(A.from); var t1 := float(A.to)
	r.next_yawn = 999.0; r.next_toss = 999.0
	if t1 < 0.0: t1 = {"roar": 3.4, "leap": 0.9, "swat": 0.6, "gape": 0.62, "kneel": 1.6, "fall": 1.6, "yawn": 2.3, "call": 1.3, "blink": 1.0}.get(what, -1.0)
	# up to its pace first
	for i in 150: _step(e, r, v, dt, cam)
	if t1 < 0.0:   # one whole stride
		var ph0: float = r.ph; var T := 0; var was := ph0
		while T < 400:
			T += 1; _step(e, r, v, dt, cam); var full := was < ph0 and r.ph >= ph0 or was > r.ph and r.ph >= ph0; was = r.ph
			if v < 0.05 and T > 100 or v >= 0.05 and T > 4 and full: break
		t0 = 0.0; t1 = T * dt
	match what:
		"roar": e.fury = true; e.bs = "roar"; e.bt = 2.6
		"leap": e.angry = true; e.state = "chase"; e.airborne = true; e.vy = 4.6
		"swat": e.angry = true; e.state = "chase"; e.windup = 0.22
		"gape": e.fury = true; e.bs = "gape"; e.bt = 0.42
		"kneel": e.kneel_t = 1.2
		"yawn": r.next_yawn = 0.0; r.idle = "stand"; r.idle_t = 9.0
		"call": r.cry("call")
		"snarl": e.angry = true; e.state = "chase"; for i in 40: _step(e, r, v, dt, cam)
		"doze", "stalk", "alert": pass
	var t := 0.0; var k := 0
	while k < n:
		var due := lerpf(t0, t1, float(k) / maxf(1.0, n - (1 if what in ["roar", "leap", "swat", "gape", "kneel", "fall", "yawn", "call", "blink"] else 0)))
		while t < due - 0.0001:
			t += dt
			match what:
				"roar": e.bt -= dt; if e.bt <= 0.0: e.bs = "chase"
				"leap":
					if e.airborne: e.vy -= 16.0 * dt; e.pos.y = maxf(0.0, e.pos.y + e.vy * dt); if e.pos.y <= 0.0 and e.vy < 0.0: e.airborne = false
				"swat": e.windup = maxf(0.0, e.windup - dt)
				"gape":
					e.bt -= dt
					if e.bs == "gape" and e.bt <= 0.0: e.bs = "snap"; e.bt = 0.13
					elif e.bs == "snap" and e.bt <= 0.0: e.bs = "chase"
				"kneel": e.kneel_t = maxf(0.0, e.kneel_t - dt)
				"blink": r.blink = 0.5 * t / t1
				"doze", "stalk", "alert": r.idle = what; r.idle_t = 9.0; r.was_bs = e.bs; r.was_st = e.state
			if what == "fall":
				if r.fell < 0.0: r.struck = Vector3(1, 0, 0.2)
				r.fall(dt, cam.global_transform); e.g.position = e.pos; _cam(cam, e)
			else: _step(e, r, v if what != "leap" or e.airborne else v, dt, cam)
		await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw
		pics.push_back(get_viewport().get_texture().get_image()); k += 1
	var cols := int(A.cols); var w := pics[0].get_width(); var h := pics[0].get_height(); var sheet := Image.create(w * mini(cols, n), h * int(ceil(float(n) / cols)), false, pics[0].get_format())
	for i in n: sheet.blit_rect(pics[i], Rect2i(0, 0, w, h), Vector2i((i % cols) * w, (i / cols) * h))
	sheet.save_png(A.out) if A.out.ends_with(".png") else sheet.save_jpg(A.out, 0.88)
	print("saved ", A.out, " ", t1); get_tree().quit()
func _step(e, r, v: float, dt: float, cam: Camera3D) -> void:
	if A.what == "turn": e.yaw += dt * 1.6
	e.pos += Vector3(sin(e.yaw), 0, cos(e.yaw)) * v * dt; e.g.position = e.pos; e.g.rotation.y = e.yaw; _cam(cam, e); e.dist = 5.0
	if A.lod != "-1": e.dist = [5.0, 15.0, 40.0][int(A.lod)]
	r.sync(dt, cam.global_transform)
func _cam(cam: Camera3D, e) -> void:
	var d := float(A.dist); var at := Vector3(0, 0.82, 0.1)
	if A.at != "": var q: PackedStringArray = A.at.split(","); at = Vector3(float(q[0]), float(q[1]), float(q[2]))
	var o: Vector3 = {"side": Vector3(d, 0.35, 0), "right": Vector3(-d, 0.35, 0), "front": Vector3(0.01, 0.3, d), "q": Vector3(d * 0.62, 0.45, d * 0.78), "back": Vector3(d * 0.3, 0.6, -d), "top": Vector3(0.01, d, 0.0), "low": Vector3(d * 0.6, -0.45, d * 0.8)}.get(A.view, Vector3(d, 0.35, 0))
	if A.eye != "": var q: PackedStringArray = A.eye.split(","); o = Vector3(float(q[0]), float(q[1]), float(q[2])) - at
	if A.on != "" and e.art != null and e.art.g.size() > 20:   # (on=eye|mouth|head: the camera goes with the head, eye= is then where it is from there, in the head's own frame)
		var h: Transform3D = e.art.g[LionArt.HEAD]; var c0: Vector3 = {"eye": e.art.g[LionArt.LIDU].origin, "mouth": h * (Vector3(0, 1.15, 1.2) - LionArt.REST[LionArt.HEAD]), "head": h * (Vector3(0, 1.3, 1.1) - LionArt.REST[LionArt.HEAD])}[A.on]; var q: PackedStringArray = A.eye.split(",")
		var W := Transform3D(Basis(Vector3.UP, e.yaw), e.pos); cam.position = W * (c0 + h.basis * Vector3(float(q[0]), float(q[1]), float(q[2]))); cam.look_at(W * c0, W.basis * h.basis * Vector3.UP); return
	var B := Basis(Vector3.UP, e.yaw) if A.what != "turn" else Basis.IDENTITY; var c: Vector3 = e.pos * Vector3(1, 0, 1) + B * at; cam.position = c + B * o; cam.look_at(c, Vector3.UP if A.view != "top" else Vector3(0, 0, 1))
