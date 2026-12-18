extends Node2D
class_name SpeechBubble











const ATLAS: = "res://assets/ui/silkscreen9_0.png"
const BUBBLE: = "res://assets/ui/speech.png"
const DIGIT_COLOR: = Color(0, 0, 0)
const TEXT_NUDGE: = Vector2(-1, -1)

var _ui: Dictionary = {}
var _glyphs: Node2D
var _text: = ""


func _ready() -> void :
	_ui = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui.json"))
	var bg: = Sprite2D.new()
	bg.centered = false
	bg.texture = load(BUBBLE)
	add_child(bg)
	_glyphs = Node2D.new()
	add_child(_glyphs)
	if _text != "":
		_render()




func body_height() -> float:
	return float(_ui.get("speech", {}).get("body_h", 10))


func width() -> float:
	return float((_ui.get("speech", {}).get("size", [13, 13]))[0])


func set_text(s: String) -> void :
	if s == _text:
		return
	_text = s
	if _glyphs != null:
		_render()




func _render() -> void :
	for c in _glyphs.get_children():
		c.queue_free()
	var font: Dictionary = _ui.get("font", {})
	var glyphs: Dictionary = font.get("glyphs", {})
	var tex: Texture2D = load(ATLAS)
	if glyphs.is_empty() or tex == null:
		return

	var total: = 0.0
	for ch in _text:
		total += float(glyphs.get(str(ch.unicode_at(0)), {}).get("adv", 0))
	total -= 1.0





	var pen: float = roundf((width() - total) * 0.5) + TEXT_NUDGE.x


	var top: float = roundf((body_height() - float(font.get("base", 7))) * 0.5) + TEXT_NUDGE.y
	for ch in _text:
		var g: Dictionary = glyphs.get(str(ch.unicode_at(0)), {})
		if g.is_empty():
			continue
		var r: Array = g["rect"]
		if r[2] > 0 and r[3] > 0:
			var at: = AtlasTexture.new()
			at.atlas = tex
			at.region = Rect2(r[0], r[1], r[2], r[3])
			var sp: = Sprite2D.new()
			sp.centered = false
			sp.texture = at
			sp.modulate = DIGIT_COLOR
			sp.position = Vector2(pen + float(g["off"][0]), top + float(g["off"][1]))
			_glyphs.add_child(sp)
		pen += float(g["adv"])
