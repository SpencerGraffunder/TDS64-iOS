extends CanvasLayer
class_name AssignmentView








































signal closed




const STRIP: = Vector2(640, 177)
const TAB_PITCH: = 218.0
const TAB: = Vector2(204, 159)
const TAB_SELECTED: = Vector2(204, 209)








const PORTRAIT_DROP: = 8.5
const CAPTION_DROP: = 129.6














const TAB_FONT: = 23

const TAB_CAPTION_W: = 193.0


const TAB_CAPTION_LINES: = 2
const TAB_LINE_RATIO: = 1.2



const TAB_DROP: = 0.0
const LOCK_DROP: = 8.5
const COOLDOWN_AT: = Vector2(0.48, 75.0)









const STATUS_INK: = {1: Color8(255, 246, 0), 2: Color8(100, 255, 50)}
const STATUS_INK_DEFAULT: = Color8(100, 200, 255)


const PANEL: = Vector2(632, 621)
const PANEL_FIT: = 0.9



const TITLE_BOX: = Rect2(0, 545, 632, 40)
const SUB_BOX: = Rect2(0, 500, 632, 36)


const LINE_STEP: = 1.15







const WRAP_INSET: = 16.0
const SUB_INK_H: = 0.72
const STORY_AT: = Vector2(25, 510)
const INFO_AT: = Vector2(532, 510)
const BTN: = Vector2(76, 76)


const ROW: = Vector2(580, 130)
const ROW_X: = 25.0
const ROW_Y0: = 370.0
const ROW_STEP: = -130.0
const BOX: = Vector2(86, 86)
const BOX_AT: = Vector2(25, 20)

const NAME_BOX: = Rect2(140, 70, 300, 36)
const NAME_FONT: = 30

const QTY_AT: = Vector2(140, 35)
const QTY_FONT: = 26
const COUNT_FONT: = 32


const REWARD: = Vector2(297, 81)
const REWARD_AT: = Vector2(25, 30)
const REWARD_FONT: = 28
const FOOT_BTN: = Vector2(245, 85)
const FOOT_AT: = Vector2(40, 30)
const FOOT_FONT: = 26


const SKIP_LABEL_SPAN: = 0.76
const SKIP_ICON_X: = 0.66


const SKIP_LABEL_MAX: = 0.468















const FOOT_INK: = 0.64


const REWARD_VIP_UNITS: = 24.0
const REWARD_VIP_SCALE: = 1.6
const REWARD_VIP_GAP: = 8.0




const REWARD_COIN_UNITS: = 28.0
const REWARD_COIN_SCALE: = 1.1

const REWARD_INK: = 0.72

const REWARD_BUX_UNITS: = 46.0
const REWARD_BUX_TALL: = 28.0
const REWARD_BUX_SCALE: = 0.9



const SUB_INK: = Color8(255, 205, 94)
const QTY_INK: = Color8(180, 180, 178)
const COUNT_SHORT: = Color8(244, 215, 77)
const COUNT_MET: = Color8(20, 252, 42)





const TAB_INK: = Color.WHITE


var _tower: Node
var _u: = 1.0
var _root: Control
var _page: Control
var _slot: = 0

var _helped: = false
var _bar_art: = 0.0





var split_side: = 0

func open(tower: Node) -> void :
	_tower = tower
	_u = tower.ui_u()
	layer = 20
	tower.add_child(self)

	_slot = clampi(int(tower._save.assign_tab), 0, ImpAssign.SLOT_COUNT - 1)





	var vp: Vector2 = tower.ui_vp()
	var bg_root: = Control.new()
	tower.fit_screen_bg(bg_root, split_side)
	add_child(bg_root)
	_root = Control.new()
	_root.size = vp
	_root.position = tower.ui_origin_for(split_side)
	add_child(_root)
	GlowBackground.make(bg_root, tower)
	_bar_art = _tower._title_bar(bg_root, 
		_tower.loc("kCraftingQuestLayerTitle", "Imperial Assignments"), split_side)
	refresh()



func _k() -> float:
	return _tower.ui_width() / STRIP.x



func _pk() -> float:
	return _tower.ui_width() / PANEL.x * PANEL_FIT



func _up(y: float) -> float:
	return PANEL.y - y


















func _first_look() -> void :
	if _helped:
		return
	_helped = true
	var row: Dictionary = _tower.assignment_in(_slot)
	if not row.is_empty():
		var uid: String = ImpAssign.uid_of(row)
		if uid != "" and not (_tower._save.seen_stories as Array).has(uid):
			(_tower._save.seen_stories as Array).append(uid)
			_tower._dirty = true
			_story(row)
			return
	if not _tower.help_seen(_tower.HELP_SEEN_ASSIGNMENTS):
		_tower.mark_help_seen(_tower.HELP_SEEN_ASSIGNMENTS)
		_tower.open_help("CraftingQuest")


func _process(_delta: float) -> void :
	_first_look()


func refresh() -> void :
	var vp: Vector2 = _tower.ui_vp()
	for c in _root.get_children():
		if c.has_meta("ia_page"):
			c.queue_free()
	_page = Control.new()
	_page.set_meta("ia_page", true)
	_page.size = vp
	_page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_page)
	_strip()
	_panel()



func _strip() -> void :
	var k: float = _k()
	var top: float = _bar_art * _u
	var bg: Texture2D = load("res://assets/ui/assignments/mission_tabs_bg.png")
	if bg != null:
		var sp: = Sprite2D.new()
		sp.texture = bg
		sp.centered = false
		sp.scale = Vector2(k, k)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sp.position = Vector2(0, top)
		_page.add_child(sp)
	for i in ImpAssign.SLOT_COUNT:
		_tab(i, top, k)


func _tab(i: int, top: float, k: float) -> void :
	var x: float = float(i) * TAB_PITCH * k
	var selected: bool = i == _slot






	var unlocked: bool = ImpAssign.slot_unlocked(_tower, i, _tower.level_count())
	var ready: bool = _tower.assignment_slot_ready(i)
	var row: Dictionary = _tower.assignment_in(i) if unlocked and ready else {}


	if selected:
		var sel: Texture2D = load("res://assets/ui/assignments/mission_tab_selected.png")
		if sel != null:
			var ss: = Sprite2D.new()
			ss.texture = sel
			ss.centered = false
			ss.scale = Vector2(k, k)
			ss.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			ss.position = Vector2(x, top + TAB_DROP * k)
			_page.add_child(ss)

	var caption: = ""
	if not unlocked:


		_piece(x, top + LOCK_DROP * k, "assignment_lock", k)
		caption = _tower.loc("kLocked", "LOCKED")
	elif row.is_empty():


		var cd: Texture2D = load("res://assets/ui/assignments/assignment_cooldown.png")
		if cd != null:
			var cs: = Sprite2D.new()
			cs.texture = cd
			cs.centered = false
			cs.scale = Vector2(k, k)
			cs.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			cs.position = Vector2((float(i) + COOLDOWN_AT.x) * TAB_PITCH * k - cd.get_size().x * k * 0.5, 
				top + (STRIP.y - COOLDOWN_AT.y - cd.get_size().y) * k)
			_page.add_child(cs)
		caption = _tower.loc("kCooldown", "Waiting...")
	else:
		var giver: = int(row.get("giver", 0))
		var face: Sprite2D = _piece(x, top + PORTRAIT_DROP * k, "ia_giver_%d" % giver, k)
		if face != null:
			var st: int = int(_tower.assignment_status(i))
			face.modulate = STATUS_INK.get(st, STATUS_INK_DEFAULT)
		caption = _tower.loc(str(row.get("giver_name_key", "giver_name_%d" % giver)), 
			"Assignment %d" % (i + 1))










	var font: int = int(round(float(TAB_FONT) * k))
	var span: float = TAB_CAPTION_W * k * _tower.TEXT_SCALE / _tower.SCALE
	var lines: PackedStringArray = _tower.wrap_lines(caption, font, span)
	while lines.size() > TAB_CAPTION_LINES and font > 1:
		font = maxi(1, int(round(float(font) * _tower.TEXT_FIT_STEP)))
		lines = _tower.wrap_lines(caption, font, span)

	var pitch: float = float(font) * TAB_LINE_RATIO
	var y0: float = top + CAPTION_DROP * k - float(lines.size() - 1) * pitch * 0.5
	var cap_node: Node2D = null
	for li in lines.size():
		cap_node = _tower._text(_page, lines[li], 
			Vector2(x, y0 + pitch * float(li)), TAB_INK, span, font)
	if cap_node != null:
		cap_node.set_meta("ia_tab_caption", i)


	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.position = Vector2(x, top)
	btn.size = Vector2(TAB.x * k, STRIP.y * k)
	btn.set_meta("ia_tab", i)
	btn.pressed.connect( func() -> void :
		if _slot == i:
			return
		_slot = i
		_tower._save.assign_tab = i
		_tower._dirty = true
		refresh())
	_page.add_child(btn)


func _piece(x: float, y: float, art: String, k: float) -> Sprite2D:
	var tex: Texture2D = load("res://assets/ui/assignments/%s.png" % art)
	if tex == null:
		return null
	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(k, k)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.position = Vector2(x, y)
	_page.add_child(sp)
	return sp



func _panel() -> void :
	var vp: Vector2 = _tower.ui_vp()
	var pk: float = _pk()
	var size: = PANEL * pk
	var host: = Control.new()








	var strip_bottom: float = (_tower.title_bar_art() + STRIP.y) * _u
	var gap_top: float = strip_bottom + _tower.ui_u() * 2.0 * 10.0
	var centre_y: float = (gap_top + (vp.y - _tower.HUD_BAR_H * _u)) * 0.5
	host.position = Vector2((vp.x - size.x) * 0.5, centre_y - size.y * 0.5)
	host.size = size
	host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.set_meta("ia_panel", true)
	_page.add_child(host)

	var bg: Texture2D = load("res://assets/ui/assignments/assignment_window_bg.png")
	if bg != null:
		var sp: = Sprite2D.new()
		sp.texture = bg
		sp.centered = false
		sp.scale = Vector2(pk, pk)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		host.add_child(sp)

	var unlocked: bool = ImpAssign.slot_unlocked(_tower, _slot, _tower.level_count())
	var ready: bool = _tower.assignment_slot_ready(_slot)
	var row: Dictionary = _tower.assignment_in(_slot) if unlocked and ready else {}
	if row.is_empty():
		_empty(host, pk, unlocked, ready)
		return





	_boxed(host, TITLE_BOX, _tower.loc(str(row.get("title", "")), "Imperial Assignment"), 
		Color.WHITE, 34, pk)
	_boxed(host, SUB_BOX, _tower.loc("kItemsNeeded", "Resources Needed"), SUB_INK, 30, pk)

	_corner(host, pk, "story_btn", STORY_AT, func() -> void : _story(row))
	_corner(host, pk, "info_btn", INFO_AT, _help)

	var y: float = ROW_Y0
	for req_any in ImpAssign.reqs_of(row):
		_item(host, pk, req_any as Dictionary, y)
		y += ROW_STEP

	_foot(host, pk, row)







func _empty(host: Control, pk: float, unlocked: bool, ready: bool) -> void :
	var msg: = ""
	var sub: = ""
	if not unlocked:
		var lv: Array = ImpAssign.slot_unlock_levels(_tower)
		msg = _tower.loc("kLocked", "LOCKED")
		sub = "OPENS AT %d LEVELS" % int(lv[_slot]) if _slot < lv.size() else ""
	elif not ready:
		msg = _tower.loc("kCooldown", "Waiting...")
		sub = _wait_text()
	else:
		msg = _tower.loc("kAssignmentsNotAvailable", 
			"It would be unfortunate if you lacked patience while we gather new assignments...")


		var why: String = ImpAssign.blocked_reason(_tower.level_count(), _tower.owned_fids())
		sub = _tower.loc(why, "Build another Imperial level to find out what to assemble next!")\
		if why != "" else "BUILD MORE LEVELS"










	var used: int = _boxed(host, TITLE_BOX, msg, Color.WHITE, 30, pk, 3)
	if sub != "":
		_boxed(host, sub_box_under(used), sub, SUB_INK, 26, pk, 3)





func _item(host: Control, pk: float, req: Dictionary, y: float) -> void :
	var fid: = int(req.get("floorId", 0))
	var prod: = int(req.get("prodId", 0))
	var need: = int(req.get("qty", 0))
	var have: int = int(_tower.crafting_qty(fid, prod))
	var finished: bool = need <= have

	var row: = Control.new()
	row.position = Vector2(ROW_X, _up(y + ROW.y)) * pk
	row.size = ROW * pk
	row.mouse_filter = Control.MOUSE_FILTER_PASS
	row.set_meta("ia_item", fid)
	row.set_meta("ia_done", finished)
	host.add_child(row)

	var row_bg: Sprite2D = _at(row, pk, "item_bg_finished" if finished else "item_bg", 
		Vector2.ZERO)
	_at(row, pk, "item_box_green" if finished else "item_box_red", 
		Vector2(BOX_AT.x, ROW.y - BOX_AT.y - BOX.y))










	var name_s: String = _tower.item_name(fid, prod)
	var icon: AtlasTexture = _tower.item_icon(fid, prod)
	if true:
		if icon != null:
			var ic: = Sprite2D.new()
			ic.texture = icon
			ic.centered = false
			var ik: float = BOX.x * 0.7 / maxf(1.0, icon.get_size().x)
			ic.scale = Vector2(ik * pk, ik * pk)
			ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			ic.position = Vector2(BOX_AT.x + (BOX.x - icon.get_size().x * ik) * 0.5, 
				ROW.y - BOX_AT.y - BOX.y + (BOX.y - icon.get_size().y * ik) * 0.5) * pk
			row.add_child(ic)



	_tower._text(row, name_s, 
		Vector2(NAME_BOX.position.x, ROW.y - NAME_BOX.position.y - NAME_BOX.size.y) * pk, 
		Color.WHITE, 0.0, int(round(float(NAME_FONT) * pk)))



	var qty_s: String = _tower.loc("kQtyNeeded", "Assembled: ")
	var qy: float = (ROW.y - QTY_AT.y - float(QTY_FONT)) * pk
	_tower._text(row, qty_s, Vector2(QTY_AT.x * pk, qy), QTY_INK, 
		0.0, int(round(float(QTY_FONT) * pk)))
	var qw: float = _tower._text_width(qty_s, int(round(float(QTY_FONT) * pk)))
	_tower._text(row, "%d/%d" % [have, need], 
		Vector2(QTY_AT.x * pk + qw * _tower.SCALE / _tower.TEXT_SCALE, qy), 
		COUNT_MET if finished else COUNT_SHORT, 0.0, int(round(float(COUNT_FONT) * pk)))



	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_filter = Control.MOUSE_FILTER_PASS
	btn.size = row.size
	btn.pressed.connect( func() -> void : _open_maker(fid))
	row.add_child(btn)












	Press.wire(btn, row_bg)


func _foot(host: Control, pk: float, row: Dictionary) -> void :
	var plate_at: = Vector2(REWARD_AT.x, _up(REWARD_AT.y + REWARD.y))
	_at(host, pk, "ia_reward_bg", plate_at)






	var paid: Dictionary = ImpAssign.rewards_of(row)
	var vips: Array = paid["vips"] as Array








	var coins: int = int(paid["coins"])











	var head: String = _tower.loc("kReward", "Reward:")
	var extras: String = _reward_extras(paid)

	var measure: = "%s %s %s %s" % [head, 
		_tower._commas(int(paid["coins"])) if coins > 0 else "", 
		"00" + str(int(paid["bux"])) if int(paid["bux"]) > 0 else "", extras]
	var span: float = (REWARD.x - 24.0) * pk * _tower.TEXT_SCALE / _tower.SCALE
	var rf: int = _tower.fit_font(measure, int(round(float(REWARD_FONT) * pk)), span)
	var to_px: float = _tower.SCALE / _tower.TEXT_SCALE
	var gap: float = REWARD_VIP_GAP * pk
	var ink: float = float(rf) * REWARD_INK





	var pieces: Array = []
	pieces.append({"text": head})
	if coins > 0:
		pieces.append({"node": Reward.make_icon(_tower, {"type": Reward.Kind.COINS}), 
			"units": REWARD_COIN_UNITS, "tall": REWARD_COIN_UNITS, 
			"scale": REWARD_COIN_SCALE})
		pieces.append({"text": _tower._commas(int(paid["coins"]))})
	if int(paid["bux"]) > 0:
		pieces.append({"text": str(int(paid["bux"]))})
		pieces.append({"node": Reward.make_icon(_tower, {"type": Reward.Kind.BUX}), 
			"units": REWARD_BUX_UNITS, "tall": REWARD_BUX_TALL, 
			"scale": REWARD_BUX_SCALE})
	if extras != "":
		pieces.append({"text": extras})
	for v_any2 in vips:
		pieces.append({"node": Reward.make_icon(_tower, {"type": Reward.Kind.VIP, 
			"data": {"id": int(v_any2)}}), 
			"units": REWARD_VIP_UNITS, "tall": REWARD_VIP_UNITS, 
			"scale": REWARD_VIP_SCALE})



	if pieces.size() == 1:
		pieces.append({"text": "-"})



	var widths: Array = []
	var total: = 0.0
	for pc_any in pieces:
		var pc: Dictionary = pc_any
		var w: = 0.0
		if pc.has("text"):
			w = _tower._text_width(str(pc["text"]), rf) * to_px
		elif pc["node"] != null:
			w = float(pc["units"]) * float(pc["scale"]) * pk
		widths.append(w)
		total += w + gap
	total = maxf(0.0, total - gap)

	var x: float = plate_at.x * pk + (REWARD.x * pk - total) * 0.5
	var mid: float = plate_at.y * pk + REWARD.y * pk * 0.5
	for pi in pieces.size():
		var pc2: Dictionary = pieces[pi]
		var w2: float = float(widths[pi])
		if pc2.has("text"):



			_tower._text(host, str(pc2["text"]), Vector2(x, mid - ink * 0.5), Color.WHITE, 0.0, rf)
		elif pc2["node"] != null:
			var node: Node2D = pc2["node"]
			var sc: float = float(pc2["scale"]) * pk
			node.scale = Vector2(sc, sc)



			node.position = Vector2(x, mid - float(pc2["tall"]) * sc * 0.5)
			node.set_meta("ia_reward_icon", true)
			host.add_child(node)
		x += w2 + gap



	var met: bool = ImpAssign.has_all_reqs(row, _tower.crafting_qty)
	var art: = "btn_finish" if met else "btn_skip"
	var at: = Vector2(PANEL.x - FOOT_AT.x - FOOT_BTN.x, _up(FOOT_AT.y + FOOT_BTN.y))
	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.position = at * pk
	btn.size = FOOT_BTN * pk
	btn.set_meta("ia_foot", art)
	btn.pressed.connect(_deliver if met else _skip)
	host.add_child(btn)
	var tex: Texture2D = load("res://assets/ui/assignments/%s.png" % art)
	if tex != null:
		var sp: = Sprite2D.new()
		sp.texture = tex
		sp.centered = false
		sp.scale = Vector2(pk, pk)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		btn.add_child(sp)
	var label: String = _tower.loc("kFinish", "FINISH") if met\
	else _tower.loc("kSkipForD", "SKIP FOR %d").replace("%d", str(int(row.get("skip", 0))))











	var f: int = int(round(float(FOOT_FONT) * pk))
	var cap: float = FOOT_BTN.x * SKIP_LABEL_MAX * pk * _tower.TEXT_SCALE / _tower.SCALE





	var ink_h: float = float(f) * FOOT_INK
	_tower._text(btn, label, Vector2(0, (FOOT_BTN.y * pk - ink_h) * 0.5), Color.WHITE, 
		FOOT_BTN.x * SKIP_LABEL_SPAN * pk * _tower.TEXT_SCALE / _tower.SCALE, 
		_tower.fit_font(label, f, cap))
	if not met:
		var bux: Texture2D = load("res://assets/ui/bux.png")
		if bux != null:
			var bs: = Sprite2D.new()
			bs.texture = bux
			bs.centered = false


			bs.scale = Vector2(pk, pk)
			bs.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			bs.position = Vector2(FOOT_BTN.x * SKIP_ICON_X * pk, 
				(FOOT_BTN.y * pk - bux.get_size().y * pk) * 0.5)
			btn.add_child(bs)








func sub_box_under(title_lines: int) -> Rect2:
	var box: = SUB_BOX
	box.position.y -= float(title_lines - 1) * 30.0 * LINE_STEP
	return box



func _corner(host: Control, pk: float, art: String, at: Vector2, act: Callable) -> void :
	var btn: = Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.position = Vector2(at.x, _up(at.y + BTN.y)) * pk
	btn.size = BTN * pk
	btn.set_meta("ia_corner", art)
	btn.pressed.connect(act)
	host.add_child(btn)
	var tex: Texture2D = load("res://assets/ui/assignments/%s.png" % art)
	if tex != null:
		var sp: = Sprite2D.new()
		sp.texture = tex
		sp.centered = false
		sp.scale = Vector2(pk, pk)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		btn.add_child(sp)


func _at(host: Control, pk: float, art: String, at: Vector2) -> Sprite2D:
	var tex: Texture2D = load("res://assets/ui/assignments/%s.png" % art)
	if tex == null:
		return null
	var sp: = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.scale = Vector2(pk, pk)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.position = at * pk
	host.add_child(sp)
	return sp























func _boxed(host: Control, box: Rect2, text: String, ink: Color, font: int, pk: float, 
		max_lines: = 1) -> int:
	var span: float = box.size.x * pk * _tower.TEXT_SCALE / _tower.SCALE
	var px: int = int(round(float(font) * pk))
	var top: float = _up(box.position.y + box.size.y) * pk
	if max_lines <= 1:
		_tower._text(host, text, Vector2(box.position.x * pk, top), ink, span, 
			_tower.fit_font(text, px, span))
		return 1


	var inner: float = (box.size.x - WRAP_INSET * 2.0) * pk * _tower.TEXT_SCALE / _tower.SCALE
	var lines: PackedStringArray = _tower.wrap_lines(text, px, inner)
	while lines.size() > max_lines and px > 8:
		px = maxi(8, int(round(float(px) * _tower.TEXT_FIT_STEP)))
		lines = _tower.wrap_lines(text, px, inner)
	var step: float = float(px) * LINE_STEP
	for i in lines.size():
		_tower._text(host, lines[i], 
			Vector2((box.position.x + WRAP_INSET) * pk, top + step * float(i)), ink, inner, px)
	return lines.size()





























const STORY_BUBBLE: = Vector2(606, 499)
const STORY_FIT: = 0.8
const STORY_NAME_BOX: = Rect2(30, 420, 546, 55)
const STORY_TEXT_BOX: = Rect2(30, 135, 546, 270)
const STORY_BTN_Y: = 45.0
const STORY_BTN_LABEL: = Rect2(15, 20, 250, 55)



const STORY_NAME_FONT: = 41
const STORY_FONT: = 41
const STORY_LINE: = 40.0
const STORY_BTN_FONT: = 34

const STORY_HOLO_SCALE: = 3.0

const STORY_HOLO_LIFT: = 5.0
const STORY_FLOAT_SECS: = 2.0

func _story(row: Dictionary) -> void :

	Sound.play("assignmentsDialogue")



	var giver: = int(row.get("giver", 0))
	var variant: int = absi(hash(str(row.get("uid", "")))) % 4
	var met: bool = ImpAssign.has_all_reqs(row, _tower.crafting_qty)
	var key: = "ImpAssignStory%s_%d_%d" % ["End" if met else "", giver, variant]
	var text: String = _tower.loc(key, "")
	if text == "":
		return

	var vp: Vector2 = _tower.ui_vp()
	var sheet: = Control.new()
	sheet.set_meta("ia_story", true)
	sheet.size = vp
	sheet.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(sheet)





	var hidden: Array = []
	for c_h in (_page as Node).get_children():
		if (c_h as Node).has_meta("ia_panel"):
			(c_h as CanvasItem).visible = false
			hidden.append(c_h)
	sheet.tree_exiting.connect( func() -> void :
		for c_s in hidden:
			if is_instance_valid(c_s):
				(c_s as CanvasItem).visible = true)





	var holo_top: float = vp.y * 0.55
	var k: float = _tower.SCALE * 0.5 * STORY_HOLO_SCALE
	var holo: = Anim.new()
	if holo.play("tower", "crafting_hologram_blue", _tower.HOLO_DELAY, k):
		var hs: Vector2 = holo.frame_size() * k
		var foot: float = _tower.HUD_BAR_H * (_tower.ui_u()) * 0.1
		holo_top = vp.y - foot - hs.y
		holo.position = Vector2(roundf((vp.x - hs.x) * 0.5), roundf(holo_top))
		holo.set_meta("story_holo", true)
		sheet.add_child(holo)
		var holo_tex: Texture2D = load("res://assets/ui/tower/impAssign_giver_%d.png" % giver)
		if holo_tex == null:
			holo_tex = load("res://assets/ui/tower/impAssign_giver_default.png")
		if holo_tex != null:
			var hsp: = Sprite2D.new()
			hsp.texture = holo_tex
			hsp.centered = false
			hsp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST




			hsp.scale = Vector2(k, k)
			hsp.modulate = AssignmentView.STATUS_INK.get(0, AssignmentView.STATUS_INK_DEFAULT)
			hsp.set_meta("story_giver", true)
			holo.add_child(hsp)

			var tw: = hsp.create_tween().set_loops()
			tw.tween_property(hsp, "position:y", - STORY_HOLO_LIFT * k, STORY_FLOAT_SECS)
			tw.tween_property(hsp, "position:y", STORY_HOLO_LIFT * k, STORY_FLOAT_SECS)


	var btex: Texture2D = load("res://assets/ui/assignments/assignment_text_bubble.png")
	if btex == null:
		sheet.queue_free()
		_tower.ask("kCraftingQuestLayerTitle", "Imperial Assignments", text, func() -> void : pass)
		return
	var bk: float = (vp.x / STORY_BUBBLE.x) * STORY_FIT
	var bs: Vector2 = STORY_BUBBLE * bk



	var bat: = Vector2(roundf((vp.x - bs.x) * 0.5), roundf(holo_top - bs.y))
	var bsp: = Sprite2D.new()
	bsp.texture = btex
	bsp.centered = false
	bsp.scale = Vector2(bk, bk)
	bsp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bsp.position = bat
	sheet.add_child(bsp)

	var put: = func(box: Rect2, body: String, font: int, ink: Color) -> void :
		var w: float = box.size.x * bk * _tower.TEXT_SCALE / _tower.SCALE
		var lines: PackedStringArray = _tower.wrap_lines(body, font, w)
		var block: float = float(lines.size()) * STORY_LINE
		var top: float = STORY_BUBBLE.y - box.position.y - box.size.y\
		+ (box.size.y - block) * 0.5
		for n in lines.size():
			_tower._text(sheet, lines[n], 
				bat + Vector2(box.position.x * bk, (top + float(n) * STORY_LINE) * bk), 
				ink, w, font)
	put.call(STORY_NAME_BOX, _tower.loc("giver_name_%d" % giver, ""), STORY_NAME_FONT, Color.WHITE)
	put.call(STORY_TEXT_BOX, text, STORY_FONT, Color.WHITE)


	var btn_tex: Texture2D = load("res://assets/ui/dialog/dialog_large_button.png")
	var label: String = _tower.loc("kCollectReward", "COLLECT REWARD") if met\
	else _tower.loc("kTContinue", "CONTINUE")
	if btn_tex != null:
		var bsz: Vector2 = btn_tex.get_size() * bk
		var bpos: = bat + Vector2((bs.x - bsz.x) * 0.5, 
			(STORY_BUBBLE.y - STORY_BTN_Y) * bk - bsz.y)
		var btn: = Button.new()
		btn.flat = true
		btn.focus_mode = Control.FOCUS_NONE
		btn.position = bpos
		btn.size = bsz
		btn.set_meta("no_spend", true)
		btn.pressed.connect( func() -> void : sheet.queue_free())
		sheet.add_child(btn)
		var bsp2: = Sprite2D.new()
		bsp2.texture = btn_tex
		bsp2.centered = false
		bsp2.scale = Vector2(bk, bk)
		bsp2.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		btn.add_child(bsp2)
		_tower._text(sheet, label, 
			bpos + Vector2(STORY_BTN_LABEL.position.x * bk, 
				(btn_tex.get_size().y - STORY_BTN_LABEL.position.y - STORY_BTN_LABEL.size.y) * bk), 
			Color.WHITE, STORY_BTN_LABEL.size.x * bk * _tower.TEXT_SCALE / _tower.SCALE, 
			STORY_BTN_FONT)













func _open_maker(fid: int) -> void :
	for i in (_tower._floors as Array).size():
		var lg = _tower._floors[i]["logic"]
		if lg != null and lg.is_imperial() and BuildRules.fid_of(str(lg.floor_uid)) == fid:
			close()
			_tower._open_stocking(lg, i)
			return
func _wait_text() -> String:
	var secs: float = _tower.assignment_slot_wait(_slot) * FloorLogic.TIME_SCALE
	if secs >= 3600.0:
		return "READY IN %dH %dM" % [int(secs / 3600.0), int(secs / 60.0) % 60]
	if secs >= 60.0:
		return "READY IN %dM" % int(secs / 60.0)
	return "READY IN LESS THAN A MINUTE"





func _deliver() -> void :




	var row: Dictionary = _tower.assignment_in(_slot)
	var paid: Dictionary = _tower.deliver_assignment(_slot)
	if paid.is_empty():
		refresh()
		return
	Sound.play("imperialFloorReward")
	refresh()
	_say_complete(row)








func _say_complete(row: Dictionary) -> void :
	var rewards: Array = row.get("reward", [])
	if rewards.is_empty():
		return
	var rw: Dictionary = rewards[0]
	var body: String = _tower.loc("kMissionCompleteCargo", 
		"Your reward has been delivered to the Cargo Bay.")
	match Reward.kind_of(rw):
		Reward.Kind.COINS:
			body = _tower.loc("kMissionCompleteCredits", 
				"You have been rewarded %1$i Imperial Credits for completing the assignment.")\
				.replace("%1$i", _tower._commas(Reward.qty_of(rw)))
		Reward.Kind.BUX:
			body = _tower.loc("kMissionCompleteBux", 
				"You have been rewarded %1$i Imperial Bux for completing the assignment.")\
				.replace("%1$i", str(Reward.qty_of(rw)))
	_tower.tell(_tower.loc("kGratsMissionCompletionTitle", "Assignment Complete"), body)











func _skip() -> void :
	var cost: int = int(_tower.assignment_in(_slot).get("skip", 0))
	_tower.ask("kUnlockTitle", "Unlock?", 
		_tower.loc("kSkipCraftingConfirm", "Skip Imperial Assignment for %d bux?")
			.replace("%d", str(cost)), 
		func() -> void :
			if _tower.skip_assignment(_slot):
				refresh())


func close() -> void :
	closed.emit()
	queue_free()


















func _reward_extras(paid: Dictionary) -> String:
	var parts: Array = []
	if int(paid["costumes"]) > 0:
		var one: String = _tower.loc("kSpecialCostume", "Special Costume").to_upper()
		parts.append(one if int(paid["costumes"]) == 1
			else "%d x %s" % [int(paid["costumes"]), one])
	for owed in (paid["unpaid"] as Array):
		parts.append(str(owed).to_upper() + " (NOT YET BUILT)")
	return " + ".join(parts)




func _reward_text(row: Dictionary) -> String:
	var paid: Dictionary = ImpAssign.rewards_of(row)
	var parts: Array = []
	if int(paid["coins"]) > 0:
		parts.append(_tower._commas(int(paid["coins"])))
	if int(paid["bux"]) > 0:
		parts.append("%d BUX" % int(paid["bux"]))
	for v_any in (paid["vips"] as Array):
		parts.append(Vip.name_of(int(v_any), _tower).to_upper())
	var extra: String = _reward_extras(paid)
	if extra != "":
		parts.append(extra)
	return " + ".join(parts) if not parts.is_empty() else "-"










func _help() -> void :

	Sound.play("assignmentsInstructions")
	_tower.open_help("CraftingQuest")
