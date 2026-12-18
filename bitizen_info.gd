extends RefCounted
class_name BitizenInfo



















const NONE: = -1

var seed_value: = 0


var vseed: = 0
var first_name: = ""
var last_name: = ""
var race: = "human"
var female: = false

var home_floor: = NONE

var work_floor: = NONE


var dream_floor: = -1
var dreamed: = false
var costume: = ""
var template_type: = 0



var sprite: = ""




















const NAMES_PATH: = "res://data/names.json"
static var _names: Dictionary = {}


static func name_lists() -> Dictionary:
	if _names.is_empty():
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(NAMES_PATH))
		_names = d if d is Dictionary else {}
	return _names











func given_name() -> String:
	if first_name != "":
		return first_name
	return full_name().split(" ")[0]


func full_name() -> String:
	if first_name != "" or last_name != "":
		return ("%s %s" % [first_name, last_name]).strip_edges()
	var lists: = name_lists()
	var firsts: Array = lists.get("female" if female else "male", [])
	var lasts: Array = lists.get("last", [])
	if firsts.is_empty() or lasts.is_empty():
		return "Bitizen %04d" % (seed_value % 10000)


	var r: = Rand48.new()
	r.seed48(seed_value)
	var a: int = r.lrand48() % firsts.size()
	var b: int = r.lrand48() % lasts.size()
	return "%s %s" % [firsts[a], lasts[b]]










func in_dream_job(work_floor_id: int) -> bool:
	if work_floor <= NONE:
		return false
	return dream_floor >= 0 and dream_floor == work_floor_id





























func assign_dream_floor() -> void :
	if dream_floor > -1:
		return
	var skills: Array[int] = []
	for c in 4:
		skills.append(Rand48.skill_for(seed_value, c))
	var best: = 0
	for s in skills:
		best = maxi(best, s)
	var tied: Array[int] = []
	for c in 4:
		if skills[c] >= best:
			tied.append(c)
	var r: = Rand48.new()
	r.seed48(seed_value)
	var cat: int = tied[r.lrand48() % tied.size()]
	var pool: = BuildRules.fids_of_type(cat)
	if pool.is_empty():
		return
	dream_floor = int(pool[randi() % pool.size()])






func to_dict(resolve: = Callable()) -> Dictionary:
	var home_uid: = ""
	var work_uid: = ""
	if resolve.is_valid():
		home_uid = str(resolve.call(home_floor))
		work_uid = str(resolve.call(work_floor))
	return {
		"seed": seed_value, 
		"vseed": vseed, 
		"first": first_name, 
		"last": last_name, 
		"race": race, 
		"female": female, 
		"home_uid": home_uid, 
		"work_uid": work_uid, 
		"dream": dream_floor, 
		"dreamed": dreamed, 
		"costume": costume, 
		"template": template_type, 
		"sprite": sprite, 
	}



static func from_dict(d: Dictionary, resolve: = Callable()) -> BitizenInfo:
	var b: = BitizenInfo.new()
	b.seed_value = int(d.get("seed", 0))
	b.vseed = int(d.get("vseed", 0))
	b.first_name = str(d.get("first", ""))
	b.last_name = str(d.get("last", ""))
	b.race = str(d.get("race", "human"))
	b.female = bool(d.get("female", false))
	if resolve.is_valid():
		b.home_floor = int(resolve.call(str(d.get("home_uid", ""))))
		b.work_floor = int(resolve.call(str(d.get("work_uid", ""))))
	else:
		b.home_floor = int(d.get("home", NONE))
		b.work_floor = int(d.get("work", NONE))
	b.dream_floor = int(d.get("dream", -1))
	b.dreamed = bool(d.get("dreamed", false))
	b.costume = str(d.get("costume", ""))
	b.template_type = int(d.get("template", 0))
	b.sprite = str(d.get("sprite", ""))
	return b
















func visual_seed() -> int:
	return vseed if vseed != 0 else seed_value


func to_worker() -> Dictionary:





	return {"name": sprite, "race": race, "seed": seed_value, "vseed": visual_seed(), 
		"female": female, "costume": costume}
