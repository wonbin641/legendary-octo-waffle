class_name KitchenTex
extends RefCounted
## The pictures stage 5-1's kitchen is painted with (1.87.0, KitchenArt), made when first wanted and kept, as the room's are
## (RoomTex): the floor's glazed tiles, the white tiles behind the counters, the counters' marble, the red gingham of the
## tablecloth, the curtain and the chairs' pads, a sponge's pores, toast's crumb and the burners' blue flame. Each is drawn
## with the engine's own image calls and a few small loops (a few hundredths of a second each).

## a picture of one colour
static func _solid(w: int, h: int, c: Color) -> Image:
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8); img.fill(c); return img
## a grey picture laid over another at this opacity (0..255): its light and dark carried into the colours under it
static func _over(img: Image, grey: Image, a: int) -> void:
	grey.convert(Image.FORMAT_RGBA8); var d := grey.get_data()
	for i in range(3, d.size(), 4): d[i] = a
	img.blend_rect(Image.create_from_data(grey.get_width(), grey.get_height(), false, Image.FORMAT_RGBA8, d), Rect2i(0, 0, grey.get_width(), grey.get_height()), Vector2i.ZERO)
## a rectangle laid over the picture (blended, or filled), wrapped round its sides: a tile's row runs off one side and on at
## the other
static func _wrap(img: Image, x: int, y: int, w: int, h: int, c: Color, blend := true) -> void:
	var W := img.get_width()
	for ox in [-W, 0, W]:
		var r := Rect2i(x + ox, y, w, h).intersection(Rect2i(0, 0, W, img.get_height()))
		if r.size.x <= 0 or r.size.y <= 0: continue
		if blend: img.blend_rect(_solid(r.size.x, r.size.y, c), Rect2i(Vector2i.ZERO, r.size), r.position)
		else: img.fill_rect(r, c)

# ---------------- the floor ----------------
static func tile() -> ImageTexture: return RoomTex._keep("k_tile", func() -> ImageTexture: return _tile())
## the floor's tiles, two by two of them (each 5 m, a real tile's 30 cm: the picture 10 m across): cream and a warm grey in a
## checker, low in contrast as a kitchen's are; each tile's glaze mottled a little, its edges eased (a lighter line along its
## top and left, a darker along its bottom and right), the grout between them
static func _tile() -> ImageTexture:
	var n := 256; var t := 128; var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	var cols := [Color("cdc4b2"), Color("b9ae9c")]   # (1.87.0, the glare rule: ebe4d5 and d3c8b7 came out near white in the sun, KitchenArt.WHITE_CAP)
	for a in 2:
		for b in 2: img.fill_rect(Rect2i(a * t, b * t, t, t), cols[(a + b) % 2])
	_over(img, RoomTex.noise(n, n, 1.0, 31, 0.035, 3), 30)
	_over(img, RoomTex.noise(n, n, 1.0, 32, 0.12, 2), 14)
	for a in 2:
		for b in 2:
			var x0 := a * t; var y0 := b * t
			img.blend_rect(_solid(t - 6, 2, Color(1, 1, 1, 0.34)), Rect2i(0, 0, t - 6, 2), Vector2i(x0 + 3, y0 + 2))
			img.blend_rect(_solid(2, t - 6, Color(1, 1, 1, 0.28)), Rect2i(0, 0, 2, t - 6), Vector2i(x0 + 2, y0 + 3))
			img.blend_rect(_solid(t - 6, 2, Color(0, 0, 0, 0.12)), Rect2i(0, 0, t - 6, 2), Vector2i(x0 + 3, y0 + t - 4))
			img.blend_rect(_solid(2, t - 6, Color(0, 0, 0, 0.1)), Rect2i(0, 0, 2, t - 6), Vector2i(x0 + t - 4, y0 + 3))
	var g := Color("a1978a")
	for y in [0, t - 1, t, n - 1]: img.fill_rect(Rect2i(0, y, n, 1), g)
	for x in [0, t - 1, t, n - 1]: img.fill_rect(Rect2i(x, 0, 1, n), g)
	img.convert(Image.FORMAT_RGB8)
	return RoomTex.tex(img)

# ---------------- behind the counters ----------------
static func subway() -> ImageTexture: return RoomTex._keep("k_subway", func() -> ImageTexture: return _subway())
## the white tiles behind the counters: glazed, 2.5 m by 1.25 m (a real one's 15 by 7.5 cm), laid in a running bond (the
## picture two across and two up: 5 m by 2.5 m); each a little puffed, its glaze lighter along its top and darker along its
## bottom, a shade apart from its neighbours; the grout a warm grey
static func _subway() -> ImageTexture:
	var W := 256; var H := 128; var tw := 128; var th := 64
	var img := Image.create(W, H, false, Image.FORMAT_RGBA8); img.fill(Color("c4bdb0"))
	var R := RandomNumberGenerator.new(); R.seed = 41
	for row in 2:
		var off := 0 if row == 0 else -th
		for k in 2:   # (the second row's first tile runs off the left side and on at the right)
			var x0 := off + k * tw; var y0 := row * th
			var base := Color("d8d3c8").darkened(R.randf_range(0.0, 0.035))   # (the glare rule: f4f1ea before)
			_wrap(img, x0 + 1, y0 + 1, tw - 2, th - 2, base, false)
			_wrap(img, x0 + 3, y0 + 2, tw - 6, 3, Color(1, 1, 1, 0.45))
			_wrap(img, x0 + 4, y0 + 5, tw - 8, 3, Color(1, 1, 1, 0.2))
			_wrap(img, x0 + 3, y0 + th - 6, tw - 6, 4, Color(0.35, 0.3, 0.25, 0.16))
			_wrap(img, x0 + 2, y0 + 3, 3, th - 7, Color(0.35, 0.3, 0.25, 0.08))
			_wrap(img, x0 + tw - 5, y0 + 3, 3, th - 7, Color(0.35, 0.3, 0.25, 0.12))
	_over(img, RoomTex.noise(W, H, 1.0, 43, 0.05, 2), 10)
	img.convert(Image.FORMAT_RGB8)
	return RoomTex.tex(img)

# ---------------- the counters' tops ----------------
static func marble() -> ImageTexture: return RoomTex._keep("k_marble", func() -> ImageTexture: return _marble())
## white marble (the picture 16 m across; its white d4d0c7 by the glare rule, f4f2ed before): soft grey veins wandering through it, finer and fainter ones between, a cloudiness
## in the white; three seamless noises, the veins where one crosses its middle
static func _marble() -> ImageTexture:
	var n := 256
	var A := _seamless(n, 7, 1.0 / 70.0, 5, 55.0); var B := _seamless(n, 8, 1.0 / 26.0, 3, 18.0); var C := _seamless(n, 9, 1.0 / 90.0, 3, 0.0)
	var a := A.get_data(); var b := B.get_data(); var c := C.get_data(); var out := PackedByteArray(); out.resize(n * n * 3)
	var base := Color("d4d0c7"); var vein := Color("8c8b90"); var warm := Color("b8aa98")
	for i in n * n:
		var va := absf(a[i] / 255.0 - 0.5); var v1 := clampf(1.0 - va / 0.022, 0.0, 1.0); v1 *= v1
		var v1s := clampf(1.0 - va / 0.07, 0.0, 1.0) * 0.35   # (a soft halo round each vein)
		var vb := absf(b[i] / 255.0 - 0.5); var v2 := clampf(1.0 - vb / 0.012, 0.0, 1.0) * 0.45
		var cl := c[i] / 255.0
		var k := clampf(v1 * 0.62 + v1s * 0.22 + v2 * 0.3, 0.0, 0.85); var w := 0.94 + 0.06 * cl
		var col := (base * w).lerp(vein.lerp(warm, cl * 0.6), k)
		out[i * 3] = int(clampf(col.r, 0.0, 1.0) * 255.0); out[i * 3 + 1] = int(clampf(col.g, 0.0, 1.0) * 255.0); out[i * 3 + 2] = int(clampf(col.b, 0.0, 1.0) * 255.0)
	return RoomTex.tex(Image.create_from_data(n, n, false, Image.FORMAT_RGB8, out))
static func _seamless(n: int, sd: int, freq: float, oct: int, warp: float) -> Image:
	var nz := FastNoiseLite.new(); nz.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH; nz.seed = sd; nz.frequency = freq
	nz.fractal_type = FastNoiseLite.FRACTAL_FBM; nz.fractal_octaves = oct; nz.fractal_gain = 0.5
	if warp > 0.0: nz.domain_warp_enabled = true; nz.domain_warp_amplitude = warp; nz.domain_warp_frequency = freq * 0.6
	var img := nz.get_seamless_image(n, n, false, false, 0.1, true); img.convert(Image.FORMAT_L8); return img

# ---------------- cloth ----------------
static func gingham_red() -> ImageTexture: return RoomTex._keep("k_gingham", func() -> ImageTexture: return _gingham_red())
## red and white gingham, 8 checks a tile (the room's blue one's weave): cream white, pale red where one band crosses, deep red
## where two do, each band's edge a thread darker, the cotton's faint weave over it all
static func _gingham_red() -> ImageTexture:
	var n := 256; var s := 32; var img := Image.create(n, n, false, Image.FORMAT_RGBA8); img.fill(Color("d6cfc3"))   # (the glare rule: ece5da before)
	var lt := Color("e6a096"); var dk := Color("c0302a")
	for k in range(0, n / s, 2):
		img.fill_rect(Rect2i(0, k * s, n, s), lt); img.fill_rect(Rect2i(k * s, 0, s, n), lt)
	for a in range(0, n / s, 2):
		for b in range(0, n / s, 2): img.fill_rect(Rect2i(a * s, b * s, s, s), dk)
	for k in n / s:
		img.blend_rect(_solid(n, 2, Color(0.45, 0.08, 0.06, 0.16)), Rect2i(0, 0, n, 2), Vector2i(0, k * s))
		img.blend_rect(_solid(2, n, Color(0.45, 0.08, 0.06, 0.16)), Rect2i(0, 0, 2, n), Vector2i(k * s, 0))
	_over(img, RoomTex.noise(n, n, 1.0, 19, 0.35, 2), 40)
	img.convert(Image.FORMAT_RGB8)
	return RoomTex.tex(img)

# ---------------- soft things ----------------
static func pores() -> ImageTexture: return RoomTex._keep("k_pores", func() -> ImageTexture: return _pores(5, 0.11, 0.5))
## a sponge's pores (the picture 2 m across): small dark holes in a light froth (grey: the sponge's colour is its mesh's)
static func bread() -> ImageTexture: return RoomTex._keep("k_bread", func() -> ImageTexture: return _pores(6, 0.07, 0.62))
## toast's crumb (3 m across): bigger, softer holes, lighter
static func _pores(sd: int, freq: float, lo: float) -> ImageTexture:
	var nz := FastNoiseLite.new(); nz.noise_type = FastNoiseLite.TYPE_CELLULAR; nz.seed = sd; nz.frequency = freq
	nz.cellular_return_type = FastNoiseLite.RETURN_DISTANCE; nz.fractal_type = FastNoiseLite.FRACTAL_FBM; nz.fractal_octaves = 2
	var img := nz.get_seamless_image(128, 128, false, false, 0.1, true); img.convert(Image.FORMAT_RGBA8)
	RoomTex.lift(img, lo); img.convert(Image.FORMAT_RGB8)
	return RoomTex.tex(img)

# ---------------- fire ----------------
static func flame() -> ImageTexture: return RoomTex._keep("k_flame", func() -> ImageTexture: return _flame())
## a gas flame's tongue (32 by 64, its foot at the bottom): deep blue round a lighter core low down, to nothing at its tip;
## laid on with light added (KitchenArt.flame_ring)
static func _flame() -> ImageTexture:
	var W := 32; var H := 64; var img := Image.create(W, H, false, Image.FORMAT_RGBA8)
	var blue := Color(0.1, 0.28, 1.0); var core := Color(0.6, 0.88, 1.0)
	for y in H:
		var h := 1.0 - (y + 0.5) / H   # 0 at its foot, 1 at its tip
		var w := 0.92 * pow(maxf(1.0 - h, 0.0), 0.65) * (0.6 + 0.4 * smoothstep(0.0, 0.18, h))
		for x in W:
			var u := absf((x + 0.5) / W * 2.0 - 1.0); var d := u / maxf(w, 0.001)
			var a := clampf(1.0 - d, 0.0, 1.0) * smoothstep(0.0, 0.07, h) * (1.0 - smoothstep(0.5, 1.0, h))
			var kc := clampf(1.0 - d * 1.7, 0.0, 1.0) * (1.0 - smoothstep(0.08, 0.42, h))
			var c := blue.lerp(core, kc)
			img.set_pixel(x, y, Color(c.r, c.g, c.b, clampf(a * (0.7 + 0.3 * kc), 0.0, 1.0)))
	return RoomTex.tex(img)
