class_name PersonLook
extends RefCounted
## The people kit (DESIGN/22, L1.1): which parts a person is made of. One short description per person feeds both the
## walking figure and the portrait, so the two always match. Parts are listed in data/parts.json.
##
## A description (plain data, goes into the save):
##   {gender, body: {slider: -1..1}, skin: 0..1, hair: {id, col}, face: id, eyes: {id, col}, robe: {id},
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
const HAIR_COLS := [[Color(0.15, 0.14, 0.18), 6], [Color(0.2, 0.19, 0.25), 6], [Color(0.24, 0.17, 0.13), 4], [Color(0.36, 0.22, 0.14), 2],
	[Color(0.42, 0.13, 0.1), 0.5], [Color(0.75, 0.77, 0.82), 0.3], [Color(0.24, 0.28, 0.46), 0.5]]
const EYE_COLS := [[Color(0.3, 0.2, 0.13), 6], [Color(0.16, 0.13, 0.13), 4], [Color(0.5, 0.35, 0.14), 2], [Color(0.28, 0.42, 0.34), 1],
	[Color(0.3, 0.42, 0.6), 1], [Color(0.55, 0.14, 0.14), 0.3]]
## Everyday clothes are painted in pale cloth and multiplied by one of these. Sect robes take the sect colour instead.
const CLOTHS := [Color(1, 1, 1), Color(0.78, 0.84, 0.93), Color(0.84, 0.76, 0.64), Color(0.7, 0.78, 0.68), Color(0.72, 0.64, 0.6), Color(0.62, 0.68, 0.78), Color(0.86, 0.7, 0.66)]
const SKIN_PALE := Color(1, 1, 1)
const SKIN_DARK := Color(0.82, 0.68, 0.55)
const ART := "res://art/people/%s/%s.png"
const GREY := Color(0.74, 0.74, 0.77)
const WORN_FROM := 0.7   # the share of the lifespan after which age shows

static var _parts: Array = []

static func parts() -> Array:
	if _parts.is_empty():
		_parts = JSON.parse_string(FileAccess.get_file_as_string("res://data/parts.json")).parts
	return _parts

## Everything of one slot this person may wear. Beards need an adult (min_age in the list).
static func options(slot: String, gender: String, age := 100.0) -> Array:
	return parts().filter(func(p): return p.slot == slot and p.gender == gender and age >= float(p.get("min_age", 0)))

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

## A new person. `robe` fixes the clothes ("" = anything), the rest is random.
static func make(rng: RandomNumberGenerator, gender: String, robe := "") -> Dictionary:
	var body := {}
	var kind: String = _pick([["normal", 5], ["slim", 3], ["strong", 2], ["heavy", 1.5]], rng, func(r): return r[1])[0]
	for s in BodyShape.ADULT_SLIDERS + (BodyShape.WOMAN_SLIDERS if gender == "female" else []):
		body[s] = clampf(float(BodyShape.PRESETS[kind].get(s, 0.0)) * rng.randf_range(0.6, 1.0) + rng.randfn(0.0, 0.22), -1.0, 1.0)
		body[s] = snappedf(body[s], 0.001)   # short numbers come back unchanged from a save
	return {
		"gender": gender, "body": body, "skin": snappedf(clampf(rng.randfn(0.4, 0.2), 0.0, 1.0), 0.001),
		"hair": {"id": _part("hair", gender, rng), "col": _pick(HAIR_COLS, rng, func(r): return r[1])[0].to_html(false)},
		"face": _part("face", gender, rng),
		"eyes": {"id": _part("eyes", gender, rng), "col": _pick(EYE_COLS, rng, func(r): return r[1])[0].to_html(false)},
		"robe": {"id": robe if robe != "" else _part("robe", gender, rng), "col": CLOTHS[rng.randi_range(0, CLOTHS.size() - 1)].to_html(false)},
		"beard": _part("beard", gender, rng) if gender == "male" and rng.randf() < 0.4 else "",
		"mark": _part("mark", gender, rng) if rng.randf() < 0.15 else "",
		"jewel": _part("jewel", gender, rng) if rng.randf() < 0.35 else "",
		"own": [],
	}

## How far age shows, 0..1. `lifespan` in years: a Core Formation elder of 200 still looks young.
static func worn(age: float, lifespan: float) -> float:
	return clampf((age / maxf(lifespan, 1.0) - WORN_FROM) / (1.0 - WORN_FROM), 0.0, 1.0)

static func face_version(age: float, lifespan: float) -> String:
	if not Looks.adult(age):
		return "youth"
	return "old" if worn(age, lifespan) > 0.5 else "adult"

static func hair_colour(p: Dictionary, age: float, lifespan: float) -> Color:
	return Color.html(p.hair.col).lerp(GREY, smoothstep(0.1, 0.8, worn(age, lifespan)))

static func beard(p: Dictionary, age: float) -> String:
	return p.beard if p.beard != "" and options("beard", p.gender, age).any(func(b): return b.id == p.beard) else ""

## What the walking and fighting figure needs: {rig, body, hair, robe}. `robe_col` = Looks.robe(sect, rank).
static func figure(p: Dictionary, age: float, lifespan: float, robe_col: Array) -> Dictionary:
	var body := BodyShape.clean(p.body, p.gender, age)
	if p.gender == "male" and not Looks.adult(age):   # the one male body is a man's: narrower and shorter until 18
		body = {"height": float(body.get("height", 0.0)) * 0.6 - 0.45, "shoulders": float(body.get("shoulders", 0.0)) * 0.6 - 0.45,
			"weight": float(body.get("weight", 0.0)) * 0.6 - 0.35}
	return {"rig": Looks.rig(p.gender, age), "body": BodyShape.aged(body, worn(age, lifespan)), "hair": hair_colour(p, age, lifespan), "robe": robe_col}

## The portrait: layers back to front, each {tex, mode, col}. mode "hair" replaces the painted blue, "robe" the painted
## teal (col = [hue, saturation, value]), "mul" multiplies. Empty before 18: youth faces are not painted yet, and an
## adult face is never shown for a youth.
static func portrait(p: Dictionary, age: float, lifespan: float, robe_col: Array = []) -> Array:
	var version := face_version(age, lifespan)
	if version == "youth":
		return []
	var g: String = p.gender
	var face := "aged" if version == "old" else drawn("face", g, p.face)
	var hair := drawn("hair", g, p.hair.id)
	var robe := drawn("robe", g, p.robe.id)
	var hc := hair_colour(p, age, lifespan)
	var out := []
	if ResourceLoader.exists(ART % [g, "hair_%s_back" % hair]):
		out.append({"tex": ART % [g, "hair_%s_back" % hair], "mode": "hair", "col": hc})
	out.append({"tex": ART % [g, "face_" + face], "mode": "mul", "col": SKIN_PALE.lerp(SKIN_DARK, float(p.skin))})
	out.append({"tex": ART % [g, "face_%s_iris" % face], "mode": "mul", "col": Color.html(p.eyes.col).lightened(0.15)})
	if robe == "village" or robe_col.is_empty():
		out.append({"tex": ART % [g, "robe_" + robe], "mode": "mul", "col": Color.html(p.robe.get("col", "ffffff")) if robe == "village" else Color.WHITE})
	else:
		out.append({"tex": ART % [g, "robe_" + robe], "mode": "robe", "col": robe_col})
	out.append({"tex": ART % [g, "hair_" + hair], "mode": "hair", "col": hc})
	return out
