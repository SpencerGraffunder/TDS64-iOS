




























extends SceneTree

const TICKS: = 20000
const DT: = 0.05


func _logics(t: Node) -> Array:
	var out: Array = []
	for c in t.get_children():
		if c is FloorLogic:
			out.append(c)
	return out




func _stock(t: Node) -> void :
	for f_any in t._floors:
		var lg: FloorLogic = (f_any as Dictionary)["logic"]
		if lg.is_residential() or lg.is_imperial():
			continue
		for i in lg.slots.size():
			lg.slots[i]["state"] = lg.State.SELLING
			lg.slots[i]["units"] = 100000





func _rate(t: Node) -> int:
	var hits: = [0]
	var all: = _logics(t)
	for lg_any in all:
		var lg: FloorLogic = lg_any
		lg.customer_arrived.connect( func() -> void : hits[0] += 1)
	for _i in TICKS:
		for lg_any2 in all:
			var lg2: FloorLogic = lg_any2
			if lg2.is_processing():
				lg2._process(DT)
	for lg_any3 in all:
		var lg3: FloorLogic = lg_any3
		for d_any in lg3.customer_arrived.get_connections():
			lg3.customer_arrived.disconnect((d_any as Dictionary)["callable"])
	return hits[0]


func _say(tag: String, t: Node) -> void :
	print("%-26s FloorLogic children=%-4d _floors=%-3d  open=%-3d  customers/%d ticks=%d"
		%[tag, _logics(t).size(), t._floors.size(), 
			_logics(t).reduce( func(a: int, lg: FloorLogic) -> int:
				return a + (1 if lg.is_open() else 0), 0), 
			TICKS, _rate(t)])


func _init() -> void :
	var t: Control = load("res://tower.tscn").instantiate()
	t.calendar_events = false
	root.add_child(t)
	await process_frame
	await process_frame
	t._save.built = ["floor001", "floor002", "floor003", "floor004", "floor005", "floor006"]
	t._save.building = []
	t._save.tutorial_step = Tutorial.DONE
	t.relayout_on_change = true
	t._rebuild_column()
	await process_frame
	_stock(t)
	_say("after first build", t)
	for i in 3:
		t._rebuild_column()
		await process_frame
		_stock(t)
		_say("after rebuild #%d" % (i + 1), t)



	print("--- the owner's case: start a site, then move it ---")
	t.bux = 500
	t._build_type(0)
	await process_frame
	_stock(t)
	_say("site started", t)
	var units: Array = t.movable_units()
	var site_m: = -1
	var floor_m: = -1
	for m in units.size():
		if str((units[m] as Dictionary)["kind"]) == "site":
			site_m = m
		elif floor_m < 0:
			floor_m = m
	print("units=%d  site at unit %d, a floor at unit %d" % [units.size(), site_m, floor_m])
	if site_m >= 0 and floor_m >= 0:
		print("move_unit(%d -> %d) = %s" % [site_m, floor_m, 
			str(t.move_unit(site_m, floor_m, true))])
		await process_frame
		await process_frame
		_stock(t)
		_say("after moving the site", t)
	quit()
