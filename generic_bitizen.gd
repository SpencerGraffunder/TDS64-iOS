extends Node2D


















const CELL: = 24
const WALK_FPS: = 4.0
const BOB_MS: = 500
const BLINK_HIDE_MS: = 200
const TALK_MS: = 1000










const DRAW_ORDER: = [
	"feet", "pants", "body", "shirt", "bodyItem1", "bodyItem2", 
	"head", "eyes", "mouth", "faceItem1", "faceItem2", "hatHair", 
]




const BOBBING: = ["head", "eyes", "mouth", "faceItem1", "faceItem2", "hatHair"]

var race: = ""
var _tex: Texture2D
var _meta: Dictionary


















static var _race_meta: Dictionary = {}







































static var _race_tex: Dictionary = {}
var _feet: Sprite2D
var _feet_frames: Array = []


var _feet_fps: = WALK_FPS


var _looping: Array = []
var _loop_t: = 0.0
var _foot: = 0
var _t: = 0.0
var _eyes: Sprite2D
var _mouth: Sprite2D
var _talking: = false
var _bob: = 0
var _bob_t: = 0.0
var _base_pos: = {}



var walking: = false

var costume: = ""


var rolled: Dictionary = {}

var _costume_frames: = {}


var _costume_full: = false

var _costume_frame_sets: = {}






var _costume_feet: = Color.WHITE
var _costume_has_feet: = false











func generate(race_name: String, seed_value: int, female: = false, costume_key: = "", 
		identity_seed: = 0) -> bool:
	race = race_name



	costume = costume_key if Costumes.can_wear(race_name) else ""
	_costume_frames = {}
	_costume_frame_sets = {}
	_costume_full = false
	_costume_has_feet = false
	if costume != "":
		var c: = Costumes.by_key(costume)
		if c.is_empty():
			costume = ""
		else:
			_costume_full = bool(c.get("full_body", false))
			if str(c.get("head", "")) != "":
				_costume_frames["hatHair"] = str(c["head"])
			if str(c.get("body", "")) != "":
				_costume_frames["shirt"] = str(c["body"])



			for slot_c in (c.get("slots", {}) as Dictionary):
				var fr: Array = (c["slots"] as Dictionary)[slot_c]
				if not fr.is_empty():
					_costume_frame_sets[slot_c] = fr
			var boots: = str(c.get("feet", ""))
			if boots != "" and boots.is_valid_html_color():
				_costume_feet = Color(boots)
				_costume_has_feet = true






	if not _race_tex.has(race):
		var meta_path: = "res://assets/races/%s.json" % race
		var tex_path: = "res://assets/races/%s.png" % race
		if not (FileAccess.file_exists(meta_path) and ResourceLoader.exists(tex_path)):
			return false






		var tex: Texture2D = load(tex_path)
		if tex == null:
			return false
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(meta_path))
		_race_meta[race] = parsed if parsed is Dictionary else {}
		_race_tex[race] = tex
	_meta = _race_meta[race]
	_tex = _race_tex[race]

	var rng: = RandomNumberGenerator.new()
	rng.seed = seed_value



	var keep: Dictionary = {}
	if identity_seed != 0 and identity_seed != seed_value:
		keep = _group_rolls(identity_seed)


	var colours: = {}
	for g in _meta.get("colorGroups", {}):
		colours[g] = _roll_colour(_meta["colorGroups"][g], rng)
		if (keep.get("c", {}) as Dictionary).has(g) and _is_permanent(_meta["colorGroups"][g]):
			colours[g] = keep["c"][g]













	var frame_groups: = {}
	for slot in DRAW_ORDER:
		var spec_g: Variant = _meta.get("parts", {}).get(slot)
		if spec_g == null:
			continue
		var fg: = str((spec_g as Dictionary).get("randomFrameGroup", ""))
		if fg != "" and not frame_groups.has(fg):
			frame_groups[fg] = rng.randi()
			if (keep.get("f", {}) as Dictionary).has(fg)\
			and _is_permanent(_meta.get("frameGroups", {}).get(fg, {})):
				frame_groups[fg] = keep["f"][fg]

	rolled = {"c": colours.duplicate(), "f": frame_groups.duplicate()}
	for slot in DRAW_ORDER:
		var spec: Variant = _meta.get("parts", {}).get(slot)
		if spec == null:
			continue
		_add_slot(slot, spec, colours, rng, female, frame_groups)









	for slot_top in _costume_frame_sets:
		if slot_top == "feet":
			continue
		var n_top: = get_node_or_null(NodePath(str(slot_top)))
		if n_top != null:
			move_child(n_top, -1)

	if _mouth != null:
		_mouth.visible = false
	return get_child_count() > 0






func _ready() -> void :
	_blink_loop()
	_talk_loop()









func _alive() -> bool:
	return is_inside_tree() and get_tree() != null

func _blink_loop() -> void :
	while true:
		if not _alive():
			return
		await get_tree().create_timer(randf_range(1.5, 5.0)).timeout
		if _eyes == null or _talking:
			continue
		_eyes.visible = false
		if not _alive():
			return
		await get_tree().create_timer(BLINK_HIDE_MS / 1000.0).timeout
		if _eyes != null and not _talking:
			_eyes.visible = true








func _talk_loop() -> void :
	while true:
		if not _alive():
			return
		await get_tree().create_timer(randf_range(3.0, 9.0)).timeout
		if _mouth == null:
			continue
		_talking = true
		_mouth.visible = true
		if _eyes != null:
			_eyes.visible = false
		if not _alive():
			return
		await get_tree().create_timer(TALK_MS / 1000.0).timeout
		_mouth.visible = false
		if _eyes != null:
			_eyes.visible = true
		_talking = false


static func _is_permanent(group: Variant) -> bool:
	return group is Dictionary and bool((group as Dictionary).get("permanent", false))




func _group_rolls(seed_value: int) -> Dictionary:
	var r: = RandomNumberGenerator.new()
	r.seed = seed_value
	var c: = {}
	for g in _meta.get("colorGroups", {}):
		c[g] = _roll_colour(_meta["colorGroups"][g], r)
	var f: = {}
	for slot in DRAW_ORDER:
		var spec_g: Variant = _meta.get("parts", {}).get(slot)
		if spec_g == null:
			continue
		var fg: = str((spec_g as Dictionary).get("randomFrameGroup", ""))
		if fg != "" and not f.has(fg):
			f[fg] = r.randi()
	return {"c": c, "f": f}


func _roll_colour(group: Dictionary, rng: RandomNumberGenerator) -> Color:
	var opts: Array = group.get("randomColorOptions", [])
	if not opts.is_empty():
		return Color(str(opts[rng.randi() % opts.size()]))
	if group.get("randomColors", false):

		return Color.from_hsv(rng.randf(), rng.randf_range(0.35, 0.9), 
			rng.randf_range(0.45, 0.95))
	return Color.WHITE


















const COSTUME_HIDES: = ["pants", "shirt", "bodyItem1", "bodyItem2", "hatHair", "faceItem1", 
	"faceItem2", "head"]
















const COSTUME_HIDES_TORSO: = ["bodyItem1", "bodyItem2"]



func _add_slot(slot: String, spec: Dictionary, colours: Dictionary, 
						rng: RandomNumberGenerator, female: bool, frame_groups: = {}) -> void :
	var frames: Array = []
	var group: String = str(spec.get("randomColorGroup", ""))



	if _costume_frame_sets.has(slot):


		frames = (_costume_frame_sets[slot] as Array).duplicate()
		group = ""
	elif _costume_frames.has(slot):
		frames = [str(_costume_frames[slot])]
		group = ""
	elif _costume_full and COSTUME_HIDES.has(slot):
		return
	elif costume != "" and COSTUME_HIDES_TORSO.has(slot):
		return


	if frames.is_empty():
		var sets: Array = spec.get("frameSets", [])
		if sets.is_empty():

			frames = [slot]
		else:
			var allowed: Array = []
			for fs in sets:
				if fs.get("femaleOnly", false) and not female:
					continue
				if fs.get("maleOnly", false) and female:
					continue
				allowed.append(fs)
			if allowed.is_empty():
				return

			var fg_s: = str(spec.get("randomFrameGroup", ""))
			var pick: int = int(frame_groups[fg_s]) if frame_groups.has(fg_s) else rng.randi()
			var chosen: Dictionary = allowed[pick % allowed.size()]
			frames = chosen.get("frames", [])

			group = str(chosen.get("randomColorGroup", group))

	var cells: Array = []
	for f in frames:
		var fm: Variant = _meta.get("frames", {}).get(str(f))
		if fm != null:
			cells.append(int(fm["cell"]))
	if cells.is_empty():
		return

	var s: = Sprite2D.new()
	s.centered = false
	s.texture = _atlas_for(cells[0])
	if group != "" and colours.has(group):
		s.modulate = colours[group]



	if slot == "feet" and _costume_has_feet and not _costume_frame_sets.has("feet"):
		s.modulate = _costume_feet
	add_child(s)

	s.name = slot
	_base_pos[slot] = s.position













	if slot == "feet" and cells.size() > 1:
		_feet = s
		_feet_frames = cells
		_feet_fps = float(spec.get("fps", WALK_FPS))
	elif cells.size() > 1:
		_looping.append({"node": s, "cells": cells, 
			"fps": maxf(1.0, float(spec.get("fps", WALK_FPS))), "at": -1})
	elif slot == "eyes":
		_eyes = s
	elif slot == "mouth":
		_mouth = s


func _atlas_for(cell: int) -> AtlasTexture:
	var at: = AtlasTexture.new()
	at.atlas = _tex
	at.region = Rect2(cell * CELL, 0, CELL, CELL)
	return at


func _process(delta: float) -> void :

	if not _looping.is_empty():
		_loop_t += delta
		for e_any in _looping:
			var e: Dictionary = e_any
			var n: Sprite2D = e["node"]
			if n == null or not is_instance_valid(n):
				continue
			var cells_l: Array = e["cells"]
			var want_l: int = int(_loop_t * float(e["fps"])) % cells_l.size()
			if want_l != int(e["at"]):
				e["at"] = want_l
				n.texture = _atlas_for(int(cells_l[want_l]))

	if _feet != null and _feet_frames.size() > 1:



		var want: = 0
		if walking:
			_t += delta
			want = int(_t * _feet_fps) % _feet_frames.size()
		if want != _foot:
			_foot = want
			_feet.texture = _atlas_for(_feet_frames[_foot])



	_bob_t += delta
	var b: = (int(_bob_t * 1000.0 / BOB_MS) % 2) if walking else 0
	if b != _bob:
		_bob = b
		for slot in BOBBING:
			var n: = get_node_or_null(NodePath(slot)) as Sprite2D
			if n != null:
				n.position = _base_pos.get(slot, Vector2.ZERO) + Vector2(0, _bob)
