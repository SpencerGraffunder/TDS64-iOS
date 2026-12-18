extends CanvasLayer
class_name ArchitectView














































const SCRIM: = Color8(0, 0, 0, 230)

var _tower: Node
var _u: = 1.0
var _root: Control
var _page: Control
var _levels: LevelsList


var _bar_art: = 0.0


func open(tower: Node) -> void :
	_tower = tower
	_u = tower.ui_u()
	layer = 22
	tower.add_child(self)




	var vp: Vector2 = tower.ui_vp()
	var bg_root: = Control.new()
	tower.fit_screen_bg(bg_root)
	add_child(bg_root)
	_root = Control.new()
	_root.size = vp
	_root.position = tower.ui_origin()
	add_child(_root)
	var dim: = ColorRect.new()
	dim.color = SCRIM
	dim.size = vp
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(dim)

	_bar_art = _tower._title_bar(bg_root, _tower.loc("kPICK A FLOOR", "PICK A LEVEL"))
	_tower._show_close_button(true)
	_fill()



func _list() -> LevelsList:
	if _levels == null:
		_levels = LevelsList.new(_tower)
		_levels.show_owned = false
		_levels.show_discount = false
		_levels.album_price = false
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
		if c.has_meta("arch_page"):
			c.queue_free()



	_page = Control.new()
	_page.set_meta("arch_page", true)
	_page.position = Vector2(0, _bar_art * _u)
	_page.size = Vector2(vp.x, vp.y - _bar_art * _u)
	_page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_page)



	_list().populate(_tower.loc("kNoNewFloorsOfThisType", 
		"No new levels of this type for your amount of progress."))





func _ask(f: Dictionary, bux_cost: int) -> void :
	var uid: = str(f.get("uid", ""))
	var name_of: String = _tower._rules.name_of(uid)
	var coin_cost: int = _tower._rules.cost(_tower._build_number())



	var body: String = _tower.loc("kBuildAnSFloorForBux?", 
		"Unlock the %1$s level for %2$s Imperial Bux?")\
		.replace("%1$s", name_of).replace("%2$s", str(bux_cost))\
		+ " " + _tower.loc("kBuildNewFloorCoins?", 
		"Build a new level at a cost of %s Credits?")\
		.replace("%s", _tower._commas(coin_cost))
	_tower.ask("kNewLevel", "New Level", body, func() -> void :
		if _tower._build_specific(uid):
			close())





func close() -> void :
	queue_free()
	_tower._child_closed()
