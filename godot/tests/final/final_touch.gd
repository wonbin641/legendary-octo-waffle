extends "res://tests/touch.gd"
## The finger test's final test (1.90.0): touch.gd's checks that ran 50 times or more and never failed (the owner's rule, after
## 1.74.0: they run only when the owner says "최종 테스트 돌려", and (after 1.78.1) with the full tests of a version whose
## middle number is a multiple of 30: CLAUDE.md). It runs touch.gd's _ready as it is, every step in its order, so each
## check sees what it always saw, and tells only the final checks (README.md here: what they are and how they were counted).
## Needs a real window the size of a phone, as touch.tscn:
## xvfb-run -a -s "-screen 0 2400x1080x24" godot --rendering-driver opengl3 --resolution 2400x1080 --path godot res://tests/final/final_touch.tscn

func _init() -> void:
	final_mode = true
