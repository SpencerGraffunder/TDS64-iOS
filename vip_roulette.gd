extends CanvasLayer
class_name VipRoulette





































const RADIUS: = 140.0
const BASE_ANGLE: = - PI / 2.0
const SPIN_PER_FRAME: = PI / 10.0
const FRAMES: = 60
const FACE_SCALE: = 1.5


const CELL: = 24.0
const WHEEL_FROM: = 0.1
const WHEEL_TO: = 0.8
const WHEEL_SECS: = 0.5
const WIN_SCALE: = 4.0
const WIN_SECS: = 0.5
const CLOSE_AFTER: = 1.0


const SPIN_SECS: = float(FRAMES) / 60.0

var _tower: Node
var _wheel: Node2D
var _faces: Array[Node2D] = []
var _t: = 0.0
var _frame: = 0
var _done: = false

signal closed


func open(tower: Node, kind: int) -> bool:
	_tower = tower
	layer = 30
	tower.add_child(self)
	var vp: Vector2 = tower.get_viewport_rect().size
	var root: = Control.new()
	root.size = vp
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root)

	var black: = ColorRect.new()
	black.color = Color(0, 0, 0, 1)
	black.size = vp
	root.add_child(black)

	_wheel = Node2D.new()
	_wheel.position = vp * 0.5
	root.add_child(_wheel)




	var kinds: Array = []
	for k in Vip.NAMES:
		kinds.append(int(k))
	if kinds.is_empty():
		return false
	var chosen: int = kinds.find(kind)
	if chosen < 0:
		chosen = randi() % kinds.size()
	var u: float = tower.ui_u()
	for i in kinds.size():
		var k2: int = int(kinds[(i + chosen) % kinds.size()])









		var race2: String = Vip.race_for(k2, _tower.active_event())
		if race2 == "" and k2 == Vip.Kind.DECORATOR:
			race2 = str(Vip.DECOR_RACE["de001"])
		var face: Node2D = tower.make_worker({
			"race": race2, "seed": k2, "female": false})
		if face == null:
			continue












		var pivot: = Node2D.new()
		pivot.scale = Vector2(FACE_SCALE * u, FACE_SCALE * u)
		face.position = Vector2( - CELL * 0.5, - CELL)
		pivot.add_child(face)
		_wheel.add_child(pivot)
		_faces.append(pivot)
	if _faces.is_empty():
		return false

	_wheel.scale = Vector2(WHEEL_FROM * u, WHEEL_FROM * u)
	var grow: = _wheel.create_tween()
	grow.tween_property(_wheel, "scale", Vector2(WHEEL_TO * u, WHEEL_TO * u), WHEEL_SECS)
	_place(0)
	set_process(true)
	return true


func _process(delta: float) -> void :
	_t += delta
	if _done:


		if _t >= CLOSE_AFTER:
			close_view()
		return
	var f: int = mini(FRAMES - 1, int(_t / SPIN_SECS * float(FRAMES)))
	if f != _frame:
		_frame = f
		_place(f)
	if _t < SPIN_SECS:
		return

	_place(FRAMES - 1)
	_done = true
	var u: float = _tower.ui_u()
	var win: = _faces[0].create_tween()
	win.tween_property(_faces[0], "scale", Vector2(WIN_SCALE * u, WIN_SCALE * u), WIN_SECS)





	_t = 0.0



func _place(frame: int) -> void :
	var n: int = _faces.size()
	var step: float = TAU / float(n)
	var spin: float = float(frame + 1) * SPIN_PER_FRAME
	for i in n:
		var th: float = BASE_ANGLE + float(i) * step + spin
		_faces[i].position = Vector2(RADIUS * cos(th), - RADIUS * sin(th))


func close_view() -> void :
	closed.emit()
	queue_free()
