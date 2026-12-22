class_name Wishes
extends RefCounted
## DESIGN/28 e: small wishes of the thirty people of Qinghe City. Each month two or three of them have one; you can promise
## one thing at a time. Whom you help remembers it: a warmer greeting, a tip about prices, a little off in the shops.
## Who wishes what comes from dice of its own (the month and the person), so the rest of a life never changes.
## State: world.wishes = {mine: the promise you gave, done: {month: [roles]}, friends: {"role|generation": times}}.

const PLACE := "qinghe_city"
const MONTH := 30.0
const KEEP := 90.0            # so long they wait for you
const REWARD := [3, 15]       # spirit stones
const INFAMY := 5.0           # a good deed mends your name
const OFF := 0.02             # each trader who is your friend takes this off the city's prices
const OFF_MAX := 0.06
const SHOPS := ["storekeeper", "clothier", "fruiter", "smith", "journeyman", "pillmaster", "pillclerk"]
const THINGS := ["pill_vitality", "pill_qi", "tal_edge", "tal_bind"]   # a small thing instead of stones

## Bring something: role -> [[material, how many, their words], ...]. What they pay is always more than a shop gives.
const BRING := {
	"clothier": [["Spirit Wolf Pelt", 1, "\"A lady wants a wolf collar before the first frost. One pelt, but no holes, please.\""]],
	"smith": [["Iron Tusk", 1, "\"There is a trick: ground tusk in the quenching oil. I need one, and the hunters only sell by the cart.\""]],
	"journeyman": [["Beast Bone", 3, "\"I am making my masterpiece, a knife. The handle must be bone, and I have ruined three already.\""]],
	"helper": [["Venom Sac", 1, "\"The master says a drop of it saves a heart and two drops stop one. We have no drops at all.\""]],
	"physician": [["Venom Sac", 1, "\"For a patient. No, not to kill the patient. People always ask that.\""]],
	"boatbuilder": [["Coarse Beast Hide", 3, "\"Hides under the oarlocks, and a boat goes past the customs like a duck. Three would do.\""]],
	"scholar": [["Thunder Feather", 1, "\"I have written the same page for two years. I believe it is the pen. A thunder hawk's feather, they say, never blots.\""]],
	"widow": [["Spirit Ape Hide", 1, "\"My late husband always promised me an ape rug. I would like to put my feet on something he did not do.\""]],
	"foreman": [["Coarse Beast Hide", 3, "\"Shoulder pads for my people. The guild says shoulders are free.\""]],
	"cook": [["Beast Bone", 3, "\"Soup is bones and patience. I have the patience.\""]],
	"pilot": [["Thunder Feather", 1, "\"A thunder feather on the mast, and lightning strikes the next boat. I am not saying it is nice.\""]],
	"gardener": [["Beast Bone", 3, "\"Bone meal for the white peonies. The roses must not hear of it.\""]],
	"zither": [["Spirit Wolf Pelt", 1, "\"The damp gets into the zither at night. It ought to sleep in fur, like somebody loved.\""]],
	"storyteller": [["Iron Tusk", 1, "\"I tell them how I pulled a tusk from a living boar. It would help if I had one.\""]],
}
## Carry a letter: [where to, their words, what comes back].
const LETTERS := [
	["willow_ferry", "\"My sister married a ferryman, and I said something at the wedding. That was nine years ago. Would you take her this?\"", "The sister in Willow Ferry reads it standing up, and then again sitting down. She gives you a jar of plums to take back, and no words."],
	["willow_ferry", "\"An old debt. Not money: I owe somebody in Willow Ferry an apology. I have written it down before I lose the courage.\"", "The old man in Willow Ferry laughs until he coughs. \"I forgot that years ago! Tell them I forgot it. No, wait. Tell them I forgive it.\""],
	["willow_ferry", "\"Somebody down in Willow Ferry has my grandmother's recipe, and will not say so. Put this into their hand and watch their face.\"", "In Willow Ferry the letter is read, folded, and put into the stove. A minute later you hold a scrap of paper with a recipe on it."],
	["hunters_camp", "\"My brother went to the hunters' camp to become a hero. He does not write. Give him this, and count his fingers for me.\"", "The brother at the hunters' camp has all his fingers, and a beard. \"Tell them I am well,\" he says, and then runs after you with a wolf's tooth on a string."],
	["hunters_camp", "\"A certain person at the hunters' camp said they would come back in spring. It is not spring any more. No, I am not worried. Take the letter.\"", "At the hunters' camp somebody with an arm in a sling turns very red over the letter. The answer is three words long. It takes them an hour."],
]
## Who may be robbed at night, and of what.
const THIEF := {"storekeeper": "candied plums", "fruiter": "pears", "clothier": "blue ribbons", "fishseller": "small fish", "cook": "dumplings",
	"innkeeper": "blankets", "taverner": "wine cups", "pillclerk": "liquorice"}
## Who quarrels with whom.
const QUARREL := [["fruiter", "fishseller"], ["smith", "journeyman"], ["boatbuilder", "pilot"], ["scholar", "storyteller"], ["cook", "innkeeper"], ["gardener", "widow"],
	["accountant", "harbourmaster"], ["auctioneer", "appraiser"], ["physician", "pillmaster"], ["zither", "mistress"], ["captain", "hallclerk"], ["foreman", "guildmaster"]]

## How a friend greets you.
const HELLO := {
	"kind": "\"There you are! Sit down, sit down. I told everybody what you did for me.\"",
	"gruff": "\"You.\" A nod, and something that is nearly a smile. \"You can stay a moment.\"",
	"nosy": "\"You I do not even have to ask! I have told your story in three streets already.\"",
	"shy": "\"I hoped that you would come by,\" they say, very quietly, and look at their shoes.",
	"merry": "\"Make room! Here comes the only cultivator in this city worth a dumpling!\"",
	"proud": "\"I do not bow to many people.\" The bow is small, but it is there.",
}

## Their thanks for something brought or a letter carried.
const THANKS := {
	"kind": "\"You really did it. Wait, do not go yet, you must eat something first.\"",
	"gruff": "A long look. \"Hm,\" they say. And then, when you are nearly at the door: \"Thanks.\"",
	"nosy": "\"Tell me everything. From the beginning, and slowly!\"",
	"shy": "They thank you three times, each time more quietly, until only the lips move.",
	"merry": "\"Ha! I bet a dumpling that you would forget. I have never been so glad to lose a dumpling.\"",
	"proud": "\"I do not like to owe anybody anything. Here.\" It is said to the wall, but it is said warmly.",
}

static func data(l: Life) -> Dictionary:
	if not l.world.has("wishes"):
		l.world["wishes"] = {"mine": {}, "done": {}, "friends": {}}
	return l.world.wishes

static func month(l: Life) -> int:
	return floori(l.c.day / MONTH)

static func _dice(l: Life, salt: String) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = hash("wish|%s|%d|%s" % [l.c.name, roundi(l.c.birth_day), salt])
	r.randf()
	return r

static func person(l: Life, role: String) -> Dictionary:
	for p in Town.folk(l, PLACE):
		if p.role == role:
			return p
	return {}

# ---------------------------------------------------------------- who wishes what
## This month's wishes that you can still promise: [{role, kind, ...}, ...].
static func offers(l: Life) -> Array:
	if l.c.location != PLACE or World.burned(l, PLACE):
		return []
	var r := _dice(l, "month|%d" % month(l))
	var roles: Array = Town.CITY.filter(func(x): return x != "citylord")
	var n := r.randi_range(2, 3)
	var out := []
	var done: Array = data(l).done.get(str(month(l)), [])
	for i in n:
		var role: String = roles.pop_at(r.randi_range(0, roles.size() - 1))
		var w := _make(l, role, r)
		if not done.has(role) and String(mine(l).get("role", "")) != role and not CityLaw.cold(l, person(l, role)):
			out.append(w)
	return out

static func _make(l: Life, role: String, r: RandomNumberGenerator) -> Dictionary:
	var kinds := ["letter"]
	if BRING.has(role):
		kinds.append_array(["bring", "bring"])
	if THIEF.has(role):
		kinds.append_array(["thief", "thief"])
	var foe := ""
	for q in QUARREL:
		if role in q:
			foe = q[1] if q[0] == role else q[0]
			kinds.append("quarrel")
	var w := {"role": role, "kind": kinds[r.randi_range(0, kinds.size() - 1)], "pay": r.randi_range(REWARD[0], REWARD[1]), "thing": THINGS[r.randi_range(0, 3)] if r.randf() < 0.3 else "", "twist": r.randi_range(1, 3)}
	match w.kind:
		"bring": w["k"] = r.randi_range(0, BRING[role].size() - 1)
		"letter": w["k"] = r.randi_range(0, LETTERS.size() - 1)
		"quarrel": w["other"] = foe
	return w

static func offer_of(l: Life, role: String) -> Dictionary:
	for w in offers(l):
		if w.role == role:
			return w
	return {}

## The promise you gave; gone when they waited too long or are no longer there.
static func mine(l: Life) -> Dictionary:
	var m: Dictionary = data(l).mine
	if not m.is_empty() and (l.c.day > float(m.until) or int(person(l, m.role).get("gen", -1)) != int(m.gen)):
		data(l).mine = {}
		return {}
	return m

## For the lists of people: role -> "wish" (has one) or "mine" (waits for you).
static func marks(l: Life) -> Dictionary:
	var out := {}
	for w in offers(l):
		out[w.role] = "wish"
	if l.c.location == PLACE and not mine(l).is_empty():
		out[mine(l).role] = "mine"
	return out

## Their words.
static func words(w: Dictionary) -> String:
	match String(w.kind):
		"bring": return BRING[w.role][int(w.k)][2]
		"letter": return LETTERS[int(w.k)][1]
		"thief": return "\"Somebody comes at night. Never for the money, only for %s. Three nights now. Would you sit up with me and look?\"" % THIEF[w.role]
	return ["\"Would you come and tell somebody that I am right? You do not have to know what it is about.\"", "\"It is a small thing. We have not spoken for a month, that is all. Would you come along?\"",
		"\"You look like somebody with sense. I need somebody with sense, for an hour.\""][int(w.twist) - 1]

## What there is to do, for buttons and the journal.
static func task(w: Dictionary) -> String:
	match String(w.kind):
		"bring":
			var b: Array = BRING[w.role][int(w.k)]
			return "bring %s" % (b[0] if int(b[1]) == 1 else "%s ×%d" % [b[0], int(b[1])])
		"letter": return "carry a letter to %s" % WorldMap.loc(LETTERS[int(w.k)][0]).name
		"thief": return "sit up for one night"
	return "settle a quarrel"

# ---------------------------------------------------------------- promise and thanks
## Give your word. Returns the event to play now (a night's watch, a quarrel), or "".
static func take(l: Life, role: String) -> String:
	var w := offer_of(l, role)
	if w.is_empty() or not mine(l).is_empty():
		return ""
	w["gen"] = int(person(l, role).gen)
	w["until"] = l.c.day + KEEP
	data(l).mine = w
	return event_of(w)

## Can you go to them and finish it?
static func ready(l: Life) -> bool:
	var m := mine(l)
	if m.is_empty():
		return false
	match String(m.kind):
		"bring":
			var b: Array = BRING[m.role][int(m.k)]
			return int(l.c.materials.get(b[0], 0)) >= int(b[1])
		"letter": return bool(m.get("brought", false))
	return true

## Arriving somewhere with a letter in your sleeve.
static func on_arrive(l: Life) -> String:
	var m := mine(l)
	if String(m.get("kind", "")) != "letter" or bool(m.get("brought", false)) or l.c.location != String(LETTERS[int(m.k)][0]):
		return ""
	m["brought"] = true
	return "%s Now %s in Qinghe City should hear of it." % [LETTERS[int(m.k)][2], person(l, m.role).name]

## Done: "yes", "half" (they are content, no more) or "no". Returns what you get, in one line.
static func finish(l: Life, how := "yes") -> String:
	var m := mine(l)
	if m.is_empty() or not ready(l):
		return ""
	var d := data(l)
	var p := person(l, m.role)
	var pay := int(m.pay)
	if m.kind == "bring":
		var b: Array = BRING[m.role][int(m.k)]
		l.c.materials[b[0]] = int(l.c.materials[b[0]]) - int(b[1])
		if int(l.c.materials[b[0]]) <= 0:
			l.c.materials.erase(b[0])
		pay = clampi(maxi(pay, int(Cultivation.MATERIAL_PRICES[b[0]]) * int(b[1]) + 1), REWARD[0], REWARD[1])   # never less than a shop
	d.mine = {}
	d.done = {str(month(l)): (d.done.get(str(month(l)), []) as Array) + [m.role]}   # only this month matters
	if how == "no":
		return "%s says that it is nothing, and means that it is something." % p.name
	var got := ""
	if how == "half":
		pay = int(REWARD[0])
	if String(m.thing) != "" and how == "yes" and m.kind != "bring":
		l.c.combat_items[m.thing] = int(l.c.combat_items.get(m.thing, 0)) + 1
		got = "You get: %s." % _thing(m.thing)
	else:
		l.c.spirit_stones += pay
		got = "Spirit stones +%d." % pay
	var less := minf(INFAMY, l.c.infamy)
	if less > 0.0:
		l.c.infamy -= less
		got += " Infamy −%d." % maxi(1, roundi(less))
	if how == "yes":
		var k := "%s|%d" % [m.role, int(p.gen)]
		d.friends[k] = int(d.friends.get(k, 0)) + 1
		got += " %s will remember it." % p.name
		l.c.add_log("Kept a promise to %s, %s in Qinghe City." % [p.name, Town.job(p).to_lower()])
	l.c.stats["wishes"] = int(l.c.stats.get("wishes", 0)) + 1
	return got

static func _thing(id: String) -> String:
	return {"pill_vitality": "a Vitality Pill", "pill_qi": "a Qi Restoring Pill", "tal_edge": "a Sharp Edge Talisman", "tal_bind": "a Binding Talisman"}[id]

## What the button says when you stand before the one you promised something.
static func give_text(l: Life) -> String:
	var m := mine(l)
	match String(m.kind):
		"bring":
			var b: Array = BRING[m.role][int(m.k)]
			return "Give %s (you have %d)" % [b[0] if int(b[1]) == 1 else "%s ×%d" % [b[0], int(b[1])], int(l.c.materials.get(b[0], 0))]
		"letter": return "Tell what came of the letter" if ready(l) else "The letter is still in your sleeve"
		"thief": return "Sit up tonight"
	return "Come along now"

## The event of a promise that is kept on the spot, or "".
static func event_of(w: Dictionary) -> String:
	return {"thief": "wish_thief", "quarrel": "wish_quarrel"}.get(String(w.get("kind", "")), "")

## Names and words for the two events: "giver", "other", "goods".
static func word(l: Life, what: String) -> String:
	var m := mine(l)
	match what:
		"other": return String(person(l, String(m.get("other", "fishseller"))).get("name", "the neighbour"))
		"goods": return String(THIEF.get(m.get("role", ""), "pears"))
	return String(person(l, String(m.get("role", "fruiter"))).get("name", "the seller"))

# ---------------------------------------------------------------- they remember
static func friend(l: Life, p: Dictionary) -> int:
	return int(data(l).friends.get("%s|%d" % [p.role, int(p.gen)], 0)) if p.has("gen") else 0

## A friend's tip: what sells well just now, when the next sale is, or who else has something on the heart.
static func tip(l: Life, p: Dictionary) -> String:
	var tips := []
	for k in l.c.materials:
		if int(l.c.materials[k]) > 0 and Cultivation.MATERIAL_PRICES.has(k) and Prices.mult(l, k, "qinghe") >= 1.08:
			tips.append("\"%s, did you say? Sell it here, and sell it now. It will not stay at that price.\"" % k)
			break
	var d := Auction.days_left(l)
	if d > 0 and d <= 60:
		tips.append("\"There is a sale at the Jade Hammer in %d day%s. Come with a full purse, or do not come.\"" % [d, "" if d == 1 else "s"])
	for w in offers(l):
		if w.role != p.role:
			tips.append("\"%s has something on the heart, but will never say so. You did not hear it from me.\"" % person(l, w.role).name)
			break
	return "" if tips.is_empty() else tips[floori(l.c.day) % tips.size()]

## Friends among the traders make the city's shops a little cheaper.
static func discount(l: Life, store: String) -> float:
	if store != "qinghe" or data(l).friends.is_empty():
		return 1.0
	var n := 0
	for p in Town.folk(l, PLACE):
		n += int(p.role in SHOPS and friend(l, p) > 0)
	return 1.0 - minf(OFF * n, OFF_MAX)

static func journal(l: Life) -> Array:
	var m := mine(l)
	if m.is_empty():
		return []
	var p := person(l, m.role)
	var t := "%s, %s in Qinghe City: %s" % [p.name, Town.job(p).to_lower(), task(m)]
	return [t + (" (go back and tell them)" if ready(l) else " (they wait %d more days)" % ceili(float(m.until) - l.c.day))]
