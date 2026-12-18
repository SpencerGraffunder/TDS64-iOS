extends RefCounted
class_name PowerSaver
































const MAX_FPS: = 30




const GROUND: = Color(0, 0, 0, 1)





static func on() -> bool:
	return Settings.experimental(Settings.EXP_POWER_SAVER) > 0.5









static func apply() -> void :
	var want: bool = on()
	Engine.max_fps = MAX_FPS if want else 0






	DisplayServer.screen_set_keep_on( not want)



static func describe() -> String:
	return "%d fps cap, black ground, screen may sleep." % MAX_FPS
