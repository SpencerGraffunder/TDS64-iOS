




















extends SceneTree


func _ms(c: Callable, n: = 1) -> float:
	var t0: int = Time.get_ticks_usec()
	for _i in n:
		c.call()
	return float(Time.get_ticks_usec() - t0) / 1000.0 / float(n)


func _init() -> void :
	var t: Control = load("res://tower.tscn").instantiate()



	t.calendar_events = false
	root.add_child(t)
	await process_frame
	await process_frame



	var built: Array = []
	for row_any in BuildRules._all():
		var row: Dictionary = row_any
		if int(row.get("type", -1)) == 4:
			continue
		built.append(str(row.get("uid", row.get("id", ""))))
		if built.size() >= 90:
			break
	t._save.built = built
	t._save.building = []
	t._save.tutorial_step = Tutorial.DONE
	t.relayout_on_change = true
	t._rebuild_column()
	await process_frame
	print("tower: %d floors, %d rows, %d bitizens"
		%[t._floors.size(), t._rows(), t.bitizens.to_array().size()])

	print("\n--- the events a player waits through ---")
	print("  _write_save         %7.2f ms" % _ms( func() -> void : t._write_save(true), 3))
	print("  _build_column       %7.2f ms" % _ms( func() -> void : t._build_column(false), 1))
	await process_frame
	t._rebuild_column()
	await process_frame
	print("  _rebuild_column     %7.2f ms   <- every level start AND finish (C1)"
		%_ms( func() -> void : t._rebuild_column(), 3))










	var FloorArt: = load("res://floor_art.gd")
	print("    ... re-parsing every atlas (a ceiling on the old cost): %7.2f ms"
		%_ms( func() -> void :
			FloorArt._packed.clear()
			t._rebuild_column(), 3))
	print("    ... warm again:                                         %7.2f ms"
		%_ms( func() -> void : t._rebuild_column(), 3))
	await process_frame

	print("\n--- opening the longest lists ---")
	for pair_any in [["album", "_open_album"], ["levels shop", "_open_levels_shop"], 
			["architect", "_open_architect"], ["store", "_open_store"]]:
		var pair: Array = pair_any
		if not t.has_method(str(pair[1])):
			print("  %-18s (no such opener)" % str(pair[0]))
			continue
		var took: float = _ms( func() -> void : t.call(str(pair[1])), 1)
		await process_frame
		t._child_closed()
		for c in t.get_children():
			if c.has_method("close_view"):
				c.close_view()
			elif c.has_method("close"):
				c.close()
		await process_frame
		print("  %-18s %7.2f ms" % [str(pair[0]), took])

	print("\n--- one frame of the tower, for scale ---")
	print("  _process            %7.3f ms" % _ms( func() -> void : t._process(1.0 / 60.0), 60))






	print("\n--- inside the Album, by tab ---")
	for tab in [0, 1, 2]:
		var took: float = _ms( func() -> void : t._open_album(tab), 1)
		await process_frame
		var rows: = 0
		var av = t._album
		if av != null and is_instance_valid(av) and av.has_method("rows"):
			rows = (av.rows() as Array).size()
		if av != null and is_instance_valid(av):
			av.close_view()
		await process_frame
		t._child_closed()
		print("  tab %d              %7.2f ms   %d rows" % [tab, took, rows])

	print("\n--- inside _build_column ---")
	print("  floors            %d" % t._floors.size())
	var per: float = 74.66 / float(maxi(1, t._floors.size()))
	print("  (rebuild per floor, from the figure above: %.2f ms)" % per)


	var t0: int = Time.get_ticks_usec()
	for i in 20:
		var _x = load("res://assets/floors/floor0.png")
	print("  load() x20 same texture %7.3f ms  (engine cache)"
		%(float(Time.get_ticks_usec() - t0) / 1000.0))
	quit()
