class_name Goods
extends RefCounted
## DESIGN/39 F (L5): what the craftsmen of a region make and what its people use up. When there is much, prices fall; when a
## master dies or everybody is away, they rise, and the price board names the reason. Also: selling what you made yourself.
## State: life.world.goods = {region: {pills, arms, charms}} (1.0 = as always); life.world.goods_base = the usual output;
##        life.world.my_sales = {place: {thing: [pieces, day]}}

const KINDS := {"alchemy": "pills", "forging": "arms", "talisman": "charms"}
const LIMIT := 0.25
const NOTICE := 0.12       # below this nobody speaks of it
const EATS := 4.0          # days until a shop has sold one of your pieces on
const STEP := 0.06         # each piece still on the shelf brings 6 % less
const PAYS := 0.42         # what a shop pays for a pill or a talisman

static func state(l: Life) -> Dictionary:
	if not l.world.has("goods"):
		var d := {}
		for reg in WorldMap.REGIONS:
			d[reg] = {"pills": 1.0, "arms": 1.0, "charms": 1.0}
		l.world["goods"] = d
		l.world["goods_base"] = output(l, l.c.day)
	return l.world.goods

## What all craftsmen make in a month: {region: {kind: n}}.
static func output(l: Life, day: float) -> Dictionary:
	var out := {}
	for reg in WorldMap.REGIONS:
		out[reg] = {"pills": 0.0, "arms": 0.0, "charms": 0.0}
	for p in Souls.living(l):
		var cr := Craft.craft_of(p)
		if cr == "" or String(p.goal.id) in ["heal", "live", "flee"]:
			continue
		var reg := String(WorldMap.loc(p.loc).get("region", ""))
		if out.has(reg):
			out[reg][KINDS[cr]] += pow(1.5, Craft.level_of(p, day)) * (1.6 if p.goal.id == "earn" else 1.0)
	return out

static func month(l: Life, day: float, r: RandomNumberGenerator) -> void:
	var s := state(l)
	var now := output(l, day)
	var base: Dictionary = l.world.goods_base
	for reg in s:
		for k in s[reg]:
			var usual := maxf(1.0, float(base[reg][k]))
			var made := clampf(float(now[reg][k]) / usual, 0.0, 2.0) if float(base[reg][k]) > 0.0 else 1.0
			var used := 1.0 + r.randf_range(-0.12, 0.12)
			if reg == "qinghe" and (World.raid_active(l) and k == "pills" or World.tide_active(l) and k != "pills"):
				used += 0.35
			var v := float(s[reg][k])
			s[reg][k] = snappedf(clampf(v + (made - used) * 0.09 - (v - 1.0) * 0.1, 0.4, 1.6), 0.001)
			base[reg][k] = snappedf(lerpf(usual, maxf(1.0, float(now[reg][k])), 0.012), 0.01)   # after some years the new is the usual

## +0.2 = a fifth dearer. 0 while nobody would notice.
static func shift(l: Life, reg: String, kind: String) -> float:
	if not l.world.has("goods"):
		return 0.0
	var x := (1.0 - float((l.world.goods as Dictionary).get(reg, {}).get(kind, 1.0))) * 0.6
	return 0.0 if absf(x) < NOTICE else clampf(x, -LIMIT, LIMIT)

## Which kind of goods a thing is: "pills", "arms", "charms" or "".
static func kind_of(id: String) -> String:
	if not Gear.item(id).is_empty():
		return "arms"
	if id.begins_with("tal_") or id.ends_with("_talisman"):
		return "charms"
	return "pills" if Cultivation.HUB_ITEMS.has(id) or id.begins_with("pill_") else ""

## The master craftsman people think of in a region ({} if there is none).
static func master(l: Life, reg: String, kind: String) -> Dictionary:
	var best := {}
	for p in Souls.living(l):
		if String(KINDS.get(Craft.craft_of(p), "")) == kind and String(WorldMap.loc(p.home).get("region", "")) == reg and (best.is_empty() or Craft.level_of(p, l.c.day) > Craft.level_of(best, l.c.day)):
			best = p
	return best

## Why, for the price board.
static func why(l: Life, reg: String, kind: String) -> String:
	var x := shift(l, reg, kind)
	if x == 0.0:
		return ""
	var what: String = {"pills": "pills", "arms": "weapons and armour", "charms": "talismans"}[kind]
	var one: String = {"pills": "alchemists", "arms": "smiths", "charms": "talisman masters"}[kind]
	if x < 0.0:
		var m := master(l, reg, kind)
		return "The %s of the region work day and night%s: there are more %s than buyers." % [one, "" if m.is_empty() else ", %s first of all" % m.name, what]
	for p in (l.world.souls.list as Dictionary).values():
		if p.has("died") and l.c.day - float(p.died) < 720.0 and String(KINDS.get(Craft.craft_of(p), "")) == kind and String(WorldMap.loc(p.home).get("region", "")) == reg:
			return "%s is dead, and nobody has taken over the work. There are too few %s." % [p.name, what]
	return "Too many %s are away or hurt. There are too few %s." % [one, what]

# ---------------------------------------------------------------- your own goods
static func sold(l: Life, thing: String) -> float:
	var s: Array = (l.world.get("my_sales", {}) as Dictionary).get(l.c.location, {}).get(thing, [0, 0])
	return maxf(0.0, float(s[0]) - (l.c.day - float(s[1])) / EATS)

## What a shop here pays for the next pill or talisman of this kind (0 = nobody wants it).
static func offer(l: Life, id: String, halo := false) -> int:
	var mk := String((l.here().get("services", {}) as Dictionary).get("market", ""))
	if mk == "":
		return 0
	var worth := 0.0
	if Cultivation.QUICK_PRICES.has(id):
		worth = float(Cultivation.QUICK_PRICES[id]) * 1.2
	else:
		var it: Dictionary = Cultivation.HUB_ITEMS.get(id, {})
		worth = float(it.get("worth", it.get("market", 0)))
	if worth <= 0.0 or kind_of(id) == "" or Demonic.ARTS.has(id):
		return 0
	var k := (1.0 + shift(l, String(l.here().get("region", "")), kind_of(id))) * float(WorldMap.MARKETS[mk].get("sell", 1.0)) * l.charm_mult(true) * (float(Craft.Q_PRICE[4]) * 0.7 if halo else 1.0)
	return maxi(1, floori(worth * PAYS * k * pow(1.0 - STEP, floorf(sold(l, id)))))

static func sell(l: Life, id: String) -> int:
	var halo := Craft.fine(l.c, id) > 0
	var n := offer(l, id, halo)
	var bag: Dictionary = l.c.combat_items if Cultivation.QUICK_PRICES.has(id) else l.c.items
	if n <= 0 or int(bag.get(id, 0)) <= 0:
		return 0
	if halo:
		Craft.swallow(l.c, id)
	bag[id] = int(bag[id]) - 1
	if not l.world.has("my_sales"):
		l.world["my_sales"] = {}
	if not l.world.my_sales.has(l.c.location):
		l.world.my_sales[l.c.location] = {}
	l.world.my_sales[l.c.location][id] = [sold(l, id) + 1.0, l.c.day]
	l.c.spirit_stones += n
	return n

# ---------------------------------------------------------------- herbs, ores, paper in the shops
const STALLS := {"qinghe": ["Spirit Grass", "Blood Ginseng", "Moondew Flower", "Black Iron", "Red Copper", "Talisman Paper", "Cinnabar"],
	"cloudmist": ["Spirit Grass", "Moondew Flower", "Frost Lotus", "Flame-Heart Fruit", "Thunder Moss", "Purple Lingzhi", "Frost Silver", "Talisman Paper", "Cinnabar"],
	"puppet": ["Ghost-Cap Mushroom", "Blood Ginseng", "Purple Lingzhi", "Red Copper", "Talisman Paper", "Cinnabar"],
	"wanbao": ["Blood Ginseng", "Frost Lotus", "Flame-Heart Fruit", "Thunder Moss", "Purple Lingzhi", "Dragon-Beard Vine", "Black Iron", "Red Copper", "Frost Silver", "Star Iron", "King's Core", "Talisman Paper", "Cinnabar"],
	"willow": ["Spirit Grass", "Talisman Paper", "Cinnabar"], "camp": ["Blood Ginseng", "Black Iron"], "peddler": ["Talisman Paper", "Cinnabar"]}
const ASKS := 2.2

static func stall_price(m: String, store: String) -> int:
	return maxi(1, roundi(float(Craft.MATS[m][0]) * (1.0 if Craft.MATS[m][1] == "paper" else ASKS) * float(WorldMap.MARKETS.get(store, {}).get("buy", 1.0))))

static func buy(l: Life, m: String, store: String, n := 1) -> bool:
	var cost := stall_price(m, store) * n
	if not m in STALLS.get(store, []) or l.c.spirit_stones < cost:
		return false
	l.c.spirit_stones -= cost
	l.c.materials[m] = int(l.c.materials.get(m, 0)) + n
	return true
