class_name CombatHud
extends Control
## Combat v2 HUD: bars, skill bar (LMB/RMB/Space/1-4/R) with cooldowns and AUTO marks,
## boss bar, loot log, mode line, FPS + bullet counter.

var world: CombatWorld
var log_lines: Array = []        # [{text, col, t}]

const CAT_COL := {"ult": Color(1.0, 0.8, 0.3), "move": Color(0.6, 1.0, 0.7), "skill": Color(0.55, 0.8, 1.0), "swords": Color(0.75, 0.95, 1.0)}

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)

func push_log(text: String, col: Color) -> void:
	log_lines.append({"text": text, "col": col, "t": 0.0})
	if log_lines.size() > 4:
		log_lines.pop_front()

func _process(dt: float) -> void:
	for l in log_lines:
		l.t += dt
	log_lines = log_lines.filter(func(l): return l.t < 9.0)
	queue_redraw()

func _bar(pos: Vector2, w: float, h: float, frac: float, col: Color, label: String) -> void:
	draw_rect(Rect2(pos, Vector2(w, h)), Color(0, 0, 0, 0.55))
	draw_rect(Rect2(pos + Vector2(2, 2), Vector2((w - 4) * clampf(frac, 0, 1), h - 4)), col)
	draw_string(ThemeDB.fallback_font, pos + Vector2(8, h - 5), label, HORIZONTAL_ALIGNMENT_LEFT, w, 18, Color(1, 1, 1, 0.95))

func _draw() -> void:
	if world == null or world.player == null:
		return
	var p := world.player
	var font := ThemeDB.fallback_font
	_bar(Vector2(24, 20), 460, 28, p.hp / p.max_hp, Color(0.8, 0.2, 0.2), "HP %d / %d" % [p.hp, p.max_hp] if p.max_hp < 1e8 else "HP ∞")
	_bar(Vector2(24, 52), 380, 20, p.qi / p.max_qi, Color(0.3, 0.6, 1.0), "Qi %d" % p.qi)
	_bar(Vector2(24, 76), 300, 16, p.ds / p.max_ds, Color(0.7, 0.5, 1.0), "Divine sense %d" % p.ds)
	if p.shield > 0.0:
		draw_string(font, Vector2(500, 42), "Barrier %d" % p.shield, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(0.6, 0.9, 1))
	var art: Dictionary = p.loadout().get("basic", {})
	var mode_txt := "AUTO-BATTLE (Tab)" if world.player_auto else "Manual (Tab: auto-battle)"
	draw_string(font, Vector2(24, 118), "%s    Loadout %d/3 (Q)    %s %s" % [mode_txt, p.loadout_idx + 1,
		Arts.ELEMENTS[p.element].name, Arts.FORMS[art.get("form", "spell")].name], HORIZONTAL_ALIGNMENT_LEFT, -1, 20,
		Color(1, 0.9, 0.5) if world.player_auto else Color(0.9, 0.9, 0.9))
	draw_string(font, Vector2(24, 142), "L: loadout & auto toggles   Esc: AI settings", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1, 1, 1, 0.55))
	# skill bar
	var lo := p.loadout()
	var items := [
		["LMB", "Basic", {}, 0.0, true, false, Color(Arts.ELEMENTS[p.element].col)],
		["RMB", Arts.tech(lo.get("ult", "")).get("short", "-"), Arts.tech(lo.get("ult", "")), p.cds.get(lo.get("ult", ""), 0.0), p.tech_ready(lo.get("ult", "")), p.auto_on("ult"), CAT_COL.ult],
		["Space", Arts.tech(lo.get("move", "")).get("short", "-"), {}, 0.0, p.stamina >= 1.0, false, CAT_COL.move],
	]
	for i in 4:
		var id := p.slot_id(i)
		items.append([str(i + 1), Arts.tech(id).get("short", "-"), Arts.tech(id), p.cds.get(id, 0.0), p.tech_ready(id), p.auto_on("slot%d" % (i + 1)), CAT_COL.skill])
	if p.swords.size() > 0:
		items.append(["R", "Swords", Arts.tech("swords"), p.cds.get("swords", 0.0), p.tech_ready("swords"), p.auto_on("swords"), CAT_COL.swords])
	var x0 := 960.0 - items.size() * 55.0
	for i in items.size():
		var it: Array = items[i]
		var c := Vector2(x0 + i * 110 + 55, 1015)
		draw_circle(c, 42, Color(0.05, 0.05, 0.08, 0.75))
		draw_arc(c, 42, 0, TAU, 40, Color(it[6], 0.95 if it[4] else 0.35), 4.0)
		var d: Dictionary = it[2]
		if it[3] > 0.0 and d.has("cd"):
			draw_arc(c, 22, -PI / 2, -PI / 2 + TAU * it[3] / d.cd, 32, Color(0, 0, 0, 0.7), 44)
			draw_string(font, c + Vector2(-40, 8), "%d" % ceilf(it[3]), HORIZONTAL_ALIGNMENT_CENTER, 80, 22, Color.WHITE)
		else:
			draw_string(font, c + Vector2(-42, 6), it[1], HORIZONTAL_ALIGNMENT_CENTER, 84, 15, Color(it[6], 0.95))
		draw_string(font, c + Vector2(-42, -50), it[0], HORIZONTAL_ALIGNMENT_CENTER, 84, 15, Color(1, 1, 1, 0.7))
		if it[5]:
			draw_string(font, c + Vector2(-42, 62), "AUTO", HORIZONTAL_ALIGNMENT_CENTER, 84, 14, Color(1, 0.85, 0.4))
	# stamina pips over Space
	for k in int(p.max_stamina):
		draw_circle(Vector2(x0 + 2 * 110 + 55 - 20 + k * 20, 1066), 6, Color(0.6, 1, 0.6) if p.stamina >= k + 1 else Color(0.25, 0.35, 0.25))
	# boss bar
	var b := world.boss
	if b and b.alive() and b.aggro and b.max_hp < 1e8:
		_bar(Vector2(560, 40), 800, 26, b.hp / b.max_hp, Color(0.6, 0.1, 0.25), b.fname)
	# loot log
	var y := 200.0
	for l in log_lines:
		var a := clampf(9.0 - l.t, 0, 1)
		for line in l.text.split("\n"):
			draw_string(font, Vector2(24, y), line, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(l.col, a))
			y += 22.0
		y += 8.0
	# perf
	draw_string(font, Vector2(1700, 1070), "FPS %d · bullets %d" % [Engine.get_frames_per_second(), world.bullets.count],
		HORIZONTAL_ALIGNMENT_RIGHT, 200, 16, Color(1, 1, 1, 0.6))
	if not world.running:
		var msg: String = {"victory": "Hunting ground cleared" if world.mode == "map" else "Victory", "defeat": "Defeated", "timeout": "Stalemate"}.get(world.result, world.result)
		draw_rect(Rect2(0, 400, 1920, 180), Color(0, 0, 0, 0.6))
		draw_string(font, Vector2(0, 510), msg, HORIZONTAL_ALIGNMENT_CENTER, 1920, 80, Color(1, 0.9, 0.6))
