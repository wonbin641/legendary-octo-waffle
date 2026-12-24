class_name ToyLiving
extends RefCounted
## Stage 5-3's place (5-4's till the yard went, 1.92.0), the living room at dusk (1.90.0, B-85: the guide "장난감 세계 거실(스테이지 5-4) 제작 지시서"
## (download/stage5-4-living-room-guide.md) and "이대로 스테이지5-4 만들어. 최고화질 3d 모델링과 최고화질 그래픽으로."): a family
## living room at a toy's size (1/16: a real centimetre 0.16 m), made the room's way, the kitchen's and the
## bathroom's: what stands in the way, the gimmicks, the toy airship and the crates here, every piece drawn by LivingArt where
## it stands. The room's clock is the grandfather clock: everything that strikes falls on a bar's first beat of its waltz
## (WaltzClock). Five parts, as the guide lays them out:
##  north: the media console (open under it: the march's hiding place), the television on the wall over it, the tower
##    speakers, the LP crates up to its top, the walnut bowl (its shells prick), the toy basket in the corner;
##  east: the grandfather clock, the two built-in bookshelves (the north one climbed by flights of books from board to board,
##    the south one reached by the catapult), the fireplace between them (its fire burns, the bellows on its hearth throw you
##    up onto the mantel);
##  west: the two windows, the low sun coming through them (the first's deep sill with its cacti over the hot radiator, the
##    second's window seat and its cushion, the floor vent under it throwing you up), the monstera, the armchair, the arc lamp,
##    the gramophone (its record turning: you ride it);
##  the middle: the round rug, the coffee table (open under it: hiding), the pouf up its picture books, the spinning-top
##    stadium, the L-shaped sofa and its chaise, the console table behind it;
##  south: the upright piano (its keys sound as you walk them) and its bench up a stack of sheet music, the arch to the hall
##    (a baby gate across it), where you come down.
## The toy airship goes round the room at the height of the bookshelf's fourth board (DECK_Y): its gondola a platform you
## ride, its envelope's ridge another; two strings of fairy lights run from the bookshelves' crowns down to the sofa's back
## and the coffee table (lines you slide down). Where these differ from the guide (each said in the README's 5-3 section):
## every step climbed is 0.5 at most (walked up, as the bathroom's; the guide's 0.9 asked for a jump on every one); the
## bookshelf's flights run in a lane of their own behind a walkway; the airship's round turns west past the south bookshelf's
## end (its stern swung through the shelf at the guide's corner); the walnut bowl, the catapults and the bellows moved so that
## each lands where it says.

const HALF := 70.0
const WALL_H := 46.0
const FLOOR_Y := 0.0
const RUG_TOP := 0.25
const HEARTH_Y := 0.8
const POUF_Y := 6.4
const SEAT_Y := 7.0
const CONSOLE_Y := 8.0
const CONSOLE_FOOT := 3.2
const BENCH_Y := 8.0
const SIDE_Y := 8.8
const ARM_Y := 10.0
const KEYS_Y := 11.5
const TABLE_Y := 12.0
const GRAMO_Y := 12.8
const BACK_Y := 13.6
const SILL_Y := 14.4
const SPEAKER_Y := 16.0
const MANTEL_Y := 19.2
const SHELF_Y := [5.6, 11.2, 16.8, 22.4, 28.0]   # the bookshelves' boards (each BOARD thick under its top)
const BOARD := 0.4
const DECK_Y := 22.4                             # the airship's deck: the fourth board's height, so you step across
const CROWN_Y := 32.0
const PICTURE_RAIL_Y := 37.0
const ROD_Y := 40.0
const BEAM_Y := 43.4                             # the ceiling beams' undersides (to the ceiling at WALL_H)
const BEAM_RAIL_Y := 43.1                        # the brass track under each beam (its web up to the beam): the marionettes' rail
const RAIL_R := 0.09                             # the beams' tracks and the chandelier's hoop (the curtain rods are thicker: LivingArt)
const STEP_RISE := 0.5                           # never more for a step you climb (walked up)
const CLEAR := 1.8

## the tactical map's names, where they are
const NAMES := [["TV와 수납장", 0.0, -66.0], ["괘종시계와 책장", 60.0, -48.0], ["벽난로", 58.0, 0.0], ["창가", -62.0, -6.0], ["둥근 러그", -2.0, -12.0], ["소파와 피아노", 2.0, 40.0]]

# ---------- where the living room's pieces stand (LivingArt draws them there) ----------
const CONSOLE := [-22.0, -70.0, 22.0, -63.0]     # the media console: [minx, minz, maxx, maxz], CONSOLE_FOOT .. CONSOLE_Y, its legs
const CONSOLE_LEGS := [-21.0, 21.0]               # (four, as the guide has them: at its ends, along its front and its back, at z -69.2 and -63.8)
const TV := [-9.8, -70.0, 9.8, -69.2, 15.2, 26.4] # the television on the wall over it: x from, z from, x to, z to, y from, y to
const SPEAKERS := [[-32.0, -69.0, -26.0, -63.0], [26.0, -69.0, 32.0, -63.0]]   # the tower speakers, 0 .. SPEAKER_Y
const LP := [-22.0, -18.0, -63.0, 16]            # the LP crates up to the console: x from, to, their top's north edge, how many
const LP_RUN := 0.6
const BASKET := Vector3(-54.0, 0.0, -56.0)       # the toy basket in the corner
const BASKET_R := 7.0
const BASKET_H := 7.0
const BOWL := Vector3(11.0, CONSOLE_Y, -66.5)    # the walnut bowl on the console, the shells scattered by it (they prick: a tack)
const BOWL_R := 2.2
const SHELLS := Vector3(15.5, CONSOLE_Y, -65.8)
const CLOCK := [54.0, -66.0, 62.0, -60.0]        # the grandfather clock, its hood's top at CROWN_Y; it faces the room (+z)
const SHELF_N := [64.0, -58.0, 70.0, -28.0]      # the two built-in bookshelves, their crowns at CROWN_Y
const SHELF_S := [64.0, 28.0, 70.0, 58.0]
const SIDE_T := 0.6                              # their ends' panels this thick; their plinths PLINTH high
const PLINTH := 0.5
const WALK := [64.0, 65.9]                       # along their front, a walkway (x from, to) on every board
const LANE := [65.9, 68.5]                       # behind it the lane the north one's flights climb in (books where they don't)
## the north bookshelf's flights of books, board to board: [its foot's y, its top's y, the way it climbs (-1 north, +1
## south), where its first step starts (z)]; each comes up through a notch in the board it reaches. Each starts a metre in
## from the end panel: a landing of bare board at its foot, where you turn off the walkway into the lane (a body 0.72 wide
## can't step sideways onto a first step only FLIGHT_RUN deep against the panel: it would stand on the second too)
const FLIGHTS := [[PLINTH, 5.6, -1.0, -29.6], [5.6, 11.2, 1.0, -56.4], [11.2, 16.8, -1.0, -29.6], [16.8, 22.4, 1.0, -56.4],
	[22.4, 28.0, -1.0, -29.6], [28.0, CROWN_Y, 1.0, -56.4]]
const FLIGHT_RUN := 0.6
const CHIMNEY := [62.0, -22.0, 70.0, 22.0]       # the chimney breast, to the ceiling
const FIREBOX := [-9.0, 9.0, HEARTH_Y, 12.8, 68.0]   # its opening: z from, to, y from, to, its back (x)
const HEARTH := [54.0, -14.0, 62.0, 14.0]        # the slate hearth before it, HEARTH_Y high
const MANTEL := [58.0, -20.0, 63.0, 20.0]        # the mantel shelf, MANTEL_Y - 1.2 .. MANTEL_Y
const PILASTERS := [[60.0, -20.0, 62.0, -16.0], [60.0, 16.0, 62.0, 20.0]]   # its legs, to MANTEL_Y - 1.2
const FENDER := [60.6, -9.0, 61.0, 9.0, 1.6]     # the fire's fender on the hearth: x from, z from, x to, z to, its top
const FIRE := Vector3(65.5, HEARTH_Y, 0.0)       # where the fire burns (a tack: it slows you and hurts)
const FIRE_R := 4.2
const LOG_BASKET := Vector3(50.0, 0.0, 24.0)       # the wicker basket of logs on the floor south of the hearth
const BELLOWS := Vector3(56.0, HEARTH_Y, -10.0)  # the bellows on the hearth (their top BELLOWS_TOP: a step up): they throw you up
const BELLOWS_TOP := 1.25                        # onto the mantel (2.08 s: over its edge at 20.4, down on it at about
const BELLOWS_VEL := Vector3(1.6, 28.4, -0.8)    # (59.3, 19.2, -11.7)), unless the airship's gondola is over the hearth
const WINDOW_A := [-70.0, -42.0, -66.8, -18.0]   # the west windows: [minx, minz, maxx, maxz]; the first's deep sill SILL_Y (its slab
const WINDOW_B := [-70.0, 6.0, -66.8, 30.0]      # 0.8 thick over the radiator), the second's seat to SILL_Y, its cushion SEAT_CUSHION
const SEAT_CUSHION := 15.0
const GLASS_TOP := 36.0                          # their glass from the sill (the cushion) up to here, 2 x 3 panes
const RADIATOR := [-69.0, -40.0, -66.0, -20.0, 1.2, 10.0]   # under the first: x from, z from, x to, z to, y from, y to (hot)
const CACTI := [-39.5, -36.5, -20.5]             # the cacti on the first's sill (at x -68.4): their spines prick
const MONSTERA := Vector3(-60.0, 0.0, -4.0)      # the monstera in its pot (its leaves up to 16, reaching 8 out: no collider)
const MONSTERA_R := 4.5
const POT_H := 6.4
const VENT := Vector3(-62.0, 0.0, 18.0)          # the floor vent: its warm air throws you up onto the window seat (1.58 s: over
const VENT_VEL := Vector3(-3.6, 24.5, 0.0)       # the seat's edge at 15.8, down on its cushion at about (-67.7, 15, 18))
const ARMCHAIR := [-54.0, 32.0, -38.0, 46.0]     # the armchair: its back along its west side to ARM_BACK, its arms ARM_Y + 0.5
const ARM_BACK := 15.0
const SIDE_W := [-36.0, 40.0, -30.0, 46.0]       # the side table by it, SIDE_Y
const MAGS := [-30.5, 37.0, 14]                  # the magazines stacked up to the armchair's seat from the east: x from, z, how many
const MAGS_FIRST := 1.2                          # the first pile this deep: the sofa's arm is at its foot, so you step onto it from its side
const ARC_LAMP := Vector3(-62.0, 0.0, 42.0)      # the arc lamp's marble foot; its arc over the armchair to its shade at ARC_SHADE
const ARC_SHADE := Vector3(-50.0, 28.0, 40.0)
const GRAMOPHONE := [-66.0, 46.0, -54.0, 58.0]   # the gramophone's cabinet, GRAMO_Y; its turntable TURNTABLE (you ride it round)
const TURNTABLE := Vector3(-60.0, GRAMO_Y + 0.6, 52.0)
const TURN_R := 3.8
const REV_S := 0.12                              # (turns a second: about 33 the minute's real 33 1/3 at a toy's size)
const TURN_HUM := 24.0                           # its rumble heard this far off (Snd.loop, louder as you near it)
const RUG := Vector3(-2.0, 0.0, -12.0)           # the round rug, RUG_TOP high
const RUG_R := 28.0
const COFFEE := [-16.0, -22.0, 6.0, -12.0]       # the coffee table, its top SEAT_Y - 1 .. SEAT_Y on turned legs (open under it)
const POUF := Vector3(11.0, 0.0, -17.0)          # the pouf (springy: a bed), up a stack of picture books from the south
const POUF_R := 4.2
const BOOKS_UP := [9.0, 13.0, -13.0, 13]         # the picture books: x from, to, their top's north edge, how many (0.75 deep)
const STADIUM := Vector3(-30.0, 0.0, -34.0)      # the spinning tops' stadium: its dish STADIUM_FLOOR, its rim STADIUM_RIM
const STADIUM_R := 5.5
const STADIUM_FLOOR := 0.3
const STADIUM_RIM := 0.5
const SOFA := [-30.0, 26.0, 26.0, 42.0]          # the sofa: its seat SEAT_Y (three cushions, beds), its back along its south side
const SOFA_BACK := [-30.0, 38.0, 26.0, 42.0]     # to BACK_Y, its arms to ARM_Y; on legs SOFA_LEGS high
const SOFA_LEGS := 0.9
const CHAISE := [-30.0, 4.0, -14.0, 26.0]        # its chaise to the north, SEAT_Y, up a heap of floor cushions from the rug
const TABLE := [-22.0, 45.0, 18.0, 49.0]         # the console table behind it, its top TABLE_Y - 1 .. TABLE_Y
const PIANO := [24.0, 60.0, 52.0, 70.0]          # the upright piano, its top MANTEL_Y; its keys KEYS over KEYS_Y - 1.2 .. KEYS_Y
const KEYS := [26.0, 56.0, 50.0, 60.0]
const WHITE_KEYS := 52
const BENCH := [30.0, 48.0, 46.0, 54.0]          # its bench, BENCH_Y, up a stack of song books from the north; sheet music on it
## from the bench up to the keys (1.97.0, C-5: till then the stack ended 2.3 m short of them and you fell between): the sheet
## music's stack (x from, to, z from, its last step's end), SHEETS_N steps of SHEETS_RUN, and on it the big song book laid
## across the gap onto the keys' fronts (x from, z from, x to, z to), SONGBOOK_H thick
const SHEETS := [35.5, 40.5, 49.3, 53.9]
const SHEETS_N := 7
const SHEETS_RUN := 0.5
const SONGBOOK := [35.6, 52.95, 40.4, 56.85]
const SONGBOOK_H := 0.35
const ARCH := [-46.0, -20.0, 36.0]               # the arch to the hall in the south wall: x from, to, its top; a baby gate across it
const GATE_H := 12.0
## the piano's notes, white key by white key from its west end: a G major pentatonic over two octaves and more
const SCALE := [55, 57, 59, 62, 64, 67, 69, 71, 74, 76, 79]
const NOTE_GAP := 0.333                          # (at most three notes a second, as the guide's)
## the clock: the hands at 6:55 when you come down; at SEVEN_AT seconds of play it strikes seven (LivingFx)
const CLOCK_START := 6.0 * 3600.0 + 55.0 * 60.0
const SEVEN_AT := 300.0

## the toy airship's round (the room's train: its corners in the order it goes, at the deck's height; it turns each on an
## arc SHIP_TURNS round, loop()): along the north bookshelf, past the chimney, along the south bookshelf, west past its end
## over the piano, round over the sofa and the windows, back along the north side. (Its sweep keeps 1.2 m from every
## collider, L-12: by the bookshelves at x 60.3 and over the mantel at x 58.5, and the steps between the two long, so the
## envelope's ends never swing into the crowns' boards or the chimney's corners as it turns.)
const AIRSHIP := [Vector3(60.3, DECK_Y, -58.0), Vector3(60.3, DECK_Y, -34.0), Vector3(58.5, DECK_Y, -24.0), Vector3(58.5, DECK_Y, 26.0),
	Vector3(60.3, DECK_Y, 38.0), Vector3(60.3, DECK_Y, 62.0), Vector3(20.0, DECK_Y, 62.0), Vector3(-38.0, DECK_Y, 50.0),
	Vector3(-50.0, DECK_Y, 4.0), Vector3(-40.0, DECK_Y, -46.0), Vector3(0.0, DECK_Y, -52.0)]
## how round it turns each corner (the arc's radius, as far as its sides leave room): the two at the bookshelves' far ends
## wide, so the envelope's tail comes round clear of their crowns
const SHIP_TURNS := [20.0, 8.0, 8.0, 8.0, 8.0, 20.0, 8.0, 8.0, 8.0, 8.0, 8.0]
const SHIP_SPEED := 4.5
const SHIP_HUM := 30.0                          # its propeller heard this far off (Snd.loop, louder as it nears)
## the boxes it is (where it is turned): [along it, half its length, half its width, y from, y to]: its gondola's deck
## (GONDOLA_L x GONDOLA_W, its top DECK_Y), its envelope's body over it, its ridge's walkway on top (RIDGE_Y)
const GONDOLA_L := 6.0
const GONDOLA_W := 2.4
const RIDGE_Y := 29.2
const ENVELOPE := Vector3(12.0, 4.6, 4.6)        # (its length, width and height; its middle ENVELOPE_Y)
const ENVELOPE_Y := 26.9
const SHIP_PARTS := [[-2.0, 1.0, 1.2, 21.0, DECK_Y], [0.0, 1.0, 1.2, 21.0, DECK_Y], [2.0, 1.0, 1.2, 21.0, DECK_Y],
	[-3.33, 1.67, 1.74, 24.9, 28.4], [0.0, 1.67, 1.74, 24.9, 28.4], [3.33, 1.67, 1.74, 24.9, 28.4],
	[-2.0, 2.0, 0.7, 28.4, RIDGE_Y], [2.0, 2.0, 0.7, 28.4, RIDGE_Y]]
## the two strings of fairy lights you slide down: from over the south bookshelf's crown down to the sofa's back; from over
## the north one's down to the coffee table (from its south half, where the airship's round under it runs straight by the
## shelf: so a rider's feet pass 1.25 m and more over its ridge, L-12)
const ZIPS := [[Vector3(66.0, CROWN_Y + 2.0, 44.0), Vector3(0.0, 15.6, 40.0)], [Vector3(64.6, CROWN_Y + 2.0, -37.0), Vector3(-2.0, 9.0, -17.0)]]
## the catapults: on the floor by the stadium, throwing west onto the first window's sill; by the piano's bench, throwing
## east onto the south bookshelf's crown (each solved for gravity 19, over the edge it clears: _cat_vel). Both stand square to
## the room: colliders lie along the axes, so a turned catapult's rails swell and close the way in between them (1.97.0, C-5:
## the second stood turned 60 degrees till then, and walking in from its front threw you 3 times of 87)
const CATS := [[Vector3(-40.0, 0.0, -28.0), Vector3(-68.0, SILL_Y, -28.0), 2.0], [Vector3(46.0, 0.0, 40.0), Vector3(67.0, CROWN_Y, 40.0), 3.5]]

## where the enemies fly (LivingFoes): the origami cranes' and the marionettes' places in the air, and the marionettes'
## rails (the two ceiling beams, the curtain rods, the chandelier's ring)
const FLIGHT := {"garland": Vector3(-64, 34, -30), "chandelier": Vector3(0, 36, -8), "rod_b": Vector3(-64, 38, 18), "shelf_n": Vector3(66, 35, -44),
	"shelf_s": Vector3(66, 35, 44), "clock": Vector3(58, 35, -63), "tv": Vector3(0, 29.5, -67), "high_mid": Vector3(0, 40, 20),
	"high_east": Vector3(40, 40, -20), "high_west": Vector3(-40, 40, -10), "piano": Vector3(34.5, 23.5, 66.9)}
const CHANDELIER := Vector3(0.0, 38.0, -8.0)
const CHANDELIER_R := 9.0
static func rails() -> Dictionary:
	var ring := []
	for i in 24: var t := TAU * i / 24.0; ring.push_back(CHANDELIER + Vector3(cos(t), 0.0, sin(t)) * CHANDELIER_R)
	return {"beam_w": [Vector3(-22, BEAM_RAIL_Y, -40), Vector3(-22, BEAM_RAIL_Y, 30)], "beam_e": [Vector3(26, BEAM_RAIL_Y, -40), Vector3(26, BEAM_RAIL_Y, 30)],
		"rod_a": [Vector3(LivingArt.ROD_X, ROD_Y, -46), Vector3(LivingArt.ROD_X, ROD_Y, -14)], "rod_b": [Vector3(LivingArt.ROD_X, ROD_Y, 2), Vector3(LivingArt.ROD_X, ROD_Y, 34)], "chandelier": ring}

## under the media console or the coffee table, in their shade: the march's quiet verse there (ToyRoom.hiding), as under the
## bunk bed
static func under_cover(p: Vector3) -> bool:
	return p.y < CLEAR and ((absf(p.x) < 21.5 and p.z > -69.5 and p.z < -63.5) or (p.x > -15.5 and p.x < 5.5 and p.z > -21.5 and p.z < -12.5))

## the airship's round: AIRSHIP's corners turned on arcs SHIP_TURNS round (a point every 4 degrees of the turn, 7 at
## least), the two arcs on one side both narrowed where together they would take more than 95% of it
static func loop() -> Array:
	var out := []; var n := AIRSHIP.size(); var ths: Array[float] = []; var ts: Array[float] = []
	for i in n:
		var c: Vector3 = AIRSHIP[i]; var a: Vector3 = AIRSHIP[(i - 1 + n) % n]; var b: Vector3 = AIRSHIP[(i + 1) % n]
		var th := Vector2(c.x - a.x, c.z - a.z).normalized().angle_to(Vector2(b.x - c.x, b.z - c.z).normalized())
		ths.push_back(th); ts.push_back(float(SHIP_TURNS[i]) * tan(absf(th) / 2.0) if absf(th) >= 0.02 else 0.0)
	for i in n:
		var j := (i + 1) % n; var side := (AIRSHIP[i] as Vector3).distance_to(AIRSHIP[j])
		if ts[i] + ts[j] > 0.95 * side: var k := 0.95 * side / (ts[i] + ts[j]); ts[i] *= k; ts[j] *= k
	for i in n:
		var c: Vector3 = AIRSHIP[i]; var a: Vector3 = AIRSHIP[(i - 1 + n) % n]; var th := ths[i]
		if absf(th) < 0.02: out.push_back(c); continue
		var din := Vector2(c.x - a.x, c.z - a.z).normalized(); var r := ts[i] / tan(absf(th) / 2.0)
		var p0 := Vector2(c.x, c.z) - din * ts[i]; var cen := p0 + Vector2(-din.y, din.x) * signf(th) * r
		var a0 := (p0 - cen).angle(); var m := maxi(7, ceili(absf(th) / deg_to_rad(4.0)) + 1)
		for k in m:
			var q := cen + Vector2.from_angle(a0 + th * k / float(m - 1)) * r
			out.push_back(Vector3(q.x, c.y, q.y))
	return out

## the paper map's plan (ToyHud.plan_image): [what, minx, minz, maxx, maxz, colour], each hatched in crayon over the last
const PLAN := [
	["floor", -70.0, -70.0, 70.0, 70.0, "b98a5c"], ["rug", -30.0, -40.0, 26.0, 16.0, "8c2f2a"], ["console", -22.0, -70.0, 22.0, -63.0, "5a3722"],
	["speaker", -32.0, -69.0, -26.0, -63.0, "4a3020"], ["speaker", 26.0, -69.0, 32.0, -63.0, "4a3020"], ["basket", -61.0, -63.0, -47.0, -49.0, "b98d55"],
	["clock", 54.0, -66.0, 62.0, -60.0, "5a3722"], ["shelf", 64.0, -58.0, 70.0, -28.0, "2e5753"], ["chimney", 62.0, -22.0, 70.0, 22.0, "8a8178"],
	["hearth", 54.0, -14.0, 62.0, 14.0, "3b3f44"], ["shelf", 64.0, 28.0, 70.0, 58.0, "2e5753"], ["piano", 24.0, 56.0, 52.0, 70.0, "1d1a17"],
	["bench", 30.0, 48.0, 46.0, 54.0, "1d1a17"], ["gramophone", -66.0, 46.0, -54.0, 58.0, "6b4a2e"], ["armchair", -54.0, 32.0, -38.0, 46.0, "c9972f"],
	["sofa", -30.0, 26.0, 26.0, 42.0, "a4503a"], ["sofa", -30.0, 4.0, -14.0, 26.0, "a4503a"], ["table", -22.0, 45.0, 18.0, 49.0, "5a3722"],
	["coffee", -16.0, -22.0, 6.0, -12.0, "5a3722"], ["pouf", 6.8, -21.2, 15.2, -12.8, "d9c7a8"],
	["window", -70.0, -42.0, -66.8, -18.0, "cfe3f0"], ["window", -70.0, 6.0, -66.8, 30.0, "cfe3f0"],
]

var world: World
var G: Node3D
var parts: Array = []            # a team mode's boxes to merge into one mesh (none here: the sweep alone)
var pads: Array = []             # the vent's warm air and the bellows: {x, z, y, r, vel, kind}
var catapults: Array = []        # {x, z, y, vel, and CatArt.rig's}
var ziplines: Array = []         # {a, b, speed}
var tacks: Array = []            # the fire, the radiator, the cacti and the walnut shells: {x, z, r, y, kind}
var beds: Array = []             # the cushions, the pouf, the window seat: [minx, minz, maxx, maxz, y]
var pillows: Array = []          # the sofa's and the armchair's cushions you sink into (ToyRoom's pillows)
var train: Dictionary = {}       # the airship, as the room's train: {loop, t, speed, cars: [{n, body, b, b2, boxes, off, pos, engine, yaw, wheels}]}
var riding = null                # the line you are sliding down: {line, t}
var tm = null                    # the team mode played here (none: the sweep alone)
var train_hold := false          # (a team mode's: the airship keeps still)
var art: LivingArt
var fx: LivingFx                 # the room's light, its fire, its television, its sky and its small lights (LivingFx)
var pad_heads: Array = []        # the bellows' top and the vent's flaps, moving as they throw you (Node3D, by pads)
var keys: Dictionary = {}        # the piano's keys: {white: MultiMeshInstance3D, black: ..., dip: [per white key], last: index, gap}
var turntable: Node3D            # the record on the gramophone, turning
var clock: Dictionary = {}       # the clock's moving parts: {pend, hour, minute, second, bar}
var play_t := 0.0                # seconds of play (the clock's time: paused time does not count)
var struck := 0                  # the strokes of seven the clock has struck
var _press: Array = []
var _tack_t := 0.0
var _time := 0.0
var _vy := 0.0
var _turn := 0.0                 # how far the record has turned
var _prng := RandomNumberGenerator.new()   # (sounds' takes and pitches: nothing drawn from the game's own random numbers)

func _skip(what: String) -> bool: return tm != null and tm.mode.skips(what)

# ---------- building helpers (as ToyBathroom's) ----------
func solid(x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, kind := "wood") -> Phys.Box:
	return Phys.add_collider(x0, y0, z0, x1, y1, z1, kind)
## a round thing's collider, r round, its foot at 'at', h high: three boxes crossed (a + and a square turned), none past its
## round by more than a hair (ToyRoom's _round, one square 0.9 of its radius, stood out 0.27 r at its corners)
func _disc(at: Vector3, r: float, h: float, kind := "wood") -> void:
	# boxes whose corners stand on its round, more of them the wider it is (2 sqrt(r)): each side of their outline within
	# 0.6 m of the round wherever it shows (the "drawn where it stands" test: as three, a 4.9 m round's diagonal box stood a
	# metre in from it)
	var n := maxi(3, ceili(2.0 * sqrt(r)))
	for i in n:
		var a := (i + 0.5) * PI * 0.5 / n; var hx := r * cos(a); var hz := r * sin(a)
		Phys.add_collider(at.x - hx, at.y, at.z - hz, at.x + hx, at.y + h, at.z + hz, kind)
## a ring (r0 .. r1 out from 'at', h high): n boxes round it, each the bounds of its arc (they overlap: no gap between them)
func _ring(at: Vector3, r0: float, r1: float, h: float, kind: String, n: int) -> void:
	for i in n:
		var lo := Vector2(INF, INF); var hi := Vector2(-INF, -INF)
		for q in 9:
			var a := TAU * (i - 0.5 + q / 8.0) / n
			for r: float in [r0, r1]:
				var p := Vector2(at.x + cos(a) * r, at.z + sin(a) * r); lo = lo.min(p); hi = hi.max(p)
		Phys.add_collider(lo.x, at.y, lo.y, hi.x, at.y + h, hi.y, kind)
## a round thing in tiers as it narrows or widens: rings [Vector2(y over its foot, radius), ...] from its foot up, each tier
## between two rings as round as the narrower of them
func _tiers(at: Vector3, rings: Array, kind := "wood") -> void:
	for i in rings.size() - 1:
		var a: Vector2 = rings[i]; var b: Vector2 = rings[i + 1]
		_disc(at + Vector3(0.0, a.x, 0.0), minf(a.y, b.y), b.x - a.x, kind)
## a turned thing's colliders from its drawn outline (LivingArt.outline: [PackedVector2Array of (radius, height), ...] up its outer
## side): bands up it, each round (_disc) as wide as the outline through it, the outline in each within half again of its
## narrowest and 0.6 m of it (a neck its own band: the drawn thing within 0.6 m of each band's every side, L-08)
func _turned(at: Vector3, outline: Array, kind: String) -> void:
	var y_top := 0.0
	for pl: PackedVector2Array in outline:
		for q: Vector2 in pl: y_top = maxf(y_top, q.y)
	var n := clampi(ceili(y_top / 0.06), 6, 90); var dy := y_top / n; var rs := PackedFloat32Array()
	for i in n:
		var y := (i + 0.5) * dy; var r := 0.0
		for pl: PackedVector2Array in outline:
			for j in pl.size() - 1:
				var a := pl[j]; var b := pl[j + 1]
				if absf(b.y - a.y) > 1e-6 and (a.y - y) * (b.y - y) <= 0.0: r = maxf(r, lerpf(a.x, b.x, (y - a.y) / (b.y - a.y)))
		rs.push_back(r)
	var i0 := 0
	while i0 < n:
		var lo := rs[i0]; var hi := rs[i0]; var i1 := i0 + 1
		while i1 < n and maxf(hi, rs[i1]) <= 1.5 * minf(lo, rs[i1]) and maxf(hi, rs[i1]) - minf(lo, rs[i1]) <= 0.6:
			lo = minf(lo, rs[i1]); hi = maxf(hi, rs[i1]); i1 += 1
		if hi >= 0.04: _disc(at + Vector3(0.0, i0 * dy, 0.0), hi - 0.25 * (hi - lo), (i1 - i0) * dy, kind)
		i0 = i1
## steps climbing along x or z (as ToyRoom._steps): n steps of 'rise', each 'run' deep and 'width' wide, from (x, y, z), each
## solid down to y
func _steps(x: float, y: float, z: float, dir: String, n: int, rise: float, run: float, width: float, kind := "wood") -> void:
	for i in n:
		var top := y + (i + 1) * rise
		match dir:
			"+x": solid(x + i * run, y, z - width / 2, x + (i + 1) * run, top, z + width / 2, kind)
			"-x": solid(x - (i + 1) * run, y, z - width / 2, x - i * run, top, z + width / 2, kind)
			"+z": solid(x - width / 2, y, z + i * run, x + width / 2, top, z + (i + 1) * run, kind)
			"-z": solid(x - width / 2, y, z - (i + 1) * run, x + width / 2, top, z - i * run, kind)

## a catapult's throw from 'from' (its cup, 0.45 up) to 'to', its arc's top 'over' metres over the higher of them: the
## velocity (gravity 19, as the player's)
static func cat_vel(from: Vector3, to: Vector3, over: float) -> Vector3:
	var y0 := from.y + 0.45; var top := maxf(y0, to.y) + over
	var vy := sqrt(2.0 * 19.0 * (top - y0)); var t := vy / 19.0 + sqrt(2.0 * (top - to.y) / 19.0)
	return Vector3((to.x - from.x) / t, vy, (to.z - from.z) / t)

# ---------- the living room ----------
func build(w: World, group: Node3D) -> void:
	world = w; G = group; ToyRoom.rug_on = false; RoomArt.use("living"); art = LivingArt.new(); pillows.clear(); pad_heads.clear(); _press.clear()
	_prng.seed = 2041; play_t = 0.0; struck = 0; _turn = 0.0
	Phys.set_world_size(HALF); Phys.set_nav(150, 1.0)
	# the parquet, the walls (teal panels to the dado rail, cream plaster over it, the picture rail, the crown), the ceiling and
	# its beams, the windows and their curtains, the arch to the hall (LivingArt); the walls stand in the way, as the room's;
	# the skirting along them (shots meet its face, nothing walks into it: ToyRoom's)
	art.living_shell()
	for wl in [[-HALF - 1.0, -HALF, -HALF, HALF], [HALF, -HALF, HALF + 1.0, HALF], [-HALF, -HALF - 1.0, HALF, -HALF], [-HALF, HALF, HALF, HALF + 1.0]]:
		solid(wl[0], 0, wl[1], wl[2], WALL_H, wl[3], "concrete")
	for sk in [[-HALF, -HALF, -HALF + 0.3, HALF], [HALF - 0.3, -HALF, HALF, HALF], [-HALF, -HALF, HALF, -HALF + 0.3], [-HALF, HALF - 0.3, HALF, HALF]]:
		Phys.add_trim(sk[0], 0.0, sk[1], sk[2], LivingArt.SKIRT_H, sk[3], "wood")
	WaltzClock.reset()
	_north()
	_east()
	_west()
	_middle()
	_south()
	_airship_build(); _gimmicks()
	art.flush(G)
	for i in pillows.size():   # (each cushion its own mesh, drawn with the dent in it: ToyRoom's)
		var pw: Dictionary = pillows[i]; var mi: MeshInstance3D = art.drawn.get("pillow%d|velvet" % i)
		if mi == null: continue
		pw.mi = mi; pw.mat = RoomArt.dent_mat(pw.base, pw.top); mi.material_override = pw.mat
	_moving()
	fx = LivingFx.new(); fx.build(G, self)
	_crates()
	Phys.index_colliders()
	Phys.build_nav()
	world.start = {"x": 0.0, "z": 58.0, "yaw": 0.0}; world.spawns.clear()

## north: the media console and what stands on it, what is kept under it, the television over it, the speakers, the LP crates
## up to it, the toy basket in the corner
func _north() -> void:
	art.region = "north"
	var C := CONSOLE; var top := CONSOLE_Y
	solid(C[0], CONSOLE_FOOT, C[1], C[2], top, C[3])   # (its body on legs: open under it)
	for x: float in CONSOLE_LEGS:
		for z: float in [-69.2, -63.8]: _disc(Vector3(x, 0.0, z), 0.45, CONSOLE_FOOT)
	art.console(C[0], C[1], C[2], C[3], CONSOLE_FOOT, top, CONSOLE_LEGS)
	var T := TV; solid(T[0], T[4], T[1], T[2], T[5], T[3], "plastic"); art.tv(T[0], T[2], T[4], T[5])
	for S: Array in SPEAKERS: solid(S[0], 0.0, S[1], S[2], SPEAKER_Y, S[3]); art.speaker(S[0], S[1], S[2], S[3], SPEAKER_Y)
	# on its top: the soundbar under the television, a stack of books, the walnut bowl (its shells by it prick), a vase; under
	# it, in its shade: the game console, its pads, boxed games, a row of DVDs
	solid(-8.0, top, -69.6, 8.0, top + 0.9, -67.6, "plastic"); art.soundbar(Vector3(-8.0, top, -69.6), Vector3(8.0, top + 0.9, -67.6))
	solid(-19.2, top, -67.6, -14.8, top + 1.6, -64.4, "paper"); art.lv_books(Vector3(-19.2, top, -67.6), Vector3(-14.8, top + 1.6, -64.4), 3, 11)
	_tiers(BOWL, [Vector2(0.0, BOWL_R * 0.55), Vector2(0.7, BOWL_R)], "wood"); art.walnut_bowl(BOWL, BOWL_R)
	art.shells(SHELLS)
	tacks.push_back({"x": SHELLS.x, "z": SHELLS.z, "r": 1.6, "y": top, "kind": "shell"})
	var vz := Vector3(19.5, top, -67.5); _turned(vz, LivingArt.outline("vase"), "ceramic"); art.vase(vz, 1.3, 4.2)
	art.under_console(C[0], C[1], C[2], C[3], CONSOLE_FOOT)
	# the LP crates stacked up to its top from the south (records' spines along them): 16 steps of 0.5
	var L := LP; var n: int = L[3]
	_steps((L[0] + L[1]) / 2.0, 0.0, L[2] + n * LP_RUN, "-z", n, top / n, LP_RUN, L[1] - L[0], "paper")
	art.lp_steps(L[0], L[1], L[2], L[2] + n * LP_RUN, n, top)
	# the toy basket in the corner (wicker; a teddy, blocks, a ball and a rocket in it, over its rim)
	_tiers(BASKET, [Vector2(0.0, BASKET_R * 0.88), Vector2(BASKET_H, BASKET_R)], "cloth"); art.toy_basket(BASKET, BASKET_R, BASKET_H)
	# on the wall: two paintings hung from the picture rail
	art.painting(Vector3(-46.0, 0.0, -HALF), 13.0, 10.0, 0); art.painting(Vector3(44.0, 0.0, -HALF), 10.0, 13.0, 1)

## east: the grandfather clock, the bookshelves, the fireplace between them
func _east() -> void:
	art.region = "east"
	# the clock: its plinth, its trunk (a glass door before its pendulum), its hood (the dial), its top a place to stand
	var K := CLOCK
	solid(K[0], 0.0, K[1], K[2], 2.4, K[3])
	solid(K[0] + 0.9, 2.4, K[1] + 0.5, K[2] - 0.9, 21.6, K[3] - 0.4)
	solid(K[0] + 0.4, 21.6, K[1], K[2] - 0.4, CROWN_Y, K[3])
	art.grandfather_clock(K[0], K[1], K[2], K[3], CROWN_Y)
	for fx: float in [54.7, 58.0, 61.3]: solid(fx - 0.3, CROWN_Y, -60.5, fx + 0.3, CROWN_Y + 1.3, -59.9)   # (its hood's three finials)
	_shelf(SHELF_N, true, 0); _shelf(SHELF_S, false, 1)
	# the chimney breast round the firebox, its back and its floor; the hearth; the mantelpiece: its legs, its frieze, its shelf
	var Ch := CHIMNEY; var F := FIREBOX
	solid(Ch[0], 0.0, Ch[1], Ch[2], WALL_H, F[0], "stone"); solid(Ch[0], 0.0, F[1], Ch[2], WALL_H, Ch[3], "stone")
	solid(Ch[0], F[3], F[0], Ch[2], WALL_H, F[1], "stone"); solid(F[4], 0.0, F[0], Ch[2], F[3], F[1], "stone")
	solid(Ch[0], 0.0, F[0], F[4], HEARTH_Y, F[1], "stone")
	var H := HEARTH; solid(H[0], 0.0, H[1], H[2], HEARTH_Y, H[3], "stone")
	for P: Array in PILASTERS: solid(P[0], 0.0, P[1], P[2], MANTEL_Y - 1.2, P[3])
	solid(60.6, F[3], -16.0, Ch[0], MANTEL_Y - 1.2, 16.0)
	var M := MANTEL; solid(M[0], MANTEL_Y - 1.2, M[1], M[2], MANTEL_Y, M[3])
	art.fireplace(Ch, F, H, M, PILASTERS)
	var Fe := FENDER; solid(Fe[0], HEARTH_Y, Fe[1], Fe[2], Fe[4], Fe[3], "metal"); art.fender(Fe[0], Fe[1], Fe[2], Fe[3], HEARTH_Y, Fe[4])
	tacks.push_back({"x": FIRE.x, "z": FIRE.z, "r": FIRE_R, "y": HEARTH_Y, "kind": "fire"})
	art.logs(FIRE)
	# on the mantel: two brass candlesticks at its ends, photographs, a carriage clock's place kept clear for the bellows' throw;
	# all at its back, 1.2 m clear of the airship's gondola going over its front (L-12: the photographs' fronts at x 61)
	var cs := LivingArt.CANDLE_S
	for z: float in [-17.5, 17.5]: _turned(Vector3(61.5, MANTEL_Y, z), LivingArt.outline("candle"), "metal"); art.candlestick(Vector3(61.5, MANTEL_Y, z))
	for ph in [[Vector3(61.62, MANTEL_Y, -4.0), 0], [Vector3(61.62, MANTEL_Y, 5.0), 1], [Vector3(61.62, MANTEL_Y, 11.0), 2]]:
		_photo(ph[0], ph[1])
	art.mirror_over(Vector3(Ch[0], 22.5, 0.0), 13.0, 15.0)
	# the tools' stand by the hearth: poker, brush, shovel and tongs on their brass stand
	var ts := Vector3(56.5, HEARTH_Y, 11.5); _turned(ts, LivingArt.outline("tools"), "metal"); art.fire_tools(ts)
	# the log basket south of the hearth (off the march's ways: from the clock's foot, the rug and the south shelf onto the hearth)
	var lb := LOG_BASKET; art.log_basket(lb); solid(lb.x - 1.3, 3.6, lb.z - 1.3, lb.x + 1.3, 4.6, lb.z + 1.3)   # (the logs standing up out of it)
	_tiers(lb, [Vector2(0.0, 2.4), Vector2(3.6, 2.8)], "cloth")

## a bookshelf at S (its crown CROWN_Y): its ends, its plinth, its boards, its crown, the books on them; the north one's flights
## of books up its lane from board to board (each through a notch in the board it reaches), the south one's books on all of it
func _shelf(S: Array, flights: bool, seed_: int) -> void:
	var x0: float = S[0]; var z0: float = S[1]; var x1: float = S[2]; var z1: float = S[3]
	var zi0 := z0 + SIDE_T; var zi1 := z1 - SIDE_T
	solid(x0, 0.0, z0, x1, CROWN_Y, zi0); solid(x0, 0.0, zi1, x1, CROWN_Y, z1)
	solid(x0, 0.0, zi0, x1, PLINTH, zi1)
	var levels := [PLINTH] + SHELF_Y + [CROWN_Y]   # (what each compartment stands on, and the crown over the last)
	var notches := {}   # board index (1.. 6, 6 the crown) -> [z from, z to] of the lane open over the flight that reaches it
	if flights:
		for fi in FLIGHTS.size():
			var f: Array = FLIGHTS[fi]; var y0: float = f[0]; var y1: float = f[1]; var d: float = f[2]; var zs: float = f[3]
			var n := ceili((y1 - y0) / STEP_RISE - 0.001); var rise := (y1 - y0) / n
			var under := y1 - (0.6 if fi == FLIGHTS.size() - 1 else BOARD)   # (the underside of what it reaches... and climbs through)
			var first := n
			for i in n:   # (the first step whose stander's head would meet that underside, two before it: a stander is 0.72 m
				# across, more than a step's run, and steps up onto it with its back still over the one before that)
				if y0 + (i + 1) * rise + Player.HEIGHT > under - 0.05: first = maxi(i - 2, 0); break
			var za := zs + d * first * FLIGHT_RUN; var zb := zs + d * n * FLIGHT_RUN
			notches[fi + 1] = [minf(za, zb), maxf(za, zb)]
			_steps((LANE[0] + LANE[1]) / 2.0, y0, zs, "+z" if d > 0.0 else "-z", n, rise, FLIGHT_RUN, LANE[1] - LANE[0], "paper")
			art.book_flight(LANE[0], LANE[1], zs, d, n, rise, FLIGHT_RUN, y0, fi)
	# the boards (and the crown): solid but for the notch the flight to them climbs through, in the lane
	for bi in range(1, levels.size()):
		var y: float = levels[bi]; var th := 0.6 if bi == levels.size() - 1 else BOARD
		solid(x0, y - th, zi0, LANE[0], y, zi1); solid(LANE[1], y - th, zi0, x1, y, zi1)
		if notches.has(bi):
			var nz: Array = notches[bi]
			if nz[0] > zi0: solid(LANE[0], y - th, zi0, LANE[1], y, nz[0])
			if nz[1] < zi1: solid(LANE[0], y - th, nz[1], LANE[1], y, zi1)
		else: solid(LANE[0], y - th, zi0, LANE[1], y, zi1)
	art.built_in(x0, z0, x1, z1, levels, notches, LANE, SIDE_T)
	# the books in each compartment: a row along its back (behind the lane), and in the lane where no flight stands nor
	# climbs through (a step's width clear of them); on the south one all across behind the walkway
	for ci in range(levels.size() - 1):
		var y0: float = levels[ci]; var y1: float = float(levels[ci + 1]) - (0.6 if ci == levels.size() - 2 else BOARD)
		var room := y1 - y0; var hb := room * 0.78
		solid(LANE[1], y0, zi0, x1, y0 + hb, zi1, "paper")
		var free := [[zi0, zi1]]
		if flights:
			free = []
			var busy := []   # the lane's z taken here: the flight standing on this compartment's floor, the notch over the one below
			for fi in FLIGHTS.size():
				var f: Array = FLIGHTS[fi]
				if absf(float(f[0]) - y0) < 0.01:
					var n := ceili((float(f[1]) - float(f[0])) / STEP_RISE - 0.001); var zs: float = f[3]; var ze: float = zs + float(f[2]) * n * FLIGHT_RUN
					busy.push_back([minf(zs, ze) - 1.0, maxf(zs, ze) + 1.0])
			if notches.has(ci): busy.push_back([float(notches[ci][0]) - 1.0, float(notches[ci][1]) + 1.0])
			var z := zi0
			busy.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
			for bz: Array in busy:
				if bz[0] > z + 1.0: free.push_back([z, bz[0]])
				z = maxf(z, bz[1])
			if zi1 > z + 1.0: free.push_back([z, zi1])
		for fr: Array in free: solid(LANE[0], y0, fr[0], LANE[1], y0 + room * 0.7, fr[1], "paper")
		art.shelf_books(LANE[0], x1, zi0, zi1, y0, room, free, seed_ * 10 + ci)

## west: the windows (the first's sill and its cacti over the radiator; the second's seat and its cushion), the monstera, the
## floor vent, the armchair and its side table, the arc lamp, the gramophone
func _west() -> void:
	art.region = "west"
	var A := WINDOW_A
	solid(A[0], SILL_Y - 0.8, A[1] - 1.45, A[2], SILL_Y, A[3] + 1.45)   # (its horns past the reveal either side, as drawn)
	art.window_sill(A[0], A[1], A[2], A[3], SILL_Y)
	art.crane_strands()   # (the paper cranes on their threads before its glass: no collider, over your head on the sill)
	var R := RADIATOR; solid(R[0], R[4], R[1], R[2], R[5], R[3], "metal")
	for x: float in [R[0] + 0.6, R[2] - 0.6]: solid(x - 0.25, 0.0, R[1] + 1.0, x + 0.25, R[4], R[1] + 1.5, "metal"); solid(x - 0.25, 0.0, R[3] - 1.5, x + 0.25, R[4], R[3] - 1.0, "metal")
	art.radiator(R[0], R[1], R[2], R[3], R[4], R[5])
	for z: float in [-34.0, -26.0]: tacks.push_back({"x": -67.5, "z": z, "r": 1.5, "y": R[5], "kind": "hot"})
	for i in CACTI.size():
		var at := Vector3(-68.4, SILL_Y, CACTI[i]); _tiers(at, [Vector2(0.0, 0.75), Vector2(1.6, 0.95)], "ceramic"); art.cactus(at, i)
		tacks.push_back({"x": at.x, "z": at.z, "r": 1.8, "y": SILL_Y, "kind": "spine"})
	var B := WINDOW_B
	solid(B[0], 0.0, B[1], B[2], SILL_Y, B[3])
	art.window_seat(B[0], B[1], B[2], B[3], SILL_Y, SEAT_CUSHION)
	solid(B[0] + 0.4, SILL_Y, B[1] + 2.0, B[2], SEAT_CUSHION, B[3] - 2.0, "cloth")
	beds.push_back([B[0] + 0.4, B[1] + 2.0, B[2], B[3] - 2.0, SEAT_CUSHION])
	# the monstera in its pot (its leaves over it stand in nobody's way)
	_tiers(MONSTERA, [Vector2(0.0, MONSTERA_R * 0.78), Vector2(POT_H, MONSTERA_R)], "ceramic"); art.monstera(MONSTERA, MONSTERA_R, POT_H)
	# the armchair: its back, its arms, its seat (a bed) on its legs; the magazines up to its seat; a knitted throw folded up its
	# back (steps); a cushion in its corner (you sink into it)
	var Ac := ARMCHAIR; var ax: float = Ac[0] + 2.5
	solid(Ac[0], SOFA_LEGS, Ac[1], ax, ARM_BACK, Ac[3], "cloth")
	solid(ax, SOFA_LEGS, Ac[1], Ac[2], ARM_Y + 0.5, Ac[1] + 2.5, "cloth"); solid(ax, SOFA_LEGS, Ac[3] - 2.5, Ac[2], ARM_Y + 0.5, Ac[3], "cloth")
	solid(ax, SOFA_LEGS, Ac[1] + 2.5, Ac[2], SEAT_Y, Ac[3] - 2.5, "cloth")
	for p: Vector2 in [Vector2(Ac[0] + 1.0, Ac[1] + 1.0), Vector2(Ac[2] - 1.0, Ac[1] + 1.0), Vector2(Ac[0] + 1.0, Ac[3] - 1.0), Vector2(Ac[2] - 1.0, Ac[3] - 1.0)]:
		_disc(Vector3(p.x, 0.0, p.y), 0.45, SOFA_LEGS)
	beds.push_back([ax, Ac[1] + 2.5, Ac[2], Ac[3] - 2.5, SEAT_Y])
	art.armchair(Ac[0], Ac[1], Ac[2], Ac[3], SOFA_LEGS, SEAT_Y, ARM_Y + 0.5, ARM_BACK)
	# the magazines up to its seat from the east, their first pile a landing (a body 0.72 wide can't step sideways onto a pile
	# half a metre deep: it would stand on the next too), the rest each 0.5 higher
	var mg := MAGS; var mn: int = mg[2]; var mx: float = mg[0]; var mr := SEAT_Y / mn; var mrun: float = (mx - MAGS_FIRST - Ac[2]) / (mn - 1)
	solid(mx - MAGS_FIRST, 0.0, mg[1] - 2.0, mx, mr, mg[1] + 2.0, "paper")
	for i in range(1, mn): solid(mx - MAGS_FIRST - i * mrun, 0.0, mg[1] - 2.0, mx - MAGS_FIRST - (i - 1) * mrun, (i + 1) * mr, mg[1] + 2.0, "paper")
	art.magazine_steps(mx, Ac[2], mg[1], mn, SEAT_Y, MAGS_FIRST)
	_steps(-44.0, SEAT_Y, 39.0, "-x", 16, (ARM_BACK - SEAT_Y) / 16.0, (ax - (-44.0)) / -16.0, 5.0, "cloth")
	art.throw_folds(-44.0, ax, 39.0, 16, SEAT_Y, ARM_BACK)
	_pillow(Vector3(ax + 0.1, SEAT_Y, Ac[1] + 2.6), Vector3(ax + 4.4, SEAT_Y + 2.8, Ac[1] + 4.0), 3)
	var Sw := SIDE_W; solid(Sw[0], 0.0, Sw[1], Sw[2], SIDE_Y, Sw[3]); art.side_table(Sw[0], Sw[1], Sw[2], Sw[3], SIDE_Y)
	var lamp := Vector3((Sw[0] + Sw[2]) / 2.0, SIDE_Y, (Sw[1] + Sw[3]) / 2.0)
	_turned(lamp, LivingArt.outline("lamp"), "ceramic"); art.table_lamp(lamp)
	# the arc lamp: its marble foot (a step), its brass arc over the chair, its shade (lit)
	_disc(ARC_LAMP, 2.5, 1.2, "stone"); _disc(ARC_LAMP + Vector3(0, 1.2, 0), 0.4, 14.0, "metal"); art.arc_lamp(ARC_LAMP, ARC_SHADE)
	# the gramophone: its cabinet, its turntable (its record turning: LivingArt.record, _moving), its horn over it (no collider)
	var Gr := GRAMOPHONE; solid(Gr[0], 0.0, Gr[1], Gr[2], GRAMO_Y, Gr[3]); art.gramophone(Gr[0], Gr[1], Gr[2], Gr[3], GRAMO_Y, TURNTABLE, TURN_R)
	_disc(Vector3(TURNTABLE.x, GRAMO_Y, TURNTABLE.z), TURN_R, TURNTABLE.y - GRAMO_Y, "wood")
	_turned(Vector3(-64.0, GRAMO_Y, 56.3), LivingArt.outline("arm_post"), "metal")   # (the tonearm's post at its back corner, the horn out of it)
	# the floor vent (its grille a step; its warm air throws you up onto the window seat)
	solid(VENT.x - 2.0, 0.0, VENT.z - 1.3, VENT.x + 2.0, 0.12, VENT.z + 1.3, "metal"); art.vent(VENT)

## the middle: the round rug, the coffee table and what is on it, the pouf and its picture books, the stadium, the sofa and its
## chaise, the console table behind it
func _middle() -> void:
	art.region = "middle"
	# the rug: a round RUG_TOP high (boxes with their corners on its edge, as _disc's)
	_disc(RUG, RUG_R, RUG_TOP, "cloth")
	art.round_rug(RUG, RUG_R, RUG_TOP)
	# the coffee table on its turned legs (open under it: hiding), a tea set, a half-done puzzle, tulips in a jug
	var C := COFFEE; var ct := SEAT_Y
	solid(C[0], ct - 1.0, C[1], C[2], ct, C[3])
	for p: Vector2 in [Vector2(C[0] + 1.2, C[1] + 1.2), Vector2(C[2] - 1.2, C[1] + 1.2), Vector2(C[0] + 1.2, C[3] - 1.2), Vector2(C[2] - 1.2, C[3] - 1.2)]:
		_disc(Vector3(p.x, RUG_TOP, p.y), 0.7, ct - 1.0 - RUG_TOP)
	art.coffee_table(C[0], C[1], C[2], C[3], ct, RUG_TOP)
	var tp := Vector3(-11.0, ct, -15.5); _turned(tp, LivingArt.outline("teapot"), "ceramic"); art.tea_set(tp)
	for cp: Vector3 in LivingArt.CUPS: _turned(cp + Vector3(0.0, ct, 0.0), LivingArt.outline("cup"), "ceramic")   # (the cups on their saucers)
	_turned(LivingArt.SUGAR + Vector3(0.0, ct, 0.0), LivingArt.outline("sugar"), "ceramic")
	art.puzzle(Vector3(1.5, ct, -16.0))
	var jug := Vector3(-12.5, ct, -19.5); _turned(jug, LivingArt.outline("jug"), "ceramic"); art.tulips(jug)
	# the pouf (springy) up its picture books from the south
	_disc(POUF, POUF_R, POUF_Y, "cloth"); art.pouf(POUF, POUF_R, POUF_Y)
	beds.push_back([POUF.x - POUF_R, POUF.z - POUF_R, POUF.x + POUF_R, POUF.z + POUF_R, POUF_Y])
	var Bu := BOOKS_UP; var bn: int = Bu[3]
	_steps((Bu[0] + Bu[1]) / 2.0, 0.0, Bu[2] + bn * 0.75, "-z", bn, POUF_Y / bn, 0.75, Bu[1] - Bu[0], "paper")
	art.picture_steps(Bu[0], Bu[1], Bu[2], Bu[2] + bn * 0.75, bn, POUF_Y)
	# the spinning tops' stadium (its dish a step, its rim another)
	_disc(STADIUM, STADIUM_R - 0.9, STADIUM_FLOOR, "plastic")   # (its dish to the foot of its lip's slope, as drawn)
	_ring(STADIUM, STADIUM_R - 0.9, STADIUM_R + 0.04, STADIUM_RIM, "plastic", 48)   # (its lip a step all round, its slope to its wall)
	art.stadium(STADIUM, STADIUM_R, STADIUM_FLOOR, STADIUM_RIM)
	# the sofa on its legs: its seat's three cushions (beds), its back, its arms; the chaise; floor cushions heaped up to the
	# chaise from the rug; the knitted blanket's folds up its back; cushions against its back (you sink into them)
	var S := SOFA; var SB := SOFA_BACK
	solid(S[0] + 4.0, SOFA_LEGS, S[1], S[2] - 4.0, SEAT_Y, SB[1], "cloth")
	solid(SB[0], SOFA_LEGS, SB[1], SB[2], BACK_Y, SB[3], "cloth")
	solid(S[0], SOFA_LEGS, S[1], S[0] + 4.0, ARM_Y, SB[1], "cloth"); solid(S[2] - 4.0, SOFA_LEGS, S[1], S[2], ARM_Y, SB[1], "cloth")
	var Ch := CHAISE; solid(Ch[0], SOFA_LEGS, Ch[1], Ch[2], SEAT_Y, Ch[3], "cloth")
	for x: float in [S[0] + 1.0, -2.0, S[2] - 1.0]:
		for z: float in [SB[3] - 1.0]: _disc(Vector3(x, 0.0, z), 0.45, SOFA_LEGS)
	for p: Vector2 in [Vector2(S[2] - 1.0, S[1] + 1.0), Vector2(Ch[0] + 1.0, Ch[1] + 1.0), Vector2(Ch[2] - 1.0, Ch[1] + 1.0)]: _disc(Vector3(p.x, 0.0, p.y), 0.45, SOFA_LEGS)
	for cu: Array in [[S[0] + 4.0, -10.0], [-10.0, 6.0], [6.0, S[2] - 4.0]]: beds.push_back([cu[0], S[1], cu[1], SB[1], SEAT_Y])
	beds.push_back([Ch[0], Ch[1], Ch[2], Ch[3], SEAT_Y])
	art.sofa(S[0], S[1], S[2], S[3], SB[1], Ch, SOFA_LEGS, SEAT_Y, ARM_Y, BACK_Y)
	_steps(-22.0, 0.0, -3.0, "+z", 14, SEAT_Y / 14.0, 0.5, 6.0, "cloth"); art.floor_cushions(-22.0, -3.0, 4.0, 14, SEAT_Y)
	_steps(-23.0, SEAT_Y, 31.0, "+z", 14, (BACK_Y - SEAT_Y) / 14.0, 0.5, 6.0, "cloth"); art.blanket_folds(-23.0, 31.0, SB[1], 14, SEAT_Y, BACK_Y)
	_pillow(Vector3(-8.0, SEAT_Y, 34.6), Vector3(-2.0, SEAT_Y + 3.2, 37.9), 0)
	_pillow(Vector3(4.0, SEAT_Y, 34.6), Vector3(10.0, SEAT_Y + 3.2, 37.9), 1)
	_pillow(Vector3(14.0, SEAT_Y, 34.4), Vector3(20.5, SEAT_Y + 3.4, 37.9), 2)
	_pillow(Vector3(-29.4, SEAT_Y, 10.0), Vector3(-25.8, SEAT_Y + 3.0, 16.0), 4)
	# the console table behind it: its top on legs, a lamp, books, a bowl, photographs
	var T := TABLE
	solid(T[0], TABLE_Y - 1.0, T[1], T[2], TABLE_Y, T[3])
	for x: float in [T[0] + 0.8, T[2] - 0.8]:
		for z: float in [T[1] + 0.8, T[3] - 0.8]: _disc(Vector3(x, 0.0, z), 0.4, TABLE_Y - 1.0)
	art.console_table(T[0], T[1], T[2], T[3], TABLE_Y)
	var tl := Vector3(-16.0, TABLE_Y, 47.0); _turned(tl, LivingArt.outline("lamp", 0.92), "ceramic"); art.table_lamp(tl, 0.92)
	solid(-4.0, TABLE_Y, 45.6, 0.0, TABLE_Y + 1.2, 48.4, "paper"); art.lv_books(Vector3(-4.0, TABLE_Y, 45.6), Vector3(0.0, TABLE_Y + 1.2, 48.4), 2, 23)
	_turned(Vector3(8.0, TABLE_Y, 47.0), LivingArt.outline("fruit"), "ceramic"); art.fruit_bowl(Vector3(8.0, TABLE_Y, 47.0))
	_photo(Vector3(14.0, TABLE_Y, 47.3), 3)

## a photograph in its frame (LivingArt.photo), its foot's middle at 'at': its collider the frame as it leans back
func _photo(at: Vector3, i: int) -> void:
	var q := LivingArt.photo_box(at, i); solid(q[0].x, q[0].y, q[0].z, q[1].x, q[1].y, q[1].z, "wood")
	art.photo(at, i)

## a cushion you sink into (ToyRoom's pillows): its collider a bed, its own mesh (LivingArt.cushion) drawn with the dent in it
func _pillow(lo: Vector3, hi: Vector3, i: int) -> void:
	var b := solid(lo.x, lo.y, lo.z, hi.x, hi.y, hi.z, "bed")
	var reg := art.region; art.region = "pillow%d" % pillows.size(); art.cushion(lo, hi, i); art.region = reg
	pillows.push_back({"b": b, "top": hi.y, "base": lo.y + (hi.y - lo.y) * 0.17, "D": (hi.y - lo.y) * ToyRoom.PILLOW_GIVE, "depth": 0.0, "v": 0.0,
		"extra": 0.0, "at": Vector2((lo.x + hi.x) * 0.5, (lo.z + hi.z) * 0.5), "mi": null, "mat": null, "on": false})

## south: the piano (its cases, its keybed, its keys, its cheeks, its legs, its pedals) and its bench up its song books, the
## sheet music up from the bench, the arch to the hall and its baby gate
func _south() -> void:
	art.region = "south"
	var P := PIANO; var Kk := KEYS
	solid(P[0], 0.0, 62.0, P[2], 12.6, P[3]); solid(P[0], 12.6, P[1], P[2], MANTEL_Y, P[3])
	solid(Kk[0], 9.2, Kk[1], Kk[2], KEYS_Y - 1.2, 63.0)
	solid(Kk[0], KEYS_Y - 1.2, Kk[1], Kk[2], KEYS_Y, Kk[3], "wood")
	solid(Kk[0], KEYS_Y - 1.2, Kk[3], Kk[2], 12.6, 63.0)
	for x: Array in [[P[0], Kk[0]], [Kk[2], P[2]]]: solid(x[0], 9.2, 55.6, x[1], 12.4, 63.0)
	for x: float in [P[0] + 1.0, P[2] - 1.0]: _disc(Vector3(x, 0.0, 56.6), 0.9, 9.2)
	art.piano(P[0], P[1], P[2], P[3], Kk, KEYS_Y, MANTEL_Y)
	# on its top: a metronome, a vase of roses, framed photographs; its candle sconces on its front (LivingArt.piano)
	var mt := Vector3(30.0, MANTEL_Y, 66.4); art.metronome(mt)
	for q: Array in LivingArt.metronome_boxes(mt): solid(q[0].x, q[0].y, q[0].z, q[1].x, q[1].y, q[1].z, "wood")
	var rv := Vector3(46.0, MANTEL_Y, 66.0); _turned(rv, LivingArt.outline("roses"), "ceramic"); art.roses(rv)
	_photo(Vector3(39.5, MANTEL_Y, 67.1), 4)
	# the bench, its song books up to it from the north, the sheet music stacked up from it toward the keys
	var B := BENCH
	solid(B[0], BENCH_Y - 1.6, B[1], B[2], BENCH_Y, B[3])
	for x: float in [B[0] + 0.8, B[2] - 0.8]:
		for z: float in [B[1] + 0.8, B[3] - 0.8]: _disc(Vector3(x, 0.0, z), 0.4, BENCH_Y - 1.6)
	art.bench(B[0], B[1], B[2], B[3], BENCH_Y)
	_steps(38.0, 0.0, 39.0, "+z", 16, BENCH_Y / 16.0, 0.5625, 4.0, "paper"); art.song_steps(36.0, 40.0, 39.0, 48.0, 16, BENCH_Y)
	var Sh := SHEETS; var Sb := SONGBOOK; var ze: float = Sh[2] + SHEETS_N * SHEETS_RUN
	_steps((Sh[0] + Sh[1]) / 2.0, BENCH_Y, Sh[2], "+z", SHEETS_N, (KEYS_Y - BENCH_Y) / SHEETS_N, SHEETS_RUN, Sh[1] - Sh[0], "paper")
	solid(Sh[0], BENCH_Y, ze, Sh[1], KEYS_Y, Sh[3], "paper"); art.sheet_steps(Sh[0], Sh[1], Sh[2], Sh[3], SHEETS_N, SHEETS_RUN, BENCH_Y, KEYS_Y)
	solid(Sb[0], KEYS_Y, Sb[1], Sb[2], KEYS_Y + SONGBOOK_H, Sb[3], "paper"); art.bridge_book(Vector3(Sb[0], KEYS_Y, Sb[1]), Vector3(Sb[2], KEYS_Y + SONGBOOK_H, Sb[3]))
	# the arch to the hall (its casing; the hall past it, dim; the baby gate across it: the wall's collider keeps you in)
	art.hall_arch(ARCH[0], ARCH[1], ARCH[2], GATE_H)

## the airship (the room's train: one car)
func _airship_build() -> void:
	var lp: Array = loop()
	train = {"loop": lp, "t": _start_d(lp), "speed": SHIP_SPEED, "cars": []}
	var n := Node3D.new(); n.name = "Airship"; G.add_child(n)
	var body := MeshInstance3D.new(); body.mesh = LivingArt.airship(); n.add_child(body)
	var prop := MeshInstance3D.new(); prop.mesh = LivingArt.propeller(); prop.position = LivingArt.PROP_AT; n.add_child(prop)
	var flag := MeshInstance3D.new(); flag.mesh = LivingArt.pennant(); flag.position = LivingArt.FLAG_AT; n.add_child(flag)
	train.cars.push_back({"n": n, "body": body, "prop": prop, "flag": flag, "b": null, "b2": null, "boxes": [], "off": 0.0, "pos": Vector3.ZERO,
		"engine": false, "yaw": 0.0, "roll": 0.0, "wheels": []})
## (where along its round it starts: over the north side, far from where you come down)
static func _start_d(lp: Array) -> float:
	var d := 0.0; var best := 0.0; var far := -1.0
	for i in lp.size():
		var a: Vector3 = lp[i]; var b: Vector3 = lp[(i + 1) % lp.size()]
		var f := a.distance_to(Vector3(0.0, a.y, 58.0))
		if f > far and a.z < -40.0: far = f; best = d
		d += a.distance_to(b)
	return best

## the catapults, the two strings of lights, the vent's warm air, the bellows
func _gimmicks() -> void:
	art.region = "gimmicks"
	for c: Array in CATS: _catapult(c[0].x, c[0].z, cat_vel(c[0], c[1], c[2]))
	for z: Array in ZIPS: _zip(z[0], z[1]); art.fairy_string(z[0], z[1], 34)
	art.garland(Vector3(MANTEL[0] + 0.3, MANTEL_Y - 0.2, MANTEL[1] + 1.0), Vector3(MANTEL[0] + 0.3, MANTEL_Y - 0.2, MANTEL[3] - 1.0))
	pads.push_back({"x": VENT.x, "z": VENT.z, "y": 0.12, "r": 2.0, "vel": VENT_VEL, "kind": "vent"})
	var fl := MeshInstance3D.new(); fl.mesh = LivingArt.vent_flaps(); fl.position = Vector3(VENT.x, 0.12, VENT.z); G.add_child(fl); pad_heads.push_back(fl); _press.push_back(0.0)
	var Bl := BELLOWS
	solid(Bl.x - 1.4, HEARTH_Y, Bl.z - 1.2, Bl.x + 1.4, BELLOWS_TOP, Bl.z + 1.2, "cloth")
	pads.push_back({"x": Bl.x, "z": Bl.z, "y": BELLOWS_TOP, "r": 1.4, "vel": BELLOWS_VEL, "kind": "bellows"})
	var bw := MeshInstance3D.new(); bw.mesh = LivingArt.bellows(); bw.position = Vector3(Bl.x, HEARTH_Y, Bl.z); G.add_child(bw); pad_heads.push_back(bw); _press.push_back(0.0)

## the moving pieces drawn once (their meshes LivingArt's): the piano's keys, the record, the clock's pendulum and hands
func _moving() -> void:
	var Kk := KEYS; var ww: float = (Kk[2] - Kk[0]) / WHITE_KEYS
	var wm := MultiMeshInstance3D.new(); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = LivingArt.white_key(ww, Kk[3] - Kk[1]); mm.instance_count = WHITE_KEYS
	wm.multimesh = mm; wm.material_override = RoomArt.mat("ivory"); G.add_child(wm)
	var bm := MultiMeshInstance3D.new(); var mb := MultiMesh.new(); mb.transform_format = MultiMesh.TRANSFORM_3D; mb.mesh = LivingArt.black_key(ww, Kk[3] - Kk[1])
	var blacks := []
	for i in WHITE_KEYS - 1:
		if (i % 7) in [0, 2, 3, 5, 6]: blacks.push_back(i)   # (a piano's 52 from its bottom A: between A-B, C-D, D-E, F-G, G-A; 36 of them)
	mb.instance_count = blacks.size()
	bm.multimesh = mb; bm.material_override = RoomArt.mat("lacquer"); G.add_child(bm)
	var dip := []; dip.resize(WHITE_KEYS); dip.fill(0.0)
	keys = {"white": wm, "black": bm, "blacks": blacks, "dip": dip, "last": -1, "gap": 0.0, "ww": ww}
	for i in WHITE_KEYS: mm.set_instance_transform(i, key_xform(i))
	for j in blacks.size(): mb.set_instance_transform(j, key_xform(j, true))
	turntable = Node3D.new(); turntable.position = TURNTABLE; G.add_child(turntable)
	var rec := MeshInstance3D.new(); rec.mesh = LivingArt.record(TURN_R); turntable.add_child(rec)
	var hub := Node3D.new(); hub.position = Vector3((CLOCK[0] + CLOCK[2]) / 2.0, 0.0, CLOCK[3]); G.add_child(hub)
	var pend := Node3D.new(); pend.position = Vector3(0.0, LivingArt.PEND_PIVOT, -0.9); hub.add_child(pend)
	var pm := MeshInstance3D.new(); pm.mesh = LivingArt.pendulum(); pend.add_child(pm)
	var hands := {}
	for h: String in ["hour", "minute", "second"]:
		var hn := Node3D.new(); hn.position = Vector3(0.0, LivingArt.DIAL_Y, LivingArt.DIAL_Z + 0.05 + (0.06 if h == "second" else (0.03 if h == "minute" else 0.0))); hub.add_child(hn)
		var hm := MeshInstance3D.new(); hm.mesh = LivingArt.hand(h); hn.add_child(hm); hands[h] = hn
	clock = {"pend": pend, "hour": hands.hour, "minute": hands.minute, "second": hands.second, "bar": -1}

## a catapult at (x, z), throwing along vel (the room's: CatArt, ToyRoom.in_catapult)
func _catapult(x: float, z: float, vel: Vector3) -> void:
	var B := Transform3D(Basis(Vector3.UP, atan2(vel.x, vel.z)), Vector3(x, 0, z))
	for b: AABB in CatArt.boxes():
		var w := B * b; solid(w.position.x, w.position.y, w.position.z, w.end.x, w.end.y, w.end.z, "wood")
	CatArt.frame(art, B)
	var c := CatArt.rig(G, B); c.merge({"x": x, "z": z, "y": 0.45, "vel": vel}); catapults.push_back(c)

func _zip(a: Vector3, b: Vector3) -> void:
	ziplines.push_back({"a": a, "b": b, "speed": 20.0})

func _loop_at(d: float) -> Array:   # a point d metres along the airship's round, and the heading there
	var lp: Array = train.loop; var n := lp.size(); var total := 0.0; var seg := []
	for i in n: var l: float = (lp[(i + 1) % n] - lp[i]).length(); seg.push_back(l); total += l
	d = fposmod(d, total)
	for i in n:
		if d <= seg[i]: var a: Vector3 = lp[i]; var b: Vector3 = lp[(i + 1) % n]; return [a.lerp(b, d / maxf(seg[i], 0.0001)), atan2(b.x - a.x, b.z - a.z)]
		d -= seg[i]
	return [lp[0], 0.0]

## how far a place is from the airship's round (INF where none goes round)
func track_d(x: float, z: float) -> float:
	if train.is_empty() or (train.cars as Array).is_empty(): return INF
	var lp: Array = train.loop; var n := lp.size(); var p := Vector2(x, z); var d := INF
	for i in n:
		var a: Vector3 = lp[i]; var b: Vector3 = lp[(i + 1) % n]
		d = minf(d, p.distance_to(Geometry2D.get_closest_point_to_segment(p, Vector2(a.x, a.z), Vector2(b.x, b.z))))
	return d

## the boxes the airship is, where it is turned to 'yaw' at 'at' (its deck's middle at DECK_Y): [minx, miny, minz, maxx, maxy,
## maxz] each (SHIP_PARTS)
static func ship_boxes(at: Vector3, yaw: float) -> Array:
	var f := Vector3(sin(yaw), 0.0, cos(yaw)); var s := Vector3(cos(yaw), 0.0, -sin(yaw)); var out := []
	for part: Array in SHIP_PARTS:
		var mid := at + f * float(part[0]); var hl: float = part[1]; var hw: float = part[2]
		var hx := hl * absf(f.x) + hw * absf(s.x); var hz := hl * absf(f.z) + hw * absf(s.z)
		out.push_back([mid.x - hx, float(part[3]), mid.z - hz, mid.x + hx, float(part[4]), mid.z + hz])
	return out

## wooden toy boxes with health potions in them, as in every other stage: on the floor and the rug, the coffee table and the
## chaise, the console, the table behind the sofa, the mantel, the window sills, the bookshelves' crowns and the clock's top;
## never on a way up or down (steps, catapults, the lines' ends, the vent, the bellows), on the tacks, on the walkways along
## the shelves, where the airship passes, nor where you come down
const CRATES := 24
func _crates() -> void:
	var R := World.Rng.new(201); var placed: Array = []
	# [up to this share of the draws, y, its places [minx, maxx, minz, maxz] ...]
	var levels := [[0.34, FLOOR_Y, [[-62.0, 62.0, -60.0, 64.0]]], [0.46, RUG_TOP, [[-26.0, 22.0, -36.0, 12.0]]],
		[0.58, SEAT_Y, [[-15.0, 5.0, -21.0, -13.0], [-29.0, -15.0, 5.0, 25.0]]], [0.68, CONSOLE_Y, [[-21.0, 21.0, -69.0, -64.0]]],
		[0.74, TABLE_Y, [[-21.0, 17.0, 45.5, 48.5]]], [0.82, SILL_Y, [[-69.4, -67.4, -41.0, -19.0]]], [0.9, MANTEL_Y, [[58.6, 62.4, -19.0, 19.0]]],
		[1.0, CROWN_Y, [[64.6, 69.4, -57.0, -29.0], [64.6, 69.4, 29.0, 57.0], [54.8, 61.2, -65.4, -60.6]]]]
	var keep_off := func(x: float, z: float, y: float) -> bool:
		var near := func(px: float, pz: float, r: float) -> bool: return Vector2(x - px, z - pz).length() < r
		for p: Dictionary in pads:
			if absf(y - float(p.y)) < 1.5 and near.call(p.x, p.z, 4.5): return true
		for t: Dictionary in tacks:
			if absf(y - float(t.y)) < 1.0 and near.call(t.x, t.z, float(t.r) + 2.6): return true
		for c: Array in CATS:
			if y <= RUG_TOP and near.call(c[0].x, c[0].z, 6.0): return true
		for zl: Array in ZIPS:
			if near.call(zl[0].x, zl[0].z, 5.0) or near.call(zl[1].x, zl[1].z, 5.0): return true
		if y <= RUG_TOP:
			if near.call(0.0, 58.0, 9.0) or near.call(STADIUM.x, STADIUM.z, STADIUM_R + 2.0): return true   # where you come down, the stadium
			if x > LP[0] - 3.0 and x < LP[1] + 3.0 and z > LP[2] and z < LP[2] + LP[3] * LP_RUN + 3.0: return true   # the LP crates' foot
			if x > BOOKS_UP[0] - 3.0 and x < BOOKS_UP[1] + 3.0 and z > BOOKS_UP[2] and z < BOOKS_UP[2] + BOOKS_UP[3] * 0.75 + 3.0: return true
			if x > -26.0 and x < -18.0 and z > -6.0 and z < 4.0: return true   # the floor cushions' foot
			if x > 35.0 and x < 41.0 and z > 35.0 and z < 48.0: return true   # the song books' foot
			if x > MAGS[0] - 9.0 and x < MAGS[0] + 3.0 and z > MAGS[1] - 7.0 and z < MAGS[1] + 4.0: return true   # the magazines and the way onto their first pile
			if x > 52.0 and z > -24.0 and z < 24.0: return true   # the hearth and the fire
			if x > 60.0 and absf(z) > 24.0: return true   # the bookshelves' walkways at the floor
			return false
		elif y == SEAT_Y: return near.call(-2.0, -17.0, 4.0)   # where the coffee table's line brings you down
		elif y == MANTEL_Y: return near.call(59.3, -11.7, 3.5)   # where the bellows bring you
		elif y == CROWN_Y: return (z > 36.0 and z < 56.0 and x > 64.0) or (x > 64.0 and z < -49.0)   # where the catapult and the flights bring you
		return false
	world._place_crates(G, CRATES, func() -> Array:
			var k := R.next(); var L: Array = levels[levels.size() - 1]
			for l in levels:
				if k < l[0]: L = l; break
			var rs: Array = L[2]; var rr: Array = rs[mini(int(R.next() * rs.size()), rs.size() - 1)]
			var x := R.rng(rr[0], rr[1]); var z := R.rng(rr[2], rr[3]); return [x, z, L[1]],
		func(x: float, z: float, y: float) -> bool:
			var g0 := Phys.ground_at(x, y + 1.0, z, 0.05)
			if absf(g0 - y) > 0.01 or absf(Phys.ground_at(x, y + 1.0, z, 0.75) - g0) > 0.01: return false   # flat under the whole box
			if Phys.collide_at(x, y + 0.05, z, 0.7, 1.25) != null or Phys.ceil_at(x, y, z, 0.6, 1.2) < y + 1.3 or keep_off.call(x, z, y): return false
			for p: Vector3 in placed:
				if p.distance_to(Vector3(x, y, z)) < 4.0: return false
			placed.push_back(Vector3(x, y, z)); return true, true)

# ---------- its music ----------
## what the room tells its waltz (Music's living set, by main.gd's living_for; the owner's guide 7.5): the toys after you within
## 20 m (near, as the march counts them), under the console or the coffee table (cover), the nearest ballerina still standing
## and how many stand (box_d, box_n: her music box), the clock past seven (seven), and the matryoshka (KsMatryoshka.boss_ctx:
## boss, wake_in, retry, shell, skip, doll)
func music(p: Player, foes: Array) -> Dictionary:
	var near := 0; var box_d := INF; var box_n := 0
	for e: Enemies.Foe in foes:
		if not e.alive: continue
		if e.type == "ballerina": box_n += 1; box_d = minf(box_d, e.pos.distance_to(p.pos))
		if e.alert and Vector2(e.pos.x - p.pos.x, e.pos.z - p.pos.z).length() < 20.0: near += 1
	var c := {"near": near, "cover": under_cover(p.pos), "box_d": box_d, "box_n": box_n, "seven": play_t >= SEVEN_AT}
	c.merge(KsMatryoshka.boss_ctx())
	return c

# ---------- each frame ----------
## what the living room does each frame: the clock keeps the waltz's time, the airship goes round, the fire and the room's light
## live (LivingFx), the catapults throw you, the lines carry you, the vent and the bellows throw you, the cushions spring and
## give, the record turns you, the piano's keys sound under you, the fire, the radiator, the cacti and the shells hurt
func update(dt: float, p: Player) -> void:
	_time += dt; play_t += dt
	WaltzClock.tick(dt)
	for c in catapults: CatArt.animate(c, dt)
	_airship(dt, p)
	if fx != null: fx.update(dt, self, p)
	_clock_tick()
	_record(dt, p)
	for i in pad_heads.size():   # (the bellows' top goes down as they throw you and springs back; the vent's flaps flutter)
		_press[i] = maxf(float(_press[i]) - dt * 1.6, 0.0); var s := float(_press[i]); var h: Node3D = pad_heads[i]
		if pads[i].kind == "bellows": h.scale = Vector3(1.0, 1.0 - 0.55 * s * (1.0 if s > 0.75 else s / 0.75), 1.0)
		else: h.rotation.x = 0.12 * sin(_time * 9.0) + 0.6 * s
	for pw in pillows: _give(pw, dt, p)
	if riding != null:
		var L: Dictionary = riding.line; var len_: float = (L.b - L.a).length(); riding.t += L.speed * dt / len_
		var q: Vector3 = (L.a as Vector3).lerp(L.b, minf(riding.t, 1.0)); p.pos = q - Vector3(0, p.hang(), 0); p.vel = Vector3.ZERO; p.grounded = false
		if riding.t >= 1.0: p.vel = (L.b - L.a).normalized() * 6.0; riding = null
		_vy = p.vel.y
		return
	for L in ziplines:
		if Vector3(p.pos.x, p.pos.y + 1.0, p.pos.z).distance_to(L.a) < 2.2 and p.since_zip > 1.0:
			riding = {"line": L, "t": 0.0}; p.since_zip = 0.0; _vy = 0.0; return   # (no sound of its own: none in the guide's list for the lights)
	p.since_zip += dt
	if p.grounded:
		for i in pads.size():
			var s: Dictionary = pads[i]
			if absf(p.pos.y - s.y) < 0.2 and Vector2(p.pos.x - s.x, p.pos.z - s.z).length() < s.r:
				if s.kind == "bellows" and _ship_near(Vector3(58.5, DECK_Y, -10.0), 8.0): continue   # (the gondola over the hearth: they wait)
				var at := Vector3(s.x, s.y, s.z); p.pos.y = s.y; p.launch(s.vel); _press[i] = 1.0
				if s.kind == "bellows": LivingFx.sfx("toy_lv_bellows", 0.9, at)
				else: LivingFx.sfx("toy_puff", 0.9, at)   # (the vent's warm air: the room's puff of air, none of its own)
		for c in catapults:
			if ToyRoom.in_catapult(c, p.pos):
				var l: Vector3 = (c.inv as Transform3D) * p.pos
				p.pos = (c.B as Transform3D) * Vector3(0.0, maxf(l.y, float(c.y)), clampf(l.z, -0.9, 1.2)); p.launch(c.vel); LivingFx.sfx("swing"); CatArt.fire(c)   # (LivingFx: nothing drawn from the game's random numbers)
	p.jump_mul = 1.0
	for b in beds:
		if absf(p.pos.y - b[4]) < 0.3 and p.pos.x > b[0] and p.pos.x < b[2] and p.pos.z > b[1] and p.pos.z < b[3]: p.jump_mul = 1.18
	_piano(dt, p)
	# the fire, the radiator, the cacti and the shells: standing in them slows you and hurts
	p.slow_mul = 1.0; _tack_t -= dt
	for t in tacks:
		if absf(p.pos.y - float(t.get("y", 0.0))) < 0.4 and Vector2(p.pos.x - t.x, p.pos.z - t.z).length() < t.r:
			if p.immune():   # (룬 갑주, 1.102.0: nothing underfoot slows you, and neither the fire nor the radiator burns you; a cactus and a shell still prick)
				if str(t.kind) in ["fire", "hot"]: continue
			else: p.slow_mul = 0.55
			if _tack_t <= 0.0:
				var at := Vector3(t.x, float(t.get("y", 0.0)), t.z); _tack_t = 0.5; p.hurt(20.0, at, "fire")
				match str(t.kind):
					"fire": LivingFx.sfx("toy_lv_crack", 0.7, at)   # (the logs crack under you)
					"hot": LivingFx.sfx("toy_can_hiss", 0.6, at, 0.75)
					_: LivingFx.sfx("toy_tack", 0.8, at, 1.1)
	_vy = p.vel.y

## is the airship's gondola within r (along the floor) of 'at'
func _ship_near(at: Vector3, r: float) -> bool:
	if train.is_empty() or (train.cars as Array).is_empty(): return false
	var c: Dictionary = train.cars[0]
	return Vector2(c.pos.x - at.x, c.pos.z - at.z).length() < r

## the airship: a platform going round (on its deck or its ridge you go with it and turn as it turns), easing round its
## corners, bobbing a little and leaning into its turns; it runs into you and pushes you aside (or scoops you up onto its deck),
## as the room's train does; its propeller hums near it
func _airship(dt: float, p: Player) -> void:
	if train.is_empty() or (train.cars as Array).is_empty(): return
	if not train_hold: train.t += dt * train.speed
	var c: Dictionary = train.cars[0]; var R := Player.R
	var at: Array = _loop_at(train.t); var np: Vector3 = at[0]; var old: Vector3 = c.pos
	if old == Vector3.ZERO: c.yaw = at[1]
	var oy := float(c.yaw); var ny := lerp_angle(oy, float(at[1]), 1.0 - exp(-dt * 2.2))
	var on := false
	for bb: Phys.Box in c.boxes:
		if p.grounded and absf(p.pos.y - bb.maxy) < 0.12 and p.pos.x > bb.minx - R and p.pos.x < bb.maxx + R and p.pos.z > bb.minz - R and p.pos.z < bb.maxz + R: on = true
	for bb: Phys.Box in c.boxes: Phys.remove_collider(bb)
	var boxes := []
	for q: Array in ship_boxes(np, ny):
		var bb := Phys.add_collider(q[0], q[1], q[2], q[3], q[4], q[5], "wood"); bb.step = true; boxes.push_back(bb)   # (the flow field ignores them)
	c.boxes = boxes; c.b = boxes[1]; c.b2 = boxes[6]
	if on and old != Vector3.ZERO: p.pos = np + Basis(Vector3.UP, ny - oy) * (p.pos - old)
	elif old != Vector3.ZERO:
		var hit := Phys.collide_at(p.pos.x, p.pos.y, p.pos.z, R, Player.HEIGHT)
		if hit != null and boxes.has(hit):
			p.pos = Phys.move_xz(p.pos, (np.x - old.x) * 1.5, (np.z - old.z) * 1.5, R, Player.HEIGHT, 0.0)[0]
			var still := Phys.collide_at(p.pos.x, p.pos.y, p.pos.z, R, Player.HEIGHT)
			if still != null and boxes.find(still) >= 0 and boxes.find(still) < 3 and p.pos.y > 20.0: p.pos.y = DECK_Y + 0.01
	var turn := wrapf(ny - oy, -PI, PI) / maxf(dt, 0.001)
	c.roll = lerpf(float(c.roll), clampf(-turn * 0.35, -deg_to_rad(4.0), deg_to_rad(4.0)), 1.0 - exp(-dt * 2.0))
	c.pos = np; c.yaw = ny
	var n3: Node3D = c.n; n3.position = Vector3(np.x, np.y + 0.12 * sin(_time * 0.9), np.z); n3.rotation = Vector3(0.02 * sin(_time * 0.7), ny, float(c.roll))
	(c.prop as Node3D).rotation.z = _time * TAU * 3.0
	(c.flag as Node3D).rotation.y = 0.25 * sin(_time * 5.3) + 0.1 * sin(_time * 8.9)
	# its propeller's hum (the guide's 8.4: a loop, as loud as it is near: 0.4 at it, none 30 m off; still, none)
	Snd.loop("toy_lv_airship_prop", 0.0 if train_hold else 0.4 * clampf(1.0 - np.distance_to(p.pos) / SHIP_HUM, 0.0, 1.0))

## the clock: its pendulum swings a bar each way (tick at one end, tock at the other), its second hand jumps each beat, its
## minute and hour hands go with the play's time (6:55 when you came down); at seven it strikes seven, a stroke a bar
func _clock_tick() -> void:
	if clock.is_empty(): return
	var now := WaltzClock.now(); var bar := floori(now / WaltzClock.BAR)
	(clock.pend as Node3D).rotation.z = 0.16 * cos(PI * now / WaltzClock.BAR)
	var s := CLOCK_START + play_t
	(clock.minute as Node3D).rotation.z = -TAU * fposmod(s / 3600.0, 1.0)
	(clock.hour as Node3D).rotation.z = -TAU * fposmod(s / 43200.0, 1.0)
	(clock.second as Node3D).rotation.z = -TAU * float(posmod(floori(now / WaltzClock.BEAT), 60)) / 60.0
	if bar != int(clock.bar):   # (its tick and tock are the waltz's own clock layer, its chime and strokes the waltz's too: Music)
		clock.bar = bar
		if play_t >= SEVEN_AT and struck < 7:
			struck += 1
			if fx != null: fx.on_chime(struck)

## the record on the gramophone: it turns, and carries round whoever stands on it
func _record(dt: float, p: Player) -> void:
	if turntable == null: return
	var w := REV_S * TAU * dt; _turn += w; turntable.rotation.y = -_turn
	var d := Vector2(p.pos.x - TURNTABLE.x, p.pos.z - TURNTABLE.z)
	# its rumble and its motor's hum (the guide's 8.4: a loop, as loud as you are near: 0.3 by it, none TURN_HUM off)
	Snd.loop("toy_lv_turntable", 0.3 * clampf(1.0 - p.pos.distance_to(TURNTABLE) / TURN_HUM, 0.0, 1.0))
	if p.grounded and absf(p.pos.y - TURNTABLE.y) < 0.15 and d.length() < TURN_R:
		var r := d.rotated(w); p.pos.x = TURNTABLE.x + r.x; p.pos.z = TURNTABLE.z + r.y

## the note (midi) of the i-th white key from the left: the eleven of SCALE spread along the 52 (G3 .. G5, all in G major), so
## whatever you step on goes with the waltz; toy_lv_key is made at G4 (67) and pitched from there
static func key_note(i: int) -> int:
	return int(SCALE[clampi(i, 0, WHITE_KEYS - 1) * SCALE.size() / WHITE_KEYS])

## where key i stands (white key i, or black key i of keys.blacks), as it is dipped now: the piano's keys are drawn many at once,
## and a run without a screen keeps none of their places, so what reads them (the tests) asks here
func key_xform(i: int, black := false) -> Transform3D:
	var ww: float = keys.ww
	if black: return Transform3D(Basis.IDENTITY, Vector3(KEYS[0] + (float(keys.blacks[i]) + 1.0) * ww, KEYS_Y, KEYS[1]))
	return Transform3D(Basis.IDENTITY, Vector3(KEYS[0] + (i + 0.5) * ww, KEYS_Y - float(keys.dip[i]), KEYS[1]))

## the piano: the key under you goes down and sounds its note (at most three a second); the keys spring back
func _piano(dt: float, p: Player) -> void:
	if keys.is_empty(): return
	var Kk := KEYS; var ww: float = keys.ww; var dip: Array = keys.dip; keys.gap = maxf(float(keys.gap) - dt, 0.0)
	var under := -1
	if p.grounded and absf(p.pos.y - KEYS_Y) < 0.2 and p.pos.x > Kk[0] and p.pos.x < Kk[2] and p.pos.z > Kk[1] and p.pos.z < Kk[3]:
		under = clampi(int((p.pos.x - Kk[0]) / ww), 0, WHITE_KEYS - 1)
	var mm: MultiMesh = (keys.white as MultiMeshInstance3D).multimesh
	for i in WHITE_KEYS:
		var want := 0.25 if i == under else 0.0; var d0: float = dip[i]
		var d := move_toward(d0, want, dt * (6.0 if want > d0 else 2.5))
		if d != d0: dip[i] = d; mm.set_instance_transform(i, key_xform(i))
	if under >= 0 and under != int(keys.last) and float(keys.gap) <= 0.0:
		LivingFx.sfx("toy_lv_key", 0.75, Vector3(p.pos.x, KEYS_Y, p.pos.z), pow(2.0, (key_note(under) - 67) / 12.0)); keys.gap = NOTE_GAP
	keys.last = under

## a cushion giving under you (ToyRoom's _give, the same spring)
func _give(pw: Dictionary, dt: float, p: Player) -> void:
	var b: Phys.Box = pw.b; var R := Player.R
	var over := p.pos.x + R > b.minx and p.pos.x - R < b.maxx and p.pos.z + R > b.minz and p.pos.z - R < b.maxz and p.pos.y >= b.miny
	var on := over and p.grounded and absf(p.pos.y - b.maxy) < 0.12
	var d0: float = pw.depth; var v: float = pw.v; var D: float = pw.D
	if on:
		if not pw.on:   # (landed on it: how fast you came down, the frame before)
			var fall := maxf(-_vy, 0.0)
			v = maxf(v, fall * 0.3); pw.extra = clampf((fall - 4.0) * 0.06, 0.0, 0.3) * D
			Snd.toy("toy_pillow" if _prng.randi() % 2 == 0 else "toy_pillow__1", clampf(0.5 + fall * 0.04, 0.5, 1.0), null, _prng.randf_range(0.94, 1.06))
		pw.at = Vector2(p.pos.x, p.pos.z)
		v += (130.0 * (D + float(pw.extra) - d0) - 14.1 * v) * dt
	else:
		v += (-12.0 * d0 - 7.0 * v) * dt
	pw.extra = float(pw.extra) * exp(-dt * 5.0)
	var free := d0 + v * dt; var d := clampf(free, 0.0, D * ToyRoom.GIVE_MOST)
	if not on:
		d = maxf(d, d0 - 0.05)
		if over: d = maxf(d, float(pw.top) - p.pos.y)
		d = minf(d, D * ToyRoom.GIVE_MOST)
	if d != free: v = (d - d0) / maxf(dt, 0.0001)
	pw.depth = d; pw.v = v; pw.on = on; b.maxy = float(pw.top) - d
	if on: p.pos.y -= d - d0
	if pw.mat != null: (pw.mat as ShaderMaterial).set_shader_parameter("sink", d); (pw.mat as ShaderMaterial).set_shader_parameter("at", pw.at)
