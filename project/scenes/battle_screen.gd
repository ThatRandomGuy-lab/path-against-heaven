extends Node
## Battle screen: arena + HUD + touch pad + top bar (Auto, AI settings, Auto-resolve, Menu) + result buttons.

var mode := "rival"
var battle: Battle
var ui: CanvasLayer
var hud: BattleHud
var panel: AiPanel
var result_box: HBoxContainer

func _ready() -> void:
	Controls.ensure()
	mode = get_tree().root.get_meta("battle_mode", "rival")
	battle = Battle.new()
	add_child(battle)
	battle.setup(mode, int(Time.get_ticks_msec()) % 100000)
	battle.finished.connect(_on_finished)
	ui = CanvasLayer.new()
	add_child(ui)
	hud = BattleHud.new()
	hud.battle = battle
	hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(hud)
	var pad := TouchPad.new()
	pad.battle = battle
	ui.add_child(pad)
	var bar := HBoxContainer.new()
	bar.position = Vector2(700, 20)
	bar.add_theme_constant_override("separation", 14)
	for spec in [["Auto", _toggle_auto], ["AI settings", _open_ai], ["Auto-resolve", _auto_resolve], ["Menu", _menu]]:
		var b := Button.new()
		b.text = spec[0]
		b.custom_minimum_size = Vector2(130, 60)
		b.add_theme_font_size_override("font_size", 22)
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(spec[1])
		bar.add_child(b)
	ui.add_child(bar)
	panel = AiPanel.new()
	ui.add_child(panel)
	result_box = HBoxContainer.new()
	result_box.position = Vector2(760, 600)
	result_box.add_theme_constant_override("separation", 30)
	result_box.visible = false
	for spec in [["Fight again", _again], ["Menu", _menu]]:
		var b2 := Button.new()
		b2.text = spec[0]
		b2.custom_minimum_size = Vector2(180, 80)
		b2.add_theme_font_size_override("font_size", 28)
		b2.pressed.connect(spec[1])
		result_box.add_child(b2)
	ui.add_child(result_box)

func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("pause") and not panel.visible:
		_open_ai()

func _toggle_auto() -> void:
	battle.player_auto = not battle.player_auto

func _open_ai() -> void:
	panel.open(battle)

func _auto_resolve() -> void:
	battle.auto_resolve()

func _on_finished(_r: String) -> void:
	result_box.visible = true

func _again() -> void:
	get_tree().reload_current_scene()

func _menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/boot.tscn")
