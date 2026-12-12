class_name TutorialArrow
extends Sprite2D




















const LEG_SECONDS: = 0.5

const TRAVEL: = 10.0




const Z_TOP: = 4096

var _home: = Vector2.ZERO
var _axis: = Vector2.RIGHT





var _unit: = 1.0
var _t: = 0.0


























const FLOOR_ARROW_SCALE: = 0.125

const FLOOR_ARROW_TIP: = -2.0


static func on_floor(holder: Node2D, floor_h: float) -> TutorialArrow:
	var tex: Texture2D = load("res://assets/ui/tutorial/tutorial_arrow.png")
	var w: float = (tex.get_size().x if tex != null else 146.0) * FLOOR_ARROW_SCALE
	return _make(holder, Vector2(FLOOR_ARROW_TIP - w, floor_h * 0.5), Z_TOP, 
		FLOOR_ARROW_SCALE, Vector2(0.0, 0.5), Vector2.LEFT)



























static func on_button(btn: Control, u: float) -> TutorialArrow:
	return _make(btn, Vector2(btn.size.x * 0.5, 0.0), Z_TOP, 0.5 * u, 
		Vector2(0.5, 0.5), Vector2.UP, 90.0, u)






















static func beside_button(btn: Control, u: float) -> TutorialArrow:
	return _make(btn, Vector2(-30.0 * u, -70.0 * u), Z_TOP, 0.5 * u, 
		Vector2(1.0, 1.0), Vector2.DOWN, 90.0, u)






static func above_tab(btn: Control) -> TutorialArrow:
	return _make(btn, Vector2(btn.size.x * 0.5, - btn.size.y), Z_TOP, 1.0, 
		Vector2(0.5, 1.0), Vector2.UP, 90.0)





static func at_screen(tower: Node, at: Vector2, ss: float) -> TutorialArrow:
	var layer: = tower.get_node_or_null("Hud")
	return _make(layer if layer != null else tower, at, Z_TOP, ss * 0.375, 
		Vector2(1.0, 0.5), Vector2.LEFT, 0.0, ss)









static func under_button(btn: Control, u: float) -> TutorialArrow:
	return _make(btn, Vector2(btn.size.x * 0.5, btn.size.y), Z_TOP, u, 
		Vector2(1.0, 0.5), Vector2.DOWN, -90.0, u)























static func above_button(btn: Control, u: float) -> TutorialArrow:
	return _make(btn, Vector2(btn.size.x * 0.5, - btn.size.y * 0.5), Z_TOP, 0.5 * u, 
		Vector2(0.5, 0.5), Vector2.UP, 90.0, u)

















static func beside(parent: Node, at: Vector2, size: Vector2, u: float) -> TutorialArrow:
	var a: = _make(parent, at + Vector2(size.x * 1.2, size.y * 0.5), Z_TOP, u, 
		Vector2(0.0, 0.5), Vector2.RIGHT, 0.0, u)
	if a != null:
		a.flip_h = true
	return a









































static func above_card(row: Control, card_left: float, card: Vector2, u: float) -> TutorialArrow:
	var tex: Texture2D = load("res://assets/ui/tutorial/tutorial_arrow.png")
	var aw: float = tex.get_size().x if tex != null else 146.0
	return _make(row, Vector2(card_left + (card.x * 0.5 - aw * 0.5) * u, -15.0 * u), 
		Z_TOP, u, Vector2(0.5, 1.0), Vector2.UP, 90.0, u)





















static func on_hurry(btn: Control, u: float) -> TutorialArrow:
	return _make(btn, Vector2(140.0 * u, btn.size.y - 120.0 * u), Z_TOP, 0.5 * u, 
		Vector2(0.5, 1.0), Vector2.DOWN, 90.0, u)



























static func on_lift(frame: Control, u: float) -> TutorialArrow:
	var a: = _make(frame, Vector2(220.0 * u, frame.size.y * 0.25), Z_TOP, 0.5 * u, 
		Vector2(1.0, 0.5), Vector2.LEFT, 0.0, u)
	if a != null:
		a.flip_h = true
	return a




































static func on_note(btn: Control, ss: float, bar_px: float) -> TutorialArrow:
	var a: = _make(btn, Vector2(75.0 * ss, btn.size.y - 0.55 * bar_px), Z_TOP, ss * 0.25, 
		Vector2(1.0, 1.0), Vector2.RIGHT, 0.0, ss)
	if a != null:
		a.flip_h = true
	return a


static func _make(parent: Node, at: Vector2, z: int, sc: float, 
		anchor: Vector2, axis: Vector2, turn: = 0.0, unit: = 1.0) -> TutorialArrow:
	if parent == null or not is_instance_valid(parent):
		return null
	var tex: Texture2D = load("res://assets/ui/tutorial/tutorial_arrow.png")
	if tex == null:
		return null
	var a: = TutorialArrow.new()
	a.texture = tex
	a.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


	a.centered = false
	a.offset = - tex.get_size() * anchor
	a.scale = Vector2(sc, sc)
	a.position = at
	a.rotation_degrees = turn
	a.z_index = z
	a._home = at
	a._axis = axis
	a._unit = unit
	parent.add_child(a)
	return a






func _process(delta: float) -> void :
	_t = fmod(_t + delta, LEG_SECONDS * 2.0)
	var d: float = _t / LEG_SECONDS
	position = _home + _axis * TRAVEL * _unit * (d if d <= 1.0 else 2.0 - d)
