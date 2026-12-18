extends RefCounted
class_name Holonet












































const PATH: = "res://data/holonet.json"




const MAX_ENTRIES: = 50


const FLOOR_CLOSED: = "holonet_floor_closed"
const FLOOR_STOCKED: = "holonet_floor_stocked"
const NEW_BITIZEN: = "holonet_new_bitizen"
const NEW_ROOMMATE: = "holonet_new_roommate"
const NEW_JOB_HIGH: = "holonet_new_job_high"
const NEW_JOB_LOW: = "holonet_new_job_low"
const NEW_PROD_FLOOR: = "holonet_new_prod_floor"
const BIRTHDAY: = "holonet_birthday"
const RANDOM: = "holonet_random"
const RIDER_REBEL: = "holonet_special_rider_rebel"
const RIDER_IMPERIAL: = "holonet_special_rider_imperial"




const CHANCE_KEYS: = {
	FLOOR_CLOSED: "floorClosedBitbookEntryChance", 
	FLOOR_STOCKED: "fullStockBitbookEntryChance", 
	NEW_JOB_HIGH: "newJobHighBitbookEntryChance", 
	NEW_JOB_LOW: "newJobLowBitbookEntryChance", 
	NEW_PROD_FLOOR: "newProdFloorBitbookEntryChance", 
	NEW_BITIZEN: "newResidentBitbookEntryChance", 
	NEW_ROOMMATE: "newRoomateBitbookEntryChance", 
	RANDOM: "randomBitbookEntryChance", 
}
















const JOB_HIGH_SKILL: = 5

static var _fams: Dictionary = {}


static func families() -> Dictionary:
	if _fams.is_empty():
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_fams = d if d is Dictionary else {}
	return _fams




static func line(family: String, rng: RandomNumberGenerator = null) -> String:
	var rows: Array = families().get(family, [])
	if rows.is_empty():
		return ""
	var i: int = rng.randi_range(0, rows.size() - 1) if rng != null else randi() % rows.size()
	return str(rows[i])










static func should_post(tower, family: String, rng: RandomNumberGenerator = null) -> bool:
	if not CHANCE_KEYS.has(family):
		return true
	var n: = int(tower._const(str(CHANCE_KEYS[family]), 0.0))
	if n <= 1:
		return true
	return (rng.randi_range(0, n - 1) if rng != null else randi() % n) == 1









static func text(family: String, subject: = "", rng: RandomNumberGenerator = null) -> String:
	var s: = line(family, rng)
	if s == "":
		return ""
	return s.replace("%1$s", subject).replace("%s", subject)



















static func time_string(seconds: float, tower: Node) -> String:
	if seconds < 0.0:
		return tower.loc("kDone", "Done")
	var minutes: int = int(seconds) / 60
	if minutes < 1441:
		if minutes < 61:
			if minutes == 0:
				return tower.loc("kTimeFormat_LessThan1Minute", "< 1m")
			return _fmt(tower.loc("kTimeFormat_Minutes", "%1$dm"), [minutes])
		if minutes % 60 == 0:
			return _fmt(tower.loc("kTimeFormat_Hours", "%1$dh"), [minutes / 60])
		return _fmt(tower.loc("kTimeFormat_HoursMinutes", "%1$dh, %2$dm"), 
			[minutes / 60, minutes % 60])
	var hours: int = (minutes / 60) % 24
	if hours != 0:
		return _fmt(tower.loc("kTimeFormat_DaysHours", "%1$dd, %2$dh"), [minutes / 1440, hours])
	return _fmt(tower.loc("kTimeFormat_Days", "%1$dd"), [minutes / 1440])




static func _fmt(pattern: String, args: Array) -> String:
	var out: = pattern
	for i in args.size():
		out = out.replace("%%%d$d" % (i + 1), str(args[i]))
		out = out.replace("%%%d$s" % (i + 1), str(args[i]))
	return out









static func likes_for(seed_value: int, text_body: String) -> int:
	return (seed_value + text_body.length()) % 10




static func entry(family: String, subject: String, who: BitizenInfo, 
		now: float, rng: RandomNumberGenerator = null) -> Dictionary:
	var body: = text(family, subject, rng)
	if body == "":
		return {}
	return {
		"kind": family, 
		"text": body, 
		"at": now, 





		"name": who.full_name() if who != null else "", 
		"seed": who.seed_value if who != null else 0, 
		"race": who.race if who != null else "human", 
		"female": who.female if who != null else false, 
		"costume": who.costume if who != null else "", 
	}
