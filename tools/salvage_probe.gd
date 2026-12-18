
























extends SceneTree
func _init() -> void :
	var t: Control = load("res://tower.tscn").instantiate()



	t.calendar_events = false
	root.add_child(t)
	await process_frame
	var by_kind: = {}
	var vip_ids: = {}
	var hauls: = {}
	for tier in 3:
		for _i in 400:
			var loc: Dictionary = Salvage.pick_location()
			var haul: Array = Salvage.run(loc, tier)
			hauls[haul.size()] = int(hauls.get(haul.size(), 0)) + 1
			for r_any in haul:
				var r: Dictionary = r_any
				var k: = int(r.get("type", -1))
				by_kind[k] = int(by_kind.get(k, 0)) + 1
				if k == 5:
					var idv = (r.get("data", {}) as Dictionary).get("id", "(none)")
					vip_ids[idv] = int(vip_ids.get(idv, 0)) + 1
	print("1200 launches, rewards by type: ", by_kind)
	print("haul sizes: ", hauls)
	print("VIP reward ids: ", vip_ids)
	print("  (Vip.Kind: NONE 0, WORKER 1, FLOORMOVER 2, SPENDER 3, CELEBRITY 4, ...)")

	for idv in vip_ids.keys():
		if typeof(idv) != TYPE_STRING:
			print("    id %s -> name_of = %s" % [str(idv), Vip.name_of(int(idv))])
	quit()
