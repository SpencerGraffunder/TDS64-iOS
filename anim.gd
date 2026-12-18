extends Node2D
class_name Anim























signal finished

var _frames: Array[Texture2D] = []
var _delay: = 0.1
var _loop: = true
var _t: = 0.0
var _i: = 0
var _sprite: Sprite2D








var clock_synced: = false





















const SETTLE_DELTA: = 1.0 / 30.0
const SETTLE_MAX: = 0.5
var _hold: = 0.0
var _settled: = false

var _done: = false




func play(dir: String, anim_name: String, delay: float, scale_to: float = 1.0, 
		loop: = true) -> bool:
	_delay = delay
	_loop = loop
	_frames.clear()
	var i: = 0
	while true:
		var path: = "res://assets/ui/%s/%s_%02d.png" % [dir, anim_name, i]
		if not ResourceLoader.exists(path):
			break
		var tex: Texture2D = load(path)
		if tex == null:
			break
		_frames.append(tex)
		i += 1
	if _frames.is_empty():
		return false
	_sprite = Sprite2D.new()
	_sprite.centered = false
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.scale = Vector2(scale_to, scale_to)
	_sprite.texture = _frames[0]
	add_child(_sprite)
	return true












func finish() -> void :
	if _loop or _frames.is_empty() or _done:
		return
	_done = true
	_i = _frames.size() - 1
	_sprite.texture = _frames[_i]
	set_process(false)
	finished.emit()


func frame_size() -> Vector2:
	return _frames[0].get_size() if not _frames.is_empty() else Vector2.ZERO


func _process(delta: float) -> void :
	if _frames.size() < 2 or _sprite == null:
		return
	if clock_synced and _loop:
		_sprite.texture = _frames[int(Time.get_ticks_msec() / (_delay * 1000.0))
			%_frames.size()]
		return











	if not _settled and not _loop:
		_hold += delta
		if delta > SETTLE_DELTA and _hold < SETTLE_MAX:
			return
		_settled = true
	_t += minf(delta, _delay)
	while _t >= _delay:
		_t -= _delay
		_i += 1
		if _i >= _frames.size():
			if not _loop:
				_i = _frames.size() - 1
				set_process(false)
				_done = true
				finished.emit()
				break
			_i = 0
	_sprite.texture = _frames[_i]
