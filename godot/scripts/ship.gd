class_name Ship
extends RefCounted
## Stage 4: inside a spaceship, one ship played in three parts (Store.SHIP), the same ship whichever part is played (1.37.0, the
## owner's). From the airlock a corridor bent like a ㄱ turned over to the right (┌) runs straight north up its west leg, then right
## along its east leg to the control room's door at its end: 4-1, the corridor's robots, no crates, barricades along its walls and
## behind most of them a spider mine buried where the barricade hides it; cleared, that door slides open and the queen bee comes out
## to it (Cut). Behind the door the control room (운전실), two storeys high: a window onto space across its far end, consoles facing
## it, a gallery at 7 m round that end and along its sides, a stair up each side from by the door. 4-2 starts at that door: the queen
## bee and her escort, the door locking behind you; she down, the door in the control room's left wall, under its left stair (1.57.0,
## the owner's: until then by the door you came in at), slides open onto a short passage north to the main hall's door (Cut). 4-3 starts in that passage, the control room open behind
## you: the main hall (메인홀), an upside-down stepped pyramid sunk in its floor and open from the start, a pyramid roof over it, the
## boss drone. Only the part's robots are on board, and only its own door lets you in.
## The control room is the browser game's bridge (src/04f_ship.js), its stairs and gallery as the owner turned them in 1.31.0, the
## whole of it turned round to face its door; the main hall the browser game's 5.16 hall (the owner's, 1.28.0), turned to its door;
## the airlock and the ┌ corridor 4-1's of 1.27.0 (until 1.37.0 a ship of its own: 4-2 and 4-3 were played on the browser game's ship,
## its long straight corridor between the bridge and the hall)

const ROOMS := [   # x0, z0, x1, z1, ceiling height, kind
	[58.0, -85.5, 89.0, -44.5, 16.0, "bridge"], [-37.0, -70.0, 58.0, -60.0, 6.0, "corr"], [20.0, -193.5, 113.0, -99.5, 20.0, "hall"],   # (the hall's: the top of its walls, where its roof starts)
	[-46.5, -70.0, -37.0, 25.0, 6.0, "corr"], [69.5, -99.5, 73.5, -85.5, 6.0, "pass"], [-44.0, 25.0, -39.5, 29.5, 4.5, "lock"]]
## the corridor's two legs among ROOMS: the west (north from the airlock, 9.5 m wide, 95 m long) and the east (10 m wide, 95 m long
## from the turn to the control room's door); the passage from the control room's left door north to the hall's (4 m wide, 14 m
## long; 1.57.0: from under the left stair, until then 5 m wide by the door you came in at, x 58.5 to 63.5)
const LEG_W := 3
const LEG_E := 1
const PASS := 4
const START := {"x": -41.75, "z": 22.6, "yaw": 0.0}
## where each part starts: 4-1 in the airlock; 4-2 in the corridor a few steps from the control room's door, 4-3 in the passage a few
## steps from the hall's, facing it
const STARTS := {"corr": START, "bridge": {"x": 50.0, "z": -65.0, "yaw": -PI / 2}, "hall": {"x": 71.5, "z": -91.5, "yaw": 0.0}}
const DOOR_Z := 25.0
## the main hall (the browser game's 5.16, again since 1.28.0: the owner's wish), 93 x 94 m, its door in the middle of its south wall
## (a little west of it): sunk in the middle of its floor and open from the start, an upside-down stepped pyramid, four flights of
## eight 37.5 cm steps down all four sides with a landing after each of the first three, to a floor 12 m below with the reactor
## standing in it; square pillars on the corners of the first and the third landing; over the hall a pyramid roof from the top of
## its 20 m walls to a point 46 m up, so from the side it is a diamond: a pyramid on top, a pyramid upside down below
const HALL_C := Vector2(66.5, -146.5)   # its middle (x, z)
const PYR_OX := 38.0                    # the rim's half-size
const PYR_OZ := 38.5
const PYR_PER := 8                      # steps a flight
const PYR_LAND := [4.0, 3.0, 3.5]       # the three landings' depth
const PYR_RISE := 0.375
const PYR_RUN := 0.55
const PYR_BOTTOM := -12.0
const ROOF_WALL := 20.0
const ROOF_APEX := 46.0
const REACTOR := {"x": 66.5, "z": -146.5, "r": 1.7, "base": -11.65, "dais": 3.5}   # standing on its low dais at the bottom of the pit
const CORE_FOOT := [2.1, 0.9]   # the housing at the device's foot, on its dais: its half-width and height
## the control room: its floor, the door's wall (x0, the west) and the windows' (x1, the east); its gallery at gy round the window end
## (out to winX) and along the north and south walls (in from stairHi); the two stairs up those walls from stairLo by the door to
## stairHi: you climb the way you came in (the owner's, 1.31.0; the browser game's gallery ran round the door's end, over it, its
## stairs rising back towards it)
const BRIDGE := {"gy": 7.0, "x0": 58.0, "x1": 89.0, "z0": -85.5, "z1": -44.5, "stairLo": 64.0, "stairHi": 73.6, "winX": 84.0, "steps": 16}
## the way under the left (north) stair to its left door (the owner's, 1.57.0): its top seven steps (the 10th to the 16th) stand on a
## flat roof 3.8 m over the floor instead of on the floor, from x0 to the stair's top, its whole depth; the door at its back (4 m
## wide, on the floor plan's half-metre grid as the passage behind it) is 3.5 m high, the wall over it up to the passage's ceiling
const UNDER := {"x0": 69.4, "x1": 73.6, "top": 3.8, "k": 10}
const LEFT_SIGN_Y := 8.6   # (its middle: over the stair's top, clear of your head on it)
## the doors that open, sliding: the control room's at the corridor's end, the hall's at the passage's end, and the control room's
## left door onto that passage (it opens as 4-2 ends). ax: the axis its wall stands across ("x": a wall at x, the door's width along z;
## "z": a wall at z); x, z: its middle; inward: which way along that axis is in. Each stands 0.3 m out from its room, under the
## lintel over the opening
const DOORS := [{"ax": "x", "x": 57.7, "z": -65.0, "z0": -70.0, "z1": -60.0, "h": 6.0, "name": "운전실", "inward": 1.0, "room": "bridge", "who": "gdrone", "title": "여왕벌드론", "tone": "bee", "part": "bridge"},
	{"ax": "z", "x": 71.5, "z": -99.2, "x0": 69.5, "x1": 73.5, "h": 6.0, "name": "메인홀", "inward": -1.0, "room": "hall", "who": "mite", "title": "응애", "tone": "boss", "part": "hall"},
	{"ax": "z", "x": 71.5, "z": -85.8, "x0": 69.5, "x1": 73.5, "h": 3.5, "name": "메인홀", "inward": -1.0, "room": "pass", "who": "", "title": "", "tone": "", "part": "", "left": true}]
const KEY := Vector3(71, 1.6, -65)   # the main hall's key, stuck upright in the commander's console in the control room
const BEE_AT := Vector3(74.0, 9.5, -65.0)    # 4-2's queen bee, high over the commander's platform, facing the door
const BOSS_AT := Vector3(66.5, -12.0, -136.0)  # 4-3's 응애 (1.39.0): its giant robot at the bottom of the pit, on the door's side of the gravity device, facing the door
## the supply crates (none in 4-1): the corridor's (4-2 and 4-3), the control room's on its floor (4-2: and four on its stairs, three
## up on its gallery), the hall's on its walkway (4-3)
const CORR_CRATES := 13
const BRIDGE_CRATES := 4
const HALL_CRATES := 7
## the hall's eight patrols' beats (x0, z0, x1, z1, the floor): three round the walkway, three on the first landing (3 m down) and
## two on the second (6 m), one either side of the pit (1.39.0: the one at the bottom moved up, out of the giant robot's way)
const HALL_BEATS := [[27.0, -115.5, 27.0, -177.5, 0.0], [106.0, -115.5, 106.0, -177.5, 0.0], [40.5, -186.5, 92.5, -186.5, 0.0], [34.625, -122.5, 34.625, -170.5, -3.0],
	[98.375, -122.5, 98.375, -170.5, -3.0], [44.5, -178.875, 84.5, -178.875, -3.0], [50.5, -122.025, 78.5, -122.025, -6.0], [54.5, -170.975, 78.5, -170.975, -6.0]]
## the floor's hatches: x, z and the floor they are in (four round the walkway, four round the gravity device at the bottom of the
## pit). Shut; one opens for 응애 to get away through, if you let it go (1.39.0)
const HATCHES := [[24.25, -146.5, 0.0], [108.75, -146.5, 0.0], [66.5, -189.25, 0.0], [90.5, -103.75, 0.0], [60.0, -140.0, -12.0], [60.0, -153.0, -12.0], [73.0, -140.0, -12.0], [73.0, -153.0, -12.0]]
## the giant robot's ground (1.39.0): the bottom of the pit and the steps round it, out to this far from the hall's middle (on either
## axis); the buried mines are laid outside it
const MITE_YARD := 19.5
## the corridor's barricades (3 m long, 0.7 m thick, 1.15 m high, a yellow top), 1.7 m off alternate walls every 12 m: [x, z, runs along x]
const BARS_41 := [[-44.8, 12.0, false], [-38.7, 0.0, false], [-44.8, -12.0, false], [-38.7, -24.0, false], [-44.8, -36.0, false], [-38.7, -48.0, false],
	[-28.0, -61.7, true], [-16.0, -68.3, true], [-4.0, -61.7, true], [8.0, -68.3, true], [20.0, -61.7, true], [32.0, -68.3, true], [44.0, -61.7, true]]
const BAR_HALF := [1.5, 0.35]   # half its length, half its thickness
const OPEN_41 := 34.0   # 4-1's last stretch before the control room's door: from here along the east leg (its open mines: _populate_41)
const BEE_41 := Vector3(70.0, 3.6, -65.0)   # where the queen bee hangs in the control room behind its door as 4-1 ends, until it opens
const MAP := {"cx": 33.0, "cz": -82.0, "h": 114.0}   # the tactical map's frame round the whole ship, the same for all three parts (TacMap)
static var played := "corr"   # the part being played (set as the ship is built)

var part := "corr"         # which of the three parts is played (Store.SHIP): set before build
var steps: Array = []     # {k, ax, az, y, w, land}
var air_door: Node3D      # the airlock's inner door: it rolls up as the stage starts and shuts behind you
var door_open := 0.0
var closing := false
var on_cut: Callable = Callable()   # the look inside a sealed door (main's cutscene); without it you are simply put inside
var pyr_bx := 0.0; var pyr_bz := 0.0
var doors: Array = []
var hatches: Array = []
## the hall's gravity device (the reactor at the bottom of its pit, 1.39.0): whole, gravity as everywhere; wrecked by 응애's robot as
## it blows up, the hall floats (zero_g) until the emergency gravity comes on as the fight ends (grav coming back up to 1)
var gravity_broken := false
var zero_g := false
var grav := 1.0
var grav_t := 0.0
var strobe_mat: StandardMaterial3D   # the red lights round the walls once it is wrecked
var strobes: Array = []
var roof_mat: ShaderMaterial
var core_col: Phys.Box = null   # the gravity device's column, as Phys has it
var smoke_t := 0.0
var key := false           # the main hall's key, taken off the console as the gold bee falls (4-2)
var key_obj: Node3D
var key_hint_t := 0.0
var pit_open := false      # the main hall's pit open in its floor from the start (Phys.PIT), whichever part is played
var player: Player
var game = null
var enemies = null
var world: World
var fx: Fx = null
var core_mat: StandardMaterial3D
var ring: Node3D            # the rings of light turning over the reactor: the big one slowly one way, the small one the other
var ring2: Node3D
var screens_mat: StandardMaterial3D   # the bridge's screens, flickering
var key_glow: MeshInstance3D

static func room_at(x: float, z: float) -> Array:   # the room a point is in (the airlock does not count: you never get in there)
	for R: Array in ROOMS:
		if R[5] != "lock" and x >= R[0] and x <= R[2] and z >= R[1] and z <= R[3]: return R
	return []
static func ceil_at(x: float, z: float) -> float:   # (under the hall's roof: a metre short of it)
	for R: Array in ROOMS:
		if R[5] != "lock" and x >= R[0] and x <= R[2] and z >= R[1] and z <= R[3]: return hall_roof(x, z) - 1.0 if R[5] == "hall" else float(R[4])
	return 30.0
## the underside of the hall's roof over a point
static func hall_roof(x: float, z: float) -> float:
	var R: Array = ROOMS[2]; var u := minf(1.0, maxf(absf(x - HALL_C.x) / ((R[2] - R[0]) / 2.0), absf(z - HALL_C.y) / ((R[3] - R[1]) / 2.0)))
	return ROOF_WALL + (ROOF_APEX - ROOF_WALL) * (1.0 - u)
static var _pyr: Array = []
## the pyramid's steps from the rim down, each a ring: its outer half-sizes, its top, its width, and which landing it is (0: none)
static func pyr_steps() -> Array:
	if _pyr.is_empty():
		var ax := PYR_OX; var az := PYR_OZ
		for k in range(1, 4 * PYR_PER):
			var L: float = 0.0 if k % PYR_PER != 0 else PYR_LAND[k / PYR_PER - 1]; var sw := PYR_RUN + L
			_pyr.push_back({"k": k, "ax": ax, "az": az, "y": -PYR_RISE * k, "w": sw, "land": k / PYR_PER if L > 0.0 else 0}); ax -= sw; az -= sw
	return _pyr
static var _floor_tab := PackedFloat32Array()
const FLOOR_RES := 0.05
## the hall's floor under a point, as its pit is built (the walkway, the steps and landings down, the floor at the bottom, the
## gravity device's dais on it and the housing at its foot): what a shock through the floor runs along (응애's stomps, 1.42.0).
## The steps' outlines keep PYR_OZ - PYR_OX further out along z than along x all the way down, so a step is told by
## max(|dx|, |dz| - that) alone
static func hall_floor(x: float, z: float) -> float:
	var dx := absf(x - HALL_C.x); var dz := absf(z - HALL_C.y)
	if dx < float(CORE_FOOT[0]) and dz < float(CORE_FOOT[0]): return float(REACTOR.base) + float(CORE_FOOT[1])   # (the housing round its column)
	if dx < float(REACTOR.dais) and dz < float(REACTOR.dais): return float(REACTOR.base)
	var m := maxf(dx, dz - (PYR_OZ - PYR_OX))
	if m >= PYR_OX: return 0.0
	if _floor_tab.is_empty():
		var st := pyr_steps(); var last: Dictionary = st[-1]; var inner: float = float(last.ax) - float(last.w)
		_floor_tab.resize(ceili(PYR_OX / FLOOR_RES) + 1)
		for j in _floor_tab.size():
			var mm := (j + 0.5) * FLOOR_RES; var n := 0
			for s: Dictionary in st:
				if float(s.ax) > mm: n += 1
			_floor_tab[j] = PYR_BOTTOM if mm < inner else -PYR_RISE * n
	return _floor_tab[mini(int(m / FLOOR_RES), _floor_tab.size() - 1)]
static var _pillars: Array = []
## the hall's eight pillars: x, z, half-width, foot, top, and whether it holds up the roof (the outer four, on the corners of the first
## landing) or ends in a lamp 32 m up (the inner four, on the corners of the third)
static func pillars() -> Array:
	if _pillars.is_empty():
		var st := pyr_steps()
		for q in [[st[PYR_PER - 1], 1.5, true], [st[3 * PYR_PER - 1], 1.25, false]]:
			var L: Dictionary = q[0]; var mx: float = L.ax - L.w / 2.0; var mz: float = L.az - L.w / 2.0; var half: float = q[1]
			for sx: float in [-1.0, 1.0]:
				for sz: float in [-1.0, 1.0]:
					var x := HALL_C.x + sx * mx; var z := HALL_C.y + sz * mz
					_pillars.push_back([x, z, half, float(L.y), hall_roof(x - sx * half, z - sz * half) + 0.3 if q[2] else float(L.y) + 32.0, q[2]])
	return _pillars
## where a drone that finds itself in no room heads for: the room of the part played (4-1's: the corridor's long east leg)
static func home_room() -> Array: return ROOMS[LEG_E] if played == "corr" else (ROOMS[0] if played == "bridge" else ROOMS[2])
## the spot behind barricade b where it hides a mine from the corridor: in the strip between it and its wall, at along metres
## from its middle
static func behind_bar(b: int, along: float) -> Vector2:
	var q: Array = BARS_41[b]; var R: Array = ROOMS[LEG_W] if not q[2] else ROOMS[LEG_E]
	if q[2]:   # the east leg: the strip on the wall's side, across z
		var wz: float = R[1] if q[1] < (R[1] + R[3]) / 2.0 else R[3]; var fz: float = q[1] - BAR_HALF[1] if wz < q[1] else q[1] + BAR_HALF[1]
		return Vector2(q[0] + along, (wz + fz) / 2.0)
	var wx: float = R[0] if q[0] < (R[0] + R[2]) / 2.0 else R[2]; var fx_: float = q[0] - BAR_HALF[1] if wx < q[0] else q[0] + BAR_HALF[1]
	return Vector2((wx + fx_) / 2.0, q[1] + along)
static func in_pit(x: float, z: float, m := 0.0) -> bool:
	return absf(x - REACTOR.x) < PYR_OX + m and absf(z - REACTOR.z) < PYR_OZ + m

# ---- the browser game's canvases for the ship (drawn once, then kept) ----
static var _tx := {}
static func _c(r: int, g: int, b: int, a := 1.0) -> Color: return Color(r / 255.0, g / 255.0, b / 255.0, a)
static func _grid(img: Image, n: int, col: Color, lw: float, both := true) -> void:   # canvas strokes at k * size / n, k = 0..n
	var w := float(img.get_width()); var h := float(img.get_height())
	for k in n + 1:
		Gfx.frect(img, k * w / n - lw / 2, 0, lw, h, col)
		if both: Gfx.frect(img, 0, k * h / n - lw / 2, w, lw, col)
## the corridor's floor plates: speckled steel in a four-by-four grid, a rivet at each corner, darker wear (6 m a picture)
static func plate_tex() -> ImageTexture:
	if not _tx.has("plate"):
		var w := 512; var img := Image.create(w, w, false, Image.FORMAT_RGBA8); img.fill(Color("2b3039"))
		Gfx.speckle(img, 5000, [Color("30353f"), Color("262a32"), Color("343a45")], 1.6); _grid(img, 4, _c(12, 14, 18, 0.9), 3)
		var c4 := w / 4.0
		for i in 4:
			for j in 4:
				for d: Vector2 in [Vector2(10, 10), Vector2(c4 - 10, 10), Vector2(10, c4 - 10), Vector2(c4 - 10, c4 - 10)]: Gfx.fellipse(img, i * c4 + d.x, j * c4 + d.y, 2.5, 2.5, 0.0, _c(160, 170, 190, 0.35))
		for i in 10: Gfx.fellipse(img, randf() * w, randf() * w, randf_range(15, 60), randf_range(6, 25), randf_range(0, 3), _c(8, 10, 14, randf_range(0.1, 0.25)))
		_tx.plate = Gfx.tex(img)
	return _tx.plate
## the hall's floor: darker plates, two by two, two of them outlined in faint cyan
static func hall_tex() -> ImageTexture:
	if not _tx.has("hall"):
		var w := 512; var img := Image.create(w, w, false, Image.FORMAT_RGBA8); img.fill(Color("1f242d"))
		Gfx.speckle(img, 4000, [Color("232832"), Color("1b1f27"), Color("272d38")], 1.6); _grid(img, 2, _c(8, 10, 14, 0.95), 4)
		Gfx.srect(img, 26, 26, w / 2.0 - 52, w / 2.0 - 52, _c(90, 200, 255, 0.35), 2); Gfx.srect(img, w / 2.0 + 26, w / 2.0 + 26, w / 2.0 - 52, w / 2.0 - 52, _c(90, 200, 255, 0.35), 2)
		_tx.hall = Gfx.tex(img)
	return _tx.hall
## the walls: upright panels in two shades, a dark seam half-way up, a yellow line near the foot (3 m a picture)
static func panel_tex() -> ImageTexture:
	if not _tx.has("panel"):
		var w := 256; var img := Image.create(w, w, false, Image.FORMAT_RGBA8); img.fill(Color("3a404d"))
		for x in range(0, w, 64): Gfx.frect(img, x + 2, 2, 60, w - 4, Color("353a46") if (x / 64) % 2 else Color("3f4653"))
		Gfx.frect(img, 0, w / 2.0 - 2, w, 4, _c(10, 12, 16, 0.8)); Gfx.frect(img, 0, w - 10, w, 6, _c(200, 170, 60, 0.5))
		Gfx.speckle(img, 1200, [Color(0, 0, 0, 0.25), Color(1, 1, 1, 0.05)], 1.5)
		_tx.panel = Gfx.tex(img)
	return _tx.panel
## the passage's floor and the bridge's stairs: a steel grating
static func grate_tex() -> ImageTexture:
	if not _tx.has("grate"):
		var w := 128; var img := Image.create(w, w, false, Image.FORMAT_RGBA8); img.fill(Color("1c2027"))
		for i in range(0, w, 8): Gfx.frect(img, i, 0, 3, w, Color("4a5260")); Gfx.frect(img, 0, i, w, 3, Color("4a5260"))
		_tx.grate = Gfx.tex(img)
	return _tx.grate
## the bridge's carpet: dark blue, a faint line across
static func carpet_tex() -> ImageTexture:
	if not _tx.has("carpet"):
		var w := 256; var img := Image.create(w, w, false, Image.FORMAT_RGBA8); img.fill(Color("1a2233"))
		Gfx.speckle(img, 3000, [Color("1d2639"), Color("161d2b"), Color("202a3f")], 1.4); Gfx.frect(img, 0, w / 2.0 - 1, w, 2, _c(120, 170, 255, 0.18))
		_tx.carpet = Gfx.tex(img)
	return _tx.carpet
## the ceilings: dark tiles, two by two (4 m a picture)
static func ceil_tex() -> ImageTexture:
	if not _tx.has("ceil"):
		var w := 256; var img := Image.create(w, w, false, Image.FORMAT_RGBA8); img.fill(Color("22262e"))
		_grid(img, 2, Color("15181d"), 4); Gfx.speckle(img, 800, [Color(1, 1, 1, 0.04), Color(0, 0, 0, 0.2)], 1.5)
		_tx.ceil = Gfx.tex(img)
	return _tx.ceil
## the pit's steps: plates in four columns, faint ribs across
static func step_tex() -> ImageTexture:
	if not _tx.has("step"):
		var w := 256; var img := Image.create(w, w, false, Image.FORMAT_RGBA8); img.fill(Color("262b34"))
		Gfx.speckle(img, 2600, [Color("2a3039"), Color("21252d"), Color("2e343f")], 1.4); _grid(img, 4, _c(8, 10, 14, 0.9), 3, false)
		for y in range(6, w, 14): Gfx.frect(img, 0, y, w, 2, _c(150, 175, 210, 0.10))
		_tx.step = Gfx.tex(img)
	return _tx.step
## the hall's pyramid roof (1.39.0, the owner's: until then dark panels): clear glass in a lattice of dark steel diamonds, space beyond
## it: stars, a soft violet and blue haze, and three planets (a big banded violet one, a teal moon, a pink one with rings), as the
## owner's picture of 응애's saucer has them. What lies beyond is worked out from where you look (it does not move as you walk: it is
## far), drawn after the fog as the sky is (Gfx.backdrop's place), the glass's own sheen over it, brighter where you see it at a slant
const ROOF_SHADER := """
shader_type spatial;
render_mode blend_mix, unshaded, fog_disabled, cull_disabled, depth_draw_always, shadows_disabled;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float pitch = 1.4;           // the lattice: diamonds 5/pitch metres along each diagonal (the faces' UV in 5 m)
uniform float bar = 0.045;           // its bars' width, in the lattice's own measure
uniform vec3 frame = vec3(0.03, 0.035, 0.045);
uniform float dark = 0.0;            // 1: the gravity device wrecked, the red lights' tint on the glass
varying vec3 wpos;
%s
float h13(vec3 p) { p = fract(p * 0.1031); p += dot(p, p.zyx + 31.32); return fract((p.x + p.y) * p.z); }
vec2 cube_uv(vec3 d, out float face) {
	vec3 a = abs(d);
	if (a.x >= a.y && a.x >= a.z) { face = d.x > 0.0 ? 0.0 : 1.0; return d.yz / a.x; }
	if (a.y >= a.z) { face = d.y > 0.0 ? 2.0 : 3.0; return d.xz / a.y; }
	face = d.z > 0.0 ? 4.0 : 5.0; return d.xy / a.z;
}
vec3 stars(vec3 d, float n, float dens, float seed, float gain) {
	float face; vec2 uv = cube_uv(d, face); vec2 p = (uv * 0.5 + 0.5) * n; vec2 id = floor(p); vec2 f = p - id;
	float h = h13(vec3(id, face * 7.0 + seed));
	if (h < 1.0 - dens) return vec3(0.0);
	vec2 at = vec2(h13(vec3(id, face * 7.0 + seed + 1.7)), h13(vec3(id, face * 7.0 + seed + 4.3))) * 0.7 + 0.15;
	float px = length(fwidth(p)) * 0.8; float size = mix(0.05, 0.12, h13(vec3(id, seed + 2.9))); float rr = max(size, px);
	float k = (1.0 - smoothstep(rr * 0.2, rr, length(f - at))) * (size * size) / (rr * rr);
	float hue = h13(vec3(id, seed + 6.1));
	vec3 col = hue < 0.22 ? vec3(1.0, 0.8, 0.66) : (hue < 0.62 ? vec3(0.88, 0.92, 1.0) : vec3(0.72, 0.82, 1.0));
	return col * k * gain * (0.7 + 4.0 * pow(h13(vec3(id, seed + 3.3)), 5.0));
}
global uniform float yard_plain;
vec4 tri(vec3 p, vec3 n) {
	if (yard_plain > 0.5) {   // (낮음: read once, on the plane the surface faces most: World.gfx_apply, 1.105.0)
		vec3 a = abs(n); vec2 q = a.y >= max(a.x, a.z) ? p.zx + 0.37 : (a.x > a.z ? p.yz : p.xy + 0.71); return texture(noise_tex, q);
	}
	vec3 w = pow(abs(n), vec3(4.0)); w /= (w.x + w.y + w.z + 1e-5);
	return texture(noise_tex, p.yz) * w.x + texture(noise_tex, p.zx + 0.37) * w.y + texture(noise_tex, p.xy + 0.71) * w.z;
}
// a planet seen in direction c, r radians across its half: lit from l, banded across its axis, a soft halo on its lit side;
// rings (inner and outer radius, in its radii) round it in the plane across rn, if ring_o > 0. rgb its colour, a how much of it
vec4 planet(vec3 d, vec3 c, float r, vec3 l, vec3 c1, vec3 c2, float bands, vec3 axis, float ring_i, float ring_o, vec3 rn, vec3 rc) {
	vec3 tx = normalize(cross(vec3(0.0, 1.0, 0.0), c)); vec3 ty = cross(c, tx);
	float sr = sin(r); vec2 q = vec2(dot(d, tx), dot(d, ty)) / sr; float dd = dot(d, c); float qq = dot(q, q);
	vec4 o = vec4(0.0);
	if (dd > 0.0 && qq < 1.0) {
		vec3 n = normalize(tx * q.x + ty * q.y - c * sqrt(1.0 - qq));
		float lat = dot(n, axis); float w = sin(lat * bands + sin(lat * 7.0 + q.x * 2.0) * 0.6) * 0.5 + 0.5;
		vec3 base = mix(c1, c2, w); float lit = smoothstep(-0.15, 0.6, dot(n, l));
		float limb = pow(1.0 - qq, 0.25);
		o = vec4(base * (0.08 + 0.92 * lit) * (0.55 + 0.45 * limb), 1.0);
	} else if (dd > 0.0) {
		float halo = exp(-(sqrt(qq) - 1.0) * 9.0) * smoothstep(-0.3, 0.5, dot(normalize(d - c * dd), l));
		o = vec4((c1 + c2) * 0.5 * halo * 0.5, 0.0);
	}
	if (ring_o > 0.0 && dd > 0.0) {
		float dn = dot(d, rn);
		if (abs(dn) > 1e-4) {
			float t = dot(c, rn) / dn; vec3 hp = d * t - c; float rad = length(hp) / sr;
			if (rad > ring_i && rad < ring_o && (qq > 1.0 || t < 1.0)) {
				float band = sin(rad * 22.0) * 0.5 + 0.5; float a = 0.75 * smoothstep(ring_i, ring_i + 0.08, rad) * (1.0 - smoothstep(ring_o - 0.12, ring_o, rad));
				vec3 rcol = rc * (0.6 + 0.4 * band) * (0.35 + 0.65 * smoothstep(-0.2, 0.6, dot(normalize(hp), l)));
				o.rgb = mix(o.rgb, rcol, a); o.a = max(o.a, a);
			}
		}
	}
	return o;
}
void vertex() { wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec3 d = normalize(wpos - (INV_VIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz);
	vec3 c = vec3(0.004, 0.005, 0.012) + vec3(0.006, 0.004, 0.012) * max(d.y, 0.0);
	vec4 nz = tri(d * 1.2, d); vec4 nz2 = tri(d * 3.1 + 0.5, d);
	float neb = smoothstep(0.42, 0.95, nz.b) * (0.55 + 0.45 * nz2.r);
	c += mix(vec3(0.16, 0.06, 0.26), vec3(0.05, 0.11, 0.3), nz.g) * neb * 0.32;
	c += vec3(0.1, 0.07, 0.16) * exp(-pow(dot(d, normalize(vec3(0.3, 0.25, 0.92))) / 0.22, 2.0)) * (0.5 + 0.5 * nz2.b) * 0.55;
	c += stars(d, 240.0, 0.12, 0.0, 1.0) + stars(d, 560.0, 0.13, 11.0, 0.55) + stars(d, 90.0, 0.05, 23.0, 1.6);
	vec3 sun = normalize(vec3(-0.75, 0.35, 0.55));
	vec4 p1 = planet(d, normalize(vec3(0.42, 0.62, -0.66)), 0.19, sun, vec3(0.42, 0.26, 0.62), vec3(0.78, 0.62, 0.86), 13.0, normalize(vec3(0.25, 1.0, 0.1)), 0.0, 0.0, vec3(0.0, 1.0, 0.0), vec3(0.0));
	vec4 p2 = planet(d, normalize(vec3(-0.58, 0.7, 0.18)), 0.05, sun, vec3(0.22, 0.6, 0.62), vec3(0.5, 0.84, 0.8), 6.0, vec3(0.0, 1.0, 0.0), 0.0, 0.0, vec3(0.0, 1.0, 0.0), vec3(0.0));
	vec4 p3 = planet(d, normalize(vec3(-0.22, 0.86, -0.46)), 0.07, sun, vec3(0.86, 0.5, 0.62), vec3(1.0, 0.78, 0.7), 9.0, normalize(vec3(-0.3, 1.0, 0.2)), 1.45, 2.4, normalize(vec3(-0.35, 1.0, 0.45)), vec3(0.95, 0.85, 0.75));
	c = c * (1.0 - p1.a) + p1.rgb; c = c * (1.0 - p2.a) + p2.rgb; c = c * (1.0 - p3.a) + p3.rgb;
	// the glass: a little of the hall's blue at a slant, faint streaks, the red of the warning lights once the gravity device is wrecked
	float nv = abs(dot(NORMAL, VIEW)); float fr = pow(1.0 - nv, 5.0);
	c += vec3(0.05, 0.09, 0.16) * (0.25 + fr * 2.5) + vec3(0.2, 0.01, 0.0) * dark * (0.3 + 0.7 * fr);
	c += vec3(smoothstep(0.93, 1.0, sin((wpos.x - wpos.z) * 0.21 + wpos.y * 0.33) * 0.5 + 0.5) * 0.06);
	vec2 g = vec2(UV.x + UV.y, UV.x - UV.y) * pitch; vec2 e = abs(g - round(g)); vec2 fw = fwidth(g) * 1.5;
	float l = max(1.0 - smoothstep(bar, bar + fw.x, e.x), 1.0 - smoothstep(bar, bar + fw.y, e.y));
	c = mix(c, frame, l);
	ALBEDO = albedo_of(c); ALPHA = 1.0;
}
"""
static var _roof_sh: Shader = null
static func roof_shader() -> Shader:
	if _roof_sh == null: _roof_sh = Shader.new(); _roof_sh.code = ROOF_SHADER % Gfx.ALBEDO_GLSL
	return _roof_sh
## space through the windows: stars, a planet rising from below at planet_x across, the frames between the panes
static func space_tex(planet_x: float) -> ImageTexture:
	var key_ := "space%.2f" % planet_x
	if not _tx.has(key_):
		var w := 1024; var h := 256; var img := Image.create(w, h, false, Image.FORMAT_RGBA8); img.fill(Color("02040a"))
		for i in 700: Gfx.frect(img, randf() * w, randf() * h, randf_range(1, 2.4), randf_range(1, 2.4), _c(220, 230, 255, randf_range(0.25, 1)))
		# the planet: a canvas radial gradient from 20 to h * 1.15 round (w * planet_x, h * 1.25), worked out a quarter size and enlarged
		var stops := [[0.0, Color("9fd0ff")], [0.55, Color("3a6aa8")], [0.9, Color("0e1c38")], [1.0, Color(0, 0, 0, 0)]]
		var g := Image.create(w / 4, h / 4, false, Image.FORMAT_RGBA8); var gc := Vector2(w * planet_x, h * 1.25); var r1 := h * 1.15
		for y in h / 4:
			for x in w / 4:
				var t := clampf((Vector2(x * 4 + 2, y * 4 + 2).distance_to(gc) - 20.0) / (r1 - 20.0), 0.0, 1.0); var c: Color = stops[3][1]
				for k in 3:
					if t <= stops[k + 1][0]: c = (stops[k][1] as Color).lerp(stops[k + 1][1], (t - stops[k][0]) / (stops[k + 1][0] - stops[k][0])); break
				g.set_pixel(x, y, c)
		g.resize(w, h, Image.INTERPOLATE_BILINEAR); img.blend_rect(g, Rect2i(0, 0, w, h), Vector2i.ZERO)
		for k in 6: Gfx.frect(img, k * w / 5.0 - 5, 0, 10, h, _c(30, 36, 48))   # the frame between the panes
		_tx[key_] = Gfx.tex(img)
	return _tx[key_]
## a sign after the drawing: a worn dark plate in a thick frame, the name in heavy old-style letters, a block arrow at the end it
## points to (left, right, up for straight on, or down: under it, 1.57.0). Bridge orange, hall green
static func sign_tex(text: String, dir: String, col: Color) -> ImageTexture:
	var key_ := "sign" + text + dir
	if not _tx.has(key_):
		var w := 1024; var h := 320; var img := Image.create(w, h, false, Image.FORMAT_RGBA8); img.fill(Color("0e1219"))
		for i in 1400: Gfx.frect(img, randf() * w, randf() * h, 1 + randf() * 3, 1 + randf() * 3, Color(1, 1, 1, randf() * 0.035))
		Gfx.srect(img, 16, 16, w - 32, h - 32, col, 16)
		var aw := 280.0; var left := dir == "left"; var ax := 48.0 if left else w - 48.0 - aw; var cy := h / 2.0
		if dir == "up":   # a tall arrow: head on top, shaft below
			var cx := ax + aw / 2; var top := 46.0; var bot := h - 46.0; var hw := 118.0; var sw := 46.0; var neck := top + 120
			Gfx.ftri(img, Vector2(cx, top), Vector2(cx + hw, neck), Vector2(cx - hw, neck), col); Gfx.frect(img, cx - sw, neck, 2 * sw, bot - neck, col)
		elif dir == "down":   # the same turned over: shaft on top, head below
			var cx := ax + aw / 2; var top := 46.0; var bot := h - 46.0; var hw := 118.0; var sw := 46.0; var neck := bot - 120
			Gfx.ftri(img, Vector2(cx, bot), Vector2(cx - hw, neck), Vector2(cx + hw, neck), col); Gfx.frect(img, cx - sw, top, 2 * sw, neck - top, col)
		else:   # a long arrow: shaft, then a broad head; mirrored for the left
			var sg := -1.0 if left else 1.0; var x0 := ax + aw if left else ax; var tip := x0 + sg * aw; var neck := x0 + sg * aw * 0.5; var hh := 112.0; var sh := 44.0
			Gfx.frect(img, minf(x0, neck), cy - sh, absf(neck - x0), 2 * sh, col); Gfx.ftri(img, Vector2(neck, cy - hh), Vector2(tip, cy), Vector2(neck, cy + hh), col)
		var tx := (ax + aw + w - 48) / 2 + 10 if left else (48 + ax) / 2 - 10
		Gfx.text(img, text, load("res://fonts/yardsign_hahmlet_subset.woff2"), 176, tx, cy + 10, "center", "middle", col, 5, Color("0e1219"))
		_tx[key_] = Gfx.tex(img)
	return _tx[key_]
## the airlock's inner door, the one you start at (it rises in one piece): striped at its foot, its name in red. It kept this
## face when the other doors took the drawn one (the owner's wish: 1.6.1 put it back)
static func airlock_tex() -> ImageTexture:
	if not _tx.has("airlock"):
		var w := 256; var img := Image.create(w, w, false, Image.FORMAT_RGBA8); img.fill(Color("4a5162")); Gfx.frect(img, 16, 16, w - 32, w - 32, Color("3a4050"))
		for i in range(-w, w, 40): _band(img, i, w, 20, 30, Color("e8b040"))
		Gfx.text(img, "에어록", load("res://fonts/blackhansans_BlackHanSans-Regular.ttf"), 40, w / 2.0, w * 0.42, "center", "alphabetic", Color("ff3a2a"))
		Gfx.text(img, "AIRLOCK B-07", load("res://fonts/ibmplexmono_IBMPlexMono-SemiBold.ttf"), 18, w / 2.0, w * 0.58, "center", "alphabetic", Color("cfd6e2"))
		_tx.airlock = Gfx.tex(img)
	return _tx.airlock
static func _band(img: Image, i: float, h: float, bw: float, rise: float, col: Color) -> void:   # one slanted stripe at the foot
	var a := Vector2(i, h); var b := Vector2(i + bw, h); var c := Vector2(i + bw + rise, h - rise); var d := Vector2(i + rise, h - rise)
	Gfx.ftri(img, a, b, c, col); Gfx.ftri(img, a, c, d, col)
## the ship's other doors, drawn by the owner of this port: a dark panel in a black frame, a blue seam of light down the middle,
## and in the middle a black ring that the seam crosses in an S. The bridge's and the hall's two leaves part along that seam, S and
## all; the sealed doors along the corridor stay shut, with the same face
const RING_R := 0.215      # the ring's radius, as a share of the door's height
const RING_W := 0.055      # its line, as a share of the height
const SEAM_S := 0.28       # how far the seam swings out each way inside the ring, as a share of its radius
const SEAM_W := 0.022      # the seam's line, as a share of the height
## where the seam runs at height v (metres from the floor), measured across the door from its left edge
static func seam_u(v: float, w: float, h: float) -> float:
	var R := RING_R * h; var y := (h * 0.5 - v) / R   # -1 at the ring's top, 1 at its bottom
	if absf(y) >= 1.0: return w * 0.5
	return w * 0.5 - SEAM_S * R * sin(PI * y)
## the face for a door w by h metres: [colour, glow (the seam)], cached by size
static func door_face(w: float, h: float) -> Array:
	var key := "face%.2fx%.2f" % [w, h]
	if not _tx.has(key):
		var ph := 384; var pw := roundi(384.0 * w / h); var img := Image.create(pw, ph, false, Image.FORMAT_RGBA8); var glow := Image.create(pw, ph, false, Image.FORMAT_RGBA8)
		img.fill(Color("434a5a")); glow.fill(Color.BLACK)
		var k := ph / h; var fr := maxf(4.0, 0.035 * ph)   # pixels a metre; the frame's width
		img.fill_rect(Rect2i(0, 0, pw, roundi(fr)), Color("15181e")); img.fill_rect(Rect2i(0, ph - roundi(fr), pw, roundi(fr)), Color("15181e"))
		img.fill_rect(Rect2i(0, 0, roundi(fr), ph), Color("15181e")); img.fill_rect(Rect2i(pw - roundi(fr), 0, roundi(fr), ph), Color("15181e"))
		var R := RING_R * ph; var cx := pw * 0.5; var cy := ph * 0.5; var rw := RING_W * ph; var sw := SEAM_W * ph; var blue := Color("3f8cff")
		# the seam above and below the ring: a straight line of blue light
		for band: Array in [[fr, cy - R - rw * 0.5], [cy + R + rw * 0.5, ph - fr]]:
			var y0: int = roundi(band[0]); var y1: int = roundi(band[1])
			img.fill_rect(Rect2i(roundi(cx - sw * 0.5), y0, maxi(1, roundi(sw)), y1 - y0), blue); glow.fill_rect(Rect2i(roundi(cx - sw * 0.5), y0, maxi(1, roundi(sw)), y1 - y0), blue)
		# the ring, and the S across it (black), drawn pixel by pixel round the ring only, smoothed at the edges
		var ink := Color("0d0f13")
		for py in range(maxi(0, int(cy - R - rw)), mini(ph, int(cy + R + rw) + 1)):
			for px in range(maxi(0, int(cx - R - rw)), mini(pw, int(cx + R + rw) + 1)):
				var dx := px + 0.5 - cx; var dy := py + 0.5 - cy; var r := sqrt(dx * dx + dy * dy)
				var a := clampf(rw * 0.5 - absf(r - R) + 0.5, 0.0, 1.0)
				if r < R:
					var su := seam_u(h * 0.5 - dy / k, w, h) * k - cx   # the S at this height, in pixels from the middle
					a = maxf(a, clampf(sw * 0.75 - absf(dx - su) + 0.5, 0.0, 1.0))
				if a > 0.0: img.set_pixel(px, py, img.get_pixel(px, py).lerp(ink, a))
		_tx[key] = [Gfx.tex(img), Gfx.tex(glow)]
	return _tx[key]
## the door's material: the face, its seam glowing a little, both sides drawn (a leaf is a thin slab cut along the seam)
static func door_mat(w: float, h: float) -> StandardMaterial3D:
	var f := door_face(w, h); var m := Gfx.std(Color.WHITE, 0.5, 0.55, f[0])
	m.emission_enabled = true; m.emission_texture = f[1]; m.emission = Color.WHITE; m.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY; m.emission_energy_multiplier = 1.4
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m
## one leaf of a sliding door, w by h and th thick, cut along the seam (left: the part before it). centred on the door, the face
## across z, its thickness along x, standing on the floor
static func leaf_mesh(w: float, h: float, th: float, left: bool) -> ArrayMesh:
	var seam := PackedVector2Array([Vector2(w * 0.5, 0.0)]); var R := RING_R * h
	for i in 33: var v := h * 0.5 - R + 2.0 * R * i / 32.0; seam.push_back(Vector2(seam_u(v, w, h), v))
	seam.push_back(Vector2(w * 0.5, h))
	var poly := PackedVector2Array()
	if left: poly.push_back(Vector2(0, 0)); poly.append_array(seam); poly.push_back(Vector2(0, h))
	else:
		poly.push_back(Vector2(w, 0)); poly.push_back(Vector2(w, h))
		for i in range(seam.size() - 1, -1, -1): poly.push_back(seam[i])
	var idx := Geometry2D.triangulate_polygon(poly); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for sd: float in [1.0, -1.0]:   # the two faces
		for i in idx: var q := poly[i]; st.set_normal(Vector3(sd, 0, 0)); st.set_uv(Vector2(q.x / w, 1.0 - q.y / h)); st.add_vertex(Vector3(sd * th * 0.5, q.y, q.x - w * 0.5))
	var area := 0.0
	for i in poly.size(): area += poly[i].cross(poly[(i + 1) % poly.size()])
	for i in poly.size():   # the edges all round, facing out
		var a := poly[i]; var b := poly[(i + 1) % poly.size()]; var e := (b - a).normalized(); var o := Vector2(e.y, -e.x) * (1.0 if area > 0.0 else -1.0)
		var nn := Vector3(0, o.y, o.x); var ua := Vector2(a.x / w, 1.0 - a.y / h); var ub := Vector2(b.x / w, 1.0 - b.y / h)
		for c: Array in [[a, th, ua], [b, th, ub], [b, -th, ub], [a, th, ua], [b, -th, ub], [a, -th, ua]]:
			var q2: Vector2 = c[0]; st.set_normal(nn); st.set_uv(c[2]); st.add_vertex(Vector3(float(c[1]) * 0.5, q2.y, q2.x - w * 0.5))
	return st.commit()

## a column of red light standing up out of an open hatch: black above, orange at the floor
static func shaft_tex() -> ImageTexture:
	if not _tx.has("shaft"):
		var img := Image.create(4, 64, false, Image.FORMAT_RGBA8)
		for y in 64:
			var t := (y + 0.5) / 64.0; var c := Color("000000").lerp(Color("2a0800"), t / 0.55) if t < 0.55 else Color("2a0800").lerp(Color("ff5a22"), (t - 0.55) / 0.45)
			for x in 4: img.set_pixel(x, y, c.linear_to_srgb())   # (a linear canvas in the browser game: shown as encoded)
		_tx.shaft = Gfx.tex(img)
	return _tx.shaft

## boxes whose picture keeps its size in metres on every face (s metres a picture), as the browser game's uvBox: x faces take
## (z, y), the top and bottom (x, z), the rest (x, y). list: [x0, y0, z0, x1, y1, z1]
static func uv_boxes(list: Array, s: float) -> ArrayMesh:
	var vs := PackedVector3Array(); var ns := PackedVector3Array(); var uvs := PackedVector2Array(); var idx := PackedInt32Array()
	for q in list:
		var lo := Vector3(q[0], q[1], q[2]); var hi := Vector3(q[3], q[4], q[5]); var c := (lo + hi) / 2; var hh := (hi - lo) / 2
		for f: Array in [[Vector3.RIGHT, Vector3.FORWARD, Vector3.UP], [Vector3.LEFT, Vector3.BACK, Vector3.UP], [Vector3.UP, Vector3.RIGHT, Vector3.FORWARD],
				[Vector3.DOWN, Vector3.RIGHT, Vector3.BACK], [Vector3.BACK, Vector3.RIGHT, Vector3.UP], [Vector3.FORWARD, Vector3.LEFT, Vector3.UP]]:
			var n: Vector3 = f[0]; var fc := c + n * hh; var rr: Vector3 = (f[1] as Vector3) * hh; var tt: Vector3 = (f[2] as Vector3) * hh; var o := vs.size()
			for pv: Vector3 in [fc - rr + tt, fc + rr + tt, fc - rr - tt, fc + rr - tt]:
				vs.push_back(pv); ns.push_back(n)
				var uv := Vector2(pv.z, pv.y) if absf(n.x) > 0.5 else (Vector2(pv.x, pv.z) if absf(n.y) > 0.5 else Vector2(pv.x, pv.y))
				uvs.push_back(Vector2(uv.x / s, 1.0 - uv.y / s))   # (three.js counts v up from the picture's foot)
			idx.append_array([o, o + 1, o + 2, o + 1, o + 3, o + 2])
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = vs; a[Mesh.ARRAY_NORMAL] = ns; a[Mesh.ARRAY_TEX_UV] = uvs; a[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return m
## a level floor from (x0, z0) to (x1, z1) at height y; uv(x, z) gives three.js's coordinates for a point on it
static func floor_quad(x0: float, z0: float, x1: float, z1: float, y: float, uv: Callable) -> ArrayMesh:
	var vs := PackedVector3Array([Vector3(x0, y, z0), Vector3(x1, y, z0), Vector3(x0, y, z1), Vector3(x1, y, z1)]); var uvs := PackedVector2Array()
	for pv in vs: var t: Vector2 = uv.call(pv.x, pv.z); uvs.push_back(Vector2(t.x, 1.0 - t.y))
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = vs; a[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP])
	a[Mesh.ARRAY_TEX_UV] = uvs; a[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 1, 3, 2])   # (facing up: Godot winds front faces clockwise)
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return m
static func _bx(sz: Array) -> BoxMesh: var b := BoxMesh.new(); b.size = Vector3(sz[0], sz[1], sz[2]); return b
## three.js's CircleGeometry: a flat disc facing +z, its picture laid across it
static func _disc(r: float, seg: int) -> ArrayMesh:
	var vs := PackedVector3Array([Vector3.ZERO]); var uvs := PackedVector2Array([Vector2(0.5, 0.5)]); var ns := PackedVector3Array([Vector3.BACK]); var idx := PackedInt32Array()
	for i in seg + 1:
		var a := float(i) / seg * TAU; var pv := Vector3(cos(a) * r, sin(a) * r, 0); vs.push_back(pv); ns.push_back(Vector3.BACK); uvs.push_back(Vector2((pv.x / r + 1) / 2, 1.0 - (pv.y / r + 1) / 2))
	for i in seg: idx.append_array([0, i + 2, i + 1])   # (Godot winds front faces clockwise)
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = vs; arr[Mesh.ARRAY_NORMAL] = ns; arr[Mesh.ARRAY_TEX_UV] = uvs; arr[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); return m
## a textured box as three.js's BoxGeometry is (the whole picture on every face), merged: [sx, sy, sz, x, y, z]
static func tex_boxes(list: Array) -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for q in list: st.append_from(Gfx.box(Vector3(q[0], q[1], q[2])), 0, Transform3D(Basis.IDENTITY, Vector3(q[3], q[4], q[5])))
	return st.commit()

func build(w: World, G: Node3D, S: Dictionary, _R: World.Rng) -> void:
	world = w; played = part
	steps = pyr_steps(); var lst: Dictionary = steps[-1]; pyr_bx = lst.ax - lst.w; pyr_bz = lst.az - lst.w   # (the floor at the bottom of the hall's pit)
	var solid := []; var glow := []
	var kit_mat := StandardMaterial3D.new(); kit_mat.vertex_color_use_as_albedo = true; kit_mat.vertex_color_is_srgb = true; kit_mat.roughness = 0.5; kit_mat.metallic = 0.45   # (vertex colours, as AnimalKit merges)
	var glow_mat := StandardMaterial3D.new(); glow_mat.vertex_color_use_as_albedo = true; glow_mat.vertex_color_is_srgb = true; glow_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED   # (MeshBasicMaterial: no light, no shadow)
	var box := func(x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, col: String) -> void:
		Phys.add_collider(x0, y0, z0, x1, y1, z1, "metal"); solid.push_back([x1 - x0, y1 - y0, z1 - z0, (x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2, col])
	# 1. the floor plan into a half-metre grid: every cell knows the ceiling over it (0 = outside the ship): x -50..116, z -196..32
	var CS := 0.5; var GX := -50.0; var GZ := -196.0; var NX := 332; var NZ := 456
	var h_at := PackedFloat32Array(); h_at.resize(NX * NZ)
	for Rm in ROOMS:
		var i0 := roundi((Rm[0] - GX) / CS); var i1 := roundi((Rm[2] - GX) / CS); var j0 := roundi((Rm[1] - GZ) / CS); var j1 := roundi((Rm[3] - GZ) / CS)
		for i in range(i0, i1):
			for j in range(j0, j1): h_at[j * NX + i] = maxf(h_at[j * NX + i], Rm[4])
	var H := func(i: int, j: int) -> float: return 0.0 if (i < 0 or j < 0 or i >= NX or j >= NZ) else h_at[j * NX + i]
	# 2. walls wherever a cell meets the outside, and lintels above an opening into a lower room
	var T := 0.6; var walls := []
	for d: int in [-1, 1]:
		for pass_ in 2:
			var n := NZ if pass_ == 0 else NX; var m := NX if pass_ == 0 else NZ
			for a in n:
				var cur = null
				for b in m + 1:
					var h := 0.0; var hn := 0.0
					if b < m:
						if pass_ == 0: h = H.call(b, a); hn = H.call(b, a + d)
						else: h = H.call(a, b); hn = H.call(a + d, b)
					if b < m and h > 0.0 and hn < h:
						var y0 := hn if hn > 0.0 else 0.0
						if cur != null and cur.y0 == y0 and cur.y1 == h and cur.b1 == b: cur.b1 = b + 1; continue
						if cur != null: walls.push_back(_wall(pass_, d, a, cur, GX, GZ, CS, T))
						cur = {"b0": b, "b1": b + 1, "y0": y0, "y1": h}
					elif cur != null: walls.push_back(_wall(pass_, d, a, cur, GX, GZ, CS, T)); cur = null
	var LD: Dictionary = DOORS[2]; var LP: Array = ROOMS[PASS]   # (over the left door, lower than the passage: the wall down to it)
	walls.push_back([float(LD.x0), float(LD.h), BRIDGE.z0 - T, float(LD.x1), float(LP[4]), BRIDGE.z0])
	for q in walls: Phys.add_collider(q[0], q[1], q[2], q[3], q[4], q[5], "metal")
	var wm := MeshInstance3D.new(); wm.name = "Walls"; wm.mesh = uv_boxes(walls, 3.0); wm.material_override = Gfx.std(Color.WHITE, 0.8, 0.2, panel_tex()); G.add_child(wm)
	# 3. ceilings and floors: plates in the corridor, a grating in the passage and the airlock, carpet in the control room (the hall
	# has a pyramid roof, and its floor is laid round its pit: _hall)
	var floor_mat := {"corr": Gfx.std(Color.WHITE, 0.55, 0.45, plate_tex()), "pass": Gfx.std(Color.WHITE, 0.5, 0.6, grate_tex()), "bridge": Gfx.std(Color.WHITE, 0.9, 0.05, carpet_tex())}
	floor_mat.lock = floor_mat.pass
	for k in ["corr", "pass"]: Finest.polish(floor_mat[k], 0.1, 0.2, 0.6, 0.8)   # (1.106.0, at 최고: bare metal underfoot mirrors the lights and who stands on it; so the hall's and the stairs')
	var ceils := []
	for Rm in ROOMS:
		if Rm[5] == "hall": continue
		Phys.add_collider(Rm[0], Rm[4], Rm[1], Rm[2], Rm[4] + 0.4, Rm[3], "metal")
		# drawn short of an end where a taller room is beyond (1.57.0): the wall over that opening stands in this room, and the
		# ceiling's end and its face were one plane, flickering (a dark band over the doors of the control room and the hall)
		var cmx: float = (Rm[0] + Rm[2]) / 2.0; var cmz: float = (Rm[1] + Rm[3]) / 2.0; var cl_ := [Rm[0], Rm[1], Rm[2], Rm[3]]
		for sd: Array in [[0, Vector2(Rm[0] - 0.25, cmz), T], [1, Vector2(cmx, Rm[1] - 0.25), T], [2, Vector2(Rm[2] + 0.25, cmz), -T], [3, Vector2(cmx, Rm[3] + 0.25), -T]]:
			var bp: Vector2 = sd[1]
			if H.call(roundi((bp.x - GX) / CS - 0.5), roundi((bp.y - GZ) / CS - 0.5)) > Rm[4]: cl_[int(sd[0])] = float(cl_[int(sd[0])]) + float(sd[2])
		ceils.push_back([cl_[0], Rm[4], cl_[1], cl_[2], Rm[4] + 0.4, cl_[3]])
		var fs: float = 1.5 if Rm[5] == "pass" or Rm[5] == "lock" else (3.0 if Rm[5] == "bridge" else 6.0); var fx0: float = Rm[0]; var fz1: float = Rm[3]
		var fl := MeshInstance3D.new(); fl.name = "Floor_" + str(Rm[5]); fl.mesh = floor_quad(Rm[0], Rm[1], Rm[2], Rm[3], 0.002, func(px: float, pz: float) -> Vector2: return Vector2((px - fx0) / fs, (fz1 - pz) / fs))
		fl.material_override = floor_mat[Rm[5]]; G.add_child(fl)
	var cl := MeshInstance3D.new(); cl.name = "Ceilings"; cl.mesh = uv_boxes(ceils, 4.0); cl.material_override = Gfx.std(Color.WHITE, 0.8, 0.2, ceil_tex()); G.add_child(cl)
	var pipes := SurfaceTool.new(); pipes.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pipe := func(a: Vector3, b: Vector3, r: float) -> void:   # three.js's CylinderGeometry(r, r, length, 8), along z or along x
		var cy := CylinderMesh.new(); cy.top_radius = r; cy.bottom_radius = r; cy.height = a.distance_to(b); cy.radial_segments = 8; cy.rings = 0
		pipes.append_from(cy, 0, Transform3D(Basis(Vector3.RIGHT, PI / 2) if absf(b.z - a.z) > absf(b.x - a.x) else Basis(Vector3.BACK, PI / 2), (a + b) / 2))
	var screens := []
	var sign_at := func(tex: Texture2D, sx: float, sy: float, sz: float, ry: float, sw: float) -> void:   # unlit, as the browser game's MeshBasicMaterial
		var sm_ := MeshInstance3D.new(); var sq := QuadMesh.new(); sq.size = Vector2(sw, sw * 0.3125); sm_.mesh = sq; var smat_ := Gfx.unlit(Color.WHITE); smat_.albedo_texture = tex; sm_.material_override = smat_
		sm_.position = Vector3(sx, sy, sz); sm_.rotation.y = ry; G.add_child(sm_)
	# 4. the airlock you start in (4-1), the ┌ corridor, and the passage from the control room to the hall
	_airlock(w, G, solid); _corridor(w, G, solid, glow, box, pipe, sign_at); _passage(w, G, glow, pipe)
	# 5. the sliding doors: two leaves that part into the wall
	for D: Dictionary in DOORS: _door(G, D, solid, glow, sign_at)
	# 6. the control room: 31 x 41 m and 16 m high. A two-storey wall of windows onto space at its far (east) end, rows of consoles
	# facing it, the commander's platform behind them, and an open gallery at 7 m round the window end and along the north and south
	# walls, a wide stair up each of those walls from by the door: you climb the way you came in (1.31.0). In the north wall, under
	# the north stair's top, its left door onto the passage to the main hall (1.57.0; until then by the door you come in at)
	var BR := BRIDGE; var GY: float = BR.gy; var BZ: float = (BR.z0 + BR.z1) / 2.0
	var win := MeshInstance3D.new(); win.name = "BridgeWindow"; var wq := QuadMesh.new(); wq.size = Vector2(27, 11); win.mesh = wq
	var winm := Gfx.unlit(Color.WHITE); winm.albedo_texture = space_tex(0.62); win.material_override = winm; win.position = Vector3(BR.x1 - 0.03, 8, BZ); win.rotation.y = -PI / 2; G.add_child(win)
	solid.push_back([0.2, 0.3, 27.4, BR.x1 - 0.1, 2.4, BZ, "2a2f3a"]); solid.push_back([0.2, 0.3, 27.4, BR.x1 - 0.1, 13.6, BZ, "2a2f3a"]); solid.push_back([0.2, 11.4, 0.3, BR.x1 - 0.1, 8.0, BZ, "2a2f3a"])
	# the gallery floor, in three runs, with a blue light along its edge
	var gal := [[BR.stairHi, BR.z0, BR.x1, BR.z0 + 5], [BR.stairHi, BR.z1 - 5, BR.x1, BR.z1], [BR.winX, BR.z0 + 5, BR.x1, BR.z1 - 5]]
	for q in gal: box.call(q[0], GY - 0.4, q[1], q[2], GY, q[3], "2f3542")
	glow.push_back([BR.winX - BR.stairHi, 0.05, 0.05, (BR.stairHi + BR.winX) / 2, GY - 0.2, BR.z0 + 5.02, "4fb8ff"]); glow.push_back([BR.winX - BR.stairHi, 0.05, 0.05, (BR.stairHi + BR.winX) / 2, GY - 0.2, BR.z1 - 5.02, "4fb8ff"])
	glow.push_back([0.05, 0.05, BR.z1 - BR.z0 - 10, BR.winX - 0.02, GY - 0.2, BZ, "4fb8ff"])
	# railings on its open edges (bullets and eyes go through them): two rails and a post every 2.5 m, in the pipes' steel
	for q in [[BR.stairHi, BR.z0 + 4.95, BR.winX, BR.z0 + 5.05], [BR.stairHi, BR.z1 - 5.05, BR.winX, BR.z1 - 4.95], [BR.winX - 0.05, BR.z0 + 5, BR.winX + 0.05, BR.z1 - 5]]:
		var rb := Phys.add_collider(q[0], GY, q[1], q[2], GY + 1.1, q[3], "metal"); rb.grate = true
		var L: float = maxf(q[2] - q[0], q[3] - q[1]); var along: bool = q[2] - q[0] > q[3] - q[1]; var rcx: float = (q[0] + q[2]) / 2; var rcz: float = (q[1] + q[3]) / 2
		pipes.append_from(_bx([L, 0.07, 0.07] if along else [0.07, 0.07, L]), 0, Transform3D(Basis.IDENTITY, Vector3(rcx, GY + 1.05, rcz)))
		pipes.append_from(_bx([L, 0.05, 0.05] if along else [0.05, 0.05, L]), 0, Transform3D(Basis.IDENTITY, Vector3(rcx, GY + 0.55, rcz)))
		var rt := 0.0
		while rt <= L: pipes.append_from(_bx([0.08, 1.1, 0.08]), 0, Transform3D(Basis.IDENTITY, Vector3(q[0] + rt if along else rcx, GY + 0.55, rcz if along else q[1] + rt))); rt += 2.5
	# the stairs: sixteen steps of 0.44 m (people and robots both climb them) from by the door up to the east, solid down to the
	# floor, a grating with a yellow edge; but for the north one's top seven, over the way under it to the left door (1.57.0)
	var step_run: float = (BR.stairHi - BR.stairLo) / BR.steps; var stairs := []
	for q in [[BR.z0, BR.z0 + 5], [BR.z1 - 5, BR.z1]]:
		for k in range(1, int(BR.steps) + 1):
			var x0: float = BR.stairLo + (k - 1) * step_run; var h: float = (float(k) / BR.steps) * GY
			var y0: float = float(UNDER.top) if q[0] == BR.z0 and k >= int(UNDER.k) else 0.0
			Phys.add_collider(x0, y0, q[0], x0 + step_run, h, q[1], "metal"); stairs.push_back([step_run, h - y0, q[1] - q[0], x0 + step_run / 2, (y0 + h) / 2, (q[0] + q[1]) / 2])
			glow.push_back([step_run * 0.9, 0.02, 0.06, x0 + step_run / 2, h + 0.011, q[1] - 0.1 if q[0] == BR.z0 else q[0] + 0.1, "e8b040"])
	# the way under the north stair to the left door (1.57.0): a yellow edge along the top of its mouth, a panel of light in its roof, a lamp
	var ux: float = (float(UNDER.x0) + float(UNDER.x1)) / 2.0; var uy: float = UNDER.top
	glow.push_back([float(UNDER.x1) - float(UNDER.x0), 0.08, 0.06, ux, uy - 0.05, BR.z0 + 5.0 + 0.02, "e8b040"]); glow.push_back([2.4, 0.04, 1.0, ux, uy - 0.03, BR.z0 + 2.5, "dfeeff"])
	w.lamps.push_back({"x": ux, "y": uy - 0.5, "z": BR.z0 + 2.5})
	if part == "bridge":   # (4-2: under each crate on the stairs, the lower of its two steps built up level with the upper)
		var rise: float = GY / BR.steps
		for sc: Array in stair_crates():
			var xa: float = BR.stairLo + (int(sc[3]) - 1) * step_run; var hk: float = int(sc[3]) * rise
			Phys.add_collider(xa, hk, float(sc[1]) - 0.6, xa + step_run, hk + rise, float(sc[1]) + 0.6, "metal"); stairs.push_back([step_run, rise, 1.2, xa + step_run / 2, hk + rise / 2, float(sc[1])])
	var stair_mi := MeshInstance3D.new(); stair_mi.name = "Stairs"; stair_mi.mesh = tex_boxes(stairs); stair_mi.material_override = Finest.polish(Gfx.std(Color.WHITE, 0.5, 0.6, grate_tex()), 0.1, 0.2, 0.6, 0.8); G.add_child(stair_mi); MoonShadow.caster(stair_mi)
	# ground floor: two rows of consoles facing the windows, the commander's platform behind them, and screens on the walls under the gallery
	for cx: float in [84.5, 79.5]:
		for cz: float in [-53.5, -59.0, -71.0, -76.5]:
			box.call(cx - 0.5, 0.0, cz - 1.3, cx + 0.5, 1.05, cz + 1.3, "2c3240"); screens.push_back([0.06, 0.55, 2.2, cx + 0.3, 1.45, cz, "3fd0ff", [0.0, 0.0, -0.35]]); glow.push_back([0.05, 0.03, 2.4, cx - 0.48, 1.06, cz, "3a9cff"])
	box.call(68.0, 0.0, -68.5, 74.0, 0.45, -61.5, "2a2f3a"); glow.push_back([6.04, 0.04, 0.04, 71.0, 0.46, -61.5, "e8b040"]); glow.push_back([6.04, 0.04, 0.04, 71.0, 0.46, -68.5, "e8b040"])
	box.call(70.5, 0.45, -65.6, 71.5, 1.6, -64.4, "3b4252"); solid.push_back([1.1, 0.12, 1.1, 71.0, 0.95, -65.0, "5a6378"])
	# the main hall's key, stuck upright in the commander's console: a gold bow and collar over a short shaft, glowing so you can find it
	key_obj = Node3D.new(); key_obj.position = KEY; key_obj.visible = part == "bridge"; G.add_child(key_obj)
	var kmat := Gfx.std(World.lin("ffc83a"), 0.25, 0.85); kmat.emission_enabled = true; kmat.emission = World.lin("7a4c00"); kmat.emission_energy_multiplier = 0.9
	var bow := MeshInstance3D.new(); var bt := TorusMesh.new(); bt.inner_radius = 0.12; bt.outer_radius = 0.22; bt.rings = 24; bt.ring_segments = 10; bow.mesh = bt
	bow.rotation.x = PI / 2; bow.position.y = 0.5; bow.material_override = kmat; key_obj.add_child(bow)   # (three.js's torus stands upright)
	var kst := SurfaceTool.new(); kst.begin(Mesh.PRIMITIVE_TRIANGLES)
	for q in [[0.16, 0.05, 0.09, 0.0, 0.3], [0.065, 0.3, 0.065, 0.0, 0.15], [0.08, 0.05, 0.05, 0.06, 0.08]]: kst.append_from(_bx(q), 0, Transform3D(Basis.IDENTITY, Vector3(q[3], q[4], 0)))
	var kb := MeshInstance3D.new(); kb.mesh = kst.commit(); kb.material_override = kmat; key_obj.add_child(kb)
	for n: Node in [bow, kb]: MoonShadow.caster(n); MoonShadow.no_receive(n)
	key_glow = MeshInstance3D.new(); var kq := QuadMesh.new(); kq.size = Vector2(1.4, 1.4); key_glow.mesh = kq; var kgm := StandardMaterial3D.new(); kgm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	kgm.albedo_texture = Gfx.glow_tex(Color(1, 220 / 255.0, 120 / 255.0, 0.95), Color(1, 170 / 255.0, 40 / 255.0, 0.2)); kgm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; kgm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	kgm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; kgm.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED; kgm.albedo_color = Color(1, 1, 1, 0.7); key_glow.material_override = Gfx.see_through(kgm); key_glow.position.y = 0.38; key_obj.add_child(key_glow)
	for cz: float in [BR.z0 + 0.4, BR.z1 - 0.4]:   # (under the gallery: the north and south walls past the stairs)
		for cx: float in [77.0, 82.0]: box.call(cx - 1.4, 0.0, cz - 0.3, cx + 1.4, 1.1, cz + 0.3, "2c3240"); screens.push_back([2.4, 0.9, 0.05, cx, 2.1, cz + (0.3 if cz < BZ else -0.3), "3fd0ff"])
	# up on the gallery: consoles against the walls and before the windows, and a big status board high on the west wall, over the door
	for cx: float in [77.0, 83.0]:
		for cz: float in [BR.z0 + 0.4, BR.z1 - 0.4]: box.call(cx - 1.4, GY, cz - 0.3, cx + 1.4, GY + 1.1, cz + 0.3, "2c3240"); screens.push_back([2.4, 0.9, 0.05, cx, GY + 2.1, cz + (0.3 if cz < BZ else -0.3), "3fd0ff"])
	for cz: float in [-53.5, -61.5, -68.5, -76.5]: box.call(BR.x1 - 0.7, GY, cz - 1.4, BR.x1 - 0.1, GY + 1.1, cz + 1.4, "2c3240"); screens.push_back([0.05, 0.9, 2.4, BR.x1 - 0.4, GY + 2.1, cz, "3fd0ff"])
	screens.push_back([0.06, 2.6, 9.0, BR.x0 + 0.05, 12.0, BZ, "3fd0ff"])
	var scr := MeshInstance3D.new(); scr.name = "Screens"; scr.mesh = Gfx.merge_boxes(screens); screens_mat = StandardMaterial3D.new(); screens_mat.vertex_color_use_as_albedo = true; screens_mat.vertex_color_is_srgb = true
	screens_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; scr.material_override = screens_mat; G.add_child(scr); MoonShadow.no_receive(scr)
	for bx_: float in [62.0, 68.0, 74.0, 80.0, 86.0]:
		for bz_: float in [-79.5, -71.5, -65.0, -58.5, -50.5]: glow.push_back([2.4, 0.05, 1.0, bx_, 15.97, bz_, "dfeeff"])
	for q in gal:
		var gx: float = q[0] + 2
		while gx < q[2] - 1: glow.push_back([1.6, 0.04, 0.6, gx, GY - 0.42, (q[1] + q[3]) / 2, "cfe6ff"]); gx += 5.0
	for q in [[81.0, 13.0, -56.5], [81.0, 13.0, -73.5], [70.0, 13.0, -65.0], [81.0, 5.6, -47.0], [81.0, 5.6, -83.0], [81.0, GY + 3.5, -47.0], [81.0, GY + 3.5, -83.0], [86.5, GY + 3.5, -65.0]]: w.lamps.push_back({"x": q[0], "y": q[1], "z": q[2]})
	_hall(w, G, S, solid, glow, pipes, box)
	_kit(G, solid, glow, pipes, kit_mat, glow_mat)
	if part != "corr": _crates(w, G)
	# 4-3: the control room open behind you, its doors as 4-2 left them (the door you came in at, and its left door onto the passage)
	if part == "hall":
		for D: Dictionary in doors:
			if D.room == "bridge" or D.get("left", false): D.mode = "open"; D.open = 1.0; Phys.remove_collider(D.col); D.col = null; _slide(D)
	Phys.index_colliders(); Phys.build_nav()
	w.start = (STARTS[part] as Dictionary).duplicate(); w.spawns.clear()

## the supply crates (4-1 has none), each part those within its reach: the corridor's along both its legs (4-2 and 4-3), clear of
## the barricades, the airlock and the doors; the control room's on its floor out from under the gallery and the stairs, four on
## the stairs and three up on the gallery (4-2); the main hall's on its walkway, clear of the pit's rim, its door, the hatches and
## the patrols' beats (4-3). Each lot from numbers of its own, the same every time
func _crates(w: World, G: Node3D) -> void:
	var BR := BRIDGE; var at: Array = []   # [x, z, y], in the order they are put down
	var clear := func(x: float, z: float) -> bool:   # level floor, more than a metre from the walls and anything standing, apart from the others
		var Rm := room_at(x, z)
		if Rm.is_empty() or Rm[5] == "pass" or in_pit(x, z, 1.4) or Phys.box_at(x, z, 1.3, 0.05, 1.25): return false
		if not (x > Rm[0] + 1.2 and x < Rm[2] - 1.2 and z > Rm[1] + 1.2 and z < Rm[3] - 1.2): return false
		for D: Dictionary in DOORS:
			if door_mid(D).distance_to(Vector2(x, z)) < 4.0: return false
		for hq in HATCHES:
			if Vector2(hq[0] - x, hq[1] - z).length() < 2.6: return false
		for q: Array in at:
			if Vector2(q[0], q[1]).distance_to(Vector2(x, z)) < 2.2: return false
		return true
	var take := func(n: int, rng: World.Rng, draw: Callable, ok: Callable) -> void:
		var got := 0; var tries := 0
		while got < n and tries < n * 80:
			tries += 1; var p: Vector2 = draw.call(rng)
			if clear.call(p.x, p.y) and ok.call(p.x, p.y): at.push_back([p.x, p.y, 0.0]); got += 1
	var V: Array = ROOMS[LEG_W]; var E: Array = ROOMS[LEG_E]; var lv: float = V[3] - V[1]; var le: float = E[2] - E[0]
	var along := func(r: World.Rng) -> Vector2:   # anywhere along the corridor, the west leg from the airlock up, then the east
		var s := r.rng(0.0, lv + le); var across := r.next()
		return Vector2(lerpf(V[0], V[2], across), V[3] - s) if s < lv else Vector2(E[0] + (s - lv), lerpf(E[1], E[3], across))
	take.call(CORR_CRATES, World.Rng.new(5163), along, func(x: float, z: float) -> bool: return Vector2(x - START.x, z - START.z).length() > 12.0)
	if part == "bridge":
		var floor_ := func(r: World.Rng) -> Vector2:
			var fx_ := r.rng(BR.stairLo, BR.x1 - 1.5); return Vector2(fx_, r.rng(BR.z0 + 6.5, BR.z1 - 6.5))
		take.call(BRIDGE_CRATES, World.Rng.new(5164), floor_, func(x: float, _z: float) -> bool: return x < BR.winX - 1.2)   # (not under the gallery's run before the windows)
		for sc: Array in stair_crates(): at.push_back([sc[0], sc[1], sc[2]])
		for gc: Array in gallery_crates(): at.push_back(gc)
	if part == "hall":
		var HR: Array = ROOMS[2]; var dm := door_mid(DOORS[1])
		var walkway := func(r: World.Rng) -> Vector2:
			var hx_ := r.rng(HR[0] + 1.0, HR[2] - 1.0); return Vector2(hx_, r.rng(HR[1] + 1.0, HR[3] - 1.0))
		var off_way := func(x: float, z: float) -> bool:   # not in the way in at its door, nor on a patrol's beat
			if dm.distance_to(Vector2(x, z)) < 8.0: return false
			for b in HALL_BEATS:
				if Geometry2D.get_closest_point_to_segment(Vector2(x, z), Vector2(b[0], b[1]), Vector2(b[2], b[3])).distance_to(Vector2(x, z)) < 1.8: return false
			return true
		take.call(HALL_CRATES, World.Rng.new(5161), walkway, off_way)
	if at.is_empty(): return
	var nx := [0]
	var next_at := func() -> Array:
		var q: Array = at[mini(nx[0], at.size() - 1)]; nx[0] += 1; return q
	w._place_crates(G, at.size(), next_at, func(_x: float, _z: float, _y: float) -> bool: return true, true)

## the airlock you start in (4-1) and leave by (4-2, 4-3): its inner door's frame and collider, the outer hatch's round window
## full of stars, its lamp
func _airlock(w: World, G: Node3D, solid: Array) -> void:
	Phys.add_collider(-44, 0, DOOR_Z - 0.2, -39.5, 4.5, DOOR_Z + 0.2, "metal")
	solid.push_back([0.35, 4.5, 0.5, -44.0 + 0.17, 2.25, DOOR_Z, "2a2f3a"]); solid.push_back([0.35, 4.5, 0.5, -39.5 - 0.17, 2.25, DOOR_Z, "2a2f3a"])
	var hw_ := MeshInstance3D.new(); hw_.mesh = _disc(1.3, 32); var hwm := Gfx.unlit(Color.WHITE); hwm.albedo_texture = space_tex(0.3); hw_.material_override = hwm
	hw_.position = Vector3(-41.75, 2.2, 29.45); hw_.rotation.y = PI; G.add_child(hw_); solid.push_back([3.2, 3.2, 0.2, -41.75, 2.2, 29.5, "2a2f3a"])
	w.lamps.push_back({"x": -41.75, "y": 3.6, "z": 27.5})

## a door's middle on the floor (x, z), the way in through it (x, z), and half its width
static func door_mid(D: Dictionary) -> Vector2:
	return Vector2(float(D.x), float(D.get("z", (float(D.get("z0", 0.0)) + float(D.get("z1", 0.0))) / 2.0)))
static func door_in(D: Dictionary) -> Vector2:
	return Vector2(float(D.inward), 0.0) if str(D.get("ax", "x")) == "x" else Vector2(0.0, float(D.inward))
static func door_half(D: Dictionary) -> float:
	return (float(D.z1) - float(D.z0)) / 2.0 if str(D.get("ax", "x")) == "x" else (float(D.x1) - float(D.x0)) / 2.0

## what stops you at a shut door: a slab across its opening, flagged a door (the walking grid looks past it)
func _door_col(D: Dictionary) -> Phys.Box:
	var c: Phys.Box
	if str(D.get("ax", "x")) == "x": c = Phys.add_collider(D.x - 0.2, 0, D.z0, D.x + 0.2, D.h, D.z1, "metal")
	else: c = Phys.add_collider(D.x0, 0, D.z - 0.2, D.x1, D.h, D.z + 0.2, "metal")
	c.door = true; return c

## a sliding door: two leaves that part into the wall, a yellow light along its top; and its sign, facing you as you come: hung from
## the ceiling a few metres before it (the name and 'straight on'), or for the control room's left door, high in the room, on the
## wall over the stair it is under, pointing down (1.57.0; until then just over the door, 'straight on')
func _door(G: Node3D, D: Dictionary, solid: Array, glow: Array, sign_at: Callable) -> void:
	var d := D.duplicate(); var hw := door_half(D); var dmat := door_mat(2.0 * hw, D.h); var m := door_mid(D); var inw := door_in(D); var across := str(D.get("ax", "x")) == "z"
	for nm in ["a", "b"]:
		var leaf := MeshInstance3D.new(); leaf.mesh = leaf_mesh(2.0 * hw, D.h, 0.3, nm == "a"); leaf.material_override = dmat; MoonShadow.caster(leaf); MoonShadow.no_receive(leaf)
		leaf.position = Vector3(m.x, 0.0, m.y); leaf.rotation.y = PI / 2 if across else 0.0; G.add_child(leaf); d[nm] = leaf   # (its face across the opening)
	d.open = 0.0; d.mode = "shut"; d.col = _door_col(d); doors.push_back(d)
	var face := atan2(-inw.x, -inw.y); var col := Color("f2a33a") if D.room == "bridge" else Color("5ed6b0"); var side := Vector2(inw.y, inw.x)
	if D.get("left", false): var wp := m - inw * 0.33; sign_at.call(sign_tex(D.name, "down", col), wp.x, LEFT_SIGN_Y, wp.y, face, 4.4)
	else:
		var hp := m - inw * 4.5; sign_at.call(sign_tex(D.name, "up", col), hp.x, 4.5, hp.y, face, 4.4)
		for s: float in [-1.7, 1.7]: solid.push_back([0.04, 0.95, 0.04, hp.x + side.x * s, 5.52, hp.y + side.y * s, "2a2f3a"])
	var lp := m - inw * 0.32
	glow.push_back([2.0 * hw + 0.4 if across else 0.06, 0.1, 0.06 if across else 2.0 * hw + 0.4, lp.x, D.h + 0.15, lp.y, "e8b040"])

## the ┌ corridor (4-1's since 1.27.0): pipes under its ceiling, a blue light strip along each wall, panels of light overhead, the
## barricades, sealed side doors, red lamps blinking by the airlock and at the turn, yellow dashes on the floor at the turn and before
## the control room's door, a sign at the top of the west leg pointing right, to the control room
func _corridor(w: World, G: Node3D, solid: Array, glow: Array, box: Callable, pipe: Callable, sign_at: Callable) -> void:
	var V: Array = ROOMS[LEG_W]; var E: Array = ROOMS[LEG_E]
	var vx: float = (V[0] + V[2]) / 2.0; var ez: float = (E[1] + E[3]) / 2.0
	var red := Gfx.unlit(World.lin("ff2a2a"))
	for q in [[V[0] + 0.05, 2.8, 21.0], [V[2] - 0.05, 2.8, 21.0], [V[0] + 0.05, 3.4, E[1] + 2.0], [E[0] + 2.0, 3.4, E[1] + 0.05]]:
		var bl := MeshInstance3D.new(); bl.mesh = Gfx.box(Vector3(0.25, 0.25, 0.25)); bl.material_override = red; bl.position = Vector3(q[0], q[1], q[2]); G.add_child(bl); w.blink.push_back(bl)
	var dash := func(a: Vector2, b: Vector2) -> void:   # yellow dashes along the floor from a to b
		var n := roundi(a.distance_to(b) / 0.5); var along_x := absf(b.x - a.x) > absf(b.y - a.y)
		for i in range(0, n, 2):
			var p := a.lerp(b, (i + 0.5) / n); glow.push_back([0.5 if along_x else 0.12, 0.01, 0.12 if along_x else 0.5, p.x, 0.012, p.y, "e8b040"])
	dash.call(Vector2(V[0], E[3]), Vector2(V[2], E[3])); dash.call(Vector2(E[0], E[1]), Vector2(E[0], E[3])); dash.call(Vector2(DOORS[0].x - 2.0, E[1]), Vector2(DOORS[0].x - 2.0, E[3]))
	pipe.call(Vector3(V[0] + 0.3, 5.2, V[3]), Vector3(V[0] + 0.3, 5.2, V[1] + 0.3), 0.16); pipe.call(Vector3(V[0] + 0.35, 4.7, V[3]), Vector3(V[0] + 0.35, 4.7, V[1] + 0.35), 0.1)
	pipe.call(Vector3(V[2] - 0.3, 5.2, V[3]), Vector3(V[2] - 0.3, 5.2, E[3]), 0.16)
	pipe.call(Vector3(V[0] + 0.3, 5.2, E[1] + 0.3), Vector3(E[2], 5.2, E[1] + 0.3), 0.16); pipe.call(Vector3(V[0] + 0.35, 4.7, E[1] + 0.35), Vector3(E[2], 4.7, E[1] + 0.35), 0.1)
	pipe.call(Vector3(E[0], 5.2, E[3] - 0.3), Vector3(E[2], 5.2, E[3] - 0.3), 0.16)
	glow.push_back([0.04, 0.06, V[3] - V[1], V[0] + 0.04, 2.4, (V[1] + V[3]) / 2, "3a9cff"]); glow.push_back([0.04, 0.06, V[3] - E[3], V[2] - 0.04, 2.4, (E[3] + V[3]) / 2, "3a9cff"])
	glow.push_back([E[2] - V[0], 0.06, 0.04, (V[0] + E[2]) / 2, 2.4, E[1] + 0.04, "3a9cff"]); glow.push_back([E[2] - E[0], 0.06, 0.04, (E[0] + E[2]) / 2, 2.4, E[3] - 0.04, "3a9cff"])
	var z: float = V[3] - 5.0
	while z >= V[1] + 3.0: glow.push_back([1.2, 0.06, 3.2, vx, 5.97, z, "dfeeff"]); z -= 6.0
	var x: float = E[0] + 3.0
	while x <= E[2] - 3.0: glow.push_back([3.2, 0.06, 1.2, x, 5.97, ez, "dfeeff"]); x += 6.0
	for q: Array in BARS_41:
		var hx: float = BAR_HALF[0] if q[2] else BAR_HALF[1]; var hz: float = BAR_HALF[1] if q[2] else BAR_HALF[0]
		box.call(q[0] - hx, 0.0, q[1] - hz, q[0] + hx, 1.15, q[1] + hz, "454d60"); solid.push_back([2 * hx + 0.04, 0.08, 2 * hz + 0.04, q[0], 1.16, q[1], "e8b040"])
	var side := []; var turned := Basis(Vector3.UP, PI / 2)
	for q in [[V[0] + 0.06, 2.0], [V[0] + 0.06, -26.0], [V[2] - 0.06, -10.0], [V[2] - 0.06, -38.0]]:
		side.push_back(Transform3D(turned, Vector3(q[0], 1.6, q[1]))); glow.push_back([0.05, 0.12, 0.3, q[0] + (0.08 if q[0] < vx else -0.08), 1.7, q[1] + 1.5, "ff3a2a"])
	for q in [[-4.0, E[1] + 0.06], [20.0, E[1] + 0.06], [8.0, E[3] - 0.06], [32.0, E[3] - 0.06]]:
		side.push_back(Transform3D(Basis.IDENTITY, Vector3(q[0], 1.6, q[1]))); glow.push_back([0.3, 0.12, 0.05, q[0] + 1.5, 1.7, q[1] + (0.08 if q[1] < ez else -0.08), "ff3a2a"])
	var sdm := Gfx.multimesh(Gfx.box(Vector3(2.4, 3.2, 0.12)), side); sdm.material_override = door_mat(2.4, 3.2); G.add_child(sdm); MoonShadow.no_receive(sdm)
	sign_at.call(sign_tex("운전실", "right", Color("f2a33a")), vx, 3.3, E[1] + 0.07, 0.0, 4.3)
	z = V[3] - 4.0
	while z >= V[1] + 4.0: w.lamps.push_back({"x": vx, "y": 5.2, "z": z}); z -= 12.0
	x = E[0] + 5.0
	while x <= E[2] - 2.0: w.lamps.push_back({"x": x, "y": 5.2, "z": ez}); x += 12.0

## the passage from the control room's left door north to the hall's door (14 m, a grating underfoot): pipes along its walls, a light
## strip on each, panels of light overhead, and before the hall's door two red lamps blinking and yellow dashes across the floor
func _passage(w: World, G: Node3D, glow: Array, pipe: Callable) -> void:
	var P: Array = ROOMS[PASS]; var px: float = (P[0] + P[2]) / 2.0; var pz: float = (P[1] + P[3]) / 2.0
	pipe.call(Vector3(P[0] + 0.3, 5.2, P[1]), Vector3(P[0] + 0.3, 5.2, P[3]), 0.16); pipe.call(Vector3(P[2] - 0.3, 5.2, P[1]), Vector3(P[2] - 0.3, 5.2, P[3]), 0.12)
	glow.push_back([0.04, 0.06, P[3] - P[1], P[0] + 0.04, 2.4, pz, "3a9cff"]); glow.push_back([0.04, 0.06, P[3] - P[1], P[2] - 0.04, 2.4, pz, "3a9cff"])
	for z: float in [P[1] + 3.5, pz, P[3] - 3.5]: glow.push_back([1.2, 0.06, 3.2, px, 5.97, z, "dfeeff"])
	var red := Gfx.unlit(World.lin("ff2a2a"))
	for sx: float in [P[0] + 0.05, P[2] - 0.05]:
		var bl := MeshInstance3D.new(); bl.mesh = Gfx.box(Vector3(0.25, 0.25, 0.25)); bl.material_override = red; bl.position = Vector3(sx, 3.4, P[1] + 2.0); G.add_child(bl); w.blink.push_back(bl)
	for i in range(0, roundi((P[2] - P[0]) / 0.5), 2): glow.push_back([0.5, 0.01, 0.12, P[0] + 0.25 + i * 0.5, 0.012, P[1] + 2.0, "e8b040"])
	for z: float in [P[1] + 4.0, P[3] - 3.0]: w.lamps.push_back({"x": px, "y": 5.2, "z": z})

## light and draw: the solid kit (vertex colours), the airlock door, the pipes, everything that glows; and the walking grid, only
## inside the ship
func _kit(G: Node3D, solid: Array, glow: Array, pipes: SurfaceTool, kit_mat: Material, glow_mat: Material) -> void:
	var sm := MeshInstance3D.new(); sm.name = "Solid"; sm.mesh = Gfx.merge_boxes(solid); sm.material_override = kit_mat; G.add_child(sm); MoonShadow.caster(sm)
	air_door = MeshInstance3D.new(); (air_door as MeshInstance3D).mesh = Gfx.box(Vector3(4.5, 4.5, 0.3)); (air_door as MeshInstance3D).material_override = Gfx.std(Color.WHITE, 0.5, 0.5, airlock_tex())
	air_door.position = Vector3(-41.75, 2.25, DOOR_Z); G.add_child(air_door); MoonShadow.no_receive(air_door)
	var pm := MeshInstance3D.new(); pm.name = "Pipes"; pm.mesh = pipes.commit(); pm.material_override = Gfx.std(World.lin("59627a"), 0.45, 0.6); G.add_child(pm); MoonShadow.no_receive(pm)
	var gmesh := MeshInstance3D.new(); gmesh.name = "Glow"; gmesh.mesh = Gfx.merge_boxes(glow); gmesh.material_override = glow_mat; G.add_child(gmesh); MoonShadow.no_receive(gmesh)
	Phys.nav_mask = func(nx: float, nz: float) -> bool: return not room_at(nx, nz).is_empty()

## the main hall (the browser game's 5.16, the owner's wish again in 1.28.0), 93 x 94 m, turned to its door in the south wall
## (1.37.0): the upside-down stepped pyramid sunk in the middle of its floor and open from the start, a line of light on every step,
## eight tall pillars on its landings, the reactor's light column from the bottom of the pit to the top of a pyramid roof, windows onto
## space on three sides (the big one across from the door), cargo round the walkway to hide behind, and eight hatches (four round the
## walkway, four at the bottom) for the boss's third phase
func _hall(w: World, G: Node3D, S: Dictionary, solid: Array, glow: Array, pipes: SurfaceTool, box: Callable) -> void:
	var HR: Array = ROOMS[2]; var cx := HALL_C.x; var cz := HALL_C.y; var BOT := PYR_BOTTOM; var W := ROOF_WALL; var A := ROOF_APEX
	var x0: float = HR[0]; var x1: float = HR[2]; var z0: float = HR[1]; var z1: float = HR[3]; var hx := (x1 - x0) / 2.0; var hz := (z1 - z0) / 2.0
	var rx0 := cx - PYR_OX; var rx1 := cx + PYR_OX; var rz0 := cz - PYR_OZ; var rz1 := cz + PYR_OZ
	Phys.PIT = {"x0": rx0, "x1": rx1, "z0": rz0, "z1": rz1, "y": BOT}; pit_open = true   # (the ground inside the pit's outline: its bottom)
	var hall_mat := Gfx.std(Color.WHITE, 0.5, 0.5, hall_tex()); Finest.polish(hall_mat, 0.1, 0.2, 0.6, 0.8)
	var hstrip := func(xa: float, za: float, xb: float, zb: float, y: float) -> MeshInstance3D:   # its picture laid by the metre, 6 m a picture
		var f := MeshInstance3D.new(); f.mesh = floor_quad(xa, za, xb, zb, y, func(px: float, pz: float) -> Vector2: return Vector2(px / 6.0, pz / 6.0)); f.material_override = hall_mat; G.add_child(f); return f
	# the walkway round the pit, in four strips, and the floor at the bottom
	for q in [[x0, z0, x1, rz0], [x0, rz1, x1, z1], [x0, rz0, rx0, rz1], [rx1, rz0, x1, rz1]]: hstrip.call(q[0], q[1], q[2], q[3], 0.002)
	var bottom: MeshInstance3D = hstrip.call(cx - pyr_bx, cz - pyr_bz, cx + pyr_bx, cz + pyr_bz, BOT + 0.002); bottom.name = "PitFloor"
	# the steps: each a ring of four boxes from the bottom of the pit up to its tread (and the pit's own wall just outside the rim);
	# people and robots both climb them (37.5 cm), flagged 'step' so the robots' way-finding walks over them
	var step_list := []; var land_list := []
	var band := func(xa: float, za: float, xb: float, zb: float, top: float, land: bool) -> void:
		var c := Phys.add_collider(xa, BOT, za, xb, top, zb, "metal"); c.step = true; (land_list if land else step_list).push_back([xa, BOT, za, xb, top, zb])
	var T2 := 0.3
	band.call(rx0 - T2, rz0 - T2, rx1 + T2, rz0, 0.0, false); band.call(rx0 - T2, rz1, rx1 + T2, rz1 + T2, 0.0, false); band.call(rx0 - T2, rz0, rx0, rz1, 0.0, false); band.call(rx1, rz0, rx1 + T2, rz1, 0.0, false)
	for st in steps:
		var ix: float = st.ax - st.w; var iz: float = st.az - st.w; var ld: bool = int(st.land) > 0
		band.call(cx - st.ax, cz - st.az, cx + st.ax, cz - iz, st.y, ld); band.call(cx - st.ax, cz + iz, cx + st.ax, cz + st.az, st.y, ld)
		band.call(cx - st.ax, cz - iz, cx - ix, cz + iz, st.y, ld); band.call(cx + ix, cz - iz, cx + st.ax, cz + iz, st.y, ld)
		# a line of light round the nose of every step, over its edge so it shows from above and below; brighter at the edge of a
		# landing and round the floor at the bottom
		var pc := "6fd2ff" if ld or int(st.k) == steps.size() else "3a8ee6"; var py: float = st.y - 0.035
		glow.push_back([2 * ix + 0.18, 0.1, 0.09, cx, py, cz - iz - 0.01, pc]); glow.push_back([2 * ix + 0.18, 0.1, 0.09, cx, py, cz + iz + 0.01, pc])
		glow.push_back([0.09, 0.1, 2 * iz + 0.18, cx - ix - 0.01, py, cz, pc]); glow.push_back([0.09, 0.1, 2 * iz + 0.18, cx + ix + 0.01, py, cz, pc])
	var step_mi := MeshInstance3D.new(); step_mi.name = "PitSteps"; step_mi.mesh = uv_boxes(step_list, 2.0); step_mi.material_override = Finest.polish(Gfx.std(Color.WHITE, 0.55, 0.5, step_tex()), 0.1, 0.2, 0.6, 0.8)
	var land_mi := MeshInstance3D.new(); land_mi.name = "PitLandings"; land_mi.mesh = uv_boxes(land_list, 6.0); land_mi.material_override = hall_mat
	for n: MeshInstance3D in [step_mi, land_mi]: G.add_child(n); MoonShadow.caster(n)
	var rw := 0.16   # round the rim: a hazard line on the walkway
	glow.push_back([2 * PYR_OX + 2 * rw, 0.02, rw, cx, 0.012, rz0 - rw / 2, "e8b040"]); glow.push_back([2 * PYR_OX + 2 * rw, 0.02, rw, cx, 0.012, rz1 + rw / 2, "e8b040"])
	glow.push_back([rw, 0.02, 2 * PYR_OZ, rx0 - rw / 2, 0.012, cz, "e8b040"]); glow.push_back([rw, 0.02, 2 * PYR_OZ, rx1 + rw / 2, 0.012, cz, "e8b040"])
	# the reactor: a low square dais at the bottom, a column of light from it to the top of the roof, rods and rings round it, housings
	# at its foot and its head, and two rings of light turning over it (lamps on each, so you see them turn)
	var RD: float = REACTOR.dais; var base: float = REACTOR.base
	box.call(cx - RD, BOT, cz - RD, cx + RD, base, cz + RD, "3d4454")
	for e in [[-RD, -RD, RD, -RD], [-RD, RD, RD, RD], [-RD, -RD, -RD, RD], [RD, -RD, RD, RD]]: glow.push_back([maxf(0.05, absf(e[2] - e[0])), 0.03, maxf(0.05, absf(e[3] - e[1])), cx + (e[0] + e[2]) / 2, base + 0.01, cz + (e[1] + e[3]) / 2, "5ec8ff"])
	var core_top := A - 1.6; var core_h := core_top - base
	core_col = Phys.add_collider(REACTOR.x - REACTOR.r, base, REACTOR.z - REACTOR.r, REACTOR.x + REACTOR.r, A, REACTOR.z + REACTOR.r, "metal")
	var core := MeshInstance3D.new(); core.name = "Core"; var cm := CylinderMesh.new(); cm.top_radius = 1.2; cm.bottom_radius = 1.2; cm.height = core_h; cm.radial_segments = 24; cm.rings = 0; core.mesh = cm
	core_mat = Gfx.unlit(World.lin("8fd8ff")); core.material_override = core_mat; core.position = Vector3(cx, base + core_h / 2, cz); G.add_child(core)
	for i in 8: var ra := (i / 8.0) * TAU; solid.push_back([0.22, core_h, 0.22, cx + cos(ra) * 1.55, base + core_h / 2, cz + sin(ra) * 1.55, "3a4150"])
	var ry := base + 2.5
	while ry < core_top - 1.0:
		var tor := TorusMesh.new(); tor.inner_radius = 1.5; tor.outer_radius = 1.74; tor.rings = 28; tor.ring_segments = 6; pipes.append_from(tor, 0, Transform3D(Basis.IDENTITY, Vector3(cx, ry, cz))); ry += 4.5
	var cf: float = CORE_FOOT[0]; box.call(cx - cf, base, cz - cf, cx + cf, base + float(CORE_FOOT[1]), cz + cf, "353b48"); solid.push_back([3.6, 1.6, 3.6, cx, core_top + 0.8, cz, "353b48"])
	for e in [[-cf, -cf, cf, -cf], [-cf, cf, cf, cf], [-cf, -cf, -cf, cf], [cf, -cf, cf, cf]]: glow.push_back([maxf(0.08, absf(e[2] - e[0]) + 0.08), 0.08, maxf(0.08, absf(e[3] - e[1]) + 0.08), cx + (e[0] + e[2]) / 2, base + float(CORE_FOOT[1]), cz + (e[1] + e[3]) / 2, "8fe0ff"])
	ring = _light_ring(G, 9.0, W + (A - W) * 0.45, 12); ring.name = "Ring"; ring2 = _light_ring(G, 3.6, A - 5.0, 6); ring2.name = "Ring2"
	# red warning lights high on the walls, clear of the windows: dark until the gravity device is wrecked (1.39.0)
	strobe_mat = Gfx.unlit(Color(0, 0, 0)); strobes.clear()
	for q in [[x0 + 0.35, cz - 30.0], [x0 + 0.35, cz + 30.0], [x1 - 0.35, cz - 30.0], [x1 - 0.35, cz + 30.0], [cx - 30.0, z0 + 0.35], [cx + 30.0, z0 + 0.35], [cx - 24.0, z1 - 0.35], [cx + 24.0, z1 - 0.35]]:
		var sb := MeshInstance3D.new(); sb.name = "Strobe"; sb.mesh = Gfx.box(Vector3(0.8, 0.5, 0.8)); sb.material_override = strobe_mat; sb.position = Vector3(q[0], 17.6, q[1]); G.add_child(sb); strobes.push_back(sb)
	# the pillars: square, dark, a light up each corner, amber bands every 6 m, a plinth and a capital; the outer four meet the roof,
	# the inner four end in a lamp
	for q in pillars():
		var px: float = q[0]; var pz: float = q[1]; var h: float = q[2]; var y0: float = q[3]; var y1: float = q[4]; var holds: bool = q[5]
		box.call(px - h, y0, pz - h, px + h, y1, pz + h, "2f3542"); box.call(px - h - 0.35, y0, pz - h - 0.35, px + h + 0.35, y0 + 0.9, pz + h + 0.35, "3d4454")
		solid.push_back([2 * h + 0.6, 0.8, 2 * h + 0.6, px, y1 - 2.4 if holds else y1 - 0.6, pz, "3d4454"])
		for c in [[-1.0, -1.0], [1.0, -1.0], [-1.0, 1.0], [1.0, 1.0]]: glow.push_back([0.1, y1 - y0 - 3.2, 0.1, px + c[0] * (h + 0.02), (y0 + 0.9 + y1 - 2.3) / 2, pz + c[1] * (h + 0.02), "4fb8ff"])
		var by := y0 + 6.0
		while by < y1 - 3.5: glow.push_back([2 * h + 0.08, 0.14, 2 * h + 0.08, px, by, pz, "e8b040"]); by += 6.0
		if not holds: glow.push_back([2 * h - 0.2, 0.6, 2 * h - 0.2, px, y1 + 0.3, pz, "bfeaff"]); solid.push_back([2 * h + 0.2, 0.15, 2 * h + 0.2, px, y1 + 0.68, pz, "3d4454"])
	# the roof: four faces from the top of the walls to the point, panels by the metre (5 m a picture), a light along each hip and up
	# each face from every pilaster so the faces fan in to the top, rings of light up it; facing down into the hall
	var C4 := [Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)]; var apex := Vector3(cx, A, cz); var rst := SurfaceTool.new(); rst.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 4:
		var a2: Vector2 = C4[i]; var b2: Vector2 = C4[(i + 1) % 4]; var L := a2.distance_to(b2); var e2 := (b2 - a2) / L; var along := (HALL_C - a2).dot(e2)
		var up := Vector2(HALL_C.distance_to(a2 + e2 * along), A - W).length(); var va := Vector3(a2.x, W, a2.y); var vb := Vector3(b2.x, W, b2.y)
		var pts := [[va, Vector2(0, 0)], [vb, Vector2(L / 5.0, 0)], [apex, Vector2(along / 5.0, up / 5.0)]]; var cr := (vb - va).cross(apex - va)
		if cr.y < 0.0: pts = [pts[1], pts[0], pts[2]]; cr = -cr   # (front faces wound clockwise as seen from below: the cross product points up, away)
		for p in pts: rst.set_normal(-cr.normalized()); rst.set_uv(Vector2(p[1].x, -p[1].y)); rst.add_vertex(p[0])
	var roof := MeshInstance3D.new(); roof.name = "Roof"; roof.mesh = rst.commit(); roof_mat = ShaderMaterial.new(); roof_mat.shader = roof_shader(); roof_mat.render_priority = Gfx.PRIO_BACKDROP
	roof_mat.set_shader_parameter("noise_tex", RaceArt.noise_tex()); roof.material_override = roof_mat; roof.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; G.add_child(roof)
	roof.layers = 1 << (Gfx.MAIN_ONLY - 1)   # (glass: nothing of it in the moon's shadow or the occlusion)
	var rib := func(ax: float, az: float, wd: float, col: String) -> void:
		var d := Vector3(cx - ax, A - W, cz - az); var L := d.length()
		glow.push_back([wd, wd, L, (ax + cx) / 2, (W + A) / 2 - 0.35 - wd, (az + cz) / 2, col, [-asin(d.y / L), atan2(d.x, d.z), 0.0]])
	for c: Vector2 in C4: rib.call(c.x, c.y, 0.32, "5ec8ff")
	for i in range(1, 8):
		var fx2 := x0 + i * (x1 - x0) / 8.0; var fz2 := z0 + i * (z1 - z0) / 8.0
		rib.call(fx2, z0, 0.18, "2f86d8"); rib.call(fx2, z1, 0.18, "2f86d8"); rib.call(x0, fz2, 0.18, "2f86d8"); rib.call(x1, fz2, 0.18, "2f86d8")
	for t: float in [0.2, 0.4, 0.6, 0.8]:
		var y := W + (A - W) * t - 0.3; var ax := hx * (1.0 - t); var az := hz * (1.0 - t); var o := 0.25
		glow.push_back([2 * ax, 0.1, 0.1, cx, y, cz - az + o, "2f86d8"]); glow.push_back([2 * ax, 0.1, 0.1, cx, y, cz + az - o, "2f86d8"])
		glow.push_back([0.1, 0.1, 2 * az, cx - ax + o, y, cz, "2f86d8"]); glow.push_back([0.1, 0.1, 2 * az, cx + ax - o, y, cz, "2f86d8"])
	var n := 26   # what stops bullets and jetpacks: rings of boxes stepping up under the faces (each at most a metre below the roof)
	for i in n:
		var t0 := float(i) / n; var t1 := float(i + 1) / n; var oxr := hx * (1 - t0); var ozr := hz * (1 - t0); var ixr := hx * (1 - t1); var izr := hz * (1 - t1)
		var ya := W + (A - W) * t0; var yb := W + (A - W) * t1 + 0.3
		for q in [[-oxr, -ozr, oxr, -izr], [-oxr, izr, oxr, ozr], [-oxr, -izr, -ixr, izr], [ixr, -izr, oxr, izr]]: Phys.add_collider(cx + q[0], ya, cz + q[1], cx + q[2], yb, cz + q[3], "metal")
	# the walls: pilasters every 11.6 m with a light down each (clear of the door), light lines low and high, and three windows onto space
	var HD: Dictionary = DOORS[1]
	for i in range(1, 8):
		var px := x0 + i * (x1 - x0) / 8.0
		for q in [[z0, 1.0], [z1, -1.0]]:
			var z: float = q[0]; var s2: float = q[1]
			if s2 < 0 and px > float(HD.x0) - 2.5 and px < float(HD.x1) + 2.5: continue   # clear of the door
			box.call(px - 0.55, 0.0, z + (0.0 if s2 > 0 else -0.55), px + 0.55, W, z + (0.55 if s2 > 0 else 0.0), "2a2f3a"); glow.push_back([0.08, W - 1.0, 0.04, px, W / 2, z + s2 * 0.57, "3a9cff"])
	for i in range(1, 8):
		var pz := z0 + i * (z1 - z0) / 8.0
		for q in [[x0, 1.0], [x1, -1.0]]:
			var x: float = q[0]; var s2: float = q[1]
			box.call(x + (0.0 if s2 > 0 else -0.55), 0.0, pz - 0.55, x + (0.55 if s2 > 0 else 0.0), W, pz + 0.55, "2a2f3a"); glow.push_back([0.04, W - 1.0, 0.08, x + s2 * 0.57, W / 2, pz, "3a9cff"])
	for y: float in [2.4, W - 1.2]:
		glow.push_back([x1 - x0, 0.1, 0.04, cx, y, z0 + 0.04, "3a9cff"]); glow.push_back([0.04, 0.1, z1 - z0, x0 + 0.04, y, cz, "3a9cff"]); glow.push_back([0.04, 0.1, z1 - z0, x1 - 0.04, y, cz, "3a9cff"])
		if y > 7.0: glow.push_back([x1 - x0, 0.1, 0.04, cx, y, z1 - 0.04, "3a9cff"])
		else: glow.push_back([float(HD.x0) - x0, 0.1, 0.04, (x0 + float(HD.x0)) / 2, y, z1 - 0.04, "3a9cff"]); glow.push_back([x1 - float(HD.x1), 0.1, 0.04, (float(HD.x1) + x1) / 2, y, z1 - 0.04, "3a9cff"])
	for q in [[46.0, 10.0, cx, 11.0, z0 + 0.03, 0.0, 0.4, "HallWindow"], [40.0, 7.0, x0 + 0.03, 10.5, cz, PI / 2, 0.75, "HallWindowW"], [40.0, 7.0, x1 - 0.03, 10.5, cz, -PI / 2, 0.2, "HallWindowE"]]:
		var wm := MeshInstance3D.new(); wm.name = q[7]; var wq := QuadMesh.new(); wq.size = Vector2(q[0], q[1]); wm.mesh = wq; var wmat := Gfx.unlit(Color.WHITE); wmat.albedo_texture = space_tex(q[6])
		wm.material_override = wmat; wm.position = Vector3(q[2], q[3], q[4]); wm.rotation.y = q[5]; G.add_child(wm)
	solid.push_back([46.4, 0.4, 0.2, cx, 5.9, z0 + 0.1, "2a2f3a"]); solid.push_back([46.4, 0.4, 0.2, cx, 16.1, z0 + 0.1, "2a2f3a"])
	for x: float in [x0 + 0.1, x1 - 0.1]: solid.push_back([0.2, 0.4, 40.4, x, 6.9, cz, "2a2f3a"]); solid.push_back([0.2, 0.4, 40.4, x, 14.1, cz, "2a2f3a"])
	# cargo along the walkway, tall enough to hide behind from the boss's laser: [x, z, its width across x, across z], its heights and
	# colours its own numbers
	var CR := World.Rng.new(5160)
	for q in [[23.9, -117.5, 2.6, 5.2], [23.1, -132.5, 2.6, 5.2], [23.9, -160.5, 2.6, 5.2], [23.1, -175.5, 2.6, 5.2], [109.1, -117.5, 2.6, 5.2], [109.9, -132.5, 2.6, 5.2],
			[109.1, -160.5, 2.6, 5.2], [109.9, -175.5, 2.6, 5.2], [44.5, -189.1, 5.2, 2.6], [88.5, -189.1, 5.2, 2.6], [36.5, -103.9, 5.2, 2.6], [102.5, -103.9, 5.2, 2.6]]:
		var h2 := CR.rng(5.0, 5.8); var c2: String = ["4b5568", "5a4a3a", "3e5a52", "5a3e44", "41495c"][int(floor(CR.next() * 5))]
		box.call(q[0] - q[2] / 2, 0.0, q[1] - q[3] / 2, q[0] + q[2] / 2, h2, q[1] + q[3] / 2, c2); solid.push_back([q[2] + 0.06, 0.18, q[3] + 0.06, q[0], h2 * 0.36, q[1], "e8b040"]); solid.push_back([q[2] + 0.06, 0.18, q[3] + 0.06, q[0], h2 * 0.86, q[1], "e8b040"])
		solid.push_back([q[2] + 0.04, 0.08, q[3] + 0.04, q[0], h2 * 0.5, q[1], "1c2028"])
	# lamps: round the walkway, over each landing, at the bottom, and on top of the inner pillars
	var L1: Dictionary = steps[PYR_PER - 1]; var L2: Dictionary = steps[2 * PYR_PER - 1]; var L3: Dictionary = steps[3 * PYR_PER - 1]
	var m1 := Vector2(L1.ax - L1.w / 2.0, L1.az - L1.w / 2.0); var m2 := Vector2(L2.ax - L2.w / 2.0, L2.az - L2.w / 2.0); var m3 := Vector2(L3.ax - L3.w / 2.0, L3.az - L3.w / 2.0)
	var y1l: float = L1.y + 4.0; var y2l: float = L2.y + 4.0; var y3l: float = L3.y + 4.0
	for q in [[24.5, 12.0, -111.5], [24.5, 12.0, -146.5], [24.5, 12.0, -181.5], [108.5, 12.0, -111.5], [108.5, 12.0, -146.5], [108.5, 12.0, -181.5], [66.5, 12.0, -189.5], [90.5, 12.0, -103.5],
			[cx, y1l, cz - m1.y], [cx, y1l, cz + m1.y], [cx - m1.x, y1l, cz], [cx + m1.x, y1l, cz],
			[cx - m2.x * 0.7, y2l, cz - m2.y * 0.7], [cx + m2.x * 0.7, y2l, cz - m2.y * 0.7], [cx - m2.x * 0.7, y2l, cz + m2.y * 0.7], [cx + m2.x * 0.7, y2l, cz + m2.y * 0.7],
			[cx, y3l, cz - m3.y], [cx, y3l, cz + m3.y], [cx - m3.x, y3l, cz], [cx + m3.x, y3l, cz], [cx - 7.0, BOT + 4.0, cz - 7.0], [cx + 7.0, BOT + 4.0, cz + 7.0]]:
		w.lamps.push_back({"x": q[0], "y": q[1], "z": q[2]})
	for q in pillars():
		if not q[5]: w.lamps.push_back({"x": q[0], "y": float(q[4]) + 1.4, "z": q[1]})
	# eight hatches, shut and dark (until 1.77.0 the nearest opened for 응애 to get away through, spared; now they stay shut in a fight);
	# opened, two leaves slide apart over a red glow, and a column of red light stands up out of it, bright at the floor and gone by
	# head height (both shown as they are, without tone mapping)
	var ex := Gfx.exposure(float(S.get("exposure", 1.15)))
	var lid_mat := Gfx.std(World.lin("2a2f38"), 0.45, 0.7); var lid_mesh := Gfx.box(Vector3(1.2, 0.06, 2.4)); var shaft_mat := Gfx.untoned(Color.WHITE, shaft_tex(), ex, 0.9, true, true)
	for q in HATCHES:
		var hy: float = q[2]
		glow.push_back([2.7, 0.01, 0.14, q[0], hy + 0.011, q[1] - 1.28, "e8b040"]); glow.push_back([2.7, 0.01, 0.14, q[0], hy + 0.011, q[1] + 1.28, "e8b040"])
		glow.push_back([0.14, 0.01, 2.7, q[0] - 1.28, hy + 0.011, q[1], "e8b040"]); glow.push_back([0.14, 0.01, 2.7, q[0] + 1.28, hy + 0.011, q[1], "e8b040"])
		var la := MeshInstance3D.new(); la.mesh = lid_mesh; la.material_override = lid_mat; la.position = Vector3(q[0] - 0.6, hy + 0.035, q[1]); G.add_child(la)
		var lb2 := MeshInstance3D.new(); lb2.mesh = lid_mesh; lb2.material_override = lid_mat; lb2.position = Vector3(q[0] + 0.6, hy + 0.035, q[1]); G.add_child(lb2)
		var gq := MeshInstance3D.new(); var gp := PlaneMesh.new(); gp.size = Vector2(2.3, 2.3); gq.mesh = gp; gq.material_override = Gfx.untoned(Color("ff4a1e"), null, ex, 0.9); gq.position = Vector3(q[0], hy + 0.012, q[1]); gq.visible = false; G.add_child(gq)
		var sh := MeshInstance3D.new(); var scyl := CylinderMesh.new(); scyl.top_radius = 1.15; scyl.bottom_radius = 1.25; scyl.height = 3.4; scyl.radial_segments = 16; scyl.rings = 0; scyl.cap_top = false; scyl.cap_bottom = false
		sh.mesh = scyl; sh.material_override = shaft_mat; sh.position = Vector3(q[0], hy + 1.7, q[1]); sh.visible = false; G.add_child(sh)
		hatches.push_back({"x": q[0], "z": q[1], "y": hy, "a": la, "b": lb2, "glow": gq, "shaft": sh, "open": false, "k": 0.0})
	MoonShadow.no_receive(hatches[0].a)

## a ring of light R0 round, lying flat over the reactor at height y, with n lamps on it so you see it turn
func _light_ring(G: Node3D, R0: float, y: float, n: int) -> Node3D:
	var m := MeshInstance3D.new(); var tor := TorusMesh.new(); tor.inner_radius = R0 - 0.2; tor.outer_radius = R0 + 0.2; tor.rings = 64; tor.ring_segments = 6; m.mesh = tor
	m.material_override = Gfx.unlit(World.lin("4fb8ff")); m.position = Vector3(HALL_C.x, y, HALL_C.y); G.add_child(m)
	var lamp_mesh := Gfx.box(Vector3(0.7, 0.7, 0.7)); var lamp_mat := Gfx.unlit(World.lin("e8f6ff"))
	for i in n:
		var a := (float(i) / n) * TAU; var l := MeshInstance3D.new(); l.mesh = lamp_mesh; l.material_override = lamp_mat; l.position = Vector3(cos(a) * R0, 0.0, sin(a) * R0); m.add_child(l)
	return m

func _wall(pass_: int, d: int, a: int, c: Dictionary, GX: float, GZ: float, CS: float, T: float) -> Array:
	if pass_ == 0:
		var zb := GZ + (a if d < 0 else a + 1) * CS
		return [GX + c.b0 * CS, c.y0, zb - T if d < 0 else zb, GX + c.b1 * CS, c.y1 + 0.4, zb if d < 0 else zb + T]
	var xb := GX + (a if d < 0 else a + 1) * CS
	return [xb - T if d < 0 else xb, c.y0, GZ + c.b0 * CS, xb if d < 0 else xb + T, c.y1 + 0.4, GZ + c.b1 * CS]

## who is on board for the part played: 4-1 the corridor's hundred (seventy until 1.78.0), 4-2 the queen bee and her escort in the control room, 4-3 the
## boss drone over the hall, its eight patrols and the hall's twenty buried mines
func populate(put: Callable, SR: World.Rng, boss_opts: Dictionary) -> void:
	match part:
		"corr": _populate_41(put, SR)
		"bridge":
			var bee = put.call("gdrone", {"x": BEE_AT.x, "z": BEE_AT.z, "y": BEE_AT.y}, {"scale": 1.25, "yaw": -PI / 2})
			if bee != null: bee.sealed = true; _escort(put, bee)
		"hall":
			var bo := {"boss": true, "yaw": 0.0}; bo.merge(boss_opts, true)
			var boss = put.call("mite", {"x": BOSS_AT.x, "z": BOSS_AT.z, "y": BOSS_AT.y}, bo)
			if boss != null: boss.sealed = true; enemies.robots._mite().pose(boss)   # (its legs on the floor before it is ever seen)
			for q in HALL_BEATS:   # (sealed in with the boss)
				var e2 = put.call("patrol", {"x": q[0], "z": q[1], "y": q[4]}, {"yaw": atan2(q[2] - q[0], q[3] - q[1])}); var wt2 := SR.rng(0, 2)
				if e2 != null: e2.k.wp = [Vector2(q[0], q[1]), Vector2(q[2], q[3])]; e2.k.wi = 1; e2.k.waitT = wt2; e2.sealed = true
			var HR: Array = ROOMS[2]
			_mines(put, SR, 20, HR[0] + 1.5, HR[2] - 1.5, HR[1] + 1.5, HR[3] - 1.5)

## 4-2 (the owner's wishes, 1.29.0 and 1.31.0): the queen bee's escort, sealed in with her: ten little drones (드론 A) in a swarm about
## her (Robots._swarm: each with a place of its own in a shell round her, none on the side toward the door, so that from the door you
## see her), and five drone bees (수컷벌 드론, archers) in an arc between her and the door, higher up. They fall with her (from_bee:
## no pay then, but counted), so her death clears 4-2
const ESCORT_N := 10

## 4-2's three crates up on the gallery (1.32.0, the owner's): one on each of its runs, the north, the south and the one before
## the windows, each by the railing, so the way along the wall past its consoles stays clear: [x, z, y]
static func gallery_crates() -> Array:
	var BR := BRIDGE
	return [[79.0, BR.z1 - 3.6, BR.gy], [81.0, BR.z0 + 3.6, BR.gy], [BR.winX + 1.4, -58.0, BR.gy]]

## 4-2's four crates on the stairs (the owner's, 1.31.0): two on each, each across a pair of steps (the lower one built up under it),
## one by the wall low down and one toward the open side higher up, so that you climb past them: [x, z, its floor's height, the
## lower of its two steps]
static func stair_crates() -> Array:
	var BR := BRIDGE; var run: float = (BR.stairHi - BR.stairLo) / BR.steps; var out := []
	for q in [[4, BR.z1 - 1.0], [11, BR.z1 - 3.6], [6, BR.z0 + 1.0], [12, BR.z0 + 3.6]]:
		var k: int = q[0]; out.push_back([BR.stairLo + k * run, float(q[1]), (k + 1) * BR.gy / BR.steps, k])
	return out
func _escort(put: Callable, q) -> void:
	var ER := World.Rng.new(4290); var c: Vector3 = q.pos; var SW: Dictionary = Robots.SWARM
	for i in ESCORT_N:
		var a := deg_to_rad(220.0 + (float(i) + 0.5) / ESCORT_N * 280.0 + ER.rng(-6.0, 6.0))   # (west, toward the door, is a = 180°)
		var b := ER.rng(-0.4, 0.45); var r: float = lerpf(float(SW.r[0]), float(SW.r[1]), float(i % 4) / 3.0)
		var at := c + Vector3(cos(a) * cos(b), sin(b), sin(a) * cos(b)) * r
		var d = put.call("droneA", {"x": at.x, "z": at.z, "y": at.y}, {"yaw": -PI / 2})
		if d != null: d.sealed = true; d.from_bee = true; d.k.swarm = {"r": r, "a": a, "b": b, "w": (0.55 + ER.rng(0.0, 0.35)) * (-1.0 if i % 3 == 0 else 1.0)}
	for i in 5:
		var m = put.call("mbee", {"x": c.x - 7.2 + absf(i - 2.0) * 1.1, "z": c.z - (i - 2.0) * 3.4, "y": 8.8 + ER.rng(-0.3, 0.4)}, {"yaw": -PI / 2})
		if m != null: m.sealed = true; m.from_bee = true

## 4-1's hundred along the ┌ corridor (the stage table's 100: 1.78.0, the owner's "4-1 난이도를 좀 높여"; seventy until then, as
## many of each kind as the corridor had always had). Twenty cameras high on its walls: six up the west leg on alternate walls, one
## at its top looking back down it, one in the turn looking along the east leg, ten along that on alternate walls and two facing
## the last two of those over the last stretch to the control room's door. Eighteen patrols: walking beats in two lanes clear of
## the barricades, six up the west leg and eight along the east, and four standing guard before the door, looking down the
## corridor. Thirty-six drones over it (twelve up the west leg, sixteen along the east, eight over the last stretch). Twenty-six
## spider mines: twelve buried behind barricades, in the strip between a barricade and its wall where the barricade hides them
## from the corridor (one barricade, picked at random, has none), fourteen out on the open floor (five up the west leg, five along
## the east, four on the last stretch). Since 1.78.0 the stage is cleared at the door too (_reach_bridge): its guard and the last
## stretch's cameras, drones and mines are what stand before it. Nothing within a dozen metres of the airlock
func _populate_41(put: Callable, SR: World.Rng) -> void:
	var V: Array = ROOMS[LEG_W]; var E: Array = ROOMS[LEG_E]; var vx: float = (V[0] + V[2]) / 2.0; var ez: float = (E[1] + E[3]) / 2.0
	for i in 6:
		var west := i % 2 == 0; put.call("cctv", {"x": V[0] + 0.45 if west else V[2] - 0.45, "z": 6.0 - i * 12.0, "y": 5.55}, {"yaw": PI / 2 if west else -PI / 2})
	put.call("cctv", {"x": vx, "z": E[1] + 0.45, "y": 5.55}, {"yaw": 0.0})
	put.call("cctv", {"x": V[0] + 0.45, "z": ez, "y": 5.55}, {"yaw": PI / 2})
	for i in 10:
		var north := i % 2 == 0; put.call("cctv", {"x": -30.0 + i * 9.5, "z": E[1] + 0.45 if north else E[3] - 0.45, "y": 5.55}, {"yaw": 0.0 if north else PI})
	for cx: float in [46.0, 55.5]:   # (the last stretch's pair: on the other wall from those two of the ten)
		var north2 := cx > 50.0; put.call("cctv", {"x": cx, "z": E[1] + 0.45 if north2 else E[3] - 0.45, "y": 5.55}, {"yaw": 0.0 if north2 else PI})
	for i in 6:
		var lx: float = vx - 1.85 if i % 2 == 0 else vx + 1.85; var z0 := 10.0 - i * 12.0; var z1 := z0 - SR.rng(7, 10); var pz := z0 - SR.rng(0.5, 2)
		var e = put.call("patrol", {"x": lx, "z": pz}, {"yaw": PI}); var wt := SR.rng(0, 2)
		if e != null: e.k.wp = [Vector2(lx, z0), Vector2(lx, z1)]; e.k.wi = 1; e.k.waitT = wt
	for i in 8:
		var lz: float = ez - 2.1 if i % 2 == 0 else ez + 2.1; var x0 := -32.0 + i * 10.0; var x1 := minf(54.0, x0 + SR.rng(7, 10)); var px := x0 + SR.rng(0.5, 2)
		var e2 = put.call("patrol", {"x": px, "z": lz}, {"yaw": PI / 2}); var wt2 := SR.rng(0, 2)
		if e2 != null: e2.k.wp = [Vector2(x0, lz), Vector2(x1, lz)]; e2.k.wi = 1; e2.k.waitT = wt2
	for g: Vector2 in [Vector2(50.5, -66.6), Vector2(50.5, -63.4), Vector2(53.6, -68.0), Vector2(53.6, -62.0)]:   # the door's guard (no beat: it stands)
		put.call("patrol", {"x": g.x, "z": g.y}, {"yaw": -PI / 2})
	for i in 36:
		var dx: float; var dz: float
		if i < 12: dz = 8.0 - i * 6.0 + SR.rng(-1.5, 1.5); dx = SR.rng(V[0] + 2.0, V[2] - 2.0)
		elif i < 28: dx = -30.0 + (i - 12) * 5.0 + SR.rng(-1.5, 1.5); dz = SR.rng(E[1] + 2.0, E[3] - 2.0)
		else: dx = SR.rng(44.0, 55.0); dz = SR.rng(E[1] + 2.0, E[3] - 2.0)
		var dy := SR.rng(3, 4.6); var dyaw := SR.rng(0, TAU)
		put.call("droneA", {"x": dx, "z": dz, "y": dy}, {"yaw": dyaw})
	var spare := mini(int(SR.rng(0, BARS_41.size())), BARS_41.size() - 1); var laid: Array[Vector2] = []
	for b in BARS_41.size():
		if b == spare: continue
		var at := behind_bar(b, SR.rng(-0.6, 0.6)); var myaw := SR.rng(0, TAU)
		_bury(put.call("mine", {"x": at.x, "z": at.y, "y": -0.16}, {"yaw": myaw}), b); laid.push_back(at)
	# out on the open floor, in three stretches (x0, x1, z0, z1, how many): none within 18 m of the airlock, nor 6 m of the door,
	# nor by a barricade, nor within 5 m of another
	for sp: Array in [[V[0], V[2], V[1], V[3], 5], [E[0], OPEN_41, E[1], E[3], 5], [OPEN_41, DOORS[0].x - 6.0, E[1], E[3], 4]]:
		var n := 0; var tries := 0
		while n < int(sp[4]) and tries < 600:
			tries += 1
			var x := SR.rng(float(sp[0]) + 1.5, float(sp[1]) - 1.5); var z := SR.rng(float(sp[2]) + 1.5, float(sp[3]) - 1.5)
			if Vector2(x - START.x, z - START.z).length() < 18.0 or x > DOORS[0].x - 6.0 or Phys.collide_at(x, 0.05, z, 1.6, 0.6) != null: continue
			if laid.any(func(m: Vector2) -> bool: return m.distance_to(Vector2(x, z)) < 5.0): continue
			var myaw2 := SR.rng(0, TAU)
			_bury(put.call("mine", {"x": x, "z": z, "y": -0.16}, {"yaw": myaw2}), -1); laid.push_back(Vector2(x, z)); n += 1

## a mine put down buried, on the floor (cover: the barricade it lies behind, -1 out in the open)
func _bury(e, cover: int) -> void:
	if e != null: e.bs = "hidden"; e.k.baseY = 0.0; e.k.cover = cover

## spider mines, buried: n of them in that stretch of the hall, a few metres apart, only on flat floor (its walkway, its first two
## landings), none by a hatch nor where one wakes as a door lets you in, nor down where 응애's giant robot walks (MITE_YARD: the bottom of the pit and the steps round it)
func _mines(put: Callable, SR: World.Rng, n: int, x0: float, x1: float, z0: float, z1: float) -> void:
	var i := 0; var tries := 0; var mines: Array[Vector2] = []
	while i < n and tries < 900:
		tries += 1; var x := SR.rng(x0, x1); var z := SR.rng(z0, z1); var y := Phys.ground_at(x, 1, z, 0.05); var flat := true
		for o in [[0.8, 0.0], [-0.8, 0.0], [0.0, 0.8], [0.0, -0.8]]:
			if absf(Phys.ground_at(x + o[0], 1, z + o[1], 0.05) - y) > 0.01: flat = false; break
		if not flat or Phys.collide_at(x, y + 0.05, z, 0.5, 0.6) != null: continue
		var near := false
		for mq: Vector2 in mines:
			if Vector2(mq.x - x, mq.y - z).length() < 3.0: near = true; break
		if near: continue
		if absf(x - HALL_C.x) < MITE_YARD and absf(z - HALL_C.y) < MITE_YARD: continue   # (none where 응애's giant robot walks: 1.39.0)
		var bad := false
		for hq in HATCHES:
			if Vector2(hq[0] - x, hq[1] - z).length() < 2.2: bad = true
		for D: Dictionary in DOORS:   # (1.57.0: out of a mine's sight from where a door lets you in, 2.4 m inside it; until then 6 m,
			# and with the hall's door moved under the stair one lay where it woke as you came in)
			if door_mid(D).distance_to(Vector2(x, z)) < float(Robots.ROBOTS.mine.sight) + 3.0: bad = true
		if bad: continue
		var myaw := SR.rng(0, TAU)
		var e3 = put.call("mine", {"x": x, "z": z, "y": y - 0.16}, {"yaw": myaw})
		if e3 != null: e3.bs = "hidden"; e3.k.baseY = y
		mines.push_back(Vector2(x, z)); i += 1

func drone(D: Dictionary):
	for o in enemies.list:
		if o.alive and o.type == D.who: return o
	return null

## you stand against a door from outside: a short look at what waits inside (the cutscene), then you are put just inside and the door
## shuts and locks behind you until the thing in there is dead
func enter(D: Dictionary) -> void:
	var e = drone(D)
	if e == null: D.mode = "open"; return   # nothing left in there: just a door
	Snd.play("clank", 1.0, Vector3(D.x, 2, D.z))
	if on_cut.is_valid(): D.mode = "cut"; on_cut.call(D, e, func() -> void: lock_in(D)); return
	lock_in(D)

func lock_in(D: Dictionary) -> void:
	var e = drone(D); var m := door_mid(D); var inw := door_in(D); var side := Vector2(inw.y, inw.x)
	# nobody follows you in: anything standing in the doorway goes back out the way you came
	for o in enemies.list:
		if not o.alive or o == e or o.fly: continue
		var rel := Vector2(o.pos.x, o.pos.z) - m
		if absf(rel.dot(side)) >= 6.0: continue
		var inside := rel.dot(inw); var keep := side * rel.dot(side)
		if inside > -0.6 and inside < 0.6: var p := m - inw * 2.5 + keep; o.pos.x = p.x; o.pos.z = p.y
		elif inside >= 0.6 and inside < 4.0: var p2 := m + inw * 5.0 + keep; o.pos.x = p2.x; o.pos.z = p2.y
	var you := m + inw * 2.4
	player.pos = Vector3(you.x, 0, you.y); player.vel = Vector3.ZERO; player.yaw = atan2(-inw.x, -inw.y); player.pitch = 0.0
	D.mode = "locked"
	if e != null: e.sealed = false; enemies.alarm(e)
	var here := room_at(player.pos.x, player.pos.z)
	for o in enemies.list:
		if o.alive and o.sealed and room_at(o.pos.x, o.pos.z) == here: o.sealed = false   # the hall's patrols too
	game.say_banner("문이 잠겼습니다", "여왕벌드론을 쓰러뜨려야 문이 열립니다" if D.room == "bridge" else "응애의 거대 로봇이 깨어납니다 · 다리로 바닥을 내려찍으면 충격파가 바닥을 따라 퍼집니다 · 고리가 다가오면 점프로 넘으세요", 3.0)

## the thing behind a door is dead: that door opens for good. The gold bee down, the main hall's key comes off the console with it
## (and 4-2 is cleared: Game.on_kill)
func on_down(e) -> void:
	for D in doors:
		if D.who == e.type:
			D.mode = "open"; Snd.play("clank", 1.0, Vector3(D.x, 2, D.z))
			if D.room == "bridge" and not key:
				key = true; key_obj.visible = false; Snd.play("pickup_ammo"); game.say_feed("메인홀 열쇠 획득 · 스테이지 4-3의 문이 열립니다")

func _slide(D: Dictionary) -> void:
	var w := door_half(D); var k: float = D.open * D.open * (3.0 - 2.0 * D.open); var m := door_mid(D)   # (each leaf all the way into the wall)
	if str(D.get("ax", "x")) == "x": (D.a as Node3D).position.z = m.y - k * w; (D.b as Node3D).position.z = m.y + k * w
	else: (D.a as Node3D).position.x = m.x - k * w; (D.b as Node3D).position.x = m.x + k * w

## one of the floor's hatches slides open, or shut again (응애 got away through the nearest one when spared, 1.39.0 to 1.76.1; since
## 1.77.0 it comes to your side instead, the owner's, and nothing in a fight opens them: they stay shut in the hall's floor)
func open_hatch(i: int) -> void:
	var Hh: Dictionary = hatches[i]
	if not Hh.open: Hh.open = true; Snd.play("clank", 1.0, Vector3(Hh.x, Hh.y + 0.5, Hh.z))
func shut_hatch(i: int) -> void:
	var Hh: Dictionary = hatches[i]
	if Hh.open: Hh.open = false; Snd.play("clank", 1.0, Vector3(Hh.x, Hh.y + 0.5, Hh.z))

## 응애's giant robot blows up against the gravity device (1.39.0, the owner's story): the device goes out, its light column dies
## down to a red glow, its two rings come loose, the red lights high on the walls start to turn, and the hall floats
func break_gravity() -> void:
	if gravity_broken: return
	gravity_broken = true; zero_g = true; grav = 0.0; grav_t = 0.0
	var c := Vector3(REACTOR.x, REACTOR.base + 1.5, REACTOR.z)
	if fx:
		fx.explode(c, true); fx.explode(c + Vector3(0, 6, 0), true); fx.explode(c + Vector3(0, 14, 0), false)
		fx.sparks(c + Vector3(0, 3, 0), 40, [1.0, 0.55, 0.3], 9.0); fx.chunks(c + Vector3(0, 2, 0), 18, 0.4, "metal")
	Snd.play("boom", 1.0, c); Snd.play("mite_gravity"); Snd.play("alarm")
	# (you lift off the floor; a jetpack still lit flies on, now every way at will, Player.JET_ZG: until 1.57.0 it went out here)
	if player != null: player.zero_g = true; player.vel.y = maxf(player.vel.y, 1.1)
	if game != null: game.say_banner("중력 유지 장치 파괴", "메인홀이 무중력 상태가 되었습니다", 3.0)

## the fight over: the emergency gravity comes on, softly (grav back up to 1 over GRAV_BACK seconds)
const GRAV_BACK := 3.0
func restore_gravity() -> void:
	if not zero_g: return
	zero_g = false; grav_t = 0.0
	# (down softly, as under a parachute; the jetpack, lit for the hall without gravity, goes out with it: 1.57.0)
	if player != null: player.jet_end("중력이 돌아와 제트백팩이 꺼졌습니다"); player.zero_g = false; player.grav_k = 0.0; player.chute = true; player.vel *= 0.4
	Snd.play("mite_gravity_on")
	if game != null: game.say_banner("비상 중력 장치 작동", "천천히 바닥으로 내려갑니다", 2.6)

## the airlock's inner door: shutting slowly once it is told to (after the opening scene), then held where it is
func anim_door(dt: float) -> void:
	if closing: door_open = maxf(0.0, door_open - dt * 0.9); closing = door_open > 0.0
	if air_door != null: air_door.position.y = 2.25 + door_open * 4.3

func update(dt: float, time: float) -> void:
	anim_door(dt)
	if player != null: player.zero_g = zero_g; player.grav_k = grav if gravity_broken else 1.0   # (4-3: the hall's gravity, gone or coming back)
	# the doors: shut until you stand right against one from outside, and only the door of the part played lets you in (the control
	# room's in 4-2, the hall's in 4-3; in 4-1 neither: there the control room's door is where it is cleared, 1.78.0); the control
	# room's left door opens only as 4-2 ends. Shut, they stop bullets
	key_hint_t -= dt
	for D in doors:
		if D.mode == "shut" and not game.ended:
			var rel := Vector2(player.pos.x, player.pos.z) - door_mid(D); var inw := door_in(D)
			var out := -rel.dot(inw); var along := absf(rel.dot(Vector2(inw.y, inw.x)))   # (how far out from it; how far along it from its middle)
			if out > 0.0 and out < 1.3 and along < door_half(D) - 0.3 and player.pos.y < 2.5:
				if D.get("left", false):
					if key_hint_t <= 0.0: key_hint_t = 3.5; game.say_hint("메인홀로 가는 문은 닫혀 있습니다 · 여왕벌드론을 쓰러뜨리면 열립니다", 3.0); Snd.play("clank", 1.0, Vector3(D.x, 2, D.z))
				elif part == "corr" and D.room == "bridge": _reach_bridge()
				elif D.part != part:
					if key_hint_t <= 0.0: key_hint_t = 3.5; game.say_hint("%s 문은 잠겨 있습니다 · 스테이지 %s에서 들어갑니다" % [D.name, "4-2" if D.part == "bridge" else "4-3"], 3.0); Snd.play("clank", 1.0, Vector3(D.x, 2, D.z))
				else: enter(D)
		var want: bool = D.mode == "open"; var o0: float = D.open
		D.open = clampf(D.open + (dt * 2.6 if want else -dt * 2.4), 0.0, 1.0)
		if D.open > 0.55 and D.col != null: Phys.remove_collider(D.col); D.col = null
		if D.open < 0.45 and D.col == null: D.col = _door_col(D)
		if D.open != o0: _slide(D)
	for Hh in hatches:
		Hh.k = move_toward(float(Hh.k), 1.0 if Hh.open else 0.0, dt * 1.5); (Hh.a as Node3D).position.x = Hh.x - 0.6 - Hh.k * 1.15; (Hh.b as Node3D).position.x = Hh.x + 0.6 + Hh.k * 1.15
		var hon: bool = Hh.k > 0.05; (Hh.glow as Node3D).visible = hon; (Hh.shaft as Node3D).visible = hon
		if hon:
			((Hh.glow as MeshInstance3D).material_override as ShaderMaterial).set_shader_parameter("opacity", 0.75 + 0.2 * sin(time * 8.0 + Hh.x))
			var sy: float = Hh.k * (0.9 + 0.1 * sin(time * 5.0 + Hh.z)); (Hh.shaft as Node3D).scale.y = sy; (Hh.shaft as Node3D).position.y = Hh.y + 1.7 * sy
	if gravity_broken: _wrecked(dt, time)
	elif core_mat: var kk := 0.82 + 0.14 * sin(time * 2.6) + 0.04 * sin(time * 19.0); core_mat.albedo_color = World.lin(Color(0.45 * kk, 0.82 * kk, 1.0 * kk))   # (three.js's colour numbers are linear)
	if ring and not gravity_broken: ring.rotation.y += dt * 0.35
	if ring2 and not gravity_broken: ring2.rotation.y -= dt * 0.6
	if screens_mat: var sk := 0.85 + 0.15 * sin(time * 4.3); screens_mat.albedo_color = World.lin(Color(sk, sk, sk))
	if key_obj != null and key_obj.visible: key_obj.rotation.y += dt * 1.2; Gfx.set_alpha(key_glow.material_override, 0.55 + 0.3 * sin(time * 4.0))

## 4-1: you are at the control room's door at the corridor's end, and the stage is cleared there whatever robots are left (1.78.0,
## the owner's: "적이 남아도 운전실 문 앞까지 가면 클리어"; until then it said the door was 4-2's and only the last robot down
## cleared it, as that still does). Those left go off the board as it is cleared, neither paid for nor counted, and the corridor is
## as empty for the ending's look up it (Cutscene._start_bee_door) as when the last of them is down
func _reach_bridge() -> void:
	game.finish("운전실 문 앞 도착 · ")
	if not game.ended: return
	for o in enemies.list.duplicate():
		if o.alive and o.robot: enemies.vanish(o)

## the gravity device wrecked: its column of light flickering down to a dull red, its rings come loose and tipping, smoke out of
## its foot, the red lights round the walls turning; and the gravity, once the emergency one is on, coming back up softly
func _wrecked(dt: float, time: float) -> void:
	grav_t += dt
	if not zero_g: grav = minf(1.0, grav + dt / GRAV_BACK)
	var fl := 1.0 if grav_t > 2.0 else (0.5 + 0.5 * sin(grav_t * 47.0) * sin(grav_t * 13.0))
	if core_mat: core_mat.albedo_color = World.lin(Color(0.18, 0.02, 0.01).lerp(Color(0.9, 0.3, 0.2), (1.0 - minf(1.0, grav_t / 2.0)) * fl) * (0.75 + 0.25 * sin(time * 3.0)))
	var k := minf(1.0, grav_t / 3.0)
	if ring: ring.rotation.x = lerpf(0.0, 0.32, k); ring.rotation.z = lerpf(0.0, -0.18, k); ring.rotation.y += dt * 0.35 * (1.0 - k)
	if ring2: ring2.rotation.x = lerpf(0.0, -0.5, k); ring2.rotation.z = lerpf(0.0, 0.4, k); ring2.rotation.y -= dt * 0.6 * (1.0 - k)
	var s := maxf(0.0, sin(time * 5.5))
	if strobe_mat: strobe_mat.albedo_color = World.lin(Color(1.0, 0.12, 0.06) * (0.15 + 0.85 * s))
	if roof_mat: roof_mat.set_shader_parameter("dark", 0.3 + 0.5 * s)
	smoke_t -= dt
	if smoke_t <= 0.0 and fx:
		smoke_t = 0.25; fx.puff(Vector3(REACTOR.x + randf_range(-2, 2), REACTOR.base + 1.0 + randf() * 3.0, REACTOR.z + randf_range(-2, 2)), 1, 0.25, 1.2)
		if randf() < 0.4: fx.sparks(Vector3(REACTOR.x, REACTOR.base + randf() * 12.0, REACTOR.z) + Vector3(randf_range(-1.6, 1.6), 0, randf_range(-1.6, 1.6)), 6, [1.0, 0.5, 0.25], 5.0)
