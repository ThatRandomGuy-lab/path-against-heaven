class_name PersonFigure
extends Control
## A fighter standing in a frame (DESIGN/25): the figure of PersonLook.figure(), breathing, turning left and right by
## itself; a click turns it at once. A taller body is taller here too.

const GAME := 0.17       # the rig is loaded at the size of the fights and zoomed in
const TURN_EVERY := 2.8
const TURN := 0.18

var fig := {}
var turning := true
var _rig: CutoutRig
var _holder: Node2D
var _dirty := false
var _t := 0.0
var _facing := -1
var _turn_t := 0.0
var _wait := TURN_EVERY

func _init() -> void:
	clip_contents = true
	_holder = Node2D.new()
	add_child(_holder)

## The hero in the robe of sect and rank.
func show_hero(c: Cultivator) -> void:
	show_figure(Looks.hero(c))

func show_look(p: Dictionary, age: float, lifespan: float, sect := "", rank := "none") -> void:
	show_figure(PersonLook.figure(p, age, lifespan, Looks.hero_robe(p, sect, rank)))

func show_figure(f: Dictionary) -> void:
	_dirty = _dirty or str([fig.get("rig"), fig.get("body"), fig.get("hair"), fig.get("robe")]) != str([f.rig, f.body, f.hair, f.robe])
	fig = f

func turn() -> void:
	_facing = -_facing
	_turn_t = TURN
	_wait = TURN_EVERY

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		turn()

func _build() -> void:   # at most once a frame, however fast a slider moves
	_dirty = false
	if _rig:
		_rig.queue_free()
		_holder.remove_child(_rig)
	_rig = CutoutRig.new()
	_holder.add_child(_rig)
	_rig.load_rig(fig.rig, GAME, fig.get("body", {}))
	_rig.apply_look(fig)

func _process(dt: float) -> void:
	if fig.is_empty() or not is_visible_in_tree():
		return
	if _dirty:
		_build()
	_t += dt
	_wait -= dt
	if turning and _wait <= 0.0:
		turn()
	_turn_t = maxf(0.0, _turn_t - dt)
	_rig.turn_k = absf(1.0 - 2.0 * _turn_t / TURN) if _turn_t > 0.0 else 1.0
	_rig.set_facing(_facing if _turn_t < TURN * 0.5 else -_facing)
	_rig.animate({"move": "idle", "t": _t, "prog": 0.0, "no_blend": true, "stance": ""}, dt)
	# the tallest body still fits
	var tall := _rig.foot_offset / BodyShape.height(fig.get("body", {})) * 2.05 * 1.09
	_holder.scale = Vector2.ONE * (size.y * 0.93 / tall)
	_holder.position = Vector2(size.x * 0.5, size.y * 0.96)
	queue_redraw()

func _draw() -> void:   # a soft shadow on the ground
	draw_set_transform(Vector2(size.x * 0.5, size.y * 0.955), 0.0, Vector2(1.0, 0.16))
	for k in 4:
		draw_circle(Vector2.ZERO, size.y * (0.17 - k * 0.025), Color(0.1, 0.07, 0.04, 0.1))
	draw_set_transform(Vector2.ZERO)
