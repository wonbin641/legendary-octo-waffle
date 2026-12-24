extends SceneTree
## the giant's files without the digits nobody can see ((다음 버전)): the lowest digits of a number are noise, and noise does not pack.
##   godot --headless --path godot -s ../tools/giant/round.gd      (build.sh runs it after pack.gd; then ./tools/pack_res.sh)
## He is 43 m tall: where his points are is kept to a millimetre of that (a twenty-fourth of one on a man), how they shift as he bends to
## two, where they are on his pictures to a sixteenth of a dot, the way his skin faces to a tenth of a degree. Half of the files' size was
## in what this lets go. Run again it changes nothing
const PLACE := 1024.0        # to 1 / PLACE metres
const DOT := 32768.0         # of a picture's side
const LEAN := 32             # of the 65,536 steps the way a point faces is written in
const LOOKS := [512.0, 64.0, 128.0]   # the table of looks: the shifts (metres), how much more open a point is, how far its skin leans over
const FAR := 0.2             # a way that would come out further off than this (degrees), or its side turned, stays as it was

func _init() -> void:
	for i in 3:
		var at := "res://art/giant/giant_%d.res" % i; var m: ArrayMesh = load(at); var sf: Array = m.get("_surfaces"); var out: Array = []; var most := Vector3.ZERO; var kept := 0
		for s: Dictionary in sf:
			var n: int = s.vertex_count; var v: PackedByteArray = s.vertex_data; var a: PackedByteArray = s.attribute_data; var step := a.size() / n; var p := v.slice(0, n * 12).to_float32_array(); var box := AABB()
			for k in p.size(): var r := roundf(p[k] * PLACE) / PLACE; most.x = maxf(most.x, absf(r - p[k])); p[k] = r
			for k in n: var q := Vector3(p[k * 3], p[k * 3 + 1], p[k * 3 + 2]); box = AABB(q, Vector3.ZERO) if k == 0 else box.expand(q)
			var o := p.to_byte_array(); o.append_array(v.slice(n * 12))
			for k in n * 2:   # (its normal, then its tangent, whose side is in the half of its second number: two numbers each)
				var b := n * 12 + k * 4; var x := v.decode_u16(b); var y := v.decode_u16(b + 2); var x1 := mini(roundi(float(x) / LEAN) * LEAN, 65535); var y1 := mini(roundi(float(y) / LEAN) * LEAN, 65535); var side := k % 2 == 1
				var off := rad_to_deg(way(x, y, side).angle_to(way(x1, y1, side)))
				if off > FAR or (side and (y >= 32768) != (y1 >= 32768)): kept += 1; continue
				most.z = maxf(most.z, off); o.encode_u16(b, x1); o.encode_u16(b + 2, y1)
			for k in n:
				for j in 2: var b := k * step + 4 + j * 4; var u := a.decode_float(b); var r := roundf(u * DOT) / DOT; most.y = maxf(most.y, absf(r - u)); a.encode_float(b, r)
			var t := s.duplicate(); t.vertex_data = o; t.attribute_data = a; t.aabb = box; out.push_back(t)
		var w := ArrayMesh.new(); w.set("_surfaces", out); print(at, " points off by %.2f mm, on the pictures by %.5f, facing off by %.2f degrees (%d left as they were) " % [most.x * 1000.0, most.y, most.z, kept], error_string(ResourceSaver.save(w, at, ResourceSaver.FLAG_COMPRESS)))
	var path := "res://art/giant/giant_looks.res"; var im: Image = (load(path) as ImageTexture).get_image(); var W := im.get_width(); im.convert(Image.FORMAT_RGBAF); var d := im.get_data().to_float32_array(); var far := [0.0, 0.0, 0.0]
	for k in d.size(): var g := 2 if (k / 4 / W) % 2 == 1 else (1 if k % 4 == 3 else 0); var r: float = roundf(d[k] * LOOKS[g]) / LOOKS[g]; far[g] = maxf(far[g], absf(r - d[k])); d[k] = r
	var o2 := Image.create_from_data(W, im.get_height(), false, Image.FORMAT_RGBAF, d.to_byte_array()); o2.convert(Image.FORMAT_RGBAH); print(path, " off by at most ", far, " ", error_string(ResourceSaver.save(ImageTexture.create_from_image(o2), path, ResourceSaver.FLAG_COMPRESS))); quit()

## which way two such numbers point (as the renderer reads them); a tangent's second one holds its side too
static func way(x: int, y: int, side: bool) -> Vector3:
	var e := Vector2(x, y) / 65535.0 * 2.0 - Vector2.ONE
	if side: e.y = absf(e.y) * 2.0 - 1.0
	var v := Vector3(e.x, e.y, 1.0 - absf(e.x) - absf(e.y))
	if v.z < 0.0: v = Vector3((1.0 - absf(e.y)) * (1.0 if e.x >= 0.0 else -1.0), (1.0 - absf(e.x)) * (1.0 if e.y >= 0.0 else -1.0), v.z)
	return v.normalized()
