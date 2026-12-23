class_name Nature
extends RefCounted
## DESIGN/39 D (L5): what grows in the wild places, runs low and comes back: herbs, ores and beasts.
## State: life.world.nature = {place: {material: stock}}; life.world.nests = {ground: 0.2..1}.

const DAYS := 2.0
## place: {material: [most, back per month]}
const FIELDS := {
	"willow_ferry": {"Spirit Grass": [16, 4.0], "Moondew Flower": [4, 0.7]},
	"iron_tusk_hills": {"Spirit Grass": [18, 5.0], "Black Iron": [26, 3.0], "Red Copper": [10, 1.2], "Flame-Heart Fruit": [5, 0.6]},
	"forest_edge": {"Spirit Grass": [24, 7.0], "Blood Ginseng": [9, 1.4], "Moondew Flower": [6, 1.0]},
	"spirit_spring": {"Moondew Flower": [16, 2.6], "Spirit Grass": [10, 3.0], "Purple Lingzhi": [2, 0.15]},
	"deep_forest": {"Blood Ginseng": [16, 2.2], "Purple Lingzhi": [5, 0.4], "Dragon-Beard Vine": [2, 0.05], "Nine-Leaf Soul Flower": [1, 0.004]},
	"beast_garden": {"Spirit Grass": [14, 4.0], "Blood Ginseng": [6, 1.0]},
	"rockfall_ravine": {"Black Iron": [20, 2.6], "Red Copper": [18, 2.2], "Flame-Heart Fruit": [10, 1.3], "Frost Silver": [4, 0.4]},
	"thundercloud_cliffs": {"Thunder Moss": [12, 1.6], "Frost Lotus": [8, 1.0], "Frost Silver": [8, 0.8], "Star Iron": [3, 0.14]},
	"hermits_peak": {"Frost Lotus": [12, 1.6], "Moondew Flower": [8, 1.2], "Purple Lingzhi": [4, 0.35], "Dragon-Beard Vine": [1, 0.03]},
	"mistvenom_marsh": {"Ghost-Cap Mushroom": [16, 2.4], "Purple Lingzhi": [3, 0.25], "Spirit Grass": [8, 2.0]},
	"blood_pens": {"Ghost-Cap Mushroom": [6, 1.0], "Red Copper": [8, 1.0], "Blood Ginseng": [6, 0.9]},
}
## How well it is hidden: how much Divine Sense helps to see it.
const HIDDEN := {"Purple Lingzhi": 0.5, "Dragon-Beard Vine": 0.25, "Nine-Leaf Soul Flower": 0.1, "Star Iron": 0.35, "Frost Silver": 0.7}

static func state(l: Life) -> Dictionary:
	if not l.world.has("nature"):
		var d := {}
		for loc in FIELDS:
			d[loc] = {}
			for m in FIELDS[loc]:
				d[loc][m] = snappedf(float(FIELDS[loc][m][0]) * 0.8, 0.01)
		l.world["nature"] = d
	return l.world.nature

static func grows(loc: String) -> bool:
	return FIELDS.has(loc)

## How full a place is, 0..1.
static func fullness(l: Life, loc: String) -> float:
	var a := 0.0
	for m in FIELDS[loc]:
		a += float(state(l)[loc].get(m, 0.0)) / float(FIELDS[loc][m][0])
	return a / (FIELDS[loc] as Dictionary).size()

static func words(l: Life, loc: String) -> String:
	var f := fullness(l, loc)
	return "untouched" if f > 0.85 else "rich" if f > 0.6 else "picked over" if f > 0.3 else "almost bare"

## Two days of searching. Returns {found: {material: n}, text}.
static func search(l: Life) -> Dictionary:
	var loc := l.c.location
	if not grows(loc):
		return {}
	var s: Dictionary = state(l)[loc]
	var ds := Attributes.d(l.c.attr("divine_sense"))
	var tries := clampi(5 + roundi(ds / 14.0) + (1 if l.rng.randf() < 0.5 + 0.01 * Attributes.d(l.c.fortune) else 0), 3, 12)
	var found := {}
	for i in tries:
		var sum := 0.0
		var w := {}
		for m in s:
			w[m] = floorf(float(s[m])) * clampf(float(HIDDEN.get(m, 1.0)) * (1.0 + ds / 50.0), 0.02, 1.0)
			sum += w[m]
		if sum < 1.0 and l.rng.randf() > sum:
			break
		var x := l.rng.randf() * sum
		for m in w:
			x -= w[m]
			if x <= 0.0 and w[m] > 0.0:
				found[m] = int(found.get(m, 0)) + 1
				s[m] = snappedf(float(s[m]) - 1.0, 0.01)
				break
	for m in found:
		l.c.materials[m] = int(l.c.materials.get(m, 0)) + int(found[m])
	l.pass_time(DAYS)
	return {"found": found, "text": _text(l, loc, found)}

static func _text(l: Life, loc: String, found: Dictionary) -> String:
	if found.is_empty():
		return "For two days you crawl through the undergrowth, and all you find are holes where others have dug before you. The earth needs time."
	var rare: Array = found.keys().filter(func(m): return int(Craft.MATS[m][0]) >= 60)
	if not rare.is_empty():
		return "On the second evening you stop so suddenly that a bird flies up. Between two stones, where a hundred people must have walked past it, there it is: %s! You hardly dare to breathe while you dig it out." % rare[0]
	return ["You walk slowly, with half-closed eyes, and let your Divine Sense run ahead over the ground. By the evening of the second day your bag is heavy.", "Knees in the mud, fingers in the cold earth. It is slow work, but it is quiet, and nobody wants to kill you.",
		"An old herb gatherer watches you for a while, shakes his head, and shows you which side of a slope you have to search. After that it goes better."][absi(hash("%s|%d" % [loc, floori(l.c.day)])) % 3]

# ---------------------------------------------------------------- beasts
static func herd(l: Life, ground: String) -> float:
	return float((l.world.get("nests", {}) as Dictionary).get(ground, 1.0))

static func hunted(l: Life, ground: String, king := false) -> void:
	if not l.world.has("nests"):
		l.world["nests"] = {}
	l.world.nests[ground] = snappedf(maxf(0.2, herd(l, ground) - (0.1 if king else 0.07)), 0.001)

static func herd_words(l: Life, ground: String) -> String:
	var h := herd(l, ground)
	return "" if h > 0.75 else "Fewer tracks than usual. This ground has been hunted a lot." if h > 0.45 else "The ground is almost empty. The beasts need some months of peace."

## Pelts and bones of a hunt: fewer when the ground is empty.
static func share(l: Life, ground: String, n: int) -> int:
	var v := n * clampf(0.35 + 0.65 * herd(l, ground), 0.35, 1.0)
	return floori(v) + (1 if l.rng.randf() < v - floorf(v) else 0)

# ---------------------------------------------------------------- a month
static func month(l: Life, r: RandomNumberGenerator) -> void:
	var s := state(l)
	for loc in FIELDS:
		for m in FIELDS[loc]:
			var f: Array = FIELDS[loc][m]
			s[loc][m] = snappedf(minf(float(f[0]), float(s[loc].get(m, 0.0)) + float(f[1])), 0.01)
	for p in Souls.living(l):   # the others search too
		if int(p.realm) <= 2 and Craft.craft_of(p) in ["alchemy", "forging"] and r.randf() < 0.3:
			var reg := String(WorldMap.loc(p.loc).get("region", ""))
			var near := FIELDS.keys().filter(func(x): return WorldMap.LOCATIONS[x].region == reg)
			if near.is_empty():
				continue
			var loc: String = near[r.randi() % near.size()]
			var ms: Array = (FIELDS[loc] as Dictionary).keys()
			for i in 2:
				var m: String = ms[r.randi() % ms.size()]
				if r.randf() < float(HIDDEN.get(m, 1.0)):
					s[loc][m] = snappedf(maxf(0.0, float(s[loc][m]) - 1.0), 0.01)
	for g in (l.world.get("nests", {}) as Dictionary).keys():
		l.world.nests[g] = snappedf(minf(1.0, float(l.world.nests[g]) + 0.09), 0.001)
