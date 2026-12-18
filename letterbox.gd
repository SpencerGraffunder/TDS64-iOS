extends CanvasLayer
class_name LetterboxScene


var _host: Node = null




































signal finished


const FRAME_SECS: = 0.0666

const SHADE: = Color(0, 0, 0, 192.0 / 255.0)

var _scene: Cutscene





func play(tower: Node, scene_name: String, hide_hud: = false) -> bool:
	var cut: = Cutscene.new()









	layer = 40 if hide_hud else 29
	tower.add_child(self)















	_host = tower
	var vp: Vector2 = tower.get_viewport_rect().size


	var shade: = ColorRect.new()
	shade.color = Color.BLACK if hide_hud else SHADE
	shade.size = vp

	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(shade)




	if not cut.load_scene(scene_name):
		cut.queue_free()
		queue_free()
		return false
	var frame: Vector2 = cut.frame_size()
	var k: float = maxf(1.0, floorf(vp.x / frame.x)) if frame.x > 0.0 else 1.0
	cut.scale = Vector2(k, k)
	cut.position = ((vp - frame * k) * 0.5).round()
	add_child(cut)
	_scene = cut
	cut.finished.connect(_end)
	return true







func add_over_scene() -> Node2D:
	if _scene == null:
		return null
	var k: float = _scene.scale.x
	var clip: = Control.new()
	clip.clip_contents = true
	clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip.position = _scene.position
	clip.size = _scene.frame_size() * k
	add_child(clip)
	var holder: = Node2D.new()
	holder.scale = Vector2(k, k)
	clip.add_child(holder)
	return holder











func skip() -> void :
	_end()


func _end() -> void :
	finished.emit()
	queue_free()

















func _exit_tree() -> void :



	var t: Node = _host
	if t != null and is_instance_valid(t) and t.has_method("dialog_closed"):
		t.call_deferred("dialog_closed")
