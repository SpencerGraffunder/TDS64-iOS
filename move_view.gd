extends CanvasLayer
class_name MoveView
















signal closed

const PANEL: = Vector2(560, 560)
const TITLE_Y: = 34.0
const TITLE_FONT: = 40
const TITLE_DARK: = Color8(36, 43, 74)

const NAME_Y: = 120.0
const NAME_FONT: = 34
const DEST_Y: = 220.0
const DEST_FONT: = 30
const SWAP_Y: = 268.0
const ARROW: = Vector2(96, 64)
const ARROW_Y: = 330.0
const BUTTON_Y: = 430.0
const BUTTON: = Vector2(240, 56)
const BUTTON_FONT: = 30

var _tower: Node
var _u: = 1.0
var _panel: Control
var _from: = -1
var _to: = -1
var _key: = ""


var _free: = false










var split_side: = 0

func open(tower: Node, from_i: int, free: = false) -> void :
	_tower = tower
	_from = from_i
	_to = from_i
	_free = free
	_u = tower.ui_u()
	layer = 22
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
	refresh()


func _w() -> float:
	return PANEL.x * _u * _tower.TEXT_SCALE / _tower.SCALE


func _state_key() -> String:
	return "%d|%d|%d|%s" % [_from, _to, _tower.bux, _free]


func refresh() -> void :
	_key = _state_key()
	for c in _panel.get_children():
		if c.has_meta("page"):
			c.queue_free()
	_line("MOVE LEVEL", TITLE_Y, TITLE_DARK, TITLE_FONT)



	_line(str(_tower.unit_name_at(_from)).to_upper(), NAME_Y, Color8(255, 214, 64), NAME_FONT)



	_line("TO LEVEL %d" % _tower.level_of_unit(_to), DEST_Y, Color.WHITE, DEST_FONT)
	if _to != _from:
		_line("SWAPS WITH %s" % str(_tower.unit_name_at(_to)).to_upper(), SWAP_Y, 
			Color8(140, 160, 190), DEST_FONT)
	else:
		_line("WHERE IT IS NOW", SWAP_Y, Color8(140, 160, 190), DEST_FONT)


	_arrow("UP", -1, _tower.can_move_unit(_to - 1))
	_arrow("DOWN", 1, _tower.can_move_unit(_to + 1))

	var cost: int = 0 if _free else int(_tower._const("moveFloorCostBux", 1.0))
	var label: String = "MOVE  FREE" if _free else "MOVE  %d BUX" % cost
	_button(label, 0, _to != _from and _tower.bux >= cost, _apply)


	if not _free:
		_button("CANCEL", 1, true, func() -> void : close())

	Press.wire_all(self)


func _line(text: String, y: float, col: Color, size: int) -> void :
	var n: Node = _tower._text(_panel, text, Vector2(0, y) * _u, col, _w(), size)
	if n != null:
		n.set_meta("page", true)


func _arrow(label: String, delta: int, on: bool) -> void :
	var gap: float = (PANEL.x - ARROW.x * 2.0) / 3.0
	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.position = Vector2(gap + (0 if delta < 0 else 1) * (ARROW.x + gap), ARROW_Y) * _u
	btn.size = ARROW * _u
	btn.disabled = not on
	btn.set_meta("page", true)
	btn.pressed.connect( func() -> void :
		_to = clampi(_to + delta, 0, _tower.movable_count() - 1)
		refresh())
	_panel.add_child(btn)

	var tex: Texture2D = load("res://assets/ui/stocking/ff_green_stock_bttn.png")
	if tex != null:
		var sp: = Sprite2D.new()
		sp.texture = tex
		sp.centered = false
		sp.scale = Vector2(ARROW.x * _u / tex.get_size().x, ARROW.y * _u / tex.get_size().y)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sp.modulate = Color.WHITE if on else Color(1, 1, 1, 0.45)
		btn.add_child(sp)
	_tower._text(btn, label, Vector2(0, 18) * _u, Color.WHITE, 
		ARROW.x * _u * _tower.TEXT_SCALE / _tower.SCALE, BUTTON_FONT)


func _button(label: String, slot: int, on: bool, act: Callable) -> void :
	var gap: float = (PANEL.x - BUTTON.x * 2.0) / 3.0
	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.position = Vector2(gap + slot * (BUTTON.x + gap), BUTTON_Y) * _u
	btn.size = BUTTON * _u
	btn.disabled = not on
	btn.set_meta("page", true)
	btn.pressed.connect(act)
	_panel.add_child(btn)

	var tex: Texture2D = load("res://assets/ui/stocking/ff_green_stock_bttn.png")
	if tex != null:
		var sp: = Sprite2D.new()
		sp.texture = tex
		sp.centered = false
		sp.scale = Vector2(BUTTON.x * _u / tex.get_size().x, BUTTON.y * _u / tex.get_size().y)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sp.modulate = Color.WHITE if on else Color(1, 1, 1, 0.45)
		btn.add_child(sp)
	_tower._text(btn, label, Vector2(0, 14) * _u, Color.WHITE, 
		BUTTON.x * _u * _tower.TEXT_SCALE / _tower.SCALE, BUTTON_FONT)



func _apply() -> void :

	_tower.move_unit(_from, _to, _free)


func _process(_delta: float) -> void :
	if _state_key() != _key:
		refresh()


func close() -> void :
	closed.emit()
	queue_free()
