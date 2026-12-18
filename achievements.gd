extends RefCounted
class_name Achievements






































const IDS: = [
	"CgkI7NzH94oDEAIQAQ", 
	"CgkI7NzH94oDEAIQAg", 
	"CgkI7NzH94oDEAIQAw", 
	"CgkI7NzH94oDEAIQBA", 
	"CgkI7NzH94oDEAIQBQ", 
	"CgkI7NzH94oDEAIQBg", 
	"CgkI7NzH94oDEAIQBw", 
	"CgkI7NzH94oDEAIQCA", 
	"CgkI7NzH94oDEAIQCQ", 
	"CgkI7NzH94oDEAIQCg", 
	"CgkI7NzH94oDEAIQCw", 
]

const EARNED: = 100
const REPORTED: = 1000


























static func earnable(_n: int) -> bool:
	return true












const PATH: = "user://achievements.json"

static var _state: Dictionary = {}
static var _loaded: = false


static func _ensure() -> void :
	if _loaded:
		return
	_loaded = true
	if not FileAccess.file_exists(PATH):
		return
	var f: = FileAccess.open(PATH, FileAccess.READ)
	if f == null:
		return
	var d: Variant = JSON.parse_string(f.get_as_text())
	if d is Dictionary:
		_state = d


static func _flush() -> void :


	var f: = FileAccess.open(PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(_state))



static func progress(n: int) -> int:
	_ensure()
	if n < 1 or n > IDS.size():
		return 0
	return int(_state.get(str(IDS[n - 1]), 0))








static func report(tower, n: int, pct: float, force: = false) -> void :
	_ensure()
	if n < 1 or n > IDS.size():
		return
	var key: = str(IDS[n - 1])
	var stored: int = int(_state.get(key, 0))
	if stored > EARNED and not force and pct >= 100.0:
		return
	if pct < 100.0:
		return



	if stored < EARNED and tower != null and is_instance_valid(tower):
		var name: String = tower.loc("kAchievement_%02d" % n, "")
		tower._notice(tower.loc("kAchievUnlockedTitle", "Got Achievement!"), 
			tower.loc("kAchievUnlocked", 
				"Congratulations! You've unlocked the\n%s\nachievement!") % name)











	if int(_state.get(key, 0)) == EARNED:
		return
	_state[key] = EARNED
	_flush()









static func check_floors(tower) -> void :
	var n: int = tower.level_count()
	report(tower, 1, (float(n) / 10.0) * 100.0)
	report(tower, 6, (float(n) / 50.0) * 100.0)



	var kinds: = {}
	for r in tower._floors:
		kinds[int((r as Dictionary)["logic"].floor_type)] = true
	var have: = 0
	for t in 6:
		if kinds.has(t):
			have += 1
	report(tower, 5, (float(have) / 6.0) * 100.0)



static func check_imperial(tower) -> void :
	var n: = 0
	for r in tower._floors:
		if (r as Dictionary)["logic"].is_imperial():
			n += 1
	report(tower, 2, float(n) * 100.0)



static func check_credits(tower) -> void :
	var c: = float(tower.coins)
	report(tower, 9, (c / 100000.0) * 100.0)
	report(tower, 10, (c / 500000.0) * 100.0)
	report(tower, 11, (c / 1000000.0) * 100.0)







static func check_dream_job(tower) -> void :
	var n: = 0
	for b_any in tower.bitizens.all:
		var b: BitizenInfo = b_any
		if b == null or b.work_floor <= BitizenInfo.NONE:
			continue



		var fi: int = tower.floor_at_row(int(b.work_floor))
		if fi < 0:
			continue
		var fid: int = BuildRules.fid_of(str((tower._floors[fi] as Dictionary).get("uid", "")))
		if b.in_dream_job(fid):
			n += 1
	report(tower, 7, float(n) * 100.0)










static func check_crafting(tower) -> void :
	var n: int = (tower._save.assignments_done as Array).size()
	report(tower, 8, (float(n) / 5.0) * 100.0)


static func check_rebel_hero(tower, spy_id: String) -> void :
	_ensure()
	var caught: Dictionary = _state.get("_spies", {})
	caught[spy_id] = true
	_state["_spies"] = caught
	_flush()
	report(tower, 3, 100.0)
	if caught.size() > 4:
		report(tower, 4, 100.0)
