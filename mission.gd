extends RefCounted
class_name MissionTable














































const PATH: = "res://data/missions.json"


const NAMES: = {
	"buildLevels": "Build Levels", 
	"dreamJob": "Dreamers", 
	"evict": "Eviction Notice", 
	"maxLevelSkill": "Elite Skills", 
	"moveLevels": "Moving Time", 
	"openAlbum": "Collect it All", 
	"openBank": "Visit the Bank", 
	"openBit": "A Growing Empire", 
	"openHolonet": "Surfing the Holonet", 
	"openLevels": "The Next Level", 
	"openStore": "Business as Usual", 
	"population": "More Bitizens!", 
	"restock": "Believe in your Shelves", 
	"spies": "I Spy", 
	"stocked": "Stock Up", 
	"upgradeLevels": "Get Upgraded", 
	"vips": "VIPs", 
	"waldo": "Find the Bitizen", 
}


const DESCS: = {
	"buildLevels": "According to my design, you must build %d %s level(s)!", 
	"dreamJob": "Give %d bitizen(s) their dream job.", 
	"evict": "Give in to your anger and evict %d bitizen(s) for no reason!", 
	"maxLevelSkill": "I require great skills! Fill a business with skill 9 workers.", 
	"moveLevels": "Move %d level(s).", 
	"openAlbum": "I wish to see our collection. Visit the Album.", 
	"openBank": "Open the Get Imperial Bux screen in the Menu.", 
	"openBit": "View the bitizens screen in the Menu.", 
	"openHolonet": "We can monitor bitizen activity. Visit the Holonet in the Menu and report back to me.", 
	"openLevels": "Report to me with the Levels we've collected in the Album!", 
	"openStore": "You may now take a shopping break. Visit the Store.", 
	"population": "Have %d bitizen(s) move in.", 
	"restock": "We must continue to earn! Stock %d more product(s).", 
	"spies": "Curse these Rebel Spies! Bring me %d of them!", 
	"stocked": "I demand all products stocked on %d level(s).", 
	"upgradeLevels": "Upgrade levels %d times, and feel the power surge within!", 
	"vips": "Make use of %d VIP(s).", 
	"waldo": "Working for tips is acceptable. Find %d bitizen(s).", 
}


const CATEGORY_WORDS: = {
	"food": "FOOD", 
	"service": "SERVICE", 
	"recreation": "RECREATION", 
	"retail": "RETAIL", 
	"residential": "RESIDENTIAL", 
	"imperial": "IMPERIAL", 
	"creative": "CREATIVE", 
	"any": "more of any", 
}


const CATEGORY_TYPES: = {
	"food": 0, "service": 1, "recreation": 2, "retail": 3, "imperial": 4, "residential": 5, 
}










const SUPPORTED: = ["restock", "buildLevels", "stocked", "upgradeLevels", "evict", "population", 
	"vips", "maxLevelSkill", "moveLevels", "openBank", "waldo", "unlockUnique", "openAlbum", "openLevels", "openHolonet", "openBit", "openStore", "spies", "dreamJob"]








const COUNTED: = ["restock", "buildLevels", "upgradeLevels", "evict", "vips", "moveLevels", 
	"openBank", "waldo", "unlockUnique", "openAlbum", "openLevels", "openHolonet", "openBit", "openStore", "spies", "dreamJob"]

static var _rows: Array = []


static func all() -> Array:
	if _rows.is_empty():
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if d is Array:
			_rows = d
		elif d is Dictionary and (d as Dictionary).has("missions"):
			_rows = (d as Dictionary)["missions"]
	return _rows


static func type_of(row: Dictionary) -> String:
	return str(row.get("type", ""))


static func uid_of(row: Dictionary) -> String:
	return str(row.get("uid", ""))



static func target(row: Dictionary) -> int:
	return maxi(1, int(row.get("x", 1)))



static func category(row: Dictionary) -> int:
	return int(CATEGORY_TYPES.get(str(row.get("y", "any")), -1))


static func is_supported(row: Dictionary) -> bool:
	return SUPPORTED.has(type_of(row))


static func is_counted(row: Dictionary) -> bool:
	return COUNTED.has(type_of(row))


static func name_of(row: Dictionary) -> String:
	return str(NAMES.get(type_of(row), type_of(row))).to_upper()



static func describe(row: Dictionary) -> String:
	var t: = type_of(row)
	var fmt: = str(DESCS.get(t, t))
	if t == "buildLevels":
		return fmt % [target(row), str(CATEGORY_WORDS.get(str(row.get("y", "any")), "more of any"))]
	if fmt.contains("%d"):
		return fmt % target(row)
	return fmt



static func static_count() -> int:
	return all().size()



static func is_repeat(idx: int) -> bool:
	return idx >= static_count()



static func row_at(idx: int) -> Dictionary:
	var rows: = all()
	var i: int = idx - static_count() if is_repeat(idx) else idx
	return rows[i] if i >= 0 and i < rows.size() else {}





















static func is_valid(row: Dictionary, tower = null) -> bool:
	if tower == null:
		return true
	if tower.tutorial != null and tower.tutorial.active():
		return true
	if type_of(row) != "buildLevels":
		return true
	var cat: int = category(row)
	var avail: Array = tower._rules.available_types(tower._owned_uids(), tower.level_count(), 
		tower._imperial_unlocked())


	return not avail.is_empty() if cat < 0 else avail.has(cat)





static func next_index(from: int, tower = null) -> int:
	var rows: = all()
	for i in range(maxi(0, from), rows.size()):
		if is_supported(rows[i]) and is_valid(rows[i], tower):
			return i
	return -1





static func next_after(current: int, tower = null) -> int:
	var count: = static_count()
	if current < count - 1:
		var n: = next_index(current + 1, tower)
		if n >= 0:
			return n


	var pool: = repeat_pool(tower)
	if pool.is_empty():
		return -1
	return count + int(pool[randi() % pool.size()])




static func repeat_pool(tower = null) -> Array:
	var rows: = all()
	var out: Array = []
	for i in rows.size():
		var r: Dictionary = rows[i]
		if bool(r.get("unique", false)):
			continue
		if is_supported(r) and is_valid(r, tower):
			out.append(i)
	return out



static func skipped(from: int) -> Array:
	var out: Array = []
	var rows: = all()
	for i in range(maxi(0, from), rows.size()):
		if is_supported(rows[i]):
			break
		out.append(rows[i])
	return out
