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

var _shape := {}           # BodyShape.solve() of this person ({} = the painted body)
var _shape_src := {}       # the rig's parts before the limbs moved
var _stoop := 0.0          # 0..1: an old back

var _hang := false         # the hair falls down the back (hung from the chest, at the head) instead of a ponytail
const OUTFIT_PARTS := {
	"fighter": ["chest", "pelvis", "apron"],
	"scholar": ["chest", "pelvis", "apron", "sash_tail", "arm_up_front", "arm_up_back", "arm_lo_front", "arm_lo_back"],
	"wanderer": ["sash_tail", "arm_up_front", "arm_up_back", "arm_lo_front", "arm_lo_back"],
}

const OUTFIT := "res://art/rigs/%s/outfits/%s/"

static func has_outfit(rig_name: String, outfit: String) -> bool:
	return outfit != "" and FileAccess.file_exists(OUTFIT % [rig_name, outfit] + "parts.json")

## `body` = BodyShape sliders of this person ({} = the painted body; beasts have none).
## `hair` = a hairstyle of this rig (rig.json "hair"); "" or an unknown one = the painted ponytail.
func load_rig(rig_name: String, scale_px: float = 0.45, body := {}, hair := "", outfit := "") -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS   # limbs are drawn at 0.15-0.34 of their size: without mipmaps their edges look jagged
	var dir := "res://art/rigs/%s/" % rig_name
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(dir + "rig.json"))
	if String(data.get("type", "")) == "serpent":
		_load_serpent(dir, data, scale_px)
		return
	var parts: Dictionary = data.parts
	var style: Dictionary = data.get("hair", {}).get(hair, {})
	var tex := {}
	var borrowed := {}
	if rig_name.ends_with("_village") and OUTFIT_PARTS.has(outfit):
		var source := "res://art/rigs/%s/" % rig_name.trim_suffix("_village")
		var painted: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(source + "rig.json"))
		# Keep the painted origin, bounds and pivot together for BodyShape and the sprite.
		for part in OUTFIT_PARTS[outfit]:
			parts[part] = painted.parts[part]
			borrowed[part] = source + part + ".png"
	elif has_outfit(rig_name, outfit):   # DESIGN/62: a fighting outfit painted whole; only the head and hair stay the rig's own
		var worn: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(OUTFIT % [rig_name, outfit] + "parts.json"))
		for part in worn:
			parts[part] = worn[part]
			borrowed[part] = OUTFIT % [rig_name, outfit] + part + ".png"
	if not style.is_empty():
		parts.head.merge(style.head, true)
		tex["head"] = "hair/%s" % hair
		parts.erase("hair_back")
		_hang = style.back != null
		if _hang:   # over the back, under the near arm; it hangs from the head but turns by itself
			parts["hair_back"] = {"parent": "chest", "z": 5, "attach": {"to": "head", "at": style.back.pivot}}
			parts.hair_back.merge(style.back)
			tex["hair_back"] = "hair/%s_back" % hair
	if not body.is_empty() and parts.has("pelvis"):
		_shape = BodyShape.solve(body, parts)
		_shape_src = parts
		parts = BodyShape.shift_parts(parts, _shape)
		_stoop = float(body.get("stoop", 0.0))
		scale_px *= BodyShape.height(body)
	var root_pivot_y := 0.0
	var bottom := 0.0
	for pname in parts:
		var p: Dictionary = parts[pname]
		var bone := Node2D.new()
		bone.name = pname
		var spr := Sprite2D.new()
		spr.texture = load(borrowed.get(pname, dir + String(tex.get(pname, pname)) + ".png"))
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
	if bones.has("wing_near"):
		kind = "bird"
	elif bones.has("arm_near") and bones.has("torso"):
		kind = "brute"
	elif bones.has("body"):
		kind = "quad"
	else:
		kind = "biped"
	v2 = bones.has("pelvis")
	var rest: Dictionary = data.get("rest", {})
	_head_rest = float(rest.get("head", 0.0))
	var fist_at: Array = data.get("fist", [FIST.x, FIST.y])
	fist = Vector2(float(fist_at[0]), float(fist_at[1]))
	two_hand = bool(data.get("two_hand", false))
	_setup_legs(parts)
	if not _shape.is_empty():
		bones["head"].scale = Vector2.ONE * BodyShape.head_scale(body)
		apply_look({"robe": [], "hair": Color(0, 0, 0, 0)})
	_attach.clear()
	for pname in parts:
		var p2: Dictionary = parts[pname]
		if p2.has("attach"):
			var at: Array = p2["attach"]["at"]
			var to: String = p2["attach"]["to"]
			var tp: Array = parts[to]["pivot"]
			_attach.append([bones[pname], bones[to], Vector2(float(at[0]) - float(tp[0]), float(at[1]) - float(tp[1]))])
	_rest_pos.clear()
	for pname in bones:
		_rest_pos[pname] = bones[pname].position
	scale = Vector2(scale_px, scale_px)
	foot_offset = (bottom - root_pivot_y) * scale_px
	position.y = -foot_offset  # owner's origin = feet on the ground

# ------------------------------------------------------------------ rig v2 (M0g)
var v2 := false
var _attach: Array = []            # [bone, follow_bone, point in follow_bone space]
var _rest_pos := {}
var _move := ""
var _move_t := -1.0
var _pose := {}                    # last applied joint values
var _from := {}                    # pose at the start of a cross-fade
var _fade_t := 1.0
var _fade_len := 0.1
var _spring := {"hair_back": [0.0, 0.0], "sash_tail": [0.0, 0.0], "apron": [0.0, 0.0]}
var _prev_vx := 0.0
var _prev_drop := 0.0
var _head_rest := 0.0              # resting head tilt from rig.json (painted heads that look down)
var fist := FIST                   # fist centre relative to the wrist pivot, per rig
var _weapon: Node2D = null
var _weapon_spr: Sprite2D = null
var _weapon_tail: Sprite2D = null   # spear butt and its tassel: drawn behind the head, never across the face
const TAIL := 0.16   # sprite width fraction from the butt (the grip is at 0.30)
# two-handed spear (rigs whose rig.json says "two_hand"): the far fist takes the shaft behind or ahead of the near one
const GRIPS := [-160.0, -135.0, -185.0, 170.0, 230.0, 300.0, -240.0, 380.0]   # rig px along the shaft from the near fist
var two_hand := false
var _grip_w := 0.0
var _grip_s := -160.0
var _grip_rest := 0.0   # seconds the far hand stays off after losing the shaft, so it never flutters
var _grip_last: Array = []
var _grip_lo: Sprite2D = null   # copies of the far forearm and fist drawn with the weapon, over the body
var _grip_hand: Sprite2D = null
const WEAPON := {   # length in rig px, grip point as a fraction of the sprite width from the hilt end
	"sword": [560.0, 0.12], "saber": [520.0, 0.13], "spear": [1250.0, 0.30]}
const FIST := Vector2(-22.0, 40.0)   # fist centre relative to the wrist pivot (rig px)
const GUARD := {"sword": 0.24, "saber": 0.22, "spear": 0.73}   # sprite width fraction where the hilt ends
var _weapon_form := ""
var _shaft_y := 0.0   # texture row that sits in the fist
static var _shaft_rows := {}   # sprite path -> shaft row (a spear's tassel hangs below, so its middle is not the shaft)

## "full" | "hilt" (paint-over sources: the painted hand grips a handle) | "blade" (overlay on painted frames)
func set_weapon_part(part: String) -> void:
	if _weapon_spr == null or _weapon_spr.texture == null:
		return
	var w: float = _weapon_spr.texture.get_width()
	var h: float = _weapon_spr.texture.get_height()
	var g: float = float(GUARD.get(_weapon_form, 0.24)) * w
	match part:
		"hilt":
			_weapon_spr.region_enabled = true
			_weapon_spr.region_rect = Rect2(0, 0, g, h)
		"blade":
			_weapon_spr.region_enabled = true
			_weapon_spr.region_rect = Rect2(g, 0, w - g, h)
		_:
			_weapon_spr.region_enabled = false
	# keep the grip point fixed whichever part is shown
	var spec: Array = WEAPON.get(_weapon_form, [560.0, 0.12])
	var sc: float = _weapon_spr.scale.x
	var x0: float = -float(spec[1]) * w * sc + (g * sc if part == "blade" else 0.0)
	_weapon_spr.position = Vector2(x0, -_shaft_y * sc)
	_weapon_tail.visible = part == "full" and _weapon_form == "spear"
	if _weapon_tail.visible:
		var cut: float = roundf(TAIL * w)
		_weapon_tail.texture = _weapon_spr.texture
		_weapon_tail.scale = _weapon_spr.scale
		_weapon_tail.region_rect = Rect2(0, 0, cut, h)
		_weapon_tail.position = _weapon_spr.position
		_weapon_spr.region_enabled = true
		_weapon_spr.region_rect = Rect2(cut, 0, w - cut, h)
		_weapon_spr.position.x += cut * sc

## Painted-frame mode: hide the cut-out body but keep animating it (weapon blade + swing trail stay live).
func set_body_visible(vis: bool) -> void:
	for b in bones:
		for c in bones[b].get_children():
			if c is Sprite2D:
				c.visible = vis

## Held weapon for sword/saber/spear users (the same painted sprite as their projectile). "" = bare hands.
func set_weapon(sprite_name: String, form: String) -> void:
	if not v2:
		return
	if _weapon == null:
		_weapon = Node2D.new()
		_weapon.name = "weapon"
		_weapon_spr = Sprite2D.new()
		_weapon_spr.centered = false
		_grip_lo = Sprite2D.new()
		_weapon.add_child(_grip_lo)
		_weapon.add_child(_weapon_spr)
		_grip_hand = Sprite2D.new()
		_weapon.add_child(_grip_hand)
		_grip_lo.centered = false
		_grip_hand.centered = false
		_grip_lo.visible = false
		_grip_hand.visible = false
		_weapon_tail = Sprite2D.new()
		_weapon_tail.centered = false
		_weapon_tail.region_enabled = true
		_weapon_tail.z_index = -3   # hand z 5 -> 2: behind head and chest
		_weapon.add_child(_weapon_tail)
		bones["hand_front"].add_child(_weapon)
		_weapon.position = fist
		_weapon.show_behind_parent = true   # the fist wraps over the grip
	var path := "res://art/fx/gen/%s.png" % sprite_name
	if sprite_name == "" or not WEAPON.has(form) or not ResourceLoader.exists(path):
		_weapon.visible = false
		return
	var tex: Texture2D = load(path)
	_weapon_form = form
	var spec: Array = WEAPON[form]
	var sc: float = float(spec[0]) / float(tex.get_width())
	_shaft_y = _shaft_row(tex, path) if form == "spear" else tex.get_height() * 0.5
	_weapon_spr.texture = tex
	_weapon_spr.scale = Vector2(sc, sc)
	_weapon_spr.position = Vector2(-float(spec[1]) * tex.get_width() * sc, -_shaft_y * sc)
	_weapon.visible = true
	set_weapon_part("full")

## Middle row of the shaft, read just beyond the grip where only the shaft is painted.
static func _shaft_row(tex: Texture2D, path: String) -> float:
	if _shaft_rows.has(path):
		return _shaft_rows[path]
	var img := tex.get_image()
	if img.is_compressed():
		img.decompress()
	var rows: Array = []
	for i in 9:
		var x := int(img.get_width() * (0.34 + i * 0.02))
		var found: Array = []
		for y in img.get_height():
			if img.get_pixel(x, y).a > 0.6:
				found.append(y)
		if not found.is_empty():
			rows.append(float(found[found.size() / 2]) + 0.5)
	rows.sort()
	_shaft_rows[path] = rows[rows.size() / 2] if not rows.is_empty() else img.get_height() * 0.5
	return _shaft_rows[path]

## Drive a v2 rig. ctx: move, t (s in move), prog (0..1 cast progress), stance (form), vx (world px/s),
## facing, pitch (deg, + = aiming up), hit_back (bool), flee (bool), overlay ("" or item move), overlay_t.
func animate(ctx: Dictionary, dt: float) -> void:
	if bones.is_empty() or not v2:
		return
	var mv: String = ctx.get("move", "idle")
	var t: float = float(ctx.get("t", 0.0))
	if mv != _move or t + 0.0001 < _move_t:
		_from = _pose.duplicate()
		_fade_t = 0.0
		var md: Dictionary = RigAnim.MOVES.get(mv, {})
		# painted frames switch instantly; the hidden rig must match them (blade stays in the painted fist)
		_fade_len = 0.0 if bool(ctx.get("no_blend", false)) else float(md.get("blend", 0.1))
		_move = mv
	_move_t = t
	var pose := {}
	RigAnim.sample(mv, t, float(ctx.get("prog", 0.0)), String(ctx.get("stance", "")), pose)
	var md2: Dictionary = RigAnim.MOVES.get(mv, {})
	# legs keep running under an attack or cast while the fighter moves (no gliding)
	var legs_t: float = float(ctx.get("legs_run", -1.0))
	var run_legs: bool = mv == "run" or (legs_t >= 0.0 and (mv.begins_with("atk_") or mv.begins_with("tech_")))
	if run_legs:
		_gait_t = t if mv == "run" else legs_t
		if mv != "run" and bool(ctx.get("backwards", false)):
			_gait_t = -_gait_t
	# start-run lean and stop skid (additive, short)
	var lean: float = float(ctx.get("lean", 0.0))
	if lean > 0.0:
		pose["ch"] = float(pose["ch"]) - 9.0 * lean
		pose["fx"] = float(pose["fx"]) + 10.0 * lean
	var skid: float = float(ctx.get("skid", 0.0))
	if skid > 0.0:
		pose["ch"] = float(pose["ch"]) + 8.0 * skid
		pose["tb"] = float(pose["tb"]) + 22.0 * skid
		pose["sb"] = float(pose["sb"]) - 10.0 * skid
		pose["tf"] = float(pose["tf"]) - 16.0 * skid
		pose["lx"] = float(pose["lx"]) + 40.0 * skid   # the lead foot braces
		pose["py"] = float(pose["py"]) - 12.0 * skid
	var pitch: float = clampf(float(ctx.get("pitch", 0.0)), -50.0, 50.0)
	for j in md2.get("aim", []):
		pose[j] = float(pose[j]) + pitch
	if mv == "hurt" and bool(ctx.get("hit_back", false)):
		for j in ["ch", "hd", "fx"]:
			pose[j] = -float(pose[j])
	if bool(ctx.get("flee", false)) and mv == "run":
		pose["hd"] = float(pose["hd"]) + 12.0
		pose["ch"] = float(pose["ch"]) - 6.0
	var ov: String = ctx.get("overlay", "")
	if ov != "":
		var op := {}
		var ot: float = float(ctx.get("overlay_t", 0.0))
		RigAnim.sample(ov, ot, 0.0, String(ctx.get("stance", "")), op)
		var ol: float = float(RigAnim.MOVES[ov]["len"])
		var wgt: float = sin(clampf(ot / ol, 0.0, 1.0) * PI)
		for j in ["au", "al", "ha", "hd"]:
			pose[j] = lerpf(float(pose[j]), float(op[j]), wgt)
	if _fade_t < _fade_len and not _from.is_empty():
		var k: float = smoothstep(0.0, 1.0, _fade_t / _fade_len)
		for j in pose:
			var a0: float = float(_from.get(j, pose[j]))
			var b0: float = float(pose[j])
			if j == "w":   # weapon spins: blend the short way round
				b0 += 360.0 * roundf((a0 - b0) / 360.0)
			pose[j] = lerpf(a0, b0, k)
		_fade_t += dt
	_pose = pose
	var fresh: bool = _fade_t <= 0.0 and _gait_w < 0.0
	var gait_to := 1.0 if run_legs else 0.0
	var air_to := 1.0 if bool(md2.get("air", false)) else 0.0
	_gait_w = gait_to if fresh or _gait_w < 0.0 else move_toward(_gait_w, gait_to, dt / 0.1)
	_air_w = air_to if fresh or _air_w < 0.0 else move_toward(_air_w, air_to, dt / 0.08)
	_apply(pose, ctx, dt)
	_track_trail(mv, t, float(ctx.get("prog", 0.0)), dt)

func _apply(p: Dictionary, ctx: Dictionary, dt: float) -> void:
	var pel: Node2D = bones["pelvis"]
	pel.position = Vector2(-float(p["fx"]), -float(p["py"]))
	pel.rotation = deg_to_rad(float(p["pv"]))
	var map := {"chest": "ch", "head": "hd", "arm_up_front": "au", "arm_lo_front": "al", "hand_front": "ha",
		"arm_up_back": "bu", "arm_lo_back": "bl", "hand_back": "bh",
		"thigh_front": "tf", "shin_front": "sf", "thigh_back": "tb", "shin_back": "sb"}
	for b in map:
		if bones.has(b):
			bones[b].rotation = deg_to_rad(float(p[map[b]]))
	if bones.has("head"):
		bones["head"].rotation += deg_to_rad(_head_rest)
	if _stoop > 0.0 and _move != "death":   # the back bends, the eyes stay up, and the arms keep their aim
		bones["chest"].rotation -= deg_to_rad(24.0 * _stoop)
		bones["head"].rotation += deg_to_rad(11.0 * _stoop)
		bones["arm_up_front"].rotation += deg_to_rad(20.0 * _stoop)
	# shoulder reach: the near shoulder slides forward (-x) as the body turns into a strike
	if bones.has("arm_up_front"):
		bones["arm_up_front"].position = _rest_pos["arm_up_front"] + Vector2(-float(p["sr"]), 0.0)
	if _weapon:
		_weapon.rotation = deg_to_rad(90.0 + float(p["w"]))
	_solve_legs(p)
	# the back arm is placed after the legs may have moved the pelvis
	for a in _attach:
		var bone: Node2D = a[0]
		bone.position = _local_point(bone.get_parent(), a[1], a[2] + Vector2(0.0 if bone.name == "hair_back" else -float(p["br"]), 0.0))
	_two_hands(dt)
	_springs(p, ctx, dt)

# ------------------------------------------------------------------ two-handed grip
## Two-bone solve for the far arm so its fist lands on `target` (rig space): [shoulder, elbow, wrist] rotations, or []
## when the arm cannot get there with the elbow inside 0..155 degrees.
func _grip_solve(target: Vector2, hand_rot: float) -> Array:
	var up: Node2D = bones["arm_up_back"]
	var parent_rot := _in_rig(up.get_parent() as Node2D).get_rotation()
	var shoulder := _in_rig(up).origin
	var e: Vector2 = (bones["arm_lo_back"] as Node2D).position
	var wrist: Vector2 = (bones["hand_back"] as Node2D).position
	var r1 := 0.0
	var r2 := 0.0
	var rh := 0.0
	for n in 6:
		var f := wrist + fist.rotated(rh)
		var d := shoulder.distance_to(target)
		var c := (d * d - e.length_squared() - f.length_squared()) / (2.0 * e.length() * f.length())
		if absf(c) > 1.0:
			return []
		r2 = acos(c) - angle_difference(e.angle(), f.angle())
		if r2 < 0.0 or r2 > deg_to_rad(155.0):
			return []
		r1 = wrapf((target - shoulder).angle() - (e + f.rotated(r2)).angle() - parent_rot, -PI, PI)
		rh = clampf(wrapf(hand_rot - (parent_rot + r1 + r2), -PI, PI), -1.0, 1.0)   # knuckles follow the near hand
	# never an elbow or a fist thrown up across the face while the near hand holds the shaft low
	var near_y := (_in_rig(bones["hand_front"]) * fist).y
	var elbow := shoulder + e.rotated(parent_rot + r1)
	if near_y > shoulder.y and (target.y < shoulder.y - 20.0 or elbow.y < shoulder.y - 20.0):
		return []
	if bones.has("head"):   # the far forearm is drawn over the body, so it must not cross the face
		var head := _in_rig(bones["head"]) * Vector2(-20.0, -90.0)
		if Geometry2D.get_closest_point_to_segment(head, elbow, target).distance_to(head) < 95.0:
			return []
	return [r1, r2, rh]

func _two_hands(dt: float) -> void:
	if _grip_hand == null:
		return
	var sol: Array = []
	var holds: bool = two_hand and _weapon.visible and _weapon_form == "spear" and (_move == "idle" or _move.begins_with("atk_spear"))
	_grip_rest = maxf(0.0, _grip_rest - dt)
	if holds and _grip_rest <= 0.0:
		var hf := _in_rig(bones["hand_front"])
		var grip := hf * fist
		var along := Vector2.RIGHT.rotated(hf.get_rotation() + _weapon.rotation)
		var tries: Array = [_grip_s]   # stay where the hand already is while the arm can
		tries.append_array(GRIPS)
		for d in tries:
			sol = _grip_solve(grip + along * float(d), hf.get_rotation())
			if not sol.is_empty():
				_grip_s = float(d)
				break
	if sol.is_empty() and _grip_w > 0.0 and _grip_rest <= 0.0:
		_grip_rest = 0.2   # just let go: ease the arm back to its own pose
	_grip_w = move_toward(_grip_w, 0.0 if sol.is_empty() else 1.0, dt / 0.09)
	if not holds:
		_grip_w = 0.0 if _move == "run" or _move == "death" else _grip_w
	if not sol.is_empty():
		_grip_last = sol
	if _grip_w > 0.0 and not _grip_last.is_empty():
		var names := ["arm_up_back", "arm_lo_back", "hand_back"]
		for i in 3:
			var b: Node2D = bones[names[i]]
			b.rotation = lerp_angle(b.rotation, float(_grip_last[i]), _grip_w)
	var over := _grip_w > 0.5
	for pair in [[_grip_lo, "arm_lo_back"], [_grip_hand, "hand_back"]]:
		var copy: Sprite2D = pair[0]
		copy.visible = over and (bones[pair[1]].get_child(0) as Sprite2D).visible
		if copy.visible:
			var src := bones[pair[1]].get_child(0) as Sprite2D
			copy.texture = src.texture
			copy.offset = src.offset
			copy.modulate = src.modulate
			copy.material = src.material
			copy.transform = (_in_rig(bones["hand_front"]) * _weapon.transform).affine_inverse() * _in_rig(bones[pair[1]])

# ------------------------------------------------------------------ swing trail + snapshots
const TRAIL_LIFE := 0.13
var trail: Array = []   # [global tip position, age]

func _track_trail(mv: String, t: float, prog: float, dt: float) -> void:
	for p in trail:
		p[1] += dt
	while trail.size() > 0 and float(trail[0][1]) > TRAIL_LIFE:
		trail.pop_front()
	var active := false
	var md: Dictionary = RigAnim.MOVES.get(mv, {})
	if mv.begins_with("atk_"):
		active = t / float(md.get("len", 0.5)) < 0.55
	elif mv in ["tech_swords", "tech_rain", "tech_slam"]:
		active = prog > 0.5 and prog < 0.85
	if not active:
		return
	var tip: Vector2
	if _weapon and _weapon.visible and _weapon_spr.texture:
		var tw: float = _weapon_spr.texture.get_width()
		var cut: float = _weapon_spr.region_rect.position.x if _weapon_spr.region_enabled else 0.0
		tip = _weapon_spr.to_global(Vector2(tw - cut, _shaft_y))
	else:
		var aim: Array = md.get("aim", ["au"])
		var hand := "hand_back" if aim.size() > 0 and String(aim[0]) == "bu" else "hand_front"
		tip = bones[hand].to_global(fist)
	trail.append([tip, 0.0])

## Posed parts for an afterimage: [texture, global transform, sprite offset] per bone.
func snapshot() -> Array:
	var out: Array = []
	_collect(self, out)
	return out

func _collect(n: Node, out: Array) -> void:
	for c in n.get_children():
		if c is Sprite2D and c.visible and c.texture:
			var off: Vector2 = c.offset if not c.centered else -c.texture.get_size() * 0.5
			out.append([c.texture, c.get_global_transform(), off])
		_collect(c, out)

func _local_point(parent: Node2D, follow: Node2D, pt: Vector2) -> Vector2:
	# follow-bone point -> parent space (both under the same rig root)
	var g := _in_rig(follow) * pt
	return _in_rig(parent).affine_inverse() * g

## Cloth and hair trail behind the motion. Rig-local forward is -x, so a positive angle swings a hanging
## or backward-pointing part towards the front and down; drag is therefore negative.
func _springs(p: Dictionary, ctx: Dictionary, dt: float) -> void:
	dt = clampf(dt, 0.0, 1.0 / 30.0)
	if dt <= 0.0:
		return
	var fac: int = int(ctx.get("facing", facing))
	var vx: float = float(ctx.get("vx", 0.0)) * float(fac)        # forward speed, world px/s
	var acc: float = clampf((vx - _prev_vx) / dt, -4000.0, 4000.0)
	_prev_vx = vx
	var drop: float = bones["pelvis"].position.y
	var vy: float = clampf((drop - _prev_drop) / dt, -900.0, 900.0)   # + = body sinking
	_prev_drop = drop
	var pv: float = float(p["pv"])
	var lead_leg := 0.0   # how far a thigh swings forward under the front panel
	for t in ["thigh_front", "thigh_back"]:
		if bones.has(t):
			lead_leg = maxf(lead_leg, rad_to_deg(bones[t].rotation + bones["pelvis"].rotation))
	var specs := {   # target, stiffness, damping, limit, drag per px/s, push
		"hair_back": [-(pv + float(p["ch"]) + float(p["hd"])) * 0.8, 70.0, 7.0, 36.0, 0.05, -(acc * 0.012 + vy * 0.45)],
		"sash_tail": [-pv * 0.9 - float(p["ch"]) * 0.2, 55.0, 5.0, 35.0, 0.045, -(acc * 0.015 + vy * 0.35)],
		"apron": [-pv * 0.9, 110.0, 13.0, 18.0, 0.018, -(acc * 0.006 + vy * 0.1)],
	}
	if _hang:   # hanging hair is heavier: it stays upright and trails a little
		specs["hair_back"] = [-(pv + float(p["ch"])) * 0.85 + 2.0, 60.0, 8.0, 40.0, 0.04, -(acc * 0.009 + vy * 0.2)]
	for b in specs:
		if not bones.has(b):
			continue
		var sp: Array = specs[b]
		var st: Array = _spring[b]
		var target: float = float(sp[0]) - vx * float(sp[4])
		var a: float = float(sp[1]) * (target - st[0]) - float(sp[2]) * st[1] + float(sp[5])
		st[1] += a * dt
		st[0] = clampf(st[0] + st[1] * dt, -float(sp[3]), float(sp[3]))
		var follow: float = clampf(lead_leg * 0.6, 0.0, 24.0) if b == "apron" else 0.0
		bones[b].rotation = deg_to_rad(st[0] + follow)

# ------------------------------------------------------------------ legs: planted feet and the run gait
## One run cycle covers this much ground (world px): actor.gd advances it by speed / 330 per second.
const CYCLE_PX := 330.0 * 0.62
var _legs: Array = []      # per leg: {thigh, shin, hip, v1 (knee from hip), v2 (sole centre from knee), pts, x, ground, gait}
var _gait_t := 0.0
var _gait_w := -1.0
var _air_w := -1.0
var ground_y := 0.0        # rig-space y of the ground under the near foot

func _setup_legs(parts: Dictionary) -> void:
	_legs.clear()
	_gait_w = -1.0
	_air_w = -1.0
	if not (v2 and parts.has("shin_front") and parts["shin_front"].has("sole")):
		return
	var pel := _v(parts["pelvis"]["pivot"])
	for side in ["front", "back"]:
		var sh: Dictionary = parts["shin_" + side]
		var hip := _v(parts["thigh_" + side]["pivot"])
		var knee := _v(sh["pivot"])
		var toe := _v(sh["sole"][0])
		var heel := _v(sh["sole"][1])
		var mid := (toe + heel) * 0.5
		_legs.append({"thigh": bones["thigh_" + side], "shin": bones["shin_" + side], "hip": hip - pel, "v1": knee - hip,
			"v2": mid - knee, "pts": [toe - mid, heel - mid], "x": mid.x - pel.x, "ground": maxf(toe.y, heel.y) - pel.y,
			"gait": 0.0 if side == "front" else 0.5})
	ground_y = float(_legs[0].ground)

static func _v(a: Array) -> Vector2:
	return Vector2(float(a[0]), float(a[1]))

## How far the lowest sole point hangs below the sole centre when the boot is turned by `rot`.
static func _sole_drop(leg: Dictionary, rot: float) -> float:
	return maxf((leg.pts[0] as Vector2).rotated(rot).y, (leg.pts[1] as Vector2).rotated(rot).y)

## Turn hip and knee so the sole centre lands on `foot` (pelvis space is rig space before the pelvis moves).
## knee_w 0 keeps the painted knee and slides the boot up into the loose trouser leg; 1 bends the knee.
static func _reach(leg: Dictionary, hip: Vector2, foot: Vector2, knee_w: float) -> Array:
	var v1: Vector2 = leg.v1
	var v2_: Vector2 = leg.v2
	var d := hip.distance_to(foot)
	var a := v1.length()
	var b := v2_.length()
	var rest_d := (v1 + v2_).length()
	var k := maxf(knee_w, smoothstep(12.0, 75.0, rest_d - d))
	var bent := acos(clampf((d * d - a * a - b * b) / (2.0 * a * b), -1.0, 1.0))
	var sf := lerpf(0.0, angle_difference(v2_.angle(), v1.angle()) - bent, k)
	var u := v2_.rotated(sf)
	var dot := v1.dot(u)
	var disc := dot * dot - a * a * (b * b - d * d)
	var len_k := clampf((-dot + sqrt(maxf(disc, 0.0))) / (a * a), 0.72, 1.05)
	var th := (foot - hip).angle() - (v1 * len_k + u).angle()
	return [wrapf(th, -PI, PI), sf, len_k]

## Sole target for one leg of the run: on the ground it moves back at exactly the run speed, then swings through.
func _gait_foot(leg: Dictionary, t: float) -> Array:   # [x, lift]
	var stride := CYCLE_PX / maxf(absf(scale.y), 0.01)
	var travel := minf(stride * 0.36, 400.0)
	var duty := travel / stride
	var ph := fposmod(t / 0.62 - float(leg.gait), 1.0)
	var x0: float = float(leg.hip.x) - travel * 0.5   # touchdown, ahead of the hip (forward is -x)
	if ph < duty:
		return [x0 + stride * ph, 0.0]
	var s := (ph - duty) / (1.0 - duty)
	var m := stride * (1.0 - duty)   # leaves and lands moving with the ground
	var s2 := s * s
	var s3 := s2 * s
	var x := (2.0 * s3 - 3.0 * s2 + 1.0) * (x0 + travel) + (s3 - 2.0 * s2 + s) * m * 0.55 + (-2.0 * s3 + 3.0 * s2) * x0 + (s3 - s2) * m * 0.3
	var lift := 165.0 * pow(sin(PI * pow(s, 0.75)), 1.4)
	return [x, lift]

func _solve_legs(p: Dictionary) -> void:
	if _legs.is_empty():
		return
	var pel: Node2D = bones["pelvis"]
	var py: float = float(p["py"])
	var deep := smoothstep(90.0, 170.0, -py)                       # kneeling and falling
	var free := maxf(maxf(_air_w, smoothstep(8.0, 45.0, py)), deep)  # feet off their marks
	var lead: int = 0 if float(_legs[0].x) < float(_legs[1].x) else 1
	var g := clampf(_gait_w, 0.0, 1.0)
	# weight drops if a planted foot would be out of reach
	var drop := 0.0
	var targets: Array = []
	for i in _legs.size():
		var leg: Dictionary = _legs[i]
		var x: float = float(leg.x)
		var lift := 0.0
		if i == lead:
			x -= float(p["lx"])
			lift = maxf(0.0, float(p["ly"]))
		if g > 0.0:
			var gf := _gait_foot(leg, _gait_t)
			x = lerpf(x, float(gf[0]), g)
			lift = lerpf(lift, float(gf[1]), g)
		targets.append(Vector2(x, float(leg.ground) - lift))
		var hip: Vector2 = pel.transform * (leg.hip as Vector2)
		var max_d: float = (leg.v1 as Vector2).length() * 1.035 + (leg.v2 as Vector2).length()
		var dx := minf(absf(x - hip.x), max_d * 0.9)
		var low_y: float = float(targets[i].y) - _sole_drop(leg, 0.0) - sqrt(max_d * max_d - dx * dx)
		drop = maxf(drop, (low_y - hip.y) * (1.0 - free))
	pel.position.y += minf(drop, 120.0)
	for i in _legs.size():
		var leg: Dictionary = _legs[i]
		var th: float = leg.thigh.rotation
		var sf: float = leg.shin.rotation
		var len_k := 1.0
		if free < 1.0:
			var hip: Vector2 = pel.transform * (leg.hip as Vector2)
			var foot: Vector2 = targets[i]
			var sol: Array = []
			var rot := 0.0
			for n in 8:   # the boot turns with the shin: keep its lowest point on the ground
				if not sol.is_empty():
					rot = lerp_angle(rot, float(sol[0]) + float(sol[1]), 0.75)
				foot.y = targets[i].y - _sole_drop(leg, rot)
				sol = _reach(leg, hip, foot, g)
			th = lerp_angle(float(sol[0]) - pel.rotation, th, free)
			sf = lerp_angle(float(sol[1]), sf, free)
			len_k = lerpf(float(sol[2]), 1.0, free)
		leg.thigh.rotation = th
		leg.shin.rotation = sf
		leg.shin.position = (leg.v1 as Vector2) * len_k
	# nothing sinks into the ground; a kneel or a fall settles onto it
	var low := -INF
	for leg in _legs:
		var x_shin := _in_rig(leg.shin)
		for pt in leg.pts:
			low = maxf(low, (x_shin * ((leg.v2 as Vector2) + (pt as Vector2))).y)
		low = maxf(low, x_shin.origin.y + 40.0)
	if _move == "death":
		low = maxf(low, _lowest_point())
	var sink := low - ground_y
	if sink > 0.0:
		pel.position.y -= sink
	else:
		pel.position.y -= sink * smoothstep(15.0, 60.0, -py) * (1.0 - clampf(_air_w, 0.0, 1.0))

## A bone's transform in rig space (works outside the tree, for tests).
func _in_rig(bone: Node2D) -> Transform2D:
	var t := bone.transform
	var n := bone.get_parent()
	while n != self:
		t = (n as Node2D).transform * t
		n = n.get_parent()
	return t

func _lowest_point() -> float:
	var low := -INF
	for name in ["head", "chest", "arm_lo_front", "arm_lo_back", "hand_front", "hand_back"]:
		var spr: Sprite2D = bones[name].get_child(0)
		var r := Rect2(spr.offset, spr.texture.get_size()).grow(-14.0)
		var x := _in_rig(bones[name])
		for c in [r.position, r.end, Vector2(r.position.x, r.end.y), Vector2(r.end.x, r.position.y)]:
			low = maxf(low, (x * (c as Vector2)).y)
	return low

var turn_k := 1.0   # 0..1 width during a flip-turn (1 = normal)

func set_facing(dir: int) -> void:
	facing = dir
	scale.x = absf(scale.y) * (1.0 if dir == -1 else -1.0) * maxf(turn_k, 0.08)

## Painted-frame cross-dissolve: fade the cut-out body (not the weapon) in or out.
func set_body_alpha(a: float) -> void:
	for b in bones:
		for c in bones[b].get_children():
			if c is Sprite2D:
				c.visible = a > 0.01
				c.self_modulate.a = a

## Robe and hair colours of the key-coloured figures (Looks): one shared material for the clothes, one with the hair.
func apply_look(look: Dictionary) -> void:
	var cloth := Looks.material(look.robe)
	var hair := Looks.material(look.robe, look.hair)
	cloth.set_shader_parameter("soften_minification", true)
	hair.set_shader_parameter("soften_minification", true)
	for b in bones:
		for ch in bones[b].get_children():
			if ch is Sprite2D and ch != _weapon_spr and ch != _weapon_tail:
				ch.material = hair if b in ["head", "hair_back"] else cloth
				if not _shape.is_empty() and BodyShape.group(b) != "":   # every stretched part needs its own numbers
					ch.material = cloth.duplicate()
					BodyShape.set_uniforms(ch.material, b, _shape_src[b], _shape)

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
	var rk := "body" if kind in ["quad", "bird"] else ("pelvis" if v2 else "torso")
	if bones.has(rk):
		bones[rk].position = Vector2.ZERO

## Pure function of time: s = state, time = global clock, st = time in state, k = 0..1 progress.
func pose(s: String, time: float, st: float, k: float = 0.0) -> void:
	if bones.is_empty():
		return
	if v2:
		# legacy callers on a v2 rig: map the old state names onto the move library
		var m := {"attack": "atk_sword_0", "cast": "tech_seal", "ultimate": "tech_divine", "dead": "death", "hit": "hurt"}
		animate({"move": m.get(s, s if RigAnim.has_move(s) else "idle"), "t": st, "prog": k}, 1.0 / 60.0)
		return
	if kind == "serpent":
		_pose_serpent(s, time, st, k)
		return
	_reset()
	# beast techniques arrive as "cast:<id>"
	var tech := ""
	if s.begins_with("cast:"):
		tech = s.substr(5)
	match kind:
		"quad":
			if tech != "":
				s = "cast" if tech in ["howl", "howl_wave", "summon_cubs"] else ("pounce" if tech in ["pounce", "charge"] else "attack")
			_pose_quad(s, time, st, k)
		"bird": _pose_bird(s, tech, time, st, k)
		"brute": _pose_brute(s, tech, time, st, k)
		_: _pose_biped(s, time, st, k)

# ------------------------------------------------------------------ M1a.1 beast rigs
var hover := 0.0   # bird flight height (rig px)

func _pose_bird(s: String, tech: String, time: float, st: float, k: float) -> void:
	var body: Node2D = bones["body"]
	var flap := sin(time * 8.5)
	var h := hover
	match s:
		"dead":
			var k4 := clampf(st / 0.7, 0, 1)
			body.position.y = lerpf(-h, 0.0, k4)
			body.rotation = deg_to_rad(lerpf(0, 70, k4))
			_r("wing_near", 60 * k4)
			_r("wing_far", 50 * k4)
			return
		"hit":
			body.position = Vector2(40 * (1.0 - k), -h)
			_r("wing_near", 50)
			_r("wing_far", 40)
			return
	body.position.y = -h + flap * 18.0
	if tech == "dive" or s in ["dash", "pounce"]:
		# wings folded back, nose down: the dive
		body.rotation = deg_to_rad(-48)
		_r("wing_near", 85)
		_r("wing_far", 75)
		_r("tail", -10)
		return
	if tech != "":
		# storm call / strike: wings thrown high, body rearing
		var up := sin(clampf(k, 0, 1) * PI)
		body.rotation = deg_to_rad(10 * up)
		_r("wing_near", -18 * up + flap * 10)
		_r("wing_far", -14 * up + flap * 8)
		_r("tail", 12 * up)
		return
	var fast := 1.0 if s == "run" else 0.75
	_r("wing_near", 28 + flap * 42 * fast)
	_r("wing_far", 24 + sin(time * 8.5 - 0.35) * 36 * fast)
	_r("tail", sin(time * 3.0) * 6)
	body.rotation = deg_to_rad(-6 if s == "run" else -2)

func _pose_brute(s: String, tech: String, time: float, st: float, k: float) -> void:
	var torso: Node2D = bones["torso"]
	match s:
		"dead":
			var k4 := clampf(st / 0.8, 0, 1)
			torso.rotation = deg_to_rad(lerpf(0, -80, k4))
			torso.position.y = lerpf(0, 120, k4)
			_r("arm_near", 70 * k4)
			_r("arm_far", 50 * k4)
			return
		"hit":
			torso.position.x = 40 * (1.0 - k)
			torso.rotation = deg_to_rad(10 * (1.0 - k))
			_r("head", 12 * (1.0 - k))
			return
		"run", "dash":
			var c := sin(time * 7.0)
			torso.position.y = -absf(c) * 22.0
			torso.rotation = deg_to_rad(-8)
			_r("leg_near", c * 26)
			_r("leg_far", -c * 26)
			_r("arm_near", -c * 22 + 8)
			_r("arm_far", c * 22 + 8)
			return
	if tech == "throw" or tech == "boulder":
		# wind up behind the head with both hands, hurl forward
		var wind := clampf(k / 0.55, 0, 1)
		var rel := clampf((k - 0.55) / 0.25, 0, 1)
		_r("arm_near", lerpf(0, -160, wind) + 260 * rel)
		_r("arm_far", lerpf(0, -140, wind) + 220 * rel)
		torso.rotation = deg_to_rad(lerpf(0, 10, wind) - 22 * rel)
		_r("head", 8 * wind - 10 * rel)
		return
	if tech in ["slam", "stomp", "ape_slam", "boulder_rain"]:
		var up := clampf(k / 0.6, 0, 1)
		var down := clampf((k - 0.6) / 0.15, 0, 1)
		_r("arm_near", lerpf(0, -175, up) + 235 * down)
		_r("arm_far", lerpf(0, -170, up) + 225 * down)
		torso.rotation = deg_to_rad(lerpf(0, 8, up) - 30 * down)
		torso.position.y = 40 * down
		_r("leg_near", 15 * down)
		_r("leg_far", -15 * down)
		return
	if s == "attack" or tech != "":
		var strike := sin(clampf(k, 0, 1) * PI)
		_r("arm_near", 100 * strike)
		torso.rotation = deg_to_rad(-12 * strike)
		torso.position.x = -30 * strike
		return
	var b := sin(time * 1.8)
	torso.position.y = b * 6.0
	_r("arm_near", 4 + b * 3)
	_r("arm_far", 3 - b * 3)
	_r("head", b * 2)

# serpent: a head sprite + a tapering textured body that slithers behind it
var _sp_head: Sprite2D = null
var _sp_body: Line2D = null
var _sp_len := 900.0
var _sp_n := 16
var _sp_neck := Vector2.ZERO

func _load_serpent(dir: String, data: Dictionary, scale_px: float) -> void:
	kind = "serpent"
	_sp_len = float(data.get("length", 900.0))
	_sp_n = int(data.get("segments", 16))
	var btex: Texture2D = load(dir + "body.png")
	_sp_body = Line2D.new()
	_sp_body.texture = btex
	_sp_body.texture_mode = Line2D.LINE_TEXTURE_TILE
	_sp_body.width = float(btex.get_height()) * 1.25
	var curve := Curve.new()
	curve.add_point(Vector2(0.0, 1.0))
	curve.add_point(Vector2(0.55, 0.85))
	curve.add_point(Vector2(1.0, 0.12))
	_sp_body.width_curve = curve
	_sp_body.joint_mode = Line2D.LINE_JOINT_ROUND
	_sp_body.end_cap_mode = Line2D.LINE_CAP_ROUND
	_sp_body.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	add_child(_sp_body)
	_sp_head = Sprite2D.new()
	_sp_head.texture = load(dir + "head.png")
	_sp_head.centered = false
	var neck: Array = data.head.neck
	_sp_neck = Vector2(float(neck[0]), float(neck[1]))
	_sp_head.offset = -_sp_neck
	add_child(_sp_head)
	bones["head"] = _sp_head
	scale = Vector2(scale_px, scale_px)
	foot_offset = float(btex.get_height()) * 0.5 * scale_px
	position.y = -foot_offset
	_pose_serpent("idle", 0.0, 0.0, 0.0)

func _pose_serpent(s: String, time: float, st: float, k: float) -> void:
	if _sp_body == null:
		return
	var moving := s in ["run", "dash"]
	var speed := 7.0 if moving else 2.4
	var amp := 70.0 if moving else 46.0
	var head_pos := Vector2(0, -80.0)     # at rest the head is raised, ready to strike
	var head_rot := 14.0
	var tech := s.substr(5) if s.begins_with("cast:") else ""
	if moving:
		head_pos = Vector2(0, -30.0)
		head_rot = 4.0
	if s == "attack" or tech == "lunge" or tech == "bite":
		var strike := sin(clampf(k, 0, 1) * PI)
		head_pos = Vector2(-260.0 * strike, lerpf(-80.0, 10.0, strike))
		head_rot = lerpf(14.0, -8.0, strike)
		amp *= 1.0 - 0.7 * strike
	elif tech == "spit" or tech == "venom_rain":
		var rear := clampf(k / 0.55, 0, 1)
		var snap := clampf((k - 0.55) / 0.2, 0, 1)
		head_pos = Vector2(70.0 * rear - 140.0 * snap, -80.0 - 90.0 * rear + 70.0 * snap)
		head_rot = 14.0 + 26.0 * rear - 40.0 * snap
	elif s == "hit":
		head_pos += Vector2(70.0, -30.0) * (1.0 - k)
		head_rot += 18.0 * (1.0 - k)
	elif s == "dead":
		var k4 := clampf(st / 0.8, 0, 1)
		head_pos = Vector2(-20.0 * k4, lerpf(-80.0, 18.0, k4))
		head_rot = lerpf(14.0, -28.0, k4)
		amp *= 1.0 - 0.8 * k4
		speed *= 1.0 - k4
	var pts := PackedVector2Array()
	for i in _sp_n + 1:
		var u := float(i) / float(_sp_n)
		var x := head_pos.x * (1.0 - u) * (1.0 - u) + u * _sp_len
		# the neck carries the raised head; the rest lies on the ground in travelling S-curves
		var lift := head_pos.y * maxf(0.0, 1.0 - u * 3.2)
		var a := amp * clampf(u * 3.0, 0.0, 1.0) * (1.0 - 0.35 * u)
		var y := lift + a * sin(time * speed - u * 8.0)
		pts.append(Vector2(x, y))
	_sp_body.points = pts
	_sp_head.position = pts[0]
	var lead := (pts[1] - pts[0]).angle()   # body direction behind the head (points +x when straight)
	_sp_head.rotation = lead + deg_to_rad(head_rot)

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
			# slump: the legs fold out, the body drops to the ground, the head sags
			body.rotation = deg_to_rad(lerpf(0, -8, k4))
			body.position.y = lerpf(0, 70, k4)
			_r("leg_f_near", lerpf(0, -60, k4))
			_r("leg_f_far", lerpf(0, -45, k4))
			_r("leg_b_near", lerpf(0, 60, k4))
			_r("leg_b_far", lerpf(0, 45, k4))
			_r("head", -22 * k4)
