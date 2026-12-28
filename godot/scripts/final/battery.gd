class_name Battery
extends RefCounted
## What is bought for 최종장1's ridge (1.110.0, the owner's: "최종장1에서 돈 주고 발칸 몇대 옆에 살수있게해. 한대에 30만원이고, 군인
## 고용할수 있게해. 1명당10만원임. 발칸 사고 군인 고용안하면 노는 발칸이 생김"): up to four more Vulcans beside yours, and men to fire
## them, never more men than guns bought. It is bought in 출동 준비 or on the ridge in the middle of the raid, stays bought, and is each
## mode's own (the save's `flak`; not in the save code). In the raid what it has brought in so far goes first: that part of your
## money would be gone if the base fell (Store.money_lock), the gun it bought is not.

const GUN := 300000; const MAN := 100000
static func most() -> int: return AirbaseArt.PLACES.size() - 1

static func blank() -> Dictionary: return {"guns": [], "men": 0}
## what a save holds of it, put right: places there are, each once, no more men than guns
static func fix(v) -> Dictionary:
	var o := blank(); if not v is Dictionary: return o
	for p in (v.guns if v.get("guns") is Array else []): if (p is int or p is float) and int(p) >= 1 and int(p) <= most() and not o.guns.has(int(p)): o.guns.push_back(int(p))
	o.men = clampi(int(v.men), 0, o.guns.size()) if (v.get("men") is int or v.get("men") is float) else 0
	return o
static func guns() -> Array: return Store.save.flak.guns
static func men() -> int: return int(Store.save.flak.men)
static func idle() -> int: return guns().size() - men()
static func price(what: String) -> int: return 0 if Store.settings.dev else (GUN if what == "gun" else MAN)
## the place the next gun goes to: the nearest to yours still free (0: none)
static func free_place() -> int:
	for p in range(1, most() + 1): if not guns().has(p): return p
	return 0
## why it cannot be bought now ("": it can)
static func why_not(what: String) -> String:
	if Store.away: return "발칸과 군인은 방장만 살 수 있습니다"
	if what == "gun" and free_place() == 0: return "발칸을 둘 자리가 더 없습니다"
	if what == "man" and idle() <= 0: return "모든 발칸에 군인이 있습니다" if not guns().is_empty() else "군인이 앉을 발칸을 먼저 사세요"
	var short: int = price(what) - Store.purse()
	return "" if short <= 0 else Store.won(short) + " 더 필요합니다"
static var of_run := 0      # how much of the last price came out of what this run has brought in so far: not to be lost with it any more
## bought: a gun (for the place given, or the next one), or a man. What to say of it, or "" if it could not be
static func buy(what: String, place := 0) -> String:
	if what == "gun" and place > 0 and guns().has(place): return ""
	if why_not(what) != "": return ""
	var had := int(Store.save.money); var lock = Store.money_lock; of_run = clampi(had - int(lock), 0, price(what)) if lock != null else 0
	Store.pay(price(what))
	if lock != null: Store.money_lock = mini(int(lock), int(Store.save.money))   # (what this run has brought in goes first)
	if what == "gun": Store.save.flak.guns.push_back(place if place > 0 else free_place())
	else: Store.save.flak.men = men() + 1
	Store.persist(); Snd.play("buy")
	return "발칸을 샀습니다" if what == "gun" else "군인을 고용했습니다"
