class_name Cast
extends RefCounted
## DESIGN/27, 33: where an event plays and who stands in it. Places are put together from the parts in art/scene; the people
## are made from the same parts as everybody. All of it is listed in data/places.json:
##   places: name -> {light: colour on the people, wide, layers: [{p: part, at: [middle, foot], s: size, ...}]} (all keys: PlaceView)
##   scenes: event -> place, where it differs from the event's own `# cg`
##   cast:   event -> people ("event@picture" where a later picture has others, or nobody). A person: g (m, f, o = not the hero's, anything else = either), age, span (lifespan), face, hair [id, colour], eyes, skin, cloth, robe, hue, beard,
##           mark, mark_col; sect + rank ("own" = yours, "here" = the sect of this place); "town" = that villager if there is
##           one here; "bidder" = whoever you shamed at the auction. What is missing is rolled: "as" gives the same person in every life, else it is somebody new each life.

static var _data := {}

static func data() -> Dictionary:
	if _data.is_empty():
		_data = JSON.parse_string(FileAccess.get_file_as_string("res://data/places.json"))
	return _data

## The place of an event: its own entry, else the one its `# cg` names, else the picture of where you are.
static func place(l: Life, event: String, cg: String) -> Dictionary:
	var d := data()
	var nm := String(d.scenes.get(event, cg))
	if d.places.has(nm):
		return d.places[nm]
	return {"path": WorldMap.picture(l.c.location)}

## Everybody who stands in an event, as portrait layers. `cg` "p_<id>" = one of the twelve.
static func people(l: Life, event: String, cg: String) -> Array:
	if event.get_slice("_", 0) in ["soul", "love", "child", "heir", "hua", "ye", "day"]:   # DESIGN/36, 40: the living people of this event
		var out := []
		var ev: Dictionary = l.world.get("soul_ev", {})
		for id in ["id", "other"] if event in ["soul_quarrel", "soul_factions", "love_rival"] else ["id"]:
			var p := Arcs.find(l, String(ev.get(id, "")))
			if p.is_empty() or event in ["soul_funeral", "love_death", "love_far", "child_lost", "heir_funeral"] or Souls.age(p, l.c.day) < 15.0:   # small children are told of, never drawn
				continue
			out.append(Souls.layers(l, p))
		return out
	if cg.begins_with("p_"):
		return [People.layers(l, cg.substr(2))] if People.LOOK.has(cg.substr(2)) else []
	var all: Dictionary = data().cast
	return (all.get("%s@%s" % [event, cg], all.get(event, [])) as Array).map(func(d): return layers(l, event, d))

static func layers(l: Life, event: String, d: Dictionary) -> Array:
	if d.has("bidder"):   # the proud loser of the last sale
		var b := Auction.rival(l)
		return PersonLook.portrait(b.look, Town.age(l, b), Town.LIFESPAN, b.dress)
	if d.has("wish") and Town.has(Wishes.PLACE):   # somebody of the thirty, and whom they quarrel with
		var m := Wishes.mine(l)
		var q := Wishes.person(l, String(m.get("role", "fruiter") if d.wish == "giver" else m.get("other", "fishseller")))
		return PersonLook.portrait(q.look, Town.age(l, q), Town.LIFESPAN, Town.robe(q))
	if d.has("town") and Town.has(l.c.location):
		for p in Town.folk(l, l.c.location):
			if p.role == d.town:
				return PersonLook.portrait(p.look, Town.age(l, p), Town.LIFESPAN, Town.robe(p))
	var sect := String(d.get("sect", ""))
	if sect == "own":
		sect = l.c.sect
	elif sect == "here":
		sect = People.sect_at(l.c.location)
	var p := look(l, event, d)
	var age := maxf(Looks.ADULT_AGE, float(d.age))
	if d.has("hue") or not Looks.sect_robe(sect, String(d.get("rank", ""))):
		if d.has("rank"):
			p.robe.id = Looks.ROBE_OF[d.rank]
		return PersonLook.portrait(p, age, float(d.span), d.get("hue", []))
	return Looks.layers(p, age, float(d.span), sect, String(d.rank))

static func look(l: Life, event: String, d: Dictionary) -> Dictionary:
	var r := RandomNumberGenerator.new()
	r.seed = hash(String(d["as"]) if d.has("as") else "%s|%s|%s" % [event, l.c.name, str(d)])
	var g: String = {"m": "male", "f": "female", "o": "female" if l.c.gender == "male" else "male"}.get(d.g, "male" if r.randf() < 0.5 else "female")
	var p := PersonLook.make(r, g, String(d.get("robe", "village")))
	p.mark = d.get("mark", "")
	p["mark_col"] = d.get("mark_col", "ffffff")
	p.face = d.get("face", p.face)
	p.skin = d.get("skin", p.skin)
	p.eyes.col = d.get("eyes", p.eyes.col)
	p.robe.col = d.get("cloth", p.robe.col)
	if d.has("hair"):
		p.hair = {"id": d.hair[0], "col": d.hair[1]}
	if d.has("beard") or d.has("face"):   # described: only the beard that is named
		p.beard = d.get("beard", "")
	return p

## Faces for the fight that an event starts, by a part of the foe's name: {"Old Liu": layers}.
static func foes(l: Life, encounter: Dictionary) -> Dictionary:
	var out := {}
	var txt := str(encounter)
	for id in People.LIST:
		if txt.contains(String(People.LIST[id].name)):
			out[String(People.LIST[id].name)] = People.layers(l, id)
	var ev := String((l.world.get("pending_event", {}) as Dictionary).get("id", ""))
	for d in data().cast.get(ev, []):
		if d.has("foe"):
			out[String(d.foe)] = layers(l, ev, d)
	return out
