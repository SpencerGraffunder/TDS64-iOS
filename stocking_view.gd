extends CanvasLayer
class_name StockingView












































































signal closed

const U_RATIO: = 4.0


const PANEL: = Vector2(560, 780)
const CANVAS: = Vector2(560, 780)
const BOX: = Rect2(23, 16, 514, 750)
const RADIUS: = 18
const MARGINS: = Vector2(40, 72)
const EDGE: = Color(0.231, 0.592, 0.886, 0.68)





const FONT: = 38
const BUTTON_INK: = 0.72
const INK_SINK: = 3.3



const TITLE_BOX: = Rect2(24, 720, 520, 36)
const TITLE_DARK: = Color8(48, 55, 81)



const INFO_ART: = Vector2(464, 60)
const INFO_Y: = 95.0
const SKILL_LABEL_BOX: = Rect2(10, 8, 130, 45)
const SKILL_VALUE_BOX: = Rect2(150, 8, 71, 45)
const RANK_LABEL_BOX: = Rect2(240, 8, 130, 45)
const RANK_VALUE_BOX: = Rect2(380, 8, 71, 45)
const FOOT_ART: = Vector2(236, 72)
const FOOT_Y: = 25.0
const FOOT_SPLIT: = 280.0
const ARROWS_ART: = Vector2(37, 26)
const UPGRADE_BOX: = Rect2(15, 20, 210, 40)

const MOVE_GAP: = 10.0
const MOVE_SPAN: = 210.0

const LABEL_INK: = Color8(133, 188, 198)
const SKILL_INK: = Color8(112, 241, 93)
const FOOT_INK: = Color8(184, 210, 236)



const ROW_AT: = Vector2(35.0, 710.0)
const BIT_BOX: = Vector2(142.0, 186.0)
const ROW_PITCH: = 186.0

const BOX_INSET: = 17.0
const BOX_DROP: = 2.0


const BIT_AT: = Vector2(71.0, 35.0)


const BIT_SCALE: = 5.0
const SKILL_AT: = Vector2(32.0, 155.0)
const STAR_AT: = Vector2(20.0, 29.0)
const HIRE_BOX: = Rect2(20, 22, 100, 150)

const HIRE_INK: = Color8(190, 236, 255)


const NAME_BOX: = Rect2(25, 135, 260, 30)

const NAME_INK: = Color8(236, 245, 255)
const COIN_AT: = Vector2(347.0, 149.0)
const PROD_AT: = Vector2(45.0, 110.0)
const PROD_SCALE: = 3.0
const PROD_SRC: = 16.0
const CLOCK_AT: = Vector2(60.0, 110.0)
const TIME_BOX: = Rect2(80, 95, 80, 30)
const UNITS_BOX: = Rect2(170, 95, 175, 30)

const UNITS_INK: = Color8(170, 202, 254)
const BUTTON_Y: = 20.0
const BUTTON_GAP: = 5.0
const BUTTON_MARGIN: = 10.0

const BIG_BOX: = Rect2(25, 25, 320, 135)

const LOCKED_INK: = Color8(132, 132, 172)







































const LOCKED_NUDGE_BOX: = Vector2(0.0, 0.0)
const LOCKED_NUDGE_BIT: = Vector2(-8.0, -15.0)




const BAR_ART: = Vector2(200.0, 10.0)
const BAR_INSET: = Vector2(2.0, 1.0)
const BAR_FILL: = Vector2(196.0, 8.0)
const BAR_AT: = Vector2(85.0, 115.0)
const BAR_BACK_SELL: = Color8(80, 167, 96)
const BAR_FILL_SELL: = Color8(34, 223, 43)
const BAR_FILL_WAIT: = Color8(253, 212, 21)
const BAR_BACK_WAIT: = Color.BLACK


const SELL_LABEL_DX: = 101.0

const SELL_INK: = Color8(155, 242, 70)
const WAIT_INK: = Color8(253, 212, 21)


const DIM: = 96 / 255.0

static var _halos: = {}

var _tower: Node
var _logic: Node
var _row: = -1
var _u: = 1.0
var _panel: Control
var _rows: Array = []


var _art: Node = null

var _info_key: = ""










var split_side: = 0

func open(tower: Node, logic: Node, row: = -1) -> void :
	_tower = tower
	_logic = logic
	_row = row




	if _row < 0:
		for r in (tower._floors as Array).size():
			if tower._floors[r]["logic"] == logic:
				_row = r
				break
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

	_panel = _make_panel(((vp - PANEL * _u) * 0.5).round())
	root.add_child(_panel)
	_boxed(_panel, TITLE_BOX, PANEL.y, str(_logic.floor_name), TITLE_DARK)

	for i in _logic.products.size():
		_rows.append(_add_row(i))
	refresh()
	_add_info()




func _staff() -> Array:
	return _tower.staff_of(_row) if _row >= 0 else []




func _add_info() -> void :
	var key: = "%d|%d|%d|%d" % [_logic.total_skill(), _logic.rank, _logic.upgrade_cost(), 
		_tower.bux]
	if key == _info_key:
		return
	_info_key = key
	for c in _panel.get_children():
		if c.has_meta("info"):
			c.queue_free()


	var strip: = Control.new()
	strip.position = Vector2((PANEL.x - INFO_ART.x) * 0.5, _up(INFO_Y + INFO_ART.y)) * _u
	strip.size = INFO_ART * _u
	strip.set_meta("info", true)
	_panel.add_child(strip)
	_sprite(strip, "stocking/ff_bottom_info_bar")


	_boxed(strip, SKILL_LABEL_BOX, INFO_ART.y, 
		_tower.loc("kTotalSkill", " Total Skill").strip_edges(), LABEL_INK)
	_boxed(strip, SKILL_VALUE_BOX, INFO_ART.y, str(_logic.total_skill()), SKILL_INK)
	_boxed(strip, RANK_LABEL_BOX, INFO_ART.y, _tower.loc("kRank:", "Rank:").strip_edges(), 
		LABEL_INK)
	_boxed(strip, RANK_VALUE_BOX, INFO_ART.y, str(_logic.rank), Color.WHITE)








	var tut_feet: bool = _tower.tutorial == null or not _tower.tutorial.active() or _tower.tutorial.flag("areMoveAndUpgradeButtonsDisabled", 0) == 0
	var cost: int = _logic.upgrade_cost()
	var up: = _foot_button(false, tut_feet and _tower.bux >= cost)
	up.set_meta("upgrade", true)
	up.pressed.connect(_gate(_upgrade))
	_boxed(up, UPGRADE_BOX, FOOT_ART.y, _tower.loc("kUpgradeRank", "Upgrade Rank"), FOOT_INK)



	var can_move: bool = tut_feet and _tower.can_move_floor(_row)\
	and _tower.bux >= int(_tower._const("moveFloorCostBux", 1.0))
	var mv: = _foot_button(true, can_move)
	mv.set_meta("move", true)
	if can_move:
		mv.pressed.connect(_gate( func() -> void : _tower._open_move(_row)))
	_icon_and_label(mv, "stocking/move_arrows", ARROWS_ART, 
		_tower.loc("kSMove", "MOVE"), FOOT_INK, MOVE_GAP, MOVE_SPAN, 
		Vector2(FOOT_ART.x, FOOT_ART.y) * 0.5, 1.0 if can_move else 0.45)




func _foot_button(left: bool, on: bool) -> Button:
	var b: = Button.new()
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	b.position = Vector2(FOOT_SPLIT - FOOT_ART.x if left else FOOT_SPLIT, 
		_up(FOOT_Y + FOOT_ART.y)) * _u
	b.size = FOOT_ART * _u
	b.disabled = not on
	b.set_meta("info", true)
	_panel.add_child(b)
	var sp: = _sprite(b, "stocking/ff_bottom_bttn")
	if sp != null and not on:
		sp.modulate = Color(1, 1, 1, 0.45)
	return b



func _up(y: float) -> float:
	return PANEL.y - y




func _sprite(host: Node, path: String, at: = Vector2.ZERO, alpha: = 1.0) -> Sprite2D:
	var tex: Texture2D = load("res://assets/ui/%s.png" % path)
	if tex == null:
		return null
	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(_u, _u)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.position = at * _u
	sp.modulate = Color(1, 1, 1, alpha)
	host.add_child(sp)
	return sp





func _boxed(host: Node, box: Rect2, h: float, text: String, ink: Color, hcentre: = true, 
		alpha: = 1.0) -> Node2D:
	var span: float = box.size.x * _u * _tower.TEXT_SCALE / _tower.SCALE
	var px: int = _tower.fit_font(text, FONT, span)
	var ink_h: float = float(px) * BUTTON_INK / _u
	var y: float = (h - box.position.y - box.size.y) + (box.size.y - ink_h) * 0.5 + INK_SINK
	var t: Node2D = _tower._text(host, text, Vector2(box.position.x, y) * _u, ink, 
		span if hcentre else 0.0, px)
	t.modulate = Color(1, 1, 1, alpha)
	return t



func _ink_w(text: String, px: int) -> float:
	return _tower._text_width(text, px) * _tower.SCALE / _tower.TEXT_SCALE / _u





func _icon_and_label(host: Node, icon: String, art: Vector2, text: String, ink: Color, 
		gap: float, span: float, centre: Vector2, alpha: = 1.0) -> void :
	var k: = 1.0
	var px: = FONT
	var total: float = art.x + gap + _ink_w(text, px)
	while span > 0.0 and total >= span and k > 0.2:
		k *= 0.9
		px = maxi(1, int(roundf(float(FONT) * k)))
		total = art.x * k + gap + _ink_w(text, px)
	var x0: float = centre.x - total * 0.5
	var sp: Sprite2D = _sprite(host, icon, 
		Vector2(x0, centre.y - art.y * k * 0.5), alpha)
	if sp != null:
		sp.scale = Vector2(_u * k, _u * k)
	var t: Node2D = _tower._text(host, text, 
		Vector2(x0 + gap + art.x * k, centre.y - float(px) * BUTTON_INK / _u * 0.5) * _u, 
		ink, 0.0, px)
	t.modulate = Color(1, 1, 1, alpha)




func _upgrade() -> void :
	var cost: int = _logic.upgrade_cost()
	if _tower.bux < cost:
		return
	_ask("kUpgradeFloorStockForBuxTitle", "Upgrade Rank?", 
		_tower.loc("kUpgradeFloorStockForBux?", 
			"Upgrade the amount of stock this level can hold at a cost of %d Imperial Bux?")
			%cost, 
		func() -> void : _do_upgrade(cost))


func _do_upgrade(cost: int) -> void :
	if _tower.bux < cost:
		return
	_tower.bux -= cost
	_logic.rank += 1
	_tower.mission_event("upgradeLevels")
	_tower._dirty = true
	for row in _rows:
		row["key"] = ""
	refresh()
	_add_info()


func _do_quick_sell(i: int, qs: int) -> void :
	if _tower.bux >= qs and _logic.quick_sell(i) > 0:
		_tower.bux -= qs
		_tower._dirty = true
	refresh()
	_add_info()


func _do_hurry(i: int, cost: int) -> void :

















	_tower._tut_event("ORDER_HURRIED")
	if _tower.bux >= cost and _logic.finish_now(i):




		_tower.bux -= cost
		_logic.collect(i)
		_tower._dirty = true
	refresh()
	_add_info()




func _add_row(i: int) -> Dictionary:
	var holder: = Control.new()
	holder.position = Vector2(ROW_AT.x, _up(ROW_AT.y) + i * ROW_PITCH) * _u
	_panel.add_child(holder)
	return {"i": i, "holder": holder, "key": ""}




func _active_product() -> int:
	for i in _logic.slots.size():
		if _logic.slots[i]["state"] == _logic.State.DELIVERING\
		or _logic.slots[i]["state"] == _logic.State.READY:
			return i
	return -1


func refresh() -> void :
	var staff: Array = _staff()
	var active: = _active_product()
	for row in _rows:
		var i: int = row["i"]



		var key: = "%d|%d|%d|%d|%d|%d|%d" % [staff.size(), active, 
			int(_logic.slots[i]["state"]), int(_logic.slots[i]["units"]), 
			_logic.hurry_cost(i), _logic.quick_sell_cost(i), _tower.bux]





		key += "|%d|%d|%d" % [_logic.base_capacity(i), int(_logic.dreamer_slot(i)), 
			int(_logic.effective_minutes(i))]






		if i < staff.size():
			key += "|" + str((staff[i] as BitizenInfo).to_worker())
		if row["key"] == key:
			continue
		row["key"] = key
		for c in row["holder"].get_children():
			c.queue_free()
		_draw_row(row["holder"], i, staff, active)

	Press.wire_all(self)








func _ask(title_key: String, title_fb: String, body: String, then: Callable) -> void :
	_tower.ask(title_key, title_fb, body, then)


func _draw_row(holder: Control, i: int, staff: Array, active: int) -> void :




	var w: int = (_logic.workers as Array).size()
	var units: int = int(_logic.slots[i]["units"])
	var delivering: = i == active
	var worker: BitizenInfo = staff[i] if i < mini(w, staff.size()) else null



	var opaque: bool = (active < 0 or delivering) and (worker != null or units > 0)
	if units > 0 and not delivering:
		opaque = true
	if i == w:
		opaque = true
	var alpha: = 1.0 if opaque else DIM

	var bit_at: = Vector2.ZERO
	var box_at: = Vector2(BIT_BOX.x - BOX_INSET, - BOX_DROP)
	if i > w:
		bit_at += LOCKED_NUDGE_BIT
		box_at += LOCKED_NUDGE_BOX
	var bit_h: = BIT_BOX.y


	var plate: = "ff_bit_box"
	if i == w:
		plate = "ff_bit_box_hire"
	elif i > w:



		plate = "ff_bit_locked_box"
		bit_h = 180.0
	_sprite(holder, "stocking/%s" % plate, bit_at)

	if worker != null:
		_draw_worker(holder, i, worker, bit_at)
	elif i == w:
		_hire_plate(holder, bit_at, bit_h)
	else:
		var lock: Sprite2D = _sprite(holder, "stocking/ff_bit_lock")
		if lock != null:
			var ls: Vector2 = lock.texture.get_size()
			lock.position = (bit_at + (Vector2(BIT_BOX.x, bit_h) - ls) * 0.5) * _u





	var art: = "ff_restock_box"
	if i >= w:
		art = "ff_locked_box"
	elif delivering:
		art = "ff_stocking_box"
	elif units > 0:
		art = "ff_selling_box"
	var box: = Control.new()
	box.position = box_at * _u
	holder.add_child(box)


	holder.set_meta("plate", plate)
	holder.set_meta("box", art)
	holder.set_meta("alpha", alpha)
	var bsp: Sprite2D = _sprite(box, "stocking/%s" % art, Vector2.ZERO, alpha)
	if bsp == null:
		return
	var bw: float = bsp.texture.get_size().x
	var bh: float = bsp.texture.get_size().y




















	if i < w:
		var coin: Sprite2D = _sprite(box, "coin%d" % (i + 1), Vector2.ZERO, alpha)
		if coin != null:
			var cs: Vector2 = coin.texture.get_size()
			coin.position = Vector2(COIN_AT.x - cs.x, bh - COIN_AT.y - cs.y * 0.5) * _u

	if i == w:
		holder.set_meta("action", "")
		_boxed(box, BIG_BOX, bh, _tower.loc("kHireBitizen", "Hire bitizen"), HIRE_INK)
		_hire_button(holder, box, bw, bh)
		return
	if i > w:
		holder.set_meta("action", "")
		_boxed(box, BIG_BOX, bh, _tower.loc("kSItemD:Locked", "ITEM %d: LOCKED") % (i + 1), 
			LOCKED_INK)
		return

	var name_text: String = str(_logic.products[i]["name"]) if i < _logic.products.size() else "?"
	_boxed(box, NAME_BOX, bh, name_text, NAME_INK, true, alpha)

	if delivering:
		_draw_delivering(box, i, bw, bh, alpha)
	elif units > 0:
		_draw_selling(box, i, bw, bh, units, alpha)
	else:
		_draw_restock(box, i, bw, bh, alpha)




func _draw_worker(holder: Control, i: int, who: BitizenInfo, at: Vector2) -> void :
	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.position = at * _u
	btn.size = BIT_BOX * _u


	btn.pressed.connect(_gate( func() -> void : _tower._open_focus(who, self)))
	holder.add_child(btn)

	var body: Node2D = _tower.make_worker(who.to_worker())
	if body != null:
		body.scale = Vector2(BIT_SCALE * _u, BIT_SCALE * _u)

		body.position = Vector2(BIT_AT.x - 12.0 * BIT_SCALE, 
			BIT_BOX.y - BIT_AT.y - 24.0 * BIT_SCALE) * _u
		btn.add_child(body)

	var skill: int = _logic.skill_of(who.to_worker(), _logic.floor_type)
	var t: Node2D = _tower._text(btn, str(skill), Vector2.ZERO, Color.WHITE, 0.0, FONT)
	t.position = Vector2(SKILL_AT.x - _ink_w(str(skill), FONT) * 0.5, 
		BIT_BOX.y - SKILL_AT.y - float(FONT) * BUTTON_INK / _u * 0.5) * _u



	if who.in_dream_job(BuildRules.fid_of(str(_logic.floor_uid))):
		var star: Sprite2D = _sprite(btn, "stocking/star_badge")
		if star != null:
			var ss: Vector2 = star.texture.get_size()
			star.position = Vector2(STAR_AT.x - ss.x * 0.5, 
				BIT_BOX.y - STAR_AT.y - ss.y * 0.5) * _u



func _hire_plate(holder: Control, at: Vector2, h: float) -> void :
	var host: = Control.new()
	host.position = at * _u
	holder.add_child(host)
	_boxed(host, HIRE_BOX, h, _tower.loc("kHire", "HIRE"), HIRE_INK)



func _hire_button(holder: Control, box: Control, bw: float, bh: float) -> void :
	for spec in [[Vector2.ZERO, BIT_BOX, holder], [Vector2.ZERO, Vector2(bw, bh), box]]:
		var btn: = Button.new()
		btn.flat = true
		btn.focus_mode = Control.FOCUS_NONE
		btn.position = (spec[0] as Vector2) * _u
		btn.size = (spec[1] as Vector2) * _u
		btn.pressed.connect(_gate(_hire))
		(spec[2] as Control).add_child(btn)





func _hire() -> void :
	if _tower.bitizens.all.is_empty():
		_tower.tell(_tower.loc("kNoBitizensTitle", "No bitizens"), 
			_tower.loc("kNoBitizens", 
				"Build apartments to get bitizens to move into the Death Star."))
		return
	_tower._open_hire(_logic, _row, self)





func _draw_delivering(box: Control, i: int, bw: float, bh: float, alpha: float) -> void :
	_product_icon(box, i, bh, alpha)
	var bar_top: float = _bar(box, bh, BAR_AT, _logic.prod_percent(i), BAR_BACK_WAIT, 
		BAR_FILL_WAIT, alpha)

	var clock: String = _tower.loc("kSStocking:s", "ORDERING %s")\
	%FloorLogic.seconds_text(int(_logic.left(i)))
	_hanging(box, bh, clock, Vector2(bw * 0.5, bar_top), WAIT_INK, alpha)

	var cost: int = _logic.hurry_cost(i)
	var ready: bool = _logic.slots[i]["state"] == _logic.State.READY
	var btn: = _row_button(box, bw, bh, "ff_yellow_stock_bttn", 
		ready or _tower.bux >= cost, alpha)


	btn.set_meta("hurry_action", true)
	var label: String = _tower.loc("kSDToStockNow", "%d TO STOCK NOW") % cost
	box.get_parent().set_meta("action", label)
	_button_price(btn, label)
	btn.pressed.connect(_gate( func() -> void : _hurry(i, cost, ready)))



func _draw_selling(box: Control, i: int, bw: float, bh: float, units: int, alpha: float) -> void :
	var icon_right: float = _product_icon(box, i, bh, alpha)
	var cap: int = maxi(1, _logic.capacity(i))
	var at: = Vector2(icon_right, BAR_AT.y)
	var bar_top: float = _bar(box, bh, at, float(units) / float(cap), BAR_BACK_SELL, 
		BAR_FILL_SELL, alpha)



	var suffix: String = "x2" if _logic.dreamer_slot(i) else ""
	var text: String = _tower.loc("kIN STOCK: S", "SELLING: %1$s %2$s")\
	.replace("%1$s", FloorLogic._commas(units)).replace("%2$s", suffix)
	_hanging(box, bh, text, Vector2(at.x + SELL_LABEL_DX, bar_top), SELL_INK, alpha)

	var qs: int = _logic.quick_sell_cost(i)
	var btn: = _row_button(box, bw, bh, "ff_green_stock_bttn", _tower.bux >= qs, alpha)
	var label: String = _tower.loc("kDProdSellOrGift", "%d TO SELL NOW") % qs
	box.get_parent().set_meta("action", label)
	_button_price(btn, label)
	btn.pressed.connect(_gate( func() -> void : _quick_sell(i, qs)))



func _draw_restock(box: Control, i: int, bw: float, bh: float, alpha: float) -> void :
	var clock: Sprite2D = _sprite(box, "clock", Vector2.ZERO, alpha)
	if clock != null:
		var cs: Vector2 = clock.texture.get_size()
		clock.position = (Vector2(CLOCK_AT.x, bh - CLOCK_AT.y) - cs * 0.5) * _u
	_boxed(box, TIME_BOX, bh, _tower.loc("kTimeFormat_Minutes", "%1$dm")
		.replace("%1$d", str(int(_logic.effective_minutes(i)))), Color.WHITE, false, alpha)


	var suffix: String = "x2" if _logic.dreamer_slot(i) else ""



	_boxed(box, UNITS_BOX, bh, _tower.loc("kSUnits:ds", "UNITS: %1$d %2$s")
		.replace("%1$d", str(_logic.base_capacity(i))).replace("%2$s", suffix), 
		UNITS_INK, true, alpha)

	var btn: = _row_button(box, bw, bh, "ff_red_stock_bttn", alpha >= 1.0, alpha)
	var cap: String = _tower.loc("kPlaceOrder", "PLACE ORDER")
	box.get_parent().set_meta("action", cap)
	var t: Node2D = _tower._text(btn, cap, Vector2.ZERO, Color.WHITE, 0.0, FONT)
	var bs: Vector2 = btn.size / _u
	t.position = Vector2(bs.x * 0.5 - _ink_w(cap, FONT) * 0.5, 
		bs.y * 0.5 - float(FONT) * BUTTON_INK / _u * 0.5) * _u
	t.modulate = Color(1, 1, 1, float(btn.get_meta("paint", 1.0)))
	btn.pressed.connect(_gate( func() -> void : _place_order(i)))




func _product_icon(box: Control, i: int, bh: float, alpha: float) -> float:
	var span: float = PROD_SRC * PROD_SCALE
	if _art == null:



		_art = _tower.make_floor_art(str(_logic.floor_uid), true)
		if _art != null:
			_art.visible = false
			add_child(_art)
	if _art == null:
		return PROD_AT.x + span
	var icon: AtlasTexture = _art.stock_icon(i)
	var off: Vector2 = _art.stock_offset(i)
	if icon == null:
		return PROD_AT.x + span
	var sp: = Sprite2D.new()
	sp.texture = icon
	sp.centered = false
	sp.scale = Vector2(_u * PROD_SCALE, _u * PROD_SCALE)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.modulate = Color(1, 1, 1, alpha)


	sp.position = (Vector2(PROD_AT.x, bh - PROD_AT.y) - Vector2(span, span) * 0.5
		+ off * PROD_SCALE) * _u
	box.add_child(sp)
	return PROD_AT.x + span




func _bar(box: Control, bh: float, at: Vector2, frac: float, back: Color, fill: Color, 
		alpha: float) -> float:
	var plate: = ColorRect.new()
	plate.color = Color(back.r, back.g, back.b, back.a * alpha)
	plate.position = Vector2(at.x, bh - at.y - BAR_ART.y) * _u
	plate.size = BAR_ART * _u
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(plate)
	var bar: = ColorRect.new()
	bar.color = Color(fill.r, fill.g, fill.b, fill.a * alpha)
	bar.position = Vector2(BAR_INSET.x, BAR_ART.y - BAR_INSET.y - BAR_FILL.y) * _u
	bar.size = Vector2(BAR_FILL.x * clampf(frac, 0.0, 1.0), BAR_FILL.y) * _u
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.add_child(bar)
	return at.y




func _hanging(box: Control, bh: float, text: String, at: Vector2, ink: Color, 
		alpha: float) -> void :
	var t: Node2D = _tower._text(box, text, 
		Vector2(at.x - _ink_w(text, FONT) * 0.5, bh - at.y) * _u, ink, 0.0, FONT)
	t.modulate = Color(1, 1, 1, alpha)









func _row_button(box: Control, bw: float, bh: float, art: String, on: bool, 
		alpha: float) -> Button:
	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	var tex: Texture2D = load("res://assets/ui/stocking/%s.png" % art)
	var size: Vector2 = tex.get_size() if tex != null else Vector2(328, 66)
	btn.position = Vector2((bw - size.x) * 0.5, bh - BUTTON_Y - size.y) * _u
	btn.size = size * _u
	btn.disabled = not on
	var paint: float = alpha if on else minf(alpha, 0.45)
	btn.set_meta("paint", paint)


	btn.set_meta("row_action", true)









	if on and _tut_wants_arrow() and _tower.tutorial != null:
		_tower.tutorial.adopt_arrow(TutorialArrow.beside_button(btn, _u))
	box.add_child(btn)
	_sprite(btn, "stocking/%s" % art, Vector2.ZERO, paint)






	Press.hit_area(box, btn, Vector2(bw, bh) * _u)
	return btn



func _button_price(btn: Button, text: String) -> void :
	var bs: Vector2 = btn.size / _u
	_icon_and_label(btn, "stocking/smallbux", Vector2(44, 30), text, Color.WHITE, 
		BUTTON_GAP, bs.x - BUTTON_MARGIN, bs * 0.5, float(btn.get_meta("paint", 1.0)))













func _refuses_taps() -> bool:
	var t = _tower.tutorial
	return t != null and t.active() and t.flag("isStockingLocked", 0) != 0





func _gate(fn: Callable) -> Callable:
	return func() -> void :
		if _refuses_taps():
			return
		fn.call()


func _place_order(i: int) -> void :

	_tower._tut_event("ORDER_PLACED")











	if _logic.place_order(i):
		if not _tut_holds_screen():
			close()
			return
	refresh()



func _tut_holds_screen() -> bool:
	var t = _tower.tutorial
	if t == null or not t.active():
		return false
	return t.flag("showStockingArrow", 0) != 0 or t.flag("isStockingLocked", 0) != 0




func _hurry(i: int, cost: int, ready: bool) -> void :
	if ready:
		_logic.collect(i)
		_tower._dirty = true
		refresh()
		_add_info()
		return
	if _tower.bux < cost:
		return


	var what: String = str(_logic.products[i]["name"]) if i < _logic.products.size() else ""
	_ask("kHurryStocking?", "Hurry Ordering?", 
		_tower.loc("kHurryProduction?", 
			"Hurry production of %1$s at a cost of %2$d Imperial Bux?")
			.replace("%1$s", what).replace("%2$d", str(cost)), 
		func() -> void : _do_hurry(i, cost))


func _quick_sell(i: int, qs: int) -> void :
	if _tower.bux < qs:
		return



	var worth: int = int(_logic.slots[i]["units"]) * _logic.unit_price(i)
	_ask("kQuickSell?", "Quick Sell?", 
		_tower.loc("kConfirmSell", 
			"Sell remaining stock to generate %1$s Credits at a cost of %2$d Imperial Bux?")
			.replace("%1$s", FloorLogic._commas(worth)).replace("%2$d", str(qs)), 
		func() -> void : _do_quick_sell(i, qs))


func close() -> void :
	closed.emit()
	queue_free()


func _process(_delta: float) -> void :
	refresh()
	_add_info()




func _make_panel(at: Vector2) -> Control:
	return make_panel(at, _u)












static func make_scroller(parent: Control, at: Vector2, size: Vector2, gap: int) -> VBoxContainer:
	var sc: ScrollList = preload("res://scroll_list.gd").new()
	sc.position = at
	sc.size = size
	var col: = VBoxContainer.new()
	col.add_theme_constant_override("separation", gap)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(col)
	parent.add_child(sc)
	return col






static func make_panel(at: Vector2, u: float) -> Control:
	var wrap: = Control.new()
	wrap.position = at
	wrap.size = PANEL * u
	wrap.mouse_filter = Control.MOUSE_FILTER_STOP

	var halo: = NinePatchRect.new()
	halo.texture = ConfirmDialog._halo_texture(RADIUS)
	var m: int = ConfirmDialog.HALO_SOFT + RADIUS
	halo.patch_margin_left = m
	halo.patch_margin_right = m
	halo.patch_margin_top = m
	halo.patch_margin_bottom = m
	halo.modulate = EDGE
	halo.position = (BOX.position - Vector2(ConfirmDialog.HALO_PAD, ConfirmDialog.HALO_PAD)) * u
	halo.size = BOX.size + (PANEL - CANVAS)\
	+ Vector2(ConfirmDialog.HALO_PAD, ConfirmDialog.HALO_PAD) * 2.0
	halo.scale = Vector2(u, u)
	halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrap.add_child(halo)

	var np: = NinePatchRect.new()
	np.texture = load("res://assets/ui/dialog/ff_dialog.png")
	np.patch_margin_left = int(MARGINS.x)
	np.patch_margin_right = int(MARGINS.x)
	np.patch_margin_top = int(MARGINS.y)
	np.patch_margin_bottom = int(MARGINS.x)
	np.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	np.size = PANEL
	np.scale = Vector2(u, u)
	np.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrap.add_child(np)
	return wrap





func _tut_wants_arrow() -> bool:
	var t = _tower.tutorial
	if t == null or not t.active() or t.flag("showStockingArrow", 0) == 0:
		return false
	return not t.has_arrow()









func show_hurry_arrow() -> void :
	var btn: Control = _find_hurry(self)
	if btn == null or _tower.tutorial == null:
		return
	_tower.tutorial.adopt_arrow(TutorialArrow.on_hurry(btn, _u))


func _find_hurry(n: Node) -> Control:
	if n.has_meta("hurry_action"):
		return n as Control
	for c in n.get_children():
		var hit: Control = _find_hurry(c)
		if hit != null:
			return hit
	return null
