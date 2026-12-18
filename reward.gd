extends RefCounted
class_name Reward


































enum Kind{
	COINS = 1, BUX = 2, BITIZEN = 3, FLOOR = 4, VIP = 5, CRAFTING = 6, 
	CRAFTING_ALT = 7, FLOOR_ALT = 8, BITIZEN_LIST = 9, 
	COSTUME_RANDOM = 10, COSTUME_NAMED = 11, 
}


static func kind_of(r: Dictionary) -> int:
	return int(r.get("type", 0))


static func _qty(r: Dictionary) -> int:
	return int((r.get("data", {}) as Dictionary).get("qty", 0))




static func qty_of(r: Dictionary) -> int:
	return _qty(r)


static func _id(r: Dictionary) -> int:
	return int((r.get("data", {}) as Dictionary).get("id", -1))





static func crate_of(r: Dictionary) -> String:
	match kind_of(r):
		Kind.COINS: return "credits"
		Kind.BUX: return "bux"
		Kind.BITIZEN, Kind.BITIZEN_LIST: return "bitizen"
		Kind.FLOOR, Kind.FLOOR_ALT: return "floor"
		Kind.VIP: return "vip"
		Kind.CRAFTING, Kind.CRAFTING_ALT: return "crafting"
		Kind.COSTUME_RANDOM, Kind.COSTUME_NAMED: return "costume"
	return "credits"





static func describe(r: Dictionary, tower: Node = null) -> String:
	var data: Dictionary = r.get("data", {})
	match kind_of(r):
		Kind.COINS: return "%d CREDITS" % _qty(r)
		Kind.BUX: return "%d BUX" % _qty(r)
		Kind.BITIZEN, Kind.BITIZEN_LIST:
			var u: = Uniques.by_seed(_id(r))
			return str(u.get("name", "BITIZEN")).to_upper() if not u.is_empty() else "BITIZEN"
		Kind.FLOOR, Kind.FLOOR_ALT:
			var uid: = "floor%03d" % _id(r)
			var n: String = str(tower.floor_name_of(uid)) if tower != null else ""
			return n.to_upper() if n != "" else "A LEVEL"
		Kind.VIP: return Vip.name_of(_id(r)).to_upper()
		Kind.CRAFTING, Kind.CRAFTING_ALT:





			var fid_n: = int(data.get("floorId", -1))
			if tower != null and fid_n > 0:
				return str(tower.item_name(fid_n, int(data.get("prod", 0)))).to_upper()
			return "%d RESOURCE(S)" % _qty(r)
		Kind.COSTUME_RANDOM, Kind.COSTUME_NAMED:








			var ck: = str(data.get("name", ""))
			if ck == "":
				return "%d COSTUME(S)" % maxi(1, _qty(r))








			var ckey: = "costume_%s" % ck
			var cn: String = str(tower.loc(ckey, "")) if tower != null else ""
			if cn == "":
				cn = Costumes.name_of(ck)
			return cn.to_upper()
	return "REWARD"






































static func drawn_bounds(node: Node) -> Rect2:
	var out: = Rect2()
	var any: = false
	for c in node.get_children():
		var r: = drawn_bounds(c)
		if r.size.x > 0.0 and c is Node2D:
			var n: = c as Node2D
			r = Rect2(n.position + r.position * n.scale, r.size * n.scale)
			out = r if not any else out.merge(r)
			any = true
	if node is Sprite2D and (node as Sprite2D).texture != null:
		var sp: = node as Sprite2D
		var sz: Vector2 = sp.region_rect.size if sp.region_enabled else sp.texture.get_size()
		var r: = Rect2( - sz * 0.5 if sp.centered else Vector2.ZERO, sz)
		out = r if not any else out.merge(r)
		any = true
	return out


static func make_icon(tower: Node, r: Dictionary) -> Node2D:
	var data: Dictionary = r.get("data", {})
	match kind_of(r):
		Kind.COINS:
			return _loose("res://assets/ui/coin.png")
		Kind.BUX:
			return _loose("res://assets/ui/bux.png")
		Kind.BITIZEN:
			return tower.make_unique(_id(r))
		Kind.VIP:



			var kind_v: = _id(r)
			var race_v: String = Vip.race_for(kind_v, str(tower.active_event()) if tower != null else "")
			return tower.make_worker({
				"race": race_v if race_v != "" else RaceTable.FALLBACK, 
				"seed": kind_v, "female": false})
		Kind.FLOOR:


			return tower.make_floor_art("floor%03d" % _id(r), true)
		Kind.CRAFTING, Kind.CRAFTING_ALT:

















			var fid: int = int(data.get("floorId", -1))
			if tower != null and fid > 0:
				var tex: AtlasTexture = tower.item_icon(fid, int(data.get("prod", 0)))
				if tex != null:
					var sp: = Sprite2D.new()
					sp.texture = tex
					sp.centered = false
					sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
					return sp
			return _loose("res://assets/ui/craft_item_default.png")
		Kind.COSTUME_RANDOM, Kind.COSTUME_NAMED:


			var g: Node2D = preload("res://generic_bitizen.gd").new()
			if g.generate(Costumes.WEARABLE_BY[0], _id(r) if _id(r) > 0 else 4242, false, 
					str(data.get("name", ""))):
				return g
			g.queue_free()
			return null

	return null












static func make_prize_icon(tower: Node, r: Dictionary) -> Node2D:
	if kind_of(r) == Kind.COSTUME_RANDOM:
		var shirt: = _loose("res://assets/ui/events/reward_random_costume.png")
		if shirt != null:
			return shirt
	return make_icon(tower, r)


static func _loose(path: String) -> Node2D:
	if not ResourceLoader.exists(path):
		return null
	var sp: = Sprite2D.new()
	sp.texture = load(path)
	sp.centered = false
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return sp



























static func apply(tower: Node, r: Dictionary) -> String:
	var data: Dictionary = r.get("data", {})
	match kind_of(r):
		Kind.COINS:
			tower._earn(_qty(r))
			return ""
		Kind.BUX:
			tower.bux += _qty(r)
			tower._dirty = true
			return ""
		Kind.BITIZEN:
			return _give_bit(tower, _id(r))
		Kind.BITIZEN_LIST:


			var said: Array = []
			for id_any in (data.get("ids", []) as Array):
				var one: = _give_bit(tower, int(id_any))
				if one != "":
					said.append(one)
			if (data.get("ids", []) as Array).is_empty():
				return _give_bit(tower, _id(r))
			return ", ".join(said)
		Kind.FLOOR, Kind.FLOOR_ALT:
			return _give_floor(tower, _id(r))
		Kind.VIP:




			return "" if tower.bank_vip(_id(r))\
			else "a %s, but the lobby is full" % Vip.name_of(_id(r))
		Kind.CRAFTING:
















			var fid: = int(data.get("floorId", -1))
			if fid < 0:
				fid = _random_imperial(tower)
				data["floorId"] = fid
			tower._add_crafting(fid, int(data.get("prod", 0)), maxi(1, _qty(r)))
			return ""
		Kind.CRAFTING_ALT:

			tower._add_crafting(int(data.get("floorId", -1)), int(data.get("prod", 0)), 
				maxi(1, _qty(r)))
			return ""
		Kind.COSTUME_RANDOM:








			var got: = Costumes.random_any()
			if got == "":
				return ""
			var qty: int = maxi(1, _qty(r))
			Costumes.add(tower._save.costumes, got, qty)
			tower._dirty = true





			data["name"] = got
			return ""
		Kind.COSTUME_NAMED:

			var key: = str(data.get("name", ""))
			if key == "":
				return ""
			var n: int = maxi(1, _qty(r))
			Costumes.add(tower._save.costumes, key, n)
			tower._dirty = true

			return ""
	return ""




static func _random_imperial(tower: Node) -> int:
	var ids: Array = []
	for f_any in tower._rules.by_type(4):
		ids.append(BuildRules.fid_of(str((f_any as Dictionary).get("uid", ""))))
	if ids.is_empty():
		return -1
	return int(ids[randi() % ids.size()])



static func _give_bit(tower: Node, seed_u: int) -> String:
	var row: = Uniques.by_seed(seed_u)
	if row.is_empty():
		return ""



	if not Uniques.grant(row, tower._save.unlocked, tower._save.costumes, tower._save.races):



		var paid: int = int(tower._const("riderConsolationBux", 10.0))
		tower.bux += paid
		tower._dirty = true
		return "%d bux for a duplicate %s" % [paid, str(row.get("name", "bitizen"))]
	tower._dirty = true
	return ""




static func _give_floor(tower: Node, fid: int) -> String:
	var uid: = "floor%03d" % fid
	var name: String = str(tower.floor_name_of(uid))
	if name == "":
		return ""



	if tower.gift_level(uid):
		return ""
	var paid: int = int(tower._const("levelConsolationBux", 15.0))
	tower.bux += paid
	tower._dirty = true
	return "%d bux for a duplicate %s" % [paid, name]
