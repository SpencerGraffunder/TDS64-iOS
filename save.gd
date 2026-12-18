extends RefCounted
class_name SaveGame



















const PATH: = "user://tds_save.json"




















const VERSION: = 29



const LEGACY_TIME_SCALE: = 60.0

const EDITION_LEGACY: = "legacy"
const EDITION_EXTENDED: = "extended"
const EDITION: = EDITION_LEGACY




const PLAYER_START_BUX: = 10






static var path: = PATH




static func candidate_path() -> String: return path + ".new"
static func backup_path() -> String: return path + ".bak"





static func rejected_path() -> String: return path + ".bad"




static var last_save_error: = ""


static var last_load_recovered: = false


static var last_save_bytes: = 0




static var consecutive_failures: = 0


static var last_load_error: = ""















static var _migrating: = false


static var migration_failed: = false















static var force_migration_aborts: = 0








var read_only: = false




var read_only_reason: = ""












static var frozen: = false

var version: = VERSION
var revision: = 0
var updated_at: = ""













var edition: = EDITION_LEGACY









var last_seen: = 0.0





var last_bday_check: = 0
var coins: = 0

var bux: = PLAYER_START_BUX








var bitizens: Array = []



var elevator_tier: = 0












var costumes: Dictionary = {}








var unlocked: Array = []


var races: Array = []



var holonet: Array = []







var cutscenes: Array = []



var holonet_badge: = 0












var album_tab: = 0
var album_filter: = 0



var bit_sort_mode: = 0





var seen_droid_launch: = false



var seen_special_rider: = false


var simple_msgs: Dictionary = {}








var cargo: Array = []







var droids: Array = [{}, {}, {}]





var droids_rescan_at: = 0.0




var seen_cargo_help: = false


var seen_stories: Array = []





var bronze_window_at: = 0.0
var bronze_runs: = 0











var fb_invites: = 0





var mission: = 0
var mission_progress: = 0
var missions_done: Array = []





var vips: Array = []





var deck: Array = []












var deck_catchup: = 0














var assignment: = ""
var assignments: Array = ["", "", ""]
var assign_ready: Array = [0.0, 0.0, 0.0]
var assignments_done: Array = []





















var decor_floors: Array = []
var decor_collected: Array = []
var decor_free: = false












var decor_event: = ""







var decor_seen_help: = false






































var event_history: Dictionary = {}






var col_amount: = 0
var col_collected: Array = []











var col_event: = ""










var assign_note: = false



var assign_tab: = 0






















var tutorial_step: = 0
var tutorial_version: = "1.0.0"









var tip: = 0



var crafting: = {}
var floors: = {}









var rider: = {}






var built: Array = []








var building: Array = []














static func _url_wants_reset() -> bool:
	if not OS.has_feature("web"):
		return false
	var v: Variant = JavaScriptBridge.eval("location.search || ''", true)
	return str(v).findn("reset") >= 0










static func _preserve_rejected(why: String) -> void :
	last_load_error = why
	if not FileAccess.file_exists(path):
		return
	var dir: = DirAccess.open(path.get_base_dir())
	if dir == null:
		return
	if dir.copy(path, rejected_path()) == OK:
		push_warning("save: kept the rejected document at %s (%s)" % [rejected_path(), why])





static func pretest_path() -> String: return path + ".pretest"
















static func plant_bad_save(kind: = "truncated") -> String:
	var dir: = DirAccess.open(path.get_base_dir())
	if dir == null:
		return ""
	var live: Variant = _read_document(path)
	if live != null:
		dir.copy(path, pretest_path())
	match kind:
		"newer":


			var doc: Dictionary = live if live != null else {"coins": 4321, "floors": {}}
			doc["version"] = VERSION + 1
			var g: = FileAccess.open(path, FileAccess.WRITE)
			if g == null: return ""
			g.store_string(JSON.stringify(doc, "  "));g.close()
			return "a document claiming version %d" % (VERSION + 1)
		"migration":









			var mig: Dictionary = live if live != null else {"coins": 987654}
			mig["version"] = 21
			mig["bitizens"] = ["this row should be a dictionary"]
			var m: = FileAccess.open(path, FileAccess.WRITE)
			if m == null: return ""
			m.store_string(JSON.stringify(mig, "  "));m.close()
			return "a v21 document whose migration cannot finish"
		"garbage":
			var h: = FileAccess.open(path, FileAccess.WRITE)
			if h == null: return ""
			h.store_string("{\"coins\": 12");h.close()
			return "half a document"
		_:
			var f2: = FileAccess.open(path, FileAccess.WRITE)
			if f2 == null: return ""
			f2.store_string("");f2.close()
			return "an empty file"




static func restore_pretest() -> bool:
	if _read_document(pretest_path()) == null:
		return false
	var dir: = DirAccess.open(path.get_base_dir())
	if dir == null:
		return false
	return dir.copy(pretest_path(), path) == OK






















static func diagnostics_notable() -> bool:
	return last_save_error != "" or last_load_recovered or last_load_error != ""\
	or FileAccess.file_exists(rejected_path())


static func diagnostics() -> String:
	var bits: Array[String] = []
	if last_save_error != "":


		if consecutive_failures > 1:
			bits.append("save FAILED x%d: %s" % [consecutive_failures, last_save_error])
		else:
			bits.append("save FAILED: " + last_save_error)
	elif last_save_bytes == 0:


		bits.append("no save yet this session")
	else:
		bits.append("save %d B" % last_save_bytes)
	if last_load_recovered:
		bits.append("loaded from backup")
	elif last_load_error != "":
		bits.append("load: " + last_load_error)
	else:
		bits.append("load ok")
	if FileAccess.file_exists(backup_path()):
		bits.append("backup kept")
	if FileAccess.file_exists(rejected_path()):
		bits.append("rejected copy kept")


	var storage: = WebStorage.describe(WebStorage.snapshot())
	if storage != "":
		bits.append(storage)
	return " · ".join(bits)


static func _read_document(p: String) -> Variant:
	if not FileAccess.file_exists(p):
		return null
	var txt: = FileAccess.get_file_as_string(p)
	if txt.is_empty():
		return null





	var j: = JSON.new()
	if j.parse(txt) != OK:
		return null
	return j.data if j.data is Dictionary else null


static func load_or_new() -> SaveGame:

	frozen = false
	var s: = SaveGame.new()
	if _url_wants_reset():
		print("save: ?reset in the URL — starting a fresh save, the stored one is untouched")
		return s
	last_load_recovered = false












	last_load_error = ""
	var d: Variant = _read_document(path)
	if d is Dictionary:





		if int(d.get("version", 0)) > VERSION:
			_preserve_rejected("version %d is newer than this build's %d"
				%[int(d.get("version", 0)), VERSION])










			s.read_only = true
			s.read_only_reason = "newer"
			return s._from_dict(d)




		migration_failed = false
		var loaded: SaveGame = s._from_dict(d)
		if not migration_failed:
			return loaded
		_preserve_rejected("the migration from version %d did not finish"
			%int(d.get("version", 0)))




		var fallback: Variant = _read_document(backup_path())
		if fallback is Dictionary and int((fallback as Dictionary).get("version", 0)) <= VERSION:
			var s_b: = SaveGame.new()
			migration_failed = false
			var recovered: SaveGame = s_b._from_dict(fallback as Dictionary)
			if not migration_failed:
				last_load_recovered = true
				push_warning("save: %s could not be migrated; recovered from %s"
					%[path, backup_path()])
				return recovered



		var s_locked: = SaveGame.new()
		s_locked.read_only = true
		s_locked.read_only_reason = "migration"
		last_load_error = "the saved tower could not be upgraded to this version"
		return s_locked
	var had_live: = FileAccess.file_exists(path)
	if had_live:
		_preserve_rejected("the live document did not parse")





	var b: Variant = _read_document(backup_path()) if had_live else null
	if b is Dictionary:
		last_load_recovered = true



		push_warning("save: %s was unreadable; recovered from %s"
			%[path, backup_path()])
		return s._from_dict(b)
	if had_live:





		push_warning("save is unreadable and the backup is too; starting fresh")
		last_load_error = "neither the live document nor the backup could be read"
	return s


func _from_dict(d: Dictionary) -> SaveGame:
	var v: = int(d.get("version", 0))
	if v > VERSION:


		push_warning("save version %d is newer than this build (%d); not loading" % [v, VERSION])
		return self
	if v < VERSION:
		var out: Dictionary = _migrate(d, v)
		if _migrating:




			_migrating = false
			migration_failed = true
			push_warning("save: the migration from version %d did not finish; "
				%v + "the document has NOT been loaded")
			return self
		d = out
	version = VERSION
	revision = int(d.get("revision", 0))
	updated_at = str(d.get("updated_at", ""))
	edition = str(d.get("edition", EDITION_LEGACY))
	last_seen = float(d.get("last_seen", 0.0))
	last_bday_check = int(d.get("last_bday_check", 0))
	coins = int(d.get("coins", 0))
	bux = int(d.get("bux", 0))
	bitizens = d.get("bitizens", [])
	elevator_tier = int(d.get("elevator_tier", 0))


	costumes = {}
	for k_any in (d.get("costumes", {}) as Dictionary):
		costumes[str(k_any)] = int((d["costumes"] as Dictionary)[k_any])



	unlocked = []
	for s_any in d.get("unlocked", []):
		unlocked.append(int(s_any))
	races = d.get("races", [])
	holonet = d.get("holonet", [])
	cutscenes = d.get("cutscenes", [])
	holonet_badge = int(d.get("holonet_badge", 0))
	album_tab = int(d.get("album_tab", 0))
	album_filter = int(d.get("album_filter", 0))
	bit_sort_mode = int(d.get("bit_sort_mode", 0))
	seen_droid_launch = bool(d.get("seen_droid_launch", false))
	seen_special_rider = bool(d.get("seen_special_rider", false))
	simple_msgs = (d.get("simple_msgs", {}) as Dictionary).duplicate(true)
	cargo = d.get("cargo", [])
	droids = d.get("droids", [])
	droids_rescan_at = float(d.get("droids_rescan_at", 0.0))
	seen_cargo_help = bool(d.get("seenCargoBayHelp", false))
	seen_stories = (d.get("seen_stories", []) as Array).duplicate()
	bronze_window_at = float(d.get("bronze_window_at", 0.0))
	bronze_runs = int(d.get("bronze_runs", 0))
	fb_invites = int(d.get("numFbInvites", 0))
	while droids.size() < 3:
		droids.append({})
	mission = int(d.get("mission", 0))
	mission_progress = int(d.get("mission_progress", 0))
	missions_done = d.get("missions_done", [])
	vips = d.get("vips", [])
	deck = d.get("deck", [])
	deck_catchup = int(d.get("deck_catchup", 0))
	assignment = str(d.get("assignment", ""))
	assignments = d.get("assignments", [])
	while assignments.size() < 3:
		assignments.append("")
	assign_ready = []
	for t_any in d.get("assign_ready", []):
		assign_ready.append(float(t_any))
	while assign_ready.size() < 3:
		assign_ready.append(0.0)
	assign_note = bool(d.get("assign_note", false))
	assign_tab = int(d.get("assign_tab", 0))
	tutorial_step = int(d.get("tutorial_step", -1))
	tutorial_version = str(d.get("tutorial_version", "1.0.0"))
	tip = int(d.get("tip", 0))
	assignments_done = d.get("assignments_done", [])
	decor_floors = d.get("decor_floors", [])



	decor_event = str(d.get("decor_event", ""))
	decor_collected = d.get("decor_collected", [])
	decor_free = bool(d.get("decor_free", false))
	decor_seen_help = bool(d.get("decor_seen_help", false))









	event_history = {}
	for k_any in (d.get("event_history", {}) as Dictionary):
		var r_any = (d["event_history"] as Dictionary)[k_any]
		if not (r_any is Dictionary):
			continue
		var r: Dictionary = r_any
		var years: Array = []
		for y_any in (r.get("years", []) as Array):
			var y: = int(y_any)
			if y > 0 and not years.has(y):
				years.append(y)
		years.sort()
		event_history[str(k_any)] = {
			"years": years, 
			"best_progress": int(r.get("best_progress", 0)), 
			"best_tiers": int(r.get("best_tiers", 0)), 
		}
	col_amount = int(d.get("col_amount", 0))
	col_collected = d.get("col_collected", [])
	col_event = str(d.get("col_event", ""))
	crafting = d.get("crafting", {})
	floors = d.get("floors", {})
	rider = d.get("rider", {})
	built = d.get("built", [])

	var b: Variant = d.get("building", [])
	building = b if b is Array else ([b] if (b is Dictionary and not (b as Dictionary).is_empty()) else [])
	return self












func _migrate(d: Dictionary, from: int) -> Dictionary:




	_migrating = true
	if force_migration_aborts > 0:
		force_migration_aborts -= 1
		return {}


























	if from < 23:
		d["tutorial_step"] = 1000
		d["tutorial_version"] = "1.0.0"
		print("save: v23 — an existing tower is marked past the tutorial")

	if from < 22:
		var kept_b: Array = []
		var dropped: Array = []
		for b_any in (d.get("bitizens", []) as Array):
			var b: Dictionary = b_any
			if str(b.get("first", "")) != ""\
			and not Uniques.by_seed(int(b.get("seed", 0))).is_empty():
				dropped.append(str(b.get("first", "")))
				continue
			kept_b.append(b)
		d["bitizens"] = kept_b
		if not dropped.is_empty():
			print("save: v22 — %d collectable(s) removed from the population: %s"
				%[dropped.size(), ", ".join(dropped)])











	if from < 18:
		var by_name: = {}
		for r_any in Uniques.all():
			var r: Dictionary = r_any
			if str(r.get("art_kind", "")) == "race" and str(r.get("race", "")) != "":
				by_name[str(r["race"])] = Uniques.race_key(r)
		var fixed: Array = []
		var moved: = 0
		for e_any in (d.get("races", []) as Array):
			var e: = str(e_any)
			var key: String = str(by_name.get(e, e))
			if key != e:
				moved += 1
			if not fixed.has(key):
				fixed.append(key)
		d["races"] = fixed
		print("save: v18 species — %d entr(ies), %d respelled" % [fixed.size(), moved])












	if from < 17:
		var bag: = {}
		var old_any: Variant = d.get("costumes", [])
		if old_any is Array:
			for k_any in (old_any as Array):
				bag[str(k_any)] = 1
		elif old_any is Dictionary:
			for k_any in (old_any as Dictionary):
				bag[str(k_any)] = int((old_any as Dictionary)[k_any])
		var worn: = 0
		for b_any in (d.get("bitizens", []) as Array):
			var key: = str((b_any as Dictionary).get("costume", ""))
			if key != "":
				bag[key] = int(bag.get(key, 0)) + 1
				worn += 1
		d["costumes"] = bag
		print("save: v17 wardrobe — %d costume(s), %d already worn" % [bag.size(), worn])

















	if from < 8:
		var rescaled: = 0
		for uid_any in (d.get("floors", {}) as Dictionary):
			var rec: Dictionary = (d["floors"] as Dictionary)[uid_any]
			for sl_any in (rec.get("slots", []) as Array):
				var sl: Dictionary = sl_any
				var was: = float(sl.get("left", 0.0))
				if was <= 0.0:
					continue
				sl["left"] = was * LEGACY_TIME_SCALE
				rescaled += 1
		if rescaled > 0:
			push_warning("save migrated 7 -> 8: %d delivery clock(s) converted to game seconds"
				%rescaled)



























































	if from < 9:
		var now: = Time.get_unix_time_from_system()
		for uid_any in (d.get("floors", {}) as Dictionary):
			var rec9: Dictionary = (d["floors"] as Dictionary)[uid_any]
			for sl_any in (rec9.get("slots", []) as Array):
				var sl9: Dictionary = sl_any
				var secs: = float(sl9.get("left", 0.0))
				sl9.erase("left")
				sl9["ends_at"] = (now + secs / FloorLogic.TIME_SCALE) if secs > 0.0 else 0.0




	if from < 7 and from >= 4:
		var one: = str(d.get("assignment", ""))
		d["assignments"] = [one, "", ""]
		d["assign_ready"] = [0.0, 0.0, 0.0]











	if from < 4:







		var dropped: int = (d.get("assignments_done", []) as Array).size()
		d["assignments_done"] = []
		d["assignment"] = ""
		if dropped > 0:
			push_warning("save migrated 3 -> 4: dropped %d title-keyed completions; "
				%dropped + "titles do not identify an assignment")
	if from < 3 and from >= 2:






		var order3: Array = (d.get("built", []) as Array).duplicate()
		order3.reverse()
		var shifted: = 0
		for b_any in (d.get("bitizens", []) as Array):
			var b: Dictionary = b_any
			for key in ["home", "work"]:
				var row: = int(b.get(key, -1))
				b[key + "_uid"] = str(order3[row]) if row >= 0 and row < order3.size() else ""
				b.erase(key)
			shifted += 1
		push_warning("save migrated 2 -> 3: %d bitizens re-keyed to floor uids" % shifted)
	if from < 2:
		var promoted: Array = d.get("bitizens", [])
		var floors_in: Dictionary = d.get("floors", {})

		for uid_any in floors_in:
			var uid: = str(uid_any)
			var rec: Dictionary = floors_in[uid]


			for w_any in (rec.get("workers", []) as Array):
				var w: Dictionary = w_any



				promoted.append({
					"seed": int(w.get("seed", 0)), 
					"sprite": str(w.get("name", "")), 
					"race": str(w.get("race", "human")), 
					"female": bool(w.get("female", false)), 
					"home_uid": "", 
					"work_uid": uid, 
				})
			rec.erase("workers")
		d["bitizens"] = promoted
		if not d.has("bux"):
			d["bux"] = PLAYER_START_BUX
		push_warning("save migrated 1 -> 2: promoted %d workers to bitizens" % promoted.size())
	_migrating = false
	return d


func save() -> bool:
	revision += 1
	updated_at = Time.get_datetime_string_from_system(true) + "Z"
	last_seen = Time.get_unix_time_from_system()



	if read_only:

		last_save_error = "refusing to write over a save that could not be read"
		return false
	if frozen:
		last_save_error = "refusing to write over a restored save before the game reloads"
		return false
	var d: = to_payload()
	return _write_document(JSON.stringify(d, "  "))






static func _write_document(txt: String) -> bool:
	last_save_error = ""









	var cand: = candidate_path()
	var f: = FileAccess.open(cand, FileAccess.WRITE)
	if f == null:
		last_save_error = "could not open %s for writing" % cand
		push_error(last_save_error)


		return _save_direct(txt)
	f.store_string(txt)
	f.close()






	if FileAccess.get_file_as_string(cand) != txt:
		last_save_error = "%s did not read back intact — the save was NOT written" % cand
		push_error(last_save_error)
		_remove(cand)
		return false

	var dir: = DirAccess.open(path.get_base_dir())
	if dir == null:
		last_save_error = "no directory access at %s" % path.get_base_dir()
		push_error(last_save_error)
		return _save_direct(txt)






	if _read_document(path) != null:
		dir.copy(path, backup_path())



	last_save_bytes = txt.length()
	var err: = dir.rename(cand, path)
	if err != OK:
		last_save_error = "could not promote %s (error %d); wrote directly" % [cand, err]
		push_warning(last_save_error)



		return _save_direct(txt)
	return true















const FILE_EXT: = "tds"





func export_text() -> String:
	return JSON.stringify(to_payload(), "  ")








static func suggested_filename() -> String:
	var t: = Time.get_datetime_dict_from_system(true)
	return "%04d-%02d-%02d-%02d%02d.%s" % [
		t["year"], t["month"], t["day"], t["hour"], t["minute"], FILE_EXT]










static func validate_text(txt: String) -> String:
	if txt.strip_edges().is_empty():
		return "that file is empty"
	var j: = JSON.new()
	if j.parse(txt) != OK:
		return "that is not a Tiny Death Star save — the file is not readable as JSON"
	if not (j.data is Dictionary):
		return "that is not a Tiny Death Star save"
	var d: Dictionary = j.data
	if not d.has("version"):
		return "that is not a Tiny Death Star save — it has no version"
	var v: = int(d["version"])
	if v < 1:
		return "that save's version (%d) is not a version this game ever wrote" % v
	if v > VERSION:


		return "that save is from a newer version of the game (save v%d, this build reads up to v%d)" % [v, VERSION]
	var known: Dictionary = SaveGame.new().to_payload()
	var hits: = 0
	for k in known:
		if d.has(k):
			hits += 1
	if hits < 4:
		return "that does not look like a Tiny Death Star save (%d recognised fields)" % hits












	var probe: = SaveGame.new()
	migration_failed = false
	probe._from_dict(d.duplicate(true))
	if migration_failed:
		migration_failed = false
		return "that save could not be upgraded to this version of the game"
	return ""











static func import_text(txt: String) -> String:
	var why: = validate_text(txt)
	if why != "":
		return why
	if not _write_document(txt):
		return "the save could not be written: %s" % last_save_error
	frozen = true
	return ""


static func _save_direct(txt: String) -> bool:
	var f: = FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		last_save_error = "could not open %s for writing" % path
		push_error(last_save_error)
		return false
	f.store_string(txt)
	f.close()
	if FileAccess.get_file_as_string(path) != txt:
		last_save_error = "%s did not read back intact" % path
		push_error(last_save_error)
		return false
	last_save_bytes = txt.length()
	return true


static func _remove(p: String) -> void :
	if FileAccess.file_exists(p):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(p))




func to_payload() -> Dictionary:
	return {
		"version": VERSION, 
		"revision": revision, 
		"updated_at": updated_at, 
		"edition": EDITION, 
		"last_seen": last_seen, 
		"last_bday_check": last_bday_check, 
		"coins": coins, 
		"bux": bux, 
		"bitizens": bitizens, 
		"elevator_tier": elevator_tier, 
		"costumes": costumes, 
		"unlocked": unlocked, 
		"races": races, 
		"holonet": holonet, 
		"cutscenes": cutscenes, 
		"holonet_badge": holonet_badge, 
		"album_tab": album_tab, 
		"album_filter": album_filter, 
		"bit_sort_mode": bit_sort_mode, 
		"seen_droid_launch": seen_droid_launch, 
		"seen_special_rider": seen_special_rider, 
		"simple_msgs": simple_msgs, 
		"cargo": cargo, 
		"droids": droids, "droids_rescan_at": droids_rescan_at, 
		"seenCargoBayHelp": seen_cargo_help, "seen_stories": seen_stories, 
		"bronze_window_at": bronze_window_at, "bronze_runs": bronze_runs, 
		"numFbInvites": fb_invites, 
		"mission": mission, 
		"mission_progress": mission_progress, 
		"missions_done": missions_done, 
		"vips": vips, 
		"deck": deck, 
		"deck_catchup": deck_catchup, 
		"assignment": assignment, 
		"assignments": assignments, 
		"assign_ready": assign_ready, 
		"assign_note": assign_note, 
		"tutorial_step": tutorial_step, 
		"tip": tip, 
		"tutorial_version": tutorial_version, 
		"assign_tab": assign_tab, 
		"assignments_done": assignments_done, 
		"decor_floors": decor_floors, 
		"decor_event": decor_event, 
		"decor_collected": decor_collected, 
		"decor_free": decor_free, 
		"decor_seen_help": decor_seen_help, 
		"event_history": event_history, 
		"col_amount": col_amount, 
		"col_collected": col_collected, 
		"col_event": col_event, 
		"crafting": crafting, 
		"floors": floors, 
		"rider": rider, 
		"built": built, 
		"building": building, 
	}




static func remote_wins(local: Dictionary, other: Dictionary) -> bool:
	var lr: = int(local.get("revision", 0))
	var rr: = int(other.get("revision", 0))
	if rr != lr:
		return rr > lr
	return str(other.get("updated_at", "")) > str(local.get("updated_at", ""))
