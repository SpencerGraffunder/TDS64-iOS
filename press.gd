extends RefCounted
class_name Press






















const SUFFIXES: = ["_down", "_pressed", "_on"]







static func wire(btn: BaseButton, sp: Sprite2D) -> bool:
	if btn == null or sp == null or sp.texture == null:
		return false
	var path: String = str(sp.texture.resource_path)
	if not path.ends_with(".png"):
		return false
	var stem: String = path.substr(0, path.length() - 4)
	for suf in SUFFIXES:
		var down: String = stem + suf + ".png"
		if not ResourceLoader.exists(down):
			continue
		var tex: Texture2D = load(down)
		if tex == null:
			continue
		var up: Texture2D = sp.texture



		btn.button_down.connect( func() -> void :
			if not btn.disabled:
				sp.texture = tex)
		btn.button_up.connect( func() -> void :
			sp.texture = up)


		btn.tree_exiting.connect( func() -> void :
			if is_instance_valid(sp):
				sp.texture = up)
		return true
	return false








static func wire_all(root: Node) -> int:
	var n: = 0
	for b in _buttons(root):
		var sp: Sprite2D = null
		for c in b.get_children():
			if c is Sprite2D:
				sp = c
				break
		if sp != null and wire(b, sp):
			n += 1
	return n


static func _buttons(n: Node) -> Array:
	var out: Array = []
	if n is BaseButton:
		out.append(n)
	for c in n.get_children():
		out.append_array(_buttons(c))
	return out
























static func hit_area(parent: Control, btn: BaseButton, size: Vector2) -> Button:
	if parent == null or btn == null or size.x <= 0.0 or size.y <= 0.0:
		return null
	var pad: = Button.new()
	pad.flat = true
	pad.focus_mode = Control.FOCUS_NONE
	pad.size = size
	parent.add_child(pad)
	parent.move_child(pad, 0)



	pad.button_down.connect( func() -> void :
		if not btn.disabled:
			btn.button_down.emit())
	pad.button_up.connect( func() -> void :
		if not btn.disabled:
			btn.button_up.emit())
	pad.pressed.connect( func() -> void :
		if not btn.disabled:
			btn.pressed.emit())
	return pad
