extends RefCounted
class_name GameEvent
























const PATH: = "res://data/events.json"

static var _data: Dictionary = {}


static func _load() -> Dictionary:
	if _data.is_empty():
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if d is Dictionary:
			_data = (d as Dictionary).get("events", {})
	return _data


static func all() -> Dictionary:
	return _load()


static func get_event(uid: String) -> Dictionary:
	return (_load().get(uid, {}) as Dictionary)



static func tiers(uid: String) -> Array:
	return (get_event(uid).get("tiers", []) as Array)




static func next_tier(uid: String, collected: Array) -> Dictionary:
	for t_any in tiers(uid):
		var t: Dictionary = t_any
		if not collected.has(str(t.get("uid", ""))):
			return t
	return {}



static func reward_ready(uid: String, progress: int, collected: Array) -> bool:
	var t: = next_tier(uid, collected)
	return not t.is_empty() and progress >= int(t.get("requirement", 0))



static func on_bonus(uid: String, collected: Array) -> bool:
	return next_tier(uid, collected).is_empty() and get_event(uid).get("bonus") != null



static func bonus_reward(uid: String) -> Array:
	var b: Variant = get_event(uid).get("bonus")
	return ((b as Dictionary).get("reward", []) as Array) if b is Dictionary else []




static func collect(uid: String, progress: int, collected: Array) -> Array:
	if not reward_ready(uid, progress, collected):
		return []
	var t: = next_tier(uid, collected)
	collected.append(str(t.get("uid", "")))
	return (t.get("reward", []) as Array)





static func next_requirement(uid: String, collected: Array) -> int:
	var t: = next_tier(uid, collected)
	return int(t.get("requirement", 0)) if not t.is_empty() else -1




















static func reward_amount(uid: String, minutes: float) -> int:
	var ev: = get_event(uid)
	if not bool(ev.get("crafting", false)):
		return 0
	var v: float = float(ev.get("static", 0.0)) + minutes * float(ev.get("mult", 0.0))\
	+ pow(maxf(minutes, 0.0), float(ev.get("exp", 0.0)))
	return maxi(1, int(v))





















static func in_window(uid: String, dt: Dictionary) -> bool:
	var ev: = get_event(uid)
	if ev.is_empty():
		return false
	var s: = str(ev.get("start", ""))
	var e: = str(ev.get("end", ""))
	if s == "" or e == "":
		return false
	if not bool(ev.get("annual", false)):
		var now_s: = "%04d-%02d-%02d %02d:%02d:%02d" % [int(dt.get("year", 0)), 
			int(dt.get("month", 0)), int(dt.get("day", 0)), int(dt.get("hour", 0)), 
			int(dt.get("minute", 0)), int(dt.get("second", 0))]
		return s <= now_s and now_s <= e


	var a: = _md(s.substr(5, 2), s.substr(8, 2))
	var b: = _md(e.substr(5, 2), e.substr(8, 2))
	var n: = int(dt.get("month", 0)) * 100 + int(dt.get("day", 0))



	return (a <= n and n <= b) if a <= b else (n >= a or n <= b)


static func _md(mm: String, dd: String) -> int:
	return int(mm) * 100 + int(dd)




static func active_at(dt: Dictionary) -> String:
	var keys: Array = _load().keys()
	keys.sort()
	for uid in keys:
		if in_window(str(uid), dt):
			return str(uid)
	return ""







static func end_unix(uid: String, dt: Dictionary) -> int:
	var ev: = get_event(uid)
	var e: = str(ev.get("end", ""))
	if e == "":
		return 0
	if not bool(ev.get("annual", false)):
		return int(Time.get_unix_time_from_datetime_string(e))
	var year: = int(dt.get("year", 0))
	var a: = _md(str(ev.get("start", "")).substr(5, 2), str(ev.get("start", "")).substr(8, 2))
	var b: = _md(e.substr(5, 2), e.substr(8, 2))
	var n: = int(dt.get("month", 0)) * 100 + int(dt.get("day", 0))
	if a > b and n >= a:
		year += 1
	return int(Time.get_unix_time_from_datetime_string("%04d%s" % [year, e.substr(4)]))













static func days_left(uid: String) -> int:
	var t: int = end_unix(uid, now())
	if t <= 0:
		return -1
	var days: int = int(floor(float(t - now_unix()) / 86400.0))
	return days if days >= 0 else -1

















static func days_elapsed(uid: String, dt: Dictionary) -> int:
	if not in_window(uid, dt):
		return -1
	var start_s: = occurrence_start(uid, dt)
	if start_s == "":
		return -1
	var t0: = int(Time.get_unix_time_from_datetime_string(start_s))
	var t1: = int(Time.get_unix_time_from_datetime_string(stamp(dt)))
	return maxi(0, int(floor(float(t1 - t0) / 86400.0)))






static func occurrence_start(uid: String, dt: Dictionary) -> String:
	var ev: = get_event(uid)
	var s: = str(ev.get("start", ""))
	if s == "":
		return ""
	var start_s: = s
	if bool(ev.get("annual", false)):




		var year: = int(dt.get("year", 0))
		var a: = _md(s.substr(5, 2), s.substr(8, 2))
		var b: = _md(str(ev.get("end", "")).substr(5, 2), str(ev.get("end", "")).substr(8, 2))
		var n: = int(dt.get("month", 0)) * 100 + int(dt.get("day", 0))
		if a > b and n < a:
			year -= 1
		start_s = "%04d%s" % [year, s.substr(4)]
	return start_s





static func summon_cost(uid: String) -> int:
	return int(get_event(uid).get("summon_cost", 0))






























static var _now: Dictionary = {}








static func set_now(dt: Dictionary) -> void :
	_now = dt.duplicate() if not dt.is_empty() else {}


static func clear_now() -> void :
	_now = {}



static func travelling() -> bool:
	return not _now.is_empty()






static func now() -> Dictionary:
	return _now.duplicate() if not _now.is_empty() else Time.get_datetime_dict_from_system()




























static func now_unix() -> int:
	return int(Time.get_unix_time_from_datetime_string(stamp(now())))




static func stamp(dt: Dictionary) -> String:
	return "%04d-%02d-%02dT%02d:%02d:%02d" % [int(dt.get("year", 0)), int(dt.get("month", 0)), 
		int(dt.get("day", 0)), int(dt.get("hour", 0)), int(dt.get("minute", 0)), 
		int(dt.get("second", 0))]



























static func parse_date(s: String) -> Dictionary:
	var txt: = s.strip_edges()
	if txt == "":
		return {}

	var time_part: = ""
	for sep in ["T", "t", " "]:
		var i: = txt.find(sep)
		if i > 0:
			time_part = txt.substr(i + 1).strip_edges()
			txt = txt.substr(0, i)
			break
	var d: = txt.split("-")
	if d.size() != 3:
		return {}
	for f in d:
		if f == "" or not f.is_valid_int():
			return {}
	var out: = {"year": int(d[0]), "month": int(d[1]), "day": int(d[2]), 
		"hour": 12, "minute": 0, "second": 0}
	if int(out["month"]) < 1 or int(out["month"]) > 12:
		return {}
	if int(out["day"]) < 1 or int(out["day"]) > 31:
		return {}
	if int(out["year"]) < 1970 or int(out["year"]) > 9999:
		return {}
	if time_part != "":
		var t: = time_part.split(":")
		if t.size() < 2 or t.size() > 3:
			return {}
		for f in t:
			if f == "" or not f.is_valid_int():
				return {}
		out["hour"] = int(t[0])
		out["minute"] = int(t[1])
		out["second"] = int(t[2]) if t.size() == 3 else 0
		if int(out["hour"]) > 23 or int(out["minute"]) > 59 or int(out["second"]) > 59:
			return {}
	return out
