extends CanvasLayer
class_name RewardDialog



























signal closed




var _waiting: Dictionary = {}

const PANEL: = Vector2(640, 839)

const TITLE_BAND: = Rect2(32, 92, 579, 73)


const ART_PANEL: = Rect2(32, 216, 579, 207)














const PORTRAIT_FOOT: = 401.0
const PORTRAIT_H: = 192.0

const NAME_Y: = 498.0
const BODY_Y: = 570.0
const BODY_LINE: = 36.0


const BUTTON: = Vector2(280, 90)



const BUTTON_CENTRE: = Vector2(320.0, 744.0)






const TITLE_FONT: = 35
const BODY_FONT: = 33
const BUTTON_FONT: = 33

const BUTTON_INK: = 0.72


const TITLE_INK: = 31.0 / 35.0

const SHADE: = Color(0, 0, 0, 0.55)

var _tower: Node
var _u: = 1.0
var _panel: Control
var _closing: = false


func open(tower: Node, reward: Dictionary, said: = "") -> void :
	if tower.has_method("dialog_admit"):
		_waiting = {"tower": tower, "reward": reward, "said": said}
		if not tower.dialog_admit(self):
			return
		_waiting = {}
	_present(tower, reward, said)


func present_now() -> void :
	if _waiting.is_empty():
		return
	var a: Dictionary = _waiting
	_waiting = {}
	_present(a["tower"], a["reward"] as Dictionary, str(a["said"]))


func is_waiting() -> bool:
	return not _waiting.is_empty()












static func lines_for(tower: Node, r: Dictionary) -> Array:
	var t: = Reward.kind_of(r)
	if t == Reward.Kind.COINS or t == Reward.Kind.BUX:
		var amt: String = (tower.loc("kImpMisSuccessCredits", "\n%d Credits") if t == Reward.Kind.COINS
			else tower.loc("kImpMisSuccessBux", "\n%d Imperial Bux"))
		amt = amt.replace("%d", str(Reward.qty_of(r))).strip_edges().to_upper()
		return [tower.loc("kCargoOpenedAwardedMsg", "You received"), amt]
	var name_s: String = Reward.describe(r, tower)









	if t == Reward.Kind.CRAFTING or t == Reward.Kind.CRAFTING_ALT:
		name_s += " " + tower.loc("kX d", "X %d").replace("%d", str(maxi(1, Reward.qty_of(r))))
	match t:
		Reward.Kind.BITIZEN:
			return [name_s, tower.loc("kCargoOpenRiderMsg", "A new bitizen has arrived!\nKeep an eye on him!")]
		Reward.Kind.FLOOR:
			return [name_s, tower.loc("kCargoOpenFloorMsg", "Tap CONTINUE to build this level now.")]
		Reward.Kind.VIP:
			return [name_s, tower.loc("kCargoOpenVIPMsg", 
				"Tap CONTINUE to deliver this VIP to the Arrivals level.")]
		Reward.Kind.CRAFTING, Reward.Kind.CRAFTING_ALT:
			return [name_s, tower.loc("kCargoOpenCraftItemMsg", 
				"Tap CONTINUE to add this resource to the Inventory.")]
		Reward.Kind.COSTUME_RANDOM, Reward.Kind.COSTUME_NAMED:
			return [name_s, tower.loc("kCargoOpenCostumeMsg", 
				"Tap CONTINUE to add to the Costume Shop.")]

	return [name_s]


func _present(tower: Node, reward: Dictionary, said: String) -> void :
	_tower = tower
	_u = tower.ui_u()
	layer = 40
	tower.add_child(self)

	var vp: Vector2 = tower.get_viewport_rect().size
	var root: = Control.new()
	root.size = vp
	add_child(root)

	var shade: = ColorRect.new()
	shade.color = SHADE
	shade.size = vp
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(shade)

	_panel = Control.new()
	_panel.position = ((vp - PANEL * _u) * 0.5).round()
	_panel.size = PANEL * _u
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(_panel)

	var bg: Texture2D = load("res://assets/ui/cargo/cargo_reward_bg.png")
	if bg != null:
		var sp: = Sprite2D.new()
		sp.texture = bg
		sp.centered = false
		sp.scale = Vector2(_u, _u)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_panel.add_child(sp)





	var tf: int = int(round(TITLE_FONT * _u))
	var bf: int = int(round(BODY_FONT * _u))
	_tower._text(_panel, _tower.loc("kCargoOpenDialogTitle", "Cargo Opened"), 
		Vector2(TITLE_BAND.position.x * _u, 
			(TITLE_BAND.position.y + (TITLE_BAND.size.y - TITLE_FONT * TITLE_INK) * 0.5) * _u), 
		Color.WHITE, TITLE_BAND.size.x * _u * _tower.TEXT_SCALE / _tower.SCALE, tf)

	_portrait(reward)













	var lines: Array = lines_for(_tower, reward)
	var name_s: String = str(lines[0])
	var body: String = str(lines[1]) if lines.size() > 1 else ""
	if said != "":
		body = said
	_tower._text(_panel, name_s, Vector2(TITLE_BAND.position.x * _u, NAME_Y * _u), 
		Color.WHITE, TITLE_BAND.size.x * _u * _tower.TEXT_SCALE / _tower.SCALE, bf)
	if body != "":
		var wrapped: Array = ConfirmDialog.wrap_to(body, 
			TITLE_BAND.size.x * _u * _tower.TEXT_SCALE / _tower.SCALE, bf, _tower)
		var y: = BODY_Y
		for line in wrapped:
			_tower._text(_panel, str(line), Vector2(TITLE_BAND.position.x * _u, y * _u), 
				Color.WHITE, TITLE_BAND.size.x * _u * _tower.TEXT_SCALE / _tower.SCALE, bf)
			y += BODY_LINE

	_continue_button()




func _portrait(reward: Dictionary) -> void :
	var icon: Node2D = Reward.make_icon(_tower, reward)
	if icon == null:
		return





	var box: Rect2 = _drawn_bounds(icon)
	if box.size.y <= 0.0:
		icon.queue_free()
		return
	var k: float = PORTRAIT_H / box.size.y
	icon.scale = Vector2(k * _u, k * _u)


	icon.position = Vector2((PANEL.x * 0.5 - (box.position.x + box.size.x * 0.5) * k) * _u, 
		(PORTRAIT_FOOT - (box.position.y + box.size.y) * k) * _u).round()
	_panel.add_child(icon)





static func _drawn_bounds(n: Node) -> Rect2:
	var out: = Rect2()
	var first: = true
	var stack: Array = [n]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		var sp: = node as Sprite2D
		if sp != null and sp.texture != null and sp.visible:
			var sz: Vector2 = sp.texture.get_size() * sp.scale
			var at: Vector2 = sp.position - (sz * 0.5 if sp.centered else Vector2.ZERO)
			var r: = Rect2(at, sz)
			out = r if first else out.merge(r)
			first = false
		for c in node.get_children():
			stack.append(c)
	return out



func _continue_button() -> void :
	var tex: Texture2D = load("res://assets/ui/dialog/dialog_large_button.png")
	var size: Vector2 = BUTTON * _u
	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.position = ((BUTTON_CENTRE - BUTTON * 0.5) * _u).round()
	btn.size = size
	btn.set_meta("reward_continue", true)
	btn.pressed.connect( func() -> void : _dismiss())
	_panel.add_child(btn)
	if tex != null:
		var sp: = Sprite2D.new()
		sp.texture = tex
		sp.centered = false
		sp.scale = size / tex.get_size()
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		btn.add_child(sp)
	_tower._text(btn, _tower.loc("kTContinue", "CONTINUE"), 
		Vector2(0.0, (size.y - BUTTON_FONT * BUTTON_INK * _u) * 0.5), 
		Color.WHITE, size.x * _tower.TEXT_SCALE / _tower.SCALE, int(round(BUTTON_FONT * _u)))








func back_cancel() -> bool:
	_dismiss()
	return true


func _dismiss() -> void :
	if _closing:
		return
	_closing = true
	closed.emit()
	var t: Node = _tower
	queue_free()
	if t != null and is_instance_valid(t) and t.has_method("dialog_closed"):
		t.dialog_closed()
