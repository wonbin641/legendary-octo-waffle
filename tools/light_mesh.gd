extends SceneTree
## 모델의 가벼운 메시를 한 벌 더 만듭니다(1.110.0): 가장 고운 등급들을 빼고, 그 등급들만 쓰던 점도 뺍니다. 낮음, 웹판, 앱이 씁니다(Gfx.shape).
##   godot --headless --path godot -s ../tools/light_mesh.gd -- <그림 폴더의 모델>=<남길 가장 고운 등급> …   ->   그 옆의 <모델>_low.res
##   (등급은 모델 안의 것: 0 가장 고운 것, 1부터 그다음 거친 것들) 만든 뒤 ./tools/pack_res.sh <모델>_low.res 를 돌립니다. 최종장의 것 모두:
##   art/vulcan/vulcan=2 art/an2/an2=2 art/saetbyol/s4=2 art/saetbyol/s9=2 art/singung/singung=2 art/singung/gunner=1 art/singung/helper=1 art/troops/airman=2 art/troops/para=2 art/biho/biho=2 art/biho/biho_link=2
## 점의 자리, 색, 뼈는 한 바이트도 바꾸지 않습니다. 모델에 적어 둔 것(meta)은 그대로 옮깁니다.
func _init() -> void:
	for a in OS.get_cmdline_user_args():
		var q := a.split("="); var at := "res://%s.res" % q[0].trim_suffix(".res"); var m: ArrayMesh = load(at); var out := ArrayMesh.new(); var list := []; var said := []
		for d: Dictionary in m.get("_surfaces"): var s := _light(d, int(q[1])); list.push_back(s); said.push_back("%d -> %d triangles, %d -> %d points" % [d.index_count / 3, s.index_count / 3, d.vertex_count, s.vertex_count])
		out.set("_surfaces", list)
		for k in m.get_meta_list(): out.set_meta(k, m.get_meta(k))
		var to := at.get_basename() + "_low.res"; var e := ResourceSaver.save(out, to, ResourceSaver.FLAG_COMPRESS)
		print(to, "  ", ", ".join(PackedStringArray(said)), "  ", FileAccess.open(at, FileAccess.READ).get_length() / 1024, " -> ", FileAccess.open(to, FileAccess.READ).get_length() / 1024, " KB", "" if e == OK else "  ERROR %d" % e)
	quit()
## one surface from its grade `from` on (one that has no grades stays as it is)
func _light(d: Dictionary, from: int) -> Dictionary:
	var s := d.duplicate(); var lods: Array = d.get("lods", [])
	if from <= 0 or lods.size() < from * 2: return s
	var n: int = d.vertex_count; var wide := n > 65536; var to := PackedInt32Array(); to.resize(n); to.fill(-1); var keep := PackedInt32Array(); var sets := []
	for i in range(from - 1, lods.size() / 2):
		var b: PackedByteArray = lods[i * 2 + 1]; var ix := b.to_int32_array() if wide else PackedInt32Array()
		if not wide: ix.resize(b.size() / 2); for j in ix.size(): ix[j] = b.decode_u16(j * 2)
		for j in ix.size():
			var v := ix[j]
			if to[v] < 0: to[v] = keep.size(); keep.push_back(v)
			ix[j] = to[v]
		sets.push_back([lods[i * 2], ix])
	var short := keep.size() <= 65536
	var bytes := func(ix: PackedInt32Array) -> PackedByteArray:
		if not short: return ix.to_byte_array()
		var b := PackedByteArray(); b.resize(ix.size() * 2)
		for j in ix.size(): b.encode_u16(j * 2, ix[j])
		return b
	var f: int = d.format; var RS := RenderingServer; var p := RS.mesh_surface_get_format_vertex_stride(f, n); var t := RS.mesh_surface_get_format_normal_tangent_stride(f, n)
	s.vertex_data = _pick(d.vertex_data, keep, 0, p); s.vertex_data.append_array(_pick(d.vertex_data, keep, p * n, t))      # (the places first, all of them; then the ways they face)
	for q: Array in [["attribute_data", RS.mesh_surface_get_format_attribute_stride(f, n)], ["skin_data", RS.mesh_surface_get_format_skin_stride(f, n)]]: if d.has(q[0]) and not (d[q[0]] as PackedByteArray).is_empty(): s[q[0]] = _pick(d[q[0]], keep, 0, q[1])
	s.vertex_count = keep.size(); s.index_data = bytes.call(sets[0][1]); s.index_count = (sets[0][1] as PackedInt32Array).size(); s.lods = []
	for q: Array in sets.slice(1): s.lods.append_array([q[0], bytes.call(q[1])])
	if s.lods.is_empty(): s.erase("lods")
	return s
func _pick(b: PackedByteArray, keep: PackedInt32Array, from: int, each: int) -> PackedByteArray:
	var o := PackedByteArray()
	if each > 0: for v in keep: o.append_array(b.slice(from + v * each, from + (v + 1) * each))
	return o
