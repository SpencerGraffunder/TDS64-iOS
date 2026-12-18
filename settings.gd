extends RefCounted
class_name Settings



















static var path: = "user://settings.json"



const SFX: = "setting-sfxOff"
const MUSIC: = "setting-musicOff"
const TIPS: = "setting-tipsOff"
const NOTES: = "setting-notesOff"
const ALL: = [SFX, MUSIC, TIPS, NOTES]














const RESET: = "RESET_GAME"
const MANUAL_RESET: = "MANUALRESET"




















const EXP_MARCH_COOLDOWN: = "exp-imperialMarchCooldown"





const EXP_AUTO_LIFT: = "exp-autoLift"
















const EXP_CAMERA_NOTCH: = "exp-cameraNotch"









const EXP_POWER_SAVER: = "exp-powerSaver"








































const EXP_JUMP_TO: = "exp-jumpTo"

const JUMP_LEGACY: = 0.0


const JUMP_FULL: = 1.0




















const EXPERIMENTAL_DEFAULTS: = {
	EXP_MARCH_COOLDOWN: 0.0, 
	EXP_AUTO_LIFT: 0.0, 
	EXP_CAMERA_NOTCH: 0.0, 
	EXP_POWER_SAVER: 0.0, 
	EXP_JUMP_TO: JUMP_LEGACY, 
}




static var EXPERIMENTAL_SUSPENDED: = false









static func experimental(key: String) -> float:
	var fallback: float = float(EXPERIMENTAL_DEFAULTS.get(key, 0.0))
	if EXPERIMENTAL_SUSPENDED:
		return fallback
	return float(value(key, fallback))





















static func experimental_any_non_default() -> bool:
	for key in EXPERIMENTAL_DEFAULTS:
		if not is_equal_approx(
				float(value(str(key), EXPERIMENTAL_DEFAULTS[key])), 
				float(EXPERIMENTAL_DEFAULTS[key])):
			return true
	return false

static var _state: Dictionary = {}
static var _loaded: = false


static func _ensure() -> void :
	if _loaded:
		return
	_loaded = true
	if not FileAccess.file_exists(path):
		return
	var f: = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return
	var d: Variant = JSON.parse_string(f.get_as_text())
	if d is Dictionary:
		_state = d



static func off(key: String) -> bool:
	_ensure()
	return bool(_state.get(key, false))



static func set_off(key: String, value: bool) -> void :
	_write(key, value)






static func value(key: String, fallback: Variant) -> Variant:
	_ensure()
	return _state.get(key, fallback)


static func set_value(key: String, v: Variant) -> void :
	_write(key, v)




static func _write(key: String, v: Variant) -> void :
	_ensure()
	_state[key] = v
	var f: = FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(_state))
	apply()






























static func apply() -> void :
	Sound.ensure_buses()
	_mute(Sound.BUS_MUSIC, off(MUSIC))





	_mute(Sound.BUS_AMBIENCE, off(MUSIC))
	_mute(Sound.BUS_SFX, off(SFX))
	Sound.imperial_cooldown = experimental(EXP_MARCH_COOLDOWN)




	PowerSaver.apply()






static func _mute(bus_name: String, on: bool) -> void :
	var i: = AudioServer.get_bus_index(bus_name)
	if i < 0:


		push_warning("Settings: no '%s' bus to mute — the switch will not be honoured" % bus_name)
		return
	AudioServer.set_bus_mute(i, on)



static func _reset_for_test() -> void :
	_state = {}
	_loaded = false













const PLAYER_ID: = "playerId"


static func player_id() -> String:
	_ensure()
	var have: String = str(_state.get(PLAYER_ID, ""))
	if have != "":
		return have
	var hex: = "0123456789ABCDEF"
	var raw: = ""
	for i in 32:
		raw += hex[randi() % 16]
	var made: String = "%s-%s-4%s-%s%s-%s" % [raw.substr(0, 8), raw.substr(8, 4), 
		raw.substr(13, 3), "89AB"[randi() % 4], raw.substr(17, 3), raw.substr(20, 12)]
	_state[PLAYER_ID] = made
	var f: = FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(_state))
	return made
