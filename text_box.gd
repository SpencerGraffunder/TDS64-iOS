extends RefCounted
class_name TextBox

























const CAP_PER_SCALE: = 8.5

const INK: = 0.714


const INKLINE: = 0.91

const LINE_PITCH: = 1.0





const BASELINE_DROP: = 0.154

const FIT_STEP: = 0.95
const FIT_STEPS: = 12




static func at(cocos: Vector2, size: Vector2, anchor: Vector2, box: Vector2) -> Vector2:
	return Vector2(cocos.x - anchor.x * size.x, 
		box.y - cocos.y - (1.0 - anchor.y) * size.y)



static func rect(r: Rect2, box_h: float) -> Rect2:
	return Rect2(r.position.x, box_h - r.position.y - r.size.y, r.size.x, r.size.y)



static func font_for(sc: float, u: float) -> int:
	return maxi(1, int(roundf(sc * CAP_PER_SCALE * u / INK)))





static func width(tower: Node, art: float, u: float) -> float:
	return art * u * tower.TEXT_SCALE / tower.SCALE




static func boxed(tower: Node, parent: Node, r: Rect2, text: String, col: Color, sc: float, 
		u: float, box_h: float) -> void :
	if text == "":
		return
	var g: = rect(r, box_h)
	var font: = font_for(sc, u)
	var lines: = PackedStringArray()
	for _i in FIT_STEPS:






		lines = PackedStringArray()
		for para_any in ConfirmDialog.paragraphs(text):
			lines.append_array(tower.wrap_lines(str(para_any), font, 
				width(tower, g.size.x, u)))
		var tall: float = float(lines.size()) * float(font) * LINE_PITCH / u
		var wide: = 0.0
		for l in lines:
			wide = maxf(wide, tower._text_width(l, font))
		if tall <= g.size.y and wide <= width(tower, g.size.x, u):
			break
		font = maxi(1, int(roundf(float(font) * FIT_STEP)))
	var pitch: float = float(font) * LINE_PITCH / u
	var cap: float = float(font) * INK / u
	var one: bool = lines.size() == 1
	var span: float = (float(lines.size()) - 1.0) * pitch\
	+ (cap if one else float(font) * INKLINE / u)
	var top: float = g.position.y + (g.size.y - span) * 0.5\
	+ (float(font) / u * BASELINE_DROP if one else 0.0)
	for i in lines.size():
		tower._text(parent, lines[i], 
			(Vector2(g.position.x, top + float(i) * pitch) * u).round(), col, 
			width(tower, g.size.x, u), font)
