extends CanvasLayer
class_name DecorEventHelpView















































































signal closed


const BUBBLE: = Vector2(606, 621)
const GRADIENT: = Vector2(638, 565)

const TITLE_BOX: = Rect2(30, 545, 550, 50)
const TITLE_SC: = 3.0
const BODY_BOX: = Rect2(40, 170, 525, 350)
const BODY_SC: = 3.0

const DROID_AT: = Vector2(500, -140)
const DROID_SC: = 3.5
const OFFICER_AT: = Vector2(100, -55)

const BUTTON: = Vector2(326, 76)
const BUTTON_Y: = 50.0
const BUTTON_CAP: = Rect2(12, 18, 315, 60)
const BUTTON_SC: = 2.5


const GRADIENT_DROP: = 1.6

const BAR_LIFT: = 1.1





const DROID_BOX: = 168.0

var _tower: Node = null
var _root: Control = null
var _u: = 1.0
var _bare: = false


func _frame(dir: String, name: String) -> Texture2D:
	return load("res://assets/ui/%s/%s.png" % [dir, name]) as Texture2D



func open(tower: Node, bare: = false) -> void :
	_tower = tower
	_bare = bare
	_u = tower.ui_u()


	layer = 28
	tower.add_child(self)





	tower._save.decor_seen_help = true
	tower._dirty = true




	var vp: Vector2 = tower.ui_vp()
	var bg_root: = Control.new()
	tower.fit_screen_bg(bg_root)
	add_child(bg_root)
	_root = Control.new()
	_root.size = vp
	_root.position = tower.ui_origin()
	add_child(_root)
	if not bare:
		GlowBackground.make(bg_root, tower)
	else:





		var stop: = Control.new()
		stop.size = vp
		stop.mouse_filter = Control.MOUSE_FILTER_STOP
		_root.add_child(stop)

	var bubble_tex: = _frame("decoreventhelplayer", "text_bubble")
	var grad_tex: = _frame("tutorial", "tut_gradient_bg")
	if bubble_tex == null:
		return













	var bar_h: = _title_bar_height()
	var bubble_top: float = bar_h * BAR_LIFT
	var bubble_y: float = bubble_top + BUBBLE.y * _u
	var bubble: = Node2D.new()
	bubble.position = Vector2(roundf(vp.x * 0.5 - BUBBLE.x * _u * 0.5), roundf(bubble_top))


	if grad_tex != null:
		var g: = Sprite2D.new()
		g.texture = grad_tex
		g.centered = false
		g.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		g.scale = Vector2(_u, _u)


		g.position = Vector2(roundf(vp.x * 0.5 - GRADIENT.x * _u * 0.5), 
			roundf(bubble_top + (BUBBLE.y * _u) / GRADIENT_DROP))
		_root.add_child(g)
	_root.add_child(bubble)
	var b: = Sprite2D.new()
	b.texture = bubble_tex
	b.centered = false
	b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	b.scale = Vector2(_u, _u)
	_bubble = bubble
	bubble.add_child(b)
	_build(bubble)


var _bubble: Node2D = null



func _title_bar_height() -> float:
	var bar: Texture2D = load("res://assets/ui/hud/top_bar.png")
	if bar == null:
		return 0.0
	var vp: Vector2 = _tower.get_viewport_rect().size
	return bar.get_size().y * (vp.x / bar.get_size().x)


func _build(bubble: Node2D) -> void :
	TextBox.boxed(_tower, bubble, TITLE_BOX, 
		_tower.loc("kImpOffTitle", "Imperial Officer"), Color.WHITE, TITLE_SC, _u, BUBBLE.y)
	TextBox.boxed(_tower, bubble, BODY_BOX, 
		_tower.loc("kDecoratorMenuInfo", 
			"Are you ready to witness the power of a fully decorated battle station? \n\n Deliver Decorator Droids to adorn your levels, and earn limited edition rewards!"), 
		Color.WHITE, BODY_SC, _u, BUBBLE.y)


	var officer: = _frame("tutorial", "tut_officer")
	if officer != null:
		var sp: = Sprite2D.new()
		sp.texture = officer



		sp.centered = true
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sp.scale = Vector2(_u, _u)
		sp.position = (TextBox.at(OFFICER_AT, Vector2.ZERO, Vector2(0.5, 0.5), BUBBLE) * _u).round()
		bubble.add_child(sp)
	var droid: Node2D = _tower.make_worker({
		"race": Vip.race_for(Vip.Kind.DECORATOR, _tower.active_event()), "seed": Vip.Kind.DECORATOR, "female": false})
	if droid != null:
		bubble.add_child(droid)
		var db: Rect2 = Reward.drawn_bounds(droid)
		if db.size.y > 0.0:
			var k: float = DROID_BOX / db.size.y
			droid.scale = Vector2(k, k) * _u
			droid.position = ((Vector2(DROID_AT.x, BUBBLE.y - DROID_AT.y)
				- Vector2((db.position.x + db.size.x * 0.5) * k, 
					(db.position.y + db.size.y) * k)) * _u).round()


	var btn: Texture2D = load("res://assets/ui/album/album_buy_bttn_large.png")
	var bnode: = Node2D.new()
	bnode.position = (TextBox.at(Vector2(BUBBLE.x * 0.5, BUTTON_Y), BUTTON, 
		Vector2(0.5, 0.0), BUBBLE) * _u).round()
	bubble.add_child(bnode)
	if btn != null:
		var bs: = Sprite2D.new()
		bs.texture = btn
		bs.centered = false
		bs.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		bs.scale = Vector2(_u, _u)
		bnode.add_child(bs)
	TextBox.boxed(_tower, bnode, BUTTON_CAP, _tower.loc("kTContinue", "CONTINUE"), 
		Color.WHITE, BUTTON_SC, _u, BUTTON.y)
	var press: = Button.new()
	press.flat = true
	press.size = BUTTON * _u
	press.position = bnode.position + Vector2(_bubble.position)
	press.pressed.connect(close_view)
	_root.add_child(press)



func close_view() -> void :
	closed.emit()
	queue_free()
