extends Node
## 총 여덟의 삼각형(손과 팔을 뺀 것)을 총의 좌표로 적는다: <폴더>/<총>.f32 (삼각형마다 9개), <총>.json (조각마다 몇 개, 손의 자리)
func _ready() -> void:
	var out := OS.get_cmdline_user_args()[0]; var holder := Node3D.new(); add_child(holder); var G := GunModels.new(); G.build(holder)
	for id: String in Weapons.ORDER:
		var M: Dictionary = G.models[id]; var g: Node3D = M.g; g.visible = true; var hs: Array = M.hands; var all := PackedVector3Array(); var parts := []
		for n in g.find_children("*", "MeshInstance3D", true, false):
			if n in hs or n.has_meta("arm") or not n.is_visible_in_tree() or n.has_meta("no_clear") or n.mesh == null: continue
			var X := Transform3D.IDENTITY; var a: Node = n
			while a != g: X = (a as Node3D).transform * X; a = a.get_parent()
			var t := PackedVector3Array()
			for s in n.mesh.get_surface_count():
				var A: Array = n.mesh.surface_get_arrays(s); var v: PackedVector3Array = A[Mesh.ARRAY_VERTEX]
				if A[Mesh.ARRAY_INDEX] != null:
					for i in A[Mesh.ARRAY_INDEX]: t.push_back(X * v[i])
				else:
					for p in v: t.push_back(X * p)
			parts.push_back([str(n.name), t.size() / 3]); all.append_array(t)
		var f := FileAccess.open(out + "/" + id + ".f32", FileAccess.WRITE); f.store_buffer(all.to_byte_array()); f.close()
		var j := FileAccess.open(out + "/" + id + ".json", FileAccess.WRITE); var H := []
		for h: Node3D in hs: H.push_back([h.position.x, h.position.y, h.position.z, h.rotation.x, h.rotation.y, h.rotation.z])
		j.store_string(JSON.stringify({"parts": parts, "hands": H, "hip": str(GunModels.HIP.get(id)) if "HIP" in GunModels else ""})); j.close()
		print(id, " ", all.size() / 3, " ", parts.map(func(q): return q[0]))
	get_tree().quit()
