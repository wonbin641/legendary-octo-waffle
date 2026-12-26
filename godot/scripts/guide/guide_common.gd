class_name GuideCommon
extends GuideRules
## What the giant's wife tells you in every stage she goes with you (Guide): behind what to go when many shoot at you at once, the
## health and the chest that lie there, a gun to load while nobody is near, who comes at your back, where the last of them are, and
## when one of her medicines would help.

const LINES := {
	"chest": "저 상자를 열어 보세요", "health": "체력이 낮아요. 저 회복약부터 드세요", "crate": "체력이 낮아요. 저 상자를 부수세요", "back_off": "체력이 낮아요. 잠깐 뒤로 물러나세요",
	"load": "지금 조용해요. 재장전해 두세요", "empty": "탄약이 없어요. 다른 총으로 바꾸세요",
	"cover": "저 뒤로 숨으세요!", "behind": "뒤에서 와요!", "left": "왼쪽에서 와요!", "right": "오른쪽에서 와요!",
	"last": "이제 %s 남았어요. 이쪽이에요", "one": "마지막이에요. 저기 있어요", "where": "제가 가리키는 쪽에 적이 있어요",
	"small": "작아지는 약을 드세요. 덜 맞아요", "big": "이제 조용해요. 원래 키로 돌아오세요",
}
const LOW := 0.35                 # so much of your health left: she looks for more
const REACH := 70.0
const IDLE := 45.0                # nobody felled for so long: she shows you the nearest
const SORELY := 0.13              # so much of your health gone in a second or two...
const WAYS := 12; const EYES := 5   # ...and she looks so many ways for a place out of the sight of so many of them, one way a frame (0.7 ms of a computer at the most: all at once it would be felt)
var _kills := -1; var _idle := 0.0; var _quiet := 0.0; var _was := -1.0; var _lost := 0.0
var _way := -1; var _who: Array[Vector3] = []; var _spot := Vector3.INF; var _least := INF

func quick(dt: float) -> void:
	_lost = _lost * exp(-dt / 1.6) + maxf(0.0, _was - you.hp); _was = you.hp
	if g.stage != Store.ST_TOY_BATH: _hide()   # (the giant's blows are told by their marks, and go through what is over you)
	_back()
## shot at by several at once, and it tells: the nearest place that most of them do not see
func _hide() -> void:
	if _way < 0:
		if _lost < you.max_hp * SORELY or not you.grounded or G.waits("cover", 8.0) or not G.may(8.1): return
		_who.clear(); _spot = Vector3.INF; _least = INF
		for e in g.enemies.list: if _who.size() < EYES and e.alive and e.alert and e.los and e.dist < 45.0: _who.push_back(e.pos + Vector3(0, maxf(0.5, e.eye_h * e.scale), 0))
		if _who.size() < 2: return
		_way = 0
	var a := TAU * _way / WAYS; var d := 2.0; _way += 1
	while d < 9.5:
		var p := you.pos + Vector3(sin(a) * d, 0, cos(a) * d); if not clear(p): break
		var seen := 0; for q in _who: if Phys.line_of_sight(q, p + Vector3(0, 1.1, 0)): seen += 1
		if seen <= _who.size() * 0.34 and seen * 4.0 + d * 0.5 < _least: _least = seen * 4.0 + d * 0.5; _spot = p + Vector3(0, 0.9, 0)
		if seen == 0: break
		d += 1.5
	if _way < WAYS: return
	_way = -1
	if _spot != Vector3.INF: G.order("cover", LINES.cover, 8.1, {"urgent": true, "every": 8.0, "at": _spot, "for": 2.4, "danger": false})
func _back() -> void:   # hurt, and somebody close at your back: no other rule sees those
	if you.since_hurt > 1.2 or G.waits("back", 18.0) or not G.may(4.0): return
	for e in g.enemies.list:
		if not e.alive or not e.awake or e.dist > 7.5 or e.dist < 0.5 or absf(e.pos.y - you.pos.y) > 3.0: continue
		var a := turned(e.pos); if absf(a) < 1.5: continue
		G.order("back", LINES.behind if absf(a) > 2.3 else (LINES.right if a > 0.0 else LINES.left), 4.0, {"urgent": true, "every": 18.0, "foe": e, "danger": false}); return

func slow(dt: float) -> void:
	var c = g.loot.pending(); if c != null: G.order("chest", LINES.chest, 6.0, {"at": Vector3(c.x, float(c.y) + 1.2, c.z), "every": 20.0})
	if g.ended: return
	var close := many(14.0); _quiet = 0.0 if close > 0 else _quiet + dt
	if you.hp < you.max_hp * LOW:
		var h := _health(); var x := _crate() if h == Vector3.INF else Vector3.INF
		if h != Vector3.INF: G.order("health", LINES.health, 5.0, {"at": h, "every": 14.0})
		elif x != Vector3.INF: G.order("crate", LINES.crate, 4.8, {"at": x, "every": 18.0})
		elif close > 0: G.order("health", LINES.back_off, 4.5, {"every": 24.0})
	_potion(close); _gun(close); _last(dt)

## the nearest health there is, in reach
func _health() -> Vector3:
	var best := Vector3.INF; var least := REACH
	for l: Dictionary in g.loot.list:
		if str(l.kind) != "hp": continue
		var p: Vector3 = (l.g as Node3D).global_position; var d := p.distance_to(you.pos); if d < least: least = d; best = p + Vector3(0, 0.5, 0)
	return best
## the nearest crate to be broken for one (there is a potion in each)
func _crate() -> Vector3:
	var best := Vector3.INF; var least := REACH * 0.5
	for c: Dictionary in g.world.crates:
		var p := Vector3(c.x, float(c.y) + 0.6, c.z); var d := p.distance_to(you.pos); if not c.dead and not c.get("wall", false) and d < least and absf(p.y - you.pos.y) < 4.0: least = d; best = p
	return best
func _gun(close: int) -> void:
	var W := g.guns.w(); var s := g.guns.st(); var mag := int(s.get("mag", 1)); var more := int(s.get("reserve", 0)); var full := int(W.get("mag", 0))
	if full <= 0 or g.guns.reload_t > 0.0: return
	if mag <= 0 and more <= 0:
		if not g.guns.spent(): G.order("empty", LINES.empty, 5.5, {"every": 10.0})   # (with not a round in any of them the game itself says what is left to do: 1.109.0)
	elif g.stage != Store.ST_TOY_BATH and close == 0 and _quiet > 1.5 and more > 0 and full > 3 and mag <= full * 0.25: G.order("load", LINES.load, 2.0, {"every": 30.0})
func _potion(close: int) -> void:
	if g.potion == null or g.potion.on or not g.potion.why().is_empty(): return
	if not g.potion.small() and you.hp < you.max_hp * 0.5 and close >= 4: G.order("small", LINES.small, 4.0, {"every": 60.0})
	elif g.stage != Store.ST_TOY_BATH and g.potion.small() and _quiet > 8.0 and you.since_hurt > 8.0: G.order("big", LINES.big, 1.0, {"every": 40.0})
func _last(dt: float) -> void:
	if g.kills != _kills: _kills = g.kills; _idle = 0.0
	else: _idle += dt
	var left := 0; for e in g.enemies.list: if e.alive: left += 1
	if left == 0 or g.stage == Store.ST_TOY_BATH: return   # (the giant: alone, and not to be overlooked)
	var e := near(); if e == null or (e.dist < 25.0 and sees(e) and e.los): return
	if left <= 5 and g.goal - g.kills <= 5: G.order("last%d" % left, LINES.one if left == 1 else LINES.last % COUNT[left], 3.0, {"foe": e, "every": 20.0})
	elif _idle > IDLE: G.order("where", LINES.where, 1.5, {"foe": e, "every": 30.0})
