extends CanvasLayer
class_name HireView




















































signal closed


const BIT_BOX: = BitCard.BIT_BOX
const INFO_BOX: = BitCard.INFO_BOX
const ROW_W: = BIT_BOX.x + INFO_BOX.x
const ROW_PITCH: = BitCard.ROW_PITCH

const TOP_GAP: = 1.5



const NAME_BOX: = BitCard.NAME_BOX








const NAME_FONT: = BitCard.NAME_FONT


const CAT_X: = BitCard.CAT_X
const CAT_DX: = BitCard.CAT_DX
const CAT_Y: = BitCard.CAT_Y
const COUNT_BOX: = BitCard.COUNT_BOX
const ROW_FONT: = BitCard.ROW_FONT
const JOB_LABEL: = BitCard.JOB_LABEL
const JOB_VALUE: = BitCard.JOB_VALUE

const JOB_NONE: = BitCard.JOB_NONE
const DREAM_LABEL: = BitCard.DREAM_LABEL
const DREAM_VALUE: = BitCard.DREAM_VALUE







const BIT_AT: = BitCard.BIT_AT





const BIT_SCALE: = BitCard.BIT_SCALE

const SEE_ALL: = Vector2(599.0, 81.0)
const SEE_ALL_FONT: = 40

const SEE_ALL_LIFT: = 20.0


const LABEL_INK: = BitCard.LABEL_INK

const NO_JOB_INK: = BitCard.NO_JOB_INK

var _tower: Node
var _logic: Node
var _row: = -1
var _u: = 1.0
var _root: Control
var _rows: Array = []
var _see_all: Control



var _title_h: = 0.0










var split_side: = 0

func open(tower: Node, logic: Node, row: int) -> void :
	_tower = tower
	_logic = logic
	_row = row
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





	var title_h: float = _tower._title_bar(bg_root, _tower.loc("kHireABitizen", "HIRE A BITIZEN"), split_side)
	_title_h = title_h

	var shown: = _fill(vp, title_h)
	_add_see_all(vp, title_h, shown)
	Press.wire_all(self)



func _up(y: float) -> float:
	return INFO_BOX.y - y



func candidates() -> Array:
	var fid: = BuildRules.fid_of(str(_tower._floors[_row]["data"].get("uid", "")))
	var cat: = int(_logic.floor_type)
	var pool: Array = []
	for b_any in _tower.bitizens.all:
		var b: BitizenInfo = b_any
		if b.work_floor != _row:
			pool.append(b)
	var a: Array = []
	var b_list: Array = []
	var c: Array = []
	for who_any in pool:
		var who: BitizenInfo = who_any
		if who.dream_floor == fid:
			a.append(who)
		elif who.work_floor == BitizenInfo.NONE:
			b_list.append(who)
		else:
			c.append(who)


	var by_skill: = func(x: BitizenInfo, y: BitizenInfo) -> bool:
		var sx: = Rand48.skill_for(x.seed_value, cat)
		var sy: = Rand48.skill_for(y.seed_value, cat)
		if sx != sy:
			return sx > sy
		return x.seed_value < y.seed_value
	a.sort_custom(by_skill)
	b_list.sort_custom(by_skill)
	c.sort_custom(by_skill)
	return a + b_list + c















func refresh() -> void :
	if _tower == null or _root == null or not is_instance_valid(_root):
		return





	for c in _root.get_children():
		_root.remove_child(c)
		c.queue_free()
	_rows.clear()
	_see_all = null
	var vp: Vector2 = _tower.ui_vp()
	var shown: = _fill(vp, _title_h)
	_add_see_all(vp, _title_h, shown)
	Press.wire_all(self)



func _fill(vp: Vector2, title_h: float) -> int:
	var list: = candidates()
	var x0: float = (vp.x / _u - ROW_W) * 0.5
	var y: float = title_h * TOP_GAP

	var floor_y: float = vp.y / _u - _tower.HUD_BAR_H - SEE_ALL.y
	var n: = 0










	while n < list.size() and y + ROW_PITCH + ROW_PITCH <= floor_y:
		_add_row(list[n], Vector2(x0, y))
		y += ROW_PITCH
		n += 1
	return n


func _add_row(who: BitizenInfo, at: Vector2) -> void :
	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.position = at * _u
	btn.size = Vector2(ROW_W, ROW_PITCH) * _u
	btn.pressed.connect( func() -> void : _pick(who))
	btn.set_meta("hire_row", who.seed_value)
	_root.add_child(btn)
	_rows.append(btn)

	_piece(btn, "hire_bit_box", Vector2.ZERO)
	var info: = _piece(btn, "hire_info_box", Vector2(BIT_BOX.x, 0.0))



	BitCard.draw(_tower, _u, btn, info, who, int(_logic.floor_type), "kCurrentJob:")






func _piece(parent: Node, art: String, at: Vector2) -> Control:
	var tex: Texture2D = load("res://assets/ui/hire/%s.png" % art)
	if tex == null:
		return null
	var holder: = Control.new()
	holder.position = at * _u
	holder.size = tex.get_size() * _u
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(holder)
	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(_u, _u)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	holder.add_child(sp)
	return holder




func _add_see_all(vp: Vector2, title_h: float, shown: int) -> void :
	if shown >= _tower.bitizens.all.size():
		return
	var tex: Texture2D = load("res://assets/ui/hire/hire_see_all_bttn.png")
	if tex == null:
		return
	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE

	var y: float = vp.y / _u - _tower.HUD_BAR_H - SEE_ALL.y
	var after_rows: float = title_h * TOP_GAP + float(shown) * ROW_PITCH + SEE_ALL_LIFT
	y = minf(y, maxf(after_rows, title_h * TOP_GAP))
	btn.position = Vector2((vp.x / _u - SEE_ALL.x) * 0.5, y) * _u
	btn.size = SEE_ALL * _u
	btn.pressed.connect(_open_full_list)
	_root.add_child(btn)
	_see_all = btn

	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(_u, _u)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.add_child(sp)
	_tower._text(btn, _tower.loc("kSeeAllBitizens", "SEE ALL BITIZENS"), 
		Vector2(0, SEE_ALL.y * 0.5 - 18.0) * _u, Color.WHITE, 
		SEE_ALL.x * _u * _tower.TEXT_SCALE / _tower.SCALE, SEE_ALL_FONT)


func _open_full_list() -> void :
	var logic: = _logic
	var row: = _row
	var tower: = _tower
	close()
	tower._open_bit_list(logic, row)











func _ask_hire(who: BitizenInfo) -> void :
	var where: String = _tower.floor_name_at(_row)
	_tower.ask("kHireBit?", "Hire Bitizen?", 
		_tower.loc("kGiveSaJob?", "Give %1$s a job in the %2$s?")
			.replace("%1$s", who.given_name()).replace("%2$s", where), 
		func() -> void :
			_tower.hire(_row, who)
			close())


func _pick(who: BitizenInfo) -> void :
	_ask_hire(who)


func close() -> void :
	closed.emit()
	queue_free()
