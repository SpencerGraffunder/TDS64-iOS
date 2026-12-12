




































extends SceneTree

const N: = 200
const ROUNDS: = 9


func _init() -> void :
	print("\n=== spawn cost probe — ", Time.get_datetime_string_from_system(), " ===\n")
	var races: Array = []
	for i in N:
		races.append(RaceTable.spawn_atlas(20))



	for i in 40:
		var w: Node2D = preload("res://generic_bitizen.gd").new()
		w.generate(races[i % races.size()], i, false)
		w.free()

	var made: Array[float] = []
	var bare: Array[float] = []
	for r in ROUNDS:

		var t0: = Time.get_ticks_usec()
		for i in N:
			var g: Node2D = preload("res://generic_bitizen.gd").new()
			g.generate(races[i], (r * N + i) * 7919, (i % 2) == 0)
			g.free()
		made.append(float(Time.get_ticks_usec() - t0) / float(N))



		var t1: = Time.get_ticks_usec()
		for i in N:
			var g: Node2D = Node2D.new()
			g.free()
		bare.append(float(Time.get_ticks_usec() - t1) / float(N))

	_report("generate() + free, per figure", made)
	_report("Node2D new + free (control) ", bare)
	made.sort()
	bare.sort()
	var net: float = made[ROUNDS / 2] - bare[ROUNDS / 2]
	print("\n  → assembly cost, median minus control: %.1f us per figure" % net)









	var parts: = {}
	for r in ROUNDS:
		var t: = Time.get_ticks_usec()
		for i in N:
			var tex: Texture2D = load("res://assets/races/%s.png" % races[i])
		_push(parts, "load() — a cache HIT, per call", float(Time.get_ticks_usec() - t) / N)
		t = Time.get_ticks_usec()
		for i in N:
			var ok: bool = ResourceLoader.exists("res://assets/races/%s.png" % races[i])
		_push(parts, "ResourceLoader.exists, per call ", float(Time.get_ticks_usec() - t) / N)
		t = Time.get_ticks_usec()
		for i in N:
			var ok: bool = FileAccess.file_exists("res://assets/races/%s.json" % races[i])
		_push(parts, "FileAccess.file_exists, per call", float(Time.get_ticks_usec() - t) / N)
	print("")
	var avoidable: = 0.0
	for k in ["load() — a cache HIT, per call", "ResourceLoader.exists, per call ", 
			"FileAccess.file_exists, per call"]:
		var xs: Array[float] = []
		for v in (parts[k] as Array):
			xs.append(float(v))
		_report(k, xs)
		xs.sort()
		avoidable += xs[xs.size() / 2]
	print("\n  → %.1f us of the %.1f us is resource lookup (%.0f%%)."
		%[avoidable, net, avoidable / maxf(net, 0.001) * 100.0])



	if net > 300.0:
		print("    ⚠️ This is the PRE-FIX shape (~635 us, load() ~456 us in situ). Either"
			+ " `_race_tex`\n       in generic_bitizen.gd is gone, or something is not"
			+ " holding it — see notes/BITIZEN_ART.md\n       § *A reference-counted cache"
			+ " is only a cache while something holds the reference*.")
	else:
		print("    This is the POST-FIX shape (~100 us). `_race_tex` is holding the atlases.")




	print("\n  one logic tick on a full tower, at the shipped TIME_SCALE:")
	for floors in [20, 50, 92, 142]:


		var expected: float = float(floors) * (3.0 / 6.0)
		print("    %3d floors -> ~%.0f spawns/tick -> ~%.2f ms of assembly in that tick"
			%[floors, expected, expected * net / 1000.0])
	print("")
	quit()


func _push(d: Dictionary, k: String, v: float) -> void :
	if not d.has(k):
		d[k] = []
	(d[k] as Array).append(v)


func _report(label: String, xs: Array[float]) -> void :
	var s: Array[float] = xs.duplicate()
	s.sort()
	print("  %s  median %7.1f us   min %7.1f   max %7.1f   spread %5.0f%%"
		%[label, s[s.size() / 2], s[0], s[-1], (s[-1] / maxf(s[0], 0.001) - 1.0) * 100.0])
