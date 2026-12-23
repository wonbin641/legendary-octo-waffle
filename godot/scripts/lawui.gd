class_name LawUi
extends RefCounted
## The screens of stage 6's law ((다음 버전), Law), hung on the menus (Ui) by a few lines there:
##   oath    before the first sortie of stage 6: the four peoples side by side (RaceStage), what the one looked at is and
##           carries, what finishing with it leaves the 주인공, and the button that swears to it. While a run is on it is where
##           the run is read (which stages are won), and where it can be thrown away for another people, asked first
##   boon    over the result sheet as the last of a run's stages is won: what the run leaves the 주인공, and the way to the gun
##           the scope is to sit on
##   and what the other screens say of it: the briefing's people row shut but for the one sworn to, the main menu's line,
##   the result sheet's

const W := 720.0; const W2 := 1040.0   # the window at its widest: one column, two

var ui: Ui
var stage := 0                  # the sortie it opened for (0: only to look)
var then := Callable()          # what goes on once a people is sworn to
var look := "elf"               # the people looked at
var pic: RaceStage; var cols: BoxContainer; var left: VBoxContainer; var side: VBoxContainer; var names: HBoxContainer
var go: Button; var shut: Button; var root: Control
var b_race := "elf"; var b_body: VBoxContainer; var b_go: Button; var b_no: Button   # (the boon's: whose run is done)

func _init(u: Ui) -> void: ui = u

func build() -> void:
	var s := ui.sheet("oath", "스테이지 6의 법칙 · 종족 선택", "스테이지 6", W); root = s[0]
	cols = BoxContainer.new(); cols.vertical = true; cols.size_flags_horizontal = Control.SIZE_EXPAND_FILL; s[1].add_child(cols)
	left = ui.vbox(8); left.size_flags_horizontal = Control.SIZE_EXPAND_FILL; cols.add_child(left)
	pic = RaceStage.new(); pic.font = ui.f_bold; pic.size_flags_horizontal = Control.SIZE_EXPAND_FILL; left.add_child(pic); pic.picked.connect(pick)
	names = ui.hbox(0); names.size_flags_horizontal = Control.SIZE_EXPAND_FILL; left.add_child(names)
	side = ui.vbox(10); side.size_flags_horizontal = Control.SIZE_EXPAND_FILL; cols.add_child(side)
	root.visibility_changed.connect(func() -> void: if not root.visible: pic.close())
	go = ui.btn("", "primary", _go); go.set_meta("first", true); shut = ui.btn("돌아가기", "ghost", ui.close_sub)
	_feet(s, go, shut); _build_boon()

static func _feet(s: Array, a: Button, b: Button) -> void:
	s[2].add_child(a); s[2].add_child(b); s[2].move_child(a, 0); s[2].move_child(b, 1); (s[3] as Control).visible = false

## whether a sortie to this stage waits for the oath: a stage of 6 with no people sworn to yet. true: the oath's screen is up,
## and goes on with `next` once one is
func asks(s: int, next: Callable) -> bool:
	if Store.realm(s) == "" or Law.race() != "": return false
	open(s, next); return true

func open(s := 0, next := Callable()) -> void:
	stage = s; then = next; look = Law.race() if Law.race() != "" else str(Store.settings.get("realmRace", "elf"))
	if not Races.ORDER.has(look): look = "elf"
	ui.open_sub("oath")

func render() -> void:
	_names(); _side(); _foot(); layout(); pic.calm = Ui.calm; pic.over = _over(); pic.open(look)

## the words over their heads: a run finished, or the one that is on
func _over() -> Dictionary:
	var out := {}
	for r: String in Races.ORDER:
		if Law.race() == r: out[r] = "진행 중 %d/%d" % [Law.done().size(), Law.stages().size()]
		elif Law.won().has(r): out[r] = "완료"
	return out

func pick(r: String) -> void:
	if r == look: return
	look = r; Snd.play(Ui.PICK_SOUND); pic.choose(r); _names(); _side(); _foot()

func _names() -> void:
	ui.clear(names)
	for r: String in Races.ORDER:   # (each a quarter of the picture over it, whatever its word's length: the four at the same least width)
		var cell := MarginContainer.new(); cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL; cell.custom_minimum_size.x = 60.0
		cell.add_theme_constant_override("margin_left", 3); cell.add_theme_constant_override("margin_right", 3); names.add_child(cell)
		var b := ui.btn(str(Races.R[r].name), "ghost", pick.bind(r)); b.set_meta("oath", r); cell.add_child(b); ui._seg_look(b, r == look)
		for st in ["normal", "hover", "pressed"]: var sb: StyleBox = b.get_theme_stylebox(st); sb.content_margin_left = 4; sb.content_margin_right = 4

func _side() -> void:
	ui.clear(side); var R: Dictionary = Races.R[look]; var col := Color(str(R.col))
	side.add_child(ui.lbl("고른 종족 하나로만 스테이지 6(%s)을 끝까지 깹니다 · 도중에 종족을 바꾸면 처음부터 다시 깹니다" % ", ".join(Law.stages().map(func(s): return Store.STAGE_TAG[s])), ui.f_body, 13, Ui.INK, true))
	var head := ui.hbox(10); side.add_child(head)
	head.add_child(ui.lbl(str(R.name), ui.f_title, 22 if ui.size.y < 520.0 else 30, col.lightened(0.15))); var rl := ui.lbl(str(R.role), ui.f_bold, 13, Ui.STEEL); rl.size_flags_vertical = Control.SIZE_SHRINK_CENTER; head.add_child(rl)
	if Law.race() != "": side.add_child(_course())
	side.add_child(_reward(look))
	side.add_child(ui.lbl("무기 %s · 교전 거리 %s · 이동 %.1f m/s\n패시브 %s · 이동기 %s · 비전 비기 %s" % [str(R.weapon), str(R.range), float(R.speed), str(R.passive), str(R.skill), str(R.ult)], ui.f_body, 12, Ui.INK, true))

## what finishing with a people leaves the 주인공, on a card of its own: each thing's name and what it does; theirs still to come
## said so
func _reward(r: String, head := "") -> Control:
	var p := PanelContainer.new(); var had := Law.won().has(r); p.add_theme_stylebox_override("panel", ui._box(Color(NIGHT_UP, 0.75), Color(Ui.VITAL, 0.55) if had else Ui.LINE, 1, 12)); p.set_meta("reward", r)
	var v := ui.vbox(6); p.add_child(v); var nm := Races.josa(str(Races.R[r].name), "으로")
	v.add_child(ui.lbl(head if head != "" else "%s 끝까지 깨면 · 주인공에게 남는 것%s" % [nm, " (받음)" if had else ""], ui.f_mono, 11, Ui.VITAL if had else Ui.STEEL, true))
	var Q: Dictionary = Law.REWARD.get(r, {})
	if Q.is_empty(): v.add_child(ui.lbl("보상은 아직 준비 중입니다 · 먼저 깨 두면 보상이 정해지는 날 바로 받습니다", ui.f_body, 13, Ui.INK, true)); return p
	for q: Array in [["패시브", Q.get("passive", {})], ["총기 부품", Q.get("part", {})]]:
		var g: Dictionary = q[1]
		if g.is_empty(): continue
		var row := ui.hbox(8); v.add_child(row); row.add_child(ui.lbl(str(g.name), ui.f_bold, 15, GIFT)); var k := ui.lbl(str(q[0]), ui.f_mono, 11, Ui.STEEL); k.size_flags_vertical = Control.SIZE_SHRINK_CENTER; row.add_child(k)
		v.add_child(ui.lbl(str(g.text), ui.f_body, 12, Ui.INK, true))
	return p
const NIGHT_UP := Color("16203a"); const GIFT := Color("7be3cf")   # (the card's ground; a gift's name, in the elves' light)

## how far the run is: each stage of 6 and whether it is won
func _course() -> Control:
	var f := ui._flow(); f.alignment = FlowContainer.ALIGNMENT_BEGIN; f.add_theme_constant_override("h_separation", 6); f.set_meta("course", true)
	var nm := str(Races.R[Law.race()].name); var l := ui.lbl("%s 진행" % nm, ui.f_mono, 11, Ui.STEEL); l.size_flags_vertical = Control.SIZE_SHRINK_CENTER; f.add_child(l)
	for s: int in Law.stages():
		var on := Law.done().has(s); var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", ui._box(Color(Ui.VITAL, 0.16) if on else Color(Ui.NIGHT, 0.6), Color(Ui.VITAL, 0.7) if on else Ui.LINE, 1, 5)); f.add_child(p)
		p.add_child(ui.lbl("%s %s" % [Store.STAGE_TAG[s], "완료" if on else "남음"], ui.f_bold, 12, Ui.VITAL if on else Ui.STEEL))
	return f

func _foot() -> void:
	var sworn := Law.race(); var nm := Races.josa(str(Races.R[look].name), "으로")
	go.text = ("%s 시작" % nm) if sworn == "" else ("확인" if look == sworn else "%s 새로 시작" % nm)
	shut.visible = sworn == "" or look != sworn

## the button: sworn to the people looked at. With a run on already it is thrown away first, asked if it has won anything
func _go() -> void:
	if Law.race() == look: ui.close_sub(); return
	if Law.race() != "" and not Law.done().is_empty():
		var was := str(Races.R[Law.race()].name); var nm := str(Races.R[look].name)
		ui.ask({"head": "스테이지 6의 법칙", "code": "스테이지 6", "title": "%s 새로 시작할까요?" % Races.josa(nm, "으로"), "ok": "새로 시작", "no": "그대로 두기", "danger": true, "then": _swear,
			"text": "지금까지 %s 깬 %s 진행이 사라지고 %s 처음부터 다시 깨야 합니다. 열린 스테이지, 돈, 기록은 그대로입니다." % [Races.josa(was, "으로"), ", ".join(Law.done().map(func(s): return Store.STAGE_TAG[s])), Races.josa(nm, "으로")]})
		return
	_swear()
func _swear() -> void:
	Law.swear(look); Snd.play("rm_spawn"); var next := then; then = Callable()
	ui.close_sub()
	if next.is_valid(): next.call()
	elif ui.cur == "brief": ui.open_brief(ui.sel)   # (thrown away from the briefing: its people, its words and its field the new one's)

## the picture and its names on the left, the words on the right; on a narrow screen (a phone held upright) the words under them
func layout() -> void:
	if cols == null: return
	var s := ui.size; var two: bool = s.x >= 640.0; cols.vertical = not two; cols.add_theme_constant_override("separation", 16 if two else 10)
	(root.get_meta("panel") as Control).set_meta("max_w", minf(W2 if two else W, s.x - 16.0 - 2.0 * maxf(float(ui.safe[0]), float(ui.safe[2]))))   # (clear of a camera hole on either side)
	pic.custom_minimum_size = Vector2(0, clampf(minf(s.y - 192.0, minf(s.x - 16.0, W2) * 0.42), 120.0, 440.0) if two else clampf(minf(s.y - 470.0, s.x * 0.62), 170.0, 460.0)); left.size_flags_stretch_ratio = 1.15 if two else 1.0
	ui._size_panel(root)

# ---------------- a run finished ----------------
func _build_boon() -> void:
	var s := ui.sheet("boon", "스테이지 6의 법칙 · 완주", "스테이지 6", 620.0); b_body = s[1]
	b_go = ui.btn("조준경 달러 가기", "primary", _to_guns); b_no = ui.btn("확인", "ghost", ui.close_sub); _feet(s, b_go, b_no)

func boon(r: String) -> void:
	b_race = r; ui.open_sub("boon"); Snd.play("reward_fanfare")

func render_boon() -> void:
	ui.clear(b_body); var nm := str(Races.R[b_race].name); var free := Law.has_part("farscope") and Law.scope_gun() == ""
	b_body.add_child(ui.lbl("완주", ui.f_title, 20, Ui.VITAL))
	b_body.add_child(ui.lbl("%s 스테이지 6을 끝까지 깼습니다" % Races.josa(nm, "으로"), ui.f_title, 22 if ui.size.y < 520.0 or ui.size.x < 560.0 else 30, Ui.INK, true))
	b_body.add_child(_reward(b_race, "주인공에게 남은 것"))
	b_body.add_child(ui.lbl(("조준경은 메인 메뉴의 총기 커스텀에서 총 하나를 골라 답니다 · 한 번 달면 옮길 수 없으니 천천히 고르세요\n" if free else "") + "이제 종족을 다시 골라 스테이지 6을 처음부터 깰 수 있습니다", ui.f_body, 13, Ui.INK, true))
	b_go.visible = free; (b_go if free else b_no).set_meta("first", true); (b_no if free else b_go).remove_meta("first")

## to the guns: by way of the 메인메뉴, where that screen belongs (the gun turning beside it)
func _to_guns() -> void:
	ui.do_menu.call(); ui.open_sub("custom")

# ---------------- what the other screens say of it ----------------
## the briefing's people row while a run is on: the one sworn to alone lit, the others shut; how the run stands, and the way
## to the oath's screen
func bind_row(box: Container) -> void:
	if Law.race() == "": return
	var row: Node = null
	for b in box.find_children("*", "Button", true, false):
		if Races.ORDER.has(str(b.get_meta("pick", ""))): (b as Button).disabled = str(b.get_meta("pick")) != Law.race(); row = b.get_parent()
	if row != null: var b := ui.btn("법칙과 보상 보기", "small", func() -> void: open()); b.set_meta("law", true); row.add_child(b)
	box.add_child(ui.lbl("스테이지 6의 법칙 · " + Law.line(), ui.f_body, 12, Ui.INK, true))

## the main menu's line for a stage of 6
func menu_line() -> String:
	var w: Array = Law.won().map(func(r): return str(Races.R[r].name))
	if Law.race() == "": return "법칙 · " + ("완주 %s · " % ", ".join(w) if not w.is_empty() else "") + "출동 전에 네 종족 중 하나를 골라 그 종족으로만 스테이지 6을 끝까지 깹니다"
	return "법칙 · " + Law.line()

## the 주인공 screen's: what the finished runs left them (the passives of Law.REWARD), a row each under its own two; none, nothing
static func gifts() -> Array: return Law.won().map(func(r): return (Law.REWARD.get(r, {}) as Dictionary).get("passive", {})).filter(func(p): return not (p as Dictionary).is_empty())
const GIFT_ROW := 34.0   # (what a row takes of the picture's height over it)
func gift_rows(into: Container) -> void:
	for p: Dictionary in gifts():
		var r := ui.hbox(8); r.set_meta("gift", str(p.name)); into.add_child(r)
		var l := ui.lbl("패시브", ui.f_body, 14, Ui.INK); l.custom_minimum_size = Vector2(96, 0); r.add_child(l)
		var t := ui.lbl("%s · 이동 속도 +%d%% · 회피율 %d%%" % [p.name, roundi((float(p.speed) - 1.0) * 100.0), roundi(float(p.dodge) * 100.0)], ui.f_bold, 14, GIFT, true); t.size_flags_horizontal = Control.SIZE_EXPAND_FILL; r.add_child(t)

## the result sheet's, a stage of 6 won under the law: a line of its own under the last of the sheet's words, and none otherwise
var said: Label = null
func on_result(q: Dictionary) -> void:
	if said != null: said.get_parent().remove_child(said); said.queue_free(); said = null
	if q.is_empty() or not ui.ov.has("body"): return
	said = ui.lbl(result_line(q), ui.f_bold, 13, GIFT, true); (ui.ov.body as Node).add_child(said); (ui.ov.body as Node).move_child(said, (ui.ov.best as Node).get_index() + 1)
static func result_line(q: Dictionary) -> String:
	return "%s 스테이지 6을 끝까지 깼습니다" % Races.josa(str(Races.R[q.race].name), "으로") if bool(q.end) else "스테이지 6의 법칙 · " + Law.line()
