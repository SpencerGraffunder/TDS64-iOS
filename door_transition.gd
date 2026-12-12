extends CanvasLayer













































const ART: = Vector2(320.0, 520.0)
const DESIGN_H: = 480.0
const SECONDS: = 0.2











const HOLD_SECONDS: = 0.005
const EASE_RATE: = 2.0

var _sprite: Sprite2D
var _done: Callable



static func play(host: Node, done: = Callable()) -> Node:
	var d = (load("res://door_transition.gd") as GDScript).new()
	d._done = done
	host.add_child(d)
	return d


func _ready() -> void :

	layer = 128
	var tex: Texture2D = load("res://assets/ui/tooth_door.png")
	if tex == null:
		queue_free()
		return
	var vp: Vector2 = get_viewport().get_visible_rect().size
	_sprite = Sprite2D.new()
	_sprite.texture = tex
	_sprite.centered = false
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


	var k: = Vector2(vp.x / ART.x, vp.y / DESIGN_H)
	_sprite.scale = k
	var height: float = ART.y * k.y
	_sprite.position = Vector2(0.0, - height)
	add_child(_sprite)




	var eat: = Control.new()
	eat.set_anchors_preset(Control.PRESET_FULL_RECT)
	eat.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(eat)

	var t: = create_tween()
	t.tween_property(_sprite, "position:y", 0.0, SECONDS).set_ease(Tween.EASE_OUT)\
	.set_trans(Tween.TRANS_QUAD)
	t.tween_interval(HOLD_SECONDS)


	t.tween_callback( func() -> void :
		if _done.is_valid():
			_done.call())
	t.tween_property(_sprite, "position:y", - height, SECONDS).set_ease(Tween.EASE_IN)\
	.set_trans(Tween.TRANS_QUAD)
	t.tween_callback(queue_free)
