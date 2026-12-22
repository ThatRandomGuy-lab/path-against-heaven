class_name Town
extends RefCounted
## Towns you click (DESIGN/21 L1.7–L1.10): one picture per town, buildings that open menus, and the ordinary people who
## live there. State lives in life.world.folk {town: {role: person}} and is made when first needed, so older saves work.
## The people use their own dice: a life's other rolls stay as they were. Looking around and talking costs no time.

## spots: [id, plan in Building.PLANS ("" = only an area), x, ground y, scale]. Back row first.
const TOWNS := {
	"willow_ferry": {
		"art": "res://art/towns/willow_ferry.jpg",
		"spots": [["tavern", "tavern", 730, 590, 0.5], ["clinic", "clinic", 1212, 588, 0.5], ["shop", "shop", 330, 944, 0.74],
			["home", "home", 850, 944, 0.74], ["gate", "gate", 1610, 948, 0.92], ["ferry", "", 330, 560, 1.0]],
		"names": {"tavern": "The Moored Boat (tavern)", "clinic": "Clinic", "shop": "Shop", "home": "Village homes", "gate": "Village gate", "ferry": "Ferry landing"},
		"area": {"ferry": Rect2(236, 372, 420, 190)},
		"wild": {"name": "Willow woods", "art": "res://art/backdrops/ground.jpg",
			"spots": {"boars": ["Boar tracks", Rect2(860, 640, 460, 330)], "back": ["Back to the village", Rect2(40, 760, 420, 210)]}},
	},
}

## role: [job, home place, gender or "", places they go to on other days, days out of ten away from the home place]
const ROLES := {
	"shopkeeper": ["Shopkeeper", "shop", "", [], 0],
	"keeper": ["Tavern keeper", "tavern", "", [], 0],
	"doctor": ["Village doctor", "clinic", "", [], 0],
	"headman": ["Village head", "home", "", ["tavern", "gate"], 3],
	"ferryman": ["Ferry pilot", "ferry", "", ["tavern"], 3],
	"fisher": ["Fisher", "ferry", "", ["home", "tavern", "shop"], 5],
	"farmer": ["Farmer", "home", "", ["gate", "shop", "tavern"], 5],
	"weaver": ["Weaver", "home", "", ["shop", "clinic"], 4],
	"guard": ["Gate guard", "gate", "", ["tavern"], 2],
	"herbalist": ["Herb gatherer", "gate", "", ["clinic", "home", "shop"], 6],
}
## Whose portrait stands beside a place's menu (if they are there today; else whoever is).
const HOSTS := {"shop": "shopkeeper", "tavern": "keeper", "clinic": "doctor", "home": "headman", "gate": "guard", "ferry": "ferryman"}
const TRAITS := ["kind", "gruff", "nosy", "shy", "merry", "proud"]
const LIFESPAN := 80.0       # a mortal's, for looks (DESIGN/26): grey hair from about 40, middle-aged at 43, old at 62
const MIN_AGE := 20.0         # everybody in a town list is an adult
const FEE := 8                # the doctor's fee; + 1 stone per 3 days of injury
const FEE_MAX := 45           # always below the price of a Meridian Healing Pill
const STAY := 3.0             # days of treatment
const BOARS_DAYS := 60.0      # new tracks after this long

static func has(loc: String) -> bool:
	return TOWNS.has(loc)

static func data(loc: String) -> Dictionary:
	return TOWNS.get(loc, {})

static func place_name(loc: String, place: String) -> String:
	return String(data(loc).get("names", {}).get(place, place))

## Burned by a raid: shop and tavern stay shut for the year. The doctor works on, under a sheet of sailcloth.
static func closed(l: Life, place: String) -> bool:
	return place in ["shop", "tavern"] and World.burned(l, l.c.location)

# ---------------------------------------------------------------- the people
static func _dice(l: Life, salt: String) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = hash("folk|%s|%.1f|%s" % [l.c.name, l.c.birth_day, salt])
	return r

## A new adult for a role, already `age` years old on `day`.
static func _make(l: Life, loc: String, role: String, gen: int, day: float, taken: Array) -> Dictionary:
	var r := _dice(l, "%s|%s|%d" % [loc, role, gen])
	var g: String = ROLES[role][2] if ROLES[role][2] != "" else ("female" if r.randf() < 0.5 else "male")
	var nm := CharNames.random(g, r, l.c.name)
	while taken.has("%s %s" % [nm.surname, nm.given]):
		nm = CharNames.random(g, r, l.c.name)
	var age := r.randf_range(23.0, 66.0) if gen == 0 else r.randf_range(23.0, 40.0)
	return {"name": "%s %s" % [nm.surname, nm.given], "g": g, "role": role, "gen": gen, "trait": TRAITS[r.randi_range(0, TRAITS.size() - 1)],
		"born": snappedf(day - age * Cultivation.DAYS_PER_YEAR, 0.1), "dies": snappedf(r.randf_range(68.0, 90.0), 0.1),
		"look": PersonLook.make(r, g, "village"), "met": -1.0, "before": ""}

## The town's ten people today. Somebody who has died of old age is followed by a new adult in the same job.
static func folk(l: Life, loc: String) -> Array:
	if not has(loc):
		return []
	if not l.world.has("folk"):
		l.world["folk"] = {}
	var all: Dictionary = l.world.folk
	if not all.has(loc):
		all[loc] = {}
	var mine: Dictionary = all[loc]
	for role in ROLES:
		if not mine.has(role):
			mine[role] = _make(l, loc, role, 0, l.c.day, _names(mine))
		var p: Dictionary = mine[role]
		while age(l, p) >= float(p.dies):
			var died := float(p.born) + float(p.dies) * Cultivation.DAYS_PER_YEAR
			var next := _make(l, loc, role, int(p.gen) + 1, died, _names(mine))
			next.before = p.name if float(p.met) >= 0.0 else ""   # only if you knew them
			mine[role] = next
			p = next
	return ROLES.keys().map(func(role): return mine[role])

static func _names(mine: Dictionary) -> Array:
	return mine.values().map(func(p): return p.name)

static func age(l: Life, p: Dictionary) -> float:
	return (l.c.day - float(p.born)) / Cultivation.DAYS_PER_YEAR

static func job(p: Dictionary) -> String:
	return ROLES[p.role][0]

## Where somebody spends today: the same answer all day, another one tomorrow perhaps.
static func place_of(l: Life, p: Dictionary) -> String:
	var row: Array = ROLES[p.role]
	var h := absi(hash("%s|%d" % [p.name, floori(l.c.day)]))
	var away: Array = (row[3] as Array).filter(func(x): return not closed(l, x))
	if away.is_empty() or h % 10 >= int(row[4]):
		return row[1]
	return away[(h / 10) % away.size()]

static func at(l: Life, place: String) -> Array:
	return folk(l, l.c.location).filter(func(p): return place_of(l, p) == place)

static func host(l: Life, place: String) -> Dictionary:
	var here := at(l, place)
	for p in here:
		if p.role == HOSTS.get(place, ""):
			return p
	return {} if here.is_empty() else here[0]

# ---------------------------------------------------------------- talk
const HELLO := {
	"kind": ["\"Sit, sit. You look like you have walked a long way.\"", "\"Good to see you. Have you eaten?\""],
	"gruff": ["\"What.\" It is not quite a question.", "A grunt, and half a nod. From this one, that is a speech."],
	"nosy": ["\"You again! Is it true what they say about you?\"", "\"Tell me everything. Where were you? Who with?\""],
	"shy": ["A quick bow, eyes on the ground. \"Honoured one.\"", "\"Oh. I... good day.\""],
	"merry": ["A laugh, before you have said anything at all.", "\"Ha! The sky must be bored today, it sent us a cultivator.\""],
	"proud": ["\"You may have Qi. I have a day's work done before you wake.\"", "\"I bow to the river and to my mother. You get a nod.\""],
}
const FIRST := {"kind": "\"A new face! Be welcome here.\"", "gruff": "\"Don't know you.\" A long look. \"Yet.\"", "nosy": "\"Who are you, where are you from, and is that sword real?\"",
	"shy": "\"Ah. You are... a cultivator? Please excuse me.\"", "merry": "\"A stranger! Good. I have told everybody here all my jokes already.\"", "proud": "\"So. Another one who can fly, I suppose.\""}
const WORK := {
	"shopkeeper": ["\"The fine goods go to Qinghe City. What I have is honest and it does not leak.\"", "\"Bring me pelts and tusks. City buyers pay me for them, and I pay you a little less. That is called trade.\"", "\"The scales are true. My neighbour checks them every week, the snake.\""],
	"keeper": ["\"A tavern is a boat that never leaves. Everybody still gets seasick.\"", "\"Listen more than you drink. The caravans pay in gossip.\"", "\"Rooms are dry, and the soup is mostly fish.\""],
	"doctor": ["\"I set bones and I sew skin. Meridians cost more, because I have to think.\"", "\"Rest is the best medicine. Nobody pays me for saying so.\"", "\"Cultivators come here with holes in them and tell me it is nothing.\""],
	"headman": ["\"Forty roofs, one ferry and no wall. That is what I lie awake with.\"", "\"The Qingxu Sect protects us. On paper. Paper burns.\"", "\"If you ever need a quiet place, this is one. Please keep it so.\""],
	"ferryman": ["\"The river has a temper. I have a longer pole.\"", "\"Merchants for Wanbao, mostly. They count their money the whole way over.\"", "\"In fog I steer by the willows. They whisper on the left bank.\""],
	"fisher": ["\"Carp in the morning, eels at night, and lies in between.\"", "\"Something big moves under the pier. I throw it a fish now and then. We have an understanding.\"", "\"The nets came up empty twice this week. Ask the river, not me.\""],
	"farmer": ["\"Boars. It is always boars.\"", "\"Rain is late. Or I am early. One of us will be sorry.\"", "\"Your sort walks over a field and never sees that it is one.\""],
	"weaver": ["\"This cloth will last longer than the one who wears it. No offence.\"", "\"Blue is dear this year. Everybody wants to look like a disciple.\"", "\"Your sleeve is torn. Give it here. There. Now go away.\""],
	"guard": ["\"I have one spear and good eyes. So far, that was enough.\"", "\"Tracks in the woods again. Boars, I hope.\"", "\"When the bell rings, run to the river. Well. You need not run, I suppose.\""],
	"herbalist": ["\"Spirit herbs glow a little at dusk. So do some snakes.\"", "\"I leave the roots. Those who take the roots come only once.\"", "\"The woods were quiet today. I do not like them quiet.\""],
}

## What somebody says today: a greeting in their own way, a line about their work, and what worries the village.
static func talk(l: Life, p: Dictionary) -> Array:
	var h := absi(hash("%s|talk|%d" % [p.name, floori(l.c.day)]))
	var out := []
	if float(p.met) < 0.0:
		out.append(FIRST[p.trait])
		if String(p.before) != "":
			out.append("\"You knew %s? Gone, some time ago now. I do this work these days.\"" % p.before)
	else:
		out.append(HELLO[p.trait][h % 2])
	if World.burned(l, l.c.location):
		out.append("\"Look at it. We are building again. We always build again.\"")
	elif World.tide_active(l):
		out.append("\"The beasts are on the border. We sleep with our shoes on.\"")
	elif World.raid_active(l):
		out.append("\"Red robes on the river road, they say. If the Xuesha come here, will you stand with us?\"")
	out.append(WORK[p.role][(h / 2) % (WORK[p.role] as Array).size()])
	p.met = l.c.day
	return out

# ---------------------------------------------------------------- the clinic and the woods
static func fee(l: Life) -> int:
	return mini(FEE_MAX, FEE + ceili(l.c.injury_days / 3.0))

## Pay and stay in bed: the injury is gone. Returns false if there is nothing to heal or not enough money.
static func heal(l: Life) -> bool:
	var cost := fee(l)
	if l.c.injury_days <= 0.0 or l.c.spirit_stones < cost:
		return false
	l.c.spirit_stones -= cost
	l.c.add_log("The doctor of %s treated your injury." % l.here().get("name", "the village"))
	if l.pass_time(minf(STAY, ceilf(l.c.injury_days))):
		l.c.injury_days = 0.0
	return true

static func boars_ready(l: Life) -> bool:
	return l.c.day >= float(l.c.flags.get("town_boars", -1.0))

static func hunt_boars(l: Life) -> String:
	l.c.flags["town_boars"] = l.c.day + BOARS_DAYS
	return "event:village_boars"
