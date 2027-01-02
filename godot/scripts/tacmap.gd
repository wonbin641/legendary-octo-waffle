class_name TacMap
extends RefCounted
## The tactical map (src/08e_map.js): the stage from above, the enemies, the drop point and where you face. One drawing serves the
## briefing (where 1-2's drop point is picked) and the map screen opened with M, the pause's map button or the touch map button.
## Sizes follow the browser game: what it drew into its 1024-pixel base picture scales with the map, the markers with a 600-pixel unit.

const PAD := 4.0
const THEME := {
	1: {"bg": "1d2230", "grid": [236, 230, 216, 0.06], "block": "59606e", "blockHi": "7a8292", "wall": "8a8f99", "label": "컨테이너 부두"},
	6: {"bg": "1e2330", "grid": [236, 230, 216, 0.06], "block": "5a5f6c", "blockHi": "7b8190", "wall": "8a8f99", "label": "헬멧 부두"},
	5: {"bg": "20222e", "grid": [236, 230, 216, 0.06], "block": "5c6170", "blockHi": "7c8294", "wall": "8a8f99", "label": "무장 부두"},
	24: {"bg": "1e202c", "grid": [236, 230, 216, 0.06], "block": "5c6170", "blockHi": "7c8294", "wall": "8a8f99", "label": "결투 부두"},   # (1-3, 1.107.0: drawn from nearer, only the ring and what shuts it in)
	4: {"bg": "1c130c", "grid": [255, 205, 130, 0.07], "block": "5a4028", "blockHi": "8a6636", "wall": "c8922e", "label": "우주선"},   # (1.107.0: its gold and brown; blue until then)
	2: {"bg": "1a2118", "grid": [200, 236, 200, 0.06], "block": "6b5741", "blockHi": "7f6a50", "wall": "4a3a28", "label": "불타는 마을"},
	21: {"bg": "3a3526", "grid": [240, 232, 210, 0.06], "block": "6f6a5c", "blockHi": "8b8676", "wall": "c2c4bd", "label": "최후의 방벽"},   # (2-1, 1.102.0: the field's dry earth, the wall's concrete)
	23: {"bg": "35291f", "grid": [245, 220, 190, 0.06], "block": "6e6151", "blockHi": "8a7a66", "wall": "c4b8a6", "label": "방벽과 마당"},   # (2-N, 1.107.0: the same ground at dusk)
	25: {"bg": "46503a", "grid": [235, 240, 220, 0.05], "block": "6d7178", "blockHi": "959aa1", "wall": "c4c8c4", "label": "강릉 공군 기지"},   # (최종장1, 1.110.0: the field's grass; drawn by BaseMap)
	30: {"bg": "16303d", "grid": [235, 240, 220, 0.05], "block": "6d7178", "blockHi": "959aa1", "wall": "c4c8c4", "label": "강릉 앞바다"},   # (최종장2, 1.121.0: the sea by night; drawn by CoastMap)
	26: {"bg": "46503a", "grid": [235, 240, 220, 0.05], "block": "6d7178", "blockHi": "959aa1", "wall": "c4c8c4", "label": "강릉 공군 기지"},   # (Store.ST_FIELD, 1.110.0: the same base on foot; drawn by FieldMap)
	22: {"bg": "20262b", "grid": [215, 230, 240, 0.06], "block": "565c60", "blockHi": "7d8488", "wall": "a5acaf", "label": "폐허 도시"},   # (2-2, 1.102.0: the wet street, the broken concrete)
	3: {"bg": "2a3138", "grid": [200, 230, 235, 0.08], "block": "55606a", "blockHi": "76828c", "wall": "9aa6ae", "label": "동물 연구소"},
	8: {"bg": "262d36", "grid": [200, 220, 240, 0.08], "block": "525d68", "blockHi": "73808b", "wall": "96a2ad", "label": "차례 연구소"},
	7: {"bg": "3b3a24", "grid": [240, 230, 190, 0.07], "block": "857560", "blockHi": "9a8a70", "wall": "6a5a3a", "label": "사파리 감시탑"},
	# stage 5 is the Godot version's own: a wooden floor, the furniture lighter the higher its top
	9: {"bg": "2e261f", "grid": [255, 235, 205, 0.06], "block": "6f5d49", "blockHi": "9b8466", "wall": "c9b48f", "label": "장난감 방"},
	17: {"bg": "262a2e", "grid": [225, 240, 255, 0.06], "block": "5f6872", "blockHi": "8d98a4", "wall": "c4ccd4", "label": "주방"},
	19: {"bg": "1f282c", "grid": [215, 240, 250, 0.06], "block": "5a6b72", "blockHi": "8aa3ab", "wall": "cdd8da", "label": "욕실"},   # (1.89.0: the tiles, the grout and the porcelain)
	20: {"bg": "2a2220", "grid": [250, 230, 205, 0.06], "block": "6b5240", "blockHi": "a07a58", "wall": "d8c3a0", "label": "거실"},   # (1.90.0: the walnut, the oak and the plaster at dusk)
	# stage 6-1, the elves' wood: moss, pale marble and silver bark (drawn as two bands, see _draw_strip)
	10: {"bg": "16211f", "grid": [200, 255, 240, 0.06], "block": "6f7f7a", "blockHi": "a9b6b2", "wall": "cfd8d4", "label": "은빛 경계림"},
	# stage 6-2, the plain of the four banners: grass, its stones and walls, the cliffs about it
	11: {"bg": "26331f", "grid": [230, 240, 200, 0.06], "block": "777366", "blockHi": "9a968a", "wall": "8a7f6a", "label": "네 깃발 평원"},
	# stage 6-A, the road to the fallen tower: the camp's grass, ash, obsidian over the lava (two bands, see _draw_road)
	13: {"bg": "1a1214", "grid": [255, 200, 180, 0.06], "block": "4a4250", "blockHi": "6e6478", "wall": "9a8ea6", "label": "타락한 마탑의 진격로"},
	# stage 6-B, the obsidian altar: the lava's glow, black glass in three rings round the middle (drawn round, see _draw_caldera)
	16: {"bg": "1a0d0c", "grid": [255, 200, 180, 0.05], "block": "3a3442", "blockHi": "5a5266", "wall": "9a8ea6", "label": "심연의 흑요석 제단"},
	28: {"bg": "2c1a1c", "grid": [240, 220, 190, 0.05], "block": "a58a5c", "blockHi": "e0c078", "wall": "d8b25a", "label": "주석궁"},   # (stage 8-1, 1.117.0)
	29: {"bg": "2b2f26", "grid": [236, 230, 216, 0.05], "block": "8a7350", "blockHi": "b59a6c", "wall": "c9c2ae", "label": "내무반"},   # (stage 8-2)
	27: {"bg": "16283c", "grid": [236, 230, 216, 0.05], "block": "c9ced2", "blockHi": "ffffff", "wall": "8a9aa8", "label": "한반도 전쟁"},   # (stage 8, 1.117.0: under all of it the land from above, KoreaArt.picture)
}
## what each dot colour means, per stage; the legend under the map is built from the same table
const KINDS := {
	26: [],   # (nobody there: Store.ST_FIELD)
	1: [["thug", "ff5260", "조직원"]],
	5: [["thug", "ff5260", "총 · 수류탄 · 화염"], ["dagger", "ff9a3a", "단검"], ["bat", "cfd4dc", "야구방망이"], ["bomber", "ffd23a", "자폭맨"]],
	24: [],   # (1-3: nobody there but its boss)
	2: [["zombie", "9be88f", "좀비"]],
	21: [["zombie", "9be88f", "좀비"]],
	28: [["thug", "ff5260", "호위병"]],
	29: [],
	22: [["zombie", "9be88f", "거인을 따르는 좀비"]],
	23: [["zombie", "9be88f", "좀비"]],
	25: BaseMap.KINDS,   # (최종장1, 1.110.0)
	30: CoastMap.KINDS,   # (최종장2, 1.121.0)
	4: [["cctv", "ffd23a", "CCTV 포탑"], ["patrol", "b8ff4a", "격투 순찰 로봇"], ["droneA", "c58bff", "드론"], ["mine", "ff5a3a", "스파이더 마인 (움직일 때만)"], ["mbee", "ff7ad9", "수컷벌 드론 · 화살"], ["midboss", "ffb020", "여왕벌드론 · 4-2의 상대"]],
	6: [["thug", "ff5260", "오토바이 헬멧 조직원"]],
	3: [["cat", "ff7a3a", "치타 · 호랑이 · 숫사자"], ["big", "ffc061", "물소 · 하마 · 코뿔소 · 기린 · 코끼리"], ["prey", "f0ede4", "얼룩말"], ["gorilla", "c58bff", "고릴라 졸개"], ["tame", "5ed6b0", "길들인 동물"]],
	8: [["cat", "ff7a3a", "치타 · 호랑이 · 숫사자"], ["big", "ffc061", "물소 · 하마 · 코뿔소 · 기린 · 코끼리"], ["prey", "f0ede4", "얼룩말"], ["gorilla", "c58bff", "고릴라 졸개"], ["tame", "5ed6b0", "길들인 동물"]],
	7: [["cat", "ff7a3a", "치타 · 호랑이 · 숫사자"], ["big", "ffc061", "물소 · 하마 · 코뿔소 · 기린 · 코끼리"], ["prey", "f0ede4", "얼룩말"], ["gorilla", "c58bff", "로랜드고릴라"], ["tame", "5ed6b0", "길들인 동물"]],
	9: [["soldier", "7fc96b", "플라스틱 군인"], ["figure", "ff7a3a", "액션 피규어"], ["rc", "4f8cff", "태엽·RC 유닛"], ["brick", "ffd23a", "조립 블록 피규어"]],
	# (1.101.0) the kitchen's ten, none of the four either
	17: [["fruit", "ff9a4a", "찍찍이 과일"], ["candybox", "ff6fc0", "사탕통 병정"], ["hangul", "ffd23a", "한글 자석"], ["mugsaucer", "6fa8ff", "설거지 비행접시"], ["panegg", "fff1c0", "달걀 기사"],
		["gummy", "8be04e", "젤리 곰"], ["pepper", "c08f62", "재채기 후추통"], ["icepenguin", "62f0ea", "얼음 펭귄"], ["dipbird", "b98bff", "물 먹는 새"], ["cooker", "ff5260", "압력밥솥 대왕"]],
	19: [["soldier", "7fc96b", "플라스틱 군인"], ["figure", "ff7a3a", "액션 피규어"], ["rc", "4f8cff", "태엽·RC 유닛"], ["brick", "ffd23a", "조립 블록 피규어"]],
	# (1.90.0) the living room's nine, none of the four above: their body colours from the guide, a little lighter on the dark map
	20: [["tumbler", "f07a1e", "오뚝이"], ["jackbox", "f2c230", "깜짝 상자"], ["spintop", "3ec7c0", "배틀 팽이"], ["origami", "9fd3f0", "종이학"], ["nutcracker", "4f7ff0", "호두까기 인형"],
		["marionette", "c08a5a", "꼭두각시 곡예사"], ["ballerina", "f3a6c0", "오르골 발레리나"], ["bubblefrog", "a6e22e", "비눗방울 개구리"], ["matryoshka", "ff5260", "마트료시카 대모"]],
	10: [["elf_ranger", "ff5260", "석궁병"], ["elf_blade", "ff9a3a", "바람검사"], ["elf_sniper", "ffd23a", "저격수 · 나무 위"], ["elf_mage", "ff7ad9", "비전술사"]],
	11: [],   # (6-2 has no foes of the old kinds: its legend is the battle's)
	13: [],   # (6-A: the party and the demons, its legend is the raid's)
	16: [["dm_imp", "ff9a3a", "흑요석 임프 · 날아다님"], ["dm_guard", "ff5260", "악마 경비병"], ["dm_adept", "ff7ad9", "혈월 주술사"], ["dm_sniper", "ffd23a", "유황 저격병 · 회랑과 첨탑"], ["dm_warden", "c58bff", "사슬 감시자 · 정예"]],
}
const MAP_KIND := {"cctv": "cctv", "patrol": "patrol", "droneA": "droneA", "mine": "mine", "mbee": "mbee", "gdrone": "midboss", "mite": "boss", "babymite": "mine"}
const MELEE_KITS := ["saber", "saber2", "bat", "bomber", "dagger"]
const ME := Color("5ed6b0"); const SODIUM := Color("f2a33a"); const CHIP := Color(13 / 255.0, 18 / 255.0, 32 / 255.0, 0.78); const INKC := Color(236 / 255.0, 230 / 255.0, 216 / 255.0, 0.95)

static var COLOR := {}

var game: Game
var cam: Camera3D
var f_mono: Font; var f_bold: Font
var stage := 1                 # the place's stage (Store.map_of: 4-1, 4-2 and 4-3 are drawn as the one ship)
var part := ""                 # on the ship, the part played (Store.SHIP): what is on board, where you start
var H := 68.0; var CX := 0.0; var CZ := 0.0

static func _colors() -> Dictionary:
	if COLOR.is_empty():
		for st in [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 16, 17, 20]:   # (17: the kitchen's ten, 1.101.0; 20: the living room's nine, 1.90.0)
			for k: Array in KINDS[st]: COLOR[k[0]] = Color(str(k[1]))
	return COLOR

static func half_of(st: int) -> float:
	if st == Store.ST_WALL or st == Store.ST_ENDLESS: return 75.0   # (2-1: from your yard to where they all come from)
	if st == Store.ST_GIANT: return Ruins.HALF + 3.5   # (2-2, 1.107.0: all the city, out to the wall it is shut in with)
	if st == Store.ST_DUEL: return 19.0   # (1-3: the ring and the containers round it)
	if st == Store.ST_KOREA: return Korea.NZ * 0.5
	if st == Store.ST_PALACE: return Palace.HALF
	if st == Store.ST_BARRACKS: return 20.0
	if st == Store.ST_ELF: return ElfWood.HALF   # (its map is folded in two: see _draw_strip)
	if st == Store.ST_PLAIN: return BannerPlain.HALF
	if st == Store.ST_ROAD: return DemonRoad.X1   # (folded in two as 6-1's: see _draw_road)
	if st == Store.ST_ALTAR: return (Caldera.BAY_BACK + 1.5) if Realm.picked_altar() == "plain" else Caldera.RIM_R + 2.0   # (the summon battle: out to the niches' back walls)
	return Lab.HALF + 2.0 if (st == 3 or st == 8) else (float(Ship.MAP.h) if st == 4 else (180.0 if st == 7 else (ToyRoom.HALF + 2.0 if Store.is_toy(st) else 68.0)))

func setup(st: int) -> void:
	part = Store.ship(st); st = Store.map_of(st)
	stage = st; H = half_of(st); CX = 0.0; CZ = 0.0
	if st == Store.ST_WALL or st == Store.ST_ENDLESS: CZ = -44.0   # (2-1: the wall low on the map, the field they come across over it)
	if st == Store.ST_KOREA: CX = Korea.X0 + Korea.NX * 0.5; CZ = Korea.Z0 + Korea.NZ * 0.5
	if st == 4: CX = Ship.MAP.cx; CZ = Ship.MAP.cz   # (the ship, the same frame for its three parts: the airlock in the south, the main hall in the north)

## where you start on the ship: 4-1 in the airlock, 4-2 in the corridor by the control room's door, 4-3 in the passage by the hall's
func _lz_letter(lab: bool) -> String: return "문" if lab else (("A" if part == "corr" else "S") if stage == 4 else ("S" if stage in [Store.ST_WALL, Store.ST_GIANT, Store.ST_PALACE, Store.ST_BARRACKS] or stage == Store.ST_ENDLESS or stage == Store.ST_DUEL else "H"))   # (2-1 and 2-2: no helicopter brings you there, 1.102.0; nor into 1-3's ring, 1.107.0)
func _lz_tag(lab: bool) -> String: return "방어 위치" if stage == Store.ST_WALL or stage == Store.ST_ENDLESS else "시작하는 곳" if stage == Store.ST_GIANT or stage == Store.ST_DUEL else "출입문" if lab else ((("에어록" if part == "corr" else "시작하는 곳")) if stage == 4 else "내리는 곳")
## the kinds of enemy this stage has: on the ship only those of the part played
func _kinds() -> Array:
	var ks: Array = KINDS[stage]
	if part == "corr": return ks.filter(func(k): return not (k[0] in ["midboss", "mbee"]))
	if part == "bridge": return ks.filter(func(k): return k[0] in ["midboss", "droneA", "mbee"])   # (the queen and her escort)
	if part == "hall": return ks.filter(func(k): return k[0] == "patrol" or k[0] == "mine")
	return ks.filter(func(k): return k[0] != "mbee")

func title() -> String: return THEME[stage].label

## the ship's: where each part starts, its rooms' names on the map (each at [x, z], the part's own picked out), its doors' marks
const SHIP_LZ := {"corr": "에어록 · 시작하는 곳", "bridge": "시작하는 곳 · 운전실 문 앞 복도", "hall": "시작하는 곳 · 메인홀 문 앞 통로"}
const SHIP_ROOMS := [["복도", 10.0, -65.0, "corr"], ["운전실", 73.5, -51.0, "bridge"], ["통로", 52.0, -92.5, "hall"], ["메인홀", 66.5, -103.6, "hall"]]
const DOOR_SHUT := Color("ff8a3a"); const DOOR_OPEN := Color(94 / 255.0, 214 / 255.0, 176 / 255.0, 0.55)
## stage 5's train tracks as maps draw a railway, a ladder (1.50.0, the owner's): steel rails, wooden sleepers across them.
## The room's toy train on its track in its own colours: the engine red, the wagons blue and green (ToyRoom._train)
const RAIL := Color("d9dee6"); const SLEEPER := Color("b48a5c"); const TRAIN_CARS := ["e63946", "3d7dca", "5fbf8f"]
## 5-1's robot vacuum (1.87.0): its round as a dashed line, the vacuum a charcoal disc with a light rim
const VACUUM := Color("3a3f47"); const VACUUM_PATH := Color(0.85, 0.88, 0.92, 0.55)
const DUCK := Color("f6c623"); const DUCK_BEAK := Color("f07a1c")   # (5-2's rubber duck boat, 1.89.0: its yellow, its beak)
## 5-3's toy airship (1.90.0, the guide's 9.4): its round a dotted loop (dashes 6 long, gaps as long) in the room's wall
## colour on a dark line, its gondola a small ellipse where it is now, cream as its envelope's gores seen from above, edged
## in the wine of the narrow ones between them (LivingArt.WINE_C)
const AIRSHIP_C := Color("eadfc6"); const AIRSHIP_EDGE := Color("6b2335"); const AIRSHIP_DASH := 6.0
const CROWN := Color("e0b040")   # (the matryoshka's pin: her crown's gold; the pressure cooker's too)
const LEAF := Color("5fbf5a")    # (the velcro fruit's: its leaf)
const PIN_INK := Color(13 / 255.0, 18 / 255.0, 32 / 255.0, 0.9)

static func enemy_color(e: Enemies.Foe) -> Color:
	var C := _colors()
	if e.animal: return C["tame" if e.tamed else ("gorilla" if (e.kong and not e.boss) else (str(e.T.get("mode", "")) if str(e.T.get("mode", "")) in ["cat", "prey"] else "big"))]
	if e.robot: return C.get(MAP_KIND.get(e.type, ""), Color("8ec8ff"))
	if e.toy and e.type == "rc" and e.k.has("team"): return Color("c77dff")   # (a team mode's robot of theirs: not in the blue of ours)
	if e.toy or e.folk: return C.get(e.type, Color("ff5260"))
	if e.kit in MELEE_KITS: return C.get(e.kit, Color("ff5260"))   # (one light-saber alone: 1-1's boss, as its other men, 1.107.0)
	return C.get(e.type, Color("ff5260"))

## the square the map takes inside a control: centred across, at the top
static func square(size: Vector2) -> Rect2:
	var s := minf(size.x, size.y); return Rect2(Vector2((size.x - s) / 2.0, 0.0), Vector2(s, s))

## a point on a drawn map back to the ground it shows
func to_world(size: Vector2, p: Vector2) -> Vector2:
	var r := square(size); var k := r.size.x / (2.0 * (H + PAD))
	return Vector2((p.x - r.position.x) / k - H - PAD + CX, (p.y - r.position.y) / k - H - PAD + CZ)

# ---------------- drawing ----------------
## ci is the control being drawn (or anything with the same draw_* calls: the checks count what a map would show)
func draw(ci, size: Vector2) -> void:
	var r := square(size); var S := r.size.x
	if S < 8.0: return
	if stage == Store.ST_ELF: _draw_strip(ci, r); return
	if stage == Store.ST_ROAD: _draw_road(ci, r); return
	if stage == Store.ST_ALTAR: _draw_caldera(ci, r); return
	if stage == Store.ST_FINAL: BaseMap.draw(self, ci, r); return
	if stage == Store.ST_FINAL2: CoastMap.draw(self, ci, r); return
	if stage == Store.ST_FIELD: FieldMap.draw(self, ci, r); return
	var o := r.position; var k := S / (2.0 * (H + PAD)); var kb := S / 1024.0; var u := S / 600.0
	var X := func(x: float) -> float: return o.x + (x - CX + H + PAD) * k
	var Z := func(z: float) -> float: return o.y + (z - CZ + H + PAD) * k
	var T: Dictionary = THEME[stage]; var w: World = game.world
	# the world built is this map's own stage: otherwise nothing of another stage (its tower, its pit, its enemies, its walls)
	# is drawn on it, only the ground's grid
	var live: bool = w != null and Store.map_of(game.stage) == stage
	ci.draw_rect(r, Color(str(T.bg)))
	if stage == Store.ST_KOREA: _korea_land(ci, X, Z, k, u)
	# the ground: the safari's waterhole and tracks, the yard's painted lines, a grid
	if live and stage == 7 and w.safari != null:
		var W := Safari.WATER
		ci.draw_circle(Vector2(X.call(W.x), Z.call(W.z)), W.r * k, Color("4a6a7a")); ci.draw_arc(Vector2(X.call(W.x), Z.call(W.z)), W.r * k, 0, TAU, 64, Color("6a4a30"), 6.0 * k)
		for line: Array in w.safari.roads:
			var pts := PackedVector2Array()
			for p: Vector2 in line: pts.push_back(Vector2(X.call(p.x), Z.call(p.y)))
			ci.draw_polyline(pts, Color(138 / 255.0, 106 / 255.0, 69 / 255.0, 0.9), 6.0 * k)
			for q in pts: ci.draw_circle(q, 3.0 * k, Color(138 / 255.0, 106 / 255.0, 69 / 255.0, 0.9))   # round joins
	if stage in [1, Store.ST_ARMED, 6]:   # the docks: 1, 1-2 and 1-1
		var yl := Color(201 / 255.0, 150 / 255.0, 44 / 255.0, 0.25)
		for z in [-33.0, -11.0, 11.0, 33.0]: ci.draw_rect(Rect2(X.call(-64.0), Z.call(z) - kb, 128.0 * k, 2.0 * kb), yl)
		for x in [-36.0, -12.0, 12.0, 36.0]: ci.draw_rect(Rect2(X.call(x) - kb, Z.call(-64.0), 2.0 * kb, 128.0 * k), yl)
	if stage == Store.ST_DUEL:   # (1-3: those of the yard's lines that run through the ring, and the ring)
		var yl := Color(201 / 255.0, 150 / 255.0, 44 / 255.0, 0.25)
		for q: float in [-1.0, 1.0]: ci.draw_rect(Rect2(X.call(-H), Z.call(q * 11.0) - kb, 2.0 * H * k, 2.0 * kb), yl); ci.draw_rect(Rect2(X.call(q * 12.0) - kb, Z.call(-H), 2.0 * kb, 2.0 * H * k), yl)
		ci.draw_arc(Vector2(X.call(0.0), Z.call(0.0)), DuelRing.ROUND * k, 0.0, TAU, 64, Color(196 / 255.0, 200 / 255.0, 204 / 255.0, 0.75), maxf(1.5, 0.16 * k))
	var g: Array = T.grid; var gc := Color(g[0] / 255.0, g[1] / 255.0, g[2] / 255.0, g[3]); var gw := maxf(1.0, kb)
	var step := 10.0 if (stage == 3 or stage == 8) else (100.0 if stage == Store.ST_PALACE else 5.0 if stage == Store.ST_BARRACKS else 40.0 if stage == 7 or stage == Store.ST_KOREA else 20.0)
	var v := ceilf((CX - H) / step) * step
	while v <= CX + H: ci.draw_line(Vector2(X.call(v), Z.call(CZ - H)), Vector2(X.call(v), Z.call(CZ + H)), gc, gw); v += step
	v = ceilf((CZ - H) / step) * step
	while v <= CZ + H: ci.draw_line(Vector2(X.call(CX - H), Z.call(v)), Vector2(X.call(CX + H), Z.call(v)), gc, gw); v += step
	if live and w.ruins != null: _streets(ci, w.ruins, X, Z, k, u)
	# the ship: the main hall's stepped pit (open from the start), each step a shade darker, the landings picked out, the depths marked
	if live and stage == 4 and w.ship != null and w.ship.pit_open:
		var cx: float = Ship.REACTOR.x; var cz: float = Ship.REACTOR.z
		var rect := func(ax: float, az: float) -> Rect2: return Rect2(X.call(cx - ax), Z.call(cz - az), 2.0 * ax * k, 2.0 * az * k)
		ci.draw_rect(rect.call(Ship.PYR_OX, Ship.PYR_OZ), Color("1b2232"))
		for s2: Dictionary in w.ship.steps:
			var f: float = float(s2.y) / Ship.PYR_BOTTOM
			ci.draw_rect(rect.call(s2.ax, s2.az), Color(94 / 255.0, 200 / 255.0, 1.0, 0.16 - f * 0.06) if s2.land else Color(8 / 255.0, 12 / 255.0, 22 / 255.0, 0.05 + f * 0.04))
		ci.draw_rect(rect.call(w.ship.pyr_bx, w.ship.pyr_bz), Color("0c111c"))
		ci.draw_rect(rect.call(Ship.PYR_OX, Ship.PYR_OZ), Color("e8b040"), false, 2.0 * kb)
		var pc := Color(160 / 255.0, 210 / 255.0, 1.0, 0.85); var fs := maxi(6, roundi(13.0 * kb))
		for s2: Dictionary in w.ship.steps:
			if s2.land: _text(ci, f_mono, "%dm" % roundi(s2.y), X.call(cx), Z.call(cz - float(s2.az) + float(s2.w) / 2.0), fs, pc)
		_text(ci, f_mono, "%dm" % roundi(Ship.PYR_BOTTOM), X.call(cx), Z.call(cz - w.ship.pyr_bz + 2.0), fs, pc)
	# what stands in the way. crates, cage walls, the watchtower and doors are drawn live; ceilings and lintels are overhead
	var toy := Store.is_toy(stage); var list: Array = Phys.colliders if live else []
	var track := toy_track(); var cars: Array = []   # (what moves round its track: the train's cars, 5-1's vacuum)
	if not track.is_empty():
		for c: Dictionary in w.toy.train.cars:
			cars.push_back(c.b)
			if c.has("b2"): cars.push_back(c.b2)
			if stage == Store.ST_TOY_LIVING: cars.append_array(c.get("boxes", []))   # (5-3's airship, all of it: its ellipse below, not its eight boxes as furniture)
	if toy:   # the toy room: the floor and the room's walls left out, the furniture in the order of its height so the tops show
		list = list.filter(func(b: Phys.Box) -> bool: return b.maxy > 0.05 and b.maxy - b.miny <= 30.0 and not cars.has(b) and not RuneTower.is_it(b))   # (the train's cars: on their track, below)
		list.sort_custom(func(a: Phys.Box, b: Phys.Box) -> bool: return a.maxy < b.maxy)
	for b: Phys.Box in list:
		if b.kind == "wood" and b.ref != null: continue
		if not toy and (b.grate or b.tower or b.door or b.step or b.miny > (3.0 if b.fine == null else 1.0)): continue   # (a broken crane's legs: their feet, not the bends over them, 1.121.0)
		var bw := b.maxx - b.minx; var bd := b.maxz - b.minz
		if bw * bd < 0.5: continue
		var col: String = T.blockHi if b.maxy > 5.0 or b.fine != null else T.block
		if toy: col = T.wall if b.maxy > 12.0 else col
		elif b.maxy >= 10.0 and (bw > 40.0 or bd > 40.0): col = T.wall   # the perimeter
		var br := Rect2(X.call(b.minx), Z.call(b.minz), maxf(1.5 * kb, bw * k), maxf(1.5 * kb, bd * k))
		if stage == Store.ST_WALL or stage == Store.ST_ENDLESS or stage == Store.ST_DUEL: br = br.intersection(Rect2(X.call(CX - H), Z.call(CZ - H), 2.0 * H * k, 2.0 * H * k))   # (its walls run on past the map's edges)
		if br.size.x > 0.0: ci.draw_rect(br, Color(col))
	if live and stage == 4 and w.ship != null:   # the ship's doors (a bar across a shut one, a faint one across an open one) and its rooms' names
		for D: Dictionary in w.ship.doors:
			var dm := Ship.door_mid(D); var dh := Ship.door_half(D); var across := Vector2(0, 1) if str(D.get("ax", "x")) == "x" else Vector2(1, 0)
			var shut: bool = float(D.open) < 0.5
			ci.draw_line(Vector2(X.call(dm.x - across.x * dh), Z.call(dm.y - across.y * dh)), Vector2(X.call(dm.x + across.x * dh), Z.call(dm.y + across.y * dh)), DOOR_SHUT if shut else DOOR_OPEN, (3.2 if shut else 1.6) * u)
		for nm: Array in SHIP_ROOMS:
			var mine: bool = str(nm[3]) == part and (part != "hall" or str(nm[0]) == "메인홀")
			_text(ci, f_bold, str(nm[0]), X.call(float(nm[1])), Z.call(float(nm[2])), roundi((13.0 if mine else 11.0) * u), SODIUM if mine else Color(143 / 255.0, 163 / 255.0, 192 / 255.0, 0.9), "right" if str(nm[0]) == "통로" else "center", 3.5 * u, Color(13 / 255.0, 18 / 255.0, 32 / 255.0, 0.9))
	if not track.is_empty() and stage == Store.ST_TOY_KITCHEN:   # 5-1's robot vacuum (1.87.0): its round as a dashed line, the vacuum a dark disc on it
		var vp := PackedVector2Array()
		for q: Vector3 in track: vp.push_back(Vector2(X.call(q.x), Z.call(q.z)))
		vp.push_back(vp[0])
		for i in vp.size() - 1: ci.draw_dashed_line(vp[i], vp[i + 1], VACUUM_PATH, maxf(1.2, 1.6 * u), 6.0 * u)
		for cb: Phys.Box in cars:
			if cb == null: continue
			var vc := Vector2(X.call((cb.minx + cb.maxx) / 2.0), Z.call((cb.minz + cb.maxz) / 2.0))
			ci.draw_circle(vc, ToyKitchen.VAC_R * k, VACUUM); ci.draw_arc(vc, ToyKitchen.VAC_R * k, 0, TAU, 20, Color(0.9, 0.92, 0.95, 0.9), maxf(1.0, 1.2 * u))
	elif not track.is_empty() and stage == Store.ST_TOY_BATH:   # 5-2's rubber duck (1.89.0): its round in the bath dashed, the duck yellow on it, its head the beak's orange
		var dp := PackedVector2Array()
		for q: Vector3 in track: dp.push_back(Vector2(X.call(q.x), Z.call(q.z)))
		dp.push_back(dp[0])
		for i in dp.size() - 1: ci.draw_dashed_line(dp[i], dp[i + 1], VACUUM_PATH, maxf(1.2, 1.6 * u), 6.0 * u)
		for i in cars.size():
			var cb: Phys.Box = cars[i]
			if cb == null: continue
			var cr := Rect2(X.call(cb.minx), Z.call(cb.minz), (cb.maxx - cb.minx) * k, (cb.maxz - cb.minz) * k)
			ci.draw_rect(cr, DUCK if i % 2 == 0 else DUCK_BEAK); ci.draw_rect(cr, Color(13 / 255.0, 18 / 255.0, 32 / 255.0, 0.9), false, maxf(1.0, 1.2 * u))
	elif not track.is_empty() and stage == Store.ST_TOY_LIVING:   # 5-3's toy airship (1.90.0, the guide's 9.4): its round dotted in the wall's colour on a dark line (its gondola after the names: it moves)
		var ap := PackedVector2Array()
		for q: Vector3 in track: ap.push_back(Vector2(X.call(q.x), Z.call(q.z)))
		var dl := dash_pairs(ap, AIRSHIP_DASH * u); var aw := maxf(1.2, 1.6 * u)
		ci.draw_multiline(dl, Color(PIN_INK, 0.85), aw + 2.0 * u); ci.draw_multiline(dl, Color(str(T.wall)), aw)
	elif not track.is_empty():   # the toy train's track as a ladder (1.50.0), over the furniture it runs under, and the train on it
		var tp := PackedVector2Array()
		for q: Vector3 in track: tp.push_back(Vector2(X.call(q.x), Z.call(q.z)))
		var sz := ladder_size(k, 1.8, 2.4, 3.0)   # (the rails 1.8 m apart, as built)
		draw_ladder(ci, ladder(tp, true, sz.x, sz.y, sz.z), RAIL, SLEEPER, maxf(1.2, 1.7 * u))
		for i in cars.size():
			var cb: Phys.Box = cars[i]
			if cb == null: continue
			var cr := Rect2(X.call(cb.minx), Z.call(cb.minz), (cb.maxx - cb.minx) * k, (cb.maxz - cb.minz) * k)
			ci.draw_rect(cr, Color(str(TRAIN_CARS[i % TRAIN_CARS.size()]))); ci.draw_rect(cr, Color(13 / 255.0, 18 / 255.0, 32 / 255.0, 0.9), false, maxf(1.0, 1.2 * u))
	if toy:   # the furniture's names (ToyRoom.NAMES; 5-1's kitchen its own, ToyKitchen.NAMES; 5-2's bathroom, ToyBathroom.NAMES; 5-3's living room, ToyLiving.NAMES), under everything that moves
		for nm: Array in names_of(stage): _text(ci, f_bold, str(nm[0]), X.call(float(nm[1])), Z.call(float(nm[2])), roundi(19.0 * u), INKC, "center", 4.5 * u, Color(13 / 255.0, 18 / 255.0, 32 / 255.0, 0.9))
	if not track.is_empty() and stage == Store.ST_TOY_LIVING:   # (5-3: the airship's gondola, a small ellipse where it is now, over the names)
		var sc: Dictionary = w.toy.train.cars[0]; var at: Array = [sc.pos, float(sc.yaw)]
		if sc.pos == Vector3.ZERO and w.toy.has_method("_loop_at"): at = w.toy._loop_at(float(w.toy.train.t))   # (not gone round yet, as on the briefing's map: where it starts)
		draw_gondola(ci, Vector2(X.call((at[0] as Vector3).x), Z.call((at[0] as Vector3).z)), float(at[1]), k, u)
	if live and stage == 2 and w.village != null:
		for q: Array in w.village.pines: ci.draw_circle(Vector2(X.call(q[0]), Z.call(q[1])), float(q[3]) * k, Color(58 / 255.0, 74 / 255.0, 34 / 255.0, 0.85))
		for q: Array in w.village.fires:
			var rr := (2.0 + float(q[3]) * 2.5) * k
			_radial(ci, Vector2(X.call(q[0]), Z.call(q[2])), rr, [[0.0, Color(1.0, 170 / 255.0, 60 / 255.0, 0.95)], [0.4, Color(1.0, 90 / 255.0, 20 / 255.0, 0.6)], [1.0, Color(1.0, 60 / 255.0, 10 / 255.0, 0.0)]])
	if stage == Store.ST_KOREA: _korea_names(ci, X, Z, k, u)
	if live and w.rampart != null: _rampart(ci, w.rampart, X, Z, k, u)
	if live and w.ruins != null: _ruins(ci, w.ruins, X, Z, k, u)
	if live and stage == 7 and w.safari != null:
		for q: Array in w.safari.trees: ci.draw_circle(Vector2(X.call(q[0]), Z.call(q[1])), float(q[3]) * k, Color(58 / 255.0, 74 / 255.0, 34 / 255.0, 0.85))
	ci.draw_rect(Rect2(X.call(CX - H), Z.call(CZ - H), 2.0 * H * k, 2.0 * H * k), Color(236 / 255.0, 230 / 255.0, 216 / 255.0, 0.5), false, 2.0 * kb)
	# ---- what moves ----
	# north and the scale first, on small dark chips inside the border, so every marker draws over them
	var edge := PAD * k + 8.0 * u; var bar := 10.0 if (stage == 3 or stage == 8) else (100.0 if stage == Store.ST_PALACE else 5.0 if stage == Store.ST_BARRACKS else 50.0 if stage == 7 or stage == Store.ST_KOREA else 20.0)
	ci.draw_rect(Rect2(o.x + edge, o.y + edge, 40.0 * u, 22.0 * u), CHIP)
	_text(ci, f_mono, "N ↑", o.x + edge + 20.0 * u, o.y + edge + 11.5 * u, roundi(13.0 * u), INKC)
	var bw2 := bar * k + 16.0 * u
	# the scale in the bottom right corner, or the bottom left when the drop point is down there (1-2's), so it shows
	var sc_x := o.x + S - edge - bw2 if not (live and X.call(w.start.x) > o.x + S * 0.6 and Z.call(w.start.z) > o.y + S * 0.6) else o.x + edge
	ci.draw_rect(Rect2(sc_x, o.y + S - edge - 30.0 * u, bw2, 30.0 * u), CHIP)
	ci.draw_rect(Rect2(sc_x + bw2 - 8.0 * u - bar * k, o.y + S - edge - 9.0 * u, bar * k, 2.5 * u), INKC)
	_text(ci, f_mono, "%dm" % int(bar), sc_x + bw2 - 8.0 * u, o.y + S - edge - 19.0 * u, roundi(11.0 * u), INKC, "right")
	# the lab's cages: shut ones as bars with the number and the seconds left, open ones as the walls lying flat
	if not live: return
	if w.korea != null: _war(ci, w.korea.war, X, Z, k, u); return
	if w.lab != null:
		var L: Lab = w.lab
		for c: Dictionary in L.cages:
			var x0: float = X.call(c.x - c.w / 2.0); var z0: float = Z.call(c.z - c.d / 2.0); var cw: float = c.w * k; var cd: float = c.d * k
			if c.open:
				var fl := Color(141 / 255.0, 148 / 255.0, 156 / 255.0, 0.18)
				ci.draw_rect(Rect2(X.call(c.x - c.w / 2.0 - c.h), z0, (c.w + 2.0 * c.h) * k, cd), fl); ci.draw_rect(Rect2(x0, Z.call(c.z - c.d / 2.0 - c.h), cw, (c.d + 2.0 * c.h) * k), fl)
				_dashed_rect(ci, Rect2(x0, z0, cw, cd), Color(141 / 255.0, 148 / 255.0, 156 / 255.0, 0.45), 1.2 * u, 4.0 * u)
			else: ci.draw_rect(Rect2(x0, z0, cw, cd), Color("c9d2da"), false, 2.4 * u)
			var remain: float = (c.open_at - L.t) if L.running else c.open_at
			var A: Dictionary = Animals.ANIMALS.get(c.type, {"name": ""})
			# the number and the animal above the cage, the seconds under it, so the dots inside stay clear
			_tag(ci, "%d %s" % [int(c.n), "보스" if c.boss else str(A.name)], X.call(c.x), z0 - 7.0 * u, u, Color("8d949c") if c.open else Color("ece6d8"))
			_tag(ci, "열림" if c.open else ("앞 우리를 비우면" if c.held else "%d초" % ceili(remain)), X.call(c.x), z0 + cd + 7.0 * u, u,
				Color("5ed6b0") if c.open else (Color("8fb8ff") if c.held else (Color("ff5260") if remain <= 5.0 else SODIUM)))
	# the safari's watchtower: its foot, the steps and how much it has left; a dashed outline once it is down
	if w.safari != null:
		var sf: Safari = w.safari; var B: float = Safari.TOWER.base; var x0 := X.call(-B) as float; var z0 := Z.call(-B) as float; var tw := 2.0 * B * k
		if sf.standing:
			ci.draw_rect(Rect2(x0, z0, tw, tw), Color("8a6440")); ci.draw_rect(Rect2(X.call(-0.7), Z.call(B), 1.4 * k, (Safari.TOWER.half + 0.5 * Safari.TOWER.steps - B) * k), Color("8a6440"))
			ci.draw_rect(Rect2(x0, z0, tw, tw), Color("f2e6c8"), false, 2.0 * u)
		else: _dashed_rect(ci, Rect2(x0, z0, tw, tw), Color(242 / 255.0, 230 / 255.0, 200 / 255.0, 0.6), 1.5 * u, 4.0 * u)
		_tag(ci, ("감시탑 %d%%" % roundi(100.0 * sf.hp / Safari.TOWER.hp)) if sf.standing else "감시탑 무너짐", X.call(0.0), z0 - 9.0 * u, u, Color("f2e6c8") if sf.standing else Color("ff8a7a"))
	for c: Dictionary in w.crates:
		if not c.dead and not c.get("wall", false): ci.draw_rect(Rect2(X.call(c.x) - 2.2 * u, Z.call(c.z) - 2.2 * u, 4.4 * u, 4.4 * u), Color("a7804e"))
	if stage == Store.ST_PLAIN and w.plain != null:   # 6-2: its groves, and the four landmarks (yours blue-edged), and everyone of both sides
		for q: Array in w.plain.trees: ci.draw_circle(Vector2(X.call(q[0]), Z.call(q[1])), float(q[2]) * k * 0.8, Color(58 / 255.0, 84 / 255.0, 40 / 255.0, 0.85))
		if game.rm != null:
			for q: Dictionary in game.rm.mode.tac():
				var mp := Vector2(X.call(float(q.x)), Z.call(float(q.z))); var mc := Color(str(q.c)); var mr := maxf(float(q.r) * k, 5.0 * u)
				ci.draw_circle(mp, mr, Color(mc, 0.3)); ci.draw_arc(mp, mr, 0, TAU, 28, mc, 2.2 * u); _tag(ci, str(q.label), mp.x, mp.y - mr - 7.0 * u, u, mc)
			for f in game.rm.all:
				if f.brain.has("proxy"): continue   # (on your own: the stage's enemies are drawn as themselves)
				if f.me or not f.alive: continue
				var fp := Vector2(X.call(f.pos.x), Z.call(f.pos.z))
				ci.draw_circle(fp, 3.4 * u, Color("5f9cff") if f.team == "us" else Color("ff5260")); ci.draw_arc(fp, 3.4 * u, 0, TAU, 16, Color(0.05, 0.08, 0.15, 0.9), 1.0 * u)
	else:
		# the drop point: a helipad mark (the lab's door, the ship's airlock)
		var s0: Dictionary = w.start; var lab := stage == 3 or stage == 8; var sp := Vector2(X.call(s0.x), Z.call(s0.z))
		ci.draw_circle(sp, 11.0 * u, Color(242 / 255.0, 163 / 255.0, 58 / 255.0, 0.18)); ci.draw_arc(sp, 11.0 * u, 0, TAU, 40, SODIUM, 2.0 * u)
		if not toy: _text(ci, f_bold if lab else f_mono, _lz_letter(lab), sp.x, sp.y + 0.5 * u, roundi((11.0 if lab else 12.0) * u), SODIUM)
		var lz_left := sp.x > o.x + S * 0.6   # (a drop point at the right edge, as 1-2's: its name on its left, inside the map)
		_tag(ci, _lz_tag(lab), sp.x + (-15.0 if lz_left else 15.0) * u, sp.y + 0.5 * u, u, SODIUM, "right" if lz_left else "left")
	for e: Enemies.Foe in game.enemies.list:
		if not e.alive or e.ridden: continue   # the one you ride is under your arrow
		if e.type == "mine" and (e.bs == "hidden" or e.bs == ""): continue   # buried mines stay hidden, even here
		if e.mob != null and e.mob.st in Horde.HEAPED: continue   # (2-1's, up against the wall: they are the heap, below)
		var ep := Vector2(X.call(e.pos.x), Z.call(e.pos.z))
		if e.boss:
			var br := 7.0 * u if e.big == null else maxf(9.0 * u, 3.6 * k)   # (2-2's giant: as wide as he stands, 1.102.0)
			ci.draw_circle(ep, br, Color("ff2d3d")); ci.draw_arc(ep, br, 0, TAU, 28, Color.WHITE, 1.6 * u)
			_tag(ci, "보스", ep.x, ep.y - br - 6.0 * u, u, Color.WHITE)
		else:
			var rr := (5.5 if e.T.get("mid", false) else (4.2 if (e.animal and e.R > 0.9) or (e.type == "rc" and e.k.has("team")) else 3.2)) * u
			var col := enemy_color(e)
			if e.toy and game.enemies.toys != null and game.enemies.toys.camo(e): col.a = 0.45   # a soldier gone still: fainter
			if e.toy and stage == Store.ST_TOY_LIVING and LivingFoes.owns(e.type): living_pin(ci, e.type, ep, rr, col, u)   # (5-3's nine, 1.90.0: each a pin of its own shape round its dot)
			if e.toy and stage == Store.ST_TOY_KITCHEN and KitchenFoes.owns(e.type): kitchen_pin(ci, e.type, ep, rr, col, u)   # (5-1's ten, 1.101.0)
			ci.draw_circle(ep, rr, col)
			if (e.alert or e.angry) and e.mob == null: ci.draw_arc(ep, rr + 2.0 * u, 0, TAU, 24, Color.WHITE, 1.2 * u)   # (2-1's all come for you: a ring only round those inside)
	if w.rampart != null: _heaps(ci, w.rampart.horde, X, Z, k, u)
	if Store.is_toy(stage) and game.tm != null:   # stage 5's team modes: the mode's own marks, and our blue soldiers
		game.tm.mode.tac(ci, X, Z, k, u)
		for a in game.tm.allies:
			if a.alive and not bool(a.k.get("gone", false)):
				var apos := Vector2(X.call(a.pos.x), Z.call(a.pos.z)); var ar := (4.2 if a.type == "rc" else 3.4) * u   # (our robots: a bigger dot)
				ci.draw_circle(apos, ar, Color("5f9cff")); ci.draw_arc(apos, ar, 0, TAU, 16, Color(0.05, 0.08, 0.15, 0.9), 1.0 * u)
	pals(ci, func(x: float, z: float) -> Vector2: return Vector2(X.call(x), Z.call(z)), u)
	# you: where you stand, the way you face and a cone of what you see (north on the map is -z)
	var pl: Player = game.player; var pp := Vector2(X.call(pl.pos.x), Z.call(pl.pos.z)); var ang := atan2(-cos(pl.yaw), -sin(pl.yaw))
	var fov := deg_to_rad(cam.fov if cam != null else 75.0) * 0.6; var cone := PackedVector2Array([pp]); var cc := PackedColorArray([Color(ME, 0.45)])
	for i in 17:
		var a := ang - fov / 2.0 + fov * i / 16.0; cone.push_back(pp + Vector2(cos(a), sin(a)) * 60.0 * u); cc.push_back(Color(ME, 0.0))
	ci.draw_polygon(cone, cc)
	var rot := func(p: Vector2) -> Vector2: return pp + p.rotated(ang) * u
	var arrow := PackedVector2Array([rot.call(Vector2(11, 0)), rot.call(Vector2(-7, 7)), rot.call(Vector2(-3, 0)), rot.call(Vector2(-7, -7))])
	ci.draw_colored_polygon(arrow, ME); arrow.push_back(arrow[0]); ci.draw_polyline(arrow, Color("0d1220"), 1.5 * u)

## 8 (1.117.0): the land from above with its hills, the coast drawn round it and round the islands, and the demarcation line
## dashed over land and sea; drawn on the briefing's map as well, before the stage is built
const COASTLINE := Color("e8dfc4"); const DMZ := Color("ff8a5a")
func _korea_land(ci, X: Callable, Z: Callable, k: float, u: float) -> void:
	var on := func(l: PackedVector2Array) -> PackedVector2Array:
		var o := PackedVector2Array()
		for p in l: o.push_back(Vector2(X.call(clampf(p.x, Korea.X0, Korea.X0 + Korea.NX)), Z.call(clampf(p.y, CZ - H, CZ + H))))
		return o
	ci.draw_texture_rect(KoreaArt.picture(), Rect2(X.call(Korea.X0), Z.call(Korea.Z0), Korea.NX * k, Korea.NZ * k), false)
	for l: Array in [Korea.NORTH]: ci.draw_polyline(on.call(Korea.line(l)), COASTLINE, maxf(1.0, 1.3 * u))
	ci.draw_polyline(on.call(Korea.line(Korea.COAST)), COASTLINE, maxf(1.0, 1.3 * u))
	for q: Array in Korea.ISLES:
		var ring := PackedVector2Array(); var c := Korea.at(q[0], q[1])
		for i in 25: ring.push_back(c + Vector2(cos(TAU * i / 24.0) * float(q[2]), sin(TAU * i / 24.0) * float(q[3])).rotated(float(q[4])))
		ci.draw_polyline(on.call(ring), COASTLINE, maxf(1.0, 1.1 * u))
	ci.draw_multiline(dash_pairs(on.call(Korea.border_line()), 6.0 * u, false), DMZ, maxf(1.0, 1.8 * u))

## the towns' names, each over its town, or under it, or beside it, wherever none is yet (the biggest towns first). Which found
## a place, and where: korea_names (the checks')
func korea_names(X: Callable, Z: Callable, u: float) -> Array:
	var out := []; var towns := Korea.towns().duplicate(); towns.sort_custom(func(a: Array, b: Array) -> bool: return int(a[3]) > int(b[3]))
	for q: Array in towns:
		var c := Korea.at(q[1], q[2]); var p := Vector2(X.call(c.x), Z.call(c.y)); var fs := roundi((14.0 if int(q[3]) > 4 else 12.0) * u); var w := f_bold.get_string_size(q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x; var h := fs * 1.1
		for o: Vector2 in [Vector2(0, -h * 0.9), Vector2(0, h * 0.9), Vector2(w * 0.5 + 6.0 * u, 0), Vector2(-w * 0.5 - 6.0 * u, 0), Vector2(0, -h * 1.8), Vector2(0, h * 1.8)]:
			var r := Rect2(p + o - Vector2(w, h) * 0.5, Vector2(w, h))
			if r.position.x < X.call(CX - H) or r.end.x > X.call(CX + H) or out.any(func(e: Array) -> bool: return (e[1] as Rect2).intersects(r)): continue
			out.push_back([q[0], r, p, fs]); break
	return out
func _korea_names(ci, X: Callable, Z: Callable, _k: float, u: float) -> void:
	for e: Array in korea_names(X, Z, u):
		var r: Rect2 = e[1]; ci.draw_circle(e[2], 1.8 * u, Color(INKC, 0.8)); _text(ci, f_bold, e[0], r.get_center().x, r.get_center().y, e[3], INKC, "center", 3.5 * u, Color(13 / 255.0, 18 / 255.0, 32 / 255.0, 0.9))

## ...and the war on it: who holds each town, each unit, the aeroplanes, the bombs that went off, and where the camera is
const SOUTH := Color("5f9cff"); const NORTHERN := Color("ff5260")
func _war(ci, war: War, X: Callable, Z: Callable, k: float, u: float) -> void:
	if war == null: return
	for t in war.towns: ci.draw_arc(Vector2(X.call(t.p.x), Z.call(t.p.y)), 5.0 * u, 0, TAU, 20, NORTHERN if t.side else SOUTH, 2.0 * u)
	for n in war.nukes: var c := Vector2(X.call(n.at.x), Z.call(n.at.z)); ci.draw_circle(c, n.S * k, Color(1.0, 0.8, 0.3, 0.4)); ci.draw_arc(c, WarNuke.reach(n.kt, 1.5, n.air) * k, 0, TAU, 40, Color(1.0, 0.8, 0.3, 0.8), 1.5 * u)
	for q in war.units: if q.alive: var c := Vector2(X.call(q.p.x), Z.call(q.p.y)); ci.draw_circle(c, 2.9 * u, Color("0d1220")); ci.draw_circle(c, 2.2 * u, NORTHERN if q.side else SOUTH)
	for s in war.sea.ships: if s.alive: var c := Vector2(X.call(s.p.x), Z.call(s.p.y)); var f := Vector2(-sin(s.yaw), -cos(s.yaw)); var o := f.orthogonal(); ci.draw_colored_polygon(PackedVector2Array([c + f * 6.0 * u, c + o * 2.6 * u, c - f * 5.0 * u + o * 2.2 * u, c - f * 5.0 * u - o * 2.2 * u, c - o * 2.6 * u]), NORTHERN if s.side else SOUTH)   # (a ship: long, its bow a point)
	for a in war.air.planes:
		if not a.alive or absf(a.p.x - CX) > H or absf(a.p.z - CZ) > H: continue
		var c := Vector2(X.call(a.p.x), Z.call(a.p.z)); var f := Vector2(a.f.x, a.f.z).normalized(); var s := f.orthogonal(); ci.draw_colored_polygon(PackedVector2Array([c + f * 7.0 * u, c - f * 4.0 * u + s * 4.5 * u, c - f * 4.0 * u - s * 4.5 * u]), Color(NORTHERN if a.side else SOUTH).lightened(0.35))
	if cam != null and absf(cam.position.x - CX) < H and absf(cam.position.z - CZ) < H:
		var c := Vector2(X.call(cam.position.x), Z.call(cam.position.z)); var f := Vector2.from_angle(-cam.rotation.y - PI * 0.5); var s := f.orthogonal(); ci.draw_colored_polygon(PackedVector2Array([c + f * 11.0 * u, c - f * 7.0 * u + s * 7.0 * u, c - f * 3.0 * u, c - f * 7.0 * u - s * 7.0 * u]), ME)

## 2-1 (1.102.0): the deck you stand on along the wall and its two nests, and the wall itself
func _rampart(ci, rp: Rampart, X: Callable, Z: Callable, k: float, u: float) -> void:
	for d: Array in rp.deck_rects: ci.draw_rect(Rect2(X.call(d[0]), Z.call(d[1]), (float(d[2]) - float(d[0])) * k, (float(d[3]) - float(d[1])) * k), Color("9aa3ad"))
	ci.draw_line(Vector2(X.call(CX - H), Z.call(0.18)), Vector2(X.call(CX + H), Z.call(0.18)), Color("e8ecf0"), maxf(2.0, 3.4 * u))
	if rp.gates != null: _gates(ci, rp.gates, X, Z, k, u)
	if rp.posts != null: _posts(ci, rp.posts, X, Z, u)
## 2-N (1.107.0): its three gates, each a bar across the wall in the colour of what it has left (burst: its two leaves flung in),
## with that in words under it; and its nine guns, each the way it points now, the ones you lie behind a bar, the others a ring;
## one with no rounds left only an outline
const GUN_C := Color("8fd3ff")
static func gate_color(k: float) -> Color: return Color("5ed6b0") if k > 0.6 else (Color("ffd23a") if k > 0.25 else Color("ff5260"))
func _gates(ci, gs: Gates, X: Callable, Z: Callable, k: float, u: float) -> void:
	for g: Gates.Gate in gs.list:
		var a := Vector2(X.call(g.x - Rampart.DOOR_W), Z.call(0.18)); var b := Vector2(X.call(g.x + Rampart.DOOR_W), Z.call(0.18)); var left := clampf(g.hp / Gates.HP, 0.0, 1.0); var c := Color("ff5260") if g.open else gate_color(left)
		var m := (a + b) * 0.5; var w := maxf((b.x - a.x) * 0.5, 6.0 * u); a.x = m.x - w; b.x = m.x + w
		ci.draw_line(a, b, Color(PIN_INK, 1.0), 8.0 * u)
		if g.open:
			for s: float in [-1.0, 1.0]: ci.draw_line(m + Vector2(s * w, 0), m + Vector2(s * w * 0.86, 8.0 * u), c, 2.6 * u)
		else: ci.draw_line(a, b, c, 5.0 * u)
		_tag(ci, Gates.SHORT[g.i] + (" 뚫림" if g.open else " %d%%" % ceili(left * 100.0)), m.x, Z.call(4.0) + 13.0 * u, u, c.lightened(0.25))
func _posts(ci, ps: GunPosts, X: Callable, Z: Callable, u: float) -> void:
	for p: GunPosts.Post in ps.list: gun_mark(ci, Vector2(X.call(p.pin.x), Z.call(p.pin.z)), Vector2(-sin(p.yaw), -cos(p.yaw)), p.prone(), p.kind == "twin", p.ready(), u)
static func gun_mark(ci, at: Vector2, way: Vector2, prone: bool, twin: bool, full: bool, u: float) -> void:
	var side := Vector2(-way.y, way.x); var barrels: Array = [-1.6, 1.6] if twin else [0.0]
	for pass_: Array in [[PIN_INK, 2.4], [GUN_C, 0.0]]:
		var c: Color = pass_[0]; var g: float = pass_[1]
		for q: float in barrels: ci.draw_line(at + side * q * u, at + side * q * u + way * 10.5 * u, c, (2.0 + g) * u)
		if prone: ci.draw_line(at - side * (4.6 + g * 0.5) * u - way * 1.5 * u, at + side * (4.6 + g * 0.5) * u - way * 1.5 * u, c, (3.4 + g) * u)
		else: ci.draw_circle(at, (3.6 + g * 0.5) * u, c)
	if not full: ci.draw_circle(at, 2.2 * u, PIN_INK)

## 2-2 (1.102.0): the avenue and the street across it, wet and dark, with their yellow lines...
const ASPHALT := Color("343d44"); const PAINT := Color(0.86, 0.72, 0.28, 0.55); const ROADWAY := Color(0.56, 0.6, 0.62, 0.92)
func _streets(ci, ru: Ruins, X: Callable, Z: Callable, k: float, u: float) -> void:
	for q: Array in Ruins.STREETS: ci.draw_rect(Rect2(X.call(q[0]), Z.call(q[1]), (float(q[2]) - float(q[0])) * k, (float(q[3]) - float(q[1])) * k), ASPHALT)
	var a: Array = Ruins.STREETS[0]; var b: Array = Ruins.STREETS[1]; var x := (float(a[0]) + float(a[2])) * 0.5; var z := (float(b[1]) + float(b[3])) * 0.5; var w := maxf(1.0, 0.9 * u)
	for q: Array in [[x, a[1], x, b[1]], [x, b[3], x, a[3]], [b[0], z, a[0], z], [a[2], z, b[2], z]]: ci.draw_line(Vector2(X.call(q[0]), Z.call(q[1])), Vector2(X.call(q[2]), Z.call(q[3])), PAINT, w)
	var o := Ruins.RING   # (and of the road round the city, broken where the two cross it)
	for t: float in [-o, o]:
		for q: Array in [[-o, t, a[0], t], [a[2], t, o, t], [t, -o, t, b[1]], [t, b[3], t, o]]: ci.draw_line(Vector2(X.call(q[0]), Z.call(q[1])), Vector2(X.call(q[2]), Z.call(q[3])), Color(1, 1, 1, 0.22), w)
	for s in 2:   # (the crossings, of both streets)
		for i in 9: var t := -8.0 + 2.0 * i; ci.draw_rect(Rect2(X.call(x + t - 0.5), Z.call(z + (10.0 if s == 0 else -13.0)), 1.0 * k, 3.0 * k), Color(1, 1, 1, 0.16))
## ...and over them the buildings you can go into, the two pieces of highway along the west, each with its fallen span leaning down to
## the street (the way up), what burns, and round it all the wall: where the city ends for you (1.107.0)
const SHUT_IN := Color("ffc02e")
func _ruins(ci, ru: Ruins, X: Callable, Z: Callable, k: float, u: float) -> void:
	for q: Array in ru.plan:
		if q[4] == "open":
			var ro := Rect2(X.call(q[0]), Z.call(q[1]), (float(q[2]) - float(q[0])) * k, (float(q[3]) - float(q[1])) * k); ci.draw_rect(ro, Color(0.62, 0.66, 0.68, 0.26)); ci.draw_rect(ro, Color(0.80, 0.84, 0.86, 0.8), false, maxf(1.0, 1.1 * u))
		if q[4] != "deck" and q[4] != "ramp": continue
		var z0 := maxf(q[1], CZ - H); var z1 := minf(q[3], CZ + H); var r := Rect2(X.call(q[0]), Z.call(z0), (float(q[2]) - float(q[0])) * k, (z1 - z0) * k)
		if q[4] == "deck": ci.draw_rect(r, ROADWAY)
		else:
			for i in 8: ci.draw_rect(Rect2(r.position + Vector2(0, r.size.y * i / 8.0), Vector2(r.size.x, r.size.y / 8.0 + 0.5)), Color(ROADWAY, 0.92 - 0.09 * i))   # (fainter as it comes down)
			var c := Vector2(r.get_center().x, r.position.y + r.size.y * 0.62); var s := 5.0 * u; ci.draw_polyline(PackedVector2Array([c + Vector2(-s, s * 0.7), c + Vector2(0, -s * 0.3), c + Vector2(s, s * 0.7)]), INKC, 1.8 * u)
		for x: float in [r.position.x, r.end.x]: ci.draw_line(Vector2(x, r.position.y), Vector2(x, r.end.y), Color("d5dadc"), maxf(1.0, 1.1 * u))
	_tag(ci, "고가도로", X.call((Ruins.DX0 + Ruins.DX1) * 0.5), Z.call(-13.6), u, INKC)   # (in the gap between its two pieces, over the street: on the road of it the letters were lost)
	var e := Ruins.HALF + 0.6; ci.draw_rect(Rect2(X.call(-e), Z.call(-e), 2.0 * e * k, 2.0 * e * k), Color(PIN_INK, 0.9), false, 5.0 * u); ci.draw_rect(Rect2(X.call(-e), Z.call(-e), 2.0 * e * k, 2.0 * e * k), SHUT_IN, false, 2.6 * u)
	for q: Vector3 in ru.beacons: ci.draw_circle(Vector2(X.call(q.x), Z.call(q.z)), 2.1 * u, Color("ff4a3a"))
	_tag(ci, "봉쇄 장벽", X.call(0.0), Z.call(-Ruins.HALF + 5.0), u, SHUT_IN)
	for q: Array in ru.fires:
		if float(q[3]) <= 0.0: continue
		_radial(ci, Vector2(X.call(q[0]), Z.call(q[2])), (1.6 + float(q[3]) * 1.5) * k, [[0.0, Color(1.0, 0.68, 0.26, 0.95)], [0.4, Color(1.0, 0.36, 0.08, 0.55)], [1.0, Color(1.0, 0.24, 0.04, 0.0)]])

## ...and before it how high they have heaped up: the higher at a place, the further out and the redder, and how many metres at
## each heap's top (5 m is the wall's)
const HEAP_LOW := Color("c9b48c"); const HEAP_HIGH := Color("ff3a2e")
func _heaps(ci, h: Horde, X: Callable, Z: Callable, k: float, u: float) -> void:
	if h == null or h.tops.size() < Horde.NX: return
	for i in Horde.NX:
		var t := clampf(maxf(h.tops[i], h.tops[Horde.NX + i]) / Rampart.TOP, 0.0, 1.0)
		if t < 0.1: continue
		var d2 := (1.5 + 7.0 * t) * k
		ci.draw_rect(Rect2(X.call((i - Horde.NX * 0.5) * Horde.CW), Z.call(0.0) - d2, Horde.CW * k + 0.5, d2), HEAP_LOW.lerp(HEAP_HIGH, smoothstep(0.35, 0.95, t)))
	for i in 4:
		if h.zn[i] < 1 or h.high[i] < 0.6: continue
		_tag(ci, "%.1f m" % minf(h.high[i], Rampart.TOP), X.call(h.zx[i]), Z.call(-9.0) - 7.0 * u, u, HEAP_HIGH.lightened(0.25) if h.high[i] > 3.9 else Color.WHITE)

## 협동 (1.114.0): the friends, each a small arrow in his colour with his name over it; one who is down with a ring round him
func pals(ci, at: Callable, u: float) -> void:
	if game == null or not game.deployed or game.enemies.crew == null: return
	for p: Friend in game.enemies.crew.pals.values():
		if not p.heard or p.out(): continue
		var c: Vector2 = at.call(p.pos.x, p.pos.z); var a := atan2(-cos(p.yaw), -sin(p.yaw)); var k: Color = CoopUi.COLORS[p.seat]; var L := PackedVector2Array([Vector2(9, 0), Vector2(-6, 6), Vector2(-2.5, 0), Vector2(-6, -6)])
		for i in L.size(): L[i] = c + L[i].rotated(a) * u
		ci.draw_colored_polygon(L, k); L.push_back(L[0]); ci.draw_polyline(L, Color("0d1220"), 1.5 * u); _tag(ci, p.name, c.x, c.y - 14.0 * u, u, k)
		if p.down(): ci.draw_arc(c, 12.0 * u, 0, TAU, 28, Color("ff5260"), 2.0 * u)
## a label with a dark edge round it, so it reads over anything
func _tag(ci, text: String, x: float, y: float, u: float, color: Color, align := "center") -> void:
	_text(ci, f_bold, text, x, y, roundi(11.0 * u), color, align, 3.5 * u, Color(13 / 255.0, 18 / 255.0, 32 / 255.0, 0.9))

## text placed like the canvas's: x by the alignment, y through the middle of the letters
static func _text(ci, font: Font, text: String, x: float, y: float, fs: int, color: Color, align := "center", outline := 0.0, ocolor := Color.BLACK) -> void:
	fs = maxi(fs, 4); var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var px := x - w / 2.0 if align == "center" else (x if align == "left" else x - w)
	var py := y + (font.get_ascent(fs) - font.get_descent(fs)) / 2.0
	if outline > 0.0: ci.draw_string_outline(font, Vector2(px, py), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, maxi(1, roundi(outline)), ocolor)
	ci.draw_string(font, Vector2(px, py), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, color)

## a railway the way maps draw one, a ladder: two rails `gauge` pixels apart, and sleepers `tie` long across them about every
## `step` pixels, spread evenly along each leg and kept off the corners (where the rails turn, mitred). pts: the line along
## the track's middle, in pixels; closed: a loop. Returns {"rails": [one side, the other] as polylines (a loop's back at
## their start), "ties": a sleeper's two ends after another's}
static func ladder(pts: PackedVector2Array, closed: bool, gauge: float, step: float, tie: float) -> Dictionary:
	var p := PackedVector2Array()   # (a point given twice in a row counts once)
	for q in pts:
		if p.is_empty() or p[p.size() - 1].distance_to(q) > 0.01: p.push_back(q)
	if closed and p.size() > 2 and p[0].distance_to(p[p.size() - 1]) <= 0.01: p.remove_at(p.size() - 1)
	var n := p.size(); var h := gauge / 2.0; var r0 := PackedVector2Array(); var r1 := PackedVector2Array(); var ties := PackedVector2Array()
	if n < 2: return {"rails": [r0, r1], "ties": ties}
	for i in n:
		var din := (p[i] - p[(i - 1 + n) % n]).normalized() if (closed or i > 0) else Vector2.ZERO
		var dout := (p[(i + 1) % n] - p[i]).normalized() if (closed or i < n - 1) else Vector2.ZERO
		if din == Vector2.ZERO: din = dout
		if dout == Vector2.ZERO: dout = din
		var m := Vector2(-din.y, din.x) + Vector2(-dout.y, dout.x); var nout := Vector2(-dout.y, dout.x)
		m = nout if m.length() < 1e-3 else m.normalized() / maxf(m.normalized().dot(nout), 0.3)   # (the mitre: both legs' rails meet on it)
		r0.push_back(p[i] + m * h); r1.push_back(p[i] - m * h)
	if closed: r0.push_back(r0[0]); r1.push_back(r1[0])
	for i in (n if closed else n - 1):
		var a := p[i]; var b := p[(i + 1) % n]; var L := a.distance_to(b); var dir := (b - a) / L; var across := Vector2(-dir.y, dir.x)
		var m0 := h + step * 0.5 if (closed or i > 0) else step * 0.5; var m1 := h + step * 0.5 if (closed or i < n - 2) else step * 0.5
		var span := L - m0 - m1
		if span < 0.0: continue
		var cnt := floori(span / step) + 1
		for j in cnt:
			var c := a + dir * (m0 + (span * j / (cnt - 1) if cnt > 1 else span / 2.0))
			ties.push_back(c + across * tie / 2.0); ties.push_back(c - across * tie / 2.0)
	return {"rails": [r0, r1], "ties": ties}

## a track's ladder in pixels on a map of k pixels a metre: the gauge, the step from sleeper to sleeper and a sleeper's length,
## from the metres they are built at; never so small it no longer reads as one (a phone's map is 180 pixels or so across)
static func ladder_size(k: float, gauge: float, step: float, tie: float) -> Vector3:
	return Vector3(maxf(gauge * k, 3.2), maxf(step * k, 4.2), maxf(tie * k, 5.2))

## a ladder drawn: the sleepers, then the rails over them (three calls to the renderer for the lot; smoothed, so thin lines
## between the pixels come out alike)
static func draw_ladder(ci, L: Dictionary, rail: Color, sleeper: Color, width: float) -> void:
	if (L.ties as PackedVector2Array).size() >= 2: ci.draw_multiline(L.ties, sleeper, width, true)
	for r: PackedVector2Array in L.rails:
		if r.size() >= 2: ci.draw_polyline(r, rail, width, true)

## the names on a toy stage's map: each room its own (the toy room's, 5-1's kitchen, 5-2's bathroom, 5-3's living room)
static func names_of(st: int) -> Array:
	match st:
		Store.ST_TOY_KITCHEN: return ToyKitchen.NAMES
		Store.ST_TOY_BATH: return ToyBathroom.NAMES
		Store.ST_TOY_LIVING: return ToyLiving.NAMES
	return ToyRoom.NAMES

## the toy room's own train while it runs (not the escort's: that mode lays a track of its own): the corners of its track,
## in the order it runs them (the rush's bend in it), or nothing
func toy_track() -> Array:
	var w: World = game.world if game != null else null
	if not Store.is_toy(stage) or w == null or w.toy == null or Store.map_of(game.stage) != stage or (w.toy.train.cars as Array).is_empty(): return []
	return w.toy.train.loop

static func _dashed_rect(ci, r: Rect2, color: Color, width: float, dash: float) -> void:
	var a := r.position; var b := a + Vector2(r.size.x, 0); var c := r.end; var d := a + Vector2(0, r.size.y)
	for seg in [[a, b], [b, c], [c, d], [d, a]]: ci.draw_dashed_line(seg[0], seg[1], color, width, dash)

## a path as dashes 'dash' long with gaps as long between them, the pattern running on round its corners (where one segment
## after another would start each afresh: the round's arcs, a point every 4 degrees, drawn whole): the dashes' two ends one
## after another, for one draw_multiline (5-3's airship round, 1.90.0)
static func dash_pairs(pts: PackedVector2Array, dash: float, closed := true) -> PackedVector2Array:
	var out := PackedVector2Array(); var t := 0.0   # (how far into the cycle of a dash and a gap)
	if pts.size() < 2 or dash <= 0.0: return out
	for i in (pts.size() if closed else pts.size() - 1):
		var a := pts[i]; var b := pts[(i + 1) % pts.size()]; var L := a.distance_to(b); var s := 0.0
		while s < L:
			var on := t < dash; var take := minf((dash - t) if on else (2.0 * dash - t), L - s)
			if on: out.push_back(a.lerp(b, s / L)); out.push_back(a.lerp(b, (s + take) / L))
			s += take; t = fmod(t + take, 2.0 * dash)
	return out

## an ellipse's points round p, its long half-axis a along f (a unit vector), its short one b across it
static func oval(p: Vector2, f: Vector2, a: float, b: float, n := 16) -> PackedVector2Array:
	var s := Vector2(-f.y, f.x); var out := PackedVector2Array()
	for i in n:
		var t := TAU * i / n; out.push_back(p + f * (a * cos(t)) + s * (b * sin(t)))
	return out

## 5-3's airship (1.90.0): its gondola (ToyLiving.GONDOLA_L x GONDOLA_W) a small ellipse at p turned the way it heads (yaw: its
## bow +z turned about the up axis, as ToyLiving.ship_boxes), never smaller than 10 x 5 units of the 600-pixel map
static func draw_gondola(ci, p: Vector2, yaw: float, k: float, u: float) -> void:
	var pts := oval(p, Vector2(sin(yaw), cos(yaw)), maxf(ToyLiving.GONDOLA_L * 0.5 * k, 5.0 * u), maxf(ToyLiving.GONDOLA_W * 0.5 * k, 2.4 * u), 18)
	ci.draw_colored_polygon(pts, AIRSHIP_C); pts.push_back(pts[0]); ci.draw_polyline(pts, AIRSHIP_EDGE, maxf(1.0, 1.2 * u))

## stage 5-3's nine each a pin of its own shape (1.90.0, the guide's 9.4: never told apart by colour alone), drawn under the
## dot every foe is on a map (that dot as on every map, so the dots still count the foes): the roly-poly's small head on its
## round body, the jack-in-the-box a box, the battle top a diamond, the paper crane its spread wings, the nutcracker a tall
## soldier with his hat's brim, the marionette its control bar and two strings, the ballerina her tutu, the frog its two eyes,
## the matryoshka (her dot the middle boss's big one) a gold crown. 'r' the dot's radius
static func living_pin(ci, type: String, p: Vector2, r: float, col: Color, u: float) -> void:
	var ink := Color(PIN_INK, PIN_INK.a * col.a); var w := maxf(1.0, 1.0 * u); var polys: Array = []; var fill := col
	match type:
		"tumbler": polys = [oval(p + Vector2(0.0, -1.25 * r), Vector2(1, 0), 0.6 * r, 0.6 * r, 12)]
		"jackbox": polys = [PackedVector2Array([p + Vector2(-1.05, -1.05) * r, p + Vector2(1.05, -1.05) * r, p + Vector2(1.05, 1.05) * r, p + Vector2(-1.05, 1.05) * r])]
		"spintop": polys = [PackedVector2Array([p + Vector2(0.0, -1.5) * r, p + Vector2(1.5, 0.0) * r, p + Vector2(0.0, 1.5) * r, p + Vector2(-1.5, 0.0) * r])]
		"origami": polys = [PackedVector2Array([p + Vector2(-2.2, -0.2) * r, p + Vector2(0.0, -0.8) * r, p + Vector2(2.2, -0.2) * r, p + Vector2(0.0, 0.7) * r])]
		"nutcracker": polys = [PackedVector2Array([p + Vector2(-1.0, -1.95) * r, p + Vector2(1.0, -1.95) * r, p + Vector2(1.0, 1.0) * r, p + Vector2(-1.0, 1.0) * r])]
		"ballerina": polys = [oval(p + Vector2(0.0, 0.2 * r), Vector2(1, 0), 1.9 * r, 0.6 * r, 16)]
		"bubblefrog": polys = [oval(p + Vector2(-0.62, -0.82) * r, Vector2(1, 0), 0.46 * r, 0.46 * r, 10), oval(p + Vector2(0.62, -0.82) * r, Vector2(1, 0), 0.46 * r, 0.46 * r, 10)]
		"matryoshka":
			fill = Color(CROWN, col.a)
			polys = [PackedVector2Array([p + Vector2(-0.9, -0.55) * r, p + Vector2(-1.05, -1.8) * r, p + Vector2(-0.5, -1.2) * r, p + Vector2(0.0, -2.0) * r,
				p + Vector2(0.5, -1.2) * r, p + Vector2(1.05, -1.8) * r, p + Vector2(0.9, -0.55) * r])]
		"marionette":   # (lines, no shape: the bar across over its head, a string down from each end)
			var bar := [p + Vector2(-1.6, -2.0) * r, p + Vector2(1.6, -2.0) * r]
			ci.draw_line(bar[0], bar[1], ink, w + 2.0 * u); ci.draw_line(bar[0], bar[1], col, w + 0.6 * u)
			for sx: float in [-1.0, 1.0]: ci.draw_line(p + Vector2(1.6 * sx, -2.0) * r, p + Vector2(0.7 * sx, -0.7) * r, col, w)
			return
	for q: PackedVector2Array in polys:
		ci.draw_colored_polygon(q, fill); var e := q.duplicate(); e.push_back(q[0]); ci.draw_polyline(e, ink, w)
	if type == "nutcracker": ci.draw_line(p + Vector2(-1.0, -1.0) * r, p + Vector2(1.0, -1.0) * r, ink, w)   # (his hat's brim)

## stage 5-1's ten, each a pin of its own shape as 5-3's (1.101.0), under the dot every foe is on a map: the fruit's leaf, the
## candy dispenser's tall case, the magnets' ㄱ, the saucer's wide plate, the pan's handle, the bear's two ears, the pepper
## pot's skirt, the penguin's block of ice, the dipping bird's top hat, the king's crown
static func kitchen_pin(ci, type: String, p: Vector2, r: float, col: Color, u: float) -> void:
	var ink := Color(PIN_INK, PIN_INK.a * col.a); var w := maxf(1.0, 1.0 * u); var polys: Array = []; var fill := col
	match type:
		"fruit": fill = Color(LEAF, col.a); polys = [oval(p + Vector2(0.55, -1.35) * r, Vector2(0.8, -0.6), 0.9 * r, 0.42 * r, 12)]
		"candybox": polys = [PackedVector2Array([p + Vector2(-0.62, 0.0) * r, p + Vector2(0.62, 0.0) * r, p + Vector2(0.78, 2.3) * r, p + Vector2(-0.78, 2.3) * r])]
		"hangul": polys = [PackedVector2Array([p + Vector2(-1.5, -1.5) * r, p + Vector2(1.6, -1.5) * r, p + Vector2(1.6, 1.7) * r, p + Vector2(0.75, 1.7) * r, p + Vector2(0.75, -0.65) * r, p + Vector2(-1.5, -0.65) * r])]
		"mugsaucer": polys = [oval(p + Vector2(0.0, 0.35 * r), Vector2(1, 0), 2.2 * r, 0.75 * r, 18)]
		"panegg": polys = [PackedVector2Array([p + Vector2(0.45, 0.95) * r, p + Vector2(0.95, 0.45) * r, p + Vector2(2.2, 1.7) * r, p + Vector2(1.7, 2.2) * r])]
		"gummy": polys = [oval(p + Vector2(-0.85, -0.9) * r, Vector2(1, 0), 0.58 * r, 0.58 * r, 12), oval(p + Vector2(0.85, -0.9) * r, Vector2(1, 0), 0.58 * r, 0.58 * r, 12)]
		"pepper": polys = [PackedVector2Array([p + Vector2(-0.6, -0.6) * r, p + Vector2(0.6, -0.6) * r, p + Vector2(1.45, 1.75) * r, p + Vector2(-1.45, 1.75) * r])]
		"icepenguin": polys = [PackedVector2Array(range(6).map(func(i: int) -> Vector2: return p + Vector2.from_angle(TAU * i / 6.0) * 1.65 * r))]
		"dipbird": polys = [PackedVector2Array([p + Vector2(-1.35, -0.6) * r, p + Vector2(-0.7, -0.75) * r, p + Vector2(-0.75, -2.1) * r, p + Vector2(0.75, -2.1) * r, p + Vector2(0.7, -0.75) * r, p + Vector2(1.35, -0.6) * r])]
		"cooker": living_pin(ci, "matryoshka", p, r, col, u); return
	for q: PackedVector2Array in polys:
		ci.draw_colored_polygon(q, fill); var e := q.duplicate(); e.push_back(q[0]); ci.draw_polyline(e, ink, w)

## a round glow: rings of colour from the middle out, as the canvas's radial gradient
static func _radial(ci, c: Vector2, r: float, stops: Array) -> void:
	var n := 20
	for si in stops.size() - 1:
		var r0: float = r * float(stops[si][0]); var r1: float = r * float(stops[si + 1][0]); var c0: Color = stops[si][1]; var c1: Color = stops[si + 1][1]
		for i in n:
			var a0 := TAU * i / n; var a1 := TAU * (i + 1) / n
			var pts := PackedVector2Array([c + Vector2(cos(a0), sin(a0)) * r0, c + Vector2(cos(a0), sin(a0)) * r1, c + Vector2(cos(a1), sin(a1)) * r1, c + Vector2(cos(a1), sin(a1)) * r0])
			if r0 <= 0.0: ci.draw_polygon(PackedVector2Array([c, pts[1], pts[2]]), PackedColorArray([c0, c1, c1]))
			else: ci.draw_polygon(pts, PackedColorArray([c0, c1, c1, c0]))

# ---------------- stage 6-1: a map nearly eight times as long as it is wide ----------------
## The Silverwood is 338 m from west to east and 44 m across (308 until 1.121.0). On the map's square it is folded once: the
## west half is the upper band, the east half the lower one (you cross the upper band from left to right, then the lower). A
## dashed line shows the fold (FOLD: the middle of its length). Only the path and the two bridges between the boughs cross it.
const STRIP_W := (ElfWood.X1 - ElfWood.X0) * 0.5; const STRIP_D := 48.0; const STRIP_GAP := 16.0
const FOLD := ElfWood.X0 + STRIP_W

## where a point of the ground is on the picture (o: the square's corner, k: pixels to the metre)
static func strip_at(o: Vector2, k: float, x: float, z: float) -> Vector2:
	var band := 0 if x < FOLD else 1; var top := ((STRIP_W + 2.0 * PAD) - (2.0 * STRIP_D + STRIP_GAP)) * 0.5 + 4.0
	return Vector2(o.x + (PAD + x - (ElfWood.X0 if band == 0 else FOLD)) * k, o.y + (top + band * (STRIP_D + STRIP_GAP) + z + STRIP_D * 0.5) * k)

## a box of the ground, on whichever band it lies (cut in two where it crosses the fold)
func _strip_rect(ci, o: Vector2, k: float, x0: float, z0: float, x1: float, z1: float, col: Color, filled := true, width := 1.0) -> void:
	for band in 2:
		var a := maxf(x0, ElfWood.X0 if band == 0 else FOLD); var b := minf(x1, FOLD - 0.001 if band == 0 else ElfWood.X1)
		if b <= a: continue
		var p := strip_at(o, k, a, z0); var q := strip_at(o, k, b, z1)
		ci.draw_rect(Rect2(p, Vector2(maxf(q.x - p.x, 1.0), maxf(q.y - p.y, 1.0))), col, filled, width if not filled else -1.0)

## a line along the ground (cut where it crosses the fold)
func _strip_line(ci, o: Vector2, k: float, a: Vector2, b: Vector2, col: Color, width: float) -> void:
	if (a.x < FOLD) != (b.x < FOLD):
		var t := (FOLD - a.x) / (b.x - a.x); var m := a.lerp(b, t)
		var west := a if a.x < FOLD else b; var east := b if a.x < FOLD else a
		ci.draw_line(strip_at(o, k, west.x, west.y), strip_at(o, k, FOLD - 0.001, m.y), col, width); ci.draw_line(strip_at(o, k, FOLD, m.y), strip_at(o, k, east.x, east.y), col, width)
	else: ci.draw_line(strip_at(o, k, a.x, a.y), strip_at(o, k, b.x, b.y), col, width)

func _draw_strip(ci, r: Rect2) -> void:
	var S := r.size.x; var o := r.position; var k := S / (STRIP_W + 2.0 * PAD); var kb := S / 1024.0; var u := S / 600.0
	var T: Dictionary = THEME[stage]; var w: World = game.world
	var live: bool = w != null and Store.map_of(game.stage) == stage and w.wood != null
	var at := func(x: float, z: float) -> Vector2: return strip_at(o, k, x, z)
	ci.draw_rect(r, Color(str(T.bg)))
	# the ground of each band: moss, the ravine and its stream, the tower's court of stone; a grid line every 20 m
	var WZ := ElfWood.WZ
	for seg: Array in [[ElfWood.X0, -66.0, "25382c"], [-66.0, 22.0, "2b4233"], [22.0, ElfWood.PIT_X0, "25382c"], [ElfWood.PIT_X0, ElfWood.PIT_X1, "131b1c"], [ElfWood.PIT_X1, ElfWood.COURT, "2d3832"], [ElfWood.COURT, ElfWood.X1, "3a3f47"]]:
		_strip_rect(ci, o, k, seg[0], -WZ, seg[1], WZ, Color(str(seg[2])))
	var g: Array = T.grid; var gc := Color(g[0] / 255.0, g[1] / 255.0, g[2] / 255.0, g[3]); var v := -140.0
	while v < ElfWood.X1:
		if absf(v - FOLD) > 0.5: ci.draw_line(at.call(v, -WZ), at.call(v, WZ), gc, maxf(1.0, kb))
		v += 20.0
	var pts := [[-128.0, 0.0], [-108.0, -2.0], [-90.0, 2.5], [-70.0, -1.0], [-44.0, 0.0], [-6.0, 0.0], [20.0, 1.0], [46.0, 0.0], [ElfWood.PIT_X0, 0.0], [ElfWood.PIT_X1, 0.0], [ElfWood.COURT + 1.0, 0.0]]
	for i in pts.size() - 1: _strip_line(ci, o, k, Vector2(pts[i][0], pts[i][1]), Vector2(pts[i + 1][0], pts[i + 1][1]), Color(0.56, 0.6, 0.55, 0.55), 3.2 * k)
	var sp := [[66.0, -22.0], [63.5, -15.0], [69.0, -6.0], [72.0, 3.0], [66.5, 11.0], [63.0, 18.0], [64.5, 22.0]]
	for i in sp.size() - 1: _strip_line(ci, o, k, Vector2(sp[i][0], sp[i][1]), Vector2(sp[i + 1][0], sp[i + 1][1]), Color(0.62, 0.83, 0.86, 0.75), 4.0 * k)
	# the steps down into the ravine and up out of it (hatched), the crystal bridge over it
	for st: Array in [[ElfWood.PIT_X0, 13.0, ElfWood.PIT_X0 + 10.0, 17.0], [ElfWood.PIT_X1 - 10.0, -17.0, ElfWood.PIT_X1, -13.0]]:
		_strip_rect(ci, o, k, st[0], st[1], st[2], st[3], Color("4c5652"))
		for i in 5: ci.draw_line(at.call(st[0] + 1.0 + i * 2.0, st[1]), at.call(st[0] + 1.0 + i * 2.0, st[3]), Color(0.1, 0.13, 0.13, 0.9), maxf(1.0, kb))
	_strip_rect(ci, o, k, ElfWood.PIT_X0, -3.0, ElfWood.PIT_X1, 3.0, Color("c3ccc8"))
	# what stands in the way (the trunks are drawn round, the tower by hand; planks up in the boughs are drawn after, see-through)
	var list: Array = Phys.colliders if live else []; var up: Array = []
	for b: Phys.Box in list:
		if b.ref != null or b.maxy <= 0.05 or w.wood.mirrors.has(b): continue
		var bw := b.maxx - b.minx; var bd := b.maxz - b.minz
		if bw * bd < 0.5 or bw > 100.0 or bd > 40.0: continue   # (slivers; the wood's edges)
		if Vector2((b.minx + b.maxx) * 0.5 - ElfWood.TC.x, (b.minz + b.maxz) * 0.5 - ElfWood.TC.y).length() < ElfWood.T_DECK + 1.0: continue
		if b.kind == "wood": up.push_back(b); continue
		if b.miny > 3.0 and b.maxy - b.miny < 1.0: continue   # (lintels, roofs)
		_strip_rect(ci, o, k, b.minx, b.minz, b.maxx, b.maxz, Color(str(T.blockHi if b.maxy > 5.0 else T.block)))
	# the moonwell's pavilion, the tower (its core, the stair round it, the library's gallery)
	var well := at.call(ElfWood.WELL.x, ElfWood.WELL.z) as Vector2
	ci.draw_circle(well, 8.0 * k, Color(0.8, 0.84, 0.82, 0.28)); ci.draw_arc(well, 8.0 * k, 0, TAU, 40, Color(str(T.wall)), 1.5 * u); ci.draw_circle(well, ElfWood.WELL_R * k, Color("8ff7ea"))
	var tc := at.call(ElfWood.TC.x, ElfWood.TC.y) as Vector2
	ci.draw_circle(tc, 21.0 * k, Color(1, 1, 1, 0.04)); ci.draw_arc(tc, 21.0 * k, deg_to_rad(100.0), deg_to_rad(260.0), 28, Color(str(T.block)), 2.0 * u)
	ci.draw_arc(tc, (ElfWood.T_CORE + ElfWood.T_DECK) * 0.5 * k, PI - deg_to_rad(262.0), PI, 40, Color(0.79, 0.83, 0.82, 0.5), (ElfWood.T_DECK - ElfWood.T_CORE) * k)
	ci.draw_arc(tc, (ElfWood.T_CORE + ElfWood.T_STAIR) * 0.5 * k, 0, TAU, 48, Color(str(T.block)), (ElfWood.T_STAIR - ElfWood.T_CORE) * k)
	ci.draw_circle(tc, ElfWood.T_CORE * k, Color(str(T.blockHi))); ci.draw_arc(tc, ElfWood.T_CORE * k, 0, TAU, 40, Color(str(T.wall)), 1.5 * u)
	if live:
		for q: Array in w.wood.trees: ci.draw_circle(at.call(q[0], q[1]), maxf(float(q[2]) * 0.82 * k, 2.0 * u), Color("dfe7e3"))
		for b: Phys.Box in up: _strip_rect(ci, o, k, b.minx, b.minz, b.maxx, b.maxz, Color(0.62, 0.42, 0.25, 0.78))
	# the border of each band, the fold between them, the names of the four parts of the way
	for band in 2:
		var p := at.call(ElfWood.X0 if band == 0 else FOLD, -WZ) as Vector2; var q := at.call(FOLD - 0.001 if band == 0 else ElfWood.X1, WZ) as Vector2
		ci.draw_rect(Rect2(p, q - p), Color(236 / 255.0, 230 / 255.0, 216 / 255.0, 0.5), false, 2.0 * kb)
	var f0 := at.call(FOLD - 0.001, 0.0) as Vector2; var f1 := at.call(FOLD, 0.0) as Vector2; var mid := (f0.y + f1.y) * 0.5; var fc := Color(SODIUM, 0.75)
	for seg: Array in [[f0 + Vector2(2.0 * u, 0), Vector2(f0.x + PAD * k * 0.6, f0.y)], [Vector2(f0.x + PAD * k * 0.6, f0.y), Vector2(f0.x + PAD * k * 0.6, mid)], [Vector2(f0.x + PAD * k * 0.6, mid), Vector2(f1.x - PAD * k * 0.6, mid)],
			[Vector2(f1.x - PAD * k * 0.6, mid), Vector2(f1.x - PAD * k * 0.6, f1.y)], [Vector2(f1.x - PAD * k * 0.6, f1.y), f1 - Vector2(2.0 * u, 0)]]:
		ci.draw_dashed_line(seg[0], seg[1], fc, 1.6 * u, 5.0 * u)
	ci.draw_colored_polygon(PackedVector2Array([f1 + Vector2(-1.0 * u, 0), f1 + Vector2(-7.0 * u, -4.0 * u), f1 + Vector2(-7.0 * u, 4.0 * u)]), fc)
	for nm: Array in [["은빛 경계림", ElfWood.X0], ["달샘 회랑", -66.0], ["공명 수정 협곡", 22.0], ["대마법사의 탑", ElfWood.COURT]]:
		var p := at.call(float(nm[1]), -WZ) as Vector2
		ci.draw_line(p, p - Vector2(0, 9.0 * u), Color(INKC, 0.6), 1.2 * u); _text(ci, f_bold, str(nm[0]), p.x + 5.0 * u, p.y - 9.0 * u, roundi(12.0 * u), INKC, "left", 3.5 * u, Color(13 / 255.0, 18 / 255.0, 32 / 255.0, 0.9))
	# north and the scale, on chips in the picture's corners
	var edge := PAD * k + 8.0 * u; var bar := 20.0
	ci.draw_rect(Rect2(o.x + edge, o.y + edge, 40.0 * u, 22.0 * u), CHIP); _text(ci, f_mono, "N ↑", o.x + edge + 20.0 * u, o.y + edge + 11.5 * u, roundi(13.0 * u), INKC)
	var bw2 := bar * k + 16.0 * u; var sc_x := o.x + S - edge - bw2
	ci.draw_rect(Rect2(sc_x, o.y + S - edge - 30.0 * u, bw2, 30.0 * u), CHIP); ci.draw_rect(Rect2(sc_x + bw2 - 8.0 * u - bar * k, o.y + S - edge - 9.0 * u, bar * k, 2.5 * u), INKC)
	_text(ci, f_mono, "%dm" % int(bar), sc_x + bw2 - 8.0 * u, o.y + S - edge - 19.0 * u, roundi(11.0 * u), INKC, "right")
	if not live: return
	# what the place does: the moonwell, the portals (each with where it takes you), the puffballs, the amplifying circle
	_tag(ci, "달샘", well.x, well.y - 12.0 * u, u, Color("8ff7ea"))
	for q: Dictionary in w.wood.portals:
		var a := at.call((q.a as Vector3).x, (q.a as Vector3).z) as Vector2; var b := at.call((q.b as Vector3).x, (q.b as Vector3).z) as Vector2
		ci.draw_dashed_line(a, b, Color(0.72, 0.57, 1.0, 0.7), 1.2 * u, 3.0 * u); ci.draw_arc(a, 4.5 * u, 0, TAU, 20, Color("b892ff"), 2.0 * u); ci.draw_circle(b, 2.4 * u, Color("b892ff"))
	for q: Dictionary in w.wood.puffs:
		if q.c != null: ci.draw_circle(at.call(float(q.x), float(q.z)), 2.6 * u, Color("a56bff")); ci.draw_arc(at.call(float(q.x), float(q.z)), 2.6 * u, 0, TAU, 12, Color("e6d4ff"), 1.0 * u)
	ci.draw_arc(at.call(ElfWood.AMP.x, ElfWood.AMP.z), maxf(ElfWood.AMP_R * k, 4.0 * u), 0, TAU, 24, Color("ffd66b"), 1.6 * u)
	# where you start
	var s0: Dictionary = w.start; var sq := at.call(float(s0.x), float(s0.z)) as Vector2
	if game.team_rm() == null:   # (on your own)
		ci.draw_circle(sq, 11.0 * u, Color(242 / 255.0, 163 / 255.0, 58 / 255.0, 0.18)); ci.draw_arc(sq, 11.0 * u, 0, TAU, 40, SODIUM, 2.0 * u)
		_tag(ci, "시작하는 곳", sq.x + 15.0 * u, sq.y + 0.5 * u, u, SODIUM, "left")
	else:   # a realm battle: what the match is about, and everyone of both sides
		for q: Dictionary in game.rm.mode.tac():
			var mp := at.call(float(q.x), float(q.z)) as Vector2; var mc := Color(str(q.c)); var mr := maxf(float(q.r) * k, 5.0 * u)
			ci.draw_circle(mp, mr, Color(mc, 0.16)); ci.draw_arc(mp, mr, 0, TAU, 28, mc, 1.8 * u); _tag(ci, str(q.label), mp.x, mp.y - mr - 7.0 * u, u, mc)
		for f in game.rm.all:
			if f.brain.has("proxy"): continue   # (on your own: the stage's enemies are drawn as themselves)
			if f.me or not f.alive: continue
			var fp := at.call(f.pos.x, f.pos.z) as Vector2
			ci.draw_circle(fp, 3.4 * u, Color("5f9cff") if f.team == "us" else Color("ff5260")); ci.draw_arc(fp, 3.4 * u, 0, TAU, 16, Color(0.05, 0.08, 0.15, 0.9), 1.0 * u)
			if f.carrying: ci.draw_arc(fp, 6.0 * u, 0, TAU, 16, Color("ff9a3a"), 1.6 * u)
	for e: Enemies.Foe in game.enemies.list:
		if not e.alive: continue
		var ep := at.call(e.pos.x, e.pos.z) as Vector2
		if e.boss:
			ci.draw_circle(ep, 7.0 * u, Color("ff2d3d")); ci.draw_arc(ep, 7.0 * u, 0, TAU, 28, Color.WHITE, 1.6 * u); _tag(ci, "보스", ep.x, ep.y - 13.0 * u, u, Color.WHITE)
		else:
			ci.draw_circle(ep, 3.2 * u, enemy_color(e))
			if e.alert: ci.draw_arc(ep, 3.2 * u + 2.0 * u, 0, TAU, 24, Color.WHITE, 1.2 * u)
	pals(ci, at, u)
	var pl: Player = game.player; var pp := at.call(pl.pos.x, pl.pos.z) as Vector2; var ang := atan2(-cos(pl.yaw), -sin(pl.yaw))
	var fov := deg_to_rad(cam.fov if cam != null else 75.0) * 0.6; var cone := PackedVector2Array([pp]); var cc := PackedColorArray([Color(ME, 0.45)])
	for i in 17:
		var a := ang - fov / 2.0 + fov * i / 16.0; cone.push_back(pp + Vector2(cos(a), sin(a)) * 60.0 * u); cc.push_back(Color(ME, 0.0))
	ci.draw_polygon(cone, cc)
	var rot := func(p: Vector2) -> Vector2: return pp + p.rotated(ang) * u
	var arrow := PackedVector2Array([rot.call(Vector2(11, 0)), rot.call(Vector2(-7, 7)), rot.call(Vector2(-3, 0)), rot.call(Vector2(-7, -7))])
	ci.draw_colored_polygon(arrow, ME); arrow.push_back(arrow[0]); ci.draw_polyline(arrow, Color("0d1220"), 1.5 * u)

# ---------------- 6-A, the road: folded in two as 6-1's wood ----------------
const ROAD_W := 186.0; const ROAD_D := 64.0; const ROAD_GAP := 14.0

## where a point of the road is on the picture: its west half on the upper band, its east half on the lower
static func road_at(o: Vector2, k: float, x: float, z: float) -> Vector2:
	var band := 0 if x < 0.0 else 1; var top := ((ROAD_W + 2.0 * PAD) - (2.0 * ROAD_D + ROAD_GAP)) * 0.5 + 4.0
	return Vector2(o.x + (PAD + x - (DemonRoad.X0 if band == 0 else 0.0)) * k, o.y + (top + band * (ROAD_D + ROAD_GAP) + z + ROAD_D * 0.5) * k)

func _road_rect(ci, o: Vector2, k: float, x0: float, z0: float, x1: float, z1: float, col: Color, filled := true, width := 1.0) -> void:
	for band in 2:
		var a := maxf(x0, DemonRoad.X0 if band == 0 else 0.0); var b := minf(x1, -0.001 if band == 0 else DemonRoad.X1)
		if b <= a: continue
		var p := road_at(o, k, a, z0); var q := road_at(o, k, b, z1)
		ci.draw_rect(Rect2(p, Vector2(maxf(q.x - p.x, 1.0), maxf(q.y - p.y, 1.0))), col, filled, width if not filled else -1.0)

func _draw_road(ci, r: Rect2) -> void:
	var S := r.size.x; var o := r.position; var k := S / (ROAD_W + 2.0 * PAD); var kb := S / 1024.0; var u := S / 600.0
	var T: Dictionary = THEME[stage]; var w: World = game.world
	var live: bool = w != null and Store.map_of(game.stage) == stage and w.road != null
	var at := func(x: float, z: float) -> Vector2: return road_at(o, k, x, z)
	ci.draw_rect(r, Color(str(T.bg)))
	var WZ := DemonRoad.WZ
	# the ground: the camp's grass, the ash before the chasm, the lava beyond its cliff
	for seg: Array in [[DemonRoad.X0, -128.0, "2a3a26"], [-128.0, DemonRoad.CLIFF, "37302f"], [DemonRoad.CLIFF, DemonRoad.X1, "4a160c"]]:
		_road_rect(ci, o, k, seg[0], -WZ, seg[1], WZ, Color(str(seg[2])))
	var g: Array = T.grid; var gc := Color(g[0] / 255.0, g[1] / 255.0, g[2] / 255.0, g[3]); var v := -180.0
	while v < DemonRoad.X1:
		if absf(v) > 0.5: ci.draw_line(at.call(v, -WZ), at.call(v, WZ), gc, maxf(1.0, kb))
		v += 20.0
	# the bridge's planks, its landing, the tower's rock, the high bridge, the altar's floor
	var C_STONE := Color("3a3442"); var C_WOOD := Color("6a4a30")
	_road_rect(ci, o, k, DemonRoad.CLIFF, -DemonRoad.BR_W, DemonRoad.BR_X1, DemonRoad.BR_W, C_WOOD)
	_road_rect(ci, o, k, float(DemonRoad.MID[0]), -float(DemonRoad.MID[2]), float(DemonRoad.MID[1]), float(DemonRoad.MID[2]), C_STONE)
	_road_rect(ci, o, k, float(DemonRoad.ISLE[0]), -float(DemonRoad.ISLE[2]), float(DemonRoad.ISLE[1]), float(DemonRoad.ISLE[2]), Color("3b2f2c"))
	_road_rect(ci, o, k, DemonRoad.HB_X0, -DemonRoad.HB_W, DemonRoad.AC.x - DemonRoad.AR + 1.0, DemonRoad.HB_W, C_STONE)
	var ac := at.call(DemonRoad.AC.x, DemonRoad.AC.y) as Vector2; var rim_down: bool = live and w.road.rim_down
	ci.draw_circle(ac, (DemonRoad.AR_SMALL if rim_down else DemonRoad.AR) * k, Color("2b2733")); ci.draw_arc(ac, (DemonRoad.AR_SMALL if rim_down else DemonRoad.AR) * k, 0, TAU, 48, Color(str(T.wall)), 1.5 * u)
	ci.draw_arc(ac, 9.8 * k, 0, TAU, 40, Color(1.0, 0.2, 0.25, 0.5), 1.2 * u)
	# the tower: its wall, the stair round the inside, the well
	var tc := at.call(DemonRoad.TC.x, DemonRoad.TC.y) as Vector2
	ci.draw_arc(tc, (DemonRoad.T_IN + DemonRoad.T_OUT) * 0.5 * k, 0, TAU, 48, Color(str(T.blockHi)), (DemonRoad.T_OUT - DemonRoad.T_IN) * k)
	ci.draw_arc(tc, (DemonRoad.T_STAIR + DemonRoad.T_IN) * 0.5 * k, 0, TAU, 48, Color(str(T.block)), (DemonRoad.T_IN - DemonRoad.T_STAIR) * k)
	ci.draw_circle(tc, DemonRoad.T_STAIR * k, Color("1d1a22")); ci.draw_circle(tc, 2.4 * k, Color(0.69, 0.29, 1.0, 0.55))
	# what stands in the way (the gate's ramparts and rubble, the pillars, the walls: drawn by height)
	var list: Array = Phys.colliders if live else []
	for b: Phys.Box in list:
		if b.maxy <= 0.6 or b.maxy - b.miny < 0.6 or RuneTower.is_it(b): continue
		var bw := b.maxx - b.minx; var bd := b.maxz - b.minz
		if bw > 120.0 or bd > 50.0 or bw * bd < 0.2: continue   # (the map's edges; slivers)
		if b.minx > DemonRoad.TC.x - DemonRoad.T_OUT - 1.0 and b.maxx < DemonRoad.TC.x + DemonRoad.T_OUT + 1.0 and absf((b.minz + b.maxz) * 0.5) < DemonRoad.T_OUT + 1.0: continue   # (the tower's drawn by hand)
		if b.miny > 3.0: continue   # (what is up in the air: the high bridge and the altar are drawn by hand)
		_road_rect(ci, o, k, b.minx, b.minz, b.maxx, b.maxz, Color(str(T.blockHi if b.maxy - b.miny > 4.0 else T.block)))
	if live:
		var rd: DemonRoad = w.road
		for p: Dictionary in rd.pillars:
			var pp := at.call((p.at as Vector3).x, (p.at as Vector3).z) as Vector2
			if p.up: ci.draw_rect(Rect2(pp - Vector2(1.1, 1.1) * k, Vector2(2.2, 2.2) * k), Color(str(T.blockHi)))
			else: ci.draw_rect(Rect2(pp - Vector2(1.1, 1.1) * k, Vector2(2.2, 2.2) * k), Color(str(T.block)), false, 1.0 * u)
		for c: Vector3 in rd.cools: ci.draw_circle(at.call(c.x, c.z), 2.4 * k, Color(0.42, 0.85, 1.0, 0.7))
		for c: Vector3 in rd.pads: ci.draw_arc(at.call(c.x, c.z), 2.2 * k, 0, TAU, 20, Color("b04aff"), 1.6 * u)
		# the camp: the rune altar, the blessing circle, the supply crates
		ci.draw_rect(Rect2(at.call(rd.altar_at.x - 1.2, rd.altar_at.z - 0.8), Vector2(2.4, 1.6) * k), Color("8ff7ea"))
		ci.draw_arc(at.call(rd.bless_at.x, rd.bless_at.z), 3.6 * k, 0, TAU, 28, Color("8ff7ea"), 1.6 * u)
		for c: Vector3 in rd.crates: ci.draw_rect(Rect2(at.call(c.x - 0.7, c.z - 0.5), Vector2(1.4, 1.0) * k), Color("e0b050"))
		# the seals still up: red across the way
		for q: Dictionary in rd.seals:
			if q.open: continue
			var b2: Phys.Box = q.box
			ci.draw_line(at.call((b2.minx + b2.maxx) * 0.5, b2.minz), at.call((b2.minx + b2.maxx) * 0.5, b2.maxz), Color("ff3a4a"), 3.0 * u)
	# the border of each band, the fold between them, the names of the five parts of the way
	for band in 2:
		var p := at.call(DemonRoad.X0 if band == 0 else 0.0, -WZ) as Vector2; var q := at.call(-0.001 if band == 0 else DemonRoad.X1, WZ) as Vector2
		ci.draw_rect(Rect2(p, q - p), Color(236 / 255.0, 230 / 255.0, 216 / 255.0, 0.5), false, 2.0 * kb)
	var f0 := at.call(-0.001, 0.0) as Vector2; var f1 := at.call(0.0, 0.0) as Vector2; var mid := (f0.y + f1.y) * 0.5; var fc := Color(SODIUM, 0.75)
	for seg: Array in [[f0 + Vector2(2.0 * u, 0), Vector2(f0.x + PAD * k * 0.6, f0.y)], [Vector2(f0.x + PAD * k * 0.6, f0.y), Vector2(f0.x + PAD * k * 0.6, mid)], [Vector2(f0.x + PAD * k * 0.6, mid), Vector2(f1.x - PAD * k * 0.6, mid)],
			[Vector2(f1.x - PAD * k * 0.6, mid), Vector2(f1.x - PAD * k * 0.6, f1.y)], [Vector2(f1.x - PAD * k * 0.6, f1.y), f1 - Vector2(2.0 * u, 0)]]:
		ci.draw_dashed_line(seg[0], seg[1], fc, 1.6 * u, 5.0 * u)
	for nm: Array in [["숲속 캠프", DemonRoad.X0], ["무너진 외성문", DemonRoad.GATE_X0], ["용암 사슬 다리", DemonRoad.CLIFF], ["마탑", DemonRoad.ISLE[0]], ["심연의 제단", DemonRoad.HB_X1]]:
		var p := at.call(float(nm[1]), -WZ) as Vector2
		ci.draw_line(p, p - Vector2(0, 9.0 * u), Color(INKC, 0.6), 1.2 * u); _text(ci, f_bold, str(nm[0]), p.x + 5.0 * u, p.y - 9.0 * u, roundi(12.0 * u), INKC, "left", 3.5 * u, Color(13 / 255.0, 18 / 255.0, 32 / 255.0, 0.9))
	var edge := PAD * k + 8.0 * u; var bar := 20.0
	ci.draw_rect(Rect2(o.x + edge, o.y + edge, 40.0 * u, 22.0 * u), CHIP); _text(ci, f_mono, "N ↑", o.x + edge + 20.0 * u, o.y + edge + 11.5 * u, roundi(13.0 * u), INKC)
	var bw2 := bar * k + 16.0 * u; var sc_x := o.x + S - edge - bw2
	ci.draw_rect(Rect2(sc_x, o.y + S - edge - 30.0 * u, bw2, 30.0 * u), CHIP); ci.draw_rect(Rect2(sc_x + bw2 - 8.0 * u - bar * k, o.y + S - edge - 9.0 * u, bar * k, 2.5 * u), INKC)
	_text(ci, f_mono, "%dm" % int(bar), sc_x + bw2 - 8.0 * u, o.y + S - edge - 19.0 * u, roundi(11.0 * u), INKC, "right")
	if not live: return
	# the raid: its marks (the checkpoints, the lords), the party in blue, the demons in red
	if game.rm != null:
		for q: Dictionary in game.rm.mode.tac():
			var mp := at.call(float(q.x), float(q.z)) as Vector2; var mc := Color(str(q.c)); var mr := maxf(float(q.r) * k, 4.0 * u)
			ci.draw_circle(mp, mr, Color(mc, 0.18)); ci.draw_arc(mp, mr, 0, TAU, 24, mc, 1.6 * u); _tag(ci, str(q.label), mp.x, mp.y + mr + 7.0 * u, u, mc)
		for f in game.rm.all:
			if f.brain.has("proxy"): continue   # (on your own: the stage's enemies are drawn as themselves)
			if f.me or not f.alive: continue
			var fp := at.call(f.pos.x, f.pos.z) as Vector2
			ci.draw_circle(fp, 3.0 * u, Color("5f9cff") if f.team == "us" else Color("ff5260")); ci.draw_arc(fp, 3.0 * u, 0, TAU, 14, Color(0.05, 0.08, 0.15, 0.9), 1.0 * u)
	var pl: Player = game.player; var pp2 := at.call(pl.pos.x, pl.pos.z) as Vector2; var ang := atan2(-cos(pl.yaw), -sin(pl.yaw))
	var fov := deg_to_rad(cam.fov if cam != null else 75.0) * 0.6; var cone := PackedVector2Array([pp2]); var cc := PackedColorArray([Color(ME, 0.45)])
	for i in 17:
		var a := ang - fov / 2.0 + fov * i / 16.0; cone.push_back(pp2 + Vector2(cos(a), sin(a)) * 50.0 * u); cc.push_back(Color(ME, 0.0))
	ci.draw_polygon(cone, cc)
	var rot := func(p: Vector2) -> Vector2: return pp2 + p.rotated(ang) * u
	var arrow := PackedVector2Array([rot.call(Vector2(11, 0)), rot.call(Vector2(-7, 7)), rot.call(Vector2(-3, 0)), rot.call(Vector2(-7, -7))])
	ci.draw_colored_polygon(arrow, ME); arrow.push_back(arrow[0]); ci.draw_polyline(arrow, Color("0d1220"), 1.5 * u)

# ---------------- stage 6-B: the caldera, drawn round ----------------
## The three rings from above: the gallery's two halves and the spires at their ends (up), the ring's four arcs, the
## bridges and the sanctum (the middle), the stones of the trench (down), the lava under it all. Each tier its own shade,
## lighter the higher; the gates, chains, troughs and rings marked; the demons, the inquisitor and you over it
func _draw_caldera(ci, r: Rect2) -> void:
	var S := r.size.x; var o := r.position; var k := S / (2.0 * (H + PAD)); var kb := S / 1024.0; var u := S / 600.0
	var T: Dictionary = THEME[stage]; var w: World = game.world
	var live: bool = w != null and Store.map_of(game.stage) == stage and w.altar != null
	var at := func(x: float, z: float) -> Vector2: return Vector2(o.x + (x + H + PAD) * k, o.y + (z + H + PAD) * k)
	var c0 := at.call(0.0, 0.0) as Vector2
	var arc := func(r0: float, r1: float, a0: float, a1: float, col: Color) -> void:
		var n := maxi(4, int((a1 - a0) / 3.0)); var pts := PackedVector2Array()
		for i in n + 1: var a := deg_to_rad(lerpf(a0, a1, float(i) / n)); pts.push_back(c0 + Vector2(cos(a), sin(a)) * r1 * k)
		for i in n + 1: var a := deg_to_rad(lerpf(a1, a0, float(i) / n)); pts.push_back(c0 + Vector2(cos(a), sin(a)) * r0 * k)
		ci.draw_colored_polygon(pts, col)
	ci.draw_rect(r, Color(str(T.bg)))
	var tide: bool = live and w.altar.tide > 0.5
	_radial(ci, c0, (Caldera.RIM_R + 1.0) * k, [[0.0, Color("7a2a0e")], [0.6, Color("5a1c0a")], [1.0, Color("3a1008")]])   # the lava
	arc.call(Caldera.RIM_R, Caldera.RIM_R + 2.0, 0.0, 360.0, Color("2b2228"))   # the caldera's wall
	# down: the trench's stones (under the lava once the tide is up)
	if live:
		for st: Dictionary in w.altar.stones:
			var sp := at.call((st.at as Vector3).x, (st.at as Vector3).z) as Vector2
			var rr := float(st.r) * k; var hexs := PackedVector2Array()   # (a stone: six-sided, as its pillar is cut)
			for j in 6: hexs.push_back(sp + Vector2(cos(j * TAU / 6.0), sin(j * TAU / 6.0)) * rr)
			if tide: hexs.push_back(hexs[0]); ci.draw_polyline(hexs, Color(0.9, 0.4, 0.2, 0.35), 1.0 * u)
			else: ci.draw_colored_polygon(hexs, Color("4a3c36"))
	# the middle: the ring's arcs, the foundries, the bridges, the sanctum and its cooling circle
	var mid := Color("3e3846"); var hi := Color("5a5266")
	for side: String in Caldera.ARCS:
		var m := float(Caldera.ARCS[side]); arc.call(Caldera.RING_R0, Caldera.RING_R1, m - 45.0 + Caldera.GAP_DEG * 0.5, m + 45.0 - Caldera.GAP_DEG * 0.5, mid)
		var d := Caldera.at_deg(m, 1.0, 0.0); var tn := Vector3(-d.z, 0, d.x) * Caldera.BRIDGE_W * 0.5
		var a0 := d * (Caldera.DAIS_A - 0.3); var a1 := d * (Caldera.RING_R0 + 0.6)
		ci.draw_colored_polygon(PackedVector2Array([at.call((a0 - tn).x, (a0 - tn).z), at.call((a1 - tn).x, (a1 - tn).z), at.call((a1 + tn).x, (a1 + tn).z), at.call((a0 + tn).x, (a0 + tn).z)]), Color("55575c"))
	for side: String in Caldera.TERRACE:   # the bases' terraces behind the foundries, their rings of runes
		var sg := 1.0 if side == "e" else -1.0; var tx0 := minf(sg * float(Caldera.TER_X[0]), sg * float(Caldera.TER_X[1])); var tx1 := maxf(sg * float(Caldera.TER_X[0]), sg * float(Caldera.TER_X[1]))
		ci.draw_rect(Rect2(at.call(tx0, -Caldera.TER_Z), Vector2(tx1 - tx0, Caldera.TER_Z * 2.0) * k), mid)
		ci.draw_arc(at.call((Caldera.TERRACE[side] as Vector3).x, 0.0), Caldera.BASE_R * k, 0, TAU, 32, Color(1.0, 0.32, 0.25, 0.55), 1.2 * u)
	var R := Caldera.DAIS_A / cos(PI / 8.0); var oct := PackedVector2Array()
	for j in 8: var a := deg_to_rad(22.5 + j * 45.0); oct.push_back(c0 + Vector2(cos(a), sin(a)) * R * k)
	ci.draw_colored_polygon(oct, mid); oct.push_back(oct[0]); ci.draw_polyline(oct, Color(1.0, 0.3, 0.2, 0.55), 1.2 * u)
	ci.draw_circle(c0, Caldera.COOL_R * k, Color(0.42, 0.85, 1.0, 0.45))
	if live:
		for f: Dictionary in w.altar.floats:   # the tide's slabs, once they are up
			if not bool(f.up) and w.altar.tide < 0.5: continue
			var d := Caldera.at_deg(float(f.deg), 1.0, 0.0); var tn := Vector3(-d.z, 0, d.x) * Caldera.FLOAT_W * 0.5; var a0 := d * Caldera.FLOAT_IN; var a1 := d * Caldera.FLOAT_OUT
			ci.draw_colored_polygon(PackedVector2Array([at.call((a0 - tn).x, (a0 - tn).z), at.call((a1 - tn).x, (a1 - tn).z), at.call((a1 + tn).x, (a1 + tn).z), at.call((a0 + tn).x, (a0 + tn).z)]), mid)
		for side: String in Caldera.FOUNDRY:
			var fc: Vector3 = Caldera.FOUNDRY[side]; var p := at.call(fc.x - 4.5, fc.z - 6.5) as Vector2
			ci.draw_rect(Rect2(p, Vector2(9.0, 13.0) * k), hi); ci.draw_rect(Rect2(at.call(fc.x - 4.5, fc.z - 1.3), Vector2(9.0, 2.6) * k), Color("2a2430"))
		for q: Vector3 in w.altar.troughs: ci.draw_rect(Rect2(at.call(q.x - 0.5, q.z - 1.5), Vector2(1.0, 3.0) * k), Color("3ad0ff"))
		for sp: Dictionary in w.altar.openings: ci.draw_rect(Rect2(at.call(float(sp.x0), float(sp.z0)), Vector2(float(sp.x1) - float(sp.x0), float(sp.z1) - float(sp.z0)) * k), mid)
	# up: the gallery's two halves and the spires at their ends, the hellfire rings on its edge
	var top := Color("6e6478")
	for side: String in Caldera.GALLERY: arc.call(Caldera.GAL_R0, Caldera.GAL_R1, float(Caldera.GALLERY[side][0]), float(Caldera.GALLERY[side][1]), top)
	if live and w.altar.bays:   # the summon battle: the four niches cut into the wall (the terraces' height, the gallery's)
		for race: String in Caldera.BAYS:
			var b := Caldera.bay_box(race, Caldera.BAY_IN, Caldera.BAY_BACK, -Caldera.BAY_W, Caldera.BAY_W)
			ci.draw_rect(Rect2(at.call(float(b.x0), float(b.z0)), Vector2(float(b.x1) - float(b.x0), float(b.z1) - float(b.z0)) * k), mid if Caldera.bay_y(race) < Caldera.GAL_Y - 1.0 else top)
	if live:
		for sp: Dictionary in w.altar.spires:
			var b: Dictionary = sp.box; ci.draw_rect(Rect2(at.call(float(b.x0), float(b.z0)), Vector2(float(b.x1) - float(b.x0), float(b.z1) - float(b.z0)) * k), Color("8a7f96"))
		for q: Dictionary in w.altar.amps: ci.draw_arc(at.call((q.at as Vector3).x, (q.at as Vector3).z), 1.5 * k + 1.5 * u, 0, TAU, 16, Color("ffb347"), 1.6 * u)
		for c: Dictionary in w.altar.chains: ci.draw_circle(at.call((c.at as Vector3).x, (c.at as Vector3).z), 2.2 * u, Color("c9c2b8"))
		for g: String in Caldera.GATES:
			var gp := at.call((Caldera.GATES[g] as Vector3).x, (Caldera.GATES[g] as Vector3).z) as Vector2; var gt := at.call((Caldera.GATE_TO[g] as Vector3).x, (Caldera.GATE_TO[g] as Vector3).z) as Vector2
			ci.draw_dashed_line(gp, gt, Color(1.0, 0.2, 0.25, 0.6), 1.4 * u, 4.0 * u)
			ci.draw_circle(gp, 4.0 * u, Color(1.0, 0.15, 0.2, 0.85)); _tag(ci, "차원문", gp.x + 14.0 * u, gp.y, u, Color("ff8a90"), "left")
	# the tiers' names (the gallery's just inside it, clear of the boss on its north end); the start
	_tag(ci, "상층 · 감시 회랑", c0.x, (at.call(0.0, -45.0) as Vector2).y, u, Color("d8d0e4"))
	_tag(ci, "중층 · 심연 제단", c0.x, (at.call(0.0, -36.0) as Vector2).y, u, Color("c4bccc"))
	_tag(ci, "하층 · 유황 협곡" + (" (잠김)" if tide else ""), c0.x, (at.call(0.0, -24.5) as Vector2).y, u, Color("ffb090") if tide else Color("b0a49a"))
	var edge := PAD * k + 8.0 * u; var bar := 20.0
	ci.draw_rect(Rect2(o.x + edge, o.y + edge, 40.0 * u, 22.0 * u), CHIP); _text(ci, f_mono, "N ↑", o.x + edge + 20.0 * u, o.y + edge + 11.5 * u, roundi(13.0 * u), INKC)
	var bw2 := bar * k + 16.0 * u; var sc_x := o.x + S - edge - bw2
	ci.draw_rect(Rect2(sc_x, o.y + S - edge - 30.0 * u, bw2, 30.0 * u), CHIP); ci.draw_rect(Rect2(sc_x + bw2 - 8.0 * u - bar * k, o.y + S - edge - 9.0 * u, bar * k, 2.5 * u), INKC)
	_text(ci, f_mono, "%dm" % int(bar), sc_x + bw2 - 8.0 * u, o.y + S - edge - 19.0 * u, roundi(11.0 * u), INKC, "right")
	if not live: return
	if game.team_rm() != null:   # a team battle on the caldera: the match's marks, the two sides (blue ours, red theirs)
		for q: Dictionary in game.rm.mode.tac():
			var mp := at.call(float(q.x), float(q.z)) as Vector2; var mc := Color(str(q.c)); var mr := maxf(float(q.r) * k, 4.0 * u)
			ci.draw_circle(mp, mr, Color(mc, 0.18)); ci.draw_arc(mp, mr, 0, TAU, 24, mc, 1.6 * u); _tag(ci, str(q.label), mp.x, mp.y + mr + 7.0 * u, u, mc)
		for f in game.rm.all:
			if f.brain.has("proxy"): continue   # (on your own: the stage's enemies are drawn as themselves)
			if f.me or not f.alive: continue
			var fp := at.call(f.pos.x, f.pos.z) as Vector2
			ci.draw_circle(fp, 3.2 * u, Color("5f9cff") if f.team == "us" else Color("ff5260")); ci.draw_arc(fp, 3.2 * u, 0, TAU, 14, Color(0.05, 0.08, 0.15, 0.9), 1.0 * u)
	var s0: Dictionary = w.start; var spp := at.call(s0.x, s0.z) as Vector2
	if game.team_rm() == null:
		ci.draw_circle(spp, 9.0 * u, Color(242 / 255.0, 163 / 255.0, 58 / 255.0, 0.18)); ci.draw_arc(spp, 9.0 * u, 0, TAU, 32, SODIUM, 2.0 * u)
		_tag(ci, "시작 · 서쪽 용광로", spp.x, spp.y + 16.0 * u, u, SODIUM)
	for e: Enemies.Foe in game.enemies.list:
		if not e.alive: continue
		var ep := at.call(e.pos.x, e.pos.z) as Vector2
		if e.boss:
			ci.draw_circle(ep, 7.0 * u, Color("ff2d3d")); ci.draw_arc(ep, 7.0 * u, 0, TAU, 28, Color.WHITE, 1.6 * u); _tag(ci, "고문관", ep.x, ep.y - 13.0 * u, u, Color.WHITE)
		else:
			var rr := (4.2 if e.type == "dm_warden" else 3.2) * u
			ci.draw_circle(ep, rr, enemy_color(e))
			if e.alert: ci.draw_arc(ep, rr + 2.0 * u, 0, TAU, 24, Color.WHITE, 1.2 * u)
	pals(ci, at, u)
	var pl: Player = game.player; var pp := at.call(pl.pos.x, pl.pos.z) as Vector2; var ang := atan2(-cos(pl.yaw), -sin(pl.yaw))
	var fov := deg_to_rad(cam.fov if cam != null else 75.0) * 0.6; var cone := PackedVector2Array([pp]); var cc := PackedColorArray([Color(ME, 0.45)])
	for i in 17:
		var a := ang - fov / 2.0 + fov * i / 16.0; cone.push_back(pp + Vector2(cos(a), sin(a)) * 60.0 * u); cc.push_back(Color(ME, 0.0))
	ci.draw_polygon(cone, cc)
	var rot := func(p: Vector2) -> Vector2: return pp + p.rotated(ang) * u
	var arrow := PackedVector2Array([rot.call(Vector2(11, 0)), rot.call(Vector2(-7, 7)), rot.call(Vector2(-3, 0)), rot.call(Vector2(-7, -7))])
	ci.draw_colored_polygon(arrow, ME); arrow.push_back(arrow[0]); ci.draw_polyline(arrow, Color("0d1220"), 1.5 * u)

# ---------------- the legend ----------------
## the legend's items: [kind, text, colour, letter]; drawn by legend_icon
func legend(live: bool) -> Array:
	var lab := stage == 3 or stage == 8; var out := []
	if stage == Store.ST_KOREA:   # (stage 8: a war, not a fight of yours)
		if live: out.push_back(["me", "카메라", ME, ""])
		out.push_back(["en", "국군", SOUTH, ""]); out.push_back(["en", "북한군", NORTHERN, ""]); out.push_back(["al", "점선 · 군사분계선", DMZ, ""])
		return out
	out.push_back(["me", "나 · 바라보는 방향", ME, ""])
	if stage == Store.ST_BARRACKS: out.push_back(["lz", "들어온 문", SODIUM, "S"]); return out   # (8-2, 1.117.0: nobody to fight there)
	var lz := "출입문 · 시작하는 곳" if lab else (str(SHIP_LZ.get(part, "")) if stage == 4 else ("헬기에서 내리는 곳 · 오른쪽 아래 구석" if stage == Store.ST_ARMED else ("내리는 곳" if Store.is_toy(stage) else ("시작하는 곳 · 방벽 위 발판" if stage == Store.ST_WALL or stage == Store.ST_ENDLESS else ("시작하는 곳 · 남쪽 정문" if stage == Store.ST_PALACE else "출입문" if stage == Store.ST_BARRACKS else "시작하는 곳 · 군의 저지선 뒤" if stage == Store.ST_GIANT else ("시작하는 곳 · 결투장 남쪽" if stage == Store.ST_DUEL else "헬기에서 내리는 곳"))))))
	if stage == Store.ST_ELF: lz = "시작하는 곳 · 서쪽 끝 (위 줄 왼쪽에서 아래 줄 오른쪽으로)"
	if stage == Store.ST_FINAL: return BaseMap.legend()
	if stage == Store.ST_FINAL2: return CoastMap.legend()
	if stage == Store.ST_FIELD: return FieldMap.legend()
	if stage == Store.ST_ALTAR and game != null and game.team_rm() != null:   # 6-B's team battles: the two sides, the match's marks, what the place does
		out.push_back(["en", "우리 편", Color("5f9cff"), ""]); out.push_back(["en", "적", Color("ff5260"), ""])
		var seen := {}
		for q: Dictionary in game.rm.mode.tac():
			var nm := str(q.label).split(" ")[0]
			if seen.has(str(q.label)) or (nm == "결계" and seen.has("결계")): continue
			seen[str(q.label)] = true; seen[nm] = true; out.push_back(["en", str(q.label) if nm != "결계" else "결계 제단", Color(str(q.c)), ""])
		out.push_back(["en", "혈약의 차원문 · 체력 35로 회랑까지", Color("ff2630"), ""]); out.push_back(["en", "영혼 포집 쇠사슬 · 점프 유지로 등반", Color("c9c2b8"), ""])
		out.push_back(["al", "지옥불 화로 · 통과한 투사체 화염 +20% 탄속", Color("ffb347"), ""]); out.push_back(["en", "냉각진 · 악마 스태프 열 1.5배 빨리 식음", Color(0.42, 0.85, 1.0), ""])
		out.push_back(["cr", "냉각 수조 · 화상 해제", Color("3ad0ff"), ""])
		return out
	if stage == Store.ST_ALTAR:   # 6-B: the demons, the inquisitor, what the place does
		out.push_back(["lz", "시작하는 곳 · 서쪽 영혼 용광로", SODIUM, ""])
		for kd: Array in KINDS[16]: out.push_back(["en", kd[2], Color(str(kd[1])), ""])
		out.push_back(["bo", "보스 · 심연의 고문관", Color("ff2d3d"), ""])
		out.push_back(["en", "혈약의 차원문 · 체력 35로 회랑까지", Color("ff2630"), ""]); out.push_back(["en", "영혼 포집 쇠사슬 · 점프 유지로 등반", Color("c9c2b8"), ""])
		out.push_back(["al", "지옥불 증폭 화로 · 통과한 투사체 +20%·화염", Color("ffb347"), ""]); out.push_back(["en", "냉각진 · 악마 스태프 열 1.5배 빨리 식음", Color(0.42, 0.85, 1.0), ""])
		out.push_back(["cr", "냉각 수조 · 화상 해제", Color("3ad0ff"), ""])
		if live: out.push_back(["al", "흰 테두리 · 나를 쫓는 중", Color.WHITE, ""])
		return out
	if stage == Store.ST_ROAD:   # 6-A: the party, the demons, the camp's things, the seals, the altar's circles
		out.push_back(["en", "파티 (나머지 셋)", Color("5f9cff"), ""]); out.push_back(["en", "악마", Color("ff5260"), ""]); out.push_back(["en", "거점 · 쓰러지면 여기서", Color("c9a85a"), ""])
		out.push_back(["en", "룬 제단 · 축복의 마법진", Color("8ff7ea"), ""]); out.push_back(["cr", "보급 상자", Color("e0b050"), ""]); out.push_back(["al", "붉은 선 · 아직 닫힌 봉인", Color("ff3a4a"), ""])
		out.push_back(["en", "냉각진 · 화상 해제", Color(0.42, 0.85, 1.0), ""]); out.push_back(["al", "중력진 · 위로 솟구침", Color("b04aff"), ""])
		return out
	if stage == Store.ST_TOY_KITCHEN and (game == null or game.tm == null): pass   # (5-1, 1.101.0: its ten kinds need the room beside a low phone's map; the place's name is by its mark on the map itself)
	elif not ((stage == Store.ST_ELF or stage == Store.ST_PLAIN) and game != null and game.team_rm() != null): out.push_back(["lz", lz, SODIUM, "" if (Store.is_toy(stage) or stage == Store.ST_ELF) else _lz_letter(lab)])   # (a realm battle has no one place to start)
	if (stage == Store.ST_ELF or stage == Store.ST_PLAIN) and game != null and game.team_rm() != null:   # a realm battle: the two sides and the match's marks
		out.push_back(["en", "우리 편", Color("5f9cff"), ""]); out.push_back(["en", "적", Color("ff5260"), ""])
		var seen := {}
		for q: Dictionary in game.rm.mode.tac():
			var nm := str(q.label).split(" ")[0]
			if nm in ["우리", "적"] or seen.has(nm): continue
			seen[nm] = true; out.push_back(["en", str(q.label) if nm != "결계" else "결계 제단", Color(str(q.c)), ""])
		return out
	if Store.is_toy(stage) and game != null and game.tm != null:   # stage 5's team modes: their own marks (a track among them drawn as one)
		for it: Array in game.tm.mode.legend(): out.push_back(["rail" if str(it[0]) == "rail" else "en", it[2], Color(str(it[1])), ""])
		if not toy_track().is_empty(): out.push_back(["rail", "장난감 기차 · 선로", RAIL, ""])
		out.push_back(["cr", "나무 상자", Color("a7804e"), ""])
		return out
	var pins := stage in [Store.ST_TOY_LIVING, Store.ST_TOY_KITCHEN]   # (5-3's nine: each its own pin, as on the map, 1.90.0; 5-1's ten, 1.101.0)
	for kd: Array in _kinds(): out.push_back(["pin" if pins else "en", kd[2], Color(str(kd[1])), str(kd[0]) if pins else ""])
	if not toy_track().is_empty() and stage == Store.ST_TOY_LIVING: out.push_back(["ship", "장난감 비행선 · 올라타면 함께 돎", Color(str(THEME[stage].wall)), ""])
	elif not toy_track().is_empty() and stage == Store.ST_TOY_KITCHEN: out.push_back(["en", "로봇 청소기 · 올라타면 함께 돎", VACUUM, ""])
	elif not toy_track().is_empty() and stage == Store.ST_TOY_BATH: out.push_back(["en", "고무 오리 보트 · 올라타면 함께 돎", DUCK, ""])
	elif not toy_track().is_empty(): out.push_back(["rail", "장난감 기차 · 선로", RAIL, ""])
	if stage == Store.ST_ENDLESS: out.append_array([["gun", "고정 기관총 포대 · 서서 쏨", GUN_C, ""], ["gun", "기관총 진지 · 엎드려서 쏨", GUN_C, "prone"], ["gate", "관문 · 남은 내구도", gate_color(1.0), ""]])   # (2-N, 1.107.0)
	if stage == Store.ST_GIANT: out.append_array([["dr", "봉쇄 장벽 · 여기가 맵의 끝", SHUT_IN, ""], ["cg", "들어갈 수 있는 건물", Color("ccd6da"), ""]])   # (2-2, 1.107.0)
	if stage == Store.ST_WALL or stage == Store.ST_ENDLESS: out.push_back(["en", "벽 앞에 쌓인 높이 · 붉을수록 높음", HEAP_HIGH, ""])   # (no boss here)
	elif stage == 7: out.push_back(["tw", "감시탑 · 체력", Color("8a6440"), ""])
	elif not Store.is_toy(stage) and part != "corr" and part != "bridge": out.push_back(["bo", "보스 · 대마법사" if stage == Store.ST_ELF else ("보스 · 쌍검 두목" if stage == Store.ST_DUEL else "보스"), Color("ff2d3d"), ""])
	if stage == Store.ST_DUEL: out.push_back(["al", "결투장의 고리", Color("c4c8cc"), ""]); return out   # (no crates there)
	if stage == Store.ST_ELF:   # (no crates here: what the place does instead)
		out.push_back(["en", "달샘 · 체력 회복", Color("8ff7ea"), ""]); out.push_back(["al", "포탈 · 점선 끝으로 이동", Color("b892ff"), ""]); out.push_back(["en", "포자 버섯 · 쏘면 상승 기류", Color("a56bff"), ""])
		out.push_back(["cr", "나무 위 발판과 다리", Color(0.62, 0.42, 0.25), ""])
	elif part == "corr": out.push_back(["cr", "바리케이드 · 뒤에 스파이더 마인이 숨어 있음", Color(str(THEME[4].block)), ""])   # (4-1: no crates)
	elif stage == Store.ST_PALACE: out.push_back(["cr", "기둥 · 가구 · 화단", Color(str(THEME[28].block)), ""])
	else: out.push_back(["cr", "나무 상자", Color("a7804e"), ""])
	if stage == 4: out.push_back(["dr", "닫힌 문", DOOR_SHUT, ""]); out.push_back(["dr", "열린 문", DOOR_OPEN, ""])
	if lab: out.push_back(["cg", "우리 · 번호와 열리는 시간", Color("c9d2da"), ""])
	if live: out.push_back(["al", "흰 테두리 · 나를 쫓는 중", Color.WHITE, ""])
	return out

const PIN_AT := {"candybox": Vector2(0.0, -2.8), "hangul": Vector2.ZERO, "mugsaucer": Vector2(0.0, -0.6), "panegg": Vector2(-2.2, -2.2), "pepper": Vector2(0.0, -1.4), "icepenguin": Vector2.ZERO, "gummy": Vector2(0.0, 0.8), "fruit": Vector2(-0.8, 1.6), "dipbird": Vector2(0.0, 2.2)}
## the small picture in front of a legend line, drawn into a control of 18 x 18
func legend_icon(ci, item: Array) -> void:
	var c := Vector2(9, 9); var col: Color = item[2]
	match str(item[0]):
		"me": ci.draw_colored_polygon(PackedVector2Array([Vector2(3.5, 3), Vector2(14.5, 9), Vector2(3.5, 15)]), col)
		"lz":
			ci.draw_rect(Rect2(1.5, 1.5, 15, 15), col, false, 2.0)
			if str(item[3]) != "": _text(ci, f_mono, str(item[3]), 9.0, 9.0, 10, col)
		"en": ci.draw_circle(c, 5.0, col)
		"gun": gun_mark(ci, c + Vector2(0, 4.0), Vector2(0, -1), str(item[3]) == "prone", false, true, 1.0)
		"gate": ci.draw_rect(Rect2(1.5, 6.5, 15, 5), PIN_INK); ci.draw_rect(Rect2(3.0, 7.5, 12, 3), col)
		"pin":   # 5-3's kinds (1.90.0): the pin of the map, a little bigger, its dot over it; the whole of it inside the 18 x 18
			var who := str(item[3]); var kt := KitchenFoes.owns(who); var pr := 4.2 if who in ["matryoshka", "cooker"] else 3.4; var pc := c + Vector2(0.0, 0.45 * pr)
			if kt: pc = c + PIN_AT.get(who, Vector2(0.0, 0.45 * pr))   # (5-1's: a shape that hangs under its dot, or beside it, moved so all of it is inside)
			if kt: kitchen_pin(ci, who, pc, pr, col, 1.0)
			else: living_pin(ci, who, pc, pr, col, 1.0)
			ci.draw_circle(pc, pr, col)
		"ship":   # 5-3's airship: a piece of its dotted round, its gondola on it
			ci.draw_multiline(dash_pairs(PackedVector2Array([Vector2(0.0, 9.0), Vector2(18.0, 9.0)]), 3.0, false), Color(PIN_INK, 0.85), 4.0)
			ci.draw_multiline(dash_pairs(PackedVector2Array([Vector2(0.0, 9.0), Vector2(18.0, 9.0)]), 3.0, false), col, 2.0)
			draw_gondola(ci, c, PI / 2.0, 1.0, 1.0)
		"al": ci.draw_arc(c, 5.0, 0, TAU, 20, col, 2.0)
		"bo": ci.draw_circle(c, 6.5, col); ci.draw_arc(c, 5.5, 0, TAU, 24, Color.WHITE, 2.0)
		"cr": ci.draw_rect(Rect2(4, 4, 10, 10), col)
		"cg": ci.draw_rect(Rect2(4, 4, 11, 11), col, false, 2.0)
		"dr": ci.draw_line(Vector2(2, 9), Vector2(16, 9), col, 3.5)
		"rail":   # a piece of track: three sleepers, two rails over them
			for x in [4.0, 9.0, 14.0]: ci.draw_line(Vector2(x, 3.0), Vector2(x, 15.0), SLEEPER, 2.0)
			for y in [6.0, 12.0]: ci.draw_line(Vector2(1.0, y), Vector2(17.0, y), col, 2.0)
		"tw": ci.draw_rect(Rect2(2.5, 2.5, 13, 13), col); ci.draw_rect(Rect2(3.5, 3.5, 11, 11), Color("f2e6c8"), false, 2.0)
