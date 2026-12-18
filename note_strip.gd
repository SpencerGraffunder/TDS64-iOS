extends RefCounted
class_name NoteStrip







































































const ICON: = Vector2(100, 104)
































const SCALE: = 0.92
const GAP: = 3.0

const PULSE_AFTER: = 15.0

const PULSE_LOW: = 127.0 / 255.0
const PULSE_DOWN: = 0.5
const PULSE_UP: = 1.0
const PULSE_HOLD: = 1.0

const ABOVE_BAR: = 8.0





const LEFT_INSET: = 7.7






static func rows_for(tower: Node) -> Array:
	var out: Array = []



































	if tower._lift != null and is_instance_valid(tower._lift) and tower._lift.rider_note_shown():
		var who: Dictionary = tower._lift.pending_rider()
		if not who.is_empty():
			var kind: int = int(who.get("vip", 0))
			var icon: = "note_ride"
			if kind == Vip.Kind.DECORATOR:










				icon = decor_note(tower.active_event())
			elif kind > 0:
				icon = "note_vip"
			elif int(who.get("unique", 0)) > 0:
				icon = "note_uniquerider"



			out.append({"key": "ride_" + icon, "icon": icon, "action": "_note_goto_lift"})


	var hunt: Dictionary = tower._find.get("offer", {}) if tower._find is Dictionary else {}
	if not hunt.is_empty():
		var spy: bool = int(hunt.get("hunt", 0)) == Finder.Hunt.SPY
		out.append({"key": "hunt", "icon": "note_spy" if spy else "note_find", 
			"action": "_note_show_hunt"})


	if not (tower._save.cargo as Array).is_empty():
		out.append({"key": "cargo", "icon": "note_cargobay", "action": "_note_goto_special", "arg": "CARGO BAY"})
























	if tower.free_droid_ready() and tower.special_floors_unlocked():
		out.append({"key": "droid", "icon": "note_droid", "action": "_note_goto_special", "arg": "SALVAGE DROIDS"})
















































	if tower._save.assign_note and tower.assignment_slots() > 0:
		out.append({"key": "assign", "icon": "note_assignments", 
			"action": "_open_assignment"})

	var craft: = -1
	for row in tower._floors.size():
		var lg = tower._floors[row]["logic"]
		if lg.is_imperial() and lg.has_ready():
			craft = row
			break
	if craft >= 0:
		out.append({"key": "craft:%d" % craft, "icon": "note_crafting", 
			"action": "_note_goto_stock", "arg": craft})

	var ready: = -1
	var idle: = -1
	for row in tower._floors.size():
		var lg = tower._floors[row]["logic"]
		if lg.is_residential() or lg.is_imperial() or (lg.products as Array).is_empty():
			continue
		if ready < 0 and lg.has_ready():
			ready = row















		if idle < 0 and lg.is_closed() and not lg.is_ordering() and not lg.has_ready()\
		and not lg.workers.is_empty():
			idle = row
	if ready >= 0:
		out.append({"key": "ready:%d" % ready, "icon": "note_stock", 
			"action": "_note_goto_stock", "arg": ready})
	if idle >= 0:




		out.append({"key": "idle:%d" % idle, "icon": "note_exclaim", 
			"action": "_note_goto_stock", "arg": idle})









	return out





















static func decor_note(event: String) -> String:
	var own: = "note_decor_" + event
	if event != "" and ResourceLoader.exists("res://assets/ui/notes/%s.png" % own):
		return own
	return "note_decor"


static func in_arrival_order(rows: Array, seen: Array) -> Array:
	var live: Dictionary = {}
	for r_any in rows:
		live[str((r_any as Dictionary)["key"])] = r_any


	for i in range(seen.size() - 1, -1, -1):
		if not live.has(str(seen[i])):
			seen.remove_at(i)
	for r_any2 in rows:
		var k: = str((r_any2 as Dictionary)["key"])
		if not seen.has(k):
			seen.append(k)
	var out: Array = []
	for k_any in seen:
		out.append(live[str(k_any)])
	return out




static func keys_of(rows: Array) -> String:
	var out: Array = []
	for r in rows:
		out.append(str((r as Dictionary)["key"]))
	return ",".join(out)
