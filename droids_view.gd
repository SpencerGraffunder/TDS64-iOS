extends CanvasLayer
class_name DroidsView












































signal closed


var _rescan: Button = null
var _rescanned: = false
var _rescan_tick: = 0.0






















var _scanning: = false


var _scan_started: = 0.0
const SCAN_SECONDS: = 2


const RESCAN_LABEL_SCAN: = Rect2(110, 15, 210, 57)
const DOTS_AT: = Vector2(321, 7)

const RESCAN_REFRESH: = 1.0

const ROW: = Vector2(636, 221)



const RESCAN_ART: = Vector2(377, 123)
const RESCAN_ANCHOR: = Vector2(0.64, 1.0)
const RESCAN_INSET: = 10.0
const RESCAN_LABEL: = Rect2(110, 15, 181, 57)

const RESCAN_LABEL_WIDE: = Rect2(110, 15, 237, 57)

const RESCAN_SUB: = Rect2(13, -40, 425, 40)
const RESCAN_SUB_INK: = Color8(156, 158, 197)
const RESCAN_BUX_AT: = Vector2(295, 27)

const RESCAN_TOP: = 200.0


const QUALITY: = Vector2(36, 126)
























const QUALITY_X: = 482.0
const QUALITY_ODD_X: = 119.0
const QUALITY_Y: = 49.5




const BUTTON_BIG: = Vector2(322, 53)

const BTN_SMALL_X: = 28.0
const BTN_MORE_X: = 228.0
const BTN_BIG_X: = 65.0




const BTN_Y: = ROW.y - 30.0 - BUTTON.y
const BTN_BIG_Y: = ROW.y - 30.0 - BUTTON_BIG.y


const ZOOM_X: = 582.0
const ZOOM_ODD_X: = 5.0
const ZOOM_Y: = ROW.y - 40.0 - 50.0
const BUTTON: = Vector2(197, 52)




const PANEL: = Rect2(16, 41, 424, 162)
const GLOW: = Vector2(555, 105)








const NAME_FONT: = 52
const INFO_FONT: = 39


const BTN_FONT: = 45


const BTN_INK: = 0.72


const ROW_ANIM_SCALE: = 2.0



const BTN_X: = 2.6


const MORE_GAP: = 9.0






const MORE_PLATE: = "invite_button"
const TOP: = 120.0
const ROW_GAP: = 14.0










const BOB_SECS: = [0.7, 1.2, 1.0]
const BOB_PIXELS: = 5.0








const LOC_ANIM_DELAY: = 0.075
const LOC_ANIM_SCALE: = 2.0









const HOVER_NAMES: = ["bronze", "silver", "gold"]



const RARE_KEYS: = ["kLowRareChance", "kMedRareChance", "kHighRareChance"]


const DISABLED_ALPHA: = 0.45

var _tower: Node
var _u: = 1.0
var _root: Control
var _list: VBoxContainer

var _row_gap: = 0.0





var split_side: = 0

func open(tower: Node) -> void :
	_tower = tower
	_u = tower.ui_u()
	layer = 27
	tower.add_child(self)









	tower._droids = self




	var vp: Vector2 = tower.ui_vp()
	var bg_root: = Control.new()
	tower.fit_screen_bg(bg_root, split_side)
	add_child(bg_root)
	_root = Control.new()
	_root.size = vp
	_root.position = tower.ui_origin_for(split_side)
	add_child(_root)









	var shade: = ColorRect.new()
	shade.color = Color(0.02, 0.03, 0.07, 1.0)
	shade.size = tower.get_viewport_rect().size
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	bg_root.add_child(shade)
	Starfield.make(bg_root, tower)




	SalvageBackdrop.make(bg_root, tower)


	var bar_art: float = _tower._title_bar(bg_root, 
		_tower.loc("kSalvageDroidsBay", "Salvage Droids"), split_side)










	var htex: Texture2D = load("res://assets/ui/droids/tut_button.png")
	if htex != null:
		var hs: Vector2 = htex.get_size() * _u
		var hbtn: = Button.new()
		hbtn.flat = true
		hbtn.focus_mode = Control.FOCUS_NONE
		hbtn.position = Vector2(
			roundf(_tower.ui_width() - _tower.SCALE * 0.5 * 10.0 - hs.x), 
			roundf(bar_art * _u + _tower.SCALE * 0.5))
		hbtn.size = hs
		hbtn.z_index = 3
		hbtn.set_meta("no_spend", true)


		hbtn.pressed.connect( func() -> void :
			Sound.play("salvageInfo")
			_tower.open_help("salvageDroids"))
		_root.add_child(hbtn)
		var hsp: = Sprite2D.new()
		hsp.texture = htex
		hsp.centered = false
		hsp.scale = Vector2(_u, _u)
		hsp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		hbtn.add_child(hsp)
















	if _tower.rescan_if_due():
		_enter_scan()
	_rescan_control()













	var list_h: float = vp.y - (RESCAN_TOP + _tower.HUD_BAR_H + 20.0) * _u
	var row_h: float = ROW.y * (vp.x * 0.96 / ROW.x)
	_row_gap = maxf(0.0, (list_h - 3.0 * row_h) / 5.0)
	_list = StockingView.make_scroller(_root, Vector2(0, RESCAN_TOP * _u), 
		Vector2(vp.x, list_h), int(_row_gap))
	_fill()








func _rescan_control() -> void :
















	var live: bool = not _tower.all_droids_launched()





	if _rescan != null and is_instance_valid(_rescan):
		if bool(_rescan.get_meta("live", false)) == live\
		and bool(_rescan.get_meta("scanning", false)) == _scanning:
			return
		_rescan.queue_free()



	var art: = "salvage_rescan_active" if (live and not _scanning) else "salvage_rescan_off"
	var tex: Texture2D = load("res://assets/ui/droids/%s.png" % art)
	if tex == null:
		return
	var vp: Vector2 = _tower.ui_vp()
	var drawn: Vector2 = RESCAN_ART * _u
	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.position = Vector2(roundf(vp.x * 0.5 - RESCAN_ANCHOR.x * drawn.x), 
		roundf(RESCAN_INSET * _tower.SCALE * 0.5))
	btn.size = drawn
	btn.disabled = not live
	btn.z_index = 3
	btn.set_meta("live", live)
	btn.set_meta("scanning", _scanning)

	_root.add_child(btn)
	_rescan = btn
	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(_u, _u)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.add_child(sp)





	if _scanning:
		btn.disabled = true
		_rescan_line(btn, RESCAN_LABEL_SCAN, 
			_tower.loc("kRescaningDroid", "RESCANNING"), Color.WHITE)
		var dots: = Anim.new()
		if dots.play("droids", "dots", LOC_ANIM_DELAY, _u):
			dots.position = Vector2(DOTS_AT.x, 
				RESCAN_ART.y - DOTS_AT.y - dots.frame_size().y) * _u
			dots.set_meta("scan_dots", true)
			btn.add_child(dots)
		return

	if not live:


		_rescan_line(btn, RESCAN_LABEL_WIDE, 
			_tower.loc("kRescanDroidDisabled", "RESCAN DISABLED"), Color.WHITE)
		_rescan_line(btn, RESCAN_SUB, 
			_tower.loc("kRescanWaiting", "Waiting for droids to return."), RESCAN_SUB_INK)
		return


	var cost: int = _tower.rescan_cost()
	var bux: Texture2D = load("res://assets/ui/bux.png")
	if bux != null:
		var bs: = Sprite2D.new()
		bs.texture = bux
		bs.centered = false
		bs.scale = Vector2(_u, _u)
		bs.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		bs.position = Vector2(RESCAN_BUX_AT.x, 
			RESCAN_ART.y - RESCAN_BUX_AT.y - bux.get_size().y) * _u
		btn.add_child(bs)
	_rescan_line(btn, RESCAN_LABEL, 
		_tower.loc("kRescanForBux", "RESCAN FOR %1$i").replace("%1$i", str(cost)), Color.WHITE)
	_rescan_line(btn, RESCAN_SUB, 
		_tower.loc("kAutoRescanIn", "AUTO RESCAN IN: %1$s")
			.replace("%1$s", FloorLogic.seconds_text(int(_tower.rescan_due_in()))), 
		RESCAN_SUB_INK).set_meta("countdown", true)
	btn.pressed.connect(_ask_rescan)




func _rescan_line(btn: Button, box: Rect2, text: String, ink: Color) -> Node2D:
	var span: float = box.size.x * _u * _tower.TEXT_SCALE / _tower.SCALE
	var px: int = _tower.fit_font(text, NAME_FONT, span)
	return _tower._text(btn, text, 
		Vector2(box.position.x, 
			RESCAN_ART.y - box.position.y - box.size.y
			+ (box.size.y - float(px) * 0.72 / _u) * 0.5) * _u, 
		ink, span, px)



func _rescan_countdown() -> void :
	if _rescan == null or not is_instance_valid(_rescan):
		return
	if not bool(_rescan.get_meta("live", false)):
		return
	for c in _rescan.get_children():
		if c.has_meta("countdown"):
			c.queue_free()
	var line: Node2D = _rescan_line(_rescan, RESCAN_SUB, 
		_tower.loc("kAutoRescanIn", "AUTO RESCAN IN: %1$s")
			.replace("%1$s", FloorLogic.seconds_text(int(_tower.rescan_due_in()))), 
		RESCAN_SUB_INK)
	if line != null:
		line.set_meta("countdown", true)



func _ask_rescan() -> void :
	var cost: int = _tower.rescan_cost()
	if _tower.bux < cost:
		return
	_tower.ask("kRescanDlgTitle", "RESCAN?", 
		_tower.loc("kRescanDlgMsg", "Rescan for %1$i bux?").replace("%1$i", str(cost)), 
		func() -> void :
			if _tower.rescan_droids():



				_rescanned = true
				_begin_scan())




func _begin_scan() -> void :
	_enter_scan()
	_fill()






func _enter_scan() -> void :
	_scanning = true
	_scan_started = Time.get_unix_time_from_system()







	Sound.play("salvageScan")




func _fill_scanning() -> void :
	var vp: Vector2 = _tower.ui_vp()
	var big: = Anim.new()
















	if big.play("droids", "salroids_rescan_button", LOC_ANIM_DELAY, 1.0):
		var frame: Vector2 = big.frame_size()
		if frame.y <= 0.0:
			return
		var fill: float = vp.y / frame.y
		big.scale = Vector2(fill, fill)







		var plate_top: float = RESCAN_INSET * _tower.SCALE * 0.5
		big.position = Vector2(roundf(vp.x * 0.5 - frame.x * fill * 0.5), 
			roundf(plate_top + RESCAN_ART.y * _u * 0.5))


		big.set_meta("scan_anim", true)
		_root.add_child(big)


		var scroller: Node = _list
		while scroller != null and scroller.get_parent() != _root:
			scroller = scroller.get_parent()
		if scroller != null:
			_root.move_child(big, maxi(0, scroller.get_index()))


func _fill() -> void :
	_rescan_control()
	for c in _list.get_children():
		c.queue_free()







	var top_spacer: = Control.new()
	top_spacer.custom_minimum_size = Vector2.ZERO
	top_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_list.add_child(top_spacer)


	for c2 in _root.get_children():
		if (c2 as Node).has_meta("scan_anim"):
			c2.queue_free()



	if _scanning:
		_fill_scanning()
	for tier in Salvage.droids().size():
		_row(tier)

	Press.wire_all(self)














const REFRESH: = 0.25
var _t: = 0.0
var _was_flying: = false

var _helped: = false


func _process(delta: float) -> void :
	_bob_all()






	if not _helped:
		_helped = true
		if not _tower.help_seen(_tower.HELP_SEEN_DROIDS):
			_tower.mark_help_seen(_tower.HELP_SEEN_DROIDS)
			_tower.open_help("salvageDroids")
			return























	if _finger_down():
		return



	if _scanning:
		if int(Time.get_unix_time_from_system()) - int(_scan_started) > SCAN_SECONDS:


			_scanning = false
			_rescanned = false
			_fill()
		return
	if (_tower._planet == null or not is_instance_valid(_tower._planet))\
	and _tower.rescan_if_due():


		_rescanned = false
		_begin_scan()
	_rescan_tick += delta
	if _rescan_tick >= RESCAN_REFRESH:
		_rescan_tick = 0.0
		_rescan_countdown()









	var flying: = false
	for tier in Salvage.droids().size():
		if _tower.droid_is_out(tier):
			flying = true
			break
	_announce_returns()
	if not flying:
		if _was_flying:
			_was_flying = false
			_fill()
		return
	_was_flying = true
	_t += delta
	if _t < REFRESH:
		return
	_t = 0.0
	_fill()




func _finger_down() -> bool:
	for row in _list.get_children():
		for c in (row as Node).get_children():
			if c is Button and (c as Button).button_pressed:
				return true
	return false



func _bob_all() -> void :
	for row in _list.get_children():
		for c in (row as Node).get_children():
			if c is Sprite2D and (c as Sprite2D).has_meta("bob_tier"):
				_bob(c)


func _row(tier: int) -> void :
	var vp: Vector2 = _tower.ui_vp()
	var k: float = vp.x * 0.96 / ROW.x
	var d: = Salvage.droid(tier)
	var out: bool = _tower.droid_is_out(tier)
	var left: float = _tower.droid_left(tier)







	var row: = Control.new()
	row.custom_minimum_size = Vector2(vp.x, ROW.y * k)
	row.mouse_filter = Control.MOUSE_FILTER_PASS
	row.set_meta("droid_row", tier)
	_list.add_child(row)
	var x0: float = (vp.x - ROW.x * k) * 0.5











	var flip: bool = tier % 2 == 1
	var mirror: = func(x_art: float, w_art: float) -> float:
		return x0 + (ROW.x - x_art - w_art if flip else x_art) * k



	var container: = _art(row, 
		"droid_container_launched" if out else "droid_container", 
		Vector2(x0, 0), k)





	if container != null:
		container.flip_h = flip


















	if _scanning:
		var planet_at_s: = Vector2(mirror.call(GLOW.x, 0.0), GLOW.y * k)
		var scan: = Anim.new()
		if scan.play("droids", "salroids_rescan", LOC_ANIM_DELAY, k * ROW_ANIM_SCALE):
			scan.clock_synced = true
			scan.position = (planet_at_s
				- scan.frame_size() * k * ROW_ANIM_SCALE * 0.5).round()
			scan.set_meta("scan_planet", tier)
			row.add_child(scan)
		var line_s: String = _tower.loc("kDroidScanning", "Scanning")
		var tx: float = mirror.call(PANEL.position.x + 24.0, PANEL.size.x - 48.0)
		var tw: float = (PANEL.size.x - 48.0) * k * _tower.TEXT_SCALE / _tower.SCALE
		_tower._text(row, line_s, Vector2(tx, (PANEL.position.y + 56.0) * k), 
			Color(0.8, 0.85, 1.0), tw, _tower.fit_font(line_s, INFO_FONT, tw))
		return























	var bonus: int = Salvage.rewards_for(0, int(_tower._save.fb_invites))
	if bonus > 1:
		var plate: = _art(row, "extra_cargo_container", Vector2(mirror.call(520.0, 90.0), 0.0), k)
		if plate != null:
			var cap: String = _tower.loc("kDroidBonusRewards", "+%1$i")\
			.replace("%1$i", str(bonus - 1))














			var span: float = 30.0 * k * _tower.TEXT_SCALE / _tower.SCALE
			_tower._text(row, cap, 
				Vector2(mirror.call(520.0 + 38.0, 30.0), 18.0 * k), 
				Color.WHITE, span, _tower.fit_font(cap, 25.0 * k * 2.0, span))


	var qsp: Sprite2D = _art(row, "droid_quality_%d" % tier, 
		Vector2(x0 + (QUALITY_ODD_X if flip else QUALITY_X) * k, QUALITY_Y * k), k)
	if qsp != null:





		qsp.flip_h = flip













	var planet_at: = Vector2(mirror.call(GLOW.x, 0.0), GLOW.y * k)

	var loc_key: String = str(_tower.droid_offer(tier).get("uid", ""))
	var planet_art: = "planet"
	if loc_key != "" and ResourceLoader.exists(
			"res://assets/ui/droids/%s_planet.png" % loc_key):
		planet_art = "%s_planet" % loc_key
	var planet: = _art_centred(row, planet_art, planet_at, k)
	if planet != null:
		planet.set_meta("bob_tier", tier)
		planet.set_meta("bob_home", planet.position.y)
		_bob(planet)


	if out:
		var hover: = Anim.new()

		if hover.play("droids", "%s_planet_hover" % HOVER_NAMES[tier % HOVER_NAMES.size()], 
				LOC_ANIM_DELAY, 1.0) and planet != null:
			hover.clock_synced = true
			hover.set_meta("hover", tier)
			planet.add_child(hover)











	if not out:
		var reticle: = Anim.new()
		if reticle.play("droids", "salroids_loc_anim%d" % (tier + 1), LOC_ANIM_DELAY, 
				k * LOC_ANIM_SCALE):


			reticle.clock_synced = true
			reticle.position = (planet_at - reticle.frame_size() * k * LOC_ANIM_SCALE
				* 0.5).round()
			reticle.set_meta("reticle", tier)
			row.add_child(reticle)






	if planet != null:
		var pbtn: = Button.new()
		pbtn.flat = true
		pbtn.focus_mode = Control.FOCUS_NONE
		var psize: Vector2 = planet.texture.get_size() * k
		pbtn.position = planet.position
		pbtn.size = psize
		pbtn.pressed.connect( func() -> void : _tower.open_planet_info(tier))


		pbtn.set_meta("no_spend", true)
		row.add_child(pbtn)






		var zoom: Texture2D = load("res://assets/ui/droids/planet_zoom.png")
		if zoom != null:
			var zs: Vector2 = zoom.get_size() * k
			var zsp: = Sprite2D.new()
			zsp.texture = zoom
			zsp.centered = false
			zsp.scale = Vector2(k, k)
			zsp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			zsp.position = Vector2(
				x0 + (ZOOM_ODD_X if flip else ZOOM_X) * k, ZOOM_Y * k).round()
			zsp.set_meta("planet_zoom", tier)
			row.add_child(zsp)







			var zbtn: = Button.new()
			zbtn.flat = true
			zbtn.focus_mode = Control.FOCUS_NONE
			zbtn.position = zsp.position
			zbtn.size = zs
			zbtn.set_meta("no_spend", true)
			zbtn.pressed.connect( func() -> void : _tower.open_planet_info(tier))
			row.add_child(zbtn)

	var text_x: float = mirror.call(PANEL.position.x + 24.0, PANEL.size.x - 48.0)
	var text_w: float = (PANEL.size.x - 48.0) * k * _tower.TEXT_SCALE / _tower.SCALE


	var btn_x: float = mirror.call(PANEL.position.x + BTN_X, BUTTON.x)
	var loc: Dictionary = _tower.droid_offer(tier)


	var where: String = _tower.loc(str(loc.get("name", "")), str(loc.get("uid", "")))


	if not out:
		where = _tower.loc("kSalRoidsSendTo", "Send to %1$s").replace("%1$s", where)





	_tower._text(row, where, Vector2(text_x, (PANEL.position.y + 14.0) * k), 
		Color.WHITE, text_w, _tower.fit_font(where, NAME_FONT, text_w))




	var line: = ""
	if out:










		var total: float = maxf(1.0, float(d.get("minutes", 1)) * 60.0 / FloorLogic.TIME_SCALE)
		var p: float = clampf(1.0 - left / total, 0.0, 1.0)
		var key: = "kSalRoidsHeading"
		if p > 0.75:
			key = "kSalRoidsReturning"
		elif p > 0.25:
			key = "kSalRoidsScouting"

		line = _tower.loc(key, "%1$s").replace("%1$s", 
			FloorLogic.seconds_text(int(left * FloorLogic.TIME_SCALE)))
	else:


		line = _tower.loc(RARE_KEYS[tier % RARE_KEYS.size()], "")
	_tower._text(row, line, Vector2(text_x, (PANEL.position.y + 56.0) * k), 
		Color(0.8, 0.85, 1.0), text_w, _tower.fit_font(line, INFO_FONT, text_w))

	if out:
		_meter(row, text_x, k, left, float(d.get("minutes", 1)) * 60.0 / FloorLogic.TIME_SCALE)
		return






	var big: bool = tier != 0
	var bx: float = mirror.call(BTN_BIG_X if big else BTN_SMALL_X, 
		BUTTON_BIG.x if big else BUTTON.x)
	var by: float = (BTN_BIG_Y if big else BTN_Y) * k


	var cost: int = _tower.launch_cost(tier)
	var afford: bool = _tower.bux >= cost





	var launch: String = _tower.loc("kFree", "FREE") if cost <= 0\
	else _tower.loc("kDroidLaunchFor", "LAUNCH FOR %1$i").replace("%1$i", str(cost))
	_button(row, launch.to_upper() if afford else "NEED %d BUX" % cost, 
		Vector2(bx, by), k, tier, 
		( func() -> void :



			if cost <= 0:
				if _tower.launch_droid(tier):
					_fill()
				return
			_tower.ask("kPayLaunchDlgTitle", "Launch?", 
				_tower.loc("kPayLaunchDlgMsg", "Launch salvage droid for %1$i Bux?")
					.replace("%1$i", str(cost)), 
				func() -> void :
					if _tower.launch_droid(tier):
						_fill())) if afford else Callable(), big, cost > 0)





























	if not big:
		_more_button(row, Vector2(mirror.call(BTN_MORE_X, BUTTON.x), by), k)






func _meter(row: Control, at_x: float, k: float, left: float, total: float) -> void :
	var bg: Texture2D = load("res://assets/ui/droids/salvage_meter_bg.png")
	if bg == null:
		return
	var at: = Vector2(at_x, (PANEL.position.y + 100.0) * k)
	_art(row, "salvage_meter_bg", at, k)
	var fill: Texture2D = load("res://assets/ui/droids/salvage_meter_fill.png")
	if fill == null or total <= 0.0:
		return
	var done: float = clampf(1.0 - left / total, 0.0, 1.0)
	var sp: = Sprite2D.new()
	sp.texture = fill
	sp.centered = false
	sp.scale = Vector2(k, k)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.position = at + Vector2(5.0, 5.0) * k


	sp.region_enabled = true
	sp.region_rect = Rect2(0, 0, fill.get_size().x * done, fill.get_size().y)
	row.add_child(sp)











const BUX_ICON: = Vector2(46, 28)
const BUX_AT_SMALL: = Vector2(140.0, 52.0 - 12.0 - 28.0)
const BUX_AT_BIG: = Vector2(265.0, 53.0 - 12.0 - 28.0)


func _button(row: Control, label: String, at: Vector2, k: float, tier: int, 
		on_press: Callable, big: = false, bux_icon: = false) -> void :
	var live: bool = not on_press.is_null()
	var frame: String = "droid_container_button_big" if big else "droid_container_button"
	var size: Vector2 = BUTTON_BIG if big else BUTTON










	var plate: Sprite2D = _art(row, frame, at, k)
	if plate != null and not live:
		plate.modulate = Color(1, 1, 1, DISABLED_ALPHA)
	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.position = at
	btn.size = size * k
	btn.set_meta("droid_btn", "%d:%s" % [tier, label])

	btn.disabled = not live
	if live:
		btn.pressed.connect(on_press)
	row.add_child(btn)











	var band: Vector2 = BUX_AT_BIG if big else BUX_AT_SMALL







	var caption_w: float = band.x if bux_icon else size.x
	var span: float = caption_w * k * _tower.TEXT_SCALE / _tower.SCALE
	var px: int = _tower.fit_font(label, BTN_FONT, span)
	var ink_h: float = float(px) * BTN_INK
	_tower._text(row, label, 
		at + Vector2(0, band.y * k + (BUX_ICON.y * k - ink_h) * 0.5), 
		Color.WHITE if live else Color(1, 1, 1, DISABLED_ALPHA), span, px)
	if bux_icon:
		var tex: Texture2D = load("res://assets/ui/bux.png")
		if tex != null:
			var ic: = Sprite2D.new()
			ic.texture = tex
			ic.centered = false
			ic.scale = Vector2(k, k)
			ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			ic.position = at + (BUX_AT_BIG if big else BUX_AT_SMALL) * k
			if not live:
				ic.modulate = Color(1, 1, 1, DISABLED_ALPHA)
			ic.set_meta("bux_icon", tier)
			row.add_child(ic)










func _more_button(row: Control, at: Vector2, k: float) -> void :
	var plate: Sprite2D = _art(row, MORE_PLATE, at, k)
	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.position = at
	btn.size = BUTTON * k
	btn.set_meta("droid_btn", "0:GET MORE")


	btn.pressed.connect( func() -> void : _tower.feature_unavailable())
	row.add_child(btn)
	if plate != null:
		Press.wire(btn, plate)





	var ink_h: float = float(BTN_FONT) * BTN_INK
	_tower._text(row, _tower.loc("kMoreCargo", "GET MORE"), 
		at + Vector2(0, BUX_AT_SMALL.y * k + (BUX_ICON.y * k - ink_h) * 0.5), 
		Color.WHITE, BUTTON.x * k * _tower.TEXT_SCALE / _tower.SCALE, BTN_FONT)




func _art_centred(parent: Control, name: String, at: Vector2, k: float) -> Sprite2D:
	var tex: Texture2D = load("res://assets/ui/droids/%s.png" % name)
	if tex == null:
		return null
	return _art(parent, name, at - tex.get_size() * k * 0.5, k)





func _bob(planet: Sprite2D) -> void :
	var tier: int = int(planet.get_meta("bob_tier", 0))
	var secs: float = float(BOB_SECS[tier % BOB_SECS.size()])
	var k: float = planet.scale.y
	var phase: float = fmod(Time.get_ticks_msec() / 1000.0, secs * 2.0) / secs

	var up: float = phase if phase < 1.0 else 2.0 - phase
	if tier % 2 == 1:
		up = 1.0 - up
	planet.position.y = float(planet.get_meta("bob_home", planet.position.y))\
	- up * BOB_PIXELS * k


func _art(parent: Control, name: String, at: Vector2, k: float) -> Sprite2D:
	var tex: Texture2D = load("res://assets/ui/droids/%s.png" % name)
	if tex == null:
		return null
	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(k, k)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.position = at
	parent.add_child(sp)
	return sp


func close_view() -> void :



	if _tower != null and is_instance_valid(_tower) and _tower._droids == self:
		_tower._droids = null
	closed.emit()
	queue_free()




var _announced: = {}




















func _announce_returns() -> void :
	if _tower._planet != null and is_instance_valid(_tower._planet):
		return
	for tier in Salvage.droids().size():
		var home: bool = _tower.droid_is_out(tier) and _tower.droid_left(tier) <= 0.0
		if not home:
			_announced.erase(tier)
			continue
		if _announced.has(tier):
			continue
		_announced[tier] = true
		_tower.notice_droid_returned()
		return
