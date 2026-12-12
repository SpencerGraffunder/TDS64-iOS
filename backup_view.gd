extends CanvasLayer
class_name BackupView
















signal closed



const SHEET: = Color8(0, 0, 0, 230)

const PANEL: = Vector2(560, 780)

const PANEL_UNDER_BAR: = 46.0

const BODY_TOP: = 96.0
const BODY_FONT: = 30
const BODY_INK: = Color8(214, 219, 255)
const NOTE_INK: = Color8(156, 158, 197)
const NOTE_FONT: = 24













const BTN_GREEN: = "dialog_standard_button"
const BTN_YELLOW: = "dialog_accept_button"




const BTN_ART: = Vector2(230, 90)
const BTN_X: = (PANEL.x - 230.0) * 0.5
const BTN_BACKUP_Y: = 300.0
const BTN_RESTORE_Y: = 430.0
const BTN_INK_TOP: = 35.0




const BTN_FONT: = 36

const NOTE_Y: = 560.0

const LINE_PITCH: = 1.3

var _tower: Node = null
var _u: = 1.0
var _root: Control = null
var _panel: Control = null
var _busy: = false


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

	var title_h: float = tower._title_bar(bg_root, "BACKUP/RESTORE")
	tower._show_close_button(true)


	var tex: Texture2D = load("res://assets/ui/dialog/ff_dialog.png")
	_panel = Control.new()
	_panel.position = Vector2((vp.x - PANEL.x * _u) * 0.5, title_h + PANEL_UNDER_BAR * _u)
	_root.add_child(_panel)
	if tex != null:
		var sp: = Sprite2D.new()
		sp.texture = tex
		sp.centered = false
		sp.scale = Vector2(_u, _u)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_panel.add_child(sp)

	_paragraph("Keep a copy of your tower as a file, or put a copy back.", 
		BODY_TOP, BODY_FONT, BODY_INK)

	_button("BACKUP", BTN_BACKUP_Y, BTN_GREEN, func() -> void : _do_backup())
	_button("RESTORE", BTN_RESTORE_Y, BTN_YELLOW, func() -> void : _do_restore())




	_paragraph("Restoring keeps your current tower as the backup copy.", 
		NOTE_Y, NOTE_FONT, NOTE_INK)










func _paragraph(text: String, top: float, font_art: int, ink: Color) -> float:
	var font_px: int = int(round(font_art * _u))
	var budget: float = PANEL.x * 0.84 * _u * _tower.TEXT_SCALE / _tower.SCALE
	var y: = top
	for ln in _tower.wrap_lines(text, font_px, budget):
		_tower._text(_panel, str(ln), Vector2(PANEL.x * 0.08 * _u, y * _u), ink, budget, font_px)
		y += float(font_art) * LINE_PITCH
	return y


func _button(label: String, top: float, art: String, act: Callable) -> void :
	var tex: Texture2D = load("res://assets/ui/dialog/%s.png" % art)
	var size: Vector2 = BTN_ART
	if tex != null:
		var sp: = Sprite2D.new()
		sp.texture = tex
		sp.centered = false
		sp.scale = Vector2(_u, _u)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sp.position = Vector2(BTN_X, top) * _u
		_panel.add_child(sp)
	var budget: float = size.x * 0.88 * _u * _tower.TEXT_SCALE / _tower.SCALE
	_tower._text(_panel, label, 
		Vector2((BTN_X + size.x * 0.06) * _u, (top + BTN_INK_TOP) * _u), 
		Color.WHITE, budget, _tower.fit_font(label, int(round(BTN_FONT * _u)), budget))
	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.position = Vector2(BTN_X, top) * _u
	btn.size = size * _u
	btn.set_meta("backup_button", label)
	btn.pressed.connect(act)
	_panel.add_child(btn)




func _do_backup() -> void :
	if _busy:
		return
	Sound.play("settingsCheckbox")




	_tower._write_save(true)
	var fname: = SaveGame.suggested_filename()
	var txt: String = _tower._save.export_text()
	var err: = SaveTransfer.offer_download(_tower, fname, txt)
	if err != "":
		_tower.tell("BACKUP", "The file could not be saved: %s" % err)
		return
	_tower.tell("BACKUP", "Saved %s — %d KB." % [fname, int(ceil(txt.length() / 1024.0))])





func _do_restore() -> void :
	if _busy:
		return
	_busy = true
	Sound.play("settingsCheckbox")
	begin_restore(_tower, func() -> void : _busy = false)








static func begin_restore(tower: Node, after_pick: = Callable()) -> void :
	SaveTransfer.request_upload(tower, func(txt: String) -> void :
		if after_pick.is_valid():
			after_pick.call()
		if not is_instance_valid(tower):
			return
		if txt.strip_edges().is_empty():
			return
		var why: = SaveGame.validate_text(txt)
		if why != "":
			tower.tell("RESTORE", "That file cannot be used — %s." % why)
			return
		tower.ask("", "RESTORE", 
			"Replace your tower with this save? Your current tower is kept as the backup copy.", 
			func() -> void : install(tower, txt)))





static func install(tower: Node, txt: String) -> void :
	var err: = SaveGame.import_text(txt)
	if err != "":
		tower.tell("RESTORE", "The save could not be restored — %s." % err)
		return
	tower.get_tree().reload_current_scene()


func close() -> void :
	closed.emit()
	queue_free()
