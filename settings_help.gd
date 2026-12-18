extends CanvasLayer
class_name SettingsHelpView




























signal closed


const LAYER: = Vector2(320.0, 480.0)




const BASE_VP: = Vector2(1080.0, 1920.0)





const VERSION_BOX: = Rect2(0.0, 6.0, 320.0, 24.0)
const PLAYER_BOX: = Rect2(0.0, 36.0, 320.0, 24.0)
const DATA_BOX: = Rect2(0.0, 66.0, 320.0, 24.0)





const SUPPORT_BOX: = Rect2(0.0, 98.0, 320.0, 150.0)









const SUPPORT_TEXT: = "For customer support, visit: ammoled.itch.io/tds64"






const BTN_LAYER: = Vector2(120.0, 47.0)
const BTN_ART: = Vector2(230.0, 90.0)
const BTN_BOX: = Rect2((320.0 - 120.0) * 0.5, 240.0, 120.0, 47.0)
const BTN_PLATE: = "dialog_standard_button"

const BTN_FONT_UNITS: = 15.0














const PLATE_INK_TOP_ART: = 35.0






const FONT_UNITS: = 24.0

const INK: = 0.697






const INK_DROP: = 5.5




const LINE_UNITS: = 24.0










const MENU_BAR_FIT: = 118.2


const SHEET: = Color(0, 0, 0, 230.0 / 255.0)































static func app_version() -> String:
	var v: = str(ProjectSettings.get_setting("application/config/version", ""))


	return v if v != "" else "(unset)"







static var _data_version: = ""


static func data_version() -> String:
	if _data_version != "":
		return _data_version
	_data_version = "(unset)"
	var t: Variant = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/VersionControl.json"))
	if t is Array and not (t as Array).is_empty():
		var row: Variant = (t as Array)[0]
		if row is Dictionary:
			var v: = str((row as Dictionary).get("VersionNumber", ""))
			if v != "":
				_data_version = v
	return _data_version

var _tower: Node
var _u: = 1.0
var _root: Control

var _busy: = false























static func layer_fit(vp: Vector2, u: float, title_h: float) -> Dictionary:

	var screen_h: float = vp.y / u
	var screen_w: float = vp.x / u
	var avail: float = screen_h - title_h * 0.25
	var k: float = (avail - 2.0 * MENU_BAR_FIT) / LAYER.y
	var base_h: float = screen_w * (BASE_VP.y / BASE_VP.x)
	var k_base: float = (base_h - title_h * 0.25 - 2.0 * MENU_BAR_FIT) / LAYER.y
	k = minf(k, k_base)



	var s: float = k * u
	var origin: = Vector2((vp.x - LAYER.x * s) * 0.5, 
		(screen_h - avail * 0.5) * u - LAYER.y * s * 0.5)






	var band: = Rect2(origin.x, (title_h * 0.25 + MENU_BAR_FIT) * u, 
		LAYER.x * s, (avail - 2.0 * MENU_BAR_FIT) * u)
	return {"s": s, "origin": origin, "band": band}


func open(tower: Node) -> void :
	_tower = tower
	_u = tower.ui_u()
	layer = 26
	tower.add_child(self)



	var vp: Vector2 = tower.ui_vp()
	var bg_root: = Control.new()
	tower.fit_screen_bg(bg_root)
	add_child(bg_root)
	_root = Control.new()
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.size = vp
	_root.position = tower.ui_origin()
	add_child(_root)








	var ground: = ColorRect.new()
	ground.color = Color.BLACK
	ground.size = tower.get_viewport_rect().size
	ground.mouse_filter = Control.MOUSE_FILTER_STOP
	bg_root.add_child(ground)

	var sheet: = ColorRect.new()
	sheet.color = SHEET
	sheet.size = tower.get_viewport_rect().size
	sheet.mouse_filter = Control.MOUSE_FILTER_STOP
	bg_root.add_child(sheet)

	var title_h: float = tower._title_bar(bg_root, tower.loc("kHELP", "HELP"))
	tower._show_close_button(true)

	var fit: Dictionary = layer_fit(vp, _u, title_h)
	var s: float = fit["s"]
	var origin: Vector2 = fit["origin"]

	var app_v: = app_version()
	var data_v: = data_version()
	_line(origin, s, VERSION_BOX, 
		_tower.loc("kSettingsBuild: s", "Version: %s").replace("%s", app_v))
	_line(origin, s, PLAYER_BOX, Settings.player_id())
	_line(origin, s, DATA_BOX, 
		_tower.loc("kData: S", "Data: %1$s").replace("%1$s", data_v).replace("%s", data_v))
	_line(origin, s, SUPPORT_BOX, SUPPORT_TEXT)
	_export_button(origin, s)



func _line(origin: Vector2, s: float, box: Rect2, text: String) -> void :
	var font: int = maxi(1, int(roundf(FONT_UNITS * s)))

	var budget: float = box.size.x * s * _tower.TEXT_SCALE / _tower.SCALE
	var lines: PackedStringArray = _tower.wrap_lines(text, font, budget)


















	var guard: = 0
	while font > 1 and guard < 40:
		var widest: = 0.0
		for ln_w in lines:
			widest = maxf(widest, _tower._text_width(str(ln_w), font))
		if widest <= budget:
			break
		font = maxi(1, int(floor(float(font) * _tower.TEXT_FIT_STEP)))
		lines = _tower.wrap_lines(text, font, budget)
		guard += 1








	var line_h: float = LINE_UNITS * s
	var block: float = line_h * float(lines.size())
	var top: float = origin.y + box.position.y * s + (box.size.y * s - block) * 0.5
	for i in lines.size():
		_tower._text(_root, str(lines[i]), 
			Vector2(origin.x + box.position.x * s, 
				top + float(i) * line_h + (line_h - font * INK) * 0.5 + INK_DROP * _u), 
			Color.WHITE, budget, font)








func _export_button(origin: Vector2, s: float) -> void :
	var at: = Vector2(origin.x + BTN_BOX.position.x * s, origin.y + BTN_BOX.position.y * s)
	var size: = Vector2(BTN_BOX.size.x * s, BTN_BOX.size.y * s)
	var tex: Texture2D = load("res://assets/ui/dialog/%s.png" % BTN_PLATE)
	if tex != null:
		var sp: = Sprite2D.new()
		sp.texture = tex
		sp.centered = false

		sp.scale = Vector2(BTN_LAYER.x / BTN_ART.x * s, BTN_LAYER.y / BTN_ART.y * s)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sp.position = at
		_root.add_child(sp)
	var label: = "EXPORT DATA"
	var font: int = maxi(1, int(roundf(BTN_FONT_UNITS * s)))
	var budget: float = BTN_BOX.size.x * 0.88 * s * _tower.TEXT_SCALE / _tower.SCALE
	font = _tower.fit_font(label, font, budget)


	var ink_top: float = BTN_BOX.size.y * (PLATE_INK_TOP_ART / BTN_ART.y)
	_tower._text(_root, label, 
		Vector2(at.x + size.x * 0.06, at.y + ink_top * s), 
		Color.WHITE, budget, font)
	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.position = at
	btn.size = size
	btn.set_meta("support_button", label)
	btn.pressed.connect( func() -> void :
		if _busy:
			return
		_busy = true
		Sound.play("settingsCheckbox")
		SupportExport.run(_tower)
		_busy = false)
	_root.add_child(btn)


func close() -> void :
	closed.emit()
	queue_free()
