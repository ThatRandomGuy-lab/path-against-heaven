class_name Life
extends RefCounted
## M1a life controller: everything the cave residence does to a cultivator (time, seclusion, breakthroughs,
## fights, items, death, saves). Deterministic given the seed, so the balance bot can simulate whole lives.

static var current: Life = null

var c: Cultivator
var rng := RandomNumberGenerator.new()
var slot := "life1"
## Qi density where you are (M1b): your cave or rented room if you have one here, else the place itself.
var density: float:
	get:
		return density_here()
## M1b world state: event use/cooldowns, director memory, rumours, world events, the peddler, news for the UI.
var world := {"used": {}, "last": {}, "quiet": 0, "rumours": [], "tide": {}, "peddler": {}, "flags": {}, "tick": 0.0, "kinds": []}
var news: Array = []             # world news since the UI last read it (rumours, peddler, world events)
var _fight_fatigue_day := -1000.0
var _fatigue := 0                # consecutive fights within a month: diminishing battle insight

const FIGHTS := {
	# id: [label, combat mode, base share of the current layer, enemy scale vs. you, no_boss]
	# Hunts take a ground: "hunt:<ground>" / "king:<ground>" (CombatWorld.GROUNDS). Beasts keep the ground's level.
	# Human fights (spar, elder) are kept for events, ruins and world events (M1b) and the combat sandbox.
	"hunt": ["Hunt", "map", 0.08, 1.0, true],
	"king": ["Challenge the beast king", "map", 0.25, 1.0, false],
	"event": ["Fight", "encounter", 0.05, 0.85, true],   # M1b: fights started by events ("event:<encounter>")
	"spar": ["Spar with the rival disciple", "duel_rival", 0.12, 1.0, false],
	"elder": ["Life-and-death duel: the rogue elder", "duel_elder", 1.0, 1.0, false],
}
const KILL_BASE := {"cub": 0.2, "wolf": 1.0, "wolf_alpha": 2.5, "boar": 1.3, "ape": 1.6, "serpent": 1.5, "hawk": 1.7,
	"rogue": 3.0, "caster": 3.5, "rival": 14.0, "elder": 30.0,
	"wolf_king": 30.0, "boar_king": 30.0, "ape_king": 32.0, "serpent_queen": 34.0, "hawk_lord": 36.0}
const MONTH := 30.0
## M1b: how dangerous human foes are in each region (hero power at the region's typical realm)
const REGION_POWER := {"qinghe": 0.62, "baishou": 0.6, "wanbao": 0.0, "yunmu": 0.85, "xuezhao": 1.05}
const REGION_BAND := {"qinghe": [1, 8], "baishou": [1, 8], "wanbao": [1, 15], "yunmu": [8, 16], "xuezhao": [14, 19]}

# ---------------------------------------------------------------- creation / saves
static func start_new(cv: Cultivator, seed_val: int, p_slot := "life1") -> Life:
	var l := Life.new()
	l.c = cv
	l.rng.seed = seed_val
	l.slot = p_slot
	current = l
	Craft.sync(l)
	l.autosave("A new life begins.")
	return l

func to_dict() -> Dictionary:
	return {"cultivator": c.to_dict(), "rng_state": str(rng.state), "world": world,
		"fatigue": _fatigue, "fatigue_day": _fight_fatigue_day}

static func from_dict(d: Dictionary, p_slot: String) -> Life:
	var l := Life.new()
	l.c = Cultivator.from_dict(d.get("cultivator", {}))
	l.rng.state = int(String(d.get("rng_state", "1")))
	l._fatigue = int(d.get("fatigue", 0))
	l._fight_fatigue_day = float(d.get("fatigue_day", -1000.0))
	l.slot = p_slot
	var w: Dictionary = d.get("world", {})
	for k in w:
		l.world[k] = w[k]
	# M1a saves: put the cultivator in its start's cave
	if l.c.location == "" or not WorldMap.LOCATIONS.has(l.c.location):
		l.c.location = WorldMap.start_location(l.c.start)
	if l.c.chronicle.is_empty() and not l.c.log.is_empty():
		l.c.rebuild_chronicle()   # saves from before M1b.1
	if l.c.sect != "" and not l.c.flags.has("allowance_from"):
		Allowance.start(l)   # saves from before part D: the allowance counts from the day they are loaded
	if l.c.caves.is_empty():
		l.c.caves = {WorldMap.start_location(l.c.start): {"qi": WorldMap.START_CAVE_QI, "kind": "own", "until": -1.0}}
	Story.adopt(l)   # DESIGN/32
	Souls.in_order(l)
	Craft.sync(l)   # DESIGN/39: the pieces forged in this life
	return l

## Heaven-Defier keeps one ironman save written on every autosave; others autosave to their slot.
func autosave(why := "") -> void:
	var data := {"life": to_dict(), "world": {"day": c.day}, "characters": [c.to_dict()]}
	SaveSystem.save(slot, data)

## DESIGN/38 §5: the whole life as a file, for finding bugs. The last five are kept.
const SNAPS := "user://snapshots"
func snapshot() -> String:
	if slot.begins_with("test") or slot in ["", "prof", "shots"]:
		return ""
	DirAccess.make_dir_recursive_absolute(SNAPS)
	var path := "%s/%s_%06d.json" % [SNAPS, slot, floori(c.day)]
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return ""
	f.store_string(JSON.stringify({"life": to_dict(), "world": {"day": c.day}, "characters": [c.to_dict()]}, "", false))
	f.close()
	var old := Array(DirAccess.get_files_at(SNAPS)).filter(func(x): return String(x).begins_with(slot + "_"))
	old.sort()
	for x in old.slice(0, maxi(0, old.size() - 5)):
		DirAccess.remove_absolute("%s/%s" % [SNAPS, x])
	return ProjectSettings.globalize_path(path)

static func load_life(p_slot: String) -> Life:
	var d := SaveSystem.load_slot(p_slot)
	if d.is_empty() or not d.has("life") or (d["life"] as Dictionary).is_empty() or d["life"].has("incompatible"):
		return null
	var l := from_dict(d["life"], p_slot)
	current = l
	return l

static func list_lives() -> Array:
	var out := []
	for s in ["life1", "life2", "life3"]:
		var d := SaveSystem.load_slot(s)
		if d.has("life") and not (d["life"] as Dictionary).is_empty():
			var cv: Dictionary = d["life"].get("cultivator", {})
			out.append({"slot": s, "name": cv.get("name", "?"), "alive": cv.get("alive", true), "incompatible": d["life"].has("incompatible"),
				"realm": Cultivation.realm_label(int(cv.get("realm", 1)), int(cv.get("layer", 1))),
				"age": (float(cv.get("day", 0.0)) - float(cv.get("birth_day", 0.0))) / Cultivation.DAYS_PER_YEAR})
	return out

## DESIGN/25: the page that opens the last body sliders waits for a quiet moment in a cave or room of your own after
## your 18th birthday, and comes once.
func coming_of_age() -> bool:
	var home := cave_here()   # a Quiet Room rented where you have your own place is still home
	return c.alive and Looks.adult(c.age_years()) and not c.flags.get("came_of_age", false) and (home.get("kind", "") == "own" or home.has("own_qi"))

# ---------------------------------------------------------------- calendar
static func date_text(day: float) -> String:
	var y := int(floor(day / Cultivation.DAYS_PER_YEAR)) + 1
	var rem := fposmod(day, Cultivation.DAYS_PER_YEAR)
	var m := int(rem / MONTH)
	var seasons := ["Early Spring", "Spring", "Late Spring", "Early Summer", "Summer", "Late Summer",
		"Early Autumn", "Autumn", "Late Autumn", "Early Winter", "Winter", "Late Winter"]
	return "Liufang Year %d, %s, day %d" % [y, seasons[m], int(fposmod(rem, MONTH)) + 1]

## Spend time outside seclusion (fights, rest, travel). Returns false if the cultivator died of old age.
## Passive cultivation: 40% at a cave or room you hold here, 20% anywhere else (on the road, in towns).
func pass_time(days: float, passive := true, rate := -1.0) -> bool:
	if passive and c.alive:
		var r := rate if rate >= 0.0 else (Cultivation.PASSIVE_RATE if not cave_here().is_empty() else Cultivation.ROAD_RATE)
		var g := Cultivation.gain_per_day(c, density, place_mult()) * r * days
		c.base = minf(c.base + g, c.needed() * 1.5)
		last_passive += g
	c.day += days
	world.erase("shut")   # you have been outside: the heart wakes up
	c.injury_days = maxf(0.0, c.injury_days - days * Story.heal_rate(self))
	_world_time(days)
	return _check_old_age()

# ---------------------------------------------------------------- M1b: places, caves, markets, world tick
func here() -> Dictionary:
	return WorldMap.loc(c.location)

## The cave or rented room you hold at your current location ({} if none, or the rent ran out).
func cave_here() -> Dictionary:
	var cv: Dictionary = c.caves.get(c.location, {})
	if cv.is_empty():
		return {}
	if String(cv.get("kind", "own")) == "rent" and c.day > float(cv.get("until", 0.0)):
		return {"qi": float(cv.own_qi), "kind": "own", "until": -1.0} if cv.has("own_qi") else {}
	if c.day < float(cv.get("ruined_until", -1.0)):   # M1b.2c 2.5: burned in a Xuesha raid, being rebuilt
		return {}
	return cv

## DESIGN/34 §5: after three years in a row behind a closed door the heart grows dull, down to 60%.
func dull() -> float:
	return clampf(1.0 - 0.1 * (float(world.get("shut", 0.0)) / Cultivation.DAYS_PER_YEAR - 3.0), 0.6, 1.0)

func density_here() -> float:
	return _density_here() * (Story.world_qi(self) if c != null else 1.0)

func _density_here() -> float:
	if c == null:
		return 1.0
	var cv := cave_here()
	if not cv.is_empty():
		return float(cv.get("qi", 1.0))
	var q := float(here().get("qi", 1.0))
	if c.location == "spirit_spring" and spring_flowing():
		q = 2.0
	return q

func spring_flowing() -> bool:
	return c.day < float(world.flags.get("spring_until", -1.0))

## Seclusion outside a cave or room: same speed, but interruptions ×3.
func open_air() -> bool:
	return cave_here().is_empty()

## What your own dwelling at a place is called: a hut, the room you started in, or a cave.
func dwelling(loc: String) -> String:
	if loc == "qinghe_outskirts":
		return "hut"
	return "room" if Cultivation.HOMES.has(c.start) and loc == WorldMap.start_location(c.start) else "cave"

func rent_room(months: int) -> bool:
	var cost := WorldMap.ROOM_RENT * months
	if c.location != "wanbao_city" or c.spirit_stones < cost:
		return false
	c.spirit_stones -= cost
	var cv: Dictionary = c.caves.get("wanbao_city", {})
	var start := maxf(c.day, float(cv.get("until", c.day))) if String(cv.get("kind", "")) == "rent" else c.day
	var room := {"qi": WorldMap.ROOM_QI, "kind": "rent", "until": start + 30.0 * months}
	# M1b.3: a Wanbao home keeps its own small room for when the rent runs out
	var own_qi := float(cv.get("qi", 0.0)) if String(cv.get("kind", "")) == "own" else float(cv.get("own_qi", 0.0))
	if own_qi > 0.0:
		room["own_qi"] = own_qi
	c.caves["wanbao_city"] = room
	c.add_log("Rented a Quiet Room in Wanbao City for %d month%s." % [months, "" if months == 1 else "s"])
	return true

## Travel one road leg (the map screen walks the route leg by leg so events can fire between them).
func travel_leg(to: String) -> bool:
	var days := 0
	for e in WorldMap.neighbors(c.location):
		if e[0] == to:
			days = int(e[1])
	if days <= 0:
		return false
	var alive_after := pass_time(float(days) * travel_mult(), true, Cultivation.ROAD_RATE)
	c.location = to
	Party.follow(self)
	return alive_after

## M1b.1: travel days are multiplied by your best flying treasure (×1 on foot).
func travel_mult() -> float:
	return float(Gear.totals(c.equipped).travel)

# ---------------------------------------------------------------- M1b.1: equipment
## M1b.2b: equip into a given slot, or the first free slot that fits (rings and artifacts have two).
func equip(id: String, slot := "") -> bool:
	if Gear.item(id).is_empty():
		return false
	var owned := int(c.gear.get(id, 0))
	var worn := c.equipped.values().count(id)
	var fits := Gear.slots_for(id).filter(func(s): return slot_open(s))
	if fits.is_empty():
		return false
	if slot == "":
		var free := fits.filter(func(s): return String(c.equipped.get(s, "")) == "")
		slot = String(free[0]) if not free.is_empty() else String(fits[0])
	if not fits.has(slot):
		return false
	if String(c.equipped.get(slot, "")) != id and worn >= owned:
		# all your copies are worn elsewhere: move one here
		for s in c.equipped:
			if String(c.equipped[s]) == id:
				c.equipped[s] = ""
				break
	if owned <= 0:
		return false
	c.equipped[slot] = id
	return true

func unequip(slot: String) -> void:
	c.equipped[slot] = ""

## The second artifact slot opens at Foundation with Divine Sense 40.
func slot_open(slot: String) -> bool:
	if slot == "artifact2":
		return c.realm >= 2 and c.attr("divine_sense") >= Gear.ARTIFACT2_DS
	return true

func gear_price(id: String, store: String) -> int:
	var mk: Dictionary = WorldMap.MARKETS.get(store, {})
	if not (mk.get("gear", []) as Array).has(id):
		return 0
	return int(round(int(Gear.item(id).price) * float(mk.get("buy", 1.0)) * charm_mult() * Prices.mult(self, id, store) * CityLaw.markup(self, store) * Wishes.discount(self, store)))

func buy_gear(id: String, store: String) -> bool:
	var p := gear_price(id, store)
	if p <= 0 or c.spirit_stones < p:
		return false
	c.spirit_stones -= p
	c.gear[id] = int(c.gear.get(id, 0)) + 1
	if Gear.slots_for(id).any(func(s): return slot_open(s) and String(c.equipped.get(s, "")) == ""):
		equip(id)
	return true

func gear_value(id: String, store: String) -> int:
	return int(round(int(Gear.item(id).price) * 0.4 * float(WorldMap.MARKETS[store].get("sell", 1.0)) * charm_mult(true) * Prices.mult(self, id, store)))

## Markets buy gear you are not wearing at 40% of its price.
func sell_gear(id: String, store: String) -> int:
	var spare := int(c.gear.get(id, 0)) - c.equipped.values().count(id)
	if spare <= 0 or not WorldMap.MARKETS.has(store) or store == "peddler":
		return 0
	var got := gear_value(id, store)
	c.gear[id] = int(c.gear[id]) - 1
	if int(c.gear[id]) <= 0:
		c.gear.erase(id)
	c.spirit_stones += got
	return got

func market_here() -> String:
	return String(here().get("services", {}).get("market", ""))

func sect_store_here() -> bool:
	return has_sect_store() and String(here().get("services", {}).get("sect", "")) == c.sect

func peddler_here() -> bool:
	return c.location == WorldMap.start_location(c.start) and c.day < float(world.peddler.get("until", -1.0))

## World clock: rumours, world events and the peddler advance month by month.
func _world_time(days: float) -> void:
	world.tick = float(world.tick) + days
	while float(world.tick) >= MONTH:
		world.tick = float(world.tick) - MONTH
		_world_month()
	MissionHall.tick(self)   # M1b.2c 2.3: missions past their deadline fail

func _world_month() -> void:
	if world.has("alone"):   # DESIGN/40: between two heroes nobody of yours is there
		World.month(self)
		Souls.month(self)
		return
	# the travelling peddler visits your starting cave every 2–4 months, for 5 days
	var pd: Dictionary = world.peddler
	if not pd.has("next"):
		pd["next"] = c.day + rng.randf_range(60.0, 120.0)
	if c.day >= float(pd.next):
		pd["until"] = c.day + 5.0
		pd["next"] = c.day + rng.randf_range(60.0, 120.0)
		news.append("A travelling peddler has set up his cart at your cave for a few days.")
	world.peddler = pd
	world["quiet"] = int(world.get("quiet", 0)) + 1   # months without an event (the director's drought fix)
	World.month(self)
	SectExam.month(self)   # M1b.2c 2.6
	_doom_month()
	_talent_month()
	Demonic.month(self)
	People.month(self)   # M1b.3 E
	Story.month(self)   # DESIGN/32
	Souls.month(self)   # DESIGN/34: everybody else lives on

# ---------------------------------------------------------------- M1b.2b: root and talent functions (DESIGN/14 §4)
## Seclusion speed from the place's element: in your root ×(1 + 0.3 × purity), overcoming your main element ×0.85.
func place_mult() -> float:
	var els := WorldMap.place_elements(c.location)
	if els.is_empty():
		return 1.0
	var pid := String(c.physique.get("id", ""))
	var best := 0.0
	for e in els:
		best = maxf(best, Talents.purity_of(c.root, String(e)))
	if pid == "chaos_body":
		best = maxf(best, 60.0)   # every place counts as your element
	if els.has("blood") and Demonic.knows(c, "sutra_blood"):
		best = maxf(best, 40.0)   # M1b.2c 1.8: the Sutra drinks blood qi, so Blood places suit its cultivators (×1.12)
	var m := 1.0 + 0.3 * best / 100.0 if best > 0.0 else 1.0
	var main := String(Talents.best(c.root)[0])
	if best <= 0.0 and Talents.OVERCOMES.get(String(els[0]), "") == main:
		m = 0.85
	# talents that love certain places
	var likes := {"nine_yang": ["fire"], "nine_yin": ["water", "ice"], "severed_yin": ["water", "ice"], "burning_blood": ["fire"],
		"calamity_poison": ["poison"], "thunder_body": ["lightning"]}
	for e in els:
		if String(e) in likes.get(pid, []):
			m *= 1.5 if pid == "calamity_poison" else 1.3
			break
	if String(c.eye.get("id", "")) == "sun_moon" and (els.has("fire") or els.has("water")):
		m *= 1.2
	return m

## Base per day of seclusion here (with place affinity).
func speed_here() -> float:
	return Cultivation.gain_per_day(c, density, place_mult()) * (1.25 if c.tmod("qi_vortex") > 0.0 else 1.0)

## Ancient Emperor Physique: lesser human ambushers may surrender before the fight. Returns result lines or [].
func emperor_surrender(enc: String) -> Array:
	if String(c.physique.get("id", "")) != "emperor" or not enc in ["rogue_toll", "bandits", "thief"]:
		return []
	if rng.randf() > (0.6 if int(c.physique.get("stage", 0)) >= 1 else 0.4):
		return []
	var stones := rng.randi_range(20, 60) * (1 + c.realm)
	c.spirit_stones += stones
	c.add_log("Under the pressure of your Emperor Physique, the ambushers knelt and gave up their pouch (%d spirit stones)." % stones)
	return ["The pressure of your bloodline falls on them like a mountain. Before a single blow is struck, they kneel in the dust and empty their pouches: +%d spirit stones." % stones]

## M1b.2c 2.7: Tyrant Body ("tyrant", Body 22) or Fiend Eye ("fiend", Divine Sense 22) intimidation.
## Below the attribute it is a coin flip; a failure makes the next event fight 25% harder.
const INTIMIDATE_AT := 22.0
const ANGRY_SCALE := 1.25

func intimidate(kind: String) -> bool:
	var tyrant := kind == "tyrant"
	if tyrant and String(c.physique.get("id", "")) != "tyrant":
		return false
	if not tyrant and String(c.eye.get("id", "")) != "fiend_eye":
		return false
	var v := c.attr("body" if tyrant else "divine_sense")
	var ok := v >= INTIMIDATE_AT or rng.randf() < 0.5
	if ok:
		if not tyrant:
			Demonic.add_infamy(self, 1.0)
		c.add_log("Faced down an ambush with your %s." % ("Tyrant Body" if tyrant else "Fiend Eye"))
	else:
		world["angry_foes"] = ANGRY_SCALE
	return ok

## M1b.2c 2.7: True Dragon Bone: a beast king may yield before you (35%, 50% awakened; once a year per king).
const DRAGON_YIELD := [0.35, 0.5]
const YIELD_COOLDOWN := 360.0

func dragon_yields(ground: String) -> bool:
	if String(c.bone.get("id", "")) != "dragon_bone" or not king_alive(ground):
		return false
	if c.day - float(c.flags.get("king_yield_" + ground, -1e9)) < YIELD_COOLDOWN:
		return false
	return rng.randf() < float(DRAGON_YIELD[1 if int(c.bone.get("stage", 0)) >= 1 else 0])

## Take the yielding king's core and leave: half its stones, a core, half its materials; it lives on.
func dragon_accept(ground: String) -> String:
	var kid := String(CombatWorld.GROUNDS[ground].king)
	var dr: Dictionary = CombatWorld.BEAST_DROPS.get(kid, {})
	c.flags["king_yield_" + ground] = c.day
	var stones := int(dr.get("stones", 0)) / 2 + 20
	c.spirit_stones += stones
	var mat: Array = dr.get("mat", [])
	var n := 0
	if not mat.is_empty():
		n = maxi(1, int(mat[2]) / 2)
		c.materials[String(mat[0])] = int(c.materials.get(String(mat[0]), 0)) + n
	var kn := String(CombatWorld.ENEMIES[kid].name)
	c.add_log("The %s yielded before your True Dragon Bone and gave up its core." % kn, true)
	return "The %s lowers its great head until its jaw touches the earth, and coughs up its core at your feet. +%d spirit stones%s. Then it goes back into its lair, and it will not forget you." % [kn, stones, (", %s ×%d" % [mat[0], n]) if n > 0 else ""]

## Spirit-Seeing Eye: collect the month's hidden spot if you stand on it.
func collect_hidden_spot() -> String:
	var hs: Dictionary = world.get("hidden_spot", {})
	if hs.is_empty() or String(hs.get("loc", "")) != c.location or c.day > float(hs.get("until", 0.0)):
		return ""
	world.erase("hidden_spot")
	var r := rng.randi_range(0, 2)
	var msg := ""
	match r:
		0:
			var st := rng.randi_range(60, 160)
			c.spirit_stones += st
			msg = "Your Spirit-Seeing Eye follows a thread of Qi to a cache under a stone: %d spirit stones." % st
		1:
			c.items["qi_gathering"] = int(c.items.get("qi_gathering", 0)) + 2
			msg = "Your Spirit-Seeing Eye finds a ring of spirit grass: two Qi Gathering Pills' worth."
		2:
			c.items["enlightenment_tea"] = int(c.items.get("enlightenment_tea", 0)) + 1
			msg = "Your Spirit-Seeing Eye finds an old tea bush on a ledge that nobody has ever climbed: Enlightenment Tea."
	c.add_log(msg)
	return msg

# ---------------------------------------------------------------- M1b.2: talents, curses, training
## Attribute growth on a minor breakthrough: +1 to two attributes (leaning on your art's form) and +0.5 Life Force.
func grow_minor() -> String:
	var pool := ["comprehension", "body", "divine_sense", "dao_heart", "soul", "qi_control", "body" if c.form in ["sword", "saber", "spear", "fist", "palm"] else "qi_control"]
	var got := []
	for i in 2:
		var k: String = pool[rng.randi_range(0, pool.size() - 1)]
		c.add_attr(k, 1.0)
		got.append("%s +1" % Attributes.NAME[k])
	c.add_attr("vitality", 0.5)
	return "Your body and spirit grow: " + ", ".join(got) + ", Life Force +0.5."

## Foundation: Body +6, Soul +6, Divine Sense +10 (it fully opens), +3 to the rest; talents awaken.
func grow_major() -> Array:
	var lines := []
	for k in Attributes.LIST:
		c.add_attr(k, GoldenCore.GROWTH.get(k, GoldenCore.GROWTH_REST))
	lines.append("%s remakes you: %s.%s" % [["Foundation", "The Golden Core", "The Nascent Soul"][clampi(c.realm - 2, 0, 2)], GoldenCore.growth_text(), " Your Divine Sense fully opens." if c.realm <= 2 else ""])
	match String(c.physique.get("id", "")):
		"severed_yin":
			lines.append("The yin cold retreats before your new strength: your meridians will hold until about age %d." % roundi(Talents.yin_deadline(c.realm)))
		"calamity_poison":
			c.doom["erosion"] = float(c.doom.get("erosion", 0.0)) * 0.5
			lines.append("Your new strength burns away half the poison in you, and it gnaws more slowly now.")
	lines.append_array(awaken())
	if String(c.physique.get("id", "")) == "heaven_envied":
		lines.append(master_curse("You lived through Heaven's jealousy. The flaw in your body closes; what is left defies Heaven."))
	return lines

## Raise physique, bone and eye to the stage your realm allows (M1b.2c: talents are always shown, nothing hidden).
func awaken() -> Array:
	var lines := []
	var st := Talents.stage_for_realm(c.realm)
	for pair in c.talent_slots():
		var t: Dictionary = pair[1]
		if t.is_empty() or String(t.get("id", "")) == "":
			continue
		var d := Talents.data(pair[0], String(t.id))
		if int(t.get("stage", 0)) < st:
			t["stage"] = st
			var sk := Arts.tech(String(d.get("skill", "")))
			lines.append("Your %s reaches %s%s." % [d.name, Talents.STAGES[st], (": %s unlocked (%s)" % [sk.get("name", "?"), {"physique": "V", "bone": "B", "eye": "N"}[pair[0]]]) if st == 1 and not sk.is_empty() else ""])
			c.add_log("%s: %s." % [d.name, Talents.STAGES[st]], true)
	c._mods_key = ""
	return lines

## Cure and master a cursed physique: it becomes its legendary mastered form.
func master_curse(text: String) -> String:
	var id := String(c.physique.get("id", ""))
	var d := Talents.data("physique", id)
	if d.get("tier", "") != "cursed":
		return ""
	var to := String(d.mastered)
	c.physique = {"id": to, "stage": int(c.physique.get("stage", 0))}
	c.doom = {}
	c._mods_key = ""
	c.add_log("Mastered the %s: it becomes the %s." % [d.name, Talents.data("physique", to).name], true)
	return text + " (%s → %s)" % [d.name, Talents.data("physique", to).name]

## Monthly world functions of talents: Kirin Bone luck, Spirit-Seeing Eye hidden spots.
func _talent_month() -> void:
	if not c.alive:
		return
	if String(c.bone.get("id", "")) == "kirin" and rng.randf() < 1.0 / 12.0:
		var st := rng.randi_range(80, 200)
		c.spirit_stones += st
		news.append("The luck of the Qilin is with you. A grateful merchant, a lost purse and the gift of a hermit bring you %d spirit stones." % st)
		c.add_log("A fortunate encounter (Qilin Bone): +%d spirit stones." % st)
	if String(c.eye.get("id", "")) == "spirit_eye" and not world.has("hidden_spot"):
		var near := WorldMap.neighbors(c.location).map(func(e): return String(e[0])).filter(func(id): return WorldMap.LOCATIONS.has(id))
		near.append(c.location)
		var at := String(near[rng.randi_range(0, near.size() - 1)])
		world["hidden_spot"] = {"loc": at, "until": c.day + 60.0}
		news.append("Your Spirit-Seeing Eye catches a glint of hidden Qi near %s. It will fade in two months." % WorldMap.loc(at).name)

## Monthly doom of a cursed physique.
func _doom_month() -> void:
	var id := String(c.physique.get("id", ""))
	if not c.alive or id == "" or Talents.data("physique", id).get("tier", "") != "cursed":
		return
	match id:
		"severed_yin":
			var left := Talents.yin_deadline(c.realm) - c.age_years()
			if left <= 0.0:
				_doom_strike("Severed Yin Meridians: the yin cold reached your heart")
			elif left < 3.0 and not c.doom.get("warned_%d" % int(left), false):
				c.doom["warned_%d" % int(left)] = true
				news.append("Frost forms on your skin at night. The Severed Yin Meridians give you about %d more year%s. Rumour says a Sun-Flame Fruit can burn the cold away." % [ceili(left), "" if ceili(left) == 1 else "s"])
		"calamity_poison":
			if c.day >= float(c.doom.get("paused_until", -1.0)):
				c.doom["erosion"] = float(c.doom.get("erosion", 0.0)) + 0.02 / pow(2.0, maxf(0.0, c.realm - 1)) / 12.0
			if float(c.doom.get("erosion", 0.0)) >= 1.0:
				_doom_strike("the Calamity Poison Body: the poison ate you from within")

func _doom_strike(cause: String) -> void:
	if c.difficulty == "mortal":
		# Mortal difficulty: the doom cripples instead of killing (the physique is lost)
		c.add_log("The curse breaks your body instead of ending you: the %s is gone." % Talents.data("physique", String(c.physique.id)).name, true)
		c.physique = {}
		c.doom = {}
		c._mods_key = ""
		c.injury_days = maxf(c.injury_days, 180.0)
		news.append("The curse breaks over you. You live, crippled for half a year, your cursed physique burned away.")
		return
	die(cause)

## Training actions (hub "Train"): spend days to raise attributes; passive cultivation runs at the road rate.
const TRAINING := {
	"body": {"name": "Body Tempering", "attrs": {"body": 1.0}, "desc": "Body (Vitality, physical damage, defence). Tempering Bath Herbs double it; 10% chance of a minor injury per month."},
	"sense": {"name": "Divine-Sense Meditation", "attrs": {"divine_sense": 0.7, "soul": 0.5}, "desc": "Divine Sense and Soul."},
	"dao": {"name": "Dao Contemplation", "attrs": {"comprehension": 0.6, "dao_heart": 0.6}, "desc": "Comprehension and Dao Heart. Better at sects, quiet rooms and the Spirit Spring (Qi ≥ 1.2); purges a little impurity."},
	"qi": {"name": "Qi Circulation", "attrs": {"qi_control": 1.0}, "desc": "Qi Control (technique cost, Qi regeneration, crit)."},
}
func train(kind: String, months: int) -> Dictionary:
	var t: Dictionary = TRAINING[kind]
	var gains := {}
	var injured := false
	var place := 1.5 if kind == "dao" and (density >= 1.2 or String(here().get("kind", "")) == "sect") else 1.0
	var comp := 1.0 + 0.01 * Attributes.d(c.attr("comprehension"))
	for i in months:
		var herb := 1.0
		if kind == "body" and int(c.items.get("tempering_herbs", 0)) > 0:
			c.items["tempering_herbs"] = int(c.items.tempering_herbs) - 1
			herb = 2.0
		for k in t.attrs:
			var g := c.add_attr(k, float(t.attrs[k]) * herb * place * comp, true)
			gains[k] = float(gains.get(k, 0.0)) + g
		if kind == "dao" and c.impurity > 0.0:
			c.impurity = maxf(0.0, c.impurity - 1.0 * (1.0 + c.tmod("purge")))
		if kind == "body" and rng.randf() < 0.1:
			injured = true
			c.injury_days = maxf(c.injury_days, 15.0)
		if not pass_time(MONTH, true, Cultivation.ROAD_RATE):
			break
		if SectExam.recruit_due(self) != "":   # M1b.3: someone is at the door
			months = i + 1
			break
	var parts := []
	for k in gains:
		parts.append("%s +%.1f" % [Attributes.NAME[k], float(gains[k])])
	var capped := gains.values().all(func(v): return float(v) < 0.05)
	var text := "%s, %d month%s: %s." % [t.name, months, "" if months == 1 else "s", ", ".join(parts) if not capped else "nothing more to gain at this realm (training cap %d)" % roundi(Attributes.soft_cap(c.realm))]
	if injured:
		text += " You pushed too hard: a minor injury (15 days)."
	c.add_log(text)
	autosave()
	return {"text": text, "gains": gains}

func add_rumour(text: String) -> void:
	world.rumours.append([c.day, text])
	if world.rumours.size() > 60:
		world.rumours.pop_front()
	news.append("Rumour: " + text)

## M1b.1 tavern: a drink (3 stones) buys 1–2 rumours you have not heard lately, drawn from the world's state.
## `most` > 0 = that many (the Moon-Viewing Pavilion).
func tavern_rumours(most := 0) -> Array:
	var pool := []
	var tide := String(world.tide.get("stage", ""))
	if tide == "rumour":
		pool.append("The hunters swear that the beasts of Baishou are gathering. Soon there will be blood on the Qinghe border.")
	elif tide == "active":
		pool.append("The beast tide has reached the Qinghe border. The hunters there are growing rich with cores, and Willow Ferry is begging every cultivator for help.")
	else:
		pool.append("The old hunters say that a beast tide comes out of Baishou every few years. It has been quiet for a while now, and that frightens them.")
	if spring_flowing():
		pool.append("The hidden Spirit Spring in Baishou is flowing with Qi right now. Whoever wants to cultivate there must hurry.")
	else:
		pool.append("The huntress Ma Ju at the Hunters' Camp knows how to wake the Spirit Spring. But she does not tell it for nothing.")
	for g in ["baishou", "hills", "ravine", "marsh", "cliffs"]:
		var gd: Dictionary = CombatWorld.GROUNDS[g]
		var kn: String = CombatWorld.ENEMIES[gd.king].name
		if king_alive(g):
			pool.append("The %s still rules %s. Of all those who hunted it this season, nobody has come home without wounds." % [kn, gd.name])
		else:
			pool.append("Somebody has slain the %s! But within a year a new king will rule %s." % [kn, gd.name])
	pool.append_array([
		"The Grand Market of Wanbao pays a quarter more for beast materials than any other market.",
		"In Cloudmist and Wanbao one can buy a Wind-Riding Sword. A cultivator who can fly needs only half the time for every journey.",
		"In Wanbao a Foundation-Mending Pill lies behind glass, with four guards beside it. They say that it costs as much as a small sect.",
		"A caravan guard swears that the old shrine north-west of Qinghe City glows at night. He did not dare to go closer.",
		"Somewhere in the Yunmu Mountains an old cave abode has collapsed. Two treasure hunters went in, and neither of them came out again.",
		"The Xuesha Sect is buying whole carts of medicine. The old people are afraid, for that has never been a good sign.",
		"An old cultivator says that a Foundation becomes stronger if your dantian is filled to overflowing. So be patient before the tribulation.",
		"Many cultivators are killed by their own heart demon. Heart-Calming Incense makes it weaker, and one can buy it in the Treasure Pavilions and in Wanbao.",
	])
	var recent := {}
	for r in world.rumours:
		if c.day - float(r[0]) < 90.0:
			recent[String(r[1])] = true
	var fresh := pool.filter(func(t): return not recent.has(t))
	var out := []
	var n := most if most > 0 else 1 + (1 if rng.randf() < 0.5 else 0)
	for t in (Prices.tips(self) if c.location in ["qinghe_city", "willow_ferry"] else []):   # DESIGN/28 b: listening pays
		if not recent.has(t) and out.size() < n:
			out.append(t)
			world.rumours.append([c.day, t])
	for i in mini(n - out.size(), fresh.size()):
		var k := rng.randi_range(0, fresh.size() - 1)
		out.append(fresh[k])
		world.rumours.append([c.day, fresh[k]])
		fresh.remove_at(k)
	return out

func take_news() -> Array:
	var n := news.duplicate()
	news.clear()
	return n

var last_passive := 0.0   # passive base gained since the UI last read it

func take_passive() -> float:
	var g := last_passive
	last_passive = 0.0
	return g

## M1b.2c: your sect has a store for you when you belong to one and are not a servant disciple.
func has_sect_store() -> bool:
	return c.sect != "" and c.rank != "servant"

## Price at a store: "sect" (disciple prices) or a market id from WorldMap.MARKETS ("market" = a plain town market).
func price(id: String, store: String) -> int:
	var mk: Dictionary = WorldMap.MARKETS.get(store, {})
	if store != "sect" and not mk.is_empty() and not (mk.stock as Array).has(id):
		return 0
	var mult := float(mk.get("buy", 1.0))
	mult *= Prices.mult(self, id, store) * CityLaw.markup(self, store) * Wishes.discount(self, store)   # DESIGN/28 b: raid, tide, harvest, river; d: your name; e: your friends
	if Cultivation.QUICK_PRICES.has(id):
		return int(round(Cultivation.QUICK_PRICES[id] * (1.0 if store == "sect" else 1.2 * mult)))
	var it: Dictionary = Cultivation.HUB_ITEMS.get(id, {})
	var mk_k := 0.8 if String(c.physique.get("id", "")) == "medicine_king" else 1.0   # Medicine King: pill sense
	if store == "sect" and c.karma < -40.0 and c.sect != "Xuesha Sect":
		return 0   # M1b.2b: a righteous sect will not sell to the wicked; M1b.2c: keyed on your sect
	if store == "sect" and id in ["blood_sutra", "graft_canon", "lamp_scroll", "soul_lamp", "marrow_pill"] and c.sect != "Xuesha Sect":
		return 0   # demonic wares: only the Xuesha store (and the dark market)
	if store == "sect":
		return int(round(int(it.get("cost", 0)) * charm_mult() * mk_k))
	return int(round(int(it.get("market", 0)) * mult * charm_mult() * mk_k))

## M1b.2 Charm: buy prices −0.3% per point above 15 (cap ±20%); sell prices the other way.
func charm_mult(selling := false) -> float:
	var k := clampf(0.003 * Attributes.d(c.attr("charm")), -0.2, 0.2)
	return 1.0 + k if selling else 1.0 - k

func _check_old_age() -> bool:
	if c.age_years() >= c.death_age():
		die("old age: your lifespan ran out at %d" % roundi(c.age_years()))
		return false
	return true

# ---------------------------------------------------------------- seclusion
## Advance a seclusion by up to `days`. Stops early for: bar full (breakthrough ready), an interrupting event,
## death. Returns {days, gained, events: [text], stop: "" | "ready" | "peak" | "event" | "death", event_id}.
func seclude_step(days: float) -> Dictionary:
	var out := {"days": 0.0, "gained": 0.0, "events": [], "stop": "", "event_id": ""}
	var left := days
	var was_full := c.bar_full()   # only the moment the bar fills stops a seclusion
	while left > 0.0001:
		var step := minf(left, MONTH)
		# M1b.3: a stay at home breaks off on the day the recruiting elder arrives
		var knock := SectExam.recruit_day(self)
		if knock > c.day:
			step = minf(step, knock - c.day)
		# gain for this slice (injury may end inside it; close enough at month resolution)
		var g := Cultivation.gain_per_day(c, density, place_mult()) * dull() * step * (1.25 if c.tmod("qi_vortex") > 0.0 else 1.0)   # Immortal Physique: qi vortex
		var cap := c.needed() * 1.5
		c.base = minf(c.base + g, cap)
		out.gained += g
		c.day += step
		c.injury_days = maxf(0.0, c.injury_days - step * Story.heal_rate(self))
		c.stats.seclusion_days += step
		world["shut"] = float(world.get("shut", 0.0)) + step
		_world_time(step)
		out.days += step
		left -= step
		if not _check_old_age():
			out.stop = "death"
			return out
		if knock >= 0.0 and c.day - step < knock - 0.001 and SectExam.recruit_due(self) != "":
			out.stop = "recruit"
			return out
		if step >= MONTH - 0.001 or left <= 0.0001:
			var ev := _seclusion_event(step / MONTH)
			if ev.id != "":
				out.events.append(ev.text)
				if ev.stop:
					out.stop = "event"
					out.event_id = ev.id
					return out
		if c.bar_full() and not was_full:
			out.stop = "peak" if Cultivation.is_peak(c.realm, c.layer) else "ready"
			return out
	return out

func _seclusion_event(months: float) -> Dictionary:
	var r := rng.randf()
	var dev := 0.007 * (2.0 if c.injury_days > 0.0 else 1.0) * (1.6 if c.dao_heart < 0.95 else 1.0)
	# M1b: secluding in the open (no cave or room here) invites far more interruptions
	var risk := WorldMap.OPEN_AIR_RISK if open_air() else 1.0
	var table := [["insight", 0.015 * (1.0 + c.tmod("insight_events"))], ["deviation", dev], ["beast", 0.010 * risk], ["visitor", 0.005 * risk]]
	var acc := 0.0
	for e in table:
		acc += float(e[1]) * months
		if r < acc:
			match String(e[0]):
				"insight":
					var b := GoldenCore.insight_bar(c) * 0.3
					c.base += b
					if String(c.physique.get("id", "")) == "dao_embryo":   # Innate Dao Embryo: enlightenment
						c.add_attr("comprehension", 1.0)
					Cultivation.grow_seed(c, Cultivation.SEED_GROW_INSIGHT)   # M1b.2c: everyone carries the seed
					c.add_log("Insight during seclusion (+%d cultivation base)." % roundi(b))
					return {"id": "insight", "text": "A flash of insight! +%d cultivation base (the gem beats faster)" % roundi(b), "stop": false}
				"deviation":
					c.base = maxf(0.0, c.base - GoldenCore.insight_bar(c) * 0.1)
					c.injury_days = maxf(c.injury_days, rng.randf_range(30.0, 60.0))
					c.add_log("Qi deviation: injured.")
					c.deviation_day = c.day
					return {"id": "deviation", "text": "Qi deviation! Your meridians tear (injured, gains halved).", "stop": false}
				"beast":
					c.add_log("A spirit beast attacked the cave; seclusion broken.")
					return {"id": "beast", "text": "A spirit beast prowls at your cave mouth. Your seclusion is broken.", "stop": true}
				"visitor":
					c.add_log("A sect messenger called you out of seclusion." if c.sect != "" else "A visitor called you out of seclusion.")
					if c.sect == "":
						return {"id": "visitor", "text": "A stranger knocks at your door and does not stop. Your seclusion ends.", "stop": true}
					return {"id": "visitor", "text": "A sect messenger knocks: you are summoned. Your seclusion ends.", "stop": true}
	return {"id": "", "text": "", "stop": false}

# ---------------------------------------------------------------- breakthroughs
func can_minor() -> bool:
	return c.alive and c.bar_full() and not Cultivation.is_peak(c.realm, c.layer)

## M1b.2b: the Foundation tribulation is open from QC 10 with a full bar (your note 10).
func can_major() -> bool:
	return (c.alive and c.bar_full() and c.realm == 1 and c.layer >= Cultivation.FOUNDATION_MIN_LAYER) or GoldenCore.ready(c)   # DESIGN/39 G

func minor_breakthrough() -> Dictionary:
	if not can_minor():
		return {"ok": false, "chance": 0.0, "text": "You are not ready to break through."}
	var ch := Cultivation.minor_chance(c, density)
	c.flags.erase("layer_pill")
	pass_time(rng.randf_range(1.0, 3.0))
	if rng.randf() < ch:
		c.flags.erase("bt_fails")
		var carry := maxf(0.0, c.base - c.needed())
		c.layer += 1
		c.base = carry
		c.stats.breakthroughs += 1
		Cultivation.grow_seed(c, Cultivation.SEED_GROW_BREAK)   # M1b.2c: proportional seed growth
		var grew := grow_minor()
		c.add_log("Broke through to %s." % c.label(), true)
		autosave()
		return {"ok": true, "chance": ch, "text": "Breakthrough! You reach %s.\n%s" % [c.label(), grew]}
	if String(c.bone.get("id", "")) != "dao_bone":   # Dao Bone: a failure loses no base
		c.base = maxf(0.0, c.base - c.needed() * 0.1)
	if String(c.physique.get("id", "")) != "immortal":   # Immortal Physique: failures never injure
		c.injury_days = maxf(c.injury_days, rng.randf_range(30.0, 90.0) * (1.0 - clampf(c.tmod("injury"), 0.0, 0.8)))
	c.stats.failed_breakthroughs += 1
	# M1b.2b: heavy impurity can turn a failed breakthrough into a qi deviation
	if c.impurity > 40.0 and rng.randf() < (c.impurity - 40.0) / 100.0:
		c.base = maxf(0.0, c.base - c.needed() * 0.3)
		c.injury_days = maxf(c.injury_days, 120.0)
		c.deviation_day = c.day
		c.add_log("Qi deviation: the foreign qi in your meridians turned on you.", true)
	c.flags["bt_fails"] = int(c.flags.get("bt_fails", 0)) + 1
	c.add_log("Breakthrough to the next layer failed; injured.")
	autosave()
	return {"ok": false, "chance": ch, "text": "The breakthrough fails. Qi backlash injures you (gains halved while injured).\nYou learned from it: next attempt +%d%%." % roundi(Cultivation.PITY_STEP * 100.0 * int(c.flags.bt_fails))}

# ---------------------------------------------------------------- items / store
## Spirit stones for `n` pieces of a beast material. In the Qinghe towns the price moves, also with what you sold there.
func material_value(name: String, n: int, store: String) -> int:
	var each := int(Cultivation.MATERIAL_PRICES.get(name, Craft.MATS.get(name, [3])[0])) * float(WorldMap.MARKETS.get(store, {}).get("sell", 1.0)) * charm_mult(true)
	return Prices.sale(self, name, n, store, each) if store in Prices.STORES else n * int(round(each))

## Beast materials sell at the town market (and are kept for crafting later).
func sell_material(name: String, n := -1, store := "market") -> int:
	var have := int(c.materials.get(name, 0))
	var k := have if n < 0 else mini(n, have)
	if k <= 0:
		return 0
	var got := material_value(name, k, store)
	Prices.note_sale(self, name, k, store)
	c.materials[name] = have - k
	if int(c.materials[name]) <= 0:
		c.materials.erase(name)
	c.spirit_stones += got
	return got

## M1b.3: common hide and bone are cheap and sold in every market (-1 elsewhere).
func material_price(name: String, store: String) -> int:
	if not WorldMap.MARKETS.has(store) or not CombatWorld.COMMON_MATS.has(name):
		return -1
	return maxi(1, int(round(Cultivation.COMMON_MAT_PRICE * float(WorldMap.MARKETS[store].get("buy", 1.0)) * charm_mult(false) * Prices.mult(self, name, store))))

func buy_material(name: String, store: String) -> bool:
	var cost := material_price(name, store)
	if cost <= 0 or c.spirit_stones < cost:
		return false
	c.spirit_stones -= cost
	c.materials[name] = int(c.materials.get(name, 0)) + 1
	autosave()
	return true

func buy(id: String, store := "market") -> bool:
	if store == "sect" and not has_sect_store():
		return false
	var cost := price(id, store)
	if cost <= 0 or c.spirit_stones < cost:
		return false
	c.spirit_stones -= cost
	if Cultivation.QUICK_PRICES.has(id):
		c.combat_items[id] = int(c.combat_items.get(id, 0)) + 1
	else:
		c.items[id] = int(c.items.get(id, 0)) + 1
	return true

func use_item(id: String) -> String:
	if int(c.items.get(id, 0)) <= 0:
		return ""
	var had := int(c.items[id])
	var halo := Craft.HALO if Craft.fine(c, id) > 0 else 1.0   # DESIGN/39: a pill halo
	var said := _use_item(id, halo)
	if halo > 1.0 and int(c.items.get(id, 0)) < had:
		Craft.swallow(c, id)
	return said

const QI_PILLS := 6      # in a year these many work in full; each more a fifth less than the one before
func _qi_pills() -> Array:
	return (c.flags.get("qi_pills", []) as Array).filter(func(d): return c.day - float(d) < Cultivation.DAYS_PER_YEAR)

## How much of a Qi Gathering Pill the body still takes, 0.1 .. 1 (DESIGN/39: nobody can eat a way to Heaven).
func pill_dullness() -> float:
	return maxf(0.1, pow(0.8, maxf(0.0, _qi_pills().size() + 1 - QI_PILLS)))

func _use_item(id: String, halo: float) -> String:
	match id:
		"qi_gathering":
			var dull := pill_dullness()
			var b := GoldenCore.lesson_bar(c) * 0.12 * halo * dull * (1.5 if String(c.physique.get("id", "")) == "medicine_king" else 1.0) * (1.0 + c.tmod("pill"))
			c.base = minf(c.base + b, c.needed() * 1.5)
			pass_time(1.0)
			c.items[id] -= 1
			c.flags["qi_pills"] = _qi_pills() + [c.day]
			return "You refine the pill: +%d cultivation base.%s" % [roundi(b), "" if dull > 0.95 else " Your body is used to these pills, and takes only %d%% of the strength. Give it some months of rest." % roundi(dull * 100.0)]
		"layer_pill":
			c.flags["layer_pill"] = true
			c.items[id] -= 1
			return "The pill's warmth settles in your dantian: +15% to your next breakthrough."
		"healing_pill":
			c.injury_days = 0.0
			c.items[id] -= 1
			return "Your meridians knit together. Injury cured."
		"tempering_pill":
			if c.realm >= 2:
				return "Your foundation is already built."
			c.flags["tempering"] = true
			c.items[id] -= 1
			return "Fire and iron settle in your dantian: your coming foundation will be sturdier (+15 quality)."
		"mending_pill":
			if c.realm < 2 or c.foundation < 0:
				return "You have no foundation to mend yet."
			if c.foundation >= 3:
				return "The pill can do no more for a foundation this good."
			c.foundation += 1
			c.items[id] -= 1
			c.add_log("Mended the foundation: now %s." % Cultivation.FOUNDATION[c.foundation], true)
			return "Cracks close in your foundation: it is now %s." % Cultivation.FOUNDATION[c.foundation]
		"incense":
			c.flags["incense"] = true
			c.items[id] -= 1
			return "The incense smoke steadies your heart: your next heart demon will be 15% weaker."
		"purification_pill":
			if c.impurity <= 0.0:
				return "There is no foreign qi in you to purge."
			var before := c.impurity
			c.impurity = maxf(0.0, c.impurity - 20.0 * halo * (1.0 + c.tmod("purge")) * (1.0 + c.tmod("pill")))
			c.items[id] -= 1
			return "Black sweat beads on your skin: impurity %d → %d." % [roundi(before), roundi(c.impurity)]
		"sun_flame_fruit":
			if String(c.physique.get("id", "")) != "severed_yin":
				return "Its fierce yang fire would only scorch you. Keep it for someone with sealed yin meridians."
			c.items[id] -= 1
			return master_curse("The Sun-Flame Fruit floods your frozen meridians with yang fire. The yin cold breaks, and obeys you.")
		"poison_seal_pill":
			if String(c.physique.get("id", "")) != "calamity_poison":
				return "You have no calamity poison to seal."
			c.items[id] -= 1
			c.doom["paused_until"] = maxf(c.day, float(c.doom.get("paused_until", c.day))) + Cultivation.DAYS_PER_YEAR
			return "The seal settles over your poisoned meridians: the erosion stops for a year."
		"frost_spirit_jade":
			if String(c.physique.get("id", "")) != "burning_blood" or c.doom.get("halved", false):
				return "Its cold would do nothing for you now."
			c.items[id] -= 1
			c.doom["halved"] = true
			return "The jade's cold quiets your burning blood. Lifespan now %d years." % roundi(c.lifespan())
		"tempering_herbs":
			return "Used by Body Tempering (Train): twice the gain per session."
		"blood_sutra", "graft_canon", "lamp_scroll":   # M1b.2b demonic arts
			var art: String = {"blood_sutra": "sutra_blood", "graft_canon": "canon_graft", "lamp_scroll": "lamp_art"}[id]
			if c.flags.get(art, false):
				return "You already know the %s." % Demonic.ARTS[art].name
			c.flags[art] = true
			c.items[id] -= 1
			Demonic.karma(self, -5.0)
			c.add_log("Learned the %s." % Demonic.ARTS[art].name, true)
			return "You commit the %s to memory and burn the pages. It unlocks: %s." % [Demonic.ARTS[art].name, Demonic.ARTS[art].unlocks]
		"veil_talisman":
			return "Kept for a Testing Stone: hiding your root there uses it up."
		"soul_lamp", "marrow_pill":
			return "Kept for its purpose (%s)." % ("the Soul-Transfer Lamp Art" if id == "soul_lamp" else "grafts: +15% success")
	if Cultivation.ATTR_PILLS.has(id):
		var gains := []
		var mult := (1.0 + c.tmod("pill")) * halo
		for k in Cultivation.ATTR_PILLS[id]:
			var got := c.add_attr(k, float(Cultivation.ATTR_PILLS[id][k]) * mult, true)
			if got > 0.01:
				gains.append("%s +%.1f" % [Attributes.NAME[k], got])
		if gains.is_empty():
			return "Your body takes nothing more from it at this realm (training cap %d)." % roundi(Attributes.soft_cap(c.realm))
		c.items[id] -= 1
		return "You refine the %s: %s." % [Cultivation.HUB_ITEMS[id].name, ", ".join(gains)]
	return ""

# ---------------------------------------------------------------- M1b.1: foundation quality
## What your foundation would be if you broke through now (before fate): {score, parts: [[label, points]], text}.
func foundation_forecast() -> Dictionary:
	var parts := []
	parts.append(["Dao Heart %d" % roundi(c.attr("dao_heart")), clampf((c.dao_heart - 1.0) * 100.0, -20.0, 25.0)])
	if c.impurity >= 1.0:
		parts.append(["impurity %d" % roundi(c.impurity), -0.3 * c.impurity])
	if c.injury_days > 0.0:
		parts.append(["injured", -15.0])
	if c.declining():
		parts.append(["old age", -15.0])
	if c.day - c.deviation_day < Cultivation.DAYS_PER_YEAR:
		parts.append(["recent Qi deviation", -10.0])
	var fill := clampf((c.base / c.needed() - 1.0) / 0.5, 0.0, 1.0)
	parts.append(["bar %d%%" % roundi(minf(c.base / c.needed(), 1.5) * 100.0), fill * 25.0])
	if c.flags.get("tempering", false):
		parts.append(["Foundation-Tempering Pill", 15.0])
	parts.append(["Qi %.1f here" % density, (density - 1.0) * 20.0])
	if c.realm == 1:
		parts.append(["QC %d" % c.layer, Cultivation.foundation_layer_points(c.layer)])
	if String(c.bone.get("id", "")) == "immortal_bone" and int(c.bone.get("stage", 0)) >= 0:
		parts.append(["Immortal Bone", 10.0])
	var score := 0.0
	var txt := []
	for p in parts:
		score += float(p[1])
		if absf(float(p[1])) >= 0.5:
			txt.append("%s %s" % [p[0], Cultivation.signed(roundi(float(p[1])))])
	var cap := Cultivation.foundation_cap(c.layer) if c.realm == 1 else 4
	return {"score": score, "parts": parts, "text": ", ".join(txt) if not txt.is_empty() else "nothing special", "cap": cap,
		"grade": mini(Cultivation.foundation_grade(score), cap)}

## Shatter your foundation and rebuild it (at your own cave): back to Qi Condensation 15, a year lost, Dao heart −0.05.
func shatter_foundation() -> bool:
	if c.realm != 2 or String(cave_here().get("kind", "")) != "own":
		return false
	var old: String = Cultivation.FOUNDATION[maxi(c.foundation, 0)]
	c.realm = 1
	c.layer = Cultivation.QC_LAYERS
	c.base = 0.0
	c.foundation = -1
	c.add_attr("dao_heart", -8.0)
	c.add_log("Shattered a %s Foundation to rebuild it. Back to the peak of Qi Condensation." % old, true)
	pass_time(Cultivation.DAYS_PER_YEAR)
	autosave()
	return true

# ---------------------------------------------------------------- fights
## "hunt:hills" -> ["hunt", "hills"]; a bare "hunt"/"king" means Baishou Forest.
static func split_fight(id: String) -> Array:
	var p := id.split(":")
	return [p[0], p[1] if p.size() > 1 else "baishou"]

static func fight_label(id: String) -> String:
	var sp := split_fight(id)
	var kind: String = sp[0]
	if kind == "event":
		return String(CombatWorld.ENCOUNTERS.get(id.get_slice(":", 1), {}).get("name", "A fight"))
	if kind == "hunt" or kind == "king":
		var g: Dictionary = CombatWorld.GROUNDS.get(sp[1], CombatWorld.GROUNDS.baishou)
		if kind == "hunt":
			return "Hunt in %s" % g.name
		return "Challenge the %s" % CombatWorld.ENEMIES[g.king].name
	return String(FIGHTS.get(kind, ["Fight"])[0])

## Your place on the realm ladder: QC layers 1..15, then Foundation Early..Peak = 16..19.
func ladder() -> float:
	if c.realm <= 1:
		return float(c.layer)
	return 15.0 + float(c.realm - 2) * 4.0 + float(c.layer) + 1.0

## Hunting below your realm teaches little; above it, more (and it is more dangerous).
func danger_factor(ground: String) -> float:
	var band: Array = CombatWorld.GROUNDS[ground].band
	var mid := (float(band[0]) + float(band[1])) * 0.5
	return clampf(1.0 + (mid - ladder()) * 0.08, 0.3, 1.4)

## Where you live: your room at your sect, else the place this life began.
func home_place() -> String:
	var hall := String(MissionHall.sect_info(self).get("hall", ""))
	return hall if c.caves.has(hall) else WorldMap.start_location(c.start)

## The ground that suits you now: your realm inside its band, near its middle, and near your home cave
## (M1b: travel days count; a beast that disturbs your seclusion comes from here).
func home_ground() -> String:
	var best := "baishou"
	var best_d := 1e9
	var you := ladder()
	var home := home_place()
	for g in CombatWorld.GROUNDS:
		var band: Array = CombatWorld.GROUNDS[g].band
		if you < float(band[0]) or not ground_open(g):
			continue
		var rt := WorldMap.route(home, ground_location(g))
		var days := float(rt.get("days", 999))
		var d := 3.0 * absf(you - (float(band[0]) + float(band[1])) * 0.5) + days + (0.0 if you <= float(band[1]) else 100.0)
		if d < best_d:
			best_d = d
			best = g
	return best

static func ground_location(g: String) -> String:
	for id in WorldMap.LOCATIONS:
		if WorldMap.ground_at(id) == g:
			return id
	return ""

## A ground's `members` is the sect whose disciples may hunt there (M1b.2c 2.1: sect names, not origins).
static func members_sect(m: String) -> String:
	return m

## Sect training grounds admit only their own disciples (a Wanderer who later joins a sect may use them).
func ground_open(ground: String) -> bool:
	var m := String(CombatWorld.GROUNDS[ground].get("members", ""))
	return m == "" or (c.sect != "" and c.sect == members_sect(m))

## A slain beast king is replaced after about a year.
const KING_RESPAWN := 360.0
func king_alive(ground: String) -> bool:
	if String(CombatWorld.GROUNDS[ground].king) == "":
		return false
	return c.day - float(c.flags.get("king_slain_" + ground, -1e9)) >= KING_RESPAWN

func king_back_in(ground: String) -> float:
	return maxf(0.0, KING_RESPAWN - (c.day - float(c.flags.get("king_slain_" + ground, -1e9))))

func fight_opts(id: String) -> Dictionary:
	var sp := split_fight(id)
	var kind: String = sp[0]
	var f: Array = FIGHTS[kind]
	var cs := Cultivation.combat_stats(c.realm, c.layer)
	var decline := 0.9 if c.declining() else 1.0
	var inj := 0.85 if c.injury_days > 0.0 else 1.0
	var fnd: float = Cultivation.FOUNDATION_POWER[c.foundation] if c.realm >= 2 and c.foundation >= 0 else 1.0
	fnd *= GoldenCore.power(c)   # DESIGN/39 G
	var gt := Gear.totals(c.equipped)
	var stats := hero_stats()
	stats["power"] = float(stats.power) * float(cs.power) * decline * inj * fnd * (1.0 + float(gt.power))
	stats["hp"] = float(stats.hp) * float(cs.hp) * decline * fnd * (1.0 + float(gt.hp))
	stats["tier"] = cs.tier
	stats["realm_name"] = c.label()
	stats["dr"] = minf(0.6, float(gt.dr) + float(stats.dr))
	stats["qi_regen"] = float(gt.qi_regen) + float(stats.qi_regen)
	stats["crit"] = float(gt.crit) + float(stats.crit)
	stats["move"] = float(gt.move)
	# enemies are tuned around a Foundation Early fighter; scale them to this cultivator
	var scale := float(f[3]) * (float(cs.power) / 1.0)
	if kind == "elder":
		scale = 1.0
	var o := {"mode": f[1], "element": c.element(), "form": c.form, "companions": 0, "situational": "none",
		"realm": cs.realm_key, "life": true, "fight": kind, "hero_stats": stats, "enemy_scale": scale,
		"no_boss": bool(f[4]), "combat_items": c.combat_items.duplicate(), "manuals": c.manuals.duplicate(true),
		"sets": ArtBook.usable(c), "arts": c.arts.duplicate(), "set_now": c.set_now, "art_now": c.basic_art(),
		"player_rl": [c.realm, c.layer]}
	if kind == "event":
		var enc_id: String = id.split(":")[1] if id.contains(":") else "rogue_toll"
		var enc: Dictionary = CombatWorld.ENCOUNTERS.get(enc_id, {})
		var region := String(here().get("region", "qinghe"))
		o["fight"] = "event:" + enc_id
		o["encounter"] = enc_id
		o["region"] = region
		o["faces"] = Cast.foes(self, enc)
		# foes are as strong as the realm that the text and the name plate give them (Foes)
		if not world.has("pending_event"):
			Foes.forget(self)
		var st := Foes.strength(self, enc_id)
		o["foe_rl"] = st.rl
		o["foe_held"] = st.held
		o["enemy_scale"] = 0.85 * float(st.scale) * float(GoldenCore.FOES.get(c.realm, 1.0))
		if world.has("angry_foes"):   # M1b.2c 2.7: a failed intimidation
			o["enemy_scale"] = float(o.enemy_scale) * float(world.angry_foes)
			world.erase("angry_foes")
		if enc_id == "exam_blood_pit":   # M1b.2c 2.6: no healing pills in the Blood Pit (you get them back after)
			o.combat_items["pill_vitality"] = 0
		if enc_id == "bounty_hu" and not (BountyHall.data(self).hu_talent as Dictionary).is_empty():
			var ht: Dictionary = BountyHall.data(self).hu_talent
			o["npc_carry"] = {"type": "digger", "kind": ht.kind, "talent": ht.talent}
		var enemies = enc.get("enemies", [])
		if typeof(enemies) == TYPE_STRING:   # "home": two beasts from your home ground's mix
			var hg := home_ground()
			var pop: Array = CombatWorld.GROUNDS[hg].pop
			enemies = [[String(pop[0][0]), 1], [String(pop[mini(1, pop.size() - 1)][0]), 1]]
			o["ground"] = hg
		elif enc.has("ground"):
			o["ground"] = enc.ground
		o["enemies"] = enemies
		var gid := String(o.get("ground", ""))
		o["band"] = CombatWorld.GROUNDS[gid].band if gid != "" else REGION_BAND.get(region, [1, 8])
		if enc_id.begins_with("soul_"):   # DESIGN/35: as strong as this person really is
			var q := Souls.get_soul(self, String(world.get("soul_foe", "")))
			if not q.is_empty():
				var qs := Cultivation.combat_stats(int(q.realm), int(q.layer))
				o["foe"] = {"name": q.name, "realm": Cultivation.realm_label(int(q.realm), int(q.layer)), "tier": qs.tier, "rl": [int(q.realm), int(q.layer)],
					"look": Looks.fighter(q.look, Souls.age(q, c.day), Souls.lifespan(q), q.sect, q.rank)}
				o["enemies"] = [[{"proud": "rival", "hot": "rival", "cunning": "caster", "calm": "caster", "ruthless": "hunter"}.get(Souls.leaning(q), "rogue") if int(q.realm) < 3 else "elder", 1]]
				o["enemy_scale"] = (0.8 if enc_id == "soul_spar" else 0.95) * float(qs.power) * (0.45 if int(q.realm) >= 3 else 1.0) * (0.8 if float(q.inj) > 0.0 else 1.0)
				o["faces"] = {q.name: Souls.layers(self, q)}
		o.erase("king_scale")
		if Party.allowed(String(o.fight)):   # DESIGN/39: friends beside you
			o["allies"] = Party.fighters(self)
		return o
	if kind == "hunt" or kind == "king":
		var g: Dictionary = CombatWorld.GROUNDS[sp[1]]
		o["fight"] = "%s:%s" % [kind, sp[1]]
		o["ground"] = sp[1]
		o["allies"] = Party.fighters(self)
		o["enemy_scale"] = float(g.hp)      # open world: the ground's beasts keep their level (see CombatWorld.GROUNDS)
	return o

## M1b.2: what attributes and talents add to a fight (multipliers relative to an average cultivator).
## Also used by the character screen's Combat tab.
func hero_stats() -> Dictionary:
	var m := c.tmods()
	var el := c.element()
	var physical := c.form in ["sword", "saber", "spear", "fist", "palm"]
	var match_m := Talents.match_mult(c.root, el, float(m.get("no_mismatch", 0.0)) > 0.0) / 1.15
	var pw := match_m * (ArtBook.strike(c) if not c.flags.get("old_arts", false) else 1.0) * (1.0 + float(m.get("power", 0.0)) + float(m.get("el_" + el, 0.0)) + float(m.get("form_" + c.form, 0.0)))
	if String(c.bone.get("id", "")) == "rebel_bone":   # defiance: +1% per 10 attention (cap +25%)
		pw *= 1.0 + minf(0.25, c.heaven_attention / 1000.0)
	pw *= 1.0 + 0.004 * Attributes.d(c.attr("body" if physical else "qi_control"))
	var erosion := float(c.doom.get("erosion", 0.0)) if String(c.physique.get("id", "")) == "calamity_poison" else 0.0
	var fb := Forging.combat_bonus(c)   # M1b.2b: body forging
	var hp := (1.0 + 0.01 * Attributes.d(c.attr("body")) + float(m.get("hp", 0.0)) + float(fb.hp)) * (1.0 - erosion)
	var qc := Attributes.d(c.attr("qi_control"))
	var ds := c.attr("divine_sense")
	var swords := 3
	if c.realm >= 2:
		swords = maxi(3, 2 + int(ds / 25.0))
	swords += int(m.get("swords", 0.0))
	var sk := Talents.skills(c.talent_slots()) + Gear.artifact_skills(c.equipped, c.realm)   # V B N + Z C
	var aura := Color(0, 0, 0, 0)
	if int(c.physique.get("stage", 0)) >= 1:
		aura = Talents.data("physique", String(c.physique.id)).get("col", aura)
	return {"name": c.name, "gender": c.gender, "look": Looks.hero(c), "power": maxf(0.3, pw), "hp": maxf(0.3, hp),
		"dr": clampf(0.002 * Attributes.d(c.attr("body")), -0.1, 0.3) + float(m.get("dr", 0.0)) + float(fb.dr),
		"qi_regen": 0.01 * qc + float(m.get("qi_regen", 0.0)),
		"crit": maxf(0.0, 0.001 * qc + 0.0005 * Attributes.d(c.fortune) + float(m.get("crit", 0.0)) + (0.05 if Talents.cycle_combos(c.root).has("earth_metal") else 0.0)),
		"crit_dmg": 0.8 + float(m.get("crit_dmg", 0.0)),
		"qi_max": 1.0 + float(m.get("qi", 0.0)) + float(Gear.totals(c.equipped).qi),
		"stamina": float(Gear.totals(c.equipped).stamina),
		"qi_cost": clampf(1.0 - 0.005 * qc, 0.7, 1.2) * (1.0 + 0.05 * Talents.clashes(c.root)),
		"cd_mult": clampf(1.0 - 0.003 * qc, 0.8, 1.1),
		"ds_max": clampf(1.0 + 0.02 * Attributes.d(ds), 0.6, 3.0),
		"soul": (1.0 + 0.02 * Attributes.d(c.attr("soul")) + float(m.get("soul_atk", 0.0))) * (1.5 if String(c.physique.get("id", "")) == "ethereal" else 1.0),
		"regen": float(m.get("regen", 0.0)) + 0.0002 * maxf(0.0, Attributes.d(c.attr("vitality"))) + float(fb.regen),
		"combos": Talents.cycle_combos(c.root), "clash": Talents.clashes(c.root),
		"resist": Talents.root_set(c.root), "weak": [_overcomer(String(Talents.best(c.root)[0]))],
		"swords": swords, "skills": sk, "aura": aura, "supreme": String(c.bone.get("variant", "palm")),
		"inspect": ds + float(m.get("inspect", 0.0)),
		"mods": {"kill_power": m.get("kill_power", 0.0), "kill_cap": m.get("kill_cap", 0.0), "kb_res": m.get("kb_res", 0.0),
			"burn_immune": m.get("burn_immune", 0.0), "chill_immune": m.get("chill_immune", 0.0), "poison_res": m.get("poison_res", 0.0),
			"illusion_immune": m.get("illusion_immune", 0.0), "higher_realm": m.get("higher_realm", 0.0),
			"same_realm_dr": m.get("same_realm_dr", 0.0), "range": m.get("range", 0.0), "far_crit": m.get("far_crit", 0.0),
			"hit_poison": m.get("hit_poison", 0.0), "attention": c.heaven_attention,
			"nirvana": 0.0 if c.flags.get("nirvana_used", false) else m.get("nirvana", 0.0), "awe": m.get("awe", 0.0),
			"physique": String(c.physique.get("id", "")), "bone": String(c.bone.get("id", "")), "eye": String(c.eye.get("id", "")),
			"karma": c.karma}}

func _overcomer(el: String) -> String:
	for a in Talents.OVERCOMES:
		if Talents.OVERCOMES[a] == el:
			return a
	return ""

func tribulation_opts() -> Dictionary:
	var o := fight_opts("spar")
	var dmg := {"mortal": 0.7, "cultivator": 1.0, "heaven": 1.3}
	o["mode"] = "tribulation"
	o["fight"] = "tribulation"
	o["enemy_scale"] = 1.0
	o["trib_dmg"] = float(dmg.get(c.difficulty, 1.0)) * maxf(0.3, 1.0 - c.tmod("trib") - c.tmod("trib_bt"))
	# M1b.2: the Heaven-Envied Body draws an extra Jealousy wave on its first major tribulation
	o["jealousy"] = String(c.physique.get("id", "")) == "heaven_envied"
	o["shadow_power"] = 0.85 if c.difficulty == "mortal" else (0.95 if c.difficulty == "cultivator" else 1.05)
	o["shadow_hp"] = 0.8 if c.difficulty == "mortal" else 1.0
	# M1b.1: the heart demon feeds on an unsettled Dao heart; incense calms it
	var hd := heart_demon_mult()
	o["shadow_power"] = float(o.shadow_power) * hd
	o["shadow_hp"] = float(o.shadow_hp) * hd * clampf(1.0 - 0.008 * Attributes.d(c.attr("soul")), 0.7, 1.3)   # Soul: you cut it deeper
	GoldenCore.add_opts(self, o)   # DESIGN/39 G: the storms of the later steps
	return o

## Heart demon multiplier for your next major breakthrough (Dao heart, incense).
func heart_demon_mult() -> float:
	var m := Cultivation.heart_demon_factor(c.dao_heart) * (0.85 if c.flags.get("incense", false) else 1.0) * GoldenCore.calm(c)
	m *= (1.0 - c.tmod("demon")) * (1.0 + 0.005 * c.impurity)   # M1b.2: talents, impurity
	m *= 1.0 + 0.003 * maxf(0.0, -c.karma)   # M1b.2b: your victims' faces in the heart demon
	return m

## M1b.3: a friendly fight ("spar"): an examination, a test, a challenge. No spoils, no body, no one is killed.
static func is_spar(fight_id: String) -> bool:
	if fight_id == "spar":
		return true
	if not fight_id.begins_with("event:"):
		return false
	return bool((CombatWorld.ENCOUNTERS.get(fight_id.trim_prefix("event:"), {}) as Dictionary).get("spar", false))

## Apply a fight's outcome. Returns lines for the result panel.
func apply_fight(r: Dictionary) -> Array:
	var lines := []
	var id: String = r.get("fight", "")
	if id == "tribulation":
		return apply_tribulation(r)
	var result: String = r.get("result", "retreat")
	var won := result == "victory"
	var spar := is_spar(id)
	if won and not spar and not (r.get("defeated", []) as Array).is_empty():
		world["spoils"] = r.defeated   # M1b.2b: the Spoils panel opens next
	if r.get("nirvana_used", false):
		c.flags["nirvana_used"] = true
		c.add_log("Died in battle and rose again from the Phoenix Bone's fire (Nirvana: once per life).", true)
	c.stats.fights += 1
	if won:
		c.stats.wins += 1
	# battle insight: kills scale with the layer you are on; demonic roots harvest more; fatigue diminishes
	if c.day - _fight_fatigue_day < MONTH:
		_fatigue += 1
	else:
		_fatigue = 0
	_fight_fatigue_day = c.day
	var k := 0.0
	for t in r.get("kills", {}):
		k += float(KILL_BASE.get(t, 0.5)) * int(r.kills[t])
	var sp := split_fight(id)
	var share: float = float(FIGHTS.get(sp[0], ["", "", 0.15])[2])
	var danger := danger_factor(sp[1]) if sp[0] in ["hunt", "king"] and CombatWorld.GROUNDS.has(sp[1]) else 1.0
	if sp[0] == "king":   # each new king of the same ground teaches half as much as the last
		danger *= pow(0.5, float(c.flags.get("king_kills_" + sp[1], 0)))
	var base := GoldenCore.lesson_bar(c) * share * clampf(k / 8.0, 0.25, 1.25) * danger * (1.0 if won else 0.35)   # M1a.2: 3 packs per hunt
	var war := String(c.physique.get("id", "")) == "war_body"   # Primordial War Body: battle cultivation
	base *= (1.4 if c.flags.get("sutra_blood", false) else 1.0) * (1.0 + c.tmod("insight")) * (1.0 if war else pow(0.6, _fatigue))
	if war and sp[0] == "king":
		base *= 1.5
	c.base = minf(c.base + base, c.needed() * 1.5)
	if spar:   # nothing is taken in a friendly fight
		r = r.duplicate()
		for k2 in ["spirit_stones", "cores", "gear", "materials"]:
			r.erase(k2)
	var cores := int(r.get("cores", 0))
	if World.tide_active(self) and sp[1] in ["baishou", "hills"] and sp[0] in ["hunt", "king"]:
		cores *= 2   # the beast tide: double cores on the Qinghe border
	var stones := int(round((int(r.get("spirit_stones", 0)) + 20 * cores) * (1.0 + c.tmod("loot") + clampf(0.01 * Attributes.d(c.fortune), -0.15, 0.4))))
	c.spirit_stones += stones
	c.manuals = r.get("manuals", c.manuals)
	if r.has("sets"):   # what you changed in battle stays changed
		var kept := Arts.clean_sets(r.sets)
		for i in kept.size():   # a slot that is still closed keeps what you had put there
			for s in Arts.SLOTS:
				if ArtBook.shut(c, s[0]) != "" and Arts.in_slot(kept[i], s[0]) == "" and Arts.in_slot(c.sets[i], s[0]) != "":
					Arts.put_slot(kept[i], s[0], Arts.in_slot(c.sets[i], s[0]))
		c.sets = kept
		c.set_now = clampi(int(r.set_now), 0, 2)
		if int(r.art_now) >= 0 and int(r.art_now) < c.manuals.size():
			c.use_art(int(r.art_now))
	var held := int(c.combat_items.get("pill_vitality", 0))
	c.combat_items = r.get("combat_items", c.combat_items)
	if String(r.get("fight", "")) == "event:exam_blood_pit":
		c.combat_items["pill_vitality"] = held
	lines.append(("Victory!" if won else ("You retreat." if result == "retreat" else "Defeated.")) + "  Battle insight: +%d cultivation base%s" % [roundi(base), "  (fatigued: rest between fights)" if _fatigue > 0 else ""])
	if stones > 0:
		lines.append("Spirit stones +%d (beast cores sold)" % stones)
	if r.has("casts"):   # DESIGN/44: arts and the weapon in your hand grow by use
		lines.append_array(ArtBook.after_fight(c, r.casts, won, bool(r.get("strong", false))))
	lines.append_array(MissionHall.on_fight(self, r))   # M1b.2c 2.3: hunting missions count your kills
	# Double Pupils: copy the basic art of a cultivator you defeated
	if won and String(c.eye.get("id", "")) == "double_pupil":
		for t in r.get("kills", {}):
			var ed: Dictionary = CombatWorld.ENEMIES.get(t, {})
			if String(ed.get("kind", "")) in ["human", "boss"] and ed.has("form"):
				var have := c.manuals.any(func(mm): return String(mm.form) == String(ed.form))
				if not have:
					var art := {"form": String(ed.form), "grade": "spirit", "affixes": [], "mastery": 5}
					art["name"] = Arts.manual_name(String(ed.form), "spirit", c.element())
					c.manuals.append(art)
					lines.append("Your Double Pupils saw through the %s's art: you learned %s." % [ed.name, art.name])
					c.add_log("Copied %s with the Double Pupils." % art.name, true)
					break
	for gid in r.get("gear", []):
		c.gear[String(gid)] = int(c.gear.get(String(gid), 0)) + 1
		lines.append("Equipment: %s (%s)" % [Gear.item_name(String(gid), c.form), Gear.describe(String(gid))])
	var mats: Dictionary = r.get("materials", {})
	if sp[0] in ["hunt", "king"]:   # DESIGN/39 D: a ground that is hunted too often gives less
		mats = mats.duplicate()
		for m in mats.keys():
			mats[m] = Nature.share(self, sp[1], int(mats[m]))
			if int(mats[m]) <= 0:
				mats.erase(m)
		if won and sp[0] == "king":
			mats["King's Core"] = int(mats.get("King's Core", 0)) + 1
		if won:
			Nature.hunted(self, sp[1], sp[0] == "king")
	if not mats.is_empty():
		var got := []
		for m in mats:
			c.materials[m] = int(c.materials.get(m, 0)) + int(mats[m])
			got.append("%s ×%d" % [m, int(mats[m])])
		lines.append("Materials: " + ", ".join(got) + " (sell at the market, or keep for crafting)")
	if danger < 0.75:
		lines.append("These beasts are far below you: little insight here.")
	if sp[0] == "king" and won and CombatWorld.GROUNDS.has(sp[1]):
		c.flags["king_slain_" + sp[1]] = c.day
		if sp[1] == "baishou" and ArtBook.learn(c, "summon_beast"):
			lines.append("Under the Wolf King lies an old horn. When you lift it, a howl answers in your mind. You have learned the %s!" % Arts.TECH.summon_beast.name)
		c.flags["king_kills_" + sp[1]] = int(c.flags.get("king_kills_" + sp[1], 0)) + 1
		c.add_log("Slew the %s." % CombatWorld.ENEMIES[CombatWorld.GROUNDS[sp[1]].king].name, true)
		lines.append("The %s is slain. A new king will claim %s in about a year." % [
			CombatWorld.ENEMIES[CombatWorld.GROUNDS[sp[1]].king].name, CombatWorld.GROUNDS[sp[1]].name])
	var days := 0.25
	Craft.after_fight(self)
	lines.append_array(Party.after_fight(self, r, stones))
	if not won and result != "retreat" and not spar and int(c.items.get("escape_talisman", 0)) > 0:   # DESIGN/39: it burns by itself
		c.items.escape_talisman = int(c.items.escape_talisman) - 1
		Craft.swallow(c, "escape_talisman")
		lines.append("The Life-Saving Talisman on your chest bursts into flames! The world folds like paper, and when it opens again you lie in wet grass, many li away, and whole.")
	elif not won and result != "retreat":
		var inj := rng.randf_range(30.0, 90.0) * (1.0 - clampf(c.tmod("injury"), 0.0, 0.8))
		if id.begins_with("event:spar_") or id == "event:soul_spar":
			inj = 5.0   # bruises
		c.injury_days = maxf(c.injury_days, inj)
		days += 3.0
		lines.append("You are injured (%d days to recover; gains halved meanwhile)." % roundi(inj))
	elif float(r.get("hp_frac", 1.0)) < 0.3:
		c.injury_days = maxf(c.injury_days, 15.0)
		lines.append("Badly hurt: 15 days of light injury.")
	if id.begins_with("event:spar_"):   # M1b.3 E: a friendly fight with somebody you know
		lines.append(People.after_spar(self, id.trim_prefix("event:spar_"), won))
	if id.begins_with("event:soul_"):   # DESIGN/35: they remember it
		lines.append_array(OwnSect.after_challenge(self, won))
		lines.append_array(Contest.after(self, won))
		lines.append_array(Bonds.after_fight(self, String(world.get("soul_foe", "")), won, spar))
	c.add_log("%s: %s." % [fight_label(id), result])
	var alive_after := pass_time(0.25, false)   # the hunt itself: away from the cave
	if alive_after and days > 0.25:
		alive_after = pass_time(days - 0.25)
	if alive_after:
		autosave()
	return lines

func apply_tribulation(r: Dictionary) -> Array:
	if GoldenCore.STEPS.has(c.realm):   # DESIGN/39 G: the Golden Core and the Nascent Soul
		return GoldenCore.apply(self, r)
	var lines := []
	c.stats.tribulations += 1
	c.items["foundation_pill"] = maxi(0, int(c.items.get("foundation_pill", 0)) - 1)
	c.heaven_attention += 10.0
	var incense_used: bool = c.flags.get("incense", false)
	c.flags.erase("incense")
	if r.get("result", "") == "victory":
		# M1b.1: the foundation's quality is set by your state at this moment (before the bar resets)
		var fc := foundation_forecast()
		var fate := rng.randf_range(-10.0, 10.0) + 0.5 * Attributes.d(c.fortune)
		var score: float = float(fc.score) + fate
		c.flags.erase("tempering")
		c.realm = 2
		c.layer = 0
		c.base = 0.0
		c.foundation = mini(Cultivation.foundation_grade(score), int(fc.cap))   # the layer caps the grade
		c.foundation_score = score
		Cultivation.grow_seed(c, Cultivation.SEED_GROW_FOUNDATION)   # M1b.2c: proportional seed growth (×2.0)
		var gname: String = Cultivation.FOUNDATION[c.foundation]
		lines.append_array(ArtBook.foundation(c))   # DESIGN/44
		for ln in grow_major():
			lines.append(ln)
		if String(c.physique.get("id", "")) == "thunder_body":
			c.base = c.needed() * 0.5
			lines.append("Your Thunder Body drinks the tribulation's lightning: half of your next bar is already full.")
		SectExam.on_major_breakthrough(self)   # M1b.3: a hidden root may show itself
		Deeds.add(self, "rise", "me", "", 3.0, 30.0)["whom"] = Cultivation.REALMS[2]
		c.add_log("Survived the Heavenly Tribulation: Foundation Establishment, a %s Foundation! Lifespan now %d." % [gname, roundi(c.lifespan())], true)
		lines.append("You survive the Heavenly Tribulation and reach Foundation Establishment!")
		lines.append("You have built a %s Foundation (quality %s: %s; fate %s)." % [gname, Cultivation.num(roundi(score)), fc.text, Cultivation.signed(roundi(fate))])
		lines.append("In Foundation Establishment: power and Vitality ×%.2f, cultivation speed ×%.2f, breakthroughs %s%%, lifespan ×%.2f." % [
			Cultivation.FOUNDATION_POWER[c.foundation], Cultivation.FOUNDATION_SPEED[c.foundation],
			Cultivation.signed(roundi(Cultivation.FOUNDATION_BT[c.foundation] * 100)), Cultivation.FOUNDATION_LIFE[c.foundation]])
		lines.append("Your lifespan extends to %d years. Heaven has noticed you." % roundi(c.lifespan()))
		pass_time(7.0)
		autosave()
		return lines
	match c.difficulty:
		"mortal":
			var yrs := rng.randf_range(1.0, 3.0)
			c.base = c.needed() * 0.6
			lines.append("The lightning breaks you. You survive, injured; %d years lost recovering." % roundi(yrs))
			pass_time(yrs * Cultivation.DAYS_PER_YEAR)
			c.injury_days = 60.0
		"cultivator":
			var yrs2 := rng.randf_range(3.0, 10.0)
			if rng.randf() < 0.35:
				c.layer = 12
				c.base = 0.0
				lines.append("Your foundation cracks: you fall back to Qi Condensation, 12th Layer.")
			else:
				c.base = c.needed() * 0.4
			lines.append("Severely injured, you lose %d years to recovery." % roundi(yrs2))
			pass_time(yrs2 * Cultivation.DAYS_PER_YEAR)
			c.injury_days = 120.0
		"heaven":
			if r.get("result", "") in ["defeat", "captured"]:
				die("the Heavenly Tribulation")
				lines.append("Heaven's lightning takes your life.")
				return lines
			pass_time(5.0 * Cultivation.DAYS_PER_YEAR)
			c.injury_days = 180.0
			lines.append("You crawl out of the scorched ground alive. Five years lost.")
	if String(c.physique.get("id", "")) == "heaven_envied":
		# M1b.2b (your note 7): no longer death; the jealous lightning costs 5 more years
		pass_time(5.0 * Cultivation.DAYS_PER_YEAR)
		lines.append("Heaven's jealous lightning finds the flaw in your body: five more years lost before you can stand again.")
	c.add_log("Failed the Foundation tribulation.", true)
	if c.alive:
		autosave()
	return lines

# ---------------------------------------------------------------- death
func die(cause: String) -> void:
	if not c.alive:
		return
	if Demonic.try_soul_escape(self, cause):   # M1b.2b: the Soul-Transfer Lamp
		autosave()
		return
	c.alive = false
	c.cause_of_death = cause
	c.add_log("Died of %s." % cause, true)
	autosave()
