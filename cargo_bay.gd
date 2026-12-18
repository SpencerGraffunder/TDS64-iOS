extends CanvasLayer
class_name CargoBayView




















signal closed

const CRATE: = Vector2(144, 156)
const SHELF: = Vector2(590, 48)
const PER_SHELF: = 4
const LABEL_FONT: = 22



const EMPTY_FONT: = 48

const EMPTY_INK: = 0.72

const ROW_GAP: = 26.0
const TOP: = 130.0





const WINDOW: = Vector2(628, 772)
const WINDOW_TOP_DROP: = 21.0

const SHELF_FILL: = 0.94








const OFFICER_DELAY: = 0.075
const OFFICER_AT: = Vector2(10.0, 25.0)

const BAND: = Vector2(590, 152)









const BUBBLE_BOX: = Rect2(118, 152.0 * 0.5 - 29.0, 375, 72)
const BUBBLE_FONT: = 26

const BUBBLE_LINE: = 24.0



const INFO_INSET: = 10.0




const EMPTY_BOX: = Vector2(580, 72)
const EMPTY_DROP: = 36.0

const SHELVES: = 3








const OPEN_DELAY: = 0.075

var _tower: Node
var _u: = 1.0
var _root: Control
var _list: VBoxContainer

var _empty_label: Node2D

var _frame: = Rect2()

var _opening: = false

var _crate_scale: = 1.0





var split_side: = 0

func open(tower: Node) -> void :
	_tower = tower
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





	_tower._title_bar(bg_root, _tower.loc("kCargoBayTitle", "Cargo Bay"), split_side)


	var win: Vector2 = WINDOW * _u
	var at: Vector2 = ((vp - win) * 0.5).round()
	var wtex: Texture2D = load("res://assets/ui/cargo/cargo_bay_window.png")
	if wtex != null:
		var sp: = Sprite2D.new()
		sp.texture = wtex
		sp.centered = false
		sp.scale = Vector2(_u, _u)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sp.position = at
		_root.add_child(sp)
	var ttex: Texture2D = load("res://assets/ui/cargo/cargo_bay_window_top.png")
	if ttex != null:
		var tsize: Vector2 = ttex.get_size() * _u
		var tsp: = Sprite2D.new()
		tsp.texture = ttex
		tsp.centered = false
		tsp.scale = Vector2(_u, _u)
		tsp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


		tsp.position = (at + Vector2((win.x - tsize.x) * 0.5, WINDOW_TOP_DROP * _u)).round()
		_root.add_child(tsp)





	var band_at: Vector2 = at + Vector2((win.x - BAND.x * _u) * 0.5, WINDOW_TOP_DROP * _u)
	var band: Vector2 = BAND * _u



	var off: = Anim.new()
	if off.play("cargo", "cb_officer", OFFICER_DELAY, _u):
		off.position = (band_at + Vector2(OFFICER_AT.x * _u, 
			band.y - OFFICER_AT.y * _u - off.frame_size().y * _u)).round()
		_root.add_child(off)


	var line: String = _tower.loc(
		"kCargoBayWorkerMessage_GotItems" if not (_tower._save.cargo as Array).is_empty()
		else "kCargoBayWorkerMessage_NoItems", "")
	if line != "":
		var bw: float = BUBBLE_BOX.size.x * _u * _tower.TEXT_SCALE / _tower.SCALE
		var lines: PackedStringArray = _tower.wrap_lines(line, BUBBLE_FONT, bw)
		var block: float = float(lines.size()) * BUBBLE_LINE
		var top: float = band.y - (BUBBLE_BOX.position.y + BUBBLE_BOX.size.y) * _u\
		+ (BUBBLE_BOX.size.y * _u - block * _u) * 0.5
		for n in lines.size():
			_tower._text(_root, lines[n], 
				band_at + Vector2(BUBBLE_BOX.position.x * _u, top + float(n) * BUBBLE_LINE * _u), 
				Color.WHITE, bw, BUBBLE_FONT)


	var itex: Texture2D = load("res://assets/ui/cargo/info_bttn.png")
	if itex != null:
		var isp: = Sprite2D.new()
		isp.texture = itex
		isp.centered = false
		isp.scale = Vector2(_u, _u)
		isp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var isz: Vector2 = itex.get_size() * _u
		isp.position = (band_at + Vector2(band.x - INFO_INSET * _u - isz.x, 
			(band.y - isz.y) * 0.5)).round()
		_root.add_child(isp)

		var ibtn: = Button.new()
		ibtn.flat = true
		ibtn.position = isp.position
		ibtn.size = isz
		ibtn.focus_mode = Control.FOCUS_NONE


		ibtn.pressed.connect( func() -> void :
			Sound.play("cargoBayInfo")
			_tower.open_help("CargoBay"))
		_root.add_child(ibtn)


	_frame = Rect2(at, win)
	_list = StockingView.make_scroller(_root, 
		at + Vector2(0, (WINDOW_TOP_DROP + ttex.get_size().y if ttex != null else TOP) * _u), 
		Vector2(win.x, win.y - (WINDOW_TOP_DROP + 40.0) * _u
			- (ttex.get_size().y * _u if ttex != null else 0.0)), int(ROW_GAP * _u))
	_fill()






func _fill() -> void :
	for c in _list.get_children():
		c.queue_free()
	if _empty_label != null and is_instance_valid(_empty_label):
		_empty_label.queue_free()
	_empty_label = null
	var vp: Vector2 = _tower.ui_vp()
	var queue: Array = _tower._save.cargo
	if queue.is_empty():










		var empty_w: float = EMPTY_BOX.x * _u * _tower.TEXT_SCALE / _tower.SCALE




		var box_top: float = (WINDOW.y + BAND.y) * 0.5 + EMPTY_DROP - EMPTY_BOX.y

		var y_top: float = box_top + (EMPTY_BOX.y - float(EMPTY_FONT) * EMPTY_INK) * 0.5
		_empty_label = _tower._text(_root, 
			_tower.loc("kCargoBayNoShipmentsMessage", "NO SHIPMENTS AVAILABLE"), 
			_frame.position + Vector2((WINDOW.x * 0.5 - EMPTY_BOX.x * 0.5) * _u, y_top * _u), 
			Color.WHITE, empty_w, EMPTY_FONT)



	var k: float = _frame.size.x * SHELF_FILL / SHELF.x
	_crate_scale = k





	var rows: int = maxi(SHELVES, int(ceil(float(queue.size()) / float(PER_SHELF))))
	for r in rows:
		var shelf: = Control.new()
		shelf.custom_minimum_size = Vector2(_frame.size.x, (CRATE.y + SHELF.y) * k)
		shelf.mouse_filter = Control.MOUSE_FILTER_PASS
		_list.add_child(shelf)
		var x0: float = (_frame.size.x - SHELF.x * k) * 0.5
		var shelf_tex: Texture2D = load("res://assets/ui/cargo/cargo_shelf_bg.png")
		if shelf_tex != null:
			var sp: = Sprite2D.new()
			sp.texture = shelf_tex
			sp.centered = false
			sp.scale = Vector2(k, k)
			sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			sp.position = Vector2(x0, CRATE.y * k)
			shelf.add_child(sp)
		for i in PER_SHELF:
			var idx: int = r * PER_SHELF + i
			if idx >= queue.size():
				break
			_crate(shelf, queue[idx], idx, 
				x0 + (SHELF.x / float(PER_SHELF)) * (float(i) + 0.5) * k, k)

	Press.wire_all(self)


func _crate(parent: Control, reward: Dictionary, idx: int, cx: float, k: float) -> void :
	var size: = CRATE * k
	var name: = str(reward.get("crate", Reward.crate_of(reward)))
	var tex: Texture2D = load("res://assets/ui/cargo/cargo_crate_%s.png" % name)
	if tex == null:
		tex = load("res://assets/ui/cargo/cargo_crate_credits.png")
	if tex != null:
		var sp: = Sprite2D.new()
		sp.texture = tex
		sp.centered = false
		sp.scale = Vector2(k, k)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sp.position = Vector2(cx - size.x * 0.5, 0)
		parent.add_child(sp)

	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.position = Vector2(cx - size.x * 0.5, 0)
	btn.size = size
	btn.set_meta("crate", idx)
	btn.pressed.connect( func() -> void : _open(idx))
	parent.add_child(btn)











func _open(idx: int) -> void :
	var queue: Array = _tower._save.cargo
	if idx < 0 or idx >= queue.size():
		return
	if _opening:
		return
	var reward: Dictionary = queue[idx]






	Sound.play("touchCargo")

	var lid: = Anim.new()
	var on: bool = lid.play("cargo", "salDroid" if _is_salvage(reward) else "co_anti_ani_0", 
		OPEN_DELAY, _crate_scale, false)
	if on:
		var host: Control = _crate_node(idx)
		if host != null:
			_opening = true
			_set_shelf_enabled(false)

			lid.z_index = 4
			host.add_child(lid)
			lid.finished.connect( func() -> void : _grant(idx))
			return
		lid.queue_free()


	_grant(idx)





func _is_salvage(reward: Dictionary) -> bool:
	return str(reward.get("crate", "")).begins_with("salvage")


func _crate_node(idx: int) -> Control:
	for shelf in _list.get_children():
		for c in (shelf as Node).get_children():
			if c is Button and int((c as Button).get_meta("crate", -1)) == idx:
				return c
	return null



func _set_shelf_enabled(on: bool) -> void :
	for shelf in _list.get_children():
		for c in (shelf as Node).get_children():
			if c is Button:
				(c as Button).disabled = not on


func _grant(idx: int) -> void :
	_opening = false
	var queue: Array = _tower._save.cargo
	if idx < 0 or idx >= queue.size():
		_fill()
		return
	var reward: Dictionary = queue[idx]

















	if Reward.kind_of(reward) == Reward.Kind.VIP\
	and (_tower._save.vips as Array).size() >= _tower.VIP_LOBBY_MAX:
		if _is_salvage(reward):
			reward.erase("crate")
			_tower._dirty = true
		_fill()
		var pair: Array = str(_tower.loc("k,continue", ",CONTINUE")).split(",")
		var full: ConfirmDialog = preload("res://confirm_dialog.gd").new()
		full.open(_tower, Vip.lobby_full_title(_tower), Vip.lobby_full_lines(_tower), 
			str(pair[1]) if pair.size() > 1 else "CONTINUE", "")
		return
	if Reward.kind_of(reward) == Reward.Kind.BITIZEN:
		var row: = Uniques.by_seed(Reward._id(reward))
		if not row.is_empty() and Uniques.can_own(row) and not Uniques.is_owned(row, 
				_tower._save.unlocked, _tower._save.costumes, _tower._save.races):
			_tower.play_crate_scene(Reward._id(reward))
			return
	var said: = Reward.apply(_tower, reward)
	queue.remove_at(idx)
	_tower._dirty = true
	_fill()
















	var d: RewardDialog = preload("res://reward_dialog.gd").new()
	d.open(_tower, reward, said)


func close_view() -> void :
	closed.emit()
	queue_free()
