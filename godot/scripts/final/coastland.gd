class_name CoastLand
extends FieldLand
## The ground of 최종장2's coast (1.121.0) as bullets, feet and the smoke ask for it: two pictures tools/coast/build.py measured on
## the very land that is drawn: the hilltop every 25 cm, all the coast every 4 m (with how far the water's edge is from there).
## Under the sea it goes on down; what flies is stopped by the water itself, at 0.

var _h := PackedFloat32Array(); var _hn := 0; var _hx := 0.0; var _hz := 0.0; var _hk := 0.0                                        # the hill: its heights, how many a side, where the first is, how many a metre
var _s := PackedFloat32Array(); var _sw := 0; var _sh := 0; var _sx := 0.0; var _sz := 0.0; var _sk := 0.0      # the coast: [metres to the water's edge (minus: out in the water), height] a pixel
var high := 0.0      # the highest of it: what flies over that need not be asked
func _init(info: Dictionary) -> void:
	super([])
	var a := (load(CoastArt.DIR + "hill.res") as Image).duplicate() as Image; a.convert(Image.FORMAT_RF); _h = a.get_data().to_float32_array(); _hn = a.get_width(); _hx = info.near[0]; _hz = info.near[1]; _hk = _hn / (float(info.near[2]) - _hx)
	var b := (load(CoastArt.DIR + "shore.res") as Image).duplicate() as Image; b.convert(Image.FORMAT_RGF); _s = b.get_data().to_float32_array(); _sw = b.get_width(); _sh = b.get_height(); _sx = info.shore[0]; _sz = info.shore[1]; _sk = _sw / (float(info.shore[2]) - _sx)
	for i in range(1, _s.size(), 2): high = maxf(high, _s[i])
func _far(x: float, z: float, c: int) -> float:
	var u := clampf((x - _sx) * _sk - 0.5, 0.0, _sw - 1.001); var v := clampf((z - _sz) * _sk - 0.5, 0.0, _sh - 1.001); var i := int(u); var j := int(v); var k := (j * _sw + i) * 2 + c; u -= i; v -= j
	return lerpf(lerpf(_s[k], _s[k + 2], u), lerpf(_s[k + _sw * 2], _s[k + _sw * 2 + 2], u), v)
## how far the water's edge is (minus: out in the water)
func away(x: float, z: float) -> float: return _far(x, z, 0)
func y(x: float, z: float) -> float:
	var u := (x - _hx) * _hk - 0.5; var v := (z - _hz) * _hk - 0.5
	if u < 0.0 or v < 0.0 or u >= _hn - 1.0 or v >= _hn - 1.0: return _far(x, z, 1)
	var i := int(u); var j := int(v); var k := j * _hn + i; u -= i; v -= j
	return lerpf(lerpf(_h[k], _h[k + 1], u), lerpf(_h[k + _hn], _h[k + _hn + 1], u), v)
## how far along d from o the ground or the water is, INF if not within `far`; and which way it looks there (n)
func ray(o: Vector3, d: Vector3, far: float) -> float:
	n = Vector3.UP; var t := 0.0; var was := 0.0
	while true:
		var p := o + d * t
		if d.y >= 0.0 and p.y > high: return INF
		var g := p.y - maxf(y(p.x, p.z), 0.0)
		if g <= 0.0:
			var l := was; var r := t
			for i in 10:
				var m := (l + r) * 0.5; var q := o + d * m
				if q.y > maxf(y(q.x, q.z), 0.0): l = m
				else: r = m
			n = up(o.x + d.x * r, o.z + d.z * r); return r
		if t >= far: return INF
		was = t; t = minf(far, t + clampf(g * 0.6, 0.15, 60.0))
	return INF
