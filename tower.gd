extends Control







const FLOOR_W: = 128
const FLOOR_H: = 48




const GAP: = 8








const LIFT_W: = 28
const LIFT_GAP: = 4
const ROW_W: = LIFT_W + LIFT_GAP + FLOOR_W
const FLOOR_X: = LIFT_W + LIFT_GAP









var SCALE: = 6.75

















var ui_scale: = 6.75


const PREF_ASPECT: = 9.0 / 16.0






const MIN_ASPECT: = 1.0































const SPLIT_MIN_ASPECT: = 1.0










var split_enabled: = false







func split_active() -> bool:
	if not split_enabled:
		return false



	var vp: Vector2 = game_box()



	return vp.y > 0.0 and vp.x / vp.y > SPLIT_MIN_ASPECT





func split_seam() -> float:
	return get_viewport_rect().size.x * 0.5

















func stage_width() -> float:
	return SCALE * float(ROW_W)


func ui_width() -> float:
	return ui_scale * float(ROW_W)












func ui_u() -> float:
	return ui_scale / UI_ART_RATIO














func font_at(px: int, u: float) -> int:
	return maxi(1, int(roundf(float(px) * u * UI_ART_RATIO / UI_FONT_REF)))










func ui_x() -> float:




	return ui_x_for(SIDE_MENU)












func split_col_rect() -> Rect2:
	return col_rect(SIDE_MENU)












const SIDE_MENU: = 0
const SIDE_TOWER: = 1




const SIDE_FULL: = 2











func col_rect(side: int) -> Rect2:
	var vp: Vector2 = get_viewport_rect().size
	if not split_active() or side == SIDE_FULL:
		return Rect2(0.0, 0.0, vp.x, vp.y)
	if side == SIDE_TOWER:
		return Rect2(world_x, 0.0, stage_width(), vp.y)
	var half: float = split_seam()
	var w: float = minf(half, vp.y * MIN_ASPECT)
	return Rect2(half + (half - w) * 0.5, 0.0, w, vp.y)










func hud_right_edge(side: int) -> float:
	if not split_active():
		return stage_width()
	var c: Rect2 = col_rect(side)
	return c.position.x + c.size.x - world_x



























func close_plays_door() -> bool:



	return _live(_menu_view) and not split_active()


func close_btn_side() -> int:




	for c in get_children():
		if c is LetterboxScene and is_instance_valid(c):
			return SIDE_FULL
	return SIDE_TOWER if _tower_side_covered() else SIDE_MENU











func side_of_screen(scr) -> int:
	if scr == null or not is_instance_valid(scr):
		return SIDE_MENU
	return int(scr.split_side) if "split_side" in scr else SIDE_MENU


func ui_x_for(side: int) -> float:
	var col: Rect2 = col_rect(side)
	return col.position.x + maxf(0.0, (col.size.x - ui_width()) * 0.5)














func screen_x(side: int = SIDE_MENU) -> float:
	return col_rect(side).position.x


func screen_vp(side: int = SIDE_MENU) -> Vector2:
	return col_rect(side).size








func fit_screen_bg(bg: Control, side: int = SIDE_MENU) -> void :
	bg.position.x = screen_x(side)
	bg.size = screen_vp(side)
	bg.clip_contents = split_active()








func ui_vp() -> Vector2:
	return Vector2(ui_width(), game_h())





















func notch_on() -> bool:
	return Settings.experimental(Settings.EXP_CAMERA_NOTCH) > 0.5



func safe_insets() -> Vector4:
	if OS.get_name() == "iOS" or notch_on():
		return SafeArea.insets(get_viewport_rect().size)
	return Vector4.ZERO





func safe_top() -> float:
	return safe_insets().y





func safe_bottom_inset() -> float:
	return safe_insets().w





func safe_bottom() -> float:
	return safe_top() + game_h()








func game_h() -> float:
	var ins: Vector4 = safe_insets()
	return maxf(1.0, get_viewport_rect().size.y - ins.y - ins.w)




func game_box() -> Vector2:
	return Vector2(get_viewport_rect().size.x, game_h())









func ui_origin() -> Vector2:
	return Vector2(ui_x(), safe_top())


func ui_origin_for(side: int) -> Vector2:
	return Vector2(ui_x_for(side), safe_top())










func lift_ui_anchor_screen() -> float:
	return lift_ui_anchor() + safe_bottom_inset()




var world_x: = 0.0





var world_y: = 0.0







var _fit_insets: = Vector4.ZERO



var _bg_shipped: = Color.BLACK









func _place_world() -> void :
	$World.position.y = _scroll + world_y





const RESIZE_SETTLE: = 0.25
var _resize_wait: = 0.0



var _fit_at: = Vector2.ZERO




var TEXT_SCALE: = 1.0













const UI_ART_RATIO: = 4.0


const ELEVATOR_SCRIPT: = preload("res://elevator.gd")

















const FOLLOW_EASE_PER_FRAME: = 0.25

const FOLLOW_SNAP: = 1.0




















const LIFT_BOTTOM_MARGIN: = 42




const HEADER_H: = 8











































const HEADER_BG: = Color8(112, 112, 173)
const HEADER_BG_RESIDENTIAL: = Color8(112, 173, 115)
const HEADER_BG_IMPERIAL: = Color8(96, 96, 96)
const HEADER_TEXT_ARRIVALS: = Color8(151, 151, 188)
const HEADER_TEXT_IMPERIAL: = Color8(251, 117, 66)

























const STATE_CLOSED: = Color8(251, 153, 0)
const STATE_ARRIVING: = Color8(144, 221, 87)
const STATE_DEFAULT: = Color8(253, 240, 209)





const STATE_IMPERIAL: = Color8(255, 255, 255)










const HEADER_TEXT_BY_TYPE: = {
	0: Color8(106, 250, 66), 
	1: Color8(64, 198, 249), 
	2: Color8(246, 250, 165), 
	3: Color8(226, 111, 255), 
	4: HEADER_TEXT_IMPERIAL, 
	5: Color8(255, 255, 255), 
}


static func header_bg(type_id: int) -> Color:
	if type_id == 4:
		return HEADER_BG_IMPERIAL
	return HEADER_BG_RESIDENTIAL if type_id == 5 else HEADER_BG



const HUD_BAR_H: = 62

















const TITLE_BAR_FONT: = 64
const TITLE_BAR_INK: = 0.72



const TITLE_BAR_BOX: = 300.0
const HUD_MENU_W: = 143
const HUD_MENU_H: = 76
const HUD_COUNTER_W: = 114


const HUD_TOP_H: = 56
const HUD_FIELD_Y: = 19
const HUD_COIN_FIELD: = Vector2(50, 136)
const HUD_BUX_FIELD: = Vector2(315, 121)


const HUD_COIN_PLATE: = Rect2(6, 0, 233, 43)
const HUD_BUX_PLATE: = Rect2(256, 0, 233, 43)
const HUD_COUNTER_TEXT_X: = 46
const HUD_COUNTER_TEXT_Y: = 18







const HUD_MENU_TEXT_X: = 2
const HUD_MENU_TEXT_Y: = 39



const HUD_MIN_FONT: = 20




const HUD_VALUE_FONT: = 38
const HUD_MENU_FONT: = 53







const HEADER_TEXT_Y: = 2.0




const NAME_RIGHT_RESERVE: = 11.0


















const NAME_SHADOW_DROP: = 0.6




const NAME_SHADOW_INK: = Color8(80, 80, 80)



const STOCK_MARKS: = 3




const RESIDENT_MARKS: = 5













const MARK_ART: = 26.0
const MARK_SCALE: = 0.25
const MARK_AT: = Vector2(4.0, 4.0)
const MARK_PITCH: = 7.0

const BIT_ICON_ART: = Vector2(6.0, 8.0)
const BIT_ICON_SCALE: = 0.5
const BIT_ICON_AT: = Vector2(0.0, -1.0)
const BIT_ICON_PITCH: = 4.0




const BIT_ICON_DIM: = 32 / 255.0






const TAP_SLOP: = 24.0

const TOP_NUDGE: = 0
const BOTTOM_NUDGE: = 8



const LEVEL_STAND: = 2



const BOTTOM_PAD: = 32



const BOTTOM_SCENE_Z: = 6








const PLATE_Y: = 36.0
const NUMBER_NUDGE_X: = -1.5





















const UI_FONT_REF: = 6.75
const UI_FONT_REF_SIZE: = 45
const UI_FONT_REF_SPACING: = 2
const UI_FONT_REF_INK_TOP: = 13







const UI_FONT_REF_COMMA_KERN: = 2

var UI_FONT_SIZE: = UI_FONT_REF_SIZE
var FONT_GLYPH_SPACING: = UI_FONT_REF_SPACING
var FONT_INK_TOP: = float(UI_FONT_REF_INK_TOP)
var FONT_COMMA_KERN: = float(UI_FONT_REF_COMMA_KERN)





const STAR_LAYERS: = Starfield.LAYERS


const SETTLE_RATE: = 14.0











const FLING_FRICTION: = 3.0
const FLING_STOP: = 24.0
const FLING_SMOOTHING: = 0.55



const LOBBY: = {"uid": "floor65535", "name": "ARRIVALS", "type": 0, 
	"product": [], "_art": "floor65535"}












const SPECIAL_FLOORS: = [
	{"art": "cargobayFloor_Inactive", "name": "CARGO BAY"}, 
	{"art": "salroids_inactive", "name": "SALVAGE DROIDS"}, 
	{"art": "craftingLobby", "name": "ASSIGNMENTS"}, 
]
const IMP_UNLOCK_FLOORS: = 6


const FLOOR_ART_SIZE: = Vector2(128, 48)
























const SALVAGE_PANEL: = Vector2(528, 551)


const LEVEL_ART_FIT: = 2.35
const BITIZEN_UNITS: = 24.0
const MOVED_IN_FIGURE: = 4.5

const WHEEL_STEP: = 150.0



const BLAST_DOOR_Z: = 5



const LOCKED_BODY: = ["kCargoBayLocked", "kSalRoidsLocked", "kImpAssLocked"]






const HOLO_X: = [37.0, 67.0, 97.0]
const HOLO_Y: = 2.0
const HOLO_SIZE: = Vector2(29, 46)
const HOLO_ART: = ["crafting_hologram_blue", "crafting_hologram_gold", "crafting_hologram_green"]
const HOLO_DELAY: = 0.075


const HOLO_LIFT: = Vector2(-5.0, 1.0)


const HOLO_FLOAT_MIN: = 2.5
const HOLO_FLOAT_SPAN: = 5.0



const SEED_FLOORS: = 6



const CATEGORY_NAMES: = {0: "FOOD", 1: "SERVICE", 2: "RECREATION", 3: "RETAIL", 
	4: "IMPERIAL", 5: "RESIDENTIAL"}



const SITE_ART: = "floor59"


const SITE_FID: = 59

const SITE_WORKER_RACE: = "ugnaught"


const SITE_WORKER_SEED: = 4294967295
const SITE_WORKERS: = 3





















const SITE_WORKER_X: = 30.0
const SITE_WORKER_PITCH: = 28.0
const SITE_WORKER_H: = 24.0















const IMP_WANDER_COSTUMES: = ["Storm-trooper", "Swamp-trooper", "Swamp-scout-trooper", 
	"Scout-trooper", "Sand-Trooper", "GreyOfficer", "BlackOfficer", "Atat-pilot", "Tie-pilot", 
	"ImperialHelmsman", "Snow-trooper", "ImperialTech", "ATATcommander"]














const IMP_WANDER_SEED: = 2147483647

var last_walks_restored: = 0


var _kept_where: = {}


var _kept_imps: = {}

const LOBBY_VIP_WANDER_SEED: = 1592590336
const IMP_WANDER_RACE: = "human"
const IMP_WANDER_MIN: = 2
const IMP_WANDER_MAX: = 3










const IMP_WANDER_H: = 24.0











const FLOOR_DOOR: = Rect2(35.5, 17, 14, 29)
const VISITOR_ENTER_X: = 30.0
const VISITOR_W: = 24.0
const VISITOR_H: = 24.0




















const MAX_VISIBLE_CUSTOMERS: = 3






const BOUNCE_SLOTS: = ["coins"]
const BOUNCE_SECONDS: = 0.28
const BOUNCE_DROP: = 5.0
const FLOAT_SECONDS: = 1.1
const TIP_RISE: = 34.0



const TIP_COLOUR: = Color.WHITE


















const TIP_YELLOW: = Color8(255, 255, 0)

































const INFO_DIP: = 3.0
const INFO_DIP_SECONDS: = 0.1
const TIME_FLOAT_RISE: = 40.0
const TIME_FLOAT_SECONDS: = 1.0














const TIME_FLOAT_FIT: = 0.78




const TIME_FLOAT_GAP: = 6.0
const COIN_GAP: = 3.0


const COIN_CAP_RATIO: = 0.7
const TIP_HUD_X: = 18.0
const TIP_HUD_Y: = 6.0


const TIP_CAR_X: = 10.0
const TIP_CAR_Y: = 56.0

const TIP_Z: = 20

const TIP_FLOOR_X: = 4.0
const TIP_FLOOR_Y: = 10.0

const SPECIAL_TIP_MULT: = 2































const LOT_TOP_Y: = 32.0
const LOT_LABEL: = "ADD LEVEL"




const LOT_LABEL_FONT: = 37
const LOT_LABEL_POS: = Vector2(102.3, 29.7)
const LOT_PRICE_POS: = Vector2(118.3, 60.6)




const STAFF: = ["bith", "admiralAckbar", "4-lom", "wookiee", "yoda", "zuckuss", 
	"greedo", "dengar", "chewbacca"]
















var coins: = 0
var bux: = 0

var elevator_tier: = 0


var bitizens: = BitizenIndex.new()
var _lift: Node2D



var _lift_was_home: = true
var _spawn_t: = 0.0
var _delivered: = 0
var _save: SaveGame
var _dirty: = false
var _floors: Array = []
var _floor_holders: = {}







var _row_map: Array = []


var _where: = {}
var _constants: Dictionary = {}


var _strings: Dictionary = {}
var _elev_tiers: Array = []
var _assignment: Dictionary = {}
var _top: Node2D
var _hud: = {}
var _specials: Array = []


var _specials_state: = ""
var _sites: Array = []
var _ui_meta: Dictionary = {}
var _fonts: = {}
var _starfield: Starfield = null
var _scroll: = 0.0
var _dragging: = false
var _fling: = 0.0
var _drag_dy: = 0.0
var _press_at: = Vector2.ZERO
var _touching: = false


var _last_tap_ms: = 0
var _last_tap_at: = Vector2.ZERO
var _rules: BuildRules
var _by_uid: = {}
var _lot: = {}
var _zone: CanvasLayer
var _architect: CanvasLayer
var _levels_shop: CanvasLayer
var _people: CanvasLayer
var _newjob: CanvasLayer
var _confirm: ConfirmDialog




var _stock: CanvasLayer

var _costume_shop: CanvasLayer

var _dress: CanvasLayer
var _residence: ResidenceView
var _focus: BitFocusView
var _planet: PlanetInfoView
var _hire: BitListView
var _hire_pick: HireView

var _hire_back: Node
var _shop: ElevatorShop
var _vip_lobby: VipLobby
var _missions: MissionView

var _mission_btn: Node2D = null
var _mis_but_exclaim: Sprite2D = null
var _mis_but_glow: Array = []
var _mis_but_frame: = 0
var _mis_but_t: = 0.0
var _move: MoveView
var _menu_view: MenuView
var _cargo_bay: CargoBayView
var _droids: DroidsView
var _inventory: InventoryView
var _bank: BankView
var _assign_view: AssignmentView


const LOT_LAYER: = 10

const LOT_DIM: = 128.0 / 255.0
var _lot_layer: CanvasLayer



var relayout_on_change: = true






var refit_on_resize: = true


var _relayout_pending: = false

var _currency: Array = []
var _close_btn: Button
var _menu: Node2D











func _apply_time_scale_override() -> void :
	for arg in OS.get_cmdline_user_args() + OS.get_cmdline_args():
		if not str(arg).begins_with("--time-scale="):
			continue
		var want: = float(str(arg).split("=")[1])
		if want <= 0.0:
			push_warning("--time-scale must be positive; ignoring %s" % arg)
			return
		FloorLogic.TIME_SCALE = want
		print("time scale overridden to %.3f (ships at %.1f)"
			%[want, FloorLogic.SHIP_TIME_SCALE])
		return














































func _on_viewport_resized() -> void :
	if not refit_on_resize:
		return
	if get_viewport_rect().size == _fit_at:
		return
	_resize_wait = RESIZE_SETTLE


func _tick_resize(dt: float) -> void :
	if _resize_wait <= 0.0:
		return
	_resize_wait -= dt
	if _resize_wait > 0.0:
		return




	if get_viewport_rect().size == _fit_at:
		return
	_refit()







func _refit() -> void :




	SafeArea.refresh()
	for scr in _child_screens():
		if scr != null and is_instance_valid(scr):
			scr.queue_free()
	for scr2 in [_menu_view, _help, _tutorial_view, _welcome, _planet]:
		if scr2 != null and is_instance_valid(scr2):
			scr2.queue_free()



	if _confirm != null and is_instance_valid(_confirm):
		_confirm._dismiss(false)
	_apply_fit()
	_rebuild_hud()



	_rebuild_column()
	if _lift != null and is_instance_valid(_lift):
		_lift.rescale(SCALE, (FLOOR_H + GAP) * SCALE, SCALE / UI_ART_RATIO, 
			lift_ui_anchor_screen())
	_refresh_notes()



	if _hunt_layer != null and is_instance_valid(_hunt_layer):
		_draw_find_banner()
	if _move_ui != null and is_instance_valid(_move_ui):
		_move_ui.queue_free()
		_move_ui = null
		_build_move_ui()
	_scroll = clampf(_scroll, _scroll_min(), _scroll_max())
	_place_world()
	_dirty = true




func _rebuild_hud() -> void :
	for c in $Hud.get_children():
		$Hud.remove_child(c)
		c.queue_free()
	_hud.clear()
	_currency.clear()
	_menu = null
	_close_btn = null
	_mission_btn = null
	_event_btn = null
	_event_tab_sprite = null


	_event_anim_built = ""
	if _lot_layer != null and is_instance_valid(_lot_layer):
		var lot_on: bool = _lot_layer.visible
		_lot_layer.queue_free()
		_lot_layer = null
		_add_hud()
		_add_lot()
		_lot_layer.visible = lot_on
	else:
		_add_hud()
		_add_lot()




	_show_close_button(false)





	_sync_split_menu.call_deferred()


func _apply_fit() -> void :
	_fit_to_viewport()


	var k: float = SCALE / UI_FONT_REF
	UI_FONT_SIZE = maxi(1, int(roundf(UI_FONT_REF_SIZE * k)))
	FONT_GLYPH_SPACING = int(roundf(UI_FONT_REF_SPACING * k))
	FONT_INK_TOP = roundf(UI_FONT_REF_INK_TOP * k)
	FONT_COMMA_KERN = roundf(UI_FONT_REF_COMMA_KERN * k)
	_fit_at = get_viewport_rect().size
















func lift_ui_anchor() -> float:
	var u: float = SCALE / UI_ART_RATIO
	var note_h: float = NoteStrip.ICON.y * u * NoteStrip.SCALE
	return HUD_BAR_H * u + NoteStrip.ABOVE_BAR * u + note_h * 0.5


func _fit_to_viewport() -> void :



	var vp: Vector2 = game_box()



	var avail: float = split_seam() if split_active() else vp.x
	var stage: float = minf(avail, vp.y * MIN_ASPECT)
	SCALE = stage / float(ROW_W)





	ui_scale = minf(SCALE, vp.y * PREF_ASPECT / float(ROW_W))



	world_x = (avail - stage) * 0.5
	$World.position.x = world_x
	$Hud.offset.x = world_x









	_fit_insets = safe_insets()
	world_y = _fit_insets.y
	$Hud.offset.y = world_y
	if _lot_layer != null and is_instance_valid(_lot_layer):
		_lot_layer.offset.y = world_y
	_place_world()














	$LiftUI.offset.x = 0.0



	_apply_world_clip()









func world_clip_rect() -> Rect2:
	return Rect2(0.0, - WORLD_CLIP_TALL, stage_width(), WORLD_CLIP_TALL * 2.0)



const WORLD_CLIP_TALL: = 1000000.0
















func _apply_world_clip() -> void :
	var ci: RID = $World.get_canvas_item()
	var on: bool = split_active()
	RenderingServer.canvas_item_set_custom_rect(ci, on, world_clip_rect() if on else Rect2())
	RenderingServer.canvas_item_set_clip(ci, on)


func _ready() -> void :
	_read_debug_flags()





	_bg_shipped = ($Background as ColorRect).color



	WebStorage.probe()


	Settings.apply()




	var uargs: = OS.get_cmdline_user_args()
	if uargs.has("notch"):
		Settings.set_value(Settings.EXP_CAMERA_NOTCH, 1.0)
	var skip_tut: = uargs.has("notutorial")
	SafeArea.set_system_bars(notch_on())
	tips_off = Settings.off(Settings.TIPS)
	_consume_reset()
	_apply_time_scale_override()
	_apply_fit()
	get_viewport().size_changed.connect(_on_viewport_resized)
	_save = SaveGame.load_or_new()
	if skip_tut:
		_save.tutorial_step = Tutorial.DONE


	validate_assignments()
	if debug_test_save:
		_seed_test_save(_save)
	if debug_getbux:
		_seed_getbux_mission()




	tutorial = Tutorial.new(self)
	coins = _save.coins
	bux = _save.bux
	elevator_tier = _save.elevator_tier

	_rules = BuildRules.new()
	var all: Array = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/Floors.json"))
	for f in all:
		_by_uid[str(f.get("uid", ""))] = f




	_figures_instant = true
	_build_column(true)
	_figures_instant = false


	Sound.attach(self)

	Sound.apply_settings( not Settings.off(Settings.SFX), not Settings.off(Settings.MUSIC))









	if tutorial != null and tutorial.active():
		Sound.set_background_cue(Sound.CUE_TUTORIAL
			if tutorial.flag("shouldPlayTutorialMusic", 1) != 0 else Sound.CUE_BACKGROUND)





	_refresh_event_music()
	Sound.music_cue(Sound.background_cue())
	_add_hud()

	_add_lot()


	_report_save_trouble()

	var t: = Timer.new()
	t.wait_time = 3.0
	t.timeout.connect(_on_save_tick)
	add_child(t)
	t.start()


	_lift = preload("res://elevator.gd").new()
	_lift.position = Vector2(0, 120)
	_lift.z_index = 5
	_lift.rider_delivered.connect(_on_delivered)
	_lift.controls_opened.connect( func() -> void : _tut_event("LIFT_CONTROLS"))

	_lift.rider_arriving.connect(_on_arriving)
	_lift.special_offered.connect(_on_special_offered)


	_lift.vip_tap_hook = _tap_vip_choice




	_lift.rider_boarded.connect( func(r):
		if not r.has("race"):



			var vip_kind: = int(r.get("vip", 0))
			var vip_race: = Vip.race_for(vip_kind, active_event())











			r["race"] = vip_race if vip_race != "" else RaceTable.spawn_atlas(level_count())






			r["seed"] = vip_kind if vip_kind > 0 else randi()
			r["female"] = false if vip_kind > 0 else randf() < 0.5
			r["costume"] = _roll_arrival_costume(str(r["race"]), r)











		_unlock_race(str(r.get("race", "")), int(r.get("vip", 0)) > 0)




		var figure: Node2D = make_rider_figure(r)
		if figure != null:
			_lift.set_rider_visual(figure)


		_dirty = true







		_notify_vip(r)
		)
	$World.add_child(_lift)






	_lift.setup(_rows(), (FLOOR_H + GAP) * SCALE, SCALE, _arrivals_row())

	_lift.set_car(elevator_tier)
	_lift.speed = elevator_speed()
	_lift.level_of = level_of_row
	_lift.attach_ui($LiftUI, SCALE / UI_ART_RATIO, lift_ui_anchor_screen())
	_lift.restore_rider(_save.rider)









	_set_scroll(clampf(_follow_target(), _scroll_min(), _scroll_max()))



	print("--- FLOOR RULES ---")
	for f in _floors:
		var lg = f["logic"]
		if lg.products.is_empty():
			print("%-22s (lobby)" % lg.floor_name)
			continue
		print("%-22s workers=%d slots=%s skill=%2d  base=%.0fm -> eff=%.0fm  cap=%d" % [
			lg.floor_name, lg.workers.size(), lg.marks(), lg.total_skill(), 
			lg.products[0]["minutes"], lg.effective_minutes(0), lg.capacity(0)])
	print("--- END RULES ---")
	print("save: revision %d, coins %d%s" % [
		_save.revision, _save.coins, 
		"" if _save.updated_at == "" else ", updated " + _save.updated_at])
	set_process(true)

	if debug_test_save:
		_populate_test_save()







		_welcome_coins = 12345
		_dirty = true




	_show_welcome_back()








	if boot_messages and not _welcome_up():
		try_show_message()




	_end_finished_events()




	_maybe_onboard_event()


	_stamp_event()




	_sync_split_menu()














func _stamp_event() -> void :
	var uid: = active_event()
	var kind: = str(GameEvent.get_event(uid).get("kind", ""))
	if uid == "" or (kind != "decorator" and kind != "collection"):
		return
	_record_event_history()
	if kind == "collection":
		if _save.col_event == uid:
			return
		_save.col_event = uid
		_dirty = true
		return
	if _save.decor_event == uid:
		return
	_save.decor_event = uid
	_dirty = true



























func _record_event_history() -> void :
	var uid: = active_event()
	if uid == "":
		return




	var year: = int(GameEvent.now().get("year", 0))
	if year <= 0:
		return
	var hist: Dictionary = _save.event_history
	var row: Dictionary = hist.get(uid, {"years": [], "best_progress": 0, "best_tiers": 0})
	var years: Array = (row.get("years", []) as Array).duplicate()
	var best_p: int = maxi(int(row.get("best_progress", 0)), event_progress())
	var best_t: int = maxi(int(row.get("best_tiers", 0)), (event_collected() as Array).size())
	if not years.has(year):
		years.append(year)
		years.sort()



	if years == row.get("years", []) and best_p == int(row.get("best_progress", 0))\
	and best_t == int(row.get("best_tiers", 0)):
		return
	hist[uid] = {"years": years, "best_progress": best_p, "best_tiers": best_t}
	_dirty = true

















func _end_finished_events() -> void :
	var decor_ended: = str(_save.decor_event)
	if decor_ended == active_event():
		decor_ended = ""
	var col_ended: = str(_save.col_event)
	if col_ended == active_event():
		col_ended = ""
	if decor_ended != "":
		_end_decor_event(decor_ended)
	if col_ended != "":
		_end_col_event(col_ended, decor_ended == "")



























func _end_col_event(uid: String, show_cutscene: bool) -> void :

	var amount: int = _save.col_amount
	var claimed: Array = (_save.col_collected as Array).duplicate()
	var paid: = 0
	while true:
		var t: Dictionary = GameEvent.next_tier(uid, claimed)
		var need: int = int(t.get("requirement", 0))


		if t.is_empty() or need <= 0 or need > amount:
			break
		for r_any in (t.get("reward", []) as Array):
			_grant_event_reward(r_any as Dictionary)
			paid += 1
		amount -= need
		claimed.append(str(t.get("uid", "")))
	if paid > 0:
		print("event: %s ended with %d unclaimed reward row(s) — paid or crated" % [uid, paid])
	_save.col_amount = 0
	(_save.col_collected as Array).clear()
	_save.col_event = ""
	_dirty = true
	_refresh_event_button()
	print("event: %s has ended — medals and claimed tiers reset" % uid)
	if not show_cutscene or GameEvent.get_event(uid).is_empty():
		return
	var scene: = "cs_colEvtEnd_" + uid
	if _welcome_up():
		_pending_signoff = scene
		return
	_play_signoff(scene)






































func _end_decor_event(uid: String) -> void :
	var ev: = GameEvent.get_event(uid)
	if ev.is_empty():

		_reset_decor_state()
		return


	var progress: int = (_save.decor_floors as Array).size()
	var collected: Array = _save.decor_collected as Array
	var paid: = 0
	for t_any in GameEvent.tiers(uid):
		var t: Dictionary = t_any
		var t_uid: = str(t.get("uid", ""))
		if collected.has(t_uid):
			continue
		if progress >= int(t.get("requirement", 0)):
			for r_any in (t.get("reward", []) as Array):
				_grant_event_reward(r_any as Dictionary)
				paid += 1
		collected.append(t_uid)







	if _lift != null and is_instance_valid(_lift):
		_lift.cancel_waiting_of_kind(Vip.Kind.DECORATOR)
		if int(_lift.carried_kind()) == Vip.Kind.DECORATOR:
			_lift.disembark()


	_strip_catchup_cards()


	_reset_decor_state()
	for f_any in _floors:
		var art = (f_any as Dictionary).get("art")
		if art != null and is_instance_valid(art):
			art.set_decorated(false, uid)
	_refresh_event_button()

	print("event: %s has ended — %d reward row(s) paid, decorations removed" % [uid, paid])









	if _welcome_up():
		_pending_signoff = "cs_decorEnd_" + uid
		return
	_play_signoff("cs_decorEnd_" + uid)




var _pending_signoff: = ""




func _play_pending_signoff(after: Callable) -> bool:
	if _pending_signoff == "":
		return false
	var scene: = _pending_signoff
	_pending_signoff = ""
	var lb: = _play_signoff(scene)
	if lb == null:
		return false
	lb.finished.connect(after, CONNECT_ONE_SHOT)
	return true





func _play_signoff(scene: String) -> LetterboxScene:





	var lb: = LetterboxScene.new()
	if not lb.play(self, scene):



		lb.queue_free()
		return null




	_show_close_button(true)
	lb.finished.connect(_child_closed)


	if not _save.cutscenes.has(scene):
		_save.cutscenes.append(scene)
	_dirty = true
	return lb























func _reset_decor_state() -> void :
	(_save.decor_floors as Array).clear()
	(_save.decor_collected as Array).clear()
	_save.decor_free = false
	_save.decor_event = ""
	_save.decor_seen_help = false
	_decor_pending.clear()
	_dirty = true




















func _maybe_onboard_event() -> void :
	if _save.decor_seen_help:
		return
	if str(GameEvent.get_event(active_event()).get("kind", "")) != "decorator":
		return
	if tutorial != null and tutorial.active():
		return

	if _screen_over_tower() or _confirm != null and is_instance_valid(_confirm):
		return
	if _event_onboard != null and is_instance_valid(_event_onboard):
		return
	if _simple_msg != null and is_instance_valid(_simple_msg):
		return



	var intro: = str(EVENT_INTRO_MESSAGE.get(active_event(), ""))
	if intro != "":
		var row: = simple_message_row(intro)
		if not row.is_empty() and _open_message(row):
			_save.decor_seen_help = true
			_dirty = true

			_simple_msg.closed.connect(_show_due_reminder, CONNECT_DEFERRED)
			return
	var v: = preload("res://decor_event_help.gd").new()
	_event_onboard = v
	v.closed.connect( func() -> void :
		_event_onboard = null
		_child_closed())
	v.open(self, true)


var _event_onboard: DecorEventHelpView = null













const EVENT_INTRO_MESSAGE: = {"de002": "splm14009"}























const LAST_EVENT_DAY: = -1
const EVENT_REMINDERS: = {
	"de002": {"splm14010": 10, "splm14011": 20, "splm14012": LAST_EVENT_DAY}, 
}



static func _reminder_owner(uid: String) -> String:
	for ev in EVENT_REMINDERS:
		if (EVENT_REMINDERS[ev] as Dictionary).has(uid):
			return str(ev)
	return ""



func _reminder_due(uid: String) -> bool:
	var ev: = _reminder_owner(uid)
	if ev == "" or active_event() != ev:
		return false



	if _event_intro_pending():
		return false
	var now: = GameEvent.now()
	var day: = GameEvent.days_elapsed(ev, now)
	if day < 0:
		return false
	var want: = int((EVENT_REMINDERS[ev] as Dictionary)[uid])
	if want == LAST_EVENT_DAY:


		var t0: = int(Time.get_unix_time_from_datetime_string(GameEvent.occurrence_start(ev, now)))
		want = int(floor(float(GameEvent.end_unix(ev, now) - t0) / 86400.0))
	return day == want



func _event_intro_pending() -> bool:
	return not bool(_save.decor_seen_help)\
	and str(EVENT_INTRO_MESSAGE.get(active_event(), "")) != ""





func _show_due_reminder() -> void :
	if _simple_msg != null and is_instance_valid(_simple_msg):
		return
	var rows: Dictionary = EVENT_REMINDERS.get(active_event(), {})
	for uid in rows:
		if int((_save.simple_msgs as Dictionary).get(_message_count_key(str(uid)), 0)) > 0:
			continue
		if _reminder_due(str(uid)):
			_open_message(simple_message_row(str(uid)))
			return




func _message_count_key(uid: String) -> String:
	var ev: = _reminder_owner(uid)
	if ev == "":
		return uid
	return "%s@%s" % [uid, GameEvent.occurrence_start(ev, GameEvent.now()).substr(0, 10)]












func _add_special_floors(start_idx: int) -> void :
	var unlocked: bool = special_floors_unlocked()
	for i in SPECIAL_FLOORS.size():
		var spec: Dictionary = SPECIAL_FLOORS[i]
		var idx: int = start_idx + i
		var y: float = 120 + idx * (FLOOR_H + GAP) * SCALE

		var holder: = Node2D.new()
		holder.position = Vector2(FLOOR_X * SCALE, y)
		holder.scale = Vector2(SCALE, SCALE)
		$World.add_child(holder)

		var art: Node2D = preload("res://tower_top.gd").new()
		if art.load_scene(_special_art(i)):
			holder.add_child(art)




		if not unlocked:
			var door: Texture2D = load("res://assets/tower/blast_door.png")
			if door != null:
				for half in 2:
					var d: = Sprite2D.new()
					d.texture = door
					d.centered = false
					d.flip_h = half == 1
					d.position = Vector2(half * 64, 0)












					d.z_index = BLAST_DOOR_Z
					holder.add_child(d)

		var header: = _add_header(y, str(spec["name"]), HEADER_BG_IMPERIAL, 
			HEADER_TEXT_IMPERIAL, false)
		if not unlocked:
			_set_state(header, "LOCKED")



		_specials.append({"holder": holder, "header": header, "art": art, "kind": i, "top": y})
	_specials_state = ""
	_refresh_specials()





func _droids_out() -> int:
	var n: = 0
	for tier in 3:
		if droid_is_out(tier):
			n += 1
	return n



















func _special_art(kind: int) -> String:
	if kind == 0:
		return "cargobayFloor_Active" if not (_save.cargo as Array).is_empty()\
		else "cargobayFloor_Inactive"
	if kind == 1:
		var out: int = _droids_out()
		if out == 0:
			return "salroids_inactive"
		return "salroids_all_active" if out >= 3 else "salroids_active"
	return str(SPECIAL_FLOORS[kind]["art"])
















const DROID_BAY_X: = [48.0, 76.0, 104.0]
const DROID_BAY_Y: = 11.0
const DROID_SIZE: = Vector2(21, 31)
const ARM_REACH: = 75.0
const ARM_REST_X: = 3.0
const ARM_DELAY: = 0.075
const ARM_ASLEEP: = Color(80 / 255.0, 80 / 255.0, 80 / 255.0)

func _droid_overlay(holder: Node2D) -> void :
	var out: int = _droids_out()
	var arm_x: = ARM_REST_X
	var animate: = false
	if out > 0 and out < 3:
		for tier in 3:
			if droid_is_out(tier):
				continue
			var sp: = Sprite2D.new()
			sp.texture = load("res://assets/tower/salroid_droid_%d.png" % tier)
			sp.centered = false
			sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

			sp.position = Vector2(DROID_BAY_X[tier], 
				FLOOR_H - DROID_BAY_Y - DROID_SIZE.y)
			sp.set_meta("droid_bay", tier)
			holder.add_child(sp)
			if not animate:
				animate = true
				arm_x = DROID_BAY_X[tier] - ARM_REACH
	if animate:
		var arm: = Anim.new()
		if arm.play("droids", "salroids_arm", ARM_DELAY):
			arm.position = Vector2(arm_x, 0)
			arm.set_meta("droid_arm", true)
			holder.add_child(arm)
			return
	var still: = Sprite2D.new()
	still.texture = load("res://assets/tower/static_sd_arm.png")
	still.centered = false
	still.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	still.position = Vector2(ARM_REST_X, 0)
	if out == 0:
		still.modulate = ARM_ASLEEP
	still.set_meta("droid_arm", true)
	holder.add_child(still)











func _assignments_sheet_shown() -> bool:
	if not special_floors_unlocked():
		return true
	for slot in HOLO_X.size():
		if assignment_status(slot) >= 0:
			return false
	return true


func _assignment_holograms(holder: Node2D) -> void :
	if not special_floors_unlocked():
		return
	for slot in HOLO_X.size():
		var status: = assignment_status(slot)
		if status < 0:
			continue
		var holo: = Anim.new()
		if not holo.play("tower", HOLO_ART[clampi(status, 0, HOLO_ART.size() - 1)], HOLO_DELAY):
			continue
		holo.position = Vector2(HOLO_X[slot], FLOOR_H - HOLO_Y - HOLO_SIZE.y)
		holo.set_meta("holo", slot)
		holo.set_meta("holo_status", status)
		holder.add_child(holo)

		var row: = assignment_in(slot)
		var giver: Texture2D = load("res://assets/ui/tower/impAssign_giver_%d.png"
			%int(row.get("giver", 0)))





		if giver == null:
			giver = load("res://assets/ui/tower/impAssign_giver_default.png")
		if giver == null:
			continue
		var sp: = Sprite2D.new()
		sp.texture = giver
		sp.centered = false
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST





		sp.modulate = AssignmentView.STATUS_INK.get(status, AssignmentView.STATUS_INK_DEFAULT)












		sp.position = Vector2(0, - randf_range(HOLO_LIFT.x, HOLO_LIFT.y))
		holo.add_child(sp)
		var secs: float = randf() * HOLO_FLOAT_SPAN + HOLO_FLOAT_MIN
		var top: float = - HOLO_LIFT.y
		var bottom: float = - HOLO_LIFT.x
		var down_first: = randf() < 0.5
		var tw: = sp.create_tween().set_loops()

		tw.tween_property(sp, "position:y", bottom if down_first else top, secs)\
		.set_trans(Tween.TRANS_LINEAR)
		tw.tween_property(sp, "position:y", top if down_first else bottom, secs)\
		.set_trans(Tween.TRANS_LINEAR)
		sp.set_meta("holo_giver", slot)








func _refresh_specials() -> void :




	var state: = "%d/%d/%d" % [_droids_out(), 
		1 if not (_save.cargo as Array).is_empty() else 0, 
		1 if free_droid_ready() else 0]


	for slot in HOLO_X.size():
		state += "/%d" % assignment_status(slot)
	if state == _specials_state:
		return
	_specials_state = state
	for spec in _specials:
		var kind: int = int(spec.get("kind", -1))
		if kind < 0 or kind > 2:
			continue
		var holder: Node2D = spec["holder"]
		if not is_instance_valid(holder):
			continue
		var art: Node2D = spec["art"]
		if is_instance_valid(art):
			art.queue_free()
		for c in holder.get_children():
			if c.has_meta("droid_bay") or c.has_meta("droid_arm") or c.has_meta("holo"):
				c.queue_free()
		var fresh: Node2D = preload("res://tower_top.gd").new()
		if fresh.load_scene(_special_art(kind)):
			holder.add_child(fresh)
			holder.move_child(fresh, 0)
			spec["art"] = fresh
		if kind == 1:
			_droid_overlay(holder)
		if kind == 2:
			_assignment_holograms(holder)



		if kind == 0:
			var waiting: bool = not (_save.cargo as Array).is_empty()
			_set_strip_dim(spec, not waiting)
			_set_floor_badge(spec, "note_cargobay" if waiting else "")
		elif kind == 1:
			_set_floor_badge(spec, "note_droid" if free_droid_ready() else "")
		elif kind == 2:














			_set_strip_dim(spec, _assignments_sheet_shown())












func free_droid_ready() -> bool:
	return not droid_is_out(0) and launch_cost(0) == 0

































func special_floors_unlocked() -> bool:
	for uid in _save.built:
		if int((_by_uid.get(str(uid), {}) as Dictionary).get("type", -1)) == 4:
			return true
	for site in _save.building:
		if int((site as Dictionary).get("type", -1)) == 4:
			return true
	return false










const STRIP_DIM_ALPHA: = 160.0 / 255.0

func _set_strip_dim(spec: Dictionary, on: bool) -> void :
	var holder: Node2D = spec["holder"]
	var cur: Variant = spec.get("dim", null)
	if cur != null and is_instance_valid(cur):
		(cur as Node2D).queue_free()
	spec["dim"] = null
	if not on:
		return
	var px: = Image.create(1, 1, false, Image.FORMAT_RGBA8)
	px.set_pixel(0, 0, Color.WHITE)
	var sheet: = Sprite2D.new()
	sheet.texture = ImageTexture.create_from_image(px)
	sheet.centered = false
	sheet.modulate = Color(0, 0, 0, STRIP_DIM_ALPHA)
	sheet.scale = Vector2(FLOOR_W, FLOOR_H)
	sheet.z_index = 5
	holder.add_child(sheet)
	spec["dim"] = sheet










func _add_hud() -> void :








	var u: float = SCALE / UI_ART_RATIO

	var u_top: float = ui_u()



	var vp: Vector2 = game_box()

	var bar: = _hud_piece("menu_bar", Vector2(0, vp.y - HUD_BAR_H * u), u)




	_currency.append($Hud.get_child($Hud.get_child_count() - 1))




















	_currency_button(bar, u, HUD_COIN_PLATE, "hud_coins", func() -> void : _open_bank())





















	_currency_button(bar, u, HUD_BUX_PLATE, "hud_bux", func() -> void : pass)

	var menu_at: = Vector2(stage_width() - HUD_MENU_W * u, vp.y - HUD_MENU_H * u)
	_menu = Node2D.new()
	$Hud.add_child(_menu)
	var msp: = Sprite2D.new()
	msp.texture = load("res://assets/ui/hud/menu_button.png")
	msp.centered = false
	msp.scale = Vector2(u, u)
	msp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	msp.position = menu_at.round()
	_menu.add_child(msp)



	_text(_menu, loc("kMenu", "MENU"), menu_at + Vector2(HUD_MENU_TEXT_X, HUD_MENU_TEXT_Y) * u, 
		Color.WHITE, 
		HUD_MENU_W * u * TEXT_SCALE / SCALE, font_at(HUD_MENU_FONT, u))



	var mbtn: = Button.new()
	mbtn.flat = true
	mbtn.focus_mode = Control.FOCUS_NONE
	mbtn.position = menu_at.round()
	mbtn.size = Vector2(HUD_MENU_W, HUD_MENU_H) * u






	mbtn.pressed.connect( func() -> void : _screen_change(_open_menu))
	_menu.add_child(mbtn)



































	var fb_tex: Texture2D = load("res://assets/ui/hud/fb_menu_button.png")
	if fb_tex != null:
		var fsize: Vector2 = fb_tex.get_size() * u
		_backup_btn = Button.new()
		_backup_btn.flat = true
		_backup_btn.focus_mode = Control.FOCUS_NONE
		_backup_btn.position = (Vector2(stage_width(), vp.y) - fsize).round()
		_backup_btn.size = fsize
		_backup_btn.visible = false
		var fsp: = Sprite2D.new()
		fsp.texture = fb_tex
		fsp.centered = false
		fsp.scale = Vector2(u, u)
		fsp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_backup_btn.add_child(fsp)
		_backup_btn.pressed.connect( func() -> void :
			Sound.play("generalClose")





			ask("", "LOAD A BACKUP", "Load a tower from a backup file?", 
				func() -> void : pass, 
				func() -> void : BackupView.begin_restore(self)))
		$Hud.add_child(_backup_btn)



	var close_tex: Texture2D = load("res://assets/ui/hud/menu_close.png")
	if close_tex != null:
		var csize: Vector2 = close_tex.get_size() * u
		_close_btn = Button.new()
		_close_btn.flat = true
		_close_btn.focus_mode = Control.FOCUS_NONE
		_close_btn.position = (Vector2(stage_width(), vp.y) - csize).round()
		_close_btn.size = csize
		_close_btn.visible = false




		_close_btn.pressed.connect( func() -> void :










			_tut_event("HUD_BUTTON")





































			if close_plays_door():
				_screen_change(_close_modal)
			else:
				Sound.play("generalClose")
				_close_modal())
		$Hud.add_child(_close_btn)
		var csp: = Sprite2D.new()
		csp.texture = close_tex
		csp.centered = false
		csp.scale = Vector2(u, u)
		csp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_close_btn.add_child(csp)

	_hud_piece("top_pop", Vector2.ZERO, u_top)





	var right: float = hud_right_edge(SIDE_MENU)
	_hud_piece("top_hearts", Vector2(right - HUD_COUNTER_W * u_top, 0), u_top)



	_hud["coins"] = _hud_value(Vector2(HUD_COIN_FIELD.x, HUD_FIELD_Y) * u + bar, 
		HUD_COIN_FIELD.y * u, u)
	_hud["bux"] = _hud_value(Vector2(HUD_BUX_FIELD.x, HUD_FIELD_Y) * u + bar, 
		HUD_BUX_FIELD.y * u, u)


	for slot in ["coins", "bux"]:
		_currency.append((_hud[slot] as Dictionary)["box"])
	_hud["pop"] = _hud_value(Vector2(HUD_COUNTER_TEXT_X, HUD_COUNTER_TEXT_Y) * u_top, 
		(HUD_COUNTER_W - HUD_COUNTER_TEXT_X - 4) * u_top, u_top)
	_hud["floors"] = _hud_value(
		Vector2(right - (HUD_COUNTER_W - HUD_COUNTER_TEXT_X) * u_top, 
			HUD_COUNTER_TEXT_Y * u_top), 
		(HUD_COUNTER_W - HUD_COUNTER_TEXT_X - 4) * u_top, u_top)




	_add_mission_button(u_top)
	_add_event_button(u_top)
































const MISSION_BTN_AT: = Vector2(-4, 130)

const MIS_BUT_FRAME_SECS: = 0.075
const MIS_BUT_FRAMES: = 5











const MIS_BUT_EXCLAIM_AT: = Vector2(95, -5)








const EVENT_BUT_EXCLAIM_AT: = Vector2(0, -5)

















const MIS_BUT_GLOW_AT: = Vector2(4, -30)



























































const EVENT_BTN_TOP_BARS: = 2.0
const EVENT_BUT_FRAMES: = 30



const COL_EVT_BUT_FRAMES: = 81


const COL_EVT_ANIM_DY: = 5.0




const COL_EVT_DAYS_BOX: = Rect2(18, 152 - 17 - 28, 110, 28)
const COL_EVT_DAYS_FONT: = 26
const COL_EVT_DAYS_LINE: = 24.0
var _event_tab_days: Node2D = null
var _event_tab_days_key: = ""
var _event_anim_base: = "DecorButAnim_%02d"
var _event_anim_frames: = EVENT_BUT_FRAMES
var _event_anim_built: = ""


var _decor_pending: Array = []
var _event_but_frame: = 0
var _event_but_t: = 0.0

var _event_btn: Node2D = null
var _event_but_glow: Array = []
var _event_but_exclaim: Sprite2D = null
var _event_tab_plain: Texture2D = null





var _event_tab_flip: = true
var _event_tab_alert: Texture2D = null
var _event_tab_sprite: Sprite2D = null













func _add_event_button(u: float) -> void :
	_event_tab_art()
	var plate: Texture2D = _event_tab_plain
	if plate == null:
		return
	_event_btn = Node2D.new()
	var vp: Vector2 = game_box()
	var widest: float = plate.get_size().x
	if _event_tab_alert != null:
		widest = maxf(widest, _event_tab_alert.get_size().x)
	_event_btn.position = Vector2(stage_width() - widest * u, _event_btn_top()).round()
	_event_btn.visible = false
	$Hud.add_child(_event_btn)




	_event_but_exclaim = null
	var sp: = Sprite2D.new()
	sp.texture = plate
	sp.centered = false
	sp.scale = Vector2(u, u)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST






	sp.flip_h = _event_tab_flip
	_event_btn.add_child(sp)
	_event_tab_sprite = sp





	_rebuild_event_glow(u)













	var ex: Texture2D = load("res://assets/tower/misButExclaim.png")
	if ex != null:
		_event_but_exclaim = Sprite2D.new()
		_event_but_exclaim.texture = ex
		_event_but_exclaim.centered = false
		_event_but_exclaim.scale = Vector2(u, u)
		_event_but_exclaim.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_event_but_exclaim.position = (EVENT_BUT_EXCLAIM_AT * u).round()
		_event_but_exclaim.visible = false
		_event_btn.add_child(_event_but_exclaim)
	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.size = plate.get_size() * u
	btn.pressed.connect(_open_event_screen)
	_event_btn.add_child(btn)






func _rebuild_event_glow(u: float) -> void :
	if _event_anim_built == _event_anim_base:
		return
	for g_any in _event_but_glow:
		var g_old: Node = g_any
		if is_instance_valid(g_old):
			g_old.queue_free()
	_event_but_glow.clear()
	_event_but_frame = 0
	var plate: Texture2D = _event_tab_plain
	if plate == null:
		return
	for i in _event_anim_frames:
		var tex: Texture2D = load("res://assets/ui/events/" + (_event_anim_base % i) + ".png")
		if tex == null:
			continue
		var g: = Sprite2D.new()
		g.texture = tex
		g.centered = false
		g.scale = Vector2(u, u)
		g.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		g.position = ((plate.get_size() - tex.get_size()) * 0.5 * u).round()





















		if _event_anim_base.begins_with("ColEvtButAnim"):
			g.position = (Vector2(plate.get_size().x - tex.get_size().x, COL_EVT_ANIM_DY) * u).round()
		g.visible = false
		_event_btn.add_child(g)
		_event_but_glow.append(g)

	if _event_but_exclaim != null and is_instance_valid(_event_but_exclaim):
		_event_btn.move_child(_event_but_exclaim, -1)
	_event_anim_built = _event_anim_base










func _pulse_event_button(on: bool) -> void :
	if _event_btn == null or not is_instance_valid(_event_btn):
		return
	if not _event_btn.visible:
		on = false
	if _event_but_exclaim != null and is_instance_valid(_event_but_exclaim):
		_event_but_exclaim.visible = on
	for i in _event_but_glow.size():
		(_event_but_glow[i] as Sprite2D).visible = on and i == _event_but_frame










func _menu_locked() -> bool:
	return tutorial != null and tutorial.active() and tutorial.flag("isMenuLocked", 1) != 0



































func _refresh_menu_button() -> void :
	var x_up: bool = _close_btn != null and is_instance_valid(_close_btn) and _close_btn.visible





	var hub_beside: bool = split_active() and _menu_view != null and is_instance_valid(_menu_view)
	if _menu != null and is_instance_valid(_menu):
		_menu.visible = not _menu_locked() and not x_up and not _close_disabled and not hub_beside




	if _backup_btn != null and is_instance_valid(_backup_btn):



		var menu_up: bool = hub_beside\
		or (_menu != null and is_instance_valid(_menu) and _menu.visible)


		_backup_btn.visible = not _close_disabled and not x_up and not menu_up










func _refresh_event_music() -> void :
	Sound.set_music_variant(active_event())




func _refresh_event_button() -> void :
	if _event_btn == null or not is_instance_valid(_event_btn):
		return
	var on: bool = GameEvent.get_event(active_event()).has("kind")





	_event_btn.visible = on and not _screen_over_tower()




	_event_tab_art()




	if _event_tab_sprite != null and _event_tab_sprite.texture != null:
		var vpw: float = stage_width()
		var uu: float = ui_scale / UI_ART_RATIO
		_event_btn.position = Vector2(
			vpw - _event_tab_sprite.texture.get_size().x * uu, _event_btn_top()).round()

	if _event_tab_sprite != null and _event_tab_plain != null:
		_event_tab_sprite.texture = _event_tab_plain
		_event_tab_sprite.flip_h = _event_tab_flip
	_rebuild_event_glow(ui_scale / UI_ART_RATIO)
	_refresh_event_tab_days()
	_pulse_event_button(on and GameEvent.reward_ready(
		active_event(), event_progress(), event_collected()))













func _refresh_event_tab_days() -> void :
	var want: = ""
	var uid: = active_event()
	if str(GameEvent.get_event(uid).get("kind", "")) == "collection":
		var days: = GameEvent.days_left(uid)
		if days == 0:
			want = loc("kLessThanOneDayLeftText", "<1 Day")
		elif days > 0:
			want = str(loc("kDaysLeftText", "%1$i Days")).replace("%1$i", str(days))
	var key: = "%s|%.4f" % [want, ui_scale]
	var alive: = _event_tab_days != null and is_instance_valid(_event_tab_days)
	if key == _event_tab_days_key and (alive or want == ""):
		return
	if alive:
		_event_tab_days.queue_free()
	_event_tab_days = null
	_event_tab_days_key = key
	if want == "" or _event_btn == null or not is_instance_valid(_event_btn)\
	or _event_tab_sprite == null:
		return
	var u: float = ui_scale / UI_ART_RATIO
	var bw: float = COL_EVT_DAYS_BOX.size.x * u * TEXT_SCALE / SCALE
	var px: int = fit_font(want, COL_EVT_DAYS_FONT, bw)
	var top: float = (COL_EVT_DAYS_BOX.position.y
		+ (COL_EVT_DAYS_BOX.size.y - COL_EVT_DAYS_LINE) * 0.5) * u
	_event_tab_days = _text(_event_btn, want, 
		_event_tab_sprite.position + Vector2(COL_EVT_DAYS_BOX.position.x * u, top), 
		Color.WHITE, bw, px)
	_event_tab_days.name = "EventTabDays"



















func _event_btn_top() -> float:
	return MISSION_BTN_AT.y * (ui_scale / UI_ART_RATIO)




func _event_tab_art() -> void :
	if str(GameEvent.get_event(active_event()).get("kind", "")) == "collection":




		_event_tab_plain = load("res://assets/ui/events/colEvt_icon.png")
		_event_tab_flip = true
		_event_anim_base = "ColEvtButAnim_%02d"
		_event_anim_frames = COL_EVT_BUT_FRAMES
		_event_tab_alert = null
	else:









		var own: = "DecorButAnim_%s_" % active_event()
		if ResourceLoader.exists("res://assets/ui/events/" + own + "00.png"):
			_event_anim_base = own + "%02d"

			var n: = 0
			while ResourceLoader.exists("res://assets/ui/events/%s%02d.png" % [own, n]):
				n += 1
			_event_anim_frames = n
		else:
			_event_anim_base = "DecorButAnim_%02d"
			_event_anim_frames = EVENT_BUT_FRAMES
		_event_tab_alert = null



















		if active_event() == "de002":
			_event_tab_plain = load("res://assets/ui/events/tab_decor_event_2.png")
			_event_tab_flip = false
		else:
			_event_tab_plain = load("res://assets/ui/events/decor_icon.png")
			_event_tab_flip = true


func _add_mission_button(u: float) -> void :
	var plate: Texture2D = load("res://assets/tower/mission_icon.png")
	if plate == null:
		return
	_mission_btn = Node2D.new()
	_mission_btn.position = (MISSION_BTN_AT * u).round()
	$Hud.add_child(_mission_btn)




	_mis_but_glow.clear()
	_mis_but_frame = 0




	for i in MIS_BUT_FRAMES:
		var tex: Texture2D = load("res://assets/tower/misButAnim_%d.png" % i)
		if tex == null:
			continue
		var g: = Sprite2D.new()
		g.texture = tex
		g.centered = false
		g.scale = Vector2(u, u)
		g.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		g.position = (MIS_BUT_GLOW_AT * u).round()
		g.visible = false
		_mission_btn.add_child(g)
		_mis_but_glow.append(g)

	var sp: = Sprite2D.new()
	sp.texture = plate
	sp.centered = false
	sp.scale = Vector2(u, u)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_mission_btn.add_child(sp)

	var ex: Texture2D = load("res://assets/tower/misButExclaim.png")
	if ex != null:
		_mis_but_exclaim = Sprite2D.new()
		_mis_but_exclaim.texture = ex
		_mis_but_exclaim.centered = false
		_mis_but_exclaim.scale = Vector2(u, u)
		_mis_but_exclaim.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_mis_but_exclaim.position = (MIS_BUT_EXCLAIM_AT * u).round()
		_mis_but_exclaim.visible = false
		_mission_btn.add_child(_mis_but_exclaim)

	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.size = plate.get_size() * u
	btn.pressed.connect(_open_missions)
	_mission_btn.add_child(btn)













func _pulse_mission_button(on: bool) -> void :
	if _mission_btn == null or not is_instance_valid(_mission_btn):
		return
	if not _mission_btn.visible:
		on = false
	if _mis_but_exclaim != null and is_instance_valid(_mis_but_exclaim):
		_mis_but_exclaim.visible = on
	for i in _mis_but_glow.size():
		(_mis_but_glow[i] as Sprite2D).visible = on and i == _mis_but_frame








func _currency_button(bar: Vector2, u: float, plate: Rect2, meta: String, 
		then: Callable) -> void :
	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.position = (bar + plate.position * u).round()
	btn.size = plate.size * u
	btn.set_meta(meta, true)
	btn.pressed.connect( func() -> void :


		for c in get_children():
			if c is LetterboxScene and is_instance_valid(c):
				return












		then.call())
	$Hud.add_child(btn)
	_currency.append(btn)


func _hud_piece(name: String, at: Vector2, u: float) -> Vector2:
	var tex: Texture2D = load("res://assets/ui/hud/%s.png" % name)
	if tex == null:
		return at
	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(u, u)
	sp.position = at.round()
	$Hud.add_child(sp)
	return at










func _hud_value(at: Vector2, width: float, u: float) -> Dictionary:



	var box: = Node2D.new()
	box.position = at.round()
	$Hud.add_child(box)
	return {"at": at, "w": width, "node": null, "text": "", "box": box, "home": box.position, 
		"u": u}






func _set_hud(slot: String, text: String) -> void :
	var h: Dictionary = _hud.get(slot, {})
	if h.is_empty() or h["text"] == text:
		return



	var first: bool = h["text"] == ""
	h["text"] = text
	if not first and slot in BOUNCE_SLOTS:
		_bounce(slot)
	if h["node"] != null and is_instance_valid(h["node"]):
		h["node"].queue_free()

	var avail: float = h["w"] * TEXT_SCALE / SCALE


	var px: int = font_at(HUD_VALUE_FONT, float(h.get("u", UI_FONT_REF / UI_ART_RATIO)))
	while px > HUD_MIN_FONT and _text_width(text, px) > avail:
		px -= 1
	h["node"] = _text(h["box"], text, Vector2.ZERO, Color.WHITE, avail, px)







func _add_star_background() -> void :
	_starfield = Starfield.make($Background / Stars, self)














func _apply_power_saver() -> void :
	var want: Color = PowerSaver.GROUND if PowerSaver.on() else _bg_shipped
	var bg: = $Background as ColorRect
	if bg.color.is_equal_approx(want):
		return
	bg.color = want




	var holder: Node = $Background / Stars
	var had: bool = holder.get_child_count() > 0
	for c in holder.get_children():
		holder.remove_child(c)
		c.queue_free()
	_starfield = null
	if had:
		_add_star_background()










func _imperial_from() -> int:
	for r in _row_map.size():
		var e: Dictionary = _row_map[r]
		if str(e["kind"]) == "special" or int(e.get("level", 1)) < 0:
			return r
	return _rows()
















func _add_shafts() -> void :
	var pitch: float = (FLOOR_H + GAP) * SCALE
	var top: = 120.0
	var lobby_rows: = _imperial_from()








	_add_shaft("shaft_bg", top - GAP * SCALE, lobby_rows * pitch)




	_add_shaft("imperial_shaft", top - GAP * SCALE + lobby_rows * pitch, 
		(_rows() - lobby_rows) * pitch)


	_add_level_numbers(_rows(), top, pitch)







func _add_level_numbers(rows: int, top: float, pitch: float) -> void :
	for i in rows:
		if not row_is_numbered(i):
			continue
		_text($World, str(level_of_row(i)), 
			Vector2(NUMBER_NUDGE_X * SCALE, top + i * pitch + (PLATE_Y - GAP) * SCALE), 
			Color.WHITE, FLOOR_X)




func _fill(r: Rect2, c: Color, z: int) -> void :
	var px: = Image.create(1, 1, false, Image.FORMAT_RGBA8)
	px.set_pixel(0, 0, Color.WHITE)
	var s: = Sprite2D.new()
	s.texture = ImageTexture.create_from_image(px)
	s.centered = false
	s.modulate = c
	s.position = r.position
	s.scale = r.size
	s.z_index = z
	$World.add_child(s)




















const SHAFT_TILE_H: = 56.0
const SHAFT_ANIM: = Vector2(15, 20)


const SHAFT_ANIM_FPS: = 15.0
const SHAFT_ARROW_X: = 7.0
const SHAFT_ARROW_UP_Y: = 2.0
const SHAFT_ARROW_DOWN_Y: = 58.0

var _shaft_mark: Node2D
var _shaft_mark_row: = -2
var _shaft_anim_t: = 0.0
var _shaft_door_frames: Array = []





func _mark_destination(row: int) -> void :
	if row == _shaft_mark_row:
		return
	_shaft_mark_row = row
	if _shaft_mark != null and is_instance_valid(_shaft_mark):
		_shaft_mark.queue_free()
	_shaft_mark = null
	if row < 0 or row >= _floors.size():
		return
	var box: Texture2D = load("res://assets/elevator/shaft_target.png")
	var strip: Texture2D = load("res://assets/elevator/shaft_anim.png")
	if box == null or strip == null:
		return
	var holder: = Node2D.new()
	holder.z_index = 1
	$World.add_child(holder)
	_shaft_mark = holder


	var pitch: float = (FLOOR_H + GAP) * SCALE
	var y0: float = 120.0 - GAP * SCALE + float(row) * pitch
	var sp: = Sprite2D.new()
	sp.texture = box
	sp.centered = false
	sp.scale = Vector2(SCALE, SCALE)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.position = Vector2(0, y0)
	holder.add_child(sp)









	for upper in [true, false]:
		var a: = Sprite2D.new()
		a.texture = strip
		a.centered = false
		a.scale = Vector2(SCALE, SCALE)
		a.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		a.flip_v = upper
		a.position = Vector2(SHAFT_ARROW_X * SCALE, 
			y0 + (SHAFT_ARROW_UP_Y if upper else SHAFT_ARROW_DOWN_Y) * SCALE)
		a.set_meta("shaft_arrow", true)
		holder.add_child(a)
	_shaft_anim_frame(0)




func _shaft_anim_frame(i: int) -> void :
	if _shaft_mark == null or not is_instance_valid(_shaft_mark):
		return
	if _shaft_door_frames.is_empty():
		var doc: Variant = JSON.parse_string(
			FileAccess.get_file_as_string("res://assets/elevator/elevator.json"))
		if doc is Dictionary:
			_shaft_door_frames = (doc as Dictionary).get("door", [])
	var frames: Array = _shaft_door_frames
	if frames.is_empty():
		return
	var f: Dictionary = frames[i % frames.size()]
	var r: Array = f.get("rect", [0, 0, 0, 0])
	var off: Array = f.get("off", [0, 0])
	for c in _shaft_mark.get_children():
		if not (c is Sprite2D) or not (c as Sprite2D).has_meta("shaft_arrow"):
			continue
		var sp: = c as Sprite2D
		var at: = AtlasTexture.new()
		at.atlas = load("res://assets/elevator/shaft_anim.png")
		at.region = Rect2(float(r[0]), float(r[1]), float(r[2]), float(r[3]))
		sp.texture = at

		var oy: float = float(off[1])
		if sp.flip_v:
			oy = SHAFT_ANIM.y - float(r[3]) - float(off[1])
		sp.offset = Vector2(float(off[0]), oy)


func _add_shaft(name: String, top: float, height: float) -> void :
	var tex: Texture2D = load("res://assets/elevator/%s.png" % name)
	if tex == null or height <= 0.0:
		return
	var th: float = tex.get_size().y * SCALE
	var y: = top
	while y < top + height:
		var s: = Sprite2D.new()
		s.texture = tex
		s.centered = false
		s.scale = Vector2(SCALE, SCALE)
		s.position = Vector2(0, y)
		$World.add_child(s)
		y += th




func _text(parent: Node, text: String, at: Vector2, col: Color, centre_w: = 0.0, 
		size: = 0) -> Node2D:
	var px: int = size if size > 0 else UI_FONT_SIZE
	var node: = Node2D.new()
	parent.add_child(node)
	var x0: = 0.0
	if centre_w > 0.0:
		x0 = roundf((centre_w - _text_width(text, px)) * 0.5 * SCALE / TEXT_SCALE)

	var ink_y: float = - FONT_INK_TOP * float(px) / float(UI_FONT_SIZE)


	for piece in _comma_layout(text, px):
		var lbl: = Label.new()
		lbl.text = piece["text"]
		lbl.add_theme_font_override("font", _font(px))
		lbl.add_theme_font_size_override("font_size", px)
		lbl.add_theme_color_override("font_color", col)
		lbl.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lbl.position = Vector2(roundf(x0 + piece["x"]), ink_y)
		node.add_child(lbl)


	node.position = at.round()
	node.scale = Vector2(TEXT_SCALE, TEXT_SCALE)
	return node













func _font(px: = 0) -> Font:
	var size: int = px if px > 0 else UI_FONT_SIZE
	if _fonts.has(size):
		return _fonts[size]
	var base: FontFile = load("res://assets/ui/new_geneva_9.ttf")
	if base == null:
		return null
	base.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	base.hinting = TextServer.HINTING_NONE
	base.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
	var v: = FontVariation.new()
	v.base_font = base
	v.spacing_glyph = int(roundf(FONT_GLYPH_SPACING * float(size) / float(UI_FONT_SIZE)))
	_fonts[size] = v
	return v













func _comma_layout(text: String, px: int) -> Array:
	if not text.contains(","):
		return [{"text": text, "x": 0.0}]
	var f: = _font(px)
	if f == null:
		return [{"text": text, "x": 0.0}]
	var sp: float = float((f as FontVariation).spacing_glyph) if f is FontVariation else 0.0
	var kern: float = roundf(FONT_COMMA_KERN * float(px) / float(UI_FONT_SIZE))
	var width: = func(s: String) -> float:
		return f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x + sp

	var out: Array = []
	var pen: = 0.0
	var seg: = ""
	for i in text.length():
		var ch: String = text[i]
		if ch != ",":
			seg += ch
			continue
		if seg != "":
			out.append({"text": seg, "x": pen})
			pen += width.call(seg)
			seg = ""
		out.append({"text": ",", "x": pen - kern})
		pen += width.call(",")
	if seg != "":
		out.append({"text": seg, "x": pen})
	return out

















const TEXT_FIT_STEP: = 0.95
const TEXT_FIT_STEPS: = 24













func wrap_lines(text: String, font: int, box_w: float) -> PackedStringArray:
	var out: = PackedStringArray()
	if text == "" or box_w <= 0.0:
		out.append(text)
		return out
	var line: = ""
	for word in text.split(" ", false):
		var t: String = word if line == "" else line + " " + word
		if line != "" and _text_width(t, font) > box_w:
			out.append(line)
			line = word
		else:
			line = t
	if line != "":
		out.append(line)
	return out





func fit_font(text: String, font: int, box_w: float) -> int:
	if box_w <= 0.0 or text == "":
		return font
	var s: = float(font)
	for _i in TEXT_FIT_STEPS:
		var px: int = maxi(1, int(roundf(s)))
		if _text_width(text, px) <= box_w:
			return px
		s *= TEXT_FIT_STEP
	return maxi(1, int(roundf(s)))


func _text_width(text: String, size: = 0) -> float:
	var px: int = size if size > 0 else UI_FONT_SIZE
	var f: = _font(px)
	if f == null:
		return 0.0

	return f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x * TEXT_SCALE / SCALE




















const TITLE_BAR_Z: = 100













func title_bar_art() -> float:
	var bar: Texture2D = load("res://assets/ui/hud/top_bar.png")
	if bar == null:
		return 0.0







	return bar.get_size().y * (col_rect(SIDE_MENU).size.x / bar.get_size().x) / ui_u()


func _title_bar(parent: Node, text: String, side: int = SIDE_MENU) -> float:
	var bar: Texture2D = load("res://assets/ui/hud/top_bar.png")
	if bar == null:
		return 0.0




	var col: Rect2 = col_rect(side)
	var bk: float = col.size.x / bar.get_size().x





	var origin_x: float = (parent as Control).position.x if parent is Control else 0.0
	var bar_x: float = col.position.x - origin_x
	var sp: = Sprite2D.new()
	sp.texture = bar
	sp.centered = false
	sp.scale = Vector2(bk, bk)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST





	sp.z_index = TITLE_BAR_Z







	sp.position = Vector2(bar_x, safe_top())
	parent.add_child(sp)
	var bar_h: float = bar.get_size().y * bk
	var u_art: float = ui_u()











	var budget: float = TITLE_BAR_BOX * u_art * TEXT_SCALE / SCALE
	var title_px: int = font_at(TITLE_BAR_FONT, u_art)



	var caption: Node = _text(parent, text, 
		Vector2(bar_x, safe_top() + bar_h * 0.5 - float(title_px) * TITLE_BAR_INK * 0.5), 
		Color.WHITE, col.size.x * TEXT_SCALE / SCALE, 
		fit_font(text, title_px, budget))
	if caption is CanvasItem:
		(caption as CanvasItem).z_index = TITLE_BAR_Z
	return title_bar_art()




func _add_header(y: float, name: String, col: Color, text_col: Color, 
		marks: = true) -> Dictionary:
	var bar: = Sprite2D.new()
	bar.texture = load("res://assets/ui/bar.png")
	bar.centered = false
	bar.modulate = col
	bar.scale = Vector2(SCALE, SCALE)
	bar.position = Vector2(FLOOR_X * SCALE, y - HEADER_H * SCALE)
	$World.add_child(bar)

	var top: float = y - (HEADER_H - HEADER_TEXT_Y) * SCALE
	var label: = name.to_upper()



	var shadow: = _text($World, label, Vector2.ZERO, NAME_SHADOW_INK)
	var h: = {"bar": bar, "y": top, "name_shadow": shadow, 
		"name": _text($World, label, Vector2.ZERO, text_col), 
		"name_w": _text_width(label), "state": null, "text": "", "marks": [], 
		"mark_boxes": [], "dream_stars": []}

	if marks:
		_add_stock_marks(h, y)
		_add_dream_stars(h, y)
	_layout_header(h)
	return h



























const DREAM_STAR_ART: = 46.0
const DREAM_STAR_SCALE: = 0.2
const DREAM_STAR_GAP: = 0.25


func _add_dream_stars(h: Dictionary, y: float) -> void :
	var tex: Texture2D = load("res://assets/ui/stocking/star_badge.png")
	if tex == null:
		return
	h["dream_stars"] = []
	var w: float = DREAM_STAR_ART * DREAM_STAR_SCALE
	for k in 3:
		var sp: = Sprite2D.new()
		sp.texture = tex
		sp.centered = false
		sp.scale = Vector2(DREAM_STAR_SCALE * SCALE, DREAM_STAR_SCALE * SCALE)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

		sp.position = Vector2(
			roundf(FLOOR_X * SCALE - (DREAM_STAR_GAP * DREAM_STAR_ART * DREAM_STAR_SCALE
				+ float(k) * w + w) * SCALE), 
			roundf(y - HEADER_H * SCALE + (HEADER_H * 0.5 - w * 0.5) * SCALE))
		sp.visible = false



		sp.z_index = 1
		$World.add_child(sp)
		h["dream_stars"].append(sp)



func _set_dream_stars(h: Dictionary, lg) -> void :
	var n: int = int(lg.num_dreamers) if lg != null else 0
	for k in (h.get("dream_stars", []) as Array).size():
		(h["dream_stars"][k] as Sprite2D).visible = k < n










func _add_stock_marks(h: Dictionary, y: float) -> void :

	var side: float = MARK_ART * MARK_SCALE
	for i in STOCK_MARKS:
		var at: = Vector2(
			roundf(FLOOR_X * SCALE + (MARK_AT.x + i * MARK_PITCH - side * 0.5) * SCALE), 
			roundf(y - HEADER_H * SCALE + (MARK_AT.y - side * 0.5) * SCALE))



		var box: = Sprite2D.new()
		box.texture = load("res://assets/ui/stock_icon_box.png")
		box.centered = false
		box.scale = Vector2(MARK_SCALE * SCALE, MARK_SCALE * SCALE)
		box.position = at
		$World.add_child(box)






		(h["mark_boxes"] as Array).append(box)

		var mark: = Sprite2D.new()
		mark.centered = false
		mark.scale = Vector2(MARK_SCALE * SCALE, MARK_SCALE * SCALE)
		mark.position = at
		mark.visible = false
		$World.add_child(mark)
		h["marks"].append(mark)

















func _add_resident_marks(h: Dictionary, y: float, _bg: Color, _text_col: Color) -> void :
	var tex: Texture2D = load("res://assets/ui/tiny_bit_icon.png")
	if tex == null:
		return
	h["residents"] = []
	for i in RESIDENT_MARKS:
		var sp: = Sprite2D.new()
		sp.texture = tex
		sp.centered = false
		sp.scale = Vector2(BIT_ICON_SCALE * SCALE, BIT_ICON_SCALE * SCALE)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST




		var w: float = BIT_ICON_ART.x * BIT_ICON_SCALE
		var ht: float = BIT_ICON_ART.y * BIT_ICON_SCALE
		sp.position = Vector2(
			roundf(FLOOR_X * SCALE + (BIT_ICON_AT.x + i * BIT_ICON_PITCH + w * 0.5) * SCALE), 
			roundf(y - HEADER_H * SCALE
				+ (HEADER_H - BIT_ICON_AT.y - ht * 0.5 - ht) * SCALE))
		sp.modulate = Color(1, 1, 1, BIT_ICON_DIM)
		$World.add_child(sp)
		h["residents"].append(sp)




func _set_resident_marks(h: Dictionary, taken: int) -> void :
	for i in (h.get("residents", []) as Array).size():
		var sp: Sprite2D = h["residents"][i]
		sp.modulate = Color(1, 1, 1, 1.0 if i < taken else BIT_ICON_DIM)


func _set_stock_marks(h: Dictionary, lg) -> void :
	var staffed: int = lg.staffed_slots()
	for i in (h["marks"] as Array).size():
		var sp: Sprite2D = h["marks"][i]
		if i >= staffed or i >= (lg.slots as Array).size():
			sp.visible = false
			continue
		var sl: Dictionary = lg.slots[i]
		var art: = "stock_icon_check" if (sl["state"] == lg.State.SELLING
			and int(sl["units"]) > 0) else "stock_icon_x"
		var want: String = "res://assets/ui/%s.png" % art
		sp.visible = true
		if sp.get_meta("art", "") != want:
			sp.set_meta("art", want)
			sp.texture = load(want)









func _layout_header(h: Dictionary) -> void :
	var sw: float = _text_width(str(h["text"]))
	if h["state"] != null and is_instance_valid(h["state"]):




		h["state"].position = Vector2((FLOOR_X + FLOOR_W - 2 - sw) * SCALE, 
			h["y"] + float(h.get("dip", 0.0)))
	var nx: float = FLOOR_X + (FLOOR_W - NAME_RIGHT_RESERVE - float(h["name_w"])) * 0.5
	var name_at: = Vector2(roundf(nx * SCALE), h["y"])
	h["name"].position = name_at

	if h.has("name_shadow") and is_instance_valid(h["name_shadow"]):
		h["name_shadow"].position = name_at + Vector2(0.0, roundf(NAME_SHADOW_DROP * SCALE))



func _set_state(h: Dictionary, text: String, col: = STATE_DEFAULT) -> void :

	var short: = text.split(" (")[0]
	if h.get("text", "") == short and h.get("col", Color.BLACK) == col:
		return
	h["text"] = short
	h["col"] = col
	if h["state"] != null and is_instance_valid(h["state"]):
		h["state"].queue_free()
	h["state"] = _text($World, short, Vector2.ZERO, col)
	_layout_header(h)










func _tutorial_seed() -> Array:
	return ["floor001"] if _by_uid.has("floor001") else _seed_floors()


func _seed_floors() -> Array:




	var out: Array = []
	for f in _by_uid.values():
		if out.size() >= SEED_FLOORS - 1:
			break
		var uid: = str(f.get("uid", ""))
		if (f.get("product", []) as Array).is_empty():
			continue
		if not FileAccess.file_exists(BuildRules.art_path(uid)):
			continue
		out.append(uid)
	out.reverse()














	for f in _rules.by_type(5):
		var uid: = str((f as Dictionary).get("uid", ""))
		if uid != "" and FileAccess.file_exists(BuildRules.art_path(uid)):
			out.push_front(uid)
			break
	return out



func _floor_data(uid: String) -> Dictionary:
	if not _by_uid.has(uid):
		return {}
	var d: Dictionary = (_by_uid[uid] as Dictionary).duplicate(true)
	d["_art"] = "floor%d" % BuildRules.fid_of(uid)
	return d







func _add_lot() -> void :
	var u: float = ui_u()
	var tex: Texture2D = load("res://assets/tower/build_floor_bttn.png")
	if tex == null:
		return
	var size: Vector2 = tex.get_size() * u












	var origin: = Vector2(roundf(world_x + (stage_width() - size.x) * 0.5), 
		roundf(LOT_TOP_Y * u))




	_lot_layer = CanvasLayer.new()
	_lot_layer.layer = LOT_LAYER





	_lot_layer.offset.y = world_y
	add_child(_lot_layer)

	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.position = origin
	btn.size = size
	btn.pressed.connect(_start_build)
	_lot_layer.add_child(btn)

	var art: = Sprite2D.new()
	art.texture = tex
	art.centered = false
	art.scale = Vector2(u, u)
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.add_child(art)

	_lot = {"btn": btn, "art": art, "origin": origin, "size": size, 
		"label": null, "price": null, "shown": ""}
	_text(btn, LOT_LABEL, LOT_LABEL_POS * u, Color.WHITE, 0.0, font_at(LOT_LABEL_FONT, u))
	_refresh_lot()







func _lot_visible(on: bool) -> void :
	if _lot_layer != null and is_instance_valid(_lot_layer):
		_lot_layer.visible = on




func _refresh_lot() -> void :
	if _lot.is_empty():
		return



	var label: String = _commas(_rules.cost(_build_number()))
	if _lot["shown"] != label:
		_lot["shown"] = label
		if _lot["price"] != null and is_instance_valid(_lot["price"]):
			_lot["price"].queue_free()
		_lot["price"] = _text(_lot["btn"], label, 
			LOT_PRICE_POS * ui_u(), Color.WHITE, 0.0, font_at(HUD_VALUE_FONT, ui_u()))








	_lot["art"].modulate = Color(1, 1, 1)















func level_count() -> int:
	return _floors.size() + (_save.building as Array).size()





func _build_number() -> int:
	return level_count()





func _build_minutes_left() -> float:
	var best: = -1.0
	for site in _save.building:
		var left: float = float((site as Dictionary).get("ends_at", 0.0))\
		- Time.get_unix_time_from_system()
		if best < 0.0 or left < best:
			best = left
	return 0.0 if best < 0.0 else maxf(0.0, best) * FloorLogic.TIME_SCALE / 60.0




func _start_build() -> void :
	if _zone != null and is_instance_valid(_zone):
		return





	if not can_build_now():
		_notice(loc("kFinishTutorialFirstTitle", "Access Denied"), 
			loc("kFinishTutorialFirst", "You must finish the tutorial first!"))
		return





	var price: = _rules.cost(_build_number())












	_tut_event("TOWER_TAPPED")
	Sound.play("addLevel")
	_zone = preload("res://zone_layer.gd").new()
	add_child(_zone)
	_zone.chosen.connect(_build_type)
	_zone.tree_exited.connect(_on_modal_closed)
	_show_close_button(true)


	var tut_filter: int = -1
	if tutorial != null and tutorial.active():
		tut_filter = tutorial.flag("getFloorBuildTypeFilter", -1)
	_zone.open(self, price, _imperial_unlocked(), _floors_by_type(), tut_filter)







func _kind_line(row: Dictionary) -> String:
	match int(row.get("kind", Uniques.Kind.UNIQUE)):
		Uniques.Kind.COSTUME:
			return "WEARS THE %s COSTUME" % str(row.get("costume", "")).to_upper()
		Uniques.Kind.RACE:
			return "ARRIVES ONCE %s ARE IN THE TOWER" % str(row.get("race", "")).to_upper()
		Uniques.Kind.LE:
			return "LIMITED EDITION"
		_:
			return "REBEL ALLY" if bool(row.get("rebel", false)) else "LOYAL TO THE EMPIRE"


func buy_unique(row: Dictionary, cost: int) -> bool:



	var costume: = str(row.get("costume", ""))\
	if int(row.get("kind", Uniques.Kind.UNIQUE)) == Uniques.Kind.COSTUME else ""
	if int(row.get("kind", Uniques.Kind.UNIQUE)) == Uniques.Kind.COSTUME:
		if costume == "" or Costumes.by_key(costume).is_empty():
			return false






		if bux < cost:
			short_bux()
			return false
		bux -= cost


		Costumes.add(_save.costumes, costume, 1)
		mission_event("unlockUnique")
		_dirty = true
		return true
	if bux < cost:
		short_bux()
		return false
	bux -= cost



	if Uniques.grant(row, _save.unlocked, _save.costumes, _save.races):
		mission_event("unlockUnique")
	_dirty = true
	return true









func _open_architect() -> void :
	if _architect != null and is_instance_valid(_architect):
		return
	Sound.play("addLevel")
	_architect = preload("res://architect_view.gd").new()
	_architect.tree_exited.connect( func() -> void : _architect = null)
	_show_close_button(true)
	_architect.open(self)





func _open_levels_shop() -> void :
	if _levels_shop != null and is_instance_valid(_levels_shop):
		return
	_levels_shop = preload("res://levels_shop.gd").new()




	_levels_shop.tree_exited.connect( func() -> void :
		_levels_shop = null
		_child_closed())
	_show_close_button(true)
	_levels_shop.open(self)















func _open_vip_store() -> void :
	if _people != null and is_instance_valid(_people):
		return
	_people = preload("res://people_store.gd").new()
	_people.tree_exited.connect( func() -> void :
		_people = null
		_child_closed())
	_show_close_button(true)
	_people.open(self, 0)


func _open_people_store() -> void :
	if _people != null and is_instance_valid(_people):
		return
	_people = preload("res://people_store.gd").new()

	_people.tree_exited.connect( func() -> void :
		_people = null
		_child_closed())
	_show_close_button(true)
	_people.open(self)










func _open_newjob(who: BitizenInfo) -> void :
	if _newjob != null and is_instance_valid(_newjob):
		return
	var refusal: String = staff_change_refusal(who.work_floor, who.full_name(), true)
	if refusal != "":
		offer_hurry_for(who, refusal)
		return









	_tut_event("BIT_PAGE_USED")
	_newjob = preload("res://newjob_view.gd").new()

	_newjob.split_side = SIDE_TOWER
	_newjob.closed.connect( func() -> void :
		_newjob = null




		if _focus != null and is_instance_valid(_focus):
			_focus.refresh()
		_dirty = true
		_child_closed())
	_newjob.open(self, who)








func offer_hurry_for(who: BitizenInfo, refusal: String) -> void :
	var lg = _floors[who.work_floor]["logic"]
	var slot: = -1
	for i in (lg.slots as Array).size():
		if lg.slots[i]["state"] == lg.State.DELIVERING:
			slot = i
			break
	if slot < 0:

		_notice(staff_busy_title(), refusal)
		return
	var cost: int = int(lg.hurry_cost(slot))
	var what: String = str(lg.products[slot]["name"]) if slot < (lg.products as Array).size()\
	else ""
	ask(staff_busy_title(), "Bitizen Busy", 
		refusal + " " + loc("kHurryProduction?", 
			"Hurry production of %1$s at a cost of %2$d Imperial Bux?")
			.replace("%1$s", what).replace("%2$d", str(cost)), 
		func() -> void :
			if bux >= cost and lg.finish_now(slot):
				bux -= cost
				_dirty = true
				_open_newjob(who))






func _open_focus(who: BitizenInfo, back: Node) -> void :






	if _focus != null and is_instance_valid(_focus):
		return
	_focus = preload("res://bit_focus_view.gd").new()

	_focus.split_side = SIDE_TOWER
	_focus.closed.connect( func() -> void :
		_focus = null
		if back != null and is_instance_valid(back) and back.has_method("refresh"):
			back.refresh()
		_dirty = true
		_child_closed())
	_focus.open(self, who)




	_show_close_button(true)




func open_dress(who: BitizenInfo) -> void :
	if _dress != null and is_instance_valid(_dress):
		return
	_dress = preload("res://dress_view.gd").new()

	_dress.split_side = SIDE_TOWER
	_dress.closed.connect( func() -> void :
		_dress = null

		if _focus != null and is_instance_valid(_focus):
			_focus.refresh()
		_dirty = true
		_child_closed())
	_dress.open(self, who)
	_show_close_button(true)



func open_costume_shop(who: BitizenInfo) -> void :
	if _costume_shop != null and is_instance_valid(_costume_shop):
		return
	_costume_shop = preload("res://costume_shop.gd").new()

	_costume_shop.split_side = SIDE_TOWER
	_costume_shop.closed.connect( func() -> void :
		_costume_shop = null




		if _dress != null and is_instance_valid(_dress):
			_dress.refresh()
		if _focus != null and is_instance_valid(_focus):
			_focus.refresh()
		_dirty = true
		_child_closed())
	_costume_shop.open(self, who)
	_show_close_button(true)


func _open_residence(logic: Node, row: int) -> void :
	if _stock != null and is_instance_valid(_stock):
		return
	if _residence != null and is_instance_valid(_residence):
		return





	Sound.play(str(FOCUS_SFX[5]))
	_residence = preload("res://residence_view.gd").new()

	_residence.split_side = SIDE_TOWER
	_residence.closed.connect( func() -> void :
		_residence = null
		_show_close_button(false)
		_dirty = true)
	_residence.open(self, logic, row)
	_show_close_button(true)





func _open_droids() -> void :
	if _any_screen_open([_welcome, _droids, _cargo_bay, _menu_view, _missions, _inventory, _bank, 
			_vip_lobby, 
			_shop, _stock, _residence]):
		return
	var v: = preload("res://droids_view.gd").new()
	_droids = v



	v.split_side = SIDE_TOWER
	v.closed.connect( func() -> void :
		_droids = null
		_child_closed())
	v.open(self)
	_show_close_button(true)





var _help: HelpView










const HELP_SEEN_ASSIGNMENTS: = "SeenCraftingQuestHelp"
const HELP_SEEN_DROIDS: = "seenSalvageDroidsHelp"
const HELP_SEEN_EVENT: = "hasSeenCollectionEventHelp"



func help_seen(key: String) -> bool:
	return Settings.off(key)


func mark_help_seen(key: String) -> void :
	Settings.set_off(key, true)


func open_help(family: String) -> void :
	if _help != null and is_instance_valid(_help):
		return
	var v: = preload("res://help_view.gd").new()
	_help = v



	v.split_side = current_screen_side()
	v.closed.connect( func() -> void : _help = null)
	v.open(self, family)





var _decor_event: DecorEventView





func _open_event_screen() -> void :
	match str(GameEvent.get_event(active_event()).get("kind", "")):
		"decorator":
			_open_decor_event()
		"collection":
			_open_col_event()


var _col_event: ColEventView = null



func _open_col_event() -> void :
	if str(GameEvent.get_event(active_event()).get("kind", "")) != "collection":
		return
	if _screen_over_tower():
		return
	var v: = preload("res://col_event_view.gd").new()
	_col_event = v
	v.closed.connect( func() -> void :
		_col_event = null
		_child_closed())
	v.open(self, active_event())
	_show_close_button(true)


func _open_decor_event() -> void :
	if str(GameEvent.get_event(active_event()).get("kind", "")) != "decorator":
		return
	if _screen_over_tower():
		return
	var v: = preload("res://decor_event_view.gd").new()
	_decor_event = v
	v.closed.connect( func() -> void :
		_decor_event = null
		_child_closed())
	v.open(self, active_event())
	_show_close_button(true)


func _open_cargo_bay() -> void :
	if _any_screen_open([_welcome, _cargo_bay, _menu_view, _missions, _inventory, _bank, _vip_lobby, 
			_shop, 
			_stock, _residence]):
		return
	var v: = preload("res://cargo_bay.gd").new()
	_cargo_bay = v



	v.split_side = SIDE_TOWER
	v.closed.connect( func() -> void :
		_cargo_bay = null
		_child_closed())
	v.open(self)
	_show_close_button(true)










func droid_offer(tier: int) -> Dictionary:
	if tier < 0 or tier >= (_save.droids as Array).size():
		return {}
	var slot: Dictionary = _save.droids[tier]
	var loc: = Salvage.location(str(slot.get("loc", "")))
	if loc.is_empty():
		loc = Salvage.pick_location()
		slot["loc"] = str(loc.get("uid", ""))
		_dirty = true
	return loc











func notice_droid_returned() -> void :
	var opts: PackedStringArray = loc("kSalvageDroidReturnedDlgOptions", "OK,CARGO BAY").split(",")
	var d: = preload("res://confirm_dialog.gd").new()








	d.with_panel(SALVAGE_PANEL)
	var scene: = Anim.new()
	if scene.play("droids", "droid_return", 0.075, 1.0, false):
		d.with_art(scene, scene.frame_size())
	else:
		scene.queue_free()
	d.confirmed.connect( func() -> void : _confirm = null)
	d.declined.connect( func() -> void :
		_confirm = null
		_open_cargo_bay())
	_confirm = d
	d.open(self, loc("kSalvageDroidReturnedDlgTitle", "SALVAGE DROID"), 
		ConfirmDialog.paragraphs(loc("kSalvageDroidReturnedDlgMsg", 
			"Your salvage droid has returned! Claim your reward in the Cargo Bay.")), 
		str(opts[0]) if opts.size() > 0 else "OK", 
		str(opts[1]) if opts.size() > 1 else "CARGO BAY")


func open_planet_info(tier: int) -> bool:
	if _planet != null and is_instance_valid(_planet):
		return false
	var v: PlanetInfoView = preload("res://planet_info_view.gd").new()
	if not v.open(self, tier):
		v.queue_free()
		return false
	_planet = v
	_planet.closed.connect( func() -> void :
		_planet = null
		_child_closed())


	Sound.play("salvageBays")
	_show_close_button(true)
	return true



func droid_left(tier: int) -> float:
	if tier < 0 or tier >= (_save.droids as Array).size():
		return 0.0
	var ends: float = float((_save.droids[tier] as Dictionary).get("ends_at", 0.0))
	return maxf(0.0, ends - Time.get_unix_time_from_system()) if ends > 0.0 else 0.0


func droid_is_out(tier: int) -> bool:
	return float((_save.droids[tier] as Dictionary).get("ends_at", 0.0)) > 0.0











func bronze_runs_this_window() -> int:
	var mins: float = _const("salDroidResetTime", 6.0)
	var now: float = Time.get_unix_time_from_system()
	if now - float(_save.bronze_window_at) < mins * 60.0:
		return int(_save.bronze_runs)
	_save.bronze_window_at = now
	_save.bronze_runs = 0
	_dirty = true
	return 0





















func launch_cost(tier: int) -> int:
	var d: = Salvage.droid(tier)
	if d.is_empty():
		return 0
	if int(d.get("type", tier)) != 0:
		return int(d.get("cost", 0))
	var n: = bronze_runs_this_window()
	if n <= 0:
		return 0
	var st: float = _const("salDroidRelaunchStatic", 0.0)
	var mult: float = _const("salDroidRelaunchMult", 2.0)
	var ex: float = _const("salDroidRelaunchExp", 0.0)
	return maxi(0, int(st + float(n) * mult + pow(float(n), ex)))


func launch_droid(tier: int) -> bool:
	var d: = Salvage.droid(tier)
	if d.is_empty() or droid_is_out(tier):
		return false
	var cost: = launch_cost(tier)
	if bux < cost:
		short_bux()
		return false
	var loc: = droid_offer(tier)
	if loc.is_empty():
		return false
	bux -= cost



	(_save.droids[tier] as Dictionary)["ends_at"] = Time.get_unix_time_from_system()\
	+ float(d.get("minutes", 1)) * 60.0 / FloorLogic.TIME_SCALE
	_dirty = true
	_play_droid_launch()
	return true











func _play_droid_launch() -> void :
	if _save.seen_droid_launch:
		return
	_save.seen_droid_launch = true
	_dirty = true
	var lb: = LetterboxScene.new()
	if not lb.play(self, "cs_probe"):
		lb.queue_free()
		return




	_show_close_button(true)
	lb.finished.connect(_child_closed)





	if not _save.cutscenes.has("cs_probe"):
		_save.cutscenes.append("cs_probe")

















func play_crate_scene(seed_u: int) -> void :
	var row: = Uniques.by_seed(seed_u)
	if row.is_empty():
		return
	if _cargo_bay != null and is_instance_valid(_cargo_bay):
		_cargo_bay.close_view()
	var scene: = "cs_rebCargo" if bool(row.get("rebel", false)) else "cs_impCargo"
	var lb: = LetterboxScene.new()
	if not lb.play(self, scene):



		lb.queue_free()
		_offer_crate_find(seed_u)
		return
	_crate_figure(lb, row, seed_u)



	_show_close_button(true)
	lb.finished.connect(_child_closed)
	lb.finished.connect( func() -> void : _offer_crate_find.call_deferred(seed_u))

	if not _save.cutscenes.has(scene):
		_save.cutscenes.append(scene)
	_dirty = true














func _crate_figure(lb: LetterboxScene, row: Dictionary, seed_u: int) -> void :
	var holder: Node2D = lb.add_over_scene()
	var body: Node2D = make_unique(seed_u)
	if holder == null or body == null:
		return
	var fig: = Node2D.new()
	fig.position = Vector2(64, FLOOR_H - LEVEL_STAND)
	fig.visible = false
	body.position = Vector2( - VISITOR_W * 0.5, - VISITOR_H)
	fig.add_child(body)
	holder.add_child(fig)

	var tw: = fig.create_tween()
	tw.tween_interval(3.2)
	tw.tween_callback( func() -> void : fig.visible = true)
	if bool(row.get("rebel", false)):
		tw.tween_property(fig, "position:y", -2.5, 0.2).as_relative()
		tw.tween_property(fig, "position:y", 2.5, 0.2).as_relative()
		tw.tween_interval(0.5)
		tw.tween_callback( func() -> void : fig.scale.x = - fig.scale.x)
		tw.tween_property(fig, "position", Vector2(500, 2.5), 4.0).as_relative()
	else:
		tw.tween_interval(0.5)
		tw.tween_callback( func() -> void : fig.scale.x = - fig.scale.x)
		tw.tween_property(fig, "position", Vector2(300, 2.5), 6.0).as_relative()
	tw.tween_callback(fig.queue_free)








func _offer_crate_find(seed_u: int) -> void :
	var row: = Uniques.by_seed(seed_u)
	if row.is_empty() or Uniques.is_owned(row, _save.unlocked, _save.costumes, _save.races):
		return
	if not _find.is_empty():
		_end_hunt(false)
	_find = {"offer": {"kind": Finder.Kind.UNIQUE, "seed": seed_u, "name": str(row.get("name", "")), 
		"rebel": bool(row.get("rebel", false)), "prompt": 0, "crate": true}, 
		"phase": FindPhase.NOTE}
	_refresh_notes()
	_show_find_offer()




func _remove_crate_for(seed_u: int) -> void :
	var queue: Array = _save.cargo
	for i in queue.size():
		var r: Dictionary = queue[i]
		if Reward.kind_of(r) == Reward.Kind.BITIZEN and Reward._id(r) == seed_u:
			queue.remove_at(i)
			_dirty = true
			return








func collect_droid(tier: int) -> Array:
	if not droid_is_out(tier) or droid_left(tier) > 0.0:
		return []
	var slot: Dictionary = _save.droids[tier]
	var loc: = Salvage.location(str(slot.get("loc", "")))



















	var haul: Array = Salvage.run(loc, tier, int(_save.fb_invites))


	var crate: = "salvage%02d" % (tier + 1)
	for r_any in haul:
		deliver_to_cargo(r_any, crate)
	Sound.play("droidReturn")



	if int(Salvage.droid(tier).get("type", tier)) == 0:
		bronze_runs_this_window()
		_save.bronze_runs = int(_save.bronze_runs) + 1
	slot["ends_at"] = 0.0
	slot["loc"] = ""
	droid_offer(tier)
	_dirty = true
	return haul


















func rescan_cost() -> int:
	return int(_const("salDroidRescanCost", 5.0))




func all_droids_launched() -> bool:
	for tier in (_save.droids as Array).size():
		if not droid_is_out(tier):
			return false
	return not (_save.droids as Array).is_empty()


func rescan_droids() -> bool:
	var cost: = rescan_cost()
	if bux < cost or all_droids_launched():
		return false
	bux -= cost
	_do_rescan()
	return true




func _do_rescan() -> void :
	for tier in (_save.droids as Array).size():
		if droid_is_out(tier):
			continue
		(_save.droids[tier] as Dictionary)["loc"] = ""
		droid_offer(tier)
	_save.droids_rescan_at = Time.get_unix_time_from_system()
	_dirty = true






















func rescan_due_in() -> float:
	var mins: float = _const("salDroidsRescanTime", 4.0)
	var at: float = float(_save.droids_rescan_at)
	return maxf(0.0, at + mins * 60.0 - Time.get_unix_time_from_system())



func rescan_if_due() -> bool:
	if all_droids_launched() or rescan_due_in() > 0.0:
		return false
	_do_rescan()
	return true






func deliver_to_cargo(reward: Dictionary, crate: = "") -> void :
	var r: Dictionary = reward.duplicate(true)
	if crate != "":
		r["crate"] = crate











	var n: = 1
	if int(r.get("type", 0)) == Reward.Kind.VIP\
	and (r.get("data", {}) as Dictionary).has("qty"):
		n = maxi(1, int((r["data"] as Dictionary)["qty"]))
	for _i in n:
		(_save.cargo as Array).append(r.duplicate(true))
	_dirty = true


func _open_assignment() -> void :
	if _assign_view != null and is_instance_valid(_assign_view):
		return
	if _stock != null and is_instance_valid(_stock):
		return



	Sound.music_special(Sound.Special.IMPERIAL)
	_assign_view = preload("res://assignment_view.gd").new()



	_assign_view.split_side = SIDE_TOWER
	_assign_view.closed.connect( func() -> void :
		_assign_view = null
		_show_close_button(false)
		_dirty = true)
	_assign_view.open(self)








	if _save.assign_note:
		_save.assign_note = false
		_dirty = true
	_show_close_button(true)










func _open_move(i: int, free: = false) -> void :
	_open_move_unit(unit_of_floor(i), free)



func _open_move_unit(m: int, free: = false) -> void :
	var i: = m
	if _move != null and is_instance_valid(_move):
		return
	if not can_move_unit(m):
		return












	var move_cost: = 0 if free else int(_const("moveFloorCostBux", 1.0))
	if move_cost > 0 and not moving_level() and can_move_unit(i):
		ask("kMoveLevel?", "Move Level?", 
			loc("kConfirmMoveFloor", "Move this level at a cost of %d bux?")
				.replace("%d", str(move_cost)), 
			func() -> void :
				if not start_move_mode(i, free):
					_open_move_dialog(i, free))
		return
	if start_move_mode(i, free):
		return
	_open_move_dialog(i, free)




func _open_move_dialog(i: int, free: = false) -> void :
	if _move != null and is_instance_valid(_move):
		return
	_move = preload("res://move_view.gd").new()

	_move.split_side = SIDE_TOWER
	_move.closed.connect( func() -> void :
		_move = null
		_dirty = true)
	_move.open(self, i, free)















func _screen_change(then: Callable) -> void :
	Sound.play("sceneChange")
	(load("res://door_transition.gd") as GDScript).play(self, then)


func _open_menu() -> void :







	if _menu_locked():
		return
	if _any_screen_open([_welcome, _menu_view, _missions, _inventory, _bank, _vip_lobby, _shop, 
			_stock, 
			_residence]):
		return
	_menu_view = preload("res://menu_view.gd").new()
	_menu_view.closed.connect( func() -> void :
		_menu_view = null
		_show_close_button(false))
	_menu_view.open(self)




	_show_close_button( not split_active())














func _a_worker_of(row: int) -> BitizenInfo:
	var here: Array = bitizens.for_work_floor(row)
	if here.is_empty():
		return null
	return here[randi() % here.size()]





func holonet_post(family: String, subject: = "", who: BitizenInfo = null) -> bool:
	if not Holonet.should_post(self, family):
		return false
	var speaker: = who
	if speaker == null:
		var pool: Array = bitizens.all
		if pool.is_empty():
			return false
		speaker = pool[randi() % pool.size()]
	var e: = Holonet.entry(family, subject, speaker, Time.get_unix_time_from_system())
	if e.is_empty():
		return false
	var feed: Array = _save.holonet
	feed.append(e)

	while feed.size() > Holonet.MAX_ENTRIES:
		feed.pop_front()






	_save.holonet_badge = int(_save.holonet_badge) + 1
	_dirty = true
	return true



func _tick_holonet(dt: float) -> void :
	if not finder_enabled or _floors.is_empty() or bitizens.all.is_empty():
		return
	_holo_t += dt
	if _holo_t < Finder.TICK:
		return
	_holo_t = 0.0
	holonet_post(Holonet.RANDOM)




func _open_store() -> void :
	var v: = preload("res://store_view.gd").new()
	_store = v
	v.closed.connect( func() -> void :
		_store = null
		_child_closed())
	v.open(self)
	_show_close_button(true)
	mission_event("openStore")


func _open_holonet() -> void :
	var v: = preload("res://holonet_view.gd").new()
	_holonet_view = v
	v.closed.connect( func() -> void :
		_holonet_view = null
		_child_closed())
	v.open(self)
	_show_close_button(true)


	if int(_save.holonet_badge) != 0:
		_save.holonet_badge = 0
		_dirty = true
	mission_event("openHolonet")









func _unlock_race(race: String, is_vip: bool) -> void :
	if race == "" or (_save.races as Array).has(race):
		return










	if Uniques.race_row(race).is_empty():
		return
	(_save.races as Array).append(race)
	_dirty = true
	if is_vip:
		return






	if tutorial != null and tutorial.active() and tutorial.flag("allowUnlockPopUp", 0) == 0:
		return
	var pair: Array = loc("kOk,Album", "OK,ALBUM").split(",")
	var d: ConfirmDialog = preload("res://confirm_dialog.gd").new()
	d.confirmed.connect( func() -> void : _open_album_over())
	d.declined.connect( func() -> void : pass)
	d.open(self, loc("kRaceUnlockedTitle", "New Species!"), 
		ConfirmDialog.wrap_body(loc("kRaceUnlocked", "You have unlocked a new Species!"), self), 
		str(pair[1]).to_upper() if pair.size() > 1 else "ALBUM", 
		str(pair[0]).to_upper() if pair.size() > 0 else "OK")











var _tutorial_steps: Array = []

var _tutorial_view: Node = null


func tutorial_steps() -> Array:
	if _tutorial_steps.is_empty():
		var t: Variant = JSON.parse_string(
			FileAccess.get_file_as_string("res://data/tutorial_steps.json"))
		_tutorial_steps = t if t is Array else []
	return _tutorial_steps










func _tut_event(kind: String, arg: = -1) -> void :
	if tutorial != null:
		tutorial.on_event(kind, arg)




















func can_build_now() -> bool:
	if tutorial == null or not tutorial.active():
		return true
	return tutorial.flag("canBuildFloor", 1) != 0


func emperor_button_allowed() -> bool:
	if tutorial == null or not tutorial.active():
		return true
	return tutorial.flag("allowEmpMissions", 1) != 0




var tutorial: Tutorial = null




func open_tutorial_dialog(speaker: String, text: String, animate: bool, second: String, 
		with_continue: bool, small: = false, align: = 1, name: = "", 
		right_talks: = false) -> Node:
	if _tutorial_view != null and is_instance_valid(_tutorial_view):
		return null
	var view = preload("res://tutorial_view.gd").new()
	view.continued.connect( func() -> void : _tutorial_view = null)
	_tutorial_view = view
	view.open(self, speaker, text, animate, second, with_continue, small, align, name, 
		right_talks)
	return view



func open_tutorial_step(n: int, animate: = true) -> Node:
	var rows: = tutorial_steps()
	if n < 1 or n > rows.size():
		return null
	var row: Dictionary = rows[n - 1]
	if row.get("text") == null:
		return null
	var fields: Dictionary = row.get("fields", {})
	if _tutorial_view != null and is_instance_valid(_tutorial_view):
		return _tutorial_view
	var view = preload("res://tutorial_view.gd").new()



	view.continued.connect( func() -> void : _tutorial_view = null)
	_tutorial_view = view


	var wants_anim: bool = int(fields.get("shouldAnimateDialog", 1)) != 0





	var pair: Array = Tutorial.pairing_for(fields)
	var left: String = str(pair[0]) if str(pair[0]) != "" else str(row["speaker"])
	view.open(self, left, str(row["text"]), animate and wants_anim, str(pair[1]), 
		int(fields.get("shouldShowContinueButton", 1)) != 0, 
		int(fields.get("shouldDialogBeSmall", 0)) != 0, 
		int(fields.get("getDialogAlignment", 1)), str(row["speaker"]), 
		int(fields.get("rightSpeakerTalks", 0)) != 0)
	return view






func _open_album(tab: = -1) -> void :






	var v: = preload("res://album_view.gd").new()
	_album = v
	v.closed.connect( func() -> void :
		_album = null
		_child_closed())
	var want: int = tab if tab >= 0 else int(_save.album_tab)
	v.open(self, want)
	_show_close_button(true)
	mission_event("openAlbum")
	if want == AlbumView.Tab.LEVELS:
		mission_event("openLevels")


func _open_levels_album() -> void :
	_open_album(AlbumView.Tab.LEVELS)


func _open_bitizen_list() -> void :
	if _hire != null and is_instance_valid(_hire):
		return
	_hire = preload("res://bit_list_view.gd").new()
	_hire.closed.connect( func() -> void :
		_hire = null
		_child_closed())
	_hire.open(self, null, -1)
	_show_close_button(true)


	mission_event("openBit")














func _open_bank() -> void :
	if _bank != null and is_instance_valid(_bank):
		return
	_bank = preload("res://bank_view.gd").new()
	_bank.closed.connect( func() -> void :
		_bank = null
		_child_closed())
	_bank.open(self)
	_show_close_button(true)





func exchange_bux(cost: int) -> bool:
	if cost <= 0 or bux < cost:
		return false
	for r_any in BankView.rates():
		var r: Dictionary = r_any
		if int(r.get("buxCost", 0)) != cost:
			continue
		bux -= cost
		_earn(int(r.get("coinsValue", 0)))
		_dirty = true
		return true
	return false




















func inventory_locked() -> bool:
	for f in _floors:
		var lg = f["logic"]
		if lg == null or not lg.is_imperial():
			continue
		if BuildRules.fid_of(str(lg.floor_uid)) != SITE_FID:
			return false
	return true



func refuse_inventory() -> void :
	_notice(loc("kLocked", "LOCKED"), 
		loc("kInvUnavailableBody", "Build more levels to unlock the inventory."))


















func _report_save_trouble() -> void :
	if _save == null:
		return
	if _save.read_only and _save.read_only_reason == "migration":








		tell("Save Could Not Be Loaded", 
			"Your saved tower could not be upgraded to this version of the game.\n\n"
			+ "Nothing has been changed and nothing will be saved, so your tower is still "
			+ "there. Please report this — a copy of the file has been kept.")
		return
	if _save.read_only:



		tell("Newer Save Found", 
			"This tower was saved by a newer version of the game.\n\n"
			+ "Nothing has been changed and nothing will be saved until you update. "
			+ "Install the latest version and your tower will be here.")
		return
	if SaveGame.last_load_error != "":


		tell("Save Could Not Be Read", 
			"Your saved tower could not be read and a new one has been started.\n\n"
			+ "A copy of the damaged file has been kept for diagnosis.")


func _consume_reset() -> void :
	if not Settings.off(Settings.RESET):
		return
	Settings.set_off(Settings.RESET, false)




	for p in [SaveGame.path, SaveGame.backup_path(), SaveGame.rejected_path(), 
			SaveGame.candidate_path()]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))


func _open_settings() -> void :
	if _settings != null and is_instance_valid(_settings):
		return
	_settings = preload("res://settings_view.gd").new()
	_settings.closed.connect( func() -> void :
		_settings = null
		_child_closed())
	_settings.open(self)






func open_backup_restore() -> void :
	if _backup != null and is_instance_valid(_backup):
		return
	_backup = preload("res://backup_view.gd").new()
	_backup.closed.connect( func() -> void :
		_backup = null
		_child_closed())
	_backup.open(self)



func open_settings_help() -> void :
	if _settings_help != null and is_instance_valid(_settings_help):
		return
	_settings_help = preload("res://settings_help.gd").new()
	_settings_help.closed.connect( func() -> void :
		_settings_help = null
		_child_closed())
	_settings_help.open(self)





func open_about() -> void :
	if _about != null and is_instance_valid(_about):
		return
	_about = preload("res://about_view.gd").new()
	_about.closed.connect( func() -> void :
		_about = null
		_child_closed())
	_about.open(self)






func open_experimental() -> void :
	if _experimental != null and is_instance_valid(_experimental):
		return
	_experimental = preload("res://experimental_view.gd").new()
	_experimental.closed.connect( func() -> void :
		_experimental = null
		_child_closed())
	_experimental.open(self)


















func experimental_changed(key: String) -> bool:
	if key == Settings.EXP_POWER_SAVER:



		_apply_power_saver()
		return _refit_and_restore_page()
	if key != Settings.EXP_CAMERA_NOTCH:
		return false
	SafeArea.refresh()
	SafeArea.set_system_bars(notch_on())




	return _refit_if_frame_changed()















func _refit_if_frame_changed() -> bool:
	if safe_insets().is_equal_approx(_fit_insets):
		return false
	return _refit_and_restore_page()








func _refit_and_restore_page() -> bool:









	var reopen: bool = _experimental != null and is_instance_valid(_experimental)

















	var hub_was: Array = _hub_stack.duplicate()
	if reopen:
		_experimental.close()
	_refit()
	if reopen:
		open_experimental()
	_hub_stack = hub_was
	return true


func _open_inventory() -> void :
	if _inventory != null and is_instance_valid(_inventory):
		return

	Sound.play("assignmentsInventory")
	_inventory = preload("res://inventory_view.gd").new()
	_inventory.closed.connect( func() -> void :
		_inventory = null
		_child_closed())
	_inventory.open(self)
	_show_close_button(true)



func _open_missions() -> void :

	_tut_event("MISSIONS_OPENED")
	if _any_screen_open([_welcome, _missions, _vip_lobby, _shop, _stock, _residence]):
		return


	Sound.music_special(Sound.Special.IMPERIAL)
	_missions = preload("res://mission_view.gd").new()





	_missions.split_side = SIDE_TOWER




	_missions.closed.connect( func() -> void :
		_missions = null
		_dirty = true)




	_missions.shut.connect(_child_closed)
	_missions.open(self)
	_show_close_button(true)


func _open_vip_lobby() -> void :



	if tutorial != null and tutorial.active() and tutorial.flag("isLobbyLocked", 1) != 0:
		return
	if _any_screen_open([_welcome, _vip_lobby, _shop, _stock, _residence]):
		return



	Sound.play("tapLobby")
	_vip_lobby = preload("res://vip_lobby.gd").new()



	_vip_lobby.split_side = SIDE_TOWER
	_vip_lobby.closed.connect( func() -> void :
		_vip_lobby = null
		_dirty = true




		_child_closed())
	_vip_lobby.open(self)
	_show_close_button(true)


func _open_elevator_shop() -> void :
	if _shop != null and is_instance_valid(_shop):
		return
	if _stock != null and is_instance_valid(_stock):
		return
	if _residence != null and is_instance_valid(_residence):
		return
	_shop = preload("res://elevator_shop.gd").new()
	_shop.closed.connect( func() -> void :
		_shop = null
		_dirty = true




		_child_closed())
	_shop.open(self)
	_show_close_button(true)







func _open_hire(logic: Node, row: int, back: Node) -> void :
	if _hire_pick != null and is_instance_valid(_hire_pick):
		return
	if _hire != null and is_instance_valid(_hire):
		return



	Sound.play("hireBitizen")
	_hire_back = back
	_hire_pick = preload("res://hire_view.gd").new()

	_hire_pick.split_side = SIDE_TOWER
	_hire_pick.closed.connect( func() -> void :
		_hire_pick = null



		if _hire == null or not is_instance_valid(_hire):
			if back != null and is_instance_valid(back) and back.has_method("refresh"):
				back.refresh()
		_dirty = true
		_child_closed())
	_hire_pick.open(self, logic, row)




	_show_close_button(true)



func _open_bit_list(logic: Node, row: int) -> void :
	if _hire != null and is_instance_valid(_hire):
		return
	var back: Node = _hire_back
	_hire = preload("res://bit_list_view.gd").new()


	_hire.split_side = SIDE_TOWER
	_hire.closed.connect( func() -> void :
		_hire = null
		if back != null and is_instance_valid(back) and back.has_method("refresh"):
			back.refresh()
		_dirty = true
		_child_closed())
	_hire.open(self, logic, row)
	_show_close_button(true)

















const FOCUS_SFX: = ["focusFoodFloor", "focusServiceFloor", "focusRecreationFloor", 
	"focusRetailFloor", "", "focusResidentialFloor"]


func _open_stocking(logic: Node, row: = -1) -> void :




	if _stock != null and is_instance_valid(_stock):
		return
	if _residence != null and is_instance_valid(_residence):
		return
	var t: int = int(logic.floor_type)
	if t >= 0 and t < FOCUS_SFX.size() and str(FOCUS_SFX[t]) != "":
		Sound.play(str(FOCUS_SFX[t]))










	if logic.is_imperial():
		Sound.music_special(Sound.Special.IMPERIAL)






	_stock = preload("res://crafting_view.gd").new() if logic.is_imperial()\
	else preload("res://stocking_view.gd").new()

	_stock.split_side = SIDE_TOWER
	_stock.closed.connect( func() -> void :
		_stock = null
		_show_close_button(false)
		_dirty = true)
	_stock.open(self, logic, row)
	_show_close_button(true)










func show_currency(on: bool) -> void :





	if split_active() and not on:
		return
	for n in _currency:
		if n != null and is_instance_valid(n):
			(n as CanvasItem).visible = on










var _close_disabled: = false


func disable_close_button(on: bool) -> void :
	_close_disabled = on
	if _close_btn != null and is_instance_valid(_close_btn) and on:
		_close_btn.visible = false





	_refresh_menu_button()


















func _child_screens() -> Array:
	return [_missions, _inventory, _bank, _vip_lobby, _shop, _stock, _residence, 
		_album, _holonet_view, _store, _cargo_bay, _droids, _hire, _hire_pick, _focus, _move, 
		_assign_view, _zone, _architect, _levels_shop, _people, _newjob, _costume_shop, _dress, 
		_settings, _settings_help, _about, _backup, _experimental, _decor_event, _col_event, 
		_event_onboard]






































func current_screen_side() -> int:
	for scr in _child_screens():
		if scr != null and is_instance_valid(scr) and scr != _menu_view:
			return side_of_screen(scr)
	return SIDE_MENU


func _any_screen_open(list: Array) -> bool:
	for scr in list:
		if scr == null or not is_instance_valid(scr):
			continue
		if split_active() and scr == _menu_view:
			continue
		return true
	return false


func _over_tower_extras() -> Array:
	return [_help, _welcome] if split_active() else [_menu_view, _help, _welcome]
















func _tower_side_covered() -> bool:


	for scr in _child_screens():
		if scr != null and is_instance_valid(scr) and side_of_screen(scr) == SIDE_TOWER:
			return true



	if _help != null and is_instance_valid(_help) and side_of_screen(_help) == SIDE_TOWER:
		return true
	if _welcome != null and is_instance_valid(_welcome):
		return true
	return false



func _modal_extras() -> Array:
	return [_help, _tutorial_view] if split_active() else [_menu_view, _help, _tutorial_view]









func _sync_split_menu() -> void :
	var want: bool = split_active()
	var have: bool = _menu_view != null and is_instance_valid(_menu_view)
	if want and not have:
		_open_menu()
	elif not want and have and _split_menu_owned:
		_menu_view.close()
	_split_menu_owned = want




var _split_menu_owned: = false


func _screen_over_tower() -> bool:

	if split_active():
		return _tower_side_covered()
	for scr in _child_screens():
		if scr != null and is_instance_valid(scr):
			return true











	for scr2 in _over_tower_extras():
		if scr2 != null and is_instance_valid(scr2):
			return true
	return _row_bound_open()


func _show_close_button(on: bool) -> void :
	if _close_disabled:

		if _close_btn != null and is_instance_valid(_close_btn):
			_close_btn.visible = false



		_refresh_menu_button()
		return
	if _close_btn != null and is_instance_valid(_close_btn):
		_close_btn.visible = on






		_close_btn.position.x = roundf(
			hud_right_edge(close_btn_side()) - _close_btn.size.x)




	_refresh_menu_button()
















func _close_all_modals() -> void :


	for hid_any in _pushed.duplicate():
		_pop_pushed(hid_any as Array)
	for _i in 12:
		var before: = _modal_open()
		if not before:
			return
		_close_modal()
	return


func _modal_open() -> bool:
	for m in [_costume_shop, _dress, _hire_pick, _hire, _focus, _stock, _residence, _missions, _inventory, _bank, _vip_lobby, 
			_shop, _album, _holonet_view, _store, _cargo_bay, _droids, _move, _assign_view, 
			_zone, _architect, _levels_shop, _people, _newjob, _menu_view]:
		if m != null and is_instance_valid(m):
			return true
	return false



func hunting() -> bool:
	return not _find.is_empty() and int(_find.get("phase", FindPhase.NOTE)) == FindPhase.HUNT



func _anything_over_hunt() -> bool:
	for scr in _child_screens() + _over_tower_extras():
		if scr != null and is_instance_valid(scr):
			return true
	for c_any in get_children():
		if c_any is LetterboxScene and is_instance_valid(c_any) and (c_any as CanvasLayer).visible:
			return true
	return false


func _close_modal() -> void :


	if moving_level():
		stop_move_mode()
		return











	if not _find.is_empty() and int(_find.get("phase", FindPhase.NOTE)) == FindPhase.HUNT\
	and not _anything_over_hunt():
		_give_up_find()
		return



	for c_any in get_children():
		if c_any is LetterboxScene and is_instance_valid(c_any)\
		and (c_any as CanvasLayer).visible:
			(c_any as LetterboxScene).skip()
			return




















	if _live(_event_onboard):
		_event_onboard.close_view()
		return
	if _live(_welcome):
		_welcome.close_view()
		return
	if _live(_col_event):
		_col_event.close_view()
		return
	if _live(_planet):
		_planet.close_view()
		return
	if _live(_costume_shop):
		_costume_shop.close_view()
		return
	if _live(_dress):
		_dress.close_view()
		return



	if _live(_newjob):
		_newjob.close()
		return
	if _live(_focus):
		_focus.close()
		return
	if _live(_hire):
		_hire.close()
		return
	if _live(_hire_pick):
		_hire_pick.close()
		return
	if _live(_stock):
		_stock.close()
		return
	if _live(_residence):
		_residence.close()
		return
	if _live(_shop):
		_shop.close()
		return
	if _live(_vip_lobby):
		_vip_lobby.close()
		return
	if _live(_bank):
		_bank.close()
		return
	if _live(_inventory):
		_inventory.close()
		return








	if _live(_backup):
		_backup.close()
		return
	if _live(_settings_help):
		_settings_help.close()
		return
	if _live(_about):
		_about.close()
		return
	if _live(_settings):
		_settings.close()
		return


	if _live(_experimental):
		_experimental.close()
		return
	if _live(_move):
		_move.close()
		return
	if _live(_missions):
		_missions.close()
		return



	if _live(_album):




		if _live(_album._page_view):
			_album._page_view.close()
			return
		_album.close_view()
		return
	if _live(_holonet_view):
		_holonet_view.close_view()
		return
	if _live(_store):
		_store.close_view()
		return








	if _live(_decor_event):
		_decor_event.close_view()
		return
	if _live(_cargo_bay):
		_cargo_bay.close_view()
		return
	if _live(_droids):
		_droids.close_view()
		return







	if _live(_menu_view) and not split_active():
		_menu_view.close()
		return
	if _live(_assign_view):
		_assign_view.close()
		return
	if _live(_people):
		_people.close()
		return

	if _live(_levels_shop):
		_levels_shop.close()
		return


	if _live(_architect):
		_architect.close()
		return
	if _live(_zone):
		_zone.close(true)


















var _settings: SettingsView
var _settings_help: SettingsHelpView

var _backup_btn: Button = null
var _backup: BackupView
var _about: AboutView


var _experimental: ExperimentalView

var _hub_stack: Array = []



func hub_push(hub: String) -> void :
	_hub_stack.append(hub)














func _child_closed() -> void :









	for open_any in _child_screens():
		if open_any != null and is_instance_valid(open_any):
			return











	_maybe_onboard_event.call_deferred()






	if _relayout_pending and relayout_on_change:
		_rebuild_column()





	_show_close_button(moving_level() or ( not _find.is_empty()
		and int(_find.get("phase", FindPhase.NOTE)) == FindPhase.HUNT))




	_sync_split_menu()
	if _hub_stack.is_empty():
		return
	match str(_hub_stack.pop_back()):
		"menu":
			_open_menu()
		"store":
			_open_store()













		"settings":
			_open_settings()


func _on_modal_closed() -> void :
	_zone = null
	_show_close_button(false)




func _imperial_unlocked() -> bool:





	if tutorial != null and tutorial.active()\
	and tutorial.flag("areImperialFloorsLocked", 0) != 0:
		return false
	return level_count() >= IMP_UNLOCK_FLOORS
























func _build_specific(uid: String) -> bool:
	if uid == "" or not _by_uid.has(uid) or (_save.built as Array).has(uid):
		return false
	for site in _save.building:
		if str((site as Dictionary).get("uid", "")) == uid:
			return false
	var n: = _build_number()
	var price: = _rules.cost(n)
	var bux_price: = _rules.base_floor_cost(uid)

	if coins < price or bux < bux_price:
		return false
	var type_id: = int((_by_uid[uid] as Dictionary).get("type", -1))
	coins -= price
	bux -= bux_price
	_save.building.append({
		"uid": uid, 
		"type": type_id, 
		"ends_at": Time.get_unix_time_from_system() + _rules.seconds(n) / FloorLogic.TIME_SCALE, 







		"total": _rules.seconds(n) / FloorLogic.TIME_SCALE, 
	})
	_dirty = true






	bux += int(_const("newFloorRewardBux", 1.0))








	_write_save()
	_relayout()
	return true























func notice_no_levels() -> void :
	_notice(loc("kNoNewFloorsOfThisTypeTitle", "No Levels"), 
		loc("kNoNewFloorsOfThisType", 
			"No new levels of this type for your amount of progress."))










func can_build_type(type_id: int) -> bool:
	return not _rules.eligible(type_id, _owned_uids(), level_count()).is_empty()


func _build_type(type_id: int) -> void :

























	var asked: int = -1
	if tutorial != null and tutorial.active():
		asked = tutorial.flag("getFloorBuildTypeFilter", -1)
	if asked >= 0 and asked == type_id:
		disable_close_button(false)
		_tut_event("LEVEL_TYPE_CHOSEN")
	elif asked < 0:



		_tut_event("LEVEL_TYPE_CHOSEN")
	var n: = _build_number()
	var price: = _rules.cost(n)
	var pick: Dictionary = _rules.pick(type_id, _owned_uids(), level_count())
	if pick.is_empty():


		notice_no_levels()
		return










	if coins < price:
		afford_coins(price, func() -> void : _commit_build(type_id, n, price, pick))
		return
	_commit_build(type_id, n, price, pick)




func _commit_build(type_id: int, n: int, price: int, pick: Dictionary) -> void :
	if coins < price:
		return
	coins -= price





	_save.building.append({
		"uid": str(pick["uid"]), 
		"type": type_id, 
		"ends_at": Time.get_unix_time_from_system() + _rules.seconds(n) / FloorLogic.TIME_SCALE, 







		"total": _rules.seconds(n) / FloorLogic.TIME_SCALE, 
	})
	_dirty = true






	bux += int(_const("newFloorRewardBux", 1.0))


	Sound.play("startConstruction")






	var imperial: bool = type_id == 4
	if imperial:
		Sound.music_special(Sound.Special.IMPERIAL)
	_write_save()


	_relayout()
	_say_level_added()




	Achievements.check_floors(self)
	if imperial:
		Achievements.check_imperial(self)

















var _finished_names: Array = []


func _say_level_added() -> void :
	if level_count() <= 3:
		return
	if tutorial != null and not tutorial.allows("allowBuiltPopUp"):
		return
	_notice(loc("kLevelAdded", "Level Added"), 
		loc("kGratsExpandingTower", "Congratulations on expanding your Death Star. You've been given complimentary Imperial Bux!"))
















func _say_level_completed(lg, name: String) -> void :
	if tutorial != null and not tutorial.allows("allowBuiltPopUp"):
		return
	var key: = "kNewFloorBusiness"
	if lg != null and lg.is_imperial():
		key = "kNewFloorImperial"
	elif lg != null and lg.is_residential():
		key = "kNewFloorResidential"
	var body: String = loc(key, "%s\nThis level now completed!").replace("%s", name)




	var art: Node2D = null
	if lg != null:
		art = make_floor_art(str(lg.floor_uid), true)
	_notice(loc("kLevelCompleted", "Level Completed"), body, art, FLOOR_ART_SIZE)










const CANTINA_UID: = "floor011"


func _finish_build() -> void :





	var now: = Time.get_unix_time_from_system()
	var left: Array = []
	var done: = false
	for site in _save.building:
		if now >= float((site as Dictionary).get("ends_at", 0.0)):





			_built_insert_ordinary(str((site as Dictionary).get("uid", "")), 
				_site_pos(site as Dictionary))


			mission_event("buildLevels", 1, int((site as Dictionary).get("type", -1)))









			holonet_post(Holonet.NEW_PROD_FLOOR, 
				_rules.name_of(str((site as Dictionary).get("uid", ""))).to_upper())


			Sound.play("endConstruction")










			if str((site as Dictionary).get("uid", "")) == CANTINA_UID:
				Sound.music_special(Sound.Special.CANTINA)



			_finished_names.append([int((site as Dictionary).get("type", -1)), 
				_rules.name_of(str((site as Dictionary).get("uid", "")))])
			done = true
		else:
			left.append(site)
	if not done:
		return
	_save.building = left
	_save.coins = coins
	_save.bux = bux
	_save.elevator_tier = elevator_tier
	_dirty = false
	_write_save()
	_relayout()


	var announce: Array = _finished_names
	_finished_names = []
	for entry in announce:
		var lg2 = null
		for f2 in _floors:
			if str(f2["logic"].floor_name).to_upper() == str(entry[1]).to_upper():
				lg2 = f2["logic"]
				break
		_say_level_completed(lg2, str(entry[1]))





























func gift_level(uid: String) -> bool:
	if uid == "" or not _by_uid.has(uid) or (_save.built as Array).has(uid):
		return false
	for site in _save.building:
		if str((site as Dictionary).get("uid", "")) == uid:
			return false
	var type_id: = int((_by_uid[uid] as Dictionary).get("type", -1))
	_save.building.append(_new_site(uid, type_id))
	_dirty = true
	Sound.play("startConstruction")
	_write_save()
	_relayout()
	for i in _sites.size():
		if str((_sites[i]["site"] as Dictionary).get("uid", "")) == uid:
			_scroll_toward(_camera_aim_for(float(_sites[i]["top"])))
			break
	Achievements.check_floors(self)
	return true





func _new_site(uid: String, type_id: int) -> Dictionary:
	var n: = _build_number()
	return {
		"uid": uid, 
		"type": type_id, 
		"ends_at": Time.get_unix_time_from_system() + _rules.seconds(n) / FloorLogic.TIME_SCALE, 







		"total": _rules.seconds(n) / FloorLogic.TIME_SCALE, 
	}

















func unlock_level(uid: String, cost: int) -> bool:
	if uid == "" or not _by_uid.has(uid) or (_save.built as Array).has(uid):
		return false
	for site in _save.building:
		if str((site as Dictionary).get("uid", "")) == uid:
			return false
	if bux < cost:
		short_bux()
		return false
	var type_id: = int((_by_uid[uid] as Dictionary).get("type", -1))
	bux -= cost
	_save.building.append(_new_site(uid, type_id))
	_dirty = true

















	Sound.play("startConstruction")
	_write_save()
	_relayout()
	return true




























var _welcome_coins: = 0



var _welcome_birthdays: Array = []


var _welcome_birthday_bux: = 1


var _welcome: WelcomeView


















func _imperial_floors() -> int:
	var n: = 0
	for f_i in _floors:
		if bool((f_i["logic"] as Object).call("is_imperial")):
			n += 1
	return n



func simple_message_row(uid: String) -> Dictionary:
	var rows: Variant = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/simple_messages.json"))
	if rows is Array:
		for r_any in (rows as Array):
			if str((r_any as Dictionary).get("uid", "")) == uid:
				return r_any
	return {}


func active_simple_message() -> Dictionary:
	var rows: Variant = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/simple_messages.json"))
	if not (rows is Array):
		return {}
	for r_any in (rows as Array):
		var r: Dictionary = r_any
		var uid: = str(r.get("uid", ""))
		if uid == "":
			continue
		if int((_save.simple_msgs as Dictionary).get(_message_count_key(uid), 0))\
		>= int(r.get("maxShowX", 1)):
			continue


		if _reminder_owner(uid) != "":
			if _reminder_due(uid):
				return r
			continue
		if not message_allowed(r):
			continue
		return r
	return {}






func message_allowed(r: Dictionary) -> bool:
	var req: Dictionary = r.get("requirements", {})
	if req.has("impFloorsGT") and _imperial_floors() <= int(req["impFloorsGT"]):
		return false






	if bool(req.get("HASfbon", false)):
		return false


	var ver: = str(ProjectSettings.get_setting("application/config/version", ""))
	if req.has("clientVerLT") and not _ver_less(ver, str(req["clientVerLT"])):
		return false
	if req.has("clientVerGT") and _ver_less(ver, str(req["clientVerGT"])):
		return false





	return _within_window(str(req.get("timeGT", "")), str(req.get("timeLT", "")))







static func _ver_less(a: String, b: String) -> bool:
	var x: = a.split(".")
	var y: = b.split(".")
	for i in maxi(x.size(), y.size()):
		var xi: int = int(x[i]) if i < x.size() else 0
		var yi: int = int(y[i]) if i < y.size() else 0
		if xi != yi:
			return xi < yi
	return false






























func _within_window(gt: String, lt: String) -> bool:
	var now: = GameEvent.stamp(GameEvent.now())
	if gt != "" and now < gt.replace(" ", "T"):
		return false
	if lt != "" and now > lt.replace(" ", "T"):
		return false
	return true




func try_show_message() -> bool:





	if debug_test_save:
		return false


	if tutorial != null and tutorial.active():
		return false
	if _simple_msg != null and is_instance_valid(_simple_msg):
		return false
	var row: = active_simple_message()
	if row.is_empty():
		return false
	return _open_message(row)



func _open_message(row: Dictionary) -> bool:
	var key: = _message_count_key(str(row.get("uid", "")))
	(_save.simple_msgs as Dictionary)[key] = \
	int((_save.simple_msgs as Dictionary).get(key, 0)) + 1
	_dirty = true
	var v: = SimpleMessageView.new()
	if not v.open(self, row):
		v.queue_free()
		return false
	_simple_msg = v


	v.closed.connect( func() -> void :
		_simple_msg = null
		_child_closed())


	push_over(v)
	return true


var _simple_msg: SimpleMessageView














func _show_welcome_back() -> void :
	var up: bool = _welcome_up()
	var born: Array = _welcome_birthdays.duplicate()
	var listed: bool = born.size() >= 2 and _welcome_coins > 0 and not up
	if not listed:
		_welcome_birthdays.clear()
	if not up:
		_open_welcome_back()
	if listed:
		return
	for who in born:
		_notice(loc("kBirthdayRewardTitle", "Happy Birthday!"), 
			loc("kBirthdayReward", "%1$s has a birthday today! You've earned %2$d Imperial Bux!")
				.replace("%1$s", str(who)).replace("%2$d", str(_welcome_birthday_bux)))


func _open_welcome_back() -> void :
	if _welcome_coins <= 0:
		return
	_welcome = WelcomeView.new()










	Sound.suppressed = true
	_welcome.closed.connect( func() -> void :
		_welcome = null




		if _pending_signoff != "":
			Sound.suppressed = false
		if _play_pending_signoff( func() -> void :
				try_show_message()
				dialog_closed()):
			_child_closed()
			return
		try_show_message()
		Sound.suppressed = false






















		dialog_closed()
		_child_closed())


	_welcome.tree_exited.connect( func() -> void : Sound.suppressed = false)
	_welcome.open(self, _welcome_coins)





const CLOCK_BACK_GRACE: = 300.0





func clock_went_back(seconds: float) -> bool:
	if seconds <= CLOCK_BACK_GRACE:
		return false
	return _jettison_one()



func _jettison_one() -> bool:
	var all: Array = bitizens.all
	if all.is_empty():
		return false




	var pool: Array = all.duplicate()
	pool.shuffle()
	var name: = ""
	for who_any in pool:
		var who: BitizenInfo = who_any
		var n: = str(who.full_name())
		if evict(who):
			name = n
			break
	if name == "":
		return false
	_dirty = true
	_notice(loc("kShasDisappearedTitle", "Level Removed"), 
		loc("kShasDisappeared", 
			"%s has been jettisoned into space due to an airlock accident.") % name)
	return true


func _resume_from_time_away() -> void :
	_welcome_coins = 0
	if _save.last_seen <= 0.0:
		return


	var away: float = (Time.get_unix_time_from_system() - _save.last_seen)\
	* FloorLogic.TIME_SCALE
	if away < 0.0:













		clock_went_back( - away / FloorLogic.TIME_SCALE)
		return
	if away == 0.0:
		return
	for f in _floors:
		_welcome_coins += int(f["logic"].resume_with_time_elapsed(away))



	_check_birthdays()
	if _welcome_coins <= 0:
		return
	coins += _welcome_coins
	_save.coins = coins
	_dirty = true


func _set_popularities() -> void :
	var counts: = _floors_by_type()
	var commercial: = 0
	for t in counts:
		if int(t) in [0, 1, 2, 3]:
			commercial += int(counts[t])
	var base: float = maxf(1.0, float(commercial) / 3.0)
	for f in _floors:
		var lg = f["logic"]
		if lg.products.is_empty():
			continue
		var n: int = int(counts.get(int(f["data"].get("type", -1)), 1))
		lg.popularity = minf(1.0, base / float(maxi(n, 1)))




func _floors_by_type() -> Dictionary:
	var out: = {}
	for f in _floors:
		var data: Dictionary = f["data"]
		if (data.get("product", []) as Array).is_empty() and str(data.get("uid", "")) == LOBBY["uid"]:
			continue
		var t: = int(data.get("type", -1))
		out[t] = int(out.get(t, 0)) + 1
	return out











func _on_arriving(rider: Dictionary) -> void :
	var idx: = int(rider.get("to", -1))
	if idx < 0 or idx >= _rows():
		return


	var level: = level_of_row(idx)
	if level <= 0:
		return





	var tip: int = int((float(elevator_tier) + _const("elevatorRiderTipFloorMultiplier", 1.0))
		* float(level))
	if bool(rider.get("special", false)):
		tip *= SPECIAL_TIP_MULT
	_earn(tip)

	var u: float = SCALE / UI_ART_RATIO
	var bar: = Vector2(0, game_h() - HUD_BAR_H * u)
	_float_text($Hud, "+%d" % tip, bar + Vector2(TIP_HUD_X, TIP_HUD_Y) * u, 
		TIP_COLOUR, HUD_VALUE_FONT, TIP_RISE * u)




	if _lift != null:
		_float_text($World, "+%d" % tip, 
			Vector2(_lift.position.x + TIP_CAR_X * SCALE, 
				_lift.position.y + _lift.car_bottom_y() - TIP_CAR_Y * SCALE), 
			TIP_YELLOW, HUD_VALUE_FONT, TIP_RISE * SCALE / UI_ART_RATIO, true, 
			SCALE / UI_ART_RATIO, TIP_Z)




func _on_special_offered(rider: Dictionary, row: int) -> void :




	if _confirm != null and is_instance_valid(_confirm):
		return




	if not row_is_numbered(row):
		return
	var level: = level_of_row(row)
	var kind: = int(rider.get("vip", 0))










	if kind <= 0 and tutorial != null and tutorial.active() and \
	tutorial.flag("shouldForceGunganToLevel2", 0) != 0:
		var fi_g: int = floor_at_row(row)
		if fi_g < 0:
			return
		if BuildRules.fid_of(str((_floors[fi_g] as Dictionary).get("uid", ""))) != 1:
			return
	_confirm = preload("res://confirm_dialog.gd").new()
	_confirm.confirmed.connect( func() -> void :
		_confirm = null
		if _lift != null:
			_lift.deliver_here())
	_confirm.declined.connect( func() -> void :
		_confirm = null
		if _lift != null:
			_lift.decline_here())
	if kind <= 0:




		_confirm.open(self, loc("kDeliverUnique?Title", "Bitizen"), 
			ConfirmDialog.wrap_body(
				loc("kDeliverUnique?", "Deliver this bitizen to level %d?") % level, self))
		return

























	_confirm.open(self, loc("kDeliverVIP?Title", Vip.TITLE_DELIVERY), 
		ConfirmDialog.wrap_body(
			loc("kDeliverVIP?", Vip.DELIVER_PROMPT) % level, self))






func unique_in_use(seed_u: int) -> bool:
	if _lift != null and is_instance_valid(_lift) and (_lift.unique_seeds() as Array).has(seed_u):
		return true
	return int((_find.get("offer", {}) as Dictionary).get("seed", 0)) == seed_u




func floor_logic_at_row(row: int):
	var i: int = floor_at_row(row)
	return _floors[i]["logic"] if i >= 0 else null










func _notify_vip(rider: Dictionary) -> void :
	var kind: = int(rider.get("vip", 0))
	if kind <= 0 or bool(rider.get("noted", false)):
		return



	Sound.play("swirlVIP")
	_dirty = true



























func _vip_choice_pending() -> bool:
	if _lift == null or not is_instance_valid(_lift):
		return false













	var r: Dictionary = _lift.committed_rider()

	return int(r.get("vip", 0)) > 0






































func _vip_choice_reachable() -> bool:
	if _lift == null or not is_instance_valid(_lift):
		return false
	return _lift.rider_note_shown() or _lift.at_arrivals()










func _tap_vip_choice() -> bool:
	if not _vip_choice_reachable():
		return false
	return _ask_vip_choice()









func _ask_vip_choice() -> bool:
	if not _vip_choice_pending() or (_confirm != null and is_instance_valid(_confirm)):
		return false


	var kind: = int(_lift.committed_rider().get("vip", 0))


	_lift.mark_rider_noted()
	_dirty = true




	_confirm = preload("res://confirm_dialog.gd").new()
	_confirm.confirmed.connect( func() -> void : _confirm = null)
	_confirm.declined.connect( func() -> void :
		_confirm = null
		_save_rider_vip(kind))





	_confirm.open(self, Vip.name_of(kind, self), Vip.notice_of(kind, self), 
		Vip.USE_LABEL, Vip.SAVE_LABEL)
	return true







func _save_rider_vip(kind: int) -> void :
	if not bank_vip(kind):
		var full: = preload("res://confirm_dialog.gd").new()
		full.confirmed.connect( func() -> void : _confirm = null)
		full.declined.connect( func() -> void : _confirm = null)
		_confirm = full
		full.open(self, Vip.lobby_full_title(self), Vip.lobby_full_lines(self), "OK", "")
		return
	if _lift != null:
		_lift.disembark()
	_dirty = true












func announce_costume(title_key: String, fallback: String) -> void :



	if tutorial != null and tutorial.active() and tutorial.flag("allowUnlockPopUp", 0) == 0:
		return
	var pair: Array = loc("kOk,Album", "OK,ALBUM").split(",")
	var d: ConfirmDialog = preload("res://confirm_dialog.gd").new()
	d.confirmed.connect( func() -> void : _open_album_over())
	d.declined.connect( func() -> void : pass)
	d.open(self, loc(title_key, fallback), 
		ConfirmDialog.wrap_body(
			loc("kCostumeUnlocked", "You have unlocked a new Costume!"), self), 
		str(pair[1]).to_upper() if pair.size() > 1 else "ALBUM", 
		str(pair[0]).to_upper() if pair.size() > 0 else "OK")




const TIP_FREQUENCY: = 10

var _tip_deliveries: = 0

























func _on_delivered(rider: Dictionary) -> void :
	_deliver_rider(rider)
	_maybe_tip()
















var tips_off: = false


func _tips_disabled() -> bool:
	if tips_off:
		return true





	if _lift != null and is_instance_valid(_lift) and _lift.rider_is_unique():
		return true
	if tutorial != null and tutorial.active() and tutorial.flag("allowTips", 0) == 0:
		return true
	return false


func _maybe_tip() -> void :
	if _tips_disabled():
		return
	_tip_deliveries += 1
	if _tip_deliveries % TIP_FREQUENCY != 0:
		return
	var key: = "tips_%d" % _save.tip
	var body: String = loc(key, "")
	if body == "" or body == key:
		return
	_save.tip += 1
	_dirty = true




	_notice(loc("kTTTip!sTitle", "Tiny Death Star Tip!"), body)


func _deliver_rider(rider: Dictionary) -> void :


	_tut_event("RIDER_DELIVERED")
	_delivered += 1
	_dirty = true




	if bool(rider.get("costume_new", false)):
		rider["costume_new"] = false
		announce_costume("kCostumeUnlockedTitle", "New Costume!")
	var idx: = int(rider.get("to", -1))
	if idx < 0 or idx >= _rows():
		return
	var level: = level_of_row(idx)

	var si: = site_at_row(idx)
	if si >= 0:
		_deliver_to_site(si, rider)
		return

	var row: int = floor_at_row(idx)
	if row < 0:
		return
	var f: Dictionary = _floors[row]
	var lg = f["logic"]


	_announce_unique(rider, row)


	_play_cutscene_for(row, rider)







































	if int(rider.get("unique", 0)) > 0 and int(rider.get("vip", 0)) <= 0 and not lg.is_imperial():
		lg.pay_frenzy()





	var kind: = int(rider.get("vip", 0))
	if kind > 0:




		Sound.music_special(Sound.Special.VIP_MOVE_IN)
		var why: = use_vip(kind, row)
		if why != "":
			push_warning("VIP %s refused on row %d: %s" % [Vip.name_of(kind, self), row, why])




		if lg.is_imperial() and kind != Vip.Kind.WORKER:
			var moved: bool = lg.hurry(1.0)






			if moved:
				_time_off_row(f, 60.0, kind != Vip.Kind.SUPPLY)












		if kind != Vip.Kind.DECORATOR:
			_send_visitor(f, rider)
		return





	if lg.is_imperial():


		Sound.music_special(Sound.Special.IMPERIAL_SPECIAL if int(rider.get("unique", 0)) > 0
			else Sound.Special.IMPERIAL_STING)
		if lg.hurry(1.0):
			_time_off_row(f, 60.0)
		_send_visitor(f, rider)
		return





	if lg.is_residential():
		var moved_in = null
		if not bool(rider.get("special", false)):
			moved_in = _house_rider(row, rider)
		if moved_in != null:
			_say_moved_in(moved_in, row)












			return



		_send_visitor(f, rider)
		return

	if lg.products.is_empty():
		return






	if lg.hurry(1.0):
		_time_off_row(f, 60.0)
	_send_visitor(f, rider)






























func _deliver_to_site(si: int, rider: Dictionary) -> void :
	var site: Dictionary = _sites[si]["site"]













	if int(rider.get("vip", 0)) == Vip.Kind.FLOORMOVER:
		var m: = unit_of_site(si)
		if m >= 0 and can_move_unit(m):
			_open_move_unit(m, true)
			return



	var off: = 60.0
	if int(rider.get("vip", 0)) == Vip.Kind.WORKER:
		off += Vip.WORKER_HOURS * 3600.0
	site["ends_at"] = maxf(Time.get_unix_time_from_system(), 
		float(site.get("ends_at", 0.0)) - off / FloorLogic.TIME_SCALE)
	_dirty = true
	_tick_construction()




	_time_off_row(_sites[si], off)































func _play_cutscene_for(row: int, rider: Dictionary) -> void :
	var seed_u: = int(rider.get("unique", 0))
	if seed_u <= 0 or row < 0 or row >= _floors.size():
		return
	var who: = Uniques.by_seed(seed_u)
	if who.is_empty():
		return
	var scene: = Cutscenes.for_delivery(str(_floors[row].get("uid", "")), 
		str(who.get("key", "")))
	if scene.is_empty():
		return
	play_cutscene_on(row, str(scene.get("name", "")))





const CUTSCENE_POPUP_DELAY: = 0.1
























func _announce_cutscene() -> void :
	var forced: bool = tutorial != null and tutorial.active()\
	and tutorial.flag("shouldForceAlbumView", 0) != 0
	var key: = "k,Album" if forced else "kOk,Album"
	var pair: Array = loc(key, ",Album" if forced else "OK,ALBUM").split(",")
	var d: ConfirmDialog = preload("res://confirm_dialog.gd").new()
	d.confirmed.connect( func() -> void : _open_album_over(AlbumView.Tab.SCENES))
	d.declined.connect( func() -> void : pass)
	if forced:
		_show_close_button(false)
	d.open(self, loc("kCutsceneUnlocked", "Scene Unlocked"), 
		ConfirmDialog.wrap_body(loc("kCutsceneUnlockedCongrats", 
			"Congratulations! You've unlocked a Scene!"), self), 
		str(pair[1]).to_upper() if pair.size() > 1 else "ALBUM", 
		str(pair[0]).to_upper() if pair.size() > 0 else "")


func play_cutscene_on(row: int, scene: String) -> bool:
	if row < 0 or row >= _floors.size() or scene == "":
		return false
	var f: Dictionary = _floors[row]

	var running = f.get("scene")
	if running != null and is_instance_valid(running):
		return false
	var cs: = Cutscene.new()
	if not cs.load_scene(scene):
		return false







	cs.z_index = 1
	(f["holder"] as Node2D).add_child(cs)
	f["scene"] = cs


	_set_floor_badge(f, "")
	_light_switch_rave(row, true)
	_hold_imp_wanderers(f, true)








	var was_new: bool = not _save.cutscenes.has(scene)
	cs.finished.connect( func() -> void :


		f["scene"] = null
		_hold_imp_wanderers(f, false)
		cs.queue_free()
		if was_new and not scene.begins_with("cs_spy"):
			get_tree().create_timer(CUTSCENE_POPUP_DELAY).timeout.connect(_announce_cutscene))

	if not _save.cutscenes.has(scene):
		_save.cutscenes.append(scene)
		_dirty = true



	mission_event("cutscene", 1)
	return true









func _hold_imp_wanderers(f: Dictionary, on: bool) -> void :
	var holder = f.get("holder")
	if holder == null or not is_instance_valid(holder):
		return
	for c in (holder as Node).get_children():
		if c is Resident and c.has_meta("imp_costume"):
			(c as Resident).hold = on











func _light_switch_rave(row: int, on: bool) -> void :
	if on and row >= 0 and row < _floors.size():
		_dim_floor(_floors[row], true)




func _announce_unique(rider: Dictionary, dest_row: = -1) -> void :
	var seed_u: = int(rider.get("unique", 0))
	if seed_u <= 0:
		return


	Sound.music_special(Sound.Special.CANTINA_SPECIAL)
	var row: = Uniques.by_seed(seed_u)
	if row.is_empty():
		return
	_dirty = true









	if int(row.get("kind", -1)) != Uniques.Kind.UNIQUE:
		return





	if not Holonet.should_post(self, Holonet.NEW_ROOMMATE):
		return
	var poster: = _rider_post_poster(dest_row)
	if poster == null:
		return


	holonet_post(Holonet.RIDER_REBEL if bool(row.get("rebel", false))
		else Holonet.RIDER_IMPERIAL, Uniques.post_name(row, self), poster)








func _rider_post_poster(dest_row: int) -> BitizenInfo:
	if dest_row < 0 or dest_row >= _floors.size():
		return null
	var lg = _floors[dest_row].get("logic")




	if lg == null or lg.is_imperial():
		return null
	var pool: Array = bitizens.for_home_floor(dest_row) if lg.is_residential()\
	else bitizens.for_work_floor(dest_row)
	if pool.is_empty():
		return null
	return pool[randi() % pool.size()]

































func _say_moved_in(who: BitizenInfo, row: int) -> void :
	if not hunting():
		_open_focus_unasked(who)


	_tut_event("MOVED_IN")
	var level: int = level_of_floor(row)








	var fig: Node2D = make_worker(who.to_worker())
	if fig != null:
		fig.scale = Vector2(MOVED_IN_FIGURE, MOVED_IN_FIGURE)
	tell(loc("kNewBitizen", "New bitizen!"), 
		loc("kSHasMovedIn", "%1$s has moved into level %2$d!")
			.replace("%1$s", who.given_name()).replace("%2$d", str(level)), 
		fig, Vector2(BITIZEN_UNITS, BITIZEN_UNITS) * MOVED_IN_FIGURE)



func _open_focus_unasked(who: BitizenInfo) -> void :
	if _focus != null and is_instance_valid(_focus):
		return
	_open_focus(who, self)
	push_over(_focus)





func _open_album_over(tab: = -1) -> void :
	if _album != null and is_instance_valid(_album):
		return
	_open_album(tab)
	push_over(_album)


















func push_over(view: Node) -> void :
	if view == null or not is_instance_valid(view):
		return
	var hid: Array = []
	for scr in _push_candidates():
		if scr == null or not is_instance_valid(scr) or scr == view:
			continue
		if not (scr is CanvasLayer) or not (scr as CanvasLayer).visible:
			continue
		if split_active() and side_of_screen(scr) != side_of_screen(view):
			continue
		(scr as CanvasLayer).visible = false
		hid.append(scr)
	if hid.is_empty():
		return
	_pushed.append(hid)


	view.closed.connect( func() -> void : _pop_pushed(hid), CONNECT_ONE_SHOT)


var _pushed: Array = []


func _pop_pushed(hid: Array) -> void :
	_pushed.erase(hid)
	var back: = false
	for scr in hid:
		if scr != null and is_instance_valid(scr):
			(scr as CanvasLayer).visible = true
			back = true
	if back:

		_show_close_button(true)



func _push_candidates() -> Array:
	var out: Array = _child_screens() + [_planet, _simple_msg, _help, _welcome]
	if not split_active():
		out.append(_menu_view)
	if _album != null and is_instance_valid(_album):
		out.append(_album._page_view)
	return out



func _live(scr: Variant) -> bool:
	if scr == null or not is_instance_valid(scr):
		return false
	return not (scr is CanvasLayer) or (scr as CanvasLayer).visible




func _house_rider(row: int, rider: Dictionary) -> BitizenInfo:
	if bitizens.for_home_floor(row).size() >= FloorLogic.RESIDENT_SLOTS:
		return null



	Sound.music_special(Sound.Special.BITIZEN_MOVE_IN)
	var b: = BitizenInfo.new()
	b.seed_value = int(rider.get("seed", randi()))
	b.race = str(rider.get("race", "human"))
	b.female = bool(rider.get("female", false))








	b.costume = str(rider.get("costume", ""))
	b.home_floor = row


	var had: int = bitizens.for_home_floor(row).size()
	bitizens.add(b)
	_where[b] = row
	_rehouse(row)
	_dirty = true
	Sound.play("bitizensMovedIn")
	if had > 0:
		holonet_post(Holonet.NEW_ROOMMATE, b.full_name(), bitizens.for_home_floor(row)[0])
	else:
		holonet_post(Holonet.NEW_BITIZEN, "", b)
	return b











func rent_cost() -> int:
	return int(_const("hurryMoveInCostBux", 2.0))


func rent_bedroom(row: int) -> BitizenInfo:
	if row < 0 or row >= _floors.size():
		return null
	if not _floors[row]["logic"].is_residential():
		return null
	if bitizens.for_home_floor(row).size() >= FloorLogic.RESIDENT_SLOTS:
		return null
	var cost: = rent_cost()
	if bux < cost:
		short_bux()
		return null
	bux -= cost
	var b: = BitizenInfo.new()
	b.seed_value = randi()



	b.race = RaceTable.spawn_atlas(level_count())
	b.female = randf() < 0.5
	b.home_floor = row


	var had: int = bitizens.for_home_floor(row).size()
	bitizens.add(b)
	_where[b] = row
	_rehouse(row)
	_dirty = true
	if had > 0:
		holonet_post(Holonet.NEW_ROOMMATE, b.full_name(), bitizens.for_home_floor(row)[0])
	else:
		holonet_post(Holonet.NEW_BITIZEN, "", b)
	return b















func _on_customer(row: int) -> void :
	if row < 0 or row >= _floors.size():
		return
	var f: Dictionary = _floors[row]









	var bought: Array = []
	var slot: int = -1
	if f["logic"].in_rush():
		bought = f["logic"].buy_one_of_each_product()
		if bought.is_empty():
			return
		slot = int(bought[0])
	else:
		slot = f["logic"].buy_random_product()
		if slot < 0:
			return
		bought = [slot]











	if _dragging:
		return




	if FloorLogic.TIME_SCALE > 1.0:
		var walking_now: = 0
		for c in f["holder"].get_children():
			if c is Visitor:
				walking_now += 1
		if walking_now + int(f["door"].queued()) >= MAX_VISIBLE_CUSTOMERS:
			return

	var g: Node2D = preload("res://generic_bitizen.gd").new()

	if not g.generate(RaceTable.spawn_atlas(level_count()), randi(), randf() < 0.5):
		return



	_enter_floor(f, func() -> void :



		if FloorLogic.TIME_SCALE > 1.0:
			var walking: = 0
			for c in f["holder"].get_children():
				if c is Visitor:
					walking += 1
			if walking >= MAX_VISIBLE_CUSTOMERS:
				return
		var v: Visitor = preload("res://visitor.gd").new()
		f["holder"].add_child(v)





		v.start(g, f["logic"], f["art"], VISITOR_ENTER_X, FLOOR_W + VISITOR_W, 
			FLOOR_H - LEVEL_STAND - VISITOR_H, slot, bought)





		var paid: = 0
		for s_any in bought:
			paid += f["logic"].unit_price(int(s_any))
		_float_text($World, "+%d" % paid, 
			Vector2(f["holder"].position.x + (VISITOR_ENTER_X + TIP_FLOOR_X) * SCALE, 
				f["holder"].position.y + (FLOOR_H - LEVEL_STAND - VISITOR_H - TIP_FLOOR_Y)
					* SCALE), 
			TIP_YELLOW, HUD_VALUE_FONT, TIP_RISE * SCALE / UI_ART_RATIO, true, 
			SCALE / UI_ART_RATIO, TIP_Z))





func _enter_floor(f: Dictionary, entrant: Callable) -> void :
	if f.has("door") and is_instance_valid(f["door"]):
		f["door"].admit(entrant)
	else:
		entrant.call()



var last_visitor: Dictionary = {}



func _send_visitor(f: Dictionary, rider: Dictionary) -> void :






	last_visitor = rider.duplicate()
	var g: Node2D = make_rider_figure(rider)
	if g == null:
		return


	_enter_floor(f, func() -> void :
		var v: Visitor = preload("res://visitor.gd").new()





		v.set_meta("fig_seed", int(rider.get("seed", -1)))
		f["holder"].add_child(v)
		v.start(g, f["logic"], f["art"], VISITOR_ENTER_X, FLOOR_W + VISITOR_W, 
			FLOOR_H - LEVEL_STAND - VISITOR_H))























const SITE_POS_TOP: = 1 << 30

func _site_pos(st: Dictionary) -> int:
	return int(st.get("pos", SITE_POS_TOP))








func _built_insert_ordinary(uid: String, pos: int) -> void :
	if uid == "":
		return
	var seen: = 0
	for i in (_save.built as Array).size():
		var d: Dictionary = _floor_data(str(_save.built[i]))
		if d.is_empty() or int(d.get("type", 0)) == 4:
			continue
		if seen == pos:
			(_save.built as Array).insert(i, uid)
			return
		seen += 1
	(_save.built as Array).append(uid)












func _merge_stack(floors_top: Array, sites_top: Array) -> Array:
	var floors_bottom: Array = floors_top.duplicate()
	floors_bottom.reverse()
	var sited: Array = []
	for k in sites_top.size():
		var e: Dictionary = sites_top[k]
		sited.append({"e": e, "ord": k, 
			"pos": clampi(_site_pos(e["site"] as Dictionary), 0, floors_bottom.size())})
	sited.sort_custom( func(a: Dictionary, b: Dictionary) -> bool:
		if int(a["pos"]) != int(b["pos"]):
			return int(a["pos"]) < int(b["pos"])
		return int(a["ord"]) > int(b["ord"]))

	var out: Array = []
	var si: = 0
	for k in floors_bottom.size():
		while si < sited.size() and int(sited[si]["pos"]) <= k:
			out.append({"kind": "site", "e": sited[si]["e"]})
			si += 1
		out.append({"kind": "floor", "d": floors_bottom[k]})
	while si < sited.size():
		out.append({"kind": "site", "e": sited[si]["e"]})
		si += 1
	out.reverse()
	return out


func _build_row_map() -> void :
	_row_map.clear()


	var above: = 0
	for f in _floors:
		if not f["logic"].is_imperial():
			above += 1



	var sites: = 0
	for e in _sites:
		if not _site_is_imperial(e):
			sites += 1










	var stack: Array = []
	for i in _sites.size():
		if _site_is_imperial(_sites[i]):
			continue
		stack.append({"kind": "site", "i": i, "top": float(_sites[i]["top"])})
	for i in _floors.size():
		if _floors[i]["logic"].is_imperial():
			continue
		stack.append({"kind": "floor", "i": i, "top": float(_floors[i]["top"])})
	stack.sort_custom( func(a: Dictionary, b: Dictionary) -> bool:
		return float(a["top"]) < float(b["top"]))
	for k in stack.size():
		var u: Dictionary = stack[k]
		_row_map.append({"kind": str(u["kind"]), "i": int(u["i"]), 
			"level": above + sites - k})



	for i in _specials.size():
		_row_map.append({"kind": "special", "i": i, "level": 0, "numbered": false})
	var n: = 0
	for i in _floors.size():
		if not _floors[i]["logic"].is_imperial():
			continue
		n += 1
		_row_map.append({"kind": "floor", "i": i, "level": - n})


	for i in _sites.size():
		if not _site_is_imperial(_sites[i]):
			continue
		n += 1
		_row_map.append({"kind": "site", "i": i, "level": - n})
	for r in _row_map.size():
		var e: Dictionary = _row_map[r]
		if str(e["kind"]) == "floor":
			(_floors[int(e["i"])] as Dictionary)["level"] = int(e["level"])
			(_floors[int(e["i"])] as Dictionary)["row"] = r




func _site_is_imperial(entry: Dictionary) -> bool:
	return int((entry["site"] as Dictionary).get("type", -1)) == 4







func site_at_row(row: int) -> int:
	if row < 0 or row >= _row_map.size():
		return -1
	var r: Dictionary = _row_map[row]
	return int(r["i"]) if str(r["kind"]) == "site" else -1




func _arrivals_row() -> int:
	for r in _row_map.size():
		if int((_row_map[r] as Dictionary)["level"]) == 1:
			return r
	return maxi(0, _rows() - 1)


func floor_at_row(row: int) -> int:
	if row < 0 or row >= _row_map.size():
		return -1
	var r: Dictionary = _row_map[row]
	return int(r["i"]) if str(r["kind"]) == "floor" else -1


func _rows() -> int:
	return _row_map.size() if not _row_map.is_empty() else _sites.size() + _floors.size()





































func _relayout() -> void :
	if not relayout_on_change:
		return
	if _row_bound_open():
		_relayout_pending = true
		return
	_rebuild_column()











func has_modal_open() -> bool:



	if split_active():
		return _tower_side_covered()
	if _row_bound_open():
		return true




	for scr in _child_screens():
		if scr != null and is_instance_valid(scr):
			return true
	for scr2 in _modal_extras():
		if scr2 != null and is_instance_valid(scr2):
			return true
	for c in get_children():
		if c is ConfirmDialog:
			return true
	return false


func _row_bound_open() -> bool:
	for scr in [_stock, _residence, _focus, _hire, _hire_pick, _newjob, _move, _dress, 
			_costume_shop]:
		if scr != null and is_instance_valid(scr):
			return true
	return false



















func _replace_hunt_target() -> void :
	if not _find.is_empty() and int(_find.get("phase", -1)) == FindPhase.HUNT and _find.has("row"):
		var want_uid: String = str(_find.get("uid", ""))
		var hunt_row: = -1
		for i in _floors.size():
			if str(_floors[i]["uid"]) == want_uid:
				hunt_row = i
				break
		var seed_u: int = int((_find.get("offer", {}) as Dictionary).get("seed", -1))
		if hunt_row >= 0 and seed_u >= 0 and want_uid != "":
			_find["row"] = hunt_row
			_place_hidden(hunt_row, seed_u)
		else:


			_give_up_find()


















func _snapshot_walks() -> Dictionary:
	var out: = {}
	for hp in _walk_holders():
		for p in _walk_keys(str(hp[0]), hp[1]):
			var st: Dictionary = (p[1] as Resident).walk_state()



			st["order"] = (p[1] as Node).get_index()
			out[p[0]] = st
	return out



func _walk_holders() -> Array:
	var out: Array = []
	for i in _floors.size():
		if _floor_holders.has(i) and is_instance_valid(_floor_holders[i]):
			out.append([str(_floors[i]["uid"]), _floor_holders[i]])
	for st in _sites:



		var h = (st as Dictionary).get("holder")
		if h != null and is_instance_valid(h):
			out.append(["site:" + str(((st as Dictionary)["site"] as Dictionary).get("uid", "")), h])
	return out


func _walk_keys(uid: String, holder: Node) -> Array:




	var pairs: Array = []
	var seen: = {}
	for c in holder.get_children():
		if not (c is Resident) or c.is_queued_for_deletion():
			continue
		var kind: = ""
		var id: = ""
		if c.has_meta("hidden_find"):
			kind = "find"
			id = str(c.get_meta("hidden_find"))
		elif c.has_meta("site_worker"):
			kind = "crew"
		elif c.has_meta("staff") and c.has_meta("bit_seed"):
			kind = "bit"
			id = str(c.get_meta("bit_seed"))
		elif c.has_meta("staff"):
			kind = "imp"
		else:
			continue
		var base: = "%s|%s|%s" % [uid, kind, id]
		var n: int = int(seen.get(base, 0))
		seen[base] = n + 1
		pairs.append(["%s|%d" % [base, n], c])
	return pairs





func _restore_walks(walks: Dictionary) -> int:
	if walks.is_empty():
		return 0
	var n: = 0
	for hp in _walk_holders():
		var placed: Array = []
		for p in _walk_keys(str(hp[0]), hp[1]):
			if walks.has(p[0]):
				(p[1] as Resident).restore_walk(walks[p[0]])
				placed.append([int((walks[p[0]] as Dictionary).get("order", 0)), p[1]])
				n += 1


		var slots: Array = []
		for q in placed:
			slots.append((q[1] as Node).get_index())
		slots.sort()
		placed.sort_custom( func(x, y): return int(x[0]) < int(y[0]))
		for k in placed.size():
			(hp[1] as Node).move_child(placed[k][1], slots[k])
	return n


func _rebuild_column() -> void :
	_relayout_pending = false
	var was_arrivals: int = _arrivals_row()
	var pitch: float = (FLOOR_H + GAP) * SCALE

	_write_save()

	var walks: = _snapshot_walks()


	var leavers: = _snapshot_leavers()


	_kept_imps = {}
	for i_k in _floors.size():
		if _floor_holders.has(i_k) and is_instance_valid(_floor_holders[i_k]):
			var outfits_k: Array = []
			for c_k in (_floor_holders[i_k] as Node).get_children():
				if c_k.has_meta("imp_costume") and not c_k.is_queued_for_deletion():
					outfits_k.append(str(c_k.get_meta("imp_costume")))
			if not outfits_k.is_empty():
				_kept_imps[str(_floors[i_k]["uid"])] = outfits_k
	_kept_where = {}
	for b_k in _where:
		var uid_k: = _row_to_uid(int(_where[b_k]))
		if uid_k != "":
			_kept_where[(b_k as BitizenInfo).seed_value] = uid_k


























































	_tearing_down = true
	for c_lg in get_children():
		if c_lg is FloorLogic:
			c_lg.set_process(false)
			remove_child(c_lg)
			c_lg.queue_free()
	for c in $World.get_children():
		if c == _lift:
			continue
		$World.remove_child(c)
		c.queue_free()
	_tearing_down = false
	_floors.clear()
	_sites.clear()
	_specials.clear()
	_specials_state = ""
	_floor_holders.clear()
	_row_map.clear()
	_where.clear()
	_top = null






	for e_l in leavers:
		_leaving_seeds[int(e_l[1])] = true
	for q_any in _arrivals.values():
		for e_any in q_any:
			e_any["at_door"] = false
	_figures_instant = true
	_build_column(false)
	_figures_instant = false
	_restore_leavers(leavers)

	var shift: int = _arrivals_row() - was_arrivals



































	_replace_hunt_target()

	last_walks_restored = _restore_walks(walks)
	_kept_imps = {}
	if _lift != null and is_instance_valid(_lift):
		_lift.resize_column(_rows(), _arrivals_row(), shift)


	_scroll = clampf(_scroll + float(shift) * pitch, _scroll_min(), _scroll_max())
	_place_world()
	_dirty = true










func _bottom_scene_y() -> float:
	return 120.0 + _rows() * (FLOOR_H + GAP) * SCALE - BOTTOM_NUDGE * SCALE



func row_is_numbered(row: int) -> bool:
	if row < 0 or row >= _row_map.size():
		return false
	return bool((_row_map[row] as Dictionary).get("numbered", true))








func level_of_floor_index(idx: int) -> int:
	for row in _row_map.size():
		var r: Dictionary = _row_map[row]
		if str(r["kind"]) == "floor" and int(r["i"]) == idx:
			return int(r["level"])
	return 0


func level_of_row(row: int) -> int:
	if row < 0 or row >= _row_map.size():
		return 0
	return int((_row_map[row] as Dictionary)["level"])


func _owned_uids() -> Array:
	var out: Array = []
	for f in _floors:
		out.append(str(f.get("uid", "")))
	for site in _save.building:
		out.append(str((site as Dictionary).get("uid", "")))
	return out





func _add_site(site: Dictionary, idx: int, at: int) -> void :
	var y: float = 120 + idx * (FLOOR_H + GAP) * SCALE
	var holder: = Node2D.new()
	holder.position = Vector2(FLOOR_X * SCALE, y)
	holder.scale = Vector2(SCALE, SCALE)
	$World.add_child(holder)





	var art: Node2D = preload("res://floor_art.gd").new()
	holder.add_child(art)
	art.load_floor(SITE_ART)















	for i in SITE_WORKERS:
		var g: Node2D = preload("res://generic_bitizen.gd").new()
		if g.generate(SITE_WORKER_RACE, SITE_WORKER_SEED, false):








			var w: Resident = preload("res://resident.gd").new()
			w.set_meta("site_worker", true)
			holder.add_child(w)
			w.start(g, SITE_WORKER_X + i * SITE_WORKER_PITCH, 
				FLOOR_H - LEVEL_STAND - SITE_WORKER_H, SITE_WORKER_SEED + i * 7919)

	var type_id: = int(site.get("type", 0))
	var header: = _add_header(y, CATEGORY_NAMES.get(type_id, "LEVEL"), header_bg(type_id), 
		HEADER_TEXT_BY_TYPE.get(type_id, Color.WHITE), false)
	_sites.append({"site": site, "header": header, "holder": holder, "top": y, "at": at})


func _add_floor(data: Dictionary, idx: int) -> void :
	var holder: = Node2D.new()
	holder.position = Vector2(FLOOR_X * SCALE, 120 + idx * (FLOOR_H + GAP) * SCALE)
	holder.scale = Vector2(SCALE, SCALE)
	$World.add_child(holder)

	var art: Node2D = preload("res://floor_art.gd").new()
	holder.add_child(art)
	art.load_floor(data["_art"])

	art.set_decorated((_save.decor_floors as Array).has(str(data.get("uid", ""))), 
		active_event())

	var door: FloorDoor = preload("res://floor_door.gd").new()
	holder.add_child(door)
	door.setup(FLOOR_DOOR)

	var logic: Node = preload("res://floor.gd").new()
	logic.setup(data)





















	var my_uid: = str(data.get("uid", ""))
	var staff_row: int = _floors.size()
	_floor_holders[staff_row] = holder
	if logic.is_residential():
		_house_into(holder, staff_row)
	elif logic.is_imperial():
		pass
	elif not logic.products.is_empty():
		_staff_floor(logic, holder, staff_row)
	logic.coins_earned.connect(_earn)
	logic.restocked.connect( func(_slot: int) -> void :
		mission_event("restock")
		Sound.play("floorStocked"))

	if logic.is_imperial():
		var craft_fid: int = BuildRules.fid_of(str(data.get("uid", "")))




		logic.crafted.connect( func(sl: int) -> void :
			_add_crafting(craft_fid, sl, 1)









			_earn_medals(logic, sl))




















	var post_stocked: = func() -> void :
		holonet_post(Holonet.FLOOR_STOCKED, str(logic.floor_name).to_upper(), 
			_a_worker_of(_uid_to_row(my_uid)))


	logic.fully_stocked.connect( func(prize: int) -> void :
		post_stocked.call()
		if prize > 0:
			_earn(prize))












	logic.full_stock_bux.connect( func(prize: int) -> void :
		post_stocked.call()
		bux += prize
		_dirty = true
		_notice(loc("kFullyStockedBonusTitle", "Fully Stocked!"), 
			loc("kFullyStockedBonus", 
				"You've earned a %s bonus for fully stocking this level!")
				%(loc("kD Tower Bux", "%d Imperial Bux") % prize)))













	logic.frenzy_started.connect( func(_n: int) -> void :
		post_stocked.call()
		_dirty = true
		_notice(loc("kFullyStockedFrenzyTitle", "Fully Stocked!"), 
			loc("kFullyStockedFrenzy", 
				"Fully stocking this level has started a buying frenzy!")))


	logic.ran_dry.connect( func() -> void :

		Sound.play("floorClosed")
		holonet_post(Holonet.FLOOR_CLOSED, str(logic.floor_name).to_upper(), 
			_a_worker_of(_uid_to_row(my_uid))))













	logic.customer_arrived.connect( func() -> void : _on_customer(_uid_to_row(my_uid)))




	add_child(logic)

	var lobby: bool = (data.get("product", []) as Array).is_empty()
	var type_id: = int(data.get("type", 0))









	var head_bg: = header_bg(type_id)
	var head_col: Color = HEADER_TEXT_ARRIVALS if lobby else HEADER_TEXT_BY_TYPE.get(
		type_id, Color.WHITE)
	var header: = _add_header(120 + idx * (FLOOR_H + GAP) * SCALE, str(data.get("name", "?")), 
		head_bg, head_col, not lobby and type_id != 5 and type_id != 4)
	if type_id == 5:
		_add_resident_marks(header, 120 + idx * (FLOOR_H + GAP) * SCALE, head_bg, head_col)


	var uid: = str(data.get("uid", ""))
	if _save.floors.has(uid):
		logic.from_state(_save.floors[uid])

	_floors.append({"data": data, "logic": logic, "art": art, "header": header, 
		"holder": holder, "top": holder.position.y, "uid": uid, "door": door})





func _staff_floor(logic, holder: Node2D, idx: int) -> void :
	_populate(logic, holder, idx)





















func _apply_kept_placements() -> void :
	if _kept_where.is_empty():
		return
	for b_any in bitizens.all:
		var b: BitizenInfo = b_any
		var row: = _uid_to_row(str(_kept_where.get(b.seed_value, "")))
		if row != BitizenInfo.NONE and (row == b.home_floor or row == b.work_floor):
			_where[b] = row
	_kept_where = {}


func _roll_placements() -> void :
	_where.clear()
	for b_any in bitizens.all:
		var b: BitizenInfo = b_any
		var home: = b.home_floor
		var work: = b.work_floor
		if home != BitizenInfo.NONE and work != BitizenInfo.NONE:
			_where[b] = home if randi() % 3 == 1 else work
		elif home != BitizenInfo.NONE:
			_where[b] = home
		elif work != BitizenInfo.NONE:
			_where[b] = work
	_dirty = true



const HIRE_STAND_MAX: = 2



func _standing_elsewhere_count(row: int, who: BitizenInfo) -> int:
	var n: = 0
	for b in _standing_on(row):
		if b != who:
			n += 1
	return n



func _standing_on(row: int) -> Array:
	var out: Array = []
	for b_any in bitizens.all:
		if int(_where.get(b_any, BitizenInfo.NONE)) == row:
			out.append(b_any)
	return out


















func staff_of(row: int) -> Array:
	var out: Array = bitizens.for_work_floor(row)
	if row < 0 or row >= _floors.size():
		return out
	var fid: int = BuildRules.fid_of(str(_floors[row]["logic"].floor_uid))
	var dream: Array = []
	var rest: Array = []
	for b_any in out:
		var b: = b_any as BitizenInfo
		if b.in_dream_job(fid):
			dream.append(b)
		else:
			rest.append(b)
	return dream + rest


func _populate(logic, holder: Node2D, row: int) -> void :



	_staff_data(logic, row)
	_draw_standing(logic, holder, row)






func _staff_data(logic, row: int) -> void :
	if logic != null and not logic.is_residential():
		logic.workers.clear()
		logic.num_dreamers = 0
		var fid: int = BuildRules.fid_of(str(logic.floor_uid))
		for b_any in staff_of(row):
			var b: = b_any as BitizenInfo
			logic.workers.append(b.to_worker())
			if b.in_dream_job(fid):
				logic.num_dreamers += 1











		logic.migrate_clock()












func _draw_standing(logic, holder: Node2D, row: int) -> void :
	var wo: Array = _want_on(logic, row)
	var want: Dictionary = wo[0]
	var order: Array = wo[1]




	var uid: = str(logic.floor_uid) if logic != null else ""
	var instant: = _figures_instant or not animate_figures
	var held: = not instant and hunting()
	if not instant:
		_prune_arrivals(uid, want)
	var have: = {}
	var seen_h: = {}
	var imps: = 0
	for c in holder.get_children():
		if not (c is Resident) or not c.has_meta("staff") or c.is_queued_for_deletion()\
		or c.has_meta("leaving"):
			continue
		if c.has_meta("imp_costume"):
			imps += 1
			continue
		if not c.has_meta("bit_seed"):
			continue
		have[_figure_key("vip" if c.has_meta("vip") else "bit", int(c.get_meta("bit_seed")), 
			seen_h)] = c
	for k_h in have:
		if not want.has(k_h):


			if instant or (have[k_h] as Node).has_meta("vip"):
				_remove_figure(have[k_h])
			elif not held:
				_start_leave(have[k_h])
	for k_o in order:
		var w: Array = want[k_o]
		var who: BitizenInfo = w[0]
		if have.has(k_o):
			var fig: Resident = have[k_o]
			var look: = str(who.to_worker())
			if str(fig.get_meta("look", "")) != look:
				fig.set_body(_make_worker(who.to_worker()))
				fig.set_meta("look", look)
				fig.set_meta("worker", who.to_worker())
			continue

		if not bool(w[2]) and _is_leaving(who.seed_value):
			continue
		if _arrival_pending(uid, k_o):
			continue
		if instant:
			_place_wanderer(holder, who, _random_spot(), int(w[1]), bool(w[2]))
		elif not held:



			if not bool(w[2]) and _start_leave_elsewhere(who.seed_value, holder):
				continue
			_queue_arrival(uid, k_o)
	if logic != null and logic.is_imperial() and imps == 0:
		_add_imp_wanderers(holder, _kept_imps.get(str(logic.floor_uid), []))


		if row >= 0 and row < _floors.size() and _floors[row].get("holder") == holder:
			var sc = _floors[row].get("scene")
			if sc != null and is_instance_valid(sc):
				_hold_imp_wanderers(_floors[row], true)



func _figure_key(kind: String, id: int, seen: Dictionary) -> String:
	var base: = "%s|%d" % [kind, id]
	var n: = int(seen.get(base, 0))
	seen[base] = n + 1
	return "%s|%d" % [base, n]






func _want_on(logic, row: int) -> Array:
	var want: = {}
	var order: Array = []
	var seen_w: = {}
	for b_any in _standing_on(row):
		var b: BitizenInfo = b_any
		var k: = _figure_key("bit", b.seed_value, seen_w)
		want[k] = [b, -1, false]
		order.append(k)
	if logic != null and str(logic.floor_uid) == str(LOBBY["uid"]):







































		for v_any in (_save.vips as Array):
			var kind: = int(v_any)
			var guest: = BitizenInfo.new()
			guest.seed_value = kind
			var sheet: = Vip.race_for(kind, active_event())
			guest.race = sheet if sheet != "" else RaceTable.FALLBACK
			var k_v: = _figure_key("vip", kind, seen_w)

			var occ: = int(seen_w["vip|%d" % kind]) - 1
			want[k_v] = [guest, LOBBY_VIP_WANDER_SEED + occ * 7919 + kind, true]
			order.append(k_v)
	return [want, order]




func _remove_figure(fig: Node) -> void :
	if fig != null and is_instance_valid(fig):
		fig.queue_free()





var _spot_rng: = RandomNumberGenerator.new()
func _random_spot() -> float:
	return _spot_rng.randf_range(Resident.LEFT_X, Resident.RIGHT_X)


















const ARRIVAL_GAP: = 2.0



var animate_figures: = true

var _figures_instant: = false

var _leaving_seeds: = {}

var _arrivals: = {}
var _arrival_wait: = {}
var _arrival_next_id: = 0
var _was_hunting: = false


var _tearing_down: = false


func _is_leaving(seed_v: int) -> bool:
	if not _leaving_seeds.has(seed_v):
		return false
	var f = _leaving_seeds[seed_v]
	if typeof(f) == TYPE_BOOL:
		return true
	if f == null or not is_instance_valid(f) or (f as Node).is_queued_for_deletion():

		_leaving_seeds.erase(seed_v)
		return false
	return true




func _start_leave(fig: Node) -> void :
	if fig == null or not is_instance_valid(fig) or not (fig is Resident)\
	or fig.has_meta("leaving"):
		return
	var seed_v: = int(fig.get_meta("bit_seed", 0))
	if fig.has_meta("staff"):
		fig.remove_meta("staff")
	fig.set_meta("leaving", true)
	_leaving_seeds[seed_v] = fig
	fig.tree_exiting.connect(_on_leaver_gone.bind(seed_v, fig))
	(fig as Resident).leave(FLOOR_W + VISITOR_W)



func _start_leave_elsewhere(seed_v: int, except: Node) -> bool:
	for h in _floor_holders.values():
		if h == null or not is_instance_valid(h) or h == except:
			continue
		for c in (h as Node).get_children():
			if c is Resident and c.has_meta("staff") and not c.has_meta("vip")\
			and not c.is_queued_for_deletion() and c.has_meta("bit_seed")\
			and int(c.get_meta("bit_seed")) == seed_v:
				_start_leave(c)
				return true
	return false


func _on_leaver_gone(seed_v: int, fig: Node) -> void :
	if _tearing_down:
		return


	if not _leaving_seeds.has(seed_v) or typeof(_leaving_seeds[seed_v]) == TYPE_BOOL\
	or not is_same(_leaving_seeds[seed_v], fig):
		return
	_leaving_seeds.erase(seed_v)
	_after_leave.call_deferred(seed_v)



func _after_leave(seed_v: int) -> void :
	if not is_inside_tree() or _is_leaving(seed_v):
		return
	for b_any in bitizens.all:
		var b: BitizenInfo = b_any
		if b.seed_value == seed_v:
			var row: = int(_where.get(b, BitizenInfo.NONE))
			if row != BitizenInfo.NONE:
				_restaff(row)
			return


func _arrival_pending(uid: String, key: String) -> bool:
	for e in _arrivals.get(uid, []):
		if str(e["key"]) == key:
			return true
	return false


func _queue_arrival(uid: String, key: String) -> void :
	if uid == "":
		return
	_arrival_next_id += 1
	if not _arrivals.has(uid):
		_arrivals[uid] = []
	(_arrivals[uid] as Array).append({"id": _arrival_next_id, "key": key, "at_door": false})



func _prune_arrivals(uid: String, want: Dictionary) -> void :
	if not _arrivals.has(uid):
		return
	var q: Array = _arrivals[uid]
	for i in range(q.size() - 1, -1, -1):
		if not bool(q[i]["at_door"]) and not want.has(str(q[i]["key"])):
			q.remove_at(i)



func _tick_arrivals(dt: float) -> void :
	var h: = hunting()
	if _was_hunting and not h:

		for i in _floors.size():
			_restaff(i)
	_was_hunting = h
	if _arrivals.is_empty() or h:
		return
	for uid in _arrivals.keys():
		var q: Array = _arrivals[uid]
		if q.is_empty():
			_arrivals.erase(uid)
			_arrival_wait.erase(uid)
			continue
		_arrival_wait[uid] = float(_arrival_wait.get(uid, 0.0)) - dt
		if bool(q[0]["at_door"]) or float(_arrival_wait[uid]) > 0.0:
			continue
		var row: = _uid_to_row(str(uid))
		if row == BitizenInfo.NONE:
			_arrivals.erase(uid)
			_arrival_wait.erase(uid)
			continue
		q[0]["at_door"] = true
		var id: = int(q[0]["id"])
		var u: = str(uid)


		_enter_floor(_floors[row], func() -> void : _admit_arrival(u, id))


func _admit_arrival(uid: String, id: int) -> void :
	var q: Array = _arrivals.get(uid, [])
	var e: = {}
	for i in q.size():
		if int(q[i]["id"]) == id:
			e = q[i]
			q.remove_at(i)
			break
	if e.is_empty():
		return
	_arrival_wait[uid] = ARRIVAL_GAP
	var row: = _uid_to_row(uid)
	if row == BitizenInfo.NONE or not _floor_holders.has(row):
		return
	var holder: Node2D = _floor_holders[row]
	if not is_instance_valid(holder):
		return

	var w: Array = (_want_on(_floors[row]["logic"], row)[0] as Dictionary).get(str(e["key"]), [])
	if w.is_empty():
		return
	var who: BitizenInfo = w[0]
	var is_vip: = bool(w[2])
	if not is_vip:
		if _is_leaving(who.seed_value) or _start_leave_elsewhere(who.seed_value, holder):
			return
		if _figure_of(row, who.seed_value) != null:
			return
	var r: Resident = _place_wanderer(holder, who, VISITOR_ENTER_X, int(w[1]), is_vip)
	if r != null:
		r.enter_to(_random_spot())



func _snapshot_leavers() -> Array:
	var out: Array = []
	for hp in _walk_holders():
		for c in (hp[1] as Node).get_children():
			if c is Resident and c.has_meta("leaving") and not c.is_queued_for_deletion():
				out.append([str(hp[0]), int(c.get_meta("bit_seed", 0)), c.get_meta("worker", {}), 
					(c as Resident).walk_state()])
	return out


func _restore_leavers(list: Array) -> void :
	for e in list:
		var seed_v: = int(e[1])
		var holder: Node = null
		for hp in _walk_holders():
			if str(hp[0]) == str(e[0]):
				holder = hp[1]
		var g: Node2D = _make_worker(e[2]) if holder != null and not (e[2] as Dictionary).is_empty()\
		else null
		if g == null:

			_leaving_seeds.erase(seed_v)
			_after_leave.call_deferred(seed_v)
			continue
		var r: Resident = preload("res://resident.gd").new()
		r.set_meta("bit_seed", seed_v)
		r.set_meta("worker", e[2])
		holder.add_child(r)
		r.start(g, float((e[3] as Dictionary).get("x", 0.0)), FLOOR_H - 2 - 24, seed_v)
		_start_leave(r)
		r.restore_walk(e[3])










































func _add_imp_wanderers(holder: Node2D, kept: Array = []) -> void :
	var wearable: Array = []
	for key_any in IMP_WANDER_COSTUMES:
		if not Costumes.by_key(str(key_any)).is_empty():
			wearable.append(str(key_any))
	if wearable.is_empty():
		return
	var n: int = randi_range(IMP_WANDER_MIN, IMP_WANDER_MAX)
	var outfits: Array = []
	for _i in n:
		outfits.append(str(wearable[randi() % wearable.size()]))




	if not kept.is_empty():
		outfits = kept
	for i in outfits.size():
		var g: Node2D = preload("res://generic_bitizen.gd").new()
		if not g.generate(IMP_WANDER_RACE, IMP_WANDER_SEED, false, str(outfits[i])):
			g.free()
			continue
		var w: Resident = preload("res://resident.gd").new()
		w.set_meta("imp_costume", str(outfits[i]))


		w.set_meta("staff", true)
		holder.add_child(w)
		w.start(g, randf_range(Resident.LEFT_X, Resident.RIGHT_X), 
			FLOOR_H - LEVEL_STAND - IMP_WANDER_H, IMP_WANDER_SEED + i * 7919)







func _place_wanderer(holder: Node2D, b: BitizenInfo, at_x: float, wander_seed: = -1, 
		is_vip: = false) -> Resident:
	var g: Node2D = _make_worker(b.to_worker())
	if g == null:
		return null
	var r: Resident = preload("res://resident.gd").new()
	r.set_meta("staff", true)

	r.set_meta("look", str(b.to_worker()))


	r.set_meta("worker", b.to_worker())
	if is_vip:
		r.set_meta("vip", true)




	r.set_meta("bit_seed", b.seed_value)
	holder.add_child(r)
	r.start(g, at_x, FLOOR_H - 2 - 24, b.seed_value if wander_seed < 0 else wander_seed)
	return r


func _house_into(holder: Node2D, row: int) -> void :
	_populate(_floors[row]["logic"] if row < _floors.size() else null, holder, row)


func _rehouse(row: int) -> void :
	if row < 0 or row >= _floors.size() or not _floor_holders.has(row):
		return
	_populate(_floors[row]["logic"], _floor_holders[row], row)












func unassign(who: BitizenInfo) -> bool:
	var was: = who.work_floor
	if was == BitizenInfo.NONE:
		return false
	_dream_leave(who, was)
	bitizens.set_work(who, BitizenInfo.NONE)





	if who.home_floor != BitizenInfo.NONE:
		_where[who] = who.home_floor
	else:
		_where.erase(who)
	if was < _floors.size():
		_restaff(was)
	if who.home_floor != BitizenInfo.NONE:
		_rehouse(who.home_floor)
	_dirty = true
	return true















func _dream_leave(who: BitizenInfo, was: int) -> void :
	if was == BitizenInfo.NONE or was < 0 or was >= _floors.size():
		return
	var lg = _floors[was]["logic"]
	if not who.in_dream_job(BuildRules.fid_of(str(_floors[was]["data"].get("uid", "")))):
		return
	if lg.dream_jobbers > 2:
		lg.last_evict_dream_level = Rand48.skill_for(who.seed_value, int(lg.floor_type))




func hire(row: int, who: BitizenInfo) -> bool:










	if row < 0 or row >= _floors.size():
		return false
	var lg = _floors[row]["logic"]
	if lg.is_residential() or lg.is_imperial() or lg.products.is_empty():
		return false
	var was: = who.work_floor




	var stood: = int(_where.get(who, BitizenInfo.NONE))
	_dream_leave(who, was)
	bitizens.set_work(who, row)


	_where[who] = row







	if who.home_floor != BitizenInfo.NONE and _standing_elsewhere_count(row, who) >= HIRE_STAND_MAX:
		_where[who] = who.home_floor
	var now_on: = int(_where[who])
	if was != BitizenInfo.NONE and was != row:
		_restaff(was)
	if stood != BitizenInfo.NONE and stood != row and stood != was and stood < _floors.size():
		_restaff(stood)
	_restaff(row)
	if now_on != row and now_on != stood and now_on != was:
		_restaff(now_on)



	var skill: = Rand48.skill_for(who.seed_value, int(lg.floor_type))
	holonet_post(Holonet.NEW_JOB_HIGH if skill >= Holonet.JOB_HIGH_SKILL
		else Holonet.NEW_JOB_LOW, str(lg.floor_name).to_upper(), who)





















	var here_fid: = BuildRules.fid_of(str(_floors[row]["data"].get("uid", "")))
	if not who.dreamed and who.in_dream_job(here_fid):
		lg.dream_jobbers += 1
		mission_event("dreamJob")
		who.dreamed = true
		if skill > lg.last_evict_dream_level:
			var paid: = int(_const("dreamJobTipBux", 1.0))
			bux += paid












			var key: = "kPlacedDreamJobEarnedBux" if lg.last_evict_dream_level < 0\
			else "kPlacedDreamJobUpgradeEarnedBux"






			if tutorial == null or tutorial.allows("canDisplayDreamJobDlg"):
				_notice(loc("kPlacedDreamJobEarnedBuxTitle", "Dream Job"), 
					loc(key, "You gave %1$s their dream job and earned %2$d Imperial Bux!")
						.replace("%1$s", who.full_name()).replace("%2$d", str(paid)))
	_dirty = true








	var ft: int = int(lg.floor_type)
	if ft >= 0 and ft < FOCUS_SFX.size() and str(FOCUS_SFX[ft]) != "":
		Sound.play(str(FOCUS_SFX[ft]))



	Achievements.check_dream_job(self)
	return true


























func active_event() -> String:
	if debug_event != "":
		return debug_event
	if not calendar_events:
		return ""
	return GameEvent.active_at(GameEvent.now())















var calendar_events: = true





var boot_messages: = true




















func _grant_event_reward(row: Dictionary) -> bool:
	var kind: = Reward.kind_of(row)
	if kind == Reward.Kind.COINS or kind == Reward.Kind.BUX:
		Reward.apply(self, row)
		return true
	deliver_to_cargo(row)
	return false









func _event_reward_popup(uid: String, paid_now: bool) -> void :
	var ev: = GameEvent.get_event(uid)
	var body_key: = str(ev.get("popup_cur_msg_key" if paid_now else "popup_msg_key", ""))
	if body_key == "":
		return
	var body: = loc(body_key, "")
	if body == "":
		return


	var title_key: = str(ev.get("popup_title_key", ""))
	tell(loc(title_key if title_key != "" else "kCollectReward", "Reward"), body)




func _float_medals(n: int) -> void :
	if n <= 0 or not is_inside_tree():
		return
	var vp: Vector2 = game_box()
	var u: float = SCALE / UI_ART_RATIO
	var at: = Vector2(stage_width() * 0.5, vp.y - HUD_BAR_H * u * 2.4)
	_float_text($Hud, "+%d" % n, at, Color8(255, 222, 31), UI_FONT_SIZE, 90.0 * u)
	var icon: Texture2D = load("res://assets/ui/events/colEvt_progress_bar_icon.png")
	if icon == null:
		return
	var sp: = Sprite2D.new()
	sp.texture = icon
	sp.centered = true
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.scale = Vector2(u, u) * 0.5
	sp.position = at - Vector2(_text_width("+%d" % n, UI_FONT_SIZE) * SCALE / TEXT_SCALE * 0.5
		+ icon.get_size().x * u * 0.35, 0)
	$Hud.add_child(sp)
	var tw: = sp.create_tween()
	tw.set_parallel(true)
	tw.tween_property(sp, "position:y", sp.position.y - 90.0 * u, 1.0)
	tw.tween_property(sp, "modulate:a", 0.0, 1.0)
	tw.chain().tween_callback(sp.queue_free)





func event_collected() -> Array:
	if str(GameEvent.get_event(active_event()).get("kind", "")) == "collection":
		return _save.col_collected as Array
	return _save.decor_collected as Array


func collect_event_reward() -> int:
	var uid: = active_event()
	if uid == "":
		return 0











	var need_before: int = int(GameEvent.next_tier(uid, event_collected()).get("requirement", 0))
	var rows: = GameEvent.collect(uid, event_progress(), event_collected())












	_record_event_history()
	var paid_now: = false
	for r_any in rows:
		if _grant_event_reward(r_any as Dictionary):
			paid_now = true
	if not rows.is_empty():
		_event_reward_popup(uid, paid_now)
		if str(GameEvent.get_event(uid).get("kind", "")) == "collection":
			_save.col_amount = maxi(0, _save.col_amount - need_before)
		_dirty = true
	return rows.size()




func event_progress() -> int:
	match str(GameEvent.get_event(active_event()).get("kind", "")):
		"decorator":
			return (_save.decor_floors as Array).size()
		"collection":
			return _save.col_amount
	return 0








func _earn_medals(logic, slot: int) -> void :
	var uid: = active_event()
	if str(GameEvent.get_event(uid).get("kind", "")) != "collection":
		return
	var n: = GameEvent.reward_amount(uid, logic.effective_minutes(slot))
	if n <= 0:
		return
	_save.col_amount += n
	_dirty = true






	_float_medals(n)





































func _pay_event_bonus() -> void :
	var uid: = active_event()
	if uid == "" or not GameEvent.on_bonus(uid, event_collected()):
		return
	for r_any in GameEvent.bonus_reward(uid):
		Reward.apply(self, r_any as Dictionary)
	_dirty = true












func _decorate(row: int, lg) -> String:
	if str(GameEvent.get_event(active_event()).get("kind", "")) != "decorator":
		return "NO DECORATION EVENT IS RUNNING"
	var uid: = str(_floors[row].get("uid", ""))



	if (_save.decor_floors as Array).has(uid) or _decor_pending.has(uid):
		if lg.is_imperial() and lg.is_crafting():
			lg.hurry(1.0)
			_time_off_row(_floors[row], 60.0)
			return ""
		return "THIS LEVEL IS ALREADY DECORATED"











	var ev: = active_event()
	if play_cutscene_on(row, "cs_decorateFloor_" + ev):
		var cs = _floors[row].get("scene")
		if cs != null and is_instance_valid(cs):
			_decor_pending.append(uid)
			cs.finished.connect( func() -> void : _finish_decorating(uid, ev), CONNECT_ONE_SHOT)
			return ""




	_finish_decorating(uid, ev)
















	return ""











func _finish_decorating(uid: String, ev: String) -> void :
	_decor_pending.erase(uid)
	if (_save.decor_floors as Array).has(uid):
		return
	(_save.decor_floors as Array).append(uid)
	_dirty = true



	_record_event_history()
	for i in _floors.size():
		if str((_floors[i] as Dictionary).get("uid", "")) != uid:
			continue
		var art = (_floors[i] as Dictionary).get("art")
		if art != null and is_instance_valid(art):
			art.set_decorated(true, ev)
		break


	_pay_event_bonus()






func use_vip(kind: int, row: int) -> String:
	if row < 0 or row >= _floors.size():
		return "NOT A LEVEL"
	var lg = _floors[row]["logic"]







	if kind == Vip.Kind.DECORATOR:
		return _decorate(row, lg)
	var no: = Vip.refusal(kind, lg)
	if no != "":
		return no
	match kind:
		Vip.Kind.WORKER:

			if lg.hurry(Vip.WORKER_HOURS * 60.0):
				_time_off_row(_floors[row], Vip.WORKER_HOURS * 3600.0)
		Vip.Kind.UPGRADER:
			lg.rank += 1
			mission_event("upgradeLevels")
		Vip.Kind.SPENDER:

			var best: = -1
			for i in (lg.slots as Array).size():
				if lg.slots[i]["state"] != lg.State.SELLING:
					continue
				if best < 0 or int(lg.slots[i]["units"]) > int(lg.slots[best]["units"]):
					best = i
			if best < 0:
				return "NOTHING ON THE SHELVES"
			lg.buy_out(best)
		Vip.Kind.FLOORMOVER:







			if not can_move_floor(row):
				return "THIS LEVEL CANNOT BE MOVED"
			_open_move(row, true)
		Vip.Kind.CELEBRITY:
			lg.start_celeb_rush()
		Vip.Kind.REALESTATE:
























			if bitizens.for_home_floor(row).size() >= FloorLogic.RESIDENT_SLOTS:
				return "EVERY BEDROOM IS TAKEN"
			var moved: = 0
			for _pass in FloorLogic.RESIDENT_SLOTS:
				if bitizens.for_home_floor(row).size() >= FloorLogic.RESIDENT_SLOTS:
					break
				var b: = BitizenInfo.new()
				b.seed_value = randi()



				b.race = RaceTable.spawn_atlas(level_count())
				b.female = randf() < 0.5
				b.home_floor = row
				bitizens.add(b)
				_where[b] = row
				moved += 1
			_rehouse(row)




			if moved > 0:
				tell(loc("kBitizensHaveMovedIntoFloorTitle", "Moving In"), 
					loc("kBitizensHaveMovedIntoFloor", 
						"New bitizens have moved into level %d!") % level_of_floor(row))
		Vip.Kind.SUPPLY:

			for i in (lg.slots as Array).size():
				if lg.slots[i]["state"] == lg.State.DELIVERING:
					lg.finish_now(i)
					break
		_:
			return "%s IS NOT BUILT YET" % Vip.name_of(kind)


	mission_event("vips")
	_dirty = true
	return ""





















func staff_change_refusal(row: int, who: = "", reassigning: = false) -> String:
	if row < 0 or row >= _floors.size():
		return ""
	if not _floors[row]["logic"].is_ordering():
		return ""
	var where: String = str(_floors[row]["logic"].floor_name)
	var key: String = "kScannotBeReassigned" if reassigning\
	else "kCannotBeEvictedWhileRestocking"
	var fb: String = "%1$s cannot be reassigned while the %2$s is ordering products."\
	if reassigning else "%1$s cannot be evicted while ordering at the %2$s."
	return loc(key, fb).replace("%1$s", who if who != "" else "That bitizen")\
	.replace("%2$s", where)



func staff_busy_title() -> String:
	return loc("kCannotBeEvictedWhileRestockingTitle", "Bitizen Busy")


func evict(who: BitizenInfo) -> bool:
	var no: = staff_change_refusal(who.work_floor)
	if no != "":
		return false
	mission_event("evict")
	var was_home: = who.home_floor
	var was_work: = who.work_floor



	if who.costume != "":
		Costumes.add(_save.costumes, who.costume, 1)
	_dream_leave(who, was_work)
	bitizens.remove(who)
	_where.erase(who)
	_rehouse(was_home)
	if was_work != BitizenInfo.NONE:
		_restaff(was_work)
	_dirty = true
	Sound.play("evictBitizen")
	return true


func fire(who: BitizenInfo) -> bool:
	var was: = who.work_floor
	if was == BitizenInfo.NONE:
		return false
	if staff_change_refusal(was) != "":
		return false

	return unassign(who)


func _restaff(row: int) -> void :
	if row < 0 or row >= _floors.size() or not _floor_holders.has(row):
		return
	_populate(_floors[row]["logic"], _floor_holders[row], row)




func make_worker(worker: Dictionary) -> Node2D:
	return _make_worker(worker)






func floor_name_of(uid: String) -> String:
	if uid == "" or not _by_uid.has(uid):
		return ""
	return str((_by_uid[uid] as Dictionary).get("name", ""))
















func item_name(fid: int, slot: int) -> String:
	var key: = "kFloor%d_Prod%d" % [fid, slot + 1]
	var got: = loc(key, "")
	return got if got != "" and got != key else "FLOOR %d ITEM %d" % [fid, slot + 1]





func item_icon(fid: int, slot: int) -> AtlasTexture:
	var uid: = BuildRules.uid_of(fid)
	var art: Node = make_floor_art(uid, true)
	if art == null:
		return null
	var icon: AtlasTexture = null
	if art.has_method("stock_icon"):
		icon = art.stock_icon(slot)
	art.free()
	return icon


func make_floor_art(uid: String, static_only: = false) -> Node2D:
	var art: Node2D = preload("res://floor_art.gd").new()
	if art.load_floor("floor%d" % BuildRules.fid_of(uid), static_only):
		return art
	art.queue_free()
	return null









func make_unique(seed_u: int) -> Node2D:
	if seed_u <= 0:
		return null
	return make_collectable(Uniques.by_seed(seed_u), seed_u)








func make_collectable(row: Dictionary, seed_u: int) -> Node2D:
	if row.is_empty():
		return null
	if seed_u <= 0:
		seed_u = abs(int(str(row.get("key", "")).hash())) % 100000 + 1
	var path: = Uniques.scene_path(row)
	if path != "" and ResourceLoader.exists(path):
		return load(path).instantiate()


	var g: Node2D = preload("res://generic_bitizen.gd").new()
	var race_u: String = str(row.get("art", "")) if str(row.get("art_kind", "")) == "race"\
	else Costumes.WEARABLE_BY[0]
	if g.generate(race_u, seed_u, false, str(row.get("costume", ""))):
		return g
	return null
















func make_rider_figure(rider: Dictionary) -> Node2D:
	var named: Node2D = make_unique(int(rider.get("unique", 0)))
	if named != null:
		return named
	var g: Node2D = preload("res://generic_bitizen.gd").new()



	if g.generate(str(rider.get("race", RaceTable.FALLBACK)), 
			int(rider.get("vseed", rider.get("seed", 0))), 
			bool(rider.get("female", false)), str(rider.get("costume", "")), 
			int(rider.get("seed", 0))):
		return g
	return null


func _make_worker(worker: Dictionary) -> Node2D:


	var named: Node2D = make_unique(int(worker.get("seed", 0)))
	if named != null:
		return named
	var g: Node2D = preload("res://generic_bitizen.gd").new()




	if g.generate(str(worker.get("race", "human")), 
			int(worker.get("vseed", worker.get("seed", 0))), 
			bool(worker.get("female", false)), str(worker.get("costume", "")), 
			int(worker.get("seed", 0))):
		return g

	var path: = "res://assets/bitizens/%s.tscn" % str(worker.get("name", ""))
	if ResourceLoader.exists(path):
		return load(path).instantiate()
	return null















var _holo_t: = 0.0

var _album: Node = null
var _holonet_view: Node = null
var _store: Node = null
var _find: Dictionary = {}







var finder_enabled: = true
var _find_t: = 0.0
var _find_layer: CanvasLayer

var _hunt_layer: CanvasLayer
enum FindPhase{NOTE, HUNT}





























const NOTE_SCROLL_BOTTOM_UI: = 6.0 * 2.0 + 46.0
const NOTE_SCROLL_ROWS: = 1.2

const TAP_DEDUP_MS: = 60

const FIND_TOUCH_PAD: = 6.0

const NOTE_ART: = Vector2(100, 104)
const NOTE_SCALE: = 0.62


const FIND_BAR: = Rect2(150, 100, 440, 48)
















var debug_hunts: = false
var _debug_hunt_i: = 0





const DATE_TRAVEL_SAVE: = "user://date_travel_save.json"

var debug_test_save: = false
























var debug_album_all: = false





var debug_getbux: = false

















var debug_test_cargo: = false

var debug_hunt_pin: = -1

var _debug_pin_warned: = false

var _debug_hero_i: = 0





















var debug_event: = ""












static func _query_param(query: String, name: String) -> String:
	for part in query.trim_prefix("?").split("&", false):
		var kv: PackedStringArray = str(part).split("=", true, 1)
		if kv.size() > 0 and str(kv[0]) == name:
			return str(kv[1]) if kv.size() > 1 else "1"
	return ""







const HUNT_SHAPES: = ["find-ordinary", "find-imp", "find-rebel", "spy-ordinary", "spy-hero"]











func _seed_getbux_mission() -> void :
	var rows: Array = MissionTable.all()
	var want: = -1
	for i in rows.size():
		if MissionTable.type_of(rows[i]) == "openBank":
			want = i
			break
	if want < 0:
		push_warning("getbux: no `openBank` row in the mission table — nothing to seed")
		return
	var uid: = MissionTable.uid_of(rows[want])
	(_save.missions_done as Array).erase(uid)
	_save.mission = want
	_save.mission_progress = 0
	_save.tutorial_step = 1000
	_dirty = true
	print("getbux: mission %s is now active — \"%s\". Open MENU and press Get Bux; "
		%[uid, MissionTable.describe(rows[want])]
		+ "the coin Exchange must NOT satisfy it.")


func _read_debug_flags() -> void :
	var q: = ""
	if OS.has_feature("web"):
		if Engine.has_singleton("JavaScriptBridge") or ClassDB.class_exists("JavaScriptBridge"):
			q = str(JavaScriptBridge.eval("window.location.search || ''", true))
	else:


		for a in OS.get_cmdline_user_args() + OS.get_cmdline_args():
			if str(a).begins_with("--"):
				q += "&" + str(a).substr(2)


	q += _debug_flags_file()
	var hunts: = _query_param(q, "hunts")
	if hunts != "":
		debug_hunts = true





		debug_hunt_pin = HUNT_SHAPES.find(hunts)
		if debug_hunt_pin < 0 and hunts != "1":
			push_warning("hunts: no such shape '%s' — cycling instead. One of: %s"
				%[hunts, ", ".join(PackedStringArray(HUNT_SHAPES))])
	if _query_param(q, "test") != "":
		debug_test_save = true
	if _query_param(q, "cargo") != "":
		debug_test_cargo = true
		debug_test_save = true























	var bad: = _query_param(q, "badsave")
	if bad != "":
		if not OS.is_debug_build():


			push_warning("badsave: debug builds only, and this is a release export. Ignored.")
		elif bad == "restore":
			if SaveGame.restore_pretest():
				print("badsave: restored the document stashed at %s" % SaveGame.pretest_path())
			else:
				print("badsave: nothing stashed at %s to restore" % SaveGame.pretest_path())
		else:
			var what: = SaveGame.plant_bad_save(bad if bad != "1" else "truncated")
			if what == "":
				push_warning("badsave: could not write a bad save at %s" % SaveGame.path)
			else:
				print("badsave: the live save is now %s. The backup is untouched; "
					%what + "the original is at %s — reload with ?badsave=restore to undo."
					%SaveGame.pretest_path())
	if _query_param(q, "getbux") != "":
		if OS.is_debug_build():
			debug_getbux = true
			print("getbux: the Get Bux mission will be made the active one.")
		else:
			push_warning("getbux: debug builds only, and this is a release export. "
				+ "Deploy with ./deploy_web.sh --debug, or use ./dev_web.sh.")
	if _query_param(q, "album") == "all":
		if OS.is_debug_build():
			debug_album_all = true
			debug_test_save = true
			print("album: REVIEW MODE — every collectable owned and every figure walking.")
			print("album: ⚠️ the finder has nobody to hide, so `find-imp` and `find-rebel` "
				+ "cannot deal. Drop `?album=all` to test the hunts.")
		else:


			push_warning("album=all: debug builds only, and this is a release export. "
				+ "Use ./dev_web.sh, which exports with --export-debug.")











	var sp: = _query_param(q, "split")
	if sp != "":
		if not OS.is_debug_build():


			push_warning("split: debug builds only, and this is a release export. "
				+ "Use ./dev_web.sh, which exports with --export-debug.")
		elif sp == "0" or sp == "off":
			split_enabled = false
		else:
			split_enabled = true
			var vp: Vector2 = get_viewport_rect().size
			var ar: float = vp.x / vp.y if vp.y > 0.0 else 0.0
			print("split: EXPERIMENTAL side-by-side layout is ON. Threshold is %.3f; "
				%SPLIT_MIN_ASPECT + "this viewport is %.0fx%.0f = %.3f, so it is %s."
				%[vp.x, vp.y, ar, "ACTIVE" if ar >= SPLIT_MIN_ASPECT else "inactive — widen the window"])
	var ev: = _query_param(q, "event")
	if ev != "":


		debug_event = "de001" if ev == "1" else ev
		if GameEvent.get_event(debug_event).is_empty():
			push_warning("event: no such event '%s' — one of: %s"
				%[debug_event, ", ".join(PackedStringArray(GameEvent.all().keys()))])
			debug_event = ""
		else:
			print("event: TEST MODE — %s is running. Dating is deferred; see `active_event`."
				%debug_event)
	if debug_hunts:
		if debug_hunt_pin >= 0:
			print("hunts: TEST MODE — pinned to shape %d, %s. Others: %s"
				%[debug_hunt_pin, HUNT_SHAPES[debug_hunt_pin], 
					", ".join(PackedStringArray(HUNT_SHAPES))])
		else:
			print("hunts: TEST MODE — dealing every shape in turn (%s). Pin one with ?hunts=<name>."
				%", ".join(PackedStringArray(HUNT_SHAPES)))



































	var when : = _query_param(q, "date")
	if when != "":
		var dt: = GameEvent.parse_date( when )
		if dt.is_empty():



			push_warning(("date: '%s' is not a date I will act on — one of " % when )
				+ "YYYY-MM-DD, YYYY-MM-DD HH:MM, YYYY-MM-DDTHH:MM or YYYY-MM-DDTHH:MM:SS. "
				+ "Running on the real clock.")
		else:
			GameEvent.set_now(dt)
			print("date: TIME TRAVEL — the event calendar reads %s. "
				%GameEvent.stamp(dt)
				+ "Elapsed time (deliveries, droids, away) still uses the real clock.")
			var running: = GameEvent.active_at(dt)
			print("date: %s" % ("no event is running on that date"
				if running == "" else "event %s is running on that date" % running))
			if debug_test_save:
				print("date: ?test is also set, so this runs on the fresh fixture save.")
			else:
				var real: = SaveGame.path
				if not FileAccess.file_exists(DATE_TRAVEL_SAVE):
					var src: = PackedByteArray()
					if FileAccess.file_exists(real):
						src = FileAccess.get_file_as_bytes(real)
					var out: = FileAccess.open(DATE_TRAVEL_SAVE, FileAccess.WRITE)
					if out == null:
						push_warning("date: could not open %s — refusing to travel on the "
							%DATE_TRAVEL_SAVE + "real document. Running on the real clock.")
						GameEvent.clear_now()
					else:
						out.store_buffer(src)
						out.close()
						print("date: copied the live document to %s (%d bytes)."
							%[DATE_TRAVEL_SAVE, src.size()])
				if GameEvent.travelling():
					SaveGame.path = DATE_TRAVEL_SAVE
					print("date: running on %s — the real save at %s is neither read nor "
						%[DATE_TRAVEL_SAVE, real]
						+ "written this session. Reload without ?date to go back to it.")
	if debug_test_save:




		SaveGame.path = "user://test_save.json"
		if FileAccess.file_exists(SaveGame.path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveGame.path))
		print("test: TEST SAVE — a fresh fixture at %s; the real save is untouched."
			%SaveGame.path)




































func _debug_flags_file() -> String:
	var path: = "user://debug_flags.txt"
	if not FileAccess.file_exists(path):
		return ""
	var f: = FileAccess.open(path, FileAccess.READ)
	if f == null:



		push_warning("debug_flags: %s exists but will not open (error %d)"
			%[path, FileAccess.get_open_error()])
		return ""
	var line: = f.get_line().strip_edges()
	f.close()
	if line.begins_with("?"):
		line = line.substr(1)
	if line == "":
		return ""

	print("debug_flags: read '%s' from %s" % [line, path])
	return "&" + line






























func _seed_test_save(sv) -> void :
	var rows: Variant = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/Floors.json"))
	var built: Array = sv.built as Array
	if rows is Array:
		for f_any in (rows as Array):
			var f: Dictionary = f_any
			if not bool(f.get("active", true)):
				continue
			var t: = int(f.get("type", -1))


			if t < 0 or t > 5:
				continue










			if bool(f.get("limitedEdition", false)):
				continue
			var uid: = str(f.get("uid", ""))
			if uid != "" and not built.has(uid):
				built.append(uid)
	sv.coins = 500000
	sv.bux = 500
	sv.tutorial_step = 1000
	sv.elevator_tier = 4
	_seed_test_event(sv, built)
















	var granted: = 0
	for r_any in Uniques.all():
		var r: Dictionary = r_any
		var kind: = int(r.get("kind", Uniques.Kind.UNIQUE))




		if not debug_album_all\
		and (kind == Uniques.Kind.UNIQUE or kind == Uniques.Kind.LE):
			continue
		if bool(r.get("active", true))\
		and Uniques.grant(r, sv.unlocked, sv.costumes, sv.races):
			granted += 1















	var spawnable: = 0
	for r_any in RaceTable.all():
		var atlas: = str((r_any as Dictionary).get("atlas", ""))
		if atlas != "" and not (sv.races as Array).has(atlas):
			(sv.races as Array).append(atlas)
			spawnable += 1
	print("test: %d species and costumes granted (%d species, %d costume kinds); "
		%[granted, (sv.races as Array).size(), (sv.costumes as Dictionary).size()]
		+ "%d more off the spawn table; characters left locked for the finder" % spawnable)
















	if debug_album_all:
		var scenes: = 0
		for r_any in Cutscenes.album_order():
			var nm: = str((r_any as Dictionary).get("name", ""))
			if nm != "" and not (sv.cutscenes as Array).has(nm):
				(sv.cutscenes as Array).append(nm)
				scenes += 1
		print("album: %d scenes marked watched (%d in the Album's own list)"
			%[scenes, Cutscenes.album_order().size()])

	if debug_test_cargo:
		_seed_test_cargo(sv)


























func _first_costume_key() -> String:
	for c_any in Costumes.all():
		var c: Dictionary = c_any
		if bool(c.get("active", true)) and str(c.get("key", "")) != "":
			return str(c["key"])
	return ""


func _seed_test_cargo(sv) -> void :
	var dup_fid: = -1
	if not (sv.built as Array).is_empty():
		dup_fid = int(BuildRules.fid_of(str((sv.built as Array)[0])))
	var new_fid: = -1
	for f_any in BuildRules._all():
		var f: Dictionary = f_any
		if BuildRules.is_limited(f)\
		and not (sv.built as Array).has(str(f.get("uid", ""))):
			new_fid = int(BuildRules.fid_of(str(f.get("uid", ""))))
			break
	var dup_seed: = -1
	var new_seed: = -1
	for r_any in Uniques.all():
		var r: Dictionary = r_any
		if not bool(r.get("active", true)):
			continue




		var sd: = int(r.get("seed", 0))
		if sd <= 0:
			continue






		if not (int(r.get("kind", -1)) in [0, 3]):
			continue
		var nk: = "special_bit_name_%d" % sd
		if loc(nk, "") in ["", nk]:
			continue
		if Uniques.is_owned(r, sv.unlocked, sv.costumes, sv.races):
			if dup_seed < 0:
				dup_seed = sd
		elif new_seed < 0:
			new_seed = sd
		if dup_seed >= 0 and new_seed >= 0:
			break





	var want: Array = [
		["credits", {"type": Reward.Kind.COINS, "data": {"qty": 2500}}], 
		["bux", {"type": Reward.Kind.BUX, "data": {"qty": 7}}], 
		["crafting", {"type": Reward.Kind.CRAFTING, "data": {"prod": 1, "qty": 4}}], 
		["crafting", {"type": Reward.Kind.CRAFTING_ALT, 
			"data": {"floorId": 164, "prod": 1, "qty": 4}}], 
		["vip", {"type": Reward.Kind.VIP, "data": {"id": Vip.Kind.SPENDER}}], 
		["costume", {"type": Reward.Kind.COSTUME_RANDOM, "data": {"qty": 1}}], 
		["costume", {"type": Reward.Kind.COSTUME_NAMED, 
			"data": {"name": _first_costume_key(), "qty": 2}}], 
	]






	if dup_seed < 0 and new_seed >= 0:
		var pick: = Uniques.by_seed(new_seed)
		if not pick.is_empty()\
		and Uniques.grant(pick, sv.unlocked, sv.costumes, sv.races):
			dup_seed = new_seed
			new_seed = -1

			for r2_any in Uniques.all():
				var r2: Dictionary = r2_any
				var s2: = int(r2.get("seed", 0))
				if s2 <= 0 or not bool(r2.get("active", true))\
				or not (int(r2.get("kind", -1)) in [0, 3]):
					continue
				if loc("special_bit_name_%d" % s2, "") in ["", "special_bit_name_%d" % s2]:
					continue
				if not Uniques.is_owned(r2, sv.unlocked, sv.costumes, sv.races):
					new_seed = s2
					break
			print("cargo: granted seed %d so a DUPLICATE crate exists — the fixture otherwise "
				%dup_seed + "owns no displayable collectable; seed %d is the new one. "
				%new_seed + "The finder still has the rest.")
	if new_seed >= 0:
		want.append(["bitizen", {"type": Reward.Kind.BITIZEN, "data": {"id": new_seed}}])
	if dup_seed >= 0:
		want.append(["bitizen", {"type": Reward.Kind.BITIZEN, "data": {"id": dup_seed}}])
	if new_fid >= 0:
		want.append(["floor", {"type": Reward.Kind.FLOOR, "data": {"id": new_fid}}])
	if dup_fid >= 0:
		want.append(["floor", {"type": Reward.Kind.FLOOR, "data": {"id": dup_fid}}])
		want.append(["floor", {"type": Reward.Kind.FLOOR_ALT, "data": {"id": dup_fid}}])
	if dup_seed >= 0:
		want.append(["bitizen", {"type": Reward.Kind.BITIZEN_LIST, "data": {"id": dup_seed}}])















	for w_any in want:
		deliver_to_cargo((w_any as Array)[1] as Dictionary)


	deliver_to_cargo({"type": Reward.Kind.CRAFTING_ALT, 
		"data": {"floorId": 164, "prod": 0, "qty": 2}}, "salvage03")
	print("cargo: %d crates queued (the last is `salvage03`, for the salvage opening) — "
		%(sv.cargo as Array).size()
		+ "dup level fid %d, new level fid %d, "
		%[dup_fid, new_fid]
		+ "dup character seed %d, new character seed %d. " % [dup_seed, new_seed]
		+ "Types 8 and 9 open to a bare name line on purpose.")




























func _seed_test_event(sv, built: Array) -> void :
	var uid: = active_event()
	if uid == "":
		return
	var tiers: Array = GameEvent.tiers(uid)
	if tiers.is_empty():
		print("event: %s has no tiers — nothing to ready." % uid)
		return
	var kind: = str(GameEvent.get_event(uid).get("kind", ""))
	if kind == "collection":
		_seed_test_medals(sv, uid, tiers)
		return
	if kind != "decorator":
		print("event: %s is neither kind this fixture knows — nothing seeded." % uid)
		return
	var need: = int((tiers.back() as Dictionary).get("requirement", 0))
	var take: int = mini(need, maxi(0, built.size() - SPARE_UNDECORATED))
	for i in take:
		(sv.decor_floors as Array).append(str(built[i]))



	if take < need:
		push_warning(("event: the fixture has %d floors, so only %d of the %d the last tier of "
			+ "%s needs are decorated — not every tier is ready") % [built.size(), take, need, uid])
	print(("event: %d of %d floors pre-decorated and 0 tiers collected — every tier of %s is "
		+ "ready to claim in turn, with %d left plain so the bonus row can be reached too.")
		%[take, built.size(), uid, built.size() - take])












func _seed_test_medals(sv, uid: String, tiers: Array) -> void :
	var total: = 0
	for t_any in tiers:
		total += int((t_any as Dictionary).get("requirement", 0))
	sv.col_amount = total
	sv.col_collected = []
	print(("event: %d Service Medals banked and 0 tiers claimed — every tier of %s is ready, and "
		+ "the SUM is the number because claiming spends it. Press COLLECT on the "
		+ "event screen to claim the next one.") % [total, uid])




const SPARE_UNDECORATED: = 2



func _populate_test_save() -> void :
	var homes: Array = []
	var jobs: Array = []
	for row in _floors.size():
		var lg = _floors[row]["logic"]
		if lg.is_residential():
			homes.append(row)
		elif not lg.is_imperial() and not (lg.products as Array).is_empty():
			jobs.append(row)



	if homes.is_empty() or jobs.is_empty():
		push_warning("test save: %d homes and %d job floors — the finder's ordinary pool needs "
			%[homes.size(), jobs.size()] + "at least one of each")
	var made: = 0
	for i in 24:
		var b: = BitizenInfo.new()
		b.seed_value = 71000 + i * 137
		b.female = i % 2 == 1
		bitizens.add(b)


		if not homes.is_empty():
			b.home_floor = int(homes[i % homes.size()])
		if i % 2 == 0 and not jobs.is_empty():
			hire(int(jobs[i % jobs.size()]), b)
		made += 1














	_roll_placements()

	_figures_instant = true
	for row in _floors.size():
		_restaff(row)
	_figures_instant = false



	if str(GameEvent.get_event(active_event()).get("kind", "")) == "collection":
		for row in _floors.size():
			var lg = _floors[row]["logic"]
			if lg.is_imperial() and not (lg.slots as Array).is_empty():
				lg.slots[0]["state"] = lg.State.READY
				print("event: a craft is ready on %s — collect it to claim the first tier."
					%str(lg.floor_name))
				break
	_dirty = true
	var placed: = 0
	for b_any in bitizens.all:
		if int(_where.get(b_any, BitizenInfo.NONE)) != BitizenInfo.NONE:
			placed += 1
	print("test: %d bitizens (%d standing on a floor), %d homes, %d job floors, %d levels"
		%[made, placed, homes.size(), jobs.size(), _floors.size()])
	if placed < made:
		push_warning("test save: %d of %d bitizens are standing nowhere — a find-ordinary hunt "
			%[made - placed, made] + "can target one of them and never be winnable")



func _debug_hunt_offer() -> bool:
	var want_spy: bool = _debug_hunt_i >= 3
	var offer: Dictionary = {}
	if _debug_hunt_i == 0 or _debug_hunt_i == 3:
		offer = Finder.pick_ordinary(self)
	elif want_spy:












		var heroes: Array = Uniques.spy_heroes()
		for k in heroes.size():
			var r: Dictionary = heroes[(_debug_hero_i + k) % heroes.size()]
			if unique_in_use(int(r["seed"])):
				continue
			if not Uniques.is_owned(r, _save.unlocked, _save.costumes, _save.races):
				Uniques.grant(r, _save.unlocked, _save.costumes, _save.races)
				print("hunts: granted %s so a spy hunt has a hero to hide" % str(r["name"]))
			offer = {"kind": Finder.Kind.UNIQUE, "seed": int(r["seed"]), 
				"name": str(r["name"]), "rebel": true}
			_debug_hero_i = (_debug_hero_i + k + 1) % heroes.size()
			break
	else:

		var want_rebel: bool = _debug_hunt_i == 2
		for r_any in Uniques.unlockable_rows(_save.unlocked, _save.costumes, _save.races, 
				_floors.size()):
			if bool((r_any as Dictionary).get("rebel", false)) == want_rebel:
				var r: Dictionary = r_any
				offer = {"kind": Finder.Kind.UNIQUE, "seed": int(r["seed"]), 
					"name": str(r["name"]), "rebel": want_rebel}
				break






		if offer.is_empty():
			for r_any in Uniques.all():
				var r2: Dictionary = r_any
				if not bool(r2.get("active", true)) or int(r2.get("kind", 0)) != 0:
					continue
				if bool(r2.get("rebel", false)) != want_rebel:
					continue
				if not (_save.unlocked as Array).has(int(r2["seed"])):
					continue
				(_save.unlocked as Array).erase(int(r2["seed"]))
				print("hunts: lent %s back so '%s' has somebody to hide"
					%[str(r2["name"]), HUNT_SHAPES[_debug_hunt_i]])
				offer = {"kind": Finder.Kind.UNIQUE, "seed": int(r2["seed"]), 
					"name": str(r2["name"]), "rebel": want_rebel}
				break
	if offer.is_empty():
		return false
	offer["prompt"] = randi() % 44
	if want_spy:
		offer["hunt"] = Finder.Hunt.SPY
	_find = {"offer": offer, "phase": FindPhase.NOTE}
	_refresh_notes()
	print("hunts: dealt shape %d (%s)%s" % [_debug_hunt_i, HUNT_SHAPES[_debug_hunt_i], 
		"" if int(offer["kind"]) != Finder.Kind.UNIQUE else " — %s" % str(offer["name"])])
	return true


func _tick_finder(dt: float) -> void :
	if not finder_enabled or not _find.is_empty() or _floors.is_empty():
		return


	if debug_hunts:



		if debug_hunt_pin >= 0:
			_debug_hunt_i = debug_hunt_pin
			if not _debug_hunt_offer() and not _debug_pin_warned:
				_debug_pin_warned = true
				push_warning("hunts: the tower cannot offer '%s' — nothing to hide. "
					%HUNT_SHAPES[debug_hunt_pin]
					+ "Every collectable of that alignment may already be owned.")
			return
		for _try in HUNT_SHAPES.size():
			var dealt: bool = _debug_hunt_offer()
			_debug_hunt_i = (_debug_hunt_i + 1) % HUNT_SHAPES.size()
			if dealt:
				return
		return








	if tutorial != null and tutorial.active() and tutorial.flag("allowMissions", 0) == 0:
		return
	_find_t += dt
	if _find_t < Finder.TICK:
		return
	_find_t = 0.0



	if randf() * 100.0 < Finder.spy_chance_pct(self):
		var spy: = Finder.pick_spy(self)
		if not spy.is_empty():
			_find = {"offer": spy, "phase": FindPhase.NOTE}
			_refresh_notes()
			return
	if randf() * 100.0 >= Finder.chance_pct(self, elevator_tier):
		return
	var offer: = Finder.pick(self)
	if offer.is_empty():
		return
	offer["prompt"] = randi() % 44
	_find = {"offer": offer, "phase": FindPhase.NOTE}
	_refresh_notes()




















var _note_keys: = ""
var _note_order: Array = []

var _note_born: Dictionary = {}


func _refresh_notes() -> void :




	var rows: Array = NoteStrip.in_arrival_order(NoteStrip.rows_for(self), _note_order)




























	var vp_now: Vector2 = game_box()
	var keys: String = "%.4f|%.0f|%.0f|%.1f|" % [SCALE, vp_now.x, vp_now.y, world_x]\
	+ NoteStrip.keys_of(rows)
	if keys == _note_keys and _find_layer != null and is_instance_valid(_find_layer):
		return
	_note_keys = keys



	var now_ms: float = float(Time.get_ticks_msec())
	var live_keys: = {}
	for r in rows:
		var k: = str((r as Dictionary)["key"])
		live_keys[k] = true
		if not _note_born.has(k):
			_note_born[k] = now_ms
	for k_old in _note_born.keys():
		if not live_keys.has(k_old):
			_note_born.erase(k_old)
	_clear_find_layer()
	if rows.is_empty():
		return
	_find_layer = CanvasLayer.new()
	_find_layer.layer = 12

	_find_layer.offset.x = world_x
	add_child(_find_layer)





	var u: float = SCALE / UI_ART_RATIO
	var vp: Vector2 = game_box()
	var size: Vector2 = NoteStrip.ICON * u * NoteStrip.SCALE
	var pitch: float = size.x + NoteStrip.GAP * u



	var x0: float = NoteStrip.LEFT_INSET * u
	var y: float = vp.y - HUD_BAR_H * u - NoteStrip.ABOVE_BAR * u - size.y
	for i in rows.size():
		var row: Dictionary = rows[i]
		var btn: = Button.new()
		btn.flat = true
		btn.focus_mode = Control.FOCUS_NONE
		btn.size = size
		btn.position = Vector2(x0 + pitch * i, y)
		btn.set_meta("note", str(row["key"]))
		var action: = str(row["action"])
		var arg: Variant = row.get("arg")
		btn.pressed.connect( func() -> void :
			if arg == null:
				call(action)
			else:
				call(action, arg))
		_find_layer.add_child(btn)
		var tex: Texture2D = load("res://assets/ui/notes/%s.png" % str(row["icon"]))
		if tex != null:
			var sp: = Sprite2D.new()
			sp.texture = tex
			sp.centered = false
			sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			sp.scale = Vector2(size.x / tex.get_size().x, size.y / tex.get_size().y)
			btn.add_child(sp)
			_pulse_note(sp, str(row["key"]))

































func _pulse_note(sp: Sprite2D, key: String) -> void :
	var age: float = (float(Time.get_ticks_msec()) - float(_note_born.get(key, 0.0))) / 1000.0
	var wait: float = maxf(0.0, NoteStrip.PULSE_AFTER - age)
	var start: = func() -> void :
		var t: Tween = sp.create_tween().set_loops()
		t.tween_property(sp, "modulate:a", NoteStrip.PULSE_LOW, NoteStrip.PULSE_DOWN)
		t.tween_property(sp, "modulate:a", 1.0, NoteStrip.PULSE_UP)
		t.tween_interval(NoteStrip.PULSE_HOLD)
	if wait <= 0.0:
		start.call()
		return
	var d: Tween = sp.create_tween()
	d.tween_interval(wait)
	d.tween_callback(start)





func _note_goto_lift() -> void :
	if _lift == null or not is_instance_valid(_lift):
		return






	_lift.stop_auto_home()








	_ask_vip_choice()



	_fling = 0.0


	_lift.open_controls(true)
	_first_special_rider()



















func _first_special_rider() -> void :
	if _save.seen_special_rider or _lift == null:
		return



	if not _lift.rider_is_unique():
		return
	_save.seen_special_rider = true
	_dirty = true
	_notice(loc("kSpecialRiderFirstTimeTitle", "Special Character"), 
		loc("kSpecialRiderFirstTimeBody", 
			"Unlock and watch Scenes by delivering these special characters to the right level!"))



























const NOTE_SCROLL_FLOORS_PER_SEC: = 30.0

const NOTE_SCROLL_SNAP: = 2.0




var _note_scroll_to: = INF




var _note_scroll_past: = false


func _run_note_scroll(dt: float) -> void :
	if _dragging:
		_note_scroll_to = INF
		_note_scroll_past = false
		return









	var k: float = 1.0 - pow(1.0 - FOLLOW_EASE_PER_FRAME, ELEVATOR_SCRIPT.ORIGINAL_FPS * dt)
	_scroll = lerpf(_scroll, _note_scroll_to, k)
	_place_world()











































	if _note_scroll_past and (_scroll < _scroll_min() or _scroll > _scroll_max()):
		var lim: float = _scroll_max() if _scroll > _scroll_max() else _scroll_min()
		_scroll = lim + FOLLOW_EASE_PER_FRAME * (_note_scroll_to - lim)
		_place_world()
		_note_scroll_to = INF
		_note_scroll_past = false
		return
	if absf(_scroll - _note_scroll_to) < NOTE_SCROLL_SNAP:
		_scroll = _note_scroll_to
		_place_world()
		_note_scroll_to = INF
		_note_scroll_past = false


















const MOVE_AIM_CLEARANCE_ROWS: = 1.0


func _move_camera_aim(world_top: float) -> float:
	var u: float = SCALE / UI_ART_RATIO
	var ctl_h: float = MOVE_ARROW_SCALE * 112.0 * u
	var from_bottom: float = MOVE_ARROW_FOOT * u + ctl_h * 0.5\
	+ MOVE_AIM_CLEARANCE_ROWS * (FLOOR_H + GAP) * SCALE
	return game_h() - from_bottom - world_top




func _camera_aim_for(world_top: float) -> float:
	var u: float = SCALE / UI_ART_RATIO
	var from_bottom: float = (HUD_BAR_H + NOTE_SCROLL_BOTTOM_UI) * u\
	+ NOTE_SCROLL_ROWS * (FLOOR_H + GAP) * SCALE
	return game_h() - from_bottom - world_top



func _scroll_toward(target: float) -> void :
	_fling = 0.0
	_note_scroll_past = false
	_note_scroll_to = clampf(target, _scroll_min(), _scroll_max())















func _scroll_past(target: float) -> void :
	_fling = 0.0
	_note_scroll_past = true
	_note_scroll_to = target


func _note_goto_stock(row: int) -> void :
	if row < 0 or row >= _floors.size():
		return











	_scroll_toward(_camera_aim_for(float(_floors[row]["top"])))










func _note_goto_special(name: String) -> void :
	for si in _specials.size():
		if str(SPECIAL_FLOORS[si]["name"]) != name:
			continue
		var holder: Node2D = _specials[si]["holder"]
		if holder == null or not is_instance_valid(holder):
			return
		_scroll_toward(_camera_aim_for(holder.position.y))
		return


func _note_show_hunt() -> void :
	_show_find_offer()


func _is_spy() -> bool:
	return int((_find.get("offer", {}) as Dictionary).get("hunt", Finder.Hunt.FIND))\
	== Finder.Hunt.SPY


func _clear_find_layer() -> void :
	if _find_layer != null and is_instance_valid(_find_layer):
		_find_layer.queue_free()
	_find_layer = null


func _clear_hunt_layer() -> void :
	if _hunt_layer != null and is_instance_valid(_hunt_layer):
		_hunt_layer.queue_free()
	_hunt_layer = null





func _find_portrait() -> Node2D:
	var offer: Dictionary = _find.get("offer", {})
	if offer.is_empty():
		return null
	var seed_u: = int(offer.get("seed", 0))
	if int(offer.get("kind", Finder.Kind.ORDINARY)) == Finder.Kind.UNIQUE:
		return make_unique(seed_u)
	for b in bitizens.all:
		if b.seed_value == seed_u:






			return _make_worker(b.to_worker())
	return null



func _show_find_offer() -> void :
	if _find.is_empty() or (_confirm != null and is_instance_valid(_confirm)):
		return
	var text: Array = [loc("kSpyDlgTitle", "Catch the Spy"), 
		loc("kSpyMisFind", "A rebel spy has infiltrated the Death Star.\n\nRequirements:\nLocate the rebel spy.")] if _is_spy()\
		else Finder.offer_text(self, _find["offer"])


	var body: Array = ConfirmDialog.paragraphs(str(text[1]))
	_confirm = preload("res://confirm_dialog.gd").new()
	_confirm.confirmed.connect( func() -> void :
		_confirm = null
		_begin_hunt())
	_confirm.declined.connect( func() -> void :
		_confirm = null
		_give_up_find())
	_confirm.open(self, str(text[0]), body)



































func hunt_can_target(row: int) -> bool:
	if row < 0 or row >= _floors.size():
		return false
	var lg = _floors[row]["logic"]

	if lg.is_imperial() or str(_floors[row]["uid"]) == str(LOBBY.get("uid", "floor65535")):
		return false

	return true


func _begin_hunt() -> void :
	if _find.is_empty():
		return
	_find["phase"] = FindPhase.HUNT
	var offer: Dictionary = _find["offer"]
	if int(offer["kind"]) == Finder.Kind.UNIQUE:
		var rows: Array = []
		for row in _floors.size():
			if hunt_can_target(row):
				rows.append(row)
		if rows.is_empty():
			_give_up_find()
			return
		var row: int = rows[randi() % rows.size()]
		_find["row"] = row





		_find["uid"] = str(_floors[row]["uid"])
		_place_hidden(row, int(offer["seed"]))
	_draw_find_banner()
	_lot_visible(false)
	if debug_hunts:
		_debug_report_target()







func _debug_report_target() -> void :
	var line: = _debug_target_line()
	if line != "":
		print(line)






func _debug_target_line() -> String:
	var offer: Dictionary = _find.get("offer", {})
	if offer.is_empty():
		return ""
	var seed_u: = int(offer.get("seed", 0))
	var rows: Array = []

	for row in _floor_holders:
		for c in (_floor_holders[row] as Node2D).get_children():
			if c is Resident and int(c.get_meta("hidden_find", 0)) == seed_u:
				rows.append(int(row))
	if rows.is_empty():
		for b in bitizens.all:
			if b != null and b.seed_value == seed_u:
				var w: = int(_where.get(b, BitizenInfo.NONE))
				if w != BitizenInfo.NONE:
					rows.append(w)
	var where: = "NOT ON ANY FLOOR — this hunt cannot be won"
	if not rows.is_empty():
		var bits: Array = []
		for r in rows:















			var idx: = int(r)
			var name_s: = "?"
			if idx >= 0 and idx < _floors.size():
				name_s = str(_floors[idx]["logic"].floor_name)
			bits.append("level %d (%s) [floor index %d]"
				%[level_of_floor_index(idx), name_s, idx])
		where = ", ".join(PackedStringArray(bits))
	return "hunts: TARGET %s '%s' (seed %d) is on %s" % [
		"collectable" if int(offer.get("kind", 0)) == Finder.Kind.UNIQUE else "bitizen", 
		str(offer.get("name", "?")), seed_u, where]




func _place_hidden(row: int, seed_u: int) -> void :
	var holder: Node2D = _floor_holders.get(row)
	var g: Node2D = make_unique(seed_u)
	if holder == null or g == null:
		return
	var r: Resident = preload("res://resident.gd").new()
	r.set_meta("hidden_find", seed_u)
	holder.add_child(r)


	r.start(g, 26.0 + float(randi() % 4) * 26.0 + 13.0, FLOOR_H - 2 - 24, seed_u)





const FIND_BAR_BOTTOM: = 144.0


const FIND_ART_FOOT: = 202.0


const FIND_PORTRAIT: = Rect2(18, 10, 108, 116)













func _draw_find_banner() -> void :
	_clear_hunt_layer()
	_hunt_layer = CanvasLayer.new()
	_hunt_layer.layer = 13

	_hunt_layer.offset.x = world_x
	add_child(_hunt_layer)




	var u: float = SCALE / UI_ART_RATIO
	var vp: Vector2 = game_box()
	var tex: Texture2D = load("res://assets/tower/finder.png")
	var w: float = stage_width()
	var h: float = 0.0
	var art_top: = 0.0
	if tex != null:
		var sp: = Sprite2D.new()
		sp.texture = tex
		sp.centered = false
		var s: float = w / tex.get_size().x
		sp.scale = Vector2(s, s)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST















		art_top = vp.y - HUD_BAR_H * u - FIND_ART_FOOT * s
		sp.position = Vector2(0, art_top)
		h = tex.get_size().y * sp.scale.y
		_hunt_layer.add_child(sp)



		var face: = _find_portrait()
		if face != null:
			var box: = Rect2(FIND_PORTRAIT.position * s + Vector2(0, art_top), 
				FIND_PORTRAIT.size * s)
			var holder: = Node2D.new()

			var k: float = minf(box.size.x, box.size.y) / 24.0
			holder.scale = Vector2(k, k)
			holder.position = box.position + (box.size - Vector2(24, 24) * k) * 0.5
			_hunt_layer.add_child(holder)
			holder.add_child(face)




	var label: = Control.new()

	var bs: float = stage_width() / 640.0
	label.position = Vector2(FIND_BAR.position.x * bs, art_top + FIND_BAR.position.y * bs)
	_hunt_layer.add_child(label)


	var banner: String = loc("kRebelHunt", "REBEL HUNT") if _is_spy()\
	else Finder.hunt_name(self, _find["offer"]).to_upper()
	_text(label, banner, Vector2(0, 0), Color.WHITE, 
		FIND_BAR.size.x * bs * TEXT_SCALE / SCALE, 34)











	_show_close_button(true)



func _give_up_find() -> void :
	_end_hunt(true)













func _end_hunt(say_failed: bool) -> void :
	var was_hunting: bool = not _find.is_empty()\
	and int(_find.get("phase", FindPhase.NOTE)) == FindPhase.HUNT
	_lot_visible(true)
	_sweep_hidden()
	_find = {}
	_clear_hunt_layer()



	_child_closed()
	_refresh_notes()





	if was_hunting and say_failed:
		_notice(loc("kFailure", "Failure"), 
			loc("kFindFailed", "Our special visitor has left. Perhaps they will return one day soon."))


func _sweep_hidden() -> void :
	for row in _floor_holders:
		for c in (_floor_holders[row] as Node2D).get_children():
			if c.has_meta("hidden_find"):
				c.queue_free()





func _tap_hunt(pos: Vector2) -> bool:
	if _find.is_empty() or int(_find.get("phase", FindPhase.NOTE)) != FindPhase.HUNT:
		return false












	var y: float = pos.y - float($World.position.y)
	for row in _floors.size():
		var top: float = _floors[row]["top"]
		if y < top or y > top + FLOOR_H * SCALE:
			continue
		if _target_on_row(row):
			_found_them(row)
		else:
			_miss_guess()
		return true




	return true




















func _miss_guess() -> void :
	var body: = miss_body()
	if body == "":
		return
	last_miss = body
	tell(loc("kSisNotOnFloorTitle", "Try Again!"), body)







var last_miss: = ""




func miss_body() -> String:
	var offer: Dictionary = _find.get("offer", {})
	if offer.is_empty():
		return ""
	if int(offer.get("kind", Finder.Kind.ORDINARY)) == Finder.Kind.ORDINARY:
		return loc("kSisNotOnFloor", "%s is not on this level!").replace(
			"%s", str(offer.get("name", "")))
	if bool(offer.get("spy", false)):
		return loc("kSuspectIsNotOnFloor", "The suspect is not on this level!")
	return loc("kGuestIsNotOnFloor", "Our guest is not on this level!")







func _target_on_row(row: int) -> bool:
	var offer: Dictionary = _find.get("offer", {})
	if offer.is_empty():
		return false
	var want: int = int(offer.get("seed", -1))
	var holder: Node2D = _floor_holders.get(row)
	if holder != null:
		for c in holder.get_children():

			if c.has_meta("hidden_find") and int(c.get_meta("hidden_find", -1)) == want:
				return true






			if c.has_meta("fig_seed") and int(c.get_meta("fig_seed", -1)) == want:
				return true
	if int(offer["kind"]) != Finder.Kind.ORDINARY:
		return false
	for b in bitizens.all:
		if b.seed_value == want:
			return _standing_on(row).has(b)
	return false



func _found_them(found_row: int = -1) -> void :
	var offer: Dictionary = _find.get("offer", {}).duplicate()


	var hunt_row: int = int(_find.get("row", -1))


	if hunt_row < 0:
		hunt_row = found_row


	var escaping: Node2D = _take_spy_escape(hunt_row, offer)

	_end_hunt(false)
	if offer.is_empty():
		return



	if int(offer.get("hunt", Finder.Hunt.FIND)) == Finder.Hunt.SPY:
		var escaped: = Finder.spy_escapes(self)
		var said: Array = Finder.spy_found_text(self, offer, escaped)
		bux += int(said[2])
		mission_event("spies")


		if int(offer["kind"]) == Finder.Kind.UNIQUE and not escaped:
			var seed_s: = int(offer["seed"])
			if not (_save.unlocked as Array).has(seed_s):
				(_save.unlocked as Array).append(seed_s)
		_dirty = true





		if not escaped:
			Achievements.check_rebel_hero(self, str(offer.get("seed", offer.get("key", ""))))








		var scene: = Finder.spy_cutscene(offer, escaped)
		var pending: Array = [[str(said[0]), str(said[1])]]
		if scene == "" and escaping != null:
			_spy_escape_row = hunt_row
			_run_spy_escape(escaping)

			get_tree().create_timer(SPY_ESCAPE_SCENE_SECS).timeout.connect(
				func() -> void : _notice_queue(pending))
			return
		var played: bool = scene != "" and play_cutscene_on(hunt_row, scene)



		if played:
			(_floors[hunt_row]["scene"] as Node).finished.connect(
				func() -> void : _notice_queue(pending), CONNECT_ONE_SHOT)
		else:
			_notice_queue(pending)
		return

	var bux_paid: = int(_const(Finder.REWARD_KEY, 1.0))
	bux += bux_paid
	mission_event("waldo")
	if int(offer["kind"]) == Finder.Kind.UNIQUE:
		var seed_u: = int(offer["seed"])



		var urow: = Uniques.by_seed(seed_u)
		var granted: bool = Uniques.grant(urow, _save.unlocked, _save.costumes, _save.races)\
		if not urow.is_empty() else false
		if urow.is_empty() and not (_save.unlocked as Array).has(seed_u):
			(_save.unlocked as Array).append(seed_u)
			granted = true
		if granted:
			mission_event("unlockUnique")

		if bool(offer.get("crate", false)):
			_remove_crate_for(seed_u)
		_dirty = true
	_dirty = true


	var pages: Array = Finder.found_text(self, offer, bux_paid)
	_notice_queue(pages)




























const SPY_ESCAPE_JUMP: = 5.0 / 2.0
const SPY_ESCAPE_RUN: = 1000.0 / 2.0
const SPY_ESCAPE_HOP_SECS: = 0.2
const SPY_ESCAPE_BEAT_SECS: = 0.5
const SPY_ESCAPE_RUN_SECS: = 4.0












const SPY_ESCAPE_SCENE_SECS: = 3.0



func _take_spy_escape(row: int, offer: Dictionary) -> Node2D:
	if int(offer.get("hunt", Finder.Hunt.FIND)) != Finder.Hunt.SPY or row < 0:
		return null

	if int(offer.get("kind", Finder.Kind.ORDINARY)) == Finder.Kind.UNIQUE:
		return null
	var holder: Node2D = _floor_holders.get(row)
	if holder == null:
		return null




	var seed_u: = int(offer.get("seed", 0))
	for c in holder.get_children():
		if c is Resident and int(c.get_meta("bit_seed", 0)) == seed_u\
		and not c.has_meta("leaving"):
			return c as Node2D
	return null




var _spy_escape_row: = -1


func _run_spy_escape(who: Node2D) -> void :
	if who == null or not is_instance_valid(who):
		return





	who.set_process(false)
	var home: Vector2 = who.position















	var t: = who.create_tween()
	t.tween_callback( func() -> void : _spy_alert(who))
	t.tween_property(who, "position", home + Vector2(0.0, - SPY_ESCAPE_JUMP * SCALE), 
		SPY_ESCAPE_HOP_SECS)
	t.tween_property(who, "position", home, SPY_ESCAPE_HOP_SECS)
	t.tween_interval(SPY_ESCAPE_BEAT_SECS)
	t.tween_callback( func() -> void :
		if is_instance_valid(who):
			who.scale = Vector2( - absf(who.scale.x), who.scale.y))
	t.tween_property(who, "position", 
		home + Vector2(SPY_ESCAPE_RUN * SCALE, - SPY_ESCAPE_JUMP * SCALE), SPY_ESCAPE_RUN_SECS)

























	var back_uid: = _row_to_uid(_spy_escape_row)
	t.tween_callback( func() -> void : _finish_spy_escape(who, back_uid))























func _finish_spy_escape(who: Node2D, back_uid: String) -> void :
	if who != null and is_instance_valid(who):
		who.queue_free()

	var back_on: int = _uid_to_row(back_uid)
	if back_on >= 0 and back_on < _floors.size():
		_restaff(back_on)


func _spy_alert(who: Node2D) -> void :
	if who == null or not is_instance_valid(who):
		return
	var bub = preload("res://speech_bubble.gd").new()















	who.add_child(bub)
	bub.set_text("!")



	if bub._glyphs != null:
		for g_any in bub._glyphs.get_children():
			(g_any as CanvasItem).modulate = HEADER_TEXT_IMPERIAL











	bub.position = Vector2(roundf((24.0 - bub.width()) * 0.5), - bub.body_height())











func _dialog_on_screen() -> bool:
	return not _dialogs_showing().is_empty()







func _dialogs_showing() -> Array:
	var out: Array = []
	for c in get_children():






		if c.is_queued_for_deletion():
			continue
		if c is ConfirmDialog:
			if not (c as ConfirmDialog).is_waiting() and (c as CanvasLayer).visible:
				out.append(c)
		elif c is TutorialView and (c as CanvasLayer).visible:




			if not (c as TutorialView).is_waiting():
				out.append(c)
		elif c is LetterboxScene and (c as CanvasLayer).visible:



			out.append(c)
		elif c is RewardDialog and (c as CanvasLayer).visible:














			if not (c as RewardDialog).is_waiting():
				out.append(c)
		elif c is WelcomeView and (c as CanvasLayer).visible:


















			out.append(c)
	return out




var _dialog_pending: Array = []



var _dialog_paused: = false






func dialog_admit(d) -> bool:
	if _dialog_paused:
		_dialog_pending.append(d)
		return false
	var up: Array = _dialogs_showing()
	if up.is_empty() or (up.size() == 1 and up[0] is TutorialView):






		Sound.play("dialogChange")
		return true
	_dialog_pending.append(d)
	return false



func dialog_closed() -> void :
	while not _dialog_pending.is_empty():
		var d = _dialog_pending.pop_back()
		if d != null and is_instance_valid(d):
			d.present_now()
			return



func pause_dialogs(on: bool) -> void :
	_dialog_paused = on
	if not on:
		dialog_closed()


func _notice_queue(pages: Array) -> void :
	if pages.is_empty():
		return
	var page: Array = pages[0]


	var body: Array = ConfirmDialog.paragraphs(str(page[1]))
	var rest: Array = pages.slice(1)
	var d: = preload("res://confirm_dialog.gd").new()

	if page.size() > 3 and page[2] != null and is_instance_valid(page[2]):
		d.with_art(page[2] as Node2D, page[3] as Vector2)
	var go_on: = func() -> void :
		_confirm = null
		_notice_queue(rest)
	d.confirmed.connect(go_on)
	d.declined.connect(go_on)
	_confirm = d













	d.open(self, str(page[0]), body, loc("kTContinue", "CONTINUE"), "")


















func feature_unavailable() -> void :
	_notice("Utinni!", 
		"Sorry, this feature is not available in this version of TinyDeathStar.")

















func store_unavailable() -> void :
	_notice(loc("kError", "Error"), 
		loc("kCantConnectToStore", 
			"Can't connect to store. Make sure you have an internet connection."))




func _notice(title: String, body: String, art: Node2D = null, 
		art_size: = Vector2.ZERO) -> void :
	_notice_queue([[title, body, art, art_size]])









const FPS_WINDOW: = 30.0
var _fps_t: = 0.0
var _fps_n: = 0
var _fps_worst: = 0.0


func _sample_fps(dt: float) -> void :
	_fps_t += dt
	_fps_n += 1
	_fps_worst = maxf(_fps_worst, dt)
	if _fps_t < FPS_WINDOW:
		return
	print("fps: %.1f mean over %.0fs (%d frames), worst frame %.1f ms"
		%[float(_fps_n) / _fps_t, _fps_t, _fps_n, _fps_worst * 1000.0])
	_fps_t = 0.0
	_fps_n = 0
	_fps_worst = 0.0
























const DROID_TICK: = 5.0
var _droid_tick_t: = 0.0


func _tick_droids(dt: float) -> void :



	if not special_floors_unlocked():
		return
















	_droid_tick_t += dt
	if _droid_tick_t < DROID_TICK:
		return
	_droid_tick_t = 0.0
	for tier in (_save.droids as Array).size():
		if droid_is_out(tier) and droid_left(tier) <= 0.0:
			collect_droid(tier)








func _process(dt: float) -> void :
	_tick_resize(dt)
	_sample_fps(dt)
	_tick_droids(dt)
	if tutorial != null:
		tutorial.tick(dt)

	_tick_arrivals(dt)




	FloorLogic.STOCKING_FROZEN = tutorial != null and tutorial.active()\
	and tutorial.flag("shouldStockingComplete", 1) == 0




	ELEVATOR_SCRIPT.CONTROLS_LOCKED = tutorial != null and tutorial.active()\
	and tutorial.flag("areEleControlsLocked", 0) != 0














	var exp_suspend: bool = tutorial != null and tutorial.active()
	if exp_suspend != Settings.EXPERIMENTAL_SUSPENDED:
		Settings.EXPERIMENTAL_SUSPENDED = exp_suspend
		Settings.apply()









		_apply_power_saver()
		_refit_if_frame_changed()



	ELEVATOR_SCRIPT.AUTO_LIFT = Settings.experimental(Settings.EXP_AUTO_LIFT) > 0.0




	if _lift != null and is_instance_valid(_lift):
		_lift.bottom_row = -1 if special_floors_unlocked() else _arrivals_row()


























	if _lift != null and is_instance_valid(_lift):
		var home: bool = _lift.at_arrivals()
		if home and not _lift_was_home and not _lift.came_home_by_itself():
			_ask_vip_choice()
		_lift_was_home = home
		if home:
			_lift.clear_auto_home_flag()









	if _mission_btn != null and is_instance_valid(_mission_btn):
		_mission_btn.visible = emperor_button_allowed() and not _screen_over_tower()




	if not _lot.is_empty() and is_instance_valid(_lot["btn"] as Node):
		(_lot["btn"] as Control).modulate.a = 1.0 if can_build_now() else LOT_DIM
	_refresh_notes()
	_refresh_specials()
	_tick_finder(dt)
	_tick_holonet(dt)
	_spawn_riders(dt)




	if moving_level() and _moving_row < movable_count():
		_scroll_toward(_move_camera_aim(unit_top(_moving_row)))
		_run_note_scroll(dt)
	elif _lift != null and _lift.is_active():




		_note_scroll_to = INF
		_note_scroll_past = false
		_follow_lift(dt)
	elif _note_scroll_to != INF:
		_run_note_scroll(dt)
	else:
		_track_fling(dt)
		_coast_scroll(dt)
		_settle_scroll(dt)
	_tick_construction()
	_set_hud("coins", _commas(coins))
	_set_hud("bux", str(_save.bux if "bux" in _save else 0))
	_set_hud("pop", str(_population()))


	_set_hud("floors", str(level_count()))


	if not _mis_but_glow.is_empty():
		_mis_but_t += dt
		while _mis_but_t >= MIS_BUT_FRAME_SECS:
			_mis_but_t -= MIS_BUT_FRAME_SECS
			_mis_but_frame = (_mis_but_frame + 1) % _mis_but_glow.size()
	_pulse_mission_button(mission_ready())


	if _event_but_glow.size() > 0:
		_event_but_t += dt
		while _event_but_t >= MIS_BUT_FRAME_SECS:
			_event_but_t -= MIS_BUT_FRAME_SECS
			_event_but_frame = (_event_but_frame + 1) % _event_but_glow.size()
	_refresh_event_button()
	_refresh_event_music()


	_refresh_menu_button()




	if _lift != null and is_instance_valid(_lift):
		_mark_destination(_lift.target_row())
	if _shaft_mark != null and is_instance_valid(_shaft_mark):
		_shaft_anim_t += dt
		_shaft_anim_frame(int(_shaft_anim_t * SHAFT_ANIM_FPS))
	for row in _floors.size():
		var f: Dictionary = _floors[row]
		var lg = f["logic"]

		if lg.is_residential():
			_set_resident_marks(f["header"], bitizens.for_home_floor(row).size())
			continue
		if lg.products.is_empty():
			continue
















		if lg.is_imperial():
			_update_imperial_header(f, lg)
			continue
		_set_stock_marks(f["header"], lg)
		_set_dream_stars(f["header"], lg)




















		var eta: = str(lg.arriving())
		if lg.has_ready():
			_set_state(f["header"], "STOCK!", STATE_DEFAULT)
			_set_floor_badge(f, "note_stock")
		elif eta != "":
			_set_state(f["header"], eta, STATE_ARRIVING)


			var busy: = 0
			for si in (lg.slots as Array).size():
				if lg.slots[si]["state"] == lg.State.DELIVERING:
					busy = si
					break
			_set_floor_badge(f, "note_item", lg.prod_percent(busy))
		elif lg.is_closed():
			_set_state(f["header"], "CLOSED", STATE_CLOSED)
			_set_floor_badge(f, "note_exclaim")
		else:
			_set_state(f["header"], "")
			_set_floor_badge(f, "")



		_dim_floor(f, lg.is_open())


















func _update_imperial_header(f: Dictionary, lg) -> void :
	var busy: = -1
	var done: = -1
	for si in (lg.slots as Array).size():
		if lg.slots[si]["state"] == lg.State.DELIVERING and busy < 0:
			busy = si
		elif lg.slots[si]["state"] == lg.State.READY and done < 0:
			done = si
	if busy >= 0:
		_set_state(f["header"], FloorLogic.seconds_text(int(lg.left(busy))), STATE_IMPERIAL)
		_set_floor_badge(f, "crafting_icon", lg.prod_percent(busy))
	elif done >= 0:
		_set_state(f["header"], loc("kDone", "Done"), STATE_IMPERIAL)
		_set_floor_badge(f, "crafting_done_icon")
	else:
		_set_state(f["header"], "")
		_set_floor_badge(f, "")
	_dim_floor(f, lg.is_crafting())

































const FLOOR_DIM: = Color(0.5, 0.5, 0.6)

func _dim_floor(f: Dictionary, lit: bool) -> void :
	var scene: Variant = f.get("scene", null)
	var playing: bool = scene != null and is_instance_valid(scene)


	f["holder"].modulate = Color(1, 1, 1) if (lit or playing) else FLOOR_DIM
























const BADGE_INSET: = 1.0
const BADGE_SMALL: = 0.25
const BADGE_LARGE: = 1.0


const BADGE_BAR_AT: = Vector2(2.0, 2.0)
const BADGE_BAR: = Vector2(15.0, 1.0)
const BADGE_BAR_INK: = Color8(144, 221, 87)










const BADGE_BARS: = {
	"note_item": {"at": Vector2(2.0, 2.0), "size": Vector2(15.0, 1.0), 
		"ink": BADGE_BAR_INK, "plate": true}, 
	"construction_icon": {"at": Vector2(9.0, 6.0), "size": Vector2(59.0, 3.0), 
		"ink": Color8(210, 0, 0), "plate": false}, 
	"crafting_icon": {"at": Vector2(8.0, 6.0), "size": Vector2(60.0, 4.0), 
		"ink": Color8(5, 249, 19), "plate": false}, 
}


const BADGE_PROD_AT: = Vector2(1.0, 2.0)
const BADGE_PROD: = 16.0









































const ITEM_BASE_ART: = 8.0
const BADGE_ITEMS: = {
	"note_item": {"at": Vector2(1.0, 1.0), "k": 1.0}, 
	"crafting_icon": {"mult": 2.0, "anchor": Vector2(0.5, 0.0), "cocos_at": Vector2(38.0, 12.0)}, 
	"crafting_done_icon": {"mult": 2.0, "anchor": Vector2(0.5, 0.5), 
		"cocos_at": Vector2(50.0, 52.0)}, 
}





static func craft_item_scale(frame: Vector2, mult: float, scale: float) -> float:
	return ITEM_BASE_ART * scale * mult / maxf(1.0, maxf(frame.x, frame.y))










func _set_floor_badge(f: Dictionary, name: String, frac: = 0.0, ink: = Color.TRANSPARENT) -> void :










	var scene_running: Variant = f.get("scene", null)
	if scene_running != null and is_instance_valid(scene_running):
		name = ""
	var h: Dictionary = f["header"]
	if str(h.get("badge_name", "")) != name:
		h["badge_name"] = name
		var old: Variant = h.get("badge", null)
		if old != null and is_instance_valid(old):
			(old as Node2D).queue_free()
		h["badge"] = null
		f["badge_bar"] = null
		if name != "":
			_build_floor_badge(f, h, name)
	var bar: Variant = f.get("badge_bar", null)
	if bar != null and is_instance_valid(bar):
		(bar as Control).scale.x = clampf(frac, 0.0, 1.0)
		if ink.a > 0.0:
			(bar as ColorRect).color = ink


func _build_floor_badge(f: Dictionary, h: Dictionary, name: String) -> void :
	var tex: Texture2D = load("res://assets/ui/notes/%s.png" % name)
	if tex == null:
		return
	var k: float = (BADGE_LARGE if name == "note_item" else BADGE_SMALL) * SCALE
	var size: Vector2 = tex.get_size() * k
	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(k, k)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	sp.position = Vector2(
		roundf((FLOOR_X + FLOOR_W - BADGE_INSET) * SCALE - size.x), 
		roundf(float(f["top"]) + BADGE_INSET * SCALE))
	sp.z_index = 6
	$World.add_child(sp)
	h["badge"] = sp
	if BADGE_ITEMS.has(name) and f.has("logic"):
		_dress_badge_item(f, sp, name)
	if not BADGE_BARS.has(name):
		return

	var spec: Dictionary = BADGE_BARS[name]
	var size_of: Vector2 = spec["size"]

	var at: = Vector2(float((spec["at"] as Vector2).x), 
		tex.get_size().y - float((spec["at"] as Vector2).y) - size_of.y)
	var host: Node = sp
	if bool(spec["plate"]):
		var plate: = ColorRect.new()
		plate.color = Color.BLACK
		plate.position = at
		plate.size = size_of
		plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sp.add_child(plate)
		host = plate
		at = Vector2.ZERO
	var fill: = ColorRect.new()
	fill.color = spec["ink"]
	fill.position = at
	fill.size = size_of
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.add_child(fill)
	f["badge_bar"] = fill






func _dress_badge_item(f: Dictionary, sp: Sprite2D, name: String) -> void :
	var lg = f["logic"]


	var slot: int = -1
	for i in (lg.slots as Array).size():
		if lg.slots[i]["state"] == lg.State.DELIVERING:
			slot = i
			break
	if slot < 0:
		for i in (lg.slots as Array).size():
			if lg.slots[i]["state"] == lg.State.READY:
				slot = i
				break
	if slot < 0:
		return
	var art: Node = make_floor_art(str(lg.floor_uid), true)
	if art == null:
		return
	var icon: AtlasTexture = art.stock_icon(slot)
	var off: Vector2 = art.stock_offset(slot)
	art.queue_free()
	if icon == null:
		return
	var spec: Dictionary = BADGE_ITEMS[name]
	var k: float = float(spec.get("k", 1.0))
	var ps: = Sprite2D.new()
	ps.texture = icon
	ps.centered = false
	ps.scale = Vector2(k, k)
	ps.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if spec.has("cocos_at"):



		k = craft_item_scale(icon.get_size(), float(spec["mult"]), SCALE) / (BADGE_SMALL * SCALE)
		ps.scale = Vector2(k, k)
		var drawn: Vector2 = icon.get_size() * k
		var anchor: Vector2 = spec["anchor"]
		var at: Vector2 = spec["cocos_at"]
		ps.position = Vector2(at.x - drawn.x * anchor.x, 
			sp.texture.get_size().y - at.y - drawn.y * (1.0 - anchor.y))
	else:


		ps.position = (spec["at"] as Vector2) + off * k
	sp.add_child(ps)







func _earn(amount: int) -> void :
	coins += amount
	_dirty = true

	Achievements.check_credits(self)


	if amount > 0:
		Sound.play("getCoins")







func _time_off_row(r: Dictionary, seconds: float, show_label: = true) -> void :
	if not r.has("header") or not r.has("top"):
		return
	var f: Dictionary = r
	var h: Dictionary = f["header"]
	_dip_info(h)
	if seconds <= 0.0 or not show_label:
		return



	var u: float = SCALE / UI_ART_RATIO * TIME_FLOAT_FIT
	var px: int = int(round(float(HUD_VALUE_FONT) * TIME_FLOAT_FIT))
	var text: = "-" + FloorLogic.seconds_text(int(round(seconds)))
	var tw: float = _text_width(text, px) * SCALE / TEXT_SCALE
	var ink: float = float(px) * COIN_CAP_RATIO
	var tex: Texture2D = load("res://assets/ui/clock.png")
	var cw: float = 0.0 if tex == null else tex.get_size().x * u
















	var sw: float = _text_width(str(h.get("text", "")))
	var right: float = (FLOOR_X + FLOOR_W - 2 - sw - TIME_FLOAT_GAP) * SCALE
	var at: = Vector2(right - tw - cw, float(h.get("y", f["top"])))
	var n: Node2D = _text($World, text, at, TIP_YELLOW, 0.0, px)
	n.z_index = TIP_Z
	n.set_meta("transient", true)
	if tex != null:
		var c: = Sprite2D.new()
		c.texture = tex
		c.centered = false
		c.scale = Vector2(u, u)
		c.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		c.position = Vector2(tw, (ink - tex.get_size().y * u) * 0.5)
		n.add_child(c)


	var t: Tween = n.create_tween()
	t.tween_property(n, "position:y", n.position.y - TIME_FLOAT_RISE * u, TIME_FLOAT_SECONDS)
	t.tween_callback(n.queue_free)
























func _dip_info(h: Dictionary) -> void :
	var name_node: Variant = h.get("name", null)
	if name_node == null or not is_instance_valid(name_node):
		return
	var step: = func(v: float) -> void :
		h["dip"] = v
		_layout_header(h)
	var t: Tween = (name_node as Node).create_tween()
	t.tween_method(step, 0.0, INFO_DIP * SCALE, INFO_DIP_SECONDS)
	t.tween_method(step, INFO_DIP * SCALE, 0.0, INFO_DIP_SECONDS)


func _bounce(slot: String) -> void :
	var h: Dictionary = _hud.get(slot, {})
	if h.is_empty() or h["box"] == null or not is_instance_valid(h["box"]):
		return
	var box: Node2D = h["box"]
	var home: Vector2 = h["home"]
	box.position = home
	var t: = create_tween()
	t.set_trans(Tween.TRANS_QUAD)



	t.tween_property(box, "position:y", home.y + BOUNCE_DROP * SCALE / UI_ART_RATIO, 
		BOUNCE_SECONDS * 0.4).set_ease(Tween.EASE_OUT)
	t.tween_property(box, "position:y", home.y, BOUNCE_SECONDS * 0.6).set_ease(Tween.EASE_OUT)




func _float_text(parent: Node, text: String, at: Vector2, col: Color, size: int, 
		rise: float, coin: = false, art_scale: = 1.0, z: = 0) -> void :
	var n: Node2D = _text(parent, text, at, col, 0.0, size)
	n.z_index = z









	n.set_meta("transient", true)

	if coin:
		var c: CoinSpin = preload("res://coin_spin.gd").new()
		n.add_child(c)
		c.scale = Vector2(art_scale, art_scale)



		var ink: float = float(size) * COIN_CAP_RATIO
		c.position = Vector2(_text_width(text, size) * SCALE / TEXT_SCALE + COIN_GAP * art_scale, 
			(ink - c.size().y * art_scale) * 0.5)
	var t: = create_tween()
	t.set_parallel(true)
	t.tween_property(n, "position:y", at.y - rise, FLOAT_SECONDS).set_ease(Tween.EASE_OUT)
	t.tween_property(n, "modulate:a", 0.0, FLOAT_SECONDS).set_ease(Tween.EASE_IN)
	t.chain().tween_callback(n.queue_free)


func _commas(n: int) -> String:
	var t: = str(absi(n))
	var out: = ""
	while t.length() > 3:
		out = "," + t.substr(t.length() - 3) + out
		t = t.substr(0, t.length() - 3)
	return ("-" if n < 0 else "") + t + out




func _population() -> int:
	var n: = 0
	for f in _floors:
		n += (f["logic"].workers as Array).size()
	return n


func _on_save_tick() -> void :
	if not _dirty:
		return
	_dirty = false
	_write_save()















func _validate_placements() -> void :
	var dropped_home: = 0
	var dropped_work: = 0
	for b_any in bitizens.all:
		var b: BitizenInfo = b_any
		if b.home_floor != BitizenInfo.NONE and not _is_home(b.home_floor):
			b.home_floor = BitizenInfo.NONE
			dropped_home += 1
		if b.work_floor != BitizenInfo.NONE and not _is_workplace(b.work_floor):
			b.work_floor = BitizenInfo.NONE
			dropped_work += 1
	if dropped_home > 0 or dropped_work > 0:
		bitizens.rebuild()
		_dirty = true
		push_warning("save carried %d impossible home(s) and %d impossible job(s); dropped"
			%[dropped_home, dropped_work])



func _is_home(row: int) -> bool:
	return row >= 0 and row < _floors.size() and _floors[row]["logic"].is_residential()



func _is_workplace(row: int) -> bool:
	if row < 0 or row >= _floors.size():
		return false
	var lg = _floors[row]["logic"]
	return not lg.is_residential() and not lg.is_imperial() and not lg.products.is_empty()




func _uid_to_row(uid: String) -> int:
	if uid == "":
		return BitizenInfo.NONE
	for i in _floors.size():
		if str(_floors[i]["uid"]) == uid:
			return i
	return BitizenInfo.NONE









func _row_for_floor(fi: int) -> int:
	if fi < 0:
		return -1
	for r in _rows():
		if floor_at_row(r) == fi:
			return r
	return -1


func _row_to_uid(row: int) -> String:
	if row < 0 or row >= _floors.size():
		return ""
	return str(_floors[row]["uid"])






func _write_save(force: = false) -> void :
	if not force and tutorial != null and not tutorial.can_save():
		return
	_save.coins = coins
	_save.bux = bux
	_save.elevator_tier = elevator_tier
	_save.bitizens = bitizens.to_array(_row_to_uid)
	_save.rider = _lift.rider_state() if _lift != null else {}
	for f in _floors:
		_save.floors[f["uid"]] = f["logic"].to_state()
	_note_save_result(_save.save())















const SAVE_FAIL_ALERT: = 5

var _save_fails: = 0
var _save_fail_told: = false












func _note_save_result(ok: bool) -> void :
	if _save == null or _save.read_only or SaveGame.frozen:
		return
	if ok:


		_save_fails = 0
		SaveGame.consecutive_failures = 0
		_save_fail_told = false
		return
	_save_fails += 1
	SaveGame.consecutive_failures = _save_fails
	if _save_fails < SAVE_FAIL_ALERT or _save_fail_told:
		return
	_save_fail_told = true
	_lifecycle_log("save has failed %d times in a row: %s"
		%[_save_fails, SaveGame.last_save_error])




	tell("Save Problem", 
		"Your tower has not been saved for a while and the game cannot write to this device.\n\n"
		+ "Open Settings and use BACKUP to keep a copy of your tower somewhere safe.")















































const WEB_LIFECYCLE_JS: = "\n(function () {\n\tif (window.__tdsLifecycleBound) { return; }\n\twindow.__tdsLifecycleBound = true;\n\tvar fire = function (state) {\n\t\ttry { if (window.tdsOnLifecycle) { window.tdsOnLifecycle(state); } } catch (e) {}\n\t};\n\tdocument.addEventListener('visibilitychange', function () {\n\t\tfire(document.visibilityState === 'visible' ? 'visible' : 'hidden');\n\t});\n\twindow.addEventListener('pagehide', function () { fire('hidden'); });\n})();\n"















var _web_lifecycle_cb = null


var _web_hidden: = false


func _bind_web_lifecycle() -> void :
	if not OS.has_feature("web"):
		return
	_web_lifecycle_cb = JavaScriptBridge.create_callback(_on_web_lifecycle)
	var win = JavaScriptBridge.get_interface("window")
	if win == null:
		return
	win.tdsOnLifecycle = _web_lifecycle_cb
	JavaScriptBridge.eval(WEB_LIFECYCLE_JS, true)





func _on_web_lifecycle(args: Array) -> void :
	var state: String = str(args[0]) if args.size() > 0 else ""
	if state == "hidden":
		if _web_hidden:
			return
		_web_hidden = true
		_notification(NOTIFICATION_APPLICATION_PAUSED)
	elif state == "visible":
		if not _web_hidden:
			return
		_web_hidden = false
		_notification(NOTIFICATION_APPLICATION_RESUMED)







func _lifecycle_log(msg: String) -> void :
	if OS.is_debug_build():
		print("lifecycle: ", msg)



























































const BACK_TOAST_SECS: = 2.0

const BACK_TOAST_FADE: = 0.18

const BACK_TOAST_GAP: = 14.0

var _back_armed_ms: = -1
var _toast: Node2D = null





var back_quit_hook: Callable = Callable()

















func _on_back_requested() -> void :
	if not is_inside_tree():
		return
	_lifecycle_log("GO_BACK")

	if _back_cancel_dialog():
		return





	if _close_btn != null and is_instance_valid(_close_btn) and _close_btn.visible:
		_close_btn.pressed.emit()
		return



	if _back_screen_open():
		return

	_back_quit_step()


























func _back_screen_open() -> bool:
	return _screen_over_tower()\
	or (_menu_view != null and is_instance_valid(_menu_view))











func _back_cancel_dialog() -> bool:
	var up: Array = _dialogs_showing()
	if up.is_empty():
		return false
	var top: Variant = up[up.size() - 1]
	if top is TutorialView and up.size() >= 2:
		if _back_cancel_one(up[up.size() - 2]):
			return true
	return _back_cancel_one(top)










func _back_cancel_one(d: Variant) -> bool:





	if d == null or not is_instance_valid(d):
		return false
	if d is LetterboxScene:
		(d as LetterboxScene).skip()
		return true
	if (d as Object).has_method("back_cancel"):
		return bool((d as Object).call("back_cancel"))
	return false







func _back_quit_step() -> bool:
	var now: int = Time.get_ticks_msec()
	if _back_armed_ms > 0 and now <= _back_armed_ms:
		_back_armed_ms = -1
		_back_quit()
		return true
	_back_armed_ms = now + int(BACK_TOAST_SECS * 1000.0)












	show_toast("Press back again to close the game")
	return false






func _back_quit() -> void :
	_lifecycle_log("GO_BACK — second press, quitting")
	_write_save()
	Sound.app_background()
	if back_quit_hook.is_valid():
		back_quit_hook.call()
		return
	get_tree().quit()















func show_toast(text: String) -> void :
	if _toast != null and is_instance_valid(_toast):
		_toast.queue_free()
		_toast = null
	var tex: Texture2D = load("res://assets/ui/hud/top_bar.png")
	if tex == null:
		return
	var u: float = SCALE / UI_ART_RATIO
	var vp: Vector2 = game_box()
	var bk: float = vp.x / tex.get_size().x
	var h: float = tex.get_size().y * bk
	var root: = Node2D.new()


	root.z_index = 50
	root.position = Vector2(0.0, 
		roundf(vp.y - HUD_BAR_H * u - BACK_TOAST_GAP * u - h))
	$Hud.add_child(root)
	_toast = root
	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(bk, bk)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	root.add_child(sp)





	var u_art: float = ui_u()
	var px: int = font_at(TITLE_BAR_FONT, u_art)
	var budget: float = (tex.get_size().x - 32.0) * u_art * TEXT_SCALE / SCALE
	var fit: int = fit_font(text, px, budget)
	_text(root, text, 
		Vector2(0.0, h * 0.5 - float(fit) * TITLE_BAR_INK * 0.5), 
		Color.WHITE, vp.x * TEXT_SCALE / SCALE, fit)
	root.modulate.a = 0.0
	var t: = root.create_tween()
	t.tween_property(root, "modulate:a", 1.0, BACK_TOAST_FADE)
	t.tween_interval(maxf(0.0, BACK_TOAST_SECS - BACK_TOAST_FADE * 2.0))
	t.tween_property(root, "modulate:a", 0.0, BACK_TOAST_FADE)



	t.tween_callback( func() -> void :
		if _toast == root:
			_toast = null
		root.queue_free())


func _notification(what: int) -> void :



	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_on_back_requested.call_deferred()
		return
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		_lifecycle_log("PAUSED/CLOSE — writing save, backgrounding audio")
		_write_save()
		Sound.app_background()
	elif what == NOTIFICATION_APPLICATION_RESUMED:























		_resume_foreground.call_deferred()






func _welcome_up() -> bool:
	return _welcome != null and is_instance_valid(_welcome) and _welcome.is_inside_tree()



func _resume_foreground() -> void :


	Sound.app_foreground()
	if _floors.is_empty():
		_lifecycle_log("RESUMED before the tower was built — _ready will resume")
		return
	var away_secs: float = Time.get_unix_time_from_system() - _save.last_seen
	_resume_from_time_away()
	_lifecycle_log("RESUMED — away %.1fs, earned %d coins, suppressed=%s, pool=%d"
		%[away_secs, _welcome_coins, Sound.suppressed, (Sound._pool as Array).size()])


	_show_welcome_back()


	_lifecycle_log("welcome=%s in_tree=%s suppressed=%s"
		%[_welcome != null and is_instance_valid(_welcome), 
			_welcome != null and is_instance_valid(_welcome) and _welcome.is_inside_tree(), 
			Sound.suppressed])





	if not _welcome_up():
		try_show_message()












































const SPAWN_TICK: = 1.0


const SPAWN_MAX_WAIT: = 8.0

var _spawn_wait: = -1.0


func _spawn_riders(dt: float) -> void :
	if _lift == null or _floors.is_empty():
		return









	if tutorial != null and tutorial.active() and tutorial.flag("isElevatorEnabled", 1) == 0:
		return
	_spawn_t += dt
	if _spawn_t < SPAWN_TICK:
		return
	_spawn_t = 0.0












	_top_up_deck()


	if not _lift.free_for_spawn():
		_spawn_wait = -1.0
		return
	if _spawn_wait < 0.0:
		_spawn_wait = 0.0
	else:
		_spawn_wait += SPAWN_TICK
	if randf() * 100.0 > _const("spawnRiderChancePct", 18.0) and _spawn_wait <= SPAWN_MAX_WAIT:
		return
	_spawn_wait = -1.0



	var wants: Array = []
	for r in _rows():
		if level_of_row(r) >= 2:
			wants.append(r)
	if wants.is_empty():
		return
	var to: int = wants[randi() % wants.size()]


	var card: = _draw_card()



	var seed_u: = 0
	if card == SpawnDeck.UNIQUE:
		var who: = _pick_unique()
		if who.is_empty():
			card = SpawnDeck.ORDINARY
		else:
			seed_u = int(who["seed"])
	_lift.arrive(to, card != SpawnDeck.ORDINARY, card if card > 0 else 0, seed_u)


























func spawn_tutorial_rider(level: int) -> bool:
	if _lift == null or not is_instance_valid(_lift):
		return false
	for r in _rows():
		if level_of_row(r) == level and row_is_numbered(r):
			_lift.arrive(r, false, 0, 0)
			return true
	return false










func spawn_tutorial_unique(key: String, fid: int) -> bool:
	if _lift == null or not is_instance_valid(_lift):
		return false
	var row: Dictionary = Uniques.by_key(key)
	if row.is_empty() or int(row.get("seed", 0)) == 0:
		return false



	var fallback: = -1
	for r in _rows():
		if not row_is_numbered(r):
			continue
		if fallback < 0 or level_of_row(r) < level_of_row(fallback):
			fallback = r
		var fi: int = floor_at_row(r)
		if fi < 0:
			continue
		if BuildRules.fid_of(str((_floors[fi] as Dictionary).get("uid", ""))) == fid:
			_lift.arrive(r, true, 0, int(row["seed"]), true)
			return true
	if fallback < 0:
		return false
	_lift.arrive(fallback, true, 0, int(row["seed"]), true)
	return true



























func _roll_arrival_costume(race: String, rider: Dictionary) -> String:
	if int(rider.get("vip", 0)) > 0 or int(rider.get("unique", 0)) > 0:
		return ""
	if not Costumes.can_wear(race):
		return ""
	if randf() * 100.0 >= _const("newBitCostumeChancePct", 35.0):
		return ""







	var pool: Array = Costumes.wearable_for(race)
	if pool.is_empty():
		return ""
	var key: = str((pool[randi() % pool.size()] as Dictionary)["key"])




	if not Costumes.is_unlocked(_save.costumes, key):
		rider["costume_new"] = true















	Costumes.add(_save.costumes, key, 1)
	Costumes.take(_save.costumes, key)
	_dirty = true
	return key







func _pick_unique() -> Dictionary:
	return Uniques.pick_owned(_save.unlocked, _save.costumes, _save.races, uniques_in_tower())




















func uniques_in_tower() -> Array:
	return _lift.unique_seeds() if _lift != null else []






















func _decor_event_day() -> int:
	var uid: = active_event()
	if str(GameEvent.get_event(uid).get("kind", "")) != "decorator":
		return -1
	return GameEvent.days_elapsed(uid, GameEvent.now())
















func _strip_catchup_cards() -> void :
	for _i_sc in int(_save.deck_catchup):
		var at_sc: int = (_save.deck as Array).find(int(SpawnDeck.CATCHUP_KIND))
		if at_sc < 0:
			break
		(_save.deck as Array).remove_at(at_sc)
	_save.deck_catchup = 0
	_dirty = true












func _top_up_deck() -> void :
	var want: = SpawnDeck.catchup_cards(_decor_event_day())
	if want <= int(_save.deck_catchup):
		return


	if (_save.deck as Array).is_empty():
		return
	var deck_tu: Array = _save.deck
	for _i_tu in (want - int(_save.deck_catchup)):
		deck_tu.insert(randi() % (deck_tu.size() + 1), int(SpawnDeck.CATCHUP_KIND))
	print("deck: catch-up step %d — %d Decorator Droid card(s) added, %d cards left"
		%[want, want - int(_save.deck_catchup), deck_tu.size()])
	_save.deck_catchup = want
	_dirty = true


func _draw_card() -> int:



	if (_save.deck as Array).is_empty():


		var day_dk: = _decor_event_day()
		_save.deck = SpawnDeck.build(elevator_tier, null, 0, day_dk)
		_save.deck_catchup = SpawnDeck.catchup_cards(day_dk)







	var card: int = int((_save.deck as Array).pop_front())
	_dirty = true
	if card == Vip.Kind.SUPPLY and not _has_imperial_floor():
		return SpawnDeck.ORDINARY





	if tutorial != null and tutorial.active():
		if card == Vip.Kind.SUPPLY and tutorial.flag("canSummonCrafter", 0) == 0:
			return SpawnDeck.ORDINARY
		if card == SpawnDeck.UNIQUE and tutorial.flag("areUniqueRidersEnabled", 0) == 0:
			return SpawnDeck.ORDINARY






	if card == Vip.Kind.DECORATOR:
		return card if str(GameEvent.get_event(active_event()).get("kind", "")) == "decorator"\
		else SpawnDeck.ORDINARY
	if card > 0 and not Vip.is_offerable(card):
		return SpawnDeck.ORDINARY
	return card














func current_mission() -> Dictionary:
	var i: = int(_save.mission)
	if i < 0:



















		return _redraw_mission()
	if MissionTable.is_repeat(i):
		var rep: = MissionTable.row_at(i)
		if not rep.is_empty() and MissionTable.is_supported(rep):
			return rep


		return _redraw_mission()
	var rows: = MissionTable.all()
	if i >= rows.size():
		return _redraw_mission()
	if not MissionTable.is_supported(rows[i]):


		var n: = MissionTable.next_index(i, self)
		if n < 0:
			return _redraw_mission()
		_save.mission = n
		_dirty = true
		i = n
	return rows[i]




func _redraw_mission() -> Dictionary:
	var pool: Array = MissionTable.repeat_pool(self)
	if pool.is_empty():
		return {}
	_save.mission = MissionTable.static_count() + int(pool[randi() % pool.size()])
	_save.mission_progress = 0
	_dirty = true
	return MissionTable.row_at(int(_save.mission))



func mission_progress() -> int:
	var row: = current_mission()
	if row.is_empty():
		return 0
	match MissionTable.type_of(row):
		"population":
			return bitizens.all.size()
		"stocked":

			var n: = 0
			for f in _floors:
				var lg = f["logic"]
				if not lg.is_residential() and not lg.is_imperial()\
				and not lg.products.is_empty() and lg.is_fully_stocked():
					n += 1
			return n
		"maxLevelSkill":


			for f in _floors:
				var lg = f["logic"]
				if lg.is_residential() or lg.is_imperial() or lg.products.is_empty():
					continue
				if lg.workers.size() < lg.products.size():
					continue
				var all_nine: = true
				for w in lg.workers:
					if lg.skill_of(w, int(lg.floor_type)) < 9:
						all_nine = false
						break
				if all_nine:
					return 1
			return 0
	return int(_save.mission_progress)


func mission_target() -> int:
	var row: = current_mission()
	return MissionTable.target(row) if not row.is_empty() else 0


func mission_ready() -> bool:
	var row: = current_mission()
	return not row.is_empty() and mission_progress() >= MissionTable.target(row)




func mission_event(kind: String, n: = 1, category: = -1) -> void :
	var row: = current_mission()
	if row.is_empty() or MissionTable.type_of(row) != kind\
	or not MissionTable.is_counted(row):
		return
	var want: = MissionTable.category(row)
	if kind == "buildLevels" and want >= 0 and want != category:
		return
	_save.mission_progress = int(_save.mission_progress) + n
	_dirty = true



func claim_mission() -> Dictionary:
	var row: = current_mission()
	if row.is_empty() or not mission_ready():
		return {}
	var coins_paid: = int(row.get("coins", 0))
	if coins_paid > 0:
		_earn(coins_paid)
	if not _save.missions_done.has(MissionTable.uid_of(row)):
		_save.missions_done.append(MissionTable.uid_of(row))
	_advance_mission()
	return {"coins": coins_paid}



func skip_mission() -> bool:
	var row: = current_mission()
	if row.is_empty():
		return false
	var cost: = int(row.get("skipCost", 0))
	if bux < cost:
		short_bux()
		return false
	bux -= cost
	_advance_mission()
	return true







func _advance_mission() -> void :
	_save.mission = MissionTable.next_after(int(_save.mission), self)
	_save.mission_progress = 0
	_dirty = true




















func redraw_bitizen(who: BitizenInfo) -> void :




	if _residence != null and is_instance_valid(_residence):
		_residence.refresh()
	var row: = int(_where.get(who, BitizenInfo.NONE))
	if row == BitizenInfo.NONE or row >= _floors.size():
		return




	_staff_data(_floors[row]["logic"], row)
	var fig: = _figure_of(row, who.seed_value)
	if fig != null:
		fig.set_body(_make_worker(who.to_worker()))
		fig.set_meta("look", str(who.to_worker()))




func _figure_of(row: int, seed_v: int) -> Resident:
	if not _floor_holders.has(row) or not is_instance_valid(_floor_holders[row]):
		return null
	for c in (_floor_holders[row] as Node).get_children():
		if c is Resident and c.has_meta("staff") and not c.is_queued_for_deletion()\
		and int(c.get_meta("bit_seed", -1)) == seed_v:
			return c
	return null






func holder_of_level(level: int) -> Node2D:
	for r in _row_map.size():
		var e: Dictionary = _row_map[r]
		if int(e.get("level", 0)) != level or not bool(e.get("numbered", true)):
			continue
		var src: Array = _sites if str(e["kind"]) == "site" else _floors
		var i: int = int(e["i"])
		if i < 0 or i >= src.size():
			return null
		var h: Variant = (src[i] as Dictionary).get("holder", null)
		return h as Node2D if h != null and is_instance_valid(h) else null
	return null





func note_scroll_to_level(level: int) -> void :
	for r in _row_map.size():
		var e: Dictionary = _row_map[r]
		if int(e.get("level", 0)) != level or not bool(e.get("numbered", true)):
			continue
		var src: Array = _sites if str(e["kind"]) == "site" else _floors
		var i: int = int(e["i"])
		if i >= 0 and i < src.size():
			_scroll_toward(_camera_aim_for(float((src[i] as Dictionary)["top"])))
		return





func hurry_cost_of_level(level: int) -> int:
	for r in _row_map.size():
		var e: Dictionary = _row_map[r]
		if int(e.get("level", 0)) != level or not bool(e.get("numbered", true)):
			continue
		var i: int = int(e["i"])
		if str(e["kind"]) == "site":
			return site_hurry_cost(int((_sites[i] as Dictionary)["at"])) if i < _sites.size() else 0
		if i >= _floors.size():
			return 0


		var lg = (_floors[i] as Dictionary)["logic"]
		for sl in (lg.slots as Array).size():
			if lg.slots[sl]["state"] == lg.State.DELIVERING:
				return int(lg.hurry_cost(sl))
		return 0
	return 0





func level_of_site(i: int) -> int:
	for r in _row_map.size():
		var e: Dictionary = _row_map[r]
		if str(e["kind"]) == "site" and int(e["i"]) == i:
			return level_of_row(r)
	return 0














func _tut_floor_tap(level: int) -> bool:
	if tutorial == null or not tutorial.active():
		return true
	_tut_event("TAGGED_TAP", level)
	return tutorial.floor_taps_allowed(level)



func level_of_floor(i: int) -> int:
	for r in _row_map.size():
		var e: Dictionary = _row_map[r]
		if str(e["kind"]) == "floor" and int(e["i"]) == i:
			return level_of_row(r)
	return 0















func movable_units() -> Array:
	var out: Array = []
	for r in _row_map.size():
		var e: Dictionary = _row_map[r]
		var k: = str(e["kind"])
		var i: = int(e["i"])
		if k == "site":
			if i < _sites.size() and not _site_is_imperial(_sites[i]):
				out.append({"kind": "site", "i": i, "row": r})
		elif k == "floor" and i < _floors.size():
			var lg = _floors[i]["logic"]
			if lg.is_imperial() or str(_floors[i]["uid"]) == str(LOBBY.get("uid", "floor65535")):
				continue
			out.append({"kind": "floor", "i": i, "row": r})
	return out


func movable_count() -> int:
	return movable_units().size()




func unit_of_floor(fi: int) -> int:
	var units: = movable_units()
	for m in units.size():
		var u: Dictionary = units[m]
		if str(u["kind"]) == "floor" and int(u["i"]) == fi:
			return m
	return -1





func level_of_unit(m: int) -> int:
	var units: = movable_units()
	if m < 0 or m >= units.size():
		return 0
	return level_of_row(int(units[m]["row"]))



func unit_of_site(si: int) -> int:
	var units: = movable_units()
	for m in units.size():
		var u: Dictionary = units[m]
		if str(u["kind"]) == "site" and int(u["i"]) == si:
			return m
	return -1




func can_move_unit(m: int) -> bool:
	var units: = movable_units()
	return m >= 0 and m < units.size() and units.size() >= 2



func unit_name_at(m: int) -> String:
	var units: = movable_units()
	if m < 0 or m >= units.size():
		return ""
	var u: Dictionary = units[m]
	if str(u["kind"]) == "floor":
		return str(_floors[int(u["i"])]["logic"].floor_name)
	var st: Dictionary = _sites[int(u["i"])]["site"]
	return str(CATEGORY_NAMES.get(int(st.get("type", 0)), "LEVEL"))



func unit_top(m: int) -> float:
	var units: = movable_units()
	if m < 0 or m >= units.size():
		return 0.0
	var u: Dictionary = units[m]
	return float(_floors[int(u["i"])]["top"]) if str(u["kind"]) == "floor"\
	else float(_sites[int(u["i"])]["top"])



func unit_holder(m: int) -> Node2D:
	var units: = movable_units()
	if m < 0 or m >= units.size():
		return null
	var u: Dictionary = units[m]
	return (_floors[int(u["i"])]["holder"] if str(u["kind"]) == "floor"
		else _sites[int(u["i"])]["holder"]) as Node2D






func can_move_floor(fi: int) -> bool:
	return can_move_unit(unit_of_floor(fi))




func floor_name_at(i: int) -> String:
	if i < 0 or i >= _floors.size():
		return ""
	return str(_floors[i]["logic"].floor_name)


























const MOVE_ARROW_SCALE: = 2.0

const MOVE_ARROW_FOOT: = 250.0

var _moving_row: = -1
var _move_border: Sprite2D
var _move_ui: CanvasLayer


func moving_level() -> bool:
	return _moving_row >= 0






func start_move_mode(row: int, free: = false) -> bool:
	if moving_level() or not can_move_unit(row):
		return false
	var cost: = 0 if free else int(_const("moveFloorCostBux", 1.0))
	if bux < cost:
		short_bux()
		return false
	bux -= cost
	_close_all_modals()
	_moving_row = row
	_show_move_border(true)
	_build_move_ui()
	_show_close_button(true)
	_dirty = true
	return true


func stop_move_mode() -> void :
	if not moving_level():
		return
	_show_move_border(false)
	if _move_ui != null and is_instance_valid(_move_ui):
		_move_ui.queue_free()
	_move_ui = null
	_moving_row = -1
	_show_close_button(false)
	_dirty = true




func nudge_moving_level(dir: int) -> bool:
	if not moving_level():
		return false
	var to_row: int = _moving_row + dir
	if not can_move_unit(to_row):
		return false
	if not _reorder_level(_moving_row, to_row):
		return false
	_moving_row = to_row
	_show_move_border(true)
	Sound.play("moveFloor" if dir < 0 else "moveFloorDown")
	mission_event("moveLevels")
	return true








func _show_move_border(on: bool) -> void :
	if _move_border != null and is_instance_valid(_move_border):
		_move_border.queue_free()
	_move_border = null
	if not on or _moving_row < 0 or _moving_row >= movable_count():
		return
	var tex: Texture2D = load("res://assets/ui/moving_border_small.png")
	if tex == null:
		return
	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST















	sp.position = Vector2(0, - HEADER_H)
	sp.z_index = 4096

	var mh: Node2D = unit_holder(_moving_row)
	if mh == null or not is_instance_valid(mh):
		return
	mh.add_child(sp)
	_move_border = sp
	var tw: = sp.create_tween().set_loops()
	tw.tween_property(sp, "modulate:a", 127.0 / 255.0, 2.0)
	tw.tween_property(sp, "modulate:a", 1.0, 2.0)















func _build_move_ui() -> void :
	_move_ui = CanvasLayer.new()
	_move_ui.layer = 24
	add_child(_move_ui)
	var tex: Texture2D = load("res://assets/ui/hud/elevator_controls.png")
	if tex == null:
		return
	var u: float = ui_u()
	var vp: Vector2 = game_box()
	var k: float = MOVE_ARROW_SCALE * u
	var size: Vector2 = tex.get_size() * k

	var at: = Vector2((vp.x - size.x) * 0.5, vp.y - MOVE_ARROW_FOOT * u - size.y * 0.5).round()

	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(k, k)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.position = at
	_move_ui.add_child(sp)


	for half in 2:
		var b: = Button.new()
		b.flat = true
		b.focus_mode = Control.FOCUS_NONE
		b.position = at + Vector2(size.x * 0.5 * float(half), 0)
		b.size = Vector2(size.x * 0.5, size.y)
		var d: int = -1 if half == 0 else 1
		b.set_meta("move_arrow", d)
		b.pressed.connect( func() -> void : nudge_moving_level(d))
		_move_ui.add_child(b)















func _reorder_floors() -> void :


	var was: Array = []
	for b_any in bitizens.all:
		var b: BitizenInfo = b_any
		was.append([b, _row_to_uid(b.home_floor), _row_to_uid(b.work_floor), 
			_row_to_uid(int(_where.get(b, BitizenInfo.NONE)))])










	var lift_uids: = {}
	if _lift != null and is_instance_valid(_lift):
		for r in _rows():
			var fi_l: int = floor_at_row(r)
			if fi_l >= 0:
				lift_uids[r] = _row_to_uid(fi_l)


	var order: Array = []
	for i in range((_save.built as Array).size() - 1, -1, -1):
		var d: Dictionary = _floor_data(str(_save.built[i]))
		if d.is_empty() or int(d.get("type", 0)) == 4:
			continue
		order.append(str(_save.built[i]))
	var rows: Array = []
	var by_uid: = {}
	for i in _floors.size():
		var uid: = str(_floors[i]["uid"])
		if order.has(uid):
			rows.append(i)
			by_uid[uid] = _floors[i]






	var present: Array = []
	for uid_any in order:
		if by_uid.has(str(uid_any)):
			present.append(str(uid_any))
	order = present
	if rows.size() != order.size():
		return

	var pitch: float = (FLOOR_H + GAP) * SCALE
	for k in rows.size():
		var f: Dictionary = by_uid[str(order[k])]
		var to_row: int = rows[k]
		var from_row: int = _floors.find(f)
		if from_row != to_row:
			_shift_floor(f, float(to_row - from_row) * pitch)
	for k in rows.size():
		_floors[rows[k]] = by_uid[str(order[k])]

















	var holders_was: = {}
	for k in rows.size():
		var fh: Dictionary = by_uid[str(order[k])]
		holders_was[rows[k]] = fh["holder"]
	for row_h in holders_was:
		_floor_holders[row_h] = holders_was[row_h]




	for rec_any in was:
		var rec: Array = rec_any
		var who: BitizenInfo = rec[0]
		who.home_floor = _uid_to_row(str(rec[1]))
		who.work_floor = _uid_to_row(str(rec[2]))




		var stand_row: = _uid_to_row(str(rec[3]))
		if stand_row != BitizenInfo.NONE:
			_where[who] = stand_row
		else:
			_where.erase(who)
	bitizens.rebuild()



	if _lift != null and is_instance_valid(_lift) and not lift_uids.is_empty():
		_lift.remap_rows( func(old_row: int) -> int:
			var uid_l: String = str(lift_uids.get(old_row, ""))
			if uid_l == "":
				return old_row
			return _row_for_floor(_uid_to_row(uid_l)))








	_replace_hunt_target()
	_dirty = true




func _shift_floor(f: Dictionary, dy: float) -> void :
	(f["holder"] as Node2D).position.y += dy
	f["top"] = float(f["top"]) + dy
	var h: Dictionary = f["header"]
	for k in h.keys():
		var v: Variant = h[k]
		if v is Node2D and is_instance_valid(v):
			(v as Node2D).position.y += dy
		elif v is Array:
			for m_any in (v as Array):
				if m_any is Node2D and is_instance_valid(m_any):
					(m_any as Node2D).position.y += dy
	if h.has("y"):
		h["y"] = float(h["y"]) + dy































func move_floor(from_i: int, to_i: int, free: = false) -> bool:
	return move_unit(unit_of_floor(from_i), unit_of_floor(to_i), free)




func move_unit(from_i: int, to_i: int, free: = false) -> bool:
	if from_i == to_i or not can_move_unit(from_i) or not can_move_unit(to_i):
		return false
	var cost: = 0 if free else int(_const("moveFloorCostBux", 1.0))
	if bux < cost:
		short_bux()
		return false
	bux -= cost
	if not _reorder_level(from_i, to_i):
		bux += cost
		return false
	mission_event("moveLevels")


	Sound.play("moveFloor" if to_i < from_i else "moveFloorDown")
	return true















func _reorder_level(from_m: int, to_m: int) -> bool:
	if from_m == to_m or not can_move_unit(from_m) or not can_move_unit(to_m):
		return false
	var units: = movable_units()



	var slots: Array = []
	var order_uids: Array = []
	for i in (_save.built as Array).size():
		var d: Dictionary = _floor_data(str(_save.built[i]))
		if d.is_empty() or int(d.get("type", 0)) == 4:
			continue
		slots.append(i)
		order_uids.append(str(_save.built[i]))














	var sited: Array = []
	for m in units.size():
		var u: Dictionary = units[m]
		if str(u["kind"]) != "site":
			continue
		var st: Dictionary = _sites[int(u["i"])]["site"]
		sited.append({"si": int(u["i"]), "ord": m, 
			"pos": clampi(_site_pos(st), 0, order_uids.size())})
	sited.sort_custom( func(x: Dictionary, y: Dictionary) -> bool:
		if int(x["pos"]) != int(y["pos"]):
			return int(x["pos"]) < int(y["pos"])
		return int(x["ord"]) > int(y["ord"]))

	var merged: Array = []
	var k_s: = 0
	for k in order_uids.size():
		while k_s < sited.size() and int(sited[k_s]["pos"]) <= k:
			merged.append({"kind": "site", "si": int(sited[k_s]["si"])})
			k_s += 1
		merged.append({"kind": "floor", "uid": str(order_uids[k])})
	while k_s < sited.size():
		merged.append({"kind": "site", "si": int(sited[k_s]["si"])})
		k_s += 1



	var where: = func(m: int) -> int:
		var u: Dictionary = units[m]
		for j in merged.size():
			var t: Dictionary = merged[j]
			if str(u["kind"]) == "site":
				if str(t["kind"]) == "site" and int(t["si"]) == int(u["i"]):
					return j
			elif str(t["kind"]) == "floor"\
			and str(t["uid"]) == str(_floors[int(u["i"])]["uid"]):
				return j
		return -1
	var a: int = where.call(from_m)
	var b: int = where.call(to_m)
	if a < 0 or b < 0:
		return false
	var tok: Dictionary = merged[a]
	merged.remove_at(a)
	merged.insert(b, tok)




	var floor_uids: Array = []
	var site_pos: = {}
	var below: = 0
	var touched_site: = str(tok["kind"]) == "site"
	for t_any in merged:
		var t: Dictionary = t_any
		if str(t["kind"]) == "floor":
			floor_uids.append(str(t["uid"]))
			below += 1
		else:
			site_pos[int(t["si"])] = below
	if floor_uids.size() != slots.size():
		return false
	for k in slots.size():
		_save.built[slots[k]] = floor_uids[k]
	for si_any in site_pos:

		(_sites[int(si_any)]["site"] as Dictionary)["pos"] = int(site_pos[si_any])














	var lift_uids: = {}
	if _lift != null and is_instance_valid(_lift):
		for r in _rows():
			var fi_l: int = floor_at_row(r)
			if fi_l >= 0:
				lift_uids[r] = _row_to_uid(fi_l)

	_dirty = true
	_write_save()
	if touched_site or not site_pos.is_empty():







		_rebuild_column()







		if _lift != null and is_instance_valid(_lift) and not lift_uids.is_empty():
			_lift.remap_rows( func(old_row: int) -> int:
				var uid_l: String = str(lift_uids.get(old_row, ""))
				if uid_l == "":
					return old_row
				return _row_for_floor(_uid_to_row(uid_l)))
	else:
		_reorder_floors()
	return true






const VIP_LOBBY_MAX: = 5









func hire_vip_cost() -> int:
	return int(_const("hurryVIPCostBux", 4.0)) + (_save.vips as Array).size()
















func buy_vip(kind: int, cost: int, wheel: = true) -> bool:
	if bux < cost or (_save.vips as Array).size() >= VIP_LOBBY_MAX:
		return false
	var got: = kind if kind > 0 else Vip.random_kind()
	if not bank_vip(got):
		return false
	bux -= cost
	_dirty = true




	if kind <= 0 and wheel:
		show_vip_roulette(got)
	return true













func store_vip_bought(kind: int) -> void :
	_close_all_modals()
	_hub_stack.clear()
	_open_vip_lobby()
	if kind <= 0 and not (_save.vips as Array).is_empty():
		show_vip_roulette(int((_save.vips as Array).back()))













func store_character_arrives(seed_u: int) -> void :
	if seed_u > 0 and _lift != null and is_instance_valid(_lift):
		var wants: Array = []
		for r in _rows():
			if level_of_row(r) >= 2:
				wants.append(r)
		if not wants.is_empty():
			_lift.arrive(wants[randi() % wants.size()], true, 0, seed_u)
	var a: = _arrivals_floor_row()
	if a >= 0:
		_scroll_toward(_camera_aim_for(float(_floors[a]["top"])))




func show_vip_roulette(kind: int) -> bool:
	if _roulette != null and is_instance_valid(_roulette):
		return false
	var v: = VipRoulette.new()
	if not v.open(self, kind):
		v.queue_free()
		return false
	_roulette = v
	v.closed.connect( func() -> void : _roulette = null)
	return true


var _roulette: VipRoulette



func bank_vip(kind: int) -> bool:
	if kind <= 0 or not Vip.NAMES.has(kind):
		return false
	if (_save.vips as Array).size() >= VIP_LOBBY_MAX:
		return false
	(_save.vips as Array).append(kind)
	_dirty = true


	_restaff(_arrivals_floor_row())
	return true




func _arrivals_floor_row() -> int:
	for i in _floors.size():
		if str((_floors[i]["logic"] as Object).floor_uid) == str(LOBBY["uid"]):
			return i
	return -1




func summon_vip(i: int) -> bool:
	var held: Array = _save.vips
	if i < 0 or i >= held.size() or _lift == null:
		return false






	var busy: bool = _lift.busy() or not _lift.stopped()
	if not _lift.summon(_arrivals_row(), int(held[i])):
		return false
	if not busy:
		_lift.open_controls(true)
	held.remove_at(i)
	_dirty = true

	_restaff(_arrivals_floor_row())
	return true



func _has_imperial_floor() -> bool:
	for f in _floors:
		if f["logic"].is_imperial():
			return true
	return false




func owned_fids() -> Dictionary:
	var out: = {}
	for f in _floors:
		out[BuildRules.fid_of(str(f["uid"]))] = true
	return out























func assignment_status(slot: int) -> int:
	var row: = assignment_in(slot)
	if row.is_empty():
		return -1
	if ImpAssign.has_all_reqs(row, crafting_qty):
		return 2
	for req_any in ImpAssign.reqs_of(row):
		var req: Dictionary = req_any
		var fid: = int(req.get("floorId", 0))
		var prod: = int(req.get("prodId", 0))
		if int(req.get("qty", 0)) <= 0:
			continue
		if crafting_qty(fid, prod) > 0:
			return 1
		for f in _floors:
			var lg = f["logic"]
			if not lg.is_imperial() or BuildRules.fid_of(str(lg.floor_uid)) != fid:
				continue
			if prod < (lg.slots as Array).size()\
			and lg.slots[prod]["state"] == lg.State.DELIVERING:
				return 1
	return 0


func crafting_qty(fid: int, slot: int) -> int:
	return int((_save.crafting as Dictionary).get("%d:%d" % [fid, slot], 0))


func _add_crafting(fid: int, slot: int, n: int) -> void :
	var key: = "%d:%d" % [fid, slot]
	(_save.crafting as Dictionary)[key] = maxi(0, crafting_qty(fid, slot) + n)
	_dirty = true




func consume_reqs(row: Dictionary) -> bool:
	if not ImpAssign.has_all_reqs(row, crafting_qty):
		return false
	for r_any in ImpAssign.reqs_of(row):
		var r: Dictionary = r_any
		_add_crafting(int(r.get("floorId", -1)), int(r.get("prodId", 0)), 
			- int(r.get("qty", 0)))
	_dirty = true
	return true











func current_assignment(slot: = 0) -> Dictionary:
	var row: = assignment_in(slot)
	if slot == 0:
		_assignment = row
	return row



func assignment_slots() -> int:
	return ImpAssign.slots_open(self, level_count())



func assignment_slot_ready(slot: int) -> bool:
	if not ImpAssign.slot_unlocked(self, slot, level_count()):
		return false
	var ready: Array = _save.assign_ready
	if slot < 0 or slot >= ready.size():
		return false
	return Time.get_unix_time_from_system() >= float(ready[slot])



func assignment_slot_wait(slot: int) -> float:
	var ready: Array = _save.assign_ready
	if slot < 0 or slot >= ready.size():
		return 0.0
	return maxf(0.0, float(ready[slot]) - Time.get_unix_time_from_system())





func assignment_held(slot: int) -> Dictionary:
	var held: Array = _save.assignments
	if slot < 0 or slot >= held.size():
		return {}
	var uid: = str(held[slot])
	if uid == "":
		return {}


	if slot == 0 and not _assignment.is_empty() and ImpAssign.uid_of(_assignment) == uid:
		return _assignment
	return ImpAssign.row_by_uid(uid)















func validate_assignments() -> int:
	var held: Array = _save.assignments
	var seen: = {}
	var cleared: = 0
	for i in held.size():
		var row: = assignment_held(i)
		if row.is_empty():
			continue
		var g: = int(row.get("giver", -1))
		if seen.has(g):
			held[i] = ""
			if i == 0:
				_save.assignment = ""
				_assignment = {}
			cleared += 1
			_dirty = true
		else:
			seen[g] = true
	return cleared






func assignment_in(slot: int) -> Dictionary:
	if not ImpAssign.slot_unlocked(self, slot, level_count()):
		return {}
	var held: Array = _save.assignments
	var uid: String = str(held[slot]) if slot < held.size() else ""
	if uid != "":


		return assignment_held(slot)
	if not assignment_slot_ready(slot):
		return {}





	var active: Array = []
	for i in held.size():
		if i != slot:
			var other: = assignment_held(i)
			if not other.is_empty():
				active.append(other)
	var row: = ImpAssign.next_assignment(level_count(), owned_fids(), 
		_save.assignments_done, null, active)
	var dealt: String = ImpAssign.uid_of(row)
	held[slot] = dealt
	if slot == 0:
		_save.assignment = str(held[0])
















	if dealt != "" and (_assign_view == null or not is_instance_valid(_assign_view)):
		_save.assign_note = true
	_dirty = true
	return row



func deliver_assignment(slot: = 0) -> Dictionary:
	var row: = assignment_in(slot)
	if row.is_empty() or not consume_reqs(row):
		return {}
	var paid: = ImpAssign.rewards_of(row)


















	paid["to_cargo"] = 0
	for rw_any in (row.get("reward", []) as Array):
		var rw: Dictionary = rw_any
		match Reward.kind_of(rw):
			Reward.Kind.COINS:
				_earn(Reward.qty_of(rw))
			Reward.Kind.BUX:
				bux += Reward.qty_of(rw)
			_:
				deliver_to_cargo(rw)
				paid["to_cargo"] = int(paid["to_cargo"]) + 1
	_dirty = true
	var uid: = ImpAssign.uid_of(row)
	if uid != "" and not _save.assignments_done.has(uid):
		_save.assignments_done.append(uid)


	Achievements.check_crafting(self)
	_next_assignment(slot)
	return paid



func skip_assignment(slot: = 0) -> bool:
	var row: = assignment_in(slot)
	var cost: = int(row.get("skip", 0))
	if row.is_empty() or bux < cost:
		return false
	bux -= cost
	_next_assignment(slot)
	return true




func _next_assignment(slot: = 0) -> void :
	var held: Array = _save.assignments
	if slot >= 0 and slot < held.size():
		held[slot] = ""
	var mins: = ImpAssign.slot_delay_minutes(self, slot)
	var ready: Array = _save.assign_ready
	if slot >= 0 and slot < ready.size():




		ready[slot] = Time.get_unix_time_from_system()\
		+ float(mins) * 60.0 / FloorLogic.TIME_SCALE
	if slot == 0:
		_save.assignment = ""
	_assignment = {}
	_dirty = true



func elevator_tiers() -> Array:
	if _elev_tiers.is_empty():
		var t = JSON.parse_string(FileAccess.get_file_as_string("res://data/Elevators.json"))
		_elev_tiers = t if t is Array else []
	return _elev_tiers




func elevator_speed() -> float:
	var tiers: = elevator_tiers()
	if elevator_tier < 0 or elevator_tier >= tiers.size():
		return ELEVATOR_SCRIPT.SPEED_FLOORS_PER_SEC



	var raw: float = float((tiers[elevator_tier] as Dictionary).get("elevSpeed", 
		ELEVATOR_SCRIPT.BASE_ELEV_SPEED))
	return raw * ELEVATOR_SCRIPT.SPEED_FLOORS_PER_SEC / ELEVATOR_SCRIPT.BASE_ELEV_SPEED



func buy_elevator(tier: int) -> bool:
	var tiers: = elevator_tiers()
	if tier <= elevator_tier or tier >= tiers.size():
		return false
	var cost: = int((tiers[tier] as Dictionary).get("buxCost", 0))
	if bux < cost:
		short_bux()
		return false
	bux -= cost
	elevator_tier = tier
	if _lift != null:
		_lift.speed = elevator_speed()


		_lift.set_car(tier)
	_dirty = true
	return true














func has_loc(key: String) -> bool:
	if _strings.is_empty():
		var s: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/loc_en.json"))
		_strings = s if s is Dictionary else {}
	return _strings.has(key)


















































func short_bux() -> void :
	tell(loc("kDontHaveEnoughBuxTitle", "Imperial Bux"), 
		loc("kDontHaveEnoughBux", "You do not have enough Imperial Bux for that."))


func afford_coins(price: int, then: Callable) -> void :
	if coins >= price:
		then.call()
		return
	var short: int = price - coins
	var rate: float = maxf(1.0, _const("upsellBuxToCoinsConversion", 1000.0))
	var cost: int = int(ceil(float(short) / rate))
	if bux < cost:
		tell(loc("kNotEnoughCoinsToBuildFloorTitle", "Not Enough Credits"), 
			loc("kDontHaveEnoughCoins", "You do not have enough Credits for that."))
		return
	var body: String = loc("kDontHaveEnoughCoinsConvert?", 
		"An additional %1$d credits is needed. Do you want to spend %2$d Bux to make up the difference?").replace("%1$d", str(short)).replace("%2$d", str(cost))
	ask("kNotEnoughCoinsToBuildFloorTitle", "Not Enough Credits", body, 
		func() -> void :



			if bux < cost:
				return
			bux -= cost
			coins += short
			_dirty = true
			then.call())




func ask(title_key: String, title_fb: String, body: String, then: Callable, 
		now: = Callable()) -> void :
	var d: ConfirmDialog = preload("res://confirm_dialog.gd").new()
	var pair: Array = loc("kno,yes", "NO,YES").split(",")
	d.yes_now = now
	d.confirmed.connect(then)
	d.declined.connect( func() -> void : pass)





	d.open(self, loc(title_key, title_fb), ConfirmDialog.wrap_body(body, self), 
		str(pair[1]).to_upper() if pair.size() > 1 else "YES", 
		str(pair[0]).to_upper() if pair.size() > 0 else "NO")








func tell(title: String, body: String, art: Node2D = null, 
		art_size: = Vector2.ZERO) -> void :
	var d: ConfirmDialog = preload("res://confirm_dialog.gd").new()
	var pair: Array = loc("k,continue", ",CONTINUE").split(",")
	if art != null and is_instance_valid(art):
		d.with_art(art, art_size)
	d.confirmed.connect( func() -> void : pass)
	d.declined.connect( func() -> void : pass)
	d.open(self, title, ConfirmDialog.wrap_body(body, self), 
		str(pair[1]).to_upper() if pair.size() > 1 else "CONTINUE", 
		str(pair[0]).to_upper() if pair.size() > 0 else "")


func loc(key: String, fallback: = "") -> String:
	if _strings.is_empty():
		var t: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/loc_en.json"))
		_strings = t if t is Dictionary else {}
	return str(_strings.get(key, fallback))





func _const_list(key: String, fallback: Array) -> Array:
	if _constants.is_empty():
		_const("", 0.0)
	var v: Variant = _constants.get(key, null)
	return v if v is Array else fallback


func _const(key: String, fallback: float) -> float:
	if _constants.is_empty():

		var t = JSON.parse_string(FileAccess.get_file_as_string("res://data/Constants.json"))
		if t is Array and not (t as Array).is_empty():
			t = t[0]
		_constants = t if t is Dictionary else {}
	return float(_constants.get(key, fallback))













func site_hurry_cost(idx: int) -> int:
	if idx < 0 or idx >= (_save.building as Array).size():
		return 0
	var left: float = maxf(0.0, float((_save.building[idx] as Dictionary).get("ends_at", 0.0))
		- Time.get_unix_time_from_system()) * FloorLogic.TIME_SCALE
	return maxi(1, int(ceil(left / (FloorLogic.BUX_MINUTE_WORTH * 60.0))))










func hurry_site(idx: int, quoted: = -1) -> bool:
	var cost: int = quoted if quoted >= 0 else site_hurry_cost(idx)
	if idx < 0 or idx >= (_save.building as Array).size() or cost <= 0 or bux < cost:
		return false

	if site_hurry_cost(idx) <= 0:
		return false
	bux -= cost





	_tut_event("BUILD_HURRIED")
	(_save.building[idx] as Dictionary)["ends_at"] = Time.get_unix_time_from_system() - 1.0
	_dirty = true
	_tick_construction()
	return true


func _tick_construction() -> void :







	if _relayout_pending and relayout_on_change and not _row_bound_open():
		_rebuild_column()
	var now: = Time.get_unix_time_from_system()









	if tutorial != null and tutorial.active() and tutorial.flag("shouldFloorsComplete", 1) == 0:
		return
	for site in _save.building:
		if now >= float((site as Dictionary).get("ends_at", 0.0)):
			_finish_build()
			return

	for row in _sites:
		var left: float = maxf(0.0, float(row["site"].get("ends_at", 0.0)) - now)
		_set_state(row["header"], 
			FloorLogic.duration_text(left * FloorLogic.TIME_SCALE / 60.0), STATE_ARRIVING)
		_update_site_badge(row, left)
	_refresh_lot()





















func _update_site_badge(row: Dictionary, secs_left: float) -> void :
	var site: Dictionary = row["site"]


	if float(site.get("total", 0.0)) <= 0.0:
		site["total"] = maxf(secs_left, 1.0)
		_dirty = true





















	_set_floor_badge(row, "construction_icon", 
		1.0 - secs_left / maxf(1.0, float(site["total"])), 
		BADGE_BAR_INK if not _site_is_imperial(row) else Color8(210, 0, 0))




func _scroll_min() -> float:
	var content: float = 120.0 + _scrollable_rows() * (FLOOR_H + GAP) * SCALE

	return minf(0.0, game_h() - content - 120.0 - BOTTOM_PAD * SCALE)










func _scrollable_rows() -> int:
	if special_floors_unlocked():
		return _rows()
	return mini(_rows(), _arrivals_row() + 1)


func _scroll_max() -> float:
	return game_h() * 0.5 - (120.0 - HEADER_H * SCALE)














func _set_scroll(v: float) -> void :
	_scroll = v
	_place_world()








func _track_fling(delta: float) -> void :
	if not _dragging or delta <= 0.0:
		return
	_fling = lerpf(_fling, _drag_dy / delta, FLING_SMOOTHING)
	_drag_dy = 0.0



func _coast_scroll(delta: float) -> void :
	if _dragging or _fling == 0.0:
		return



	if _scroll < _scroll_min() or _scroll > _scroll_max():
		_fling = 0.0
		return
	_scroll += _fling * delta
	_place_world()
	_fling *= exp( - FLING_FRICTION * delta)
	if absf(_fling) < FLING_STOP:
		_fling = 0.0




func _settle_scroll(delta: float) -> void :
	if _dragging:
		return
	var legal: float = clampf(_scroll, _scroll_min(), _scroll_max())
	if is_equal_approx(legal, _scroll):
		return
	var next: float = lerpf(_scroll, legal, 1.0 - exp( - SETTLE_RATE * delta))
	if absf(legal - next) < 0.5:
		next = legal
	_scroll = next
	_place_world()


















func _follow_target() -> float:
	if _lift == null:
		return _scroll_min()
	return _frame_car_foot(_lift.position.y + _lift.car_bottom_y())




func _follow_target_at(row: float) -> float:
	if _lift == null:
		return _scroll_min()
	return _frame_car_foot(_lift.position.y + _lift.car_bottom_y_at(row))





func _frame_car_foot(car_foot: float) -> float:
	return game_h() - LIFT_BOTTOM_MARGIN * SCALE - car_foot


func _follow_lift(delta: float) -> void :





	var want: float = _follow_target()
	var k: float = 1.0 - pow(1.0 - FOLLOW_EASE_PER_FRAME, ELEVATOR_SCRIPT.ORIGINAL_FPS * delta)
	_scroll = lerpf(_scroll, want, k)
	if absf(want - _scroll) < FOLLOW_SNAP * SCALE / UI_ART_RATIO:
		_scroll = want
	_place_world()


















func _input(e: InputEvent) -> void :
	if e is InputEventMouseButton or e is InputEventScreenTouch or e is InputEventKey:
		Sound.on_user_gesture()


func _gui_input(e: InputEvent) -> void :










	if ScrollList.is_wheel(e):
		if (e as InputEventMouseButton).pressed:
			var up: bool = (e as InputEventMouseButton).button_index == MOUSE_BUTTON_WHEEL_UP
			_fling = 0.0
			_set_scroll(_scroll + (WHEEL_STEP if up else - WHEEL_STEP))
		return

	if e is InputEventScreenTouch:
		_touching = e.pressed

	if e is InputEventScreenDrag or (e is InputEventMouseMotion and _dragging and not _touching):
		_set_scroll(_scroll + e.relative.y)
		_drag_dy += e.relative.y
	elif e is InputEventScreenTouch or e is InputEventMouseButton:
		_dragging = e.pressed
		if e.pressed:

			_fling = 0.0
			_drag_dy = 0.0
			_press_at = e.position
		elif e.position.distance_to(_press_at) < TAP_SLOP:







































			if e is InputEventMouseButton and e.device == InputEvent.DEVICE_ID_EMULATION:
				return
			var now_ms: = Time.get_ticks_msec()
			if now_ms - _last_tap_ms < TAP_DEDUP_MS\
			and e.position.distance_to(_last_tap_at) < TAP_SLOP:
				return
			_last_tap_ms = now_ms
			_last_tap_at = e.position
			_tap(e.position)







func _collect_ready(lg, row: int) -> bool:
	for i in (lg.slots as Array).size():
		if lg.slots[i]["state"] == lg.State.READY:
			if lg.collect(i):







				Sound.play("collectCraftedItem" if lg.is_imperial() else "floorStocked")
				return true
	return false











const JUMP_AT_END_SLOP: = NOTE_SCROLL_SNAP




func jump_mode() -> float:
	return Settings.experimental(Settings.EXP_JUMP_TO)












































const JUMP_STRIP_H: = 112.0



const JUMP_STRIP_RECOVERED_H: = 40.0













































func jump_strip() -> Rect2:
	if _save != null and _save.read_only:
		return Rect2()
	return Rect2(world_x, world_y, stage_width(), JUMP_STRIP_H * ui_u())



























func jump_anchors() -> Array:
	return dedupe_anchors(_scroll_min(), _follow_target_at(float(_arrivals_row())), _scroll_max())










static func dedupe_anchors(bottom: float, arrivals: float, top: float) -> Array:
	var out: Array = [bottom]
	for v: float in [clampf(arrivals, bottom, top), top]:
		if absf(v - float(out[out.size() - 1])) > JUMP_AT_END_SLOP:
			out.append(v)
	return out














func row_world_top(row: float) -> float:
	return 120.0 + row * (FLOOR_H + GAP) * SCALE











































func jump_overshoot(anchor: float) -> float:
	if is_equal_approx(anchor, _scroll_max()):
		return _camera_aim_for(row_world_top(-1.0))
	if is_equal_approx(anchor, _scroll_min()):
		return _camera_aim_for(row_world_top(float(_scrollable_rows())))
	return anchor





















func _tap_jump(pos: Vector2) -> bool:
	var strip: Rect2 = jump_strip()
	if not strip.has_point(pos):
		return false




	if is_equal_approx(jump_mode(), Settings.JUMP_LEGACY):
		_scroll_past(jump_overshoot(_scroll_max()))
		return true











	var up: bool = pos.x >= strip.position.x + strip.size.x * 0.5
	var anchors: Array = jump_anchors()
	var want: = INF
	if up:
		for a: float in anchors:
			if a > _scroll + JUMP_AT_END_SLOP:
				want = a
				break
	else:
		for i in range(anchors.size() - 1, -1, -1):
			var a: float = float(anchors[i])
			if a < _scroll - JUMP_AT_END_SLOP:
				want = a
				break





	if want == INF:
		return true
	_scroll_past(jump_overshoot(want))
	return true




func _tap(pos: Vector2) -> void :







	if _lift != null and is_instance_valid(_lift):
		_lift.tapped_elsewhere()










	if _tap_hunt(pos):
		return










	if pos.x < world_x or pos.x > world_x + stage_width():
		return




	if _tap_jump(pos):
		return





	var y: float = pos.y - float($World.position.y)



	for si2 in _sites.size():
		var st: float = float(_sites[si2]["top"])
		if y >= st and y <= st + FLOOR_H * SCALE:



			if not _tut_floor_tap(level_of_site(si2)):
				return
			var at: int = int(_sites[si2]["at"])
			var cost: int = site_hurry_cost(at)
			if cost <= 0 or bux < cost:
				return
			ask("kHurryUp", "Hurry Up!", 
				loc("kHurryFloorConst?", 
					"Hurry construction of this level at a cost of %d Imperial Bux?") % cost, 
				func() -> void : hurry_site(at, cost))
			return

	for row in _floors.size():
		var f: Dictionary = _floors[row]
		var top: float = f["top"]
		if y >= top and y <= top + FLOOR_H * SCALE:
			if not _tut_floor_tap(level_of_floor(row)):
				return
			var lg = f["logic"]




			if lg.is_residential():
				_open_residence(lg, row)
				return
			if lg.products.is_empty():
				_open_vip_lobby()
				return




			if _collect_ready(lg, row):
				return
			_open_stocking(lg, row)
			return




	for si in _specials.size():
		var sp_top: float = (_specials[si]["holder"] as Node2D).position.y
		if y >= sp_top and y <= sp_top + FLOOR_H * SCALE:








			if not special_floors_unlocked():
				_notice(loc("kLockedFloorTitle", "Access Denied"), 
					loc(LOCKED_BODY[si], "Build an Imperial floor to unlock this."))
				return
			match str(SPECIAL_FLOORS[si]["name"]):
				"ASSIGNMENTS":
					_open_assignment()









				"CARGO BAY":
					Sound.music_special(Sound.Special.IMPERIAL)
					_open_cargo_bay()





					if not _save.seen_cargo_help:
						_save.seen_cargo_help = true
						_dirty = true
						open_help("CargoBay")

















				"SALVAGE DROIDS":
					Sound.music_special(Sound.Special.IMPERIAL)
					_open_droids()
			return

























func _check_birthdays(on: Dictionary = {}) -> void :
	var now: Dictionary = on if not on.is_empty() else Time.get_datetime_dict_from_system()
	var stamp: = Rand48.date_stamp(now)




	_welcome_birthdays.clear()
	if stamp <= int(_save.last_bday_check):
		return
	_save.last_bday_check = stamp
	_dirty = true
	var reward: = int(_const("bitizenBirthdayBuxReward", 1.0))
	var paid: = 0
	_welcome_birthdays.clear()
	_welcome_birthday_bux = reward
	for who_any in bitizens.all:
		var who: BitizenInfo = who_any
		if who.home_floor == BitizenInfo.NONE:
			continue
		if not Rand48.is_birthday(who.seed_value, now):
			continue
		paid += reward
		_welcome_birthdays.append(who.full_name())


		holonet_post(Holonet.BIRTHDAY, "", who)
	if paid > 0:
		bux += paid
		_save.bux = bux











func _build_column(resume: bool) -> void :




	if (_save.built as Array).is_empty():





		_save.built = _tutorial_seed() if int(_save.tutorial_step) == 0 else _seed_floors()
		_dirty = true







	var picked: Array = []
	var imperial: Array = []
	for i in range((_save.built as Array).size() - 1, -1, -1):
		var d: Dictionary = _floor_data(str(_save.built[i]))
		if d.is_empty():
			continue
		if int(d.get("type", 0)) == 4:
			imperial.push_front(d)
		else:
			picked.append(d)


































	var top_sites: Array = []
	var imp_sites: Array = []
	for i in (_save.building as Array).size():
		var st: Dictionary = _save.building[i]



		var entry: = {"site": st, "at": i}
		if int(st.get("type", -1)) == 4:
			imp_sites.append(entry)
		else:



			top_sites.push_front(entry)







	var merged: Array = _merge_stack(picked, top_sites)
	for i in merged.size():
		var u: Dictionary = merged[i]
		if str(u["kind"]) == "site":
			var e: Dictionary = u["e"]
			_add_site(e["site"], i, int(e["at"]))
		else:
			_add_floor(u["d"] as Dictionary, i)







	_add_floor(LOBBY.duplicate(true), top_sites.size() + picked.size())











	_top = preload("res://tower_top.gd").new()
	if _top.load_scene(TowerTop.scene_for(self)):
		_top.scale = Vector2(SCALE, SCALE)
		_top.position = Vector2((ROW_W - _top.size.x) * 0.5 * SCALE, 
			(120.0 - HEADER_H * SCALE) - (_top.size.y + TOP_NUDGE) * SCALE)
		$World.add_child(_top)

	_set_popularities()






	_add_special_floors(top_sites.size() + picked.size() + 1)





	var below: int = top_sites.size() + picked.size() + 1 + _specials.size()
	for i in imperial.size():
		_add_floor(imperial[i], below + i)




	for i in imp_sites.size():
		_add_site(imp_sites[i]["site"], below + imperial.size() + i, int(imp_sites[i]["at"]))












	if bitizens.load_array(_save.bitizens, _uid_to_row) > 0:
		_dirty = true
	_validate_placements()
	_roll_placements()




	_apply_kept_placements()









	for row in _floors.size():
		_restaff(row)



	if resume:
		_resume_from_time_away()



	if _web_lifecycle_cb == null:
		_bind_web_lifecycle()

	_build_row_map()


	if _starfield == null or not is_instance_valid(_starfield):
		_add_star_background()
	_add_shafts()



	var bot: Node2D = preload("res://tower_top.gd").new()
	if bot.load_scene("tower_bottom"):
		bot.scale = Vector2(SCALE, SCALE)
		bot.position = Vector2((ROW_W - bot.size.x) * 0.5 * SCALE, _bottom_scene_y())






		bot.z_index = BOTTOM_SCENE_Z
		$World.add_child(bot)
