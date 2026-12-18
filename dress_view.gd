extends CanvasLayer
class_name DressView



















































signal closed

const PANEL: = Vector2(560, 780)


const NAME_UP: = 63.0


const TITLE_DARK: = Color8(36, 43, 74)
const ARROW_ART: = Vector2(206, 152)
const ARROW_Y: = 155.0
const ARROW_GAP: = 10.0
const BUTTON_ART: = Vector2(440, 94)
const BUTTON_Y: = 40.0
const BUTTON_LABEL_Y: = 55.0


const BIT_SCALE: = 8.0



const BIT_UP: = 330.0

const FONT_32: = 50


const CHANGE_UP: = 394.0
const BUTTON_INK: = 0.72

const SEED_STEP: = 100001

var _tower: Node
var _who: BitizenInfo
var _u: = 1.0
var _root: Control
var _panel: Control










var split_side: = 0

func open(tower: Node, who: BitizenInfo) -> void :
	_tower = tower
	_who = who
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
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(_panel)
	_draw()
	Press.wire_all(self)



func _up(y: float) -> float:
	return PANEL.y - y


func _clear() -> void :
	for c in _panel.get_children():
		c.queue_free()


func _draw() -> void :
	_clear()
	var frame: Texture2D = load("res://assets/ui/dress/ff_dialog_costume.png")
	if frame != null:
		var sp: = Sprite2D.new()
		sp.texture = frame
		sp.centered = false
		sp.scale = Vector2(_u, _u)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_panel.add_child(sp)




	_centred(_who.full_name(), NAME_UP - float(FONT_32) * BUTTON_INK / _u, FONT_32, TITLE_DARK)



	var art: Node2D = _tower.make_worker(_who.to_worker())
	if art != null:
		art.scale = Vector2(BIT_SCALE * _u, BIT_SCALE * _u)



		art.position = Vector2(PANEL.x * 0.5 - 12.0 * BIT_SCALE, 
			BIT_UP - 24.0 * BIT_SCALE) * _u
		_panel.add_child(art)

	_centred(_tower.loc("kChangeAppearance", "Change Appearance"), _up(CHANGE_UP), FONT_32)



	_arrow(false)
	_arrow(true)









	if not Costumes.can_wear(_who.race):
		return
	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.position = Vector2((PANEL.x - BUTTON_ART.x) * 0.5, 
		_up(BUTTON_Y + BUTTON_ART.y)) * _u
	btn.size = BUTTON_ART * _u
	btn.pressed.connect(_open_shop)
	_panel.add_child(btn)
	var btex: Texture2D = load("res://assets/ui/dress/costumes_bttn.png")
	if btex != null:
		var bsp: = Sprite2D.new()
		bsp.texture = btex
		bsp.centered = false
		bsp.scale = Vector2(_u, _u)
		bsp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		btn.add_child(bsp)
	var cap: String = _tower.loc("kSpecialCostume", "Special Costume")
	var px: int = _tower.fit_font(cap, FONT_32, 
		(BUTTON_ART.x - 40.0) * _u * _tower.TEXT_SCALE / _tower.SCALE)
	_tower._text(btn, cap, 
		Vector2(0, BUTTON_ART.y - BUTTON_LABEL_Y - float(px) * BUTTON_INK * 0.5) * _u, 
		Color.WHITE, BUTTON_ART.x * _u * _tower.TEXT_SCALE / _tower.SCALE, px)



func _centred(text: String, y: float, font: int, ink: = Color.WHITE) -> void :
	var span: float = PANEL.x * _u * _tower.TEXT_SCALE / _tower.SCALE
	var px: int = _tower.fit_font(text, font, span)
	_tower._text(_panel, text, Vector2(0, y) * _u, ink, span, px)


func _arrow(right: bool) -> void :
	var half: float = PANEL.x * 0.5
	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.position = Vector2(half + ARROW_GAP if right else half - ARROW_GAP - ARROW_ART.x, 
		_up(ARROW_Y + ARROW_ART.y)) * _u
	btn.size = ARROW_ART * _u
	btn.pressed.connect(_step.bind(right))
	_panel.add_child(btn)
	var tex: Texture2D = load("res://assets/ui/dress/selection_bttn.png")
	if tex == null:
		return
	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(_u, _u)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


	if not right:
		sp.scale.x = - _u
		sp.position.x = ARROW_ART.x * _u
	btn.add_child(sp)




func _step(right: bool) -> void :
	Costumes.dress(_tower._save.costumes, _who, "")
	_who.vseed = wrapi(_who.visual_seed() + (SEED_STEP if right else - SEED_STEP), 1, 1 << 30)
	_tower._dirty = true
	_tower.redraw_bitizen(_who)

	Sound.play("redressBitizen")
	_draw()
	Press.wire_all(self)







func _open_shop() -> void :

	Sound.play("characterOptions")
	_tower.open_costume_shop(_who)



func refresh() -> void :
	_draw()
	Press.wire_all(self)


func close_view() -> void :
	closed.emit()
	queue_free()
