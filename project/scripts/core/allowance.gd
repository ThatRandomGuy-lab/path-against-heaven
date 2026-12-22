class_name Allowance
extends RefCounted
## M1b.3 part D (DESIGN/19 §5, §11): the monthly allowance 月例. Counted from the day you join, 30 days each;
## at most 3 months wait at the Mission Hall. A single root shown to the sect adds 50% to the stones.
## State: c.flags.allowance_from (the day counting starts) and c.flags.bully_met.

const MONTH := 30.0
const CAP := 3
const SINGLE_BONUS := 1.5
const BULLY_CHANCE := 0.15
const BY_RANK := {
	"servant": {"stones": 5, "items": {}},
	"outer": {"stones": 15, "items": {"qi_gathering": 1}},
	"inner": {"stones": 40, "items": {"qi_gathering": 2, "tempering_herbs": 1}},
	"core": {"stones": 100, "items": {"enlightenment_tea": 1}},
	"guest": {"stones": 100, "items": {"enlightenment_tea": 1}},
}

## Count from today (on joining, and for saves made before there was an allowance).
static func start(l: Life) -> void:
	l.c.flags["allowance_from"] = l.c.day

## Months waiting at the hall (0..CAP).
static func waiting(l: Life) -> int:
	if l.c.sect == "" or not BY_RANK.has(l.c.rank):
		return 0
	if not l.c.flags.has("allowance_from"):
		start(l)
	return clampi(int(floor((l.c.day - float(l.c.flags.allowance_from)) / MONTH)), 0, CAP)

## What `months` months are worth at your rank: {stones, items}.
static func amount(l: Life, months: int) -> Dictionary:
	var r: Dictionary = BY_RANK.get(l.c.rank, {"stones": 0, "items": {}})
	var stones := roundi(int(r.stones) * Sects.pay(l, l.c.sect))   # DESIGN/37: a poor sect pays half
	if SectExam.shown_tier(l) == 1:
		stones = roundi(stones * SINGLE_BONUS)
	var items := {}
	for id in r.items:
		items[id] = int(r.items[id]) * months
	return {"stones": stones * months, "items": items}

static func describe(l: Life, months := 1) -> String:
	var a := amount(l, months)
	var parts := ["%d spirit stones" % int(a.stones)]
	for id in a.items:
		var n := int(a.items[id])
		parts.append("%s%s" % [Cultivation.HUB_ITEMS[id].name, " ×%d" % n if n > 1 else ""])
	return ", ".join(parts)

## Take what waits, at your hall. Returns {text, bully}; bully: the "allowance_bully" scene should play.
static func collect(l: Life) -> Dictionary:
	var n := waiting(l)
	if n <= 0 or not MissionHall.hall_here(l):
		return {"text": "", "bully": false}
	var text := "Allowance for %d month%s: %s." % [n, "" if n == 1 else "s", describe(l, n)]
	var a := amount(l, n)
	l.c.spirit_stones += int(a.stones)
	for id in a.items:
		l.c.items[id] = int(l.c.items.get(id, 0)) + int(a.items[id])
	# months past the cap are lost; a part month keeps counting
	l.c.flags["allowance_from"] = float(l.c.flags.allowance_from) + MONTH * floor((l.c.day - float(l.c.flags.allowance_from)) / MONTH)
	var bully := false
	if l.c.rank in ["servant", "outer"] and not bool(l.world.flags.get("beat_bully", false)):
		bully = not bool(l.c.flags.get("bully_met", false)) or l.rng.randf() < BULLY_CHANCE
		l.c.flags["bully_met"] = true
	return {"text": text, "bully": bully}
