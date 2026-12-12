class_name SaveTransfer
extends RefCounted
















const WEB_MIME: = "application/octet-stream"




const PICK_TIMEOUT_SECONDS: = 180.0



static func offer_download(host: Node, filename: String, text: String) -> String:
	return offer_bytes(host, filename, text.to_utf8_buffer(), 
		"*.%s" % SaveGame.FILE_EXT, "Tiny Death Star save", WEB_MIME)









static func offer_bytes(host: Node, filename: String, bytes: PackedByteArray, 
		filter: = "*.*", filter_label: = "File", mime: = WEB_MIME) -> String:
	if OS.has_feature("web"):
		JavaScriptBridge.download_buffer(bytes, filename, mime)
		return ""
	if host == null or not is_instance_valid(host) or not host.is_inside_tree():
		return "there is nowhere to open a file dialog from"
	var dlg: = FileDialog.new()
	dlg.file_mode = FileDialog.FILE_MODE_SAVE_FILE
	dlg.access = FileDialog.ACCESS_FILESYSTEM
	dlg.add_filter(filter, filter_label)
	dlg.current_file = filename
	dlg.use_native_dialog = true
	dlg.title = "Save to the TDS64 folder (Files app)"
	if OS.get_name() == "iOS":
		# Godot <=4.7.1 has no native iOS file panel; use its own dialog,
		# parked directly in the app's Documents folder (= "On My iPhone >
		# TDS64" in the Files app) and nearly fullscreen for fat fingers.
		dlg.use_native_dialog = false
		dlg.current_dir = ProjectSettings.globalize_path("user://")
		dlg.show_recent_files = false
	host.get_tree().root.add_child(dlg)
	dlg.file_selected.connect( func(p: String) -> void :
		var f: = FileAccess.open(p, FileAccess.WRITE)
		if f != null:
			f.store_buffer(bytes)
			f.close()
		dlg.queue_free())
	dlg.canceled.connect( func() -> void : dlg.queue_free())
	dlg.popup_centered_ratio(0.92 if OS.get_name() == "iOS" else 0.8)
	return ""



static func request_upload(host: Node, then: Callable) -> void :
	if not OS.has_feature("web"):
		_desktop_pick(host, then)
		return

























	JavaScriptBridge.eval("""
		window.__tds_pick = {state: \"waiting\", text: \"\"};
		(function () {
			var i = document.createElement(\"input\");
			i.type = \"file\";
			// ⚠️ **No `accept` filter, deliberately** (owner, 2026-09-21: on an iPad the save
			// file could not be selected — it was greyed out in the picker).
			//
			// iOS resolves every `accept` entry to a **UTI**. `.%s` is not a registered
			// extension so it resolves to nothing at all; `application/json` becomes
			// `public.json` and `text/plain` becomes `public.plain-text`. But the file we hand
			// the player is downloaded as `application/octet-stream` (so the browser saves it
			// rather than displaying it), which Files stores as generic `public.data` — and
			// that matches none of the three. The filter therefore excluded the one file it
			// existed to select.
			//
			// ⚠️ Filtering was only ever cosmetic here: `SaveGame.validate_text` is the real
			// gate and answers with a specific reason, so the cost of showing every file is a
			// clear message instead of a file that cannot be chosen. Do not \"tidy\" this back
			// into an accept list without an iPad to hand.
			//
			// ⚠️ **Off screen, NOT `display: none`** (owner, 2026-09-26: the iPad no longer
			// opens the picker at all). A file input that is not rendered is one iOS Safari
			// may decline to open a picker for — `.click()` returns and nothing happens, with
			// no error anywhere. Keeping it in the layout at 1x1 and transparent, parked off
			// screen, is the shape that is known to work; it is invisible to the player either
			// way.
			i.style.position = \"fixed\";
			i.style.left = \"-10000px\";
			i.style.top = \"0\";
			i.style.width = \"1px\";
			i.style.height = \"1px\";
			i.style.opacity = \"0\";
			i.addEventListener(\"cancel\", function () {
				window.__tds_pick = {state: \"cancelled\", text: \"\"};
			});
			i.addEventListener(\"change\", function (e) {
				var f = e.target.files && e.target.files[0];
				if (!f) { window.__tds_pick = {state: \"cancelled\", text: \"\"}; return; }
				var r = new FileReader();
				r.onload = function () {
					window.__tds_pick = {state: \"done\", text: String(r.result)};
				};
				r.onerror = function () {
					window.__tds_pick = {state: \"failed\", text: \"\"};
				};
				r.readAsText(f);
			});
			document.body.appendChild(i);
			// ⚠️ **The input is kept, and `_WebPickPoller` takes it away.** It used to be
			// removed on `setTimeout(..., 0)` — the very next tick, while the picker is still
			// being *presented*. On desktop the element survives long enough for the dialog to
			// be bound to it; on iOS the picker is a separate sheet that resolves much later,
			// and an input detached from the document before then has no `change` to fire. The
			// two hazards this and `display: none` share is that both fail **silently and only
			// on iOS**, which is exactly the shape of the report.
			window.__tds_pick_input = i;
			i.click();
		})();
	""" %SaveGame.FILE_EXT, true)
	var poller: = _WebPickPoller.new()
	poller.then = then
	host.add_child(poller)



static func _desktop_pick(host: Node, then: Callable) -> void :
	if host == null or not is_instance_valid(host) or not host.is_inside_tree():
		then.call("")
		return
	var dlg: = FileDialog.new()
	dlg.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	dlg.access = FileDialog.ACCESS_FILESYSTEM
	dlg.add_filter("*.%s" % SaveGame.FILE_EXT, "Tiny Death Star save")
	dlg.use_native_dialog = true
	dlg.title = "Pick a save — this folder is 'On My iPhone > TDS64' in Files"
	if OS.get_name() == "iOS":
		dlg.use_native_dialog = false
		dlg.current_dir = ProjectSettings.globalize_path("user://")
		dlg.show_recent_files = false
	host.get_tree().root.add_child(dlg)
	dlg.file_selected.connect( func(p: String) -> void :
		var txt: = FileAccess.get_file_as_string(p)
		dlg.queue_free()
		then.call(txt))
	dlg.canceled.connect( func() -> void :
		dlg.queue_free()
		then.call(""))
	dlg.popup_centered_ratio(0.92 if OS.get_name() == "iOS" else 0.8)








class _WebPickPoller extends Node:
	var then: Callable
	var _waited: = 0.0

	func _process(dt: float) -> void :
		_waited += dt
		var state: = str(JavaScriptBridge.eval("window.__tds_pick ? window.__tds_pick.state : 'gone'", true))
		if state == "waiting":
			if _waited < SaveTransfer.PICK_TIMEOUT_SECONDS:
				return
			_finish("")
			return
		if state == "done":
			_finish(str(JavaScriptBridge.eval("window.__tds_pick.text", true)))
			return

		_finish("")

	func _finish(text: String) -> void :
		set_process(false)


		JavaScriptBridge.eval("""
			window.__tds_pick = null;
			if (window.__tds_pick_input) {
				try { window.__tds_pick_input.remove(); } catch (e) {}
				window.__tds_pick_input = null;
			}
		""", true)
		var cb: = then
		queue_free()
		if cb.is_valid():
			cb.call(text)
