extends CanvasLayer
class_name DecorEventView




















































































signal closed


const BG: = Vector2(628, 764)






const TITLE_BOX: = Rect2(24, 714, 574, 36)
const TITLE_SC: = 2.0


const TITLE_INK: = Color8(0, 0, 0)

const BLURB_BOX: = Rect2(37, 630, 550, 70)
const BLURB_SC: = 3.0




const DROID_AT: = Vector2(150, 480)

const SUMMON_AT: = Vector2(230, 490)
const SUMMON: = Vector2(326, 76)

const SUMMON_CAP: = Rect2(12, 18, 262, 60)
const SUMMON_SC: = 2.5

const SUMMON_BUX_AT: = Vector2(274, 45)



const BUX: = Vector2(46, 28)

const REWARD_BOX: = Rect2(37, 390, 532, 60)
const REWARD_SC: = 2.0

const PRIZE_AT: = Vector2(425, 214)
const PRIZE: = Vector2(170, 136)



const COLLECT_BOX: = Rect2(435, PRIZE_AT.y + 130, 150, 35)
const COLLECT_SC: = 3.0


const COLLECT_INK: = Color8(254, 247, 23)

const BAR_AT: = Vector2(35, 234)
const BAR: = Vector2(402, 103)

const FILL_AT: = Vector2(5, 0)
const FILL: = Vector2(383, 103)



const PROGRESS_BOX: = Rect2(43, PRIZE_AT.y + 44, 375, 56)
const PROGRESS_SC: = 2.0



const NEXT_BOX: = Rect2(50, 140, 200, 60)
const NEXT_SC: = 2.0
const NEXTREQ_BOX: = Rect2(385, 140, 200, 60)
const NEXTREQ_SC: = 2.0



const NEXT_PLATE_Y: = 115.0
const NEXT_PLATE_SC: = 0.75

const BONUSNEXT_BOX: = Rect2(50, 120, 520, 60)
const BONUSNEXT_SC: = 3.0


const COMPLETE_BOX: = Rect2(37, 320, 560, 100)
const COMPLETE_SC: = 3.0
const ADDBONUS_BOX: = Rect2(37, 170, 560, 140)
const ADDBONUS_SC: = 3.0
const BONUS_GLYPH_Y: = 110.0


const GLYPH_SCALE: = 2.0
const COIN: = Vector2(28, 28)

const INFO_AT: = Vector2(530, 20)
const INFO: = Vector2(76, 76)
const TIMER_BOX: = Rect2(27, 40, 200, 40)
const TIMER_SC: = 2.5














const DROID_BOX: = 144.0




const ICON_BOX: = Vector2(140, 96)

var _tower: Node = null
var _root: Control = null
var _u: = 1.0
var _panel: Vector2 = Vector2.ZERO
var _panel_at: Vector2 = Vector2.ZERO
var _uid: = ""


func _frame(name: String) -> Texture2D:
	return load("res://assets/ui/decoreventlayer/%s.png" % name) as Texture2D


func _put(parent: Node, tex: Texture2D, at: Vector2) -> Sprite2D:
	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.scale = Vector2(_u, _u)
	sp.position = (at * _u).round()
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
	GlowBackground.make(bg_root, tower)



	_panel = BG * _u
	_panel_at = ((vp - _panel) * 0.5).round()
	var panel: = Node2D.new()
	panel.position = _panel_at
	_root.add_child(panel)
	var bg: Texture2D = _frame("decoration_event_bg")
	if bg != null:
		_put(panel, bg, Vector2.ZERO)
	_build(panel)



func _at(cocos: Vector2, size: Vector2, anchor: Vector2, box: Vector2 = BG) -> Vector2:
	return TextBox.at(cocos, size, anchor, box)



func _boxed(parent: Node, r: Rect2, text: String, col: Color, sc: float, 
		box: Vector2 = BG) -> void :
	TextBox.boxed(_tower, parent, r, text, col, sc, _u, box.y)



func _fit(parent: Node, node: Node2D, at: Vector2, box: Vector2) -> void :
	parent.add_child(node)
	var r: Rect2 = Reward.drawn_bounds(node)
	if r.size.x <= 0.0 or r.size.y <= 0.0:
		node.queue_free()
		return
	var k: float = minf(box.x / r.size.x, box.y / r.size.y)
	node.scale = Vector2(k, k) * _u
	node.position = ((at - (r.position + r.size * 0.5) * k) * _u).round()




func _prize_icon(parent: Node, tier: Dictionary, at: Vector2, box: Vector2, tint: Color, 
		k: = 1.0) -> void :
	var rows: Array = tier.get("reward", []) as Array
	if rows.is_empty():
		return
	var row: Dictionary = rows[0]















	var icon: Node2D = null
	if Reward.kind_of(row) == Reward.Kind.COSTUME_RANDOM:
		icon = _loose_icon("res://assets/ui/events/reward_random_costume.png")
	if icon == null:
		icon = Reward.make_icon(_tower, row)
	if icon == null:
		return
	icon.modulate = tint




	var kind: = Reward.kind_of(row)
	if kind == Reward.Kind.COINS or kind == Reward.Kind.BUX:
		parent.add_child(icon)
		var r: Rect2 = Reward.drawn_bounds(icon)
		icon.scale = Vector2.ONE * GLYPH_SCALE * k * _u
		icon.position = ((at - (r.position + r.size * 0.5) * GLYPH_SCALE * k) * _u).round()
		return
	_fit(parent, icon, at, box)
























func _days_left() -> int:







	var now: = GameEvent.now()
	var t: int = GameEvent.end_unix(_uid, now)
	if t <= 0:
		return -1
	var days: int = int(ceil(float(t - GameEvent.now_unix()) / 86400.0))
	return days if days >= 0 else -1


func _build(panel: Node) -> void :
	var ev: Dictionary = GameEvent.get_event(_uid)
	var done: Array = _tower._save.decor_collected as Array
	var progress: int = _tower.event_progress()


	_boxed(panel, TITLE_BOX, _tower.loc("kDecoratorMenuTitle", "Decoration Event"), 
		TITLE_INK, TITLE_SC)
	_boxed(panel, BLURB_BOX, _tower.loc("kDecoratorMenuBlurb", 
		"Keep an eye on the elevator for Decorator Droids, or summon one for Imperial Bux."), 
		Color.WHITE, BLURB_SC)






	var droid: Node2D = _tower.make_worker({
		"race": Vip.race_for(Vip.Kind.DECORATOR, _tower.active_event()), "seed": Vip.Kind.DECORATOR, "female": false})
	if droid != null:
		panel.add_child(droid)
		var db: Rect2 = Reward.drawn_bounds(droid)
		if db.size.y > 0.0:
			var dk: float = DROID_BOX / db.size.y
			droid.scale = Vector2(dk, dk) * _u

			droid.position = ((DROID_AT * Vector2(1, -1) + Vector2(0, BG.y)
				- Vector2((db.position.x + db.size.x * 0.5) * dk, 
					(db.position.y + db.size.y) * dk)) * _u).round()







	var free: bool = not bool(_tower._save.decor_free)
	var cost: int = GameEvent.summon_cost(_uid)
	var btn: Texture2D = load("res://assets/ui/album/album_buy_bttn_large.png")
	var bnode: = Node2D.new()
	bnode.position = (_at(SUMMON_AT, SUMMON, Vector2.ZERO) * _u).round()
	panel.add_child(bnode)
	if btn != null:
		_put(bnode, btn, Vector2.ZERO)





	var caption: String = (_tower.loc("kDecoratorMenuSummonFree", "Summon for Free") if free
		else str(_tower.loc("kDecoratorMenuSummon", "Summon for %1$i"))
			.replace("%1$i", str(cost)))
	_boxed(bnode, SUMMON_CAP, caption, Color.WHITE, SUMMON_SC, SUMMON)









	var bux: Texture2D = load("res://assets/ui/bux.png")
	if bux != null:
		_put(bnode, bux, _at(SUMMON_BUX_AT, bux.get_size(), Vector2(0.0, 0.5), SUMMON))
	var press: = Button.new()
	press.flat = true
	press.size = SUMMON * _u
	press.position = bnode.position
	press.pressed.connect(_summon)
	panel.add_child(press)





	var tier: Dictionary = GameEvent.next_tier(_uid, done)
	if tier.is_empty():
		_build_bonus(panel, ev)
	else:
		_build_ladder(panel, tier, progress, done)


	var days: = _days_left()
	if days >= 0:
		_boxed(panel, TIMER_BOX, 
			str(_tower.loc("kDecoratorMenuTimer", "%1$i Days Left")).replace("%1$i", str(days)), 
			Color.WHITE, TIMER_SC)


	var info: Texture2D = _frame("info_bttn")
	if info != null:
		var isp: = _put(panel, info, _at(INFO_AT, INFO, Vector2.ZERO))
		var ibtn: = Button.new()
		ibtn.flat = true
		ibtn.size = INFO * _u
		ibtn.position = isp.position




		ibtn.pressed.connect(_open_help)
		panel.add_child(ibtn)



func _build_ladder(panel: Node, tier: Dictionary, progress: int, done: Array) -> void :
	var need: int = int(tier.get("requirement", 0))
	var met: bool = progress >= need

	_boxed(panel, REWARD_BOX, 
		str(_tower.loc("kDecoratorMenuReward", 
			"Decorate %1$i levels to earn this special reward!")).replace("%1$i", str(need)), 
		Color.WHITE, REWARD_SC)


	var empty: Texture2D = _frame("prize_bar_empty")
	if empty != null:
		var bar: = _put(panel, empty, _at(BAR_AT, BAR, Vector2.ZERO))
		var fill: Texture2D = _frame("prize_bar_fill")
		if fill != null:
			var f: = _put(bar, fill, FILL_AT / _u)
			f.scale = Vector2.ONE

			var frac: float = 1.0 if need <= 0 else clampf(float(progress) / float(need), 0.0, 1.0)
			f.region_enabled = true
			f.region_rect = Rect2(0, 0, FILL.x * frac, FILL.y)

	_boxed(panel, PROGRESS_BOX, 
		str(_tower.loc("kDecoratorMenuProgress", "%1$i of %2$i Levels Decorated"))
			.replace("%1$i", str(progress)).replace("%2$i", str(need)), 
		Color.WHITE, PROGRESS_SC)


	var prize: Texture2D = _frame("prize_bttn_on" if met else "prize_bttn_off")
	if prize != null:
		var pnode: = Node2D.new()
		pnode.position = (_at(PRIZE_AT, PRIZE, Vector2.ZERO) * _u).round()
		panel.add_child(pnode)
		_put(pnode, prize, Vector2.ZERO)

		var g: float = 1.0 if met else clampf(float(progress) / maxf(1.0, float(need)), 0.0, 1.0)
		_prize_icon(pnode, tier, PRIZE * 0.5, ICON_BOX, Color(g, g, g))
		if met:
			var cbtn: = Button.new()
			cbtn.flat = true
			cbtn.size = PRIZE * _u
			cbtn.position = pnode.position
			cbtn.pressed.connect(_collect)
			panel.add_child(cbtn)
	if met:
		_boxed(panel, COLLECT_BOX, _tower.loc("kCollect", "COLLECT"), COLLECT_INK, COLLECT_SC)


	var after: Dictionary = GameEvent.next_tier(_uid, 
		(done as Array) + [str(tier.get("uid", ""))])
	if after.is_empty():
		_boxed(panel, BONUSNEXT_BOX, 
			_tower.loc("kDecoratorNextUpBonus", "Next up are bonus rewards."), 
			Color.WHITE, BONUSNEXT_SC)
		return
	_boxed(panel, NEXT_BOX, _tower.loc("kDecoratorMenuNext", "Next Reward:"), 
		Color.WHITE, NEXT_SC)
	_boxed(panel, NEXTREQ_BOX, 
		str(_tower.loc("kDecoratorMenuNextReq", "%1$i Levels"))
			.replace("%1$i", str(int(after.get("requirement", 0)))), 
		Color.WHITE, NEXTREQ_SC)
	var plate: Texture2D = _frame("prize_bttn_off")
	if plate != null:
		var nnode: = Node2D.new()
		nnode.position = (_at(Vector2(BG.x * 0.5, NEXT_PLATE_Y), PRIZE * NEXT_PLATE_SC, 
			Vector2(0.5, 0.0)) * _u).round()
		panel.add_child(nnode)
		var psp: = _put(nnode, plate, Vector2.ZERO)
		psp.scale = Vector2(_u, _u) * NEXT_PLATE_SC

		_prize_icon(nnode, after, PRIZE * 0.5 * NEXT_PLATE_SC, ICON_BOX * NEXT_PLATE_SC, 
			Color(0, 0, 0), NEXT_PLATE_SC)



func _build_bonus(panel: Node, ev: Dictionary) -> void :
	_boxed(panel, COMPLETE_BOX, _tower.loc("kDecoratorMenuComplete", "All rewards collected!"), 
		Color.WHITE, COMPLETE_SC)
	var rows: Array = GameEvent.bonus_reward(_uid)
	if rows.is_empty():
		return


	var coins: bool = Reward.kind_of(rows[0] as Dictionary) == Reward.Kind.COINS
	_boxed(panel, ADDBONUS_BOX, 
		str(_tower.loc("kDecoratorAddBonus", "Decorate additional levels for bonus %1$s!"))
			.replace("%1$s", _tower.loc("kImperialCredits", "Imperial Credits") if coins
				else _tower.loc("kTower Bux", "Imperial Bux")), 
		Color.WHITE, ADDBONUS_SC)
	var glyph: Texture2D = load("res://assets/ui/coin.png" if coins else "res://assets/ui/bux.png")
	if glyph != null:







		var sz: Vector2 = glyph.get_size() * GLYPH_SCALE
		var g: = _put(panel, glyph, 
			_at(Vector2(BG.x * 0.5, BONUS_GLYPH_Y), sz, Vector2(0.5, 0.0)))
		g.scale = Vector2(_u, _u) * GLYPH_SCALE




func _open_help() -> void :
	if _help != null and is_instance_valid(_help):
		return
	var v: = preload("res://decor_event_help.gd").new()
	_help = v
	v.closed.connect( func() -> void : _help = null)
	v.open(_tower)


var _help: DecorEventHelpView = null





func _summon() -> void :



	if (_tower._save.vips as Array).size() >= _tower.VIP_LOBBY_MAX:
		_tower.tell("kVIPsFull", "VIPs Full", 
			_tower.loc("kYourLobbyIsFull", "Your Arrival Area is full, use some VIPs first!"))
		return
	if not bool(_tower._save.decor_free):


		if _tower.buy_vip(Vip.Kind.DECORATOR, 0):
			_tower._save.decor_free = true
			_tower._dirty = true
			_refresh()
		return
	var cost: int = GameEvent.summon_cost(_uid)
	_tower.ask("kHireVipTitle", "Hire VIP?", 
		_tower.loc("kConfirmBuyVIP", "Hire VIP for %d Imperial Bux?") % cost, 
		func() -> void :
			if _tower.buy_vip(Vip.Kind.DECORATOR, cost):
				_refresh())


func _collect() -> void :
	if _tower.collect_event_reward() > 0:
		_refresh()


func _refresh() -> void :
	if _root == null or not is_instance_valid(_root):
		return
	for c in _root.get_children():
		if c is Node2D:
			c.queue_free()
	var panel: = Node2D.new()
	panel.position = _panel_at
	_root.add_child(panel)
	var bg: Texture2D = _frame("decoration_event_bg")
	if bg != null:
		_put(panel, bg, Vector2.ZERO)
	_build(panel)


func close_view() -> void :
	closed.emit()
	queue_free()



func _loose_icon(path: String) -> Node2D:
	if not ResourceLoader.exists(path):
		return null
	var sp: = Sprite2D.new()
	sp.texture = load(path)
	sp.centered = false
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return sp
