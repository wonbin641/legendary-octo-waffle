extends Node
## The game told to close while the engine still has jobs waiting in line behind it (1.106.0), started as a game of its own by
## run.gd: godot --headless --path godot res://tests/close.tscn [-- bare]. It has to be gone within a few seconds.
##
## Forward+ makes the looks (pipelines) it has not met yet on the engine's own threads, a few at a time. Godot 4.7 told to close
## while two or more of them still stood in that line never ended: its other threads look at the line once, go to sleep without
## being counted as done, and nothing wakes them (WorkerThreadPool). Any slow job does it, so no graphics card is needed here:
## "bare" is the engine without the game's Gfx.wait_looks, and stays for good while Godot has that fault.
func _ready() -> void:
	Store.ephemeral = true; Cloud.mute()
	for i in 5: WorkerThreadPool.add_task(Callable(OS, &"delay_msec").bind(200), false, "a look being made")
	if not OS.get_cmdline_user_args().has("bare"): get_tree().root.add_child.call_deferred(load("res://main.tscn").instantiate())
	await get_tree().process_frame; await get_tree().process_frame
	print("closing"); get_tree().quit()
