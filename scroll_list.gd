extends ScrollContainer
class_name ScrollList













const TAP_SLOP: = 12.0












const FLING_FRICTION: = 3.0
const FLING_STOP: = 24.0
const FLING_SMOOTHING: = 0.55

































const SETTLE_RATE: = 14.0

var _drag: = false
var _moved: = 0.0
var _vel: = 0.0

var _drag_dy: = 0.0


var _pos: = 0.0


func _ready() -> void :
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	clip_contents = true
	get_v_scroll_bar().modulate = Color(1, 1, 1, 0)



func swallowed_drag() -> bool:
	return _moved > TAP_SLOP


func _max_scroll() -> float:
	var content: = 0.0
	for c in get_children():
		if c is Control and not (c is ScrollBar):
			content = maxf(content, (c as Control).size.y)
	return maxf(0.0, content - size.y)














var _touching: = false






static func is_wheel(e: InputEvent) -> bool:
	if not (e is InputEventMouseButton):
		return false
	var b: int = (e as InputEventMouseButton).button_index
	return b == MOUSE_BUTTON_WHEEL_UP or b == MOUSE_BUTTON_WHEEL_DOWN\
	or b == MOUSE_BUTTON_WHEEL_LEFT or b == MOUSE_BUTTON_WHEEL_RIGHT




const WHEEL_STEP: = 110.0


func _gui_input(e: InputEvent) -> void :


	if is_wheel(e):
		if (e as InputEventMouseButton).pressed:
			var up: bool = (e as InputEventMouseButton).button_index == MOUSE_BUTTON_WHEEL_UP


			_pos += - WHEEL_STEP if up else WHEEL_STEP
			_vel = 0.0
			_apply()
		accept_event()
		return
	if e is InputEventScreenTouch:
		_touching = e.pressed
	if e is InputEventScreenTouch or e is InputEventMouseButton:
		if e.pressed:
			_drag = true
			_moved = 0.0
			_vel = 0.0
			_drag_dy = 0.0
		else:
			_drag = false
	elif _drag and (e is InputEventScreenDrag
			or (e is InputEventMouseMotion and not _touching)):
		var dy: float = e.relative.y
		_moved += absf(dy)








		_pos -= dy
		_apply()
		_vel = - dy / maxf(get_process_delta_time(), 0.0001)
		accept_event()


func _process(delta: float) -> void :



	if not _drag:
		var over: = over()
		if not is_zero_approx(over):
			_pos = move_toward(_pos, _pos - over, absf(over) * SETTLE_RATE * delta + 1.0)
	_apply()




	if _drag:
		if delta > 0.0:
			_vel = lerpf(_vel, _drag_dy / delta, FLING_SMOOTHING)
			_drag_dy = 0.0
		return
	if is_zero_approx(_vel):
		return




	if not is_zero_approx(over()):
		_vel = 0.0
		return
	_pos += _vel * delta
	_vel *= exp( - FLING_FRICTION * delta)
	if absf(_vel) < FLING_STOP:
		_vel = 0.0
	_apply()




func over() -> float:
	return _pos - clampf(_pos, 0.0, _max_scroll())













func scroll_to(px: float) -> void :
	_pos = clampf(px, 0.0, _max_scroll())
	_vel = 0.0
	_apply()









func offset_to_show(top: float, bottom: float) -> float:
	var at: = _pos
	if bottom > at + size.y:
		at = bottom - size.y
	if top < at:
		at = top
	return clampf(at, 0.0, _max_scroll())












func _apply() -> void :
	var lim: = _max_scroll()
	scroll_vertical = 0 if lim <= 0.0 else int(roundf(clampf(_pos, 0.0, lim)))
	for c in get_children():
		if c is Control and not (c is ScrollBar):
			(c as Control).position.y = - _pos
