







































extends SceneTree

const SAVE: = "user://tds_save.json"
const SAVE_ASIDE: = "user://tds_save.offscreen_probe.bak"

const SCALE_FAST: = 60.0


const SAMPLE_GAME_SECS: = 2400.0

const MAX_WALL: = 160.0

var _t: Control
var _lg
var _row: = -1
var _sales: = 0
var _spawns: = 0
var _y_lo: = INF
var _y_hi: = - INF
var _visitors_seen: = 0


func _init() -> void :
	await process_frame
	root.size = Vector2i(1080, 1920)
	await process_frame


	var had_save: bool = FileAccess.file_exists(SAVE)
	if had_save:
		DirAccess.copy_absolute(SAVE, SAVE_ASIDE)
		print("save: copied aside, sha %s" % _sha(SAVE))
	_t = load("res://tower.tscn").instantiate()
	_t.calendar_events = false
	_t.refit_on_resize = false
	root.add_child(_t)
	await process_frame
	await process_frame
	_t.finder_enabled = false
	_t.tips_off = true
	_t.relayout_on_change = false


	for c_any in _t.get_children():
		if c_any is Timer:
			(c_any as Timer).stop()
	_t._dirty = false
	for a_i in Achievements.IDS.size():
		if Achievements.progress(a_i + 1) < Achievements.EARNED:
			Achievements.report(null, a_i + 1, 100.0)







	var tall: Array = []
	var rows: Array = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/Floors.json")) as Array
	for r_any in rows:
		var d: Dictionary = r_any as Dictionary

		if int(d.get("type", -1)) in [0, 1, 2, 3] and (d.get("product", []) as Array).size() >= 2:
			tall.append(str(d["uid"]))
		if tall.size() >= 70:
			break
	_t._save.built = tall
	_t._save.building = []
	_t._rebuild_column()
	await process_frame
	await process_frame



	var vp0: float = root.get_viewport().get_visible_rect().size.y
	var best: = -1.0
	var off: = 0.0
	for r in _t._floors.size():
		var lg = _t._floors[r]["logic"]
		if lg.is_residential() or lg.is_imperial() or (lg.products as Array).size() < 2:
			continue
		var hy: float = (_t._floors[r]["holder"] as Node2D).position.y
		for s_try in [_t._scroll_min(), _t._scroll_max()]:
			var top: float = hy + float(s_try)
			var margin: float = maxf( - (top + _t.FLOOR_H * _t.SCALE), top - vp0)
			if margin > best:
				best = margin
				off = float(s_try)
				_row = r
				_lg = lg
	if _row < 0:
		print("no shop floor in the fixture; nothing to measure")
		quit()
		return
	print("built a %d-level fixture; best off-screen margin %.0f px at scroll %.0f"
		%[_t._floors.size(), best, off])

	_lg.popularity = 1.0
	_lg.coins_earned.connect( func(_a: int) -> void : _sales += 1)
	_lg.customer_arrived.connect( func() -> void : _spawns += 1)

	var vp: float = root.get_viewport().get_visible_rect().size.y
	print("viewport %d px tall; measuring row %d (%s), %d slots"
		%[int(vp), _row, str(_t._floors[_row]["data"].get("uid", "?")), 
			(_lg.slots as Array).size()])
	print("levels: %d   scroll range [%.0f, %.0f]"
		%[_t._floors.size(), _t._scroll_min(), _t._scroll_max()])
	print("")



	var on_screen: float = _aim_at_row()
	var off_screen: float = off

	print("=== PART 1 — sales, ordinary popularity (%.0f game s per sample) ==="
		%SAMPLE_GAME_SECS)
	await _sample("floor ON screen ", on_screen, false, 0, false)
	await _sample("floor OFF screen", off_screen, false, 0, false)
	await _sample("OFF + dragging  ", off_screen, true, 0, false)



	await _sample("ON + dragging   ", on_screen, true, 0, false)

	print("")
	print("=== PART 2 — a full-stock frenzy, run until the boost is spent ===")
	await _drain("floor ON screen ", on_screen, false, FloorLogic.FRENZY_CUSTOMERS, false)
	await _drain("floor OFF screen", off_screen, false, FloorLogic.FRENZY_CUSTOMERS, false)
	await _drain("OFF + dragging  ", off_screen, true, FloorLogic.FRENZY_CUSTOMERS, false)

	print("")
	print("=== PART 3 — a Celebrity's window, run until the boost is spent ===")
	await _drain("floor ON screen ", on_screen, false, Vip.CELEB_RUSH_BOOST, true)
	await _drain("floor OFF screen", off_screen, false, Vip.CELEB_RUSH_BOOST, true)
	await _drain("OFF + dragging  ", off_screen, true, Vip.CELEB_RUSH_BOOST, true)

	print("")
	print("=== PART 4 — the WALKER, at the shipped clock (TIME_SCALE 1.0) ===")
	print("the sale is not the walker: `_on_customer` returns before building one while the")
	print("view is moving, which is `TTowerLayer::isScrolling()`. Sales above, walkers here.")














	_lg.celeb_at = 0.0
	_lg.popularity = 0.0
	await _walkers("nothing called (control)", on_screen, false, 0)
	await _walkers("floor ON screen         ", on_screen, false, 10)
	await _walkers("floor OFF screen        ", off_screen, false, 10)
	await _walkers("OFF + dragging          ", off_screen, true, 10)
	await _walkers("ON + dragging           ", on_screen, true, 10)

	print("")
	print("=== PART 5 — a frenzy on a floor with REAL stock, nothing refilled ===")
	print("Parts 1-3 held every shelf at 99,999 units so the clock was the only variable. A real")
	print("floor runs dry, and `_serve_customers` returns early on `not is_open()` — so the boost")
	print("STOPS draining rather than being wasted, and the floor looks idle until it is")
	print("restocked. This measures how far a 50-customer frenzy gets on each shop in the")
	print("fixture at its own fully-stocked capacity.")
	await _dry_run()

	print("")
	if had_save:
		DirAccess.copy_absolute(SAVE_ASIDE, SAVE)
		DirAccess.remove_absolute(SAVE_ASIDE)
		print("save: restored, sha %s" % _sha(SAVE))
	quit()


func _sha(path: String) -> String:
	var c: = FileAccess.get_file_as_bytes(path)
	var ctx: = HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(c)
	return ctx.finish().hex_encode().substr(0, 16)





func _aim_at_row() -> float:
	var vp: float = root.get_viewport().get_visible_rect().size.y
	var h = _t._floors[_row]["holder"]
	return clampf(vp * 0.5 - h.position.y, _t._scroll_min(), _t._scroll_max())


func _reset(scroll: float, dragging: bool) -> void :
	_sales = 0
	_spawns = 0
	_visitors_seen = 0
	_y_lo = INF
	_y_hi = - INF
	_t._dragging = dragging
	_t._fling = 0.0
	_t._set_scroll(scroll)



func _hold(scroll: float, dragging: bool) -> void :
	_t._dirty = false
	_t._dragging = dragging
	_t._fling = 0.0
	_t._set_scroll(scroll)
	for i in (_lg.slots as Array).size():
		_lg.slots[i]["state"] = _lg.State.SELLING
		_lg.slots[i]["units"] = 99999
	var h = _t._floors[_row]["holder"]
	if h != null and is_instance_valid(h):
		var y: float = h.global_position.y
		_y_lo = minf(_y_lo, y)
		_y_hi = maxf(_y_hi, y)
		var n: = 0
		for c in h.get_children():
			if c is Visitor:
				n += 1
		_visitors_seen = maxi(_visitors_seen, n)


func _where() -> String:
	var vp: float = root.get_viewport().get_visible_rect().size.y
	var inside: bool = _y_hi > 0.0 and _y_lo < vp
	return "floor y %.0f..%.0f vs viewport 0..%.0f -> %s"\
	%[_y_lo, _y_hi, vp, "ON SCREEN" if inside else "off screen"]



func _sample(label: String, scroll: float, dragging: bool, _b: int, _rush: bool) -> void :
	FloorLogic.TIME_SCALE = SCALE_FAST
	_lg.cust_boost = 0
	_reset(scroll, dragging)






	var start: int = Time.get_ticks_usec()
	var game: = 0.0
	var frames: = 0
	while game < SAMPLE_GAME_SECS and float(Time.get_ticks_usec() - start) / 1000000.0 < MAX_WALL:
		_hold(scroll, dragging)
		await process_frame
		game += _t.get_process_delta_time() * SCALE_FAST
		frames += 1
	var wall: float = float(Time.get_ticks_usec() - start) / 1000000.0
	print("  %s  %4d sales / %4d spawns over %.0f game s  =  %.2f sales/min"
		%[label, _sales, _spawns, game, float(_sales) / maxf(game, 1.0) * 60.0]
		+ "   (%d frames, %.1f s wall, delta sum %.1f s)   [%s]"
			%[frames, wall, game / SCALE_FAST, _where()])



func _drain(label: String, scroll: float, dragging: bool, boost: int, rush: bool) -> void :
	FloorLogic.TIME_SCALE = SCALE_FAST
	_reset(scroll, dragging)
	if rush:
		_lg.start_celeb_rush()
	_lg.cust_boost = boost
	var start: int = Time.get_ticks_usec()
	while _lg.cust_boost > 0 and float(Time.get_ticks_usec() - start) / 1000000.0 < MAX_WALL:
		_hold(scroll, dragging)
		await process_frame
	var game: float = float(Time.get_ticks_usec() - start) / 1000000.0 * SCALE_FAST
	print("  %s  boost %d -> %d, %4d spawns, %4d sales in %.0f game s   [%s]"
		%[label, boost, _lg.cust_boost, _spawns, _sales, game, _where()])
	if rush:
		print("      in_rush()=%s  sales/spawn %.2f (a rush customer takes one unit of EVERY"
			%[str(_lg.in_rush()), float(_sales) / maxf(float(_spawns), 1.0)]
			+ " stocked slot)")




func _walkers(label: String, scroll: float, dragging: bool, calls: int) -> void :
	FloorLogic.TIME_SCALE = 1.0
	_reset(scroll, dragging)
	_lg.cust_boost = 0
	var h = _t._floors[_row]["holder"]
	var before: = {}
	for c in h.get_children():
		if c is Visitor:
			before[c.get_instance_id()] = true
	var made: = {}
	for i in calls:
		_hold(scroll, dragging)
		_t._on_customer(_row)


		for _f in 8:
			_hold(scroll, dragging)
			await process_frame
		for c in h.get_children():
			if c is Visitor and not before.has(c.get_instance_id()):
				made[c.get_instance_id()] = true

	for _f2 in 90:
		_hold(scroll, dragging)
		await process_frame
	for c2 in h.get_children():
		if c2 is Visitor and not before.has(c2.get_instance_id()):
			made[c2.get_instance_id()] = true
	print("  %s  %2d calls -> %2d sales, %2d walkers   [%s]"
		%[label, calls, _sales, made.size(), _where()])









func _dry_run() -> void :
	FloorLogic.TIME_SCALE = SCALE_FAST
	var off: float = _t._scroll_min()
	var shown: = 0
	for r in _t._floors.size():
		var lg = _t._floors[r]["logic"]
		if lg.is_residential() or lg.is_imperial() or (lg.products as Array).size() < 2:
			continue
		shown += 1
		if shown > 6:
			break
		var stock: = 0
		for i in (lg.slots as Array).size():
			lg.slots[i]["state"] = lg.State.SELLING
			lg.slots[i]["units"] = lg.capacity(i)
			lg.slots[i]["frac"] = 1.0
			stock += lg.capacity(i)
		lg.popularity = 1.0
		lg.celeb_at = 0.0
		var sold: = [0]
		var cb: = func(_a: int) -> void : sold[0] += 1
		lg.coins_earned.connect(cb)
		lg.cust_boost = FloorLogic.FRENZY_CUSTOMERS
		var start: int = Time.get_ticks_usec()

		while lg.cust_boost > 0\
		and float(Time.get_ticks_usec() - start) / 1000000.0 * SCALE_FAST < 400.0:
			_t._dirty = false
			_t._set_scroll(off)
			await process_frame
		lg.coins_earned.disconnect(cb)
		var left: = 0
		for i2 in (lg.slots as Array).size():
			left += int(lg.slots[i2]["units"])
		print("  %-22s cap %4d units -> %2d of 50 served, %3d units left, boost %2d stranded,"
			%[str(_t._floors[r]["data"].get("name", "?")), stock, sold[0], left, lg.cust_boost]
			+ " open=%s" % str(lg.is_open()))
