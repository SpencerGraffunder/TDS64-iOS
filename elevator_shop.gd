extends CanvasLayer
class_name ElevatorShop




































































signal closed



const ROW: = Vector2(592, 332)










const PLATE_SCALE: = 640.0 / 592.0 * 0.8
const TOP: = 106.0


const ROW_GAP: = 0.0

const CAR_AT: = Vector2(28, 166)
const CAR_SCALE: = 3.0

const NAME_BOX: = Rect2(140, 280, 420, 40)
const SPEED_BOX: = Rect2(140, 220, 420, 40)
const TIP_BOX: = Rect2(140, 175, 420, 40)



const LINE_COLOUR: = Color8(185, 235, 254)




const LINE_FONT: = 50
const NAME_FONT: = 50

const BUTTON: = Vector2(392, 92)
const BUTTON_AT: = Vector2(350, 40)
const BUTTON_LABEL: = Rect2(12, 18, 300, 60)
const BUTTON_FONT: = 42

const BUTTON_INK: = 0.72










const LINE_INK_DROP: = 4.0
const LOCK_AT: = Vector2(350, 60)








const NAMES: = {
	1: "NB200 Commercial Lift", 
	2: "Insta-Lift 2000 SE", 
	3: "Ultra-Lift 3000 Extreme", 
	4: "Infini-lift Lightspeed", 
}

var _tower: Node
var _u: = 1.0
var _root: Control
var _col: VBoxContainer


func open(tower: Node) -> void :
	_tower = tower
	_u = tower.ui_u()
	layer = 20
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



	_tower._title_bar(bg_root, _tower.loc("kStore", "Store"))
	_fill()


func refresh() -> void :
	if _col != null and is_instance_valid(_col):
		_col.get_parent().queue_free()
	_fill()


func _fill() -> void :
	var vp: Vector2 = _tower.ui_vp()
	_col = StockingView.make_scroller(_root, Vector2(0, TOP * _u), 
		Vector2(vp.x, vp.y - (TOP + _tower.HUD_BAR_H + 20.0) * _u), int(ROW_GAP * _u))

	var tiers: Array = _tower.elevator_tiers()
	for tier in range(1, tiers.size()):
		_row(tier, tiers[tier])

	Press.wire_all(self)



func _up(y: float) -> float:
	return ROW.y - y


func _row(tier: int, data: Dictionary) -> void :
	var cost: = int(data.get("buxCost", 0))
	var speed: = float(data.get("elevSpeed", 4.0))


	var next: bool = tier == _tower.elevator_tier + 1



	var k: float = _u * PLATE_SCALE
	var holder: = Control.new()
	holder.custom_minimum_size = ROW * k






	holder.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	holder.mouse_filter = Control.MOUSE_FILTER_PASS
	_col.add_child(holder)

	var plate: Texture2D = load("res://assets/ui/elevator_shop/ele_store_container.png")
	if plate != null:
		var psp: = Sprite2D.new()
		psp.texture = plate
		psp.centered = false
		psp.scale = Vector2(k, k)
		psp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		holder.add_child(psp)

	var car: Texture2D = load("res://assets/ui/elevator_shop/elevator_%d.png" % tier)
	if car != null:
		var sp: = Sprite2D.new()
		sp.texture = car
		sp.centered = false
		sp.scale = Vector2(CAR_SCALE * k, CAR_SCALE * k)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

		sp.position = Vector2(CAR_AT.x, 
			_up(CAR_AT.y) - car.get_size().y * CAR_SCALE * 0.5) * k
		holder.add_child(sp)



	_line(holder, k, NAME_BOX, 
		_tower.loc("kElevator%d" % tier, str(NAMES.get(tier, "Lift %d" % tier))), 
		Color.WHITE, NAME_FONT)
	_line(holder, k, SPEED_BOX, _tower.loc("kSPEED D PPM", "SPEED: %d PPM") % int(round(speed)), 
		LINE_COLOUR, LINE_FONT)





	_line(holder, k, TIP_BOX, 
		_tower.loc("kEleTip", "%i x Tip Amount").replace("%i", str(tier + 1)), 
		LINE_COLOUR, LINE_FONT)

	if next:
		_buy_button(holder, k, tier, cost)
	else:
		_lock(holder, k)








func _line(holder: Control, k: float, box: Rect2, text: String, col: Color, font: int) -> void :
	var top: float = _up(box.position.y + box.size.y) * k
	_tower._text(holder, text, 
		Vector2(box.position.x * k, 
			top + (box.size.y * k - font * BUTTON_INK) * 0.5 + LINE_INK_DROP * k), 
		col, box.size.x * k * _tower.TEXT_SCALE / _tower.SCALE, font)


func _buy_button(holder: Control, k: float, tier: int, cost: int) -> void :
	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_filter = Control.MOUSE_FILTER_PASS
	btn.position = Vector2(BUTTON_AT.x - BUTTON.x * 0.5, 
		_up(BUTTON_AT.y + BUTTON.y)) * k
	btn.size = BUTTON * k
	btn.pressed.connect( func() -> void :
		var sc: = _col.get_parent()
		if sc is ScrollList and (sc as ScrollList).swallowed_drag():
			return
		_buy(tier))
	holder.add_child(btn)

	var btex: Texture2D = load("res://assets/ui/elevator_shop/ele_store_upgrade_bttn.png")
	if btex != null:
		var bsp: = Sprite2D.new()
		bsp.texture = btex
		bsp.centered = false
		bsp.scale = Vector2(k, k)
		bsp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		btn.add_child(bsp)



	var label: String = _tower.loc("kUnlockFor", "Unlock for %d Bux?") % cost



	_tower._text(btn, label, 
		Vector2(BUTTON_LABEL.position.x * k, 
			BUTTON.y * 0.5 * k - float(BUTTON_FONT) * BUTTON_INK * 0.5), 
		Color.WHITE, BUTTON_LABEL.size.x * k * _tower.TEXT_SCALE / _tower.SCALE, BUTTON_FONT)
	var bux: Texture2D = load("res://assets/ui/bux.png")
	if bux != null:
		var bx: = Sprite2D.new()
		bx.texture = bux
		bx.centered = false
		bx.scale = Vector2(k, k)
		bx.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

		bx.position = Vector2(BUTTON_LABEL.position.x + BUTTON_LABEL.size.x, 
			BUTTON.y - BUTTON_LABEL.position.y - BUTTON_LABEL.size.y * 0.5
				- bux.get_size().y * 0.5) * k
		btn.add_child(bx)



func _lock(holder: Control, k: float) -> void :
	var tex: Texture2D = load("res://assets/ui/album/album_lock.png")
	if tex == null:
		return
	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(k, k)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.position = Vector2(LOCK_AT.x - tex.get_size().x * 0.5, 
		_up(LOCK_AT.y + tex.get_size().y)) * k
	holder.add_child(sp)


func _buy(tier: int) -> void :





	_tower.ask("kUpgradeThisElevatorForBux?Title", "Upgrade", 
		_tower.loc("kUpgradeThisElevatorForBux?", "Upgrade to this elevator for %d Imperial Bux?")
			%int((_tower.elevator_tiers()[tier] as Dictionary).get("buxCost", 0)), 
		func() -> void :
			if _tower.buy_elevator(tier):
				refresh())


func close() -> void :
	closed.emit()
	queue_free()
