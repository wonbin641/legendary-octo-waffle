class_name March
extends Airbase
## Stage 최종장3's place ((다음 버전), the owner's: "두돈반 북진 만들어. 이런 첨부파일같은 지형들을 지나 개마고원까지 안전하게 도착하는것으로"):
## the road north, in seven stretches (MarchLand), one after the other, each with its own land, light and weather. Made-up land: the names
## on the map are borrowed, the places are not.
const MAP := ["pine", "river", "pass", "sand", "night", "mud", "snow"]
var sect := 0; var land: MarchLand = null; var view: MarchView = null; var key := ""; var sun := Vector3.UP
var _eye := Vector3.ZERO

func build(w: World, group: Node3D, S: Dictionary) -> void:
	world = w; G = group; R.seed = int(S.seed); Phys.set_world_size(MarchLand.BOX); Phys.set_nav(24, 1.0); enter(int(w.get_meta("march_at", 1)))

## the stretch `k` (1 to 7) from now on: what was there before goes
func enter(k: int, made: MarchLand = null) -> void:
	if view != null: view.gone()
	land = made
	if land == null: land = MarchLand.new(); land.load_up(k)
	sect = k; key = land.key; light(); view = MarchView.new(); G.add_child(view); view.setup(land, world)
static func way_of(az: float, el: float) -> Vector3: var a := deg_to_rad(az); var e := deg_to_rad(el); return Vector3(sin(a) * cos(e), sin(e), -cos(a) * cos(e))
## its light and air
func light() -> void:
	var L: Dictionary = MarchArt.LOOK[key]; var S := {}
	for q: String in ["fog", "density", "hemi", "moon", "exposure", "shadowFar"]: S[q] = L[q]
	sun = way_of(land.info.sun[0], land.info.sun[1]); S["sunOff"] = [sun.x * 100.0, sun.y * 100.0, sun.z * 100.0]; world.relight(S); var m := MarchArt.sky(key); m.set_shader_parameter("sun_dir", sun); world.dome.material_override = m; air(0.0)
func air(base: float) -> void:
	var L: Dictionary = MarchArt.LOOK[key]; var g := Gfx.scene_for(Vector3(L.glow[0], L.glow[1], L.glow[2]).min(Vector3.ONE * 0.96), float(L.exposure))
	Gfx.set_air(Vector4(sun.x, sun.y, sun.z, float(L.glow[3])), Vector3(pow(maxf(g.x, 0.0), 0.45), pow(maxf(g.y, 0.0), 0.45), pow(maxf(g.z, 0.0), 0.45)), Vector4(base, 1.0 / maxf(float(L.mist[0]), 0.1), float(L.mist[1]), 0.0))
## where one looks from
func look(e: Vector3, at_once := false) -> void:
	_eye = e; world.style["stand"] = land.ground(e.x, e.z); var w := land.road_at(e.x, e.z); air(land.at(w.y).y if absf(w.x) < 900.0 else e.y - 3.0)
	if at_once: view.settle(e)
	else: view.look(e)
func gone() -> void:
	super.gone(); Gfx.set_air(); if view != null: view.gone(); view = null
	land = null
func regrade() -> void:
	if view != null: var e := _eye; view.gone(); view = MarchView.new(); G.add_child(view); view.setup(land, world); view.settle(e)
