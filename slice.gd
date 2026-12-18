extends Control







const FLOOR_UID: = "floor150"
const FLOOR_NAME: = "Ewok Sweets"


const MINUTES: = [3.0, 19.0, 30.0]

var coins: = 0
var flr: Node2D
var _bg: Sprite2D
var _rows: Array[Button] = []


func _ready() -> void :
	var floors: Array = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/Floors.json"))
	var data: = {}
	for f in floors:
		if f.get("name", "") == FLOOR_NAME:
			data = f
			break
	if data.is_empty():
		$V / Title.text = "%s not found in Floors.json" % FLOOR_NAME
		return

	flr = preload("res://floor.gd").new()
	flr.setup(data, MINUTES)
	flr.rank = 2
	flr.coins_earned.connect( func(n): coins += n)
	add_child(flr)

	_build_art()
	_build_rows()
	set_process(true)




func _build_art() -> void :
	var meta: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://assets/floors/%s.json" % FLOOR_UID))
	var tex: Texture2D = load("res://assets/floors/%s.png" % FLOOR_UID)
	var frames: Array = meta.get("bgStatic", [])
	if frames.is_empty():
		return
	var r: Array = frames[0]["rect"]
	var at: = AtlasTexture.new()
	at.atlas = tex
	at.region = Rect2(r[0], r[1], r[2], r[3])

	_bg = Sprite2D.new()
	_bg.texture = at
	_bg.centered = false
	_bg.scale = Vector2(7, 7)
	_bg.position = Vector2(60, 300)
	add_child(_bg)


func _build_rows() -> void :
	for i in flr.products.size():
		var b: = Button.new()
		b.custom_minimum_size = Vector2(960, 96)
		b.add_theme_font_size_override("font_size", 30)
		b.pressed.connect(_on_slot.bind(i))
		$V.add_child(b)
		_rows.append(b)



func _on_slot(i: int) -> void :
	if not flr.place_order(i):
		flr.collect(i)


func _process(_dt: float) -> void :
	if flr == null:
		return
	$V / Title.text = "%s   rank %d   %s   coins %d" % [
		flr.floor_name, flr.rank, flr.marks(), coins]
	for i in _rows.size():
		_rows[i].text = "%s  —  %s" % [flr.products[i]["name"], flr.status(i)]

	if _bg:
		_bg.modulate = Color(1, 1, 1) if flr.is_open() else Color(0.45, 0.45, 0.55)
