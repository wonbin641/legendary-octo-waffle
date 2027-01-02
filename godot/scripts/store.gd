extends Node
## What is kept between sessions: the save (money, cleared stages, guns, items) and the settings. In the browser it lives in
## localStorage; elsewhere in a file. The Godot trial keeps its own keys, apart from the browser game's (a save code carries progress over).

const ST_ARMED := 5   # the inner number of stage 1-2 (the armed docks)
const ST_TOY := 9     # the inner number of stage 5 (the toy room)
const ST_WALL := 21   # the inner number of stage 2-1 (the wall, 1.102.0)
const ST_GIANT := 22  # the inner number of stage 2-2 (the ruined city and the giant made of the dead, 1.102.0)
const ST_DUEL := 24   # the inner number of stage 1-3 (the duel with the man of two light-sabers, 1.107.0)
const ST_ENDLESS := 23   # the inner number of stage 2-N (the wall again, and wave after wave without end, 1.107.0): never "cleared"; runs keeps how far you have held
const ST_FINAL := 25  # the inner number of stage 최종장1 (the air base by the sea, the Vulcan and the raid: 1.110.0)
const ST_FINAL2 := 30 # the inner number of stage 최종장2 (the night on the bluff by the sea: four Vulcans, the Singung's post, five minutes to hold; (다음 버전), the owner's). Not 26: old saves have that stage's times
const ST_FIELD := 26  # the air base to be walked through (Field). From 1.110.0 to 1.119.0 최종장2 was fought on it; the owner had that fight taken out (다음 버전) and the place kept for later: no stage of the game now, and no part of what is shipped. Old saves have its times (t26)
const ST_PALACE := 28  # stage 8-1 (the 주석궁, 1.117.0)
const ST_BARRACKS := 29  # stage 8-2 (the 내무반, nobody's fight, 1.117.0)
const ST_KOREA := 27  # the inner number of stage 8 (the map of Korea and the joint exercise on it, 1.117.0)
## (1.87.0, the owner's guide "장난감 세계 신규 맵": three more places of the toys' world after the room, each its own stage: 5-1 the
## kitchen, 5-2 the yard (1.88.0), 5-3 the bathroom (1.89.0); 1.90.0, the owner's guide for 5-4: the living room at dusk.
## 1.92.0 (B-87, the owner's "마당 스테이지 완전히 삭제하고 스테이지숫자 다시맞춰"): the yard (18) gone, all of it; the bathroom (19)
## 5-2 and the living room (20) 5-3 from then (STAGE_TAG). What was written before calls them 5-3 and 5-4)
const ST_TOY_KITCHEN := 17
const ST_TOY_BATH := 19
const ST_TOY_LIVING := 20
## the toys' world: which place each of its stages is played in (ToyRoom for the room, ToyKitchen for the kitchen; ToyBathroom
## for the bathroom, 1.89.0; ToyLiving for the living room, 1.90.0; ToyYard for the yard from 1.88.0 till it went in 1.92.0)
const TOY_MAP := {9: "room", 17: "kitchen", 19: "bathroom", 20: "living"}
static func toy_map(n: int) -> String: return str(TOY_MAP.get(n, ""))
static func is_toy(n: int) -> bool: return TOY_MAP.has(n)
const ST_ELF := 10    # the inner number of stage 6-1 (the elves' Silverwood); 6-2 and 6-3 are 11 and 12, 6-A and 6-B 13 and 16
const ST_PLAIN := 11  # the inner number of stage 6-2 (the plain of the four banners)
const ST_ROAD := 13   # the inner number of stage 6-A (the road to the fallen tower, the demons': alone, to their lord)
const ST_ALTAR := 16  # the inner number of stage 6-B (the obsidian altar of the abyss, the demons' caldera: alone, or a battle)
const STAGE_ORDER := [1, 6, 5, 24, 2, 21, 22, 23, 3, 7, 8, 4, 14, 15, 9, 17, 19, 20, 10, 11, 12, 13, 16, 27, 28, 29, 25, 30]   # 4, 14, 15 are stage 4 (4-1 to 4-3); 9 is stage 5, the toy room, 17 its kitchen (5-1, 1.87.0), 19 its bathroom (5-2; 5-3 from 1.89.0 till the yard, 18, went in 1.92.0) and 20 its living room (5-3; 5-4 from 1.90.0 till 1.92.0); 10 to 13 and 16 are stage 6 (6-1, 6-2, 6-3, 6-A, 6-B); 27, 28, 29 are stage 8 (8, 8-1, 8-2), before the final chapter's 25 and 30
const STAGE_TAG := {1: "1", 6: "1-1", 5: "1-2", 24: "1-3", 2: "2", 21: "2-1", 22: "2-2", 23: "2-N", 3: "3", 7: "3-1", 8: "3-2", 4: "4-1", 14: "4-2", 15: "4-3", 9: "5", 17: "5-1", 19: "5-2", 20: "5-3", 10: "6-1", 11: "6-2", 12: "6-3", 13: "6-A", 16: "6-B", 27: "8", 28: "8-1", 29: "8-2", 25: "최종장1", 30: "최종장2", 26: "옛 최종장2"}   # (26: no stage any more, ST_FIELD; its name for what the coin record and the old times say of it)
const NEXT := {1: [2, 6], 6: [5], 5: [24], 24: [2], 2: [3, 21], 21: [22, 23], 22: [3], 23: [], 3: [4, 7], 7: [8], 8: [4], 4: [14], 14: [15], 15: [9], 9: [10, 17], 17: [19], 19: [20], 20: [], 10: [11], 11: [13, 12], 12: [], 13: [16], 16: [], 27: [28, 29], 28: [], 29: [], 25: [30], 30: []}
## fought from a Vulcan's seat: 최종장1 and 최종장2 (World.airbase, AirRaid, Flak)
static func at_gun(n: int) -> bool: return n == ST_FINAL or n == ST_FINAL2
## stage 4 is the ship, played in three parts on the one ship: 4-1 the airlock, the passage and the long corridor (cleared when
## every robot there is down), 4-2 the bridge at its west end (the gold bee), 4-3 the main hall at its east end (the boss drone
## and its chest). "Stage 4" means all three; 4-1 keeps stage 4's inner number, so a stage 4 cleared before the split is 4-1's
const SHIP := {4: "corr", 14: "bridge", 15: "hall"}
static func ship(n: int) -> String: return str(SHIP.get(n, ""))
## the stage whose place (map, look, tables) a stage is played on: 4-2 and 4-3 are on 4-1's ship
static func map_of(n: int) -> int: return 4 if SHIP.has(n) else n
## the stages of the zombies: no health there but a bite's infection and the antidotes for it, and the dead that get up again
static func undead(n: int) -> bool: return n == 2 or n == ST_WALL or n == ST_GIANT or n == ST_ENDLESS
## (and those of them where you have no health at all: 2-2 has both, health for the giant's blows and the bites' infection, 1.102.0)
static func bodiless(n: int) -> bool: return n == 2 or n == ST_WALL or n == ST_ENDLESS
## stage 6 is the places of the peoples' world: the elves' wood (6-1), the plain where all four peoples meet (6-2), the orcs'
## (6-3, to come) and the demons' two (6-A the road up to their lord's altar, 6-B their caldera, where the battles are fought
## too). "Stage 6" means all of them. No crate there holds a health potion
const REALM := {10: "elf", 11: "plain", 12: "orc", 13: "demon", 16: "demon"}
const SOON := [12]   # named, not made yet (its map is to come): 6-3 on the stage board (1.87.0 kept 5-2 and 5-3 off the board until made: 5-2 made, 1.88.0; 5-3, 1.89.0)
static func realm(n: int) -> String: return str(REALM.get(n, ""))
## the stages there are to play (those only named so far are left out)
static func playable() -> Array: return STAGE_ORDER.filter(func(s): return not SOON.has(s))
## those of them that can be cleared: all but 2-N, which goes on till you fall (1.107.0), and stage 8's war and
## its barracks, where there is nothing to win (1.117.0)
static func clearable() -> Array: return playable().filter(func(s): return not (s in [ST_ENDLESS, ST_KOREA, ST_BARRACKS]))

signal saved   # the save has just been written on the device (the account, Cloud, sends it on)

var save := {}
var settings := {}
# the checks: everything written is kept in memory only, never on this machine's disk (nor its browser storage), so running
# them leaves whoever plays here their own save and settings
var ephemeral := false
var _mem := {}
# inside a stage, what you earned there is only yours once you get out: storage keeps what you came in with
var money_lock = null
var ivory_lock = null
var own_lock = null

static func save0() -> Dictionary:
	return {"v": 4, "money": 0, "cleared": [], "best": {}, "loadout": ["pistol", null, null, null, null, null, null], "rented": [], "owned": [], "items": {"helmet": 0, "vest": 0, "jet": 0, "ivory": 0}, "custom": {},
		"rec": {}, "raid": RaidLoot.blank(), "law": Law.blank(), "flak": Battery.blank(), "mite": "", "runs": ""}   # (rec: the records in their order, 1.93.0: rec_add; 6-A's spoils: the materials, coins, relics, looks and titles; law: stage 6's law, 1.101.0; and how 4-3's 응애 was left, "spared"
		# or "killed", for it to come back elsewhere one day: neither in the save code. The toy room's order, toys, is not
		# here: fix_save puts it in, from what a save of 1.75.0 or before held if it is one, so a save laid over this keeps it)

## the web: whether the page's main pointer is a finger (CSS `pointer: coarse`: a phone's, a tablet's). A computer whose main
## pointer is a mouse or a touchpad is a computer even with a touch screen too, a touch-screen laptop (1.71.0, the owner's:
## a device used mostly with a mouse is a computer; README has the words, not here: the hand font checks every Korean letter
## in the scripts); until 1.70.0 any touch screen counted ('ontouchstart' and navigator.maxTouchPoints).
## A finger on that laptop's screen still turns the fight's controls to touch, and a key or the mouse turns them back (Main)
const WEB_TOUCH := "(function(){try{return !!(window.matchMedia && matchMedia('(pointer: coarse)').matches)}catch(e){return false}})()"
static func web_touch() -> bool:
	return OS.has_feature("web") and bool(JavaScriptBridge.eval(WEB_TOUCH))

func _ready() -> void:
	var touch: bool = OS.has_feature("mobile") or web_touch()
	# the Android app, or a tablet's browser: 이지모드 alone (1.70.0, the owner's)
	easy_only = OS.has_feature("mobile") or (OS.has_feature("web") and touch and tablet(float(JavaScriptBridge.eval("Math.min(screen.width || 0, screen.height || 0)"))))
	settings = settings0(touch)
	if OS.has_feature("web"): settings.motionLess = bool(JavaScriptBridge.eval(WEB_CALM))   # (움직임 줄이기 from the browser's own setting, until it is set here)
	var d0 := settings.duplicate(true)
	var s = _read("settings")
	if s is Dictionary: settings.merge(s, true)
	fix_settings(d0)
	if not bool(settings.get("dev", false)) and bool(settings.get("god", false)): settings.god = false; persist_settings()   # (무적 is never on as the game starts: 1.70.0)
	load_save()

## the save read from storage and brought into shape, as the game starts (the checks read it again). A save that cannot be
## read (cut off, edited by hand): its last good copy (save.bak, _write) in its place, and the 초기화면 says so (restored); with
## no copy either, the broken one is kept aside as save.broken, never written over unseen
func load_save() -> void:
	restored = ""; save = save0()
	var txt := _read_text("save"); var d = JSON.parse_string(txt) if txt != "" else null
	if not (d is Dictionary) and (txt != "" or _read_text("save.bak") != ""):
		var b = _read("save.bak")
		if txt != "": _put("save.broken", txt)
		if b is Dictionary: d = b; restored = "backup"
		else: restored = "lost"
	if d is Dictionary: save.merge(d, true)
	fix_save()
	if align(): persist()   # (the mode to play's progress at the top: the Android app's and a tablet's 이지모드, whatever was played last elsewhere)

## the settings a new player starts with (touch: a phone or a touch screen). autoFire: the touch screen's auto-fire switch
## until the modes came (1.68.0); now only what decides the mode of one who has never chosen one (wanted()). easyAuto and
## easyCorpse (1.70.0, the owner's): 이지모드's two switches, auto-fire (the Android app's and a tablet's only: elsewhere it is
## always on in 이지모드) and the zombie corpse shot, both on to begin with (main.apply_settings). hpNum: the number of health left over whoever you hit (HpBar.shows_number, 상세 옵션):
## "all" over everyone's bar as it always was, "boss" over the boss-class' only, "off" over nobody's. palAi (1.85.0, the owner's):
## what 응애 at your side is to do, "coop" (협동), "free" (자율) or "stow" (수납: put away, (다음 버전)) (MitePal). shopCur (1.86.0): the coin shop's money, "KRW" (won: a card,
## an easy payment) or "USD" (dollars: PayPal), "" till chosen (then won on a Korean device, dollars elsewhere: Ui.shop_cur).
## view3 (1.95.0, the owner's): 3인칭, the fight seen from behind you (View3), off to begin with; hero: whose body that is, the
## "man"'s or the "woman"'s (HeroArt.KINDS). tryRace (1.107.0): developer mode's, the people whose reward is tried (Law.tried);
## wings: whether 악마의 날개 are switched on (Wings), whisper: which of 악마의 속삭임's three ways it goes, "ball", "all" or "stop" (Whisper)
static func settings0(touch: bool) -> Dictionary:
	return {"sens": 1.0, "vol": 0.7, "music": 0.7, "autoFire": touch, "easyAuto": true, "easyCorpse": true, "gfx": "auto", "fps": false, "dev": false, "god": false, "cross": "cross", "crossColor": "ece6d8", "adsColor": "ff4b3a", "mailTo": "", "hpNum": "all",
		"sfx": 1.0, "shake": 1.0, "flashLess": false, "motionLess": false, "adsToggle": false, "runToggle": false, "full": false, "seen": {},
		"coinDev": "", "coinTold": 0, "coopName": "", "palAi": "coop", "shopCur": "", "view3": false, "hero": "man", "tryRace": "", "wings": true, "whisper": "ball",
		"vsync": "on", "fpsCap": "0", "draw": "auto"}   # (these three a computer's own game's, 1.105.0: Main._apply_pace, Renderer)

## 1.74.0 (the skill game-detail-bar's settings, 9a and 9d): sfx, the sounds' own level under 음량 (음악 the music's: the two
## apart); shake, how much of the view's shaking is kept (0 to 1); flashLess, the flashes toned down (the muzzle's light, the
## screen's red edge, the white of a blast); motionLess, the motion (the view's kicks and zoom punches, the gun's sway, the
## windows' overshoot), from the browser's own setting on the web (WEB_CALM) until it is set here; adsToggle and runToggle,
## the right button and Shift as switches rather than held (a computer's); full, the whole screen (a computer's, F11 too); seen,
## the first-time things shown once to a player (Coach: a card, a prompt), kept with the settings, not the save
const WEB_CALM := "(function(){try{return !!(window.matchMedia && matchMedia('(prefers-reduced-motion: reduce)').matches)}catch(e){return false}})()"
## what a setting may be: a number's range, a choice's names (Ui.GFX, Ui.CROSS and Ui.HP_NUM have them, the checks keep them
## in step); a switch is true or false, a colour six hex digits
const RANGES := {"sens": [0.2, 3.0], "vol": [0.0, 1.0], "music": [0.0, 1.0], "sfx": [0.0, 1.0], "shake": [0.0, 1.0]}
const CHOICES := {"gfx": ["auto", "fast", "low", "medium", "good", "great", "high"], "cross": ["cross", "circle", "big", "dot"], "hpNum": ["all", "boss", "off"], "palAi": ["coop", "free", "stow"], "shopCur": ["", "KRW", "USD"], "hero": ["man", "woman"], "whisper": ["ball", "all", "stop"],
	"vsync": ["on", "off", "adaptive"], "fpsCap": ["0", "30", "60", "75", "120", "144", "165", "240"], "draw": ["auto", "fine", "light"]}
## the settings as they were read brought into shape (a file edited by hand, an older version's, another device's): anything
## out of its range or not what it may be is what a new player starts with (d0), never left to break the game later
func fix_settings(d0: Dictionary) -> void:
	for k in d0:
		var v = settings.get(k); var v0 = d0[k]
		if RANGES.has(k): settings[k] = clampf(float(v), RANGES[k][0], RANGES[k][1]) if (v is float or v is int) and is_finite(float(v)) else v0
		elif CHOICES.has(k): settings[k] = v if (v is String and (CHOICES[k] as Array).has(v)) else v0
		elif k == "crossColor" or k == "adsColor": settings[k] = v if (v is String and (v as String).length() == 6 and (v as String).is_valid_hex_number()) else v0
		elif v0 is bool: settings[k] = bool(v) if (v is bool or v is float or v is int) else v0
		elif v0 is int: settings[k] = clampi(int(v), 0, 1 << 30) if (v is float or v is int) and is_finite(float(v)) else v0
		elif k == "coinDev": settings[k] = v if (v is String and (v as String).length() <= 24 and (v as String).is_valid_hex_number()) else v0
		elif v0 is String: settings[k] = v if v is String else v0
		elif v0 is Dictionary:
			var o := {}
			if v is Dictionary:
				for n in v:
					if n is String and v[n] is bool: o[n] = v[n]
			settings[k] = o

## where the computer's quality ladder last settled; -1 when never. The browser game keeps it as yard07.gfxlvl, one of its
## five levels, as this port did until 1.71.1; the ladder's eight steps since are kept as gfxlevel, and a level of the five
## from before is read as the same step of the eight (낮음, 보통, 높음, 매우 높음, 최고)
const LEVEL_OF_FIVE := [0, 1, 2, 6, 7]
func level_saved() -> int:
	var v = _read("gfxlevel")
	if v is float or v is int: return int(v)
	v = _read("gfxlvl")
	return LEVEL_OF_FIVE[clampi(int(v), 0, 4)] if (v is float or v is int) else -1
func save_level(l: int) -> void:
	_write("gfxlevel", l)
## the ladder's ceiling (1.71.1, World.gfx_cap): the highest step 자동 climbs to, below one that did not hold, and how many
## times in a row that one has not; [-1, 0] while none has failed
func cap_saved() -> Array:
	var v = _read("gfxcap")
	if not (v is Dictionary and (v.get("cap") is float or v.get("cap") is int)): return [-1, 0]
	var f = v.get("fails", 1)
	return [int(v.cap), int(f) if (f is float or f is int) else 1]
func save_cap(cap: int, fails: int) -> void:
	_write("gfxcap", {"cap": cap, "fails": fails})
## how far below 낮음 the picture was last drawn on this computer (1.105.0, World.gfx_under)
func under_saved() -> int:
	var v = _read("gfxunder")
	return maxi(int(v), 0) if (v is float or v is int) else 0
func save_under(u: int) -> void:
	if u != under_saved(): _write("gfxunder", u)

func _read(key: String):
	var text := _read_text(key)
	return JSON.parse_string(text) if text != "" else null
func _read_text(key: String) -> String:
	if ephemeral: return str(_mem.get(key, ""))
	if OS.has_feature("web"): return str(JavaScriptBridge.eval("(function(){try{return localStorage.getItem('yarr07.godot.%s')||''}catch(e){return ''}})()" % key))
	if FileAccess.file_exists("user://%s.json" % key): return FileAccess.get_file_as_string("user://%s.json" % key)
	return ""

## storage that refuses what is written (a private window's, a full one's, a folder that cannot be written): progress is not
## being kept, and the screens say so (Ui on the menus, Hud in a fight) until a write goes through again (1.74.0, the skill's
## "storage can fail"). refuse: the checks' storage that takes nothing. restored: the save could not be read as the game began,
## "backup" when its last good copy was read instead, "lost" when there was none (the 초기화면 says which, once)
signal storage_failed(failing: bool)
var failing := false
var refuse := false
var restored := ""

## a key written (1.74.0): on a computer and the phone app into a file beside it, then put in its place, so that a write cut off
## (the power, the app killed) leaves the old one whole; the save's last good copy kept as save.bak before it is replaced. The
## web keeps the copy in a key of its own. false: the storage refused it
func _write(key: String, value) -> bool:
	var text := JSON.stringify(value)
	if key == "save":
		var old := _read_text(key)
		if old != "" and old != text and JSON.parse_string(old) is Dictionary: _put("save.bak", old)
	var ok := _put(key, text)
	if ok == failing:   # (the storage began refusing, or took a write again)
		failing = not ok; storage_failed.emit(failing)
	return ok
func _put(key: String, text: String) -> bool:
	if refuse: return false
	if ephemeral: _mem[key] = text; return true
	if OS.has_feature("web"): return bool(JavaScriptBridge.eval("(function(){try{localStorage.setItem('yarr07.godot.%s', %s);return true}catch(e){return false}})()" % [key, JSON.stringify(text)]))
	var path := "user://%s.json" % key; var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null: return false
	f.store_string(text); var good := f.get_error() == OK; f.close()
	return good and DirAccess.rename_absolute(tmp, path) == OK

## bring a save into shape: 7 slots, one slot per gun, known guns and stages only, whole numbers
func fix_save() -> void:
	var lo: Array = save.loadout if save.get("loadout") is Array else []
	var out := []
	for i in 7:
		var id = lo[i] if i < lo.size() else null
		out.push_back(id if (id is String and Weapons.LIST.has(id) and not out.has(id)) else null)
	save.loadout = out
	for k in ["rented", "owned"]:
		var u := []
		for id in (save[k] if save.get(k) is Array else []):
			if id is String and Weapons.LIST.has(id) and id != "pistol" and not u.has(id): u.push_back(id)
		save[k] = u
	var cl := []
	for n in (save.cleared if save.get("cleared") is Array else []):
		if STAGE_ORDER.has(int(n)) and not cl.has(int(n)) and int(n) != ST_ENDLESS: cl.push_back(int(n))
	# (1.87.0) a stage the 1.81.0 phone app does not know (5-1 on, and 2-1 and 2-2: 1.102.0, and 1-3: 1.107.0, 최종장1: 1.110.0; and 8: 1.117.0) is dropped from 'cleared' when that app loads the account's
	# save, and could go back up so; its time in 'best', which that app keeps as it is, says it was cleared
	var bt: Dictionary = save.best if save.get("best") is Dictionary else {}
	for n in [ST_TOY_KITCHEN, ST_TOY_BATH, ST_TOY_LIVING, ST_WALL, ST_GIANT, ST_DUEL, ST_FINAL, ST_FINAL2, ST_KOREA, ST_PALACE]:
		if STAGE_ORDER.has(n) and not cl.has(n) and bt.has("t%d" % n): cl.push_back(n)
	cl.sort(); save.cleared = cl
	var it: Dictionary = save.items if save.get("items") is Dictionary else {}
	save.items = {"helmet": 1 if int(it.get("helmet", 0)) else 0, "vest": clampi(int(it.get("vest", 0)), 0, 10), "jet": 1 if int(it.get("jet", 0)) else 0, "ivory": clampi(int(it.get("ivory", 0)), 0, 63)}
	save.money = maxi(0, int(save.get("money", 0)))
	if not (save.get("best") is Dictionary): save.best = {}
	var cu := {}
	if save.get("custom") is Dictionary:
		for id in save.custom:
			if Weapons.LIST.has(id) and save.custom[id] is Dictionary: cu[id] = save.custom[id]
	save.custom = cu
	for id in cu.keys(): cu[id] = Custom.built(id)   # only parts that fit the gun
	# the toy room's nine toy guns in the order you put them in 무기 편성 (keys 1-9; 1.76.0: their own, apart from the weapon
	# layout); not in the save code
	save.toys = toys_of(save); save.erase("toy_order")
	save.raid = RaidLoot.fix(save.get("raid"))   # 6-A's spoils: known things only, nothing below nothing
	save["flak"] = Battery.fix(save.get("flak"))   # 최종장1's guns and men, bought (1.110.0)
	save.erase("asl")   # (how far the old 최종장2 had got, 1.110.0 to 1.119.0: that fight is gone)
	save["law"] = Law.fix(save.get("law"))   # stage 6's law: the people sworn to, what was won with it, what finished runs left (1.101.0)
	var md = save.get("mode", ""); var mt = save.get("mode_t", 0)   # the mode chosen on the 초기화면 and when (wanted())
	save.mode = md if (md is String and MODES.has(md)) else ""; save.mode_t = maxi(0, int(mt)) if (mt is float or mt is int) and save.mode != "" else 0
	# whose progress the save holds at its top, and the other mode's put aside (1.70.0: align). A save from before then has no
	# such mark: what it holds is the mode's chosen last (both modes played on it till then), or never chosen, the mode played here
	var tp = save.get("top", "")
	save.top = tp if (tp is String and MODES.has(tp)) else (save.mode if save.mode != "" else wanted())
	var st := {}
	if save.get("stash") is Dictionary:
		for m in save.stash:
			if m is String and MODES.has(m) and m != save.top and save.stash[m] is Dictionary: st[m] = save.stash[m]
	save.stash = st
	var c_new: bool = not (save.get("coin") is Dictionary and (save.coin.get("d0") is float or save.coin.get("d0") is int))
	save.coin = coin_fix(save.get("coin"), today())   # (the coins: 1.80.0; a save from before has none, and its player gets COIN_START today)
	if c_new: save.coin["t0"] = int(floor(now_unix()))   # (when they began, to the second: the coin history's, 1.91.0)
	_rec_fix()   # (the records, 1.93.0: once whose progress this is and the coins used are known)
	_crew_fix()   # (협동: who was in them)
	if save.has("lent") and not Coop.on():   # (협동: money handed out in a room that is no more, the game having ended in the middle of it: his again)
		var ln = save.lent; save.erase("lent")
		if (ln is int or ln is float) and is_finite(float(ln)): save.money += clampi(int(ln), 0, 1 << 40)
	save["runs"] = runs_text(runs_read(save.get("runs")))   # (2-N's, 1.107.0)
	save.v = 4

## the toy room's nine toy guns in key order (1-9), as you put them in 무기 편성 (1.76.0, the owner's: "무기 편성에서 직접
## 딱총,고무줄개틀링건 등 순서를 조정하고 바꿀 수 있게 해", and the dart pistol no longer fixed on 1): Game.layout in the toy room
func toys() -> Array: return toys_of(save)
## ...those of a save, or of a mode's progress: its own (toys); or, from a save of 1.75.0 or before (toy_order there), the order
## it played with: the weapon layout's guns' toys first, then toy_order's (Toys.order_for). Its own wins where both are (a save
## the old game had a hand in since: what it added there is the old way's, not your order)
static func toys_of(p: Dictionary) -> Array:
	var tk = p.get("toys")
	if Toys.whole(tk): return (tk as Array).duplicate()
	var old = p.get("toy_order")
	return Toys.order_for(p.loadout if p.get("loadout") is Array else [], old if Toys.whole(old) else [])

# ---------------- 이지모드 and 하드모드 (1.68.0, the owner's) ----------------
## The game opens on the 초기화면 (Ui._build_title): 이지모드, 하드모드, 로그인; on the Android app and a tablet (easy_only, 1.70.0,
## the owner's) 게임시작 alone, 이지모드 there being the only mode. 이지모드 is auto-fire and stage 2's zombie corpse shot, 하드모드
## neither (main.apply_settings). The mode chosen goes with the save, so the account carries it to every device (로그인 there goes
## back to it), with when it was chosen: two devices that chose differently are not asked which to keep (Cloud.shape leaves it
## out), the later choice wins (Cloud._mode_merge).
## Each mode has its own progress (1.70.0, the owner's: the records, the stages cleared, the bag's money, the guns, everything the
## save holds but the mode). The save holds the mode in play's at its top, where the game has always read it (save.money,
## save.cleared...), marked whose (top); the other mode's is put aside in it (stash), and the two change places as the mode does
## (align). The account carries the save as it is, both modes' (Cloud.shape compares them mode by mode); a save code, made or
## loaded, and a wipe, the mode in play's alone (SaveCode reads the top; replace_save)
const MODES := ["easy", "hard"]
const MODE_NAME := {"easy": "이지모드", "hard": "하드모드"}
## what in the save is not one mode's progress: the save's form, the mode chosen and when, whose progress is at the top, the
## other's put aside, and the coins (1.80.0: the player's, both modes')
const SHARED := ["v", "mode", "mode_t", "top", "stash", "coin"]   # (coin: the coins, a player's and not a mode's, 1.80.0)
## the Android app, or a tablet's browser (a touch screen whose shorter side is TABLET_SIDE or more, in a page's units): only
## 이지모드 there, its two switches (auto-fire, the corpse shot) its own to turn off (1.70.0, the owner's: the app has bugs yet)
var easy_only := false
const TABLET_SIDE := 600.0
static func tablet(short_side: float) -> bool: return short_side >= TABLET_SIDE
## the mode to play: 이지모드 alone on the Android app and a tablet; elsewhere the one chosen last; never chosen yet, what the game
## did before the modes came (a touch screen with auto-fire on: easy; a computer, or auto-fire turned off: hard)
func wanted() -> String:
	if easy_only: return "easy"
	var m := str(save.get("mode", ""))
	return m if MODES.has(m) else ("easy" if bool(settings.get("autoFire", false)) else "hard")
## the mode in play: the one whose progress is at the top of the save (align brings the wanted one there)
func mode() -> String:
	var t := str(save.get("top", ""))
	return t if MODES.has(t) else wanted()
## a mode chosen on the 초기화면 (the account takes it with the save): its progress comes to the top
func set_mode(m: String) -> void:
	if not MODES.has(m): return
	save.mode = m; save.mode_t = int(Time.get_unix_time_from_system()); align(); persist()
## the wanted mode's progress to the top of the save, the one there put aside: as a mode is chosen, as the game starts, back in
## the 메인메뉴 (main.to_menu), and when the account brings progress or a mode chosen elsewhere (Cloud, at rest only); never under
## a stage in play. true: they changed places
func align() -> bool:
	if away: return false
	var w := wanted(); var t := str(save.get("top", ""))
	if not MODES.has(t): save.top = w; return false   # (a save not marked yet, the checks' own: its progress is the wanted mode's)
	if t == w or money_lock != null or ivory_lock != null or own_lock != null: return false   # (never under a stage in play)
	var st: Dictionary = (save.stash as Dictionary).duplicate() if save.get("stash") is Dictionary else {}   # (a copy: whoever holds the save as it was keeps it whole)
	var there = st.get(w, {})
	st.erase(w); st[t] = progress()
	var nw := save0()
	if there is Dictionary: nw.merge(there, true)
	for k in SHARED:
		if save.has(k): nw[k] = save[k]
		else: nw.erase(k)
	nw.top = w; nw.stash = st
	save = nw; fix_save()
	return true
## a save in place of this mode's progress (a save code loaded, the progress wiped): the other mode's progress and the mode
## chosen stay
func replace_save(d := {}) -> void:
	var keep := {}; var ran := str(save.get("runs", ""))
	for k in SHARED:
		if save.has(k): keep[k] = save[k]
	save = save0(); save.merge(d, true)
	if not d.is_empty() and not d.has("runs"): save["runs"] = ran   # (a save code says nothing of 2-N's runs: those there are stay, 1.107.0)
	for k in SHARED: save.erase(k)
	save.merge(keep, true)
	if not (d.get("rec") is Dictionary):   # (a save code keeps the times alone: the coins they took are not known, 1.93.0)
		save.rec = {}
		if save.best is Dictionary:
			for k in save.best:
				if _rec_key(k) and (save.best[k] is int or save.best[k] is float) and is_finite(float(save.best[k])): save.rec[k] = rec_text([{"c": -1 if rec_coins(k) else 0, "t": int(save.best[k]), "d": 0}])
	fix_save(); persist()
## a save's progress mode by mode, each as the game holds it once loaded: {"easy": {...}, "hard": {...}} (Cloud compares these:
## the mode chosen, and which mode's is at the top, are not progress)
func by_mode(d: Dictionary) -> Dictionary:
	var keep := save
	save = save0(); var j = JSON.parse_string(JSON.stringify(d))
	if j is Dictionary: save.merge(j, true)
	fix_save()
	var top := str(save.top); var st: Dictionary = save.stash; var got := {top: progress()}
	for m in MODES:
		if m == top: continue
		save = save0()
		if st.get(m) is Dictionary: save.merge(st[m], true)
		for k in SHARED: save.erase(k)
		fix_save(); got[m] = progress()
	save = keep
	var out := {}
	for m in MODES: _rec_alike(got[m]); out[m] = got[m]
	return out
## the mode in play's progress: everything in the save but what the modes share (SHARED)
func progress() -> Dictionary:
	var p := {}
	for k in save.keys():
		if not SHARED.has(k): p[k] = save[k]
	return p

# ---------------- 협동: in another's game (1.112.0, Coop) ----------------
## The owner's C-35, C-38 (1.118.0) and C-40 (1.119.0): a game is its owner's alone, and so is a bag. In somebody's room you play on a
## copy of his progress (visit), of which nothing is written here nor goes to the account, with what is your own: your money and your
## coins, your guns, as you have fitted them out, painted them and laid them out ("팀원들은 총도 자기데이터에서 가져오게된다"), stage 5's
## toys in your order, your armour and what you have rented (BAG). What you spend there is gone from your own game, what you buy, are
## handed or change about your guns there is yours, and as you leave you have your own progress back as it was (come_home). A gun out of a
## boss's chest is the host's, as the stage is: in your hands till it is over, never among yours (Game.open_chest). The bag is written into
## your own save each time it changes (stored), so a computer that dies in the middle loses nothing. (Until 1.117.0 you had there what
## the host had handed you, and what was left of it went back to him: the owner has taken that back. Until 1.118.0 you had his guns)
var away := false
var home := {}
var _own_set := {}
const GUESTS := ["mode", "top", "cleared", "law", "best", "flak", "raid"]   # what of the host's progress the others play on
const BAG := ["money", "items", "rented", "owned", "loadout", "custom", "toys"]   # ...and what of their own (the coins, and the money bought, are in the coin record: own)
const STAGE_SET := ["toyMode", "realmMode", "altarMode", "raidDiff"]   # ...and of his settings what a stage goes by
## the player's own save, wherever he plays
func own() -> Dictionary: return home if away else save
func for_guests() -> Dictionary:
	var d := {}
	for k in GUESTS:
		if save.has(k): d[k] = save[k].duplicate(true) if save[k] is Dictionary or save[k] is Array else save[k]
	return d
func visit(d: Dictionary) -> void:
	var was := save
	if not away: home = save; away = true
	var s := save0()
	for k in GUESTS:
		if d.has(k): s[k] = d[k]
	for k in BAG:
		if was.has(k): s[k] = was[k].duplicate(true) if was[k] is Dictionary or was[k] is Array else was[k]
	save = s; fix_save()
## your own save as it is to be kept: as you left it, with the bag as it is now (in a stage: as you came into it)
func _with_bag() -> Dictionary:
	var o := home.duplicate()
	for k in BAG: o[k] = save[k].duplicate(true) if save[k] is Dictionary or save[k] is Array else save[k]
	if money_lock != null: o.money = maxi(0, mini(int(save.money), int(money_lock)))
	if ivory_lock != null: o.items.ivory = maxi(0, mini(int(save.items.ivory), int(ivory_lock)))
	if own_lock != null: o.owned = (save.owned as Array).filter(func(id): return own_lock.has(id)); o.loadout = layout_without(o.loadout, gained())
	return o
func come_home() -> void:
	if not away: return
	save = _with_bag(); home = {}; away = false; money_lock = null; ivory_lock = null; own_lock = null
	for k in _own_set:
		if _own_set[k] == null: settings.erase(k)
		else: settings[k] = _own_set[k]
	_own_set.clear(); align(); persist()   # (a mode chosen on another device meanwhile: Cloud._mode_merge)
func for_stage(_st: int) -> Dictionary:
	var d := {}
	for k in STAGE_SET:
		if settings.has(k): d[k] = settings[k]
	return d
func set_stage(d: Dictionary) -> void:
	if not away: return
	for k in STAGE_SET:
		if not d.has(k): continue
		if not _own_set.has(k): _own_set[k] = settings.get(k)
		settings[k] = d[k]

# ---------------- 코인 (1.80.0, the owner's) ----------------
## A coin carries you on where a fall would end the stage (Game.over: the continue screen, CONT_T s; used, you are on your feet
## where you fell, your health and every gun's magazine and reserve full, poison, bleeding and a bite cured, CONT_SAFE s out of
## harm's way, the enemies round you thrown back and a boss held still; 응애 at your side, fallen, stays fallen). The owner's
## words: "코인은 처음시작할때 모든플레이어에게 5개를 주고, 하루에 1개씩 무료로 제공되. 쌓이는 한계는 없어. 그리고 게임이용자한테
## 1개에 100원에 판매할거야" (sold since 1.86.0 at the owner's later price: 500 won a coin, 3 a dollar. Below, PAID).
## The player's, not a mode's (SHARED): both modes use the same coins. The save keeps not the count but what it comes from, so
## that two devices on one account add up rightly (coin_merge, Cloud._coin_merge): d0, the day (in Korea, UTC+9) the coins
## began, never before COIN_EPOCH, the day they came into the game; use, the coins used on each device, by that device's own
## name (settings.coinDev). The count is COIN_START, and one more for every day since d0, less all used: a day goes by, a coin
## comes, with no limit to how many wait. A clock set ahead lends the coins of days to come, never more: set back, the count
## falls back (never below none) till the days catch up
const COIN_START := 5
const COIN_EPOCH := 20803   # 2026-12-16 in Korea (1.80.0): the first day there were coins
const COIN_DEVS := 16       # devices kept by name in use; past that the fewest are added up under "_"
var clock := Callable()     # (the checks: stand in for the device's clock) func() -> float, seconds since 1970
## a moment's day in Korea, counted from 1970-01-01 (the coins' days begin at midnight there, wherever the device is)
static func kst_day(unix: float) -> int: return int(floor((unix + 9.0 * 3600.0) / 86400.0))
func now_unix() -> float: return float(clock.call()) if clock.is_valid() else Time.get_unix_time_from_system()
func today() -> int: return kst_day(now_unix())
## Coins bought (1.86.0, the owner's: "과금상점 만들어. 코인하나는 원화 500원이고 3개에1달러야.1개,3개,10개,30개,100개 이렇게
## 팔아."; the coin shop, Ui.render_coins, and the server's server/src/shop.js): the account's, as the server says, never this
## device's to write. buy, {order: coins} bought with money; tbuy, bought in a test (the server's test keys: they go when the shop
## goes live). What this device has used of them it counts itself, as use: spent (of buy) and tspent (of tbuy), by device. The
## count is the free coins, as before, and what is left of those bought; a coin used is a free one while there is one, then one
## bought in a test, then one bought. A guest holds none of it (Cloud: signing out, signing in from a guest's save, the account
## deleted), so no coin bought ever goes from one account to another
## Money bought (1.118.0, the owner's C-38: "이제 게임내 원화도 실제 돈으로 살수 있다. 비율은 100대1이고 달러는 코인과 똑같이 1달러에
## 1500원으로치니까 인게임 15만원이다") is kept the same way, in won, apart from what the game earns (save.money, each mode's own):
## cash and tcash as buy and tbuy, cspent and tcspent as spent and tspent. Both modes use the same, as they do the coins (purse, pay)
const PAID := ["buy", "tbuy", "cash", "tcash"]
const USED := ["spent", "tspent", "cspent", "tcspent", "gspent", "wspent"]
const MONEY := ["cash", "tcash", "cspent", "tcspent", "wgot", "wspent", "wgave"]   # (of these, those counted in won)
## What friends hand each other in the 내무반 (1.118.0, the owner's C-38: "내무반에서 팀원과 팀장끼리 자유롭게 코인과 돈을 교환할 수 있다") goes through
## the account's server since 1.120.0 (his C-41: "건네기를 계정 서버가 맡게 고쳐"; server/src/give.js), and is its word, as what was bought is:
## got, coins, and wgot, money, that friends handed over of what a game gives for nothing, less what was handed on of it ({GAVE: how
## many}), used after one's own and before what was bought (gspent and wspent, by device); what they had bought themselves came among what
## is bought here (PAID). Of one's own, what was handed over: the free coins stand among those used (use), under the name GAVE, as if a
## device of that name had used them, so that every game since 1.80.0 counts them as gone; the money earned is wgave, and wdone, how
## much of that is off this progress's save.money already (settle). wdone goes with the progress it was taken off, never joined to another's
const LEDGER := ["buy", "tbuy", "cash", "tcash", "got", "wgot", "wgave"]   # the server's word, all of it (and use's GAVE)
const GAVE := "ace"
## The pockets money and coins come out of, in this order, and what of the record counts each as used
const WON := ["won", "wgot", "tcash", "cash"]
const COIN := ["free", "got", "tbuy", "buy"]
const POCKETS := {"wgot": "wspent", "tcash": "tcspent", "cash": "cspent", "free": "use", "got": "gspent", "tbuy": "tspent", "buy": "spent"}   # (won is save.money itself)
const BUY_KEYS := 128   # orders a record keeps by name (the server sends at most 64); past that the rest added up under "_"
static var _order_re: RegEx
## a coin record brought into shape: d0 a whole day no earlier than COIN_EPOCH (none: day, the day it is made), use whole
## numbers, none below nothing, by devices' names (letters and digits, 24 at most), the fewest past COIN_DEVS added up as "_";
## the coins bought (buy, tbuy) by orders' names (y7 and 24 hex digits, or "_"), and those of them used (spent, tspent) as use,
## each kept only when it holds any (so a record with none is as 1.80.0 wrote it); wdone always beside wgave, 0 too (a save that
## says nothing of it has the server's last put in, for the games that do not know it)
static func coin_fix(c, day: int) -> Dictionary:
	var d0 := day
	if c is Dictionary and (c.get("d0") is float or c.get("d0") is int) and is_finite(float(c.d0)): d0 = int(c.d0)
	var out := {"d0": maxi(d0, COIN_EPOCH), "use": _by_dev(c.get("use") if c is Dictionary else null)}
	for k in PAID:
		var m := _by_order(c.get(k) if c is Dictionary else null, 1 << 40 if MONEY.has(k) else 1 << 20)
		if not m.is_empty(): out[k] = m
	for k in USED + ["got", "wgot", "wgave"]:
		var m := _by_dev(c.get(k) if c is Dictionary else null, 1 << 40 if MONEY.has(k) else 1 << 30)
		if not m.is_empty(): out[k] = m
	if c is Dictionary and (c.get("t0") is float or c.get("t0") is int) and is_finite(float(c.t0)) and kst_day(float(c.t0)) == int(out.d0): out["t0"] = int(c.t0)   # (1.91.0)
	var lg := _log_fix(c.get("log") if c is Dictionary else null)
	if not lg.is_empty(): out["log"] = lg
	var wd = c.get("wdone") if c is Dictionary else null; var off := clampi(int(wd), 0, 1 << 40) if (wd is float or wd is int) and is_finite(float(wd)) else 0
	if off > 0 or out.has("wgave"): out["wdone"] = off
	return out
## coins (or won) by devices' names (use, spent, tspent, cspent...), brought into shape
static func _by_dev(m, most := 1 << 30) -> Dictionary:
	var use := {}
	if m is Dictionary:
		for k in m:
			var v = m[k]
			if k is String and (k as String).length() <= 24 and ((k as String).is_valid_hex_number() or k == "_") and (v is float or v is int) and is_finite(float(v)) and int(v) > 0:
				use[k] = mini(int(v), most)
	if use.size() > COIN_DEVS:   # (the fewest added up, so that the sum stays as it was)
		var ks: Array = use.keys().filter(func(k): return k != "_" and k != GAVE); ks.sort_custom(func(a, b): return int(use[a]) > int(use[b]) or (int(use[a]) == int(use[b]) and str(a) < str(b)))
		var rest := int(use.get("_", 0)); var kept := {}
		if use.has(GAVE): kept[GAVE] = use[GAVE]   # (the server's: never among the rest)
		for i in ks.size():
			if kept.size() < COIN_DEVS - 1: kept[ks[i]] = use[ks[i]]
			else: rest += int(use[ks[i]])
		if rest > 0: kept["_"] = rest
		use = kept
	return use
## coins (or won) by orders' names (buy, tbuy, cash, tcash), brought into shape: past BUY_KEYS, the rest added up under "_" (the
## sum as it was)
static func _by_order(m, most := 1 << 20) -> Dictionary:
	var out := {}
	if not (m is Dictionary): return out
	if _order_re == null: _order_re = RegEx.create_from_string("^y7[0-9a-f]{24}$")
	var rest := 0
	for k in m:
		var v = m[k]
		if not (k is String) or not ((v is float or v is int) and is_finite(float(v)) and int(v) > 0): continue
		if k != "_" and _order_re.search(k) == null: continue
		var n := mini(int(v), most)
		if k == "_" or out.size() >= BUY_KEYS - 1: rest += n
		else: out[k] = n
	if rest > 0: out["_"] = mini(rest, maxi(most, 1 << 30))
	return out
static func _sum(m) -> int:
	var n := 0
	if m is Dictionary:
		for k in m: n += int(m[k])
	return n
## The coin history (1.91.0, the owner's B-86: "코인 내역 볼수있는곳 만들어. 언제 몇시 몇분 몇초에 코인을 샀고 어디스테이지에서 몇시에
## 코인 몇개를 썼고 언제 코인이 매일 들어오는 것때문에 몇시에 들어왔는지"; Ui.render_coinlog): beside how many, when. t0, the second the
## coins began (a record made from 1.91.0 on; one begun before has its day alone, d0), kept only while it falls on d0. log, the coins
## used: each [when (milliseconds since 1970: two used in one second are two), where (the stage's inner number, 0 not known), its kind and mode ("f" free, "t" bought in a
## test, "b" bought; "e" 이지모드, "h" 하드모드)], oldest first, the LOG_KEEP latest kept; two records joined, all of both's, each
## once. A free coin of a day comes at that day's midnight in Korea (no time to keep), and the coins bought are the server's to
## tell, when too (Cloud.orders). An earlier game drops both as it rewrites the record: the server keeps them (server/src/shop.js)
const LOG_KEEP := 100
static func _log_fix(m) -> Array:
	var seen := {}; var out: Array = []
	if not (m is Array): return out
	for e in m:
		if not (e is Array) or (e as Array).size() != 3: continue
		var t = e[0]; var st = e[1]; var km = e[2]
		if not ((t is float or t is int) and is_finite(float(t)) and float(t) > 0.0 and float(t) < 1e14): continue
		if not ((st is float or st is int) and is_finite(float(st)) and int(st) >= 0 and int(st) < 1000): continue
		if not (km is String and (km as String).length() >= 1 and (km as String).length() <= 4 and (km as String).to_lower() == km and (km as String).is_valid_identifier()): continue
		var one := [int(t), int(st), str(km)]; var key := "%d|%d|%s" % one
		if seen.has(key): continue
		seen[key] = true; out.push_back(one)
	out.sort_custom(func(x, y): return x[0] < y[0] or (x[0] == y[0] and (x[1] < y[1] or (x[1] == y[1] and str(x[2]) < str(y[2])))))
	return out.slice(maxi(0, out.size() - LOG_KEEP))
static func coin_used(c: Dictionary) -> int: return _sum(c.use)
## the free coins a record holds on a day (five at first and one a day, less those used)
static func coin_free(c: Dictionary, day: int) -> int: return maxi(0, COIN_START + maxi(0, day - int(c.d0)) - coin_used(c))
## what is left of the coins bought: k "buy" (with money) or "tbuy" (in a test); and so of any pocket the server fills (POCKETS)
static func coin_paid(c: Dictionary, k := "buy") -> int: return maxi(0, _sum(c.get(k)) - _sum(c.get(POCKETS[k])))
## how many coins a record holds on a day: the free ones, those friends handed over and what is left of those bought
static func coin_count(c: Dictionary, day: int) -> int: return coin_free(c, day) + coin_paid(c, "got") + coin_paid(c, "tbuy") + coin_paid(c, "buy")
## of the money handed over, what is not off this progress yet (settle)
static func coin_owed(c: Dictionary) -> int: return maxi(0, _sum(c.get("wgave")) - int(c.get("wdone", 0)))
## how much of the money bought is left (k "cash" or "tcash", as buy and tbuy)
static func coin_cash(c: Dictionary) -> int: return coin_paid(c, "tcash") + coin_paid(c, "cash")
## two records of one player's coins as one (this device's and the account's): the earlier start, and on each device the more
## used. However often it is done, and in whatever order, nothing is counted twice and nothing used is forgotten. The coins
## bought are b's (the account's: the server's word), and of them the more used on each device; b_paid: those used b's too
## (Cloud._lay: another account's progress, or a guest's, in place of this one's: nothing bought goes from one to the other). wdone is
## of the progress that stays: a's, or with b_paid b's (where the account's progress is taken, or a guest's is not the account's yet, it
## is the account's: done_as)
static func coin_merge(a: Dictionary, b: Dictionary, b_paid := false) -> Dictionary:
	var out := {"d0": mini(int(a.d0), int(b.d0)), "use": _most(a.use, b.use)}; var done = (b if b_paid else a).get("wdone")
	if not b_paid:   # (the free ones handed over: the server's word too. b_paid: they stay gone on this device, whoever plays there)
		(out.use as Dictionary).erase(GAVE)
		if (b.use as Dictionary).has(GAVE): out.use[GAVE] = int(b.use[GAVE])
	for k in LEDGER:
		if b.get(k) is Dictionary: out[k] = (b[k] as Dictionary).duplicate()
	for k in USED: out[k] = (b.get(k, {}) as Dictionary).duplicate() if b_paid else _most(a.get(k, {}), b.get(k, {}))
	if done != null: out["wdone"] = done
	# (1.91.0, the coin history) when they began: the earlier of the two that fall on the start kept; the coins used, all of both's,
	# each once (b_paid: of the bought ones used, b's alone, as their counts)
	var t0s: Array = [a.get("t0"), b.get("t0")].filter(func(t): return (t is int or t is float) and kst_day(float(t)) == int(out.d0))
	if not t0s.is_empty(): out["t0"] = int(t0s.min())
	var la: Array = a.get("log", []) if a.get("log") is Array else []
	if b_paid: la = la.filter(func(e): return e is Array and e.size() == 3 and str(e[2]).begins_with("f"))
	out["log"] = la + (b.get("log", []) if b.get("log") is Array else [])
	return coin_fix(out, maxi(int(a.d0), int(b.d0)))
static func _most(x: Dictionary, y: Dictionary) -> Dictionary:
	var o := x.duplicate()
	for k in y: o[k] = maxi(int(o.get(k, 0)), int(y[k]))
	return o
## the record c with the wdone of another: of the progress that is being taken (Cloud)
static func done_as(c: Dictionary, other: Dictionary) -> Dictionary:
	if other.has("wdone"): c["wdone"] = other.wdone
	else: c.erase("wdone")
	return coin_fix(c, int(c.d0))
## ...with the server's part as another has it (an answer overtaken on its way by a later one's: Cloud)
static func led_as(c: Dictionary, other: Dictionary) -> Dictionary:
	for k in LEDGER:
		if other.has(k): c[k] = (other[k] as Dictionary).duplicate()
		else: c.erase(k)
	(c.use as Dictionary).erase(GAVE)
	if (other.use as Dictionary).has(GAVE): c.use[GAVE] = other.use[GAVE]
	return coin_fix(c, int(c.d0))
## a coin record as a guest's (Cloud): nothing bought nor handed over by friends, nor used of it (the account's, both)
static func coin_own(c: Dictionary) -> Dictionary:
	var o := c.duplicate(true)
	for k in LEDGER + USED + ["wdone"]: o.erase(k)
	if o.get("log") is Array:   # (1.91.0: of the coins used, the free ones)
		o["log"] = (o.log as Array).filter(func(e): return e is Array and e.size() == 3 and str(e[2]).begins_with("f"))
		if (o.log as Array).is_empty(): o.erase("log")
	return o
## what of a record is the device's own word (all but the ledger, which is the server's): two records the same in this
## have nothing of the device's for the account (Cloud._push)
static func coin_mine(c, day: int) -> Dictionary:
	var o := coin_fix(c, day)
	for k in LEDGER: o.erase(k)
	(o.use as Dictionary).erase(GAVE); return o
## the player's coin record, wherever he plays
func coin_rec() -> Dictionary: return coin_fix(own().get("coin"), today())
## what is in a pocket now, by a record in shape: what is on its way to a friend is out of it already (held), and of the money earned
## what has been handed over and is not taken off yet
var held := {}   # a hand-over on its way (Coop.give): so much of each pocket
func _in(c: Dictionary, k: String) -> int:
	var n := maxi(0, int(save.money) - coin_owed(c)) if k == "won" else coin_free(c, today()) if k == "free" else coin_paid(c, k)
	return n if held.is_empty() else maxi(0, n - int(held.get(k, 0)))
func _all(c, ks: Array) -> int:
	var n := 0
	for k: String in ks: n += _in(c if c is Dictionary else {}, k)
	return n
## the coins in hand now
func coins() -> int: return _all(coin_rec(), COIN)
## ...of which bought (with money, or in a test), what is left
func coins_bought() -> int: return _all(coin_rec(), ["tbuy", "buy"])
## ...and of those friends handed over
func coins_got() -> int: return _in(coin_rec(), "got")

# ---------------- the money in hand (1.118.0, the owner's C-38) ----------------
## what the game has earned (the mode's: save.money), what friends handed over and what is left of the money bought (both the player's,
## in either mode: coin.wgot, coin.cash). (Asked every frame by the screens: as it stands in the save, which is always in shape)
func purse() -> int: return _all(own().get("coin"), WON)
func cash() -> int: return _all(own().get("coin"), ["tcash", "cash"])
func won_got() -> int: return _all(own().get("coin"), ["wgot"])
## so much out of it, the pockets in their order (WON); false, and nothing taken, with too little. In a stage what you came in with is
## less by as much (money_lock)
func pay(n: int) -> bool:
	if n < 0 or n > purse(): return false
	var c := coin_rec(); var some := false
	for k: String in WON:
		var b := mini(n, _in(c, k)); n -= b
		if b <= 0: continue
		if k != "won": _used(c, k, b); some = true; continue
		save.money -= b
		if money_lock != null: money_lock -= b
	if some: own()["coin"] = coin_fix(c, today())
	persist(); return true
func _used(c: Dictionary, k: String, n: int) -> void:
	var d := coin_dev(); var m: Dictionary = c.get(POCKETS[k], {}); m[d] = int(m.get(d, 0)) + n; c[POCKETS[k]] = m
## money that comes from outside a stage (a refund, ivory sold): yours whatever comes of the stage you are in
func pocket(n: int) -> void:
	save.money += n
	if money_lock != null: money_lock += n
	persist()
## Handing over (Coop.give; the server moves it: server/src/give.js). So much money and so many coins by the pocket each comes out of:
## one's own and what friends handed over first, as far as today has room for it (may: Cloud.give_room), then what was bought, in a test
## only to another who tests; {}: there is not as much that may go. most: the most that may, [won, coins]
func parts(money: int, coin: int, may: Dictionary) -> Dictionary:
	var c := coin_rec(); var out := {}
	for a: Array in [[money, WON, int(may.get("won", 0))], [coin, COIN, int(may.get("coin", 0))]]:
		var n: int = a[0]; var room: int = a[2]
		for i in 4:
			var k: String = a[1][i]; var b := mini(n, _in(c, k))
			if i < 2: b = mini(b, room); room -= b
			elif i == 2 and not bool(may.get("test", false)): b = 0
			if b > 0: out[k] = b; n -= b
		if n > 0: return {}
	return out
func most(may: Dictionary) -> Array:
	var c := coin_rec()
	return [[WON, "won"], [COIN, "coin"]].map(func(a: Array) -> int: return mini(int(may.get(a[1], 0)), _in(c, a[0][0]) + _in(c, a[0][1])) + (_in(c, a[0][2]) if bool(may.get("test", false)) else 0) + _in(c, a[0][3]))
## how much of each pocket is used, for the server to hold against what the save last said
func used() -> Dictionary:
	var c := coin_rec(); var out := {}
	for k: String in POCKETS: out[k] = _sum(c.get(POCKETS[k])) - (int(c.use.get(GAVE, 0)) if k == "free" else 0)
	return out
## the money handed over comes off what this progress has earned, as much as there is (what is short: once there is more). Not under a
## stage, where what was come in with is kept apart: after it. true: some did
func settle() -> bool:
	if money_lock != null: return false
	var c := coin_rec(); var b := mini(coin_owed(c), int(save.money))
	if b <= 0: return false
	save.money -= b; c["wdone"] = int(c.get("wdone", 0)) + b; own()["coin"] = coin_fix(c, today()); persist(); return true
## this device's own name for the coins used on it (made once, kept with the settings, never in the save code)
func coin_dev() -> String:
	var d := str(settings.get("coinDev", ""))
	if d == "": d = Crypto.new().generate_random_bytes(6).hex_encode(); settings.coinDev = d; persist_settings()
	return d
## a coin used (the continue screen's): a free one while there is one, then one a friend handed over, then one bought in a test,
## then one bought. false with none in hand. stage: where (its inner number: Game.stage; 0 not known), for the coin history (1.91.0:
## log; one used in a friend's game says so: "v" after the mode, 1.118.0)
func use_coin(stage := 0) -> bool:
	var c := coin_rec(); var ks := COIN.filter(func(q: String) -> bool: return _in(c, q) > 0)
	if ks.is_empty(): return false
	_used(c, ks[0], 1)
	var lg: Array = c.get("log", []); lg.push_back([int(floor(now_unix() * 1000.0)), maxi(0, stage), {"free": "f", "got": "g", "tbuy": "t", "buy": "b"}[ks[0]] + ("h" if mode() == "hard" else "e") + ("v" if away else "")]); c["log"] = lg
	own()["coin"] = coin_fix(c, today()); persist()
	if away: Coop.spend_coin(stage)   # (협동: the host hears of it: who used how many is written with the clear)
	return true
## The coin history's lines (1.91.0, Ui.render_coinlog), newest first: each {t (when: seconds since 1970), k (what), n (how many:
## more than none came, fewer went), sure (false: t not known to the second, only its day; or not at all, t = OLD_T)}, by k:
## "start", the COIN_START at first (when the record began: t0, else that day's midnight in Korea, not sure); "day", a day's free
## coin, at its midnight in Korea, d0's next day to today (the latest DAY_LINES, the rest as one, not sure); "use", one used
## (from the log: st, the stage's inner number; m "e" 이지모드 or "h" 하드모드; p "f" free, "t" bought in a test, "b" bought);
## "old", the coins used of which no time is kept (used before 1.91.0, or past LOG_KEEP: t OLD_T); "buy", an order paid, and
## "back", one refunded (its coins less those it still holds), from orders (Cloud.orders': o, cur, amount, method, test). Since
## 1.118.0 also: v (of "use"), in a friend's game; "give" and "take", coins handed to a friend or come from one (who: his account, ""
## gone), from gives (Cloud.gives: the server's list, 1.120.0; until then the save kept one), and "gave" and "got", those before the
## list's first; money, in won (w: more than none came, fewer went; n 0): "wgive", "wtake", "wgave" and "wgot" the same, and
## "wbuy" and "wback", bought and refunded; of an order bought for or by somebody else, gift ("to", "from") and who: what went to
## him is none of this player's (n and w 0)
const DAY_LINES := 3660
const OLD_T := -1.0e15
const _K_RANK := {"back": 0, "wback": 1, "use": 2, "old": 3, "give": 4, "wgive": 5, "gave": 6, "wgave": 7, "take": 8, "wtake": 9, "got": 10, "wgot": 11, "buy": 12, "wbuy": 13, "day": 14, "start": 15}   # (of one moment: each its own, so that they always stand alike)
## the coins used, of every pocket (not those handed over)
static func coins_gone(c: Dictionary) -> int:
	return coin_used(c) - int(c.use.get(GAVE, 0)) + _sum(c.get("gspent")) + _sum(c.get("spent")) + _sum(c.get("tspent"))
static func coin_history(c: Dictionary, day: int, orders: Array = [], gives: Dictionary = {}) -> Array:
	var out: Array = []; var d0 := int(c.d0)
	var t0 = c.get("t0")
	var t0_sure: bool = (t0 is int or t0 is float) and kst_day(float(t0)) == d0
	out.push_back({"t": float(t0) if t0_sure else float(d0) * 86400.0 - 9.0 * 3600.0, "k": "start", "n": COIN_START, "sure": t0_sure})
	var first := maxi(d0 + 1, day - DAY_LINES + 1)
	if first > d0 + 1: out.push_back({"t": float(d0 + 1) * 86400.0 - 9.0 * 3600.0, "k": "day", "n": first - (d0 + 1), "sure": false})
	for d in range(first, day + 1): out.push_back({"t": float(d) * 86400.0 - 9.0 * 3600.0, "k": "day", "n": 1, "sure": true})
	var lg := _log_fix(c.get("log"))
	for e: Array in lg:
		var km := str(e[2])
		out.push_back({"t": float(e[0]) / 1000.0, "k": "use", "n": -1, "sure": true, "st": int(e[1]), "m": km.substr(1, 1), "p": km.substr(0, 1), "v": km.ends_with("v")})
	var old := coins_gone(c) - lg.size()
	if old > 0: out.push_back({"t": OLD_T, "k": "old", "n": -old, "sure": false})
	for way: String in ["to", "from"]:   # (what changed hands: each time, and what went or came before the list's first)
		var one := -1 if way == "to" else 1; var ks := ["give", "gave"] if way == "to" else ["take", "got"]
		for q: Array in [["coin", "", "n", "w"], ["won", "w", "w", "n"]]:
			var rest := int(((gives.get("all", {}) as Dictionary).get(way, {}) as Dictionary).get(q[0], 0))
			for e: Dictionary in gives.get("gives", []):
				if str(e.way) != way or int(e[q[0]]) <= 0: continue
				rest -= int(e[q[0]]); out.push_back({"t": float(e.at) / 1000.0, "k": q[1] + ks[0], q[2]: one * int(e[q[0]]), q[3]: 0, "sure": true, "who": str(e.who), "test": bool(e.test)})
			if gives.is_empty(): rest = _sum(c.get(q[1] + "got")) if way == "from" else int((c.use as Dictionary).get(GAVE, 0)) if q[0] == "coin" else _sum(c.get("wgave"))   # (the list not had: as far as the record itself says)
			if rest > 0: out.push_back({"t": OLD_T, "k": q[1] + ks[1], q[2]: one * rest, q[3]: 0, "sure": false, "folded": not gives.is_empty()})
	for r in orders:
		if not (r is Dictionary) or not (r.get("paid") is int or r.get("paid") is float): continue
		var o := {"o": str(r.get("o", "")), "cur": str(r.get("cur", "")), "amount": str(r.get("amount", "")), "method": str(r.get("method", "")), "test": bool(r.get("test", false)), "gift": str(r.get("gift", "")), "who": str(r.get("who", ""))}
		var n := int(r.get("n", 0)); var gone := n - clampi(int(r.get("kept", n)), 0, n); var won_ := str(r.get("kind", "coin")) == "cash"; var mine := 0 if o.gift == "to" else 1; o["all"] = n
		out.push_back(o.merged({"t": float(r.paid), "k": "wbuy" if won_ else "buy", "n": 0 if won_ else n * mine, "w": n * mine if won_ else 0, "sure": true}))
		if str(r.get("state", "")) == "refunded" and gone > 0 and float(r.get("back", -1)) >= 0.0: out.push_back(o.merged({"t": float(r.back), "k": "wback" if won_ else "back", "n": 0 if won_ else -gone * mine, "w": -gone * mine if won_ else 0, "all": gone, "sure": true}))
	out.sort_custom(func(a, b): return float(a.t) > float(b.t) or (float(a.t) == float(b.t) and int(_K_RANK[a.k]) < int(_K_RANK[b.k])))
	return out
## seconds till the next free coin: the next midnight in Korea
func coin_wait() -> int: return maxi(1, (today() + 1) * 86400 - 9 * 3600 - int(floor(now_unix())))

# ---------------- 기록 (1.93.0, the owner's) ----------------
## The owner's C-1: "스테이지 깨면 기록에 가장 적게 쓴 코인으로 하고 코인이 같으면 빨리깬 순으로". A stage's records are its
## clears in that order: the fewest coins used in it first (Game.conts), and of those with as many, the fastest. Until then the
## record was the shortest time alone, which a few coins could buy. rec keeps the REC_KEEP best of each stage, and of each mode
## won, by its record's key ("t1"; a team mode's "t9r"; 6-A's 악몽 "t13n"), the best first; 이지모드 and 하드모드 each their own, as
## all progress. Where no coin can be used (the battles: rec_coins) that is the fastest first, as it was.
## best[key] stays, the first record's time: the whole game asks it whether a thing was won before, and an older game (the 1.81.0
## phone app on the same account) reads it and lowers it. A time in it that none of the records has (an older game's, one from
## before 1.93.0) goes in among them, its coins 0 where surely none was used (_no_coin_in), else not known.
## A record is text, "coins,seconds,day" (the day counted from COIN_EPOCH, in Korea), ";" between them: small, for the account's
## server takes 16 KB of a save, and written alike by every device. "?" for coins not known: such a clear stands after those with
## none and before those with one; no day, a clear from before the days were kept
const REC_KEEP := 5
static func rec_read(v) -> Array:
	var out: Array = []
	if not (v is String): return out
	var num := func(t: String) -> bool: return t.length() <= 7 and t.is_valid_int() and int(t) >= 0
	for one: String in (v as String).split(";", false):
		var p := one.split(",")
		if p.size() < 2 or p.size() > 3 or not (p[0] == "?" or num.call(p[0])) or not num.call(p[1]) or (p.size() == 3 and not num.call(p[2])): continue
		out.push_back({"c": -1 if p[0] == "?" else int(p[0]), "t": int(p[1]), "d": COIN_EPOCH + int(p[2]) if p.size() == 3 else 0})
	out.sort_custom(rec_before)
	return out.slice(0, REC_KEEP)
static func rec_text(L: Array) -> String:
	return ";".join(PackedStringArray(L.map(func(e: Dictionary) -> String:
		return ("?" if int(e.c) < 0 else str(int(e.c))) + "," + str(int(e.t)) + ("," + str(int(e.d) - COIN_EPOCH) if int(e.d) >= COIN_EPOCH else ""))))
## whether a clear stands before another in the records: fewer coins, or as many and faster, or as fast and earlier
static func rec_before(a: Dictionary, b: Dictionary) -> bool:
	var ca := 1 if int(a.c) < 0 else int(a.c) * 2; var cb := 1 if int(b.c) < 0 else int(b.c) * 2   # (not known: between none and one)
	if ca != cb: return ca < cb
	return int(a.t) < int(b.t) or (int(a.t) == int(b.t) and int(a.d) < int(b.d))
## a time's key in best (not a rank's, "r13"), of a stage there is
static func _rec_key(k) -> bool: return k is String and (k as String).begins_with("t") and STAGE_TAG.has((k as String).substr(1).to_int())
## whether coins can be used where a record of this key is made (Game.can_continue): on a stage on your own, not in stage 5's team
## modes, 6-1 on your own (its warriors are its lives) nor the battles
static func rec_coins(key: String) -> bool:
	var n := key.substr(1)
	return n.is_valid_int() and STAGE_TAG.has(int(n)) and (realm(int(n)) == "" or int(n) == ST_ALTAR)
## the records of a stage or a mode, the best first: each {c: the coins used in it (-1 not known), t: its seconds, d: its day in
## Korea (kst_day; 0 not known)}; none where it was never won
func records(key: String) -> Array:
	var b = (save.best as Dictionary).get(key) if save.get("best") is Dictionary else null
	if not ((b is int or b is float) and is_finite(float(b)) and float(b) >= 0.0): return []
	var rc = save.get("rec"); var L := rec_read((rc as Dictionary).get(key) if rc is Dictionary else null); var t := int(b)
	if L.any(func(e: Dictionary) -> bool: return int(e.t) == t): return L
	if not L.is_empty() and t > int(L[0].t): L = []   # (slower than the first of them, as no game leaves it: they are not this save's)
	L.push_back({"c": 0 if _no_coin_in(key) else -1, "t": t, "d": 0}); L.sort_custom(rec_before)
	return L.slice(0, REC_KEEP)
## a stage cleared or a mode won now, with so many coins used in it and in so many seconds, put in its place among the records: its
## place, 0 the best; -1, none of those kept. (As good as one there already, it goes after it: the first to do it stands)
func rec_add(key: String, used: int, secs: int) -> int:
	var L := records(key); var one := {"c": maxi(0, used), "t": maxi(0, secs), "d": today()}; var at := 0
	while at < L.size() and not rec_before(one, L[at]): at += 1
	if at >= REC_KEEP: return -1
	L.insert(at, one); _rec_put(key, L.slice(0, REC_KEEP))
	return at
func _rec_put(key: String, L: Array) -> void:
	if not (save.get("rec") is Dictionary): save.rec = {}
	save.rec[key] = rec_text(L); save.best[key] = int(L[0].t)
## the records brought into shape with the save (fix_save): those of what was won, and best in step with them
func _rec_fix() -> void:
	var out := {}
	for k in save.best.keys():
		if not _rec_key(k): continue
		var L := records(k)
		if not L.is_empty(): out[k] = rec_text(L); save.best[k] = int(L[0].t)
	save.rec = out
# ---------------- 협동의 기록 (1.112.0) ----------------
## The owner's C-35: "클리어한 스테이지에는 누구누구가 각각 코인 몇개를 썼고 총 코인을 몇개 썼고 몇분이 걸렸는지 기록된다". Beside the
## records, who was in each of them that was won together, the host first, and the coins each used: crew, {"who": the names, ";"
## between them; a record's key: "coins,seconds,day|name.coins|name.coins;..."}, a name as its place in who. Kept in step with rec
## (what is no longer among its five goes), and small: the account's server takes 16 KB of a save
const CREW_NAMES := 64
const CREW_IN := 8      # in one clear at the most (the old 최종장2 was won over several evenings, by whoever had been there)
func _crew_read() -> Dictionary:
	var c = save.get("crew"); var out := {}
	if not (c is Dictionary) or not (c.get("who") is String): return out
	var who: PackedStringArray = (c.who as String).split(";")
	for key in c:
		if key == "who" or not (c[key] is String): continue
		var L := []
		for one: String in (c[key] as String).split(";", false):
			var q := one.split("|"); var r := rec_read(q[0]); var them := []
			for i in range(1, mini(q.size(), CREW_IN + 1)):
				var n := q[i].split(".")
				if n.size() == 2 and n[0].is_valid_int() and n[1].is_valid_int() and int(n[0]) >= 0 and int(n[0]) < who.size() and int(n[1]) >= 0 and int(n[1]) < 10000: them.push_back([who[int(n[0])], int(n[1])])
			if r.size() == 1 and not them.is_empty(): L.push_back([r[0], them])
		if not L.is_empty(): out[key] = L
	return out
func _crew_write(all: Dictionary) -> void:
	var who: Array = []; var out := {}
	for key in all:
		var parts := PackedStringArray()
		for one: Array in all[key]:
			var t := rec_text([one[0]]); var ok := true
			for x: Array in one[1]:
				var nm := crew_name(str(x[0]))
				if not who.has(nm):
					if who.size() >= CREW_NAMES: ok = false; break
					who.push_back(nm)
				t += "|%d.%d" % [who.find(nm), int(x[1])]
			if ok: parts.push_back(t)
		if not parts.is_empty(): out[key] = ";".join(parts)
	if out.is_empty(): save.erase("crew"); return
	out["who"] = ";".join(PackedStringArray(who)); save["crew"] = out
static func crew_name(s: String) -> String:
	for c in [";", "|", ",", "."]: s = s.replace(c, " ")
	return Coop.clean(s)
static func _rec_is(a: Dictionary, b: Dictionary) -> bool: return int(a.c) == int(b.c) and int(a.t) == int(b.t) and int(a.d) == int(b.d)
## a clear just put among the records (rec_add): who was in it, [[name, coins], ...]
func crew_put(key: String, used: int, secs: int, them: Array) -> void:
	var all := _crew_read(); var L: Array = all.get(key, []); L.push_back([{"c": maxi(0, used), "t": maxi(0, secs), "d": today()}, them]); all[key] = L
	_crew_write(all); _crew_fix()
## who was in one of a stage's records (records' entry): [[name, coins], ...]; none, won alone
func crew_of(key: String, one: Dictionary) -> Array:
	for x: Array in _crew_read().get(key, []):
		if _rec_is(x[0], one): return x[1]
	return []
func _crew_fix() -> void:
	if not save.has("crew"): return
	var all := _crew_read(); var out := {}
	for key in all:
		if not _rec_key(key): continue
		var R := records(key); var L := []
		for x: Array in all[key]:
			if R.any(func(e: Dictionary) -> bool: return _rec_is(e, x[0])) and not L.any(func(y: Array) -> bool: return _rec_is(y[0], x[0])): L.push_back(x)
		if not L.is_empty(): out[key] = L
	_crew_write(out)

## whether the clears of a stage so far, in the mode in play, surely took no coin: none used at all, or every one used is in the
## history (1.91.0) and none of them there. (Coins used before 1.91.0 have no place kept: with one of those, nobody knows)
func _no_coin_in(key: String) -> bool:
	if not rec_coins(key): return true
	var c := coin_fix(save.get("coin"), today()); var lg: Array = c.get("log", [])
	if coins_gone(c) > lg.size(): return false
	var st := key.substr(1).to_int(); var m := "h" if mode() == "hard" else "e"
	return not lg.any(func(e: Array) -> bool: return (int(e[1]) == st or int(e[1]) == 0) and str(e[2]).ends_with(m))
# ---------------- 2-N's runs (1.107.0) ----------------
## Nobody clears 2-N: how far you held is what is kept, the best REC_KEEP runs of each mode, in a line of the save of their own
## (runs: "waves,coins,killed,seconds,when it began;..."; the 1.81.0 phone app keeps it as it is). The most waves held first;
## as many, the fewest coins (the owner's rule for the records, 1.93.0); and then the most killed
static func runs_read(v) -> Array:
	var out: Array = []
	for part: String in (v as String).split(";", false) if v is String else PackedStringArray():
		var q := part.split(",")
		if q.size() != 5 or not Array(q).all(func(x: String) -> bool: return x.is_valid_int() and int(x) >= 0): continue
		out.push_back({"w": int(q[0]), "c": int(q[1]), "k": int(q[2]), "t": int(q[3]), "s": int(q[4])})
	out.sort_custom(run_before)
	return out.slice(0, REC_KEEP)
static func runs_text(L: Array) -> String: return ";".join(L.map(func(e: Dictionary) -> String: return "%d,%d,%d,%d,%d" % [e.w, e.c, e.k, e.t, e.s]))
static func run_before(a: Dictionary, b: Dictionary) -> bool:
	if int(a.w) != int(b.w): return int(a.w) > int(b.w)
	if int(a.c) != int(b.c): return int(a.c) < int(b.c)
	return int(a.k) > int(b.k) or (int(a.k) == int(b.k) and int(a.s) < int(b.s))
func runs() -> Array: return runs_read(save.get("runs"))
func runs_best() -> int: var L := runs(); return int(L[0].w) if not L.is_empty() else 0
## a run as it stands (s: the second it began, which tells it from the others: put again as it goes on): its place, 0 the best; -1
## not among those kept
func run_put(one: Dictionary) -> int:
	var L := runs().filter(func(e: Dictionary) -> bool: return int(e.s) != int(one.s)); var at := 0
	while at < L.size() and not run_before(one, L[at]): at += 1
	if at >= REC_KEEP: return -1
	L.insert(at, one); save["runs"] = runs_text(L.slice(0, REC_KEEP)); return at

## a mode's progress as it is compared (by_mode): the coins of a clear from before the records kept them as not known, for two
## devices on one account can have made different things of it (_no_coin_in, by what each knew of the coins then), and that alone
## is nothing to ask the player about (Cloud.same)
static func _rec_alike(p: Dictionary) -> void:
	for k in p.rec:
		var L := rec_read(p.rec[k])
		for e: Dictionary in L:
			if int(e.d) == 0: e.c = -1
		L.sort_custom(rec_before); p.rec[k] = rec_text(L); p.best[k] = int(L[0].t)

## the save as it is kept (inside a stage: with what you came in with, not what you have picked up there; in another's game, your
## own, with your bag as it is now: 1.118.0)
func stored() -> Dictionary:
	if away: return _with_bag()
	if money_lock == null and ivory_lock == null and own_lock == null: return save
	var o: Dictionary = save.duplicate(true)
	if money_lock != null: o.money = maxi(0, mini(save.money, money_lock))
	if ivory_lock != null: o.items.ivory = maxi(0, mini(save.items.ivory, ivory_lock))
	if own_lock != null: o.owned = save.owned.filter(func(id): return own_lock.has(id)); o.loadout = layout_without(o.loadout, gained())
	return o

## the guns got inside the stage in play (yours once you are out alive), and a layout with them taken out: the save kept on the
## disk mid-stage, and the stage given up, have no gun you do not own in a slot (1.76.1, the review's A-4). A rented one got
## from a chest keeps its slot, as rented guns do
func gained() -> Array: return [] if own_lock == null else save.owned.filter(func(id): return not own_lock.has(id) and not (save.rented as Array).has(id))
static func layout_without(lo: Array, gone: Array) -> Array: return lo.map(func(id): return null if gone.has(id) else id)

func persist() -> void:
	if _write("save", stored()): saved.emit()

func persist_settings() -> void:
	var s := settings
	if not _own_set.is_empty():
		s = settings.duplicate(true)
		for k in _own_set:
			if _own_set[k] == null: s.erase(k)
			else: s[k] = _own_set[k]
	_write("settings", s)

## invincibility (the 무적 setting): anywhere in developer mode; without it, only in a stage or a mode you have won before (1.51.0,
## the owner's). Game says which as a stage begins (replay_here: the stage, its team mode, 6-A's difficulty or 6-2's people won
## before: what pays nothing again). Without developer mode a run it was on in, at any time (god_run, marked by Game.update),
## keeps no record (best times, 6-A's ranks) and gives nothing that is won: no new gun from the boss's chest, no 6-A spoils
var replay_here := false
var god_run := false
func god() -> bool: return not Coop.on() and bool(settings.get("god", false)) and (bool(settings.get("dev", false)) or replay_here)
func god_no_record() -> bool: return god() and not bool(settings.get("dev", false))
func no_record() -> bool: return god_run or god_no_record()
## a stage cleared or a mode won, any (the 무적 switch is offered outside developer mode then)
func won_any() -> bool: return not (save.get("cleared", []) as Array).is_empty() or not (save.get("best", {}) as Dictionary).is_empty()

## the five main stages (1, 2, 3, 4 and 5) are open from the start; a side stage opens once the one before it on its branch is
## cleared: 1-1 after 1, 1-2 after 1-1, 1-3 after 1-2, 3-1 after 3, 3-2 after 3-1. New side stages follow the same rule. Developer mode opens
## them all, and a stage once cleared stays open (every stage used to be open from the start). NEXT only says which stages follow
## on the stage tree
const NEEDS := {6: 1, 5: 6, 24: 5, 21: 2, 22: 21, 23: 21, 7: 3, 8: 7, 14: 4, 15: 14, 11: 10, 12: 11, 13: 11, 16: 13, 17: 9, 19: 17, 20: 19, 30: 25}   # (stages 4 and 6: the first part open as a main stage is, each of the rest after the one before; 5-1 after the room, 1.87.0; 5-2 (the bathroom) after 5-1 and 5-3 (the living room) after 5-2, 1.92.0, when the yard went)
const PAY := 2   # every way of earning pays twice what the browser game pays (kills, bosses, ivory, stage 5's team modes): the owner's rule
func stage_open(n: int) -> bool:
	if not STAGE_ORDER.has(n) or SOON.has(n): return false
	if bool(settings.get("dev", false)) or not NEEDS.has(n): return true
	var cl: Array = save.get("cleared", [])
	return cl.has(NEEDS[n]) or cl.has(n)

func next_stages(n: int) -> Array:
	return (NEXT.get(n, []) as Array).filter(func(s): return stage_open(s))

## which guns you may carry this stage: the pistol, guns you own for good, what you rented, or everything in developer mode
func gun_available(id: String, bonus := []) -> bool:
	return id == "pistol" or settings.dev or save.owned.has(id) or save.rented.has(id) or bonus.has(id)

static func won(n) -> String:
	var s := str(int(n)); var out := ""
	while s.length() > 3: out = "," + s.substr(s.length() - 3) + out; s = s.substr(0, s.length() - 3)
	return s + out + "원"

static func fmt_time(sec: float) -> String:
	return "%d:%02d" % [int(sec) / 60, int(sec) % 60]

## the ISO 6346 container code with its real check digit, as on the result sheet
static func iso_code(owner: String, serial: int) -> String:
	var val := {}; var v := 10
	for ch in "ABCDEFGHIJKLMNOPQRSTUVWXYZ":
		if v % 11 == 0: v += 1
		val[ch] = v; v += 1
	for d in 10: val[str(d)] = d
	var body := owner + "U" + ("%06d" % serial); var sum := 0
	for i in 10: sum += val[body[i]] * (1 << i)
	return owner + "U " + body.substr(4) + " " + str((sum % 11) % 10)
