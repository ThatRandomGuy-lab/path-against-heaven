class_name Controls
extends RefCounted
## Mouse + keyboard actions (combat v2). Registered at runtime.

const KEYS := {
	"move_left": [KEY_A], "move_right": [KEY_D], "move_up": [KEY_W], "move_down": [KEY_S],
	"move_art": [KEY_SPACE], "slot1": [KEY_1], "slot2": [KEY_2], "slot3": [KEY_3], "slot4": [KEY_4],
	"swords": [KEY_R], "swap": [KEY_Q], "auto_toggle": [KEY_TAB], "pause": [KEY_ESCAPE], "loadout": [KEY_L],
}
const MOUSE := {"basic": MOUSE_BUTTON_LEFT, "ultimate": MOUSE_BUTTON_RIGHT}

static func ensure() -> void:
	for a in KEYS:
		if InputMap.has_action(a):
			continue
		InputMap.add_action(a)
		for k in KEYS[a]:
			var e := InputEventKey.new()
			e.physical_keycode = k
			InputMap.action_add_event(a, e)
	for a in MOUSE:
		if InputMap.has_action(a):
			continue
		InputMap.add_action(a)
		var m := InputEventMouseButton.new()
		m.button_index = MOUSE[a]
		InputMap.action_add_event(a, m)
