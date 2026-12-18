extends CanvasLayer
class_name CraftingView
















































signal closed

const PANEL: = Vector2(628, 764)
const ROW: = Vector2(577, 185)

const ROW_BOTTOM_0: = 500.0
const TITLE_BOX: = Rect2(24, 712, 578, 39)





const TITLE_COLOUR: = Color8(48, 55, 81)




const NAME_BOX: = Rect2(155, 140, 400, 28)
const NAME_FONT: = 38


const MEDAL_AT: = Vector2(430, 90)

const MEDAL_BOX: = Rect2(470, 90, 70, 40)
const CLOCK_AT: = Vector2(155, 110)
const TIME_BOX: = Rect2(150, 86, 400, 26)



const IDLE_TIME_BOX: = Rect2(155 + 35, 90, 100, 40)




const LOCKED_LINE: = 24.0



const TIME_COLOUR: = Color8(228, 208, 72)


const DONE_COLOUR: = Color8(31, 253, 18)
const BAR_AT: = Vector2(345, 122)
const BAR_SCALE: = 0.75
const BAR_INSET: = 20.0
const BUTTON_AT: = Vector2(345, 25)
const BUTTON: = Vector2(320, 60)







const BUTTON_LABEL_BOX: = Rect2(10.0, 10.0, 260.0, 45.0)
const BUTTON_LABEL_NARROW: = 240.0
const BUTTON_LABEL_Y: = 10.0
const COIN_INSET: = 20.0





const LOCKED_BOX: = Rect2(155, 27, 390, 137)
const TITLE_FONT: = 34












const TIME_FONT: = 36












const MEDAL_FONT: = BUTTON_FONT
const BUTTON_FONT: = 40
const LOCKED_FONT: = 39


const PLATE_FOR: = {"empty": "item_normal", "delivering": "item_progress", 
	"ready": "item_complete"}
const BUTTON_FOR: = {"empty": "btn_normal", "delivering": "btn_progress", 
	"ready": "btn_complete"}


const GREYED: = Color(100 / 255.0, 100 / 255.0, 100 / 255.0)

var _tower: Node
var _logic: Node
var _row: int
var _u: = 1.0
var _root: Control
var _panel: Control
var _rows: Array = []










var split_side: = 0

func open(tower: Node, logic: Node, row: int) -> void :
	_tower = tower
	_logic = logic
	_row = row
	_u = tower.ui_u()
	layer = 27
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

	_panel = Control.new()
	_panel.position = ((vp - PANEL * _u) * 0.5).round()
	_panel.size = PANEL * _u
	_panel.mouse_filter = Control.MOUSE_FILTER_PASS
	_root.add_child(_panel)
	var bg: Texture2D = load("res://assets/ui/crafting/red_large_bg.png")
	if bg != null:
		var sp: = Sprite2D.new()
		sp.texture = bg
		sp.centered = false
		sp.scale = Vector2(_u, _u)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_panel.add_child(sp)















	var title_ink: float = float(TITLE_FONT) * TextBox.INK / _u
	_tower._text(_panel, str(_logic.floor_name).to_upper(), 
		Vector2(TITLE_BOX.position.x, 
			_up(TITLE_BOX.position.y + TITLE_BOX.size.y)
			+ (TITLE_BOX.size.y - title_ink) * 0.5) * _u, 
		TITLE_COLOUR, TITLE_BOX.size.x * _u * _tower.TEXT_SCALE / _tower.SCALE, TITLE_FONT)
	refresh()



func _up(y: float) -> float:
	return PANEL.y - y










func _units(art_w: float) -> float:
	return art_w * _u * _tower.TEXT_SCALE / _tower.SCALE


func refresh() -> void :
	for r in _rows:
		if is_instance_valid(r):
			r.queue_free()
	_rows.clear()













	_rows.append(_add_row(0))
	var fid: = BuildRules.fid_of(str(_logic.floor_uid))
	var pair: = ImpAssign.crafting_pair(fid)
	if pair >= 0:
		if _tower.owned_fids().has(pair):
			_rows.append(_add_row(1))
		else:
			_rows.append(_locked_row(1, pair))

	Press.wire_all(self)


func _add_row(i: int) -> Control:
	var state: String = _state_of(i)
	var holder: = Control.new()
	holder.position = Vector2((PANEL.x - ROW.x) * 0.5, 
		PANEL.y - (ROW_BOTTOM_0 - ROW.y * i) - ROW.y) * _u
	holder.size = ROW * _u
	holder.mouse_filter = Control.MOUSE_FILTER_PASS
	holder.set_meta("craft_row", i)
	_panel.add_child(holder)

	_plate(holder, str(PLATE_FOR.get(state, "item_normal")), Vector2.ZERO)



















	var pname: String = str(_logic.products[i]["name"]) if i < _logic.products.size() else ""
	var pfont: int = _tower.fit_font(pname, NAME_FONT, _units(NAME_BOX.size.x))





	var name_ink: float = float(pfont) * TextBox.INK / _u
	_tower._text(holder, pname, 
		Vector2(NAME_BOX.position.x, 
			ROW.y - NAME_BOX.position.y - NAME_BOX.size.y
			+ (NAME_BOX.size.y - name_ink) * 0.5) * _u, 
		Color.WHITE, _units(NAME_BOX.size.x), pfont)



	var clock: Texture2D = load("res://assets/ui/clock.png")
	if clock != null:
		var csp: = Sprite2D.new()
		csp.texture = clock
		csp.centered = false
		csp.scale = Vector2(_u, _u)
		csp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		csp.position = (Vector2(CLOCK_AT.x, ROW.y - CLOCK_AT.y - clock.get_size().y * 0.5)
			* _u).round()
		holder.add_child(csp)










	var idle: bool = state == "empty"
	var tbox: Rect2 = IDLE_TIME_BOX if idle else TIME_BOX
	var tcol: Color = Color.WHITE if idle else (DONE_COLOUR if state == "ready" else TIME_COLOUR)






	var t_ink: float = float(TIME_FONT) * TextBox.INK / _u
	var tnode: Node2D = _tower._text(holder, _line_for(i, state), 
		Vector2(tbox.position.x, 
			ROW.y - tbox.position.y - tbox.size.y + (tbox.size.y - t_ink) * 0.5) * _u, tcol, 
		0.0 if idle else _units(tbox.size.x), TIME_FONT)


























	var ev_uid: String = _tower.active_event()
	var ev: Dictionary = GameEvent.get_event(ev_uid)
	if str(ev.get("kind", "")) == "collection" and bool(ev.get("crafting", false)):
		var medal: Texture2D = load("res://assets/ui/events/default_collection_icon.png")
		if medal != null:
			var msp: = Sprite2D.new()
			msp.texture = medal
			msp.centered = false
			msp.scale = Vector2(_u, _u)
			msp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			msp.position = (Vector2(MEDAL_AT.x, 
				ROW.y - MEDAL_AT.y - medal.get_size().y) * _u).round()
			holder.add_child(msp)



















		var mins: float = float(_logic.products[i].get("minutes", 0))
		var medal_ink: float = float(MEDAL_FONT) * TextBox.INK / _u
		_tower._text(holder, "x%d" % GameEvent.reward_amount(ev_uid, mins), 
			Vector2(MEDAL_BOX.position.x, 
				ROW.y - MEDAL_BOX.position.y - MEDAL_BOX.size.y
				+ (MEDAL_BOX.size.y - medal_ink) * 0.5) * _u, 
			Color.WHITE, 0.0, MEDAL_FONT)


	holder.set_meta("time_node", tnode)
	holder.set_meta("time_at", tnode.position)
	holder.set_meta("time_col", tcol)
	holder.set_meta("time_box", 0.0 if idle else _units(tbox.size.x))
	holder.set_meta("row_state", state)

	if state == "delivering":


		var whole: float = maxf(1.0, _logic.effective_minutes(i) * 60.0)
		holder.set_meta("bar_node", _bar(holder, clampf(1.0 - _logic.left(i) / whole, 0.0, 1.0)))
		holder.set_meta("bar_whole", whole)

	_item_icon(holder, i)
	_button(holder, i, state)
	return holder














const ITEM_AT_X: = 75.0
const ITEM_MULT: = 3.0

func _item_icon(holder: Control, i: int) -> void :
	var art: Node = _tower.make_floor_art(str(_logic.floor_uid), true)
	if art == null:
		return
	var icon: AtlasTexture = art.stock_icon(i)
	var off: Vector2 = art.stock_offset(i)
	art.queue_free()
	if icon == null:
		return















	var k: float = _tower.craft_item_scale(icon.get_size(), ITEM_MULT, 
		_u * _tower.UI_ART_RATIO)
	var sp: = Sprite2D.new()
	sp.texture = icon
	sp.centered = false
	sp.scale = Vector2(k, k)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST



	sp.set_meta("craft_icon", true)


	var drawn: Vector2 = icon.get_size() * k
	sp.position = Vector2(ITEM_AT_X * _u - drawn.x * 0.5, (ROW.y * _u - drawn.y) * 0.5)
	holder.add_child(sp)







func _locked_row(i: int, pair_fid: int) -> Control:
	var holder: = Control.new()
	holder.position = Vector2((PANEL.x - ROW.x) * 0.5, 
		PANEL.y - (ROW_BOTTOM_0 - ROW.y * i) - ROW.y) * _u
	holder.size = ROW * _u
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(holder)
	_plate(holder, "item_locked", Vector2.ZERO)


	var name_of: String = BuildRules.name_of_fid(pair_fid).to_upper()
	var msg: String = _tower.loc("kCraftFloorPairReq S", 
		"Build a %1$s level for access to this resource.").replace("%1$s", name_of)


	var lines: PackedStringArray = _tower.wrap_lines(msg, LOCKED_FONT, 
		_units(LOCKED_BOX.size.x))
	var block: float = float(lines.size()) * LOCKED_LINE
	var top: float = ROW.y - LOCKED_BOX.position.y - LOCKED_BOX.size.y\
	+ (LOCKED_BOX.size.y - block) * 0.5
	for n in lines.size():
		_tower._text(holder, lines[n], 
			Vector2(LOCKED_BOX.position.x, top + float(n) * LOCKED_LINE) * _u, Color.WHITE, 
			_units(LOCKED_BOX.size.x), LOCKED_FONT)
	return holder



func _plate(holder: Control, art: String, at: Vector2) -> Sprite2D:
	var tex: Texture2D = load("res://assets/ui/crafting/%s.png" % art)
	if tex == null:
		return null
	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(_u, _u)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.position = at * _u
	holder.add_child(sp)
	return sp






func _set_bar(fill: ColorRect, frac: float) -> void :
	var tex: Texture2D = load("res://assets/ui/crafting/yellow_bar.png")
	if tex == null or fill == null or not is_instance_valid(fill):
		return
	fill.size.x = (tex.get_size().x - BAR_INSET * 2.0) * BAR_SCALE * clampf(frac, 0.0, 1.0) * _u



func _bar(holder: Control, frac: float) -> ColorRect:
	var tex: Texture2D = load("res://assets/ui/crafting/yellow_bar.png")
	if tex == null:
		return null
	var size: Vector2 = tex.get_size() * BAR_SCALE
	var at: Vector2 = Vector2(BAR_AT.x - size.x * 0.5, ROW.y - BAR_AT.y - size.y * 0.5)











	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(BAR_SCALE * _u, BAR_SCALE * _u)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.position = at * _u
	holder.add_child(sp)
	var fill: = ColorRect.new()
	fill.color = TIME_COLOUR
	fill.position = (at + Vector2(BAR_INSET, BAR_INSET) * BAR_SCALE) * _u
	fill.size = Vector2((tex.get_size().x - BAR_INSET * 2.0) * BAR_SCALE * clampf(frac, 0.0, 1.0), 
		(tex.get_size().y - BAR_INSET * 2.0) * BAR_SCALE) * _u
	holder.add_child(fill)
	return fill

func _button(holder: Control, i: int, state: String) -> void :
	var art: String = str(BUTTON_FOR.get(state, "btn_normal"))
	var tex: Texture2D = load("res://assets/ui/crafting/%s.png" % art)
	if tex == null:
		return
	var at: Vector2 = Vector2(BUTTON_AT.x - BUTTON.x * 0.5, ROW.y - BUTTON_AT.y - BUTTON.y)
	var busy: bool = _logic.is_crafting()
	var label: = ""
	var cost: = 0
	var greyed: = false
	match state:
		"empty":
			cost = _logic.craft_cost(i)
			label = _tower.loc("kAssembleFor", "ASSEMBLE FOR %1$s")\
			.replace("%1$s", FloorLogic._commas(cost))


			greyed = busy or _tower.coins < cost
		"delivering":
			cost = _logic.craft_hurry_cost(i)
			label = _tower.loc("kHurryForI", "%i TO ASSEMBLE NOW").replace("%i", str(cost))
			greyed = _tower.bux < cost
		"ready":
			label = _tower.loc("kCollectItem", "COLLECT")

	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.position = at * _u
	btn.size = BUTTON * _u
	btn.disabled = greyed
	btn.set_meta("craft_btn", i)





	btn.set_meta("row_action", true)
	btn.pressed.connect( func() -> void : _act(i))
	holder.add_child(btn)





	Press.hit_area(holder, btn, ROW * _u)

	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(_u, _u)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.modulate = GREYED if greyed else Color.WHITE
	btn.add_child(sp)

	var lw: float = BUTTON_LABEL_NARROW if state == "delivering" else BUTTON_LABEL_BOX.size.x




	var bfont: int = _tower.fit_font(label, BUTTON_FONT, _units(lw))
	var b_ink: float = float(bfont) * TextBox.INK / _u
	_tower._text(btn, label, 
		Vector2(BUTTON_LABEL_BOX.position.x, 
			BUTTON_LABEL_Y + (BUTTON_LABEL_BOX.size.y - b_ink) * 0.5) * _u, 
		GREYED if greyed else Color.WHITE, _units(lw), bfont)



	if cost > 0:
		var glyph: Texture2D = load("res://assets/ui/%s.png"
			%("coin" if state == "empty" else "bux"))
		if glyph != null:
			var g: = Sprite2D.new()
			g.texture = glyph
			g.centered = false
			g.scale = Vector2(_u, _u)
			g.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			g.modulate = GREYED if greyed else Color.WHITE
			var lift: float = 0.0 if state == "empty" else 4.0
			g.position = (Vector2(BUTTON.x - COIN_INSET - glyph.get_size().x, 
				(BUTTON.y - glyph.get_size().y) * 0.5 - lift) * _u).round()
			btn.add_child(g)


func _state_of(i: int) -> String:
	match _logic.slots[i]["state"]:
		_logic.State.DELIVERING: return "delivering"
		_logic.State.READY: return "ready"
	return "empty"


func _line_for(i: int, state: String) -> String:
	match state:
		"delivering":
			return _tower.loc("kCraftingItemS", "Assembling Resource: %s")\
			%FloorLogic.seconds_text(int(_logic.left(i)))
		"ready":
			return _tower.loc("kItemComplete", "Resource Complete")
	var mins: float = float(_logic.products[i]["minutes"]) if i < _logic.products.size() else 0.0
	return FloorLogic.duration_text(mins)




func _act(i: int) -> void :
	match _state_of(i):
		"empty":
			var cost: int = _logic.craft_cost(i)









			Sound.play("imperialFinishButton")
			_tower.ask("kStartCraftConfirmTitle", "Start Assembly?", 
				_tower.loc("kStartCraftConfirm", "Start assembling resource for %1$i coins?")
					.replace("%1$i", FloorLogic._commas(cost)), 
				func() -> void :
					_tower.afford_coins(cost, func() -> void :
						if _tower.coins >= cost and _logic.place_order(i):
							_tower.coins -= cost
							_tower._dirty = true
						refresh()))
		"delivering":
			var cost2: int = _logic.craft_hurry_cost(i)
			if _tower.bux < cost2:
				return
			_tower.ask("kHurryCraftingTitle", "Hurry Assembly?", 
				_tower.loc("kHurryCraftConfirm", "Finish resource assembly for %d Imperial Bux?")
					%cost2, 
				func() -> void :
					if _tower.bux >= cost2 and _logic.finish_now(i):
						_tower.bux -= cost2
						_tower._dirty = true
					refresh())
		"ready":
			_logic.collect(i)
			_tower._dirty = true
			refresh()


















func _process(_dt: float) -> void :
	for r in _rows:
		if not is_instance_valid(r):
			continue




		if not r.has_meta("row_state"):
			continue
		var i: int = int(r.get_meta("craft_row", 0))
		var now: String = _state_of(i)
		if now != str(r.get_meta("row_state", "")):
			refresh()
			return
		if now != "delivering":
			continue

		var tn = r.get_meta("time_node", null)
		if tn != null and is_instance_valid(tn):
			tn.queue_free()
		var fresh: Node2D = _tower._text(r, _line_for(i, now), 
			r.get_meta("time_at", Vector2.ZERO), r.get_meta("time_col", Color.WHITE), 
			float(r.get_meta("time_box", 0.0)), TIME_FONT)
		r.set_meta("time_node", fresh)

		var bn = r.get_meta("bar_node", null)
		if bn != null and is_instance_valid(bn):
			var whole: float = float(r.get_meta("bar_whole", 1.0))
			_set_bar(bn, clampf(1.0 - _logic.left(i) / whole, 0.0, 1.0))


func close() -> void :
	closed.emit()
	queue_free()
