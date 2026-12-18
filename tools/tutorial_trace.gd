




































extends SceneTree

func _init() -> void :
	var t: Control = load("res://tower.tscn").instantiate()
	root.add_child(t)
	await process_frame
	await process_frame

	t._save.built = ["floor001"]
	t._save.building = []
	t._save.tutorial_step = 0
	t.relayout_on_change = true
	t._rebuild_column()
	await process_frame
	_dump(t, "fresh")
	t.tutorial.jump_to(6)
	t.coins = 999999
	t._build_type(BuildRules.Type.RESIDENTIAL)
	await process_frame
	_dump(t, "after _build_type")
	for s in t._save.building:
		(s as Dictionary)["ends_at"] = Time.get_unix_time_from_system() - 1.0
	t._finish_build()
	await process_frame
	_dump(t, "after _finish_build")

	t.tutorial.jump_to(11)
	t._lift._carrying = {}
	t._lift._waiting = []
	t._lift._leaving = {}
	t._lift._door_job = ""
	print("  free_for_spawn=", t._lift.free_for_spawn(), " stopped=", t._lift.stopped())
	var okr: bool = t.spawn_tutorial_rider(3)
	print("  spawn_tutorial_rider(3) -> ", okr, " waiting=", t._lift._waiting)
	for i in 200:
		t._process(0.05)
		t._lift._process(0.05)
		await process_frame
		if t._lift.has_rider():
			break
	print("  after 200 ticks: has_rider=", t._lift.has_rider(), 
		" waiting=", (t._lift._waiting as Array).size(), " door=", t._lift._door, 
		" job=", t._lift._door_job)
	_dump(t, "after boarding attempt")
	quit()

func _dump(t, tag: String) -> void :
	var row: = int(round(t._lift._pos))
	print("%-22s rows=%d arrivals_row=%d floor_count=%d pos=%.2f target=%.2f level=%d bottom=%.1f"
		%[tag, t._rows(), t._arrivals_row(), t._lift.floor_count, t._lift._pos, 
			t._lift._target, t.level_of_row(row), t._lift._bottom()])
