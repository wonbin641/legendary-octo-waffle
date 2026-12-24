extends RefCounted
## The world's views left undrawn while nobody looks at them, for the tests that need a real window (touch.gd, aim.gd; 1.102.0):
## the 3D picture, its bloom, the moon's shadow and the occlusion. Drawn by the processor alone, as where the tests run, they were
## 1.6 s of a phone-sized frame's 1.7. The menus, the buttons and the HUD are drawn as ever, and what the game asks of its
## views stays as it is: the renderer only passes over them.
var _off := {}   # the views passed over now, by their id (every one starts drawn)

func draw(main, on: bool) -> void:
	if main == null or main.picture == null: return
	var views: Array = [main.picture.scene_vp]
	for q: Node in main.world.get_children() + main.grade.get_children(): if q is SubViewport: views.push_back(q)
	for v: SubViewport in views:
		var id := v.get_viewport_rid()
		if _off.has(id) != on: continue
		RenderingServer.viewport_set_active(id, on)
		if on: _off.erase(id)
		else: _off[id] = true
