class_name LivingTex
extends RefCounted
## The pictures stage 5-4's living room is painted with (1.90.0, LivingArt; the owner's guide §5.4), made when first wanted and
## kept, as the room's, the kitchen's, the yard's and the bathroom's are (RoomTex, KitchenTex, YardTex, BathTex): the
## herringbone parquet, the plaster's faint gold damask, the round wool rug, walnut's grain, crushed velvet's nap, the books'
## spines, the grandfather clock's dial, the sheet music on the piano (the waltz's own first eight bars, readable) and a record's
## grooves. Drawn with the engine's own image calls (rows filled, rectangles blended, noise stretched): no picture files.
## By the glare rule (stage 5 is not to dazzle: aim.tscn) the light ones are kept off white; the walls' cream and the keys'
## ivory are their meshes' colours, capped there (LivingArt.WHITE_CAP).

static func _done(img: Image) -> ImageTexture:
	img.convert(Image.FORMAT_RGB8); return RoomTex.tex(img)
static func _h(a: float, b := 0.0) -> float: return fposmod(sin(a * 12.9898 + b * 78.233) * 43758.5453, 1.0)
## a rectangle filled (or a picture's part blended, 'src' and its corner 'so') on the picture, wrapped round both its edges
## (the picture repeats)
static func _wfill(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	var W := img.get_width(); var H := img.get_height()
	for ox in [-W, 0, W]:
		for oy in [-H, 0, H]:
			var r := Rect2i(x + ox, y + oy, w, h).intersection(Rect2i(0, 0, W, H))
			if r.size.x > 0 and r.size.y > 0: img.fill_rect(r, c)
static func _wblend(img: Image, src: Image, so: Vector2i, x: int, y: int, w: int, h: int) -> void:
	var W := img.get_width(); var H := img.get_height()
	for ox in [-W, 0, W]:
		for oy in [-H, 0, H]:
			var r := Rect2i(x + ox, y + oy, w, h).intersection(Rect2i(0, 0, W, H))
			if r.size.x > 0 and r.size.y > 0: img.blend_rect(src, Rect2i(so + r.position - Vector2i(x + ox, y + oy), r.size), r.position)
## a grey picture with this opacity everywhere (0..255): laid over colours, its light and dark carried into them
static func _alpha(grey: Image, a: int) -> Image:
	grey.convert(Image.FORMAT_RGBA8); var d := grey.get_data()
	for i in range(3, d.size(), 4): d[i] = a
	return Image.create_from_data(grey.get_width(), grey.get_height(), false, Image.FORMAT_RGBA8, d)
## a stroke from a to b, w px wide (small squares along it: any angle)
static func _stroke(img: Image, a: Vector2, b: Vector2, w: float, c: Color) -> void:
	var n := maxi(int(a.distance_to(b) / maxf(w * 0.35, 0.5)), 1)
	for i in n + 1:
		var p := a.lerp(b, float(i) / n); RoomTex.rect(img, p.x - w * 0.5, p.y - w * 0.5, w, w, c)
## a ring between radii r0 and r1 about (cx, cy) (whole: four quarters)
static func _ring(img: Image, cx: float, cy: float, r0: float, r1: float, c: Color) -> void:
	for sx in [-1, 1]:
		for sy in [-1, 1]: RoomTex.ring_q(img, cx, cy, r0, r1, sx, sy, c)

# ---------------- the parquet ----------------
static func parquet() -> ImageTexture: return RoomTex._keep("l_parquet", func() -> ImageTexture: return _parquet())
## the floor's oak parquet in herringbone (each plank 0.8 m by 4.8 m, a real one's 7 by 42 cm... at the toy's size): its
## repeat 12 planks' widths square (9.6 m), twelve planks laid along it and twelve across, each its own shade of oak (its hue a
## few degrees warmer or yellower, its value up to 6% lighter or darker), its grain along it, its ends a shade darker, a dark
## joint round each. The floor turns it 45 degrees (LivingArt._lfloor), as a herringbone floor is laid
const PQ := 40                      # (pixels a plank's width)
const PQ_L := 6                     # (a plank's length in widths)
static func _parquet() -> ImageTexture:
	var n := 2 * PQ_L * PQ; var img := Image.create(n, n, false, Image.FORMAT_RGBA8); img.fill(Color("3a2414"))
	var grain := _alpha(RoomTex.noise(n, n, 9.0, 4101, 0.06, 4, 18.0), 46)
	var fine := _alpha(RoomTex.noise(n, n, 22.0, 4102, 0.22, 2), 28)
	var grain_v := grain.duplicate(); grain_v.rotate_90(CLOCKWISE); var fine_v := fine.duplicate(); fine_v.rotate_90(CLOCKWISE)
	var oak := Color("a56b3c"); var R := RandomNumberGenerator.new(); R.seed = 4100
	for k in 2 * PQ_L:
		for along in [true, false]:   # (H_k: along x on row k from k; V_k: across, in column k from k + 1)
			var c := Color.from_hsv(fposmod(oak.h + R.randf_range(-3.0, 3.0) / 360.0, 1.0), clampf(oak.s * R.randf_range(0.9, 1.08), 0.0, 1.0), clampf(oak.v * R.randf_range(0.94, 1.06), 0.0, 1.0))
			var x: int; var y: int; var w: int; var h: int
			if along: x = k * PQ + 1; y = k * PQ + 1; w = PQ_L * PQ - 2; h = PQ - 2
			else: x = k * PQ + 1; y = (k + 1) * PQ + 1; w = PQ - 2; h = PQ_L * PQ - 2
			_wfill(img, x, y, w, h, c)
			var so := Vector2i(R.randi_range(0, n - w - 1), R.randi_range(0, n - h - 1))
			_wblend(img, grain if along else grain_v, so, x, y, w, h); _wblend(img, fine if along else fine_v, so, x, y, w, h)
			var shade := Image.create(maxi(w if not along else 6, 1), maxi(h if along else 6, 1), false, Image.FORMAT_RGBA8); shade.fill(Color(0.2, 0.1, 0.04, 0.16))
			if along: _wblend(img, shade, Vector2i.ZERO, x, y, 6, h); _wblend(img, shade, Vector2i.ZERO, x + w - 6, y, 6, h)
			else: _wblend(img, shade, Vector2i.ZERO, x, y, w, 6); _wblend(img, shade, Vector2i.ZERO, x, y + h - 6, w, 6)
			var lit := Image.create(maxi(w if along else 2, 1), maxi(h if not along else 2, 1), false, Image.FORMAT_RGBA8); lit.fill(Color(1, 0.95, 0.85, 0.12))
			_wblend(img, lit, Vector2i.ZERO, x, y, w if along else 2, 2 if along else h)   # (its eased edge catching the light)
			if R.randf() < 0.3:   # (a pin knot here and there)
				var kx := x + R.randi_range(8, maxi(w - 8, 9)); var ky := y + R.randi_range(6, maxi(h - 6, 7))
				RoomTex.disc(img, fposmod(kx, n), fposmod(ky, n), 3.5 if along else 2.5, 2.5 if along else 3.5, c.darkened(0.35))
	return _done(img)

# ---------------- the walls' plaster ----------------
static func damask() -> ImageTexture: return RoomTex._keep("l_damask", func() -> ImageTexture: return _damask())
## the plaster over the dado: a faint damask in gold over it (4% in light: seen near to, gone a way off), its repeat 8 m (a real
## paper's 53 cm), a medallion and its leaves in a half-drop, the plaster's own trowelled clouding under it. Near white: the wall's
## cream is its mesh's colour (capped)
static func _damask() -> ImageTexture:
	var n := 256; var img := Image.create(n, n, false, Image.FORMAT_RGBA8); img.fill(Color(1, 1, 1))
	img.blend_rect(_alpha(RoomTex.noise(n, n, 1.4, 4111, 0.03, 4), 30), Rect2i(0, 0, n, n), Vector2i.ZERO)
	var g := Color(0.955, 0.925, 0.84); var g2 := Color(0.975, 0.955, 0.9)
	for cell: Vector2 in [Vector2(64, 64), Vector2(192, 192)]:   # (a half-drop: each motif whole inside the picture, so it repeats seamless)
		var cx := cell.x; var cy := cell.y
		RoomTex.disc(img, cx, cy, 22, 34, g); RoomTex.disc(img, cx, cy, 15, 25, g2); RoomTex.disc(img, cx, cy, 7, 12, g)
		for s in [-1.0, 1.0]:   # (its leaves: a pair each side, its stem up and down)
			for k in 5:
				var t := float(k) / 4.0
				RoomTex.disc(img, cx + s * (24.0 + 16.0 * t), cy - 30.0 + 20.0 * t - 10.0 * sin(t * PI), 7.0 - 4.0 * t, 4.0 - 2.0 * t, g)
				RoomTex.disc(img, cx + s * (24.0 + 16.0 * t), cy + 30.0 - 20.0 * t + 10.0 * sin(t * PI), 7.0 - 4.0 * t, 4.0 - 2.0 * t, g)
			RoomTex.disc(img, cx + s * 44.0, cy, 5.0, 9.0, g)
		for k in 6: RoomTex.disc(img, cx, cy - 40.0 - k * 4.0, 2.5 - k * 0.3, 2.5, g); RoomTex.disc(img, cx, cy + 40.0 + k * 4.0, 2.5 - k * 0.3, 2.5, g)
	return _done(img)

# ---------------- the rug ----------------
static func rug_round() -> ImageTexture: return RoomTex._keep("l_rug", func() -> ImageTexture: return _rug_round())
## the round wool rug (28 m round, a real one's 1.8 m): a rust field with its abrash (rows of dye a shade apart), the indigo
## border (its outer 12%) with a gold guard stripe either side and a running vine of ivory and gold in it, a ring of sixteen
## boteh in the field, the indigo medallion of eight petals with its ivory ring and its rust star; the pile's fleck over all
## (the fibres' lean is the rug shader's). u and v across it, its middle at (0.5, 0.5)
static func _rug_round() -> ImageTexture:
	var n := 512; var img := Image.create(n, n, false, Image.FORMAT_RGBA8); var c := n * 0.5; var R := n * 0.5
	var rust := Color("8c2f2a"); var indigo := Color("26355e"); var gold := Color("c9a24a"); var ivory := Color("e6d6b6"); var deep := Color("5e1d1b")
	img.fill(indigo)
	_ring(img, c, c, R * 0.99, R * 1.2, Color("1c2748"))
	_ring(img, c, c, R * 0.955, R * 0.975, gold)                 # (the outer guard)
	RoomTex.disc(img, c, c, R * 0.88, R * 0.88, gold)            # (the inner guard)
	RoomTex.disc(img, c, c, R * 0.86, R * 0.86, rust)
	var abrash := RoomTex.noise(n, n, 7.0, 4121, 0.02, 3)
	img.blend_rect(_alpha(abrash, 40), Rect2i(0, 0, n, n), Vector2i.ZERO)
	_ring(img, c, c, R * 0.86, R * 0.955, indigo)                # (the border over the abrash, indigo again)
	for i in 48:   # (the border's running vine: a flower and a leaf, turn and turn about)
		var a := TAU * i / 48.0; var p := Vector2(c, c) + Vector2(cos(a), sin(a)) * R * 0.907
		if i % 2 == 0: RoomTex.disc(img, p.x, p.y, 7, 7, ivory); RoomTex.disc(img, p.x, p.y, 3.5, 3.5, Color("b0473e"))
		else:
			var q := Vector2(c, c) + Vector2(cos(a + 0.04), sin(a + 0.04)) * R * 0.925; RoomTex.disc(img, q.x, q.y, 5, 3, gold)
			var q2 := Vector2(c, c) + Vector2(cos(a - 0.04), sin(a - 0.04)) * R * 0.89; RoomTex.disc(img, q2.x, q2.y, 3, 5, gold)
	_ring(img, c, c, R * 0.84, R * 0.848, Color("d8c08a"))
	for i in 16:   # (the boteh: a teardrop, its tip curled, each a colour of three)
		var a := TAU * i / 16.0 + 0.2; var col: Color = [gold, ivory, indigo][i % 3]
		for k in 6:
			var t := float(k) / 5.0; var r := R * (0.6 + 0.12 * t); var aa := a + 0.18 * t * t
			var p := Vector2(c, c) + Vector2(cos(aa), sin(aa)) * r
			RoomTex.disc(img, p.x, p.y, 13.0 * (1.0 - 0.8 * t), 13.0 * (1.0 - 0.8 * t), col)
		var p0 := Vector2(c, c) + Vector2(cos(a), sin(a)) * R * 0.6; RoomTex.disc(img, p0.x, p0.y, 5.0, 5.0, deep)
	# the medallion: eight petals out from an indigo round, an ivory ring in it, a rust star at its heart
	for i in 8:
		var a := TAU * i / 8.0
		for k in 7:
			var t := float(k) / 6.0; var p := Vector2(c, c) + Vector2(cos(a), sin(a)) * R * (0.2 + 0.22 * t)
			RoomTex.disc(img, p.x, p.y, R * (0.1 - 0.075 * t), R * (0.1 - 0.075 * t), indigo)
		var tip := Vector2(c, c) + Vector2(cos(a), sin(a)) * R * 0.44; RoomTex.disc(img, tip.x, tip.y, 6, 6, gold)
	RoomTex.disc(img, c, c, R * 0.27, R * 0.27, indigo)
	_ring(img, c, c, R * 0.2, R * 0.225, ivory)
	RoomTex.disc(img, c, c, R * 0.17, R * 0.17, Color("3a4a7e"))
	for i in 8:
		var a := TAU * i / 8.0 + PI / 8.0
		for k in 5:
			var t := float(k) / 4.0; var p := Vector2(c, c) + Vector2(cos(a), sin(a)) * R * 0.13 * t
			RoomTex.disc(img, p.x, p.y, R * (0.05 - 0.035 * t), R * (0.05 - 0.035 * t), rust)
	RoomTex.disc(img, c, c, R * 0.045, R * 0.045, gold)
	# the pile's fleck: fine noise over the whole, and a few lighter tufts
	img.blend_rect(_alpha(RoomTex.noise(n, n, 1.0, 4122, 0.35, 2), 34), Rect2i(0, 0, n, n), Vector2i.ZERO)
	return _done(img)

# ---------------- woods and cloth ----------------
static func walnut() -> ImageTexture: return RoomTex._keep("l_walnut", func() -> ImageTexture: return _walnut())
## walnut's grain (grey: its brown is the mesh's): long flowing figure warped round itself as a crown-cut board's, its pores in
## streaks along it. u runs along the grain: the picture 6 m along it and 1.5 m across
static func _walnut() -> ImageTexture:
	var w := 512; var h := 128; var img := Image.create(w, h, false, Image.FORMAT_RGBA8); img.fill(Color(0.9, 0.9, 0.9))
	var fig := RoomTex.noise(w, h, 7.0, 4131, 0.035, 4, 26.0)
	img.blend_rect(_alpha(fig, 120), Rect2i(0, 0, w, h), Vector2i.ZERO)
	img.blend_rect(_alpha(RoomTex.noise(w, h, 18.0, 4132, 0.2, 2), 50), Rect2i(0, 0, w, h), Vector2i.ZERO)
	var R := RandomNumberGenerator.new(); R.seed = 4133
	for i in 420:   # (its pores: short dark dashes along the grain)
		var x := R.randi() % w; var y := R.randi() % h; RoomTex.rect(img, x, y, R.randi_range(3, 9), 1, Color(0.42, 0.42, 0.42, 1.0))
	RoomTex.lift(img, 0.0)
	return _done(img)

static func velvet() -> ImageTexture: return RoomTex._keep("l_velvet", func() -> ImageTexture: return _velvet())
## crushed velvet's nap (grey: its colour is the mesh's): broad soft blotches where the pile lies another way, a fine fleck
static func _velvet() -> ImageTexture:
	var n := 256; var img := Image.create(n, n, false, Image.FORMAT_RGBA8); img.fill(Color(0.95, 0.95, 0.95))
	img.blend_rect(_alpha(RoomTex.noise(n, n, 1.6, 4141, 0.05, 3, 12.0), 64), Rect2i(0, 0, n, n), Vector2i.ZERO)
	img.blend_rect(_alpha(RoomTex.noise(n, n, 1.0, 4142, 0.5, 1), 22), Rect2i(0, 0, n, n), Vector2i.ZERO)
	return _done(img)

# ---------------- the books ----------------
static func spines() -> ImageTexture: return RoomTex._keep("l_spines", func() -> ImageTexture: return _spines())
## 64 books' spines, eight by eight (each read with u across the spine, v down it): cloth and leather of many colours worn at
## their ends, gilt bands near the head and the foot, a title block of lines (no words to read), a leather label on some, raised
## bands on the old ones; four of them the old picture books from the toy box upstairs (stage 5's room: bright, striped)
const SPINE_CS := ["6b2335", "2b3f6b", "2f5a3c", "8a5a2b", "1d1a17", "a4503a", "3c5f6e", "5b3a5e", "9a7b3a", "7a2a22", "24464a", "4a4a52",
	"c9972f", "3b2a1e", "6e7f4c", "8c2f2a"]
static var _spine_cols := PackedColorArray()
## book i's cloth colour, as its spine is drawn (its covers the same)
static func spine_col(i: int) -> Color:
	spines(); return _spine_cols[posmod(i, 64)]
static func _spines() -> ImageTexture:
	var n := 512; var cell := 64; var img := Image.create(n, n, false, Image.FORMAT_RGBA8); _spine_cols.resize(64)
	var R := RandomNumberGenerator.new(); R.seed = 4151
	var gilt := Color("d9b45a"); var wear := _alpha(RoomTex.noise(n, n, 1.0, 4152, 0.08, 3), 50)
	for i in 64:
		var x0 := (i % 8) * cell; var y0 := (i / 8) * cell
		if i in [13, 29, 46, 59]:   # (the picture books: bright with stripes and a round)
			var cs: Array = [Color("d22b22"), Color("1f63c3"), Color("f5bf14"), Color("2e9a46")]
			img.fill_rect(Rect2i(x0, y0, cell, cell), cs[i % 4])
			for s in 4: img.fill_rect(Rect2i(x0, y0 + 6 + s * 16, cell, 4), cs[(i + s + 1) % 4])
			RoomTex.disc(img, x0 + cell * 0.5, y0 + cell * 0.5, 10, 10, Color("f4f1ea"))
			_spine_cols[i] = cs[i % 4]
			continue
		var base := Color(SPINE_CS[R.randi() % SPINE_CS.size()]).darkened(R.randf_range(0.0, 0.15)); _spine_cols[i] = base
		img.fill_rect(Rect2i(x0, y0, cell, cell), base)
		img.blend_rect(wear, Rect2i(x0, y0, cell, cell), Vector2i(x0, y0))
		var style := R.randi() % 4
		var band := gilt.darkened(R.randf_range(0.0, 0.25))
		if style == 0:   # (gilt bands, head and foot, and a title block between)
			for y: int in [3, 7, cell - 10, cell - 6]: img.fill_rect(Rect2i(x0, y0 + y, cell, 2), band)
			img.fill_rect(Rect2i(x0 + 4, y0 + 18, cell - 8, 22), base.darkened(0.35))
			for l in 3: img.fill_rect(Rect2i(x0 + 9, y0 + 22 + l * 6, cell - 18 - (l % 2) * 10, 2), band)
		elif style == 1:   # (raised bands across, an old leather binding, a red label)
			for k in 5: img.fill_rect(Rect2i(x0, y0 + 6 + k * 12, cell, 3), base.darkened(0.3)); img.fill_rect(Rect2i(x0, y0 + 5 + k * 12, cell, 1), base.lightened(0.15))
			img.fill_rect(Rect2i(x0 + 3, y0 + 19, cell - 6, 10), Color("8c1f1a")); img.fill_rect(Rect2i(x0 + 8, y0 + 23, cell - 16, 2), band)
		elif style == 2:   # (a paperback: a pale band with a dark title, its publisher's mark at its foot)
			img.fill_rect(Rect2i(x0, y0 + 12, cell, 26), base.lightened(0.45))
			for l in 2: img.fill_rect(Rect2i(x0 + 10, y0 + 18 + l * 8, cell - 20, 3), Color("1d1a17"))
			RoomTex.disc(img, x0 + cell * 0.5, y0 + cell - 9, 4, 4, base.lightened(0.5))
		else:   # (cloth, a single title stamped in gilt and a rule)
			img.fill_rect(Rect2i(x0, y0 + 10, cell, 1), band)
			for l in 2: img.fill_rect(Rect2i(x0 + 12, y0 + 24 + l * 7, cell - 24, 2), band)
			img.fill_rect(Rect2i(x0, y0 + cell - 11, cell, 1), band)
		img.blend_rect(KitchenTex._solid(cell, 3, Color(0, 0, 0, 0.3)), Rect2i(0, 0, cell, 3), Vector2i(x0, y0))   # (its head, rubbed)
		img.blend_rect(KitchenTex._solid(cell, 3, Color(0, 0, 0, 0.3)), Rect2i(0, 0, cell, 3), Vector2i(x0, y0 + cell - 3))
		img.blend_rect(KitchenTex._solid(4, cell, Color(0, 0, 0, 0.22)), Rect2i(0, 0, 4, cell), Vector2i(x0, y0))   # (its round: the edges darker)
		img.blend_rect(KitchenTex._solid(4, cell, Color(0, 0, 0, 0.22)), Rect2i(0, 0, 4, cell), Vector2i(x0 + cell - 4, y0))
		img.blend_rect(KitchenTex._solid(10, cell, Color(1, 1, 1, 0.07)), Rect2i(0, 0, 10, cell), Vector2i(x0 + 18, y0))
	return _done(img)
## a spine's corners on the atlas: book i's cell, u0 u1 v0 v1 (a pixel in from its edges)
static func spine_uv(i: int) -> Rect2:
	var c := posmod(i, 64); var s := 1.0 / 8.0; var e := 1.0 / 512.0
	return Rect2((c % 8) * s + e, (c / 8) * s + e, s - 2.0 * e, s - 2.0 * e)

# ---------------- the clock ----------------
const DIAL_W := 256
const DIAL_H := 384
static func dial() -> ImageTexture: return RoomTex._keep("l_dial", func() -> ImageTexture: return _dial())
## the grandfather clock's painted dial (an arched one, 256 by 384: the arch over the square): its chapter ring of roman numerals
## and the minute track, a painted spray in each spandrel, and in the arch the moon's dial, its night sky of stars between the
## two hemispheres, a moon's face looking out. The hands are their own meshes (LivingArt.hand)
static func _dial() -> ImageTexture:
	var w := DIAL_W; var h := DIAL_H; var img := Image.create(w, h, false, Image.FORMAT_RGBA8); img.fill(Color("1d1a17"))
	var face := Color("e9dfc7"); var ink := Color("2a2018"); var gold := Color("c8a050")
	RoomTex.disc(img, 128, 128, 126, 126, face); img.fill_rect(Rect2i(2, 128, w - 4, h - 130), face)
	img.blend_rect(_alpha(RoomTex.noise(w, h, 1.0, 4161, 0.04, 3), 26), Rect2i(0, 0, w, h), Vector2i.ZERO)
	# the moon's dial in the arch: a night sky, its stars, the moon's face, the two hemispheres that hide it as it waxes
	RoomTex.disc(img, 128, 128, 104, 104, Color("2b3f6b"))
	var R := RandomNumberGenerator.new(); R.seed = 4162
	for i in 40:
		var a := R.randf_range(PI * 1.05, PI * 1.95); var r := R.randf_range(30.0, 100.0)
		var p := Vector2(128, 128) + Vector2(cos(a), sin(a)) * r; RoomTex.disc(img, p.x, p.y, 1.6, 1.6, Color("e9d9a0"))
	RoomTex.disc(img, 128, 70, 30, 30, Color("e9d9a0")); RoomTex.disc(img, 128, 70, 27, 27, Color("f0e4b8"))
	RoomTex.disc(img, 118, 64, 4, 3, ink); RoomTex.disc(img, 138, 64, 4, 3, ink); RoomTex.disc(img, 128, 74, 3, 4, Color("d9c48a"))
	RoomTex.disc(img, 128, 84, 8, 2, Color("b0473e")); RoomTex.disc(img, 112, 78, 5, 3, Color("f0b8a0")); RoomTex.disc(img, 144, 78, 5, 3, Color("f0b8a0"))
	for s in [-1, 1]: RoomTex.disc(img, 128 + s * 76, 128, 34, 34, face)   # (the hemispheres)
	img.fill_rect(Rect2i(16, 124, w - 32, 6), face)
	# the chapter ring and the minute track
	var cx := 128.0; var cy := 256.0
	_ring(img, cx, cy, 112, 115, ink); _ring(img, cx, cy, 98, 100, ink); _ring(img, cx, cy, 72, 74, ink)
	for i in 60:
		var a := TAU * i / 60.0; var d := Vector2(sin(a), -cos(a))
		_stroke(img, Vector2(cx, cy) + d * 100.0, Vector2(cx, cy) + d * (112.0 if i % 5 == 0 else 106.0), 2.0 if i % 5 == 0 else 1.3, ink)
	var NUM := ["XII", "I", "II", "III", "IIII", "V", "VI", "VII", "VIII", "IX", "X", "XI"]
	for i in 12:
		var a := TAU * i / 12.0; var up := Vector2(sin(a), -cos(a)); var across := Vector2(-up.y, up.x)
		var mid := Vector2(cx, cy) + up * 86.0; var s: String = NUM[i]; var gw := 7.5; var span := s.length() * gw
		for j in s.length():
			var o := mid + across * (-span * 0.5 + (j + 0.5) * gw); var ch := s[j]
			var top := o + up * 9.0; var bot := o - up * 9.0
			match ch:
				"I": _stroke(img, top, bot, 2.4, ink)
				"V": _stroke(img, top - across * 3.2, bot, 2.0, ink); _stroke(img, top + across * 3.2, bot, 2.0, ink)
				"X": _stroke(img, top - across * 3.2, bot + across * 3.2, 2.0, ink); _stroke(img, top + across * 3.2, bot - across * 3.2, 2.0, ink)
	# the spandrels' painted sprays (a rose and its leaves in each corner of the square)
	for q: Vector2 in [Vector2(22, 152), Vector2(234, 152), Vector2(22, 362), Vector2(234, 362)]:
		RoomTex.disc(img, q.x, q.y, 9, 9, Color("b0473e")); RoomTex.disc(img, q.x, q.y, 4, 4, Color("e07a6a"))
		for k in 3: RoomTex.disc(img, q.x + (k - 1) * 9.0, q.y + (8.0 if q.y < 256 else -8.0) + (k % 2) * 3.0, 5, 3, Color("4e7a46"))
	_ring(img, cx, cy, 26, 29, gold)   # (the hands' brass boss sits here)
	return _done(img)

# ---------------- paper ----------------
static func sheet_music() -> ImageTexture: return RoomTex._keep("l_sheet", func() -> ImageTexture: return _sheet_music())
## the music on the piano's desk: the waltz's own first eight bars (the guide's §7.2, its tune), two systems of four bars on a
## treble staff in G (its F sharp) and three-four, as written: D B- | A G D | E C- | B A E | A C E | D C F# | G- B | A--
const SHEET_W := 384
const SHEET_H := 512
const TUNE := [[["D4", 1], ["B4", 2]], [["A4", 1], ["G4", 1], ["D4", 1]], [["E4", 1], ["C5", 2]], [["B4", 1], ["A4", 1], ["E4", 1]],
	[["A4", 1], ["C5", 1], ["E5", 1]], [["D5", 1], ["C5", 1], ["F#4", 1]], [["G4", 2], ["B4", 1]], [["A4", 3]]]
static func _step(note: String) -> int:   # (its place on the treble staff: E4 its bottom line, 0; each line or space one up)
	var letters := "CDEFGAB"; var l := letters.find(note[0]); var octave := int(note[note.length() - 1])
	return (octave - 4) * 7 + l - 2
static func _sheet_music() -> ImageTexture:
	var w := SHEET_W; var h := SHEET_H; var img := Image.create(w, h, false, Image.FORMAT_RGBA8); img.fill(Color("efe6cf"))
	img.blend_rect(_alpha(RoomTex.noise(w, h, 1.0, 4171, 0.03, 3), 22), Rect2i(0, 0, w, h), Vector2i.ZERO)
	var ink := Color("231c15"); var gap := 10.0
	for sys in 2:
		var base := 170.0 + sys * 190.0   # (its bottom line)
		for l in 5: img.fill_rect(Rect2i(24, int(base - l * gap), w - 48, 1), ink)
		img.fill_rect(Rect2i(24, int(base - 4 * gap), 2, int(4 * gap) + 1), ink); img.fill_rect(Rect2i(w - 26, int(base - 4 * gap), 2, int(4 * gap) + 1), ink)
		# the clef (a treble's swirl, drawn round its G line), the key's sharp, the time
		var gy := base - gap
		for k in 28:
			var t := float(k) / 27.0; var a := t * TAU * 1.3 + 1.5
			var r := 9.0 * (1.0 - t * 0.55); var p := Vector2(38.0 + cos(a) * r, gy - sin(a) * r * 1.1 - t * 22.0)
			RoomTex.rect(img, p.x - 1, p.y - 1, 2.2, 2.2, ink)
		_stroke(img, Vector2(40, gy - 36), Vector2(36, base + 12), 1.6, ink); RoomTex.disc(img, 34, base + 13, 3, 3, ink)
		var fy := base - 8 * gap * 0.5   # (F5, the top line: the sharp)
		_stroke(img, Vector2(60, fy - 7), Vector2(60, fy + 8), 1.2, ink); _stroke(img, Vector2(64, fy - 8), Vector2(64, fy + 7), 1.2, ink)
		_stroke(img, Vector2(57, fy - 1), Vector2(67, fy - 3), 2.0, ink); _stroke(img, Vector2(57, fy + 4), Vector2(67, fy + 2), 2.0, ink)
		if sys == 0:   # (3 over 4)
			for y in [base - 4 * gap + 3, base - 2 * gap + 3]:
				var top: bool = y == base - 4 * gap + 3
				if top:
					_stroke(img, Vector2(76, y), Vector2(84, y), 2.0, ink); _stroke(img, Vector2(84, y), Vector2(79, y + 7), 2.0, ink)
					_stroke(img, Vector2(79, y + 7), Vector2(85, y + 11), 2.0, ink); _stroke(img, Vector2(85, y + 11), Vector2(76, y + 16), 2.0, ink)
				else:
					_stroke(img, Vector2(83, y - 2), Vector2(76, y + 10), 2.0, ink); _stroke(img, Vector2(76, y + 10), Vector2(86, y + 10), 2.0, ink); _stroke(img, Vector2(83, y + 4), Vector2(83, y + 16), 2.0, ink)
		var x0 := 96.0 if sys == 0 else 76.0; var bw := (w - 30.0 - x0) / 4.0
		for b in 4:
			var bar: Array = TUNE[sys * 4 + b]; var bx := x0 + b * bw
			if b > 0: img.fill_rect(Rect2i(int(bx - 4), int(base - 4 * gap), 1, int(4 * gap) + 1), ink)
			var beat := 0
			for nt: Array in bar:
				var note: String = nt[0]; var len_: int = nt[1]; var s := _step(note)
				var x := bx + 10.0 + beat * (bw - 14.0) / 3.0; var y := base - s * gap * 0.5
				if s <= -2:   # (a ledger line under the staff)
					img.fill_rect(Rect2i(int(x - 9), int(base + gap), 18, 1), ink)
				RoomTex.disc(img, x, y, 5.5, 4.2, ink)
				if len_ >= 2: RoomTex.disc(img, x, y, 3.3, 2.0, Color("efe6cf"))   # (a half note: hollow)
				if len_ == 3: RoomTex.disc(img, x + 9, y - (0.0 if s % 2 == 1 else 3.0), 1.8, 1.8, ink)   # (its dot)
				if s < 4: img.fill_rect(Rect2i(int(x + 4.5), int(y - 30), 1, 30), ink)
				else: img.fill_rect(Rect2i(int(x - 5.5), int(y), 1, 30), ink)
				beat += len_
		# a dynamic and a slur, as a printed waltz has
		if sys == 0:
			_stroke(img, Vector2(98, base + 28), Vector2(104, base + 22), 1.5, ink); _stroke(img, Vector2(104, base + 22), Vector2(108, base + 28), 1.5, ink)
			for k in 30: var t := float(k) / 29.0; RoomTex.rect(img, 110 + t * 150, base - 52 - sin(t * PI) * 10.0, 1.5, 1.5, ink)
	# the title over it and the page's number under (lines, no words)
	for l in 2: img.fill_rect(Rect2i(110 + l * 20, 46 + l * 16, w - 220 - l * 40, 4 - l), ink)
	img.fill_rect(Rect2i(w / 2 - 6, h - 30, 12, 2), ink)
	return _done(img)

# ---------------- the record ----------------
static func record() -> ImageTexture: return RoomTex._keep("l_record", func() -> ImageTexture: return _record())
## a record's face (u, v across it, its middle at 0.5, 0.5): its grooves in bands (the tracks, a lighter gap between each),
## its label in red and gold, the spindle's hole
static func _record() -> ImageTexture:
	var n := 256; var img := Image.create(n, n, false, Image.FORMAT_RGBA8); img.fill(Color("141313")); var c := n * 0.5
	for i in 58:
		var r0 := c * (0.36 + 0.6 * i / 58.0); _ring(img, c, c, r0, r0 + 0.8, Color("2a2828") if i % 2 == 0 else Color("1c1b1b"))
	for r: float in [0.52, 0.66, 0.8]: _ring(img, c, c, c * r, c * r + 1.6, Color("3a3838"))   # (the gaps between its tracks)
	RoomTex.disc(img, c, c, c * 0.34, c * 0.34, Color("a8322a"))
	_ring(img, c, c, c * 0.29, c * 0.3, Color("d9b45a")); _ring(img, c, c, c * 0.12, c * 0.13, Color("d9b45a"))
	img.fill_rect(Rect2i(int(c - 20), int(c - 22), 40, 3), Color("d9b45a")); img.fill_rect(Rect2i(int(c - 14), int(c + 18), 28, 2), Color("d9b45a"))
	RoomTex.disc(img, c, c, 3, 3, Color("0a0a0a"))
	return _done(img)

# ---------------- record sleeves and magazines in stacks ----------------
static func sleeves() -> ImageTexture: return RoomTex._keep("l_sleeves", func() -> ImageTexture: return _sleeves())
## the edges of things stacked flat (record sleeves, magazines): v up the stack, a sleeve 4 px (0.05 m: the picture 3.2 m
## high), each its own card's colour, a dark line between them; u along them, the same all along
const SLEEVE_CS := ["d8cbb0", "2a2624", "b8322a", "e2b63a", "3a5f8a", "e6dcc2", "5b3a5e", "2f5a3c", "c8a050", "8c2f2a", "d9d4cc", "1f3f8f"]
static func _sleeves() -> ImageTexture:
	var w := 16; var h := 256; var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	for i in h / 4:
		var c := Color(SLEEVE_CS[int(_h(i, 7.0) * SLEEVE_CS.size())]).darkened(0.06 * _h(i, 3.0))
		img.fill_rect(Rect2i(0, i * 4, w, 3), c); img.fill_rect(Rect2i(0, i * 4 + 3, w, 1), c.darkened(0.55))
	return _done(img)

# ---------------- the paintings and the photographs ----------------
static func pictures() -> ImageTexture: return RoomTex._keep("l_pictures", func() -> ImageTexture: return _pictures())
## where each is on the picture (u, v from 0 to 1): the two paintings (a seaside at dusk 13 x 10, flowers in a jug 10 x 13), the
## five photographs (the beach, the mountains, the dog, the wedding, the baby)
const PICS := [Rect2(0.0, 0.0, 208.0 / 512.0, 160.0 / 256.0), Rect2(212.0 / 512.0, 0.0, 124.0 / 512.0, 160.0 / 256.0),
	Rect2(340.0 / 512.0, 0.0, 84.0 / 512.0, 84.0 / 256.0), Rect2(428.0 / 512.0, 0.0, 84.0 / 512.0, 84.0 / 256.0),
	Rect2(340.0 / 512.0, 88.0 / 256.0, 84.0 / 512.0, 84.0 / 256.0), Rect2(428.0 / 512.0, 88.0 / 256.0, 84.0 / 512.0, 84.0 / 256.0),
	Rect2(340.0 / 512.0, 176.0 / 256.0, 84.0 / 512.0, 80.0 / 256.0)]
static func _pictures() -> ImageTexture:
	var img := Image.create(512, 256, false, Image.FORMAT_RGBA8); img.fill(Color("2a2420"))
	var brush := _alpha(RoomTex.noise(512, 256, 1.0, 9201, 0.09, 4, 0.6), 46)
	# the seaside at dusk: its sky from violet to the sun's gold, the low sun, the sea and its light, a sail, the far headland
	var W := 208; var H := 160
	for y in H:
		var t := float(y) / H
		var c := Color("3d3566").lerp(Color("c96a4a"), smoothstep(0.0, 0.48, t)).lerp(Color("f0b060"), smoothstep(0.4, 0.56, t))
		if t > 0.58: c = Color("2a4a66").lerp(Color("12233a"), (t - 0.58) / 0.42)
		img.fill_rect(Rect2i(0, y, W, 1), c)
	RoomTex.disc(img, 128, 88, 13, 13, Color("ffd590"))
	for y in range(93, H, 3):   # (the sun's road on the water)
		var hw := 16.0 - (y - 93) * 0.14 + 4.0 * _h(y, 1.0); RoomTex.rect(img, 128 - hw * 0.5 + 6.0 * (_h(y, 2.0) - 0.5), y, hw, 1, Color("f6c27a").lerp(Color("2a4a66"), (y - 93) / 80.0))
	for x in W:   # (the headland, west, its hills)
		var hy := 82.0 + 10.0 * sin(x * 0.05) + 6.0 * sin(x * 0.13 + 1.0) - (40.0 - x) * 0.3 if x < 90 else 93.0
		if hy < 93.0: img.fill_rect(Rect2i(x, int(hy), 1, 93 - int(hy)), Color("3a2e3e"))
	for k in 9: _stroke(img, Vector2(150 + k * 0.6, 112 - k * 2.2), Vector2(150 + k * 0.6, 112), 1.4, Color("f2e6d0"))   # (the sail)
	_stroke(img, Vector2(141, 113), Vector2(160, 113), 2.0, Color("2a1e18"))
	img.blend_rect(brush, Rect2i(0, 0, W, H), Vector2i.ZERO)
	# the flowers in a jug: a dark ground, the jug, round blooms and their leaves
	var x0 := 212
	for y in H: img.fill_rect(Rect2i(x0, y, 124, 1), Color("2b2a22").lerp(Color("4a3a26"), float(y) / H))
	img.fill_rect(Rect2i(x0, 128, 124, 32), Color("5a3a22"))
	RoomTex.disc(img, x0 + 62, 118, 22, 26, Color("2e5f6e")); RoomTex.disc(img, x0 + 62, 112, 16, 18, Color("3d7787"))
	img.fill_rect(Rect2i(x0 + 50, 86, 24, 12), Color("2e5f6e"))
	var blooms := [[48, 58, "c0242c"], [74, 50, "f3a6c0"], [60, 36, "e7c35a"], [88, 70, "e25b5b"], [36, 74, "f1e9da"], [66, 72, "a4503a"], [82, 32, "c0242c"], [44, 44, "f3a6c0"]]
	for bl: Array in blooms:
		var bx: float = x0 + float(bl[0]); var by: float = bl[1]
		for k in 4: RoomTex.disc(img, bx + 6.0 * (_h(bx, k) - 0.5), by + 6.0 * (_h(by, k) - 0.5), 8, 8, Color(bl[2]).darkened(0.1 * k))
		RoomTex.disc(img, bx, by, 3, 3, Color("3a2a10"))
	for k in 10: RoomTex.disc(img, x0 + 30 + _h(k, 4.0) * 64.0, 60.0 + _h(k, 5.0) * 34.0, 9, 4, Color("3e6b3a").darkened(0.2 * _h(k, 6.0)))
	img.blend_rect(brush, Rect2i(x0, 0, 124, H), Vector2i(x0, 0))
	# the photographs: each a print with its white border
	var at := [Vector2i(340, 0), Vector2i(428, 0), Vector2i(340, 88), Vector2i(428, 88), Vector2i(340, 176)]
	for i in 5:
		var o: Vector2i = at[i]; var w := 84; var h := 84 if i < 4 else 80
		img.fill_rect(Rect2i(o.x, o.y, w, h), Color("e2dccd")); var q := Rect2i(o.x + 5, o.y + 5, w - 10, h - 10)
		_photo(img, q, i)
	return _done(img)
static func _photo(img: Image, q: Rect2i, i: int) -> void:
	var x := q.position.x; var y := q.position.y; var w := q.size.x; var h := q.size.y
	match i:
		0:   # the beach: sky, sea, sand, two people and a ball
			img.fill_rect(Rect2i(x, y, w, h * 4 / 10), Color("8fbbe0")); img.fill_rect(Rect2i(x, y + h * 4 / 10, w, h * 2 / 10), Color("2f74a8")); img.fill_rect(Rect2i(x, y + h * 6 / 10, w, h * 4 / 10), Color("e2c98e"))
			RoomTex.disc(img, x + 24, y + 44, 4, 9, Color("a4503a")); RoomTex.disc(img, x + 24, y + 33, 3, 3, Color("c79a6a"))
			RoomTex.disc(img, x + 42, y + 48, 3, 6, Color("2b3f6b")); RoomTex.disc(img, x + 42, y + 40, 2.5, 2.5, Color("c79a6a")); RoomTex.disc(img, x + 56, y + 56, 4, 4, Color("e25b5b"))
		1:   # the mountains: a snowy peak over a lake
			img.fill_rect(Rect2i(x, y, w, h), Color("a9c9e6"))
			for k in w:
				var top := 26.0 + absf(k - w * 0.55) * 0.9; img.fill_rect(Rect2i(x + k, y + int(top), 1, h - int(top)), Color("5a6a78"))
				if top < 36.0: img.fill_rect(Rect2i(x + k, y + int(top), 1, int(36.0 - top)), Color("eef2f4"))
			img.fill_rect(Rect2i(x, y + h * 7 / 10, w, h * 3 / 10), Color("3e6b7a")); img.fill_rect(Rect2i(x, y + h * 7 / 10 - 3, w, 4), Color("3e6b3a"))
		2:   # the dog on the lawn
			img.fill_rect(Rect2i(x, y, w, h * 5 / 10), Color("c8dbe8")); img.fill_rect(Rect2i(x, y + h * 5 / 10, w, h * 5 / 10), Color("5e8c3a"))
			RoomTex.disc(img, x + 38, y + 46, 15, 9, Color("c9972f")); RoomTex.disc(img, x + 52, y + 36, 8, 7, Color("c9972f")); RoomTex.disc(img, x + 58, y + 34, 3, 5, Color("8a5a2b"))
			for lx in [28, 34, 44, 50]: img.fill_rect(Rect2i(x + lx, y + 52, 3, 9), Color("b8842a"))
			RoomTex.disc(img, x + 55, y + 35, 1.5, 1.5, Color("1a1410"))
		3:   # the wedding: two people under an arch of flowers
			img.fill_rect(Rect2i(x, y, w, h), Color("d9d0c0"))
			for k in 14: var a := PI * k / 13.0; RoomTex.disc(img, x + w * 0.5 + cos(a) * 28.0, y + 44 - sin(a) * 30.0, 4, 4, Color("f3a6c0") if k % 2 == 0 else Color("f1e9da"))
			RoomTex.disc(img, x + 30, y + 52, 7, 18, Color("2a2a30")); RoomTex.disc(img, x + 30, y + 30, 4.5, 4.5, Color("c79a6a"))
			RoomTex.disc(img, x + 46, y + 54, 10, 17, Color("f4f1e8")); RoomTex.disc(img, x + 46, y + 32, 4.5, 4.5, Color("c79a6a"))
		_:   # the baby in its blanket
			img.fill_rect(Rect2i(x, y, w, h), Color("e8dfcf"))
			RoomTex.disc(img, x + w * 0.5, y + h * 0.58, 22, 16, Color("9fc0e8")); RoomTex.disc(img, x + w * 0.5, y + h * 0.36, 11, 11, Color("e8b894"))
			RoomTex.disc(img, x + w * 0.5 - 4, y + h * 0.35, 1.2, 1.2, Color("3a2a20")); RoomTex.disc(img, x + w * 0.5 + 4, y + h * 0.35, 1.2, 1.2, Color("3a2a20"))
	img.blend_rect(_alpha(RoomTex.noise(w, h, 1.0, 77 + i, 0.2, 3), 18), Rect2i(0, 0, w, h), q.position)

# ---------------- the mirror over the mantel ----------------
static func mirror() -> ImageTexture: return RoomTex._keep("l_mirror", func() -> ImageTexture: return _mirror())
## what the mirror over the mantel shows (u across it, v down; it faces west): the room behind you at dusk, darker than the room,
## the windows' warm light two tall shapes in it, the chandelier's lights, its old silvering's clouding at its edges. Lit as it
## is (unshaded), under the glare rule
static func _mirror() -> ImageTexture:
	var w := 192; var h := 224; var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	for y in h:
		var t := float(y) / h; img.fill_rect(Rect2i(0, y, w, 1), Color("3a3640").lerp(Color("5a4434"), smoothstep(0.2, 0.9, t)))
	for wx: float in [0.22, 0.62]:   # (the two windows, far: their light)
		var x0 := int(wx * w); img.fill_rect(Rect2i(x0, int(h * 0.28), int(w * 0.18), int(h * 0.42)), Color("c98a58"))
		img.fill_rect(Rect2i(x0 + int(w * 0.085), int(h * 0.28), 2, int(h * 0.42)), Color("6a4a3a"))
		for k in 2: img.fill_rect(Rect2i(x0, int(h * (0.42 + k * 0.14)), int(w * 0.18), 2), Color("6a4a3a"))
	img.fill_rect(Rect2i(0, int(h * 0.7), w, int(h * 0.04)), Color("2e5753").darkened(0.3))   # (the dado over there)
	for k in 6: RoomTex.disc(img, w * 0.5 + (k - 2.5) * 9.0, h * 0.14 + absf(k - 2.5) * 2.0, 2.5, 3.5, Color("e8c48a"))   # (the chandelier's lights)
	img.blend_rect(_alpha(RoomTex.noise(w, h, 1.0, 5321, 0.05, 4), 40), Rect2i(0, 0, w, h), Vector2i.ZERO)
	for y in h:   # (the silvering's clouding round its edge)
		for x in w:
			var e := minf(minf(x, w - 1 - x), minf(y, h - 1 - y)) / 18.0
			if e < 1.0: img.set_pixel(x, y, img.get_pixel(x, y).lerp(Color("4a4238"), 0.5 * (1.0 - e)))
	return _done(img)
