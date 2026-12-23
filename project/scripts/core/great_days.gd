class_name GreatDays
extends RefCounted
## DESIGN/41 §2 (L7): one great day in the year of every region. News a month before; whoever is there in that month may take
## part once. The first time the whole scene plays, in later years its short sister ("<id>_again").
## State: life.world.days = {id: [years taken part]}.

const LIST := {
	"day_lamps": {"month": 0, "region": "wanbao", "name": "the Feast of Ten Thousand Lamps", "places": ["wanbao_city"], "news": "In Wanbao they are already folding paper lamps. In a month the Feast of Ten Thousand Lamps begins."},
	"day_thunder": {"month": 5, "region": "yunmu", "name": "the Thunder Lecture", "places": ["thundercloud_cliffs", "xuanji_sect", "cloudmist_town", "hermits_peak"], "news": "Clouds are gathering over the Yunmu Mountains. In a month an old hermit will speak on the Thundercloud Cliffs, between two bolts."},
	"day_bloodmoon": {"month": 6, "region": "xuezhao", "name": "the Blood Moon Market", "places": ["puppet_village", "xuesha_sect", "mistvenom_marsh"], "news": "The mask makers of Puppet Village do not sleep any more. In a month the moon will be red."},
	"day_stag": {"month": 8, "region": "baishou", "name": "the Night of the White Stag", "places": ["hunters_camp", "forest_edge", "deep_forest", "spirit_spring"], "news": "The hunters are hanging up their bows. In a month the White Stag walks through the Baishou Forest."},
}

static func month_of(day: float) -> int:
	return posmod(floori(day / 30.0), 12)

static func year_of(day: float) -> int:
	return floori(day / Cultivation.DAYS_PER_YEAR)

static func taken(l: Life, id: String) -> Array:
	return (l.world.get("days", {}) as Dictionary).get(id, [])

## The great day that is being held where you are, and that you have not been to this year ("" if none).
static func here(l: Life) -> String:
	for id in LIST:
		if month_of(l.c.day) == int(LIST[id].month) and l.c.location in LIST[id].places and not taken(l, id).has(year_of(l.c.day)):
			return id
	return ""

## The scene to play, or "" if it is not written.
static func scene(l: Life, id: String) -> String:
	var ev := id if taken(l, id).is_empty() or not Director.index().has(id + "_again") else id + "_again"
	return ev if Director.index().has(ev) else ""

static func take_part(l: Life, id: String) -> String:
	if not l.world.has("days"):
		l.world["days"] = {}
	if not l.world.days.has(id):
		l.world.days[id] = []
	l.world.days[id].append(year_of(l.c.day))
	var ev := scene(l, id)
	var near := Souls.here(l).filter(func(p): return Souls.age(p, l.c.day) >= 18.0)
	var p: Dictionary = near[l.rng.randi() % near.size()] if not near.is_empty() else {}
	if p.is_empty():   # you are alone there: nobody from the last event may stand in this one
		l.world.erase("soul_ev")
		l.world.erase("soul_foe")
		return ev
	return Arcs.start(l, ev, p.id)

static func month(l: Life, day: float) -> void:
	for id in LIST:
		if month_of(day) == posmod(int(LIST[id].month) - 1, 12) and Director.index().has(id):
			if String(l.here().get("region", "")) == LIST[id].region or taken(l, id).size() > 0 or absi(hash("%s|%d" % [id, year_of(day)])) % 4 == 0:
				l.news.append(LIST[id].news)
