extends SceneTree
## DESIGN/33 §1-2: no picture in the game is one whole painting. Every place is put together from the parts in art/scene.
const DIR := "res://art/scene/"
const SHARED := ["sky", "far", "ground", "wall"]   # in at least two scenes each
## Parts that really end straight on these sides (left, top, right, bottom); everything else that does is cut off.
const STRAIGHT := {"obj_window": "ltrb", "obj_screen": "lrb", "obj_board": "b", "obj_bed": "lrb", "obj_desk": "lrb", "obj_table_low": "b",
	"obj_cage": "ltrb", "obj_cell_window": "ltrb", "obj_goboard": "lrb", "obj_banner": "ltrb", "obj_lamp_floor": "ltrb", "obj_house": "b", "obj_hut": "b",
	"obj_stall": "b", "obj_gate": "b", "obj_rug": "lr", "obj_rail": "lr", "obj_tablets": "lr", "obj_hall": "b", "obj_anvil": "t"}
var fails := 0
var img := {}
var cuts := {}

func check(ok: bool, what: String) -> void:
	print(("PASS " if ok else "FAIL ") + what)
	fails += 0 if ok else 1

func _initialize() -> void:
	_run.call_deferred()

func _image(p: String) -> Image:
	if not img.has(p):
		var i: Image = PlaceView.part(p).get_image()
		if i.is_compressed():
			i.decompress()
		img[p] = i
	return img[p]

## How solid a layer is at a point of the frame. Light hides nothing.
func _alpha(l: Dictionary, at: Vector2) -> float:
	if l.get("add", false):
		return 0.0
	var i := _image(l.p)
	var s: Variant = l.s
	var sc := Vector2(s[0], s[1]) if s is Array else Vector2(s, s)
	var u := (at - Vector2(l.at[0], l.at[1])) / sc + Vector2(i.get_width() / 2.0, i.get_height())
	if l.get("flip", false):
		u.x = i.get_width() - 1 - u.x
	if u.x < 0 or u.y < 0 or u.x >= i.get_width() or u.y >= i.get_height():
		return 0.0
	return i.get_pixelv(Vector2i(u)).a * float(l.get("a", 1.0))

## The sides of a part that are solid along more than a quarter of their length.
func _cut_sides(p: String) -> String:
	if not cuts.has(p):
		var i := _image(p)
		var out := ""
		for side in ["l", "t", "r", "b"]:
			var n := i.get_height() if side in ["l", "r"] else i.get_width()
			var solid := 0
			for k in range(0, n, 3):
				var q: Vector2i = {"l": Vector2i(0, k), "r": Vector2i(i.get_width() - 1, k), "t": Vector2i(k, 0), "b": Vector2i(k, i.get_height() - 1)}[side]
				solid += 1 if i.get_pixelv(q).a > 0.157 else 0
			if solid * 3 > n * 0.25 and not String(STRAIGHT.get(p, "")).contains(side):
				out += side
		cuts[p] = out
	return cuts[p]

## Straight cut edges that somebody would see: [part, side].
func _cut_edges(d: Dictionary) -> Array:
	var out := []
	var frame: Vector2 = PlaceView.WIDE if d.get("wide", false) else PlaceView.SIZE
	for n in d.layers.size():
		var l: Dictionary = d.layers[n]
		if l.has("rot") or l.get("add", false) or (String(l.p).begins_with("fx_") and not l.p in ["fx_flame", "fx_blaze", "fx_smoke", "fx_moon"]):
			continue
		var i := _image(l.p)
		var s: Variant = l.s
		var box := Vector2(i.get_size()) * (Vector2(s[0], s[1]) if s is Array else Vector2(s, s))
		var a := Vector2(l.at[0] - box.x / 2.0, l.at[1] - box.y)
		for side in _cut_sides(l.p):
			if side == "b" and String(l.p).begins_with("obj_") and not l.get("air", false):
				continue   # it stands there
			var sd: String = {"l": "r", "r": "l"}.get(side, side) if l.get("flip", false) else side
			var dir: Vector2 = {"l": Vector2.LEFT, "r": Vector2.RIGHT, "t": Vector2.UP, "b": Vector2.DOWN}[sd]
			var edge: float = {"l": a.x, "r": a.x + box.x, "t": a.y, "b": a.y + box.y}[sd]
			if edge <= 3.0 or edge >= (frame.x if dir.x != 0 else frame.y) - 3.0:
				continue
			var length := box.y if dir.x != 0 else box.x
			var seen := 0
			for k in 60:
				var along := (k + 0.5) / 60.0 * length
				var at := (Vector2(edge, a.y + along) if dir.x != 0 else Vector2(a.x + along, edge)) - dir * 5.0
				if not Rect2(Vector2.ZERO, frame).has_point(at) or _alpha(l, at) < 0.2:
					continue
				if not d.layers.slice(n + 1).any(func(m): return _alpha(m, at) > 0.75 or _alpha(m, at + dir * 14.0) > 0.75):
					seen += 1
			if seen / 60.0 * length > 30.0:
				out.append([l.p, sd])
	return out

func _run() -> void:
	var d := Cast.data()
	var idx := Director.index()
	var have := {}
	for f in DirAccess.get_files_at(DIR):
		if f.ends_with(".png") or f.ends_with(".jpg"):
			have[f.get_basename()] = true
	check(have.size() >= 60 and have.keys().all(func(p): return PlaceView.part(p) != null), "%d parts, all of them can be loaded" % have.size())
	# --- every picture that the stories ask for has a recipe
	var bad := []
	for id in idx:
		var cg := String(idx[id].cg)
		if not (People.LOOK.has(cg.substr(2)) if cg.begins_with("p_") else d.places.has(cg)):
			bad.append("%s: %s" % [id, cg])
	var tag := RegEx.create_from_string("# ?cg: ?(\\w+)")
	for f in DirAccess.get_files_at("res://ink/events"):
		if f.ends_with(".ink"):
			for m in tag.search_all(FileAccess.get_file_as_string("res://ink/events/" + f)):
				if not m.get_string(1).begins_with("p_") and not d.places.has(m.get_string(1)):
					bad.append("%s: %s" % [f, m.get_string(1)])
	check(bad.is_empty(), "every `# cg` of the events has a recipe %s" % [bad])
	bad = d.scenes.values().filter(func(n): return not d.places.has(n))
	check(bad.is_empty(), "and every scene of data/places.json %s" % [bad])
	for n in ["title", "creation", "board_mission", "board_bounty", "op_peak", "op_terrace", "op_burning", "op_tear", "op_hut"]:
		if not d.places.has(n) or not d.places[n].get("wide", false):
			bad.append(n)
	check(bad.is_empty(), "title, creation, opening and boards are wide places %s" % [bad])
	# --- the recipes
	var used := {}
	var thin := []
	for n in d.places:
		var p: Dictionary = d.places[n]
		var ls: Array = p.get("layers", [])
		if ls.size() < 3 or (p.get("light", []) as Array).size() != 3 or p.has("pic"):
			thin.append(n)
		for l in ls:
			if not have.has(l.p) or not l.has("at") or not l.has("s") or not String(l.get("move", "")) in PlaceView.MOVES:
				bad.append("%s: %s" % [n, l.p])
			if not used.has(l.p):
				used[l.p] = {}
			used[l.p][n] = true
	check(thin.is_empty(), "%d places have at least three layers and a light %s" % [d.places.size(), thin])
	check(bad.is_empty(), "and only parts that exist %s" % [bad])
	var towns := FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://") + "../tools/places/town_dusk.py")   # the grounds of the towns are laid from parts too
	bad = have.keys().filter(func(p): return not used.has(p) and p != "fx_shadow" and not towns.contains("\"%s\"" % p))   # the shadow is laid by PlaceView
	check(bad.is_empty(), "every part is used %s" % [bad])
	bad = have.keys().filter(func(p): return String(p).get_slice("_", 0) in SHARED and used.get(p, {}).size() < 2)
	check(bad.is_empty(), "every sky, range, floor and wall is in two scenes or more %s" % [bad])
	bad = []
	for n in d.places:
		for e in _cut_edges(d.places[n]):
			bad.append("%s: %s %s" % [n, e[0], e[1]])
	check(bad.is_empty(), "no cloud, tree or rock ends in a straight cut %s" % [bad])
	# --- nothing painted whole is left
	for dir in ["events", "story", "pieces", "cards"]:
		check(not DirAccess.dir_exists_absolute("res://art/" + dir) or DirAccess.get_files_at("res://art/" + dir).is_empty(), "art/%s is empty" % dir)
	# --- on the screen
	var v := PlaceView.named("sc_tianhen_top", Vector2(680, 994))
	root.add_child(v)
	v.size = Vector2(680, 994)
	await process_frame
	var kids := v.bits.get_children()
	check(kids.size() > d.places.sc_tianhen_top.layers.size() and v.bits.scale.is_equal_approx(Vector2.ONE), "a place shows its layers, and shadows under what stands there")
	var going := func(): return v.bits.get_children().any(func(r): return int((r.material as ShaderMaterial).get_shader_parameter("move")) > 0)
	check(going.call(), "it moves")
	PlaceView.set_moving(false, self)
	check(not going.call(), "one switch stops everything")
	PlaceView.set_moving(true, self)
	check(going.call(), "and starts it again")
	v.show_place({"path": WorldMap.picture("willow_ferry")})
	check(v.base.texture != null and v.bits.get_children().filter(func(c): return not c.is_queued_for_deletion()).is_empty(), "the lands of the map still show their own picture")
	v.show_place(d.places.op_peak)
	v.size = Vector2(1920, 1080)
	check(v.frame == PlaceView.WIDE and v.bits.scale.is_equal_approx(Vector2.ONE), "wide places fill the window")
	v.free()
	print("RESULT %s" % ("OK" if fails == 0 else "%d FAILED" % fails))
	quit(1 if fails > 0 else 0)
