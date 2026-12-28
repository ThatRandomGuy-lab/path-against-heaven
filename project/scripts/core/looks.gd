class_name Looks
extends RefCounted
## Who looks like what (DESIGN/18, M1b.3 F1): the hero's figure and portrait by gender and age, robe colours by sect
## and rank, and the colours of human foes. The adult look starts at 18; adult() is the one place that decides it.

const ADULT_AGE := 18.0
const DIR := "res://art/portraits/"
const SHADER := preload("res://shaders/look.gdshader")
const HAIR := Color(0.2, 0.19, 0.25)

## Robe colour as [hue, saturation factor, value factor] over the painted teal.
const ROBES := {
	"none": [0.58, 0.32, 0.95],                        # a wanderer's faded grey-blue
	"Qingxu Sect": {"servant": [0.57, 0.25, 1.25], "outer": [0.575, 0.7, 1.35], "inner": [0.61, 1.0, 1.15], "elder": [0.62, 1.05, 0.85]},
	"Xuanji Sect": {"servant": [0.36, 0.25, 1.2], "outer": [0.42, 0.75, 1.3], "inner": [0.44, 1.15, 1.0], "elder": [0.455, 1.1, 0.8]},
	"Xuesha Sect": {"servant": [0.02, 0.35, 0.95], "outer": [0.985, 0.85, 0.95], "inner": [0.99, 1.2, 1.15], "elder": [0.985, 1.2, 0.68]},
}
## Human foes: robe, hair, figures ("" = the enemy table's own). Two figures means either may appear.
const ROBE_OF := {"servant": "servant", "outer": "disciple", "inner": "inner", "elder": "elder"}   # DESIGN/27: the cut of each rank
const FOES := {
	"rogue": {"robe": [0.06, 0.65, 0.85], "hair": Color(0.3, 0.2, 0.15), "rigs": ["m_c1", "m_c1", "f_adult"]},
	"caster": {"robe": [0.62, 0.85, 1.0], "hair": Color(0.34, 0.38, 0.5), "rigs": ["f_adult", "m_c1"]},
	"elder": {"robe": [0.8, 0.8, 0.7], "hair": Color(0.72, 0.72, 0.76), "rigs": ["m_c1"]},
	"hunter": {"robe": [0.6, 0.12, 0.6], "hair": Color(0.2, 0.19, 0.22), "rigs": ["m_c1", "f_adult"]},
	"digger": {"robe": [0.2, 0.6, 0.7], "hair": Color(0.5, 0.48, 0.42), "rigs": ["m_c1"]},
	"rival": {"robe": [0.72, 0.7, 1.05], "hair": Color(0.2, 0.19, 0.25), "rigs": ["m_c1"]},
}
## Named foes whose name says what they wear ([words in the name, robe, figure or ""]); the first match wins.
## A fourth entry is the hair colour.
const FOE_NAMES := [
	# M1b.3 E: the named people
	["Old Liu", [0.09, 0.35, 0.75], "m_c1", Color(0.62, 0.6, 0.58)], ["Su Wan", [0.57, 0.25, 1.25], "f_adult"], ["Zhou Hao", [0.575, 0.7, 1.35], "m_c1"],
	["Fang Ji", [0.6, 0.45, 0.55], "m_c1", Color(0.5, 0.5, 0.54)], ["Shen Lan", [0.42, 0.5, 1.1], "f_adult"], ["Bai Ruxue", [0.55, 0.18, 1.7], "f_adult", Color(0.8, 0.84, 0.9)],
	["Xiao Chengfeng", [0.13, 0.85, 1.5], "m_c1"], ["Chi Yao", [0.985, 0.9, 0.8], "m_c1", Color(0.55, 0.5, 0.45)], ["Xue Lang", [0.99, 0.9, 0.7], "m_c1", Color(0.42, 0.1, 0.1)],
	["Gu Yunshan", [0.6, 0.9, 0.9], "m_c1", Color(0.16, 0.15, 0.18)], ["Luo Xuanyin", [0.44, 0.7, 1.5], "f_adult", Color(0.2, 0.2, 0.3)], ["Han Lie", [0.985, 1.1, 1.0], "m_c1", Color(0.35, 0.14, 0.1)],
	["Ning Yu", [0.6, 0.1, 0.75], "m_c1", Color(0.16, 0.15, 0.2)], ["Flame-Beard", [0.04, 1.1, 1.0], "m_c1", Color(0.7, 0.25, 0.08)],
	["Red-Silk", [0.98, 1.15, 1.2], "f_adult"], ["Xuesha", [0.985, 0.9, 0.95], ""], ["Blood", [0.985, 1.1, 0.85], ""],
	["Qingxu", [0.575, 0.7, 1.35], ""], ["Senior Brother", [0.575, 0.7, 1.35], "m_c1"], ["Bronze", [0.1, 0.9, 1.0], "m_c1"],
	["Shade", [0.55, 0.15, 1.4], "m_c1"], ["Militia", [0.09, 0.4, 0.9], "m_c1"], ["City Guard", [0.0, 0.8, 0.7], "m_c1"], ["Brother", [], "m_c1"], ["Keeper", [], "m_c1"],
]

static func adult(age: float) -> bool:
	return age >= ADULT_AGE

static func rig(gender: String, age: float) -> String:
	if gender == "female":
		return "f_adult" if adult(age) else "f_youth"
	return "m_c1"

static func portrait(gender: String, age: float) -> String:
	return DIR + "hero_%s_%s.jpg" % ["f" if gender == "female" else "m", "adult" if adult(age) else "youth"]

static func robe(sect: String, rank: String) -> Array:
	if not ROBES.has(sect) or sect == "none":
		return ROBES.none
	return (ROBES[sect] as Dictionary).get(rank, ROBES.none)   # a guest keeps their own robe

## Does this rank wear the sect's robe? A wanderer and a guest elder wear their own clothes.
static func sect_robe(sect: String, rank: String) -> bool:
	return sect != "none" and ROBES.has(sect) and (ROBES[sect] as Dictionary).has(rank)

## The hero's robe colour: the sect's, or the cloth of their own clothes.
static func hero_robe(p: Dictionary, sect: String, rank: String) -> Array:
	return robe(sect, rank) if sect_robe(sect, rank) else PersonLook.cloth(p.robe.col)

## DESIGN/62: an inner disciple has earned the painted robe of the sect.
const INNER := {"Qingxu Sect": {"male": "starsea", "female": "inkbamboo"}, "Xuanji Sect": {"male": "jade", "female": "jade"}, "Xuesha Sect": {"male": "bloodlord", "female": "maplesword"}}

## A look dressed for a sect and rank: the sect's robe, or their own clothes.
static func dressed(p: Dictionary, sect: String, rank: String) -> Dictionary:
	var q := p.duplicate()
	q.robe = {"id": ROBE_OF.get(rank, "disciple") if sect_robe(sect, rank) else p.robe.id if PersonLook.everyday(p.gender, p.robe.id) else "village", "col": p.robe.col}
	if rank == "inner" and INNER.has(sect):
		q.robe.id = INNER[sect][p.gender]
	return q

## The portrait layers of somebody with this look, in the robe of sect and rank ([] while no youth face is painted).
static func layers(p: Dictionary, age: float, lifespan: float, sect: String, rank: String) -> Array:
	return PersonLook.portrait(dressed(p, sect, rank), age, lifespan, hero_robe(p, sect, rank))

## Not every disciple wears the plain uniform: half of them have the sect's second cut, in the same colour.
const SECOND_CUT := {"Qingxu Sect": ["scholar"], "Xuanji Sect": ["merchant", "scholar"], "Xuesha Sect": ["fighter", "hunter"]}
static func member_layers(p: Dictionary, age: float, lifespan: float, sect: String, rank: String, salt: String, rich := false) -> Array:
	if not sect_robe(sect, rank) and p.robe.id == "village":   # a wanderer: clothes of their own
		var w := p.duplicate()
		w.robe = {"id": PersonLook.cut(p.gender, salt, rich), "col": p.robe.col}
		return layers(w, age, lifespan, sect, rank)
	var n := absi(hash("second|" + salt))
	if n % 2 == 0 or not sect_robe(sect, rank) or not SECOND_CUT.has(sect) or rank == "servant":
		return layers(p, age, lifespan, sect, rank)
	var col := robe(sect, rank)
	var q := p.duplicate()
	q.robe = {"id": SECOND_CUT[sect][(n / 2) % (SECOND_CUT[sect] as Array).size()],
		"col": Color.from_hsv(float(col[0]), clampf(float(col[1]) * 0.42, 0.0, 0.62), clampf(float(col[2]) * 0.78, 0.45, 1.0)).to_html(false)}
	return PersonLook.portrait(q, age, lifespan, [])

## The fighter of somebody with this look, in the same clothes.
static func fighter(p: Dictionary, age: float, lifespan: float, sect: String, rank: String) -> Dictionary:
	return PersonLook.figure(dressed(p, sect, rank), age, lifespan, hero_robe(p, sect, rank))

## The hero as the fights need them: {rig, body, hair, style, robe}, the portrait layers, and the old painted portrait for a
## youth whose face is not painted in the kit yet.
static func hero(c: Cultivator) -> Dictionary:
	var p := c.person()
	var out := fighter(p, c.age_years(), c.lifespan(), c.sect, c.rank)
	out["layers"] = layers(p, c.age_years(), c.lifespan(), c.sect, c.rank)
	out["portrait"] = portrait(c.gender, c.age_years())
	out["portrait_robe"] = robe(c.sect, c.rank)
	return out

## The look of a human foe: {rig, robe, hair}. `n` picks between figures without touching the fight's dice.
static func foe(type: String, fname: String, n: int) -> Dictionary:
	if not FOES.has(type):
		return {}
	var d: Dictionary = FOES[type]
	var out := {"rig": d.rigs[n % (d.rigs as Array).size()], "robe": d.robe, "hair": d.hair}
	for row in FOE_NAMES:
		if fname.contains(row[0]):
			if not (row[1] as Array).is_empty():
				out.robe = row[1]
			if row[2] != "":
				out.rig = row[2]
			if row.size() > 3:
				out.hair = row[3]
			break
	return out

## DESIGN/32, 33: the Jiuchong Sovereign, from the parts of the people kit. Nobody knows the face behind the mask.
static func sovereign() -> Array:
	var p := {"gender": "female", "body": {}, "skin": 0.0, "hair": {"id": "long_loose", "col": "f2f2f6"}, "face": "calm", "eyes": {"id": "", "col": "3fd39a"},
		"robe": {"id": "elder", "col": "ffffff"}, "beard": "", "mark": "jade_mask", "jewel": "jade_crown"}
	return PersonLook.portrait(p, 30.0, 1000.0, [0.13, 0.16, 1.95])

static func material(p_robe: Array, hair := Color(0, 0, 0, 0)) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = SHADER
	m.set_shader_parameter("robe_on", not p_robe.is_empty())
	if not p_robe.is_empty():
		m.set_shader_parameter("robe", Vector3(p_robe[0], p_robe[1], p_robe[2]))
	m.set_shader_parameter("hair_on", hair.a > 0.0)
	if hair.a > 0.0:
		m.set_shader_parameter("hair", Vector3(hair.r, hair.g, hair.b))
	return m

## The shader's robe rule for one colour (images baked in code).
static func recolour(col: Color, p_robe: Array) -> Color:
	var k := smoothstep(0.385, 0.415, col.h) * (1.0 - smoothstep(0.535, 0.555, col.h)) * smoothstep(0.12, 0.24, col.s)
	if k <= 0.0:
		return col
	return col.lerp(Color.from_hsv(float(p_robe[0]), clampf(col.s * float(p_robe[1]), 0.0, 1.0), clampf(col.v * float(p_robe[2]), 0.0, 1.0), col.a), k)

static var _faces := {}

## A small square of the face for the combat HUD, robe already coloured (null without a renderer).
static func face(path: String, p_robe: Array) -> Texture2D:
	var key := path + str(p_robe)
	if _faces.has(key):
		return _faces[key]
	var tex: Texture2D = load(path) if ResourceLoader.exists(path) else null
	var src: Image = tex.get_image() if tex != null else null
	if src == null or src.is_empty():
		return null
	if src.is_compressed():
		src.decompress()
	var side := int(src.get_width() * 0.56)
	var im := src.get_region(Rect2i((src.get_width() - side) / 2, int(src.get_height() * 0.03), side, side))
	im.resize(160, 160, Image.INTERPOLATE_LANCZOS)
	im.convert(Image.FORMAT_RGBA8)
	if not p_robe.is_empty():
		for y in 160:
			for x in 160:
				im.set_pixel(x, y, recolour(im.get_pixel(x, y), p_robe))
	_faces[key] = ImageTexture.create_from_image(im)
	return _faces[key]

## The hero's face for the combat HUD.
static func hero_face(look: Dictionary) -> Texture2D:
	var ls: Array = look.get("layers", [])
	if ls.is_empty():
		return face(look.get("portrait", DIR + "hero_m_adult.jpg"), look.get("portrait_robe", look.get("robe", ROBES.none)))
	return baked(ls)

## A small square of the head of anybody made from parts (null without a renderer).
static func baked(ls: Array) -> Texture2D:
	var key := str(ls)
	if not _faces.has(key):
		var im := PersonLook.bake(ls, 112)
		if im == null:
			return null
		_faces[key] = ImageTexture.create_from_image(im)
	return _faces[key]

## close = head and shoulders only, for small frames.
static func set_portrait(rect: TextureRect, path: String, p_robe: Array, close := false) -> void:
	if rect.get_meta("path", "") != path:
		rect.set_meta("path", path)
		rect.texture = load(path)
		if close:
			var a := AtlasTexture.new()
			a.atlas = rect.texture
			var sz := a.atlas.get_size()
			a.region = Rect2(sz.x * 0.2, 0, sz.x * 0.6, sz.y * 0.6)
			rect.texture = a
	rect.material = material(p_robe)
