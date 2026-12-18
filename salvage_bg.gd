extends RefCounted
class_name SalvageBackdrop





















const Z_BANDS: = 2


static func make(root: Control, tower: Node) -> void :
	var vp: Vector2 = tower.get_viewport_rect().size




	var title_h: float = 0.0
	var bar: Texture2D = load("res://assets/ui/hud/top_bar.png")
	if bar != null:
		title_h = bar.get_size().y * (vp.x / bar.get_size().x)
	_piece(root, vp, "bg", Vector2(0.5, 0.0), Vector2(vp.x * 0.5, 0.0), false, 0)
	_piece(root, vp, "top", Vector2(0.0, 1.0), Vector2(0.0, vp.y - title_h), true, Z_BANDS)
	_piece(root, vp, "bottom", Vector2(0.0, 0.0), Vector2(0.0, 0.0), true, Z_BANDS)






static func _piece(root: Control, vp: Vector2, name: String, anchor: Vector2, at: Vector2, 
		by_width: bool, z: int) -> Sprite2D:
	var tex: Texture2D = load("res://assets/ui/droids/%s.png" % name)
	if tex == null:
		return null
	var size: Vector2 = tex.get_size()
	var k: float = (vp.x / size.x) if by_width else (vp.y / size.y)
	var drawn: Vector2 = size * k
	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(k, k)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


	sp.position = Vector2(at.x - anchor.x * drawn.x, 
		vp.y - at.y - (1.0 - anchor.y) * drawn.y)
	sp.z_index = z
	root.add_child(sp)
	return sp
