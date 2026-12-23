class_name KkBase
extends RefCounted
## What every kind of the kitchen's toys has (KitchenFoes: 1.101.0), as each would be if it did nothing of its own. A kind is a
## set of static functions, never an object: KkFruit and the rest take these over and write the ones they need. Each has
## its own PARTS (its hit spheres: id, o where, r how big, mult and weak: what a hit there is worth)

## each look the kind comes in (the opts its rig takes): made once behind the loading card
static func variants() -> Array: return [{}]
## the key of its far mesh ("": none, its parts are drawn at their coarsest far off)
static func far_key(e: Enemies.Foe) -> String: return e.type
## its model: parts under e.g, its hit spheres (e.parts), its eye and its muzzle
static func rig(_t: ToyFoes, _e: Enemies.Foe, _opts: Dictionary) -> void: pass
## its places among the hundred (put: game.gd's; at: ToyFoes._spots')
static func place(_t: ToyFoes, _put: Callable, _at: Callable) -> void: pass
## a new fight
static func reset() -> void: pass
## meshes and materials beyond its model's (behind the loading card)
static func extras() -> void: pass

static func sees(_t: ToyFoes, e: Enemies.Foe, dist: float) -> bool: return KitchenFoes.sees(e, dist)
## its mind, each frame it is awake
static func act(_t: ToyFoes, e: Enemies.Foe, dt: float, _dist: float, _to: Vector2, _face_yaw: float) -> void: KitchenFoes.ground(e, 0.0, 0.0, dt)
## its pose, each frame it is awake and near enough to be drawn in parts
static func pose(_t: ToyFoes, _e: Enemies.Foe, _dt: float) -> void: pass
## stunned: what it does meanwhile (it stands, or falls to what is under it)
static func stunned(_t: ToyFoes, e: Enemies.Foe, dt: float) -> void: KitchenFoes.ground(e, 0.0, 0.0, dt)
## let go of by a saucer, it has come down
static func landed(_t: ToyFoes, _e: Enemies.Foe) -> void: pass
## what goes on beyond any one of them, each frame
static func room(_t: ToyFoes, _dt: float) -> void: pass

## a hit about to land: the damage to take (below 0: none, taken up whole)
static func took(_t: ToyFoes, _e: Enemies.Foe, dmg: float, _at: Vector3, _dir: Vector3, _weak: bool, _part: Dictionary, _cause: String) -> float: return dmg
## hurt and still whole
static func hurt(_t: ToyFoes, _e: Enemies.Foe) -> void: pass
## what the part struck is made of, and its colour: [stuff (KitchenBreak.CHIPS), colour]
static func stuff(_e: Enemies.Foe, _part: Dictionary) -> Array: return ["plastic", Color("f4f1e8")]
## what a hit shows beyond its chips and its knock
static func struck(_b: ToyBreak, _e: Enemies.Foe, _at: Vector3, _dir: Vector3, _weak: bool, _dmg: float) -> void: pass
## its skin has changed (a hit's flash, wet, scorched): the parts in a material of their own
static func skinned(_e: Enemies.Foe, _fl: bool, _wet: bool, _ch: int) -> void: pass
## broken: let go of whatever it holds
static func gone(_t: ToyFoes, _e: Enemies.Foe) -> void: pass
## how it comes apart (k.dead: its state; k.g_taken: its node is kept or given away)
static func fell(_b: ToyBreak, e: Enemies.Foe, _weak: bool, _d: Vector3) -> void: e.g.visible = false
## its frames as it comes apart: true once nothing more of it is to be moved
static func dying(_b: ToyBreak, _e: Enemies.Foe, _dt: float) -> bool: return true

# ---------------- small things the kinds share ----------------
## a limb along a smooth path through pts, its radius from radii (one each)
static func limb(k: ArtKit, pts: Array, radii: Array, n := 4, sides := 10) -> void:
	var path := ArtKit.spline(pts, n); var rr: Array = []
	for i in path.size():
		var seg := mini(i / n, radii.size() - 2); var f := float(i - seg * n) / n
		rr.push_back(lerpf(float(radii[seg]), float(radii[seg + 1]), clampf(f, 0.0, 1.0)))
	k.tube(path, rr, sides)
## a basis whose y is y (a ring round it: ArtKit.torus is round its y)
static func ybasis(y: Vector3) -> Basis:
	var yy := y.normalized(); var x := Vector3.RIGHT - yy * yy.x
	if x.length_squared() < 1e-6: x = Vector3.BACK - yy * yy.z
	x = x.normalized(); return Basis(x, yy, x.cross(yy))
## a flat painted mark lying on a surface at p, its normal n
static func mark(k: ArtKit, p: Vector3, n: Vector3, rx: float, ry: float, col, rough := 0.45, thick := 0.012) -> void:
	k.toward(p, -n); k.paint(col, 0.0, rough).ball(Vector3(0.0, 0.0, -thick * 0.2), Vector3(rx, ry, thick), 12, 4); k.pop()
## a toy's eye on a surface at p facing n: a white, a dark pupil with a glint; `lid` 0..1 how far a cross lid of `col` comes
## down over it, slanting down toward the nose (`inw`: the eye's own side of the face, +1 where x is over 0)
static func toon_eye(k: ArtKit, p: Vector3, n: Vector3, r: float, look := Vector2.ZERO, lid := 0.0, col = "1e1b1a", inw := 0.0, white := "ffffff") -> void:
	k.toward(p, -n)   # (its +z out of the surface)
	k.paint(white, 0.0, 0.18).ball(Vector3.ZERO, Vector3(r, r * 1.12, r * 0.42), 14, 8)
	k.paint("1b1716", 0.0, 0.12).ball(Vector3(look.x * r, look.y * r, r * 0.3), Vector3(r * 0.52, r * 0.6, r * 0.2), 12, 6)
	k.paint("ffffff", 0.0, 0.1).ball(Vector3(look.x * r + r * 0.18, look.y * r + r * 0.22, r * 0.46), Vector3.ONE * r * 0.15, 6, 4)
	if lid > 0.0:
		k.push(Transform3D(Basis(Vector3.BACK, inw * 0.42), Vector3(0.0, r * (1.32 - lid * 0.95), 0.0)))
		k.paint(col, 0.0, 0.45).ball(Vector3(0.0, 0.0, r * 0.06), Vector3(r * 1.12, r * 0.55, r * 0.52), 12, 6)
		k.pop()
	k.pop()
## a spring of its own (a squash, a wobble): k[key] the value, k[key + "_v"] its speed; toward `rest`, stiffness w, damping z
static func spring(k: Dictionary, key: String, rest: float, w: float, z: float, dt: float) -> float:
	var x := float(k.get(key, rest)); var v := float(k.get(key + "_v", 0.0)); var n := maxi(1, ceili(dt / 0.012)); var h := dt / n
	for i in n: v += ((rest - x) * w * w - 2.0 * z * w * v) * h; x += v * h
	k[key] = x; k[key + "_v"] = v; return x
static func kick(k: Dictionary, key: String, v: float) -> void: k[key + "_v"] = float(k.get(key + "_v", 0.0)) + v
