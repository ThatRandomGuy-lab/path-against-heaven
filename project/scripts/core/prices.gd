class_name Prices
extends RefCounted
## DESIGN/28 b: prices that move in the Qinghe towns, each with a reason. Everything reads RULES: the shops, the arrow
## beside a price, the guild's price board, the tavern's tips and the tests.
## What is happening comes from the world's own clock (raid, tide) or from the year itself (harvest, river), so no dice of
## the life are used. The only thing saved is what you sold: world.sold = {store: {material: [pieces, day]}}.

const STORES := ["qinghe", "willow", "willow_clinic"]
const FADE := 60.0            # days until a raid's or a tide's prices are back to normal
const LIMIT := 0.4            # nothing moves further than this
const FREE := 5               # pieces of one material a store takes at the full price
const STEP := 0.04            # each piece above that brings 4% less
const GOOD_HARVEST := 0.3     # share of years
const BAD_HARVEST := 0.25
const FLOOD := 0.3
const FLOOD_DAYS := 30.0
const YEAR := 360.0
const AUTUMN := 180.0         # the harvest counts from early autumn to the end of late autumn
const AUTUMN_DAYS := 90.0

## cause -> [what the board calls it, item ids / gear slots / material names, change at full strength]
const RULES := {
	"raid": [["Meridian Healing Pills", ["healing_pill"], 0.4],
		["Vitality Pills and talismans", ["pill_vitality", "tal_edge", "tal_bind", "tal_meteor"], 0.25],
		["Pelts and hides", ["Coarse Beast Hide", "Spirit Wolf Pelt", "Spirit Ape Hide"], -0.25]],
	"tide": [["Weapons", ["weapon"], 0.35], ["Robes, boots, belts and hairpins", ["robe", "boots", "belt", "head"], 0.2],
		["Beast materials", ["material"], -0.3]],
	"harvest_good": [["Bath herbs and Vitality Pills", ["tempering_herbs", "pill_vitality"], -0.2]],
	"harvest_bad": [["Bath herbs and Vitality Pills", ["tempering_herbs", "pill_vitality"], 0.25]],
	"flood": [["Qi Gathering, Qi and Jade-Face Pills", ["qi_gathering", "pill_qi", "jade_face_pill"], 0.15],
		["Clothes and jewellery", ["robe", "boots", "belt", "head", "pendant", "ring"], 0.15],
		["Materials from upriver (ape hides, thunder feathers, venom sacs)", ["Spirit Ape Hide", "Thunder Feather", "Venom Sac"], 0.15]],
}
## cause -> [beside a price, on the board]
const WHY := {
	"raid": ["the raids", "The Xuesha raids: everybody wants medicine, nobody wants pelts."],
	"tide": ["the beast tide", "The beast tide: blades and armour sell out, and hunters bring in more than anybody can use."],
	"harvest_good": ["good harvest", "A good harvest: herbs by the cartload."],
	"harvest_bad": ["poor harvest", "A poor harvest: herbs are scarce."],
	"flood": ["high water", "High water on the river: few boats come through."],
	"name": ["your name", "Your name: the shops of the city ask a tenth more."],
	"friends": ["your friends", "Your friends among the traders take a little off."],
	"sold": ["you sold a lot", "You sold a lot of it lately."],
}
## A trader's own words about it.
const TALK := {
	"raid": "\"The raids eat medicine faster than anybody can boil it. I did not make the price, the red robes did.\"",
	"tide": "\"With the beasts at the border, people pay for iron and give away tusks. Sell your spare blade now, keep your pelts.\"",
	"harvest_good": "\"Herbs on every cart this autumn. Fill your jars while it lasts.\"",
	"harvest_bad": "\"Rain at the wrong time. Do not ask me what herbs cost, I might cry.\"",
	"flood": "\"High water. The boats sit in the reeds, and I sell what I have left.\"",
}
const TRADERS := ["storekeeper", "fruiter", "clothier", "smith", "journeyman", "pillmaster", "pillclerk", "guildmaster", "accountant", "harbourmaster", "foreman", "shopkeeper", "herbalist"]

# ---------------------------------------------------------------- what is happening
## {cause: strength 0..1}. A raid or a tide counts in full while it lasts and fades over FADE days.
static func causes(l: Life) -> Dictionary:
	var out := {}
	for pair in [["raid", World.raid(l)], ["tide", l.world.tide]]:
		var t: Dictionary = pair[1]
		if String(t.get("stage", "")) == "active":
			out[pair[0]] = 1.0
		elif t.has("end") and l.c.day >= float(t.end) and l.c.day < float(t.end) + FADE:
			out[pair[0]] = 1.0 - (l.c.day - float(t.end)) / FADE
	var y := year(l)
	var d := fposmod(l.c.day, YEAR)
	var h := harvest(l, y)
	if h != "" and d >= AUTUMN and d < AUTUMN + AUTUMN_DAYS:
		out[h] = 1.0
	var f := flood_day(l, y)
	if f >= 0.0 and d >= f and d < f + FLOOD_DAYS:
		out["flood"] = 1.0
	return out

static func year(l: Life) -> int:
	return floori(l.c.day / YEAR)

## The years are fixed for each life: no dice of the life are thrown.
static func _luck(l: Life, what: String, y: int) -> float:
	var r := RandomNumberGenerator.new()   # neighbouring years have neighbouring hashes, so a hash alone is not a dice
	r.seed = hash("%s|%s|%d|%d" % [what, l.c.name, roundi(l.c.birth_day), y])
	r.randf()
	return r.randf()

static func harvest(l: Life, y: int) -> String:
	var k := _luck(l, "harvest", y)
	return "harvest_good" if k < GOOD_HARVEST else ("harvest_bad" if k < GOOD_HARVEST + BAD_HARVEST else "")

## The day of the year the river rises (in spring), or -1.
static func flood_day(l: Life, y: int) -> float:
	var k := _luck(l, "river", y)
	return floorf(30.0 + k / FLOOD * 30.0) if k < FLOOD else -1.0

# ---------------------------------------------------------------- the price
static func _keys(item: String) -> Array:
	if Gear.ITEMS.has(item):
		return [String(Gear.ITEMS[item].slot)]
	return [item, "material"] if Cultivation.MATERIAL_PRICES.has(item) else [item]

## How much one cause moves this thing at full strength.
static func effect(cause: String, item: String) -> float:
	for r in RULES[cause]:
		for k in _keys(item):
			if k in r[1]:
				return r[2]
	return 0.0

static func mult(l: Life, item: String, store: String) -> float:
	if not store in STORES:
		return 1.0
	var m := 1.0
	var now := causes(l)
	for k in now:
		m *= 1.0 + effect(k, item) * float(now[k])
	return clampf(m, 1.0 - LIMIT, 1.0 + LIMIT)

## " (▲ the raids)", " (▼ good harvest)", or "" when the price is as always. Selling: your own sales count too.
static func tag(l: Life, item: String, store: String, selling := false) -> String:
	if not store in STORES:
		return ""
	var m := mult(l, item, store)
	var best := ""
	var most := 0.0
	var now := causes(l)
	for k in now:
		var e := effect(k, item) * float(now[k]) * signf(m - 1.0)
		if e > most:
			most = e
			best = k
	if selling:
		var s := cut(sold(l, item, store))   # the next piece
		if s > 0.0 and (best == "" or s > most or m > 1.0):
			best = "sold"
			m *= 1.0 - s
	if not selling and CityLaw.markup(l, store) > 1.0 and (best == "" or absf(m - 1.0) < 0.1):
		best = "name"
		m = CityLaw.MARKUP
	elif not selling and best == "" and Wishes.discount(l, store) < 1.0:
		best = "friends"
		m = Wishes.discount(l, store)
	if best == "" or absf(m - 1.0) < 0.01:
		return ""
	return " (%s\u00a0%s)" % ["▲" if m > 1.0 else "▼", String(WHY[best][0]).replace(" ", "\u00a0")]

# ---------------------------------------------------------------- your own sales
## Pieces of this material the store still has too many of: they are gone after FADE days.
static func sold(l: Life, item: String, store: String) -> float:
	var s: Array = l.world.get("sold", {}).get(store, {}).get(item, [0, 0])
	return float(s[0]) * clampf(1.0 - (l.c.day - float(s[1])) / FADE, 0.0, 1.0)

## What is taken off the next piece when the store has `have` of yours.
static func cut(have: float) -> float:
	return clampf(STEP * (floorf(have) + 1.0 - FREE), 0.0, LIMIT)

## Spirit stones for `n` pieces, one after the other.
static func sale(l: Life, item: String, n: int, store: String, each: float) -> int:
	var have := sold(l, item, store)
	var now := each * mult(l, item, store)
	var sum := 0.0
	for i in n:
		sum += now * (1.0 - cut(have + i))
	return maxi(1, roundi(sum))

static func note_sale(l: Life, item: String, n: int, store: String) -> void:
	if not store in STORES:
		return
	if not l.world.has("sold"):
		l.world["sold"] = {}
	if not l.world.sold.has(store):
		l.world.sold[store] = {}
	l.world.sold[store][item] = [sold(l, item, store) + n, l.c.day]

# ---------------------------------------------------------------- the board, the tavern, the traders
## The guild's price board: [[heading, [line, ...]], ...]; empty when everything costs what it always costs.
static func board(l: Life) -> Array:
	var out := []
	var now := causes(l)
	for k in now:
		var lines := []
		for r in RULES[k]:
			var p := roundi(absf(float(r[2])) * float(now[k]) * 100.0)
			if p > 0:
				lines.append("%s %s %d%%" % [r[0], "▲" if float(r[2]) > 0.0 else "▼", p])
		if not lines.is_empty():
			out.append([String(WHY[k][1]) + (" Falling back to normal." if float(now[k]) < 1.0 else ""), lines])
	var mine := []
	for item in l.world.get("sold", {}).get("qinghe", {}):
		var c := cut(sold(l, item, "qinghe"))
		if c > 0.0:
			mine.append("%s ▼ %d%%" % [item, roundi(c * 100.0)])
	if not mine.is_empty():
		out.append([String(WHY.sold[1]), mine])
	return out

## What a careful listener hears about a month early.
static func tips(l: Life) -> Array:
	var out := []
	if World.raid_rumoured(l):
		out.append("A Xuesha buyer paid double for bandages. When the red robes ride, healing pills in Qinghe cost nearly half as much again. Stock up now, and sell your pelts first.")
	if World.tide_rumoured(l):
		out.append("The smiths of Qinghe City are hiding their blades: when the beasts come, iron goes up by a third and tusks are worth nothing. Sell your beast materials now.")
	var d := fposmod(l.c.day, YEAR)
	var y := year(l)
	if d >= AUTUMN - 30.0 and d < AUTUMN:
		match harvest(l, y):
			"harvest_good": out.append("The herb fields along the river stand shoulder high. Wait for autumn: bath herbs and Vitality Pills will be cheap.")
			"harvest_bad": out.append("Rust in the herb fields. By autumn, bath herbs and Vitality Pills will cost a quarter more.")
	var f := flood_day(l, y)
	if f >= 0.0 and d >= f - 30.0 and d < f:
		out.append("There is too much snow in the mountains, the pilots say. In spring the river will rise, and everything that comes by boat gets dearer for a month.")
	return out

## One sentence from somebody who sells things, or "".
static func talk(l: Life, role: String) -> String:
	if not role in TRADERS or not l.c.location in ["qinghe_city", "willow_ferry"]:
		return ""
	var now := causes(l)
	var best := ""
	for k in now:
		if float(now[k]) >= 0.5 and (best == "" or float(now[k]) > float(now[best])):
			best = k
	return String(TALK.get(best, ""))
