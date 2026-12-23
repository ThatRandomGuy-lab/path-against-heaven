class_name SectLife
extends RefCounted
## DESIGN/41 §1 (L7): small things that one can do inside a sect besides missions, shop and workshop: reading and copying in
## the sutra library, and one old custom for each mountain. Who stands where today. State: c.flags.sect_life = {what: day it can
## be done again}.

const READ_DAYS := 10.0
const READ_COST := 10           # contribution
const READ_GAIN := 0.4          # Comprehension; a month of Dao contemplation in a sect gives 0.9
const READ_AGAIN := 90.0
const COPY_DAYS := 10.0
const COPY_PAY := 6             # contribution
const COPY_GAIN := 0.1          # Dao Heart
const COPY_AGAIN := 30.0
const REPORT_COST := 2          # contribution for the reports of the hunting disciples
const RITE_AGAIN := 30.0
## One custom for each mountain: a day, once a month. hurt = [chance, days of injury]
const RITES := {
	"qingxu_sect": {"attr": "dao_heart", "gain": 0.2, "hurt": [0.0, 0.0], "log": "Struck the old bell of the Qingxu Sect"},
	"xuanji_sect": {"attr": "qi_control", "gain": 0.25, "hurt": [0.25, 5.0], "log": "Stood on the Thunder Terrace of the Xuanji Sect"},
	"xuesha_sect": {"attr": "body", "gain": 0.3, "hurt": [1.0, 4.0], "log": "Stood in the dark river of the Xuesha Sect until dawn"},
}
## Where the twelve are to be found.
const TWELVE := {"old_liu": "s_gate", "su_wan": "s_craft", "zhou_hao": "s_ring", "fang_ji": "s_hall", "shen_lan": "s_library", "bai_ruxue": "s_ring", "xiao_chengfeng": "s_rite", "qin_wuya": "s_hall",
	"granny_mei": "s_gate", "chi_yao": "s_craft", "xue_lang": "s_ring", "ku_rong": "s_hall"}

static func data(l: Life) -> Dictionary:
	if not l.c.flags.has("sect_life"):
		l.c.flags["sect_life"] = {}
	return l.c.flags.sect_life

static func wait(l: Life, what: String) -> int:
	return maxi(0, ceili(float(data(l).get(what, -1.0)) - l.c.day))

static func sect_of(loc: String) -> String:
	return People.sect_at(loc)

static func member(l: Life) -> bool:
	return People.member_here(l)

static func _again(n: int) -> String:
	return "" if n == 0 else "again in %d day%s" % [n, "" if n == 1 else "s"]

# ---------------------------------------------------------------- who stands where
## A disciple's corner for these three days: craftsmen work, elders sit in the halls, the young ones are in the ring.
static func place_of(l: Life, p: Dictionary) -> String:
	var h := absi(hash("%s|%d" % [p.id, floori(l.c.day / 3.0)]))
	if Craft.craft_of(p) != "" and h % 3 < 2:
		return "s_craft"
	var where: Array = ["s_hall", "s_library", "s_hall", "s_rite"] if p.rank == "elder" else ["s_ring", "s_tasks", "s_library", "s_store", "s_ring", "s_rite", "s_cave", "s_gate"]
	return where[(h / 3) % where.size()]

static func souls_at(l: Life, place: String) -> Array:
	return Souls.here(l).filter(func(p): return place_of(l, p) == place)

## The one of the twelve whose place this is ("" if it is nobody's, or if you may not speak to them).
static func one_of_twelve(l: Life, place: String) -> String:
	for id in People.here(l):
		if TWELVE.get(id, "") == place:
			return id
	return ""

# ---------------------------------------------------------------- the sutra library
static func read_block(l: Life) -> String:
	if not member(l):
		return "only for disciples"
	if wait(l, "read") > 0:
		return _again(wait(l, "read"))
	return "" if l.c.contribution >= READ_COST else "%d contribution" % READ_COST

static func read(l: Life) -> String:
	if read_block(l) != "":
		return ""
	data(l)["read"] = l.c.day + READ_AGAIN
	l.c.contribution -= READ_COST
	var got := l.c.add_attr("comprehension", READ_GAIN * (1.0 + 0.01 * Attributes.d(l.c.attr("comprehension"))), true)
	l.c.add_log("Read in the sutra library of the %s for ten days." % l.c.sect)
	if not l.pass_time(READ_DAYS, true, Cultivation.ROAD_RATE):
		return "Your head sinks on the open book, and it does not rise again."
	return (TownSects.READ[l.c.location] as Array)[floori(l.c.day / 10.0) % 2] + (" (Comprehension +%.1f)" % got if got > 0.0 else " (These books can teach you nothing more at this realm.)")

static func copy_block(l: Life) -> String:
	return "only for disciples" if not member(l) else _again(wait(l, "copy"))

static func copy(l: Life) -> String:
	if copy_block(l) != "":
		return ""
	data(l)["copy"] = l.c.day + COPY_AGAIN
	MissionHall.add_cp(l, COPY_PAY)
	l.c.add_attr("dao_heart", COPY_GAIN, true)
	l.c.add_log("Copied old books for the %s (+%d contribution)." % [l.c.sect, COPY_PAY])
	if not l.pass_time(COPY_DAYS, true, Cultivation.ROAD_RATE):
		return "The brush falls out of your hand, and a long black line runs across the page."
	return "For ten days you sit between two piles of paper, and you copy one stroke after the other. On the first evening your thoughts still run in all directions. On the last evening there is only the brush. The librarian looks through your pages and nods. (+%d contribution, Dao Heart +%.1f)" % [COPY_PAY, COPY_GAIN]

static func report_block(l: Life) -> String:
	return "only for disciples" if not member(l) else "" if l.c.contribution >= REPORT_COST else "%d contribution" % REPORT_COST

## What the hunting disciples wrote down: every ground that you may enter, the one that teaches you most first.
static func reports(l: Life) -> Array:
	var gs: Array = CombatWorld.GROUNDS.keys().filter(func(g): return l.ground_open(g) and Life.ground_location(g) != "")
	gs.sort_custom(func(a, b): return l.danger_factor(a) > l.danger_factor(b))
	return gs.map(func(g):
		var gd: Dictionary = CombatWorld.GROUNDS[g]
		var way := WorldMap.route(l.c.location, Life.ground_location(g))
		var herd := Nature.herd_words(l, g)
		var over: bool = (float(gd.band[0]) + float(gd.band[1])) * 0.5 - l.ladder() >= 4.0
		return ["%s · %s" % [gd.name, Cultivation.band_text(gd.band)], "%d days away · insight ×%.2f%s. %s%s" % [roundi(float(way.get("days", 0)) * l.travel_mult()), l.danger_factor(g), ", but far above your strength" if over else "",
			"There are many tracks." if herd == "" else herd, "" if String(gd.king) == "" else " The %s is alive." % CombatWorld.ENEMIES[gd.king].name if l.king_alive(g) else " Its king has been slain."]])

static func buy_reports(l: Life) -> bool:
	if report_block(l) != "":
		return false
	l.c.contribution -= REPORT_COST
	return true

# ---------------------------------------------------------------- the custom of the mountain
static func rite_block(l: Life) -> String:
	if not member(l) and l.c.location != "qingxu_sect":   # the old bell belongs to everybody
		return "only for disciples"
	if wait(l, "rite_" + l.c.location) > 0:
		return _again(wait(l, "rite_" + l.c.location))
	return "you are injured" if float(RITES[l.c.location].hurt[0]) > 0.0 and l.c.injury_days > 0.0 else ""

static func rite(l: Life) -> String:
	if rite_block(l) != "":
		return ""
	var loc := l.c.location
	var r: Dictionary = RITES[loc]
	data(l)["rite_" + loc] = l.c.day + RITE_AGAIN
	var got := l.c.add_attr(r.attr, float(r.gain), true)
	var hurt := l.rng.randf() < float(r.hurt[0])
	l.c.add_log("%s." % r.log)
	if not l.pass_time(1.0):
		return "It was your last day under this sky."
	if hurt:
		l.c.injury_days = maxf(l.c.injury_days, float(r.hurt[1]))
	var end: Array = ["%s +%.1f" % [Attributes.NAME[r.attr], got] if got > 0.0 else "%s: nothing more to gain at this realm" % Attributes.NAME[r.attr]] + (["injured for %d days" % int(r.hurt[1])] if hurt else [])
	return "%s (%s)" % [TownSects.RITE[loc][1 if hurt and float(r.hurt[0]) < 1.0 else 0], ", ".join(end)]
