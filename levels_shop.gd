extends CanvasLayer
class_name LevelsShop





























var _tower: Node
var _u: = 1.0
var _root: Control
var _page: Control
var _levels: LevelsList
var _bar_art: = 0.0


func open(tower: Node) -> void :
	_tower = tower
	_u = tower.ui_u()
	layer = 21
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

	_bar_art = _tower._title_bar(bg_root, _tower.loc("kStore", "Store"))
	_tower._show_close_button(true)
	_fill()




func _list() -> LevelsList:
	if _levels == null:
		_levels = LevelsList.new(_tower)
		_levels.show_owned = false
		_levels.show_discount = true
		_levels.album_price = true
		_levels.on_buy = func(f: Dictionary, cost: int) -> void : _ask(f, cost)

		_levels.on_category = func(t: int) -> void :
			_tower._save.album_filter = t
			_fill()
	_levels.category = clampi(int(_tower._save.album_filter), 0, 5)
	_levels.page = _page
	_levels.u = _u
	return _levels


func _fill() -> void :
	var vp: Vector2 = _tower.ui_vp()
	for c in _root.get_children():
		if c.has_meta("shop_page"):
			c.queue_free()
	_page = Control.new()
	_page.set_meta("shop_page", true)
	_page.position = Vector2(0, _bar_art * _u)
	_page.size = Vector2(vp.x, vp.y - _bar_art * _u)
	_page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_page)
	_list().populate(_tower.loc("kNoNewFloorsOfThisType", 
		"No new levels of this type for your amount of progress."))




func _ask(f: Dictionary, cost: int) -> void :
	_tower.ask("kUnlockTitle", "Unlock?", 
		_tower.loc("kUnlockFor", "Unlock for %d Bux?") % cost, 
		func() -> void :
			if _tower.unlock_level(str(f.get("uid", "")), cost):
				_fill())


func close() -> void :
	queue_free()
	_tower._child_closed()
