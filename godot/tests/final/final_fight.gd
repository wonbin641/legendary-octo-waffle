extends "res://tests/fight.gd"
## The auto-play's final test (1.101.0): fight.gd's checks that ran 50 times or more and never failed (the owner's rule, after
## 1.74.0: they run only when the owner says "최종 테스트 돌려", and (after 1.78.1) with the full tests of a version whose
## middle number is a multiple of 30: CLAUDE.md). It plays the pieces of fight.gd that have such a check (FINAL_PIECES), each in a
## game of its own as fight.tscn does, and tells only the final checks (README.md here: what they are and how they were counted).
## godot --headless --path godot res://tests/final/final_fight.tscn   (one piece: ... -- --one=flame)

func _init() -> void:
	final_mode = true
