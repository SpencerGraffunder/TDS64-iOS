extends CanvasLayer
class_name AlbumCharacterView






























signal closed

const PANEL: = Vector2(560, 780)











const BIT_SCALE: = 8.0


const BIT_UP: = 330.0
const NAME_BOX: = Rect2(24, 720, 520, 36)



const NAME_FONT: = 44



const NAME_DROP: = 10.0


const TITLE_INK: = Color8(48, 55, 81)














const TEXT_BOX: = Rect2(50, 55, PANEL.x - 100.0, 415.0)










const TEXT_FONT: = 55










const LINE_LEADING: = 1.05
const ICON_AT: = Vector2(440, 635)
const XOFY_BOX: = Rect2(430, 610, 80, 28)

const XOFY_INK: = Color8(164, 230, 228)


const XOFY_FONT: = 30












const OPEN_SECONDS: = 0.26
const BUY_AT: = 43.0


const BUY_BOTTOM: = 42.0
const BUY_LABEL: = Rect2(12, 18, 262, 60)

const BUY_FONT: = 44









const BUY_INK: = 0.68

var _tower: Node
var _album: Node
var _row: Dictionary
var _u: = 1.0
var _panel: Control
var _vp: = Vector2.ZERO
var _closing: = false



func open(tower: Node, album: Node, row: Dictionary) -> void :
	_tower = tower
	_album = album
	_row = row
	_u = tower.ui_u()




	layer = 28
	tower.add_child(self)



	var vp: Vector2 = tower.ui_vp()
	var bg_root: = Control.new()
	tower.fit_screen_bg(bg_root)
	add_child(bg_root)
	var root: = Control.new()
	root.size = vp
	root.position = tower.ui_origin()
	add_child(root)
	GlowBackground.make(bg_root, tower)

	_vp = vp
	_panel = Control.new()
	_panel.position = ((vp - PANEL * _u) * 0.5).round()
	_panel.size = PANEL * _u
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(_panel)
	var frame: Texture2D = load("res://assets/ui/album/ff_dialog_costume.png")
	if frame != null:
		var sp: = Sprite2D.new()
		sp.texture = frame
		sp.centered = false
		sp.scale = Vector2(_u, _u)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_panel.add_child(sp)
	_fill()



	_split(0.0)
	var t: = create_tween()
	t.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	t.tween_method(_split, 0.0, 1.0, OPEN_SECONDS)





func _split(at: float) -> void :
	if _panel == null or not is_instance_valid(_panel):
		return
	var home: float = (_vp.x - PANEL.x * _u) * 0.5
	_panel.scale.x = maxf(at, 0.0001)
	_panel.position.x = roundf(home + (_vp.x * 0.5 - home) * (1.0 - at))



func _up(y: float) -> float:
	return PANEL.y - y







var _figure: Node2D = null
var _walk_t: = 0.0
var _walking: = false









func _process(delta: float) -> void :
	if _album == null or not is_instance_valid(_album) or not _album._auditing():
		return
	if _figure == null or not is_instance_valid(_figure):
		return
	_walk_t += delta
	var span: float = AlbumView.AUDIT_WALK if _walking else AlbumView.AUDIT_STAND
	if _walk_t < span:
		return
	_walk_t = 0.0
	_walking = not _walking


	if _figure.has_method("set_walking"):
		_figure.set_walking(_walking)
	elif "walking" in _figure:
		_figure.walking = _walking


func _fill() -> void :
	var have: bool = _album.owned(_row)


	var art: Node2D = _tower.make_collectable(_row, int(_row.get("seed", 0)))
	if art == null:
		var g: Node2D = preload("res://generic_bitizen.gd").new()
		if g.generate(str(_row.get("race", "Human")), int(_row.get("seed", 0)), false, 
				str(_row.get("costume", ""))):
			art = g
	if art != null:
		_figure = art
		art.scale = Vector2(BIT_SCALE * _u, BIT_SCALE * _u)









		art.position = Vector2(PANEL.x * 0.5 - 12.0 * BIT_SCALE, 
			BIT_UP - 24.0 * BIT_SCALE) * _u


		if not have:
			art.modulate = Color(0, 0, 0, 1)
		_panel.add_child(art)



	_tower._text(_panel, str(_row.get("name", "")), 
		Vector2(NAME_BOX.position.x, 
			_up(NAME_BOX.position.y + NAME_BOX.size.y) + NAME_DROP) * _u, 
		TITLE_INK, NAME_BOX.size.x * _u * _tower.TEXT_SCALE / _tower.SCALE, NAME_FONT)






	if have:
		var blurb: String = _tower.loc(Uniques.text_key(_row), "")
		if blurb == "":
			blurb = _album._kind_line(_row)





		var budget: float = TEXT_BOX.size.x * _u * _tower.TEXT_SCALE / _tower.SCALE
		var wrapped: Array = ConfirmDialog.wrap_to(blurb, budget, TEXT_FONT, _tower)

		var line_h: float = TEXT_FONT * LINE_LEADING / _u
		var block: float = float(wrapped.size()) * line_h
		var top: float = _up(TEXT_BOX.position.y + TEXT_BOX.size.y)\
		+ (TEXT_BOX.size.y - block) * 0.5
		for i in wrapped.size():
			_tower._text(_panel, str(wrapped[i]), 
				Vector2(TEXT_BOX.position.x, top + float(i) * line_h) * _u, Color.WHITE, 
				budget, TEXT_FONT)







	var scenes: Array = _scenes_of()
	if not scenes.is_empty():
		var icon: Texture2D = load("res://assets/ui/album/cutscene_icon.png")



		var icon_mid: float = ICON_AT.x + 35.0
		if icon != null:
			var isp: = Sprite2D.new()
			isp.texture = icon
			isp.centered = false
			isp.scale = Vector2(_u, _u)
			isp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			isp.position = Vector2(ICON_AT.x, _up(ICON_AT.y + icon.get_size().y)) * _u
			_panel.add_child(isp)
			icon_mid = ICON_AT.x + icon.get_size().x * 0.5
		var seen: = 0
		for sc in scenes:
			if (_tower._save.cutscenes as Array).has(str(sc)):
				seen += 1
		_tower._text(_panel, _tower.loc("kXofY", "%1$i of %2$i")
				.replace("%1$i", str(seen)).replace("%2$i", str(scenes.size())), 
			Vector2(icon_mid - XOFY_BOX.size.x * 0.5, 
				_up(XOFY_BOX.position.y + XOFY_BOX.size.y)) * _u, 
			XOFY_INK, XOFY_BOX.size.x * _u * _tower.TEXT_SCALE / _tower.SCALE, XOFY_FONT)

	if not have:
		var lock: Texture2D = load("res://assets/ui/album/album_lock_big.png")
		if lock != null:
			var lsp: = Sprite2D.new()
			lsp.texture = lock
			lsp.centered = false
			lsp.scale = Vector2(_u, _u)

			lsp.position = Vector2(PANEL.x * 0.5 - lock.get_size().x * 0.5, 
				_up(TEXT_BOX.position.y + TEXT_BOX.size.y)
					+ (TEXT_BOX.size.y - lock.get_size().y) * 0.5) * _u
			lsp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			_panel.add_child(lsp)
	_buy_button(have)





func _scenes_of() -> Array:
	var out: Array = []
	var key: = str(_row.get("key", ""))
	for c_any in Cutscenes.all():
		var c: Dictionary = c_any
		if key != "" and (c.get("chars", []) as Array).has(key):
			out.append(str(c.get("name", "")))
	return out













func _buy_button(have: bool) -> void :
	if have or Uniques.is_limited(_row):
		return
	var tex: Texture2D = load("res://assets/ui/album/album_buy_bttn_large.png")
	if tex == null:
		return
	var levels: int = _tower._floors.size()



















	var costume: = str(_row.get("costume", ""))\
	if int(_row.get("kind", Uniques.Kind.UNIQUE)) == Uniques.Kind.COSTUME else ""













	var cost: int = Costumes.cost_of(costume) if costume != ""\
	else Uniques.unlock_cost(_row, levels)



	var sellable: bool = costume == "" or Costumes.by_key(costume).size() > 0




	var size: Vector2 = tex.get_size()
	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	var mid: float = _up(BUY_BOTTOM + size.y)
	btn.position = Vector2(PANEL.x * 0.5 - size.x * 0.5, mid) * _u
	btn.size = size * _u
	btn.disabled = not (cost >= 1 and sellable)
	btn.pressed.connect( func() -> void : _ask(cost))
	_panel.add_child(btn)
	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(_u, _u)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.modulate = Color.WHITE if not btn.disabled else Color(1, 1, 1, 0.45)
	btn.add_child(sp)





	var label: String = _tower.loc("kUnlockMoreLevels", "BUILD LEVELS TO UNLOCK") if cost < 1\
	else _tower.loc("kUnlockFor", "Unlock for %d Bux?") % cost








	var ink_mid: float = size.y * 0.5

	var label_top: float = ink_mid - BUY_FONT * BUY_INK / _u * 0.5
	_tower._text(btn, label, Vector2(BUY_LABEL.position.x, label_top) * _u, 
		Color.WHITE, BUY_LABEL.size.x * _u * _tower.TEXT_SCALE / _tower.SCALE, BUY_FONT)
	if cost >= 1:
		var bux: Texture2D = load("res://assets/ui/bux.png")
		if bux != null:
			var bx: = Sprite2D.new()
			bx.texture = bux
			bx.centered = false
			bx.scale = Vector2(_u, _u)
			bx.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

			bx.position = Vector2(BUY_LABEL.position.x + BUY_LABEL.size.x, 
				ink_mid - bux.get_size().y * 0.5) * _u
			btn.add_child(bx)



func _ask(cost: int) -> void :
	_tower.ask("kUnlockTitle", "Unlock?", 
		_tower.loc("kUnlockUnique", "Unlock %1$s for %2$d Bux?")
			.replace("%1$s", str(_row["name"]))
			.replace("%2$d", str(cost)), 
		func() -> void :
			if _album._buy(_row, cost):
				_album._announce_unlock(_row)
				_refresh())


func _refresh() -> void :
	for c in _panel.get_children():
		c.queue_free()
	var frame: Texture2D = load("res://assets/ui/album/ff_dialog_costume.png")
	if frame != null:
		var sp: = Sprite2D.new()
		sp.texture = frame
		sp.centered = false
		sp.scale = Vector2(_u, _u)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_panel.add_child(sp)
	_fill()


func close() -> void :
	if _closing:
		return
	_closing = true



	closed.emit()
	var t: = create_tween()
	t.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	t.tween_method(_split, 1.0, 0.0, OPEN_SECONDS)
	t.tween_callback(queue_free)
