extends CanvasLayer
class_name ResidenceView











































signal closed

const PANEL: = Vector2(560, 780)
const RADIUS: = 18
const TITLE_DARK: = Color8(36, 43, 74)

























const TITLE_BOX: = Rect2(54, 720, 460, 36)
const ROW_LEFT: = 35.0
const ROW_TOP: = 706.0
const ROW: = Vector2(494, 120)
const MOVE_ART: = Vector2(236, 72)
const MOVE_Y: = 30.0
const MOVE_ARROWS: = Vector2(37, 26)
const ARROWS_AT: = Vector2(95.0, 20.0)
const MOVE_LABEL_AT: = Vector2(105.0, 23.0)

const RENT_ART: = Vector2(324, 86)
const RENT_AT: = Vector2(308.0, 61.0)
const RENT_GAP: = 10.0
const OPEN_BOX: = Rect2(23, 16, 99, 92)
const LOCK_ART: = Vector2(58, 72)
const LOCK_AT: = Vector2(71.0, 61.0)
const LOCKED_AT: = Vector2(308.0, 61.0)
const BIT_AT: = Vector2(71.0, 20.0)


const BIT_SCALE: = 4.0
const NAME_BOX: = Rect2(150, 60, 300, 40)
const UNEMPLOYED_BOX: = Rect2(150, 15, 300, 40)
const JOB_LABEL_BOX: = Rect2(135, 15, 145, 40)
const JOB_VALUE_BOX: = Rect2(290, 15, 180, 40)
const STAR_ART: = Vector2(46, 46)
const STAR_AT: = Vector2(23.0, 20.0)




const FONT_S2: = 38
const FONT_S25: = 47
const FONT_S3: = 57
const FONT_24: = 38
const FONT_32: = 50
const TITLE_FONT: = 40
const TITLE_Y: = 34.0
const BUTTON_INK: = 0.72


const INK_SINK: = 3.3

var _tower: Node
var _logic: Node
var _row: = -1
var _u: = 1.0
var _panel: Control
var _rows: Array = []










var split_side: = 0

func open(tower: Node, logic: Node, row: int) -> void :
	_tower = tower
	_logic = logic
	_row = row
	_u = tower.ui_u()
	layer = 20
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



	_panel = StockingView.make_panel(((vp - PANEL * _u) * 0.5).round(), _u)
	root.add_child(_panel)
	_boxed(_panel, TITLE_BOX, str(_logic.floor_name).to_upper(), TITLE_DARK, FONT_S2, true)


	for i in FloorLogic.RESIDENT_SLOTS:
		var holder: = Control.new()
		holder.position = Vector2(ROW_LEFT, _up(ROW_TOP) + float(i) * ROW.y) * _u
		_panel.add_child(holder)
		_rows.append({"i": i, "holder": holder, "key": ""})
	_draw_move()
	refresh()




func _tenants() -> Array:
	return _tower.bitizens.for_home_floor(_row)


func refresh() -> void :
	var tenants: = _tenants()
	for row in _rows:
		var i: int = row["i"]









		var key: = "vacant" if i == tenants.size() else "locked"
		if i < tenants.size():
			var t: BitizenInfo = tenants[i]
			key = "%d/%d/%d/%s" % [t.seed_value, t.work_floor, t.visual_seed(), t.costume]
		if row["key"] == key:
			continue
		row["key"] = key
		for c in row["holder"].get_children():
			c.queue_free()
		if i < tenants.size():
			_draw_tenant(row["holder"], tenants[i])
		elif i == tenants.size():
			_draw_vacant(row["holder"], i)
		else:
			_draw_locked(row["holder"])

	Press.wire_all(self)



func _up(y: float) -> float:
	return PANEL.y - y



func _rup(y: float) -> float:
	return ROW.y - y




func _boxed(host: Node, box: Rect2, text: String, ink: Color, font: int, panel: = false, 
		centre: = true) -> Node:
	var span: float = box.size.x * _u * _tower.TEXT_SCALE / _tower.SCALE
	var px: int = _tower.fit_font(text, font, span)
	var ink_h: float = float(px) * BUTTON_INK / _u
	var base: float = _up(box.position.y + box.size.y) if panel\
	else _rup(box.position.y + box.size.y)
	var y: float = base + (box.size.y - ink_h) * 0.5 + INK_SINK
	return _tower._text(host, text, Vector2(box.position.x, y) * _u, ink, 
		span if centre else 0.0, px)



func _at(host: Node, art: String, art_size: Vector2, at: Vector2, anchor: Vector2) -> Sprite2D:
	var tex: Texture2D = load("res://assets/ui/residential/%s.png" % art)
	if tex == null:
		return null
	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(_u, _u)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.position = Vector2(at.x - art_size.x * anchor.x, 
		_rup(at.y) - art_size.y * (1.0 - anchor.y)) * _u
	host.add_child(sp)
	return sp



func _portrait(holder: Control, who: BitizenInfo) -> void :
	var body: Node2D = _tower.make_worker(who.to_worker())
	if body == null:
		return
	body.scale = Vector2(BIT_SCALE * _u, BIT_SCALE * _u)
	body.position = Vector2(BIT_AT.x - 12.0 * BIT_SCALE, 
		_rup(BIT_AT.y) - 24.0 * BIT_SCALE) * _u
	holder.add_child(body)


func _box(holder: Control, art: String) -> void :
	var tex: Texture2D = load("res://assets/ui/residential/%s.png" % art)
	if tex == null:
		return
	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(_u, _u)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	holder.add_child(sp)


func _draw_tenant(holder: Control, who: BitizenInfo) -> void :
	_box(holder, "apt_box_rented")


	var open_btn: = Button.new()
	open_btn.flat = true
	open_btn.focus_mode = Control.FOCUS_NONE
	open_btn.size = ROW * _u
	open_btn.pressed.connect(_focus.bind(who))
	holder.add_child(open_btn)
	_portrait(holder, who)
	_boxed(holder, NAME_BOX, who.full_name(), Color.WHITE, FONT_S25)




	if who.work_floor != BitizenInfo.NONE and who.work_floor < _tower._floors.size():
		var lg = _tower._floors[who.work_floor]["logic"]
		_boxed(holder, JOB_LABEL_BOX, _tower.loc("kJOB:", "JOB:"), Color.WHITE, FONT_S2)
		_boxed(holder, JOB_VALUE_BOX, str(lg.floor_name).to_upper(), 
			_tower.HEADER_TEXT_BY_TYPE.get(int(lg.floor_type), Color.WHITE), FONT_S2)
	else:
		_boxed(holder, UNEMPLOYED_BOX, _tower.loc("kUnemployed", "UNEMPLOYED"), Color.WHITE, 
			FONT_S2)




	var here: = -1
	if who.work_floor != BitizenInfo.NONE and who.work_floor < _tower._floors.size():
		here = BuildRules.fid_of(str(_tower._floors[who.work_floor]["data"].get("uid", "")))
	if who.in_dream_job(here):
		_at(holder, "star_badge", STAR_ART, STAR_AT, Vector2(0.5, 0.5))


func _draw_vacant(holder: Control, _i: int) -> void :
	_box(holder, "apt_box_for_rent")


	_boxed(holder, OPEN_BOX, _tower.loc("kROpen", "OPEN"), Color.WHITE, FONT_S3)

	var btex: Texture2D = load("res://assets/ui/residential/apt_rent_bttn.png")
	if btex == null:
		return
	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.position = Vector2(RENT_AT.x - RENT_ART.x * 0.5, 
		_rup(RENT_AT.y) - RENT_ART.y * 0.5) * _u
	btn.size = RENT_ART * _u
	btn.disabled = _tower.bux < _tower.rent_cost()
	btn.pressed.connect(_rent)
	holder.add_child(btn)

	var bsp: = Sprite2D.new()
	bsp.texture = btex
	bsp.centered = false
	bsp.scale = Vector2(_u, _u)
	bsp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bsp.modulate = Color(1, 1, 1, 0.5) if btn.disabled else Color.WHITE
	btn.add_child(bsp)




	var caption: String = (_tower.loc("kRentButtonLbl", " RENT FOR %d")
		%_tower.rent_cost()).strip_edges()
	var icon: Texture2D = load("res://assets/ui/bux.png")
	var icon_w: float = icon.get_size().x if icon != null else 0.0
	var px: int = _tower.fit_font(caption, FONT_24, 
		(RENT_ART.x - 20.0) * _u * _tower.TEXT_SCALE / _tower.SCALE)
	var text_w: float = _tower._text_width(caption, px) * _tower.SCALE
	var span: float = text_w + RENT_GAP * _u + icon_w * _u
	var x0: float = (RENT_ART.x * _u - span) * 0.5

	var mid: float = (RENT_ART.y * 0.5 - 2.0) * _u
	var t: Node2D = _tower._text(btn, caption, Vector2.ZERO, Color.WHITE, 0.0, px)
	t.position = Vector2(x0, mid - float(px) * BUTTON_INK * 0.5)
	if icon != null:
		var isp: = Sprite2D.new()
		isp.texture = icon
		isp.centered = false
		isp.scale = Vector2(_u, _u)
		isp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		isp.position = Vector2(x0 + text_w + RENT_GAP * _u, 
			mid - icon.get_size().y * 0.5 * _u)
		btn.add_child(isp)



func _draw_locked(holder: Control) -> void :
	_box(holder, "apt_box_locked")


	_at(holder, "ff_bit_lock", LOCK_ART, LOCK_AT, Vector2(0.5, 0.5))

	var t: Node2D = _tower._text(holder, _tower.loc("kLocked", "LOCKED"), Vector2.ZERO, 
		Color(1, 1, 1, 0.55), 0.0, FONT_32)
	t.position = Vector2(LOCKED_AT.x * _u
		- _tower._text_width(_tower.loc("kLocked", "LOCKED"), FONT_32) * _tower.SCALE * 0.5, 
		(_rup(LOCKED_AT.y) - float(FONT_32) * BUTTON_INK * 0.5) * _u)






func _draw_move() -> void :
	var on: bool = _tower.can_move_floor(_row)
	var left: float = (PANEL.x - MOVE_ART.x) * 0.5
	var top: float = _up(MOVE_Y + MOVE_ART.y)
	var host: = Control.new()
	host.position = Vector2(left, top) * _u
	host.size = MOVE_ART * _u
	_panel.add_child(host)

	var tex: Texture2D = load("res://assets/ui/residential/ff_bottom_bttn.png")
	if tex != null:
		var sp: = Sprite2D.new()
		sp.texture = tex
		sp.centered = false
		sp.scale = Vector2(_u, _u)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sp.modulate = Color.WHITE if on else Color(1, 1, 1, 0.6)
		host.add_child(sp)

	var arr: Texture2D = load("res://assets/ui/residential/move_arrows.png")
	if arr != null:
		var asp: = Sprite2D.new()
		asp.texture = arr
		asp.centered = false
		asp.scale = Vector2(_u, _u)
		asp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

		asp.position = Vector2(ARROWS_AT.x - MOVE_ARROWS.x, 
			MOVE_ART.y - ARROWS_AT.y - MOVE_ARROWS.y) * _u
		asp.modulate = Color.WHITE if on else Color(1, 1, 1, 0.6)
		host.add_child(asp)


	var lbl: String = _tower.loc("kSMove", "MOVE").to_upper()
	var t: Node2D = _tower._text(host, lbl, Vector2.ZERO, Color.WHITE, 0.0, FONT_24)
	t.position = Vector2(MOVE_LABEL_AT.x, 
		MOVE_ART.y - MOVE_LABEL_AT.y - float(FONT_24) * BUTTON_INK) * _u
	if not on:
		return
	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.size = MOVE_ART * _u
	btn.pressed.connect( func() -> void : _tower._open_move(_row))
	host.add_child(btn)




func _focus(who: BitizenInfo) -> void :
	_tower._open_focus(who, self)


func _rent() -> void :

	_tower.ask("kConfirmBitizenMoveinTitle", "Move bitizen", 
		_tower.loc("kConfirmBitizenMovein", 
			"Move a bitizen in to this apartment immediately at a cost of %d Imperial Bux?")
			%_tower.rent_cost(), 
		func() -> void :
			if _tower.rent_bedroom(_row) != null:
				refresh())


func close() -> void :
	closed.emit()
	queue_free()
