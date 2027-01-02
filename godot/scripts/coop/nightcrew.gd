class_name CrewNight
extends CrewRaid
## 최종장2's night in 협동 (1.121.0): as the day's raid (CrewRaid), with what is of the night's own (NightRaid):
##
##   guns   all four are the army's: the host has the one the film leaves him in, each friend one of the other three, and the
##          battery's own men what is left. When a friend goes, a man comes for his
##   clock  the five minutes are the same on every copy, by the host's: the base's flares, the parts and their mending go by it on each.
##          Which party is on its way, and how many, the host tells ("party"), and each hears the command post tell of it
##   T      everybody has flares of his own; one put up lights the night for all of us ("flare")
##   runway the guard; bombs that fall on it are seen by all ("bombs")
##   비호   they come by the host's clock ("relief"); which of them fires at what, and what it brings down, is the host's word on every copy
##          ("aim", "swat"), and so is when it is won

const BIG := ["an2", "s9", "jet"]      # (HEAVY: these come as many times as many, one after another; of the small ones as many as are then wanting)

func _was() -> Dictionary: return NightRaid.night_counts()
func _alone() -> int: return NightRaid.night_total()
func _full(k: float) -> Array: return night_grown(k)
func _spares() -> void: raid.hang_up("an2", ceili(6.0 * many)); raid.hang_up("s9", ceili(2.0 * many)); raid.hang_up("jet", ceili(3.0 * many))

## the seven parts with `k` times as many, to the one
static func night_grown(k: float) -> Array:
	var out: Array = NightRaid.PARTS.duplicate(true); var due := roundi(NightRaid.night_total() * k); var over := {}; var small := 0
	for w: Dictionary in out:
		for e: Array in w.list:
			if e[1] in BIG: over[e[1]] = float(over.get(e[1], 0.0)) + int(e[2]) * k; var n := roundi(over[e[1]]); over[e[1]] -= n; due -= n; _spread(e, n)
			else: small += int(e[2])
	var each := float(due) / small; var left := 0.0
	for w: Dictionary in out:
		for e: Array in w.list:
			if not e[1] in BIG: left += int(e[2]) * each; var n := roundi(left); left -= n; _spread(e, n)
	return out
## (in the same time, the closer together; where alone there is one, side by side)
static func _spread(e: Array, n: int) -> void:
	var was := int(e[2]); e[2] = n
	if n < 2 or n == was: return
	if was > 1: e[3] = float(e[3]) * was / n
	else: e[3] = 2.4 if e[1] in BIG else 1.0; e[5] = maxf(float(e[5]), 14.0)

# ---------------- whose gun is whose ----------------
func _deal() -> void:
	var l: Array = range(1, ab.posts.size())
	for s: int in c.used: places[s] = 0 if s == 0 else int(l.pop_front())
	last = places.duplicate()
## as many of the army's own men as there are guns that none of us has
func _soldiers() -> int: return maxi(0, ab.posts.size() - 1 - c.pals.values().filter(func(f: Friend) -> bool: return not f.out()).size())

## one who gives up his seat waits outside the sandbags, behind them
func _stand(g: Gunner, m: Mount) -> void:
	super._stand(g, m); var C := ab as Coast; g.path = [C.behind(m, 2.9), C.behind(m, 6.4) + Vector3(1.4 if m.i % 2 == 0 else -1.4, 0, 0)]

# ---------------- each frame ----------------
func clock(dt: float) -> void:
	if c.game.ended or raid.over or not c.live: return
	(raid as NightRaid).clocked(minf(dt, maxf(0.0, NightRaid.LAST - raid.wt)))
func _what(f: AirRaid.Flyer, by: int) -> Array: var l := super._what(f, by); l.push_back(f.grp); return l
func _new(l: Array) -> void:
	super._new(l); var f := of(int(l[0]))
	if f != null and l.size() > 15: f.grp = int(l[15])
	if f != null: f.shown = 0.0

# ---------------- told ----------------
func word(from: int, what: String, l: Array) -> void:
	if raid == null: return
	var r := raid as NightRaid
	match what:
		"flare":
			if l[0] is Vector3 and (l[0] as Vector3).length() < 3000.0: r.up(l[0], c.name_of(from))
			return
	if from != 0 or leads: super.word(from, what, l); return
	match what:
		"party":
			var i := clampi(int(l[0]), 0, NightRaid.PARTS.size() - 1); var j := int(l[1])
			if j >= 0 and j < NightRaid.PARTS[i].list.size(): r.tell(i, j, int(l[2]), int(l[3]))
		"bombs": r._bombs(l[0], l[1], clampi(int(l[2]), 1, 8))
		"relief": r.wt = NightRaid.LAST; r.relieved()
		"aim":
			if r.rescue != null: r.rescue.aim(int(l[0]), of(int(l[1])))
		"swat":
			var f := of(int(l[0]))
			if f != null and f.live: r.swat(f)
		"wave": pass      # (the night's parts go by the clock)
		_: super.word(from, what, l)
