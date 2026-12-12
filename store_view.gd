extends CanvasLayer
class_name StoreView





























































signal closed





const PLATE: = Vector2(184, 164)

const SALE_ART: = Vector2(568, 338)


const PLATE_SCALE: = 0.9 * 640.0 / SALE_ART.x


const GAP: = 10.0
const HEAD_GAP: = 64.0


const TITLE_DROP: = 1.4



const CAPTION_MID: = 30.0
const COLS: = 3






const LABEL_FONT: = 30


const BUTTON_INK: = 0.72





const BANNER_TEXT: = Rect2(35.0, 125.0, 250.0, 185.0)




const SHOP_BTN_AT: = Vector2(35.0, 30.0)


const BANNER_FONT: = 60


const BANNER_LINE: = 35.9





const SHOP_FONT: = 59




const ENTRIES: = [
	{"icon": "storeIcons_0", "label": "Elevators", "key": "kElevators", "screen": "_open_elevator_shop"}, 
	{"icon": "storeIcons_1", "label": "Exchange", "key": "kExchange", "screen": "_open_bank"}, 
	{"icon": "storeIcons_2", "label": "Bitizens", "key": "kBitizens", "screen": "_open_people_store"}, 
	{"icon": "storeIcons_3", "label": "Levels", "key": "kFloors", "screen": "_open_levels_shop"}, 
	{"icon": "storeIcons_4", "label": "VIPs", "key": "kVIPs", "screen": "_open_vip_store"}, 
]

var _tower: Node
var _u: = 1.0
var _root: Control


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

	var bar_art: float = _tower._title_bar(bg_root, _tower.loc("kStore", "Store"))




	var sale_bottom: float = _banner(vp, bar_art)

	var s: = PLATE_SCALE
	var plate: Vector2 = PLATE * s * _u
	var cell: = Vector2(PLATE.x * s + GAP, PLATE.y * s + GAP) * _u
	var x0: float = vp.x * 0.5 - 1.5 * s * (GAP + PLATE.x) * _u
	var y0: float = sale_bottom + HEAD_GAP * _u
	for i in ENTRIES.size():
		var col: int = i % COLS
		var row: int = i / COLS
		var at: = Vector2(x0 + cell.x * float(col), y0 + cell.y * float(row))
		if row == 1:
			at.x += plate.x * 0.5
		_entry(ENTRIES[i], at.round(), plate)





	Press.wire_all(_root)


















func _banner(vp: Vector2, bar_art: float) -> float:
	var top: float = bar_art * TITLE_DROP * _u
	var tex: Texture2D = load("res://assets/ui/store/sale_container.png")
	if tex == null:
		return top
	var k: float = vp.x / SALE_ART.x * 0.9
	var size: Vector2 = SALE_ART * k
	var at: = Vector2((vp.x - size.x) * 0.5, top).round()
	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(k, k)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.position = at
	_root.add_child(sp)












	var box_top: float = SALE_ART.y - (BANNER_TEXT.position.y + BANNER_TEXT.size.y)
	var budget: float = BANNER_TEXT.size.x * k * _tower.TEXT_SCALE / _tower.SCALE
	var head: PackedStringArray = _tower.wrap_lines(
		_tower.loc("kCheckoutOffers", "Check out the latest offers!"), BANNER_FONT, budget)
	var block: float = BANNER_LINE * float(head.size() - 1) + BANNER_FONT * BUTTON_INK / k
	var head_top: float = box_top + (BANNER_TEXT.size.y - block) * 0.5
	for i in head.size():
		_tower._text(_root, head[i], 
			Vector2(at.x + BANNER_TEXT.position.x * k, 
				at.y + (head_top + BANNER_LINE * float(i)) * k), 
			Color.WHITE, budget, BANNER_FONT)



	var btn: Texture2D = load("res://assets/ui/store/store_smll_shop_bttn.png")
	if btn != null:
		var bsize: Vector2 = btn.get_size() * k
		var bat: = Vector2(at.x + SHOP_BTN_AT.x * k, 
			at.y + size.y - SHOP_BTN_AT.y * k - bsize.y).round()
		var bsp: = Sprite2D.new()
		bsp.texture = btn
		bsp.centered = false
		bsp.scale = Vector2(k, k)
		bsp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		bsp.position = bat
		_root.add_child(bsp)








		var sbtn: = Button.new()
		sbtn.flat = true
		sbtn.focus_mode = Control.FOCUS_NONE
		sbtn.position = bat
		sbtn.size = bsize




		sbtn.set_meta("store_banner", true)
		sbtn.pressed.connect( func() -> void : _tower.store_unavailable())
		_root.add_child(sbtn)
		_tower._text(sbtn, _tower.loc("kShopNow", "Shop Now"), 
			Vector2(0.0, (bsize.y - SHOP_FONT * BUTTON_INK) * 0.5), 
			Color.WHITE, bsize.x * _tower.TEXT_SCALE / _tower.SCALE, SHOP_FONT)
	return at.y + size.y


func _entry(e: Dictionary, at: Vector2, size: Vector2) -> void :
	var built: bool = str(e["screen"]) != "" and _tower.has_method(str(e["screen"]))
	var k: float = PLATE_SCALE * _u






	var host: Control = _root
	var origin: Vector2 = at
	var btn: Button = null
	if built:
		btn = Button.new()
		btn.flat = true
		btn.focus_mode = Control.FOCUS_NONE
		btn.position = at
		btn.size = size
		btn.set_meta("store_entry", str(e["label"]))
		_root.add_child(btn)
		host = btn
		origin = Vector2.ZERO

	var plate: Texture2D = load("res://assets/ui/store/store_bttn_smll.png")
	if plate != null:
		var bg: = Sprite2D.new()
		bg.texture = plate
		bg.centered = false
		bg.scale = Vector2(k, k)
		bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		bg.position = origin
		bg.modulate = Color.WHITE if built else Color(0.55, 0.6, 0.7)
		host.add_child(bg)

	var tex: Texture2D = load("res://assets/ui/store/%s.png" % str(e["icon"]))
	if tex != null:
		var sp: = Sprite2D.new()
		sp.texture = tex
		sp.centered = false
		sp.scale = Vector2(k, k)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST



		sp.position = (origin + (size - tex.get_size() * k) * 0.5).round()
		sp.modulate = Color.WHITE if built else Color(1, 1, 1, 0.35)
		host.add_child(sp)

	_tower._text(host, _tower.loc(str(e["key"]), str(e["label"])), 
		Vector2(origin.x, origin.y + (PLATE.y - CAPTION_MID) * k - LABEL_FONT * BUTTON_INK * 0.5), 
		Color.WHITE if built else Color(1, 1, 1, 0.4), 
		size.x * _tower.TEXT_SCALE / _tower.SCALE, LABEL_FONT)

	if not built:
		return








	btn.pressed.connect( func() -> void :



		_tower.hub_push("store")
		_tower.call(str(e["screen"]))
		close_view())


func close_view() -> void :
	closed.emit()
	queue_free()
