class_name BountyHall
extends RefCounted
## M1b.2c 2.4 (DESIGN/15 §6; names in DESIGN/16): Wanbao City's Bounty Hall 悬赏堂.
## Your answers (2026-12-22): the two named targets appear once per life; a wanted cultivator may still claim
## bounties (Wanbao asks no questions); your own notice can be withdrawn for stones, or you can forge a claim
## on your own head (a burned corpse from the Puppet Village dealers; Charm or Divine Sense 25 passes, else a
## 30% chance; a failure doubles your infamy).
## Taking a bounty tells you where the target was last seen; arriving there plays its event (a fight).
## State: life.world.bounties = {taken, where, done: {id: true}, hu_talent, forged_day}.

const WANTED_AT := 30.0
const NOTICE_PER_INFAMY := 15
const WITHDRAW_PER_POINT := 20
const WITHDRAW_POINTS := 20.0
const FORGE_COST := 100
const FORGE_STAT := 25.0
const FORGE_CHANCE := 0.3
const FORGE_COOLDOWN := 360.0

const TARGETS := {
	"red_silk": {"name": "The Red-Silk Thief", "zh": "红绸盗", "reward": 300, "event": "bounty_red_silk",
		"places": ["willow_ferry", "qinghe_city", "cloudmist_town", "hunters_camp"],
		"blurb": "She robs the merchants on the river roads and ties a strip of red silk around the wrist of everybody she has beaten. She is very fast, and nobody has ever caught her."},
	"hu": {"name": "Bone-Digger Hu", "zh": "挖骨胡", "reward": 500, "event": "bounty_hu",
		"places": ["puppet_village", "hunters_camp", "rockfall_ravine", "mistvenom_marsh"],
		"blurb": "A bone digger who cuts rare talents out of living people and sells them. He carries his latest prey in a jade box, and many families pray for his death."},
}

static func data(l: Life) -> Dictionary:
	if not l.world.has("bounties"):
		l.world["bounties"] = {"taken": "", "where": "", "done": {}, "hu_talent": {}, "forged_day": -9999.0}
	return l.world.bounties

static func hall_here(l: Life) -> bool:
	return l.here().get("services", {}).has("bounty")

static func open_targets(l: Life) -> Array:
	return TARGETS.keys().filter(func(id): return not bool((data(l).done as Dictionary).get(id, false)))

static func taken(l: Life) -> String:
	return String(data(l).taken)

## Take a bounty: you learn where the target was last seen (never where you stand).
static func accept(l: Life, id: String) -> String:
	var d := data(l)
	if taken(l) != "" or not open_targets(l).has(id):
		return ""
	var places: Array = (TARGETS[id].places as Array).filter(func(p): return p != l.c.location)
	d["taken"] = id
	d["where"] = places[l.rng.randi_range(0, places.size() - 1)]
	if id == "hu":
		d["hu_talent"] = carried_talent(l)
	l.c.add_log("Took the bounty on %s at the Wanbao Bounty Hall." % TARGETS[id].name)
	return "%s was last seen at %s." % [TARGETS[id].name, WorldMap.loc(String(d.where)).get("name", d.where)]

## What Hu carries: your own talent if a bone digger took it, else a rare physique cut from someone else.
static func carried_talent(l: Life) -> Dictionary:
	if l.world.has("stolen_talent"):
		var st: Dictionary = l.world.stolen_talent
		return {"kind": String(st.kind), "talent": (st.talent as Dictionary).duplicate(), "yours": true}
	var rares := []
	for id in Talents.KINDS.physique:
		if String(Talents.KINDS.physique[id].get("tier", "")) == "rare":
			rares.append(String(id))
	return {"kind": "physique", "talent": {"id": rares[l.rng.randi_range(0, rares.size() - 1)], "stage": 0}, "yours": false}

## On arrival: the target's event if this is where they were seen.
static func on_arrive(l: Life) -> String:
	if not l.world.has("bounties") or taken(l) == "" or String(data(l).where) != l.c.location:
		return ""
	return String(TARGETS[taken(l)].event)

## The bounty fight's end. Won: the reward (and your own talent back from Hu). Lost: the target slips away
## to another of their haunts.
static func result(l: Life, won: bool) -> String:
	var d := data(l)
	var id := taken(l)
	if id == "":
		return ""
	var t: Dictionary = TARGETS[id]
	if not won:
		var places: Array = (t.places as Array).filter(func(p): return p != l.c.location)
		d["where"] = places[l.rng.randi_range(0, places.size() - 1)]
		return "%s escapes. A few days later the Bounty Hall hears of a new hiding place: %s." % [t.name, WorldMap.loc(String(d.where)).get("name", d.where)]
	d["taken"] = ""
	d["where"] = ""
	d.done[id] = true
	l.c.spirit_stones += int(t.reward)
	l.c.stats["bounties"] = int(l.c.stats.get("bounties", 0)) + 1
	l.c.add_log("Collected the bounty on %s (%d spirit stones)." % [t.name, int(t.reward)], true)
	var out := "The Bounty Hall pays %d spirit stones for %s." % [int(t.reward), t.name]
	if id == "hu" and bool((d.hu_talent as Dictionary).get("yours", false)):
		out += " " + recover_talent(l)
	return out

## Your own talent, out of Hu's jade box and set back by a Wanbao healer (if that slot is still empty).
static func recover_talent(l: Life) -> String:
	if not l.world.has("stolen_talent"):
		return ""
	var st: Dictionary = l.world.stolen_talent
	var k := String(st.kind)
	var nm := String(Talents.data(k, String(st.talent.id)).get("name", st.talent.id))
	l.world.erase("stolen_talent")
	l.world.flags.erase("bone_thief")
	if not (l.c.get(k) as Dictionary).is_empty():
		l.c.spirit_stones += 300
		return "In Hu's jade box lies your own %s, but something else has grown in its place. A physician in Wanbao buys it for 300 spirit stones." % nm
	l.c.set(k, (st.talent as Dictionary).duplicate())
	l.c._mods_key = ""
	l.c.add_log("Took back your %s from Bone-Digger Hu." % nm, true)
	return "In Hu's jade box lies your own %s, and your hands tremble when you see it. A physician in Wanbao gives it back to your body, and the Bounty Hall pays for it." % nm

# ---------------------------------------------------------------- your own notice
static func wanted(l: Life) -> bool:
	return l.c.infamy >= WANTED_AT

static func notice_price(l: Life) -> int:
	return roundi(l.c.infamy * NOTICE_PER_INFAMY)

static func withdraw_cost(l: Life) -> int:
	return roundi(minf(WITHDRAW_POINTS, l.c.infamy) * WITHDRAW_PER_POINT)

static func withdraw(l: Life) -> String:
	var cost := withdraw_cost(l)
	if not wanted(l) or l.c.spirit_stones < cost:
		return ""
	l.c.spirit_stones -= cost
	l.c.infamy = maxf(0.0, l.c.infamy - WITHDRAW_POINTS)
	l.c.add_log("Paid the Bounty Hall %d spirit stones to quietly withdraw your notice." % cost, true)
	return "A clerk counts your spirit stones and takes your notice down from the board without a word. Infamy −%d." % int(WITHDRAW_POINTS)

static func can_forge(l: Life) -> String:
	if not wanted(l):
		return "you are not wanted"
	if l.c.day < float(data(l).forged_day) + FORGE_COOLDOWN:
		return "the hall still remembers your last claim"
	if l.c.spirit_stones < FORGE_COST:
		return "a corpse costs %d spirit stones" % FORGE_COST
	return ""

## Forge a claim on your own head: a burned corpse, your token, a stranger's story.
static func forge(l: Life) -> String:
	if can_forge(l) != "":
		return ""
	var d := data(l)
	d["forged_day"] = l.c.day
	l.c.spirit_stones -= FORGE_COST
	var sure := maxf(l.c.attr("charm"), l.c.attr("divine_sense")) >= FORGE_STAT
	if sure or l.rng.randf() < FORGE_CHANCE:
		var pay := notice_price(l) / 2
		l.c.infamy = maxf(0.0, l.c.infamy - 30.0)
		l.c.spirit_stones += pay
		l.c.add_log("Collected half the bounty on your own head with a forged claim and a stranger's corpse.", true)
		return "The clerk lifts the sheet, turns pale at the sight, and stamps the claim. You leave the hall with half of the reward for your own head (%d spirit stones). Infamy −30." % pay
	l.c.infamy *= 2.0
	l.c.add_log("A forged claim on your own head was seen through. Your notice now hangs in red.", true)
	return "The clerk looks at the corpse, then at your face, and rings the bell. With a pounding heart you escape from Wanbao, but by evening your notice hangs there in red ink. Infamy doubled."

static func journal(l: Life) -> Array:
	var out := []
	if taken(l) != "":
		out.append("Bounty: %s — last seen at %s (%d spirit stones)" % [TARGETS[taken(l)].name, WorldMap.loc(String(data(l).where)).get("name", ""), int(TARGETS[taken(l)].reward)])
	if wanted(l):
		out.append("You are wanted at the Wanbao Bounty Hall: %d spirit stones on your head." % notice_price(l))
	return out
