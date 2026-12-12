extends CanvasLayer
class_name AboutView




























































signal closed





const CONTACT: = ""





const BODY_UNITS: = 11.0


const HEAD_UNITS: = 11.0

const LINE_PITCH: = 1.55
const PARA_GAP: = 7.0
const HEAD_GAP: = 3.0


const INSET: = 5.0


const PAD: = 8.0


const INK: = Color8(253, 240, 209)

const HEAD_INK: = Color8(151, 151, 188)







const BLOCKS: Array = [
	{"head": "", "body": "A free, non-commercial fan reimplementation, made for preservation. "
		+ "Nothing here is sold and there is no advertising."}, 
	{"head": "Not affiliated", "body":
		"This project is not affiliated with, endorsed by, sponsored by or connected to "
		+ "The Walt Disney Company, Lucasfilm Ltd., LucasArts or NimbleBit LLC. "
		+ "No claim is made to any of their rights."}, 
	{"head": "Trademarks", "body":
		"STAR WARS, TINY DEATH STAR, and all related names, characters, logos and marks are "
		+ "trademarks of their respective owners. They are used here only to identify the game "
		+ "this project preserves."}, 
	{"head": "What this is", "body":
		"Tiny Death Star was published in 2013 and withdrawn from sale in 2014. It can no longer "
		+ "be bought. This is an independent rebuild of it on the Godot engine, so that it can "
		+ "still be played, studied and recorded."}, 
	{"head": "Artwork, sound and text", "body":
		"The art, sound and writing in this build are the original game's, converted from a copy "
		+ "of the 2013 Android release. They remain the property of their owners, they are not "
		+ "licensed by this project, and no permission to reuse them is given or implied by "
		+ "their presence here."}, 
	{"head": "The code", "body":
		"The reimplementation itself is original work by its author and carries its own licence. "
		+ "That licence covers the source code only. It does not, and cannot, cover the material "
		+ "described above."}, 
	{"head": "No warranty", "body":
		"Provided as is, without warranty of any kind."}, 
]

var _tower: Node
var _u: = 1.0
var _root: Control
var _scroll: ScrollList
var _content: Control


func open(tower: Node) -> void :
	_tower = tower
	_u = tower.ui_u()
	layer = 26
	tower.add_child(self)



	var vp: Vector2 = tower.ui_vp()
	var bg_root: = Control.new()
	tower.fit_screen_bg(bg_root)
	add_child(bg_root)
	_root = Control.new()
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.size = vp
	_root.position = tower.ui_origin()
	add_child(_root)





	var ground: = ColorRect.new()
	ground.color = Color.BLACK
	ground.size = tower.get_viewport_rect().size
	ground.mouse_filter = Control.MOUSE_FILTER_STOP
	bg_root.add_child(ground)

	var sheet: = ColorRect.new()
	sheet.color = SettingsHelpView.SHEET
	sheet.size = tower.get_viewport_rect().size
	sheet.mouse_filter = Control.MOUSE_FILTER_STOP
	bg_root.add_child(sheet)



	var title_h: float = tower._title_bar(bg_root, tower.loc("kCREDITS", "ABOUT"))
	tower._show_close_button(true)

	var fit: Dictionary = SettingsHelpView.layer_fit(vp, _u, title_h)
	var s: float = fit["s"]
	var layer_px: Vector2 = SettingsHelpView.LAYER * s





	var band: Rect2 = fit["band"]

	_scroll = preload("res://scroll_list.gd").new()
	_scroll.position = band.position
	_scroll.size = band.size
	_root.add_child(_scroll)

	_content = Control.new()
	_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scroll.add_child(_content)

	var budget: float = (SettingsHelpView.LAYER.x - 2.0 * INSET) * s\
	* _tower.TEXT_SCALE / _tower.SCALE
	var body_font: int = maxi(1, int(roundf(BODY_UNITS * s)))
	var head_font: int = maxi(1, int(roundf(HEAD_UNITS * s)))
	var pitch: float = BODY_UNITS * LINE_PITCH * s
	var x: float = INSET * s
	var y: float = PAD * s

	for b_any in blocks():
		var b: Dictionary = b_any
		var head: = str(b.get("head", ""))
		if head != "":
			y += HEAD_GAP * s
			_tower._text(_content, head.to_upper(), Vector2(x, y).round(), 
				HEAD_INK, budget, head_font)
			y += pitch
		for line in _tower.wrap_lines(str(b.get("body", "")), body_font, budget):
			_tower._text(_content, str(line), Vector2(x, y).round(), INK, budget, body_font)
			y += pitch
		y += PARA_GAP * s





	var tall: float = y + PAD * s
	_content.custom_minimum_size = Vector2(layer_px.x, tall)
	_content.size = Vector2(layer_px.x, tall)





static func blocks() -> Array:
	var out: Array = BLOCKS.duplicate()
	if CONTACT != "":
		out.append({"head": "Rights holders", "body":
			"If you hold rights in any of this material and would like it taken down, write to "
			+ CONTACT + " and it will be removed."})
	return out


func close() -> void :
	closed.emit()
	queue_free()
