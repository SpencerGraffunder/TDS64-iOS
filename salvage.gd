extends RefCounted
class_name Salvage






















const PATH: = "res://data/salvage.json"

static var _d: Dictionary = {}


static func _load() -> Dictionary:
	if _d.is_empty() and FileAccess.file_exists(PATH):
		var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if v is Dictionary:
			_d = v
	return _d


static func droids() -> Array:
	return _load().get("droids", [])


static func locations() -> Array:
	return _load().get("locations", [])


static func droid(type_id: int) -> Dictionary:
	for d_any in droids():
		if int((d_any as Dictionary).get("type", -1)) == type_id:
			return d_any
	return {}


static func location(uid: String) -> Dictionary:
	for l_any in locations():
		if str((l_any as Dictionary).get("uid", "")) == uid:
			return l_any
	return {}



static func group_for(loc: Dictionary, droid_type: int) -> String:
	var groups: Array = loc.get("groups", [])
	if droid_type < 0 or droid_type >= groups.size():
		return ""
	return str(groups[droid_type])


static func loot(group: String) -> Array:
	return (_load().get("loot", {}) as Dictionary).get(group, [])




static func rewards_for(droid_type: int, invites: int) -> int:
	var n: = 1
	if droid_type != 0:
		return n
	for e_any in droid(droid_type).get("invites", []):
		var e: Dictionary = e_any
		if int(e.get("numInvites", 0)) <= invites and n < int(e.get("numRewards", 1)):
			n = int(e.get("numRewards", 1))
	return n











static func pick_location(rng: RandomNumberGenerator = null) -> Dictionary:
	var locs: Array = locations()
	if locs.is_empty():
		return {}
	var total: = 0.0
	for l_any in locs:
		total += float((l_any as Dictionary).get("chance", 0.0))
	if total <= 0.0:
		return locs[0]
	var r: float = float(rng.randi_range(0, int(total) - 1) if rng != null
		else randi_range(0, int(total) - 1))
	for l_any2 in locs:
		var l: Dictionary = l_any2
		var w: = float(l.get("chance", 0.0))
		if r <= w:
			return l
		r -= w
	return locs[locs.size() - 1]












static func roll(group: String, rng: RandomNumberGenerator = null) -> Dictionary:
	var rows: Array = loot(group)
	if rows.is_empty():
		return {}
	var total: = 0.0
	for r_any in rows:
		total += float((r_any as Dictionary).get("chance", 0.0))
	if total <= 0.0:
		return {}
	var top: int = int(total * 100.0 - 1.0)
	var draw: int = (rng.randi_range(0, top) if rng != null else randi_range(0, top))
	var r: = float(draw) / 100.0
	for row_any in rows:
		var row: Dictionary = row_any
		var w: = float(row.get("chance", 0.0))
		if r <= w:
			return row
		r -= w


	return rows[rows.size() - 1]



static func run(loc: Dictionary, droid_type: int, invites: = 0, 
		rng: RandomNumberGenerator = null) -> Array:
	var group: = group_for(loc, droid_type)
	var out: Array = []
	for _i in rewards_for(droid_type, invites):
		var r: = roll(group, rng)
		if not r.is_empty():
			out.append(r)
	return out
