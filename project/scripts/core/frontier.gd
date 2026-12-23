class_name Frontier
extends RefCounted
## DESIGN/41 §1 (L7): what one can do in Hunters' Camp, Cloudmist Town and Puppet Village besides trading, drinking and resting.
## Small things, each once in a month, with a price and an effect made of what the game already has.
## State: life.world.frontier = {what: day it can be done again, "tide": the day the watch expects the next tide}.

const AGAIN := 30.0
const WATCH_DAYS := 3.0         # three nights on the tower
const WATCH_PAY := 4            # spirit stones (the city pays 10 for ten nights)
const WATCH_SENSE := 0.1        # Divine Sense; a month of meditation gives 0.7
const WATCH_BITE := 0.2         # one time in five a wolf gets over the fence
const WATCH_HURT := 6.0         # days of injury, and its pelt is yours
const BONE_HERD := 0.05         # the beasts of the Forest Edge come back; one hunt drives 0.07 of them away

static func data(l: Life) -> Dictionary:
	if not l.world.has("frontier"):
		l.world["frontier"] = {}
	return l.world.frontier

## Days until something can be done again (0 = now).
static func wait(l: Life, what: String) -> int:
	return maxi(0, ceili(float(data(l).get(what, -1.0)) - l.c.day))

static func _did(l: Life, what: String) -> void:
	data(l)[what] = l.c.day + AGAIN

# ---------------------------------------------------------------- Hunters' Camp: the watchtower
## What the watch knows about the hunting grounds: [[name, text]].
static func grounds(l: Life) -> Array:
	var out := []
	for g in ["baishou", "hills"]:
		var gd: Dictionary = CombatWorld.GROUNDS[g]
		var king: String = CombatWorld.ENEMIES[gd.king].name
		var loc := Life.ground_location(g)
		var herd := Nature.herd_words(l, g)
		out.append(["%s (%s)" % [WorldMap.loc(loc).name, Cultivation.band_text(gd.band)], "%s %s Herbs and ore: %s." % ["There are fresh tracks everywhere." if herd == "" else herd,
			"The %s is alive, so stay away from its lair." % king if l.king_alive(g) else "The %s is dead. In about %d days a new king will rule there." % [king, ceili(l.king_back_in(g))], Nature.words(l, loc)]])
	out.append(["Spirit Spring", "At night there is a blue light over the trees in the west. The spring is flowing!" if l.spring_flowing() else "No light over the trees. The spring is only cold water now."])
	out.append(["Deep Forest", "Nobody goes there. Sometimes one of the old trees moves, although there is no wind."])
	return out

static func tide_text(l: Life) -> String:
	var t: Dictionary = l.world.tide
	match String(t.get("stage", "")):
		"active": return "The beast tide is running past the camp. In about %d days it will be over." % maxi(1, ceili(float(t.end) - l.c.day))
		"rumour": return "The birds have left the forest. In about %d days the beast tide will break out of it." % maxi(1, ceili(float(t.start) - l.c.day))
	var due := float(data(l).get("tide", -1.0))
	if due > l.c.day:
		return "The captain of the watch reckons with the next beast tide in about %s." % _span(due - l.c.day)
	return "The forest is calm, and there is no sign of a beast tide."

static func _span(days: float) -> String:
	var m := maxi(1, roundi(days / 30.0))
	return "%d month%s" % [m, "" if m == 1 else "s"] if m < 18 else "%d years" % roundi(m / 12.0)

## Three nights on the tower. Returns what happened.
static func watch(l: Life) -> String:
	if wait(l, "watch") > 0:
		return ""
	_did(l, "watch")
	var bite := l.rng.randf() < WATCH_BITE
	var kind := l.rng.randi_range(0, 2)
	l.c.spirit_stones += WATCH_PAY
	l.c.add_attr("divine_sense", WATCH_SENSE, true)
	if l.world.tide.has("next"):
		data(l)["tide"] = float(l.world.tide.next)
	l.c.add_log("Stood watch for three nights on the tower of the Hunters' Camp (+%d spirit stones)." % WATCH_PAY)
	if not l.pass_time(WATCH_DAYS):
		return "You fall asleep on the tower, and you do not wake up again."
	if bite:
		l.c.injury_days = maxf(l.c.injury_days, WATCH_HURT)
		l.c.materials["Spirit Wolf Pelt"] = int(l.c.materials.get("Spirit Wolf Pelt", 0)) + 1
		return "In the third night something grey jumps over the fence, right below you. You leap from the tower with your weapon in your hand. When the others come with torches, the wolf is dead, and blood is running down your arm. \"The pelt is yours,\" says the captain. (Injured for %d days, one Spirit Wolf Pelt)" % roundi(WATCH_HURT)
	return ["Three nights long you listen into the darkness, until you can tell a fox from a branch and a branch from the wind. Nothing comes to the fence. In the morning the captain of the watch nods at you, and that is the highest praise that one can get here.",
		"In the second night two yellow eyes look up at you from the edge of the forest, and they do not blink. You do not blink either. At dawn they are gone, and you notice that your hand has been lying on the bell the whole time.",
		"In the first night you see enemies everywhere. In the second night you see only trees. In the third night you let your Divine Sense go out over the forest, slowly, like mist, and you feel every heart that beats in it."][kind] + " (%d spirit stones, Divine Sense +%.1f)" % [WATCH_PAY, WATCH_SENSE]

# ---------------------------------------------------------------- Hunters' Camp: the bone shrine
static func bone_block(l: Life) -> String:
	if wait(l, "bone") > 0:
		return "again in %d day%s" % [wait(l, "bone"), "" if wait(l, "bone") == 1 else "s"]
	return "" if int(l.c.materials.get("Beast Bone", 0)) > 0 else "you need a Beast Bone"

## One bone on the pile: the beasts come back a little faster, and a dark karma becomes a little lighter.
static func give_bone(l: Life) -> String:
	if bone_block(l) != "":
		return ""
	_did(l, "bone")
	l.c.materials["Beast Bone"] = int(l.c.materials["Beast Bone"]) - 1
	if int(l.c.materials["Beast Bone"]) <= 0:
		l.c.materials.erase("Beast Bone")
	var out := "You lay the bone on the pile, and you thank a beast whose name nobody knows. For the time of three breaths the whole forest is silent."
	var herd := Nature.herd(l, "baishou")
	if herd < 1.0:
		l.world.nests["baishou"] = snappedf(minf(1.0, herd + BONE_HERD), 0.001)
		out += " Then a wolf howls far away at the Forest Edge, and another one answers. They are coming back. (More beasts at the Forest Edge)"
	else:
		out += " Then the birds begin to sing again. The Forest Edge is full of beasts, and the forest needs nothing more from you today."
	if l.c.karma < 0.0:
		Demonic.karma(l, minf(1.0, -l.c.karma))
		out += " Something that has been lying heavily on you becomes a little lighter. (Karma +1)"
	return out
