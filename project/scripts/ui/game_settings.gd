class_name GameSettings
extends RefCounted
## Small persistent player settings (user://settings.cfg).

static var screen_shake := true
static var adult := false            # M1b: 18+ content toggle (off by default; asked once on first launch)
static var adult_asked := false
static var dark := false             # dark-path scenes (Phase 7 §8; off by default)
static var event_density := "normal" # calm ×0.6 · normal ×1 · eventful ×1.5 (Phase 7 §2)
## M1b.3 (playtest): text is Small / Normal / Large. Normal is 40% bigger than the old default.
const TEXT_SIZES := {"small": 1.4, "normal": 1.68, "large": 1.9}
static var text_scale := 1.68
static var moving := true            # DESIGN/33: clouds drift, flames flicker, people blink and glance
static var whole_text := false       # an event shows its whole text at once, not paragraph by paragraph
const VOLUMES := {"music": 0.7, "ambience": 0.7, "effects": 0.8}   # L8: how loud, 0..1
static var volume := VOLUMES.duplicate()
static var muted := false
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
		moving = bool(cf.get_value("feel", "moving", true))
		whole_text = bool(cf.get_value("feel", "whole_text", false))
		for k in VOLUMES:
			volume[k] = clampf(float(cf.get_value("sound", k, VOLUMES[k])), 0.0, 1.0)
		muted = bool(cf.get_value("sound", "muted", false))
		# a new key: the old "text_scale" value (100 / 120 / 140%) is dropped, everybody starts at Normal
		text_scale = float(TEXT_SIZES.get(String(cf.get_value("display", "text_size", "normal")), TEXT_SIZES.normal))
	apply()

## The name of the step nearest to the current scale ("small" / "normal" / "large").
static func text_size_name() -> String:
	var best := "normal"
	for k in TEXT_SIZES:
		if absf(float(TEXT_SIZES[k]) - text_scale) < absf(float(TEXT_SIZES[best]) - text_scale):
			best = k
	return best

## Pictures on the screen follow the setting at once.
static func apply(tree: SceneTree = null) -> void:
	PersonPortrait.still = not moving
	PlaceView.set_moving(moving, tree)

static func save() -> void:
	var cf := ConfigFile.new()
	cf.load("user://settings.cfg")
	cf.set_value("feel", "screen_shake", screen_shake)
	cf.set_value("feel", "moving", moving)
	cf.set_value("feel", "whole_text", whole_text)
	for k in volume:
		cf.set_value("sound", k, volume[k])
	cf.set_value("sound", "muted", muted)
	cf.set_value("content", "adult", adult)
	cf.set_value("content", "adult_asked", adult_asked)
	cf.set_value("content", "dark", dark)
	cf.set_value("events", "density", event_density)
	if cf.has_section_key("display", "text_scale"):
		cf.erase_section_key("display", "text_scale")
	cf.set_value("display", "text_size", text_size_name())
	cf.save("user://settings.cfg")
