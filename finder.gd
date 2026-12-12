extends RefCounted
class_name Finder










































const REWARD_KEY: = "wheresWaldoRewardBux"
const CHANCE_KEY: = "wheresWaldoChancePct"
const UPGRADE_KEY: = "wheresWaldoUpgradeChancePct"
const UNIQUE_CHANCE_KEY: = "spawnUniqueChanceForFinderMission"




const TICK: = 2.0


enum Kind{ORDINARY, UNIQUE}






















const SPY_CHANCE_KEY: = "spyMissionChancePct"
const SPY_UNIQUE_CHANCE_KEY: = "spawnUniqueChanceForSpyHuntMission"
const SPY_WIN_KEY: = "chanceWinSpyHunt"
const SPY_BUX_ORDINARY_KEY: = "buxRewardSpyNonUnique"
const SPY_BUX_ESCAPED_KEY: = "buxRewardSpyUniqueWin"
const SPY_BUX_CAUGHT_KEY: = "buxRewardSpyUniqueLose"


const SPY_WIN_DEFAULT: = 50.019073

const SPY_BUX_ORDINARY_DEFAULT: = 1.0


enum Hunt{FIND, SPY}



static func spy_chance_pct(tower) -> float:
	return tower._const(SPY_CHANCE_KEY, 0.1)



static func spy_escapes(tower, rng: RandomNumberGenerator = null) -> bool:
	var pct: float = tower._const(SPY_WIN_KEY, SPY_WIN_DEFAULT)
	var roll: float = rng.randf() if rng != null else randf()
	return roll * 100.0 < pct




static func pick_spy(tower, rng: RandomNumberGenerator = null) -> Dictionary:
	var roll: float = rng.randf() * 100.0 if rng != null else randf() * 100.0
	if roll < tower._const(SPY_UNIQUE_CHANCE_KEY, 65.0):












		var pool: Array = []
		for r_any in Uniques.spy_heroes():
			var r: Dictionary = r_any
			if Uniques.is_owned(r, tower._save.unlocked, tower._save.costumes, 
					tower._save.races) and not tower.unique_in_use(int(r["seed"])):
				pool.append(r)
		if not pool.is_empty():
			var i: int = rng.randi_range(0, pool.size() - 1) if rng != null\
			else randi() % pool.size()
			var who: Dictionary = pool[i]
			return {"kind": Kind.UNIQUE, "seed": int(who["seed"]), "name": str(who["name"]), 
				"rebel": true, "hunt": Hunt.SPY}















	var base: = pick_ordinary(tower, rng)
	if base.is_empty():
		return {}
	base["hunt"] = Hunt.SPY
	return base



static func spy_found_text(tower, offer: Dictionary, escaped: bool) -> Array:
	var title: String = tower.loc("kSpyDlgTitle", "Catch the Spy")













	if int(offer.get("kind", Kind.ORDINARY)) != Kind.UNIQUE:
		var n0: = int(tower._const(SPY_BUX_ORDINARY_KEY, SPY_BUX_ORDINARY_DEFAULT))
		return [title, tower.loc("kSpyMisFound", "You found the rebel scum.\n\n You earned %d Imperial Bux")
			.replace("%d", str(n0)), n0]
	if escaped:
		var n1: = int(tower._const(SPY_BUX_ESCAPED_KEY, 1.0))
		return [title, tower.loc("kSpyMisEcaped", "A rebel hero has escaped our grasp! Security must be tightened.")
			.replace("%d", str(n1)), n1]
	var n2: = int(tower._const(SPY_BUX_CAUGHT_KEY, 2.0))
	return [title, tower.loc("kSpyMisFound", "You found the rebel scum.\n\n You earned %d Imperial Bux")
		.replace("%d", str(n2)), n2]






static func spy_cutscene(offer: Dictionary, escaped: bool) -> String:
	const HEROES: = {
		"Luke Skywalker (Regular)": "Luke", "Leia Organa (Rebel)": "Leia", 
		"Lando Calrissian": "Lando", "Han Solo": "HanSolo", "Chewbacca": "Chewie", 
	}
	var who: = Uniques.by_seed(int(offer.get("seed", 0)))
	var key: = str(who.get("key", "")) if not who.is_empty() else ""
	if not HEROES.has(key):
		return ""
	return "cs_spy%s%s" % [HEROES[key], "Win" if escaped else "Lose"]



static func chance_pct(tower, tier: int) -> float:
	return tower._const(CHANCE_KEY, 0.12) + float(tier) * tower._const(UPGRADE_KEY, 0.02)







static func pick(tower, rng: RandomNumberGenerator = null) -> Dictionary:
	var roll: float = rng.randf() * 100.0 if rng != null else randf() * 100.0
	if roll < tower._const(UNIQUE_CHANCE_KEY, 65.0):
		var who: = Uniques.pick_unlockable(tower._save.unlocked, tower._save.costumes, 
			tower._save.races, tower._floors.size(), rng)
		if not who.is_empty():
			return {
				"kind": Kind.UNIQUE, 
				"seed": int(who["seed"]), 
				"name": str(who["name"]), 
				"rebel": bool(who.get("rebel", false)), 
			}
	return pick_ordinary(tower, rng)
















static func pick_ordinary(tower, rng: RandomNumberGenerator = null) -> Dictionary:
	var pool: Array = tower.bitizens.all.filter(
		func(b: BitizenInfo) -> bool:
			return Uniques.by_seed(b.seed_value).is_empty()\
			and (b.home_floor != BitizenInfo.NONE or b.work_floor != BitizenInfo.NONE))
	if pool.is_empty():
		return {}
	var i: int = rng.randi_range(0, pool.size() - 1) if rng != null else randi() % pool.size()
	var b: BitizenInfo = pool[i]

	return {"kind": Kind.ORDINARY, "seed": b.seed_value, "name": b.full_name(), "rebel": false, 
		"female": b.female}




static func hunt_name(tower, offer: Dictionary) -> String:
	if bool(offer.get("rebel", false)):
		return tower.loc("kFinderRebelName", "the suspect")
	return str(offer.get("name", ""))



static func offer_text(tower, offer: Dictionary) -> Array:
	if int(offer.get("kind", Kind.ORDINARY)) == Kind.UNIQUE:
		if bool(offer.get("rebel", false)):


			return [tower.loc("kFinderStartRebelTitle", "Bitizen of Interest"), 
				tower.loc("kFinderStartRebelMsgBody", "")]
		return [tower.loc("kFinderStartImpTitle", "Guest of the Empire"), 
			tower.loc("kFinderStartImpMsgBody", "%s has graced us with their presence. Find and grant them clearance.") % str(offer["name"])]


	var n: int = int(offer.get("prompt", 0))
	var fmt: String = tower.loc("finder_%d" % n, "Will you help find %s?")
	var name: String = str(offer.get("name", ""))







	var pronoun: String = tower.loc("kher", "her") if bool(offer.get("female", false))\
	else tower.loc("khim", "him")



	var body: String = fmt
	var at: int = body.find("%s")
	if at >= 0:
		body = body.substr(0, at) + name + body.substr(at + 2).replace("%s", pronoun)
	return [tower.loc("kFindBit?", "Find the bitizen?"), body]




static func found_text(tower, offer: Dictionary, bux: int) -> Array:
	var out: Array = []
	var name: String = str(offer.get("name", ""))
	if int(offer.get("kind", Kind.ORDINARY)) != Kind.UNIQUE:
		out.append([tower.loc("kBitizenFound", "Bitizen Found"), 
			tower.loc("kThanksForFindingRewardBux", "Thanks for helping to find %1$s! Here's %2$d Imperial Bux for your trouble.")
				.replace("%1$s", name).replace("%2$d", str(bux))])
		return out
	var rebel: bool = bool(offer.get("rebel", false))
	var reward_body: String = tower.loc(
		"kFinderUniqueRebelRewardMsgBody" if rebel else "kFinderUniqueImpRewardMsgBody", 
		"Here is %i Imperial Bux.").replace("%i", str(bux))
	out.append([tower.loc(
		"kFinderUniqueRebelRewardTitle" if rebel else "kFinderUniqueImpRewardTitle", 
		"Found!"), reward_body])
	out.append([tower.loc(
		"kFinderUniqueRebelUnlockTitle" if rebel else "kFinderUniqueImpUnlockTitle", 
		"Identified"), 
		tower.loc("kFinderUniqueRebelUnlockMsgBody" if rebel else "kFinderUniqueImpUnlockMsgBody", 
			"%s will visit again.") % name])
	return out
