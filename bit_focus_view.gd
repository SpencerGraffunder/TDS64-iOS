extends CanvasLayer
class_name BitFocusView



























signal closed


var _bg: Sprite2D

const PANEL: = Vector2(560, 780)

































const BIT_AT: = Vector2(140.0, 570.0)






const BIT_SCALE: = 6.0







const NAME_AT: = Vector2(270.0, 700.0)
const NAME_FONT: = 53

const RACE_BOX: = Rect2(270, 655, 250, 30)
const HOME_LABEL: = Rect2(270, 610, 120, 30)
const HOME_VALUE: = Rect2(400, 610, 120, 30)
const BDAY_LABEL: = Rect2(270, 578, 120, 30)
const BDAY_VALUE: = Rect2(400, 578, 120, 30)


const JOB_LABEL: = Rect2(130, 490, 180, 30)
const JOB_VALUE: = Rect2(315, 490, 180, 30)
const JOB_WIDE: = Rect2(130, 490, 360, 30)
const DREAM_LABEL: = Rect2(130, 455, 180, 30)
const DREAM_VALUE: = Rect2(315, 455, 180, 30)
const STAR_AT: = Vector2(60.0, 455.0)





const SKILL_NAME: = Rect2(70, 365, 350, 37)
const SKILL_NUM: = Rect2(453, 372, 29, 27)
const SKILL_STEP: = 53.0

const BUTTON_ART: = Vector2(163.0, 138.0)


const BUTTON_Y: = 30.0


const PICK_TOP: = 110.0
const PICK_GAP: = 10.0
const PICK_BACK: = Vector2(200.0, 50.0)
const DRESS_LEFT: = 35.0
const JOB_CENTRE: = 280.0
const EVICT_RIGHT: = 525.0
const JOB_CAPTION: = Rect2(17, 25, 132, 30)
const BTN_CAPTION: = Rect2(22, 25, 120, 30)







const ROW_FONT: = 38
const BUTTON_INK: = 0.72





const INK_SINK: = 3.3

const CATEGORY_KEYS: = ["kFOOD", "kSERVICE", "kRECREATION", "kRETAIL"]
const CATEGORIES: = ["FOOD", "SERVICE", "RECREATION", "RETAIL"]













const LABEL_INK: = Color8(176, 177, 177)
const ROW_LABEL_INK: = Color8(178, 178, 180)
const VALUE_INK: = Color8(135, 220, 255)

const BUTTON_FONT: = 38
const SKILL_FONT: = 38
const TITLE_FONT: = 40
const TITLE_DARK: = Color8(36, 43, 74)
const TITLE_Y: = 34.0

var _tower: Node
var _who: BitizenInfo
var _u: = 1.0
var _panel: Control










var split_side: = 0

func open(tower: Node, who: BitizenInfo) -> void :





	Sound.play("selectCharacter")
	_tower = tower
	_who = who
	_u = tower.ui_u()
	layer = 21
	tower.add_child(self)



	var vp: Vector2 = tower.ui_vp()
	var bg_root: = Control.new()
	tower.fit_screen_bg(bg_root, split_side)
	add_child(bg_root)
	var root: = Control.new()
	root.size = vp
	root.position = tower.ui_origin_for(split_side)
	add_child(root)




	GlowBackground.make(bg_root, tower)

	_panel = Control.new()
	_panel.position = ((vp - PANEL * _u) * 0.5).round()
	_panel.size = PANEL * _u
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(_panel)





	var frame: Texture2D = load("res://assets/ui/bitfocus/ff_dialog_profile.png")
	if frame != null:
		_bg = Sprite2D.new()
		_bg.texture = frame
		_bg.centered = false
		_bg.scale = Vector2(_u, _u)
		_bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_panel.add_child(_bg)
	_draw_profile()

	Press.wire_all(self)



func _set_plain(on: bool) -> void :
	if _bg != null and is_instance_valid(_bg):
		_bg.visible = not on
	if not on:
		return
	var plain: Control = StockingView.make_panel(Vector2.ZERO, _u)
	_panel.add_child(plain)
	_panel.move_child(plain, 0)
	_page(plain)


func _clear() -> void :
	for c in _panel.get_children():
		if c.has_meta("page"):
			c.queue_free()


func _page(n: Node) -> Node:
	n.set_meta("page", true)
	return n


func _w() -> float:
	return PANEL.x * _u * _tower.TEXT_SCALE / _tower.SCALE



func _up(y: float) -> float:
	return PANEL.y - y




func _box(text: String, r: Rect2, col: Color, font: = ROW_FONT, left: = false) -> Node:
	var ink: float = float(font) * BUTTON_INK / _u
	var y: float = _up(r.position.y + r.size.y) + (r.size.y - ink) * 0.5 + INK_SINK
	var w: float = 0.0 if left else r.size.x * _u * _tower.TEXT_SCALE / _tower.SCALE
	return _page(_tower._text(_panel, text, Vector2(r.position.x, y) * _u, col, w, font))






func _race_name() -> String:
	var r: = str(_who.race)
	if r == "":
		return ""
	var stem: = r.substr(0, 1).to_upper() + r.substr(1)
	for cand in [stem, stem + "Male", stem + "Female"]:






		var got: String = _tower.loc("template_race_name_%s" % cand, "")
		if got != "":
			return got
	return stem




func refresh() -> void :
	_draw_profile()


func _draw_profile() -> void :
	_clear()
	_set_plain(false)






	var body: Node2D = _tower.make_worker(_who.to_worker())
	if body != null:
		body.scale = Vector2(BIT_SCALE * _u, BIT_SCALE * _u)
		body.position = Vector2(BIT_AT.x - 12.0 * BIT_SCALE, 
			_up(BIT_AT.y) - 24.0 * BIT_SCALE) * _u
		_panel.add_child(_page(body))


	_page(_tower._text(_panel, _who.full_name(), 
		Vector2(NAME_AT.x, _up(NAME_AT.y) - float(NAME_FONT) * BUTTON_INK / _u) * _u, 
		Color.WHITE, 0.0, NAME_FONT))
	_box(_race_name(), RACE_BOX, LABEL_INK)




	_box(_tower.loc("kHOME:", "HOME  :"), HOME_LABEL, LABEL_INK)
	_box(_home_line(), HOME_VALUE, VALUE_INK, ROW_FONT, true)
	_box(_tower.loc("kB-DAY:", "B-DAY:"), BDAY_LABEL, LABEL_INK)
	_box(_birthday_line(), BDAY_VALUE, VALUE_INK, ROW_FONT, true)

	if _who.work_floor != BitizenInfo.NONE and _who.work_floor < _tower._floors.size():
		var lg = _tower._floors[_who.work_floor]["logic"]
		_box(_tower.loc("kCurrentJob:", "Current Job:"), JOB_LABEL, ROW_LABEL_INK)

		_box(str(lg.floor_name), JOB_VALUE, 
			_tower.HEADER_TEXT_BY_TYPE.get(int(lg.floor_type), Color.WHITE))
	else:


		_box(_tower.loc("kUnemployed", "UNEMPLOYED"), JOB_WIDE, ROW_LABEL_INK)
	_draw_dream_row()

	for i in CATEGORIES.size():
		var tint: Color = _tower.HEADER_TEXT_BY_TYPE.get(i, Color.WHITE)
		var drop: float = float(i) * SKILL_STEP
		_box(_tower.loc(CATEGORY_KEYS[i], CATEGORIES[i]), 
			Rect2(SKILL_NAME.position - Vector2(0, drop), SKILL_NAME.size), 
			tint, SKILL_FONT, true)
		_box(str(Rand48.skill_for(_who.seed_value, i)), 
			Rect2(SKILL_NUM.position - Vector2(0, drop), SKILL_NUM.size), tint, SKILL_FONT)




	var job_on: bool = _tower.tutorial == null\
	or _tower.tutorial.flag("shouldHighlightJobButton", 0) == 0













	_button("dressup_button", DRESS_LEFT, BTN_CAPTION, 
		_tower.loc("kBitDressUp", "DRESS UP"), _open_wardrobe, job_on)







	_button("job_button", JOB_CENTRE - BUTTON_ART.x * 0.5, JOB_CAPTION, 
		_tower.loc("kJob", "JOB"), _open_newjob, job_on)


	_button("evict_button", EVICT_RIGHT - BUTTON_ART.x, BTN_CAPTION, 
		_tower.loc("kEvict", "EVICT"), _evict, job_on)





















	_sync_close_latch()





func _home_line() -> String:
	var fmt: String = _tower.loc("kFLOOR D", "LEVEL %d")
	if _who.home_floor == BitizenInfo.NONE or _who.home_floor >= _tower._floors.size():
		return ""
	return fmt.replace("%d", str(_tower.level_of_row(_who.home_floor)))



















func _draw_dream_row() -> void :
	if _who.dream_floor < 0:
		return
	var name_d: = BuildRules.name_of_fid(_who.dream_floor)
	if name_d == "":
		return
	_box(_tower.loc("kDreamJob:", "Dream Job:"), DREAM_LABEL, ROW_LABEL_INK)
	_box(name_d, DREAM_VALUE, 
		_tower.HEADER_TEXT_BY_TYPE.get(BuildRules.type_of_fid(_who.dream_floor), Color.WHITE))




	var here: = -1
	if _who.work_floor != BitizenInfo.NONE and _who.work_floor < _tower._floors.size():
		here = BuildRules.fid_of(str(_tower._floors[_who.work_floor]["data"].get("uid", "")))
	var lit: bool = _who.in_dream_job(here)
	var tex: Texture2D = load("res://assets/ui/bitfocus/star_%s.png"
		%("active" if lit else "inactive"))
	if tex == null:
		return
	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(_u, _u)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	sp.position = Vector2(STAR_AT.x, PANEL.y - STAR_AT.y - tex.get_size().y) * _u
	_panel.add_child(_page(sp))





func _button(art: String, left: float, cap: Rect2, label: String, act: Callable, 
		on: bool) -> void :
	var tex: Texture2D = load("res://assets/ui/bitfocus/%s.png" % art)
	if tex == null:
		return
	var size: Vector2 = tex.get_size()
	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.position = Vector2(left, _up(BUTTON_Y) - size.y) * _u
	btn.size = size * _u
	btn.disabled = not on
	btn.set_meta("bf_button", art)
	if act.is_valid():
		btn.pressed.connect(act)
	_panel.add_child(_page(btn))

	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(_u, _u)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.add_child(sp)





	set_button_enabled(art, on)


	var ink: float = float(BUTTON_FONT) * BUTTON_INK / _u
	var y: float = size.y - cap.position.y - cap.size.y + (cap.size.y - ink) * 0.5 + INK_SINK
	_tower._text(btn, label, Vector2(cap.position.x, y) * _u, Color.WHITE, 
		cap.size.x * _u * _tower.TEXT_SCALE / _tower.SCALE, BUTTON_FONT)





func _open_newjob() -> void :
	_tower._open_newjob(_who)








func _open_wardrobe() -> void :
	_tower.open_dress(_who)




func _scrolled(n: Node) -> bool:
	var sc: = n.get_parent()
	return sc is ScrollList and (sc as ScrollList).swallowed_drag()




func _evict() -> void :
	var no: String = str(_tower.staff_change_refusal(_who.work_floor, _who.full_name(), false))
	if no != "":
		_tower._notice(_tower.staff_busy_title(), no)
		return




	_tower.ask("kConfirmFireTitle", "Eviction Notice", 
		_tower.loc("kConfirmEvict", "Are you sure you want to evict %s from your Death Star?")
			%_who.full_name(), 
		func() -> void :
			_tower.evict(_who)
			close())



var _latched_close: = false












func _sync_close_latch() -> void :
	if _tower == null or not is_instance_valid(_tower):
		return
	_sync_tutorial_buttons()
	var want: bool = _tower.tutorial != null and _tower.tutorial.active()\
	and _tower.tutorial.flag("shouldHighlightJobButton", 0) != 0








	if want:
		_latched_close = true
		_tower.disable_close_button(true)
	elif _latched_close:
		_latched_close = false
		_tower.disable_close_button(false)











func _sync_tutorial_buttons() -> void :
	var on: bool = _tower.tutorial == null or not _tower.tutorial.active()\
	or _tower.tutorial.flag("shouldHighlightJobButton", 0) == 0
	for art in ["dressup_button", "evict_button"]:
		var b: Control = button_named(art)
		if b != null and (b as Button).disabled == on:
			set_button_enabled(art, on)


func _process(_dt: float) -> void :
	_sync_close_latch()


func close() -> void :



	if _latched_close and _tower != null and is_instance_valid(_tower):
		_latched_close = false
		_tower.disable_close_button(false)
	closed.emit()
	queue_free()



const MONTH_KEYS: = ["kJAN", "kFEB", "kMAR", "kAPR", "kMAY", "kJUN", 
	"kJUL", "kAUG", "kSEP", "kOCT", "kNOV", "kDEC"]




func _birthday_line() -> String:
	var b: = Rand48.birthday_for(_who.seed_value)
	var month: String = _tower.loc(MONTH_KEYS[b.x - 1], MONTH_KEYS[b.x - 1].substr(1))
	var fmt: String = _tower.loc("kBirthdayStringsd", "%1$s %2$d")




	return fmt.replace("%1$s", month).replace("%2$d", str(b.y))









func set_button_enabled(art: String, on: bool) -> void :
	var btn: Control = button_named(art)
	if btn == null:
		return
	(btn as Button).disabled = not on
	for c in btn.get_children():
		if c is Sprite2D:
			(c as Sprite2D).modulate = Color.WHITE if on else DISABLED_INK
			return




const DISABLED_INK: = Color(1, 1, 1, 0.45)


func button_named(art: String) -> Control:
	for n in _all(self, []):
		if n is Button and str((n as Button).get_meta("bf_button", "")) == art:
			return n as Control
	return null


func _all(n: Node, out: Array) -> Array:
	out.append(n)
	for c in n.get_children():
		_all(c, out)
	return out
