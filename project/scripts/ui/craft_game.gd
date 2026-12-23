class_name CraftGame
extends Control
## DESIGN/39 B, C: the three small games of the workshop, about 15 seconds each. fire: hold to fan the furnace and keep the
## needle in the band; anvil: strike when the ring meets the mark; brush: follow the strokes. `done` gives 0..1.
## The rules (step, strike, touch) do not need a screen, so the tests can play them.

signal done(score: float)

const FIRE_TIME := 15.0
const GRACE := 1.5
const STAGES := {"alchemy": ["Melt", "Fuse", "Condense"], "forging": ["Heat", "Shape", "Temper"], "talisman": ["Breathe", "Draw", "Seal"]}
const BLOWS := 7
const MARK := 0.3
const NODES := 9
const ANVIL_TOP := 0.572   # where the iron lies, in the picture of the forge
const PAD := Rect2(0.07, 0.17, 0.86, 0.63)   # the sheet of paper
const INK := Color(0.12, 0.07, 0.05)
const GOLD := Color(1.0, 0.82, 0.35)

var craft := "alchemy"
var hard := 0.0            # recipe grade minus your grade, -8..2
var on := false
var held := false
var t := 0.0
var score := 0.0
# fire
var needle := 0.25
var speed := 0.0
var inside := 0.0
var counted := 0.0
var phase := Vector2.ZERO
# anvil
var blow := 0
var ring := 1.0
var pause := 0.0
var marks := []            # points of each blow
# brush
var nodes: Array = []
var at_node := 0
var trail: Array = []

var _tex := {}

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_ALL

func start(p_craft: String, p_hard: float, seed_val: int) -> void:
	craft = p_craft
	hard = clampf(p_hard, -8.0, 2.0)
	var r := RandomNumberGenerator.new()
	r.seed = seed_val
	t = 0.0
	score = 0.0
	held = false
	needle = 0.25
	speed = 0.0
	inside = 0.0
	counted = 0.0
	phase = Vector2(r.randf() * TAU, r.randf() * TAU)
	blow = 0
	ring = 1.0
	pause = 0.6
	marks = []
	nodes = _figure(r)
	at_node = 0
	trail = []
	on = true
	if is_inside_tree():
		grab_focus()
	queue_redraw()

# ---------------------------------------------------------------- the rules
func band() -> Vector2:   # middle, half width
	var wild := clampf(0.55 + 0.09 * (hard + 3.0), 0.35, 1.0)
	return Vector2(0.54 + 0.23 * wild * sin(t * (0.75 + 0.25 * wild) + phase.x) + 0.08 * wild * sin(t * 1.9 + phase.y), clampf(0.13 - 0.013 * hard, 0.085, 0.2))

func ring_time() -> float:
	return clampf(1.2 - 0.07 * hard, 0.85, 1.6) * (1.0 - 0.03 * blow)

func brush_time() -> float:
	return NODES * clampf(0.72 - 0.04 * hard, 0.55, 1.05)

func step(dt: float) -> void:
	if not on:
		return
	t += dt
	match craft:
		"alchemy":
			speed += ((3.4 if held else -2.7) - speed * 2.6) * dt
			needle = clampf(needle + speed * dt * 0.62, 0.0, 1.0)
			if needle <= 0.0 or needle >= 1.0:
				speed = 0.0
			if t > GRACE:
				counted += dt
				var b := band()
				if absf(needle - b.x) <= b.y:
					inside += dt
			if t >= FIRE_TIME:
				_end(clampf((inside / counted - 0.2) / 0.68, 0.0, 1.0))
		"forging":
			if pause > 0.0:
				pause -= dt
				return
			ring -= dt / ring_time()
			if ring <= 0.0:
				_blow(0.0)
		"talisman":
			if t >= brush_time():
				_end(0.45 * at_node / NODES)

func strike() -> void:
	if on and craft == "forging" and pause <= 0.0:
		Sound.play("hammer")
		_blow(clampf(1.12 - absf(ring - MARK) / 0.2, 0.0, 1.0))

func _blow(points: float) -> void:
	marks.append(points)
	blow += 1
	ring = 1.0
	pause = 0.35
	if blow >= BLOWS:
		_end(marks.reduce(func(a, b): return a + b, 0.0) / BLOWS)

## The brush is at `p` (0..1 in both directions).
func touch(p: Vector2) -> void:
	if not on or craft != "talisman":
		return
	trail.append(p)
	if trail.size() > 240:
		trail.pop_front()
	if p.distance_to(nodes[at_node]) < 0.065:
		at_node += 1
		Sound.play("brush")
		if at_node >= NODES:
			_end(clampf(1.42 - t / brush_time(), 0.45, 1.0))

func _end(s: float) -> void:
	on = false
	score = s
	queue_redraw()
	done.emit(score)

static func _figure(r: RandomNumberGenerator) -> Array:
	var out := []
	var kinds := [
		[[0.5, 0.12], [0.5, 0.4], [0.24, 0.3], [0.24, 0.55], [0.5, 0.55], [0.76, 0.42], [0.76, 0.7], [0.5, 0.74], [0.5, 0.9]],
		[[0.22, 0.18], [0.78, 0.18], [0.5, 0.34], [0.22, 0.46], [0.78, 0.46], [0.5, 0.58], [0.26, 0.76], [0.74, 0.76], [0.5, 0.92]],
		[[0.5, 0.1], [0.78, 0.26], [0.66, 0.5], [0.34, 0.5], [0.22, 0.26], [0.5, 0.34], [0.5, 0.66], [0.28, 0.86], [0.74, 0.86]],
	]
	for p in kinds[r.randi() % kinds.size()]:
		out.append(Vector2(p[0], p[1]) + Vector2(r.randf_range(-0.03, 0.03), r.randf_range(-0.03, 0.03)))
	return out

## A player with steady (1.0) or clumsy (0.0) hands, for the tests: returns the score.
static func bot(p_craft: String, p_hard: float, seed_val: int, hands: float) -> float:
	var g := CraftGame.new()
	g.start(p_craft, p_hard, seed_val)
	var r := RandomNumberGenerator.new()
	r.seed = seed_val + 7
	var pen := Vector2(0.5, 0.5)
	var late := 0.0
	var aim := 0.0
	var n := 0
	while g.on and n < 3000:
		n += 1
		match p_craft:
			"alchemy":
				late -= 1.0 / 60.0
				if late <= 0.0:   # a person looks and decides a few times in a second
					late = lerpf(0.32, 0.07, hands)
					g.held = g.needle + g.speed * 0.12 < g.band().x + r.randfn(0.0, lerpf(0.12, 0.02, hands))
			"forging":
				if g.ring >= 1.0:
					aim = MARK + r.randfn(0.0, lerpf(0.2, 0.05, hands))
				if g.ring <= aim:
					g.strike()
			"talisman":
				pen = pen.move_toward(g.nodes[mini(g.at_node, NODES - 1)] + Vector2(r.randfn(0.0, 0.02), r.randfn(0.0, 0.02)), lerpf(0.35, 1.1, hands) / 60.0)
				g.touch(pen)
		g.step(1.0 / 60.0)
	var s := g.score
	g.free()
	return s

# ---------------------------------------------------------------- hands
func _process(dt: float) -> void:
	if on:
		if craft == "talisman":
			touch((get_local_mouse_position() / size - PAD.position) / PAD.size)
		step(minf(dt, 0.05))
		queue_redraw()

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		_hand(e.pressed)
		accept_event()
	elif e is InputEventKey and not e.echo and e.keycode in [KEY_SPACE, KEY_ENTER]:
		_hand(e.pressed)
		accept_event()

func _hand(down: bool) -> void:
	held = down
	if down and craft == "alchemy":
		Sound.play("furnace")
	if down:
		strike()

# ---------------------------------------------------------------- the picture
func _t(id: String) -> Texture2D:
	if not _tex.has(id):
		var p := "res://art/scene/%s.png" % id
		_tex[id] = load(p) if ResourceLoader.exists(p) else null
	return _tex[id]

func _pic(id: String, middle: Vector2, w: float, col := Color.WHITE, h := 0.0) -> void:
	var tx := _t(id)
	if tx == null:
		return
	var s := Vector2(w, h if h > 0.0 else w * tx.get_height() / tx.get_width())
	draw_texture_rect(tx, Rect2(middle - Vector2(s.x / 2.0, s.y), s), false, col)   # stands on `middle`

func _word(text: String, y: float, px: int, col: Color) -> void:
	var f := UiTheme.brush_font()
	draw_string_outline(f, Vector2(0, y), text, HORIZONTAL_ALIGNMENT_CENTER, size.x, px, 10, Color(0, 0, 0, 0.8))
	draw_string(f, Vector2(0, y), text, HORIZONTAL_ALIGNMENT_CENTER, size.x, px, col)

func _draw() -> void:
	match craft:
		"alchemy": _draw_fire()
		"forging": _draw_anvil()
		"talisman": _draw_brush()

## The rooms (craft_alchemy, craft_forging, craft_talisman in places.json) already show the cauldron, the anvil and the desk:
## the game only adds what moves.
func _draw_fire() -> void:
	var mid := Vector2(size.x * 0.5, size.y * 0.905)
	var flick := 1.0 + 0.05 * sin(t * 17.0) + 0.04 * sin(t * 29.0)
	_pic("fx_glow", mid + Vector2(0, 170), 420.0 + 260.0 * needle, Color(1.0, 0.55, 0.2, 0.25 + 0.4 * needle))
	for i in 3:
		_pic("fx_flame", mid + Vector2(-66 + 66 * i, 0), (42.0 + 62.0 * needle) * flick * (1.15 if i == 1 else 0.9), Color(1, 1, 1, 0.95))
	_pic("fx_smoke", mid + Vector2(0, -230), 170.0 + 120.0 * needle, Color(1.0, 0.92, 0.8, 0.2 + 0.35 * needle))
	# the gauge
	var g := Rect2(size.x - 96.0, size.y * 0.13, 46.0, size.y * 0.62)
	draw_rect(g.grow(7), Color(0.16, 0.09, 0.05, 0.95))
	draw_rect(g.grow(7), Color(0.72, 0.55, 0.28), false, 3.0)
	for i in 24:
		var k := i / 23.0
		draw_rect(Rect2(g.position.x, g.end.y - g.size.y * (i + 1) / 24.0, g.size.x, g.size.y / 24.0 + 1.0), Color(0.25, 0.1, 0.12).lerp(Color(0.95, 0.42, 0.1), k))
	var b := band()
	var top := g.end.y - g.size.y * clampf(b.x + b.y, 0.0, 1.0)
	var low := g.end.y - g.size.y * clampf(b.x - b.y, 0.0, 1.0)
	var good := absf(needle - b.x) <= b.y
	draw_rect(Rect2(g.position.x, top, g.size.x, low - top), Color(0.35, 0.85, 0.45, 0.85 if good else 0.55))
	draw_rect(Rect2(g.position.x, top, g.size.x, low - top), Color(0.9, 1.0, 0.85), false, 3.0)
	var y := g.end.y - g.size.y * needle
	draw_colored_polygon(PackedVector2Array([Vector2(g.position.x - 4, y), Vector2(g.position.x - 34, y - 17), Vector2(g.position.x - 34, y + 17)]), GOLD)
	draw_line(Vector2(g.position.x, y), Vector2(g.end.x, y), Color(1, 1, 1), 5.0)
	if on:
		_word(STAGES.alchemy[mini(2, int(t / FIRE_TIME * 3.0))], 54, 40, GOLD)
		_bar(t / FIRE_TIME)

func _bar(k: float) -> void:
	draw_rect(Rect2(40, size.y - 26, size.x - 80, 12), Color(0, 0, 0, 0.6))
	draw_rect(Rect2(40, size.y - 26, (size.x - 80) * clampf(k, 0.0, 1.0), 12), GOLD)

func _draw_anvil() -> void:
	var mid := Vector2(size.x * 0.515, size.y * ANVIL_TOP)
	_pic("fx_glow", mid + Vector2(0, 230), 460.0, Color(1.0, 0.5, 0.2, 0.35 + 0.1 * sin(t * 9.0)))
	var glow := Color(1.0, 0.45, 0.12).lerp(Color(1.0, 0.9, 0.5), 0.5 + 0.5 * sin(t * 5.0))
	draw_rect(Rect2(mid + Vector2(-90, -20), Vector2(180, 20)), glow)
	draw_rect(Rect2(mid + Vector2(-90, -20), Vector2(180, 20)), INK, false, 4.0)
	var c := mid + Vector2(0, -10)
	if on:
		draw_arc(c, 230.0 * MARK, 0, TAU, 64, Color(0.95, 1.0, 0.85), 9.0, true)
		if pause <= 0.0:
			draw_arc(c, maxf(4.0, 230.0 * ring), 0, TAU, 72, GOLD, 7.0, true)
		else:
			_sparks(c, marks[-1] if not marks.is_empty() else 0.0)
		_word(STAGES.forging[mini(2, blow * 3 / BLOWS)], 54, 40, GOLD)
	for i in BLOWS:
		var p := Vector2(size.x / 2.0 + (i - (BLOWS - 1) / 2.0) * 48.0, size.y - 40)
		draw_circle(p, 16, INK)
		draw_circle(p, 12, Color(0.35, 0.28, 0.22) if i >= marks.size() else Color(0.75, 0.15, 0.1).lerp(Color(1.0, 0.85, 0.35), marks[i]))

func _sparks(c: Vector2, k: float) -> void:
	if marks.is_empty():
		return
	var out := 1.0 - pause / 0.35
	for i in int(6 + 14 * k):
		var an := i * 2.399 + blow
		var d := Vector2(cos(an), -absf(sin(an))) * (40.0 + 190.0 * out * (0.5 + 0.5 * fmod(i * 0.37, 1.0)))
		draw_line(c + d, c + d * 1.14, Color(1.0, 0.85, 0.4, 1.0 - out), 5.0)

func _draw_brush() -> void:
	var pad := Rect2(PAD.position * size, PAD.size * size)
	draw_rect(pad.grow(4), INK)
	draw_rect(pad, Color(0.93, 0.83, 0.55))
	draw_rect(pad.grow(-14), Color(0.75, 0.2, 0.12, 0.7), false, 4.0)
	var at := func(v: Vector2) -> Vector2: return pad.position + v * pad.size
	for i in range(1, nodes.size()):
		draw_line(at.call(nodes[i - 1]), at.call(nodes[i]), Color(0.5, 0.3, 0.15, 0.22), 16.0)
	for i in range(1, at_node):
		var a: Vector2 = at.call(nodes[i - 1])
		var b: Vector2 = at.call(nodes[i])
		draw_line(a, b, Color(1.0, 0.5, 0.25, 0.45), 30.0, true)
		draw_line(a, b, Color(0.78, 0.1, 0.06), 15.0, true)
		draw_circle(b, 7.5, Color(0.78, 0.1, 0.06))
	if on:
		if at_node > 0:
			draw_line(at.call(nodes[at_node - 1]), get_local_mouse_position(), Color(0.78, 0.1, 0.06, 0.6), 10.0, true)
		if at_node < nodes.size():
			var n: Vector2 = at.call(nodes[at_node])
			draw_circle(n, 26.0 + 5.0 * sin(t * 8.0), Color(1.0, 0.75, 0.2, 0.55))
			draw_arc(n, 30.0, 0, TAU, 32, Color(0.6, 0.12, 0.05), 5.0, true)
			draw_string(UiTheme.brush_font(), n + Vector2(-12, 11), str(at_node + 1), HORIZONTAL_ALIGNMENT_CENTER, 24, 28, INK)
		_word(STAGES.talisman[mini(2, at_node * 3 / NODES)], 54, 40, GOLD)
		_bar(1.0 - t / brush_time())
