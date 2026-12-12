extends Node2D
class_name TowerTop

















const SCENES: = ["tower_top", "tower_top2", "tower_top3"]




























static func scene_of(owned_n: int, table_n: int) -> String:
	if table_n <= 0:
		return SCENES[0]
	if owned_n * 3 < table_n:
		return SCENES[0]
	if owned_n * 3 < table_n * 2:
		return SCENES[1]
	return SCENES[2]










static func scene_for(tower: Node) -> String:
	return scene_of(DeathStar.owned(tower), DeathStar.table_size(tower))

var _sprites: Array[Sprite2D] = []
var _atlases: Array[AtlasTexture] = []
var _layers: Array = []
var _count: = 0
var _delay: = 0.075
var _t: = 0.0
var _frame: = -1

var size: = Vector2(192, 218)






var scene_name: = ""


func load_scene(name: String) -> bool:
	var meta_path: = "res://assets/tower/%s.json" % name
	if not FileAccess.file_exists(meta_path):
		return false
	var meta: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(meta_path))
	if meta == null or meta.is_empty():
		return false
	var tex: Texture2D = load("res://assets/tower/%s.png" % name)
	if tex == null:
		return false

	var s: Array = meta.get("size", [192, 218])
	size = Vector2(s[0], s[1])
	_delay = float(meta.get("delay", 0.075))
	_count = int(meta.get("frames", 0))
	_layers = meta.get("layers", [])
	for layer in _layers:
		var at: = AtlasTexture.new()
		at.atlas = tex
		var sp: = Sprite2D.new()
		sp.centered = false
		sp.texture = at
		add_child(sp)
		_atlases.append(at)
		_sprites.append(sp)
	_show(0)

	if _count > 0:
		scene_name = name
	return _count > 0


func _show(i: int) -> void :
	if i == _frame:
		return
	_frame = i
	for k in _layers.size():
		var f: Array = _layers[k]["frames"][i]
		_atlases[k].region = Rect2(f[0], f[1], f[2], f[3])
		_sprites[k].position = Vector2(f[4], f[5])

		_sprites[k].visible = f[2] > 0 and f[3] > 0


func _process(delta: float) -> void :
	if _count <= 0:
		return
	_t += delta
	if _t < _delay:
		return
	_t -= _delay
	_show((_frame + 1) % _count)
