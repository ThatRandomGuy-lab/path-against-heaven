class_name BodyShape
extends RefCounted
## Body shapes for the cut-out figures (DESIGN/22, L1.3). One painted body is stretched live by the look shader, so
## sliders are free and every robe fits. A body is {slider: -1..1}; missing sliders are 0, the painted figure.
## All shapes of one person share the same row-by-row widths, so neighbouring pieces always meet.

const ADULT_AGE := Looks.ADULT_AGE
## Sliders everyone has, and those that open at 18. The youth list is plain on purpose: height, shoulders, weight.
const YOUTH_SLIDERS := ["height", "shoulders", "weight"]
const ADULT_SLIDERS := ["height", "shoulders", "weight", "muscle", "waist", "hips"]
const WOMAN_SLIDERS := ["bust"]   # adult women only
const NAMES := {"height": "Height", "shoulders": "Shoulders", "weight": "Weight", "muscle": "Muscle", "waist": "Waist",
	"hips": "Hips", "bust": "Bust"}
const YOUTH_LIMIT := 0.7          # a youth's sliders stop earlier

## Ready shapes to start from.
const PRESETS := {
	"slim": {"weight": -0.8, "muscle": -0.3},
	"normal": {},
	"strong": {"shoulders": 0.8, "muscle": 0.9, "weight": 0.1, "height": 0.6, "waist": -0.1},
	"heavy": {"weight": 1.0, "shoulders": 0.1, "height": -0.25},
	"old": {"weight": -0.6, "muscle": -0.6, "shoulders": -0.5, "height": -0.5},
}

static func sliders(gender: String, age: float) -> Array:
	if not Looks.adult(age):
		return YOUTH_SLIDERS.duplicate()
	return ADULT_SLIDERS + (WOMAN_SLIDERS if gender == "female" else [])

## Drops what this person may not have and keeps every slider inside its limits.
static func clean(body: Dictionary, gender: String, age: float) -> Dictionary:
	var out := {}
	var lim := 1.0 if Looks.adult(age) else YOUTH_LIMIT
	for s in sliders(gender, age):
		var v := clampf(float(body.get(s, 0.0)), -lim, lim)
		if absf(v) > 0.001:
			out[s] = v
	return out

## What age does by itself: old mortals and elders near the end of their years stoop and thin out.
## `worn` is 0..1, the share of the last quarter of the lifespan that is used up.
static func aged(body: Dictionary, worn: float) -> Dictionary:
	if worn <= 0.0:
		return body
	var out := body.duplicate()
	var w := clampf(worn, 0.0, 1.0)
	for s in PRESETS.old:
		out[s] = clampf(float(out.get(s, 0.0)) + float(PRESETS.old[s]) * w * 0.7, -1.0, 1.0)
	out["stoop"] = w
	return out

static func _v(body: Dictionary, s: String) -> float:
	return float(body.get(s, 0.0))

## Whole-figure size. The head shrinks and grows less than the body, so a tall person has a relatively small head.
static func height(body: Dictionary) -> float:
	return 1.0 + 0.09 * _v(body, "height")

static func head_scale(body: Dictionary) -> float:
	return pow(height(body), -0.6) * (1.0 - 0.02 * maxf(_v(body, "muscle"), 0.0) + 0.03 * maxf(_v(body, "weight"), 0.0))

## The stretch of a rig: {"torso": knots, "arm": ..., "leg": ..., "shift": {part: dx}}. A knot is [row, width, axis x].
static func solve(body: Dictionary, parts: Dictionary) -> Dictionary:
	var sh := _v(body, "shoulders")
	var wt := _v(body, "weight")
	var fat := maxf(wt, 0.0)
	var thin := minf(wt, 0.0)
	var mus := _v(body, "muscle")
	var y := func(p: String) -> float: return float(parts[p].pivot[1])
	var x := func(p: String) -> float: return float(parts[p].pivot[0])
	var axis: float = x.call("chest")
	var neck: float = y.call("head")
	var shoulder: float = y.call("arm_up_front")
	var waist: float = y.call("chest")
	var hip: float = y.call("thigh_front")
	var hem: float = float(parts["pelvis"].origin[1]) + float(parts["pelvis"].size[1])
	var hips := 1.0 + 0.2 * fat + 0.06 * thin + 0.12 * _v(body, "hips") + 0.02 * mus
	# a belly grows forward (the figure faces -x), so its rows stretch from an axis further back
	var back := 14.0 * fat
	var torso := [
		[neck, 1.0 + 0.05 * fat + 0.05 * mus, axis],
		[shoulder, 1.0 + 0.13 * sh + 0.07 * mus + 0.05 * fat + 0.03 * thin, axis],
		[lerpf(shoulder, waist, 0.5), 1.0 + 0.08 * sh + 0.08 * mus + 0.36 * fat + 0.05 * thin + 0.13 * _v(body, "bust"), axis + back * 0.4 + 14.0 * _v(body, "bust")],
		[waist, 1.0 + 0.5 * fat + 0.09 * thin + 0.03 * mus + 0.13 * _v(body, "waist"), axis + back],
		[lerpf(waist, hip, 0.55), lerpf(1.0, hips, 0.8) + 0.13 * fat, axis + back * 0.5],
		[hip, hips, axis],
		[maxf(hem, hip + 40.0), lerpf(1.0, hips, 0.7), axis],
	]
	var arm := 1.0 + 0.24 * mus + 0.2 * fat + 0.12 * thin
	var leg := 1.0 + 0.1 * mus + 0.13 * fat + 0.08 * thin + 0.06 * _v(body, "hips")
	var out := {"torso": torso, "shift": {}, "limbs": {}}
	for side: String in ["front", "back"]:
		var a: String = "arm_up_" + side
		var l: String = "arm_lo_" + side
		var h: String = "hand_" + side
		out.shift[a] = warp_x(torso, float(x.call(a)), float(y.call(a))) - float(x.call(a))
		var wrist: float = y.call(h)
		out.limbs["arm_" + side] = [[float(y.call(a)), arm, x.call(a)], [float(y.call(l)), arm, x.call(l)],
			[wrist, lerpf(1.0, arm, 0.45), x.call(h)], [wrist + 60.0, lerpf(1.0, arm, 0.3), x.call(h)]]
		var t: String = "thigh_" + side
		var s: String = "shin_" + side
		out.shift[t] = warp_x(torso, float(x.call(t)), hip) - float(x.call(t))
		var ankle := lerpf(float(y.call(s)), float(parts[s].origin[1]) + float(parts[s].size[1]), 0.55)
		var foot: float = parts[s].pivot[0]
		if parts[s].has("sole"):
			foot = (float(parts[s].sole[0][0]) + float(parts[s].sole[1][0])) * 0.5
		out.limbs["leg_" + side] = [[hip, leg, x.call(t)], [float(y.call(s)), leg, x.call(s)], [ankle, lerpf(1.0, leg, 0.35), foot], [ankle + 200.0, lerpf(1.0, leg, 0.35), foot]]
	return out

## Width and axis at a row: smooth between the knots (the shader uses the same rule).
static func at(knots: Array, row: float) -> Vector2:
	if row <= float(knots[0][0]):
		return Vector2(knots[0][1], knots[0][2])
	for i in range(1, knots.size()):
		if row <= float(knots[i][0]):
			var k := smoothstep(float(knots[i - 1][0]), float(knots[i][0]), row)
			return Vector2(lerpf(knots[i - 1][1], knots[i][1], k), lerpf(knots[i - 1][2], knots[i][2], k))
	return Vector2(knots[-1][1], knots[-1][2])

static func warp_x(knots: Array, px: float, row: float) -> float:
	var f := at(knots, row)
	return f.y + (px - f.y) * f.x

## Which stretch a part follows ("" = none: head and hair only scale).
static func group(part: String) -> String:
	if part in ["chest", "pelvis", "apron", "sash_tail"]:
		return "torso"
	var side := part.get_slice("_", part.get_slice_count("_") - 1)
	if part.begins_with("arm_") or part.begins_with("hand_"):
		return "arm_" + side
	if part.begins_with("thigh_") or part.begins_with("shin_"):
		return "leg_" + side
	return ""

## A copy of the rig's parts with the limbs moved to the new shoulders and hips.
static func shift_parts(parts: Dictionary, shape: Dictionary) -> Dictionary:
	var out := parts.duplicate(true)
	for side: String in ["front", "back"]:
		for g in [["arm_up_", "arm_lo_", "hand_"], ["thigh_", "shin_"]]:
			var dx: float = shape.shift[g[0] + side]
			for p in g:
				var d: Dictionary = out[p + side]
				d.pivot[0] = float(d.pivot[0]) + dx
				d.origin[0] = float(d.origin[0]) + dx
				if d.has("attach"):
					d["attach"]["at"][0] = float(d["attach"]["at"][0]) + dx
				for q in d.get("sole", []):
					q[0] = float(q[0]) + dx
	return out

## Shader numbers for one part (`src` is the part before shift_parts).
static func set_uniforms(m: ShaderMaterial, part: String, src: Dictionary, shape: Dictionary) -> void:
	var g := group(part)
	m.set_shader_parameter("shape_on", g != "")
	if g == "":
		return
	var knots: Array = shape.torso if g == "torso" else shape.limbs[g]
	var rows := PackedFloat32Array()
	var widths := PackedFloat32Array()
	var axes := PackedFloat32Array()
	for i in 7:
		var k: Array = knots[mini(i, knots.size() - 1)]
		rows.append(float(k[0]) + (0.0 if i < knots.size() else 1000.0 * (i - knots.size() + 1)))
		widths.append(float(k[1]))
		axes.append(float(k[2]))
	m.set_shader_parameter("k_row", rows)
	m.set_shader_parameter("k_width", widths)
	m.set_shader_parameter("k_axis", axes)
	m.set_shader_parameter("src_rect", Vector4(src.origin[0], src.origin[1], src.size[0], src.size[1]))
	m.set_shader_parameter("pad", ceilf(float(src.size[0]) * 0.45))
