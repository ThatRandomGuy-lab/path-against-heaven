class_name GameSettings
extends RefCounted
## Small persistent player settings (user://settings.cfg).

static var screen_shake := true
static var adult := false            # M1b: 18+ content toggle (off by default; asked once on first launch)
static var adult_asked := false
static var dark := false             # dark-path scenes (Phase 7 §8; off by default)
static var event_density := "normal" # calm ×0.6 · normal ×1 · eventful ×1.5 (Phase 7 §2)
static var text_scale := 1.2          # M1b.2b (your note 1): 1.0 / 1.2 (default) / 1.4
static var _loaded := false

static func load_once() -> void:
	if _loaded:
		return
	_loaded = true
	var cf := ConfigFile.new()
	if cf.load("user://settings.cfg") == OK:
		screen_shake = bool(cf.get_value("feel", "screen_shake", true))
		adult = bool(cf.get_value("content", "adult", false))
		adult_asked = bool(cf.get_value("content", "adult_asked", false))
		dark = bool(cf.get_value("content", "dark", false))
		event_density = String(cf.get_value("events", "density", "normal"))
		text_scale = float(cf.get_value("display", "text_scale", 1.2))

static func save() -> void:
	var cf := ConfigFile.new()
	cf.load("user://settings.cfg")
	cf.set_value("feel", "screen_shake", screen_shake)
	cf.set_value("content", "adult", adult)
	cf.set_value("content", "adult_asked", adult_asked)
	cf.set_value("content", "dark", dark)
	cf.set_value("events", "density", event_density)
	cf.set_value("display", "text_scale", text_scale)
	cf.save("user://settings.cfg")
