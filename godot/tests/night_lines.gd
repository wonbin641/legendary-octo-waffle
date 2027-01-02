extends Node
## Everything that is spoken on 최종장2's radio, as the game has it ((다음 버전)): [clip, who, words] of NightRaid.lines(), written as JSON
## for tools/coast/voice.py, which makes the recordings from it:
##   godot --headless --path godot res://tests/night_lines.tscn -- --out=/tmp/lines.json
func _ready() -> void:
	var to := ""
	for a: String in OS.get_cmdline_user_args(): if a.begins_with("--out="): to = a.substr(6)
	var f := FileAccess.open(to, FileAccess.WRITE)
	if f == null: printerr("--out=<file>"); get_tree().quit(1); return
	f.store_string(JSON.stringify(NightRaid.lines())); f.close(); print("lines ", NightRaid.lines().size()); get_tree().quit()
