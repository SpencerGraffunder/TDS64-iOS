extends RefCounted
class_name SafeArea











































static var override: Variant = null



static var _px: Variant = null





static func refresh() -> void :
	_px = null



static func window_px() -> Vector4:
	if override != null:
		return override as Vector4
	if _px != null:
		return _px as Vector4
	_px = _measure()
	return _px as Vector4


static func _measure() -> Vector4:
	var win: Vector2 = Vector2(DisplayServer.window_get_size())
	if win.x <= 0.0 or win.y <= 0.0:
		return Vector4.ZERO
	match OS.get_name():
		"Android", "iOS":
			return _from_display_server(win)
		"Web":
			return _from_css_env()
		_:




			return Vector4.ZERO




static func _from_display_server(win: Vector2) -> Vector4:
	var sa: Rect2i = DisplayServer.get_display_safe_area()
	if sa.size.x <= 0 or sa.size.y <= 0:
		return Vector4.ZERO
	return Vector4(
		maxf(0.0, float(sa.position.x)), 
		maxf(0.0, float(sa.position.y)), 
		maxf(0.0, win.x - float(sa.position.x + sa.size.x)), 
		maxf(0.0, win.y - float(sa.position.y + sa.size.y)))














static func _from_css_env() -> Vector4:
	var js: = "\n(function () {\n  var m = document.querySelector('meta[name=viewport]');\n  if (m && m.content.indexOf('viewport-fit') < 0) { m.content += ',viewport-fit=cover'; }\n  var d = document.getElementById('tdsSafeProbe');\n  if (!d) {\n    d = document.createElement('div');\n    d.id = 'tdsSafeProbe';\n    d.style.cssText = 'position:fixed;left:0;top:0;width:0;height:0;visibility:hidden;'\n      + 'pointer-events:none;'\n      + 'padding-left:env(safe-area-inset-left);padding-top:env(safe-area-inset-top);'\n      + 'padding-right:env(safe-area-inset-right);padding-bottom:env(safe-area-inset-bottom);';\n    document.body.appendChild(d);\n  }\n  var s = getComputedStyle(d);\n  var r = window.devicePixelRatio || 1;\n  return [parseFloat(s.paddingLeft) * r, parseFloat(s.paddingTop) * r,\n          parseFloat(s.paddingRight) * r, parseFloat(s.paddingBottom) * r].join(',');\n})()\n"



















	var raw: Variant = JavaScriptBridge.eval(js, true)
	if raw == null:
		return Vector4.ZERO
	var parts: PackedStringArray = str(raw).split(",")
	if parts.size() != 4:
		return Vector4.ZERO
	var out: = Vector4.ZERO
	for i in 4:
		var v: float = float(parts[i])


		out[i] = v if is_finite(v) and v > 0.0 else 0.0
	return out










static func insets(vp: Vector2) -> Vector4:
	var px: Vector4 = window_px()
	if px == Vector4.ZERO or vp.x <= 0.0 or vp.y <= 0.0:
		return Vector4.ZERO
	var win: Vector2 = Vector2(DisplayServer.window_get_size())









	if win.x <= 0.0 or win.y <= 0.0:
		return px
	var kx: float = vp.x / win.x
	var ky: float = vp.y / win.y
	return Vector4(px.x * kx, px.y * ky, px.z * kx, px.w * ky)
















static func set_system_bars(shown: bool) -> void :
	if OS.get_name() != "Android":
		return
	DisplayServer.window_set_mode(
		DisplayServer.WINDOW_MODE_WINDOWED if shown
		else DisplayServer.WINDOW_MODE_FULLSCREEN)







static func describe() -> String:
	var px: Vector4 = window_px()
	if px == Vector4.ZERO:
		return "No insets reported (%s)." % OS.get_name()
	return "Insets %.0f/%.0f/%.0f/%.0f px (l/t/r/b)." % [px.x, px.y, px.z, px.w]
