extends RefCounted
class_name LevelsList































var tower: Node


var page: Control

var category: = 0

var u: = 1.0



var show_owned: = true

var show_discount: = true


var album_price: = true


var on_buy: Callable = func(_f: Dictionary, _c: int) -> void : pass



var on_category: Callable = func(_t: int) -> void : pass


func _init(t: Node) -> void :
	tower = t





func type_id() -> int:
	return int(TAB_TYPE[clampi(category, 0, 5)])



const CARD_SRC: = Vector2(600, 300)

const CARD: = Vector2(594, 294)


const CARD_FIT: = 0.95


const CARD_ART_PAD: = 38.0

const CARD_ART_AT: = Vector2(-4.0, 24.0)


const CARD_BAND_DROP: = 17.0



const CARD_NAME: = Rect2(22, 230, 550, 40)

const CARD_NAME_LOCKED: = Rect2(22, 230, 490, 40)


const CARD_MASK_AT: = Vector2(17, 18)


const CARD_LOCK_AT: = Vector2(35, 20)

const CARD_LOCK_SCALE: = 0.75


const BUY: = Vector2(340, 90)

const BUY_DROP: = 25.0


const BUY_TEXT: = Rect2(12, 18, 262, 60)


const DISCOUNT: = Rect2(145, 30, 300, 40)



const DISCOUNT_INK: = Color8(255, 205, 0)



const SOON_INK: = Color8(171, 175, 241)

const SOON_DROP: = 34.0



const FILTER_NORMAL: = Vector2(100, 96)




const FILTER_TOP: = 8.0





const FILTER_NAME_TOP: = 20.6

const FILTER_COUNT_TOP: = 58.3









const NAME_FONT_ART: = 22.0

const BUY_FONT_ART: = 27.0

const DISC_FONT_ART: = 22.0





const HEAD_FONT_ART: = 37.5

const SOON_FONT_ART: = 26.0

const FILTER_FONT_ART: = 22.0












const HEAD_TOP: = 34.0

const HEAD_ROW: = 70.0



const BUTTON_INK: = 0.72




const TAB_TYPE: = [0, 1, 2, 3, 5, 4]

const TAB_SHORT: = ["kFOOD.", "kSERV.", "kREC.", "kRET.", "kRES.", "kCREA."]

const TAB_LONG: = ["kFOOD", "kSERVICE", "kRECREATION", "kRETAIL", "kRESIDENTIAL", "kCREATIVE"]

const TAB_SHORT_FB: = ["FOOD", "SERV.", "REC.", "RET.", "RES.", "IMP."]

const TAB_LONG_FB: = ["FOOD", "SERVICE", "RECREATION", "RETAIL", "RESIDENTIAL", "IMPERIAL"]



func card_scale() -> float:
	return tower.ui_width() / CARD_SRC.x * CARD_FIT


func card_up(y: float) -> float:
	return CARD.y - y




func rows() -> Array:
	var rows: Array = tower._rules.by_type(type_id())















	if not show_owned:
		var keep: Array = []
		for r in rows:
			var row: Dictionary = r
			if BuildRules.is_limited(row):
				continue
			if not (tower._save.built as Array).has(str(row.get("uid", ""))):
				keep.append(row)
		rows = keep
	var keyed: Array = []
	for i in rows.size():
		keyed.append([tower._rules.blueprint_cost(rows[i] as Dictionary), i])
	keyed.sort_custom( func(a: Array, b: Array) -> bool:
		return a[0] < b[0] if a[0] != b[0] else a[1] < b[1])
	var out: Array = []
	for k in keyed:
		out.append(rows[int((k as Array)[1])])
	return out




func card(col: Control, f: Dictionary, s: float) -> Control:
	var vp: Vector2 = tower.ui_vp()
	var uid: = str(f.get("uid", ""))
	var have: bool = (tower._save.built as Array).has(uid)
	var t: = int(f.get("type", -1))
	var card: = Control.new()
	card.custom_minimum_size = Vector2(vp.x, CARD.y * s)
	card.mouse_filter = Control.MOUSE_FILTER_PASS
	card.set_meta("level_card", uid)
	col.add_child(card)
	var x0: float = (vp.x - CARD.x * s) * 0.5
	var trim: Vector2 = (CARD_SRC - CARD) * 0.5 * s

	var plate: Texture2D = load("res://assets/ui/album/album_level_container.png")
	if plate != null:
		var sp: = Sprite2D.new()
		sp.texture = plate
		sp.centered = false
		sp.scale = Vector2(s, s)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sp.position = Vector2(x0, 0) - trim
		card.add_child(sp)









	var art: Node2D = tower.make_floor_art(uid, true)
	var art_k: float = (CARD.x - CARD_ART_PAD) / 128.0
	if art != null:
		art.scale = Vector2(art_k * s, art_k * s)
		art.position = Vector2(x0 + (CARD.x * 0.5 + CARD_ART_AT.x - 128.0 * art_k * 0.5) * s, 
			card_up(CARD_ART_AT.y + 48.0 * art_k) * s)
		card.add_child(art)




	var band: Texture2D = load("res://assets/ui/album/album_level_header_%s.png"
		%(str(t) if have else "locked"))
	if band != null:
		var bs: = Sprite2D.new()
		bs.texture = band
		bs.centered = false
		bs.scale = Vector2(s, s)
		bs.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


		bs.position = Vector2(x0 + (CARD.x - band.get_size().x) * 0.5 * s, 
			CARD_BAND_DROP * s)
		card.add_child(bs)

	if not have:


		var mask: Texture2D = load("res://assets/ui/album/album_level_black_mask.png")
		if mask != null:
			var ms: = Sprite2D.new()
			ms.texture = mask
			ms.centered = false
			ms.scale = Vector2(s, s)
			ms.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			ms.position = Vector2(x0 + CARD_MASK_AT.x * s, 
				card_up(CARD_MASK_AT.y + mask.get_size().y) * s)
			card.add_child(ms)
		var lock: Texture2D = load("res://assets/ui/album/album_lock.png")
		if lock != null:
			var ls: = Sprite2D.new()
			ls.texture = lock
			ls.centered = false
			ls.scale = Vector2(s, s) * CARD_LOCK_SCALE
			ls.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			ls.position = Vector2(
				x0 + (CARD.x - CARD_LOCK_AT.x - lock.get_size().x * CARD_LOCK_SCALE) * s, 
				card_up(CARD.y - CARD_LOCK_AT.y) * s)
			card.add_child(ls)





	var box: Rect2 = CARD_NAME if have else CARD_NAME_LOCKED
	var font: int = int(round(NAME_FONT_ART * s))
	tower._text(card, str(f.get("name", uid)).to_upper(), 
		Vector2(x0 + box.position.x * s, 
			(card_up(box.position.y + box.size.y * 0.5) - float(font) * BUTTON_INK * 0.5 / s) * s), 
		Color.BLACK if have else Color.WHITE, 
		box.size.x * s * tower.TEXT_SCALE / tower.SCALE, font)





	if not have and not BuildRules.is_limited(f):
		_buy_button(card, f, s, x0)
	return card






func _buy_button(card: Control, f: Dictionary, s: float, x0: float) -> void :
	var uid: = str(f.get("uid", ""))



	var levels: int = tower._floors.size()




	var cost: int = tower._rules.album_cost(uid, levels) if album_price\
	else tower._rules.base_floor_cost(uid)
	var tex: Texture2D = load("res://assets/ui/album/album_buy_bttn_large.png")
	var at: = Vector2(x0 + (CARD.x - BUY.x) * 0.5 * s, 
		(card_up(CARD.y * 0.5 - BUY_DROP) - BUY.y * 0.5) * s)
	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_filter = Control.MOUSE_FILTER_PASS
	btn.position = at
	btn.size = BUY * s
	btn.pressed.connect( func() -> void :
		var sc: Node = card.get_parent().get_parent()
		if sc is ScrollList and (sc as ScrollList).swallowed_drag():
			return
		on_buy.call(f, cost))
	card.add_child(btn)
	if tex != null:
		var sp: = Sprite2D.new()
		sp.texture = tex
		sp.centered = false
		sp.scale = Vector2(s, s)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		btn.add_child(sp)




	var font: int = int(round(BUY_FONT_ART * s))
	var mid: float = BUY.y - BUY_TEXT.position.y - BUY_TEXT.size.y * 0.5







	var caption: String = tower.loc("kUnlockFor", "Unlock for %d Bux?") % cost if album_price\
	else tower.loc("kGetForI", "Get for %i").replace("%i", str(cost))
	tower._text(btn, caption, 
		Vector2(BUY_TEXT.position.x * s, mid * s - float(font) * BUTTON_INK * 0.5), 
		Color.WHITE, BUY_TEXT.size.x * s * tower.TEXT_SCALE / tower.SCALE, font)
	var bux: Texture2D = load("res://assets/ui/bux.png")
	if bux != null:
		var bx: = Sprite2D.new()
		bx.texture = bux
		bx.centered = false
		bx.scale = Vector2(s, s)
		bx.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		bx.position = Vector2((BUY_TEXT.position.x + BUY_TEXT.size.x) * s, 
			mid * s - bux.get_size().y * s * 0.5)
		btn.add_child(bx)




	if not show_discount:
		return




	var dfont: int = int(round(DISC_FONT_ART * s))
	tower._text(card, 



		tower.loc("kBuxLevelDiscount", "%i%% off cost to add")
			.replace("%i", str(levels)).replace("%%", "%"), 
		Vector2(x0 + DISCOUNT.position.x * s, 
			card_up(DISCOUNT.position.y + DISCOUNT.size.y * 0.5) * s
				- float(dfont) * BUTTON_INK * 0.5), 
		DISCOUNT_INK, DISCOUNT.size.x * s * tower.TEXT_SCALE / tower.SCALE, dfont)



func soon_card(col: Control, s: float) -> Control:
	var vp: Vector2 = tower.ui_vp()



	var card: = Control.new()
	card.custom_minimum_size = Vector2(vp.x, CARD_SRC.y * s)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(card)
	var x0: float = (vp.x - CARD_SRC.x * s) * 0.5
	var tex: Texture2D = load("res://assets/ui/album/soon_container.png")
	if tex != null:
		var sp: = Sprite2D.new()
		sp.texture = tex
		sp.centered = false
		sp.scale = Vector2(s, s)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sp.position = Vector2(x0, 0)
		card.add_child(sp)
	var band: Texture2D = load("res://assets/ui/album/album_level_header_locked.png")
	if band != null:
		var bs: = Sprite2D.new()
		bs.texture = band
		bs.centered = false
		bs.scale = Vector2(s, s)
		bs.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		bs.position = Vector2(x0 + (CARD_SRC.x - band.get_size().x) * 0.5 * s, 
			CARD_BAND_DROP * s)
		card.add_child(bs)

	var font: int = int(round(SOON_FONT_ART * s))
	tower._text(card, tower.loc("kComingSoon", "Coming Soon"), 
		Vector2(x0, SOON_DROP * s), SOON_INK, 
		CARD_SRC.x * s * tower.TEXT_SCALE / tower.SCALE, font)
	return card








func filter_strip() -> void :
	var vp: Vector2 = tower.ui_vp()
	var sf: float = vp.x / (FILTER_NORMAL.x * 6.0)



	var top: float = FILTER_TOP * u
	var strip: = Control.new()
	strip.position = Vector2(0, top)
	strip.size = Vector2(vp.x, FILTER_NORMAL.y * sf)
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(strip)
	for t in 6:
		_filter_tab(strip, t, sf)

func _filter_tab(parent: Control, t: int, sf: float) -> void :
	var type_id: int = int(TAB_TYPE[t])
	var locked: bool = t == 5 and not tower._imperial_unlocked()


	var art: = "locked" if locked else (str(type_id) if t == category else "normal")
	var tex: Texture2D = load("res://assets/ui/album/album_level_filter_bttn_%s.png" % art)
	if tex == null:
		return
	var at: = Vector2(float(t) * FILTER_NORMAL.x * sf, 0)
	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(sf, sf)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.position = at
	parent.add_child(sp)

	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.position = at
	btn.size = Vector2(FILTER_NORMAL.x, tex.get_size().y) * sf
	btn.pressed.connect( func() -> void :


		if locked or t == category:
			return
		on_category.call(t))
	parent.add_child(btn)
	if locked:
		return




	var ink: Color = tower.HEADER_TEXT_BY_TYPE.get(type_id, Color.WHITE)
	var font: int = int(round(FILTER_FONT_ART * sf))
	var w: float = FILTER_NORMAL.x * sf * tower.TEXT_SCALE / tower.SCALE
	tower._text(btn, tower.loc(TAB_SHORT[t], TAB_SHORT_FB[t]), 
		Vector2(0, FILTER_NAME_TOP * sf), ink, w, font)
	var owned: = 0
	for f in tower._rules.by_type(type_id):
		if (tower._save.built as Array).has(str((f as Dictionary).get("uid", ""))):
			owned += 1
	tower._text(btn, str(owned), Vector2(0, FILTER_COUNT_TOP * sf), ink, w, font)










































































const LIST_TOP_BARS: = 6.0



func populate(on_empty: = "") -> void :
	var vp: Vector2 = tower.ui_vp()

	if category == 5 and not tower._imperial_unlocked():
		category = 0
		tower._save.album_filter = 0
	var s: float = card_scale()
	var sf: float = vp.x / (FILTER_NORMAL.x * 6.0)

	var under: float = tower.title_bar_art() * u * (LIST_TOP_BARS - 1.0)
	var col: = StockingView.make_scroller(page, Vector2(0, under), 
		Vector2(vp.x, page.size.y - under), 0)
	var list: Array = rows()
	if list.is_empty():
		if on_empty != "":
			tower._text(page, on_empty, Vector2(0, under + 40.0 * u), Color.WHITE, 
				vp.x * tower.TEXT_SCALE / tower.SCALE, int(round(NAME_FONT_ART * s)))
	else:


		for f_any in list:
			card(col, f_any as Dictionary, s)
		var pad: = Control.new()
		pad.custom_minimum_size = Vector2(vp.x, CARD.y * s * 0.5)
		pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(pad)
	filter_strip()
