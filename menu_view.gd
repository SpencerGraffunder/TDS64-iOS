extends CanvasLayer
class_name MenuView



















signal closed


const COCKPIT: = Vector2(420, 480)
const ICON: = 156.0
const PLATE: = 88.0



const PLATE_FILL: = 1.3




const GRID_TOP: = 51.0
const GRID_PITCH: = Vector2(136.0, 134.0)
const LABEL_DY: = 60.0


const ICON_FILL: = 0.66


const LABEL_FONT: = 46
const TAB: = Vector2(117, 76)


const TAB_Y: = 0.0











const TAB_FILL: = 0.654


















const SECRET_TAB: = "moregames_box"
const SECRET_TAPS: = 7


















const SECRET_ONE_TAP: = 1





const SECRET_WINDOW: = 2.0







const BADGE_FILL: = 0.68


const BADGE_INK_RECT: = Rect2(8, 8, 46, 46)


const BADGE_TEXT_LIFT: = 0.08



const BADGE_FONT: = 27

const BADGE_INK: = 0.62

const ENTRIES: = [




	{"icon": "menuIcon_bitizens", "label": "Bitizens", "key": "kBitizens", "screen": "_open_bitizen_list"}, 
	{"icon": "menuIcon_levels", "label": "Levels", "key": "kFloors", "screen": "_open_levels_album"}, 
	{"icon": "menuIcon_album", "label": "Album", "key": "kAlbum", "screen": "_open_album"}, 
	{"icon": "menuIcon_elevator", "label": "Store", "key": "kStore", "screen": "_open_store"}, 



	{"icon": "menuIcon_social", "label": "Connect", "key": "kSocialMenuIcon", 
		"screen": "feature_unavailable"}, 
	{"icon": "menuIcon_theforce", "label": "Inventory", "key": "kInventory", "screen": "_open_inventory"}, 






	{"icon": "menuIcon_bank", "label": "Get Bux", "key": "kGetBux", 
		"screen": "store_unavailable"}, 
	{"icon": "menuIcon_holonet", "label": "Holonet", "key": "kHolonet", "screen": "_open_holonet"}, 
	{"icon": "menuIcon_missions", "label": "Missions", "key": "kMissions", "screen": "_open_missions"}, 
]

var _tower: Node
var _u: = 1.0
var _root: Control

var _secret_count: = 0
var _secret_last: = 0.0


func open(tower: Node) -> void :
	_tower = tower
	_u = tower.ui_u()
	layer = 25
	tower.add_child(self)




	var vp: Vector2 = tower.ui_vp()




	var split: bool = tower.split_active()
	var col: Vector2 = tower.get_viewport_rect().size
	var col_x: = 0.0
	if split:










		var r: Rect2 = tower.split_col_rect()
		col_x = r.position.x
		col = r.size
	var bg_root: = Control.new()
	bg_root.position.x = col_x
	bg_root.size = col


	bg_root.clip_contents = split
	add_child(bg_root)
	_root = Control.new()
	_root.size = vp


	_root.position = tower.ui_origin()
	add_child(_root)





	var shade: = ColorRect.new()
	shade.color = Color(0.02, 0.03, 0.07, 1.0)



	shade.size = col
	shade.mouse_filter = Control.MOUSE_FILTER_STOP










	if not split:
		bg_root.add_child(shade)
		Starfield.make(bg_root, _tower)


































	var stage_w: float = col.x if split else _tower.SCALE * float(_tower.ROW_W)
	var k_win: float = maxf(col.y / COCKPIT.y, stage_w / COCKPIT.x)
	var tie: Texture2D = load("res://assets/ui/menu/tieWindow.png")
	if tie != null:
		var sp: = Sprite2D.new()
		sp.texture = tie
		sp.centered = false
		sp.scale = Vector2(k_win, k_win)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


		sp.set_meta("cockpit", true)

		sp.position = Vector2((col.x - COCKPIT.x * k_win) * 0.5, 0.0)
		bg_root.add_child(sp)














	var real_vp: Vector2 = col
	_edge("menu_bg_top", real_vp, true, 0.0, bg_root)
	_edge("menu_bg_bot", real_vp, false, 0.0, bg_root)
	_edge("menu_bottom_hud_border", real_vp, false, 0.0, bg_root)

	_edge("menu_shadow_bottom", real_vp, false, _tower.HUD_BAR_H * _u * 0.4, bg_root)
	_edge("top_bar_fade", real_vp, true, 0.0, bg_root)








	var k: float = _tower.ui_width() / COCKPIT.x
	var origin: = Vector2((vp.x - GRID_PITCH.x * 2.0 * k) * 0.5, 
		(vp.y - GRID_PITCH.y * 2.0 * k) * 0.5)
	for i in ENTRIES.size():
		_entry(ENTRIES[i], origin + Vector2(float(i % 3), float(i / 3)) * GRID_PITCH * k, k)

	_tabs(vp, k)







func _edge(name: String, vp: Vector2, top: bool, up: float, host: Node) -> void :
	var tex: Texture2D = load("res://assets/ui/menu/%s.png" % name)
	if tex == null:
		return
	var k: float = vp.x / tex.get_size().x
	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(k, k)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.position = Vector2(0.0, 0.0 if top else vp.y - tex.get_size().y * k - up)
	host.add_child(sp)






func _badge(at: Vector2, cell: Vector2, k: float, count: int) -> void :
	if count <= 0:
		return
	var tex: Texture2D = load("res://assets/ui/menu/menu_bitbook_badge.png")
	if tex == null:
		return
	var size: Vector2 = tex.get_size() * k * BADGE_FILL




	var corner: Vector2 = at + Vector2(cell.x * 0.5, - cell.y * 0.5)\
	- Vector2(size.x * 0.85, size.y * 0.15)





	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(k, k) * BADGE_FILL
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.position = corner
	sp.z_index = 2
	_root.add_child(sp)











	var scale: float = k * BADGE_FILL
	var box: = Label.new()
	box.text = str(count)
	box.add_theme_font_override("font", _tower._font(BADGE_FONT))
	box.add_theme_font_size_override("font_size", BADGE_FONT)
	box.add_theme_color_override("font_color", Color.WHITE)
	box.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	box.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE



	box.position = corner + BADGE_INK_RECT.position * scale\
	- Vector2(0, BADGE_INK_RECT.size.y * scale * BADGE_TEXT_LIFT)
	box.size = BADGE_INK_RECT.size * scale
	box.z_index = 3
	_root.add_child(box)
	var lbl: Node = box
	if lbl is CanvasItem:
		(lbl as CanvasItem).z_index = 3


func _entry(e: Dictionary, at: Vector2, k: float) -> void :
	var built: bool = str(e["screen"]) != "" and _tower.has_method(str(e["screen"]))



	var plate: Texture2D = load("res://assets/ui/menu/menu_icon_bg.png")
	var cell: = Vector2(PLATE, PLATE) * k * PLATE_FILL
	if plate != null:
		var bg: = Sprite2D.new()
		bg.texture = plate
		bg.centered = false
		bg.scale = Vector2(k, k) * PLATE_FILL
		bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		bg.position = at - cell * 0.5
		bg.modulate = Color.WHITE if built else Color(0.55, 0.6, 0.72, 1.0)
		_root.add_child(bg)

	var tex: Texture2D = load("res://assets/ui/menu/%s.png" % str(e["icon"]))
	if tex != null:
		var sp: = Sprite2D.new()
		sp.texture = tex
		sp.centered = false
		sp.scale = Vector2(k, k) * ICON_FILL
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sp.position = at - Vector2(ICON, ICON) * k * ICON_FILL * 0.5


		sp.modulate = Color.WHITE if built else Color(1, 1, 1, 0.35)
		_root.add_child(sp)





	if str(e["screen"]) == "_open_holonet":
		_badge(at, cell, k, int(_tower._save.holonet_badge))

	var lbl: Node = _tower._text(_root, 




		_tower.loc(str(e["key"]), str(e["label"])), 
		at + Vector2( - GRID_PITCH.x * 0.5 * k, LABEL_DY * k), 
		Color.WHITE if built else Color(1, 1, 1, 0.4), 
		GRID_PITCH.x * k * _tower.TEXT_SCALE / _tower.SCALE, LABEL_FONT)
	if lbl == null:
		pass

	if not built:
		return
	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.position = at - cell * 0.5
	btn.size = cell


	btn.set_meta("menu_tile", str(e["label"]))
	btn.pressed.connect( func() -> void :




		if str(e["screen"]) == "feature_unavailable":
			_tower.feature_unavailable()
			return



		if str(e["screen"]) == "store_unavailable":






			_tower.mission_event("openBank")
			_tower.store_unavailable()
			return




		if str(e["screen"]) == "_open_inventory" and _tower.inventory_locked():
			_tower.refuse_inventory()
			return
		close()



		_tower.hub_push("menu")
		_tower.call(str(e["screen"])))
	_root.add_child(btn)




func _tabs(vp: Vector2, k: float) -> void :













	var names: = ["achievements_box_google", "moregames_box", "settings_box"]
	var kt: float = k * TAB_FILL
	var total: float = TAB.x * kt * names.size()
	var x: float = (vp.x - total) * 0.5
	for n in names:
		var tex: Texture2D = load("res://assets/ui/menu/%s.png" % n)
		if tex == null:
			continue






		var live: bool = n == "settings_box"
		var secret: bool = n == SECRET_TAB
		var sp: = Sprite2D.new()
		sp.texture = tex
		sp.centered = false
		sp.scale = Vector2(kt, kt)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sp.position = Vector2(x, TAB_Y * k)

		_root.add_child(sp)
		if live:
			var b: = Button.new()
			b.flat = true
			b.focus_mode = Control.FOCUS_NONE
			b.position = sp.position
			b.size = TAB * kt
			b.set_meta("menu_tab", n)
			b.pressed.connect( func() -> void :
				close()
				_tower.hub_push("menu")
				_tower._open_settings())
			_root.add_child(b)





		elif secret:
			var b2: = Button.new()
			b2.flat = true
			b2.focus_mode = Control.FOCUS_NONE
			b2.position = sp.position
			b2.size = TAB * kt
			b2.set_meta("menu_secret", n)
			b2.pressed.connect(_secret_tap)
			_root.add_child(b2)
		x += TAB.x * kt









func _secret_tap() -> void :




	var need: int = SECRET_ONE_TAP if Settings.experimental_any_non_default() else SECRET_TAPS
	var now: float = float(Time.get_ticks_msec()) / 1000.0
	if now - _secret_last > SECRET_WINDOW:
		_secret_count = 0
	_secret_last = now
	_secret_count += 1
	if _secret_count < need:
		return
	_secret_count = 0


	close()
	_tower.hub_push("menu")
	_tower.open_experimental()


func close() -> void :
	closed.emit()
	queue_free()
