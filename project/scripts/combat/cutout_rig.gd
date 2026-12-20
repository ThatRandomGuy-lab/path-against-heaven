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
	v2 = bones.has("pelvis")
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
var _weapon: Node2D = null
var _weapon_spr: Sprite2D = null
const WEAPON := {   # length in rig px, grip point as a fraction of the sprite width from the hilt end
	"sword": [560.0, 0.12], "saber": [520.0, 0.13], "spear": [1250.0, 0.30]}
const FIST := Vector2(-22.0, 40.0)   # fist centre relative to the wrist pivot (rig px)
const GUARD := {"sword": 0.24, "saber": 0.22, "spear": 0.62}   # sprite width fraction where the hilt ends
var _weapon_form := ""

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
	_weapon_spr.position = Vector2(x0, -h * sc * 0.5)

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
		_weapon.add_child(_weapon_spr)
		bones["hand_front"].add_child(_weapon)
		_weapon.position = FIST
		_weapon.show_behind_parent = true   # the fist wraps over the grip
	var path := "res://art/fx/gen/%s.png" % sprite_name
	if sprite_name == "" or not WEAPON.has(form) or not ResourceLoader.exists(path):
		_weapon.visible = false
		return
	var tex: Texture2D = load(path)
	_weapon_form = form
	var spec: Array = WEAPON[form]
	var sc: float = float(spec[0]) / float(tex.get_width())
	_weapon_spr.texture = tex
	_weapon_spr.scale = Vector2(sc, sc)
	_weapon_spr.position = Vector2(-float(spec[1]) * tex.get_width() * sc, -tex.get_height() * sc * 0.5)
	_weapon.visible = true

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
	if legs_t >= 0.0 and (mv.begins_with("atk_") or mv.begins_with("tech_")):
		var lp := {}
		RigAnim.sample("run", legs_t, 0.0, String(ctx.get("stance", "")), lp)
		for j in ["tf", "sf", "tb", "sb"]:
			pose[j] = lp[j]
		pose["py"] = float(pose["py"]) + float(lp["py"]) * 0.5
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
	# shoulder reach: the near shoulder slides forward (-x) as the body turns into a strike
	if bones.has("arm_up_front"):
		bones["arm_up_front"].position = _rest_pos["arm_up_front"] + Vector2(-float(p["sr"]), 0.0)
	# back arm hangs from the chest's far shoulder although it draws behind the pelvis
	for a in _attach:
		var bone: Node2D = a[0]
		var follow: Node2D = a[1]
		bone.position = _local_point(bone.get_parent(), follow, a[2] + Vector2(-float(p["br"]), 0.0))
	if _weapon:
		_weapon.rotation = deg_to_rad(90.0 + float(p["w"]))
	_springs(p, ctx, dt)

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
		tip = _weapon_spr.to_global(Vector2(tw, _weapon_spr.texture.get_height() * 0.5))
	else:
		var aim: Array = md.get("aim", ["au"])
		var hand := "hand_back" if aim.size() > 0 and String(aim[0]) == "bu" else "hand_front"
		tip = bones[hand].to_global(FIST)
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
	var g := follow.get_global_transform() * pt
	return parent.get_global_transform().affine_inverse() * g

func _springs(p: Dictionary, ctx: Dictionary, dt: float) -> void:
	dt = clampf(dt, 0.0, 1.0 / 30.0)
	if dt <= 0.0:
		return
	var fac: int = int(ctx.get("facing", facing))
	var vx: float = float(ctx.get("vx", 0.0)) * float(-fac)        # rig-local: forward is -x
	var acc: float = (vx - _prev_vx) / dt
	_prev_vx = vx
	var pv: float = float(p["pv"])
	var specs := {
		"hair_back": [-(pv + float(p["ch"]) + float(p["hd"])) * 0.8, 90.0, 9.0, 40.0],
		"sash_tail": [-pv * 0.9 - float(p["ch"]) * 0.2, 70.0, 6.0, 35.0],
		"apron": [-pv * 0.9 + float(p["tf"]) * 0.4, 120.0, 14.0, 22.0],
	}
	for b in specs:
		if not bones.has(b):
			continue
		var sp: Array = specs[b]
		var st: Array = _spring[b]
		var target: float = float(sp[0]) + vx * 0.035
		var a: float = float(sp[1]) * (target - st[0]) - float(sp[2]) * st[1] + acc * 0.02
		st[1] += a * dt
		st[0] = clampf(st[0] + st[1] * dt, -float(sp[3]), float(sp[3]))
		bones[b].rotation = deg_to_rad(st[0])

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
	var rk := "body" if kind == "quad" else ("pelvis" if v2 else "torso")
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
