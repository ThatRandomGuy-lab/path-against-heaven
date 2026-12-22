class_name MissionHall
extends RefCounted
## M1b.2c 2.3 (DESIGN/15 §6; names in DESIGN/16): the sect Mission Hall 任务堂 and contribution points 贡献点.
## Your answers (2026-12-22):
##   - missions pay contribution plus some spirit stones; a missed deadline costs 10 contribution (never below 0);
##   - contribution buys sect-only goods at the Contribution Exchange (the sect store keeps its stone prices);
##   - a Qingxu servant disciple does chores, and is promoted to outer disciple after 100 contribution,
##     Qi Condensation 5 and the outer-disciple examination (an Ink event with a test fight).
## Only your own sect's hall serves you. The board offers BOARD_SIZE missions and refreshes monthly; you may
## hold MAX_ACTIVE. Hunts and deliveries finish by themselves (the hall's jade slip records them); gathering
## is handed in at the hall; an escort ends in a fight when you arrive (the "mission_escort" event).
## State: c.contribution; life.world.missions = {board, board_day, active, next_id}.

const BOARD_SIZE := 3
const MAX_ACTIVE := 2
const REFRESH := 30.0
const MISS_PENALTY := 10
const PROMOTE_CP := 100
const PROMOTE_LAYER := 5

## Per sect: its hall, hunting grounds (ground, beast), materials it wants, places it sends you, its art's form.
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

## Servant chores 杂役: done at once at the hall (time passes); no fighting.
const CHORES := [
	{"id": "herbs", "title": "Tend the spirit herb garden", "days": 10, "cp": 8, "stones": 4},
	{"id": "water", "title": "Carry water up the nine hundred steps", "days": 6, "cp": 5, "stones": 2},
	{"id": "sutras", "title": "Copy sutras in the Scripture Pavilion", "days": 8, "cp": 6, "stones": 3},
]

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
		l.world["missions"] = {"board": [], "board_day": -999.0, "active": [], "next_id": 1, "bought": {}}
	_drop_dark(l.world.missions)
	return l.world.missions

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

## Your own sect's hall is here.
static func hall_here(l: Life) -> bool:
	var s := sect_info(l)
	return not s.is_empty() and l.c.location == String(s.hall)

static func is_servant(l: Life) -> bool:
	return l.c.rank == "servant"

static func add_cp(l: Life, n: int) -> void:
	l.c.contribution = maxi(0, l.c.contribution + n)

# ---------------------------------------------------------------- the board
static func board(l: Life) -> Array:
	var d := data(l)
	if is_servant(l) or sect_info(l).is_empty():
		return []
	if l.c.day >= float(d.board_day) + REFRESH or (d.board as Array).is_empty() and float(d.board_day) < 0.0:
		d["board"] = []
		for i in BOARD_SIZE:
			d.board.append(_make(l))
		d["board_day"] = l.c.day
	return d.board

static func _route_days(a: String, b: String) -> int:
	var r := WorldMap.route(a, b)
	return int(r.get("days", 6)) if not r.is_empty() else 6

static func _make(l: Life) -> Dictionary:
	var d := data(l)
	var s := sect_info(l)
	var rng := l.rng
	var m := {"id": int(d.next_id), "have": 0}
	d["next_id"] = int(d.next_id) + 1
	var hunts := (s.hunts as Array).filter(func(h): return _band_ok(l, String(h[0])))
	if hunts.is_empty():
		hunts = [s.hunts[0]]
	var kind: String = ["hunt", "gather", "deliver", "escort"][rng.randi_range(0, 3)]
	if String(l.c.sect) == "Xuesha Sect" and GameSettings.dark and World.raid_active(l) and not (d.board as Array).any(func(b): return String(b.kind) == "raid"):
		kind = "raid"   # M1b.2c 2.5: the Xuesha Mission Hall posts a raid while the raids last
	match kind:
		"raid":
			var villages := World.raid_villages(l)
			var v: String = villages[rng.randi_range(0, villages.size() - 1)]
			m.merge({"kind": "raid", "dest": v, "need": 1, "days": 45, "cp": 40, "stones": 30,
				"title": "Lead the raid on %s" % WorldMap.loc(v).get("name", v)})
		"hunt":
			var h: Array = hunts[rng.randi_range(0, hunts.size() - 1)]
			var n := rng.randi_range(3, 5)
			m.merge({"kind": "hunt", "ground": h[0], "beast": h[1], "need": n, "days": 30, "cp": 6 * n, "stones": 5 * n,
				"title": "Cull %d %s at %s" % [n, BEAST_NAME.get(h[1], h[1]), CombatWorld.GROUNDS[h[0]].name]})
		"gather":   # only materials from beasts you can hunt at your level
			var mats := (s.mats as Array).filter(func(mt): return hunts.any(func(h): return String(BEAST_MAT.get(String(h[1]), "")) == String(mt)))
			if mats.is_empty():
				mats = [BEAST_MAT[String(hunts[0][1])]]
			var mat: String = mats[rng.randi_range(0, mats.size() - 1)]
			var n2 := rng.randi_range(3, 5)
			m.merge({"kind": "gather", "mat": mat, "need": n2, "days": 45, "cp": 5 * n2, "stones": 3 * n2,
				"title": "Bring %d × %s to the hall" % [n2, mat]})
		"deliver", "escort":
			var dest: String = s.places[rng.randi_range(0, (s.places as Array).size() - 1)]
			var rd := _route_days(String(s.hall), dest)
			var esc := kind == "escort"
			m.merge({"kind": kind, "dest": dest, "need": 1, "days": rd * 2 + 10,
				"cp": (20 if esc else 8) + rd, "stones": (15 if esc else 5) + 2 * rd,
				"title": ("Escort a sect caravan to %s" if esc else "Deliver a sealed letter to %s") % WorldMap.loc(dest).get("name", dest)})
	return m

## A hunting ground near your level (its lowest band at most 3 layers above you).
static func _band_ok(l: Life, g: String) -> bool:
	return int(CombatWorld.GROUNDS[g].band[0]) <= int(l.ladder()) + 3

static func can_accept(l: Life) -> bool:
	return (data(l).active as Array).size() < MAX_ACTIVE

static func accept(l: Life, mission_id: int) -> bool:
	var d := data(l)
	if not can_accept(l):
		return false
	for m in d.board:
		if int(m.id) == mission_id:
			var a: Dictionary = (m as Dictionary).duplicate(true)
			a["deadline"] = l.c.day + float(a.days)
			d.active.append(a)
			(d.board as Array).erase(m)
			l.c.add_log("Took a mission at the %s Mission Hall: %s." % [l.c.sect, a.title])
			return true
	return false

static func _pay(l: Life, m: Dictionary) -> String:
	add_cp(l, int(m.cp))
	l.c.spirit_stones += int(m.stones)
	(data(l).active as Array).erase(m)
	l.c.stats["missions"] = int(l.c.stats.get("missions", 0)) + 1
	l.c.add_log("Completed a mission: %s (+%d contribution)." % [m.title, int(m.cp)], true)
	return "Mission complete: %s. +%d contribution, +%d spirit stones." % [m.title, int(m.cp), int(m.stones)]

## Hand in a gathering mission at the hall (the materials are used up).
static func hand_in(l: Life, mission_id: int) -> String:
	for m in data(l).active:
		if int(m.id) == mission_id and String(m.kind) == "gather" and hall_here(l):
			var have := int(l.c.materials.get(String(m.mat), 0))
			if have < int(m.need):
				return ""
			l.c.materials[String(m.mat)] = have - int(m.need)
			return _pay(l, m)
	return ""

static func ready_to_hand_in(l: Life, m: Dictionary) -> bool:
	return String(m.kind) == "gather" and int(l.c.materials.get(String(m.mat), 0)) >= int(m.need)

# ---------------------------------------------------------------- hooks (fights, arrival, time)
## After a fight: hunts count the beasts you killed on their ground. Returns lines for the fight report.
static func on_fight(l: Life, r: Dictionary) -> Array:
	var out := []
	var sp := Life.split_fight(String(r.get("fight", "")))
	if sp[0] != "hunt" and sp[0] != "king":
		return out
	var kills: Dictionary = r.get("kills", {})
	for m in (data(l).active as Array).duplicate():
		if String(m.kind) != "hunt" or String(m.ground) != String(sp[1]):
			continue
		m["have"] = mini(int(m.need), int(m.have) + int(kills.get(String(m.beast), 0)))
		if int(m.have) >= int(m.need):
			out.append(_pay(l, m))
		elif int(kills.get(String(m.beast), 0)) > 0:
			out.append("Mission: %d of %d %s." % [int(m.have), int(m.need), BEAST_NAME.get(String(m.beast), m.beast)])
	return out

## On arrival somewhere: a delivery finishes here; an escort ends in a fight ("mission_escort").
## Returns {event, lines}.
static func on_arrive(l: Life) -> Dictionary:
	var out := {"event": "", "lines": []}
	if not l.world.has("missions"):
		return out
	for m in (data(l).active as Array).duplicate():
		if String(m.get("dest", "")) != l.c.location:
			continue
		if String(m.kind) == "deliver":
			out.lines.append(_pay(l, m))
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

## The escort's ending fight (called from the event): win pays, a loss fails the mission.
static func escort_result(l: Life, won: bool) -> String:
	for m in (data(l).active as Array).duplicate():
		if String(m.kind) == "escort" and String(m.dest) == l.c.location:
			if won:
				return _pay(l, m)
			_fail(l, m, "the caravan was lost")
			return "The caravan is lost. The Mission Hall will strike it from your record (−%d contribution)." % MISS_PENALTY
	return ""

static func _fail(l: Life, m: Dictionary, why: String) -> void:
	(data(l).active as Array).erase(m)
	add_cp(l, -MISS_PENALTY)
	l.c.add_log("Failed a mission (%s): %s. −%d contribution." % [why, m.title, MISS_PENALTY], true)

## Each time time passes: missions past their deadline fail.
static func tick(l: Life) -> void:
	if not l.world.has("missions"):
		return
	for m in (data(l).active as Array).duplicate():
		if l.c.day > float(m.deadline):
			_fail(l, m, "the deadline passed")
			l.news.append("A mission ran out of time: %s (−%d contribution)." % [m.title, MISS_PENALTY])

# ---------------------------------------------------------------- chores and promotion
static func do_chore(l: Life, chore_id: String) -> String:
	if not is_servant(l) or not hall_here(l):
		return ""
	for ch in CHORES:
		if String(ch.id) == chore_id:
			l.pass_time(float(ch.days))
			add_cp(l, int(ch.cp))
			l.c.spirit_stones += int(ch.stones)
			l.c.stats["chores"] = int(l.c.stats.get("chores", 0)) + 1
			return "%s (%d days): +%d contribution, +%d spirit stones." % [ch.title, int(ch.days), int(ch.cp), int(ch.stones)]
	return ""

## A Qingxu servant with 100 contribution at Qi Condensation 5 may sit the outer-disciple examination.
static func can_take_exam(l: Life) -> bool:
	return is_servant(l) and hall_here(l) and l.c.contribution >= PROMOTE_CP and (l.c.realm > 1 or l.c.layer >= PROMOTE_LAYER)

static func exam_needs(l: Life) -> String:
	var need := []
	if l.c.contribution < PROMOTE_CP:
		need.append("%d / %d contribution" % [l.c.contribution, PROMOTE_CP])
	if l.c.realm == 1 and l.c.layer < PROMOTE_LAYER:
		need.append(Cultivation.realm_label(1, PROMOTE_LAYER))
	return ", ".join(need)

static func promote(l: Life) -> void:
	l.c.rank = "outer"
	l.c.add_log("Passed the outer-disciple examination of the %s: no longer a servant disciple." % l.c.sect, true)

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

## Journal lines for the active missions.
static func journal(l: Life) -> Array:
	var out := []
	for m in data(l).get("active", []):
		var prog := ""
		match String(m.kind):
			"hunt": prog = "%d / %d" % [int(m.have), int(m.need)]
			"gather": prog = "%d / %d in your storage pouch" % [mini(int(l.c.materials.get(String(m.mat), 0)), int(m.need)), int(m.need)]
			_: prog = "go to %s" % WorldMap.loc(String(m.dest)).get("name", m.dest)
		out.append("%s — %s · due %s (+%d contribution)" % [m.title, prog, Life.date_text(float(m.deadline)), int(m.cp)])
	return out
