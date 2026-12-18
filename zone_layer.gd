extends CanvasLayer
class_name ZoneLayer






































signal chosen(type: int)




const U_RATIO: = 4.0

const PLATE: = Vector2(208, 92)

const CREST_W: = 60.0
const COL_PITCH: = 230.0
const ROW_PITCH: = 109.0




const PANEL: = Vector2(560, 780)



const FF_MARGINS: = Vector2(40, 72)
const POPUP_MARGINS: = Vector2(24, 100)

const TITLE_Y: = 34.0
const CONFIRM_TITLE_Y: = 46.0

const TITLE_DARK: = Color8(36, 43, 74)
const GRID_TOP: = 420.0
const SPECIFIC_Y: = 289.0
const SPECIFIC: = Vector2(446, 116)
const SPECIFIC_TEXT_Y: = 48.0





const TUT_LOCKED_TINT: = Color8(64, 64, 64)
const TUT_LOCKED_SPECIFIC_TINT: = Color8(96, 96, 96)



const CONFIRM: = Vector2(528, 474)






const CONFIRM_BODY_Y: = 216.0
const CONFIRM_LINE_H: = 36.0
const CONFIRM_BODY_FONT: = 56




const CONFIRM_TITLE_FONT: = 72
const CONFIRM_BUTTON_FONT: = 47



const CONFIRM_LABEL_Y: = 35.0
const CONFIRM_BUTTON: = Vector2(230, 90)



const CONFIRM_BUTTON_GAP: = 6.0
const CONFIRM_BUTTON_X: = (528.0 - (230.0 * 2.0 + 6.0)) * 0.5
const CONFIRM_BOX_BOTTOM: = 450.0
const CONFIRM_BUTTON_Y: = CONFIRM_BOX_BOTTOM - 90.0 * 0.5






const STAT: = Vector2(454, 170)
const STAT_Y: = 85.0
const STAT_TITLE_Y: = 107.0



const STAT_BASELINE: = 192.2
const STAT_LABEL_Y: = 207.0









const STAT_BAR_W: = 24.9

const STAT_BAR_PITCH: = 70.0


const STAT_SPAN: = 485.3
const STAT_BAR_MAX: = 61.0




const STAT_BAR_MIN: = 1.2
const STAT_FONT: = 32
const STAT_TITLE_FONT: = 36
const STAT_LABELS: = [
	{"type": 0, "short": "FOOD"}, 
	{"type": 1, "short": "SERV."}, 
	{"type": 2, "short": "REC."}, 
	{"type": 3, "short": "RET."}, 
	{"type": 5, "short": "RES."}, 
	{"type": 4, "short": "IMP."}, 
]






const GRID: = [
	{"type": 0, "label": "FOOD", "key": "kFOOD"}, 
	{"type": 1, "label": "SERVICE", "key": "kSERVICE"}, 
	{"type": 2, "label": "RECREATION", "key": "kRECREATION"}, 
	{"type": 3, "label": "RETAIL", "key": "kRETAIL"}, 





	{"type": 5, "label": "RESIDENTIAL", "key": "kRESIDENTIAL"}, 
	{"type": 4, "label": "IMPERIAL", "key": "kCREATIVE"}, 
]














const CONFIRM_SHADE: = Color(0, 0, 0, 0.55)

const FLY_SECONDS: = 0.28

const SPLIT_SECONDS: = 0.13


const HALO_PAD: = 12.0
const HALO_SOFT: = 18



const FF_RADIUS: = 18
const POPUP_RADIUS: = 16

const FF_CANVAS: = Vector2(560, 780)
const POPUP_CANVAS: = Vector2(528, 474)
const FF_BOX: = Rect2(23, 16, 514, 750)
const POPUP_BOX: = Rect2(16, 15, 502, 436)
const FF_EDGE: = Color(0.231, 0.592, 0.886, 0.68)
const POPUP_EDGE: = Color(0.702, 0.827, 0.992, 0.68)

const TITLE_FONT: = 40
const PLATE_FONT: = 39
const BODY_FONT: = 36

var _tower: Node
var _u: = 1.0
var _root: Control
var _confirm: Control
var _pending: = -1
var _price: = 0
var _confirm_layer: CanvasLayer
var _glow: Sprite2D
static var _halos: = {}










func open(tower: Node, price: int, imperial_unlocked: bool, 
		counts: Dictionary, tut_filter: = -1) -> void :
	_tower = tower
	_u = tower.ui_u()
	_price = price



	layer = 20



	var vp: Vector2 = tower.ui_vp()
	var bg_root: = Control.new()
	tower.fit_screen_bg(bg_root)
	add_child(bg_root)
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.size = vp
	_root.position = tower.ui_origin()
	add_child(_root)

	GlowBackground.make(bg_root, tower)

	var panel: = _panel(PANEL, (vp - PANEL * _u) * 0.5, "ff_dialog", FF_MARGINS, FF_EDGE, 
		FF_BOX, FF_RADIUS, FF_CANVAS)
	_root.add_child(panel)

	_label(panel, _tower.loc("kSelectLevelType", "Select Level Type"), 
		Vector2(0, TITLE_Y), PANEL.x, TITLE_FONT, TITLE_DARK)
	_add_level_count(panel, counts, imperial_unlocked)









	var spec: = _plate(panel, "category_build_specific", SPECIFIC, 
		Vector2((PANEL.x - SPECIFIC.x) * 0.5, SPECIFIC_Y))


	if tut_filter < 0:
		spec.pressed.connect(_open_specific)
	else:
		spec.disabled = true
		_tint_plate(spec, TUT_LOCKED_SPECIFIC_TINT)


	_label(spec, _tower.loc("kCHOOSESPECIFICLVL", "CHOOSE SPECIFIC LEVEL"), 
		Vector2(0, SPECIFIC_TEXT_Y), SPECIFIC.x, PLATE_FONT, 
		Color.WHITE)

	var grid_x: float = (PANEL.x - (COL_PITCH + PLATE.x)) * 0.5
	for i in GRID.size():
		var cell: Dictionary = GRID[i]
		var type_id: int = cell["type"]
		var locked: bool = type_id == BuildRules.Type.IMPERIAL and not imperial_unlocked
		var art: = "category_build_4_locked" if locked else "category_build_%d" % type_id
		var at: = Vector2(grid_x + (i % 2) * COL_PITCH, GRID_TOP + (i / 2) * ROW_PITCH)
		var btn: = _plate(panel, art, PLATE, at)



		btn.set_meta("cat_type", type_id)









		var tut_dead: bool = tut_filter >= 0 and type_id != tut_filter
		var live: bool = not locked and not tut_dead
		btn.disabled = not live
















		if tut_dead:
			_tint_plate(btn, TUT_LOCKED_TINT)
		elif live:
			btn.pressed.connect(_ask.bind(type_id))








		if not locked:




			var inset: float = CREST_W if type_id == BuildRules.Type.IMPERIAL else 0.0
			_label(btn, _tower.loc(str(cell.get("key", "")), str(cell["label"])), 
				Vector2(inset, 34), PLATE.x - inset, PLATE_FONT, 
				_tower.HEADER_TEXT_BY_TYPE.get(type_id, Color.WHITE))












func _add_level_count(panel: Control, counts: Dictionary, imperial_unlocked: bool) -> void :
	var art: = Sprite2D.new()
	art.texture = load("res://assets/ui/zone/category_stat_bg.png")
	if art.texture == null:
		return
	art.centered = false
	art.scale = Vector2(_u, _u)
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art.position = Vector2((PANEL.x - STAT.x) * 0.5, STAT_Y) * _u
	panel.add_child(art)
	_label(panel, _tower.loc("kLevelCount", "LEVEL COUNT"), 
		Vector2(0, STAT_TITLE_Y), PANEL.x, STAT_TITLE_FONT, Color.WHITE)

	var most: = 1
	for t in counts:
		most = maxi(most, int(counts[t]))















	var shown: Array = STAT_LABELS.filter( func(r: Dictionary) -> bool:
		return int(r["type"]) != BuildRules.Type.IMPERIAL or imperial_unlocked)
	var n_cols: int = shown.size()

	panel.set_meta("stat_cols", n_cols)
	for i in n_cols:
		var cx: float = PANEL.x * 0.5\
		+ STAT_SPAN * (float(i + 1) / float(n_cols + 1) - 0.5)
		var type_id: int = shown[i]["type"]
		var col: Color = _tower.HEADER_TEXT_BY_TYPE.get(type_id, Color.WHITE)
		var n: int = int(counts.get(type_id, 0))
		var h: float = maxf(STAT_BAR_MIN, STAT_BAR_MAX * float(n) / float(most))
		var bar: = ColorRect.new()
		bar.color = col
		bar.size = Vector2(STAT_BAR_W, h) * _u
		bar.position = Vector2(cx - STAT_BAR_W * 0.5, STAT_BASELINE - h) * _u
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.add_child(bar)
		_label(panel, str(shown[i]["short"]), 
			Vector2(cx - STAT_BAR_PITCH * 0.5, STAT_LABEL_Y), 
			STAT_BAR_PITCH, STAT_FONT, col)










func _ask(type_id: int) -> void :
	if _confirm != null and is_instance_valid(_confirm):
		return











	if not _tower.can_build_type(type_id):
		_tower.notice_no_levels()
		return
	_pending = type_id


	var vp: Vector2 = _tower.get_viewport_rect().size

	_confirm_layer = CanvasLayer.new()
	_confirm_layer.layer = 40



	_tower.add_child(_confirm_layer)
	var croot: = Control.new()
	croot.size = vp
	_confirm_layer.add_child(croot)

	var shade: = ColorRect.new()
	shade.color = CONFIRM_SHADE
	shade.size = vp
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	croot.add_child(shade)





	var glow: Texture2D = load("res://assets/ui/dialog/popup_box_glow.png")
	if glow != null:
		_glow = Sprite2D.new()
		_glow.texture = glow
		_glow.centered = true
		_glow.scale = Vector2(_u, 0.0)
		_glow.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_glow.position = vp * 0.5
		croot.add_child(_glow)
		var split: = create_tween()
		split.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		split.tween_property(_glow, "scale:y", _u, SPLIT_SECONDS)

	var home: Vector2 = ((vp - CONFIRM * _u) * 0.5).round()
	_confirm = _panel(CONFIRM, home, "popup_box", POPUP_MARGINS, POPUP_EDGE, POPUP_BOX, 
		POPUP_RADIUS, POPUP_CANVAS)
	croot.add_child(_confirm)
	_confirm.position.x = vp.x
	var fly: = create_tween()
	fly.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	fly.tween_property(_confirm, "position:x", home.x, FLY_SECONDS)
	_label(_confirm, _tower.loc("kNewLevel", "New Level"), 
		Vector2(0, CONFIRM_TITLE_Y), CONFIRM.x, CONFIRM_TITLE_FONT, 
		Color.WHITE)







	var ask: String = _tower.loc("kBuildNewFloorCoins?", "Build a new level at a cost of %s Credits?")\
	%_tower._commas(_price)
	var cut: int = ask.rfind(" ", ask.length() - 12)
	_label(_confirm, ask.substr(0, cut) if cut > 0 else ask, 
		Vector2(0, CONFIRM_BODY_Y), CONFIRM.x, CONFIRM_BODY_FONT, Color.WHITE)
	if cut > 0:
		_label(_confirm, ask.substr(cut + 1), 
			Vector2(0, CONFIRM_BODY_Y + CONFIRM_LINE_H), CONFIRM.x, CONFIRM_BODY_FONT, 
			Color.WHITE)









	var gap: float = CONFIRM_BUTTON_GAP
	var no: = _plate(_confirm, "dialog_accept_button", CONFIRM_BUTTON, 
		Vector2(CONFIRM_BUTTON_X, CONFIRM_BUTTON_Y))
	_label(no, "NO", Vector2(0, CONFIRM_LABEL_Y), CONFIRM_BUTTON.x, CONFIRM_BUTTON_FONT, 
		Color.WHITE)
	no.pressed.connect(_dismiss_confirm.bind(false))

	var yes: = _plate(_confirm, "dialog_standard_button", CONFIRM_BUTTON, 
		Vector2(CONFIRM_BUTTON_X + CONFIRM_BUTTON.x + gap, CONFIRM_BUTTON_Y))
	_label(yes, "YES", Vector2(0, CONFIRM_LABEL_Y), CONFIRM_BUTTON.x, CONFIRM_BUTTON_FONT, 
		Color.WHITE)
	yes.pressed.connect(_dismiss_confirm.bind(true))




func _dismiss_confirm(accepted: bool) -> void :
	if _confirm == null or not is_instance_valid(_confirm):
		return
	var panel: = _confirm
	var layer: = _confirm_layer
	_confirm = null
	_confirm_layer = null
	var t: = _pending
	_pending = -1

	var vp: Vector2 = _tower.ui_vp()
	if _glow != null and is_instance_valid(_glow):
		var shut: = create_tween()
		shut.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
		shut.tween_property(_glow, "scale:y", 0.0, SPLIT_SECONDS)
	_glow = null

	var out: = create_tween()
	out.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	out.tween_property(panel, "position:x", - CONFIRM.x * _u, FLY_SECONDS)
	out.tween_callback( func() -> void :
		if is_instance_valid(layer):
			layer.queue_free()
		if accepted:
			close(false)
			chosen.emit(t))


func close(_was_cancelled: bool) -> void :

	if _confirm_layer != null and is_instance_valid(_confirm_layer):
		_confirm_layer.queue_free()
		_confirm_layer = null
		_confirm = null
	queue_free()











func _panel(size_art: Vector2, at: Vector2, frame: String, margins: Vector2, 
		edge: = Color.TRANSPARENT, box: = Rect2(), radius: = 16, 
		canvas: = Vector2.ZERO) -> Control:
	var wrap: = Control.new()
	wrap.position = at.round()
	wrap.size = size_art * _u
	wrap.mouse_filter = Control.MOUSE_FILTER_STOP



	if edge.a > 0.0:
		var halo: = NinePatchRect.new()
		halo.texture = _halo_texture(radius)


		var m: int = HALO_SOFT + radius
		halo.patch_margin_left = m
		halo.patch_margin_right = m
		halo.patch_margin_top = m
		halo.patch_margin_bottom = m
		halo.modulate = edge





		var vis: Rect2 = box if box.size.x > 0.0 else Rect2(Vector2.ZERO, size_art)








		var stretch: Vector2 = size_art - (canvas if canvas.x > 0.0 else size_art)
		halo.position = (vis.position - Vector2(HALO_PAD, HALO_PAD)) * _u
		halo.size = vis.size + stretch + Vector2(HALO_PAD, HALO_PAD) * 2.0
		halo.scale = Vector2(_u, _u)
		halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		wrap.add_child(halo)

	var np: = NinePatchRect.new()
	np.texture = load("res://assets/ui/dialog/%s.png" % frame)
	np.patch_margin_left = int(margins.x)
	np.patch_margin_right = int(margins.x)
	np.patch_margin_top = int(margins.y)
	np.patch_margin_bottom = int(margins.x)
	np.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST





	np.size = size_art
	np.scale = Vector2(_u, _u)
	np.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrap.add_child(np)
	return wrap






static func _halo_texture(radius: int) -> Texture2D:
	if _halos.has(radius):
		return _halos[radius]



	var m: int = HALO_SOFT + radius
	var n: int = m * 2 + 4
	var lo: = float(m)
	var hi: = float(n - m)
	var img: = Image.create(n, n, false, Image.FORMAT_RGBA8)
	for y in n:
		for x in n:


			var c: = Vector2(clampf(float(x), lo, hi), clampf(float(y), lo, hi))
			var d: float = (Vector2(float(x), float(y)) - c).length() - float(radius)
			var a: float = clampf(1.0 - d / float(HALO_SOFT), 0.0, 1.0)
			img.set_pixel(x, y, Color(1, 1, 1, a * a))
	_halos[radius] = ImageTexture.create_from_image(img)
	return _halos[radius]






func _open_specific() -> void :
	if _tower == null:
		return
	_tower._open_architect()


func _plate(parent: Node, art: String, size_art: Vector2, at: Vector2) -> Button:
	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.position = (at * _u).round()
	btn.size = size_art * _u
	parent.add_child(btn)



	var tex: Texture2D = null
	for dir in ["zone", "dialog"]:
		var path: = "res://assets/ui/%s/%s.png" % [dir, art]
		if ResourceLoader.exists(path):
			tex = load(path)
			break
	if tex != null:
		var sp: = Sprite2D.new()
		sp.texture = tex
		sp.centered = false
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST



		var s: Vector2 = tex.get_size()
		sp.scale = Vector2(_u, _u)
		sp.position = (size_art - s) * 0.5 * _u
		btn.add_child(sp)
	return btn












func _tint_plate(btn: Control, tint: Color) -> void :
	for c in btn.get_children():
		if c is Sprite2D:
			(c as Sprite2D).modulate = tint


func _label(parent: Node, text: String, at_art: Vector2, centre_art: float, size: int, 
		col: Color) -> void :
	_tower._text(parent, text, at_art * _u, col, 
		centre_art * _u * _tower.TEXT_SCALE / _tower.SCALE, size)
