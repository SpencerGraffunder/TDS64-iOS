extends RefCounted
class_name SpawnDeck















































































const PATH: = "res://data/SpawnDeck.json"


const ORDINARY: = 0
const UNIQUE: = -1



const CATCHUP_KIND: = Vip.Kind.DECORATOR
const CATCHUP_EVERY_DAYS: = 10
const CATCHUP_MAX: = 2

static var _rows: Array = []


static func all() -> Array:
	if _rows.is_empty():
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if d is Array:
			_rows = d
		elif d is Dictionary:
			for k in ["spawndeck", "SpawnDeck", "rows"]:
				if (d as Dictionary).has(k):
					_rows = (d as Dictionary)[k]
					break
	return _rows




static func card_qty(row: Dictionary, tier: int, now_ms: = 0) -> int:
	var n: int = int(row.get("cards", 0)) + int(floor(float(tier) * float(row.get("elvUpg", 0.0))))
	var from: int = int(row.get("start", 0))
	var to: int = int(row.get("end", 0))
	if to > from and now_ms >= from and now_ms < to:
		n += int(row.get("evtBonus", 0))
	return maxi(0, n)












static func catchup_cards(event_day: int) -> int:
	if event_day < 0:
		return 0
	return mini(CATCHUP_MAX, event_day / CATCHUP_EVERY_DAYS)






static func counts(tier: int, now_ms: = 0, event_day: = -1) -> Dictionary:
	var out: = {}
	for row_any in all():
		var row: Dictionary = row_any
		out[int(row.get("spawnType", 0))] = card_qty(row, tier, now_ms)

	var extra: = catchup_cards(event_day)
	if extra > 0:
		out[CATCHUP_KIND] = int(out.get(CATCHUP_KIND, 0)) + extra
	return out



static func build(tier: int, rng: RandomNumberGenerator = null, now_ms: = 0, 
		event_day: = -1) -> Array:
	var deck: Array = []
	var qty: = counts(tier, now_ms, event_day)
	for kind in qty:
		for _i in int(qty[kind]):
			deck.append(int(kind))

	if rng == null:
		deck.shuffle()
	else:
		for i in range(deck.size() - 1, 0, -1):
			var j: int = rng.randi_range(0, i)
			var t: int = deck[i]
			deck[i] = deck[j]
			deck[j] = t
	return deck
