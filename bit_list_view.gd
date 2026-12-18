extends CanvasLayer
class_name BitListView



























































signal closed


enum Sort{JOB = 0, FOOD = 1, SERVICE = 2, RECREATION = 3, RETAIL = 4, DREAM = 5}


const SORT_TYPE: = {1: 0, 2: 1, 3: 2, 4: 3}
const SORT_KEY: = {1: "kFOOD.", 2: "kSERV.", 3: "kREC.", 4: "kRET."}
const SORT_KEY_FB: = {1: "FOOD", 2: "SERV.", 3: "REC.", 4: "RET."}



const TOP_SHADOW_DROP: = 0.75
const SHADOW_TOP: = Vector2(640, 134)
const SHADOW_BOTTOM: = Vector2(640, 144)


const BOTTOM_SHADOW_DROP: = 48.0


const BOX: = Vector2(100, 96)

const BOX_GAP: = 3.0
const BOX_X0: = 13.0
const BOX_DROP: = 20.0


const BADGE_DROP: = 40.0
const BADGE_DROP_DREAM: = 20.0


const JOB_LABEL: = Rect2(12, 14, 76, 70)
const JOB_LABEL_SEL: = Rect2(12, 40, 76, 70)
const CAT_LABEL: = Rect2(12, 58, 76, 30)
const CAT_LABEL_SEL: = Rect2(12, 84, 76, 30)


const ROW: = Vector2(618, 152)









const LIST_GAP: = 4.0












const ROW_BOX: = BitCard.BIT_BOX
const TAB_FONT: = 36
















const INK_DROP: = 3.08


const BUTTON_INK: = 0.72





const DIGIT_DARK: = Color8(28, 34, 62)

var _tower: Node
var _row: = -1
var _logic: Node
var _u: = 1.0
var _root: Control
var _list: Control
var _mode: = 0











var split_side: = 0

func browsing() -> bool:
	return _logic == null


func open(tower: Node, logic: Node, row: int) -> void :
	_tower = tower
	_logic = logic
	_row = row
	_u = tower.ui_u()
	layer = 21
	tower.add_child(self)



	_mode = clampi(int(tower._save.bit_sort_mode), 0, 5)
	if not browsing():
		var t: = int(_logic.floor_type)
		if t >= 0 and t <= 3:
			_mode = t + 1






	var vp: Vector2 = tower.ui_vp()
	var bg_root: = Control.new()
	tower.fit_screen_bg(bg_root, split_side)
	add_child(bg_root)
	_root = Control.new()
	_root.size = vp
	_root.position = tower.ui_origin_for(split_side)
	add_child(_root)


	GlowBackground.make(bg_root, tower)
	_tower._title_bar(bg_root, _tower.loc("kBitizens", "Bitizens") if browsing()
		else _tower.loc("kHIRE WORKER", "HIRE WORKER"), split_side)
	_fill()



func candidates() -> Array:
	var out: Array = []
	for b_any in _tower.bitizens.all:
		var b: BitizenInfo = b_any



		if browsing():
			out.append(b)
			continue












		if b.first_name != "" or b.last_name != "":
			continue
		if b.home_floor != BitizenInfo.NONE and b.work_floor != _row:
			out.append(b)
	return _sorted(out)













func _sorted(rows: Array) -> Array:
	var keyed: Array = []
	for i in rows.size():
		keyed.append([_sort_key(rows[i] as BitizenInfo), i])
	keyed.sort_custom( func(a: Array, b: Array) -> bool:
		return a[0] < b[0] if a[0] != b[0] else a[1] < b[1])
	var out: Array = []
	for k in keyed:
		out.append(rows[int((k as Array)[1])])
	return out


func _sort_key(b: BitizenInfo) -> int:
	match _mode:
		Sort.DREAM:

			if b.work_floor == BitizenInfo.NONE or b.work_floor >= _tower._floors.size():
				return 1
			var uid: = str(_tower._floors[b.work_floor]["data"].get("uid", ""))
			return 0 if BuildRules.fid_of(uid) == b.dream_floor else 1
		Sort.JOB:



















			if b.work_floor == BitizenInfo.NONE or b.work_floor >= _tower._floors.size():
				return -1
			return int((_tower._floors[b.work_floor]["data"] as Dictionary).get("type", -1))
		_:

			return - Rand48.skill_for(b.seed_value, int(SORT_TYPE.get(_mode, 0)))














func refresh() -> void :
	_fill()


func _fill() -> void :
	var vp: Vector2 = _tower.ui_vp()
	for c in _root.get_children():
		if c.has_meta("bl_page"):
			c.queue_free()
	var page: = Control.new()
	page.set_meta("bl_page", true)
	page.size = vp
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(page)

	var shadow_y: float = _tower.title_bar_art() * TOP_SHADOW_DROP * _u
	var list_top: float = shadow_y + (SHADOW_TOP.y + LIST_GAP) * _u
	var people: = candidates()
	if people.is_empty():


		_tower._text(page, _tower.loc("kNoBitizens", 
			"Build apartments to get bitizens to move into the Death Star."), 
			Vector2(0, list_top + 40.0 * _u), Color.WHITE, 
			vp.x * _tower.TEXT_SCALE / _tower.SCALE, BitCard.ROW_FONT)
	else:
		var col: = StockingView.make_scroller(page, Vector2(0, list_top), 
			Vector2(vp.x, vp.y - list_top), 0)
		for i in people.size():
			_slide_row(_draw_row(col, people[i] as BitizenInfo), i, vp)
		var pad: = Control.new()
		pad.custom_minimum_size = Vector2(vp.x, SHADOW_BOTTOM.y * _u)
		pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(pad)



	_shadow(page, "bl_bottom_shadow", SHADOW_BOTTOM, 
		vp.y - SHADOW_BOTTOM.y * _u + BOTTOM_SHADOW_DROP * _u)
	var top: = _shadow(page, "bl_top_shadow", SHADOW_TOP, shadow_y)
	if top != null:
		for i in 6:
			_sort_tab(top, i)
	Press.wire_all(self)


func _shadow(page: Control, art: String, size: Vector2, y: float) -> Control:
	var tex: Texture2D = load("res://assets/ui/bitlist/%s.png" % art)
	if tex == null:
		return null
	var holder: = Control.new()
	holder.position = Vector2(0, y)
	holder.size = size * _u
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(holder)
	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(_u, _u)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	holder.add_child(sp)
	return holder



func _sort_tab(parent: Control, i: int) -> void :
	var sel: bool = i == _mode

	var art: = "bl_box_0"
	if sel:
		art = "bl_box_2" if i == 0 else "bl_box_%d" % i
	var tex: Texture2D = load("res://assets/ui/bitlist/%s.png" % art)
	if tex == null:
		return
	var at: = Vector2(float(i) * (BOX.x + BOX_GAP) + BOX_X0, BOX_DROP) * _u
	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.position = at
	btn.size = tex.get_size() * _u
	btn.set_meta("bl_tab", i)
	btn.pressed.connect( func() -> void :
		if i == _mode:
			return
		_mode = i
		_tower._save.bit_sort_mode = i
		_fill())
	parent.add_child(btn)
	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(_u, _u)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.add_child(sp)

	var h: float = tex.get_size().y
	if i == 0:

		_boxed(btn, JOB_LABEL_SEL if sel else JOB_LABEL, h, 
			_tower.loc("kJob", "JOB"), Color.WHITE, TAB_FONT, true)
		return
	var badge: Texture2D = load("res://assets/ui/bitlist/bl_badge_%d.png" % i)
	if badge != null:
		var bs: = Sprite2D.new()
		bs.texture = badge
		bs.centered = false
		bs.scale = Vector2(_u, _u)
		bs.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

		bs.position = Vector2((BOX.x - badge.get_size().x) * 0.5, 
			BADGE_DROP_DREAM if i == 5 else BADGE_DROP) * _u
		btn.add_child(bs)
	if i == 5:
		return
	var t: int = int(SORT_TYPE[i])
	_boxed(btn, CAT_LABEL_SEL if sel else CAT_LABEL, h, 
		_tower.loc(str(SORT_KEY[i]), str(SORT_KEY_FB[i])), 
		_tower.HEADER_TEXT_BY_TYPE.get(t, Color.WHITE), TAB_FONT, true)






func _boxed(parent: Node, box: Rect2, h: float, text: String, ink: Color, font: int, 
		centre: = false) -> void :


	var top: float = h - box.position.y - box.size.y


	var y: float = top * _u + (box.size.y * _u - float(font) * BUTTON_INK) * 0.5 + INK_DROP * _u
	_tower._text(parent, text, Vector2(box.position.x * _u, y), ink, 
		box.size.x * _u * _tower.TEXT_SCALE / _tower.SCALE if centre else 0.0, font)



func _draw_row(col: Control, who: BitizenInfo) -> Control:
	var vp: Vector2 = _tower.ui_vp()
	var row: = Control.new()
	row.custom_minimum_size = Vector2(vp.x, ROW.y * _u)
	row.mouse_filter = Control.MOUSE_FILTER_PASS
	row.set_meta("bl_row", who.seed_value)
	col.add_child(row)
	var x0: float = (vp.x - ROW.x * _u) * 0.5

	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_filter = Control.MOUSE_FILTER_PASS
	btn.position = Vector2(x0, 0)
	btn.size = ROW * _u
	btn.pressed.connect( func() -> void :
		var sc: Node = col.get_parent()
		if sc is ScrollList and (sc as ScrollList).swallowed_drag():
			return
		_pick(who))
	row.add_child(btn)

	var box: Texture2D = load("res://assets/ui/bitlist/bit_list_picker_box.png")
	if box != null:
		var sp: = Sprite2D.new()
		sp.texture = box
		sp.centered = false
		sp.scale = Vector2(_u, _u)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		btn.add_child(sp)



	var info: = Control.new()
	info.position = Vector2(ROW_BOX.x * _u, 0)
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(info)


	BitCard.draw(_tower, _u, btn, info, who, 
		int(SORT_TYPE[_mode]) if SORT_TYPE.has(_mode) else -1, "kJob")
	return row



func _slide_row(row: Control, slot: int, vp: Vector2) -> void :
	if row == null:
		return


	var inner: = Control.new()
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.size = row.custom_minimum_size
	for c in row.get_children():
		row.remove_child(c)
		inner.add_child(c)
	row.add_child(inner)
	var from: float = vp.x if slot % 2 == 0 else - vp.x
	inner.position.x = from
	var t: Tween = inner.create_tween()
	t.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	t.tween_property(inner, "position:x", 0.0, 0.28)







func _ask_hire(who: BitizenInfo) -> void :













	var refusal: String = str(_tower.staff_change_refusal(who.work_floor, who.full_name(), true))
	if refusal != "":
		_tower.offer_hurry_for(who, refusal)
		return
	var where: String = _tower.floor_name_at(_row)
	_tower.ask("kHireBit?", "Hire Bitizen?", 
		_tower.loc("kGiveSaJob?", "Give %1$s a job in the %2$s?")
			.replace("%1$s", who.given_name()).replace("%2$s", where), 
		func() -> void :
			_tower.hire(_row, who)
			close())


func _pick(who: BitizenInfo) -> void :
	if browsing():
		_tower._open_focus(who, self)
		return
	_ask_hire(who)


func close() -> void :
	closed.emit()
	queue_free()
