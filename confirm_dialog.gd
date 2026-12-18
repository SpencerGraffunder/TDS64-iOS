extends CanvasLayer
class_name ConfirmDialog














signal confirmed
signal declined


var _waiting: Dictionary = {}















var _panel: = PANEL

var _frame: = ""
var _art: Node2D = null
var _art_size: = Vector2.ZERO


const PANEL: = Vector2(528, 474)
const CANVAS: = Vector2(528, 474)
const BOX: = Rect2(16, 15, 502, 436)
const RADIUS: = 16
const MARGINS: = Vector2(24, 100)
const EDGE: = Color(0.702, 0.827, 0.992, 0.68)



const TITLE_Y: = 46.0















const BODY_TOP: = 152.0
const BODY_BOTTOM: = 360.0
const LINE_H: = 36.0

const BODY_MARGIN: = 24.0




const MAX_LINES: = 5


const ART_SHARE: = 0.62
const ART_GAP: = 12.0

const ART_MARGIN: = 32.0
const BOX_BOTTOM: = 450.0
const BUTTON: = Vector2(230, 90)


const BUTTON_LARGE: = Vector2(280, 90)
const BUTTON_GAP: = 6.0
const BUTTON_X: = (528.0 - (230.0 * 2.0 + 6.0)) * 0.5
const BUTTON_Y: = BOX_BOTTOM - 90.0 * 0.5
const LABEL_Y: = 35.0

const TITLE_FONT: = 72
const BODY_FONT: = 56


const BODY_FONT_MIN: = 40
const BUTTON_FONT: = 47

const SHADE: = Color(0, 0, 0, 0.55)
const FLY_SECONDS: = 0.28
const SPLIT_SECONDS: = 0.13
const HALO_PAD: = 12.0
const HALO_SOFT: = 18

static var _halos: = {}

var _tower: Node
var _u: = 1.0
var _panel_node: Control
var _glow: Sprite2D
var _closing: = false


























func _art_rect(node: Node) -> Rect2:
	var lo: = Vector2(INF, INF)
	var hi: = Vector2( - INF, - INF)




	var inv: Transform2D = (node as Node2D).get_global_transform().affine_inverse()
	var stack: Array = [node]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for c in n.get_children():
			stack.append(c)
		if n is Sprite2D and (n as Sprite2D).texture != null:
			var sp: Sprite2D = n
			var sz: Vector2 = sp.texture.get_size()
			var at: Vector2 = - sz * 0.5 if sp.centered else Vector2.ZERO
			var t: Transform2D = inv * sp.get_global_transform()
			for corner in [at, at + Vector2(sz.x, 0.0), at + Vector2(0.0, sz.y), at + sz]:
				var q: Vector2 = t * (corner as Vector2)
				lo = lo.min(q)
				hi = hi.max(q)
	if lo.x == INF:
		return Rect2()
	return Rect2(lo, hi - lo)





func with_art(art: Node2D, art_size: Vector2) -> ConfirmDialog:
	_art = art
	_art_size = art_size
	return self


func open(tower: Node, title: String, lines: Array, yes: = "YES", no: = "NO") -> void :
	if tower.has_method("dialog_admit"):
		_waiting = {"tower": tower, "title": title, "lines": lines, "yes": yes, "no": no}
		if not tower.dialog_admit(self):
			return
		_waiting = {}
	_present(tower, title, lines, yes, no)



func present_now() -> void :
	if _waiting.is_empty():
		return
	var a: Dictionary = _waiting
	_waiting = {}
	_present(a["tower"], a["title"], a["lines"], a["yes"], a["no"])



func is_waiting() -> bool:
	return not _waiting.is_empty()




var shown_title: = ""







var shown_body: Array = []
var dropped_lines: = 0


func _present(tower: Node, title: String, lines: Array, yes: = "YES", no: = "NO") -> void :
	shown_title = title
	_tower = tower



	_u = tower.ui_scale / tower.UI_ART_RATIO
	layer = 40
	tower.add_child(self)

	var vp: Vector2 = tower.get_viewport_rect().size
	var root: = Control.new()
	root.size = vp
	add_child(root)

	var shade: = ColorRect.new()
	shade.color = SHADE
	shade.size = vp
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(shade)




	var glow: Texture2D = load("res://assets/ui/dialog/popup_box_glow.png")
	if glow != null:
		_glow = Sprite2D.new()
		_glow.texture = glow
		_glow.centered = true




		_glow.scale = Vector2(_u * _glow_k().x, 0.0)
		_glow.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_glow.position = vp * 0.5
		root.add_child(_glow)
		var split: = create_tween()
		split.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		split.tween_property(_glow, "scale:y", _u * _glow_k().y, SPLIT_SECONDS)

	var home: Vector2 = ((vp - _panel * _u) * 0.5).round()
	_panel_node = _make_panel(home)
	root.add_child(_panel_node)
	_panel_node.position.x = vp.x
	var fly: = create_tween()
	fly.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	fly.tween_property(_panel_node, "position:x", home.x, FLY_SECONDS)

	_label(_panel_node, title, Vector2(0, TITLE_Y), _panel.x, TITLE_FONT, Color.WHITE)













	var fitted: Array = fit_body(" ".join(PackedStringArray(lines.map( func(v): return str(v)))), 
		_tower)
	var rows: Array = fitted[0]
	var px: int = int(fitted[1])

	var line_h: float = LINE_H * float(px) / float(BODY_FONT)
	var shown: int = mini(rows.size(), MAX_LINES)
	shown_body = rows.duplicate()
	dropped_lines = maxi(0, rows.size() - MAX_LINES)
















	var art_h: = 0.0
	if _art != null and is_instance_valid(_art):


















		_panel_node.add_child(_art)
		var box: float = _body_bottom() - BODY_TOP - ART_GAP
		var local: Rect2 = _art_rect(_art)
		var r: = Rect2(local.position * _art.scale, local.size * _art.scale)





		if r.size.x > 0.0:
			var fit: float = (_panel.x - ART_MARGIN * 2.0) / r.size.x
			_art.scale *= fit
			r = Rect2(r.position * fit, r.size * fit)


		if r.size.y > 0.0 and r.size.y > box * ART_SHARE:
			var f: float = box * ART_SHARE / r.size.y
			_art.scale *= f
			r = Rect2(r.position * f, r.size * f)
		art_h = r.size.y


		_art.scale *= _u
		_art.position = Vector2((_panel.x - r.size.x) * 0.5 - r.position.x, - r.position.y) * _u

	var block: float = art_h + (ART_GAP if art_h > 0.0 else 0.0) + float(shown) * line_h
	var top: float = BODY_TOP + (_body_bottom() - BODY_TOP - block) * 0.5
	if art_h > 0.0:
		_art.position.y += top * _u
		top += art_h + ART_GAP
	for i in shown:
		_label(_panel_node, str(rows[i]), Vector2(0, top + i * line_h), _panel.x, 
			px, Color.WHITE)
	if rows.size() > MAX_LINES:
		push_warning("dialog dropped %d line(s) past the panel: %s"
			%[rows.size() - MAX_LINES, str(rows.slice(MAX_LINES))])








	var solo: = no == ""



	_has_no = not solo
	if not solo:
		var no_btn: = _plate(_panel_node, "dialog_accept_button", BUTTON, 
			Vector2(BUTTON_X, _button_y()))
		_label(no_btn, no, Vector2(0, LABEL_Y), BUTTON.x, BUTTON_FONT, Color.WHITE)
		no_btn.pressed.connect(_dismiss.bind(false))







	var yes_art: = "dialog_large_button" if solo else "dialog_standard_button"
	var yes_size: = BUTTON_LARGE if solo else BUTTON
	var yes_x: float = (_panel.x - yes_size.x) * 0.5 if solo\
	else BUTTON_X + BUTTON.x + BUTTON_GAP
	var yes_btn: = _plate(_panel_node, yes_art, yes_size, Vector2(yes_x, _button_y()))
	_label(yes_btn, yes, Vector2(0, LABEL_Y), yes_size.x, BUTTON_FONT, Color.WHITE)
	yes_btn.pressed.connect(_dismiss.bind(true))







static func body_budget(tower: Node) -> float:
	return (PANEL.x - 2.0 * BODY_MARGIN) * (tower.ui_scale / tower.UI_ART_RATIO)\
	* tower.TEXT_SCALE / tower.SCALE














static func wrap_body(text: String, tower: Node, font: = BODY_FONT) -> Array:
	var out: Array = []
	for para in paragraphs(text):
		out.append_array(wrap_to(str(para), body_budget(tower), font, tower))
	return out if not out.is_empty() else [""]
















static func fit_body(text: String, tower: Node) -> Array:
	var px: int = BODY_FONT
	var rows: Array = wrap_body(text, tower, px)
	while rows.size() > MAX_LINES and px > BODY_FONT_MIN:
		px = maxi(BODY_FONT_MIN, int(round(float(px) * tower.TEXT_FIT_STEP)))
		rows = wrap_body(text, tower, px)
	return [rows, px]









static func paragraphs(text: String) -> Array:
	var out: Array = []
	for part in text.replace("\r", "").split("\n", false):
		var line: = str(part).strip_edges()
		if line != "":
			out.append(line)
	return out






static func wrap_to(text: String, budget: float, font_px: int, tower: Node) -> Array:


















	if text.contains("\n") or text.contains("\r"):
		var hard: Array = []
		for para in paragraphs(text):
			hard.append_array(wrap_to(str(para), budget, font_px, tower))
		return hard if not hard.is_empty() else [""]
	if tower._text_width(text, font_px) <= budget:
		return [text]
	var out: Array = []
	var line: = ""
	for word in text.split(" ", false):
		var probe: String = word if line == "" else line + " " + word
		if line == "" or tower._text_width(probe, font_px) <= budget:
			line = probe
		else:
			out.append(line)
			line = word
	if line != "":
		out.append(line)
	return out


















var yes_now: Callable = Callable()




var _has_no: = false
























func back_cancel() -> bool:
	if _closing:


		return true
	_dismiss(_has_no == false)
	return true


func _dismiss(accepted: bool) -> void :
	if _closing:
		return
	_closing = true

	if accepted and yes_now.is_valid():
		yes_now.call()
	if _glow != null and is_instance_valid(_glow):
		var shut: = create_tween()
		shut.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
		shut.tween_property(_glow, "scale:y", 0.0, SPLIT_SECONDS)

	var out: = create_tween()
	out.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	out.tween_property(_panel_node, "position:x", - _panel.x * _u, FLY_SECONDS)
	out.tween_callback( func() -> void :
		if accepted:
			confirmed.emit()
		else:
			declined.emit()




		var t: Node = _tower
		queue_free()
		if t != null and is_instance_valid(t) and t.has_method("dialog_closed"):
			t.dialog_closed())






func _glow_k() -> Vector2:
	return Vector2(_panel.x / PANEL.x, _panel.y / PANEL.y)




func _body_bottom() -> float:
	return _panel.y - (CANVAS.y - BODY_BOTTOM)


func _button_y() -> float:
	return _panel.y - (CANVAS.y - BOX_BOTTOM) - BUTTON.y * 0.5











func with_panel(size: Vector2, frame: = "") -> ConfirmDialog:
	_panel = size
	_frame = frame
	return self


func _make_panel(at: Vector2) -> Control:
	var wrap: = Control.new()
	wrap.position = at
	wrap.size = _panel * _u
	wrap.mouse_filter = Control.MOUSE_FILTER_STOP




	var halo: = NinePatchRect.new()
	halo.texture = _halo_texture(RADIUS)
	var m: int = HALO_SOFT + RADIUS
	halo.patch_margin_left = m
	halo.patch_margin_right = m
	halo.patch_margin_top = m
	halo.patch_margin_bottom = m
	halo.modulate = EDGE
	halo.position = (BOX.position - Vector2(HALO_PAD, HALO_PAD)) * _u
	halo.size = BOX.size + (_panel - CANVAS) + Vector2(HALO_PAD, HALO_PAD) * 2.0
	halo.scale = Vector2(_u, _u)
	halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrap.add_child(halo)



	if _frame != "":
		var own: Texture2D = load(_frame)
		if own != null:
			var sp: = Sprite2D.new()
			sp.texture = own
			sp.centered = false
			sp.scale = Vector2(_u, _u)
			sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			sp.z_index = -1
			wrap.add_child(sp)
			return wrap

	var np: = NinePatchRect.new()
	np.texture = load("res://assets/ui/dialog/popup_box.png")
	np.patch_margin_left = int(MARGINS.x)
	np.patch_margin_right = int(MARGINS.x)
	np.patch_margin_top = int(MARGINS.y)
	np.patch_margin_bottom = int(MARGINS.x)
	np.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	np.size = _panel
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


func _plate(parent: Node, art: String, size_art: Vector2, at: Vector2) -> Button:
	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.position = (at * _u).round()
	btn.size = size_art * _u
	parent.add_child(btn)
	var tex: Texture2D = load("res://assets/ui/dialog/%s.png" % art)
	if tex != null:
		var sp: = Sprite2D.new()
		sp.texture = tex
		sp.centered = false
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sp.scale = Vector2(_u, _u)
		sp.position = (size_art - tex.get_size()) * 0.5 * _u
		btn.add_child(sp)
	return btn



func _label(parent: Node, text: String, at_art: Vector2, centre_art: float, size: int, 
		col: Color) -> void :
	_tower._text(parent, text, at_art * _u, col, 
		centre_art * _u * _tower.TEXT_SCALE / _tower.SCALE, size)
