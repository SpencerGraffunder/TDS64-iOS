extends CanvasLayer
class_name PlanetInfoView








































signal closed


const PANEL: = Vector2(631, 670)
const TITLE_BOX: = Rect2(70, 595, 500, 50)

const TITLE_INK: = Color8(116, 238, 255)
const PICTURE_Y: = 310.0
const NAME_BOX: = Rect2(30, 280, 570, 30)
const DESC_BOX: = Rect2(30, 110, 570, 165)
const OK_ART: = Vector2(203, 75)
const OK_Y: = 30.0
const OK_BOX: = Rect2(6, 14, 192, 56)







const FONT_UNITS: = 30.0
const INK_MATCH: = 0.938
const BUTTON_INK: = 0.72
const INK_SINK: = 3.3

var _tower: Node
var _uid: = ""
var _root: Control
var _panel: Control
var _k: = 1.0





func open(tower: Node, tier: int) -> bool:



	var row: Dictionary = tower.droid_offer(tier)
	if row.is_empty():
		return false
	_tower = tower
	_uid = str(row.get("uid", ""))













	layer = 28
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
	shade.color = Color(0.02, 0.03, 0.07, 1.0)
	shade.size = tower.get_viewport_rect().size
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	bg_root.add_child(shade)
	Starfield.make(bg_root, tower)
	SalvageBackdrop.make(bg_root, tower)
	var title_h: float = tower._title_bar(bg_root, tower.loc("kSalvageDroidsBay", "Salvage Droids"))




	var u: float = tower.ui_u()
	var free: = Vector2(vp.x, vp.y - title_h * u - tower.HUD_BAR_H * u)
	_k = minf(free.x / PANEL.x, free.y / PANEL.y)
	_panel = Control.new()
	_panel.size = PANEL * _k
	_panel.position = ((vp - PANEL * _k) * 0.5).round()
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(_panel)
	_sprite(_panel, "planet_info_container", Vector2.ZERO)

	_boxed(_panel, TITLE_BOX, tower.loc("kPossibleSalvage", "Possible Salvage"), TITLE_INK)
	_picture()
	_boxed(_panel, NAME_BOX, tower.loc(str(row.get("name", "")), ""), Color.WHITE)
	_boxed(_panel, DESC_BOX, tower.loc(str(row.get("desc", "")), ""), Color.WHITE)
	_ok_button()
	Press.wire_all(self)
	return true



func _up(y: float) -> float:
	return PANEL.y - y


func _sprite(host: Node, name: String, at: Vector2) -> Sprite2D:
	var tex: Texture2D = load("res://assets/ui/droids/%s.png" % name)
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




func _picture() -> void :
	var name: = "%s_planet_info" % _uid
	if load("res://assets/ui/droids/%s.png" % name) == null:
		name = "planet_info_default"
	var tex: Texture2D = load("res://assets/ui/droids/%s.png" % name)
	if tex == null:
		return
	var size: Vector2 = tex.get_size()
	_sprite(_panel, name, Vector2((PANEL.x - size.x) * 0.5, _up(PICTURE_Y) - size.y))





func _px() -> int:
	return maxi(1, int(roundf(FONT_UNITS * _k * INK_MATCH)))





const LINE_RATIO: = 1.2
















func _boxed(host: Node, box: Rect2, text: String, ink: Color) -> Node2D:
	var span: float = box.size.x * _k * _tower.TEXT_SCALE / _tower.SCALE
	var px: int = _px()
	var lines: PackedStringArray = _tower.wrap_lines(text, px, span)

	for _i in _tower.TEXT_FIT_STEPS:
		var pitch_u: float = float(px) / (_k * INK_MATCH) * LINE_RATIO
		var block: float = float(maxi(0, lines.size() - 1)) * pitch_u\
		+ float(px) * BUTTON_INK / _k
		if block <= box.size.y or px <= 1:
			break
		px = maxi(1, int(roundf(float(px) * _tower.TEXT_FIT_STEP)))
		lines = _tower.wrap_lines(text, px, span)
	var pitch: float = float(px) / (_k * INK_MATCH) * LINE_RATIO
	var ink_h: float = float(px) * BUTTON_INK / _k
	var block_h: float = float(maxi(0, lines.size() - 1)) * pitch + ink_h
	var y0: float = _up(box.position.y + box.size.y) + (box.size.y - block_h) * 0.5 + INK_SINK
	var last: Node2D = null
	for i in lines.size():
		last = _tower._text(host, lines[i], 
			Vector2(box.position.x, y0 + pitch * float(i)) * _k, ink, span, px)
	return last


func _ok_button() -> void :
	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.position = Vector2((PANEL.x - OK_ART.x) * 0.5, _up(OK_Y + OK_ART.y)) * _k
	btn.size = OK_ART * _k


	btn.pressed.connect( func() -> void :
		Sound.play("salvageOK")
		close_view())
	_panel.add_child(btn)
	_sprite(btn, "planet_info_ok", Vector2.ZERO)


	var cap: String = _tower.loc("kOk", "Ok")
	var span: float = OK_BOX.size.x * _k * _tower.TEXT_SCALE / _tower.SCALE
	var px: int = _tower.fit_font(cap, _px(), span)
	_tower._text(btn, cap, 
		Vector2(OK_BOX.position.x, 
			OK_ART.y - OK_BOX.position.y - OK_BOX.size.y
			+ (OK_BOX.size.y - float(px) * BUTTON_INK / _k) * 0.5 + INK_SINK) * _k, 
		Color.WHITE, span, px)


func close_view() -> void :
	closed.emit()
	queue_free()
