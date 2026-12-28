class_name PersonLook
extends RefCounted
## The people kit (DESIGN/22, L1.1): which parts a person is made of. One short description per person feeds both the
## walking figure and the portrait, so the two always match. Parts are listed in data/parts.json.
##
## A description (plain data, goes into the save):
##   {gender, body: {slider: -1..1}, skin: 0..1, hair: {id, col}, face: id, eyes: {id, col}, robe: {id, col},
##    beard: id or "", mark: id or "", jewel: id or "", own: [ids of parts only this person has]}
## Age is not in it: rig, body, grey hair, face version and beard follow from the age when it is drawn.

## Portrait layers, back to front. "key" = the colour it is painted in and that code replaces.
const PORTRAIT := [
	{"slot": "hair", "layer": "hair_back", "key": "blue"},     # hair behind the shoulders
	{"slot": "body", "layer": "neck", "key": "skin"},          # neck and shoulders, stretched like the figure
	{"slot": "robe", "layer": "robe", "key": "teal"},
	{"slot": "face", "layer": "face", "key": "skin"},          # one version each for youth, adult, old
	{"slot": "eyes", "layer": "eyes", "key": "iris"},
	{"slot": "mark", "layer": "mark", "key": ""},
	{"slot": "beard", "layer": "beard", "key": "blue"},
	{"slot": "hair", "layer": "hair_front", "key": "blue"},
	{"slot": "jewel", "layer": "jewel", "key": ""},            # with hair ties and pins, over the hair
	{"slot": "own", "layer": "own", "key": ""},
]
## The figure: which of the 16 rig pieces a slot brings. Face, eyes, marks and jewels are too small to see on it.
const FIGURE := {
	"hair": ["head", "hair_back"],
	"robe": ["chest", "pelvis", "apron", "sash_tail", "arm_up_front", "arm_lo_front", "hand_front", "arm_up_back", "arm_lo_back",
		"hand_back", "thigh_front", "shin_front", "thigh_back", "shin_back"],
}
const HAIR_COLS := [[Color(0.15, 0.14, 0.18), 5], [Color(0.2, 0.19, 0.25), 3], [Color(0.24, 0.17, 0.13), 4], [Color(0.36, 0.22, 0.14), 3],
	[Color(0.42, 0.13, 0.1), 0.8], [Color(0.75, 0.77, 0.82), 0.8], [Color(0.24, 0.28, 0.46), 0.8], [Color(0.5, 0.42, 0.36), 1.2],
	[Color(0.15, 0.27, 0.25), 0.7], [Color(0.28, 0.22, 0.34), 0.5]]
const EYE_COLS := [[Color(0.3, 0.2, 0.13), 6], [Color(0.16, 0.13, 0.13), 4], [Color(0.5, 0.35, 0.14), 2], [Color(0.28, 0.42, 0.34), 1],
	[Color(0.3, 0.42, 0.6), 1], [Color(0.55, 0.14, 0.14), 0.3]]
## Everyday clothes are painted in pale cloth and multiplied by one of these. Sect robes take the sect colour instead.
const CLOTHS := [Color(1, 1, 1), Color(0.78, 0.84, 0.93), Color(0.84, 0.76, 0.64), Color(0.7, 0.78, 0.68), Color(0.72, 0.64, 0.6), Color(0.62, 0.68, 0.78), Color(0.86, 0.7, 0.66)]
## The cuts that everybody may wear who wears no sect robe; painted in pale cloth and multiplied by a colour.
const OWN_CUTS := ["village", "scholar", "fighter", "wanderer", "hunter", "merchant"]
## DESIGN/62: a robe with "cut": true in parts.json is painted in its own colours and worn like everyday clothes; "cloth" is its colour on the figure.
static func everyday(gender: String, id: String) -> bool:
	return id in OWN_CUTS or find("robe", gender, id).get("cut", false)

const HERO_CUTS := ["village", "fighter", "scholar", "wanderer"]   # what a youth of a poor house can own (creation)
const SKIN_PALE := Color(1, 1, 1)
const SKIN_DARK := Color(0.82, 0.68, 0.55)
const ART := "res://art/people/%s/%s.png"
const GREY := Color(0.74, 0.74, 0.77)
const SLIM := 0.95   # DESIGN/62: heads are drawn a little narrower than they are painted, as on the mature sheet; robes are not
const HEAD_AXIS := 322.0
const HEAD := Rect2i(42, 5, 540, 604)   # head and neck in a 624x912 portrait
const WORN_FROM := 0.7   # the share of the lifespan after which the body grows thin and bends
## DESIGN/26: the four adult looks of every face, and the share of the lifespan at which each is fully there. In between
## one fades slowly into the next. Before 18 there is only the youth face; it is never blended with an adult one.
const LOOKS := [["", 0.22], ["_mature", 0.38], ["_middle", 0.54], ["_old", 0.78]]
const LOOK_NAMES := ["adult", "mature", "middle", "old"]
const GREY_FROM := 0.48
const GREY_FULL := 0.85
const FADE_STEP := 0.04   # fades move in steps this small: nobody sees them, and baked faces can be reused
const GROW_FROM := 15.0
## How far below their own sliders somebody starts at 15.
const GROWTH := {"height": 0.35, "shoulders": 0.3, "weight": 0.2, "muscle": 0.15}

static var _parts: Array = []
static var no_youth := false   # tests only: as if no youth face were painted

static func parts() -> Array:
	if _parts.is_empty():
		_parts = JSON.parse_string(FileAccess.get_file_as_string("res://data/parts.json")).parts
	return _parts

## Everything of one slot this person may wear. Beards need an adult (min_age in the list). Parts marked "own" belong to
## one named person or an event (DESIGN/27): never offered or rolled, only found by name.
static func options(slot: String, gender: String, age := 100.0) -> Array:
	return parts().filter(func(p): return p.slot == slot and p.gender == gender and not p.get("own", false) and age >= float(p.get("min_age", 0)))

## A painted face of a youth (DESIGN/25): the face and its iris layer are both there. They need no entry in parts.json.
static func youth_face(gender: String, id: String) -> bool:
	return not no_youth and not face_data(gender, id + "_youth").is_empty()

## What a player may choose for the hero at this age: only painted parts, and before 18 only faces with a youth version
## (an empty list while none is painted).
static func choices(slot: String, gender: String, age: float) -> Array:
	return options(slot, gender, age).filter(func(p): return p.get("painted", false) and (slot != "robe" or p.id in HERO_CUTS) and (slot != "face" or Looks.adult(age) or youth_face(gender, p.id)))

## The part to draw: the person's own if it is painted, else always the same painted one in its place.
static func drawn(slot: String, gender: String, id: String) -> String:
	if find(slot, gender, id).get("painted", false):
		return id
	var got := options(slot, gender).filter(func(p): return p.painted)
	return "" if got.is_empty() else str(got[absi(id.hash()) % got.size()].id)

static func find(slot: String, gender: String, id: String) -> Dictionary:
	for p in parts():
		if p.slot == slot and p.gender == gender and p.id == id:
			return p
	return {}

static func _pick(rows: Array, rng: RandomNumberGenerator, weight: Callable) -> Variant:
	var total := 0.0
	for r in rows:
		total += float(weight.call(r))
	var x := rng.randf() * total
	for r in rows:
		x -= float(weight.call(r))
		if x <= 0.0:
			return r
	return rows[-1]

static func _part(slot: String, gender: String, rng: RandomNumberGenerator) -> String:
	return _pick(options(slot, gender), rng, func(p): return p.weight).id

## Clothes for somebody without a sect robe, from a word of their own (never from the dice of a life): who has come far
## seldom wears hemp.
static func cut(gender: String, salt: String, rich := false) -> String:
	var r := RandomNumberGenerator.new()
	r.seed = hash("cut|" + salt)
	var fine := options("robe", gender).filter(func(p): return p.get("cut", false) and p.get("painted", false)).map(func(p): return p.id)
	return _pick(OWN_CUTS.filter(func(id): return find("robe", gender, id).get("painted", false)) + fine, r,
		func(id): return (0.9 if rich else 0.12) if id in fine else {"village": 0.5 if rich else 3.0, "merchant": 2.0 if rich else 1.0, "scholar": 4.0 if rich else 2.0}.get(id, 2.0))

## A new person. `robe` fixes the clothes ("" = anything), the rest is random. Under 18 (`age`) the adult sliders and
## the beard are dropped.
static func make(rng: RandomNumberGenerator, gender: String, robe := "", age := 100.0) -> Dictionary:
	var body := {}
	var kind: String = _pick([["normal", 5], ["slim", 3], ["strong", 2], ["heavy", 1.5]], rng, func(r): return r[1])[0]
	for s in BodyShape.ADULT_SLIDERS + (BodyShape.WOMAN_SLIDERS if gender == "female" else []):
		body[s] = clampf(float(BodyShape.PRESETS[kind].get(s, 0.0)) * rng.randf_range(0.6, 1.0) + rng.randfn(0.0, 0.22), -1.0, 1.0)
		body[s] = snappedf(body[s], 0.001)   # short numbers come back unchanged from a save
	var out := {
		"gender": gender, "body": body, "skin": snappedf(clampf(rng.randfn(0.4, 0.2), 0.0, 1.0), 0.001),
		"hair": {"id": _part("hair", gender, rng), "col": _pick(HAIR_COLS, rng, func(r): return r[1])[0].to_html(false)},
		"face": _part("face", gender, rng),
		"eyes": {"id": _part("eyes", gender, rng), "col": _pick(EYE_COLS, rng, func(r): return r[1])[0].to_html(false)},
		"robe": {"id": robe if robe != "" else _part("robe", gender, rng), "col": CLOTHS[rng.randi_range(0, CLOTHS.size() - 1)].to_html(false)},
		"beard": _part("beard", gender, rng) if gender == "male" and rng.randf() < 0.4 else "",
		"mark": _part("mark", gender, rng) if rng.randf() < 0.15 else "",
		"jewel": _part("jewel", gender, rng) if rng.randf() < (0.3 if gender == "female" else 0.06) else "",
		"own": [],
	}
	if not Looks.adult(age):
		out.body = BodyShape.clean(body, gender, age)
		out.beard = ""
	return out

# ---------------------------------------------------------------- the hero's own look (DESIGN/25)
## A random look for the hero: painted parts only, everyday clothes, no beard, marks or jewels.
static func make_hero(rng: RandomNumberGenerator, gender: String, age: float) -> Dictionary:
	var out := make(rng, gender, "village", age)
	out.hair.id = _pick(choices("hair", gender, age), rng, func(p): return p.weight).id
	var faces := choices("face", gender, age)
	if faces.is_empty():   # no youth face painted yet: any painted one; it is never drawn before 18
		faces = choices("face", gender, Looks.ADULT_AGE)
	out.face = _pick(faces, rng, func(p): return p.weight).id
	for s in ["beard", "mark", "jewel"]:
		out[s] = ""
	out.robe.id = HERO_CUTS[rng.randi() % HERO_CUTS.size()]
	return out

## The hero's look as it comes out of a save or creation: nothing unknown, unpainted or closed at this age survives.
## {} when there is nothing to work with (a new look is rolled then).
static func tidy(v: Variant, gender: String, age: float) -> Dictionary:
	if not v is Dictionary or (v as Dictionary).is_empty():
		return {}
	var r := RandomNumberGenerator.new()
	r.seed = hash(str(v))
	var out := make_hero(r, gender, age)
	for row in [["hair", "id", "hair"], ["hair", "col", "hair_colour"], ["eyes", "col", "eye_colour"], ["robe", "col", "cloth_colour"], ["robe", "id", "robe"]]:
		if v.get(row[0]) is Dictionary:
			put(out, age, row[2], v[row[0]].get(row[1]))
	if v.get("eyes") is Dictionary and v.eyes.get("id") is String and not find("eyes", gender, v.eyes.id).is_empty():
		out.eyes.id = v.eyes.id   # the shape of the eyes: known, but not painted or chosen yet
	if _painted("face", gender, v.get("face")):   # kept even if its youth version is still missing
		out.face = v.face
	for s in ["skin", "beard", "mark", "jewel"]:
		put(out, age, s, v.get(s))
	out.body = {}
	if v.get("body") is Dictionary:
		for s in BodyShape.sliders(gender, age):
			put(out, age, s, v.body.get(s))
	return out

static func _painted(slot: String, gender: String, id: Variant) -> bool:
	return id is String and bool(find(slot, gender, id).get("painted", false))

## Changes one thing about a look; the only way events, creation and the coming-of-age page do it. False = refused:
## an unknown or unpainted part, a wrong value, or a body slider that is not open at this age.
## Parts: hair, face, robe, beard, mark, jewel (an id; "" takes the last three away) · hair_colour, eye_colour, cloth_colour
## ("ffffff") · skin (0..1) · the body sliders (-1..1; a youth's stop earlier).
static func put(p: Dictionary, age: float, part: String, value: Variant) -> bool:
	match part:
		"hair", "face", "beard", "mark", "jewel":
			var gone: bool = value is String and value == "" and not part in ["hair", "face"]
			if not gone and not (value is String and choices(part, p.gender, age).any(func(o): return o.id == value)):
				return false
			if part == "hair":
				p.hair.id = value
			else:
				p[part] = value
			return true
		"robe":
			if not value is String or not value in HERO_CUTS:
				return false
			p.robe.id = value
			return true
		"hair_colour", "eye_colour", "cloth_colour":
			var hex := str(value).trim_prefix("#").to_lower()
			if not value is String or hex.length() != 6 or not Color.html_is_valid(hex):
				return false
			p[{"hair_colour": "hair", "eye_colour": "eyes", "cloth_colour": "robe"}[part]].col = hex
			return true
	if not (value is float or value is int) or not is_finite(value):
		return false
	if part == "skin":
		p.skin = snappedf(clampf(value, 0.0, 1.0), 0.001)
		return true
	if not part in BodyShape.sliders(p.gender, age):
		return false
	var lim := 1.0 if Looks.adult(age) else BodyShape.YOUTH_LIMIT
	p.body[part] = snappedf(clampf(value, -lim, lim), 0.001)
	return true

## The value put() would set, read back ("" for an unknown part, 0 for a slider that is not open at this age).
static func read(p: Dictionary, age: float, part: String) -> Variant:
	match part:
		"hair": return p.hair.id
		"hair_colour": return p.hair.col
		"eye_colour": return p.eyes.col
		"cloth_colour": return p.robe.col
		"robe": return p.robe.id
		"beard": return beard(p, age)
		"face", "mark", "jewel", "skin": return p[part]
	if part in BodyShape.sliders(p.gender, age):
		return float(BodyShape.clean(p.body, p.gender, age).get(part, 0.0))
	return 0.0 if BodyShape.NAMES.has(part) else ""

## How far age shows, 0..1. `lifespan` in years: a Core Formation elder of 200 still looks young.
static func worn(age: float, lifespan: float) -> float:
	return clampf((age / maxf(lifespan, 1.0) - WORN_FROM) / (1.0 - WORN_FROM), 0.0, 1.0)

## The adult look at this age: [which of LOOKS, how far the next one shows through (0..1)].
static func stage(age: float, lifespan: float) -> Array:
	var share := age / maxf(lifespan, 1.0)
	for i in LOOKS.size() - 1:
		if share < LOOKS[i + 1][1]:
			return [i, snappedf(clampf(inverse_lerp(LOOKS[i][1], LOOKS[i + 1][1], share), 0.0, 1.0), FADE_STEP)]
	return [LOOKS.size() - 1, 0.0]

## "youth" before 18, then the adult look that shows most.
static func face_version(age: float, lifespan: float) -> String:
	if not Looks.adult(age):
		return "youth"
	var st := stage(age, lifespan)
	return LOOK_NAMES[st[0] + int(st[1] > 0.5)]

## The pictures of a face at this age, from the back: [[file name without "face_", how opaque], ...]. Empty for a youth
## while no youth face is painted.
static func faces(g: String, id: String, age: float, lifespan: float) -> Array:
	if not Looks.adult(age):
		if youth_face(g, id):
			return [[id + "_youth", 1.0]]
		var got := choices("face", g, age)
		return [] if got.is_empty() else [[got[absi(id.hash()) % got.size()].id + "_youth", 1.0]]
	var st := stage(age, lifespan)
	var out := [[_look(g, drawn("face", g, id), st[0]), 1.0]]
	if st[1] > 0.0:
		var next := _look(g, drawn("face", g, id), st[0] + 1)
		if next != out[0][0]:
			out.append([next, st[1]])
	return out

## A look that is not painted yet is shown by the one before it.
static func _look(g: String, id: String, i: int) -> String:
	while i > 0 and face_data(g, id + LOOKS[i][0]).is_empty():
		i -= 1
	return id + LOOKS[i][0]

static func hair_colour(p: Dictionary, age: float, lifespan: float) -> Color:
	var col := Color.html(p.hair.col)   # silver and white hair stays as it is
	return col if col.v >= GREY.v else col.lerp(GREY, snappedf(smoothstep(GREY_FROM, GREY_FULL, age / maxf(lifespan, 1.0)), FADE_STEP))

static func beard(p: Dictionary, age: float) -> String:
	var b := find("beard", p.gender, String(p.beard)) if p.beard != "" else {}
	return p.beard if not b.is_empty() and Looks.adult(age) and age >= float(b.get("min_age", 0)) else ""

## Growing up, 0 at 15 and 1 at 18.
static func grown(age: float) -> float:
	return clampf((age - GROW_FROM) / (Looks.ADULT_AGE - GROW_FROM), 0.0, 1.0)

## The hairstyle on the figure: its own, or the nearest one that is painted from the side ("fights" in parts.json) until
## the figures are redrawn (DESIGN/57 N1).
static func fights(gender: String, hair: String) -> String:
	return String(find("hair", gender, hair).get("fights", hair))

## The figure's rig, body, hair, outfit and robe colour.
## Before 18 height, shoulders, weight and muscle grow bit by bit towards the person's own sliders.
static func figure(p: Dictionary, age: float, lifespan: float, robe_col: Array) -> Dictionary:
	var body := BodyShape.clean(p.body, p.gender, age)
	if not Looks.adult(age):
		var t := grown(age)
		var man: bool = p.gender == "male"   # the one male body is a man's: narrower and shorter at 15
		for s in GROWTH:
			var own: float = body.get(s, 0.0)
			body[s] = clampf(lerpf(own * (0.6 if man else 1.0) - float(GROWTH[s]) * (1.3 if man else 1.0), own, t), -1.0, 1.0)
	var outfit := drawn("robe", p.gender, p.robe.id)
	var own: Dictionary = find("robe", p.gender, outfit)
	if own.get("cut", false):
		robe_col = cloth(own.get("cloth", "ffffff"))
		var fight := String(own.get("fight", ""))   # a painted fighting outfit, in its own colours
		if CutoutRig.has_outfit(Looks.rig(p.gender, age), fight):
			return {"rig": Looks.rig(p.gender, age), "body": BodyShape.aged(body, worn(age, lifespan)),
				"hair": hair_colour(p, age, lifespan), "style": fights(p.gender, drawn("hair", p.gender, p.hair.id)), "robe": [], "outfit": fight}
	return {"rig": Looks.rig(p.gender, age) + ("_village" if everyday(p.gender, outfit) else ""), "body": BodyShape.aged(body, worn(age, lifespan)),
		"hair": hair_colour(p, age, lifespan), "style": fights(p.gender, drawn("hair", p.gender, p.hair.id)), "robe": robe_col, "outfit": outfit}

## The portrait: layers back to front, each {tex, mode, col} and `a` where it shows through. mode "hair" replaces the painted blue, "robe" the painted
## teal (col = [hue, saturation, value]), "mul" multiplies. Before 18 only a youth face is drawn: the person's own, else
## always the same painted one; empty while none is painted. An adult face is never shown for a youth.
static func portrait(p: Dictionary, age: float, lifespan: float, robe_col: Array = []) -> Array:
	var g: String = p.gender
	var fs := faces(g, p.face, age, lifespan)
	if fs.is_empty():
		return []
	var hair := drawn("hair", g, p.hair.id)
	var robe := drawn("robe", g, p.robe.id)
	var hc := hair_colour(p, age, lifespan)
	var out := []
	if ResourceLoader.exists(ART % [g, "hair_%s_back" % hair]):
		out.append({"tex": ART % [g, "hair_%s_back" % hair], "mode": "hair", "col": hc})
	# DESIGN/62: between two ages only the skin fades; eyes, brows and mouth come from one face, never from both
	var turn := smoothstep(0.0, 1.0, float(fs[1][1])) if fs.size() > 1 else 0.0
	var skins := []
	var features := []
	for i in fs.size():
		var a := 1.0 if i == 0 else turn
		if a <= 0.0 or (i == 0 and turn >= 1.0):
			continue
		for l in face_parts(g, fs[i][0], SKIN_PALE.lerp(SKIN_DARK, float(p.skin)), iris_colour(p.eyes.col), a):
			if l.part == "skin":
				if i == 1:   # above the cheeks it fades, below them it is one face or the other
					l["jaw"] = 1.0 / a if turn >= 0.5 else 0.0
				skins.append(l)
			elif (turn >= 0.5) == (i == 1):
				l.a = 1.0
				features.append(l)
	out += skins + features
	var mark: String = p.get("mark", "")
	var worn_mark := mark != "" and bool(find("mark", g, mark).get("painted", false))
	var over := mark in ["veil", "mask"]   # hangs over the collar
	if worn_mark and not over:
		out.append({"tex": ART % [g, "mark_" + mark], "mode": "mul", "col": Color.WHITE})
	if find("robe", g, robe).get("cut", false):
		out.append({"tex": ART % [g, "robe_" + robe], "mode": "mul", "col": Color.WHITE})
	elif robe in OWN_CUTS or robe_col.is_empty() or find("robe", g, robe).get("own", false):
		out.append({"tex": ART % [g, "robe_" + robe], "mode": "mul", "col": Color.html(p.robe.get("col", "ffffff"))})
	else:
		out.append({"tex": ART % [g, "robe_" + robe], "mode": "robe", "col": robe_col})
	var hairs := beard(p, age)
	if hairs != "" and not over:
		out.append({"tex": ART % [g, "beard_" + hairs], "mode": "hair", "col": hc})
	if worn_mark and over:
		out.append({"tex": ART % [g, "mark_" + mark], "mode": "mul", "col": Color.html(p.get("mark_col", "ffffff"))})
	out.append({"tex": ART % [g, "hair_" + hair], "mode": "hair", "col": hc})
	var jewel: String = p.get("jewel", "")
	if jewel != "" and bool(find("jewel", g, jewel).get("painted", false)):
		out.append({"tex": ART % [g, "jewel_" + jewel], "mode": "mul", "col": Color.WHITE})
	return out

## DESIGN/62: the light in an iris is a brighter tone of the same colour, not a paler one (amber, not grey-brown).
static func iris_colour(html: String) -> Color:
	var c := Color.html(html)
	c.v = minf(maxf(c.v, minf(c.v * 1.55, 0.9)), 1.0)
	return c

const FACE_PARTS := ["skin", "white", "iris", "lash", "brow", "mouth"]
static var _face_data := {}

## Where the parts of every face lie (data/faces.json, made by tools/portrait_parts/face_split.py).
static func face_data(g: String, id: String) -> Dictionary:
	if _face_data.is_empty():
		_face_data = JSON.parse_string(FileAccess.get_file_as_string("res://data/faces.json"))
	return (_face_data[g] as Dictionary).get(id, {})

## DESIGN/33: a face is drawn from its parts, so that it can move. `rect` = place in the 624x912 portrait.
static func face_parts(g: String, id: String, skin: Color, iris: Color, a: float) -> Array:
	var d := face_data(g, id)
	var out := []
	for k in FACE_PARTS:
		if (d.get("rects", {}) as Dictionary).has(k):
			var col := iris if k == "iris" else Color.WHITE.lerp(skin, 0.35) if k == "white" else skin
			out.append({"tex": ART % [g, "f/%s_%s" % [id, k]], "mode": "mul", "col": col, "a": a, "part": k, "face": [g, id], "rect": d.rects[k]})
	return out

## Only the hair of a look (for a picture of a hairstyle while there is no face to put it on).
static func hair_only(p: Dictionary) -> Array:
	var out := []
	for l in ["hair_%s_back", "hair_%s"]:
		var tex: String = ART % [p.gender, l % p.hair.id]
		if ResourceLoader.exists(tex):
			out.append({"tex": tex, "mode": "hair", "col": Color.html(p.hair.col)})
	return out

## An everyday cloth colour as a robe colour for the figure ([hue, saturation factor, value factor] over the teal).
static func cloth(col: String) -> Array:
	var k := Color.html(col)
	return [k.h, k.s * 1.5, k.v * 1.45]

## One pixel of a portrait layer in its colour: the rule of shaders/kit_portrait.gdshader, change both together.
static func _tint(t: Color, mode: String, col: Variant) -> Color:
	if mode == "mul":
		return Color(t.r * col.r, t.g * col.g, t.b * col.b, t.a)
	if mode == "hair":
		var k := smoothstep(0.5, 0.53, t.h) * (1.0 - smoothstep(0.74, 0.77, t.h)) * smoothstep(0.06, 0.14, t.s)
		var b := 0.25 + 1.15 * t.v
		return t.lerp(Color(minf(col.r * b, 1.0), minf(col.g * b, 1.0), minf(col.b * b, 1.0), t.a), k)
	return Looks.recolour(t, col)

## The layers of portrait() as one small square picture of the head (null without a renderer).
static func bake(layers: Array, px: int) -> Image:
	var out := Image.create(px, px, false, Image.FORMAT_RGBA8)
	out.fill(Color(0.72, 0.76, 0.7))
	for l in layers:
		var im: Image = (load(l.tex) as Texture2D).get_image()
		if im == null or im.is_empty():
			return null
		if im.is_compressed():
			im.decompress()
		im.convert(Image.FORMAT_RGBA8)
		var fits := Vector2i(int(l.rect[2]), int(l.rect[3])) if l.has("rect") else Vector2i(624, 912)   # newer parts have twice the pixels (DESIGN/62)
		if im.get_size() != fits:
			im.resize(fits.x, fits.y, Image.INTERPOLATE_LANCZOS)
		if l.has("rect"):   # a part of a face: put it where it belongs
			var whole := Image.create(HEAD.size.y, HEAD.size.y, false, Image.FORMAT_RGBA8)
			whole.blit_rect(im, Rect2i(Vector2i.ZERO, im.get_size()), Vector2i(int(l.rect[0]) - 10, int(l.rect[1]) - HEAD.position.y))
			im = whole
		else:
			im = im.get_region(Rect2i(10, HEAD.position.y, HEAD.size.y, HEAD.size.y))
		if not String(l.tex).contains("/robe_"):   # as PersonPortrait draws it
			var slim := Image.create(HEAD.size.y, HEAD.size.y, false, Image.FORMAT_RGBA8)
			im.resize(roundi(HEAD.size.y * SLIM), HEAD.size.y, Image.INTERPOLATE_BILINEAR)
			slim.blit_rect(im, Rect2i(Vector2i.ZERO, im.get_size()), Vector2i(roundi((HEAD_AXIS - 10.0) * (1.0 - SLIM)), 0))
			im = slim
		im.resize(px, px, Image.INTERPOLATE_BILINEAR)
		for y in px:
			for x in px:
				var c := im.get_pixel(x, y)
				if c.a > 0.0:
					c.a *= float(l.get("a", 1.0))
					im.set_pixel(x, y, _tint(c, l.mode, l.col))
		out.blend_rect(im, Rect2i(0, 0, px, px), Vector2i.ZERO)
	return out
