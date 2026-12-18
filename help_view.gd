extends CanvasLayer
class_name HelpView

































signal closed

const PANEL: = Vector2(632, 781)
const PAGE_AT: = Vector2(316, 539)
const BOX: = Vector2(488, 194)
const BOX_AT: = Vector2(20, 130)



const TEXT_BOX: = Rect2(22, 20, 440, 153)









const TEXT_FONT: = 43

const TEXT_LINE: = 24.0
const NAV: = Vector2(205, 81)
const NAV_BACK_AT: = Vector2(70, 30)
const NAV_NEXT_AT: = Vector2(340, 30)
const OFFICER_AT: = Vector2(460, 100)
const OFFICER_SCALE: = 0.75




const PAGES: = {"CargoBay": 2, "CollectionEvent": 3, "CraftingQuest": 4, 
	"ImpFloorUnlocked": 5, "salvageDroids": 3}

var _tower: Node
var _u: = 1.0
var _root: Control
var _panel: Control
var _family: = ""
var _page: = 0





var split_side: = 0

func open(tower: Node, family: String) -> void :
	_tower = tower
	_family = family
	_u = tower.ui_u()
	layer = 30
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
	_root.add_child(_panel)
	_page = 0
	_make_screen()


func pages() -> int:
	return int(PAGES.get(_family, 0))


func close() -> void :
	closed.emit()
	queue_free()




func _make_screen() -> void :
	for c in _panel.get_children():
		c.queue_free()
	_sprite("background", Vector2.ZERO, Vector2(0, 0))


	var page_tex: Texture2D = load("res://assets/ui/help/help_screen_%s_%d.png"
		%[_family, _page])
	if page_tex != null:
		var size: Vector2 = page_tex.get_size()
		_sprite_tex(page_tex, Vector2(PAGE_AT.x - size.x * 0.5, 
			PANEL.y - PAGE_AT.y - size.y * 0.5), 1.0)


	_sprite("textBox", Vector2(BOX_AT.x, PANEL.y - BOX_AT.y - BOX.y), Vector2(0, 0))
	var off: Texture2D = load("res://assets/ui/help/tut_officer.png")
	if off != null:
		var osz: Vector2 = off.get_size() * OFFICER_SCALE
		var osp: Sprite2D = _sprite_tex(off, 
			Vector2(OFFICER_AT.x, PANEL.y - OFFICER_AT.y - osz.y), OFFICER_SCALE)
		if osp != null:
			osp.flip_h = true


	var key: = "help_screen_%s_%d" % [_family, _page]
	var line: String = _tower.loc(key, "")
	if line != "":
		var bw: float = TEXT_BOX.size.x * _u * _tower.TEXT_SCALE / _tower.SCALE
		var lines: PackedStringArray = _tower.wrap_lines(line, TEXT_FONT, bw)
		var block: float = float(lines.size()) * TEXT_LINE
		var top: float = PANEL.y - BOX_AT.y - TEXT_BOX.position.y - TEXT_BOX.size.y\
		+ (TEXT_BOX.size.y - block) * 0.5
		for n in lines.size():
			_tower._text(_panel, lines[n], 
				Vector2((BOX_AT.x + TEXT_BOX.position.x) * _u, 
					(top + float(n) * TEXT_LINE) * _u), 
				Color.WHITE, bw, TEXT_FONT)


	if _page > 0:
		_nav("navButtonOff", NAV_BACK_AT, true, -1)
	_nav("close_btn_off" if _page >= pages() - 1 else "navButtonOff", NAV_NEXT_AT, false, 1)


func _nav(art: String, at: Vector2, flip: bool, step: int) -> void :
	var sp: Sprite2D = _sprite(art, Vector2(at.x, PANEL.y - at.y - NAV.y), Vector2(0, 0))
	if sp == null:
		return

	sp.flip_h = flip and art == "navButtonOff"
	var btn: = Button.new()
	btn.flat = true
	btn.position = sp.position
	btn.size = NAV * _u
	btn.focus_mode = Control.FOCUS_NONE
	btn.pressed.connect( func() -> void : _step(step))
	_panel.add_child(btn)


func _step(by: int) -> void :
	var n: int = _page + by
	if n < 0:
		return
	if n >= pages():
		close()
		return
	_page = n
	_make_screen()


func _sprite(art: String, at: Vector2, _anchor: Vector2) -> Sprite2D:
	var tex: Texture2D = load("res://assets/ui/help/%s.png" % art)
	return _sprite_tex(tex, at, 1.0) if tex != null else null


func _sprite_tex(tex: Texture2D, at: Vector2, k: float) -> Sprite2D:
	if tex == null:
		return null
	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(k * _u, k * _u)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.position = (at * _u).round()
	_panel.add_child(sp)
	return sp
