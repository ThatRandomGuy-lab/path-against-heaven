class_name Controls
extends RefCounted
## Mouse + keyboard actions (combat v2.1 reference layout). Registered at runtime.

const KEYS := {
	"move_left": [KEY_A], "move_right": [KEY_D], "move_up": [KEY_W], "move_down": [KEY_S],
	"tech_q": [KEY_Q], "tech_e": [KEY_E], "tech_r": [KEY_R], "divine": [KEY_F], "mystic": [KEY_G],
	"move_art": [KEY_SPACE], "ward": [KEY_SHIFT],
	"item1": [KEY_1], "item2": [KEY_2], "item3": [KEY_3], "item4": [KEY_4], "item5": [KEY_5],
	"swap": [KEY_TAB], "auto_toggle": [KEY_T], "flee": [KEY_X],
	"cmd_focus": [KEY_F1], "cmd_guard": [KEY_F2], "cmd_fallback": [KEY_F3], "take_over": [KEY_F4],
	"pause": [KEY_ESCAPE], "loadout": [KEY_L],
	"talent_v": [KEY_V], "talent_b": [KEY_B], "talent_n": [KEY_N],   # M1b.2: physique, bone, eye skills
	"artifact_z": [KEY_Z], "artifact_c": [KEY_C],                      # M1b.2b: artifacts
}
const MOUSE := {"basic": MOUSE_BUTTON_LEFT, "tech_rmb": MOUSE_BUTTON_RIGHT}

static func ensure() -> void:
	UiTheme.apply(Engine.get_main_loop() as SceneTree)   # M1b.1b: the painted UI theme everywhere
	Sound.ensure()   # L8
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
