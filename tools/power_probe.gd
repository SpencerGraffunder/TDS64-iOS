




































extends SceneTree

const SCRATCH: = "user://power_probe_save.json"

const SETTLE: = 120

const WINDOW: = 240

var _t: Control


func _init() -> void :
	await process_frame
	root.size = Vector2i(1080, 2400)
	await process_frame

	SaveGame.path = SCRATCH
	if FileAccess.file_exists(SCRATCH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SCRATCH))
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








	print("\n=== PART 0 — the noise floor: three samples of ONE unchanged fixture ===")
	await _build(70)
	var noise: Array = []
	for i in 3:
		await _settle()
		var mn: Dictionary = await _sample()
		noise.append(float(mn["proc"]) * 1000.0)
	print("  70 floors, untouched, three times -> %.3f / %.3f / %.3f ms per frame"
		%[noise[0], noise[1], noise[2]])
	var lo: float = minf(noise[0], minf(noise[1], noise[2]))
	var hi: float = maxf(noise[0], maxf(noise[1], noise[2]))
	print("  spread %.3f ms (%.0f%% of the smallest). Any delta below smaller than this is noise."
		%[hi - lo, (hi - lo) / maxf(lo, 0.0001) * 100.0])

	print("\n=== PART 1 — script time per frame, by tower height ===")
	print("  The second factor in frames x work-per-frame. A 120 Hz frame is 8.3 ms and a")
	print("  30 fps frame is 33.3 ms, so read every number below against those.")
	for n in [7, 20, 70]:
		await _build(n)
		await _settle()
		var m: Dictionary = await _sample()
		print("  %2d floors -> process %6.3f ms/frame, physics %6.3f ms, %5d nodes"
			%[n, float(m["proc"]) * 1000.0, float(m["phys"]) * 1000.0, int(m["nodes"])])

	print("\n=== PART 2 — what a stricter cull could take off it ===")
	print("  Every node under $World outside the viewport is hidden AND stopped. That is not a")
	print("  cull anybody would ship — it is one-shot and wrong the moment the camera moves —")
	print("  but it is an upper bound on the win.")
	await _build(70)
	await _settle()
	var before: Dictionary = await _sample()
	var hidden: int = _cull_offscreen(true)
	await _settle()
	var after: Dictionary = await _sample()
	print("  %d of %d nodes under $World were off screen" % [hidden, _count_world()])
	print("  before -> process %6.3f ms/frame" % (float(before["proc"]) * 1000.0))
	print("  culled -> process %6.3f ms/frame" % (float(after["proc"]) * 1000.0))
	print("  delta  -> %+.3f ms/frame, which is %+.2f%% of an 8.3 ms frame and %+.2f%% of 33.3 ms"
		%[(float(after["proc"]) - float(before["proc"])) * 1000.0, 
			(float(after["proc"]) - float(before["proc"])) * 1000.0 / 8.3 * 100.0, 
			(float(after["proc"]) - float(before["proc"])) * 1000.0 / 33.3 * 100.0])
	_cull_offscreen(false)

	print("\n=== PART 3 — does Engine.max_fps do anything in this build? ===")
	print("  ⚠️ Headless has no vsync, so the uncapped number is what the loop can spin at and")
	print("  not what a device does. What is being tested is that the cap BINDS.")
	await _build(70)
	for cap in [0, 60, 30]:
		Engine.max_fps = cap
		await _settle()
		var m3: Dictionary = await _sample()
		print("  max_fps %-4s -> %8.1f fps measured" % [("none" if cap == 0 else str(cap)), 
			float(m3["fps"])])
	Engine.max_fps = 0

	print("\n=== PART 4 — the things that are free to switch off because nothing uses them ===")
	print("  nodes implementing _physics_process: %d" % _count_physics(_t))
	print("  physics ms/frame at 60 Hz: %.4f"
		%(float(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)) * 1000.0))

	print("\n=== PART 5 — the starfield, counted rather than rendered ===")
	var stars: Node = _t.get_node("Background/Stars")
	var layers: int = 0
	var sprites: int = 0
	for f_any in stars.get_children():
		for l_any in (f_any as Node).get_children():
			layers += 1
			sprites += (l_any as Node).get_child_count()
	print("  %d drifting layers, %d sprites, tile %s at viewport %s"
		%[layers, sprites, "512x512 scaled to cover", str(root.get_viewport().get_visible_rect().size)])
	print("  $Background colour = %s   (pure black is (0, 0, 0, 1))"
		%str((_t.get_node("Background") as ColorRect).color))
	print("  keep_screen_on project setting = %s   (engine default is true)"
		%str(ProjectSettings.get_setting("display/window/energy_saving/keep_screen_on", true)))
	quit()


func _build(n: int) -> void :
	var tall: Array = []
	var rows: Array = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/Floors.json")) as Array
	for r_any in rows:
		var d: Dictionary = r_any as Dictionary
		if int(d.get("type", -1)) in [0, 1, 2, 3] and (d.get("product", []) as Array).size() >= 2:
			tall.append(str(d["uid"]))
		if tall.size() >= n:
			break
	_t._save.built = tall
	_t._save.building = []
	_t._rebuild_column()

	_t._set_scroll(0.0)
	await process_frame
	await process_frame


func _settle() -> void :
	for i in SETTLE:
		await process_frame


func _sample() -> Dictionary:
	var fps: = 0.0
	var proc: = 0.0
	var phys: = 0.0
	for i in WINDOW:
		await process_frame
		fps += float(Performance.get_monitor(Performance.TIME_FPS))
		proc += float(Performance.get_monitor(Performance.TIME_PROCESS))
		phys += float(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS))
	var k: = float(WINDOW)
	return {"fps": fps / k, "proc": proc / k, "phys": phys / k, 
		"nodes": Performance.get_monitor(Performance.OBJECT_NODE_COUNT)}



func _cull_offscreen(on: bool) -> int:
	var vp: float = root.get_viewport().get_visible_rect().size.y
	var n: = 0
	for c_any in _t.get_node("World").get_children():
		var c: = c_any as Node2D
		if c == null:
			continue
		var y: float = c.global_position.y
		if y > -400.0 and y < vp + 400.0:
			continue
		n += 1
		c.visible = not on
		c.set_process( not on)
		c.set_physics_process( not on)
	return n


func _count_world() -> int:
	return _t.get_node("World").get_child_count()



func _count_physics(n: Node) -> int:
	var c: int = 1 if n.has_method("_physics_process") else 0
	for k in n.get_children():
		c += _count_physics(k)
	return c
