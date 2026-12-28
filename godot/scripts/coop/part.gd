class_name CrewPart
extends RefCounted
## What a kind of stage has of its own to agree about in 협동, besides who is where and who is hurt (Crew; 1.112.0): the heap at
## 2-1's wall, 2-2's giant. Made as the stage is peopled (Crew.crowd), asked by Crew at the places named here; a stage that
## needs nothing of its own has none.

var c: Crew

func _init(crew: Crew) -> void: c = crew
## whether the crowd's number is its own doing, as many times as many (else twins are made of those there: Crew._twin); and how many times
func crowds() -> bool: return false
func ratio() -> float: return c.more
## each frame of the fight, on every copy
func step(_dt: float) -> void: pass
## a letter of its own (say): what, and what goes with it; and a packet of its own that may be lost
func word(_from: int, _what: String, _l: Array) -> void: pass
func bytes(_from: int, _b: PackedByteArray) -> void: pass
func say(l: Array, to := 255) -> void: c.post([Crew.OWN] + l, to)
## something asked of the host's copy (Crew.ask)
func asked(_from: int, _what: String) -> void: pass
## a place for one more like e (INF: none), and that one just put there
func room(e: Enemies.Foe, R: World.Rng) -> Vector3: return c._room(e, R)
func twinned(_e: Enemies.Foe, _t: Enemies.Foe) -> void: pass
## what one of them is at, as a word for the others; that word heard from who keeps it; its turn here, though it is not ours to keep
func at(e: Enemies.Foe) -> String: return e.bs
func placed(_e: Enemies.Foe) -> void: pass
func minds(_e: Enemies.Foe) -> void: pass
## the one of us it goes for, whoever is nearest (a seat; -1: as ever)
func whom(_e: Enemies.Foe) -> int: return -1
## it is in the middle of something, and carries on with it at the same one of us
func busy(_e: Enemies.Foe) -> bool: return false
## a shot or a blast of yours has carried so far (Enemies.noise)
func noise(_at: Vector3, _r: float) -> void: pass
## one who comes later: what more is to be told of him, and that where it is told
func about(_e: Enemies.Foe) -> Array: return []
func made(_e: Enemies.Foe, _a: Array) -> void: pass
## a blow of yours has just been dealt to one of them; and one told of, its health here as it is there (Crew._hit)
func struck(_e: Enemies.Foe) -> void: pass
func settled(_e: Enemies.Foe) -> void: pass
## which of its lives a blow meets, for one that has several with a health each (-1: it has but one). One dealt to a life that is over here
## by the time it is told takes nothing off the next (Crew._hit)
func life(_e: Enemies.Foe) -> int: return -1
## what else of those down is counted here than whole ones, told with the host's word of them (Crew._roll); and that word, where a
## friend's copy has stayed at odds with it
func tally() -> int: return 0
func counted(_n: int) -> void: pass
## one of them has begun a move here, with its warning (the toys: KitchenFoes.start, LivingFoes.start)
func began(_e: Enemies.Foe, _verb: String, _tel: String, _at: Vector3, _r: float, _to: Vector3, _half: float) -> void: pass
## one of us is on his feet again
func pays(_e: Enemies.Foe) -> float: return -1.0      # what one of them pays of what he pays alone, if it is not as his kind does (Crew.pay)
func risen(_seat: int) -> void: pass
## ...or has given up; you: what you were at let go of
func out() -> void: pass
## ...or has left the room
func gone(_seat: int) -> void: pass
## the stage is won, by the host's word (on the others' copies)
func won() -> void: pass
## you are down and coming back, or down for good, where the stage itself sees to that (6-A: CrewTower), and how long it is yet; whether the
## host's roll of them is of any use there
func lying() -> bool: return false
func spent() -> bool: return false
func wait() -> float: return 0.0
func rolls() -> bool: return true
func end() -> void: c = null
## it goes for this one of us from here on (Crew._goes); the turn of one of them for a friend begins (seat), or is over (mine)
func turned_to(_e: Enemies.Foe) -> void: pass
func swap(_seat: int) -> void: pass
