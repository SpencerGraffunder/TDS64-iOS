extends CanvasLayer
class_name MissionView












signal closed




signal shut











const CHAMBER: = Vector2(160.0, 178.0)





const CHAMBER_TOP: = 247.0






















const CHAMBER_LAYERS: = ["zoomView_Window", "zoomView_windowGlow", 
	"", "under", "band", "scan", "holo", "zoomView_emperor", "zoomView_emperorGlow", 
	"zoomView_vader", "zoomView_vaderGlow"]












const HOLO_FRAMES: = 20
const HOLO_FRAME_SECS: = 1.0 / 7.0



const HOLO_SIZE: = Vector2(21.5, 31.9)
const HOLO_FOOT: = 163.0





const STATION_DIM: = 0.25


const STATION_TOP: = 45.0
const PROGRESS_GAP: = 6.0
const PROGRESS_FONT: = 34








const PROGRESS_GREEN: = Color8(60, 203, 67)





const UNDER_SCALE: = 0.183
const UNDER_FOOT: = 2.0



const CHAMBER_GLOWS: = ["zoomView_windowGlow", "zoomView_emperorGlow", "zoomView_vaderGlow"]













const GLOW_PERIOD: = 4.0


const GLOW_MIN: = 127.0 / 255.0





const PANEL_ART: = Vector2(490.0, 406.0)




const PANEL_WIDTH_SHARE: = 0.972 * 0.9














const PANEL_TOP: = 250.0
const PANEL_TOP_REF_H: = 1920.0






const GLOW_ALPHA: = 1.0

const BAND_Z: = 9










const SCAN_SPEED: = 15.0

const OPEN_SECONDS: = 0.26
const PANEL_DELAY: = 0.5

const STILL_FRAME: = Vector4(257.0, 4.0, 124.0, 54.0)































const SCAN_MID: = Vector2(80.0, 76.0)
const SCAN_W: = 76.0
const SCAN_H: = 148.0


const BAND_INK: = Rect2(26.0, 0.0, 100.0, 152.0)



const PANEL_STRIP_H: = 40.0
const TITLE_FONT: = 54




const TITLE_DARK: = Color8(0, 0, 0)


const TITLE_DROP: = 5.0
const NAME_Y: = 8.0











const DESC_BOX: = Rect2(15.0, 65.0, 460.0, 191.0)




const DESC_FONT: = 64
const DESC_LINE: = 38.0



const REWARD_MID: = 276.0
const REWARD_GAP: = 5.0
const REWARD_FONT: = 48












const REWARD_LABEL: = Color8(126, 138, 154)
const REWARD_VALUE: = Color8(245, 255, 86)


const COIN_SCALE: = 1.05





const BUX_SCALE: = 1.25
const BUX_GAP: = 6.0


const BUTTON_INK: = 0.72










const SKIPPED_Y: = 428.0
const SKIPPED_FONT: = 24
const BUTTON_ART: = Vector2(301.0, 86.0)


const BUTTON_Y: = 295.0




const BUTTON_FONT: = DESC_FONT



const COLLECT_FONT: = 46

var _tower: Node
var _u: = 1.0
var _panel: Control

var _panel_k: = 1.0


var _k: = 1.0

var _glows: Array = []
var _glow_t: = 0.0

var _holo: Array = []
var _holo_frame: = 0
var _holo_t: = 0.0

var _scan: Node2D = null
var _scan_tile: = 1.0




var _room: Node2D = null
var _band: Sprite2D = null
var _scan_box: Control = null
var _station: Sprite2D = null
var _holo_static: Sprite2D = null

var _progress: Node2D = null
var _open_t: = 0.0
var _panel_open: = false
var _closing: = false

var _reopen: = false
var _reopen_from_menu: = false
var _vp: = Vector2.ZERO



var _key: = ""





var split_side: = 0

func open(tower: Node) -> void :
	_tower = tower
	_u = tower.ui_u()
	layer = 20
	tower.add_child(self)



	var vp: Vector2 = tower.ui_vp()
	var bg_root: = Control.new()
	tower.fit_screen_bg(bg_root, split_side)
	add_child(bg_root)
	var root: = Control.new()
	root.size = vp
	root.position = tower.ui_origin_for(split_side)
	add_child(root)



	var back: = ColorRect.new()
	back.color = Color(0.02, 0.03, 0.08, 1.0)
	back.size = tower.get_viewport_rect().size
	back.mouse_filter = Control.MOUSE_FILTER_STOP
	bg_root.add_child(back)
	_vp = vp


	_room = Node2D.new()
	root.add_child(_room)



	Starfield.make(_room, _tower)
	_panel_k = vp.x * PANEL_WIDTH_SHARE / PANEL_ART.x
	_death_star(_room, vp)

	_panel = Control.new()
	_panel.position = Vector2((vp.x - PANEL_ART.x * _panel_k) * 0.5, 
		maxf(PANEL_TOP, PANEL_TOP * vp.y / PANEL_TOP_REF_H)).round()
	_panel.size = PANEL_ART * _panel_k
	_room.add_child(_panel)
	var frame: Texture2D = load("res://assets/ui/deathstar/container.png")
	if frame != null:
		var fsp: = Sprite2D.new()
		fsp.texture = frame
		fsp.centered = false
		fsp.scale = Vector2(_panel_k, _panel_k)
		fsp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_panel.add_child(fsp)
	refresh()



	_split(_room, 0.0)





	for late in _late():
		_split(late, 0.0)
		late.visible = false
	_open(_room)














func _death_star(root: Node, vp: Vector2) -> void :
	var stage: = DeathStar.stage_for(_tower)








	var floor_y: float = vp.y - _tower.HUD_BAR_H * _u
	var k: float = maxf(vp.x / CHAMBER.x, floor_y / CHAMBER.y)
	_k = k
	var at: = Vector2((vp.x - CHAMBER.x * k) * 0.5, floor_y - CHAMBER.y * k)
	var under: Texture2D = load("res://assets/ui/deathstar/zoomView_under_glow.png")
	for name in CHAMBER_LAYERS:
		if str(name) == "under":



			if under != null:












				var usp: = Sprite2D.new()
				usp.texture = under
				usp.centered = false
				var uk: float = UNDER_SCALE * k
				usp.scale = Vector2(uk, uk)
				usp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				usp.position = Vector2(
					at.x + (CHAMBER.x * 0.5 - under.get_size().x * UNDER_SCALE * 0.5) * k, 
					at.y + (CHAMBER.y + UNDER_FOOT) * k - under.get_size().y * uk).round()
				root.add_child(usp)



				_glows.append(usp)
			continue
		if str(name) == "band":






















			_band = _chamber_piece(root, "zoomView_green_holo_bg", at, k)
			if _band != null:
				_band.modulate = Color(1, 1, 1, GLOW_ALPHA)
			continue
		if str(name) == "scan":




















			var lines: Texture2D = load("res://assets/ui/dialog/scan_lines.png")
			if lines != null:



				var strip: = Vector2(SCAN_W, SCAN_H)
				var box: = Control.new()
				box.position = (at + (SCAN_MID - strip * 0.5) * k).round()
				box.size = strip * k
				box.clip_contents = true
				box.mouse_filter = Control.MOUSE_FILTER_IGNORE
				root.add_child(box)
				_scan_box = box
				_scan = Node2D.new()
				box.add_child(_scan)
















				var tk: float = _u
				_scan_tile = lines.get_size().y * tk
				for cx in int(ceil(box.size.x / (lines.get_size().x * tk))) + 1:
					for cy in int(ceil(box.size.y / _scan_tile)) + 1:
						var lsp: = Sprite2D.new()
						lsp.texture = lines
						lsp.centered = false
						lsp.scale = Vector2(tk, tk)
						lsp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
						lsp.position = Vector2(cx * lines.get_size().x * tk, cy * _scan_tile)
						_scan.add_child(lsp)
			continue
		if str(name) == "holo":
			for i in HOLO_FRAMES:
				var htex: Texture2D = load("res://assets/ui/deathstar/HoloRot_%02d.png" % i)
				if htex == null:
					continue
				var hsp: = Sprite2D.new()
				hsp.texture = htex
				hsp.centered = false
				var hk: float = HOLO_SIZE.x * k / htex.get_size().x
				hsp.scale = Vector2(hk, hk)
				hsp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				hsp.position = Vector2(at.x + (CHAMBER.x * 0.5 - HOLO_SIZE.x * 0.5) * k, 
					at.y + HOLO_FOOT * k - htex.get_size().y * hk).round()
				hsp.visible = false
				root.add_child(hsp)
				_holo.append(hsp)




			var still: Texture2D = load("res://assets/ui/deathstar/HoloRot_static.png")
			if still != null:
				var reg: = AtlasTexture.new()
				reg.atlas = still
				reg.region = Rect2(STILL_FRAME.x, STILL_FRAME.y, STILL_FRAME.z, STILL_FRAME.w)
				_holo_static = Sprite2D.new()
				_holo_static.texture = reg
				_holo_static.centered = false
				var sk: float = HOLO_SIZE.x * k / STILL_FRAME.z
				_holo_static.scale = Vector2(sk, sk)
				_holo_static.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				_holo_static.position = Vector2(
					at.x + (CHAMBER.x * 0.5 - HOLO_SIZE.x * 0.5) * k, 
					at.y + HOLO_FOOT * k - STILL_FRAME.w * sk).round()
				root.add_child(_holo_static)
			continue
		var key: String = str(name) if str(name) != "" else "zoomView_deathStar%02d" % stage
		var sp: = _chamber_piece(root, key, at, k)
		if sp == null:
			continue
		if str(name) == "":
			_station = sp



			sp.modulate = Color.WHITE
		elif CHAMBER_GLOWS.has(key):
			_glows.append(sp)











	_tower._title_bar(self, _tower.loc("kMission", "Mission"), split_side)




	_progress = _tower._text(root, 
		_pascal(_tower.loc("kDeathStarProgress", "Death Star Progress")), 
		Vector2(0, at.y + (STATION_TOP - PROGRESS_GAP) * k - PROGRESS_FONT * BUTTON_INK), 
		PROGRESS_GREEN, vp.x * _tower.TEXT_SCALE / _tower.SCALE, PROGRESS_FONT)












func _late() -> Array:
	var out: Array = []
	for n in [_panel, _band, _scan_box]:
		if n != null and is_instance_valid(n):
			out.append(n)
	return out


func _split(n: CanvasItem, at: float) -> void :
	if n == null or not is_instance_valid(n):
		return
	if not n.has_meta("home_x"):
		n.set_meta("home_x", (n as Node2D).position.x if n is Node2D
			else (n as Control).position.x)




		n.set_meta("home_sx", (n as Node2D).scale.x if n is Node2D
			else (n as Control).scale.x)
	var home: float = float(n.get_meta("home_x"))
	var sx: float = float(n.get_meta("home_sx"))
	var x: float = home + (_vp.x * 0.5 - home) * (1.0 - at)
	if n is Node2D:
		(n as Node2D).scale.x = sx * maxf(at, 0.0001)
		(n as Node2D).position.x = x
	else:
		(n as Control).scale.x = sx * maxf(at, 0.0001)
		(n as Control).position.x = x


func _open(n: CanvasItem, delay: = 0.0) -> void :
	var t: = create_tween()
	t.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	if delay > 0.0:
		t.tween_interval(delay)
	t.tween_method( func(v: float) -> void : _split(n, v), 0.0, 1.0, OPEN_SECONDS)


func _chamber_piece(root: Node, key: String, at: Vector2, k: float) -> Sprite2D:
	var tex: Texture2D = load("res://assets/ui/deathstar/%s.png" % key)
	if tex == null:
		return null
	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(k, k)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.position = at.round()
	root.add_child(sp)
	return sp


func _w() -> float:
	return PANEL_ART.x * _panel_k * _tower.TEXT_SCALE / _tower.SCALE


func _state_key() -> String:
	var row: Dictionary = _tower.current_mission()
	return "%s|%d|%d|%d" % [MissionTable.uid_of(row), _tower.mission_progress(), 
		_tower.mission_target(), _tower.bux]


func refresh() -> void :
	_key = _state_key()
	for c in _panel.get_children():
		if c.has_meta("page"):
			c.queue_free()





	_line(_pascal(MissionTable.name_of(_tower.current_mission())
		if not _tower.current_mission().is_empty() else "The Emperor Asks"), 
		(PANEL_STRIP_H - TITLE_FONT * BUTTON_INK / _panel_k) * 0.5 + TITLE_DROP, 
		TITLE_DARK, TITLE_FONT)

	var row: Dictionary = _tower.current_mission()
	if row.is_empty():





		_centred(["THE EMPEROR HAS NO ORDERS", "AT THIS TIME"], Color(1, 1, 1, 0.8))
		return




	_centred(ConfirmDialog.wrap_to(MissionTable.describe(row), 
		DESC_BOX.size.x * _panel_k * _tower.TEXT_SCALE / _tower.SCALE, DESC_FONT, _tower), 
		Color.WHITE)

	var have: int = _tower.mission_progress()
	var want: int = MissionTable.target(row)
	var done: bool = have >= want
	_reward(int(row.get("coins", 0)))

	var skipped: Array = MissionTable.skipped(int(_tower._save.mission) + 1)
	if not skipped.is_empty():
		var names: Array = []
		for sk_any in skipped:
			names.append(MissionTable.name_of(sk_any))
		_line("SKIPPED (NOT BUILT): " + ", ".join(names), SKIPPED_Y, Color8(150, 190, 160), 
			SKIPPED_FONT)





	if done:


		_button("collect_bttn", _tower.loc("kCollectReward", "COLLECT REWARD"), true, _claim, 
			false, COLLECT_FONT)
	else:
		var skip: = int(row.get("skipCost", 0))














		if skip >= 1:
			_button("skip_bttn", _tower.loc("kSkipForD", "SKIP FOR %d") % skip, 
				_tower.bux >= skip, _skip, true)







static func _pascal(text: String) -> String:
	var out: Array = []
	for w in text.split(" ", false):
		var word: = str(w)
		out.append(word.substr(0, 1).to_upper() + word.substr(1).to_lower())
	return " ".join(out)


func _centred(lines: Array, col: Color) -> void :
	var n: int = lines.size()
	if n == 0:
		return
	var top: float = DESC_BOX.position.y + (DESC_BOX.size.y - n * DESC_LINE) * 0.5
	for i in n:
		_line(str(lines[i]), top + i * DESC_LINE, col, DESC_FONT)






func _reward(coins: int) -> void :
	var label: String = _tower.loc("kReward", "Reward:")
	var number: String = _tower._commas(coins) if _tower.has_method("_commas") else str(coins)
	var lw: float = _tower._text_width(label + " " + number, REWARD_FONT)\
	* _tower.SCALE / _tower.TEXT_SCALE




	var icon: Texture2D = load("res://assets/ui/coin.png")
	var iw: float = (icon.get_size().x * _panel_k * COIN_SCALE) if icon != null else 0.0
	var group: float = lw + (REWARD_GAP * _panel_k + iw if icon != null else 0.0)
	var x0: float = (PANEL_ART.x * _panel_k - group) * 0.5
	var mid: float = REWARD_MID * _panel_k






	var y: float = mid - REWARD_FONT * BUTTON_INK * 0.5
	var ink_mid: float = y + REWARD_FONT * BUTTON_INK * 0.5
	var n: Node = _tower._text(_panel, label, Vector2(x0, y), REWARD_LABEL, 0.0, REWARD_FONT)
	if n != null:
		n.set_meta("page", true)
	var word_w: float = _tower._text_width(label + " ", REWARD_FONT)\
	* _tower.SCALE / _tower.TEXT_SCALE
	var v: Node = _tower._text(_panel, number, Vector2(x0 + word_w, y), REWARD_VALUE, 0.0, 
		REWARD_FONT)
	if v != null:
		v.set_meta("page", true)
	if icon != null:
		var sp: = Sprite2D.new()
		sp.texture = icon
		sp.centered = false
		var ik: float = _panel_k * COIN_SCALE


		sp.scale = Vector2( - ik, ik)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sp.position = Vector2(x0 + lw + REWARD_GAP * _panel_k + icon.get_size().x * ik, 
			ink_mid - icon.get_size().y * ik * 0.5).round()
		sp.set_meta("page", true)
		_panel.add_child(sp)


func _line(text: String, y: float, col: Color, size: int) -> void :
	var n: Node = _tower._text(_panel, text, Vector2(0, y) * _panel_k, col, _w(), size)
	if n != null:
		n.set_meta("page", true)




func _button(art: String, label: String, on: bool, act: Callable, bux: = false, 
		font: = BUTTON_FONT) -> void :
	var at: = Vector2((PANEL_ART.x - BUTTON_ART.x) * 0.5, BUTTON_Y) * _panel_k
	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.position = at.round()
	btn.size = BUTTON_ART * _panel_k
	btn.disabled = not on
	btn.set_meta("page", true)
	btn.pressed.connect(act)
	_panel.add_child(btn)

	var tex: Texture2D = load("res://assets/ui/deathstar/%s.png" % art)
	if tex != null:
		var sp: = Sprite2D.new()
		sp.texture = tex
		sp.centered = false
		sp.scale = Vector2(_panel_k, _panel_k)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sp.modulate = Color.WHITE if on else Color(1, 1, 1, 0.45)
		btn.add_child(sp)











	var sheet: Texture2D = load("res://assets/ui/bux.png") if bux else null
	var gw: float = (sheet.get_size().x * _panel_k * BUX_SCALE) if sheet != null else 0.0
	var tw: float = _tower._text_width(label, font) * _tower.SCALE / _tower.TEXT_SCALE
	var shift: float = - (gw + BUX_GAP * _panel_k) * 0.5




	var mid_y: float = BUTTON_ART.y * _panel_k * 0.5
	_tower._text(btn, label, Vector2(shift, mid_y - font * BUTTON_INK * 0.5), Color.WHITE, 
		BUTTON_ART.x * _panel_k * _tower.TEXT_SCALE / _tower.SCALE, font)
	if sheet != null:
		var gsp: = Sprite2D.new()
		gsp.texture = sheet
		gsp.centered = false
		gsp.scale = Vector2(_panel_k * BUX_SCALE, _panel_k * BUX_SCALE)
		gsp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		gsp.position = Vector2((BUTTON_ART.x * _panel_k + tw) * 0.5 + shift
			+ BUX_GAP * _panel_k, 
			mid_y - sheet.get_size().y * _panel_k * BUX_SCALE * 0.5)
		btn.add_child(gsp)









func _claim() -> void :
	if not _tower.claim_mission().is_empty():




		Sound.play("imperialMissionReward")



		_reopen_from_menu = bool(_tower._from_menu)
		_tower._from_menu = false
		_reopen = true
		close()


func _skip() -> void :



	_tower.ask("kSkip?", "Skip?", 
		_tower.loc("kSkipMissionForD", "Skip Assignment for %d Imperial Bux?")
			%int((_tower.current_mission() as Dictionary).get("skipCost", 0)), 
		func() -> void :
			if _tower.skip_mission():
				refresh())


func _process(delta: float) -> void :
	if _closing:
		return
	if _state_key() != _key:
		refresh()



	if _scan != null and is_instance_valid(_scan):
		_scan.position.y = fposmod(_scan.position.y - SCAN_SPEED * _u * delta, _scan_tile)\
		- _scan_tile


	if not _panel_open:
		_open_t += delta
		if _open_t >= PANEL_DELAY:
			_panel_open = true
			for late in _late():
				late.visible = true
				_open(late)
			if _station != null and is_instance_valid(_station):
				_station.modulate = Color(STATION_DIM, STATION_DIM, STATION_DIM, 1.0)
			if _holo_static != null and is_instance_valid(_holo_static):
				_holo_static.visible = false
			if _progress != null and is_instance_valid(_progress):
				_progress.visible = false
	if _panel_open and not _holo.is_empty():
		_holo_t += delta
		while _holo_t >= HOLO_FRAME_SECS:
			_holo_t -= HOLO_FRAME_SECS
			_holo_frame = (_holo_frame + 1) % _holo.size()
		for i in _holo.size():
			(_holo[i] as Sprite2D).visible = i == _holo_frame
	if not _glows.is_empty():
		_glow_t += delta





		var p: float = fposmod(_glow_t, GLOW_PERIOD) / GLOW_PERIOD
		var a: float = GLOW_MIN + (1.0 - GLOW_MIN) * absf(2.0 * p - 1.0)
		for g_any in _glows:
			(g_any as Sprite2D).modulate = Color(1, 1, 1, a)






func close() -> void :
	if _closing:
		return
	_closing = true




	closed.emit()
	if _room == null or not is_instance_valid(_room):
		shut.emit()
		queue_free()
		return
	var t: = create_tween()
	t.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	t.tween_method( func(v: float) -> void : _split(_room, v), 1.0, 0.0, OPEN_SECONDS)
	t.tween_callback( func() -> void :
		shut.emit()
		if _reopen and _tower != null and is_instance_valid(_tower):
			_tower._from_menu = _reopen_from_menu
			_tower._open_missions()
		queue_free())
