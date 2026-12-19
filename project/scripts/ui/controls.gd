class_name Controls
extends RefCounted
## Input actions for keyboard/mouse + gamepad, registered at runtime (touch is in TouchPad).

const KEYS := {
	"move_left": [KEY_A, KEY_LEFT], "move_right": [KEY_D, KEY_RIGHT],
	"jump": [KEY_SPACE, KEY_W], "attack": [KEY_J], "dodge": [KEY_K, KEY_SHIFT],
	"slot1": [KEY_1, KEY_U], "slot2": [KEY_2, KEY_I], "slot3": [KEY_3, KEY_O],
	"slot4": [KEY_4, KEY_L], "slot5": [KEY_5, KEY_H], "slot6": [KEY_6, KEY_N],
	"swap": [KEY_Q], "auto_toggle": [KEY_T], "pause": [KEY_ESCAPE],
}
const PAD := {
	"jump": [JOY_BUTTON_A], "attack": [JOY_BUTTON_X], "dodge": [JOY_BUTTON_B],
	"slot1": [JOY_BUTTON_LEFT_SHOULDER], "slot2": [JOY_BUTTON_RIGHT_SHOULDER], "slot3": [JOY_BUTTON_Y],
	"slot4": [JOY_BUTTON_DPAD_DOWN], "slot5": [JOY_BUTTON_DPAD_LEFT], "slot6": [JOY_BUTTON_DPAD_RIGHT],
	"swap": [JOY_BUTTON_DPAD_UP], "auto_toggle": [JOY_BUTTON_BACK], "pause": [JOY_BUTTON_START],
}

static func ensure() -> void:
	for a in KEYS:
		if InputMap.has_action(a):
			continue
		InputMap.add_action(a, 0.25)
		for k in KEYS[a]:
			var e := InputEventKey.new()
			e.physical_keycode = k
			InputMap.action_add_event(a, e)
		for b in PAD.get(a, []):
			var j := InputEventJoypadButton.new()
			j.button_index = b
			InputMap.action_add_event(a, j)
	for pair in [["move_left", -1.0], ["move_right", 1.0]]:
		var m := InputEventJoypadMotion.new()
		m.axis = JOY_AXIS_LEFT_X
		m.axis_value = pair[1]
		InputMap.action_add_event(pair[0], m)
