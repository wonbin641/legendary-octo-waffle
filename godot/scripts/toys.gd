class_name Toys
## Stage 5's guns are toys. The same eight guns underneath, each drawn as something from the toy box, and one more that only
## this stage has (the toy flamethrower: a gas can and a lighter on a pistol grip, TorchArt). The jab swings a 30 cm ruler.
## Six are modelled in full, each from the owner's pictures (the slingshot SlingArt, the bottle-rocket launcher BottleArt,
## the flamethrower TorchArt, the cap gun CapArt, the foam-dart blaster NerfArt, the laser pointer rifle LaserArt); the
## others are built of plain parts (parts)

const NAMES := {"pistol": "다트 권총", "shotgun": "펌프 물총", "rifle": "너프 블래스터", "smg": "연발 딱총", "sniper": "레이저 포인터 라이플", "gl": "탱탱볼 새총",
	"lmg": "고무줄 개틀링건", "rocket": "병로켓 발사기", "flame": "장난감 화염방사기", "ruler": "30cm 자"}
const LENGTH := {"pistol": 0.3, "shotgun": 0.56, "rifle": 0.39, "smg": 0.37, "sniper": 0.72, "gl": 0.32, "lmg": 0.74, "rocket": 0.43, "flame": 0.43, "ruler": 0.5}
const ORDER := ["pistol", "shotgun", "rifle", "smg", "sniper", "gl", "lmg", "rocket", "flame"]
## where a toy is held at the hip, if not where the others are: the slingshot a little up and in, so its drawn pouch and
## your hand on it are not under the toy's name at the bottom right
const HIP := {"gl": Vector3(-0.04, 0.03, 0.0)}
## the nine toy guns in key order (1-9): the guns in your weapon layout (lo: 무기 편성) first, in its order (an empty slot takes
## no number), then the others in the order you put them in (rest: Store.save.toy_order), any it lacks last
static func order_for(lo: Array, rest: Array) -> Array:
	var out: Array = []
	for id in lo + rest + ORDER:
		if id != null and ORDER.has(id) and not out.has(id): out.push_back(id)
	return out
## how many of those come from the weapon layout: they keep its order, and the others come after them
static func lead(lo: Array) -> int:
	var seen: Array = []
	for id in lo:
		if id != null and ORDER.has(id) and not seen.has(id): seen.push_back(id)
	return seen.size()

# each part: ["b", sx, sy, sz, x, y, z, colour, rough, metal, alpha]  a box
#            ["c", radius, length, x, y, z, colour, axis, top radius (-1: same), rough, metal, alpha]  a cylinder along x, y or z
#            ["s", radius, x, y, z, colour]  a ball.   the barrel points along -z, the hand holds it at the origin
static func parts(id: String) -> Array:
	match id:
		"pistol": return [   # a dart pistol: yellow body, orange muzzle, a suction dart sticking out
			["b", 0.042, 0.062, 0.2, 0, 0, -0.1, "f4d35e"], ["b", 0.044, 0.02, 0.16, 0, 0.04, -0.1, "f77f00"], ["b", 0.04, 0.12, 0.05, 0, -0.085, -0.02, "3d7dca"],
			["c", 0.018, 0.08, 0, 0.004, -0.24, "f77f00", "z"], ["c", 0.006, 0.07, 0, 0.004, -0.3, "f2f2f2", "z"], ["c", 0.02, 0.014, 0, 0.004, -0.34, "e63946", "z", 0.012],
			["b", 0.012, 0.03, 0.012, 0, -0.035, -0.07, "e63946"]]
		"shotgun": return [   # a pump water gun: green body, a see-through blue tank, an orange pump
			["b", 0.06, 0.075, 0.42, 0, 0, -0.21, "5fbf8f"], ["c", 0.05, 0.22, 0, 0.085, -0.17, "3d8bd4", "z", -1, 0.1, 0.0, 0.55], ["c", 0.02, 0.03, 0, 0.145, -0.17, "e63946", "y", "@cap"], ["c", 0.043, 0.2, 0, 0.085, -0.17, "1f6fd0", "z", -1, 0.1, 0.0, 0.85, "@water"],
			["c", 0.03, 0.13, 0.03, 0.25, -0.17, "d7f0ff", "y", -1, 0.1, 0.0, 0.6, "@bottle"], ["c", 0.014, 0.03, 0.03, 0.17, -0.17, "3d7dca", "y", "@bottle"],
			["c", 0.03, 0.15, 0, -0.055, -0.33, "f77f00", "z", "@pump"], ["c", 0.014, 0.1, 0, 0.0, -0.47, "f77f00", "z"], ["c", 0.009, 0.02, 0, 0.0, -0.53, "f4d35e", "z"],
			["b", 0.05, 0.13, 0.06, 0, -0.1, -0.03, "2a9d8f"], ["b", 0.05, 0.06, 0.16, 0, -0.01, 0.08, "2a9d8f"], ["b", 0.012, 0.035, 0.012, 0, -0.04, -0.08, "e63946"]]
		"rifle": return _nerf()   # the foam-dart blaster (its model in your hands is NerfArt's; this is its shelf picture)
		"smg": return _cap()   # the cap gun (its model in your hands is CapArt's; this is its shelf picture)
		"sniper": return _laser()   # the laser pointer rifle (its model in your hands is LaserArt's; this is its shelf picture)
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
		"lmg": return [   # a rubber-band gatling: a wooden frame, six rods in a ring, a hand crank, bands stretched along it
			["b", 0.06, 0.06, 0.46, 0, -0.03, -0.2, "c98b5a"], ["b", 0.045, 0.13, 0.055, 0, -0.12, -0.02, "8d5a34"], ["c", 0.055, 0.02, 0, 0.04, -0.28, "8d5a34", "z"], ["c", 0.055, 0.02, 0, 0.04, -0.72, "8d5a34", "z"],
			["c", 0.008, 0.46, 0.036, 0.04, -0.5, "e9c46a", "z"], ["c", 0.008, 0.46, -0.036, 0.04, -0.5, "e9c46a", "z"], ["c", 0.008, 0.46, 0.018, 0.071, -0.5, "e9c46a", "z"], ["c", 0.008, 0.46, -0.018, 0.071, -0.5, "e9c46a", "z"],
			["c", 0.008, 0.46, 0.018, 0.009, -0.5, "e9c46a", "z"], ["c", 0.008, 0.46, -0.018, 0.009, -0.5, "e9c46a", "z"], ["b", 0.004, 0.004, 0.44, 0.03, 0.082, -0.5, "f4d35e"], ["b", 0.004, 0.004, 0.44, -0.03, 0.082, -0.5, "f4d35e"],
			["c", 0.008, 0.09, 0.075, 0.04, -0.26, "8d99ae", "x", -1, 0.3, 0.8], ["c", 0.014, 0.05, 0.12, 0.02, -0.26, "e63946", "y"], ["b", 0.05, 0.06, 0.16, 0, -0.02, 0.1, "c98b5a"]]
		"rocket": return _bottle()   # the bottle-rocket launcher (its model in your hands is BottleArt's; this is its shelf picture)
		"flame": return _torch()   # the toy flamethrower (its model in your hands is TorchArt's; this is its shelf picture)
		"ruler": return [   # a clear yellow 30 cm ruler with its centimetre marks
			["b", 0.036, 0.004, 0.5, 0, 0, -0.25, "ffe066", 0.3, 0.0, 0.8], ["b", 0.012, 0.005, 0.002, -0.01, 0.001, -0.05, "2b2d42"], ["b", 0.012, 0.005, 0.002, -0.01, 0.001, -0.1, "2b2d42"], ["b", 0.018, 0.005, 0.002, -0.008, 0.001, -0.15, "2b2d42"],
			["b", 0.012, 0.005, 0.002, -0.01, 0.001, -0.2, "2b2d42"], ["b", 0.012, 0.005, 0.002, -0.01, 0.001, -0.25, "2b2d42"], ["b", 0.018, 0.005, 0.002, -0.008, 0.001, -0.3, "2b2d42"], ["b", 0.012, 0.005, 0.002, -0.01, 0.001, -0.35, "2b2d42"],
			["b", 0.012, 0.005, 0.002, -0.01, 0.001, -0.4, "2b2d42"], ["b", 0.018, 0.005, 0.002, -0.008, 0.001, -0.45, "2b2d42"]]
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

## the laser pointer rifle's shelf picture, from the side as the owner's photograph (LaserArt's measures): the barrel and the
## magazine behind (its green strip); the black stock with its window open, its lever and its rubber pad, the buffer tube
## and its nut, the end plate; the grip; the black upper with its rail and charging handle, the black lower and its
## panel, the raw aluminium lower behind it, its trigger guard and trigger, the bolt catch, the selector, the silver
## bracket (its hole and slot open); the handguard with the slots seen in its faces, its rail and the copper rail under it;
## the copper heatsink, the laser module (its brass rings, the knurled one, the brass band with the green light in it); the
## switch box on the rail and the silver tape, the red and black wires; the brass muzzle, the glass sleeve with its rods,
## the light in it; the scope on its two rings (their risers, the windows in them), its turrets and its knob
static func _laser() -> Array:
	var L := LaserArt; var blk := "1c1d20"; var poly := "19191b"; var alu := "cfd2d6"; var brass := "d0aa6a"; var copper := "c68a72"; var green := "39ff73"; var sc := "141518"
	var cz := func(r: float, x0: float, x1: float, y: float, col: String) -> Array:   # (round along the barrel, r its radius, between two pixels x)
		return ["c", r, absf(x1 - x0) * L.S, 0, y, L.zp((x0 + x1) / 2.0), col, "z"]
	var box := func(x0: float, y0: float, x1: float, y1: float, col: String) -> Array:   # (a box between two pixels of the photograph)
		return ["b", 0.03, absf(L.yp(y1) - L.yp(y0)), absf(L.zp(x1) - L.zp(x0)), 0, (L.yp(y0) + L.yp(y1)) / 2.0, (L.zp(x0) + L.zp(x1)) / 2.0, col]
	var teeth := func(z0: float, z1: float, y0: float, h: float, pitch: float, long: float, col: String) -> Array:   # (a rail's teeth from y0, h high)
		var out: Array = []; var z := z0 + long * 0.5
		while z + long * 0.5 <= z1 + 1e-6: out.push_back(["b", 0.02, h, long, 0, y0 + h * 0.5, z, col]); z += pitch
		return out
	var wire := func(pts: Array, col: String) -> Array:   # (a wire through pixels [x, y], as short steps)
		var out: Array = []
		for i in pts.size() - 1:
			var a: Array = pts[i]; var b: Array = pts[i + 1]
			out.append_array(_stair(L.zp(float(a[0])), L.yp(float(a[1])), L.zp(float(b[0])), L.yp(float(b[1])), 3, col).map(func(q: Array) -> Array: q[2] = 0.0024; return q))
		return out
	var clip := func(pts: Array, r: Rect2) -> Array:   # (an outline's pixels cut to a rectangle of the photograph, as the toy's [z, y])
		var out: Array = []
		for pc: PackedVector2Array in Geometry2D.intersect_polygons(L._pv(pts), PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])):
			var zy: Array = []
			for v: Vector2 in pc: zy.push_back([L.zp(v.x), L.yp(v.y)])
			out.push_back(zy)
		return out
	var p: Array = []
	# behind: the barrel; the magazine, its floor plate, the green strip down its side
	p.push_back(cz.call(0.0110, 405.0, 1090.0, L.BORE_Y, "2b2c2f"))
	p.push_back(["b", 0.022, L.MAG_Y.y - L.MAG_Y.x, L.MAG_Z.y - L.MAG_Z.x, 0, (L.MAG_Y.x + L.MAG_Y.y) / 2.0, L.MAG_C.z, poly])
	p.push_back(["b", 0.025, 0.0048, L.MAG_Z.y - L.MAG_Z.x + 0.0034, 0, L.MAG_Y.x + 0.0024, L.MAG_C.z, "2a2b2f"])
	p.push_back(["b", 0.023, 0.044, 0.0030, 0, L.MAG_Y.x + 0.031, L.MAG_C.z + 0.010, green])
	# the stock (its window open), the lever in it, its rubber pad; the buffer tube, its nut, the end plate
	p.append_array(_rows_open([L._px(L.STOCK_PX), L._px(L.WINDOW_PX)], 24, poly)); p.append_array(_rows(L._px(L.LEVER_PX), 3, "26272b"))
	for zy: Array in clip.call(L.STOCK_PX, Rect2(2340, 700, 80, 500)): p.append_array(_rows_open([zy], 14, "0e0e10"))
	p.append_array([cz.call(0.01485, 1808.0, 1880.0, L.yp(800.0), alu), cz.call(0.0200, 1757.0, 1808.0, L.yp(800.0), "3b342b"), box.call(1766, 736, 1792, 904, blk)])
	# the grip (down its front, up its back)
	var gs: Array = []
	for q: Array in L.GRIP_SEC: gs.push_back([L.zp(float(q[1])), L.yp(float(q[0]))])
	for i in range(L.GRIP_SEC.size() - 1, -1, -1): var q: Array = L.GRIP_SEC[i]; gs.push_back([L.zp(float(q[2])), L.yp(float(q[0]))])
	p.append_array(_rows(gs, 16, poly))
	# the receivers: the upper, its rail, the charging handle; the lower, its panel; the raw aluminium lower, its guard and trigger; the bolt catch, the selector; the bracket
	p.append_array(_rows(L._px(L.UPPER_PX), 10, blk)); p.append_array(_rows(L._px(L.CH_PX), 2, blk))
	var top := L.yp(705.0)
	p.append_array(teeth.call(L.zp(1086.0), L.zp(1600.0), top, 0.0035, 0.010, 0.0060, blk)); p.push_back(["b", 0.02, 0.0044, L.zp(1700.0) - L.zp(1602.0), 0, top + 0.0022, (L.zp(1602.0) + L.zp(1700.0)) * 0.5, blk])
	p.append_array(_rows(L._px(L.LOWER_PX), 12, blk)); p.append_array(_rows(L._px(L.PANEL_PX), 8, "26272b"))
	p.append_array(_rows(L._px(L.SILVER_PX), 14, alu)); p.append_array(_rows_open([L._px(L.GUARD_F_PX)], 8, alu)); p.append_array(_rows_open([L._px(L.GUARD_R_PX)], 8, alu))
	p.append_array(_rows(L._px(L.TRIGGER_PX), 6, "e3e5e8")); p.append_array(_rows(L._px(L.BOLT_PX), 6, blk)); p.append_array(_rows(L._px(L.SELECTOR_PX), 2, blk))
	var hole: Array = []
	for v: Vector2 in L._round(Vector2(1211, 951), 10.0): hole.push_back([L.zp(v.x), L.yp(v.y)])
	p.append_array(_rows_open([L._px(L.BRACKET_PX), hole, L._px([[1259, 912], [1271, 912], [1271, 980], [1259, 980]])], 14, "b9bcc1"))
	# the handguard: its body, the slots seen through its faces on this side, its rail; the copper rail under its front
	p.push_back(["b", 0.046, 0.0532, L.HG_Z.z - L.HG_Z.x, 0, L.HG_Y, (L.HG_Z.x + L.HG_Z.z) * 0.5, blk])
	for q: Array in L.HG_ROWS:
		var a: Vector2 = L.HG_OCT[q[0]] * 0.001; var b: Vector2 = L.HG_OCT[q[1]] * 0.001; var tr: Vector2 = q[2]
		if a.x > 0.0: continue   # (the faces on the far side: behind these)
		var y0 := L.HG_Y + lerpf(a.y, b.y, tr.x); var y1 := L.HG_Y + lerpf(a.y, b.y, tr.y)
		for r: Array in q[3]: p.push_back(["b", 0.01, absf(y1 - y0), absf(L.zp(float(r[1])) - L.zp(float(r[0]))), 0, (y0 + y1) * 0.5, (L.zp(float(r[0])) + L.zp(float(r[1]))) * 0.5, "0a0a0b"])
	p.append_array(teeth.call(L.zp(486.0), L.zp(1078.0), L.HG_Y + 0.0266, 0.0029, 0.010, 0.0074, blk))
	p.push_back(box.call(476, 869, 726, 891, copper)); p.append_array(teeth.call(L.zp(480.0), L.zp(724.0), L.yp(890.5) - 0.0036, 0.0036, 0.008, 0.0054, copper))
	# the heatsink: its core, its block, its fins, its back plate
	p.push_back(cz.call(0.0095, 577.0, 805.0, L.LY, "a3705c"))
	var fins: Array = [[577.0, 600.0]]
	for i in 9: fins.push_back([607.0 + 21.4 * i, 618.0 + 21.4 * i])
	fins.push_back([794.0, 805.0])
	for q: Array in fins: p.push_back(["b", 0.0244, 0.0244, (float(q[1]) - float(q[0])) * L.S, 0, L.LY, L.zp((float(q[0]) + float(q[1])) * 0.5), copper])
	# the laser module: the boot, the brass ring, the knurled one, its black tail, the brass band (the green light in it), its ribbed black head
	p.append_array([cz.call(0.0090, 1166.0, 1176.0, L.LY, "121214"), cz.call(0.0134, 1152.0, 1166.0, L.LY, brass), cz.call(0.0141, 1112.0, 1152.0, L.LY, "b18c52"),
		cz.call(0.0129, 995.0, 1112.0, L.LY, blk), cz.call(0.0145, 930.0, 995.0, L.LY, brass), cz.call(0.0125, 805.0, 930.0, L.LY, blk), cz.call(0.0136, 808.0, 855.0, L.LY, blk)])
	for i in 8: var g0 := 1.5 + i * 9.3; p.push_back(cz.call(0.0136, 930.0 - g0 - 5.2, 930.0 - g0 - 0.6, L.LY, blk))
	p.append_array([["c", 0.0035, 0.0009, L.LX - 0.0145, L.LY, L.zp(964.0), "0b0b0c", "x"], ["c", 0.0024, 0.0009, L.LX - 0.0150, L.LY, L.zp(964.0), green, "x"]])
	# the switch box on the rail, its button and clamp, the silver tape; the wires
	p.append_array([box.call(1000, 688, 1049, 700, poly), box.call(986, 665, 1063, 692, poly), box.call(1007, 657, 1038, 667, "121214"), box.call(1053, 684, 1084, 759, "c3c6ca")])
	p.append_array(wire.call([[1062, 686], [1100, 703], [1150, 722], [1190, 730], [1218, 748], [1222, 778], [1205, 798], [1172, 801]], "c91d1b"))
	p.append_array(wire.call([[988, 688], [976, 710], [980, 735], [992, 754], [1012, 753], [1045, 752], [1075, 747], [1110, 738], [1150, 731]], "c91d1b"))
	p.append_array(wire.call([[1170, 812], [1205, 814], [1240, 830], [1255, 855], [1258, 900], [1258, 940]], "0d0e10"))
	p.append_array(wire.call([[1170, 806], [1210, 808], [1250, 820], [1265, 845], [1267, 880], [1266, 930], [1265, 990]], "c91d1b"))
	# the muzzle: brass, its body, the glass sleeve between its rods (the light in its front, the dark behind), its front ring
	p.append_array([cz.call(0.0141, 376.0, 413.0, L.BORE_Y, brass), cz.call(0.0158, 367.0, 376.0, L.BORE_Y, brass), cz.call(0.0176, 272.0, 367.0, L.BORE_Y, brass),
		cz.call(0.0160, 243.0, 272.0, L.BORE_Y, brass), cz.call(0.0104, 205.0, 234.0, L.BORE_Y, "e9eef2"), cz.call(0.0104, 233.5, 244.0, L.BORE_Y, "060607")])
	p.push_back(["c", 0.0112, 40.0 * L.S, 0, L.BORE_Y, L.zp(224.0), "cfe3ea", "z", -1, 0.1, 0.0, 0.45])
	for sy: float in [-1.0, 1.0]: p.push_back(["b", 0.002, 0.0020, 42.0 * L.S, 0, L.BORE_Y + sy * 0.0128, L.zp(224.0), brass])
	p.push_back(cz.call(0.0161, 155.0, 205.0, L.BORE_Y, brass))
	# the scope: the rings' risers and clamps (the windows in them); the scope itself (its outline round its axis); the rings round it, their ears; the saddle, the turrets, the knob
	for cx: float in [1283.0, 1483.0]:
		var mount: Array = []
		for q: Array in L.MOUNT_PX: mount.push_back([float(q[0]) + cx - 1278.0, q[1]])
		p.append_array(_rows(L._px(mount), 5, sc)); p.push_back(box.call(cx - 42.0, 686, cx + 42.0, 707, sc)); p.push_back(box.call(cx - 38.0, 626, cx - 14.0, 684, "0a0a0b"))
	var sp: Array = []
	for q: Array in L.SCOPE_PROF: sp.push_back([L.zp(float(q[0])), L.SC_Y + float(q[1]) * L.S])
	for i in range(L.SCOPE_PROF.size() - 1, -1, -1): var q: Array = L.SCOPE_PROF[i]; sp.push_back([L.zp(float(q[0])), L.SC_Y - float(q[1]) * L.S])
	p.append_array(_rows(sp, 16, sc))
	for cx: float in [1283.0, 1483.0]: p.append_array([box.call(cx - 36.0, 574.0 - 56.0, cx + 36.0, 574.0 + 56.0, "1d1e22"), box.call(cx - 34.0, 530, cx + 34.0, 600, "1d1e22")])
	p.push_back(box.call(1336, 574.0 - 52.5, 1424, 574.0 + 52.5, sc))
	p.append_array([["c", 0.0115, (521.0 - 499.0) * L.S, 0, L.yp(510.0), L.zp(1379.0), sc, "y"], ["c", 0.0134, (499.0 - 467.0) * L.S, 0, L.yp(483.0), L.zp(1379.0), "26282c", "y"],
		["c", 0.0148, (512.0 - 488.0) * L.S, 0, L.yp(500.0), L.zp(1595.0), sc, "y"], ["c", 0.0149, (488.0 - 455.0) * L.S, 0, L.yp(471.5), L.zp(1595.0), "26282c", "y"],
		["c", 0.0147, 0.0098, -0.024, L.yp(572.0), L.zp(1402.0), "26282c", "x"], ["c", 0.0124, 0.0008, -0.0336, L.yp(572.0), L.zp(1402.0), sc, "x"]])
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
	if id == "sniper": return LaserArt.build()   # (and the laser pointer rifle, 1.53.0)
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
	"shotgun": [[0.02, "toy_cork"], [0.16, "toy_glug"], [0.6, "toy_click"], [0.7, "toy_pump"], [0.8, "toy_pump"], [0.9, "toy_pump"]],
	# the laser pointer rifle (LaserArt's moments: R_DROP, R_HOME, R_BOLT): the release pressed and the empty magazine out,
	# the next one pushed home, the bolt catch snapping and the lights filling again
	"sniper": [[LaserArt.R_DROP, "toy_lmag_out"], [LaserArt.R_HOME - 0.01, "toy_lmag_in"], [LaserArt.R_BOLT, "toy_lbolt"]],
	# the cap gun (CapArt's moments: R_OPEN, R_OFF, R_ON, R_SHUT): the latch pushed and the cylinder swung out, the burnt ring
	# flicked off, the next one pressed onto the star, the snap that shuts the cylinder
	"smg": [[0.04, "toy_cyl_open"], [0.28, "toy_ring_off"], [0.66, "toy_ring_on"], [0.86, "toy_cyl_shut"]],
	"rocket": [[0.30, "toy_rocket_in"], [0.74, "toy_hammer"]],   # (BottleArt.RL: the next rocket pushed into the bottle; the hammer cocked, BottleArt.COCK)
	"pistol": [[0.1, "toy_click"], [0.7, "toy_mag_in"]], "gl": [[0.17, "toy_mag_out"], [0.57, "toy_mag_in"], [0.65, "toy_ball_pop", "empty"], [0.71, "toy_draw"]], "lmg": [[0.05, "toy_click"], [0.4, "toy_stretch"], [0.9, "toy_click"]],
	# the toy flamethrower (TorchArt's moments): the lid pushed shut, each latch flipped, the can lifted out, the next one home
	# on the valve, each strap pressed shut, the lid flicked open, the wheel struck, the pilot lit
	"flame": [[0.095, "toy_zippo_close"], [0.14, "toy_latch"], [0.19, "toy_latch"], [0.33, "toy_can_out"], [0.67, "toy_can_in"], [0.75, "toy_latch"], [0.80, "toy_latch"],
		[0.845, "toy_zippo_open"], [0.89, "toy_zippo_strike"], [0.92, "toy_torch_light"]],
}
## the sounds of a toy made ready again after its shot (while it has more), by the seconds since the shot: the slingshot's
## next ball popping up into its pouch (heard too if a reload has begun meanwhile: that goes on), and the pouch drawn back
## (not then: your hand is at the tube) (SlingArt.CYCLE)
const SHOT_SND := {"gl": [[0.30, "toy_ball_pop", "reloading too"], [0.52, "toy_draw"]]}

static func _part(g: Node3D, name: String) -> Node3D:
	return g.get_node_or_null(name)

## how the toy looks right now: f is how far a reload has got (-1: not reloading), mag the rounds in it of max, since the seconds since the last shot.
## The toys modelled in full say what they show (SlingArt.pose, BottleArt.pose, TorchArt.pose, CapArt.pose, NerfArt.pose,
## LaserArt.pose); the others nothing
static func pose(g: Node3D, id: String, f: float, mag: float, max_mag: float, since: float) -> Dictionary:
	var sm := func(a: float, b: float) -> float: return clampf((f - a) / (b - a), 0.0, 1.0)   # 0 before a, 1 after b
	match id:
		"gl": return SlingArt.pose(g, f, mag, max_mag, since)   # the slingshot: its pouch, your left hand, the bands, the tube of balls
		"rocket": return BottleArt.pose(g, f, mag, max_mag, since)   # the bottle launcher: the hammer, the flint wheel, the fuse, the rocket, your left hand
		"flame": return TorchArt.pose(g, f, mag, max_mag, since)   # the toy flamethrower: the lighter, the straps, the can, the trigger, the fire, your left hand
		"smg": return CapArt.pose(g, f, mag, max_mag, since)   # the cap gun: the hammer, the cylinder and its crane, the rings of caps, the fire, your hands
		"rifle": return NerfArt.pose(g, f, mag, max_mag, since)   # the foam-dart blaster: the trigger, the darts in the magazine, the magazines, the charging handle, your hands
		"sniper": return LaserArt.pose(g, f, mag, max_mag, since)   # the laser pointer rifle: the trigger, the magazines, the bolt catch, the lights, the burst, the case, your hands
		"shotgun":   # the stopper comes off, a bottle tips water in (the level in the tank really rises), three strokes of the pump
			var cap := _part(g, "cap"); var water := _part(g, "water"); var bottle := _part(g, "bottle"); var pump := _part(g, "pump"); var level := mag / max_mag
			if f < 0.0: cap.position = Vector3.ZERO; cap.rotation = Vector3.ZERO; bottle.visible = false; pump.position.z = 0.05 * maxf(0.0, sin(clampf((since - 0.25) / 0.3, 0.0, 1.0) * PI))
			else:
				var off: float = sm.call(0.02, 0.12) - sm.call(0.58, 0.66); cap.position = Vector3(-0.05 * off, 0.03 * off, 0); cap.rotation.z = 1.4 * off
				bottle.visible = f > 0.12 and f < 0.6; bottle.rotation.z = -2.2 * (sm.call(0.12, 0.2) - sm.call(0.52, 0.6))
				level = lerpf(level, 1.0, sm.call(0.18, 0.56))
				pump.position.z = 0.06 * absf(sin(sm.call(0.68, 0.98) * PI * 3.0))
			water.scale = Vector3(1, 1, maxf(level, 0.02)); water.position.z = 0.1 * (1.0 - level)   # it empties from the front
	return {}
