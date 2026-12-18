




































extends SceneTree

const MAX_WAIT: = 4.0
const DT: = 0.05

var _t: Control = null

var _dismissed: = {}


const SAVE: = "user://tds_save.json"
const BACKUP: = "user://tds_save.playbak"










func _stash_save() -> void :
	var d: = DirAccess.open("user://")
	if d == null:
		return
	if d.file_exists("tds_save.playbak"):
		d.remove("tds_save.playbak")
	if d.file_exists("tds_save.json"):
		d.rename("tds_save.json", "tds_save.playbak")


func _restore_save() -> void :
	var d: = DirAccess.open("user://")
	if d == null:
		return
	if d.file_exists("tds_save.json"):
		d.remove("tds_save.json")
	if d.file_exists("tds_save.playbak"):
		d.rename("tds_save.playbak", "tds_save.json")


func _init() -> void :
	_stash_save()
	_t = load("res://tower.tscn").instantiate()
	root.add_child(_t)
	await process_frame
	await process_frame
	_fresh()
	await process_frame

	print("step | how it should advance        | action                       | result")
	print("-----+------------------------------+------------------------------+--------")
	var stuck: = false
	var guard: = 0
	while _t.tutorial.active() and guard < 120:
		guard += 1
		var before: int = _t.tutorial.step()
		var human: int = int(_t.tutorial.row().get("step", before + 1))






		var tidied: String = await _clear_screen()

		await _pump(1.0)
		var route: String = _route()
		var did: String = await _act(route)
		await _pump(MAX_WAIT)
		var after: int = _t.tutorial.step()
		var moved: bool = after != before
		if tidied != "":
			did = tidied + "; " + did
		print("  %2d | %-28s | %-46s | %s" % [human, route, did, "ok" if moved else "STUCK"])
		if not moved:
			stuck = true
			break
	if stuck:
		print("\nstopped. The step above did not advance after its action.")
		_report_state()
	elif _t.tutorial.active():
		print("\nstopped: 120 iterations without finishing — a step is advancing in a loop.")
	else:
		print("\nreached the end: tutorial_step = %d" % _t.tutorial.step())
	_restore_save()
	quit(1 if stuck or _t.tutorial.active() else 0)



func _fresh() -> void :
	_t._save.built = ["floor001"]
	_t._save.building = []
	_t._save.tutorial_step = 0
	_t.coins = 999999
	_t.bux = 999
	_t.relayout_on_change = true
	_t._rebuild_column()


func _pump(seconds: float) -> void :
	var n: = int(seconds / DT)
	for i in n:
		_t._process(DT)
		if _t._lift != null and is_instance_valid(_t._lift):
			_t._lift._process(DT)
		await process_frame







func _route() -> String:
	var tut = _t.tutorial
	var f: Dictionary = tut.row().get("fields", {})
	for kind in tut.EVENT_FIELD:
		if f.has(str(tut.EVENT_FIELD[kind])):
			return "event " + str(kind)
	for h_any in tut.handlers():
		if tut.PREDICATES.has(str(h_any)):
			return "predicate " + str(h_any)
	if f.has("onDialogNextPressed"):
		return "continue"
	return "none"


func _act(route: String) -> String:
	if route.begins_with("predicate"):




		var closed: = await _clear_screen()



		var made: = await _satisfy(route.substr(10))
		if made != "":
			return made if closed == "" else closed + "; " + made
		return "waited" if closed == "" else closed
	if route == "continue" or route == "none":
		return await _press_continue()
	var kind: = route.substr(6)
	match kind:
		"TOWER_TAPPED":
			_t._start_build()
			return "tapped ADD LEVEL"
		"LEVEL_TYPE_CHOSEN":
			var want: int = _t.tutorial.flag("getFloorBuildTypeFilter", -1)
			if want < 0:
				want = 0
			if _t._zone != null and is_instance_valid(_t._zone):
				_t._zone.queue_free()
				_t._zone = null
			_t._build_type(want)
			return "built type %d" % want
		"HUD_BUTTON":
			return _press_close()
		"BUILD_HURRIED":

			if (_t._save.building as Array).is_empty():
				return "nothing under construction to hurry"
			_t.bux = 999
			return "hurried the site" if _t.hurry_site(0) else "hurry_site refused"
		"LIFT_CONTROLS":


			var got: = await _rider_aboard(_row_of_kind(false))
			if got != "":
				return got
			_t._lift.open_controls(true)
			return "took the lift controls"
		"RIDER_DELIVERED", "MOVED_IN":





			var want_row: int = _row_of_kind(kind == "MOVED_IN")
			if want_row < 0:
				return "no %s floor to deliver to" % ("residential" if kind == "MOVED_IN" else "commercial")
			var got2: = await _rider_aboard(want_row)
			if got2 != "":
				return got2
			return await _deliver()
		"BIT_PAGE_USED":
			var who = _a_resident()
			if who == null:
				return "no bitizen in the tower to open"
			_t._open_newjob(who)
			return "opened the job picker"
		"JOB_CHANGED":
			var who2 = _a_resident()
			if who2 == null:
				return "no bitizen to employ"
			_t._open_newjob(who2)
			await _pump(0.3)
			var v = _t._newjob
			if v == null or not is_instance_valid(v):
				return "the job picker did not open"
			v._take_job(_first_hiring_row())
			return "took a job"
		"MISSIONS_OPENED":
			_t._open_missions()
			return "opened the missions screen"
		"TAGGED_TAP":
			var lvl: int = _t.tutorial.flag("onEventArg", -1)
			if lvl < 0:
				return "the step names no level to tap"
			return "tapped level %d" % lvl if _t._tut_floor_tap(lvl) else "level %d refused the tap" % lvl
		"ORDER_PLACED", "ORDER_HURRIED":
			return await _stock(kind)
		_:
			return "NO ACTION"


func _press_continue() -> String:
	var v = _t._tutorial_view
	if v == null or not is_instance_valid(v):
		return "no dialog to continue"
	if v._button_hit == null or not is_instance_valid(v._button_hit):
		return "dialog has no CONTINUE"
	v._button_hit.pressed.emit()
	return "pressed CONTINUE"


func _press_close() -> String:
	var b = _t._close_btn
	if b == null or not is_instance_valid(b) or not b.visible:
		return "the red X is not on screen"
	b.pressed.emit()
	return "pressed the red X"




func _rider_aboard(want_row: int) -> String:
	if _t._lift.has_rider():
		if int(_t._lift._carrying.get("to", -1)) == want_row:
			return ""


		await _deliver()
	if want_row < 0:
		return "no floor to send a rider to"
	if not _t.spawn_tutorial_rider(_t.level_of_row(want_row)):
		return "no rider could be spawned"
	for i in 400:
		_t._process(DT)
		_t._lift._process(DT)
		await process_frame
		if _t._lift.has_rider():
			return ""
	return "the lift never collected the rider"


func _deliver() -> String:
	var to: int = int(_t._lift._carrying.get("to", -1))
	if to < 0:
		return "the rider aboard has no destination"
	_t._lift.open_controls(true)
	_t._lift._target = float(to)
	for i in 600:
		_t._process(DT)
		_t._lift._process(DT)
		await process_frame
		if not _t._lift.has_rider():



			_t._lift.open_controls(false)
			return "delivered to row %d" % to
	_t._lift.open_controls(false)
	return "the rider was never delivered"




func _a_resident():
	var free: Array = _t.bitizens.unemployed()
	if not free.is_empty():
		return free[0]
	for row in _t._floors.size():
		var here: Array = _t.bitizens.for_home_floor(row)
		if not here.is_empty():
			return here[0]
	return null



func _first_hiring_row() -> int:
	for row in _t._floors.size():
		var lg = _t._floors[row]["logic"]
		if not lg.is_residential() and not lg.is_imperial():
			return row
	return 0


func _stock(kind: String) -> String:
	var row: = _first_hiring_row()
	_t._open_stocking(_t._floors[row]["logic"], row)
	await _pump(0.3)
	var v = _t._stock
	if v == null or not is_instance_valid(v):
		return "the restock screen did not open"
	if kind == "ORDER_PLACED":
		v._place_order(0)
		return "ordered stock"
	var lg = _t._floors[row]["logic"]
	if int(lg.slots[0]["state"]) != lg.State.DELIVERING:
		v._place_order(0)
		await _pump(0.3)
	_t.bux = 999
	v._do_hurry(0, 1)
	return "hurried the order"




func _row_of_kind(residential: bool) -> int:
	for row in _t._floors.size():
		var lg = _t._floors[row]["logic"]
		if lg.is_imperial():
			continue
		if lg.is_residential() == residential:
			return row
	return -1






func _clear_screen() -> String:



	var done: Array = []
	var seen: Array = []
	for pass_i in 40:
		if not _t.has_modal_open():
			break
		var dlg = null
		for c in _t.get_children():
			if c is ConfirmDialog:
				dlg = c
		if dlg != null and is_instance_valid(dlg):







			var id: int = dlg.get_instance_id()
			if _dismissed.has(id):


				await process_frame
				continue
			_dismissed[id] = true
			if seen.size() < 6:
				seen.append(_dialog_title(dlg))
			done.append("dialog")
			dlg._dismiss(true)
			for w in 8:
				await process_frame
				if not is_instance_valid(dlg):
					break
			continue
		if _t._tutorial_view != null and is_instance_valid(_t._tutorial_view):

			break
		var x = _t._close_btn
		if x != null and is_instance_valid(x) and x.visible:
			done.append("screen")
			x.pressed.emit()
			await process_frame
			await process_frame
			continue
		done.append("STUCK: %s with no way to close it" % _whats_open())
		break
	if done.is_empty():
		return ""
	var dialogs: = 0
	var other: Array = []
	for d_any in done:
		if str(d_any) == "dialog":
			dialogs += 1
		else:
			other.append(str(d_any))
	var parts: Array = []
	if dialogs > 0:
		parts.append("%d dialog%s" % [dialogs, "" if dialogs == 1 else "s"])
	parts.append_array(other)
	var out: = "dismissed " + ", ".join(parts)
	if not seen.is_empty():
		out += " [" + ", ".join(seen) + "]"
	return out



func _dialog_title(d: Node) -> String:
	var stack: Array = [d]
	while not stack.is_empty():
		var n: Node = stack.pop_front()
		if n is Label and str((n as Label).text).strip_edges() != "":
			return str((n as Label).text).strip_edges().substr(0, 22)
		for c in n.get_children():
			stack.append(c)
	return "(untitled)"



func _whats_open() -> String:
	for pair in [["album", _t._album], ["menu", _t._menu_view], ["store", _t._store], 
			["bank", _t._bank], ["missions", _t._missions], ["assignments", _t._assign_view], 
			["cargo bay", _t._cargo_bay], ["droids", _t._droids], ["chooser", _t._zone], 
			["holonet", _t._holonet_view], ["help", _t._help], 
			["tutorial dialog", _t._tutorial_view]]:
		if pair[1] != null and is_instance_valid(pair[1]):
			return str(pair[0])
	if _t._row_bound_open():
		return "a screen bound to a row"
	return "an unnamed modal"




func _report_state() -> void :
	var homed: = 0
	for row in _t._floors.size():
		homed += (_t.bitizens.for_home_floor(row) as Array).size()
	print("  tower: %d floors, %d bitizens housed, %d building"
		%[_t._floors.size(), homed, (_t._save.building as Array).size()])
	print("  lift : rider=%s waiting=%d controls=%s"
		%[_t._lift.has_rider(), (_t._lift._waiting as Array).size(), _t._lift._controls_open])
	var x = _t._close_btn
	print("  dialogs pending: %d, on screen: %s, red X visible: %s"
		%[(_t._dialog_pending as Array).size(), _whats_open(), 
			(x != null and is_instance_valid(x) and x.visible)])
	print("  focus page: %s   newjob: %s   stock: %s"
		%[_t._focus != null and is_instance_valid(_t._focus), 
			_t._newjob != null and is_instance_valid(_t._newjob), 
			_t._stock != null and is_instance_valid(_t._stock)])
	for row in _t._floors.size():
		var lg = _t._floors[row]["logic"]
		print("    row %d  %-16s residential=%s occupants=%d"
			%[row, lg.floor_uid, lg.is_residential(), 
				(_t.bitizens.for_home_floor(row) as Array).size()])



func _satisfy(name: String) -> String:
	match name:
		"checkFourFloorsAreBuilt", "playerHasSixFloors":
			var want: int = 4 if name.begins_with("checkFour") else 6
			var made: = 0
			while _t._floors.size() < want and made < 8:
				_t.coins = 999999
				var before: int = _t._floors.size()
				_t._build_type(_a_buildable_type())

				for site in _t._save.building:
					(site as Dictionary)["ends_at"] = Time.get_unix_time_from_system() - 1.0
				_t._finish_build()
				await _pump(0.4)
				if _t._floors.size() == before:
					return "could not build past %d floors" % before
				made += 1
			return "built up to %d floors" % _t._floors.size()
		"checkElevatorIsEmpty":
			if not _t._lift.has_rider():
				return "the lift was already empty"
			return await _deliver()
		"checkIfAlbumViewIsVisible":
			_t._open_album(0)
			return "opened the Album"
		"checkAlbumLevelsTabOpen":
			_t._open_album(AlbumView.Tab.LEVELS)
			return "opened the Album's Levels tab"
		"checkAlbumBitsTabOpen":
			_t._open_album(AlbumView.Tab.BITIZENS)
			return "opened the Album's Bitizens tab"
	return ""



func _a_buildable_type() -> int:
	var types: Array = _t._rules.available_types(_t._owned_uids(), _t.level_count())
	return int(types[0]) if not types.is_empty() else 0
