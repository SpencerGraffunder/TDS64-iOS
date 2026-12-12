extends RefCounted
class_name ImpAssign




























const PATH: = "res://data/imp_assign.json"

























const SLOT_COUNT: = 3
const UNLOCK_KEY: = "cftMisUnlockLvl"
const TIMER_BASE_KEY: = "cftMisTimerBase"
const TIMER_VAR_KEY: = "cftMisTimerVar"



static func slot_unlock_levels(tower) -> Array:
	return tower._const_list(UNLOCK_KEY, [0, 15, 30])



static func slot_unlocked(tower, slot: int, floors: int) -> bool:
	var lv: Array = slot_unlock_levels(tower)
	if slot < 0 or slot >= lv.size():
		return false
	return int(lv[slot]) <= floors


static func slots_open(tower, floors: int) -> int:
	var n: = 0
	for i in SLOT_COUNT:
		if slot_unlocked(tower, i, floors):
			n += 1
	return n




static func slot_delay_minutes(tower, slot: int, rng: RandomNumberGenerator = null) -> int:
	if slot < 0 or slot >= SLOT_COUNT:
		return 0
	var base: Array = tower._const_list(TIMER_BASE_KEY, [20, 40, 90])
	var vary: Array = tower._const_list(TIMER_VAR_KEY, [10, 15, 25])
	if slot >= base.size() or slot >= vary.size():
		return 0
	var v: = int(vary[slot])
	var jitter: int = rng.randi_range( - v, v) if rng != null else (randi() % (2 * v + 1)) - v
	return maxi(0, int(base[slot]) + jitter)

static var _rows: Array = []


static func all() -> Array:
	if _rows.is_empty():
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if d is Dictionary and (d as Dictionary).has("assignments"):
			_rows = (d as Dictionary)["assignments"]
		elif d is Array:
			_rows = d
	return _rows









static func uid_of(row: Dictionary) -> String:
	return str(row.get("uid", ""))



static func reqs_of(row: Dictionary) -> Array:
	var out: Array = []
	for r_any in (row.get("ItmReq", []) as Array):
		var r: Dictionary = r_any
		if int(r.get("qty", 0)) > 0:
			out.append(r)
	return out























const FLOORS_PATH: = "res://data/Floors.json"
static var _pairs: Dictionary = {}







static func crafting_pair(fid: int) -> int:
	if _pairs.is_empty():
		var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(FLOORS_PATH))
		for r_any in (v as Array if v is Array else []):
			var r: Dictionary = r_any
			if r.has("craftingPair"):
				_pairs[BuildRules.fid_of(str(r.get("uid", "")))] = int(r["craftingPair"])
	return int(_pairs.get(fid, -1))



static func is_available(row: Dictionary, floors: int, owned_fids: Dictionary, 
		ignore_level: = false) -> bool:
	if not ignore_level:
		if floors < int(row.get("minLvlReq", 0)):
			return false
		if int(row.get("maxLvlReq", 0)) < floors:
			return false
	for r_any in reqs_of(row):
		var r: Dictionary = r_any
		var fid: = int(r.get("floorId", -1))
		if not owned_fids.has(fid):
			return false
		var prod: = int(r.get("prodId", 0))
		if prod == 1:

			var pair: = crafting_pair(fid)
			if pair < 0 or not owned_fids.has(pair):
				return false
		elif prod < 0 or prod > 1:
			return false
	return true



static func row_by_uid(uid: String) -> Dictionary:
	if uid == "":
		return {}
	for row_any in all():
		if uid_of(row_any) == uid:
			return row_any
	return {}



















static func pool(floors: int, owned_fids: Dictionary, completed: Array, 
		active: Array = []) -> Dictionary:
	var busy_uids: = {}
	var busy_givers: = {}
	for a_any in active:
		var a: Dictionary = a_any
		if a.is_empty():
			continue
		busy_uids[uid_of(a)] = true



		busy_givers[int(a.get("giver", -1))] = true
	var avail: Array = []
	var fresh: Array = []
	for row_any in all():
		var row: Dictionary = row_any
		if not is_available(row, floors, owned_fids):
			continue
		if busy_uids.has(uid_of(row)) or busy_givers.has(int(row.get("giver", -1))):
			continue
		avail.append(row)
		if not completed.has(uid_of(row)):
			fresh.append(row)
	return {"available": avail, "fresh": fresh}



static func next_assignment(floors: int, owned_fids: Dictionary, completed: Array, 
		rng: RandomNumberGenerator = null, active: Array = []) -> Dictionary:
	var p: = pool(floors, owned_fids, completed, active)
	var from: Array = p["fresh"] if not (p["fresh"] as Array).is_empty() else p["available"]
	if from.is_empty():
		return {}
	var i: = 0
	if from.size() > 1:
		i = rng.randi_range(0, from.size() - 1) if rng != null\
		else randi_range(0, from.size() - 1)
	return from[i]








static func blocked_reason(floors: int, owned_fids: Dictionary) -> String:
	var in_band: = 0
	for row_any in all():
		if is_available(row_any, floors, owned_fids, true) and \
		floors >= int((row_any as Dictionary).get("minLvlReq", 0)) and \
		int((row_any as Dictionary).get("maxLvlReq", 0)) >= floors:
			in_band += 1
	if in_band > 0:
		return ""
	var any_band: = false
	for row_any2 in all():
		var row2: Dictionary = row_any2
		if floors >= int(row2.get("minLvlReq", 0)) and int(row2.get("maxLvlReq", 0)) >= floors:
			any_band = true
			break










	return "kBuildAnotherFloorToFindOut" if any_band else ""




static func has_all_reqs(row: Dictionary, stock_of: Callable) -> bool:
	for r_any in reqs_of(row):
		var r: Dictionary = r_any
		if int(stock_of.call(int(r.get("floorId", -1)), int(r.get("prodId", 0))))\
		< int(r.get("qty", 0)):
			return false
	return true









static func rewards_of(row: Dictionary) -> Dictionary:
	var out: = {"coins": 0, "bux": 0, "vips": [], "costumes": 0, "unpaid": []}
	for rw_any in (row.get("reward", []) as Array):
		var rw: Dictionary = rw_any
		var kind: = str(rw.get("type_name", ""))
		var data: Dictionary = rw.get("data", {})
		var qty: = int(data.get("qty", 0))
		match kind:
			"coins":
				out["coins"] = int(out["coins"]) + qty
			"bux":
				out["bux"] = int(out["bux"]) + qty
			"vip":
				(out["vips"] as Array).append(int(data.get("id", 0)))
			"random_costume":


				out["costumes"] = int(out["costumes"]) + maxi(1, qty)
			_:
				(out["unpaid"] as Array).append(kind)
	return out
