class_name KsBubblefrog
extends KsBase
## (stub: being written)
static func rig(_t: ToyFoes, e: Enemies.Foe, _opts: Dictionary) -> void:
	var root := KeepsakeArt.joint(e.g, Vector3.ZERO); e.k.root = root
	KeepsakeArt.part(e, root, "stub_bubblefrog", func(a: ArtKit) -> void: a.paint("ff00ff").ball(Vector3(0, 1, 0), Vector3.ONE, 8, 6))
static func act(_t: ToyFoes, _e: Enemies.Foe, _dt: float, _dist: float, _to: Vector2, _face_yaw: float) -> void: pass
static func pose(_t: ToyFoes, _e: Enemies.Foe, _dt: float) -> void: pass
static func fell(_b: ToyBreak, e: Enemies.Foe, _weak: bool, _d: Vector3) -> void: e.k.dead = "gone"
static func dying(_b: ToyBreak, _e: Enemies.Foe, _dt: float) -> bool: return true
static func trap_tick(_t: ToyFoes, _dt: float) -> void: pass
