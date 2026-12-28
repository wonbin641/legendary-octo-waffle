class_name WarSky
extends Node3D
## The weather of stage 8's war (1.117.0, the owner's pick: "눈과 비 · 겨울 북진 장면을 찍을 수 있어요"): clear, rain or snow, over the hour
## that is set (WarUi.light). It changes the picture and the sound, never the fight: the war of a number goes the same in all of them.
##   what falls   thin cards in a box that goes with the eye, by the war's own clock, so that slow motion and a pause hold the rain too
##   what lies    snow gathers on the land, the roofs, the woods and what stands still, and the rivers freeze; rain makes it all dark and shining (paint)
##   the air      greyer, the far land gone sooner, the sun hidden (style)
##   the storm    lightning now and then in the rain, and its thunder

const KINDS := {"clear": "맑음", "rain": "비", "snow": "눈"}
const LAY := 14.0; const GO := 7.0       # snow lies thick after so long, and is gone in this
const FALL := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled, world_vertex_coords;
uniform vec3 box = vec3(30.0, 18.0, 30.0); uniform vec3 vel = vec3(2.2, -17.0, 1.1); uniform float now = 0.0; uniform float some = 1.0; uniform float flake = 0.0; uniform vec3 tone = vec3(0.6, 0.66, 0.7);
varying float vA; varying vec2 vUv;
%s
void vertex() {
	vec3 eye = CAMERA_POSITION_WORLD; float s = CUSTOM0.w; vec3 p = CUSTOM0.xyz * box + vel * (0.8 + 0.4 * s) * now;
	p += vec3(sin(now * 0.9 + s * 40.0), 0.0, cos(now * 0.7 + s * 90.0)) * 0.5 * flake; vec3 r = mod(p - eye + box * 0.5, box) - box * 0.5; float d = length(r);
	vec3 al = normalize(vel) * 0.85; vec3 sd = normalize(cross(al, r) + vec3(1e-5)) * 0.010 * (1.0 + d * 0.10);
	if (flake > 0.5) { float w = (0.022 + 0.020 * fract(s * 7.0)) * (1.0 + d * 0.06); vec3 n = r / max(d, 0.01); sd = normalize(cross(vec3(0.0, 1.0, 0.0), n) + vec3(1e-5)) * w; al = cross(n, sd); }
	vA = smoothstep(0.7, 2.2, d) * (1.0 - smoothstep(0.34, 0.5, max(max(abs(r.x) / box.x, abs(r.z) / box.z), abs(r.y) / box.y))) * step(0.1, eye.y + r.y) * step(fract(s * 13.0), some);
	vUv = UV; VERTEX = eye + r + al * (UV.y - 0.5) + sd * (UV.x - 0.5);
}
void fragment() {
	float q = 1.0 - pow(abs(vUv.x * 2.0 - 1.0), 2.0); float a = flake > 0.5 ? smoothstep(1.0, 0.45, length(vUv * 2.0 - 1.0)) * 0.9 : q * smoothstep(0.0, 0.3, vUv.y) * smoothstep(1.0, 0.7, vUv.y) * 0.30;
	a *= vA; if (a <= 0.004) discard;
	ALBEDO = albedo_of(tone); ALPHA = a;
}
"""
var kind := "clear"; var snow := 0.0; var wet := 0.0; var now := 0.0
var world: World; var flash := 0.0       # (how much of a lightning's light there is, 0..1)
var _fall: MeshInstance3D; var _m: ShaderMaterial; var _some := 0.0; var _was := Vector2(-1, -1); var _storm := 7.0; var _thunder := -1.0; var _lit := 0.0; var _moon := 1.0; var rng := RandomNumberGenerator.new()

func setup(w: World) -> void:
	world = w; name = "Weather"; rng.seed = 808; _fall = RuinsArt.air(2600, {}, false, 5); var sh := Shader.new(); sh.code = FALL % Gfx.ALBEDO_GLSL; _m = ShaderMaterial.new(); _m.shader = sh; _m.render_priority = 5; _fall.material_override = _m; _fall.visible = false; add_child(_fall); paint(0.0, 0.0)
## what lies on everything there is: snow, wet (0..1)
static func paint(snow_: float, wet_: float) -> void:
	for m: ShaderMaterial in [KoreaArt.ground(), KoreaArt.mat(), KoreaArt._sea, WarTown.mat()]: if m != null: m.set_shader_parameter("snow", snow_); m.set_shader_parameter("wet", wet_)
## another weather. full: as if it had come down for hours already
func turn(k: String, full := false) -> void:
	kind = k; _storm = rng.randf_range(4.0, 8.0); _thunder = -1.0; flash = 0.0
	if k != "clear": _m.set_shader_parameter("flake", 1.0 if k == "snow" else 0.0); _m.set_shader_parameter("vel", Vector3(0.9, -1.7, 0.4) if k == "snow" else Vector3(2.2, -17.0, 1.1)); _some = 1.0 if full else 0.0
	if full: snow = 1.0 if k == "snow" else 0.0; wet = 1.0 if k == "rain" else 0.0
	step(0.0, 0.0, true)
func leave() -> void: paint(0.0, 0.0); flash = 0.0

## dt: real seconds, wdt: the war's; still: no lightning (움직임 줄이기)
func step(dt: float, wdt: float, still := false) -> void:
	now += minf(wdt, dt * 1.5); _m.set_shader_parameter("now", now); _some = move_toward(_some, 0.0 if kind == "clear" else 1.0, dt / 2.5); _fall.visible = _some > 0.0; _m.set_shader_parameter("some", _some)
	snow = move_toward(snow, 1.0 if kind == "snow" else 0.0, minf(wdt, dt * 1.5) / (LAY if kind == "snow" else GO)); wet = move_toward(wet, 1.0 if kind == "rain" else 0.0, minf(wdt, dt * 1.5) / 6.0)
	if Vector2(snow, wet) != _was: _was = Vector2(snow, wet); paint(snow, wet)
	if kind == "rain" and dt > 0.0:
		Snd.hum(3, "cl_rain", 0.55 * _some, Snd.listener); _storm -= wdt
		if _storm <= 0.0: _storm = rng.randf_range(10.0, 22.0); _thunder = rng.randf_range(0.8, 2.4); _lit = 0.0 if still else 0.5
	_lit = maxf(0.0, _lit - dt); flash = Ruins._flick(_lit) if _lit > 0.0 else 0.0
	if world != null and is_instance_valid(world) and (_lit > 0.0 or _moon != 1.0): _moon = 1.0 + flash * 2.2; world.moon.light_energy = float(world.style.moon[1]) * _moon
	if _thunder > 0.0: _thunder -= dt; if _thunder <= 0.0: Snd.play("cl_thunder1", rng.randf_range(0.5, 0.9), null, true)

## how the stage is lit in this weather: `over` (the hour's, WarUi.LIGHT) greyed. {}: the stage's own light as it is
static func style(over: Dictionary, k: String) -> Dictionary:
	if k == "clear": return over
	var S: Dictionary = World.STAGE_STYLE[Store.ST_KOREA].duplicate(); S.merge(over, true); var o := over.duplicate(); var snowy := k == "snow"
	var grey := func(c: Array, much: float, by: float) -> Array: var l := (float(c[0]) * 0.3 + float(c[1]) * 0.55 + float(c[2]) * 0.15) * by; return [lerpf(float(c[0]) * by, l * 0.98, much), lerpf(float(c[1]) * by, l * 1.0, much), lerpf(float(c[2]) * by, l * 1.06, much)]
	o.fog = grey.call(S.fog, 0.8, 1.08 if snowy else 0.66); o.zenith = grey.call(S.zenith, 0.75, 1.9 if snowy else 1.05); o.density = float(S.density) * (2.1 if snowy else 2.0); o.day = false
	o.moon = [S.moon[0], float(S.moon[1]) * (0.5 if snowy else 0.34)]; o.hemi = [Color(S.hemi[0]).lerp(Color("c9d2da"), 0.5).to_html(false), S.hemi[1], float(S.hemi[2]) * (1.05 if snowy else 0.88)]
	return o
