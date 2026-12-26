extends SceneTree
## the files of the giant's wife, of the giant as a man, of the hand and the ear without the digits nobody can see ((다음 버전)): as
## tools/giant/round.gd does for the giant, whose files keep their numbers another way (these meshes were written with
## Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES: a place is three numbers of 65,536 steps across the whole of the mesh).
##   godot --headless --path godot -s ../tools/wife/round.gd -- <file.res>...      (after pack.gd, pack_man.gd, pack_near.gd; then ./tools/pack_res.sh)
## Run again it changes nothing. It says how far off each came
const PLACE := 4             # of the 65,536 steps from one end of the mesh to the other: on her, 1.8 m from the soles to the bun, a tenth of a millimetre
const LEAN := 32             # of the steps the way a point faces is written in, 0.06 of a degree
const DOT := 8               # of the steps across a picture of her own; what lies on a woven cloth (metres of it) stays as it was
const SHARE := 3             # of the 255 parts a point's bones share it in
const SHIFT := [512.0, 256.0, 256.0, 128.0]   # the table of shifts: her face's, the clothes' (the skirt's and the apron's, the shawl's), in her model's units, 25.5 to a metre; and how far its skin or cloth leans over

func _init() -> void:
	for at: String in OS.get_cmdline_user_args():
		var r: Resource = load(at)
		if r is ArrayMesh: mesh(r, at)
		elif r is ImageTexture: table(r, at)
	quit()

func mesh(m: ArrayMesh, at: String) -> void:
	var sf: Array = m.get("_surfaces"); var out: Array = []; var most := [0.0, 0.0, 0.0]; var kept := 0
	for i in sf.size():
		var s: Dictionary = sf[i]; var n: int = s.vertex_count; var f: int = s.format; var v: PackedByteArray = s.vertex_data; var a: PackedByteArray = s.attribute_data; var size: Vector3 = (s.aabb as AABB).size
		assert(f & Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES); var turned := f & Mesh.ARRAY_FORMAT_TANGENT != 0
		for k in n:
			for j in 3: var b := k * 8 + j * 2; var x := v.decode_u16(b); var y := mini(roundi(float(x) / PLACE) * PLACE, 65535); most[0] = maxf(most[0], absf(x - y) / 65535.0 * size[j]); v.encode_u16(b, y)
			if turned:   # (its normal and its tangent as one turn: about what, two numbers, and how far, whose half of the steps holds the tangent's side)
				var b := k * 8 + 6; var x := v.decode_u16(b); var y := mini(roundi(float(x) / LEAN) * LEAN, 65535)
				if (x < 32768) == (y < 32768): most[1] = maxf(most[1], absf(x - y) / 65535.0 * 360.0); v.encode_u16(b, y)
				else: kept += 1
			for j in 2: var b := n * 8 + k * 4 + j * 2; v.encode_u16(b, mini(roundi(float(v.decode_u16(b)) / LEAN) * LEAN, 65535))
		var step := a.size() / maxi(n, 1); var of := 0; var cloth := absf((s.get("uv_scale", Vector4.ZERO) as Vector4).x) > 2.0 or f & Mesh.ARRAY_FORMAT_TEX_UV == 0 or i == 3   # (the wife's fourth surface: her clothes)
		if f & Mesh.ARRAY_FORMAT_COLOR: of += 4
		if not cloth:
			for k in n: for j in 2: var b := k * step + of + j * 2; a.encode_u16(b, mini(roundi(float(a.decode_u16(b)) / DOT) * DOT, 65535))
		if f & Mesh.ARRAY_FORMAT_TEX_UV: of += 4
		if f & Mesh.ARRAY_FORMAT_TEX_UV2: of += 4
		if f & Mesh.ARRAY_FORMAT_CUSTOM1:
			of += 16
			for k in n:
				var w: Array[int] = []; var sum := 0; var top := 0
				for j in 4: var q := roundi(roundf(a.decode_float(k * step + of + j * 4) * 255.0) / SHARE) * SHARE; w.push_back(q); sum += q; if q > w[top]: top = j
				w[top] += 255 - sum
				for j in 4: var b := k * step + of + j * 4; most[2] = maxf(most[2], absf(a.decode_float(b) - w[j] / 255.0)); a.encode_float(b, w[j] / 255.0)
		var t := s.duplicate(); t.vertex_data = v; t.attribute_data = a; out.push_back(t)
	var w := ArrayMesh.new(); w.set("_surfaces", out); print(at, " points off by %.4f of its units at most, facing by %.3f degrees (%d kept), their bones' shares by %.4f " % [most[0], most[1], kept, most[2]], error_string(ResourceSaver.save(w, at, ResourceSaver.FLAG_COMPRESS if FileAccess.get_file_as_bytes(at).slice(0, 4).get_string_from_ascii() == "RSCC" else ResourceSaver.FLAG_NONE)))   # (man_hair.res is written as it is: pack_man.gd)

func table(t: ImageTexture, at: String) -> void:
	var im := t.get_image(); var W := im.get_width(); im.convert(Image.FORMAT_RGBF); var d := im.get_data().to_float32_array(); var of: PackedInt32Array = t.get_meta("of"); var most := [0.0, 0.0]
	for k in d.size() / 3:
		var g := 2 if k >= of[6] else 1 if k >= of[3] else 0; var by: float = SHIFT[3] if (k - of[g * 3]) % 2 == 1 else SHIFT[g]
		for j in 3: var b := k * 3 + j; var r := roundf(d[b] * by) / by; most[(k - of[g * 3]) % 2] = maxf(most[(k - of[g * 3]) % 2], absf(r - d[b])); d[b] = r
	var o := Image.create_from_data(W, im.get_height(), false, Image.FORMAT_RGBF, d.to_byte_array()); o.convert(Image.FORMAT_RGBH); var n := ImageTexture.create_from_image(o); n.set_meta("of", of)
	print(at, " off by at most ", most, " ", error_string(ResourceSaver.save(n, at, ResourceSaver.FLAG_COMPRESS)))
