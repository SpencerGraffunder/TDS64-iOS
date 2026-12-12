extends RefCounted
class_name DeathStar





















const STAGES: = 9




static func table_size(tower: Node) -> int:
	return (tower._by_uid as Dictionary).size()



static func owned(tower: Node) -> int:
	return (tower._save.built as Array).size()


static func stage_for(tower: Node) -> int:
	return stage_of(owned(tower), table_size(tower))


static func stage_of(owned_n: int, table_n: int) -> int:
	var band: int = int(table_n / STAGES)
	if band <= 0:
		return 1
	var s: int = int(owned_n / band) + 1
	return 9 if s > 8 else s
