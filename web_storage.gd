class_name WebStorage
extends RefCounted































const GLOBAL: = "__tds_storage"

static var _asked: = false



static func probe() -> void :
	if _asked or not OS.has_feature("web"):
		return
	_asked = true



	JavaScriptBridge.eval("""
		window.%s = {state: \"asking\"};
		(function () {
			if (!navigator.storage) {
				window.%s = {state: \"unsupported\"};
				return;
			}
			var out = {state: \"asking\"};
			window.%s = out;
			var jobs = [];
			if (navigator.storage.persisted) {
				jobs.push(navigator.storage.persisted()
					.then(function (p) { out.persisted = !!p; })
					.catch(function (e) { out.persisted_error = String(e); }));
			}
			if (navigator.storage.estimate) {
				jobs.push(navigator.storage.estimate()
					.then(function (e) { out.usage = e.usage; out.quota = e.quota; })
					.catch(function (e) { out.estimate_error = String(e); }));
			}
			Promise.all(jobs).then(function () { out.state = \"done\"; });
		})();
	""" %[GLOBAL, GLOBAL, GLOBAL], true)



static func snapshot() -> Dictionary:
	if not OS.has_feature("web"):
		return {}
	var raw: = str(JavaScriptBridge.eval(
		"JSON.stringify(window.%s || {state: 'none'})" % GLOBAL, true))
	var v: Variant = JSON.parse_string(raw)
	return v if v is Dictionary else {}









static func describe(d: Dictionary) -> String:
	var state: = str(d.get("state", ""))
	if state == "" or state == "none":
		return ""
	if state == "unsupported":
		return "storage: browser will not say"
	var bits: Array[String] = []
	if d.has("persisted"):


		bits.append("storage kept" if bool(d["persisted"]) else "storage CAN BE CLEARED")
	if d.has("usage") and d.has("quota") and float(d["quota"]) > 0.0:
		bits.append("%s of %s used" % [_bytes(float(d["usage"])), _bytes(float(d["quota"]))])
	if bits.is_empty():
		return "storage: asking" if state == "asking" else ""
	return " · ".join(bits)


static func _bytes(n: float) -> String:
	if n >= 1024.0 * 1024.0 * 1024.0:
		return "%.1f GB" % (n / (1024.0 * 1024.0 * 1024.0))
	if n >= 1024.0 * 1024.0:
		return "%.0f MB" % (n / (1024.0 * 1024.0))
	if n >= 1024.0:
		return "%.0f KB" % (n / 1024.0)
	return "%d B" % int(n)
