class_name CrewPart
extends RefCounted
## What a kind of stage has of its own to agree about in 협동, besides who is where and who is hurt (Crew; (다음 버전)): the heap at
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
## one who comes later: what more is to be told of him, and that where it is told
func about(_e: Enemies.Foe) -> Array: return []
func made(_e: Enemies.Foe, _a: Array) -> void: pass
## a blow of yours has just been dealt to one of them
func struck(_e: Enemies.Foe) -> void: pass
## one of us is on his feet again
func risen(_seat: int) -> void: pass
func end() -> void: c = null
