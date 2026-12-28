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
const LIFT := 60.0           # height of a hall's stone platform
const PLANS := {
	"home": {"name": "Village home", "walls": "thatch", "roof": "thatch", "bays": ["window", "door", "plain"], "extras": [["barrel", 2.55, 0, 0.8]]},
	"shop": {"name": "Shop", "walls": "tile", "roof": "tile", "bays": ["window", "door", "window2"], "tiles": Color(1.25, 0.95, 0.76), "signs": [["plaque", 1.5, 250, 0.95, "杂货"]], "extras": [["lantern", 0.98, 232, 0.55], ["lantern", 2.02, 232, 0.55], ["crate", 0.3, 0, 0.6], ["crate", 0.42, 52, 0.45]]},
	"tavern": {"name": "Tavern", "walls": "tile", "roof": "tile", "bays": ["window", "window2", "door", "window", "window2"], "floors": 2, "signs": [["plaque", 2.5, 250, 0.95, "酒馆"], ["banner", 5.17, 236, 0.8, "酒"]], "extras": [["lantern", 2.0, 232, 0.6], ["lantern", 3.0, 232, 0.6], ["lantern", 0.05, 232, 0.6], ["lantern", 4.95, 232, 0.6], ["barrel", 0.45, 0, 0.8], ["barrel", 0.0, 0, 0.8], ["bench", 4.3, -14, 0.7]]},
	"clinic": {"name": "Clinic", "walls": "thatch", "roof": "tile", "bays": ["plain", "door", "window", "plain2"], "tiles": Color(0.86, 1.08, 0.8), "signs": [["plaque", 1.5, 250, 0.95, "医馆"]], "extras": [["crate", 2.5, 0, 0.5], ["bench", 3.5, -14, 0.6]]},
	"gate": {"name": "Village gate", "single": "gate", "scale": 1.0, "signs": [["", 0, 308, 1.0, "柳渡"]]},
	# Qinghe City (DESIGN/28): "hall" walls have vermilion pillars; "base" puts the house on a stone platform with stairs
	"c_store": {"name": "Store", "walls": "tile", "roof": "tile", "bays": ["window2", "door", "window"], "tiles": Color(1.25, 0.95, 0.76), "signs": [["plaque", 1.5, 250, 0.95, "百货"]], "extras": [["lantern", 0.98, 232, 0.55], ["lantern", 2.02, 232, 0.55], ["city/sacks", 2.5, -14, 0.8], ["barrel", 0.35, 0, 0.8]]},
	"c_smith": {"name": "Smithy", "walls": "thatch", "roof": "tile", "bays": ["window", "door", "plain2"], "tiles": Color(0.72, 0.68, 0.66), "signs": [["plaque", 1.5, 250, 0.95, "兵器"]], "extras": [["city/rack", 2.5, -12, 0.9], ["barrel", 0.3, 0, 0.8]]},
	"c_pills": {"name": "Pill hall", "walls": "hall", "roof": "tile", "bays": ["window", "door", "window2", "plain2"], "tiles": Color(0.8, 1.3, 0.86), "signs": [["plaque", 1.5, 250, 0.95, "回春堂"]], "extras": [["lantern", 0.98, 232, 0.6], ["lantern", 2.02, 232, 0.6], ["city/jars", 3.5, -10, 0.95]]},
	"c_tavern": {"name": "Tavern", "walls": "tile", "roof": "tile", "bays": ["window", "window2", "door", "window", "window2"], "floors": 2, "signs": [["plaque", 2.5, 250, 0.95, "醉月楼"], ["banner", 5.17, 236, 0.8, "酒"]], "extras": [["lantern", 2.0, 232, 0.6], ["lantern", 3.0, 232, 0.6], ["lantern", 0.05, 232, 0.6], ["lantern", 4.95, 232, 0.6], ["barrel", 0.45, 0, 0.8], ["barrel", 0.0, 0, 0.8], ["bench", 4.3, -14, 0.7]]},
	"c_auction": {"name": "Auction house", "walls": "hall", "roof": "tile", "bays": ["window2", "window", "door", "window", "window2"], "floors": 2, "tiles": Color(1.75, 1.3, 0.62), "signs": [["plaque", 2.5, 250, 1.1, "拍卖行"], ["banner", -0.2, 236, 0.8, "玉"], ["banner", 5.17, 236, 0.8, "槌"]], "extras": [["lantern", 1.0, 232, 0.6], ["lantern", 4.0, 232, 0.6]]},
	"c_lord": {"name": "City lord's hall", "walls": "hall", "roof": "tile", "bays": ["window2", "window", "window2", "door", "window2", "window", "window2"], "floors": 2, "base": true, "tiles": Color(0.72, 1.12, 0.86), "signs": [["plaque", 3.5, 250, 1.15, "城主府"]], "extras": [["lantern", 2.0, 232, 0.65], ["lantern", 5.0, 232, 0.65]]},
	"c_clinic": {"name": "Clinic", "walls": "tile", "roof": "tile", "bays": ["plain", "door", "window", "plain2"], "tiles": Color(1.05, 1.0, 0.94), "signs": [["plaque", 1.5, 250, 0.95, "医馆"]], "extras": [["city/jars", 0.45, -8, 0.8], ["bench", 3.5, -14, 0.6]]},
	"c_moon": {"name": "Pavilion", "walls": "hall", "roof": "tile", "bays": ["window2", "window", "door", "window", "window2"], "floors": 2, "tiles": Color(1.42, 0.86, 1.12), "signs": [["plaque", 2.5, 250, 1.0, "望月楼"], ["banner", -0.2, 236, 0.8, "月"]], "extras": [["lantern", 1.0, 232, 0.6], ["lantern", 2.0, 232, 0.6], ["lantern", 3.0, 232, 0.6], ["lantern", 4.0, 232, 0.6], ["lantern", 4.95, 232, 0.6]]},
	"c_house": {"name": "Town house", "walls": "tile", "roof": "tile", "bays": ["window", "door", "window2"], "tiles": Color(0.92, 0.94, 1.0), "extras": [["lantern", 0.98, 232, 0.5], ["lantern", 2.02, 232, 0.5]]},
	"c_house2": {"name": "Town house", "walls": "tile", "roof": "tile", "bays": ["plain", "window2", "door", "window"], "tiles": Color(1.12, 0.98, 0.88)},
	"c_guild": {"name": "Guild", "walls": "tile", "roof": "tile", "bays": ["window", "window2", "door", "window", "window2"], "tiles": Color(0.78, 0.84, 0.98), "signs": [["plaque", 2.5, 250, 1.05, "商会"], ["banner", -0.2, 236, 0.8, "商"]], "extras": [["lantern", 2.0, 232, 0.6], ["lantern", 3.0, 232, 0.6], ["city/sacks", 4.45, -14, 0.9], ["crate", 0.5, 0, 0.6], ["crate", 0.62, 52, 0.45]]},
	"c_inn": {"name": "Inn", "walls": "thatch", "roof": "tile", "bays": ["window", "door", "window2", "window"], "floors": 2, "tiles": Color(1.1, 0.92, 0.8), "signs": [["plaque", 1.5, 250, 0.95, "客栈"], ["banner", 4.17, 236, 0.8, "宿"]], "extras": [["lantern", 0.98, 232, 0.55], ["lantern", 2.02, 232, 0.55], ["bench", 3.0, -14, 0.7]]},
	# Sects and other places (DESIGN/29). tools/places/pictures.py colours their walls: jade for Xuanji, red stone for Xuesha
	"q_hall": {"name": "Qingxu main hall", "walls": "tile", "roof": "tile", "bays": ["window2", "window", "door", "window", "window2"], "floors": 2, "base": true, "tiles": Color(0.94, 1.02, 1.1), "signs": [["plaque", 2.5, 250, 1.1, "清虚殿"]], "extras": [["lantern", 2.0, 232, 0.55], ["lantern", 3.0, 232, 0.55]]},
	"q_side": {"name": "Qingxu side hall", "walls": "tile", "roof": "tile", "bays": ["window", "door", "window2", "window"], "tiles": Color(0.94, 1.02, 1.1), "signs": [["plaque", 1.5, 250, 0.95, "藏宝阁"]]},
	"q_herb": {"name": "Qingxu herb house", "walls": "thatch", "roof": "tile", "bays": ["window", "door", "plain"], "tiles": Color(0.94, 1.02, 1.1), "signs": [["plaque", 1.5, 250, 0.9, "药园"]], "extras": [["city/jars", 2.5, -10, 0.85]]},
	"q_rooms": {"name": "Qingxu disciples' rooms", "walls": "tile", "roof": "tile", "bays": ["window2", "door", "window", "window2"], "tiles": Color(0.94, 1.02, 1.1)},
	"q_gate": {"name": "Qingxu gate", "single": "gate", "scale": 1.0, "signs": [["", 0, 308, 0.9, "清虚宗"]]},
	"x_hall": {"name": "Xuanji main hall", "walls": "hall", "roof": "tile", "bays": ["window2", "window", "window2", "door", "window2", "window", "window2"], "floors": 3, "base": true, "tiles": Color(1.75, 1.36, 0.66), "signs": [["plaque", 3.5, 250, 1.15, "玄机殿"]], "extras": [["lantern", 2.0, 232, 0.6], ["lantern", 5.0, 232, 0.6]]},
	"x_side": {"name": "Xuanji side hall", "walls": "hall", "roof": "tile", "bays": ["window", "window2", "door", "window2", "window"], "floors": 2, "tiles": Color(1.75, 1.36, 0.66), "signs": [["plaque", 2.5, 250, 1.0, "百工阁"]]},
	"x_rooms": {"name": "Xuanji disciples' rooms", "walls": "hall", "roof": "tile", "bays": ["window", "window2", "door", "window2", "window"], "floors": 2, "tiles": Color(1.75, 1.36, 0.66)},
	"x_gate": {"name": "Xuanji gate", "single": "gate", "scale": 1.0, "signs": [["", 0, 308, 0.9, "玄机宗"]]},
	"b_hall": {"name": "Xuesha main hall", "walls": "hall", "roof": "tile", "bays": ["window", "plain2", "window2", "door", "window2", "plain", "window"], "floors": 2, "base": true, "tiles": Color(0.62, 0.5, 0.5), "signs": [["plaque", 3.5, 250, 1.15, "血煞殿"], ["banner", -0.2, 236, 0.9, "血"], ["banner", 7.17, 236, 0.9, "煞"]], "extras": [["lantern", 2.0, 232, 0.65], ["lantern", 5.0, 232, 0.65]]},
	"b_side": {"name": "Xuesha side hall", "walls": "hall", "roof": "tile", "bays": ["plain", "window", "door", "plain2"], "tiles": Color(0.62, 0.5, 0.5), "signs": [["plaque", 2.5, 250, 0.95, "血池"]], "extras": [["lantern", 1.98, 232, 0.55], ["lantern", 3.02, 232, 0.55]]},
	"b_rooms": {"name": "Xuesha disciples' rooms", "walls": "hall", "roof": "tile", "bays": ["plain", "door", "window", "plain2"], "tiles": Color(0.62, 0.5, 0.5), "extras": [["lantern", 0.98, 232, 0.55], ["lantern", 2.02, 232, 0.55]]},
	"b_gate": {"name": "Xuesha gate", "single": "gate", "scale": 1.0, "signs": [["", 0, 308, 0.9, "血煞宗"]]},
	"m_gate": {"name": "Cloudmist gate", "single": "gate", "scale": 1.0, "signs": [["", 0, 308, 0.9, "云雾镇"]]},
	"m_inn": {"name": "Mountain inn", "walls": "tile", "roof": "tile", "bays": ["window", "window2", "door", "window2", "window"], "floors": 2, "tiles": Color(0.86, 1.06, 1.02), "signs": [["plaque", 2.5, 250, 0.95, "云来栈"], ["banner", 5.17, 236, 0.8, "茶"]], "extras": [["lantern", 2.0, 232, 0.6], ["lantern", 3.0, 232, 0.6], ["bench", 4.2, -14, 0.7]]},
	"m_shop": {"name": "Mountain market hall", "walls": "tile", "roof": "tile", "bays": ["window2", "door", "window", "window2"], "tiles": Color(1.2, 1.02, 0.86), "signs": [["plaque", 1.5, 250, 0.95, "坊市"]], "extras": [["lantern", 0.98, 232, 0.55], ["lantern", 2.02, 232, 0.55], ["crate", 3.4, 0, 0.6]]},
	"p_hut": {"name": "Puppet hut", "walls": "thatch", "roof": "thatch", "bays": ["plain", "door", "plain2"], "extras": [["lantern", 0.98, 232, 0.55]]},
	"p_market": {"name": "Black market", "walls": "thatch", "roof": "tile", "bays": ["plain2", "door", "window", "plain"], "tiles": Color(0.66, 0.62, 0.7), "signs": [["plaque", 1.5, 250, 0.95, "黑市"]], "extras": [["lantern", 0.98, 232, 0.6], ["lantern", 2.02, 232, 0.6], ["crate", 3.4, 0, 0.6]]},
	"p_tavern": {"name": "Puppet tavern", "walls": "thatch", "roof": "tile", "bays": ["window", "door", "plain2", "window"], "floors": 2, "tiles": Color(0.66, 0.62, 0.7), "signs": [["plaque", 1.5, 250, 0.95, "傀儡"], ["banner", 4.17, 236, 0.8, "酒"]], "extras": [["lantern", 0.98, 232, 0.55], ["lantern", 2.02, 232, 0.55]]},
	"w_tower": {"name": "Wanbao Pavilion", "walls": "hall", "roof": "tile", "bays": ["window2", "window", "window2", "door", "window2", "window", "window2"], "floors": 3, "base": true, "tiles": Color(1.75, 1.3, 0.62), "signs": [["plaque", 3.5, 250, 1.2, "万宝阁"], ["banner", -0.2, 236, 0.9, "万"], ["banner", 7.17, 236, 0.9, "宝"]], "extras": [["lantern", 1.0, 232, 0.65], ["lantern", 2.0, 232, 0.65], ["lantern", 5.0, 232, 0.65], ["lantern", 6.0, 232, 0.65]]},
	"w_bounty": {"name": "Bounty hall", "walls": "hall", "roof": "tile", "bays": ["window", "door", "window2", "window"], "floors": 2, "tiles": Color(0.75, 0.7, 0.78), "signs": [["plaque", 1.5, 250, 0.95, "悬赏堂"], ["banner", 4.17, 236, 0.8, "赏"]], "extras": [["lantern", 0.98, 232, 0.6], ["lantern", 2.02, 232, 0.6]]},
	"w_inn": {"name": "Wanbao inn", "walls": "tile", "roof": "tile", "bays": ["window", "window2", "door", "window", "window2"], "floors": 2, "tiles": Color(0.8, 1.1, 0.9), "signs": [["plaque", 2.5, 250, 0.95, "客栈"], ["banner", 5.17, 236, 0.8, "酒"]], "extras": [["lantern", 0.05, 232, 0.6], ["lantern", 2.0, 232, 0.6], ["lantern", 3.0, 232, 0.6], ["lantern", 4.95, 232, 0.6]]},
	"h_lodge": {"name": "Hunters' lodge", "walls": "thatch", "roof": "thatch", "bays": ["window", "door", "window2", "plain2"], "signs": [["plaque", 1.5, 250, 0.95, "猎人"]], "extras": [["barrel", 0.35, 0, 0.8], ["city/rack", 3.5, -10, 0.85]]},
	# DESIGN/41 §1: the clickable sects. xu = mended green roofs, ji = white stone and blue glaze, sha = black stone (tools/building_parts/sects7.py)
	"xu_hall": {"name": "Qingxu Hall", "walls": "xu", "roof": "xu", "bays": ["window2", "window", "door", "window", "window2"], "floors": 2, "base": true, "ridge": "7d9c70", "signs": [["plaque", 2.5, 250, 1.1, "清虚殿"]], "extras": [["lantern", 2.0, 232, 0.5], ["lantern", 3.0, 232, 0.5]]},
	"xu_tasks": {"name": "Qingxu Mission Hall", "walls": "xu", "roof": "xu", "bays": ["plain2", "door", "window", "window2"], "signs": [["plaque", 1.5, 250, 0.95, "任务堂"]], "extras": [["bench", 3.0, -14, 0.65]]},
	"xu_store": {"name": "Qingxu Treasure Pavilion", "walls": "xu", "roof": "xu", "bays": ["window", "door", "plain"], "tiles": Color(1.12, 1.02, 0.86), "signs": [["plaque", 1.5, 250, 0.95, "藏宝阁"]], "extras": [["lantern", 0.98, 232, 0.5], ["lantern", 2.02, 232, 0.5], ["crate", 2.5, 0, 0.5]]},
	"xu_craft": {"name": "Qingxu Pill Hall and forge", "walls": "xu", "roof": "xu", "bays": ["window", "door", "plain", "plain2"], "tiles": Color(0.86, 0.98, 1.1), "signs": [["plaque", 1.5, 250, 0.95, "丹房"]], "extras": [["city/jars", 2.5, -10, 0.95], ["city/rack", 3.6, -12, 0.8]]},
	"xu_library": {"name": "Qingxu sutra library", "single": "sect/library_xu", "signs": [["plaque", 0, 190, 0.62, "藏经阁"]]},
	"xu_ring": {"name": "Qingxu fighting ground", "single": "sect/ring_xu"},
	"xu_cave": {"name": "Qingxu cave abode", "single": "sect/cave_xu"},
	"xu_bell": {"name": "Qingxu's old bell", "single": "sect/bell"},
	"xu_gate": {"name": "Qingxu mountain gate", "single": "sect/gate_xu", "signs": [["", 0, 308, 0.9, "清虚宗"]]},
	# DESIGN/41: Hunters' Camp. "log" walls, "bark" roofs of shingle and moss; a single piece may give half its width for its shadow
	"h_tavern": {"name": "The lodge", "walls": "log", "roof": "bark", "bays": ["window", "window2", "door", "window", "plain2"], "signs": [["plaque", 2.5, 246, 0.95, "老熊居"]], "extras": [["camp/antlers", 2.5, 262, 0.95], ["lantern", 1.98, 232, 0.55], ["lantern", 3.02, 232, 0.55], ["camp/pelt", 4.5, 196, 0.95], ["barrel", 0.1, 0, 0.8], ["barrel", 0.55, 0, 0.8], ["bench", 3.6, -14, 0.7]]},
	"h_furs": {"name": "Fur trader", "walls": "log", "roof": "bark", "bays": ["plain", "door", "window", "plain2"], "tiles": Color(1.16, 1.0, 0.86), "signs": [["plaque", 1.5, 250, 0.95, "皮货"]], "extras": [["camp/pelt2", 0.28, 196, 0.92], ["camp/pelt", 0.72, 196, 0.92], ["lantern", 2.02, 232, 0.55], ["camp/pelt2", 3.5, 196, 1.0], ["crate", 0.35, 0, 0.55], ["city/sacks", 3.0, -14, 0.7]]},
	"h_hut": {"name": "Hunters' hut", "walls": "log", "roof": "thatch", "bays": ["door", "window"], "tiles": Color(0.8, 0.76, 0.66), "extras": [["camp/antlers", 0.5, 246, 0.7], ["barrel", 1.98, 0, 0.75]]},
	"h_yurt": {"name": "Healer's tent", "single": "camp/yurt", "half": 270.0, "signs": [["plaque", 0.66, 96, 0.85, "医帐"]]},
	"h_tower": {"name": "Watchtower", "single": "camp/tower", "half": 190.0},
	"h_shrine": {"name": "Bone shrine", "single": "camp/shrine", "half": 200.0},
	"h_gate": {"name": "Camp gate", "single": "camp/gate", "half": 330.0, "signs": [["", 0, 340, 1.0, "猎营"]]},
	"c_gate": {"name": "City gate", "single": "city/gate", "scale": 1.0, "signs": [["", 0, 340, 1.05, "清河"]]},
}

static var _meta: Dictionary = {}
var plan := {}

static func meta(set_id: String, part: String) -> Dictionary:
	if _meta.is_empty():
		_meta = JSON.parse_string(FileAccess.get_file_as_string(DIR + "parts.json"))
	return _meta.get(set_id, {}).get(part, {})

## DESIGN/43, 58: the whole building painted over in the look of the story scenes (tools/scene_kit/repaint.py, cut_buildings.py),
## with the same ground point and size as the one from parts. False when there is no painting of this plan.
static var flat := OS.get_environment("FLAT") != ""   # the guides are drawn from the parts
static var _plans := {}
func _painted(p: Dictionary) -> bool:
	if flat:
		return false
	if _plans.is_empty():
		var f := DIR + "plans/plans.json"
		_plans = JSON.parse_string(FileAccess.get_file_as_string(f)) if FileAccess.file_exists(f) else {"-": 0}
	var id := String(p.get("id", "")) if p.has("id") else str(PLANS.find_key(p))
	if not _plans.has(id):
		return false
	var m: Dictionary = _plans[id]
	var s := Sprite2D.new()
	s.texture = load("%splans/%s.webp" % [DIR, id])
	s.centered = false
	s.scale = Vector2.ONE * float(m.k)
	s.position = Vector2(-float(m.at[0]), -float(m.at[1])) * float(m.k)
	s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(s)
	return true

func _part(set_id: String, part: String, at: Vector2, k := 1.0) -> Sprite2D:
	var m := meta(set_id, part)
	var s := Sprite2D.new()
	s.texture = load("%s%s/%s.png" % [DIR, set_id, part])
	s.centered = false
	var fine := s.texture.get_width() / float(m.size[0])   # newer sets have more pixels than the grid (DESIGN/62)
	s.offset = -Vector2(m.anchor[0], m.anchor[1]) * fine
	s.position = at
	s.scale = Vector2(k, k) / fine
	if fine > 1.0:
		s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(s)
	return s

func build(p: Dictionary) -> void:
	plan = p
	for c in get_children():
		c.free()
	scale = Vector2(SCALE, SCALE)
	if _painted(p):
		return
	if p.has("single"):
		_piece(p.single, Vector2.ZERO, p.get("scale", 1.0))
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
				var skirt := SKIRT / spr.scale.y
				spr.region_rect = Rect2(0, sz.y - skirt, sz.x, skirt)
				spr.offset.y += sz.y - skirt
		if f < floors - 1:   # a ridge closes the lower roof where it meets the wall above
			_ridge(left - 50.0, left + bays.size() * BAY + 45.0, y - 306.0, p.get("tiles", Color.WHITE))
	var bays_n := (p.bays as Array).size()
	left = -BAY * bays_n * 0.5
	for e in p.get("extras", []):
		_piece(e[0], Vector2(left + float(e[1]) * BAY, -float(e[2])), e[3])
	_signs(left)
	if p.get("base", false):   # lift the finished house and put the platform under it, the stairs in front
		for ch in get_children():
			ch.position.y -= LIFT
		for i in bays_n + 1:
			_piece("city/platform", Vector2(left - BAY * 0.5 + i * BAY, -LIFT - 4.0))
		_piece("city/stairs", Vector2(0, 12), 0.72)

func _ridge(x0: float, x1: float, y: float, tiles: Color) -> void:
	var pts := PackedVector2Array([Vector2(x0 - 6, y + 9), Vector2(x0 + 2, y - 5), Vector2(x1 - 2, y - 5), Vector2(x1 + 6, y + 9)])
	var body := Polygon2D.new()
	body.polygon = pts
	body.color = Color(plan.ridge) if plan.has("ridge") else Color(0.4, 0.48, 0.6) * tiles
	body.color.a = 1.0
	add_child(body)
	var edge := Line2D.new()
	edge.points = pts
	edge.closed = true
	edge.width = 4.0
	edge.joint_mode = Line2D.LINE_JOINT_ROUND
	edge.default_color = Color(0.1, 0.09, 0.1)
	add_child(edge)

## A single piece: "lantern" from the village set, or "set/part".
func _piece(id: String, at: Vector2, k := 1.0) -> Sprite2D:
	return _part(id.get_slice("/", 0), id.get_slice("/", 1), at, k) if id.contains("/") else _part("village", id, at, k)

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
