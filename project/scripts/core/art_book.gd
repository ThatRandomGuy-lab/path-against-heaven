class_name ArtBook
extends RefCounted
## DESIGN/44: aptitudes, the arts you have learned, their mastery, and where new ones are found.
## State: c.arts = {art id: practice points}, c.apt = {weapon: 0..100}, c.apt_born = the same at birth (sets the limit).
## Elements are aptitudes too: their value is the purity of the spiritual root (Talents).

const WEAPONS := ["sword", "saber", "spear", "fist", "palm", "finger"]
const CALLED := {"sword": "sword cultivator 剑修", "saber": "saber cultivator 刀修", "spear": "spear cultivator 枪修", "fist": "fist cultivator 拳修",
	"palm": "palm cultivator 掌修", "finger": "finger cultivator 指修", "spell": "spell cultivator 法修"}
const GROW := 30.0            # an aptitude can rise this far above its birth
const WALLS := [60.0, 80.0]   # here it stands still until something happens (a master, an insight, a great fight)

## art: [who teaches it ("" = anybody), price in spirit stones (0 = never sold), contribution, lowest rank or "", grade]
const WHERE := {
	"flame_qi": ["", 25, 0, "", "common"], "flowing_qi": ["", 25, 0, "", "common"], "sharp_qi": ["", 25, 0, "", "common"],
	"green_qi": ["", 25, 0, "", "common"], "heavy_qi": ["", 25, 0, "", "common"],
	"fan": ["", 30, 0, "", "common"], "qi_barrier": ["", 40, 0, "", "common"], "heal": ["", 60, 0, "", "common"], "sword_rain": ["", 70, 0, "", "common"],
	"spike": ["", 80, 0, "", "common"], "mountain_drop": ["", 45, 0, "", "common"], "cloud_step": ["", 20, 0, "", "common"],
	"swords": ["Qingxu Sect", 0, 25, "outer", "sect"], "sword_wall": ["Qingxu Sect", 0, 40, "outer", "sect"], "returning_crane": ["Qingxu Sect", 0, 15, "servant", "sect"],
	"still_mountain": ["Qingxu Sect", 0, 30, "servant", "sect"], "crane_step": ["Qingxu Sect", 0, 25, "outer", "sect"], "sword_storm": ["Qingxu Sect", 0, 120, "inner", "sect"],
	"frost_ring": ["Xuanji Sect", 0, 30, "outer", "sect"], "blink": ["Xuanji Sect", 0, 45, "outer", "sect"], "thunder": ["Xuanji Sect", 0, 120, "inner", "sect"],
	"summon_beast": ["", 0, 0, "", "rare"], "spear_halo": ["", 0, 0, "", "rare"], "ink_domain": ["", 0, 0, "", "rare"],
}
const HINT := {"summon_beast": "The Silvermane Wolf King is said to guard a horn that calls a spirit wolf.", "spear_halo": "An old shrine in the hills of Qinghe is said to hide it.",
	"ink_domain": "It comes to those who reach Foundation Establishment."}
## The markets that sell jade slips, and what they have.
const SLIPS := {"willow": ["cloud_step", "fan", "qi_barrier"], "camp": ["mountain_drop", "fan", "qi_barrier"],
	"qinghe": ["flame_qi", "flowing_qi", "sharp_qi", "green_qi", "heavy_qi", "fan", "qi_barrier", "heal", "mountain_drop"],
	"cloudmist": ["flame_qi", "flowing_qi", "sharp_qi", "green_qi", "heavy_qi", "heal", "spike", "sword_rain"], "puppet": ["spike", "sword_rain", "heal"],
	"wanbao": ["flame_qi", "flowing_qi", "sharp_qi", "green_qi", "heavy_qi", "fan", "qi_barrier", "heal", "sword_rain", "spike", "mountain_drop"]}
const FIRST := {"fire": "flame_qi", "water": "flowing_qi", "metal": "sharp_qi", "wood": "green_qi", "earth": "heavy_qi",
	"lightning": "sharp_qi", "ice": "flowing_qi", "wind": "green_qi", "blood": "flame_qi", "poison": "green_qi", "magma": "heavy_qi", "gravity": "heavy_qi",
	"illusion": "flowing_qi", "dark": "flowing_qi", "light": "flame_qi", "space": "sharp_qi", "time": "sharp_qi", "chaos": "heavy_qi", "none": "fan"}

## Mastery: name, points needed, damage, share of the Qi cost, what it adds.
const STEPS := [["Minor mastery 小成", 0, 1.0, 1.0, "the simple form"], ["Standard mastery 中成", 60, 1.12, 0.95, "stronger and wider"],
	["Great mastery 大成", 220, 1.28, 0.9, "one more strike"], ["Perfection 圆满", 600, 1.45, 0.8, "a sign appears in the sky, and it is ready sooner"]]
const PER_FIGHT := 14         # more practice than this no fight gives

# ---------------------------------------------------------------- birth
## Aptitudes from dice of their own, so a life's other rolls stay as they were.
static func born(seed_text: String) -> Dictionary:
	var r := RandomNumberGenerator.new()
	r.seed = hash("apt|" + seed_text)
	var out := {}
	for w in WEAPONS:
		out[w] = snappedf(clampf(r.randfn(32.0, 13.0), 5.0, 70.0), 0.1)
	var best: String = WEAPONS[r.randi() % WEAPONS.size()]   # everybody is made for something
	out[best] = snappedf(clampf(maxf(float(out[best]), 45.0) + r.randf_range(4.0, 20.0), 0.0, 78.0), 0.1)
	return out

static func best(apt: Dictionary) -> String:
	var out := "sword"
	for w in WEAPONS:
		if float(apt.get(w, 0.0)) > float(apt.get(out, 0.0)):
			out = w
	return out

## A new life: the strongest weapon and the strongest element decide how it begins.
static func start(c: Cultivator, apt := {}) -> void:
	c.apt = apt.duplicate() if not apt.is_empty() else born("%s|%s|%s" % [c.name, c.birth_day, str(c.root)])
	c.apt_born = c.apt.duplicate()
	c.form = best(c.apt)
	c.arts = {FIRST.get(c.element(), "fan"): 0.0, "cloud_step": 0.0}
	c.sets = Arts.empty_sets(FIRST.get(c.element(), "fan"))

## A life from before this system keeps everything it could do.
static func adopt(c: Cultivator) -> void:
	if c.apt.is_empty():
		c.apt = born("%s|%s|%s" % [c.name, c.birth_day, str(c.root)])
		var b := best(c.apt)
		var v: float = c.apt[b]
		c.apt[b] = c.apt.get(c.form, 32.0)
		if c.form in WEAPONS:
			c.apt[c.form] = v
		c.apt_born = c.apt.duplicate()
	if c.arts.is_empty():
		for id in Arts.OLD:
			c.arts[id] = 0.0
		c.flags["old_arts"] = true

# ---------------------------------------------------------------- knowing
static func knows(c: Cultivator, id: String) -> bool:
	return c.arts.has(id)

static func known(c: Cultivator, kind: String) -> Array:
	return Arts.LEARNED[kind].filter(func(id): return c.arts.has(id))

static func learn(c: Cultivator, id: String, quiet := false) -> bool:
	if c.arts.has(id) or not Arts.TECH.has(id):
		return false
	c.arts[id] = 0.0
	var kind := String(Arts.TECH[id].slot)
	for st in c.sets:   # the first free slot takes it, so that a new art is at hand
		if kind == "skill":
			for k in ["t0", "t1", "t2", "t3"]:
				if Arts.in_slot(st, k) == "" and not id in (st.techs as Array):
					Arts.put_slot(st, k, id)
					break
		elif String(st.get(kind, "")) == "":
			st[kind] = id
	if not quiet:
		c.add_log("Learned an art: %s." % Arts.TECH[id].name, true)
	return true

## From which Layer or realm a slot is open: "" when it is.
static func shut(c: Cultivator, key: String) -> String:
	if c.realm >= 2 or (bool(c.flags.get("old_arts", false)) and key in ["t0", "t1", "t2", "divine", "move"]):
		return ""
	match key:
		"t1": return "" if c.layer >= 3 else "from the 3rd Layer"
		"t2": return "" if c.layer >= 7 else "from the 7th Layer"
		"t3", "mystic", "divine": return "from Foundation Establishment"
	return ""

## The sets as a fight may use them: nothing unknown, nothing in a closed slot.
static func usable(c: Cultivator) -> Array:
	var out: Array = c.sets.duplicate(true)
	for st in out:
		for s in Arts.SLOTS:
			var id := Arts.in_slot(st, s[0])
			if id != "" and (not c.arts.has(id) or shut(c, s[0]) != ""):
				Arts.clear_slot(st, s[0])
		if String(st.move) == "":
			st.move = "cloud_step"
	return out

# ---------------------------------------------------------------- mastery
static func step(points: float) -> int:
	var out := 0
	for i in STEPS.size():
		if points >= float(STEPS[i][1]):
			out = i
	return out

static func step_of(c: Cultivator, id: String) -> int:
	return step(float(c.arts.get(id, 0.0)))

## Points until the next step ("" at Perfection).
static func to_go(c: Cultivator, id: String) -> String:
	var i := step_of(c, id)
	return "" if i >= STEPS.size() - 1 else "%d / %d" % [int(c.arts.get(id, 0.0)), int(STEPS[i + 1][1])]

## How fast this life learns an art of this kind: 0.6 to 1.5, from Comprehension and the weapon in the hand.
static func pace(c: Cultivator) -> float:
	return clampf(1.0 + 0.012 * Attributes.d(c.attr("comprehension")) + (float(c.apt.get(c.form, 35.0)) - 35.0) / 120.0, 0.6, 1.6)

## Practice in days of seclusion, or strikes in a fight. Returns the lines worth telling.
static func practise(c: Cultivator, id: String, points: float) -> Array:
	if not c.arts.has(id):
		return []
	var was := step_of(c, id)
	c.arts[id] = snappedf(minf(float(c.arts[id]) + points * pace(c), 9999.0), 0.01)
	var now := step_of(c, id)
	if now == was:
		return []
	c.add_log("%s reached %s." % [Arts.TECH[id].name, STEPS[now][0]], now == 3)
	return ["%s: %s! Now %s." % [Arts.TECH[id].name, STEPS[now][0], STEPS[now][4]]]

## After a fight: every art you used, and the weapon in your hand.
static func after_fight(c: Cultivator, casts: Dictionary, won: bool, strong: bool) -> Array:
	var out := []
	for id in casts:
		out.append_array(practise(c, id, minf(float(casts[id]), PER_FIGHT) * (1.0 if won else 0.6)))
	out.append_array(train(c, c.form, 0.35 if won else 0.2, strong and won))
	return out

## An aptitude grows by use, half as fast below 30, never past its limit, and stops at a wall until something opens it.
static func train(c: Cultivator, w: String, n: float, opens := false) -> Array:
	if not c.apt.has(w):
		return []
	var v: float = c.apt[w]
	var top := minf(100.0, float(c.apt_born.get(w, v)) + GROW + float(c.flags.get("apt_gift_" + w, 0.0)))
	for wall in WALLS:
		if v >= wall - 0.001 and v < wall + 0.05 and not opens:
			return []
	var to := minf(top, v + n * (0.5 if v < 30.0 else 1.0) + (0.1 if opens else 0.0))
	for wall in WALLS:
		if v < wall and to >= wall:
			to = wall
			if v < wall - 0.001:
				c.apt[w] = wall
				return ["Your %s aptitude stands before a wall (%d). A fight against somebody stronger, a master or an insight can break it." % [w, int(wall)]]
	c.apt[w] = snappedf(to, 0.01)
	return []

## What the aptitude does to your strikes: -10% to +20%.
static func strike(c: Cultivator) -> float:
	return clampf(0.9 + 0.3 * float(c.apt.get(c.form, 33.0)) / 100.0, 0.9, 1.2)

# ---------------------------------------------------------------- where to learn
## [{id, cost, unit ("stones"/"cp"), why (""= can be learned now)}] sold by this market or taught by your sect.
static func slips(l: Life, market: String) -> Array:
	return SLIPS.get(market, []).filter(func(id): return not l.c.arts.has(id)).map(func(id):
		var cost := int(WHERE[id][1])
		return {"id": id, "cost": cost, "unit": "stones", "why": "" if l.c.spirit_stones >= cost else "needs %d spirit stones" % cost})

static func taught(l: Life) -> Array:
	var out := []
	for id in WHERE:
		if String(WHERE[id][0]) != l.c.sect or l.c.sect == "" or l.c.arts.has(id):
			continue
		var why := ""
		if Cultivation.rank_order(l.c.rank) < Cultivation.rank_order(String(WHERE[id][3])):
			why = "only from the rank of %s" % Cultivation.rank_name(String(WHERE[id][3])).to_lower()
		elif l.c.contribution < int(WHERE[id][2]):
			why = "needs %d contribution" % int(WHERE[id][2])
		out.append({"id": id, "cost": int(WHERE[id][2]), "unit": "cp", "why": why})
	return out

static func buy(l: Life, row: Dictionary) -> String:
	if row.why != "" or l.c.arts.has(row.id):
		return ""
	if row.unit == "cp":
		MissionHall.add_cp(l, -int(row.cost))
	else:
		l.c.spirit_stones -= int(row.cost)
	learn(l.c, row.id)
	return "The jade slip grows warm against your forehead, and its words sink into your mind. You have learned %s!" % Arts.TECH[row.id].name

## One line on where an art can be found, for the page of techniques.
static func where(id: String) -> String:
	if HINT.has(id):
		return HINT[id]
	var w: Array = WHERE.get(id, ["", 0, 0, "", ""])
	if String(w[0]) != "":
		return "Taught in the %s from the rank of %s, %d contribution." % [w[0], Cultivation.rank_name(String(w[3])).to_lower(), int(w[2])]
	var at := SLIPS.keys().filter(func(m): return id in SLIPS[m]).map(func(m): return String(WorldMap.MARKETS[m].name))
	return "Sold as a jade slip (%d spirit stones): %s." % [int(w[1]), ", ".join(at)]

## Foundation Establishment: nobody stands there without a great art. The weapon decides which one comes.
static func foundation(c: Cultivator) -> Array:
	var out := []
	if known(c, "divine").is_empty():
		var id: String = {"sword": "sword_storm", "saber": "sword_storm", "spear": "spear_halo"}.get(c.form, "thunder")
		learn(c, id, true)
		out.append("While your foundation settles, you see it before you: %s! You have comprehended a divine art (key F)." % Arts.TECH[id].name)
	if known(c, "mystic").is_empty():
		learn(c, "ink_domain", true)
		out.append("Your Qi now reaches beyond your body. You have comprehended the %s (key G)." % Arts.TECH.ink_domain.name)
	return out
