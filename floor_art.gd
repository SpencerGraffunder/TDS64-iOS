extends Node2D



















const FPS: = 12.0

var _layers: Array = []
var _t: = 0.0
var _frame: = 0
var _len: = 1
var _meta: Dictionary = {}
var _tex: Texture2D



























static var _packed: Dictionary = {}




static func _frames_for(uid: String) -> Dictionary:
	if _packed.has(uid):
		return _packed[uid]
	var out: Dictionary = {}
	var meta_path: = "res://assets/floors/%s.json" % uid
	if FileAccess.file_exists(meta_path):
		var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(meta_path))
		if raw is Dictionary:
			for k in (raw as Dictionary).keys():
				var frames: Array = (raw as Dictionary)[k]
				var fr: = PackedInt32Array()
				fr.resize(frames.size() * 6)
				for i in frames.size():
					var f: Dictionary = frames[i]
					var r: Array = f["rect"]
					var off: Array = f.get("off", [0, 0])
					var b: int = i * 6
					fr[b] = int(r[0])
					fr[b + 1] = int(r[1])
					fr[b + 2] = int(r[2])
					fr[b + 3] = int(r[3])
					fr[b + 4] = int(off[0])
					fr[b + 5] = int(off[1])
				out[str(k)] = fr
	_packed[uid] = out
	return out









func load_floor(uid: String, static_only: = false) -> bool:
	for c in get_children():
		c.queue_free()
	_layers.clear()

	var tex_path: = "res://assets/floors/%s.png" % uid
	var meta: Dictionary = _frames_for(uid)
	if meta.is_empty() or not ResourceLoader.exists(tex_path):
		return false

	var tex: Texture2D = load(tex_path)



	var order: Array = []
	if meta.has("bgStatic"):
		order.append("bgStatic")
	if static_only:
		return _build(meta, tex, order)
	var bgs: Array = []
	var fgs: Array = []
	for k in meta.keys():
		if k.begins_with("bg_"):
			bgs.append(k)
		elif k.begins_with("fg_"):
			fgs.append(k)
	bgs.sort()
	fgs.sort()
	order.append_array(bgs)
	order.append_array(fgs)

	return _build(meta, tex, order)


func _build(meta: Dictionary, tex: Texture2D, order: Array) -> bool:
	for key in order:
		var fr: PackedInt32Array = meta[key]
		var n: int = fr.size() / 6
		if n == 0:
			continue
		_len = max(_len, n)
		var s: = Sprite2D.new()
		s.centered = false
		add_child(s)
		_layers.append({"sprite": s, "fr": fr, "n": n, "tex": tex})



	_meta = meta
	_tex = tex
	_apply(0)
	return not _layers.is_empty()






















const DECOR_TEX: = {
	"de001": "res://assets/ui/events/xmas2013decor.png", 
	"de002": "res://assets/ui/events/prop2014decor.png", 
}

var _decor: Sprite2D = null
var _decor_uid: = ""







func set_decorated(on: bool, uid: String) -> void :




	if on and _decor != null and is_instance_valid(_decor) and _decor_uid == uid:
		return
	if _decor != null and is_instance_valid(_decor):
		_decor.queue_free()
	_decor = null
	_decor_uid = ""
	if not on:
		return
	var path: String = str(DECOR_TEX.get(uid, ""))
	if path == "":
		return
	_decor_uid = uid
	var tex: Texture2D = load(path)
	if tex == null:
		return
	_decor = Sprite2D.new()
	_decor.texture = tex
	_decor.centered = false
	_decor.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_decor)

	move_child(_decor, get_child_count() - 1)





func stock_icon(i: int) -> AtlasTexture:
	var key: = "stock%d" % (i + 1)
	if _tex == null or not _meta.has(key):
		return null
	var fr: PackedInt32Array = _meta[key]
	if fr.is_empty():
		return null
	var at: = AtlasTexture.new()
	at.atlas = _tex
	at.region = Rect2(fr[0], fr[1], fr[2], fr[3])
	return at






func stock_offset(i: int) -> Vector2:
	var key: = "stock%d" % (i + 1)
	if not _meta.has(key):
		return Vector2.ZERO
	var fr: PackedInt32Array = _meta[key]
	if fr.is_empty():
		return Vector2.ZERO
	return Vector2(float(fr[4]), float(fr[5]))


func _process(delta: float) -> void :
	if _layers.is_empty():
		return
	_t += delta
	var want: = int(_t * FPS) % _len
	if want != _frame:
		_frame = want
		_apply(_frame)


func _apply(i: int) -> void :
	for L in _layers:
		var fr: PackedInt32Array = L["fr"]
		var b: int = (i % int(L["n"])) * 6
		var at: = AtlasTexture.new()
		at.atlas = L["tex"]
		at.region = Rect2(fr[b], fr[b + 1], fr[b + 2], fr[b + 3])
		var s: Sprite2D = L["sprite"]
		s.texture = at

		s.position = Vector2(fr[b + 4], fr[b + 5])
