class_name MissionHall
extends RefCounted
## M1b.2c 2.3 (DESIGN/15 §6; names in DESIGN/16): the sect Mission Hall 任务堂 and contribution points 贡献点.
## Your answers (2026-12-22):
##   - missions pay contribution plus some spirit stones; a missed deadline costs 10 contribution (never below 0);
##   - contribution buys sect-only goods at the Contribution Exchange (the sect store keeps its stone prices).
## M1b.3 part D (DESIGN/19 §5, §11): tasks are trips. The board shows BOARD_SIZE notices, refreshes monthly and you
## may hold MAX_ACTIVE. A trip (ink/events/tasks.ink) plays when you reach its place; it, a finished hunt and a
## won escort are then "ready" and paid when you hand them in at your own hall (gathering hands in materials).
## Cultivators past 20 without a sect may take trips at a sect's gate for half the stones ("outsiders").
## Promotions: servant → outer → inner → core. The monthly allowance is in allowance.gd.
## State: c.contribution; life.world.missions = {v, board, board_day, gates {loc: {board, day}}, active, next_id,
## bought, last_twist {trip: 1..3}, done_for {sect: n}}; c.flags.promo_tried {event: day}.
## An active task: {id, kind, sect, title, days, deadline, cp, stones, need, have, ready, grade, busy}
## + trip/twist/dest (trips), ground/beast (hunts), mat (gathering), dest (escorts, raids, old deliveries).

const VERSION := 2
const BOARD_SIZE := 4
const MAX_ACTIVE := 2
const REFRESH := 30.0
const MISS_PENALTY := 10
const GRADE2_BONUS := 1.5
const LATE_TASKS := 3       # outsider tasks for one sect before its steward offers a robe
const PROMOTE_CP := 100     # servant → outer
const PROMOTE_LAYER := 5
const PROMOTE_WAIT := 30.0
## The next rank from each rank: contribution needed (not spent), Qi Condensation layer, realm, the test event.
const PROMOTIONS := {
	"servant": {"rank": "outer", "cp": PROMOTE_CP, "layer": PROMOTE_LAYER, "realm": 1, "event": "outer_exam", "name": "the outer-disciple examination"},
	"outer": {"rank": "inner", "cp": 300, "layer": 9, "realm": 1, "event": "inner_exam", "name": "the inner gate"},
	"inner": {"rank": "core", "cp": 600, "layer": 0, "realm": 2, "event": "core_ceremony", "name": "the core disciple ceremony"},
}

## The five trips: days allowed, contribution, stones, the places per sect. A letter adds the road days to its pay.
const TRIPS := {
	"herbs": {"title": "Gather spirit herbs at %s", "days": 40, "cp": 16, "stones": 8, "places": {
		"Qingxu Sect": ["iron_tusk_hills", "forest_edge"], "Xuanji Sect": ["beast_garden", "rockfall_ravine"], "Xuesha Sect": ["blood_pens", "mistvenom_marsh"]}},
	"water": {"title": "Carry spring water from %s", "days": 40, "cp": 14, "stones": 6, "places": {
		"Qingxu Sect": ["willow_ferry"], "Xuanji Sect": ["hermits_peak"], "Xuesha Sect": ["mistvenom_marsh"]}},
	"sutra": {"title": "Find the lost sutra in %s", "days": 40, "cp": 16, "stones": 8, "places": {
		"Qingxu Sect": ["qinghe_city"], "Xuanji Sect": ["cloudmist_town"], "Xuesha Sect": ["puppet_village"]}},
	"flag": {"title": "Mend the formation flag at %s", "days": 40, "cp": 18, "stones": 9, "places": {
		"Qingxu Sect": ["iron_tusk_hills", "ancient_shrine"], "Xuanji Sect": ["rockfall_ravine", "hermits_peak"], "Xuesha Sect": ["mistvenom_marsh", "blood_altar"]}},
	"letter": {"title": "Deliver a sealed letter to %s", "days": 60, "cp": 14, "stones": 8, "places": {
		"Qingxu Sect": ["willow_ferry", "wanbao_city"], "Xuanji Sect": ["cloudmist_town", "wanbao_city"], "Xuesha Sect": ["puppet_village", "wanbao_city"]}},
}
const SERVANT_TRIPS := ["herbs", "water", "sutra", "flag"]   # letters, hunts, gathering and escorts from outer disciple

## Per sect: its hall (also its gate), hunting grounds (ground, beast), materials it wants, places its caravans go,
## its art's form.
const SECTS := {
	"Qingxu Sect": {"hall": "qingxu_sect", "hunts": [["hills", "boar"], ["baishou", "wolf"]],
		"mats": ["Iron Tusk", "Spirit Wolf Pelt"], "places": ["qinghe_city", "willow_ferry", "hunters_camp", "wanbao_city"], "form": "sword"},
	"Xuanji Sect": {"hall": "xuanji_sect", "hunts": [["beast_garden", "boar"], ["ravine", "ape"], ["cliffs", "hawk"]],
		"mats": ["Spirit Ape Hide", "Thunder Feather", "Iron Tusk"], "places": ["cloudmist_town", "hermits_peak", "wanbao_city"], "form": "finger"},
	"Xuesha Sect": {"hall": "xuesha_sect", "hunts": [["blood_pens", "serpent"], ["marsh", "serpent"], ["blood_pens", "wolf"]],
		"mats": ["Venom Sac", "Spirit Wolf Pelt"], "places": ["puppet_village", "mistvenom_marsh", "wanbao_city"], "form": "palm"},
}
const BEAST_MAT := {"boar": "Iron Tusk", "wolf": "Spirit Wolf Pelt", "ape": "Spirit Ape Hide", "serpent": "Venom Sac", "hawk": "Thunder Feather"}
const BEAST_NAME := {"boar": "iron-hide boars", "wolf": "spirit wolves", "ape": "stone-arm spirit apes", "serpent": "venom serpents", "hawk": "thunder hawks"}

## The Contribution Exchange 贡献兑换: id -> {name, cp, once?}. "manual" and "quarters" are special.
const EXCHANGE := [
	{"id": "foundation_pill", "cp": 120},
	{"id": "enlightenment_tea", "cp": 60},
	{"id": "soul_jade", "cp": 60},
	{"id": "pure_heart_pill", "cp": 70},
	{"id": "marrow_pill", "cp": 40, "sect": "Xuesha Sect"},
	{"id": "manual", "cp": 150, "once": true},
	{"id": "quarters", "cp": 200, "once": true},
]
const QUARTERS_QI := 1.2

# ---------------------------------------------------------------- state
static func data(l: Life) -> Dictionary:
	if not l.world.has("missions"):
		l.world["missions"] = {"v": VERSION, "board": [], "board_day": -999.0, "active": [], "next_id": 1, "bought": {}}
	var d: Dictionary = l.world.missions
	if int(d.get("v", 1)) < VERSION:   # a save from before part D: its notices are redrawn; missions you took stay
		d["v"] = VERSION
		d["board"] = []
		d["board_day"] = -999.0
	_drop_dark(d)
	return d

## Raid missions belong to the dark path: with it off they leave the board and your missions, without penalty or
## notice. Every read goes through data(), so switching it off hides them at once. The board refills monthly.
static func _drop_dark(d: Dictionary) -> void:
	GameSettings.load_once()
	if GameSettings.dark:
		return
	for key in ["board", "active"]:
		var list: Array = d.get(key, [])
		for m in list.duplicate():
			if String(m.kind) == "raid":
				list.erase(m)

static func sect_info(l: Life) -> Dictionary:
	return SECTS.get(l.c.sect, {})

## The sect whose gate you stand at as an outsider: past 20, without a sect, still in Qi Condensation ("" if not).
static func gate_sect(l: Life) -> String:
	if l.c.sect != "" or l.c.age_years() <= SectExam.MAX_AGE or l.c.realm != 1:
		return ""
	for name in SECTS:
		if l.c.location == String(SECTS[name].hall):
			return name
	return ""

## Your own sect's hall is here.
static func hall_here(l: Life) -> bool:
	var s := sect_info(l)
	return not s.is_empty() and l.c.location == String(s.hall)

static func is_servant(l: Life) -> bool:
	return l.c.rank == "servant"

static func add_cp(l: Life, n: int) -> void:
	l.c.contribution = maxi(0, l.c.contribution + n)

# ---------------------------------------------------------------- the board
## The notices you may read: your sect's, or (as an outsider) those of the gate you stand at.
static func board(l: Life) -> Array:
	var d := data(l)
	if l.c.sect != "":
		if l.c.day >= float(d.board_day) + REFRESH or (d.board as Array).is_empty() and float(d.board_day) < 0.0:
			d["board"] = _draw(l, l.c.sect)
			d["board_day"] = l.c.day
		return d.board
	var sect := gate_sect(l)
	if sect == "":
		return []
	if not d.has("gates"):
		d["gates"] = {}
	var g: Dictionary = d.gates.get(l.c.location, {})
	if g.is_empty() or l.c.day >= float(g.day) + REFRESH:
		g = {"board": _draw(l, sect), "day": l.c.day}
		d.gates[l.c.location] = g
	return g.board

## A month's notices, no kind twice.
static func _draw(l: Life, sect: String) -> Array:
	var pool: Array = SERVANT_TRIPS.duplicate()
	if l.c.sect == "":
		pool.append("letter")
	elif not is_servant(l):
		pool.append_array(["letter", "hunt", "gather", "escort"])
	var out := []
	if sect == "Xuesha Sect" and l.c.sect == sect and not is_servant(l) and GameSettings.dark and World.raid_active(l):
		out.append(_make(l, sect, "raid"))   # M1b.2c 2.5: the Xuesha Mission Hall posts a raid while the raids last
	while out.size() < BOARD_SIZE and not pool.is_empty():
		var i := l.rng.randi_range(0, pool.size() - 1)
		out.append(_make(l, sect, String(pool[i])))
		pool.remove_at(i)
	return out

static func _route_days(a: String, b: String) -> int:
	var r := WorldMap.route(a, b)
	return int(r.get("days", 6)) if not r.is_empty() else 6

## One notice: a trip id from TRIPS, or "hunt", "gather", "escort", "raid".
static func _make(l: Life, sect: String, kind: String) -> Dictionary:
	var d := data(l)
	var s: Dictionary = SECTS[sect]
	var rng := l.rng
	var m := {"id": int(d.next_id), "sect": sect, "have": 0, "need": 1}
	d["next_id"] = int(d.next_id) + 1
	var hunts := (s.hunts as Array).filter(func(h): return _band_ok(l, String(h[0])))
	if hunts.is_empty():
		hunts = [s.hunts[0]]
	match kind:
		"raid":
			var villages := World.raid_villages(l)
			var v: String = villages[rng.randi_range(0, villages.size() - 1)]
			m.merge({"kind": "raid", "dest": v, "days": 45, "cp": 40, "stones": 30,
				"title": "Lead the raid on %s" % WorldMap.loc(v).get("name", v)})
		"hunt":
			var h: Array = hunts[rng.randi_range(0, hunts.size() - 1)]
			var n := rng.randi_range(3, 5)
			m.merge({"kind": "hunt", "ground": h[0], "beast": h[1], "need": n, "days": 30, "cp": 6 * n, "stones": 5 * n,
				"title": "Cull %d %s at %s" % [n, BEAST_NAME.get(h[1], h[1]), CombatWorld.GROUNDS[h[0]].name]}, true)
		"gather":   # only materials from beasts you can hunt at your level
			var mats := (s.mats as Array).filter(func(mt): return hunts.any(func(h): return String(BEAST_MAT.get(String(h[1]), "")) == String(mt)))
			if mats.is_empty():
				mats = [BEAST_MAT[String(hunts[0][1])]]
			var mat: String = mats[rng.randi_range(0, mats.size() - 1)]
			var n2 := rng.randi_range(3, 5)
			m.merge({"kind": "gather", "mat": mat, "need": n2, "days": 45, "cp": 5 * n2, "stones": 3 * n2,
				"title": "Bring %d × %s to the hall" % [n2, mat]}, true)
		"escort":
			var dest: String = s.places[rng.randi_range(0, (s.places as Array).size() - 1)]
			var rd := _route_days(String(s.hall), dest)
			m.merge({"kind": "escort", "dest": dest, "days": rd * 2 + 10, "cp": 20 + rd, "stones": 15 + 2 * rd,
				"title": "Escort a sect caravan to %s" % WorldMap.loc(dest).get("name", dest)})
		_:
			var t: Dictionary = TRIPS[kind]
			var places := (t.places[sect] as Array).filter(func(p): return l.c.sect == sect or not WorldMap.LOCATIONS[p].has("members"))
			var place: String = places[rng.randi_range(0, places.size() - 1)]
			var road := _route_days(String(s.hall), place) if kind == "letter" else 0
			var cp := int(t.cp) + road
			var stones := int(t.stones) + road
			if l.c.sect != sect:   # outsiders are paid in stones only, and half
				cp = 0
				stones = roundi(stones / 2.0)
			m.merge({"kind": "trip", "trip": kind, "dest": place, "days": int(t.days), "cp": cp, "stones": stones,
				"title": String(t.title) % place_name(place)})
	return m

static func place_name(loc: String) -> String:
	var n := String(WorldMap.loc(loc).get("name", loc))
	return "the " + n if loc in ["ancient_shrine", "blood_altar"] else n

## A hunting ground near your level (its lowest band at most 3 layers above you).
static func _band_ok(l: Life, g: String) -> bool:
	return int(CombatWorld.GROUNDS[g].band[0]) <= int(l.ladder()) + 3

static func can_accept(l: Life) -> bool:
	return (data(l).active as Array).size() < MAX_ACTIVE

## "" if this notice can be taken, else why not.
static func accept_block(l: Life, m: Dictionary) -> String:
	if not can_accept(l):
		return "you hold %d tasks already" % MAX_ACTIVE
	if String(m.kind) == "trip" and (data(l).active as Array).any(func(a): return String(a.get("trip", "")) == String(m.trip)):
		return "you are on such a task already"
	return ""

static func accept(l: Life, mission_id: int) -> bool:
	var d := data(l)
	for m in board(l):
		if int(m.id) == mission_id and accept_block(l, m) == "":
			var a: Dictionary = (m as Dictionary).duplicate(true)
			a["deadline"] = l.c.day + float(a.days)
			if String(a.kind) == "trip":
				a["twist"] = _roll_twist(l, String(a.trip))
			d.active.append(a)
			board(l).erase(m)
			l.c.add_log("Took a task at the %s Mission Hall: %s." % [a.get("sect", l.c.sect), a.title])
			return true
	return false

## 1..3, never the one this trip had last time.
static func _roll_twist(l: Life, trip: String) -> int:
	var d := data(l)
	if not d.has("last_twist"):
		d["last_twist"] = {}
	var last := int(d.last_twist.get(trip, 0))
	var twist := l.rng.randi_range(1, 3) if last == 0 else (last + l.rng.randi_range(0, 1)) % 3 + 1
	d.last_twist[trip] = twist
	return twist

## What handing it in pays: {cp, stones}.
static func reward(m: Dictionary) -> Dictionary:
	var k := GRADE2_BONUS if int(m.get("grade", 1)) >= 2 else 1.0
	return {"cp": roundi(int(m.cp) * k), "stones": roundi(int(m.stones) * k)}

static func _own(l: Life, m: Dictionary) -> String:
	return String(m.get("sect", l.c.sect))   # missions from older saves carry no sect: they are your sect's

## You stand at the hall that pays this task.
static func at_hand_in(l: Life, m: Dictionary) -> bool:
	return l.c.location == String(SECTS.get(_own(l, m), {}).get("hall", ""))

static func _pay(l: Life, m: Dictionary) -> String:
	var r := reward(m)
	add_cp(l, int(r.cp))
	l.c.spirit_stones += int(r.stones)
	(data(l).active as Array).erase(m)
	l.c.stats["missions"] = int(l.c.stats.get("missions", 0)) + 1
	var got := "+%d spirit stones" % int(r.stones)
	if int(r.cp) > 0:
		got = "+%d contribution, %s" % [int(r.cp), got]
	l.c.add_log("Completed a task: %s (%s)." % [m.title, got], true)
	if l.c.sect != _own(l, m):
		var d := data(l)
		if not d.has("done_for"):
			d["done_for"] = {}
		d.done_for[_own(l, m)] = int(d.done_for.get(_own(l, m), 0)) + 1
	return "Task complete: %s. %s." % [m.title, got]

## Hand in a finished task at its hall (gathering uses up the materials). "" if you cannot.
static func hand_in(l: Life, mission_id: int) -> String:
	for m in data(l).active:
		if int(m.id) == mission_id and at_hand_in(l, m) and ready_to_hand_in(l, m):
			if String(m.kind) == "gather":
				l.c.materials[String(m.mat)] = int(l.c.materials[String(m.mat)]) - int(m.need)
			return _pay(l, m)
	return ""

## The work is done; only the walk to the hall is left.
static func ready_to_hand_in(l: Life, m: Dictionary) -> bool:
	if String(m.kind) == "gather":
		return int(l.c.materials.get(String(m.mat), 0)) >= int(m.need)
	return bool(m.get("ready", false))

# ---------------------------------------------------------------- the trips
## The task whose scene can be played where you stand ({} if none). `event` limits it to that trip's scene.
static func current_trip(l: Life, event := "") -> Dictionary:
	if not l.world.has("missions"):
		return {}
	for m in data(l).active:
		if String(m.kind) == "trip" and not bool(m.get("ready", false)) and String(m.dest) == l.c.location and (event == "" or event == "task_" + String(m.trip)):
			return m
	return {}

## The scene has begun: its deadline is not judged until it ends.
static func begin_trip(l: Life, event: String) -> void:
	var m := current_trip(l, event)
	if not m.is_empty():
		m["busy"] = true

## Ink task_done(grade): 0 failed, 1 done, 2 done very well. Returns a line.
static func task_done(l: Life, event: String, grade: int) -> String:
	var m := current_trip(l, event)
	if m.is_empty():
		return ""
	m.erase("busy")
	if grade <= 0:
		_fail(l, m, "the task was given up")
		return "You have nothing that you could bring back.%s" % (" The hall will strike it from your record (−%d contribution)." % MISS_PENALTY if l.c.sect != "" else "")
	_finish(l, m, grade)
	var hall := "the hall" if l.c.sect != "" else "the %s hall" % _own(l, m)
	var line := "Bring it back to %s." % hall
	if String(m.trip) == "letter":
		line = "Take word back to %s." % hall
	if grade >= 2:
		line += " It is worth more than they asked for, and they will reward you for it."
	return line

static func _finish(l: Life, m: Dictionary, grade: int) -> void:
	m["ready"] = true
	m["grade"] = grade
	if l.c.day > float(m.deadline):   # the scene itself ran past the date: there is still time to walk home
		m["deadline"] = l.c.day + _route_days(l.c.location, String(SECTS[_own(l, m)].hall)) + 3.0

# ---------------------------------------------------------------- outsiders
static func done_for(l: Life, sect: String) -> int:
	return int(data(l).get("done_for", {}).get(sect, 0))

## The steward of this gate has a robe for you.
static func late_open(l: Life) -> bool:
	var sect := gate_sect(l)
	return sect != "" and done_for(l, sect) >= LATE_TASKS

## Ink late_enter(): an outer disciple, with no joining gift.
static func late_enter(l: Life) -> String:
	if not late_open(l):
		return ""
	var sect := gate_sect(l)
	var loc := l.c.location
	SectExam.join_late(l, loc)
	l.c.add_log("Took an outer disciple's robe at the %s, without an examination." % sect, true)
	return "You are an outer disciple of the %s now. A room is yours on the mountain (Qi %.1f). Your allowance is %s each month." % [sect, WorldMap.START_CAVE_QI, Allowance.describe(l)]

# ---------------------------------------------------------------- hooks (fights, arrival, time)
## After a fight: hunts count the beasts you killed on their ground. Returns lines for the fight report.
static func on_fight(l: Life, r: Dictionary) -> Array:
	var out := []
	var sp := Life.split_fight(String(r.get("fight", "")))
	if sp[0] != "hunt" and sp[0] != "king":
		return out
	var kills: Dictionary = r.get("kills", {})
	for m in (data(l).active as Array).duplicate():
		if String(m.kind) != "hunt" or String(m.ground) != String(sp[1]) or bool(m.get("ready", false)):
			continue
		m["have"] = mini(int(m.need), int(m.have) + int(kills.get(String(m.beast), 0)))
		if int(m.have) >= int(m.need):
			_finish(l, m, 1)
			out.append("Task done: %s. Return to the hall." % m.title)
		elif int(kills.get(String(m.beast), 0)) > 0:
			out.append("Task: %d of %d %s." % [int(m.have), int(m.need), BEAST_NAME.get(String(m.beast), m.beast)])
	return out

## On arrival somewhere: a trip's scene plays at its place, an escort ends in a fight, a raid starts; a letter
## taken before part D is paid on arrival, as it was promised. Returns {event, lines}.
static func on_arrive(l: Life) -> Dictionary:
	var out := {"event": "", "lines": []}
	if not l.world.has("missions"):
		return out
	for m in (data(l).active as Array).duplicate():
		if String(m.get("dest", "")) != l.c.location:
			m.erase("busy")
			continue
		if bool(m.get("ready", false)):
			continue
		if String(m.kind) == "deliver":
			out.lines.append(_pay(l, m))
		elif String(m.kind) == "trip" and String(out.event) == "":
			out["event"] = "task_" + String(m.trip)
		elif String(m.kind) == "escort":
			out["event"] = "mission_escort"
		elif String(m.kind) == "raid" and World.raid_village_open(l):
			out["event"] = "raid_village"
	return out

## M1b.2c 2.5: you led the raid on this village: a raid mission for it is paid.
static func raid_done(l: Life) -> String:
	if not l.world.has("missions"):
		return ""
	for m in (data(l).active as Array).duplicate():
		if String(m.kind) == "raid" and String(m.dest) == l.c.location:
			return _pay(l, m)
	return ""

## The escort's ending fight (called from the event): a win is handed in at the hall, a loss fails the task.
static func escort_result(l: Life, won: bool) -> String:
	for m in (data(l).active as Array).duplicate():
		if String(m.kind) == "escort" and String(m.dest) == l.c.location and not bool(m.get("ready", false)):
			if won:
				_finish(l, m, 1)
				return "The carts are safe. Return to the hall for your reward."
			_fail(l, m, "the caravan was lost")
			return "The caravan is lost. The Mission Hall will strike it from your record (−%d contribution)." % MISS_PENALTY
	return ""

static func _fail(l: Life, m: Dictionary, why: String) -> void:
	(data(l).active as Array).erase(m)
	add_cp(l, -MISS_PENALTY)
	l.c.add_log("Failed a task (%s): %s.%s" % [why, m.title, _penalty_text(l)], true)

static func _penalty_text(l: Life) -> String:
	return " −%d contribution." % MISS_PENALTY if l.c.sect != "" else ""

## Each time time passes: tasks past their deadline fail.
static func tick(l: Life) -> void:
	if not l.world.has("missions"):
		return
	for m in (data(l).active as Array).duplicate():
		if l.c.day > float(m.deadline) and not (bool(m.get("busy", false)) and String(m.get("dest", "")) == l.c.location):
			_fail(l, m, "the deadline passed")
			l.news.append("A task ran out of time: %s.%s" % [m.title, _penalty_text(l)])

# ---------------------------------------------------------------- promotion
## The step above your rank ({} for core disciples, guest elders and the sectless).
static func next_promotion(l: Life) -> Dictionary:
	return PROMOTIONS.get(l.c.rank, {}) if l.c.sect != "" else {}

## Days before you may try again (0 when you may).
static func wait_days(l: Life) -> int:
	var p := next_promotion(l)
	if p.is_empty():
		return 0
	var at := float(l.c.flags.get("promo_tried", {}).get(String(p.event), -1e9))
	return maxi(0, ceili(at + PROMOTE_WAIT - l.c.day))

## A promotion test was sat: the next try is 30 days off.
static func tried(l: Life, event: String) -> void:
	var t: Dictionary = l.c.flags.get("promo_tried", {})
	t[event] = l.c.day
	l.c.flags["promo_tried"] = t

static func exam_needs(l: Life) -> String:
	var p := next_promotion(l)
	if p.is_empty():
		return ""
	var need := []
	if l.c.contribution < int(p.cp):
		need.append("%d / %d contribution" % [l.c.contribution, int(p.cp)])
	if l.c.realm < int(p.realm):
		need.append("Foundation Establishment")
	elif l.c.realm == 1 and l.c.layer < int(p.layer):
		need.append(Cultivation.realm_label(1, int(p.layer)))
	if wait_days(l) > 0:
		need.append("%d days' wait" % wait_days(l))
	return ", ".join(need)

## You may try for the next rank here and now.
static func can_take_exam(l: Life) -> bool:
	return hall_here(l) and not next_promotion(l).is_empty() and exam_needs(l) == ""

## The outer-disciple examination is passed.
static func promote(l: Life) -> void:
	if l.c.rank != "servant":
		return
	l.c.rank = "outer"
	l.c.add_log("Passed the outer-disciple examination of the %s: no longer a servant disciple." % l.c.sect, true)

## Ink rank_up(): the next rank, and the new allowance, in words.
static func rank_up(l: Life) -> String:
	var p := next_promotion(l)
	if p.is_empty() or l.c.rank == "servant":
		return ""
	l.c.rank = String(p.rank)
	l.c.add_log("Raised to %s of the %s." % [Cultivation.rank_name(l.c.rank), l.c.sect], true)
	return "You are %s of the %s now. Your allowance is %s each month." % [Cultivation.rank_with_article(l.c.rank), l.c.sect, Allowance.describe(l)]

## What the Contribution Exchange reminds you of: points spent there no longer count towards the next rank ("" at
## the top).
static func saving_text(l: Life) -> String:
	var p := next_promotion(l)
	if p.is_empty():
		return ""
	return "Saving for %s: %d / %d. Points you spend here no longer count towards it." % [p.name, l.c.contribution, int(p.cp)]

# ---------------------------------------------------------------- the Contribution Exchange
static func exchange(l: Life) -> Array:
	return EXCHANGE.filter(func(e): return not e.has("sect") or String(e.sect) == l.c.sect)

static func exchange_name(l: Life, e: Dictionary) -> String:
	match String(e.id):
		"manual": return "%s inheritance manual (spirit-grade)" % l.c.sect
		"quarters": return "Better quarters: your sect cave's Qi 1.0 → %.1f" % QUARTERS_QI
	return String(Cultivation.HUB_ITEMS.get(String(e.id), {}).get("name", e.id))

## "" if you may buy it, else why not.
static func exchange_block(l: Life, e: Dictionary) -> String:
	if bool(e.get("once", false)) and bool((data(l).bought as Dictionary).get(String(e.id), false)):
		return "already taken"
	if String(e.id) == "quarters" and l.c.caves.get(String(sect_info(l).get("hall", "")), {}).is_empty():
		return "you have no cave at the sect"
	if l.c.contribution < int(e.cp):
		return "needs %d contribution" % int(e.cp)
	return ""

static func buy(l: Life, item_id: String) -> String:
	for e in exchange(l):
		if String(e.id) != item_id or exchange_block(l, e) != "" or not hall_here(l):
			continue
		add_cp(l, -int(e.cp))
		if bool(e.get("once", false)):
			data(l).bought[item_id] = true
		match item_id:
			"manual":
				var form := String(sect_info(l).form)
				var art := {"form": form, "grade": "spirit", "affixes": [], "mastery": 5}
				art["name"] = Arts.manual_name(form, "spirit", l.c.element())
				l.c.manuals.append(art)
				l.c.add_log("Earned the %s from the %s." % [art.name, l.c.sect], true)
				return "You receive %s." % art.name
			"quarters":
				var cv: Dictionary = l.c.caves[String(sect_info(l).hall)]
				cv["qi"] = maxf(float(cv.get("qi", 1.0)), QUARTERS_QI)
				l.c.add_log("Moved into better quarters at the %s (Qi %.1f)." % [l.c.sect, QUARTERS_QI], true)
				return "Your cave at the sect is now Qi %.1f." % QUARTERS_QI
			_:
				l.c.items[item_id] = int(l.c.items.get(item_id, 0)) + 1
				return "You receive a %s." % exchange_name(l, e)
	return ""

## Where to go now for this task, in words.
static func where_text(l: Life, m: Dictionary) -> String:
	if ready_to_hand_in(l, m):
		return "return to the %s hall" % _own(l, m)
	match String(m.kind):
		"hunt": return "%d / %d at %s" % [int(m.have), int(m.need), CombatWorld.GROUNDS[m.ground].name]
		"gather": return "%d / %d in your storage pouch" % [mini(int(l.c.materials.get(String(m.mat), 0)), int(m.need)), int(m.need)]
	return "go to %s" % place_name(String(m.dest))

static func days_left(l: Life, m: Dictionary) -> int:
	return maxi(0, ceili(float(m.deadline) - l.c.day))

## The place this task points at on the map ("" for gathering).
static func mark_at(l: Life, m: Dictionary) -> String:
	if ready_to_hand_in(l, m):
		return String(SECTS[_own(l, m)].hall)
	if String(m.kind) == "hunt":
		return Life.ground_location(String(m.ground))
	return String(m.get("dest", ""))

## Journal lines for the active tasks.
static func journal(l: Life) -> Array:
	var out := []
	for m in data(l).get("active", []):
		var r := reward(m)
		out.append("%s — %s · %d days left (%s)" % [m.title, where_text(l, m), days_left(l, m),
			"+%d contribution" % int(r.cp) if int(r.cp) > 0 else "+%d stones" % int(r.stones)])
	return out
