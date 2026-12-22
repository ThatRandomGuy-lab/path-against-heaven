extends Control
## DESIGN/32: the playable opening, "The Last Night of Jiuchong". Full-screen paintings, a few pages of text, two real
## fights with the power of the last step below Heaven, then the fall, and on to character creation.
## The fights return here (meta "return_scene"); the page to go on with waits in the meta "prologue_at".
## What you answered on the last night is kept in the meta "prologue" and moves into the new life (create.gd).

const NEXT := "res://scenes/create.tscn"
const ART := "res://art/story/%s.jpg"

## One page: art, text (paragraphs), and either "next" (button text) or "choices" [[label, key, answer], ...] or
## "fight" [encounter, button text]. `won` / `lost` replace the first paragraph after a fight.
const PAGES := [
	{"id": "peak", "art": "op_peak", "card": "sovereign", "text": [
		"Three thousand years ago, on the longest night of the year.",
		"Nine mountains rise above the sea of clouds, and ten thousand lamps burn on them. This is the Jiuchong Heaven Sect, the greatest sect under Heaven.",
		"You are its master. For nine hundred years nobody has defeated you, and nobody alive has seen the face behind your jade mask. The world calls you the Jiuchong Sovereign.",
		"At midnight the gate of Heaven will open for you. You will walk through it, and you will never return."],
		"next": "Climb to the ninth terrace"},
	{"id": "tea", "art": "op_terrace", "text": [
		"A young man in a grey robe crosses the terrace without a sound. He kneels beside you and lifts a tray of tea with both hands. In a hundred years of seclusion, he is the only one who was allowed through your door.",
		"\"Master, your last tea in this world,\" he says softly. \"The other three picked the leaves for you with their own hands.\" Then he lowers his head, and his voice trembles. \"Master, I can no longer be silent. They have gathered their people. They want the Heaven-Mending Gem. They will come tonight, with swords.\"",
		"In your chest the gem beats slowly, like a second heart. You raised those three yourself. You do not want to believe him, and yet your hand has become cold."],
		"choices": [
			["\"You have served me well. Thank you.\"", "thanked", "He looks up, and for a moment there is pain in his eyes. \"Master has never said that to me before,\" he whispers."],
			["\"Put it down and go.\"", "cold", "\"Yes, Master.\" He puts the tray down and bows until his forehead touches the stone. When he stands up again, his face is calm."],
			["Drink, and say nothing.", "silent", "You do not even look at him. He waits for ten breaths. Then he bows deeply and goes, and he does not look back."]]},
	{"id": "army", "art": "op_terrace", "text": [
		"The tea is bitter tonight.",
		"Then the great bell of the first mountain begins to ring. The second bell answers, and the third, until all nine are ringing. \"Enemies!\" voices scream far below. \"The gates are open! Who opened the gates?\"",
		"The clouds around the terrace turn red. Three hundred masters from every great sect of the continent land on the stone and raise their weapons. For nine hundred years they have waited for this night.",
		"\"Jiuchong Sovereign!\" roars an old man with a beard of fire. \"Hand over the Heaven-Mending Gem, and we will leave your body whole!\"",
		"You stand up. The air becomes as heavy as a mountain, and the first row of them falls to its knees."],
		"fight": ["prologue_army", "Sweep them from the terrace"]},
	{"id": "poison", "art": "op_terrace", "text": [
		"The terrace is silent. Broken swords lie everywhere, and everybody who can still walk is fleeing into the clouds. None of them was worthy of your sword.",
		"But your hand is shaking. An icy cold spreads from your stomach into your meridians, and your Qi scatters like sand. Your eyes fall on the empty cup. The tea was poisoned! And you know who picked the leaves."],
		"next": "Look up"},
	{"id": "disciples", "art": "op_terrace", "text": [
		"Three people come up the last steps, and in spite of everything your heart grows warm. Gu Yunshan, the eldest, a woodcutter's son. Luo Xuanyin, who can read the stars. Han Lie, whom you once carried home from a battlefield on your own back. They are your disciples. They must have come to help you.",
		"Then you see that their swords are drawn. All three are weeping.",
		"Gu Yunshan kneels and touches his forehead to the stone three times. \"Master,\" he says hoarsely. \"This disciple begs you. Give up the gem.\""],
		"choices": [
			["\"So you want it too.\"", "accused", "\"We do not want it!\" Han Lie cries, and the tears run down his face. \"Master, we would rather die than raise a sword against you! But you leave us no other road!\""],
			["\"Why?\"", "asked", "\"Master knows why!\" cries Luo Xuanyin. \"We have begged you for a hundred days, and you did not even open the door!\" You have never heard of this. But there is no more time to ask."],
			["Draw your sword.", "drew", "Gu Yunshan closes his eyes. When he opens them again, they are full of grief. \"Then forgive us,\" he says, and stands up."]]},
	{"id": "duel", "art": "op_terrace", "text": [
		"Three swords rise under the full moon. You know every form they will use, because you taught them every one."],
		"fight": ["prologue_disciples", "Fight your disciples"]},
	{"id": "fall", "art": "op_burning", "text": [
		"Your sword is faster than theirs. It has always been faster. Three times you can kill them, and three times your hand stops. You taught these three to walk on the clouds. You cannot do it.",
		"The poison reaches your heart, and your knees touch the stone.",
		"Gu Yunshan's sword comes, straight and slow. You know this form. It is the first one you ever taught him, in a small courtyard, with a sword of wood. You do not block it."],
		"next": "..."},
	{"id": "tear", "art": "op_tear", "text": [
		"There is no pain, only cold. The gem leaves your chest. For a moment it hangs in the air, green and bright as a star.",
		"Then the sky breaks. A white crack runs from one horizon to the other, the earth roars, and one after another the nine mountains begin to fall.",
		"\"Master!\" somebody screams. You cannot tell which of them it is.",
		"The last thing you see is the gem. It is falling after you, into the dark."],
		"next": "Three thousand years later"},
	{"id": "later", "art": "op_hut", "text": [
		"People say that the Jiuchong Sovereign went mad on the last step to Heaven and slaughtered the whole sect. They say that three loyal disciples wept, struck down their own master, and saved the world.",
		"The three are honoured as saints now. Golden statues stand for them in the halls of three great sects. And on the longest night of every year, people burn a doll of straw and spit into the fire.",
		"In a poor house at the edge of a small town, a youth wakes up with a scream."],
		"next": "Who are you?"},
]

var at := 0
var art: TextureRect
var text: VBoxContainer
var row: VBoxContainer
var card: PanelContainer
var box: VBoxContainer
var answers := {}
var _lines: Array = []
var _fade: Tween
var _font := 27

func _ready() -> void:
	Controls.ensure()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var root := get_tree().root
	answers = root.get_meta("prologue", {})
	at = int(root.get_meta("prologue_at", 0))
	if root.has_meta("combat_result"):   # back from a fight: whoever won, the story goes on
		root.remove_meta("combat_result")
	_build()
	Ui.fit_stage(self)
	show_page()

func _build() -> void:
	var bg: ColorRect = Ui.fill(ColorRect.new())
	bg.color = Color.BLACK
	add_child(bg)
	art = Ui.fill(TextureRect.new())
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(art)
	var shade: TextureRect = Ui.fill(TextureRect.new())   # dark towards the bottom, where the text stands
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.35, 0.7, 1.0])
	g.colors = PackedColorArray([Color(0, 0, 0, 0.0), Color(0, 0, 0, 0.25), Color(0.01, 0.01, 0.03, 0.8), Color(0.01, 0.01, 0.03, 0.94)])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill_to = Vector2(0, 1)
	shade.texture = gt
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	add_child(shade)
	box = VBoxContainer.new()
	box.position = Vector2(210, 60)
	box.size = Vector2(1500, 980)
	box.alignment = BoxContainer.ALIGNMENT_END
	box.add_theme_constant_override("separation", 26)
	add_child(box)
	text = VBoxContainer.new()
	text.add_theme_constant_override("separation", 14)
	box.add_child(text)
	row = VBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	box.add_child(row)
	card = PanelContainer.new()   # a portrait beside the text
	var fr := StyleBoxFlat.new()
	fr.bg_color = Color(0.05, 0.05, 0.08)
	fr.border_color = Color(0.78, 0.62, 0.3)
	fr.set_border_width_all(4)
	fr.set_content_margin_all(4)
	fr.shadow_color = Color(0, 0, 0, 0.6)
	fr.shadow_size = 18
	card.add_theme_stylebox_override("panel", fr)
	card.position = Vector2(1290, 120)
	var pic := TextureRect.new()
	pic.custom_minimum_size = Vector2(500, 731)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	card.add_child(pic)
	add_child(card)
	var skip := Ui.button("Skip the opening", _create)
	skip.toggle_mode = false
	skip.position = Vector2(1610, 24)
	skip.custom_minimum_size = Vector2(280, 54)
	add_child(skip)

func page() -> Dictionary:
	return PAGES[clampi(at, 0, PAGES.size() - 1)]

func show_page() -> void:
	var p := page()
	var path: String = ART % p.art
	if ResourceLoader.exists(path):
		art.texture = load(path)
	card.visible = p.has("card")
	if card.visible:
		(card.get_child(0) as TextureRect).texture = load(ART % p.card)
	_say(p.text, true)
	_buttons()

func _buttons() -> void:
	_clear(row)
	var p := page()
	if p.has("choices"):
		for ch in p.choices:
			_button(ch[0], _answer.bind(ch))
	elif p.has("fight"):
		_button(p.fight[1], _fight.bind(p.fight[0]))
	else:
		_button(p.next, _next)

func _answer(ch: Array) -> void:
	answers[String(page().id)] = ch[1]
	get_tree().root.set_meta("prologue", answers)
	_say([ch[2]], true)
	_clear(row)
	_button("Continue", _next)

func _next() -> void:
	at += 1
	if at >= PAGES.size():
		_create()
		return
	get_tree().root.set_meta("prologue_at", at)
	show_page()

func _create() -> void:
	for m in ["prologue_at", "combat_opts", "return_scene"]:
		if get_tree().root.has_meta(m):
			get_tree().root.remove_meta(m)
	get_tree().change_scene_to_file(NEXT)

func _fight(enc: String) -> void:
	var root := get_tree().root
	root.set_meta("prologue_at", at + 1)
	root.set_meta("combat_opts", fight_opts(enc))
	root.set_meta("return_scene", "res://scenes/prologue.tscn")
	get_tree().change_scene_to_file("res://scenes/combat.tscn")

## The Sovereign: far beyond every realm of this game, until the poison works.
static func fight_opts(enc: String) -> Dictionary:
	var poisoned := enc == "prologue_disciples"
	var look := {"rig": "m_c1", "robe": [0.12, 0.35, 1.9], "hair": Color(0.86, 0.88, 0.92),
		"portrait": ART % "sovereign", "portrait_robe": []}
	var stats := {"name": "Jiuchong Sovereign", "gender": "", "look": look, "power": 7.0 if poisoned else 22.0,
		"hp": 5200.0 if poisoned else 9000.0, "tier": 4.9, "realm_name": "One step below Heaven", "dr": 0.1 if poisoned else 0.4,
		"qi_regen": 1.0 if poisoned else 6.0, "crit": 0.2, "crit_dmg": 1.0, "move": 0.1, "qi_max": 3.0, "stamina": 1.0,
		"qi_cost": 0.6, "cd_mult": 0.7 if poisoned else 0.4, "ds_max": 3.0, "soul": 2.0, "regen": -0.009 if poisoned else 0.0, "swords": 9,
		"skills": [], "aura": Color(0.45, 0.9, 0.65, 0.8), "mods": {}}
	return {"mode": "encounter", "encounter": enc, "fight": "event:" + enc, "life": true, "prologue": true, "region": "yunmu",
		"element": "lightning", "form": "sword", "companions": 0, "situational": "none", "realm": "fe", "no_boss": true,
		"hero_stats": stats, "enemy_scale": 5.0 if poisoned else 2.2, "combat_items": {}, "manuals": [], "player_rl": [4, 4],
		"enemies": CombatWorld.ENCOUNTERS[enc].enemies, "band": [40, 60]}

# ---------------------------------------------------------------- text
func _say(lines: Array, fresh: bool) -> void:
	if fresh:
		_clear(text)
	# a very large text size must still leave room for the buttons
	_font = Ui.fs(27)
	var room := 980.0 - 80.0 * maxi(1, (page().get("choices", []) as Array).size()) - 30.0
	var wide := 1040.0 if card.visible else 1500.0
	while _font > 20:
		var h := 0.0
		for t in lines:
			h += UiTheme.body_font().get_multiline_string_size(String(t), HORIZONTAL_ALIGNMENT_LEFT, wide, _font).y * 1.12 + 14.0
		if h <= room:
			break
		_font -= 1
	if _fade:
		_fade.kill()
	_fade = create_tween()
	for i in lines.size():
		var l := Ui.label(String(lines[i]), 25, Color(0.97, 0.94, 0.87))
		l.add_theme_font_size_override("font_size", _font)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(1040 if card.visible else 1500, 0)
		l.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
		l.add_theme_constant_override("outline_size", 6)
		l.modulate.a = 0.0
		text.add_child(l)
		_fade.parallel().tween_property(l, "modulate:a", 1.0, 0.7).set_delay(0.35 * i)

func _button(t: String, cb: Callable) -> void:
	var b := Ui.button(t, cb)
	b.toggle_mode = false
	b.custom_minimum_size = Vector2(1500, 60)
	b.add_theme_font_size_override("font_size", Ui.fs(22))
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	row.add_child(b)

func _clear(n: Node) -> void:
	for ch in n.get_children():
		n.remove_child(ch)
		ch.queue_free()

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode in [KEY_ENTER, KEY_SPACE, KEY_KP_ENTER] and row.get_child_count() == 1:
			(row.get_child(0) as Button).pressed.emit()
			get_viewport().set_input_as_handled()
