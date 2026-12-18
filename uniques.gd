extends RefCounted
class_name Uniques

























































const PATH: = "res://data/uniques.json"
const TIERS_PATH: = "res://data/UnlockTiers.json"

enum Kind{UNIQUE = 0, COSTUME = 1, RACE = 2, LE = 3}


const MIN_COST: = 1

static var _rows: Array = []
static var _bands: Array = []


static func all() -> Array:
	if _rows.is_empty():
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if d is Array:
			_rows = d
	return _rows



static func bands() -> Array:
	if _bands.is_empty():
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(TIERS_PATH))
		if d is Array:
			_bands = d
	return _bands





static func by_seed(seed: int) -> Dictionary:
	if seed <= 0:
		return {}
	for r_any in all():
		if int((r_any as Dictionary)["seed"]) == seed:
			return r_any
	return {}





static func by_key(key: String) -> Dictionary:
	for r_any in all():
		if str((r_any as Dictionary).get("key", "")) == key:
			return r_any
	return {}




static func band_for(levels: int) -> int:
	for b_any in bands():
		var b: Dictionary = b_any
		if levels >= int(b["lowerLevel"]) and levels <= int(b["upperLevel"]):
			return int(b["tiernumber"])
	return 0



static func unlock_chance(row: Dictionary, levels: int) -> float:
	var i: = band_for(levels)
	var tiers: Array = row.get("tiers", [])
	if i < 0 or i >= tiers.size():
		return 0.0
	return float(tiers[i])





static func text_key(row: Dictionary) -> String:
	var seed_v: = int(row.get("seed", 0))
	if seed_v > 0:
		return "album_text_%d" % seed_v
	return "album_text_%s" % str(row.get("key", ""))


static func is_unlockable(row: Dictionary, levels: int) -> bool:
	return unlock_chance(row, levels) > 0.0














































static func unlock_cost(row: Dictionary, levels: int) -> int:
	var n: = maxi(MIN_COST, int(row.get("riderCost", MIN_COST)))
	var tiers: Array = row.get("tiers", [])


	var shift: = 1 if int(row.get("kind", Kind.UNIQUE)) == Kind.RACE else 0
	for i in tiers.size():
		if float(tiers[i]) <= 0.0:
			continue
		for b_any in bands():
			var b: Dictionary = b_any
			if int(b["tiernumber"]) != i + shift:
				continue
			if int(b["upperLevel"]) > 0:
				n += int(b["upperLevel"]) - levels
			break
		break
	return maxi(MIN_COST, n)









static func is_limited(row: Dictionary) -> bool:
	return int(row.get("kind", Kind.UNIQUE)) == Kind.LE




static func is_owned(row: Dictionary, unlocked: Array, costumes: Dictionary, races: Array) -> bool:
	match int(row.get("kind", Kind.UNIQUE)):
		Kind.COSTUME:
			return costumes.has(str(row.get("costume", "")))
		Kind.RACE:
			return races.has(race_key(row))
		_:
			return unlocked.has(int(row["seed"]))










static func spy_heroes() -> Array:
	var out: Array = []
	for r_any in all():
		if bool((r_any as Dictionary).get("spy", false)):
			out.append(r_any)
	return out





















static func race_key(row: Dictionary) -> String:
	return str(row.get("art", ""))






static func race_row(atlas: String) -> Dictionary:
	if atlas == "":
		return {}
	for r_any in all():
		var r: Dictionary = r_any
		if int(r.get("kind", Kind.UNIQUE)) == Kind.RACE and race_key(r) == atlas:
			return r
	return {}











static func can_own(row: Dictionary) -> bool:
	match int(row.get("kind", Kind.UNIQUE)):
		Kind.COSTUME:
			return str(row.get("costume", "")) != ""
		Kind.RACE:
			return race_key(row) != ""
		_:
			return int(row.get("seed", 0)) != 0










static func grant(row: Dictionary, unlocked: Array, costumes: Dictionary, races: Array) -> bool:
	if not can_own(row) or is_owned(row, unlocked, costumes, races):
		return false
	match int(row.get("kind", Kind.UNIQUE)):
		Kind.COSTUME:
			Costumes.add(costumes, str(row.get("costume", "")), 1)
		Kind.RACE:
			races.append(race_key(row))
		_:
			unlocked.append(int(row["seed"]))
	return true




static func owned_rows(unlocked: Array, costumes: Dictionary, races: Array) -> Array:
	var out: Array = []
	for r_any in all():
		var r: Dictionary = r_any
		if bool(r.get("active", true)) and is_owned(r, unlocked, costumes, races):
			out.append(r)
	return out




static func pick_owned(unlocked: Array, costumes: Dictionary, races: Array, in_use: Array, 
		rng: RandomNumberGenerator = null) -> Dictionary:
	var pool: Array = []
	for r_any in owned_rows(unlocked, costumes, races):
		if not is_in_use(r_any, in_use):
			pool.append(r_any)
	if pool.is_empty():
		return {}
	var i: int = rng.randi_range(0, pool.size() - 1) if rng != null else randi() % pool.size()
	return pool[i]




static func is_in_use(row: Dictionary, in_use: Array) -> bool:
	if in_use.has(int(row["seed"])):
		return true
	var g: = str(row.get("group", ""))
	if g == "":
		return false
	for s in in_use:
		var other: = by_seed(int(s))
		if not other.is_empty() and str(other.get("group", "")) == g:
			return true
	return false





static func unlockable_rows(unlocked: Array, costumes: Dictionary, races: Array, levels: int, 
		any_kind: = false) -> Array:
	var out: Array = []
	for r_any in all():
		var r: Dictionary = r_any
		if not bool(r.get("active", true)):
			continue
		if is_owned(r, unlocked, costumes, races):
			continue
		if not is_unlockable(r, levels):
			continue
		if not any_kind and int(r.get("kind", Kind.UNIQUE)) != Kind.UNIQUE:
			continue
		out.append(r)
	return out














const SHOP_NEVER: = [60, 62]
























static func has_shown_name(row: Dictionary, tower: Node) -> bool:
	var sd: = int(row.get("seed", 0))
	if sd == 0:
		return true
	if tower == null:
		return true
	var k: = "special_bit_name_%d" % sd
	return str(tower.loc(k, "")) not in ["", k]











static func post_name(row: Dictionary, tower: Node) -> String:
	var sd: = int(row.get("seed", 0))
	if tower != null and sd > 0:
		for k in ["special_bit_short_name_%d" % sd, "special_bit_name_%d" % sd]:
			var v: = str(tower.loc(k, ""))
			if v not in ["", k, "???"]:
				return v
	return str(row.get("name", ""))



















static func purchasable_rows(unlocked: Array, costumes: Dictionary, races: Array) -> Array:
	var out: Array = []
	for r_any in all():
		var r: Dictionary = r_any
		if not bool(r.get("active", true)):
			continue
		if is_owned(r, unlocked, costumes, races):
			continue
		out.append(r)
	return out








static func pick_unlockable(unlocked: Array, costumes: Dictionary, races: Array, levels: int, 
		rng: RandomNumberGenerator = null, any_kind: = false) -> Dictionary:
	var pool: = unlockable_rows(unlocked, costumes, races, levels, any_kind)
	if pool.is_empty():
		return {}
	var total: = 0.0
	for r in pool:
		total += unlock_chance(r, levels)
	var span: = maxi(0, int(total * 1000.0))
	var roll: float = float(rng.randi_range(0, span) if rng != null else randi() % (span + 1)) / 1000.0
	for r in pool:
		var c: = unlock_chance(r, levels)
		if roll <= c:
			return r
		roll -= c
	return {}





static func scene_path(row: Dictionary) -> String:
	if str(row.get("art_kind", "")) != "bitizen":
		return ""
	return "res://assets/bitizens/%s.tscn" % str(row.get("art", ""))












static func in_album(row: Dictionary) -> bool:
	if int(row.get("seed", 0)) == 0:
		return true
	var k: = int(row.get("kind", Kind.UNIQUE))
	return k == Kind.UNIQUE or k == Kind.LE


static func album_order() -> Array:
	var out: Array = []
	for r in all():
		if in_album(r):
			out.append(r)
	out.sort_custom( func(a, b) -> bool:
		if int(a.get("sort", 0)) != int(b.get("sort", 0)):
			return int(a.get("sort", 0)) < int(b.get("sort", 0))
		return str(a["name"]) < str(b["name"]))
	return out
