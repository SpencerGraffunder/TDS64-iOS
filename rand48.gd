extends RefCounted
class_name Rand48















const A: = 25214903917
const C: = 11
const MASK: = 281474976710655

var _x: = 0


func seed48(s: int) -> void :


	_x = ((s & 4294967295) << 16 | 13070) & MASK



func lrand48() -> int:
	_x = (A * _x + C) & MASK
	return _x >> 17























static func skill_for(seed_value: int, category: int, bonus: = 0) -> int:
	var r: = Rand48.new()
	r.seed48(category * seed_value + seed_value)
	return mini(r.lrand48() % 10 + bonus, 9)





const MONTH_DAYS: = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]










const BIRTHDAY_SALT: = 10775





























static func birthday_for(seed_value: int) -> Vector2i:
	var r: = Rand48.new()
	r.seed48(BIRTHDAY_SALT * seed_value + seed_value)
	var month: int = (r.lrand48() * 12) >> 31
	var day: int = (r.lrand48() * int(MONTH_DAYS[month])) >> 31
	return Vector2i(month + 1, day + 1)





static func date_stamp(d: Dictionary) -> int:
	return int(d["year"]) * 10000 + int(d["month"]) * 100 + int(d["day"])


static func is_birthday(seed_value: int, d: Dictionary) -> bool:
	var b: = Rand48.birthday_for(seed_value)
	return date_stamp(d) % 10000 == b.x * 100 + b.y
