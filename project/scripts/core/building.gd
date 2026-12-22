class_name Building
extends Node2D
## A building put together from kit parts (DESIGN/21 L1.6). Its origin is the ground in front of the middle of the wall,
## so buildings, people and trees sort by y. All parts are painted flat from the front on one grid.
##
## A plan: {walls: set, roof: set, bays: [part ids], floors: 1 or 2, wood/wall/tiles: tints, extras: [[part, x, y, scale]]}
## x counts bays from the left end, y is painting px up from the ground. `tiles` tints the roof, `signs` are boards with
## brush writing: [part or "" (the board is in the picture), x, y, scale, text]; on a banner the text stands upright.

const DIR := "res://art/buildings/"
const BAY := 176.0
const SCALE := 1.0           # painting px to world px: a door is a little taller than a person
const SKIRT := 118.0         # how much of a lower roof shows below the floor above it
const GROUND := 38.0         # the stone base below the wall line
const PLANS := {
	"home": {"name": "Village home", "walls": "thatch", "roof": "thatch", "bays": ["window", "door", "plain"], "extras": [["barrel", 2.55, 0, 0.8]]},
	"shop": {"name": "Shop", "walls": "tile", "roof": "tile", "bays": ["window", "door", "window2"], "tiles": Color(1.25, 0.95, 0.76), "signs": [["plaque", 1.5, 250, 0.95, "杂货"]], "extras": [["lantern", 0.98, 232, 0.55], ["lantern", 2.02, 232, 0.55], ["crate", 0.3, 0, 0.6], ["crate", 0.42, 52, 0.45]]},
	"tavern": {"name": "Tavern", "walls": "tile", "roof": "tile", "bays": ["window", "window2", "door", "window", "window2"], "floors": 2, "signs": [["plaque", 2.5, 250, 0.95, "酒馆"], ["banner", 5.17, 236, 0.8, "酒"]], "extras": [["lantern", 2.0, 232, 0.6], ["lantern", 3.0, 232, 0.6], ["lantern", 0.05, 232, 0.6], ["lantern", 4.95, 232, 0.6], ["barrel", 0.45, 0, 0.8], ["barrel", 0.0, 0, 0.8], ["bench", 4.3, -14, 0.7]]},
	"clinic": {"name": "Clinic", "walls": "thatch", "roof": "tile", "bays": ["plain", "door", "window", "plain2"], "tiles": Color(0.86, 1.08, 0.8), "signs": [["plaque", 1.5, 250, 0.95, "医馆"]], "extras": [["crate", 2.5, 0, 0.5], ["bench", 3.5, -14, 0.6]]},
	"gate": {"name": "Village gate", "single": "gate", "scale": 1.0, "signs": [["", 0, 308, 1.0, "柳渡"]]},
}

static var _meta: Dictionary = {}
var plan := {}

static func meta(set_id: String, part: String) -> Dictionary:
	if _meta.is_empty():
		_meta = JSON.parse_string(FileAccess.get_file_as_string(DIR + "parts.json"))
	return _meta.get(set_id, {}).get(part, {})

func _part(set_id: String, part: String, at: Vector2, k := 1.0) -> Sprite2D:
	var m := meta(set_id, part)
	var s := Sprite2D.new()
	s.texture = load("%s%s/%s.png" % [DIR, set_id, part])
	s.centered = false
	s.offset = -Vector2(m.anchor[0], m.anchor[1])
	s.position = at
	s.scale = Vector2(k, k)
	add_child(s)
	return s

func build(p: Dictionary) -> void:
	plan = p
	for c in get_children():
		c.free()
	scale = Vector2(SCALE, SCALE)
	if p.has("single"):
		_part("village", p.single, Vector2.ZERO, p.get("scale", 1.0))
		_signs(0.0)
		return
	var bays: Array = p.bays
	var left := -BAY * bays.size() * 0.5
	var floors: int = p.get("floors", 1)
	for f in range(floors - 1, -1, -1):   # an upper floor is one bay narrower on each side and rises behind the lower roof
		if f < floors - 1 or f > 0:
			bays = (p.bays as Array).slice(f, (p.bays as Array).size() - f)
		left = -BAY * bays.size() * 0.5
		var y := -GROUND - f * (220.0 + SKIRT - 60.0)
		for i in bays.size():
			var b: String = bays[i]
			if f > 0 and b == "door":
				b = "window"
			_part(p.walls, "bay_" + b, Vector2(left + i * BAY, y))
		_part(p.walls, "end_l", Vector2(left, y))
		_part(p.walls, "end_r", Vector2(-left, y))
		for i in bays.size():
			var r := "roof_l" if i == 0 else ("roof_r" if i == bays.size() - 1 else "roof_m%d" % (1 + i % 3))
			var spr := _part(p.roof, r, Vector2(left + i * BAY, y))
			spr.self_modulate = p.get("tiles", Color.WHITE)
			if f < floors - 1:   # only the eaves of a lower roof
				var sz := spr.texture.get_size()
				spr.region_enabled = true
				spr.region_rect = Rect2(0, sz.y - SKIRT, sz.x, SKIRT)
				spr.offset.y += sz.y - SKIRT
	left = -BAY * (p.bays as Array).size() * 0.5
	for e in p.get("extras", []):
		_part("village", e[0], Vector2(left + float(e[1]) * BAY, -float(e[2])), e[3])
	_signs(left)

func _signs(left: float) -> void:
	for s in plan.get("signs", []):
		var at := Vector2(left + float(s[1]) * BAY, -float(s[2]))
		var k: float = s[3]
		if s[0] != "":
			_part("village", s[0], at, k)
		var banner: bool = s[0] == "banner"
		var l := Label.new()
		l.text = "\n".join(String(s[4]).split("")) if banner else String(s[4])
		l.add_theme_font_override("font", load("res://fonts/MaShanZheng-Regular.ttf"))
		l.add_theme_font_size_override("font_size", 54 if banner else 42)
		l.add_theme_color_override("font_color", Color(0.96, 0.8, 0.44))
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.size = Vector2(76, 170) if banner else Vector2(150, 50)
		l.scale = Vector2(k, k)
		l.position = at + (Vector2(6, 14) if banner else -l.size * 0.5) * k
		add_child(l)

## The ground a person cannot walk on, in world px around the origin.
func footprint() -> Rect2:
	if plan.has("single"):
		return Rect2()
	var w: float = (BAY * (plan.bays as Array).size() + 52.0) * SCALE
	return Rect2(-w * 0.5, -120.0, w, 118.0)
