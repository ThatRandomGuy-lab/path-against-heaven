extends Node
## Combat screen (combat v2): world + HUD + loadout panel (L) + AI settings (Esc) + result buttons.

var world: CombatWorld
var hud: CombatHud
var loadout_panel: LoadoutPanel
var ai_panel: AiPanel
var pause_menu: PauseMenu
var result_box: HBoxContainer

func _ready() -> void:
	Controls.ensure()
	var opts: Dictionary = get_tree().root.get_meta("combat_opts", {"mode": "map", "element": "fire", "form": "sword", "companions": 0, "situational": "none", "realm": "fe"}).duplicate()
	opts["seed"] = int(Time.get_ticks_msec()) % 100000
	world = CombatWorld.new()
	add_child(world)
	world.setup(opts.mode, opts)
	Sound.fight(opts)
	world.finished.connect(func(_r): result_box.visible = true)
	var ui := CanvasLayer.new()
	add_child(ui)
	hud = CombatHud.new()
	hud.world = world
	ui.add_child(hud)
	world.message.connect(hud.push_log)
	loadout_panel = LoadoutPanel.new()
	ui.add_child(loadout_panel)
	ai_panel = AiPanel.new()
	ui.add_child(ai_panel)
	# M1b.1: a clickable Auto-battle toggle (T still works)
	var auto_btn := Button.new()
	auto_btn.toggle_mode = true
	auto_btn.focus_mode = Control.FOCUS_NONE
	auto_btn.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	auto_btn.offset_left = -360
	auto_btn.offset_top = -145
	auto_btn.offset_right = -130
	auto_btn.offset_bottom = -93
	auto_btn.theme = UiTheme.get_theme()
	auto_btn.custom_minimum_size = Vector2(230, 52)
	auto_btn.add_theme_font_size_override("font_size", CombatHud.scaled(20))
	auto_btn.text = "Auto-battle: Off  (T)"
	for st in [["normal", Color(0.06, 0.06, 0.07, 0.8)], ["hover", Color(0.16, 0.13, 0.08, 0.9)], ["pressed", Color(0.45, 0.3, 0.05, 0.92)], ["hover_pressed", Color(0.5, 0.35, 0.08, 0.95)]]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = st[1]
		sb.border_color = Color(0.85, 0.7, 0.4, 0.8)
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(10)
		auto_btn.add_theme_stylebox_override(st[0], sb)
	auto_btn.add_theme_color_override("font_color", Color(0.94, 0.92, 0.86))
	auto_btn.add_theme_color_override("font_pressed_color", Color(1, 0.92, 0.6))
	auto_btn.toggled.connect(func(on):
		world.player_auto = on
		world.add_text(world.player.hit_center() + Vector2(0, -120), "Auto-battle ON" if on else "Manual", Color(1, 0.9, 0.5), 24))
	ui.add_child(auto_btn)
	var sync := Timer.new()
	sync.wait_time = 0.15
	sync.autostart = true
	sync.timeout.connect(func():
		Sound.danger(world.player, world.running)
		auto_btn.set_pressed_no_signal(world.player_auto)
		auto_btn.text = "Auto-battle: %s  (T)" % ("On" if world.player_auto else "Off"))
	add_child(sync)
	pause_menu = PauseMenu.new()
	ui.add_child(pause_menu)
	pause_menu.open_loadout.connect(func(): loadout_panel.open(world))
	pause_menu.open_ai.connect(func(): ai_panel.open(world))
	pause_menu.to_menu.connect(_menu)
	result_box = HBoxContainer.new()
	# centred under the result banner (your note 6), whatever the screen width
	result_box.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	result_box.offset_left = -600
	result_box.offset_right = 600
	result_box.offset_top = 70
	result_box.offset_bottom = 150
	result_box.alignment = BoxContainer.ALIGNMENT_CENTER
	result_box.add_theme_constant_override("separation", 30)
	result_box.visible = false
	result_box.theme = UiTheme.get_theme()
	var life: bool = bool(opts.get("life", false))
	var cont := "Continue"
	if life and Life.current and String(get_tree().root.get_meta("return_scene", "res://scenes/residence.tscn")).ends_with("residence.tscn"):
		cont = "Back to %s" % String(Life.current.here().get("name", "the place"))
	var buttons := [[cont, _to_residence]] if life else [["Again", func(): get_tree().reload_current_scene()], ["Menu", _menu]]
	if life:
		pause_menu.to_menu.disconnect(_menu)
		pause_menu.to_menu.connect(func(): _to_residence(true))
	for spec in buttons:
		var b := Button.new()
		b.text = spec[0]
		b.custom_minimum_size = Vector2(300, 70)
		b.add_theme_font_size_override("font_size", Ui.fs(26))
		b.pressed.connect(spec[1])
		result_box.add_child(b)
	ui.add_child(result_box)

func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("loadout") and not ai_panel.visible and not pause_menu.visible:
		if loadout_panel.visible: loadout_panel.close()
		else: loadout_panel.open(world)
	elif e.is_action_pressed("pause"):
		if loadout_panel.visible: loadout_panel.close()
		elif ai_panel.visible: ai_panel.close()
		elif pause_menu.visible: pause_menu.close()
		else: pause_menu.open()

## M1a: bring the fight's outcome and loot back to the cave residence.
func _to_residence(retreat := false) -> void:
	get_tree().paused = false
	var r: Dictionary = world.life_result()
	if retreat and world.running:
		r["result"] = "retreat"
	get_tree().root.set_meta("combat_result", r)
	# M1b: fights started from the map (travel events) return to the map; the rest to the place you are at
	var back := String(get_tree().root.get_meta("return_scene", "res://scenes/residence.tscn"))
	if get_tree().root.has_meta("return_scene"):
		get_tree().root.remove_meta("return_scene")
	get_tree().change_scene_to_file(back)

func _menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/boot.tscn")
