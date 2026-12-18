extends CanvasLayer
class_name NewJobView


















































signal closed



const HEADER: = Vector2(640, 246)
const ROW_PLATE: = Vector2(584, 152)
const NOJOB: = Vector2(600, 180)



















const CAT_X_NEWJOB: = 442.5
const HEAD_ROW: = 109.0
const HEAD_INK: = 54.0


const CARD_SRC: = Vector2(600, 300)
const CARD: = Vector2(594, 294)
const CARD_FIT: = 0.95
const CARD_BAND_DROP: = 17.0
const CARD_NAME_DROP: = 30.0













const NOJOB_INK: = Color8(96, 96, 126)

const HEAD_FONT: = 40
const NOJOB_FONT: = 24



var _tower: Node
var _who: BitizenInfo
var _u: = 1.0
var _root: Control
var _page: Control
var _bar_art: = 0.0










var split_side: = 0

func open(tower: Node, who: BitizenInfo) -> void :
	_tower = tower
	_who = who
	_u = tower.ui_u()
	layer = 21
	tower.add_child(self)





	var vp: Vector2 = tower.ui_vp()
	var bg_root: = Control.new()
	tower.fit_screen_bg(bg_root, split_side)
	add_child(bg_root)
	_root = Control.new()
	_root.size = vp
	_root.position = tower.ui_origin_for(split_side)
	add_child(_root)
	GlowBackground.make(bg_root, tower)
	_bar_art = _tower._title_bar(bg_root, _tower.loc("kNEW JOB", "NEW JOB"), split_side)
	_tower._show_close_button(true)
	_fill()





func _tut_points_here() -> bool:
	var t = _tower.tutorial
	return t != null and t.active() and t.flag("shouldShowHiringArrow", 0) != 0



func _fit() -> float:
	return _tower.ui_width() / CARD_SRC.x * CARD_FIT


func _up(y: float, h: float) -> float:
	return h - y


































func floors_offered() -> Array:
	var out: Array = []
	for row in (_tower._floors as Array).size():
		var lg = _tower._floors[row]["logic"]
		if lg.is_residential() or lg.is_imperial() or (lg.products as Array).is_empty():
			continue
		if row == _who.work_floor:
			continue
		if (lg.workers as Array).size() >= (lg.products as Array).size():
			continue
		out.append(row)
	return out


func _fill() -> void :
	var vp: Vector2 = _tower.ui_vp()
	for c in _root.get_children():
		if c.has_meta("nj_page"):
			c.queue_free()
	_page = Control.new()
	_page.set_meta("nj_page", true)
	_page.size = vp
	_page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_page)

	var top: float = _bar_art * _u
	var head_h: float = _header(top)
	var s: float = _fit()
	var col: = StockingView.make_scroller(_page, Vector2(0, top + head_h), 
		Vector2(vp.x, vp.y - top - head_h), 0)


	var spacer: = Control.new()
	spacer.custom_minimum_size = Vector2(vp.x, HEAD_ROW * s)
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spacer.set_meta("nj_head", true)
	col.add_child(spacer)
	_tower._text(spacer, _tower.loc("kAssignAJob", "Assign A Job"), 
		Vector2(0, HEAD_INK * s), Color.WHITE, 
		vp.x * _tower.TEXT_SCALE / _tower.SCALE, int(round(float(HEAD_FONT) * s)))

	_nojob_row(col, s, vp)
	var first: = true
	for row in floors_offered():
		_floor_row(col, row, s, vp, first)
		first = false
	var pad: = Control.new()
	pad.custom_minimum_size = Vector2(vp.x, CARD.y * s * 0.4)
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(pad)




func _header(top: float) -> float:
	var vp: Vector2 = _tower.ui_vp()
	var k: float = vp.x / HEADER.x
	var host: = Control.new()
	host.position = Vector2(0, top)
	host.size = HEADER * k
	host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.set_meta("nj_header", true)
	_page.add_child(host)
	_sprite(host, "hire_top_bg_container", Vector2.ZERO, k)













	var plate_at: = Vector2((HEADER.x - ROW_PLATE.x) * 0.5, (HEADER.y - ROW_PLATE.y) * 0.5)
	var plate: = Control.new()
	plate.position = plate_at * k
	plate.size = ROW_PLATE * k
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.set_meta("nj_plate", true)
	host.add_child(plate)
	_sprite(plate, "hire_bitizen_container", Vector2.ZERO, k)

	var info: = Control.new()
	info.position = Vector2(BitCard.BIT_BOX.x * k, 0)
	info.size = Vector2(BitCard.INFO_BOX.x * k, ROW_PLATE.y * k)
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.add_child(info)










	BitCard.draw(_tower, k, plate, info, _who, -1, "kCurrentJob:", CAT_X_NEWJOB)
	return HEADER.y * k




func _nojob_row(col: Control, s: float, vp: Vector2) -> void :
	var already: bool = _who.work_floor == BitizenInfo.NONE
	var holder: = Control.new()
	holder.custom_minimum_size = Vector2(vp.x, NOJOB.y * s)
	holder.mouse_filter = Control.MOUSE_FILTER_PASS
	holder.set_meta("nj_nojob", true)
	col.add_child(holder)
	var x0: float = (vp.x - NOJOB.x * s) * 0.5
	_sprite(holder, "hire_nojob_container", Vector2(x0 / s, 0), s)

	var f: int = int(round(float(NOJOB_FONT) * s))
	_tower._text(holder, _tower.loc("kUnemployed", "UNEMPLOYED"), 
		Vector2(x0, NOJOB.y * s * 0.24), Color.WHITE, 
		NOJOB.x * s * _tower.TEXT_SCALE / _tower.SCALE, f)
	_tower._text(holder, _tower.loc("kNoJob", "No Job"), 
		Vector2(x0, NOJOB.y * s * 0.58), NOJOB_INK, 
		NOJOB.x * s * _tower.TEXT_SCALE / _tower.SCALE, f)

	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_filter = Control.MOUSE_FILTER_PASS
	btn.size = Vector2(NOJOB.x * s, NOJOB.y * s)
	btn.position = Vector2(x0, 0)









	btn.disabled = already or _tut_points_here()
	btn.pressed.connect( func() -> void :
		var sc: Node = holder.get_parent().get_parent()
		if sc is ScrollList and (sc as ScrollList).swallowed_drag():
			return
		_quit_job())
	holder.add_child(btn)







func _floor_row(col: Control, row: int, s: float, vp: Vector2, first: = false) -> void :
	var lg = _tower._floors[row]["logic"]
	var uid: = str(lg.floor_uid)
	var card: = Control.new()
	card.custom_minimum_size = Vector2(vp.x, CARD.y * s)
	card.mouse_filter = Control.MOUSE_FILTER_PASS
	card.set_meta("nj_floor", row)
	col.add_child(card)
	var x0: float = (vp.x - CARD.x * s) * 0.5
	var trim: Vector2 = (CARD_SRC - CARD) * 0.5 * s

	if first and _tut_points_here() and _tower.tutorial != null:
		_tower.tutorial.adopt_arrow(TutorialArrow.above_card(card, x0, CARD, s))

	var plate: Texture2D = load("res://assets/ui/album/album_level_container.png")
	if plate != null:
		var sp: = Sprite2D.new()
		sp.texture = plate
		sp.centered = false
		sp.scale = Vector2(s, s)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sp.position = Vector2(x0, 0) - trim
		card.add_child(sp)


	var art: Node2D = _tower.make_floor_art(uid, true)
	var art_k: float = (CARD.x - 38.0) / 128.0
	if art != null:
		art.scale = Vector2(art_k * s, art_k * s)
		art.position = Vector2(x0 + (CARD.x * 0.5 - 4.0 - 128.0 * art_k * 0.5) * s, 
			(CARD.y - 24.0 - 48.0 * art_k) * s)
		card.add_child(art)

	var band: Texture2D = load("res://assets/ui/album/album_level_header_%d.png"
		%int(lg.floor_type))
	if band != null:
		var bs: = Sprite2D.new()
		bs.texture = band
		bs.centered = false
		bs.scale = Vector2(s, s)
		bs.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		bs.position = Vector2(x0 + (CARD.x - band.get_size().x) * 0.5 * s, CARD_BAND_DROP * s)
		card.add_child(bs)

	var f: int = int(round(22.0 * s))
	_tower._text(card, str(lg.floor_name).to_upper(), 
		Vector2(x0, CARD_NAME_DROP * s), Color.BLACK, 
		CARD.x * s * _tower.TEXT_SCALE / _tower.SCALE, f)

	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_filter = Control.MOUSE_FILTER_PASS
	btn.position = Vector2(x0, 0)
	btn.size = Vector2(CARD.x * s, CARD.y * s)
	btn.pressed.connect( func() -> void :
		var sc: Node = card.get_parent().get_parent()
		if sc is ScrollList and (sc as ScrollList).swallowed_drag():
			return
		_take_job(row))
	card.add_child(btn)


func _sprite(host: Control, art: String, at: Vector2, k: float) -> Sprite2D:
	var tex: Texture2D = load("res://assets/ui/newjob/%s.png" % art)
	if tex == null:
		return null
	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(k, k)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.position = at * k
	host.add_child(sp)
	return sp


func _boxed(host: Control, box: Rect2, text: String, ink: Color, font: int, k: float) -> void :
	var span: float = box.size.x * k * _tower.TEXT_SCALE / _tower.SCALE
	var f: int = _tower.fit_font(text, int(round(float(font) * k)), span)
	_tower._text(host, text, 
		Vector2(box.position.x * k, (_up(box.position.y + box.size.y, ROW_PLATE.y)) * k), 
		ink, span, f)


func _dream_name() -> String:
	var fid: int = _who.dream_floor
	if fid < 0:
		return "-"
	return BuildRules.name_of_fid(fid)







func close() -> void :
	closed.emit()
	queue_free()
















func _take_job(row: int) -> void :



	_tower._tut_event("JOB_CHANGED")
	_tower.hire(row, _who)
	_tower._dirty = true
	_tower._close_all_modals()









func _quit_job() -> void :
	_tower.unassign(_who)
	_tower._dirty = true
	_tower._close_all_modals()
