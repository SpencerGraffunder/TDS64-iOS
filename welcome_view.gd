extends CanvasLayer
class_name WelcomeView































signal closed

const WINDOW_W: = 867.0
const WINDOW_H: = 960.0





const EMPEROR_DELAY: = 0.075
const EMPEROR_RAISE: = 2.0
const PLATE_Y: = 0.44









const TITLE_FONT: = 44
const BODY_FONT: = 42





const TOTAL_FONT: = 40


const COIN_GAP: = 12.0






















const PLATE_ART: = Vector2(544, 422)
const TITLE_BOX: = Rect2(54, 32, 435, 60)
const BODY_BOX: = Rect2(54, 121, 435, 168)
const CREDITS_BOX: = Rect2(54, 289, 435, 68)

const CONTINUE_LABEL_BOX: = Rect2(10, 20, 260, 60)




const BODY_LINE: = 42.0

const TYPE_CHARS_PER_SEC: = 30.0


const BUBBLE_GAP: = 8.0








const PLATE_TAIL_DEAD: = 26.0

var _tower: Node
var _root: Control




var _receipt: Array[Node] = []


var _typed: Array = []
var _type_t: = 0.0
var _typing: = false

var _continue: Button = null


var _skip_hit: Button = null


var _emperor: Node = null








const CONTINUE_GAP: = 24.0


const CONTINUE_FROM_BOTTOM: = 0.2











const DIALOG_SCALE: = 1.2



func _fs(size: int) -> int:
	return int(roundf(float(size) * DIALOG_SCALE))


func open(tower: Node, coins_earned: int) -> void :
	_tower = tower
	layer = 30
	tower.add_child(self)




	var vp: Vector2 = tower.ui_vp()
	var bg_root: = Control.new()
	tower.fit_screen_bg(bg_root)
	add_child(bg_root)
	_root = Control.new()
	_root.size = vp
	_root.position = tower.ui_origin()
	add_child(_root)





	var shade: = ColorRect.new()
	shade.color = Color(0.02, 0.03, 0.08, 1.0)
	shade.size = vp














	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg_root.add_child(shade)
	Starfield.make(bg_root, _tower)



















	var k_win: float = vp.y / WINDOW_H
	var win_origin: = Vector2((vp.x - WINDOW_W * k_win) * 0.5, 0.0)
	_frame("welcome_window", win_origin, k_win)
	_frame("welcome_troopers", win_origin, k_win)






	var k: float = vp.x / WINDOW_W * DIALOG_SCALE



	var plate_mid: = Vector2(vp.x * 0.5, win_origin.y + WINDOW_H * k_win * PLATE_Y)





	var emperor: = Anim.new()
	var turning: bool = emperor.play("welcome", "emp_chair_turn", EMPEROR_DELAY, k_win, false)
	if turning:
		var win_mid: = win_origin + Vector2(WINDOW_W, WINDOW_H) * k_win * 0.5
		emperor.position = (win_mid - emperor.frame_size() * k_win * 0.5
			- Vector2(0, EMPEROR_RAISE * k_win)).round()
		_root.add_child(emperor)
		emperor.finished.connect(_show_receipt)

		_emperor = emperor
	var before: int = _root.get_child_count()

	var plate: Texture2D = _load("wbd_popup_box")
	var plate_size: = Vector2.ZERO
	if plate != null:
		plate_size = plate.get_size() * k









		var foot: float = plate_mid.y + plate_size.y * 0.5
		if turning:



			foot = minf(foot, emperor.position.y - BUBBLE_GAP * k + PLATE_TAIL_DEAD * k)
		foot = maxf(foot, win_origin.y + plate_size.y + BUBBLE_GAP * k)
		plate_mid.y = foot - plate_size.y * 0.5
		_frame("wbd_popup_box", plate_mid - plate_size * 0.5, k)





	var box_w: float = plate_size.x if plate_size.x > 0.0 else vp.x * 0.8

	var plate_tl: Vector2 = plate_mid - plate_size * 0.5
	var art: float = plate_size.x / PLATE_ART.x


	var t_box: = Rect2(plate_tl + TITLE_BOX.position * art, TITLE_BOX.size * art)
	var t_w: float = t_box.size.x * _tower.TEXT_SCALE / _tower.SCALE
	_tower._text(_root, _tower.loc("kWelcomeBackYouEarnedSTitle", "Where've You Been?!"), 
		Vector2(t_box.position.x, t_box.position.y + (t_box.size.y - float(_fs(TITLE_FONT))) * 0.5), 
		Color.WHITE, t_w, _fs(TITLE_FONT))

	var body: String = _tower.loc("kWelcomeBackYouEarnedS", 
		"Behold! While you were away, the Death Star has earned...")









	var b_box: = Rect2(plate_tl + BODY_BOX.position * art, BODY_BOX.size * art)
	var b_w: float = b_box.size.x * _tower.TEXT_SCALE / _tower.SCALE
	var lines: Array = ConfirmDialog.wrap_to(body, b_w, _fs(BODY_FONT), _tower)


	var block: float = maxf(0.0, float(lines.size() - 1)) * BODY_LINE * art + float(_fs(BODY_FONT))
	var y: float = b_box.position.y + (b_box.size.y - block) * 0.5
	for line in lines:
		var node: Node2D = _tower._text(_root, str(line), Vector2(b_box.position.x, y), 
			Color(0.86, 0.9, 1.0), b_w, _fs(BODY_FONT))







		var parts: Array = []
		for c_any in node.get_children():
			var l: = c_any as Label
			if l != null:
				parts.append(l.text)
		_typed.append({"node": node, "parts": parts})
		y += BODY_LINE * art


	var c_box: = Rect2(plate_tl + CREDITS_BOX.position * art, CREDITS_BOX.size * art)
	_total(coins_earned, plate_mid, box_w, 
		c_box.position.y + (c_box.size.y - float(_fs(TOTAL_FONT))) * 0.5, k)




	for i in range(before, _root.get_child_count()):
		var n: Node = _root.get_child(i)
		_receipt.append(n)
		if turning and n is CanvasItem:
			(n as CanvasItem).visible = false
	if not turning:
		_show_receipt()












	var btn_tex: Texture2D = load("res://assets/ui/dialog/dialog_large_button.png")
	var btn_size: = Vector2(280, 90) * art





	var vp_h: float = _tower.ui_vp().y
	var btn_y: float = vp_h * (1.0 - CONTINUE_FROM_BOTTOM) - btn_size.y * 0.5
	var btn_at: = Vector2(plate_mid.x - btn_size.x * 0.5, 
		maxf(btn_y, plate_tl.y + plate_size.y + CONTINUE_GAP * art))
	_continue = Button.new()
	_continue.flat = true
	_continue.focus_mode = Control.FOCUS_NONE
	_continue.position = btn_at
	_continue.size = btn_size
	_continue.modulate = Color(1, 1, 1, 0)
	_continue.pressed.connect(close_view)
	_root.add_child(_continue)
	if btn_tex != null:
		var bsp: = Sprite2D.new()
		bsp.texture = btn_tex
		bsp.centered = false
		bsp.scale = btn_size / btn_tex.get_size()
		bsp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_continue.add_child(bsp)
	var lab: = Rect2(CONTINUE_LABEL_BOX.position * art, CONTINUE_LABEL_BOX.size * art)
	_tower._text(_continue, _tower.loc("kTContinue", "CONTINUE"), 
		Vector2(lab.position.x, lab.position.y + (lab.size.y - float(_fs(BODY_FONT))) * 0.5), 
		Color.WHITE, lab.size.x * _tower.TEXT_SCALE / _tower.SCALE, _fs(BODY_FONT))
	_receipt.append(_continue)
	if turning:
		_continue.visible = false










	var born: Array = _tower._welcome_birthdays
	if born.size() >= 2:
		for n in _birthday_list(born, int(_tower._welcome_birthday_bux), plate_mid.x, box_w, 
				btn_at.y - CONTINUE_GAP * art, art, k):
			_receipt.append(n)
			if turning:
				(n as CanvasItem).visible = false





	var hit: = Button.new()
	hit.flat = true
	hit.focus_mode = Control.FOCUS_NONE
	hit.size = vp
	hit.pressed.connect(skip_typing)
	_skip_hit = hit
	_root.add_child(hit)

	_root.move_child(hit, 0)




func _total(amount: int, plate_mid: Vector2, box_w: float, y: float, k: float) -> void :




	var n: String = _tower._commas(amount) if _tower.has_method("_commas") else str(amount)
	var label: String = _tower.loc("kD coin", "%d Credits").replace("%d", n)






	var font: int = _tower.fit_font(label, _fs(TOTAL_FONT), 
		box_w * _tower.TEXT_SCALE / _tower.SCALE)
	var text_px: float = _tower._text_width(label, font) * _tower.SCALE / _tower.TEXT_SCALE
	var icon: Texture2D = _load("wbd_coins")
	var icon_w: float = (icon.get_size().x * k) if icon != null else 0.0
	var group: float = icon_w + (COIN_GAP * k if icon != null else 0.0) + text_px
	var x0: float = plate_mid.x - group * 0.5
	if icon != null:
		var sp: = Sprite2D.new()
		sp.texture = icon
		sp.centered = false
		sp.scale = Vector2(k, k)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST















		var ink_h: float = float(font) * 0.75
		sp.position = Vector2(x0, y + (ink_h - icon.get_size().y * k) * 0.5)
		_root.add_child(sp)
	_tower._text(_root, label, Vector2(x0 + icon_w + COIN_GAP * k, y), Color(1.0, 0.95, 0.35), 
		0.0, font)



const BIRTHDAY_NAMED: = 3

const BIRTHDAY_LINE: = BODY_LINE






func _birthday_list(born: Array, each: int, mid_x: float, box_w: float, bottom_y: float, 
		art: float, k: float) -> Array:
	var rows: Array = [["Happy birthday to:", false]]
	for i in mini(born.size(), BIRTHDAY_NAMED):
		rows.append([str(born[i]) + "!", true])
	var rest: int = born.size() - BIRTHDAY_NAMED
	if rest > 0:
		rows.append(["... and more! x%d" % (rest * each), true])
	var font: int = _fs(BODY_FONT)
	for r in rows:




		var icon_room: float = float(_fs(BODY_FONT)) * 0.75 * 46.0 / 28.0 + COIN_GAP * k
		var w: float = (box_w - icon_room) * _tower.TEXT_SCALE / _tower.SCALE
		font = mini(font, _tower.fit_font(str(r[0]), _fs(BODY_FONT), w))
	var pitch: float = BIRTHDAY_LINE * art
	var y: float = bottom_y - pitch * rows.size()
	var bux_tex: Texture2D = load("res://assets/ui/bux.png")
	var out: Array = []
	for r in rows:
		var label: String = str(r[0])
		var with_bux: bool = bool(r[1])
		var text_px: float = _tower._text_width(label, font) * _tower.SCALE / _tower.TEXT_SCALE

		var ink_h: float = float(font) * 0.75
		var ik: float = ink_h / bux_tex.get_size().y if bux_tex != null else 0.0
		var icon_w: float = bux_tex.get_size().x * ik if (with_bux and bux_tex != null) else 0.0
		var gap: float = COIN_GAP * k if icon_w > 0.0 else 0.0
		var x0: float = mid_x - (text_px + gap + icon_w) * 0.5
		var colour: = Color(1.0, 0.95, 0.35) if with_bux else Color.WHITE
		var before: int = _root.get_child_count()
		_tower._text(_root, label, Vector2(x0, y), colour, 0.0, font)
		for i in range(before, _root.get_child_count()):
			out.append(_root.get_child(i))
		if icon_w > 0.0:
			var sp: = Sprite2D.new()
			sp.texture = bux_tex
			sp.centered = false
			sp.scale = Vector2(ik, ik)
			sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			sp.position = Vector2(x0 + text_px + gap, y)
			sp.set_meta("birthday_bux", true)
			_root.add_child(sp)
			out.append(sp)
		y += pitch
	return out



func _load(name: String) -> Texture2D:
	return load("res://assets/ui/welcome/%s.png" % name) as Texture2D


func _frame(name: String, at: Vector2, k: float) -> void :
	var tex: Texture2D = _load(name)
	if tex == null:
		return
	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(k, k)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.position = at
	_root.add_child(sp)





func _process(delta: float) -> void :
	if not _typing or _typed.is_empty():
		return
	_type_t += delta
	var budget: = int(_type_t * TYPE_CHARS_PER_SEC)
	var done: = true
	for entry_any in _typed:
		var entry: Dictionary = entry_any
		var node: Node2D = entry["node"]
		if not is_instance_valid(node):
			continue


		var parts: Array = entry["parts"]
		var li: = 0
		for c_any in node.get_children():
			var lbl: = c_any as Label
			if lbl == null:
				continue
			if li >= parts.size():
				break
			var full: String = str(parts[li])
			li += 1
			var take: int = clampi(budget, 0, full.length())
			budget -= take
			if lbl.text.length() != take:
				lbl.text = full.substr(0, take)
			if take < full.length():
				done = false
	if done:
		_typing = false
		_reveal_continue()


func _show_receipt() -> void :
	for n in _receipt:
		if n != null and is_instance_valid(n) and n is CanvasItem:
			(n as CanvasItem).visible = true


	for entry_any in _typed:
		var node: Node2D = (entry_any as Dictionary)["node"]
		if not is_instance_valid(node):
			continue

		for c_any in node.get_children():
			var lbl: = c_any as Label
			if lbl != null:
				lbl.text = ""
	_type_t = 0.0
	_typing = not _typed.is_empty()







func back_cancel() -> bool:
	close_view()
	return true


func close_view() -> void :
	closed.emit()
	queue_free()





func skip_typing() -> void :













	if _emperor != null and is_instance_valid(_emperor) and _emperor.has_method("finish"):
		_emperor.finish()
		_emperor = null
	if not _typing:
		return
	for entry_any in _typed:
		var entry: Dictionary = entry_any
		var node: Node2D = entry["node"]
		if not is_instance_valid(node):
			continue
		var parts: Array = entry["parts"]
		var li: = 0
		for c_any in node.get_children():
			var lbl: = c_any as Label
			if lbl == null:
				continue
			if li < parts.size():
				lbl.text = str(parts[li])
			li += 1
	_typing = false
	_reveal_continue()



func _reveal_continue() -> void :
	if _continue == null or not is_instance_valid(_continue):
		return
	_continue.visible = true
	if _continue.modulate.a >= 1.0:
		return
	var fade: = create_tween()
	fade.tween_property(_continue, "modulate:a", 1.0, 0.5)
