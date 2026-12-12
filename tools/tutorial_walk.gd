
































extends SceneTree

func _init() -> void :










	var save_path: = ProjectSettings.globalize_path(SaveGame.path)
	if FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(save_path)
	var t: Control = load("res://tower.tscn").instantiate()
	root.add_child(t)
	await process_frame
	await process_frame
	t.relayout_on_change = false
	var rows: Array = t.tutorial_steps()
	print("step | handlers                          | effect")
	for i in rows.size():
		var r: Dictionary = rows[i]
		var hs: Array = []
		for h in r.get("handlers", []):
			if str(h) != "ShowNextStepCallback":
				hs.append(str(h))
		if hs.is_empty():
			continue

		t._lift._carrying = {}
		t._lift._waiting = []
		var coins0: int = t.coins
		var bux0: int = t.bux
		t.tutorial._clear_arrows()
		t.tutorial.jump_to(i)
		for h in hs:
			t.tutorial._run(h)
		await process_frame
		var fx: Array = []
		if t.coins != coins0:
			fx.append("coins %+d" % (t.coins - coins0))
		if t.bux != bux0:
			fx.append("bux %+d" % (t.bux - bux0))
		if not (t._lift._waiting as Array).is_empty():
			fx.append("rider->L%d" % t.level_of_row(int((t._lift._waiting[0] as Dictionary)["to"])))
		if t.tutorial.has_arrow():
			fx.append("arrow")





		if t._close_disabled:
			fx.append("X LATCHED OFF")
		elif t._close_btn != null and not t._close_btn.visible:
			fx.append("noX")
		print("  %2d | %-33s | %s" % [i + 1, ", ".join(hs), 
			"—" if fx.is_empty() else ", ".join(fx)])
	quit()
