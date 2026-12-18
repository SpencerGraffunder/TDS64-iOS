extends RefCounted
class_name Tutorial










































const STEPS: = 49

const DONE: = 1000

const NO_FLOOR: = -1000000


const SHOW_DELAY: = 0.5

var _tower: Node
var _rows: Array = []
var _since_shown: = 0.0
var _waiting: = false


func _init(tower: Node) -> void :
	_tower = tower
	_rows = tower.tutorial_steps()

	var was: int = step()
	var back: = checkpoint_at_or_before(_rows, was)
	if back != was:
		_tower._save.tutorial_step = back
		_tower._dirty = true
		print("tutorial: step %d is not a savepoint, resuming at %d" % [was + 1, back + 1])






















func can_save() -> bool:
	if not active():
		return true
	return flag("canSave", 1) != 0






















static func checkpoint_at_or_before(rows: Array, n: int) -> int:
	if n < 0 or n >= rows.size():
		return n
	var i: = n
	while i >= 0:
		var f: Dictionary = (rows[i] as Dictionary).get("fields", {})
		if int(f.get("canSave", 1)) != 0:
			return i
		i -= 1
	return 0



func active() -> bool:
	var n: int = step()
	return n >= 0 and n + 1 < STEPS


func step() -> int:
	return int(_tower._save.tutorial_step)


func row() -> Dictionary:
	var n: int = step()
	return _rows[n] if n >= 0 and n < _rows.size() else {}















func allows(field: String, outside: = 1) -> bool:
	if not active():
		return outside != 0
	return flag(field, outside) != 0




func flag(name: String, dflt: int) -> int:
	var r: = row()
	if r.is_empty():
		return dflt
	return int((r.get("fields", {}) as Dictionary).get(name, dflt))



























func floor_taps_allowed(level: int) -> bool:
	if not active():
		return true
	if flag("allowFloorTaps0", 0) == 0:
		return true
	return flag("allowFloorTaps1", NO_FLOOR) == level








static func pairing_for(fields: Dictionary) -> Array:
	var bits: int = (int(fields.get("speakerSlot1", 0)) & 1) << 1\
	| (int(fields.get("speakerSlot2", 0)) & 1)
	return TutorialView.PAIRING.get(bits, ["", ""])


func handlers() -> Array:
	return row().get("handlers", [])






















const PREDICATES: = {
	"onTrue": true, "checkTowerIsInView": true, "checkElevatorIsEmpty": true, 
	"checkFourFloorsAreBuilt": true, "playerHasSixFloors": true, 
	"checkIfAlbumViewIsVisible": true, "checkAlbumLevelsTabOpen": true, 
	"checkAlbumBitsTabOpen": true, "imperialFloorsTutorialEnded": true, 
}

const CONTINUE_HANDLER: = "ShowNextStepCallback"









func is_done() -> bool:
	for h_any in handlers():
		var h: = str(h_any)
		if not PREDICATES.has(h):
			continue
		match h:
			"onTrue":
				return true
			"checkTowerIsInView":


				return not _tower.has_modal_open()
			"checkElevatorIsEmpty":









				return _tower._lift == null or not _tower._lift.has_rider()
			"checkFourFloorsAreBuilt":
				return _tower._floors.size() > 3
			"playerHasSixFloors":
				return _tower._floors.size() > 5
			"checkIfAlbumViewIsVisible":
				return _tower._album != null and is_instance_valid(_tower._album)
			"checkAlbumLevelsTabOpen":
				return _album_tab() == 1
			"checkAlbumBitsTabOpen":
				return _album_tab() == 0
			"imperialFloorsTutorialEnded":
				return true
			_:
				push_warning("tutorial: no predicate for %s" % h)
				return false
	return false


func _album_tab() -> int:
	var a = _tower._album
	if a == null or not is_instance_valid(a):
		return -1
	return int(a._tab) if "_tab" in a else -1







var _dialog: Node = null



func tick(delta: float) -> void :
	if not active():
		return



	if _tower._welcome != null and is_instance_valid(_tower._welcome):
		return
	if is_done():
		next_step()
		if not active():
			return
	if not _waiting:
		_since_shown += delta

		if flag("showWithoutDelay", 0) != 0 or _since_shown >= SHOW_DELAY:
			show_step()



func show_step() -> void :
	var r: = row()
	if r.is_empty():
		return
	_waiting = true


	if EARLY_GRANTS.has(step()):
		_grant_hurry_cost(int(EARLY_GRANTS[step()]))
	for h_any in handlers():
		_run(str(h_any))














	if flag("canSave", 1) != 0:
		_tower._write_save(true)
	if r.get("text") == null:
		return
	var pair: Array = pairing_for(r.get("fields", {}))
	var left: String = str(pair[0]) if str(pair[0]) != "" else str(r["speaker"])
	var second: String = str(pair[1])



	_dialog = _tower.open_tutorial_dialog(left, str(r["text"]), 
		flag("shouldAnimateDialog", 1) != 0, second, 
		flag("shouldShowContinueButton", 1) != 0, 
		flag("shouldDialogBeSmall", 0) != 0, flag("getDialogAlignment", 1), 
		str(r["speaker"]), flag("rightSpeakerTalks", 0) != 0)
	if _dialog != null:




		var advances: bool = (r.get("fields", {}) as Dictionary).has("onDialogNextPressed")
		_dialog.continued.connect( func() -> void :
			_dialog = null
			if advances:
				next_step())



func next_step() -> void :
	_clear_arrows()
	if _dialog != null and is_instance_valid(_dialog):
		_dialog.queue_free()
	_dialog = null
	_waiting = false
	_since_shown = 0.0
	_tower._save.tutorial_step = step() + 1
	_tower._dirty = true
	_sync_music()
	if not active():
		finish()







func jump_to(n: int) -> void :
	_clear_arrows()
	_tower._save.tutorial_step = n
	_tower._dirty = true
	_waiting = false
	_since_shown = 0.0
	if _dialog != null and is_instance_valid(_dialog):
		_dialog.queue_free()
	_dialog = null
	_sync_music()















func _sync_music() -> void :
	Sound.set_background_cue(Sound.CUE_TUTORIAL
		if active() and flag("shouldPlayTutorialMusic", 1) != 0 else Sound.CUE_BACKGROUND)




func finish() -> void :
	_tower._save.tutorial_step = DONE
	_tower._dirty = true
	_tower._write_save(true)









func _run(name: String) -> void :
	match name:
		"Step1Start":











			_tower._earn(_tower._rules.cost(_tower._build_number()))






			_build_button_arrow()










			if _dialog != null and is_instance_valid(_dialog):
				_dialog.queue_free()
				_dialog = null
			if _tower._tutorial_view != null and is_instance_valid(_tower._tutorial_view):
				_tower._tutorial_view.queue_free()
				_tower._tutorial_view = null
		"showArrowOnLevel3":
















			_camera_and_arrow(3)
		"showHurryStockArrow":












			var sv = _tower._stock
			if sv != null and is_instance_valid(sv):
				sv.show_hurry_arrow()
		"ShowJobArrow":




			_job_arrow()
		"showFilterArrow":








			_filter_arrow(flag("getFloorBuildTypeFilter", -1))
		"showImpMissionArrow":







			_mission_arrow()
		"disableCloseButton":



			_tower._show_close_button(false)
		"Step5Start":








			_tower.spawn_tutorial_rider(3)

			call_deferred("_note_arrow", 1)
		"Step13Start":





			_tower.spawn_tutorial_rider(3)


			call_deferred("_note_arrow", 9999)
		"Step9Start":


			_floor_arrow(2)
		"Step12Start":





			_tower.disable_close_button(false)
			_tower._show_close_button(true)
			_close_arrow()
		"Step6Start":








			_lift_arrow()
		"Step14Start", "Step17Start", "Step18Start":

			_tower.spawn_tutorial_rider(2)
		"Step15Start":

			_tower.spawn_tutorial_rider(3)
		"Step20Start":


















			_tower._close_all_modals()
			_tower.spawn_tutorial_unique("PhantomGungan", 1)
			call_deferred("_note_arrow", 9999)
		"showAlbumLevelsArrow":
			_album_arrow(AlbumView.Tab.LEVELS)
		"showAlbumBitsArrow":
			_album_arrow(AlbumView.Tab.BITIZENS)
		"unlockAlbum":




			pass
		"Step16Start":
			_conditional(_employed() > 2, "kTutWorkForceGood", "kTutImbWorkForce")
		"Step19Start":


			if _employed() < 3:
				_conditional(true, "kTutImbWorkForce", "")
			elif _tower._floors.size() < 4:
				_conditional(true, "kTutEmbPowDark", "")
			else:
				_conditional(true, "kTutExcProgWell", "")
		"albumTutorialEnded", "imperialFloorsTutorialBegan":



			pass
		_:
			pass




















const EVENT_FIELD: = {
	TOWER_TAPPED = "onTowerTapped", LEVEL_TYPE_CHOSEN = "onLevelTypeChosen", 
	TAGGED_TAP = "onTaggedTap", LIFT_CONTROLS = "onLiftControls", 
	RIDER_DELIVERED = "onRiderDelivered", BIT_PAGE_USED = "onBitPageUsed", 
	JOB_CHANGED = "onJobChanged", ORDER_HURRIED = "onOrderHurried", 
	ORDER_PLACED = "onOrderPlaced", MOVED_IN = "onMovedIn", HUD_BUTTON = "onHudButton", 
	BUILD_HURRIED = "onBuildHurried", MISSIONS_OPENED = "onMissionsOpened", 
}







func on_event(kind: String, arg: = -1) -> void :
	if not active():
		return
	var field: String = str(EVENT_FIELD.get(kind, ""))
	if field == "" or not (row().get("fields", {}) as Dictionary).has(field):
		return


	if field in ["onTaggedTap", "onLevelFinished"] and flag("onEventArg", -1) != arg:
		return
	next_step()




func _employed() -> int:
	var n: = 0
	for b in _tower.bitizens.all:
		if int(b.work_floor) != BitizenInfo.NONE:
			n += 1
	return n

































func _conditional(_ok: bool, good_key: String, wait_key: String) -> void :
	var key: String = good_key if _ok else wait_key
	if key == "":
		return
	var d = _tower.open_tutorial_dialog("kEmperorTitle", key, 
		flag("shouldAnimateDialog", 1) != 0, "", true, false)
	if d == null:
		return
	_dialog = d
	d.continued.connect( func() -> void :
		_dialog = null
		next_step())

















const EARLY_GRANTS: = {9: 3, 20: 2}




func _camera_and_arrow(level: int) -> void :
	var holder: Node2D = _tower.holder_of_level(level)
	if holder == null:
		return
	_tower.note_scroll_to_level(level)
	_arrows.append(TutorialArrow.on_floor(holder, float(_tower.FLOOR_H)))





func _grant_hurry_cost(level: int) -> void :
	var n: int = _tower.hurry_cost_of_level(level)
	if n > 0:
		_tower.bux += n
		_tower._dirty = true





var _arrows: Array = []





func _lift_arrow() -> void :
	var lift = _tower._lift
	if lift == null or not is_instance_valid(lift):
		return
	var fr = lift._frame
	if fr == null or not is_instance_valid(fr) or fr.texture == null:
		return
	_arrows.append(TutorialArrow.on_lift(fr as Control, lift._ui_scale))


func _clear_arrows() -> void :
	for a in _arrows:
		if a != null and is_instance_valid(a):
			(a as Node).queue_free()
	_arrows.clear()






func _job_arrow() -> void :
	var page = _tower._focus
	if page == null or not is_instance_valid(page):
		return
	var btn: Control = page.button_named("job_button")
	if btn == null:
		return



	page.set_button_enabled("job_button", true)
	_arrows.append(TutorialArrow.on_button(btn, page._u))





func _filter_arrow(type_id: int) -> void :
	if type_id < 0 or _tower._zone == null or not is_instance_valid(_tower._zone):
		return
	var btn: Control = null
	for n in _walk(_tower._zone, []):
		if n is Button and int((n as Button).get_meta("cat_type", -1)) == type_id:
			btn = n as Control
			break
	if btn == null:
		return
	_arrows.append(TutorialArrow.above_button(btn, _tower.ui_u()))
	_tower.disable_close_button(true)


func _walk(n: Node, out: Array) -> Array:
	out.append(n)
	for c in n.get_children():
		_walk(c, out)
	return out





func _mission_arrow() -> void :
	var btn = _tower._mission_btn
	if btn == null or not is_instance_valid(btn) or not btn.visible:
		return
	_tower._pulse_mission_button(true)
	var tex: Texture2D = load("res://assets/tower/mission_icon.png")
	if tex == null:
		return
	var u: float = _tower.ui_u()
	_arrows.append(TutorialArrow.beside(btn.get_parent(), btn.position, 
		tex.get_size() * u, u))




















func _build_button_arrow() -> void :
	if _tower._lot.is_empty():
		return
	var btn = _tower._lot.get("btn")
	if btn == null or not is_instance_valid(btn):
		return
	_arrows.append(TutorialArrow.under_button(btn as Control, 
		_tower.ui_u()))





func adopt_arrow(a) -> void :
	if a != null and is_instance_valid(a):
		_arrows.append(a)


func has_arrow() -> bool:
	for a in _arrows:
		if a != null and is_instance_valid(a):
			return true
	return false




func _floor_arrow(level: int) -> void :
	var holder: Node2D = _tower.holder_of_level(level)
	if holder != null:
		_arrows.append(TutorialArrow.on_floor(holder, float(_tower.FLOOR_H)))












func _close_arrow() -> void :



	var vp: Vector2 = _tower.get_viewport_rect().size
	var ss: float = _tower.SCALE * 0.5
	_arrows.append(TutorialArrow.at_screen(_tower, 
		Vector2(vp.x - ss * 70.0, _tower.safe_bottom() - ss * 30.0), ss))





























func _note_arrow(index: int) -> void :
	if _tower == null or not is_instance_valid(_tower):
		return
	var layer: Node = _tower.get("_find_layer")
	if layer == null or not is_instance_valid(layer):
		return
	var notes: Array = []
	for c in (layer as Node).get_children():
		if c is Control and (c as Control).has_meta("note"):
			notes.append(c)
	if notes.is_empty():
		return

	notes.sort_custom( func(a, b) -> bool: return a.position.x < b.position.x)
	var btn: Control = notes[clampi(index, 0, notes.size() - 1)] as Control
	var u: float = _tower.ui_u()


	_arrows.append(TutorialArrow.on_note(btn, _tower.SCALE * 0.5, float(_tower.HUD_BAR_H) * u))


func _album_arrow(which: int) -> void :
	var album = _tower._album
	if album == null or not is_instance_valid(album):
		return
	var btn: Control = album.tab_button(which)
	if btn == null:
		return
	for other in [AlbumView.Tab.BITIZENS, AlbumView.Tab.LEVELS, AlbumView.Tab.SCENES]:
		if other == which:
			continue
		var b: Control = album.tab_button(other)
		if b != null:
			(b as Button).disabled = true
	_arrows.append(TutorialArrow.above_tab(btn))
	_tower._show_close_button(false)
