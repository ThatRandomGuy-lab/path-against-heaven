class_name TouchPad
extends Control
## Multi-touch controls: floating virtual stick on the left 40% of the screen, action cluster on the right.
## Presses are forwarded as input actions, so gameplay code reads one input API for touch/keys/pad.
## Double-tapping the stick zone dodges.

static var _forced := false
var battle: Battle
var stick_touch := -1
var stick_origin := Vector2.ZERO
var stick_pos := Vector2.ZERO
var held := {}                   # touch index -> action
var last_stick_tap := -10.0
const STICK_R := 130.0

# action buttons: [action, centre, radius, label]
var buttons := [
	["attack", Vector2(1700, 880), 95.0, "Strike"],
	["dodge", Vector2(1530, 960), 62.0, "Dodge"],
	["jump", Vector2(1830, 720), 60.0, "Jump"],
	["slot1", Vector2(1500, 800), 52.0, ""], ["slot2", Vector2(1530, 670), 52.0, ""],
	["slot3", Vector2(1640, 600), 58.0, ""], ["slot4", Vector2(1380, 930), 52.0, ""],
	["slot5", Vector2(1780, 560), 52.0, ""], ["slot6", Vector2(1390, 790), 52.0, ""],
	["swap", Vector2(1860, 980), 40.0, "Swap"],
]

static func active() -> bool:
	return _forced or DisplayServer.is_touchscreen_available()

static func force(on: bool) -> void:
	_forced = on

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	visible = active()

func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventScreenTouch:
		var pos := _to_local(event.position)
		if event.pressed:
			if pos.x < 1920 * 0.4 and stick_touch == -1:
				stick_touch = event.index
				stick_origin = pos
				stick_pos = pos
				var now := Time.get_ticks_msec() / 1000.0
				if now - last_stick_tap < 0.3:
					_tap("dodge")
				last_stick_tap = now
			else:
				for b in buttons:
					if pos.distance_to(b[1]) <= b[2] * 1.15:
						held[event.index] = b[0]
						Input.action_press(b[0])
						break
		else:
			if event.index == stick_touch:
				stick_touch = -1
				Input.action_release("move_left")
				Input.action_release("move_right")
			elif held.has(event.index):
				Input.action_release(held[event.index])
				held.erase(event.index)
		queue_redraw()
	elif event is InputEventScreenDrag and event.index == stick_touch:
		stick_pos = _to_local(event.position)
		var dx := clampf((stick_pos.x - stick_origin.x) / STICK_R, -1.0, 1.0)
		Input.action_release("move_left")
		Input.action_release("move_right")
		if dx < -0.2:
			Input.action_press("move_left", -dx)
		elif dx > 0.2:
			Input.action_press("move_right", dx)
		# push the stick up to jump / hold up to fly
		if stick_pos.y - stick_origin.y < -STICK_R * 0.7:
			Input.action_press("jump")
		else:
			Input.action_release("jump")
		queue_redraw()

func _tap(action: String) -> void:
	Input.action_press(action)
	await get_tree().process_frame
	await get_tree().process_frame
	Input.action_release(action)

func _to_local(p: Vector2) -> Vector2:
	# with canvas_items stretch, touch events already arrive in 1920x1080 canvas coordinates
	return p

func _process(_d: float) -> void:
	if visible:
		queue_redraw()

func _draw() -> void:
	if stick_touch >= 0:
		draw_circle(stick_origin, STICK_R, Color(1, 1, 1, 0.08))
		draw_arc(stick_origin, STICK_R, 0, TAU, 48, Color(1, 1, 1, 0.3), 3.0)
		var knob := stick_origin + (stick_pos - stick_origin).limit_length(STICK_R)
		draw_circle(knob, 50, Color(1, 1, 1, 0.3))
	else:
		draw_string(ThemeDB.fallback_font, Vector2(120, 960), "drag to move · up to jump/fly · double-tap to dodge",
			HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(1, 1, 1, 0.35))
	var p: Fighter = battle.player if battle else null
	for b in buttons:
		var action: String = b[0]
		var pressed := held.values().has(action)
		if action.begins_with("slot") and p:
			var i := int(action.substr(4)) - 1
			var lo := p.current_loadout()
			if i < lo.size():
				var id: String = lo[i]
				BattleHud.slot_icon(self, b[1], b[2], Techniques.get_def(id), p.cds.get(id, 0.0), p.slot_ready(i), p.auto_slots[i])
			continue
		draw_circle(b[1], b[2], Color(1, 1, 1, 0.28 if pressed else 0.14))
		draw_arc(b[1], b[2], 0, TAU, 40, Color(1, 1, 1, 0.5), 3.0)
		draw_string(ThemeDB.fallback_font, b[1] + Vector2(-b[2], 8), b[3], HORIZONTAL_ALIGNMENT_CENTER, b[2] * 2, 24, Color(1, 1, 1, 0.85))
