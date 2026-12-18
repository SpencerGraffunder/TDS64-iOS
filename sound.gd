extends Node
class_name Sound































































const MAP_PATH: = "res://data/sound_map.json"
const DIR: = "res://assets/sound/%s"


const VOICES: = 8










const BUS_MUSIC: = "Music"
const BUS_SFX: = "SFX"


const BUS_AMBIENCE: = "Ambience"




const BUS_CUTSCENES: = "Cutscenes"

const BUS_OF: = {"sfx": BUS_SFX, "music": BUS_MUSIC, "ambience": BUS_AMBIENCE, 
	"cutscenes": BUS_CUTSCENES}



const CAT_OF: = {BUS_SFX: "sfx", BUS_MUSIC: "music", BUS_AMBIENCE: "ambience", 
	BUS_CUTSCENES: "cutscenes"}

























const DUCK_SILENCE_DB: = -80.0

const AMBIENCE_FADE: = 5.0

static var _map: Dictionary = {}
static var _cache: Dictionary = {}
static var _pool: Array = []


static var _voice_event: Array = []
static var _host: Node = null
static var _music: AudioStreamPlayer = null

static var _duck_tweens: Dictionary = {}


static var enabled: = true















static var sfx_enabled: = true
static var music_enabled: = true




static func apply_settings(sfx_on: bool, music_on: bool) -> void :
	var was_on: = music_enabled
	sfx_enabled = sfx_on
	music_enabled = music_on
	if not music_on:
		if _music != null and is_instance_valid(_music):
			_music.stop()
	elif not was_on and _cue >= 0:



		music_cue(_cue)


static var _map_all: Dictionary = {}



static func _map_root() -> Dictionary:
	if _map_all.is_empty() and FileAccess.file_exists(MAP_PATH):
		var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(MAP_PATH))
		if v is Dictionary:
			_map_all = v
	return _map_all


static func _events() -> Dictionary:
	if _map.is_empty():
		_map = _map_root().get("events", {})
	return _map



static func attach(host: Node) -> void :
	_host = host




	suppressed = false
	_said.clear()
	_pool.clear()
	_voice_event.clear()
	for _i in VOICES:
		var p: = AudioStreamPlayer.new()
		host.add_child(p)
		_pool.append(p)
		_voice_event.append("")
	ensure_buses()
	for p2 in _pool:
		(p2 as AudioStreamPlayer).bus = BUS_SFX







	_music = AudioStreamPlayer.new()
	_music.bus = BUS_MUSIC
	host.add_child(_music)


	_lift = AudioStreamPlayer.new()
	_lift.bus = BUS_SFX
	_lift.volume_db = volume_of(EV_LIFT)
	host.add_child(_lift)
	_lift_state = Lift.IDLE
	_lift.finished.connect(_lift_finished)
	_ambience = AudioStreamPlayer.new()
	_ambience.bus = BUS_AMBIENCE
	host.add_child(_ambience)
	_ambience.finished.connect(_ambience_next)


	_cutscene = AudioStreamPlayer.new()
	_cutscene.bus = BUS_CUTSCENES
	host.add_child(_cutscene)
	_cutscene.finished.connect(cutscene_end)








	var takes: = 0
	var ok: = 0
	for e_any in _events():
		for rel_any in takes_of(str(e_any)):
			takes += 1
			if ResourceLoader.exists(DIR % str(rel_any)):
				ok += 1
	print("sound: driver=%s mix=%d output=%s buses=%d events=%d takes=%d/%d web=%s gesture=%s"
		%[AudioServer.get_driver_name(), int(AudioServer.get_mix_rate()), 
			AudioServer.get_output_device(), AudioServer.bus_count, 
			_events().size(), ok, takes, OS.has_feature("web"), _gesture])
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(BUS_MUSIC), bus_level(BUS_MUSIC))













static func ensure_buses() -> void :
	for name in [BUS_MUSIC, BUS_SFX, BUS_AMBIENCE, BUS_CUTSCENES]:
		if AudioServer.get_bus_index(name) >= 0:
			continue
		var i: = AudioServer.bus_count
		AudioServer.add_bus(i)
		AudioServer.set_bus_name(i, name)
		AudioServer.set_bus_send(i, "Master")



	for name in [BUS_MUSIC, BUS_SFX, BUS_AMBIENCE, BUS_CUTSCENES]:
		var bus: = AudioServer.get_bus_index(name)
		if bus < 0:
			continue
		var t: Variant = _duck_tweens.get(name)
		if t is Tween and (t as Tween).is_valid():
			continue
		var want: = bus_level(name)
		if not is_equal_approx(AudioServer.get_bus_volume_db(bus), want):
			AudioServer.set_bus_volume_db(bus, want)
	_ensure_limiter()

































static func _ensure_limiter() -> void :
	var master: = AudioServer.get_bus_index("Master")
	if master < 0:
		return
	for i in range(AudioServer.get_bus_effect_count(master)):
		if AudioServer.get_bus_effect(master, i) is AudioEffectHardLimiter:
			return
	AudioServer.add_bus_effect(master, AudioEffectHardLimiter.new())



static func fade_of(category: String) -> float:
	var d: Dictionary = _map_root().get("ducking", {})
	var c: Dictionary = d.get(category, {})
	return float(c.get("fade_seconds", AMBIENCE_FADE))





static func _duck_bus(bus_name: String, down: bool, seconds: float) -> void :
	var bus: = AudioServer.get_bus_index(bus_name)
	if bus < 0:
		return






	var to: = DUCK_SILENCE_DB if down else bus_level(bus_name)
	if _host == null or not is_instance_valid(_host) or not _host.is_inside_tree():
		AudioServer.set_bus_volume_db(bus, to)
		return




	var t: Variant = _duck_tweens.get(bus_name)
	if t is Tween and (t as Tween).is_valid():
		(t as Tween).kill()
	var tw: = _host.create_tween()
	_duck_tweens[bus_name] = tw
	tw.tween_method( func(v: float) -> void :
		AudioServer.set_bus_volume_db(bus, v), 
		AudioServer.get_bus_volume_db(bus), to, seconds)













static func ambience_duck(down: bool) -> void :
	_amb_held = down
	_duck_bus(BUS_AMBIENCE, down, fade_of("ambience"))





























static func cutscene_bgm(event: String) -> bool:
	if not enabled or not sfx_enabled or _cutscene == null or not is_instance_valid(_cutscene):
		return false
	var s: = stream(event)
	if s == null:
		return false
	_cutscene.stream = s
	_cutscene.volume_db = volume_of(event)
	_cutscene.play()
	_duck_bus(BUS_MUSIC, true, fade_of("music"))
	_duck_bus(BUS_SFX, true, fade_of("sfx"))
	_duck_bus(BUS_AMBIENCE, true, fade_of("ambience"))
	return true

















static func app_background() -> void :
	music_stop()
	if _lift != null and is_instance_valid(_lift):
		_lift.stop()
		_lift_state = Lift.IDLE
	if _cutscene != null and is_instance_valid(_cutscene):
		_cutscene.stop()
	for p in _pool:
		if is_instance_valid(p):
			(p as AudioStreamPlayer).stop()


static func app_foreground() -> void :


	_said.clear()




	music_cue(_bg_cue)



static func cutscene_end() -> void :
	if _cutscene != null and is_instance_valid(_cutscene) and _cutscene.playing:
		_cutscene.stop()
	_duck_bus(BUS_MUSIC, false, fade_of("music"))
	_duck_bus(BUS_SFX, false, fade_of("sfx"))


	if not _amb_held:
		_duck_bus(BUS_AMBIENCE, false, fade_of("ambience"))


























static var _pending_music: = ""
static var _pending_cue: = -1
static var _gesture: = false


static func on_user_gesture() -> void :
	if _gesture:
		return
	_gesture = true

	warm_samples()




	var activated: = "n/a"
	if OS.has_feature("web"):
		var v: Variant = JavaScriptBridge.eval(
			"(navigator.userActivation ? navigator.userActivation.hasBeenActive : 'unsupported')", 
			true)
		activated = str(v)
	print("sound: first gesture — browser userActivation.hasBeenActive=%s pending_cue=%d"
		%[activated, _pending_cue])



	if _pending_cue >= 0:
		var cue: = _pending_cue
		_pending_cue = -1
		_pending_music = ""
		music_cue(cue)
		return
	if _pending_music != "":
		var want: = _pending_music
		_pending_music = ""
		music(want)


















const MUSIC_VARIANTS: = {
	"de001": {
		"TDS_MUS_MainStarWarsTheme_1d": "TDS_MainStarWarsTheme_Christmas_1a", 
		"TDS_MUS_Imperial_1c": "TDS_Imperial_Christmas_1a", 
		"TDS_MUS_ForceTheme_1b": "TDS_ForceTheme_Christmas_1a", 
		"TDS_MUS_CantinaTheme_1b": "TDS_CantinaTheme_Christmas_1a", 
	}, 
}




static var _variant: = ""






static func set_music_variant(event_uid: String) -> void :
	var want: String = event_uid if MUSIC_VARIANTS.has(event_uid) else ""
	if want == _variant:
		return
	_variant = want




	if want == "":
		print("music: back to the shipped score")
	else:
		print("music: %s score — %d theme(s) substituted"
			%[want, (MUSIC_VARIANTS[want] as Dictionary).size()])


static func music_variant() -> String:
	return _variant









static func track_of(sample: String) -> String:
	if _variant == "":
		return sample
	return str((MUSIC_VARIANTS[_variant] as Dictionary).get(sample, sample))







static var _now_playing: = ""


static func music(sample: String, db: = 0.0, loop: = false) -> bool:
	if not enabled or not music_enabled or _music == null or not is_instance_valid(_music):
		return false
	if OS.has_feature("web") and not _gesture:
		_pending_music = sample
		return false
	var path: = DIR % ("music/%s.mp3" % track_of(sample))
	if not ResourceLoader.exists(path):
		return false
	var s: AudioStream = load(path)
	if s == null:
		return false
	if s is AudioStreamMP3:
		(s as AudioStreamMP3).loop = loop
	_music.stream = s
	_music.volume_db = db
	_now_playing = sample
	_music.play()
	return true


static func music_stop() -> void :
	_cue = -1


	_special = -1


	_now_playing = ""
	_seq += 1
	ambience_stop()
	if _music != null and is_instance_valid(_music):
		_music.stop()




















const MUSIC_PATH: = "res://data/music.json"

const CUE_BACKGROUND: = 5
const CUE_TUTORIAL: = 8


















static var _bg_cue: = CUE_BACKGROUND




static func background_cue() -> int:
	return _bg_cue


static func set_background_cue(cue: int) -> void :
	if cue == _bg_cue:
		return
	_bg_cue = cue
	if _special < 0 and _cue >= 0:
		music_cue(cue)



























enum Special{
	BITIZEN_MOVE_IN, VIP_MOVE_IN, CANTINA, FORCE, 
	IMPERIAL, IMPERIAL_STING, CANTINA_SPECIAL, IMPERIAL_SPECIAL, 
}
const SPECIAL_CUES: = [10, 11, 2, 3, 6, 7, 12, 13]

static var _special: = -1




















static var imperial_cooldown: = 0.0






const NEVER_PLAYED: = -1.0




static var _imperial_last: = NEVER_PLAYED









static func imperial_march_allowed() -> bool:
	if imperial_cooldown < 0.0:
		return false
	if imperial_cooldown == 0.0 or _imperial_last < 0.0:
		return true
	return _now_seconds() - _imperial_last >= imperial_cooldown


static func _now_seconds() -> float:
	return float(Time.get_ticks_msec()) / 1000.0




static func _reset_imperial_for_test() -> void :
	_imperial_last = NEVER_PLAYED

static var _score: Dictionary = {}
static var _cue: = -1
static var _alt: = 0
static var _seq: = 0


static func _load_score() -> Dictionary:
	if _score.is_empty() and FileAccess.file_exists(MUSIC_PATH):
		var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(MUSIC_PATH))
		if v is Dictionary:
			_score = v
	return _score



static func theme_of(cue: int) -> Dictionary:
	var sc: = _load_score()
	for c_any in sc.get("cues", []):
		var c: Dictionary = c_any
		if int(c.get("id", -1)) == cue:



			return (sc.get("themes", {}) as Dictionary).get(str(int(c.get("theme", -1))), {})
	return {}






static func music_cue(cue: int) -> bool:
	var th: = theme_of(cue)
	if th.is_empty() or (th.get("tracks", []) as Array).is_empty():
		return false
	if OS.has_feature("web") and not _gesture:
		_pending_cue = cue
		return false





















	if cue != _cue:
		_alt = 0
	_cue = cue
	_seq += 1







	ambience_start()
	ambience_duck(true)
	return _play_theme_step(th, _seq)








static func music_special(type: int) -> bool:
	if type < 0 or type >= SPECIAL_CUES.size():
		return false




	if type == Special.IMPERIAL and not imperial_march_allowed():
		return false
	var cue: int = SPECIAL_CUES[type]











	if cue == _special:
		return false
	var th: = theme_of(cue)
	var tracks: Array = th.get("tracks", []) as Array
	if th.is_empty() or tracks.is_empty():
		return false
















	if str(tracks[0]) == _now_playing and _music != null and is_instance_valid(_music)\
	and _music.playing:
		return false
	if OS.has_feature("web") and not _gesture:
		_pending_cue = cue
		return false
	var name: = str(tracks[0])
	_seq += 1
	var seq: = _seq
	if not music(name):
		return false
	_special = cue



	if type == Special.IMPERIAL:
		_imperial_last = _now_seconds()
	ambience_start()
	ambience_duck(true)



	if _host == null or not is_instance_valid(_host) or not _host.is_inside_tree():
		return true
	var t: = _host.get_tree().create_timer(maxf(0.1, _music_length(name)))
	t.timeout.connect( func() -> void :
		if seq != _seq:
			return
		_special = -1
		music_cue(_bg_cue))
	return true



static func _play_theme_step(th: Dictionary, seq: int) -> bool:
















	var tracks: Array = th.get("tracks", [])
	if tracks.is_empty():
		return false
	var name: = str(tracks[_alt % tracks.size()])
	_alt += 1
	if not music(name):
		return false



	if _host == null or not is_instance_valid(_host) or not _host.is_inside_tree():
		return true
	ambience_duck(true)
	var track_len: = _music_length(name)




	var back: = _host.get_tree().create_timer(maxf(0.1, track_len))
	back.timeout.connect( func() -> void :
		if seq == _seq:
			ambience_duck(false))
	var t: = _host.get_tree().create_timer(maxf(0.1, track_len + float(th.get("gap_seconds", 0.0))))
	t.timeout.connect( func() -> void :
		if seq != _seq or not bool(th.get("loops", false)):
			return
		_play_theme_step(th, seq))
	return true






static func _music_length(sample: String) -> float:
	var path: = DIR % ("music/%s.mp3" % track_of(sample))
	if not ResourceLoader.exists(path):
		return 0.0
	var s: AudioStream = load(path)
	return s.get_length() if s != null else 0.0










static var _rng: = RandomNumberGenerator.new()


static func _pick(n: int) -> int:
	return 0 if n <= 1 else _rng.randi() % n





































const CUTSCENE_RESTORED: = {
	"cs_decorEnd_de002": "cutscenes_download/TDS_SFX_CS_DecorateEnd_1a.wav", 
	"cs_decorateFloor_de002": "cutscenes_download/TDS_SFX_CS_DecorateFloor_1a.wav", 
	"cs_colEvtEnd_cevt002": "cutscenes_download/TDS_SFX_CS_ImperialEnd_1a.wav", 
}







static func has(event: String) -> bool:
	return _events().has(event) or CUTSCENE_RESTORED.has(event)











static func stream(event: String) -> AudioStream:
	var takes: Variant = _events().get(event, [])


	var list: Array = takes if takes is Array else ([takes] if str(takes) != "" else [])
	if list.is_empty():



		if CUTSCENE_RESTORED.has(event):
			list = [CUTSCENE_RESTORED[event]]
		else:
			return null
	var rel: = str(list[_pick(list.size())])
	if _cache.has(rel):
		return _cache[rel]
	var path: = DIR % rel
	var s: AudioStream = load(path) if ResourceLoader.exists(path) else null
	_cache[rel] = s
	return s
























static func warm_samples() -> int:
	if not OS.has_feature("web"):
		return 0
	var t0: = Time.get_ticks_msec()
	var n: = 0
	for e_any in _events():
		var e: = str(e_any)
		if category_of(e) != "sfx":
			continue
		for rel_any in takes_of(e):
			var rel: = str(rel_any)
			var path: = DIR % rel
			if not ResourceLoader.exists(path):
				continue
			if _cache.has(rel):
				continue
			_cache[rel] = load(path)
			n += 1
	print("sound: warmed %d effect samples in %d ms" % [n, Time.get_ticks_msec() - t0])
	return n




static func takes_of(event: String) -> Array:
	var takes: Variant = _events().get(event, [])
	return takes if takes is Array else ([takes] if str(takes) != "" else [])





































static var _ambience: AudioStreamPlayer = null
static var _ambience_on: = false

static var _amb_held: = false
static var _cutscene: AudioStreamPlayer = null































const AMBIENCE_BED: = "/Ambience/Drone3"

const AMBIENCE_DRONES: = ["/Ambience/Drone1", "/Ambience/Drone2", "/Ambience/Drone3"]



static func ambience_start() -> bool:
	if not enabled or _ambience == null or not is_instance_valid(_ambience):
		return false
	_ambience_on = true
	return _ambience_next()


static func ambience_stop() -> void :
	_ambience_on = false
	if _ambience != null and is_instance_valid(_ambience):
		_ambience.stop()




static func _ambience_next() -> bool:
	if not _ambience_on or _ambience == null or not is_instance_valid(_ambience):
		return false
	var s: = _def_stream(AMBIENCE_BED)
	if s == null:
		return false








	_ambience.stream = Sound.loop_whole(s)
	_ambience.play()
	return true






















const DEF_LIFT_START: = "/elevator/start"
const DEF_LIFT_MIDDLE: = "/elevator/middle"
const DEF_LIFT_END: = "/elevator/end"




const EV_LIFT: = "elevatorSequence"

enum Lift{IDLE, START, MIDDLE, END}
static var _lift: AudioStreamPlayer = null
static var _lift_state: int = Lift.IDLE




static func definition(name: String) -> Array:
	var sc: Dictionary = _map_root().get("definitions", {})
	var v: Variant = sc.get(name, [])
	return v if v is Array else []


static func _def_stream(name: String) -> AudioStream:
	var list: = definition(name)
	if list.is_empty():
		return null
	var rel: = str(list[_pick(list.size())])
	if not _cache.has(rel):
		var path: = DIR % rel
		_cache[rel] = load(path) if ResourceLoader.exists(path) else null
	return _cache[rel]



static func lift_drive() -> bool:
	if not enabled or not sfx_enabled or _lift == null or not is_instance_valid(_lift):
		return false
	var s: = _def_stream(DEF_LIFT_START)
	if s == null:
		return false
	_lift_state = Lift.START
	_lift.stream = s
	_lift.play()
	return true



static func lift_release() -> void :
	if _lift == null or not is_instance_valid(_lift) or _lift_state == Lift.IDLE:
		return
	var s: = _def_stream(DEF_LIFT_END)
	_lift_state = Lift.END
	if s == null:
		_lift.stop()
		_lift_state = Lift.IDLE
		return
	_lift.stream = s
	_lift.play()




static func _lift_finished() -> void :
	if _lift == null or not is_instance_valid(_lift):
		return
	if _lift_state == Lift.START:
		var s: = _def_stream(DEF_LIFT_MIDDLE)
		if s == null:
			_lift_state = Lift.IDLE
			return









		Sound.loop_whole(s)
		_lift_state = Lift.MIDDLE
		_lift.stream = s
		_lift.play()
	elif _lift_state == Lift.END:
		_lift_state = Lift.IDLE

















static func volume_of(event: String) -> float:
	var root: = _map_root()
	var v: Dictionary = root.get("volumes", {})
	if v.has(event):
		return float(v[event])
	var u: Dictionary = root.get("volumes_unused", {})
	return float(u.get(event, 0.0))











static func level_of(category: String) -> float:
	var v: Dictionary = _map_root().get("category_volumes", {})
	return float(v.get(category, 0.0))



static func bus_level(bus_name: String) -> float:
	return level_of(str(CAT_OF.get(bus_name, "")))





static func muted(event: String) -> bool:
	return event in (_map_root().get("muted", []) as Array)












static func category_of(event: String) -> String:
	return str((_map_root().get("categories", {}) as Dictionary).get(event, "sfx"))


static func bus_of(event: String) -> String:
	return str(BUS_OF.get(category_of(event), BUS_SFX))





















static var suppressed: = false

static var _said: Dictionary = {}









static var last_event: = ""










static func _remaining(p: AudioStreamPlayer) -> float:
	if p.stream == null or not p.playing:
		return 0.0
	return maxf(0.0, p.stream.get_length() - p.get_playback_position())






static func voices_of(event: String) -> int:
	var n: = 0
	for i in _pool.size():
		if i < _voice_event.size() and _voice_event[i] == event\
		and is_instance_valid(_pool[i]) and (_pool[i] as AudioStreamPlayer).playing:
			n += 1
	return n



































static func _pick_voice(event: String) -> int:
	for i in _pool.size():
		if not (_pool[i] as AudioStreamPlayer).playing:
			return i
	var best: = -1
	var best_left: = INF
	for i in _pool.size():
		if _voice_event[i] == event:
			var mine: = _remaining(_pool[i])
			if mine < best_left:
				best_left = mine
				best = i
	if best >= 0:
		return best
	best = 0
	best_left = _remaining(_pool[0])
	for i in range(1, _pool.size()):
		var left: = _remaining(_pool[i])
		if left < best_left:
			best_left = left
			best = i
	return best


static func play(event: String, volume_db: = 0.0) -> bool:
	if not enabled or not sfx_enabled or suppressed or _pool.is_empty() or muted(event):






		if OS.is_debug_build():
			var why: = ("disabled" if not enabled
				else "sfx off" if not sfx_enabled
				else "suppressed" if suppressed
				else "empty pool" if _pool.is_empty()
				else "muted" if muted(event) else "ducked")
			if not _said.has(why):
				_said[why] = true
				print("sound: refusing '%s' — %s" % [event, why])
		return false
	var s: = stream(event)
	if s == null:
		if OS.is_debug_build() and not _said.has("nostream"):
			_said["nostream"] = true
			print("sound: refusing '%s' — no sample resolved" % event)
		return false
	last_event = event
	volume_db += volume_of(event)










	var live: Array = []
	var live_ev: Array = []
	for i in _pool.size():
		var v: Variant = _pool[i]
		if is_instance_valid(v):
			live.append(v)
			live_ev.append(_voice_event[i] if i < _voice_event.size() else "")
	_pool = live
	_voice_event = live_ev
	if _pool.is_empty():
		return false
	var idx: = _pick_voice(event)
	var p: AudioStreamPlayer = _pool[idx]
	_voice_event[idx] = event



	p.bus = bus_of(event)
	p.stream = s
	p.volume_db = volume_db
	p.play()
	return true
















static func loop_whole(stream: AudioStream) -> AudioStream:
	if stream is AudioStreamWAV:
		var w: = stream as AudioStreamWAV
		w.loop_begin = 0
		w.loop_end = int(round(w.get_length() * w.mix_rate))
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	return stream
