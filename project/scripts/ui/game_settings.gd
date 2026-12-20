class_name GameSettings
extends RefCounted
## Small persistent player settings (user://settings.cfg).

static var screen_shake := true
static var _loaded := false

static func load_once() -> void:
	if _loaded:
		return
	_loaded = true
	var cf := ConfigFile.new()
	if cf.load("user://settings.cfg") == OK:
		screen_shake = bool(cf.get_value("feel", "screen_shake", true))

static func save() -> void:
	var cf := ConfigFile.new()
	cf.load("user://settings.cfg")
	cf.set_value("feel", "screen_shake", screen_shake)
	cf.save("user://settings.cfg")
