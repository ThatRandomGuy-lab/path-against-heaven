class_name CutoutRig
extends Node2D
## Cut-out rig: builds a bone hierarchy from art/rigs/<name>/rig.json and shows procedural poses.
## Each part is a Node2D "bone" at its pivot; its Sprite2D is offset so the pivot is the origin.
## The rig is a pure view: whoever owns it calls pose(state, time, state_time) every frame.
## Part z is relative to the rig node, so several rigs never interleave their limbs.

var bones := {}            # part name -> Node2D
var kind := "biped"        # "biped" or "quad" (has a "body" root)
var foot_offset := 0.0     # px from the root pivot down to the feet, after scaling
var facing := -1           # -1 = facing left (source art), 1 = right
var frozen := false        # legacy flag for tests; the rig never animates on its own
var tint := Color(1, 1, 1) # per-fighter recolour (prototype rival)

func load_rig(rig_name: String, scale_px: float = 0.45) -> void:
	var dir := "res://art/rigs/%s/" % rig_name
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(dir + "rig.json"))
	var parts: Dictionary = data.parts
	var root_pivot_y := 0.0
	var bottom := 0.0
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
		bottom = maxf(bottom, p.origin[1] + p.size[1])
		if p.parent == null:
			root_pivot_y = p.pivot[1]
	# Draw order without z_index (z would break Y-sorting against props and other actors):
	# siblings are added in ascending part z; parts below their parent use show_behind_parent.
	var order: Array = parts.keys()
	order.sort_custom(func(a, b): return int(parts[a].z) < int(parts[b].z))
	for pname in order:
		var p: Dictionary = parts[pname]
		var bone: Node2D = bones[pname]
		bone.z_index = 0
		if p.parent == null:
			add_child(bone)
			bone.position = Vector2.ZERO
		else:
			var par: Dictionary = parts[p.parent]
			bones[p.parent].add_child(bone)
			bone.position = Vector2(p.pivot[0] - par.pivot[0], p.pivot[1] - par.pivot[1])
			bone.show_behind_parent = int(p.z) < int(par.z)
	kind = "quad" if bones.has("body") else "biped"
	scale = Vector2(scale_px, scale_px)
	foot_offset = (bottom - root_pivot_y) * scale_px
	position.y = -foot_offset  # owner's origin = feet on the ground

func set_facing(dir: int) -> void:
	facing = dir
	scale.x = absf(scale.y) * (1.0 if dir == -1 else -1.0)

func flash(amount: float) -> void:
	# hit flash: push colours towards white
	var m := 1.0 + amount * 2.0
	modulate = Color(tint.r * m, tint.g * m, tint.b * m, modulate.a)

func _r(part: String, deg: float) -> void:
	if bones.has(part):
		bones[part].rotation = deg_to_rad(deg)

func _reset() -> void:
	for k in bones:
		bones[k].rotation = 0.0
	var root: Node2D = bones["body"] if kind == "quad" else bones["torso"]
	root.position = Vector2.ZERO

## Pure function of time: s = state, time = global clock, st = time in state, k = 0..1 progress.
func pose(s: String, time: float, st: float, k: float = 0.0) -> void:
	if bones.is_empty():
		return
	_reset()
	if kind == "quad":
		_pose_quad(s, time, st, k)
	else:
		_pose_biped(s, time, st, k)

func _pose_biped(s: String, time: float, st: float, k: float) -> void:
	var torso: Node2D = bones["torso"]
	match s:
		"idle", "stun":
			var b := sin(time * 2.2)
			torso.position.y = b * 4.0
			_r("head", b * 1.5 + (12.0 if s == "stun" else 0.0))
			_r("arm_up_front", 3 + b * 2)
			_r("arm_lo_front", -4 - b * 2)
			_r("arm_back", -2 - b * 2)
		"run":
			var c := sin(time * 11.0)
			torso.position.y = -absf(c) * 14.0
			torso.rotation = deg_to_rad(-8)
			_r("thigh_front", c * 32)
			_r("shin_front", maxf(0, -c) * 40)
			_r("thigh_back", -c * 32)
			_r("shin_back", maxf(0, c) * 40)
			_r("arm_up_front", -c * 35)
			_r("arm_lo_front", -25)
			_r("arm_back", c * 30)
		"jump", "fly":
			torso.rotation = deg_to_rad(-6)
			_r("thigh_front", -35)
			_r("shin_front", 55)
			_r("thigh_back", 20)
			_r("shin_back", 35)
			_r("arm_up_front", 30 if s == "jump" else 55)
			_r("arm_back", 35 if s == "jump" else 60)
		"attack":
			# k: 0..0.35 wind-up, 0.35..0.6 strike, rest recovery
			var wind := clampf(k / 0.35, 0, 1)
			var strike := clampf((k - 0.35) / 0.25, 0, 1)
			_r("arm_up_front", lerpf(0, -150, wind) + strike * 230)
			_r("arm_lo_front", lerpf(-30, 10, strike))
			torso.rotation = deg_to_rad(lerpf(6, -14, strike))
			torso.position.x = -strike * 30
			_r("thigh_front", -strike * 20)
			_r("thigh_back", strike * 18)
		"cast", "ultimate":
			var k2 := clampf(k / 0.4, 0, 1)
			_r("arm_up_front", -lerpf(0, 160 if s == "ultimate" else 95, k2))
			_r("arm_lo_front", -lerpf(0, 10, k2))
			_r("arm_back", -lerpf(0, 70 if s == "ultimate" else 40, k2))
			_r("head", -5 * k2)
			if s == "ultimate":
				torso.position.y = -sin(k * PI) * 40.0
		"hit":
			var k3 := 1.0 - k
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
		"dead":
			var k4 := clampf(st / 0.8, 0, 1)
			torso.rotation = deg_to_rad(lerpf(0, 80, k4))
			torso.position.y = lerpf(0, 260, k4)
			_r("head", 20 * k4)
			_r("arm_up_front", 60 * k4)
			_r("thigh_front", -20 * k4)

func _pose_quad(s: String, time: float, st: float, k: float) -> void:
	var body: Node2D = bones["body"]
	match s:
		"idle", "stun":
			var b := sin(time * 2.5)
			body.position.y = b * 3.0
			_r("head", b * 2 + (15.0 if s == "stun" else 0.0))
			_r("tail", sin(time * 3.1) * 8)
		"run", "dash":
			var c := sin(time * (13.0 if s == "run" else 20.0))
			body.position.y = -absf(c) * 16.0
			body.rotation = deg_to_rad(c * 4)
			_r("leg_f_near", c * 30)
			_r("leg_f_far", -c * 30)
			_r("leg_b_near", -c * 28)
			_r("leg_b_far", c * 28)
			_r("tail", -10 + c * 12)
			_r("head", -c * 4)
		"attack":  # bite: lunge head down and forward
			var strike := sin(clampf(k, 0, 1) * PI)
			body.rotation = deg_to_rad(-8 * strike)
			body.position.x = -40 * strike
			_r("head", -18 * strike)
			_r("leg_f_near", 25 * strike)
			_r("leg_b_near", -20 * strike)
		"pounce", "jump":
			body.rotation = deg_to_rad(-14)
			_r("leg_f_near", 55)
			_r("leg_f_far", 45)
			_r("leg_b_near", -50)
			_r("leg_b_far", -40)
			_r("tail", -20)
			_r("head", -10)
		"cast":  # howl
			var h := clampf(k / 0.3, 0, 1)
			_r("head", 35 * h)
			body.rotation = deg_to_rad(8 * h)
			_r("tail", 25 * h)
		"hit":
			body.position.x = 30 * (1.0 - k)
			_r("head", 15 * (1.0 - k))
		"dead":
			var k4 := clampf(st / 0.8, 0, 1)
			body.rotation = deg_to_rad(lerpf(0, 25, k4))
			body.position.y = lerpf(0, 60, k4)
			for leg in ["leg_f_near", "leg_f_far", "leg_b_near", "leg_b_far"]:
				_r(leg, lerpf(0, -70, k4))
			_r("head", 30 * k4)
