extends CanvasLayer
class_name AlbumView


























signal closed

enum Tab{BITIZENS, LEVELS, SCENES}



const ALBUM_SET_OTHER: = 99999

const CELL: = Vector2(190, 200)
const GRID_COLS: = 3

const GRID_MARGIN: = 12.0


const ROW_GAP: = 24.3





const ROW_SLIDE: = 0.28
const HEADER: = Vector2(592, 71)


const HEADER_FONT: = 42















const SET_FONT: = 64
const SET_MID: = 37.0
















const SET_GAP: = 46.0
const SET_BAND: = 45.0


const HEADER_INK: = 0.62



const HEADER_INK_COLOUR: = Color8(185, 235, 254)
const TAB: = Vector2(162, 92)








const TAB_CLOSE_MARGIN: = 1.2








const TAB_LABEL: = Rect2(14, 16, 132, 50)







const TAB_LABEL_SINK: = 3.9














const TAB_FONT: = 40


const TAB_DARK: = Color.BLACK
const BAR_H: = 115.0


const CLOSE_ART: = Vector2(136, 112)
const QMARK: = Vector2(64, 74)










const ART_SCALE: = 5.9
const NAME_FONT: = 20



const LEVEL_HEADER: = Vector2(566, 56)


const ART_WIDTH: = 0.86
const NAME_STRIP: = 40.0

var _tower: Node
var _u: = 1.0



var _levels: LevelsList
var _root: Control
var _tab: = Tab.BITIZENS

var _page_view: Node = null


var _audit_bodies: Array = []
var _audit_t: = 0.0
var _audit_reseed_t: = 0.0
var _audit_walking: = true

var _leaving: = false
var _category: = 0
var _page: Control


func open(tower: Node, tab: = Tab.BITIZENS) -> void :



	tower.show_currency(false)
	_tower = tower
	_u = tower.ui_u()
	_tab = tab


	_category = clampi(int(tower._save.album_filter), 0, 5)
	tower._save.album_tab = _tab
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



	GlowBackground.make(bg_root, tower)



	_tower._title_bar(bg_root, _tower.loc("kAlbum", "Album"))
	_fill()
	_tabs()




func rows() -> Array:
	return Uniques.album_order()


















static var AUDIT_ALL: = false



const AUDIT_WALK: = 2.0
const AUDIT_STAND: = 2.0








const AUDIT_RESEED: = 4.0










func _auditing() -> bool:
	return AUDIT_ALL or (_tower != null and is_instance_valid(_tower)
		and bool(_tower.get("debug_album_all")))


func owned(row: Dictionary) -> bool:


	if AUDIT_ALL:
		return true
	return _really_owned(row)


func _really_owned(row: Dictionary) -> bool:
	return Uniques.is_owned(row, _tower._save.unlocked, _tower._save.costumes, 
		_tower._save.races)



func _scroller() -> ScrollList:
	if _page == null or not is_instance_valid(_page):
		return null
	for c in _page.get_children():
		if c is ScrollList:
			return c
	return null








func _process(delta: float) -> void :
	if not _auditing():
		return
	_audit_reseed_t += delta
	if _audit_reseed_t >= AUDIT_RESEED:
		_audit_reseed_t = 0.0
		_audit_reroll()
	_audit_t += delta
	var span: float = AUDIT_WALK if _audit_walking else AUDIT_STAND
	if _audit_t < span:
		return
	_audit_t = 0.0
	_audit_walking = not _audit_walking
	for e_any in _audit_bodies:
		_audit_set_walking(e_any, _audit_walking)


func _audit_set_walking(entry: Dictionary, on: bool) -> void :
	var b = entry.get("node")
	if b == null or not is_instance_valid(b):
		return
	if b.has_method("set_walking"):
		b.set_walking(on)
	elif "walking" in b:
		b.walking = on



func _audit_reroll() -> void :
	for e_any in _audit_bodies:
		var e: Dictionary = e_any
		if not bool(e.get("rolled", false)):
			continue
		var old_node = e.get("node")
		var parent = e.get("parent")
		if parent == null or not is_instance_valid(parent):
			continue
		var art: Node2D = _tower.make_collectable(e["row"], randi() % 100000 + 1)
		if art == null:
			continue
		if old_node != null and is_instance_valid(old_node):
			old_node.queue_free()
		art.scale = Vector2(_u, _u) * ART_SCALE
		art.position = (e["centre"] as Vector2) - Vector2(24.0, 24.0) * art.scale * 0.5
		parent.add_child(art)
		e["node"] = art
		_audit_set_walking(e, _audit_walking)


func _clear_page() -> void :
	_audit_bodies.clear()
	if _page != null and is_instance_valid(_page):
		_page.queue_free()
	_page = null




func _fill(keep_scroll: = false) -> void :
	var was_at: = 0.0
	if keep_scroll:
		var old_list: = _scroller()
		if old_list != null:
			was_at = old_list._pos
	_clear_page()
	var vp: Vector2 = _tower.ui_vp()
	_page = Control.new()




	var page_top: float = (_tower.title_bar_art() + PAGE_TOP_PAD) * _u
	_page.position = Vector2(0, page_top)









	_page.size = Vector2(vp.x, vp.y - page_top)
	_root.add_child(_page)





	for i in _root.get_child_count():
		var c: Node = _root.get_child(i)
		if c.has_meta("album_tab") or (c is Sprite2D
				and (c as Sprite2D).position.y > vp.y - BAR_H * _u - 1.0):
			_root.move_child(_page, i)
			break
	match _tab:
		Tab.LEVELS:
			_fill_levels()
		Tab.SCENES:
			_fill_scenes()
		_:
			_fill_bitizens()

	Press.wire_all(_root)
	if keep_scroll and was_at > 0.0:
		var list: = _scroller()
		if list != null:
			list._pos = was_at
			list._apply()



















func _fill_bitizens() -> void :
	var vp: Vector2 = _tower.ui_vp()
	var col: = StockingView.make_scroller(_page, Vector2.ZERO, _page.size, int(ROW_GAP * _u))


	var sets: = {}
	for row_any in rows():
		var row: Dictionary = row_any
		var key: = int(row.get("sort", ALBUM_SET_OTHER))
		if not sets.has(key):
			sets[key] = []
		(sets[key] as Array).append(row)
	var order: Array = sets.keys()
	order.sort()

	var slot: = 0
	for set_any in order:
		var set_id: = int(set_any)
		var members: Array = sets[set_id]
		var have: = 0
		for m in members:
			if owned(m):
				have += 1
		_slide_in(_set_header(col, vp, set_id, have, members.size()), slot, vp)
		slot += 1
		var pitch: = Vector2(vp.x / float(GRID_COLS), (CELL.y * _u) + ROW_GAP * _u)
		var i: = 0
		while i < members.size():
			var strip: = Control.new()
			strip.custom_minimum_size = Vector2(vp.x, CELL.y * _u)
			strip.mouse_filter = Control.MOUSE_FILTER_PASS
			col.add_child(strip)
			for c in GRID_COLS:
				if i + c >= members.size():
					break
				_cell(strip, members[i + c], Vector2(pitch.x * (float(c) + 0.5), 
					CELL.y * _u * 0.5))



			_slide_in(strip, slot, vp)
			slot += 1
			i += GRID_COLS
	_tail_spacer(col)







func _tail_spacer(col: Control) -> void :
	var pad: = Control.new()
	pad.custom_minimum_size = Vector2(_tower.ui_width(), BAR_H * _u)
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(pad)














func _set_header(col: Control, vp: Vector2, set_id: int, _have: int, _total: int) -> Control:
	var band: = Control.new()




	band.custom_minimum_size = Vector2(vp.x, (SET_GAP + SET_BAND) * (vp.x / HEADER.x))




	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(band)
	var hdr: Texture2D = load("res://assets/ui/album/bit_header.png")
	var k: float = vp.x / HEADER.x
	if hdr != null:
		var sp: = Sprite2D.new()
		sp.texture = hdr
		sp.centered = false
		k = vp.x / hdr.get_size().x
		sp.scale = Vector2(k, k)
		sp.position = Vector2(0, SET_GAP * k)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		band.add_child(sp)
	var name: String = _tower.loc("album_set_name_%d" % set_id, "")
	if name == "":
		name = _tower.loc("kSet D", "Set %d") % set_id
	_tower._text(band, name, 
		Vector2(0, (SET_GAP + SET_MID - SET_FONT * 0.5 * HEADER_INK) * k), HEADER_INK_COLOUR, 
		vp.x * _tower.TEXT_SCALE / _tower.SCALE, SET_FONT)
	return band








func _slide_in(row: Control, slot: int, vp: Vector2) -> void :
	if row == null:
		return







	var inner: = Control.new()
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.size = row.custom_minimum_size
	for c in row.get_children():
		row.remove_child(c)
		inner.add_child(c)
	row.add_child(inner)

	var from: float = vp.x if slot % 2 == 0 else - vp.x
	inner.set_meta("came_from", from)
	inner.position.x = from
	var t: Tween = inner.create_tween()
	t.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	t.tween_property(inner, "position:x", 0.0, ROW_SLIDE)




func _slide_out() -> float:
	var last: = 0.0
	var n: = 0
	for c in _all_rows():
		if not c.has_meta("came_from"):
			continue
		var t: Tween = c.create_tween()
		t.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
		t.tween_property(c, "position:x", float(c.get_meta("came_from")), ROW_SLIDE)
		last = ROW_SLIDE
		n += 1
	return last




func _all_rows() -> Array:
	var out: Array = []
	for c in _page.get_children():
		if c is ScrollList:
			for r in (c as ScrollList).get_children():
				if r is Control and not (r is ScrollBar):
					for row in (r as Control).get_children():
						if row is Control:
							for inner in (row as Control).get_children():
								if inner is Control and inner.has_meta("came_from"):
									out.append(inner)
	return out


func _owned_count() -> int:
	var n: = 0
	for r in rows():
		if owned(r):
			n += 1
	return n



func _cell(parent: Control, row: Dictionary, centre: Vector2) -> void :
	var have: = owned(row)
	var plate: Texture2D = load("res://assets/ui/album/%s.png" % (
		"album_char_container" if have else "album_char_container_locked"))
	var size: = CELL * _u
	if plate != null:
		var bg: = Sprite2D.new()
		bg.texture = plate
		bg.centered = false
		bg.scale = Vector2(_u, _u)
		bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		bg.position = centre - size * 0.5
		parent.add_child(bg)





	var art: Node2D = _tower.make_collectable(row, int(row.get("seed", 0)))
	if art != null:
		art.scale = Vector2(_u, _u) * ART_SCALE


		art.position = centre - Vector2(24.0, 24.0) * art.scale * 0.5
		if not have:
			art.modulate = Color(0, 0, 0, 1)
		parent.add_child(art)
		if _auditing():
			_audit_bodies.append({"node": art, "row": row, "parent": parent, "centre": centre, 
				"rolled": Uniques.scene_path(row) == ""})
	if not have:
		var q: Texture2D = load("res://assets/ui/album/album_qmark.png")
		if q != null:
			var qs: = Sprite2D.new()
			qs.texture = q
			qs.centered = false
			qs.scale = Vector2(_u, _u)
			qs.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			qs.position = centre - QMARK * _u * 0.5
			parent.add_child(qs)





	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_filter = Control.MOUSE_FILTER_PASS
	btn.position = centre - size * 0.5
	btn.size = size
	btn.pressed.connect( func() -> void :
		var sc: = parent.get_parent().get_parent()
		if sc is ScrollList and (sc as ScrollList).swallowed_drag():
			return
		_open_character(row))
	parent.add_child(btn)











func _open_character(row: Dictionary) -> void :



	Sound.play("characterAlbum")
	var page: = AlbumCharacterView.new()
	_page_view = page
	page.closed.connect( func() -> void :
		_page_view = null




		_tower.show_currency(false)
		_fill(true))


	_tower.show_currency(true)
	page.open(_tower, self, row)
	_tower._show_close_button(true)

















func _announce_unlock(row: Dictionary) -> void :
	var kind: = int(row.get("kind", Uniques.Kind.UNIQUE))
	if kind == Uniques.Kind.COSTUME or kind == Uniques.Kind.RACE:
		return
	var rebel: = bool(row.get("rebel", false))
	var title: String = _tower.loc("kAlbumUnlockRebTitle", "Rebel Identified") if rebel\
	else _tower.loc("kFinderUniqueImpUnlockTitle", "Access Granted")
	var body: String = _tower.loc("kFinderUniqueRebelUnlockMsgBody", 
		"We have identified the suspect as %s. Keep an eye out for further visits from them.") if rebel\
		else _tower.loc("kFinderUniqueImpUnlockMsgBody", 
		"%s now has access to the Death Star. Anticipate their return.")

	var pair: Array = _tower.loc("k,continue", ",CONTINUE").split(",")
	var d: = preload("res://confirm_dialog.gd").new()
	d.confirmed.connect( func() -> void : pass)
	d.declined.connect( func() -> void : pass)
	d.open(_tower, title, 
		ConfirmDialog.wrap_body(body.replace("%s", str(row["name"])), _tower), 
		str(pair[1]).to_upper() if pair.size() > 1 else "CONTINUE", "")






func _buy(row: Dictionary, cost: int) -> bool:
	if not _tower.buy_unique(row, cost):
		return false
	_fill()
	return true





func _kind_line(row: Dictionary) -> String:
	match int(row.get("kind", Uniques.Kind.UNIQUE)):
		Uniques.Kind.COSTUME:
			return "WEARS THE %s COSTUME" % str(row.get("costume", "")).to_upper()
		Uniques.Kind.RACE:
			return "ARRIVES ONCE %s ARE IN THE TOWER" % str(row.get("race", "")).to_upper()
		Uniques.Kind.LE:
			return "LIMITED EDITION"
		_:
			return "REBEL ALLY" if bool(row.get("rebel", false)) else "LOYAL TO THE EMPIRE"

































































func _level_head(col: Control, s: float) -> Control:
	var vp: Vector2 = _tower.ui_vp()
	var h: float = LevelsList.HEAD_ROW * s
	var box: = Control.new()
	box.custom_minimum_size = Vector2(vp.x, h)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(box)
	var t: = _list().type_id()
	var owned: = 0
	var all: = 0
	for f in _tower._rules.by_type(t):
		all += 1
		if (_tower._save.built as Array).has(str((f as Dictionary).get("uid", ""))):
			owned += 1
	var font: int = int(round(LevelsList.HEAD_FONT_ART * s))


	_tower._text(box, "%s %d/%d" % [_tower.loc(LevelsList.TAB_LONG[_category], LevelsList.TAB_LONG_FB[_category]), 
			owned, all], 
		Vector2(0, LevelsList.HEAD_TOP * s), 
		_tower.HEADER_TEXT_BY_TYPE.get(t, Color.WHITE), 
		vp.x * _tower.TEXT_SCALE / _tower.SCALE, font)
	return box






func _list() -> LevelsList:
	if _levels == null:
		_levels = LevelsList.new(_tower)
		_levels.page = _page
		_levels.u = _u
		_levels.show_owned = true
		_levels.show_discount = true
		_levels.album_price = true
		_levels.on_buy = func(f: Dictionary, cost: int) -> void : _buy_level(f, cost)
		_levels.on_category = func(t: int) -> void :
			_category = t
			_tower._save.album_filter = t
			_fill()
	_levels.category = _category
	_levels.page = _page
	_levels.u = _u
	return _levels


func _fill_levels() -> void :
	var vp: Vector2 = _tower.ui_vp()
	var ll: = _list()
	var s: float = ll.card_scale()




	if _category == 5 and not _tower._imperial_unlocked():
		_category = 0




	var sf: float = vp.x / (LevelsList.FILTER_NORMAL.x * 6.0)
	var under: float = LevelsList.FILTER_TOP * _u + LevelsList.FILTER_NORMAL.y * sf
	var col: = StockingView.make_scroller(_page, Vector2(0, under), 
		Vector2(vp.x, _page.size.y - under), 0)



	var slot: = 0
	_slide_in(_level_head(col, s), slot, vp)
	slot += 1
	for f_any in ll.rows():
		_slide_in(ll.card(col, f_any as Dictionary, s), slot, vp)
		slot += 1


	if _tower._const("enableComingSoon", 1.0) != 0.0:
		_slide_in(ll.soon_card(col, s), slot, vp)
	_tail_spacer(col)
	ll.filter_strip()










func _buy_level(f: Dictionary, cost: int) -> void :
	_tower.ask("kUnlockTitle", "Unlock?", 
		_tower.loc("kUnlockFor", "Unlock for %d Bux?") % cost, 
		func() -> void :
			if _tower.unlock_level(str(f.get("uid", "")), cost):
				_fill())



const SCENE_NAME: = Rect2(80, 230, 490, 40)
const SCENE_NAME_LOCKED: = Rect2(22, 230, 550, 40)





const SCENE_ICON: = "cutscene_icon__TDSAlbumLayer"
const SCENE_ICON_X: = 15.0

const SCENE_MASK_DROP: = 25.0
const SCENE_CENTRE_DROP: = 30.0


const PAGE_TOP_PAD: = 2.0



const SCENE_TOP_BARS: = 5.0




func _fill_scenes() -> void :
	var vp: Vector2 = _tower.ui_vp()
	var s: float = _list().card_scale()


	var top: float = maxf(0.0, _tower.title_bar_art() * _u * SCENE_TOP_BARS - LevelsList.CARD.y * s * 0.5
		- _page.position.y)
	var col: = StockingView.make_scroller(_page, Vector2(0, top), 
		Vector2(vp.x, _page.size.y - top), 0)
	var seen: Array = _tower._save.cutscenes


	var slot: = 0
	for r_any in Cutscenes.album_order():
		var row: Dictionary = r_any
		_slide_in(_scene_card(col, row, seen.has(str(row.get("name", "")))), slot, vp)
		slot += 1
	_tail_spacer(col)


func _scene_card(col: Control, row: Dictionary, watched: bool) -> Control:
	var vp: Vector2 = _tower.ui_vp()
	var s: float = _list().card_scale()
	var scene: = str(row.get("name", ""))
	var card: = Control.new()
	card.custom_minimum_size = Vector2(vp.x, LevelsList.CARD.y * s)
	card.mouse_filter = Control.MOUSE_FILTER_PASS
	card.set_meta("scene_card", scene)
	col.add_child(card)
	var x0: float = (vp.x - LevelsList.CARD.x * s) * 0.5
	var trim: Vector2 = (LevelsList.CARD_SRC - LevelsList.CARD) * 0.5 * s

	var plate: Texture2D = load("res://assets/ui/album/album_level_container.png")
	if plate != null:
		var sp: = Sprite2D.new()
		sp.texture = plate
		sp.centered = false
		sp.scale = Vector2(s, s)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sp.position = Vector2(x0, 0) - trim
		card.add_child(sp)




	var art_k: float = (LevelsList.CARD.x - LevelsList.CARD_ART_PAD) / 128.0
	var pic: Node2D = null
	var floor_uid: = str(row.get("floor", ""))
	if floor_uid != "":
		pic = _tower.make_floor_art(floor_uid, true)
	else:
		var thumb: Texture2D = load("res://assets/ui/album/%s_thumb.png" % scene)
		if thumb != null:
			var ts: = Sprite2D.new()
			ts.texture = thumb
			ts.centered = false
			ts.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			pic = ts
	if pic != null:
		pic.scale = Vector2(art_k * s, art_k * s)
		pic.position = Vector2(x0 + (LevelsList.CARD.x * 0.5 + LevelsList.CARD_ART_AT.x - 128.0 * art_k * 0.5) * s, 
			_list().card_up(LevelsList.CARD_ART_AT.y + 48.0 * art_k) * s)
		card.add_child(pic)




	var band: Texture2D = load("res://assets/ui/album/%s.png"
		%("album_level_header_1" if watched else "locked_header"))
	var band_sp: Sprite2D = null
	if band != null:
		band_sp = Sprite2D.new()
		band_sp.texture = band
		band_sp.centered = false
		band_sp.scale = Vector2(s, s)
		band_sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		band_sp.position = Vector2(x0 + (LevelsList.CARD.x - band.get_size().x) * 0.5 * s, 
			LevelsList.CARD_BAND_DROP * s)
		card.add_child(band_sp)
	if watched and band_sp != null:
		var icon: Texture2D = load("res://assets/ui/album/%s.png" % SCENE_ICON)
		if icon != null:
			var isp: = Sprite2D.new()
			isp.texture = icon
			isp.centered = false
			isp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


			isp.position = Vector2(SCENE_ICON_X, 
				band.get_size().y * 0.5 - icon.get_size().y * 0.5)
			band_sp.add_child(isp)



	var box: Rect2 = SCENE_NAME if watched else SCENE_NAME_LOCKED
	var font: int = int(round(LevelsList.NAME_FONT_ART * s))
	_tower._text(card, 
		_tower.loc("cutscene_name_%s" % scene, scene).to_upper(), 
		Vector2(x0 + box.position.x * s, 
			(_list().card_up(box.position.y + box.size.y * 0.5) - float(font) * LevelsList.BUTTON_INK * 0.5 / s) * s), 
		Color.BLACK if watched else Color.WHITE, 
		box.size.x * s * _tower.TEXT_SCALE / _tower.SCALE, font)

	if watched:
		_scene_play(card, scene, s, x0)
	else:
		_centre_art(card, "album_level_black_mask", s, x0, SCENE_MASK_DROP)
		_centre_art(card, "album_lock_big", s, x0, SCENE_CENTRE_DROP)
	return card




func _centre_art(card: Control, art: String, s: float, x0: float, drop: float) -> Sprite2D:
	var tex: Texture2D = load("res://assets/ui/album/%s.png" % art)
	if tex == null:
		return null
	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(s, s)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.position = Vector2(x0 + (LevelsList.CARD.x - tex.get_size().x) * 0.5 * s, 
		(LevelsList.CARD.y * 0.5 - tex.get_size().y * 0.5 + drop) * s)
	card.add_child(sp)
	return sp




func _scene_play(card: Control, scene: String, s: float, x0: float) -> void :
	var tex: Texture2D = load("res://assets/ui/album/album_play_bttn.png")
	var size: Vector2 = tex.get_size() * s if tex != null else Vector2(120, 120) * s
	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_filter = Control.MOUSE_FILTER_PASS
	btn.position = Vector2(x0 + (LevelsList.CARD.x * s - size.x) * 0.5, 
		LevelsList.CARD.y * s * 0.5 - size.y * 0.5 + SCENE_CENTRE_DROP * s)
	btn.size = size
	btn.pressed.connect( func() -> void :
		var sc: Node = card.get_parent().get_parent()
		if sc is ScrollList and (sc as ScrollList).swallowed_drag():
			return
		_replay(scene))
	card.add_child(btn)
	if tex != null:
		var sp: = Sprite2D.new()
		sp.texture = tex
		sp.centered = false
		sp.scale = Vector2(s, s)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		btn.add_child(sp)


func _replay(scene: String) -> void :
	var lb: LetterboxScene = preload("res://letterbox.gd").new()


	if not lb.play(_tower, scene, true):
		lb.queue_free()




func _tabs() -> void :
	var vp: Vector2 = _tower.ui_vp()
	var bar: Texture2D = load("res://assets/ui/album/album_bottom_bar.png")




	var y: float = vp.y - BAR_H * _u
	if bar != null:
		var sp: = Sprite2D.new()
		sp.texture = bar
		sp.centered = false
		var k: float = vp.x / bar.get_size().x
		sp.scale = Vector2(k, k)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sp.position = Vector2(0, y)
		_root.add_child(sp)




	var names: = [_tower.loc("kBitizens", "Bitizens"), _tower.loc("kFloors", "Levels"), 
		_tower.loc("kScenes", "Scenes")]
	var ts: float = (vp.x - CLOSE_ART.x * _u * TAB_CLOSE_MARGIN) / (TAB.x * 3.0)
	for t in names.size():




		var at: = Vector2(float(t) * TAB.x * ts, vp.y - TAB.y * ts)
		var tex: Texture2D = load("res://assets/ui/album/album_bottom_tab_%s.png"
			%("down" if t == _tab else "up"))
		if tex != null:
			var sp: = Sprite2D.new()
			sp.texture = tex
			sp.centered = false
			sp.scale = Vector2(ts, ts)
			sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			sp.position = at
			_root.add_child(sp)
		var btn: = Button.new()
		btn.flat = true
		btn.focus_mode = Control.FOCUS_NONE
		btn.position = at
		btn.size = TAB * ts


		btn.set_meta("album_tab", t)
		var to: int = t
		btn.pressed.connect( func() -> void :
			if _tab == to:
				return
			_tab = to
			_tower._save.album_tab = to
			_fill()
			_tabs_refresh())
		_root.add_child(btn)






		_tower._text(btn, names[t], 
			Vector2(0, (TAB.y - TAB_LABEL.position.y - TAB_LABEL.size.y * 0.5
					+ TAB_LABEL_SINK) * ts
				- float(TAB_FONT) * LevelsList.BUTTON_INK * 0.5), 
			TAB_DARK if t == _tab else Color.WHITE, 
			TAB.x * ts * _tower.TEXT_SCALE / _tower.SCALE, TAB_FONT)
		btn.set_meta("album_tab", t)










func _tabs_refresh() -> void :
	for c in _root.get_children():
		if c is Button and c.has_meta("album_tab"):
			c.queue_free()





		elif c is Sprite2D and c.position.y\
		> _tower.ui_vp().y - BAR_H * _u - 1.0:
			c.queue_free()
	_tabs()


func close_view() -> void :
	if _leaving:
		return
	_leaving = true
	_tower.show_currency(true)



	closed.emit()



	var takes: float = _slide_out()
	if takes <= 0.0:
		queue_free()
		return
	var t: Tween = create_tween()
	t.tween_interval(takes)
	t.tween_callback(queue_free)





func tab_button(which: int) -> Control:
	for n in _root.get_children():
		if n is Button and int((n as Button).get_meta("album_tab", -1)) == which:
			return n as Control
	return null



func unlock_tabs() -> void :
	for n in _root.get_children():
		if n is Button and (n as Button).has_meta("album_tab"):
			(n as Button).disabled = false
