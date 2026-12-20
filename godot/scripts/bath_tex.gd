class_name BathTex
extends RefCounted
## The pictures stage 5-3's bathroom is painted with (1.89.0, BathArt), made when first wanted and kept, as the room's, the
## kitchen's and the yard's are (RoomTex, KitchenTex, YardTex): the porcelain floor tiles, the glazed wall tiles, the glass
## mosaic, the towels' terry, bamboo, wicker, the bath's milky water and the suds on it, the steam over it, the shower's glass
## screen, the frosted window and the mirror. Drawn with the engine's own image calls and a few small loops (a few hundredths of
## a second each). By the glare rule (stage 5 is not to dazzle: aim.tscn) none of the opaque ones is near white.

static func _done(img: Image) -> ImageTexture:
	img.convert(Image.FORMAT_RGB8); return RoomTex.tex(img)
## a picture that keeps its alpha (the see-through ones)
static func _done_a(img: Image) -> ImageTexture: return RoomTex.tex(img)
## a value 0..1 from two numbers, the same each time
static func _h(a: float, b := 0.0) -> float: return fposmod(sin(a * 12.9898 + b * 78.233) * 43758.5453, 1.0)

# ---------------- the floor ----------------
static func floor_tile() -> ImageTexture: return RoomTex._keep("b_floor", func() -> ImageTexture: return _floor_tile())
## the floor's porcelain tiles, four by four of them (each 5 m, a real tile's 30 cm: the picture 20 m across): a warm grey stone
## look, each tile a shade of its own, clouded and flecked as a limestone is, its edges eased (a lighter line along its top
## and left, a darker along its bottom and right), the pale grout between them
static func _floor_tile() -> ImageTexture:
	var n := 256; var t := 64; var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	var R := RandomNumberGenerator.new(); R.seed = 191
	var base := Color("a7a296")
	for a in 4:
		for b in 4: img.fill_rect(Rect2i(a * t, b * t, t, t), base.lerp(Color("948f84") if R.randf() < 0.5 else Color("b5b0a4"), R.randf_range(0.0, 0.5)))
	KitchenTex._over(img, RoomTex.noise(n, n, 1.0, 192, 0.028, 4), 34)
	KitchenTex._over(img, RoomTex.noise(n, n, 1.0, 193, 0.16, 2), 18)
	YardTex._mix(img, RoomTex.noise(n, n, 3.0, 194, 0.05, 3, 20.0), Color("c4beb1"), 0.6, 0.85, 0.35)   # (its veins, faint)
	for i in 900:   # (its grains)
		var x := R.randi() % n; var y := R.randi() % n; var c := img.get_pixel(x, y)
		img.set_pixel(x, y, c.darkened(R.randf_range(0.08, 0.22)) if i % 3 != 0 else c.lightened(0.08))
	for a in 4:
		for b in 4:
			var x0 := a * t; var y0 := b * t
			img.blend_rect(KitchenTex._solid(t - 6, 2, Color(1, 1, 1, 0.22)), Rect2i(0, 0, t - 6, 2), Vector2i(x0 + 3, y0 + 2))
			img.blend_rect(KitchenTex._solid(2, t - 6, Color(1, 1, 1, 0.16)), Rect2i(0, 0, 2, t - 6), Vector2i(x0 + 2, y0 + 3))
			img.blend_rect(KitchenTex._solid(t - 6, 2, Color(0, 0, 0, 0.14)), Rect2i(0, 0, t - 6, 2), Vector2i(x0 + 3, y0 + t - 4))
			img.blend_rect(KitchenTex._solid(2, t - 6, Color(0, 0, 0, 0.12)), Rect2i(0, 0, 2, t - 6), Vector2i(x0 + t - 4, y0 + 3))
	var g := Color("bab6ad")
	for k in 4:
		img.fill_rect(Rect2i(0, k * t, n, 1), g); img.fill_rect(Rect2i(0, k * t + t - 1, n, 1), g)
		img.fill_rect(Rect2i(k * t, 0, 1, n), g); img.fill_rect(Rect2i(k * t + t - 1, 0, 1, n), g)
	return _done(img)

# ---------------- the walls ----------------
static func wall_tile() -> ImageTexture: return RoomTex._keep("b_wall", func() -> ImageTexture: return _wall_tile())
## the walls' glazed tiles, four by four of them (each 2.5 m, a real one's 15 cm square: the picture 10 m across): a soft sea
## green, glazed by hand (each tile a little lighter or deeper, bluer or greener than the next, its glaze pooled darker toward
## one corner and clouded), a gloss along its top and left, a shadow under its bottom edge, the pale grey grout
static func _wall_tile() -> ImageTexture:
	var n := 256; var t := 64; var img := Image.create(n, n, false, Image.FORMAT_RGBA8); img.fill(Color("b9bab3"))
	var R := RandomNumberGenerator.new(); R.seed = 195
	var A := Color("96c1bb"); var B := Color("7fb0b0"); var C := Color("a9cbc1")   # (the glare rule: none of them lighter than 0.75)
	var cloud := RoomTex.noise(n, n, 1.0, 196, 0.09, 3)
	for a in 4:
		for b in 4:
			var x0 := a * t; var y0 := b * t
			var c := A.lerp(B if R.randf() < 0.5 else C, R.randf_range(0.0, 0.7))
			img.fill_rect(Rect2i(x0 + 2, y0 + 2, t - 4, t - 4), c)
			# (the glaze pooled toward a corner: a soft darker ramp across it)
			var dx := R.randf_range(-1.0, 1.0); var dy := R.randf_range(-1.0, 1.0)
			for y in range(2, t - 2, 2):
				for x in range(2, t - 2, 2):
					var f := clampf(0.5 + 0.5 * ((x - t / 2.0) * dx + (y - t / 2.0) * dy) / (t * 0.6), 0.0, 1.0) * 0.1
					var q := cloud.get_pixel(x0 + x, y0 + y).r
					var cc := c.darkened(f).lerp(c.lightened(0.06), clampf((q - 0.5) * 1.6, 0.0, 1.0))
					img.fill_rect(Rect2i(x0 + x, y0 + y, 2, 2), cc)
			img.blend_rect(KitchenTex._solid(t - 8, 3, Color(1, 1, 1, 0.3)), Rect2i(0, 0, t - 8, 3), Vector2i(x0 + 4, y0 + 3))
			img.blend_rect(KitchenTex._solid(3, t - 8, Color(1, 1, 1, 0.18)), Rect2i(0, 0, 3, t - 8), Vector2i(x0 + 3, y0 + 4))
			img.blend_rect(KitchenTex._solid(t - 6, 3, Color(0.1, 0.2, 0.2, 0.16)), Rect2i(0, 0, t - 6, 3), Vector2i(x0 + 3, y0 + t - 5))
			img.blend_rect(KitchenTex._solid(3, t - 6, Color(0.1, 0.2, 0.2, 0.1)), Rect2i(0, 0, 3, t - 6), Vector2i(x0 + t - 5, y0 + 3))
			for i in 3:   # (a pinhole or two in the glaze)
				img.set_pixel(x0 + R.randi_range(6, t - 7), y0 + R.randi_range(6, t - 7), c.darkened(0.22))
	return _done(img)

static func mosaic() -> ImageTexture: return RoomTex._keep("b_mosaic", func() -> ImageTexture: return _mosaic())
## glass mosaic, eight by eight (each 0.6 m, a real one's 3.6 cm: the picture 4.8 m across): deep teal to pale aqua glass, mixed
## as a mosaic's sheets are, each square lit along its top left and darker at its foot, a glint in its corner; the grout grey
static func _mosaic() -> ImageTexture:
	var n := 256; var t := 32; var img := Image.create(n, n, false, Image.FORMAT_RGBA8); img.fill(Color("a9aaa4"))
	var R := RandomNumberGenerator.new(); R.seed = 197
	var cols := [Color("2b7884"), Color("3a919a"), Color("55a8ab"), Color("1f6474"), Color("72b8ba"), Color("4687a0"), Color("86c2c0"), Color("32808a"), Color("5f9fb4")]
	for a in 8:
		for b in 8:
			var x0 := a * t; var y0 := b * t; var c: Color = cols[R.randi() % cols.size()]
			img.fill_rect(Rect2i(x0 + 2, y0 + 2, t - 4, t - 4), c)
			for k in 6:   # (lighter toward its top left)
				img.blend_rect(KitchenTex._solid(t - 4 - k * 4, t - 4 - k * 4, Color(1, 1, 1, 0.035)), Rect2i(0, 0, t - 4 - k * 4, t - 4 - k * 4), Vector2i(x0 + 2, y0 + 2))
			img.blend_rect(KitchenTex._solid(t - 4, 3, Color(0, 0.05, 0.08, 0.2)), Rect2i(0, 0, t - 4, 3), Vector2i(x0 + 2, y0 + t - 5))
			img.blend_rect(KitchenTex._solid(4, 2, Color(1, 1, 1, 0.45)), Rect2i(0, 0, 4, 2), Vector2i(x0 + 5, y0 + 5))
	KitchenTex._over(img, RoomTex.noise(n, n, 1.0, 198, 0.2, 2), 10)
	return _done(img)

# ---------------- cloth, bamboo, wicker ----------------
static func terry() -> ImageTexture: return RoomTex._keep("b_terry", func() -> ImageTexture: return _terry())
## terry towelling, 1.2 m across (grey: the towel's colour is its mesh's): its loops close together, each a little lighter on
## top, the dark between them, the pile lying a little one way and the other in patches
static func _terry() -> ImageTexture:
	var nz := FastNoiseLite.new(); nz.noise_type = FastNoiseLite.TYPE_CELLULAR; nz.seed = 199; nz.frequency = 0.16
	nz.cellular_return_type = FastNoiseLite.RETURN_DISTANCE; nz.fractal_type = FastNoiseLite.FRACTAL_NONE
	var img := nz.get_seamless_image(128, 128, false, false, 0.1, true); img.convert(Image.FORMAT_RGBA8)
	var d := img.get_data()
	for i in range(0, d.size(), 4): var v := 255 - int(d[i] * 0.55); d[i] = v; d[i + 1] = v; d[i + 2] = v   # (each loop's middle light, its edge dark)
	img = Image.create_from_data(128, 128, false, Image.FORMAT_RGBA8, d)
	RoomTex.lift(img, 0.35)
	KitchenTex._over(img, RoomTex.noise(128, 128, 1.0, 200, 0.05, 2), 30)
	return _done(img)

static func bamboo() -> ImageTexture: return RoomTex._keep("b_bamboo", func() -> ImageTexture: return _bamboo())
## bamboo, its grain along u (the picture 6 m along it, 1.5 m across): fine fibres along it, lighter and darker, a node each 3 m
## (a darker ring with a lighter ridge in it), grey: its straw colour is its mesh's
static func _bamboo() -> ImageTexture:
	var W := 256; var H := 64; var img := Image.create(W, H, false, Image.FORMAT_RGBA8); img.fill(Color(0.86, 0.86, 0.86))
	KitchenTex._over(img, RoomTex.noise(W, H, 12.0, 201, 0.06, 3), 60)
	var R := RandomNumberGenerator.new(); R.seed = 202
	for i in 70:   # (fibres)
		var y := R.randi() % H; var c := Color(0.7, 0.7, 0.7, 0.35) if i % 2 == 1 else Color(1, 1, 1, 0.3)
		img.blend_rect(KitchenTex._solid(W, 1, c), Rect2i(0, 0, W, 1), Vector2i(0, y))
	for k in 2:   # (its nodes)
		var x := 40 + k * 128
		img.blend_rect(KitchenTex._solid(7, H, Color(0.35, 0.3, 0.2, 0.5)), Rect2i(0, 0, 7, H), Vector2i(x - 3, 0))
		img.blend_rect(KitchenTex._solid(2, H, Color(1, 1, 1, 0.45)), Rect2i(0, 0, 2, H), Vector2i(x, 0))
	return _done(img)

static func wicker() -> ImageTexture: return RoomTex._keep("b_wicker", func() -> ImageTexture: return _wicker())
## woven wicker, 2 m across: its weavers in a basket weave over and under its stakes (each strand rounded: light along its
## middle, dark at its edges, darker where it goes under), grey: its straw colour is its mesh's
static func _wicker() -> ImageTexture:
	var n := 128; var s := 16; var img := Image.create(n, n, false, Image.FORMAT_RGBA8); img.fill(Color(0.3, 0.3, 0.3))
	for a in n / s:
		for b in n / s:
			var across := (a + b) % 2 == 0
			for k in 4:   # (four strands a block)
				for q in 4:
					var v: float = [0.62, 0.9, 0.95, 0.7][q]
					var r := Rect2i(a * s + k * 4 + q, b * s, 1, s) if not across else Rect2i(a * s, b * s + k * 4 + q, s, 1)
					img.fill_rect(r, Color(v, v, v))
	KitchenTex._over(img, RoomTex.noise(n, n, 1.0, 203, 0.12, 2), 30)
	return _done(img)

# ---------------- water ----------------
static func bathwater() -> ImageTexture: return RoomTex._keep("b_water", func() -> ImageTexture: return _bathwater())
## the bath's water, 5 m across: bubble bath's milky turquoise, clouded, the net of light the ripples make lighter on it
## (how clear it is: its mesh's, a little; it runs: BathArt.flow)
static func _bathwater() -> ImageTexture:
	var n := 128; var nz := FastNoiseLite.new(); nz.noise_type = FastNoiseLite.TYPE_CELLULAR; nz.seed = 204; nz.frequency = 0.05
	nz.cellular_return_type = FastNoiseLite.RETURN_DISTANCE2_SUB; nz.domain_warp_enabled = true; nz.domain_warp_amplitude = 8.0
	var g := nz.get_seamless_image(n, n, false, false, 0.1, true); g.convert(Image.FORMAT_RGBA8)
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8); img.fill(Color("6fb1b4"))
	YardTex._mix(img, RoomTex.noise(n, n, 1.0, 205, 0.03, 3), Color("9ccdcb"), 0.45, 0.8, 0.6)   # (milky clouds)
	YardTex._mix(img, g, Color("c4e1dd"), 0.6, 0.95, 0.7)
	return _done(img)

static func suds() -> ImageTexture: return RoomTex._keep("b_suds", func() -> ImageTexture: return _suds())
## the suds on the bath, 6 m across: drifts of bubbles (where a soft noise says, nothing between them), each bubble a pale
## film with a brighter rim and a glint, smaller ones packed between the big ones. See-through: its alpha
static func _suds() -> ImageTexture:
	var n := 256; var nz := FastNoiseLite.new(); nz.noise_type = FastNoiseLite.TYPE_CELLULAR; nz.seed = 206; nz.frequency = 0.07
	nz.cellular_return_type = FastNoiseLite.RETURN_DISTANCE; nz.fractal_type = FastNoiseLite.FRACTAL_FBM; nz.fractal_octaves = 2
	var cell := nz.get_seamless_image(n, n, false, false, 0.1, true); cell.convert(Image.FORMAT_L8)
	var drift := RoomTex.noise(n, n, 1.0, 207, 0.012, 3); drift.convert(Image.FORMAT_L8)
	var cd := cell.get_data(); var dd := drift.get_data(); var out := PackedByteArray(); out.resize(n * n * 4)
	for i in n * n:
		var m := clampf((dd[i] / 255.0 - 0.42) / 0.16, 0.0, 1.0)   # (where the drifts are)
		var e := cd[i] / 255.0   # (0 at a bubble's middle, 1 at its rim)
		var rim := smoothstep(0.55, 0.9, e); var v := lerpf(0.7, 0.86, rim)
		var a := m * lerpf(0.5, 0.92, rim)
		out[i * 4] = int(v * 255.0); out[i * 4 + 1] = int(v * 1.01 * 255.0); out[i * 4 + 2] = int(v * 1.03 * 255.0); out[i * 4 + 3] = int(a * 255.0)
	var img := Image.create_from_data(n, n, false, Image.FORMAT_RGBA8, out)
	var R := RandomNumberGenerator.new(); R.seed = 208
	for i in 260:   # (glints)
		var x := R.randi() % n; var y := R.randi() % n
		if dd[y * n + x] > 120: img.set_pixel(x, y, Color(0.9, 0.92, 0.93, 0.95))
	return _done_a(img)

static func steam() -> ImageTexture: return RoomTex._keep("b_steam", func() -> ImageTexture: return _steam())
## steam rising, the picture once across its sheet (64 by 128, up it toward v 0): soft wisps, taller than wide, fading out at
## the sheet's sides; seamless up it, so it can rise (BathArt.flow), its foot and its top faded by its corners' alpha
## (BathArt._steam_at). See-through: its alpha
static func _steam() -> ImageTexture:
	var W := 64; var H := 128; var g := RoomTex.noise(W, H, 0.35, 209, 0.05, 3, 6.0); g.convert(Image.FORMAT_L8)
	var gd := g.get_data(); var out := PackedByteArray(); out.resize(W * H * 4)
	for y in H:
		for x in W:
			var u := (x + 0.5) / W
			var edge := smoothstep(0.0, 0.3, u) * (1.0 - smoothstep(0.7, 1.0, u))
			var a := clampf((gd[y * W + x] / 255.0 - 0.38) / 0.4, 0.0, 1.0) * edge
			var i := (y * W + x) * 4; out[i] = 214; out[i + 1] = 220; out[i + 2] = 222; out[i + 3] = int(a * 0.55 * 255.0)
	return _done_a(Image.create_from_data(W, H, false, Image.FORMAT_RGBA8, out))

# ---------------- glass ----------------
static func screen() -> ImageTexture: return RoomTex._keep("b_screen", func() -> ImageTexture: return _screen())
## the shower's glass screen, the picture once over it (u along it, v down it): clear glass a little aqua, a frosted band across
## its middle (its edges soft), drops of water and their runs down its lower half, its edges greener as glass's are seen
## edge on. See-through: its alpha
static func _screen() -> ImageTexture:
	var W := 128; var H := 256; var img := Image.create(W, H, false, Image.FORMAT_RGBA8)
	var fr := RoomTex.noise(W, H, 1.0, 210, 0.08, 2); fr.convert(Image.FORMAT_L8); var fd := fr.get_data()
	for y in H:
		var v := (y + 0.5) / H
		var band := smoothstep(0.3, 0.34, v) * (1.0 - smoothstep(0.58, 0.62, v))
		for x in W:
			var q := fd[y * W + x] / 255.0
			var a := lerpf(0.1, 0.5 + 0.08 * q, band); var c := Color(0.78, 0.88, 0.87).lerp(Color(0.84, 0.88, 0.88), band)
			img.set_pixel(x, y, Color(c.r, c.g, c.b, a))
	var R := RandomNumberGenerator.new(); R.seed = 211
	for i in 140:   # (drops and their runs)
		var x := R.randi() % W; var y := R.randi_range(H / 2, H - 4); var l := R.randi_range(0, 14)
		for k in l: img.set_pixel(x, mini(y + k, H - 1), Color(0.7, 0.82, 0.82, 0.22))
		img.set_pixel(x, y, Color(0.86, 0.92, 0.92, 0.55)); img.set_pixel(mini(x + 1, W - 1), y, Color(0.6, 0.72, 0.72, 0.45))
	for k in 3:   # (its edges)
		var a := 0.55 - 0.15 * k
		img.fill_rect(Rect2i(k, 0, 1, H), Color(0.45, 0.62, 0.58, a)); img.fill_rect(Rect2i(W - 1 - k, 0, 1, H), Color(0.45, 0.62, 0.58, a))
		img.fill_rect(Rect2i(0, k, W, 1), Color(0.45, 0.62, 0.58, a)); img.fill_rect(Rect2i(0, H - 1 - k, W, 1), Color(0.45, 0.62, 0.58, a))
	return _done_a(img)

static func frost() -> ImageTexture: return RoomTex._keep("b_frost", func() -> ImageTexture: return _frost())
## the frosted window over the bath, the picture once over its glass: reeded glass (its flutes upright) with the day behind
## it blurred out of shape: a bright sky, the green of a tree in its lower right, the light warmer where the sun is (unlit:
## it is light coming in, not lit; under 0.86 by the glare rule)
static func _frost() -> ImageTexture:
	var n := 128; var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	for y in n:
		var v := (y + 0.5) / n; var c := Color(0.86, 0.88, 0.88).lerp(Color(0.78, 0.82, 0.8), v)
		img.fill_rect(Rect2i(0, y, n, 1), c)
	RoomTex.disc(img, 92.0, 96.0, 40.0, 34.0, Color(0.58, 0.66, 0.54)); RoomTex.disc(img, 60.0, 112.0, 30.0, 22.0, Color(0.62, 0.7, 0.58))
	RoomTex.disc(img, 30.0, 28.0, 22.0, 20.0, Color(0.9, 0.88, 0.8))
	img.resize(16, 16, Image.INTERPOLATE_BILINEAR); img.resize(n, n, Image.INTERPOLATE_CUBIC)   # (blurred)
	for x in n:   # (its reeds: each a little lighter at its middle, darker at its edges)
		var f := 0.5 + 0.5 * cos(TAU * (x % 8) / 8.0); var a := 0.06 + 0.04 * f
		img.blend_rect(KitchenTex._solid(1, n, Color(1, 1, 1, a) if f > 0.5 else Color(0.2, 0.25, 0.25, a)), Rect2i(0, 0, 1, n), Vector2i(x, 0))
	KitchenTex._over(img, RoomTex.noise(n, n, 1.0, 212, 0.2, 2), 8)
	return _done(img)

static func mirror() -> ImageTexture: return RoomTex._keep("b_mirror", func() -> ImageTexture: return _mirror())
## the mirror's picture, once over its glass (unlit: what it shows is the room's light): the bathroom behind you softly, as a
## mirror shows it out of focus (no mirror is drawn twice: Godot's reflections are not for the web's renderer): the ceiling and
## its round light, the walls' paint, the door, the band of mosaic and the sea green tiles under it, a sheen across it, its
## edges a little darker
static func _mirror() -> ImageTexture:
	var n := 256; var img := Image.create(n, n, false, Image.FORMAT_RGBA8); img.fill(Color(0.72, 0.7, 0.66))
	img.fill_rect(Rect2i(0, 0, n, 34), Color(0.74, 0.73, 0.7))   # (the ceiling)
	img.fill_rect(Rect2i(0, 34, n, 4), Color(0.8, 0.79, 0.75))   # (its cornice)
	RoomTex.disc(img, 128.0, 14.0, 26.0, 8.0, Color(0.86, 0.85, 0.8))   # (its light)
	img.fill_rect(Rect2i(92, 62, 72, 150), Color(0.66, 0.64, 0.6)); img.fill_rect(Rect2i(98, 68, 60, 150), Color(0.8, 0.78, 0.74))   # (the door, its casing)
	img.fill_rect(Rect2i(104, 76, 22, 52), Color(0.76, 0.74, 0.7)); img.fill_rect(Rect2i(132, 76, 22, 52), Color(0.76, 0.74, 0.7))   # (its panels)
	img.fill_rect(Rect2i(0, 152, 92, 6), Color(0.3, 0.55, 0.58)); img.fill_rect(Rect2i(164, 152, 92, 6), Color(0.3, 0.55, 0.58))   # (the mosaic band)
	img.fill_rect(Rect2i(0, 158, 92, 98), Color(0.5, 0.68, 0.65)); img.fill_rect(Rect2i(164, 158, 92, 98), Color(0.5, 0.68, 0.65))   # (the tiles)
	img.fill_rect(Rect2i(196, 120, 40, 40), Color(0.78, 0.66, 0.6))   # (a towel on the washing machine's shelf)
	img.fill_rect(Rect2i(190, 196, 60, 60), Color(0.75, 0.74, 0.72))   # (the washing machine)
	img.resize(32, 32, Image.INTERPOLATE_BILINEAR); img.resize(n, n, Image.INTERPOLATE_CUBIC)
	for k in 40:   # (a sheen across it, corner to corner)
		var a := 0.05 * (1.0 - absf(k - 20.0) / 20.0)
		for y in n:
			var x := y + k * 3 - 40
			if x >= 0 and x < n: img.set_pixel(x, y, img.get_pixel(x, y).lerp(Color(0.86, 0.86, 0.84), a))
	for k in 10:   # (darker toward its edges)
		var a := 0.06 * (1.0 - k / 10.0)
		img.blend_rect(KitchenTex._solid(n, 2, Color(0, 0, 0, a)), Rect2i(0, 0, n, 2), Vector2i(0, k * 2)); img.blend_rect(KitchenTex._solid(n, 2, Color(0, 0, 0, a)), Rect2i(0, 0, n, 2), Vector2i(0, n - 2 - k * 2))
		img.blend_rect(KitchenTex._solid(2, n, Color(0, 0, 0, a)), Rect2i(0, 0, 2, n), Vector2i(k * 2, 0)); img.blend_rect(KitchenTex._solid(2, n, Color(0, 0, 0, a)), Rect2i(0, 0, 2, n), Vector2i(n - 2 - k * 2, 0))
	return _done(img)
