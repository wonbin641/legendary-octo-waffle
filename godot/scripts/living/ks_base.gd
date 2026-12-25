class_name KsBase
extends RefCounted
## What every living-room toy's kind does unless its own file says otherwise (1.90.0): its files (ks_*.gd) extend this and
## LivingFoes, LivingBreak and KeepsakeArt call these on the kind (static functions all: no toy keeps a script object)

## the looks of it warm() makes ahead (its opts: a nutcracker's role, a crane's colour)
static func variants() -> Array: return [{}]
## its far mesh's key ("": none)
static func far_key(e: Enemies.Foe) -> String: return e.type
## whether it sees you
static func sees(_t: ToyFoes, e: Enemies.Foe, dist: float) -> bool: return LivingFoes.sees(e, dist)
## hurt, not broken
static func hurt(_t: ToyFoes, _e: Enemies.Foe) -> void: pass
## what a hit on it chips off: [stuff (wood, paper, tin, lacquer, porcelain), its colour]
static func stuff(_e: Enemies.Foe, _part: Dictionary) -> Array: return ["wood", Color("c8a06a")]
## what a hit leaves on it besides its chips
static func struck(_b: ToyBreak, _e: Enemies.Foe, _at: Vector3, _dir: Vector3, _weak: bool, _dmg: float) -> void: pass
## it is broken: what it leaves (its squad, its flock, its shots)
static func gone(_t: ToyFoes, _e: Enemies.Foe) -> void: pass
## a hit about to land: the damage it takes (below 0: none, taken up whole)
static func took(_t: ToyFoes, _e: Enemies.Foe, dmg: float, _at: Vector3, _dir: Vector3, _weak: bool, _part: Dictionary, _cause: String) -> float: return dmg
## the meshes it makes only when it breaks or acts (a bell, a cork), made ahead behind the loading card (LivingFoes.warm)
static func extras() -> void: pass
## ...and what is first drawn as it acts, for Rehearsal (1.105.0): how it looks
static func looks() -> Array: return []
