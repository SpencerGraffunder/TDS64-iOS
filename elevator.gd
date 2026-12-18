extends Node2D



























signal controls_opened
signal rider_boarded(rider: Dictionary)
signal rider_delivered(rider: Dictionary)




signal rider_arriving(rider: Dictionary)



signal special_offered(rider: Dictionary, row: int)
























const SPEED_FLOORS_PER_SEC: = 1.25


const BASE_ELEV_SPEED: = 4.0


var speed: = SPEED_FLOORS_PER_SEC




























































const RAMP_SECONDS: = 0.5

const DECAY_PER_FRAME: = 0.9
const ORIGINAL_FPS: = 60.0

const HOMING_PER_SEC: = ORIGINAL_FPS / 20.0

const VEL_EPSILON: = 0.02

const COAST_TAU: = -1.0 / (ORIGINAL_FPS * log(DECAY_PER_FRAME))



































const DOOR_RECT: = Rect2(7, 22, 15, 30)




const DOOR_SECONDS: = 1.0





const DOOR_PAUSE: = 0.5








const BOARD_PAUSE: = 1.0






















const END_OF_SHAFT_DIM: = Color(0.55, 0.55, 0.6)













const BLINK_SRC: = Vector2(64, 64)
const BLINK_HALF: = 0.75

enum Door{IDLE, OPENING, WAITING, HIDDEN, CLOSING}



















const CAR_H: = 89
const CAR_STAND_FROM_BOTTOM: = 37
const LEVEL_H: = 48
const LEVEL_STAND_FROM_BOTTOM: = 2
const BITIZEN_H: = 24






const HEAD_INSET: = 5

var floor_count: = 1
var floor_height: = 0.0
var arrivals: = 0


var level_of: = Callable()

var _car: Sprite2D
var _waiting: Array = []
var _carrying: Dictionary = {}
var _pos: = 0.0
var _target: = 0.0
var _rider_node: Node2D
var _bubble: Node2D
var _returning: = false












const BTN_SRC: = Vector2(140, 124)

const FRAME_SRC: = Vector2(202, 314)
const BTN_GAP: = 8.0














const BTN_MARGIN: = 10.0

var _layer: CanvasLayer
var _btn_car: Button


const CAR_TAP_LAYER: = 11
var _car_tap_layer: CanvasLayer
var _btn_up: TextureButton
var _btn_down: TextureButton
var _controls_open: = false
var _frame: TextureRect
var _blink_up: TextureRect
var _blink_down: TextureRect
var _blink_t: = 0.0



var _arrow_tex: = {}
var _ui_scale: = 1.6


var _ui_bottom: = 0.0
var _held: = 0
var _vel: = 0.0
var _held_t: = 0.0
var _door: Door = Door.IDLE

var _leaving: Dictionary = {}
var _door_t: = 0.0
var _door_job: = ""
var _offered_at: = -1
var _door_sprite: Sprite2D

var _cars: Array = []

var _car_tier: = -1

var _car_content: = Rect2(0, 0, 28, 89)


























func remap_rows(remap: Callable) -> void :
	for r_any in _waiting:
		var d: Dictionary = r_any
		var nd: int = int(remap.call(int(d.get("to", -1))))
		if nd >= 0:
			d["to"] = nd
	for holder in [_carrying, _leaving]:
		var h: Dictionary = holder
		if h.is_empty():
			continue
		var was_to: int = int(h.get("to", -1))
		var nd2: int = int(remap.call(was_to))
		if nd2 < 0 or nd2 == was_to:
			continue
		h["to"] = nd2




		if h == _carrying and roundi(_target) == was_to:
			_target = float(nd2)
	if _offered_at >= 0:


		_offered_at = int(remap.call(_offered_at))


func resize_column(floors: int, arrivals_index: int, shift: int) -> void :
	floor_count = maxi(1, floors)
	arrivals = clampi(arrivals_index, 0, floor_count - 1)
	if shift == 0:
		return











	if bottom_row >= 0:
		bottom_row = clampi(bottom_row + shift, 0, floor_count - 1)
	var top: float = float(floor_count - 1)
	_pos = clampf(_pos + float(shift), 0.0, top)
	_target = clampf(_target + float(shift), 0.0, top)
	for r in _waiting:
		(r as Dictionary)["to"] = clampi(int((r as Dictionary).get("to", 0)) + shift, 
			0, floor_count - 1)
	if not _carrying.is_empty():
		_carrying["to"] = clampi(int(_carrying.get("to", 0)) + shift, 0, floor_count - 1)
	if not _leaving.is_empty():
		_leaving["to"] = clampi(int(_leaving.get("to", 0)) + shift, 0, floor_count - 1)
	if _offered_at >= 0:
		_offered_at = clampi(_offered_at + shift, 0, floor_count - 1)












	_place()


func setup(floors: int, fh: float, car_scale: float, arrivals_index: int) -> void :
	floor_count = maxi(1, floors)
	floor_height = fh
	arrivals = clampi(arrivals_index, 0, floor_count - 1)
	_pos = float(arrivals)
	_target = _pos
	_vel = 0.0

	var meta_path: = "res://assets/elevator/elevator.json"
	if not FileAccess.file_exists(meta_path):
		return
	var meta: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(meta_path))
	var cars: Array = meta.get("cars", [])
	if cars.is_empty():
		return
	_cars = cars
	_car = Sprite2D.new()
	_car.centered = false
	_car.scale = Vector2(car_scale, car_scale)
	add_child(_car)

	set_car(0)




	var px: = Image.create(1, 1, false, Image.FORMAT_RGBA8)
	px.set_pixel(0, 0, Color.WHITE)
	_door_sprite = Sprite2D.new()
	_door_sprite.texture = ImageTexture.create_from_image(px)
	_door_sprite.centered = false
	_door_sprite.modulate = Color(0, 0, 0)
	_door_sprite.visible = false
	_car.add_child(_door_sprite)

	_place()










func set_car(tier: int) -> void :
	if _car == null or _cars.is_empty():
		return
	var i: int = clampi(tier, 0, _cars.size() - 1)
	if i == _car_tier:
		return
	_car_tier = i
	var rec: Dictionary = _cars[i]
	_car.texture = load("res://assets/elevator/%s" % str(rec.get("file", "car0.png")))
	var c: Array = rec.get("content", [0, 0, 28, CAR_H])
	_car_content = Rect2(float(c[0]), float(c[1]), float(c[2]), float(c[3]))
	_place()
	_sync_ui()















func arrive(to_floor: int, special: = false, vip: = 0, unique: = 0, told: = false) -> void :
	_waiting.append({"to": to_floor, "special": special, "vip": vip, "unique": unique, 
		"told": told})

	_announce_front()







































func _bell() -> void :
	Sound.play("elevatorBell")
























func _announce_front() -> void :
	if _waiting.is_empty() or not _carrying.is_empty() or _returning:
		return
	if _door != Door.IDLE or not stopped() or int(roundf(_pos)) != arrivals:
		return
	var r: Dictionary = _waiting[0]
	if bool(r.get("spawned", false)):
		return
	r["spawned"] = true
	_raise_rider_note()
	_bell()



















func summon(to_floor: int, vip: int) -> bool:
	_waiting.push_front({"to": to_floor, "special": true, "vip": vip, "noted": true})





	_announce_front()
	return true


func waiting() -> int:
	return _waiting.size()








func unique_seeds() -> Array:
	var out: Array = []
	for r in _waiting:
		if int((r as Dictionary).get("unique", 0)) > 0:
			out.append(int((r as Dictionary)["unique"]))
	if int(_carrying.get("unique", 0)) > 0:
		out.append(int(_carrying["unique"]))
	return out



func rider_is_unique() -> bool:
	return int(_carrying.get("unique", 0)) > 0



func busy() -> bool:
	return not _carrying.is_empty()
















func free_for_spawn() -> bool:
	return _carrying.is_empty() and _waiting.is_empty() and _door == Door.IDLE and stopped()





func carried_kind() -> int:
	return int(_carrying.get("vip", 0))















func cancel_waiting_of_kind(kind: int) -> int:
	var before: int = _waiting.size()
	var kept: Array = []
	for r_any in _waiting:
		if int((r_any as Dictionary).get("vip", 0)) != kind:
			kept.append(r_any)
	_waiting = kept


	if _waiting.size() != before:
		_announce_front()
	return before - _waiting.size()









































func disembark() -> void :
	_carrying = {}
	_leaving = {}
	_offered_at = -1
	_door = Door.IDLE




	_controls_open = false


	_returning = true



	_door_job = ""



	_rider_note = false



	_sync_doors()
	set_rider_visual(null)


func has_rider() -> bool:
	return not _carrying.is_empty()



























func committed_rider() -> Dictionary:
	if not _carrying.is_empty():
		return _carrying
	return _waiting[0] if _boarding() else {}


func pending_rider() -> Dictionary:
	if not _carrying.is_empty():
		return _carrying
	return _waiting[0] if not _waiting.is_empty() else {}








func mark_rider_noted() -> void :
	if not _carrying.is_empty():
		_carrying["noted"] = true
	elif _boarding():
		(_waiting[0] as Dictionary)["noted"] = true





var vip_tap_hook: Callable = Callable()



func driving() -> bool:
	return _held != 0











var _rider_note: = false



func _raise_rider_note() -> void :
	_rider_note = true













func rider_note_shown() -> bool:
	var r: = pending_rider()
	if r.is_empty():
		return false
	if auto_lift_has(r):
		return false
	return _rider_note





















func usable() -> bool:
	if auto_lift_has(committed_rider()):
		return false
	return (has_rider() or _boarding()) and not _returning











func _boarding() -> bool:
	return _door != Door.IDLE and _door_job == "board" and not _waiting.is_empty()










































static var CONTROLS_LOCKED: = false






























static var AUTO_LIFT: = false










static func rider_has_destination(r: Dictionary) -> bool:
	if r.is_empty():
		return false
	if int(r.get("vip", 0)) != 0:
		return false
	return not bool(r.get("special", false)) or bool(r.get("told", false))






func auto_lift_has(r: Dictionary) -> bool:
	return AUTO_LIFT and rider_has_destination(r)












var bottom_row: = -1





func _bottom() -> float:
	if bottom_row < 0:
		return float(floor_count - 1)
	return float(clampi(bottom_row, 0, floor_count - 1))


func can_drive() -> bool:
	return usable() and _door_job != "deliver" and not CONTROLS_LOCKED


func destination() -> int:
	return int(_carrying.get("to", -1))


func stand_y() -> float:
	return float(CAR_H - CAR_STAND_FROM_BOTTOM)



func rider_state() -> Dictionary:
	return _carrying.duplicate(true)




func restore_rider(r: Dictionary) -> void :
	if r.is_empty():
		return
	_carrying = r.duplicate(true)
	_leaving = {}
	_door = Door.IDLE
	_door_job = ""
	_sync_doors()






	_raise_rider_note()
	rider_boarded.emit(_carrying)



	show_floor_label()







func rider_label() -> String:





	if not has_rider():
		return ""












	if bool(_carrying.get("special", false)) and not bool(_carrying.get("told", false)):
		return "?"
	if level_of.is_valid():
		return str(int(level_of.call(destination())))
	return str(floor_count - destination())


func set_rider_visual(n: Node2D) -> void :
	if _rider_node != null and is_instance_valid(_rider_node):
		_rider_node.queue_free()
	if _bubble != null and is_instance_valid(_bubble):
		_bubble.queue_free()
		_bubble = null
	_rider_node = n
	if n == null or _car == null:
		return
	var car_w: float = _car.texture.get_size().x if _car.texture != null else 28.0
	var rider_x: float = (car_w - BITIZEN_H) / 2.0
	_car.add_child(n)
	n.position = Vector2(rider_x, stand_y() - BITIZEN_H)












func show_floor_label() -> void :
	if _bubble != null and is_instance_valid(_bubble):
		_bubble.queue_free()
		_bubble = null
	if not has_rider() or _rider_node == null or not is_instance_valid(_rider_node) or _car == null:
		return
	var car_w: float = _car.texture.get_size().x if _car.texture != null else 28.0
	var rider_x: float = (car_w - BITIZEN_H) / 2.0
	_bubble = preload("res://speech_bubble.gd").new()
	_car.add_child(_bubble)
	_bubble.set_text(rider_label())
	_bubble.position = Vector2(
		roundf(rider_x + (BITIZEN_H - _bubble.width()) / 2.0), 
		stand_y() - BITIZEN_H + HEAD_INSET - _bubble.body_height())






func hold(dir: int) -> void :
	if not can_drive():
		return


	_committed = true

	_rider_note = false





	if dir != _held:
		Sound.lift_drive()


		_held_t = 0.0
	_held = dir


func release() -> void :
	if _held == 0:
		return
	_held = 0




	Sound.lift_release()






	_target = clampf(roundf(_pos + _vel * COAST_TAU), 0.0, _bottom())
	_held_t = 0.0













func rescale(car_scale: float, fh: float, ui_scale: float, bottom_margin: float) -> void :
	floor_height = fh
	if _car != null and is_instance_valid(_car):
		_car.scale = Vector2(car_scale, car_scale)
	if _layer != null and is_instance_valid(_layer):
		var was_open: bool = _controls_open


		for n in [_btn_car, _frame, _btn_up, _btn_down, _blink_up, _blink_down]:
			if n != null and is_instance_valid(n):
				n.get_parent().remove_child(n)
				n.queue_free()
		attach_ui(_layer, ui_scale, bottom_margin)
		open_controls(was_open)
	_place()


func attach_ui(layer: CanvasLayer, ui_scale: float, bottom_margin: float) -> void :
	_layer = layer
	_ui_scale = ui_scale
	_ui_bottom = bottom_margin
	var meta: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://assets/elevator/elevator.json"))
	var ctl: Dictionary = meta.get("controls", {})
	var tex: Texture2D = load("res://assets/elevator/controls.png")



	_btn_car = Button.new()
	_btn_car.flat = true
	_btn_car.focus_mode = Control.FOCUS_NONE
	_btn_car.modulate = Color(1, 1, 1, 0)















	_btn_car.pressed.connect( func() -> void :
		var asked: bool = vip_tap_hook.is_valid() and vip_tap_hook.call()
		var want: bool = true if asked else not _controls_open
		var dismissed: bool = _controls_open and not want
		open_controls(want)
		if dismissed:
			arm_auto_home())











	if _car_tap_layer == null or not is_instance_valid(_car_tap_layer):
		_car_tap_layer = CanvasLayer.new()
		_car_tap_layer.layer = CAR_TAP_LAYER
		layer.add_child(_car_tap_layer)
	_car_tap_layer.add_child(_btn_car)










	_frame = TextureRect.new()
	_frame.texture = _region(tex, ctl.get("ele_bttn_frame", {}))
	_frame.stretch_mode = TextureRect.STRETCH_SCALE
	_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.visible = false
	layer.add_child(_frame)

	_btn_up = _make_arrow(tex, ctl, "ele_top")
	_btn_down = _make_arrow(tex, ctl, "ele_bot")
	_arrow_tex = {
		"ele_top_normal": _region(tex, ctl.get("ele_top_normal", {})), 
		"ele_top_inactive": _region(tex, ctl.get("ele_top_inactive", {})), 
		"ele_bot_normal": _region(tex, ctl.get("ele_bot_normal", {})), 
		"ele_bot_inactive": _region(tex, ctl.get("ele_bot_inactive", {})), 
	}


	_btn_up.button_down.connect( func() -> void : hold(-1))
	_btn_down.button_down.connect( func() -> void : hold(1))
	_btn_up.button_up.connect(release)
	_btn_down.button_up.connect(release)
	layer.add_child(_btn_up)
	layer.add_child(_btn_down)



	_blink_up = _make_blink(tex, ctl, "ele_top")
	_blink_down = _make_blink(tex, ctl, "ele_bot")
	layer.add_child(_blink_up)
	layer.add_child(_blink_down)
	_sync_ui()































func _update_arrow_state(open: bool, col_x: float, mid_y: float, bh: float) -> void :
	if _blink_up == null or not is_instance_valid(_blink_up):
		return
	var target: = _target_floor()
	var near: = int(roundf(_pos))
	var above: bool = target >= 0 and target < near
	var up_inactive: = false
	var down_inactive: = false
	var up_blink: = false
	var down_blink: = false
	if _held < 0:
		down_inactive = above
	elif _held > 0:
		up_inactive = not above
	elif target >= 0 and target != near:
		if above:
			down_inactive = true
			up_blink = true
		else:
			up_inactive = true
			down_blink = true

	_btn_up.texture_normal = _arrow_tex.get(
		"ele_top_inactive" if up_inactive else "ele_top_normal")
	_btn_down.texture_normal = _arrow_tex.get(
		"ele_bot_inactive" if down_inactive else "ele_bot_normal")



	var bs: Vector2 = BLINK_SRC * _ui_scale
	var aw: float = BTN_SRC.x * _ui_scale
	_blink_up.size = bs
	_blink_down.size = bs
	_blink_up.position = Vector2(col_x + (aw - bs.x) * 0.5, 
		mid_y - bh - BTN_GAP * 0.5 + (bh - bs.y) * 0.5)
	_blink_down.position = Vector2(col_x + (aw - bs.x) * 0.5, 
		mid_y + BTN_GAP * 0.5 + (bh - bs.y) * 0.5)
	_blink_up.visible = open and up_blink
	_blink_down.visible = open and down_blink
	var a: = blink_alpha()
	_blink_up.modulate = Color(1, 1, 1, a)
	_blink_down.modulate = Color(1, 1, 1, a)





















func _target_floor() -> int:
	var r: Dictionary = committed_rider()
	return int(r.get("to", -1)) if not r.is_empty() else -1























func target_row() -> int:




	var pend: Dictionary = committed_rider()
	if not pend.is_empty() and bool(pend.get("special", false))\
	and not bool(pend.get("told", false)):
		return -1
	if not _controls_open:
		return -1

	var t: = _target_floor()
	return -1 if t == arrivals else t







func blink_alpha() -> float:
	var half: = BLINK_HALF
	var t: float = fposmod(_blink_t, half * 2.0)
	return t / half if t <= half else 2.0 - t / half





static func controls_meta() -> Dictionary:
	var meta: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://assets/elevator/elevator.json"))
	if meta == null:
		return {}
	return meta.get("controls", {})


func _make_arrow(tex: Texture2D, ctl: Dictionary, key: String) -> TextureButton:
	var b: = TextureButton.new()
	b.focus_mode = Control.FOCUS_NONE
	b.ignore_texture_size = true
	b.stretch_mode = TextureButton.STRETCH_SCALE
	b.size = BTN_SRC * _ui_scale
	if tex != null:
		b.texture_normal = _region(tex, ctl.get(key + "_normal", {}))
		b.texture_pressed = _region(tex, ctl.get(key + "_pressed", {}))
		b.texture_disabled = _region(tex, ctl.get(key + "_inactive", {}))
	return b


func _make_blink(tex: Texture2D, ctl: Dictionary, key: String) -> TextureRect:
	var r: = TextureRect.new()
	r.stretch_mode = TextureRect.STRETCH_SCALE
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.visible = false
	if tex != null:
		r.texture = _region(tex, ctl.get(key + "_blink", {}))
	return r


func _region(tex: Texture2D, f: Dictionary) -> Texture2D:
	if f.is_empty():
		return null
	var at: = AtlasTexture.new()
	at.atlas = tex
	var r: Array = f["rect"]
	at.region = Rect2(r[0], r[1], r[2], r[3])
	return at













var _committed: = false



func open_controls(open: bool) -> void :
	var was: = _controls_open
	_controls_open = open
	if open:




		stop_auto_home()
		_committed = false


		if not was:
			Sound.play("activateElevator")





			controls_opened.emit()





















const AUTO_HOME_DELAY: = 1.0
var _auto_home_t: = -1.0











var _auto_homed: = false




func came_home_by_itself() -> bool:
	return _auto_homed



func clear_auto_home_flag() -> void :
	_auto_homed = false


func arm_auto_home() -> void :


	if not has_rider():
		return



	_raise_rider_note()

	_auto_home_t = AUTO_HOME_DELAY









func stop_auto_home() -> void :
	_auto_home_t = -1.0




	_auto_homed = false


















	if _returning and has_rider():
		_returning = false
		_target = clampf(roundf(_pos), 0.0, _bottom())



func auto_homing() -> bool:
	return _returning and has_rider()






func controls_committed() -> bool:
	return _committed








func tapped_elsewhere() -> bool:
	if not _controls_open or _committed:
		return false
	_controls_open = false
	return true


func controls_visible() -> bool:
	return _controls_open and usable()




func is_active() -> bool:







	return _held != 0 or controls_visible()




func car_bottom_y() -> float:
	if _car == null:
		return 0.0
	return _car.position.y + _car_foot_offset()












func _car_foot_offset() -> float:
	return (_car_content.position.y + _car_content.size.y) * _car.scale.y











func car_bottom_y_at(row: float) -> float:
	if _car == null:
		return 0.0
	return row * floor_height + _car_offset() + _car_foot_offset()


func _process(delta: float) -> void :
	if _car == null:
		return



	_blink_t += delta
	_sync_ui()




	if _held != 0 and not can_drive():
		release()



	if _auto_home_t >= 0.0:
		if _door != Door.IDLE or not has_rider():
			_auto_home_t = -1.0
		else:
			_auto_home_t -= delta
			if _auto_home_t <= 0.0:
				_auto_home_t = -1.0
				_returning = true



				_auto_homed = true
	if _returning:
		_target = float(arrivals)










	elif has_rider() and _door == Door.IDLE and auto_lift_has(_carrying):
		_target = clampf(float(destination()), 0.0, _bottom())

	_drive(delta)

	if _door != Door.IDLE:
		_tick_doors(delta)
		return



	if not stopped():

		if _offered_at >= 0 and absf(_pos - float(_offered_at)) > 0.5:
			_offered_at = -1
		return

	if _returning:
		_returning = false
		return



	if _carrying.is_empty() and not _waiting.is_empty() and int(roundf(_pos)) == arrivals:



		_announce_front()
		_open_doors("board")
		return
	if not has_rider():
		return




	if bool(_carrying.get("special", false)):
		var row: = int(roundf(_pos))
		if row != _offered_at and row != arrivals:
			_offered_at = row
			special_offered.emit(_carrying, row)
		return
















	var here: = int(roundf(_pos))







	if here > arrivals and here != _offered_at and not auto_lift_has(_carrying):
		_offered_at = here
		special_offered.emit(_carrying, here)
		return
	if here == destination():
		_open_doors("deliver")




func deliver_here() -> void :
	if not has_rider():
		return
	_carrying["to"] = int(roundf(_pos))
	_offered_at = -1
	_open_doors("deliver")




func decline_here() -> void :


	_controls_open = true
	_committed = true


func _open_doors(job: String) -> void :
	if job == "deliver" and has_rider():
		rider_arriving.emit(_carrying)
	_door_job = job
	_door = Door.OPENING
	_door_t = 0.0




	Sound.play("elevatorOpen")



































	if _door_job != "board":
		_controls_open = false
	_sync_doors()

































func _tick_doors(delta: float) -> void :
	_door_t += delta
	match _door:
		Door.OPENING:
			if _door_t >= DOOR_SECONDS:
				_door = Door.WAITING
				_door_t = 0.0
		Door.WAITING:


			if _door_t >= (BOARD_PAUSE if _door_job == "board" else DOOR_PAUSE):

				_move_rider()
				_door = Door.HIDDEN
				_door_t = 0.0
		Door.HIDDEN:
			if _door_t >= DOOR_PAUSE:
				_land_rider()
				_door = Door.CLOSING
				_door_t = 0.0
				Sound.play("elevatorClose")





				show_floor_label()
		Door.CLOSING:
			if _door_t >= DOOR_SECONDS:
				_door = Door.IDLE
				_door_t = 0.0
				if _door_job == "deliver":
					_returning = true
				_door_job = ""
	_sync_doors()






func _move_rider() -> void :
	if _door_job == "deliver":
		_leaving = _carrying
		_carrying = {}
		set_rider_visual(null)
















		_rider_note = false
	elif _door_job == "board" and not _waiting.is_empty():
		_carrying = _waiting.pop_front()
		rider_boarded.emit(_carrying)




func _land_rider() -> void :
	if _leaving.is_empty():
		return
	var done: = _leaving
	_leaving = {}
	rider_delivered.emit(done)



func _door_openness() -> float:
	match _door:
		Door.OPENING:
			return clampf(_door_t / DOOR_SECONDS, 0.0, 1.0)
		Door.WAITING, Door.HIDDEN:
			return 1.0
		Door.CLOSING:
			return clampf(1.0 - _door_t / DOOR_SECONDS, 0.0, 1.0)
	return 0.0


func _sync_doors() -> void :
	if _door_sprite == null:
		return
	var open: = _door_openness()
	_door_sprite.visible = open > 0.0
	if not _door_sprite.visible:
		return
	var w: float = DOOR_RECT.size.x * open
	_door_sprite.position = Vector2(
		DOOR_RECT.position.x + (DOOR_RECT.size.x - w) * 0.5, DOOR_RECT.position.y)
	_door_sprite.scale = Vector2(w, DOOR_RECT.size.y)






func stopped() -> bool:
	return _held == 0 and is_zero_approx(_vel) and is_equal_approx(_pos, _target)\
	and is_equal_approx(_pos, roundf(_pos))









func at_arrivals() -> bool:
	return stopped() and int(roundf(_pos)) == arrivals





func _drive(delta: float) -> void :
	if _held != 0:
		_held_t += delta
		_vel = float(_held) * speed * minf(1.0, _held_t / RAMP_SECONDS)
		_target = _pos
		_pos += _vel * delta
	else:
		if is_zero_approx(_vel) and is_equal_approx(_pos, _target):
			return


		_vel *= pow(DECAY_PER_FRAME, ORIGINAL_FPS * delta)
		if absf(_vel) < VEL_EPSILON:
			_vel = 0.0
		_pos += _vel * delta


		_pos += clampf(HOMING_PER_SEC * (_target - _pos), - speed, speed) * delta


	if _pos <= 0.0 or _pos >= _bottom():
		_pos = clampf(_pos, 0.0, _bottom())
		_vel = 0.0
		if _held != 0:
			_target = _pos









	if _held == 0 and absf(_target - _pos) <= speed / ORIGINAL_FPS:
		_pos = _target
		_vel = 0.0

	_place()





func _place() -> void :
	if _car == null:
		return
	_car.position = Vector2(0, _pos * floor_height + _car_offset())



func _car_offset() -> float:
	var level_line: = float(LEVEL_H - LEVEL_STAND_FROM_BOTTOM)
	var car_line: = float(CAR_H - CAR_STAND_FROM_BOTTOM)
	return (level_line - car_line) * _car.scale.y





func _sync_ui() -> void :
	if _btn_car == null or _car == null or _car.texture == null:
		return



	var car_size: Vector2 = _car_content.size * _car.scale
	var origin: Vector2 = _car.get_global_transform_with_canvas().origin\
	+ _car_content.position * _car.scale

	_btn_car.visible = usable()
	_btn_car.position = origin
	_btn_car.size = car_size










	var open: = controls_visible()
	_btn_up.size = BTN_SRC * _ui_scale
	_btn_down.size = BTN_SRC * _ui_scale


	var frame_overhang: float = (FRAME_SRC.x - BTN_SRC.x) * 0.5 * _ui_scale
	var col_x: float = origin.x + car_size.x + BTN_MARGIN * _ui_scale + frame_overhang

	var frame_h: float = FRAME_SRC.y * _ui_scale
	var anchor_y: float = _btn_up.get_viewport_rect().size.y - _ui_bottom
	var mid_y: float = anchor_y - frame_h * 0.5
	var bh: float = BTN_SRC.y * _ui_scale
	_btn_up.visible = open
	_btn_up.position = Vector2(col_x, mid_y - bh - BTN_GAP * 0.5)
	_btn_down.visible = open
	_btn_down.position = Vector2(col_x, mid_y + BTN_GAP * 0.5)









	if _frame != null and is_instance_valid(_frame) and _frame.texture != null:
		var fs: Vector2 = FRAME_SRC * _ui_scale
		_frame.visible = open
		_frame.size = fs
		_frame.position = Vector2(col_x - (fs.x - BTN_SRC.x * _ui_scale) * 0.5, 
			mid_y - fs.y * 0.5)

	var at_top: bool = _pos <= 0.0








	var at_bottom: bool = _pos >= _bottom()
	_btn_up.modulate = Color(1, 1, 1) if not at_top else END_OF_SHAFT_DIM
	_btn_down.modulate = Color(1, 1, 1) if not at_bottom else END_OF_SHAFT_DIM

	_update_arrow_state(open, col_x, mid_y, bh)



	if (_held < 0 or _held > 0) and not open:
		release()
