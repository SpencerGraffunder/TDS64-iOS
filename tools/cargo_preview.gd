extends SceneTree



























const K: = 6.0
const FPS: = 30
const SCENE_SECS: = 80.0 / 15.0


var _fig: Node2D
var _cut: Node2D
var _rebel: = false
var _seq: Array = []


func _initialize() -> void :
	var argv: = OS.get_cmdline_user_args()
	var seed_u: = int(argv[0]) if argv.size() > 0 else 60
	var out: String = argv[1] if argv.size() > 1 else "cargo"
	var row: = Uniques.by_seed(seed_u)
	_rebel = bool(row.get("rebel", false))
	var scene: = "cs_rebCargo" if _rebel else "cs_impCargo"
	print("seed %d %s rebel=%s -> %s" % [seed_u, row.get("name", "?"), _rebel, scene])


	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	var bg: = ColorRect.new()
	bg.color = Color.BLACK
	bg.size = Vector2(128, 48) * K
	root.add_child(bg)
	var clip: = Control.new()
	clip.clip_contents = true
	clip.size = Vector2(128, 48) * K
	root.add_child(clip)
	var holder: = Node2D.new()
	holder.scale = Vector2(K, K)
	clip.add_child(holder)

	_cut = preload("res://cutscene.gd").new()
	holder.add_child(_cut)
	if not _cut.load_scene(scene):
		push_error("no scene %s" % scene)
		quit(1)
		return
	_cut._playing = false

	var body: Node2D = _make_figure(row, seed_u)
	_fig = Node2D.new()
	body.position = Vector2(-12, -24)
	_fig.add_child(body)
	holder.add_child(_fig)


	if _rebel:
		_seq = [[3.2, "show"], [3.2, "move", 0.2, Vector2(0, -2.5)], 
			[3.4, "move", 0.2, Vector2(0, 2.5)], [4.1, "turn"], 
			[4.1, "move", 4.0, Vector2(500, 2.5)]]
	else:
		_seq = [[3.2, "show"], [3.7, "turn"], [3.7, "move", 6.0, Vector2(300, 2.5)]]

	var n: = int(ceil(SCENE_SECS * FPS))
	for i in n:
		_pose(float(i) / FPS)
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/f%04d.png" % [out, i])
	print("%d frames -> %s" % [n, out])
	quit(0)



func _pose(t: float) -> void :
	_cut._apply(mini(int(t / 0.0666), 79))
	_fig.position = Vector2(64, 48 - 2)
	_fig.scale.x = 1.0
	_fig.visible = false
	for step in _seq:
		var at: float = step[0]
		if t < at:
			continue
		match step[1]:
			"show":
				_fig.visible = true
			"turn":
				_fig.scale.x = -1.0
			"move":
				_fig.position += (step[3] as Vector2) * clampf((t - at) / float(step[2]), 0.0, 1.0)


func _make_figure(row: Dictionary, seed_u: int) -> Node2D:
	var path: = Uniques.scene_path(row)
	if path != "" and ResourceLoader.exists(path):
		return load(path).instantiate()
	var g: Node2D = preload("res://generic_bitizen.gd").new()
	var race_u: String = str(row.get("art", "")) if str(row.get("art_kind", "")) == "race"\
	else Costumes.WEARABLE_BY[0]
	g.generate(race_u, seed_u, false, str(row.get("costume", "")))
	return g
