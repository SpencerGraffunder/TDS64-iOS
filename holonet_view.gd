extends CanvasLayer
class_name HolonetView



















signal closed





const ENTRY: = Vector2(640, 336)

const PORTRAIT: = Vector2(142, 152)
const PORTRAIT_AT: = Vector2(18, 140)
const PORTRAIT_BIT: = Vector2(70, 23)





const PORTRAIT_SCALE: = 2.5 * (BitCard.BIT_SCALE / 2.0)

const BUBBLE: = Vector2(460, 222)
const BUBBLE_AT: = Vector2(153, 100)

const THUMB: = Vector2(56, 48)
const THUMB_AT: = Vector2(105, 65)


const NAME_BOX: = Rect2(37, 165, 265, 35)
const TIME_BOX: = Rect2(311, 165, 120, 35)
const BODY_BOX: = Rect2(37, 25, 400, 130)
const LIKES_BOX: = Rect2(180, 52, 420, 30)






const NAME_INK: = Color8(191, 241, 255)
const TIME_INK: = Color8(110, 199, 255)
const LIKES_INK: = Color8(110, 199, 255)
const BODY_INK: = Color8(6, 37, 75)




const NAME_FONT: = 36
const TIME_FONT: = 36
const LIKES_FONT: = 36




const BODY_FONT: = 56



const BODY_LINE: = 36.0








const BODY_RISE: = -1.0

const TITLE_BAR_DROP: = 1.3













const INK_DROP: = 8.3
const EMPTY_FONT: = 28

var _tower: Node
var _u: = 1.0
var _root: Control
var _bar_h: = 0.0


func open(tower: Node) -> void :
	_tower = tower
	_u = tower.ui_u()
	layer = 26
	tower.add_child(self)






	var bg_root: = Control.new()
	tower.fit_screen_bg(bg_root)
	add_child(bg_root)



	GlowBackground.make(bg_root, tower)

	var vp: Vector2 = tower.ui_vp()
	_root = Control.new()
	_root.size = vp
	_root.position = tower.ui_origin()
	add_child(_root)







	_bar_h = _tower._title_bar(bg_root, _tower.loc("kHolonet", "Holonet"))
	_fill()










func rows() -> Array:
	var out: Array = (_tower._save.holonet as Array).duplicate()
	out.reverse()
	return out


func _fill() -> void :
	var vp: Vector2 = _tower.ui_vp()










	var top: float = _bar_h * TITLE_BAR_DROP * _u
	var col: = StockingView.make_scroller(_root, Vector2(0, top), 
		Vector2(vp.x, vp.y - top - _tower.HUD_BAR_H * _u), 0)
	var list: = rows()
	if list.is_empty():
		var holder: = Control.new()
		holder.custom_minimum_size = Vector2(vp.x, ENTRY.y * _u * 0.5)
		col.add_child(holder)
		var w: float = vp.x * _tower.TEXT_SCALE / _tower.SCALE
		_tower._text(holder, "THE HOLONET IS QUIET", Vector2(0, 40.0 * _u), Color.WHITE, w, 
			EMPTY_FONT)
		_tower._text(holder, "YOUR BITIZENS WILL HAVE THINGS TO SAY", Vector2(0, 84.0 * _u), 
			Color(1, 1, 1, 0.7), w, LIKES_FONT)
		return
	var now: = Time.get_unix_time_from_system()
	for e_any in list:
		_entry(col, e_any, now)



func _up(y: float) -> float:
	return ENTRY.y - y











func _boxed(host: Node, at: Vector2, box: Rect2, h: float, text: String, ink: Color, 
		font: int, centre: = true) -> void :
	var span: float = box.size.x * _u * _tower.TEXT_SCALE / _tower.SCALE


	var px: int = _tower.fit_font(text, font, span)
	_tower._text(host, text, 
		(at + Vector2(box.position.x, h - box.position.y - box.size.y + INK_DROP)) * _u, ink, 
		span if centre else 0.0, px)


func _entry(col: VBoxContainer, e: Dictionary, now: float) -> void :
	var vp: Vector2 = _tower.ui_vp()
	var holder: = Control.new()
	holder.custom_minimum_size = Vector2(vp.x, ENTRY.y * _u)
	holder.mouse_filter = Control.MOUSE_FILTER_PASS
	holder.set_meta("holonet_entry", str(e.get("kind", "")))
	col.add_child(holder)

	_piece(holder, "bb_container", Vector2.ZERO)
	var box_at: = Vector2(PORTRAIT_AT.x, _up(PORTRAIT_AT.y + PORTRAIT.y))
	_piece(holder, "bb_bit_box", box_at)
	var bubble_at: = Vector2(BUBBLE_AT.x, _up(BUBBLE_AT.y + BUBBLE.y))
	_piece(holder, "bb_textbubble", bubble_at)

	_piece(holder, "bb_thumbsup", Vector2(THUMB_AT.x, _up(THUMB_AT.y) - THUMB.y * 0.5))



	var art: Node2D = _tower.make_unique(int(e.get("seed", 0)))
	if art == null:
		var g: Node2D = preload("res://generic_bitizen.gd").new()
		if g.generate(str(e.get("race", "human")), int(e.get("seed", 0)), 
				bool(e.get("female", false)), str(e.get("costume", ""))):
			art = g
	if art != null:


		art.scale = Vector2(_u, _u) * PORTRAIT_SCALE
		art.position = (box_at + Vector2(PORTRAIT_BIT.x - 12.0 * PORTRAIT_SCALE, 
			PORTRAIT.y - PORTRAIT_BIT.y - 24.0 * PORTRAIT_SCALE)) * _u
		holder.add_child(art)


	_boxed(holder, bubble_at, NAME_BOX, BUBBLE.y, str(e.get("name", "")), NAME_INK, NAME_FONT, 
		false)

	var when : String = _tower.loc("ks ago", "%1$s ago").replace(
		"%1$s", Holonet.time_string(now - float(e.get("at", now)), _tower))
	_boxed(holder, bubble_at, TIME_BOX, BUBBLE.y, when , TIME_INK, TIME_FONT)




	var lines: Array = ConfirmDialog.wrap_to(str(e.get("text", "")), 
		BODY_BOX.size.x * _u * _tower.TEXT_SCALE / _tower.SCALE, BODY_FONT, _tower)




	var first: float = _up(BUBBLE_AT.y + BODY_BOX.position.y + BODY_BOX.size.y)\
	+ (BODY_BOX.size.y - float(lines.size()) * BODY_LINE) * 0.5 - BODY_RISE
	for i in lines.size():
		_tower._text(holder, str(lines[i]), 
			Vector2(BUBBLE_AT.x + BODY_BOX.position.x, first + BODY_LINE * float(i)) * _u, 
			BODY_INK, BODY_BOX.size.x * _u * _tower.TEXT_SCALE / _tower.SCALE, BODY_FONT)


	_boxed(holder, Vector2.ZERO, LIKES_BOX, ENTRY.y, 
		_tower.loc("kDbitizensLikeThis", "%d BITIZENS LIKE THIS")
			%Holonet.likes_for(int(e.get("seed", 0)), str(e.get("text", ""))), 
		LIKES_INK, LIKES_FONT)


func _piece(parent: Control, name: String, at: Vector2) -> void :
	var tex: Texture2D = load("res://assets/ui/holonet/%s.png" % name)
	if tex == null:
		return
	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(_u, _u)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.position = at * _u
	parent.add_child(sp)


func close_view() -> void :
	closed.emit()
	queue_free()
