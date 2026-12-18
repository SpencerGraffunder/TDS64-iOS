class_name SupportExport
extends RefCounted























static func _sources() -> Array:
	return [
		{"as": "save.json", "path": SaveGame.path, 
			"what": "the live save"}, 
		{"as": "save.json.bak", "path": SaveGame.backup_path(), 
			"what": "the previous good save"}, 
		{"as": "save.json.bad", "path": SaveGame.rejected_path(), 
			"what": "a save that could not be read, kept for diagnosis"}, 
		{"as": "save.json.new", "path": SaveGame.candidate_path(), 
			"what": "a half-written save — its presence means a write was interrupted"}, 
		{"as": "settings.json", "path": Settings.path, 
			"what": "the four switches and the install id"}, 
		{"as": "achievements.json", "path": Achievements.PATH, 
			"what": "per-install achievement progress"}, 
	]




static func suggested_filename() -> String:
	var t: = Time.get_datetime_dict_from_system(true)
	return "tds-support-%04d-%02d-%02d-%02d%02d.zip" % [
		t["year"], t["month"], t["day"], t["hour"], t["minute"]]


static func _sha256(bytes: PackedByteArray) -> String:
	var h: = HashingContext.new()
	h.start(HashingContext.HASH_SHA256)
	h.update(bytes)
	return h.finish().hex_encode()




static func _environment(tower: Node) -> Dictionary:
	var d: = {
		"exported_at": Time.get_datetime_string_from_system(true, true), 
		"app_version": SettingsHelpView.app_version(), 
		"data_version": SettingsHelpView.data_version(), 
		"save_version_supported": SaveGame.VERSION, 
		"engine": "%s.%s.%s" % [Engine.get_version_info()["major"], 
			Engine.get_version_info()["minor"], Engine.get_version_info()["patch"]], 
		"debug_build": OS.is_debug_build(), 
		"platform": OS.get_name(), 
		"os_version": OS.get_version(), 
		"model": OS.get_model_name(), 
		"locale": OS.get_locale(), 


		"player_id": Settings.player_id(), 


		"last_save_error": SaveGame.last_save_error, 
		"last_save_bytes": SaveGame.last_save_bytes, 
		"consecutive_save_failures": SaveGame.consecutive_failures, 
		"last_load_error": SaveGame.last_load_error, 
		"last_load_recovered": SaveGame.last_load_recovered, 
		"save_read_only": false, 
		"save_frozen": SaveGame.frozen, 
		"user_dir": OS.get_user_data_dir(), 


		"web_storage": WebStorage.snapshot(), 
	}
	if tower != null and is_instance_valid(tower):
		var sv = tower.get("_save")
		if sv != null:
			d["save_read_only"] = bool(sv.read_only)
			d["save_revision"] = int(sv.revision)
			d["save_updated_at"] = str(sv.updated_at)
			d["coins"] = int(tower.coins)
			d["bux"] = int(tower.bux)
			d["levels_built"] = (sv.built as Array).size()
	return d











static func build(tower: Node) -> Dictionary:
	var out: = "user://" + suggested_filename()
	var files: Array = []
	var packed: Array = []

	for s_any in _sources():
		var s: Dictionary = s_any
		var p: = str(s["path"])
		var row: = {"file": str(s["as"]), "source": p, "what": str(s["what"])}
		if FileAccess.file_exists(p):
			var bytes: = FileAccess.get_file_as_bytes(p)
			row["present"] = true
			row["bytes"] = bytes.size()
			row["sha256"] = _sha256(bytes)
			packed.append({"as": str(s["as"]), "bytes": bytes})
		else:


			row["present"] = false
			row["bytes"] = 0
			row["sha256"] = ""
		files.append(row)

	var manifest: = {
		"kind": "tiny-death-star-support-export", 
		"format": 1, 
		"note": "sha256 of each file as packed. Generated on the player's device, so it detects "
			+ "accidental damage and casual editing, not deliberate forgery.", 
		"environment": _environment(tower), 
		"files": files, 
	}



	var manifest_bytes: = JSON.stringify(manifest, "  ").to_utf8_buffer()
	var seal: = {"manifest_sha256": _sha256(manifest_bytes)}

	var z: = ZIPPacker.new()
	var err: = z.open(out)
	if err != OK:
		return {"ok": false, "error": "could not create %s (error %d)" % [out, err], 
			"path": "", "bytes": 0}
	z.start_file("manifest.json")
	z.write_file(manifest_bytes)
	z.close_file()
	z.start_file("manifest.sha256")
	z.write_file(JSON.stringify(seal, "  ").to_utf8_buffer())
	z.close_file()
	z.start_file("README.txt")
	z.write_file(_readme(manifest).to_utf8_buffer())
	z.close_file()
	for f_any in packed:
		var f: Dictionary = f_any
		z.start_file(str(f["as"]))
		z.write_file(f["bytes"] as PackedByteArray)
		z.close_file()
	z.close()

	if not FileAccess.file_exists(out):
		return {"ok": false, "error": "the zip was not written", "path": "", "bytes": 0}
	var size: = FileAccess.get_file_as_bytes(out).size()
	return {"ok": true, "error": "", "path": out, "bytes": size}














static func run(tower: Node) -> void :
	var sv = tower._save
	if sv != null and not sv.read_only and not SaveGame.frozen:



		tower._write_save(true)
	var r: Dictionary = build(tower)
	if not bool(r["ok"]):
		tower.tell("EXPORT DATA", "The file could not be made: %s" % str(r["error"]))
		return
	var fname: = str(r["path"]).get_file()
	var bytes: = FileAccess.get_file_as_bytes(str(r["path"]))





	DirAccess.remove_absolute(ProjectSettings.globalize_path(str(r["path"])))
	var err: = SaveTransfer.offer_bytes(tower, fname, bytes, "*.zip", "Support export", 
		"application/zip")
	if err != "":
		tower.tell("EXPORT DATA", "The file could not be saved: %s" % err)
		return
	tower.tell("EXPORT DATA", "Saved %s — %d KB.\n\nSend it with your report."
		%[fname, int(ceil(bytes.size() / 1024.0))])



static func _readme(manifest: Dictionary) -> String:
	var env: Dictionary = manifest["environment"]
	var lines: Array[String] = []
	lines.append("Tiny Death Star — support export")
	lines.append("")
	lines.append("Exported  : %s (UTC)" % str(env.get("exported_at", "")))
	lines.append("Version   : app %s, data %s, save format %s" % [
		str(env.get("app_version", "")), str(env.get("data_version", "")), 
		str(env.get("save_version_supported", ""))])
	lines.append("Device    : %s %s (%s)" % [str(env.get("platform", "")), 
		str(env.get("os_version", "")), str(env.get("model", ""))])
	lines.append("Install id: %s" % str(env.get("player_id", "")))
	lines.append("")
	lines.append("Save state")
	lines.append("  last load error : %s" % _or_none(str(env.get("last_load_error", ""))))
	lines.append("  recovered from backup : %s" % str(env.get("last_load_recovered", false)))
	lines.append("  last save error : %s" % _or_none(str(env.get("last_save_error", ""))))
	lines.append("  last save bytes : %s" % str(env.get("last_save_bytes", 0)))
	lines.append("  read-only       : %s" % str(env.get("save_read_only", false)))
	lines.append("")
	lines.append("Documents")
	for f_any in (manifest["files"] as Array):
		var f: Dictionary = f_any
		lines.append("  %-18s %s  %s" % [str(f["file"]), 
			("%8d B" % int(f["bytes"])) if bool(f["present"]) else "    ABSENT", 
			str(f["what"])])
	lines.append("")
	lines.append("manifest.json lists the sha256 of every file above; manifest.sha256 is the")
	lines.append("digest of manifest.json itself. Both are generated on the player's device, so")
	lines.append("they show accidental damage or casual editing — they are not proof against")
	lines.append("someone who set out to forge them.")
	return "\n".join(lines) + "\n"


static func _or_none(s: String) -> String:
	return "(none)" if s == "" else s
