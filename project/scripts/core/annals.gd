class_name Annals
extends RefCounted
## DESIGN/36 (L4c c.7): the great things of the world, kept for ever, year by year. Every year gets a name from its greatest
## event. State: life.world.annals = [[day, weight, text]], oldest first.

const LEAST := 58.0
const MOST := 420
## words in the greatest event of a year -> the year's name (the first that fits)
const NAMES := [["has a new head", "The Year of the New Master"], ["Nascent Soul", "The Year When Heaven Bowed"], ["Gathering of Geniuses", "The Year of the Geniuses"], ["genius has appeared", "The Year of the Rising Star"],
	["treasury of the", "The Year of the Burned Treasury"], ["lightning has struck", "The Year of the Judgement"], ["has killed", "The Year of Blood"], ["old age", "The Year of the Last Breath"], ["died", "The Year of Mourning"], ["is dead", "The Year of Mourning"], ["will not come home", "The Year of the Empty House"], ["has won the", "The Year of the Ring"], ["breakthrough", "The Year of the Broken Step"],
	["Grand Competition", "The Year of the Ring"], ["has a new elder", "The Year of the New Elder"], ["Core Formation", "The Year of the Golden Core"], ["tide", "The Year of the Beasts"], ["raid", "The Year of Ash"]]

static func write(l: Life, day: float, w: float, text: String) -> void:
	if not l.world.has("annals"):
		l.world["annals"] = []
	var a: Array = l.world.annals
	a.append([snappedf(day, 0.1), snappedf(w, 0.1), text])
	if a.size() > MOST:   # of the older half the least important one goes
		var least := 0
		for i in a.size() / 2:
			if float(a[i][1]) < float(a[least][1]):
				least = i
		a.remove_at(least)

## Newest year first: [{year, name, lines}]; with `word` only what mentions it.
static func years(l: Life, word := "") -> Array:
	var by := {}
	for e in l.world.get("annals", []):
		if word.strip_edges() != "" and not String(e[2]).to_lower().contains(word.strip_edges().to_lower()):
			continue
		var y := floori(float(e[0]) / Cultivation.DAYS_PER_YEAR) + 1
		if not by.has(y):
			by[y] = []
		by[y].append(e)
	var out := []
	for y in by:
		var top: Array = (by[y] as Array).reduce(func(a, b): return a if float(a[1]) >= float(b[1]) else b)
		out.append({"year": y, "name": name_of(String(top[2])), "lines": by[y].map(func(e): return e[2])})
	out.sort_custom(func(a, b): return int(a.year) > int(b.year))
	return out

static func name_of(text: String) -> String:
	for n in NAMES:
		if text.contains(n[0]):
			return n[1]
	return "A Year That Was Remembered"
