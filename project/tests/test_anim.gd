extends SceneTree
## A1 motion polish: move timing is unchanged, joints stay in range and joined, planted feet stay planted.
var fails := 0
func check(c: bool, m: String) -> void:
	if c: print("PASS ", m)
	else: fails += 1; print("FAIL ", m)

const RIGS := ["m_v2", "m_c1", "f_adult", "f_youth"]
const SCALE := 0.17
const DT := 1.0 / 60.0
## [len, key times] of every move as gameplay was tuned against them.
const TIMING := {
	"idle": [2.6, [0.0, 0.5, 1.0]], "run": [0.62, [0.0, 0.25, 0.5, 0.75, 1.0]], "stun": [1.4, [0.0, 0.5, 1.0]],
	"jump": [0.5, [0.0, 1.0]], "hurt": [0.38, [0.0, 0.18, 0.6, 1.0]], "hurt_heavy": [0.6, [0.0, 0.15, 0.45, 0.75, 1.0]],
	"death": [0.95, [0.0, 0.2, 0.5, 1.0]], "ward": [1.6, [0.0, 0.5, 1.0]], "dash": [0.26, [0.0, 0.5, 1.0]], "blink": [0.2, [0.0, 1.0]],
	"atk_sword_0": [0.5, [0.0, 0.14, 0.55, 1.0]], "atk_sword_1": [0.5, [0.0, 0.14, 0.55, 1.0]], "atk_sword_2": [0.55, [0.0, 0.13, 0.5, 1.0]],
	"atk_saber_0": [0.55, [0.0, 0.15, 0.55, 1.0]], "atk_saber_1": [0.55, [0.0, 0.15, 0.55, 1.0]], "atk_saber_2": [0.6, [0.0, 0.16, 0.55, 1.0]],
	"atk_spear_0": [0.5, [0.0, 0.13, 0.5, 1.0]], "atk_spear_1": [0.55, [0.0, 0.15, 0.55, 1.0]], "atk_spear_2": [0.6, [0.0, 0.1, 0.2, 0.55, 1.0]],
	"atk_fist_0": [0.36, [0.0, 0.2, 0.6, 1.0]], "atk_fist_1": [0.38, [0.0, 0.2, 0.6, 1.0]], "atk_fist_2": [0.42, [0.0, 0.2, 0.6, 1.0]],
	"atk_palm_0": [0.5, [0.0, 0.16, 0.6, 1.0]], "atk_palm_1": [0.5, [0.0, 0.16, 0.6, 1.0]], "atk_palm_2": [0.55, [0.0, 0.17, 0.6, 1.0]],
	"atk_finger_0": [0.4, [0.0, 0.18, 0.6, 1.0]], "atk_finger_1": [0.4, [0.0, 0.18, 0.6, 1.0]], "atk_finger_2": [0.48, [0.0, 0.2, 0.6, 1.0]],
	"atk_spell_0": [0.5, [0.0, 0.16, 0.6, 1.0]], "atk_spell_1": [0.5, [0.0, 0.16, 0.6, 1.0]], "atk_spell_2": [0.6, [0.0, 0.18, 0.6, 1.0]],
	"tech_swords": [1.0, [0.0, 0.55, 0.72, 1.0]], "tech_rain": [1.0, [0.0, 0.5, 0.75, 1.0]], "tech_seal": [1.0, [0.0, 0.3, 0.62, 0.76, 1.0]],
	"tech_support": [1.0, [0.0, 0.4, 0.75, 1.0]], "tech_summon": [1.0, [0.0, 0.55, 0.75, 1.0]], "tech_divine": [1.0, [0.0, 0.45, 0.7, 1.0]],
	"tech_domain": [1.0, [0.0, 0.45, 0.8, 1.0]], "tech_slam": [1.0, [0.0, 0.5, 0.72, 1.0]],
	"item_talisman": [0.45, [0.0, 0.3, 1.0]], "item_pill": [0.5, [0.0, 0.4, 1.0]]}
## Child joint -> the part it must stay joined to.
const JOINTS := {"head": "chest", "hair_back": "head", "chest": "pelvis", "arm_up_front": "chest", "arm_lo_front": "arm_up_front",
	"hand_front": "arm_lo_front", "arm_up_back": "chest", "arm_lo_back": "arm_up_back", "hand_back": "arm_lo_back",
	"thigh_front": "pelvis", "shin_front": "thigh_front", "thigh_back": "pelvis", "shin_back": "thigh_back"}

var _alpha := {}   # "rig/part" -> Image

func _initialize() -> void:
	_timing()
	_ranges()
	for r in RIGS:
		_posed(r)
		_run_gait(r)
		if r != "m_v2":   # the old figure's polygon legs are not held to this
			_trouser_outline(r)
			_two_hand(r)
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(fails)

func _timing() -> void:
	var bad := []
	for mv in TIMING:
		var m: Dictionary = RigAnim.MOVES.get(mv, {})
		var times: Array = (m.get("keys", []) as Array).map(func(k): return float(k[0]))
		var same: bool = not m.is_empty() and is_equal_approx(float(m["len"]), float(TIMING[mv][0]))
		for u in TIMING[mv][1]:
			same = same and times.any(func(x): return is_equal_approx(x, float(u)))
		if not same:
			bad.append(mv)
	check(bad.is_empty() and TIMING.size() == RigAnim.MOVES.size(), "every move keeps its length and hit key times (%s)" % str(bad))
	# the pose at the strike is exactly the keyed one: easing and follow-through never move the hit
	var off := []
	var out := {}
	for mv in RigAnim.STRIKE:
		var m: Dictionary = RigAnim.MOVES[mv]
		var u: float = RigAnim.STRIKE[mv]
		for k in m["keys"]:
			if not is_equal_approx(float(k[0]), u):
				continue
			for j in ["au", "al", "bu", "bl", "ch"]:
				if not (k[1] as Dictionary).has(j):
					continue
				var d: float = RigAnim.DELAY.get(j, 0.0)
				var prog := u + d * 0.8
				RigAnim.sample(mv, u * float(m["len"]) + d, prog, "", out)
				if absf(float(out[j]) - float(k[1][j])) > 0.5:
					off.append("%s %s %.1f/%.1f" % [mv, j, float(out[j]), float(k[1][j])])
	check(off.is_empty(), "the pose at every strike is the keyed pose (%s)" % str(off))

func _ranges() -> void:
	var bad := []
	var out := {}
	for mv in RigAnim.MOVES:
		var ln: float = RigAnim.MOVES[mv]["len"]
		for stance in ["", "sword", "spear"]:
			for i in 121:
				var u := i / 120.0
				RigAnim.sample(mv, u * ln, u, stance, out)
				var ok := true
				for j in ["al", "bl"]:
					ok = ok and float(out[j]) >= 0.0 and float(out[j]) <= 155.0
				for j in ["sf", "sb"]:
					ok = ok and float(out[j]) >= -150.0 and float(out[j]) <= 0.0
				ok = ok and float(out["ly"]) >= 0.0 and absf(float(out["hd"])) <= 45.0 and absf(float(out["ch"])) <= 45.0
				if not ok and not mv in bad:
					bad.append(mv)
	check(bad.is_empty(), "elbows, knees, head and chest stay in range in every move (%s)" % str(bad))

func _rig(rig_name: String) -> CutoutRig:
	var rig := CutoutRig.new()
	root.add_child(rig)
	rig.load_rig(rig_name, SCALE)
	rig.set_facing(-1)
	return rig

func _image(rig_name: String, part: String) -> Image:
	var key := "%s/%s" % [rig_name, part]
	if not _alpha.has(key):
		_alpha[key] = Image.load_from_file(ProjectSettings.globalize_path("res://art/rigs/%s.png" % key))
	return _alpha[key]

## Opaque pixels of `child` near its pivot (child bone space).
func _joint_pixels(rig: CutoutRig, rig_name: String, child: String) -> PackedVector2Array:
	var img := _image(rig_name, child)
	var off: Vector2 = (rig.bones[child].get_child(0) as Sprite2D).offset
	var pts := PackedVector2Array()
	for y in range(0, img.get_height(), 3):
		for x in range(0, img.get_width(), 3):
			var p := off + Vector2(x, y)
			if p.length() < 90.0 and img.get_pixel(x, y).a > 0.5:
				pts.append(p)
	return pts

## How many of those pixels lie on the parent part in the current pose.
func _overlap(rig: CutoutRig, rig_name: String, child: String, parent: String, pts: PackedVector2Array) -> int:
	var img := _image(rig_name, parent)
	var off: Vector2 = (rig.bones[parent].get_child(0) as Sprite2D).offset
	var to_parent: Transform2D = rig._in_rig(rig.bones[parent]).affine_inverse() * rig._in_rig(rig.bones[child])
	var n := 0
	for p in pts:
		var q := (to_parent * p - off).round()
		if q.x >= 0 and q.y >= 0 and q.x < img.get_width() and q.y < img.get_height() and img.get_pixel(int(q.x), int(q.y)).a > 0.5:
			n += 1
	return n

## Lowest sole point and sole centre of one leg in rig space.
func _sole(rig: CutoutRig, i: int) -> Vector2:
	var leg: Dictionary = rig._legs[i]
	var x := rig._in_rig(leg.shin)
	var centre: Vector2 = x * (leg.v2 as Vector2)
	var low := -INF
	for p in leg.pts:
		low = maxf(low, (x * ((leg.v2 as Vector2) + (p as Vector2))).y)
	return Vector2(centre.x, low)

## Play every move on a rig: joints stay joined, nothing sinks, planted feet neither slide nor lift.
func _posed(rig_name: String) -> void:
	var rig := _rig(rig_name)
	var pixels := {}
	var rest := {}
	for child in JOINTS:
		pixels[child] = _joint_pixels(rig, rig_name, child)
		rest[child] = _overlap(rig, rig_name, child, JOINTS[child], pixels[child])
	var gaps := {}
	var drift := {}
	var sunk := {}
	var knees := {}
	var lead: int = 0 if float(rig._legs[0].x) < float(rig._legs[1].x) else 1
	for mv in RigAnim.MOVES:
		var m: Dictionary = RigAnim.MOVES[mv]
		var ln: float = m["len"]
		rig.queue_free()
		rig = _rig(rig_name)
		var air: bool = m.get("air", false)
		var start: Array = []
		var frames := int(ceil(ln / DT))
		for f in frames + 1:
			var t := minf(f * DT, ln)
			rig.animate({"move": mv, "t": t, "prog": t / ln, "stance": "", "facing": -1}, DT)
			if mv != "run":
				var p: Dictionary = rig._pose
				var grounded: bool = not air and float(p["py"]) <= 8.0 and float(p["py"]) >= -60.0
				var soles := [_sole(rig, 0), _sole(rig, 1)]
				if start.is_empty():
					start = soles
				for i in 2:
					var moving: bool = i == lead and (float(p["lx"]) > 0.5 or float(p["ly"]) > 0.5)
					if grounded and not moving:
						var d: float = maxf(absf(soles[i].x - start[i].x), absf(soles[i].y - float(rig._legs[i].ground)))
						drift[mv] = maxf(drift.get(mv, 0.0), d)
					sunk[mv] = maxf(sunk.get(mv, 0.0), soles[i].y - rig.ground_y)
			for leg in rig._legs:
				var v1: Vector2 = leg.v1
				var v2: Vector2 = leg.v2
				var straight := angle_difference(v2.angle(), v1.angle())
				var rot: float = leg.shin.rotation
				# never past straight the wrong way (the painted knee itself counts as allowed), never folded flat
				if rot > maxf(straight, 0.0) + 0.02 or rot < deg_to_rad(-160.0):
					knees[mv] = rad_to_deg(rot)
			if f % 3 == 0:
				for child in JOINTS:
					var need: int = mini(int(rest[child]) / 8, 12)   # sampled every 3 px: about 100 px² of shared area
					if _overlap(rig, rig_name, child, JOINTS[child], pixels[child]) < need:
						gaps["%s %s" % [mv, child]] = true
	rig.queue_free()
	if rig_name != "m_v2":   # the old figure's polygon cuts never overlapped at the hands and hair
		check(rest.values().all(func(n): return n >= 40), "%s: every joint overlaps at rest (%s)" % [rig_name, str(rest)])
	check(gaps.is_empty(), "%s: no part comes away from its parent in any move (%s)" % [rig_name, str(gaps.keys())])
	check(knees.is_empty(), "%s: knees never bend the wrong way (%s)" % [rig_name, str(knees)])
	var slid := drift.keys().filter(func(k): return float(drift[k]) > 4.0).map(func(k): return "%s %.0f" % [k, drift[k]])
	check(slid.is_empty(), "%s: planted feet hold their mark and height (rig px; %s)" % [rig_name, str(slid)])
	var under := sunk.keys().filter(func(k): return float(sunk[k]) > 4.0).map(func(k): return "%s %.0f" % [k, sunk[k]])
	check(under.is_empty(), "%s: no foot sinks into the ground (%s)" % [rig_name, str(under)])

## The run: a foot on the ground keeps its height and travels back at exactly the run speed.
func _run_gait(rig_name: String) -> void:
	var rig := _rig(rig_name)
	var speed := CutoutRig.CYCLE_PX / 0.62 / SCALE   # rig px per second at the run clip's normal rate
	var t := 0.0
	var prev: Array = []
	var height := 0.0
	var worst := 0.0
	var planted := [0, 0]
	for f in 120:
		rig.animate({"move": "run", "t": t, "vx": -330.0, "facing": -1}, DT)
		var now: Array = []
		for i in 2:
			var leg: Dictionary = rig._legs[i]
			var down: bool = float(rig._gait_foot(leg, t)[1]) == 0.0
			var s := _sole(rig, i)
			now.append([down, s])
			if down and f > 6:
				planted[i] += 1
				height = maxf(height, absf(s.y - float(leg.ground)))
				if not prev.is_empty() and prev[i][0]:
					worst = maxf(worst, absf((s.x - prev[i][1].x) / DT - speed) / speed)
		prev = now
		t += DT
	rig.queue_free()
	check(int(planted[0]) > 20 and int(planted[1]) > 20, "%s: both feet take their turn on the ground" % rig_name)
	check(height <= 4.0, "%s: the running foot keeps its height on the ground (off by %.1f rig px)" % [rig_name, height])
	check(worst <= 0.08, "%s: the running foot moves at the run speed (worst %.1f%% off)" % [rig_name, worst * 100.0])

## Belt to knee, seat and thighs together must be one shape: no loose shard, no gap, in every frame of run and dash.
const CELL := 4.0
func _trouser_outline(rig_name: String) -> void:
	var rig := _rig(rig_name)
	var bad := {}
	for mv in ["run", "dash"]:
		var ln: float = RigAnim.MOVES[mv]["len"]
		for f in int(ceil(ln / DT)) + 1:
			var t := minf(f * DT, ln)
			rig.animate({"move": mv, "t": t, "prog": t / ln, "vx": -330.0, "facing": -1}, DT)
			if f % 3 != 0:
				continue
			var n := _pieces(rig, rig_name)
			if n != 1:
				bad["%s %d" % [mv, f]] = n
	rig.queue_free()
	check(bad.is_empty(), "%s: one connected outline from belt to knee over run and dash (%s)" % [rig_name, str(bad)])

## Number of separate shapes (over 100 rig px2) that seat and thighs make between the belt and the higher knee.
func _pieces(rig: CutoutRig, rig_name: String) -> int:
	var parts := []
	for part in ["pelvis", "thigh_front", "thigh_back"]:
		var x: Transform2D = rig._in_rig(rig.bones[part])
		parts.append([x.affine_inverse(), _image(rig_name, part), (rig.bones[part].get_child(0) as Sprite2D).offset])
	var hip: Vector2 = rig._in_rig(rig.bones["thigh_front"]).origin
	var top := hip.y - 80.0   # just under the belt
	var bottom := minf(rig._in_rig(rig.bones["shin_front"]).origin.y, rig._in_rig(rig.bones["shin_back"]).origin.y)
	var cells := {}
	var y := top
	while y < bottom:
		var cx := hip.x - 420.0
		while cx < hip.x + 340.0:
			for p in parts:
				var q: Vector2 = (p[0] as Transform2D) * Vector2(cx, y) - (p[2] as Vector2)
				var img: Image = p[1]
				if q.x >= 0.0 and q.y >= 0.0 and q.x < img.get_width() and q.y < img.get_height() and img.get_pixel(int(q.x), int(q.y)).a > 0.5:
					cells[Vector2i(int(floor(cx / CELL)), int(floor(y / CELL)))] = true
					break
			cx += CELL
		y += CELL
	var found := 0
	while not cells.is_empty():
		var open: Array = [cells.keys()[0]]
		cells.erase(open[0])
		var size := 0
		while not open.is_empty():
			var c: Vector2i = open.pop_back()
			size += 1
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1)]:
				if cells.has(c + d):
					cells.erase(c + d)
					open.append(c + d)
		if size >= 6:
			found += 1
	return found

## With a spear in hand the far fist sits on the shaft whenever it is drawn there, and it is there at rest.
func _two_hand(rig_name: String) -> void:
	var rig := _rig(rig_name)
	rig.set_weapon("combo_spear_none", "spear")
	var off := 0.0
	var held := 0
	var idle_held := false
	for mv in ["idle", "atk_spear_0", "atk_spear_1", "atk_spear_2", "idle", "run"]:
		var ln: float = RigAnim.MOVES[mv]["len"]
		var last := int(ceil(minf(ln, 0.8) / DT))
		for f in last + 1:
			var t := minf(f * DT, ln)
			rig.animate({"move": mv, "t": t, "prog": t / ln, "stance": "spear", "vx": -330.0 if mv == "run" else 0.0, "facing": -1}, DT)
			if mv == "idle" and f == last:
				idle_held = rig._grip_hand.visible
			if rig._grip_hand.visible and rig._grip_w >= 1.0:
				held += 1
				var near := rig._in_rig(rig.bones["hand_front"])
				var along := Vector2.RIGHT.rotated(near.get_rotation() + rig._weapon.rotation)
				var far: Vector2 = rig._in_rig(rig.bones["hand_back"]) * rig.fist
				off = maxf(off, absf(along.cross(far - near * rig.fist)))
			if mv == "run" and f == last:
				check(not rig._grip_hand.visible, "%s: the far hand lets go of the spear to run" % rig_name)
	rig.queue_free()
	check(idle_held and held > 30 and off <= 3.0, "%s: the far fist grips the spear shaft (%d frames, %.1f rig px off)" % [rig_name, held, off])
