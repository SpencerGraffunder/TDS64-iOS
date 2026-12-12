extends RefCounted
class_name RaceTable

















































const PATH: = "res://data/races.json"


const FALLBACK: = "human"


const MAX_IDX: = 19

static var _rows: Array = []


static func all() -> Array:
	if _rows.is_empty():
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if d is Dictionary:
			_rows = (d as Dictionary).get("races", [])
	return _rows




static func pool_for(levels: int) -> Array:
	var idx: = clampi(Uniques.band_for(levels - 1) - 1, 0, MAX_IDX)
	var out: Array = []
	for r_any in all():
		var r: Dictionary = r_any



		if not bool(r.get("has_art", false)):
			continue
		var tiers: Array = r.get("tiers", [])
		if idx >= tiers.size():
			continue
		var w: = int(float(tiers[idx]))
		if w <= 0:
			continue
		out.append({"atlas": str(r.get("atlas", "")), "weight": w})
	return out



static func spawn_atlas(levels: int, rng: RandomNumberGenerator = null) -> String:
	var pool: = pool_for(levels)
	var roll: int = rng.randi_range(0, 100) if rng != null else randi_range(0, 100)
	for e_any in pool:
		var e: Dictionary = e_any
		if roll <= int(e["weight"]):
			return str(e["atlas"])
		roll -= int(e["weight"])
	return FALLBACK
