extends RefCounted
class_name BitCard




































const BIT_BOX: = Vector2(132.0, 152.0)
const INFO_BOX: = Vector2(485.0, 152.0)
const ROW_PITCH: = 152.0








const BIT_AT: = Vector2(BIT_BOX.x * 0.5 + 5.0, 30.0)









const BIT_SCALE: = 4.5


const NAME_BOX: = Rect2(6, 98, 300, 29)
const JOB_LABEL: = Rect2(6, 58, 190, 30)
const JOB_VALUE: = Rect2(6, 25, 190, 30)


const JOB_NONE: = Rect2(6, 25, 190, 62)
const DREAM_LABEL: = Rect2(225, 58, 210, 30)
const DREAM_VALUE: = Rect2(225, 25, 210, 30)








const CAT_X: = 460.0
const CAT_DX: = 33.0
const CAT_Y: = 98.0
const COUNT_BOX: = Rect2(0, 102, 28, 25)

const NAME_FONT: = 50
const ROW_FONT: = 37



const NAME_INK: = Color8(191, 241, 255)

const LABEL_INK: = Color8(130, 165, 178)

const NO_JOB_INK: = Color8(205, 220, 226)




const DIGIT_DARK: = Color8(28, 34, 62)


static func _up(y: float) -> float:
	return INFO_BOX.y - y




static func draw(tower: Node, u: float, row: Node, info: Node, who: BitizenInfo, 
		lit: int, job_key: String, cat_x: = CAT_X) -> void :
	var body: Node2D = tower.make_worker(who.to_worker())
	if body != null:
		body.scale = Vector2(BIT_SCALE * u, BIT_SCALE * u)
		body.position = Vector2(BIT_AT.x - 12.0 * BIT_SCALE, 
			_up(BIT_AT.y) - 24.0 * BIT_SCALE) * u
		body.set_meta("bit_card_body", true)
		row.add_child(body)
	if info == null:
		return



	info.set_meta("bit_card_info", true)
	var name_node: Node2D = tower._text(info, who.full_name(), 
		Vector2(NAME_BOX.position.x, _up(NAME_BOX.position.y + NAME_BOX.size.y)) * u, 
		NAME_INK, 0.0, NAME_FONT)
	if name_node != null:
		name_node.set_meta("bit_card_name", true)


	for i in 4:
		var c_i: int = 3 - i
		var x: float = cat_x - float(i) * CAT_DX
		var plate: String = "hire_cat_%d_box" % c_i if c_i == lit else "hire_cat_default_box"
		var tex: Texture2D = load("res://assets/ui/bitlist/%s.png" % plate)
		if tex != null:
			var sp: = Sprite2D.new()
			sp.texture = tex
			sp.centered = false
			sp.scale = Vector2(u, u)
			sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

			sp.position = Vector2(x - 2.5 - tex.get_size().x, 
				_up(CAT_Y + tex.get_size().y)) * u
			info.add_child(sp)













		var plate_h: float = tex.get_size().y if tex != null else COUNT_BOX.size.y
		var digit_ink: float = float(ROW_FONT) / u
		tower._text(info, str(Rand48.skill_for(who.seed_value, c_i)), 
			Vector2(x - 31.0, _up(CAT_Y + plate_h * 0.5) - digit_ink * 0.5) * u, 
			DIGIT_DARK if c_i == lit else tower.HEADER_TEXT_BY_TYPE.get(c_i, Color.WHITE), 
			COUNT_BOX.size.x * u * tower.TEXT_SCALE / tower.SCALE, ROW_FONT)

	_job_lines(tower, u, info, who, job_key)




static func _job_lines(tower: Node, u: float, info: Node, who: BitizenInfo, 
		job_key: String) -> void :
	var employed: bool = who.work_floor != BitizenInfo.NONE\
	and who.work_floor < (tower._floors as Array).size()
	if employed:
		var lg: Node = tower._floors[who.work_floor]["logic"]
		_boxed(tower, u, info, tower.loc(job_key, "Current Job:"), JOB_LABEL, LABEL_INK)
		_boxed(tower, u, info, str(lg.floor_name).to_upper(), JOB_VALUE, 
			tower.HEADER_TEXT_BY_TYPE.get(int(lg.floor_type), Color.WHITE))
	else:
		_boxed(tower, u, info, tower.loc("kUnemployed", "UNEMPLOYED"), JOB_NONE, NO_JOB_INK)




	_boxed(tower, u, info, tower.loc("kDreamJob:", "Dream Job:"), DREAM_LABEL, LABEL_INK)
	var dream: = BuildRules.name_of_fid(who.dream_floor)
	if dream != "":
		_boxed(tower, u, info, dream.to_upper(), DREAM_VALUE, 
			tower.HEADER_TEXT_BY_TYPE.get(BuildRules.type_of_fid(who.dream_floor), Color.WHITE))











static func _boxed(tower: Node, u: float, info: Node, text: String, box: Rect2, 
		ink: Color) -> void :
	var ink_h: float = float(ROW_FONT) / u
	var y: float = _up(box.position.y + box.size.y) + (box.size.y - ink_h) * 0.5
	tower._text(info, text, Vector2(box.position.x, y) * u, ink, 0.0, ROW_FONT)
