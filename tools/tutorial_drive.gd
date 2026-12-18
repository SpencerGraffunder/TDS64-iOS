extends SceneTree

























const MAX_TICKS: = 40


func _init() -> void :
	_run.call_deferred()


func _run() -> void :
	var save_path: = ProjectSettings.globalize_path(SaveGame.path)
	if FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(save_path)
	var t: Control = load("res://tower.tscn").instantiate()
	root.add_child(t)
	for _i in 4:
		await process_frame
	t.finder_enabled = false
	t._spawn_t = -1000000000.0
	var tut = t.tutorial
	if tut == null:
		print("no tutorial on a fresh save");quit(1);return

	print("step | route                          | result")
	var stuck: = 0
	var guard: = 0
	while tut.active() and guard < 120:
		guard += 1
		var n: int = tut.step() + 1
		var before: int = tut.step()










		for _i in 15:
			tut.tick(0.05)
			await process_frame
		if tut.step() != before:
			print("%4d | %-30s | advanced" % [n, "on its own"])
			continue
		var route: = await _advance(t, tut)
		for _i in MAX_TICKS:
			if tut.step() != before:
				break
			tut.tick(0.05)
			await process_frame
		var moved: bool = tut.step() != before
		print("%4d | %-30s | %s" % [n, route, "advanced" if moved else "*** STUCK ***"])
		if not moved:
			stuck += 1
			break
	print("")
	if stuck > 0:
		print("STUCK at step %d — a player cannot get past it" % (tut.step() + 1))
	elif tut.active():
		print("gave up after %d moves, still at step %d" % [guard, tut.step() + 1])
	else:
		print("walked the whole tutorial to step %d" % (tut.step() + 1))
	quit(0)



func _advance(t: Control, tut) -> String:
	var f: Dictionary = tut.row().get("fields", {})
	var hs: Array = tut.handlers()


	for h_any in hs:
		var h: = str(h_any)
		if not Tutorial.PREDICATES.has(h):
			continue
		match h:
			"checkTowerIsInView":
				t._close_modal()
			"checkElevatorIsEmpty":
				if t._lift != null and t._lift.has_rider():
					t._lift._carrying = {}
			"checkFourFloorsAreBuilt", "playerHasSixFloors":
				var want: int = 4 if h == "checkFourFloorsAreBuilt" else 6
				while (t._floors as Array).size() < want:
					if not _add_floor(t):
						return "%s (cannot build)" % h
			"checkIfAlbumViewIsVisible", "checkAlbumLevelsTabOpen", "checkAlbumBitsTabOpen":
				if t._album == null or not is_instance_valid(t._album):
					t._open_album()
					await process_frame
				if h != "checkIfAlbumViewIsVisible" and t._album != null\
				and is_instance_valid(t._album) and "_tab" in t._album:
					t._album._tab = 1 if h == "checkAlbumLevelsTabOpen" else 0
		return "predicate %s" % h


	for kind_any in Tutorial.EVENT_FIELD:
		var field: String = str(Tutorial.EVENT_FIELD[kind_any])
		if not f.has(field):
			continue
		var arg: int = int(tut.flag("onEventArg", -1)) if field in ["onTaggedTap", "onLevelFinished"] else -1
		tut.on_event(str(kind_any), arg)
		return "event %s%s" % [field, "" if arg < 0 else " arg=%d" % arg]


	if f.has("onDialogNextPressed"):
		tut.next_step()
		return "CONTINUE"










	var d = tut._dialog if "_dialog" in tut else null
	if d != null and is_instance_valid(d) and d.has_signal("continued"):
		d.continued.emit()
		return "CONTINUE (run-time route)"
	var why: = "no route declared"
	if true:
		var emp: int = tut._employed() if tut.has_method("_employed") else -1
		var dlg = tut._dialog if "_dialog" in tut else null
		var views: = []
		for nm in ["_album", "_zone", "_stock", "_bank", "_menu_view", "_missions", "_confirm"]:
			if nm in t and t.get(nm) != null and is_instance_valid(t.get(nm)):
				views.append(nm)
		var tv = t._tutorial_view
		why += "  [employed=%d dialog=%s tutorial_view=%s views=%s]" % [emp, 
			"none" if dlg == null else "up", 
			"none" if tv == null else ("VALID - blocks" if is_instance_valid(tv) else "freed"), 
			str(views)]
	return why


func _add_floor(t: Control) -> bool:
	var avail: Array = t._rules.available_types(t._owned_uids(), t.level_count(), 
		t._imperial_unlocked())
	if avail.is_empty():
		return false
	t.coins = 99999999
	var before: int = (t._floors as Array).size()
	t._build_type(int(avail[0]))
	for s_any in (t._save.building as Array):
		(s_any as Dictionary)["ends_at"] = 0.0
	t._tick_construction()
	return (t._floors as Array).size() > before
