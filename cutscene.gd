extends Node2D
class_name Cutscene
























signal finished


const FRAME_SECS: = 0.0666

var _layers: Array = []
var _len: = 0
var _t: = 0.0
var _frame: = -1
var _playing: = false
var _had_audio: = false





func load_scene(scene: String) -> bool:
	for c in get_children():
		c.queue_free()
	_layers.clear()
	_len = 0

	var meta_path: = "res://assets/cutscenes/%s.json" % scene
	var tex_path: = "res://assets/cutscenes/%s.png" % scene
	if not (FileAccess.file_exists(meta_path) and ResourceLoader.exists(tex_path)):
		return false
	var meta: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(meta_path))
	if meta == null or not meta.has("layers"):
		return false
	var tex: Texture2D = load(tex_path)




	var keys: Array = (meta["layers"] as Dictionary).keys()
	keys.sort()
	for key in keys:
		var frames: Array = (meta["layers"] as Dictionary)[key]
		if frames.is_empty():
			continue
		_len = maxi(_len, frames.size())
		var s: = Sprite2D.new()
		s.centered = false
		s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(s)
		_layers.append({"sprite": s, "frames": frames, "tex": tex})

	if _layers.is_empty():
		return false
	_apply(0)
	_playing = true








	_had_audio = Sound.cutscene_bgm(scene)
	return true






func _exit_tree() -> void :
	if _had_audio:
		_had_audio = false
		Sound.cutscene_end()









func frame_size() -> Vector2:
	if _layers.is_empty():
		return Vector2.ZERO
	var frames: Array = _layers[0]["frames"]
	if frames.is_empty():
		return Vector2.ZERO
	var src: Array = (frames[0] as Dictionary).get("src", [128, 48])
	return Vector2(src[0], src[1])


func _process(delta: float) -> void :
	if not _playing:
		return


	_t += delta
	var want: = int(_t / FRAME_SECS)
	if want >= _len:


		_playing = false
		_apply(_len - 1)
		finished.emit()
		return
	if want != _frame:
		_apply(want)


func _apply(i: int) -> void :
	_frame = i
	for L in _layers:
		var frames: Array = L["frames"]



		var f: Dictionary = frames[mini(i, frames.size() - 1)]
		var r: Array = f["rect"]
		var at: = AtlasTexture.new()
		at.atlas = L["tex"]
		at.region = Rect2(r[0], r[1], r[2], r[3])
		var s: Sprite2D = L["sprite"]
		s.texture = at
		var off: Array = f.get("off", [0, 0])
		s.position = Vector2(off[0], off[1])
