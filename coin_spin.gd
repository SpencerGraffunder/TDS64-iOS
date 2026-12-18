extends Sprite2D
class_name CoinSpin







const STRIP: = "res://assets/ui/coin_flip.png"
const META: = "res://assets/ui/coin_flip.json"
const FPS: = 12.0

var _frame_size: = Vector2(15, 14)
var _count: = 8
var _t: = 0.0


func _ready() -> void :
	var tex: Texture2D = load(STRIP)
	if tex == null:
		return
	var meta: Variant = JSON.parse_string(FileAccess.get_file_as_string(META))
	if meta is Dictionary:
		var f: Array = meta.get("frame", [15, 14])
		_frame_size = Vector2(f[0], f[1])
		_count = int(meta.get("count", 8))
	var at: = AtlasTexture.new()
	at.atlas = tex
	at.region = Rect2(Vector2.ZERO, _frame_size)
	texture = at
	centered = false
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func size() -> Vector2:
	return _frame_size


func _process(delta: float) -> void :
	if texture == null or _count <= 1:
		return
	_t += delta
	var n: int = int(_t * FPS) % _count
	(texture as AtlasTexture).region = Rect2(Vector2(n * _frame_size.x, 0), _frame_size)
