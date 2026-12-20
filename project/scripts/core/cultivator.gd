class_name Cultivator
extends RefCounted
## M1a: the player's cultivator (one life). Saved inside the "life" section of a save slot.

var name := "Lin Mo"
var gender := "male"
var origin := "mortal"
var root := {"elements": ["fire"], "purity": 2}
var root_mode := "fate"          # fate (rolled, +fortune) | choice
var fortune := 0                 # hidden luck (+1 for a Fate root)
var difficulty := "cultivator"   # mortal | cultivator | heaven
var death_mode := "choose"       # legacy | restart | choose
var day := 0.0                   # calendar day (Liufang era)
var birth_day := 0.0
var realm := 1                   # 0 mortal, 1 QC, 2 FE, 3 CF, 4 NS
var layer := 1                   # QC 1..15, later realms 0..3 (Early..Peak)
var base := 0.0                  # progress in the current layer
var seed_mult := 1.0             # mortal origin: the black seed's growing multiplier
var art_rate := 1.0              # cultivation manual rate
var array_bonus := 0.0
var dao_heart := 1.0             # stability 0.8..1.2 (karma systems later)
var injury_days := 0.0
var spirit_stones := 0
var items := {}                  # hub items: id -> count
var combat_items := {}           # quick items carried into fights: id -> count
var materials := {}              # beast materials: name -> count (sell at the market; crafting later)
var location := ""               # M1b: where you are on the map (WorldMap.LOCATIONS id)
var caves := {}                  # M1b: loc id -> {qi, kind: own|rent, until}
var form := "sword"              # basic attack form
var manuals: Array = []          # collected arts (combat manuals)
var heaven_attention := 0.0
var alive := true
var cause_of_death := ""
var flags := {}
var log: Array = []              # [day, text]
var stats := {"fights": 0, "wins": 0, "seclusion_days": 0.0, "breakthroughs": 0, "failed_breakthroughs": 0, "tribulations": 0}

func age_years() -> float:
	return (day - birth_day) / Cultivation.DAYS_PER_YEAR

func lifespan() -> float:
	return Cultivation.lifespan(realm)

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
	return Cultivation.combat_element(root)

func add_log(text: String) -> void:
	log.append([day, text])
	if log.size() > 400:
		log.pop_front()

func to_dict() -> Dictionary:
	var d := {}
	for k in ["name", "gender", "origin", "root", "root_mode", "fortune", "difficulty", "death_mode", "day", "birth_day",
			"realm", "layer", "base", "seed_mult", "art_rate", "array_bonus", "dao_heart", "injury_days", "spirit_stones",
			"items", "combat_items", "materials", "location", "caves", "form", "manuals", "heaven_attention", "alive", "cause_of_death", "flags", "log", "stats"]:
		d[k] = get(k)
	return d

static func from_dict(d: Dictionary) -> Cultivator:
	var c := Cultivator.new()
	for k in d:
		if k in c:
			c.set(k, d[k])
	c.realm = int(c.realm)
	c.layer = int(c.layer)
	c.fortune = int(c.fortune)
	c.spirit_stones = int(c.spirit_stones)
	return c

## A new life from the creation screen.
static func create(p_name: String, p_gender: String, p_origin: String, p_root: Dictionary, p_mode: String,
		p_difficulty: String, p_death_mode: String, rng: RandomNumberGenerator) -> Cultivator:
	var c := Cultivator.new()
	c.name = p_name
	c.gender = p_gender
	c.origin = p_origin
	c.root = p_root
	c.root_mode = p_mode
	c.fortune = 1 if p_mode == "fate" else 0
	c.difficulty = p_difficulty
	c.death_mode = p_death_mode
	var start_age := rng.randf_range(15.0, 16.9)
	c.day = 0.0
	c.birth_day = -start_age * Cultivation.DAYS_PER_YEAR
	var o: Dictionary = Cultivation.ORIGINS[p_origin]
	c.spirit_stones = int(o.stones)
	c.items = {"qi_gathering": 2}
	c.combat_items = {"pill_vitality": 3, "pill_qi": 2, "tal_edge": 1}
	c.form = "sword"
	var art := {"form": "sword", "grade": "mortal", "affixes": [], "mastery": 5}
	art["name"] = Arts.manual_name("sword", "mortal", c.element())
	c.manuals = [art]
	c.location = WorldMap.start_location(p_origin)
	c.caves = {c.location: {"qi": WorldMap.START_CAVE_QI, "kind": "own", "until": -1.0}}
	c.add_log("Born %d years before the story begins. %s, %s." % [roundi(start_age), o.name, o.start])
	c.add_log("Spiritual root: %s." % Cultivation.root_name(p_root))
	return c
