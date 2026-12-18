extends CanvasLayer
class_name ColEventView



































































signal closed


const POPUP: = Vector2(640, 538)
const EVENT_BG: = Vector2(618, 138)
const BG: = Vector2(160, 177)


const TITLE_BOX: = Rect2(15, 95, 590, 36)
const TITLE_SC: = 3.0

const TITLE_INK: = Color8(255, 222, 31)
const DESC_BOX: = Rect2(15, 15, 590, 75)
const DESC_SC: = 2.0

const BANNER_INSET: = 35.0

const BANNER_CLEAR: = 1.1


const HELP_BOX: = Rect2(120, 420, 400, 90)
const HELP_SC: = 3.0
const TIMER_BOX: = Rect2(120, 380, 400, 36)
const TIMER_SC: = 2.0
const DONE_BOX: = Rect2(60, 50, 520, 330)
const DONE_SC: = 2.0
const BAR_AT: = Vector2(80, 210)
const BAR: = Vector2(372, 103)

const FILL_AT: = Vector2(4, 20)
const FILL: = Vector2(352, 62)

const COUNT_BOX: = Rect2(8, 21, 345, 60)
const COUNT_SC: = 2.0
const REWARD: = Vector2(170, 133)

const REWARD_OFF: = Vector2(-15.0, -15.0)

const ICON_OFF: = Vector2(-50.0, -10.0)
const NEXT_BOX: = Rect2(50, 50, 200, 95)
const NEXT_SC: = 2.0
const NEXT_PLATE: = Vector2(106, 84)
const INFO: = Vector2(78, 76)






const COLLECT_BOX: = Rect2(437, 330, 170, 35)
const COLLECT_SC: = 3.0
const COLLECT_INK: = Color8(254, 247, 23)

const INFO_AT: = Vector2(POPUP.x - 34.0, 515.0)

var _tower: Node = null
var _root: Control = null
var _uid: = ""
var _u: = 1.0

var _k: = 1.0


func _frame(name: String) -> Texture2D:
	return load("res://assets/ui/coleventlayer/%s.png" % name) as Texture2D


func _put(parent: Node, tex: Texture2D, at: Vector2, k: float) -> Sprite2D:
	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.scale = Vector2(k, k)
	sp.position = (at * k).round()
	parent.add_child(sp)
	return sp


func open(tower: Node, uid: String) -> void :
	_tower = tower
	_uid = uid
	_u = tower.ui_u()
	layer = 27
	tower.add_child(self)



	var vp: Vector2 = tower.ui_vp()
	var bg_root: = Control.new()
	tower.fit_screen_bg(bg_root)
	add_child(bg_root)
	_root = Control.new()
	_root.size = vp
	_root.position = tower.ui_origin()
	add_child(_root)
	_build(vp)


func _build(vp: Vector2) -> void :





	var bk: float = vp.y / BG.y
	var bg: = _frame("bg")
	if bg != null:
		var sp: = _put(_root, bg, Vector2.ZERO, bk)
		sp.position = Vector2(roundf((vp.x - BG.x * bk) * 0.5), 0)










	var inset: float = BANNER_INSET * bk

	var bar_h: float = _menu_bar_height()






	var band_top: float = inset + EVENT_BG.y * BANNER_CLEAR
	var band: float = maxf(1.0, vp.y - bar_h - band_top)
	_k = minf(vp.x / POPUP.x, band / POPUP.y)

	var banner: = _frame("event_bg")
	var bnode: = Node2D.new()
	bnode.position = Vector2(roundf((vp.x - EVENT_BG.x * _k) * 0.5), roundf(inset))
	_root.add_child(bnode)
	if banner != null:
		_put(bnode, banner, Vector2.ZERO, _k)
	var ev: Dictionary = GameEvent.get_event(_uid)
	TextBox.boxed(_tower, bnode, TITLE_BOX, 
		_tower.loc(str(ev.get("title_key", "kCollectionEvent_001_title")), "Service to the Empire"), 
		TITLE_INK, TITLE_SC, _k, EVENT_BG.y)
	TextBox.boxed(_tower, bnode, DESC_BOX, 
		_tower.loc(str(ev.get("desc_key", "kCollectionEvent_001_desc")), ""), 
		Color.WHITE, DESC_SC, _k, EVENT_BG.y)


	var pnode: = Node2D.new()
	pnode.position = Vector2(roundf((vp.x - POPUP.x * _k) * 0.5), 
		roundf(band_top + (band - POPUP.y * _k) * 0.5))
	_root.add_child(pnode)
	var popup: = _frame("popup")
	if popup != null:
		_put(pnode, popup, Vector2.ZERO, _k)
	_build_popup(pnode, ev)



func _build_popup(pnode: Node2D, ev: Dictionary) -> void :
	TextBox.boxed(_tower, pnode, HELP_BOX, 
		_tower.loc(str(ev.get("help_key", "kCollectionEvent_001_help")), 
			"Assemble resources to collect Imperial Service Medals"), 
		Color.WHITE, HELP_SC, _k, POPUP.y)
	var days: = _days_left()
	if days >= 0:

		TextBox.boxed(_tower, pnode, TIMER_BOX, 
			_tower.loc("kLessThanOneDayLeftText", "<1 Day") if days == 0
				else str(_tower.loc("kDecoratorMenuTimer", "%1$i Days Left"))
					.replace("%1$i", str(days)), 
			TITLE_INK, TIMER_SC, _k, POPUP.y)

	var done: Array = _tower.event_collected()
	var tier: Dictionary = GameEvent.next_tier(_uid, done)
	if tier.is_empty():


		TextBox.boxed(_tower, pnode, DONE_BOX, 
			_tower.loc("kAllRewardCollectedForEvent", "Congrats! You've collected all rewards!"), 
			Color.WHITE, DONE_SC, _k, POPUP.y)
		_info_button(pnode)
		return

	var progress: int = _tower.event_progress()
	var need: int = int(tier.get("requirement", 1))

	var empty: = _frame("progress_bar_empty")
	var bar_top: float = POPUP.y - BAR_AT.y - BAR.y
	if empty != null:
		var bar: = _put(pnode, empty, Vector2(BAR_AT.x, bar_top), _k)
		var fill: = _frame("progress_bar_fill")
		if fill != null:
			var f: = _put(bar, fill, Vector2(FILL_AT.x, BAR.y - FILL_AT.y - FILL.y), 1.0)
			f.region_enabled = true
			f.region_rect = Rect2(0, 0, 
				FILL.x * clampf(float(progress) / float(maxi(1, need)), 0.0, 1.0), FILL.y)

	TextBox.boxed(_tower, pnode, 
		Rect2(BAR_AT.x + COUNT_BOX.position.x, BAR_AT.y + COUNT_BOX.position.y, 
			COUNT_BOX.size.x, COUNT_BOX.size.y), 
		str(_tower.loc("kColEvtCollected", "%1$i/%2$i Collected"))
			.replace("%1$i", str(progress)).replace("%2$i", str(need)), 
		Color.WHITE, COUNT_SC, _k, POPUP.y)

	var icon: Texture2D = load("res://assets/ui/events/colEvt_progress_bar_icon.png")
	if icon != null:
		_put(pnode, icon, Vector2(BAR_AT.x + ICON_OFF.x, 
			bar_top - ICON_OFF.y - (icon.get_size().y - BAR.y)), _k)
	var met: bool = GameEvent.reward_ready(_uid, progress, done)
	var plate: = _frame("progress_bar_reward")
	if plate != null:
		var pl: = _put(pnode, plate, 
			Vector2(BAR_AT.x + BAR.x + REWARD_OFF.x, bar_top + REWARD_OFF.y), _k)




		var g: float = 1.0 if met else floorf(
			clampf(float(progress) / float(maxi(1, need)), 0.0, 1.0) * 255.0) / 255.0
		_prize(pl, tier, REWARD * 0.5, Color(g, g, g), REWARD)
		if met:
			var cbtn: = Button.new()
			cbtn.flat = true
			cbtn.name = "CollectButton"
			cbtn.size = REWARD * _k
			cbtn.position = pl.position
			cbtn.pressed.connect(_collect)
			pnode.add_child(cbtn)
	if met:
		TextBox.boxed(_tower, pnode, COLLECT_BOX, _tower.loc("kCollect", "COLLECT"), 
			COLLECT_INK, COLLECT_SC, _k, POPUP.y)

	var after: Dictionary = GameEvent.next_tier(_uid, done + [str(tier.get("uid", ""))])
	if not after.is_empty():
		TextBox.boxed(_tower, pnode, NEXT_BOX, 
			_tower.loc("kDecoratorMenuNext", "Next Reward:"), Color.WHITE, NEXT_SC, _k, POPUP.y)
		var box: = _frame("next_reward_box")
		if box != null:
			var nb: = _put(pnode, box, 
				Vector2(NEXT_BOX.position.x + NEXT_BOX.size.x + 10.0, 
					POPUP.y - NEXT_BOX.position.y - NEXT_PLATE.y), _k)
			_prize(nb, after, NEXT_PLATE * 0.5, Color(0, 0, 0), NEXT_PLATE)




	_info_button(pnode)




func _collect() -> void :
	if _tower.collect_event_reward() > 0:
		_refresh()




func _prize(parent: Node2D, tier: Dictionary, at: Vector2, tint: Color, box: Vector2) -> void :
	var rows: Array = tier.get("reward", []) as Array
	if rows.is_empty():
		return


	var icon: Node2D = Reward.make_prize_icon(_tower, rows[0] as Dictionary)
	if icon == null:
		return
	icon.modulate = tint
	parent.add_child(icon)
	var r: Rect2 = Reward.drawn_bounds(icon)
	if r.size.x <= 0.0 or r.size.y <= 0.0:
		icon.queue_free()
		return




	var f: float = minf(box.x * 0.62 / r.size.x, box.y * 0.62 / r.size.y)
	icon.scale = Vector2(f, f)
	icon.position = (at - (r.position + r.size * 0.5) * f).round()


func _info_button(pnode: Node2D) -> void :
	var info: = _frame("btn_info")
	if info == null:
		return
	var sp: = _put(pnode, info, 
		Vector2(INFO_AT.x - INFO.x, POPUP.y - INFO_AT.y), _k)
	var b: = Button.new()
	b.flat = true
	b.size = INFO * _k
	b.position = pnode.position + sp.position
	b.pressed.connect( func() -> void : _tower.open_help("CollectionEvent"))
	_root.add_child(b)



func _menu_bar_height() -> float:


	return float(_tower.HUD_BAR_H) * _u







func _days_left() -> int:








	return GameEvent.days_left(_uid)


func _refresh() -> void :
	if _root == null or not is_instance_valid(_root):
		return
	for c in _root.get_children():
		c.queue_free()
	_build(_tower.ui_vp())


func close_view() -> void :
	closed.emit()
	queue_free()
