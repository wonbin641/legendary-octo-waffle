class_name Toys
## Stage 5's guns are toys. The same eight guns underneath, each drawn as something from the toy box, and one more that only
## this stage has (the toy flamethrower: a gas can and a lighter on a pistol grip, TorchArt). The jab swings a 30 cm ruler
## (a clear light blue plastic one, modelled in full from the owner's picture: RulerArt, 1.58.0).
## All nine are modelled in full, each from the owner's pictures (the slingshot SlingArt, the bottle-rocket launcher
## BottleArt, the flamethrower TorchArt, the cap gun CapArt, the foam-dart blaster NerfArt, the tack crossbow XbowArt, the
## rubber-band gatling GatlingArt, the pump water gun WaterArt, the dart pistol DartGunArt: 1.63.0); their shelf pictures
## are built of plain parts (parts)

const NAMES := {"pistol": "다트 권총", "shotgun": "펌프 물총", "rifle": "너프 블래스터", "smg": "연발 딱총", "sniper": "압정 쇠뇌", "gl": "탱탱볼 새총",
	"lmg": "고무줄 개틀링건", "rocket": "병로켓 발사기", "flame": "장난감 화염방사기", "ruler": "30cm 자"}
const LENGTH := {"pistol": 0.31, "shotgun": 0.60, "rifle": 0.39, "smg": 0.37, "sniper": 0.39, "gl": 0.32, "lmg": 0.74, "rocket": 0.43, "flame": 0.43, "ruler": 0.314}
const ORDER := ["pistol", "shotgun", "rifle", "smg", "sniper", "gl", "lmg", "rocket", "flame"]
## where a toy is held at the hip, if not where the others are: the slingshot a little up and in, so its drawn pouch and
## your hand on it are not under the toy's name at the bottom right; the gatling lower and further out (your left hand is
## under its stand's rail, and its crank at its back is turned where you see it); the water gun lower and further out too
## (its tank, over your hand, would stand up before your eye)
const HIP := {"gl": Vector3(-0.04, 0.03, 0.0), "lmg": Vector3(0.0, -0.06, -0.14), "shotgun": Vector3(0.0, -0.06, -0.12)}
## ...and how it is turned there (radians, its muzzle in toward the middle): the gatling's, so you see along its side; the
## water gun's a little, its sticker toward you
const HIP_YAW := {"lmg": 0.26, "shotgun": 0.10}
## ...and aimed, if not where the others are (from main's TOY_ADS, before it is moved to leave the aim in sight): the water
## gun further out, so its tank, behind your hand, is not before your face
const ADS := {"shotgun": Vector3(0.0, 0.0, -0.08)}
## how much of a shot's kick a toy in your hands takes, if not all of it (back, up): the water gun's jet hardly pushes it
const KICK := {"shotgun": Vector2(0.35, 0.3)}
## the nine toy guns in key order (1-9) are your own, set in 무기 편성 (1.76.0, the owner's: Store.toys, Meta.move_toy).
## Until 1.75.0 they were this: the guns in your weapon layout (lo) first, in its order (an empty slot takes no number), then
## the others in the order you put them in (rest: the save's toy_order then), any it lacks last; so the free pistol in the
## layout's first slot kept the dart pistol on 1. A save from then keeps the order it played with (Store.toys_of)
static func order_for(lo: Array, rest: Array) -> Array:
	var out: Array = []
	for id in lo + rest + ORDER:
		if id != null and ORDER.has(id) and not out.has(id): out.push_back(id)
	return out
## whether this is the nine toy guns, each once, in some order
static func whole(a) -> bool:
	return a is Array and (a as Array).size() == ORDER.size() and ORDER.all(func(id): return (a as Array).has(id))

# each part: ["b", sx, sy, sz, x, y, z, colour, rough, metal, alpha]  a box
#            ["c", radius, length, x, y, z, colour, axis, top radius (-1: same), rough, metal, alpha]  a cylinder along x, y or z
#            ["s", radius, x, y, z, colour]  a ball.   the barrel points along -z, the hand holds it at the origin
static func parts(id: String) -> Array:
	match id:
		"pistol": return _darts()   # the dart pistol (its model in your hands is DartGunArt's; this is its shelf picture, 1.63.0)
		"shotgun": return _water()   # the pump water gun (its model in your hands is WaterArt's; this is its shelf picture)
		"rifle": return _nerf()   # the foam-dart blaster (its model in your hands is NerfArt's; this is its shelf picture)
		"smg": return _cap()   # the cap gun (its model in your hands is CapArt's; this is its shelf picture)
		"sniper": return _xbow()   # the tack crossbow (its model in your hands is XbowArt's; this is its shelf picture)
		"gl":   # a pistol-grip slingshot (its model in your hands is SlingArt's; these are its shelf picture, as in the picture it came from):
			# the far fork arm behind the near one, both yellow tubes drawn back and down to the black pouch with its swirled ball, the grip,
			# a short clear tube of balls under it (wider than it is tall, as every toy's picture)
			var dark := "3b3e43"; var far := "2a2c30"; var zp := 0.2; var yp := 0.045
			var p: Array = [["b", 0.03, 0.05, 0.022, 0, 0.03, -0.099, far], ["b", 0.03, 0.05, 0.022, 0, 0.074, -0.112, far], ["b", 0.03, 0.006, 0.036, 0, 0.1015, -0.112, "5e6268"]]
			p.append_array(_stair(-0.112, 0.097, zp - 0.006, yp + 0.004, 9, "d9a514"))
			p.append_array([["b", 0.029, 0.039, 0.2, 0, 0.0105, -0.049, dark], ["c", 0.0066, 0.034, 0, 0.019, -0.131, "e8641c", "x"], ["b", 0.032, 0.008, 0.03, 0, 0.006, -0.062, "e8641c"],
				["b", 0.031, 0.1, 0.05, 0, -0.05, 0.016, dark], ["b", 0.032, 0.07, 0.036, 0, -0.05, 0.016, "1b1c1e"], ["b", 0.01, 0.006, 0.06, 0, -0.04, -0.05, dark],
				["b", 0.01, 0.034, 0.006, 0, -0.022, -0.08, dark], ["b", 0.007, 0.022, 0.012, 0, -0.017, -0.051, "121315"],
				["b", 0.03, 0.05, 0.022, 0, 0.03, -0.155, dark], ["b", 0.03, 0.05, 0.022, 0, 0.074, -0.168, dark], ["b", 0.03, 0.006, 0.036, 0, 0.1015, -0.168, "7a7e84"]])
			p.append_array(_stair(-0.168, 0.094, zp - 0.006, yp - 0.002, 12, "f3c21f"))
			p.append_array([["b", 0.03, 0.03, 0.012, 0, yp, zp, "1d1b1a"], ["s", 0.016, 0, yp, zp - 0.018, "f0479f"], ["s", 0.0075, 0, yp - 0.005, zp - 0.023, "18c2b4"], ["s", 0.006, 0, yp + 0.006, zp - 0.012, "8a3fe0"],
				["c", 0.0148, 0.085, 0, -0.1365, 0.031, "d7f0ff", "y", -1, 0.1, 0.0, 0.45], ["s", 0.0125, 0, -0.112, 0.022, "f0479f"], ["s", 0.0125, 0, -0.137, 0.0255, "8a3fe0"],
				["s", 0.0125, 0, -0.162, 0.029, "18c2b4"], ["c", 0.0163, 0.014, 0, -0.185, 0.0415, "121315", "y"]])
			return p
		"lmg": return _gatling()   # the rubber-band gatling (its model in your hands is GatlingArt's; this is its shelf picture)
		"rocket": return _bottle()   # the bottle-rocket launcher (its model in your hands is BottleArt's; this is its shelf picture)
		"flame": return _torch()   # the toy flamethrower (its model in your hands is TorchArt's; this is its shelf picture)
		"ruler":   # the 30 cm ruler (its model in your fist is RulerArt's; this is its picture, seen from its printed face): the clear
			# light blue plastic, the bevel along its foot, the hole near its 0 end, its marks: the centimetres' and the half
			# centimetres' down from its top edge (the millimetres' too fine for this picture), the bevel's
			var p: Array = [["b", 0.003, 0.038, 0.314, 0, 0, -0.157, "a9cfdf", 0.3, 0.0, 0.85], ["b", 0.0032, 0.0012, 0.314, 0, -0.0141, -0.157, "cfeaf5"],
				["s", 0.00375, 0, -0.0005, -0.0112, "e4f2f8"], ["s", 0.003, 0, -0.0005, -0.0112, "6f8790"]]
			for i in 61:
				var cm := i % 2 == 0; var z := -0.007 - 0.005 * i
				p.push_back(["b", 0.0034, 0.0061 if cm else 0.0055, 0.0007, 0, 0.019 - (0.00305 if cm else 0.00275), z, "0d293a"])
				p.push_back(["b", 0.0034, 0.0034 if cm else 0.0017, 0.0007, 0, -0.018 + (0.0017 if cm else 0.00085), z, "0d293a"])
			return p
	return []

## the bottle-rocket launcher's shelf picture, from the side as the picture it came from (BottleArt's measures): the copper
## stock and the black rod under it first, the muzzle and its coupling, the copper pipe under the bottle, the rocket in it
## (seen through it), the clear bottle, its straps, the copper pipe along its side bending down at its front, the gauge on
## its stem, the foregrip, the receiver with the hammer, the flint wheel and the toothed ring, the striker, the trigger
## guard and the trigger, the grip
static func _bottle() -> Array:
	var by := BottleArt.BORE_Y; var cu := "b8653c"; var iron := "2b2d30"; var brass := "c9a046"
	var p: Array = []
	for i in BottleArt.STOCK_ROD.size() - 1:
		var a: Array = BottleArt.STOCK_ROD[i]; var b: Array = BottleArt.STOCK_ROD[i + 1]; p.append_array(_stair(float(a[0]), float(a[1]), float(b[0]), float(b[1]), 2, "16171a"))
	for i in BottleArt.STOCK.size() - 1:
		var a: Array = BottleArt.STOCK[i]; var b: Array = BottleArt.STOCK[i + 1]; p.append_array(_stair(float(a[0]), float(a[1]), float(b[0]), float(b[1]), 2, cu))
	p.append_array([["c", 0.004, 0.106, 0, -0.040, 0.2485, cu, "y"], ["s", 0.0058, 0, 0.0125, 0.2485, cu], ["s", 0.0058, 0, -0.093, 0.2485, cu]])
	p.append_array([["c", 0.0175, 0.040, 0, by, -0.400, "8a8d90", "z"], ["c", 0.0145, 0.004, 0, by, -0.4185, "0c0c0d", "z"], ["c", 0.019, 0.019, 0, by, -0.371, cu, "z"],
		["c", 0.005, 0.188, 0, 0.004, -0.258, cu, "z"], ["s", 0.0075, 0, 0.004, -0.350, cu]])
	var tail: float = BottleArt.ROCKET_AT.z
	p.append_array([["c", 0.0135, 0.115, 0, by, tail - 0.0575, "c4161c", "z"], ["c", 0.0137, 0.022, 0, by, tail - 0.100, "f4c430", "z"], ["c", 0.0112, 0.024, 0, by, tail - 0.127, "b01218", "z"],
		["s", 0.0068, 0, by, tail - 0.143, "b01218"]])
	p.append_array(_stair(tail, by, tail + 0.058, by + 0.035, 4, "d9cfb8"))
	var glass := "d7f0ff"; var m: float = BottleArt.MOUTH.z
	p.append_array([["c", 0.033, 0.165, 0, by, m - 0.0825, glass, "z", -1, 0.1, 0.0, 0.42], ["c", 0.0262, 0.026, 0, by, m - 0.178, glass, "z", -1, 0.1, 0.0, 0.42],
		["c", 0.0165, 0.022, 0, by, m - 0.2085, glass, "z", -1, 0.1, 0.0, 0.42], ["c", 0.0305, 0.003, 0, by, m - 0.0015, "eef8ff", "z", -1, 0.1, 0.0, 0.6]])
	for q: Vector2 in [Vector2(-0.302, 0.016), Vector2(-0.2025, 0.015)]: p.push_back(["b", 0.074, 0.074, q.y, 0, by, q.x, iron])
	p.append_array([["b", 0.012, 0.012, 0.016, 0, 0.0045, -0.302, iron], ["b", 0.012, 0.010, 0.015, 0, 0.0055, -0.2025, iron], ["b", 0.006, 0.013, 0.016, 0, 0.0815, -0.302, iron],
		["c", 0.0036, 0.004, 0, by, -0.2025, "44474b", "x"]])
	p.append_array([["c", 0.0045, 0.122, 0, by, -0.275, cu, "z"], ["s", 0.0052, 0, 0.037, -0.347, cu], ["c", 0.0045, 0.03, 0, 0.020, -0.3585, cu, "y"], ["s", 0.0052, 0, 0.007, -0.353, cu]])
	var ga: Vector3 = BottleArt.GAUGE_AT
	p.append_array([["c", 0.0072, 0.003, 0, 0.0735, ga.z, brass, "y"], ["c", 0.004, 0.017, 0, 0.0765, ga.z, brass, "y"], ["b", 0.012, 0.0075, 0.0118, 0, 0.080, ga.z, brass],
		["c", 0.0226, 0.01, 0, ga.y, ga.z, "1e1f21", "x"], ["c", 0.0205, 0.01, 0, ga.y, ga.z, brass, "x"], ["c", 0.0185, 0.01, 0, ga.y, ga.z, "e8e4d8", "x"],
		["b", 0.002, 0.016, 0.0016, 0, ga.y + 0.006, ga.z + 0.003, "0c0c0d"], ["s", 0.0018, 0, ga.y, ga.z, brass]])
	p.append_array(_rows(BottleArt._px(BottleArt.FOREGRIP), 10, "6b3a22")); p.append_array(_rows(BottleArt._px(BottleArt.FOREGRIP_PANEL), 7, "5e3320"))
	p.push_back(["b", 0.030, 0.006, 0.048, 0, -0.0025, -0.2858, iron])
	p.append_array(_rows(BottleArt.RECEIVER, 5, iron)); p.push_back(["b", 0.030, 0.0325, 0.0175, 0, 0.005, -0.15775, iron])
	p.append_array([["b", 0.040, 0.043, 0.0055, 0, by, BottleArt.RING_AT.z, brass], ["c", 0.0122, 0.004, 0, BottleArt.GEAR_AT.y, BottleArt.GEAR_AT.z, brass, "x"], ["c", 0.0032, 0.004, 0, BottleArt.GEAR_AT.y, BottleArt.GEAR_AT.z, "44474b", "x"],
		["b", 0.008, 0.022, 0.017, 0, 0.037, -0.0965, "44474b"], ["b", 0.006, 0.008, 0.012, 0, 0.0515, -0.096, "44474b"]])
	var hm: Vector3 = BottleArt.HAMMER_AT
	p.append_array([["b", 0.006, 0.030, 0.010, 0, hm.y + 0.012, hm.z, "3a3d42"], ["b", 0.006, 0.006, 0.010, 0, hm.y + 0.028, hm.z + 0.004, "3a3d42"], ["c", 0.0022, 0.004, 0, hm.y, hm.z + 0.0045, "44474b", "x"]])
	var gd: Array = BottleArt._px(BottleArt.GUARD)
	for i in gd.size() - 1:
		var a: Array = gd[i]; var b: Array = gd[i + 1]; p.append_array(_stair(float(a[0]), float(a[1]), float(b[0]), float(b[1]), 2, iron))
	p.append_array([["b", 0.004, 0.026, 0.004, 0, -0.0245, -0.0405, brass], ["b", 0.004, 0.006, 0.006, 0, -0.037, -0.046, brass]])
	p.append_array(_rows(BottleArt.GRIP, 12, "6b3a22")); p.append_array(_rows(BottleArt._px(BottleArt.GRIP_PANEL), 8, "5e3320"))
	return p

## the toy flamethrower's shelf picture, from the side as the photograph it came from (TorchArt's measures): the stock's
## copper tubes and their brass nuts, the block with its knob and the cup round the can's back, the rail, the can (red
## ahead, blue behind, the badge, its tin shoulder and neck) and its two straps, the steel connector, the brass fittings,
## the bracket and the copper pipe under them, the burner (brass, blued toward its mouth, three rings of holes), the
## lighter on its saddle (its case, its chimney, the wheel, the wick and the pilot burning, its lid open over the burner),
## the frame, the guard, the trigger and the grip
static func _torch() -> Array:
	var by := TorchArt.BURN_Y; var cy := TorchArt.CAN_Y; var cu := "c27f60"; var iron := "4a4236"; var brass := "bf9c68"; var tin := "b7babd"; var poly := "35382f"
	var p: Array = []
	for path: Array in [TorchArt.STOCK_HI, TorchArt.STOCK_LO]:   # the stock: each tube in short lengths, a band near its end
		for i in path.size() - 1:
			var a: Vector3 = path[i]; var b: Vector3 = path[i + 1]; p.push_back(["c", 0.0064, absf(b.z - a.z) + 0.002, 0, (a.y + b.y) / 2.0, (a.z + b.z) / 2.0, cu, "z"])
		var e: Vector3 = path[path.size() - 1]; p.push_back(["c", 0.0068, 0.0075, 0, e.y, e.z - 0.026, tin, "z"])
	for y: float in [0.0702, 0.0376]: p.append_array([["c", 0.0100, 0.0225, 0, y, 0.0743, brass, "z"], ["c", 0.0118, 0.0175, 0, y, 0.07175, brass, "z"]])
	p.append_array([["b", 0.03, 0.0854, 0.0345, 0, 0.0527, 0.02325, iron], ["c", 0.0392, 0.0159, 0, cy, 0.01055, iron, "z"],
		["c", 0.0036, 0.0135, 0, 0.0855, 0.0473, brass, "y"], ["c", 0.0116, 0.0102, 0, 0.0923, 0.0473, brass, "y"], ["c", 0.0062, 0.0014, 0, 0.0989, 0.0473, brass, "y"]])
	p.push_back(["b", 0.03, 0.0203, 0.2228, 0, 0.01465, -0.0641, iron])   # the rail
	var red := "d0262b"; var blue := "2a3c9c"
	p.append_array([["c", 0.0369, 0.0846, 0, cy, -0.1400, red, "z"], ["c", 0.0369, 0.0999, 0, cy, -0.04775, blue, "z"],
		["c", 0.0374, 0.0067, 0, cy, -0.18565, tin, "z"], ["c", 0.030, 0.0162, 0, cy, -0.1971, tin, "z"], ["c", 0.0248, 0.0081, 0, cy, -0.20515, tin, "z"],
		["c", 0.0040, 0.0072, 0, cy, -0.2136, "8a8e93", "z"]])
	p.append_array([["c", 0.0420, 0.003, -0.04, cy - 0.0029, -0.0933, "f4f1ea", "x"], ["c", 0.0373, 0.003, -0.04, cy - 0.0029, -0.0933, "1d2a6b", "x"],
		["c", 0.0298, 0.003, -0.04, cy - 0.0029, -0.0933, "f4f1ea", "x"], ["b", 0.003, 0.034, 0.020, -0.04, cy - 0.0029, -0.0985, red], ["b", 0.003, 0.016, 0.006, -0.04, cy - 0.0029, -0.0855, red]])
	for z: float in TorchArt.STRAP_Z:   # the straps over the can, the ear on each one's top
		p.append_array([["b", 0.03, 0.084, TorchArt.STRAP_W, 0, cy, z, iron], ["b", 0.03, 0.0085, 0.016, 0, cy + TorchArt.BAND_R + 0.0052, z, iron]])
	p.append_array([["c", 0.0088, 0.0133, 0, 0.059, -0.20735, "8a8e93", "z"], ["c", 0.0086, 0.0222, 0, by, -0.2162, brass, "z"], ["c", 0.0127, 0.014, 0, by, -0.2563, brass, "z"],
		["b", 0.03, 0.0608, 0.0225, 0, 0.0394, -0.27455, brass], ["c", 0.0124, 0.0157, 0, by, -0.27795, brass, "z"], ["c", 0.0135, 0.0113, 0, by, -0.30715, brass, "z"]])
	p.append_array([["c", 0.0068, 0.1745, 0, 0.023, -0.26275, cu, "z"], ["c", 0.0068, 0.012, 0, 0.0295, -0.3668, cu, "y"], ["c", 0.0090, 0.0135, 0, 0.023, -0.29705, brass, "z"],
		["c", 0.0086, 0.012, 0, 0.023, -0.1895, brass, "z"]])
	p.append_array([["c", 0.018, 0.020, 0, by, -0.3228, "c8a66a", "z"], ["c", 0.0293, 0.055, 0, by, -0.3605, "c8a66a", "z"], ["c", 0.0293, 0.012, 0, by, -0.394, "8a5a78", "z"],
		["c", 0.0293, 0.016, 0, by, -0.408, "3d5aa0", "z"], ["c", 0.0293, 0.010, 0, by, -0.421, "7c8088", "z"]])
	for j in 3:   # the burner's holes seen from its side
		var z: float = -0.3578 - 0.0146 * j
		for dy: float in ([0.0172, 0.0, -0.0172] if j != 1 else [0.0237, 0.0091, -0.0091, -0.0237]): p.push_back(["c", 0.0034, 0.003, -0.03, by + dy, z, "1a1410", "x"])
	p.append_array([["b", 0.03, 0.0045, 0.056, 0, 0.0662, -0.254, brass], ["b", 0.03, 0.0235, TorchArt.CASE_L, 0, 0.07875, TorchArt.LID_AT.z + TorchArt.CASE_L * 0.5, "c5c8cb"],
		["b", 0.03, 0.0285, 0.0315, 0, 0.10475, -0.25655, "aeb1b4"], ["c", 0.0068, 0.0055, -0.002, TorchArt.WHEEL_AT.y, TorchArt.WHEEL_AT.z, "8a8e93", "x"]])
	for r in 2:   # the chimney's holes
		for c in 4: p.push_back(["c", 0.0016, 0.003, -0.03, 0.0985 + r * 0.0085, -0.2662 + c * 0.0062, "18191b", "x"])
	p.append_array([["b", 0.03, 0.0045, 0.004, 0, 0.1125, TorchArt.WICK_AT.z, "e2dac8"], ["s", 0.0062, 0, 0.1235, TorchArt.WICK_AT.z, "ffb347"], ["s", 0.0038, 0, 0.1215, TorchArt.WICK_AT.z, "fff1b0"]])
	var la := TorchArt.LID_OPEN; var hz := TorchArt.LID_AT.z; var hy := TorchArt.LID_AT.y; var lid: Array = []
	for q: Vector2 in [Vector2(0.0, 0.0), Vector2(0.0, TorchArt.CASE_L), Vector2(TorchArt.LID_H, TorchArt.CASE_L), Vector2(TorchArt.LID_H, 0.0)]:   # [up, back] in the lid's frame, turned open
		lid.push_back([hz + q.x * sin(la) + q.y * cos(la), hy + q.x * cos(la) - q.y * sin(la)])
	p.append_array(_rows(lid, 6, "c5c8cb"))
	p.append_array([["b", 0.03, 0.008, 0.153, 0, 0.002, -0.0383, poly], ["b", 0.006, 0.019, 0.006, 0, -0.0064, -0.0562, "2a2c26"]])
	var gd: Array = TorchArt._px(TorchArt.GUARD)
	for i in gd.size() - 1:
		var a: Array = gd[i]; var b: Array = gd[i + 1]; p.append_array(_stair(float(a[0]), float(a[1]), float(b[0]), float(b[1]), 2, poly))
	p.append_array(_rows(TorchArt._px(TorchArt.GRIP), 12, poly)); p.append_array(_rows(TorchArt._px(TorchArt.GRIP_PANEL), 8, "2c2f27"))
	return p

## the cap gun's shelf picture, from the side as the film it came from (CapArt's measures): the grip and its checkered
## panels, the smoked frame, the trigger guard and the trigger, the thumb latch, the hammer; the cylinder (its flutes and
## stops) and the red edge of its ring of caps at its back; the top strap, its rail and the rear sight; the shank, the ejector
## rod in its slot, the bright barrel and its collar seen through the smoked shroud (its tube, the slab under it, the strip
## along its top with its two windows), the ported muzzle device; the front sight and its orange insert; the lug, the short
## rail and the ribbed foregrip under the barrel; the screws
static func _cap() -> Array:
	var gun := "3b3d40"; var by := CapArt.BORE_Y; var cy := CapArt.CYL_Y; var smoke := "2a2622"
	var p: Array = []
	p.append_array(_rows(CapArt._px(CapArt.GRIP_PX), 14, "1d1d1e")); p.append_array(_rows(CapArt._px(CapArt.PANEL_PX), 12, "2b2b2d"))
	p.append_array(_rows(CapArt._px(CapArt.FRAME_PX), 16, "37312c"))
	var gd: Array = CapArt._px(CapArt.GUARD_PX)
	for i in gd.size() - 1:
		var a: Array = gd[i]; var b: Array = gd[i + 1]; p.append_array(_stair(float(a[0]), float(a[1]), float(b[0]), float(b[1]), 2, gun))
	var tg: Array = [[0.0, 0.0], [-0.004, -0.010], [-0.007, -0.020], [-0.008, -0.028], [-0.006, -0.035], [-0.002, -0.038]]; var ta := CapArt.TRIGGER_AT
	for i in tg.size() - 1:
		var a: Array = tg[i]; var b: Array = tg[i + 1]
		p.push_back(["b", 0.006, absf(float(b[1]) - float(a[1])) + 0.004, absf(float(b[0]) - float(a[0])) + 0.004, 0, ta.y + (float(a[1]) + float(b[1])) / 2.0, ta.z + (float(a[0]) + float(b[0])) / 2.0, "45484c"])
	p.append_array(_rows(CapArt._px(CapArt.LATCH_PX), 4, gun)); p.append_array(_rows(CapArt._px(CapArt.PAD_PX), 3, "54575c"))
	p.append_array(_rows(CapArt._px(CapArt.HAMMER_PX), 6, "45484c"))
	var cf := CapArt.CYL_F; var cb := CapArt.CYL_B; var fz := CapArt.FLUTE_Z
	p.push_back(["c", CapArt.CYL_R, cb - cf, 0, cy, (cf + cb) / 2.0, "4a4d51", "z"])
	for dy: float in [0.0123, -0.0123]: p.push_back(["b", 0.03, 0.011, fz.y - fz.x, 0, cy + dy, (fz.x + fz.y) / 2.0, "2e3033"])
	for q: Vector2 in [Vector2(0.0228, 0.0027), Vector2(0.0, 0.0038), Vector2(-0.0228, 0.0027)]: p.push_back(["b", 0.03, q.y, 0.0106, 0, cy + q.x, -0.0904, "141516"])
	p.push_back(["b", 0.03, CapArt.RING_OUT * 2.0, 0.003, 0, cy, cb - 0.0015, "c0141c"])   # (the ring's red edge at the cylinder's back)
	p.append_array([["b", 0.024, 0.0074, 0.1348, 0, 0.0851, -0.1042, gun], ["b", 0.0156, 0.0078, 0.1288, 0, 0.0927, -0.1021, gun]])
	for i in 10: p.push_back(["b", 0.02, 0.0042, 0.0069, 0, 0.0987, -0.1579 + 0.0124 * i, gun])
	p.append_array([["b", 0.018, 0.0180, 0.017, 0, 0.0978, -0.0440, gun], ["b", 0.0062, 0.0092, 0.0037, 0, 0.1067, -0.0363, gun]])
	p.append_array([["c", 0.018, 0.0245, 0, by, -0.16175, gun, "z"], ["c", 0.0034, 0.062, 0, cy, -0.1831, "7d8186", "z"], ["c", 0.0042, 0.0092, 0, cy, -0.2187, "4f5256", "z"]])
	p.append_array([["c", 0.0106, 0.1272, 0, by, -0.2347, "a3a7ad", "z"], ["c", 0.0125, 0.017, 0, by, -0.2652, "b5b9bf", "z"]])
	p.append_array([["c", 0.0147, 0.127, 0, by, -0.2346, smoke, "z", -1, 0.3, 0.0, 0.62], ["b", 0.026, 0.0127, 0.127, 0, 0.03165, -0.2346, smoke, 0.3, 0.0, 0.7],
		["b", 0.026, 0.0113, 0.073, 0, 0.04365, -0.2616, smoke, 0.3, 0.0, 0.7]])
	for q: Vector4 in [Vector4(-0.2981, 0.0780, -0.1716, 0.0800), Vector4(-0.2981, 0.0868, -0.1716, 0.0897), Vector4(-0.2981, 0.0800, -0.2751, 0.0868),
		Vector4(-0.2401, 0.0800, -0.2231, 0.0868), Vector4(-0.1849, 0.0800, -0.1716, 0.0868)]:   # (the strip along the top round its two windows)
		p.push_back(["b", 0.020, q.w - q.y, q.z - q.x, 0, (q.y + q.w) / 2.0, (q.x + q.z) / 2.0, smoke, 0.3, 0.0, 0.8])
	p.append_array([["c", 0.013, 0.0409, 0, by, -0.31855, gun, "z"], ["b", 0.03, 0.0045, 0.013, 0, by + 0.0065, -0.32292, "0c0c0d"], ["b", 0.03, 0.0045, 0.013, 0, by - 0.0065, -0.32292, "0c0c0d"]])
	p.push_back(["b", 0.012, 0.0078, 0.0552, 0, 0.0927, -0.2645, gun])
	p.append_array(_rows(CapArt._px(CapArt.SIGHT_PX), 4, gun)); p.append_array(_rows(CapArt._px(CapArt.INSERT_PX), 2, "ff7518"))
	p.append_array(_rows(CapArt._px(CapArt.LUG_PX), 5, gun)); p.push_back(["b", 0.016, 0.0152, 0.0566, 0, 0.0177, -0.2362, gun])
	p.append_array(_rows(CapArt.FOREGRIP, 10, "1d1d1e"))
	for q: Vector3 in [Vector3(860, 288, 0.0027), Vector3(905, 337, 0.0027), Vector3(1005, 372, 0.0027), Vector3(797, 447, 0.0027), Vector3(703, 475, 0.0027),
		Vector3(972, 590, 0.0030), Vector3(635, 277, 0.0026), Vector3(758, 268, 0.0026), Vector3(378, 415, 0.0026), Vector3(950, 373, 0.0050)]:
		p.push_back(["c", q.z, 0.003, -0.03, CapArt.yp(q.y), CapArt.zp(q.x), "5c5f64", "x"])
	return p

## the foam-dart blaster's shelf picture, from the side as the owner's photograph (NerfArt's measures): the white grip and
## frame (the trigger window open in it) and the orange trigger, the grip's panel, the loop, the release and the lock; the
## blue body, its darker rail, end cap and foot, the white stripe across it, the orange vent; the dark of the window and the
## orange tube in it, its teeth, the muzzle cap and its slot; the rod and the charging handle on top; the sling mount; the
## magazine well, and under it the clear orange magazine with five darts seen in it; the screws
static func _nerf() -> Array:
	var blue := "1c62b0"; var dark := "15508f"; var white := "e3e5e9"; var orange := "f76b1c"; var N := NerfArt
	var box := func(x0: float, y0: float, x1: float, y1: float, col: String) -> Array:   # (a box between two pixels of the photograph)
		return ["b", 0.03, absf(N.yp(y1) - N.yp(y0)), absf(N.zp(x1) - N.zp(x0)), 0, (N.yp(y0) + N.yp(y1)) / 2.0, (N.zp(x0) + N.zp(x1)) / 2.0, col]
	var p: Array = []
	var gs: Array = []   # (the grip below the frame: down its front, up its back)
	for q: Array in N.GRIP_SEC: gs.push_back([N.zp(float(q[1])), N.yp(float(q[0]))])
	for i in range(N.GRIP_SEC.size() - 1, -1, -1): var q: Array = N.GRIP_SEC[i]; gs.push_back([N.zp(float(q[2])), N.yp(float(q[0]))])
	p.append_array(_rows(gs, 12, white)); p.append_array(_rows(N._px(N.GRIP_TOP_PX), 10, white)); p.append_array(_rows(N._px(N.PANEL_PX), 12, orange))
	p.append_array([box.call(1222, 600, 1500, 636, white), box.call(1222, 617, 1300, 775, white), box.call(1300, 727, 1500, 761, white)])   # (the frame round its window)
	p.append_array(_rows(N._px(N.TRIGGER_PX), 6, orange)); p.append_array(_rows(N._px(N.RELEASE_PX), 3, orange)); p.push_back(box.call(1407, 761, 1445, 808, orange))
	var lp := [Vector2(1686, 896), Vector2(1684, 925), Vector2(1668, 955), Vector2(1650, 975), Vector2(1628, 982), Vector2(1600, 983), Vector2(1585, 992)]
	for i in lp.size() - 1: p.append_array(_stair(N.zp(lp[i].x), N.yp(lp[i].y), N.zp(lp[i + 1].x), N.yp(lp[i + 1].y), 1, orange))
	p.append_array(_rows(N._px(N.REAR_PX), 12, blue)); p.append_array(_rows(N._px(N.MID_PX), 6, blue)); p.append_array(_rows(N._px(N.LUG_PX), 4, blue))
	p.append_array(_rows(N._px(N.CLAMP_PX), 2, blue)); p.push_back(box.call(508, 428, 618, 454, blue)); p.append_array(_rows(N._px(N.LOWER_PX), 14, blue))
	p.append_array(_rows(N._px(N.RAIL_PX), 3, dark)); p.push_back(box.call(1598, 400, 1706, 535, dark)); p.append_array(_rows(N._px(N.STRIP_PX), 2, dark))
	p.append_array(_rows(N._px(N.WHITE_PX), 12, white)); p.append_array(_rows(N._px(N.VENT_PX), 5, "f47a22"))
	p.push_back(box.call(412, 492, 692, 572, "1e2652"))   # the window: its dark, the tube in it, its teeth
	for q: Array in [[0.0055, 440, 692], [0.0080, 557, 603], [0.0066, 666, 682], [0.0094, 405, 434]]:
		p.push_back(["c", float(q[0]), (float(q[2]) - float(q[1])) * N.S, 0, N.BORE_Y, N.zp((float(q[1]) + float(q[2])) / 2.0), "cf4a0c", "z"])
	for t: Array in N.TEETH_PX: p.append_array(_rows(N._px(t), 2, blue))
	p.append_array([["c", 0.0171, (392.0 - 295.0) * N.S, 0, N.BORE_Y, N.zp(343.5), orange, "z"], ["c", 0.0160, (416.0 - 392.0) * N.S, 0, N.BORE_Y, N.zp(404.0), orange, "z"],
		box.call(297, 532, 367, 545, "b04a12")])   # the muzzle cap, its slot
	p.append_array(_stair(N.zp(505), N.yp(431), N.zp(668), N.yp(357), 6, orange)); p.append_array([box.call(655, 350, 868, 367, orange), box.call(828, 341, 868, 366, orange)])   # the rod, the handle
	p.append_array(_rows(N._px(N.MOUNT_PX), 4, orange)); p.push_back(box.call(446, 638, 462, 662, "0f0e13"))
	p.append_array(_rows(N._px(N.WELL_PX), 5, blue)); p.push_back(box.call(914, 789, 1192, 799, dark))
	for i in range(3, N.ROWS):   # the magazine: the darts seen in it below the well, its clear orange shell over them
		var y := N.ROW0 - i * N.PITCH; var zf := N.MAG_Z.x + 0.0025
		p.append_array([["b", 0.012, N.DART_R * 2.0, N.DART_L - N.TIP_L, 0, y, zf + N.TIP_L + (N.DART_L - N.TIP_L) / 2.0, "2f7fd3"], ["b", 0.012, N.DART_R * 1.8, N.TIP_L, 0, y, zf + N.TIP_L / 2.0, "f86a26"]])
	p.push_back(["b", 0.02, N.yp(823) - N.MAG_Y.x, N.MAG_Z.y - N.MAG_Z.x, 0, (N.yp(823) + N.MAG_Y.x) / 2.0, (N.MAG_Z.x + N.MAG_Z.y) / 2.0, "f08a4b", 0.3, 0.0, 0.45])
	p.push_back(["b", 0.021, 0.0055, N.MAG_Z.y - N.MAG_Z.x + 0.0016, 0, N.MAG_Y.x + 0.00275, (N.MAG_Z.x + N.MAG_Z.y) / 2.0, "e07a3a"])
	for q: Array in N.SCREWS: p.push_back(["c", 0.0026, 0.003, -0.03, N.yp(float(q[1])), N.zp(float(q[0])), "2c2d33", "x"])
	return p

## the rubber-band gatling's shelf picture (1.55.0), its side as the owner's photograph shows it (GatlingArt's measures; as every toy's picture, the barrel to the right: the photograph's mirror image):
## the stand's rail and foot plates; the barrels (the nearer the lighter), the groove burnt round each tip, the three rings
## and the flange edge-on, the bands aslant from the tips over the rings to the brass pegs a place round; the body's cover
## panels between its dark corner rails, the open stretch and the brass gears in it, the end discs and their legs edge-on,
## the screws, the thin brass wheel out of its lower corner; the top plate and the carry handle over it; behind the body
## the shaft's wheel of holes, the big wooden gear and the lobed plate (their red bands), the brass gears, a brass rod, the
## back plate and the cheek astride it, the hook and its spare bands; the crank's arm hanging down, its bolt, its beech knob
static func _gatling() -> Array:
	var G := GatlingArt; var ply := "dbb48a"; var cut := "6b4429"; var beech := "d9aa82"; var brass := "c9a14d"; var brass2 := "e0bd68"; var steel := "b4b7bb"; var tan := "c08a4c"; var red := "cf3d36"; var dark := "2a1c12"
	var line := func(a: Vector2, b: Vector2, w: float, col: String) -> Array:   # (a band from a to b [z, y], w thick, as short steps each meeting the next)
		var out: Array = []; var n := maxi(1, ceili(absf(b.y - a.y) * 1.25 / w))
		for i in n:
			var za := lerpf(a.x, b.x, float(i) / n); var zb := lerpf(a.x, b.x, float(i + 1) / n)
			out.push_back(["b", 0.03, w, absf(zb - za) + w * 0.5, 0, lerpf(a.y, b.y, (i + 0.5) / n), (za + zb) / 2.0, col])
		return out
	var p: Array = []; var zf := G.BODY_Z.x - G.PLY * 0.5; var zb := G.BODY_Z.y + G.PLY * 0.5   # (the end discs' middles)
	# the stand: the near rail, a foot plate under each leg
	p.append_array(_rows(G.rail_zy(), 10, ply))
	for z: float in [G.BODY_Z.x - G.PLY, G.BODY_Z.y]: p.push_back(["b", 0.03, G.FOOT_T, 0.042, 0, G.STAND_Y - G.FOOT_T * 0.5, z, cut])
	# the barrels: the far ones first, the one at the side last; the groove round each tip
	var bl := G.BACK_Z - G.TIP_Z; var bm := (G.BACK_Z + G.TIP_Z) * 0.5
	for q: Array in [[1.0, "bd916b"], [-1.0, "b88c66"], [0.7071068, "cb9e77"], [-0.7071068, "c69972"], [0.0, beech]]:
		var y := G.PITCH * float(q[0])
		p.push_back(["c", G.DOWEL_R, bl, 0, y, bm, q[1], "z"]); p.push_back(["b", 0.03, G.DOWEL_R * 2.0 - 0.0012, 0.0016, 0, y, G.NOTCH_Z, cut])
	# the three rings and the flange edge-on, a brass peg out of the flange behind each barrel
	for z: float in G.RING_Z: p.push_back(["b", 0.03, G.RING_R * 2.0, G.PLY, 0, 0, z, cut])
	p.push_back(["b", 0.03, G.FLANGE_R * 2.0, G.FLANGE_Z.y - G.FLANGE_Z.x, 0, 0, (G.FLANGE_Z.x + G.FLANGE_Z.y) * 0.5, "e2b890"])
	for i in 5: p.push_back(["s", 0.0024, 0, G.PEG_R * sin(PI * 0.5 + G.STEP * i), G.PEG_Z, brass])
	# the bands on the barrels this side: from the groove up over the front ring's edge, aslant over the other two to the peg a place round
	var z0 := float(G.RING_Z[0]); var zs := G.PEG_Z - z0
	for i in 5:
		var a := PI * 0.5 + G.STEP * i; var col := red if i % 2 == 1 else tan; var at := Vector2(G.NOTCH_Z, G.PITCH * sin(a))
		for j in 4:
			var z := float(G.RING_Z[j]) if j < 3 else G.PEG_Z; var aj := a + G.LAY_A * (z - z0) / zs
			var to := Vector2(z, (G.RING_R + 0.0008 if j < 3 else G.PEG_R - 0.0012) * sin(aj)); p.append_array(line.call(at, to, 0.0024, col)); at = to
	# the legs edge-on (each end disc and the second ply below the body), the body between them: dark (its corner rails, the
	# open stretch), the cover panels on its three faces this side, the brass gears in the open stretch, the screws
	for z: float in [zf, zb]:
		p.push_back(["b", 0.03, G.FLAT_Y - G.STAND_Y, G.PLY, 0, (G.FLAT_Y + G.STAND_Y) * 0.5, z, cut]); p.push_back(["b", 0.03, -0.0715 - G.STAND_Y, G.PLY, 0, (-0.0715 + G.STAND_Y) * 0.5, z - G.PLY, cut])
	p.push_back(["b", 0.03, G.OCT_C * 2.0 - 0.004, G.BODY_Z.y - G.BODY_Z.x, 0, 0, (G.BODY_Z.x + G.BODY_Z.y) * 0.5, "4a3020"])
	p.push_back(["b", 0.03, G.OCT_A * 2.0 - 0.006, G.GAP_Z.y - G.GAP_Z.x, 0, 0, (G.GAP_Z.x + G.GAP_Z.y) * 0.5, dark])
	p.push_back(["b", 0.03, G.MOD * (G.T_SUN + 2.0), 0.005, 0, 0, G.SUN_Z, "a8853c"])
	for sy: float in [0.7071068, 0.0, -0.7071068]: p.push_back(["b", 0.03, G.MOD * (G.T_PLANET + 2.0), 0.006, 0, G.PLANET_R * sy, G.SUN_Z, brass2])
	var hw := G.PANEL_W * 0.5
	for q: Array in [[G.BODY_Z.x + 0.0002, G.BULK_Z - G.PLY * 0.5 - 0.0002], [G.GAP_Z.y, G.BODY_Z.y - 0.0002]]:
		var len := float(q[1]) - float(q[0]); var zc := (float(q[0]) + float(q[1])) * 0.5
		for f: Array in [[0.7071068, "ecd0aa"], [0.0, "e3c197"], [-0.7071068, "cfab82"]]:   # (the upper face in the light, the lower in its own shade)
			p.push_back(["b", 0.03, hw * 2.0 * (0.7071068 if f[0] != 0.0 else 1.0), len, 0, G.OCT_A * float(f[0]), zc, f[1]])
	for z: float in [G.zp(1316.0), G.zp(1463.0), G.zp(1744.0)]:
		for sy: float in [0.7071068, 0.0, -0.7071068]: p.push_back(["c", 0.0032, 0.002, -0.03, G.OCT_A * sy, z, steel, "x"])
	p.push_back(["c", 0.0058, 0.002, -0.03, -0.0061, G.zp(1680.0), dark, "x"])   # (the round hole in the side's panel)
	var wy := G.WHEEL2_R * sin(G.WHEEL2_A); var wr := G.MOD * (G.T_WHEEL + 2.0) * 0.5   # the thin wheel: out of the lower corner, down to its edge
	p.push_back(["b", 0.03, -0.0400 - (wy - wr), 0.003, 0, (-0.0400 + wy - wr) * 0.5, G.WHEEL2_Z, brass])
	# the top plate (its tongue back to the back plate) edge-on, the carry handle on it and the screws through its lugs
	var t0 := zf - G.PLY * 0.5
	p.push_back(["b", 0.03, G.PLANK_T, -0.0160 - t0, 0, G.FLAT_Y + G.PLANK_T * 0.5, (t0 - 0.0160) * 0.5, cut])
	p.append_array(_spans(G._px(G.HANDLE_PX), 20, ply))
	for q: Array in G.FOOT_PX: p.push_back(["c", 0.0034, 0.002, -0.03, G.yp(float(q[1])), G.zp(float(q[0])), steel, "x"])
	# behind the body: the shaft, a brass rod under it; the wheel of holes, the lobed plate and the big gear (its teeth), the
	# red bands from the plate forward to the wheel; the drive gear and the one under it, their shaft back to the pinion
	p.push_back(["c", G.AXLE_R, G.BACK_PLATE - G.BODY_Z.y, 0, 0, (G.BACK_PLATE + G.BODY_Z.y) * 0.5, beech, "z"])
	var ry := G.ROD_R * sin(float(G.ROD_A[0])); var r0 := G.BODY_Z.y - 0.0050; var r1 := G.BACK_PLATE + G.BACK_T * 0.5 + 0.0053
	p.push_back(["c", 0.0019, r1 - r0, 0, ry, (r0 + r1) * 0.5, brass, "z"])
	for z: float in [G.BODY_Z.y + G.PLY + 0.0015, G.BACK_PLATE - G.BACK_T * 0.5 - 0.0015, G.BACK_PLATE + G.BACK_T * 0.5 + 0.0015]: p.push_back(["b", 0.03, 0.0074, 0.0030, 0, ry, z, brass2])
	p.push_back(["b", 0.03, 0.072, G.PLY, 0, 0, G.WHEEL_Z, cut]); p.push_back(["b", 0.03, (G.LOBE + 0.0158) * 2.0, G.PLY, 0, 0, G.CAM_Z, "8a5d3a"])
	p.push_back(["b", 0.03, G.BIG_R * 2.0, G.PLY, 0, 0, G.BIG_Z, cut])
	for i in 15: p.push_back(["b", 0.03, 0.0016, G.PLY + 0.0004, 0, G.BIG_R * 0.985 * cos(PI * (i + 1.0) / 16.0), G.BIG_Z, "a97a4f"])   # (its teeth, as they come round its edge)
	for sy: float in [1.0, -1.0]: p.append_array(line.call(Vector2(G.CAM_Z - G.PLY * 0.5, G.LOBE * sy), Vector2(G.WHEEL_Z + G.PLY * 0.5, 0.0240 * sy), 0.0024, red))
	p.push_back(["b", 0.03, G.MOD * (G.T_DRIVE + 2.0), 0.005, 0, 0, G.DRIVE_Z, brass]); p.push_back(["b", 0.03, G.MOD * (G.T_LAY + 2.0), 0.005, 0, G.LAY.y, G.DRIVE_Z, brass2])
	p.push_back(["c", 0.0024, G.CRANK_GEAR_Z + 0.006 - (G.DRIVE_Z - 0.005), 0, G.LAY.y, (G.CRANK_GEAR_Z + 0.006 + G.DRIVE_Z - 0.005) * 0.5, brass, "z"])
	# the back plate edge-on, the cheek astride it and its screw, the hook under the top plate and the spare bands hung in it
	p.push_back(["b", 0.03, G.BACK_R * 2.0, G.BACK_T, 0, 0, G.BACK_PLATE, cut])
	p.append_array(_rows(G.CHEEK_ZY, 10, ply)); p.push_back(["c", 0.0030, 0.002, -0.03, 0.0392, -0.0240, steel, "x"])
	p.append_array(_spans(G.HOOK_ZY, 10, ply))
	for q: Array in [[-0.0030, 0.030, tan], [0.0, 0.034, red], [0.0030, 0.028, "cd9a5e"]]: p.push_back(["b", 0.03, float(q[1]), 0.0026, 0, G.HOOK.y + 0.0012 - float(q[1]) * 0.5, G.HOOK.z + float(q[0]), q[2]])
	# the crank: its gear and the pinion under it, the brass sleeve, the arm hanging down, the bolt's dome, the knob on its pin
	p.push_back(["b", 0.03, G.MOD * (G.T_CRANK + 2.0), 0.005, 0, 0, G.CRANK_GEAR_Z, brass]); p.push_back(["b", 0.03, G.MOD * (G.T_PIN + 2.0), 0.005, 0, G.LAY.y, G.CRANK_GEAR_Z, brass2])
	p.push_back(["c", 0.0085, -G.ARM_T * 0.5 - (G.CRANK_GEAR_Z + 0.0025), 0, 0, (-G.ARM_T * 0.5 + G.CRANK_GEAR_Z + 0.0025) * 0.5, brass, "z"])
	p.push_back(["b", 0.03, 0.0120 + G.CRANK_R + 0.0100, G.ARM_T, 0, (0.0120 - G.CRANK_R - 0.0100) * 0.5, 0, cut]); p.push_back(["s", 0.0056, 0, 0, G.ARM_T * 0.5 + 0.0012, steel])
	var kz := G.ARM_T * 0.5
	p.append_array([["c", 0.0069, 0.0262, 0, -G.CRANK_R, kz + 0.0143, "cc9f79", "z"], ["c", 0.0098, 0.0170, 0, -G.CRANK_R, kz + 0.0346, "cc9f79", "z"], ["s", 0.0092, 0, -G.CRANK_R, kz + G.KNOB_L - 0.0092, "cc9f79"]])
	return p

## the tack crossbow's shelf picture (1.54.0), from the side as the owner's photograph (XbowArt's measures; its bow stood
## up and down as the photograph shows it, where in your hands it lies flat): the far arm and its string over the stock, the
## oak stock and grip, the near arm, its string across the stock's side to the latch; the bracket round the nose, its
## screws, the ring sight seen edge-on on its stem; the tack laid on the top in front of the latch fin, the trigger; the
## cork strip on the side and the spare tacks stuck in it, their knobs toward you
static func _xbow() -> Array:
	var X := XbowArt; var oak := "94633f"; var steel := "3d3a39"; var red := "e0262a"; var cord := "1d1b1a"; var cy := X.yp(615.0)
	var line := func(a: Vector2, b: Vector2, w: float, n: int, col: String) -> Array:   # (a band from a to b [z, y], w thick, as short steps: at least
		var out: Array = []                                                            # enough of them that each meets the next, none left apart)
		n = maxi(n, ceili(absf(b.y - a.y) * 1.25 / w))   # (each step's rise at most 0.8 of its thickness: it overlaps the next)
		for i in n:
			var za := lerpf(a.x, b.x, float(i) / n); var zb := lerpf(a.x, b.x, float(i + 1) / n)
			out.push_back(["b", 0.03, w, absf(zb - za) + w * 0.5, 0, lerpf(a.y, b.y, (i + 0.5) / n), (za + zb) / 2.0, col])
		return out
	var arm := func(sy: float, col: String) -> Array:   # (one arm of the bow, sy: up or down, along its sweep to the eyelet)
		var out: Array = []
		for i in X.ARM.size() - 1:
			var q0: Array = X.ARM[i]; var q1: Array = X.ARM[i + 1]
			out.append_array(line.call(Vector2(X.BOW_Z + float(q0[1]), cy + sy * float(q0[0])), Vector2(X.BOW_Z + float(q1[1]), cy + sy * float(q1[0])), 0.0084 - 0.0024 * i / X.ARM.size(), 1, col))
		out.push_back(["c", 0.0042, 0.03, 0, cy + sy * X.EYE.x, X.BOW_Z + X.EYE.y, "2a2827", "x"])
		return out
	var p: Array = []
	p.append_array(arm.call(1.0, "2c2a29")); p.append_array(line.call(Vector2(X.BOW_Z + X.EYE.y, cy + X.EYE.x), Vector2(X.SC.z, X.SC.y), 0.0018, 8, cord))
	p.append_array(_rows(X._px(X.STOCK_PX), 24, oak))
	p.push_back(["b", 0.03, 0.0016, X.zp(1383.0) - X.zp(614.0), 0, X.TOP_Y - 0.003, (X.zp(1383.0) + X.zp(614.0)) / 2.0, "7c5233"])   # (the top's edge, a little darker)
	p.append_array(arm.call(-1.0, steel)); p.append_array(line.call(Vector2(X.BOW_Z + X.EYE.y, cy - X.EYE.x), Vector2(X.SC.z, X.SC.y), 0.0018, 10, cord))
	# the bracket round the nose: its front, its side plate, its top strap; the screws; the ring sight edge-on on its stem, its nuts
	p.append_array([["b", 0.032, 0.0500, 0.0030, 0, 0.0546, X.NOSE_Z - 0.0008, steel], ["b", 0.032, X.yp(625.0) - X.yp(720.0), X.zp(700.0) - X.NOSE_Z, 0, (X.yp(625.0) + X.yp(720.0)) / 2.0, (X.zp(700.0) + X.NOSE_Z) / 2.0, steel],
		["b", 0.032, 0.0030, X.zp(700.0) - X.NOSE_Z, 0, X.TOP_Y - 0.0012, (X.zp(700.0) + X.NOSE_Z) / 2.0, steel]])
	p.append_array([["c", 0.0044, 0.003, -0.03, X.yp(665.0), X.zp(675.0), "5c5856", "x"], ["b", 0.0302, 0.0008, 0.0050, 0, X.yp(665.0), X.zp(675.0), "1a1918"], ["b", 0.0302, 0.0050, 0.0008, 0, X.yp(665.0), X.zp(675.0), "1a1918"]])
	p.append_array([["b", 0.03, X.RING_OUT * 2.0, X.RING_T, 0, X.TACK_Y, X.RING_Z, steel], ["b", 0.03, 0.0690 - 0.0280, X.RING_T, 0, (0.0280 + 0.0690) / 2.0, X.RING_Z, steel],
		["b", 0.03, 0.0062, 0.0036, 0, 0.0505, X.RING_Z - 0.0030, "2a2827"], ["b", 0.03, 0.0062, 0.0036, 0, 0.0365, X.RING_Z - 0.0030, "2a2827"]])
	# the tack laid on the top: its knob, its body flaring to the disc, the disc, its front; the needle
	var tz := func(o0: float, o1: float, r: float, col: String) -> Array:   # (round along it, between two of its lengths from its knob's back)
		return ["c", r, o1 - o0, 0, X.TACK_Y, X.TACK_BACK - (o0 + o1) / 2.0, col, "z"]
	p.append_array([tz.call(0.0, 0.0080, 0.0128, red), tz.call(0.0080, 0.0380, 0.0074, red), tz.call(0.0380, 0.0420, 0.0115, red), tz.call(0.0420, 0.0480, 0.0155, red),
		tz.call(0.0480, 0.0498, 0.0130, "c81f23"), tz.call(0.0490, 0.0856, 0.0009, "c9c6c2")])
	# the latch fin behind it, the trigger under the stock
	var fin: Array = []
	for q: Array in X.FIN: fin.push_back([float(q[0]), float(q[1])])
	p.append_array(_rows(fin, 6, steel))
	var tr: Array = [Vector2(X.TRIGGER_AT.z, X.TRIGGER_AT.y)]
	for q: Array in X.TRIGGER_PX: tr.push_back(Vector2(X.zp(float(q[0])), X.yp(float(q[1]))))
	for i in tr.size() - 1: p.append_array(line.call(tr[i], tr[i + 1], 0.0034, 1, steel))
	# the cork strip on this side, its clips, and the four spare tacks stuck in it (their discs, their knobs toward you)
	p.push_back(["b", 0.034, 0.024, 0.170, -0.002, X.STRIP_Y, X.STRIP_C, "b0855a"])
	for dz: float in [-0.0815, 0.0815]: p.push_back(["b", 0.036, 0.026, 0.004, -0.002, X.STRIP_Y, X.STRIP_C + dz, steel])
	for i in X.STRIP_N - 1:
		var z: float = X.STRIP_Z[i + 1]
		p.append_array([["c", 0.0155, 0.004, -0.024, X.STRIP_Y, z, "c81f23", "x"], ["c", 0.0128, 0.004, -0.030, X.STRIP_Y, z, red, "x"], ["c", 0.0050, 0.002, -0.034, X.STRIP_Y + 0.0045, z - 0.0035, "f06a6a", "x"]])
	return p

## the pump water gun's shelf picture (1.56.0), its side as the owner's photograph shows it (WaterArt's measures; as every
## toy's picture, the nozzle to the right: the photograph's mirror image): the clear blue tank and the water in it, its neck
## and orange cap; the clear blue barrel and what is seen in it (the dark grey valve and its green seal, the pale blue
## plunger, the white chamber), the dark blue rail and sight on it, the tubes under it; the orange nozzle, the lime collar,
## the lime cap and the dark blue ring at the pump tube's front; the orange pump (its ribs) and its lime back; the clear
## blue receiver, its sticker (the yellow of its words), the orange carry handle; the white frame (its trigger window open),
## the guard, the orange trigger, the grip's grey panels, the wave sticker; the screws
static func _water() -> Array:
	var W := WaterArt; var clear := "3a8fd6"; var white := "e9ebee"; var orange := "f2601d"; var lime := "b7e021"; var dblue := "1d47c4"
	var box := func(x0: float, y0: float, x1: float, y1: float, col: String, a := 1.0) -> Array:   # (a box between two pixels of the photograph)
		return ["b", 0.03, absf(W.yp(y1) - W.yp(y0)), absf(W.zp(x1) - W.zp(x0)), 0, (W.yp(y0) + W.yp(y1)) / 2.0, (W.zp(x0) + W.zp(x1)) / 2.0, col, 0.3, 0.0, a]
	var p: Array = []
	var tank: Array = []   # (the tank's outline: its profile down one side and back up the other; tank_prof: [radius, forward from its back])
	for q: Array in W.tank_prof(): tank.push_back([W.TANK_Z.y - float(q[1]), W.TANK_Y + float(q[0])])
	for i in range(W.tank_prof().size() - 1, -1, -1): var q: Array = W.tank_prof()[i]; tank.push_back([W.TANK_Z.y - float(q[1]), W.TANK_Y - float(q[0])])
	p.append_array(_rows(tank, 16, "5aa8de"))
	var top := W.TANK_Y - W.TANK_R + 2.0 * W.TANK_R * W.FULL; var water: Array = []
	for q: Array in tank: water.push_back([q[0], minf(float(q[1]), top)])
	p.append_array(_rows(water, 12, "2f86cf"))
	p.push_back(box.call(2296, 386, 2443, 422, "7fbbe6")); p.push_back(box.call(2280, 303, 2459, 386, orange))   # the neck, the cap (its ridges)
	for i in 8: p.push_back(box.call(2290 + i * 21, 310, 2298 + i * 21, 380, "c9440c"))
	p.push_back(box.call(460, 501, 1300, 729, clear))   # the barrel and what is in it
	p.append_array([box.call(444, 538, 593, 690, "3b3f45"), box.call(591, 576, 606, 654, "2f9a52"), box.call(765, 509, 911, 721, "8fc6ee"), box.call(1117, 510, 1300, 720, "eef2f5")])
	p.append_array([box.call(440, 452, 1240, 476, dblue), box.call(425, 449, 553, 476, dblue)])   # the rail, the sight
	p.append_array([box.call(460, 744, 1345, 774, "4f9ae0"), box.call(420, 836, 1345, 864, "4f9ae0")])   # the track, the pump tube
	p.append_array([box.call(122, 520, 323, 710, orange), box.call(150, 548, 300, 682, "f57a3c"), box.call(322, 465, 420, 765, lime)])   # the nozzle, the collar
	p.append_array([box.call(277, 760, 331, 880, lime), box.call(352, 752, 477, 888, dblue)])   # the lime cap, the dark blue ring
	p.append_array(_rows(W._px(W.PUMP_PX), 14, orange)); p.append_array(_rows(W._px(W.PUMP_REAR_PX), 12, lime))
	for i in 4: p.push_back(box.call(float(W.RIBS_PX[i][0]) + 12, 846, float(W.RIBS_PX[i][0]) + 22, 928, "c9440c"))
	p.append_array(_rows(W._px(W.RECV_PX), 16, clear)); p.append_array(_rows(W._px(W.STICKER_PX), 8, "36a8de"))
	p.append_array([box.call(1515, 567, 1690, 607, "ffd23a"), box.call(1490, 615, 1720, 652, "ffb02a")])   # the sticker's words
	p.append_array(_spans(W._px(W.handle_px()), 14, orange))
	p.append_array(_spans(W._px(W.FRAME_PX), 22, white)); p.append_array(_rows(W._px(W.GUARD_PX), 6, white))
	p.append_array(_rows(W._px(W.PANEL_PX), 10, "5b6168")); p.append_array(_rows(W._px(W.STRAP_PX), 12, "5b6168"))
	p.append_array(_rows(W._px(W.TRIGGER_PX), 6, orange)); p.append_array(_rows(W._px(W.WAVE_PX), 6, "2a8fd8"))
	for q: Array in W.SCREWS: p.push_back(["c", 0.0026, 0.003, -0.03, W.yp(float(q[1])), W.zp(float(q[0])), "8d9399", "x"])
	return p

## the dart pistol's shelf picture, from its left side as the film's first picture (DartGunArt's measures): the dark inside
## its window and its cut, the loaded dart (its point, its knurled barrel, its shaft out through the back to its blue
## flight, a white stripe along each fin's leading edge), the spring in the cut, the grip (its stippled panel, the blue back
## strap, the magazine's base), the frame and the rail under its nose, the trigger guard and the trigger, the slide stop,
## the blue along the frame, the silver band and the silver rear (its slanted ridges), the slide's black over all (the
## window open in it: the dart seen through it), its sights with their green dots
static func _darts() -> Array:
	var D := DartGunArt; var by := D.BORE_Y; var black := "1c1d21"; var blue := "2b54b8"; var silver := "c9ccd0"
	var zy := func(pts: Array) -> Array:   # (an outline of DartGunArt's, corners [u, h] (r), as [z, y])
		var out: Array = []
		for v: Vector2 in D._ol(pts, 3): out.push_back([v.x, v.y])
		return out
	var dz := func(u: float) -> float: return D.MUZZLE_Z + D.LOAD_U + u   # (along the loaded dart from its point)
	var p: Array = []
	var wy0 := by + D.WIN.z; var wy1 := by + D.WIN.w
	p.push_back(["b", 0.03, wy1 - wy0, D.WIN.y - D.WIN.x, 0, (wy0 + wy1) / 2.0, D.MUZZLE_Z + (D.WIN.x + D.WIN.y) / 2.0, "0b0b0d"])
	p.push_back(["b", 0.03, D.TOP - D.STEP.w, D.CUT.y - D.CUT.x, 0, by + (D.TOP + D.STEP.w) / 2.0, D.MUZZLE_Z + (D.CUT.x + D.CUT.y) / 2.0, "0b0b0d"])
	var s0: float = dz.call(0.085); var s1: float = dz.call(D.D_RING.x)
	p.push_back(["c", D.D_SHAFT_R, s1 - s0, 0, by, (s0 + s1) / 2.0, "101113", "z"])
	p.push_back(["c", 0.0017, 0.012, 0, by, dz.call(0.006), "1a1a1c", "z"])
	p.push_back(["c", 0.0038, 0.0100, 0, by, dz.call(0.0170), "b9bcc0", "z"]); p.push_back(["c", 0.0050, 0.0530, 0, by, dz.call(0.0485), "dfe2e5", "z"])
	p.push_back(["c", 0.0034, 0.0110, 0, by, dz.call(0.0800), "b9bcc0", "z"])
	for b: Array in [[0.0232, 0.0410], [0.0424, 0.0602], [0.0616, 0.0745]]: p.push_back(["c", 0.0050, float(b[1]) - float(b[0]), 0, by, dz.call((float(b[0]) + float(b[1])) / 2.0), "868a90", "z"])
	p.push_back(["c", 0.0027, D.D_RING.y - D.D_RING.x, 0, by, dz.call((D.D_RING.x + D.D_RING.y) / 2.0), "6f7378", "z"])
	var fy := D.D_SPAN * 0.7071; var f0: float = dz.call(D.D_FLIGHT.x); var f1: float = dz.call(D.D_FLIGHT.x + 0.024); var f2: float = dz.call(D.D_FLIGHT.y)
	p.append_array(_rows([[f0, by + 0.0007], [f1, by + fy], [f2, by + fy], [f2, by - fy], [f1, by - fy], [f0, by - 0.0007]], 12, "1f6fe0"))
	for i in 6:
		var t := (i + 0.5) / 6.0
		for sg: float in [-1.0, 1.0]: p.push_back(["b", 0.03, fy / 6.0 + 0.0004, 0.0035, 0, by + sg * lerpf(0.0007, fy, t), lerpf(f0, f1, t) + 0.0016, "f2f2ee"])
	for i in 7: p.push_back(["b", 0.03, 0.0188, 0.0011, 0, by, D.MUZZLE_Z + D.CUT.y - 0.0025 - i * 0.0040, "b9bcc0"])
	p.append_array(_rows(zy.call(D.grip_outline()), 16, "1a1b1e")); p.append_array(_rows(zy.call(D.panel_outline()), 10, "303237"))
	p.append_array(_rows(zy.call(D.strap_outline()), 10, blue)); p.append_array(_rows(zy.call(D.base_outline()), 4, blue))
	p.append_array(_rows(zy.call(D.FRAME_OL), 10, "222429"))
	var rf := D.FRAME_FOOT - 0.0050
	p.append_array(_rows(zy.call([[0.034, D.FRAME_FOOT + 0.001], [0.124, D.FRAME_FOOT + 0.001], [0.124, rf], [0.034, rf]]), 2, "1a1b1e"))
	for i in 5: p.push_back(["b", 0.03, 0.0026, 0.0044, 0, by + rf + 0.0013, D.MUZZLE_Z + 0.1105 - i * 0.0165, "0b0b0d"])
	p.append_array(_spans(zy.call(D.GUARD_OL), 8, "1d1e21"))
	p.push_back(["b", 0.03, 0.0190, 0.0050, 0, D.TRIGGER_AT.y - 0.0090, D.TRIGGER_AT.z - 0.0004, "34363b"])
	p.append_array(_rows(zy.call(D.BLUE_OL), 6, blue)); p.append_array(_rows(zy.call(D.BLUE_BACK_OL), 4, blue))
	p.append_array(_rows(zy.call([[0.193, D.SIL.y - 0.0050], [0.222, D.SIL.y - 0.0050], [0.222, D.SIL.y - 0.0094], [0.199, D.SIL.y - 0.0104]]), 2, "2a2c31"))
	p.append_array(_rows(zy.call(D.SILVER_OL), 8, silver))
	p.append_array(_rows(zy.call([[0.199, D.STEP.w], [D.LEN, D.STEP.w, 0.0015], [D.LEN, D.SIL.y, 0.0015], [0.199, D.SIL.y]]), 6, silver))
	for i in 7:
		var u0 := 0.2020 + i * 0.0054
		for j in 3:
			var t := (j + 0.5) / 3.0; var h := lerpf(D.SIL.y + 0.0023, D.STEP.w - 0.0022, t)
			p.push_back(["b", 0.03, (D.STEP.w - D.SIL.y - 0.0044) / 3.0 + 0.0003, 0.0026, 0, by + h, D.MUZZLE_Z + u0 + 0.0013 + 0.0066 * t, "9ea2a8"])
	var wr := (D.WIN.w - D.WIN.z) * 0.5; var wm := (D.WIN.z + D.WIN.w) * 0.5; var win: Array = []
	for q: Vector2 in D._stadium(Vector2(D.WIN.x + wr, wm), Vector2(D.WIN.y - wr, wm), wr, 6): win.push_back([D.MUZZLE_Z + q.x, by + q.y])
	p.append_array(_rows_open([zy.call([[0.026, D.SIL.x], [0.160, D.SIL.x], [0.160, D.TOP], [0.026, D.TOP]]), win], 14, black))
	p.append_array(_rows(zy.call([[0.0, D.TOP, 0.008], [0.034, D.TOP], [0.034, D.SIL.x], [0.010, D.SIL.x], [0.016, D.SIL.y], [0.0, D.SIL.y, 0.004]]), 10, black))
	p.append_array(_rows(zy.call([[0.150, D.TOP + 0.0008, 0.017], [D.CUT.x, D.TOP + 0.0008, 0.003], [D.CUT.x, D.STEP.w], [D.STEP.x, D.STEP.y], [0.150, D.STEP.y]]), 12, black))
	p.append_array(_rows(zy.call([[D.CUT.y, D.STEP.w], [D.CUT.y + 0.003, D.TOP + 0.001, 0.0015], [D.LEN, D.TOP + 0.001, 0.0035], [D.LEN, D.STEP.w]]), 10, black))
	p.append_array(_rows(zy.call([[0.226, D.TOP + 0.0005], [0.231, D.TOP + 0.0068, 0.0015], [0.2465, D.TOP + 0.0068, 0.0015], [0.248, D.TOP + 0.0005]]), 3, black))
	p.append_array(_rows(zy.call([[0.006, D.TOP - 0.001], [0.0085, D.TOP + 0.0055, 0.001], [0.0155, D.TOP + 0.0055, 0.001], [0.017, D.TOP - 0.001]]), 3, black))
	p.push_back(["s", 0.0016, 0, by + D.TOP + 0.0035, D.MUZZLE_Z + 0.0172, "77ff3a"]); p.push_back(["s", 0.0016, 0, by + D.TOP + 0.0044, D.MUZZLE_Z + 0.2487, "77ff3a"])
	return p

## outlines seen from the side (their points [z, y]: the first the edge, the others holes through it) as n boxes across
## them one above another, each row a box for each run between where it crosses them (so holes and hollows are left open)
static func _rows_open(polys: Array, n: int, col: String) -> Array:
	var lo := INF; var hi := -INF; var out: Array = []
	for q: Array in polys[0]: lo = minf(lo, float(q[1])); hi = maxf(hi, float(q[1]))
	var h := (hi - lo) / n
	for i in n:
		var y := lo + (i + 0.5) * h; var zs: Array = []
		for zy: Array in polys:
			for j in zy.size():
				var a: Array = zy[j]; var b: Array = zy[(j + 1) % zy.size()]; var ya := float(a[1]); var yb := float(b[1])
				if (ya <= y and yb > y) or (yb <= y and ya > y): zs.push_back(lerpf(float(a[0]), float(b[0]), (y - ya) / (yb - ya)))
		zs.sort()
		for j in range(0, zs.size() - 1, 2):
			var z0: float = zs[j]; var z1: float = zs[j + 1]
			if z1 > z0: out.push_back(["b", 0.03, h + 0.0004, z1 - z0, 0, y, (z0 + z1) / 2.0, col])
	return out

## an outline seen from the side (its points [z, y]) as n boxes across it one above another, each as wide as the outline at
## its middle (a shelf picture has no slanted parts)
static func _rows(zy: Array, n: int, col: String) -> Array:
	var lo := INF; var hi := -INF; var out: Array = []
	for q: Array in zy: lo = minf(lo, float(q[1])); hi = maxf(hi, float(q[1]))
	var h := (hi - lo) / n
	for i in n:
		var y := lo + (i + 0.5) * h; var z0 := INF; var z1 := -INF
		for j in zy.size():
			var a: Array = zy[j]; var b: Array = zy[(j + 1) % zy.size()]; var ya := float(a[1]); var yb := float(b[1])
			if (ya <= y and yb > y) or (yb <= y and ya > y):
				var z := lerpf(float(a[0]), float(b[0]), (y - ya) / (yb - ya)); z0 = minf(z0, z); z1 = maxf(z1, z)
		if z1 > z0: out.push_back(["b", 0.03, h + 0.0004, z1 - z0, 0, y, (z0 + z1) / 2.0, col])
	return out

## ...an outline with a hollow in it (an arch, a hook): each row as the stretches inside it (its crossings in pairs)
static func _spans(zy: Array, n: int, col: String) -> Array:
	var lo := INF; var hi := -INF; var out: Array = []
	for q: Array in zy: lo = minf(lo, float(q[1])); hi = maxf(hi, float(q[1]))
	var h := (hi - lo) / n
	for i in n:
		var y := lo + (i + 0.5) * h; var zs: Array = []
		for j in zy.size():
			var a: Array = zy[j]; var b: Array = zy[(j + 1) % zy.size()]; var ya := float(a[1]); var yb := float(b[1])
			if (ya <= y and yb > y) or (yb <= y and ya > y): zs.push_back(lerpf(float(a[0]), float(b[0]), (y - ya) / (yb - ya)))
		zs.sort()
		for j in range(0, zs.size() - 1, 2):
			if float(zs[j + 1]) > float(zs[j]): out.push_back(["b", 0.03, h + 0.0004, float(zs[j + 1]) - float(zs[j]), 0, y, (float(zs[j]) + float(zs[j + 1])) / 2.0, col])
	return out

## a straight band from (z0, y0) to (z1, y1) seen from the side, as short boxes stepping along it (a shelf picture has no slanted parts)
static func _stair(z0: float, y0: float, z1: float, y1: float, n: int, col: String) -> Array:
	var out := []
	for i in n:
		var za := lerpf(z0, z1, float(i) / n); var zb := lerpf(z0, z1, float(i + 1) / n)
		out.push_back(["b", 0.006, 0.006, absf(zb - za) + 0.002, 0, lerpf(y0, y1, (i + 0.5) / n), (za + zb) / 2.0, col])
	return out

static func build(id: String) -> Node3D:
	if id == "gl": return SlingArt.build()   # (the bouncy-ball slingshot is modelled in full, 1.42.0)
	if id == "rocket": return BottleArt.build()   # (and the bottle-rocket launcher, 1.45.0)
	if id == "flame": return TorchArt.build()   # (and the toy flamethrower, 1.47.0)
	if id == "smg": return CapArt.build()   # (and the cap gun, 1.48.0)
	if id == "rifle": return NerfArt.build()   # (and the foam-dart blaster, 1.52.0)
	if id == "sniper": return XbowArt.build()   # (and the tack crossbow, 1.54.0: the laser pointer rifle it took the place of is 응애's prize now, LaserArt)
	if id == "lmg": return GatlingArt.build()   # (and the rubber-band gatling, 1.55.0)
	if id == "shotgun": return WaterArt.build()   # (and the pump water gun, 1.56.0)
	if id == "ruler": return RulerArt.build()   # (and the 30 cm ruler the jab swings, 1.58.0)
	if id == "pistol": return DartGunArt.build()   # (and the dart pistol, 1.63.0)
	var g := Node3D.new()
	for p0: Array in parts(id):
		var p := p0.duplicate(); var tag := ""
		if p[p.size() - 1] is String and str(p[p.size() - 1]).begins_with("@"): tag = str(p.pop_back()).substr(1)   # a part the reload animation moves
		var m := MeshInstance3D.new(); var color: String; var extra: Array
		if p[0] == "b":
			var b := BoxMesh.new(); b.size = Vector3(p[1], p[2], p[3]); m.mesh = b; m.position = Vector3(p[4], p[5], p[6]); color = p[7]; extra = p.slice(8)
		elif p[0] == "c":
			var c := CylinderMesh.new(); c.bottom_radius = p[1]; c.top_radius = p[1] if (p.size() < 9 or p[8] < 0) else p[8]; c.height = p[2]; c.radial_segments = 16; m.mesh = c; m.position = Vector3(p[3], p[4], p[5]); color = p[6]
			if p[7] == "z": m.rotation.x = -PI / 2   # the top end points down the barrel
			elif p[7] == "x": m.rotation.z = PI / 2
			extra = p.slice(9)
		else:
			var s := SphereMesh.new(); s.radius = p[1]; s.height = p[1] * 2; m.mesh = s; m.position = Vector3(p[2], p[3], p[4]); color = p[5]; extra = []
		var mat := Gfx.std(Color(color), extra[0] if extra.size() > 0 else 0.55, extra[1] if extra.size() > 1 else 0.0)   # toy plastic: a little shine
		if extra.size() > 2: mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mat.albedo_color.a = extra[2]
		if color == "ff2a1a": mat.emission_enabled = true; mat.emission = Color(1, 0.1, 0.05)
		if color == "ffd166": mat.emission_enabled = true; mat.emission = Color(1, 0.7, 0.2)
		m.material_override = mat; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if tag == "": g.add_child(m)
		else:   # parts with the same name move together
			var grp: Node3D = g.get_node_or_null(tag)
			if grp == null: grp = Node3D.new(); grp.name = tag; g.add_child(grp)
			grp.add_child(m)
	return g

## the sounds of a reload, by how far along it is (0..1) (a third field "empty": only when it had none left as the reload began)
const RELOAD_SND := {
	# the foam-dart blaster (NerfArt's moments: R_DROP, R_HOME, R_BACK, R_SNAP): the release pressed and the empty magazine
	# out, the next one pushed home, the charging handle drawn back, let go to snap forward
	"rifle": [[NerfArt.R_DROP, "toy_dmag_out"], [NerfArt.R_IN.x, "toy_dmag_in"], [NerfArt.R_BACK, "toy_prime_back"], [NerfArt.R_SNAP, "toy_prime_home"]],   # (the next magazine's sound from the moment it is at the well: its knock, and its catch as it goes home)
	# the pump water gun (WaterArt's moments): the tank's cap unscrewed, the bottle poured in, the cap screwed on, the pump
	# worked once (back, home)
	"shotgun": WaterArt.RELOAD_SND,
	# the tack crossbow (XbowArt's moments): the empty cork strip unclipped off its rail, the next one clipped on; the string
	# drawn back to the latch and caught there, the tack plucked out of the strip and laid on the top (the last four only if
	# its string was not drawn, its tack not laid, as the reload began: reload_step)
	"sniper": [[XbowArt.R_OFF.x, "toy_xclip_out"], [XbowArt.R_ON.x + 0.02, "toy_xclip_in"], [XbowArt.R_DRAW.x, "toy_xdraw", "draw"], [XbowArt.R_DRAW.y, "toy_xlatch", "draw"],
		[XbowArt.R_PLUCK, "toy_xpluck", "tack"], [XbowArt.R_PLACED, "toy_xtack", "tack"]],
	# the cap gun (CapArt's moments: R_OPEN, R_OFF, R_ON, R_SHUT): the latch pushed and the cylinder swung out, the burnt ring
	# flicked off, the next one pressed onto the star, the snap that shuts the cylinder
	"smg": [[0.04, "toy_cyl_open"], [0.28, "toy_ring_off"], [0.66, "toy_ring_on"], [0.86, "toy_cyl_shut"]],
	"rocket": [[0.30, "toy_rocket_in"], [0.74, "toy_hammer"]],   # (BottleArt.RL: the next rocket pushed into the bottle; the hammer cocked, BottleArt.COCK)
	"gl": [[0.17, "toy_mag_out"], [0.57, "toy_mag_in"], [0.65, "toy_ball_pop", "empty"], [0.71, "toy_draw"]], "lmg": GatlingArt.RELOAD_SND,   # (the rubber-band gatling's: each barrel's band hooked on, drawn out and let snap home, GatlingArt)
	# the dart pistol (DartGunArt's moments, 1.63.0): the next dart's point set in the hole at the slide's back, the dart
	# slid home and the spring taking it
	"pistol": [[DartGunArt.R_IN, "toy_din"], [DartGunArt.R_HOME, "toy_dhome"]],
	# the toy flamethrower (TorchArt's moments): the lid pushed shut, each latch flipped, the can lifted out, the next one home
	# on the valve, each strap pressed shut, the lid flicked open, the wheel struck, the pilot lit
	"flame": [[0.095, "toy_zippo_close"], [0.14, "toy_latch"], [0.19, "toy_latch"], [0.33, "toy_can_out"], [0.67, "toy_can_in"], [0.75, "toy_latch"], [0.80, "toy_latch"],
		[0.845, "toy_zippo_open"], [0.89, "toy_zippo_strike"], [0.92, "toy_torch_light"]],
}
## the sounds of a toy made ready again after its shot (while it has more), by the seconds since the shot: the slingshot's
## next ball popping up into its pouch (heard too if a reload has begun meanwhile: that goes on), and the pouch drawn back
## (not then: your hand is at the tube) (SlingArt.CYCLE)
const SHOT_SND := {"gl": [[0.30, "toy_ball_pop", "reloading too"], [0.52, "toy_draw"]],
	# the tack crossbow (XbowArt.C_*): your left hand draws its string back to the latch, which catches it; plucks the next
	# tack out of the strip and lays it on the top (not if a reload has begun: that does them)
	"sniper": [[XbowArt.C_DRAW.x, "toy_xdraw"], [XbowArt.C_LATCH, "toy_xlatch"], [XbowArt.C_PLUCK, "toy_xpluck"], [XbowArt.C_PLACED, "toy_xtack"]],
	# the pump water gun (WaterArt.S_*): your left hand works the pump after the shot, back and home again (not if a reload has
	# begun: that ends with it)
	"shotgun": WaterArt.SHOT_SND}

## whether a reload's step with a third field (RELOAD_SND) is done this time (mag: the rounds it had as it began, s0 the
## seconds since its shot then): the crossbow's as XbowArt says (its string drawn again only if it was not); the others'
## ("empty") only if it had none left
static func reload_step(id: String, tag: String, mag: float, s0: float) -> bool:
	if id == "sniper": return XbowArt.reload_step(tag, mag, s0)
	if id == "lmg": return GatlingArt.reload_step(tag, mag)
	return mag <= 0.0

## how the toy looks right now: f is how far a reload has got (-1: not reloading), mag the rounds in it of max, since the seconds since the last shot.
## The toys modelled in full say what they show (SlingArt.pose, BottleArt.pose, TorchArt.pose, CapArt.pose, NerfArt.pose,
## XbowArt.pose, GatlingArt.pose, WaterArt.pose); the others nothing
static func pose(g: Node3D, id: String, f: float, mag: float, max_mag: float, since: float) -> Dictionary:
	match id:
		"gl": return SlingArt.pose(g, f, mag, max_mag, since)   # the slingshot: its pouch, your left hand, the bands, the tube of balls
		"rocket": return BottleArt.pose(g, f, mag, max_mag, since)   # the bottle launcher: the hammer, the flint wheel, the fuse, the rocket, your left hand
		"flame": return TorchArt.pose(g, f, mag, max_mag, since)   # the toy flamethrower: the lighter, the straps, the can, the trigger, the fire, your left hand
		"smg": return CapArt.pose(g, f, mag, max_mag, since)   # the cap gun: the hammer, the cylinder and its crane, the rings of caps, the fire, your hands
		"rifle": return NerfArt.pose(g, f, mag, max_mag, since)   # the foam-dart blaster: the trigger, the darts in the magazine, the magazines, the charging handle, your hands
		"sniper": return XbowArt.pose(g, f, mag, max_mag, since)   # the tack crossbow: the trigger, the latch, the string and the bow, the tacks, the cork strips, your hands
		"lmg": return GatlingArt.pose(g, f, mag, max_mag, since)   # the rubber-band gatling: the barrels and their bands, the gears, the crank, your hands
		"shotgun": return WaterArt.pose(g, f, mag, max_mag, since)   # the pump water gun: the trigger, the pump and the plunger, the water in the tank, its cap, the bottle, your hands
		"pistol": return DartGunArt.pose(g, f, mag, max_mag, since)   # the dart pistol: the trigger, the spring, the dart in it (blue and red by turns) and the next one loaded, your hands
	return {}
