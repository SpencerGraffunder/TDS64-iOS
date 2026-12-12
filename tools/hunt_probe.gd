

















extends SceneTree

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
	var heroes: Array = Uniques.spy_heroes()
	var hero: Dictionary = heroes[0]
	Uniques.grant(hero, t._save.unlocked, t._save.costumes, t._save.races)
	print("owned hero: %s seed=%d" % [str(hero.get("name", "?")), int(hero.get("seed", -1))])



	t._find = {
		"phase": t.FindPhase.HUNT, 
		"offer": {"kind": Finder.Kind.UNIQUE, "seed": int(hero["seed"]), 
			"name": str(hero.get("name", "?")), "spy": true}, 
	}

	t._find["phase"] = t.FindPhase.NOTE
	t._begin_hunt()
	await process_frame
	var row: int = int(t._find.get("row", -1))
	print("hunt placed on row %d; phase=%d" % [row, int(t._find.get("phase", -1))])
	if row < 0:
		print("!! no row recorded — the probe cannot continue")
		quit();return
	print("  _target_on_row(%d) = %s   (the tap's only test)" % [row, t._target_on_row(row)])


	var top: float = t._floors[row]["top"]
	var pitch: float = (t.FLOOR_H + t.GAP) * t.SCALE
	var band: float = t.FLOOR_H * t.SCALE
	print("\n[c] BAND  row top=%.1f  accepted height=%.1f  row pitch=%.1f  dead gap=%.1f px"
		%[top, band, pitch, pitch - band])
	print("    a tap in that gap matches no row and falls through to the silent `return true`")


	var tagged: = func(r: int) -> int:
		var h = t._floor_holders.get(r)
		if h == null: return -1
		var n: = 0
		for c in h.get_children():
			if c.has_meta("hidden_find"): n += 1
		return n
	print("\n[b] REBUILD  before: tagged figures on row %d = %d" % [row, tagged.call(row)])
	t._rebuild_column()
	await process_frame
	print("    after _rebuild_column: tagged = %d   phase=%d   _find.row=%d"
		%[tagged.call(row), int(t._find.get("phase", -1)), int(t._find.get("row", -1))])
	print("    _target_on_row(%d) = %s  <-- if false, every tap is now futile"
		%[row, t._target_on_row(row)])



	t._place_hidden(row, int(hero["seed"]))
	await process_frame
	print("\n[a] LOOKALIKE  in_use = %s" % str(t.uniques_in_tower()))
	print("    does it include the hunted seed %d? %s"
		%[int(hero["seed"]), str(int(hero["seed"]) in t.uniques_in_tower())])
	var dealt: = {}
	for i in 200:
		var o: Dictionary = t._pick_unique()
		if not o.is_empty():
			dealt[int(o.get("seed", -1))] = int(dealt.get(int(o.get("seed", -1)), 0)) + 1
	print("    200 ambient collectable riders -> %s" % str(dealt))
	print("    the hunted seed appears as an ordinary rider %d time(s)"
		%int(dealt.get(int(hero["seed"]), 0)))
	print("    ⚠️ a Visitor is not a Resident and carries no `hidden_find`, so _target_on_row")
	print("       cannot recognise one however close it stands")
	quit()
