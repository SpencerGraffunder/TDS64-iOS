extends CanvasLayer
class_name TutorialView

































































signal continued



















const BG: = Vector2(638, 565)

const SMALL: = Vector2(580, 410)





























const SMALL_FOOT: = 45.0









const SMALL_BOX_DIV: = 720.0
const SMALL_SPEAKER_AT: = Vector2(8, 90)








const SMALL_SPEAKER_SCALE: = 0.68
const SMALL_NAME_BOX: = Rect2(49, 324, 483, 52)

const SMALL_NAME_FONT: = 60
const SMALL_BODY_BOX: = Rect2(172, 80, 352, 230)








const SMALL_BUTTON_BELOW: = 10.0

const BOX: = Vector2(544, 422)

const SPEAKER_AT: = Vector2(60, 140)
const SPEAKER_RIGHT_AT: = Vector2(350, 140)

const BOX_AT: = Vector2(50, 360)







const NAME_BOX: = Rect2(56, 335, 440, 53)
const BODY_BOX: = Rect2(56, 85, 440, 238)





const BODY_SIDE_PAD: = 28.0
const LABEL_BOX: = Rect2(15, 13, 250, 55)





const BODY_FONT: = 43
const NAME_FONT: = 69

const BODY_LINE: = 24.0


const BG_FADE_SECONDS: = 0.1
const BG_ALPHA: = 196.0 / 255.0

const BOX_DELAY: = 0.05
const BOX_GROW_SECONDS: = 0.15

const SPEAKER_DELAY: = 0.25
const SPEAKER_TINT_SECONDS: = 0.25

const NAME_DELAY: = 0.5
const NAME_GROW_SECONDS: = 0.15

const TYPE_CHARS_PER_SECOND: = 30.0






















const PAIRING: = {
	0: ["", ""], 
	1: ["kEmperorTitle", "kVaderTitle"], 
	2: ["kEmperorTitle", "kImpOffTitle"], 
	3: ["kVaderTitle", "kImpOffTitle"], 
}



const PORTRAIT: = {
	"kEmperorTitle": "tut_emperor", 
	"kVaderTitle": "tut_vader", 
	"kImpOffTitle": "tut_officer", 
}

var _tower: Node
var _root: Control


var _block: Control = null

var _stage: Node2D
var _k: = 1.0
var _box_node: Node2D
var _dim: ColorRect
var _bg: Sprite2D
var _box: Sprite2D
var _speaker: Sprite2D
var _second: Sprite2D
var _name_node: Node2D
var _button: Sprite2D
var _button_hit: Button

var _lines: Array[Dictionary] = []
var _chars: = 0
var _elapsed: = 0.0
var _typing: = false
var _animate: = true
var _with_continue: = true

var _align: = 1

var _right_talks: = false

var _name_key: = ""












































func open(tower: Node, speaker_key: String, text_key: String, animate: = true, 
		second_key: = "", with_continue: = true, small: = false, align: = 1, 
		name_key: = "", right_talks: = false) -> void :
	if tower.has_method("dialog_admit"):
		_waiting = [tower, speaker_key, text_key, animate, second_key, with_continue, small, 
			align, name_key, right_talks]
		if not tower.dialog_admit(self):
			return
		_waiting = []
	_present(tower, speaker_key, text_key, animate, second_key, with_continue, small, align, 
		name_key, right_talks)




var _waiting: Array = []



func is_waiting() -> bool:
	return not _waiting.is_empty()



func present_now() -> void :
	if _waiting.is_empty():
		return
	var a: Array = _waiting
	_waiting = []
	_present(a[0], a[1], a[2], a[3], a[4], a[5], a[6], a[7], a[8], a[9])


func _present(tower: Node, speaker_key: String, text_key: String, animate: = true, 
		second_key: = "", with_continue: = true, small: = false, align: = 1, 
		name_key: = "", right_talks: = false) -> void :
	_right_talks = right_talks
	_name_key = name_key if name_key != "" else speaker_key
	if small:


		_open_small(tower, _name_key, text_key, with_continue, align)
		return
	_tower = tower
	_animate = animate
	_with_continue = with_continue
	layer = 40
	tower.add_child(self)
	var vp: Vector2 = tower.get_viewport_rect().size

	_root = Control.new()
	_root.size = vp
	add_child(_root)









	_dim = ColorRect.new()
	_dim.color = Color(0, 0, 0, 0.0 if _animate else BG_ALPHA)
	_dim.size = vp
	_dim.mouse_filter = Control.MOUSE_FILTER_STOP








	_dim.gui_input.connect( func(e: InputEvent) -> void :
		var down: bool = (e is InputEventMouseButton and (e as InputEventMouseButton).pressed)\
		or (e is InputEventScreenTouch and (e as InputEventScreenTouch).pressed)
		if down:
			skip_animation())
	_root.add_child(_dim)




	_k = _tower.ui_width() / BG.x
	_stage = Node2D.new()
	_stage.position = (vp * 0.5 - Vector2(BG.x * 0.5, BG.y * 0.3) * _k).round()
	_root.add_child(_stage)

	_bg = _sprite(_stage, "tut_gradient_bg", Vector2.ZERO)


	_speaker = _portrait(speaker_key, SPEAKER_AT)




	_second = _portrait(second_key, SPEAKER_RIGHT_AT) if second_key != "" else null


	if _second != null:
		_second.flip_h = true





	if not _right_talks and speaker_key == "kEmperorTitle":
		_start_talking()

	_box = _sprite(_stage, "tut_popup_box", Vector2(BOX_AT.x, BG.y - BOX_AT.y - BOX.y))















	if _box != null and _right_talks:
		_box.flip_h = true
	if _box != null:














		if _box.texture != null:
			_box.centered = true
			_box.position += (_box.texture.get_size() * _k * 0.5).round()
		_box.scale = Vector2.ZERO if _animate else Vector2(_k, _k)







		_box_node = Node2D.new()
		_box_node.position = (Vector2(BOX_AT.x, BG.y - BOX_AT.y - BOX.y) * _k).round()
		_stage.add_child(_box_node)

	_lay_out(_name_key, text_key)
	if _animate:
		_run_entrance()
	else:
		_start_typing()
	set_process(true)



func _portrait(key: String, at: Vector2) -> Sprite2D:
	if key == "":
		return null
	var art: String = str(PORTRAIT.get(key, ""))
	if art == "":
		return null
	var sp: Sprite2D = _sprite(_stage, art, Vector2(at.x, BG.y - at.y - _art_h(art)))
	if sp != null and _animate:
		sp.modulate = Color(0, 0, 0, 1)
	return sp


func _art_h(art: String) -> float:
	var t: Texture2D = _load(art)
	return 0.0 if t == null else float(t.get_height())


func _load(art: String) -> Texture2D:
	return load("res://assets/ui/tutorial/%s.png" % art) as Texture2D







func _sprite(parent: Node, art: String, at: Vector2) -> Sprite2D:
	var tex: Texture2D = _load(art)
	if tex == null:
		return null
	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.scale = Vector2(_k, _k)
	sp.position = (at * _k).round()
	parent.add_child(sp)
	return sp




func _lay_out(speaker_key: String, text_key: String) -> void :
	if _box_node == null:
		return




	var unit: float = _k * _tower.TEXT_SCALE / _tower.SCALE



	var name_text: String = _tower.loc(speaker_key, "")
	if name_text != "":
		_name_node = _tower._text(_box_node, name_text, 
			Vector2(NAME_BOX.position.x, 
				BOX.y - NAME_BOX.position.y - NAME_BOX.size.y
					+ (NAME_BOX.size.y - float(NAME_FONT) * 0.72) * 0.5) * _k, 
			Color.WHITE, NAME_BOX.size.x * unit, NAME_FONT)







	var body: String = _tower.loc(text_key, "")
	if body == "":
		body = text_key
	var lines: PackedStringArray = _tower.wrap_lines(body, BODY_FONT, 
		(BODY_BOX.size.x - BODY_SIDE_PAD * 2.0) * unit)
	var block: float = float(maxi(lines.size(), 1)) * BODY_LINE
	var top: float = BOX.y - BODY_BOX.position.y - BODY_BOX.size.y\
	+ (BODY_BOX.size.y - block) * 0.5
	_lines.clear()
	_chars = 0
	for n in lines.size():
		var node: Node2D = _tower._text(_box_node, lines[n], 
			Vector2(BODY_BOX.position.x + BODY_SIDE_PAD, top + float(n) * BODY_LINE) * _k, 
			Color.WHITE, 0.0, BODY_FONT)
		if node == null:
			continue
		_lines.append({"node": node, "len": lines[n].length(), "from": _chars})
		_chars += lines[n].length()
	_reveal(0)



	if not _with_continue:
		return
	var btex: Texture2D = _load("button")
	if btex == null:
		return
	var bw: = float(btex.get_width())
	var bh: = float(btex.get_height())
	_button = _sprite(_stage, "button", Vector2(BG.x * 0.5 - bw * 0.5, BG.y - bh))
	if _button == null:
		return
	_button.visible = false

	var label: Node2D = _tower._text(_stage, _tower.loc("kTContinue", "CONTINUE"), 
		Vector2(LABEL_BOX.position.x, 
			bh - LABEL_BOX.position.y - LABEL_BOX.size.y
				+ (LABEL_BOX.size.y - float(BODY_FONT) * 0.72) * 0.5) * _k, 
		Color.WHITE, LABEL_BOX.size.x * unit, BODY_FONT)
	if label != null:
		label.position += Vector2(BG.x * 0.5 - bw * 0.5, BG.y - bh) * _k



		label.visible = false
		_button.set_meta("label", label)
	_button_hit = Button.new()
	_button_hit.flat = true
	_button_hit.focus_mode = Control.FOCUS_NONE
	_button_hit.position = _stage.position + Vector2(BG.x * 0.5 - bw * 0.5, BG.y - bh) * _k
	_button_hit.size = Vector2(bw, bh) * _k
	_button_hit.visible = false
	_button_hit.pressed.connect(_on_continue)
	_root.add_child(_button_hit)




var _entrance: Tween = null














func skip_animation() -> void :
	if _entrance != null and _entrance.is_valid():


		_entrance.custom_step(3600.0)
	_entrance = null
	if _typing:
		_reveal(_chars)
		_typing = false
		_show_continue()


func _run_entrance() -> void :
	var t: Tween = create_tween()
	_entrance = t
	t.set_parallel(true)
	if _dim != null:
		t.tween_property(_dim, "color:a", BG_ALPHA, BG_FADE_SECONDS)
	if _box != null:
		t.tween_property(_box, "scale", Vector2(_k, _k), BOX_GROW_SECONDS)\
		.set_delay(BOX_DELAY)
	for who in [_speaker, _second, _talk]:
		if who != null:
			t.tween_property(who, "modulate", Color.WHITE, SPEAKER_TINT_SECONDS)\
			.set_delay(SPEAKER_DELAY)
	if _name_node != null:
		t.tween_property(_name_node, "scale", Vector2.ONE, NAME_GROW_SECONDS)\
		.set_delay(NAME_DELAY)


	t.chain().tween_callback(_start_typing)


func _start_typing() -> void :
	_elapsed = 0.0
	_typing = _chars > 0
	if not _typing:
		_show_continue()


func _process(delta: float) -> void :
	if not _typing:
		return
	_elapsed += delta
	_step_talking(delta)
	var n: int = int(_elapsed * TYPE_CHARS_PER_SECOND)
	_reveal(n)
	if _chars <= n:
		_typing = false
		_show_continue()







func _reveal(n: int) -> void :
	for row in _lines:
		var shown: int = clampi(n - int(row["from"]), 0, int(row["len"]))
		var used: = 0
		for child in (row["node"] as Node2D).get_children():
			if not (child is Label):
				continue
			var lbl: = child as Label
			var take: int = clampi(shown - used, 0, lbl.text.length())
			lbl.visible_characters = -1 if take >= lbl.text.length() else take
			used += lbl.text.length()


func _show_continue() -> void :
	_stop_talking()
	_reveal(_chars)
	if _button != null:
		_button.visible = true
		var label: Variant = _button.get_meta("label", null)
		if label != null and is_instance_valid(label):
			(label as Node2D).visible = true
	if _button_hit != null:
		_button_hit.visible = true













func skip_typing() -> void :
	skip_animation()



















func back_cancel() -> bool:
	if _typing:
		return false
	if _button_hit == null or not is_instance_valid(_button_hit) or not _button_hit.visible:
		return false
	_on_continue()
	return true


func _on_continue() -> void :
	continued.emit()





	if _tower != null and is_instance_valid(_tower) and _tower.has_method("dialog_closed"):
		_tower.dialog_closed()
	queue_free()




func _open_small(tower: Node, speaker_key: String, text_key: String, with_continue: bool, 
		align: int) -> void :
	_tower = tower
	_align = align
	_with_continue = with_continue
	_animate = false
	layer = 40
	tower.add_child(self)
	var vp: Vector2 = tower.get_viewport_rect().size

	_root = Control.new()
	_root.size = vp




























	_root.mouse_filter = Control.MOUSE_FILTER_STOP if with_continue else Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	_k = _tower.ui_width() / SMALL_BOX_DIV
	_stage = Node2D.new()
	var bx: float = roundf((vp.x - SMALL.x * _k) * 0.5)
	var by: float = roundf((vp.y - SMALL.y * _k) * 0.5)
	if _align == 2:
		by = roundf(vp.y - SMALL.y * _k - SMALL_FOOT * _tower.SCALE * 0.5)
	elif _align == 0:
		by = 0.0
	_stage.position = Vector2(bx, by)
	_root.add_child(_stage)

	_box = _sprite(_stage, "tut_small_box", Vector2.ZERO)
	_box_node = _stage




	if not with_continue:
		_block = Control.new()
		_block.position = Vector2(bx, by)
		_block.size = SMALL * _k
		_block.mouse_filter = Control.MOUSE_FILTER_STOP
		_block.gui_input.connect(_on_box_input)
		_root.add_child(_block)
	_speaker = _portrait_small(speaker_key)

	var unit: float = _k * _tower.TEXT_SCALE / _tower.SCALE
	var name_text: String = _tower.loc(speaker_key, "")
	if name_text != "":
		_name_node = _tower._text(_stage, name_text, 
			Vector2(SMALL_NAME_BOX.position.x, 
				SMALL.y - SMALL_NAME_BOX.position.y - SMALL_NAME_BOX.size.y
					+ (SMALL_NAME_BOX.size.y - float(SMALL_NAME_FONT) * 0.72) * 0.5) * _k, 
			Color.WHITE, SMALL_NAME_BOX.size.x * unit, SMALL_NAME_FONT)

	var body: String = _tower.loc(text_key, "")
	if body == "":
		body = text_key
	var lines: PackedStringArray = _tower.wrap_lines(body, BODY_FONT, 
		SMALL_BODY_BOX.size.x * unit)


	var block: float = float(lines.size()) * BODY_LINE
	var top: float = SMALL.y - SMALL_BODY_BOX.position.y - SMALL_BODY_BOX.size.y\
	+ (SMALL_BODY_BOX.size.y - block) * 0.5
	_lines.clear()
	_chars = 0
	for n in lines.size():
		var node: Node2D = _tower._text(_stage, lines[n], 
			Vector2(SMALL_BODY_BOX.position.x, top + float(n) * BODY_LINE) * _k, 
			Color.WHITE, 0.0, BODY_FONT)
		if node == null:
			continue
		_lines.append({"node": node, "len": lines[n].length(), "from": _chars})
		_chars += lines[n].length()
	_reveal(0)

	if with_continue:
		var btex: Texture2D = load("res://assets/ui/dialog/dialog_large_button.png") as Texture2D
		if btex != null:
			var bw: = float(btex.get_width())
			var bh: = float(btex.get_height())
			var at: = Vector2(SMALL.x * 0.5 - bw * 0.5, SMALL.y + SMALL_BUTTON_BELOW - bh)
			_button = Sprite2D.new()
			_button.texture = btex
			_button.centered = false
			_button.scale = Vector2(_k, _k)
			_button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			_button.position = (at * _k).round()
			_button.visible = false
			_stage.add_child(_button)
			var label: Node2D = _tower._text(_stage, 
				_tower.loc("kTContinue", "CONTINUE"), 
				Vector2(at.x + LABEL_BOX.position.x, 
					at.y + bh - LABEL_BOX.position.y - LABEL_BOX.size.y
						+ (LABEL_BOX.size.y - float(BODY_FONT) * 0.72) * 0.5) * _k, 
				Color.WHITE, LABEL_BOX.size.x * unit, BODY_FONT)
			if label != null:
				label.visible = false
				_button.set_meta("label", label)
			_button_hit = Button.new()
			_button_hit.flat = true
			_button_hit.focus_mode = Control.FOCUS_NONE
			_button_hit.position = _stage.position + at * _k
			_button_hit.size = Vector2(bw, bh) * _k
			_button_hit.visible = false
			_button_hit.pressed.connect(_on_continue)
			_root.add_child(_button_hit)
	_start_typing()
	set_process(true)



func _portrait_small(key: String) -> Sprite2D:
	var art: String = str(PORTRAIT.get(key, ""))
	if art == "":
		return null
	var h: float = _art_h(art) * SMALL_SPEAKER_SCALE
	var sp: Sprite2D = _sprite(_stage, art, Vector2(SMALL_SPEAKER_AT.x, (SMALL.y - h) * 0.5))
	if sp != null:
		sp.scale = Vector2(_k * SMALL_SPEAKER_SCALE, _k * SMALL_SPEAKER_SCALE)
	return sp














const TALK_SECONDS_PER_FRAME: = 0.075

var _talk: Sprite2D = null
var _talk_frames: = 0
var _talk_t: = 0.0


func _start_talking() -> void :
	var tex: Texture2D = _load("emp_talk")
	if tex == null or _speaker == null:
		return
	var meta: Variant = JSON.parse_string(
		FileAccess.get_file_as_string("res://assets/ui/tutorial/emp_talk.json"))
	if not (meta is Dictionary):
		return
	_talk_frames = int((meta as Dictionary).get("frames", 0))
	if _talk_frames <= 0:
		return
	var fw: float = float((meta as Dictionary).get("w", 120))
	var fh: float = float((meta as Dictionary).get("h", 166))


	var at: Vector2 = _speaker.position + Vector2(63.0, 70.0) * _k
	var atlas: = AtlasTexture.new()
	atlas.atlas = tex
	atlas.region = Rect2(0, 0, fw, fh)
	_talk = Sprite2D.new()
	_talk.texture = atlas
	_talk.centered = false
	_talk.scale = Vector2(_k, _k)
	_talk.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_talk.position = at.round()
	if _animate:
		_talk.modulate = Color(0, 0, 0, 1)
	_stage.add_child(_talk)
	_speaker.visible = false




func _step_talking(delta: float) -> void :
	if _talk == null or not is_instance_valid(_talk) or _talk_frames <= 0:
		return
	_talk_t += delta
	var i: int = int(_talk_t / TALK_SECONDS_PER_FRAME) % _talk_frames
	var a: = _talk.texture as AtlasTexture
	if a != null:
		a.region.position.x = float(i) * a.region.size.x



func _stop_talking() -> void :
	if _talk != null and is_instance_valid(_talk):
		_talk.queue_free()
	_talk = null
	if _speaker != null and is_instance_valid(_speaker):
		_speaker.visible = true






func _on_box_input(event: InputEvent) -> void :

	if ScrollList.is_wheel(event):
		return
	if not (event is InputEventScreenTouch or event is InputEventMouseButton):
		return
	if not event.pressed:
		return
	if _typing:
		_typing = false
		_show_continue()
