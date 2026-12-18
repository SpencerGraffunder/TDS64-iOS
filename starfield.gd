extends Node2D
class_name Starfield






































































const LAYERS: = [
	{"tex": "menu_stars_bg", "vel": Vector2(5.0, -10.0)}, 
	{"tex": "menu_stars_bg_transparent", "vel": Vector2(-2.5, 5.0)}, 
]



var layers: Array = []















static func make(parent: Node, tower: Node) -> Starfield:
	var vp: Vector2 = tower.get_viewport_rect().size
	var field: = Starfield.new()
	parent.add_child(field)











	if PowerSaver.on():
		var ground: = ColorRect.new()
		ground.color = PowerSaver.GROUND
		ground.position = - vp
		ground.size = vp * 3.0
		ground.mouse_filter = Control.MOUSE_FILTER_IGNORE
		field.add_child(ground)


		field.set_process(false)
		return field

	for spec_any in LAYERS:
		var spec: Dictionary = spec_any
		var tex: Texture2D = load("res://assets/bg/%s.png" % str(spec["tex"]))
		if tex == null:
			continue
		var size: Vector2 = tex.get_size()
		var fit: float = maxf(vp.x / size.x, vp.y / size.y)
		var tile: Vector2 = size * fit
		var layer: = Node2D.new()
		var cols: int = int(ceil(vp.x / tile.x)) + 1
		var rows: int = int(ceil(vp.y / tile.y)) + 1
		for cx in cols + 1:
			for cy in rows + 1:
				var sp: = Sprite2D.new()
				sp.texture = tex
				sp.centered = false
				sp.scale = Vector2(fit, fit)
				sp.position = Vector2(cx * tile.x, cy * tile.y)



				sp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
				layer.add_child(sp)
		field.add_child(layer)
		field.layers.append({"node": layer, "vel": (spec["vel"] as Vector2) * fit, 
			"tile": tile, "pos": Vector2.ZERO})
	return field




func _process(delta: float) -> void :
	drift(delta)


func drift(delta: float) -> void :
	for s_any in layers:
		var s: Dictionary = s_any
		var tile: Vector2 = s["tile"]
		s["pos"] += (s["vel"] as Vector2) * delta


		(s["node"] as Node2D).position = Vector2(
			fposmod(s["pos"].x, tile.x) - tile.x, 
			fposmod(s["pos"].y, tile.y) - tile.y)
