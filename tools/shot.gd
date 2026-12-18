extends SceneTree























const SETTLE_FRAMES: = 40














func _welcome_with(t, born: Array) -> void :
	_drop_tutorial(t)
	t._save.tutorial_step = Tutorial.DONE
	t._welcome_coins = 12345
	t._welcome_birthdays = born
	t._show_welcome_back()
	if t._welcome != null and is_instance_valid(t._welcome):
		t._welcome._show_receipt()
		t._welcome.skip_typing()


func _no_tutorial(t) -> void :
	t._save.tutorial_step = 1000
	if t.tutorial != null:
		t.tutorial.jump_to(1000)
	_drop_tutorial(t)


func _drop_tutorial(t) -> void :
	if t._tutorial_view != null and is_instance_valid(t._tutorial_view):
		t._tutorial_view.free()
		t._tutorial_view = null

var _shots: = {














	"tutorial": func(t):
		_drop_tutorial(t)
		t.open_tutorial_step(1, false), 











	"tutorial_menu_hidden": func(t):
		_drop_tutorial(t)
		t.tutorial.jump_to(6), 
	"tutorial_menu_back": func(t):
		_drop_tutorial(t)
		t.tutorial.jump_to(48), 




	"tutorial_small": func(t):
		_drop_tutorial(t)
		t.open_tutorial_step(7, false), 


	"tutorial_vader": func(t):
		_drop_tutorial(t)
		t.open_tutorial_step(2, false), 
	"tutorial_pair5": func(t):
		_drop_tutorial(t)
		t.open_tutorial_step(5, false), 
	"tutorial_officer": func(t): t.open_tutorial_step(7, false), 



	"tutorial_typing": func(t): t.open_tutorial_step(1, true), 


	"tutorial_done": func(t):
		var v = t.open_tutorial_step(1, false)
		await _idle(t)
		if v != null: v.skip_typing(), 


	"achievement": func(t):
		_no_tutorial(t)
		Achievements._state = {}
		Achievements._loaded = true
		Achievements.report(t, 2, 100.0), 


	"simple_message": func(t):
		_no_tutorial(t)
		var rows_sm: Variant = JSON.parse_string(
			FileAccess.get_file_as_string("res://data/simple_messages.json"))

		var pick_sm: Dictionary = (rows_sm as Array)[0]
		var want_sm: = OS.get_environment("SHOT_MESSAGE")
		for r_sm in (rows_sm as Array):
			if want_sm != "" and str((r_sm as Dictionary).get("uid", "")) == want_sm:
				pick_sm = r_sm
		var v_sm: = SimpleMessageView.new()
		v_sm.open(t, pick_sm), 
	"vip_roulette": func(t):
		_no_tutorial(t)
		t.show_vip_roulette(Vip.Kind.UPGRADER), 

	"shaft_target": func(t):
		_no_tutorial(t)
		t._lift._carrying = {"unique": 0, "to": 0, "from": 1}
		t._lift.open_controls(true)
		t._mark_destination(0)
		t._shaft_anim_frame(3), 


	"shaft_plain": func(t):
		_no_tutorial(t)
		t._lift._carrying = {"unique": 0, "to": 0, "from": 1}
		t._lift.open_controls(false), 
	"album": func(t):
		_no_tutorial(t)
		t._open_album(), 
	"album_character": func(t):
		_no_tutorial(t)
		t._open_album()
		await _idle(t)
		var v = t._album
		v._open_character(v.rows()[0]), 


	"album_character_buyable": func(t):
		_no_tutorial(t)
		t._open_album()
		await _idle(t)
		var v = t._album
		var buyable: Array = Uniques.unlockable_rows([], t._save.costumes, t._save.races, 
			t._floors.size())
		v._open_character(buyable[0] if not buyable.is_empty() else v.rows()[0]), 



	"album_sets": func(t):
		_no_tutorial(t)
		t._open_album()
		await _idle(t)
		for n in _walk(t._album):
			if n is ScrollList:
				(n as ScrollList)._pos = 760.0
				(n as ScrollList)._apply()
				break, 


	"album_character_owned": func(t):
		_no_tutorial(t)
		t._open_album()
		await _idle(t)
		var v = t._album


		var pick: Dictionary = {}
		var longest: = 0
		for r_any in v.rows():
			var r: Dictionary = r_any
			var n: int = t.loc(Uniques.text_key(r), "").length()
			if n > longest:
				longest = n
				pick = r
		if pick.is_empty():
			pick = v.rows()[0]
		if not (t._save.unlocked as Array).has(int(pick.get("seed", -1))):
			(t._save.unlocked as Array).append(int(pick.get("seed", -1)))
		v._open_character(pick), 






	"album_race": func(t):
		_no_tutorial(t)
		t._open_album()
		await _idle(t)
		var v = t._album
		var want: String = OS.get_environment("SHOT_RACE")
		if want.is_empty():
			want = "Besalisk"
		var pick: Dictionary = {}
		for r_any in v.rows():
			var r: Dictionary = r_any
			if String(r.get("race", "")).to_lower() == want.to_lower()\
			or String(r.get("art", "")).to_lower() == want.to_lower():
				pick = r
				break
		if pick.is_empty():
			push_error("album_race: no row for %s" % want)
			pick = v.rows()[0]
		if not (t._save.races as Array).has(String(pick.get("art", ""))):
			(t._save.races as Array).append(String(pick.get("art", "")))
		v._open_character(pick), 


	"album_end": func(t):
		_no_tutorial(t)
		t._open_album()
		await _idle(t)
		for n in _walk(t._album):
			if n is ScrollList:



				(n as ScrollList)._pos = (n as ScrollList)._max_scroll()
				(n as ScrollList)._apply()
				break, 



	"album_levels": func(t):
		_no_tutorial(t)
		t._save.album_filter = 5
		t._open_album(AlbumView.Tab.LEVELS), 


	"album_levels_food": func(t):
		_no_tutorial(t)
		t._save.album_filter = 0
		t._open_album(AlbumView.Tab.LEVELS), 



	"zone_tut": func(t):
		_drop_tutorial(t)
		t._save.tutorial_step = 8
		t.coins = 999999
		t._start_build(), 




	"welcome": func(t):
		_drop_tutorial(t)
		t._save.tutorial_step = Tutorial.DONE
		t._welcome_coins = 12345
		t._show_welcome_back()
		if t._welcome != null and is_instance_valid(t._welcome):
			t._welcome._show_receipt()
			t._welcome.skip_typing(), 


	"welcome_birthday": func(t):
		_drop_tutorial(t)
		t._save.tutorial_step = Tutorial.DONE
		t._welcome_coins = 0
		t._welcome_birthdays = ["Fenn Tarkos"]
		t._show_welcome_back(), 
	"welcome_birthdays3": func(t):
		_welcome_with(t, ["Fenn Tarkos", "Mira Solo", "Dax Venn"]), 
	"welcome_birthdays": func(t):
		_welcome_with(t, ["Fenn Tarkos", "Mira Solo", "Dax Venn", "Orla Quell", "Jek Brin"]), 










	"arrow_build": func(t):
		_drop_tutorial(t)
		t.tutorial._build_button_arrow(), 



	"arrow_floor": func(t):
		_drop_tutorial(t)
		t.tutorial._floor_arrow(2), 





	"arrow_lift": func(t):
		_drop_tutorial(t)










		t.spawn_tutorial_rider(2)
		t._lift.open_controls(true)
		t.tutorial._lift_arrow(), 


	"arrow_note": func(t):
		_drop_tutorial(t)
		t.spawn_tutorial_rider(2)
		t._refresh_notes()
		t.tutorial._note_arrow(0), 




	"arrow_mission": func(t):
		_drop_tutorial(t)
		t._save.tutorial_step = Tutorial.DONE
		t._process(0.0)
		t.tutorial._mission_arrow(), 



	"arrow_close": func(t):
		_drop_tutorial(t)
		t._open_focus(_a_bitizen(t), null)
		t.tutorial._close_arrow(), 
	"arrow_filter": func(t):
		_drop_tutorial(t)
		t._save.tutorial_step = Tutorial.DONE
		t.coins = 999999
		t._start_build()
		t.tutorial._filter_arrow(0), 
	"arrow_job": func(t):
		_drop_tutorial(t)
		t._open_focus(_a_bitizen(t), null)
		t.tutorial._job_arrow(), 



	"zone": func(t):
		_no_tutorial(t)
		t._save.tutorial_step = Tutorial.DONE
		_drop_tutorial(t)
		t.coins = 999999
		t._start_build(), 



	"zone_locked": func(t):
		_no_tutorial(t)
		t._save.tutorial_step = Tutorial.DONE
		_drop_tutorial(t)
		t.coins = 999999
		t._floors = (t._floors as Array).slice(0, maxi(1, t.IMP_UNLOCK_FLOORS - 2))
		t._start_build(), 



	"architect": func(t):
		_no_tutorial(t)
		t._save.album_filter = 0
		t._open_architect(), 

	"architect_imp": func(t):
		_no_tutorial(t)
		t._save.album_filter = 5
		t._open_architect(), 

	"bit_focus": func(t):
		_no_tutorial(t)
		t._open_focus(_a_bitizen(t), null), 


	"job_picker": func(t):
		_no_tutorial(t)
		t._open_focus(_a_bitizen(t), null)
		await _idle(t)
		t._open_newjob(_a_bitizen(t)), 





	"assignments_blocked": func(t):
		_no_tutorial(t)
		t._assignment = {}
		t._open_assignment(), 
	"assignments": func(t):



		_no_tutorial(t)
		t._open_assignment(), 

	"assignments_done": func(t):
		_no_tutorial(t)
		var row = t.assignment_in(0)
		for req_any in ImpAssign.reqs_of(row):
			var req: Dictionary = req_any
			(t._save.crafting as Dictionary)["%d:%d" % [int(req.get("floorId", 0)), 
				int(req.get("prodId", 0))]] = int(req.get("qty", 0))
		t._open_assignment(), 


	"people_store": func(t):
		_no_tutorial(t)
		t._open_people_store(), 
	"vip_store": func(t):
		_no_tutorial(t)
		t._open_vip_store(), 

	"cargo_reward": func(t):
		_no_tutorial(t)
		var d = preload("res://reward_dialog.gd").new()
		d.open(t, {"type": 5, "data": {"id": Vip.Kind.SPENDER}}), 



	"levels_shop": func(t):
		_no_tutorial(t)
		t._save.album_filter = 0
		t._open_levels_shop(), 



	"architect_confirm": func(t):
		_no_tutorial(t)
		t._save.album_filter = 0
		t._open_architect()
		await _idle(t)
		var v = t._architect
		var rows: Array = v._list().rows()
		v._ask(rows[0], t._rules.base_floor_cost(str(rows[0].get("uid", "")))), 


	"album_levels_end": func(t):
		_no_tutorial(t)
		t._save.album_filter = 0
		t._open_album(AlbumView.Tab.LEVELS)
		await _idle(t)
		for n in _walk(t._album):
			if n is ScrollList:
				(n as ScrollList)._pos = (n as ScrollList)._max_scroll()
				(n as ScrollList)._apply()
				break, 


	"album_scenes": func(t):
		_no_tutorial(t)
		t._save.cutscenes = ["cs_mosespa", "cs_cantina"]
		t._save.album_tab = 2
		t._open_album(AlbumView.Tab.SCENES), 


	"album_scenes_end": func(t):
		_no_tutorial(t)
		t._save.cutscenes = ["cs_probe"]
		t._open_album(AlbumView.Tab.SCENES)
		await _idle(t)
		for n in _walk(t._album):
			if n is ScrollList:
				(n as ScrollList)._pos = (n as ScrollList)._max_scroll()
				(n as ScrollList)._apply()
				break, 


	"bitlist": func(t):
		_no_tutorial(t)
		_some_bitizens(t)
		t._open_bitizen_list(), 


	"bitlist_skill": func(t):
		_no_tutorial(t)
		_some_bitizens(t)
		t._save.bit_sort_mode = 1
		t._open_bitizen_list(), 


	"bit_info": func(t):
		_no_tutorial(t)
		t._open_focus(_a_bitizen(t), null), 


	"bit_info_dreaming": func(t):
		_no_tutorial(t)
		var b: = _a_bitizen(t)
		var shop: = _a_shop(t)
		if shop >= 0:
			b.dream_floor = BuildRules.fid_of(str(t._floors[shop]["data"].get("uid", "")))
			t.hire(shop, b)


			if t._confirm != null:
				(t._confirm as Node).queue_free()
				t._confirm = null
		t._open_focus(b, null), 


	"apartment": func(t):
		_no_tutorial(t)
		for r in (t._floors as Array).size():
			if t._floors[r]["logic"].is_residential():
				t._open_residence(t._floors[r]["logic"], r)
				break, 

	"apartment_full": func(t):
		_no_tutorial(t)
		for r in (t._floors as Array).size():
			if t._floors[r]["logic"].is_residential():
				var b: = _a_bitizen(t)
				b.home_floor = r
				t._open_residence(t._floors[r]["logic"], r)
				break, 









	"lift_controls": func(t):
		_no_tutorial(t)
		t._lift.open_controls(true)
		t._set_scroll(t._scroll_min() * 0.35), 










	"lift_pointing": func(t):
		_no_tutorial(t)
		t._lift.open_controls(true)
		t._lift._pos = 4.0
		t._lift._carrying = {"to": 9}
		t._set_scroll(t._scroll_min() * 0.35), 
	"assign_story": func(t):
		_no_tutorial(t)
		t._open_assignment()
		await t.get_tree().process_frame
		if t._assign_view != null:
			t._assign_view._story(t.assignment_in(0)), 
	"help_salvage": func(t):
		_no_tutorial(t)
		t.open_help("salvageDroids"), 
	"help_assign": func(t):
		_no_tutorial(t)
		t.open_help("CraftingQuest"), 
	"help_cargo": func(t):
		_no_tutorial(t)
		t.open_help("CargoBay"), 



	"decor_floors_ctl": func(t):
		_no_tutorial(t)
		t.debug_event = "de001", 
	"decor_floors": func(t):
		_no_tutorial(t)
		_pin_event(t, "de001")
		t._save.decor_floors = []
		for r in (t._floors as Array):
			var uid: = str((r as Dictionary).get("uid", ""))
			if uid != "":
				(t._save.decor_floors as Array).append(uid)
				var a = (r as Dictionary).get("art")
				if a != null and is_instance_valid(a):
					a.set_decorated(true, t.active_event()), 

	"decor_tab": func(t):
		_no_tutorial(t)
		_pin_event(t, "de001")
		t._save.decor_floors = []
		t._save.decor_collected = []
		for i in 12:
			(t._save.decor_floors as Array).append("f%d" % i), 

	"decor_event": func(t):
		_no_tutorial(t)
		_pin_event(t, "de001")
		t._save.decor_floors = []
		t._save.decor_collected = []
		t._save.decor_free = false
		t._open_decor_event(), 
	"decor_event_ready": func(t):
		_no_tutorial(t)
		_pin_event(t, "de001")
		t._save.decor_free = true
		t._save.decor_collected = []
		t._save.decor_floors = []
		for i in 12:
			(t._save.decor_floors as Array).append("f%d" % i)
		t._open_decor_event(), 



	"decor_event_done": func(t):
		_no_tutorial(t)
		_pin_event(t, "de001")
		t._save.decor_free = true
		t._save.decor_floors = []
		for i in 40:
			(t._save.decor_floors as Array).append("f%d" % i)
		t._save.decor_collected = []
		for row in GameEvent.tiers(str(t.debug_event)):
			(t._save.decor_collected as Array).append(str((row as Dictionary).get("uid", "")))
		t._open_decor_event(), 


	"decor_event_help": func(t):
		_no_tutorial(t)
		_pin_event(t, "de001")
		t._save.decor_floors = []
		t._save.decor_collected = []
		t._open_decor_event()
		t._decor_event._open_help(), 

	"decor_onboard": func(t):
		_no_tutorial(t)
		_pin_event(t, "de001")
		t._save.decor_seen_help = false
		t._maybe_onboard_event(), 



	"col_tab": func(t):
		_no_tutorial(t)
		_pin_event(t, "cevt002")
		t._save.col_amount = 20
		t._save.col_collected = [], 
	"col_event": func(t):
		_no_tutorial(t)
		_pin_event(t, "cevt002")
		t._save.col_amount = 60
		t._save.col_collected = []
		t._open_col_event(), 


	"col_event_claimed": func(t):
		_no_tutorial(t)
		_pin_event(t, "cevt002")
		t._save.col_collected = []
		var tot: = 0
		for row in GameEvent.tiers("cevt002"):
			tot += int((row as Dictionary).get("requirement", 0))
		t._save.col_amount = tot
		t.collect_event_reward()

		for c in t.get_children():
			if c is ConfirmDialog:
				c.queue_free()
		t._open_col_event(), 


	"col_after_craft": func(t):
		_no_tutorial(t)
		_pin_event(t, "cevt002")
		t._save.col_collected = []
		var tot2: = 0
		for row in GameEvent.tiers("cevt002"):
			tot2 += int((row as Dictionary).get("requirement", 0))
		t._save.col_amount = tot2
		for r in t._floors.size():
			var lg = t._floors[r]["logic"]
			if lg.is_imperial() and not (lg.slots as Array).is_empty():
				print("PROBE row %d %s conns=%d mins=%.1f medals=%d" % [r, str(lg.floor_name), 
					lg.crafted.get_connections().size(), lg.effective_minutes(0), 
					GameEvent.reward_amount("cevt002", lg.effective_minutes(0))])
				lg.slots[0]["state"] = lg.State.READY
				print("PROBE collect=%s amount=%d collected=%d" % [lg.collect(0), 
					t._save.col_amount, (t._save.col_collected as Array).size()])
				break




		t._close_modal()
		for c in t.get_children():
			if c is ConfirmDialog:
				c.queue_free()
		t._open_col_event(), 



	"col_before_craft": func(t):
		_no_tutorial(t)
		t._close_modal()
		t._open_col_event(), 
	"col_event_done": func(t):
		_no_tutorial(t)
		_pin_event(t, "cevt002")
		t._save.col_amount = 0
		t._save.col_collected = []
		for row in GameEvent.tiers("cevt002"):
			(t._save.col_collected as Array).append(str((row as Dictionary).get("uid", "")))
		t._open_col_event(), 
	"cargo": func(t):
		_no_tutorial(t)
		t._save.cargo = []
		t._open_cargo_bay(), 

	"cargo_full": func(t):
		_no_tutorial(t)
		t._save.cargo = [
			{"type_name": "coins", "data": {"qty": 500}}, 
			{"type_name": "bux", "data": {"qty": 3}}, 
			{"type_name": "coins", "data": {"qty": 250}}, 
			{"type_name": "bux", "data": {"qty": 1}}]
		t._open_cargo_bay(), 





	"crafting_gt": func(t):
		_no_tutorial(t)
		for r in (t._floors as Array).size():
			var lg = t._floors[r]["logic"]
			if str(lg.floor_uid) == "floor087":
				t._open_stocking(lg, r)
				break, 
	"crafting": func(t):
		_no_tutorial(t)




		_no_tutorial(t)
		for r in (t._floors as Array).size():
			if t._floors[r]["logic"].is_imperial():
				t._open_stocking(t._floors[r]["logic"], r)
				break, 
	"stocking": func(t):
		_no_tutorial(t)



		_no_tutorial(t)
		var r: = _a_shop(t)
		if r >= 0:
			t._open_stocking(t._floors[r]["logic"], r), 





	"stocking_busy": func(t):
		_no_tutorial(t)
		var r: = _a_shop(t)
		if r < 0:
			return
		var lg = t._floors[r]["logic"]
		for i in 3:
			var b: = BitizenInfo.new()
			b.seed_value = 4200 + i * 991
			b.first_name = "Wilhuff"
			b.last_name = "Tarkin"


			b.dream_floor = BuildRules.fid_of(str(lg.floor_uid)) if i == 0 else -1


			b.dreamed = true
			t.bitizens.add(b)
			t.hire(r, b)
		lg.slots[0]["state"] = lg.State.SELLING
		lg.slots[0]["units"] = int(lg.capacity(0) * 0.6)
		lg.place_order(1)
		t._open_stocking(lg, r), 


	"tower_dreamers": func(t):
		_no_tutorial(t)

		var n: = 0
		for r in (t._floors as Array).size():
			var lg = t._floors[r]["logic"]
			if lg.is_residential() or lg.is_imperial() or (lg.products as Array).is_empty():
				continue
			for i in 2:
				var b: = BitizenInfo.new()
				b.seed_value = 5100 + n * 91 + i * 37
				b.dream_floor = BuildRules.fid_of(str(lg.floor_uid))
				b.dreamed = true
				t.bitizens.add(b)
				t.hire(r, b)
			n += 1, 


	"tower_badges": func(t):
		_no_tutorial(t)
		var n: = 0
		for r in (t._floors as Array).size():
			var lg = t._floors[r]["logic"]
			if lg.is_residential() or lg.is_imperial() or (lg.products as Array).is_empty():
				continue
			for i in 2:
				var b: = BitizenInfo.new()
				b.seed_value = 6100 + n * 71 + i * 29
				b.dreamed = true
				t.bitizens.add(b)
				t.hire(r, b)
			for sl in lg.slots:
				sl["state"] = lg.State.EMPTY
				sl["units"] = 0
			if n % 3 == 1:
				lg.place_order(0)

				lg.set_left(0, lg.effective_minutes(0) * 30.0)
			elif n % 3 == 2:
				lg.slots[0]["state"] = lg.State.READY
			n += 1
		t._process(0.0), 



	"tower_imperial": func(t):
		_no_tutorial(t)
		var imp: = -1
		for r in (t._floors as Array).size():
			if t._floors[r]["logic"] != null and t._floors[r]["logic"].is_imperial():
				imp = r
				break
		if imp < 0:
			push_error("tower_imperial: the fixture tower has no Imperial level")
			return
		t._scroll_toward(t._camera_aim_for(t._floors[imp]["holder"].position.y))
		for i in 30:
			await _idle(t)
		t._process(0.0), 

	"planet_info": func(t):
		_no_tutorial(t)
		t.open_planet_info(0), 

	"dress": func(t):
		_no_tutorial(t)
		var b: = _a_bitizen(t)
		b.race = "human"
		t.open_dress(b), 


	"costume_shop": func(t):
		_no_tutorial(t)
		var b: = _a_bitizen(t)
		b.race = "human"
		Costumes.add(t._save.costumes, "Atat-pilot", 1)
		Costumes.add(t._save.costumes, "impGunner", 1)
		t.open_costume_shop(b), 


	"hire": func(t):
		_no_tutorial(t)
		var shop: = _a_shop(t)
		for i in 9:
			var b: = BitizenInfo.new()
			b.seed_value = 1000 + i * 137
			for r in (t._floors as Array).size():
				if t._floors[r]["logic"].is_residential():
					b.home_floor = r
					break
			t.bitizens.add(b)
		if shop >= 0:
			t._open_hire(t._floors[shop]["logic"], shop, null), 
	"menu": func(t):
		_no_tutorial(t)
		t._open_menu(), 
	"settings": func(t):
		_no_tutorial(t)
		t._open_settings(), 






	"experimental": func(t):
		_no_tutorial(t)
		t._open_menu()
		t.hub_push("menu")
		t.open_experimental(), 



	"experimental_open": func(t):
		_no_tutorial(t)
		t._open_menu()
		t.hub_push("menu")
		t.open_experimental()
		for n_e in t._experimental._panel.get_children():
			if n_e is Button and (n_e as Button).has_meta("experimental_plate"):
				(n_e as Button).pressed.emit()
				break, 










	"experimental_chosen": func(t):
		_no_tutorial(t)






		Settings.EXPERIMENTAL_SUSPENDED = false
		Settings.path = "user://settings_shot_probe.json"
		if FileAccess.file_exists(Settings.path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(Settings.path))
		Settings._reset_for_test()
		Settings.set_value(Settings.EXP_MARCH_COOLDOWN, 600.0)
		Settings.apply()
		t._open_menu()
		t.hub_push("menu")
		t.open_experimental()
		for n_c in t._experimental._panel.get_children():
			if n_c is Button and (n_c as Button).has_meta("experimental_drop"):
				(n_c as Button).pressed.emit()
				break, 





	"settings_help": func(t):
		_no_tutorial(t)
		t._open_menu()
		t._open_settings()
		t._settings._act("help"), 



	"backup": func(t):
		_no_tutorial(t)
		t._open_menu()
		t._open_settings()
		t._settings._act("backup"), 




	"reset_warn": func(t):
		_no_tutorial(t)
		t._open_menu()
		t._open_settings()
		t._settings._act("reset"), 


	"about": func(t):
		_no_tutorial(t)
		t._open_menu()
		t._open_settings()
		t._settings._act("about"), 



	"about_closed": func(t):
		_no_tutorial(t)
		t.hub_push("menu")
		t._open_settings()
		t._settings._act("about")
		t._about.close(), 

	"menu_badge": func(t):
		_no_tutorial(t)
		t._save.holonet_badge = 12
		t._open_menu(), 
	"store": func(t):
		_no_tutorial(t)
		t._open_store(), 


	"inventory": func(t):
		_no_tutorial(t)
		t._save.crafting["87:0"] = 5
		t._save.crafting["87:1"] = 3
		t._open_inventory(), 
	"lift_shop": func(t):
		_no_tutorial(t)
		t._open_elevator_shop(), 


	"droids": func(t):
		_no_tutorial(t)
		t.bux = 500

		t._save.droids_rescan_at = Time.get_unix_time_from_system()
		t._open_droids(), 


	"droids_priced": func(t):
		_no_tutorial(t)
		t.bux = 500
		t._save.droids_rescan_at = Time.get_unix_time_from_system()
		t._save.bronze_window_at = Time.get_unix_time_from_system()
		t._save.bronze_runs = 1
		t._open_droids(), 

	"droids_rescan": func(t):
		_no_tutorial(t)
		t.bux = 500
		t._save.droids_rescan_at = Time.get_unix_time_from_system() - 4.0 * 60.0 - 1.0
		for tier in (t._save.droids as Array).size():
			(t._save.droids[tier] as Dictionary)["ends_at"] = 0.0
		t._open_droids(), 
	"bank": func(t):
		_no_tutorial(t)
		t._open_bank(), 
	"missions": func(t):
		_no_tutorial(t)
		t._open_missions(), 



	"holonet": func(t):
		_no_tutorial(t)
		_some_bitizens(t)
		var now: float = Time.get_unix_time_from_system()
		var rng: = RandomNumberGenerator.new()
		rng.seed = 90210
		var ages: Array = [30.0, 300.0, 7500.0, 161.0 * 86400.0 + 13.0 * 3600.0]
		var feed: Array = []
		for i in ages.size():
			var who: BitizenInfo = t.bitizens.all[i % (t.bitizens.all as Array).size()]
			var e: Dictionary = Holonet.entry(Holonet.RANDOM, "", who, now - float(ages[i]), rng)
			if not e.is_empty():
				feed.append(e)
		t._save.holonet = feed
		t._open_holonet(), 


	"lobby": func(t):
		_no_tutorial(t)
		t._save.vips = [1, 2]
		t.bux = 40
		t._open_vip_lobby(), 



	"lobby_full": func(t):
		_no_tutorial(t)
		t._save.vips = [Vip.Kind.FLOORMOVER, Vip.Kind.CELEBRITY, Vip.Kind.REALESTATE, 
			Vip.Kind.UPGRADER, Vip.Kind.SUPPLY]
		t.bux = 40
		t._open_vip_lobby(), 


	"arrivals_door": func(t):
		_no_tutorial(t)
		t._save.vips = []
		t.animate_figures = false
		t._restaff(t._arrivals_floor_row())
		t.animate_figures = true
		t.bank_vip(Vip.Kind.CELEBRITY)
		var lobby: int = t._arrivals_floor_row()
		for _i in 600:
			await process_frame
			var seen: = false
			for c in (t._floor_holders[lobby] as Node).get_children():
				if c is Resident and c.has_meta("vip"):
					seen = (c as Resident)._x > t.VISITOR_ENTER_X + 6.0
			if seen:
				break, 
	"tower": func(t):



		_no_tutorial(t), 











	"imp_badge_gt": func(t):
		_no_tutorial(t)
		for r in (t._floors as Array).size():
			var lg = t._floors[r]["logic"]
			if str(lg.floor_uid) != "floor087":
				continue
			lg.place_order(0)
			lg.set_left(0, lg.effective_minutes(0) * 30.0)
			t._process(0.0)
			t._scroll = clampf(t._camera_aim_for(float(t._floors[r]["top"])), 
				t._scroll_min(), t._scroll_max())
			break, 
	"imperial_header": func(t):
		_no_tutorial(t)
		for f_any in t._floors:
			var lg = (f_any as Dictionary)["logic"]
			if lg.is_imperial():
				lg.place_order(0)
				lg.set_left(0, lg.effective_minutes(0) * 30.0)
				break
		t._set_scroll(t._scroll_min()), 

	"site_badge": func(t):
		_no_tutorial(t)
		t._set_scroll(t._scroll_max()), 







	"vip_decorator": func(t):
		_no_tutorial(t)
		_pin_event(t, "de001")
		t.show_vip_roulette(Vip.Kind.DECORATOR)
		for _i in 50:
			await t.get_tree().process_frame, 

	"lobby_decorator": func(t):
		_no_tutorial(t)
		_pin_event(t, "de001")
		t._save.vips = [Vip.Kind.DECORATOR, Vip.Kind.CELEBRITY, Vip.Kind.UPGRADER]
		t.bux = 40
		t._open_vip_lobby(), 








	"decor_event_devlog": func(t):
		_no_tutorial(t)
		_pin_event(t, "de001")
		t._save.decor_free = true
		t._save.decor_collected = []
		t._save.decor_floors = []
		for i in 10:
			(t._save.decor_floors as Array).append("f%d" % i)
		t._open_decor_event(), 
	"decor_tower": func(t):
		_no_tutorial(t)
		_pin_event(t, "de001")



		var n: = 0
		for r in (t._floors as Array).size():
			var lg = t._floors[r]["logic"]
			if lg.is_residential() or lg.is_imperial() or (lg.products as Array).is_empty():
				continue
			for i in 3:
				var b: = BitizenInfo.new()
				b.seed_value = 7300 + n * 131 + i * 41
				b.dreamed = true
				t.bitizens.add(b)
				t.hire(r, b)
			for sl in (lg.slots as Array).size():
				lg.slots[sl]["state"] = lg.State.SELLING
				lg.slots[sl]["units"] = int(lg.capacity(sl) * 0.7)
			n += 1
		t._save.decor_floors = []
		for r in (t._floors as Array):
			var uid: = str((r as Dictionary).get("uid", ""))
			if uid != "":
				(t._save.decor_floors as Array).append(uid)
				var a = (r as Dictionary).get("art")
				if a != null and is_instance_valid(a):
					a.set_decorated(true, t.active_event()), 
}



func _walk(n: Node) -> Array:
	var out: Array = [n]
	for c in n.get_children():
		out.append_array(_walk(c))
	return out


func _idle(_t) -> void :
	for _i in 3:
		await process_frame









func _some_bitizens(t) -> void :
	var home: = -1
	var shops: Array = []
	for r in (t._floors as Array).size():
		if t._floors[r]["logic"].is_residential():
			if home < 0:
				home = r
		elif int(t._floors[r]["logic"].floor_type) <= 3:
			shops.append(r)
	for i in 6:
		var b: = BitizenInfo.new()
		b.seed_value = 4200 + i * 137
		b.first_name = ["Bail", "Fay", "Guri", "Falon", "Luke", "Roganda"][i]
		b.last_name = ["Antilles", "Tharen", "Dunwell", "Tambor", "Celchu", "Shrike"][i]
		b.home_floor = home
		t.bitizens.add(b)

		if i >= 2 and not shops.is_empty():
			t.hire(int(shops[(i - 2) % shops.size()]), b)


func _a_bitizen(t) -> BitizenInfo:
	if not (t.bitizens.all as Array).is_empty():
		return t.bitizens.all[0]
	var b: = BitizenInfo.new()
	b.seed_value = 90210
	b.first_name = "Bail"
	b.last_name = "Antilles"
	for r in (t._floors as Array).size():
		if t._floors[r]["logic"].is_residential():
			b.home_floor = r
			break
	t.bitizens.add(b)
	return b



func _a_shop(t) -> int:
	for r in (t._floors as Array).size():
		var lg = t._floors[r]["logic"]
		if not lg.is_residential() and not lg.is_imperial() and not (lg.products as Array).is_empty():
			return r
	return -1







var _seeds: = {


	"assignments": func(sv): _seed_imperial(sv), 
	"assignments_blocked": func(sv): _seed_blocked(sv), 
	"assignments_done": func(sv): _seed_imperial(sv), 
	"assign_story": func(sv): _seed_imperial(sv), 
	"crafting": func(sv): _seed_imperial(sv), 


	"crafting_gt": func(sv): _seed_interrogation(sv), 
	"imp_badge_gt": func(sv): _seed_interrogation(sv), 
	"imperial_header": func(sv): _seed_imp_header(sv), 
	"tower_imperial": func(sv): _seed_imperial(sv), 
	"site_badge": func(sv): _seed_imp_header(sv), 
	"decor_tower": func(sv): _seed_decor_tower(sv), 
}




func _seed_decor_tower(sv) -> void :
	for uid in ["floor001", "floor003", "floor006", "floor009", "floor011", "floor013", 
			"floor020", "floor030", "floor040", "floor150"]:
		if not (sv.built as Array).has(uid):
			(sv.built as Array).append(uid)




func _seed_imp_header(sv) -> void :
	for uid in ["floor001", "floor003", "floor006", "floor039", "floor082"]:
		if not (sv.built as Array).has(uid):
			(sv.built as Array).append(uid)
	var total: float = 6.0 * 3600.0
	sv.building = [{"uid": "floor009", "type": 0, 
		"ends_at": Time.get_unix_time_from_system() + total / 3.0, "total": total}]





func _seed_imperial(sv) -> void :
	for uid in ["floor001", "floor003", "floor006", "floor009", "floor011", "floor013", 
			"floor020", "floor030", "floor040", "floor150", "floor082", "floor084"]:
		if not (sv.built as Array).has(uid):
			(sv.built as Array).append(uid)
	var now: = Time.get_unix_time_from_system()
	sv.assign_ready = [now - 10.0, now + 600.0, now + 600.0]







func _seed_blocked(sv) -> void :
	var built: Array = sv.built
	for uid in ["floor087"]:
		if not built.has(uid):
			built.append(uid)
	for i in 40:
		var uid: = "floor%03d" % (i + 1)
		if uid != "floor087" and not built.has(uid):
			built.append(uid)
	var now: = Time.get_unix_time_from_system()
	sv.assign_ready = [now - 10.0, now - 10.0, now - 10.0]
	sv.assignments = ["", "", ""]
	sv.assignment = ""


func _seed_interrogation(sv) -> void :
	for uid in ["floor001", "floor003", "floor006", "floor009", "floor011", "floor013", 
			"floor020", "floor030", "floor040", "floor150", "floor087"]:
		if not (sv.built as Array).has(uid):
			(sv.built as Array).append(uid)





	sv.coins = 86034


func _initialize() -> void :
	var argv: = OS.get_cmdline_user_args()
	var want: String = argv[0] if argv.size() > 0 else "tower"
	var out: String = argv[1] if argv.size() > 1 else "shot.png"
	if not _shots.has(want) and not want.begins_with("dlg_")\
	and not (want.begins_with("tut_") and want.substr(4).is_valid_int()):
		print("no such screen: %s\nknown: %s" % [want, ", ".join(PackedStringArray(_shots.keys()))])
		quit(1)
		return









	if argv.has("notch") or argv.has("power"):
		Settings.path = "user://settings_shot.json"
		if FileAccess.file_exists(Settings.path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(Settings.path))
		Settings._reset_for_test()
	if argv.has("notch"):
		SafeArea.override = Vector4(0.0, 96.0, 0.0, 48.0)
		SafeArea.refresh()
		Settings.set_value(Settings.EXP_CAMERA_NOTCH, 1.0)





	if argv.has("power"):
		Settings.set_value(Settings.EXP_POWER_SAVER, 1.0)

	SaveGame.path = "user://shot_save.json"
	if FileAccess.file_exists(SaveGame.path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveGame.path))






	if _seeds.has(want):
		var sv: = SaveGame.new()
		(_seeds[want] as Callable).call(sv)
		sv.save()
	await _take(want, out)




var TUT_SETTLE: = 20




func _raise_dialog(t, which: String) -> void :


	var noop: = func() -> void :
		return
	match which:
		"level_added":


			while t.level_count() <= 3:
				t.coins = 99999999
				var av: Array = t._rules.available_types(t._owned_uids(), t.level_count(), 
					t._imperial_unlocked())
				if av.is_empty():
					break
				t._build_type(int(av[0]))
				for s_any in (t._save.building as Array):
					(s_any as Dictionary)["ends_at"] = 0.0
				t._tick_construction()
			t._say_level_added()
		"level_completed":
			t._notice(t.loc("kLevelCompletedTitle", "Level Completed!"), 
				t.loc("kLevelCompleted", "Your new level is ready!"))
		"new_species":
			t._notice(t.loc("kUnlockSpeciesTitle", "New Species!"), 
				t.loc("kUnlockSpecies", "You have unlocked a new Species!"))
		"got_achievement":
			t._notice(t.loc("kAchievUnlockedTitle", "Got Achievement!"), 
				t.loc("kAchievement_01", "Achievement"))
		"tds_tip":
			t._notice(t.loc("kTTTip!sTitle", "Tiny Death Star Tip!"), 
				t.loc("tips_11", "Tip"))
		"bitizen_busy":





			t.ask("kCannotBeEvictedWhileRestockingTitle", "Bitizen Busy", 
				t.loc("kScannotBeReassigned", 
					"%1$s cannot be reassigned while the %2$s is ordering products.")
					.replace("%1$s", "Bail Antilles").replace("%2$s", "MOS ESPA CAFE")
				+ " " + t.loc("kHurryProduction?", 
					"Hurry production of %1$s at a cost of %2$d Imperial Bux?")
					.replace("%1$s", "Blue Milk").replace("%2$d", "1"), 
				noop)
		"not_enough_credits":
			t._notice(t.loc("kNotEnoughCoinsToBuildFloorTitle", "Not Enough Credits"), 
				t.loc("kNotEnoughCoinsToBuildFloor", "You do not have enough Credits."))
		"hire_confirm":
			t.ask("kHireTitle", "Hire", t.loc("kHireBit?", "Hire this bitizen?"), noop)
		"new_level_coins":
			t.ask("kNewFloorTitle", "New Level", 
				t.loc("kBuyFloorCoins?", "Build this level?"), noop)

		"droid_return":
			t.notice_droid_returned()
		"level_done":
			t._say_level_completed(t._floors[1]["logic"], "ZANBAR APTS")
		"moved_in":
			var b = load("res://bitizen_info.gd").new()
			b.seed_value = 12345
			t._say_moved_in(b, 2)
		_:
			t._notice(which.to_upper(), "no builder for this dialog yet")


func _take(want: String, out: String) -> void :
	var tower: Control = load("res://tower.tscn").instantiate()






	tower.calendar_events = false
	root.add_child(tower)
	await process_frame
	await process_frame
	tower.finder_enabled = false










	if OS.get_cmdline_user_args().has("notch") or OS.get_cmdline_user_args().has("power"):
		_no_tutorial(tower)
		tower._apply_power_saver()
		tower._refit()
		await process_frame
	if OS.get_cmdline_user_args().has("split"):
		tower.split_enabled = true




		_no_tutorial(tower)
		tower._refit()
		await process_frame


	tower._spawn_t = -1000000000.0
















	if tower._welcome != null and is_instance_valid(tower._welcome) and want != "welcome":
		tower._welcome.close_view()
		await process_frame
	for _i in SETTLE_FRAMES:
		await process_frame





	if want.begins_with("dlg_"):
		_no_tutorial(tower)
		await _idle(tower)
		_raise_dialog(tower, want.substr(4))
		for _i in 30:
			await process_frame
	elif want.begins_with("tut_") and want.substr(4).is_valid_int():
		_no_tutorial(tower)
		var tv = tower.open_tutorial_step(int(want.substr(4)), false)










		for _i in TUT_SETTLE:
			await process_frame





		if tv != null and is_instance_valid(tv) and "_elapsed" in tv:
			tv._elapsed = 999.0
		for _i in 6:
			await process_frame
	else:
		await (_shots[want] as Callable).call(tower)
	for _i in SETTLE_FRAMES:
		await process_frame

	var img: Image = root.get_texture().get_image()
	img.save_png(out)
	print("%s -> %s  (%dx%d)" % [want, out, img.get_width(), img.get_height()])
	quit(0)












static func _pin_event(t, uid: String) -> void :


	var forced: = OS.get_environment("SHOT_EVENT")
	if forced != "":
		t.debug_event = forced


	var when : = OS.get_environment("SHOT_DATE")
	if when != "":
		GameEvent.set_now(GameEvent.parse_date( when ))
	if str(t.debug_event) == "":
		t.debug_event = uid
