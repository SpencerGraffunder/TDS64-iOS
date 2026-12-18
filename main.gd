extends Control








const TABLES: = {
	"Constants": "res://data/Constants.json", 
	"Floors": "res://data/Floors.json", 
}


func _ready() -> void :
	var lines: Array[String] = []
	lines.append("TDS — Phase A smoke test")
	lines.append("")
	lines.append("platform : %s" % OS.get_name())
	lines.append("renderer : %s" % RenderingServer.get_video_adapter_name())
	lines.append("engine   : %s" % Engine.get_version_info().string)
	lines.append("")

	for name in TABLES:
		lines.append(_probe(name, TABLES[name]))

	lines.append("")
	lines.append(_economy_check())

	lines.append("")
	lines.append(_spawn_bitizens())

	var report: = "\n".join(lines)
	$Label.text = report


	print("\n--- PHASE A REPORT ---\n%s\n--- END ---" % report)



func _spawn_bitizens() -> String:
	const NAMES: = ["bith", "admiralAckbar", "4-lom", "2-1B"]
	const SCALE: = 7.0
	var spawned: = 0

	for i in NAMES.size():
		var path: = "res://assets/bitizens/%s.tscn" % NAMES[i]
		if not ResourceLoader.exists(path):
			continue
		var b: Node2D = load(path).instantiate()
		b.scale = Vector2(SCALE, SCALE)

		b.position = Vector2(110 + i * 24 * SCALE * 1.4, 1250)
		$Bitizens.add_child(b)
		spawned += 1

	return "sprites  : %d bitizens layered from real atlases" % spawned



func _probe(name: String, path: String) -> String:
	if not FileAccess.file_exists(path):
		return "%-10s MISSING (not packaged)" % name
	var txt: = FileAccess.get_file_as_string(path)
	var parsed: Variant = JSON.parse_string(txt)
	if parsed == null:
		return "%-10s UNPARSEABLE (%d bytes)" % [name, txt.length()]
	var n: = 0
	if parsed is Array:
		n = (parsed as Array).size()
	elif parsed is Dictionary:
		n = (parsed as Dictionary).size()
	return "%-10s ok — %d rows" % [name, n]





func _economy_check() -> String:
	var floors: Variant = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/Floors.json"))
	if not (floors is Array):
		return "economy  : could not verify"

	for f in floors:
		if f.get("name", "") != "EWOK SWEETS":
			continue
		var products: Array = f.get("product", [])
		if products.is_empty():
			break

		var v: float = products[0].get("value", 0)
		return "economy  : Ewok Sweets '%s' value=%d -> %d units @rank1 %s" % [
			products[0].get("name", "?"), v, v * 10.0, 
			"OK" if v == 5 else "UNEXPECTED", 
		]
	return "economy  : Ewok Sweets not found"
