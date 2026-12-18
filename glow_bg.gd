extends Control
class_name GlowBackground




























































const SHADE_RECOVERED: = Color(0, 0, 0, 230.0 / 255.0)
const SHADE: = Color(0, 0, 0, 1.0)

const SCAN_ALPHA: = 128.0 / 255.0
const SCAN_SPEED: = 15.0

var _scan: Node2D = null
var _tile: = 1.0
var _u: = 1.0




static func make(parent: Control, tower: Node) -> GlowBackground:
	var vp: Vector2 = tower.get_viewport_rect().size
	var bg: = GlowBackground.new()
	bg._u = tower.SCALE / tower.UI_ART_RATIO
	bg.size = vp



	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	parent.add_child(bg)
	parent.move_child(bg, 0)

	var shade: = ColorRect.new()
	shade.color = SHADE
	shade.size = vp
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.add_child(shade)

	var glow: Texture2D = load("res://assets/ui/hud/ff_glow_bg.png")
	if glow != null:
		var sp: = Sprite2D.new()
		sp.texture = glow
		sp.centered = false
		sp.scale = vp / glow.get_size()
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		bg.add_child(sp)

	var lines: Texture2D = load("res://assets/ui/dialog/scan_lines.png")
	if lines != null:
		bg._scan = Node2D.new()
		bg._scan.modulate = Color(1, 1, 1, SCAN_ALPHA)
		bg.add_child(bg._scan)
		var step: Vector2 = lines.get_size() * bg._u
		bg._tile = step.y

		for cx in int(ceil(vp.x / step.x)) + 1:
			for cy in int(ceil(vp.y / step.y)) + 1:
				var lsp: = Sprite2D.new()
				lsp.texture = lines
				lsp.centered = false
				lsp.scale = Vector2(bg._u, bg._u)
				lsp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				lsp.position = Vector2(cx * step.x, cy * step.y)
				bg._scan.add_child(lsp)
	return bg


func _process(delta: float) -> void :
	if _scan == null or not is_instance_valid(_scan):
		return
	_scan.position.y = fposmod(_scan.position.y - SCAN_SPEED * _u * delta, _tile) - _tile
