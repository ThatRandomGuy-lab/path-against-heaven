class_name Demonic
extends RefCounted
## M1b.2b demonic path (DESIGN/13 §4): spoils after a fight (spare, capture, devour, plunder), blood sacrifice,
## root / physique / bone / eye grafts, the Soul-Transfer Lamp escape from death, and the costs: karma, impurity,
## Heaven's attention, infamy (bounty hunters). Any start can walk it; the Xuesha start begins with the sutra.
## Genre violence with consequences; no sexual content here (the 18+ / dark toggles are unchanged).

const ARTS := {
	"sutra_blood": {"name": "Blood Devouring Sutra", "item": "blood_sutra", "unlocks": "Devour and Blood Sacrifice; +40% battle insight"},
	"canon_graft": {"name": "Heaven-Stealing Graft Canon", "item": "graft_canon", "unlocks": "Plunder a spiritual root, physique, bone or eyes"},
	"lamp_art": {"name": "Soul-Transfer Lamp Art", "item": "lamp_scroll", "unlocks": "Escape death into a captive's body"},
}

static func knows(c: Cultivator, art: String) -> bool:
	return bool(c.flags.get(art, false))

static func karma(l: Life, delta: float) -> void:
	l.c.karma = clampf(l.c.karma + delta, -100.0, 100.0)

static func add_impurity(l: Life, n: float) -> float:
	var c := l.c
	var k := (1.0 + c.tmod("impurity_gain")) * (0.5 if Talents.root_set(c.root).has("light") else 1.0)
	var cap := 100.0 + c.tmod("impurity_cap")
	var got := maxf(0.0, n * k)
	c.impurity = clampf(c.impurity + got, 0.0, cap)
	return got

static func add_infamy(l: Life, n: float) -> void:
	var before := l.c.infamy
	l.c.infamy = maxf(0.0, l.c.infamy + n)
	if before < 30.0 and l.c.infamy >= 30.0:
		l.news.append("The righteous sects have put a bounty on your head in Wanbao City. From today on, hunters are watching the roads.")
		l.c.add_log("A bounty was posted on you.", true)

# ---------------------------------------------------------------- spoils
## What the defeated cultivator's part is worth to you: {"root": ..., "physique": ...} (only parts they have).
static func parts(d: Dictionary) -> Array:
	var npc: Dictionary = d.get("npc", {})
	var out := ["root"]
	for k in ["physique", "bone", "eye"]:
		if not (npc.get(k, {}) as Dictionary).is_empty():
			out.append(k)
	return out

static func part_name(d: Dictionary, part: String) -> String:
	var npc: Dictionary = d.get("npc", {})
	if part == "root":
		return Talents.root_name(npc.get("root", {}))
	var t: Dictionary = npc.get(part, {})
	return String(Talents.data(part, String(t.get("id", ""))).get("name", "?"))

static func spare(l: Life, d: Dictionary) -> String:
	karma(l, 3.0)
	l.c.add_log("Spared %s." % d.name)
	return "You lower your weapon and let %s go. One day somebody will remember this mercy." % d.name

static func kill(_l: Life, d: Dictionary) -> String:
	return "%s does not get up again." % d.name

static func can_capture(l: Life) -> bool:
	return int(l.c.combat_items.get("tal_bind", 0)) > 0

static func capture(l: Life, d: Dictionary) -> String:
	if not can_capture(l):
		return ""
	l.c.combat_items["tal_bind"] = int(l.c.combat_items.tal_bind) - 1
	l.c.flags["captives"] = (l.c.flags.get("captives", []) as Array) + [{"kind": "cultivator", "name": d.name, "realm": int(d.get("realm", 1)), "layer": int(d.get("layer", 1)), "npc": d.get("npc", {})}]
	karma(l, -2.0)
	l.c.add_log("Took %s captive with a Binding Talisman." % d.name)
	return "A Binding Talisman closes around the meridians of %s. You have a captive." % d.name

## What an offering on the blood altar gives: 30% of a bar for a mortal, a whole one for a cultivator.
static func offer_gain(c: Cultivator, mortal: bool) -> float:
	return GoldenCore.lesson_bar(c) * (0.3 if mortal else 1.0) * (1.0 + c.tmod("demonic"))

static func devour_gain(c: Cultivator, d: Dictionary) -> float:
	return 0.35 * GoldenCore.victim_bar(c, int(d.get("realm", 1)), int(d.get("layer", 1))) * (1.0 + c.tmod("demonic"))

## Devour: 35% of the victim's layer bar becomes your base.
static func devour(l: Life, d: Dictionary) -> String:
	var c := l.c
	if not knows(c, "sutra_blood"):
		return ""
	var vr := int(d.get("realm", 1))
	var vl := int(d.get("layer", 1))
	var gain := devour_gain(c, d)
	c.base = minf(c.base + gain, c.needed() * 1.5)
	var higher := vr > c.realm or (vr == c.realm and vl > c.layer)
	var imp := add_impurity(l, 20.0 if higher else 8.0)
	karma(l, -5.0)
	c.heaven_attention += 2.0
	add_infamy(l, 6.0)
	c.add_log("Devoured %s's cultivation (+%d cultivation base)." % [d.name, roundi(gain)], true)
	return "You lay your palm on %s's chest, and the Blood Devouring Sutra begins to turn. All that cultivation pours into you: +%d cultivation base. Foreign Qi rages in your meridians (impurity +%d)." % [d.name, roundi(gain), roundi(imp)]

static func graft_chance(l: Life, d: Dictionary) -> float:
	var c := l.c
	var gap := maxi(0, int(d.get("realm", 1)) - c.realm)
	var ch := 0.4 + 0.005 * c.attr("body") + 0.005 * c.attr("vitality") + 0.003 * c.attr("dao_heart") - 0.1 * gap + c.tmod("graft")
	if String(c.bone.get("id", "")) == "jade_marrow":
		ch += 0.1
	if int(c.items.get("marrow_pill", 0)) > 0:
		ch += 0.15
	return clampf(ch, 0.05, 0.95)

## Plunder a part and graft it into yourself. Success replaces yours (it starts Dormant and catches up);
## failure injures you, adds impurity, and the part is lost.
static func plunder(l: Life, d: Dictionary, part: String) -> String:
	var c := l.c
	if not knows(c, "canon_graft") or not parts(d).has(part):
		return ""
	var ch := graft_chance(l, d)
	if int(c.items.get("marrow_pill", 0)) > 0:
		c.items["marrow_pill"] = int(c.items.marrow_pill) - 1
	karma(l, -20.0)
	c.heaven_attention += 5.0
	add_infamy(l, 12.0)
	var nm := part_name(d, part)
	if l.rng.randf() >= ch:
		c.injury_days = maxf(c.injury_days, l.rng.randf_range(60.0, 120.0))
		add_impurity(l, 20.0)
		c.add_log("A graft failed: %s's %s rotted away in you." % [d.name, nm], true)
		return "The graft fails (chance was %d%%). %s burns away in your meridians, and you scream with pain. You are badly hurt (impurity +20, 2–4 months of injury)." % [roundi(ch * 100), nm]
	var npc: Dictionary = d.get("npc", {})
	if part == "root":
		var r: Dictionary = (npc.get("root", {}) as Dictionary).duplicate(true)
		for e in r.elements:
			r.elements[e] = maxi(1, int(r.elements[e]) - 10)   # rejection costs a little purity
		c.root = r
	else:
		var t: Dictionary = (npc.get(part, {}) as Dictionary).duplicate()
		t["stage"] = 0
		t.erase("hidden")
		t["catch_up"] = true
		c.set(part, t)
		c._mods_key = ""
	c.add_log("Grafted %s's %s into yourself." % [d.name, nm], true)
	return "The graft of the Heaven-Stealing Graft Canon holds (chance was %d%%). %s is yours now. It wakes slowly, one stage a month, until it matches your realm." % [roundi(ch * 100), nm]

# ---------------------------------------------------------------- sacrifice and the Soul Lamp
static func captives(c: Cultivator) -> Array:
	return c.flags.get("captives", [])

static func can_sacrifice(l: Life) -> bool:
	return knows(l.c, "sutra_blood") and altar_here(l) and not captives(l.c).is_empty()


## M1b.2c 2.2: a blood altar here (the Xuesha Sect and its pens, or the Blood Altar Secret Realm once you have
## taken its inheritance).
static func altar_here(l: Life) -> bool:
	return l.c.location in ["xuesha_sect", "blood_pens"] or (l.c.location == "blood_altar" and SecretRealm.inherited(l, "blood_altar"))

static func sacrifice(l: Life, idx: int) -> String:
	var c := l.c
	var cap: Array = captives(c)
	if idx < 0 or idx >= cap.size() or not can_sacrifice(l):
		return ""
	var v: Dictionary = cap[idx]
	cap.remove_at(idx)
	c.flags["captives"] = cap
	var mortal := String(v.kind) == "mortal"
	var gain := offer_gain(c, mortal)
	c.base = minf(c.base + gain, c.needed() * 1.5)
	add_impurity(l, 12.0)
	karma(l, -15.0 if mortal else -10.0)
	c.heaven_attention += 4.0
	add_infamy(l, 10.0)
	l.pass_time(3.0, false)
	c.add_log("Offered %s on the blood altar (+%d cultivation base)." % ["a mortal captive" if mortal else String(v.name), roundi(gain)], true)
	return "The runes of the altar drink the blood, and a red mist rises into your meridians: +%d cultivation base. Impurity +12. Such a deed does not stay secret, and more hunters will come for you." % roundi(gain)

## Dying with the Soul-Transfer Lamp Art, a prepared Soul Lamp, a captive and Soul 50: you wake in the captive's body.
static func try_soul_escape(l: Life, cause: String) -> bool:
	var c := l.c
	if not knows(c, "lamp_art") or int(c.items.get("soul_lamp", 0)) <= 0 or captives(c).is_empty() or c.attr("soul") < 50.0:
		return false
	var cap: Array = captives(c)
	var host: Dictionary = cap.pop_back()
	c.flags["captives"] = cap
	c.items["soul_lamp"] = int(c.items.soul_lamp) - 1
	var npc: Dictionary = host.get("npc", {})
	c.root = (npc.get("root", Talents.roll_root(l.rng)) as Dictionary).duplicate(true)
	for k in ["physique", "bone", "eye"]:
		var t: Dictionary = (npc.get(k, {}) as Dictionary).duplicate()
		if not t.is_empty():
			t["stage"] = 0
			t["catch_up"] = true
		c.set(k, t)
	c._mods_key = ""
	var hr := maxi(1, int(host.get("realm", 1)))
	if String(host.kind) == "mortal":
		c.realm = 1
		c.layer = 1
	else:
		c.realm = mini(c.realm, hr)
		c.layer = int(host.get("layer", 1)) if c.realm == hr else (Cultivation.QC_LAYERS if c.realm == 1 else 3)
	c.base = 0.0
	c.foundation = -1 if c.realm < 2 else maxi(0, c.foundation - 1)
	c.core = 0 if c.realm < 3 else mini(9, c.core + 1)   # DESIGN/39 G
	c.birth_day = c.day - l.rng.randf_range(19.0, 30.0) * Cultivation.DAYS_PER_YEAR
	c.attrs["body"] = float(l.rng.randi_range(8, 22))
	c.attrs["vitality"] = float(l.rng.randi_range(8, 22))
	c.injury_days = 90.0
	karma(l, -30.0)
	c.heaven_attention += 10.0
	add_impurity(l, 30.0)
	c.add_log("Died of %s, and woke in %s's body through the Soul-Transfer Lamp." % [cause, String(host.get("name", "a captive"))], true)
	var woke := "Death came for you (%s), and the Soul Lamp burned. You open your eyes, and they are not your own. You are in %s's body: %s. The body is weak (Body and Life Force start over), your realm cannot exceed the host's, and Heaven has noticed you." % [cause, String(host.get("name", "a captive")), c.label()]
	l.news.append(woke)
	l.world["soul_escape"] = woke
	return true

# ---------------------------------------------------------------- monthly
static func month(l: Life) -> void:
	var c := l.c
	c.infamy = maxf(0.0, c.infamy - 1.0)
	# impurity slowly purges in dense qi where you hold a cave or room (and twice as fast with a Light root / Jade Marrow)
	if c.impurity > 0.0 and l.density >= 1.2 and not l.cave_here().is_empty():
		c.impurity = maxf(0.0, c.impurity - 2.0 * (1.0 + c.tmod("purge")))
	if c.impurity > 0.0 and Talents.root_set(c.root).has("light"):
		c.impurity = maxf(0.0, c.impurity - 1.0)
	# grafted or seized talents wake one stage a month until they match your realm
	var want := Talents.stage_for_realm(c.realm)
	for k in ["physique", "bone", "eye"]:
		var t: Dictionary = c.get(k)
		if t.get("catch_up", false) and int(t.get("stage", 0)) < want:
			t["stage"] = int(t.stage) + 1
			c._mods_key = ""
			if int(t.stage) >= want:
				t.erase("catch_up")
			l.news.append("Your %s settles deeper into you: %s." % [Talents.data(k, String(t.id)).get("name", "?"), Talents.STAGES[int(t.stage)]])
