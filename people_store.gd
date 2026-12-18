extends CanvasLayer
class_name PeopleStore













































const ROW: = Vector2(604, 150)

const ROW_X: = 18.0

const BIT_AT: = Vector2(70, 25)
const QMARK_AT: = Vector2(70, 70)


const TEXT_BOX: = Rect2(140, 20, 280, 105)

const BUY_INSET: = 20.0
const BUY_ART: = Vector2(160.0, 84.0)







const NAME_FONT: = 60


const NAME_LINE: = 36.4




const PRICE_FONT: = 39




const PRICE_ICON_SCALE: = 1.05
const PRICE_ICON_X: = 0.4
const PRICE_TEXT_X: = -0.14


const NAME_INK: = 0.72










const BIT_SCALE: = 4.0


var _mode: = 1
var _tower: Node
var _u: = 1.0
var _root: Control
var _page: Control






func open(tower: Node, mode: = 1) -> void :
	_mode = mode
	_tower = tower
	_u = tower.ui_u()
	layer = 21
	tower.add_child(self)





	var vp: Vector2 = tower.ui_vp()
	var bg_root: = Control.new()
	tower.fit_screen_bg(bg_root)
	add_child(bg_root)
	_root = Control.new()
	_root.size = vp
	_root.position = tower.ui_origin()
	add_child(_root)

	GlowBackground.make(bg_root, tower)

	var bar: float = _tower._title_bar(bg_root, _tower.loc("kStore", "Store"))
	_tower._show_close_button(true)
	_fill(bar)



















func rows() -> Array:
	var levels: int = _tower._floors.size()
	var out: Array = []






	for r_any in Uniques.purchasable_rows(_tower._save.unlocked, _tower._save.costumes, 
			_tower._save.races):








		if not Uniques.can_own(r_any as Dictionary):
			continue
		if Uniques.is_limited(r_any as Dictionary):
			continue


		if int((r_any as Dictionary).get("seed", 0)) in Uniques.SHOP_NEVER:
			continue


























		if not Uniques.has_shown_name(r_any as Dictionary, _tower):
			continue
		out.append(r_any)
	var keyed: Array = []
	for i in out.size():
		keyed.append([Uniques.unlock_cost(out[i] as Dictionary, levels), i])
	keyed.sort_custom( func(a: Array, b: Array) -> bool:
		return a[0] < b[0] if a[0] != b[0] else a[1] < b[1])
	var sorted: Array = []
	for k in keyed:
		sorted.append(out[int((k as Array)[1])])
	return sorted


func _fill(bar_art: = 0.0) -> void :
	var vp: Vector2 = _tower.ui_vp()
	for c in _root.get_children():
		if c.has_meta("ps_page"):
			c.queue_free()
	var top: float = (bar_art if bar_art > 0.0 else _tower.title_bar_art()) * _u
	_page = Control.new()
	_page.set_meta("ps_page", true)
	_page.position = Vector2(0, top)
	_page.size = Vector2(vp.x, vp.y - top)
	_page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_page)
	_page.set_meta("bar_art", bar_art)

	var col: = StockingView.make_scroller(_page, Vector2.ZERO, _page.size, 0)
	for r_any in (vip_rows() if _mode == 0 else rows()):
		_row(col, r_any as Dictionary)
	var pad: = Control.new()
	pad.custom_minimum_size = Vector2(vp.x, ROW.y * _u * 0.5)
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(pad)






















func vip_rows() -> Array:
	return [{
		"vip": true, 
		"kind": 0, 
		"name": _tower.loc("kRandomVIP", "Random VIP"), 
		"cost": _tower.hire_vip_cost(), 
	}]



func _up(y: float) -> float:
	return ROW.y - y


func _row(col: Control, r: Dictionary) -> void :
	var is_vip: bool = bool(r.get("vip", false))
	var levels: int = _tower._floors.size()

	var cost: int = int(r.get("cost", 0)) if is_vip else Uniques.unlock_cost(r, levels)




	var in_coins: = false

	var holder: = Control.new()
	holder.custom_minimum_size = Vector2(_tower.ui_width(), ROW.y * _u)
	holder.mouse_filter = Control.MOUSE_FILTER_PASS
	holder.set_meta("ps_row", str(r.get("key", r.get("name", ""))))
	holder.set_meta("ps_cost", cost)
	holder.set_meta("ps_coins", in_coins)
	col.add_child(holder)

	var box: = Control.new()
	box.position = Vector2(ROW_X, 0) * _u
	box.size = ROW * _u
	box.mouse_filter = Control.MOUSE_FILTER_PASS
	holder.add_child(box)

	var plate: Texture2D = load("res://assets/ui/costume_shop/container_list.png")
	if plate != null:
		var sp: = Sprite2D.new()
		sp.texture = plate
		sp.centered = false
		sp.scale = Vector2(_u, _u)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		box.add_child(sp)







	if is_vip:
		var q: Texture2D = load("res://assets/ui/album/album_qmark.png")
		if q != null:
			var qs: = Sprite2D.new()
			qs.texture = q
			qs.centered = false
			qs.scale = Vector2(_u, _u)
			qs.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			qs.position = (Vector2(QMARK_AT.x, _up(QMARK_AT.y))
				- q.get_size() * 0.5) * _u
			box.add_child(qs)
	var art: Node2D = null if is_vip else _tower.make_collectable(r, int(r.get("seed", 0)))
	if art != null:
		art.scale = Vector2(BIT_SCALE * _u, BIT_SCALE * _u)





		art.position = Vector2(BIT_AT.x - 12.0 * BIT_SCALE, 
			_up(BIT_AT.y) - 24.0 * BIT_SCALE) * _u
		box.add_child(art)








	var span: float = TEXT_BOX.size.x * _u * _tower.TEXT_SCALE / _tower.SCALE




	var name_s: = str(r.get("name", ""))








	var lines: PackedStringArray = _tower.wrap_lines(name_s, NAME_FONT, span)









	var block: float = NAME_LINE * float(lines.size() - 1) + NAME_FONT * NAME_INK / _u
	var top: float = _up(TEXT_BOX.position.y + TEXT_BOX.size.y * 0.5) - block * 0.5
	for i in lines.size():
		_tower._text(box, lines[i], 
			Vector2(TEXT_BOX.position.x * _u, (top + NAME_LINE * float(i)) * _u), 
			Color.WHITE, span, NAME_FONT)














	_buy_plate(box, r, cost, in_coins)


func _buy_plate(box: Control, r: Dictionary, cost: int, in_coins: bool) -> void :
	var tex: Texture2D = load("res://assets/ui/costume_shop/buy_bttn.png")
	if tex == null:
		return
	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_filter = Control.MOUSE_FILTER_PASS
	btn.position = Vector2(ROW.x - BUY_INSET - BUY_ART.x, (ROW.y - BUY_ART.y) * 0.5) * _u
	btn.size = BUY_ART * _u
	btn.set_meta("ps_buy", true)
	btn.pressed.connect( func() -> void :
		var sc: Node = box.get_parent().get_parent().get_parent()
		if sc is ScrollList and (sc as ScrollList).swallowed_drag():
			return
		_ask(r, cost, in_coins))
	box.add_child(btn)
	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(_u, _u)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.add_child(sp)
	Press.wire(btn, sp)


	var icon: Texture2D = load("res://assets/ui/coin.png" if in_coins
		else "res://assets/ui/bux.png")
	_tower._text(btn, str(cost), 
		Vector2(BUY_ART.x * PRICE_TEXT_X * _u, 
			(BUY_ART.y * _u - float(PRICE_FONT) * NAME_INK) * 0.5), 
		Color.WHITE, BUY_ART.x * _u * _tower.TEXT_SCALE / _tower.SCALE, PRICE_FONT)
	if icon != null:
		var ic: = Sprite2D.new()
		ic.texture = icon
		ic.centered = false
		ic.scale = Vector2(_u, _u) * PRICE_ICON_SCALE
		ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ic.position = Vector2(BUY_ART.x * PRICE_ICON_X * _u, 
			(BUY_ART.y * _u - icon.get_size().y * _u * PRICE_ICON_SCALE) * 0.5)
		btn.add_child(ic)




func _ask(r: Dictionary, cost: int, in_coins: bool) -> void :
	var body: String = _tower.loc("kUnlockForCredits", "UNLOCK FOR %d CREDITS") % cost\
	if in_coins else _tower.loc("kUnlockFor", "Unlock for %d Bux?") % cost







	if bool(r.get("vip", false)):
		_tower.ask("kUnlockTitle", "Unlock?", body, func() -> void :
			var kind: = int(r.get("kind", 0))
			if _tower.buy_vip(kind, cost, false):
				_tower.store_vip_bought(kind))
		return
	_tower.ask("kUnlockTitle", "Unlock?", body, func() -> void :
		if _tower.buy_unique(r, cost):
			_tower.store_character_arrives(int(r.get("seed", 0)))
			close())


func close() -> void :
	queue_free()
	_tower._child_closed()
