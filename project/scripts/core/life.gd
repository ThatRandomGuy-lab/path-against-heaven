class_name Life
extends RefCounted
## M1a life controller: everything the cave residence does to a cultivator (time, seclusion, breakthroughs,
## fights, items, death, saves). Deterministic given the seed, so the balance bot can simulate whole lives.

static var current: Life = null

var c: Cultivator
var rng := RandomNumberGenerator.new()
var slot := "life1"
var density := 1.0               # qi density of the residence (sect caves / spirit veins come with the map)
var _fight_fatigue_day := -1000.0
var _fatigue := 0                # consecutive fights within a month: diminishing battle insight

const FIGHTS := {
	# id: [label, combat mode, base share of the current layer, enemy scale vs. you, no_boss]
	# Hunts take a ground: "hunt:<ground>" / "king:<ground>" (CombatWorld.GROUNDS). Beasts keep the ground's level.
	# Human fights (spar, elder) are kept for events, ruins and world events (M1b) and the combat sandbox.
	"hunt": ["Hunt", "map", 0.08, 1.0, true],
	"king": ["Challenge the beast king", "map", 0.25, 1.0, false],
	"spar": ["Spar with the rival disciple", "duel_rival", 0.12, 1.0, false],
	"elder": ["Life-and-death duel: the rogue elder", "duel_elder", 1.0, 1.0, false],
}
const KILL_BASE := {"cub": 0.2, "wolf": 1.0, "wolf_alpha": 2.5, "boar": 1.3, "ape": 1.6, "serpent": 1.5, "hawk": 1.7,
	"rogue": 3.0, "caster": 3.5, "rival": 14.0, "elder": 30.0,
	"wolf_king": 30.0, "boar_king": 30.0, "ape_king": 32.0, "serpent_queen": 34.0, "hawk_lord": 36.0}
const MONTH := 30.0

# ---------------------------------------------------------------- creation / saves
static func start_new(cv: Cultivator, seed_val: int, p_slot := "life1") -> Life:
	var l := Life.new()
	l.c = cv
	l.rng.seed = seed_val
	l.slot = p_slot
	current = l
	l.autosave("A new life begins.")
	return l

func to_dict() -> Dictionary:
	return {"cultivator": c.to_dict(), "rng_state": str(rng.state), "density": density,
		"fatigue": _fatigue, "fatigue_day": _fight_fatigue_day}

static func from_dict(d: Dictionary, p_slot: String) -> Life:
	var l := Life.new()
	l.c = Cultivator.from_dict(d.get("cultivator", {}))
	l.rng.state = int(String(d.get("rng_state", "1")))
	l.density = float(d.get("density", 1.0))
	l._fatigue = int(d.get("fatigue", 0))
	l._fight_fatigue_day = float(d.get("fatigue_day", -1000.0))
	l.slot = p_slot
	return l

## Heaven-Defier keeps one ironman save written on every autosave; others autosave to their slot.
func autosave(why := "") -> void:
	var data := {"life": to_dict(), "world": {"day": c.day}, "characters": [c.to_dict()]}
	SaveSystem.save(slot, data)

static func load_life(p_slot: String) -> Life:
	var d := SaveSystem.load_slot(p_slot)
	if d.is_empty() or not d.has("life") or (d["life"] as Dictionary).is_empty():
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
			out.append({"slot": s, "name": cv.get("name", "?"), "alive": cv.get("alive", true),
				"realm": Cultivation.realm_label(int(cv.get("realm", 1)), int(cv.get("layer", 1))),
				"age": (float(cv.get("day", 0.0)) - float(cv.get("birth_day", 0.0))) / Cultivation.DAYS_PER_YEAR})
	return out

# ---------------------------------------------------------------- calendar
static func date_text(day: float) -> String:
	var y := int(floor(day / Cultivation.DAYS_PER_YEAR)) + 1
	var rem := fposmod(day, Cultivation.DAYS_PER_YEAR)
	var m := int(rem / MONTH)
	var seasons := ["Early Spring", "Spring", "Late Spring", "Early Summer", "Summer", "Late Summer",
		"Early Autumn", "Autumn", "Late Autumn", "Early Winter", "Winter", "Late Winter"]
	return "Liufang Year %d, %s, day %d" % [y, seasons[m], int(fposmod(rem, MONTH)) + 1]

## Spend time outside seclusion (fights, rest, travel). Returns false if the cultivator died of old age.
func pass_time(days: float, passive := true) -> bool:
	# living at the cave cultivates on its own (not while away fighting)
	if passive and c.alive:
		var g := Cultivation.gain_per_day(c, density) * Cultivation.PASSIVE_RATE * days
		c.base = minf(c.base + g, c.needed() * 1.5)
		last_passive += g
	c.day += days
	c.injury_days = maxf(0.0, c.injury_days - days)
	return _check_old_age()

var last_passive := 0.0   # passive base gained since the UI last read it

func take_passive() -> float:
	var g := last_passive
	last_passive = 0.0
	return g

func has_sect_store() -> bool:
	return Cultivation.SECT_OF.has(c.origin)

func price(id: String, store: String) -> int:
	if Cultivation.QUICK_PRICES.has(id):
		return int(Cultivation.QUICK_PRICES[id] * (1.0 if store == "sect" else 1.2))
	var it: Dictionary = Cultivation.HUB_ITEMS.get(id, {})
	return int(it.get("cost" if store == "sect" else "market", 0))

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
		# gain for this slice (injury may end inside it; close enough at month resolution)
		var g := Cultivation.gain_per_day(c, density) * step
		var cap := c.needed() * 1.5
		c.base = minf(c.base + g, cap)
		out.gained += g
		c.day += step
		c.injury_days = maxf(0.0, c.injury_days - step)
		c.stats.seclusion_days += step
		out.days += step
		left -= step
		if not _check_old_age():
			out.stop = "death"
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
	var table := [["insight", 0.015], ["deviation", dev], ["beast", 0.010], ["visitor", 0.005]]
	var acc := 0.0
	for e in table:
		acc += float(e[1]) * months
		if r < acc:
			match String(e[0]):
				"insight":
					var b := c.needed() * 0.3
					c.base += b
					if Cultivation.ORIGINS[c.origin].get("seed", false):
						c.seed_mult = minf(4.0, c.seed_mult + 0.15)
					c.add_log("Insight during seclusion (+%d base)." % roundi(b))
					return {"id": "insight", "text": "A flash of insight! +%d base%s" % [roundi(b), " (the black seed stirs)" if Cultivation.ORIGINS[c.origin].get("seed", false) else ""], "stop": false}
				"deviation":
					c.base = maxf(0.0, c.base - c.needed() * 0.1)
					c.injury_days = maxf(c.injury_days, rng.randf_range(30.0, 60.0))
					c.add_log("Qi deviation: injured.")
					return {"id": "deviation", "text": "Qi deviation! Your meridians tear (injured, gains halved).", "stop": false}
				"beast":
					c.add_log("A spirit beast attacked the cave; seclusion broken.")
					return {"id": "beast", "text": "A spirit beast prowls at your cave mouth. Your seclusion is broken.", "stop": true}
				"visitor":
					c.add_log("A sect messenger called you out of seclusion.")
					return {"id": "visitor", "text": "A sect messenger knocks: you are summoned. Your seclusion ends.", "stop": true}
	return {"id": "", "text": "", "stop": false}

# ---------------------------------------------------------------- breakthroughs
func can_minor() -> bool:
	return c.alive and c.bar_full() and not Cultivation.is_peak(c.realm, c.layer)

func can_major() -> bool:
	return c.alive and c.bar_full() and Cultivation.is_peak(c.realm, c.layer) and c.realm == 1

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
		if Cultivation.ORIGINS[c.origin].get("seed", false):
			c.seed_mult = minf(4.0, c.seed_mult + 0.04)
		c.add_log("Broke through to %s." % c.label())
		autosave()
		return {"ok": true, "chance": ch, "text": "Breakthrough! You reach %s." % c.label()}
	c.base = maxf(0.0, c.base - c.needed() * 0.1)
	c.injury_days = maxf(c.injury_days, rng.randf_range(30.0, 90.0))
	c.stats.failed_breakthroughs += 1
	c.flags["bt_fails"] = int(c.flags.get("bt_fails", 0)) + 1
	c.add_log("Breakthrough to the next layer failed; injured.")
	autosave()
	return {"ok": false, "chance": ch, "text": "The breakthrough fails. Qi backlash injures you (gains halved while injured).\nYou learned from it: next attempt +%d%%." % roundi(Cultivation.PITY_STEP * 100.0 * int(c.flags.bt_fails))}

# ---------------------------------------------------------------- items / store
## Beast materials sell at the town market (and are kept for crafting later).
func sell_material(name: String, n := -1) -> int:
	var have := int(c.materials.get(name, 0))
	var k := have if n < 0 else mini(n, have)
	if k <= 0:
		return 0
	var got := k * int(Cultivation.MATERIAL_PRICES.get(name, 3))
	c.materials[name] = have - k
	if int(c.materials[name]) <= 0:
		c.materials.erase(name)
	c.spirit_stones += got
	return got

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
	match id:
		"qi_gathering":
			var b := c.needed() * 0.12
			c.base = minf(c.base + b, c.needed() * 1.5)
			pass_time(1.0)
			c.items[id] -= 1
			return "You refine the pill: +%d base." % roundi(b)
		"layer_pill":
			c.flags["layer_pill"] = true
			c.items[id] -= 1
			return "The pill's warmth settles in your dantian: +15% to your next breakthrough."
		"healing_pill":
			c.injury_days = 0.0
			c.items[id] -= 1
			return "Your meridians knit together. Injury cured."
	return ""

# ---------------------------------------------------------------- fights
## "hunt:hills" -> ["hunt", "hills"]; a bare "hunt"/"king" means Baishou Forest.
static func split_fight(id: String) -> Array:
	var p := id.split(":")
	return [p[0], p[1] if p.size() > 1 else "baishou"]

static func fight_label(id: String) -> String:
	var sp := split_fight(id)
	var kind: String = sp[0]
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

## The ground that suits you now: your realm inside its band, nearest its middle
## (a beast that disturbs your seclusion comes from here).
func home_ground() -> String:
	var best := "baishou"
	var best_d := 1e9
	var you := ladder()
	for g in CombatWorld.GROUNDS:
		var band: Array = CombatWorld.GROUNDS[g].band
		if you < float(band[0]):
			continue
		var d := absf(you - (float(band[0]) + float(band[1])) * 0.5) + (0.0 if you <= float(band[1]) else 100.0)
		if d < best_d:
			best_d = d
			best = g
	return best

## A slain beast king is replaced after about a year.
const KING_RESPAWN := 360.0
func king_alive(ground: String) -> bool:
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
	var stats := {"name": c.name, "power": float(cs.power) * decline * inj, "hp": float(cs.hp) * decline,
		"tier": cs.tier, "realm_name": c.label()}
	# enemies are tuned around a Foundation Early fighter; scale them to this cultivator
	var scale := float(f[3]) * (float(cs.power) / 1.0)
	if kind == "elder":
		scale = 1.0
	var o := {"mode": f[1], "element": c.element(), "form": c.form, "companions": 0, "situational": "none",
		"realm": cs.realm_key, "life": true, "fight": kind, "hero_stats": stats, "enemy_scale": scale,
		"no_boss": bool(f[4]), "combat_items": c.combat_items.duplicate(), "manuals": c.manuals.duplicate(true)}
	if kind == "hunt" or kind == "king":
		var g: Dictionary = CombatWorld.GROUNDS[sp[1]]
		o["fight"] = "%s:%s" % [kind, sp[1]]
		o["ground"] = sp[1]
		o["enemy_scale"] = float(g.hp)      # open world: the ground's beasts keep their level (see CombatWorld.GROUNDS)
	return o

func tribulation_opts() -> Dictionary:
	var o := fight_opts("spar")
	var dmg := {"mortal": 0.7, "cultivator": 1.0, "heaven": 1.3}
	o["mode"] = "tribulation"
	o["fight"] = "tribulation"
	o["enemy_scale"] = 1.0
	o["trib_dmg"] = float(dmg.get(c.difficulty, 1.0))
	o["shadow_power"] = 0.85 if c.difficulty == "mortal" else (0.95 if c.difficulty == "cultivator" else 1.05)
	o["shadow_hp"] = 0.8 if c.difficulty == "mortal" else 1.0
	return o

## Apply a fight's outcome. Returns lines for the result panel.
func apply_fight(r: Dictionary) -> Array:
	var lines := []
	var id: String = r.get("fight", "")
	if id == "tribulation":
		return apply_tribulation(r)
	var result: String = r.get("result", "retreat")
	var won := result == "victory"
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
	var base := c.needed() * share * clampf(k / 8.0, 0.25, 1.25) * danger * (1.0 if won else 0.35)   # M1a.2: 3 packs per hunt
	base *= float(Cultivation.ORIGINS[c.origin].get("harvest", 1.0)) * pow(0.6, _fatigue)
	c.base = minf(c.base + base, c.needed() * 1.5)
	var stones := int(r.get("spirit_stones", 0)) + 20 * int(r.get("cores", 0))
	c.spirit_stones += stones
	c.manuals = r.get("manuals", c.manuals)
	c.combat_items = r.get("combat_items", c.combat_items)
	lines.append(("Victory!" if won else ("You retreat." if result == "retreat" else "Defeated.")) + "  Battle insight: +%d base%s" % [roundi(base), "  (fatigued: rest between fights)" if _fatigue > 0 else ""])
	if stones > 0:
		lines.append("Spirit stones +%d (beast cores sold)" % stones)
	var mats: Dictionary = r.get("materials", {})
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
		c.flags["king_kills_" + sp[1]] = int(c.flags.get("king_kills_" + sp[1], 0)) + 1
		lines.append("The %s is slain. A new king will claim %s in about a year." % [
			CombatWorld.ENEMIES[CombatWorld.GROUNDS[sp[1]].king].name, CombatWorld.GROUNDS[sp[1]].name])
	var days := 0.25
	if not won and result != "retreat":
		var inj := rng.randf_range(30.0, 90.0)
		c.injury_days = maxf(c.injury_days, inj)
		days += 3.0
		lines.append("You are injured (%d days to recover; gains halved meanwhile)." % roundi(inj))
	elif float(r.get("hp_frac", 1.0)) < 0.3:
		c.injury_days = maxf(c.injury_days, 15.0)
		lines.append("Badly hurt: 15 days of light injury.")
	c.add_log("%s: %s." % [fight_label(id), result])
	var alive_after := pass_time(0.25, false)   # the hunt itself: away from the cave
	if alive_after and days > 0.25:
		alive_after = pass_time(days - 0.25)
	if alive_after:
		autosave()
	return lines

func apply_tribulation(r: Dictionary) -> Array:
	var lines := []
	c.stats.tribulations += 1
	c.items["foundation_pill"] = maxi(0, int(c.items.get("foundation_pill", 0)) - 1)
	c.heaven_attention += 10.0
	if r.get("result", "") == "victory":
		c.realm = 2
		c.layer = 0
		c.base = 0.0
		if Cultivation.ORIGINS[c.origin].get("seed", false):
			c.seed_mult = minf(4.0, c.seed_mult + 1.0)
		c.add_log("Survived the Heavenly Tribulation: Foundation Establishment! Lifespan now %d." % roundi(c.lifespan()))
		lines.append("You survive the Heavenly Tribulation and reach Foundation Establishment!")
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
				lines.append("Your foundation cracks: you fall back to Qi Condensation 12.")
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
	c.add_log("Failed the Foundation tribulation.")
	if c.alive:
		autosave()
	return lines

# ---------------------------------------------------------------- death
func die(cause: String) -> void:
	if not c.alive:
		return
	c.alive = false
	c.cause_of_death = cause
	c.add_log("Died: %s." % cause)
	autosave()
