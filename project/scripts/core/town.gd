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
			"spots": {"boars": ["Boar tracks", Rect2(860, 640, 460, 330)], "back": ["Back to the village", Rect2(40, 760, 420, 210)]},
			"hunt": {"flag": "town_boars", "event": "village_boars", "title": "Boar tracks", "fresh": "The roots are torn open, and the bark hangs from the trees in strips. In the mud you find prints as deep as your hand. At least two iron-hide boars were here, not an hour ago.",
				"old": "The prints in the mud are old and half full of rain. The boars have not come back yet."}},
		"clinic": "willow_clinic", "own": "home",
		"folk": ["shopkeeper", "keeper", "doctor", "headman", "ferryman", "fisher", "farmer", "weaver", "guard", "herbalist"],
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
		"clinic": "qinghe", "own": "huts", "folk": CITY,
	},
	# DESIGN/41 §1. "scene" = a place in data/places.json instead of one painted ground; the voices are in TownVoices, the menus
	# that are new in Frontier and FrontierMenus. "covers": seals of the old page that a building opens, so no button on top.
	"hunters_camp": {
		"scene": "town_hunters_camp",
		"spots": [["tower", "h_tower", 262, 606, 0.54], ["tavern", "h_tavern", 700, 604, 0.5], ["clinic", "h_yurt", 1142, 606, 0.56], ["huts", "h_hut", 1452, 604, 0.5],
			["furs", "h_furs", 400, 950, 0.6], ["shrine", "h_shrine", 1092, 948, 0.62], ["gate", "h_gate", 1650, 954, 0.72]],
		"decor": [["camp/palisade", 60, 540, 0.56, 11], ["camp/tent", 1700, 588, 0.62], ["camp/tent2", 1860, 606, 0.66], ["camp/frame", 62, 652, 0.62], ["camp/frame2", 930, 690, 0.58], ["camp/drying", 1332, 800, 0.66], ["crate", 1330, 930, 0.46], ["barrel", 1272, 936, 0.5]],
		"names": {"tavern": "The Old Bear (lodge)", "clinic": "Healer's tent", "huts": "Hunters' huts", "furs": "Fur trader", "tower": "Watchtower", "shrine": "Bone shrine", "gate": "Camp gate"},
		"wild": {"name": "The game trail", "scene": "wild_game_trail",
			"spots": {"boars": ["Wolf tracks", Rect2(820, 640, 480, 320)], "back": ["Back to the camp", Rect2(40, 760, 420, 210)]},
			"hunt": {"flag": "camp_wolves", "event": "camp_wolves", "title": "Wolf tracks", "fresh": "The prints run in one line, each paw in the track of the one before it. That is how wolves walk when they do not want to be counted. You count them anyway: three. The edges are still wet, and somewhere in front of you a crow flies up.",
				"old": "Snow, leaves or rain have covered the prints. No new pack has moved in yet. The hunters say that it takes about two months."}},
		"clinic": "camp", "own": "huts", "shut": ["tavern", "furs"], "folk": ["lodgekeeper", "furrier", "bonesetter", "watcher", "bonekeeper", "trapper", "beasthunter", "tanner", "scout"],
	},
	"qingxu_sect": TownSects.QINGXU,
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
	# Hunters' Camp
	"lodgekeeper": ["Keeper of the lodge", "tavern", "", [], 0],
	"furrier": ["Fur trader", "furs", "", [], 0],
	"bonesetter": ["Healer", "clinic", "", [], 0],
	"watcher": ["Captain of the watch", "tower", "", ["gate", "tavern"], 2],
	"bonekeeper": ["Keeper of the bones", "shrine", "", ["tavern", "huts"], 2],
	"trapper": ["Trapper", "huts", "", ["furs", "tavern", "gate"], 6],
	"beasthunter": ["Beast hunter", "gate", "", ["tavern", "tower", "clinic"], 5],
	"tanner": ["Tanner", "huts", "", ["furs", "shrine"], 4],
	"scout": ["Scout", "gate", "", ["tower", "tavern", "huts"], 4],
}
## Whose portrait stands beside a place's menu (if they are there today; else whoever is).
const HOSTS := {"shop": "shopkeeper", "tavern": ["keeper", "taverner", "lodgekeeper"], "clinic": ["doctor", "physician", "bonesetter"], "home": "headman", "gate": ["guard", "captain", "scout"], "ferry": "ferryman",
	"furs": "furrier", "tower": "watcher", "shrine": "bonekeeper",
	"store": "storekeeper", "smith": "smith", "pills": "pillmaster", "auction": "auctioneer", "lord": "citylord", "homes": "widow", "moon": "mistress",
	"guild": "guildmaster", "inn": "innkeeper", "quay": "harbourmaster", "huts": ["pilot", "tanner"]}
## Better clothes than village cloth: role -> [robe, [hue, saturation, brightness]].
const DRESS := {"citylord": ["elder", [0.02, 1.0, 0.72]], "guildmaster": ["elder", [0.6, 0.9, 0.62]], "auctioneer": ["inner", [0.12, 0.9, 0.95]], "mistress": ["inner", [0.92, 0.75, 1.0]],
	"widow": ["inner", [0.78, 0.6, 0.85]], "pillmaster": ["elder", [0.4, 0.7, 0.8]], "physician": ["inner", [0.45, 0.5, 0.9]], "hallclerk": ["servant", [0.6, 0.35, 0.8]],
	"captain": ["servant", [0.0, 0.8, 0.7]], "zither": ["disciple", [0.55, 0.35, 1.15]], "appraiser": ["servant", [0.1, 0.5, 0.75]],
	"furrier": ["servant", [0.06, 0.55, 0.72]], "watcher": ["servant", [0.32, 0.4, 0.6]]}
## Everybody else wears what fits their trade ("village" if nothing is said).
const CUT := {"storekeeper": "merchant", "shopkeeper": "merchant", "clothier": "merchant", "taverner": "merchant", "innkeeper": "merchant", "accountant": "scholar", "scholar": "scholar",
	"storyteller": "wanderer", "pilot": "wanderer", "harbourmaster": "fighter", "guard": "fighter", "herbalist": "wanderer", "hunter": "hunter", "headman": "scholar", "doctor": "scholar"}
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

## Everybody's work in this town.
static func roles(loc: String) -> Array:
	return data(loc).get("folk", [])

## What stays shut for a year after a fire.
static func shut(loc: String) -> Array:
	return data(loc).get("shut", ["shop", "tavern"])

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
	return place in shut(l.c.location) and World.burned(l, l.c.location)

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
	elif CUT.has(role):
		look.robe.id = CUT[role]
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
	"kind": ["\"Welcome, Immortal Master! Please sit down. You must be tired from the road.\"", "\"How good to see you again, Immortal Master! Have you eaten yet?\""],
	"gruff": ["\"What do you want?\" Then your robe is noticed, and there is a stiff bow. \"Forgive me, Immortal Master.\"", "\"You again. Good.\" A short nod. \"I have work to do, but you may ask.\""],
	"nosy": ["\"Is it true that you can fly, Immortal Master? And is it true that you never have to sleep?\"", "\"You are back! Where have you been? What have you seen? Please, tell me everything!\""],
	"shy": ["A very deep bow, and a very quiet voice. \"I greet the Immortal Master.\"", "\"Oh! I... good day, Immortal Master.\" Both cheeks turn red."],
	"merry": ["\"Look who is here! Now this can only be a good day!\"", "\"Immortal Master! You come at the right time, I am in a wonderful mood!\" The laugh that follows can be heard across the whole street."],
	"proud": ["\"I greet the Immortal Master.\" The bow is correct, and not a finger deeper than it has to be.", "\"My family has lived here for six generations, and we have never owed anybody anything. What can I do for you, Immortal Master?\""],
}
const FIRST := {"kind": "\"A new face! Be welcome here, Immortal Master. If you need anything, you only have to say so.\"", "gruff": "\"I do not know you.\" A long look at your weapon. \"You have not come to make trouble, have you, Immortal Master?\"", "nosy": "\"Who are you? Where do you come from? Are you a real Immortal Master?\"",
	"shy": "\"You are... a cultivator?\" The voice trembles, and the bow is very deep. \"Please forgive me, I did not see you coming.\"", "merry": "\"A stranger, and an Immortal Master too! What a day! Come closer, come closer!\"", "proud": "\"A cultivator.\" There is a short, stiff bow. \"I greet you. But I will not kneel, if you allow it.\""}
const WORK := {
	"shopkeeper": ["\"Everything I sell is plain and honest, Immortal Master. For finer goods you have to go to Qinghe City.\"", "\"If you have pelts or tusks, please bring them to me. The buyers from the city always want them, and I'll give you a fair price.\"", "\"I let people pay after the harvest. Half the village owes me money, but how can I be hard with them? Their children play with mine.\""],
	"keeper": ["\"The soup is mostly fish, but it's hot, and the rooms are dry. More I can't promise you, Immortal Master.\"", "\"The caravan guards talk a lot when they drink. Sit close to them and listen. That's how we heard about the last raid in time.\"", "\"On the Night of Burning the whole village comes to me. We burn the straw Sovereign down by the river, and then I give the children sweet rice.\""],
	"doctor": ["\"I can set bones and sew up wounds. Torn meridians are much harder, and the herbs for them are expensive. I'm sorry, Immortal Master.\"", "\"Last winter nine children had the fever. Eight of them are alive. I still think of the ninth every night.\"", "\"Please don't tell me that it's nothing. Every cultivator says that, and then I find a hole as deep as my finger.\""],
	"headman": ["\"We have forty houses and one ferry, and not even a wall. When the dogs bark at night, I'm on my feet before I'm awake.\"", "\"The Qingxu Sect protects us, and we're grateful for it. But their mountain is far away, Immortal Master, and the red robes come in a single night.\"", "\"Every year two of our young people go up to the sect as servants. It's a great honour. I only wish that they'd write to their mothers.\""],
	"ferryman": ["\"The river's strong today. Sit in the middle, Immortal Master, and hold on to the rope. I haven't lost a single passenger yet.\"", "\"Most of them are merchants for Wanbao. They count their money the whole way over, and they turn pale when the boat rocks.\"", "\"In the fog I can't see my own hands. Then the children stand on the bank and ring the bell, and I steer towards the sound.\""],
	"fisher": ["\"Carp in the morning, and eels at night. If the nets are full, we eat. If they're empty, we mend them and pray.\"", "\"There's something under the pier, as long as this boat! I saw its back! Nobody believes me, but I give it a fish every evening, so that it stays friendly.\"", "\"The nets were empty twice this week. The old people say that the river can feel it when the beasts are coming.\""],
	"farmer": ["\"The boars were in my field again last night. I work for a whole year, Immortal Master, and they need one hour to eat it.\"", "\"If the rain doesn't come soon, the millet will dry up. The children ask me about it every morning, and I don't know what to tell them.\"", "\"When I was small, the Testing Stone stayed grey for me. My mother wept, but I was glad. I didn't want to leave this place.\""],
	"weaver": ["\"I weave from the first light to the last. This cloth will keep somebody warm for twenty years, and I'm proud of that.\"", "\"Blue dye has become so expensive! All the young people want to look like disciples of the Qingxu Sect.\"", "\"Your sleeve is torn, Immortal Master. Please let me mend it. No, I don't want any money. You keep the beasts away from our children.\""],
	"guard": ["\"I've got one spear and good eyes, Immortal Master. That's enough for wolves. Against the red robes I can only ring the bell.\"", "\"There are new tracks in the woods. I hope that they're only from boars. I've told the children to stay inside the fence.\"", "\"If the bell rings at night, please come and help us. I know that I've got no right to ask you. But there are forty families behind this gate.\""],
	"storekeeper": ["\"Welcome to the Hundred Goods Store, Immortal Master! Please look around for as long as you like. If you can't find something, I'll order it from Wanbao!\"", "\"Please forgive me, but I can't buy hides and bones. The Merchants' Guild at the harbour takes them, and it pays at once.\"", "\"Last month robbers took two of my carts on the Wanbao road, and one of the drivers died. Now I can't sleep when a cart comes late.\""],
	"fruiter": ["\"Sweet pears from up the river! Please take one, Immortal Master. No, no, I don't want any money from you! I wouldn't dare!\"", "\"When the river's high, the boats come late, and half of my peaches are rotten. Then I have to ask for more. Please don't be angry with me.\"", "\"They say that the melons at the next stall are bigger than mine. That's a lie! I went over at night and measured every one of them with a string!\""],
	"clothier": ["\"This blue silk came over the mountains by mule. It was three months on the road, and two people died for it. Please touch it carefully, Immortal Master.\"", "\"The ladies in the Upper Town want silk, and the boatmen want cloth that dries quickly. I'm glad about both, for I've got four children to feed.\"", "\"Before the Night of Burning everybody buys red ribbons for the straw Sovereign. It's my best week of the whole year.\""],
	"smith": ["\"I can't forge a spirit weapon, Immortal Master, for I've got no Qi. But a blade from my fire doesn't break. I'll swear that before any judge.\"", "\"When the beasts come, everybody wants a spear by the evening. The last time I worked for three days without sleep, and it still wasn't enough.\"", "\"My eldest wants to become a cultivator. I say, learn to use the hammer first. A smith comes home to his family in the evening.\""],
	"journeyman": ["\"I've been standing at the bellows for seven years. When my masterpiece is finished, I'll have my own mark, and my mother will weep for joy.\"", "\"The master can hear a bad blow from across the street! Once I hammered in a dream, and in the morning I was scolded for it!\"", "\"At night I practise on old nails. Please don't tell the master how many I've ruined. It's two hundred and eleven.\""],
	"pillmaster": ["\"A single pill needs nine days of fire. If my hand trembles once, everything is lost. Please forgive me if I look tired, Immortal Master.\"", "\"The great sects make better pills than I do. But they do not sell to a mother whose child has a fever, and I do.\"", "\"Spirit herbs become more expensive every year. The gatherers have to go deeper and deeper into the forest, and not all of them come back.\""],
	"pillclerk": ["\"Please don't open the jars, Immortal Master! Last month somebody only smelled at one, and we had to carry him home!\"", "\"A Foundation Pill costs more than all the houses in my street. People come here only to look at the box, and then they go home very quietly.\"", "\"The master gives my mother her medicine for nothing. Nobody's supposed to know about it. Oh no, now I've told you!\""],
	"taverner": ["\"Sit down, sit down! The table at the window is always free for an Immortal Master. From there you can see the whole market.\"", "\"I hear a lot in this house. Buy a jar of wine, and I'll give you a place beside the caravan leaders. They come from everywhere.\"", "\"Last winter a cultivator broke eleven tables here in one evening. I didn't dare to ask for money. I was only glad that nobody had died.\""],
	"storyteller": ["\"Tonight I will tell how the Three Saints wept, and how they struck down the Mad Sovereign! When I tell that story, no seat stays empty!\"", "\"I have told the fall of Jiuchong four thousand times, Immortal Master, and I still weep at the end! Every single time! Ask anybody!\"", "\"The children always ask me what the Mad Sovereign looked like. Nobody knows, because of the mask of jade. That frightens them more than any monster.\""],
	"auctioneer": ["\"Everything that is sold in my hall is genuine, Immortal Master. My family has sworn that for five generations, and nobody has ever proved us wrong.\"", "\"I once sold a single pill for nine thousand spirit stones. It was so quiet in the hall that I could hear my own heart.\"", "\"Before each sale the list of goods hangs at our door. But be careful whom you outbid here. The great families do not forget it.\""],
	"appraiser": ["\"Nine of ten heirlooms that people bring me are false. Many of them weep when they hear it, but I have to tell them the truth.\"", "\"In my whole life I have held one real piece from the Jiuchong Sect in my hands. It was only a broken teacup. My hands trembled for an hour.\"", "\"If you find something old in a cave, do not clean it, and do not show it to anybody on the road. People have been killed for less.\""],
	"captain": ["\"Leave your weapon in its sheath, Immortal Master, and you are welcome here. I ask nothing else of anybody.\"", "\"I have forty guards for this whole city. If two cultivators fight in the street, all that we can do is to bring the people inside.\"", "\"In the evening I count the carts that are still out on the road. The gate stays open until the last of them is home.\""],
	"citylord": ["\"My grandfather built the river wall, and my father built the market. I only have to keep them standing, and in these times that is hard enough.\"", "\"The Qingxu Sect protects my city, and every year I send them a tenth of all that we earn. I have seen cities without a sect. I will never complain.\"", "\"I have nine hundred letters on my desk. They ask me for bread, for justice and for protection, and I cannot give everybody what they need.\""],
	"hallclerk": ["\"Please write your name here, and the reason for your visit there. The city lord will hear you, but it may take until tomorrow.\"", "\"I write down every birth and every death in this city. In spring there were more births than deaths. I was happy for the whole evening.\"", "\"Please do not lean on that shelf, Immortal Master! Those are the taxes of four generations, and there is no second copy!\""],
	"physician": ["\"On some mornings forty people are waiting at my door. I see the children first, whatever the rich families say about it.\"", "\"Even a body that is full of Qi needs sleep, Immortal Master. Please do not forget that. The young ones always forget it.\"", "\"Medicine for torn meridians costs more than a boatman earns in a year. I have to name the price every day, and I hate it every time.\""],
	"helper": ["\"I can already set a broken finger! Next year I may try an arm, if somebody breaks one!\"", "\"On my free days I go down to Boatmen's Row. They can't pay, but they give me fish, and they thank me so much that I'm ashamed.\"", "\"Yesterday somebody died while I was holding his hand. They say that you get used to it. I don't want to get used to it.\""],
	"mistress": ["\"We have music, good tea and a quiet garden. In my house nobody has to be strong, Immortal Master, not even you.\"", "\"What is said in my house stays in my house. That is why even elders of the great sects come here when their hearts are heavy.\"", "\"When I came to this city, I owned one dress and a zither. Today forty people eat at my table, and I am proud of every one of them.\""],
	"zither": ["\"I practise for six hours every day. When my fingers bleed, I bind them up and play on. I want to be the best in the kingdom.\"", "\"They always ask for the same song, about the three disciples who weep for their master. I play it every evening, and every evening somebody cries.\"", "\"Once a cultivator wept while I was playing. He was two hundred years old, and he said that his mother had sung that song to him.\""],
	"scholar": ["\"I have failed the imperial examination four times. But this year I will pass! I have sold my bed, so that I cannot sleep too long!\"", "\"The lowest stones in the old city wall are three thousand years old, and somebody has scratched a name out of one of them. I would give a year of my life to know whose it was.\"", "\"You will live so much longer than I will, Immortal Master. How many books one could read in that time! Forgive me. I envy you.\""],
	"widow": ["\"My late husband left me two ships and a mountain of debts. I have paid back every coin of it, and today I own five ships.\"", "\"Now they all want to marry me for my money. Last week one of them knelt in my garden for two hours, in the rain! I sent him an umbrella.\"", "\"On the first of every month I give rice to the poor. I was poor myself once, and I have not forgotten how hunger feels.\""],
	"gardener": ["\"The old plum tree by the wall flowered in the snow this year. I stood in front of it the whole morning and forgot all my work.\"", "\"The city lord wants peonies in the shade! Peonies, in the shade! I haven't slept for two nights!\"", "\"When the beasts came, they trampled all the young trees in this street. I've planted them again, every single one.\""],
	"guildmaster": ["\"Trade needs peace, Immortal Master. For every caravan that is lost, twenty families in this city go hungry.\"", "\"I buy pelts, tusks and feathers, and I pay everybody the same price, whether it is a beggar or an elder of a sect. You have my word on it.\"", "\"Every year I send presents to three sects, so that they leave my ships in peace. It costs me more than all my sailors together.\""],
	"accountant": ["\"One copper coin is missing! One! I've been counting since yesterday evening, and I won't go home before I've found it!\"", "\"In the year of the great flood we lost eleven boats. I wrote the names of the sailors into the book too, although nobody had told me to.\"", "\"If you sell too much of one thing at once, the price falls, Immortal Master. Wait for two months, and you'll get the old price again.\""],
	"innkeeper": ["\"The beds are dry, the walls are thick, and you can hear the river all night. You're welcome here, Immortal Master.\"", "\"Please don't fight inside the house! Last autumn two cultivators did, and we had to build a new roof.\"", "\"When a boat doesn't come home, the families wait here with me. I keep the fire burning, and I bring them tea. There's nothing more I can do.\""],
	"cook": ["\"Today there's eel. Yesterday there was eel too. The boatmen are complaining, but the river gives us nothing else!\"", "\"They say that Immortal Masters don't need to eat. But the last one had four bowls of my soup! Four! I'll tell my grandchildren about it!\"", "\"I always cook one pot more for the children of Boatmen's Row. The innkeeper knows about it, and we don't speak of it.\""],
	"harbourmaster": ["\"Every boat that leaves this harbour stands in my book, and every boat that comes home. Three of them haven't come back this year.\"", "\"In spring the water's too high, and in autumn the sandbanks come. I've got four good months, Immortal Master, and I thank Heaven for them.\"", "\"The boats from Wanbao carry everything, silk and salt, and sometimes people under the planks. I search every one of them myself.\""],
	"boatbuilder": ["\"I build every boat as if my own family had to sail in it. That takes longer, but I sleep well.\"", "\"I use camphor wood against the worms and cedar against the rot. It's expensive, but no boat of mine has ever sunk in a storm.\"", "\"You can stand on a flying sword? But what do you do when it rains? And where do you put your luggage?\""],
	"fishseller": ["\"Fresh fish, caught this morning! Look at the eyes, Immortal Master, they're still quite clear!\"", "\"The big fish go to the rich families in the Upper Town, and we eat the small ones. But we've always had enough, thank Heaven.\"", "\"The children here are afraid of the red robes. Every night they look under their beds. I tell them that the river keeps us safe.\""],
	"foreman": ["\"I've carried sacks since I was twelve. My shoulder hurts before the weather changes, so believe me, it'll rain tomorrow.\"", "\"Don't stand under the crane, Immortal Master! The rope's old, and the guild won't pay for a new one before winter.\"", "\"My people work from the first bell to the last, and it's hard work. But nobody here goes home hungry. I see to that myself.\""],
	"pilot": ["\"The river moves its bed every year. Where I could pass in spring, there's a sandbank now. You always have to keep your eyes open.\"", "\"If you see red robes on the bank at night, put out your lamp and row. That's the first thing I learned on this river.\"", "\"Once I took somebody in a grey robe across, in the middle of the night. He was very polite. But I couldn't hear his steps on the planks, and I've been afraid ever since.\""],
	# Hunters' Camp
	"lodgekeeper": ["\"Every cup on that shelf belongs to somebody. When somebody doesn't come back, I turn the cup over. Look for yourself how many are upside down.\"", "\"I cook whatever comes through the gate. Today it's boar, yesterday it was boar, and for tomorrow I'm praying for a deer.\"", "\"Knives stay in the beam beside the door, and quarrels stay outside. Whoever can't do that sleeps with the wolves. I've thrown out bigger ones than you, Immortal Master.\""],
	"furrier": ["\"Hold it up to the light! Not a single hole! A pelt like that goes to Wanbao, and there it'll hang on the shoulders of a lady who's never seen a wolf.\"", "\"I pay more than the city does, and I pay at once. Out here nobody knows if he'll still be alive tomorrow, so nobody sells on credit.\"", "\"I hunted for eleven years, and then a boar took my knee. Now I sit here and count pelts. But at night I still dream that I'm running.\""],
	"bonesetter": ["\"I can sew up a bite, and I can draw out poison. But please don't come to me after three days and tell me that it was only a scratch!\"", "\"I learned all this from a horse doctor in the Qinghe army. The hunters don't mind. A leg is a leg.\"", "\"Last night a young hunter died here. He called for his mother the whole time, and I told him that she was on her way. May Heaven forgive me that lie.\""],
	"watcher": ["\"I sit up there from dusk to dawn. One stroke of the bell means beasts, and two mean people. If you hear three, don't ask any questions. Run!\"", "\"On a clear evening I can see the Three Stones from the top. Sometimes the Silvermane is sitting there. It looks at our lights, and it doesn't move at all.\"", "\"I fell asleep on watch once, only once. That was the night when we lost nine people. I haven't slept well since then.\""],
	"bonekeeper": ["\"For every beast that we kill, we lay one bone on the pile, and we say thank you. The forest is counting, Immortal Master, and it doesn't forget.\"", "\"The young ones laugh at me. Then they come back from their first real hunt, as white as chalk, and they bring me candles.\"", "\"The great skull was here before the camp. Nobody knows what kind of beast it was. But look up: no hawk ever flies over this place.\""],
	"trapper": ["\"A rope, a bent branch and patience, that's all I need. The people with the swords run after a wolf for three days, and I catch mine while I'm asleep.\"", "\"I look after sixty traps, and I walk forty li every day. In six of them there's something. Once a year there's something in one of them that I'd rather not have caught.\"", "\"A she-wolf once bit off her own foot to get out of my trap. Since that day I check them twice, morning and evening. No creature should have to lie there for long.\""],
	"beasthunter": ["\"With a wolf you aim for the throat, and with a boar for the eye. If you meet a big serpent, you go home. I'm not ashamed of it, and I'm still alive.\"", "\"I've got twenty-two scars, and for each of them I can tell you the beast. This one here was the Silvermane. I was lucky, Immortal Master. It had already eaten.\"", "\"I send all my money to my sister in Qinghe City, for her children. She thinks that I'm a carpenter.\""],
	"tanner": ["\"You get used to the smell, and after a year you don't notice it any more. The others do. That's why I've always got a whole bench for myself in the lodge.\"", "\"Oak bark, water and three months of time, more it doesn't need. In the city they want it in three weeks, and after two winters their leather breaks.\"", "\"The pelt of a spirit wolf stays warm for weeks after the wolf is dead. At night I sometimes lay my hand on one. I can't explain it, but it comforts me.\""],
	"scout": ["\"I go ahead, I look, and I come back. The coming back is what they pay me for.\"", "\"It's two days to the Forest Edge if you walk fast. Stay on the left bank of the stream. On the right bank there are too many bones, and I don't know whose they are.\"", "\"I was in the Deep Forest once, for one hour. The trees there are as thick as houses, and I could hear them breathing. I'm not joking, Immortal Master! They were breathing!\""],
	"herbalist": ["\"At dusk the spirit herbs begin to glow a little. Some snakes do that too, so please be careful, Immortal Master.\"", "\"I never take the roots with me. If I leave them in the earth, our children will still find herbs here one day.\"", "\"The woods were quiet today, much too quiet. When the birds stop singing, I go home at once.\""],
}

## What somebody says today: a greeting in their own way, a line about their work, and what worries the village.
static func talk(l: Life, p: Dictionary) -> Array:
	if CityLaw.cold(l, p):   # DESIGN/28 d: a bad name
		return [CityLaw.COLD[p.trait]]
	var h := absi(hash("%s|talk|%d" % [p.name, floori(l.c.day)]))
	var out := []
	if float(p.met) < 0.0:
		out.append(TownVoices.FIRST.get(l.c.location, FIRST)[p.trait])   # DESIGN/41: every place has its own voice
		if String(p.before) != "":
			out.append("\"You knew %s? I am sorry. We carried the coffin to the graves some time ago. It was a peaceful death. I do this work now.\"" % p.before)
	elif Wishes.friend(l, p) > 0:   # DESIGN/28 e: you helped them
		out.append(Wishes.HELLO[p.trait])
		var tip := Wishes.tip(l, p)
		if tip != "":
			out.append(tip)
	else:
		out.append(TownVoices.HELLO.get(l.c.location, HELLO)[p.trait][h % 2])
	if TownVoices.WORRY.has(l.c.location):
		var worry := TownVoices.worry(l, h / 6)
		if worry != "":
			out.append(worry)
	elif World.burned(l, l.c.location):
		out.append("\"The red robes burned our houses, Immortal Master. We are building them up again, and everybody helps everybody. What else can we do?\"")
	elif World.tide_active(l):
		out.append("\"The beasts have reached the border! At night we can hear them howling, and we all sleep with our shoes on.\"")
	elif World.raid_active(l):
		out.append("\"They say that the red robes are on the river road. If the Xuesha come here, Immortal Master, will you stand with us?\"")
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

## The tracks in the wild place of this town: {flag, event, title, fresh, old}.
static func hunt(l: Life) -> Dictionary:
	return data(l.c.location).wild.hunt

static func boars_ready(l: Life) -> bool:
	return l.c.day >= float(l.c.flags.get(hunt(l).flag, -1.0))

static func hunt_boars(l: Life) -> String:
	l.c.flags[hunt(l).flag] = l.c.day + BOARS_DAYS
	return "event:" + String(hunt(l).event)
