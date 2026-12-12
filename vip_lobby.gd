extends CanvasLayer
class_name VipLobby
















signal closed



const PANEL: = Vector2(560, 780)



const TITLE_BOX: = Rect2(54, 720, 460, 36)
const TITLE_FONT: = 36
const TITLE_INK: = Color8(48, 55, 81)



const SLOT: = Vector2(494, 120)
const SLOT_GAP: = 10.0






const BOX_HIRED: = "lobby_box_hired"
const BOX_NEXT: = "lobby_box_hire_locked"
const BOX_LOCKED: = "lobby_box_locked"



const FACE_AT: = Vector2(72, 23)
const FACE_SCALE: = 2.0 * (BitCard.BIT_SCALE / 2.0)

const NAME_BOX: = Rect2(135, 15, 335, 90)
const NAME_FONT: = 45
const NAME_INK: = Color8(41, 193, 255)

const LOCK_AT: = Vector2(70, 60)



const BUY_AT: = Vector2(302, 55)
const BUY_FONT: = 36



const LIST_X: = 30.0
const ROW_TOP: = 80.0
const ROW_H: = 104.0
const HEAD_H: = 46.0
const ROW_GAP: = 6.0
const TEXT_X: = 150.0
const LINE_FONT: = 26
const USE_FONT: = 28
const USE: = Vector2(180, 44)
const EMPTY_FONT: = 28

var _tower: Node
var _u: = 1.0
var _panel: Control
var _col: VBoxContainer



var _key: = ""





var split_side: = 0

func open(tower: Node) -> void :
	_tower = tower
	_u = tower.ui_u()
	layer = 20
	tower.add_child(self)



	var vp: Vector2 = tower.ui_vp()
	var bg_root: = Control.new()
	tower.fit_screen_bg(bg_root, split_side)
	add_child(bg_root)
	var root: = Control.new()
	root.size = vp
	root.position = tower.ui_origin_for(split_side)
	add_child(root)




	GlowBackground.make(bg_root, tower)

	_panel = StockingView.make_panel(((vp - PANEL * _u) * 0.5).round(), _u)
	root.add_child(_panel)








	var title: String = _tower.loc("kUseSavedVIP", "USE A SAVED VIP")



	var tw: float = _tower._text_width(title, TITLE_FONT) * _tower.SCALE
	_tower._text(_panel, title, 
		Vector2(TITLE_BOX.position.x * _u + (TITLE_BOX.size.x * _u - tw) * 0.5, 
			(PANEL.y - TITLE_BOX.position.y - TITLE_BOX.size.y) * _u), 
		TITLE_INK, 0.0, TITLE_FONT)
	_fill()


func refresh() -> void :





	if _col != null and is_instance_valid(_col):
		_col.queue_free()
	_fill()


func _process(_delta: float) -> void :
	if _state_key() != _key:
		refresh()


func _state_key() -> String:






	return "%s|%d" % [str(_tower._save.vips), _tower.bux]


func _fill() -> void :
	_key = _state_key()

















	_col = VBoxContainer.new()
	_col.add_theme_constant_override("separation", 0)
	_col.position = Vector2(LIST_X, ROW_TOP) * _u
	_col.size = Vector2(PANEL.x - LIST_X * 2.0, PANEL.y - ROW_TOP - 30.0) * _u
	_panel.add_child(_col)
	var held: Array = _tower._save.vips







	for i in _tower.VIP_LOBBY_MAX:
		_slot(i, int(held[i]) if i < held.size() else -1)















	Press.wire_all(self)


func _slot(i: int, kind: int) -> void :
	var held: int = (_tower._save.vips as Array).size()
	var holder: = Control.new()
	holder.custom_minimum_size = Vector2(PANEL.x - LIST_X * 2.0, SLOT.y + SLOT_GAP) * _u
	holder.mouse_filter = Control.MOUSE_FILTER_PASS
	if kind >= 0:
		holder.set_meta("waiting", true)
	_col.add_child(holder)


	var x0: = 0.0

	var art: = BOX_LOCKED
	if kind >= 0:
		art = BOX_HIRED
	elif i == held:
		art = BOX_NEXT
	var tex: Texture2D = load("res://assets/ui/lobby/%s.png" % art)
	if tex != null:
		var sp: = Sprite2D.new()
		sp.texture = tex
		sp.centered = false
		sp.scale = Vector2(_u, _u)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sp.position = Vector2(x0, 0)
		holder.add_child(sp)

	if kind < 0:
		_empty_slot(holder, x0, i == held, held)
		return



	var race: String = Vip.race_for(kind, _tower.active_event())







	var face: Node2D = _tower.make_worker({
		"race": race if race != "" else RaceTable.FALLBACK, 
		"seed": int(kind), "female": false})
	if face != null:
		face.scale = Vector2(FACE_SCALE * _u, FACE_SCALE * _u)
		face.position = Vector2(x0 + (FACE_AT.x - 12.0 * FACE_SCALE) * _u, 
			(SLOT.y - FACE_AT.y - 24.0 * FACE_SCALE) * _u).round()
		holder.add_child(face)





	_tower._text(holder, Vip.name_of(kind, _tower), 
		Vector2(x0 + NAME_BOX.position.x * _u, 
			(SLOT.y - NAME_BOX.position.y - NAME_BOX.size.y * 0.5) * _u
				- float(NAME_FONT) * 0.72 * 0.5), 
		NAME_INK, NAME_BOX.size.x * _u * _tower.TEXT_SCALE / _tower.SCALE, NAME_FONT)

















	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_filter = Control.MOUSE_FILTER_PASS
	btn.position = Vector2(x0, 0)
	btn.size = SLOT * _u
	btn.pressed.connect( func() -> void :
		_use(i))
	holder.add_child(btn)




func _empty_slot(holder: Control, x0: float, is_next: bool, held: int) -> void :
	var lock: Texture2D = load("res://assets/ui/dialog/ff_bit_lock.png")
	if lock != null:
		var ls: = Sprite2D.new()
		ls.texture = lock
		ls.centered = false
		ls.scale = Vector2(_u, _u)
		ls.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ls.position = Vector2(x0 + (LOCK_AT.x - lock.get_size().x * 0.5) * _u, 
			(SLOT.y - LOCK_AT.y - lock.get_size().y * 0.5) * _u).round()
		holder.add_child(ls)
	if not is_next:
		return
	var cost: int = _tower.hire_vip_cost()
	var tex: Texture2D = load("res://assets/ui/lobby/lobby_purchase_bttn.png")
	if tex == null:
		return
	var size: Vector2 = tex.get_size() * _u
	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_filter = Control.MOUSE_FILTER_PASS
	btn.position = Vector2(x0 + BUY_AT.x * _u - size.x * 0.5, 
		(SLOT.y - BUY_AT.y) * _u - size.y * 0.5)
	btn.size = size
	btn.disabled = _tower.bux < cost
	btn.pressed.connect( func() -> void :

		_tower.ask("kHireVipTitle", "Hire VIP?", 
			_tower.loc("kConfirmBuyVIP", "Hire VIP for %d Imperial Bux?") % cost, 
			func() -> void :
				if _tower.buy_vip(0, cost):
					refresh()))
	holder.add_child(btn)
	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(_u, _u)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.modulate = Color.WHITE if not btn.disabled else Color(1, 1, 1, 0.45)
	btn.add_child(sp)



	var label: String = _tower.loc("kBuyVipBtnLbl", "Hire random VIP for %d") % cost
	var bux_tex: Texture2D = load("res://assets/ui/bux.png")
	var gap: float = 10.0 * _u
	var bw: float = bux_tex.get_size().x * _u if bux_tex != null else 0.0









	var room: float = size.x * 0.9
	var font: int = BUY_FONT
	while font > 20 and _tower._text_width(label, font) * _tower.SCALE / _tower.TEXT_SCALE\
	+ gap + bw > room:
		font -= 1
	var lw: float = _tower._text_width(label, font) * _tower.SCALE / _tower.TEXT_SCALE
	var group: float = lw + (gap + bw if bux_tex != null else 0.0)
	var lx: float = (size.x - group) * 0.5
	_tower._text(btn, label, Vector2(lx, (size.y - float(font) * 0.72) * 0.5), 
		Color.WHITE, 0.0, font)
	if bux_tex != null:
		var bx: = Sprite2D.new()
		bx.texture = bux_tex
		bx.centered = false
		bx.scale = Vector2(_u, _u)
		bx.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		bx.position = Vector2(lx + lw + gap, 
			(size.y - bux_tex.get_size().y * _u) * 0.5)
		btn.add_child(bx)



func _use(i: int) -> void :
	if _tower.summon_vip(i):
		close()
	else:
		refresh()


func close() -> void :
	closed.emit()
	queue_free()
