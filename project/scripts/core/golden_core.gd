class_name GoldenCore
extends RefCounted
## DESIGN/39 part G: the two great steps after Foundation: the Golden Core 金丹 and the Nascent Soul 元婴. What they need,
## how good your core would be, the storms of their tribulations, what happens afterwards. State: Cultivator.core
## (0 = none, 9 = Ninth Grade 九品 … 1 = First Grade 一品). Every number and every name of a core that the game shows
## comes from here.

## [name, best grade, worst grade, power and Vitality, cultivation speed]
const KINDS := [["Heavenly", 1, 1, 1.25, 1.3], ["Golden", 2, 3, 1.12, 1.15], ["Clear", 4, 6, 1.0, 1.0], ["Dull", 7, 9, 0.9, 0.9]]
## The quality a core needs for the First Grade, the Second … the Eighth. Below the last it is of the Ninth.
const QUALITY := [72, 56, 44, 32, 20, 8, -5, -20]
const FROM_FOUNDATION := [-16.0, -8.0, 0.0, 10.0, 20.0]   # Cracked … Perfect
const FROM_HALO := 15.0        # a Core-Condensing Pill with a pill halo 丹晕
const LUCK := 10.0
const SOUL_HEART := 40.0       # Dao Heart you need for a Nascent Soul
const HALO_CALM := 0.85        # a Soul-Birth Pill with a halo: your heart demon is weaker
## The two steps, by the realm you stand in.
const STEPS := {
	2: {"to": 3, "pill": "core_pill", "attention": 20.0, "rest": 30.0},
	3: {"to": 4, "pill": "soul_pill", "attention": 30.0, "rest": 90.0},
}
## The lightning, by the realm you want to reach: waves, seconds of each, one bolt as a share of your Vitality, how many
## fall together in the last wave, the pause between two falls in the first and in the last wave.
const STORMS := {
	2: {"title": "Foundation Establishment Tribulation", "waves": 3, "len": 11.0, "bolt": 0.05, "most": 3, "gap": [1.2, 0.8]},
	3: {"title": "Core Formation Tribulation", "waves": 6, "len": 9.5, "bolt": 0.03, "most": 4, "gap": [1.1, 0.75]},
	4: {"title": "Nascent Soul Tribulation", "waves": 9, "len": 8.5, "bolt": 0.022, "most": 4, "gap": [1.05, 0.7]},
}
const COUNT := ["no", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten"]
## How every great step (Foundation too) remakes body and spirit: attributes, and what all the others get.
const GROWTH := {"body": 6.0, "soul": 6.0, "divine_sense": 10.0}
const GROWTH_REST := 3.0
## Years a failed attempt costs, by difficulty (Foundation: 1 to 3, 3 to 10, 5).
const LOST := {"mortal": [3.0, 8.0], "cultivator": [8.0, 20.0], "heaven": [15.0, 15.0]}
const STAGE_BACK := 0.35       # on Cultivator: how often you also fall back one stage
## The later bars hold decades. What fills a share of the bar at once (a flash of insight, a fight, a pill, a lesson) is
## counted on a bar of at most this size: the one of Foundation Establishment, Middle Stage. So nothing changes up to there.
const FULL_SHARE := 6400.0
## And from Core Formation on, fights, pills and lessons made for weaker people give only this part of it.
const LESSON := 0.2
## The people of event fights grow with you; your attributes grow faster. This keeps the fights as hard as in Foundation.
const FOES := {3: 1.1, 4: 1.2}

# ---------------------------------------------------------------- the core
static func kind(grade: int) -> Array:
	for k in KINDS:
		if grade >= int(k[1]) and grade <= int(k[2]):
			return k
	return KINDS[2]   # no core: every factor is 1

static func power(c: Cultivator) -> float:
	return float(kind(c.core)[3]) if c.realm >= 3 else 1.0

static func speed(c: Cultivator) -> float:
	return float(kind(c.core)[4]) if c.realm >= 3 else 1.0

## The bar a flash of insight (or a Qi deviation) is counted on.
static func insight_bar(c: Cultivator) -> float:
	return minf(c.needed(), FULL_SHARE)

## The bar a fight, a pill, a lesson or an offering is counted on.
static func lesson_bar(c: Cultivator) -> float:
	return insight_bar(c) * (LESSON if c.realm >= 3 else 1.0)

## The same for the bar of a cultivator you devour (Demonic).
static func victim_bar(c: Cultivator, realm: int, layer: int) -> float:
	return minf(Cultivation.base_needed(realm, layer), FULL_SHARE) * (LESSON if c.realm >= 3 else 1.0)

## "Clear Core, 5th Grade"
static func title(grade: int) -> String:
	return "%s Core, %s Grade" % [kind(grade)[0], Cultivation.ordinal(grade)]

static func effect(grade: int) -> String:
	return "power and Vitality ×%.2f · cultivation speed ×%.2f" % [float(kind(grade)[3]), float(kind(grade)[4])]

## "Body +6, Soul +6, Divine Sense +10, every other attribute +3"
static func growth_text() -> String:
	return ", ".join(GROWTH.keys().map(func(k): return "%s +%d" % [Attributes.NAME[k], int(GROWTH[k])])) + ", every other attribute +%d" % int(GROWTH_REST)

## What stands beside your realm: the grade of your Foundation, from Core Formation on that of your core ("" before both).
static func badge(c: Cultivator, long := false) -> String:
	if c.realm >= 3 and c.core > 0:
		return title(c.core) if long else "%s-Grade Core" % Cultivation.ordinal(c.core)
	if c.foundation < 0:
		return ""
	return Cultivation.FOUNDATION[c.foundation] + (" Foundation" if long else "")

# ---------------------------------------------------------------- what it needs
## The step you stand before at the Peak of Foundation Establishment or Core Formation ({} anywhere else).
static func step(c: Cultivator) -> Dictionary:
	return STEPS[c.realm] if STEPS.has(c.realm) and Cultivation.is_peak(c.realm, c.layer) else {}

## The end of the road in version 1.
static func at_end(c: Cultivator) -> bool:
	return c.realm >= 4 and Cultivation.is_peak(c.realm, c.layer)

## Is it time for one of the two steps? (The pill and the heart are asked for in missing().)
static func ready(c: Cultivator) -> bool:
	return c.alive and c.bar_full() and not step(c).is_empty()

## What you still lack, one sentence each. Empty = you can begin.
static func missing(c: Cultivator) -> Array:
	var out := []
	var s := step(c)
	if s.is_empty():
		return out
	if not c.bar_full():
		out.append("Your cultivation bar is not full yet (%d / %d)." % [roundi(c.base), roundi(c.needed())])
	if int(c.items.get(s.pill, 0)) <= 0:
		out.append("You have no %s. %s" % [Cultivation.HUB_ITEMS[s.pill].name, WHERE[s.pill]])
	if int(s.to) == 4 and c.attr("dao_heart") < SOUL_HEART:
		out.append("Your heart is not settled: you need Dao Heart %d, and yours is %d. Dao Contemplation (Training) and Pure Heart Pills make it stronger." % [roundi(SOUL_HEART), floori(c.attr("dao_heart"))])
	return out

const WHERE := {
	"core_pill": "No shop sells it. The recipe lies hidden in the Fallen Immortal's Cave Abode, and every few years the Jade Hammer Auction House in Qinghe City sells one such pill.",
	"soul_pill": "No shop sells it, and most cultivators die without ever seeing one. The recipe lies hidden in the Blood Altar Secret Realm. Perhaps once in thirty years the Jade Hammer Auction House in Qinghe City sells one.",
}

## What a pill halo does for the Nascent Soul: a weaker heart demon (Life.heart_demon_mult).
static func calm(c: Cultivator) -> float:
	return HALO_CALM if int(step(c).get("to", 0)) == 4 and Craft.fine(c, "soul_pill") > 0 else 1.0

## What a failed attempt costs on your difficulty.
static func risk(c: Cultivator) -> String:
	var y: Array = LOST.get(c.difficulty, LOST.cultivator)
	match c.difficulty:
		"mortal": return "injures you and costs %d–%d years" % [int(y[0]), int(y[1])]
		"heaven": return "can kill you"
	return "severely injures you, costs %d–%d years and may throw you back one stage" % [int(y[0]), int(y[1])]

## One line for the Peak of a realm.
static func peak_text(c: Cultivator) -> String:
	match c.realm:
		2: return "Peak of Foundation Establishment: a Golden Core needs a Core-Condensing Pill and the Heavenly Tribulation."
		3: return "Peak of Core Formation: a Nascent Soul needs a Soul-Birth Pill, Dao Heart %d and the Heavenly Tribulation." % roundi(SOUL_HEART)
		4: return "Peak of the Nascent Soul: above you is only the sky that Heaven has closed."
	return "Peak of Qi Condensation: Foundation Establishment needs a Foundation Pill and the Heavenly Tribulation."

## The lifespan you would have after the step you stand before, to the nearest ten years.
static func next_lifespan(c: Cultivator) -> int:
	return roundi(c.lifespan() * Cultivation.lifespan(c.realm + 1) / Cultivation.lifespan(c.realm) / 10.0) * 10

## The Breakthrough page of a great step: [[text, "" | "plain" | "note" | "small" | "good" | "bad"], ...], from top to bottom.
static func page(l: Life) -> Array:
	var c := l.c
	var s := step(c)
	var out := []
	if at_end(c):
		out.append(["You stand at the Peak of the Nascent Soul, and there is no teacher left who could show you the next step. Above you is only the sky that Heaven has closed.", ""])
		out.append(["Here the road of cultivation ends for now, but your life goes on. You still have %d years, and the world has not forgotten your name." % maxi(0, floori(c.years_left())), "note"])
		return out
	if s.is_empty():
		return out
	var waves: String = COUNT[int(storm(c).waves)]
	if int(s.to) == 3:
		out.append(["You stand at the Peak of Foundation Establishment. To form your Golden Core you must swallow a Core-Condensing Pill and face the Heavenly Tribulation: %s waves of lightning, then your own heart demon. After that you can live for about %d years." % [waves, next_lifespan(c)], ""])
	else:
		out.append(["You stand at the Peak of Core Formation. To give birth to your Nascent Soul you must swallow a Soul-Birth Pill and face the Heavenly Tribulation: %s waves of lightning. Then comes your heart demon, and this time it is you, at the age of your first step. After that you can live for about %d years." % [waves, next_lifespan(c)], ""])
	out.append(["On %s difficulty a failure %s. The pill is used up in any case." % [{"mortal": "Mortal", "cultivator": "Cultivator", "heaven": "Heaven-Defier"}.get(c.difficulty, c.difficulty.capitalize()), risk(c)], "plain"])
	if int(s.to) == 3:
		var fc := forecast(l)
		var g := int(fc.grade)
		out.append(["Your core, if formed now: %s (%s). Its quality is %s before luck ±%d: %s.%s" % [title(g), effect(g), Cultivation.num(roundi(float(fc.score))), roundi(LUCK), fc.text,
			" There is no higher grade." if g == 1 else " The %s Grade begins at %s." % [Cultivation.ordinal(g - 1), Cultivation.num(int(QUALITY[g - 2]))]], "note"])
		out.append(["Better: let your bar overfill (up to 150%), steady your Dao Heart, use a pill with a pill halo, go where the Qi is dense, and never begin while you are injured. A better foundation carries a better core (Foundation-Mending Pill).", "small"])
	else:
		out.append([("Your core stays what it is: %s. " % title(c.core) if c.core > 0 else "") + "The Nascent Soul adds: %s." % growth_text(), "note"])
		out.append(["Better: light Heart-Calming Incense and steady your Dao Heart, for both weaken your heart demon. The higher your Soul, the deeper you cut it. A pill with a pill halo calms it too. Never begin while you are injured.", "small"])
	var hd := l.heart_demon_mult()
	out.append(["Your heart demon will be ×%.2f as strong (Dao Heart %d%s)." % [hd, roundi(c.attr("dao_heart")), ", incense lit" if c.flags.get("incense", false) else ""], "bad" if hd > 1.0 else "good"])
	return out

# ---------------------------------------------------------------- how good the core would be
static func grade_of(score: float) -> int:
	for i in QUALITY.size():
		if score >= float(QUALITY[i]):
			return i + 1
	return 9

## Your core if you condensed it now, before luck: {score, parts: [[label, points]], text, grade}. Everything that makes a
## Foundation better or worse (heart, wounds, the overfilled bar, the Qi of the place) counts here too.
static func forecast(l: Life) -> Dictionary:
	var parts: Array = [["%s Foundation" % Cultivation.FOUNDATION[maxi(l.c.foundation, 0)], FROM_FOUNDATION[maxi(l.c.foundation, 0)]]]
	parts.append_array(l.foundation_forecast().parts)
	if Craft.fine(l.c, "core_pill") > 0:
		parts.append(["pill halo", FROM_HALO])
	var score := 0.0
	var txt := []
	for p in parts:
		score += float(p[1])
		if absf(float(p[1])) >= 0.5:
			txt.append("%s %s" % [p[0], Cultivation.signed(roundi(float(p[1])))])
	return {"score": score, "parts": parts, "text": ", ".join(txt) if not txt.is_empty() else "nothing special", "grade": grade_of(score)}

# ---------------------------------------------------------------- the tribulation
## The storm that waits for you now (CombatWorld reads it from opts.trib).
static func storm(c: Cultivator) -> Dictionary:
	return STORMS[clampi(c.realm + 1, 2, 4)]

## What the tribulation of a great step has beyond that of Foundation.
static func add_opts(l: Life, o: Dictionary) -> void:
	o["trib"] = storm(l.c)
	if l.c.realm == 3:
		# you at the age of your first step: the youth's face and figure, in the clothes of that time
		o["child"] = Looks.fighter(l.c.person(), 15.0, l.c.lifespan(), "", "none")

## After the tribulation of a great step. Returns lines for the result panel.
static func apply(l: Life, r: Dictionary) -> Array:
	var c := l.c
	var s: Dictionary = STEPS[c.realm]
	var pill := String(s.pill)
	var lines := []
	var fc := forecast(l)   # with the pill still in your hand, and before the bar is empty
	c.stats.tribulations += 1
	Craft.swallow(c, pill)
	c.items[pill] = maxi(0, int(c.items.get(pill, 0)) - 1)
	c.heaven_attention += float(s.attention)
	c.flags.erase("incense")
	if r.get("result", "") == "victory":
		_rise(l, s, fc, lines)
	else:
		_fall(l, s, String(r.get("result", "")), lines)
	if c.alive:
		l.autosave()
	return lines

static func _rise(l: Life, s: Dictionary, fc: Dictionary, lines: Array) -> void:
	var c := l.c
	c.realm = int(s.to)
	c.layer = 0
	c.base = 0.0
	c.flags.erase("bt_fails")
	if c.realm == 3:
		var luck := l.rng.randf_range(-LUCK, LUCK) + 0.5 * Attributes.d(c.fortune)
		c.core = grade_of(float(fc.score) + luck)
		lines.append("The last lightning dies away. The sea of Qi in your dantian turns slower and slower, until only a single golden drop is left. It hardens, and it shines like a small sun. Your Golden Core 金丹 is born!")
		lines.append("It is a %s (quality %s: %s; luck %s)." % [title(c.core), Cultivation.num(roundi(float(fc.score) + luck)), fc.text, Cultivation.signed(roundi(luck))])
		lines.append("From now on: %s." % effect(c.core))
	else:
		lines.append("The last lightning dies away, and it becomes very still. In your dantian the Golden Core breaks open, and in its light sits a tiny figure with your own face. It opens its eyes, and you see the world through them. Your Nascent Soul 元婴 is born!")
	lines.append_array(l.grow_major())
	if String(c.physique.get("id", "")) == "thunder_body":
		c.base = c.needed() * 0.5
		lines.append("Your Thunder Body drinks the tribulation's lightning: half of your next bar is already full.")
	SectExam.on_major_breakthrough(l)
	if c.sect != "" and c.rank in ["servant", "outer", "inner"]:   # nobody lets a Golden Core sweep the stairs
		c.rank = "core"
		lines.append("The bells of the %s ring for you. You are a core disciple now." % c.sect)
	if c.sect != "":
		Sects.praise(l, c.sect, 3.0 * c.realm)
	Deeds.add(l, "rise", "me", "", 4.0, 14.0 + 12.0 * c.realm)["whom"] = Cultivation.REALMS[c.realm]   # and the world hears of it
	Souls._push(l, c.day, 60.0 + 20.0 * c.realm, "%s has reached %s." % [c.name, Cultivation.REALMS[c.realm]], "")
	c.add_log("Survived the Heavenly Tribulation: %s%s! Lifespan now %d." % [Cultivation.REALMS[c.realm], ", a " + title(c.core) if c.realm == 3 else "", roundi(c.lifespan())], true)
	lines.append("Your lifespan extends to %d years. %s" % [roundi(c.lifespan()), "Whoever stands in Foundation Establishment will bow to you and call you Senior." if c.realm == 3 else "Even the heads of the great sects will rise from their seats when you enter."])
	l.pass_time(float(s.rest))

static func _fall(l: Life, s: Dictionary, result: String, lines: Array) -> void:
	var c := l.c
	var to_core := int(s.to) == 3
	c.add_log("Failed the %s tribulation." % Cultivation.REALMS[int(s.to)], true)
	if c.difficulty == "heaven" and result in ["defeat", "captured"]:
		l.die("the Heavenly Tribulation")
		lines.append("Heaven's lightning takes your life.")
		return
	lines.append("The golden drop in your dantian scatters before it can harden. Pain runs through all your meridians, and you fall." if to_core else "Your Golden Core trembles and cracks, but nothing is born from it. Pain runs through all your meridians, and you fall.")
	var span: Array = LOST.get(c.difficulty, LOST.cultivator)
	var years := l.rng.randf_range(float(span[0]), float(span[1]))
	c.base = c.needed() * (0.6 if c.difficulty == "mortal" else 0.4)
	if c.difficulty == "cultivator" and l.rng.randf() < STAGE_BACK:
		c.layer -= 1
		c.base = c.needed() * 0.5
		lines.append("The lightning has shaken the root of your cultivation: you fall back to %s." % c.label())
	if String(c.physique.get("id", "")) == "heaven_envied":
		years += 5.0
		lines.append("Heaven's jealous lightning finds the flaw in your body, and five more years are lost.")
	l.pass_time(years * Cultivation.DAYS_PER_YEAR)
	if not c.alive:
		lines.append("Your lifespan runs out before your wounds have healed.")
		return
	c.injury_days = {"mortal": 60.0, "heaven": 180.0}.get(c.difficulty, 120.0)
	lines.append("You survive, but it takes %d years before you can cultivate again. The %s is used up." % [roundi(years), Cultivation.HUB_ITEMS[s.pill].name])
