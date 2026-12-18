extends RefCounted
class_name BuildRules



























































const SENTINEL_FIDS: = [58, 59, 65534, 65535]









enum Type{FOOD = 0, SERVICE = 1, RECREATION = 2, RETAIL = 3, IMPERIAL = 4, RESIDENTIAL = 5}

var _costs: Array = []
var _times: Array = []
var _t_static: = 30.0
var _t_linear: = 30.0
var _t_square: = 0.0
var _floors: Array = []


func _init() -> void :
	var cost_rows: Variant = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/FloorCost.json"))
	if cost_rows is Array:
		var by_number: = {}
		for r in cost_rows:
			by_number[int(r.get("number", 0))] = int(r.get("cost", 0))
		for n in range(1, by_number.size() + 1):
			_costs.append(int(by_number.get(n, 0)))

	var c: Variant = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/Constants.json"))
	if c is Array and not (c as Array).is_empty():
		c = c[0]
	if c is Dictionary:
		_times = c.get("floorConstTimes", [])
		_t_static = float(c.get("floorConstructionTime_static", 30.0))
		_t_linear = float(c.get("floorConstructionTime_linear", 30.0))
		_t_square = float(c.get("floorConstructionTime_square", 0.0))

	var f: Variant = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/Floors.json"))
	if f is Array:
		_floors = f



func cost(n: int) -> int:
	if _costs.is_empty():
		return 0
	return int(_costs[clampi(n - 1, 0, _costs.size() - 1)])



func seconds(n: int) -> int:
	var minutes: = 0.0
	var size: int = _times.size()
	if size > 0 and n - 1 < size:
		minutes = float(_times[maxi(n - 1, 0)])
	else:
		var k: float = float(n - size)
		minutes = _t_static + k * _t_linear + k * k * _t_square

	return 1 if is_zero_approx(minutes) else int(minutes * 60.0)



static func fid_of(uid: String) -> int:
	return int(uid.substr(5)) if uid.begins_with("floor") else -1




static func uid_of(fid: int) -> String:
	return "floor%03d" % fid








static func is_limited(f: Dictionary) -> bool:
	return bool(f.get("limitedEdition", false))































func eligible(type: int, owned: Array, total: int) -> Array:
	var out: Array = []
	for f in _floors:
		var uid: = str(f.get("uid", ""))
		if int(f.get("type", -1)) != type:
			continue
		if fid_of(uid) in SENTINEL_FIDS:
			continue
		if is_limited(f):
			continue
		if uid in owned:
			continue
		if total < int(f.get("unlockTier", 0)):
			continue
		out.append(f)
	return out



func name_of(uid: String) -> String:
	for f in _floors:
		if str(f.get("uid", "")) == uid:
			return str(f.get("name", uid))
	return uid

















func by_type(type: int) -> Array:
	var out: Array = []
	for f in _floors:
		var uid: = str(f.get("uid", ""))
		if int(f.get("type", -1)) != type or fid_of(uid) in SENTINEL_FIDS:
			continue
		out.append(f)
	return out



static func art_path(uid: String) -> String:
	return "res://assets/floors/floor%d.json" % fid_of(uid)










func base_floor_cost(uid: String) -> int:
	for f in _floors:
		if str(f.get("uid", "")) == uid:
			return int(f.get("baseFloorCost", 1))
	return 1






















func album_cost(uid: String, levels: int) -> int:
	var base: = 1
	for f in _floors:
		if str(f.get("uid", "")) == uid:
			base = int(f.get("baseFloorCost", 1))
			break
	var b: int = int(cost(levels + 1) / 10000) * 10 + 10
	return maxi(1, int(float(base) + float(b) * (1.0 - float(levels) / 100.0)))











func blueprint_cost(f: Dictionary) -> int:
	if int(f.get("type", -1)) == 5:
		return int(f.get("level", 0)) / 100
	var total: = 0
	var prods: Array = f.get("product", []) as Array
	for i in 3:
		total += int((prods[i] as Dictionary).get("value", 0)) if i < prods.size() else 0
	return total / 3





static var _table: Array = []

static func _all() -> Array:
	if _table.is_empty():
		var rows: Variant = JSON.parse_string(
			FileAccess.get_file_as_string("res://data/Floors.json"))
		if rows is Array:
			_table = rows
	return _table















static func fids_of_type(type: int) -> Array:
	var out: Array = []
	for f in _all():
		if int(f.get("type", -1)) != type:
			continue
		var fid: = fid_of(str(f.get("uid", "")))
		if fid < 0 or fid in SENTINEL_FIDS:
			continue
		out.append(fid)
	return out




static func name_of_fid(fid: int) -> String:
	for f in _all():
		if fid_of(str(f.get("uid", ""))) == fid:
			return str(f.get("name", ""))
	return ""




static func type_of_fid(fid: int) -> int:
	for f in _all():
		if fid_of(str(f.get("uid", ""))) == fid:
			return int(f.get("type", -1))
	return -1



func pick(type: int, owned: Array, total: int) -> Dictionary:
	var pool: = eligible(type, owned, total)
	if pool.is_empty():
		return {}
	return pool[randi() % pool.size()]




const CATEGORIES: = [Type.FOOD, Type.SERVICE, Type.RECREATION, Type.RETAIL, 
	Type.RESIDENTIAL, Type.IMPERIAL]






func available_types(owned: Array, total: int, imperial: = false) -> Array:
	var out: Array = []
	for t in CATEGORIES:
		if t == Type.IMPERIAL and not imperial:
			continue
		if not eligible(t, owned, total).is_empty():
			out.append(t)
	return out
