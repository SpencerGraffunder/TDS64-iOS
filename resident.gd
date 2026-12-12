extends Node2D
class_name Resident














const WALK_SPEED: = 14.0
const BODY_W: = 24




const LEFT_X: = 30.0
const RIGHT_X: = 138.0


const PAUSE_MIN: = 1.5
const PAUSE_MAX: = 6.0
const MIN_TRIP: = 12.0

var _body: Node2D
var _x: = 0.0
var _target: = 0.0
var _pause: = 0.0
var _rng: = RandomNumberGenerator.new()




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


func _process(delta: float) -> void :
	if _pause > 0.0:
		_pause -= delta
		if _pause <= 0.0:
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
