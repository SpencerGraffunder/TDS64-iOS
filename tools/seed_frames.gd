extends SceneTree



























const OUT: = "res://../dev_tools/seed_frames.json"


func _init() -> void :
	var Vip: = load("res://vip.gd")
	var out: = {}
	var kinds: Array = Vip.NAMES.keys()
	kinds.sort()
	for kind in kinds:


		var events: Array = (Vip.DECOR_RACE.keys() if kind == Vip.Kind.DECORATOR else [""])
		for ev in events:
			var race: = str(Vip.race_for(kind, ev))
			if race == "":
				continue
			var key: = "vip:%d%s" % [kind, (":" + str(ev)) if ev != "" else ""]
			out[key] = _look(race, int(kind), str(Vip.NAMES[kind]), str(ev))
	var f: = FileAccess.open(OUT, FileAccess.WRITE)
	if f == null:
		printerr("cannot write ", OUT, ": ", error_string(FileAccess.get_open_error()))
		quit(1)
		return
	f.store_string(JSON.stringify(out, "  ") + "\n")
	f.close()
	print("seed_frames: %d figures -> %s" % [out.size(), OUT])
	for k in out:
		var r: Dictionary = out[k]
		print("  %-14s %-18s seed %-3d %s" % [k, r["race"], r["seed"], 
			", ".join(PackedStringArray(r["frames"].keys()))])
	quit(0)


func _look(race: String, seed_value: int, label: String, event: String) -> Dictionary:
	var g: Node2D = load("res://generic_bitizen.gd").new()
	root.add_child(g)
	var ok: bool = g.generate(race, seed_value)
	var frames: = {}
	if ok:

		var by_cell: = {}
		for name_any in (g._meta.get("frames", {}) as Dictionary):
			var fm: Dictionary = g._meta["frames"][name_any]
			by_cell[int(fm["cell"])] = str(name_any)
		for child in g.get_children():
			if not (child is Sprite2D):
				continue
			var tex: = (child as Sprite2D).texture as AtlasTexture
			if tex == null:
				continue
			var cell: = int(round(tex.region.position.x / float(g.CELL)))


			frames[str(child.name)] = by_cell.get(cell, "cell%d" % cell)
	g.queue_free()
	return {"race": race, "seed": seed_value, "label": label, "event": event, 
		"ok": ok, "frames": frames}
