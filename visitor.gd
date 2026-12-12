extends Node2D
class_name Visitor















const WALK_SPEED: = 14.0



const ICON: = 16
const BODY_W: = 24


const BUBBLE_DROP: = 13.0


const BUBBLE_SHIFT_X: = 7.0



const ICON_SPAN: = 11.2

const ICON_FILL: = 0.6








const STACK_SPAN_RATIO: = 13.0 / 8.0

var _body: Node2D
var _bubble: Node2D
var _icon: Sprite2D
var _x: = 0.0
var _end: = 0.0
var _slot: = -1


var _slots: Array = []
var _logic: Node
var _bought: = false
static var _bubbles: = {}











func start(body: Node2D, logic: Node, art: Node, from_x: float, to_x: float, 
		stand_y: float, show_slot: = -1, show_slots: Array = []) -> void :
	_logic = logic
	_body = body
	_x = from_x
	_end = to_x
	position = Vector2(_x, stand_y)
	add_child(_body)




	_body.scale.x = -1.0
	_body.position.x = BODY_W
	if _body.has_method("set_walking"):
		_body.set_walking(true)
	elif "walking" in _body:
		_body.walking = true

	if show_slot >= 0:
		_slot = show_slot
		_bought = true
		_slots = show_slots.duplicate() if not show_slots.is_empty() else [show_slot]
	elif _logic != null and _logic.has_method("sellable_slots"):



		var open: Array = _logic.sellable_slots()
		if not open.is_empty():
			_slot = int(open[randi() % open.size()])
			_bought = true
			_logic.buy_one(_slot)
			_slots = [_slot]
	if _slot >= 0:
		_make_bubble(art)
		if _bubble != null:
			_bubble.visible = true


func _process(delta: float) -> void :
	_x += WALK_SPEED * delta
	position.x = _x
	if _x >= _end:
		queue_free()







static func _body_rows(img: Image) -> int:
	var w: = img.get_width()
	var last: = 0
	for y in img.get_height():
		var opaque: = 0
		for x in w:
			if img.get_pixel(x, y).a > 0.5:
				opaque += 1
		if opaque >= w / 2:
			last = y
	return last + 1







static func _bubble_texture(src: Texture2D, width: int, body_height: = 0) -> Texture2D:
	var key: = "%d:%d" % [width, body_height]
	if _bubbles.has(key):
		return _bubbles[key]
	var img: = src.get_image()
	var w: = img.get_width()
	var h: = img.get_height()
	width = maxi(width, w)





	var body_bottom: int = _body_rows(img) - 1
	var tail_lo: = w
	var tail_hi: = -1
	for y in range(body_bottom + 1, h):
		for x in w:
			if img.get_pixel(x, y).a > 0.5:
				tail_lo = mini(tail_lo, x)
				tail_hi = maxi(tail_hi, x)
	if tail_hi < 0:
		tail_lo = w / 2
		tail_hi = tail_lo




	var extra: = width - w
	var left_extra: = extra / 2
	var cols: Array = []
	for x in tail_lo:
		cols.append(x)
	for _i in left_extra:
		cols.append(maxi(tail_lo - 1, 0))
	for x in range(tail_lo, tail_hi + 1):
		cols.append(x)
	for _i in extra - left_extra:
		cols.append(mini(tail_hi + 1, w - 1))
	for x in range(tail_hi + 1, w):
		cols.append(x)






	var base_body: int = _body_rows(img)
	var extra_rows: int = maxi(0, body_height - base_body)
	var mid: int = clampi(base_body / 2, 0, h - 1)
	var rows: Array = []
	for y in range(0, mid + 1):
		rows.append(y)
	for _i in extra_rows:
		rows.append(mid)
	for y in range(mid + 1, h):
		rows.append(y)

	var out: = Image.create(cols.size(), rows.size(), false, Image.FORMAT_RGBA8)
	for ox in cols.size():
		for oy in rows.size():
			out.set_pixel(ox, oy, img.get_pixel(cols[ox], rows[oy]))
	_bubbles[key] = ImageTexture.create_from_image(out)
	return _bubbles[key]



func _make_bubble(art: Node) -> void :
	var tex: Texture2D = load(SpeechBubble.BUBBLE)
	if tex == null or art == null or not art.has_method("stock_icon"):
		return



	if _slots.is_empty() and _slot >= 0:
		_slots = [_slot]
	var regions: Array = []
	for s_any in _slots:
		var r: AtlasTexture = art.stock_icon(int(s_any))
		if r != null:
			regions.append(r)
	if regions.is_empty():
		return

	_bubble = Node2D.new()
	_bubble.visible = false
	add_child(_bubble)










	var pad: = 2.0
	var want: float = ICON_SPAN + pad * 2.0














	var n: int = regions.size()
	var tallest: = 0.0
	for r_any in regions:
		tallest = maxf(tallest, (r_any as AtlasTexture).region.size.y * ICON_FILL)
	var span: float = tallest * STACK_SPAN_RATIO
	var step: float = floorf(span / float(n))
	var extent: float = step * float(n - 1) + tallest
	var base_body: float = float(_body_rows(tex.get_image()))
	var sp: = Sprite2D.new()
	sp.texture = _bubble_texture(tex, int(want), int(maxf(base_body, ceilf(extent))))
	sp.centered = false
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_bubble.add_child(sp)





















	var body_h: float = float(_body_rows(sp.texture.get_image()))
	var bub_w: float = float(sp.texture.get_width())
	var y0: float = (body_h - extent) * 0.5
	for k in n:
		var r: AtlasTexture = regions[k]
		var drawn: Vector2 = r.region.size * ICON_FILL
		var ic: = Sprite2D.new()
		ic.texture = r
		ic.centered = false
		ic.scale = Vector2( - ICON_FILL, ICON_FILL)
		ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST











		ic.position = Vector2((bub_w + drawn.x) * 0.5, y0 + step * float(n - 1 - k))
		_bubble.add_child(ic)
		if k == 0:
			_icon = ic

















	var src_h: float = float(tex.get_image().get_height())
	var grown_h: float = float(sp.texture.get_height())
	_bubble.scale.x = -1.0
	_bubble.position = Vector2(want - (want - ICON) * 0.5 + BUBBLE_SHIFT_X, 
		- ICON - pad * 2.0 + BUBBLE_DROP - (grown_h - src_h))
