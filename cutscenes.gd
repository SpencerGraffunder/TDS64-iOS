extends RefCounted
class_name Cutscenes

































const PATH: = "res://data/cutscenes.json"

static var _rows: Array = []


static func all() -> Array:
	if _rows.is_empty() and FileAccess.file_exists(PATH):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if d is Dictionary:
			_rows = (d as Dictionary).get("rows", [])
	return _rows





static func for_delivery(floor_uid: String, char_key: String) -> Dictionary:
	if floor_uid == "" or char_key == "":
		return {}
	for r_any in all():
		var r: Dictionary = r_any
		if str(r.get("floor", "")) != floor_uid:
			continue
		var chars: Array = r.get("chars", [])
		if chars.is_empty():
			continue
		if chars.has(char_key):
			return r
	return {}







static func triggerable() -> Array:
	var out: Array = []
	for r_any in all():
		var r: Dictionary = r_any
		if bool(r.get("has_art", false)) and str(r.get("floor", "")) != ""\
		and not (r.get("chars", []) as Array).is_empty():
			out.append(r)
	return out





static func album_order() -> Array:
	var rows: Array = all().duplicate()
	rows.sort_custom( func(a: Dictionary, b: Dictionary) -> bool:
		if int(a.get("sort", 0)) != int(b.get("sort", 0)):
			return int(a.get("sort", 0)) < int(b.get("sort", 0))
		return str(a.get("uid", "")) < str(b.get("uid", "")))
	return rows


static func by_name(scene: String) -> Dictionary:
	for r_any in all():
		if str((r_any as Dictionary).get("name", "")) == scene:
			return r_any
	return {}
