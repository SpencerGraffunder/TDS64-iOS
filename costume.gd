extends RefCounted
class_name Costumes

























































const PATH: = "res://data/costumes.json"










const WEARABLE_BY: = ["human"]

static var _rows: Array = []


static func all() -> Array:
	if _rows.is_empty():
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if d is Array:
			_rows = d
	return _rows


static func by_key(key: String) -> Dictionary:
	for r_any in all():
		if str((r_any as Dictionary)["key"]) == key:
			return r_any
	return {}


static func name_of(key: String) -> String:
	var r: = by_key(key)
	return str(r.get("name", key)) if not r.is_empty() else key


static func can_wear(race: String) -> bool:
	return WEARABLE_BY.has(race)







static func cost_of(key: String) -> int:
	var r: = by_key(key)
	return maxi(1, int(r.get("bux", 1))) if not r.is_empty() else 1





static func available() -> Array:
	var out: Array = []
	for r_any in all():
		if bool((r_any as Dictionary).get("active", true)):
			out.append(r_any)
	return out






static func random_any(rng: RandomNumberGenerator = null) -> String:
	var pool: = available()
	if pool.is_empty():
		return ""
	var i: int = rng.randi_range(0, pool.size() - 1) if rng != null\
	else randi_range(0, pool.size() - 1)
	return str((pool[i] as Dictionary)["key"])








static func count_of(bag: Dictionary, key: String) -> int:
	return int(bag.get(key, 0))





static func is_unlocked(bag: Dictionary, key: String) -> bool:
	return bag.has(key)



static func add(bag: Dictionary, key: String, n: = 1) -> void :
	if key == "":
		return
	bag[key] = int(bag.get(key, 0)) + n




static func take(bag: Dictionary, key: String) -> bool:
	if key == "" or not bag.has(key) or int(bag[key]) == 0:
		return false
	bag[key] = int(bag[key]) - 1
	return true







static func dress(bag: Dictionary, who: BitizenInfo, key: String) -> bool:
	if key != "" and not take(bag, key):
		return false
	if who.costume != "":
		add(bag, who.costume, 1)
	who.costume = key
	return true



static func wearable_for(race: String) -> Array:
	return available() if can_wear(race) else []
