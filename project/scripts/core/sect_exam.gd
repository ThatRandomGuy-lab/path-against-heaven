class_name SectExam
extends RefCounted
## M1b.3 (DESIGN/19 §4, §10; names in DESIGN/16): the sect entrance examination 收徒大典, the recruiting elder,
## the Recommendation Letter 荐帖, showing or hiding the spiritual root, ranks, joining gifts and the guest seat.
## Each sect holds its examination once a year at its gate (rumoured a month ahead, open 10 days); a letter opens
## the gate on any day for 60 days. Only cultivators aged 20 or younger without a sect; one attempt per sect per
## year. The story text is in ink/events/exams.ink and recruit.ink; these functions are its externals.
## State: life.world.exams = {tried: {sect_loc: year}, rumoured: {sect_loc: year}};
## c.flags: recruit_day, recruit_done, letter {loc, until}, gift_tier; c.shown_root (0 = nothing hidden);
## life.world: exam_pending_root (caught, not yet silenced), root_due (the sect saw your breakthrough).

const MAX_AGE := 20.0
const OPEN_DAYS := 10.0
const RUMOUR_DAYS := 30.0

const EXAMS := {
	"qingxu_sect": {"sect": "Qingxu Sect", "zh": "清虚宗", "event": "exam_qingxu", "day": 60.0, "hide": 5,
		"recruit": "recruit_qingxu", "test": "a root reading and a sparring match"},
	"xuanji_sect": {"sect": "Xuanji Sect", "zh": "玄机宗", "event": "exam_xuanji", "day": 150.0, "hide": -10,
		"recruit": "recruit_xuanji", "test": "a formation puzzle"},
	"xuesha_sect": {"sect": "Xuesha Sect", "zh": "血煞宗", "event": "exam_xuesha", "day": 240.0, "hide": 0,
		"recruit": "recruit_xuesha", "test": "the Blood Pit"},
}

# ---------------------------------------------------------------- recruiter and letter
const RECRUIT_FROM := 20.0
const RECRUIT_TO := 50.0
const RECRUIT_UNTIL := 90.0
const LETTER_DAYS := 60.0
# ---------------------------------------------------------------- the root
const TALISMAN := "veil_talisman"
const HIDE_BASE := 45
const HIDE_PER_POINT := 2
const HIDE_STEP := 10
const HIDE_TALISMAN := 35
const DISCOVERY_CHANCE := 0.25
# ---------------------------------------------------------------- gifts, by the root the sect sees
const GIFTS := {
	1: {"stones": 100, "items": {"foundation_pill": 1}, "gear": ["weapon_spirit"]},
	2: {"stones": 50, "items": {"qi_gathering": 3}, "gear": []},
	3: {"stones": 30, "items": {"qi_gathering": 1}, "gear": []},
	4: {"stones": 10, "items": {}, "gear": []},
	5: {"stones": 10, "items": {}, "gear": []},
}

static func data(l: Life) -> Dictionary:
	if not l.world.has("exams"):
		l.world["exams"] = {"tried": {}, "rumoured": {}}
	return l.world.exams

static func year(l: Life) -> int:
	return int(floor(l.c.day / Cultivation.DAYS_PER_YEAR))

static func day_of_year(l: Life) -> float:
	return fposmod(l.c.day, Cultivation.DAYS_PER_YEAR)

static func is_open(l: Life, loc: String) -> bool:
	if not EXAMS.has(loc):
		return false
	var d := day_of_year(l) - float(EXAMS[loc].day)
	return d >= 0.0 and d < OPEN_DAYS

## Days until this sect's next yearly examination opens (0 while it is open).
static func days_to_open(l: Life, loc: String) -> int:
	if is_open(l, loc):
		return 0
	return ceili(fposmod(float(EXAMS[loc].day) - day_of_year(l), Cultivation.DAYS_PER_YEAR))

static func tried_this_year(l: Life, loc: String) -> bool:
	return int((data(l).tried as Dictionary).get(loc, -1)) == year(l)

## Why you cannot take this sect's examination now ("" if you can).
static func blocked(l: Life, loc: String) -> String:
	if not EXAMS.has(loc):
		return "no examination here"
	if l.c.sect != "":
		return "you already belong to the %s" % l.c.sect
	if l.c.age_years() > MAX_AGE:
		return "the sects only take disciples aged %d or younger" % int(MAX_AGE)
	if tried_this_year(l, loc):
		return "you tried this year; come back next year"
	if not is_open(l, loc) and not has_letter(l, loc):
		return "the next examination opens in %d days" % days_to_open(l, loc)
	return ""

## Shown at a sect's gate to a cultivator without a sect (empty when it would never apply).
static func gate_text(l: Life, loc: String) -> String:
	if not EXAMS.has(loc) or l.c.sect != "":
		return ""
	var why := blocked(l, loc)
	var e: Dictionary = EXAMS[loc]
	if why == "":
		return "Entrance examination 收徒大典%s" % (" · with your letter" if has_letter(l, loc) else ": " + String(e.test))
	return "Entrance examination 收徒大典 · %s" % why

## Entering the examination uses up this year's attempt (and the letter, if it is for this sect).
static func begin(l: Life, loc: String) -> String:
	if blocked(l, loc) != "":
		return ""
	data(l).tried[loc] = year(l)
	if has_letter(l, loc):
		l.c.flags.erase("letter")
	l.c.shown_root = 0
	l.world.erase("exam_pending_root")
	return String(EXAMS[loc].event)

# ---------------------------------------------------------------- recruiter and letter
## The event id of the recruiting elder who is waiting to see you now ("" if none): from the rolled day to
## day 90, at home, without a sect. Away from home, he waits.
static func recruit_due(l: Life) -> String:
	var at := float(l.c.flags.get("recruit_day", -1.0))
	if at < 0.0 or bool(l.c.flags.get("recruit_done", false)) or l.c.sect != "" or not l.c.alive:
		return ""
	if l.c.day < at - 0.001 or l.c.day > RECRUIT_UNTIL or not Cultivation.HOMES.has(l.c.start):
		return ""
	var h: Dictionary = Cultivation.HOMES[l.c.start]
	if l.c.location != String(h.location):
		return ""
	var near := String(h.sect)
	return "recruit_wanbao" if near == "" else String(EXAMS[near].recruit)

## The day a long stay at home should be broken off so the elder can be met (-1: nobody is coming).
static func recruit_day(l: Life) -> float:
	var at := float(l.c.flags.get("recruit_day", -1.0))
	if at < 0.0 or bool(l.c.flags.get("recruit_done", false)) or l.c.sect != "" or not Cultivation.HOMES.has(l.c.start):
		return -1.0
	return at if l.c.location == String(Cultivation.HOMES[l.c.start].location) else -1.0

## What should happen at the next quiet moment ("" if nothing), and take_quiet marks it as happening.
static func quiet_event(l: Life) -> String:
	if not l.c.alive:
		return ""
	if bool(l.world.get("root_due", false)) and l.c.sect != "" and l.c.shown_root > 0:
		return "root_discovered"
	return recruit_due(l)

static func take_quiet(l: Life) -> String:
	var id := quiet_event(l)
	if id == "root_discovered":
		l.world.erase("root_due")
	elif id != "":
		l.c.flags["recruit_done"] = true
	return id

static func has_letter(l: Life, loc: String) -> bool:
	var lt: Dictionary = l.c.flags.get("letter", {})
	return String(lt.get("loc", "")) == loc and l.c.day <= float(lt.get("until", -1.0))

static func travel_days(l: Life, loc: String) -> int:
	return ceili(float(WorldMap.route(l.c.location, loc).get("days", 0)) * l.travel_mult())

## The hub's line about the letter you carry ("" without one that is still good).
static func letter_text(l: Life) -> String:
	var lt: Dictionary = l.c.flags.get("letter", {})
	var loc := String(lt.get("loc", ""))
	if l.c.sect != "" or not has_letter(l, loc):
		return ""
	var road := travel_days(l, loc)
	return "Letter 荐帖 to %s · %d days left · %s" % [EXAMS[loc].sect, ceili(float(lt.until) - l.c.day),
		"you are at its gate" if road == 0 else "%d days' travel" % road]

## Ink recommend(loc): the elder's letter.
static func recommend(l: Life, loc: String) -> String:
	if not EXAMS.has(loc) or l.c.sect != "":
		return ""
	l.c.flags["letter"] = {"loc": loc, "until": l.c.day + LETTER_DAYS}
	var e: Dictionary = EXAMS[loc]
	l.c.add_log("Received a Recommendation Letter to the %s." % e.sect, true)
	return "(Recommendation Letter 荐帖: the %s will examine you at its gate on any day for %d days. It is %d days' travel.)" % [e.sect, int(LETTER_DAYS), travel_days(l, loc)]

# ---------------------------------------------------------------- showing the root
static func true_tier(l: Life) -> int:
	return Talents.tier(l.c.root)

## The root the sect believes you have.
static func shown_tier(l: Life) -> int:
	return l.c.shown_root if l.c.shown_root > 0 else true_tier(l)

## DESIGN/27: the mutation of your root: "" none, "fusion" (rare), "heaven" (very rare) or "chaos" (legendary).
static func true_mutation(l: Life) -> String:
	return String(Talents.MUT_KIND.get(Talents.mutation(l.c.root), ""))

## The mutation the sect knows of. A root on record in place of the true one is always a plain root.
static func shown_mutation(l: Life) -> String:
	return "" if l.c.shown_root > 0 else true_mutation(l)

static func has_talisman(l: Life) -> bool:
	return int(l.c.items.get(TALISMAN, 0)) > 0

## Chance (whole percent) to pass off a root of `tier` elements here. Read only (Ink calls it while looking ahead).
static func hide_chance(l: Life, tier: int) -> int:
	var steps := maxi(1, tier - true_tier(l))
	var p := float(HIDE_BASE) + HIDE_PER_POINT * (l.c.attr("qi_control") + l.c.attr("divine_sense") - 30.0) - HIDE_STEP * (steps - 1)
	if has_talisman(l):
		p += HIDE_TALISMAN
	p += float(EXAMS.get(l.c.location, {}).get("hide", 0))
	return clampi(roundi(p), 5, 95)

## Ink show_root(tier): "true" (nothing hidden), "hidden" or "caught". Hiding uses up a talisman either way.
## When caught, the true root stays on record until exam_silence().
static func show_root(l: Life, tier: int) -> String:
	l.c.shown_root = 0
	l.world.erase("exam_pending_root")
	if tier <= true_tier(l):
		return "true"
	return _hide(l, tier)

## Ink hide_mutation(): the stone shall find your elements, but not that the root is a mutated one.
static func hide_mutation(l: Life) -> String:
	l.c.shown_root = 0
	l.world.erase("exam_pending_root")
	return "true" if true_mutation(l) == "" else _hide(l, true_tier(l))

static func _hide(l: Life, tier: int) -> String:
	var p := hide_chance(l, tier)
	if has_talisman(l):
		l.c.items[TALISMAN] = int(l.c.items[TALISMAN]) - 1
	if l.rng.randf() * 100.0 < float(p):
		l.c.shown_root = tier
		return "hidden"
	l.world["exam_pending_root"] = tier
	return "caught"

## Ink exam_silence(): the elder keeps your secret; the lower root you chose goes on record.
static func exam_silence(l: Life) -> void:
	var t := int(l.world.get("exam_pending_root", 0))
	if t > 0:
		l.c.shown_root = t
		l.world["flags"]["elder_knows_root"] = true
		l.world.erase("exam_pending_root")

# ---------------------------------------------------------------- the result
## The rank a root of `tier` elements earns by itself. A fused root ranks one step higher; dark, light, space, time and
## chaos always make an inner disciple.
static func base_rank(tier: int, mutation := "") -> String:
	if tier <= 1 or mutation in ["heaven", "chaos"]:
		return "inner"
	if mutation == "fusion":
		return "inner" if tier <= 3 else "outer"
	return "outer" if tier <= 3 else "servant"

## Whose gift a root earns: a fused root gets the gift of one element fewer, the rarest ones the best gift.
static func gift_tier(tier: int, mutation := "") -> int:
	return 1 if mutation in ["heaven", "chaos"] else maxi(1, tier - 1) if mutation == "fusion" else tier

## The rank after a lost test: one step lower, or "" (sent home) for servants and for a plain root of three elements.
static func lost_rank(tier: int, mutation := "") -> String:
	var rank := base_rank(tier, mutation)
	return "outer" if rank == "inner" else "servant" if rank == "outer" and (tier <= 2 or mutation != "") else ""

## Ink exam_result(score): 0 lost, 1 passed, 2 passed strongly. Joins the sect here and returns what is read
## aloud, or "" when the sect sends you home.
static func exam_result(l: Life, score: int) -> String:
	var loc := l.c.location
	if not EXAMS.has(loc) or l.c.sect != "":
		return ""
	var tier := shown_tier(l)
	var mut := shown_mutation(l)
	var rank := base_rank(tier, mut)
	if score <= 0:
		rank = lost_rank(tier, mut)
		if rank == "":
			l.c.shown_root = 0
			return ""
	var raised := score >= 2 and rank != "inner"
	if raised:
		rank = "outer" if rank == "servant" else "inner"
	_enter(l, loc, rank)
	var e: Dictionary = EXAMS[loc]
	if String(e.sect) == "Xuesha Sect":
		l.c.flags["sutra_blood"] = true   # every Xuesha disciple is taught the Blood Devouring Sutra
	var gift := _give(l, gift_tier(tier, mut))
	var rk := Cultivation.rank_with_article(rank)
	l.c.add_log("Passed the entrance examination of the %s and joined as %s." % [e.sect, rk], true)
	return "\"%s!\" a voice calls out. From today on you are %s of the %s %s.%s%s A room is yours on the mountain (Qi %.1f)." % [
		Cultivation.rank_name(rank).capitalize(), rk, e.sect, e.zh, " Your strength has raised you a rank." if raised else "",
		"" if gift == "" else " Joining gift: %s." % gift, WorldMap.START_CAVE_QI]

## Join the sect at this gate with this rank and take a room there.
static func _enter(l: Life, loc: String, rank: String) -> void:
	l.c.sect = String(EXAMS[loc].sect)
	l.c.rank = rank
	l.c.contribution = 0
	var cv: Dictionary = l.c.caves.get(loc, {})
	l.c.caves[loc] = {"qi": maxf(WorldMap.START_CAVE_QI, float(cv.get("qi", 0.0))), "kind": "own", "until": -1.0}
	l.world.erase("missions")   # a fresh Mission Hall record for the new sect
	l.world.erase("root_due")
	Allowance.start(l)

## M1b.3 part D: an outsider takes a robe after three finished tasks (no examination, no gift, no hidden root).
static func join_late(l: Life, loc: String) -> void:
	_enter(l, loc, "outer")
	l.c.shown_root = 0
	if String(EXAMS[loc].sect) == "Xuesha Sect":
		l.c.flags["sutra_blood"] = true

## Give the gift of a root of `tier` elements, less what was already given; returns it in words ("" for nothing).
static func _give(l: Life, tier: int) -> String:
	var had: Dictionary = GIFTS.get(int(l.c.flags.get("gift_tier", 0)), {"stones": 0, "items": {}, "gear": []})
	var gift: Dictionary = GIFTS[tier]
	var parts := []
	for id in gift.items:
		var n := int(gift.items[id]) - int((had.items as Dictionary).get(id, 0))
		if n > 0:
			l.c.items[id] = int(l.c.items.get(id, 0)) + n
			parts.append("%s%s" % [Cultivation.HUB_ITEMS[id].name, " ×%d" % n if n > 1 else ""])
	for id in gift.gear:
		if (had.gear as Array).has(id):
			continue
		l.c.gear[id] = int(l.c.gear.get(id, 0)) + 1
		var worn := String(l.c.equipped.get("weapon", ""))
		if worn == "" or worn == "weapon_mortal":
			l.equip(id, "weapon")
		parts.append(Gear.item_name(id, l.c.form))
	var stones := int(gift.stones) - int(had.stones)
	if stones > 0:
		l.c.spirit_stones += stones
		parts.append("%d spirit stones" % stones)
	l.c.flags["gift_tier"] = tier
	return ", ".join(parts)

# ---------------------------------------------------------------- the truth
## Ink root_unveil("self" | "found"): the sect learns the true root. The rank rises to what it gives (never
## falls); revealing it yourself also brings the gifts you missed. Returns what changes.
static func root_unveil(l: Life, how: String) -> String:
	if l.c.shown_root <= 0:
		return ""
	l.c.shown_root = 0
	l.world.erase("root_due")
	if l.c.sect == "":
		return ""
	var want := base_rank(true_tier(l), true_mutation(l))
	var parts := []
	if Cultivation.rank_order(want) > Cultivation.rank_order(l.c.rank):
		l.c.rank = want
		parts.append("You are %s now." % Cultivation.rank_with_article(want))
	else:
		parts.append("Your rank stays as it is: %s." % Cultivation.rank_name(l.c.rank))
	if how == "self":
		var gift := _give(l, gift_tier(true_tier(l), true_mutation(l)))
		if gift != "":
			parts.append("The hall gives you what it still owes you: %s." % gift)
	l.c.add_log("The %s learned your true spiritual root." % l.c.sect, true)
	return " ".join(parts)

## A major breakthrough while a root is hidden may show it to the whole mountain.
static func on_major_breakthrough(l: Life) -> void:
	if l.c.sect != "" and l.c.shown_root > 0 and l.rng.randf() < DISCOVERY_CHANCE:
		l.world["root_due"] = true

# ---------------------------------------------------------------- the guest seat 客卿
static func guest_open(l: Life, loc: String) -> bool:
	return EXAMS.has(loc) and l.c.sect == "" and l.c.realm >= 2 and l.c.alive

## Ink guest_join(): a guest elder of the sect whose gate you stand at; no examination, no gifts.
static func guest_join(l: Life) -> String:
	var loc := l.c.location
	if not guest_open(l, loc):
		return ""
	_enter(l, loc, "guest")
	l.c.shown_root = 0
	var e: Dictionary = EXAMS[loc]
	l.c.add_log("Took a guest seat at the %s." % e.sect, true)
	return "You are a guest elder 客卿 of the %s %s now: its Treasure Pavilion and Mission Hall are open to you, and a room is yours (Qi %.1f)." % [e.sect, e.zh, WorldMap.START_CAVE_QI]

## Monthly: a rumour a month before each examination (only while you could still take it).
static func month(l: Life) -> void:
	if l.c.sect != "" or l.c.age_years() > MAX_AGE:
		return
	for loc in EXAMS:
		var until := days_to_open(l, loc)
		var y := year(l) + (1 if float(EXAMS[loc].day) < day_of_year(l) else 0)
		if until > 0 and until <= int(RUMOUR_DAYS) and int((data(l).rumoured as Dictionary).get(loc, -1)) != y:
			data(l).rumoured[loc] = y
			l.add_rumour("The %s opens its gate to new disciples in %d days. Everybody up to the age of twenty may try, and for many it is the only chance of their lives." % [EXAMS[loc].sect, until])
