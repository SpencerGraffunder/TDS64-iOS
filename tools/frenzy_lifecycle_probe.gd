



































extends SceneTree

const SAVE: = "user://tds_save.json"
const SAVE_ASIDE: = "user://tds_save.frenzy_probe.bak"

const AWAY: = 600.0


func _init() -> void :
	await process_frame
	root.size = Vector2i(1080, 1920)
	await process_frame
	var had_save: bool = FileAccess.file_exists(SAVE)
	if had_save:
		DirAccess.copy_absolute(SAVE, SAVE_ASIDE)
		print("save: copied aside, sha %s" % _sha(SAVE))

	var t: Control = load("res://tower.tscn").instantiate()
	t.calendar_events = false
	t.refit_on_resize = false
	root.add_child(t)
	await process_frame
	await process_frame
	t.finder_enabled = false
	t.tips_off = true
	t.relayout_on_change = false
	for a_i in Achievements.IDS.size():
		if Achievements.progress(a_i + 1) < Achievements.EARNED:
			Achievements.report(null, a_i + 1, 100.0)


	FloorLogic.TIME_SCALE = 1.0

	var row: = -1
	for r in t._floors.size():
		var lg_c = t._floors[r]["logic"]
		if not lg_c.is_residential() and not lg_c.is_imperial()\
		and (lg_c.products as Array).size() >= 2:
			row = r
			break
	if row < 0:
		print("no shop floor in the save's tower; nothing to measure")
		quit()
		return
	var lg = t._floors[row]["logic"]
	var uid: String = str(t._floors[row]["data"].get("uid", ""))
	print("measuring row %d (%s, %s), popularity %.3f, %d slots"
		%[row, uid, str(t._floors[row]["data"].get("name", "?")), lg.popularity, 
			(lg.slots as Array).size()])
	print("")







	print("=== A1 — a plain FRENZY, backgrounded for %d s, process survives ===" % int(AWAY))
	await _background(t, lg, FloorLogic.FRENZY_CUSTOMERS, false)
	print("")
	print("=== A2 — a CELEBRITY, backgrounded for %d s, process survives ===" % int(AWAY))
	await _background(t, lg, Vip.CELEB_RUSH_BOOST, true)


	print("")
	print("=== B — CLOSED mid-frenzy, then relaunched from the save ===")
	_restock(lg)
	lg.cust_boost = FloorLogic.FRENZY_CUSTOMERS
	lg.start_celeb_rush()
	print("  before the write:  boost %d, in_rush %s"
		%[lg.cust_boost, str(lg.in_rush())])
	t._write_save()



	var fresh: Control = load("res://tower.tscn").instantiate()
	fresh.calendar_events = false
	fresh.refit_on_resize = false
	root.add_child(fresh)
	await process_frame
	await process_frame
	var f_row: int = fresh._uid_to_row(uid)
	if f_row < 0 or f_row >= fresh._floors.size():
		print("  the relaunched tower could not find %s" % uid)
	else:
		var flg = fresh._floors[f_row]["logic"]
		print("  after relaunch:    boost %d, in_rush %s, %d units"
			%[flg.cust_boost, str(flg.in_rush()), _stock(flg)])
		print("  -> the frenzy is %s and the Celebrity window is %s"
			%["GONE" if int(flg.cust_boost) == 0 else "still %d" % int(flg.cust_boost), 
				"GONE" if not flg.in_rush() else "still open"])
	fresh.queue_free()
	await process_frame


	print("")
	print("=== C — the fields the save document actually holds for that floor ===")
	var doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SAVE)) as Dictionary
	var floors: Dictionary = doc.get("floors", {}) as Dictionary
	var mine: Dictionary = floors.get(uid, {}) as Dictionary
	print("  %s -> %s" % [uid, str(mine.keys())])
	print("  slot 0 -> %s" % str((mine.get("slots", [{}]) as Array)[0]))
	print("  ⚠️ no boost field, and no rush stamp — matching `TTStoryInfo::toJson`'s twelve keys")

	print("")
	if had_save:
		DirAccess.copy_absolute(SAVE_ASIDE, SAVE)
		DirAccess.remove_absolute(SAVE_ASIDE)
		print("save: restored, sha %s" % _sha(SAVE))
	quit()









func _background(t, lg, boost: int, rush: bool) -> void :
	var stock_before: int = _restock(lg)
	lg.celeb_at = 0.0
	if rush:
		lg.start_celeb_rush()


	lg.cust_boost = boost
	var coins_before: int = t.coins
	print("  before:  boost %d, in_rush %s, %d units, %d coins"
		%[lg.cust_boost, str(lg.in_rush()), stock_before, coins_before])

	t._notification(NOTIFICATION_APPLICATION_PAUSED)
	t._save.last_seen -= AWAY
	if lg.celeb_at > 0.0:
		lg.celeb_at -= AWAY
	t._notification(NOTIFICATION_APPLICATION_RESUMED)
	await process_frame
	await process_frame

	var stock_after: int = _stock(lg)
	print("  after:   boost %d, in_rush %s, %d units, %d coins (+%d while away)"
		%[lg.cust_boost, str(lg.in_rush()), stock_after, t.coins, t.coins - coins_before])
	var away_custs: float = AWAY * lg.popularity / FloorLogic.CUSTOMER_SPAWN_SECONDS
	print("    away catch-up: `elapsed * popularity / %d` = %.1f customers, 1 unit each"
		%[int(FloorLogic.CUSTOMER_SPAWN_SECONDS), away_custs]
		+ " -> %d units sold" % (stock_before - stock_after))
	print("    the boost is a COUNT, not a clock: %s"
		%("unchanged, so the crowd is postponed rather than lost" if lg.cust_boost == boost
			else "it MOVED, which nothing should do while the app is away"))
	if rush:
		print("    but the WINDOW is wall-clock and expired: those %d customers will now buy"
			%boost + " ONE unit each instead of one of every stocked slot")
		print("    -> %d units if you stay for the window, %d if it expires while you are away"
			%[boost * (lg.slots as Array).size(), boost])

	lg.cust_boost = 0
	lg.celeb_at = 0.0



func _restock(lg) -> int:
	for i in (lg.slots as Array).size():
		lg.slots[i]["state"] = lg.State.SELLING
		lg.slots[i]["units"] = lg.capacity(i)
		lg.slots[i]["frac"] = 1.0
	return _stock(lg)


func _stock(lg) -> int:
	var n: = 0
	for i in (lg.slots as Array).size():
		n += int(lg.slots[i]["units"])
	return n


func _sha(path: String) -> String:
	var ctx: = HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(FileAccess.get_file_as_bytes(path))
	return ctx.finish().hex_encode().substr(0, 16)
