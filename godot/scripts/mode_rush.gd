class_name ModeRush
extends ToyMode
## AA 배터리 쟁탈전 (since 1.43.0 the robots fight): wake your giant robot and it walks out to fight. Giant AA batteries come
## down in the middle of the room (on the block bridge, or on the round rug under it) every twenty-four seconds; pull one
## free (a second beside it), carry it home and plug it into your robot's chest. Three in, and the robot wakes: its eyes
## light, a rocket fist knocks its own fortress's gate out, and it walks out to the block bridge in the middle of the room
## (it is 11 m tall: no way under the bridge, the bed or the desk) and fights there until it falls: lasers from both hands,
## foam missiles from its shoulder pods, a rocket fist, a stamp of its foot. The other side's robot falls, or its fortress
## is knocked down: a win; the same the other way: a loss. No clock. Anyone hits a robot or a fortress at any time (a robot
## asleep too), the robots far harder than anyone else. A battery is the size of a toy soldier: whoever carries one has
## only the dart pistol and the ruler, and goes a little slower. Ours: the carpet, south. Theirs: the nook between the
## bookshelf and the wardrobe, north.

const NEED := 3
const FIRST_DROP := 7.0
const DROP_EVERY := 24.0
const MAX_FREE := 2           # batteries lying about (or coming down) at once
const PICK_T := 1.0           # a second beside it to pull it free
const PICK_R := 2.2
const FIZZLE := 35.0          # one nobody touches for this long goes flat and is gone
const FALL_Y := 26.0
const ZONE_R := 4.5
const CARRY_MUL := 0.8        # you, carrying
const DELIVER_PAY := 5000
const ZONE := {"us": Vector3(0, 0, 51), "them": Vector3(0, 0, -51)}
const ROBOT := {"us": Vector3(0, 0, 58), "them": Vector3(0, 0, -58)}
const GATE_Z := {"us": 44.0, "them": -44.0}   # the fortress's front wall (its gate 6 m wide in the middle)
const DROPS := [[Vector3(-14, 9, 0), "블록 다리 위"], [Vector3(-6, 0, 10), "가운데 러그 남쪽"], [Vector3(-14, 9, 0), "블록 다리 위"], [Vector3(-6, 0, -10), "가운데 러그 북쪽"]]
const SPAWNS := {"us": [Vector3(-5, 0, 52), Vector3(5, 0, 52), Vector3(-6, 0, 48), Vector3(6, 0, 48), Vector3(-3, 0, 54), Vector3(3, 0, 54)],
	"them": [Vector3(-5, 0, -52), Vector3(5, 0, -52), Vector3(-6, 0, -48), Vector3(6, 0, -48), Vector3(-3, 0, -54), Vector3(3, 0, -54)]}
const GUARD := {"us": [Vector3(-5, 0, 41), Vector3(5, 0, 41), Vector3(0, 0, 47)], "them": [Vector3(-5, 0, -41), Vector3(5, 0, -41), Vector3(0, 0, -47)]}
const PUSH := {"us": [Vector3(-10, 0, 16), Vector3(2, 0, 16), Vector3(-16, 9, 1.5), Vector3(13, 6, 6), Vector3(-33, 9, 8), Vector3(-4, 0, 24)],
	"them": [Vector3(-10, 0, -16), Vector3(2, 0, -16), Vector3(-12, 9, -1.5), Vector3(13, 6, -6), Vector3(-33, 9, -8), Vector3(-4, 0, -24)]}
const SIEGE := {"us": [Vector3(-7, 0, 33), Vector3(7, 0, 33), Vector3(0, 0, 30)], "them": [Vector3(-7, 0, -33), Vector3(7, 0, -33), Vector3(0, 0, -30)]}   # before each side's gate: where the other side's toys go once their robot is up
const STYLES := [{"bed": 0.45, "high": 1.3}, {"high": 0.55, "bed": 1.4}, {"mid": 0.7}]
const ENEMY_SQUAD := [["soldier", "trooper", "guard"], ["brick", "brick", "guard"], ["soldier", "trooper", "push"], ["soldier", "trooper", "push"], ["soldier", "trooper", "push"],
	["soldier", "trooper", "push"], ["soldier", "trooper", "push"], ["figure", "smg", "push"], ["figure", "shotgun", "push"], ["figure", "smg", "push"], ["brick", "brick", "push"], ["brick", "brick", "push"]]
# the robots and the fortresses (1.43.0)
const ROBOT_HP := 30000.0
const FORT_HP := 20000.0
const WAKE_T := 3.2           # eyes, arms, its gate knocked out: then it walks
const WALK := 2.4             # metres a second
const END_T := 2.8            # a robot or a fortress down: the result this long after
const SMALL := {"robot": 0.5, "fort": 0.25}   # what a shot or the ruler does to them: a share of its damage
const BLAST := {"robot": 1.0, "fort": 0.5}    # what a blast does (a bottle rocket, the slingshot's ball)
const PLAYER_MUL := 3.0       # a robot's blow to you, against one to a toy (you have 1000, a toy about 130)
const LASER := {"cd": 5.0, "charge": 0.7, "beam": 0.35, "robot": 700.0, "fort": 300.0, "unit": 120.0, "r": 2.6, "reach": 70.0, "sight": 45.0}
const MISSILE := {"cd": 8.0, "robot": 300.0, "fort": 500.0, "unit": 80.0, "r": 4.0, "reach": 75.0}
const FIST := {"cd": 6.0, "dmg": 1400.0, "unit": 150.0, "r": 3.0, "reach": 34.0, "out": 0.45, "back": 0.6}
const STAMP := {"cd": 2.5, "dmg": 80.0, "r": 7.5, "t": 0.6}
# each robot's way out: its place in the fortress, through the gate, round the catapult to the block bridge's side
const LANE := {"us": [Vector3(0, 0, 58), Vector3(0, 0, 44), Vector3(0, 0, 37), Vector3(-7, 0, 28), Vector3(-12, 0, 15)],
	"them": [Vector3(0, 0, -58), Vector3(0, 0, -44), Vector3(0, 0, -37), Vector3(-7, 0, -28), Vector3(-12, 0, -15)]}
# the wind-up robots (1.46.0): two a side, out of their fortress, on the floor only (they cannot climb); no battery for them
const BOT_SPAWN := {"us": [Vector3(-7, 0, 52.5), Vector3(7, 0, 52.5)], "them": [Vector3(-7, 0, -52.5), Vector3(7, 0, -52.5)]}
const BOT_POST := {"us": [Vector3(-2, 0, 12), Vector3(13, 0, 14)], "them": [Vector3(-2, 0, -12), Vector3(13, 0, -14)]}   # on the floor in the middle, off their robot's way
const BOT_SIEGE := {"us": [Vector3(-6, 0, 37), Vector3(6, 0, 38)], "them": [Vector3(-6, 0, -37), Vector3(6, 0, -38)]}   # before each side's gate, for the other side's
const BOT_CHASE := 30.0       # how far a robot goes after a carrier of the other side's (on the floor)

var room   # (ToyRoom)
var batteries: Array = []    # {pos, state: fall/ground/carried/fly/slot/gone, by, node, chute, beacon, idle, pull, pull_team, fly_t, from, team}
var drop_t := FIRST_DROP
var drops := 0
var slots := {"us": 0, "them": 0}
var phase := "play"          # play; end (a robot or a fortress down: the result in a moment); done
var winner := ""
var end_t := 0.0
var robots := {}             # team: {node, rig, hp, state: sleep/wake/march/fight/down, pos, yaw, box, ...}
var forts := {}              # team: {node, gate, boxes, gate_boxes, towers, tops, hp, down, open, crack, ...}
var carry = null             # the battery in your arms
var pull := 0.0              # your pull on a battery beside you (0..1)
var prev_gun := ""
var flying: Array = []       # foam missiles and rocket fists in the air
var bits: Array = []         # blocks knocked off a fortress, flying
var stats := {"lasers": 0, "missiles": 0, "fists": 0, "stomps": 0}   # (for the tests)
var _plan_t := 0.0
var _mis_mesh: CapsuleMesh
var _bit_mesh: BoxMesh
var _beam_mesh: BoxMesh
var _mats := {}

func _init() -> void:
	time_left = 0.0; lose_title = "아군 로봇이 쓰러졌습니다"

func clock_up() -> bool: return true

func skips(what: String) -> bool:
	return what in ["tacks_mid", "block_-8_58", "block_8_40"]

## the room's train runs along the north floor where their fortress stands (1.49.0): there the track bends south round it
## and passes before its gate (as along the carpet it passes before ours), clear of its towers, the stool and the books
const TRAIN_BEND := [Vector3(18, 0, -50), Vector3(18, 0, -38), Vector3(-18, 0, -38), Vector3(-18, 0, -50)]
func train_loop(loop: Array) -> Array:
	var out: Array = []
	for i in loop.size():
		out.push_back(loop[i])
		var a: Vector3 = loop[i]; var b: Vector3 = loop[(i + 1) % loop.size()]
		if absf(a.z - TRAIN_BEND[0].z) < 0.01 and absf(b.z - a.z) < 0.01 and a.x > TRAIN_BEND[0].x and b.x < TRAIN_BEND[3].x: out.append_array(TRAIN_BEND)   # (the leg west along the north floor)
	return out

# ---------------- the room ----------------
func extra_nodes() -> Dictionary:
	return {"bs_n": Vector3(-19, 0, -32), "st_n": Vector3(-39.6, 8.93, -30.5), "dk_n2": Vector3(-39.6, 9, -26.5), "g_s": Vector3(0, 0, 40), "g_n": Vector3(0, 0, -40)}

func extra_edges() -> Array:
	return [["dk_n15", "dk_n2", false, "high"], ["dk_n2", "st_n", false, "high"], ["st_n", "bs_n", false, "high"], ["bs_n", "m_n", false, ""],
		["g_s", "z_s", false, ""], ["g_n", "z_n", false, ""], ["w_s", "g_s", false, ""], ["e_far_s", "g_s", false, ""], ["w_n", "g_n", false, ""], ["e_far_n", "g_n", false, ""]]

func cut_edges() -> Array: return [["e_far_s", "z_s"], ["w_n", "z_n"], ["e_far_n", "z_n"]]

func keep_off(x: float, z: float, _y: float) -> bool:
	for t in ["us", "them"]:
		var zc: Vector3 = ZONE[t]
		if absf(x) < 13.0 and absf(z - zc.z) < 17.0: return true   # the fortress and what is in front of its gate
		var L: Array = LANE[t]
		for i in L.size() - 1:   # the robot's way out to the bridge, and room round where it stands to fight
			var a: Vector3 = L[i]; var b: Vector3 = L[i + 1]
			if ToyMatch._seg_d(Vector2(x, z), Vector2(a.x, a.z), Vector2(b.x, b.z)) < 6.5: return true
	return Vector2(x + 6.0, z).length() < 14.0   # the round rug in the middle

func start() -> Dictionary: return {"x": 0.0, "z": 50.0, "yaw": 0.0}

func build_room(r) -> void:
	room = r
	# stacked school books on the north side too: the desk's other way down, to the bookshelf's side of the room
	r.book_stairs(-22.0, 0, -32.0, "-x", 19, 0.47, 0.95, 8.0, 23, Vector3.FORWARD, true)
	# the round rug in the middle, under the bridge: where the batteries come down
	for q in [[13.0, "f2c14e"], [10.0, "e76f51"], [6.5, "2a9d8f"], [3.0, "f4f1e8"]]: r.cyl(Vector3(-6, 0.02 + (13.0 - q[0]) * 0.002, 0), q[0], 0.04, q[1], false)
	for t in ["us", "them"]: _build_fort(t); _build_robot(t)

func _mat(c: String) -> StandardMaterial3D:
	if not _mats.has(c): _mats[c] = Gfx.std(Color(c), 0.6)
	return _mats[c]

## a toy fortress of building blocks round each robot: a front wall with a gate (its posts, lintel and the battlement over
## them a piece of their own, which the robot knocks out on its way), side walls, towers with flags at its corners
func _build_fort(team: String) -> void:
	var s := 1.0 if team == "us" else -1.0; var gz: float = GATE_Z[team]; var col := "3d6fd1" if team == "us" else "d62828"; var c2 := "f4d35e" if team == "us" else "2b2d42"
	var back_w := 60.0 if team == "us" else -55.6; var back_e := 60.0 if team == "us" else -53.6   # (the north one backs onto the bookshelf and the wardrobe)
	var ref := {"struck": _struck.bind(team, "fort")}
	var parts: Array = []; var gparts: Array = []; var boxes: Array = []; var gboxes: Array = []
	var add := func(x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, cc: String, in_gate: bool) -> void:
		var za := minf(z0, z1); var zb := maxf(z0, z1)
		(gparts if in_gate else parts).push_back([x1 - x0, y1 - y0, zb - za, (x0 + x1) / 2.0, (y0 + y1) / 2.0, (za + zb) / 2.0, cc])
		(gboxes if in_gate else boxes).push_back(Phys.add_collider(x0, y0, za, x1, y1, zb, "concrete", ref))
	var f0 := gz - 0.5 * s; var f1 := gz + 0.5 * s
	add.call(-10.0, 0.0, f0, -4.0, 4.0, f1, col, false); add.call(4.0, 0.0, f0, 10.0, 4.0, f1, col, false)
	add.call(-4.0, 0.0, f0, -3.0, 4.0, f1, col, true); add.call(3.0, 0.0, f0, 4.0, 4.0, f1, col, true)   # the gate's posts
	add.call(-3.0, 3.0, f0, 3.0, 4.0, f1, c2, true)                                                         # its lintel
	add.call(-10.0, 0.0, f1, -9.0, 4.0, back_w, col, false); add.call(9.0, 0.0, f1, 10.0, 4.0, back_e, col, false)   # the side walls
	for i in 7:   # battlements along the front
		var x := -9.5 + i * 3.0
		if absf(x) > 3.2: add.call(x - 0.5, 4.0, f0, x + 0.5, 5.0, f1, c2, absf(x) < 4.0)
	var towers: Array = []; var tops: Array = []
	for tx in [-9.5, 9.5]:
		add.call(tx - 1.3, 0.0, gz - 1.3, tx + 1.3, 7.0, gz + 1.3, c2 if team == "us" else col, false); towers.push_back(Vector3(tx, 7.0, gz))
		var roof: MeshInstance3D = room.cyl(Vector3(tx, 8.2, gz), 1.8, 2.4, col if team == "us" else "f2f2f2", false, 0.0)
		var pole: MeshInstance3D = room.cyl(Vector3(tx, 10.4, gz), 0.07, 2.4, "c9ced6", false)
		var flag := MeshInstance3D.new(); var fb := BoxMesh.new(); fb.size = Vector3(1.4, 0.8, 0.04); flag.mesh = fb; flag.material_override = Gfx.std(Color("5f9cff" if team == "us" else "ff5260"), 0.6); flag.position = Vector3(tx + 0.75, 11.1, gz); room.G.add_child(flag)
		tops.push_back([flag, pole, roof])
	var mat := StandardMaterial3D.new(); mat.vertex_color_use_as_albedo = true; mat.roughness = 0.6
	var mi := MeshInstance3D.new(); mi.mesh = Gfx.merge_boxes(parts, true); mi.material_override = mat; room.G.add_child(mi)
	var gm := MeshInstance3D.new(); gm.mesh = Gfx.merge_boxes(gparts, true); gm.material_override = mat; room.G.add_child(gm)
	forts[team] = {"node": mi, "gate": gm, "boxes": boxes, "gate_boxes": gboxes, "towers": towers, "tops": tops, "ref": ref, "cols": [col, c2],
		"hp": FORT_HP, "down": false, "open": false, "crack": 0, "smoke_t": 0.0, "snd_t": -9.0, "hit_t": -9.0}

## a giant tin wind-up robot: three battery slots in its chest, a key in its back; it faces the room from its fortress.
## Its body on a rig (it shudders, bobs as it walks, falls over), its legs swing from the hips, its arms from the shoulders,
## each fist a piece of its own (it flies off as a rocket fist and comes back)
func _build_robot(team: String) -> void:
	var us := team == "us"; var at: Vector3 = ROBOT[team]; var col := "3d6fd1" if us else "d62828"; var trim := "f4d35e" if us else "2b2d42"; var tin := "c9ced6"
	var n := Node3D.new(); room.G.add_child(n)
	var rig := Node3D.new(); n.add_child(rig)
	var bm := StandardMaterial3D.new(); bm.vertex_color_use_as_albedo = true; bm.roughness = 0.35; bm.metallic = 0.35
	bm.emission_enabled = true; bm.emission = Color(1.0, 0.85, 0.7); bm.emission_energy_multiplier = 0.0   # (a hit shows as a flash of the tin)
	var body := MeshInstance3D.new(); body.mesh = Gfx.merge_boxes([
		[3.6, 0.8, 1.8, 0, 3.6, 0, col], [4.6, 3.8, 3.0, 0, 5.9, 0, col], [3.7, 2.9, 0.16, 0, 5.9, 1.52, "2b2d42"],
		[0.16, 2.9, 0.3, -0.55, 5.9, 1.5, tin], [0.16, 2.9, 0.3, 0.55, 5.9, 1.5, tin], [4.8, 0.3, 3.2, 0, 7.9, 0, trim],
		[2.8, 2.0, 2.4, 0, 8.95, 0, tin], [2.6, 0.75, 0.1, 0, 9.1, 1.22, "1c1c1c"], [1.4, 0.3, 0.1, 0, 8.35, 1.22, "8d99ae"],
		[0.6, 0.6, 0.6, -1.7, 9.0, 0, trim], [0.6, 0.6, 0.6, 1.7, 9.0, 0, trim], [0.14, 1.4, 0.14, 0, 10.6, 0, tin],
		[1.2, 1.1, 1.7, -2.95, 7.25, 0, trim], [1.2, 1.1, 1.7, 2.95, 7.25, 0, trim]], true)
	body.material_override = bm; rig.add_child(body)
	var legs: Array = []
	for lx in [-1.3, 1.3]:
		var leg := Node3D.new(); leg.position = Vector3(lx, 3.4, 0); rig.add_child(leg)
		var lm := MeshInstance3D.new(); lm.mesh = Gfx.merge_boxes([[1.1, 2.6, 1.1, 0, -1.3, 0, tin], [1.6, 0.8, 2.6, 0, -3.0, 0.3, trim]], true); lm.material_override = bm; leg.add_child(lm); legs.push_back(leg)
	# foam missiles in the shoulder pods, their orange tips looking out
	for sx in [-2.95, 2.95]:
		for oy in [-0.25, 0.25]:
			var tip := MeshInstance3D.new(); var tc := CylinderMesh.new(); tc.top_radius = 0.0; tc.bottom_radius = 0.2; tc.height = 0.4; tip.mesh = tc; tip.material_override = _mat("f77f00")
			tip.rotation.x = PI / 2; tip.position = Vector3(sx, 7.25 + oy, 0.95); rig.add_child(tip)
	# the eyes: dark now, lit when it wakes
	var eye_mat := StandardMaterial3D.new(); eye_mat.albedo_color = Color("30343b"); eye_mat.roughness = 0.3; eye_mat.emission_enabled = true; eye_mat.emission = Color("ffe066"); eye_mat.emission_energy_multiplier = 0.0
	for ex in [-0.65, 0.65]:
		var e := MeshInstance3D.new(); var sm := SphereMesh.new(); sm.radius = 0.32; sm.height = 0.64; e.mesh = sm; e.material_override = eye_mat; e.position = Vector3(ex, 9.12, 1.25); rig.add_child(e)
	var ant := MeshInstance3D.new(); var asp := SphereMesh.new(); asp.radius = 0.3; asp.height = 0.6; ant.mesh = asp; var am: StandardMaterial3D = eye_mat.duplicate(); am.albedo_color = Color("e63946"); am.emission = Color("ff3b30"); ant.material_override = am; ant.position = Vector3(0, 11.45, 0); rig.add_child(ant)
	# the three slots: a cell shows in each as it goes in, the lamp over it turns from red to green
	var cells: Array = []; var lamps: Array = []
	for i in 3:
		var cx := -1.12 + i * 1.12
		var cell := battery_node(); cell.position = Vector3(cx, 5.05, 1.35); cell.scale = Vector3.ONE * 0.95; cell.visible = false; rig.add_child(cell); cells.push_back(cell)
		var lamp := MeshInstance3D.new(); var lb := BoxMesh.new(); lb.size = Vector3(0.5, 0.18, 0.08); lamp.mesh = lb; var lmat := StandardMaterial3D.new(); lmat.albedo_color = Color("5a1010"); lmat.emission_enabled = true; lmat.emission = Color("ff3b30"); lmat.emission_energy_multiplier = 0.6
		lamp.material_override = lmat; lamp.position = Vector3(cx, 7.52, 1.62); rig.add_child(lamp); lamps.push_back(lamp)
	var key := Node3D.new(); key.position = Vector3(0, 6.2, -1.7); rig.add_child(key)
	var km := MeshInstance3D.new(); km.mesh = Gfx.merge_boxes([[0.3, 0.3, 1.2, 0, 0, -0.5, tin], [2.4, 0.9, 0.18, 0, 0, -1.15, trim]], true); km.material_override = bm; key.add_child(km)
	var arms: Array = []; var hands: Array = []
	for ax in [-2.75, 2.75]:
		var arm := Node3D.new(); arm.position = Vector3(ax * 1.08, 7.2, 0); rig.add_child(arm)
		var aw := MeshInstance3D.new(); aw.mesh = Gfx.merge_boxes([[0.9, 3.0, 0.9, 0, -1.6, 0, tin]], true); aw.material_override = bm; arm.add_child(aw)
		var th := -0.62 if ax > 0.0 else 0.62   # (the thumb on the inside)
		var hand := MeshInstance3D.new(); hand.mesh = Gfx.merge_boxes([[1.2, 0.9, 1.2, 0, 0, 0, col], [1.26, 0.24, 0.34, 0, -0.34, 0.48, trim], [0.34, 0.5, 0.34, th, 0.05, 0.34, col]], true)
		hand.material_override = bm; hand.position = Vector3(0, -3.3, 0); arm.add_child(hand)
		arms.push_back(arm); hands.push_back(hand)
	# its laser: a thin line to where it will strike while it gathers, then the beam itself (one from each hand)
	var bc := Color(0.35, 0.85, 1.0) if us else Color(1.0, 0.3, 0.35)
	var aim_m := StandardMaterial3D.new(); aim_m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; aim_m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; aim_m.albedo_color = Color(bc, 0.4); aim_m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var hot_m: StandardMaterial3D = aim_m.duplicate(); hot_m.albedo_color = Color(bc.lightened(0.4), 0.92)
	if _beam_mesh == null: _beam_mesh = BoxMesh.new(); _beam_mesh.size = Vector3.ONE
	var beams: Array = []
	for i in 2:
		var bmi := MeshInstance3D.new(); bmi.mesh = _beam_mesh; bmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; bmi.visible = false; room.G.add_child(bmi); beams.push_back(bmi)
	robots[team] = {"node": n, "rig": rig, "mat": bm, "legs": legs, "eye_mat": eye_mat, "ant": ant, "ant_mat": am, "cells": cells, "lamps": lamps, "key": key, "arms": arms, "hands": hands,
		"beams": beams, "aim_mat": Gfx.see_through(aim_m), "hot_mat": Gfx.see_through(hot_m), "glow": bc, "ref": {"struck": _struck.bind(team, "robot")},
		"hp": ROBOT_HP, "state": "sleep", "t": 0.0, "pos": at, "yaw": PI if us else 0.0, "seg": 1, "box": null, "walk": 0.0, "foot": 0,
		"laser_cd": 1.0, "missile_cd": 1.5, "fist_cd": 2.0, "fist_i": 0, "stamp_cd": 1.0, "stamp_t": -1.0, "stamp_leg": 0, "charge": -1.0, "beam_t": 0.0, "lz": Vector3.ZERO, "ends": [],
		"aim": null, "aim_kind": "", "aim_t": 0.0, "snd_t": -9.0, "hit_t": -9.0, "fx_t": 0.0}
	_place(team)

## an AA cell standing on its end, 1.7 m (a toy soldier's height): black, a copper top, the silver button
static func battery_node() -> Node3D:
	var n := Node3D.new()
	for p in [[0.42, 1.2, 0.62, "1c1c1c", 0.45, 0.2], [0.425, 0.44, 1.42, "c87533", 0.3, 0.7], [0.43, 0.06, 1.2, "f4d35e", 0.3, 0.6], [0.15, 0.1, 1.69, "c9ced6", 0.25, 0.9], [0.4, 0.05, 0.03, "c9ced6", 0.25, 0.9]]:
		var mi := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = p[0]; c.bottom_radius = p[0]; c.height = p[1]; c.radial_segments = 18; mi.mesh = c
		mi.material_override = Gfx.std(Color(p[3]), p[4], p[5]); mi.position.y = p[2]; n.add_child(mi)
	return n

## the robot where it is now: its node, and its box (turned with it: the box round its turned footprint). It walks
## through whoever is in its way (they are pushed out of it) and crushes the toy boxes it treads on
func _place(team: String) -> void:
	var r: Dictionary = robots[team]; var p: Vector3 = r.pos; var yaw := float(r.yaw)
	var n: Node3D = r.node; n.position = p; n.rotation.y = yaw
	var c := absf(cos(yaw)); var s := absf(sin(yaw)); var hx := c * 3.6 + s * 1.8; var hz := s * 3.6 + c * 1.8
	if r.box != null: Phys.remove_collider(r.box)
	var b := Phys.add_collider(p.x - hx, p.y, p.z - hz, p.x + hx, p.y + 10.0, p.z + hz, "metal", r.ref); b.step = true; r.box = b   # (step: off the flow field's grid; it moves)
	if str(r.state) != "sleep": _shove(b)

func _shove(b: Phys.Box) -> void:
	for u in _bodies():
		var p: Vector3 = m.feet(u); var rr: float = Player.R if u is Player else float(u.R)
		if p.x + rr <= b.minx or p.x - rr >= b.maxx or p.z + rr <= b.minz or p.z - rr >= b.maxz or p.y >= b.maxy - 0.05 or p.y + (Player.HEIGHT if u is Player else 1.7) <= b.miny: continue
		var q := _out_of(b, p, rr)
		if u is Player: m.player.pos.x = q.x; m.player.pos.z = q.z
		else: u.pos.x = q.x; u.pos.z = q.z
	for c in m.world.crates:
		if c.dead or float(c.y) >= b.maxy: continue
		if float(c.x) > b.minx - 0.7 and float(c.x) < b.maxx + 0.7 and float(c.z) > b.minz - 0.7 and float(c.z) < b.maxz + 0.7: m.world.damage_crate(c, 9999.0, Vector3(c.x, float(c.y) + 0.6, c.z))
	for bt in batteries:
		if bt.state != "ground": continue
		var bp: Vector3 = bt.pos
		if bp.x + 0.45 <= b.minx or bp.x - 0.45 >= b.maxx or bp.z + 0.45 <= b.minz or bp.z - 0.45 >= b.maxz or bp.y >= b.maxy: continue
		var q2 := _out_of(b, bp, 0.45); bt.pos = q2; (bt.node as Node3D).position = q2 + Vector3(0, 0.42, 0); (bt.beacon as Node3D).position = q2 + Vector3(0, 8.0, 0)

## out of a box by its nearest side where there is room
func _out_of(b: Phys.Box, p: Vector3, rr: float) -> Vector3:
	var opts: Array = [Vector3(b.minx - rr - 0.05, p.y, p.z), Vector3(b.maxx + rr + 0.05, p.y, p.z), Vector3(p.x, p.y, b.minz - rr - 0.05), Vector3(p.x, p.y, b.maxz + rr + 0.05)]
	opts.sort_custom(func(qa: Vector3, qb: Vector3) -> bool: return p.distance_to(qa) < p.distance_to(qb))
	for q: Vector3 in opts:
		if Phys.collide_at(q.x, q.y + 0.05, q.z, rr, 1.6) == null: return q
	return opts[0]

# ---------------- the two sides ----------------
func populate() -> void:
	for i in 6: m.add_unit("us", "soldier", SPAWNS.us[i], {"job": "guard" if i == 0 else "push", "idx": i})
	for i in ENEMY_SQUAD.size():
		var q: Array = ENEMY_SQUAD[i]; var at: Vector3 = SPAWNS.them[i % 6] + Vector3(randf_range(-1.5, 1.5), 0, randf_range(-1.0, 1.0))
		m.add_unit("them", q[0], at, {"gun": q[1], "job": q[2], "idx": i, "tint": i % 4})
	for t in ["us", "them"]:
		for i in ToyMatch.BOTS: m.add_unit(t, "rc", BOT_SPAWN[t][i], {"job": "bot", "idx": i, "tint": i})

func on_respawn(u, _team: String) -> void:
	if u is Player: return
	u.k.bat = null; u.k.prey = null; u.k.buddy = null; u.k.style = {}; u.k.look = Vector3(0, 0, 0)

func spawn_at(team: String, who := "") -> Vector3:
	if who == "player": return Vector3(0, 0, 50) if team == "us" else Vector3(0, 0, -50)
	var bot := who == "bot"; var L: Array = BOT_SPAWN[team] if bot else SPAWNS[team]
	for k in 8:
		var p: Vector3 = L[randi() % L.size()] + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1))
		if Phys.collide_at(p.x, 0.05, p.z, 0.7 if bot else 0.5, 2.1 if bot else 1.8) == null: return p
	return L[0]

static func _other(team: String) -> String: return "them" if team == "us" else "us"
## its robot is no longer asleep (its batteries are no use to that side any more)
func _awake(team: String) -> bool: return str(robots[team].state) != "sleep"
## its robot is up and about (waking, walking or fighting)
func _up(team: String) -> bool: return str(robots[team].state) in ["wake", "march", "fight"]
func _any_asleep() -> bool: return not _awake("us") or not _awake("them")
func fx() -> Fx: return m.fx

## everyone a side's robot fights: the other side's toys, and you when it is theirs
func _foes(team: String) -> Array:
	var out: Array = m.units(_other(team))
	if team == "them" and m.player_in(): out.push_back(m.player)
	return out

func _bodies() -> Array:
	var out: Array = m.units("us") + m.units("them")
	if m.player_in(): out.push_back(m.player)
	return out

# ---------------- the turn ----------------
func update(dt: float) -> void:
	var live := phase == "play"
	for t in robots: _tick(t, dt, live)
	_shots(dt); _bits(dt)
	for t in forts: _fort_tick(t, dt)
	if phase == "end":
		end_t -= dt
		if end_t <= 0.0:
			phase = "done"
			if winner == "us": m.game.win_match()
			else: m.game.lose_match()
		return
	if phase != "play": return
	if _any_asleep():   # (the batteries come down while a robot still sleeps)
		drop_t -= dt
		var free := batteries.filter(func(b): return b.state == "fall" or b.state == "ground").size()
		if drop_t <= 0.0:
			if free < MAX_FREE: _drop(); drop_t = DROP_EVERY
			else: drop_t = 3.0
	for b in batteries: _battery(b, dt)
	_you(dt)
	_plan_t -= dt
	if _plan_t <= 0.0: _plan_t = 0.8; _plan()

func _drop() -> void:
	var d: Array = DROPS[drops % DROPS.size()]; drops += 1
	var p: Vector3 = d[0] + Vector3(randf_range(-1.5, 1.5), 0, randf_range(-1.0, 1.0) if d[0].y > 0.0 else randf_range(-2.0, 2.0))
	var n := battery_node(); n.position = Vector3(p.x, FALL_Y, p.z); room.G.add_child(n)
	var chute := Node3D.new(); n.add_child(chute); chute.position.y = 4.6
	var cm := MeshInstance3D.new(); var sm := SphereMesh.new(); sm.radius = 2.2; sm.height = 2.2; sm.is_hemisphere = true; cm.mesh = sm; cm.material_override = Gfx.std(Color("e63946"), 0.8); chute.add_child(cm)
	for sx in [-1, 1]:
		for sz in [-1, 1]:
			var line := MeshInstance3D.new(); var lb := BoxMesh.new(); lb.size = Vector3(0.04, 3.2, 0.04); line.mesh = lb; line.material_override = Gfx.std(Color("f2f2f2"), 0.8)
			line.position = Vector3(sx * 0.9, -1.4, sz * 0.9); line.rotation = Vector3(-sz * 0.5, 0, sx * 0.5); chute.add_child(line)
	var beacon := MeshInstance3D.new(); var bc := CylinderMesh.new(); bc.top_radius = 0.22; bc.bottom_radius = 0.22; bc.height = 16.0; beacon.mesh = bc
	var bmat := StandardMaterial3D.new(); bmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; bmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; bmat.albedo_color = Color(1.0, 0.85, 0.2, 0.32); bmat.cull_mode = BaseMaterial3D.CULL_DISABLED
	beacon.material_override = Gfx.see_through(bmat); beacon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; beacon.visible = false; room.G.add_child(beacon)
	var land := Vector3(p.x, Phys.ground_at(p.x, FALL_Y, p.z, 0.45), p.z)
	batteries.push_back({"pos": Vector3(p.x, FALL_Y, p.z), "land": land, "state": "fall", "by": null, "node": n, "chute": chute, "beacon": beacon, "idle": 0.0, "pull": 0.0, "pull_team": "", "spot": d[1], "fly_t": 0.0, "from": Vector3.ZERO, "team": "", "cell": 0})
	Snd.play("swoosh"); m.game.say_banner("건전지 투하", str(d[1]) + "에 떨어집니다", 2.0)

func _battery(b: Dictionary, dt: float) -> void:
	if b.state == "slot" or b.state == "gone": return   # (its node is gone: the robot shows its own cell)
	var n: Node3D = b.node
	match b.state:
		"fall":
			var gy := Phys.ground_at(b.pos.x, b.pos.y, b.pos.z, 0.45)
			b.pos.y = maxf(gy, b.pos.y - 6.5 * dt); n.position = b.pos; n.rotation.y += dt * 0.8
			if b.pos.y <= gy + 0.001: _land(b, gy)
		"ground":
			b.idle = float(b.idle) + dt
			if float(b.idle) > FIZZLE and float(b.pull) <= 0.0:   # flat: a puff, and it is gone
				b.state = "gone"; n.queue_free(); (b.beacon as Node3D).queue_free()
				if fx(): fx().puff(b.pos + Vector3(0, 0.5, 0), 6, 0.5, 0.6)
				m.game.say_feed("건전지가 방전되어 사라졌습니다"); return
			_pulls(b, dt)
		"carried":
			var c = b.by
			if c is Player: b.pos = m.player.pos + Vector3(0, 1.0 * m.player.size, 0); n.visible = false
			else: b.pos = c.pos + Vector3(0, c.H + 0.45, 0); n.visible = true; n.position = b.pos; n.rotation = Vector3(0, c.yaw + PI / 2, PI / 2)
		"fly":
			b.fly_t = float(b.fly_t) + dt; var f := clampf(float(b.fly_t) / 0.6, 0.0, 1.0)
			var r: Dictionary = robots[b.team]; var cell: Node3D = r.cells[int(b.cell)]
			var to := cell.global_position; var arc := sin(f * PI) * 2.5
			n.position = (b.from as Vector3).lerp(to, f) + Vector3(0, arc, 0); n.rotation = Vector3(0, 0, PI / 2 * (1.0 - f))
			if f >= 1.0: b.state = "slot"; n.queue_free(); cell.visible = true; _lit(b.team)

func _land(b: Dictionary, gy: float) -> void:
	b.state = "ground"; b.pos.y = gy; b.idle = 0.0; (b.chute as Node3D).queue_free(); b.chute = null
	var n: Node3D = b.node; n.position = b.pos + Vector3(0, 0.42, 0); n.rotation = Vector3(0, n.rotation.y, PI / 2)
	var bc: Node3D = b.beacon; bc.visible = true; bc.position = b.pos + Vector3(0, 8.0, 0)
	Snd.play("thump", 1.0, b.pos); if fx(): fx().puff(b.pos + Vector3(0, 0.3, 0), 5, 0.6, 0.5)

## who is pulling it free: a second beside it, by one side only (with both sides beside it, nobody gets anywhere). A side
## whose robot is up has no use for one: its toys (and you, when it is ours) leave them be
func _pulls(b: Dictionary, dt: float) -> void:
	var near := {"us": [], "them": []}
	if m.player_in() and _beside(m.player.pos, b.pos) and carry == null and not _awake("us"): near.us.push_back(m.player)
	for t in ["us", "them"]:
		if _awake(t): continue
		for u in m.units(t):
			if u.k.carrying == null and u.type != "rc" and _beside(u.pos, b.pos): near[t].push_back(u)
	var side := ""
	if not near.us.is_empty() and near.them.is_empty(): side = "us"
	elif not near.them.is_empty() and near.us.is_empty(): side = "them"
	if side == "" or (b.pull_team != "" and b.pull_team != side): b.pull = maxf(0.0, float(b.pull) - dt * 2.0); b.pull_team = side if float(b.pull) <= 0.0 else b.pull_team; return
	b.pull_team = side; b.pull = float(b.pull) + dt / PICK_T
	if float(b.pull) >= 1.0:
		var who = near[side][0]
		if side == "us" and near.us.has(m.player): who = m.player
		_take(b, who)

func _beside(p: Vector3, q: Vector3) -> bool: return Vector2(p.x - q.x, p.z - q.z).length() < PICK_R and absf(p.y - q.y) < 1.8

func _take(b: Dictionary, who) -> void:
	b.state = "carried"; b.by = who; b.pull = 0.0; b.pull_team = ""; (b.beacon as Node3D).visible = false
	Snd.play("pickup_ammo", 1.0, b.pos)
	if who is Player:
		carry = b; prev_gun = m.guns.cur; m.guns.lock_to = "pistol"; m.guns.force_to("pistol"); m.player.carry_mul = CARRY_MUL
		m.game.say_banner("건전지 확보", "아군 로봇으로 가져가세요 · 다트 권총과 30cm 자만 쓸 수 있습니다", 2.4)
	else:
		who.k.carrying = b; who.k.job = "carry"; who.k.style = STYLES[randi() % STYLES.size()].duplicate()
		if who.k.team == "them":   # their carrier keeps clear of where you stand
			for nname in m.nodes:
				if (m.nodes[nname] as Vector3).distance_to(m.player.pos) < 14.0: who.k.style["@" + nname] = 40.0
		who.k.repath = true; who.k.think_t = 0.0
		m.game.say_feed("아군이 건전지를 확보했습니다" if who.k.team == "us" else "상대가 건전지를 가져갑니다!")

## it falls where its carrier fell
func _drop_from(b: Dictionary, at: Vector3) -> void:
	var gy := Phys.ground_at(at.x, at.y + 1.0, at.z, 0.45)
	b.state = "ground"; b.by = null; b.pos = Vector3(at.x, gy, at.z); b.idle = 0.0; b.pull = 0.0; b.pull_team = ""
	var n: Node3D = b.node; n.visible = true; n.position = b.pos + Vector3(0, 0.42, 0); n.rotation = Vector3(0, randf() * TAU, PI / 2)
	var bc: Node3D = b.beacon; bc.visible = true; bc.position = b.pos + Vector3(0, 8.0, 0)
	Snd.play("thud", 1.0, b.pos)

func _deliver(b: Dictionary, team: String) -> void:
	var c = b.by
	b.from = (m.player.pos + Vector3(0, 1.2 * m.player.size, 0)) if c is Player else (b.node as Node3D).position
	b.state = "fly"; b.fly_t = 0.0; b.team = team; b.by = null; (b.node as Node3D).visible = true
	slots[team] = mini(NEED, int(slots[team]) + 1); b.cell = int(slots[team]) - 1
	Snd.play("toy_mag_in", 1.0, ROBOT[team]); Snd.play("charge", 1.0, ROBOT[team])
	if c is Player:
		carry = null; _unlock()
		var pay := 0 if m.game.replay else DELIVER_PAY * Store.PAY
		if pay > 0: Store.save.money += pay; m.game.stats.earned += pay; Store.persist(); Snd.play("coin"); m.game._say(m.game.on_pay, [pay])
		m.game._say(m.game.feed, ["건전지 충전 · 아군 로봇 %d/%d" % [slots[team], NEED], pay, false])
	elif c != null:
		c.k.carrying = null; c.k.job = c.k.base_job; c.k.repath = true
		m.game.say_feed(("아군 로봇 충전 %d/%d" if team == "us" else "상대 로봇 충전 %d/%d") % [slots[team], NEED])
	if team == "them": Snd.play("alarm"); m.game.say_banner("상대 로봇 %d/%d" % [slots.them, NEED], "상대가 건전지를 꽂았습니다", 1.8)
	elif not (c is Player): m.game.say_banner("아군 로봇 %d/%d" % [slots.us, NEED], "아군 병정이 건전지를 꽂았습니다", 1.6)

## the lamps over its slots (green for each one in), and three in: it wakes
func _lamps(team: String) -> void:
	var r: Dictionary = robots[team]
	for i in 3:
		var lm: StandardMaterial3D = (r.lamps[i] as MeshInstance3D).material_override
		var on := i < int(slots[team]); lm.emission = Color("3dff6e") if on else Color("ff3b30"); lm.albedo_color = Color("0f4a1c") if on else Color("5a1010"); lm.emission_energy_multiplier = 1.4 if on else 0.6

func _lit(team: String) -> void:
	_lamps(team)
	if int(slots[team]) >= NEED and str(robots[team].state) == "sleep" and phase == "play": _start_wake(team)

func _unlock() -> void:
	m.guns.lock_to = ""; m.player.carry_mul = 1.0
	if prev_gun != "" and prev_gun != "pistol": m.guns.switch_to(prev_gun)

## you: pulling one beside you, carrying one home
func _you(dt: float) -> void:
	pull = 0.0
	if carry != null:
		if m.player_in() and not _awake("us") and Vector2(m.player.pos.x - ZONE.us.x, m.player.pos.z - ZONE.us.z).length() < ZONE_R and absf(m.player.pos.y) < 2.0: _deliver(carry, "us")
	else:
		for b in batteries:
			if b.state == "ground" and b.pull_team == "us" and _beside(m.player.pos, b.pos): pull = float(b.pull)
	# the toys' carriers, each at its own gate (whether or not you carry one yourself)
	for u in m.units("them") + m.units("us"):
		var b = u.k.carrying
		if b == null or _awake(u.k.team): continue
		var z: Vector3 = ZONE[u.k.team]
		if Vector2(u.pos.x - z.x, u.pos.z - z.z).length() < ZONE_R and absf(u.pos.y - z.y) < 2.0: _deliver(b, u.k.team)

func player_carrying() -> bool: return carry != null

func on_player_down() -> void:
	if carry != null: var b = carry; carry = null; _unlock(); _drop_from(b, m.player.pos); m.game.say_feed("건전지를 떨어뜨렸습니다")

func on_kill(e: Enemies.Foe, _by: String) -> void:
	if e.k.carrying != null: var b = e.k.carrying; e.k.carrying = null; _drop_from(b, e.pos); m.game.say_feed("상대가 건전지를 떨어뜨렸습니다")

func on_ally_down(a: Enemies.Foe, _by: String) -> void:
	if a.k.carrying != null: var b = a.k.carrying; a.k.carrying = null; _drop_from(b, a.pos)

## who does what: a runner for each battery lying free (two at most a side; none once its robot is up), hunters after the
## other side's carriers, two to see each of our own carriers home, the rest at their posts (guards at the gate, the others
## in the middle; once their robot is up, before the other side's gate)
func _plan() -> void:
	var free := batteries.filter(func(b): return b.state == "ground" or b.state == "fall")
	for team in ["us", "them"]:
		var up := _awake(team); var mine: Array = m.units(team).filter(func(u): return u.type != "rc")   # (the robots go their own way: _bot_goal)
		for u in mine:
			if u.k.carrying != null: u.k.job = "carry"; continue
			if u.k.job == "run" and (up or not free.has(u.k.bat)): u.k.job = u.k.base_job; u.k.bat = null
			if u.k.job in ["hunt", "escort", "smash"]: u.k.job = u.k.base_job
			if up and u.k.job == "push": u.k.job = "smash"
		if not up:
			var runners: Array = mine.filter(func(u): return u.k.job == "run")
			for b in free:
				if runners.size() >= (1 if team == "us" else 2): break   # (ours send one: the other battery is yours)
				if runners.any(func(r): return r.k.bat == b): continue
				if team == "us" and m.player_in() and m.player.pos.distance_to(b.pos) < 16.0 and carry == null: continue   # yours: they leave it to you
				var best = null; var bd := INF
				for u in mine:
					if u.k.job == "carry" or u.k.job == "run": continue
					var d: float = u.pos.distance_to(b.pos) + (25.0 if u.k.base_job == "guard" else 0.0)
					if d < bd: bd = d; best = u
				if best != null: best.k.job = "run"; best.k.bat = b; runners.push_back(best)
		var theirs: Array = m.units(_other(team)).filter(func(u): return u.k.carrying != null)
		if team == "them" and carry != null and m.after(m.player): theirs.push_back(m.player)
		for c in theirs:
			var free_u: Array = mine.filter(func(u): return u.k.job in ["push", "guard", "smash"])
			free_u.sort_custom(func(a, b2): return a.pos.distance_to(m.feet(c)) < b2.pos.distance_to(m.feet(c)))
			for i in mini(3, free_u.size()): free_u[i].k.job = "hunt"; free_u[i].k.prey = c
		var own: Array = mine.filter(func(u): return u.k.carrying != null)
		if team == "us" and carry != null and m.player_in(): own.push_back(m.player)
		for c in own:
			var free_u: Array = mine.filter(func(u): return u.k.job in ["push", "guard"] and u.k.base_job != "guard")
			free_u.sort_custom(func(a, b2): return a.pos.distance_to(m.feet(c)) < b2.pos.distance_to(m.feet(c)))
			for i in mini(2, free_u.size()): free_u[i].k.job = "escort"; free_u[i].k.buddy = c

func goal(u: Enemies.Foe) -> Dictionary:
	var team: String = u.k.team; var idx := int(u.k.spawn_opts.get("idx", 0))
	match str(u.k.job):
		"carry": return {"at": ZONE[team], "near": 1.5, "hurry": true, "bias": u.k.style}
		"run":
			var b = u.k.bat
			if b == null: return {}
			return {"at": b.land if b.state == "fall" else b.pos, "near": 1.0, "hurry": true}
		"hunt":
			if not m.after(u.k.prey): return {"at": PUSH[team][idx % 6], "near": 2.0}
			return {"at": m.taken(u.k.prey), "near": 9.0}
		"escort":
			if not m.alive(u.k.buddy): return {"at": PUSH[team][idx % 6], "near": 2.0}
			var bp: Vector3 = m.feet(u.k.buddy); var side := Vector3(3.0 if idx % 2 else -3.0, 0, 2.5 if team == "us" else -2.5)
			return {"at": bp + side, "near": 2.5}
		"smash": return {"at": SIEGE[_other(team)][idx % 3], "near": 3.0}
		"guard":
			u.k.look = Vector3(0, 0, 0); return {"at": GUARD[team][idx % 3], "near": 1.2}
		"bot": return _bot_goal(u, team, idx)
	u.k.look = Vector3(0, 0, 0)
	return {"at": PUSH[team][idx % 6], "near": 2.5}

## a robot: after the other side's nearest carrier on the floor (you too, carrying, if it is theirs); its side's robot awake,
## before the other side's gate; else at its post in the middle of the room
func _bot_goal(u: Enemies.Foe, team: String, idx: int) -> Dictionary:
	var best = null; var bd := BOT_CHASE
	for c in m.units(_other(team)):
		if c.k.carrying == null or c.pos.y > 0.5: continue
		var d: float = u.pos.distance_to(c.pos)
		if d < bd: bd = d; best = c
	if team == "them" and carry != null and m.after(m.player) and m.player.pos.y < 0.5 and u.pos.distance_to(m.player.pos) < bd: best = m.player
	if best != null: return {"at": m.taken(best), "near": 2.0}
	u.k.look = Vector3(0, 0, 0)
	if _awake(team): return {"at": BOT_SIEGE[_other(team)][idx % 2], "near": 2.5}
	return {"at": BOT_POST[team][idx % 2], "near": 2.5}

func hold(_u: Enemies.Foe) -> bool: return phase != "play"

## nobody of the other side in sight: their robot, else the nearest of their fortress's blocks, if it is in sight and in
## range (looked for twice a second)
func spare_target(u: Enemies.Foe):
	if phase != "play": return null
	if float(u.k.get("st_t", -9.0)) > m.clock: return u.k.get("st")
	u.k.st_t = m.clock + 0.5; u.k.st = null
	var foe := _other(str(u.k.team)); var eye: Vector3 = u.pos + Vector3(0, u.eye_h * u.scale, 0); var sight := float(u.k.sight)
	var fr: Dictionary = robots[foe]
	if fr.box != null:
		var rc: Vector3 = (fr.pos as Vector3) + Vector3(0, 5.0, 0)
		if eye.distance_to(rc) < sight and _sees(eye, rc, fr.ref): u.k.st = rc; return rc
	var F: Dictionary = forts[foe]
	if bool(F.down): return null
	var best = null; var bd := sight
	for b: Phys.Box in F.boxes + F.gate_boxes:
		var p := Vector3(clampf(eye.x, b.minx, b.maxx), clampf(eye.y, b.miny + 0.5, b.maxy - 0.3), clampf(eye.z, b.minz, b.maxz))
		var d := eye.distance_to(p)
		if d < bd: bd = d; best = p
	if best != null and _sees(eye, best, F.ref): u.k.st = best; return best
	return null

## nothing but the thing whose box carries this ref between a and b (b on it or in it)
func _sees(a: Vector3, b: Vector3, ref) -> bool:
	var v := b - a; var l := v.length()
	if l < 0.01: return true
	if not Phys.raycast_static(a, v / l, l + 0.6): return false
	return Phys.rh_box != null and is_same(Phys.rh_box.ref, ref)

## ...from a robot's hand or chest: from where the way out leaves its own box (its own box is no wall to what it fires)
func _sees_from(team: String, a: Vector3, b: Vector3, ref) -> bool:
	var v := b - a
	if v.length() < 0.01: return true
	return _sees(_out(team, a, v.normalized()), b, ref)

## where a ray from inside a robot's own box leaves it (a little past), or where it starts when it is not inside
func _out(team: String, o: Vector3, d: Vector3) -> Vector3:
	var b = robots[team].box
	if b == null or o.x < b.minx or o.x > b.maxx or o.y < b.miny or o.y > b.maxy or o.z < b.minz or o.z > b.maxz: return o
	var t := INF
	if d.x > 1e-6: t = minf(t, (b.maxx - o.x) / d.x)
	elif d.x < -1e-6: t = minf(t, (b.minx - o.x) / d.x)
	if d.y > 1e-6: t = minf(t, (b.maxy - o.y) / d.y)
	elif d.y < -1e-6: t = minf(t, (b.miny - o.y) / d.y)
	if d.z > 1e-6: t = minf(t, (b.maxz - o.z) / d.z)
	elif d.z < -1e-6: t = minf(t, (b.minz - o.z) / d.z)
	return o if t == INF else o + d * (t + 0.05)

# ---------------- hits on the robots and the fortresses ----------------
## a shot, a toy's round or the ruler has struck a robot's or a fortress's box (Guns, Proj): side "you", "us" or "them".
## Nobody hurts his own side's. True when it counted
func _struck(dmg: float, at: Vector3, side: String, blast_hit: bool, team: String, what: String) -> bool:
	if phase != "play" or side == team or (side == "you" and team == "us"): return false
	hurt(team, what, dmg * float((BLAST if blast_hit else SMALL)[what]), at)
	return true

## a blast of yours (a bottle rocket, the slingshot's ball) went off here: the other side's robot and fortress take it,
## all of it on the spot, less further off
func blast(c: Vector3, radius: float, direct: float, splash: float, side: String) -> bool:
	if phase != "play": return false
	var hit := false
	for t in ["us", "them"]:
		if t == side or (side == "you" and t == "us"): continue
		var r: Dictionary = robots[t]
		if r.box != null:
			var d := _box_dist(r.box, c)
			if d <= 0.6: hurt(t, "robot", direct * float(BLAST.robot), c); hit = true
			elif d < radius: hurt(t, "robot", splash * (1.0 - d / radius) * float(BLAST.robot), c); hit = true
		var F: Dictionary = forts[t]
		if bool(F.down): continue
		var fd := _fort_dist(F, c)
		if fd <= 0.6: hurt(t, "fort", direct * float(BLAST.fort), c); hit = true
		elif fd < radius: hurt(t, "fort", splash * (1.0 - fd / radius) * float(BLAST.fort), c); hit = true
	return hit

static func _box_dist(b: Phys.Box, p: Vector3) -> float:
	return p.distance_to(Vector3(clampf(p.x, b.minx, b.maxx), clampf(p.y, b.miny, b.maxy), clampf(p.z, b.minz, b.maxz)))

static func _fort_dist(F: Dictionary, p: Vector3) -> float:
	var d := INF
	for b: Phys.Box in F.boxes + F.gate_boxes: d = minf(d, _box_dist(b, p))
	return d

static func _seg_dist(p: Vector3, a: Vector3, b: Vector3) -> float:
	var ab := b - a; var l2 := ab.length_squared()
	var t := 0.0 if l2 < 0.0001 else clampf((p - a).dot(ab) / l2, 0.0, 1.0)
	return p.distance_to(a + ab * t)

func hurt(team: String, what: String, dmg: float, at: Vector3) -> void:
	if phase != "play" or dmg <= 0.0: return
	if what == "robot":
		var r: Dictionary = robots[team]
		if str(r.state) == "down": return
		r.hp = maxf(0.0, float(r.hp) - dmg); r.hit_t = m.clock
		if m.clock - float(r.snd_t) > 0.12: r.snd_t = m.clock; Snd.play("metal", 0.8, at)
		if fx() and randf() < 0.5: fx().sparks(at, 3, [1.0, 0.85, 0.5], 3.0)
		if float(r.hp) <= 0.0: _robot_down(team)
		return
	var F: Dictionary = forts[team]
	if bool(F.down): return
	F.hp = maxf(0.0, float(F.hp) - dmg); F.hit_t = m.clock
	if m.clock - float(F.snd_t) > 0.15: F.snd_t = m.clock; Snd.play("thud", 0.8, at)
	_cracks(team)
	if float(F.hp) <= 0.0:
		_crumble(team)
		m.game.say_banner("상대 요새 붕괴!" if team == "them" else "아군 요새 붕괴", "승리!" if team == "them" else "패배", 2.4)
		_end(_other(team), "fort")

## one of the robots' blows reaches someone: a toy of theirs is hurt as ours hurt it (no pay to you), one of ours loses
## health, you take it (harder: you have more to lose)
func _hit_unit(team: String, u, dmg: float, from: Vector3, sure := false) -> void:
	if u is Player:
		if m.player_in(): m.player.hurt(dmg * PLAYER_MUL, from, "body", sure)
		return
	if not m.alive(u): return
	var at: Vector3 = u.pos + Vector3(0, 1.0, 0); var dir := at - from; dir.y = 0.0
	if team == "us": u.k.by_ally = true; m.en.damage(u, dmg, at, dir.normalized() if dir.length() > 0.01 else Vector3(0, 0, 1), false); u.k.by_ally = false
	else: m.hurt_ally(u, dmg, from, at, false)

## a fortress loses its flags and roofs as it is knocked about (at three quarters, half and a quarter left)
func _cracks(team: String) -> void:
	var F: Dictionary = forts[team]; var f := float(F.hp) / FORT_HP
	var lv := 3 if f <= 0.25 else (2 if f <= 0.5 else (1 if f <= 0.75 else 0))
	while int(F.crack) < lv:
		F.crack = int(F.crack) + 1; var k := int(F.crack)
		var which: Array = [0] if k == 1 else ([1] if k == 2 else [0, 1])
		for i: int in which:
			var tw: Vector3 = F.towers[i]; var top: Array = F.tops[i]
			if k < 3: (top[0] as Node3D).visible = false; (top[1] as Node3D).visible = false
			else: (top[2] as Node3D).visible = false
			if fx(): fx().chunks(tw + Vector3(0, 1.0, 0), 6, 0.5, "wood"); fx().puff(tw + Vector3(0, 1.0, 0), 6, 0.4, 1.0)
			_fling(team, tw + Vector3(0, 2.0, 0), 4)
		Snd.play("crack", 1.0, F.towers[0])

## the fortress goes: blasts all along it, its blocks thrown about, the walls gone
func _crumble(team: String) -> void:
	var F: Dictionary = forts[team]
	if bool(F.down): return
	F.down = true; F.hp = 0.0; (F.node as Node3D).visible = false; (F.gate as Node3D).visible = false
	for b: Phys.Box in F.boxes + F.gate_boxes:
		Phys.remove_collider(b)
		var c := Vector3((b.minx + b.maxx) / 2.0, (b.miny + b.maxy) / 2.0, (b.minz + b.maxz) / 2.0)
		if fx() and randf() < 0.6: fx().explode(c, true, [1.0, 0.55, 0.3]); fx().chunks(c, 8, 0.5, "wood")
	F.gate_boxes = []
	for q: Array in F.tops:
		for n: Node3D in q: n.visible = false
	var gz: float = GATE_Z[team]
	_fling(team, Vector3(-6.0, 3.0, gz), 7); _fling(team, Vector3(6.0, 3.0, gz), 7)
	Snd.play("boom"); Snd.play("quake"); Music.blast(Vector3(0, 2, gz)); m.player.shake = maxf(m.player.shake, 0.6)

## its gate knocked out (by its own robot, on its way out)
func _gate_break(team: String) -> void:
	var F: Dictionary = forts[team]
	if bool(F.open) or bool(F.down): return
	F.open = true; (F.gate as Node3D).visible = false
	for b: Phys.Box in F.gate_boxes: Phys.remove_collider(b)
	F.gate_boxes = []
	var gz: float = GATE_Z[team]; var gp := Vector3(0, 2.5, gz)
	if fx(): fx().explode(gp, true, [1.0, 0.7, 0.3]); fx().puff(Vector3(0, 1.0, gz), 10, 0.6, 1.4); fx().chunks(gp, 8, 0.5, "wood")
	_fling(team, gp, 8)
	Snd.play("boom", 1.0, gp); Snd.play("crack", 1.0, gp); Music.blast(gp)
	m.player.shake = maxf(m.player.shake, clampf(0.6 - m.player.pos.distance_to(gp) * 0.01, 0.0, 0.6))

## blocks thrown off a fortress: they fly, fall, bounce and are gone
func _fling(team: String, at: Vector3, n: int) -> void:
	if _bit_mesh == null: _bit_mesh = BoxMesh.new(); _bit_mesh.size = Vector3(1.0, 0.6, 0.6)
	var cols: Array = forts[team].cols; var out_z := -1.0 if team == "us" else 1.0
	for i in n:
		if bits.size() >= 30: var old: Dictionary = bits.pop_front(); (old.node as Node3D).queue_free()
		var mi := MeshInstance3D.new(); mi.mesh = _bit_mesh; mi.material_override = _mat(str(cols[i % 2])); mi.position = at + Vector3(randf_range(-1.5, 1.5), randf_range(-0.5, 0.5), 0.0); room.G.add_child(mi)
		mi.scale = Vector3.ONE * randf_range(0.6, 1.3)
		bits.push_back({"node": mi, "vel": Vector3(randf_range(-6.0, 6.0), randf_range(5.0, 11.0), out_z * randf_range(2.0, 9.0)), "spin": Vector3(randf_range(-8, 8), randf_range(-8, 8), randf_range(-8, 8)), "t": 0.0})

func _bits(dt: float) -> void:
	for i in range(bits.size() - 1, -1, -1):
		var q: Dictionary = bits[i]; q.t = float(q.t) + dt
		var n: Node3D = q.node; var v: Vector3 = q.vel; v.y -= 18.0 * dt
		var p := n.position + v * dt
		if p.y < 0.3: p.y = 0.3; v = Vector3(v.x * 0.45, absf(v.y) * 0.25, v.z * 0.45); q.spin = (q.spin as Vector3) * 0.5
		q.vel = v; n.position = p; n.rotation += (q.spin as Vector3) * dt
		if float(q.t) > 3.0: n.queue_free(); bits.remove_at(i)

func _fort_tick(team: String, dt: float) -> void:
	var F: Dictionary = forts[team]
	if bool(F.down) or int(F.crack) < 2 or not fx(): return
	F.smoke_t = float(F.smoke_t) - dt
	if float(F.smoke_t) > 0.0: return
	F.smoke_t = 0.3 if int(F.crack) == 2 else 0.18
	var tw: Vector3 = F.towers[randi() % 2]
	fx().puff(tw + Vector3(randf_range(-1.0, 1.0), 1.2, randf_range(-1.0, 1.0)), 1, 0.25, 1.2)

## a robot is down, or a fortress: the side that did it has won (the result a moment later)
func _end(win: String, why: String) -> void:
	if phase != "play": return
	phase = "end"; winner = win; end_t = END_T; m.player.invuln = 1e9
	if win != "us": lose_stamp = "패배"; lose_title = "아군 로봇이 쓰러졌습니다" if why == "robot" else "아군 요새가 무너졌습니다"
	if carry != null: var b = carry; carry = null; _unlock(); _drop_from(b, m.player.pos)
	for t in robots: robots[t].charge = -1.0; _beams_off(robots[t])

# ---------------- the robots ----------------
func _start_wake(team: String) -> void:
	var r: Dictionary = robots[team]; var us := team == "us"
	r.state = "wake"; r.t = 0.0
	Snd.play("charge", 1.0, r.pos); Snd.play("revive", 1.0, r.pos)
	m.game.say_banner("아군 로봇 가동!" if us else "상대 로봇 가동!", "전원 100% · 거대 로봇이 깨어나 싸우러 나갑니다" if us else "상대 거대 로봇이 깨어났습니다 · 블록 다리로 나옵니다", 3.0)
	if not us: Snd.play("alarm")
	# the batteries that side carries are no use to it now: they fall where they are
	if us and carry != null: var b = carry; carry = null; _unlock(); _drop_from(b, m.player.pos)
	for u in m.units(team):
		if u.k.carrying != null: var b2 = u.k.carrying; u.k.carrying = null; u.k.job = u.k.base_job; _drop_from(b2, u.pos)
	_plan_t = 0.0

func _eyes(r: Dictionary, on: float) -> void:
	var em: StandardMaterial3D = r.eye_mat
	em.emission_energy_multiplier = on * 4.0; em.albedo_color = Color("30343b").lerp(Color("fff3a0"), on)

func _tick(team: String, dt: float, live: bool) -> void:
	var r: Dictionary = robots[team]; r.t = float(r.t) + dt
	var st := str(r.state)
	match st:
		"sleep": (r.key as Node3D).rotation.z += dt * (0.4 + slots[team] * 0.6)   # the key turns faster as it fills
		"wake": _waking(team, r, dt, live)
		"march": _marching(team, r, dt, live)
		"fight": _fighting(team, r, dt, live)
		"down": _falling(r, dt)
	if st in ["wake", "march", "fight"]: (r.key as Node3D).rotation.z += dt * 7.0
	_wear(r, dt)
	var fl := clampf(1.0 - (m.clock - float(r.hit_t)) / 0.12, 0.0, 1.0) * 0.7   # a hit: a flash of the tin
	var bm: StandardMaterial3D = r.mat
	if absf(bm.emission_energy_multiplier - fl) > 0.001: bm.emission_energy_multiplier = fl

## waking: its eyes light, its antenna blinks, it shudders and raises its arms; a rocket fist knocks its own gate out
func _waking(team: String, r: Dictionary, dt: float, live: bool) -> void:
	var t := float(r.t); var before := t - dt
	_eyes(r, clampf(t / 1.2, 0.0, 1.0))
	(r.ant_mat as StandardMaterial3D).emission_energy_multiplier = 3.0 if fmod(t, 0.4) < 0.2 else 0.3
	var lift := smoothstep(0.6, 1.6, t)
	for a: Node3D in r.arms: a.rotation.x = -lift * 1.5   # both arms up in front of it
	(r.rig as Node3D).position = Vector3(sin(t * 40.0) * 0.05 * (1.0 - lift), 0, 0)   # a shudder as it starts
	if before < 1.8 and t >= 1.8 and live and not bool(forts[team].open): _launch_fist(team, 1, Vector3(0, 2.4, GATE_Z[team]), "gate")
	if t >= WAKE_T:
		r.state = "march"; r.t = 0.0; r.seg = 1; (r.rig as Node3D).position = Vector3.ZERO
		(r.ant_mat as StandardMaterial3D).emission_energy_multiplier = 2.0
		m.game.say_feed("아군 로봇이 블록 다리로 출동합니다" if team == "us" else "상대 로봇이 블록 다리로 나옵니다")

## walking out along its way: turning toward the next point (on the spot when it is well off it), then on; a footfall
## at each step that shakes the floor. It fires its missiles and stamps on whoever comes near as it goes
func _marching(team: String, r: Dictionary, dt: float, live: bool) -> void:
	var L: Array = LANE[team]
	if live and not bool(forts[team].open): _gate_break(team)
	if float(r.stamp_t) >= 0.0: _stamping(team, r, dt, live); return
	if int(r.seg) >= L.size(): r.state = "fight"; r.t = 0.0; return
	var to: Vector3 = L[int(r.seg)]; var pos: Vector3 = r.pos; var d := Vector2(to.x - pos.x, to.z - pos.z)
	if d.length() < 0.05:
		r.pos = Vector3(to.x, pos.y, to.z); r.seg = int(r.seg) + 1
		if int(r.seg) >= L.size(): r.state = "fight"; r.t = 0.0
		return
	var want := atan2(d.x, d.y)
	r.yaw = rotate_toward(float(r.yaw), want, 1.4 * dt)
	var off := absf(angle_difference(float(r.yaw), want)); var step := 0.0
	if off < 0.5: step = minf(d.length(), WALK * dt * (1.0 - off))
	if step > 0.0: r.pos = pos + Vector3(d.x, 0.0, d.y).normalized() * step
	r.walk = float(r.walk) + (step if step > 0.0 else dt * 0.9)   # (turning on the spot, it steps round)
	_gait(r, dt, true)
	_place(team)
	if live: _fire_missiles(team, r, dt); _try_stamp(team, r, dt)

## its legs swing from the hips, its arms the other way, its body dips at each step; a footfall each step
func _gait(r: Dictionary, dt: float, moving: bool) -> void:
	var k := 1.0 - exp(-dt * 8.0)
	var ph := float(r.walk) / 1.3 * PI; var sw := sin(ph) * 0.45 if moving else 0.0
	(r.legs[0] as Node3D).rotation.x = lerpf((r.legs[0] as Node3D).rotation.x, sw, k * 2.0 if moving else k)
	(r.legs[1] as Node3D).rotation.x = lerpf((r.legs[1] as Node3D).rotation.x, -sw, k * 2.0 if moving else k)
	if moving:
		(r.arms[0] as Node3D).rotation.x = lerpf((r.arms[0] as Node3D).rotation.x, -sw * 0.6, k); (r.arms[1] as Node3D).rotation.x = lerpf((r.arms[1] as Node3D).rotation.x, sw * 0.6, k)
		(r.rig as Node3D).position.y = -0.15 * absf(sin(ph))
		var foot := floori(ph / PI)
		if foot != int(r.foot):
			r.foot = foot
			var fp: Vector3 = (r.node as Node3D).global_transform * Vector3(-1.3 if foot % 2 == 0 else 1.3, 0.1, 0.3)
			Snd.play("mite_step", 1.0, fp)
			if fx(): fx().puff(fp, 3, 0.55, 0.8)
			var pd: float = m.player.pos.distance_to(fp); m.player.shake = maxf(m.player.shake, clampf(0.3 - pd * 0.008, 0.0, 0.3))
	else: (r.rig as Node3D).position.y = lerpf((r.rig as Node3D).position.y, 0.0, k)

## at the bridge: it faces what it is after (the other robot once that is up, else the nearest of theirs it sees, else
## their fortress) and fights until it falls
func _fighting(team: String, r: Dictionary, dt: float, live: bool) -> void:
	if float(r.stamp_t) >= 0.0: _stamping(team, r, dt, live); return
	var foe := _other(team); var fr: Dictionary = robots[foe]
	r.aim_t = float(r.aim_t) - dt
	if float(r.aim_t) <= 0.0:   # what it is after (looked for a few times a second)
		r.aim_t = 0.4; r.aim = null; r.aim_kind = ""
		var chest: Vector3 = (r.pos as Vector3) + Vector3(0, 7.0, 0)
		if _up(foe) and chest.distance_to(fr.pos) < float(LASER.reach): r.aim = (fr.pos as Vector3) + Vector3(0, 6.0, 0); r.aim_kind = "robot"
		else:
			var u = _nearest_foe(team, chest, float(LASER.sight))
			if u != null: r.aim = u; r.aim_kind = "unit"
			elif not bool(forts[foe].down): r.aim = _fort_mark(foe); r.aim_kind = "fort"   # (nobody about: their fortress's front wall)
	var aim = r.aim
	if str(r.aim_kind) == "unit" and not m.after(aim): aim = null; r.aim = null; r.aim_kind = ""; r.aim_t = 0.0
	var at = null
	if str(r.aim_kind) == "robot": at = (fr.pos as Vector3) + Vector3(0, 6.0, 0)
	elif str(r.aim_kind) == "fort": at = aim
	elif aim != null: at = m.taken(aim) + Vector3(0, 1.0, 0)
	var face: Vector3 = at if at != null else Vector3(0, 0, GATE_Z[foe])
	var want := atan2(face.x - float(r.pos.x), face.z - float(r.pos.z)); var y0 := float(r.yaw)
	if float(r.charge) < 0.0: r.yaw = rotate_toward(y0, want, 1.2 * dt)   # (it holds still while it fires)
	var turning := absf(float(r.yaw) - y0) > 1e-5
	if turning: r.walk = float(r.walk) + dt * 0.9; _place(team)
	_gait(r, dt, turning)
	_arms(team, r, dt)
	if live:
		_laser(team, r, dt, at, str(r.aim_kind))
		_fire_missiles(team, r, dt)
		_try_fist(team, r, dt)
		_try_stamp(team, r, dt)

func _nearest_foe(team: String, from: Vector3, sight: float):
	var cands: Array = []
	for u in _foes(team):
		if not m.after(u): continue   # (바람걸음: you it does not see)
		var d: float = from.distance_to(m.feet(u))
		if d < sight: cands.push_back([d, u])
	cands.sort_custom(func(qa: Array, qb: Array) -> bool: return float(qa[0]) < float(qb[0]))
	for i in mini(4, cands.size()):
		var eye: Vector3 = m.eye_of(cands[i][1])
		if Phys.line_of_sight(_out(team, from, (eye - from).normalized()), eye) and not Throws.smoked(from, eye): return cands[i][1]   # (not through a chalk cloud: Throws, 1.61.0)
	return null

## the middle of a fortress's front wall on the robot's side of its gate (where a laser strikes it)
static func _fort_mark(foe: String) -> Vector3:
	return Vector3(-7.0, 2.0, float(GATE_Z[foe]) + (0.5 if foe == "them" else -0.5))

## its arms: at what it fires at while the laser gathers and burns, the punching one at the other robot just before the
## fist goes, else held a little forward
func _arms(team: String, r: Dictionary, dt: float) -> void:
	var k := 1.0 - exp(-dt * 8.0); var foe := _other(team); var inv: Transform3D = (r.node as Node3D).global_transform.affine_inverse()
	for i in 2:
		var arm: Node3D = r.arms[i]; var want := -0.35; var tgt = null
		if float(r.charge) >= 0.0: tgt = r.lz
		elif i == int(r.fist_i) % 2 and float(r.fist_cd) < 0.45 and _up(foe): tgt = (robots[foe].pos as Vector3) + Vector3(0, 6.0, 0)
		if tgt != null:
			var lp: Vector3 = inv * (tgt as Vector3) - arm.position
			want = atan2(-lp.z, -lp.y)
		arm.rotation.x = lerpf(arm.rotation.x, want, k)

## the laser: it gathers (its hands glow, a thin line shows where it will strike: you can get out of the way), then two
## beams burn for a moment from its hands, stopped by what they meet. Every five seconds
func _laser(team: String, r: Dictionary, dt: float, at, kind: String) -> void:
	var c := float(r.charge)
	if c < 0.0:
		r.laser_cd = float(r.laser_cd) - dt
		if float(r.laser_cd) > 0.0 or at == null: return
		var ref = robots[_other(team)].ref if kind == "robot" else (forts[_other(team)].ref if kind == "fort" else null)
		if ref != null and not _sees_from(team, (r.pos as Vector3) + Vector3(0, 7.0, 0), at, ref): r.laser_cd = 0.5; return
		r.charge = 0.0; r.beam_t = 0.0; r.lz = at; r.ends = []
		Snd.play("charge", 1.0, (r.pos as Vector3) + Vector3(0, 7.0, 0))
		return
	c += dt; r.charge = c
	if c < float(LASER.charge):
		if fx():
			for h: Node3D in r.hands: fx().glow(h.global_position, Vector3.ZERO, 0.08, 0.3 + c * 1.4, 0.2, r.glow)
		_beams(r, 0.07, false)
		return
	if (r.ends as Array).is_empty(): _fire_laser(team, r)
	r.beam_t = float(r.beam_t) + dt
	_beams(r, 0.6 * (1.0 - 0.5 * float(r.beam_t) / float(LASER.beam)), true)
	if float(r.beam_t) >= float(LASER.beam): r.charge = -1.0; r.laser_cd = LASER.cd; _beams_off(r)

func _fire_laser(team: String, r: Dictionary) -> void:
	var foe := _other(team); var fr: Dictionary = robots[foe]; var F: Dictionary = forts[foe]; var aim: Vector3 = r.lz
	var ends: Array = []; var share := 0.5
	stats.lasers = int(stats.lasers) + 1
	for h: Node3D in r.hands:
		var o := h.global_position; var dir := (aim - o).normalized(); var e := o + dir * float(LASER.reach)
		var o2 := _out(team, o, dir)   # (from where it leaves its own box)
		if Phys.raycast_static(o2, dir, float(LASER.reach) - o.distance_to(o2)):
			e = o2 + dir * Phys.rh_t
			if fr.box != null and Phys.rh_box == fr.box: hurt(foe, "robot", float(LASER.robot) * share, e)
			elif Phys.rh_box != null and is_same(Phys.rh_box.ref, F.ref): hurt(foe, "fort", float(LASER.fort) * share, e)
		ends.push_back(e)
		for u in _foes(team):   # whoever is by where it strikes, or in its way
			var up: Vector3 = m.feet(u) + Vector3(0, 1.0, 0)
			if up.distance_to(e) < float(LASER.r) or _seg_dist(up, o, e) < 1.0: _hit_unit(team, u, float(LASER.unit) * share, o)
		if fx(): fx().explode(e, false, [0.4, 0.85, 1.0] if team == "us" else [1.0, 0.35, 0.3]); fx().sparks(e, 8, [1.0, 0.9, 0.6], 4.0)
	r.ends = ends
	Snd.play("beam", 1.0, (r.pos as Vector3) + Vector3(0, 7.0, 0)); Snd.play("zap_mech", 1.0, aim)

## the two lines from its hands: thin while it gathers (to where it aims), the beams themselves as it fires (to where they stopped)
func _beams(r: Dictionary, w: float, hot: bool) -> void:
	var ends: Array = r.ends
	for i in 2:
		var bm: MeshInstance3D = r.beams[i]; var a := (r.hands[i] as Node3D).global_position
		var b: Vector3 = ends[i] if (hot and ends.size() == 2) else r.lz
		var l := a.distance_to(b)
		if l < 0.3: bm.visible = false; continue
		var up := Vector3.UP if absf((b - a).normalized().y) < 0.99 else Vector3.RIGHT
		bm.visible = true; bm.material_override = r.hot_mat if hot else r.aim_mat
		bm.look_at_from_position((a + b) / 2.0, b, up); bm.scale = Vector3(w, w, l)

func _beams_off(r: Dictionary) -> void:
	for bm: MeshInstance3D in r.beams: bm.visible = false

## foam missiles out of its shoulder pods, up and over, down on what it is after: six at the other robot once that is
## up and in reach, else four at their fortress and two at their robot asleep in it
func _fire_missiles(team: String, r: Dictionary, dt: float) -> void:
	r.missile_cd = float(r.missile_cd) - dt
	if float(r.missile_cd) > 0.0: return
	var foe := _other(team); var fr: Dictionary = robots[foe]; var F: Dictionary = forts[foe]; var me: Vector3 = r.pos; var tgts: Array = []
	var reach := float(MISSILE.reach)
	if _up(foe) and me.distance_to(fr.pos) < reach:
		for i in 6: tgts.push_back((fr.pos as Vector3) + Vector3(randf_range(-2.0, 2.0), randf_range(4.0, 8.0), randf_range(-1.5, 1.5)))
	else:
		var fc := Vector3(0, 3.0, GATE_Z[foe])
		if not bool(F.down) and me.distance_to(fc) < reach:
			for i in 4: tgts.push_back(fc + Vector3(randf_range(-8.0, 8.0), randf_range(0.0, 2.0), 0.0))
		if str(fr.state) == "sleep" and me.distance_to(fr.pos) < reach:
			for i in 2: tgts.push_back((fr.pos as Vector3) + Vector3(randf_range(-1.5, 1.5), randf_range(5.0, 9.0), 0.0))
	if tgts.is_empty(): r.missile_cd = 1.0; return
	r.missile_cd = MISSILE.cd; stats.missiles = int(stats.missiles) + tgts.size()
	if _mis_mesh == null: _mis_mesh = CapsuleMesh.new(); _mis_mesh.radius = 0.28; _mis_mesh.height = 1.4
	for i in tgts.size():
		var from: Vector3 = (r.node as Node3D).global_transform * Vector3(-2.95 if i % 2 == 0 else 2.95, 7.4, 1.2)
		var to: Vector3 = tgts[i]; var d := from.distance_to(to)
		var mm := MeshInstance3D.new(); mm.mesh = _mis_mesh; mm.material_override = _mat("f77f00"); mm.position = from; mm.visible = false; room.G.add_child(mm)
		flying.push_back({"kind": "missile", "team": team, "node": mm, "from": from, "to": to, "t": -i * 0.12, "dur": 1.1 + d / 55.0, "h": clampf(d * 0.35, 6.0, 24.0)})
	Snd.play("rocket_pod", 1.0, me + Vector3(0, 7.0, 0))

## a rocket fist at the other robot when it is near enough (and nothing in the way): it flies, strikes, and comes back
func _try_fist(team: String, r: Dictionary, dt: float) -> void:
	r.fist_cd = float(r.fist_cd) - dt
	if float(r.fist_cd) > 0.0: return
	var foe := _other(team); var fr: Dictionary = robots[foe]
	if not _up(foe) or (r.pos as Vector3).distance_to(fr.pos) > float(FIST.reach): return
	var i := int(r.fist_i) % 2; var hand: Node3D = r.hands[i]
	if not hand.visible: return   # (that one is still out)
	var to: Vector3 = (fr.pos as Vector3) + Vector3(0, 6.0, 0)
	if not _sees_from(team, hand.global_position, to, fr.ref): r.fist_cd = 1.0; return
	r.fist_cd = FIST.cd; r.fist_i = int(r.fist_i) + 1; stats.fists = int(stats.fists) + 1
	_launch_fist(team, i, to, "robot")

func _launch_fist(team: String, i: int, to: Vector3, what: String) -> void:
	var r: Dictionary = robots[team]; var hand: MeshInstance3D = r.hands[i]; var from := hand.global_position
	var fist := MeshInstance3D.new(); fist.mesh = hand.mesh; fist.material_override = r.mat; fist.position = from; room.G.add_child(fist)
	hand.visible = false
	flying.push_back({"kind": "fist", "team": team, "node": fist, "i": i, "from": from, "to": to, "t": 0.0, "back": false, "what": what})
	Snd.play("rocket_pod", 1.0, from); Snd.play("swoosh", 1.0, from)

## what is in the air: missiles on their arcs, fists out and back
func _shots(dt: float) -> void:
	var halt: Whisper = m.game.enemies.whisper if m.game.enemies.whisper != null and m.game.enemies.whisper.halts() else null
	for i in range(flying.size() - 1, -1, -1):
		var q: Dictionary = flying[i]; var n: Node3D = q.node
		if halt != null and str(q.team) == "them" and float(q.t) + dt >= 0.0 and str(q.get("what", "")) != "gate": q.t = maxf(0.0, float(q.t)); _hangs(q, halt, dt); continue   # (one that waited in its pod leaves it now, and goes no further than another)
		q.t = float(q.t) + dt
		if str(q.kind) == "missile":
			if float(q.t) < 0.0: continue
			n.visible = true
			var f := clampf(float(q.t) / float(q.dur), 0.0, 1.0); var a: Vector3 = q.from; var b: Vector3 = q.to; var h := float(q.h)
			var p := a.lerp(b, f) + Vector3(0, sin(f * PI) * h, 0); var dv := (b - a) + Vector3(0, cos(f * PI) * PI * h, 0)
			n.position = p
			if dv.length() > 0.01: n.look_at(p + dv.normalized(), Vector3.UP if absf(dv.normalized().y) < 0.99 else Vector3.RIGHT); n.rotate_object_local(Vector3.RIGHT, -PI / 2)
			if fx() and randf() < 0.6: fx().puff(p, 1, 0.9, 0.4)
			if f >= 1.0:
				n.queue_free(); flying.remove_at(i)
				if fx(): fx().explode(b, false, [1.0, 0.6, 0.2])
				Snd.play("toy_boom", 1.0, b); Music.blast(b)
				if phase == "play": _boom(str(q.team), b, float(MISSILE.robot), float(MISSILE.fort), float(MISSILE.unit), float(MISSILE.r))
			continue
		var r: Dictionary = robots[q.team]; var hand: Node3D = r.hands[int(q.i)]
		if not bool(q.back):
			var f2 := clampf(float(q.t) / float(FIST.out), 0.0, 1.0); var a2: Vector3 = q.from; var b2: Vector3 = q.to
			var p2 := a2.lerp(b2, f2); n.position = p2
			var dir := (b2 - a2).normalized()
			if dir.length() > 0.5: n.look_at(p2 + dir, Vector3.UP if absf(dir.y) < 0.99 else Vector3.RIGHT); n.rotate_object_local(Vector3.RIGHT, PI / 2)
			if fx(): fx().spark(p2 - dir * 0.6); fx().glow(p2 - dir * 0.7, Vector3.ZERO, 0.12, 0.5, 0.1, Color(1.0, 0.6, 0.25, 0.9))
			if f2 >= 1.0: q.back = true; q.t = 0.0; _fist_hit(q)
		else:
			var f3 := clampf(float(q.t) / float(FIST.back), 0.0, 1.0); var b3: Vector3 = q.to
			n.position = b3.lerp(hand.global_position, f3 * f3)
			if f3 >= 1.0:
				if q.has("home") and phase == "play": hurt(str(q.team), "robot", float(FIST.dmg), hand.global_position)   # (sent back by 악마의 속삭임: it comes home as a blow, 1.107.0)
				n.queue_free(); flying.remove_at(i); hand.visible = true; Snd.play("clank", 1.0, hand.global_position)

## 시간정지 (1.107.0, Whisper.still): one of theirs while it lasts; one just fired comes to rest before its pod or its wrist, and its way goes on from there
func _hangs(q: Dictionary, w: Whisper, dt: float) -> void:
	var n: Node3D = q.node; var fist := str(q.kind) == "fist"; var a: Vector3 = q.from; var b: Vector3 = q.to; n.visible = true
	var v := (b - a) / float(FIST.out) if fist else (b - a) / float(q.dur) + Vector3(0.0, PI * float(q.h) / float(q.dur), 0.0)
	var was := n.position; n.position = w.still(q, was, v, dt)
	if n.position == was: return
	q.from = a + n.position - was; var d := v.normalized(); n.look_at(n.position + d, Vector3.UP if absf(d.y) < 0.99 else Vector3.RIGHT); n.rotate_object_local(Vector3.RIGHT, PI / 2.0 if fist else -PI / 2.0)

func _fist_hit(q: Dictionary) -> void:
	var team := str(q.team); var at: Vector3 = q.to
	if str(q.what) == "gate": _gate_break(team); return
	if fx(): fx().explode(at, false, [1.0, 0.75, 0.4]); fx().chunks(at, 6, 0.4, "metal")
	Snd.play("melee_metal", 1.0, at); Snd.play("boom", 0.7, at)
	if phase != "play": return
	var foe := _other(team); var fr: Dictionary = robots[foe]
	if fr.box != null and _box_dist(fr.box, at) < 2.5: hurt(foe, "robot", float(FIST.dmg), at)
	for u in _foes(team):
		if (m.feet(u) + Vector3(0, 0.9, 0)).distance_to(at) < float(FIST.r): _hit_unit(team, u, float(FIST.unit), at)
	var pd: float = m.player.pos.distance_to(at); m.player.shake = maxf(m.player.shake, clampf(0.5 - pd * 0.012, 0.0, 0.5))

## where a missile lands: the other robot and the other fortress if it is near enough, and whoever of theirs is by it
func _boom(team: String, at: Vector3, rd: float, fd: float, ud: float, rad: float) -> void:
	var foe := _other(team); var fr: Dictionary = robots[foe]; var F: Dictionary = forts[foe]
	if fr.box != null and _box_dist(fr.box, at) < rad: hurt(foe, "robot", rd, at)
	if not bool(F.down) and _fort_dist(F, at) < rad: hurt(foe, "fort", fd, at)
	for u in _foes(team):
		var d: float = (m.feet(u) + Vector3(0, 0.9, 0)).distance_to(at)
		if d < rad: _hit_unit(team, u, ud * (1.0 - 0.5 * d / rad), at)
	var pd: float = m.player.pos.distance_to(at); m.player.shake = maxf(m.player.shake, clampf(0.5 - pd * 0.012, 0.0, 0.5))

## a stamp of its foot when any of theirs comes within 7.5 m: one leg up, and down: a shock through the floor that hurts
## and throws back whoever of theirs is near (you can jump it)
func _try_stamp(team: String, r: Dictionary, dt: float) -> void:
	r.stamp_cd = float(r.stamp_cd) - dt
	if float(r.stamp_cd) > 0.0 or float(r.stamp_t) >= 0.0 or float(r.charge) >= 0.0: return
	var me: Vector3 = r.pos
	for u in _foes(team):
		if not m.after(u): continue
		var p: Vector3 = m.feet(u)
		if Vector2(p.x - me.x, p.z - me.z).length() < float(STAMP.r) and absf(p.y - me.y) < 3.0:
			r.stamp_t = 0.0; r.stamp_leg = (int(r.stamp_leg) + 1) % 2; Snd.play("mite_step", 0.8, me); return

func _stamping(team: String, r: Dictionary, dt: float, live: bool) -> void:
	var before := float(r.stamp_t); var t := before + dt; r.stamp_t = t
	var leg: Node3D = r.legs[int(r.stamp_leg)]; var st := float(STAMP.t)
	var lift := smoothstep(0.0, 0.35, t) if t < 0.35 else 1.0 - smoothstep(0.35, st, t)
	leg.rotation.x = -0.9 * lift
	if before < st and t >= st:
		leg.rotation.x = 0.0
		if live: _stomp(team, r)
	if t >= st + 0.25: r.stamp_t = -1.0; r.stamp_cd = STAMP.cd

func _stomp(team: String, r: Dictionary) -> void:
	var me: Vector3 = r.pos; var rad := float(STAMP.r)
	stats.stomps = int(stats.stomps) + 1
	Snd.play("mite_stomp", 1.0, me); Snd.play("quake", 0.7, me)
	if fx():
		for i in 14: var a := TAU * i / 14.0; fx().puff(me + Vector3(cos(a) * 4.5, 0.3, sin(a) * 4.5), 1, 0.6, 1.2)
		fx().sparks(me + Vector3(0, 0.3, 0), 10, [1.0, 0.85, 0.5], 5.0)
	for u in _foes(team):
		var p: Vector3 = m.feet(u); var away := Vector3(p.x - me.x, 0.0, p.z - me.z); var d := away.length()
		if d >= rad or absf(p.y - me.y) > 3.0: continue
		var dir := away / maxf(d, 0.01)
		if u is Player:
			if p.y - me.y > 0.8: continue   # (in the air: it passes under you)
			if not m.player_in() or not m.player.slip(me):
				_hit_unit(team, u, float(STAMP.dmg), me, true)
				if not m.player.firm: m.player.launch(dir * 9.0 + Vector3(0, 6.5, 0))
		else: _hit_unit(team, u, float(STAMP.dmg), me); u.vel += dir * 7.0
	var pd := Vector2(m.player.pos.x - me.x, m.player.pos.z - me.z).length(); m.player.shake = maxf(m.player.shake, clampf(0.7 - pd * 0.02, 0.0, 0.7))

## knocked about: smoke from it under half its health, sparks and a flickering eye under a quarter
func _wear(r: Dictionary, dt: float) -> void:
	if str(r.state) == "down" or not fx(): return
	var f := float(r.hp) / ROBOT_HP
	if f > 0.5: return
	r.fx_t = float(r.fx_t) - dt
	if float(r.fx_t) > 0.0: return
	r.fx_t = 0.3 if f > 0.25 else 0.15
	var at: Vector3 = (r.node as Node3D).global_transform * Vector3(randf_range(-1.5, 1.5), randf_range(5.0, 9.0), 0.0)
	fx().puff(at, 1, 0.2, 1.0)
	if f <= 0.25:
		fx().sparks(at, 4, [1.0, 0.8, 0.4], 3.0)
		if randf() < 0.15: Snd.play("zap_mech", 0.6, at)
		if str(r.state) != "sleep": _eyes(r, 0.25 if randf() < 0.3 else 1.0)

func _robot_down(team: String) -> void:
	var r: Dictionary = robots[team]
	r.state = "down"; r.t = 0.0; r.charge = -1.0; r.stamp_t = -1.0; _beams_off(r); _eyes(r, 0.0)
	(r.ant_mat as StandardMaterial3D).emission_energy_multiplier = 0.0
	if r.box != null: Phys.remove_collider(r.box); r.box = null
	var c: Vector3 = (r.pos as Vector3) + Vector3(0, 6.0, 0)
	if fx(): fx().explode(c, true, [1.0, 0.6, 0.3]); fx().chunks(c, 12, 0.6, "metal")
	Snd.play("boom", 1.0, c); Snd.play("zap_mech", 1.0, c); Music.blast(c)
	m.game.say_banner("상대 로봇 격파!" if team == "them" else "아군 로봇이 쓰러졌습니다", "승리!" if team == "them" else "패배", 2.4)
	_end(_other(team), "robot")

## down: it topples over backwards and crashes on the floor, smoking
func _falling(r: Dictionary, dt: float) -> void:
	var t := float(r.t); var before := t - dt; var f := clampf(t / 1.4, 0.0, 1.0)
	(r.rig as Node3D).rotation.x = -1.45 * f * f
	for a: Node3D in r.arms: a.rotation.x = lerpf(a.rotation.x, -2.4, 1.0 - exp(-dt * 3.0))
	if before < 1.4 and t >= 1.4:
		var back: Vector3 = (r.node as Node3D).global_transform * Vector3(0, 0.5, -6.0)
		Snd.play("mite_stomp", 1.0, back); Snd.play("boom", 0.8, back)
		if fx(): fx().puff(back, 16, 0.55, 1.8); fx().explode(back + Vector3(0, 1.0, 0), true, [1.0, 0.55, 0.3])
		m.player.shake = maxf(m.player.shake, 0.7)
	if t > 1.4 and fx() and randf() < dt * 6.0: fx().puff((r.node as Node3D).global_transform * Vector3(randf_range(-2.0, 2.0), 1.5, -5.0), 1, 0.2, 1.4)

# ---------------- what you see ----------------
func _board(t: String) -> String:
	if str(robots[t].state) == "sleep": return "%d / %d" % [slots[t], NEED]
	return "%d%%" % ceili(float(robots[t].hp) / ROBOT_HP * 100.0)

func hud_cells() -> Array:
	return [["스테이지", "5", Color("f2a33a")], ["아군 로봇", _board("us"), Color("5f9cff")], ["상대 로봇", _board("them"), Color("ff5260")], ["가방", Store.won(Store.save.money), Color("ece6d8")]]

func hud_bar() -> Array:
	if not _awake("us"): return [float(slots.us) / NEED, Color("5f9cff")]
	return [float(robots.us.hp) / ROBOT_HP, Color("5f9cff")]

## the robots' and the fortresses' health under the two boards
func hud_gauges() -> Array:
	var out: Array = []
	for t in ["us", "them"]:
		var r: Dictionary = robots[t]; var F: Dictionary = forts[t]
		out.push_back([t, "로봇", float(r.hp) / ROBOT_HP, m.clock - float(r.hit_t) < 0.3])
		out.push_back([t, "요새", float(F.hp) / FORT_HP, m.clock - float(F.hit_t) < 0.3])
	return out

func hud_lines() -> Array:
	if phase != "play": return []
	var out: Array = []
	if _any_asleep():
		var spots: Array = batteries.filter(func(b): return b.state == "ground" or b.state == "fall").map(func(b): return str(b.spot))
		if carry != null: out.push_back(["운반 중", "아군 로봇까지", "%d m" % roundi(Vector2(m.player.pos.x - ZONE.us.x, m.player.pos.z - ZONE.us.z).length()), false])
		elif not spots.is_empty(): out.push_back(["건전지", " · ".join(spots), "%d개" % spots.size(), false])
		else: out.push_back(["건전지", "다음 투하까지", "%d초" % ceili(drop_t), drop_t <= 3.0])
	for t in ["us", "them"]:
		var r: Dictionary = robots[t]; var st := str(r.state)
		if not (st in ["wake", "march", "fight"]): continue
		var what := "깨어나는 중" if st == "wake" else ("블록 다리로 가는 중" if st == "march" else "블록 다리 앞에서 싸우는 중")
		out.push_back(["아군 로봇" if t == "us" else "상대 로봇", what, _board(t), t == "us" and float(r.hp) < ROBOT_HP * 0.25])
	return out

func status() -> String:
	if carry != null: return "건전지 운반 중 · 다트 권총과 30cm 자만 · 조금 느려집니다"
	if pull > 0.0: return "건전지 확보 중 %d%%" % roundi(pull * 100.0)
	return ""

func aims() -> Array:
	var out: Array = []
	if phase != "play": return out
	if carry != null: return [[Vector2(ZONE.us.x, ZONE.us.z), 0.95, Color("5ed6b0")]]
	var mine_up := _awake("us")
	for b in batteries:
		if (b.state == "ground" or b.state == "fall") and not mine_up: out.push_back([Vector2(b.pos.x, b.pos.z), 0.9, Color("ffd23a")])
		elif b.state == "carried" and b.by != null and not (b.by is Player) and b.by.k.team == "them": out.push_back([Vector2(b.pos.x, b.pos.z), 0.85, Color("ff5260")])
	if _up("them"): out.push_back([Vector2(robots.them.pos.x, robots.them.pos.z), 0.9, Color("ff5260")])
	return out

func tac(ci, X: Callable, Z: Callable, k: float, u: float, _paper := false) -> void:
	for t in ["us", "them"]:
		var col := Color("5f9cff") if t == "us" else Color("ff5260"); var zc: Vector3 = ZONE[t]; var r: Dictionary = robots[t]; var rp: Vector3 = r.pos; var st := str(r.state)
		if st == "sleep": ci.draw_arc(Vector2(X.call(zc.x), Z.call(zc.z)), ZONE_R * k, 0, TAU, 32, Color(col, 0.8), 1.6 * u)
		# the robot where it stands, turned as it is
		var yaw := float(r.yaw); var fw := Vector3(sin(yaw), 0, cos(yaw)); var sd := Vector3(cos(yaw), 0, -sin(yaw)); var pts := PackedVector2Array()
		for q: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			var w: Vector3 = rp + sd * (3.6 * q.x) + fw * (1.8 * q.y); pts.push_back(Vector2(X.call(w.x), Z.call(w.z)))
		ci.draw_colored_polygon(pts, Color(col, 0.35) if st == "down" else col)
		var c := Vector2(X.call(rp.x), Z.call(rp.z))
		if st == "sleep":
			for i in 3: ci.draw_circle(Vector2(X.call(rp.x - 2.4 + i * 2.4), c.y - 4.5 * u), 2.4 * u, Color("3dff6e") if i < int(slots[t]) else Color(0.15, 0.17, 0.2, 0.9))
		elif st != "down":   # its health over it
			var bw := 9.0 * k; ci.draw_rect(Rect2(c.x - bw / 2.0, c.y - 6.5 * u, bw, 2.4 * u), Color(0.1, 0.1, 0.12, 0.85)); ci.draw_rect(Rect2(c.x - bw / 2.0, c.y - 6.5 * u, bw * clampf(float(r.hp) / ROBOT_HP, 0.0, 1.0), 2.4 * u), col)
		var F: Dictionary = forts[t]
		if bool(F.down): continue
		for bx: Phys.Box in F.boxes + F.gate_boxes: ci.draw_rect(Rect2(X.call(bx.minx), Z.call(bx.minz), maxf(1.0, (bx.maxx - bx.minx) * k), maxf(1.0, (bx.maxz - bx.minz) * k)), Color(col, 0.55))
	for d: Array in [DROPS[0], DROPS[1], DROPS[3]]:
		var p: Vector3 = d[0]; ci.draw_arc(Vector2(X.call(p.x), Z.call(p.z)), 2.6 * k, 0, TAU, 24, Color(1, 0.85, 0.2, 0.45), 1.2 * u)
	for b in batteries:
		if b.state in ["fall", "ground", "carried"]:
			var bp := Vector2(X.call(b.pos.x), Z.call(b.pos.z)); ci.draw_circle(bp, 4.2 * u, Color("ffd23a")); ci.draw_arc(bp, 6.0 * u, 0, TAU, 20, Color(0.05, 0.05, 0.05, 0.8), 1.4 * u)

func legend() -> Array:
	return [["ally", "5f9cff", "아군 병정 · 아군 태엽 로봇(큰 점) · 아군 거대 로봇(남쪽)"], ["soldier", "7fc96b", "플라스틱 군인"], ["figure", "ff7a3a", "액션 피규어"], ["rc", "c77dff", "상대 태엽 로봇"], ["brick", "ffd23a", "조립 블록 피규어 · 건전지"], ["enemybase", "ff5260", "상대 거대 로봇(북쪽)"]]

func brief() -> String:
	return "건전지 3개로 거대 로봇을 깨워라! · 점령 & 운반 · 로봇 대결\n방 한가운데(블록 다리 위, 다리 밑 둥근 러그)에 커다란 AA 건전지가 24초마다 떨어집니다 · 곁에서 1초 버티면 뽑아 들고, 남쪽 카펫의 아군 로봇 가슴 슬롯에 꽂으세요\n3개를 채우면 로봇이 깨어나 요새 문을 주먹으로 부수고 블록 다리 앞까지 걸어 나가 쓰러질 때까지 싸웁니다 · 레이저, 폼 미사일, 로켓 주먹, 발 구르기\n상대 로봇을 쓰러뜨리거나 상대 요새를 무너뜨리면 승리, 반대로 당하면 패배 · 시간 제한은 없습니다 · 로봇과 요새는 잠들어 있어도 누구나 언제든 칠 수 있습니다 (로봇이 훨씬 셉니다)\n건전지를 든 동안은 다트 권총과 30cm 자만 쓸 수 있고 조금 느려집니다 · 쓰러지면 그 자리에 떨어뜨립니다\n작은 태엽 로봇이 편마다 2대: 바닥으로만 다니고(오르지 못함) 건전지는 들지 않습니다 · 상대 건전지를 든 쪽을 쫓고, 평소엔 방 가운데를, 거대 로봇이 깨어나면 상대 요새 문 앞을 지킵니다 · 블래스터, 등 미사일, 은색 폭탄, 가까운 적은 들이받기\n아군 파란 병정 6·태엽 로봇 2 · 상대 장난감 12·태엽 로봇 2 (쓰러져도 기지에서 다시 나옵니다)"

func brief_line() -> String: return "건전지 3개로 거대 로봇을 깨워라! · 상대 로봇이나 요새를 무너뜨리면 승리"
func win_title() -> String: return "배터리 쟁탈전 승리"
func pause_line() -> String:
	return "아군 로봇 %s · 상대 로봇 %s · 아군 요새 %d%% · 상대 요새 %d%%" % [_board("us"), _board("them"), ceili(float(forts.us.hp) / FORT_HP * 100.0), ceili(float(forts.them.hp) / FORT_HP * 100.0)]

func state() -> Dictionary:
	var rs := {}; var fs := {}
	for t in ["us", "them"]:
		var r: Dictionary = robots[t]; var F: Dictionary = forts[t]
		rs[t] = {"hp": r.hp, "state": r.state, "pos": [r.pos.x, r.pos.y, r.pos.z], "yaw": r.yaw}; fs[t] = {"hp": F.hp, "down": F.down, "open": F.open}
	return {"slots": slots.duplicate(), "phase": phase, "winner": winner, "drop_t": drop_t, "carry": carry != null, "pull": pull, "drops": drops, "robots": rs, "forts": fs, "stats": stats.duplicate(),
		"bats": batteries.map(func(b): return {"state": b.state, "pos": [b.pos.x, b.pos.y, b.pos.z], "by": ("player" if b.by is Player else (str(b.by.k.team) if b.by != null else "")), "pull": b.pull}),
		"jobs": m.units("us").map(func(u): return str(u.k.job)) + m.units("them").map(func(u): return str(u.k.job))}

## for the tests and pictures: drop (a battery now), land (every one coming down lands), carry (one into your arms),
## give <team> <n> (that many in the robot), wake <team>, hurt <team> <robot|fort> <damage>, front <team> (its robot at the
## bridge, fighting, as if it had walked there)
func cmd(a: Array) -> Dictionary:
	match str(a[0]) if a.size() > 0 else "":
		"drop": drop_t = 0.0; _drop(); drop_t = DROP_EVERY
		"land":
			for b in batteries:
				if b.state == "fall": b.pos = b.land; _land(b, (b.land as Vector3).y)
		"carry":
			_drop(); var b: Dictionary = batteries[batteries.size() - 1]; _land(b, (b.land as Vector3).y); _take(b, m.player)
		"give":
			var t := str(a[1]); slots[t] = clampi(int(a[2]), 0, NEED)
			for i in 3: (robots[t].cells[i] as Node3D).visible = i < int(slots[t])
			_lit(t)
		"wake": _start_wake(str(a[1]))
		"hurt":
			var t2 := str(a[1]); var what := str(a[2])
			var at: Vector3 = ((robots[t2].pos as Vector3) + Vector3(0, 6.0, 0)) if what == "robot" else Vector3(0, 3.0, GATE_Z[t2])
			hurt(t2, what, float(a[3]), at)
		"front":
			var t3 := str(a[1]); var r: Dictionary = robots[t3]; var L: Array = LANE[t3]
			if str(r.state) == "sleep": _start_wake(t3)
			slots[t3] = NEED
			for i in 3: (r.cells[i] as Node3D).visible = true
			_lamps(t3); _gate_break(t3)
			var end: Vector3 = L[L.size() - 1]; var other_end: Vector3 = LANE[_other(t3)][L.size() - 1]
			r.state = "fight"; r.t = 0.0; r.seg = L.size(); r.pos = end; r.yaw = atan2(other_end.x - end.x, other_end.z - end.z)
			(r.rig as Node3D).position = Vector3.ZERO; _eyes(r, 1.0); (r.ant_mat as StandardMaterial3D).emission_energy_multiplier = 2.0
			for arm: Node3D in r.arms: arm.rotation.x = -0.35
			_place(t3)
	return state()
