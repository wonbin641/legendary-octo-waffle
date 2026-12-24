extends SceneTree
## packs the models (.res) tighter, not a byte of what is in them changed (1.102.0): Godot's own saver squeezes a file four
## kilobytes at a time (FLAG_COMPRESS), here it is squeezed whole and as hard as zstd can. A file is about a quarter smaller, and
## reads as it always did (the size of a piece is written in the file; now one piece is all of it). Files already so are left alone.
## It runs in a small project of its own, because how hard Godot squeezes is a project's setting:   ./tools/pack_res.sh
func _init() -> void:
	var was := 0; var now := 0; var n := 0
	for p: String in OS.get_cmdline_user_args():
		var b := FileAccess.get_file_as_bytes(p); var raw := opened(b)
		if raw.is_empty(): continue   # (not one of these, or already whole)
		var z := raw.compress(FileAccess.COMPRESSION_ZSTD); var o := PackedByteArray(); o.resize(20)
		for i in 4: o[i] = "RSCC".unicode_at(i)
		o.encode_u32(4, FileAccess.COMPRESSION_ZSTD); o.encode_u32(8, raw.size() + 1); o.encode_u32(12, raw.size()); o.encode_u32(16, z.size()); o.append_array(z)   # (what, the size of a piece, of all, of each piece packed)
		if o.size() >= b.size(): continue
		var back := opened(o, true)
		if back != raw: printerr("not the same again: ", p); quit(1); return
		var f := FileAccess.open(p, FileAccess.WRITE); f.store_buffer(o); f.close(); was += b.size(); now += o.size(); n += 1; print("%-44s %6d -> %6d KB" % [p.get_file(), b.size() / 1000, o.size() / 1000])
	print("%d files, %.1f -> %.1f MB" % [n, was / 1e6, now / 1e6]); quit()

## what is in a packed file; empty when it is no packed file, or one piece already (unless asked for all the same)
static func opened(b: PackedByteArray, whole := false) -> PackedByteArray:
	var out := PackedByteArray()
	if b.size() < 20 or b.slice(0, 4).get_string_from_ascii() != "RSCC": return out
	var mode := b.decode_u32(4); var piece := b.decode_u32(8); var total := b.decode_u32(12); var n := total / piece + 1; var at := 16 + 4 * n
	if n == 1 and not whole: return out
	for i in n:
		var l := b.decode_u32(16 + 4 * i); var want := piece if i < n - 1 else total % piece
		if want > 0: out.append_array(b.slice(at, at + l).decompress(piece if n > 1 else total, mode).slice(0, want))
		at += l
	return out
