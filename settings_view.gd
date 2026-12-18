extends CanvasLayer
class_name SettingsView















signal closed

























const PANEL: = Vector2(640, 960)





const VERSION_UNDER_BAR: = 31.0
const VERSION_FONT: = 30
const VERSION_INK: = Color8(255, 196, 46)


const DIAG_UNDER_BAR: = 64.0
const DIAG_FONT: = 20
const DIAG_INK: = Color8(156, 158, 197)







static func show_diagnostics(debug: bool) -> bool:
	return debug or SaveGame.diagnostics_notable()














const CHECK_COLS: = [-9.93, 290.15]
const CHECK_ROWS: = [223.56, 343.56]
const BOX_ART: = Vector2(100, 100)
const BOX_SCALE: = 1.0


const BOX_INSET: = Vector2(20.0, 20.0)







const LABEL_DX: = 112.7


const LABEL_INK_TOP: = 37.88

const LABEL_FONT: = 34




const ROWS: = [
	{"key": "kSOUNDFX", "fallback": "SOUND FX", "flag": Settings.SFX, "col": 0, "row": 0}, 
	{"key": "kTIPS", "fallback": "TIPS", "flag": Settings.TIPS, "col": 1, "row": 0}, 
	{"key": "kMUSIC", "fallback": "MUSIC", "flag": Settings.MUSIC, "col": 0, "row": 1}, 
	{"key": "kNOTIFICATIONS", "fallback": "REMINDERS", "flag": Settings.NOTES, "col": 1, "row": 1}, 
]




















const BUTTONS: = [
	{"key": "kPRIVACY POLICY", "fallback": "PRIVACY POLICY", "act": "privacy", "col": 0, "row": 0}, 
	{"key": "kTERMS OF USE", "fallback": "TERMS OF USE", "act": "tou", "col": 1, "row": 0}, 
	{"key": "kCREDITS", "fallback": "ABOUT", "act": "about", "col": 0, "row": 1}, 
	{"key": "kHELP", "fallback": "HELP", "act": "help", "col": 1, "row": 1}, 
]































const OWN_BUTTONS: = [
	{"key": "kRESET GAME", "fallback": "RESET GAME", "act": "reset", "x": 197.0, "y": 480.0}, 
	{"key": "", "fallback": "BACKUP/RESTORE", "act": "backup", "x": 197.0, "y": 600.0}, 
]
const BTN_ART: = Vector2(246, 86)






const BTN_SCALE: = 1.0
const BTN_COLS: = [70.11, 324.04]
const BTN_ROWS: = [727.56, 847.56]





const BTN_FONT: = 26

const BTN_INK_TOP: = 31.48












const SHADE: = Color(0, 0, 0, 0.55)

var _tower: Node
var _u: = 1.0
var _root: Control
var _panel: Control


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
	shade.color = SHADE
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

	_tower._title_bar(bg_root, _tower.loc("kSettings", "Settings"))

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




	_tower._text(_panel, _tower.loc("kSettingsBuild: s", "Version: %s")
			.replace("%s", SettingsHelpView.app_version()), 
		Vector2(0.0, (_tower.title_bar_art() + VERSION_UNDER_BAR) * _u), VERSION_INK, 
		PANEL.x * _u * _tower.TEXT_SCALE / _tower.SCALE, int(round(VERSION_FONT * _u)))


















	if show_diagnostics(OS.is_debug_build()):
		_tower._text(_panel, SaveGame.diagnostics(), 
			Vector2(0.0, (_tower.title_bar_art() + DIAG_UNDER_BAR) * _u), DIAG_INK, 
			PANEL.x * _u * _tower.TEXT_SCALE / _tower.SCALE, int(round(DIAG_FONT * _u)))

	for i in ROWS.size():
		_checkbox(ROWS[i] as Dictionary)
	for b_any in BUTTONS:
		_button(b_any as Dictionary)
	for b_own in OWN_BUTTONS:
		_button(b_own as Dictionary)



func _checkbox(r: Dictionary) -> void :








	var enabled: bool = not Settings.off(str(r["flag"]))
	var art: = "settings_box_chec" if enabled else "settings_box_empty"
	var x: float = float(CHECK_COLS[int(r["col"])])
	var top: float = float(CHECK_ROWS[int(r["row"])])
	var tex: Texture2D = load("res://assets/ui/settings/%s.png" % art)
	if tex != null:
		var sp: = Sprite2D.new()
		sp.texture = tex
		sp.centered = false
		sp.scale = Vector2(BOX_SCALE * _u, BOX_SCALE * _u)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sp.position = Vector2(x, top) * _u
		_panel.add_child(sp)



	var box_h: float = BOX_ART.y * BOX_SCALE
	_tower._text(_panel, _tower.loc(str(r["key"]), str(r["fallback"])), 
		Vector2((x + LABEL_DX) * _u, (top + LABEL_INK_TOP) * _u), 
		Color.WHITE, 0.0, int(round(LABEL_FONT * _u)))



	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.position = Vector2(x + BOX_INSET.x, top + BOX_INSET.y) * _u
	btn.size = Vector2(LABEL_DX + 200.0 - BOX_INSET.x, box_h - BOX_INSET.y * 2.0) * _u
	btn.set_meta("setting_row", str(r["flag"]))
	btn.pressed.connect( func() -> void :



		Sound.play("settingsCheckbox")
		Settings.set_off(str(r["flag"]), not Settings.off(str(r["flag"])))



		Sound.apply_settings( not Settings.off(Settings.SFX), not Settings.off(Settings.MUSIC))
		_apply_to_tower()
		_fill())
	_panel.add_child(btn)












func _button(b: Dictionary) -> void :
	var tex: Texture2D = load("res://assets/ui/settings/settings_bttn.png")
	if tex == null:
		return
	var size: Vector2 = BTN_ART * BTN_SCALE

	var x: float = float(b["x"]) if b.has("x") else float(BTN_COLS[int(b["col"])])
	var top: float = float(b["y"]) if b.has("y") else float(BTN_ROWS[int(b["row"])])

	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(BTN_SCALE * _u, BTN_SCALE * _u)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.position = Vector2(x, top) * _u
	_panel.add_child(sp)



	var budget: float = size.x * 0.88 * _u * _tower.TEXT_SCALE / _tower.SCALE
	var label: String = _tower.loc(str(b["key"]), str(b["fallback"]))
	_tower._text(_panel, label, 
		Vector2((x + size.x * 0.06) * _u, (top + BTN_INK_TOP) * _u), 
		Color.WHITE, budget, _tower.fit_font(label, int(round(BTN_FONT * _u)), budget))

	if str(b["act"]) == "":
		return
	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.position = Vector2(x, top) * _u
	btn.size = size * _u
	btn.set_meta("setting_button", str(b["act"]))
	btn.pressed.connect( func() -> void : _act(str(b["act"])))
	_panel.add_child(btn)













func _act(what: String) -> void :
	match what:
		"help":
















			_tower.hub_push("settings")
			_tower.open_settings_help()
			close()
		"about":




			_tower.hub_push("settings")
			_tower.open_about()
			close()
		"backup":






			_tower.hub_push("settings")
			_tower.open_backup_restore()
			close()
		"reset":























			_tower.ask("kRESET GAME", "RESET GAME", 
				"Your tower will be permanently deleted. Export it from "
				+ "BACKUP/RESTORE first if you want to keep it.", 
				func() -> void : _reset_game())
		_:


			_tower.feature_unavailable()

















func _reset_game() -> void :
	Settings.set_off(Settings.MANUAL_RESET, true)
	Settings.set_off(Settings.RESET, true)
	close()
	_tower._notice(_tower.loc("kRESET GAME", "RESET GAME"), 
		"Your save has been cleared. The Death Star will be rebuilt "
		+ "next time you open the game.")








func _apply_to_tower() -> void :
	Settings.apply()
	if _tower != null and is_instance_valid(_tower):
		_tower.tips_off = Settings.off(Settings.TIPS)


func close() -> void :
	closed.emit()
	queue_free()
