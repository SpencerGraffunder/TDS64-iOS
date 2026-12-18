extends CanvasLayer
class_name InventoryView
















signal closed










const ROW: = Vector2(618.0, 152.0)






const ROW_TOP: = 1.4
const ROW_GAP: = 0.0

const ICON_CELL: = 132.0
const ICON: = 74.0

const NAME_INK_TOP: = 24.6
const NAME_MID: = 363.7
const QTY_INK_TOP: = 85.1
const QTY_X: = 142.3

const NAME_FONT: = 58
const QTY_FONT: = 58


const QTY_INK: = Color.WHITE

var _tower: Node
var _u: = 1.0
var _panel: Control
var _col: VBoxContainer
var _bar: = 0.0
var _key: = ""


func open(tower: Node) -> void :
	_tower = tower
	_u = tower.ui_u()
	layer = 26
	tower.add_child(self)



	var vp: Vector2 = tower.ui_vp()
	var bg_root: = Control.new()
	tower.fit_screen_bg(bg_root)
	add_child(bg_root)
	var root: = Control.new()
	root.size = vp
	root.position = tower.ui_origin()
	add_child(root)




	GlowBackground.make(bg_root, tower)



	_bar = _tower._title_bar(bg_root, _tower.loc("kCraftingInventory", "Assignments Inventory"))
	_panel = root
	_fill()




func rows() -> Array:
	var out: Array = []
	for key_any in (_tower._save.crafting as Dictionary):
		var key: = str(key_any)
		var qty: = int((_tower._save.crafting as Dictionary)[key])
		if qty <= 0:
			continue
		var parts: = key.split(":")
		if parts.size() != 2:
			continue
		var fid: = int(parts[0])
		var slot: = int(parts[1])
		out.append({"name": _name_of(fid, slot), "qty": qty, "fid": fid, "slot": slot})
	out.sort_custom( func(a, b) -> bool:
		if int(a["qty"]) != int(b["qty"]):
			return int(a["qty"]) > int(b["qty"])
		return str(a["name"]) < str(b["name"]))
	return out




func _name_of(fid: int, slot: int) -> String:
	return _tower.item_name(fid, slot)


func _state_key() -> String:
	return str(_tower._save.crafting)


func _fill() -> void :
	_key = _state_key()
	var vp: Vector2 = _tower.ui_vp()
	_col = StockingView.make_scroller(_panel, Vector2(0.0, (_bar + ROW_TOP) * _u), 
		Vector2(vp.x, vp.y - (_bar + ROW_TOP) * _u - _tower.HUD_BAR_H * _u), 
		int(ROW_GAP * _u))




	for r_any in rows():
		_row(r_any)
	Press.wire_all(self)


func _row(r: Dictionary) -> void :
	var holder: = Control.new()
	holder.custom_minimum_size = Vector2(ROW.x, ROW.y) * _u
	holder.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	holder.mouse_filter = Control.MOUSE_FILTER_PASS
	_col.add_child(holder)

	var plate: Texture2D = load("res://assets/ui/bitlist/bit_list_picker_box.png")
	if plate != null:
		var bg: = Sprite2D.new()
		bg.texture = plate
		bg.centered = false
		bg.scale = Vector2(_u, _u)
		bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		holder.add_child(bg)







	var icon: AtlasTexture = _tower.item_icon(int(r["fid"]), int(r["slot"]))
	if icon != null:
		var sp: = Sprite2D.new()
		sp.texture = icon
		sp.centered = false
		var k: float = ICON / maxf(icon.region.size.y, 1.0)
		sp.scale = Vector2(k * _u, k * _u)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sp.position = Vector2((ICON_CELL - icon.region.size.x * k) * 0.5, 
			(ROW.y - ICON) * 0.5) * _u
		holder.add_child(sp)


	_tower._text(holder, str(r["name"]), Vector2(0.0, NAME_INK_TOP * _u), Color.WHITE, 
		NAME_MID * 2.0 * _u * _tower.TEXT_SCALE / _tower.SCALE, NAME_FONT)






	_tower._text(holder, 
		_tower.loc("kQTY: I", "QTY: %1$i").replace("%1$i", str(int(r["qty"]))), 
		Vector2(QTY_X * _u, QTY_INK_TOP * _u), QTY_INK, 0.0, QTY_FONT)


func _process(_delta: float) -> void :
	if _state_key() != _key:
		if _col != null and is_instance_valid(_col):
			_col.get_parent().queue_free()
		_fill()


func close() -> void :
	closed.emit()
	queue_free()
