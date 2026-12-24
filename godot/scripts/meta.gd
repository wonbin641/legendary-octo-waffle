class_name Meta
## What happens between stages: the shop (items, rentals, ammunition, ivory), the weapon layout, and the recommended
## kit for each stage. Ported from src/08f_meta.js; the recommended kit is new in the Godot version.

const ITEMS := {
	"helmet": {"name": "오토바이 헬멧", "tag": "머리", "price": 1000, "desc": "머리로 오는 공격을 한 번 막아 줍니다. 막으면 부서집니다."},
	"vest": {"name": "방탄조끼", "tag": "몸", "price": 5000, "desc": "몸으로 오는 공격을 50% 줄여 줍니다. 10번 막으면 닳아 없어집니다. 불은 못 막습니다."},
	"jet": {"name": "제트백팩", "tag": "비행", "price": 100000, "desc": "점프(Space)를 두 번 누르면 날아오릅니다. Space는 위로, Ctrl 또는 C는 아래로. 최대 10초, 한 번 쓰면 끝입니다. 4-3 무중력에서는 WASD로 보는 쪽·옆으로도 날고, 중력이 돌아올 때까지 연료가 닳지 않습니다.",
		"desc_touch": "점프 버튼을 두 번 누르면 날아오릅니다. 점프는 위로, 내려가기 버튼은 아래로. 최대 10초, 한 번 쓰면 끝입니다. 4-3 무중력에서는 방향 패드로 보는 쪽·옆으로도 날고, 중력이 돌아올 때까지 연료가 닳지 않습니다."},
}
const IVORY_PRICE := 50000
static func ivory_price() -> int: return IVORY_PRICE * Store.PAY   # what one sells for (twice the browser game's, as all income here)
const ITEM_ORDER := ["helmet", "vest", "jet"]

# ---------- the recommended kit: every 'all' is needed, and one of each 'any' group ----------
const _EVERYTHING := ["pistol", "shotgun", "rifle", "smg", "sniper", "gl", "lmg", "rocket", "helmet", "vest", "jet"]
static func _all_but(skip: Array) -> Array:
	return _EVERYTHING.filter(func(id): return not skip.has(id))
static func spec(stage: int) -> Dictionary:
	match stage:
		1: return {"all": ["pistol"], "any": []}
		2, 6, 21: return {"all": ["gl"], "any": [["rifle", "smg", "lmg"]]}   # (2-1 as stage 2: a grenade throws a whole heap off the wall, 1.102.0)
		5: return {"all": _all_but(["jet", "rocket", "shotgun", "pistol"]), "any": []}
		3: return {"all": _all_but(["jet", "shotgun", "pistol"]), "any": []}
		7, 8: return {"all": _all_but(["pistol"]), "any": []}
		4, 14: return {"all": _all_but(["pistol", "jet", "shotgun"]), "any": []}   # (the ship's first two parts alike)
		15: return {"all": _all_but(["pistol", "shotgun"]), "any": []}   # (4-3 as they were, and the jetpack: MUST, 1.57.0)
		9, 17, 19, 20: return {"all": [], "any": []}   # (5-1's kitchen, 5-2's bathroom and 5-3's living room as the room: its own toy guns, 1.87.0, 1.89.0, 1.90.0; the yard's too till it went, 1.92.0)
		25: return {"all": _all_but(["jet"]), "any": []}   # (stage 8, (다음 버전), the owner's: everything but the jetpack, the pistol too: eight guns, see missing)
		# (stage 6, 6-1 too since 1.30.0: no gun won from a boss and no helmet, vest or jetpack is wanted there, its peoples' own weapons are)
	return {"all": [], "any": []}

## what a stage cannot go without (1.57.0, the owner's: 4-3's jetpack, for its second phase without gravity, where it flies you
## every way at will, Player.JET_ZG). Marked 필수 wherever the kit is shown (the stage's details, the briefing, the shop's row),
## and the briefing says plainly when you lack it. Still no lock on 출동: a replay pays nothing, so a player short of its price
## with every stage before it won could never earn it, and never pass the stage
const MUST := {15: ["jet"]}
static func must(stage: int) -> Array: return MUST.get(stage, [])
## the stages an item or gun is a must for, by their names ("4-3")
static func must_for(id: String) -> Array:
	var out := []
	for st: int in MUST:
		if (MUST[st] as Array).has(id): out.push_back(Store.STAGE_TAG[st])
	return out
## what of a stage's musts you lack
static func must_missing(stage: int) -> Array: return must(stage).filter(func(id): return not has(id))

## a gun counts when it is in the layout and yours to carry (owned, rented, the pistol); an item when you have it
static func has(id: String) -> bool:
	if ITEMS.has(id): return int(Store.save.items.get(id, 0)) > 0
	return Store.save.loadout.has(id) and Store.gun_available(id)

## what the stage's recommended kit still lacks (for an 'any' group: all its candidates). Stage 8 wants more guns than the layout
## has places: as many as cannot go in need only be yours to carry, whichever they are ((다음 버전))
static func missing(stage: int) -> Array:
	var s := spec(stage); var out := []
	var over: int = s.all.filter(func(id): return not ITEMS.has(id)).size() - Store.save.loadout.size()
	for id in s.all:
		if has(id): continue
		if over > 0 and not ITEMS.has(id) and Store.gun_available(id): over -= 1; continue
		out.push_back(id)
	for grp: Array in s.any:
		if not grp.any(func(id): return has(id)): out.append_array(grp)
	return out

static func fits(stage: int) -> bool:
	return missing(stage).is_empty()

static func spec_text(stage: int) -> String:
	var s := spec(stage); var names: Array = s.all.map(func(id): return name_must(stage, id))
	for grp: Array in s.any: names.push_back(" 또는 ".join(grp.map(func(id): return name_of(id))))
	return " · ".join(names)

static func name_of(id: String) -> String:
	return ITEMS[id].name if ITEMS.has(id) else Weapons.LIST[id].name
## its name, with (필수) where the stage cannot go without it
static func name_must(stage: int, id: String) -> String:
	return name_of(id) + (" (필수)" if must(stage).has(id) else "")

# ---------- money ----------
static func spend(c: int) -> void:
	Store.save.money -= c
	if Store.money_lock != null: Store.money_lock -= c
	Store.persist()
static func refund(c: int) -> void:
	Store.save.money += c
	if Store.money_lock != null: Store.money_lock += c
	Store.persist()

# ---------- the shop: each returns the line to show ----------
static func item_state(id: String) -> String:
	var v := int(Store.save.items.get(id, 0))
	return "없음" if v == 0 else ("착용 중 · 내구 %d/10" % v if id == "vest" else ("착용 중" if id == "helmet" else "가지고 있음"))

static func buy_item(id: String) -> String:
	var I: Dictionary = ITEMS[id]; var price: int = 0 if Store.settings.dev else I.price
	if int(Store.save.items[id]) > 0: return Races.josa(str(I.name), "은는") + " 이미 가지고 있습니다"
	if Store.save.money < price: return Store.won(price - Store.save.money) + " 더 필요합니다"
	spend(price); Store.save.items[id] = 10 if id == "vest" else 1; Store.persist(); Snd.play("buy")
	return I.name + " 구매" + (" · 싸우는 중에 점프를 두 번 누르면 날아오릅니다" if id == "jet" else " · 바로 착용했습니다")

static func sell_ivory(n: int) -> String:
	var have := int(Store.save.items.ivory); var can: int = have if Store.ivory_lock == null else mini(have, Store.ivory_lock); n = mini(n, can)
	if n < 1: return "팔 수 있는 상아가 없습니다"
	Store.save.items.ivory = have - n
	if Store.ivory_lock != null: Store.ivory_lock -= n
	refund(n * ivory_price()); Snd.play("buy"); Snd.play("coin")
	return "상아 %d개를 팔았습니다 · +%s" % [n, Store.won(n * ivory_price())]

## a freshly rented gun goes into the first empty slot; returns the slot number (1-7), or 0 when the layout is full
static func place(id: String) -> int:
	var at: int = Store.save.loadout.find(id)
	if at >= 0: return at + 1
	var i: int = Store.save.loadout.find(null)
	if i < 0: return 0
	Store.save.loadout[i] = id; Store.persist(); return i + 1

static func rent(id: String, mid: bool) -> String:
	var W: Dictionary = Weapons.LIST[id]; var fee := 0 if Store.settings.dev else Weapons.rent(id)   # (developer mode: everything free)
	if id == "pistol" or Store.save.owned.has(id): return W.name + " · 이미 가진 무기입니다"   # (the shop shows no rent button then: a second press, or a stale one, does nothing)
	if Store.save.rented.has(id): return W.name + " · 이미 대여 중입니다"
	if Store.save.money < fee: return Store.won(fee - Store.save.money) + " 더 필요합니다"
	spend(fee); Store.save.rented.push_back(id)
	var slot := place(id); Store.persist(); Snd.play("buy")
	return W.name + " 대여 · " + ("이번 스테이지가 끝나면 반납" if mid else "다음 스테이지 한 번 쓰고 반납") + (" · %d번 칸에 넣었습니다" % slot if slot > 0 else " · 빈 칸이 없어 무기 편성에서 넣어 주세요")

static func cancel_rent(id: String) -> String:
	if not Store.save.rented.has(id): return ""   # (nothing rented: nothing to give back)
	var fee := 0 if Store.settings.dev else Weapons.rent(id)   # (what renting costs now: nothing in developer mode, as rent() takes)
	Store.save.rented.erase(id); refund(fee); Snd.play("reload0")
	return Weapons.LIST[id].name + " 대여를 취소했습니다 · " + Store.won(fee) + " 돌려받음"

## how many more rounds a gun can take in the middle of a stage: a rocket up to its 6 (in the tube and carried; 12 till 1.85.0, when every
## reserve was halved: the owner's "모든 총 예비탄창 절반으로 줄여"), the other guns
## up to their full reserve (the browser game sells them without end; this port stops at the reserve: the owner's rule, 1.6.2)
static func ammo_room(id: String, guns: Guns) -> int:
	var W: Dictionary = Weapons.LIST[id]; var st: Dictionary = guns.wstate[id]
	if W.get("rocket", false): return int(maxf(0.0, W.reserve + W.mag - st.mag - st.reserve))
	if W.reserve == INF or st.reserve == INF: return 0   # (the pistol's rounds never run out: none to buy)
	return int(maxf(0.0, W.reserve - st.reserve))
## the next pack for a gun: [rounds, price] (100 rounds, or what still fits for its share of the price; one rocket)
static func ammo_pack(id: String, guns: Guns) -> Array:
	var n := 1 if Weapons.LIST[id].get("rocket", false) else mini(100, ammo_room(id, guns))
	var full: int = 0 if Store.settings.dev else Weapons.AMMO100[id]
	return [n, full if (n >= 100 or Weapons.LIST[id].get("rocket", false)) else ceili(full * n / 100.0)]

## 100 more rounds (one rocket) for a gun in the middle of a stage
static func buy_ammo(id: String, guns: Guns) -> String:
	var W: Dictionary = Weapons.LIST[id]; var st: Dictionary = guns.wstate[id]
	if ammo_room(id, guns) < 1: return W.name + " · 더 들 수 없습니다"
	var pk := ammo_pack(id, guns); var n: int = pk[0]; var c: int = pk[1]
	if Store.save.money < c: return Store.won(c - Store.save.money) + " 더 필요합니다"
	spend(c); st.reserve += n; Snd.play("reload1")
	return W.name + (" 로켓 1발 · %d/%d" % [int(st.mag + st.reserve), int(W.mag + W.reserve)] if W.get("rocket", false) else " 총알 %d발 · %d발" % [n, int(st.reserve)])

## put a gun in a slot (or empty it); a gun sits in one slot only
## the weapon order, changed in the middle of a stage too: a gun swaps places with the next gun before it (step -1) or after it
## (step 1) in your hands, keeping the empty slots where they are. In the toy room the toy guns' order (keys 1-9: move_toy)
static func move_gun(id: String, step: int, toys := false) -> bool:
	if toys: return move_toy(id, step)
	var lo: Array = Store.save.loadout
	var i := lo.find(id)
	if i < 0: return false
	var j := i + step
	while j >= 0 and j < lo.size() and (lo[j] == null or not Store.gun_available(lo[j])): j += step
	if j < 0 or j >= lo.size(): return false
	lo[i] = lo[j]; lo[j] = id; Store.persist(); return true
## the toy room's nine toy guns (1.76.0, the owner's: their own order, set in 무기 편성 straight, apart from the weapon layout;
## until 1.75.0 the layout's guns' toys came first and only the others moved among themselves, so the dart pistol stayed on 1):
## any of them swaps places with the one before it (step -1) or after it (step 1); the weapon layout is not touched
static func move_toy(id: String, step: int) -> bool:
	if not can_move_toy(id, step): return false
	var cur := Store.toys(); var i := cur.find(id)
	cur[i] = cur[i + step]; cur[i + step] = id; Store.save.toys = cur; Store.persist(); return true
## whether a toy gun can make that move: anywhere in the nine but off either end
static func can_move_toy(id: String, step: int) -> bool:
	var cur := Store.toys(); var i := cur.find(id); var j := i + step
	return i >= 0 and step != 0 and j >= 0 and j < cur.size()
## two toy guns change places (the toy shelf: one picked up, then the other pressed)
static func swap_toys(a: String, b: String) -> bool:
	var cur := Store.toys(); var i := cur.find(a); var j := cur.find(b)
	if i < 0 or j < 0 or i == j: return false
	cur[i] = b; cur[j] = a; Store.save.toys = cur; Store.persist(); return true
## the loadout screen's arrows: a slot swaps with the slot next to it, empty or not
static func swap_slots(i: int, j: int) -> void:
	var lo: Array = Store.save.loadout
	if i < 0 or j < 0 or i >= lo.size() or j >= lo.size(): return
	var t = lo[i]; lo[i] = lo[j]; lo[j] = t; Store.persist()

static func set_slot(slot: int, id) -> void:
	if id != null:
		var j: int = Store.save.loadout.find(id)
		if j >= 0 and j != slot: Store.save.loadout[j] = null
	Store.save.loadout[slot] = id; Store.persist()
