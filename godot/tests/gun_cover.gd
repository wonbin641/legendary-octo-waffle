extends RefCounted
## how much of the screen the final chapter's gun takes, worked out from its corners ((다음 버전); no picture is looked at): each
## of its triangles thrown on the screen as the camera stands, and the cells counted that it falls into
const W := 64; const H := 36

## [the share of the screen it covers, of its middle (a quarter across, a quarter down), how near the eye the nearest piece in view is (m), the cells]
static func of(g, cam: Camera3D, size: Vector2, every := 1) -> Array:
	var inv := cam.global_transform.affine_inverse(); var f := 1.0 / tan(deg_to_rad(cam.fov) / 2.0); var asp := size.x / size.y; var grid := PackedByteArray(); grid.resize(W * H); var near := 1e9
	var m: Mesh = g.mi.mesh; var R := RandomNumberGenerator.new(); R.seed = 1
	for s in m.get_surface_count():
		var a := m.surface_get_arrays(s); var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]; var c = a[Mesh.ARRAY_CUSTOM0]
		var step: int = c.size() / v.size(); var pts := PackedVector3Array(); pts.resize(v.size())
		for i in v.size():
			var code := int((c[i * step] if c is PackedFloat32Array else c.decode_half(i * step)) + 0.5); pts[i] = inv * g.at(code & 63, v[i])
		for t in range(0, ix.size(), 3 * every):
			var p0 := pts[ix[t]]; var e1 := pts[ix[t + 1]] - p0; var e2 := pts[ix[t + 2]] - p0
			for k in 5:
				var u := R.randf(); var w := R.randf(); if u + w > 1.0: u = 1.0 - u; w = 1.0 - w
				var p := p0 + e1 * u + e2 * w; if p.z > -cam.near: continue
				var x := p.x / -p.z * f / asp; var y := p.y / -p.z * f
				if absf(x) < 1.0 and absf(y) < 1.0: near = minf(near, p.length()); grid[int((0.5 - y * 0.5) * H) * W + int((x * 0.5 + 0.5) * W)] = 1
	var all := 0; var mid := 0
	for y in H: for x in W: if grid[y * W + x]: all += 1; mid += 1 if absf(x + 0.5 - W * 0.5) < W * 0.125 and absf(y + 0.5 - H * 0.5) < H * 0.125 else 0
	return [float(all) / (W * H), mid / (W * H * 0.0625), near, grid]
static func rows(grid: PackedByteArray) -> String:
	var out := ""
	for y in H:
		out += "\n    "
		for x in W: out += "#" if grid[y * W + x] else "."
	return out
