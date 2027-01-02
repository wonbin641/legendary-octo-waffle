class_name NightSky
extends RefCounted
## The night over 최종장2's coast ((다음 버전)): a snow cloud from edge to edge, no moon. All there is to see by burns: the flares
## under their parachutes, which the wind off the sea carries in over you, what is on fire, what bursts. They are kept here in one
## list; each step the MOST strongest of them, as bright as they are at the guns, are told to every material of the coast (CoastArt:
## it reckons with where each one is), and the first is the stage's moon as well (World.lit_by): the one that throws the live
## shadows. It stays the first until another is clearly brighter, and the shadows fade over from the one to the other.

const FLARE := 1.3e5                             # a flare: what it throws on a white wall a metre off that faces it (so 0.3 of it at 650 m: a dim late dusk)
const TINT := Vector3(1.0, 0.80, 0.50)           # its colour: burning magnesium through smoke
const BURN := 34.0                               # how long one burns (s)
const FALL := 4.6; const DRIFT := Vector2(0.9, 4.4)      # how fast it comes down under its parachute, and which way and how fast the wind takes it (m/s)
const SKY := Vector3(0.0085, 0.0115, 0.0165)     # the night itself: the cloud, from what little gets through it
const DARK := 4.6; const DARK_AT := 0.075; const DARK_T := 2.6      # with no light about the eye opens to the dark: it sees by the cloud so many times as well, as what the flares give at the guns sinks under so much; how long that takes (s)
const LIT_T := 1.6                               # ...and how long it takes to close again (s): done in a third of a second, everything the first flare did not reach went dark before its light had come up, and a flare made the picture darker
const LAMP := Vector3(0.55, 0.055, 0.03)         # the red lamps in the rings and on the Singung's roof
const HOLD := 1.35; const TURN_T := 0.25         # how much brighter another must be to become the first; how long the shadows take to fade over
const GLOW := 0.045                              # how much of a light the cloud over it hands on to all of the place
const WARM := Vector3(1.0, 0.46, 0.16)           # what burning fuel gives
const BLAZE := 1.1                               # no light, however near, throws more on the guns than this (a flare at 650 m: 0.3): the Singung's missile leaving the roof 20 m behind them gave a hundred flares' light, and the whole picture was white for half a second
const OFF := 250.0                               # what the cloud and the haze get of a light is reckoned from no nearer than this (m): something small that burns close by lights the hill, not the sky
const MOST_FLARES := 16

class Flare extends RefCounted:
	var at := Vector3.ZERO; var age := 0.0; var life := BURN; var power := 1.0; var seed := 0.0; var k := 0.0      # (k: how bright just now, 0..1)
	func step(dt: float) -> void:
		age += dt; var s := 0.4 + 0.6 * smoothstep(0.0, 2.0, age); at += Vector3(DRIFT.x * s + sin(age * 0.7 + seed * 9.0) * 0.5, -FALL * s, DRIFT.y * s) * dt; k = NightSky.burning(age, life, seed)
## how bright a flare is at an age: it catches with a flash, wavers, and gives out at the end in a few last flickers
static func burning(age: float, life: float, seed: float) -> float:
	if age < 0.0 or age >= life: return 0.0
	var left := (life - age) / (life * 0.1); var w := 1.0 + 0.05 * sin(age * 23.0 + seed * 40.0) + 0.05 * sin(age * 9.1 + seed * 11.0)
	return (smoothstep(0.0, 0.18, age) * (1.0 + 0.9 * exp(-age * 7.0)) * w) * (clampf(left, 0.0, 1.0) if left < 1.0 else 1.0) * (1.0 if left > 0.6 else 0.6 + 0.4 * sin(age * 37.0 + seed * 5.0))

var coast: Coast; var world: World
var wide := 1.0                                  # how much wider than an eye the lens is open in the dark (its opening film's: NightFilm.OPEN)
var flares: Array[Flare] = []
var sparks: Array = []                 # what flashes and is over: [at, colour, its age, its life]
var fires := {}                        # what burns on as long as it is told each step (burn): key -> [at, colour, told in this step]
var tide := 0.0                        # the clock of the sea, the clouds and the snow: it stands while the fight does
var day := 0.0; var much := 0.8        # the first light (0..1, and on to 2: the morning after it); how much it snows
var list: Array = []                   # this step's lights, the first the shadows' own: [at, colour, how bright at the guns, who]
var most := CoastArt.MOST
var at_guns := Vector3(0, 17, 0)       # where "at the guns" is
var up := Vector3.ZERO; var glow := Vector3.ZERO      # what the sky gives just now (without the first light); what the cloud alone does
var used := 1.0                         # ...how used to the dark it is just now, 0..1
var _key = null; var _shade := 0.0; var _haze_t := 0.0; var _haze := Vector3(-1, -1, -1)
var show: NightLook = null
var R := RandomNumberGenerator.new()

func _init(a: Coast) -> void:
	coast = a; world = a.world; R.seed = 4242; most = 4 if CoastArt.low() else CoastArt.MOST; show = NightLook.new(); a.G.add_child(show); show.setup(CoastArt.low()); step(0.0)

## a flare lit at p (power 1: one of the big ones), that has burned for `age` already
func pop(p: Vector3, power := 1.0, age := 0.0, life := BURN) -> Flare:
	if flares.size() >= MOST_FLARES: flares.pop_front()
	var f := Flare.new(); f.power = power; f.life = life; f.seed = R.randf(); f.at = p; flares.push_back(f)
	if age > 0.0:
		for i in int(age / 0.1): f.step(0.1)
	return f
## a burst or a gun's flash: `power` as FLARE is, over in `life` s
func flash(p: Vector3, power: float, life := 0.16, col := WARM) -> void:
	if sparks.size() < 24: sparks.push_back([p, col * _cut(p, power), 0.0, life])
## what burns there in this step (an aeroplane going down, wreckage on the water)
func burn(key: String, p: Vector3, power: float, col := WARM) -> void: fires[key] = [p, col * _cut(p, power), true]
func _cut(p: Vector3, power: float) -> float: return minf(power, BLAZE * (0.45 if bool(Store.settings.get("flashLess", false)) else 1.0) * maxf(100.0, p.distance_squared_to(at_guns)))      # (번쩍임 줄이기, as every flash of the game)
func clear() -> void: flares.clear(); sparks.clear(); fires.clear(); _key = null; day = 0.0; used = 1.0
## how much light falls on something out there, from all of them (whether it can be seen by it: NightRaid)
func on(p: Vector3) -> float:
	var e := 0.0
	for q: Array in list: var c: Vector3 = q[1]; e += maxf(c.x, maxf(c.y, c.z)) / maxf(1.0, p.distance_squared_to(q[0]))
	return e

func step(dt: float) -> void:
	tide += dt; var i := 0
	while i < flares.size():
		var f := flares[i]; f.step(dt)
		if f.age >= f.life or f.at.y < 1.0: flares.remove_at(i)
		else: i += 1
	i = 0
	while i < sparks.size():
		sparks[i][2] += dt
		if sparks[i][2] >= sparks[i][3]: sparks.remove_at(i)
		else: i += 1
	list.clear()
	for f in flares: if f.k > 0.0: _add(f.at, TINT * _cut(f.at, FLARE * f.power * f.k), f)
	for s: Array in sparks: _add(s[0], s[1] * pow(1.0 - s[2] / s[3], 1.6), s)
	for k: String in fires.keys():
		var q: Array = fires[k]
		if not q[2]: fires.erase(k); continue
		_add(q[0], q[1] * (0.85 + 0.15 * sin(tide * 17.0 + k.hash() % 7)), k); q[2] = false
	list.sort_custom(func(a: Array, b: Array) -> bool: return a[2] > b[2])
	_first(dt)
	if list.size() > most: list.resize(most)
	_tell(dt); show.step(self, dt)
func _add(p: Vector3, col: Vector3, who) -> void: list.push_back([p, col, maxf(col.x, maxf(col.y, col.z)) / maxf(100.0, p.distance_squared_to(at_guns)), who])
## which of them throws the shadows
func _first(dt: float) -> void:
	if list.is_empty(): _key = null; _shade = 0.0; return
	var i := -1
	for j in list.size(): if is_same(list[j][3], _key): i = j; break
	if i < 0: _key = list[0][3]; _shade = 0.0; i = 0
	elif i > 0 and list[0][2] > HOLD * list[i][2]:
		_shade = maxf(0.0, _shade - dt / TURN_T)
		if _shade <= 0.0: _key = list[0][3]; i = 0
	else: _shade = minf(1.0, _shade + dt / TURN_T)
	if i > 0: var q: Array = list[i]; list.remove_at(i); list.push_front(q)

func _tell(dt: float) -> void:
	var at := PackedVector3Array(); var col := PackedVector3Array(); var sum := Vector3.ZERO; var far := Vector3.ZERO
	for q: Array in list:
		at.push_back(q[0]); col.push_back(q[1]); var d2 := (q[0] as Vector3).distance_squared_to(at_guns); sum += q[1] / maxf(100.0, d2); far += q[1] / maxf(OFF * OFF, d2)
	var n := at.size(); glow = far * GLOW
	while at.size() < CoastArt.MOST: at.push_back(Vector3(0, -1e4, 0)); col.push_back(Vector3.ZERO)
	var there := maxf(sum.x, maxf(sum.y, sum.z)); used = move_toward(used, clampf(1.0 - there / DARK_AT, 0.0, 1.0), dt / (DARK_T if there < DARK_AT * (1.0 - used) else LIT_T))
	var dawn := Vector3(0.185, 0.215, 0.275) * day; up = SKY * lerpf(1.0, DARK * wide, used) * maxf(0.0, 1.0 - day) + dawn + glow
	CoastArt.tell("l_at", at); CoastArt.tell("l_col", col); CoastArt.tell("l_n", n); CoastArt.tell("sky_now", up); CoastArt.tell("lamp_now", LAMP * maxf(0.0, 1.0 - 0.8 * day)); CoastArt.tell("back_now", sum); CoastArt.tell("tide", tide); CoastArt.tell("day", day); CoastArt.tell("much", much)
	CoastArt.tell("dawn_now", Vector3(0.42, 0.17, 0.06) * day)
	coast.boom.lights(at, col, n, up)
	# the stage's own lamps, for the guns, the men and what is in your hand
	var key := Vector3.ZERO; var off := Vector3(0, 1, 0)
	if n > 0: var d: Vector3 = at[0] - at_guns; off = d.normalized(); key = col[0] / maxf(100.0, d.length_squared())      # (as it is summed above: what is left for the others must not go under nought)
	var rest := sum - key; world.lit_by(off * 120.0, key, _shade, up + rest * 0.55, up * 0.45 + LAMP * 0.05 + sum * 0.10)
	# the haze takes the colour of what burns in it
	_haze_t -= dt; if _haze_t > 0.0: return
	_haze_t = 0.1; var h := up * 0.46 + far * Vector3(0.017, 0.019, 0.024) + Vector3(0.10, 0.075, 0.06) * day; CoastArt.tell("haze_now", h)
	if (h - _haze).length() > 0.02 * maxf(0.004, _haze.length()): _haze = h; world.haze_to(h, float(world.style.density)); coast.boom.air(Gfx.display(h, float(world.style.exposure)))
func gone() -> void: clear(); list.clear(); show = null; coast = null; world = null
