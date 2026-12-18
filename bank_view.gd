extends CanvasLayer
class_name BankView









































signal closed



const ROW: = Vector2(592, 150)

const LIST_DROP: = 1.3

const COINS_AT_X: = 10.0
const MID_LIFT: = 10.0
const BUY_INSET: = 20.0


const TEXT_BOX: = Rect2(160.0, 30.0, 255.0, 110.0)




const TEXT_FONT: = 49




const TEXT_DROP: = 3.9
const BUY_FONT: = 30

const BUY_ICON_GAP: = 10.0

const BUTTON_INK: = 0.72

const PATH: = "res://data/Bank.json"

var _tower: Node
var _u: = 1.0
var _root: Control
var _top: = 0.0
var _col: VBoxContainer
var _key: = ""


static func rates() -> Array:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	return d if d is Array else []


func open(tower: Node) -> void :
	_tower = tower
	_u = tower.ui_u()
	layer = 26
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
	var bar_art: float = _tower._title_bar(bg_root, 
		_tower.loc("kGetCredits", "Get Credits"))
	_top = (bar_art * LIST_DROP) * _u
	_fill()


func _state_key() -> String:
	return "%d|%d" % [_tower.bux, _tower.coins]


func _fill() -> void :
	_key = _state_key()
	var vp: Vector2 = _tower.ui_vp()
	_col = StockingView.make_scroller(_root, Vector2(0, _top), 
		Vector2(vp.x, vp.y - _top - _tower.HUD_BAR_H * _u), 0)
	for r_any in rates():
		_row(r_any)

	Press.wire_all(_root)



func _row(r: Dictionary) -> void :
	var cost: = int(r.get("buxCost", 0))
	var coins: = int(r.get("coinsValue", 0))
	if cost <= 0 or coins <= 0:
		return
	var idx: int = _col.get_child_count()
	var size: Vector2 = ROW * _u
	var holder: = Control.new()
	holder.custom_minimum_size = size
	holder.mouse_filter = Control.MOUSE_FILTER_PASS
	holder.set_meta("rate", true)
	_col.add_child(holder)
	var x0: float = (_tower.ui_width() - size.x) * 0.5

	var plate: Texture2D = load("res://assets/ui/bank/exchange_container.png")
	if plate != null:
		var bg: = Sprite2D.new()
		bg.texture = plate
		bg.centered = false
		bg.scale = Vector2(_u, _u)
		bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		bg.position = Vector2(x0, 0)
		holder.add_child(bg)


	var mid: float = (ROW.y * 0.5 - MID_LIFT) * _u

	var pile: Texture2D = load("res://assets/ui/bank/exchange_coins_%d.png"
		%(idx + 1 if idx < 3 else 4))
	if pile != null:
		var sp: = Sprite2D.new()
		sp.texture = pile
		sp.centered = false
		sp.scale = Vector2(_u, _u)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sp.position = Vector2(x0 + COINS_AT_X * _u, mid - pile.get_size().y * _u * 0.5).round()
		holder.add_child(sp)

















	_tower._text(holder, _tower.loc("kS Creds", "%s Credits") % _tower._commas(coins), 
		Vector2(x0 + TEXT_BOX.position.x * _u, 
			mid + TEXT_DROP * _u - TEXT_FONT * BUTTON_INK * 0.5), 
		Color.WHITE, 0.0, TEXT_FONT)

	var btex: Texture2D = load("res://assets/ui/bank/exchange_buy_bttn.png")
	if btex == null:
		return
	var bsize: Vector2 = btex.get_size() * _u
	var bat: = Vector2(x0 + (ROW.x - BUY_INSET) * _u - bsize.x, mid - bsize.y * 0.5).round()
	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_filter = Control.MOUSE_FILTER_PASS
	btn.position = bat
	btn.size = bsize
	btn.disabled = _tower.bux < cost
	btn.set_meta("bank_buy", cost)
	btn.pressed.connect( func() -> void :
		var sc: = _col.get_parent()
		if sc is ScrollList and (sc as ScrollList).swallowed_drag():
			return


		_tower.ask("kExchange", "Exchange", 
			_tower.loc("kConvertDBuxIntoCoins?", 
				"Convert %1$d Imperial Bux into %2$s Credits?")
				.replace("%1$d", str(cost)).replace("%2$s", _tower._commas(coins)), 
			func() -> void :
				if _tower.exchange_bux(cost):
					_fill_again()))
	holder.add_child(btn)
	var bsp: = Sprite2D.new()
	bsp.texture = btex
	bsp.centered = false
	bsp.scale = Vector2(_u, _u)
	bsp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bsp.modulate = Color.WHITE if not btn.disabled else Color(1, 1, 1, 0.45)
	btn.add_child(bsp)




	var icon: Texture2D = load("res://assets/ui/bux.png")
	var label: String = _tower._commas(cost)







	var tw: float = _tower._text_width(label, BUY_FONT) * _tower.SCALE / _tower.TEXT_SCALE
	var iw: float = icon.get_size().x * _u if icon != null else 0.0
	var gap: float = BUY_ICON_GAP * _u if icon != null else 0.0
	var start: float = (bsize.x - (tw + gap + iw)) * 0.5
	_tower._text(btn, label, Vector2(start, (bsize.y - BUY_FONT * BUTTON_INK) * 0.5), 
		Color.WHITE, 0.0, BUY_FONT)
	if icon != null:
		var isp: = Sprite2D.new()
		isp.texture = icon
		isp.centered = false
		isp.scale = Vector2(_u, _u)
		isp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		isp.position = Vector2(start + tw + gap, 
			(bsize.y - icon.get_size().y * _u) * 0.5).round()
		isp.modulate = bsp.modulate
		btn.add_child(isp)


func _fill_again() -> void :
	if _col != null and is_instance_valid(_col):
		_col.get_parent().queue_free()
	_fill()


func _process(_delta: float) -> void :
	if _state_key() != _key:
		_fill_again()


func close() -> void :
	closed.emit()
	queue_free()
