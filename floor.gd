extends Node2D
class_name FloorLogic



















signal coins_earned(amount: int)




signal customer_arrived()

const QTY_MULTIPLIER: = 10.0
const RANK_STEP: = 0.1

const UPGRADE_STATIC: = 2.0
const UPGRADE_LINEAR: = 1.0

const BUX_MINUTE_WORTH: = 30.0

const BUX_STOCK_WORTH: = 1000.0


















static var FULL_STOCK_BUX_CHANCE_PCT: = 0.3



const FULL_STOCK_BUX_PRIZE: = 1
const FRENZY_CHANCE_PCT: = 15.0
const FRENZY_CUSTOMERS: = 50


const CRAFT_STATIC: = 100.0
const CRAFT_MULT: = 0.0
const CRAFT_EXP: = 1.66
const CRAFT_HURRY_STATIC: = 0.0
const CRAFT_HURRY_MULT: = 0.0166
const CRAFT_HURRY_EXP: = 0.0





















const SHIP_TIME_SCALE: = 1.0
static var TIME_SCALE: = SHIP_TIME_SCALE



static var STOCKING_FROZEN: = false









const LOGIC_TICK: = 2.0
const CUSTOMER_SPAWN_SECONDS: = 6.0

enum State{EMPTY, DELIVERING, READY, SELLING}

var floor_name: = ""

var floor_uid: = ""
var rank: = 1
var floor_type: = 0














var dream_jobbers: = 0
var last_evict_dream_level: = -1









var workers: Array = []
var products: Array = []
var slots: Array = []



var cust_boost: = 0
var _customer_t: = 0.0
var _next_customer: = 0.0


var popularity: = 1.0


















const RESIDENT_SLOTS: = 5

func setup(f: Dictionary, _unused: = []) -> void :
	floor_name = f.get("name", "?")
	floor_uid = str(f.get("uid", ""))
	floor_type = int(f.get("type", 0))
	products = []
	if is_residential():




		return
	var raw: Array = f.get("product", [])
	for i in raw.size():
		var minutes: = float(raw[i].get("value", 0))
		products.append({
			"name": raw[i].get("name", "?"), 
			"value": minutes, 
			"minutes": minutes, 
		})
		slots.append({"state": State.EMPTY, "units": 0, "started_at": 0.0, "frac": 0.0})



func skill_of(w: Dictionary, category: int) -> int:
	if w.has("seed"):
		return Rand48.skill_for(int(w["seed"]), category)
	var sk: Array = w.get("skills", [])
	return int(sk[category]) if category < sk.size() else 0




func total_skill() -> int:
	var t: = 0
	for w in workers:
		t += skill_of(w, floor_type)
	return t


















func effective_minutes(i: int) -> float:
	var base: float = products[i]["minutes"]
	return maxf(1.0, float(int(base - total_skill() * base / 100.0)))




func staffed_slots() -> int:





	if is_imperial():
		return products.size()
	return mini(workers.size(), products.size())







func quick_sell_cost(i: int) -> int:
	if i >= slots.size() or slots[i]["state"] != State.SELLING:
		return 0
	return maxi(1, int(ceil(float(slots[i]["units"]) / BUX_STOCK_WORTH)))







func quick_sell(i: int) -> int:
	if i >= slots.size() or slots[i]["state"] != State.SELLING:
		return 0
	var units: = int(slots[i]["units"])
	if units <= 0:
		return 0
	slots[i]["units"] = 0
	slots[i]["state"] = State.EMPTY
	slots[i]["frac"] = 0.0
	var paid: = units * unit_price(i)
	coins_earned.emit(paid)
	return paid










func hurry_cost(i: int) -> int:
	if i >= slots.size() or slots[i]["state"] != State.DELIVERING:
		return 0
	return maxi(1, int(ceil(left(i) / (BUX_MINUTE_WORTH * 60.0))))








































var celeb_at: = 0.0


func start_celeb_rush() -> void :
	celeb_at = Time.get_unix_time_from_system()
	cust_boost = Vip.CELEB_RUSH_BOOST




func in_rush() -> bool:
	if celeb_at <= 0.0:
		return false
	return Time.get_unix_time_from_system() - celeb_at <= Vip.CELEB_RUSH_SECONDS



func buy_out(i: int) -> int:
	return quick_sell(i)






















func craft_hurry_cost(i: int) -> int:
	if i >= slots.size() or slots[i]["state"] != State.DELIVERING:
		return 0
	var mins: float = floorf(left(i) / 60.0)
	if mins < 0.0:
		mins = 1.0
	var v: float = CRAFT_HURRY_STATIC + mins * CRAFT_HURRY_MULT + pow(mins, CRAFT_HURRY_EXP)
	return int(v) if v > 0.0 else 0



func finish_now(i: int) -> bool:
	if i >= slots.size() or slots[i]["state"] != State.DELIVERING:
		return false
	set_left(i, 0.0)
	slots[i]["state"] = State.READY
	return true






func upgrade_cost() -> int:
	return int(UPGRADE_STATIC + float(rank + 1 - 1) * UPGRADE_LINEAR)











var num_dreamers: = 0













func dreamer_slot(i: int) -> bool:
	return i < num_dreamers






func capacity(i: int) -> int:
	var qty: = base_capacity(i)
	return qty * 2 if dreamer_slot(i) else qty
















func base_capacity(i: int) -> int:
	if i >= products.size():
		return 0
	var base: float = products[i]["value"] * QTY_MULTIPLIER
	return int(round(base * (1.0 + RANK_STEP * (rank - 1))))




signal crafted(slot: int)




func is_ordering() -> bool:
	for sl in slots:
		if sl["state"] == State.DELIVERING:
			return true
	return false


func place_order(i: int) -> bool:
	if i >= slots.size() or slots[i]["state"] != State.EMPTY:
		return false




	if is_ordering():
		return false
	if not is_imperial() and i >= staffed_slots():
		return false
	slots[i]["state"] = State.DELIVERING
	set_left(i, effective_minutes(i) * 60.0)














	if not is_imperial():
		Sound.play("productionStarted")
	return true











signal fully_stocked(coins: int)



















signal full_stock_bux(bux: int)



signal restocked(slot: int)

signal frenzy_started(customers: int)







































func pay_frenzy() -> void :
	cust_boost = maxi(cust_boost, FRENZY_CUSTOMERS)


signal ran_dry()


func is_fully_stocked() -> bool:
	if slots.is_empty():
		return false
	for i in slots.size():
		if slots[i]["state"] != State.SELLING or int(slots[i]["units"]) <= 0:
			return false
	return true



func collect(i: int) -> bool:
	if i >= slots.size() or slots[i]["state"] != State.READY:
		return false



	if is_imperial():
		slots[i]["state"] = State.EMPTY
		slots[i]["units"] = 0
		slots[i]["started_at"] = 0.0
		crafted.emit(i)
		return true

	var was_full: = is_fully_stocked()
	slots[i]["state"] = State.SELLING
	slots[i]["units"] = capacity(i)
	restocked.emit(i)



	if not was_full and is_fully_stocked():
		var total: = 0
		for sl in slots:
			total += int(sl["units"])


		if randf() * 100.0 < FULL_STOCK_BUX_CHANCE_PCT:
			full_stock_bux.emit(FULL_STOCK_BUX_PRIZE)
		elif randf() * 100.0 < FRENZY_CHANCE_PCT:














			pay_frenzy()
			frenzy_started.emit(FRENZY_CUSTOMERS)
		else:
			fully_stocked.emit(total / 20)
	return true



func is_residential() -> bool:
	return floor_type == 5



func is_imperial() -> bool:
	return floor_type == 4









func is_assembling() -> bool:
	if not is_imperial():
		return false
	for sl in slots:
		if sl["state"] == State.DELIVERING:
			return true
	return false


func is_crafting() -> bool:
	if not is_imperial():
		return false
	for sl in slots:
		if sl["state"] == State.DELIVERING or sl["state"] == State.READY:
			return true
	return false



















func craft_cost(i: int) -> int:
	if not is_imperial() or i < 0 or i >= products.size():
		return 0
	var m: float = float(products[i]["minutes"])
	var v: float = CRAFT_STATIC + m * CRAFT_MULT + pow(m, CRAFT_EXP)
	return _round_to_5(int(v) if v > 0.0 else 0)




static func _round_to_5(n: int) -> int:
	var r: int = n % 5
	if r == 0:
		return n
	if r > 2:
		n += 5
	return n - r


func is_open() -> bool:
	if is_residential() or is_imperial():
		return false
	for s in slots:
		if s["state"] == State.SELLING:
			return true
	return false


























func left(i: int) -> float:
	if i >= slots.size():
		return 0.0
	var gone: float = (Time.get_unix_time_from_system()
		- float(slots[i]["started_at"])) * TIME_SCALE
	return maxf(0.0, effective_minutes(i) * 60.0 - gone)

























var _legacy_ends_at: = {}

















func migrate_clock() -> void :
	if _legacy_ends_at.is_empty():
		return
	for i_any in _legacy_ends_at.keys():
		var i: = int(i_any)
		if i >= slots.size():
			continue
		var ends: float = float(_legacy_ends_at[i])
		slots[i]["started_at"] = ends - effective_minutes(i) * 60.0 / TIME_SCALE
	_legacy_ends_at.clear()


func set_left(i: int, game_secs: float) -> void :
	if i >= slots.size():
		return
	var total: float = effective_minutes(i) * 60.0
	slots[i]["started_at"] = Time.get_unix_time_from_system() - (total - game_secs) / TIME_SCALE





func _process(delta: float) -> void :
	var game_delta: float = delta * TIME_SCALE
	var now: = Time.get_unix_time_from_system()






	if STOCKING_FROZEN:
		return
	for i in slots.size():
		var s: Dictionary = slots[i]




		if s["state"] == State.DELIVERING and left(i) <= 0.0:
			s["state"] = State.READY





			if not is_imperial():
				Sound.play("productionFinished")
	_serve_customers(game_delta)



























func _serve_customers(delta: float) -> void :
	if not is_open():
		_customer_t = 0.0
		_next_customer = 0.0
		return
	if _next_customer <= 0.0:
		_roll_next_customer()
	_customer_t += delta
	while _customer_t >= _next_customer:
		_customer_t -= _next_customer
		_roll_next_customer()




		if cust_boost > 0:
			cust_boost -= 1
		elif randf() >= popularity / CUSTOMER_SPAWN_SECONDS:
			continue
		customer_arrived.emit()







func _roll_next_customer() -> void :
	_next_customer = LOGIC_TICK







func buy_random_product() -> int:
	var n: = slots.size()
	if n == 0:
		return -1
	var slot: int = randi_range(0, 3) % n
	for step in n:
		var i: int = (slot + step) % n
		if slots[i]["state"] == State.SELLING and int(slots[i]["units"]) >= 1:
			slots[i]["units"] = int(slots[i]["units"]) - 1
			coins_earned.emit(unit_price(i))
			if int(slots[i]["units"]) <= 0:
				slots[i]["state"] = State.EMPTY
				slots[i]["frac"] = 0.0
			return i
	return -1

























func buy_one_of_each_product() -> Array:
	var out: Array = []
	for i in slots.size():
		if slots[i]["state"] == State.SELLING and int(slots[i]["units"]) >= 1:
			slots[i]["units"] = int(slots[i]["units"]) - 1
			coins_earned.emit(unit_price(i))
			if int(slots[i]["units"]) <= 0:
				slots[i]["state"] = State.EMPTY
				slots[i]["frac"] = 0.0
			out.append(i)
	return out









func unit_price(i: int) -> int:
	return i + 1





























func resume_with_time_elapsed(elapsed_game_secs: float) -> int:
	if is_residential() or is_imperial() or elapsed_game_secs <= 0.0:
		return 0
	if floor_uid == "floor058" or floor_uid == "floor059":
		return 0
	var stocked: Array = []
	var total: = 0
	for i in slots.size():
		var units: = int(slots[i]["units"])
		if slots[i]["state"] == State.SELLING and units > 0:
			stocked.append(i)
			total += units
	if total == 0:
		return 0

	var customers: = int(elapsed_game_secs * popularity / CUSTOMER_SPAWN_SECONDS)
	if customers <= 0:
		return 0
	var coins: = 0
	if customers >= total:

		for i in stocked:
			coins += int(slots[i]["units"]) * unit_price(i)
			_empty_slot(i)
		return coins





	var per: int = customers / stocked.size()
	var spare: = customers
	for i in stocked:
		var take: int = mini(per, int(slots[i]["units"]))
		slots[i]["units"] = int(slots[i]["units"]) - take
		coins += take * unit_price(i)
		spare -= take
	if spare > 0:
		var rest: = 0
		for i in stocked:
			rest += int(slots[i]["units"])
		for i in stocked:
			if rest <= 0 or spare <= 0:
				break
			var units: = int(slots[i]["units"])
			var take: int = mini(units, int(ceil(float(spare) * float(units) / float(rest))))
			slots[i]["units"] = units - take
			coins += take * unit_price(i)
			spare -= take
	for i in stocked:
		if int(slots[i]["units"]) <= 0:
			_empty_slot(i)
	return coins


func _empty_slot(i: int) -> void :
	slots[i]["units"] = 0
	slots[i]["state"] = State.EMPTY
	slots[i]["frac"] = 0.0






func is_closed() -> bool:
	for sl in slots:
		if sl["state"] == State.SELLING and int(sl["units"]) > 0:
			return false
	return true





func has_ready() -> bool:
	for sl in slots:
		if sl["state"] == State.READY:
			return true
	return false




func arriving() -> String:
	for i in slots.size():
		if slots[i]["state"] == State.DELIVERING:
			return status(i)
	return ""





































static func duration_text(minutes: float) -> String:








	return seconds_text(int(round(minutes * 60.0)))






static func seconds_text(seconds: int) -> String:
	if seconds < 0:
		return _tstr("kDone", "Done")
	var mins: int = seconds / 60
	if mins < 1441:
		if mins < 61:
			if mins == 0:
				return _tstr("kTimeFormat_LessThan1Minute", "< 1m")
			return _tstr("kTimeFormat_Minutes", "%1$dm").replace("%1$d", str(mins))
		if mins % 60 == 0:
			return _tstr("kTimeFormat_Hours", "%1$dh").replace("%1$d", str(mins / 60))
		return _tstr("kTimeFormat_HoursMinutes", "%1$dh, %2$dm")\
		.replace("%1$d", str(mins / 60)).replace("%2$d", str(mins % 60))
	var hrs: int = (mins / 60) % 24
	if hrs == 0:
		return _tstr("kTimeFormat_Days", "%1$dd").replace("%1$d", str(mins / 1440))
	return _tstr("kTimeFormat_DaysHours", "%1$dd, %2$dh")\
	.replace("%1$d", str(mins / 1440)).replace("%2$d", str(hrs))



func sellable_slots() -> Array:
	var out: Array = []
	for i in slots.size():
		if slots[i]["state"] == State.SELLING and int(slots[i]["units"]) >= 1:
			out.append(i)
	return out




func buy_one(i: int) -> bool:
	if i < 0 or i >= slots.size():
		return false
	var s: Dictionary = slots[i]
	if s["state"] != State.SELLING or int(s["units"]) < 1:
		return false
	s["units"] = int(s["units"]) - 1
	coins_earned.emit(unit_price(i))
	if int(s["units"]) <= 0:
		s["state"] = State.EMPTY



		if is_closed():
			ran_dry.emit()
	return true





func hurry(minutes: float) -> bool:
	for i in slots.size():
		if slots[i]["state"] == State.DELIVERING:
			set_left(i, maxf(0.0, left(i) - minutes * 60.0))
			return true
	return false







func prod_percent(i: int) -> float:
	if i >= slots.size():
		return 0.0
	if slots[i]["state"] != State.DELIVERING:
		return 1.0 if slots[i]["state"] == State.READY else 0.0
	var total: float = effective_minutes(i) * 60.0
	if total <= 0.0:
		return 1.0
	return clampf(1.0 - left(i) / total, 0.0, 1.0)


func status(i: int, tower: Node = null) -> String:
	var s: Dictionary = slots[i]


	if is_imperial():
		match s["state"]:
			State.EMPTY:
				return "ONE IN %s" % duration_text(float(products[i]["minutes"]))
			State.DELIVERING:
				return seconds_text(int(left(i)))
			State.READY:

				return "RESOURCE COMPLETE"
		return ""
	match s["state"]:
		State.EMPTY:
			return "PLACE ORDER  (%d units)" % capacity(i)
		State.DELIVERING:







			var clock: String = seconds_text(int(left(i)))
			return _loc(tower, "kSStocking:s", "ORDERING %s") % clock if tower != null\
			else clock
		State.READY:








			return "STOCK!"
		State.SELLING:





			var n: String = _commas(int(s["units"]))
			return _loc(tower, "kIN STOCK: S", "SELLING: %1$s %2$s")\
			.replace("%1$s", n).replace("%2$s", "")
	return "?"




func to_state() -> Dictionary:





	var out: = {"rank": rank, "slots": [], 
		"dreamers": dream_jobbers, "dream_bar": last_evict_dream_level}
	for sl in slots:
		out["slots"].append({
			"state": int(sl["state"]), "units": int(sl["units"]), 
			"started_at": float(sl["started_at"]), "frac": float(sl.get("frac", 0.0)), 
		})
	return out


func from_state(d: Dictionary) -> void :
	rank = int(d.get("rank", rank))
	dream_jobbers = int(d.get("dreamers", 0))
	last_evict_dream_level = int(d.get("dream_bar", -1))
	var src: Array = d.get("slots", [])
	for i in mini(src.size(), slots.size()):
		var t: Dictionary = src[i]
		slots[i]["state"] = int(t.get("state", State.EMPTY))
		slots[i]["units"] = int(t.get("units", 0))
		slots[i]["frac"] = float(t.get("frac", 0.0))
		if t.has("started_at"):
			slots[i]["started_at"] = float(t["started_at"])
		else:















			slots[i]["started_at"] = 0.0
			_legacy_ends_at[i] = float(t.get("ends_at", 0.0))


func marks() -> String:
	var out: = ""
	for i in staffed_slots():
		out += "*" if slots[i]["state"] == State.SELLING else "x"
	return out


static func _loc(tower: Node, key: String, fallback: String) -> String:
	return str(tower.loc(key, fallback)) if tower != null else _tstr(key, fallback)





static var _strings: Dictionary = {}


static func _tstr(key: String, fallback: String) -> String:
	if _strings.is_empty():
		var raw: Variant = JSON.parse_string(
			FileAccess.get_file_as_string("res://data/loc_en.json"))
		_strings = raw if raw is Dictionary else {}
	return str(_strings.get(key, fallback))




static func _commas(n: int) -> String:
	var s: = str(absi(n))
	var out: = ""
	while s.length() > 3:
		out = "," + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return ("-" if n < 0 else "") + s + out
