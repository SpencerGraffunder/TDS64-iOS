extends SceneTree



























func _init() -> void :
	var win: Vector2i = DisplayServer.window_get_size()
	var safe: Rect2i = DisplayServer.get_display_safe_area()





	var screen: Vector2i = DisplayServer.screen_get_position()
	var top: int = safe.position.y - screen.y
	var bottom: int = (screen.y + DisplayServer.screen_get_size().y) - (safe.position.y + safe.size.y)
	print("safe: platform  %s" % OS.get_name())
	print("safe: window    %dx%d" % [win.x, win.y])
	print("safe: screen    %dx%d at %d,%d"
		%[DisplayServer.screen_get_size().x, DisplayServer.screen_get_size().y, screen.x, screen.y])
	print("safe: safe area %dx%d at %d,%d" % [safe.size.x, safe.size.y, safe.position.x, safe.position.y])
	var scale: float = float(win.x) / 640.0
	print("safe: top inset %d device px = %.1f art px (SCALE %.4f)"
		%[top, float(top) / maxf(scale, 0.0001), scale])
	print("safe: bottom    %d device px" % bottom)
	var cuts: Array = []
	if DisplayServer.has_method("get_display_cutouts"):
		cuts = DisplayServer.get_display_cutouts()
	print("safe: cutouts   %d %s" % [cuts.size(), str(cuts)])


	if top <= 0 and not cuts.is_empty():
		print("safe: VERDICT   a cutout exists but the window is NOT under it — do not offset")
	elif top > 0:
		print("safe: VERDICT   the window extends under a %d px inset — an offset is justified"
			%top)
	else:
		print("safe: VERDICT   no cutout and no inset reported on this display")
	quit()
