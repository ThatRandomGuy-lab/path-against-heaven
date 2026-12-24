class_name SecretRealm
extends RefCounted
## M1b.2c 2.2 (DESIGN/15 §6, names in DESIGN/16): the three secret realms 秘境. Each is a map location whose
## "Enter" button plays an Ink chain of trials (stat- and talent-gated) and realm-guardian fights.
## State per life, in life.world.realms[id]:
##   stage        trials and guardians passed (kept when a guardian beats you: you continue from it next time)
##   inherited    the inheritance (first full clear) has been taken
##   cleared_day  the day the realm last closed behind you; it reopens REOPEN days later with a smaller reward
## Your answers (2026-12-22): the Blood Altar is warned, not blocked; yearly reopening with smaller loot;
## the Fallen Immortal's Cave Abode becomes your cave at qi 1.3; losing keeps your progress.

const REOPEN := 360.0
const ABODE_QI := 1.3
const REALMS := {
	"ancient_shrine": {"name": "Ancient Shrine Secret Realm", "zh": "古祠秘境", "event": "realm_shrine", "danger": 1,
		"blurb": "A forgotten shrine. Behind its inner hall lies a small sealed world, and it opens only once a year."},
	"fallen_abode": {"name": "Fallen Immortal's Cave Abode", "zh": "陨仙洞府", "event": "realm_abode", "danger": 1,
		"blurb": "The collapsed cave abode of a master who died long ago. Its formations and its puppets still guard the inheritance."},
	"blood_altar": {"name": "Blood Altar Secret Realm", "zh": "血坛秘境", "event": "realm_altar", "danger": 2,
		"blurb": "An altar of blood that has sunk into the marsh. Its guardians are at Foundation Establishment, and they show no mercy."},
}

static func state(l: Life, id: String) -> Dictionary:
	if not l.world.has("realms"):
		l.world["realms"] = {}
	var all: Dictionary = l.world.realms
	if not all.has(id):
		all[id] = {"stage": 0, "inherited": false, "cleared_day": -1.0}
	return all[id]

static func stage(l: Life, id: String) -> int:
	return int(state(l, id).stage)

static func set_stage(l: Life, id: String, n: int) -> void:
	state(l, id)["stage"] = maxi(stage(l, id), n)

## The realm closes behind you: the first time you take the inheritance; later visits take the yearly reward.
static func clear(l: Life, id: String) -> void:
	var s := state(l, id)
	if id == "ancient_shrine" and not bool(s.get("inherited", false)):   # DESIGN/44: the shrine hides an art
		ArtBook.learn(l.c, "spear_halo")
	s["inherited"] = true
	s["stage"] = 0
	s["cleared_day"] = l.c.day

static func inherited(l: Life, id: String) -> bool:
	return bool(state(l, id).inherited)

## Days until the realm opens again (0 = open now).
static func days_closed(l: Life, id: String) -> int:
	var s := state(l, id)
	if not bool(s.inherited) or float(s.cleared_day) < 0.0:
		return 0
	return maxi(0, ceili(float(s.cleared_day) + REOPEN - l.c.day))

static func is_open(l: Life, id: String) -> bool:
	return days_closed(l, id) == 0

## The secret realm at a location ("" if none).
static func at(location: String) -> String:
	return location if REALMS.has(location) else ""

## The Enter button's label at this location ("" if no realm here).
static func button_text(l: Life, id: String) -> String:
	var d: Dictionary = REALMS[id]
	var closed := days_closed(l, id)
	if closed > 0:
		return "%s · sealed, opens in %d days" % [d.name, closed]
	if not inherited(l, id) and stage(l, id) > 0:
		return "Enter %s (continue: %d passed)" % [d.name, stage(l, id)]
	return "Enter %s" % d.name if not inherited(l, id) else "Enter %s (reopened)" % d.name
