class_name YardTex
extends RefCounted
## The pictures stage 5-2's yard is painted with (1.88.0, YardArt), made when first wanted and kept, as the room's and the
## kitchen's are (RoomTex, KitchenTex): the mown lawn, the beds' soil, the terrace's sandstone paving, the wall's bricks, the
## house's lap siding, the sandbox's sand, the truck's ruts, bark, terracotta, cast stone, the shed's roofing felt, and the
## water's light on the pool and the fountain. Drawn with the engine's own image calls and a few small loops (a few hundredths of a second each).
## By the glare rule (stage 5 is not to dazzle: aim.tscn) none of them is near white: the yard is in the sun.

## a colour laid over the picture where a grey picture is light: its opacity rising from nothing at grey 'lo' to 'k' at 'hi'
## (patches of another colour, as noise lays them)
static func _mix(img: Image, grey: Image, c: Color, lo: float, hi: float, k: float) -> void:
	grey.convert(Image.FORMAT_RGBA8); var d := grey.get_data(); var r := c.r8; var g := c.g8; var b := c.b8
	var l0 := lo * 255.0; var s := k / maxf((hi - lo) * 255.0, 1.0)
	for i in range(0, d.size(), 4):
		var a := clampf((d[i] - l0) * s, 0.0, 1.0)
		d[i] = r; d[i + 1] = g; d[i + 2] = b; d[i + 3] = int(a * 255.0)
	img.blend_rect(Image.create_from_data(grey.get_width(), grey.get_height(), false, Image.FORMAT_RGBA8, d), Rect2i(0, 0, grey.get_width(), grey.get_height()), Vector2i.ZERO)
## a rectangle filled on the picture, wrapped round its edges (the picture repeats)
static func _wr(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	var W := img.get_width(); var H := img.get_height()
	for ox in [-W, 0, W]:
		for oy in [-H, 0, H]:
			var r := Rect2i(x + ox, y + oy, w, h).intersection(Rect2i(0, 0, W, H))
			if r.size.x > 0 and r.size.y > 0: img.fill_rect(r, c)
static func _done(img: Image) -> ImageTexture:
	img.convert(Image.FORMAT_RGB8); return RoomTex.tex(img)

# ---------------- the lawn ----------------
static func grass() -> ImageTexture: return RoomTex._keep("y_grass", func() -> ImageTexture: return _grass())
## the mown lawn, 9 m across (a real lawn's 55 cm): greens in patches as a lawn's are (lighter where it is dry, darker where it
## grows thick), thousands of blades as short strokes of lighter, darker and yellower greens, a little clover, a few daisies
static func _grass() -> ImageTexture:
	var n := 256; var img := Image.create(n, n, false, Image.FORMAT_RGBA8); img.fill(Color("4c7a31"))
	_mix(img, RoomTex.noise(n, n, 1.0, 51, 0.02, 3), Color("6f9a40"), 0.42, 0.78, 0.85)
	_mix(img, RoomTex.noise(n, n, 1.0, 52, 0.045, 3), Color("365f24"), 0.5, 0.82, 0.7)
	_mix(img, RoomTex.noise(n, n, 1.0, 53, 0.11, 2), Color("8aa452"), 0.6, 0.9, 0.35)
	var R := RandomNumberGenerator.new(); R.seed = 54
	var cols := [Color("7fae4b"), Color("5b8c36"), Color("335a21"), Color("94b25a"), Color("6a9b3f"), Color("2c4f1c")]
	for i in 2600:
		var x := R.randi() % n; var y := R.randi() % n; var l := R.randi_range(3, 8); var c: Color = cols[R.randi() % cols.size()]
		var lean := R.randi_range(-1, 1)
		_wr(img, x, y, 1, l / 2, c); _wr(img, x + lean, y + l / 2, 1, l - l / 2, c.darkened(0.12))
	for i in 34:   # clover: three round leaves together
		var x := R.randi() % n; var y := R.randi() % n; var c := Color("3f7a2e") if i % 2 else Color("4d8a35")
		for o in [Vector2i(0, 0), Vector2i(2, 1), Vector2i(0, 2)]: _wr(img, x + o.x, y + o.y, 2, 2, c)
	for i in 6:   # daisies: a pale ring, a yellow eye
		var x := R.randi() % (n - 6) + 3; var y := R.randi() % (n - 6) + 3
		RoomTex.disc(img, x, y, 2.6, 2.6, Color("d9d6c8")); RoomTex.disc(img, x, y, 1.1, 1.1, Color("d8a92a"))
	return _done(img)

# ---------------- soil, sand, bark ----------------
static func soil() -> ImageTexture: return RoomTex._keep("y_soil", func() -> ImageTexture: return _soil())
## the beds' soil, 6 m across: dark and crumbly, lighter where it has dried, pebbles, a few white grains of perlite
static func _soil() -> ImageTexture:
	var n := 256; var img := Image.create(n, n, false, Image.FORMAT_RGBA8); img.fill(Color("3f2c1f"))
	_mix(img, RoomTex.noise(n, n, 1.0, 61, 0.03, 3), Color("5e4430"), 0.45, 0.8, 0.8)
	_mix(img, RoomTex.noise(n, n, 1.0, 62, 0.16, 2), Color("261a12"), 0.55, 0.85, 0.75)
	var R := RandomNumberGenerator.new(); R.seed = 63
	for i in 900:   # crumbs
		var c := Color("4d3727") if i % 3 else Color("2a1d14")
		_wr(img, R.randi() % n, R.randi() % n, R.randi_range(1, 3), R.randi_range(1, 2), c)
	for i in 46:   # pebbles
		var x := R.randf_range(4, n - 4); var y := R.randf_range(4, n - 4); var r := R.randf_range(1.2, 3.4); var c := [Color("6e6253"), Color("857563"), Color("5a4c3e")][i % 3] as Color
		RoomTex.disc(img, x, y, r, r * R.randf_range(0.6, 1.0), c); RoomTex.disc(img, x - r * 0.3, y - r * 0.3, r * 0.4, r * 0.3, c.lightened(0.2))
	for i in 40: _wr(img, R.randi() % n, R.randi() % n, 1, 1, Color("c9c4b8"))
	return _done(img)

static func sand() -> ImageTexture: return RoomTex._keep("y_sand", func() -> ImageTexture: return _sand())
## the sandbox's sand, 5 m across: pale and fine, swept into soft ridges, darker grains in it
static func _sand() -> ImageTexture:
	var n := 256; var img := Image.create(n, n, false, Image.FORMAT_RGBA8); img.fill(Color("c8b07c"))
	_mix(img, RoomTex.noise(n, n, 2.5, 71, 0.03, 3, 30.0), Color("dcc58f"), 0.45, 0.8, 0.7)
	_mix(img, RoomTex.noise(n, n, 1.0, 72, 0.08, 2), Color("a89062"), 0.55, 0.85, 0.5)
	var R := RandomNumberGenerator.new(); R.seed = 73
	for i in 1800:
		var c := [Color("a08658"), Color("d8c79c"), Color("8b7650"), Color("e0d0a6")][i % 4] as Color
		_wr(img, R.randi() % n, R.randi() % n, 1, 1, c)
	return _done(img)

static func rut() -> ImageTexture: return RoomTex._keep("y_rut", func() -> ImageTexture: return _rut())
## the toy truck's ruts, a rut's width across (0.84 m) and 2 m along: dry packed earth, paler where the tyres have pressed it
## smooth, their tread's chevrons pressed into it every 25 cm (darker in the chevron, a lighter lip behind it), a few pebbles
## and crumbs
static func _rut() -> ImageTexture:
	var W := 64; var H := 128; var img := Image.create(W, H, false, Image.FORMAT_RGBA8); img.fill(Color("8c6f51"))
	_mix(img, RoomTex.noise(W, H, 1.0, 181, 0.06, 3), Color("a8896a"), 0.45, 0.8, 0.7)
	_mix(img, RoomTex.noise(W, H, 1.0, 182, 0.15, 2), Color("6c533b"), 0.55, 0.85, 0.55)
	for k in 8:
		var y0 := k * 16
		for x in range(12, W - 12):
			var y := y0 + int(absf(x - W * 0.5 + 0.5) * 0.4)
			_wr(img, x, y, 1, 3, Color("6e5440")); _wr(img, x, y + 3, 1, 1, Color("ae9070"))
	for x in [10, 11, W - 12, W - 11]: _wr(img, x, 0, 1, H, Color("7a5f45"))
	var R := RandomNumberGenerator.new(); R.seed = 183
	for i in 70: _wr(img, R.randi() % W, R.randi() % H, R.randi_range(1, 2), 1, [Color("5f4a36"), Color("c4a884"), Color("7e6750")][i % 3])
	return _done(img)

static func bark() -> ImageTexture: return RoomTex._keep("y_bark", func() -> ImageTexture: return _bark())
## bark (the trees over the walls, the stakes): long furrows up it, ridges lighter between them, grey about 0.75 (its colour
## is its mesh's)
static func _bark() -> ImageTexture:
	var n := 128; var img := Image.create(n, n, false, Image.FORMAT_RGBA8); img.fill(Color(0.72, 0.72, 0.72))
	_mix(img, RoomTex.noise(n, n, 0.18, 81, 0.05, 3, 8.0), Color(0.42, 0.42, 0.42), 0.45, 0.7, 0.9)
	_mix(img, RoomTex.noise(n, n, 0.3, 82, 0.09, 2), Color(0.9, 0.9, 0.9), 0.6, 0.85, 0.6)
	return _done(img)

# ---------------- stone, brick, clay ----------------
static func paver() -> ImageTexture: return RoomTex._keep("y_paver", func() -> ImageTexture: return _paver())
## the terrace's sandstone paving, 12 m across: two by two slabs of 6 m (a real one's 36 cm), each a shade of its own, mottled
## and weathered, their edges eased (lighter along the top and left, darker along the bottom and right), a speck of lichen
## here and there, the joints between them
static func _paver() -> ImageTexture:
	var n := 256; var t := 128; var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	var cols := [Color("b0a58f"), Color("bdb099"), Color("a39882"), Color("b7aa91")]
	for a in 2:
		for b in 2: img.fill_rect(Rect2i(a * t, b * t, t, t), cols[a * 2 + b])
	_mix(img, RoomTex.noise(n, n, 1.0, 91, 0.04, 3), Color("c9bda5"), 0.5, 0.85, 0.6)
	_mix(img, RoomTex.noise(n, n, 1.0, 92, 0.12, 3), Color("8a806d"), 0.55, 0.85, 0.45)
	var R := RandomNumberGenerator.new(); R.seed = 93
	for a in 2:
		for b in 2:
			var x0 := a * t; var y0 := b * t
			img.fill_rect(Rect2i(x0 + 3, y0 + 3, t - 6, 2), Color(cols[a * 2 + b]).lightened(0.12))
			img.fill_rect(Rect2i(x0 + 3, y0 + 3, 2, t - 6), Color(cols[a * 2 + b]).lightened(0.08))
			img.fill_rect(Rect2i(x0 + 3, y0 + t - 5, t - 6, 2), Color(cols[a * 2 + b]).darkened(0.16))
			img.fill_rect(Rect2i(x0 + t - 5, y0 + 3, 2, t - 6), Color(cols[a * 2 + b]).darkened(0.12))
	for i in 18:
		var x := R.randf_range(8, n - 8); var y := R.randf_range(8, n - 8); var r := R.randf_range(1.5, 4.0)
		RoomTex.disc(img, x, y, r, r * 0.8, Color("9a9e7c") if i % 2 else Color("b8b48e"))
	var g := Color("6f675a")
	for y in [0, 1, t - 1, t, t + 1, n - 1]: img.fill_rect(Rect2i(0, y, n, 1), g)
	for x in [0, 1, t - 1, t, t + 1, n - 1]: img.fill_rect(Rect2i(x, 0, 1, n), g)
	return _done(img)

static func bricks() -> ImageTexture: return RoomTex._keep("y_bricks", func() -> ImageTexture: return _bricks())
## the wall's bricks, 7.2 m by 2.4 m (two bricks across, two courses up: a real brick's 21.5 by 6.5 cm and its mortar), laid
## in a running bond: each brick a red or brown of its own, rough, its top a little lighter and its foot a little darker, the
## mortar a warm grey sunk between them
static func _bricks() -> ImageTexture:
	var W := 256; var H := 86; var bw := 128; var bh := 43; var img := Image.create(W, H, false, Image.FORMAT_RGBA8); img.fill(Color("a39885"))
	var cols := [Color("8a3a2b"), Color("97452f"), Color("7c3326"), Color("9f5038"), Color("833d2e"), Color("a1563f")]
	var R := RandomNumberGenerator.new(); R.seed = 101
	for row in 2:
		for k in 3:
			var x := k * bw - (bw / 2 if row % 2 else 0); var y := row * bh; var c: Color = cols[R.randi() % cols.size()]
			_wr(img, x + 2, y + 2, bw - 4, bh - 4, c)
			_wr(img, x + 2, y + 2, bw - 4, 2, c.lightened(0.1)); _wr(img, x + 2, y + bh - 4, bw - 4, 2, c.darkened(0.18))
	_mix(img, RoomTex.noise(W, H, 1.0, 102, 0.09, 3), Color("b46a4c"), 0.58, 0.88, 0.45)
	_mix(img, RoomTex.noise(W, H, 1.0, 103, 0.22, 2), Color("4e2219"), 0.6, 0.9, 0.5)
	for i in 160: _wr(img, R.randi() % W, R.randi() % H, R.randi_range(1, 2), 1, Color("5c2a20") if i % 2 else Color("b97a5e"))
	return _done(img)

static func terracotta() -> ImageTexture: return RoomTex._keep("y_terra", func() -> ImageTexture: return _terracotta())
## a clay pot's terracotta, 4 m across: orange-brown, a little uneven, a faint pale bloom where the water has dried out of it
static func _terracotta() -> ImageTexture:
	var n := 128; var img := Image.create(n, n, false, Image.FORMAT_RGBA8); img.fill(Color("a85a35"))
	_mix(img, RoomTex.noise(n, n, 1.0, 111, 0.05, 3), Color("bc6b40"), 0.45, 0.8, 0.7)
	_mix(img, RoomTex.noise(n, n, 1.0, 112, 0.025, 3, 12.0), Color("c08e70"), 0.7, 0.92, 0.32)
	_mix(img, RoomTex.noise(n, n, 1.0, 113, 0.2, 2), Color("7e3f24"), 0.6, 0.9, 0.4)
	return _done(img)

static func stone() -> ImageTexture: return RoomTex._keep("y_stone", func() -> ImageTexture: return _stone())
## the fountain's cast stone, 5 m across: a warm light grey, speckled dark and light, a little weathered
static func _stone() -> ImageTexture:
	var n := 128; var img := Image.create(n, n, false, Image.FORMAT_RGBA8); img.fill(Color("a29f97"))
	_mix(img, RoomTex.noise(n, n, 1.0, 121, 0.04, 3), Color("b4b0a6"), 0.45, 0.8, 0.7)
	_mix(img, RoomTex.noise(n, n, 1.0, 122, 0.03, 3, 10.0), Color("7d7f73"), 0.62, 0.86, 0.45)
	var R := RandomNumberGenerator.new(); R.seed = 123
	for i in 520: _wr(img, R.randi() % n, R.randi() % n, 1, 1, Color("6e6b64") if i % 2 else Color("c2beb3"))
	return _done(img)

static func felt() -> ImageTexture: return RoomTex._keep("y_felt", func() -> ImageTexture: return _felt())
## the shed's roofing felt, 4 m across: dark grey granules, the strips' overlaps as lighter lines across it
static func _felt() -> ImageTexture:
	var n := 128; var img := Image.create(n, n, false, Image.FORMAT_RGBA8); img.fill(Color("3d3f42"))
	_mix(img, RoomTex.noise(n, n, 1.0, 131, 0.08, 2), Color("55575a"), 0.5, 0.85, 0.6)
	var R := RandomNumberGenerator.new(); R.seed = 132
	for i in 1400: _wr(img, R.randi() % n, R.randi() % n, 1, 1, [Color("5e6063"), Color("2b2c2e"), Color("4a4b4e")][i % 3])
	for y in [0, 64]: img.fill_rect(Rect2i(0, y, n, 2), Color("4c4e52")); img.fill_rect(Rect2i(0, y + 2, n, 1), Color("2a2b2d"))
	return _done(img)

static func siding() -> ImageTexture: return RoomTex._keep("y_siding", func() -> ImageTexture: return _siding())
## the house's lap siding, 8 m by 5 m: two painted boards (2.5 m: a real one's 15 cm), each a little lighter up under the one
## over it and darker toward its foot, the shadow line under its lap, a faint grain through the paint; grey (its paint is
## its mesh's colour)
static func _siding() -> ImageTexture:
	var W := 128; var H := 128; var img := Image.create(W, H, false, Image.FORMAT_RGBA8); var bh := 64
	for b in 2:
		for y in bh:
			var v := lerpf(0.94, 0.8, float(y) / bh); img.fill_rect(Rect2i(0, b * bh + y, W, 1), Color(v, v, v))
		img.fill_rect(Rect2i(0, b * bh + bh - 3, W, 3), Color(0.5, 0.5, 0.5)); img.fill_rect(Rect2i(0, b * bh, W, 1), Color(0.98, 0.98, 0.98))
	_mix(img, RoomTex.noise(W, H, 6.0, 141, 0.05, 2), Color(0.7, 0.7, 0.7), 0.55, 0.85, 0.3)
	return _done(img)

# ---------------- water ----------------
static func ripples() -> ImageTexture: return RoomTex._keep("y_ripples", func() -> ImageTexture: return _ripples())
## the light on the pool's water, 3 m across: the bright net the ripples make of the sun (cells' edges), soft (its colour and
## how clear it is: its mesh's)
static func _ripples() -> ImageTexture:
	var n := 128; var nz := FastNoiseLite.new(); nz.noise_type = FastNoiseLite.TYPE_CELLULAR; nz.seed = 151; nz.frequency = 0.045
	nz.cellular_return_type = FastNoiseLite.RETURN_DISTANCE2_SUB; nz.domain_warp_enabled = true; nz.domain_warp_amplitude = 6.0
	var g := nz.get_seamless_image(n, n, false, false, 0.1, true); g.convert(Image.FORMAT_RGBA8)
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8); img.fill(Color(0.72, 0.76, 0.78))
	_mix(img, g, Color(0.98, 0.98, 0.96), 0.55, 0.95, 0.9)
	return _done(img)

static func falls() -> ImageTexture: return RoomTex._keep("y_falls", func() -> ImageTexture: return _falls())
## the water falling from the fountain's bowls: long streaks down it, lighter and darker (it runs: YardArt.flow)
static func _falls() -> ImageTexture:
	var n := 64; var img := Image.create(n, n * 2, false, Image.FORMAT_RGBA8); img.fill(Color(0.74, 0.8, 0.84))
	_mix(img, RoomTex.noise(n, n * 2, 0.08, 161, 0.08, 2), Color(0.97, 0.98, 0.98), 0.5, 0.85, 0.85)
	_mix(img, RoomTex.noise(n, n * 2, 0.1, 162, 0.12, 2), Color(0.55, 0.66, 0.72), 0.6, 0.9, 0.6)
	return _done(img)

# ---------------- leaves ----------------
static func foliage() -> ImageTexture: return RoomTex._keep("y_foliage", func() -> ImageTexture: return _foliage())
## leaves close together, 3 m across (the bushes', the hedge's and the trees' past the walls): hundreds of small leaves at every
## angle over each other, each lighter toward its middle and along its midrib, the dark between them where they part; grey
## (their green is their mesh's)
static func _foliage() -> ImageTexture:
	var n := 128; var img := Image.create(n, n, false, Image.FORMAT_RGBA8); img.fill(Color(0.32, 0.32, 0.32))
	var R := RandomNumberGenerator.new(); R.seed = 171
	for i in 300:
		var cx := R.randf() * n; var cy := R.randf() * n; var a := R.randf_range(3.5, 6.5); var b := a * R.randf_range(0.42, 0.6)
		var t := R.randf() * TAU; var ct := cos(t); var st := sin(t); var v := R.randf_range(0.6, 1.0)
		for y in range(int(cy - a) - 1, int(cy + a) + 2):
			for x in range(int(cx - a) - 1, int(cx + a) + 2):
				var dx := x - cx; var dy := y - cy; var u := (dx * ct + dy * st) / a; var w := (-dx * st + dy * ct) / b
				var q := u * u + w * w
				if q > 1.0: continue
				var s := v * (1.0 - 0.32 * q) + (0.08 if absf(w) < 0.12 else 0.0)   # (lighter toward its middle; its midrib)
				img.set_pixel(posmod(x, n), posmod(y, n), Color(s, s, s))
	return _done(img)
