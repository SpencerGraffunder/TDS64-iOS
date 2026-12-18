extends Node2D
class_name Resident














const WALK_SPEED: = 14.0
const BODY_W: = 24




const LEFT_X: = 30.0
const RIGHT_X: = 138.0


const PAUSE_MIN: = 1.5
const PAUSE_MAX: = 6.0
const MIN_TRIP: = 12.0






const MOVE_SPEED: = WALK_SPEED


static var move_speed: float = MOVE_SPEED




enum Mode{WANDER, ENTERING, LEAVING}

var _body: Node2D
var _mode: int = Mode.WANDER
var _speed: = WALK_SPEED
var _x: = 0.0
var _target: = 0.0
var _pause: = 0.0
var _rng: = RandomNumberGenerator.new()





var hold: = false




func start(body: Node2D, at_x: float, stand_y: float, seed_value: int) -> void :
	_body = body
	_rng.seed = seed_value
	_x = at_x
	_target = at_x
	position = Vector2(_x, stand_y)
	add_child(_body)
	_face(1.0)
	_set_walking(false)
	_pause = _rng.randf_range(PAUSE_MIN, PAUSE_MAX)





func _face(dir: float) -> void :
	if _body == null:
		return
	if dir > 0.0:
		_body.scale.x = -1.0
		_body.position.x = BODY_W
	else:
		_body.scale.x = 1.0
		_body.position.x = 0.0


func _set_walking(on: bool) -> void :
	if _body == null:
		return
	if _body.has_method("set_walking"):
		_body.set_walking(on)
	elif "walking" in _body:
		_body.walking = on


func _pick_target() -> void :


	for _try in 4:
		var want: float = _rng.randf_range(LEFT_X, RIGHT_X)
		if absf(want - _x) >= MIN_TRIP:
			_target = want
			return
	_target = LEFT_X if _x > (LEFT_X + RIGHT_X) * 0.5 else RIGHT_X





func enter_to(spot: float) -> void :
	_walk_to(spot, Mode.ENTERING)



func leave(exit_x: float) -> void :
	_walk_to(exit_x, Mode.LEAVING)


func mode() -> int:
	return _mode


func _walk_to(x: float, m: int) -> void :
	_mode = m
	_target = x
	_pause = 0.0
	_speed = move_speed
	_face(signf(_target - _x) if _target != _x else 1.0)
	_set_walking(true)


func _process(delta: float) -> void :
	if _mode != Mode.WANDER:
		var d: float = signf(_target - _x)
		_x += _speed * delta * d
		if d == 0.0 or (d > 0.0 and _x >= _target) or (d < 0.0 and _x <= _target):
			_x = _target
			position.x = _x
			if _mode == Mode.LEAVING:
				set_process(false)
				queue_free()
				return

			_mode = Mode.WANDER
			_set_walking(false)
			_pause = _rng.randf_range(PAUSE_MIN, PAUSE_MAX)
		position.x = _x
		return
	if _pause > 0.0:
		_pause -= delta
		if _pause <= 0.0 and hold:
			_pause = 0.001
		elif _pause <= 0.0:
			_pick_target()
			_face(signf(_target - _x))
			_set_walking(true)
		return

	var dir: float = signf(_target - _x)
	_x += WALK_SPEED * delta * dir


	if (dir > 0.0 and _x >= _target) or (dir < 0.0 and _x <= _target):
		_x = _target
		_set_walking(false)
		_pause = _rng.randf_range(PAUSE_MIN, PAUSE_MAX)
	position.x = _x






func walk_state() -> Dictionary:
	return {"x": _x, "target": _target, "pause": _pause, 

		"dir": 1.0 if (_body != null and _body.scale.x < 0.0) else -1.0, 
		"rng": _rng.state, "mode": _mode, "speed": _speed}



func restore_walk(s: Dictionary) -> void :
	_x = float(s.get("x", _x))
	_target = float(s.get("target", _x))
	_pause = float(s.get("pause", _pause))
	if s.has("rng"):
		_rng.state = int(s["rng"])
	_mode = int(s.get("mode", Mode.WANDER))
	_speed = float(s.get("speed", WALK_SPEED))
	position.x = _x
	_face(float(s.get("dir", 1.0)))
	_set_walking(_pause <= 0.0 or _mode != Mode.WANDER)





func set_body(body: Node2D) -> void :
	if body == null:
		return
	var dir: = 1.0 if (_body != null and _body.scale.x < 0.0) else -1.0
	if _body != null and is_instance_valid(_body):
		remove_child(_body)
		_body.queue_free()
	_body = body
	add_child(_body)
	_face(dir)
	_set_walking(_pause <= 0.0 or _mode != Mode.WANDER)
