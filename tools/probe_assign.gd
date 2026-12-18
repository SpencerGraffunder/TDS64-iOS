extends SceneTree



func _init() -> void :
	var rows: Array = ImpAssign.all()
	print("assignment rows: %d" % rows.size())
	var by_fid: = {}
	for r_any in rows:
		for q_any in ImpAssign.reqs_of(r_any as Dictionary):
			var fid: = int((q_any as Dictionary).get("floorId", -1))
			by_fid[fid] = int(by_fid.get(fid, 0)) + 1
	var keys: Array = by_fid.keys();keys.sort()
	print("floors referenced by requirements: %s" % str(keys))
	for owned_any in [[87], [87, 89], [87, 89, 90]]:
		var owned: = {}
		for f in owned_any:
			owned[int(f)] = true
		var line: Array = []
		for floors in [4, 6, 8, 10, 14, 20, 30]:
			var n: = 0
			for r_any2 in rows:
				var r2: Dictionary = r_any2
				if ImpAssign.is_available(r2, floors, owned, true)\
				and floors >= int(r2.get("minLvlReq", 0))\
				and int(r2.get("maxLvlReq", 0)) >= floors:
					n += 1
			line.append("lv%d:%d" % [floors, n])
		print("owning %s -> %s" % [str(owned_any), " ".join(PackedStringArray(line))])

	var bands: = {}
	for r_any3 in rows:
		var r3: Dictionary = r_any3
		var k: = "%d..%d" % [int(r3.get("minLvlReq", 0)), int(r3.get("maxLvlReq", 0))]
		bands[k] = int(bands.get(k, 0)) + 1
	print("bands: %s" % str(bands))

	for floors in [12, 16, 24, 40]:
		var base: = {87: true}
		var best: Array = []
		for extra_any in [82, 84, 85, 86, 89, 90, 91, 93, 94, 95, 96]:
			var owned: = base.duplicate()
			owned[int(extra_any)] = true
			var n: = 0
			for r_any4 in rows:
				var r4: Dictionary = r_any4
				if ImpAssign.is_available(r4, floors, owned, true)\
				and floors >= int(r4.get("minLvlReq", 0))\
				and int(r4.get("maxLvlReq", 0)) >= floors:
					n += 1
			if n > 0:
				best.append("+%d:%d" % [int(extra_any), n])
		print("at level %d, owning 87 plus one more -> %s" % [floors, " ".join(PackedStringArray(best))])



	var all_imp: = {}
	for r_any5 in rows:
		for q_any5 in ImpAssign.reqs_of(r_any5 as Dictionary):
			all_imp[int((q_any5 as Dictionary).get("floorId", -1))] = true
	var line2: Array = []
	for floors in [40, 60, 70, 80, 90, 98, 99, 100, 120]:
		var n: = 0
		for r_any6 in rows:
			var r6: Dictionary = r_any6
			if ImpAssign.is_available(r6, floors, all_imp, true)\
			and floors >= int(r6.get("minLvlReq", 0))\
			and int(r6.get("maxLvlReq", 0)) >= floors:
				n += 1
		line2.append("lv%d:%d" % [floors, n])
	print("owning every referenced floor -> %s" % " ".join(PackedStringArray(line2)))
	quit()
