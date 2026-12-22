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
		"wild": {"name": "Willow woods", "art": "res://art/backdrops/willow_woods.jpg",
			"spots": {"boars": ["Boar tracks", Rect2(860, 640, 460, 330)], "back": ["Back to the village", Rect2(40, 760, 420, 210)]}},
		"clinic": "willow_clinic", "own": "home",
	},
	# DESIGN/28: three districts, each a picture of its own. decor = [piece or "plan:<id>", x, ground y, scale], not clickable.
	"qinghe_city": {
		"parts": {
			"market": {"name": "East Market", "art": "res://art/towns/qinghe_city.jpg",
				"spots": [["tavern", "c_tavern", 300, 584, 0.5], ["pills", "c_pills", 798, 584, 0.5], ["auction", "c_auction", 1300, 586, 0.5],
					["store", "c_store", 290, 950, 0.66], ["smith", "c_smith", 770, 950, 0.64], ["gate", "c_gate", 1664, 958, 0.62]],
				"decor": [["city/stall_red", 1346, 936, 0.86], ["city/stall_blue", 1096, 936, 0.8], ["barrel", 1226, 940, 0.5]]},
			"upper": {"name": "Upper Town", "art": "res://art/towns/qinghe_upper.jpg",
				"spots": [["lord", "c_lord", 1110, 640, 0.5], ["homes", "c_house2", 330, 604, 0.5],
					["clinic", "c_clinic", 400, 950, 0.64], ["moon", "c_moon", 1610, 950, 0.56]],
				"decor": [["plan:c_house", 1690, 600, 0.46]]},
			"harbour": {"name": "Harbour", "art": "res://art/towns/qinghe_harbour.jpg", "area": {"quay": Rect2(400, 235, 1060, 260)},
				"spots": [["quay", "", 700, 500, 1.0], ["huts", "home", 230, 628, 0.5], ["guild", "c_guild", 420, 950, 0.6], ["inn", "c_inn", 1590, 950, 0.6]],
				"decor": [["city/crane", 1180, 626, 0.62], ["city/sacks", 1010, 622, 0.72], ["crate", 890, 624, 0.5], ["barrel", 800, 626, 0.55], ["city/stall_blue", 560, 610, 0.68]]},
		},
		"names": {"tavern": "Drunken Moon Tavern", "pills": "Returning Spring Pill Hall", "auction": "Jade Hammer Auction House", "store": "Hundred Goods Store",
			"smith": "Cold Iron Smithy", "gate": "City gate", "lord": "City Lord's Hall", "homes": "Town houses", "clinic": "Clinic", "moon": "Moon-Viewing Pavilion",
			"huts": "Boatmen's Row", "quay": "The quay", "guild": "Merchants' Guild", "inn": "Boatmen's Inn"},
		"clinic": "qinghe", "own": "huts",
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
	# Qinghe City: East Market
	"storekeeper": ["Storekeeper", "store", "", [], 0],
	"fruiter": ["Fruit seller", "store", "", ["gate", "homes", "inn"], 3],
	"clothier": ["Cloth seller", "store", "", ["homes", "moon", "quay"], 4],
	"smith": ["Weapon smith", "smith", "", [], 0],
	"journeyman": ["Journeyman smith", "smith", "", ["tavern", "store"], 3],
	"pillmaster": ["Pill master", "pills", "", [], 0],
	"pillclerk": ["Pill hall clerk", "pills", "", ["clinic", "tavern"], 3],
	"taverner": ["Tavern keeper", "tavern", "", [], 0],
	"storyteller": ["Storyteller", "tavern", "", ["moon", "inn", "gate"], 4],
	"auctioneer": ["Auctioneer", "auction", "", ["guild", "tavern"], 2],
	"appraiser": ["Appraiser", "auction", "", ["smith", "pills", "guild"], 4],
	"captain": ["Gate captain", "gate", "", ["lord"], 2],
	# Upper Town
	"citylord": ["City lord", "lord", "", ["auction", "moon"], 2],
	"hallclerk": ["Hall clerk", "lord", "", ["guild", "gate"], 3],
	"physician": ["City physician", "clinic", "", [], 0],
	"helper": ["Physician's helper", "clinic", "", ["pills", "huts"], 3],
	"mistress": ["Mistress of the pavilion", "moon", "female", [], 0],
	"zither": ["Zither player", "moon", "", ["homes"], 2],
	"scholar": ["Scholar", "homes", "", ["tavern", "lord", "quay"], 6],
	"widow": ["Rich widow", "homes", "female", ["auction", "store", "moon"], 5],
	"gardener": ["Gardener", "homes", "", ["lord", "gate"], 5],
	# Harbour
	"guildmaster": ["Guild master", "guild", "", ["lord", "auction"], 1],
	"accountant": ["Guild accountant", "guild", "", ["quay"], 2],
	"innkeeper": ["Innkeeper", "inn", "", [], 0],
	"cook": ["Cook", "inn", "", ["quay", "store"], 3],
	"harbourmaster": ["Harbour master", "quay", "", ["guild", "inn"], 2],
	"boatbuilder": ["Boat builder", "quay", "", ["huts", "inn"], 3],
	"fishseller": ["Fish seller", "huts", "", ["quay", "store"], 6],
	"foreman": ["Dock foreman", "quay", "", ["inn", "guild"], 4],
	"pilot": ["River pilot", "huts", "", ["quay", "inn", "tavern"], 6],
}
## Whose portrait stands beside a place's menu (if they are there today; else whoever is).
const HOSTS := {"shop": "shopkeeper", "tavern": ["keeper", "taverner"], "clinic": ["doctor", "physician"], "home": "headman", "gate": ["guard", "captain"], "ferry": "ferryman",
	"store": "storekeeper", "smith": "smith", "pills": "pillmaster", "auction": "auctioneer", "lord": "citylord", "homes": "widow", "moon": "mistress",
	"guild": "guildmaster", "inn": "innkeeper", "quay": "harbourmaster", "huts": "pilot"}
## Better clothes than village cloth: role -> [robe, [hue, saturation, brightness]].
const DRESS := {"citylord": ["elder", [0.02, 1.0, 0.72]], "guildmaster": ["elder", [0.6, 0.9, 0.62]], "auctioneer": ["inner", [0.12, 0.9, 0.95]], "mistress": ["inner", [0.92, 0.75, 1.0]],
	"widow": ["inner", [0.78, 0.6, 0.85]], "pillmaster": ["elder", [0.4, 0.7, 0.8]], "physician": ["inner", [0.45, 0.5, 0.9]], "hallclerk": ["servant", [0.6, 0.35, 0.8]],
	"captain": ["servant", [0.0, 0.8, 0.7]], "zither": ["disciple", [0.55, 0.35, 1.15]], "appraiser": ["servant", [0.1, 0.5, 0.75]]}
const CITY := ["storekeeper", "fruiter", "clothier", "smith", "journeyman", "pillmaster", "pillclerk", "taverner", "storyteller", "auctioneer", "appraiser", "captain",
	"citylord", "hallclerk", "physician", "helper", "mistress", "zither", "scholar", "widow", "gardener",
	"guildmaster", "accountant", "innkeeper", "cook", "harbourmaster", "boatbuilder", "fishseller", "foreman", "pilot"]
const MOON_FEE := 6
const MOON_NEWS := 3          # a tavern gives one or two
const MOON_AGE := 18.0        # the Moon-Viewing Pavilion opens its door to adults only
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

## The districts of a town in order; none for a village, which is one picture.
static func districts(loc: String) -> Array:
	return (data(loc).get("parts", {}) as Dictionary).keys()

## What one picture shows: {name, art, spots, area, decor}.
static func view(loc: String, district := "") -> Dictionary:
	var ps: Dictionary = data(loc).get("parts", {})
	return data(loc) if ps.is_empty() else ps.get(district, ps.values()[0])

## The district a place is in ("" in a village).
static func district_of(loc: String, place: String) -> String:
	for id in districts(loc):
		if (view(loc, id).spots as Array).any(func(s): return s[0] == place):
			return id
	return ""

static func places(loc: String) -> Array:
	var out := []
	for id in (districts(loc) if not districts(loc).is_empty() else [""]):
		out.append_array((view(loc, id).spots as Array).map(func(s): return s[0]))
	return out

## Everybody's work in this town: the roles whose home place is here.
static func roles(loc: String) -> Array:
	var here := places(loc)
	return ROLES.keys().filter(func(x): return (x in CITY) == (loc == "qinghe_city") and ROLES[x][1] in here)

## Which shop of a city sells an item: pills in the Pill Hall, everything else in the store.
static func shelf(id: String) -> String:
	return "pills" if id.ends_with("_pill") or id.begins_with("pill_") or id == "qi_gathering" else "goods"

## The colours of a better robe, for PersonPortrait.show_person ([] = everyday cloth in its own colour).
static func robe(p: Dictionary) -> Array:
	return DRESS[p.role][1] if DRESS.has(p.role) else []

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
	var look := PersonLook.make(r, g, "village")
	if DRESS.has(role):
		look.robe.id = DRESS[role][0]
	return {"name": "%s %s" % [nm.surname, nm.given], "g": g, "role": role, "gen": gen, "trait": TRAITS[r.randi_range(0, TRAITS.size() - 1)],
		"born": snappedf(day - age * Cultivation.DAYS_PER_YEAR, 0.1), "dies": snappedf(r.randf_range(68.0, 90.0), 0.1),
		"look": look, "met": -1.0, "before": ""}

## The town's people today. Somebody who has died of old age is followed by a new adult in the same job.
static func folk(l: Life, loc: String) -> Array:
	if not has(loc):
		return []
	if not l.world.has("folk"):
		l.world["folk"] = {}
	var all: Dictionary = l.world.folk
	if not all.has(loc):
		all[loc] = {}
	var mine: Dictionary = all[loc]
	var jobs := roles(loc)
	for role in jobs:
		if not mine.has(role):
			mine[role] = _make(l, loc, role, 0, l.c.day, _names(mine))
		var p: Dictionary = mine[role]
		while age(l, p) >= float(p.dies):
			var died := float(p.born) + float(p.dies) * Cultivation.DAYS_PER_YEAR
			var next := _make(l, loc, role, int(p.gen) + 1, died, _names(mine))
			next.before = p.name if float(p.met) >= 0.0 else ""   # only if you knew them
			mine[role] = next
			p = next
	return jobs.map(func(role): return mine[role])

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
		if p.role in ([HOSTS.get(place, "")] if HOSTS.get(place, "") is String else HOSTS[place]):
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
	"storekeeper": ["\"A hundred goods, it says. I counted once. A hundred and four.\"", "\"Hides and bones go to the guild, dear customer. My floor remembers the last ones.\"", "\"If you cannot find it here, you do not need it. Or it is illegal.\""],
	"fruiter": ["\"Pears from upriver! They bruise if you look at them sternly.\"", "\"When the river is high, my prices are higher. I do not make the rain.\"", "\"Cultivators squeeze every peach. Peaches do not have meridians.\""],
	"clothier": ["\"This blue came by boat, by mule and by argument.\"", "\"The Upper Town wants silk. The Harbour wants something that dries.\"", "\"Your robe says 'poor sect'. I can make it say 'poor sect, good taste'.\""],
	"smith": ["\"Iron tells you when it is ready. Customers never do.\"", "\"A spirit weapon? Not from me. From me you get a blade that does not run away.\"", "\"When the beasts come, everybody wants a spear by the evening.\""],
	"journeyman": ["\"Seven years at the bellows. My left arm is a fairy, my right arm is an ox.\"", "\"The master hears a bad weld from across the street. I have seen it. Heard it. He heard it.\"", "\"One day my own mark will be on a sword. A small one. On the inside.\""],
	"pillmaster": ["\"A good pill is patience you can swallow.\"", "\"Three furnaces, two hundred herbs, and one rule: nobody talks to me during the third fire.\"", "\"The sects make better pills. They also blow up more often.\""],
	"pillclerk": ["\"Please do not open the jars. The last person laughed for two days.\"", "\"Foundation Pills are dear because everybody only needs one. Usually.\"", "\"I write the labels. If you ever get the wrong pill, it was the other clerk.\""],
	"taverner": ["\"The moon is drunk, the guests are drunk, I add water and stay sober.\"", "\"News is the cheapest thing on the table. People forget to take it with them.\"", "\"Upstairs drinks plum wine. Downstairs drinks what I say is plum wine.\""],
	"storyteller": ["\"Tonight: the fall of the Nine-Fold Heaven Sect! Again. They never let me tell another one.\"", "\"In my stories the hero is always handsome. You may sit in the front row anyway.\"", "\"Every tale is true once you have paid for it.\""],
	"auctioneer": ["\"A price is a story two people tell each other. I only hold the hammer.\"", "\"Never scratch your nose in my hall. A young lord bought a well that way.\"", "\"The next sale is being prepared. The doors open when the list is ready.\""],
	"appraiser": ["\"Fake. Oh, not you. That is a habit.\"", "\"Old and dirty is worth more than new and shining. In jade and in people.\"", "\"I once held a true heirloom of the Jiuchong Sect. For the space of a breath. Then its owner woke up.\""],
	"captain": ["\"Weapons stay in the sheath, quarrels stay outside. That is all the law I have by heart.\"", "\"Forty guards for four gates. The other three are bricked up, thank the river.\"", "\"Your kind can jump the wall. It is polite to use the gate.\""],
	"citylord": ["\"I rule a river, a wall and nine hundred complaints.\"", "\"The Qingxu Sect sends us blessings, and a bill. I keep both.\"", "\"A city lives on trade. Trade lives on nobody being eaten on the road.\""],
	"hallclerk": ["\"Form it into a line, please. You are a line of one. Good.\"", "\"Everything is written down. Everything. You were taller last time.\"", "\"The lord is busy. The lord is always busy. I am what is left.\""],
	"physician": ["\"I treat merchants for fat and boatmen for knives. You look like knives.\"", "\"Qi heals the body and ruins the sleep. Choose.\"", "\"People pay for the pill and ignore the advice. The advice was the medicine.\""],
	"helper": ["\"Hold this. No, higher. Thank you. What was wrong with you again?\"", "\"I can set a finger already. Nobody lets me near the legs.\"", "\"The Harbour cannot pay, so I go there on my free days. Do not tell the Pill Hall.\""],
	"mistress": ["\"Everybody comes to look at the moon. Nobody ever looks up.\"", "\"My house sells music and discretion. The second is dearer.\"", "\"I know who owes whom in this city. It keeps the roof on.\""],
	"zither": ["\"Seven strings, and still people ask for the one song.\"", "\"I play softer when somebody is lying. You would be surprised how soft it gets.\"", "\"A cultivator once wept at the third verse. He tipped badly.\""],
	"scholar": ["\"I have failed the examination four times. The examiners are very consistent.\"", "\"Look at the old wall by the moat: three kinds of stone. Somebody rebuilt this city twice and wrote it down nowhere.\"", "\"You live for centuries and read so little. It hurts me.\""],
	"widow": ["\"My husband left me two ships and his mother. The ships were kinder.\"", "\"I bid on things I do not want, to see who sweats.\"", "\"Do sit. Not on that one, it is older than your sect.\""],
	"gardener": ["\"Blossoms again. Everybody claps. Nobody sweeps.\"", "\"These trees flower when they are frightened. They have had a fine few years.\"", "\"The lord wants peonies in the shade. I nod, and plant ferns.\""],
	"guildmaster": ["\"Buy when they weep, sell when they sing. The rest is carrying.\"", "\"Salt goes up, silk comes down, and everybody pays my bridge.\"", "\"Bring me pelts and tusks. I pay the same to a beggar and to an immortal. Little.\""],
	"accountant": ["\"One grain is missing. One. I will be here tonight.\"", "\"People lie. Numbers only get tired.\"", "\"The guild lost money once. The page is framed.\""],
	"innkeeper": ["\"Dry beds, thick walls, thin soup. I tell everybody first, so nobody shouts later.\"", "\"Boatmen sleep like stones and snore like boats.\"", "\"No fighting indoors. The river is right there, use it.\""],
	"cook": ["\"Eel today. Yesterday also eel. The river decides the menu.\"", "\"Immortals say they do not need to eat. Then they smell this.\"", "\"If it moves, it is fresh. If it stops, it is soup.\""],
	"harbourmaster": ["\"Every boat has a name, a load and a lie. I write down the first two.\"", "\"High water in spring, sand banks in autumn. In between I sleep.\"", "\"Wanbao boats pay late, Yunmu boats pay in tea.\""],
	"boatbuilder": ["\"A hull is like a promise. You find out in the first storm.\"", "\"Camphor against worms, cedar against rot, a prayer against pilots.\"", "\"You fly on a sword? Where do you put the cargo?\""],
	"fishseller": ["\"Fresh! That one winked at you.\"", "\"My hands smell, my money does not.\"", "\"The big ones go to the Upper Town. The honest ones stay here.\""],
	"foreman": ["\"Up on your shoulder, down on the stones, a hundred times. That is my cultivation.\"", "\"Do not stand under the crane. It has opinions.\"", "\"My people carry what your spirit beasts will not.\""],
	"pilot": ["\"The river moves its bed every year, like a guest who cannot sleep.\"", "\"I read water. Books keep still, that is cheating.\"", "\"Red sails on the horizon mean Wanbao. Red robes mean row.\""],
	"herbalist": ["\"Spirit herbs glow a little at dusk. So do some snakes.\"", "\"I leave the roots. Those who take the roots come only once.\"", "\"The woods were quiet today. I do not like them quiet.\""],
}

## What somebody says today: a greeting in their own way, a line about their work, and what worries the village.
static func talk(l: Life, p: Dictionary) -> Array:
	if CityLaw.cold(l, p):   # DESIGN/28 d: a bad name
		return [CityLaw.COLD[p.trait]]
	var h := absi(hash("%s|talk|%d" % [p.name, floori(l.c.day)]))
	var out := []
	if float(p.met) < 0.0:
		out.append(FIRST[p.trait])
		if String(p.before) != "":
			out.append("\"You knew %s? Gone, some time ago now. I do this work these days.\"" % p.before)
	elif Wishes.friend(l, p) > 0:   # DESIGN/28 e: you helped them
		out.append(Wishes.HELLO[p.trait])
		var tip := Wishes.tip(l, p)
		if tip != "":
			out.append(tip)
	else:
		out.append(HELLO[p.trait][h % 2])
	if World.burned(l, l.c.location):
		out.append("\"Look at it. We are building again. We always build again.\"")
	elif World.tide_active(l):
		out.append("\"The beasts are on the border. We sleep with our shoes on.\"")
	elif World.raid_active(l):
		out.append("\"Red robes on the river road, they say. If the Xuesha come here, will you stand with us?\"")
	var money := Prices.talk(l, p.role)
	if money != "":
		out.append(money)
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
