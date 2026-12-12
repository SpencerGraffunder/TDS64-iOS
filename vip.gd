extends RefCounted
class_name Vip

































enum Kind{NONE = 0, WORKER, FLOORMOVER, SPENDER, CELEBRITY, REALESTATE, UPGRADER, 
	SUPPLY, DECORATOR}


























const RACE: = {
	Kind.WORKER: "ugnaught", 
	Kind.FLOORMOVER: "pitDroid_special", 
	Kind.SPENDER: "chiss", 
	Kind.CELEBRITY: "celebrityVIP", 
	Kind.REALESTATE: "realEstate_VIP", 
	Kind.UPGRADER: "geonosian", 
	Kind.SUPPLY: "craftingVIP", 



	Kind.DECORATOR: "decor_de001", 
}













const DECOR_RACE: = {
	"de001": "decor_de001", 
	"de002": "decor_de002", 
}






static func race_for(kind: int, event: String) -> String:
	if kind == Kind.DECORATOR:
		return str(DECOR_RACE.get(event, ""))
	return str(RACE.get(kind, ""))









const NAME_KEY: = {
	Kind.WORKER: "kconstruction", 
	Kind.FLOORMOVER: "kfloormover", 
	Kind.SPENDER: "kbig spender", 
	Kind.CELEBRITY: "kcelebrity", 
	Kind.REALESTATE: "kreal estate", 
	Kind.UPGRADER: "kdarthupgrader", 
	Kind.SUPPLY: "kcrafter", 
	Kind.DECORATOR: "kDecorator", 
}
const NAMES: = {
	Kind.WORKER: "Worker", 
	Kind.FLOORMOVER: "Level Mover", 
	Kind.SPENDER: "Big Spender", 
	Kind.CELEBRITY: "Celebrity", 
	Kind.REALESTATE: "Recruiting Officer", 
	Kind.UPGRADER: "Upgrader", 
	Kind.SUPPLY: "Supply Officer", 
	Kind.DECORATOR: "Decorator Droid", 
}












const NOTICES: = {
	Kind.WORKER: ["A VIP has arrived!", 
		"This Worker will take 3 hours", 
		"off any construction or", 
		"ordering level you deliver", 
		"him to!"], 
	Kind.FLOORMOVER: ["A VIP has arrived!", 
		"This Level Mover will allow", 
		"you to move any level you", 
		"deliver him to!"], 
	Kind.SPENDER: ["A VIP has arrived!", 
		"This Big Spender will buy out", 
		"all of one product on the", 
		"level you deliver him to!"], 
	Kind.CELEBRITY: ["A VIP has arrived!", 
		"This Celebrity will", 
		"temporarily increase", 
		"customers at the level you", 
		"deliver her to!"], 
	Kind.REALESTATE: ["A VIP has arrived!", 
		"This Recruiting Officer will", 
		"move new bitizens into the", 
		"residential level you deliver", 
		"her to!"], 
	Kind.UPGRADER: ["A VIP has arrived!", 
		"The Upgrader will upgrade any", 
		"level you deliver him to!"], 
	Kind.SUPPLY: ["A Supply Officer has arrived", 
		"in your Death Star. Take him", 
		"to an Imperial Level to", 
		"finish assembling resources!"], 
	Kind.DECORATOR: ["A Decorator Droid has", 
		"arrived! Deliver it to a", 
		"level you'd like to decorate."], 
}




const SAVE_LABEL: = "SAVE VIP"
const USE_LABEL: = "USE NOW"












const LOBBY_FULL_FALLBACK: = ["Your Arrivals level can't hold", "any more VIPs!"]
const LOBBY_FULL_TITLE_FALLBACK: = "Arrivals Level Full"





static func lobby_full_lines(tower: Node = null) -> Array:
	if tower == null:
		return LOBBY_FULL_FALLBACK
	return [str(tower.loc("kYourLobbyCantHoldMoreVIPs", 
		" ".join(PackedStringArray(LOBBY_FULL_FALLBACK))))]


static func lobby_full_title(tower: Node = null) -> String:
	if tower == null:
		return LOBBY_FULL_TITLE_FALLBACK
	return str(tower.loc("kYourLobbyCantHoldMoreVIPsTitle", LOBBY_FULL_TITLE_FALLBACK))


const TITLE_ARRIVAL: = "VIP Arrival"
const TITLE_DELIVERY: = "VIP Delivery"

const DELIVER_PROMPT: = "Deliver this VIP to level %d?"


const WORKER_HOURS: = 3.0

const CELEB_RUSH_SECONDS: = 120.0






const CELEB_RUSH_BOOST: = 120















const NOT_OFFERED: = [Kind.DECORATOR]




static func name_of(kind: int, tower: Node = null) -> String:
	var fallback: = str(NAMES.get(kind, "VIP"))
	if tower == null or not NAME_KEY.has(kind):
		return fallback
	return str(tower.loc(str(NAME_KEY[kind]), fallback))





const BODY_KEY: = {
	Kind.WORKER: "kVIPArrived Worker", 
	Kind.FLOORMOVER: "kVIPArrived Floormover", 
	Kind.SPENDER: "kVIPArrived Spender", 
	Kind.CELEBRITY: "kVIPArrived Celebrity", 
	Kind.REALESTATE: "kVIPArrived RealEstate", 
	Kind.UPGRADER: "kVIPArrived Upgrader", 
	Kind.SUPPLY: "kVIPArrived Crafter", 
	Kind.DECORATOR: "kVIPArrived Decorator", 
}













static func notice_of(kind: int, tower: Node = null) -> Array:
	var fallback: Array = NOTICES.get(kind, ["A VIP has arrived!"])
	if tower == null or not BODY_KEY.has(kind):
		return fallback
	var whole: = str(tower.loc(str(BODY_KEY[kind]), "\n".join(PackedStringArray(
		fallback.map( func(v): return str(v))))))
	return [whole]





static func is_offerable(kind: int) -> bool:
	return not NOT_OFFERED.has(kind) and NAMES.has(kind)




static func random_kind(rng: RandomNumberGenerator = null) -> int:
	var pool: Array = []
	for k in NAMES:
		if is_offerable(k):
			pool.append(k)
	var i: int = rng.randi_range(0, pool.size() - 1) if rng != null\
	else randi_range(0, pool.size() - 1)
	return int(pool[i])




static func can_use_on(kind: int, logic) -> bool:
	if not is_offerable(kind):
		return false
	if logic == null:
		return false
	match kind:
		Kind.SUPPLY:


			return logic.is_imperial() and logic.is_assembling()
		Kind.REALESTATE:
			return logic.is_residential()
		Kind.CELEBRITY, Kind.SPENDER:
			return not logic.is_residential() and not logic.is_imperial()\
			and not logic.products.is_empty()
		Kind.UPGRADER:
			return not logic.is_residential() and not logic.is_imperial()\
			and not logic.products.is_empty()
		Kind.WORKER:
			return not logic.products.is_empty()
		Kind.FLOORMOVER:



			return not logic.is_imperial()\
			and (logic.is_residential() or not logic.products.is_empty())
	return false



























static func can_use_on_site(kind: int) -> bool:
	return is_offerable(kind) and (kind == Kind.WORKER or kind == Kind.FLOORMOVER)










static func site_refusal(kind: int) -> String:
	if not is_offerable(kind):
		return "%s IS NOT BUILT YET" % name_of(kind)
	return "" if can_use_on_site(kind) else "NOT HERE"



static func refusal(kind: int, logic) -> String:
	if not is_offerable(kind):
		return "%s IS NOT BUILT YET" % name_of(kind)
	if can_use_on(kind, logic):
		return ""
	match kind:
		Kind.SUPPLY:
			return "ONLY WHERE A RESOURCE IS BEING ASSEMBLED"
		Kind.REALESTATE:
			return "ONLY ON A RESIDENTIAL LEVEL"
		Kind.UPGRADER, Kind.CELEBRITY, Kind.SPENDER:
			return "ONLY ON A BUSINESS LEVEL"
		Kind.FLOORMOVER:
			return "THIS LEVEL CANNOT BE MOVED"
	return "NOT HERE"
