extends CanvasLayer
class_name ExperimentalView















































signal closed




const TITLE: = "EXPERIMENTAL"




const WARNING: = "Unfinished features. Expect breakage."


const EMPTY_LINE: = "Nothing here yet."

const SUSPENDED_LINE: = "Paused until the tutorial is finished."




const ROWS: Array = []



const BUTTONS: Array = []













const MARCH_OPTIONS: = [
	{"label": "ALWAYS", "value": 0.0}, 
	{"label": "5 MIN", "value": 300.0}, 
	{"label": "10 MIN", "value": 600.0}, 
	{"label": "30 MIN", "value": 1800.0}, 
	{"label": "NEVER", "value": -1.0}, 
]



















const AUTO_LIFT_OPTIONS: = [
	{"label": "OFF", "value": 0.0}, 
	{"label": "ON", "value": 1.0}, 
]














const NOTCH_OPTIONS: = [
	{"label": "OFF", "value": 0.0}, 
	{"label": "ON", "value": 1.0}, 
]








const POWER_OPTIONS: = [
	{"label": "OFF", "value": 0.0}, 
	{"label": "ON", "value": 1.0}, 
]



























const JUMP_OPTIONS: = [
	{"label": "LEGACY", "value": Settings.JUMP_LEGACY}, 
	{"label": "FULL", "value": Settings.JUMP_FULL}, 
]

const DROPS: = [
	{"key": "", "fallback": "IMPERIAL MARCH", "setting": Settings.EXP_MARCH_COOLDOWN, 
		"options": MARCH_OPTIONS, "row": 0}, 
	{"key": "", "fallback": "AUTO-LIFT", "setting": Settings.EXP_AUTO_LIFT, 
		"options": AUTO_LIFT_OPTIONS, "row": 1}, 
	{"key": "", "fallback": "CAMERA NOTCH", "setting": Settings.EXP_CAMERA_NOTCH, 
		"options": NOTCH_OPTIONS, "row": 2}, 
	{"key": "", "fallback": "POWER SAVER", "setting": Settings.EXP_POWER_SAVER, 
		"options": POWER_OPTIONS, "row": 3}, 
	{"key": "", "fallback": "JUMP TO", "setting": Settings.EXP_JUMP_TO, 
		"options": JUMP_OPTIONS, "row": 4}, 
]








const DROP_ROW_0: = SettingsView.CHECK_ROWS[0]


const DROP_ROW_PITCH: = 120.0


const DROP_OPEN_PITCH: = SettingsView.BTN_ART.y + 10.0


const DROP_LABEL_FONT: = 28





const DROP_SCRIM: = Color(0, 0, 0, 0.82)


const MARK_DX: = 22.0
const CARET_DX: = 34.0








const CARET_GAP: = 4.0



















const DEFAULT_TAG: = " (default)"








const DROP_CHOSEN_INK: = SettingsView.VERSION_INK

var _tower: Node
var _u: = 1.0
var _root: Control
var _panel: Control


var _lines: Array = []




var _open_drop: = -1










var _scroller: ScrollList
var _rows_host: Control



var _rows_origin: = 0.0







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
	_root.size = vp
	_root.position = tower.ui_origin()
	add_child(_root)

	var shade: = ColorRect.new()
	shade.color = SettingsView.SHADE
	shade.size = tower.get_viewport_rect().size
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	bg_root.add_child(shade)



	var bg: Texture2D = load("res://assets/ui/settings/settings_bg.png")
	if bg != null:
		var sp: = Sprite2D.new()
		sp.texture = bg
		sp.centered = false
		sp.scale = tower.get_viewport_rect().size / bg.get_size()
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		bg_root.add_child(sp)





	_tower._title_bar(bg_root, _tower.loc("", TITLE))

	_tower._show_close_button(true)
	_fill()


func _fill() -> void :
	if _panel != null and is_instance_valid(_panel):
		_panel.queue_free()
	var vp: Vector2 = _tower.ui_vp()
	_panel = Control.new()
	_panel.position = Vector2.ZERO
	_panel.size = vp
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(_panel)

	_lines.clear()
	_line(WARNING, SettingsView.VERSION_UNDER_BAR, SettingsView.VERSION_FONT, 
		SettingsView.VERSION_INK)











	if Settings.EXPERIMENTAL_SUSPENDED:
		_line(SUSPENDED_LINE, SettingsView.DIAG_UNDER_BAR, SettingsView.DIAG_FONT, 
			SettingsView.DIAG_INK)
	elif is_empty_page():
		_line(EMPTY_LINE, SettingsView.DIAG_UNDER_BAR, SettingsView.DIAG_FONT, 
			SettingsView.DIAG_INK)
	else:










		var said_modes: Array = []
		if Settings.experimental(Settings.EXP_CAMERA_NOTCH) > 0.5:
			said_modes.append(SafeArea.describe())
		if Settings.experimental(Settings.EXP_POWER_SAVER) > 0.5:
			said_modes.append(PowerSaver.describe())
		if not said_modes.is_empty():
			_line(" ".join(PackedStringArray(said_modes)), SettingsView.DIAG_UNDER_BAR, 
				SettingsView.DIAG_FONT, SettingsView.DIAG_INK)













	_scroller = ScrollList.new()
	_scroller.position = Vector2(0.0, ROWS_TOP * _u)
	_scroller.size = Vector2(_panel.size.x, maxf(1.0, ROWS_BOTTOM * _u - ROWS_TOP * _u))
	_panel.add_child(_scroller)
	_rows_host = Control.new()
	_rows_host.position = Vector2.ZERO












	_rows_host.custom_minimum_size = Vector2(_panel.size.x, _scroller.size.y)
	_rows_host.size = Vector2(_panel.size.x, _scroller.size.y)
	_rows_host.mouse_filter = Control.MOUSE_FILTER_PASS
	_scroller.add_child(_rows_host)
	_rows_origin = ROWS_TOP

	for d_i in DROPS.size():
		if d_i != _open_drop:
			_drop(d_i)
	for r_any in ROWS:
		_toggle(r_any as Dictionary)
	if _open_drop >= 0 and _open_drop < DROPS.size():
		_scrim()
		_drop(_open_drop)





	var content_h: float = maxf(_scroller.size.y, content_bottom())
	_rows_host.custom_minimum_size.y = content_h
	_rows_host.size.y = content_h



	if _open_drop >= 0 and _open_drop < DROPS.size():
		var d_open: Dictionary = DROPS[_open_drop] as Dictionary
		var n_open: int = (d_open["options"] as Array).size()
		var blk_top: float = (drop_top(d_open) - ROWS_TOP) * _u
		var blk_bottom: float = blk_top\
		+ (DROP_OPEN_PITCH * float(n_open) + SettingsView.BTN_ART.y) * _u
		_scroller.scroll_to(_scroller.offset_to_show(blk_top, blk_bottom))
	for b_any in BUTTONS:
		_button(b_any as Dictionary)





static func is_empty_page() -> bool:
	return ROWS.is_empty() and BUTTONS.is_empty() and DROPS.is_empty()








func budget() -> float:
	return SettingsView.PANEL.x * _u * _tower.TEXT_SCALE / _tower.SCALE












func _line(text: String, under_bar: float, font: int, ink: Color) -> void :
	var px: int = _tower.fit_font(text, int(round(font * _u)), budget())
	_lines.append({"text": text, "size": px, "budget": budget()})
	_tower._text(_panel, text, 
		Vector2(0.0, (_tower.title_bar_art() + under_bar) * _u), ink, budget(), px)













func _scrim() -> void :
	var sheet: = ColorRect.new()
	sheet.color = DROP_SCRIM











	sheet.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)



	sheet.mouse_filter = Control.MOUSE_FILTER_PASS
	sheet.set_meta("experimental_scrim", true)
	_rows_host.add_child(sheet)
	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_filter = Control.MOUSE_FILTER_PASS
	btn.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	btn.pressed.connect( func() -> void :
		if _scroller != null and is_instance_valid(_scroller) and _scroller.swallowed_drag():
			return
		Sound.play("settingsCheckbox")
		_open_drop = -1
		_fill())
	_rows_host.add_child(btn)









func drop_index(d: Dictionary) -> int:
	var opts: Array = d["options"] as Array





	var have: float = Settings.experimental(str(d["setting"]))
	for i in opts.size():
		if is_equal_approx(float((opts[i] as Dictionary)["value"]), have):
			return i
	return 0










func default_index(d: Dictionary) -> int:
	var opts: Array = d["options"] as Array
	var want: float = float(Settings.EXPERIMENTAL_DEFAULTS.get(str(d["setting"]), 0.0))
	for i in opts.size():
		if is_equal_approx(float((opts[i] as Dictionary)["value"]), want):
			return i
	return 0







func option_label(d: Dictionary, i: int) -> String:
	var opts: Array = d["options"] as Array
	var label: String = str((opts[i] as Dictionary)["label"])
	return (label + DEFAULT_TAG) if i == default_index(d) else label














static func drop_top(d: Dictionary) -> float:
	return DROP_ROW_0 + DROP_ROW_PITCH * float(int(d["row"]))








const ROWS_TOP: = DROP_ROW_0
const ROWS_BOTTOM: = SettingsView.PANEL.y
















func content_bottom() -> float:
	var low: = 0.0
	for c in _rows_host.get_children():
		if c is Control and (c as Control).has_meta("experimental_plate"):
			var ctl: Control = c
			low = maxf(low, ctl.position.y + ctl.size.y)
	return low


































func _drop(idx: int) -> void :
	var d: Dictionary = DROPS[idx] as Dictionary
	var opts: Array = d["options"] as Array
	var top: float = drop_top(d)
	var open: bool = _open_drop == idx


	var caret: String = "^" if open else "v"




	var cap: String = _tower.loc(str(d["key"]), str(d["fallback"]))
	var cap_w: float = SettingsView.BTN_COLS[1] - SettingsView.BTN_COLS[0] - 10.0
	var cap_budget: float = cap_w * _u * _tower.TEXT_SCALE / _tower.SCALE
	var cap_px: int = _tower.fit_font(cap, int(round(DROP_LABEL_FONT * _u)), cap_budget)
	_lines.append({"text": cap, "size": cap_px, "budget": cap_budget})
	_tower._text(_rows_host, cap, 
		Vector2(SettingsView.BTN_COLS[0] * _u, 
			(top - _rows_origin + SettingsView.BTN_INK_TOP) * _u), 
		Color.WHITE, 0.0, cap_px)





	var here: int = drop_index(d)






	var shut_btn: = _plate(SettingsView.BTN_COLS[1], top, 
		option_label(d, here), 
		func() -> void :
			Sound.play("settingsCheckbox")
			_open_drop = -1 if open else idx
			_fill(), 
		"", caret)
	if shut_btn != null:
		shut_btn.set_meta("experimental_drop", idx)

	if not open:
		return

	for i in opts.size():
		var o: Dictionary = opts[i] as Dictionary
		var y: float = top + DROP_OPEN_PITCH * float(i + 1)



		var opt_btn: = _plate(SettingsView.BTN_COLS[1], y, option_label(d, i), func() -> void :
			Sound.play("settingsCheckbox")
			Settings.set_value(str(d["setting"]), float(o["value"]))
			_open_drop = -1




			if _tower.experimental_changed(str(d["setting"])):
				return
			_fill(), 
			">" if i == here else "", "", 
			DROP_CHOSEN_INK if i == here else Color.WHITE)
		if opt_btn != null:
			opt_btn.set_meta("experimental_option", [idx, i])

















func _plate(x: float, top: float, label: String, on_press: Callable, 
		mark: = "", caret: = "", ink: = Color.WHITE) -> Button:
	var tex: Texture2D = load("res://assets/ui/settings/settings_bttn.png")
	if tex == null:
		return null
	var size: Vector2 = SettingsView.BTN_ART * SettingsView.BTN_SCALE
	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(SettingsView.BTN_SCALE * _u, SettingsView.BTN_SCALE * _u)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.position = Vector2(x, top - _rows_origin) * _u
	_rows_host.add_child(sp)


	var box: float = size.x * 0.88
	if caret != "":
		box = minf(box, (size.x * 0.5 - CARET_DX - CARET_GAP) * 2.0)
	var budget: float = box * _u * _tower.TEXT_SCALE / _tower.SCALE
	var px: int = _tower.fit_font(label, int(round(SettingsView.BTN_FONT * _u)), budget)
	_lines.append({"text": label, "size": px, "budget": budget})
	_tower._text(_rows_host, label, 
		Vector2((x + (size.x - box) * 0.5) * _u, (top - _rows_origin + SettingsView.BTN_INK_TOP) * _u), 
		ink, budget, px)



	if mark != "":
		_tower._text(_rows_host, mark, 
			Vector2((x + MARK_DX) * _u, (top - _rows_origin + SettingsView.BTN_INK_TOP) * _u), 
			ink, 0.0, px)
	if caret != "":
		_tower._text(_rows_host, caret, 
			Vector2((x + size.x - CARET_DX) * _u, (top - _rows_origin + SettingsView.BTN_INK_TOP) * _u), 
			Color.WHITE, 0.0, px)

	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE



	btn.mouse_filter = Control.MOUSE_FILTER_PASS
	btn.position = Vector2(x, top - _rows_origin) * _u
	btn.size = size * _u
	btn.set_meta("experimental_plate", label)




	btn.pressed.connect( func() -> void :
		if _scroller != null and is_instance_valid(_scroller) and _scroller.swallowed_drag():
			return
		on_press.call())
	_rows_host.add_child(btn)
	return btn








func _toggle(r: Dictionary) -> void :
	var enabled: bool = not Settings.off(str(r["flag"]))
	var art: = "settings_box_chec" if enabled else "settings_box_empty"
	var x: float = float(SettingsView.CHECK_COLS[int(r["col"])])
	var top: float = float(SettingsView.CHECK_ROWS[int(r["row"])])
	var tex: Texture2D = load("res://assets/ui/settings/%s.png" % art)
	if tex != null:
		var sp: = Sprite2D.new()
		sp.texture = tex
		sp.centered = false
		sp.scale = Vector2(SettingsView.BOX_SCALE * _u, SettingsView.BOX_SCALE * _u)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sp.position = Vector2(x, top - _rows_origin) * _u
		_rows_host.add_child(sp)



	_tower._text(_rows_host, _tower.loc(str(r["key"]), str(r["fallback"])), 
		Vector2((x + SettingsView.LABEL_DX) * _u, (top - _rows_origin + SettingsView.LABEL_INK_TOP) * _u), 
		Color.WHITE, 0.0, int(round(SettingsView.LABEL_FONT * _u)))

	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.position = Vector2(x + SettingsView.BOX_INSET.x, 
		top - _rows_origin + SettingsView.BOX_INSET.y) * _u
	btn.size = Vector2(SettingsView.LABEL_DX + 200.0 - SettingsView.BOX_INSET.x, 
		SettingsView.BOX_ART.y * SettingsView.BOX_SCALE - SettingsView.BOX_INSET.y * 2.0) * _u
	btn.set_meta("experimental_row", str(r["flag"]))
	btn.pressed.connect( func() -> void :
		Sound.play("settingsCheckbox")
		Settings.set_off(str(r["flag"]), not Settings.off(str(r["flag"])))
		_fill())
	_rows_host.add_child(btn)




func _button(b: Dictionary) -> void :
	var tex: Texture2D = load("res://assets/ui/settings/settings_bttn.png")
	if tex == null:
		return
	var size: Vector2 = SettingsView.BTN_ART * SettingsView.BTN_SCALE
	var x: float = float(b["x"]) if b.has("x") else float(SettingsView.BTN_COLS[int(b["col"])])
	var top: float = float(b["y"]) if b.has("y") else float(SettingsView.BTN_ROWS[int(b["row"])])

	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(SettingsView.BTN_SCALE * _u, SettingsView.BTN_SCALE * _u)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.position = Vector2(x, top) * _u
	_panel.add_child(sp)



	var budget: float = size.x * 0.88 * _u * _tower.TEXT_SCALE / _tower.SCALE
	var label: String = _tower.loc(str(b["key"]), str(b["fallback"]))
	_tower._text(_panel, label, 
		Vector2((x + size.x * 0.06) * _u, (top + SettingsView.BTN_INK_TOP) * _u), 
		Color.WHITE, budget, 
		_tower.fit_font(label, int(round(SettingsView.BTN_FONT * _u)), budget))

	if str(b["act"]) == "":
		return
	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.position = Vector2(x, top) * _u
	btn.size = size * _u
	btn.set_meta("experimental_button", str(b["act"]))
	btn.pressed.connect( func() -> void : _act(str(b["act"])))
	_panel.add_child(btn)





func _act(what: String) -> void :
	match what:
		_:
			_tower.feature_unavailable()


func close() -> void :
	closed.emit()
	queue_free()
