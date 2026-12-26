extends Node
## (1.81.0) works out the toy room's light (RoomLight) from the room's shape and keeps it in res://data/room_light.res.
## Run it again whenever the room's shared shape changes (run.tscn's room check says when it has):
##   godot --headless --path godot res://tests/room_light_bake.tscn
## and 5-1's kitchen (1.87.0) into res://data/kitchen_light.res, the same way:
##   godot --headless --path godot res://tests/room_light_bake.tscn -- --kitchen
## and 5-2's bathroom (1.89.0; 5-3's till the yard went, 1.92.0) into res://data/bath_light.res:
##   godot --headless --path godot res://tests/room_light_bake.tscn -- --bathroom
## and 5-3's living room (1.90.0; 5-4's till 1.92.0) into res://data/living_light.res:
##   godot --headless --path godot res://tests/room_light_bake.tscn -- --living
## `-- --round` only writes the four files again in fewer steps (_step). Then ./tools/pack_res.sh on whichever was written.
## About a minute on four cores. Each cell of the grid looks out in DIRS directions (a Fibonacci sphere turned a little
## for each cell, from its own seed, so the same room always gives the same light), each direction as open as far as it
## gets before it meets a face, up to RoomLight.REACH (all of it past that). Cells inside something (more than two thirds of
## the directions meet a face from behind; TriangleMesh turns the normal it gives towards the ray, so the face's own winding
## says which side was met) take their neighbours' openness. Each of the six ways is then reckoned against the open floor's (the
## brightest tenth of the cells just above the floor): 1 there, less where the room shuts the light out.

const DIRS := 48
var T := TriangleMesh.new()
var F := PackedVector3Array()   # the faces, three corners each, in TriangleMesh's own order (its face_index)
var dirs := PackedVector3Array()
var vals: Array = []    # per layer: PackedFloat32Array of 6 lobes per cell, and -1 in the first for a cell inside
var lock := Mutex.new()

func _ready() -> void:
	if OS.get_cmdline_user_args().has("--round"):   # (the four files as they are, their numbers in as many steps as `_step` gives: no light is worked out again)
		for q: String in ["room", "kitchen", "bathroom", "living"]:
			var d := load(RoomLight.path_of(q)) as RoomLight; for i in d.pos.size(): d.pos[i] = _step(d.pos[i] / 255.0); d.neg[i] = _step(d.neg[i] / 255.0)
			print("room light: rounded ", RoomLight.path_of(q), " ", ResourceSaver.save(d, RoomLight.path_of(q), ResourceSaver.FLAG_COMPRESS))
		get_tree().quit(); return
	Store.ephemeral = true; Cloud.mute()
	var main = load("res://main.tscn").instantiate(); add_child(main)
	for i in 3: await get_tree().process_frame
	Store.save = Store.save0(); Store.settings.toyMode = "sweep"
	var args := OS.get_cmdline_user_args()
	main.command("start %d" % (Store.ST_TOY_KITCHEN if args.has("--kitchen") else (Store.ST_TOY_BATH if args.has("--bathroom") else (Store.ST_TOY_LIVING if args.has("--living") else Store.ST_TOY))))
	F = RoomLight.faces(); var sig := RoomLight.signature(F)
	T.create_from_faces(F)
	print("room light: %d faces, signature %s" % [F.size() / 3, sig])
	var g := (1.0 + sqrt(5.0)) / 2.0
	for i in DIRS:
		var z := 1.0 - (2.0 * i + 1.0) / DIRS; var r := sqrt(1.0 - z * z); var a := TAU * i / g
		dirs.push_back(Vector3(r * cos(a), z, r * sin(a)))
	vals.resize(RoomLight.N.y)
	var t0 := Time.get_ticks_msec()
	var task := WorkerThreadPool.add_group_task(_layer, RoomLight.N.y, -1, true, "room light")
	WorkerThreadPool.wait_for_group_task_completion(task)
	print("room light: rays done in %.1f s" % ((Time.get_ticks_msec() - t0) / 1000.0))
	_finish(sig)
	get_tree().quit()

## how open, 0 to 255, in 64 steps ((다음 버전)): what 48 rays say of a place is itself several times less sure than one of them
## (0.8 % at the most), and a file whose last digits are not chance is half as big
func _step(open: float) -> int: return roundi(roundf(clampf(open, 0.0, 1.0) * 63.0) / 63.0 * 255.0)

func _layer(y: int) -> void:
	var NX := RoomLight.N.x; var NZ := RoomLight.N.z; var out := PackedFloat32Array(); out.resize(NX * NZ * 6)
	var R := RandomNumberGenerator.new()
	for z in NZ:
		for x in NX:
			var c := RoomLight.LO + Vector3((x + 0.5) * RoomLight.CELL.x, (y + 0.5) * RoomLight.CELL.y, (z + 0.5) * RoomLight.CELL.z)
			R.seed = hash(Vector3i(x, y, z)); var B := Basis(Vector3(R.randfn(), R.randfn(), R.randfn()).normalized(), R.randf() * TAU)
			var acc := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]; var wsum := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]; var back := 0
			for d0: Vector3 in dirs:
				var d := B * d0; var vis := 1.0
				var h: Dictionary = T.intersect_segment(c, c + d * RoomLight.REACH)
				if not h.is_empty():
					var fi: int = h.face_index; var a := F[fi * 3]
					if (a - F[fi * 3 + 2]).cross(a - F[fi * 3 + 1]).dot(d) > 0.0: back += 1   # (met from behind: Godot's front faces turn clockwise)
					vis = clampf((h.position as Vector3).distance_to(c) / RoomLight.REACH, 0.0, 1.0)
				var w := [maxf(d.x, 0.0), maxf(d.y, 0.0), maxf(d.z, 0.0), maxf(-d.x, 0.0), maxf(-d.y, 0.0), maxf(-d.z, 0.0)]
				for k in 6: acc[k] += vis * w[k]; wsum[k] += w[k]
			var i := (z * NX + x) * 6
			if back * 3 > DIRS * 2: out[i] = -1.0; continue   # (inside something)
			for k in 6: out[i + k] = acc[k] / maxf(wsum[k], 1e-6)
	lock.lock(); vals[y] = out; lock.unlock()

func _finish(sig: String) -> void:
	var NX := RoomLight.N.x; var NY := RoomLight.N.y; var NZ := RoomLight.N.z
	var all := PackedFloat32Array()
	for y in NY: all.append_array(vals[y])
	var at := func(x: int, y: int, z: int) -> int: return ((y * NZ + z) * NX + x) * 6
	# cells inside something: their open neighbours' average, a ring at a time
	var inside := 0
	for pass_i in 6:
		var fill := {}
		for y in NY:
			for z in NZ:
				for x in NX:
					var i: int = at.call(x, y, z)
					if all[i] >= 0.0: continue
					if pass_i == 0: inside += 1
					var s := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]; var n := 0
					for dy in [-1, 0, 1]:
						for dz in [-1, 0, 1]:
							for dx in [-1, 0, 1]:
								var X: int = x + dx; var Y: int = y + dy; var Z: int = z + dz
								if X < 0 or Y < 0 or Z < 0 or X >= NX or Y >= NY or Z >= NZ: continue
								var j: int = at.call(X, Y, Z)
								if all[j] < 0.0: continue
								n += 1
								for k in 6: s[k] += all[j + k]
					if n > 0: fill[i] = s.map(func(v: float) -> float: return v / n)
		if fill.is_empty(): break
		for i: int in fill:
			for k in 6: all[i + k] = fill[i][k]
	for i in range(0, all.size(), 6):
		if all[i] < 0.0:
			for k in 6: all[i + k] = 0.0
	# each way against the open floor's: the brightest tenth of the cells 1 to 3 m up
	var ref := []
	for k in 6:
		var v := PackedFloat32Array()
		for y in [1, 2]:
			for z in NZ:
				for x in NX: v.push_back(all[at.call(x, y, z) + k])
		v.sort(); ref.push_back(maxf(v[int(v.size() * 0.9)], 0.05))
	print("room light: %d cells inside things; the open floor's ways %s" % [inside, str(ref.map(func(r: float) -> String: return "%.3f" % r))])
	var d := RoomLight.new(); d.sig = sig; d.pos.resize(NX * NY * NZ * 3); d.neg.resize(NX * NY * NZ * 3)
	var hist := PackedInt32Array(); hist.resize(11)
	for c in NX * NY * NZ:
		for k in 3:
			d.pos[c * 3 + k] = _step(all[c * 6 + k] / ref[k]); d.neg[c * 3 + k] = _step(all[c * 6 + k + 3] / ref[k + 3])
		hist[int(d.pos[c * 3 + 1] / 25.6)] += 1
	print("room light: how open upward, by tenths: ", hist)
	DirAccess.make_dir_recursive_absolute("res://data")
	var path := RoomLight.path_of(RoomLight.map)
	var err := ResourceSaver.save(d, path, ResourceSaver.FLAG_COMPRESS)
	print("room light: saved ", path, " ", err, " (", FileAccess.get_file_as_bytes(path).size(), " bytes)")
