class_name Cultivator
extends RefCounted
## M1a: the player's cultivator (one life). Saved inside the "life" section of a save slot.

var name := "Lin Mo"            # the full name, "Surname Given"
var surname := "Lin"
var given := "Mo"
var gender := "male"
var start := "qingxu"            # M1b.3: a home (Cultivation.HOMES); old saves: qingxu | xuanji | xuesha | wanderer (STARTS)
var sect := "Qingxu Sect"        # "" for the Wanderer
var rank := "servant"            # servant | outer | inner | guest | none (Cultivation.RANKS)
var shown_root := 0              # M1b.3: elements the sect believes your root has; 0 = nothing hidden
var contribution := 0            # M1b.2c 2.3: sect contribution points 贡献点 (Mission Hall)
var root := {"elements": {"fire": 50}, "fused": []}   # M1b.2: element -> purity 1..100 (Talents)
var root_mode := "fate"          # fate (rolled, +5 Fortune) | choice
var physique := {}               # M1b.2: {"id", "stage"} (Talents.PHYSIQUES) or {}
var bone := {}                   # {"id", "stage", "variant"} (Talents.BONES)
var eye := {}                    # {"id", "stage"} (Talents.EYES)
var attrs := {}                  # M1b.2: base attributes (Attributes.LIST); talents and gear add on top
var karma := 0.0                 # −100..+100 (demonic path, 2b)
var impurity := 0.0              # 0..100
var infamy := 0.0                # bounty heat
var doom := {}                   # cursed physique state: erosion, paused_until, halved...
var basic_element := ""          # M1b.2b: the element your basic attack uses ("" = your root's strongest / mutation)
var difficulty := "cultivator"   # mortal | cultivator | heaven
var death_mode := "choose"       # legacy | restart | choose
var day := 0.0                   # calendar day (Liufang era)
var birth_day := 0.0
var realm := 1                   # 0 mortal, 1 QC, 2 FE, 3 CF, 4 NS
var layer := 1                   # QC 1..15, later realms 0..3 (Early..Peak)
var base := 0.0                  # progress in the current layer
var seed_base := 1.0              # the gem's base multiplier for your root tier (Cultivation.SEED_BASE)
var seed_mult := 1.0              # the gem's growing multiplier: starts at seed_base, grows proportionally
var art_rate := 1.0              # cultivation manual rate
var array_bonus := 0.0
## Dao heart factor 0.8..1.4 from the Dao Heart attribute (M1b.2; was a stored 0.8..1.2 value).
var dao_heart: float:
	get:
		return Attributes.dao_factor(attr("dao_heart"))
## Fortune attribute (hidden, shown as a word).
var fortune: float:
	get:
		return attr("fortune")
var _mods_key := ""
var _mods_cache := {}
var injury_days := 0.0
var spirit_stones := 0
var items := {}                  # hub items: id -> count
var combat_items := {}           # quick items carried into fights: id -> count
var materials := {}              # beast materials: name -> count (sell at the market; crafting later)
var location := ""               # M1b: where you are on the map (WorldMap.LOCATIONS id)
var caves := {}                  # M1b: loc id -> {qi, kind: own|rent, until}
var foundation := -1             # M1b.1: foundation grade 0..4 (Cultivation.FOUNDATION), -1 before Foundation
var foundation_score := 0.0
var core := 0                    # DESIGN/39 G: grade of your Golden Core, 9 (Ninth) .. 1 (First), 0 = none (GoldenCore)
var gear := {}                   # M1b.1: owned equipment id -> count
var equipped := {"head": "", "robe": "", "belt": "", "boots": "", "weapon": "", "pendant": "", "ring1": "", "ring2": "", "artifact1": "", "artifact2": "", "flying": ""}
var deviation_day := -100000.0   # last qi deviation (hurts the foundation if recent)
var form := "sword"              # basic attack form
var manuals: Array = []          # collected arts (combat manuals)
var sets: Array = Arts.default_sets()   # the three technique sets (Arts.SLOTS), kept between fights
var set_now := 0
var arts := {}                   # DESIGN/44: {art id: practice}, see ArtBook
var apt := {}                    # aptitude for each weapon, 0..100
var apt_born := {}
var art_now := 0                 # which manual is the basic art
var heaven_attention := 0.0
var alive := true
var cause_of_death := ""
var look := {}                   # L2: your own look (PersonLook, DESIGN/25); read it with person(), change it with set_look()
var flags := {}
var log: Array = []              # [day, text]
var chronicle: Array = []        # M1b.1: milestones only [day, text]
var stats := {"fights": 0, "wins": 0, "seclusion_days": 0.0, "breakthroughs": 0, "failed_breakthroughs": 0, "tribulations": 0}

## The full name, split: the first word is the surname, the rest the given name; a single word is a given name.
func set_name_from(full: String) -> void:
	var parts := full.split(" ", false)
	set_names(String(parts[0]) if parts.size() > 1 else "", " ".join(parts.slice(1) if parts.size() > 1 else parts))

func set_names(p_surname: String, p_given: String) -> void:
	surname = p_surname
	given = p_given
	name = ("%s %s" % [surname, given]).strip_edges()

## How people address you (DESIGN/16): never empty, even with only one of the two names.
func address_surname() -> String:
	return surname if surname != "" else given

func address_given() -> String:
	return given if given != "" else surname

func age_years() -> float:
	return (day - birth_day) / Cultivation.DAYS_PER_YEAR

## Your look. Lives without one (tests, damaged data) get a random one, always the same.
func person() -> Dictionary:
	if look.is_empty() or look.get("gender") != gender:
		var r := RandomNumberGenerator.new()   # its own dice: a look never changes what a life rolls
		r.seed = hash("look|%s|%s" % [name, gender])
		look = PersonLook.make_hero(r, gender, age_years())
	return look

## Changes one part of your look (events, the coming-of-age page). False = refused, see PersonLook.put().
func set_look(part: String, value: Variant) -> bool:
	return PersonLook.put(person(), age_years(), part, value)

func lifespan() -> float:
	var ls := Cultivation.lifespan(realm)
	if realm >= 2 and foundation >= 0:
		ls *= Cultivation.FOUNDATION_LIFE[foundation]
	var m := tmods()
	ls *= 1.0 + float(m.get("life", 0.0)) + Attributes.d(attr("vitality")) * 0.004
	if String(physique.get("id", "")) == "burning_blood":   # cursed: the blood burns life away (less each realm)
		ls *= 1.0 - float(Talents.BURN_LOSS[clampi(realm, 0, 4)]) * (0.5 if doom.get("halved", false) else 1.0)
	return ls

# ---------------------------------------------------------------- M1b.2 talents and attributes
func talent_slots() -> Array:
	return [["physique", physique], ["bone", bone], ["eye", eye]]

## Summed talent mods (cached by ids + stages).
func tmods() -> Dictionary:
	var key := "%s/%s/%s/%s/%s/%s" % [physique.get("id", ""), physique.get("stage", 0), bone.get("id", ""), bone.get("stage", 0), eye.get("id", ""), eye.get("stage", 0)]
	if key != _mods_key:
		_mods_key = key
		_mods_cache = Talents.mods(talent_slots())
	return _mods_cache

func tmod(k: String) -> float:
	return float(tmods().get(k, 0.0))

## Effective attribute: base + talents (+ gear later).
func attr(k: String) -> float:
	var v := float(attrs.get(k, Attributes.AVG))
	var m := tmods()
	v += float(m.get(k, 0.0)) + float(m.get("all_attr", 0.0))
	v += float(Gear.attr_bonus(equipped, k))
	return v

## Raise a base attribute; capped = training/pills (stop at the realm's soft cap), events and talents are not.
func add_attr(k: String, amount: float, capped := false) -> float:
	var before := float(attrs.get(k, Attributes.AVG))
	var after := before + amount
	if capped and amount > 0.0:
		after = minf(after, maxf(before, Attributes.soft_cap(realm)))
	attrs[k] = maxf(0.0, after)
	return float(attrs[k]) - before

func years_left() -> float:
	return lifespan() - age_years()

func declining() -> bool:
	return age_years() >= lifespan() * 0.9

## Death age: the lifespan on the hard modes; Mortal difficulty is soft (decline, death at 125%).
func death_age() -> float:
	return lifespan() * (1.25 if difficulty == "mortal" else 1.0)

func needed() -> float:
	return Cultivation.base_needed(realm, layer)

func bar_full() -> bool:
	return base >= needed()

func label() -> String:
	return Cultivation.realm_label(realm, layer)

func element() -> String:
	if basic_element != "" and Talents.switchable(root, String(physique.get("id", "")) == "chaos_body").has(basic_element):
		return basic_element
	return Talents.combat_element(root)

func add_log(text: String, milestone := false) -> void:
	log.append([day, text])
	if log.size() > 400:
		log.pop_front()
	if milestone:   # M1b.1: the Chronicle keeps only milestones
		chronicle.append([day, text])
		if chronicle.size() > 300:
			chronicle.pop_front()

## Old saves: rebuild the Chronicle from the log's milestone lines.
func rebuild_chronicle() -> void:
	var keys := ["Broke through", "Survived the Heavenly", "Foundation", "Killed", "Held the barricade", "Fought for Willow",
		"Won a cave", "Ate a seven-leaf", "Took a seven-leaf", "Woke the Spirit", "Passed Elder", "Dreamed of the nine",
		"Spent a night", "Shared a fire", "Cut through", "Broke a puppet", "slain", "tribulation", "Born"]
	chronicle.clear()
	for e in log:
		for k in keys:
			if String(e[1]).contains(k):
				chronicle.append([e[0], e[1]])
				break

func to_dict() -> Dictionary:
	var d := {}
	for k in ["name", "surname", "given", "gender", "start", "sect", "rank", "shown_root", "contribution", "root", "root_mode", "fortune", "difficulty", "death_mode", "day", "birth_day",
			"realm", "layer", "base", "seed_base", "seed_mult", "art_rate", "array_bonus", "injury_days", "spirit_stones",
			"physique", "bone", "eye", "attrs", "karma", "impurity", "infamy", "doom", "basic_element",
			"items", "combat_items", "materials", "location", "caves", "foundation", "foundation_score", "core", "gear", "equipped", "deviation_day", "form", "manuals", "sets", "set_now", "art_now", "arts", "apt", "apt_born", "heaven_attention", "alive", "cause_of_death", "look", "flags", "log", "chronicle", "stats"]:
		d[k] = get(k)
	return d

static func from_dict(d: Dictionary) -> Cultivator:
	var c := Cultivator.new()
	for k in d:
		if k in c and not k in ["dao_heart", "fortune", "look"]:   # derived from attributes; the look is checked below
			c.set(k, d[k])
	if not d.has("surname"):   # saves from before surname and given name were kept apart
		c.set_name_from(c.name)
	c.realm = int(c.realm)
	c.layer = int(c.layer)
	for k in Attributes.LIST:
		c.attrs[k] = float(c.attrs.get(k, Attributes.AVG))
	for slot_name in ["physique", "bone", "eye"]:
		var t: Dictionary = c.get(slot_name)
		if t.has("stage"):
			t["stage"] = int(t.stage)
	c.foundation = int(c.foundation)
	c.core = clampi(int(c.core), 0, 9)
	c.shown_root = int(c.shown_root)
	c.sets = Arts.clean_sets(d.get("sets"))
	ArtBook.adopt(c)
	c.set_now = clampi(int(c.set_now), 0, 2)
	c.art_now = int(c.art_now)
	for slot in Gear.SLOTS:
		if not c.equipped.has(slot):
			c.equipped[slot] = ""
	c.equipped.erase("accessory")
	c.spirit_stones = int(c.spirit_stones)
	c.seed_base = float(c.seed_base)
	c.seed_mult = float(c.seed_mult)
	c.look = PersonLook.tidy(d.get("look"), c.gender, c.age_years())
	c.person()
	return c

## The manual of your normal attack, as its place in `manuals`.
func basic_art() -> int:
	if art_now >= 0 and art_now < manuals.size() and String(manuals[art_now].form) == form:
		return art_now
	for i in manuals.size():
		if String(manuals[i].form) == form:
			return i
	return 0

func use_art(i: int) -> void:
	art_now = i
	form = String(manuals[i].form)

## "Wanderer", or the sect and your rank in it.
func standing() -> String:
	return "Wanderer" if sect == "" else "%s · %s" % [sect, Cultivation.rank_name(rank)]

## A new life. p_start is one of Cultivation.HOMES (the creation screen); an old start id (STARTS) builds the
## life an old save holds, for tests.
## talents: optional {"physique", "bone", "eye", "attrs", "look"} from the creation screen; anything missing is rolled.
static func create(p_name: String, p_gender: String, p_start: String, p_root: Dictionary, p_mode: String,
		p_difficulty: String, p_death_mode: String, rng: RandomNumberGenerator, talents := {}) -> Cultivator:
	var c := Cultivator.new()
	var home := Cultivation.HOMES.has(p_start)
	var sd: Dictionary = Cultivation.start_data(p_start)
	c.set_name_from(p_name)
	c.gender = p_gender
	c.start = p_start
	c.sect = "" if home else String(sd.sect)
	c.rank = "none" if home else String(sd.rank)
	c.root = p_root
	c.root_mode = p_mode
	c.seed_base = Cultivation.seed_base_for(p_root)
	c.seed_mult = c.seed_base
	var rolled: Dictionary = Talents.roll_set(rng)
	for k in ["physique", "bone", "eye"]:
		var t: Dictionary = (talents[k] as Dictionary).duplicate() if talents.has(k) else (rolled[k] as Dictionary).duplicate()
		t.erase("hidden")   # M1b.2c: talents are always shown
		c.set(k, t)
	if String(c.bone.get("id", "")) == "supreme_bone" and not c.bone.has("variant"):
		c.bone["variant"] = ["palm", "light", "seal"][rng.randi_range(0, 2)]
	c.attrs = (talents["attrs"] as Dictionary).duplicate() if talents.has("attrs") else Attributes.roll(rng)
	if p_mode == "fate":
		c.attrs["fortune"] = float(c.attrs.get("fortune", Attributes.AVG)) + 5.0   # a Fate root: Heaven's dice favour you
	c.difficulty = p_difficulty
	c.death_mode = p_death_mode
	var start_age := rng.randf_range(15.0, 16.9)
	c.day = 0.0
	c.birth_day = -start_age * Cultivation.DAYS_PER_YEAR
	c.look = PersonLook.tidy(talents.get("look"), p_gender, start_age)
	c.person()
	c.spirit_stones = int(sd.stones)
	c.items = {"qi_gathering": 2}
	c.combat_items = {"pill_vitality": 3, "pill_qi": 2, "tal_edge": 1}
	ArtBook.start(c, talents.get("apt", {}))
	var art := {"form": c.form, "grade": "mortal", "affixes": [], "mastery": 5}
	art["name"] = Arts.manual_name(c.form, "mortal", c.element())
	c.manuals = [art]
	for f in (sd.get("kit", {}) as Dictionary):   # the Xuesha start begins knowing the Blood Devouring Sutra
		c.flags[f] = bool(sd.kit[f])
	c.location = WorldMap.start_location(p_start)
	c.caves = {c.location: {"qi": WorldMap.START_CAVE_QI, "kind": "own", "until": -1.0}}
	c.add_log("Born %d years before the story begins. %s." % [roundi(start_age), ("Home: " + String(sd.name)) if home else String(sd.name)], true)
	c.add_log("Spiritual root: %s." % Talents.root_name(p_root))
	for pair in c.talent_slots():
		if not (pair[1] as Dictionary).is_empty():
			c.add_log("%s: %s." % [Talents.KIND_NAME[pair[0]], Talents.label(pair[0], pair[1])], true)
	if home:   # M1b.3: the day the recruiting elder comes to your door
		c.flags["recruit_day"] = floorf(rng.randf_range(SectExam.RECRUIT_FROM, SectExam.RECRUIT_TO + 1.0))
	return c
