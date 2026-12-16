extends "res://tests/aim.gd"
## The aiming test's final test: aim.gd's checks that ran 50 times or more and never failed (the owner's rule, after 1.74.0:
## they run only when the owner says "최종 테스트 돌려", and (after 1.78.1) with the full tests of a version whose
## middle number is a multiple of 30: CLAUDE.md). It runs aim.gd's _ready as it is, every step in its order, so each
## check sees what it always saw, and tells only the final checks (README.md here: what they are and how they were counted).
## Needs a real window, as aim.tscn:
## xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --resolution 1280x720 --path godot res://tests/final/final_aim.tscn

func _init() -> void:
	final_mode = true
