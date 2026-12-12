extends CanvasLayer
class_name SimpleMessageView






























const PANEL: = Vector2(616, 910)
const GLOW: = Vector2(640, 960)
const HEADER_BOX: = Rect2(40, 830, 520, 36)
const BODY_BOX: = Rect2(40, 265, 520, 200)
const HEADER_FONT: = 30
const BODY_FONT: = 22
const IMAGE_Y: = 617.0
const BUTTON_ART: = Vector2(363, 75)

const BUTTON_TOP_Y: = 200.0
const BUTTON_LOW_Y: = 100.0
const BUTTON_INK: = 0.72
const LINE_H: = 1.28

var _tower: Node
var _root: Control
var _panel: Control
var _k: = 1.0
var _row: Dictionary = {}

signal closed



func open(tower: Node, row: Dictionary) -> bool:
	if row.is_empty():
		return false
	_tower = tower
	_row = row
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
	var shade: = ColorRect.new()
	shade.color = Color(0, 0, 0, 0.55)
	shade.size = tower.get_viewport_rect().size
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	bg_root.add_child(shade)



	_k = minf(vp.x / GLOW.x, vp.y / GLOW.y)
	_centre(_root, "simple_box_glow", GLOW, vp)
	_panel = Control.new()
	_panel.size = PANEL * _k
	_panel.position = ((vp - PANEL * _k) * 0.5).round()
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(_panel)
	_sprite(_panel, "simple_dialog", Vector2.ZERO)

	_boxed(HEADER_BOX, str(row.get("headerStr", "")), HEADER_FONT)
	_boxed(BODY_BOX, str(row.get("bodyStr", "")), BODY_FONT)
	_picture()
	_buttons()
	if not bool(row.get("showX", false)):
		tower._show_close_button(false)
	return true




func _picture() -> void :
	var name: = str(_row.get("imageName", "")).get_basename()
	if name == "":
		name = "simple_img0%d" % int(_row.get("iconIdx", 0))
	var tex: Texture2D = load("res://assets/ui/simplemsg/%s.png" % name)
	if tex == null:
		return
	var size: Vector2 = tex.get_size()
	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(_k, _k)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.position = Vector2((PANEL.x - size.x) * 0.5, _up(IMAGE_Y) - size.y * 0.5) * _k
	_panel.add_child(sp)


func _buttons() -> void :
	var one: = str(_row.get("btn1Str", ""))
	var two: = str(_row.get("btn2Str", ""))
	if one != "":
		_button("simple_button_confirm", one, 
			BUTTON_TOP_Y if two != "" else BUTTON_LOW_Y, str(_row.get("btn1Link", "")))
	if two != "":
		_button("simple_button_cancel", two, BUTTON_LOW_Y, str(_row.get("btn2Link", "")))


func _button(frame: String, label: String, y: float, link: String) -> void :
	var tex: Texture2D = load("res://assets/ui/simplemsg/%s.png" % frame)
	if tex == null:
		return
	var b: = TextureButton.new()
	b.texture_normal = tex
	b.ignore_texture_size = true
	b.stretch_mode = TextureButton.STRETCH_SCALE
	b.size = BUTTON_ART * _k
	b.position = Vector2((PANEL.x - BUTTON_ART.x) * 0.5 * _k, 
		(_up(y) - BUTTON_ART.y) * _k)
	b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	b.focus_mode = Control.FOCUS_NONE
	_panel.add_child(b)





	var px: int = maxi(1, int(roundf(float(BODY_FONT) * _k)))
	var span: float = BUTTON_ART.x * _k * _tower.TEXT_SCALE / _tower.SCALE
	_tower._text(b, label.to_upper(), 
		Vector2(0.0, (BUTTON_ART.y * _k - float(px) * BUTTON_INK) * 0.5), 
		Color.WHITE, span, px)
	b.pressed.connect( func() -> void : _follow(link))




func _follow(link: String) -> void :
	var help: = ""
	if link.begins_with("helpscreen://"):
		for part in link.substr(13).split("&"):
			if str(part).begins_with("name="):
				help = str(part).substr(5)
	close_view()
	if help != "":
		_tower.open_help(help)










func close_view() -> void :
	closed.emit()
	queue_free()


func _centre(host: Node, frame: String, art: Vector2, vp: Vector2) -> void :
	var sp: = _sprite(host, frame, Vector2.ZERO)
	if sp != null:
		sp.position = ((vp - art * _k) * 0.5).round()


func _sprite(host: Node, frame: String, at: Vector2) -> Sprite2D:
	var tex: Texture2D = load("res://assets/ui/simplemsg/%s.png" % frame)
	if tex == null:
		return null
	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(_k, _k)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.position = at * _k
	host.add_child(sp)
	return sp



func _up(y: float) -> float:
	return PANEL.y - y



func _boxed(box: Rect2, text: String, base: int) -> void :
	if text == "":
		return





	var span: float = box.size.x * _k * _tower.TEXT_SCALE / _tower.SCALE
	var px: int = maxi(1, int(roundf(float(base) * _k)))
	var lines: PackedStringArray = _tower.wrap_lines(text, px, span)
	var room: float = box.size.y * _k
	while float(lines.size()) * float(px) * LINE_H > room and px > 8:
		px = maxi(8, int(roundf(float(px) * _tower.TEXT_FIT_STEP)))
		lines = _tower.wrap_lines(text, px, span)
	var line_h: float = float(px) * LINE_H
	var top: float = (_up(box.position.y + box.size.y)) * _k\
	+ (box.size.y * _k - float(lines.size()) * line_h) * 0.5
	for i in lines.size():
		_tower._text(_panel, str(lines[i]), Vector2(box.position.x * _k, top + float(i) * line_h), 
			Color.WHITE, span, px)
