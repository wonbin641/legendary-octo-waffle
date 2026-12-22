class_name RoomTex
extends RefCounted
## The pictures stage 5's room is painted with (1.67.0, RoomArt), made when first wanted and kept: wood's grain (grey, the
## wood's colour is its mesh's), the bedding's blue gingham, the blanket's knit, the play rug's town of roads, ponds and
## houses, the globe's map, the garden seen through the window and the tape measure's and the ruler's marks. All drawn with
## the engine's own image calls (rows filled, noise stretched), so they take a few hundredths of a second, not seconds.

static var _tex := {}
static func _keep(key: String, make: Callable) -> ImageTexture:
	if not _tex.has(key): _tex[key] = make.call()
	return _tex[key]
static func tex(img: Image) -> ImageTexture:
	img.generate_mipmaps(); return ImageTexture.create_from_image(img)

## a row-filled round (or egg: rx, ry) in pixels, cut to the picture
static func disc(img: Image, cx: float, cy: float, rx: float, ry: float, c: Color) -> void:
	var y0 := maxi(int(floor(cy - ry)), 0); var y1 := mini(int(ceil(cy + ry)), img.get_height() - 1)
	for y in range(y0, y1 + 1):
		var dy := (y + 0.5 - cy) / ry
		if absf(dy) > 1.0: continue
		var hw := rx * sqrt(1.0 - dy * dy); var x0 := maxi(int(round(cx - hw)), 0); var x1 := mini(int(round(cx + hw)), img.get_width())
		if x1 > x0: img.fill_rect(Rect2i(x0, y, x1 - x0, 1), c)
## a quarter (or any part) of a ring about (cx, cy): between radii r0 and r1, on the side sx (x: +1 right, -1 left), sy (y)
static func ring_q(img: Image, cx: float, cy: float, r0: float, r1: float, sx: int, sy: int, c: Color) -> void:
	var y_a := int(floor(cy)) if sy > 0 else int(floor(cy - r1)); var y_b := int(ceil(cy + r1)) if sy > 0 else int(ceil(cy))
	for y in range(maxi(y_a, 0), mini(y_b, img.get_height())):
		var dy := absf(y + 0.5 - cy)
		if dy > r1: continue
		var outer := sqrt(r1 * r1 - dy * dy); var inner := sqrt(maxf(r0 * r0 - dy * dy, 0.0))
		var xa := cx + inner * sx; var xb := cx + outer * sx
		var x0 := maxi(int(round(minf(xa, xb))), 0); var x1 := mini(int(round(maxf(xa, xb))), img.get_width())
		if x1 > x0: img.fill_rect(Rect2i(x0, y, x1 - x0, 1), c)
static func rect(img: Image, x: float, y: float, w: float, h: float, c: Color) -> void:
	var r := Rect2i(int(round(x)), int(round(y)), maxi(int(round(w)), 1), maxi(int(round(h)), 1)).intersection(Rect2i(0, 0, img.get_width(), img.get_height()))
	if r.size.x > 0 and r.size.y > 0: img.fill_rect(r, c)
## a stretched noise picture (grey, 0..1), seamless, w x h, its features 'sx' times as long across as up
static func noise(w: int, h: int, sx: float, sd: int, freq: float, oct := 4, warp := 0.0) -> Image:
	var nz := FastNoiseLite.new(); nz.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH; nz.seed = sd; nz.frequency = freq
	nz.fractal_type = FastNoiseLite.FRACTAL_FBM; nz.fractal_octaves = oct; nz.fractal_gain = 0.55
	if warp > 0.0: nz.domain_warp_enabled = true; nz.domain_warp_amplitude = warp; nz.domain_warp_frequency = freq * 0.5
	var img := nz.get_seamless_image(maxi(int(w / sx), 4), h, false, false, 0.1, true)
	img.convert(Image.FORMAT_RGBA8); img.resize(w, h, Image.INTERPOLATE_CUBIC)
	return img
## a picture lifted toward white: each pixel's v becomes lo + (1 - lo) * v
static func lift(img: Image, lo: float) -> void:
	var w := Image.create(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8); w.fill(Color(1, 1, 1, lo))
	img.blend_rect(w, Rect2i(0, 0, img.get_width(), img.get_height()), Vector2i.ZERO)
## a colour laid over a picture at this opacity: grey noise under it comes out as that colour, a little lighter and darker
static func tint(img: Image, c: Color, a: float) -> void:
	var w := Image.create(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8); w.fill(Color(c.r, c.g, c.b, a))
	img.blend_rect(w, Rect2i(0, 0, img.get_width(), img.get_height()), Vector2i.ZERO)

# ---------------- wood ----------------
## wood's grain: long soft streaks with finer lines in them, grey about 0.86 (the wood's colour is its mesh's). u runs along
## the grain: the picture is 8 m along it and 2 m across (RoomArt's wood material)
static func wood() -> ImageTexture: return _keep("wood", func() -> ImageTexture: return _wood())
## (1.81.0, B-66: the owner's video of the room, its pine's grain plain to see) a pine board's grain: growth rings as long
## lines a little darker than the wood between (each year's late wood), wandering slowly, here and there a long arch where the
## saw cut across them, fibres and pores along them; grey about 0.85 as before (the wood's colour is its mesh's). Made 128 by
## 256 and stretched four times along the grain. Before 1.81.0: soft noise streaks stretched eight times, a blur close up
static func _wood() -> ImageTexture:
	var w := 128; var h := 256; var lines := 12.0
	var slow := FastNoiseLite.new(); slow.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH; slow.seed = 11; slow.frequency = 0.012
	slow.fractal_type = FastNoiseLite.FRACTAL_FBM; slow.fractal_octaves = 3; slow.fractal_gain = 0.5
	var bend := slow.get_seamless_image(w, h, false, false, 0.1, true).get_data()   # (L8) the lines' slow wander, the streaks
	var fine := FastNoiseLite.new(); fine.noise_type = FastNoiseLite.TYPE_SIMPLEX; fine.seed = 3; fine.frequency = 0.16
	var grit := fine.get_seamless_image(w, h, false, false, 0.1, true).get_data()    # fibres and pores
	var arch := FastNoiseLite.new(); arch.noise_type = FastNoiseLite.TYPE_CELLULAR; arch.seed = 9; arch.frequency = 0.016
	arch.cellular_return_type = FastNoiseLite.RETURN_DISTANCE
	var cells := arch.get_seamless_image(w, h, false, false, 0.1, true).get_data()   # the arches
	var o := PackedByteArray(); o.resize(w * h)
	for y in h:
		var ry := float(y) / h * lines
		for x in w:
			var i := y * w + x; var b := bend[i] / 255.0; var c := cells[i] / 255.0
			var f := fposmod(ry + (b - 0.5) * 1.3 + c * c * 0.9, 1.0)
			var late := smoothstep(0.58, 0.8, f) * (1.0 - smoothstep(0.88, 1.0, f))
			o[i] = int(clampf(0.885 - 0.16 * late + 0.05 * (grit[i] / 255.0 - 0.5) + 0.08 * (b - 0.5), 0.0, 1.0) * 255.0)
	var img := Image.create_from_data(w, h, false, Image.FORMAT_L8, o)
	img.convert(Image.FORMAT_RGB8); img.resize(512, 256, Image.INTERPOLATE_CUBIC)
	return tex(img)

## (1.72.0, the catapults: CatArt) oak's grain as on a varnished toy: fine, close lines (each year's late wood) a little
## darker than the wood between, running straight with a slow wander and here and there a long arch, pores along them, the
## whole board a shade lighter or darker in long streaks. Grey about 0.86 (the wood's colour is its mesh's); u along the
## grain. RoomArt's oak lays it on 2.4 m along and 0.6 m across: 18 lines across it
static func oak() -> ImageTexture: return _keep("oak", func() -> ImageTexture: return _oak())
static func _oak() -> ImageTexture:
	var w := 128; var h := 256; var lines := 18.0
	var slow := FastNoiseLite.new(); slow.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH; slow.seed = 23; slow.frequency = 0.01
	slow.fractal_type = FastNoiseLite.FRACTAL_FBM; slow.fractal_octaves = 3; slow.fractal_gain = 0.5
	var bend := slow.get_seamless_image(w, h, false, false, 0.1, true).get_data()   # (L8) the lines' slow wander, the streaks
	var fine := FastNoiseLite.new(); fine.noise_type = FastNoiseLite.TYPE_SIMPLEX; fine.seed = 7; fine.frequency = 0.21
	var grit := fine.get_seamless_image(w, h, false, false, 0.1, true).get_data()    # the pores and the fibres
	var arch := FastNoiseLite.new(); arch.noise_type = FastNoiseLite.TYPE_CELLULAR; arch.seed = 5; arch.frequency = 0.02
	arch.cellular_return_type = FastNoiseLite.RETURN_DISTANCE
	var cells := arch.get_seamless_image(w, h, false, false, 0.1, true).get_data()   # where the saw cut across the rings: arches
	var o := PackedByteArray(); o.resize(w * h)
	for y in h:
		for x in w:
			var i := y * w + x; var b := bend[i] / 255.0
			var r := float(y) / h * lines + (b - 0.5) * 2.4 + pow(cells[i] / 255.0, 2.0) * 0.8
			var f := r - floorf(r)
			var late := smoothstep(0.62, 0.86, f) * (1.0 - smoothstep(0.92, 1.0, f))
			var g := grit[i] / 255.0
			var v := 0.86 - 0.075 * late + 0.035 * (g - 0.5) + 0.06 * (b - 0.5) - (0.03 if (late > 0.4 and g > 0.78) else 0.0)
			o[i] = int(clampf(v, 0.0, 1.0) * 255.0)
	var img := Image.create_from_data(w, h, false, Image.FORMAT_L8, o)
	img.convert(Image.FORMAT_RGB8); img.resize(512, h, Image.INTERPOLATE_CUBIC)
	return tex(img)
## (1.72.0) the end of an oak board, sawn across: its rings round a heart (each piece shows another part of them: CatArt
## slides the picture), a few cracks out from the heart. Grey; seamless, 0.8 m a side (RoomArt's endgrain)
static func endgrain() -> ImageTexture: return _keep("endgrain", func() -> ImageTexture: return _endgrain())
static func _endgrain() -> ImageTexture:
	var n := 160; var rings := 20.0
	var nz := FastNoiseLite.new(); nz.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH; nz.seed = 31; nz.frequency = 0.03
	nz.fractal_type = FastNoiseLite.FRACTAL_FBM; nz.fractal_octaves = 3
	var wob := nz.get_seamless_image(n, n, false, false, 0.1, true).get_data()
	var fine := FastNoiseLite.new(); fine.noise_type = FastNoiseLite.TYPE_SIMPLEX; fine.seed = 9; fine.frequency = 0.35
	var grit := fine.get_seamless_image(n, n, false, false, 0.1, true).get_data()
	var o := PackedByteArray(); o.resize(n * n)
	for y in n:
		for x in n:
			var i := y * n + x
			var dx := absf(x + 0.5 - n * 0.5); var dy := absf(y + 0.5 - n * 0.5)   # (round the picture's middle: seamless, as the tiles repeat it)
			var d := sqrt(dx * dx + dy * dy) / (n * 0.5) * rings * 0.5 + (wob[i] / 255.0 - 0.5) * 2.5
			var f := d - floorf(d)
			var ring := smoothstep(0.7, 0.88, f) * (1.0 - smoothstep(0.94, 1.0, f))
			var crack := 1.0 if (absf(atan2(y + 0.5 - n * 0.5, x + 0.5 - n * 0.5) - 0.7) < 0.012 or absf(atan2(y + 0.5 - n * 0.5, x + 0.5 - n * 0.5) + 2.1) < 0.01) and d > 3.0 else 0.0
			var v := 0.85 - 0.1 * ring - 0.08 * crack + 0.05 * (grit[i] / 255.0 - 0.5)
			o[i] = int(clampf(v, 0.0, 1.0) * 255.0)
	var img := Image.create_from_data(n, n, false, Image.FORMAT_L8, o); img.convert(Image.FORMAT_RGB8)
	return tex(img)
## (1.72.0) a three-strand rope's twist, round it (u, once round: 0.2 m) and along it (v, 0.2 m: a strand goes once round
## in that), each strand round in the middle and dark in the groove between it and the next, with fibres along it. Grey
static func rope() -> ImageTexture: return _keep("rope", func() -> ImageTexture: return _rope())
static func _rope() -> ImageTexture:
	var n := 64
	var fine := FastNoiseLite.new(); fine.noise_type = FastNoiseLite.TYPE_SIMPLEX; fine.seed = 3; fine.frequency = 0.5
	var grit := fine.get_seamless_image(n, n, false, false, 0.1, true).get_data()
	var o := PackedByteArray(); o.resize(n * n)
	for y in n:
		for x in n:
			var s := 3.0 * float(x) / n + 3.0 * float(y) / n; var f := s - floorf(s)
			var v := 0.42 + 0.5 * pow(sin(PI * f), 0.7) + 0.1 * (grit[y * n + x] / 255.0 - 0.5)
			o[y * n + x] = int(clampf(v, 0.0, 1.0) * 255.0)
	var img := Image.create_from_data(n, n, false, Image.FORMAT_L8, o); img.convert(Image.FORMAT_RGB8)
	return tex(img)

# ---------------- cloth ----------------
## blue and white gingham: white threads crossed with blue every other band, the blue on blue darkest.
## 8 checks a side (RoomArt: 12 m a side, a check 1.5 m, as the owner's video shows the bedding; 2.9 m and 36 cm before 1.81.0)
static func gingham() -> ImageTexture: return _keep("gingham", func() -> ImageTexture: return _gingham())
## (1.81.0, B-66: as the bedding in the owner's video) blue and white gingham, 8 checks a tile: white (a light warm grey, as
## the video's in the shade: a whiter one came out near white in the sun), pale blue where one band crosses, deep blue where
## two do, each band's threads a shade apart at its edges, a cotton's faint weave over it all
static func _gingham() -> ImageTexture:
	var n := 256; var s := 32; var img := Image.create(n, n, false, Image.FORMAT_RGBA8); img.fill(Color("d4cfc4"))
	var lt := Color("93b0dc"); var dk := Color("2f5aa6")
	for k in range(0, n / s, 2):
		img.fill_rect(Rect2i(0, k * s, n, s), lt); img.fill_rect(Rect2i(k * s, 0, s, n), lt)
	for a in range(0, n / s, 2):
		for b in range(0, n / s, 2): img.fill_rect(Rect2i(a * s, b * s, s, s), dk)
	for k in n / s:   # (the bands' edges: a thread's width a shade darker)
		img.blend_rect(_line(n, 2, Color(0.1, 0.2, 0.45, 0.16)), Rect2i(0, 0, n, 2), Vector2i(0, k * s))
		img.blend_rect(_line(2, n, Color(0.1, 0.2, 0.45, 0.16)), Rect2i(0, 0, 2, n), Vector2i(k * s, 0))
	var weave := noise(n, n, 1.0, 17, 0.35, 2); weave.convert(Image.FORMAT_RGBA8)
	var a8 := weave.get_data()
	for i in range(3, a8.size(), 4): a8[i] = 40   # (the weave laid over at a sixth)
	img.blend_rect(Image.create_from_data(n, n, false, Image.FORMAT_RGBA8, a8), Rect2i(0, 0, n, n), Vector2i.ZERO)
	img.convert(Image.FORMAT_RGB8)
	return tex(img)
static func _line(w: int, h: int, c: Color) -> Image:
	var l := Image.create(w, h, false, Image.FORMAT_RGBA8); l.fill(c); return l
## knitted stitches: columns of V's, grey (the yarn's colour is the mesh's). 8 stitches across, 10 up a tile
static func knit() -> ImageTexture: return _keep("knit", func() -> ImageTexture: return _knit())
static func _knit() -> ImageTexture:
	var n := 128; var cw := 16; var rh := 13
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8); img.fill(Color(0.55, 0.55, 0.55))
	for cx in range(0, n, cw):
		for ry in range(0, n + rh, rh):
			for y in rh + 3:
				var f := float(y) / (rh + 2); var g := 0.78 + 0.22 * (1.0 - f)
				var yy := ry + y - 3
				if yy < 0 or yy >= n: continue
				var lx := cx + int(f * 5.0); var rx := cx + cw - 7 - int(f * 5.0)
				img.fill_rect(Rect2i(lx, yy, 7, 1), Color(g, g, g)); img.fill_rect(Rect2i(rx, yy, 7, 1), Color(g * 0.94, g * 0.94, g * 0.94))
	img.resize(64, 64, Image.INTERPOLATE_BILINEAR); img.resize(n, n, Image.INTERPOLATE_CUBIC)
	img.convert(Image.FORMAT_RGB8)
	return tex(img)

# ---------------- the play rug ----------------
## the play rug's town, its picture over the whole rug: grass, a ring road and streets with dashed middles, two roundabouts (a sandy path round a little garden),
## crossings, ponds, parks, little houses and trees; a dark green binding round its edge. RUG_PX pixels a metre; the rug's
## (x, z) from (RUG[0], RUG[1]) at its top left
const RUG_PX := 20.0
static func rug(R: Array) -> ImageTexture: return _keep("rug", func() -> ImageTexture: return _rug(R))
static func _rug(R: Array) -> ImageTexture:
	var W := int((float(R[2]) - float(R[0])) * RUG_PX); var H := int((float(R[3]) - float(R[1])) * RUG_PX)
	var img := noise(W / 4, H / 4, 1.0, 31, 0.3, 3); img.resize(W, H, Image.INTERPOLATE_CUBIC)   # the pile: grey, under the grass's green
	tint(img, Color("93ca5d"), 0.86)
	var k := RUG_PX
	var X := func(x: float) -> float: return (x - float(R[0])) * k
	var Z := func(z: float) -> float: return (z - float(R[1])) * k
	# parks, a shade darker
	for p in [[-40.0, 52.5, 10.0, 8.0], [-8.0, 41.5, 12.0, 6.5], [22.0, 53.0, 9.0, 8.0], [-34.0, 42.0, 6.0, 4.0]]:
		rect(img, X.call(p[0]), Z.call(p[1]), p[2] * k, p[3] * k, Color("7cba4e"))
	var road := Color("a6aaae"); var rw := 2.4 * k; var line := Color("e6e4dc")
	# the ring road: a rectangle with round corners
	var L := -41.0; var Rr := 41.0; var T := 40.5; var B := 62.0; var cr := 4.5
	rect(img, X.call(L + cr), Z.call(T) - rw / 2, (Rr - L - 2 * cr) * k, rw, road); rect(img, X.call(L + cr), Z.call(B) - rw / 2, (Rr - L - 2 * cr) * k, rw, road)
	rect(img, X.call(L) - rw / 2, Z.call(T + cr), rw, (B - T - 2 * cr) * k, road); rect(img, X.call(Rr) - rw / 2, Z.call(T + cr), rw, (B - T - 2 * cr) * k, road)
	for q in [[L + cr, T + cr, -1, -1], [Rr - cr, T + cr, 1, -1], [L + cr, B - cr, -1, 1], [Rr - cr, B - cr, 1, 1]]:
		ring_q(img, X.call(q[0]), Z.call(q[1]), cr * k - rw / 2, cr * k + rw / 2, q[2], q[3], road)
	# streets across it, and one along its middle with a roundabout on it
	for sx in [-15.0, 17.0]: rect(img, X.call(sx) - rw / 2, Z.call(T), rw, (B - T) * k, road)
	var mz := 51.0
	rect(img, X.call(L), Z.call(mz) - rw / 2, (Rr - L) * k, rw, road)
	for rb in [[1.0, mz], [-28.0, mz]]:
		disc(img, X.call(rb[0]), Z.call(rb[1]), 4.0 * k, 4.0 * k, road); disc(img, X.call(rb[0]), Z.call(rb[1]), 2.1 * k, 2.1 * k, Color("e6d37a"))
		disc(img, X.call(rb[0]), Z.call(rb[1]), 0.6 * k, 0.6 * k, Color("88c25a"))
	# a winding street through the east: a quarter round from the middle street up to the ring
	ring_q(img, X.call(29.0), Z.call(mz - 10.5), 10.5 * k - rw / 2, 10.5 * k + rw / 2, 1, 1, road)
	# dashed white middles along the straight parts
	var dash := func(x0: float, z0: float, x1: float, z1: float) -> void:
		var len_ := Vector2(x1 - x0, z1 - z0).length(); var n := int(len_ / 1.8)
		for i in n:
			var f0 := (i * 1.8 + 0.45) / len_; var f1 := (i * 1.8 + 1.35) / len_
			if f1 > 1.0: break
			var ax := lerpf(x0, x1, f0); var az := lerpf(z0, z1, f0); var bx := lerpf(x0, x1, f1); var bz := lerpf(z0, z1, f1)
			if absf(bx - ax) > absf(bz - az): rect(img, X.call(ax), Z.call(az) - 0.12 * k, (bx - ax) * k, 0.24 * k, line)
			else: rect(img, X.call(ax) - 0.12 * k, Z.call(az), 0.24 * k, (bz - az) * k, line)
	dash.call(L + cr, T, Rr - cr, T); dash.call(L + cr, B, Rr - cr, B); dash.call(L, T + cr, L, B - cr); dash.call(Rr, T + cr, Rr, B - cr)
	for sx in [-15.0, 17.0]: dash.call(sx, T + 2.0, sx, mz - 2.0); dash.call(sx, mz + 2.0, sx, B - 2.0)
	dash.call(L + 2.0, mz, -32.5, mz); dash.call(-23.5, mz, -17.0, mz); dash.call(-13.0, mz, -3.5, mz); dash.call(5.5, mz, 15.0, mz); dash.call(19.0, mz, Rr - 2.0, mz)
	# zebra crossings by the junctions
	for c in [[-15.0, T + 3.2, true], [17.0, T + 3.2, true], [-15.0, B - 3.2, true], [17.0, B - 3.2, true], [-11.5, mz, false], [13.5, mz, false], [-36.0, mz, false], [37.5, mz, false]]:
		for i in 5:
			if c[2]: rect(img, X.call(c[0]) - rw / 2 + i * rw / 5.0 + 0.08 * k, Z.call(c[1]) - 0.5 * k, rw / 5.0 - 0.16 * k, 1.0 * k, line)
			else: rect(img, X.call(c[0]) - 0.5 * k, Z.call(c[1]) - rw / 2 + i * rw / 5.0 + 0.08 * k, 1.0 * k, rw / 5.0 - 0.16 * k, line)
	# ponds: blue with a pale rim
	for p in [[-29.0, 57.5, 6.0, 2.9], [30.0, 45.5, 5.2, 2.6], [5.5, 58.0, 4.2, 2.3], [-5.5, 45.0, 3.0, 1.8]]:
		disc(img, X.call(p[0]), Z.call(p[1]), (p[2] + 0.5) * k, (p[3] + 0.5) * k, Color("c8e7a4"))
		disc(img, X.call(p[0]), Z.call(p[1]), p[2] * k, p[3] * k, Color("4fa8de")); disc(img, X.call(p[0] - p[2] * 0.25), Z.call(p[1] - p[3] * 0.3), p[2] * 0.45 * k, p[3] * 0.35 * k, Color("7cc3ec"))
	# a car park
	rect(img, X.call(-11.0), Z.call(55.0), 7.0 * k, 4.6 * k, Color("9a9da1"))
	for i in 6: rect(img, X.call(-10.6 + i * 1.15), Z.call(55.2), 0.12 * k, 1.8 * k, line); rect(img, X.call(-10.6 + i * 1.15), Z.call(57.6), 0.12 * k, 1.8 * k, line)
	# little houses (seen from above: a roof of two halves) and trees, in the blocks between the roads
	var rng := RandomNumberGenerator.new(); rng.seed = 4242
	var roofs := [Color("d4483b"), Color("e07a35"), Color("3f78c4"), Color("c23a5a"), Color("7a5a44")]
	var free := func(x: float, z: float, r: float) -> bool:
		if absf(z - T) < 1.2 + r + 0.3 or absf(z - B) < 1.2 + r + 0.3 or absf(z - mz) < 1.2 + r + 0.3: return false
		if absf(x - L) < 1.2 + r + 0.3 or absf(x - Rr) < 1.2 + r + 0.3 or absf(x + 15.0) < 1.2 + r + 0.3 or absf(x - 17.0) < 1.2 + r + 0.3: return false
		for rb in [[1.0, mz], [-28.0, mz]]:
			if Vector2(x - rb[0], z - rb[1]).length() < 4.0 + r + 1.0: return false
		if Vector2((x - 29.0), (z - (mz - 10.5))).length() > 10.5 - 1.8 - r and Vector2((x - 29.0), (z - (mz - 10.5))).length() < 10.5 + 1.8 + r and x > 29.0 and z > mz - 10.5: return false
		for p in [[-29.0, 57.5, 6.0, 2.9], [30.0, 45.5, 5.2, 2.6], [5.5, 58.0, 4.2, 2.3], [-5.5, 45.0, 3.0, 1.8]]:
			if Vector2((x - p[0]) / (p[2] + 1.0 + r), (z - p[1]) / (p[3] + 1.0 + r)).length() < 1.0: return false
		if x > -11.5 and x < -3.5 and z > 54.5 and z < 60.0: return false
		return true
	var placed := 0; var tries := 0
	while placed < 46 and tries < 800:
		tries += 1
		var x := rng.randf_range(L + 2.5, Rr - 2.5); var z := rng.randf_range(T + 2.5, B - 2.5)
		if not free.call(x, z, 1.2): continue
		var w := rng.randf_range(1.6, 2.6); var d := rng.randf_range(1.4, 2.0); var rc: Color = roofs[rng.randi() % roofs.size()]
		rect(img, X.call(x - w / 2) + 2, Z.call(z - d / 2) + 3, w * k, d * k, Color(0, 0, 0, 1).lerp(Color("62a53b"), 0.55))   # its shadow
		rect(img, X.call(x - w / 2), Z.call(z - d / 2), w * k, d * k / 2, rc); rect(img, X.call(x - w / 2), Z.call(z), w * k, d * k / 2, rc.darkened(0.22))
		placed += 1
	placed = 0; tries = 0
	while placed < 120 and tries < 2000:
		tries += 1
		var x := rng.randf_range(L - 3.0, Rr + 3.0); var z := rng.randf_range(T - 3.5, B + 2.5)
		if x < float(R[0]) + 2.2 or x > float(R[2]) - 2.2 or z < float(R[1]) + 2.0 or z > float(R[3]) - 1.8: continue
		var r := rng.randf_range(0.45, 0.85)
		if not free.call(x, z, r): continue
		disc(img, X.call(x) + 2, Z.call(z) + 3, r * k, r * k, Color("4d8a2f"))
		disc(img, X.call(x), Z.call(z), r * k, r * k, Color("2f7a32")); disc(img, X.call(x - r * 0.3), Z.call(z - r * 0.3), r * 0.5 * k, r * 0.5 * k, Color("4a9a3e"))
		placed += 1
	# the binding round its edge, and a thin pale line inside it
	var bw := 0.9 * k
	rect(img, 0, 0, W, bw, Color("2f6b2a")); rect(img, 0, H - bw, W, bw, Color("2f6b2a")); rect(img, 0, 0, bw, H, Color("2f6b2a")); rect(img, W - bw, 0, bw, H, Color("2f6b2a"))
	var lw := 0.12 * k; var li := bw + 0.25 * k
	rect(img, li, li, W - 2 * li, lw, Color("e9e3c4")); rect(img, li, H - li - lw, W - 2 * li, lw, Color("e9e3c4")); rect(img, li, li, lw, H - 2 * li, Color("e9e3c4")); rect(img, W - li - lw, li, lw, H - 2 * li, Color("e9e3c4"))
	img.convert(Image.FORMAT_RGB8)
	return tex(img)

## (1.81.0, B-66) the rug's pile close up, a tile RoomArt lays on PILE_M metres: in blue its tufts (each tuft's top lighter
## than its sides), in red and green how far its fibres lean (RoomArt's rug carries its picture that far sideways, so a road's
## edge frays as a printed rug's does instead of showing the picture's pixels as steps)
const PILE_M := 0.8
static func pile() -> ImageTexture: return _keep("pile", func() -> ImageTexture: return _pile())
static func _pile() -> ImageTexture:
	var n := 256
	var nz := FastNoiseLite.new(); nz.noise_type = FastNoiseLite.TYPE_CELLULAR; nz.seed = 5; nz.frequency = 1.0 / 13.0
	nz.cellular_distance_function = FastNoiseLite.DISTANCE_EUCLIDEAN; nz.cellular_return_type = FastNoiseLite.RETURN_DISTANCE
	nz.cellular_jitter = 1.0; nz.fractal_type = FastNoiseLite.FRACTAL_NONE
	var tuft := nz.get_seamless_image(n, n, true, false, 0.1, true).get_data()   # (inverted: near a tuft's middle, light)
	var lean := FastNoiseLite.new(); lean.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH; lean.frequency = 1.0 / 14.0
	lean.fractal_type = FastNoiseLite.FRACTAL_FBM; lean.fractal_octaves = 2
	lean.seed = 11; var lx := lean.get_seamless_image(n, n, false, false, 0.1, true).get_data()
	lean.seed = 12; var lz := lean.get_seamless_image(n, n, false, false, 0.1, true).get_data()
	lean.seed = 13; lean.frequency = 1.0 / 4.0; var fib := lean.get_seamless_image(n, n, false, false, 0.1, true).get_data()   # (the fibres' own fuzz)
	var px := PackedByteArray(); px.resize(n * n * 3)
	for i in n * n:
		px[i * 3] = lx[i]; px[i * 3 + 1] = lz[i]; px[i * 3 + 2] = (tuft[i] + fib[i]) >> 1
	return tex(Image.create_from_data(n, n, false, Image.FORMAT_RGB8, px))

# ---------------- small pictures ----------------
## (1.81.0, B-66) cork: a fine crumb of lighter and darker grains, grey about 0.85 (the board's colour is its mesh's); 128
## pixels on 3 m
static func cork() -> ImageTexture: return _keep("cork", func() -> ImageTexture: return _cork())
static func _cork() -> ImageTexture:
	var nz := FastNoiseLite.new(); nz.noise_type = FastNoiseLite.TYPE_CELLULAR; nz.seed = 21; nz.frequency = 1.0 / 3.0
	nz.cellular_return_type = FastNoiseLite.RETURN_CELL_VALUE; nz.fractal_type = FastNoiseLite.FRACTAL_NONE
	var img := nz.get_seamless_image(128, 128, false, false, 0.1, true); img.convert(Image.FORMAT_RGBA8)
	lift(img, 0.7)
	img.convert(Image.FORMAT_RGB8)
	return tex(img)
## the globe's map, the whole world once round (u) and pole to pole (v): blue sea, green and sand-coloured land, white poles
static func globe() -> ImageTexture: return _keep("globe", func() -> ImageTexture: return _globe())
static func _globe() -> ImageTexture:
	var W := 256; var H := 128; var img := noise(W, H, 1.0, 3, 0.05, 3); tint(img, Color("2f6fb8"), 0.9)
	# (longitude 0..360 from u = 0, latitude 90 at the top) the land as a few blobs, roughly where the continents are
	var land := [[60, 32, 26, 16], [70, 50, 14, 14], [92, 76, 12, 22], [150, 34, 40, 18], [140, 58, 18, 14], [176, 70, 14, 16], [150, 80, 14, 18], [214, 96, 16, 10], [96, 30, 10, 10], [196, 40, 18, 12]]
	for b in land:
		disc(img, b[0], b[1], b[2], b[3], Color("5fa04a")); disc(img, b[0] + b[2] * 0.3, b[1] + b[3] * 0.2, b[2] * 0.5, b[3] * 0.45, Color("c2ad74"))
	rect(img, 0, 0, W, 8, Color("eef3f6")); rect(img, 0, H - 9, W, 9, Color("eef3f6"))
	for i in range(0, W, 32): rect(img, i, 0, 1, H, Color(1, 1, 1, 0.25))
	for j in range(16, H, 16): rect(img, 0, j, W, 1, Color(1, 1, 1, 0.25))
	img.convert(Image.FORMAT_RGB8)
	return tex(img)
## what the window shows: a bright summer garden, overexposed, as a room's window is from inside on a sunny day
static func view() -> ImageTexture: return _keep("view", func() -> ImageTexture: return _view())
static func _view() -> ImageTexture:
	var W := 128; var H := 256; var img := Image.create(W, H, false, Image.FORMAT_RGBA8)
	for y in H:
		var f := float(y) / H
		img.fill_rect(Rect2i(0, y, W, 1), Color("c8d8e4").lerp(Color("c2d6c4"), smoothstep(0.2, 0.75, f)))
	var rng := RandomNumberGenerator.new(); rng.seed = 77
	for i in 40:
		var x := rng.randf_range(-10, W + 10); var y := rng.randf_range(H * 0.35, H * 1.0); var r := rng.randf_range(10, 28)
		disc(img, x, y, r, r * 0.9, Color("a9cc93").lerp(Color("c2dcb8"), rng.randf()))
	img.resize(32, 64, Image.INTERPOLATE_BILINEAR); img.resize(W, H, Image.INTERPOLATE_CUBIC)
	img.convert(Image.FORMAT_RGB8)
	return tex(img)
## a rule's marks: one each 8 pixels (a centimetre: RoomArt lays 8 pixels on 0.36 m), longer each 5th and 10th, coming in
## from both its edges (v = 0 and v = 1), so a rule shows them along whichever edge faces you
static func ticks() -> ImageTexture: return _keep("ticks", func() -> ImageTexture: return _ticks())
static func _ticks() -> ImageTexture:
	var W := 640; var H := 64; var img := Image.create(W, H, false, Image.FORMAT_RGBA8); img.fill(Color(1, 1, 1))
	for i in range(0, W, 8):
		var l := 22 if i % 80 == 0 else (15 if i % 40 == 0 else 9)
		img.fill_rect(Rect2i(i, 0, 2, l), Color(0.08, 0.08, 0.08)); img.fill_rect(Rect2i(i, H - l, 2, l), Color(0.08, 0.08, 0.08))
	img.convert(Image.FORMAT_RGB8)
	return tex(img)

# ---------------- (1.88.0) earth, stone, brick, clay, felt and falling water ----------------
## (the yard's pictures until it went in 1.92.0: these seven the bathroom and the living room are painted with too, kept
## here as they were, each the same picture)
## a colour laid over the picture where a grey picture is light: its opacity rising from nothing at grey 'lo' to 'k' at 'hi'
## (patches of another colour, as noise lays them)
static func mix(img: Image, grey: Image, c: Color, lo: float, hi: float, k: float) -> void:
	grey.convert(Image.FORMAT_RGBA8); var d := grey.get_data(); var r := c.r8; var g := c.g8; var b := c.b8
	var l0 := lo * 255.0; var s := k / maxf((hi - lo) * 255.0, 1.0)
	for i in range(0, d.size(), 4):
		var a := clampf((d[i] - l0) * s, 0.0, 1.0)
		d[i] = r; d[i + 1] = g; d[i + 2] = b; d[i + 3] = int(a * 255.0)
	img.blend_rect(Image.create_from_data(grey.get_width(), grey.get_height(), false, Image.FORMAT_RGBA8, d), Rect2i(0, 0, grey.get_width(), grey.get_height()), Vector2i.ZERO)
## a rectangle filled on the picture, wrapped round its edges (the picture repeats)
static func wrap_rect(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	var W := img.get_width(); var H := img.get_height()
	for ox in [-W, 0, W]:
		for oy in [-H, 0, H]:
			var r := Rect2i(x + ox, y + oy, w, h).intersection(Rect2i(0, 0, W, H))
			if r.size.x > 0 and r.size.y > 0: img.fill_rect(r, c)
## the picture without its alpha, kept
static func opaque(img: Image) -> ImageTexture:
	img.convert(Image.FORMAT_RGB8); return tex(img)

static func soil() -> ImageTexture: return _keep("soil", func() -> ImageTexture: return _soil())
## potting soil, 6 m across (the pots' in the bathroom and the living room; the yard's beds until 1.92.0): dark and crumbly, lighter where it has dried, pebbles, a few white grains of perlite
static func _soil() -> ImageTexture:
	var n := 256; var img := Image.create(n, n, false, Image.FORMAT_RGBA8); img.fill(Color("3f2c1f"))
	mix(img, noise(n, n, 1.0, 61, 0.03, 3), Color("5e4430"), 0.45, 0.8, 0.8)
	mix(img, noise(n, n, 1.0, 62, 0.16, 2), Color("261a12"), 0.55, 0.85, 0.75)
	var R := RandomNumberGenerator.new(); R.seed = 63
	for i in 900:   # crumbs
		var c := Color("4d3727") if i % 3 else Color("2a1d14")
		wrap_rect(img, R.randi() % n, R.randi() % n, R.randi_range(1, 3), R.randi_range(1, 2), c)
	for i in 46:   # pebbles
		var x := R.randf_range(4, n - 4); var y := R.randf_range(4, n - 4); var r := R.randf_range(1.2, 3.4); var c := [Color("6e6253"), Color("857563"), Color("5a4c3e")][i % 3] as Color
		disc(img, x, y, r, r * R.randf_range(0.6, 1.0), c); disc(img, x - r * 0.3, y - r * 0.3, r * 0.4, r * 0.3, c.lightened(0.2))
	for i in 40: wrap_rect(img, R.randi() % n, R.randi() % n, 1, 1, Color("c9c4b8"))
	return opaque(img)

static func bark() -> ImageTexture: return _keep("bark", func() -> ImageTexture: return _bark())
## bark (the living room's logs, the monstera's stake, stalks; the yard's trees and stakes until 1.92.0): long furrows up it, ridges lighter between them, grey about 0.75 (its colour
## is its mesh's)
static func _bark() -> ImageTexture:
	var n := 128; var img := Image.create(n, n, false, Image.FORMAT_RGBA8); img.fill(Color(0.72, 0.72, 0.72))
	mix(img, noise(n, n, 0.18, 81, 0.05, 3, 8.0), Color(0.42, 0.42, 0.42), 0.45, 0.7, 0.9)
	mix(img, noise(n, n, 0.3, 82, 0.09, 2), Color(0.9, 0.9, 0.9), 0.6, 0.85, 0.6)
	return opaque(img)

static func bricks() -> ImageTexture: return _keep("bricks", func() -> ImageTexture: return _bricks())
## bricks (the living room's fireplace; the yard's wall until 1.92.0), 7.2 m by 2.4 m (two bricks across, two courses up: a real brick's 21.5 by 6.5 cm and its mortar), laid
## in a running bond: each brick a red or brown of its own, rough, its top a little lighter and its foot a little darker, the
## mortar a warm grey sunk between them
static func _bricks() -> ImageTexture:
	var W := 256; var H := 86; var bw := 128; var bh := 43; var img := Image.create(W, H, false, Image.FORMAT_RGBA8); img.fill(Color("a39885"))
	var cols := [Color("8a3a2b"), Color("97452f"), Color("7c3326"), Color("9f5038"), Color("833d2e"), Color("a1563f")]
	var R := RandomNumberGenerator.new(); R.seed = 101
	for row in 2:
		for k in 3:
			var x := k * bw - (bw / 2 if row % 2 else 0); var y := row * bh; var c: Color = cols[R.randi() % cols.size()]
			wrap_rect(img, x + 2, y + 2, bw - 4, bh - 4, c)
			wrap_rect(img, x + 2, y + 2, bw - 4, 2, c.lightened(0.1)); wrap_rect(img, x + 2, y + bh - 4, bw - 4, 2, c.darkened(0.18))
	mix(img, noise(W, H, 1.0, 102, 0.09, 3), Color("b46a4c"), 0.58, 0.88, 0.45)
	mix(img, noise(W, H, 1.0, 103, 0.22, 2), Color("4e2219"), 0.6, 0.9, 0.5)
	for i in 160: wrap_rect(img, R.randi() % W, R.randi() % H, R.randi_range(1, 2), 1, Color("5c2a20") if i % 2 else Color("b97a5e"))
	return opaque(img)

static func terracotta() -> ImageTexture: return _keep("terracotta", func() -> ImageTexture: return _terracotta())
## a clay pot's terracotta, 4 m across: orange-brown, a little uneven, a faint pale bloom where the water has dried out of it
static func _terracotta() -> ImageTexture:
	var n := 128; var img := Image.create(n, n, false, Image.FORMAT_RGBA8); img.fill(Color("a85a35"))
	mix(img, noise(n, n, 1.0, 111, 0.05, 3), Color("bc6b40"), 0.45, 0.8, 0.7)
	mix(img, noise(n, n, 1.0, 112, 0.025, 3, 12.0), Color("c08e70"), 0.7, 0.92, 0.32)
	mix(img, noise(n, n, 1.0, 113, 0.2, 2), Color("7e3f24"), 0.6, 0.9, 0.4)
	return opaque(img)

static func stone() -> ImageTexture: return _keep("stone", func() -> ImageTexture: return _stone())
## cast stone (the living room's fieldstone fireplace, pebbles; the yard's fountain until 1.92.0), 5 m across: a warm light grey, speckled dark and light, a little weathered
static func _stone() -> ImageTexture:
	var n := 128; var img := Image.create(n, n, false, Image.FORMAT_RGBA8); img.fill(Color("a29f97"))
	mix(img, noise(n, n, 1.0, 121, 0.04, 3), Color("b4b0a6"), 0.45, 0.8, 0.7)
	mix(img, noise(n, n, 1.0, 122, 0.03, 3, 10.0), Color("7d7f73"), 0.62, 0.86, 0.45)
	var R := RandomNumberGenerator.new(); R.seed = 123
	for i in 520: wrap_rect(img, R.randi() % n, R.randi() % n, 1, 1, Color("6e6b64") if i % 2 else Color("c2beb3"))
	return opaque(img)

static func felt() -> ImageTexture: return _keep("felt", func() -> ImageTexture: return _felt())
## felt (the gramophone's turntable, the piano's key strip; the yard's shed roof until 1.92.0), 4 m across: dark grey granules, the strips' overlaps as lighter lines across it
static func _felt() -> ImageTexture:
	var n := 128; var img := Image.create(n, n, false, Image.FORMAT_RGBA8); img.fill(Color("3d3f42"))
	mix(img, noise(n, n, 1.0, 131, 0.08, 2), Color("55575a"), 0.5, 0.85, 0.6)
	var R := RandomNumberGenerator.new(); R.seed = 132
	for i in 1400: wrap_rect(img, R.randi() % n, R.randi() % n, 1, 1, [Color("5e6063"), Color("2b2c2e"), Color("4a4b4e")][i % 3])
	for y in [0, 64]: img.fill_rect(Rect2i(0, y, n, 2), Color("4c4e52")); img.fill_rect(Rect2i(0, y + 2, n, 1), Color("2a2b2d"))
	return opaque(img)

static func falls() -> ImageTexture: return _keep("falls", func() -> ImageTexture: return _falls())
## falling water (the bathroom's taps and jets; the yard's fountain until 1.92.0): long streaks down it, lighter and darker (it runs: BathArt.flow)
static func _falls() -> ImageTexture:
	var n := 64; var img := Image.create(n, n * 2, false, Image.FORMAT_RGBA8); img.fill(Color(0.74, 0.8, 0.84))
	mix(img, noise(n, n * 2, 0.08, 161, 0.08, 2), Color(0.97, 0.98, 0.98), 0.5, 0.85, 0.85)
	mix(img, noise(n, n * 2, 0.1, 162, 0.12, 2), Color(0.55, 0.66, 0.72), 0.6, 0.9, 0.6)
	return opaque(img)
