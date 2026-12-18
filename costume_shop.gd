extends CanvasLayer
class_name CostumeShop


































signal closed


const ROW: = Vector2(604, 150)
const ROW_X: = 18.0


const ICON_AT: = Vector2(70.0, 70.0)

const BIT_AT: = Vector2(76.0, 30.0)














const BIT_SCALE: = 4.0


const NAME_BOX: = Rect2(140, 20, 280, 107)

const BUY_RIGHT: = 25.0
const BUY_ART: = Vector2(160.0, 84.0)

const COUNT_CX: = 100.0

const NAME_FONT: = 38


const SMALL_FONT: = 38
const TITLE_BAR_DROP: = 1.3




const INK_SINK: = 3.3
const BUTTON_INK: = 0.72

const BUY_GAP: = 6.0




const ROW_SLIDE: = 0.28

var _tower: Node
var _who: BitizenInfo
var _u: = 1.0
var _root: Control
var _bar_h: = 0.0
var _list: Node
var _leaving: = false










var split_side: = 0

func open(tower: Node, who: BitizenInfo) -> void :
	_tower = tower
	_who = who
	_u = tower.ui_u()
	layer = 28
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
	_bar_h = _tower._title_bar(bg_root, _tower.loc("kCOSTUME SHOP", "Costume Shop"), split_side)
	_fill()
	Press.wire_all(self)


func rows() -> Array:
	return Costumes.wearable_for(_who.race)


func _fill() -> void :
	var vp: Vector2 = _tower.ui_vp()
	var top: float = _bar_h * TITLE_BAR_DROP * _u
	var col: = StockingView.make_scroller(_root, Vector2(0, top), 
		Vector2(vp.x, vp.y - top - _tower.HUD_BAR_H * _u), 0)
	_list = col



	var vp2: Vector2 = _tower.ui_vp()
	_slide_in(_row(col, {}, true), 0, vp2)
	var slot: = 1
	for r_any in rows():
		_slide_in(_row(col, r_any as Dictionary, false), slot, vp2)
		slot += 1



func _up(y: float) -> float:
	return ROW.y - y










func _boxed(host: Node, box: Rect2, text: String, ink: Color, font: int, centre: = false) -> void :
	var span: float = box.size.x * _u * _tower.TEXT_SCALE / _tower.SCALE
	var px: int = _tower.fit_font(text, font, span)
	var ink_h: float = float(px) * BUTTON_INK / _u
	var y: float = _up(box.position.y + box.size.y) + (box.size.y - ink_h) * 0.5 + INK_SINK
	_tower._text(host, text, Vector2(box.position.x, y) * _u, ink, 
		span if centre else 0.0, px)


func _row(col: Node, costume: Dictionary, is_remove: bool) -> Control:
	var holder: = Control.new()
	holder.custom_minimum_size = Vector2(_tower.ui_width(), ROW.y * _u)
	holder.mouse_filter = Control.MOUSE_FILTER_PASS
	col.add_child(holder)

	var key: = "" if is_remove else str(costume.get("key", ""))
	holder.set_meta("costume_row", key)

	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.position = Vector2(ROW_X, 0) * _u
	btn.size = ROW * _u

	btn.mouse_filter = Control.MOUSE_FILTER_PASS
	btn.pressed.connect( func() -> void :
		if not _scrolled():

			Sound.play("specialCostume")
			_tap(key, is_remove))
	holder.add_child(btn)

	_piece(btn, "container_list", Vector2.ZERO)

	if is_remove:
		var icon: Texture2D = load("res://assets/ui/costume_shop/remove_icon.png")
		if icon != null:
			var sp: = Sprite2D.new()
			sp.texture = icon
			sp.scale = Vector2(_u, _u)
			sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

			sp.position = Vector2(ICON_AT.x, _up(ICON_AT.y)) * _u
			btn.add_child(sp)
		_boxed(btn, NAME_BOX, _tower.loc("kRemoveCostume", "Remove Costume"), Color.WHITE, 
			NAME_FONT)
		return holder



	var art: Node2D = _tower.make_worker({
		"race": _who.race, "seed": _who.seed_value, "female": _who.female, "costume": key, 
	})
	if art != null:
		art.scale = Vector2(BIT_SCALE * _u, BIT_SCALE * _u)
		art.position = Vector2(BIT_AT.x - 12.0 * BIT_SCALE, 
			_up(BIT_AT.y) - 24.0 * BIT_SCALE) * _u
		btn.add_child(art)

	_boxed(btn, NAME_BOX, Costumes.name_of(key), Color.WHITE, NAME_FONT)

	var held: int = Costumes.count_of(_tower._save.costumes, key)
	if held > 0:







		var t: Node2D = _tower._text(btn, "x %d" % held, Vector2.ZERO, Color.WHITE, 0.0, 
			SMALL_FONT)
		t.position = Vector2((ROW.x - COUNT_CX) * _u
			- _tower._text_width("x %d" % held, SMALL_FONT) * _tower.SCALE * 0.5, 
			(_up(ROW.y * 0.5) - float(SMALL_FONT) * BUTTON_INK * 0.5) * _u)
		return holder

	_buy_button(btn, key)
	return holder




func _buy_button(parent: Control, key: String) -> void :
	var tex: Texture2D = load("res://assets/ui/costume_shop/buy_bttn.png")
	if tex == null:
		return
	var cost: int = Costumes.cost_of(key)
	var b: = Button.new()
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	b.size = BUY_ART * _u
	b.position = Vector2(ROW.x - BUY_RIGHT - BUY_ART.x, (ROW.y - BUY_ART.y) * 0.5) * _u
	b.mouse_filter = Control.MOUSE_FILTER_PASS








	parent.add_child(b)

	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(_u, _u)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	b.add_child(sp)

	var icon: Texture2D = load("res://assets/ui/bux.png")
	var icon_w: float = icon.get_size().x if icon != null else 0.0
	var num: = str(cost)
	var num_w: float = _tower._text_width(num, SMALL_FONT) * _tower.SCALE
	var span: float = num_w + BUY_GAP * _u + icon_w * _u
	var x0: float = (BUY_ART.x * _u - span) * 0.5
	var mid: float = BUY_ART.y * 0.5 * _u

	var t: Node2D = _tower._text(b, num, Vector2.ZERO, Color.WHITE, 0.0, SMALL_FONT)
	t.position = Vector2(x0, mid - float(SMALL_FONT) * BUTTON_INK * 0.5)
	if icon != null:
		var isp: = Sprite2D.new()
		isp.texture = icon
		isp.centered = false
		isp.scale = Vector2(_u, _u)
		isp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		isp.position = Vector2(x0 + num_w + BUY_GAP * _u, mid - icon.get_size().y * 0.5 * _u)
		b.add_child(isp)


func _piece(parent: Control, name: String, at: Vector2) -> void :
	var tex: Texture2D = load("res://assets/ui/costume_shop/%s.png" % name)
	if tex == null:
		return
	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(_u, _u)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.position = at * _u
	parent.add_child(sp)


func _scrolled() -> bool:
	if _list == null or not is_instance_valid(_list):
		return false
	var sc: = _list.get_parent()
	return sc is ScrollList and (sc as ScrollList).swallowed_drag()






func _tap(key: String, is_remove: bool) -> void :
	if is_remove:
		Costumes.dress(_tower._save.costumes, _who, "")
		_after_dress()
		return
	if Costumes.count_of(_tower._save.costumes, key) > 0:
		if Costumes.dress(_tower._save.costumes, _who, key):
			_after_dress()
		return
	_ask_buy(key)


func _after_dress() -> void :

	Sound.play("redressBitizen")
	_tower._dirty = true
	_tower.redraw_bitizen(_who)
	close_view()




func _ask_buy(key: String) -> void :
	var cost: int = Costumes.cost_of(key)
	var body: String = _tower.loc("kUnlockCostume?", 
		"Unlock the %1$s costume for your bitizens to use, for %2$d Imperial Bux?")
	body = body.replace("%1$s", Costumes.name_of(key)).replace("%2$d", str(cost))
	_tower.ask("kUnlockCostumeTitle", "Unlock Costume?", body, 
		func() -> void : _buy(key, cost))




func _buy(key: String, cost: int) -> void :
	if _tower.bux < cost:
		return
	var first: bool = not Costumes.is_unlocked(_tower._save.costumes, key)
	_tower.bux -= cost
	Costumes.add(_tower._save.costumes, key, 1)
	Costumes.dress(_tower._save.costumes, _who, key)
	_tower._dirty = true
	_tower.redraw_bitizen(_who)
	if first:



		_tower.announce_costume("kCongrats", "Congrats")
	close_view()




func _slide_in(row: Control, slot: int, vp: Vector2) -> void :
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
	inner.set_meta("came_from", from)
	inner.position.x = from
	var t: Tween = inner.create_tween()
	t.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	t.tween_property(inner, "position:x", 0.0, ROW_SLIDE)



func _slide_out() -> float:
	var last: = 0.0
	var walk: Array = [self]
	while not walk.is_empty():
		var n: Node = walk.pop_back()
		for c in n.get_children():
			walk.append(c)
		if n is Control and n.has_meta("came_from"):
			var t: Tween = (n as Control).create_tween()
			t.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
			t.tween_property(n, "position:x", float(n.get_meta("came_from")), ROW_SLIDE)
			last = ROW_SLIDE
	return last




func close_view() -> void :
	if _leaving:
		return
	_leaving = true
	closed.emit()
	var wait: = _slide_out()
	if wait <= 0.0:
		queue_free()
		return
	var t: Tween = create_tween()
	t.tween_interval(wait)
	t.tween_callback(queue_free)
