class_name CutoutRig
extends Node2D
## M0.5 cut-out rig: builds a bone hierarchy from art/rigs/<name>/rig.json and drives it
## with procedural poses (no hand-keyed animation needed for the prototype).
## Each part is a Node2D "bone" at its pivot; its Sprite2D is offset so the pivot is the origin.

signal hit_frame  # emitted at the strike point of an attack

var bones := {}            # part name -> Node2D
var rest := {}             # part name -> rest rotation (always 0 here)
var state := "idle"
var t := 0.0
var state_t := 0.0
var facing := -1           # -1 = facing left (source art), 1 = right
var _hit_sent := false
var frozen := false        # tests: hold a pose set via pose()
var z_base := 10           # parts draw at z_base + part z (keeps back limbs above the stage)

const STATES := {"idle": 0.0, "run": 0.0, "attack": 0.45, "hit": 0.3, "dash": 0.25, "cast": 0.6, "death": 1.2}

func load_rig(rig_name: String, scale_px: float = 0.45) -> void:
	var dir := "res://art/rigs/%s/" % rig_name
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(dir + "rig.json"))
	var parts: Dictionary = data.parts
	# create bones
	for pname in parts:
		var p: Dictionary = parts[pname]
		var bone := Node2D.new()
		bone.name = pname
		var spr := Sprite2D.new()
		spr.texture = load(dir + pname + ".png")
		spr.centered = false
		spr.offset = Vector2(p.origin[0] - p.pivot[0], p.origin[1] - p.pivot[1])
		bone.add_child(spr)
		bones[pname] = bone
	# parent + local positions (pivot relative to parent pivot) + draw order
	for pname in parts:
		var p: Dictionary = parts[pname]
		var bone: Node2D = bones[pname]
		bone.z_index = z_base + int(p.z)
		bone.z_as_relative = false
		if p.parent == null:
			add_child(bone)
			bone.position = Vector2.ZERO
		else:
			var par: Dictionary = parts[p.parent]
			bones[p.parent].add_child(bone)
			bone.position = Vector2(p.pivot[0] - par.pivot[0], p.pivot[1] - par.pivot[1])
		rest[pname] = 0.0
	scale = Vector2(scale_px, scale_px)

func set_facing(dir: int) -> void:
	facing = dir
	scale.x = absf(scale.y) * (1 if dir == -1 else -1)

func play(s: String) -> void:
	if state == "death":
		return
	state = s
	state_t = 0.0
	_hit_sent = false

func is_busy() -> bool:
	return STATES.get(state, 0.0) > 0.0 and state_t < STATES[state]

func _r(part: String, deg: float) -> void:
	if bones.has(part):
		bones[part].rotation = deg_to_rad(deg)

func _process(delta: float) -> void:
	if frozen:
		return
	t += delta
	state_t += delta
	var dur: float = STATES.get(state, 0.0)
	if dur > 0.0 and state_t >= dur and state != "death":
		state = "idle"
		state_t = 0.0
	pose(state, t, state_t)

## Pure function of time, so tests can render any frame deterministically.
func pose(s: String, time: float, st: float) -> void:
	var torso: Node2D = bones.get("torso")
	if torso == null:
		return
	torso.position = Vector2.ZERO
	torso.rotation = 0.0
	for k in bones:
		if k != "torso": _r(k, 0)
	match s:
		"idle":
			var b := sin(time * 2.2)
			torso.position.y = b * 4.0
			_r("head", b * 1.5)
			_r("arm_up_front", 3 + b * 2)
			_r("arm_lo_front", -4 - b * 2)
			_r("arm_back", -2 - b * 2)
		"run":
			var c := sin(time * 11.0)
			torso.position.y = -absf(c) * 14.0
			torso.rotation = deg_to_rad(-8)  # lean forward (towards -x)
			_r("thigh_front", c * 32)
			_r("shin_front", maxf(0, -c) * 40)
			_r("thigh_back", -c * 32)
			_r("shin_back", maxf(0, c) * 40)
			_r("arm_up_front", -c * 35)
			_r("arm_lo_front", -25)
			_r("arm_back", c * 30)
		"attack":
			var k := st / STATES.attack
			var wind := clampf(k / 0.35, 0, 1)
			var strike := clampf((k - 0.35) / 0.25, 0, 1)
			var arm := lerpf(0, -150, wind) + strike * 230   # raise back, then slash forward-down
			_r("arm_up_front", arm)
			_r("arm_lo_front", lerpf(-30, 10, strike))
			torso.rotation = deg_to_rad(lerpf(6, -14, strike))
			torso.position.x = -strike * 30
			_r("thigh_front", -strike * 20)
			_r("thigh_back", strike * 18)
			if strike >= 1.0 and not _hit_sent:
				_hit_sent = true
				hit_frame.emit()
		"cast":
			var k2 := clampf(st / 0.25, 0, 1)
			_r("arm_up_front", -lerpf(0, 95, k2))
			_r("arm_lo_front", -lerpf(0, 10, k2))
			_r("arm_back", -lerpf(0, 40, k2))
			_r("head", -5 * k2)
		"hit":
			var k3 := 1.0 - st / STATES.hit
			torso.rotation = deg_to_rad(12 * k3)
			torso.position.x = 25 * k3
			_r("head", 10 * k3)
			_r("arm_up_front", 25 * k3)
		"dash":
			torso.rotation = deg_to_rad(-22)
			_r("thigh_front", -40)
			_r("shin_front", 50)
			_r("thigh_back", 35)
			_r("shin_back", 20)
			_r("arm_up_front", 60)
			_r("arm_back", 50)
		"death":
			var k4 := clampf(st / 0.8, 0, 1)
			torso.rotation = deg_to_rad(lerpf(0, 80, k4))
			torso.position.y = lerpf(0, 260, k4)
			_r("head", 20 * k4)
			_r("arm_up_front", 60 * k4)
			_r("thigh_front", -20 * k4)
