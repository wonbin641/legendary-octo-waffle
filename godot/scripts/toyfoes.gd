class_name ToyFoes
extends RefCounted
## Stage 5's enemies: four kinds of toy, each with its own way of moving and two things only it can do.
##   plastic soldiers: one piece of green or tan plastic, drawn after the owner's photographs and moving as his film has them
##     (ToyArt: 1.44.0). at port arms on their bases until they see you; then they kneel to fire (a green flash at the muzzle),
##     run to another post now and then, throw a grenade; idle, one salutes now and then. still for 2 s they go see-through,
##     blinking out of sight and back every second (aim help reaches half as far, the health bar shows from half as far, never
##     while out of sight); explosions barely shove them. snipers and ambushers on the bed and the desk, and a guard of them
##     about each wind-up unit.
##   action figures: armoured troopers in olive and slate on the high ground (FigureArt: 1.62.0, the owner's photographs), a
##     carbine or a pump water gun each. they jump twice, and coming down from a height they open a parachute out of their
##     pack and glide under it, shooting on the way.
##   wind-up robots (ToyBot: 1.44.0, the owner's film): copper, on two tank treads, on the floor. each drives on its own (at you
##     when you are close and in its sight, ramming; anywhere at random otherwise, and it never stops: it feels its way past
##     walls and furniture and backs out of a corner). the longer one runs the faster it goes, and it cannot turn sharply at
##     speed. once it has seen you its upper body turns to you on its waist: it fires its blaster at you (a green bolt), now and
##     then sends two missiles up out of its back or throws a silver bomb; before, it salutes now and then as it drives. toys
##     near one shoot faster (it shares its battery); broken, its battery bursts in sparks. In the team modes (1.46.0) two a
##     side drive where the match sends them (team_drive) and fight whom it picks for them (team_act), ours in blues.
##   brick figures: the classic block figure of the owner's photograph (BrickArt: 1.64.0), red, blue and yellow, a little
##     toy pistol in its right hand, round the block bridge. stiff-legged they walk, their arms swinging against their legs;
##     standing about before they have seen you, now and then one waves, looks round or nods (the owner's film). they climb
##     straight up walls, shed bricks as they are hurt (a shed brick picked up again heals them, and so does a quiet moment),
##     and put up little brick walls to shoot from behind.
## What a hit and a fall do to each of them to look at (a soldier's helmet and pack knocked off, a brick figure's body
## cracking, a robot's chest cover jumping on its hinge; each kind's own way of falling) is ToyBreak's (scripts/toybreak.gd).

const TOYS := {
	"soldier": {"name": "플라스틱 군인", "hp": 110, "speed": 3.4, "r": 0.35, "h": 1.8, "money": 1000, "sight": 32.0},   # a sniper watches out to 60 m
	"figure": {"name": "액션 피규어", "hp": 140, "speed": 5.2, "r": 0.35, "h": 1.8, "money": 1500, "sight": 36.0},
	"rc": {"name": "태엽·RC 유닛", "hp": 90, "speed": 3.0, "r": 0.6, "h": 2.05, "money": 800, "sight": 26.0},
	"brick": {"name": "조립 블록 피규어", "hp": 160, "speed": 3.0, "r": 0.35, "h": 1.8, "money": 1200, "sight": 30.0},
	# (1.90.0, the owner's guide §6.2) 5-4's living room's nine, nowhere else: LivingFoes and its kinds (scripts/living/)
	"tumbler": {"name": "오뚝이", "hp": 520, "speed": 0.9, "r": 1.5, "h": 3.2, "money": 1600, "sight": 22.0, "mass": 4.0},
	"jackbox": {"name": "깜짝 상자", "hp": 240, "speed": 0.0, "r": 1.25, "h": 2.4, "money": 1300, "sight": 26.0},
	"spintop": {"name": "배틀 팽이", "hp": 130, "speed": 9.0, "r": 0.8, "h": 1.2, "money": 900, "sight": 28.0},
	"origami": {"name": "종이학", "hp": 28, "speed": 7.5, "r": 0.9, "h": 0.8, "money": 300, "sight": 34.0, "fly": true},
	"nutcracker": {"name": "호두까기 인형", "hp": 150, "speed": 2.4, "r": 0.55, "h": 3.4, "money": 1200, "sight": 30.0, "mass": 2.0},   # (its health by its role: KsNutcracker.ROLES)
	"marionette": {"name": "꼭두각시 곡예사", "hp": 170, "speed": 4.0, "r": 0.6, "h": 3.0, "money": 1300, "sight": 30.0, "fly": true},
	"ballerina": {"name": "오르골 발레리나", "hp": 280, "speed": 0.0, "r": 1.4, "h": 4.2, "money": 2000, "sight": 24.0},
	"bubblefrog": {"name": "비눗방울 개구리", "hp": 200, "speed": 3.0, "r": 1.0, "h": 1.6, "money": 1200, "sight": 26.0},
	"matryoshka": {"name": "마트료시카 대모", "hp": 4900, "speed": 1.6, "r": 3.2, "h": 9.0, "money": 2000, "sight": 40.0, "mid": true, "mass": 20.0},
}
const FEET := {"soldier": [-0.4, 0.4, -0.2, 0.52], "figure": [-0.42, 0.42, -0.3, 0.52], "rc": [-0.56, 0.56, -0.66, 0.66], "brick": [-0.42, 0.42, -0.22, 0.5],
	"tumbler": [-1.1, 1.1, -1.1, 1.1], "jackbox": [-1.2, 1.2, -1.2, 1.2], "spintop": [-0.3, 0.3, -0.3, 0.3], "origami": [-0.2, 0.2, -0.2, 0.2],
	"nutcracker": [-0.55, 0.55, -0.4, 0.6], "marionette": [-0.3, 0.3, -0.3, 0.3], "ballerina": [-1.4, 1.4, -1.0, 1.0],
	"bubblefrog": [-0.8, 0.8, -1.1, 1.1], "matryoshka": [-3.0, 3.0, -3.0, 3.0]}
const CAMO_AFTER := 2.0      # seconds a soldier must keep still before it fades
const CAMO_ALPHA := 0.0       # ...out of sight for a second, back for a second, while it keeps still
const CAMO_BLINK := 1.0
const RC_TOP := 14.0         # a wound-up car's top speed
const RC_WANDER := 6.0       # ...and how fast it goes driving about at random
const RC_ACCEL := 3.2
const RC_LOOK := 0.6         # (1.35.0) how far ahead its feelers reach: this many seconds of its speed, and never under 3 m
const RC_REV := 3.0          # backing out of a wall or a corner: how fast it goes back...
const RC_REV_T := 1.0        # ...and for how long
const SHARE_R := 8.0         # how far a car's battery reaches
const SHARE_MUL := 1.4       # ...and how much faster toys near it shoot
const SPARK_R := 3.5
const SPARK_DMG := 25.0
const WALL_MAX := 12
# a plastic soldier's ways (1.44.0, the owner's film)
const ACT_BLEND := 0.2       # seconds from one pose to the next
const NEAR := 8.0            # nearer than this he is drawn at his finest (on a computer); out to FAR a little coarser, past it as one mesh
const SALUTE_T := 1.6        # an idle salute's length...
const SALUTE_GAP := Vector2(9.0, 18.0)   # ...and the time between two
const NADE_T := 1.0          # a grenade's throw, from the wind-up to the follow-through
const NADE_GAP := Vector2(8.0, 14.0)     # ...between two (a trooper only)
const NADE_NEAR := 7.0; const NADE_FAR := 24.0   # ...how far off you are for one
const NADE_DMG := 30.0; const NADE_R := 3.2
const FLASH := Color(0.45, 1.0, 0.35, 0.95)   # the muzzle's flash: green, as the film's
# a wind-up robot's ways (1.44.0, the owner's film)
const GUN_R := 30.0          # it fires its blaster at you this far off...
const BOLT_V := 42.0; const BOLT_DMG := 6.0   # ...a green bolt, three or four at a time
const POD_T := 1.3           # sending its two missiles up out of its back, from bracing to looking up after them...
const POD_GAP := Vector2(9.0, 13.0)       # ...between two such
const POD_NEAR := 8.0; const POD_FAR := 28.0   # ...how far off you are for them
const POD_DMG := 15.0; const POD_R := 2.4      # (each one's)
const BOMB_T := 1.1          # its silver bomb's throw, from the wind-up to the follow-through
const BOMB_GAP := Vector2(10.0, 15.0)
const BOMB_NEAR := 6.0; const BOMB_FAR := 18.0
const BOMB_DMG := 25.0; const BOMB_R := 3.0
const WAIST := 3.0           # how fast its upper body turns on its waist (radians a second)...
const WAIST_MAX := 2.4       # ...and how far round, either way
const KEY_HIT := Vector3(0.0, 1.18, -0.52)   # its key's hit sphere (its upper body not turned)
const TEAM_BRAKE := 8.0      # (the team modes) how fast it sheds speed it is not to have (m/s a second): it slows quicker than it gathers
const STEAM := Color(0.93, 0.95, 0.97, 0.62)
# an action figure's ways (1.62.0, the owner's photographs and films: FigureArt)
const FIG_GUNS := ["smg", "shotgun"]   # its carbine, or its pump water gun
const CHUTE_OPEN := 0.45     # seconds its parachute takes to open out of its pack...
const CHUTE_FOLD := 0.3      # ...and to go back into it on the ground
const FIG_EYE := 1.62        # its visor over its feet, standing
# a brick figure's ways (1.64.0, the owner's photograph and films: BrickArt)
const BLK_STRIDE := 5.0      # its stride's phase (radians) for every metre it walks: short stiff steps, quick
const BLK_EYE := 1.55        # its eyes over its feet
const IDLE_GAP := Vector2(5.0, 12.0)   # standing about before it has seen you: a wave, a look round or a nod, this often

var en: Enemies
var player: Player
var game = null
var world: World
var fx: Fx = null
var proj: Proj
var tm = null            # the team modes' ToyMatch (null in the sweep: the toys play as above)
var bricks: Array = []   # shed brick parts lying about: {n, pos, t}
var walls: Array = []    # the little brick walls: crate-like records in world.crates
var brk: ToyBreak        # what a hit and a fall do to a toy, and the pieces left lying about (scripts/toybreak.gd)
var arng := RandomNumberGenerator.new()   # (the soldiers' salutes and grenades: their own draws, not the game's)
var brng := RandomNumberGenerator.new()   # (the brick figures' waves, looks and nods: theirs, neither the game's nor the soldiers')

func _init() -> void:
	brk = ToyBreak.new(); brk.tf = self

func rnd(a: float, b: float) -> float: return randf_range(a, b)

func clear() -> void:
	for b in bricks:
		if is_instance_valid(b.n): (b.n as Node3D).queue_free()
	for c in walls:
		if is_instance_valid(c.node): (c.node as Node3D).queue_free()
	bricks.clear(); walls.clear(); brk.clear(); arng.seed = 1044; brng.seed = 1064
	LivingFoes.clear()   # (1.90.0: the living room's shots, flocks, squads and traps)

# ---- the parts a hit can knock off: each body is made with or without them (a mesh for each, made once) ----
# (a plastic soldier is ToyArt's: scripts/toyart.gd)
## (a wind-up robot is ToyBot's: scripts/toybot.gd; an action figure FigureArt's, scripts/figureart.gd; a brick figure
## BrickArt's, scripts/brickart.gd)

func _node(parent: Node3D, at: Vector3, parts: Array, key: String, mat: Material = null) -> Node3D:
	var n := Node3D.new(); n.position = at; parent.add_child(n)
	var mi := MeshInstance3D.new(); mi.mesh = en._box_mesh(key, parts); mi.material_override = mat if mat != null else en._mat; n.add_child(mi); return n

func _hpart(o: Vector3, r: float, mult := 1.0, weak := false) -> Dictionary: return {"o": o, "r": r, "mult": mult, "weak": weak, "bomb": false}

## the two sides of a team match wear their side's colour, whatever kind of toy they are: theirs reds, ours blues (the
## sweep's toys keep the colours they came in). What stays its own: skin, a block person's yellow head and hands and dark
## legs, wheels, windows, guns
const THEIRS := {"soldier": ["c62828", "941c1c"], "suit": ["d62828", "9e1b32", "e04a3a", "b3202a"], "trim": ["6d0f16", "ef5350", "7a1016", "ff6b5e"], "car": ["e63946", "c1121f", "ef5350", "a4161a"],
	"fig": "5c2624_a8343a"}   # (an action figure's suit and plates: FigureArt.TINT's form)
const OURS := {"soldier": ["203f8a", "2f5cc0"], "suit": ["1d4ed8", "1e3a8a", "3b82f6", "2563eb"], "trim": ["0f2a6b", "60a5fa", "132f7a", "93c5fd"], "car": ["3d7dca", "1d4ed8", "5b9bf0", "1e40af"],
	"fig": "25304c_3a62c4"}
static func side_of(opts: Dictionary) -> Dictionary:
	var s := str(opts.get("side", ""))
	return THEIRS if s == "them" else (OURS if s == "us" else {})

func build(e: Enemies.Foe, type: String, opts: Dictionary) -> void:
	if LivingFoes.owns(type): LivingFoes.build(self, e, type, opts); return   # (1.90.0: the living room's nine)
	e.toy = true; e.g = Node3D.new(); e.g.rotation_order = EULER_ORDER_YXZ; en.add_child(e.g)
	var role: String = opts.get("role", "")
	e.k = {"role": role, "still": 0.0, "reveal": 0.0, "post": Vector3.ZERO, "move_t": 0.0, "jumps": 0, "glide": false, "v": 0.0, "heading": 0.0, "quiet": 9.0, "shed": 0, "wall_cd": rnd(4, 9), "climb": false, "back_t": 0.0}
	var human := [_hpart(Vector3(0, 1.72, 0.01), 0.15, 1.0, true), _hpart(Vector3(0, 1.3, 0), 0.3), _hpart(Vector3(0, 0.95, 0), 0.22, 0.9), _hpart(Vector3(0, 0.48, 0), 0.24, 0.7)]
	var side := side_of(opts); var ti := int(opts.get("tint", 0))
	match type:
		"soldier":   # one colour all over, at port arms on his base (ToyArt: the owner's photographs)
			var sc: String = side.soldier[ti % 2] if not side.is_empty() else ["3f7a3a", "b89b63", "203f8a"][clampi(ti, 0, 2)]   # green, tan (and a blue); a team match's by their side
			var mat := Gfx.std(World.lin(sc), 0.45); e.k.mat = mat; e.k.alpha = 1.0
			e.parts = human; e.k.base_y = [1.72, 1.3, 0.95, 0.48]
			_rig(e, mat, role == "sniper")
		"figure":   # the armoured trooper of the owner's photographs (FigureArt: 1.62.0), with its carbine or its pump water gun; a team match's in its side's colours
			var gun: String = role if role in FIG_GUNS else str(opts.get("gun", "smg"))   # (a team match's: the gun its squad gives it)
			_fig_rig(e, FigureArt.TINT if side.is_empty() else str(side.fig), gun if gun in FIG_GUNS else "smg")
		"rc":   # the wind-up robot on its two treads (ToyBot: the owner's film), copper; a team match's in its side's colour
			_bot_rig(e, ToyBot.COPPER if side.is_empty() else str(side.car[ti % 4]))
		_:   # the classic block figure of the owner's photograph (BrickArt: 1.64.0), its toy pistol in its right hand; a team match's body and arms in its side's colour, its hips and legs in its side's trim
			_blk_rig(e, BrickArt.TINT if side.is_empty() else "%s_%s" % [side.suit[ti % 4], side.trim[ti % 4]])
	en.add_bar(e, Enemies.BAR_RED)   # (far off each is drawn as one mesh: see lod; a soldier's are his poses', _far_pose; a robot's, _bot_far; a figure's, _fig_far; a brick figure's, _blk_far)

## a spot for a toy: somewhere in [x0, x1] x [z0, z1] flat at about y under its whole footprint (rad), clear of what stands
## in the way to its height, 16 m or more from where you start, 'gap' from every toy already placed; or null (80 tries)
func _spots(SR: World.Rng, placed: Array) -> Callable:
	var st := world.start
	return func(x0: float, x1: float, z0: float, z1: float, y: float, gap: float, rad := 0.6):
		for k in 80:
			var x := SR.rng(x0, x1); var z := SR.rng(z0, z1); var gy := Phys.ground_at(x, y + 1.2, z, 0.05)
			if absf(Phys.ground_at(x, y + 1.2, z, rad) - gy) > 0.01: continue   # flat under its whole footprint: not on an edge or a step
			if absf(gy - y) > 0.5 or Phys.collide_at(x, gy + 0.05, z, rad, 1.8) != null or Vector2(x - st.x, z - st.z).length() < 16.0: continue
			var ok := true
			for p: Vector3 in placed:
				if p.distance_to(Vector3(x, gy, z)) < gap: ok = false; break
			if not ok: continue
			placed.push_back(Vector3(x, gy, z)); return {"x": x, "z": z, "y": gy}
		return null

## a hundred toys about the room, each kind where it fights best. the same every time
func populate(put: Callable, SR: World.Rng) -> void:
	if world.toy is ToyKitchen: populate_kitchen(put, SR); return
	if world.toy is ToyYard: populate_yard(put, SR); return
	if world.toy is ToyBathroom: populate_bathroom(put, SR); return
	if world.toy is ToyLiving: populate_living(put, SR); return
	var at := _spots(SR, [])
	var B := ToyRoom.BED_Y; var D := ToyRoom.DESK_Y; var U := ToyRoom.BUNK_Y; var S := ToyRoom.SHELF_Y; var W := ToyRoom.WARD_Y
	var n := 0
	# plastic soldiers: ambushers in the blanket's trenches and on the desk; snipers by the pencil pot, on the upper bunk and the bookshelf
	for i in 14: put.call("soldier", at.call(12.0, 47.0, -28.0, 28.0, B, 3.0), {"role": "trooper", "tint": i % 2})
	for i in 6: put.call("soldier", at.call(-60.0, -24.0, -26.0, 18.0, D, 3.5), {"role": "trooper", "tint": i % 2})
	for i in 6: put.call("soldier", at.call(-60.0, -36.0, -26.0, 18.0, D, 5.0), {"role": "sniper", "tint": 0})
	for i in 2: put.call("soldier", at.call(12.0, 46.0, -28.0, -8.0, U, 6.0), {"role": "sniper", "tint": 1})
	for i in 2: put.call("soldier", at.call(-60.0, -8.0, -67.0, -58.0, S, 8.0), {"role": "sniper", "tint": 0})
	# action figures: the bookshelf, the wardrobe, the upper bunk, the block bridge
	for i in 6: put.call("figure", at.call(-60.0, -8.0, -67.0, -58.0, S, 4.0), {"role": "smg" if i % 2 else "shotgun", "tint": i})
	for i in 4: put.call("figure", at.call(8.0, 48.0, -67.0, -56.0, W, 4.0), {"role": "smg" if i % 2 else "shotgun", "tint": i + 1})
	for i in 6: put.call("figure", at.call(12.0, 60.0, -28.0, 28.0, U, 5.0), {"role": "smg" if i % 2 else "shotgun", "tint": i + 2})
	for i in 4: put.call("figure", at.call(-21.0, -7.0, -3.2, 3.2, D, 3.0), {"role": "shotgun" if i % 2 else "smg", "tint": i + 3})
	for i in 2: put.call("figure", at.call(-46.0, -24.0, -20.0, 16.0, D, 4.0), {"role": "smg", "tint": i})
	# wind-up and RC units under the bed and on the carpet, a plastic soldier on guard by each
	for i in 12:
		var p = at.call(13.0, 60.0, -28.0, 28.0, 0.0, 4.0, 0.8) if i < 6 else at.call(-44.0, 44.0, 34.0, 66.0, 0.0, 5.0, 0.8)
		if p == null: continue
		var unit = put.call("rc", p, {"tint": i if i < 6 else i - 5})
		if unit == null: continue
		var gx: float = p.x; var gz: float = p.z; var guard = at.call(gx - 3.5, gx + 3.5, gz - 3.5, gz + 3.5, 0.0, 1.6, 0.6)
		if guard != null: put.call("soldier", guard, {"role": "guard", "tint": i % 2})
	# brick figures: on and under the block bridge, among the blocks on the carpet, by the toy bins
	for i in 6: put.call("brick", at.call(-21.0, 8.0, -3.4, 3.4, D, 2.2), {"tint": i})
	for i in 4: put.call("brick", at.call(-4.0, 9.0, -3.4, 3.4, D - 2.0, 2.2), {"tint": i + 1})
	for i in 6: put.call("brick", at.call(-20.0, 8.0, -12.0, 12.0, 0.0, 3.0), {"tint": i + 2})
	for i in 8: put.call("brick", at.call(-34.0, 34.0, 38.0, 64.0, 0.0, 4.0), {"tint": i + 3})
	# anyone who found no room in their own corner goes on the mattress
	n = en.list.size()
	while n < 100:
		var p = at.call(12.0, 47.0, -28.0, 28.0, B, 2.0)
		if p == null: break
		put.call("soldier", p, {"role": "trooper", "tint": n % 2}); n += 1

## (1.87.0, B-80: the owner's guide) 5-1's hundred, about the kitchen: plastic soldiers 50 (30 holding its parts, 10 on
## guard by the wind-up cars, 10 snipers up on the shelf and the fridge), action figures 20 (the island, the counters, the
## table), wind-up and RC units 10 (under the island in its dark, and out on the floor), brick figures 20 (under the
## island, on the floor north of it by the catapult and the brick steps, by the table, on the west counter). Nobody on the
## hob (its burners), none within 16 m of where you come down; the same every time
func populate_kitchen(put: Callable, SR: World.Rng) -> void:
	var at := _spots(SR, [])
	var C := ToyKitchen.COUNTER_Y; var T := ToyKitchen.TABLE_Y; var U := ToyKitchen.UPPER_Y
	var I: Array = ToyKitchen.ISLAND; var ix0: float = I[0] + 1.0; var iz0: float = I[1] + 1.0; var ix1: float = I[2] - 1.0; var iz1: float = I[3] - 1.0
	var counters := [[-68.0, -12.0, -69.0, -53.0], [12.0, 68.0, -69.0, -53.0], [-69.0, -49.0, -13.0, 23.0], [51.0, 69.0, -51.0, 23.0]]   # the north counter either side of the hob, the west, the east
	# plastic soldiers: troopers holding the counters, the island's top, the table, the floor north of the island
	for i in 8: put.call("soldier", at.call(counters[i % 2][0], counters[i % 2][1], counters[i % 2][2], counters[i % 2][3], C, 3.0), {"role": "trooper", "tint": i % 2})
	for i in 5: put.call("soldier", at.call(-69.0, -49.0, -13.0, 23.0, C, 3.0), {"role": "trooper", "tint": i % 2})
	for i in 5: put.call("soldier", at.call(51.0, 69.0, -51.0, 23.0, C, 3.0), {"role": "trooper", "tint": i % 2})
	for i in 6: put.call("soldier", at.call(ix0, ix1, iz0, iz1, C, 3.0), {"role": "trooper", "tint": i % 2})
	for i in 3: put.call("soldier", at.call(-15.0, 15.0, 31.0, 42.0, T, 3.0), {"role": "trooper", "tint": i % 2})
	for i in 3: put.call("soldier", at.call(-40.0, 40.0, -48.0, -20.0, 0.0, 4.0), {"role": "trooper", "tint": i % 2})
	# snipers up high: the shelf along the north wall (the hood's ledge between its halves), the fridge's top
	for i in 6: put.call("soldier", at.call(-45.0, 45.0, -69.0, -59.0, U, 8.0), {"role": "sniper", "tint": i % 2})
	for i in 4: put.call("soldier", at.call(-63.0, -45.0, -35.0, -15.0, U, 5.0), {"role": "sniper", "tint": 0})
	# action figures: the island's top, the counters, the table
	for i in 5: put.call("figure", at.call(ix0, ix1, iz0, iz1, C, 4.0), {"role": "smg" if i % 2 else "shotgun", "tint": i})
	for i in 5: put.call("figure", at.call(counters[i % 2][0], counters[i % 2][1], counters[i % 2][2], counters[i % 2][3], C, 4.0), {"role": "shotgun" if i % 2 else "smg", "tint": i + 1})
	for i in 4: put.call("figure", at.call(51.0, 69.0, -51.0, 23.0, C, 4.0), {"role": "smg" if i % 2 else "shotgun", "tint": i + 2})
	for i in 3: put.call("figure", at.call(-69.0, -49.0, -13.0, 23.0, C, 4.0), {"role": "shotgun" if i % 2 else "smg", "tint": i + 3})
	for i in 3: put.call("figure", at.call(-15.0, 15.0, 31.0, 42.0, T, 4.0), {"role": "smg" if i % 2 else "shotgun", "tint": i + 4})
	# wind-up and RC units under the island and out on the floor, a plastic soldier on guard by each
	for i in 10:
		var p = at.call(ix0 + 1.0, ix1 - 1.0, iz0 + 1.0, iz1 - 1.0, 0.0, 5.0, 0.8) if i < 5 else at.call(-44.0, 44.0, 16.0, 44.0, 0.0, 6.0, 0.8)
		if p == null: continue
		var unit = put.call("rc", p, {"tint": i if i < 5 else i - 4})
		if unit == null: continue
		var gx: float = p.x; var gz: float = p.z; var guard = at.call(gx - 3.5, gx + 3.5, gz - 3.5, gz + 3.5, 0.0, 1.6, 0.6)
		if guard != null: put.call("soldier", guard, {"role": "guard", "tint": i % 2})
	# brick figures: under the island, the floor north of it (by the catapult and the brick steps), by the table, the west counter
	for i in 6: put.call("brick", at.call(ix0, ix1, iz0, iz1, 0.0, 3.0), {"tint": i})
	for i in 6: put.call("brick", at.call(-40.0, 42.0, -48.0, -20.0, 0.0, 3.0), {"tint": i + 1})
	for i in 5: put.call("brick", at.call(-44.0, 44.0, 16.0, 48.0, 0.0, 3.0), {"tint": i + 2})
	for i in 3: put.call("brick", at.call(-69.0, -49.0, -13.0, 23.0, C, 2.5), {"tint": i + 3})
	# anyone who found no room in their own corner goes on the island's top
	var n := en.list.size()
	while n < 100:
		var p = at.call(ix0, ix1, iz0, iz1, C, 2.0)
		if p == null: p = at.call(-44.0, 44.0, -48.0, 48.0, 0.0, 2.0)
		if p == null: break
		put.call("soldier", p, {"role": "trooper", "tint": n % 2}); n += 1

## (1.88.0) a hundred toys about 5-2's yard, by the owner's guide: a few snipers on the bench along the wall (the yard is
## open, its long sight lines broken by the fountain, the pots and the shed), troopers on the lawn, the terrace, the deck,
## the shed's lid and in the vegetable bed (clear of the roses), and down in the shade under the deck and the bench; the
## wind-up robots out on the lawn, more of them than indoors (room to run at you), a soldier on guard by each; the brick
## figures about the lawn and in the shade. Never on the truck's track (inside its round or north of it)
func populate_yard(put: Callable, SR: World.Rng) -> void:
	var at := _spots(SR, [])
	var S := ToyYard.SHELF_Y; var D := ToyYard.DECK_Y; var T := ToyYard.STONE_Y
	var deck := [-68.0, -32.0, -28.0, 18.0]; var lid := [40.0, 62.0, -28.0, -4.0]; var terrace := [-10.0, 10.0, -5.0, 15.0]
	var lawn_n := [-28.0, 30.0, -48.0, -10.0]; var lawn_e := [13.0, 30.0, -6.0, 22.0]; var lawn_s := [-36.0, 36.0, 32.0, 56.0]
	var under_d := [-68.0, -32.0, -28.0, 18.0]; var under_b := [-66.0, 66.0, -68.0, -52.5]; var veg := [40.0, 58.0, 7.5, 20.5]
	var pick := func(r: Array, y: float, gap: float, rad := 0.6): return at.call(r[0], r[1], r[2], r[3], y, gap, rad)
	# plastic soldiers: a few snipers on the bench, troopers everywhere else
	for i in 4: put.call("soldier", at.call(-64.0, 64.0, -64.0, -52.0, S, 14.0), {"role": "sniper", "tint": i % 2})
	for i in 5: put.call("soldier", pick.call(terrace, T, 3.0), {"role": "trooper", "tint": i % 2})
	for i in 6: put.call("soldier", pick.call(deck, D, 3.0), {"role": "trooper", "tint": i % 2})
	for i in 3: put.call("soldier", pick.call(lid, D, 3.0), {"role": "trooper", "tint": i % 2})
	for i in 3: put.call("soldier", pick.call(veg, T, 3.0), {"role": "trooper", "tint": i % 2})
	for i in 6: put.call("soldier", pick.call(lawn_s, 0.0, 4.0), {"role": "trooper", "tint": i % 2})
	for i in 4: put.call("soldier", pick.call(lawn_n, 0.0, 4.0), {"role": "trooper", "tint": i % 2})
	for i in 3: put.call("soldier", pick.call(under_d, 0.0, 4.0), {"role": "trooper", "tint": i % 2})
	# action figures: the deck, the terrace, the shed's lid, along the bench's front, the lawn
	for i in 5: put.call("figure", pick.call(deck, D, 4.0), {"role": "smg" if i % 2 else "shotgun", "tint": i})
	for i in 4: put.call("figure", pick.call(terrace, T, 4.0), {"role": "shotgun" if i % 2 else "smg", "tint": i + 1})
	for i in 3: put.call("figure", pick.call(lid, D, 4.0), {"role": "smg" if i % 2 else "shotgun", "tint": i + 2})
	for i in 3: put.call("figure", at.call(-60.0, 60.0, -58.0, -52.0, S, 6.0), {"role": "shotgun" if i % 2 else "smg", "tint": i + 3})
	for i in 5: put.call("figure", pick.call(lawn_e if i % 2 else lawn_n, 0.0, 4.0), {"role": "smg" if i % 2 else "shotgun", "tint": i + 4})
	# wind-up robots out on the lawn (south inside the truck's round, north before the bench, east by the bed), a guard by each
	for i in 14:
		var r: Array = lawn_s if i < 7 else (lawn_n if i < 11 else lawn_e)
		var p = pick.call(r, 0.0, 6.0, 0.8)
		if p == null: continue
		var unit = put.call("rc", p, {"tint": i % 6})
		if unit == null: continue
		var gx: float = p.x; var gz: float = p.z; var guard = at.call(gx - 3.5, gx + 3.5, gz - 3.5, gz + 3.5, 0.0, 1.6, 0.6)
		if guard != null: put.call("soldier", guard, {"role": "guard", "tint": i % 2})
	# brick figures: the lawn before the bench, in the shade under the deck and the bench, the lawn by the bed
	for i in 6: put.call("brick", pick.call(lawn_n, 0.0, 3.0), {"tint": i})
	for i in 4: put.call("brick", pick.call(under_d, 0.0, 3.0), {"tint": i + 1})
	for i in 4: put.call("brick", pick.call(under_b, 0.0, 3.0), {"tint": i + 2})
	for i in 4: put.call("brick", pick.call(lawn_e, 0.0, 3.0), {"tint": i + 3})
	# anyone who found no room in their own corner goes on the lawn before the bench, or the deck
	var n := en.list.size()
	while n < 100:
		var p = pick.call(lawn_n, 0.0, 2.0)
		if p == null: p = pick.call(deck, D, 2.0)
		if p == null: break
		put.call("soldier", p, {"role": "trooper", "tint": n % 2}); n += 1

## (1.89.0) a hundred toys about 5-3's bathroom, by the owner's guide: a close, crowded room, so more of the action figures
## with their carbines and pump water guns and more of the wind-up robots that run at you (a plastic soldier on guard by
## each), and only a few snipers, up on the glass shelf under the mirror and on the linen cupboard; troopers on the vanity,
## the tiled ledge, the shower's bench, the toilet's wall, the washing machine and the bath's deck; the brick figures in the
## dark under the vanity, in the shower and about the floor. None within 16 m of where you come down, none on the duck's
## round in the bath; the same every time
func populate_bathroom(put: Callable, SR: World.Rng) -> void:
	var at := _spots(SR, [])
	var K := ToyBathroom.SINK_Y; var U := ToyBathroom.UPPER_Y; var T := ToyBathroom.TUB_Y; var F := ToyBathroom.TUB_FLOOR; var Y := ToyBathroom.SHOWER_TRAY
	var vanity := [[-28.0, -20.0, -68.0, -40.0], [-8.0, 8.0, -66.0, -46.0], [20.0, 34.0, -68.0, -40.0]]
	var ledge := [48.0, 68.0, -68.0, -48.0]; var bench := [-68.0, -42.0, 8.0, 24.0]; var wc := [-21.0, -15.0, 22.0, 44.0]; var washer := [47.0, 55.0, 60.0, 68.0]
	var deck := [64.0, 69.0, -30.0, 22.0]; var tub := [38.0, 56.0, -20.0, 12.0]
	var middle := [-20.0, 20.0, -30.0, 20.0]; var south := [-40.0, 40.0, 30.0, 56.0]; var west := [-34.0, -24.0, -24.0, 4.0]
	var under_v := [-34.0, 34.0, -68.0, -40.0]; var shower := [-68.0, -38.0, -24.0, 4.0]
	var pick := func(r: Array, y: float, gap: float, rad := 0.6): return at.call(r[0], r[1], r[2], r[3], y, gap, rad)
	# plastic soldiers: a few snipers up high (the glass shelf, the cupboard's top), troopers on the tops of things
	for i in 4: put.call("soldier", at.call(-30.0, 28.0, -68.0, -57.0, U, 10.0), {"role": "sniper", "tint": i % 2})
	for i in 3: put.call("soldier", at.call(-68.0, -38.0, -68.0, -30.0, U, 8.0), {"role": "sniper", "tint": 0})
	for i in 6: put.call("soldier", pick.call(vanity[i % 3], K, 3.0), {"role": "trooper", "tint": i % 2})
	for i in 3: put.call("soldier", pick.call(ledge, K, 3.0), {"role": "trooper", "tint": i % 2})
	for i in 3: put.call("soldier", pick.call(bench, K, 3.0), {"role": "trooper", "tint": i % 2})
	for i in 2: put.call("soldier", pick.call(wc, K, 3.0), {"role": "trooper", "tint": i % 2})
	put.call("soldier", pick.call(washer, K, 3.0), {"role": "trooper", "tint": 1})
	for i in 3: put.call("soldier", pick.call(deck, T, 3.0), {"role": "trooper", "tint": i % 2})
	for i in 3: put.call("soldier", pick.call(middle, 0.0, 4.0), {"role": "trooper", "tint": i % 2})
	# action figures, more than anywhere else (the guide: close quarters): the vanity, the bench, the ledge, the bath's deck and
	# its water, the floor
	for i in 6: put.call("figure", pick.call(vanity[i % 3], K, 4.0), {"role": "shotgun" if i % 2 else "smg", "tint": i})
	for i in 4: put.call("figure", pick.call(bench, K, 4.0), {"role": "smg" if i % 2 else "shotgun", "tint": i + 1})
	for i in 3: put.call("figure", pick.call(ledge, K, 4.0), {"role": "shotgun" if i % 2 else "smg", "tint": i + 2})
	for i in 3: put.call("figure", pick.call(deck, T, 4.0), {"role": "smg" if i % 2 else "shotgun", "tint": i + 3})
	for i in 4: put.call("figure", pick.call(tub, F, 4.0), {"role": "shotgun" if i % 2 else "smg", "tint": i + 4})
	for i in 4: put.call("figure", pick.call(middle, 0.0, 4.0), {"role": "smg" if i % 2 else "shotgun", "tint": i + 5})
	for i in 2: put.call("figure", pick.call(south, 0.0, 4.0), {"role": "shotgun", "tint": i + 6})
	# wind-up robots: the floor round the drain, the floor in the south, the dark under the vanity; a guard by each
	for i in 16:
		var r: Array = middle if i < 6 else (south if i < 12 else under_v)
		var p = pick.call(r, 0.0, 5.0, 0.8)
		if p == null: continue
		var unit = put.call("rc", p, {"tint": i % 6})
		if unit == null: continue
		var gx: float = p.x; var gz: float = p.z; var guard = at.call(gx - 3.5, gx + 3.5, gz - 3.5, gz + 3.5, 0.0, 1.6, 0.6)
		if guard != null: put.call("soldier", guard, {"role": "guard", "tint": i % 2})
	# brick figures: under the vanity, in the shower, by the cupboard, about the south
	for i in 4: put.call("brick", pick.call(under_v, 0.0, 3.0), {"tint": i})
	for i in 4: put.call("brick", pick.call(shower, Y, 3.0), {"tint": i + 1})
	for i in 3: put.call("brick", pick.call(west, 0.0, 3.0), {"tint": i + 2})
	for i in 3: put.call("brick", pick.call(south, 0.0, 3.0), {"tint": i + 3})
	# anyone who found no room in their own corner goes on the floor round the drain, or the vanity
	var n := en.list.size()
	while n < 100:
		var p = pick.call(middle, 0.0, 2.0)
		if p == null: p = pick.call(vanity[n % 3], K, 2.0)
		if p == null: break
		put.call("soldier", p, {"role": "trooper", "tint": n % 2}); n += 1

## (1.90.0) the living room's hundred: its nine kinds of its own (LivingFoes, the owner's guide §6); the old four never come here
func populate_living(put: Callable, SR: World.Rng) -> void:
	LivingFoes.populate(self, put, SR)

# ---------------- shared ----------------
func _turn(e: Enemies.Foe, yaw: float, rate: float, dt: float) -> void: en._turn_toward(e, yaw, rate, dt)

func _call(e: Enemies.Foe, r: float) -> void:
	for o in en.list:
		if o.toy and not o.alert and o != e and o.pos.distance_to(e.pos) < r: en.alarm(o)

## how much faster this toy shoots: 1, or more with a wind-up car's battery close by (looked up twice a second)
func share(e: Enemies.Foe) -> float:
	if e.type == "rc": return 1.0
	return float(e.k.get("share", 1.0))

func _share(e: Enemies.Foe) -> float:
	for o in en.list:
		if o.alive and o.type == "rc" and o.pos.distance_to(e.pos) < SHARE_R: return SHARE_MUL
	return 1.0

func _shoot(e: Enemies.Foe, speed: float, dmg: float, spread: float, snd: String) -> void:
	var mz := en.muzzle_of(e); var d := mz.distance_to(player.pos)
	var aim := Vector3(player.pos.x + player.vel.x * d / (speed * 1.3), player.pos.y + 1.25, player.pos.z + player.vel.z * d / (speed * 1.3))
	proj.bullet(mz, aim, speed, dmg * e.dmg_mul, spread, "them", "blaster" if e.type == "rc" else ""); Snd.play(snd, 1.0, mz); e.k.reveal = 1.5
	if e.type == "soldier" or e.type == "rc": flash(mz)
## a plastic soldier's shot, and a wind-up robot's: a green flash at the muzzle (the film's)
func flash(at: Vector3) -> void:
	if fx: fx.glow(at, Vector3.ZERO, 0.07, 0.38, 0.12, FLASH); fx.glow(at, Vector3.ZERO, 0.05, 0.2, 0.05, Color(0.85, 1.0, 0.8, 1.0))

## bursts: shots from a to b, gap seconds apart, then a pause of p0 to p1. returns true while a burst is going
func _burst(e: Enemies.Foe, dt: float, a: int, b: int, gap: float, p0: float, p1: float, speed: float, dmg: float, spread: float, snd: String) -> bool:
	e.fire_t -= dt * share(e)
	if e.burst > 0:
		e.burst_t -= dt
		if e.burst_t <= 0.0: e.burst -= 1; e.burst_t = gap; _shoot(e, speed, dmg, spread, snd)
		return true
	if e.fire_t <= 0.0: e.burst = randi_range(a, b); e.burst_t = 0.0; e.fire_t = rnd(p0, p1)
	return false

func _walk(e: Enemies.Foe, sp: float, dt: float, aim: bool, at = null) -> void:
	if LivingFoes.owns(e.type): LivingFoes.walk(self, e, sp, dt, aim, at); return
	if e.k.has("rig"): _pose(e, sp, dt, aim, at); return
	if e.k.has("fig"): _fig_pose(e, sp, dt, aim, at); return
	if e.k.has("blk"): _blk_pose(e, sp, dt, aim, at); return
	if e.is_far: e.walk += dt * sp * 2.6; e.flinch = maxf(0.0, e.flinch - dt * 5.0); return   # (far off its one mesh stands as it was made: nothing to pose)
	e.walk += dt * sp * 2.6; var s := sin(e.walk) * clampf(sp / 3.0, 0.0, 1.0) * 0.7
	e.leg_l.rotation.x = s; e.leg_r.rotation.x = -s
	if aim: e.arm_r.rotation = Vector3(-PI / 2 + 0.05, 0, 0); e.arm_l.rotation = Vector3(-1.25, 0, 0.5)
	else: e.arm_r.rotation = Vector3(-s * 0.8, 0, 0); e.arm_l.rotation = Vector3(s * 0.8, 0, 0)
	e.flinch = maxf(0.0, e.flinch - dt * 5.0); e.upper.rotation.x = -e.flinch * 0.25

func update(e: Enemies.Foe, dt: float, dist: float, to: Vector2, face_yaw: float) -> void:
	if LivingFoes.owns(e.type): LivingFoes.update(self, e, dt, dist, to, face_yaw); return
	var T := e.T; var k := e.k
	k.reveal = maxf(0.0, float(k.reveal) - dt); k.quiet = float(k.quiet) + dt
	k.share_t = float(k.get("share_t", 0.0)) - dt
	if k.share_t <= 0.0: k.share_t = 0.5; k.share = _share(e)
	if not e.alert:
		var sight: float = 60.0 if k.role == "sniper" else T.sight
		if (e.los and dist < sight) or dist < 6.0: en.alarm(e); _call(e, 14.0)
	match e.type:
		"soldier": _soldier(e, dt, dist, to, face_yaw)
		"figure": _figure(e, dt, dist, to, face_yaw)
		"rc": _rc(e, dt, dist, to)
		_: _brick(e, dt, dist, to, face_yaw)

# ---------------- plastic soldiers ----------------
func camo(e: Enemies.Foe) -> bool: return e.type == "soldier" and float(e.k.still) >= CAMO_AFTER and float(e.k.reveal) <= 0.0

func _soldier(e: Enemies.Foe, dt: float, dist: float, to: Vector2, face_yaw: float) -> void:
	var k := e.k; var sniper: bool = k.role == "sniper"; var sp := 0.0
	if k.post == Vector3.ZERO: k.post = e.pos
	k.nade_cd = float(k.nade_cd) - dt; k.salute_t = maxf(0.0, float(k.salute_t) - dt)
	if float(k.throw_t) >= 0.0:   # a grenade on its way out of his hand: he stands and throws
		k.still = 0.0; _turn(e, face_yaw, 6.0, dt); _throwing(e, dt)
		en._ground_move(e, e.vel.x, e.vel.z, dt); e.vel *= exp(-dt * 6.0)
	# on the move to a new post: no cover, no camouflage
	elif float(k.move_t) > 0.0:
		k.move_t = float(k.move_t) - dt; var pv := Vector2(k.post.x - e.pos.x, k.post.z - e.pos.z)
		if pv.length() < 0.5 or float(k.move_t) <= 0.0: k.move_t = 0.0
		else: var pn := pv.normalized(); sp = e.speed; _turn(e, atan2(pn.x, pn.y), 7.0, dt); en._ground_move(e, pn.x * sp, pn.y * sp, dt)
		k.still = 0.0
	else:
		k.still = float(k.still) + dt
		if e.alert:
			_turn(e, face_yaw, 5.0, dt)
			var rng := 90.0 if sniper else 45.0
			if e.los and dist < rng:
				e.react -= dt
				if e.react <= 0.0:
					# now and then a grenade instead (a trooper, you neither too near nor too far, not in the middle of a burst)
					if not sniper and float(k.nade_cd) <= 0.0 and e.burst <= 0 and dist > NADE_NEAR and dist < NADE_FAR and absf(player.pos.y - e.pos.y) < 3.0: _throw(e)
					elif sniper: _burst(e, dt, 1, 1, 0.1, 3.5, 5.0, 140.0, 30.0, 0.25 + dist * 0.006, "toy_shot_sniper")
					else: _burst(e, dt, 3, 4, 0.12, 1.4, 2.2, 80.0, 10.0, 0.35 + dist * 0.028, "toy_shot_smg")
			else: e.react = maxf(e.react, 0.5)
			# you are right on top of it, or it has not seen you for a while: off to another post a few metres away
			k.back_t = float(k.back_t) + (dt if (not e.los or dist < 7.0) else -dt * 2.0); k.back_t = maxf(0.0, float(k.back_t))
			if float(k.back_t) > (1.2 if dist < 7.0 else 6.0):
				k.back_t = 0.0
				for t in 8:
					var a := rnd(0, TAU); var r := rnd(3.0, 7.0); var x := e.pos.x + cos(a) * r; var z := e.pos.z + sin(a) * r; var gy := Phys.ground_at(x, e.pos.y + 1.0, z, e.R)
					if absf(gy - e.pos.y) < 0.6 and Phys.collide_at(x, gy + 0.05, z, e.R, 1.8) == null: k.post = Vector3(x, gy, z); k.move_t = 3.0; break
		elif float(k.salute_t) <= 0.0:   # at ease on his base: a salute now and then
			k.salute_cd = float(k.salute_cd) - dt
			if float(k.salute_cd) <= 0.0: k.salute_t = SALUTE_T; k.salute_cd = arng.randf_range(SALUTE_GAP.x, SALUTE_GAP.y)
		en._ground_move(e, e.vel.x, e.vel.z, dt); e.vel *= exp(-dt * 6.0)
	# still, it blinks: out of sight for a second, back for a second, and so on; plain while it moves or has just fired
	var hid := camo(e); k.blink = float(k.get("blink", 0.0)) + dt if hid else 0.0
	_fade(e, CAMO_ALPHA if (hid and fmod(float(k.blink), 2.0 * CAMO_BLINK) < CAMO_BLINK) else 1.0, dt)
	# kneeling to fire once he has seen you and keeps still; at port arms on his base before (the hit spheres go down with him: _pose)
	_walk(e, sp, dt, e.alert and float(k.move_t) <= 0.0 and float(k.throw_t) < 0.0, Vector3(player.pos.x, player.pos.y + 1.25, player.pos.z))

## a grenade: he winds up, throws it at you over the top of his arc (ToyArt.RELEASE), and follows through
func _throw(e: Enemies.Foe) -> void:
	var k := e.k; k.throw_t = 0.0; k.thrown = false; k.nade_cd = arng.randf_range(NADE_GAP.x, NADE_GAP.y); k.salute_t = 0.0
	(k.rig.nade as Node3D).visible = true; e.react = 0.6
func _throwing(e: Enemies.Foe, dt: float) -> void:
	var k := e.k; k.throw_t = float(k.throw_t) + dt / NADE_T
	if not bool(k.thrown) and float(k.throw_t) >= ToyArt.RELEASE:
		k.thrown = true; var R: Dictionary = k.rig; (R.nade as Node3D).visible = false
		var hand: Vector3 = (R.nade as Node3D).global_position if (R.nade as Node3D).is_inside_tree() else e.pos + Vector3(0, 1.9 * e.scale, 0)
		var col: Color = k.get("col0", Color((k.mat as StandardMaterial3D).albedo_color, 1.0))
		proj.toy_nade(hand, player.pos + Vector3(player.vel.x, 0.0, player.vel.z) * 0.6, col, NADE_DMG * e.dmg_mul, NADE_R)
		Snd.play("toy_click", 1.0, hand); k.reveal = 1.5
	if float(k.throw_t) >= 1.0: k.throw_t = -1.0; (k.rig.nade as Node3D).visible = false

# ---------------- a plastic soldier's body and its poses (ToyArt) ----------------
## his body (ToyArt's rig) under his node, at port arms on his base, and the mesh he is drawn with far off
func _rig(e: Enemies.Foe, mat: Material, sniper: bool) -> void:
	var R := ToyArt.soldier_rig(e.g, mat, sniper); R.managed = true   # (what of him shows is ours to say: show)
	var k := e.k; k.rig = R; k.helmet = true; k.canteen = true; k.sy = 1.0; k.act = "stand"; k.act_w = 1.0; k.throw_t = -1.0; k.salute_t = 0.0
	k.salute_cd = arng.randf_range(2.0, SALUTE_GAP.y); k.nade_cd = arng.randf_range(2.0, NADE_GAP.x)
	e.upper = R.upper; e.leg_l = R.thigh_l; e.leg_r = R.thigh_r; e.arm_l = R.uarm_l; e.arm_r = R.uarm_r
	e.muzzle = ToyArt.muzzle(R)
	var f := MeshInstance3D.new(); f.name = "Far"; f.material_override = mat; f.visible = false; f.set_meta("body", true); e.g.add_child(f); e.far = f; e.is_far = false
	if e.casts >= 0: MoonShadow.caster(f, e.casts == 1)
	k.far_key = ""; _far_pose(e, "stand")

## far off: the one mesh of him as he is now (on his base, kneeling, a step of his run, saluting, throwing), one for each such
## pose and what he still has on him, made once and shared by them all (ToyArt.far_of: he is not moved for it)
func _far_pose(e: Enemies.Foe, key: String) -> void:
	var R: Dictionary = e.k.rig
	if e.far == null: return
	var full := "%s|%d%d%d" % [key, int(bool(R.sniper)), int(bool(R.helmet)), int(bool(R.canteen))]
	if full == str(e.k.far_key): return
	e.k.far_key = full; (e.far as MeshInstance3D).mesh = ToyArt.far_of(full)

## a soldier's pose for what he is doing now: running (at port arms, or aiming as he goes), kneeling to fire, at port arms on
## his base, saluting, throwing a grenade; one to the next in a fifth of a second. Far off only which far mesh shows; a little
## way off posed a little less often
func _pose(e: Enemies.Foe, sp: float, dt: float, aim: bool, at = null) -> void:
	var k := e.k; var R: Dictionary = k.rig
	e.walk += dt * sp * 2.6; e.flinch = maxf(0.0, e.flinch - dt * 5.0)
	var act := "stand"
	if k.get("carrying") != null: act = "carry"   # (a team match: a battery over his head)
	elif float(k.throw_t) >= 0.0: act = "throw"
	elif sp > 0.3: act = "arun" if aim else "run"
	elif aim: act = "kneel"
	elif float(k.salute_t) > 0.0: act = "salute"
	if act != "stand" and act != "salute": k.off_base = true   # (once off his base he is off it: standing or saluting after on the floor)
	elif bool(k.get("off_base", false)): act += "g"
	if act != str(k.act): k.act = act; k.from = k.get("last", null); k.act_w = 0.0
	k.act_w = minf(1.0, float(k.act_w) + dt / ACT_BLEND)
	if e.is_far: _far_pose(e, _far_key(e)); return
	k.pose_t = float(k.get("pose_t", 0.0)) + dt
	if e.dist > NEAR and float(k.pose_t) < 0.05 and float(k.act_w) >= 1.0 and k.has("last"): return   # (a little way off: twenty times a second is enough)
	k.pose_t = 0.0
	var pitch := 0.0
	if at != null:
		var d: Vector3 = (at as Vector3) - (e.pos + Vector3(0, 1.4 * e.scale * float(k.sy), 0)); pitch = clampf(atan2(d.y, maxf(Vector2(d.x, d.z).length(), 0.1)), -0.6, 0.9)
	var amp := clampf(sp / 3.0, 0.45, 1.0); var P: Dictionary
	match act:
		"carry": P = ToyArt.carry(e.walk, amp if sp > 0.3 else 0.0)
		"throw": P = ToyArt.throw(float(k.throw_t))
		"run": P = ToyArt.run(e.walk, amp)
		"arun": P = ToyArt.aim_run(e.walk, amp, pitch)
		"kneel": P = ToyArt.aim(pitch, 1.0)
		"salute": P = ToyArt.salute()
		"saluteg": P = ToyArt.salute(false)
		"standg": P = ToyArt.stand(false)
		_: P = ToyArt.stand()
	if float(k.act_w) < 1.0 and k.get("from") != null: P = ToyArt.blend(k.from, P, smoothstep(0.0, 1.0, float(k.act_w)))
	k.last = P
	ToyArt.pose(R, P)
	if e.flinch > 0.0: (R.upper as Node3D).rotation.x -= e.flinch * 0.25
	_base(e)
	e.muzzle = ToyArt.muzzle(R)
	var sy := ToyArt.head_y(R) / ToyArt.STAND_HEAD; k.sy = sy; e.H = 1.8 * e.scale * sy; e.eye_h = 1.65 * sy
	for i in 4: e.parts[i].o.y = float(k.base_y[i]) * sy   # the hit spheres go down with him
## which of his far meshes is his now: what he is doing (a run in four steps)
func _far_key(e: Enemies.Foe) -> String:
	var act := str(e.k.get("act", "stand"))
	return act + (str(posmod(int(floor(e.walk / (TAU / 4.0))), 4)) if act.ends_with("run") else "")
## his base shows while he stands on it (and he is drawn near, and not blinked out)
func _base(e: Enemies.Foe) -> void:
	var R: Dictionary = e.k.rig; var on: bool = bool(R.get("on_base", true)) and not e.is_far and not bool(e.k.get("gone", false))
	if (R.base as Node3D).visible != on: (R.base as Node3D).visible = on

## the soldier's see-through plastic: quick to go and quick to come back (a blink); gone, it is not drawn at all, shadow and all
func _fade(e: Enemies.Foe, want: float, dt: float) -> void:
	var k := e.k; var was := float(k.alpha); k.alpha = lerpf(was, want, 1.0 - exp(-dt * 14.0))
	if absf(float(k.alpha) - want) < 0.01: k.alpha = want
	if float(k.alpha) == was and k.has("gone"): return   # (as it was: the plastic is not told again, every frame, what it already is)
	var m: StandardMaterial3D = k.mat
	m.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED if float(k.alpha) > 0.98 else BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_color.a = float(k.alpha)
	k.gone = float(k.alpha) < 0.03; brk.fade(e, float(k.alpha))
	show(e)
## out of sight right now (blinked out): its health bar stays hidden too
func gone(e: Enemies.Foe) -> bool: return e.type == "soldier" and bool(e.k.get("gone", false))
## no health bar over it: a soldier gone in its blink, and 5-4's matryoshka (1.90.0: her health is the HUD's, as a middle boss;
## a bar over the real doll would give her shell game away)
func barless(e: Enemies.Foe) -> bool: return gone(e) or e.type == "matryoshka"

# ---------------- far off, and the sun's shadow ----------------
## Far off a toy is drawn as one mesh, its parts merged as they stood (made with the toy, and again when what is on it
## changes), and it casts the sun's shadow only from near: as people do in the other stages (Enemies.far_line, ESH), by the
## quality level and never on a phone. A hundred toys of five or six parts each, every part drawn once more for the shadow,
## was most of what the room cost to draw
const FAR := 28.0; const FAR_PHONE := 18.0

## looked at a few times a second (Enemies.update's own look at each enemy; the match's at ours)
func lod(e: Enemies.Foe, phone: bool, esh: float) -> void:
	if LivingFoes.owns(e.type): LivingFoes.lod(self, e, phone, esh); return
	var far := e.far != null and e.alive and not e.k.has("dead") and e.dist > (FAR_PHONE if phone else FAR)
	if far != e.is_far:
		e.is_far = far
		if far and e.k.has("rig"): _far_pose(e, _far_key(e))   # (his far mesh as he is now, before it shows)
		if far and e.k.has("fig"): _fig_far(e, _fig_far_key(e))
		if far and e.k.has("blk"): _blk_far(e, _blk_far_key(e))
		if far and e.k.has("bot"): _bot_far(e)
		show(e)
	if e.k.has("rig") and not far and e.alive: ToyArt.set_lod(e.k.rig, 1 if (phone or e.dist > NEAR) else 0)   # (a phone: a little coarser throughout)
	if e.k.has("fig") and not far and e.alive: FigureArt.set_lod(e.k.fig, 1 if (phone or e.dist > NEAR) else 0)
	if e.k.has("blk") and not far and e.alive: BrickArt.set_lod(e.k.blk, 1 if (phone or e.dist > NEAR) else 0)
	if e.k.has("bot") and not far and e.alive: ToyBot.set_lod(e.k.bot, 1 if (phone or e.dist > NEAR) else 0)
	var sh := not phone and e.dist < esh
	if e.casts != (1 if sh else 0): cast(e, sh)

## what of a toy is drawn: nothing of a soldier blinked out; far off the one mesh, near its parts
func show(e: Enemies.Foe) -> void:
	var gone := bool(e.k.get("gone", false)); var far: bool = e.is_far and e.far != null
	for c in e.g.get_children(): (c as Node3D).visible = not gone and ((c == e.far) == far)
	if e.k.has("rig"): _base(e)   # (a soldier's base only while he stands on it)

## its parts again and no far mesh (it is falling: the parts are what breaks)
func near(e: Enemies.Foe) -> void:
	if e.far != null:
		if e.k.has("body"):   # (and what is under it: a robot's far upper body)
			for mi in (e.k.body as Array).duplicate():
				if mi == e.far or (is_instance_valid(mi) and e.far.is_ancestor_of(mi)): (e.k.body as Array).erase(mi)
		e.g.remove_child(e.far); e.far.queue_free(); e.far = null
	e.is_far = false; show(e)

## what is on a toy has changed (a helmet shot off, a hat back on): the far mesh made again
func rebake(e: Enemies.Foe) -> void:
	if LivingFoes.owns(e.type): LivingFoes.rebake(self, e); return
	if e.far == null or not e.alive: return
	if e.k.has("rig"): e.k.far_key = ""; _far_pose(e, _far_key(e)); return   # (a soldier: his far mesh for what he has on him now)
	if e.k.has("bot") or e.k.has("fig") or e.k.has("blk"): return   # (a robot's far meshes are its poses', and nothing comes off it; nor off a figure, nor a brick figure, until it bursts)
	var old := e.far; var mat: Material = brk._skin_of(e)
	en.bake_far(e, mat)
	if e.k.has("body"):
		(e.k.body as Array).erase(old)
		if e.far != null: (e.k.body as Array).push_back(e.far)
	if e.far != null and e.casts == 0: e.far.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	show(e)

## whether a toy casts the sun's shadow (what is put on it later follows: World reads the mark)
func cast(e: Enemies.Foe, on: bool) -> void:
	e.casts = 1 if on else 0; e.g.set_meta("shadow", on); cast_all(e.g, on)
static func cast_all(n: Node, on: bool) -> void:
	if n is GeometryInstance3D and not n.has_meta("no_cast"):
		(n as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if on else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for c in n.get_children(): cast_all(c, on)

# ---------------- action figures ----------------
func _figure(e: Enemies.Foe, dt: float, dist: float, to: Vector2, face_yaw: float) -> void:
	var k := e.k; var T := e.T; var grounded := e.pos.y <= Phys.ground_at(e.pos.x, e.pos.y, e.pos.z, e.R) + 0.02
	var at := Vector3(player.pos.x, player.pos.y + 1.25, player.pos.z)
	if not e.alert: k.air = not grounded; _walk(e, 0.0, dt, false); en._ground_move(e, 0.0, 0.0, dt); return
	var f := to / dist; var smg: bool = str(k.fig.role) == "smg"; var above := player.pos.y - e.pos.y
	var near := 5.0 if not smg else 9.0; var fwd := 1.0 if dist > near + 3.0 else (-0.6 if dist < near - 2.0 else 0.0)
	e.strafe_t -= dt
	if e.strafe_t <= 0.0: e.strafe *= -1.0; e.strafe_t = rnd(0.8, 2.0)
	var sp: float = T.speed; var mvx := (f.x * fwd - f.y * e.strafe * 0.5) * sp; var mvz := (f.y * fwd + f.x * e.strafe * 0.5) * sp
	if grounded:
		k.jumps = 0; k.glide = false
		var before := e.pos; var blocked := en._ground_move(e, mvx + e.vel.x, mvz + e.vel.z, dt)
		# a wall in the way, or you are higher up: jump
		if (blocked or above > 1.2) and fwd > 0.0 and float(k.get("jump_cd", 0.0)) <= 0.0: e.vy = 11.0; e.pos.y += 0.05; k.jumps = 1; k.jump_cd = 0.9; Snd.play("swoosh", 0.6, e.pos)
		k.jump_cd = float(k.get("jump_cd", 0.0)) - dt
		k.air = e.vy > 0.0
		_walk(e, before.distance_to(e.pos) / maxf(dt, 0.001), dt, e.los, at)
	else:
		# in the air: it steers, jumps once more at the top if you are still above it, and coming down a long way it opens
		# its parachute (out of its pack: _fig_pose) and glides down under it
		var air0 := 6.5 if bool(k.glide) else sp
		e.pos = Phys.move_xz(e.pos, f.x * air0 * dt, f.y * air0 * dt, e.R, e.H, 0.3)[0]
		var gy := Phys.ground_at(e.pos.x, e.pos.y, e.pos.z, e.R); var drop := e.pos.y - gy
		if int(k.jumps) == 1 and e.vy < 1.0 and above > 0.5: e.vy = 10.0; k.jumps = 2; Snd.play("swoosh", 0.6, e.pos)
		if e.vy < -2.5 and drop > 3.0: k.glide = true
		if bool(k.glide): e.vy = maxf(e.vy, -2.5)
		e.vy -= 19.0 * dt; e.pos.y = maxf(gy, e.pos.y + e.vy * dt)
		var cl := Phys.ceil_at(e.pos.x, e.pos.y - e.vy * dt, e.pos.z, e.R, e.H)
		if e.pos.y + e.H > cl: e.pos.y = cl - e.H; e.vy = minf(e.vy, 0.0)
		if e.pos.y <= gy: e.vy = 0.0
		k.air = e.pos.y > gy
		_walk(e, 0.0, dt, e.los and bool(k.glide), at)   # (gliding it aims at you as it shoots)
	e.vel *= exp(-dt * 6.0); _turn(e, face_yaw, 8.0, dt)
	# shooting: on its feet or gliding
	e.react -= dt
	if e.los and e.react <= 0.0 and (grounded or bool(k.glide)):
		if smg:
			if dist < 34.0: _burst(e, dt, 6, 9, 0.08, 1.2, 1.9, 80.0, 6.0, 0.55 + dist * 0.03, "toy_shot_smg")
		elif dist < 13.0:
			e.fire_t -= dt * share(e)
			if e.fire_t <= 0.0:
				e.fire_t = rnd(1.6, 2.2); var mz := en.muzzle_of(e)
				for i in 6: proj.bullet(mz, Vector3(player.pos.x, player.pos.y + 1.2, player.pos.z), 70.0, 6.0 * e.dmg_mul, 0.9 + dist * 0.05, "them", "shotgun")   # (its pump water gun)
				Snd.play("toy_shot_shotgun", 1.0, mz); k.reveal = 1.5; fig_shot(e)

# ---------------- an action figure's body and its poses (FigureArt: 1.62.0) ----------------
## its body (FigureArt's rig, the owner's photographs) under its node, in its colours (tint: FigureArt.TINT's form) with its
## gun (on a phone in its next-finest pieces from the start, as lod has it there: its finest never made); its hit spheres
## (they go down with it as it crouches to aim: _fig_pose); the mesh it is drawn with far off
func _fig_rig(e: Enemies.Foe, tint: String, gun: String) -> void:
	var R := FigureArt.fig_rig(e.g, ToyBot.mat(), tint, gun, 1 if en.phone else 0); var k := e.k
	k.fig = R; k.tint = tint.get_slice("_", 1); k.acc = tint.get_slice("_", 0)   # (its plates' colour, what chips off it; its suit's)
	k.sy = 1.0; k.act = "stand"; k.act_w = 1.0; k.air = false; k.chute = 0.0; k.sway_t = 0.0; k.pump_t = 9.0; k.pumped = 2
	e.upper = R.upper; e.head = R.head; e.leg_l = R.thigh_l; e.leg_r = R.thigh_r; e.arm_l = R.uarm_l; e.arm_r = R.uarm_r
	e.parts = [_hpart(Vector3(0, 1.65, 0.0), 0.155, 1.0, true), _hpart(Vector3(0, 1.3, 0), 0.3), _hpart(Vector3(0, 0.97, 0), 0.22, 0.9), _hpart(Vector3(0, 0.5, 0), 0.25, 0.7)]
	k.base_y = [1.65, 1.3, 0.97, 0.5]; e.eye_h = FIG_EYE; e.muzzle = FigureArt.muzzle(R)
	var f := MeshInstance3D.new(); f.name = "Far"; f.material_override = ToyBot.mat(); f.visible = false; f.set_meta("body", true); e.g.add_child(f); e.far = f; e.is_far = false
	if e.casts >= 0: MoonShadow.caster(f, e.casts == 1)
	k.far_key = ""; _fig_far(e, "stand")

## it has fired its water gun (here, or in a team match): its pump goes back and home again (FigureArt.pump_at)
func fig_shot(e: Enemies.Foe) -> void:
	if not e.k.has("fig") or not (e.k.fig as Dictionary).has("pump"): return
	e.k.pump_t = 0.0; e.k.pumped = 0

## far off: the one mesh of it as it is now (standing, a step of its run, aiming, in the air, under its parachute, carrying),
## in its colours with its gun, made once and shared by them all (FigureArt.far)
func _fig_far(e: Enemies.Foe, key: String) -> void:
	if e.far == null or key == str(e.k.far_key): return
	var R: Dictionary = e.k.fig
	e.k.far_key = key; (e.far as MeshInstance3D).mesh = FigureArt.far(key, str(R.role), str(R.tint))
## which of its far meshes is its now (FigureArt.POSES): what it is doing (a run in four steps; aiming as it runs, a run)
func _fig_far_key(e: Enemies.Foe) -> String:
	var act := str(e.k.get("act", "stand"))
	if act.ends_with("run"): return "run" + str(posmod(int(floor(e.walk / (TAU / 4.0))), 4))
	return act if act in ["aim", "air", "glide", "carry"] else "stand"

## its pose for what it is doing now: under its parachute, in the air (a jump), carrying something over its head (a team
## match's battery), running (its gun at the low ready, or aiming as it goes), aiming, standing; one to the next in a fifth of
## a second. Its parachute comes out of its pack as it starts to glide and goes back in on the ground; its water gun's pump
## goes back and home after a shot, with their sounds. Far off only which far mesh shows; a little way off posed a little
## less often
func _fig_pose(e: Enemies.Foe, sp: float, dt: float, aim: bool, at = null) -> void:
	var k := e.k; var R: Dictionary = k.fig
	e.walk += dt * sp * 2.6; e.flinch = maxf(0.0, e.flinch - dt * 5.0)
	var air := bool(k.get("air", false)); var glide := air and bool(k.get("glide", false))
	var act := "stand"
	if glide: act = "glide"
	elif air: act = "air"
	elif k.get("carrying") != null: act = "carry"
	elif sp > 0.3: act = "arun" if aim else "run"
	elif aim: act = "aim"
	if act != str(k.act): k.act = act; k.from = k.get("last", null); k.act_w = 0.0
	k.act_w = minf(1.0, float(k.act_w) + dt / ACT_BLEND)
	var ch := float(k.chute); var want := 1.0 if glide else 0.0; var moving := ch != want
	if moving:
		if want > ch and ch <= 0.0: Snd.play("toy_chute", 0.8, e.pos + Vector3(0, 1.6, 0))   # (it bursts out of its pack)
		ch = move_toward(ch, want, dt / (CHUTE_OPEN if want > ch else CHUTE_FOLD)); k.chute = ch
	if ch > 0.0: k.sway_t = float(k.sway_t) + dt
	var pump := 0.0
	if float(k.pump_t) < 0.6:   # the water gun's pump after a shot: back, and home again
		k.pump_t = float(k.pump_t) + dt; pump = FigureArt.pump_at(float(k.pump_t)); var pt := float(k.pump_t)
		if int(k.pumped) == 0 and pt >= 0.12: k.pumped = 1; Snd.play("toy_wpump_back", 0.7, en.muzzle_of(e))
		elif int(k.pumped) == 1 and pt >= 0.32: k.pumped = 2; Snd.play("toy_wpump_home", 0.7, en.muzzle_of(e))
		moving = true
	if e.is_far: _fig_far(e, _fig_far_key(e)); return
	k.pose_t = float(k.get("pose_t", 0.0)) + dt
	if e.dist > NEAR and float(k.pose_t) < 0.05 and float(k.act_w) >= 1.0 and k.has("last") and not moving: return   # (a little way off: twenty times a second is enough)
	k.pose_t = 0.0
	var pitch := 0.0
	if at != null:
		var d: Vector3 = (at as Vector3) - (e.pos + Vector3(0, 1.4 * e.scale * float(k.sy), 0)); pitch = clampf(atan2(d.y, maxf(Vector2(d.x, d.z).length(), 0.1)), -0.6, 0.9)
	var amp := clampf(sp / 3.0, 0.45, 1.0); var gun: String = R.role; var P: Dictionary
	match act:
		"glide": P = FigureArt.glide(pitch if aim else -0.3, gun)
		"air": P = FigureArt.air(gun)
		"carry": P = FigureArt.carry(e.walk, amp if sp > 0.3 else 0.0, gun)
		"run": P = FigureArt.run(e.walk, amp, gun)
		"arun": P = FigureArt.aim_run(e.walk, amp, pitch, gun)
		"aim": P = FigureArt.aim(pitch, gun)
		_: P = FigureArt.stand(gun)
	if float(k.act_w) < 1.0 and k.get("from") != null: P = ToyArt.blend(k.from, P, smoothstep(0.0, 1.0, float(k.act_w)))
	P.pump = pump; k.last = P
	FigureArt.pose(R, P)
	FigureArt.set_chute(R, ch, sin(float(k.sway_t) * 2.3) * 0.09 * ch)
	if e.flinch > 0.0: (R.upper as Node3D).rotation.x -= e.flinch * 0.25
	e.muzzle = FigureArt.muzzle(R)
	var sy := FigureArt.head_y(R) / FigureArt.STAND_HEAD; k.sy = sy; e.H = 1.8 * e.scale * sy; e.eye_h = FIG_EYE * sy
	for i in 4: e.parts[i].o.y = float(k.base_y[i]) * sy   # the hit spheres go down with it

# ---------------- brick figures: their look and their ways ----------------
## the classic block figure of the owner's photograph (BrickArt: 1.64.0) in its colours (BrickArt.TINT's form: body_legs),
## its toy pistol in its right hand
func _blk_rig(e: Enemies.Foe, tint: String) -> void:
	var R := BrickArt.blk_rig(e.g, ToyBot.mat(), tint, 1 if en.phone else 0); var k := e.k
	k.blk = R; k.tint = tint.get_slice("_", 0); k.acc = tint.get_slice("_", 1)   # (its body's colour, what chips off it and the bricks it sheds; its legs')
	k.act = "stand"; k.act_w = 1.0; k.idle = ""; k.idle_t = 0.0; k.idle_cd = brng.randf_range(1.0, IDLE_GAP.y); k.kick = 0.0; k.crack = 0
	e.upper = R.body; e.head = R.head; e.leg_l = R.leg_l; e.leg_r = R.leg_r; e.arm_l = R.arm_l; e.arm_r = R.arm_r
	e.parts = [_hpart(Vector3(0, 1.53, 0), 0.2, 1.0, true), _hpart(Vector3(0, 1.0, 0), 0.3), _hpart(Vector3(0, 0.6, 0), 0.24, 0.9), _hpart(Vector3(0, 0.26, 0), 0.26, 0.7)]
	e.eye_h = BLK_EYE; e.muzzle = BrickArt.muzzle(R)
	var f := MeshInstance3D.new(); f.name = "Far"; f.material_override = ToyBot.mat(); f.visible = false; f.set_meta("body", true); e.g.add_child(f); e.far = f; e.is_far = false
	if e.casts >= 0: MoonShadow.caster(f, e.casts == 1)
	k.far_key = ""; _blk_far(e, "stand")

## far off: the one mesh of it as it is now (standing, a step of its walk, aiming, climbing, carrying), in its colours, made
## once and shared by them all (BrickArt.far)
func _blk_far(e: Enemies.Foe, key: String) -> void:
	if e.far == null or key == str(e.k.far_key): return
	e.k.far_key = key; (e.far as MeshInstance3D).mesh = BrickArt.far(key, str(e.k.blk.tint))
## which of its far meshes is its now (BrickArt.POSES): what it is doing (a walk in four steps; aiming as it walks, a walk;
## waving, looking round or nodding, standing)
func _blk_far_key(e: Enemies.Foe) -> String:
	var act := str(e.k.get("act", "stand"))
	if act.ends_with("walk"): return "walk" + str(posmod(int(floor(e.walk / (TAU / 4.0))), 4))
	return act if act in ["aim", "climb", "carry"] else "stand"

## its pose for what it is doing now: climbing a wall (its hands up it in turn), carrying something over its head (a team
## match's battery), walking stiff-legged with its arms swinging against its legs, aiming its pistol (walking or standing),
## standing; standing about before it has seen you, now and then it waves, looks round or nods (the owner's film). One pose
## to the next in a fifth of a second. A shot at its head knocks it back on its neck, a hit makes it start; far off only
## which far mesh shows; a little way off posed a little less often
const IDLES := {"wave": BrickArt.WAVE_T, "look": BrickArt.LOOK_T, "nod": BrickArt.NOD_T}
func _blk_pose(e: Enemies.Foe, sp: float, dt: float, aim: bool, at = null) -> void:
	var k := e.k; var R: Dictionary = k.blk
	e.walk += dt * sp * BLK_STRIDE; e.flinch = maxf(0.0, e.flinch - dt * 5.0); k.kick = maxf(0.0, float(k.kick) - dt * 3.0)
	var act := "stand"
	if bool(k.get("climb", false)): act = "climb"
	elif k.get("carrying") != null: act = "carry"
	elif sp > 0.3: act = "awalk" if aim else "walk"
	elif aim: act = "aim"
	if act == "stand" and not e.alert:   # standing about: now and then a wave, a look round, a nod
		if str(k.idle) == "":
			k.idle_cd = float(k.idle_cd) - dt
			if float(k.idle_cd) <= 0.0: k.idle = IDLES.keys()[brng.randi_range(0, IDLES.size() - 1)]; k.idle_t = 0.0
		else:
			k.idle_t = float(k.idle_t) + dt
			if float(k.idle_t) >= float(IDLES[k.idle]): k.idle = ""; k.idle_cd = brng.randf_range(IDLE_GAP.x, IDLE_GAP.y)
		if str(k.idle) != "": act = str(k.idle)
	elif str(k.idle) != "": k.idle = ""; k.idle_cd = brng.randf_range(IDLE_GAP.x, IDLE_GAP.y)
	if act != str(k.act): k.act = act; k.from = k.get("last", null); k.act_w = 0.0
	k.act_w = minf(1.0, float(k.act_w) + dt / ACT_BLEND)
	if e.is_far: _blk_far(e, _blk_far_key(e)); return
	k.pose_t = float(k.get("pose_t", 0.0)) + dt
	var still := float(k.act_w) >= 1.0 and e.flinch <= 0.0 and float(k.kick) <= 0.0
	if e.dist > NEAR and float(k.pose_t) < 0.05 and still and k.has("last"): return   # (a little way off: twenty times a second is enough)
	k.pose_t = 0.0
	var pitch := 0.0
	if at != null:
		var d: Vector3 = (at as Vector3) - (e.pos + Vector3(0, BrickArt.SHO.y * e.scale, 0)); pitch = clampf(atan2(d.y, maxf(Vector2(d.x, d.z).length(), 0.1)), -0.6, 0.9)
	var amp := clampf(sp / 3.0, 0.45, 1.0); var P: Dictionary
	match act:
		"climb": P = BrickArt.climb(e.walk)
		"carry": P = BrickArt.carry(e.walk, amp if sp > 0.3 else 0.0)
		"walk": P = BrickArt.walk(e.walk, amp)
		"awalk": P = BrickArt.aim_walk(e.walk, amp, pitch)
		"aim": P = BrickArt.aim(pitch)
		"wave": P = BrickArt.wave(float(k.idle_t))
		"look": P = BrickArt.look(float(k.idle_t))
		"nod": P = BrickArt.nod(float(k.idle_t))
		_: P = BrickArt.stand()
	if float(k.act_w) < 1.0 and k.get("from") != null: P = ToyArt.blend(k.from, P, smoothstep(0.0, 1.0, float(k.act_w)))
	k.last = P
	if e.flinch > 0.0 or float(k.kick) > 0.0:   # (a start: its head back and its arms out a little; a shot at its head, its head knocked back)
		P = P.duplicate(); var hd: Vector3 = P.head; hd.x -= e.flinch * 0.3 + float(k.kick) * 0.45; P.head = hd
		P.arm_l = float(P.arm_l) + e.flinch * 0.25; P.arm_r = float(P.arm_r) + e.flinch * 0.25
	BrickArt.pose(R, P)
	e.muzzle = BrickArt.muzzle(R)

# ---------------- wind-up robots: their driving ----------------
func _rc(e: Enemies.Foe, dt: float, dist: float, to: Vector2) -> void:
	_rc_drive(e, dt, dist, to)
	if e.k.has("bot"): _bot_act(e, dt, dist, to)   # (what it does over its treads)

func _rc_drive(e: Enemies.Foe, dt: float, dist: float, to: Vector2) -> void:
	var k := e.k
	e.head.rotation.z += dt * (4.0 + float(k.v) * 2.0)   # the key turns faster the faster it goes
	var near: bool = e.los and dist < float(e.T.sight)
	# where it wants to go: at you when you are close and it can see you (to ram you); otherwise driving about, a new way every
	# few seconds, the most open of the ways round it (1.35.0, the owner's: it used to pick any way at all, and in a corner it
	# picked the walls again and again and kept running into them)
	var want_yaw := atan2(to.x, to.y)
	if not near:
		k.wander_t = float(k.get("wander_t", 0.0)) - dt
		if float(k.wander_t) <= 0.0: k.heading = _rc_pick(e, false); k.wander_t = rnd(2.5, 5.0)
		want_yaw = float(k.heading)
	# its feelers, ten times a second: something in front of its nose within reach (further the faster it goes), it swings for
	# the more open side, the harder the nearer it is; nose to a wall with no way past on either side, it backs out
	k.probe_t = float(k.get("probe_t", 0.0)) - dt
	if float(k.back_t) <= 0.0 and float(k.probe_t) <= 0.0:
		k.probe_t = 0.1; k.avoid = 0.0
		var reach := maxf(3.0, float(k.v) * RC_LOOK + 1.5); var f0 := _rc_free(e, e.yaw, reach)
		if f0 < reach:
			var fl := _rc_free(e, e.yaw + 0.7, reach); var fr := _rc_free(e, e.yaw - 0.7, reach)
			if f0 < 1.0 and maxf(fl, fr) < 1.8: _rc_back(e, _rc_pick(e, true))
			else:
				k.avoid = (1.0 if fl >= fr else -1.0) * lerpf(0.5, 1.5, 1.0 - f0 / reach)
				if not near: k.heading = wrapf(e.yaw + signf(float(k.avoid)) * 1.3, -PI, PI); k.wander_t = maxf(float(k.wander_t), 1.5)   # (and keeps going that way a while)
	var before := e.pos
	if float(k.back_t) > 0.0:
		# backing out: slowly, the nose swinging round to the way it will go next; backed into something, it is off forward again
		k.back_t = float(k.back_t) - dt; k.v = minf(RC_REV, float(k.v) + RC_ACCEL * 2.0 * dt); var rv: float = k.v
		_turn(e, float(k.get("rev_yaw", e.yaw)), 2.6, dt)
		var bh := Vector2(sin(e.yaw), cos(e.yaw)); var bc := Vector2(e.vel.x, e.vel.z).lerp(-bh * rv, 1.0 - exp(-dt * 10.0)); e.vel.x = bc.x; e.vel.z = bc.y
		if en._ground_move(e, bc.x, bc.y, dt): k.back_t = 0.0; e.vel.x = 0.0; e.vel.z = 0.0
		e.g.rotation.z = lerpf(e.g.rotation.z, 0.0, 1.0 - exp(-dt * 8.0)); return
	# the longer it runs the faster it goes (not so fast just driving about); it cannot turn sharply at speed, so it swings wide (and slides)
	k.v = minf(RC_TOP if near else maxf(RC_WANDER, float(k.v) - RC_ACCEL * dt), float(k.v) + RC_ACCEL * dt); var v: float = k.v
	var turn := lerpf(6.0, 1.3, clampf(v / RC_TOP, 0.0, 1.0)); var av := float(k.get("avoid", 0.0))
	_turn(e, want_yaw if av == 0.0 else e.yaw + av, turn * (1.6 if av != 0.0 else 1.0), dt)
	var head := Vector2(sin(e.yaw), cos(e.yaw)); var slide := lerpf(12.0, 2.2, clampf(v / RC_TOP, 0.0, 1.0))
	var cur := Vector2(e.vel.x, e.vel.z).lerp(head * v, 1.0 - exp(-dt * slide)); e.vel.x = cur.x; e.vel.z = cur.y
	var blocked := en._ground_move(e, cur.x, cur.y, dt)
	if blocked: k.v = v * 0.35; e.vel.x *= 0.3; e.vel.z *= 0.3   # into something: nearly all its speed gone
	# stuck (pressing into a wall or a corner and getting nowhere for a third of a second): it backs out
	var moved := Vector2(e.pos.x - before.x, e.pos.z - before.z).length()
	k.stuck = float(k.get("stuck", 0.0)) + dt if moved < maxf(v, 1.0) * dt * 0.3 else maxf(0.0, float(k.get("stuck", 0.0)) - dt * 2.0)   # (sliding along a wall is not stuck)
	if float(k.stuck) > 0.3: _rc_back(e, _rc_pick(e, true))
	# the ram: harder the faster it is going; then it backs off, facing you, and comes again
	if near and float(k.back_t) <= 0.0 and v > 5.0 and dist < en.stop_dist(e) + 0.5 and absf(player.pos.y - e.pos.y) < 1.5:
		player.hurt((10.0 + 15.0 * clampf(v / RC_TOP, 0.0, 1.0)) * e.dmg_mul, e.pos, "body"); Snd.play("thud", 1.0, e.pos); Snd.play("metal", 1.0, e.pos)
		player.vel.x += to.x / dist * (4.0 + v * 0.5); player.vel.z += to.y / dist * (4.0 + v * 0.5)
		k.v = 0.0; e.vel = Vector3.ZERO; _rc_back(e, atan2(to.x, to.y), 1.5); k.v = 0.0
	e.g.rotation.z = clampf(-(head.x * cur.y - head.y * cur.x) * 0.02, -0.08, 0.08)   # leaning in the slide (a little: it is tall)

## how far the way is open along `yaw` from the car's nose, up to `reach`: the nearest wall, piece of furniture or block at its
## body's height, down the middle and both sides of it (its width)
func _rc_free(e: Enemies.Foe, yaw: float, reach: float) -> float:
	var d := Vector3(sin(yaw), 0.0, cos(yaw)); var side := Vector3(d.z, 0.0, -d.x) * 0.42
	var o := Vector3(e.pos.x, e.pos.y + 0.3, e.pos.z) + d * 0.8; var best := reach
	for s: float in [0.0, 1.0, -1.0]:
		if Phys.raycast_static(o + side * s, d, best): best = Phys.rh_t
	return best

## a way to drive: the most open of twelve round it (out to 24 m), rather on than back (backing out: the most open of all); out
## near the room's walls, rather back in towards the middle of the room than along them
func _rc_pick(e: Enemies.Foe, any: bool) -> float:
	var best := e.yaw; var top := -1.0; var a0 := rnd(0.0, TAU / 12.0)
	var inward := Vector2(-e.pos.x, -e.pos.z).normalized(); var edge := clampf((maxf(absf(e.pos.x), absf(e.pos.z)) - 40.0) / 20.0, 0.0, 1.0)
	for i in 12:
		var a := wrapf(a0 + i * TAU / 12.0, -PI, PI); var free := _rc_free(e, a, 24.0)
		var sc := free * rnd(0.8, 1.0) * (1.0 if any else 1.0 - 0.4 * absf(wrapf(a - e.yaw, -PI, PI)) / PI)
		sc *= 1.0 + 0.5 * edge * maxf(0.0, Vector2(sin(a), cos(a)).dot(inward))
		if sc > top: top = sc; best = a
	return best

## nose to a wall or into a corner (or just after a ram): back out for a while, the nose swinging round to `yaw`, which is then
## the way it drives on
func _rc_back(e: Enemies.Foe, yaw: float, t := RC_REV_T) -> void:
	var k := e.k; k.back_t = t; k.rev_yaw = yaw; k.heading = yaw; k.wander_t = maxf(float(k.get("wander_t", 0.0)), t + 1.5); k.stuck = 0.0; k.avoid = 0.0
	k.v = minf(float(k.v), RC_REV)

## broken, its battery bursts: sparks out of its chest for anyone close (in the team modes, anyone of the other side: one of
## ours never hurts you)
func rc_burst(e: Enemies.Foe) -> void:
	var c := Vector3(e.pos.x, e.pos.y + 1.0 * e.scale, e.pos.z)
	if fx: fx.spark(c); fx.spark(c + Vector3(0.3, 0.2, 0)); fx.spark(c + Vector3(-0.2, 0.3, 0.2))
	Snd.play("toy_boom", 0.7, c); Music.blast(c)
	var team := str(e.k.get("team", "them"))
	if tm != null and e.k.has("team"): tm.blast_units(c, SPARK_R, SPARK_DMG, team)
	if team != "them": return
	var d := c.distance_to(Vector3(player.pos.x, player.pos.y + 0.9, player.pos.z))
	if d < SPARK_R and Phys.line_of_sight(c, Vector3(player.pos.x, player.pos.y + 1.0, player.pos.z)): player.hurt(SPARK_DMG * (1.0 - 0.5 * d / SPARK_R), c, "body")

# ---------------- a wind-up robot over its treads (ToyBot: the owner's film) ----------------
## its body (ToyBot's rig) under its node, its hit spheres (its key's goes round with its upper body), and what it is drawn
## with far off: its lower body as one mesh, its upper body as one mesh in its pose turned on that as the rig's own is, and
## its clear cover
func _bot_rig(e: Enemies.Foe, tint: String) -> void:
	var R := ToyBot.bot_rig(e.g, ToyBot.mat(), ToyBot.glass_mat(), tint); var k := e.k
	k.bot = R; k.tint = tint; k.act = "drive"; k.act_w = 1.0; k.waist = 0.0; k.ph = 0.0; k.throw_t = -1.0; k.launch_t = -1.0; k.fired = 0; k.steam_t = 0.0
	k.salute_t = 0.0; k.salute_cd = arng.randf_range(2.0, SALUTE_GAP.y); k.bomb_cd = arng.randf_range(3.0, BOMB_GAP.x); k.pod_cd = arng.randf_range(3.0, POD_GAP.x)
	e.upper = R.upper; e.head = R.key; e.body = R.lower   # (its key turns as it goes, and runs wild as it falls: ToyBreak)
	e.parts = [_hpart(Vector3(0, 1.72, 0.02), 0.31, 1.0, true), _hpart(Vector3(0, 1.08, 0.0), 0.37), _hpart(Vector3(0, 0.62, 0.0), 0.3, 0.9),
		_hpart(Vector3(ToyBot.TREAD_X, 0.27, 0.0), 0.42, 0.7), _hpart(Vector3(-ToyBot.TREAD_X, 0.27, 0.0), 0.42, 0.7), _hpart(KEY_HIT, 0.25, 1.0, true)]
	e.eye_h = 1.77; e.muzzle = ToyBot.muzzle(R)
	var f := MeshInstance3D.new(); f.name = "Far"; f.mesh = ToyBot.far_lower(tint); f.material_override = ToyBot.mat(); f.visible = false; e.g.add_child(f)
	var up := Node3D.new(); up.name = "FarUp"; up.rotation_order = EULER_ORDER_YXZ; up.position = Vector3(0, ToyBot.TURRET_Y, 0); f.add_child(up)
	var fm := MeshInstance3D.new(); fm.name = "FarUpper"; fm.material_override = ToyBot.mat(); up.add_child(fm)
	var fg := MeshInstance3D.new(); fg.name = "FarGlass"; fg.mesh = ToyBot.far_glass(); fg.material_override = ToyBot.glass_mat(); fg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; fg.set_meta("no_cast", true); up.add_child(fg)
	e.far = f; e.is_far = false; k.far_up = up; k.far_mi = fm; k.far_key = ""
	_bot_far(e)

## as the room starts: the robots' meshes made for the colours they are in, all of them now (ToyBot.warm); every piece a
## soldier is drawn with at each of its three levels of detail, with what a fall reads of them (their corners, what they are
## made of: ToyArt.corners, RaceArt.arrays), so that none of it is made in the fight: the first soldier a little way off,
## the first helmet shot off, the first fall (each was a fiftieth of a second or more, the web's longer); and the action
## figures' in their colours with their guns, and the meshes they are drawn with far off (FigureArt.warm); the brick figures'
## likewise, with what they burst into (BrickArt.warm)
const SOLDIER_PARTS := ["base", "hips", "torso", "torso_bare", "head", "head_bare", "uarm_l", "uarm_r", "farm_l", "farm_r", "fist_l", "fist_r", "flat_r",
	"rifle", "rifle_sniper", "thigh_l", "thigh_r", "shin_l", "shin_r", "foot_l", "foot_r", "grenade"]
func warm() -> void:
	var tints := {}; var soldiers := false; var figs := {}; var guns := {}; var blks := {}
	for e in en.list + (tm.allies as Array if tm != null else []):   # (the team modes: ours in their blues too)
		if e.k.has("bot"): tints[str(e.k.tint)] = true
		if e.k.has("rig"): soldiers = true
		if e.k.has("fig"): figs[str(e.k.fig.tint)] = true; guns[str(e.k.fig.role)] = true
		if e.k.has("blk"): blks[str(e.k.blk.tint)] = true
	if not tints.is_empty(): ToyBot.warm(tints.keys())
	if not blks.is_empty(): BrickArt.warm(blks.keys(), [1, 2] if en.phone else [0, 1, 2])   # (a brick figure's pieces, its far meshes, its shards: BrickArt.warm; a phone's never its finest)
	if not figs.is_empty(): FigureArt.warm(figs.keys(), guns.keys(), [1, 2] if en.phone else [0, 1, 2])   # (an action figure's pieces, its far meshes: FigureArt.warm; a phone's never its finest)
	if soldiers:
		for nm: String in SOLDIER_PARTS:
			for lod in 3: ToyArt.part(nm, lod)
			ToyArt.corners(nm); RaceArt.arrays(ToyArt.part(nm, 1))
		for nm: String in ["helmet", "canteen"]: ToyArt.part(nm, 0); ToyArt.part(nm, 1)   # (as they fly off him)
	LivingFoes.warm(self)   # (1.90.0: the living room's nine, every kind's meshes and shaders made now, behind the loading card)

## far off: its upper body's one mesh for what it is doing now (ToyBot.pose_of's names), turned on its waist as the rig's is
func _bot_far(e: Enemies.Foe) -> void:
	if e.far == null: return
	var k := e.k; var key := str(k.act)
	if key != str(k.far_key): k.far_key = key; (k.far_mi as MeshInstance3D).mesh = ToyBot.far_upper(key, str(k.tint))
	var ru: Node3D = k.bot.upper; (k.far_up as Node3D).rotation = Vector3(ru.rotation.x, ru.rotation.y, 0.0)

## what a robot does over its treads (where they take it is _rc_drive's): once it has seen you its upper body turns to you on
## its waist and it fires its blaster at you in threes and fours (a green bolt, a green flash at its muzzle), and now and then
## sends its two missiles up out of its back to come down on you, or throws its silver bomb; driving about before it has seen
## you it salutes now and then (the film's). Steam from its exhaust as it goes, a flame at full speed
func _bot_act(e: Enemies.Foe, dt: float, dist: float, to: Vector2) -> void:
	var k := e.k
	k.pod_cd = float(k.pod_cd) - dt; k.bomb_cd = float(k.bomb_cd) - dt; k.salute_t = maxf(0.0, float(k.salute_t) - dt)
	var face := wrapf(atan2(to.x, to.y) - e.yaw, -PI, PI)
	k.waist = move_toward(float(k.waist), clampf(face, -WAIST_MAX, WAIST_MAX) if e.alert else 0.0, WAIST * dt)
	var aimed := absf(wrapf(face - float(k.waist), -PI, PI)) < 0.3; var seen: bool = e.alert and e.los and dist < GUN_R
	if float(k.throw_t) >= 0.0: _bot_throwing(e, dt)
	elif float(k.launch_t) >= 0.0: _bot_launching(e, dt)
	elif seen and aimed:
		e.react -= dt
		if e.react <= 0.0:
			# now and then its bomb (you neither too near nor too far, about its own height) or its missiles, not in the middle of a burst
			if float(k.bomb_cd) <= 0.0 and e.burst <= 0 and dist > BOMB_NEAR and dist < BOMB_FAR and absf(player.pos.y - e.pos.y) < 3.0: _bot_throw(e)
			elif float(k.pod_cd) <= 0.0 and e.burst <= 0 and dist > POD_NEAR and dist < POD_FAR: _bot_launch(e)
			else: _burst(e, dt, 3, 4, 0.13, 1.5, 2.3, BOLT_V, BOLT_DMG, 0.3 + dist * 0.025, "toy_blaster")
	else:
		e.react = maxf(e.react, 0.4)
		if not e.alert and float(k.salute_t) <= 0.0:   # before it has seen you: a salute now and then as it goes
			k.salute_cd = float(k.salute_cd) - dt
			if float(k.salute_cd) <= 0.0: k.salute_t = SALUTE_T; k.salute_cd = arng.randf_range(SALUTE_GAP.x, SALUTE_GAP.y)
	var act := "drive"
	if float(k.throw_t) >= 0.0: act = "throw"
	elif float(k.launch_t) >= 0.0: act = "launch"
	elif seen: act = "aim"
	elif e.alert: act = "armed"
	elif float(k.salute_t) > 0.0: act = "salute"
	_bot_pose(e, act, dt)
	_bot_steam(e, dt)

## its pose for what it is doing (ToyBot's), one to the next in a fifth of a second; its upper body turned on its waist; its
## treads run on as far as each side has gone (its middle's way along its nose, and the turn), its gears turn. Far off only
## which far mesh shows; a little way off posed twenty times a second
func _bot_pose(e: Enemies.Foe, act: String, dt: float) -> void:
	var k := e.k; var R: Dictionary = k.bot
	var lp: Vector3 = k.get("last_pos", e.pos); var mv := e.pos - lp; k.last_pos = e.pos
	var turn := wrapf(e.yaw - float(k.get("last_yaw", e.yaw)), -PI, PI); k.last_yaw = e.yaw
	var fwd := mv.x * sin(e.yaw) + mv.z * cos(e.yaw); k.ph = float(k.ph) + absf(fwd) * 2.4; e.walk += absf(fwd) * 1.6   # (its walk: a wet tread squeaks as it goes, ToyBreak)
	e.flinch = maxf(0.0, e.flinch - dt * 5.0); R.face_hold = maxf(0.0, float(R.face_hold) - dt)
	if act != str(k.act): k.act = act; k.from = k.get("last", null); k.act_w = 0.0
	k.act_w = minf(1.0, float(k.act_w) + dt / ACT_BLEND)
	var ru: Node3D = R.upper; ru.rotation.y = float(k.waist)
	if not e.is_far:
		ToyBot.roll(R, fwd - turn * ToyBot.TREAD_X, fwd + turn * ToyBot.TREAD_X)
		ToyBot.spin(R, dt, 1.2 + absf(float(k.v)) * 0.5)
		k.pose_t = float(k.get("pose_t", 0.0)) + dt
		if not (e.dist > NEAR and float(k.pose_t) < 0.05 and float(k.act_w) >= 1.0 and k.has("last")):
			k.pose_t = 0.0
			var amp := clampf(absf(float(k.v)) / RC_WANDER, 0.3, 1.0); var P: Dictionary
			match act:
				"aim": P = ToyBot.aim(_bot_pitch(e))
				"armed": P = ToyBot.drive(float(k.ph), amp, true)
				"salute": P = ToyBot.salute()
				"throw": P = ToyBot.throw(float(k.throw_t))
				"launch": P = ToyBot.launch(float(k.launch_t))
				_: P = ToyBot.drive(float(k.ph), amp)
			if float(k.act_w) < 1.0 and k.get("from") != null: P = ToyArt.blend(k.from, P, smoothstep(0.0, 1.0, float(k.act_w)))
			k.last = P; ToyBot.pose(R, P)
			if e.flinch > 0.0: ru.rotation.x -= e.flinch * 0.15
	else: _bot_far(e)
	e.muzzle = ToyBot.muzzle(R)
	(e.parts[5] as Dictionary).o = Basis(Vector3.UP, float(k.waist)) * KEY_HIT   # (its key goes round with its upper body)

## how far up its blaster points at you (radians; in the team modes at whom or what it aims)
func _bot_pitch(e: Enemies.Foe) -> float:
	var mz := en.muzzle_of(e); var at := Vector3(player.pos.x, player.pos.y + 1.25, player.pos.z)
	if tm != null and e.k.has("team") and e.k.get("aim_pt") != null: at = e.k.aim_pt
	var d := at - mz
	return clampf(atan2(d.y, maxf(Vector2(d.x, d.z).length(), 0.1)), -0.6, 0.9)

## where a robot's bomb or missiles are sent: where you will be in `ahead` seconds; in the team modes where whom it fights will
## be (gone, where it last aimed)
func _bot_lead(e: Enemies.Foe, ahead: float) -> Vector3:
	if tm == null or not e.k.has("team"): return player.pos + Vector3(player.vel.x, 0.0, player.vel.z) * ahead
	var f = e.k.get("foe")
	if f != null and tm.alive(f): var v: Vector3 = tm.vel_of(f); return tm.feet(f) + Vector3(v.x, 0.0, v.z) * ahead
	var at = e.k.get("aim_pt")
	if at != null: return Vector3((at as Vector3).x, maxf((at as Vector3).y - 1.0, e.pos.y), (at as Vector3).z)
	return e.pos + Vector3(sin(e.yaw), 0.0, cos(e.yaw)) * 10.0

## a point of its upper body (in that body's frame) where it is in the room
func _bot_at(e: Enemies.Foe, p: Vector3) -> Vector3:
	return (e.g.global_transform if e.g.is_inside_tree() else e.g.transform) * ToyBot.up_point(e.k.bot, p)

## its silver bomb: it winds up with its right claw, throws it at you over the top of the arc (ToyBot.RELEASE) and follows through
func _bot_throw(e: Enemies.Foe) -> void:
	var k := e.k; k.throw_t = 0.0; k.thrown = false; k.bomb_cd = arng.randf_range(BOMB_GAP.x, BOMB_GAP.y); k.salute_t = 0.0
	(k.bot.bomb as Node3D).visible = true; e.react = 0.6
func _bot_throwing(e: Enemies.Foe, dt: float) -> void:
	var k := e.k; var R: Dictionary = k.bot; k.throw_t = float(k.throw_t) + dt / BOMB_T
	if not bool(k.thrown) and float(k.throw_t) >= ToyBot.RELEASE:
		k.thrown = true; var b: Node3D = R.bomb; b.visible = false
		var hand: Vector3 = b.global_position if b.is_inside_tree() else e.pos + Vector3(0, 2.0 * e.scale, 0)
		proj.toy_nade(hand, _bot_lead(e, 0.6), Color("c9ced6"), BOMB_DMG * e.dmg_mul, BOMB_R, ToyBot.part("bomb", 1), ToyBot.mat(), str(k.get("team", "them")))
		Snd.play("toy_click", 1.0, hand); k.reveal = 1.5
		if tm != null and k.has("team"): tm.mode.on_shot(e)
	if float(k.throw_t) >= 1.0: k.throw_t = -1.0; (R.bomb as Node3D).visible = false

## its two missiles: it braces and sends them up out of the pods on its back, one and then the other, to come down by you
func _bot_launch(e: Enemies.Foe) -> void:
	var k := e.k; k.launch_t = 0.0; k.fired = 0; k.pod_cd = arng.randf_range(POD_GAP.x, POD_GAP.y); k.salute_t = 0.0; e.react = 0.6
func _bot_launching(e: Enemies.Foe, dt: float) -> void:
	var k := e.k; k.launch_t = float(k.launch_t) + dt / POD_T
	var due := 0 if float(k.launch_t) < 0.3 else (1 if float(k.launch_t) < 0.5 else 2)
	while int(k.fired) < due:
		var i := int(k.fired); k.fired = i + 1
		var mouth := _bot_at(e, ToyBot.PODS[i]); var up := (_bot_at(e, ToyBot.PODS[i] + Vector3(0, 1.0, -0.3)) - mouth).normalized()
		var side := Vector3(cos(e.yaw), 0.0, -sin(e.yaw)) * (1.2 if i == 0 else -1.2)   # (the two land either side of where you will be)
		var team := str(k.get("team", "them")); var chase = player if tm == null or not k.has("team") else k.get("foe")   # (whom where it comes down follows)
		proj.toy_missile(mouth, up, _bot_lead(e, 0.8) + side, POD_DMG * e.dmg_mul, POD_R, side, team, chase)
		Snd.play("toy_pods", 1.0, mouth); k.reveal = 1.5
		if tm != null and k.has("team"): tm.mode.on_shot(e)
	if float(k.launch_t) >= 1.0: k.launch_t = -1.0

## steam from its exhaust as it drives, more the faster it goes, and a flame at full speed; only where it is drawn near (its own
## draws, not the game's)
func _bot_steam(e: Enemies.Foe, dt: float) -> void:
	if fx == null or brk == null or e.is_far or not e.g.visible or e.dist > 30.0: return
	var k := e.k; var v := absf(float(k.v)); var full := v > RC_TOP * 0.8
	k.steam_t = float(k.steam_t) - dt
	if float(k.steam_t) > 0.0 and not full: return
	var mouth := _bot_at(e, ToyBot.EXHAUST); var out := (_bot_at(e, ToyBot.EXHAUST + Vector3(0.0, 0.4, -1.0)) - mouth).normalized()
	if float(k.steam_t) <= 0.0:
		k.steam_t = lerpf(0.5, 0.15, clampf(v / RC_TOP, 0.0, 1.0))
		brk.bit(mouth, STEAM, arng.randf_range(0.8, 1.2), out * 0.7 + Vector3(arng.randf_range(-0.15, 0.15), arng.randf_range(0.5, 0.9), arng.randf_range(-0.15, 0.15)), 0.05, 0.2, -0.4, false, 1.2)
	if full: fx.glow(mouth, out * 1.4, 0.1, 0.075, 0.02, Color(1.0, 0.55, 0.15, 0.95))

# ---------------- a wind-up robot of the team modes (1.46.0) ----------------
## on its treads: the match says which way it wants to face and how fast it may go (on its way to where its mode sends it,
## or flat out at someone to ram). It gathers speed as the room's own do, slows quicker, cannot turn sharply at speed (it
## swings wide and slides), and backs out when it has stuck (its way then worked out again). slip: the floor's (a soda puddle)
func team_drive(e: Enemies.Foe, dt: float, want_yaw: float, top: float, slip := Vector2.ZERO) -> void:
	var k := e.k
	e.head.rotation.z += dt * (4.0 + float(k.v) * 2.0)   # (its key: faster the faster it goes)
	var before := e.pos
	if float(k.back_t) > 0.0:   # backing out (as _rc_drive's), the nose swinging round to the way it will go
		k.back_t = float(k.back_t) - dt; k.v = minf(RC_REV, float(k.v) + RC_ACCEL * 2.0 * dt); var rv: float = k.v
		_turn(e, float(k.get("rev_yaw", e.yaw)), 2.6, dt)
		var bh := Vector2(sin(e.yaw), cos(e.yaw)); var bc := Vector2(e.vel.x, e.vel.z).lerp(-bh * rv, 1.0 - exp(-dt * 10.0)); e.vel.x = bc.x; e.vel.z = bc.y
		if en._ground_move(e, bc.x + slip.x, bc.y + slip.y, dt): k.back_t = 0.0; e.vel.x = 0.0; e.vel.z = 0.0
		if float(k.back_t) <= 0.0: k.v = 0.0
		e.g.rotation.z = lerpf(e.g.rotation.z, 0.0, 1.0 - exp(-dt * 8.0)); return
	var v: float = k.v
	v = minf(top, v + RC_ACCEL * dt) if v < top else maxf(top, v - TEAM_BRAKE * dt)
	k.v = v
	_turn(e, want_yaw, lerpf(6.0, 1.3, clampf(v / RC_TOP, 0.0, 1.0)), dt)
	var head := Vector2(sin(e.yaw), cos(e.yaw)); var slide := lerpf(12.0, 2.2, clampf(v / RC_TOP, 0.0, 1.0))
	var cur := Vector2(e.vel.x, e.vel.z).lerp(head * v, 1.0 - exp(-dt * slide)); e.vel.x = cur.x; e.vel.z = cur.y
	var blocked := en._ground_move(e, cur.x + slip.x, cur.y + slip.y, dt)
	if blocked: k.v = v * 0.35; e.vel.x *= 0.3; e.vel.z *= 0.3   # into something: nearly all its speed gone
	# stuck (pressing into something and getting nowhere for 0.6 s): it backs out, and its way is worked out again from there
	var moved := Vector2(e.pos.x - before.x, e.pos.z - before.z).length(); var st := float(k.get("stuck", 0.0))
	if top > 0.5: st = st + dt if moved < maxf(v, 1.0) * dt * 0.3 else maxf(0.0, st - dt * 2.0)
	else: st = 0.0
	k.stuck = st
	if st > 0.6:
		k.unstick = int(k.get("unstick", 0)) + 1   # (each time the other way round: the same corner is not met again the same way)
		_rc_back(e, wrapf(want_yaw + (0.6 if int(k.unstick) % 2 == 0 else -0.6), -PI, PI)); k.repath = true; k.think_t = 0.0
	e.g.rotation.z = clampf(-(head.x * cur.y - head.y * cur.x) * 0.02, -0.08, 0.08)   # leaning in the slide

## over its treads: its upper body turns on its waist to whom it fights (tg: the match's pick, the nearest of the other side in
## sight) and it fires its blaster at him in threes and fours, or sends its two missiles up out of its back, or throws its
## silver bomb, as the room's own do at you; nobody to fight, it turns to what the mode gives it to shoot at (spare: a
## fortress, a robot, a trap on the track), else now and then salutes. still: it must keep still (bedtime)
func team_act(e: Enemies.Foe, dt: float, tg, spare, still := false) -> void:
	var k := e.k
	k.pod_cd = float(k.pod_cd) - dt; k.bomb_cd = float(k.bomb_cd) - dt; k.salute_t = maxf(0.0, float(k.salute_t) - dt)
	if still and (float(k.throw_t) >= 0.0 or float(k.launch_t) >= 0.0):   # (frozen mid-throw: it keeps its bomb)
		k.throw_t = -1.0; k.launch_t = -1.0; (k.bot.bomb as Node3D).visible = false
	var at = tm.aim_at(tg) if tg != null else spare
	k.foe = tg
	if at != null: k.aim_pt = at
	var face := 0.0
	if at != null: face = wrapf(atan2((at as Vector3).x - e.pos.x, (at as Vector3).z - e.pos.z) - e.yaw, -PI, PI)
	k.waist = move_toward(float(k.waist), clampf(face, -WAIST_MAX, WAIST_MAX), WAIST * dt)
	var aimed := at != null and absf(wrapf(face - float(k.waist), -PI, PI)) < 0.3
	if float(k.throw_t) >= 0.0: _bot_throwing(e, dt)
	elif float(k.launch_t) >= 0.0: _bot_launching(e, dt)
	elif tg != null and aimed:
		e.react -= dt
		if e.react <= 0.0:
			var tp: Vector3 = tm.feet(tg); var fd := Vector2(tp.x - e.pos.x, tp.z - e.pos.z).length()
			if float(k.bomb_cd) <= 0.0 and e.burst <= 0 and fd > BOMB_NEAR and fd < BOMB_FAR and absf(tp.y - e.pos.y) < 3.0: _bot_throw(e)
			elif float(k.pod_cd) <= 0.0 and e.burst <= 0 and fd > POD_NEAR and fd < POD_FAR: _bot_launch(e)
			elif fd < GUN_R: tm._burst(e, tg, dt)
	elif tg == null and spare != null and aimed:
		e.fire_t -= dt
		if e.fire_t <= 0.0: e.fire_t = rnd(0.5, 0.8); tm._shot_at(e, spare, ToyMatch.GUNS.blaster)
	else:
		e.react = maxf(e.react, 0.4); e.burst = 0
		if at == null and not still and float(k.salute_t) <= 0.0:   # nobody to fight: a salute now and then as it goes
			k.salute_cd = float(k.salute_cd) - dt
			if float(k.salute_cd) <= 0.0: k.salute_t = SALUTE_T; k.salute_cd = arng.randf_range(SALUTE_GAP.x, SALUTE_GAP.y)
	if at != null or still: k.salute_t = 0.0
	var act := "armed"
	if float(k.throw_t) >= 0.0: act = "throw"
	elif float(k.launch_t) >= 0.0: act = "launch"
	elif at != null: act = "aim"
	elif float(k.salute_t) > 0.0: act = "salute"
	elif float(k.v) < 0.5 and not still: act = "drive"
	_bot_pose(e, act, dt)
	_bot_steam(e, dt)

# ---------------- brick figures ----------------
func _brick(e: Enemies.Foe, dt: float, dist: float, to: Vector2, face_yaw: float) -> void:
	var k := e.k; var T := e.T
	# a quiet moment (nobody has hit it for 4 s and it cannot see you) snaps its bricks back on
	if float(k.quiet) > 5.0 and not e.los and e.hp < e.max_hp: e.hp = e.max_hp; k.shed = 0; e.bar.visible = false; e.bar.reset(); Snd.play("toy_click", 1.0, e.pos); brk.dress(e)
	# a shed brick underfoot goes back on at once
	if e.hp < e.max_hp:
		for i in range(bricks.size() - 1, -1, -1):
			if (bricks[i].pos as Vector3).distance_to(e.pos) < 1.1: e.hp = minf(e.max_hp, e.hp + e.max_hp / 4.0); k.shed = int((1.0 - e.hp / e.max_hp) * 4.0); (bricks[i].n as Node3D).queue_free(); bricks.remove_at(i); Snd.play("toy_click", 1.0, e.pos); brk.dress(e); break
	if not e.alert: _walk(e, 0.0, dt, false); en._ground_move(e, 0.0, 0.0, dt); return
	var f := to / dist; var fwd := 1.0 if dist > 20.0 else (-0.6 if dist < 8.0 else 0.0); var above := player.pos.y - e.pos.y
	if not e.los and dist > 6.0: fwd = 1.0
	# hurt, and a brick of its own is lying close: it goes for the brick first
	if e.hp < e.max_hp * 0.7:
		for b in bricks:
			var bv := Vector2(b.pos.x - e.pos.x, b.pos.z - e.pos.z)
			if bv.length() < 9.0 and absf(b.pos.y - e.pos.y) < 1.0: f = bv.normalized(); fwd = 1.2; break
	e.strafe_t -= dt
	if e.strafe_t <= 0.0: e.strafe *= -1.0; e.strafe_t = rnd(1.0, 2.6)
	var sp: float = T.speed; var mvx := (f.x * fwd - f.y * e.strafe * 0.35) * sp; var mvz := (f.y * fwd + f.x * e.strafe * 0.35) * sp
	var blocked := en._ground_move(e, mvx + e.vel.x, mvz + e.vel.z, dt); e.vel *= exp(-dt * 6.0)
	# a wall in the way with you beyond or above it: its studs grip and it walks straight up
	var top := -1.0
	if blocked and fwd > 0.0 and (above > 0.5 or not e.los): top = _climb_top(e, f)
	k.climb = top > e.pos.y + 0.05
	if bool(k.climb):
		e.vy = 0.0; e.pos.y = minf(top, e.pos.y + 3.2 * dt)
		if e.pos.y >= top - 0.06: e.pos = Phys.move_xz(e.pos, f.x * 0.7, f.y * 0.7, e.R, e.H, 0.5)[0]   # over the edge onto the top
	_turn(e, face_yaw, 6.0, dt); _walk(e, 2.0 if bool(k.climb) else sqrt(mvx * mvx + mvz * mvz), dt, e.los)
	e.react -= dt
	if e.los and dist < 40.0 and e.react <= 0.0 and not bool(k.climb): _burst(e, dt, 2, 3, 0.16, 1.2, 2.0, 75.0, 9.0, 0.4 + dist * 0.03, "toy_shot_pistol")
	# a little wall of bricks to shoot from behind, when it has you in sight and nothing to hide behind
	k.wall_cd = float(k.wall_cd) - dt
	if float(k.wall_cd) <= 0.0 and e.los and dist > 7.0 and dist < 34.0 and not bool(k.climb):
		k.wall_cd = rnd(9, 14); _build_wall(e, f)

## the top of the wall in front, if a brick figure can climb it: no taller than 10 m, room to stand on top, nothing overhead on the way
func _climb_top(e: Enemies.Foe, f: Vector2) -> float:
	var px := e.pos.x + f.x * (e.R + 0.25); var pz := e.pos.z + f.y * (e.R + 0.25)
	var b := Phys.collide_at(px, e.pos.y + 0.1, pz, 0.15, 1.6)
	if b == null or b.maxy - e.pos.y > 10.0: return -1.0
	if Phys.collide_at(px, b.maxy + 0.05, pz, e.R, e.H) != null: return -1.0
	if Phys.ceil_at(e.pos.x, e.pos.y, e.pos.z, e.R, e.H) < b.maxy + e.H: return -1.0
	return b.maxy

func _build_wall(e: Enemies.Foe, f: Vector2) -> void:
	if walls.filter(func(c): return not c.dead).size() >= WALL_MAX: return
	var x := e.pos.x + f.x * 1.3; var z := e.pos.z + f.y * 1.3; var y := Phys.ground_at(x, e.pos.y + 0.6, z, 0.3)
	if absf(y - e.pos.y) > 0.6 or Vector2(x - player.pos.x, z - player.pos.z).length() < 2.5: return
	var along_x := absf(f.y) >= absf(f.x)   # the wall stands across the line to you
	var hx := 1.0 if along_x else 0.25; var hz := 0.25 if along_x else 1.0
	if Phys.collide_at(x, y + 0.05, z, 1.0, 1.2) != null: return
	var n := Node3D.new(); n.position = Vector3(x, y, z); en.add_child(n)
	var cols := ["e63946", "f4d35e", "3d7dca", "5fbf8f"]; var parts := []
	for row in 3:
		for i in 2:
			var c: String = cols[(row + i) % 4]; var o := -0.5 + i
			parts.push_back([0.98, 0.38, 0.5, o, 0.2 + row * 0.4, 0.0, c] if along_x else [0.5, 0.38, 0.98, 0.0, 0.2 + row * 0.4, o, c])
			if row == 2:
				for so in [-0.25, 0.25]: parts.push_back([0.18, 0.08, 0.18, o + so, 1.22, 0.0, c] if along_x else [0.18, 0.08, 0.18, 0.0, 1.22, o + so, c])   # studs on top
	var mi := MeshInstance3D.new(); mi.mesh = Gfx.merge_boxes(parts); mi.material_override = en._mat; n.add_child(mi)
	var rec := {"idx": -1, "hp": 60.0, "x": x, "z": z, "y": y, "dead": false, "wall": true, "node": n}
	rec.b = Phys.add_collider(x - hx, y, z - hz, x + hx, y + 1.2, z + hz, "wood", rec); world.crates.push_back(rec); walls.push_back(rec)
	Snd.play("toy_click", 1.0, n.position); Snd.play("toy_mag_in", 1.0, n.position)

## hurt: at every quarter of its health gone a brick drops off and lies where it fell
func on_hurt(e: Enemies.Foe) -> void:
	if LivingFoes.owns(e.type): LivingFoes.on_hurt(self, e); return
	e.k.quiet = 0.0; e.k.reveal = maxf(float(e.k.reveal), 1.0)
	if e.type == "soldier": e.k.still = 0.0
	if e.type != "brick" or not e.alive or e.hp <= 0.0: return
	var want := int((1.0 - e.hp / e.max_hp) * 4.0)
	while int(e.k.shed) < want:
		e.k.shed = int(e.k.shed) + 1
		var a := rnd(0, TAU); var p := Vector3(e.pos.x + cos(a) * rnd(0.8, 1.6), 0, e.pos.z + sin(a) * rnd(0.8, 1.6)); p.y = Phys.ground_at(p.x, e.pos.y + 0.6, p.z, 0.2)
		var n := Node3D.new(); n.position = p; en.add_child(n)
		var mi := MeshInstance3D.new(); mi.mesh = BrickArt.part("brick", 1, str(e.k.blk.tint)) if e.k.has("blk") else BrickArt.part("brick", 1); mi.material_override = ToyBot.mat()   # (a two-stud brick in its body's colour: BrickArt's)
		n.add_child(mi); n.rotation.y = a; bricks.push_back({"n": n, "pos": p, "t": 0.0}); Snd.play("toy_click", 1.0, p)

## things lying about: you tread on a shed brick and it is gone (nobody snaps it back on)
func tick(dt: float) -> void:
	brk.tick(dt)
	if world.toy is ToyLiving: LivingFoes.tick(self, dt)   # (1.90.0: its flocks, its squads, its shots, its traps)
	for i in range(bricks.size() - 1, -1, -1):
		var b: Dictionary = bricks[i]; b.t += dt
		if (b.pos as Vector3).distance_to(player.pos) < 0.9 or b.t > 40.0: (b.n as Node3D).queue_free(); bricks.remove_at(i)
