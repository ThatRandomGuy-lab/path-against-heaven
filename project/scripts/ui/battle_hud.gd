class_name BattleHud
extends Control
## Battle HUD: resource bars, enemy bars, technique slots with cooldown rings, mode labels.
## Drawn with primitives (the ink-and-parchment theme pass comes in M2).

var battle: Battle
const SLOT_KEYS := ["1", "2", "3", "4", "5", "6"]
const CAT_COL := {"art": Color(0.55, 0.8, 1.0), "ultimate": Color(1.0, 0.8, 0.3), "movement": Color(0.6, 1.0, 0.7),
	"mind": Color(0.85, 0.6, 1.0), "sword": Color(0.75, 0.95, 1.0)}

func _process(_d: float) -> void:
	queue_redraw()

func _bar(pos: Vector2, w: float, h: float, frac: float, col: Color, label: String) -> void:
	draw_rect(Rect2(pos, Vector2(w, h)), Color(0, 0, 0, 0.55))
	draw_rect(Rect2(pos + Vector2(2, 2), Vector2((w - 4) * clampf(frac, 0, 1), h - 4)), col)
	draw_string(ThemeDB.fallback_font, pos + Vector2(8, h - 6), label, HORIZONTAL_ALIGNMENT_LEFT, w, 20, Color(1, 1, 1, 0.95))

func _draw() -> void:
	if battle == null:
		return
	var p := battle.player
	var font := ThemeDB.fallback_font
	# player bars (top-left)
	_bar(Vector2(30, 24), 520, 30, p.hp / p.max_hp, Color(0.8, 0.2, 0.2), "HP %d / %d" % [p.hp, p.max_hp])
	_bar(Vector2(30, 60), 420, 22, p.qi / p.max_qi, Color(0.3, 0.6, 1.0), "Qi %d" % p.qi)
	_bar(Vector2(30, 88), 320, 18, p.ds / p.max_ds, Color(0.7, 0.5, 1.0), "Divine sense %d" % p.ds)
	for i in int(p.max_stamina):
		var full := p.stamina >= i + 1
		draw_circle(Vector2(370 + i * 30, 97), 10, Color(0.6, 1.0, 0.6) if full else Color(0.25, 0.35, 0.25))
	if p.shield > 0.0:
		draw_string(font, Vector2(560, 48), "Barrier %d" % p.shield, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(0.6, 0.9, 1))
	# enemies (top-right)
	var y := 24.0
	for e in battle.enemies():
		_bar(Vector2(1370, y), 520, 26, e.hp / e.max_hp, Color(0.75, 0.25, 0.2) if e.alive() else Color(0.3, 0.3, 0.3), "%s  %d" % [e.fname, e.hp])
		if e.buff_t > 0.0:
			draw_string(font, Vector2(1370, y + 50), "ENRAGED", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(1, 0.4, 0.3))
		y += 44.0
	# mode line
	var mode := "AUTO-BATTLE  (T)" if battle.player_auto else "Manual  (T: auto)"
	draw_string(font, Vector2(30, 140), mode + "    Loadout %d/3  (Q)" % (p.loadout_idx + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 22,
		Color(1, 0.9, 0.5) if battle.player_auto else Color(0.85, 0.85, 0.85))
	# technique slots (bottom centre on desktop; the touch pad draws its own on phones)
	if not TouchPad.active():
		var lo := p.current_loadout()
		for i in lo.size():
			var id: String = lo[i]
			var d := Techniques.get_def(id)
			var c := Vector2(660 + i * 120, 1010)
			_slot(c, 46.0, d, p.cds.get(id, 0.0), p.slot_ready(i), p.auto_slots[i])
			draw_string(font, c + Vector2(-50, 70), SLOT_KEYS[i], HORIZONTAL_ALIGNMENT_CENTER, 100, 18, Color(1, 1, 1, 0.7))
	if not battle.running:
		var msg: String = {"victory": "Victory", "defeat": "Defeated", "timeout": "Stalemate"}.get(battle.result, battle.result)
		draw_rect(Rect2(0, 380, 1920, 200), Color(0, 0, 0, 0.6))
		draw_string(font, Vector2(0, 500), msg, HORIZONTAL_ALIGNMENT_CENTER, 1920, 90, Color(1, 0.9, 0.6))

func _slot(c: Vector2, r: float, d: Dictionary, cd: float, ready: bool, auto: bool) -> void:
	slot_icon(self, c, r, d, cd, ready, auto)

static func slot_icon(ci: CanvasItem, c: Vector2, r: float, d: Dictionary, cd: float, ready: bool, auto: bool) -> void:
	var col: Color = CAT_COL.get(d.get("cat", "art"), Color.WHITE)
	ci.draw_circle(c, r, Color(0.05, 0.05, 0.08, 0.75))
	ci.draw_arc(c, r, 0, TAU, 40, Color(col, 0.9 if ready else 0.35), 4.0)
	if cd > 0.0:
		var frac: float = cd / d.cd
		ci.draw_arc(c, r * 0.55, -PI / 2, -PI / 2 + TAU * frac, 32, Color(0, 0, 0, 0.7), r * 1.1)
		ci.draw_string(ThemeDB.fallback_font, c + Vector2(-r, 8), "%.0f" % ceilf(cd), HORIZONTAL_ALIGNMENT_CENTER, r * 2, 24, Color.WHITE)
	var label: String = d.get("short", d.get("name", "?"))
	ci.draw_string(ThemeDB.fallback_font, c + Vector2(-r, -r - 6), label, HORIZONTAL_ALIGNMENT_CENTER, r * 2, 16, Color(col, 0.95))
	if auto:
		ci.draw_string(ThemeDB.fallback_font, c + Vector2(-r, r + 2 + 14), "AUTO", HORIZONTAL_ALIGNMENT_CENTER, r * 2, 14, Color(1, 0.85, 0.4))
