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
	"clothier": [["Spirit Wolf Pelt", 1, "\"A noble lady has ordered a collar of wolf fur before the first frost. I need one pelt, a good one, without holes. If I fail, she'll never buy from me again.\""]],
	"smith": [["Iron Tusk", 1, "\"I want to try something new, Immortal Master: powder of iron tusk in the quenching oil. It should make the steel much harder! I only need a single tusk.\""]],
	"journeyman": [["Beast Bone", 3, "\"I'm making my masterpiece, a knife with a handle of beast bone. I've already ruined three of them, and I've got no money left for a fourth. Please help me!\""]],
	"helper": [["Venom Sac", 1, "\"One drop of serpent venom can save a weak heart. An old man in Boatmen's Row needs it, and we haven't got a single drop left.\""]],
	"physician": [["Venom Sac", 1, "\"A mother of three has been poisoned, and only poison can drive out poison. I need a venom sac to prepare the medicine. I know how dangerous it is, and I would not ask you otherwise.\""]],
	"boatbuilder": [["Coarse Beast Hide", 3, "\"I want to line a new boat with beast hide, so that the rocks can't tear it open. Four families will sail in it. Three hides would be enough.\""]],
	"scholar": [["Thunder Feather", 1, "\"They say that a brush made from the feather of a thunder hawk never makes a mistake! The examination is close, and I cannot fail a fifth time! I would give everything for one!\""]],
	"widow": [["Spirit Ape Hide", 1, "\"My late husband always promised me a rug of spirit ape hide, and then he died. It is a foolish wish, but I would like to have it in my room at last.\""]],
	"foreman": [["Coarse Beast Hide", 3, "\"My people carry sacks until their shoulders bleed. With three good hides I could make pads for all of them. I've asked the guild, and the guild said no.\""]],
	"cook": [["Beast Bone", 3, "\"Soup from beast bones gives strength to the sick. I'd like to cook a big pot of it for Boatmen's Row. Could you bring me three bones, Immortal Master?\""]],
	"pilot": [["Thunder Feather", 1, "\"My father always had a thunder hawk's feather on his mast, and no lightning ever struck him. Mine has been stolen, and now I'm afraid of every cloud.\""]],
	"gardener": [["Beast Bone", 3, "\"The white peonies are dying, and the city lord loves them more than anything! Ground beast bone in the soil would save them. I need three, and I need them soon!\""]],
	"zither": [["Spirit Wolf Pelt", 1, "\"My zither is a hundred years old, and the damp air from the river is destroying the wood. If I could wrap it in wolf fur at night, I could save it.\""]],
	"storyteller": [["Iron Tusk", 1, "\"I tell the story of the great boar hunt every week, and nobody believes me! If I could lift up a real iron tusk at the end, they would scream with fear!\""]],
}
## Carry a letter: [where to, their words, what comes back].
const LETTERS := [
	["willow_ferry", "\"My sister lives in Willow Ferry. At her wedding I said something terrible to her, and we have not spoken for nine years. Would you take this letter to her?\"", "The sister in Willow Ferry reads the letter twice, and tears run down her cheeks. \"Nine years,\" she says. \"I have waited for this every single day.\" She gives you a jar of plums to take back."],
	["willow_ferry", "\"Long ago I did a great wrong to an old man in Willow Ferry. I have written down everything, and I ask him to forgive me. Please take it to him before I lose my courage.\"", "The old man in Willow Ferry reads slowly, and his lips move with every word. \"I forgave that many years ago,\" he says hoarsely. \"Say that my door is open, and that I still drink the same tea.\""],
	["willow_ferry", "\"Somebody in Willow Ferry has my grandmother's recipe for pickled plums, and has denied it for years! Please hand over this letter, and look closely at the face!\"", "In Willow Ferry the face above the letter turns dark red. \"I wanted to give it back every year, and I was too ashamed,\" somebody murmurs, and an old, stained piece of paper is laid into your hand."],
	["hunters_camp", "\"My brother ran away to the hunters' camp, because he wants to become a hero. He never writes. Please give him this letter, and tell me if he is still in one piece.\"", "The brother at the hunters' camp is healthy, and he has grown a beard. He reads the letter and quickly wipes his eyes. \"Say that I am well,\" he says, and he gives you a wolf's tooth on a string to take back."],
	["hunters_camp", "\"Somebody at the hunters' camp promised to come back in spring. Spring is long over, and I cannot sleep any more. Please take this letter there.\"", "At the hunters' camp you find a young hunter with an arm in a sling, who turns very red over the letter. \"I did not want to frighten anybody,\" the hunter says. The answer takes an hour, and it has only four words: I am coming home."],
]
## Who may be robbed at night, and of what.
const THIEF := {"storekeeper": "candied plums", "fruiter": "pears", "clothier": "blue ribbons", "fishseller": "small fish", "cook": "dumplings",
	"innkeeper": "blankets", "taverner": "wine cups", "pillclerk": "liquorice"}
## Who quarrels with whom.
const QUARREL := [["fruiter", "fishseller"], ["smith", "journeyman"], ["boatbuilder", "pilot"], ["scholar", "storyteller"], ["cook", "innkeeper"], ["gardener", "widow"],
	["accountant", "harbourmaster"], ["auctioneer", "appraiser"], ["physician", "pillmaster"], ["zither", "mistress"], ["captain", "hallclerk"], ["foreman", "guildmaster"]]

## How a friend greets you.
const HELLO := {
	"kind": "\"There you are, Immortal Master! Please sit down. I have told everybody here what you did for me.\"",
	"gruff": "\"It is you.\" The hard face grows a little softer. \"Come in. For you I have time.\"",
	"nosy": "\"Immortal Master! I have told your story in three streets already, and everybody wants to hear more! What have you done since then?\"",
	"shy": "\"I hoped that you would come,\" says a very quiet voice, and this time there is a smile with it.",
	"merry": "\"Make room, make room! Here comes the best cultivator in the whole city!\"",
	"proud": "\"I do not bow to many people, Immortal Master.\" But this time the bow is deep, and it comes from the heart.",
}

## Their thanks for something brought or a letter carried.
const THANKS := {
	"kind": "\"You really did it! May Heaven bless you, Immortal Master. Please do not go before you have eaten something.\"",
	"gruff": "There is a long silence. \"Thank you,\" says a rough voice at last. \"I did not believe that you would do it. I was wrong.\"",
	"nosy": "\"You did it! Was it far? Was it dangerous? Please tell me everything, from the beginning!\"",
	"shy": "\"Thank you,\" you hear, so quietly that you almost miss it. \"I will never forget this.\" There are tears in both eyes.",
	"merry": "\"You did it! I knew it, and I told everybody!\" Your hand is shaken so hard that your shoulder hurts.",
	"proud": "\"I do not like to be in anybody's debt. Please take this, and take my thanks with it. You have earned both, Immortal Master.\"",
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
		"thief": return "\"Somebody comes at night and steals %s, and never touches the money! It has been three nights now, and I am afraid. Would you keep watch with me?\"" % THIEF[w.role]
	return ["\"Immortal Master, somebody has done me a great wrong! Would you come with me and be our judge? If a cultivator says it, everybody has to believe it!\"", "\"We were such good friends, and now we have not spoken for a month. It hurts me every day. Would you come with me and help us?\"",
		"\"You belong to neither side, Immortal Master, and people listen to you. Would you come with me and put an end to a quarrel?\""][int(w.twist) - 1]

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
	return "%s Now %s is waiting for you in Qinghe City." % [LETTERS[int(m.k)][2], person(l, m.role).name]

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
		return "\"It does not matter,\" says %s, but anybody can see the disappointment." % p.name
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
			tips.append("\"%s? Sell it here, Immortal Master, and sell it today! The price has not been this good for a long time.\"" % k)
			break
	var d := Auction.days_left(l)
	if d > 0 and d <= 60:
		tips.append("\"There is a sale at the Jade Hammer in %d day%s. Take enough spirit stones with you, because the rich families never give way.\"" % [d, "" if d == 1 else "s"])
	for w in offers(l):
		if w.role != p.role:
			tips.append("\"%s is worried about something, but is too shy to ask you for help. Please go there and have a talk, Immortal Master.\"" % person(l, w.role).name)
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
