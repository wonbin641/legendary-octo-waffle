class_name Trooper
extends RefCounted
## A guard of the palace, or its master ((다음 버전)), as an enemy wears his body (Enemies.Foe.el, as ElderArt.Rig): the hero's
## bones and way of moving (Hero) in a soldier's clothes (TroopArt) or the leader's (LeaderArt), a rifle at the shoulder or a
## pistol in both hands. All of it only shows: where he is, his health and where his shots set off from are Enemies'.

const MID := 16.0; const FAR := 34.0   # (metres: past the first he moves every other frame; past the second every third, in his plain body)
var e = null; var fx = null; var h: Hero; var gun: MeshInstance3D; var arm := "rifle"; var phone := false; var leader := false
var up := 0.0; var kick := 0.0; var clock := 0.0; var tick := 0; var acc := 0.0; var last := Vector3.ZERO; var lod := -1; var flash_on := false; var fell := false; var yielded := 0.0; var nod := Vector3.ZERO
var gun_v := Vector3.ZERO; var gun_w := Vector3.ZERO; var cower := 0.0; var far_mesh: Mesh; var near_mesh: Mesh

static func make(e_, parent: Node3D, fx_, kind := "guard") -> Trooper:
	var r := Trooper.new(); r.e = e_; r.fx = fx_; r.leader = kind == "leader"; r.arm = "gold" if r.leader else "rifle"
	r.h = Hero.new(kind); r.h.top_level = true; r.h.name = "Trooper"; parent.add_child(r.h); r.h.guard = 0.0; r.h.under_k = 0.8
	r.h.floor_at = func(x: float, y: float, z: float) -> float: return Phys.ground_at(x, y, z, 0.05)
	r.near_mesh = HeroArt.mesh(kind); r.far_mesh = HeroArt.mesh(kind, true)
	r.gun = MeshInstance3D.new(); r.gun.mesh = TroopArt.gun(r.arm); r.gun.material_override = TroopArt.gold_mat() if r.leader else TroopArt.gun_mat(); r.gun.top_level = true; r.gun.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; parent.add_child(r.gun)
	r.last = e_.pos; r.clock = float(e_.sid % 17) if "sid" in e_ else 0.0; r.h.clock = r.clock * 1.7; r.h.tree_exiting.connect(r.gone); r._put(); return r
func gone() -> void: e = null; fx = null

func warm() -> Array: return RhinoArt.tiny([[near_mesh, h.mi, h.mi.layers], [far_mesh, h.mi, h.mi.layers], [gun.mesh, gun, gun.layers]])

func shade() -> void:
	var cast: bool = e != null and e.casts == 1 and not phone
	if h.mi.get_layer_mask_value(MoonShadow.CASTER): h.mi.set_layer_mask_value(MoonShadow.CASTER, false)
	h.mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; h.stand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if Gfx.fplus else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	h.stand.visible = cast; h.stand.layers = Gfx.stand_layers(cast)
func glow(kind: String) -> void:
	var f := kind == "flash"
	if f != flash_on: flash_on = f; h.mat.set_shader_parameter("flash", 1.0 if f else 0.0)
func hit(_p: Vector3, dir: Vector3, weak: bool, dmg: float, _fx) -> void:
	var k := clampf(dmg / 45.0, 0.35, 1.3); var y: float = e.yaw; nod += Vector3(-(dir.x * sin(y) + dir.z * cos(y)) * 0.06, 0.0, (dir.x * cos(y) - dir.z * sin(y)) * 0.04) * k * (1.6 if weak else 1.0)
func shot() -> void:
	kick = 1.0
	if fx != null and e.g.visible and e.dist < 60.0: fx.glow(muzzle(), -gun.global_basis.z * 1.5, 0.06, 0.2, 0.36, Color(1.0, 0.88, 0.6, 0.95))
func muzzle() -> Vector3: return gun.global_transform * (TroopArt.MUZZLE[arm] as Vector3)

## each frame he is drawn (Enemies.update); seen: whether any of him can be in the picture (Enemies.in_picture)
func sync(dt: float, cam: Transform3D, seen := true) -> void:
	tick += 1; acc += dt; clock += dt; var d: float = e.dist * e.lens; var b := 0 if d < MID else (1 if d < FAR else 2); shade()
	if b != lod: lod = b; h.mi.mesh = far_mesh if b == 2 and not leader else near_mesh; h.under.visible = b < 2
	if tick % (b + 1) != 0: return
	var to: Vector3 = (e.pos as Vector3) - cam.origin
	if (not seen or to.dot(-cam.basis.z) < -4.0) and tick > 3: last = e.pos; acc = 0.0; return
	var real := maxf(acc, 0.001); acc = 0.0; var st := minf(real, 0.1); var v: Vector3 = ((e.pos as Vector3) - last) / real; last = e.pos
	h.vel = h.vel.lerp(Vector3(v.x, 0.0, v.z).limit_length(9.0), 1.0 - exp(-st * 12.0)); var aims: bool = e.alive and e.state == "engage" and e.alert and float(e.hold_t) <= 0.0
	up = move_toward(up, 1.0 if aims else 0.0, st / 0.35); kick = maxf(0.0, kick - st * 9.0); nod = nod.lerp(Vector3.ZERO, 1.0 - exp(-st * 9.0)); h.jolt = nod
	_put()
	if e.k.has("yield"):   # (the palace has fallen: his gun on the floor, his hands up)
		yielded = minf(1.0, yielded + st / 0.6); gun.visible = false; h.blade = 0.0; h.cheek = 0.0; var B := Basis(Vector3.UP, h.yaw); var c: Vector3 = h.at; h.grips = []
		for s: float in [-1.0, 1.0]: h.grips.push_back([c + B * Vector3(s * lerpf(0.2, 0.36, yielded), lerpf(1.1, 1.86, yielded), lerpf(-0.35, -0.12, yielded)), B * Vector3(s * 0.1, 1.0, 0.0), B * Vector3(0.0, 0.0, -1.0), "o"])
	h.step(st)

func _put() -> void:
	h.at = e.pos; h.yaw = float(e.yaw) + PI; h.pitch = 0.0; h.ground = true; var k := smoothstep(0.0, 1.0, up); var B := Basis(Vector3.UP, h.yaw); var br := sin(clock * 1.7) * 0.004; var by: Vector3 = h.at + Vector3(0, h.base_y - h.at.y if h.base_y != 0.0 else 0.0, 0)
	var low := h.run_k * 0.03; var g: Transform3D
	if leader:   # both hands out before him; at rest it hangs by his side
		h.blade = 0.18 * k; var a := Transform3D(Basis(Vector3.RIGHT, 0.05 + kick * 0.12), Vector3(0.05, 1.33 + br - low, -0.52 + kick * 0.035)); var r := Transform3D(Basis(Vector3.RIGHT, -1.35), Vector3(0.36, 0.78 + br, -0.1)); g = r.interpolate_with(a, k)
		gun.global_transform = Transform3D(B, by) * g; var G := gun.global_transform
		h.grips = [[G * Vector3(-0.022, -0.03, 0.0), G.basis * Vector3(0.45, -0.1, -0.9), G.basis * Vector3(0.9, 0.1, 0.35), "g"] if k > 0.35 else null, [G * Vector3(0.016, -0.018, 0.022), G.basis * Vector3(-0.1, 0.12, -1.0), G.basis * Vector3(-1.0, 0.0, -0.1), "g"]]
		return
	h.blade = 0.5 * k; h.cheek = k * 0.7
	var aim := Transform3D(Basis(Vector3.RIGHT, 0.02 + kick * 0.03) * Basis(Vector3.BACK, 0.03), Vector3(0.115, 1.375 + br - low, -0.27 + kick * 0.03)); var port := Transform3D(Basis(Vector3.UP, 0.95) * Basis(Vector3.RIGHT, 0.55) * Basis(Vector3.BACK, 0.25), Vector3(0.13, 1.05 + br - low, -0.27))
	g = port.interpolate_with(aim, k); gun.global_transform = Transform3D(B, by) * g; var Q := gun.global_transform
	h.grips = [[Q * Vector3(-0.004, 0.03, -0.33), Q.basis * Vector3(0.62, 0.18, -0.76), Q.basis * Vector3(0.35, 0.9, 0.1), "g"], [Q * Vector3(0.014, -0.022, 0.008), Q.basis * Vector3(-0.12, 0.3, -0.95), Q.basis * Vector3(-1.0, 0.0, 0.05), "g"]]

## he goes down (Enemies.update_dying), and what he held drops
func fall(dt: float) -> void:
	if not fell:
		fell = true; h.how = "down"; h.grips = [null, null]; gun_v = Vector3(sin(e.yaw), 1.2, cos(e.yaw)) * 0.9; gun_w = Vector3(2.4, 1.2, 3.1); h.mi.mesh = near_mesh if e.dist < FAR or leader else far_mesh
	h.at = e.pos; h.vel = Vector3.ZERO; h.step(dt); shade(); var y: float = Phys.ground_at(gun.global_position.x, gun.global_position.y + 0.3, gun.global_position.z, 0.05) + 0.025 if e.dead_t < 2.6 else -9.0
	if gun_v != Vector3.ZERO or e.dead_t >= 2.6:
		gun_v.y -= 9.8 * dt; var p := gun.global_position + gun_v * dt; var q := gun.global_basis.orthonormalized()
		if e.dead_t >= 2.6: gun.global_position.y -= dt * 0.6; return
		if p.y <= y: p.y = y; gun_v = Vector3.ZERO; q = Basis(Vector3.UP, q.get_euler().y) * Basis(Vector3.BACK, PI / 2.0)
		else: q = Basis.from_euler(gun_w * dt) * q
		gun.global_transform = Transform3D(q, p)
