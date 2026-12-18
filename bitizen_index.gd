extends RefCounted
class_name BitizenIndex


















var all: Array[BitizenInfo] = []

var _by_home: = {}
var _by_work: = {}


var _ignore: = false


func clear() -> void :
	all.clear()
	_by_home.clear()
	_by_work.clear()


















func add(b: BitizenInfo) -> BitizenInfo:
	b.assign_dream_floor()
	all.append(b)
	if not _ignore:
		_link(b)
	return b


func remove(b: BitizenInfo) -> void :
	all.erase(b)
	if not _ignore:
		rebuild()


func rebuild() -> void :
	_by_home.clear()
	_by_work.clear()
	for b in all:
		_link(b)


func _link(b: BitizenInfo) -> void :
	if b.home_floor != BitizenInfo.NONE:
		_by_home.get_or_add(b.home_floor, []).append(b)
	if b.work_floor != BitizenInfo.NONE:
		_by_work.get_or_add(b.work_floor, []).append(b)



func for_home_floor(floor_index: int) -> Array:
	return _by_home.get(floor_index, [])



func for_work_floor(floor_index: int) -> Array:
	return _by_work.get(floor_index, [])


func set_home(b: BitizenInfo, floor_index: int) -> void :
	b.home_floor = floor_index
	if not _ignore:
		rebuild()


func set_work(b: BitizenInfo, floor_index: int) -> void :
	b.work_floor = floor_index
	if not _ignore:
		rebuild()



func unemployed() -> Array:
	var out: Array = []
	for b in all:
		if b.work_floor == BitizenInfo.NONE:
			out.append(b)
	return out



func to_array(resolve: = Callable()) -> Array:
	var out: Array = []
	for b in all:
		out.append(b.to_dict(resolve))
	return out









func load_array(rows: Array, resolve: = Callable()) -> int:
	clear()
	_ignore = true
	var assigned: = 0
	for r in rows:
		var b: = BitizenInfo.from_dict(r, resolve)
		var before: = b.dream_floor
		add(b)
		if before <= -1 and b.dream_floor > -1:
			assigned += 1
	_ignore = false
	rebuild()
	return assigned
