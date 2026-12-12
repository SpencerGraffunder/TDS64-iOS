extends Node2D













const WALK_MS: = 250
const BOB_MS: = 500
const BLINK_HIDE_MS: = 200
const TALK_MS: = 1000


const BOBBING: = ["head", "eyes", "mouth"]

@export var walking: = false
@export var blinking: = true

var _foot: = 0
var _bob: = 0
var _talking: = false
var _base_pos: = {}


func _ready() -> void :
	for child in get_children():
		if child is Sprite2D:
			_base_pos[child.name] = child.position

	var m: = get_node_or_null("mouth") as Sprite2D
	if m != null:
		m.visible = false
	_apply()
	_loop_walk()
	_loop_bob()
	_loop_blink()
	_loop_talk()






func _alive() -> bool:
	return is_inside_tree() and get_tree() != null


func _loop_walk() -> void :
	while true:
		if not _alive():
			return
		await get_tree().create_timer(WALK_MS / 1000.0).timeout
		if walking:
			_foot = 1 - _foot
			_apply()
		elif _foot != 0:
			_foot = 0
			_apply()


func _loop_bob() -> void :
	while true:
		if not _alive():
			return
		await get_tree().create_timer(BOB_MS / 1000.0).timeout
		if walking:
			_bob = 1 - _bob
			_apply()
		elif _bob != 0:
			_bob = 0
			_apply()


func _loop_blink() -> void :
	while true:

		if not _alive():
			return
		await get_tree().create_timer(randf_range(1.5, 5.0)).timeout
		if not blinking:
			continue
		var eyes: = get_node_or_null("eyes") as Sprite2D
		if eyes == null or _talking:
			continue
		eyes.visible = false
		if not _alive():
			return
		await get_tree().create_timer(BLINK_HIDE_MS / 1000.0).timeout
		if not _talking:
			eyes.visible = true





func _loop_talk() -> void :
	while true:
		if not _alive():
			return
		await get_tree().create_timer(randf_range(3.0, 9.0)).timeout
		var m: = get_node_or_null("mouth") as Sprite2D
		var e: = get_node_or_null("eyes") as Sprite2D
		if m == null:
			continue
		_talking = true
		m.visible = true
		if e != null:
			e.visible = false
		if not _alive():
			return
		await get_tree().create_timer(TALK_MS / 1000.0).timeout
		m.visible = false
		if e != null:
			e.visible = true
		_talking = false


func _apply() -> void :
	for child in get_children():
		if not (child is Sprite2D):
			continue
		var s: = child as Sprite2D

		if s.name == "feet0":
			s.visible = _foot == 0
		elif s.name == "feet1":
			s.visible = _foot == 1

		var base: Vector2 = _base_pos.get(s.name, Vector2.ZERO)
		s.position = base + Vector2(0, _bob) if s.name in BOBBING else base
