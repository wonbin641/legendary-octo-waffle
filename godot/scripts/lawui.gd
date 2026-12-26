class_name LawUi
extends RefCounted
## The screens of stage 6's law (1.101.0, Law), hung on the menus (Ui) by a few lines there:
##   oath    before the first sortie of stage 6: the four peoples side by side (RaceStage), what the one looked at is and
##           carries, what finishing with it leaves the 주인공, and the button that swears to it, asked first: it is for the whole
##           game (1.107.0, C-ㄷ-8). From then on it is where the run is read (which stages are won) and the others only looked
##           at. A save from before with several peoples' runs finished chooses here which of them it keeps (Law.due)
##   boon    over the result sheet as the last of the run's stages is won: what it leaves the 주인공, and the way to the gun the
##           scope is to sit on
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
var b_root: Control; var b_cols: BoxContainer; var b_pic: FarStage   # (...the scope turning on it, beside the words on a low screen)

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
	if Law.due() and not Law.open_to().has(look): look = Law.open_to()[0]
	ui.open_sub("oath")

func render() -> void:
	_names(); _side(); _foot(); layout(); pic.calm = Ui.calm; pic.over = _over(); pic.open(look)

## the words over their heads: the one sworn to, how far its run is; of a save with one to keep, those finished
func _over() -> Dictionary:
	var out := {}
	if Law.due(): for r: String in Law.open_to(): out[r] = "완주"
	elif Law.race() != "": out[Law.race()] = "완주" if Law.ended() else "진행 중 %d/%d" % [Law.done().size(), Law.stages().size()]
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
	side.add_child(ui.lbl(_rule(), ui.f_body, 13, Ui.INK, true))
	var head := ui.hbox(10); side.add_child(head)
	head.add_child(ui.lbl(str(R.name), ui.f_title, 22 if ui.size.y < 520.0 else 30, col.lightened(0.15))); var rl := ui.lbl(str(R.role), ui.f_bold, 13, Ui.STEEL); rl.size_flags_vertical = Control.SIZE_SHRINK_CENTER; head.add_child(rl)
	if Law.race() != "": side.add_child(_course())
	side.add_child(_reward(look))
	side.add_child(ui.lbl("무기 %s · 교전 거리 %s · 이동 %.1f m/s\n패시브 %s · 이동기 %s · 비전 비기 %s" % [str(R.weapon), str(R.range), float(R.speed), str(R.passive), str(R.skill), str(R.ult)], ui.f_body, 12, Ui.INK, true))

## the law in a line or two, by how things stand
func _rule() -> String:
	var tags := ", ".join(Law.stages().map(func(s): return Store.STAGE_TAG[s]))
	if Law.due(): return "이제 한 게임에서는 한 종족의 보상만 가질 수 있습니다 · 끝까지 깬 종족 중 하나를 고르면 그 종족으로 이어 가고, 다른 종족의 보상은 사라집니다"
	if Law.race() == "": return "고른 종족 하나로만 스테이지 6(%s)을 끝까지 깹니다 · 한 번 고르면 이 게임에서는 바꿀 수 없고, 보상도 그 종족의 것만 받습니다" % tags
	return "이 게임은 %s 끝까지 갑니다 · 스테이지 6(%s)은 모두 이 종족으로 깨고, 보상도 이 종족의 것만 받습니다" % [Races.josa(str(Races.R[Law.race()].name), "으로"), tags]

## what finishing with a people leaves the 주인공, on a card of its own: each thing's name and what it does
func _reward(r: String, head := "") -> Control:
	var p := PanelContainer.new(); var had := Law.won().has(r) or Law.due() and Law.open_to().has(r); var never := Law.race() != "" and Law.race() != r; p.add_theme_stylebox_override("panel", ui._box(Color(NIGHT_UP, 0.75), Color(Ui.VITAL, 0.55) if had else Ui.LINE, 1, 12)); p.set_meta("reward", r)
	var v := ui.vbox(6); p.add_child(v); var nm := Races.josa(str(Races.R[r].name), "으로")
	v.add_child(ui.lbl(head if head != "" else "%s 끝까지 깨면 · 주인공에게 남는 것%s" % [nm, " (받음)" if had else (" (이 게임에서는 받지 않음)" if never else "")], ui.f_mono, 11, Ui.VITAL if had else Ui.STEEL, true))
	var Q: Dictionary = Law.REWARD.get(r, {})
	for q: Array in [["액티브 스킬", Q.get("active", {})], ["패시브", Q.get("passive", {})], ["총기 파츠", Q.get("part", {})]]:
		var g: Dictionary = q[1]
		if g.is_empty(): continue
		var row := ui.hbox(8); v.add_child(row); row.add_child(ui.lbl(str(g.name), ui.f_bold, 15, GIFT)); var k := ui.lbl(str(q[0]), ui.f_mono, 11, Ui.STEEL); k.size_flags_vertical = Control.SIZE_SHRINK_CENTER; row.add_child(k)
		v.add_child(ui.lbl(_turned(str(g.text), str(g.get("id", ""))), ui.f_body, 12, Ui.INK, true))
	return p
## a gift's words for the screen in hand: a mouse's wheel or the two buttons a finger has for it (Main.zoom_buttons_for); the
## keys, the touch screen's own buttons or a pad's (id: whose words they are, a skill's own button being named for it: Hud.SKILL)
func _turned(t: String, id := "") -> String:
	if id == "wings": t = t.replace("C 키를", "내려가기 버튼을" if ui.is_touch else ("○ 버튼을" if ui.pad_ps else "B 버튼을") if ui.pad else "C 키를")
	if ui.is_touch:
		var b := str(Hud.SKILL[id][2]) + " 버튼으로" if Hud.SKILL.has(id) else ""
		return t.replace("마우스 휠로", "+ - 버튼으로").replace("X 키로", "포탑 버튼으로").replace("V 키는", "근접 버튼은").replace("Q 키로", b).replace("B 키로", b)
	return t.replace("X 키로", "오른쪽 스틱을 눌러").replace("V 키는", Pad.label(JOY_BUTTON_B, ui.pad_ps) + "은").replace("Q 키로", "십자 아래로").replace("B 키로", "십자 오른쪽(스테이지 5는 위)으로") if ui.pad else t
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
	var nm := str(Races.R[look].name); var can := Law.open_to().has(look); var sworn := Law.race() != ""
	go.text = "확인" if sworn else (("%s 남기기" % nm if can else "끝까지 깬 종족만") if Law.due() else "%s 시작" % Races.josa(nm, "으로"))
	go.disabled = not sworn and not can; shut.visible = not sworn

## the button: sworn to the people looked at, asked first (it is for the whole game); once one is sworn to it only shuts
func _go() -> void:
	if Law.race() != "": ui.close_sub(); return
	if not Law.open_to().has(look): return
	var nm := str(Races.R[look].name); var by := Races.josa(nm, "으로")
	if Law.due(): ui.ask({"head": "스테이지 6의 법칙", "code": "스테이지 6", "title": "%s 이어 갈까요?" % by, "ok": "%s 남기기" % nm, "no": "더 생각하기", "danger": true, "then": _swear,
		"text": "%s의 보상만 남고, 함께 깬 %s의 보상은 사라집니다. 이 게임에서는 다시 고를 수 없습니다. 열린 스테이지, 돈, 기록은 그대로입니다." % [nm, ", ".join(Law.open_to().filter(func(r): return r != look).map(func(r): return str(Races.R[r].name)))]}); return
	ui.ask({"head": "스테이지 6의 법칙", "code": "스테이지 6", "title": "%s 시작할까요?" % by, "ok": "%s 시작" % by, "no": "더 생각하기", "danger": true, "then": _swear,
		"text": "이 게임에서 종족은 한 번만 고릅니다. 스테이지 6을 모두 %s 깨야 하고, 스테이지 1~5에서 쓰는 보상도 %s의 것만 받습니다. 다른 종족은 진행 상황을 초기화해야 고를 수 있습니다." % [by, nm]})
func _swear() -> void:
	if not Law.swear(look): return
	Snd.play("rm_spawn"); var next := then; then = Callable()
	ui.close_sub()
	if next.is_valid(): next.call()
	elif ui.cur == "brief": ui.open_brief(ui.sel)   # (chosen from the briefing: its people, its words and its field the new one's)

## the picture and its names on the left, the words on the right; on a narrow screen (a phone held upright) the words under them
func layout() -> void:
	if cols == null: return
	var s := ui.size; var two: bool = s.x >= 640.0; cols.vertical = not two; cols.add_theme_constant_override("separation", 16 if two else 10)
	(root.get_meta("panel") as Control).set_meta("max_w", minf(W2 if two else W, s.x - 16.0 - 2.0 * maxf(float(ui.safe[0]), float(ui.safe[2]))))   # (clear of a camera hole on either side)
	var low := s.y < 520.0 and s.x >= 640.0; b_cols.vertical = not low; b_cols.add_theme_constant_override("separation", 14)   # (the boon: its picture over its words, beside them on a low screen)
	(b_root.get_meta("panel") as Control).set_meta("max_w", minf(900.0 if low else 620.0, s.x - 16.0 - 2.0 * maxf(float(ui.safe[0]), float(ui.safe[2]))))
	b_pic.custom_minimum_size = Vector2(0, clampf(s.y - 160.0, 120.0, 260.0) if low else clampf(s.y - 512.0, 130.0, 250.0)); b_pic.size_flags_vertical = Control.SIZE_SHRINK_BEGIN; b_body.size_flags_stretch_ratio = 1.5 if low else 1.0; ui._size_panel(b_root)
	pic.custom_minimum_size = Vector2(0, clampf(minf(s.y - 192.0, minf(s.x - 16.0, W2) * 0.42), 120.0, 440.0) if two else clampf(minf(s.y - 470.0, s.x * 0.62), 170.0, 460.0)); left.size_flags_stretch_ratio = 1.15 if two else 1.0
	ui._size_panel(root)

# ---------------- a run finished ----------------
func _build_boon() -> void:
	var s := ui.sheet("boon", "스테이지 6의 법칙 · 완주", "스테이지 6", 620.0); b_root = s[0]
	b_cols = BoxContainer.new(); b_cols.size_flags_horizontal = Control.SIZE_EXPAND_FILL; s[1].add_child(b_cols)
	b_pic = FarStage.new(); b_pic.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b_cols.add_child(b_pic)
	b_body = ui.vbox(10); b_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b_cols.add_child(b_body)
	b_root.visibility_changed.connect(func() -> void: if not b_root.visible: b_pic.close())
	b_go = ui.btn("조준경 달러 가기", "primary", _to_guns); b_no = ui.btn("확인", "ghost", ui.close_sub); _feet(s, b_go, b_no)

func boon(r: String) -> void:
	b_race = r; ui.open_sub("boon"); Snd.play("reward_fanfare")

func render_boon() -> void:
	ui.clear(b_body); var nm := str(Races.R[b_race].name); var free := (Law.REWARD.get(b_race, {}) as Dictionary).has("part") and Law.has_part("farscope") and Law.scope_gun() == ""   # (the run that leaves the scope, and the scope on no gun yet)
	b_body.add_child(ui.lbl("완주", ui.f_title, 20, Ui.VITAL))
	b_body.add_child(ui.lbl("%s 스테이지 6을 끝까지 깼습니다" % Races.josa(nm, "으로"), ui.f_title, 22 if ui.size.y < 520.0 or ui.size.x < 560.0 else 30, Ui.INK, true))
	b_body.add_child(_reward(b_race, "주인공에게 남은 것"))
	b_body.add_child(ui.lbl(("조준경은 메인 메뉴의 총기 커스텀에서 총 하나를 골라 답니다 · 한 번 달면 옮길 수 없으니 천천히 고르세요\n" if free else "") + "이 게임은 끝까지 이 종족입니다 · 스테이지 6도 언제든 이 종족으로 다시 깰 수 있습니다", ui.f_body, 13, Ui.INK, true))
	b_go.visible = free; (b_go if free else b_no).set_meta("first", true); (b_no if free else b_go).remove_meta("first")
	var Q: Dictionary = Law.REWARD.get(b_race, {}); var shows := str((Q.get("part", Q.get("active", {})) as Dictionary).get("id", ""))   # (the scope, or the giant turret, turning over the words)
	b_pic.visible = FarStage.OF.has(shows); b_pic.calm = Ui.calm; layout()
	if b_pic.visible: b_pic.open(shows)
	else: b_pic.close()

## to the guns: by way of the 메인메뉴, where that screen belongs (the gun turning beside it)
func _to_guns() -> void:
	ui.do_menu.call(); ui.open_sub("custom")

# ---------------- what the other screens say of it ----------------
## the briefing's people row once one is sworn to: that one alone lit, the others shut; how the run stands, and the way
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
	if Law.race() == "" and not Law.due(): return "법칙 · 출동 전에 네 종족 중 하나를 고르고, 그 종족으로 끝까지 갑니다 (한 번만 고름)"
	return "법칙 · " + Law.line()

## the 주인공 screen's: what the finished run left them (the active skill and the passive of Law.REWARD: [what kind, the gift]), a
## row each under its own two; none, nothing
static func gifts() -> Array:
	var out := []; var Q: Dictionary = Law.REWARD.get(Law.whose(), {})
	for k: Array in [["active", "액티브 스킬"], ["passive", "패시브"]]:
		if Q.has(k[0]): out.push_back([k[1], Q[k[0]]])
	return out
const GIFT_ROW := 34.0   # (what a row takes of the picture's height over it)
func gift_rows(into: Container) -> void:
	for q: Array in gifts():
		var r := ui.hbox(8); r.set_meta("gift", str(q[1].name)); into.add_child(r)
		var l := ui.lbl(str(q[0]), ui.f_body, 14, Ui.INK); l.custom_minimum_size = Vector2(96, 0); r.add_child(l)
		var t := ui.lbl(_turned(gift_line(q[1]), str(q[1].get("id", ""))), ui.f_bold, 14, GIFT, true); t.size_flags_horizontal = Control.SIZE_EXPAND_FILL; r.add_child(t)
## a gift in one line, from its numbers
static func gift_line(g: Dictionary) -> String:
	var say := [str(g.name)]
	if str(g.get("id", "")) == "wind": say.push_back("Q 키로 %d초 투명" % roundi(float(g.t)))
	if str(g.get("id", "")) == "cry": say.push_back("B 키로 모든 아군 %d초 사기 · 공격 속도 +%d%%" % [roundi(float(g.t)), roundi((float(g.rate) - 1.0) * 100.0)])
	if str(g.get("id", "")) == "whisper": say.push_back(("Q 키로 %d초 동안 적의 투사체 멈추기 · " % roundi(float(g.stop_t)) if Whisper.way() == "stop" else "Q 키로 투사체를 쏜 적에게 되돌리기 · ") + Whisper.way_line())
	if str(g.get("id", "")) == "wings": say.push_back(Wings.high() + " · 높은 곳에서 떨어지면 저절로 펴져 천천히 내려옴 · B 키로 끄고 켜기")
	if g.has("steal"): say.push_back("%d m 안의 적에게서 체력 흡수 (가까울수록 많이, 최대 %d%%)" % [roundi(float(g.far)), roundi(float(g.steal) * 100.0)])
	if g.has("speed"): say.push_back("이동 속도 +%d%%" % roundi((float(g.speed) - 1.0) * 100.0))
	if g.has("dodge"): say.push_back("회피율 %d%%" % roundi(float(g.dodge) * 100.0))
	if g.has("ward"): say.push_back("%d초 동안 안 맞으면 방어막 %d" % [roundi(float(g.ward_t)), roundi(float(g.ward))])
	if bool(g.get("immune", false)): say.push_back("상태 이상 면역")
	if not bool(g.get("undead", true)): say.push_back("좀비 스테이지 제외")
	if str(g.get("id", "")) == "tower": say.push_back("게이지가 가득 차면 X 키로 세우기")
	return " · ".join(say)

## the customise screen's (Ui.render_custom) guns to fit out: the eight, and the laser rifle, which takes nothing else, while
## 천리안 조준경 may still go on it or once it sits on it
static func fitted_guns() -> Array:
	var on := Law.scope_gun()
	return Weapons.ORDER + Weapons.PRIZE.filter(func(id): return on == id or on == "" and Law.has_part("farscope") and (Store.save.owned as Array).has(id))
static func gun_name(id: String) -> String: return "%s %s" % [Weapons.LIST[id].model, Weapons.LIST[id].name]
## ...and its card for 천리안 조준경, under the gun's name: nothing until it is yours; then what it is and the button that sets it
## on the gun shown (asked first: it is for good); on a gun, a line on which
func scope_row(into: Container) -> void:
	if not Law.has_part("farscope"): return
	var on := Law.scope_gun(); var here := ui.cu_gun; var P: Dictionary = Law.REWARD.elf.part
	if on != "":
		if on != here: var l := ui.lbl("%s · %s에 달려 있습니다 (옮길 수 없음)" % [P.name, gun_name(on)], ui.f_body, 12, GIFT, true); l.set_meta("scope", on); into.add_child(l)
		return
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", ui._box(Color(NIGHT_UP, 0.75), Color(GIFT, 0.5), 1, 12)); p.set_meta("scope", ""); into.add_child(p)
	var v := ui.vbox(6); p.add_child(v); var h := ui.hbox(8); v.add_child(h)
	h.add_child(ui.lbl(str(P.name), ui.f_bold, 15, GIFT)); var k := ui.lbl("엘프로 완주한 보상", ui.f_mono, 11, Ui.STEEL); k.size_flags_vertical = Control.SIZE_SHRINK_CENTER; h.add_child(k)
	v.add_child(ui.lbl("사거리와 배율에 끝이 없습니다 · 총 하나에만 달 수 있고, 한 번 달면 바꾸거나 뗄 수 없습니다", ui.f_body, 12, Ui.INK, true))
	var b := ui.btn("이 총에 달기", "primary", func() -> void:
		var nm := gun_name(here); var own: bool = here == "pistol" or (Store.save.owned as Array).has(here)
		ui.ask({"head": "천리안 조준경", "code": "YRD-GUN", "title": "%s에 달까요?" % nm, "ok": "이 총에 달기", "no": "더 생각하기", "danger": true, "then": _mount.bind(here),
			"text": "한 번 달면 떼거나 다른 총으로 옮길 수 없습니다. 지금 달려 있는 조준기 자리에 계속 남습니다." + ("" if own else " 이 총은 아직 가지고 있지 않아서 사거나 빌려야 쓸 수 있습니다.")}))
	b.set_meta("mount", here); v.add_child(b)
func _mount(gun: String) -> void:
	if Law.mount(gun): Snd.toy("lens_mount", 1.0)
	ui.render_custom()
## what its sight's row says on the gun it sits on
func scope_slot(col: Container) -> void:
	var l := ui.lbl(str(Law.REWARD.elf.part.name), ui.f_bold, 14, GIFT); l.set_meta("scope", ui.cu_gun); col.add_child(l)
	col.add_child(ui.lbl(_turned("사거리와 배율에 끝이 없음 · 조준 중 마우스 휠로 확대 · 떼거나 바꿀 수 없습니다"), ui.f_body, 12, Ui.STEEL, true))
## the settings' list of keys: the skills', the turret's and the scope's own, once they are yours; and how the medicines of 5-2's store are drunk ((다음 버전), Potion)
func keys_line(into: Container) -> void:
	var say := []
	if Law.has_active("wind"): say.push_back("바람걸음 · 투명 버튼 (끝나고 3분 뒤 다시)" if ui.is_touch else "바람걸음 Q (마우스를 끌어 둘러보는 창에서는 N) · 패드 십자 ↓")
	if Law.has_active("cry"): say.push_back("전쟁의 포효 · 포효 버튼 (스테이지마다 한 번)" if ui.is_touch else "전쟁의 포효 B · 패드 십자 → (스테이지 5는 ↑)")
	if Law.has_active("whisper"): say.push_back("악마의 속삭임 · 속삭임 버튼 (방식은 아래 설정에서)" if ui.is_touch else "악마의 속삭임 Q (마우스를 끌어 둘러보는 창에서는 N) · 방식 바꾸기 J · 패드 십자 ↓")
	if Law.has_passive("wings"): say.push_back("악마의 날개 · %s · 내려가기 버튼 빨리 내려가기 · 날개 버튼 끄고 켜기" % Wings.high() if ui.is_touch else "악마의 날개 %s · C 누르고 있기 빨리 내려가기 · B 끄고 켜기 · 패드 %s 누르고 있기 빨리 내려가기 십자 → (스테이지 5는 ↑) 끄고 켜기" % [Wings.high(), "○" if ui.pad_ps else "B"])
	if not say.is_empty(): into.add_child(ui.lbl("스테이지 1~5의 스킬 · " + " · ".join(say), ui.f_body, 13, Ui.INK, true))
	if Potion.has(): into.add_child(ui.lbl("작아지는 약 · 돌아오는 약 · 약 버튼 마시기 (5초 뒤 키가 10분의 1로, 다시 마시면 원래대로)" if ui.is_touch else
		"작아지는 약 · 돌아오는 약 · Y 마시기 (5초 뒤 키가 10분의 1로, 다시 마시면 원래대로) · 패드 십자 ↑ (" + ("스테이지 3과 5, 2-N은 오른쪽 스틱 누르기" if Law.has_active("cry") or Law.has_passive("wings") else "스테이지 3은 십자 →, 2-N은 " + ("십자 ↓" if Law.has_active("tower") else "오른쪽 스틱 누르기")) + ")", ui.f_body, 13, Ui.INK, true))   # (Main.potion_pad)
	if Law.has_active("tower"):
		into.add_child(ui.lbl("거대 룬 포탑 · 게이지가 가득 차면 포탑 버튼 세우기 · 포탑 앞에서 근접 버튼 망치질" if ui.is_touch else
			"거대 룬 포탑 · 게이지가 가득 차면 X 세우기 · 포탑 앞에서 V 망치질 · 패드 오른쪽 스틱 누르기 세우기 %s 망치질" % ("○" if ui.pad_ps else "B"), ui.f_body, 13, Ui.INK, true))
	if not Law.has_part("farscope"): return
	into.add_child(ui.lbl("천리안 조준경으로 보는 중 · + - 버튼 확대·축소 (누르고 있으면 계속)" if ui.is_touch else
		"천리안 조준경으로 보는 중 · 마우스 휠 또는 + - 확대·축소 · 휠 누르기 ×4로 되돌리기 · 패드 %s 확대 %s 축소" % (["R1", "L1"] if ui.pad_ps else ["RB", "LB"]), ui.f_body, 13, Ui.INK, true))

## developer mode's, among the settings of the 메인메뉴: whichever people's reward to try in stages 1 to 5 without having finished
## stage 6 with it (Law.tried): one at a time, from the next sortie on, nothing of it kept in the save (1.107.0, C-ㄷ-8: for
## the owner to lay the demon's two ways side by side)
func try_row(into: Container) -> void:
	if not Store.settings.dev or ui.in_stage: return
	var r := ui.hbox(10); r.set_meta("try_row", true); into.add_child(r); var l := ui.lbl("종족 보상", ui.f_body, 14, Ui.INK); l.custom_minimum_size = Vector2(96, 0); r.add_child(l)
	var ids := [""] + Races.ORDER
	r.add_child(ui._option(["내 것"] + Races.ORDER.map(func(q): return "%s 시험" % Races.R[q].name), maxi(0, ids.find(Law.tried())), func(j: int) -> void:
		Store.settings.tryRace = ids[j]; Store.persist_settings(); ui.render_settings()))
	into.add_child(ui.lbl("개발자 모드에서만: 스테이지 6을 깨지 않고 고른 종족의 보상을 스테이지 1~5에서 써 봅니다 · 다음 출동부터 적용되고 저장에는 남지 않습니다", ui.f_body, 12, Ui.STEEL, true))

## the result sheet's, a stage of 6 won under the law: a line of its own under the last of the sheet's words, and none otherwise; and
## 5-2 cleared for the first time ((다음 버전)): what the giant's store has given you, for whoever has skipped the film of it
var said: Label = null
var due_asked := false   # (which of several rewards a save from before keeps: asked once a run on the 메인메뉴, Ui.show_screen)
func on_result(q: Dictionary) -> void:
	if said != null: said.get_parent().remove_child(said); said.queue_free(); said = null
	var t := result_line(q) if not q.is_empty() else potion_line(ui.game)
	if t == "" or not ui.ov.has("body"): return
	said = ui.lbl(t, ui.f_bold, 13, GIFT, true); (ui.ov.body as Node).add_child(said); (ui.ov.body as Node).move_child(said, (ui.ov.best as Node).get_index() + 1)
static func potion_line(g: Game) -> String:
	if g == null or g.result != "clear" or g.stage != Store.ST_TOY_BATH or g.potion != null or not Potion.has(): return ""
	return "작아지는 약과 돌아오는 약을 얻었습니다 · 다음 싸움부터 %s 마십니다" % (str(g.potion_how.call()) if g.potion_how.is_valid() else "Y 키로")
static func result_line(q: Dictionary) -> String:
	return "%s 스테이지 6을 끝까지 깼습니다" % Races.josa(str(Races.R[q.race].name), "으로") if bool(q.end) else "스테이지 6의 법칙 · " + Law.line()
