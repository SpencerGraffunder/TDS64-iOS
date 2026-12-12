extends Node2D
class_name FloorDoor










const OPEN_SECONDS: = 1.0








































const HOLD_SECONDS: = 2.0


















const HOLD_TOLERANCE: = 1.0 / 30.0

enum State{SHUT, OPENING, HOLDING, CLOSING}

var _rect: = Rect2()
var _sprite: Sprite2D
var _state: State = State.SHUT
var _t: = 0.0
var _waiting: Array = []


func setup(rect: Rect2) -> void :
	_rect = rect
	var px: = Image.create(1, 1, false, Image.FORMAT_RGBA8)
	px.set_pixel(0, 0, Color.WHITE)
	_sprite = Sprite2D.new()
	_sprite.texture = ImageTexture.create_from_image(px)
	_sprite.centered = false
	_sprite.modulate = Color(0, 0, 0)
	_sprite.visible = false
	add_child(_sprite)



















func admit(entrant: = Callable()) -> void :
	match _state:
		State.HOLDING:
			_t = 0.0
			if entrant.is_valid():
				entrant.call()
			return
		State.CLOSING:









			_t = OPEN_SECONDS - _t
			_state = State.OPENING
		State.SHUT:
			_state = State.OPENING
			_t = 0.0
		State.OPENING:
			pass
	if entrant.is_valid():
		_waiting.append(entrant)



func cycle() -> void :
	admit()














func _release_all() -> void :
	while not _waiting.is_empty():
		var cb: Callable = _waiting.pop_front()
		if cb.is_valid():
			cb.call()

















func queued() -> int:
	return _waiting.size()


func is_open() -> bool:
	return _state == State.HOLDING or _state == State.OPENING


func _process(delta: float) -> void :
	if _state == State.SHUT:
		return
	_t += delta
	match _state:
		State.OPENING:
			if _t >= OPEN_SECONDS:

				_state = State.HOLDING
				_t = 0.0
				_release_all()
		State.HOLDING:


			if _t >= HOLD_SECONDS + HOLD_TOLERANCE:
				_state = State.CLOSING
				_t = 0.0
		State.CLOSING:
			if _t >= OPEN_SECONDS:




				_state = State.SHUT
				_t = 0.0
	_sync()



func openness() -> float:
	match _state:
		State.OPENING:
			return clampf(_t / OPEN_SECONDS, 0.0, 1.0)
		State.HOLDING:
			return 1.0
		State.CLOSING:
			return clampf(1.0 - _t / OPEN_SECONDS, 0.0, 1.0)
	return 0.0


func _sync() -> void :
	if _sprite == null:
		return
	var open: = openness()
	_sprite.visible = open > 0.0
	if not _sprite.visible:
		return
	var w: float = _rect.size.x * open
	_sprite.position = Vector2(_rect.position.x + (_rect.size.x - w) * 0.5, _rect.position.y)
	_sprite.scale = Vector2(w, _rect.size.y)
