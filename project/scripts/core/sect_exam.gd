class_name SectExam
extends RefCounted
## M1b.2c 2.6 (DESIGN/15 §6; names in DESIGN/16): the sect entrance examination 收徒大典 for Wanderers.
## Your answers (2026-12-22): each sect holds it once a year at its gate (rumoured a month ahead, open 10 days);
## only cultivators aged 20 or younger without a sect; one attempt per sect per year. Pass below Qi Condensation
## 5 and you join as a servant disciple; at QC 5 or higher, as an outer disciple. Failing means waiting a year
## (another sect may still be tried). Qingxu: a root reading and a sparring match. Xuanji: a formation puzzle
## (Comprehension or Divine Sense 22, or ten days and a coin's chance). Xuesha: the Blood Pit, beasts and no
## healing pills; it injures you either way.
## State: life.world.exams = {tried: {sect_loc: year}, rumoured: {sect_loc: year}}.

const MAX_AGE := 20.0
const OPEN_DAYS := 10.0
const RUMOUR_DAYS := 30.0
const OUTER_LAYER := 5

const EXAMS := {
	"qingxu_sect": {"sect": "Qingxu Sect", "zh": "清虚宗", "event": "exam_qingxu", "day": 60.0,
		"test": "a root reading and a sparring match"},
	"xuanji_sect": {"sect": "Xuanji Sect", "zh": "玄机宗", "event": "exam_xuanji", "day": 150.0,
		"test": "a formation puzzle"},
	"xuesha_sect": {"sect": "Xuesha Sect", "zh": "血煞宗", "event": "exam_xuesha", "day": 240.0,
		"test": "the Blood Pit"},
}

static func data(l: Life) -> Dictionary:
	if not l.world.has("exams"):
		l.world["exams"] = {"tried": {}, "rumoured": {}}
	return l.world.exams

static func year(l: Life) -> int:
	return int(floor(l.c.day / Cultivation.DAYS_PER_YEAR))

static func day_of_year(l: Life) -> float:
	return fposmod(l.c.day, Cultivation.DAYS_PER_YEAR)

static func is_open(l: Life, loc: String) -> bool:
	if not EXAMS.has(loc):
		return false
	var d := day_of_year(l) - float(EXAMS[loc].day)
	return d >= 0.0 and d < OPEN_DAYS

## Days until this sect's next examination opens (0 while it is open).
static func days_to_open(l: Life, loc: String) -> int:
	if is_open(l, loc):
		return 0
	return ceili(fposmod(float(EXAMS[loc].day) - day_of_year(l), Cultivation.DAYS_PER_YEAR))

static func tried_this_year(l: Life, loc: String) -> bool:
	return int((data(l).tried as Dictionary).get(loc, -1)) == year(l)

## Why you cannot take this sect's examination now ("" if you can).
static func blocked(l: Life, loc: String) -> String:
	if not EXAMS.has(loc):
		return "no examination here"
	if l.c.sect != "":
		return "you already belong to the %s" % l.c.sect
	if l.c.age_years() > MAX_AGE:
		return "the sects only take disciples aged %d or younger" % int(MAX_AGE)
	if tried_this_year(l, loc):
		return "you tried this year; come back next year"
	if not is_open(l, loc):
		return "the next examination opens in %d days" % days_to_open(l, loc)
	return ""

## Shown at a sect's gate to a Wanderer (empty when it would never apply).
static func gate_text(l: Life, loc: String) -> String:
	if not EXAMS.has(loc) or l.c.sect != "":
		return ""
	var why := blocked(l, loc)
	var e: Dictionary = EXAMS[loc]
	if why == "":
		return "Take the entrance examination 收徒大典 (%s)" % e.test
	return "Entrance examination 收徒大典 · %s" % why

## Entering the examination uses up this year's attempt.
static func begin(l: Life, loc: String) -> String:
	if blocked(l, loc) != "":
		return ""
	data(l).tried[loc] = year(l)
	return String(EXAMS[loc].event)

## You passed: you join the sect here, as a servant below QC 5, as an outer disciple from QC 5.
static func join(l: Life) -> String:
	var loc := l.c.location
	if not EXAMS.has(loc) or l.c.sect != "":
		return ""
	var e: Dictionary = EXAMS[loc]
	l.c.sect = String(e.sect)
	var outer := l.c.realm > 1 or l.c.layer >= OUTER_LAYER
	l.c.rank = "outer" if outer else "servant"
	l.c.contribution = 0
	l.c.caves[loc] = {"qi": WorldMap.START_CAVE_QI, "kind": "own", "until": -1.0}
	if String(e.sect) == "Xuesha Sect":
		l.c.flags["sutra_blood"] = true   # every Xuesha disciple is taught the Blood Devouring Sutra
	if l.world.has("missions"):
		l.world.erase("missions")   # a fresh Mission Hall record for the new sect
	var rk := "an outer disciple" if outer else "a servant disciple"
	l.c.add_log("Passed the entrance examination of the %s and joined as %s." % [e.sect, rk], true)
	return "You are %s of the %s %s now. A room is yours on the mountain (Qi %.1f)." % [rk, e.sect, e.zh, WorldMap.START_CAVE_QI]

## Monthly: a rumour a month before each examination (only while you could still take it).
static func month(l: Life) -> void:
	if l.c.sect != "" or l.c.age_years() > MAX_AGE:
		return
	for loc in EXAMS:
		var until := days_to_open(l, loc)
		var y := year(l) + (1 if float(EXAMS[loc].day) < day_of_year(l) else 0)
		if until > 0 and until <= int(RUMOUR_DAYS) and int((data(l).rumoured as Dictionary).get(loc, -1)) != y:
			data(l).rumoured[loc] = y
			l.add_rumour("The %s opens its gate to new disciples in %d days. They say anyone under twenty may try." % [EXAMS[loc].sect, until])
