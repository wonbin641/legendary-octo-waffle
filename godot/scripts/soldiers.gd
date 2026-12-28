class_name Soldiers
extends RefCounted
## Stage 8's hundred soldiers (1.117.0, the owner's: eighty men and twenty women, each with a name and a story of some
## 500 letters). All made up. They were written for the browser's stage 8 and are kept in data/soldiers.json, not in a
## script: the toy font has to hold every 한글 letter the scripts have (run.gd's _hand_font), and the stories would swell it.
## Draw them with the body font (ui.f_body), which has all of their letters, but no 한자.
##
## Each is a Dictionary:
##   name, sex ("m", "f"), story
##   rank, mbti, age, city (the home town), job, kit (the browser's gun for them: lmg, rifle, smg, sniper, pistol, gl)
##   lines   [what they say on seeing you, what they say when out]
## The order is the browser's; the first is the boss, 훈련대장 강태산 대령.

## The North's hundred (data/soldiers_north.json, all made up too): the same, but no MBTI, kit or lines, and a story of a sentence or two.
## In stage 8's war each of the two hundred leads a unit (War); before it, for a while, the South's were shot at one by one.

const FILE := "res://data/soldiers.json"
const FILE_N := "res://data/soldiers_north.json"
static var _all: Array[Dictionary] = []
static var _north: Array[Dictionary] = []

## the hundred, read once; [] (and an error in the log) if the file can't be read. Not to be changed: everyone gets the same ones
static func all() -> Array[Dictionary]:
	if _all.is_empty(): _all = _read(FILE)
	return _all
static func north() -> Array[Dictionary]:
	if _north.is_empty(): _north = _read(FILE_N)
	return _north
## side 0 the South's, 1 the North's
static func of(side: int) -> Array[Dictionary]: return north() if side else all()
static func _read(file: String) -> Array[Dictionary]:
	var o: Array[Dictionary] = []; var j = JSON.parse_string(FileAccess.get_file_as_string(file))
	if not j is Array: push_error("can't read " + file); return o
	for d: Dictionary in j:
		d.age = int(d.age)   # (JSON has no whole numbers)
		o.push_back(d)
	return o
